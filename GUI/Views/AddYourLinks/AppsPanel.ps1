<#
.SYNOPSIS
    Strawberry Windows - Discovered Applications Panel.
    Shows applications found in connected software directories.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Cards\ApplicationCard.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Cards\EmptyState.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Buttons\ActionButton.ps1")

function Show-AppsPanel {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel,
        [Parameter(Mandatory = $true)]
        $Colors,
        [Parameter(Mandatory = $true)]
        $FontSection,
        [Parameter(Mandatory = $true)]
        $FontBody,
        [Parameter(Mandatory = $true)]
        $MainForm,
        [Parameter(Mandatory = $true)]
        $GuiRoot
    )

    $ContentPanel.Controls.Clear()

    $appSection = New-Object System.Windows.Forms.Panel
    $appSection.Dock = [System.Windows.Forms.DockStyle]::Fill
    $appSection.BackColor = [System.Drawing.Color]::Transparent
    $appSection.AutoScroll = $true

    $appHeader = New-Object System.Windows.Forms.Panel
    $appHeader.Dock = [System.Windows.Forms.DockStyle]::Top
    $appHeader.Height = 88
    $appHeader.BackColor = [System.Drawing.Color]::Transparent

    $appTitle = New-Object System.Windows.Forms.Label
    $appTitle.Text = "Discovered Applications"
    $appTitle.Font = $FontSection
    $appTitle.ForeColor = $Colors.Text
    $appTitle.BackColor = [System.Drawing.Color]::Transparent
    $appTitle.AutoSize = $true
    $appTitle.Location = New-Object System.Drawing.Point(0, 10)

    $appDesc = New-Object System.Windows.Forms.Label
    $appDesc.Text = "Applications found in your connected software directories."
    $appDesc.Font = $FontBody
    $appDesc.ForeColor = $Colors.TextSecondary
    $appDesc.BackColor = [System.Drawing.Color]::Transparent
    $appDesc.AutoSize = $false
    $appDesc.AutoEllipsis = $true
    $appDesc.Size = New-Object System.Drawing.Size(720, 20)
    $appDesc.Location = New-Object System.Drawing.Point(0, 38)

    $appStatus = New-Object System.Windows.Forms.Label
    $appStatus.Text = ""
    $appStatus.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $appStatus.ForeColor = $Colors.TextMuted
    $appStatus.BackColor = [System.Drawing.Color]::Transparent
    $appStatus.AutoSize = $true
    $appStatus.Visible = $false
    $appStatus.Location = New-Object System.Drawing.Point(0, 66)

    $appHeader.Controls.Add($appTitle)
    $appHeader.Controls.Add($appDesc)
    $appHeader.Controls.Add($appStatus)

    $appHost = New-Object System.Windows.Forms.Panel
    $appHost.Dock = [System.Windows.Forms.DockStyle]::Top
    $appHost.BackColor = [System.Drawing.Color]::Transparent

    $appSection.Controls.Add($appHeader)
    $appSection.Controls.Add($appHost)

    $appCards = @{}

    function Build-AppsSection {
        $appHost.Controls.Clear()
        $appCards.Clear()
        $res = Get-GuiCustomLinkSourceApplications
        $apps = @()
        if ($res.Success) { $apps = @($res.Applications) }

        if ($apps.Count -eq 0) {
            $empty = New-EmptyState -IconName "cloud" -Title "No applications discovered yet" `
                -Description "Refresh your connected sources to discover available EXE and MSI installers." `
                -FontSection $FontSection -FontBody $FontBody -Colors $Colors
            $empty.Dock = [System.Windows.Forms.DockStyle]::Fill
            $appHost.Controls.Add($empty)
        } else {
            $y = 0
            foreach ($a in $apps) {
                $card = New-ApplicationCard -Application $a -Width $appHost.ClientWidth `
                    -OnInstall { param($app) Install-App $app }
                $card.Location = New-Object System.Drawing.Point(0, $y)
                $appHost.Controls.Add($card)
                $appCards[$a.Id] = $card
                $y += 110
            }
            $appHost.Height = $y - 12 + 20
        }
        $appSection.Height = $appHeader.Height + $appHost.Height
    }

    function Install-App {
        param([psobject]$Application)
        $confirm = [System.Windows.Forms.MessageBox]::Show("Install `"$($Application.Name)`" ($($Application.FileName))?", "Install application", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
        if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        $card = $appCards[$Application.Id]
        if ($card) { $card.SetInstalling($true) }

        Start-AYLBackgroundOperation -Mode "Install" -Source $null -Application $Application -OnComplete {
            param($result, $error)
            if ($card) { $card.SetInstalling($false) }
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Install failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Build-AppsSection
                return
            }
            Build-AppsSection
            $status = if ($result) { $result.Status } else { "Unknown" }
            $msg = if ($result) { $result.Message } else { "" }
            if ($status -in @("Success", "Skipped")) {
                Set-AYLSectionStatus $appStatus "$msg"
            } else {
                [System.Windows.Forms.MessageBox]::Show($msg, "Install failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            }
        }
    }

    $appHost.add_Resize({
        foreach ($c in $this.Controls) {
            if ($null -ne $c.Tag -and $c.Tag.Application) {
                $c.Width = $this.ClientSize.Width
            }
        }
    })

    Build-AppsSection

    $ContentPanel.Controls.Add($appSection)
}
