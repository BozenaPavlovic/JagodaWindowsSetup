<#
.SYNOPSIS
    Strawberry Windows - About View.
    Static text placeholder for future application information.
#>

# Static text placeholder for future application information

function Show-AboutView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "About"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
