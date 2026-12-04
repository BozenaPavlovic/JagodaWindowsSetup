<#
.SYNOPSIS
    Strawberry Windows - Terms of Use View.
#>

# Static text placeholder for future terms of use

function Show-TermsOfUseView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Terms of Use"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
