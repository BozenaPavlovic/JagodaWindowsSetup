<#
.SYNOPSIS
    Strawberry Windows - Language Settings View.
    Language selection.
#>

# Language selection

function Show-LanguageSettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Language Settings"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
