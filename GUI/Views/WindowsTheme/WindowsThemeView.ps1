<#
.SYNOPSIS
    Strawberry Windows - Windows Theme View.
    Controls Windows system personalization.
    Uses WindowsThemeManager and WindowsThemeIntegration.
#>

# Controls Windows system personalization

function Show-WindowsThemeView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Windows Theme"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
