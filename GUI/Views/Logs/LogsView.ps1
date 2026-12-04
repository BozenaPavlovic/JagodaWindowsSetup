<#
.SYNOPSIS
    Strawberry Windows - Logs View.
#>

# Log management view

function Show-LogsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Logs"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
