<#
.SYNOPSIS
    Strawberry Windows - Validation Utilities.
    GUI input validation helpers.
#>

# GUI input validation helpers

function Test-NotEmpty {
    param([string]$Value)

    return -not [string]::IsNullOrWhiteSpace($Value)
}

function Test-ValidHexColor {
    param([string]$Value)

    return $Value -match '^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$'
}
