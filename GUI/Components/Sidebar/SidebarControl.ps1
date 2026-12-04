<#
.SYNOPSIS
    Strawberry Windows - Sidebar Control.
    Sidebar layout with navigation items and active state management.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load NavigationItem model
$navItemPath = Join-Path $PSScriptRoot "..\..\Models\Navigation\NavigationItem.ps1"
if (Test-Path -LiteralPath $navItemPath -PathType Leaf) {
    . $navItemPath
}

# Color utilities for theme-aware colors
$colorUtilsPath = Join-Path $PSScriptRoot "..\..\Utilities\ColorUtilities.ps1"
if (Test-Path -LiteralPath $colorUtilsPath -PathType Leaf) {
    . $colorUtilsPath
}

# Sidebar theme colors
$script:SidebarThemes = @{
    Light = @{
        BackColor       = [System.Drawing.Color]::FromArgb(245, 245, 245)
        ItemBackColor   = [System.Drawing.Color]::Transparent
        ItemHoverColor  = [System.Drawing.Color]::FromArgb(230, 230, 230)
        ItemActiveColor = [System.Drawing.Color]::FromArgb(210, 210, 210)
        ItemForeColor   = [System.Drawing.Color]::FromArgb(32, 32, 36)
        ItemHoverFore   = [System.Drawing.Color]::FromArgb(0, 0, 0)
        SeparatorColor  = [System.Drawing.Color]::FromArgb(220, 220, 220)
    }
    Dark = @{
        BackColor       = [System.Drawing.Color]::FromArgb(32, 32, 36)
        ItemBackColor   = [System.Drawing.Color]::Transparent
        ItemHoverColor  = [System.Drawing.Color]::FromArgb(60, 60, 60)
        ItemActiveColor = [System.Drawing.Color]::FromArgb(80, 80, 80)
        ItemForeColor   = [System.Drawing.Color]::FromArgb(220, 220, 220)
        ItemHoverFore   = [System.Drawing.Color]::FromArgb(255, 255, 255)
        SeparatorColor  = [System.Drawing.Color]::FromArgb(60, 60, 60)
    }
}

$script:CurrentSidebarTheme = "Light"
$script:NavButtons = @{}

# Create sidebar control with navigation items
function New-SidebarControl {
    param(
        [string]$Theme = "Light",
        [scriptblock]$OnItemClick
    )

    $script:CurrentSidebarTheme = $Theme
    $themeColors = $script:SidebarThemes[$Theme]

    $sidebar = New-Object System.Windows.Forms.Panel
    $sidebar.Dock = [System.Windows.Forms.DockStyle]::Fill
    $sidebar.Width = 240
    $sidebar.BackColor = $themeColors.BackColor
    $sidebar.Padding = New-Object System.Windows.Forms.Padding(8, 16, 8, 16)

    # FlowLayoutPanel for vertical stack of nav items
    $navPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $navPanel.Dock = [System.Windows.Forms.DockStyle]::Top
    $navPanel.AutoSize = $true
    $navPanel.FlowDirection = [System.Windows.Forms.FlowDirection]::TopDown
    $navPanel.WrapContents = $false
    $navPanel.Padding = New-Object System.Windows.Forms.Padding(0)
    $navPanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $navPanel.BackColor = [System.Drawing.Color]::Transparent

    $sidebar.Controls.Add($navPanel)

    # Navigation items definition (using text labels instead of emojis)
    $navItems = @(
        @{ Id = "Home"; Label = "Home"; Icon = ""; TargetView = "Home" },
        @{ Id = "Apps"; Label = "Apps"; Icon = ""; TargetView = "Apps" },
        @{ Id = "Profiles"; Label = "Profiles"; Icon = ""; TargetView = "Profiles" },
        @{ Id = "Wallpapers"; Label = "Wallpapers"; Icon = ""; TargetView = "Wallpapers" },
        @{ Id = "Updates"; Label = "Updates"; Icon = ""; TargetView = "Updates" },
        @{ Id = "Logs"; Label = "Logs"; Icon = ""; TargetView = "Logs" }
    )

    foreach ($item in $navItems) {
        $btn = New-SidebarNavButton -Item $item -ThemeColors $themeColors -OnClick {
            param($sender, $e)
            if ($OnItemClick) {
                & $OnItemClick $item.TargetView
            }
        }
        $navPanel.Controls.Add($btn)
        $script:NavButtons[$item.Id] = $btn
    }

    # Method to set active navigation item
    $sidebar | Add-Member -MemberType ScriptMethod -Name SetActiveItem -Value {
        param([string]$ItemId)
        foreach ($kvp in $script:NavButtons.GetEnumerator()) {
            $btn = $kvp.Value
            $btn.SetActive($kvp.Key -eq $ItemId)
        }
    }

    # Method to update theme
    $sidebar | Add-Member -MemberType ScriptMethod -Name UpdateTheme -Value {
        param([string]$Theme)
        $script:CurrentSidebarTheme = $Theme
        $newColors = $script:SidebarThemes[$Theme]
        $this.BackColor = $newColors.BackColor

        foreach ($btn in $script:NavButtons.Values) {
            $btn.UpdateThemeColors($newColors.ItemBackColor, $newColors.ItemHoverColor, $newColors.ItemActiveColor, $newColors.ItemForeColor, $newColors.ItemHoverFore)
        }

        $this.Invalidate()
    }

    return $sidebar
}

