
<#
.SYNOPSIS
    Strawberry Windows - Home View.
    A clean, intentional dashboard: welcome heading, supporting text and a
    small set of section cards (no invented statistics).
#>

. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")

# ==========================================
# SYSTEM INFORMATION GATHERING
# ==========================================

function global:Get-HomeSystemInformation {
    $os = $null
    $cpu = $null
    $disk = $null
    $computer = $null

    $gpu = "Unavailable"
    $ram = "Unavailable"
    $diskFree = "Unavailable"
    $diskSize = "Unavailable"
    $uptimeText = "Unavailable"
    $architecture = "Unavailable"
    $computerModel = "Unavailable"
    $adminText = "Unavailable"

    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $architecture = $os.OSArchitecture
        $ram = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    }
    catch { }

    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
    }
    catch { }

    try {
        $gpuResult = Get-CimInstance Win32_VideoController -ErrorAction Stop | Select-Object -First 1 -ExpandProperty Name
        if (-not [string]::IsNullOrWhiteSpace($gpuResult)) { $gpu = $gpuResult }
    }
    catch { }

    try {
        $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        if ($computer.Model) { $computerModel = $computer.Model }
    }
    catch { }

    try {
        $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -ErrorAction Stop
        if ($null -ne $disk) {
            $diskFree = [math]::Round($disk.FreeSpace / 1GB, 2)
            $diskSize = [math]::Round($disk.Size / 1GB, 2)
        }
    }
    catch { }

    try {
        if ($null -ne $os -and $null -ne $os.LastBootUpTime) {
            $bootTime = $os.LastBootUpTime
            if ($bootTime -isnot [datetime]) {
                $bootTime = [Management.ManagementDateTimeConverter]::ToDateTime([string]$bootTime)
            }
            $uptime = (Get-Date) - $bootTime
            $uptimeText = "{0} days, {1} hours, {2} minutes" -f [int]$uptime.TotalDays, $uptime.Hours, $uptime.Minutes
        }
    }
    catch { }

    try {
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        $adminText = if ($isAdmin) { "Yes" } else { "No" }
    }
    catch { }

    return [PSCustomObject]@{
        OS                = if ($os) { $os.Caption } else { "Unavailable" }
        Version           = if ($os) { $os.Version } else { "Unavailable" }
        Build             = if ($os) { $os.BuildNumber } else { "Unavailable" }
        ComputerName      = $env:COMPUTERNAME
        Model             = $computerModel
        Username          = $env:USERNAME
        CPU               = if ($cpu) { $cpu.Name } else { "Unavailable" }
        GPU               = $gpu
        RAM               = $ram
        DiskFree          = $diskFree
        DiskSize          = $diskSize
        Architecture      = $architecture
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        Uptime            = $uptimeText
        Administrator     = $adminText
    }
}

function global:Format-HomeSystemInformation {
    param([PSCustomObject]$SystemInfo)

    $text = @"
OS: $($SystemInfo.OS)

Version: $($SystemInfo.Version)
Build: $($SystemInfo.Build)

PC: $($SystemInfo.ComputerName)
Model: $($SystemInfo.Model)

CPU: $($SystemInfo.CPU)

GPU: $($SystemInfo.GPU)

RAM: $($SystemInfo.RAM) GB

Disk C: $($SystemInfo.DiskFree) GB free / $($SystemInfo.DiskSize) GB

Architecture: $($SystemInfo.Architecture)

PowerShell: $($SystemInfo.PowerShellVersion)

Uptime: $($SystemInfo.Uptime)

Administrator: $($SystemInfo.Administrator)

User: $($SystemInfo.Username)
"@

    return $text
}

# ==========================================
# HOME CARD
# ==========================================

