<#
.SYNOPSIS
    Strawberry Windows - Add your Links View.
    Control panel shell: toolbar + instructions only. Panels load into ContentPanel.
#>

# Load shared, theme-aware components
$guiRoot = Join-Path $PSScriptRoot "..\.."

. (Join-Path $guiRoot "Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $guiRoot "Components\Icons\DrawnIcons.ps1")
. (Join-Path $guiRoot "Components\Buttons\IconButton.ps1")
. (Join-Path $guiRoot "Components\Buttons\ActionButton.ps1")

# Dot-source panel files (each panel has its own file)
. (Join-Path $PSScriptRoot "SourcesPanel.ps1")
. (Join-Path $PSScriptRoot "AppsPanel.ps1")
. (Join-Path $PSScriptRoot "AddLinksPanel.ps1")

function Show-AddYourLinksView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors
    $mainForm = Get-MainForm

    # ------------------------------------------------------------------
    # Shared background operation infrastructure (script scope so panels
    # can reference it via $script:AYL_*)
    # ------------------------------------------------------------------
    $script:AYL_bgRunspace = $null
    $script:AYL_bgPowerShell = $null
    $script:AYL_bgHandle = $null
    $script:AYL_bgError = $null
    $script:AYL_isBusy = $false

    $script:AYL_bgTimer = New-Object System.Windows.Forms.Timer
    $script:AYL_bgTimer.Interval = 200

    function Start-AYLBackgroundOperation {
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

        $script:AYL_bgRunspace = $rs
        $script:AYL_bgPowerShell = $ps
        $script:AYL_bgHandle = $ps.AddScript($sb).AddArgument($Mode).AddArgument($Source).AddArgument($Application).BeginInvoke()
        $script:AYL_bgTimer.Start()
    }

    $script:AYL_bgTimer.add_Tick({
        if (-not $script:AYL_bgHandle.IsCompleted) { return }
        $script:AYL_bgTimer.Stop()

        $result = $null
        try { $result = $script:AYL_bgPowerShell.EndInvoke($script:AYL_bgHandle) } catch { $script:AYL_bgError = $_ }

        try { $script:AYL_bgPowerShell.Dispose() } catch { }
        try { $script:AYL_bgRunspace.Close() } catch { }
        try { $script:AYL_bgRunspace.Dispose() } catch { }

        $script:AYL_bgRunspace = $null
        $script:AYL_bgPowerShell = $null
        $script:AYL_bgHandle = $null
        $script:AYL_isBusy = $false

        if ($OnComplete) {
            try { & $OnComplete $result $script:AYL_bgError } catch { }
        }
    })

    function Update-AYLRefreshButtonState {
        param([System.Windows.Forms.Button]$Btn)
        if ($script:AYL_isBusy) {
            $Btn.Text = "Refreshing..."
            $Btn.Enabled = $false
        } else {
            $Btn.Text = "Refresh All"
            $Btn.Enabled = $true
        }
    }

    function Set-AYLSectionStatus {
        param([System.Windows.Forms.Control]$Label, [string]$Message, [int]$ClearMs = 4000)
        $Label.Text = $Message
        $Label.Visible = $true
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
    # Fonts
    # ------------------------------------------------------------------
    function New-Font {
        param([int]$Size, [bool]$Bold = $false)
        $style = if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
        return New-Object System.Drawing.Font("Segoe UI", $Size, $style, [System.Drawing.GraphicsUnit]::Point)
    }

    $fontTitle   = New-Font 28 -Bold $true
    $fontSection = New-Font 19 -Bold $true
    $fontBody    = New-Font 10

    # ------------------------------------------------------------------
    # Simple instruction text
    # ------------------------------------------------------------------
    $instruction = New-Object System.Windows.Forms.Label
    $instruction.Text = "Select a section below:"
    $instruction.Font = $fontSection
    $instruction.ForeColor = $colors.Text
    $instruction.BackColor = [System.Drawing.Color]::Transparent
    $instruction.AutoSize = $true
    $instruction.Location = New-Object System.Drawing.Point(0, 0)

    # ------------------------------------------------------------------
    # Panel switcher (loads panels directly into ContentPanel)
    # ------------------------------------------------------------------
    $script:AYL_SwitchPanel = {
        param([string]$Name)

        $ContentPanel.Controls.Clear()
        $ContentPanel.Controls.Add($instruction) | Out-Null

        switch ($Name) {
            "Sources" {
                & Show-SourcesPanel -ContentPanel $ContentPanel -Colors $colors -FontSection $fontSection -FontBody $fontBody -MainForm $mainForm -GuiRoot $guiRoot
            }
            "Apps" {
                & Show-AppsPanel -ContentPanel $ContentPanel -Colors $colors -FontSection $fontSection -FontBody $fontBody -MainForm $mainForm -GuiRoot $guiRoot
            }
            "AddYourLink" {
                & Show-AddLinksPanel -ContentPanel $ContentPanel -Colors $colors -FontSection $fontSection -FontBody $fontBody
            }
        }
    }.GetNewClosure()

    # ------------------------------------------------------------------
    # Secondary toolbar (3 sections) - use global toolbar
    # ------------------------------------------------------------------
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    $secToolbar.SetItems(
        @(
            @{ Name = "Sources"; Text = "Your Sources" }
            @{ Name = "Apps";    Text = "Discovered Applications" }
            @{ Name = "AddYourLink"; Text = "Add your link" }
        ),
        {
            param($name)
            & $script:AYL_SwitchPanel $name
        }
    )
    $secToolbar.Visible = $true
    $script:AYL_Toolbar = $secToolbar

    # Show default panel
    & $script:AYL_SwitchPanel "Sources"
}
