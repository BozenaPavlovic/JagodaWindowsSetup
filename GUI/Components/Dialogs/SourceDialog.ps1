<#
.SYNOPSIS
    Strawberry Windows - Source Dialog.
    Themed add/edit software source dialog.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\Inputs\TextField.ps1")
. (Join-Path $PSScriptRoot "..\Buttons\ActionButton.ps1")

function Show-SourceDialog {
    param(
        [System.Windows.Forms.Form]$Owner,
        [psobject]$Source
    )

    $colors = Get-ApplicationThemeColors
    $isEdit = $null -ne $Source

    $form = New-Object System.Windows.Forms.Form
    $form.Text = if ($isEdit) { "Edit software source" } else { "Add software source" }
    $form.Size = New-Object System.Drawing.Size(620, 460)
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterParent
    $form.Owner = $Owner
    $form.BackColor = $colors.Background
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.MaximizeBox = $false
    $form.MinimizeBox = $false
    $form.Tag = @{ Result = $null }

    # Header
    $header = New-Object System.Windows.Forms.Panel
    $header.Dock = [System.Windows.Forms.DockStyle]::Top
    $header.Height = 100
    $header.BackColor = [System.Drawing.Color]::Transparent

    $title = New-Object System.Windows.Forms.Label
    $title.Text = if ($isEdit) { "Edit software source" } else { "Add software source" }
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
    $title.ForeColor = $colors.Text
    $title.BackColor = [System.Drawing.Color]::Transparent
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(28, 18)

    $desc = New-Object System.Windows.Forms.Label
    $desc.Text = "Connect a compatible software directory."
    $desc.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $desc.ForeColor = $colors.TextSecondary
    $desc.BackColor = [System.Drawing.Color]::Transparent
    $desc.AutoSize = $false
    $desc.Size = New-Object System.Drawing.Size(540, 20)
    $desc.Location = New-Object System.Drawing.Point(28, 54)

    $header.Controls.Add($title)
    $header.Controls.Add($desc)

    # Content
    $content = New-Object System.Windows.Forms.Panel
    $content.Dock = [System.Windows.Forms.DockStyle]::Fill
    $content.BackColor = [System.Drawing.Color]::Transparent
    $content.Padding = New-Object System.Windows.Forms.Padding(28)

    $nameLabel = New-Object System.Windows.Forms.Label
    $nameLabel.Text = "Source name"
    $nameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $nameLabel.ForeColor = $colors.Text
    $nameLabel.BackColor = [System.Drawing.Color]::Transparent
    $nameLabel.AutoSize = $true
    $nameLabel.Location = New-Object System.Drawing.Point(0, 20)

    $nameField = New-TextField -Placeholder "e.g. Company Software" -Text $Source.Name -Width 540
    $nameField.Location = New-Object System.Drawing.Point(0, 48)

    $nameError = New-Object System.Windows.Forms.Label
    $nameError.Text = "Source name is required."
    $nameError.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $nameError.ForeColor = $colors.Error
    $nameError.BackColor = [System.Drawing.Color]::Transparent
    $nameError.AutoSize = $true
    $nameError.Location = New-Object System.Drawing.Point(0, 96)
    $nameError.Visible = $false

    $urlLabel = New-Object System.Windows.Forms.Label
    $urlLabel.Text = "Directory URL"
    $urlLabel.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $urlLabel.ForeColor = $colors.Text
    $urlLabel.BackColor = [System.Drawing.Color]::Transparent
    $urlLabel.AutoSize = $true
    $urlLabel.Location = New-Object System.Drawing.Point(0, 130)

    $urlField = New-TextField -Placeholder "https://example.com/software/" -Text $Source.Url -Width 540
    $urlField.Location = New-Object System.Drawing.Point(0, 158)

    $urlError = New-Object System.Windows.Forms.Label
    $urlError.Text = "Enter a valid HTTP or HTTPS URL."
    $urlError.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $urlError.ForeColor = $colors.Error
    $urlError.BackColor = [System.Drawing.Color]::Transparent
    $urlError.AutoSize = $true
    $urlError.Location = New-Object System.Drawing.Point(0, 206)
    $urlError.Visible = $false

    $content.Controls.Add($nameLabel)
    $content.Controls.Add($nameField)
    $content.Controls.Add($nameError)
    $content.Controls.Add($urlLabel)
    $content.Controls.Add($urlField)
    $content.Controls.Add($urlError)

    # Actions
    $actions = New-Object System.Windows.Forms.Panel
    $actions.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $actions.Height = 76
    $actions.BackColor = [System.Drawing.Color]::Transparent
    $actions.Padding = New-Object System.Windows.Forms.Padding(28, 16, 28, 16)

    $cancelBtn = New-ActionButton -Text "Cancel" -Kind Secondary -Height 40 -Width 104
    $cancelBtn.Location = New-Object System.Drawing.Point(28, 16)
    $cancelBtn.add_Click({ $form.DialogResult = [System.Windows.Forms.DialogResult]::Cancel })

    $saveBtn = New-ActionButton -Text "Save source" -Kind Primary -Height 40 -Width 120
    $saveBtn.Location = New-Object System.Drawing.Point($actions.ClientSize.Width - 28 - 120, 16)
    $saveBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right

    $actions.Controls.Add($cancelBtn)
    $actions.Controls.Add($saveBtn)

    $form.Controls.Add($content)
    $form.Controls.Add($actions)
    $form.Controls.Add($header)

    $saveBtn.add_Click({
        $nameError.Visible = $false
        $urlError.Visible = $false

        $name = $nameField.GetValue()
        $url = $urlField.GetValue()

        if ([string]::IsNullOrWhiteSpace($name)) {
            $nameError.Visible = $true
            $nameField.Tag.TextBox.Focus()
            return
        }

        $uri = $null
        $urlValid = [System.Uri]::TryCreate($url, [System.UriKind]::Absolute, [ref]$uri) -and
            ($uri.Scheme -eq "http" -or $uri.Scheme -eq "https")
        if (-not $urlValid) {
            $urlError.Visible = $true
            $urlField.Tag.TextBox.Focus()
            return
        }

        if (-not $isEdit) {
            $sources = Get-GuiCustomLinkSources
            foreach ($s in $sources) {
                if ($s.Url -eq $url) {
                    $urlError.Text = "A source with this URL already exists."
                    $urlError.Visible = $true
                    $urlField.Tag.TextBox.Focus()
                    return
                }
            }
        }

        try {
            if ($isEdit) {
                $r = Update-GuiCustomLinkSource -Id $Source.Id -Name $name -Url $url
            } else {
                $r = Add-GuiCustomLinkSource -Name $name -Url $url -Enabled $true
            }
            if (-not $r.Success) {
                $urlError.Text = $r.ErrorMessage
                $urlError.Visible = $true
                $urlField.Tag.TextBox.Focus()
                return
            }
        } catch {
            $urlError.Text = $_.Exception.Message
            $urlError.Visible = $true
            $urlField.Tag.TextBox.Focus()
            return
        }

        $form.Tag.Result = @{ Name = $name; Url = $url }
        $form.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $form.Close()
    })

    $null = $form.ShowDialog()
    return $form.Tag.Result
}
