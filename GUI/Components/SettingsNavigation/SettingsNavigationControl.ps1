<#
.SYNOPSIS
    Strawberry Windows - Settings Navigation Control.
    Secondary toolbar displayed below the regular toolbar.
    Only visible when the Settings section is open.
    Contains General, Credits, About and Terms of Use.
    Highlights the currently selected Settings page.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Secondary toolbar displayed below the regular toolbar

function New-SettingsNavigationControl {
    param()

    $nav = New-Object System.Windows.Forms.ToolStrip
    $nav.Dock = [System.Windows.Forms.DockStyle]::Top
    $nav.Height = 30
    $nav.Visible = $false

    return $nav
}
