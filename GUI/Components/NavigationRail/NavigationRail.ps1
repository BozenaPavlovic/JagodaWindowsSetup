<#
.SYNOPSIS
    Strawberry Windows - Navigation Rail component.
    Microsoft Weather-style left navigation rail.
    Full-height, directly below the native title bar.
    Default COLLAPSED (icons only). Square toggle at the top expands/collapses.
    Smooth, non-blocking width transition. Settings anchored at the bottom.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load dependencies
$navRailItemPath = Join-Path $PSScriptRoot "NavRailItem.ps1"
if (Test-Path -LiteralPath $navRailItemPath -PathType Leaf) {
    . $navRailItemPath
}

$iconManagerPath = Join-Path $PSScriptRoot "..\..\Services\IconManager.ps1"
if (Test-Path -LiteralPath $iconManagerPath -PathType Leaf) {
    . $iconManagerPath
}

# Navigation Rail CONTAINER theme colors (global).
# Distinct name from the item-level table ($global:NavRailThemes) so the two
# schemas never overwrite each other regardless of dot-source order.
$global:NavRailContainerThemes = @{
    Light = @{
        BackColor        = [System.Drawing.Color]::FromArgb(255, 255, 255)
        SeparatorColor   = [System.Drawing.Color]::FromArgb(230, 230, 230)
        ItemForeColor    = [System.Drawing.Color]::FromArgb(32, 32, 36)
        ToggleHoverColor = [System.Drawing.Color]::FromArgb(230, 230, 230)
    }
    Dark = @{
        BackColor        = [System.Drawing.Color]::FromArgb(32, 32, 36)
        SeparatorColor   = [System.Drawing.Color]::FromArgb(60, 60, 60)
        ItemForeColor    = [System.Drawing.Color]::FromArgb(220, 220, 220)
        ToggleHoverColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
    }
}

$script:CurrentNavRailTheme = "Light"

# Default dimensions (numeric integers). Copied into each rail instance's state.
$script:NavRail_ExpandedWidth   = 240
$script:NavRail_CollapsedWidth  = 64
$script:NavRail_ItemHeight      = 40
$script:NavRail_RailPadding     = 8
$script:NavRail_IconSize        = 24
$script:NavRail_IconLabelGap    = 12
$script:NavRail_AnimationDuration = 160  # ms
$script:NavRail_AnimationSteps    = 12

