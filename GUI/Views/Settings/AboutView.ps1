<#
.SYNOPSIS
    Strawberry Windows - About View.
    Application information, features, system details and version.
#>

function Show-AboutView {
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
    $title.Text = "About"
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(24, 20)
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
    $title.ForeColor = $colors.Text
    $title.BackColor = $colors.Background

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Learn more about Strawberry Windows."
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(24, 54)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Regular)
    $subtitle.ForeColor = $colors.TextSecondary
    $subtitle.BackColor = $colors.Background

    # App name + tagline card
    $cardW = $w - 72
    $appCard = New-Object System.Windows.Forms.Panel
    $appCard.Location = New-Object System.Drawing.Point(24, 96)
    $appCard.Size = New-Object System.Drawing.Size($cardW, 100)
    $appCard.BackColor = $colors.Surface
    $appCard.Padding = New-Object System.Windows.Forms.Padding(20, 16, 20, 16)

    $appCard.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    })

    $appName = New-Object System.Windows.Forms.Label
    $appName.Text = "Strawberry Windows"
    $appName.AutoSize = $true
    $appName.Location = New-Object System.Drawing.Point(0, 0)
    $appName.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $appName.ForeColor = $colors.Text
    $appName.BackColor = $colors.Surface

    $appTagline = New-Object System.Windows.Forms.Label
    $appTagline.Text = "Your Windows setup, organized."
    $appTagline.AutoSize = $true
    $appTagline.Location = New-Object System.Drawing.Point(0, 30)
    $appTagline.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Italic)
    $appTagline.ForeColor = $colors.TextSecondary
    $appTagline.BackColor = $colors.Surface

    $appDescW = $cardW - 40
    $appDesc = New-Object System.Windows.Forms.Label
    $appDesc.Text = "Strawberry Windows is a Windows configuration and application management utility designed to simplify computer setup, software installation and system personalization."
    $appDesc.AutoSize = $false
    $appDesc.Location = New-Object System.Drawing.Point(0, 54)
    $appDesc.Size = New-Object System.Drawing.Size($appDescW, 30)
    $appDesc.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $appDesc.ForeColor = $colors.TextSecondary
    $appDesc.BackColor = $colors.Surface

    $appCard.Controls.Add($appName)
    $appCard.Controls.Add($appTagline)
    $appCard.Controls.Add($appDesc)

    $scroll.Controls.Add($title)
    $scroll.Controls.Add($subtitle)
    $scroll.Controls.Add($appCard)

    # Helper to add a section
    $addSection = {
        param($y, $sectionTitle, $items)

        $st = New-Object System.Windows.Forms.Label
        $st.Text = $sectionTitle
        $st.AutoSize = $true
        $st.Location = New-Object System.Drawing.Point(24, $y)
        $st.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
        $st.ForeColor = $colors.Text
        $st.BackColor = $colors.Background

        $panelW = $w - 72
        $panelY = $y + 30
        $panel = New-Object System.Windows.Forms.Panel
        $panel.Location = New-Object System.Drawing.Point(24, $panelY)
        $panel.Size = New-Object System.Drawing.Size($panelW, 0)
        $panel.BackColor = $colors.Background

        $iy = 0
        foreach ($item in $items) {
            $ilW = $panelW - 16
            $il = New-Object System.Windows.Forms.Label
            $il.Text = $item
            $il.AutoSize = $false
            $il.Location = New-Object System.Drawing.Point(0, $iy)
            $il.Size = New-Object System.Drawing.Size($ilW, 30)
            $il.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
            $il.ForeColor = $colors.TextSecondary
            $il.BackColor = $colors.Background
            $panel.Controls.Add($il)
            $iy += 32
        }

        $panel.Size = New-Object System.Drawing.Size($panelW, $iy)

        $scroll.Controls.Add($st)
        $scroll.Controls.Add($panel)
        return $y + 30 + $iy + 24
    }

    $y = 224

    # Features
    $y = & $addSection $y "Features" @(
        "• Application installation and management."
        "• Predefined computer profiles."
        "• Windows theme customization."
        "• Wallpaper management."
        "• Activity and installation logs."
        "• Global Search."
    )

    # System Information
    $y = & $addSection $y "System Information" @(
        "Supported operating systems:  Windows 10 and Windows 11."
        "Runtime:                      Windows PowerShell 5.1 or newer."
        "Interface:                    Windows Forms."
        "Package management:           Windows Package Manager (WinGet)."
    )

    # Developer
    $y = & $addSection $y "Developer" @(
        "Božena Pavlović"
    )

    # Version Information card
    $verCard = New-Object System.Windows.Forms.Panel
    $verCard.Location = New-Object System.Drawing.Point(24, $y)
    $verCard.Size = New-Object System.Drawing.Size($cardW, 80)
    $verCard.BackColor = $colors.Surface
    $verCard.Padding = New-Object System.Windows.Forms.Padding(20, 16, 20, 16)

    $verCard.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    })

    $verTitle = New-Object System.Windows.Forms.Label
    $verTitle.Text = "Version Information"
    $verTitle.AutoSize = $true
    $verTitle.Location = New-Object System.Drawing.Point(0, 0)
    $verTitle.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $verTitle.ForeColor = $colors.Text
    $verTitle.BackColor = $colors.Surface

    $verApp = New-Object System.Windows.Forms.Label
    $verApp.Text = "Application Version:  1.0.0"
    $verApp.AutoSize = $true
    $verApp.Location = New-Object System.Drawing.Point(0, 26)
    $verApp.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $verApp.ForeColor = $colors.TextSecondary
    $verApp.BackColor = $colors.Surface

    $verProj = New-Object System.Windows.Forms.Label
    $verProj.Text = "Project:              Strawberry Windows"
    $verProj.AutoSize = $true
    $verProj.Location = New-Object System.Drawing.Point(0, 48)
    $verProj.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
    $verProj.ForeColor = $colors.TextSecondary
    $verProj.BackColor = $colors.Surface

    $verCard.Controls.Add($verTitle)
    $verCard.Controls.Add($verApp)
    $verCard.Controls.Add($verProj)

    $scroll.Controls.Add($verCard)
}
