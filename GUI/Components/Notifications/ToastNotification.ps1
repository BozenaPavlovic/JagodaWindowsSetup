<#
.SYNOPSIS
    Strawberry Windows - Toast Notification.
    Reusable notification visual component.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Reusable notification visual component

function Show-ToastNotification {
    param([string]$Message, [string]$Type)

    Write-Host "Toast [$Type]: $Message" -ForegroundColor Cyan
}
