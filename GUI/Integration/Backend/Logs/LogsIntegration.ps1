<#
.SYNOPSIS
    Strawberry Windows - Logs Integration.
    Connects to the existing logging system.
    Retrieves available log files.
    Reads log contents for LogsView.
    Deletes selected log files for LogsSettingsView.
#>

# ==========================================
# LOGS INTEGRATION
# ==========================================

function Get-GuiAvailableLogs {
    param()

    # Returns list of available log files from the Logs folder.
    # Use global project root for reliable path resolution.
    if (-not $Global:ProjectRoot) {
        # Fallback: try to find project root
        $current = $PSScriptRoot
        while ($current) {
            if (Test-Path -LiteralPath (Join-Path $current "main.ps1") -PathType Leaf) {
                $Global:ProjectRoot = $current
                break
            }
            $parent = [System.IO.Path]::GetDirectoryName($current)
            if ($parent -eq $current) { break }
            $current = $parent
        }
    }

    $logFolder = Join-Path $Global:ProjectRoot "Logs"

    if (Test-Path -LiteralPath $logFolder -PathType Container) {
        return Get-ChildItem -LiteralPath $logFolder -Include *.log, *.json -File | Select-Object Name, FullName, Length, LastWriteTime
    }

    return @()
}

function Read-GuiLogContents {
    param([string]$LogPath)

    if (Test-Path -LiteralPath $LogPath -PathType Leaf) {
        return Get-Content -LiteralPath $LogPath
    }

    throw "Log file not found: $LogPath"
}

function Remove-GuiLogFile {
    param([string]$LogPath)

    if (Test-Path -LiteralPath $LogPath -PathType Leaf) {
        Remove-Item -LiteralPath $LogPath -Force
        return $true
    }

    return $false
}
