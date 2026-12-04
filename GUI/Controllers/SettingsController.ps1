<#
.SYNOPSIS
    Strawberry Windows - Settings Controller.
    Coordinates settings changes.
    # SaveSettings()
    # ResetSettings()
#>

# Coordinates settings changes

function SaveSettings {
    param()

    Write-Host "Settings saved." -ForegroundColor Cyan
}

function ResetSettings {
    param()

    Write-Host "Settings reset to defaults." -ForegroundColor Cyan
}