function New-HomeCard {
    param(
        [string]$Title,
        [string]$Description,
        [System.Drawing.Color]$CardColor,
        [System.Drawing.Color]$BorderColor,
        [System.Drawing.Color]$TitleColor,
        [System.Drawing.Color]$TextColor
    )

    $card = New-Object System.Windows.Forms.Panel
    $card.Size = New-Object System.Drawing.Size(320, 132)
    $card.BackColor = $CardColor
    $card.Padding = New-Object System.Windows.Forms.Padding(18)
    $card.Margin = New-Object System.Windows.Forms.Padding(0)

    $card.add_Paint(({
        param($sender, $e)
        $g = $e.Graphics
        $pen = New-Object System.Drawing.Pen($sender.Tag.Border, 1)
        $g.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
        $pen.Dispose()
    }).GetNewClosure())
    $card.Tag = @{ Border = $BorderColor }

    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Text = $Title
    $titleLabel.AutoSize = $false
    $titleLabel.Dock = [System.Windows.Forms.DockStyle]::Top
    $titleLabel.Height = 30
    $titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
    $titleLabel.ForeColor = $TitleColor
    $titleLabel.BackColor = [System.Drawing.Color]::Transparent
    $titleLabel.TextAlign = [System.Drawing.ContentAlignment]::TopLeft

    $descLabel = New-Object System.Windows.Forms.Label
    $descLabel.Text = $Description
    $descLabel.AutoSize = $false
    $descLabel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $descLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $descLabel.ForeColor = $TextColor
    $descLabel.BackColor = [System.Drawing.Color]::Transparent
    $descLabel.TextAlign = [System.Drawing.ContentAlignment]::TopLeft

    $card.Controls.Add($descLabel)
    $card.Controls.Add($titleLabel)
    return $card
}

# ==========================================
# SHOW-HOMEVIEW
# ==========================================

