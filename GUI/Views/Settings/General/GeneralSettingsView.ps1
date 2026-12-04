<#
.SYNOPSIS
    Strawberry Windows - General Settings View.
    General application preferences.
#>

# General application preferences

function Show-GeneralSettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "General Settings"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
