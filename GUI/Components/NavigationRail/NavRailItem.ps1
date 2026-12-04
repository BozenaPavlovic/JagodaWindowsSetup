<#
.SYNOPSIS
    Strawberry Windows - Navigation Rail item (unified icon + label control).
    One clickable row: fixed 24x24 icon + optional text label.
    Expanded: [icon 24][12px gap][label] with fixed icon/label X positions.
    Collapsed: label hidden, icon horizontally centred.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Item-level theme colors (global, shared across dot-sourced scripts).
$global:NavRailThemes = @{
    Light = @{
        BackColor       = [System.Drawing.Color]::Transparent
        HoverBackColor  = [System.Drawing.Color]::FromArgb(230, 230, 230)
        ActiveBackColor = [System.Drawing.Color]::FromArgb(255, 240, 250)
        ForeColor       = [System.Drawing.Color]::FromArgb(32, 32, 36)
        HoverForeColor  = [System.Drawing.Color]::FromArgb(0, 0, 0)
        ActiveForeColor = [System.Drawing.Color]::FromArgb(255, 105, 180)
        IconColor       = [System.Drawing.Color]::FromArgb(80, 80, 90)
        IconActiveColor = [System.Drawing.Color]::FromArgb(255, 105, 180)
        IconHoverColor  = [System.Drawing.Color]::FromArgb(0, 0, 0)
    }
    Dark = @{
        BackColor       = [System.Drawing.Color]::Transparent
        HoverBackColor  = [System.Drawing.Color]::FromArgb(60, 60, 60)
        ActiveBackColor = [System.Drawing.Color]::FromArgb(80, 40, 65)
        ForeColor       = [System.Drawing.Color]::FromArgb(220, 220, 220)
        HoverForeColor  = [System.Drawing.Color]::FromArgb(255, 255, 255)
        ActiveForeColor = [System.Drawing.Color]::FromArgb(255, 150, 200)
        IconColor       = [System.Drawing.Color]::FromArgb(180, 180, 190)
        IconActiveColor = [System.Drawing.Color]::FromArgb(255, 150, 200)
        IconHoverColor  = [System.Drawing.Color]::FromArgb(255, 255, 255)
    }
}

