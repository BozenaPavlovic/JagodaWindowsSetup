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

$guiRoot = Join-Path $script:ProjectRoot "GUI"
. (Join-Path $guiRoot "Core\Application\GUIInitializer.ps1")
. (Join-Path $guiRoot "Core\Dependency\ServiceRegistry.ps1")

# Load backend loader
$backendLoaderPath = Join-Path $guiRoot "Integration\Backend\GUIBackendLoader.ps1"
if (Test-Path -LiteralPath $backendLoaderPath -PathType Leaf) { . $backendLoaderPath }
# Load installer backend at script scope so functions are available to GUI event handlers
$installerEnginePath = Join-Path $script:ProjectRoot "Core\Installers\Programs.ps1"
if (Test-Path -LiteralPath $installerEnginePath -PathType Leaf) { . $installerEnginePath }
# Load shared components
$navRailPath = Join-Path $guiRoot "Components\NavigationRail\NavigationRail.ps1"
$navRailItemPath = Join-Path $guiRoot "Components\NavigationRail\NavRailItem.ps1"
$iconManagerPath = Join-Path $guiRoot "Services\IconManager.ps1"
. $iconManagerPath
. $navRailItemPath
. $navRailPath

# Load application toolbar (full-width bar with the navigation toggle)
$appToolbarPath = Join-Path $guiRoot "Components\ApplicationToolbar\ApplicationToolbar.ps1"
if (Test-Path -LiteralPath $appToolbarPath -PathType Leaf) {
    . $appToolbarPath
}

# Load secondary toolbar (tab bar shown below the main toolbar in Add your Links)
$secToolbarPath = Join-Path $guiRoot "Components\SecondaryToolbar\SecondaryToolbar.ps1"
if (Test-Path -LiteralPath $secToolbarPath -PathType Leaf) {
    . $secToolbarPath
}

# Load controllers
$navControllerPath = Join-Path $guiRoot "Controllers\NavigationController.ps1"
if (Test-Path -LiteralPath $navControllerPath -PathType Leaf) {
    . $navControllerPath
}

# Load main window view (defines form and accessor functions)
$mainWindowPath = Join-Path $guiRoot "Views\MainWindow\MainWindow.ps1"
if (Test-Path -LiteralPath $mainWindowPath -PathType Leaf) {
    . $mainWindowPath
}
else {
    throw "MainWindow view not found: $mainWindowPath"
}

# Load view functions (must be loaded before navigation initialization)
$viewsRoot = Join-Path $guiRoot "Views"
$viewFiles = @(
    "Home\HomeView.ps1",
    "Apps\AppsView.ps1",
    "AddYourLinks\AddYourLinksView.ps1",
    "Profiles\ProfilesView.ps1",
    "Wallpapers\WallpapersView.ps1",
    "Updates\UpdatesView.ps1",
    "Logs\LogsView.ps1",
    "Appearance\AppearanceView.ps1",
    "Settings\SettingsView.ps1"
)
foreach ($viewFile in $viewFiles) {
    $fullPath = Join-Path $viewsRoot $viewFile
    if (Test-Path -LiteralPath $fullPath -PathType Leaf) {
        . $fullPath
    }
}

# ==========================================
# APPLICATION FUNCTIONS
# ==========================================

