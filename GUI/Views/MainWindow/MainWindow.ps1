<#
.SYNOPSIS
    Strawberry Windows - Main Window View.
    Composition (top to bottom):
      1. Native Windows title bar (Form.Text + Form.Icon).
      2. Application toolbar (full width, square navigation toggle at left).
      3. Working area: NavigationRail (left) + Content (right).
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ==========================================
# MAIN FORM (native title bar owns branding)
# ==========================================

$script:MainForm = New-Object System.Windows.Forms.Form
$script:MainForm.Text = "STRAWBERRY WINDOWS"
$script:MainForm.Size = New-Object System.Drawing.Size(1200, 800)
$script:MainForm.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$script:MainForm.MinimumSize = New-Object System.Drawing.Size(900, 600)
$script:MainForm.BackColor = [System.Drawing.Color]::FromArgb(255, 255, 255)

# ==========================================
# WORKING AREA LAYOUT (Rail | Content)
# ==========================================

$script:LayoutPanel = New-Object System.Windows.Forms.TableLayoutPanel
$script:LayoutPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$script:LayoutPanel.ColumnCount = 2
$script:LayoutPanel.RowCount = 1
$script:LayoutPanel.Padding = New-Object System.Windows.Forms.Padding(0)
$script:LayoutPanel.Margin = New-Object System.Windows.Forms.Padding(0)

# Column 0: Navigation Rail (absolute width, follows the rail's animated width; default collapsed = 64)
[void]$script:LayoutPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 64)))
# Column 1: Content area (fills remaining)
[void]$script:LayoutPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))

# Single row: fills entire height
[void]$script:LayoutPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))

# Navigation Rail container (Column 0, Row 0)
$script:NavRailPanel = New-Object System.Windows.Forms.Panel
$script:NavRailPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$script:NavRailPanel.Margin = New-Object System.Windows.Forms.Padding(0)
$script:NavRailPanel.Padding = New-Object System.Windows.Forms.Padding(0)
$script:LayoutPanel.Controls.Add($script:NavRailPanel, 0, 0)

# Content area container (Column 1, Row 0)
$script:ContentPanel = New-Object System.Windows.Forms.Panel
$script:ContentPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$script:ContentPanel.Margin = New-Object System.Windows.Forms.Padding(0)
$script:ContentPanel.Padding = New-Object System.Windows.Forms.Padding(24)
$script:ContentPanel.BackColor = [System.Drawing.Color]::FromArgb(250, 250, 250)
$script:ContentPanel.AutoScroll = $true
$script:LayoutPanel.Controls.Add($script:ContentPanel, 1, 0)

# ==========================================
# SECONDARY TOOLBAR (shown only in Add your Links section)
# Docked at top of ContentPanel (right side only), below ApplicationToolbar.
# Tabs: "Add your link" and "Your Links"
# ==========================================

$script:SecondaryToolbar = New-SecondaryToolbar -Height 40 -OnItemClick {
    param($panelName)
    # Handled by the Add your Links view via Show-AddYourLinksView wiring.
    Write-Host "Secondary toolbar tab: $panelName" -ForegroundColor Gray
}
$script:SecondaryToolbar.Visible = $false
$script:SecondaryToolbar.Dock = [System.Windows.Forms.DockStyle]::Top
$script:ContentPanel.Controls.Add($script:SecondaryToolbar) | Out-Null

# Add working area (Fill), then ApplicationToolbar (Top) at Form level.
$script:MainForm.Controls.Add($script:LayoutPanel) | Out-Null

# ==========================================
# APPLICATION TOOLBAR (full width, below native title bar)
# Added last so it docks at the very top (just below native title bar).
# ==========================================

$script:ApplicationToolbar = New-ApplicationToolbar -Theme "Light" -OnToggleClick {
    if ($script:NavRailPanel -and $script:NavRailPanel.Controls.Count -gt 0) {
        $rail = $script:NavRailPanel.Controls[0]
        if ($rail -and ($rail | Get-Member -Name Toggle)) {
            $rail.Toggle()
        }
    }
}
$script:MainForm.Controls.Add($script:ApplicationToolbar) | Out-Null

# ==========================================
# PUBLIC ACCESSORS
# ==========================================

function Get-MainForm {
    return $script:MainForm
}

function Get-NavRailPanel {
    return $script:NavRailPanel
}

function Get-ContentPanel {
    return $script:ContentPanel
}

function Get-LayoutPanel {
    return $script:LayoutPanel
}

function Get-ApplicationToolbar {
    return $script:ApplicationToolbar
}

function Get-SecondaryToolbar {
    return $script:SecondaryToolbar
}

function Show-SecondaryToolbar {
    $script:SecondaryToolbar.Visible = $true
    $script:ContentPanel.PerformLayout()
}

function Hide-SecondaryToolbar {
    $script:SecondaryToolbar.Visible = $false
    $script:ContentPanel.PerformLayout()
}

# ==========================================
# WINDOW CONTROL
# ==========================================

function Show-MainWindow {
    [void]$script:MainForm.ShowDialog()
}

function Close-MainWindow {
    $script:MainForm.Close()
}