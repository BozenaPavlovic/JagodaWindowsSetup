<#
.SYNOPSIS
    Strawberry Windows - Toolbar Control.
    Global application toolbar with branding, navigation, and settings access.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load toolbar button component
$toolbarButtonPath = Join-Path $PSScriptRoot "ToolbarButton.ps1"
if (Test-Path -LiteralPath $toolbarButtonPath -PathType Leaf) {
    . $toolbarButtonPath
}

# Color utilities for theme-aware colors
$colorUtilsPath = Join-Path $PSScriptRoot "..\..\Utilities\ColorUtilities.ps1"
if (Test-Path -LiteralPath $colorUtilsPath -PathType Leaf) {
    . $colorUtilsPath
}
else {
    # Fallback inline function
    function Convert-HexToColor {
        param([string]$Hex)
        $hex = $Hex.TrimStart('#')
        return [System.Drawing.Color]::FromArgb(
            [int]("0x" + $hex.Substring(0, 2)),
            [int]("0x" + $hex.Substring(2, 2)),
            [int]("0x" + $hex.Substring(4, 2))
        )
    }
}

# ==========================================
# TOOLBAR THEME COLORS
# ==========================================

$script:ToolbarThemes = @{
    Light = @{
        BackColor        = [System.Drawing.Color]::FromArgb(255, 255, 255)
        BorderColor      = [System.Drawing.Color]::FromArgb(230, 230, 230)
        BrandForeColor   = [System.Drawing.Color]::FromArgb(32, 32, 36)
        BrandAccentColor = (Convert-HexToColor -Hex "#FF69B4")
        ButtonDefault    = [System.Drawing.Color]::Transparent
        ButtonHover      = [System.Drawing.Color]::FromArgb(230, 230, 230)
        ButtonPressed    = [System.Drawing.Color]::FromArgb(210, 210, 210)
        ButtonForeColor  = [System.Drawing.Color]::FromArgb(32, 32, 36)
        ButtonHoverFore  = [System.Drawing.Color]::FromArgb(0, 0, 0)
        SeparatorColor   = [System.Drawing.Color]::FromArgb(230, 230, 230)
    }
    Dark = @{
        BackColor        = [System.Drawing.Color]::FromArgb(32, 32, 36)
        BorderColor      = [System.Drawing.Color]::FromArgb(60, 60, 60)
        BrandForeColor   = [System.Drawing.Color]::FromArgb(255, 255, 255)
        BrandAccentColor = (Convert-HexToColor -Hex "#FF69B4")
        ButtonDefault    = [System.Drawing.Color]::Transparent
        ButtonHover      = [System.Drawing.Color]::FromArgb(60, 60, 60)
        ButtonPressed    = [System.Drawing.Color]::FromArgb(80, 80, 80)
        ButtonForeColor  = [System.Drawing.Color]::FromArgb(220, 220, 220)
        ButtonHoverFore  = [System.Drawing.Color]::FromArgb(255, 255, 255)
        SeparatorColor   = [System.Drawing.Color]::FromArgb(60, 60, 60)
    }
}

$script:CurrentToolbarTheme = "Light"

# ==========================================
# TOOLBAR CREATION
# ==========================================

