<#
.SYNOPSIS
    Strawberry Windows - Terms of Use View.
    Important information about using this application.
#>

function Show-TermsOfUseView {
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
    $title.Text = "Terms of Use"
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(24, 20)
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
    $title.ForeColor = $colors.Text
    $title.BackColor = $colors.Background

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Review the terms and important usage information."
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(24, 54)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Regular)
    $subtitle.ForeColor = $colors.TextSecondary
    $subtitle.BackColor = $colors.Background

    $scroll.Controls.Add($title)
    $scroll.Controls.Add($subtitle)

    $bodyW = $w - 72

    # Helper to add a section with heading + body text
    $addSection = {
        param($y, $sectionTitle, $bodyText)

        $st = New-Object System.Windows.Forms.Label
        $st.Text = $sectionTitle
        $st.AutoSize = $true
        $st.Location = New-Object System.Drawing.Point(24, $y)
        $st.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
        $st.ForeColor = $colors.Text
        $st.BackColor = $colors.Background

        $bodyX = 24
        $bodyY = $y + 28
        $body = New-Object System.Windows.Forms.TextBox
        $body.Multiline = $true
        $body.ReadOnly = $true
        $body.BorderStyle = [System.Windows.Forms.BorderStyle]::None
        $body.BackColor = $colors.Background
        $body.Location = New-Object System.Drawing.Point($bodyX, $bodyY)
        $body.Size = New-Object System.Drawing.Size($bodyW, 0)
        $body.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
        $body.ForeColor = $colors.TextSecondary
        $body.Text = $bodyText

        $charsPerLine = [math]::Max(40, [int]($bodyW / 7))
        $lines = [math]::Ceiling($bodyText.Length / $charsPerLine)
        $body.Height = [math]::Max(20, ($lines * 18 + 8))

        $scroll.Controls.Add($st)
        $scroll.Controls.Add($body)
        return $y + 28 + $body.Height + 24
    }

    $y = 110

    # Disclaimer
    $y = & $addSection $y "Disclaimer" @"
Strawberry Windows is provided "as is", without warranties of any kind. The developer makes no guarantees regarding the availability, reliability or compatibility of every feature across all Windows configurations.
"@

    # System Modifications
    $y = & $addSection $y "System Modifications" @"
Some features modify Windows settings, registry entries, installed applications or system components. These operations may affect system behaviour. Users should review operations before proceeding.
"@

    # Data Backup
    $y = & $addSection $y "Data Backup" @"
Users are encouraged to create appropriate backups or restore points before performing significant system modifications.
"@

    # Third-Party Software
    $y = & $addSection $y "Third-Party Software" @"
Strawberry Windows may download or install third-party applications using external package managers and repositories. Those applications remain subject to their respective licenses, terms and privacy policies.
"@

    # External Services
    $y = & $addSection $y "External Services" @"
The application may access external websites and repositories to retrieve installation files and other resources. Their availability and content are outside the developer's control.
"@

    # Limitation of Liability
    $y = & $addSection $y "Limitation of Liability" @"
To the extent permitted by applicable law, the developer is not responsible for damage, data loss, software incompatibility or system issues resulting from the use or misuse of the application.
"@

    # Microsoft Trademark Notice
    $y = & $addSection $y "Microsoft Trademark Notice" @"
Strawberry Windows is an independent project and is not affiliated with, endorsed by or sponsored by Microsoft Corporation. Windows, PowerShell and WinGet are trademarks or products of their respective owners.
"@

    # Acceptance of Terms
    $y = & $addSection $y "Acceptance of Terms" @"
By using Strawberry Windows, users acknowledge that they have read and understood these terms.
"@

    # Note card
    $noteCard = New-Object System.Windows.Forms.Panel
    $noteCard.Location = New-Object System.Drawing.Point(24, $y)
    $noteCard.Size = New-Object System.Drawing.Size($bodyW, 66)
    $noteCard.BackColor = $colors.Surface
    $noteCard.Padding = New-Object System.Windows.Forms.Padding(16, 12, 16, 12)

    $noteCard.add_Paint({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    })

    $noteTitle = New-Object System.Windows.Forms.Label
    $noteTitle.Text = "Note"
    $noteTitle.AutoSize = $true
    $noteTitle.Location = New-Object System.Drawing.Point(0, 0)
    $noteTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $noteTitle.ForeColor = $colors.Text
    $noteTitle.BackColor = $colors.Surface

    $noteBodyW = $bodyW - 32
    $noteBody = New-Object System.Windows.Forms.Label
    $noteBody.Text = "This disclaimer is a project template, not legal advice. If you plan to distribute the application publicly, have the final terms reviewed by a lawyer. List only features and technologies that are actually implemented."
    $noteBody.AutoSize = $false
    $noteBody.Location = New-Object System.Drawing.Point(0, 22)
    $noteBody.Size = New-Object System.Drawing.Size($noteBodyW, 32)
    $noteBody.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)
    $noteBody.ForeColor = $colors.TextMuted
    $noteBody.BackColor = $colors.Surface

    $noteCard.Controls.Add($noteTitle)
    $noteCard.Controls.Add($noteBody)
    $scroll.Controls.Add($noteCard)
}
