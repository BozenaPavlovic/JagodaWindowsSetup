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
    param([string]$GuiRoot)

    Write-Host "Loading GUI services..." -ForegroundColor Cyan

    $servicePaths = @(
        "Services\Navigation\NavigationService.ps1",
        "Services\ApplicationTheme\ApplicationThemeManager.ps1",
        "Services\ApplicationTheme\ApplicationThemeAccentColorManager.ps1",
        "Services\WindowsTheme\WindowsThemeManager.ps1",
        "Services\Localization\LocalizationManager.ps1",
        "Services\Animation\AnimationManager.ps1",
        "Services\Settings\SettingsManager.ps1",
        "Services\Settings\FeatureManager.ps1",
        "Services\Notifications\NotificationService.ps1"
    )

    foreach ($path in $servicePaths) {
        $full = Join-Path $GuiRoot $path
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            . $full
        }
        else {
            Write-Host "Service not found: $full" -ForegroundColor Yellow
        }
    }
}

# ==========================================
# RESOURCES
# ==========================================

function Load-Resources {
    param([string]$GuiRoot)

    Write-Host "Loading GUI resources..." -ForegroundColor Cyan

    # Load theme palette definitions
    $themePath = Join-Path $GuiRoot "Models\ApplicationTheme\ApplicationThemePalette.ps1"
    if (Test-Path -LiteralPath $themePath -PathType Leaf) {
        . $themePath
    }

    # Load accent color definitions
    $accentPath = Join-Path $GuiRoot "Models\ApplicationTheme\ApplicationThemeAccentColor.ps1"
    if (Test-Path -LiteralPath $accentPath -PathType Leaf) {
        . $accentPath
    }

    # Load Windows theme definitions
    $winThemePath = Join-Path $GuiRoot "Models\WindowsTheme\WindowsThemeDefinition.ps1"
    if (Test-Path -LiteralPath $winThemePath -PathType Leaf) {
        . $winThemePath
    }

    # Load localization resources
    $langDir = Join-Path $GuiRoot "Resources\Languages"
    if (Test-Path -LiteralPath $langDir -PathType Container) {
        $langFiles = Get-ChildItem -LiteralPath $langDir -Filter "*.json"
        foreach ($file in $langFiles) {
            Write-Host "  Language: $($file.BaseName)" -ForegroundColor Gray
        }
    }

    # Theme resource directories (palettes, fonts, icons)
    $themeDirs = @(
        "ApplicationThemeResources\Light",
        "ApplicationThemeResources\Dark",
        "ApplicationThemeResources\Accent",
        "WindowsThemeResources\Light",
        "WindowsThemeResources\Dark",
        "WindowsThemeResources\Accent",
        "Resources\Icons",
        "Resources\Fonts"
    )

    foreach ($dir in $themeDirs) {
        $full = Join-Path $GuiRoot $dir
        if (Test-Path -LiteralPath $full -PathType Container) {
            Write-Host "  Resources: $dir" -ForegroundColor Gray
        }
    }
}

# ==========================================
# USER SETTINGS
# ==========================================

function Load-UserSettings {
    param([string]$GuiRoot)

    Write-Host "Loading user settings..." -ForegroundColor Cyan

    $settingsPath = Join-Path $GuiRoot "Configuration\DefaultGUISettings.json"
    if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
        $json = Get-Content -LiteralPath $settingsPath -Raw
        $settings = $json | ConvertFrom-Json

        if ($settings) {
            Write-Host "  Language: $($settings.language)" -ForegroundColor Gray
            Write-Host "  Base Theme: $($settings.baseTheme)" -ForegroundColor Gray
            Write-Host "  Accent Color: $($settings.accentColor)" -ForegroundColor Gray
            Write-Host "  Animations: $($settings.enableAnimations)" -ForegroundColor Gray
            Write-Host "  Notifications: $($settings.enableNotifications)" -ForegroundColor Gray

            # Apply settings to services if available
            if (Get-Command ApplyApplicationTheme -ErrorAction SilentlyContinue) {
                ApplyApplicationTheme $settings.baseTheme
            }
            if (Get-Command SetApplicationThemeAccentColor -ErrorAction SilentlyContinue) {
                SetApplicationThemeAccentColor $settings.accentColor
            }
        }
    }
    else {
        Write-Host "  Default settings file not found, using defaults" -ForegroundColor Yellow
    }
}