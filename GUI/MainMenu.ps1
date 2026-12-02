<#
.SYNOPSIS
    Strawberry Windows - Main Application Entry Point.

.DESCRIPTION
    Redirects to the WPF entry point.
    The legacy WinForms GUI has been superseded by GUI/WPF/Main.ps1.
#>

$wpfMain = Join-Path $PSScriptRoot "WPF\Main.ps1"
if (Test-Path -LiteralPath $wpfMain -PathType Leaf) {
    & $wpfMain
}
else {
    Write-Host "WPF entry point not found: $wpfMain" -ForegroundColor Red
    exit 1
}
