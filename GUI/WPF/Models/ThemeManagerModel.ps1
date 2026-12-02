<#
.SYNOPSIS
    Theme Manager Model (WPF).

.DESCRIPTION
    Wraps shared theme backend from Core\ThemeCatalog\ThemeManager.ps1.
    No backend logic is duplicated here.
#>

function Initialize-ThemeBackend-Wpf {
    $themeModule = Join-Path $script:ProjectRoot "Core\ThemeCatalog\ThemeManager.ps1"
    if (Test-Path -LiteralPath $themeModule -PathType Leaf) {
        . $themeModule
        if (Get-Command Initialize-ThemeBackend -ErrorAction SilentlyContinue) {
            Initialize-ThemeBackend | Out-Null
        }
        return $true
    }
    return $false
}

function Get-AvailableThemes-Wpf {
    if (Get-Command Get-ThemeCatalog -ErrorAction SilentlyContinue) {
        return @(Get-ThemeCatalog)
    }
    return @()
}

function Apply-Theme-Wpf {
    param([string]$ThemeId)
    if (Get-Command Invoke-Theme -ErrorAction SilentlyContinue) {
        Invoke-Theme -ThemeId $ThemeId
    }
    else {
        throw "Invoke-Theme function is not available."
    }
}
