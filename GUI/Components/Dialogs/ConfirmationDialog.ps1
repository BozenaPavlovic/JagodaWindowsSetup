<#
.SYNOPSIS
    Strawberry Windows - Confirmation Dialog.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Confirmation dialog

function Show-ConfirmationDialog {
    param([string]$Message, [string]$Title)

    $result = [System.Windows.Forms.MessageBox]::Show($Message, $Title, [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    return ($result -eq [System.Windows.Forms.DialogResult]::Yes)
}