# Create a navigation button for sidebar
function New-SidebarNavButton {
    param(
        [hashtable]$Item,
        [hashtable]$ThemeColors,
        [scriptblock]$OnClick
    )

    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = "  $($Item.Label)"
    $btn.AutoSize = $false
    $btn.Size = New-Object System.Drawing.Size(220, 44)
    $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btn.FlatAppearance.BorderSize = 0
    $btn.FlatAppearance.MouseOverBackColor = $ThemeColors.ItemHoverColor
    $btn.FlatAppearance.MouseDownBackColor = $ThemeColors.ItemActiveColor
    $btn.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $btn.ForeColor = $ThemeColors.ItemForeColor
    $btn.BackColor = $ThemeColors.ItemBackColor
    $btn.Margin = New-Object System.Windows.Forms.Padding(0, 2, 0, 2)
    $btn.Padding = New-Object System.Windows.Forms.Padding(12, 0, 0, 0)
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand

    # Store theme colors for updates
    $script:DefaultBackColor = $ThemeColors.ItemBackColor
    $script:HoverBackColor = $ThemeColors.ItemHoverColor
    $script:ActiveBackColor = $ThemeColors.ItemActiveColor
    $script:DefaultForeColor = $ThemeColors.ItemForeColor
    $script:HoverForeColor = $ThemeColors.ItemHoverFore
    $script:IsActive = $false

    $btn.add_MouseEnter({
        if (-not $script:IsActive) {
            $this.BackColor = $script:HoverBackColor
            $this.ForeColor = $script:HoverForeColor
        }
    })

    $btn.add_MouseLeave({
        if (-not $script:IsActive) {
            $this.BackColor = $script:DefaultBackColor
            $this.ForeColor = $script:DefaultForeColor
        }
    })

    if ($OnClick) {
        $btn.add_Click($OnClick)
    }

    # Method to update colors for theme changes
    $btn | Add-Member -MemberType ScriptMethod -Name UpdateThemeColors -Value {
        param(
            [System.Drawing.Color]$BackColor,
            [System.Drawing.Color]$HoverBackColor,
            [System.Drawing.Color]$ActiveBackColor,
            [System.Drawing.Color]$ForeColor,
            [System.Drawing.Color]$HoverForeColor
        )
        $script:DefaultBackColor = $BackColor
        $script:HoverBackColor = $HoverBackColor
        $script:ActiveBackColor = $ActiveBackColor
        $script:DefaultForeColor = $ForeColor
        $script:HoverForeColor = $HoverForeColor

        if (-not $script:IsActive) {
            $this.BackColor = $BackColor
            $this.ForeColor = $ForeColor
        }
    } | Out-Null

    # Method to set active state
    $btn | Add-Member -MemberType ScriptMethod -Name SetActive -Value {
        param([bool]$Active)
        $script:IsActive = $Active
        if ($Active) {
            $this.BackColor = $script:ActiveBackColor
            $this.ForeColor = $script:HoverForeColor
            $this.Font = New-Object System.Drawing.Font($this.Font, [System.Drawing.FontStyle]::Bold)
        }
        else {
            $this.BackColor = $script:DefaultBackColor
            $this.ForeColor = $script:DefaultForeColor
            $this.Font = New-Object System.Drawing.Font($this.Font, [System.Drawing.FontStyle]::Regular)
        }
    } | Out-Null

    return $btn
}