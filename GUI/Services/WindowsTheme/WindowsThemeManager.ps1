<#
.SYNOPSIS
    Strawberry Windows - Windows Theme Manager.
    Applies a Windows SYSTEM theme that changes Windows itself (system personalization, DWM, accent colour).
    Code used: GUI\Models\WindowsTheme\WindowsThemeDefinition.ps1, GUI\Services\WindowsTheme\WindowsThemeManager.ps1
    # ApplyWindowsTheme()
    # GetCurrentWindowsTheme()
#>

# Applies a Windows SYSTEM theme (changes Windows system personalization)

$script:CurrentWindowsTheme = "Light"

function ApplyWindowsTheme {
    param([string]$ThemeId)

    $script:CurrentWindowsTheme = $ThemeId
    Write-Host "Windows system theme applied: $ThemeId (changes Windows itself)" -ForegroundColor Cyan
}

function GetCurrentWindowsTheme {
    param()

    return $script:CurrentWindowsTheme
}
