Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function New-GlobalSearchDropdown {
    param(
        [scriptblock]$OnResultSelected
    )

    $panel = New-Object System.Windows.Forms.Panel
    $panel.Visible = $false
    $panel.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $panel.BackColor = [System.Drawing.Color]::White
    $panel.Width = 300
    $panel.Height = 200
    $panel.AutoScroll = $true

    $listBox = New-Object System.Windows.Forms.ListBox
    $listBox.Dock = [System.Windows.Forms.DockStyle]::Fill
    $listBox.DisplayMember = "Title"
    $panel.Controls.Add($listBox)

        $panel.Tag = @{
        ListBox = $listBox
        Results = @()
        OnResultSelected = $OnResultSelected
        SearchBar = $null
        Bound = $false
    }

    $listBox.Add_KeyDown({
        switch ($_.KeyCode) {
            'Down' {
                if ($listBox.Items.Count -gt 0) {
                    if ($listBox.SelectedIndex -lt $listBox.Items.Count - 1) {
                        $listBox.SelectedIndex++
                    } elseif ($listBox.SelectedIndex -eq -1) {
                        $listBox.SelectedIndex = 0
                    }
                }
                $_.Handled = $true
            }
            'Up' {
                if ($listBox.Items.Count -gt 0 -and $listBox.SelectedIndex -gt 0) {
                    $listBox.SelectedIndex--
                }
                $_.Handled = $true
            }
            'Enter' {
                $tag = $panel.Tag
                $idx = $listBox.SelectedIndex
                if ($idx -ge 0 -and $idx -lt $tag.Results.Count) {
                    $result = $tag.Results[$idx]
                    if ($tag.OnResultSelected) { & $tag.OnResultSelected $result }
                }
                $_.Handled = $true
            }
            'Escape' {
                $panel.Visible = $false
                $_.Handled = $true
            }
        }
    })

    $listBox.Add_MouseClick({
        $tag = $panel.Tag
        $idx = $listBox.SelectedIndex
        if ($idx -ge 0 -and $idx -lt $tag.Results.Count) {
            $result = $tag.Results[$idx]
            if ($tag.OnResultSelected) { & $tag.OnResultSelected $result }
        }
    })

    $panel | Add-Member -MemberType ScriptMethod -Name SetResults -Value {
        param([object[]]$Results)
        $tag = $this.Tag
        $tag.Results = if ($Results) { @($Results) } else { @() }
        $lb = $tag.ListBox
        $lb.Items.Clear()
        foreach ($r in $tag.Results) {
            $lb.Items.Add($r) | Out-Null
        }
        if ($tag.Results.Count -eq 0) {
            $lb.SelectedIndex = -1
            $this.Visible = $false
        } else {
            $lb.SelectedIndex = -1
        }
    }

    $panel | Add-Member -MemberType ScriptMethod -Name ShowDropdown -Value {
        $this.Visible = $true
    }

    $panel | Add-Member -MemberType ScriptMethod -Name HideDropdown -Value {
        $this.Visible = $false
    }

    $panel | Add-Member -MemberType ScriptMethod -Name ClearResults -Value {
        $this.SetResults(@())
    }

    $panel | Add-Member -MemberType ScriptMethod -Name ApplyTheme -Value {
        param([hashtable]$ThemeColors)
        $colors = if ($ThemeColors) { $ThemeColors } else { @{} }
        $back = if ($colors.ContainsKey('Back')) { $colors['Back'] } else { [System.Drawing.Color]::White }
        $fore = if ($colors.ContainsKey('Fore')) { $colors['Fore'] } else { [System.Drawing.Color]::Black }
        $this.BackColor = $back
        $this.Tag.ListBox.BackColor = $back
        $this.Tag.ListBox.ForeColor = $fore
    }

    $panel | Add-Member -MemberType ScriptMethod -Name PositionBelow -Value {
        param($SearchBar)
        $this.Left = $SearchBar.Left
        $this.Top = $SearchBar.Bottom
        $this.Width = $SearchBar.Width
    }

    $panel | Add-Member -MemberType ScriptMethod -Name BindSearchBar -Value {
        param($SearchBar)
        $tag = $this.Tag
        if ($tag.Bound -and $tag.SearchBar -eq $SearchBar) { return }
        $tag.SearchBar = $SearchBar
        $tag.Bound = $true
        $this.PositionBelow($SearchBar)

        $handler = {
            $this.PositionBelow($SearchBar)
        }
        $SearchBar.Add_SizeChanged($handler)
        $SearchBar.Add_LocationChanged($handler)

        $keyHandler = {
            param($sender, $e)
            switch ($e.KeyCode) {
                'Down' { if ($this.Tag.ListBox.Items.Count -gt 0) { if ($this.Tag.ListBox.SelectedIndex -lt $this.Tag.ListBox.Items.Count - 1) { $this.Tag.ListBox.SelectedIndex++ } elseif ($this.Tag.ListBox.SelectedIndex -eq -1) { $this.Tag.ListBox.SelectedIndex = 0 } }; $e.Handled = $true }
                'Up' { if ($this.Tag.ListBox.Items.Count -gt 0 -and $this.Tag.ListBox.SelectedIndex -gt 0) { $this.Tag.ListBox.SelectedIndex-- }; $e.Handled = $true }
                'Enter' { $idx = $this.Tag.ListBox.SelectedIndex; if ($idx -ge 0 -and $idx -lt $this.Tag.Results.Count) { $r = $this.Tag.Results[$idx]; if ($this.Tag.OnResultSelected) { & $this.Tag.OnResultSelected $r } }; $e.Handled = $true }
                'Escape' { $this.Visible = $false; $e.Handled = $true }
            }
        }
        $SearchBar.Add_KeyDown($keyHandler)
    }

    $panel | Add-Member -MemberType ScriptMethod -Name Cleanup -Value {
        $tag = $this.Tag
        $tag.SearchBar = $null
        $tag.Bound = $false
        $tag.Results = @()
        $tag.ListBox.Items.Clear()
        $this.Visible = $false
    }

    return $panel
}
