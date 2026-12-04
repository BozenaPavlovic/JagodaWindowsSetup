<#
.SYNOPSIS
    Strawberry Windows - Windows Theme Definition Model.
    Represents a Windows SYSTEM theme that changes Windows itself (system personalization, colours, DWM).
    Code used: GUI\Models\WindowsTheme\WindowsThemeDefinition.ps1, GUI\Integration\Backend\WindowsTheme\WindowsThemeIntegration.ps1
#>

class WindowsThemeDefinition {
    [string]$ThemeId
    [string]$DisplayName
    [string]$AccentColorHex
    [bool]$IsDarkMode

    WindowsThemeDefinition([string]$ThemeId, [string]$DisplayName, [string]$AccentColorHex, [bool]$IsDarkMode) {
        $this.ThemeId          = $ThemeId
        $this.DisplayName      = $DisplayName
        $this.AccentColorHex   = $AccentColorHex
        $this.IsDarkMode       = $IsDarkMode
    }
}
