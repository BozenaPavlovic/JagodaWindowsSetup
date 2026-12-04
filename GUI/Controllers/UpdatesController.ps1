<#
.SYNOPSIS
    Strawberry Windows - Updates Controller.
    Handles application update GUI interactions.
    # CheckForUpdates()
    # UpdateApplication()
    # UpdateAllApplications()
    # RefreshUpdateList()
    # Handles update progress and results received from integration
#>

# Handles application update GUI interactions

$script:UpdateStatus = "Idle"

function CheckForUpdates {
    param()

    Write-Host "Checking for updates..." -ForegroundColor Cyan
    $script:UpdateStatus = "Checking"
}

function UpdateApplication {
    param([string]$ApplicationName)

    Write-Host "Updating: $ApplicationName" -ForegroundColor Cyan
    $script:UpdateStatus = "Updating"
}

function UpdateAllApplications {
    param()

    Write-Host "Updating all applications..." -ForegroundColor Cyan
    $script:UpdateStatus = "Updating"
}

function RefreshUpdateList {
    param()

    Write-Host "Refreshing update list..." -ForegroundColor Cyan
}
