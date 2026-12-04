<#
.SYNOPSIS
    Strawberry Windows - OBZ Integration.
    OBZ application database, fetching, refreshing and installing OBZ applications.
#>

# ==========================================
# OBZ INTEGRATION
# ==========================================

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
