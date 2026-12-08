
<#
.SYNOPSIS
    Strawberry Windows - All Applications Panel.
    Displays all available applications with selection checkboxes.
#>

function Show-AllAppsPanel {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()

    # Retrieve applications from the existing GUI backend
    $apps = @(Get-GuiApps)

    $y = 15

    foreach ($app in $apps) {

        $checkbox = New-Object System.Windows.Forms.CheckBox
        $checkbox.Text = $app.Name
        $checkbox.AutoSize = $true
        $checkbox.Location = New-Object System.Drawing.Point(20, $y)
        $checkbox.Tag = $app

        # Restore shared selection state
        $checkbox.Checked = $script:APPS_Selected.ContainsKey($app.Name) -and
                            $script:APPS_Selected[$app.Name]

        # Update shared selection state
        $checkbox.add_CheckedChanged({
            $currentApp = $this.Tag
            $script:APPS_Selected[$currentApp.Name] = $this.Checked
        })

        $ContentPanel.Controls.Add($checkbox)

        $y += 30
    }
}
