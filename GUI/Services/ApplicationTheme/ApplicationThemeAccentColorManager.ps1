<#
.SYNOPSIS
    Strawberry Windows - Application Theme Accent Color Manager.
    Manages custom accent colours for JagodaWindowsSetup's OWN interface only.
    Changes: button colours, highlights, control accent within the app.
    Does NOT change Windows system accent colour.
    Code used: GUI\Models\ApplicationTheme\ApplicationThemeAccentColor.ps1, GUI\Services\ApplicationTheme\ApplicationThemeAccentColorManager.ps1
    # SetApplicationThemeAccentColor()
    # GenerateApplicationThemeAccentPalette()
#>

# Manages custom accent colours for the APPLICATION interface only

$script:ApplicationThemeAccentColor = "#FF69B4"

function SetApplicationThemeAccentColor {
    param([string]$Color)

    $script:ApplicationThemeAccentColor = $Color
    Write-Host "Application theme accent colour set to: $Color (app UI only)" -ForegroundColor Cyan
}

function GenerateApplicationThemeAccentPalette {
    param([string]$BaseColor)

    return @($BaseColor)
}
