<#
.SYNOPSIS
    Profile Installer Controller (WPF).
    Coordinates profile create/edit/delete/install for the Profile Installer.
    Delegates to ProfileInstallerModel for persistence and resolution.
#>

function Initialize-WpfProfileInstallerController {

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

    $modelPath = Join-Path $wpfRoot "Models\ProfileInstallerModel.ps1"
    if (Test-Path -LiteralPath $modelPath -PathType Leaf) {
        . $modelPath
    }

    # ==========================================
    # UI ELEMENTS
    # ==========================================

    $windowTitleText = $Window.FindName("WindowTitleText")
    $subtitleText    = $Window.FindName("SubtitleText")
    $overviewPanel   = $Window.FindName("OverviewPanel")
    $editorPanel     = $Window.FindName("EditorPanel")
    $profilesList    = $Window.FindName("ProfilesListPanel")
    $appListPanel    = $Window.FindName("AppListPanel")
    $txtProfileName  = $Window.FindName("TxtProfileName")
    $txtSearch       = $Window.FindName("TxtSearch")
    $lblCounter      = $Window.FindName("LblSelectedCounter")
    $btnCreate       = $Window.FindName("BtnCreateProfile")
    $btnCloseOverview= $Window.FindName("BtnCloseOverview")
    $btnSelectAll    = $Window.FindName("BtnSelectAll")
    $btnDeselectAll  = $Window.FindName("BtnDeselectAll")
    $btnSave         = $Window.FindName("BtnSaveEditor")
    $btnCancel       = $Window.FindName("BtnCancelEditor")
    $editorTitle     = $Window.FindName("EditorTitleText")
    $statusText      = $Window.FindName("StatusText")

    # ==========================================
    # STATE
    # ==========================================

    $script:PInstallerState = [PSCustomObject]@{
        CurrentView       = "Overview"   # Overview | Create | Edit
        EditingProfileId  = $null
        AppCheckBoxes     = @()
        ObzAvailable      = $false
        ObzApps           = @()
        AllApps           = @()
    }

    # ==========================================
    # INITIALIZE BACKEND
    # ==========================================

    $backend = Initialize-ProfileInstallerBackend-Wpf
    $script:PInstallerState.ObzAvailable = $backend.ObzAvailable
    $script:PInstallerState.ObzApps      = $backend.ObzApps
    $script:PInstallerState.AllApps      = Get-AllApps-Wpf

    # ==========================================
    # HELPERS
    # ==========================================

    function Get-AppDisplayText {
        param([object]$app)
        $text = [string]$app.Name
        if ($app.Version) { $text += " $($app.Version)" }
        if ($app.Category) { $text += " [$($app.Category)]" }
        if ($app.Description) { $text += " - $($app.Description)" }
        return $text
    }

    function Update-SelectedCounter {
        $count = 0
        foreach ($cb in $script:PInstallerState.AppCheckBoxes) {
            if ($cb.CheckBox.IsChecked -eq $true) { $count++ }
        }
        if ($lblCounter) { $lblCounter.Text = "Selected: $count" }
    }

    function Build-AppCheckboxList {
        param([array]$selectedApps)

        if ($appListPanel) { $appListPanel.Children.Clear() }
        $script:PInstallerState.AppCheckBoxes = @()

        $selectedSet = @{}
        foreach ($ref in @($selectedApps)) {
            $src = "Standard"
            $aid = ""
            if ($ref -is [string]) {
                $aid = $ref
            }
            else {
                if ($ref.PSObject.Properties['Source'] -and $ref.Source) { $src = [string]$ref.Source }
                if ($ref.PSObject.Properties['AppId']) { $aid = [string]$ref.AppId }
            }
            if (-not [string]::IsNullOrWhiteSpace($aid)) {
                $selectedSet[("{0}|{1}" -f $src, $aid)] = $true
            }
        }

        # --- Standard applications ---
        $grouped = $script:PInstallerState.AllApps | Group-Object -Property {
            if ($_.Category) { [string]$_.Category } else { "Other" }
        } | Sort-Object Name

        $y = 0
        foreach ($group in $grouped) {
            $header = New-Object System.Windows.Controls.TextBlock
            $header.Text = $group.Name
            $header.FontSize = 12
            $header.FontWeight = "Bold"
            $header.Margin = "0,12,0,6"
            $header.Foreground = [System.Windows.Media.Brushes]::Gray
            if ($appListPanel) { $appListPanel.Children.Add($header) }

            foreach ($app in ($group.Group | Sort-Object Name)) {
                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.Content = Get-AppDisplayText -app $app
                $cb.Tag = $app
                $cb.IsChecked = $selectedSet.ContainsKey("Standard|" + [string]$app.Number)
                $cb.Margin = "0,4,0,4"
                $cb.FontSize = 12
                $cb.Add_CheckedChanged({ Update-SelectedCounter })
                if ($appListPanel) { $appListPanel.Children.Add($cb) }

                $script:PInstallerState.AppCheckBoxes += [PSCustomObject]@{
                    CheckBox = $cb
                    App      = $app
                }
            }
        }

        # --- OBZ applications ---
        if ($script:PInstallerState.ObzAvailable -and @($script:PInstallerState.ObzApps).Count -gt 0) {
            $header = New-Object System.Windows.Controls.TextBlock
            $header.Text = "OBZ APPLICATIONS"
            $header.FontSize = 12
            $header.FontWeight = "Bold"
            $header.Margin = "0,12,0,6"
            $header.Foreground = [System.Windows.Media.Brushes]::Gray
            if ($appListPanel) { $appListPanel.Children.Add($header) }

            foreach ($obzApp in ($script:PInstallerState.ObzApps | Sort-Object Name)) {
                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.Content = "$($obzApp.Name)  ($($obzApp.FileName))"
                $cb.Tag = $obzApp
                $cb.IsChecked = $selectedSet.ContainsKey("OBZ|" + [string]$obzApp.Id)
                $cb.Margin = "0,4,0,4"
                $cb.FontSize = 12
                $cb.Add_CheckedChanged({ Update-SelectedCounter })
                if ($appListPanel) { $appListPanel.Children.Add($cb) }

                $script:PInstallerState.AppCheckBoxes += [PSCustomObject]@{
                    CheckBox = $cb
                    App      = $obzApp
                }
            }
        }

        Update-SelectedCounter
    }

    function Apply-AppSearchFilter {
        param([string]$filter)

        $term = ""
        if ($filter) { $term = $filter.Trim().ToLowerInvariant() }

        if ($appListPanel) {
            foreach ($ctrl in $appListPanel.Children) {
                if ($ctrl -is [System.Windows.Controls.CheckBox]) {
                    $app = $ctrl.Tag
                    if ([string]::IsNullOrWhiteSpace($term)) {
                        $ctrl.Visibility = "Visible"
                    }
                    else {
                        $hay = @($ctrl.Content, [string]$app.Name, [string]$app.Category, [string]$app.Description) -join " "
                        if ($hay.ToLowerInvariant().Contains($term)) {
                            $ctrl.Visibility = "Visible"
                        }
                        else {
                            $ctrl.Visibility = "Collapsed"
                        }
                    }
                }
                elseif ($ctrl -is [System.Windows.Controls.TextBlock]) {
                    $ctrl.Visibility = "Visible"
                }
            }
        }
    }

    function Get-SelectedEditorApplications {
        $refs = @()
        foreach ($cb in $script:PInstallerState.AppCheckBoxes) {
            if (-not $cb.CheckBox.IsChecked) { continue }
            $tag = $cb.App
            if ($null -eq $tag) { continue }

            if ($tag.PSObject.Properties['Source'] -and ([string]$tag.Source -eq "OBZ")) {
                if ($tag.PSObject.Properties['Id'] -and -not [string]::IsNullOrWhiteSpace([string]$tag.Id)) {
                    $refs += [PSCustomObject]@{
                        AppId  = [string]$tag.Id
                        Source = "OBZ"
                        Name   = [string]$tag.Name
                    }
                }
            }
            if ($tag -is [hashtable] -or $tag -is [System.Collections.IDictionary]) {
                $num = $tag['Number']
                $name = $tag['Name']
                if (-not [string]::IsNullOrWhiteSpace([string]$num)) {
                    $refs += [PSCustomObject]@{
                        AppId  = [string]$num
                        Source = "Standard"
                        Name   = [string]$name
                    }
                }
            }
            elseif ($tag.PSObject.Properties['Number']) {
                $refs += [PSCustomObject]@{
                    AppId  = [string]$tag.Number
                    Source = "Standard"
                    Name   = [string]$tag.Name
                }
            }
            elseif ($tag.PSObject.Properties['Id']) {
                $refs += [PSCustomObject]@{
                    AppId  = [string]$tag.Id
                    Source = "Standard"
                    Name   = [string]$tag.Name
                }
            }
        }

        # De-duplicate by Source + AppId
        $seen = @{}
        $unique = @()
        foreach ($r in $refs) {
            $key = ("{0}|{1}" -f $r.Source, $r.AppId).ToLowerInvariant()
            if ($seen.ContainsKey($key)) { continue }
            $seen[$key] = $true
            $unique += $r
        }
        return @($unique)
    }

    # ==========================================
    # VIEW NAVIGATION
    # ==========================================

    function Show-Overview {
        $script:PInstallerState.CurrentView = "Overview"
        $script:PInstallerState.EditingProfileId = $null

        if ($overviewPanel) { $overviewPanel.Visibility = "Visible" }
        if ($editorPanel)   { $editorPanel.Visibility   = "Collapsed" }

        Refresh-ProfilesList
    }

    function Show-Editor {
        param(
            [string]$mode,
            $profile
        )
        $script:PInstallerState.CurrentView = $mode
        $script:PInstallerState.EditingProfileId = $null

        if ($mode -eq "Create") {
            if ($editorTitle) { $editorTitle.Text = "CREATE PROFILE" }
            if ($btnSave) { $btnSave.Content = "Create Profile" }
            if ($txtProfileName) { $txtProfileName.Text = "" }
            Build-AppCheckboxList -selectedApps @()
        }
        else {
            if ($editorTitle) { $editorTitle.Text = "EDIT PROFILE" }
            if ($btnSave) { $btnSave.Content = "Save Changes" }
            if ($txtProfileName) { $txtProfileName.Text = [string]$profile.Name }
            $script:PInstallerState.EditingProfileId = [string]$profile.Id
            Build-AppCheckboxList -selectedApps @($profile.Applications)
        }

        if ($txtSearch) { $txtSearch.Text = "" }
        Apply-AppSearchFilter -filter ""

        if ($overviewPanel) { $overviewPanel.Visibility = "Collapsed" }
        if ($editorPanel)   { $editorPanel.Visibility   = "Visible" }

        if ($txtProfileName) {
            $txtProfileName.Focus()
            $txtProfileName.SelectAll()
        }
    }

    # ==========================================
    # PROFILE OVERVIEW RENDERING
    # ==========================================

    function Refresh-ProfilesList {
        if ($profilesList) { $profilesList.Children.Clear() }

        $profiles = @()
        try { $profiles = @(Get-AllProfiles-Wpf) } catch { $profiles = @() }

        if ($profiles.Count -eq 0) {
            $empty = New-Object System.Windows.Controls.TextBlock
            $empty.Text = "No custom profiles yet. Click 'Create New Profile' to add one."
            $empty.FontSize = 12
            $empty.FontStyle = "Italic"
            $empty.Foreground = [System.Windows.Media.Brushes]::Gray
            $empty.Margin = "0,12,0,0"
            if ($profilesList) { $profilesList.Children.Add($empty) }
            return
        }

        foreach ($profile in $profiles) {
            $rowBorder = New-Object System.Windows.Controls.Border
            $rowBorder.BorderBrush = [System.Windows.Media.Brushes]::Gray
            $rowBorder.BorderThickness = "1"
            $rowBorder.CornerRadius = "4"
            $rowBorder.Margin = "0,8,0,0"
            $rowBorder.Padding = "12"
            $rowBorder.Background = [System.Windows.Media.Brushes]::Gray
            $rowBorder.Opacity = 0.1

            $rowGrid = New-Object System.Windows.Controls.Grid
            $rowGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
            $rowGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
            $rowGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
            $rowGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))

            $count = @($profile.AppIds).Count

            $lbl = New-Object System.Windows.Controls.TextBlock
            $lbl.Text = "$($profile.Name)   ($count applications)"
            $lbl.FontSize = 13
            $lbl.Margin = "0,0,0,0"
            $lbl.VerticalAlignment = "Center"
            [System.Windows.Controls.Grid]::SetColumn($lbl, 0)
            $rowGrid.Children.Add($lbl)

            $btnInstall = New-Object System.Windows.Controls.Button
            $btnInstall.Content = "Install"
            $btnInstall.Tag = $profile.Id
            $btnInstall.Width = 90
            $btnInstall.Height = 30
            $btnInstall.Margin = "8,0,0,0"
            $btnInstall.HorizontalAlignment = "Center"
            $btnInstall.Add_Click({
                $pid = [string]$this.Tag
                Invoke-InstallCustomProfile -ProfileId $pid
            })
            [System.Windows.Controls.Grid]::SetColumn($btnInstall, 1)
            $rowGrid.Children.Add($btnInstall)

            $btnEdit = New-Object System.Windows.Controls.Button
            $btnEdit.Content = "Edit"
            $btnEdit.Tag = $profile.Id
            $btnEdit.Width = 90
            $btnEdit.Height = 30
            $btnEdit.Margin = "8,0,0,0"
            $btnEdit.HorizontalAlignment = "Center"
            $btnEdit.Add_Click({
                $pid = [string]$this.Tag
                $p = @(Get-AllProfiles-Wpf | Where-Object { $_.Id -eq $pid }) | Select-Object -First 1
                if ($p) { Show-Editor -mode "Edit" -profile $p }
                else {
                    [System.Windows.MessageBox]::Show("Profile not found or was removed.", "Installation Manager") | Out-Null
                    Refresh-ProfilesList
                }
            })
            [System.Windows.Controls.Grid]::SetColumn($btnEdit, 2)
            $rowGrid.Children.Add($btnEdit)

            $btnDelete = New-Object System.Windows.Controls.Button
            $btnDelete.Content = "Delete"
            $btnDelete.Tag = $profile.Id
            $btnDelete.Width = 90
            $btnDelete.Height = 30
            $btnDelete.Margin = "8,0,0,0"
            $btnDelete.HorizontalAlignment = "Center"
            $btnDelete.Add_Click({
                $pid = [string]$this.Tag
                $p = @(Get-AllProfiles-Wpf | Where-Object { $_.Id -eq $pid }) | Select-Object -First 1
                $pname = if ($p) { $p.Name } else { $pid }
                $confirm = [System.Windows.MessageBox]::Show(
                    "Delete profile '$pname'? This will permanently remove it.",
                    "Delete Profile",
                    [System.Windows.MessageBoxButton]::YesNo,
                    [System.Windows.MessageBoxImage]::Question
                )
                if ($confirm -eq [System.Windows.MessageBoxResult]::Yes) {
                    try {
                        Remove-CustomProfile-Wpf -Id $pid | Out-Null
                        Refresh-ProfilesList
                    }
                    catch {
                        [System.Windows.MessageBox]::Show(
                            "Failed to delete profile:`n$($_.Exception.Message)",
                            "Installation Manager",
                            [System.Windows.MessageBoxButton]::OK,
                            [System.Windows.MessageBoxImage]::Error
                        ) | Out-Null
                        Refresh-ProfilesList
                    }
                }
            })
            [System.Windows.Controls.Grid]::SetColumn($btnDelete, 3)
            $rowGrid.Children.Add($btnDelete)

            $rowBorder.Child = $rowGrid
            if ($profilesList) { $profilesList.Children.Add($rowBorder) }
        }
    }

    # ==========================================
    # INSTALLATION
    # ==========================================

    function Invoke-InstallCustomProfile {
        param([string]$ProfileId)

        $profile = @(Get-AllProfiles-Wpf | Where-Object { $_.Id -eq $ProfileId }) | Select-Object -First 1
        if (-not $profile) {
            [System.Windows.MessageBox]::Show("Profile not found.", "Installation Manager") | Out-Null
            Refresh-ProfilesList
            return
        }

        $resolution = Resolve-ProfileApps-Wpf -Profile $profile

        if (@($resolution.Resolved).Count -eq 0) {
            [System.Windows.MessageBox]::Show(
                "No valid applications found for this profile. All referenced applications are missing from the database.",
                "Installation Manager",
                [System.Windows.MessageBoxButton]::OK,
                [System.Windows.MessageBoxImage]::Warning
            ) | Out-Null
            return
        }

        $msg = "Install profile '$($profile.Name)'?`n`nApplications to install: $(@($resolution.Resolved).Count)"
        if (@($resolution.Missing).Count -gt 0) {
            $msg += "`n`nWarning: $(@($resolution.Missing).Count) application reference(s) no longer exist in the database and will be skipped:`n$($resolution.Missing -join ', ')"
        }

        $confirm = [System.Windows.MessageBox]::Show(
            $msg,
            "Confirm Installation",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Question
        )
        if ($confirm -ne [System.Windows.MessageBoxResult]::Yes) { return }

        # Load backend (logging, helpers, engine, theme)
        try {
            $backendPath = Join-Path $wpfRoot "..\OtherWindows\LoadInstallerBackend.ps1"
            . $backendPath
        }
        catch {
            [System.Windows.MessageBox]::Show(
                "Failed to load installer backend:`n$($_.Exception.Message)",
                "Installation Manager",
                [System.Windows.MessageBoxButton]::OK,
                [System.Windows.MessageBoxImage]::Error
            ) | Out-Null
            return
        }

        if ($script:InstallInProgress) { return }

        $script:InstallInProgress = $true
        $Global:AutoMode = $true
        $installErrors = @()
        $selectedApps = @($resolution.Resolved)
        $totalApps = $selectedApps.Count
        $currentApp = 0

        try {
            foreach ($app in $selectedApps) {
                $currentApp++
                try {
                    Write-Host "`nProgress: $currentApp of $totalApps applications" -ForegroundColor Cyan
                    if ($app.PSObject.Properties['Source'] -and ([string]$app.Source -eq "OBZ")) {
                        $obzResult = Install-OBZApp-Wpf -Id ([string]$app.Id)
                        if ($obzResult.Status -notin @("Success", "Skipped")) {
                            $installErrors += "$($app.Name): $($obzResult.Message)"
                        }
                    }
                    else {
                        Install-StandardApp-Wpf -App $app -Index $currentApp -Total $totalApps
                    }
                }
                catch {
                    $installErrors += "$($app.Name): $($_.Exception.Message)"
                }
            }
        }
        finally {
            $script:InstallInProgress = $false
        }

        if ($installErrors.Count -eq 0) {
            [System.Windows.MessageBox]::Show(
                "Installation session finished.",
                "Installation Manager",
                [System.Windows.MessageBoxButton]::OK,
                [System.Windows.MessageBoxImage]::Information
            ) | Out-Null
        }
        else {
            [System.Windows.MessageBox]::Show(
                "Some installations failed:`n`n$($installErrors -join "`n")",
                "Installation Results",
                [System.Windows.MessageBoxButton]::OK,
                [System.Windows.MessageBoxImage]::Warning
            ) | Out-Null
        }
    }

    # ==========================================
    # EVENT HANDLERS
    # ==========================================

    if ($btnCreate) {
        $btnCreate.Add_Click({ Show-Editor -mode "Create" -profile $null })
    }

    if ($btnCloseOverview) {
        $btnCloseOverview.Add_Click({ $Window.Close() })
    }

    if ($txtSearch) {
        $txtSearch.Add_TextChanged({
            Apply-AppSearchFilter -filter $txtSearch.Text
        })
    }

    if ($btnSelectAll) {
        $btnSelectAll.Add_Click({
            foreach ($cb in $script:PInstallerState.AppCheckBoxes) {
                if ($cb.CheckBox.Visibility -eq "Visible") { $cb.CheckBox.IsChecked = $true }
            }
            Update-SelectedCounter
        })
    }

    if ($btnDeselectAll) {
        $btnDeselectAll.Add_Click({
            foreach ($cb in $script:PInstallerState.AppCheckBoxes) {
                if ($cb.CheckBox.Visibility -eq "Visible") { $cb.CheckBox.IsChecked = $false }
            }
            Update-SelectedCounter
        })
    }

    if ($btnCancel) {
        $btnCancel.Add_Click({ Show-Overview })
    }

    if ($btnSave) {
        $btnSave.Add_Click({
            $name = $txtProfileName.Text
            if ($null -ne $name) { $name = $name.Trim() } else { $name = "" }
            $selectedApps = @(Get-SelectedEditorApplications)

            if ($script:PInstallerState.CurrentView -eq "Edit" -and $script:PInstallerState.EditingProfileId) {
                try {
                    $updated = Update-CustomProfile-Wpf -Id $script:PInstallerState.EditingProfileId -Name $name -Applications $selectedApps
                    [System.Windows.MessageBox]::Show(
                        "Profile '$($updated.Name)' saved successfully.",
                        "Installation Manager",
                        [System.Windows.MessageBoxButton]::OK,
                        [System.Windows.MessageBoxImage]::Information
                    ) | Out-Null
                    Show-Overview
                }
                catch {
                    [System.Windows.MessageBox]::Show(
                        $_.Exception.Message,
                        "Profile Error",
                        [System.Windows.MessageBoxButton]::OK,
                        [System.Windows.MessageBoxImage]::Warning
                    ) | Out-Null
                }
            }
            else {
                try {
                    $created = New-CustomProfile-Wpf -Name $name -Applications $selectedApps
                    [System.Windows.MessageBox]::Show(
                        "Profile '$($created.Name)' created successfully.",
                        "Installation Manager",
                        [System.Windows.MessageBoxButton]::OK,
                        [System.Windows.MessageBoxImage]::Information
                    ) | Out-Null
                    Show-Overview
                }
                catch {
                    [System.Windows.MessageBox]::Show(
                        $_.Exception.Message,
                        "Profile Error",
                        [System.Windows.MessageBoxButton]::OK,
                        [System.Windows.MessageBoxImage]::Warning
                    ) | Out-Null
                }
            }
        })
    }

    # ==========================================
    # INITIAL LOAD
    # ==========================================

    Show-Overview
}
