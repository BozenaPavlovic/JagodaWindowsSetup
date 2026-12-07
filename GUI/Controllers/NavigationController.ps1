<#
.SYNOPSIS
    Strawberry Windows - Navigation Controller.
    Handles navigation between views, coordinates NavigationRail state.
    # Initialize-Navigation()
    # NavigateTo()
    # GoBack()
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load NavigationService
$navServicePath = Join-Path $PSScriptRoot "..\Services\Navigation\NavigationService.ps1"
if (Test-Path -LiteralPath $navServicePath -PathType Leaf) {
    . $navServicePath
}

# Navigation state
$script:NavRail = $null
$script:NavContentPanel = $null
$script:NavInitialized = $false

# Initialize navigation system
function Initialize-Navigation {
    param(
        [System.Windows.Forms.Panel]$NavigationRail,
        [System.Windows.Forms.Panel]$ContentPanel
    )

    $script:NavRail = $NavigationRail
    $script:NavContentPanel = $ContentPanel

    # Set content panel in service
    Set-ContentPanel -Panel $ContentPanel

    # Register all views
    Register-View -ViewName "Home" -Loader { Show-HomeView $args[0] }
    Register-View -ViewName "Apps" -Loader { Show-AppsView $args[0] }
    Register-View -ViewName "AddYourLinks" -Loader { Show-AddYourLinksView $args[0] }
    Register-View -ViewName "Profiles" -Loader { Show-ProfilesView $args[0] }
    Register-View -ViewName "Wallpapers" -Loader { Show-WallpapersView $args[0] }
    Register-View -ViewName "Updates" -Loader { Show-UpdatesView $args[0] }
    Register-View -ViewName "Logs" -Loader { Show-LogsView $args[0] }
    Register-View -ViewName "Appearance" -Loader { Show-AppearanceView $args[0] }
    Register-View -ViewName "Settings" -Loader { Show-SettingsView $args[0] }

    $script:NavInitialized = $true
    Write-Host "Navigation initialized" -ForegroundColor Cyan
}

# Update the global search bar context for the active section.
function Update-SearchContext {
    param([string]$ViewName)

    if (Get-Command Get-ApplicationToolbar -ErrorAction SilentlyContinue) {
        $toolbar = Get-ApplicationToolbar
        if ($toolbar) {
            $searchable = @("Profiles", "Apps", "Wallpapers", "Logs", "Settings") -contains $ViewName
            $toolbar.SetSearchContext($ViewName, $searchable)
        }
    }
}

# Navigate to a view by name
function NavigateTo {
    param([string]$ViewName)

    if (-not $script:NavInitialized) {
        Write-Host "ERROR: Navigation not initialized" -ForegroundColor Red
        return
    }

    Navigate-ToView -ViewName $ViewName

    # Show the secondary toolbar only when the Add your Links section is active.
    if (Get-Command Show-SecondaryToolbar -ErrorAction SilentlyContinue) {
        if ($ViewName -eq "AddYourLinks") { Show-SecondaryToolbar }
        else { Hide-SecondaryToolbar }
    }

    # Update NavigationRail active state
    if ($script:NavRail) {
        $script:NavRail.SetActiveItem($ViewName)
    }

    # Update the global search bar (context-sensitive enable/disable)
    Update-SearchContext -ViewName $ViewName
}

# Go back in history
function GoBack {
    param()

    if (-not $script:NavInitialized) {
        Write-Host "ERROR: Navigation not initialized" -ForegroundColor Red
        return
    }

    Navigate-Back

    # Update NavigationRail active state
    $currentView = Get-ActiveView
    if ($script:NavRail -and $currentView) {
        $script:NavRail.SetActiveItem($currentView)
    }

    if ($currentView) {
        Update-SearchContext -ViewName $currentView
    }
}

# Get current view
function Get-CurrentView {
    return Get-ActiveView
}

# Navigate to Home
function Navigate-Home {
    NavigateTo "Home"
}

# Check if navigation is initialized
function Is-NavigationInitialized {
    return $script:NavInitialized
}