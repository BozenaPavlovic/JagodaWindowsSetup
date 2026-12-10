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
    # -Include with -LiteralPath is unreliable in PowerShell 5.1 without -Recurse,
    # so we enumerate all files and filter by extension client-side.
    $photosFolder = Join-Path $Global:DataFolder "Photos"
    if (Test-Path -LiteralPath $photosFolder -PathType Container) {
        return Get-ChildItem -LiteralPath $photosFolder -File | Where-Object {
            $ext = $_.Extension
            [string]::Equals($ext, ".jpg", [System.StringComparison]::OrdinalIgnoreCase) -or
            [string]::Equals($ext, ".jpeg", [System.StringComparison]::OrdinalIgnoreCase) -or
            [string]::Equals($ext, ".png", [System.StringComparison]::OrdinalIgnoreCase)
        }
    }

    return @()
}

function Set-GuiWallpaper {
    param([string]$ImagePath)

    # Applies the given wallpaper image path.
    # Returns $true on success, $false on failure. Never throws.
    try {
        if ([string]::IsNullOrWhiteSpace($ImagePath)) {
            Write-Host "Set-GuiWallpaper: ImagePath is required" -ForegroundColor Yellow
            return $false
        }

        if (!(Test-Path -LiteralPath $ImagePath -PathType Leaf)) {
            Write-Host ("Set-GuiWallpaper: image not found: " + $ImagePath) -ForegroundColor Yellow
            return $false
        }

        if (Get-Command Set-Wallpaper -ErrorAction SilentlyContinue) {
            $result = Set-Wallpaper -ImagePath $ImagePath
            return [bool]$result
        }

        $ErrorActionPreference = "Stop"
        Set-ItemProperty "HKCU:\Control Panel\Desktop" WallpaperStyle "10" -ErrorAction Stop | Out-Null
        Set-ItemProperty "HKCU:\Control Panel\Desktop" TileWallpaper "0" -ErrorAction Stop | Out-Null

        if (!("WallpaperAPI" -as [type])) {
            Add-Type @"
using System.Runtime.InteropServices;
public class WallpaperAPI {
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    public static extern bool SystemParametersInfo(int action, int param, string path, int flags);
}
"@
        }

        if ([WallpaperAPI]::SystemParametersInfo(20, 0, $ImagePath, 3)) {
            Write-Host ("Wallpaper applied: " + $ImagePath) -ForegroundColor Green
            return $true
        }

        Write-Host "Set-GuiWallpaper: SystemParametersInfo returned false" -ForegroundColor Yellow
        return $false
    }
    catch {
        Write-Host ("Set-GuiWallpaper error: " + $_.Exception.Message) -ForegroundColor Yellow
        return $false
    }
}
