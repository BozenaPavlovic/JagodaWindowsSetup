<#
.SYNOPSIS
    Strawberry Windows - Icon Manager Service.
    Centralized icon loading and caching for the GUI.
    Supports PNG icons (24x24) for WinForms display, keeps SVG as source assets.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Icon cache
$script:IconCache = @{}
$script:IconDirectory = ""

# Initialize icon manager with base directory
function Initialize-IconManager {
    param([string]$IconBasePath)

    $script:IconDirectory = $IconBasePath
    Write-Host "IconManager initialized with base path: $IconBasePath" -ForegroundColor Cyan
}

# Get icon directory for a library
function Get-IconLibraryPath {
    param([string]$LibraryName = "LetsIcons")

    $libsPath = Join-Path $script:IconDirectory "Libraries"
    return Join-Path $libsPath $LibraryName
}

# Load an icon by name (without extension)
function Get-Icon {
    param(
        [string]$IconName,
        [int]$Size = 24,
        [string]$LibraryName = "LetsIcons"
    )

    $cacheKey = "$LibraryName/$IconName/$Size"

    if ($script:IconCache.ContainsKey($cacheKey)) {
        return $script:IconCache[$cacheKey]
    }

    # Try PNG first (preferred for WinForms)
    $pngPath = Join-Path (Get-IconLibraryPath $LibraryName) "$IconName.png"
    if (Test-Path -LiteralPath $pngPath -PathType Leaf) {
        try {
            $original = [System.Drawing.Image]::FromFile($pngPath)
            $resized = Resize-Image -Image $original -Width $Size -Height $Size
            $original.Dispose()
            $script:IconCache[$cacheKey] = $resized
            return $resized
        }
        catch {
            Write-Host "Failed to load icon: $pngPath - $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }

    # Missing or unreadable asset: report it (never substitute letters/initials).
    Write-Host "Icon asset missing or unreadable: $pngPath" -ForegroundColor Yellow
    return $null
}

# Resize image with high quality
function Resize-Image {
    param(
        [System.Drawing.Image]$Image,
        [int]$Width,
        [int]$Height
    )

    $destRect = New-Object System.Drawing.Rectangle(0, 0, $Width, $Height)
    $destImage = New-Object System.Drawing.Bitmap($Width, $Height)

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

# Create a simple placeholder icon (colored square with first letter)
function Create-PlaceholderIcon {
    param(
        [int]$Size = 24,
        [string]$Label = "?"
    )

    $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

    # Background circle
    $diameter = $Size - 4
    $rect = New-Object System.Drawing.Rectangle(2, 2, $diameter, $diameter)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 105, 180)) # Pink accent
    $g.FillEllipse($brush, $rect)
    $brush.Dispose()

    # Text
    $fontSize = [math]::Max(8, $Size * 0.4)
    $font = New-Object System.Drawing.Font("Segoe UI", $fontSize, [System.Drawing.FontStyle]::Bold)
    $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rectF = New-Object System.Drawing.RectangleF(2, 2, $diameter, $diameter)
    $g.DrawString($Label.Substring(0, 1).ToUpper(), $font, $textBrush, $rectF, $sf)
    $font.Dispose()
    $textBrush.Dispose()
    $sf.Dispose()
    $g.Dispose()

    return $bmp
}

# Preload common navigation icons
function Preload-NavigationIcons {
    param([int]$Size = 24)

    $navIcons = @("home", "profiles", "apps", "updates", "appearance", "wallpapers", "logs", "settings", "menu")
    $loaded = 0
    foreach ($icon in $navIcons) {
        if (Get-Icon -IconName $icon -Size $Size) { $loaded++ }
    }
    Write-Host "Preloaded $loaded/$($navIcons.Count) navigation icons" -ForegroundColor Gray
}

# Clear icon cache
function Clear-IconCache {
    foreach ($icon in $script:IconCache.Values) {
        try { $icon.Dispose() } catch { }
    }
    $script:IconCache.Clear()
    Write-Host "Icon cache cleared" -ForegroundColor Gray
}

# Get all cached icon names
function Get-CachedIcons {
    return $script:IconCache.Keys
}