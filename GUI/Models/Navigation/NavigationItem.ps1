<#
.SYNOPSIS
    Strawberry Windows - Navigation Item Model.
    Navigation item data: ID, label, icon, target view.
#>

# Navigation item data: ID, label, icon, target view

class NavigationItem {
    [string]$Id
    [string]$Label
    [string]$Icon
    [string]$TargetView

    NavigationItem([string]$Id, [string]$Label, [string]$Icon, [string]$TargetView) {
        $this.Id        = $Id
        $this.Label     = $Label
        $this.Icon      = $Icon
        $this.TargetView = $TargetView
    }
}
