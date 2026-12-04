<#
.SYNOPSIS
    Strawberry Windows - Sidebar Control.
    Sidebar layout and navigation items.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Sidebar layout and navigation items

function New-SidebarControl {
    param()

    $sidebar = New-Object System.Windows.Forms.Panel
    $sidebar.Dock = [System.Windows.Forms.DockStyle]::Left
    $sidebar.Width = 200
    $sidebar.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 48)

    return $sidebar
}
