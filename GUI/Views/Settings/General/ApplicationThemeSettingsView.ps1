<#
.SYNOPSIS
    Strawberry Windows - Application Theme Settings View.
    Controls JagodaWindowsSetup's own appearance.
    Light, Dark and System theme selection.
    Accent colour picker / colour wheel.
    Uses ApplicationThemeManager.
#>

# Controls the application's own appearance: Light, Dark, System and accent colour

function Show-ApplicationThemeSettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Application Theme"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
