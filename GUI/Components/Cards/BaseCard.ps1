<#
.SYNOPSIS
    Strawberry Windows - Base Card.
    Reusable card layout.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Reusable card layout

function New-BaseCard {
    param([string]$Title)

    $card = New-Object System.Windows.Forms.Panel
    $card.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $card.BackColor = [System.Drawing.Color]::White

    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Text = $Title
    $titleLabel.AutoSize = $true
    $titleLabel.Location = New-Object System.Drawing.Point(10, 10)
    $titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)

    $card.Controls.Add($titleLabel)

    return $card
}
