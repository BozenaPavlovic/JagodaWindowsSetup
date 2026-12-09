
<#
.SYNOPSIS
    Strawberry Windows - About View.
    Displays application information.
#>

function Show-AboutView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()

    $aboutText = @"
Strawberry Windows Setup

A modular Windows configuration and application management tool developed using PowerShell.

The application simplifies the setup and configuration of Windows computers through centralized application installation, predefined system profiles, Windows customization and management tools.

KEY FEATURES

• Automated application installation and removal.
• Predefined configuration profiles for different workstation environments.
• Windows theme and wallpaper customization.
• Application management and update tracking.
• Integration with local software repositories.
• Activity logging and installation history.

TECHNOLOGY

• PowerShell 5.1+
• Windows Forms
• WinGet
• Windows Registry

PROJECT INFORMATION

Application: Strawberry Windows Setup
Developer: Božena Pavlović
Platform: Windows 10 / Windows 11

© 2026 Strawberry Windows Setup. All rights reserved.
"@

    $label = New-Object System.Windows.Forms.Label
    $label.Text = $aboutText
    $label.AutoSize = $false
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Size = New-Object System.Drawing.Size(
        ($ContentPanel.ClientSize.Width - 40),
        ($ContentPanel.ClientSize.Height - 40)
    )
    $label.Font = New-Object System.Drawing.Font(
        "Segoe UI", 10, [System.Drawing.FontStyle]::Regular
    )
    $label.ForeColor = $ContentPanel.ForeColor
    $label.BackColor = $ContentPanel.BackColor

    $ContentPanel.Controls.Add($label)
}
