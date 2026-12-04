<#
.SYNOPSIS
    Strawberry Windows - Apps Integration.
    Application database, application detection, installation and uninstallation.
#>

# ==========================================
# APPS INTEGRATION
# ==========================================

function Get-GuiApps {
    param()

    # Returns applications from the existing backend database ($Global:Apps).
    if ($Global:Apps) {
        return $Global:Apps
    }

    return @()
}

function Find-GuiInstalledApp {
    param([string]$Pattern)

    # Wraps existing backend app detection (Find-InstalledApp).
    if (Get-Command Find-InstalledApp -ErrorAction SilentlyContinue) {
        return Find-InstalledApp -Pattern $Pattern
    }

    return $null
}

function Install-GuiApplication {
    param($App, [int]$Index, [int]$Total)

    # Wraps existing backend installation (Install-OneApp).
    if (Get-Command Install-OneApp -ErrorAction SilentlyContinue) {
        return Install-OneApp -App $App -Index $Index -Total $Total
    }

    throw "Install-OneApp backend function not available"
}
