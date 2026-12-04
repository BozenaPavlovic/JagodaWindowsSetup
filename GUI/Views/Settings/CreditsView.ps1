<#
.SYNOPSIS
    Strawberry Windows - Credits View.
    Static text placeholder for future credits.
#>

# Static text placeholder for future credits

function Show-CreditsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Credits"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
