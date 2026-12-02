<#
.SYNOPSIS
    Log Viewer Model (WPF).

.DESCRIPTION
    Wraps log file discovery and reading from the Logs folder.
    No backend logic is duplicated here.
#>

function Get-LogFiles {
    param([string]$LogsDirectory)

    $logFileNames = @(
        "InstallationHistory.log"
        "Activity.log"
        "Errors.log"
        "Installation.log"
        "Google_Chrome.log"
    )

    $availableLogs = @()
    foreach ($lf in $logFileNames) {
        $fullPath = Join-Path $LogsDirectory $lf
        if (Test-Path -LiteralPath $fullPath -PathType Leaf) {
            $availableLogs += [PSCustomObject]@{
                Name = $lf
                Path = $fullPath
            }
        }
    }

    return $availableLogs | Sort-Object Name
}

function Read-LogContent {
    param([string]$LogPath)

    try {
        $content = Get-Content -LiteralPath $LogPath -Raw -ErrorAction Stop
        if ([string]::IsNullOrWhiteSpace($content)) {
            return "(Log file is empty)"
        }
        return $content
    }
    catch {
        return "Error reading log: $($_.Exception.Message)"
    }
}
