<#
.SYNOPSIS
    Strawberry Windows - New GUI Application Entry Point.
    Main GUI application entry point.
    # Initialize()
    # Run()
#>

# ==========================================
# INITIALIZATION
# ==========================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:ProjectRoot = $PSScriptRoot
while ($script:ProjectRoot) {
    if (Test-Path -LiteralPath (Join-Path $script:ProjectRoot "main.ps1") -PathType Leaf) {
        break
    }
    $parent = [System.IO.Path]::GetDirectoryName($script:ProjectRoot)
    if ($parent -eq $script:ProjectRoot) { $script:ProjectRoot = $null; break }
    $script:ProjectRoot = $parent
}

if (-not $script:ProjectRoot) {
    throw "Could not locate repository root (main.ps1 not found above $PSScriptRoot)"
}

# ==========================================
# LOAD GUI CORE
# ==========================================

. "$PSScriptRoot\GUIInitializer.ps1"
. "$PSScriptRoot\..\Dependency\ServiceRegistry.ps1"

# ==========================================
# APPLICATION FUNCTIONS
# ==========================================

function Initialize-GUIApplication {
    Write-Host "Initializing Strawberry Windows GUI..." -ForegroundColor Cyan
    Initialize-Services
    Load-Resources
    Load-UserSettings
}

function Run-GUIApplication {
    param()

    try {
        Initialize-GUIApplication

        $mainWindow = Join-Path $PSScriptRoot "..\Views\MainWindow\MainWindow.ps1"
        if (Test-Path -LiteralPath $mainWindow -PathType Leaf) {
            . $mainWindow
            Show-MainWindow
        }
        else {
            throw "MainWindow view not found: $mainWindow"
        }
    }
    catch {
        Write-Host "GUI ERROR: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# ==========================================
# START APPLICATION
# ==========================================

if ($MyInvocation.PSCommandPath -eq $PSScriptRoot) {
    Run-GUIApplication
}
