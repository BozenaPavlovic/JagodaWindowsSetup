<#
.SYNOPSIS
    Main Menu Controller (WPF).

.DESCRIPTION
    Coordinates navigation between windows for the Main Menu.
    Delegates to MainMenuModel for system information.
#>

function Initialize-WpfMainMenuController {

    param(
        [Parameter(Mandatory)]
        [System.Windows.Window]$Window
    )

    # ==========================================
    # LOAD SHARED FORMATTER (from WinForms helpers)
    # ==========================================

    $sharedHelperPath = Join-Path `
        (Split-Path -Parent (Split-Path -Parent $script:WpfRoot)) `
        "GUI\Helpers\SystemInformationFormatter.ps1"

    if (Test-Path -LiteralPath $sharedHelperPath -PathType Leaf) {
        . $sharedHelperPath
    }

    # ==========================================
    # SYSTEM INFORMATION (from shared WinForms model)
    # ==========================================

    try {
        $sysInfo = Get-SystemInformation

        if (Get-Command Format-SystemInformation -ErrorAction SilentlyContinue) {
            $sysInfoText = Format-SystemInformation -SystemInfo $sysInfo
        }
        else {
            $sysInfoText = @"
OS: $($sysInfo.OS)

Version: $($sysInfo.Version)
Build: $($sysInfo.Build)

PC: $($sysInfo.ComputerName)
Model: $($sysInfo.Model)

CPU: $($sysInfo.CPU)

GPU: $($sysInfo.GPU)

RAM: $($sysInfo.RAM) GB

Disk C: $($sysInfo.DiskFree) GB free / $($sysInfo.DiskSize) GB

Architecture: $($sysInfo.Architecture)

PowerShell: $($sysInfo.PowerShellVersion)

Uptime: $($sysInfo.Uptime)

Administrator: $($sysInfo.Administrator)

User: $($sysInfo.Username)
"@
        }

        $lbl = $Window.FindName("SystemInfoLabel")
        if ($lbl) { $lbl.Text = $sysInfoText }
    }
    catch {
        $lbl = $Window.FindName("SystemInfoLabel")
        if ($lbl) {
            $lbl.Text = "Unable to load system information.`n`n$($_.Exception.Message)"
        }
    }

    # ==========================================
    # NAVIGATION
    # ==========================================

    # Hook up nav buttons - uses Show-WpfWindow (script scope in Main.ps1)
    # to open the WPF version of each window
    $navButtons = $Window.FindName("NavButtons")
    if ($navButtons) {
        foreach ($btn in $navButtons.Children) {
            if ($btn -is [System.Windows.Controls.Button]) {
                $btn.Add_Click({
                    $windowName = $this.Tag
                    if ($windowName) {
                        Show-WpfWindow -WindowName $windowName
                    }
                })
            }
        }
    }

    # Exit button
    $exitBtn = $Window.FindName("ExitButton")
    if ($exitBtn) {
        $exitBtn.Add_Click({
            $Window.Close()
        })
    }
}
