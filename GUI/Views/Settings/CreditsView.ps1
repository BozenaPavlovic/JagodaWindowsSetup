<#
.SYNOPSIS
    Strawberry Windows - Credits View.
    People, technologies and resources behind this project.
#>

function Show-CreditsView {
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
    $title.Text = "Credits"
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(24, 20)
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
    $title.ForeColor = $colors.Text
    $title.BackColor = $colors.Background

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Discover the technologies and resources behind this project."
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(24, 54)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Regular)
    $subtitle.ForeColor = $colors.TextSecondary
    $subtitle.BackColor = $colors.Background

    $scroll.Controls.Add($title)
    $scroll.Controls.Add($subtitle)

    # Developed by card
    $cardW = $w - 72
    $devCard = New-Object System.Windows.Forms.Panel
    $devCard.Location = New-Object System.Drawing.Point(24, 96)
    $devCard.Size = New-Object System.Drawing.Size($cardW, 60)
    $devCard.BackColor = $colors.Surface
    $devCard.Padding = New-Object System.Windows.Forms.Padding(20, 16, 20, 16)

    $devCard.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    })

    $devTitle = New-Object System.Windows.Forms.Label
    $devTitle.Text = "Developed by"
    $devTitle.AutoSize = $true
    $devTitle.Location = New-Object System.Drawing.Point(0, 0)
    $devTitle.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $devTitle.ForeColor = $colors.Text
    $devTitle.BackColor = $colors.Surface

    $devName = New-Object System.Windows.Forms.Label
    $devName.Text = "Božena Pavlović"
    $devName.AutoSize = $true
    $devName.Location = New-Object System.Drawing.Point(0, 26)
    $devName.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $devName.ForeColor = $colors.TextSecondary
    $devName.BackColor = $colors.Surface

    $devCard.Controls.Add($devTitle)
    $devCard.Controls.Add($devName)

    $scroll.Controls.Add($devCard)

    # Helper to add a section
    $addSection = {
        param($y, $sectionTitle)

        $st = New-Object System.Windows.Forms.Label
        $st.Text = $sectionTitle
        $st.AutoSize = $true
        $st.Location = New-Object System.Drawing.Point(24, $y)
        $st.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
        $st.ForeColor = $colors.Text
        $st.BackColor = $colors.Background

        $scroll.Controls.Add($st)
        return $y + 34
    }

    $y = 184

    # Technologies section
    $y = & $addSection $y "Technologies"

    $techTable = @(
        @{ Name = "PowerShell";        Desc = "Automation and application logic." },
        @{ Name = "Windows Forms";     Desc = "Desktop graphical user interface." },
        @{ Name = "WinGet";            Desc = "Application package management." },
        @{ Name = "Windows Registry";  Desc = "Windows configuration and personalization." },
        @{ Name = ".NET Framework";    Desc = "Desktop application framework." }
    )

    $rowW = $w - 72
    $rowX = 24
    $ty = 0
    foreach ($tech in $techTable) {
        $rowY = $y + $ty
        $row = New-Object System.Windows.Forms.Panel
        $row.Location = New-Object System.Drawing.Point($rowX, $rowY)
        $row.Size = New-Object System.Drawing.Size($rowW, 30)
        $row.BackColor = $colors.Background

        $name = New-Object System.Windows.Forms.Label
        $name.Text = $tech.Name
        $name.AutoSize = $true
        $name.Location = New-Object System.Drawing.Point(0, 4)
        $name.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
        $name.ForeColor = $colors.Text
        $name.BackColor = $colors.Background

        $desc = New-Object System.Windows.Forms.Label
        $desc.Text = $tech.Desc
        $desc.AutoSize = $true
        $desc.Location = New-Object System.Drawing.Point(150, 4)
        $desc.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
        $desc.ForeColor = $colors.TextSecondary
        $desc.BackColor = $colors.Background

        $row.Controls.Add($name)
        $row.Controls.Add($desc)
        $scroll.Controls.Add($row)
        $ty += 32
    }

    $y += $ty + 20

    # Official Documentation & Resources section
    $y = & $addSection $y "Official Documentation & Resources"

    $links = @(
        @{ Text = "PowerShell Documentation";       Url = "https://learn.microsoft.com/powershell/" },
        @{ Text = "Windows PowerShell 5.1";         Url = "https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_windows_powershell_5.1" },
        @{ Text = "Windows Package Manager (WinGet)"; Url = "https://learn.microsoft.com/en-us/windows/package-manager/winget/" },
        @{ Text = "Windows Forms Documentation";    Url = "https://learn.microsoft.com/en-us/dotnet/desktop/winforms/" },
        @{ Text = "Microsoft Software License Terms"; Url = "https://learn.microsoft.com/en-us/legal/information-protection/software-license-terms" }
    )

    $ly = 0
    foreach ($link in $links) {
        $llY = $y + $ly
        $ll = New-Object System.Windows.Forms.LinkLabel
        $ll.Text = $link.Text
        $ll.AutoSize = $true
        $ll.Location = New-Object System.Drawing.Point(24, $llY)
        $ll.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
        $ll.LinkColor = $colors.Accent
        $ll.ActiveLinkColor = $colors.AccentHover
        $ll.VisitedLinkColor = $colors.Accent
        $ll.Tag = $link.Url
        $ll.Cursor = [System.Windows.Forms.Cursors]::Hand
        $ll.add_Click({
            param($sender, $e)
            try { [System.Diagnostics.Process]::Start($sender.Tag) } catch { }
        })
        $scroll.Controls.Add($ll)
        $ly += 30
    }

    $y += $ly + 20

    # Design Resources section
    $y = & $addSection $y "Design Resources"

    $dr = New-Object System.Windows.Forms.Label
    $dr.Text = "Icon pack: include the original icon pack name and attribution."
    $dr.AutoSize = $false
    $dr.Location = New-Object System.Drawing.Point(24, $y)
    $dr.Size = New-Object System.Drawing.Size($rowW, 30)
    $dr.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $dr.ForeColor = $colors.TextSecondary
    $dr.BackColor = $colors.Background

    $dr2Y = $y + 30
    $dr2 = New-Object System.Windows.Forms.Label
    $dr2.Text = "Additional resources: list any external assets and libraries used."
    $dr2.AutoSize = $false
    $dr2.Location = New-Object System.Drawing.Point(24, $dr2Y)
    $dr2.Size = New-Object System.Drawing.Size($rowW, 30)
    $dr2.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $dr2.ForeColor = $colors.TextSecondary
    $dr2.BackColor = $colors.Background

    $scroll.Controls.Add($dr)
    $scroll.Controls.Add($dr2)
}
