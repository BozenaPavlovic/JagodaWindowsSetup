<#
.SYNOPSIS
    Strawberry Windows - Styled Button.
    Reusable styled button.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Reusable styled button

function New-StyledButton {
    param([string]$Text, [string]$AccentColor)

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Text
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 48)
    $button.ForeColor = [System.Drawing.Color]::White

    return $button
}
