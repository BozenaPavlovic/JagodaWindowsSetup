<#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Displays application management interface.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")

function Show-AppsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "All";               Text = "All" },
        @{ Name = "Browsers";          Text = "Browsers" },
        @{ Name = "Communication";    Text = "Communication" },
        @{ Name = "Development";      Text = "Development" },
        @{ Name = "GraphicsDesign";   Text = "Graphics & Design" },
        @{ Name = "Multimedia";       Text = "Multimedia" },
        @{ Name = "OfficeProductivity"; Text = "Office & Productivity" },
        @{ Name = "Utilities";        Text = "Utilities" },
        @{ Name = "Security";         Text = "Security" },
        @{ Name = "System";           Text = "System" }
    ) -OnItemClick {
        param($name)
        $root = $script:APPS_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $bottomToolbar = New-BottomToolbar -Height 40 -Items @() 
    $bottomToolbar.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $installBtn = New-Object System.Windows.Forms.Button
    $installBtn.Text = "Install"
    $installBtn.Size = New-Object System.Drawing.Size(80, 28)
    $installBtn.Location = New-Object System.Drawing.Point(20, 6)
    $installBtn.add_Click({
        $selected = $root.Controls | Where-Object { <#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Displays application management interface.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")

function Show-AppsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "All";               Text = "All" },
        @{ Name = "Browsers";          Text = "Browsers" },
        @{ Name = "Communication";    Text = "Communication" },
        @{ Name = "Development";      Text = "Development" },
        @{ Name = "GraphicsDesign";   Text = "Graphics & Design" },
        @{ Name = "Multimedia";       Text = "Multimedia" },
        @{ Name = "OfficeProductivity"; Text = "Office & Productivity" },
        @{ Name = "Utilities";        Text = "Utilities" },
        @{ Name = "Security";         Text = "Security" },
        @{ Name = "System";           Text = "System" }
    ) -OnItemClick {
        param($name)
        $root = $script:APPS_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $script:APPS_Root = $root

    $switch = {
        param($name)
        $root.Controls.Clear()
        $toolbar.SetActiveItem($name)

        if ($name -eq "All") {
            $apps = Get-GuiApps
            $y = 10
            foreach ($app in $apps) {
                $cb = New-Object System.Windows.Forms.CheckBox
                $cb.Text = $app.Name
                $cb.AutoSize = $true
                $cb.Location = New-Object System.Drawing.Point(20, $y)
                $cb.Tag = $app
                $root.Controls.Add($cb)
                $y += 28
            }
            $installBtn = New-Object System.Windows.Forms.Button
            $installBtn.Text = "Install"
            $installBtn.Size = New-Object System.Drawing.Size(100, 32)
            $installBtn.Location = New-Object System.Drawing.Point(($root.Width - 120), 10)
            $installBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
            $root.Controls.Add($installBtn)
        } else {
            $lbl = New-Object System.Windows.Forms.Label
            $lbl.Text = $name
            $lbl.AutoSize = $true
            $lbl.Location = New-Object System.Drawing.Point(20, 60)
            $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
            $root.Controls.Add($lbl)
        }
    }
    $root.Tag = @{ Switch = $switch }
    & $switch "All"
}
 -is [System.Windows.Forms.CheckBox] -and <#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Displays application management interface.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")

function Show-AppsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "All";               Text = "All" },
        @{ Name = "Browsers";          Text = "Browsers" },
        @{ Name = "Communication";    Text = "Communication" },
        @{ Name = "Development";      Text = "Development" },
        @{ Name = "GraphicsDesign";   Text = "Graphics & Design" },
        @{ Name = "Multimedia";       Text = "Multimedia" },
        @{ Name = "OfficeProductivity"; Text = "Office & Productivity" },
        @{ Name = "Utilities";        Text = "Utilities" },
        @{ Name = "Security";         Text = "Security" },
        @{ Name = "System";           Text = "System" }
    ) -OnItemClick {
        param($name)
        $root = $script:APPS_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $script:APPS_Root = $root

    $switch = {
        param($name)
        $root.Controls.Clear()
        $toolbar.SetActiveItem($name)

        if ($name -eq "All") {
            $apps = Get-GuiApps
            $y = 10
            foreach ($app in $apps) {
                $cb = New-Object System.Windows.Forms.CheckBox
                $cb.Text = $app.Name
                $cb.AutoSize = $true
                $cb.Location = New-Object System.Drawing.Point(20, $y)
                $cb.Tag = $app
                $root.Controls.Add($cb)
                $y += 28
            }
            $installBtn = New-Object System.Windows.Forms.Button
            $installBtn.Text = "Install"
            $installBtn.Size = New-Object System.Drawing.Size(100, 32)
            $installBtn.Location = New-Object System.Drawing.Point(($root.Width - 120), 10)
            $installBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
            $root.Controls.Add($installBtn)
        } else {
            $lbl = New-Object System.Windows.Forms.Label
            $lbl.Text = $name
            $lbl.AutoSize = $true
            $lbl.Location = New-Object System.Drawing.Point(20, 60)
            $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
            $root.Controls.Add($lbl)
        }
    }
    $root.Tag = @{ Switch = $switch }
    & $switch "All"
}
.Checked } | ForEach-Object { <#
.SYNOPSIS
    Strawberry Windows - Apps View.
    Displays application management interface.
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\BottomToolbar\BottomToolbar.ps1")

function Show-AppsView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    $toolbar = New-SecondaryToolbar -Height 40 -Items @(
        @{ Name = "All";               Text = "All" },
        @{ Name = "Browsers";          Text = "Browsers" },
        @{ Name = "Communication";    Text = "Communication" },
        @{ Name = "Development";      Text = "Development" },
        @{ Name = "GraphicsDesign";   Text = "Graphics & Design" },
        @{ Name = "Multimedia";       Text = "Multimedia" },
        @{ Name = "OfficeProductivity"; Text = "Office & Productivity" },
        @{ Name = "Utilities";        Text = "Utilities" },
        @{ Name = "Security";         Text = "Security" },
        @{ Name = "System";           Text = "System" }
    ) -OnItemClick {
        param($name)
        $root = $script:APPS_Root
        if ($root) { & $root.Tag["Switch"] $name }
    }
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::None
    $toolbar.Location = New-Object System.Drawing.Point(0, 0)
    $toolbar.Width = 2000
    $ContentPanel.Controls.Add($toolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $script:APPS_Root = $root

    $switch = {
        param($name)
        $root.Controls.Clear()
        $toolbar.SetActiveItem($name)

        if ($name -eq "All") {
            $apps = Get-GuiApps
            $y = 10
            foreach ($app in $apps) {
                $cb = New-Object System.Windows.Forms.CheckBox
                $cb.Text = $app.Name
                $cb.AutoSize = $true
                $cb.Location = New-Object System.Drawing.Point(20, $y)
                $cb.Tag = $app
                $root.Controls.Add($cb)
                $y += 28
            }
            $installBtn = New-Object System.Windows.Forms.Button
            $installBtn.Text = "Install"
            $installBtn.Size = New-Object System.Drawing.Size(100, 32)
            $installBtn.Location = New-Object System.Drawing.Point(($root.Width - 120), 10)
            $installBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
            $root.Controls.Add($installBtn)
        } else {
            $lbl = New-Object System.Windows.Forms.Label
            $lbl.Text = $name
            $lbl.AutoSize = $true
            $lbl.Location = New-Object System.Drawing.Point(20, 60)
            $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
            $root.Controls.Add($lbl)
        }
    }
    $root.Tag = @{ Switch = $switch }
    & $switch "All"
}
.Tag }
        $total = $selected.Count
        $i = 0
        foreach ($app in $selected) { $i++; Install-GuiApplication -App $app -Index $i -Total $total }
    })
    $bottomToolbar.Controls.Add($installBtn)
    $ContentPanel.Controls.Add($bottomToolbar) | Out-Null

    $root = New-Object System.Windows.Forms.Panel
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $ContentPanel.Controls.Add($root)
    $script:APPS_Root = $root

    $switch = {
        param($name)
        $root.Controls.Clear()
        $toolbar.SetActiveItem($name)

        if ($name -eq "All") {
            $apps = Get-GuiApps
            $y = 10
            foreach ($app in $apps) {
                $cb = New-Object System.Windows.Forms.CheckBox
                $cb.Text = $app.Name
                $cb.AutoSize = $true
                $cb.Location = New-Object System.Drawing.Point(20, $y)
                $cb.Tag = $app
                $root.Controls.Add($cb)
                $y += 28
            }
            $installBtn = New-Object System.Windows.Forms.Button
            $installBtn.Text = "Install"
            $installBtn.Size = New-Object System.Drawing.Size(100, 32)
            $installBtn.Location = New-Object System.Drawing.Point(($root.Width - 120), 10)
            $installBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
            $root.Controls.Add($installBtn)
        } else {
            $lbl = New-Object System.Windows.Forms.Label
            $lbl.Text = $name
            $lbl.AutoSize = $true
            $lbl.Location = New-Object System.Drawing.Point(20, 60)
            $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
            $root.Controls.Add($lbl)
        }
    }
    $root.Tag = @{ Switch = $switch }
    & $switch "All"
}

