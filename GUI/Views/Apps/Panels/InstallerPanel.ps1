<#
.SYNOPSIS
    Strawberry Windows - Installer Panel.
    Application installer/uninstaller with profile support and OBZ integration.
#>

. (Join-Path $PSScriptRoot "..\..\Integration\Backend\Apps\AppsIntegration.ps1")
. (Join-Path $PSScriptRoot "..\..\Integration\Backend\OBZ\OBZIntegration.ps1")
. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

$script:InstallerMode = "Install"
$script:checks = @()
$script:obzChecks = @()
$script:ObzAvailable = $false
$script:AppPanelControl = $null
$script:ObzPanelControl = $null
$script:ButtonPanelControl = $null
$script:TitleControl = $null
$script:ToggleModeControl = $null
$script:InstallButtonControl = $null

function Show-InstallerPanel {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors
    $script:ContentPanelRef = $ContentPanel

    # Initialize OBZ availability
    Initialize-ObzBackend

    # Main container
    $mainContainer = New-Object System.Windows.Forms.Panel
    $mainContainer.Dock = [System.Windows.Forms.DockStyle]::Fill
    $mainContainer.BackColor = $colors.Background
    $mainContainer.AutoScroll = $true

    # Title
    $title = New-Object System.Windows.Forms.Label
    $title.Name = "Title"
    $title.Text = "SELECT APPLICATIONS"
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $title.Location = New-Object System.Drawing.Point(20, 15)
    $title.AutoSize = $true
    $title.ForeColor = $colors.Text
    $mainContainer.Controls.Add($title)
    $script:TitleControl = $title

    # Mode toggle button
    $toggleMode = New-Object System.Windows.Forms.Button
    $toggleMode.Name = "ToggleMode"
    $toggleMode.Text = "Switch to Uninstall Mode"
    $toggleMode.Location = New-Object System.Drawing.Point(520, 10)
    $toggleMode.Size = New-Object System.Drawing.Size(160, 30)
    $toggleMode.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $toggleMode.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $toggleMode.FlatAppearance.BorderSize = 0
    $toggleMode.BackColor = $colors.Accent
    $toggleMode.ForeColor = [System.Drawing.Color]::White
    $toggleMode.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $toggleMode.Cursor = [System.Windows.Forms.Cursors]::Hand
    $toggleMode.Add_Click({
        $script:InstallerMode = if ($script:InstallerMode -eq "Uninstall") { "Install" } else { "Uninstall" }
        Update-ModeUI
        Refresh-AllLists
    })
    $mainContainer.Controls.Add($toggleMode)
    $script:ToggleModeControl = $toggleMode

    # OBZ Panel (Install mode only)
    $obzPanel = New-Object System.Windows.Forms.Panel
    $obzPanel.Name = "ObzPanel"
    $obzPanel.Location = New-Object System.Drawing.Point(20, 55)
    $obzPanel.Size = New-Object System.Drawing.Size(660, 150)
    $obzPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $obzPanel.AutoScroll = $true
    $obzPanel.BorderStyle = "FixedSingle"
    $obzPanel.BackColor = $colors.Surface
    $obzPanel.Visible = ($script:InstallerMode -eq "Install")
    $mainContainer.Controls.Add($obzPanel)
    $script:ObzPanelControl = $obzPanel

    # Application Panel
    $appPanel = New-Object System.Windows.Forms.Panel
    $appPanel.Name = "AppPanel"
    $appPanel.Location = New-Object System.Drawing.Point(20, 220)
    $appPanel.Size = New-Object System.Drawing.Size(660, 300)
    $appPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $appPanel.AutoScroll = $true
    $appPanel.BorderStyle = "FixedSingle"
    $appPanel.BackColor = $colors.Surface
    $mainContainer.Controls.Add($appPanel)

    # Hover mouse wheel scroll (no click required)
    $appPanel.Add_MouseWheel({
        $delta = $_.Delta
        $scroll = [System.Windows.Forms.ScrollEventType]::SmallIncrement
        if ($delta -gt 0) { $scroll = [System.Windows.Forms.ScrollEventType]::SmallDecrement }
        $this.VerticalScroll.Value = [Math]::Max($this.VerticalScroll.Minimum, [Math]::Min($this.VerticalScroll.Maximum - $this.VerticalScroll.LargeChange, $this.VerticalScroll.Value - ($delta / 120) * $this.VerticalScroll.SmallChange))
    })
    $obzPanel.Add_MouseWheel({
        $delta = $_.Delta
        $scroll = [System.Windows.Forms.ScrollEventType]::SmallIncrement
        if ($delta -gt 0) { $scroll = [System.Windows.Forms.ScrollEventType]::SmallDecrement }
        $this.VerticalScroll.Value = [Math]::Max($this.VerticalScroll.Minimum, [Math]::Min($this.VerticalScroll.Maximum - $this.VerticalScroll.LargeChange, $this.VerticalScroll.Value - ($delta / 120) * $this.VerticalScroll.SmallChange))
    })

    # Bottom button panel
    $buttonPanel = New-Object System.Windows.Forms.Panel
    $buttonPanel.Name = "ButtonPanel"
    $buttonPanel.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $buttonPanel.Height = 60
    $buttonPanel.BackColor = $colors.Surface
    $mainContainer.Controls.Add($buttonPanel)

    # Select All
    $selectAll = New-Object System.Windows.Forms.Button
    $selectAll.Text = "Select All"
    $selectAll.Location = New-Object System.Drawing.Point(20, 12)
    $selectAll.Size = New-Object System.Drawing.Size(115, 35)
    $selectAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $selectAll.FlatAppearance.BorderSize = 1
    $selectAll.FlatAppearance.BorderColor = $colors.Border
    $selectAll.BackColor = $colors.Surface
    $selectAll.ForeColor = $colors.Text
    $selectAll.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $selectAll.Cursor = [System.Windows.Forms.Cursors]::Hand
    $selectAll.Add_Click({
        foreach ($cb in $script:checks) { $cb.Checked = $true }
        foreach ($cb in $script:obzChecks) { $cb.Checked = $true }
    })
    $buttonPanel.Controls.Add($selectAll)

    # Deselect All
    $deselectAll = New-Object System.Windows.Forms.Button
    $deselectAll.Text = "Deselect All"
    $deselectAll.Location = New-Object System.Drawing.Point(145, 12)
    $deselectAll.Size = New-Object System.Drawing.Size(115, 35)
    $deselectAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $deselectAll.FlatAppearance.BorderSize = 1
    $deselectAll.FlatAppearance.BorderColor = $colors.Border
    $deselectAll.BackColor = $colors.Surface
    $deselectAll.ForeColor = $colors.Text
    $deselectAll.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $deselectAll.Cursor = [System.Windows.Forms.Cursors]::Hand
    $deselectAll.Add_Click({
        foreach ($cb in $script:checks) { $cb.Checked = $false }
        foreach ($cb in $script:obzChecks) { $cb.Checked = $false }
    })
    $buttonPanel.Controls.Add($deselectAll)

    # Install/Uninstall button
    $installBtn = New-Object System.Windows.Forms.Button
    $installBtn.Name = "InstallButton"
    $installBtn.Text = "Install Selected"
    $installBtn.Location = New-Object System.Drawing.Point(565, 12)
    $installBtn.Size = New-Object System.Drawing.Size(170, 35)
    $installBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $installBtn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $installBtn.FlatAppearance.BorderSize = 0
    $installBtn.BackColor = $colors.Accent
    $installBtn.ForeColor = [System.Drawing.Color]::White
    $installBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $installBtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $installBtn.Add_Click({ Execute-SelectedApplications -InstallButton $installBtn })
    $buttonPanel.Controls.Add($installBtn)
    $script:InstallButtonControl = $installBtn

    $ContentPanel.Controls.Add($mainContainer)

    # Initial load
    Refresh-AllLists
}

