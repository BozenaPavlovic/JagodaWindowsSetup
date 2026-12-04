<#
.SYNOPSIS
    Strawberry Windows - Windows Theme Integration.
    Connects to the EXISTING backend theme functionality (Core/ThemeCatalog) to change Windows itself.
    Changes Windows system personalization, accent colour, DWM — NOT the app's own interface.
    Code used: GUI\Integration\Backend\WindowsTheme\WindowsThemeIntegration.ps1 -> Core\ThemeCatalog\ThemeManager.ps1, ThemeEngine.ps1
#>

# ==========================================
# WINDOWS THEME INTEGRATION (system personalization)
# ==========================================

function Get-WindowsThemeCatalog {
    param()

    # Returns existing Windows theme catalog from backend (Get-ThemeCatalog).
    if (Get-Command Get-ThemeCatalog -ErrorAction SilentlyContinue) {
        return Get-ThemeCatalog
    }

    return @()
}

function ApplyWindowsSystemTheme {
    param([string]$ThemeId)

    # Wraps existing backend Windows theme apply (Invoke-Theme via Core/ThemeCatalog).
    if (Get-Command Invoke-Theme -ErrorAction SilentlyContinue) {
        return Invoke-Theme -ThemeId $ThemeId
    }

    throw "Invoke-Theme backend function not available (Core/ThemeCatalog)"
}
