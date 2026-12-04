<#
.SYNOPSIS
    Strawberry Windows - Profiles View.
    Displays and manages existing profiles.
#>

# Displays and manages existing profiles

function Show-ProfilesView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Profiles"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
