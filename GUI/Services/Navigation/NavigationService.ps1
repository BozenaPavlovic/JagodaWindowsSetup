<#
.SYNOPSIS
    Strawberry Windows - Navigation Service.
    Manages active views and navigation history.
#>

# Manages active views and navigation history

$script:ActiveView = $null
$script:NavigationHistory = @()

function Set-ActiveView {
    param([string]$ViewName)

    $script:ActiveView = $ViewName
    $script:NavigationHistory += $ViewName
    Write-Host "Active view set to: $ViewName" -ForegroundColor Cyan
}

function Get-ActiveView {
    param()

    return $script:ActiveView
}
