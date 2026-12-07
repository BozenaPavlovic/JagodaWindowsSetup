<#
.SYNOPSIS
    Strawberry Windows - Application Card.
    Modern card representing one discovered application.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\Buttons\ActionButton.ps1")

function New-ApplicationCard {
    param(
        [psobject]$Application,   # Id, Name, FileName, SourceName, InstallerType
        [scriptblock]$OnInstall,
        [int]$Width = 900,
        [bool]$Installing = $false
    )

    $colors = Get-ApplicationThemeColors

    $card = New-Object System.Windows.Forms.Panel
    $card.Size = New-Object System.Drawing.Size($Width, 98)
    $card.BackColor = $colors.Surface
    $card.Tag = @{ Application = $Application; Hovered = $false; Installing = $Installing; InstallBtn = $null }

    $card.add_Paint({
        param($sender, $e)
        $colors = Get-ApplicationThemeColors
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $d = 16
        $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
        $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
        $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
        $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
        $path.CloseFigure()

        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawPath($pen, $path)
        $pen.Dispose()
        $path.Dispose()
    })

    function Forward-HoverApp {
        param([System.Windows.Forms.Control]$ctrl, [System.Windows.Forms.Control]$rootCard)
        $ctrl.Tag["RootCard"] = $rootCard
        $ctrl.add_MouseEnter({
            $root = $this.Tag["RootCard"]
            $root.Tag["Hovered"] = $true
            $root.BackColor = (Get-ApplicationThemeColors).SurfaceHover
        })
        $ctrl.add_MouseLeave({
            $root = $this.Tag["RootCard"]
            $root.Tag["Hovered"] = $false
            $root.BackColor = (Get-ApplicationThemeColors).Surface
        })
        foreach ($child in $ctrl.Controls) { Forward-HoverApp $child $rootCard }
    }
    Forward-HoverApp $card $card

    # Type badge
    $badge = New-Object System.Windows.Forms.Panel
    $badge.Size = New-Object System.Drawing.Size(56, 22)
    $badge.Location = New-Object System.Drawing.Point($Width - 32 - 56, 14)
    $badge.BackColor = [System.Drawing.Color]::Transparent
    $badge.Tag = @{ Type = $Application.InstallerType }

    $badge.add_Paint({
        param($sender, $e)
        $colors = Get-ApplicationThemeColors
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $d = $sender.Height
        $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
        $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
        $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
        $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
        $path.CloseFigure()
        $brush = New-Object System.Drawing.SolidBrush($colors.SurfaceHover)
        $g.FillPath($brush, $path)
        $brush.Dispose()
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawPath($pen, $path)
        $pen.Dispose()
        $path.Dispose()

        $text = $sender.Tag["Type"]
        $font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
        $size = [System.Windows.Forms.TextRenderer]::MeasureText($text, $font)
        $pt = New-Object System.Drawing.Point([int](($sender.Width - $size.Width) / 2), [int](($sender.Height - $size.Height) / 2))
        [System.Windows.Forms.TextRenderer]::DrawText($e.Graphics, $text, $font, $pt, $colors.TextSecondary)
        $font.Dispose()
    })

    # Name
    $nameLabel = New-Object System.Windows.Forms.Label
    $nameLabel.Text = $Application.Name
    $nameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
    $nameLabel.ForeColor = $colors.Text
    $nameLabel.BackColor = [System.Drawing.Color]::Transparent
    $nameLabel.AutoSize = $false
    $nameLabel.AutoEllipsis = $true
    $nameLabel.Location = New-Object System.Drawing.Point(32, 14)
    $nameLabel.Size = New-Object System.Drawing.Size($Width - 32 - 120, 22)

    # Filename
    $fileLabel = New-Object System.Windows.Forms.Label
    $fileLabel.Text = $Application.FileName
    $fileLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $fileLabel.ForeColor = $colors.TextSecondary
    $fileLabel.BackColor = [System.Drawing.Color]::Transparent
    $fileLabel.AutoSize = $false
    $fileLabel.AutoEllipsis = $true
    $fileLabel.Location = New-Object System.Drawing.Point(32, 42)
    $fileLabel.Size = New-Object System.Drawing.Size($Width - 32 - 120, 16)

    # Source
    $srcLabel = New-Object System.Windows.Forms.Label
    $srcLabel.Text = "Source: $($Application.SourceName)"
    $srcLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $srcLabel.ForeColor = $colors.TextMuted
    $srcLabel.BackColor = [System.Drawing.Color]::Transparent
    $srcLabel.AutoSize = $true
    $srcLabel.Location = New-Object System.Drawing.Point(32, 64)

    $tt = New-Object System.Windows.Forms.ToolTip
    $tt.SetToolTip($nameLabel, $Application.Name)
    $tt.SetToolTip($fileLabel, $Application.FileName)

    # Install button
    $installBtn = New-ActionButton -Text "Install" -Kind Primary -Height 36 -Width 104
    $installBtn.Location = New-Object System.Drawing.Point($Width - 32 - 104, 31)
    $installBtn.Tag = @{ App = $Application; Callback = $OnInstall }
    $installBtn.add_Click({
        $cb = $this.Tag["Callback"]
        if ($cb) { & $cb $this.Tag["App"] }
    })
    $card.Tag["InstallBtn"] = $installBtn
    $card.Tag["Badge"] = $badge
    $card.Tag["NameLabel"] = $nameLabel
    $card.Tag["FileLabel"] = $fileLabel

    $card.Controls.Add($badge)
    $card.Controls.Add($nameLabel)
    $card.Controls.Add($fileLabel)
    $card.Controls.Add($srcLabel)
    $card.Controls.Add($installBtn)

    $card.add_Resize({
        $badge = $this.Tag["Badge"]
        $badge.Location = New-Object System.Drawing.Point($this.Width - 32 - 56, 14)
        $nameLabel = $this.Tag["NameLabel"]
        $nameLabel.Size = New-Object System.Drawing.Size($this.Width - 32 - 120, 22)
        $fileLabel = $this.Tag["FileLabel"]
        $fileLabel.Size = New-Object System.Drawing.Size($this.Width - 32 - 120, 16)
        $installBtn = $this.Tag["InstallBtn"]
        $installBtn.Location = New-Object System.Drawing.Point($this.Width - 32 - 104, 31)
    })

    # Expose state helpers
    $card | Add-Member -MemberType ScriptMethod -Name "SetInstalling" -Value {
        param([bool]$Value)
        $this.Tag["Installing"] = $Value
        $btn = $this.Tag["InstallBtn"]
        $btn.Enabled = -not $Value
        $btn.Text = if ($Value) { "Installing..." } else { "Install" }
    } -Force

    return $card
}