function New-ToolbarControl {
    param(
        [string]$Theme = "Light",
        [scriptblock]$OnSettingsClick,
        [scriptblock]$OnNavigationClick
    )

    $script:CurrentToolbarTheme = $Theme
    $themeColors = $script:ToolbarThemes[$Theme]

    # Main ToolStrip - ToolStrip is a Control, can be added directly to Panel
    $toolbar = New-Object System.Windows.Forms.ToolStrip
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Fill
    $toolbar.Height = 48
    $toolbar.GripStyle = [System.Windows.Forms.ToolStripGripStyle]::Hidden
    $toolbar.RenderMode = [System.Windows.Forms.ToolStripRenderMode]::Professional
    $toolbar.BackColor = $themeColors.BackColor
    $toolbar.Padding = New-Object System.Windows.Forms.Padding(8, 0, 8, 0)
    $toolbar.Stretch = $true

    # Custom renderer for clean look
    $toolbar.Renderer = New-Object CustomToolbarRenderer

    # ==========================================
    # BRANDING AREA (Left)
    # ==========================================

    $brandPanel = New-Object System.Windows.Forms.Panel
    $brandPanel.AutoSize = $true
    $brandPanel.BackColor = [System.Drawing.Color]::Transparent
    $brandPanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $brandPanel.Padding = New-Object System.Windows.Forms.Padding(0)

    # Logo (colored square with text)
    $logoLabel = New-Object System.Windows.Forms.Label
    $logoLabel.Text = "SW"
    $logoLabel.AutoSize = $false
    $logoLabel.Size = New-Object System.Drawing.Size(32, 32)
    $logoLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $logoLabel.Font = New-Object System.Drawing.Font($logoLabel.Font.FontFamily, 14, [System.Drawing.FontStyle]::Bold)
    $logoLabel.ForeColor = [System.Drawing.Color]::White
    $logoLabel.BackColor = $themeColors.BrandAccentColor
    $logoLabel.Margin = New-Object System.Windows.Forms.Padding(0, 0, 10, 0)
    $logoLabel.Padding = New-Object System.Windows.Forms.Padding(0)

    # App title
    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Text = "STRAWBERRY WINDOWS"
    $titleLabel.AutoSize = $true
    $titleLabel.Font = New-Object System.Drawing.Font($titleLabel.Font.FontFamily, 11, [System.Drawing.FontStyle]::Bold)
    $titleLabel.ForeColor = $themeColors.BrandForeColor
    $titleLabel.BackColor = [System.Drawing.Color]::Transparent
    $titleLabel.Margin = New-Object System.Windows.Forms.Padding(0)
    $titleLabel.Padding = New-Object System.Windows.Forms.Padding(0, 4, 0, 0)

    [void]$brandPanel.Controls.Add($logoLabel)
    [void]$brandPanel.Controls.Add($titleLabel)
    $titleLabel.Location = New-Object System.Drawing.Point(34, 4)

    $brandHost = New-Object System.Windows.Forms.ToolStripControlHost($brandPanel)
    $brandHost.Margin = New-Object System.Windows.Forms.Padding(0, 4, 16, 4)
    $brandHost.AutoSize = $true
    [void]$toolbar.Items.Add($brandHost)

    # ==========================================
    # NAVIGATION BUTTONS (Left-Center)
    # ==========================================

    $navItems = @(
        @{ Name = "Home"; Text = "Home"; ToolTip = "Home (Ctrl+1)"; Tag = "Home" },
        @{ Name = "Apps"; Text = "Apps"; ToolTip = "Applications (Ctrl+2)"; Tag = "Apps" },
        @{ Name = "Profiles"; Text = "Profiles"; ToolTip = "Profiles (Ctrl+3)"; Tag = "Profiles" },
        @{ Name = "Wallpapers"; Text = "Wallpapers"; ToolTip = "Wallpapers (Ctrl+4)"; Tag = "Wallpapers" },
        @{ Name = "Updates"; Text = "Updates"; ToolTip = "Updates (Ctrl+5)"; Tag = "Updates" },
        @{ Name = "Logs"; Text = "Logs"; ToolTip = "Logs (Ctrl+6)"; Tag = "Logs" }
    )

    $script:NavButtons = @{}

    foreach ($item in $navItems) {
        $btn = New-ToolbarButton -Text $item.Text -ToolTip $item.ToolTip -Name $item.Name -OnClick {
            param($sender, $e)
            if ($OnNavigationClick) {
                & $OnNavigationClick $sender $e $item.Tag
            }
        }
        $btn.UpdateThemeColors($themeColors.ButtonDefault, $themeColors.ButtonHover, $themeColors.ButtonPressed, $themeColors.ButtonForeColor, $themeColors.ButtonHoverFore)
        [void]$toolbar.Items.Add($btn)
        $script:NavButtons[$item.Tag] = $btn
    }

    # Separator before settings
    $sep = New-ToolbarSeparator
    $sep.BackColor = $themeColors.SeparatorColor
    $sep.ForeColor = $themeColors.SeparatorColor
    [void]$toolbar.Items.Add($sep)

    # ==========================================
    # SPACER (Pushes settings to right)
    # ==========================================

    $spacerControl = New-Object System.Windows.Forms.Control
    $spacerControl.Dock = [System.Windows.Forms.DockStyle]::Fill
    $spacerControl.BackColor = $themeColors.BackColor
    
    $spacer = New-Object System.Windows.Forms.ToolStripControlHost($spacerControl)
    $spacer.AutoSize = $false
    $spacer.Size = New-Object System.Drawing.Size(1, 1)
    [void]$toolbar.Items.Add($spacer)

    # ==========================================
    # SETTINGS BUTTON (Right)
    # ==========================================

    $settingsBtn = New-ToolbarButton -Text "⚙" -ToolTip "Settings (Ctrl+,)" -Name "Settings" -DisplayStyle ([System.Windows.Forms.ToolStripItemDisplayStyle]::Text) -OnClick {
        param($sender, $e)
        if ($OnSettingsClick) {
            & $OnSettingsClick $sender $e
        }
    }
    $settingsBtn.Font = New-Object System.Drawing.Font($settingsBtn.Font.FontFamily, 14, [System.Drawing.FontStyle]::Regular)
    $settingsBtn.Size = New-Object System.Drawing.Size(48, 36)
    $settingsBtn.UpdateThemeColors($themeColors.ButtonDefault, $themeColors.ButtonHover, $themeColors.ButtonPressed, $themeColors.ButtonForeColor, $themeColors.ButtonHoverFore)
    $settingsBtn.Margin = New-Object System.Windows.Forms.Padding(4, 4, 0, 4)
    [void]$toolbar.Items.Add($settingsBtn)

    # ==========================================
    # PUBLIC METHODS ATTACHED TO TOOLBAR
    # ==========================================

    # Set active navigation item
    $toolbar | Add-Member -MemberType ScriptMethod -Name SetActiveNav -Value {
        param([string]$NavTag)
        foreach ($kvp in $script:NavButtons.GetEnumerator()) {
            $btn = $kvp.Value
            $btn.SetActive($kvp.Key -eq $NavTag)
        }
    }

    # Update theme
    $toolbar | Add-Member -MemberType ScriptMethod -Name UpdateTheme -Value {
        param([string]$Theme)
        $script:CurrentToolbarTheme = $Theme
        $newColors = $script:ToolbarThemes[$Theme]
        $this.BackColor = $newColors.BackColor

        # Update brand colors
        $brandHost = $this.Items[0]
        $brandPanel = $brandHost.Control
        $logoLabel = $brandPanel.Controls[0]
        $titleLabel = $brandPanel.Controls[1]
        $logoLabel.BackColor = $newColors.BrandAccentColor
        $titleLabel.ForeColor = $newColors.BrandForeColor

        # Update nav buttons
        foreach ($btn in $script:NavButtons.Values) {
            $btn.UpdateThemeColors($newColors.ButtonDefault, $newColors.ButtonHover, $newColors.ButtonPressed, $newColors.ButtonForeColor, $newColors.ButtonHoverFore)
        }

        # Update settings button
        $settingsBtn = $this.Items[$this.Items.Count - 1]
        $settingsBtn.UpdateThemeColors($newColors.ButtonDefault, $newColors.ButtonHover, $newColors.ButtonPressed, $newColors.ButtonForeColor, $newColors.ButtonHoverFore)

        # Update separator
        $sep = $this.Items[$this.Items.Count - 3]
        $sep.BackColor = $newColors.SeparatorColor
        $sep.ForeColor = $newColors.SeparatorColor

        # Update spacer
        $spacer = $this.Items[$this.Items.Count - 2]
        $spacer.Control.BackColor = $newColors.BackColor

        $this.Invalidate()
    }

    # Get navigation buttons
    $toolbar | Add-Member -MemberType ScriptMethod -Name GetNavButtons -Value {
        return $script:NavButtons
    }

    return $toolbar
}

