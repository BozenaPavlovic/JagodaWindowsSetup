<#
.SYNOPSIS
    Strawberry Windows - Action Button.
    Theme-aware text button (Primary/Secondary/Ghost) with rounded corners,
    hover and pressed states.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function New-RoundedRegion {
    param([System.Windows.Forms.Control]$Control, [int]$Radius)

    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $rect = New-Object System.Drawing.Rectangle(0, 0, $Control.Width, $Control.Height)
    $d = $Radius * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $Control.Region = New-Object System.Drawing.Region($path)
}

function New-ActionButton {
    param(
        [string]$Text,
        [ValidateSet("Primary", "Secondary", "Ghost")]
        [string]$Kind = "Primary",
        [int]$Height = 40,
        [int]$Width = 0,
        [scriptblock]$OnClick,
        [switch]$Enabled = $true
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Height = $Height
    if ($Width -gt 0) { $button.Width = $Width }
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.FlatAppearance.BorderSize = 0
    $button.Cursor = [System.Windows.Forms.Cursors]::Hand
    $button.UseVisualStyleBackColor = $false
    $button.Tag = @{ Kind = $Kind; Hover = $false; Pressed = $false }
    $button.Enabled = $Enabled

    $autoSize = ($Width -le 0)
    if ($autoSize) {
        $gfx = $button.CreateGraphics()
        $textSize = $gfx.MeasureString($button.Text, $button.Font)
        $gfx.Dispose()
        $button.Width = [math]::Ceiling($textSize.Width) + 32
    }

    $updateAppearance = {
        param($ctrl)
        $colors = Get-ApplicationThemeColors
        $tag = $ctrl.Tag
        $hover = [bool]$tag["Hover"]
        $pressed = [bool]$tag["Pressed"]

        if (-not $ctrl.Enabled) {
            $ctrl.BackColor = $colors.DisabledBg
            $ctrl.ForeColor = $colors.DisabledText
            return
        }

        switch ($tag["Kind"]) {
            "Primary" {
                $base = $colors.Accent
                if ($pressed) { $base = $colors.AccentPressed }
                elseif ($hover) { $base = $colors.AccentHover }
                $ctrl.BackColor = $base
                $ctrl.ForeColor = $colors.TextOnAccent
            }
            "Secondary" {
                if ($pressed) { $ctrl.BackColor = $colors.Border }
                elseif ($hover) { $ctrl.BackColor = $colors.SurfaceHover }
                else { $ctrl.BackColor = [System.Drawing.Color]::Transparent }
                $ctrl.ForeColor = $colors.Text
            }
            "Ghost" {
                if ($pressed -or $hover) { $ctrl.BackColor = $colors.SurfaceHover }
                else { $ctrl.BackColor = [System.Drawing.Color]::Transparent }
                $ctrl.ForeColor = $colors.TextSecondary
            }
        }
    }

    $button.add_MouseEnter({
        if ($this.Enabled) { $this.Tag["Hover"] = $true; & $this.Tag["Updater"] $this }
    })
    $button.add_MouseLeave({
        $this.Tag["Hover"] = $false
        $this.Tag["Pressed"] = $false
        & $this.Tag["Updater"] $this
    })
    $button.add_MouseDown({
        if ($this.Enabled) { $this.Tag["Pressed"] = $true; & $this.Tag["Updater"] $this }
    })
    $button.add_MouseUp({
        $this.Tag["Pressed"] = $false
        & $this.Tag["Updater"] $this
    })
    $button.add_EnabledChanged({
        & $this.Tag["Updater"] $this
    })

    $button.Tag["Updater"] = $updateAppearance

    if ($button.Width -gt 0 -and $button.Height -gt 0) {
        New-RoundedRegion -Control $button -Radius 8
    }
    $button.add_Layout({
        if ($this.Width -gt 0 -and $this.Height -gt 0) {
            New-RoundedRegion -Control $this -Radius 8
        }
    })

    & $updateAppearance $button

    if ($OnClick) { $button.add_Click($OnClick) }

    return $button
}