# Create the navigation rail control.
function New-NavigationRail {
    param(
        [string]$Theme = "Light",
        [scriptblock]$OnItemClick,
        [scriptblock]$OnSettingsClick,
        [scriptblock]$OnExpandCollapseClick,
        [scriptblock]$OnWidthChange
    )

    $script:CurrentNavRailTheme = $Theme
    $themeColors = $global:NavRailContainerThemes[$Theme]
    if (-not $themeColors) {
        $Theme = "Light"
        $themeColors = $global:NavRailContainerThemes["Light"]
    }

    $expandedWidth   = [int]$script:NavRail_ExpandedWidth
    $collapsedWidth  = [int]$script:NavRail_CollapsedWidth
    $itemHeight      = [int]$script:NavRail_ItemHeight
    $railPadding     = [int]$script:NavRail_RailPadding
    $iconSize        = [int]$script:NavRail_IconSize
    $iconLabelGap    = [int]$script:NavRail_IconLabelGap
    $itemExpandedWidth  = [int]($expandedWidth - (2 * $railPadding))
    $itemCollapsedWidth = [int]($collapsedWidth - (2 * $railPadding))

    # Main container panel (full height, docked left).
    $rail = New-Object System.Windows.Forms.Panel
    $rail.Name = "NavigationRail"
    $rail.Dock = [System.Windows.Forms.DockStyle]::Left
    $rail.Width = [int]$collapsedWidth
    $rail.BackColor = $themeColors.BackColor
    $rail.Padding = New-Object System.Windows.Forms.Padding(0)

    # Per-instance state (stored on the rail itself).
    $state = @{
        IsExpanded         = $false
        IsAnimating        = $false
        AnimationTimer     = $null
        TargetWidth        = [int]$collapsedWidth
        StartWidth         = [int]$collapsedWidth
        Step               = 0
        Items              = @{}
        ActiveItemId       = "Home"
        SettingsBtn        = $null
        Separator          = $null
        ExpandedWidth      = [int]$expandedWidth
        CollapsedWidth     = [int]$collapsedWidth
        ItemHeight         = [int]$itemHeight
        RailPadding        = [int]$railPadding
        IconSize           = [int]$iconSize
        IconLabelGap       = [int]$iconLabelGap
        ItemExpandedWidth  = [int]$itemExpandedWidth
        ItemCollapsedWidth = [int]$itemCollapsedWidth
        AnimationDuration  = [int]$script:NavRail_AnimationDuration
        AnimationSteps     = [int]$script:NavRail_AnimationSteps
        Theme              = $Theme
        ThemeColors        = $themeColors
        OnWidthChange      = $OnWidthChange
    }
    $rail.Tag = $state

    # Notify initial width (collapsed).
    if ($state.OnWidthChange) { & $state.OnWidthChange ([int]$collapsedWidth) }

    # ==========================================
    # LAYOUT: TableLayoutPanel (nav items on top, settings at bottom)
    # ==========================================
    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $layout.ColumnCount = 1
    $layout.RowCount = 2
    $layout.Padding = New-Object System.Windows.Forms.Padding(0)
    $layout.Margin = New-Object System.Windows.Forms.Padding(0)
    $layout.BackColor = [System.Drawing.Color]::Transparent

    # Row 0: Navigation items (Percent - fills available space)
    [void]$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))
    # Row 1: Settings (AutoSize - anchored bottom)
    [void]$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize)))

    $rail.Controls.Add($layout)

    # ==========================================
    # NAVIGATION ITEMS SECTION (Row 0)
    # ==========================================
    $navItemsPanel = New-Object System.Windows.Forms.Panel
    $navItemsPanel.Name = "NavItemsPanel"
    $navItemsPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $navItemsPanel.Padding = New-Object System.Windows.Forms.Padding($railPadding, $railPadding, $railPadding, 0)
    $navItemsPanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $navItemsPanel.BackColor = [System.Drawing.Color]::Transparent

    $navFlow = New-Object System.Windows.Forms.FlowLayoutPanel
    $navFlow.Name = "NavFlowPanel"
    $navFlow.Dock = [System.Windows.Forms.DockStyle]::Top
    $navFlow.AutoSize = $true
    $navFlow.FlowDirection = [System.Windows.Forms.FlowDirection]::TopDown
    $navFlow.WrapContents = $false
    $navFlow.Padding = New-Object System.Windows.Forms.Padding(0)
    $navFlow.Margin = New-Object System.Windows.Forms.Padding(0)
    $navFlow.BackColor = [System.Drawing.Color]::Transparent

    $navItemsPanel.Controls.Add($navFlow)
    $layout.Controls.Add($navItemsPanel, 0, 0)

    # Navigation items definition (order preserved in both states).
    $navItems = @(
        @{ Id = "Home"; Label = "Home"; Icon = "home"; TargetView = "Home" },
        @{ Id = "Profiles"; Label = "Profiles"; Icon = "profiles"; TargetView = "Profiles" },
        @{ Id = "Apps"; Label = "Apps"; Icon = "apps"; TargetView = "Apps" },
        @{ Id = "AddYourLinks"; Label = "Add your Links"; Icon = "apps"; TargetView = "AddYourLinks" },
        @{ Id = "Updates"; Label = "Updates"; Icon = "updates"; TargetView = "Updates" },
        @{ Id = "Appearance"; Label = "Appearance"; Icon = "appearance"; TargetView = "Appearance" },
        @{ Id = "Wallpapers"; Label = "Wallpapers"; Icon = "wallpapers"; TargetView = "Wallpapers" },
        @{ Id = "Logs"; Label = "Logs"; Icon = "logs"; TargetView = "Logs" }
    )

    foreach ($item in $navItems) {
        $btn = New-NavRailItem -Id $item.Id -Label $item.Label -IconName $item.Icon -Theme $Theme `
            -ItemHeight $itemHeight -IconSize $iconSize -IconLabelGap $iconLabelGap -IconPadding $railPadding `
            -ExpandedWidth $itemExpandedWidth -CollapsedWidth $itemCollapsedWidth -OnClick ({
                param($sender, $e)
                if ($OnItemClick) {
                    & $OnItemClick $item.TargetView
                }
            }).GetNewClosure()
        $btn.SetExpanded($false)
        $btn.SetActive($item.Id -eq "Home")
        $navFlow.Controls.Add($btn)
        $state.Items[$item.Id] = $btn
    }

    # ==========================================
    # SETTINGS SECTION (Row 1 - anchored bottom)
    # ==========================================
    $settingsPanel = New-Object System.Windows.Forms.Panel
    $settingsPanel.Name = "SettingsPanel"
    $settingsPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $settingsPanel.AutoSize = $true
    $settingsPanel.Padding = New-Object System.Windows.Forms.Padding($railPadding, 0, $railPadding, $railPadding)
    $settingsPanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $settingsPanel.BackColor = [System.Drawing.Color]::Transparent

    $settingsFlow = New-Object System.Windows.Forms.FlowLayoutPanel
    $settingsFlow.AutoSize = $true
    $settingsFlow.FlowDirection = [System.Windows.Forms.FlowDirection]::TopDown
    $settingsFlow.WrapContents = $false
    $settingsFlow.Padding = New-Object System.Windows.Forms.Padding(0)
    $settingsFlow.Margin = New-Object System.Windows.Forms.Padding(0)
    $settingsFlow.BackColor = [System.Drawing.Color]::Transparent

    # Separator above settings
    $sep = New-Object System.Windows.Forms.Panel
    $sep.Height = 1
    $sep.Width = [int]$itemCollapsedWidth
    $sep.BackColor = $themeColors.SeparatorColor
    $sep.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 8)
    $settingsFlow.Controls.Add($sep)
    $state.Separator = $sep

    # Settings button (unified item, icon-only when collapsed)
    $settingsBtn = New-NavRailItem -Id "Settings" -Label "Settings" -IconName "settings" -Theme $Theme `
        -ItemHeight $itemHeight -IconSize $iconSize -IconLabelGap $iconLabelGap -IconPadding $railPadding `
        -ExpandedWidth $itemExpandedWidth -CollapsedWidth $itemCollapsedWidth -OnClick ({
            param($sender, $e)
            if ($OnSettingsClick) {
                & $OnSettingsClick $sender $e
            }
        }).GetNewClosure()
    $settingsBtn.SetExpanded($false)
    $settingsFlow.Controls.Add($settingsBtn)
    $state.SettingsBtn = $settingsBtn

    $settingsPanel.Controls.Add($settingsFlow)
    $layout.Controls.Add($settingsPanel, 0, 1)

    # ==========================================
    # PUBLIC METHODS
    # ==========================================

    $rail | Add-Member -MemberType ScriptMethod -Name SetActiveItem -Value {
        param([string]$ItemId)
        $railState = $this.Tag
        $railState.ActiveItemId = $ItemId
        foreach ($kvp in $railState.Items.GetEnumerator()) {
            $kvp.Value.SetActive($kvp.Key -eq $ItemId)
        }
        if ($ItemId -eq "Settings") {
            $railState.SettingsBtn.SetActive($true)
        }
        else {
            $railState.SettingsBtn.SetActive($false)
        }
    } | Out-Null

    $rail | Add-Member -MemberType ScriptProperty -Name ActiveItem -Value {
        return $this.Tag.ActiveItemId
    } | Out-Null

    $rail | Add-Member -MemberType ScriptMethod -Name Toggle -Value {
        Toggle-NavRail -Rail $this
    } | Out-Null

    $rail | Add-Member -MemberType ScriptMethod -Name SetExpanded -Value {
        param([bool]$Expanded)
        $railState = $this.Tag
        if ($Expanded -ne $railState.IsExpanded) {
            Toggle-NavRail -Rail $this
        }
    } | Out-Null

    $rail | Add-Member -MemberType ScriptMethod -Name UpdateTheme -Value {
        param([string]$Theme)
        $railState = $this.Tag
        $newColors = $global:NavRailContainerThemes[$Theme]
        if (-not $newColors) {
            $Theme = "Light"
            $newColors = $global:NavRailContainerThemes["Light"]
        }
        $railState.Theme = $Theme
        $railState.ThemeColors = $newColors

        $this.BackColor = $newColors.BackColor
        $railState.Separator.BackColor = $newColors.SeparatorColor

        foreach ($btn in $railState.Items.Values) {
            $btn.UpdateTheme($Theme)
        }
        $railState.SettingsBtn.UpdateTheme($Theme)
        $this.Invalidate()
    } | Out-Null

    $rail | Add-Member -MemberType ScriptMethod -Name GetItemIds -Value {
        $railState = $this.Tag
        return ($railState.Items.Keys + @("Settings"))
    } | Out-Null

    $rail | Add-Member -MemberType ScriptMethod -Name GetItem -Value {
        param([string]$Id)
        $railState = $this.Tag
        if ($Id -eq "Settings") {
            return $railState.SettingsBtn
        }
        return $railState.Items[$Id]
    } | Out-Null

    return $rail
}

