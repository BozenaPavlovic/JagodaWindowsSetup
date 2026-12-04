<#
.SYNOPSIS
    Strawberry Windows - Feature Settings View.
    Feature availability checkboxes.
    Enable/disable individual GUI features.
#>

# Feature availability checkboxes

function Show-FeatureSettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Feature Settings"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
