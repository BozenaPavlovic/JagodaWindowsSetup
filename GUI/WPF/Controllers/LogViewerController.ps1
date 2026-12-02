<#
.SYNOPSIS
    Log Viewer Controller (WPF).

.DESCRIPTION
    Coordinates log file selection and refresh for the Log Viewer.
    Delegates to LogViewerModel for log discovery and reading.
#>

function Initialize-WpfLogViewerController {

    param(
        [Parameter(Mandatory)]
        [System.Windows.Window]$Window
    )

    # ==========================================
    # PATHS
    # ==========================================

    $wpfRoot = $script:WpfRoot
    $projectRoot = $script:ProjectRoot
    $logDir = Join-Path $projectRoot "Logs"

    # ==========================================
    # MODEL
    # ==========================================

    $modelPath = Join-Path $wpfRoot "Models\LogViewerModel.ps1"
    if (Test-Path -LiteralPath $modelPath -PathType Leaf) {
        . $modelPath
    }

    # ==========================================
    # UI ELEMENTS
    # ==========================================

    $combo = $Window.FindName("LogComboBox")
    $textBox = $Window.FindName("LogTextBox")
    $refreshBtn = $Window.FindName("RefreshButton")
    $closeBtn = $Window.FindName("CloseButton")

    # ==========================================
    # LOAD LOG FILES INTO COMBOBOX
    # ==========================================

    function Load-LogFiles {
        $availableLogs = Get-LogFiles -LogsDirectory $logDir

        if ($combo) {
            $combo.Items.Clear()
            foreach ($log in $availableLogs) {
                $combo.Items.Add($log.Name)
            }
            if ($combo.Items.Count -gt 0) {
                $combo.SelectedIndex = 0
            }
        }

        return $availableLogs
    }

    $script:AvailableLogs = Load-LogFiles

    if ($combo -and $combo.Items.Count -eq 0) {
        if ($textBox) {
            $textBox.Text = "No log files found in:`n$logDir"
        }
    }

    # ==========================================
    # LOAD LOG CONTENT
    # ==========================================

    function Load-SelectedLog {
        if (-not $combo -or -not $textBox) { return }

        $selectedName = $combo.SelectedItem
        if ([string]::IsNullOrWhiteSpace($selectedName)) { return }

        $log = $script:AvailableLogs | Where-Object { $_.Name -eq $selectedName } | Select-Object -First 1
        if ($log) {
            $textBox.Text = Read-LogContent -LogPath $log.Path
        }
    }

    # Initial load
    Load-SelectedLog

    # ==========================================
    # EVENT HANDLERS
    # ==========================================

    if ($combo) {
        $combo.Add_SelectionChanged({
            Load-SelectedLog
        })
    }

    if ($refreshBtn) {
        $refreshBtn.Add_Click({
            Load-SelectedLog
        })
    }

    if ($closeBtn) {
        $closeBtn.Add_Click({
            $Window.Close()
        })
    }
}