function Show-HomeView {
    param($ContentPanel)

    $ContentPanel.Controls.Clear()
    $colors = Get-ApplicationThemeColors

    # Get global secondary toolbar from MainWindow
    $mainForm = Get-MainForm
    $secToolbar = (Get-SecondaryToolbar)
    if (-not $secToolbar) {
        if (-not $secToolbar) { throw "GlobalSecondaryToolbar not found" }
    }

    # Update toolbar items for Home section
    $secToolbar.SetItems(
        @(
            @{ Name = "Home"; Text = "Home" }
        ),
        {
            param($name)
            # Single item - no action needed
        }
    )
    $secToolbar.Visible = $true

    $root = New-Object System.Windows.Forms.Panel
    $root.Name = "HomeRoot"
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $root.Padding = New-Object System.Windows.Forms.Padding(28, 28, 0, 28)
    $root.AutoScroll = $true
    $ContentPanel.Controls.Add($root) | Out-Null

    # Heading
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = "Welcome to Strawberry Windows"
    $heading.AutoSize = $true
    $heading.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
    $heading.ForeColor = $colors.Text
    $heading.BackColor = [System.Drawing.Color]::Transparent
    $heading.Location = New-Object System.Drawing.Point(0, 0)
    $root.Controls.Add($heading)

    # Supporting text
    $sub = New-Object System.Windows.Forms.Label
    $sub.Text = "Manage applications, profiles, wallpapers and updates in one place."
    $sub.AutoSize = $true
    $sub.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    $sub.ForeColor = $colors.TextSecondary
    $sub.BackColor = [System.Drawing.Color]::Transparent
    $sub.Location = New-Object System.Drawing.Point(2, 42)
    $root.Controls.Add($sub)

    # Cards (2 columns x 2 rows, fixed positions)
    $cardWidth = 320
    $cardHeight = 132
    $gap = 16
    $startX = 0
    $startY = 78

    $defs = @(
        @{ T = "Apps"; D = "Install, update and remove applications." },
        @{ T = "Profiles"; D = "Create and switch between setup profiles." },
        @{ T = "Wallpapers"; D = "Browse and apply desktop wallpapers." },
        @{ T = "Updates"; D = "Keep installed applications up to date." }
    )

    $index = 0
    foreach ($d in $defs) {
        $col = $index % 2
        $row = [math]::Floor($index / 2)
        $x = $startX + $col * ($cardWidth + $gap)
        $y = $startY + $row * ($cardHeight + $gap)

        $c = New-HomeCard -Title $d.T -Description $d.D -CardColor $colors.Surface -BorderColor $colors.Border -TitleColor $colors.Text -TextColor $colors.TextSecondary
        $c.Location = New-Object System.Drawing.Point($x, $y)
        $c.Cursor = [System.Windows.Forms.Cursors]::Hand

        $viewName = switch ($d.T) {
            "Apps"        { "Apps" }
            "Profiles"    { "Profiles" }
            "Wallpapers"  { "Wallpapers" }
            "Updates"     { "Updates" }
            default       { $d.T }
        }

        $clickHandler = {
            if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                NavigateTo $viewName
            }
        }.GetNewClosure()

        $c.Add_Click($clickHandler)
        foreach ($ctrl in $c.Controls) {
            $ctrl.Cursor = [System.Windows.Forms.Cursors]::Hand
            $ctrl.Add_Click($clickHandler)
        }

        $root.Controls.Add($c)
        $index++
    }

    # ==========================================
    # SYSTEM INFORMATION PANEL (below cards)
    # ==========================================
    $sysPanel = New-Object System.Windows.Forms.Panel
    $sysPanel.Name = "SystemInformationPanel"
    $sysPanel.Location = New-Object System.Drawing.Point(0, 338)
    $sysPanel.Size = New-Object System.Drawing.Size(680, 320)
    $sysPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $sysPanel.AutoScroll = $true
    $sysPanel.BackColor = $colors.SurfaceRaised
    $sysPanel.BorderStyle = "FixedSingle"

    $sysTitle = New-Object System.Windows.Forms.Label
    $sysTitle.Text = "SYSTEM INFORMATION"
    $sysTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $sysTitle.ForeColor = $colors.Text
    $sysTitle.Location = New-Object System.Drawing.Point(16, 10)
    $sysTitle.AutoSize = $true
    $sysPanel.Controls.Add($sysTitle)

    $sysSubtitle = New-Object System.Windows.Forms.Label
    $sysSubtitle.Text = "Local machine hardware and OS details."
    $sysSubtitle.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $sysSubtitle.ForeColor = $colors.TextMuted
    $sysSubtitle.Location = New-Object System.Drawing.Point(16, 32)
    $sysSubtitle.AutoSize = $true
    $sysPanel.Controls.Add($sysSubtitle)

    $sysInfo = New-Object System.Windows.Forms.Label
    $sysInfo.Text = "Loading system information..."
    $sysInfo.Font = New-Object System.Drawing.Font("Consolas", 9)
    $sysInfo.ForeColor = $colors.TextSecondary
    $sysInfo.Location = New-Object System.Drawing.Point(16, 52)
    $sysInfo.AutoSize = $true
    $sysInfo.MaximumSize = New-Object System.Drawing.Size(640, 0)
    $sysInfo.UseCompatibleTextRendering = $true
    $sysPanel.Controls.Add($sysInfo)

    $root.Controls.Add($sysPanel)

    # Load system info (cached at script scope - only runs once per session)
    if ($null -eq $script:HOME_CachedSystemInfo) {
        try {
            $script:HOME_CachedSystemInfo = Get-HomeSystemInformation
        }
        catch {
            $script:HOME_CachedSystemInfo = [PSCustomObject]@{
                OS = "Unavailable"; Version = "Unavailable"; Build = "Unavailable"
                ComputerName = $env:COMPUTERNAME; Model = "Unavailable"; Username = $env:USERNAME
                CPU = "Unavailable"; GPU = "Unavailable"; RAM = "Unavailable"
                DiskFree = "Unavailable"; DiskSize = "Unavailable"; Architecture = "Unavailable"
                PowerShellVersion = $PSVersionTable.PSVersion.ToString(); Uptime = "Unavailable"
                Administrator = "Unavailable"
            }
        }
    }
    $sysInfo.Text = Format-HomeSystemInformation -SystemInfo $script:HOME_CachedSystemInfo
}
