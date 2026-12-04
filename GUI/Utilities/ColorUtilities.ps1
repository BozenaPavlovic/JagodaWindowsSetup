<#
.SYNOPSIS
    Strawberry Windows - Color Utilities.
    Colour conversion, contrast and palette calculations.
#>

# Colour conversion, contrast and palette calculations

function Convert-HexToColor {
    param([string]$Hex)

    $hex = $Hex.TrimStart('#')
    return [System.Drawing.Color]::FromArgb(
        [int]("0x" + $hex.Substring(0, 2)),
        [int]("0x" + $hex.Substring(2, 2)),
        [int]("0x" + $hex.Substring(4, 2))
    )
}

function Get-ContrastColor {
    param([string]$Hex)

    $color = Convert-HexToColor -Hex $Hex
    $luminance = (0.299 * $color.R + 0.587 * $color.G + 0.114 * $color.B) / 255
    if ($luminance -gt 0.5) {
        return "#000000"
    }
    return "#FFFFFF"
}
