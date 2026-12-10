<#
.SYNOPSIS
    Strawberry Windows - Wallpapers View.
    Modern gallery-style wallpaper selector with Fluent Design.
    Loads images from DATA/Photos via Get-GuiWallpapers backend and applies
    the chosen wallpaper with Set-GuiWallpaper.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load shared services and backend integration
. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Integration\Backend\Wallpapers\WallpapersIntegration.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Icons\DrawnIcons.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Buttons\ActionButton.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\Notifications\ToastNotification.ps1")
. (Join-Path $PSScriptRoot "..\..\Components\SecondaryToolbar\SecondaryToolbar.ps1")

# Load shared paths (DataFolder / PhotosFolder)
$pathsModule = Join-Path $PSScriptRoot "..\..\..\Core\Paths.ps1"
if (Test-Path -LiteralPath $pathsModule -PathType Leaf) {
    . $pathsModule
}

function Show-WallpapersView {
    param($ContentPanel)

    $colors = Get-ApplicationThemeColors

    $ContentPanel.Controls.Clear()

    # Shared state
    $script:WP_SelectedCard = $null
    $script:WP_SelectedPath = $null
    $script:WP_ThumbSize = 160
    $script:WP_CardWidth = 230
    $script:WP_ImageHeight = 145
    $script:WP_Thumbnails = @()

    # ==========================================
    # ROOT CONTAINER (scrollable)
    # ==========================================
    $root = New-Object System.Windows.Forms.Panel
    $root.Name = "WP_Root"
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.BackColor = $colors.Background
    $root.AutoScroll = $true

    # ==========================================
    # SECONDARY TOOLBAR (Add your Wallpaper button)
    # ==========================================
    $secToolbar = New-SecondaryToolbar -Height 48 -Items @(
        @{ Name = "Wallpapers"; Text = "Wallpapers" }
    ) -OnItemClick {
        param($name)
        # Single item toolbar - no action needed
    }
    $secToolbar.Dock = [System.Windows.Forms.DockStyle]::Top
    $root.Controls.Add($secToolbar) | Out-Null

    # Add "Add your Wallpaper" button to the right side of toolbar
    $plusIcon = New-DrawnIconBitmap -Name "plus" -Size 20 -Color $colors.TextOnAccent
    $addBtn = New-ActionButton -Text " Add your Wallpaper" -Kind Primary -Height 40 -OnClick {
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = "Select wallpaper image"
        $dlg.Filter = "Image files (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png|All files (*.*)|*.*"
        $dlg.Multiselect = $false

        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $sourcePath = $dlg.FileName
            if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
                Show-ToastNotification -Message "Selected file not found." -Type "Error"
                return
            }

            $fileName = [System.IO.Path]::GetFileName($sourcePath)
            $destPath = Join-Path $Global:PhotosFolder $fileName

            $counter = 1
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
            $extension = [System.IO.Path]::GetExtension($fileName)
            while (Test-Path -LiteralPath $destPath -PathType Leaf) {
                $destPath = Join-Path $Global:PhotosFolder "$($baseName)_$($counter)$extension"
                $counter++
            }

            try {
                [System.IO.File]::Copy($sourcePath, $destPath, $true)
                Show-ToastNotification -Message "Wallpaper added successfully." -Type "Success"

                # Rebuild gallery
                $gallery = $script:WP_GalleryRef
                $currentColors = Get-ApplicationThemeColors
                WP_BuildGallery -GalleryPanel $gallery -Colors $currentColors `
                    -OnSelect $script:WP_SelectAction `
                    -OnApply $script:WP_ApplyAction `
                    -OnCountUpdate $script:WP_CountUpdateAction
            }
            catch {
                Show-ToastNotification -Message "Failed to add wallpaper: $($_.Exception.Message)" -Type "Error"
            }
        }
    }
    $addBtn.Image = $plusIcon
    $addBtn.ImageAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $addBtn.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
    $addBtn.TextImageRelation = [System.Windows.Forms.TextImageRelation]::ImageBeforeText
    $addBtn.Padding = New-Object System.Windows.Forms.Padding(20, 0, 24, 0)
    $addBtn.Font = New-Object System.Drawing.Font("Segoe UI", 13.0, [System.Drawing.FontStyle]::Bold)
    $addBtn.MinimumSize = New-Object System.Drawing.Size(200, 44)
    $addBtn.AutoSize = $true
    $addBtn.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
    $addBtn.Dock = [System.Windows.Forms.DockStyle]::Right
    $secToolbar.Controls.Add($addBtn)

    # Inner content panel with horizontal margins (positioned below toolbar via Dock)
    $content = New-Object System.Windows.Forms.Panel
    $content.Name = "WP_Content"
    $content.Location = New-Object System.Drawing.Point(28, 28)
    $content.AutoSize = $true
    $content.BackColor = [System.Drawing.Color]::Transparent
    $root.Controls.Add($content)

    # Gallery will be positioned below toolbar via margin
    $galleryTopMargin = 56

    # ==========================================
    # HELPER: Dispose thumbnails
    # ==========================================
    function WP_DisposeThumbnails {
        foreach ($thumb in $script:WP_Thumbnails) {
            if ($thumb -and -not $thumb.IsDisposed) {
                $thumb.Dispose()
            }
        }
        $script:WP_Thumbnails = @()
    }

    # ==========================================
    # HELPER: Create wallpaper card
    # ==========================================
    function WP_CreateCard {
        param($FileInfo, $Colors, $OnSelect, $OnApply)

        $cardWidth = $script:WP_CardWidth
        $imgHeight = $script:WP_ImageHeight
        $cardHeight = $imgHeight + 52

        $card = New-Object System.Windows.Forms.Panel
        $card.Size = New-Object System.Drawing.Size($cardWidth, $cardHeight)
        $card.BackColor = $Colors.Surface
        $card.Tag = @{ Path = $FileInfo.FullName; Selected = $false; Colors = $Colors }
        $card.Cursor = [System.Windows.Forms.Cursors]::Hand
        $card.Margin = New-Object System.Windows.Forms.Padding(8, 8, 8, 12)

        # Custom painting for rounded corners and selection border
        $card.add_Paint({
            param($sender, $e)
            $g = $e.Graphics
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

            $w = $sender.Width
            $h = $sender.Height
            $rectW = $w - 1
            $rectH = $h - 1
            $rect = New-Object System.Drawing.Rectangle(0, 0, $rectW, $rectH)
            $radius = 12
            $d = $radius * 2
            $path = New-Object System.Drawing.Drawing2D.GraphicsPath
            $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
            $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
            $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
            $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
            $path.CloseFigure()

            $tag = $sender.Tag
            $selected = [bool]$tag["Selected"]
            $hovered = [bool]$tag["Hovered"]
            $c = $tag["Colors"]

            # Background fill
            if ($selected) {
                $brush = New-Object System.Drawing.SolidBrush($c.Surface)
                $g.FillPath($brush, $path)
                $brush.Dispose()
                $pen = New-Object System.Drawing.Pen($c.Accent, 2.5)
                $g.DrawPath($pen, $path)
                $pen.Dispose()
            } elseif ($hovered) {
                $brush = New-Object System.Drawing.SolidBrush($c.SurfaceHover)
                $g.FillPath($brush, $path)
                $brush.Dispose()
                $pen = New-Object System.Drawing.Pen($c.Accent, 1.5)
                $g.DrawPath($pen, $path)
                $pen.Dispose()
                # Subtle glow effect
                $glowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(30, $c.Accent.R, $c.Accent.G, $c.Accent.B))
                $g.FillPath($glowBrush, $path)
                $glowBrush.Dispose()
            } else {
                $brush = New-Object System.Drawing.SolidBrush($c.Surface)
                $g.FillPath($brush, $path)
                $brush.Dispose()
                $pen = New-Object System.Drawing.Pen($c.Border, 1)
                $g.DrawPath($pen, $path)
                $pen.Dispose()
            }

            $path.Dispose()
        })

        # Hover state with smooth transition feel
        $card.Tag["Hovered"] = $false
        $card.add_MouseEnter({
            $this.Tag["Hovered"] = $true
            $this.Invalidate()
        })
        $card.add_MouseLeave({
            $this.Tag["Hovered"] = $false
            $this.Invalidate()
        })

        # Image panel (cover-style, rounded top corners)
        $imgPanel = New-Object System.Windows.Forms.Panel
        $imgPanel.Size = New-Object System.Drawing.Size($cardWidth, $imgHeight)
        $imgPanel.Location = New-Object System.Drawing.Point(0, 0)
        $imgPanel.BackColor = [System.Drawing.Color]::Transparent
        $imgPanel.Cursor = [System.Windows.Forms.Cursors]::Hand
        $imgPanel.Tag = $card.Tag

        $imgPanel.add_Paint({
            param($sender, $e)
            $g = $e.Graphics
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

            $sw = $sender.Width
            $sh = $sender.Height
            $rect = New-Object System.Drawing.Rectangle(0, 0, $sw, $sh)
            $radius = 12
            $d = $radius * 2
            $path = New-Object System.Drawing.Drawing2D.GraphicsPath
            $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
            $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
            $path.AddLine($rect.Right, $rect.Bottom, $rect.X, $rect.Bottom)
            $path.CloseFigure()

            $g.SetClip($path)

            if ($sender.Tag["Image"]) {
                $img = $sender.Tag["Image"]
                # Cover-style: scale to fill preserving aspect, crop excess
                $scale = [math]::Max($sw / $img.Width, $sh / $img.Height)
                $drawW = [int]($img.Width * $scale)
                $drawH = [int]($img.Height * $scale)
                $drawX = [int](($sw - $drawW) / 2)
                $drawY = [int](($sh - $drawH) / 2)
                $g.DrawImage($img, $drawX, $drawY, $drawW, $drawH)
            } else {
                # Placeholder
                $c = $sender.Tag["Colors"]
                $brush = New-Object System.Drawing.SolidBrush($c.DisabledBg)
                $g.FillRectangle($brush, $rect)
                $brush.Dispose()
                $pen = New-Object System.Drawing.Pen($c.Border, 1)
                $dashRect = New-Object System.Drawing.Rectangle(8, 8, $sw - 16, $sh - 16)
                $g.DrawRectangle($pen, $dashRect)
                $pen.Dispose()
            }

            $g.ResetClip()
            $path.Dispose()
        })

        # Load thumbnail
        try {
            $source = [System.Drawing.Image]::FromFile($FileInfo.FullName)
            $thumb = New-Object System.Drawing.Bitmap($source, $imgPanel.Width, $imgPanel.Height)
            $source.Dispose()
            $imgPanel.Tag["Image"] = $thumb
            $script:WP_Thumbnails += $thumb
        }
        catch {
            $imgPanel.Tag["Image"] = $null
        }

        # Selection checkmark overlay (top-right of image)
        $checkPanel = New-Object System.Windows.Forms.Panel
        $checkPanel.Size = New-Object System.Drawing.Size(28, 28)
        $checkX = $cardWidth - 34
        $checkPanel.Location = New-Object System.Drawing.Point($checkX, 6)
        $checkPanel.BackColor = [System.Drawing.Color]::Transparent
        $checkPanel.Visible = $false
        $checkPanel.Tag = $card.Tag
        $checkPanel.add_Paint({
            param($sender, $e)
            if (-not $sender.Visible) { return }
            $g = $e.Graphics
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $rect = New-Object System.Drawing.Rectangle(0, 0, 28, 28)
            $path = New-Object System.Drawing.Drawing2D.GraphicsPath
            $path.AddEllipse($rect)
            $c = $sender.Tag["Colors"]
            $brush = New-Object System.Drawing.SolidBrush($c.Accent)
            $g.FillPath($brush, $path)
            $brush.Dispose()
            # Checkmark
            $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 2.5)
            $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
            $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
            $g.DrawLines($pen, @(
                [System.Drawing.PointF](9, 14),
                [System.Drawing.PointF](13, 18),
                [System.Drawing.PointF](19, 10)
            ))
            $pen.Dispose()
            $path.Dispose()
        })
        $card.Tag["CheckPanel"] = $checkPanel

        # Name label (below image)
        $nameLabel = New-Object System.Windows.Forms.Label
        $nameLabel.Text = $FileInfo.BaseName
        $nameFont = New-Object System.Drawing.Font("Segoe UI", 13.0, [System.Drawing.FontStyle]::Bold)
        $nameLabel.Font = $nameFont
        $nameLabel.ForeColor = $Colors.Text
        $nameLabel.BackColor = [System.Drawing.Color]::Transparent
        $nameLabel.AutoSize = $false
        $nameW = $cardWidth - 24
        $nameLabel.Size = New-Object System.Drawing.Size($nameW, 28)
        $nameY = $imgHeight + 12
        $nameLabel.Location = New-Object System.Drawing.Point(12, $nameY)
        $nameLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
        $nameLabel.Cursor = [System.Windows.Forms.Cursors]::Hand
        $nameLabel.AutoEllipsis = $true
        $nameLabel.Tag = $card.Tag

        # Click handler (single click = select)
        $clickAction = {
            param($s, $ev)
            $cardRef = $s
            while ($cardRef -and $cardRef -isnot [System.Windows.Forms.Panel]) { $cardRef = $cardRef.Parent }
            if ($cardRef -and $cardRef.Tag -and $cardRef.Tag["Path"]) {
                . $OnSelect $cardRef
            }
        }

        $card.Add_Click($clickAction)
        $imgPanel.Add_Click($clickAction)
        $nameLabel.Add_Click($clickAction)
        $checkPanel.Add_Click($clickAction)

        # Double-click = apply
        $doubleClickAction = {
            param($s, $ev)
            $cardRef = $s
            while ($cardRef -and $cardRef -isnot [System.Windows.Forms.Panel]) { $cardRef = $cardRef.Parent }
            if ($cardRef -and $cardRef.Tag -and $cardRef.Tag["Path"]) {
                . $OnApply $cardRef.Tag["Path"]
            }
        }
        $card.Add_DoubleClick($doubleClickAction)
        $imgPanel.Add_DoubleClick($doubleClickAction)

        $card.Controls.Add($imgPanel)
        $card.Controls.Add($checkPanel)
        $card.Controls.Add($nameLabel)

        return $card
    }

    # ==========================================
    # HELPER: Build/Rebuild gallery
    # ==========================================
    function WP_BuildGallery {
        param($GalleryPanel, $Colors, $OnSelect, $OnApply, $OnCountUpdate)

        $GalleryPanel.Controls.Clear()
        WP_DisposeThumbnails

        $files = @()
        if (Get-Command Get-GuiWallpapers -ErrorAction SilentlyContinue) {
            $files = @(Get-GuiWallpapers)
        }

        # Fallback: scan DATA\Photos directly
        if (($null -eq $files -or $files.Count -eq 0) -and $Global:PhotosFolder) {
            if (Test-Path -LiteralPath $Global:PhotosFolder -PathType Container) {
                $files = @(Get-ChildItem -LiteralPath $Global:PhotosFolder -File | Where-Object {
                    $ext = $_.Extension
                    [string]::Equals($ext, ".jpg", [System.StringComparison]::OrdinalIgnoreCase) -or
                    [string]::Equals($ext, ".jpeg", [System.StringComparison]::OrdinalIgnoreCase) -or
                    [string]::Equals($ext, ".png", [System.StringComparison]::OrdinalIgnoreCase)
                })
            }
        }

        if ($OnCountUpdate) { . $OnCountUpdate $files.Count }

        if ($null -eq $files -or $files.Count -eq 0) {
            $empty = New-Object System.Windows.Forms.Label
            $empty.Text = "No wallpapers found in DATA\Photos"
            $emptyFont = New-Object System.Drawing.Font("Segoe UI", 12.0)
            $empty.Font = $emptyFont
            $empty.ForeColor = $Colors.TextMuted
            $empty.AutoSize = $true
            $empty.Location = New-Object System.Drawing.Point(0, 40)
            $GalleryPanel.Controls.Add($empty)
            return
        }

        foreach ($f in $files) {
            $card = WP_CreateCard -FileInfo $f -Colors $Colors -OnSelect $OnSelect -OnApply $OnApply
            $GalleryPanel.Controls.Add($card)
        }
    }

    # ==========================================
    # COLLECTION HEADING (with Add button)
    # ==========================================
    $collectionHeader = New-Object System.Windows.Forms.Panel
    $collectionHeader.Name = "WP_CollectionHeader"
    $collectionHeader.Height = 48
    $collectionHeader.BackColor = [System.Drawing.Color]::Transparent
    $collectionHeader.Location = New-Object System.Drawing.Point(0, 0)
    $content.Controls.Add($collectionHeader)

    $collectionTitle = New-Object System.Windows.Forms.Label
    $collectionTitle.Text = "Your collection"
    $collTitleFont = $null
    try {
        $ff = New-Object System.Drawing.FontFamily("Segoe UI Variable Display")
        $collTitleFont = New-Object System.Drawing.Font($ff, 18.0, [System.Drawing.FontStyle]::Bold)
    } catch {
        $collTitleFont = New-Object System.Drawing.Font("Segoe UI", 18.0, [System.Drawing.FontStyle]::Bold)
    }
    $collectionTitle.Font = $collTitleFont
    $collectionTitle.ForeColor = $colors.Text
    $collectionTitle.AutoSize = $true
    $collectionTitle.Location = New-Object System.Drawing.Point(0, 6)
    $collectionHeader.Controls.Add($collectionTitle)

    $countLabel = New-Object System.Windows.Forms.Label
    $countLabel.Name = "WP_CountLabel"
    $countLabel.Text = "0 wallpapers"
    $countFont = New-Object System.Drawing.Font("Segoe UI", 12.5)
    $countLabel.Font = $countFont
    $countLabel.ForeColor = $colors.TextMuted
    $countLabel.AutoSize = $true
    $collectionHeader.Controls.Add($countLabel)

    # Position count label on header resize
    $collectionHeader.add_Resize({
        $lbl = $this.Controls["WP_CountLabel"]
        if ($lbl) {
            $lblX = $this.Width - $lbl.Width
            $lbl.Location = New-Object System.Drawing.Point($lblX, 6)
        }
    })

    # ==========================================
    # GALLERY
    # ==========================================
    $gallery = New-Object System.Windows.Forms.FlowLayoutPanel
    $gallery.Name = "WP_Gallery"
    $gallery.Location = New-Object System.Drawing.Point(0, 56)
    $gallery.AutoSize = $true
    $gallery.BackColor = [System.Drawing.Color]::Transparent
    $gallery.FlowDirection = [System.Windows.Forms.FlowDirection]::LeftToRight
    $gallery.WrapContents = $true
    $gallery.AutoScroll = $false
    $content.Controls.Add($gallery)

    $script:WP_GalleryRef = $gallery

    # ==========================================
    # SELECTED WALLPAPER INFO / APPLY ACTION
    # ==========================================
    $actionPanel = New-Object System.Windows.Forms.Panel
    $actionPanel.Name = "WP_ActionPanel"
    $actionPanel.Height = 72
    $actionPanel.BackColor = [System.Drawing.Color]::Transparent
    $actionPanel.Visible = $false
    $content.Controls.Add($actionPanel)

    $actionIcon = New-Object System.Windows.Forms.PictureBox
    $actionIcon.Size = New-Object System.Drawing.Size(48, 48)
    $actionIcon.Location = New-Object System.Drawing.Point(0, 12)
    $actionIcon.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
    $actionIcon.BackColor = [System.Drawing.Color]::Transparent
    $actionPanel.Controls.Add($actionIcon)

    $actionName = New-Object System.Windows.Forms.Label
    $actionName.Name = "WP_ActionName"
    $actionNameFont = New-Object System.Drawing.Font("Segoe UI", 13.0, [System.Drawing.FontStyle]::Bold)
    $actionName.Font = $actionNameFont
    $actionName.ForeColor = $colors.Text
    $actionName.AutoSize = $true
    $actionName.Location = New-Object System.Drawing.Point(64, 8)
    $actionName.MaximumSize = New-Object System.Drawing.Size(300, 0)
    $actionPanel.Controls.Add($actionName)

    $applyBtn = New-ActionButton -Text "Apply to desktop" -Kind Primary -Height 36 -Width 160 -OnClick {
        if ($script:WP_SelectedPath) {
            try {
                $applied = [bool](Set-GuiWallpaper -ImagePath $script:WP_SelectedPath)
                if ($applied) {
                    Show-ToastNotification -Message "Wallpaper applied successfully." -Type "Success"
                } else {
                    Show-ToastNotification -Message "Failed to apply wallpaper." -Type "Error"
                }
            }
            catch {
                Show-ToastNotification -Message "Failed to apply wallpaper: $($_.Exception.Message)" -Type "Error"
            }
        }
    }
    $applyBtn.Enabled = $false
    $applyBtn.Location = New-Object System.Drawing.Point(64, 36)
    $actionPanel.Controls.Add($applyBtn)

    $script:WP_ApplyBtnRef = $applyBtn
    $script:WP_ActionIconRef = $actionIcon
    $script:WP_ActionNameRef = $actionName

    # ==========================================
    # SELECT ACTION
    # ==========================================
    $script:WP_SelectAction = {
        param($Card)

        # Deselect previous
        if ($script:WP_SelectedCard -and -not $script:WP_SelectedCard.IsDisposed) {
            $script:WP_SelectedCard.Tag["Selected"] = $false
            $check = $script:WP_SelectedCard.Tag["CheckPanel"]
            if ($check) { $check.Visible = $false }
            $script:WP_SelectedCard.Invalidate()
        }

        # Select new
        $script:WP_SelectedCard = $Card
        $Card.Tag["Selected"] = $true
        $check = $Card.Tag["CheckPanel"]
        if ($check) { $check.Visible = $true }
        $Card.Invalidate()

        $script:WP_SelectedPath = $Card.Tag["Path"]

        # Update action panel
        $applyBtn = $script:WP_ApplyBtnRef
        $actionIcon = $script:WP_ActionIconRef
        $actionName = $script:WP_ActionNameRef

        $applyBtn.Enabled = $true
        $fileName = [System.IO.Path]::GetFileNameWithoutExtension($script:WP_SelectedPath)
        $actionName.Text = $fileName

        # Load preview thumbnail for action panel
        try {
            $src = [System.Drawing.Image]::FromFile($script:WP_SelectedPath)
            $thumb = New-Object System.Drawing.Bitmap($src, 48, 48)
            $src.Dispose()
            if ($actionIcon.Image) { $actionIcon.Image.Dispose() }
            $actionIcon.Image = $thumb
        }
        catch { }

        $actionPanel.Visible = $true
        $content.PerformLayout()
    }

    # ==========================================
    # APPLY ACTION
    # ==========================================
    $script:WP_ApplyAction = {
        param($Path)
        try {
            $applied = [bool](Set-GuiWallpaper -ImagePath $Path)
            if ($applied) {
                Show-ToastNotification -Message "Wallpaper applied successfully." -Type "Success"
            } else {
                Show-ToastNotification -Message "Failed to apply wallpaper." -Type "Error"
            }
        }
        catch {
            Show-ToastNotification -Message "Failed to apply wallpaper: $($_.Exception.Message)" -Type "Error"
        }
    }

    # ==========================================
    # COUNT UPDATE ACTION
    # ==========================================
    $script:WP_CountUpdateAction = {
        param($Count)
        $lbl = $collectionHeader.Controls["WP_CountLabel"]
        if ($lbl) {
            if ($Count -eq 1) { $lbl.Text = "1 wallpaper" }
            else { $lbl.Text = "$Count wallpapers" }
        }
    }

    # ==========================================
    # INITIAL BUILD
    # ==========================================
    WP_BuildGallery -GalleryPanel $gallery -Colors $colors `
        -OnSelect $script:WP_SelectAction `
        -OnApply $script:WP_ApplyAction `
        -OnCountUpdate $script:WP_CountUpdateAction

    # ==========================================
    # RESPONSIVE LAYOUT
    # ==========================================
    $content.add_Resize({
        $gallery = $this.Controls["WP_Gallery"]
        $collHeader = $this.Controls["WP_CollectionHeader"]
        $actionP = $this.Controls["WP_ActionPanel"]

        $cw = $this.ClientSize.Width
        if ($gallery) { $gallery.Width = $cw }
        if ($collHeader) { $collHeader.Width = $cw }
        if ($actionP) { $actionP.Width = $cw }
    })

    # Ensure header button positioned initially
    $cw = $content.ClientSize.Width
    $collectionHeader.Width = $cw
    $gallery.Width = $cw
    $actionPanel.Width = $cw

    $ContentPanel.Controls.Add($root)
}