<#
.SYNOPSIS
    Strawberry Windows - Logs Settings View.
    Log management.
    Display, select and delete individual log files.
    Confirmation before deletion.
#>

# Log management: display, select and delete individual log files

function Show-LogsSettingsView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Logs Settings"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
