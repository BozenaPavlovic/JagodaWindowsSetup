
<#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Main controller for the Apps section.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Integration\Backend\Apps\AppsIntegration.ps1")

function Show-AppsView {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    # ==========================================
    # ENSURE BACKEND IS LOADED ($Global:Apps)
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

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Main content area
    $appsContent = New-Object System.Windows.Forms.Panel
    $appsContent.Dock = [System.Windows.Forms.DockStyle]::Fill
    $appsContent.BackColor = $colors.Background
    $appsContent.AutoScroll = $true

    # Cache content panel at script scope (install handler runs at script scope)
    $script:APPS_AppsContent = $appsContent

    # Panel loader
    $loadPanel = {
        param($PanelName)

        $appsContent.Controls.Clear()

        $panelPath = Join-Path $PSScriptRoot "Panels\$PanelName.ps1"

        if (-not (Test-Path $panelPath)) {
            Write-Warning "Apps panel not found: $panelPath"
            return
        }

        . $panelPath

        $panelFunction = "Show-$PanelName"
        $command = Get-Command $panelFunction -ErrorAction SilentlyContinue

        if ($null -eq $command) {
            Write-Warning "Apps panel function not found: $panelFunction"
            return
        }

        & $command -ContentPanel $appsContent
    }.GetNewClosure()

    # Make loader available to toolbar click handler
    $script:APPS_LoadPanel = $loadPanel

    # Category toolbar
    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "All";                  Text = "All" },
        @{ Name = "Browsers";             Text = "Browsers" },
        @{ Name = "Communication";        Text = "Communication" },
        @{ Name = "Development";          Text = "Development" },
        @{ Name = "GraphicsDesign";       Text = "Graphics & Design" },
        @{ Name = "Multimedia";           Text = "Multimedia" },
        @{ Name = "OfficeProductivity";   Text = "Office & Productivity" },
        @{ Name = "Utilities";            Text = "Utilities" },
        @{ Name = "Security";             Text = "Security" },
        @{ Name = "System";               Text = "System" },
        @{ Name = "Installer";            Text = "Installer" }
    ) -OnItemClick {
        param($name)

        $panelMap = @{
            "All"                = "AllAppsPanel"
            "Browsers"           = "BrowsersPanel"
            "Communication"      = "CommunicationPanel"
            "Development"        = "DevelopmentPanel"
            "GraphicsDesign"     = "GraphicsDesignPanel"
            "Multimedia"         = "MultimediaPanel"
            "OfficeProductivity" = "OfficeProductivityPanel"
            "Utilities"          = "UtilitiesPanel"
            "Security"           = "SecurityPanel"
            "System"             = "SystemPanel"
            "Installer"          = "InstallerPanel"
        }

        if ($panelMap.ContainsKey($name) -and
            $null -ne $script:APPS_LoadPanel) {
            & $script:APPS_LoadPanel $panelMap[$name]
        }
    }

    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top

    # Bottom toolbar
    $bottomToolbar = New-BottomToolbar -Height 40 -Items @(
        @{ Name = "Install"; Text = "Install" }
    ) -OnItemClick {
        param($name)

        if ($name -eq "Install") {
            & $script:APPS_InstallSelected
        }
    }
    $bottomToolbar.Dock = [System.Windows.Forms.DockStyle]::Bottom

    # Cache install button reference at script scope (avoids closure issues with
    # PowerShell 5.1 locals not surviving into script-scoped scriptblocks).
    $script:APPS_InstallBtn = $bottomToolbar.Tag["Items"]["Install"]

    # ==========================================
    # INSTALL SELECTED APPLICATIONS
    # ==========================================
    $script:APPS_InstallSelected = {
        $installBtn = $script:APPS_InstallBtn
        $appsContent = $script:APPS_AppsContent

        $selectedApps = @()
        if ($null -ne $appsContent) {
            # Find the AllAppsList panel (contains checkboxes) by walking controls
            $listPanel = $null
            foreach ($child in $appsContent.Controls) {
                if ($child.Name -eq "AllAppsList") { $listPanel = $child; break }
            }

            if ($null -ne $listPanel) {
                $selectedApps = @(
                    $listPanel.Controls |
                        Where-Object { $_ -is [System.Windows.Forms.CheckBox] -and $_.Checked } |
                        ForEach-Object { $_.Tag }
                )
            }
        }

        if ($selectedApps.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show(
                "Select at least one application.",
                "Apps Installer",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
            return
        }

        $confirmation = [System.Windows.Forms.MessageBox]::Show(
            "Install $($selectedApps.Count) selected applications?",
            "Confirm Installation",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question
        )
        if ($confirmation -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        $Global:AutoMode = $true

        if ($null -ne $installBtn) { $installBtn.Enabled = $false }
        $script:APPS_AppsContent.Enabled = $false
        $script:APPS_AppsContent.Cursor = [System.Windows.Forms.Cursors]::WaitCursor

        $installErrors = @()
        try {
            $totalApps = $selectedApps.Count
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
        finally {
            if ($null -ne $installBtn) { $installBtn.Enabled = $true }
            $script:APPS_AppsContent.Enabled = $true
            $script:APPS_AppsContent.Cursor = [System.Windows.Forms.Cursors]::Default
        }

        if ($installErrors.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show(
                "Installation session finished.",
                "Apps Installer",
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

    # Add controls
    $ContentPanel.Controls.Add($appsContent)
    $ContentPanel.Controls.Add($bottomToolbar)
    $ContentPanel.Controls.Add($toolbar)

    # Open All panel
    $loadPanel.Invoke("AllAppsPanel")

    # Set active category, if supported by toolbar
    if ($null -ne $toolbar -and
        $toolbar.PSObject.Methods.Name -contains "SetActiveItem") {
        $toolbar.SetActiveItem("All")
    }
}
