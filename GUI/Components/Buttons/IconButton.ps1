<#
.SYNOPSIS
    Strawberry Windows - Icon Button.
    Theme-aware flat icon button with hover and pressed visual feedback.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\Icons\DrawnIcons.ps1")

function New-IconButton {
    param(
        [string]$IconName,
        [int]$Size = 20,
        [int]$ButtonSize = 36,
        [string]$ToolTipText = "",
        [scriptblock]$OnClick
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Size = New-Object System.Drawing.Size($ButtonSize, $ButtonSize)
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.FlatAppearance.BorderSize = 0
    $button.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::Transparent
    $button.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::Transparent
    $button.BackColor = [System.Drawing.Color]::Transparent
    $button.Cursor = [System.Windows.Forms.Cursors]::Hand
    $button.UseVisualStyleBackColor = $false
    $button.Tag = @{ IconName = $IconName; Size = $Size; Hover = $false; Pressed = $false; NormalImage = $null; HoverImage = $null; PressedImage = $null }

    $updateAppearance = {
        param($ctrl)
        $colors = Get-ApplicationThemeColors
        $tag = $ctrl.Tag
        $hover = [bool]$tag["Hover"]
        $pressed = [bool]$tag["Pressed"]

        $img = if ($pressed) { $tag["PressedImage"] } elseif ($hover) { $tag["HoverImage"] } else { $tag["NormalImage"] }
        if ($ctrl.Image -ne $img) { $ctrl.Image = $img }

        if ($pressed -or $hover) {
            $ctrl.BackColor = $colors.SurfaceHover
        } else {
            $ctrl.BackColor = [System.Drawing.Color]::Transparent
        }
    }

    $setImages = {
        param($ctrl)
        $colors = Get-ApplicationThemeColors
        $tag = $ctrl.Tag

        foreach ($key in @("NormalImage", "HoverImage", "PressedImage")) {
            $old = $tag[$key]
            if ($old -is [System.Drawing.Image]) { try { $old.Dispose() } catch {} }
        }

        $tag["NormalImage"] = New-DrawnIconBitmap -Name $tag["IconName"] -Size $tag["Size"] -Color $colors.TextSecondary
        $tag["HoverImage"]  = New-DrawnIconBitmap -Name $tag["IconName"] -Size $tag["Size"] -Color $colors.Text
        $tag["PressedImage"]= New-DrawnIconBitmap -Name $tag["IconName"] -Size $tag["Size"] -Color $colors.TextMuted

        & $updateAppearance $ctrl
    }

    & $setImages $button

    $button.add_MouseEnter({
        $this.Tag["Hover"] = $true
        & $this.Tag["Updater"] $this
    })
    $button.add_MouseLeave({
        $this.Tag["Hover"] = $false
        $this.Tag["Pressed"] = $false
        & $this.Tag["Updater"] $this
    })
    $button.add_MouseDown({
        $this.Tag["Pressed"] = $true
        & $this.Tag["Updater"] $this
    })
    $button.add_MouseUp({
        $this.Tag["Pressed"] = $false
        & $this.Tag["Updater"] $this
    })

    $button.Tag["Updater"] = $updateAppearance

    if ($OnClick) { $button.add_Click($OnClick) }

    if ($ToolTipText) {
        $tt = New-Object System.Windows.Forms.ToolTip
        $tt.SetToolTip($button, $ToolTipText)
    }

    return $button
}
