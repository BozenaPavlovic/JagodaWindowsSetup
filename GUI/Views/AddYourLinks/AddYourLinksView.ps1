function Show-AddYourLinksView {
    param($ContentPanel)
    $ContentPanel.Controls.Clear()
    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = [System.Drawing.Color]::FromArgb(250,250,250)
    $root.Padding = New-Object System.Windows.Forms.Padding(20)

    $title = New-Object System.Windows.Forms.Label
    $title.Text = "Add your Links"
    $title.Font = New-Object System.Drawing.Font("Segoe UI",18,[System.Drawing.FontStyle]::Bold)
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(20,20)
    $root.Controls.Add($title)

    $desc = New-Object System.Windows.Forms.Label
    $desc.Text = "Add websites that provide software installer listings. JagodaWindowsSetup can discover EXE and MSI installers from compatible directory listings."
    $desc.AutoSize = $false
    $desc.Size = New-Object System.Drawing.Size(700,40)
    $desc.Location = New-Object System.Drawing.Point(20,55)
    $root.Controls.Add($desc)

    $addBtn = New-Object System.Windows.Forms.Button
    $addBtn.Text = "Add Link"
    $addBtn.Location = New-Object System.Drawing.Point(20,105)
    $addBtn.Size = New-Object System.Drawing.Size(100,30)
    $root.Controls.Add($addBtn)

    $refreshBtn = New-Object System.Windows.Forms.Button
    $refreshBtn.Text = "Refresh All"
    $refreshBtn.Location = New-Object System.Drawing.Point(130,105)
    $editBtn = New-Object System.Windows.Forms.Button; $editBtn.Text="Edit"; $editBtn.Location=New-Object System.Drawing.Point(240,105); $editBtn.Size=New-Object System.Drawing.Size(80,30); $root.Controls.Add($editBtn)
    $installBtn = New-Object System.Windows.Forms.Button; $installBtn.Text="Install Selected"; $installBtn.Location=New-Object System.Drawing.Point(330,105); $installBtn.Size=New-Object System.Drawing.Size(120,30); $root.Controls.Add($installBtn)
    $refreshBtn.Size = New-Object System.Drawing.Size(100,30)
    $root.Controls.Add($refreshBtn)

    $sourcesLabel = New-Object System.Windows.Forms.Label
    $sourcesLabel.Text = "Saved sources:"
    $sourcesLabel.Location = New-Object System.Drawing.Point(20,150)
    $sourcesLabel.AutoSize = $true
    $root.Controls.Add($sourcesLabel)

    $sourcesList = New-Object System.Windows.Forms.ListBox
    $sourcesList.Location = New-Object System.Drawing.Point(20,175)
    $sourcesList.Size = New-Object System.Drawing.Size(760,120)
    $root.Controls.Add($sourcesList)

    $appsLabel = New-Object System.Windows.Forms.Label
    $appsLabel.Text = "Discovered applications:"
    $appsLabel.Location = New-Object System.Drawing.Point(20,310)
    $appsLabel.AutoSize = $true
    $root.Controls.Add($appsLabel)

    $appsList = New-Object System.Windows.Forms.ListBox
    $appsList.Location = New-Object System.Drawing.Point(20,335)
    $appsList.Size = New-Object System.Drawing.Size(760,200)
    $root.Controls.Add($appsList)

    $emptySources = New-Object System.Windows.Forms.Label
    $emptySources.Text = "No custom links added yet. Add a directory listing URL to discover software installers."
    $emptySources.Location = New-Object System.Drawing.Point(20,175)
    $emptySources.AutoSize = $true
    $emptySources.Visible = $false
    $root.Controls.Add($emptySources)

    $emptyApps = New-Object System.Windows.Forms.Label
    $emptyApps.Text = "No applications discovered. Add a source and refresh it to find installers."
    $emptyApps.Location = New-Object System.Drawing.Point(20,335)
    $emptyApps.AutoSize = $true
    $emptyApps.Visible = $false
    $root.Controls.Add($emptyApps)

    function ReloadSources {
        $sourcesList.Items.Clear()
        $res = Get-GuiCustomLinkSources
        if ($res.Success) {
            foreach ($s in $res.Sources) {
                [void]$sourcesList.Items.Add("$($s.Name) - $($s.Url) [$($s.Enabled)]")
            }
            $emptySources.Visible = ($res.Sources.Count -eq 0)
        }
    }
    function ReloadApps {
        $appsList.Items.Clear()
        $res = Get-GuiCustomLinkSourceApplications
        if ($res.Success) {
            foreach ($a in $res.Applications) {
                [void]$appsList.Items.Add("$($a.Name) ($($a.FileName)) - $($a.SourceName) [$($a.InstallerType)]")
            }
            $emptyApps.Visible = ($res.Applications.Count -eq 0)
        }
    }

    $addBtn.Add_Click({
        $dlg = New-Object System.Windows.Forms.Form
        $dlg.Text = "Add Link"
        $dlg.Size = New-Object System.Drawing.Size(420,200)
        $nameLbl = New-Object System.Windows.Forms.Label; $nameLbl.Text="Name"; $nameLbl.Location=New-Object System.Drawing.Point(10,15); $dlg.Controls.Add($nameLbl)
        $nameTxt = New-Object System.Windows.Forms.TextBox; $nameTxt.Location=New-Object System.Drawing.Point(10,35); $nameTxt.Size=New-Object System.Drawing.Size(380,24); $dlg.Controls.Add($nameTxt)
        $urlLbl = New-Object System.Windows.Forms.Label; $urlLbl.Text="URL"; $urlLbl.Location=New-Object System.Drawing.Point(10,65); $dlg.Controls.Add($urlLbl)
        $urlTxt = New-Object System.Windows.Forms.TextBox; $urlTxt.Location=New-Object System.Drawing.Point(10,85); $urlTxt.Size=New-Object System.Drawing.Size(380,24); $dlg.Controls.Add($urlTxt)
        $saveBtn = New-Object System.Windows.Forms.Button; $saveBtn.Text="Save"; $saveBtn.Location=New-Object System.Drawing.Point(230,125); $dlg.Controls.Add($saveBtn)
        $cancelBtn = New-Object System.Windows.Forms.Button; $cancelBtn.Text="Cancel"; $cancelBtn.Location=New-Object System.Drawing.Point(310,125); $dlg.Controls.Add($cancelBtn)
        $cancelBtn.Add_Click({ $dlg.Close() })
        $saveBtn.Add_Click({
            $r = Add-GuiCustomLinkSource -Name $nameTxt.Text -Url $urlTxt.Text
            if ($r.Success) { $dlg.Close(); ReloadSources } else { [System.Windows.Forms.MessageBox]::Show($r.ErrorMessage) | Out-Null }
        })
        [void]$dlg.ShowDialog()
    })

    $refreshBtn.Add_Click({
        $refreshBtn.Enabled = $false
        $r = Refresh-GuiCustomLinkSourceApplications
        ReloadSources
        ReloadApps
        $refreshBtn.Enabled = $true
        if (-not $r.Success) { [System.Windows.Forms.MessageBox]::Show("Some sources failed: $($r.ErrorMessage)") | Out-Null }
    })

    ReloadSources
    ReloadApps

    $ContentPanel.Controls.Add($root)
}
