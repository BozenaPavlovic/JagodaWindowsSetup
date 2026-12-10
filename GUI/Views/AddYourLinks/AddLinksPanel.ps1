<#
.SYNOPSIS
    Strawberry Windows - Add your link Panel.
    Built from the WinForms Designer template (PictureBox2, ProgressBar1,
    CheckBox1-3, TextBox1, Button2 "Save to List", Label1/2).
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Icons\DrawnIcons.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Buttons\ActionButton.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Inputs\TextField.ps1")

function Show-AddLinksPanel {
    param(
        [Parameter(Mandatory = $true)]
        $ContentPanel,
        [Parameter(Mandatory = $true)]
        $Colors,
        [Parameter(Mandatory = $true)]
        $FontSection,
        [Parameter(Mandatory = $true)]
        $FontBody
    )

    $ContentPanel.Controls.Clear()

    $addLinksPanel = New-Object System.Windows.Forms.Panel
    $addLinksPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $addLinksPanel.BackColor = [System.Drawing.Color]::Transparent
    $addLinksPanel.AutoScroll = $true

    # ------------------------------------------------------------------
    # Header
    # ------------------------------------------------------------------
    $headerPanel = New-Object System.Windows.Forms.Panel
    $headerPanel.Dock = [System.Windows.Forms.DockStyle]::Top
    $headerPanel.Height = 96
    $headerPanel.BackColor = [System.Drawing.Color]::Transparent

    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Name = "TitleLabel"
    $titleLabel.Text = "Add your link"
    $titleLabel.Font = $FontSection
    $titleLabel.ForeColor = $Colors.Text
    $titleLabel.BackColor = [System.Drawing.Color]::Transparent
    $titleLabel.AutoSize = $true
    $titleLabel.Location = New-Object System.Drawing.Point(0, 16)

    $descLabel = New-Object System.Windows.Forms.Label
    $descLabel.Name = "DescLabel"
    $descLabel.Text = "Enter a software directory link or installer URL to add it as a source."
    $descLabel.Font = $FontBody
    $descLabel.ForeColor = $Colors.TextSecondary
    $descLabel.BackColor = [System.Drawing.Color]::Transparent
    $descLabel.AutoSize = $false
    $descLabel.AutoEllipsis = $true
    $descLabel.Size = New-Object System.Drawing.Size(720, 20)
    $descLabel.Location = New-Object System.Drawing.Point(0, 56)

    $headerPanel.Controls.Add($titleLabel)
    $headerPanel.Controls.Add($descLabel)

    # ------------------------------------------------------------------
    # Link input: Label1 "Add your link:" + TextBox1 + Button2 "Save to List"
    # ------------------------------------------------------------------
    $linkSection = New-Object System.Windows.Forms.Panel
    $linkSection.Dock = [System.Windows.Forms.DockStyle]::Top
    $linkSection.Height = 64
    $linkSection.BackColor = [System.Drawing.Color]::Transparent
    $linkSection.Padding = New-Object System.Windows.Forms.Padding(0, 16, 0, 0)

    $linkLabel = New-Object System.Windows.Forms.Label
    $linkLabel.Name = "Label1"
    $linkLabel.Text = "Add your link:"
    $linkLabel.Font = $FontBody
    $linkLabel.ForeColor = $Colors.Text
    $linkLabel.BackColor = [System.Drawing.Color]::Transparent
    $linkLabel.AutoSize = $true
    $linkLabel.Location = New-Object System.Drawing.Point(0, 0)

    $linkTextBox = New-Object System.Windows.Forms.TextBox
    $linkTextBox.Name = "TextBox1"
    $linkTextBox.Text = ""
    $linkTextBox.Location = New-Object System.Drawing.Point(0, 20)
    $linkTextBox.Size = New-Object System.Drawing.Size(400, 22)
    $linkTextBox.Font = $FontBody
    $linkTextBox.BackColor = [System.Drawing.Color]::White

    $saveButton = New-ActionButton -Text "Save to List" -Kind Primary -Height 32 -Width 100
    $saveButton.Name = "Button2"
    $saveButton.Location = New-Object System.Drawing.Point(410, 16)
    $saveButton.Anchor = [System.Windows.Forms.AnchorStyles]::Top

    $linkSection.Controls.Add($linkLabel)
    $linkSection.Controls.Add($linkTextBox)
    $linkSection.Controls.Add($saveButton)

    # ------------------------------------------------------------------
    # Requirements: Label2 "Requairments" + CheckBox1/2/3
    # ------------------------------------------------------------------
    $reqSection = New-Object System.Windows.Forms.Panel
    $reqSection.Dock = [System.Windows.Forms.DockStyle]::Top
    $reqSection.Height = 92
    $reqSection.BackColor = [System.Drawing.Color]::Transparent
    $reqSection.Padding = New-Object System.Windows.Forms.Padding(0, 16, 0, 0)

    $reqLabel = New-Object System.Windows.Forms.Label
    $reqLabel.Name = "Label2"
    $reqLabel.Text = "Requairments"
    $reqLabel.Font = $FontBody
    $reqLabel.ForeColor = $Colors.Text
    $reqLabel.BackColor = [System.Drawing.Color]::Transparent
    $reqLabel.AutoSize = $true
    $reqLabel.Location = New-Object System.Drawing.Point(0, 0)

    $checkBox1 = New-Object System.Windows.Forms.CheckBox
    $checkBox1.Name = "CheckBox1"
    $checkBox1.Text = "CheckBox"
    $checkBox1.Location = New-Object System.Drawing.Point(0, 20)
    $checkBox1.Size = New-Object System.Drawing.Size(80, 17)
    $checkBox1.Font = $FontBody
    $checkBox1.BackColor = [System.Drawing.Color]::Transparent
    $checkBox1.ForeColor = $Colors.Text

    $checkBox2 = New-Object System.Windows.Forms.CheckBox
    $checkBox2.Name = "CheckBox2"
    $checkBox2.Text = "CheckBox"
    $checkBox2.Location = New-Object System.Drawing.Point(0, 40)
    $checkBox2.Size = New-Object System.Drawing.Size(80, 17)
    $checkBox2.Font = $FontBody
    $checkBox2.BackColor = [System.Drawing.Color]::Transparent
    $checkBox2.ForeColor = $Colors.Text

    $checkBox3 = New-Object System.Windows.Forms.CheckBox
    $checkBox3.Name = "CheckBox3"
    $checkBox3.Text = "CheckBox"
    $checkBox3.Location = New-Object System.Drawing.Point(0, 60)
    $checkBox3.Size = New-Object System.Drawing.Size(80, 17)
    $checkBox3.Font = $FontBody
    $checkBox3.BackColor = [System.Drawing.Color]::Transparent
    $checkBox3.ForeColor = $Colors.Text

    $reqSection.Controls.Add($reqLabel)
    $reqSection.Controls.Add($checkBox1)
    $reqSection.Controls.Add($checkBox2)
    $reqSection.Controls.Add($checkBox3)

    # ------------------------------------------------------------------
    # Progress: ProgressBar1 + PictureBox2
    # ------------------------------------------------------------------
    $progressSection = New-Object System.Windows.Forms.Panel
    $progressSection.Dock = [System.Windows.Forms.DockStyle]::Top
    $progressSection.Height = 160
    $progressSection.BackColor = [System.Drawing.Color]::Transparent
    $progressSection.Padding = New-Object System.Windows.Forms.Padding(0, 16, 0, 0)

    $progressBar = New-Object System.Windows.Forms.ProgressBar
    $progressBar.Name = "ProgressBar1"
    $progressBar.Location = New-Object System.Drawing.Point(0, 0)
    $progressBar.Size = New-Object System.Drawing.Size(300, 22)
    $progressBar.Font = $FontBody
    $progressBar.BackColor = [System.Drawing.Color]::White

    $pictureBox = New-Object System.Windows.Forms.PictureBox
    $pictureBox.Name = "PictureBox2"
    $pictureBox.Text = ""
    $pictureBox.Location = New-Object System.Drawing.Point(0, 32)
    $pictureBox.Size = New-Object System.Drawing.Size(213, 133)
    $pictureBox.Font = $FontBody
    $pictureBox.BackColor = [System.Drawing.Color]::White
    $pictureBox.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::CenterImage
    $pictureBox.Image = New-DrawnIconBitmap -Name "link" -Size 40 -Color $Colors.TextMuted

    $progressSection.Controls.Add($progressBar)
    $progressSection.Controls.Add($pictureBox)

    # ------------------------------------------------------------------
    # Wire actions
    # ------------------------------------------------------------------
    $saveButton.add_Click({
        $linkUrl = $linkTextBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($linkUrl)) {
            [System.Windows.Forms.MessageBox]::Show("Please enter a link.", "Add your link", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
            return
        }
        $progressBar.Value = 50
        $pictureBox.Image = New-DrawnIconBitmap -Name "link" -Size 40 -Color $Colors.Text
    })

    # ------------------------------------------------------------------
    # Assemble
    # ------------------------------------------------------------------
    $addLinksPanel.Controls.Add($headerPanel)
    $addLinksPanel.Controls.Add($linkSection)
    $addLinksPanel.Controls.Add($reqSection)
    $addLinksPanel.Controls.Add($progressSection)

    $ContentPanel.Controls.Add($addLinksPanel)
}
