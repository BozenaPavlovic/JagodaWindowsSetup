<#
.SYNOPSIS
    Strawberry Windows - Installation Progress Integration.
    Installation progress, status and results.
#>

# ==========================================
# INSTALLATION PROGRESS
# ==========================================

function New-InstallationProgress {
    param([string]$ApplicationName, [string]$Status, [int]$PercentComplete)

    return [PSCustomObject]@{
        ApplicationName = $ApplicationName
        Status          = $Status
        PercentComplete = $PercentComplete
        Timestamp       = Get-Date
    }
}

function Show-InstallationProgress {
    param($Progress)

    Write-Host "[$($Progress.PercentComplete)%] $($Progress.ApplicationName) - $($Progress.Status)" -ForegroundColor Cyan
}
