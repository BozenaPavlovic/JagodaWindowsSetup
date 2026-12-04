<#
.SYNOPSIS
    Strawberry Windows - Settings Manager.
    Reads and updates application preferences.
    # LoadSettings()
    # SaveSettings()
#>

# Reads and updates application preferences

$script:Settings = @{}

function LoadSettings {
    param()

    Write-Host "Loading GUI settings..." -ForegroundColor Cyan
    return $script:Settings
}

function SaveSettings {
    param($Settings)

    $script:Settings = $Settings
    Write-Host "GUI settings saved." -ForegroundColor Cyan
}
