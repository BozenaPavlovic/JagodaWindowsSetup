<#
.SYNOPSIS
    Apps Installer Controller (WPF).

.DESCRIPTION
    Coordinates install/uninstall mode for the Apps Installer.
    Delegates to AppsInstallerModel for application and OBZ data.
#>

function Initialize-WpfAppsInstallerController {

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

    $modelPath = Join-Path $wpfRoot "Models\AppsInstallerModel.ps1"
    if (Test-Path -LiteralPath $modelPath -PathType Leaf) {
        . $modelPath
    }

    # ==========================================
    # UI ELEMENTS
    # ==========================================

    $titleText   = $Window.FindName("WindowTitleText")
    $subText     = $Window.FindName("SubtitleText")
    $obzPanel    = $Window.FindName("ObzPanel")
    $obzAppsPanel= $Window.FindName("ObzAppsPanel")
    $appsPanel   = $Window.FindName("AppsPanel")
    $backBtn     = $Window.FindName("BackButton")
    $modeBtn     = $Window.FindName("ModeToggleButton")
    $actionBtn   = $Window.FindName("ActionButton")

    # ==========================================
    # STATE
    # ==========================================

    $script:AppsInstallerState = [PSCustomObject]@{
        InstallerMode = "Install"
        ProfileName   = $null
        ObzAvailable  = $false
        StandardChecks = @()   # [PSCustomObject]@{ CheckBox=[System.Windows.Controls.CheckBox]; App=object }
        ObzChecks       = @()   # [PSCustomObject]@{ CheckBox=[System.Windows.Controls.CheckBox]; App=object }
    }

    # ==========================================
    # INITIALIZE BACKEND
    # ==========================================

    $script:AppsInstallerState.ObzAvailable = Initialize-AppsInstallerBackend-Wpf

    # ==========================================
    # HELPERS
    # ==========================================

    function Get-AppDisplayText {
        param([object]$app, [string]$mode)

        $text = if ($app.DisplayName) { $app.DisplayName } else { [string]$app.Name }

        $versionToShow = $null
        if ($mode -eq "Uninstall" -and $app.InstalledVersion) {
            $versionToShow = $app.InstalledVersion
        }
        elseif ($app.Version) {
            $versionToShow = $app.Version
        }

        if ($versionToShow) { $text += " $versionToShow" }
        if ($app.Description) { $text += "  -  $($app.Description)" }
        return $text
    }

    function Build-StandardAppList {
        param([array]$appsToDisplay, [string]$mode)

        if ($appsPanel) {
            $appsPanel.Children.Clear()
            $script:AppsInstallerState.StandardChecks = @()
        }

        if ($appsToDisplay.Count -eq 0) { return }

        $groupedApps = $appsToDisplay | Group-Object -Property {
            if ($_.Category) { $_.Category } else { "Other" }
        } | Sort-Object Name

        foreach ($group in $groupedApps) {
            $header = New-Object System.Windows.Controls.TextBlock
            $header.Text = $group.Name
            $header.FontSize = 12
            $header.FontWeight = "Bold"
            $header.Margin = "0,10,0,6"
            $header.Foreground = [System.Windows.Media.Brushes]::Gray
            if ($appsPanel) { $appsPanel.Children.Add($header) }

            foreach ($app in ($group.Group | Sort-Object Name)) {
                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.Content = Get-AppDisplayText -app $app -mode $mode
                $cb.Tag = $app
                $cb.IsChecked = $true
                $cb.Margin = "0,4,0,4"
                $cb.FontSize = 12
                if ($appsPanel) { $appsPanel.Children.Add($cb) }

                $script:AppsInstallerState.StandardChecks += [PSCustomObject]@{
                    CheckBox = $cb
                    App      = $app
                }
            }
        }
    }

    function Build-ObzAppList {
        if (-not $script:AppsInstallerState.ObzAvailable) { return }

        if ($obzAppsPanel) { $obzAppsPanel.Children.Clear() }
        $script:AppsInstallerState.ObzChecks = @()

        $obzApps = Get-OBZApps-Wpf
        if ($obzApps.Count -eq 0) { return }

        foreach ($obzApp in ($obzApps | Sort-Object Name)) {
            $cb = New-Object System.Windows.Controls.CheckBox
            $cb.Content = "$($obzApp.Name)  ($($obzApp.FileName))"
            $cb.Tag = $obzApp
            $cb.IsChecked = $true
            $cb.Margin = "0,4,0,4"
            $cb.FontSize = 12
            if ($obzAppsPanel) { $obzAppsPanel.Children.Add($cb) }

            $script:AppsInstallerState.ObzChecks += [PSCustomObject]@{
                CheckBox = $cb
                App      = $obzApp
            }
        }
    }

    function Refresh-Lists {
        # Update title/subtitle
        if ($titleText) {
            $titleText.Text = if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") {
                "UNINSTALL APPLICATIONS"
            }
            else {
                "SELECT APPLICATIONS"
            }
        }
        if ($subText) {
            $subText.Text = if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") {
                "Choose applications to uninstall."
            }
            else {
                "Choose applications to install."
            }
        }

        # Show/hide OBZ panel
        if ($obzPanel) {
            $obzPanel.Visibility = if ($script:AppsInstallerState.InstallerMode -eq "Install") { "Visible" } else { "Collapsed" }
        }

        # Build standard app list
        $appsToDisplay = @()
        if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") {
            $installed = Get-InstalledApps-Wpf
            $standardApps = Get-StandardApps-Wpf
            $seen = @{}
            foreach ($inst in $installed) {
                $found = $standardApps | Where-Object {
                    $inst.DisplayName -like "*$($_.Name)*" -or
                    $inst.DisplayName -like "*$($_.Match)*" -or
                    $inst.Name -like "*$($_.Name)*" -or
                    $inst.Name -like "*$($_.Match)*"
                } | Select-Object -First 1
                if (-not $found) { continue }

                $key = if ($null -ne $found.Number) { [string]$found.Number } else { [string]$found.Name }
                if (-not $seen.ContainsKey($key)) {
                    $entry = [PSCustomObject]@{
                        Number            = $found.Number
                        Name              = $found.Name
                        DisplayName       = $found.DisplayName
                        Category          = $found.Category
                        Version           = $found.Version
                        Description       = $found.Description
                        WingetID          = $found.WingetID
                        Match             = $found.Match
                        Publisher         = $found.Publisher
                        File              = $found.File
                        Type              = $found.Type
                        InstalledPrograms = @()
                        InstalledVersion  = $null
                    }
                    $seen[$key] = $entry
                    $appsToDisplay += $entry
                }
                $seen[$key].InstalledPrograms += $inst
                if (-not $seen[$key].InstalledVersion -and $inst.DisplayVersion) {
                    $seen[$key].InstalledVersion = $inst.DisplayVersion
                }
            }
        }
        else {
            if ($script:AppsInstallerState.ProfileName) {
                $profiles = Get-CustomProfiles-Wpf
                $profile = $profiles | Where-Object { $_.Name -eq $script:AppsInstallerState.ProfileName } | Select-Object -First 1
                if ($profile) {
                    $resolution = Resolve-ProfileApps-Wpf -Profile $profile
                    if ($resolution) { $appsToDisplay = @($resolution.Resolved) }
                }
            }
            else {
                $appsToDisplay = Get-StandardApps-Wpf
            }
        }

        Build-StandardAppList -appsToDisplay $appsToDisplay -mode $script:AppsInstallerState.InstallerMode
        Build-ObzAppList
    }

    # ==========================================
    # INITIAL LOAD
    # ==========================================

    Refresh-Lists

    # ==========================================
    # EVENT HANDLERS
    # ==========================================

    # Mode toggle
    if ($modeBtn) {
        $modeBtn.Add_Click({
            $script:AppsInstallerState.InstallerMode = if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") { "Install" } else { "Uninstall" }
            if ($modeBtn) {
                $modeBtn.Content = if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") { "Switch to Install Mode" } else { "Switch to Uninstall Mode" }
            }
            if ($actionBtn) {
                $actionBtn.Content = if ($script:AppsInstallerState.InstallerMode -eq "Uninstall") { "Uninstall Selected" } else { "Install Selected" }
            }
            Refresh-Lists
        })
    }

    # Action button (Install/Uninstall)
    if ($actionBtn) {
        $actionBtn.Add_Click({
            $mode = $script:AppsInstallerState.InstallerMode

            $selectedApps = @(
                $script:AppsInstallerState.StandardChecks |
                    Where-Object { $_.CheckBox.IsChecked -eq $true } |
                    ForEach-Object { $_.App }
            )

            $selectedObz = @()
            if ($mode -eq "Install") {
                $selectedObz = @(
                    $script:AppsInstallerState.ObzChecks |
                        Where-Object { $_.CheckBox.IsChecked -eq $true } |
                        ForEach-Object { $_.App }
                )
            }

            if ($selectedApps.Count -eq 0 -and $selectedObz.Count -eq 0) {
                [System.Windows.MessageBox]::Show(
                    "Select at least one application.",
                    "Apps Installer",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Warning
                ) | Out-Null
                return
            }

            $actionWord = if ($mode -eq "Uninstall") { "Uninstall" } else { "Install" }
            $selectedCount = $selectedApps.Count + $selectedObz.Count
            $confirmMessage = "$actionWord $selectedCount selected applications?"
            $confirmTitle = if ($mode -eq "Uninstall") { "Confirm Uninstall" } else { "Confirm Installation" }

            $confirmation = [System.Windows.MessageBox]::Show(
                $confirmMessage,
                $confirmTitle,
                [System.Windows.MessageBoxButton]::YesNo,
                [System.Windows.MessageBoxImage]::Question
            )

            if ($confirmation -ne [System.Windows.MessageBoxResult]::Yes) { return }

            # Disable UI during operation
            $actionBtn.IsEnabled = $false
            $Window.IsEnabled = $false
            $Window.Cursor = [System.Windows.Input.Cursors]::Wait

            $Global:AutoMode = $true
            $installErrors = @()

            try {
                if ($mode -eq "Uninstall") {
                    $uninstallResults = Uninstall-StandardApps-Wpf -Programs $selectedApps
                    foreach ($r in $uninstallResults) {
                        if ($r.Status -eq "FAILED") {
                            $installErrors += "$($r.ProgramName): $($r.Message)"
                        }
                    }
                }
                else {
                    # OBZ apps first
                    if ($selectedObz.Count -gt 0 -and $script:AppsInstallerState.ObzAvailable) {
                        $obzTotal = $selectedObz.Count
                        $obzCurrent = 0
                        foreach ($obzApp in $selectedObz) {
                            $obzCurrent++
                            Write-Host "`nOBZ Progress: $obzCurrent of $obzTotal applications" -ForegroundColor Cyan
                            $obzResult = Install-OBZApp-Wpf -Id $obzApp.Id
                            if ($obzResult.Status -eq "Error") {
                                $installErrors += "$($obzApp.Name): $($obzResult.Message)"
                            }
                        }
                    }

                    # Standard apps
                    $totalApps = @($selectedApps).Count
                    $currentApp = 0
                    foreach ($app in $selectedApps) {
                        $currentApp++
                        try {
                            Write-Host "`nProgress: $currentApp of $totalApps applications" -ForegroundColor Cyan
                            Install-StandardApp-Wpf -App $app -Index $currentApp -Total $totalApps
                        }
                        catch {
                            $installErrors += "$($app.Name): $($_.Exception.Message)"
                        }
                    }
                }
            }
            finally {
                $actionBtn.IsEnabled = $true
                $Window.IsEnabled = $true
                $Window.Cursor = [System.Windows.Input.Cursors]::Arrow
            }

            # Results
            if ($installErrors.Count -eq 0) {
                $resultMsg = if ($mode -eq "Uninstall") { "Uninstall session finished." } else { "Installation session finished." }
                [System.Windows.MessageBox]::Show(
                    $resultMsg,
                    "Apps Installer",
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Information
                ) | Out-Null
            }
            else {
                $errorList = $installErrors -join "`n"
                if ($mode -eq "Uninstall") {
                    $errorMsg = "Some uninstalls failed:`n`n$errorList"
                    $errorTitle = "Uninstall Results"
                }
                else {
                    $errorMsg = "Some installations failed:`n`n$errorList"
                    $errorTitle = "Installation Results"
                }
                [System.Windows.MessageBox]::Show(
                    $errorMsg,
                    $errorTitle,
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Warning
                ) | Out-Null
            }

            $Window.Close()
        })
    }

    # Back / Close button
    if ($backBtn) {
        $backBtn.Add_Click({
            $Window.Close()
        })
    }
}
