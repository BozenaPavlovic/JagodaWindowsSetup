<#
.SYNOPSIS
    Strawberry Windows - Settings Repository.
    Reads and writes persisted GUI settings.
#>

# Reads and writes persisted GUI settings

function Get-SettingsRepository {
    param([string]$Path)

    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    }

    return @{}
}

function Save-SettingsRepository {
    param([string]$Path, $Settings)

    $Settings | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Path -Encoding UTF8
}
