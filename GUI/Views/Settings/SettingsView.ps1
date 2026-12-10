
<#
.SYNOPSIS
    Strawberry Windows - Settings View.
    Main controller for the Settings section.
    Switches between settings panels via the secondary toolbar.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

function Show-SettingsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar
    $secToolbar = Get-SecondaryToolbar
    if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }

    # Update toolbar items for Settings section
    $secToolbar.SetItems(
        @(
            @{ Name = "General";    Text = "General" }
            @{ Name = "Credits";    Text = "Credits" }
            @{ Name = "About";      Text = "About" }
            @{ Name = "TermsOfUse"; Text = "Terms of use" }
        ),
        {
            param($name)
            & $script:SET_LoadPanel $name
        }
    )
    $secToolbar.Visible = $true

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $root.BringToFront()

    $script:SET_Root = $root

    # Panel loader (dynamic, mirrors AppsView panel switching)
    $loadPanel = {
        param($name)

        $root.Controls.Clear()

        $panelMap = @{
            "General"    = @{ File = "General\GeneralSettingsView.ps1"; Function = "Show-GeneralSettingsView" }
            "Credits"    = @{ File = "CreditsView.ps1";               Function = "Show-CreditsView" }
            "About"      = @{ File = "AboutView.ps1";                 Function = "Show-AboutView" }
            "TermsOfUse" = @{ File = "TermsOfUseView.ps1";            Function = "Show-TermsOfUseView" }
        }

        if (-not $panelMap.ContainsKey($name)) {
            Write-Warning "Settings panel not configured: $name"
            return
        }

        $panel = $panelMap[$name]
        $panelPath = Join-Path $PSScriptRoot $panel.File

        if (-not (Test-Path -LiteralPath $panelPath -PathType Leaf)) {
            Write-Warning "Settings panel not found: $panelPath"
            return
        }

        . $panelPath

        $command = Get-Command $panel.Function -ErrorAction SilentlyContinue
        if ($null -eq $command) {
            Write-Warning "Settings panel function not found: $($panel.Function)"
            return
        }

        & $command -ContentPanel $root
    }.GetNewClosure()

    $script:SET_LoadPanel = $loadPanel

    $root.Tag = @{ Switch = $loadPanel }

    # Open General panel by default
    & $loadPanel "General"

    # Set active toolbar item (supported by SecondaryToolbar)
    if ($secToolbar.PSObject.Methods.Name -contains "SetActiveItem") {
        $secToolbar.SetActiveItem("General")
    }
}
