<#
.SYNOPSIS
    Strawberry Windows - Toolbar Control.
    Shared toolbar across the main application.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Shared toolbar across the main application

function New-ToolbarControl {
    param()

    $toolbar = New-Object System.Windows.Forms.ToolStrip
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top
    $toolbar.Height = 40

    return $toolbar
}
