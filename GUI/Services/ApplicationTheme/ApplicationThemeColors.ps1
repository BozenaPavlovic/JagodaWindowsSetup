<#
.SYNOPSIS
    Strawberry Windows - Application Theme Colors.
    Theme-aware colour palette derived from ApplicationTheme (Light/Dark) and the
    selected application accent colour. Views and components must use this instead
    of hardcoded colours. Supports Light and Dark appearance; accent changes are
    reflected the next time colours are resolved.
#>

Add-Type -AssemblyName System.Drawing

function Get-ApplicationThemeName {
    param()

    if (Get-Command GetCurrentApplicationTheme -ErrorAction SilentlyContinue) {
        $name = GetCurrentApplicationTheme
        if ($name) { return $name }
    }
    return "Light"
}

function Get-ApplicationThemeAccentColorValue {
    param()

    # The accent color manager exposes a setter and a script-level variable.
    if ($script:ApplicationThemeAccentColor) {
        return $script:ApplicationThemeAccentColor
    }
    return "#FF69B4"
}

function Get-ColorShade {
    param([System.Drawing.Color]$Color, [double]$Factor)

    $r = [math]::Max(0, [math]::Min(255, [math]::Round($Color.R * $Factor)))
    $g = [math]::Max(0, [math]::Min(255, [math]::Round($Color.G * $Factor)))
    $b = [math]::Max(0, [math]::Min(255, [math]::Round($Color.B * $Factor)))
    return [System.Drawing.Color]::FromArgb($Color.A, [byte]$r, [byte]$g, [byte]$b)
}

function Get-ColorLuminance {
    param([System.Drawing.Color]$Color)

    return (0.299 * $Color.R + 0.587 * $Color.G + 0.114 * $Color.B)
}

function Parse-HexColor {
    param([string]$Hex)

    $hex = $Hex.Trim().TrimStart("#")
    if ($hex.Length -eq 3) {
        $hex = "$($hex[0])$($hex[0])$($hex[1])$($hex[1])$($hex[2])$($hex[2])"
    }
    try {
        $value = [int]::Parse($hex, [System.Globalization.NumberStyles]::HexNumber)
        return [System.Drawing.Color]::FromArgb($value -band 0xFFFFFF)
    }
    catch {
        return [System.Drawing.Color]::FromArgb(255, 105, 180)
    }
}

# Returns a hashtable of System.Drawing.Color values for the active theme.
function Get-ApplicationThemeColors {
    param()

    $themeName = Get-ApplicationThemeName
    $isDark = [string]::Equals($themeName, "Dark", [System.StringComparison]::OrdinalIgnoreCase)

    $accent = Parse-HexColor (Get-ApplicationThemeAccentColorValue)

    if ($isDark) {
        $colors = @{
            Background     = [System.Drawing.Color]::FromArgb(31, 31, 35)
            Surface        = [System.Drawing.Color]::FromArgb(42, 42, 47)
            SurfaceHover   = [System.Drawing.Color]::FromArgb(50, 50, 55)
            SurfaceRaised  = [System.Drawing.Color]::FromArgb(48, 48, 53)
            Text           = [System.Drawing.Color]::FromArgb(242, 242, 242)
            TextSecondary  = [System.Drawing.Color]::FromArgb(190, 190, 196)
            TextMuted      = [System.Drawing.Color]::FromArgb(128, 128, 134)
            Border         = [System.Drawing.Color]::FromArgb(60, 60, 65)
            BorderFocus    = $accent
            Accent         = $accent
            AccentHover    = (Get-ColorShade $accent 0.78)
            AccentPressed  = (Get-ColorShade $accent 0.62)
            TextOnAccent   = [System.Drawing.Color]::White
            DisabledBg     = [System.Drawing.Color]::FromArgb(38, 38, 42)
            DisabledText   = [System.Drawing.Color]::FromArgb(110, 110, 114)
            Success        = [System.Drawing.Color]::FromArgb(74, 200, 130)
            Warning        = [System.Drawing.Color]::FromArgb(255, 190, 90)
            Error          = [System.Drawing.Color]::FromArgb(240, 85, 85)
        }
    } else {
        $colors = @{
            Background     = [System.Drawing.Color]::FromArgb(250, 250, 250)
            Surface        = [System.Drawing.Color]::FromArgb(255, 255, 255)
            SurfaceHover   = [System.Drawing.Color]::FromArgb(245, 245, 247)
            SurfaceRaised  = [System.Drawing.Color]::FromArgb(250, 250, 250)
            Text           = [System.Drawing.Color]::FromArgb(32, 32, 36)
            TextSecondary  = [System.Drawing.Color]::FromArgb(95, 95, 102)
            TextMuted      = [System.Drawing.Color]::FromArgb(138, 138, 142)
            Border         = [System.Drawing.Color]::FromArgb(218, 218, 222)
            BorderFocus    = $accent
            Accent         = $accent
            AccentHover    = (Get-ColorShade $accent 0.82)
            AccentPressed  = (Get-ColorShade $accent 0.68)
            TextOnAccent   = [System.Drawing.Color]::White
            DisabledBg     = [System.Drawing.Color]::FromArgb(244, 244, 246)
            DisabledText   = [System.Drawing.Color]::FromArgb(170, 170, 170)
            Success        = [System.Drawing.Color]::FromArgb(46, 170, 95)
            Warning        = [System.Drawing.Color]::FromArgb(215, 150, 35)
            Error          = [System.Drawing.Color]::FromArgb(215, 60, 60)
        }
    }

    if ((Get-ColorLuminance $accent) -lt 150) {
        $colors.TextOnAccent = [System.Drawing.Color]::White
    } else {
        $colors.TextOnAccent = [System.Drawing.Color]::FromArgb(32, 32, 36)
    }

    $colors.IsDark = $isDark
    return $colors
}
