<#
.SYNOPSIS
    Strawberry Windows - Feature Settings Model.
    Stores enabled/disabled application features.
    # IsFeatureEnabled()
    # SetFeatureEnabled()
#>

class FeatureSettings {
    [hashtable]$Features = @{}

    FeatureSettings() {
        $this.Features["Updates"] = $true
        $this.Features["Profiles"] = $true
        $this.Features["Apps"] = $true
        $this.Features["Wallpapers"] = $true
        $this.Features["Logs"] = $true
        $this.Features["Appearance"] = $true
    }

    [bool]IsFeatureEnabled([string]$Feature) {
        return $this.Features.ContainsKey($Feature) -and $this.Features[$Feature]
    }

    [void]SetFeatureEnabled([string]$Feature, [bool]$Enabled) {
        $this.Features[$Feature] = $Enabled
    }
}
