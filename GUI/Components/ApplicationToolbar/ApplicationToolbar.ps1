<#
.SYNOPSIS
    Strawberry Windows - Application Toolbar.
    Full-width horizontal bar directly below the native Windows title bar.
    Left: square navigation toggle (menu icon) that expands/collapses the rail.
    Right: persistent global Search Bar (fixed position/size on every page).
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
        [scriptblock]$OnToggleClick,
        [scriptblock]$OnSearchTextChanged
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
    $toolbar.Tag = @{
        BorderColor   = $colors.SeparatorColor
        ForeColor     = $colors.ItemForeColor
        CurrentSection = ""
        SearchChanged = $OnSearchTextChanged
    }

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

    if ($OnToggleClick) {
        $toggle.add_Click($OnToggleClick)
    }

    $toolbar.Controls.Add($toggle)

    # ==========================================
    # GLOBAL SEARCH BAR (upper-right, fixed position/size)
    # ==========================================
    $searchW = 280
    $searchH = 32
    $searchPanel = New-Object System.Windows.Forms.Panel
    $searchPanel.Name = "SearchBar"
    $searchPanel.Size = New-Object System.Drawing.Size($searchW, $searchH)
    $searchPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $searchPanel.BackColor = [System.Drawing.Color]::White
    $searchPanel.Tag = @{ Border = $colors.SeparatorColor }

    $searchPanel.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($sender.Tag.Border, 1)
        $g.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
        $pen.Dispose()
    }).GetNewClosure())

    $searchBox = New-Object System.Windows.Forms.TextBox
    $searchBox.Name = "SearchBox"
    $searchBox.Dock = [System.Windows.Forms.DockStyle]::Fill
    $searchBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    $searchBox.BackColor = [System.Drawing.Color]::White
    $searchBox.ForeColor = $colors.ItemForeColor
    $searchBox.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    $searchBox.Padding = New-Object System.Windows.Forms.Padding(8, 0, 8, 0)

    $placeholder = New-Object System.Windows.Forms.Label
    $placeholder.Name = "SearchPlaceholder"
    $placeholder.Text = "Search"
    $placeholder.Dock = [System.Windows.Forms.DockStyle]::Fill
    $placeholder.BackColor = [System.Drawing.Color]::Transparent
    $placeholder.ForeColor = [System.Drawing.Color]::FromArgb(140, 140, 150)
    $placeholder.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $placeholder.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $placeholder.add_Click({ $this.Parent.Controls[0].Focus() }.GetNewClosure())

    $searchBox.add_TextChanged(({
        param($sender, $e)
        $panel = $sender.Parent
        $ph = $panel.Controls[1]
        $ph.Visible = ([string]$sender.Text).Length -eq 0
        if ($panel.Parent.Tag.SearchChanged) {
            & $panel.Parent.Tag.SearchChanged $panel.Parent.Tag.CurrentSection ([string]$sender.Text)
        }
    }).GetNewClosure())

    $searchPanel.Controls.Add($searchBox)
    $searchPanel.Controls.Add($placeholder)
    $toolbar.Controls.Add($searchPanel)

    # Keep the search bar pinned to the top-right on resize.
    $toolbar.add_Resize(({
        param($sender, $e)
        $bar = $sender.Controls[1]
        $bar.Location = New-Object System.Drawing.Point([int]($sender.Width - $bar.Width - 12), [int](($sender.Height - $bar.Height) / 2))
    }).GetNewClosure())
    $searchPanel.Location = New-Object System.Drawing.Point([int]($toolbar.Width - $searchW - 12), [int](($Height - $searchH) / 2))

    $toolbar.Tag.SearchPanel = $searchPanel
    $toolbar.Tag.SearchBox   = $searchBox
    $toolbar.Tag.Placeholder = $placeholder

    # Expose the toggle for theme updates / access.
    $toolbar | Add-Member -MemberType ScriptProperty -Name ToggleButton -Value {
        return $this.Controls[0]
    } | Out-Null

    # Expose the search bar + search box.
    $toolbar | Add-Member -MemberType ScriptProperty -Name SearchBar -Value {
        return $this.Tag.SearchPanel
    } | Out-Null
    $toolbar | Add-Member -MemberType ScriptProperty -Name SearchBox -Value {
        return $this.Tag.SearchBox
    } | Out-Null

    # Enable/disable the search bar (context-sensitive).
    $toolbar | Add-Member -MemberType ScriptMethod -Name SetSearchEnabled -Value {
        param([bool]$Enabled)
        $t = $this.Tag
        $t.SearchBox.Enabled = $Enabled
        $t.SearchBox.BackColor = if ($Enabled) { [System.Drawing.Color]::White } else { [System.Drawing.Color]::FromArgb(245, 245, 245) }
        $t.SearchPanel.BackColor = $t.SearchBox.BackColor
        $t.Placeholder.Text = if ($Enabled) { "Search" } else { "Search unavailable" }
        if (-not $Enabled) { $t.SearchBox.Clear() }
        $t.SearchPanel.Invalidate()
    } | Out-Null

    # Set the current search context (section) and enabled state, clearing old text.
    $toolbar | Add-Member -MemberType ScriptMethod -Name SetSearchContext -Value {
        param([string]$Section, [bool]$Enabled)
        $t = $this.Tag
        $t.CurrentSection = $Section
        $t.SearchBox.Clear()
        $t.Placeholder.Visible = $true
        $this.SetSearchEnabled($Enabled)
    } | Out-Null

    # Get current search text.
    $toolbar | Add-Member -MemberType ScriptMethod -Name GetSearchText -Value {
        return [string]$this.Tag.SearchBox.Text
    } | Out-Null

    # Clear the search text.
    $toolbar | Add-Member -MemberType ScriptMethod -Name ClearSearch -Value {
        $this.Tag.SearchBox.Clear()
        $this.Tag.Placeholder.Visible = $true
    } | Out-Null

    return $toolbar
}