<#
.SYNOPSIS
    Strawberry Windows - WPF Application Entry Point.

.DESCRIPTION
    Initializes the WPF application foundation:
    loads required assemblies, custom converters, shared resources,
    and launches the Main Menu window.

    MVC pattern per window:
      Model      - data + backend calls (no UI)
      Controller - connects Model to View via event handlers
      View       - XAML window (no backend logic)

    Navigation between windows is handled in-process so shared
    backend state ($script:) survives across windows.
#>

# ==========================================
# ASSEMBLIES
# ==========================================

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml

# ==========================================
# PATHS
# ==========================================

$script:WpfRoot = $PSScriptRoot
$script:ProjectRoot = Split-Path (Split-Path $script:WpfRoot -Parent) -Parent

# ==========================================
# CUSTOM CONVERTERS (required by MasterResources.xaml xmlns:local)
# ==========================================

$convertersDll = Join-Path $script:WpfRoot "JagodaWindowsSetup.WPF.Converters.dll"
if (Test-Path -LiteralPath $convertersDll -PathType Leaf) {
    Add-Type -Path $convertersDll
}

# ==========================================
# SHARED RESOURCES (central MasterResources.xaml)
# All resources are consolidated inline in
# MasterResources.xaml so every StaticResource
# reference resolves within a single document.
# ==========================================

function Get-ResourceInnerXml {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Host ("Missing resource file: {0}" -f $Path) -ForegroundColor Yellow
        return ""
    }
    $raw = Get-Content -LiteralPath $Path -Raw
    $start = $raw.IndexOf('>')
    $end   = $raw.LastIndexOf('<')
    if ($start -lt 0 -or $end -le $start) { return "" }
    return $raw.Substring($start + 1, $end - $start - 1)
}

$script:ThemeName = "Dark"

function Build-WpfResources {
    param([string]$Theme = "Light")

    $themeFile = if ($Theme -eq "Dark") { "ThemeDark.xaml" } else { "ThemeLight.xaml" }

    $masterInner = Get-ResourceInnerXml -Path (Join-Path $script:WpfRoot "Resources\MasterResources.xaml")
    $themeInner  = Get-ResourceInnerXml -Path (Join-Path $script:WpfRoot "Resources\$themeFile")

    if (-not $themeInner) {
        Write-Host ("Theme file not found or empty: {0}" -f $themeFile) -ForegroundColor Red
        return $null
    }

    $combinedXaml = @"
<ResourceDictionary xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'
                    xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'
                    xmlns:sys='clr-namespace:System;assembly=mscorlib'
                    xmlns:local='clr-namespace:JagodaWindowsSetup.WPF.Converters;assembly=JagodaWindowsSetup.WPF.Converters'>
$masterInner
$themeInner
</ResourceDictionary>
"@

    try {
        $reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($combinedXaml))
        $dict = [System.Windows.Markup.XamlReader]::Load($reader)
        Write-Host ("Loaded WPF resources: {0} entries (theme: {1})" -f $dict.Count, $Theme) -ForegroundColor Green
        return $dict
    }
    catch {
        Write-Host ("Failed to parse WPF resources (theme: {0}): {1}" -f $Theme, $_.Exception.Message) -ForegroundColor Red
        return $null
    }
}

$script:MasterResources = Build-WpfResources -Theme $script:ThemeName
if (-not $script:MasterResources) {
    exit 1
}

# ==========================================
# WINDOW LOADING HELPER
# ==========================================

function Load-XamlWindow {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Host ("Window XAML not found: {0}" -f $Path) -ForegroundColor Red
        return $null
    }

    try {
        $reader = [System.Xml.XmlReader]::Create($Path)
        $window = [System.Windows.Markup.XamlReader]::Load($reader)
        if ($window -is [System.Windows.FrameworkElement] -and $script:MasterResources) {
            $window.Resources.MergedDictionaries.Add($script:MasterResources)
        }
        return $window
    }
    catch {
        Write-Host ("Failed to load window XAML {0}: {1}" -f $Path, $_.Exception.Message) -ForegroundColor Red
        return $null
    }
}

# ==========================================
# MODEL / CONTROLLER LOADING
# ==========================================

function Load-WpfModel {
    param([string]$ModelName)

    $modelPath = Join-Path $script:WpfRoot "Models\$ModelName.ps1"
    if (-not (Test-Path -LiteralPath $modelPath -PathType Leaf)) {
        Write-Host ("Model not found: {0}" -f $modelPath) -ForegroundColor Yellow
        return $false
    }
    . $modelPath
    return $true
}

function Load-WpfController {
    param([string]$ControllerName)

    $controllerPath = Join-Path $script:WpfRoot "Controllers\$ControllerName.ps1"
    if (-not (Test-Path -LiteralPath $controllerPath -PathType Leaf)) {
        Write-Host ("Controller not found: {0}" -f $controllerPath) -ForegroundColor Yellow
        return $false
    }
    . $controllerPath
    return $true
}

# ==========================================
# WINDOW NAVIGATION (in-process, shared state)
# ==========================================

