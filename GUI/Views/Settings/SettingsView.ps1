<#
.SYNOPSIS
    Strawberry Windows - Settings View.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")

function Show-SettingsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "General";    Text = "General" },
        @{ Name = "Credits";    Text = "Credits" },
        @{ Name = "About";      Text = "About" },
        @{ Name = "TermsOfUse"; Text = "Terms of use" }
    ) -OnItemClick {
        param($name)
        $root = $script:SET_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $script:SET_Root = $root

    $switch = {
        param($name)
        $root.Controls.Clear()
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = $name
        $lbl.AutoSize = $true
        $lbl.Location = New-Object System.Drawing.Point(20, 60)
        $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
        $root.Controls.Add($lbl)
        $toolbar.SetActiveItem($name)
    }
    $root.Tag = @{ Switch = $switch }
    & $switch "General"
}
