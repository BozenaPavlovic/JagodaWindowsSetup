<#
.SYNOPSIS
    Strawberry Windows - Feature Settings Repository.
    Reads and writes enabled/disabled feature states.
#>

# Reads and writes enabled/disabled feature states

function Get-FeatureSettingsRepository {
    param([string]$Path)

    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    }

    return @{}
}

function Save-FeatureSettingsRepository {
    param([string]$Path, $Features)

    $Features | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Path -Encoding UTF8
}
