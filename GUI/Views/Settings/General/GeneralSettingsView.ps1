<#
.SYNOPSIS
    Strawberry Windows - General Settings View.
    Application preferences and behaviour presented as settings cards.
#>

function Show-GeneralSettingsView {
    param($ContentPanel)

    $colors = Get-ApplicationThemeColors

    $ContentPanel.Controls.Clear()

    $w = $ContentPanel.ClientSize.Width

    # Scrollable container
    $scroll = New-Object System.Windows.Forms.Panel
    $scroll.Dock = [System.Windows.Forms.DockStyle]::Fill
    $scroll.AutoScroll = $true
    $scroll.BackColor = $colors.Background

    $ContentPanel.Controls.Add($scroll)

    # Header
    $title = New-Object System.Windows.Forms.Label
    $title.Text = "General"
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(24, 20)
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
    $title.ForeColor = $colors.Text
    $title.BackColor = $colors.Background

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Manage your application preferences."
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(24, 54)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Regular)
    $subtitle.ForeColor = $colors.TextSecondary
    $subtitle.BackColor = $colors.Background

    $scroll.Controls.Add($title)
    $scroll.Controls.Add($subtitle)

    # Cards container
    $cardsW = $w - 72
    $cards = New-Object System.Windows.Forms.Panel
    $cards.Location = New-Object System.Drawing.Point(24, 102)
    $cards.Size = New-Object System.Drawing.Size($cardsW, 620)
    $cards.BackColor = $colors.Background

    # Helper to add a settings card
    $addCard = {
        param($y, $titleText, $descText, $actionText = $null, $actionTag = $null)

        $cardW = $cardsW - 24
        $card = New-Object System.Windows.Forms.Panel
        $card.Location = New-Object System.Drawing.Point(0, $y)
        $card.Size = New-Object System.Drawing.Size($cardW, 84)
        $card.BackColor = $colors.Surface
        $card.Padding = New-Object System.Windows.Forms.Padding(16, 12, 16, 12)

        $card.add_Paint({
            param($sender, $e)
            $g = $e.Graphics
            $pen = New-Object System.Drawing.Pen($colors.Border, 1)
            $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
            $pen.Dispose()
        })

        $ct = New-Object System.Windows.Forms.Label
        $ct.Text = $titleText
        $ct.AutoSize = $true
        $ct.Location = New-Object System.Drawing.Point(0, 0)
        $ct.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
        $ct.ForeColor = $colors.Text
        $ct.BackColor = $colors.Surface

        $cdW = $cardW - 200
        $cd = New-Object System.Windows.Forms.Label
        $cd.Text = $descText
        $cd.AutoSize = $false
        $cd.Location = New-Object System.Drawing.Point(0, 26)
        $cd.Size = New-Object System.Drawing.Size($cdW, 40)
        $cd.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
        $cd.ForeColor = $colors.TextSecondary
        $cd.BackColor = $colors.Surface

        $card.Controls.Add($ct)
        $card.Controls.Add($cd)

        if ($actionText) {
            $btnX = $cardW - 110
            $btn = New-Object System.Windows.Forms.Button
            $btn.Text = $actionText
            $btn.AutoSize = $true
            $btn.Location = New-Object System.Drawing.Point($btnX, 24)
            $btn.Size = New-Object System.Drawing.Size(90, 30)
            $btn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)
            $btn.BackColor = $colors.Accent
            $btn.ForeColor = $colors.TextOnAccent
            $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
            $btn.FlatAppearance.BorderSize = 0
            $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
            $btn.Tag = $actionTag
            $btn.add_Click({
                param($sender, $e)
                $tag = $sender.Tag
                if ($tag -eq "RestoreDefaults") {
                    $confirm = [System.Windows.Forms.MessageBox]::Show(
                        "Are you sure you want to restore all preferences to their default values?",
                        "Restore Defaults",
                        [System.Windows.Forms.MessageBoxButtons]::YesNo,
                        [System.Windows.Forms.MessageBoxIcon]::Question
                    )
                    if ($confirm -eq [System.Windows.Forms.DialogResult]::Yes) {
                        & $script:SET_LoadPanel "General"
                    }
                }
            })
            $card.Controls.Add($btn)
        }

        $cards.Controls.Add($card)
        return $y + 96
    }

    $y = 0
    $y = & $addCard $y "Appearance" "Customize the look and feel of Strawberry Windows." $null $null
    $y = & $addCard $y "Application Theme" "Choose between Light, Dark or System appearance." $null $null
    $y = & $addCard $y "Accent Color" "Personalize the application with your preferred accent color." $null $null
    $y = & $addCard $y "Language" "Select the language used throughout the application." $null $null
    $y = & $addCard $y "Launch on Startup" "Automatically launch the application when you sign in to Windows." $null $null
    $y = & $addCard $y "Confirm Before Uninstalling" "Ask for confirmation before removing an application." $null $null

    # Restore Defaults card
    $restoreW = $cardsW - 24
    $restore = New-Object System.Windows.Forms.Panel
    $restore.Location = New-Object System.Drawing.Point(0, $y)
    $restore.Size = New-Object System.Drawing.Size($restoreW, 84)
    $restore.BackColor = $colors.Surface
    $restore.Padding = New-Object System.Windows.Forms.Padding(16, 12, 16, 12)

    $restore.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    })

    $rt = New-Object System.Windows.Forms.Label
    $rt.Text = "Restore Defaults"
    $rt.AutoSize = $true
    $rt.Location = New-Object System.Drawing.Point(0, 0)
    $rt.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $rt.ForeColor = $colors.Text
    $rt.BackColor = $colors.Surface

    $rdW = $restoreW - 200
    $rd = New-Object System.Windows.Forms.Label
    $rd.Text = "Reset application preferences to their default values."
    $rd.AutoSize = $false
    $rd.Location = New-Object System.Drawing.Point(0, 26)
    $rd.Size = New-Object System.Drawing.Size($rdW, 40)
    $rd.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $rd.ForeColor = $colors.TextSecondary
    $rd.BackColor = $colors.Surface

    $rbtnX = $restoreW - 110
    $rbtn = New-Object System.Windows.Forms.Button
    $rbtn.Text = "Restore"
    $rbtn.AutoSize = $true
    $rbtn.Location = New-Object System.Drawing.Point($rbtnX, 24)
    $rbtn.Size = New-Object System.Drawing.Size(90, 30)
    $rbtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)
    $rbtn.BackColor = $colors.Error
    $rbtn.ForeColor = [System.Drawing.Color]::White
    $rbtn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $rbtn.FlatAppearance.BorderSize = 0
    $rbtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $rbtn.add_Click({
        param($sender, $e)
        $confirm = [System.Windows.Forms.MessageBox]::Show(
            "Are you sure you want to restore all preferences to their default values?",
            "Restore Defaults",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question
        )
        if ($confirm -eq [System.Windows.Forms.DialogResult]::Yes) {
            & $script:SET_LoadPanel "General"
        }
    })

    $restore.Controls.Add($rt)
    $restore.Controls.Add($rd)
    $restore.Controls.Add($rbtn)
    $cards.Controls.Add($restore)

    $scroll.Controls.Add($cards)
}
