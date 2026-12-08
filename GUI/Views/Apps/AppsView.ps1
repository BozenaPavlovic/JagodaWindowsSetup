
<#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Main controller for the Apps section.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")

# Shared application selection (key = application name)
$script:APPS_Selected = @{}

function Show-AppsView {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Ensure selection is always a hashtable
    if ($null -eq $script:APPS_Selected -or
        $script:APPS_Selected -isnot [hashtable]) {
        $script:APPS_Selected = @{}
    }

    # Main content area
    $appsContent = New-Object System.Windows.Forms.Panel
    $appsContent.Dock = [System.Windows.Forms.DockStyle]::Fill
    $appsContent.BackColor = $colors.Background
    $appsContent.AutoScroll = $true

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
        @{ Name = "System";               Text = "System" }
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
        }

        if ($panelMap.ContainsKey($name) -and
            $null -ne $script:APPS_LoadPanel) {
            & $script:APPS_LoadPanel $panelMap[$name]
        }
    }

    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top

    # Bottom toolbar
    $bottomToolbar = New-BottomToolbar -Height 40 -Items @()
    $bottomToolbar.Dock = [System.Windows.Forms.DockStyle]::Bottom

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