function Initialize-ObzBackend {
    if (Get-Command Get-OBZApplication -ErrorAction SilentlyContinue) {
        $script:ObzAvailable = $true
    }
    else {
        $script:ObzAvailable = $false
        try {
            $refreshResult = Refresh-GuiOBZDatabase
            if (Get-Command Get-OBZApplication -ErrorAction SilentlyContinue) {
                $script:ObzAvailable = $true
            }
        }
        catch { }
    }
}

function Update-ModeUI {
    if ($null -ne $script:TitleControl) {
        $script:TitleControl.Text = if ($script:InstallerMode -eq "Uninstall") { "UNINSTALL APPLICATIONS" } else { "SELECT APPLICATIONS" }
    }
    if ($null -ne $script:ToggleModeControl) {
        $script:ToggleModeControl.Text = if ($script:InstallerMode -eq "Uninstall") { "Switch to Install Mode" } else { "Switch to Uninstall Mode" }
    }
    if ($null -ne $script:ObzPanelControl) {
        $script:ObzPanelControl.Visible = ($script:InstallerMode -eq "Install")
    }
    if ($null -ne $script:InstallButtonControl) {
        $script:InstallButtonControl.Text = if ($script:InstallerMode -eq "Uninstall") { "Uninstall Selected" } else { "Install Selected" }
    }
}

