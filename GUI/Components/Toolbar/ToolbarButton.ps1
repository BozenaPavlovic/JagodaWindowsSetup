<#
.SYNOPSIS
    Strawberry Windows - Toolbar Button Component.
    Reusable toolbar button with hover/pressed states and optional icon.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Toolbar button with consistent styling and interaction states

function New-ToolbarButton {
    param(
        [string]$Text,
        [string]$ToolTip,
        [System.Windows.Forms.ToolStripItemDisplayStyle]$DisplayStyle = [System.Windows.Forms.ToolStripItemDisplayStyle]::Text,
        [System.Drawing.Image]$Icon,
        [scriptblock]$OnClick,
        [string]$Name
    )

    $button = New-Object System.Windows.Forms.ToolStripButton
    $button.Text = $Text
    $button.ToolTipText = $ToolTip
    $button.DisplayStyle = $DisplayStyle
    $button.Image = $Icon
    $button.ImageScaling = [System.Windows.Forms.ToolStripItemImageScaling]::SizeToFit
    $button.AutoSize = $false
    $button.Size = New-Object System.Drawing.Size(100, 36)
    $button.Margin = New-Object System.Windows.Forms.Padding(4, 4, 4, 4)
    $button.Padding = New-Object System.Windows.Forms.Padding(8, 0, 8, 0)

    if ($Name) {
        $button.Name = $Name
    }

    # Default colors (Light theme)
    $script:DefaultBackColor = [System.Drawing.Color]::Transparent
    $script:HoverBackColor = [System.Drawing.Color]::FromArgb(230, 230, 230)
    $script:PressedBackColor = [System.Drawing.Color]::FromArgb(210, 210, 210)
    $script:DefaultForeColor = [System.Drawing.Color]::FromArgb(32, 32, 36)
    $script:HoverForeColor = [System.Drawing.Color]::FromArgb(0, 0, 0)

    $button.BackColor = $script:DefaultBackColor
    $button.ForeColor = $script:DefaultForeColor

    # Hover effect
    $button.add_MouseEnter({
        $this.BackColor = $script:HoverBackColor
        $this.ForeColor = $script:HoverForeColor
    })

    # Leave effect
    $button.add_MouseLeave({
        if (-not $this.Pressed) {
            $this.BackColor = $script:DefaultBackColor
            $this.ForeColor = $script:DefaultForeColor
        }
    })

    # Press effect
    $button.add_MouseDown({
        $this.BackColor = $script:PressedBackColor
        $this.Pressed = $true
    })

    $button.add_MouseUp({
        $this.Pressed = $false
        if ($this.ClientRectangle.Contains($this.PointToClient([System.Windows.Forms.Cursor]::Position))) {
            $this.BackColor = $script:HoverBackColor
        }
        else {
            $this.BackColor = $script:DefaultBackColor
        }
    })

    # Click handler
    if ($OnClick) {
        $button.add_Click($OnClick)
    }

    # Method to update colors for theme changes
    $button | Add-Member -MemberType ScriptMethod -Name UpdateThemeColors -Value {
        param(
            [System.Drawing.Color]$BackColor,
            [System.Drawing.Color]$HoverBackColor,
            [System.Drawing.Color]$PressedBackColor,
            [System.Drawing.Color]$ForeColor,
            [System.Drawing.Color]$HoverForeColor
        )
        $script:DefaultBackColor = $BackColor
        $script:HoverBackColor = $HoverBackColor
        $script:PressedBackColor = $PressedBackColor
        $script:DefaultForeColor = $ForeColor
        $script:HoverForeColor = $HoverForeColor

        if (-not $this.Pressed -and -not $this.Selected) {
            $this.BackColor = $BackColor
            $this.ForeColor = $ForeColor
        }
    } | Out-Null

    # Method to set active state (for selected navigation item)
    $button | Add-Member -MemberType ScriptMethod -Name SetActive -Value {
        param([bool]$Active)
        if ($Active) {
            $this.BackColor = $script:PressedBackColor
            $this.Font = New-Object System.Drawing.Font($this.Font, [System.Drawing.FontStyle]::Bold)
        }
        else {
            $this.BackColor = $script:DefaultBackColor
            $this.Font = New-Object System.Drawing.Font($this.Font, [System.Drawing.FontStyle]::Regular)
        }
    } | Out-Null

    return $button
}

# Separator for toolbar
function New-ToolbarSeparator {
    param()

    $sep = New-Object System.Windows.Forms.ToolStripSeparator
    $sep.Margin = New-Object System.Windows.Forms.Padding(8, 8, 8, 8)
    return $sep
}

# Spacer (flexible space)
function New-ToolbarSpacer {
    param()

    $spacer = New-Object System.Windows.Forms.ToolStripControlHost(
        (New-Object System.Windows.Forms.Control)
    )
    $spacer.Control.Dock = [System.Windows.Forms.DockStyle]::Fill
    $spacer.AutoSize = $false
    $spacer.Size = New-Object System.Drawing.Size(20, 1)
    return $spacer
}