function Initialize-GUIApplication {
    Write-Host "Initializing Strawberry Windows GUI..." -ForegroundColor Cyan
    if (Get-Command Initialize-GUIBackend -ErrorAction SilentlyContinue) { Initialize-GUIBackend | Out-Null }
    Initialize-Services -GuiRoot $guiRoot
    Load-Resources -GuiRoot $guiRoot
    Load-UserSettings -GuiRoot $guiRoot
}
function Initialize-MainWindow {
    $form = Get-MainForm

    # Set application window icon (native title bar branding).
    # Form.Icon requires a real Icon; a PNG cannot be assigned directly, so the
    # PNG is decoded, resized and converted to an Icon via its HICON handle.
    $appIconPath = Join-Path $script:ProjectRoot "DATA\StrawberrySetupIcon\StrawberrySetupIcon.png"
    if (Test-Path -LiteralPath $appIconPath -PathType Leaf) {
        try {
            $img = [System.Drawing.Image]::FromFile($appIconPath)
            $smallImg = Resize-ImageForIcon -Image $img -Size 256
            $form.Icon = [System.Drawing.Icon]::FromHandle($smallImg.GetHicon())
            $smallImg.Dispose()
            $img.Dispose()
        }
        catch {
            Write-Host "Could not load application icon: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "Application icon not found: $appIconPath" -ForegroundColor Yellow
    }

    # Get panel references
    $navRailPanel = Get-NavRailPanel
    $contentPanel = Get-ContentPanel

    # Initialize IconManager
    $iconBasePath = Join-Path $guiRoot "Resources\Icons"
    Initialize-IconManager -IconBasePath $iconBasePath
    Preload-NavigationIcons -Size 24

    # Initialize Navigation Rail with navigation and settings handlers
    $layoutPanelRef = $script:LayoutPanel
    $navRail = New-NavigationRail -Theme "Light" -OnItemClick {
        param($viewName)
        Write-Host "Navigation Rail clicked: $viewName" -ForegroundColor Yellow
        NavigateTo $viewName
    } -OnSettingsClick {
        param($sender, $e)
        Write-Host "Settings clicked" -ForegroundColor Gray
        NavigateTo "Settings"
    } -OnExpandCollapseClick {
        param($isExpanded)
        Write-Host "Navigation Rail expanded: $isExpanded" -ForegroundColor Gray
    } -OnWidthChange ({
        param($width)
        $layoutPanelRef.ColumnStyles[0].Width = [int]$width
    }).GetNewClosure()
    # Verify New-NavigationRail returned exactly one Control (not an array)
    if ($navRail -isnot [System.Windows.Forms.Control]) {
        $desc = if ($null -eq $navRail) { "<null>" } else { $navRail.GetType().FullName }
        throw "New-NavigationRail must return exactly one System.Windows.Forms.Control but returned: $desc"
    }
    [void]$navRailPanel.Controls.Add($navRail)

    # Initialize navigation controller (connects NavigationRail and content panel)
    Initialize-Navigation -NavigationRail $navRail -ContentPanel $contentPanel

    # Navigate to Home by default
    Navigate-Home

    return $form
}

# Resize image for icon creation
function Resize-ImageForIcon {
    param(
        [System.Drawing.Image]$Image,
        [int]$Size
    )

    $destRect = New-Object System.Drawing.Rectangle(0, 0, $Size, $Size)
    $destImage = New-Object System.Drawing.Bitmap($Size, $Size)

    $destImage.SetResolution($Image.HorizontalResolution, $Image.VerticalResolution)

    $graphics = [System.Drawing.Graphics]::FromImage($destImage)
    $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $wrapMode = New-Object System.Drawing.Imaging.ImageAttributes
    $wrapMode.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
    $graphics.DrawImage($Image, $destRect, 0, 0, $Image.Width, $Image.Height, [System.Drawing.GraphicsUnit]::Pixel, $wrapMode)
    $graphics.Dispose()
    $wrapMode.Dispose()

    return $destImage
}

function Run-GUIApplication {
    param()

    try {
        Initialize-GUIApplication

        $form = Initialize-MainWindow

        # Apply initial theme
        if (Get-Command ApplyApplicationTheme -ErrorAction SilentlyContinue) {
            ApplyApplicationTheme "Light"
        }

        Show-MainWindow
    }
    catch {
        Write-Host "GUI ERROR: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host $_.ScriptStackTrace -ForegroundColor Red
        exit 1
    }
}

# ==========================================
# START APPLICATION
# ==========================================

if ($MyInvocation.PSCommandPath -eq $PSScriptRoot) {
    Run-GUIApplication
}