$script:WpfWindows = @{
    "Profile Installer" = @{
        Model    = "ProfileInstallerModel"
        Controller = "ProfileInstallerController"
        View     = "ProfileInstallerWindow.xaml"
    }
    "Apps Installer"    = @{
        Model    = "AppsInstallerModel"
        Controller = "AppsInstallerController"
        View     = "AppsInstallerWindow.xaml"
    }
    "Theme Manager"     = @{
        Model    = "ThemeManagerModel"
        Controller = "ThemeManagerController"
        View     = "ThemeManagerWindow.xaml"
    }
    "Wallpaper Manager" = @{
        Model    = "WallpaperManagerModel"
        Controller = "WallpaperManagerController"
        View     = "WallpaperManagerWindow.xaml"
    }
    "Log Viewer"        = @{
        Model    = "LogViewerModel"
        Controller = "LogViewerController"
        View     = "LogViewerWindow.xaml"
    }
    "About"             = @{
        Model    = "AboutModel"
        Controller = "AboutController"
        View     = "AboutWindow.xaml"
    }
}

$script:OpenWindows = @{}

function Show-WpfWindow {
    param([string]$WindowName)

    $def = $script:WpfWindows[$WindowName]
    if (-not $def) {
        [System.Windows.MessageBox]::Show("No WPF window registered for: $WindowName", "Strawberry Windows")
        return
    }

    # Reuse existing window if already open
    if ($script:OpenWindows.ContainsKey($WindowName)) {
        $existing = $script:OpenWindows[$WindowName]
        if ($existing) {
            $existing.Activate()
            $existing.WindowState = 'Normal'
            $existing.Topmost = $true
            $existing.Topmost = $false
        }
        return
    }

    # Load Model
    if ($def.Model) {
        Load-WpfModel -ModelName $def.Model | Out-Null
    }

    # Load Controller
    if ($def.Controller) {
        Load-WpfController -ControllerName $def.Controller | Out-Null
    }

    # Load View (XAML)
    $viewPath = Join-Path $script:WpfRoot "Views\$($def.View)"
    $window = Load-XamlWindow -Path $viewPath
    if (-not $window) {
        Write-Host ("Failed to load window: {0}" -f $WindowName) -ForegroundColor Red
        return
    }

    # Track window for lifecycle management
    $script:OpenWindows[$WindowName] = $window

    # Clean up tracking when window closes
    $window.Add_Closed({
        $script:OpenWindows.Remove($WindowName)
    })

    $window.ShowDialog() | Out-Null
}

function Close-WpfWindow {
    param([string]$WindowName)

    if ($script:OpenWindows.ContainsKey($WindowName)) {
        $win = $script:OpenWindows[$WindowName]
        if ($win) {
            $win.Close()
        }
    }
}

# ==========================================
# THEME SWITCHING (Light <-> Dark at runtime)
# ==========================================

function Set-WpfTheme {
    param([ValidateSet("Light", "Dark")][string]$Theme)

    if ($Theme -eq $script:ThemeName) { return }

    $newResources = Build-WpfResources -Theme $Theme
    if (-not $newResources) { return }

    $script:MasterResources = $newResources
    $script:ThemeName = $Theme

    # Re-apply resources to all open windows
    foreach ($key in $script:OpenWindows.Keys) {
        $win = $script:OpenWindows[$key]
        if ($win -and $win -is [System.Windows.FrameworkElement]) {
            $win.Resources.MergedDictionaries.Clear()
            $win.Resources.MergedDictionaries.Add($script:MasterResources)
        }
    }

    Write-Host ("Theme switched to: {0}" -f $Theme) -ForegroundColor Green
}

# ==========================================
# APPLICATION EXIT
# ==========================================

function Exit-WpfApplication {
    [System.Windows.Application]::Current.Shutdown()
}

# ==========================================
# LAUNCH MAIN MENU (WPF)
# ==========================================

# Dot-source ALL models and controllers at script scope so they are
# available when Show-WpfWindow is called from nav button click handlers.

$wpfModels = @(
    "MainMenuModel", "ProfileInstallerModel", "AppsInstallerModel",
    "ThemeManagerModel", "WallpaperManagerModel", "LogViewerModel", "AboutModel"
)
$wpfControllers = @(
    "MainMenuController", "ProfileInstallerController", "AppsInstallerController",
    "ThemeManagerController", "WallpaperManagerController", "LogViewerController", "AboutController"
)

foreach ($m in $wpfModels) {
    $p = Join-Path $script:WpfRoot "Models\$m.ps1"
    if (Test-Path -LiteralPath $p -PathType Leaf) { . $p }
}
foreach ($c in $wpfControllers) {
    $p = Join-Path $script:WpfRoot "Controllers\$c.ps1"
    if (Test-Path -LiteralPath $p -PathType Leaf) { . $p }
}

# Load Main Window view
$mainWindowPath = Join-Path $script:WpfRoot "Views\MainWindow.xaml"
$mainWindow = Load-XamlWindow -Path $mainWindowPath

if (-not $mainWindow) {
    Write-Host "Failed to load MainWindow.xaml" -ForegroundColor Red
    exit 1
}

# Initialize controller (wires system info + navigation)
Initialize-WpfMainMenuController -Window $mainWindow

# Track window for lifecycle management
$script:OpenWindows["Main Menu"] = $mainWindow
$mainWindow.Add_Closed({
    $script:OpenWindows.Remove("Main Menu")
})

# Show the window
$mainWindow.ShowDialog() | Out-Null