# Unified navigation item (single clickable row containing icon + label).
function New-NavRailItem {
    param(
        [string]$Id,
        [string]$Label,
        [string]$IconName,
        [string]$Theme = "Light",
        [scriptblock]$OnClick,
        [int]$ItemHeight = 40,
        [int]$IconSize = 24,
        [int]$IconLabelGap = 12,
        [int]$IconPadding = 12,
        [int]$ExpandedWidth = 224,
        [int]$CollapsedWidth = 40
    )

    $themeColors = $global:NavRailThemes[$Theme]
    if (-not $themeColors) {
        $Theme = "Light"
        $themeColors = $global:NavRailThemes["Light"]
    }

    $btn = New-Object System.Windows.Forms.Button
    $btn.Name = "NavItem_$Id"
    $btn.Text = ""
    $btn.Size = New-Object System.Drawing.Size([int]$CollapsedWidth, [int]$ItemHeight)
    $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btn.FlatAppearance.BorderSize = 0
    $btn.FlatAppearance.MouseOverBackColor = $themeColors.HoverBackColor
    $btn.FlatAppearance.MouseDownBackColor = $themeColors.ActiveBackColor
    $btn.BackColor = $themeColors.BackColor
    $btn.ForeColor = $themeColors.ForeColor
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btn.Margin = New-Object System.Windows.Forms.Padding(0)
    $btn.Padding = New-Object System.Windows.Forms.Padding(0)
    $btn.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

    # Per-item state
    $tag = @{
        Id            = $Id
        Label         = $Label
        IconName      = $IconName
        Theme         = $Theme
        ThemeColors   = $themeColors
        Icon          = (Get-Icon -IconName $IconName -Size ([int]$IconSize))
        IsActive      = $false
        IsExpanded    = $false
        ItemHeight    = [int]$ItemHeight
        IconSize      = [int]$IconSize
        IconLabelGap  = [int]$IconLabelGap
        IconPadding   = [int]$IconPadding
        ExpandedWidth = [int]$ExpandedWidth
        CollapsedWidth = [int]$CollapsedWidth
    }
    $btn.Tag = $tag

    # Hover / leave / press colour state
    $btn.add_MouseEnter({
        $this.BackColor = $this.Tag.ThemeColors.HoverBackColor
        $this.ForeColor = $this.Tag.ThemeColors.HoverForeColor
    })
    $btn.add_MouseLeave({
        if ($this.Tag.IsActive) {
            $this.BackColor = $this.Tag.ThemeColors.ActiveBackColor
            $this.ForeColor = $this.Tag.ThemeColors.ActiveForeColor
        }
        else {
            $this.BackColor = $this.Tag.ThemeColors.BackColor
            $this.ForeColor = $this.Tag.ThemeColors.ForeColor
        }
    })

    $btn.add_Paint(({
        param($sender, $e)
        Draw-NavRailItem -Button $sender -Graphics $e.Graphics
    }).GetNewClosure())

    if ($OnClick) {
        $btn.add_Click($OnClick)
    }

    # Set expanded/collapsed state (resizes the row and toggles label)
    $btn | Add-Member -MemberType ScriptMethod -Name SetExpanded -Value {
        param([bool]$Expanded)
        $t = $this.Tag
        $t.IsExpanded = $Expanded
        $this.Size = New-Object System.Drawing.Size([int]$(if ($Expanded) { $t.ExpandedWidth } else { $t.CollapsedWidth }), [int]$t.ItemHeight)
        $this.Invalidate()
    } | Out-Null

    # Set explicit width during animation
    $btn | Add-Member -MemberType ScriptMethod -Name SetWidth -Value {
        param([int]$Width)
        $t = $this.Tag
        $this.Size = New-Object System.Drawing.Size([int]$Width, [int]$t.ItemHeight)
        $this.Invalidate()
    } | Out-Null

    # Set active state
    $btn | Add-Member -MemberType ScriptMethod -Name SetActive -Value {
        param([bool]$Active)
        $t = $this.Tag
        $t.IsActive = $Active
        if ($Active) {
            $this.BackColor = $t.ThemeColors.ActiveBackColor
            $this.ForeColor = $t.ThemeColors.ActiveForeColor
        }
        else {
            $this.BackColor = $t.ThemeColors.BackColor
            $this.ForeColor = $t.ThemeColors.ForeColor
        }
        $this.Invalidate()
    } | Out-Null

    # Update theme
    $btn | Add-Member -MemberType ScriptMethod -Name UpdateTheme -Value {
        param([string]$Theme)
        $t = $this.Tag
        $newColors = $global:NavRailThemes[$Theme]
        if (-not $newColors) {
            $Theme = "Light"
            $newColors = $global:NavRailThemes["Light"]
        }
        $t.Theme = $Theme
        $t.ThemeColors = $newColors
        $t.Icon = Get-Icon -IconName $t.IconName -Size ([int]$t.IconSize)
        $this.FlatAppearance.MouseOverBackColor = $newColors.HoverBackColor
        $this.FlatAppearance.MouseDownBackColor = $newColors.ActiveBackColor
        if ($t.IsActive) {
            $this.BackColor = $newColors.ActiveBackColor
            $this.ForeColor = $newColors.ActiveForeColor
        }
        else {
            $this.BackColor = $newColors.BackColor
            $this.ForeColor = $newColors.ForeColor
        }
        $this.Invalidate()
    } | Out-Null

    return $btn
}

