<#
.SYNOPSIS
    Strawberry Windows - Application Toolbar.
    Full-width horizontal bar directly below the native Windows title bar.
    Leftmost element: square navigation toggle (menu icon) that expands/collapses
    the NavigationRail. Remaining space is reserved for page-specific controls.
    No application logo or title here (the native title bar owns branding).
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$appToolbarIconManager = Join-Path $PSScriptRoot "..\..\Services\IconManager.ps1"
if (Test-Path -LiteralPath $appToolbarIconManager -PathType Leaf) { . $appToolbarIconManager }

$appToolbarNavItem = Join-Path $PSScriptRoot "..\NavigationRail\NavRailItem.ps1"
if (Test-Path -LiteralPath $appToolbarNavItem -PathType Leaf) { . $appToolbarNavItem }

function New-ApplicationToolbar {
    param(
        [string]$Theme = "Light",
        [int]$Height = 48,
        [scriptblock]$OnToggleClick
    )

    $colors = $global:NavRailContainerThemes[$Theme]
    if (-not $colors) {
        $Theme = "Light"
        $colors = $global:NavRailContainerThemes["Light"]
    }

    $toolbar = New-Object System.Windows.Forms.Panel
    $toolbar.Name = "ApplicationToolbar"
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top
    $toolbar.Height = [int]$Height
    $toolbar.Padding = New-Object System.Windows.Forms.Padding(0)
    $toolbar.Margin = New-Object System.Windows.Forms.Padding(0)
    $toolbar.BackColor = $colors.BackColor

    # Thin bottom border to separate the toolbar from the working area.
    $toolbar.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $w = [int]$sender.Width
        $h = [int]$sender.Height
        $pen = New-Object System.Drawing.Pen($sender.Tag.BorderColor, 1)
        $g.DrawLine($pen, 0, $h - 1, $w, $h - 1)
        $pen.Dispose()
    }).GetNewClosure())
    $toolbar.Tag = @{ BorderColor = $colors.SeparatorColor }

    # Square navigation toggle at the top-left.
    $toggleSize = [int]$Height
    $toggle = New-Object System.Windows.Forms.Button
    $toggle.Name = "NavToggleButton"
    $toggle.Size = New-Object System.Drawing.Size($toggleSize, $toggleSize)
    $toggle.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $toggle.FlatAppearance.BorderSize = 0
    $toggle.FlatAppearance.MouseOverBackColor = $colors.ToggleHoverColor
    $toggle.FlatAppearance.MouseDownBackColor = $colors.ToggleHoverColor
    $toggle.BackColor = [System.Drawing.Color]::Transparent
    $toggle.Cursor = [System.Windows.Forms.Cursors]::Hand
    $toggle.Location = New-Object System.Drawing.Point(0, 0)
    $toggle.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left

    $toggle.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $icon = Get-Icon -IconName "menu" -Size 20
        if ($icon) {
            $rect = [System.Drawing.Rectangle]::new((([int]$sender.Width - 20) / 2), (([int]$sender.Height - 20) / 2), 20, 20)
            Draw-TintedIcon -Graphics $g -Icon $icon -Rect $rect -Color $sender.Parent.Tag.ForeColor
        }
    }).GetNewClosure())
    $toolbar.Tag.ForeColor = $colors.ItemForeColor

    if ($OnToggleClick) {
        $toggle.add_Click($OnToggleClick)
    }

    $toolbar.Controls.Add($toggle)

    # Expose the toggle for theme updates / access.
    $toolbar | Add-Member -MemberType ScriptProperty -Name ToggleButton -Value {
        return $this.Controls[0]
    } | Out-Null

    return $toolbar
}