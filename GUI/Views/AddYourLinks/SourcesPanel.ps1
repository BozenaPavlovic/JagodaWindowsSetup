<#
.SYNOPSIS
    Strawberry Windows - Your Sources Panel.
    Manages the software directories connected to JagodaWindowsSetup.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Cards\SourceCard.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Dialogs\SourceDialog.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Buttons\ActionButton.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Cards\EmptyState.ps1")

function Show-SourcesPanel {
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

    $srcSection = New-Object System.Windows.Forms.Panel
    $srcSection.Dock = [System.Windows.Forms.DockStyle]::Fill
    $srcSection.BackColor = [System.Drawing.Color]::Transparent
    $srcSection.AutoScroll = $true

    $srcHeader = New-Object System.Windows.Forms.Panel
    $srcHeader.Dock = [System.Windows.Forms.DockStyle]::Top
    $srcHeader.Height = 88
    $srcHeader.BackColor = [System.Drawing.Color]::Transparent

    $srcTitle = New-Object System.Windows.Forms.Label
    $srcTitle.Text = "Your Sources"
    $srcTitle.Font = $FontSection
    $srcTitle.ForeColor = $Colors.Text
    $srcTitle.BackColor = [System.Drawing.Color]::Transparent
    $srcTitle.AutoSize = $true
    $srcTitle.Location = New-Object System.Drawing.Point(0, 10)

    $srcDesc = New-Object System.Windows.Forms.Label
    $srcDesc.Text = "Manage the software directories connected to JagodaWindowsSetup."
    $srcDesc.Font = $FontBody
    $srcDesc.ForeColor = $Colors.TextSecondary
    $srcDesc.BackColor = [System.Drawing.Color]::Transparent
    $srcDesc.AutoSize = $false
    $srcDesc.AutoEllipsis = $true
    $srcDesc.Size = New-Object System.Drawing.Size(720, 20)
    $srcDesc.Location = New-Object System.Drawing.Point(0, 38)

    $refreshAllBtn = New-ActionButton -Text "Refresh All" -Kind Secondary -Height 32 -Width 110
    $refreshAllBtn.Location = New-Object System.Drawing.Point(0, 28)
    $refreshAllBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right

    $srcStatus = New-Object System.Windows.Forms.Label
    $srcStatus.Text = ""
    $srcStatus.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $srcStatus.ForeColor = $Colors.TextMuted
    $srcStatus.BackColor = [System.Drawing.Color]::Transparent
    $srcStatus.AutoSize = $true
    $srcStatus.Visible = $false
    $srcStatus.Location = New-Object System.Drawing.Point(0, 66)

    $srcHeader.Controls.Add($srcTitle)
    $srcHeader.Controls.Add($srcDesc)
    $srcHeader.Controls.Add($refreshAllBtn)
    $srcHeader.Controls.Add($srcStatus)

    $srcHost = New-Object System.Windows.Forms.Panel
    $srcHost.Dock = [System.Windows.Forms.DockStyle]::Top
    $srcHost.BackColor = [System.Drawing.Color]::Transparent

    $srcSection.Controls.Add($srcHeader)
    $srcSection.Controls.Add($srcHost)

    $sourceCards = @{}

    function Build-SourcesSection {
        $srcHost.Controls.Clear()
        $sourceCards.Clear()
        $res = Get-GuiCustomLinkSources
        $sources = @()
        if ($res.Success) { $sources = @($res.Sources) }

        if ($sources.Count -eq 0) {
            $empty = New-EmptyState -IconName "globe" -Title "No sources connected" `
                -Description "Add a software directory to discover applications you can install." `
                -ButtonText "+ Add your first link" -OnButtonClick { Add-Source }
            $empty.Dock = [System.Windows.Forms.DockStyle]::Fill
            $srcHost.Controls.Add($empty)
        } else {
            $y = 0
            foreach ($s in $sources) {
                $card = New-SourceCard -Source $s -Width $srcHost.ClientWidth `
                    -OnRefresh { param($src) Refresh-Source $src } `
                    -OnEdit    { param($src) Edit-Source    $src } `
                    -OnToggle  { param($src, $on) Toggle-Source $src $on } `
                    -OnRemove  { param($src) Remove-Source  $src }
                $card.Location = New-Object System.Drawing.Point(0, $y)
                $srcHost.Controls.Add($card)
                $sourceCards[$s.Id] = $card
                $y += 132
            }
            $srcHost.Height = $y - 12 + 20
        }
        $srcSection.Height = $srcHeader.Height + $srcHost.Height
    }

    function Add-Source {
        $result = Show-SourceDialog -Owner $MainForm
        if ($result) {
            Build-SourcesSection
        }
    }

    function Edit-Source {
        param([psobject]$Source)
        $result = Show-SourceDialog -Owner $MainForm -Source $Source
        if ($result) {
            Build-SourcesSection
        }
    }

    function Refresh-Source {
        param([psobject]$Source)
        $card = $sourceCards[$Source.Id]
        if ($card) {
            foreach ($child in $card.Controls) { $child.Enabled = $false }
        }
        Start-AYLBackgroundOperation -Mode "RefreshOne" -Source $Source -Application $null -OnComplete {
            param($result, $error)
            if ($card) {
                foreach ($child in $card.Controls) { $child.Enabled = $true }
            }
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Refresh failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Build-SourcesSection
                return
            }
            Build-SourcesSection
            $count = if ($result -and $result.Installers) { $result.Installers.Count } else { 0 }
            Set-AYLSectionStatus $srcStatus "Refreshed `"$($Source.Name)`" $([environment]::NewLine)$count installers discovered."
        }
    }

    function Toggle-Source {
        param([psobject]$Source, [bool]$Enabled)
        try {
            $r = Set-GuiCustomLinkSourceEnabled -Id $Source.Id -Enabled $Enabled
            if (-not $r.Success) {
                [System.Windows.Forms.MessageBox]::Show($r.ErrorMessage, "Failed to update source", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            }
            Build-SourcesSection
        } catch {
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Failed to update source", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        }
    }

    function Remove-Source {
        param([psobject]$Source)
        $confirm = [System.Windows.Forms.MessageBox]::Show("Remove the source `"$($Source.Name)`"?", "Remove source", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
        if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        try {
            Remove-GuiCustomLinkSource -Id $Source.Id | Out-Null
            Remove-CustomLinkSourceApplicationsBySource -Id $Source.Id | Out-Null
            Build-SourcesSection
        } catch {
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Failed to remove source", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        }
    }

    $refreshAllBtn.add_Click({
        if ($script:AYL_isBusy) { return }
        $script:AYL_isBusy = $true
        Update-AYLRefreshButtonState $refreshAllBtn
        Start-AYLBackgroundOperation -Mode "RefreshAll" -Source $null -Application $null -OnComplete {
            param($result, $error)
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Refresh failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Build-SourcesSection
                return
            }
            Build-SourcesSection
            $discovered = if ($result) { $result.Discovered } else { 0 }
            Set-AYLSectionStatus $srcStatus "Refreshed all sources $([environment]::NewLine)$discovered installers discovered."
        }
    })

    $srcSection.add_Resize({
        $refreshAllBtn.Left = $this.Width - 134
    })

    Build-SourcesSection

    $ContentPanel.Controls.Add($srcSection)
}
