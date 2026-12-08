
<#
.SYNOPSIS
    Strawberry Windows - All Applications Panel.
    Displays all available applications with selection checkboxes.
#>

. ([System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\..\Integration\Backend\Apps\AppsIntegration.ps1")))
. ([System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")))

function Show-AllAppsPanel {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel
    )

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Ensure selection is always a hashtable
    if ($null -eq $script:APPS_Selected -or
        $script:APPS_Selected -isnot [hashtable]) {
        $script:APPS_Selected = @{}
    }

    # Scrollable container for the app list
    $listPanel = New-Object System.Windows.Forms.Panel
    $listPanel.Name = "AllAppsList"
    $listPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $listPanel.BackColor = $colors.Background
    $listPanel.AutoScroll = $true

    $apps = @(Get-GuiApps)

    if ($apps.Count -eq 0) {
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = "No applications found."
        $lbl.Location = New-Object System.Drawing.Point(20, 15)
        $lbl.AutoSize = $true
        $lbl.ForeColor = $colors.TextSecondary
        $listPanel.Controls.Add($lbl)
        $ContentPanel.Controls.Add($listPanel)
        return
    }

    $groupedApps = $apps | Group-Object -Property {
        if ($_.Category) { $_.Category } else { "Other" }
    } | Sort-Object Name

    $y = 15

    foreach ($group in $groupedApps) {
        $header = New-Object System.Windows.Forms.Label
        $header.Text = $group.Name
        $header.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
        $header.Location = New-Object System.Drawing.Point(20, $y)
        $header.Size = New-Object System.Drawing.Size(400, 22)
        $header.ForeColor = $colors.Text
        $listPanel.Controls.Add($header)
        $y += 26

        foreach ($app in ($group.Group | Sort-Object Name)) {
            $cb = New-Object System.Windows.Forms.CheckBox
            $cb.Text = if ($app.DisplayName) { $app.DisplayName } else { $app.Name }
            $cb.AutoSize = $true
            $cb.Location = New-Object System.Drawing.Point(28, $y)
            $cb.Tag = $app
            $cb.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $cb.AutoEllipsis = $true
            $cb.ForeColor = $colors.Text

            # Restore shared selection state
            $cb.Checked = $script:APPS_Selected.ContainsKey($app.Name) -and
                          $script:APPS_Selected[$app.Name]

            # Update shared selection state
            $cb.add_CheckedChanged({
                $currentApp = $this.Tag
                $script:APPS_Selected[$currentApp.Name] = $this.Checked
            })

            $listPanel.Controls.Add($cb)
            $y += 28
        }

        $y += 10
    }

    $ContentPanel.Controls.Add($listPanel)
}
