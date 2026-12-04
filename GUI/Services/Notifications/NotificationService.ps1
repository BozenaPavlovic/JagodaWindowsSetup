<#
.SYNOPSIS
    Strawberry Windows - Notification Service.
    Displays global notifications and feedback.
    # ShowNotification()
    # ShowWarning()
    # ShowSuccess()
#>

# Displays global notifications and feedback

function ShowNotification {
    param([string]$Message)

    Write-Host "Notification: $Message" -ForegroundColor Cyan
}

function ShowWarning {
    param([string]$Message)

    Write-Host "Warning: $Message" -ForegroundColor Yellow
}

function ShowSuccess {
    param([string]$Message)

    Write-Host "Success: $Message" -ForegroundColor Green
}
