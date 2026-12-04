<#
.SYNOPSIS
    Strawberry Windows - Main Window View.
    Main application window and content container.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Main application window and content container

$script:MainForm = New-Object System.Windows.Forms.Form
$script:MainForm.Text = "STRAWBERRY WINDOWS"
$script:MainForm.Size = New-Object System.Drawing.Size(1000, 700)
$script:MainForm.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$script:MainForm.MinimumSize = New-Object System.Drawing.Size(800, 600)

# Content container for active view
$script:ContentPanel = New-Object System.Windows.Forms.Panel
$script:ContentPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$script:MainForm.Controls.Add($script:ContentPanel)

function Show-MainWindow {
    [void]$script:MainForm.ShowDialog()
}
