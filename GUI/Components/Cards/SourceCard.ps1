<#
.SYNOPSIS
    Strawberry Windows - Source Card.
    Modern card representing one connected software source.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\Buttons\IconButton.ps1")

function New-StatusChip {
    param([string]$Text, [bool]$Enabled, [int]$Height = 22)

    $chip = New-Object System.Windows.Forms.Panel
    $chip.Height = $Height
    $chip.BackColor = [System.Drawing.Color]::Transparent
    $chip.Tag = @{ Text = $Text; Enabled = $Enabled }

    $chip.add_Paint({
        param($sender, $e)
        $colors = Get-ApplicationThemeColors
        $tag = $sender.Tag
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $d = $sender.Height
        $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
        $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
        $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
        $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
        $path.CloseFigure()

        if ($tag["Enabled"]) {
            $fill = [System.Drawing.Color]::FromArgb(232, 246, 235)
            $text = [System.Drawing.Color]::FromArgb(46, 125, 80)
            if ($colors.IsDark) {
                $fill = [System.Drawing.Color]::FromArgb(27, 75, 48)
                $text = $colors.Success
            }
        } else {
            $fill = [System.Drawing.Color]::FromArgb(242, 242, 244)
            $text = [System.Drawing.Color]::FromArgb(158, 158, 162)
            if ($colors.IsDark) {
                $fill = [System.Drawing.Color]::FromArgb(58, 58, 64)
                $text = [System.Drawing.Color]::FromArgb(138, 138, 142)
            }
        }

        $brush = New-Object System.Drawing.SolidBrush($fill)
        $g.FillPath($brush, $path)
        $brush.Dispose()

        $font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
        $size = [System.Windows.Forms.TextRenderer]::MeasureText($tag["Text"], $font)
        $pt = New-Object System.Drawing.Point([int](($sender.Width - $size.Width) / 2), [int](($sender.Height - $size.Height) / 2))
        [System.Windows.Forms.TextRenderer]::DrawText($e.Graphics, $tag["Text"], $font, $pt, $text)
        $font.Dispose()
        $path.Dispose()
    })

    return $chip
}

