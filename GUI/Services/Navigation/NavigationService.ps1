<#
.SYNOPSIS
    Strawberry Windows - Navigation Service.
    Manages active views, navigation history, and view switching in the content area.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# View registry: maps view names to their loader functions
$script:NavSvc_ViewRegistry = @{}
$script:NavSvc_ContentPanel = $null
$script:NavSvc_ActiveView = $null
$script:NavSvc_NavigationHistory = @()
$script:NavSvc_ViewInstances = @{}  # Cache for view instances to prevent duplicates

# Register a view with its loader function
function Register-View {
    param(
        [string]$ViewName,
        [scriptblock]$Loader
    )
    $script:NavSvc_ViewRegistry[$ViewName] = $Loader
    Write-Host "Registered view: $ViewName" -ForegroundColor Gray
}

# Set the content panel where views will be rendered
function Set-ContentPanel {
    param([System.Windows.Forms.Panel]$Panel)
    $script:NavSvc_ContentPanel = $Panel
}

# Get the current content panel
function Get-ContentPanel {
    return $script:NavSvc_ContentPanel
}

# Navigate to a view by name
function Navigate-ToView {
    param(
        [string]$ViewName,
        [bool]$AddToHistory = $true
    )

    if (-not $script:NavSvc_ContentPanel) {
        Write-Host "ERROR: ContentPanel not set" -ForegroundColor Red
        return
    }

    if (-not $script:NavSvc_ViewRegistry.ContainsKey($ViewName)) {
        Write-Host "ERROR: View '$ViewName' not registered" -ForegroundColor Red
        return
    }

    # Clear current content
    $script:NavSvc_ContentPanel.Controls.Clear()

    # Load and show the view
    $loader = $script:NavSvc_ViewRegistry[$ViewName]
    try {
        & $loader $script:NavSvc_ContentPanel
    }
    catch {
        Write-Host "ERROR loading view '$ViewName': $($_.Exception.Message)" -ForegroundColor Red
        return
    }

    # Update state
    if ($AddToHistory -and $script:NavSvc_ActiveView -ne $ViewName) {
        $script:NavSvc_NavigationHistory += $ViewName
    }
    $script:NavSvc_ActiveView = $ViewName

    Write-Host "Navigated to: $ViewName" -ForegroundColor Cyan
}

# Go back in history
function Navigate-Back {
    param()

    if ($script:NavSvc_NavigationHistory.Count -gt 1) {
        # Remove current view from history
        $script:NavSvc_NavigationHistory = $script:NavSvc_NavigationHistory[0..($script:NavSvc_NavigationHistory.Count - 2)]
        $previousView = $script:NavSvc_NavigationHistory[-1]
        Navigate-ToView -ViewName $previousView -AddToHistory $false
    }
}

# Get active view name
function Get-ActiveView {
    return $script:NavSvc_ActiveView
}

# Get navigation history
function Get-NavigationHistory {
    return $script:NavSvc_NavigationHistory
}

# Check if view is registered
function Is-ViewRegistered {
    param([string]$ViewName)
    return $script:NavSvc_ViewRegistry.ContainsKey($ViewName)
}

# Get all registered view names
function Get-RegisteredViews {
    return $script:NavSvc_ViewRegistry.Keys
}

# Clear history
function Clear-NavigationHistory {
    $script:NavSvc_NavigationHistory = @()
    if ($script:NavSvc_ActiveView) {
        $script:NavSvc_NavigationHistory += $script:NavSvc_ActiveView
    }
}