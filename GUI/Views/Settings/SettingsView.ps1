<#
.SYNOPSIS
    Strawberry Windows - Settings View.
    Main Settings page.
    Secondary toolbar below the regular application toolbar.
    Internal navigation: General, Credits, About, Terms of Use.
#>

# Main Settings page with secondary toolbar navigation

function Show-SettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Settings"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
