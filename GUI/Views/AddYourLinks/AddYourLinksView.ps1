<#
.SYNOPSIS
    Strawberry Windows - Add your Links View.
    Modern, theme-aware page for managing custom software link sources and
    discovering installers from connected directories.
#>

# Load shared, theme-aware components
$guiRoot = Join-Path $PSScriptRoot "..\.."

. (Join-Path $guiRoot "Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $guiRoot "Components\Icons\DrawnIcons.ps1")
. (Join-Path $guiRoot "Components\Buttons\IconButton.ps1")
. (Join-Path $guiRoot "Components\Buttons\ActionButton.ps1")
. (Join-Path $guiRoot "Components\Inputs\TextField.ps1")
. (Join-Path $guiRoot "Components\Cards\SourceCard.ps1")
. (Join-Path $guiRoot "Components\Cards\ApplicationCard.ps1")
. (Join-Path $guiRoot "Components\Dialogs\SourceDialog.ps1")

function Show-AddYourLinksView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors
    $mainForm = Get-MainForm

    . (Join-Path $guiRoot "Components\SecondaryToolbar\SecondaryToolbar.ps1")

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "AddYourLink"; Text = "Your Sources" },
        @{ Name = "YourLinks";    Text = "Discovered Applications" }
    ) -OnItemClick {
        param($name)
        Switch-Panel $name
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null
    $script:AYL_Toolbar = $toolbar
    $ContentPanel.Padding = New-Object System.Windows.Forms.Padding(0, 40, 0, 0)

    function New-Font {
        param([int]$Size, [bool]$Bold = $false)
        $style = if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
        return New-Object System.Drawing.Font("Segoe UI", $Size, $style, [System.Drawing.GraphicsUnit]::Point)
    }

    $fontTitle   = New-Font 28 -Bold $true
    $fontSection = New-Font 19 -Bold $true
    $fontBody    = $fontBody

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $root.Padding = New-Object System.Windows.Forms.Padding(28)
    $root.AutoScroll = $true

    # ------------------------------------------------------------------
    # Page header
    # ------------------------------------------------------------------
    $header = New-Object System.Windows.Forms.Panel
    $header.Dock = [System.Windows.Forms.DockStyle]::Top
    $header.Height = 112
    $header.BackColor = [System.Drawing.Color]::Transparent

    $title = New-Object System.Windows.Forms.Label
    $title.Text = "Add your Links"
    $title.Font = $fontTitle
    $title.ForeColor = $colors.Text
    $title.BackColor = [System.Drawing.Color]::Transparent
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(0, 16)

    $desc = New-Object System.Windows.Forms.Label
    $desc.Text = "Connect your own software directories and discover applications available for installation."
    $desc.Font = $fontBody
    $desc.ForeColor = $colors.TextSecondary
    $desc.BackColor = [System.Drawing.Color]::Transparent
    $desc.AutoSize = $false
    $desc.AutoEllipsis = $true
    $desc.Size = New-Object System.Drawing.Size(720, 20)
    $desc.Location = New-Object System.Drawing.Point(0, 56)
    $ttDesc = New-Object System.Windows.Forms.ToolTip
    $ttDesc.SetToolTip($desc, $desc.Text)

    $addLinkBtn = New-ActionButton -Text "+ Add Link" -Kind Primary -Height 40 -Width 152
    $addLinkBtn.Location = New-Object System.Drawing.Point(0, 36)
    $addLinkBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right

    $header.Controls.Add($title)
    $header.Controls.Add($desc)
    $header.Controls.Add($addLinkBtn)

    # ------------------------------------------------------------------
    # Background operation support (refresh / install, never blocks the UI)
    # ------------------------------------------------------------------
    $bgRunspace = $null
    $bgPowerShell = $null
    $bgHandle = $null
    $bgError = $null
    $isBusy = $false

    $bgTimer = New-Object System.Windows.Forms.Timer
    $bgTimer.Interval = 200

    function Start-BackgroundOperation {
        param([string]$Mode, [psobject]$Source, [psobject]$Application, [scriptblock]$OnComplete)

        $rs = [RunspaceFactory]::CreateRunspace()
        $rs.ApartmentState = [System.Threading.ApartmentState]::STA
        $rs.ThreadOptions = [System.Management.Automation.Runspaces.PSThreadOptions]::ReuseThread
        $rs.Open()

        $ps = [PowerShell]::Create()
        $ps.Runspace = $rs

        $sb = {
            param([string]$Mode, [psobject]$Source, [psobject]$Application)
            $ErrorActionPreference = "Stop"
            . (Join-Path $guiRoot "Integration\Backend\GUIBackendLoader.ps1")
            . (Join-Path $guiRoot "Integration\Backend\CustomLinkSources\CustomLinkSourcesIntegration.ps1")
            Initialize-GUIBackend | Out-Null

            switch ($Mode) {
                "RefreshAll" {
                    Refresh-GuiCustomLinkSourceApplications -Path $null -TimeoutSeconds 15
                }
                "RefreshOne" {
                    Get-CustomLinkSourceInstallerLinks -Source $Source -TimeoutSeconds 15
                }
                "Install" {
                    Install-GuiCustomLinkSourceApplication -Id $Application.Id -Application $Application -Arguments @()
                }
            }
        }

        $bgRunspace = $rs
        $bgPowerShell = $ps
        $bgHandle = $ps.AddScript($sb).AddArgument($Mode).AddArgument($Source).AddArgument($Application).BeginInvoke()
        $bgTimer.Start()
    }

    $bgTimer.add_Tick({
        if (-not $bgHandle.IsCompleted) { return }
        $bgTimer.Stop()

        $result = $null
        try { $result = $bgPowerShell.EndInvoke($bgHandle) } catch { $bgError = $_ }

        try { $bgPowerShell.Dispose() } catch { }
        try { $bgRunspace.Close() } catch { }
        try { $bgRunspace.Dispose() } catch { }

        $bgRunspace = $null
        $bgPowerShell = $null
        $bgHandle = $null
        $isBusy = $false

        Update-RefreshAllButtonState

        if ($OnComplete) {
            try { & $OnComplete $result $bgError } catch { }
        }
    })

    function Update-RefreshAllButtonState {
        if ($isBusy) {
            $refreshAllBtn.Text = "Refreshing..."
            $refreshAllBtn.Enabled = $false
        } else {
            $refreshAllBtn.Text = "Refresh All"
            $refreshAllBtn.Enabled = $true
        }
    }

    function Set-SectionStatus {
        param([System.Windows.Forms.Control]$Label, [string]$Message, [int]$ClearMs = 4000)
        $Label.Text = $Message
        $Label.Visible = $true
        # Clear any previous clear timer on this label via tag
        $old = $Label.Tag
        if ($old -is [System.Windows.Forms.Timer]) { try { $old.Stop(); $old.Dispose() } catch { } }
        $t = New-Object System.Windows.Forms.Timer
        $t.Interval = $ClearMs
        $t.add_Tick({
            $t.Stop()
            $t.Dispose()
            $Label.Visible = $false
        })
        $Label.Tag = $t
        $t.Start()
    }

    # ------------------------------------------------------------------
    # Data
    # ------------------------------------------------------------------
    $sourceCards = @{}
    $appCards = @{}

    function Reload-Data {
        Build-SourcesSection
        Build-AppsSection
    }

    # ------------------------------------------------------------------
    # Sources section
    # ------------------------------------------------------------------
    $srcSection = New-Object System.Windows.Forms.Panel
    $srcSection.Dock = [System.Windows.Forms.DockStyle]::Top
    $srcSection.BackColor = [System.Drawing.Color]::Transparent
    $srcSection.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 32)

    $srcHeader = New-Object System.Windows.Forms.Panel
    $srcHeader.Dock = [System.Windows.Forms.DockStyle]::Top
    $srcHeader.Height = 88
    $srcHeader.BackColor = [System.Drawing.Color]::Transparent

    $srcTitle = New-Object System.Windows.Forms.Label
    $srcTitle.Text = "Your Sources"
    $srcTitle.Font = $fontSection
    $srcTitle.ForeColor = $colors.Text
    $srcTitle.BackColor = [System.Drawing.Color]::Transparent
    $srcTitle.AutoSize = $true
    $srcTitle.Location = New-Object System.Drawing.Point(0, 10)

    $srcDesc = New-Object System.Windows.Forms.Label
    $srcDesc.Text = "Manage the software directories connected to JagodaWindowsSetup."
    $srcDesc.Font = $fontBody
    $srcDesc.ForeColor = $colors.TextSecondary
    $srcDesc.BackColor = [System.Drawing.Color]::Transparent
    $srcDesc.AutoSize = $false
    $srcDesc.AutoEllipsis = $true
    $srcDesc.Size = New-Object System.Drawing.Size(720, 20)
    $srcDesc.Location = New-Object System.Drawing.Point(0, 38)

    $refreshAllBtn = New-ActionButton -Text "Refresh All" -Kind Secondary -Height 32 -Width 110
    $refreshAllBtn.Location = New-Object System.Drawing.Point(0, 28)
    $refreshAllBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $refreshAllBtn.add_Click({
        if ($isBusy) { return }
        $isBusy = $true
        Update-RefreshAllButtonState
        Start-BackgroundOperation -Mode "RefreshAll" -Source $null -Application $null -OnComplete {
            param($result, $error)
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Refresh failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Reload-Data
                return
            }
            Reload-Data
            $discovered = if ($result) { $result.Discovered } else { 0 }
            Set-SectionStatus $srcStatus "Refreshed all sources $([environment]::NewLine)$discovered installers discovered."
        }
    })

    $srcStatus = New-Object System.Windows.Forms.Label
    $srcStatus.Text = ""
    $srcStatus.Font = New-Font 12
    $srcStatus.ForeColor = $colors.TextMuted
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

    $srcSection.Controls.Add($srcHost)
    $srcSection.Controls.Add($srcHeader)

    $srcHost.add_Resize({
        foreach ($c in $this.Controls) {
            if ($null -ne $c.Tag -and $c.Tag.Source) {
                $c.Width = $this.ClientSize.Width
            }
        }
    })

    $srcSection.add_Resize({
        $refreshAllBtn.Left = $this.Width - 134
    })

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
            $srcHost.Height = $srcHost.ClientSize.Height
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
        $result = Show-SourceDialog -Owner $mainForm
        if ($result) {
            Reload-Data
        }
    }

    function Edit-Source {
        param([psobject]$Source)
        $result = Show-SourceDialog -Owner $mainForm -Source $Source
        if ($result) {
            Reload-Data
        }
    }

    function Refresh-Source {
        param([psobject]$Source)
        $card = $sourceCards[$Source.Id]
        if ($card) {
            foreach ($child in $card.Controls) { $child.Enabled = $false }
        }
        Start-BackgroundOperation -Mode "RefreshOne" -Source $Source -Application $null -OnComplete {
            param($result, $error)
            if ($card) {
                foreach ($child in $card.Controls) { $child.Enabled = $true }
            }
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Refresh failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Reload-Data
                return
            }
            Reload-Data
            $count = if ($result -and $result.Installers) { $result.Installers.Count } else { 0 }
            Set-SectionStatus $srcStatus "Refreshed `"$($Source.Name)`" $([environment]::NewLine)$count installers discovered."
        }
    }

    function Toggle-Source {
        param([psobject]$Source, [bool]$Enabled)
        try {
            $r = Set-GuiCustomLinkSourceEnabled -Id $Source.Id -Enabled $Enabled
            if (-not $r.Success) {
                [System.Windows.Forms.MessageBox]::Show($r.ErrorMessage, "Failed to update source", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            }
            Reload-Data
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
            Reload-Data
        } catch {
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Failed to remove source", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        }
    }

    # ------------------------------------------------------------------
    # Discovered applications section
    # ------------------------------------------------------------------
    $appSection = New-Object System.Windows.Forms.Panel
    $appSection.Dock = [System.Windows.Forms.DockStyle]::Top
    $appSection.BackColor = [System.Drawing.Color]::Transparent
    $appSection.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 32)

    $appHeader = New-Object System.Windows.Forms.Panel
    $appHeader.Dock = [System.Windows.Forms.DockStyle]::Top
    $appHeader.Height = 88
    $appHeader.BackColor = [System.Drawing.Color]::Transparent

    $appTitle = New-Object System.Windows.Forms.Label
    $appTitle.Text = "Discovered Applications"
    $appTitle.Font = $fontSection
    $appTitle.ForeColor = $colors.Text
    $appTitle.BackColor = [System.Drawing.Color]::Transparent
    $appTitle.AutoSize = $true
    $appTitle.Location = New-Object System.Drawing.Point(0, 10)

    $appDesc = New-Object System.Windows.Forms.Label
    $appDesc.Text = "Applications found in your connected software directories."
    $appDesc.Font = $fontBody
    $appDesc.ForeColor = $colors.TextSecondary
    $appDesc.BackColor = [System.Drawing.Color]::Transparent
    $appDesc.AutoSize = $false
    $appDesc.AutoEllipsis = $true
    $appDesc.Size = New-Object System.Drawing.Size(720, 20)
    $appDesc.Location = New-Object System.Drawing.Point(0, 38)

    $appStatus = New-Object System.Windows.Forms.Label
    $appStatus.Text = ""
    $appStatus.Font = New-Font 12
    $appStatus.ForeColor = $colors.TextMuted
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

    $appSection.Controls.Add($appHost)
    $appSection.Controls.Add($appHeader)

    $appHost.add_Resize({
        foreach ($c in $this.Controls) {
            if ($null -ne $c.Tag -and $c.Tag.Application) {
                $c.Width = $this.ClientSize.Width
            }
        }
    })

    function Build-AppsSection {
    $appHost.Controls.Clear()
    $appCards.Clear()
    $res = Get-GuiCustomLinkSourceApplications
        $apps = @()
        if ($res.Success) { $apps = @($res.Applications) }

        if ($apps.Count -eq 0) {
            $empty = New-EmptyState -IconName "cloud" -Title "No applications discovered yet" `
                -Description "Refresh your connected sources to discover available EXE and MSI installers."
            $empty.Dock = [System.Windows.Forms.DockStyle]::Fill
            $appHost.Controls.Add($empty)
            $appHost.Height = $appHost.ClientSize.Height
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

        Start-BackgroundOperation -Mode "Install" -Source $null -Application $Application -OnComplete {
            param($result, $error)
            if ($card) { $card.SetInstalling($false) }
            if ($error) {
                [System.Windows.Forms.MessageBox]::Show($error.Exception.Message, "Install failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
                Reload-Data
                return
            }
            Reload-Data
            $status = if ($result) { $result.Status } else { "Unknown" }
            $msg = if ($result) { $result.Message } else { "" }
            if ($status -in @("Success", "Skipped")) {
                Set-SectionStatus $appStatus "$msg"
            } else {
                [System.Windows.Forms.MessageBox]::Show($msg, "Install failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            }
        }
    }

    # ------------------------------------------------------------------
    # Empty state (shared)
    # ------------------------------------------------------------------
    function New-EmptyState {
        param([string]$IconName, [string]$Title, [string]$Description, [string]$ButtonText, [scriptblock]$OnButtonClick)

        $colors = Get-ApplicationThemeColors
        $panel = New-Object System.Windows.Forms.Panel
        $panel.BackColor = [System.Drawing.Color]::Transparent

        $content = New-Object System.Windows.Forms.Panel
        $content.BackColor = [System.Drawing.Color]::Transparent

        $iconBox = New-Object System.Windows.Forms.PictureBox
        $iconBox.Size = New-Object System.Drawing.Size(48, 48)
        $iconBox.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::CenterImage
        $iconBox.Image = New-DrawnIconBitmap -Name $IconName -Size 40 -Color $colors.TextMuted
        $iconBox.Location = New-Object System.Drawing.Point(0, 0)
        $emptyTitle = New-Object System.Windows.Forms.Label
        $emptyTitle.Text = $Title
        $emptyTitle.Font = $fontSection
        $emptyTitle.ForeColor = $colors.Text
        $emptyTitle.BackColor = [System.Drawing.Color]::Transparent
        $emptyTitle.AutoSize = $true
        $emptyTitle.Location = New-Object System.Drawing.Point(0, 64)

        $emptyDesc = New-Object System.Windows.Forms.Label
        $emptyDesc.Text = $Description
        $emptyDesc.Font = $fontBody
        $emptyDesc.ForeColor = $colors.TextSecondary
        $emptyDesc.BackColor = [System.Drawing.Color]::Transparent
        $emptyDesc.AutoSize = $false
        $emptyDesc.Size = New-Object System.Drawing.Size(560, 20)
        $emptyDesc.Location = New-Object System.Drawing.Point(0, 98)

        $content.Controls.Add($iconBox)
        $content.Controls.Add($emptyTitle)
        $content.Controls.Add($emptyDesc)

        $emptyButton = $null
        if ($ButtonText) {
            $emptyButton = New-ActionButton -Text $ButtonText -Kind Primary -Height 40 -Width 220
            $emptyButton.Location = New-Object System.Drawing.Point(0, 136)
            $emptyButton.add_Click({ if ($OnButtonClick) { & $OnButtonClick } })
            $content.Controls.Add($emptyButton)
        }

        $contentHeight = 184
        if ($emptyButton) { $contentHeight = 190 }

        $updateEmptyLayout = {
            $client = $panel.ClientSize
            $y = [int](($client.Height - $contentHeight) / 2)
            if ($y -lt 16) { $y = 16 }
            $x = [int](($client.Width - 560) / 2)
            if ($x -lt 0) { $x = 16 }
            $iconBox.Left = $x
            $iconBox.Top = $y
            $emptyTitle.Left = $x
            $emptyDesc.Left = $x
            $emptyTitle.Top = $y + 48
            $emptyDesc.Top = $y + 48 + 30
            if ($emptyButton) {
                $emptyButton.Left = [int](($client.Width - $emptyButton.Width) / 2)
                $emptyButton.Top = $y + 48 + 30 + 26
            }
            $content.Location = New-Object System.Drawing.Point(0, 0)
        }

        $panel.add_Layout({ & $updateEmptyLayout })
        $panel.add_Resize({ & $updateEmptyLayout })

        $panel.Controls.Add($content)
        return $panel
    }

    # ------------------------------------------------------------------
    # Wire header actions
    # ------------------------------------------------------------------
    $addLinkBtn.add_Click({ Add-Source })

    # ------------------------------------------------------------------
    # Assemble
    # ------------------------------------------------------------------
    $root.Controls.Add($header)
    $root.Controls.Add($srcSection)
    $root.Controls.Add($appSection)

    Build-SourcesSection
    Build-AppsSection

    $ContentPanel.Controls.Add($root)
}
