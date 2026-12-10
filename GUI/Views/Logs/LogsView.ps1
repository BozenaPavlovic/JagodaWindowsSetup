<#
.SYNOPSIS
    Strawberry Windows - Logs View.
#>

# Log management view

function Show-LogsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar from MainWindow
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    # Update toolbar items for Logs section
    $secToolbar.SetItems(
        @(
            @{ Name = "Logs"; Text = "Logs" }
        ),
        {
            param($name)
            # Single item - no action needed
        }
    )
    $secToolbar.Visible = $true

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Logs"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(28, 28)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $root.AutoScroll = $true
    $root.Padding = New-Object System.Windows.Forms.Padding(28, 28, 0, 28)
    $root.Controls.Add($label)
    $ContentPanel.Controls.Add($root) | Out-Null
}
