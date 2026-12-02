<#
.SYNOPSIS
    Wallpaper Manager Controller (WPF).

.DESCRIPTION
    Coordinates wallpaper selection and apply for the Wallpaper Manager.
    Delegates to WallpaperManagerModel for file list and apply operations.
#>

function Initialize-WpfWallpaperManagerController {

    param(
        [Parameter(Mandatory)]
        [System.Windows.Window]$Window
    )

    # ==========================================
    # PATHS
    # ==========================================

    $wpfRoot = $script:WpfRoot

    # ==========================================
    # MODEL
    # ==========================================

    $modelPath = Join-Path $wpfRoot "Models\WallpaperManagerModel.ps1"
    if (Test-Path -LiteralPath $modelPath -PathType Leaf) {
        . $modelPath
    }

    # ==========================================
    # UI ELEMENTS
    # ==========================================

    $listBox = $Window.FindName("WallpaperListBox")
    $previewLabel = $Window.FindName("PreviewLabel")
    $applyBtn = $Window.FindName("ApplyButton")
    $closeBtn = $Window.FindName("CloseButton")

    # ==========================================
    # INITIALIZE BACKEND
    # ==========================================

    Initialize-WallpaperBackend-Wpf | Out-Null

    # ==========================================
    # LOAD WALLPAPER FILES
    # ==========================================

    $files = Get-WallpaperFiles-Wpf

    if ($files.Count -eq 0) {
        $photosFolder = $Global:PhotosFolder
        if ($previewLabel) {
            $previewLabel.Text = "No wallpaper images found in:`n$photosFolder"
        }
        if ($listBox) { $listBox.IsEnabled = $false }
        if ($applyBtn) { $applyBtn.IsEnabled = $false }
        return
    }

    if ($listBox) {
        foreach ($f in $files) {
            $listBox.Items.Add($f.Name)
        }
        $listBox.SelectedIndex = 0
    }

    if ($previewLabel) {
        $previewLabel.Text = "Double-click a wallpaper to apply"
    }

    # ==========================================
    # EVENT HANDLERS
    # ==========================================

    if ($listBox) {
        $listBox.Add_SelectionChanged({
            if ($previewLabel) {
                $previewLabel.Text = "Double-click a wallpaper to apply"
            }
        })

        $listBox.Add_MouseDoubleClick({
            if ($applyBtn) {
                $applyBtn.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
            }
        })
    }

    if ($applyBtn) {
        $applyBtn.Add_Click({
            $selectedIndex = $listBox.SelectedIndex
            if ($selectedIndex -lt 0) {
                [System.Windows.MessageBox]::Show(
                    "Please select a wallpaper first.",
                    "Wallpaper Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Warning
                ) | Out-Null
                return
            }

            $wallpaperNumber = $selectedIndex + 1

            try {
                $ErrorActionPreference = "Stop"
                Apply-Wallpaper-Wpf -WallpaperNumber $wallpaperNumber

                [System.Windows.MessageBox]::Show(
                    "Wallpaper applied successfully!",
                    "Wallpaper Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Information
                ) | Out-Null
            }
            catch {
                [System.Windows.MessageBox]::Show(
                    "Failed to apply wallpaper:`n$($_.Exception.Message)",
                    "Wallpaper Manager",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Error
                ) | Out-Null
            }
        })
    }

    if ($closeBtn) {
        $closeBtn.Add_Click({
            $Window.Close()
        })
    }
}
