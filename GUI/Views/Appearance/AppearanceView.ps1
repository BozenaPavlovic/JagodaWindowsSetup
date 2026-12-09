
<#
.SYNOPSIS
    Strawberry Windows - Appearance View.
    Displays available themes and applies them using the shared
    Core\ThemeCatalog\ThemeManager.ps1 backend.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ==========================================
# LOAD THEME BACKEND
# ==========================================

$projectRoot = $PSScriptRoot
while ($projectRoot) {
    if (Test-Path -LiteralPath (Join-Path $projectRoot "main.ps1") -PathType Leaf) { break }
    $parent = [System.IO.Path]::GetDirectoryName($projectRoot)
    if ($parent -eq $projectRoot) { $projectRoot = $null; break }
    $projectRoot = $parent
}

if ($projectRoot) {
    $themeManagerPath = Join-Path $projectRoot "Core\ThemeCatalog\ThemeManager.ps1"
    if (Test-Path -LiteralPath $themeManagerPath -PathType Leaf) {
        try { . $themeManagerPath } catch { }
    }
}

if (-not (Get-Command Invoke-Theme -ErrorAction SilentlyContinue)) {
    $fallbackThemeManager = Join-Path $PSScriptRoot "..\..\Core\ThemeCatalog\ThemeManager.ps1"
    if (Test-Path -LiteralPath $fallbackThemeManager -PathType Leaf) {
        . $fallbackThemeManager
        if (Get-Command Initialize-ThemeBackend -ErrorAction SilentlyContinue) {
            Initialize-ThemeBackend | Out-Null
        }
    }
}

if (Get-Command Initialize-ThemeBackend -ErrorAction SilentlyContinue) {
    Initialize-ThemeBackend | Out-Null
}

# ==========================================
# SHOW-APPEARANCEVIEW
# ==========================================