function New-SourceCard {
    param(
        [psobject]$Source,
        [scriptblock]$OnRefresh,
        [scriptblock]$OnEdit,
        [scriptblock]$OnToggle,
        [scriptblock]$OnRemove,
        [int]$Width = 900
    )

    $colors = Get-ApplicationThemeColors

    $card = New-Object System.Windows.Forms.Panel
    $card.Size = New-Object System.Drawing.Size($Width, 120)
    $card.BackColor = $colors.Surface
    $card.Tag = @{ Source = $Source; Hovered = $false }

    $shadow = if ($colors.IsDark) { 0 } else { 30 }

    $updateCardBack = {
        param($ctrl)
        $colors = Get-ApplicationThemeColors
        $ctrl.BackColor = if ([bool]$ctrl.Tag["Hovered"]) { $colors.SurfaceHover } else { $colors.Surface }
    }

    $card.add_Paint({
        param($sender, $e)
        $tag = $sender.Tag
        $colors = Get-ApplicationThemeColors
        $hovered = [bool]$tag["Hovered"]
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

        if ($shadow -gt 0) {
            $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($shadow, 0, 0, 0))
            $shadowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
            $rect = New-Object System.Drawing.Rectangle(2, 2, $sender.Width - 1, $sender.Height - 1)
            $d = 20
            $shadowPath.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
            $shadowPath.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
            $shadowPath.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
            $shadowPath.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
            $shadowPath.CloseFigure()
            $g.FillPath($shadowBrush, $shadowPath)
            $shadowBrush.Dispose()
            $shadowPath.Dispose()
        }

        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $d = 20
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

    $card.Tag["Updater"] = $updateCardBack

    function Attach-HoverForwarding {
        param([System.Windows.Forms.Control]$ctrl, [System.Windows.Forms.Control]$card)
        $ctrl.add_MouseEnter({
            $card.Tag["Hovered"] = $true
            $upd = $card.Tag["Updater"]
            & $upd $card
        })
        $ctrl.add_MouseLeave({
            $card.Tag["Hovered"] = $false
            $upd = $card.Tag["Updater"]
            & $upd $card
        })
        foreach ($child in $ctrl.Controls) { Attach-HoverForwarding $child $card }
    }
    Attach-HoverForwarding $card $card

    $actionsX = $Width - 32 - 72
    $actionsY = 26

    $btnRefresh = New-IconButton -IconName "refresh" -Size 20 -ButtonSize 36 -ToolTipText "Refresh source"
    $btnRefresh.Tag = @{ Callback = $OnRefresh; Source = $Source }
    $btnRefresh.Location = New-Object System.Drawing.Point($actionsX, $actionsY)
    $btnRefresh.add_Click({
        $cb = $this.Tag["Callback"]
        if ($cb) { & $cb $this.Tag["Source"] }
    })

    $btnEdit = New-IconButton -IconName "edit" -Size 20 -ButtonSize 36 -ToolTipText "Edit source"
    $btnEdit.Tag = @{ Callback = $OnEdit; Source = $Source }
    $btnEdit.Location = New-Object System.Drawing.Point($actionsX + 36, $actionsY)
    $btnEdit.add_Click({
        $cb = $this.Tag["Callback"]
        if ($cb) { & $cb $this.Tag["Source"] }
    })

    $toggleOn = New-DrawnIconBitmap -Name "toggleOn" -Size 20 -Color $colors.Success
    $toggleOff = New-DrawnIconBitmap -Name "toggleOff" -Size 20 -Color $colors.TextMuted
    $btnToggle = New-Object System.Windows.Forms.Button
    $btnToggle.Size = New-Object System.Drawing.Size(36, 36)
    $btnToggle.Location = New-Object System.Drawing.Point($actionsX, $actionsY + 36)
    $btnToggle.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnToggle.FlatAppearance.BorderSize = 0
    $btnToggle.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::Transparent
    $btnToggle.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::Transparent
    $btnToggle.BackColor = [System.Drawing.Color]::Transparent
    $btnToggle.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnToggle.UseVisualStyleBackColor = $false
    $btnToggle.Tag = @{ On = [bool]$Source.Enabled; OnImage = $toggleOn; OffImage = $toggleOff; Callback = $OnToggle; Source = $Source }
    $btnToggle.Image = if ($btnToggle.Tag["On"]) { $toggleOn } else { $toggleOff }
    $btnToggle.ImageAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $btnToggle.add_MouseEnter({ $this.BackColor = $colors.SurfaceHover })
    $btnToggle.add_MouseLeave({ $this.BackColor = [System.Drawing.Color]::Transparent })
    $btnToggle.add_MouseDown({ $this.BackColor = $colors.Border })
    $btnToggle.add_MouseUp({ $this.BackColor = $colors.SurfaceHover })
    $btnToggle.add_Click({
        $newState = -not $this.Tag["On"]
        $this.Tag["On"] = $newState
        $this.Image = if ($newState) { $this.Tag["OnImage"] } else { $this.Tag["OffImage"] }
        $cb = $this.Tag["Callback"]
        if ($cb) { & $cb $this.Tag["Source"] $newState }
    })
    $toolTipToggle = New-Object System.Windows.Forms.ToolTip
    $toggleTip = if ($Source.Enabled) { "Disable source" } else { "Enable source" }
    $toolTipToggle.SetToolTip($btnToggle, $toggleTip)

    $btnRemove = New-IconButton -IconName "remove" -Size 20 -ButtonSize 36 -ToolTipText "Remove source"
    $btnRemove.Tag = @{ Callback = $OnRemove; Source = $Source }
    $btnRemove.Location = New-Object System.Drawing.Point($actionsX + 36, $actionsY + 36)
    $btnRemove.add_Click({
        $cb = $this.Tag["Callback"]
        if ($cb) { & $cb $this.Tag["Source"] }
    })

    $statusText = if ($Source.Enabled) { "Enabled" } else { "Disabled" }
    $statusChip = New-StatusChip -Text $statusText -Enabled [bool]$Source.Enabled
    $chipSize = [System.Windows.Forms.TextRenderer]::MeasureText($statusText, (New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)))
    $statusChip.Width = [int]::Ceil($chipSize.Width) + 22
    $statusChip.Location = New-Object System.Drawing.Point($actionsX - 12 - $statusChip.Width, 27)

    $nameLabel = New-Object System.Windows.Forms.Label
    $nameLabel.Text = $Source.Name
    $nameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
    $nameLabel.ForeColor = $colors.Text
    $nameLabel.BackColor = [System.Drawing.Color]::Transparent
    $nameLabel.AutoSize = $false
    $nameLabel.AutoEllipsis = $true
    $nameLabel.Location = New-Object System.Drawing.Point(32, 22)
    $nameLabel.Size = New-Object System.Drawing.Size($statusChip.Left - 32 - 8, 22)

    $urlLabel = New-Object System.Windows.Forms.Label
    $urlLabel.Text = $Source.Url
    $urlLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $urlLabel.ForeColor = if ($Source.Enabled) { $colors.TextSecondary } else { $colors.TextMuted }
    $urlLabel.BackColor = [System.Drawing.Color]::Transparent
    $urlLabel.AutoSize = $false
    $urlLabel.AutoEllipsis = $true
    $urlLabel.Location = New-Object System.Drawing.Point(32, 52)
    $urlLabel.Size = New-Object System.Drawing.Size($statusChip.Left - 32 - 8, 16)

    $tt = New-Object System.Windows.Forms.ToolTip
    $tt.SetToolTip($nameLabel, $Source.Name)
    $tt.SetToolTip($urlLabel, $Source.Url)

    $card.add_Resize({
        $actionsX = $this.Width - 32 - 72
        $btnRefresh.Location = New-Object System.Drawing.Point($actionsX, 26)
        $btnEdit.Location = New-Object System.Drawing.Point($actionsX + 36, 26)
        $btnToggle.Location = New-Object System.Drawing.Point($actionsX, 62)
        $btnRemove.Location = New-Object System.Drawing.Point($actionsX + 36, 62)
        $statusChip.Location = New-Object System.Drawing.Point($actionsX - 12 - $statusChip.Width, 27)
        $nameLabel.Size = New-Object System.Drawing.Size($statusChip.Left - 32 - 8, 22)
        $urlLabel.Size = New-Object System.Drawing.Size($statusChip.Left - 32 - 8, 16)
    })

    $card.Controls.Add($btnRefresh)
    $card.Controls.Add($btnEdit)
    $card.Controls.Add($btnToggle)
    $card.Controls.Add($btnRemove)
    $card.Controls.Add($statusChip)
    $card.Controls.Add($nameLabel)
    $card.Controls.Add($urlLabel)

    return $card
}
