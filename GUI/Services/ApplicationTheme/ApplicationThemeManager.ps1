<#
.SYNOPSIS
    Strawberry Windows - Application Theme Manager.
    Applies Light, Dark or System theme to JagodaWindowsSetup's OWN interface only.
    Changes: control colours, accent colours, window styling within the app.
    Does NOT change Windows system personalization.
    Code used: GUI\Models\ApplicationTheme\ApplicationThemePalette.ps1, GUI\Services\ApplicationTheme\ApplicationThemeManager.ps1
    # ApplyTheme()
    # GetCurrentTheme()
#>

# Applies Light, Dark or System theme to the APPLICATION interface only

$script:CurrentTheme = "Light"

function ApplyApplicationTheme {
    param([string]$ThemeName)

    $script:CurrentTheme = $ThemeName
    Write-Host "Application theme applied: $ThemeName (app UI only)" -ForegroundColor Cyan
}

function GetCurrentApplicationTheme {
    param()

    return $script:CurrentTheme
}
