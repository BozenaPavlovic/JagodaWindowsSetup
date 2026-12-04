<#
.SYNOPSIS
    Strawberry Windows - Backend Loader.
    Loads existing backend scripts and dependencies.
#>

# ==========================================
# LOAD EXISTING BACKEND
# ==========================================

$script:ProjectRoot = $PSScriptRoot
while ($script:ProjectRoot) {
    if (Test-Path -LiteralPath (Join-Path $script:ProjectRoot "main.ps1") -PathType Leaf) {
        break
    }
    $parent = [System.IO.Path]::GetDirectoryName($script:ProjectRoot)
    if ($parent -eq $script:ProjectRoot) { $script:ProjectRoot = $null; break }
    $script:ProjectRoot = $parent
}

function Load-Backend {
    param()

    $backendPaths = @(
        "Core\Model.ps1",
        "Core\Controller.ps1",
        "Core\Logging.ps1",
        "Core\Paths.ps1",
        "Core\InstallerHelpers.ps1",
        "Core\UiHelpers.ps1",
        "Core\ThemeCatalog\ThemeManager.ps1",
        "Core\Wallpapers\Wallpaper.ps1",
        "Core\OBZ\OBZConfiguration.ps1",
        "Core\OBZ\OBZApplicationDatabase.ps1",
        "Core\OBZ\OBZApplicationProvider.ps1",
        "Core\OBZ\OBZInstaller.ps1",
        "Core\Uninstallers\Uninstaller.ps1",
        "DATABASE\ProgramDatabase.ps1"
    )

    $loaded = @()
    foreach ($relPath in $backendPaths) {
        $full = Join-Path $script:ProjectRoot $relPath
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            try {
                . $full
                $loaded += $relPath
                Write-Host "[OK] Loaded backend: $relPath" -ForegroundColor Green
            }
            catch {
                Write-Host "[WARN] Failed to load $relPath : $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
        else {
            Write-Host "[MISSING] $relPath" -ForegroundColor Yellow
        }
    }

    return $loaded
}
