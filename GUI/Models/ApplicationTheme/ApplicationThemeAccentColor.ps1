<#
.SYNOPSIS
    Strawberry Windows - Application Accent Color Model.
    Stores selected accent colour and its variations for the APPLICATION interface.
    Code used: GUI\Models\ApplicationTheme, GUI\Services\ApplicationTheme\ApplicationThemeAccentColorManager.ps1
#>

class ApplicationAccentColor {
    [string]$BaseColor
    [string[]]$Variations = @()

    ApplicationAccentColor([string]$BaseColor) {
        $this.BaseColor = $BaseColor
    }

    [string[]]GeneratePalette() {
        $this.Variations = @($this.BaseColor)
        return $this.Variations
    }
}
