<#
.SYNOPSIS
    Strawberry Windows - Windows Theme View.
    Controls Windows system personalization.
    Uses WindowsThemeManager and WindowsThemeIntegration.
#>

# Controls Windows system personalization

function Show-WindowsThemeView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar from MainWindow
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    # Update toolbar items for Windows Theme section
    $secToolbar.SetItems(
        @(
            @{ Name = "WindowsTheme"; Text = "Windows Theme" }
        ),
        {
            param($name)
            # Single item - no action needed
        }
    )
    $secToolbar.Visible = $true

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Windows Theme"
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
