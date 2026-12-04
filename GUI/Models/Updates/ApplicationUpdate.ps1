<#
.SYNOPSIS
    Strawberry Windows - Application Update Model.
    GUI representation of an application with an available update.
    # Application name and icon
    # Installed version and available version
    # Update availability and update method
    # Automatic update support and manual update requirement
#>

class ApplicationUpdate {
    [string]$ApplicationName
    [string]$Icon
    [string]$InstalledVersion
    [string]$AvailableVersion
    [bool]$UpdateAvailable
    [string]$UpdateMethod
    [bool]$AutomaticUpdateSupported
    [bool]$ManualUpdateRequired

    ApplicationUpdate([string]$ApplicationName, [string]$InstalledVersion, [string]$AvailableVersion) {
        $this.ApplicationName           = $ApplicationName
        $this.InstalledVersion          = $InstalledVersion
        $this.AvailableVersion          = $AvailableVersion
        $this.UpdateAvailable           = $true
        $this.AutomaticUpdateSupported  = $true
        $this.ManualUpdateRequired      = $false
    }
}