# ==========================================
# CUSTOM RENDERER FOR CLEAN TOOLSTRIP
# ==========================================

class CustomToolbarRenderer : System.Windows.Forms.ToolStripProfessionalRenderer {
    CustomToolbarRenderer() {
        $this.RoundedEdges = $false
    }

    [void] OnRenderToolStripBorder([System.Windows.Forms.ToolStripRenderEventArgs]$e) {
        # No border
    }

    [void] OnRenderToolStripBackground([System.Windows.Forms.ToolStripRenderEventArgs]$e) {
        $g = $e.Graphics
        $bounds = $e.AffectedBounds
        $brush = New-Object System.Drawing.SolidBrush($e.ToolStrip.BackColor)
        $g.FillRectangle($brush, $bounds)
        $brush.Dispose()
    }

    [void] OnRenderButtonBackground([System.Windows.Forms.ToolStripItemRenderEventArgs]$e) {
        $g = $e.Graphics
        $bounds = New-Object System.Drawing.Rectangle(0, 0, $e.Item.Width, $e.Item.Height)

        if ($e.Item.Pressed -or $e.Item.Selected) {
            # Handled by button's own mouse events
        }
        else {
            $brush = New-Object System.Drawing.SolidBrush($e.Item.BackColor)
            $g.FillRectangle($brush, $bounds)
            $brush.Dispose()
        }
    }

    [void] OnRenderItemText([System.Windows.Forms.ToolStripItemTextRenderEventArgs]$e) {
        $textColor = $e.Item.ForeColor
        $e.TextColor = $textColor
        $this.Base_OnRenderItemText($e)
    }

    [void] OnRenderSeparator([System.Windows.Forms.ToolStripSeparatorRenderEventArgs]$e) {
        $g = $e.Graphics
        $bounds = New-Object System.Drawing.Rectangle(0, 4, $e.Item.Width, 1)
        $pen = New-Object System.Drawing.Pen($e.ToolStrip.ForeColor)
        $g.DrawLine($pen, $bounds.X, $bounds.Y + $bounds.Height / 2, $bounds.X + $bounds.Width, $bounds.Y + $bounds.Height / 2)
        $pen.Dispose()
    }
}