<#
.SYNOPSIS
    Strawberry Windows - Wallpapers View.
#>

# Wallpaper selection view

function Show-WallpapersView {
    param($ContentPanel)

    $label = New-Object System.Windows.Forms.Label
    $label.Text = "Wallpapers"
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)

    $ContentPanel.Controls.Clear()
    $ContentPanel.Controls.Add($label)
}