function Refresh-AllLists {
    Refresh-ObzList
    Refresh-AppList
}

function Refresh-ObzList {
    $obzPanel = $script:ObzPanelControl

    if ($null -eq $obzPanel) { return }

    $script:obzChecks = @()
    $obzPanel.Controls.Clear()

    $header = New-Object System.Windows.Forms.Label
    $header.Text = "OBZ APPLICATIONS"
    $header.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $header.Location = New-Object System.Drawing.Point(10, 6)
    $header.Size = New-Object System.Drawing.Size(400, 22)
    $header.ForeColor = $colors.Text
    $obzPanel.Controls.Add($header)

    $y = 34

    if (-not $script:ObzAvailable) {
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = "OBZ backend unavailable."
        $lbl.Location = New-Object System.Drawing.Point(10, $y)
        $lbl.Size = New-Object System.Drawing.Size(600, 22)
        $lbl.ForeColor = $colors.TextSecondary
        $obzPanel.Controls.Add($lbl)
        return
    }

    $obzApps = @(Get-GuiOBZApplications)

    if ($obzApps.Count -eq 0) {
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = "No OBZ applications available. Click refresh to update."
        $lbl.Location = New-Object System.Drawing.Point(10, $y)
        $lbl.Size = New-Object System.Drawing.Size(600, 22)
        $lbl.ForeColor = $colors.TextSecondary
        $obzPanel.Controls.Add($lbl)
        return
    }

    foreach ($obzApp in ($obzApps | Sort-Object Name)) {
        $cb = New-Object System.Windows.Forms.CheckBox
        $cb.Text = "$($obzApp.Name)  ($($obzApp.FileName))"
        $cb.Tag = $obzApp
        $cb.Checked = $true
        $cb.Location = New-Object System.Drawing.Point(28, $y)
        $cb.Size = New-Object System.Drawing.Size(600, 24)
        $cb.Font = New-Object System.Drawing.Font("Segoe UI", 9)
        $cb.AutoEllipsis = $true
        $cb.ForeColor = $colors.Text

        $obzPanel.Controls.Add($cb)
        $script:obzChecks += $cb
        $y += 26
    }
}

