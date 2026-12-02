<#
.SYNOPSIS
    Wallpaper Manager Model (WPF).

.DESCRIPTION
    Wraps shared wallpaper backend from Core\Wallpapers\Wallpaper.ps1 and
    Core\Paths.ps1.
    No backend logic is duplicated here.
#>

function Initialize-WallpaperBackend-Wpf {
    $pathsModule = Join-Path $script:ProjectRoot "Core\Paths.ps1"
    if (Test-Path -LiteralPath $pathsModule -PathType Leaf) {
        . $pathsModule
    }

    $wallpaperModule = Join-Path $script:ProjectRoot "Core\Wallpapers\Wallpaper.ps1"
    if (Test-Path -LiteralPath $wallpaperModule -PathType Leaf) {
        . $wallpaperModule
        return $true
    }
    return $false
}

function Get-WallpaperFiles-Wpf {
    $photosFolder = $Global:PhotosFolder
    if (-not $photosFolder) { return @() }

    $files = @(Get-ChildItem -LiteralPath $photosFolder -Filter *.jpg -ErrorAction SilentlyContinue)
    return $files | Sort-Object Name
}

function Apply-Wallpaper-Wpf {
    param([int]$WallpaperNumber)

    if (Get-Command WALLPAPERS -ErrorAction SilentlyContinue) {
        WALLPAPERS $WallpaperNumber
        return
    }

    # Fallback: apply directly via SystemParametersInfo
    $files = Get-WallpaperFiles-Wpf
    if ($WallpaperNumber -lt 1 -or $WallpaperNumber -gt $files.Count) {
        throw "Wallpaper number $WallpaperNumber is out of range (1-$($files.Count))."
    }

    $wallpaperPath = $files[$WallpaperNumber - 1].FullName

    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name WallpaperStyle -Value "10"
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name TileWallpaper -Value "0"

    Add-Type @"
using System.Runtime.InteropServices;
public class WallpaperAPI {
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    public static extern bool SystemParametersInfo(int action, int param, string path, int flags);
}
"@

    if (![WallpaperAPI]::SystemParametersInfo(20, 0, $wallpaperPath, 3)) {
        throw "Could not apply wallpaper."
    }
}