# Draw a unified navigation item (icon + optional label) with consistent alignment.
function Draw-NavRailItem {
    param(
        [System.Windows.Forms.Button]$Button,
        [System.Drawing.Graphics]$Graphics
    )

    $g = $Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    $bounds = $Button.ClientRectangle
    $tag = $Button.Tag
    $colors = $tag.ThemeColors

    $isExpanded = $tag.IsExpanded
    $isActive = $tag.IsActive
    $isHover = $bounds.Contains($Button.PointToClient([System.Windows.Forms.Cursor]::Position))

    # Determine colors (whole row shares one background)
    if ($isActive) {
        $bgColor = $colors.ActiveBackColor
        $iconColor = $colors.IconActiveColor
        $textColor = $colors.ActiveForeColor
    }
    elseif ($isHover) {
        $bgColor = $colors.HoverBackColor
        $iconColor = $colors.IconHoverColor
        $textColor = $colors.HoverForeColor
    }
    else {
        $bgColor = $colors.BackColor
        $iconColor = $colors.IconColor
        $textColor = $colors.ForeColor
    }

    # Fill row background (skip transparent)
    if ($bgColor -ne [System.Drawing.Color]::Transparent) {
        $bgBrush = New-Object System.Drawing.SolidBrush($bgColor)
        $g.FillRectangle($bgBrush, $bounds)
        $bgBrush.Dispose()
    }

    # Active accent bar on the left edge
    if ($isActive) {
        $accentBrush = New-Object System.Drawing.SolidBrush($colors.IconActiveColor)
        $accentRect = [System.Drawing.Rectangle]::new(0, 0, 3, [int]$bounds.Height)
        $g.FillRectangle($accentBrush, $accentRect)
        $accentBrush.Dispose()
    }

    $iconSize = [int]$tag.IconSize
    $icon = $tag.Icon

    if ($isExpanded) {
        # Fixed icon X, fixed label X, both vertically centred.
        $iconX = [int]$tag.IconPadding
        $iconY = [int](($bounds.Height - $iconSize) / 2)
        $iconRect = [System.Drawing.Rectangle]::new($iconX, $iconY, $iconSize, $iconSize)

        if ($icon) {
            Draw-TintedIcon -Graphics $g -Icon $icon -Rect $iconRect -Color $iconColor
        }

        $labelX = [int]($tag.IconPadding + $iconSize + $tag.IconLabelGap)
        $labelWidth = [int]($bounds.Width - $labelX - 8)
        if ($labelWidth -gt 0) {
            $labelRect = [System.Drawing.RectangleF]::new($labelX, 0, $labelWidth, [int]$bounds.Height)
            $font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
            $textBrush = New-Object System.Drawing.SolidBrush($textColor)
            $sf = New-Object System.Drawing.StringFormat
            $sf.Alignment = [System.Drawing.StringAlignment]::Near
            $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
            $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
            $g.DrawString([string]$tag.Label, $font, $textBrush, $labelRect, $sf)
            $font.Dispose()
            $textBrush.Dispose()
            $sf.Dispose()
        }
    }
    else {
        # Collapsed: icon horizontally centred, no label.
        $iconX = [int](($bounds.Width - $iconSize) / 2)
        $iconY = [int](($bounds.Height - $iconSize) / 2)
        $iconRect = [System.Drawing.Rectangle]::new($iconX, $iconY, $iconSize, $iconSize)

        if ($icon) {
            Draw-TintedIcon -Graphics $g -Icon $icon -Rect $iconRect -Color $iconColor
        }
    }
}

# Draw icon with tint color
function Draw-TintedIcon {
    param(
        [System.Drawing.Graphics]$Graphics,
        [System.Drawing.Image]$Icon,
        [System.Drawing.Rectangle]$Rect,
        [System.Drawing.Color]$Color
    )

    $g = $Graphics

    $r = $Color.R / 255.0
    $gVal = $Color.G / 255.0
    $b = $Color.B / 255.0

    $matrix = New-Object System.Drawing.Imaging.ColorMatrix
    $matrix.Matrix00 = $r
    $matrix.Matrix11 = $gVal
    $matrix.Matrix22 = $b
    $matrix.Matrix33 = 1
    $matrix.Matrix44 = 1

    $attrs = New-Object System.Drawing.Imaging.ImageAttributes
    $attrs.SetColorMatrix($matrix, [System.Drawing.Imaging.ColorMatrixFlag]::Default, [System.Drawing.Imaging.ColorAdjustType]::Bitmap)

    $g.DrawImage($Icon, $Rect, 0, 0, $Icon.Width, $Icon.Height, [System.Drawing.GraphicsUnit]::Pixel, $attrs)
    $attrs.Dispose()
}