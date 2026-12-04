<#
.SYNOPSIS
    Strawberry Windows - Home View.
    A clean, intentional dashboard: welcome heading, supporting text and a
    small set of section cards (no invented statistics).
#>

# Home dashboard

function New-HomeCard {
    param(
        [string]$Title,
        [string]$Description,
        [System.Drawing.Color]$CardColor,
        [System.Drawing.Color]$BorderColor,
        [System.Drawing.Color]$TitleColor,
        [System.Drawing.Color]$TextColor
    )

    $card = New-Object System.Windows.Forms.Panel
    $card.Size = New-Object System.Drawing.Size(320, 132)
    $card.BackColor = $CardColor
    $card.Padding = New-Object System.Windows.Forms.Padding(18)
    $card.Margin = New-Object System.Windows.Forms.Padding(0)

    $card.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($sender.Tag.Border, 1)
        $g.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
        $pen.Dispose()
    }).GetNewClosure())
    $card.Tag = @{ Border = $BorderColor }

    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Text = $Title
    $titleLabel.AutoSize = $false
    $titleLabel.Dock = [System.Windows.Forms.DockStyle]::Top
    $titleLabel.Height = 30
    $titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
    $titleLabel.ForeColor = $TitleColor
    $titleLabel.BackColor = [System.Drawing.Color]::Transparent
    $titleLabel.TextAlign = [System.Drawing.ContentAlignment]::TopLeft

    $descLabel = New-Object System.Windows.Forms.Label
    $descLabel.Text = $Description
    $descLabel.AutoSize = $false
    $descLabel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $descLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $descLabel.ForeColor = $TextColor
    $descLabel.BackColor = [System.Drawing.Color]::Transparent
    $descLabel.TextAlign = [System.Drawing.ContentAlignment]::TopLeft

    $card.Controls.Add($descLabel)
    $card.Controls.Add($titleLabel)
    return $card
}

function Show-HomeView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()

    $bg     = [System.Drawing.Color]::FromArgb(250, 250, 250)
    $card   = [System.Drawing.Color]::FromArgb(255, 255, 255)
    $border = [System.Drawing.Color]::FromArgb(228, 228, 232)
    $text   = [System.Drawing.Color]::FromArgb(32, 32, 36)
    $subtle = [System.Drawing.Color]::FromArgb(120, 120, 130)

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $bg
    $root.Padding = New-Object System.Windows.Forms.Padding(28)
    $root.AutoScroll = $true

    # Heading
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = "Welcome to Strawberry Windows"
    $heading.AutoSize = $true
    $heading.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
    $heading.ForeColor = $text
    $heading.BackColor = [System.Drawing.Color]::Transparent
    $heading.Location = New-Object System.Drawing.Point(28, 24)

    # Supporting text
    $sub = New-Object System.Windows.Forms.Label
    $sub.Text = "Manage applications, profiles, wallpapers and updates in one place."
    $sub.AutoSize = $true
    $sub.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    $sub.ForeColor = $subtle
    $sub.BackColor = [System.Drawing.Color]::Transparent
    $sub.Location = New-Object System.Drawing.Point(30, 66)

    # Cards (2 columns, symmetrical)
    $cards = New-Object System.Windows.Forms.TableLayoutPanel
    $cards.AutoSize = $true
    $cards.ColumnCount = 2
    $cards.RowCount = 2
    $cards.Location = New-Object System.Drawing.Point(28, 110)
    $cards.Padding = New-Object System.Windows.Forms.Padding(0)
    $cards.Margin = New-Object System.Windows.Forms.Padding(0)
    [void]$cards.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 320)))
    [void]$cards.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 320)))
    [void]$cards.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute, 132)))
    [void]$cards.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute, 132)))

    $defs = @(
        @{ T = "Apps"; D = "Install, update and remove applications." },
        @{ T = "Profiles"; D = "Create and switch between setup profiles." },
        @{ T = "Wallpapers"; D = "Browse and apply desktop wallpapers." },
        @{ T = "Updates"; D = "Keep installed applications up to date." }
    )

    $row = 0; $col = 0
    foreach ($d in $defs) {
        $c = New-HomeCard -Title $d.T -Description $d.D -CardColor $card -BorderColor $border -TitleColor $text -TextColor $subtle
        $c.Margin = New-Object System.Windows.Forms.Padding(0, 0, 16, 16)
        [void]$cards.Controls.Add($c, $col, $row)
        $col++
        if ($col -ge 2) { $col = 0; $row++ }
    }

    $root.Controls.Add($cards)
    $root.Controls.Add($sub)
    $root.Controls.Add($heading)

    $ContentPanel.Controls.Add($root)
}