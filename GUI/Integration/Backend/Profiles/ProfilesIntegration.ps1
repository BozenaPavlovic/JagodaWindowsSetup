<#
.SYNOPSIS
    Strawberry Windows - Profiles Integration.
    Existing profile functionality: loading, creating, editing, deleting and installing.
#>

# ==========================================
# PROFILES INTEGRATION
# ==========================================

function Get-GuiProfiles {
    param()

    # Returns existing custom profiles persisted by the backend.
    $path = Join-Path $Global:DataFolder "Profiles\CustomProfiles.json"
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        return Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    }

    return @()
}

function Save-GuiProfile {
    param($Profile)

    $path = Join-Path $Global:DataFolder "Profiles\CustomProfiles.json"
    $profiles = @(Get-GuiProfiles)
    $profiles += $Profile
    $profiles | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
}

function Remove-GuiProfile {
    param([string]$ProfileName)

    $path = Join-Path $Global:DataFolder "Profiles\CustomProfiles.json"
    $profiles = @(Get-GuiProfiles | Where-Object { $_.Name -ne $ProfileName })
    $profiles | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
}