# Toggle navigation rail with a smooth, non-blocking width transition.
function Toggle-NavRail {
    param(
        [System.Windows.Forms.Control]$Rail
    )

    $state = $Rail.Tag
    if ($state.IsAnimating) { return }

    $targetWidth = if ($state.IsExpanded) { [int]$state.CollapsedWidth } else { [int]$state.ExpandedWidth }

    $state.IsAnimating = $true
    $state.IsExpanded = -not $state.IsExpanded
    $state.TargetWidth = $targetWidth
    $state.StartWidth = [int]$Rail.Width
    $state.Step = 0

    # Update item expanded flags immediately (label visibility / alignment).
    foreach ($btn in $state.Items.Values) {
        $btn.SetExpanded($state.IsExpanded)
    }
    $state.SettingsBtn.SetExpanded($state.IsExpanded)

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = [math]::Max(1, [math]::Floor($state.AnimationDuration / $state.AnimationSteps))

    $timer.add_Tick({
        $railState = $Rail.Tag
        $railState.Step++
        $progress = $railState.Step / $railState.AnimationSteps
        # Ease-out cubic
        $eased = 1 - [math]::Pow(1 - $progress, 3)
        $currentWidth = [int][math]::Round($railState.StartWidth + ($railState.TargetWidth - $railState.StartWidth) * $eased)

        $Rail.Width = $currentWidth

        # Keep the outer layout column in sync with the rail width.
        if ($railState.OnWidthChange) {
            & $railState.OnWidthChange ([int]$currentWidth)
        }

        # Resize items + separator to follow the rail.
        $itemWidth = [int]($currentWidth - (2 * $railState.RailPadding))
        foreach ($btn in $railState.Items.Values) {
            $btn.SetWidth($itemWidth)
        }
        $railState.SettingsBtn.SetWidth($itemWidth)
        $railState.Separator.Width = [int]$itemWidth

        if ($railState.Step -ge $railState.AnimationSteps) {
            $timer.Stop()
            $timer.Dispose()
            $railState.IsAnimating = $false
            $Rail.Width = [int]$railState.TargetWidth
            if ($railState.OnWidthChange) {
                & $railState.OnWidthChange ([int]$railState.TargetWidth)
            }
            $finalItemWidth = [int]($railState.TargetWidth - (2 * $railState.RailPadding))
            foreach ($btn in $railState.Items.Values) {
                $btn.SetWidth($finalItemWidth)
            }
            $railState.SettingsBtn.SetWidth($finalItemWidth)
            $railState.Separator.Width = [int]$finalItemWidth
        }
    }.GetNewClosure())

    $state.AnimationTimer = $timer
    $timer.Start()
}