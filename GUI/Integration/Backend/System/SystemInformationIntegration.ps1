<#
.SYNOPSIS
    Strawberry Windows - System Information Integration.
    Existing system information functions: OS, CPU, GPU, RAM, disk, uptime and admin status.
#>

# ==========================================
# SYSTEM INFORMATION INTEGRATION
# ==========================================

function Get-GuiSystemInformation {
    param()

    # Wraps existing backend system specs (Get-SystemSpecs).
    if (Get-Command Get-SystemSpecs -ErrorAction SilentlyContinue) {
        return Get-SystemSpecs
    }

    return [PSCustomObject]@{
        OS           = [Environment]::OSVersion.VersionString
        ComputerName = $env:COMPUTERNAME
        UserName     = $env:USERNAME
        Is64Bit      = [Environment]::Is64BitOperatingSystem
        PowerShell   = $PSVersionTable.PSVersion.ToString()
    }
}
