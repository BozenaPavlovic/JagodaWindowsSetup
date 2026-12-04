<#
.SYNOPSIS
    Strawberry Windows - Message Dialog.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Message dialog

function Show-MessageDialog {
    param([string]$Message, [string]$Title, [string]$Icon)

    $icon = [System.Windows.Forms.MessageBoxIcon]::Information
    switch ($Icon) {
        "Warning" { $icon = [System.Windows.Forms.MessageBoxIcon]::Warning }
        "Error"   { $icon = [System.Windows.Forms.MessageBoxIcon]::Error }
        "Success" { $icon = [System.Windows.Forms.MessageBoxIcon]::None }
    }

    [System.Windows.Forms.MessageBox]::Show($Message, $Title, [System.Windows.Forms.MessageBoxButtons]::OK, $icon) | Out-Null
}
