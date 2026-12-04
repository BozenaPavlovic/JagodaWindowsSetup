<#
.SYNOPSIS
    Strawberry Windows - Wallpapers Integration.
    Existing wallpaper loading and selection.
#>

# ==========================================
# WALLPAPERS INTEGRATION
# ==========================================

function Get-GuiWallpapers {
    param()

    # Returns available wallpaper images from DATA/Photos.
    $photosFolder = Join-Path $Global:DataFolder "Photos"
    if (Test-Path -LiteralPath $photosFolder -PathType Container) {
        return Get-ChildItem -LiteralPath $photosFolder -Include *.jpg, *.jpeg, *.png -File
    }

    return @()
}

function Set-GuiWallpaper {
    param([string]$ImagePath)

    # Wraps existing backend wallpaper apply (WALLPAPERS / SystemParametersInfo).
    if (Get-Command Set-Wallpaper -ErrorAction SilentlyContinue) {
        return Set-Wallpaper -ImagePath $ImagePath
    }

    if (Get-Command WALLPAPERS -ErrorAction SilentlyContinue) {
        return & WALLPAPERS 1
    }

    throw "Wallpaper backend function not available"
}
