<#
.SYNOPSIS
    Strawberry Windows - Backend Result Adapter.
    Normalizes existing backend results for GUI consumption,
    only where different result formats require it.
#>

# ==========================================
# BACKEND RESULT ADAPTER
# ==========================================

function Convert-InstallResult {
    param($BackendResult)

    # Normalizes an installation backend result into a GUI-friendly object.
    return [PSCustomObject]@{
        Application = if ($BackendResult) { $BackendResult.ProgramName } else { "Unknown" }
        Status      = if ($BackendResult) { $BackendResult.Status } else { "FAILED" }
        Message     = if ($BackendResult) { $BackendResult.Message } else { "No result returned" }
        ExitCode    = if ($BackendResult) { $BackendResult.ExitCode } else { -1 }
        Timestamp   = if ($BackendResult) { $BackendResult.Timestamp } else { Get-Date }
    }
}

function Convert-UpdateStatus {
    param($BackendResult)

    # Normalizes an update backend result into a GUI-friendly object.
    return [PSCustomObject]@{
        Status   = if ($BackendResult) { $BackendResult.Status } else { "NotImplemented" }
        Message  = if ($BackendResult) { $BackendResult.Message } else { "No update backend available" }
        Timestamp= Get-Date
    }
}
