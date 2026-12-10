<#
.SYNOPSIS
    Strawberry Windows - Empty State Component.
    Reusable empty-state panel with icon, title, description, and optional action button.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Icons\DrawnIcons.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Buttons\ActionButton.ps1")

function New-EmptyState {
    param(
        [Parameter(Mandatory = $true)]
        [string]$IconName,
        [Parameter(Mandatory = $true)]
        [string]$Title,
        [Parameter(Mandatory = $true)]
        [string]$Description,
        [string]$ButtonText,
        [scriptblock]$OnButtonClick,
        [System.Drawing.Font]$FontSection,
        [System.Drawing.Font]$FontBody,
        [psobject]$Colors
    )

    $colors = if ($Colors) { $Colors } else { Get-ApplicationThemeColors }
    $fontSection = if ($FontSection) { $FontSection } else { New-Object System.Drawing.Font("Segoe UI", 19, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point) }
    $fontBody = if ($FontBody) { $FontBody } else { New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point) }

    $panel = New-Object System.Windows.Forms.Panel
    $panel.BackColor = [System.Drawing.Color]::Transparent

    $content = New-Object System.Windows.Forms.Panel
    $content.BackColor = [System.Drawing.Color]::Transparent

    $iconBox = New-Object System.Windows.Forms.PictureBox
    $iconBox.Size = New-Object System.Drawing.Size(48, 48)
    $iconBox.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::CenterImage
    $iconBox.Image = New-DrawnIconBitmap -Name $IconName -Size 40 -Color $colors.TextMuted
    $iconBox.Location = New-Object System.Drawing.Point(0, 0)

    $emptyTitle = New-Object System.Windows.Forms.Label
    $emptyTitle.Text = $Title
    $emptyTitle.Font = $fontSection
    $emptyTitle.ForeColor = $colors.Text
    $emptyTitle.BackColor = [System.Drawing.Color]::Transparent
    $emptyTitle.AutoSize = $true
    $emptyTitle.Location = New-Object System.Drawing.Point(0, 64)

    $emptyDesc = New-Object System.Windows.Forms.Label
    $emptyDesc.Text = $Description
    $emptyDesc.Font = $fontBody
    $emptyDesc.ForeColor = $colors.TextSecondary
    $emptyDesc.BackColor = [System.Drawing.Color]::Transparent
    $emptyDesc.AutoSize = $false
    $emptyDesc.AutoEllipsis = $true
    $emptyDesc.Size = New-Object System.Drawing.Size(560, 20)
    $emptyDesc.Location = New-Object System.Drawing.Point(0, 98)

    $content.Controls.Add($iconBox)
    $content.Controls.Add($emptyTitle)
    $content.Controls.Add($emptyDesc)

    $emptyButton = $null
    if ($ButtonText) {
        $emptyButton = New-ActionButton -Text $ButtonText -Kind Primary -Height 40 -Width 220
        $emptyButton.Location = New-Object System.Drawing.Point(0, 136)
        $emptyButton.add_Click({ if ($OnButtonClick) { & $OnButtonClick } })
        $content.Controls.Add($emptyButton)
    }

    $contentHeight = 184
    if ($emptyButton) { $contentHeight = 190 }

    $updateEmptyLayout = {
        $client = $panel.ClientSize
        $y = [int](($client.Height - $contentHeight) / 2)
        if ($y -lt 16) { $y = 16 }
        $x = [int](($client.Width - 560) / 2)
        if ($x -lt 0) { $x = 16 }
        $iconBox.Left = $x
        $iconBox.Top = $y
        $emptyTitle.Left = $x
        $emptyDesc.Left = $x
        $emptyTitle.Top = $y + 48
        $emptyDesc.Top = $y + 48 + 30
        if ($emptyButton) {
            $emptyButton.Left = [int](($client.Width - $emptyButton.Width) / 2)
            $emptyButton.Top = $y + 48 + 30 + 26
        }
        $content.Location = New-Object System.Drawing.Point(0, 0)
    }

    $panel.add_Layout({ & $updateEmptyLayout })
    $panel.add_Resize({ & $updateEmptyLayout })

    $panel.Controls.Add($content)
    return $panel
}
