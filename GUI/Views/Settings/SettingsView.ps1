
<#
.SYNOPSIS
    Strawberry Windows - Settings View.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")

function Show-SettingsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "General";    Text = "General" },
        @{ Name = "Credits";    Text = "Credits" },
        @{ Name = "About";      Text = "About" },
        @{ Name = "TermsOfUse"; Text = "Terms of use" }
    ) -OnItemClick {
        param($name)
        $root = $script:SET_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }

    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $root.BringToFront()

    $script:SET_Root = $root

    $switch = {
        param($name)

        $root.Controls.Clear()

        switch ($name) {

            "General" {
                $lbl = "General settings"
            }

            "Credits" {
                $lbl = "Credits"
            }

            "About" {
                $lbl = @"
Strawberry Windows Setup

A modular Windows configuration and application management tool developed using PowerShell.

KEY FEATURES

- Automated application installation and removal.
- Predefined configuration profiles.
- Windows theme and wallpaper customization.
- Application management and update tracking.
- Integration with local software repositories.
- Activity logging and installation history.

TECHNOLOGY

- PowerShell 5.1+
- Windows Forms
- WinGet
- Windows Registry

PROJECT INFORMATION

Application: Strawberry Windows Setup
Developer: Božena Pavlović
Platform: Windows 10 / Windows 11

© 2026 Strawberry Windows Setup. All rights reserved.
"@
            }

            "TermsOfUse" {
                $lbl = "Terms of use"
            }

            default {
                $lbl = $name
            }
        }

        $label = New-Object System.Windows.Forms.Label
        $label.Text = $lbl
        $label.AutoSize = $false
        $label.Location = New-Object System.Drawing.Point(20, 20)
        $label.Size = New-Object System.Drawing.Size(
            ($root.ClientSize.Width - 40),
            ($root.ClientSize.Height - 40)
        )
        $label.Font = New-Object System.Drawing.Font(
            "Segoe UI", 10, [System.Drawing.FontStyle]::Regular
        )
        $label.ForeColor = $colors.Foreground
        $label.BackColor = $root.BackColor

        $root.Controls.Add($label)
        $toolbar.SetActiveItem($name)
    }

    $root.Tag = @{ Switch = $switch }

    & $switch "General"
}
