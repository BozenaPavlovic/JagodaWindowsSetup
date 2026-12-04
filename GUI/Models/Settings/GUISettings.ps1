<#
.SYNOPSIS
    Strawberry Windows - GUI Settings Model.
    Stores user preferences.
    # Language, base theme, accent colour
#>

class GUISettings {
    [string]$Language = "en"
    [string]$BaseTheme = "Light"
    [string]$AccentColor = "#FF69B4"
    [bool]$EnableAnimations = $true
    [bool]$EnableNotifications = $true

    GUISettings() {}
}