function Show-AppearanceView {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()

    # Theme colors with hardcoded fallback defaults
    $colors = @{
        Background     = [System.Drawing.Color]::FromArgb(250, 250, 250)
        Surface        = [System.Drawing.Color]::FromArgb(255, 255, 255)
        SurfaceHover   = [System.Drawing.Color]::FromArgb(245, 245, 247)
        Text           = [System.Drawing.Color]::FromArgb(32, 32, 36)
        TextSecondary  = [System.Drawing.Color]::FromArgb(95, 95, 102)
        TextMuted      = [System.Drawing.Color]::FromArgb(138, 138, 142)
        Border         = [System.Drawing.Color]::FromArgb(218, 218, 222)
        Accent         = [System.Drawing.Color]::FromArgb(255, 105, 180)
        TextOnAccent   = [System.Drawing.Color]::White
    }
    if (Get-Command Get-ApplicationThemeColors -ErrorAction SilentlyContinue) {
        try { $colors = Get-ApplicationThemeColors } catch { }
    }

    # Root container
    $root = New-Object System.Windows.Forms.Panel
    $root.Name = "AppearanceRoot"
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $root.AutoScroll = $true

    # Title card (visible container)
    $titleCard = New-Object System.Windows.Forms.Panel
    $titleCard.Location = New-Object System.Drawing.Point(28, 28)
    $titleCard.Size = New-Object System.Drawing.Size(420, 80)
    $titleCard.BackColor = [System.Drawing.Color]::White
    $titleCard.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

    $title = New-Object System.Windows.Forms.Label
    $title.Text = "WINDOWS THEMES"
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(16, 14)
    $title.ForeColor = $colors.Text
    $titleCard.Controls.Add($title)

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Choose an accent color for Strawberry Windows."
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(18, 46)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 11)
    $subtitle.ForeColor = $colors.TextSecondary
    $titleCard.Controls.Add($subtitle)

    $root.Controls.Add($titleCard)

    # Available themes from backend
    $availableThemes = @()
    if (Get-Command Get-ThemeCatalog -ErrorAction SilentlyContinue) {
        $availableThemes = @(Get-ThemeCatalog)
    }

    if ($availableThemes.Count -eq 0) {
        $empty = New-Object System.Windows.Forms.Label
        $empty.Text = "No themes available in the theme manager."
        $empty.AutoSize = $true
        $empty.Location = New-Object System.Drawing.Point(30, 130)
        $empty.Font = New-Object System.Drawing.Font("Segoe UI", 10)
        $empty.ForeColor = $colors.TextMuted
        $root.Controls.Add($empty)
        $ContentPanel.Controls.Add($root)
        return
    }

    # Shared selection state
    $script:APPEARANCE_SelectedTheme = $null

    # Theme buttons (positioned below title card)
    $baseY = 130
    $buttonSpacing = 70
    $themeButtons = @()

    foreach ($theme in $availableThemes) {
        # Parse accent color from hex
        $accentColor = [System.Drawing.Color]::FromArgb(255, 105, 180)
        if ($theme.Color) {
            try {
                $hex = $theme.Color.Trim().TrimStart("#")
                $val = [int]::Parse($hex, [System.Globalization.NumberStyles]::HexNumber)
                $accentColor = [System.Drawing.Color]::FromArgb($val -band 0xFFFFFF)
            }
            catch { }
        }

        $btn = New-Object System.Windows.Forms.Button
        $btn.Text = $theme.Name
        $btn.Tag = $theme
        $btn.Location = New-Object System.Drawing.Point(30, $baseY)
        $btn.Size = New-Object System.Drawing.Size(380, 56)
        $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btn.FlatAppearance.BorderSize = 2
        $btn.FlatAppearance.BorderColor = $colors.Border
        $btn.BackColor = $accentColor
        $btn.ForeColor = $colors.TextOnAccent
        $btn.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
        $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
        $btn.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

        # Accent color dot (left side)
        $dot = New-Object System.Windows.Forms.Panel
        $dot.Size = New-Object System.Drawing.Size(22, 22)
        $dot.Location = New-Object System.Drawing.Point(18, 17)
        $dot.BackColor = [System.Drawing.Color]::Transparent
        $dot.add_Paint(({
            param($sender, $e)
            $g = $e.Graphics
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $c = New-Object System.Drawing.Drawing2D.GraphicsPath
            $c.AddEllipse(0, 0, 22, 22)
            $brush = New-Object System.Drawing.SolidBrush($accentColor)
            $g.FillPath($brush, $c)
            $brush.Dispose()
            $c.Dispose()
        }).GetNewClosure())
        $btn.Controls.Add($dot)

        # Theme name label (right of dot)
        $nameLabel = New-Object System.Windows.Forms.Label
        $nameLabel.Text = $theme.Name
        $nameLabel.Location = New-Object System.Drawing.Point(52, 17)
        $nameLabel.AutoSize = $true
        $nameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
        $nameLabel.ForeColor = $colors.TextOnAccent
        $nameLabel.BackColor = [System.Drawing.Color]::Transparent
        $btn.Controls.Add($nameLabel)

        # Forward clicks from child controls to button
        $dot.Add_Click($btn.Click)
        $nameLabel.Add_Click($btn.Click)

        $btn.Add_Click({
            $script:APPEARANCE_SelectedTheme = $this.Tag

            # Unselect all others
            foreach ($b in $themeButtons) {
                $b.BackColor = $b.Tag["AccentColor"]
                $b.ForeColor = $colors.TextOnAccent
                $b.FlatAppearance.BorderColor = $colors.Border
            }

            # Select this one
            $this.BackColor = $colors.AccentHover
            $this.ForeColor = $colors.TextOnAccent
            $this.FlatAppearance.BorderColor = $colors.Accent

            $applyBtn.Enabled = $true
        }.GetNewClosure())

        # Store accent color for reset
        $btn.Tag["AccentColor"] = $accentColor

        $root.Controls.Add($btn)
        $themeButtons += $btn

        $baseY += $buttonSpacing
    }

    # Apply / Close button panel (below theme buttons)
    $buttonPanelY = $baseY + 20
    $buttonPanel = New-Object System.Windows.Forms.Panel
    $buttonPanel.Name = "AppearanceButtons"
    $buttonPanel.Location = New-Object System.Drawing.Point(28, $buttonPanelY)
    $buttonPanel.Size = New-Object System.Drawing.Size(420, 44)
    $buttonPanel.BackColor = [System.Drawing.Color]::Transparent

    $applyBtn = New-Object System.Windows.Forms.Button
    $applyBtn.Text = "Apply Theme"
    $applyBtn.Location = New-Object System.Drawing.Point(0, 0)
    $applyBtn.Size = New-Object System.Drawing.Size(150, 36)
    $applyBtn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $applyBtn.FlatAppearance.BorderSize = 0
    $applyBtn.BackColor = $colors.Accent
    $applyBtn.ForeColor = $colors.TextOnAccent
    $applyBtn.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $applyBtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $applyBtn.Enabled = $false
    $buttonPanel.Controls.Add($applyBtn)

    $closeBtn = New-Object System.Windows.Forms.Button
    $closeBtn.Text = "Close"
    $closeBtn.Location = New-Object System.Drawing.Point(160, 0)
    $closeBtn.Size = New-Object System.Drawing.Size(110, 36)
    $closeBtn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $closeBtn.FlatAppearance.BorderSize = 0
    $closeBtn.BackColor = [System.Drawing.Color]::Transparent
    $closeBtn.ForeColor = $colors.Text
    $closeBtn.Font = New-Object System.Drawing.Font("Segoe UI", 10)
    $closeBtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $closeBtn.Add_Click({
        $script:APPEARANCE_SelectedTheme = $null
    }).GetNewClosure()
    $buttonPanel.Controls.Add($closeBtn)

    $root.Controls.Add($buttonPanel)

    # Apply click handler
    $applyBtn.Add_Click({
        if ($null -eq $script:APPEARANCE_SelectedTheme) {
            [System.Windows.Forms.MessageBox]::Show(
                "Please select a theme first.",
                "Appearance",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
            return
        }

        $themeId = [string]$script:APPEARANCE_SelectedTheme.Id
        $themeName = [string]$script:APPEARANCE_SelectedTheme.Name

        try {
            Invoke-Theme -ThemeId $themeId

            [System.Windows.Forms.MessageBox]::Show(
                "$themeName theme applied successfully.",
                "Appearance",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            ) | Out-Null
        }
        catch {
            [System.Windows.Forms.MessageBox]::Show(
                "Failed to apply $themeName theme:`n$($_.Exception.Message)",
                "Appearance",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            ) | Out-Null
        }
    }).GetNewClosure()

    $ContentPanel.Controls.Add($root)
}
