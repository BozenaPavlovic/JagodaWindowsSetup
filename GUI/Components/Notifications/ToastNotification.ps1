<#
.SYNOPSIS
    Strawberry Windows - Toast Notification.
    Reusable notification visual component with auto-dismiss.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

function Show-ToastNotification {
    param(
        [string]$Message,
        [ValidateSet("Success", "Error", "Warning", "Info")]
        [string]$Type = "Info",
        [System.Windows.Forms.Control]$Parent = $null
    )

    $colors = Get-ApplicationThemeColors

    switch ($Type) {
        "Success" { $bgColor = $colors.Success; $iconColor = [System.Drawing.Color]::White }
        "Error"   { $bgColor = $colors.Error;   $iconColor = [System.Drawing.Color]::White }
        "Warning" { $bgColor = $colors.Warning; $iconColor = [System.Drawing.Color]::FromArgb(32,32,36) }
        default   { $bgColor = $colors.Accent;  $iconColor = $colors.TextOnAccent }
    }

    $toast = New-Object System.Windows.Forms.Panel
    $toast.Size = New-Object System.Drawing.Size(360, 56)
    $toast.BackColor = $bgColor

    # Rounded corners
    $toast.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $radius = 8
        $d = $radius * 2
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
        $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
        $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
        $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
        $path.CloseFigure()
        $brush = New-Object System.Drawing.SolidBrush($sender.BackColor)
        $g.FillPath($brush, $path)
        $brush.Dispose()
        $path.Dispose()
    })

    $toast.Region = $null
    $updateRegion = {
        if ($toast.Width -gt 0 -and $toast.Height -gt 0) {
            $rect = New-Object System.Drawing.Rectangle(0, 0, $toast.Width, $toast.Height)
            $radius = 8
            $d = $radius * 2
            $path = New-Object System.Drawing.Drawing2D.GraphicsPath
            $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
            $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
            $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
            $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
            $path.CloseFigure()
            $toast.Region = New-Object System.Drawing.Region($path)
            $path.Dispose()
        }
    }
    $toast.add_Layout({ & $updateRegion })
    & $updateRegion

    # Icon
    . (Join-Path $PSScriptRoot "..\..\Icons\DrawnIcons.ps1")
    $iconName = switch ($Type) {
        "Success" { "check" }
        "Error"   { "remove" }
        "Warning" { "cloud" }
        default   { "globe" }
    }
    $iconBmp = New-DrawnIconBitmap -Name $iconName -Size 20 -Color $iconColor
    $iconBox = New-Object System.Windows.Forms.PictureBox
    $iconBox.Size = New-Object System.Drawing.Size(24, 24)
    $iconBox.Location = New-Object System.Drawing.Point(16, 16)
    $iconBox.Image = $iconBmp
    $iconBox.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::CenterImage
    $iconBox.BackColor = [System.Drawing.Color]::Transparent
    $toast.Controls.Add($iconBox)

    # Message
    $msgLabel = New-Object System.Windows.Forms.Label
    $msgLabel.Text = $Message
    $msgLabel.Font = New-Object System.Drawing.Font("Segoe UI", 11)
    $msgLabel.ForeColor = $iconColor
    $msgLabel.BackColor = [System.Drawing.Color]::Transparent
    $msgLabel.AutoSize = $false
    $msgLabel.Size = New-Object System.Drawing.Size(280, 32)
    $msgLabel.Location = New-Object System.Drawing.Point(48, 12)
    $msgLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $toast.Controls.Add($msgLabel)

    # Determine parent
    if (-not $Parent) {
        if (Get-Command Get-ContentPanel -ErrorAction SilentlyContinue) {
            $Parent = Get-ContentPanel
        }
    }
    if (-not $Parent) {
        # Fallback: write to host
        Write-Host "Toast [$Type]: $Message" -ForegroundColor Cyan
        return
    }

    # Position at top-right of parent
    $parentWidth = $Parent.ClientSize.Width
    $toast.Location = New-Object System.Drawing.Point($parentWidth - $toast.Width - 24, 24)
    $toast.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $toast.BringToFront()
    $Parent.Controls.Add($toast)

    # Auto-dismiss after 3 seconds
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 3000
    $timer.Tag = $toast
    $timer.Add_Tick({
        $t = $this.Tag
        $this.Stop()
        $this.Dispose()
        if ($t -and -not $t.IsDisposed) {
            $t.Dispose()
        }
    })
    $timer.Start()
}