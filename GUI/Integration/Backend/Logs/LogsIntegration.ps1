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
    $logFolder = Join-Path $PSScriptRoot "..\..\..\Logs"
    if (-not $logFolder) { $logFolder = Join-Path (Get-Item $PSScriptRoot).Parent.Parent.Parent.FullName "Logs" }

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
