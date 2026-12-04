<#
.SYNOPSIS
    Strawberry Windows - GUI Initializer.
    Loads GUI classes, services, resources and settings.
    # InitializeServices()
    # LoadResources()
    # LoadUserSettings()
#>

# ==========================================
# SERVICES
# ==========================================

function Initialize-Services {
    Write-Host "Loading GUI services..." -ForegroundColor Cyan

    $servicePaths = @(
        "..\Services\Navigation\NavigationService.ps1",
        "..\Services\ApplicationTheme\ApplicationThemeManager.ps1",
        "..\Services\ApplicationTheme\ApplicationThemeAccentColorManager.ps1",
        "..\Services\WindowsTheme\WindowsThemeManager.ps1",
        "..\Services\Localization\LocalizationManager.ps1",
        "..\Services\Animation\AnimationManager.ps1",
        "..\Services\Settings\SettingsManager.ps1",
        "..\Services\Settings\FeatureManager.ps1",
        "..\Services\Notifications\NotificationService.ps1"
    )

    foreach ($path in $servicePaths) {
        $full = Join-Path $PSScriptRoot $path
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            . $full
        }
    }
}

# ==========================================
# RESOURCES
# ==========================================

function Load-Resources {
    Write-Host "Loading GUI resources..." -ForegroundColor Cyan
    # Theme palettes, accent colours, fonts, icons and language resources are loaded here.
}

# ==========================================
# USER SETTINGS
# ==========================================

function Load-UserSettings {
    Write-Host "Loading user settings..." -ForegroundColor Cyan
    # Reads persisted GUI settings and feature states from repositories.
}
