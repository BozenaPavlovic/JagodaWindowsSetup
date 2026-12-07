<#
.SYNOPSIS
    Strawberry Windows - Text Field.
    Theme-aware text input with a painted rounded border, focus state and
    placeholder text.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function New-TextField {
    param(
        [string]$Placeholder = "",
        [string]$Text = "",
        [int]$Height = 40,
        [int]$Width = 300,
        [bool]$Password = $false
    )

    $colors = Get-ApplicationThemeColors

    $container = New-Object System.Windows.Forms.Panel
    $container.Height = $Height
    $container.Width = $Width
    $container.BackColor = [System.Drawing.Color]::Transparent
    $container.Padding = New-Object System.Windows.Forms.Padding(12, 0, 12, 0)
    $container.Tag = @{ Focused = $false }

    $textBox = New-Object System.Windows.Forms.TextBox
    $textBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    $textBox.Multiline = $false
    $textBox.Text = $Text
    $textBox.Height = $Height
    $textBox.Width = $container.Width - 24
    $textBox.Location = New-Object System.Drawing.Point(12, 0)
    $textBox.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
    $textBox.BackColor = [System.Drawing.Color]::Transparent
    $textBox.ForeColor = $colors.Text
    $textBox.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
    $textBox.UseSystemPasswordChar = $Password
    $textBox.Margin = New-Object System.Windows.Forms.Padding(0)

    $hasPlaceholder = -not [string]::IsNullOrEmpty($Placeholder)
    if ($hasPlaceholder -and [string]::IsNullOrEmpty($Text)) {
        $textBox.Text = $Placeholder
        $textBox.ForeColor = $colors.TextMuted
    }

    $updateBorder = {
        param($ctrl)
        $colors = Get-ApplicationThemeColors
        $tag = $ctrl.Tag
        $focused = [bool]$tag["Focused"]

        if ($focused) {
            $ctrl.BackColor = $colors.Surface
            $ctrl.Padding = New-Object System.Windows.Forms.Padding(12, 0, 12, 0)
        } else {
            $ctrl.BackColor = [System.Drawing.Color]::Transparent
        }
        $ctrl.Invalidate()
    }

    $container.add_Paint({
        param($sender, $e)
        $colors = Get-ApplicationThemeColors
        $tag = $sender.Tag
        $focused = [bool]$tag["Focused"]

        $g = $e.Graphics
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

        $rect = New-Object System.Drawing.Rectangle(0, 0, $sender.Width - 1, $sender.Height - 1)
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $d = 16
        $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
        $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
        $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
        $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
        $path.CloseFigure()

        if ($focused) {
            $pen = New-Object System.Drawing.Pen($colors.BorderFocus, 1.4)
        } else {
            $pen = New-Object System.Drawing.Pen($colors.Border, 1)
        }
        $g.DrawPath($pen, $path)
        $pen.Dispose()
        $path.Dispose()
    })

    $textBox.add_GotFocus({
        $this.Parent.Tag["Focused"] = $true
        if ($hasPlaceholder -and $this.Text -eq $Placeholder) { $this.Text = ""; $this.ForeColor = (Get-ApplicationThemeColors).Text }
        & $this.Tag["Updater"] $this.Parent
    })
    $textBox.add_LostFocus({
        $this.Parent.Tag["Focused"] = $false
        if ($hasPlaceholder -and [string]::IsNullOrWhiteSpace($this.Text)) { $this.Text = $Placeholder; $this.ForeColor = (Get-ApplicationThemeColors).TextMuted }
        & $this.Tag["Updater"] $this.Parent
    })
    $container.add_Resize({
        $textBox.Width = $this.Width - 24
        $this.Invalidate()
    })

    $container.Controls.Add($textBox)
    $container.Tag = @{ Focused = $false; TextBox = $textBox; Placeholder = $Placeholder; HasPlaceholder = $hasPlaceholder; Updater = $updateBorder }

    $container | Add-Member -MemberType ScriptMethod -Name "GetValue" -Value {
        $tb = $this.Tag.TextBox
        if ($this.Tag.HasPlaceholder -and $tb.Text -eq $this.Tag.Placeholder) { return "" }
        return $tb.Text
    } -Force

    return $container
}
