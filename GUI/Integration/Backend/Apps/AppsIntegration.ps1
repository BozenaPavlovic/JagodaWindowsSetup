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

function Get-GuiInstalledPrograms {
    param()

    # Returns installed programs from the uninstaller backend.
    if (Get-Command Get-InstalledPrograms -ErrorAction SilentlyContinue) {
        return Get-InstalledPrograms
    }

    return @()
}

function Uninstall-GuiApplication {
    param([string]$ProgramName, $InputProgram, [switch]$Silent)

    # Wraps existing backend uninstallation (Uninstall-OneApp).
    if (Get-Command Uninstall-OneApp -ErrorAction SilentlyContinue) {
        return Uninstall-OneApp -ProgramName $ProgramName -InputProgram $InputProgram -Silent:$Silent
    }

    throw "Uninstall-OneApp backend function not available"
}

function Uninstall-GuiMultipleApps {
    param([array]$Programs, [switch]$Silent)

    # Wraps existing backend multiple uninstallation (Uninstall-MultipleApps).
    if (Get-Command Uninstall-MultipleApps -ErrorAction SilentlyContinue) {
        return Uninstall-MultipleApps -Programs $Programs -Silent:$Silent
    }

    throw "Uninstall-MultipleApps backend function not available"
}

function Get-GuiOBZApplications {
    param()

    # Returns OBZ applications from the existing backend database.
    if (Get-Command Get-OBZApplicationDatabase -ErrorAction SilentlyContinue) {
        return Get-OBZApplicationDatabase
    }

    return @()
}

function Refresh-GuiOBZDatabase {
    param()

    # Triggers existing backend OBZ database refresh.
    if (Get-Command Update-OBZApplicationDatabase -ErrorAction SilentlyContinue) {
        return Update-OBZApplicationDatabase
    }

    return [PSCustomObject]@{ Status = "Unavailable"; Count = 0; Message = "OBZ backend not available" }
}

function Install-GuiOBZApplication {
    param([string]$Id, $Application, $Arguments)

    # Wraps existing backend OBZ install (Install-OBZApplication).
    if (Get-Command Install-OBZApplication -ErrorAction SilentlyContinue) {
        return Install-OBZApplication -Id $Id -Application $Application -Arguments $Arguments
    }

    throw "Install-OBZApplication backend function not available"
}

function Get-GuiCustomProfiles {
    param()

    # Returns custom profiles from the profile backend.
    if (Get-Command Get-AllCustomProfiles -ErrorAction SilentlyContinue) {
        return Get-AllCustomProfiles
    }

    return @()
}

function Resolve-GuiProfileApplications {
    param($Profile)

    # Resolves profile applications using the profile controller.
    if (Get-Command Resolve-ProfileApplications -ErrorAction SilentlyContinue) {
        return Resolve-ProfileApplications -Profile $Profile
    }

    return [PSCustomObject]@{ Resolved = @(); Missing = @(); UnavailableOBZ = @(); IsValid = $false }
}