function Refresh-AppList {
    $appPanel = $script:ContentPanelRef.Controls[0].Controls["AppPanel"]

    if ($null -eq $appPanel) { return }

    $script:checks = @()
    $appPanel.Controls.Clear()

    if ($script:InstallerMode -eq "Uninstall") {
        $installed = @(Get-GuiInstalledPrograms)
        $appsToDisplay = @()
        $seen = @{}

        foreach ($inst in $installed) {
            $found = $Global:Apps | Where-Object {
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

            $seen[$key].InstalledPrograms += [PSCustomObject]@{
                DisplayName          = $inst.DisplayName
                DisplayVersion       = $inst.DisplayVersion
                Name                 = $inst.Name
                PSChildName          = $inst.PSChildName
                PackageFullName      = $inst.PackageFullName
                UninstallString      = $inst.UninstallString
                QuietUninstallString = $inst.QuietUninstallString
                Source               = $inst.Source
            }

            if (-not $seen[$key].InstalledVersion -and $inst.DisplayVersion) {
                $seen[$key].InstalledVersion = $inst.DisplayVersion
            }
        }
    }
    else {
        $appsToDisplay = @(Get-GuiApps)
    }

    if ($appsToDisplay.Count -eq 0) {
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = "No applications found."
        $lbl.Location = New-Object System.Drawing.Point(10, 10)
        $lbl.Size = New-Object System.Drawing.Size(600, 22)
        $lbl.ForeColor = $colors.TextSecondary
        $appPanel.Controls.Add($lbl)
        return
    }

    $groupedApps = $appsToDisplay | Group-Object -Property {
        if ($_.Category) { $_.Category } else { "Other" }
    } | Sort-Object Name

    $y = 10

    foreach ($group in $groupedApps) {
        $header = New-Object System.Windows.Forms.Label
        $header.Text = $group.Name
        $header.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
        $header.Location = New-Object System.Drawing.Point(10, $y)
        $header.Size = New-Object System.Drawing.Size(600, 22)
        $header.ForeColor = $colors.Text
        $appPanel.Controls.Add($header)
        $y += 26

        foreach ($app in ($group.Group | Sort-Object Name)) {
            $cb = New-Object System.Windows.Forms.CheckBox

            $displayText = if ($app.DisplayName) { $app.DisplayName } else { $app.Name }

            $versionToShow = $null
            if ($script:InstallerMode -eq "Uninstall" -and $app.InstalledVersion) {
                $versionToShow = $app.InstalledVersion
            }
            elseif ($app.Version) {
                $versionToShow = $app.Version
            }

            if ($versionToShow) { $displayText += " $versionToShow" }
            if ($app.Description) { $displayText += "  -  $($app.Description)" }

            $cb.Text = $displayText
            $cb.Tag = $app
            $cb.Checked = $true
            $cb.Location = New-Object System.Drawing.Point(28, $y)
            $cb.Size = New-Object System.Drawing.Size(590, 24)
            $cb.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $cb.AutoEllipsis = $true
            $cb.ForeColor = $colors.Text

            $appPanel.Controls.Add($cb)
            $script:checks += $cb
            $y += 26
        }
        $y += 8
    }
}

function Execute-SelectedApplications {
    param($InstallButton)

    $selectedApps = @(
        $script:checks | Where-Object { $_.Checked } | ForEach-Object { $_.Tag }
    )

    $selectedObz = @()
    if ($script:InstallerMode -eq "Install") {
        $selectedObz = @(
            $script:obzChecks | Where-Object { $_.Checked } | ForEach-Object { $_.Tag }
        )
    }

    if ($selectedApps.Count -eq 0 -and $selectedObz.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            "Select at least one application.",
            "Apps Installer",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
        return
    }

    $actionWord = if ($script:InstallerMode -eq "Uninstall") { "Uninstall" } else { "Install" }

    $confirmation = [System.Windows.Forms.MessageBox]::Show(
        "$actionWord $(($selectedApps.Count + $selectedObz.Count)) selected applications?",
        if ($script:InstallerMode -eq "Uninstall") { "Confirm Uninstall" } else { "Confirm Installation" },
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question
    )

    if ($confirmation -ne [System.Windows.Forms.DialogResult]::Yes) { return }

    $Global:AutoMode = $true

    $InstallButton.Enabled = $false
    $script:ContentPanelRef.Enabled = $false
    $script:ContentPanelRef.Cursor = [System.Windows.Forms.Cursors]::WaitCursor

    $installErrors = @()

    try {
        if ($script:InstallerMode -eq "Uninstall") {
            $uninstallResults = Uninstall-GuiMultipleApps -Programs $selectedApps -Silent

            foreach ($r in $uninstallResults) {
                if ($r.Status -eq "FAILED") {
                    $installErrors += "$($r.ProgramName): $($r.Message)"
                }
            }
        }
        else {
            # OBZ applications
            if ($selectedObz.Count -gt 0 -and $script:ObzAvailable) {
                $obzTotal = $selectedObz.Count
                $obzCurrent = 0

                foreach ($obzApp in $selectedObz) {
                    $obzCurrent++
                    Write-Host "`nOBZ Progress: $obzCurrent of $obzTotal applications" -ForegroundColor Cyan

                    $obzResult = Install-GuiOBZApplication -Id $obzApp.Id

                    if ($obzResult.Status -eq "Error") {
                        $installErrors += "$($obzApp.Name): $($obzResult.Message)"
                    }

                    [System.Windows.Forms.Application]::DoEvents()
                }
            }

            # Standard applications
            $totalApps = @($selectedApps).Count
            $currentApp = 0

            foreach ($app in $selectedApps) {
                $currentApp++

                try {
                    Write-Host "`nProgress: $currentApp of $totalApps applications" -ForegroundColor Cyan
                    Install-GuiApplication -App $app -Index $currentApp -Total $totalApps
                }
                catch {
                    $installErrors += "$($app.Name): $($_.Exception.Message)"
                }

                [System.Windows.Forms.Application]::DoEvents()
            }
        }
    }
    finally {
        $InstallButton.Enabled = $true
        $script:ContentPanelRef.Enabled = $true
        $script:ContentPanelRef.Cursor = [System.Windows.Forms.Cursors]::Default
    }

    if ($installErrors.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            if ($script:InstallerMode -eq "Uninstall") { "Uninstall session finished." } else { "Installation session finished." },
            "Apps Installer",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
    }
    else {
        [System.Windows.Forms.MessageBox]::Show(
            if ($script:InstallerMode -eq "Uninstall") {
                "Some uninstalls failed:`n`n$($installErrors -join "`n")"
            }
            else {
                "Some installations failed:`n`n$($installErrors -join "`n")"
            },
            if ($script:InstallerMode -eq "Uninstall") { "Uninstall Results" } else { "Installation Results" },
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
    }
}

Export-ModuleMember -Function Show-InstallerPanel