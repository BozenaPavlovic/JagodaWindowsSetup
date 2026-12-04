<#
.SYNOPSIS
    Strawberry Windows - Feature Manager.
    Central source of truth for feature availability.
    # IsEnabled()
    # SetEnabled()
    # GetAllFeatures()
    # NotifyFeatureStateChanged()
#>

# Central source of truth for feature availability

$script:Features = @{}

function IsEnabled {
    param([string]$Feature)

    return $script:Features.ContainsKey($Feature) -and $script:Features[$Feature]
}

function SetEnabled {
    param([string]$Feature, [bool]$Enabled)

    $script:Features[$Feature] = $Enabled
    Write-Host "Feature '$Feature' set to $Enabled" -ForegroundColor Cyan
}

function GetAllFeatures {
    param()

    return $script:Features
}

function NotifyFeatureStateChanged {
    param([string]$Feature)

    Write-Host "Feature state changed: $Feature" -ForegroundColor Cyan
}
