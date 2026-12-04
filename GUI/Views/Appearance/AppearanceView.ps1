<#
.SYNOPSIS
    Strawberry Windows - Appearance View.
    Placeholder for appearance/theme section.
#>

function Show-AppearanceView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Appearance"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}