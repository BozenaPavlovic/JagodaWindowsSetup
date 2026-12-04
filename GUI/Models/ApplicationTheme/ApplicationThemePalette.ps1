<#
.SYNOPSIS
    Strawberry Windows - Application Theme Palette Model.
    Stores colours for the active APPLICATION visual theme (Light/Dark, accent colours, control styling).
    This changes JagodaWindowsSetup's own interface ONLY — it does NOT change Windows system personalization.
    Code used: GUI\Models\ApplicationTheme, GUI\Services\ApplicationTheme\ApplicationThemeManager.ps1
#>

class ApplicationThemePalette {
    [string]$Primary
    [string]$Secondary
    [string]$Background
    [string]$Surface
    [string]$Text
    [string]$TextOnPrimary
    [string]$Border

    ApplicationThemePalette([string]$Primary, [string]$Background, [string]$Text) {
        $this.Primary        = $Primary
        $this.Background     = $Background
        $this.Text           = $Text
        $this.Secondary      = $Primary
        $this.Surface        = $Background
        $this.TextOnPrimary  = "#FFFFFF"
        $this.Border         = "#CCCCCC"
    }
}
