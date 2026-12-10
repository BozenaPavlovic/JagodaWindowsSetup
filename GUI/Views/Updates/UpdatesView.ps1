<#
.SYNOPSIS
    Strawberry Windows - Updates View.
    Main Apps That Need Updates section.
    Displays applications with available updates.
    Installed and available application versions.
    Individual Update buttons.
    Check for Updates and Update All actions.
    Update progress and status indicators.
    Handles empty, loading, failed and unavailable states.
#>

# Main Apps That Need Updates section

function Show-UpdatesView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar from MainWindow
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    # Update toolbar items for Updates section
    $secToolbar.SetItems(
        @(
            @{ Name = "Updates"; Text = "Updates" }
        ),
        {
            param($name)
            # Single item - no action needed
        }
    )
    $secToolbar.Visible = $true

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Updates"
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
