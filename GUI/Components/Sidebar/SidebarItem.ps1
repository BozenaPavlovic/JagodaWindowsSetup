<#
.SYNOPSIS
    Strawberry Windows - Sidebar Item.
    Reusable navigation item.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Reusable navigation item

function New-SidebarItem {
    param([string]$Label, [string]$Icon, [string]$TargetView)

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Label
    $button.Width = 180
    $button.Height = 40
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 48)
    $button.ForeColor = [System.Drawing.Color]::White

    return $button
}
