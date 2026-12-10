
<#
.SYNOPSIS
    Strawberry Windows - Profiles View.
    Manages custom installation profiles (create, edit, delete, install).
    Backed by GUI\Models\ProfileModel.ps1 and GUI\Controllers\ProfileController.ps1.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

# ==========================================
# LOAD PROFILE BACKEND (model + controller)
# ==========================================

$script:ProfileGuiRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

$profileModelPath = Join-Path $script:ProfileGuiRoot "Models\ProfileModel.ps1"
$profileControllerPath = Join-Path $script:ProfileGuiRoot "Controllers\ProfileController.ps1"

foreach ($modulePath in @($profileModelPath, $profileControllerPath)) {
    if (-not (Test-Path -LiteralPath $modulePath -PathType Leaf)) {
        [System.Windows.Forms.MessageBox]::Show(
            "Required profile backend file not found:`n$modulePath",
            "Profiles",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
        return
    }
    . $modulePath
}

# ==========================================
# LOAD APPLICATION DATABASE ($Global:Apps)
# ==========================================

$projectRoot = $PSScriptRoot
while ($projectRoot) {
    if (Test-Path -LiteralPath (Join-Path $projectRoot "main.ps1") -PathType Leaf) { break }
    $parent = [System.IO.Path]::GetDirectoryName($projectRoot)
    if ($parent -eq $projectRoot) { $projectRoot = $null; break }
    $projectRoot = $parent
}

if ($projectRoot) {
    $programDbPath = Join-Path $projectRoot "Core\ProgramDatabase.ps1"
    if ((Test-Path -LiteralPath $programDbPath -PathType Leaf) -and
        ($null -eq $Global:Apps -or $Global:Apps.Count -eq 0)) {
        try { . $programDbPath } catch { }
    }
    $installerPath = Join-Path $projectRoot "Core\Installers\Programs.ps1"
    if ((Test-Path -LiteralPath $installerPath -PathType Leaf) -and
        (-not (Get-Command Install-OneApp -ErrorAction SilentlyContinue))) {
        try { . $installerPath } catch { }
    }
}

# ==========================================
# SHOW-PROFILESVIEW
# ==========================================

function Show-ProfilesView {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar from MainWindow
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    # Update toolbar items for Profiles section
    $secToolbar.SetItems(
        @(
            @{ Name = "Profiles"; Text = "Profiles" }
        ),
        {
            param($name)
            # Single item - no action needed
        }
    )
    $secToolbar.Visible = $true

    # ==========================================
    # VIEW STATE (script scope - accessible from event handlers)
    # ==========================================
    $script:PROFILES_Colors = $colors
    $script:PROFILES_View = "Overview"
    $script:PROFILES_EditingProfileId = $null
    $script:PROFILES_AppCheckBoxes = @()

    # ==========================================
    # MAIN CONTAINER
    # ==========================================
    $mainContainer = New-Object System.Windows.Forms.Panel
    $mainContainer.Name = "ProfilesMainContainer"
    $mainContainer.Dock = [System.Windows.Forms.DockStyle]::Fill
    $mainContainer.BackColor = $colors.Background
    $mainContainer.AutoScroll = $true
    $mainContainer.Padding = New-Object System.Windows.Forms.Padding(28, 28, 0, 28)
    $script:PROFILES_MainContainer = $mainContainer
    $ContentPanel.Controls.Add($mainContainer) | Out-Null

    # ==========================================
    # OVERVIEW PANEL
    # ==========================================
    $overviewPanel = New-Object System.Windows.Forms.Panel
    $overviewPanel.Name = "ProfilesOverview"
    $overviewPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $overviewPanel.BackColor = $colors.Background
    $script:PROFILES_OverviewPanel = $overviewPanel

    $ovTitle = New-Object System.Windows.Forms.Label
    $ovTitle.Text = "CUSTOM INSTALLATION PROFILES"
    $ovTitle.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
    $ovTitle.AutoSize = $true
    $ovTitle.Location = New-Object System.Drawing.Point(20, 15)
    $ovTitle.ForeColor = $colors.Text
    $overviewPanel.Controls.Add($ovTitle)

    $ovSubtitle = New-Object System.Windows.Forms.Label
    $ovSubtitle.Text = "Create, edit, and install custom application profiles."
    $ovSubtitle.AutoSize = $true
    $ovSubtitle.Location = New-Object System.Drawing.Point(22, 45)
    $ovSubtitle.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $ovSubtitle.ForeColor = $colors.TextSecondary
    $overviewPanel.Controls.Add($ovSubtitle)

    $btnCreateOverview = New-Object System.Windows.Forms.Button
    $btnCreateOverview.Text = "Create New Profile"
    $btnCreateOverview.Size = New-Object System.Drawing.Size(170, 36)
    $btnCreateOverview.Location = New-Object System.Drawing.Point(20, 80)
    $btnCreateOverview.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left
    $btnCreateOverview.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCreateOverview.FlatAppearance.BorderSize = 0
    $btnCreateOverview.BackColor = $colors.Accent
    $btnCreateOverview.ForeColor = [System.Drawing.Color]::White
    $btnCreateOverview.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $btnCreateOverview.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnCreateOverview.Add_Click({ Show-ProfilesEditor -mode "Create" -profile $null })
    $overviewPanel.Controls.Add($btnCreateOverview)

    $profilesGroup = New-Object System.Windows.Forms.GroupBox
    $profilesGroup.Text = "Profiles"
    $profilesGroup.Location = New-Object System.Drawing.Point(20, 125)
    $profilesGroup.Size = New-Object System.Drawing.Size(900, 430)
    $profilesGroup.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $profilesGroup.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $profilesGroup.ForeColor = $colors.Text
    $overviewPanel.Controls.Add($profilesGroup)

    $profilesList = New-Object System.Windows.Forms.FlowLayoutPanel
    $profilesList.Name = "ProfilesList"
    $profilesList.Location = New-Object System.Drawing.Point(15, 30)
    $profilesList.Size = New-Object System.Drawing.Size(860, 385)
    $profilesList.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $profilesList.AutoScroll = $true
    $profilesList.FlowDirection = "TopDown"
    $profilesList.WrapContents = $false
    $profilesList.BackColor = $colors.Surface
    $profilesList.BorderStyle = "FixedSingle"
    $profilesGroup.Controls.Add($profilesList)
    $script:PROFILES_ProfilesList = $profilesList

    $mainContainer.Controls.Add($overviewPanel)

    # ==========================================
    # EDITOR PANEL
    # ==========================================
    $editorPanel = New-Object System.Windows.Forms.Panel
    $editorPanel.Name = "ProfilesEditor"
    $editorPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $editorPanel.BackColor = $colors.Background
    $editorPanel.Visible = $false
    $script:PROFILES_EditorPanel = $editorPanel

    $edTitle = New-Object System.Windows.Forms.Label
    $edTitle.Text = "CREATE PROFILE"
    $edTitle.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
    $edTitle.AutoSize = $true
    $edTitle.Location = New-Object System.Drawing.Point(20, 15)
    $edTitle.ForeColor = $colors.Text
    $editorPanel.Controls.Add($edTitle)
    $script:PROFILES_EdTitle = $edTitle

    $lblName = New-Object System.Windows.Forms.Label
    $lblName.Text = "Profile name:"
    $lblName.AutoSize = $true
    $lblName.Location = New-Object System.Drawing.Point(22, 55)
    $lblName.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $lblName.ForeColor = $colors.Text
    $editorPanel.Controls.Add($lblName)

    $txtProfileName = New-Object System.Windows.Forms.TextBox
    $txtProfileName.Location = New-Object System.Drawing.Point(120, 51)
    $txtProfileName.Size = New-Object System.Drawing.Size(320, 25)
    $txtProfileName.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $editorPanel.Controls.Add($txtProfileName)
    $script:PROFILES_TxtProfileName = $txtProfileName

    $appsGroup = New-Object System.Windows.Forms.GroupBox
    $appsGroup.Text = "Applications"
    $appsGroup.Location = New-Object System.Drawing.Point(20, 90)
    $appsGroup.Size = New-Object System.Drawing.Size(900, 430)
    $appsGroup.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $appsGroup.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $appsGroup.ForeColor = $colors.Text
    $editorPanel.Controls.Add($appsGroup)

    $lblSearch = New-Object System.Windows.Forms.Label
    $lblSearch.Text = "Search:"
    $lblSearch.AutoSize = $true
    $lblSearch.Location = New-Object System.Drawing.Point(15, 32)
    $lblSearch.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $lblSearch.ForeColor = $colors.Text
    $appsGroup.Controls.Add($lblSearch)

    $txtSearch = New-Object System.Windows.Forms.TextBox
    $txtSearch.Location = New-Object System.Drawing.Point(70, 28)
    $txtSearch.Size = New-Object System.Drawing.Size(300, 25)
    $txtSearch.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $appsGroup.Controls.Add($txtSearch)
    $script:PROFILES_TxtSearch = $txtSearch

    $btnSelectAll = New-Object System.Windows.Forms.Button
    $btnSelectAll.Text = "Select All"
    $btnSelectAll.Location = New-Object System.Drawing.Point(385, 26)
    $btnSelectAll.Size = New-Object System.Drawing.Size(100, 28)
    $btnSelectAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnSelectAll.FlatAppearance.BorderSize = 0
    $btnSelectAll.BackColor = $colors.Accent
    $btnSelectAll.ForeColor = [System.Drawing.Color]::White
    $btnSelectAll.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $btnSelectAll.Cursor = [System.Windows.Forms.Cursors]::Hand
    $appsGroup.Controls.Add($btnSelectAll)

    $btnDeselectAll = New-Object System.Windows.Forms.Button
    $btnDeselectAll.Text = "Deselect All"
    $btnDeselectAll.Location = New-Object System.Drawing.Point(495, 26)
    $btnDeselectAll.Size = New-Object System.Drawing.Size(100, 28)
    $btnDeselectAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnDeselectAll.FlatAppearance.BorderSize = 0
    $btnDeselectAll.BackColor = $colors.Surface
    $btnDeselectAll.ForeColor = $colors.Text
    $btnDeselectAll.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $btnDeselectAll.Cursor = [System.Windows.Forms.Cursors]::Hand
    $appsGroup.Controls.Add($btnDeselectAll)

    $lblCounter = New-Object System.Windows.Forms.Label
    $lblCounter.Text = "Selected: 0"
    $lblCounter.AutoSize = $true
    $lblCounter.Location = New-Object System.Drawing.Point(615, 31)
    $lblCounter.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $lblCounter.ForeColor = $colors.TextMuted
    $appsGroup.Controls.Add($lblCounter)
    $script:PROFILES_LblCounter = $lblCounter

    $appListPanel = New-Object System.Windows.Forms.Panel
    $appListPanel.Location = New-Object System.Drawing.Point(15, 62)
    $appListPanel.Size = New-Object System.Drawing.Size(860, 355)
    $appListPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $appListPanel.AutoScroll = $true
    $appListPanel.BorderStyle = "FixedSingle"
    $appListPanel.BackColor = $colors.Surface
    $appsGroup.Controls.Add($appListPanel)
    $script:PROFILES_AppListPanel = $appListPanel

    $editorActionsPanel = New-Object System.Windows.Forms.Panel
    $editorActionsPanel.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $editorActionsPanel.Height = 60
    $editorActionsPanel.BackColor = $colors.Surface
    $editorActionsPanel.Padding = New-Object System.Windows.Forms.Padding(10, 8, 20, 8)
    $editorPanel.Controls.Add($editorActionsPanel)

    $btnSave = New-Object System.Windows.Forms.Button
    $btnSave.Text = "Create Profile"
    $btnSave.Size = New-Object System.Drawing.Size(150, 36)
    $btnSave.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $btnSave.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnSave.FlatAppearance.BorderSize = 0
    $btnSave.BackColor = $colors.Accent
    $btnSave.ForeColor = [System.Drawing.Color]::White
    $btnSave.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $btnSave.Cursor = [System.Windows.Forms.Cursors]::Hand
    $editorActionsPanel.Controls.Add($btnSave)
    $script:PROFILES_BtnSave = $btnSave

    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text = "Cancel"
    $btnCancel.Size = New-Object System.Drawing.Size(110, 36)
    $btnCancel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.FlatAppearance.BorderSize = 0
    $btnCancel.BackColor = [System.Drawing.Color]::Transparent
    $btnCancel.ForeColor = $colors.Text
    $btnCancel.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $btnCancel.Cursor = [System.Windows.Forms.Cursors]::Hand
    $editorActionsPanel.Controls.Add($btnCancel)

    $mainContainer.Controls.Add($editorPanel)

    $ContentPanel.Controls.Add($mainContainer)

    # ==========================================
    # HELPER FUNCTIONS (global scope - callable from event handlers)
    # ==========================================

    function global:Profiles-UpdateSelectedCounter {
        $count = 0
        foreach ($cb in $script:PROFILES_AppCheckBoxes) {
            if ($cb.Checked) { $count++ }
        }
        if ($null -ne $script:PROFILES_LblCounter) {
            $script:PROFILES_LblCounter.Text = "Selected: $count"
        }
    }

    function global:Profiles-GetAppDisplayText {
        param($app)
        $text = [string]$app.Name
        if ($app.Version) { $text += " $($app.Version)" }
        if ($app.Category) { $text += " [$($app.Category)]" }
        if ($app.Description) { $text += " - $($app.Description)" }
        return $text
    }

    function global:Profiles-BuildAppCheckboxList {
        param([array]$selectedApps)

        $appListPanel = $script:PROFILES_AppListPanel
        $appListPanel.SuspendLayout()
        $appListPanel.Controls.Clear()
        $script:PROFILES_AppCheckBoxes = @()

        $selectedSet = @{}
        foreach ($ref in @($selectedApps)) {
            $aid = ""
            if ($ref -is [string]) {
                $aid = $ref
            }
            else {
                if ($ref.AppId) { $aid = [string]$ref.AppId }
                elseif ($ref.Id) { $aid = [string]$ref.Id }
            }
            if (-not [string]::IsNullOrWhiteSpace($aid)) {
                $selectedSet[("Standard|" + $aid)] = $true
            }
        }

        $allApps = @()
        if ($Global:Apps) { $allApps = @($Global:Apps | Where-Object { $_ -and $_.Name }) }

        $grouped = $allApps | Group-Object -Property {
            if ($_.Category) { [string]$_.Category } else { "Other" }
        } | Sort-Object Name

        $y = 8
        foreach ($group in $grouped) {
            $header = New-Object System.Windows.Forms.Label
            $header.Text = $group.Name
            $header.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
            $header.Location = New-Object System.Drawing.Point(10, $y)
            $header.Size = New-Object System.Drawing.Size(800, 22)
            $header.ForeColor = $script:PROFILES_Colors.Text
            $appListPanel.Controls.Add($header)
            $y += 24

            foreach ($app in ($group.Group | Sort-Object Name)) {
                $cb = New-Object System.Windows.Forms.CheckBox
                $cb.Text = (Profiles-GetAppDisplayText -app $app)
                $cb.Tag = $app
                $cb.AutoSize = $false
                $cb.Location = New-Object System.Drawing.Point(26, $y)
                $cb.Size = New-Object System.Drawing.Size(800, 22)
                $cb.Font = New-Object System.Drawing.Font("Segoe UI", 9)
                $cb.AutoEllipsis = $true
                $cb.ForeColor = $script:PROFILES_Colors.Text
                $cb.Checked = $selectedSet.ContainsKey("Standard|" + [string]$app.Number)
                $cb.Add_CheckedChanged({ Profiles-UpdateSelectedCounter })
                $appListPanel.Controls.Add($cb)
                $script:PROFILES_AppCheckBoxes += $cb
                $y += 24
            }
            $y += 6
        }

        $appListPanel.ResumeLayout()
        Profiles-UpdateSelectedCounter
    }

    function global:Profiles-ApplySearchFilter {
        param([string]$filter)

        $term = ""
        if ($filter) { $term = $filter.Trim().ToLowerInvariant() }
        $appListPanel = $script:PROFILES_AppListPanel
        $appListPanel.SuspendLayout()
        foreach ($ctrl in $appListPanel.Controls) {
            if ($ctrl -is [System.Windows.Forms.CheckBox]) {
                $app = $ctrl.Tag
                if ([string]::IsNullOrWhiteSpace($term)) {
                    $ctrl.Visible = $true
                }
                else {
                    $hay = @($ctrl.Text, [string]$app.Name, [string]$app.Category, [string]$app.Description) -join " "
                    $ctrl.Visible = $hay.ToLowerInvariant().Contains($term)
                }
            }
            elseif ($ctrl -is [System.Windows.Forms.Label]) {
                $ctrl.Visible = $true
            }
        }
        $appListPanel.ResumeLayout()
    }

    function global:Profiles-GetSelectedEditorApplications {
        $refs = @()
        foreach ($cb in $script:PROFILES_AppCheckBoxes) {
            if (-not $cb.Checked) { continue }
            $tag = $cb.Tag
            if ($null -eq $tag) { continue }
            if ($tag.Number) {
                $refs += [PSCustomObject]@{
                    AppId  = [string]$tag.Number
                    Source = "Standard"
                    Name   = [string]$tag.Name
                }
            }
        }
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

    function global:Show-ProfilesOverview {
        $script:PROFILES_View = "Overview"
        $script:PROFILES_EditorPanel.Visible = $false
        $script:PROFILES_OverviewPanel.Visible = $true
        $script:PROFILES_OverviewPanel.BringToFront()
        Profiles-RefreshProfilesList
    }

    function global:Show-ProfilesEditor {
        param(
            [string]$mode,
            $profile
        )
        $script:PROFILES_View = "Editor"
        $script:PROFILES_EditingProfileId = $null

        if ($mode -eq "Create") {
            $script:PROFILES_EdTitle.Text = "CREATE PROFILE"
            $script:PROFILES_BtnSave.Text = "Create Profile"
            $script:PROFILES_TxtProfileName.Text = ""
            Profiles-BuildAppCheckboxList -selectedApps @()
        }
        else {
            $script:PROFILES_EdTitle.Text = "EDIT PROFILE"
            $script:PROFILES_BtnSave.Text = "Save Changes"
            $script:PROFILES_TxtProfileName.Text = [string]$profile.Name
            $script:PROFILES_EditingProfileId = [string]$profile.Id
            Profiles-BuildAppCheckboxList -selectedApps @($profile.Applications)
        }

        $script:PROFILES_TxtSearch.Text = ""
        Profiles-ApplySearchFilter -filter ""

        $script:PROFILES_OverviewPanel.Visible = $false
        $script:PROFILES_EditorPanel.Visible = $true
        $script:PROFILES_EditorPanel.BringToFront()

        $script:PROFILES_TxtProfileName.Focus()
        $script:PROFILES_TxtProfileName.SelectAll()
    }

    # ==========================================
    # PROFILE OVERVIEW RENDERING
    # ==========================================

    function global:Profiles-RefreshProfilesList {
        $profilesList = $script:PROFILES_ProfilesList
        $profilesList.SuspendLayout()
        $profilesList.Controls.Clear()

        # Cache profiles at script scope - only read JSON once per session
        if ($null -eq $script:PROFILES_CachedProfiles) {
            try { $script:PROFILES_CachedProfiles = @(Get-AllCustomProfiles) }
            catch { $script:PROFILES_CachedProfiles = @() }
        }
        $profiles = $script:PROFILES_CachedProfiles

        if ($profiles.Count -eq 0) {
            $empty = New-Object System.Windows.Forms.Label
            $empty.Text = "No custom profiles yet. Click 'Create New Profile' to add one."
            $empty.AutoSize = $true
            $empty.ForeColor = $script:PROFILES_Colors.TextMuted
            $empty.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Italic)
            $empty.Margin = New-Object System.Windows.Forms.Padding(12, 12, 12, 12)
            $profilesList.Controls.Add($empty)
            $profilesList.ResumeLayout()
            return
        }

        foreach ($profile in $profiles) {
            $row = New-Object System.Windows.Forms.Panel
            $row.Size = New-Object System.Drawing.Size(820, 52)
            $row.Margin = New-Object System.Windows.Forms.Padding(8, 8, 8, 0)
            $row.BackColor = $script:PROFILES_Colors.Surface
            $row.BorderStyle = "FixedSingle"

            $count = @($profile.AppIds).Count
            $lbl = New-Object System.Windows.Forms.Label
            $lbl.Text = "$($profile.Name)   ($count applications)"
            $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
            $lbl.AutoSize = $false
            $lbl.Location = New-Object System.Drawing.Point(10, 14)
            $lbl.Size = New-Object System.Drawing.Size(400, 24)
            $lbl.ForeColor = $script:PROFILES_Colors.Text
            $row.Controls.Add($lbl)

            $btnInstall = New-Object System.Windows.Forms.Button
            $btnInstall.Text = "Install"
            $btnInstall.Tag = $profile.Id
            $btnInstall.Size = New-Object System.Drawing.Size(90, 30)
            $btnInstall.Location = New-Object System.Drawing.Point(440, 10)
            $btnInstall.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
            $btnInstall.FlatAppearance.BorderSize = 0
            $btnInstall.BackColor = $script:PROFILES_Colors.Accent
            $btnInstall.ForeColor = [System.Drawing.Color]::White
            $btnInstall.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $btnInstall.Cursor = [System.Windows.Forms.Cursors]::Hand
            $btnInstall.Add_Click({
                $pid = [string]$this.Tag
                Profiles-InvokeInstallCustomProfile -ProfileId $pid
            }.GetNewClosure())
            $row.Controls.Add($btnInstall)

            $btnEdit = New-Object System.Windows.Forms.Button
            $btnEdit.Text = "Edit"
            $btnEdit.Tag = $profile.Id
            $btnEdit.Size = New-Object System.Drawing.Size(90, 30)
            $btnEdit.Location = New-Object System.Drawing.Point(540, 10)
            $btnEdit.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
            $btnEdit.FlatAppearance.BorderSize = 0
            $btnEdit.BackColor = $script:PROFILES_Colors.Surface
            $btnEdit.ForeColor = $script:PROFILES_Colors.Text
            $btnEdit.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $btnEdit.Cursor = [System.Windows.Forms.Cursors]::Hand
            $btnEdit.Add_Click({
                $pid = [string]$this.Tag
                $p = @(Get-AllCustomProfiles | Where-Object { $_.Id -eq $pid }) | Select-Object -First 1
                if ($p) { Show-ProfilesEditor -mode "Edit" -profile $p }
                else {
                    [System.Windows.Forms.MessageBox]::Show("Profile not found or was removed.", "Profiles") | Out-Null
                    Profiles-RefreshProfilesList
                }
            }.GetNewClosure())
            $row.Controls.Add($btnEdit)

            $btnDelete = New-Object System.Windows.Forms.Button
            $btnDelete.Text = "Delete"
            $btnDelete.Tag = $profile.Id
            $btnDelete.Size = New-Object System.Drawing.Size(90, 30)
            $btnDelete.Location = New-Object System.Drawing.Point(640, 10)
            $btnDelete.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
            $btnDelete.FlatAppearance.BorderSize = 0
            $btnDelete.BackColor = $script:PROFILES_Colors.Error
            $btnDelete.ForeColor = [System.Drawing.Color]::White
            $btnDelete.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $btnDelete.Cursor = [System.Windows.Forms.Cursors]::Hand
            $btnDelete.Add_Click({
                $pid = [string]$this.Tag
                $p = @(Get-AllCustomProfiles | Where-Object { $_.Id -eq $pid }) | Select-Object -First 1
                $pname = if ($p) { $p.Name } else { $pid }
                $confirm = [System.Windows.Forms.MessageBox]::Show(
                    "Delete profile '$pname'? This will permanently remove it.",
                    "Delete Profile",
                    [System.Windows.Forms.MessageBoxButtons]::YesNo,
                    [System.Windows.Forms.MessageBoxIcon]::Question
                )
                if ($confirm -eq [System.Windows.Forms.DialogResult]::Yes) {
                    try {
                        # Invalidate cache before delete
                        $script:PROFILES_CachedProfiles = $null
                        Remove-CustomProfile -Id $pid | Out-Null
                        Profiles-RefreshProfilesList
                    }
                    catch {
                        [System.Windows.Forms.MessageBox]::Show(
                            "Failed to delete profile:`n$($_.Exception.Message)",
                            "Profiles",
                            [System.Windows.Forms.MessageBoxButtons]::OK,
                            [System.Windows.Forms.MessageBoxIcon]::Error
                        ) | Out-Null
                        Profiles-RefreshProfilesList
                    }
                }
            }.GetNewClosure())
            $row.Controls.Add($btnDelete)

            $profilesList.Controls.Add($row)
        }

        $profilesList.ResumeLayout()
    }

    # ==========================================
    # INSTALLATION
    # ==========================================

    function global:Profiles-InvokeInstallCustomProfile {
        param([string]$ProfileId)

        $profile = @(Get-AllCustomProfiles | Where-Object { $_.Id -eq $ProfileId }) | Select-Object -First 1
        if (-not $profile) {
            [System.Windows.Forms.MessageBox]::Show("Profile not found.", "Profiles") | Out-Null
            Profiles-RefreshProfilesList
            return
        }

        $resolution = Resolve-ProfileApplications -Profile $profile

        if (@($resolution.Resolved).Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show(
                "No valid applications found for this profile. All referenced applications are missing from the database.",
                "Profiles",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
            return
        }

        $msg = "Install profile '$($profile.Name)'?`n`nApplications to install: $(@($resolution.Resolved).Count)"
        if (@($resolution.Missing).Count -gt 0) {
            $msg += "`n`nWarning: $(@($resolution.Missing).Count) application reference(s) no longer exist in the database and will be skipped:`n$($resolution.Missing -join ', ')"
        }

        $confirm = [System.Windows.Forms.MessageBox]::Show(
            $msg,
            "Confirm Installation",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question
        )
        if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        $Global:AutoMode = $true

        $installErrors = @()
        $selectedApps = @($resolution.Resolved)
        $totalApps = $selectedApps.Count
        $currentApp = 0

        $script:PROFILES_MainContainer.Enabled = $false
        $script:PROFILES_MainContainer.Cursor = [System.Windows.Forms.Cursors]::WaitCursor

        try {
            foreach ($app in $selectedApps) {
                $currentApp++
                try {
                    Write-Host "`nProgress: $currentApp of $totalApps applications" -ForegroundColor Cyan
                    Install-OneApp -App $app -Index $currentApp -Total $totalApps -ErrorAction Stop
                }
                catch {
                    $installErrors += "$($app.Name): $($_.Exception.Message)"
                }
                [System.Windows.Forms.Application]::DoEvents()
            }
        }
        finally {
            $script:PROFILES_MainContainer.Enabled = $true
            $script:PROFILES_MainContainer.Cursor = [System.Windows.Forms.Cursors]::Default
        }

        if ($installErrors.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show(
                "Installation session finished.",
                "Profiles",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            ) | Out-Null
        }
        else {
            [System.Windows.Forms.MessageBox]::Show(
                "Some installations failed:`n`n$($installErrors -join "`n")",
                "Installation Results",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
        }
    }

    # ==========================================
    # EVENT HANDLERS
    # ==========================================

    $btnCreateOverview.Add_Click({ Show-ProfilesEditor -mode "Create" -profile $null })

    $txtSearch.Add_TextChanged({ Profiles-ApplySearchFilter -filter $txtSearch.Text })

    $btnSelectAll.Add_Click({
        foreach ($cb in $script:PROFILES_AppCheckBoxes) { if ($cb.Visible) { $cb.Checked = $true } }
        Profiles-UpdateSelectedCounter
    })

    $btnDeselectAll.Add_Click({
        foreach ($cb in $script:PROFILES_AppCheckBoxes) { if ($cb.Visible) { $cb.Checked = $false } }
        Profiles-UpdateSelectedCounter
    })

    $btnCancel.Add_Click({ Show-ProfilesOverview })

    $btnSave.Add_Click({
        $name = $script:PROFILES_TxtProfileName.Text
        if ($null -ne $name) { $name = $name.Trim() } else { $name = "" }
        $selectedApps = @(Profiles-GetSelectedEditorApplications)

        if ($script:PROFILES_View -eq "Editor" -and $script:PROFILES_EditingProfileId) {
            try {
                $updated = Update-CustomProfile -Id $script:PROFILES_EditingProfileId -Name $name -Applications $selectedApps
                # Invalidate cache so updated profile shows in overview
                $script:PROFILES_CachedProfiles = $null
                [System.Windows.Forms.MessageBox]::Show(
                    "Profile '$($updated.Name)' saved successfully.",
                    "Profiles",
                    [System.Windows.Forms.MessageBoxButtons]::OK,
                    [System.Windows.Forms.MessageBoxIcon]::Information
                ) | Out-Null
                Show-ProfilesOverview
            }
            catch {
                [System.Windows.Forms.MessageBox]::Show(
                    $_.Exception.Message,
                    "Profile Error",
                    [System.Windows.Forms.MessageBoxButtons]::OK,
                    [System.Windows.Forms.MessageBoxIcon]::Warning
                ) | Out-Null
            }
        }
        else {
            try {
                $created = New-CustomProfile -Name $name -Applications $selectedApps
                [System.Windows.Forms.MessageBox]::Show(
                    "Profile '$($created.Name)' created successfully.",
                    "Profiles",
                    [System.Windows.Forms.MessageBoxButtons]::OK,
                    [System.Windows.Forms.MessageBoxIcon]::Information
                ) | Out-Null
                # Invalidate cache so new profile shows in overview
                $script:PROFILES_CachedProfiles = $null
                Show-ProfilesOverview
            }
            catch {
                [System.Windows.Forms.MessageBox]::Show(
                    $_.Exception.Message,
                    "Profile Error",
                    [System.Windows.Forms.MessageBoxButtons]::OK,
                    [System.Windows.Forms.MessageBoxIcon]::Warning
                ) | Out-Null
            }
        }
    })

    # ==========================================
    # INITIAL LOAD
    # ==========================================
    Show-ProfilesOverview
}
