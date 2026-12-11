<#
.SYNOPSIS
    Strawberry Windows - Secondary Toolbar.
    Full-width tab bar shown directly below the main application toolbar when the
    Add your Links section is active. Two tabs: Add your link and Your Links. Clicking a tab switches the Add your Links content panel
    without leaving the section.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

function New-Font {
    param([int]$Size, [bool]$Bold = $false)
    $style = if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    return New-Object System.Drawing.Font("Segoe UI", $Size, $style, [System.Drawing.GraphicsUnit]::Point)
}

function New-SecondaryToolbar {
    param(
        [int]$Height = 40,
        [scriptblock]$OnItemClick,
        [array]$Items = @(
            @{ Name = "AddYourLink"; Text = "Add your link" },
            @{ Name = "YourLinks";    Text = "Your Links" }
        )
    )

    $colors = Get-ApplicationThemeColors

    $toolbar = New-Object System.Windows.Forms.Panel
    $toolbar.Name = "SecondaryToolbar"
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Top
    $toolbar.Height = [int]$Height
    $toolbar.Padding = New-Object System.Windows.Forms.Padding(0)
    $toolbar.Margin = New-Object System.Windows.Forms.Padding(0)
    $toolbar.BackColor = $colors.Surface

    $toolbar.Tag = @{
        ActiveItem = "AddYourLink"
        Items      = @{}
        OnItemClick = $OnItemClick
        Colors     = $colors
    }

    $toolbar.Tag = @{
        ActiveItem = "AddYourLink"
        Items      = @{}
        OnItemClick = $OnItemClick
        Colors     = $colors
    }

    # Bottom separator line.
    $toolbar.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $c = $sender.Tag["Colors"]
        $pen = New-Object System.Drawing.Pen($c.Border, 1)
        $g.DrawLine($pen, 0, [int]$sender.Height - 1, [int]$sender.Width, [int]$sender.Height - 1)
        $pen.Dispose()
    }).GetNewClosure())

    $items = $Items

    $itemWidth = 160
    $x = 0
    foreach ($item in $items) {
        $btn = New-Object System.Windows.Forms.Button
        $btn.Size = New-Object System.Drawing.Size($itemWidth, $Height)
        $btn.Location = New-Object System.Drawing.Point($x, 0)
        $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btn.FlatAppearance.BorderSize = 0
        $btn.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::Transparent
        $btn.FlatAppearance.MouseOverBackColor = $colors.SurfaceHover
        $btn.BackColor = [System.Drawing.Color]::Transparent
        $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
        $btn.Text = $item.Text
        $btn.Font = New-Font 10
        $btn.ForeColor = if ($item.Name -eq "AddYourLink") { $colors.Text } else { $colors.TextSecondary }
        $btn.Tag = @{ Name = $item.Name }
        $btn.add_Click({
            $tb = $this.Parent
            $tag = $tb.Tag
            $name = $this.Tag["Name"]
            $tag["ActiveItem"] = $name
            $c = $tag["Colors"]
            foreach ($ctrl in $tb.Controls) {
                if ($ctrl -is [System.Windows.Forms.Button]) {
                    $ctrl.ForeColor = if ($ctrl.Tag["Name"] -eq $name) { $c.Text } else { $c.TextSecondary }
                    $ctrl.BackColor = if ($ctrl.Tag["Name"] -eq $name) { $c.SurfaceHover } else { [System.Drawing.Color]::Transparent }
                }
            }
            $cb = $tag["OnItemClick"]
            if ($cb) { & $cb $name }
        })
        $toolbar.Controls.Add($btn)
        $toolbar.Tag["Items"][$item.Name] = $btn
        $x += $itemWidth
    }

    $toolbar | Add-Member -MemberType ScriptMethod -Name SetActiveItem -Value {
        param([string]$Name)
        $this.Tag["ActiveItem"] = $Name
        $c = $this.Tag["Colors"]
        foreach ($ctrl in $this.Controls) {
            if ($ctrl -is [System.Windows.Forms.Button]) {
                $ctrl.ForeColor = if ($ctrl.Tag["Name"] -eq $Name) { $c.Text } else { $c.TextSecondary }
                $ctrl.BackColor = if ($ctrl.Tag["Name"] -eq $Name) { $c.SurfaceHover } else { [System.Drawing.Color]::Transparent }
            }
        }
    } | Out-Null

    $toolbar | Add-Member -MemberType ScriptMethod -Name GetActiveItem -Value {
        return $this.Tag["ActiveItem"]
    } | Out-Null

    $toolbar | Add-Member -MemberType ScriptMethod -Name SetItems -Value {
        param([array]$NewItems, [scriptblock]$NewOnItemClick)
        $this.Controls.Clear()
        $this.Tag["Items"] = @{}
        $this.Tag["OnItemClick"] = $NewOnItemClick
        $this.Tag["ActiveItem"] = if ($NewItems.Count -gt 0) { $NewItems[0].Name } else { "" }
        $c = $this.Tag["Colors"]
        $itemWidth = 160
        $x = 0
        foreach ($item in $NewItems) {
            $btn = New-Object System.Windows.Forms.Button
            $btn.Size = New-Object System.Drawing.Size($itemWidth, $this.Height)
            $btn.Location = New-Object System.Drawing.Point($x, 0)
            $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
            $btn.FlatAppearance.BorderSize = 0
            $btn.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::Transparent
            $btn.FlatAppearance.MouseOverBackColor = $c.SurfaceHover
            $btn.BackColor = [System.Drawing.Color]::Transparent
            $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
            $btn.Text = $item.Text
            $btn.Font = New-Font 10
            $btn.ForeColor = if ($item.Name -eq $this.Tag["ActiveItem"]) { $c.Text } else { $c.TextSecondary }
            $btn.Tag = @{ Name = $item.Name }
            $btn.add_Click({
                $tb = $this.Parent
                $tag = $tb.Tag
                $name = $this.Tag["Name"]
                $tag["ActiveItem"] = $name
                $c = $tag["Colors"]
                foreach ($ctrl in $tb.Controls) {
                    if ($ctrl -is [System.Windows.Forms.Button]) {
                        $ctrl.ForeColor = if ($ctrl.Tag["Name"] -eq $name) { $c.Text } else { $c.TextSecondary }
                        $ctrl.BackColor = if ($ctrl.Tag["Name"] -eq $name) { $c.SurfaceHover } else { [System.Drawing.Color]::Transparent }
                    }
                }
                $cb = $tag["OnItemClick"]
                if ($cb) { & $cb $name }
            })
            $this.Controls.Add($btn)
            $this.Tag["Items"][$item.Name] = $btn
            $x += $itemWidth
        }
        # Update toolbar background
        $this.BackColor = $c.Surface
    } | Out-Null

    return $toolbar
}
