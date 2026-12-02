<#
.SYNOPSIS
    Theme Manager Controller (WPF).

.DESCRIPTION
    Coordinates theme selection and apply for the Theme Manager.
    Delegates to ThemeManagerModel for catalog and apply operations.
#>

function Initialize-WpfThemeManagerController {

    param(
        [Parameter(Mandatory)]
        [System.Windows.Window]$Window
    )

    # ==========================================
    # PATHS
    # ==========================================

    $wpfRoot = $script:WpfRoot
    $projectRoot = $script:ProjectRoot

    # ==========================================
    # MODEL
    # ==========================================

    $modelPath = Join-Path $wpfRoot "Models\ThemeManagerModel.ps1"
    if (Test-Path -LiteralPath $modelPath -PathType Leaf) {
        . $modelPath
    }

    # ==========================================
    # UI ELEMENTS
    # ==========================================

    $themeButtonsPanel = $Window.FindName("ThemeButtons")
    $selectedThemeLabel = $Window.FindName("SelectedThemeLabel")
    $applyBtn = $Window.FindName("ApplyButton")
    $closeBtn = $Window.FindName("CloseButton")

    # ==========================================
    # LOAD THEME BACKEND
    # ==========================================

    Initialize-ThemeBackend-Wpf | Out-Null

    # ==========================================
    # GET AVAILABLE THEMES
    # ==========================================

    $themes = Get-AvailableThemes-Wpf

    if ($themes.Count -eq 0) {
        if ($selectedThemeLabel) {
            $selectedThemeLabel.Text = "No themes available."
        }
        if ($applyBtn) { $applyBtn.IsEnabled = $false }
        return
    }

    # ==========================================
    # STATE
    # ==========================================

    $script:ThemeManagerState = [PSCustomObject]@{
        SelectedTheme = $null
    }

    # ==========================================
    # CREATE THEME BUTTONS
    # ==========================================

    $baseY = 0
    $buttonSpacing = 52

    foreach ($theme in $themes) {
        $themeName = if ($theme.Name) { $theme.Name } else { "Theme" }
        $themeId   = if ($theme.Id) { $theme.Id } else { $themeName }

        $btn = New-Object System.Windows.Controls.Button
        $btn.Content = $themeName
        $btn.Tag = $themeId
        $btn.Height = 40
        $btn.Margin = "0,0,0,12"
        $btn.HorizontalAlignment = "Stretch"
        $btn.FontSize = 14

        # Set button background color from theme color
        if ($theme.Color) {
            try {
                $rgb = $theme.Color.TrimStart('#')
                $r = [Convert]::ToInt32($rgb.Substring(0, 2), 16)
                $g = [Convert]::ToInt32($rgb.Substring(2, 2), 16)
                $b = [Convert]::ToInt32($rgb.Substring(4, 2), 16)
                $btn.Background = [System.Windows.Media.SolidColorBrush]::new([System.Windows.Media.Color]::FromRgb($r, $g, $b))
                $btn.Foreground = [System.Windows.Media.Brushes]::White
                $btn.BorderBrush = [System.Windows.Media.Brushes]::Transparent
            }
            catch {
                # Keep default button color
            }
        }

        $btn.Add_Click({
            $script:ThemeManagerState.SelectedTheme = $themeId
            if ($selectedThemeLabel) {
                $selectedThemeLabel.Text = "Selected: $themeName"
            }
            if ($applyBtn) { $applyBtn.IsEnabled = $true }
        })

        if ($themeButtonsPanel) {
            $themeButtonsPanel.Children.Add($btn)
        }

        $baseY += $buttonSpacing
    }

    # ==========================================
    # APPLY BUTTON
    # ==========================================

    if ($applyBtn) {
        $applyBtn.Add_Click({
            $themeId = $script:ThemeManagerState.SelectedTheme
            if (-not $themeId) {
                [System.Windows.MessageBox]::Show(
                    "Please select a theme first.",
                    "Theme Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Warning
                ) | Out-Null
                return
            }

            $theme = $themes | Where-Object { $_.Id -eq $themeId } | Select-Object -First 1
            $themeName = if ($theme) { $theme.Name } else { $themeId }

            try {
                $ErrorActionPreference = "Stop"
                Apply-Theme-Wpf -ThemeId $themeId

                [System.Windows.MessageBox]::Show(
                    "$themeName theme applied successfully.",
                    "Theme Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Information
                ) | Out-Null
            }
            catch {
                [System.Windows.MessageBox]::Show(
                    "Failed to apply $themeName theme:`n$($_.Exception.Message)",
                    "Theme Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Error
                ) | Out-Null
            }
        })
    }

    # ==========================================
    # CLOSE BUTTON
    # ==========================================

    if ($closeBtn) {
        $closeBtn.Add_Click({
            $Window.Close()
        })
    }
}
