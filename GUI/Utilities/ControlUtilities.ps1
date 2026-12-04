<#
.SYNOPSIS
    Strawberry Windows - Control Utilities.
    Shared control helper methods.
#>

# Shared control helper methods

function Set-ControlEnabled {
    param($Control, [bool]$Enabled)

    $Control.Enabled = $Enabled
}

function Clear-ControlChildren {
    param($Control)

    $Control.Controls.Clear()
}
