<#
.SYNOPSIS
    Strawberry Windows - Wallpapers View.
    Gallery-style wallpaper selector. Loads images from DATA/Photos via the
    Get-GuiWallpapers backend and applies the chosen wallpaper with Set-GuiWallpaper.
    Includes a bottom toolbar with an Add wallpaper button that copies an image
    into DATA\Photos.
#>

# Load shared services and backend integration
. (Join-Path $PSScriptRoot "..\..\Services\ApplicationTheme\ApplicationThemeColors.ps1")
. (Join-Path $PSScriptRoot "..\..\Integration\Backend\Wallpapers\WallpapersIntegration.ps1")

# ==========================================
# LOAD SHARED PATHS (DataFolder / PhotosFolder)
# ==========================================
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
    $script:WP_ThumbSize = 160
    $script:WP_CardSize = New-Object System.Drawing.Size(200, 250)
    $script:WP_ImagePaths = @()

    # ==========================================
    # HEADER
    # ==========================================
    $header = New-Object System.Windows.Forms.Panel
    $header.Dock = [System.Windows.Forms.DockStyle]::Top
    $header.Height = 64
    $header.BackColor = $colors.Background

    $title = New-Object System.Windows.Forms.Label
    $title.Text = "Wallpapers"
    $title.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $title.ForeColor = $colors.Text
    $title.AutoSize = $true
    $title.Location = New-Object System.Drawing.Point(20, 14)

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "Double-click a background to apply it"
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $subtitle.ForeColor = $colors.TextMuted
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(20, 38)

    $header.Controls.Add($title)
    $header.Controls.Add($subtitle)

    # Gallery container
    $gallery = New-Object System.Windows.Forms.FlowLayoutPanel
    $gallery.Name = "WP_Gallery"
    $gallery.Dock = [System.Windows.Forms.DockStyle]::Fill
    $gallery.BackColor = $colors.Background
    $gallery.AutoScroll = $true
    $gallery.FlowDirection = [System.Windows.Forms.FlowDirection]::LeftToRight
    $gallery.WrapContents = $true
    $gallery.Padding = New-Object System.Windows.Forms.Padding(20, 20, 20, 20)

    # ==========================================
    # BUILD GALLERY INLINE
    # ==========================================
    $files = @()
    if (Get-Command Get-GuiWallpapers -ErrorAction SilentlyContinue) {
        $files = @(Get-GuiWallpapers)
    }

    # Fallback: scan DATA\Photos directly if backend returned nothing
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

    if ($null -eq $files -or $files.Count -eq 0) {
        $empty = New-Object System.Windows.Forms.Label
        $empty.Text = "No wallpapers found in DATA\Photos"
        $empty.Font = New-Object System.Drawing.Font("Segoe UI", 10)
        $empty.ForeColor = $colors.TextMuted
        $empty.AutoSize = $true
        $empty.Location = New-Object System.Drawing.Point(20, 20)
        $gallery.Controls.Add($empty)
    }
    else {
        foreach ($f in $files) {
            $card = New-Object System.Windows.Forms.Panel
            $card.Size = $script:WP_CardSize
            $card.BackColor = $colors.Surface
            $card.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
            $card.Tag = $f.FullName
            $card.Cursor = [System.Windows.Forms.Cursors]::Hand
            $card.Margin = New-Object System.Windows.Forms.Padding(10)

            $pic = New-Object System.Windows.Forms.PictureBox
            $pic.Size = New-Object System.Drawing.Size($script:WP_ThumbSize, $script:WP_ThumbSize)
            $pic.Location = New-Object System.Drawing.Point(20, 14)
            $pic.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
            $pic.BorderStyle = [System.Windows.Forms.BorderStyle]::None
            $pic.Cursor = [System.Windows.Forms.Cursors]::Hand
            $pic.Tag = $f.FullName

            try {
                $source = [System.Drawing.Image]::FromFile($f.FullName)
                $thumb = New-Object System.Drawing.Bitmap($source, $script:WP_ThumbSize, $script:WP_ThumbSize)
                $source.Dispose()
                $pic.Image = $thumb
                $script:WP_ImagePaths += $thumb
            }
            catch {
                $pic.Image = $null
                $pic.BackColor = $colors.DisabledBg
            }

            $name = New-Object System.Windows.Forms.Label
            $name.Text = $f.BaseName
            $name.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
            $name.ForeColor = $colors.Text
            $name.AutoSize = $false
            $name.Size = New-Object System.Drawing.Size(160, 34)
            $name.Location = New-Object System.Drawing.Point(20, 182)
            $name.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
            $name.Cursor = [System.Windows.Forms.Cursors]::Hand
            $name.Tag = $f.FullName
            $name.AutoEllipsis = $true

            $clickHandler = {
                param($s, $ev)
                if ($script:WP_SelectedCard -ne $null) {
                    $script:WP_SelectedCard.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
                }
                $script:WP_SelectedCard = $s
                $s.BorderStyle = [System.Windows.Forms.BorderStyle]::Fixed3D
            }

            $doubleClickHandler = {
                param($s, $ev)
                $path = $s.Tag
                if (-not [string]::IsNullOrWhiteSpace($path)) {
                    if (Get-Command Set-GuiWallpaper -ErrorAction SilentlyContinue) {
                        try {
                            $applied = [bool](Set-GuiWallpaper -ImagePath $path)
                            if ($applied) {
                                [System.Windows.Forms.MessageBox]::Show(
                                    "Wallpaper applied successfully.",
                                    "Wallpapers",
                                    [System.Windows.Forms.MessageBoxButtons]::OK,
                                    [System.Windows.Forms.MessageBoxIcon]::Information
                                ) | Out-Null
                            }
                            else {
                                [System.Windows.Forms.MessageBox]::Show(
                                    "Failed to apply wallpaper.",
                                    "Wallpapers",
                                    [System.Windows.Forms.MessageBoxButtons]::OK,
                                    [System.Windows.Forms.MessageBoxIcon]::Error
                                ) | Out-Null
                            }
                        }
                        catch {
                            [System.Windows.Forms.MessageBox]::Show(
                                "Failed to apply wallpaper:`n$($_.Exception.Message)",
                                "Wallpapers",
                                [System.Windows.Forms.MessageBoxButtons]::OK,
                                [System.Windows.Forms.MessageBoxIcon]::Error
                            ) | Out-Null
                        }
                    }
                }
            }

            $card.Add_Click($clickHandler)
            $pic.Add_Click($clickHandler)
            $name.Add_Click($clickHandler)

            $card.Add_DoubleClick($doubleClickHandler)
            $pic.Add_DoubleClick($doubleClickHandler)
            $name.Add_DoubleClick($doubleClickHandler)

            $card.Controls.Add($pic)
            $card.Controls.Add($name)

            $gallery.Controls.Add($card)
        }
    }

    # Store references for rebuild
    $script:WP_GalleryRef = $gallery
    $script:WP_ColorsRef = $colors
    $script:WP_FilesRef = $files

    # ==========================================
    # BOTTOM TOOLBAR - ADD WALLPAPER
    # ==========================================
    $bottomToolbar = New-Object System.Windows.Forms.Panel
    $bottomToolbar.Name = "WP_BottomToolbar"
    $bottomToolbar.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $bottomToolbar.Height = 44
    $bottomToolbar.BackColor = $colors.Surface
    $bottomToolbar.Padding = New-Object System.Windows.Forms.Padding(10)

    $addBtn = New-Object System.Windows.Forms.Button
    $addBtn.Text = "Add wallpaper"
    $addBtn.Size = New-Object System.Drawing.Size(120, 30)
    $addBtn.Location = New-Object System.Drawing.Point(10, 6)
    $addBtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $addBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $addBtn.BackColor = $colors.Accent
    $addBtn.ForeColor = $colors.TextOnAccent
    $addBtn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $addBtn.FlatAppearance.BorderSize = 0

    $addBtn.Add_Click({
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = "Select wallpaper image"
        $dlg.Filter = "Image files (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png|All files (*.*)|*.*"
        $dlg.Multiselect = $false

        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $sourcePath = $dlg.FileName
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

                # Rebuild gallery inline
                $gallery = $script:WP_GalleryRef
                $colors = $script:WP_ColorsRef
                $gallery.Controls.Clear()

                $files = @()
                if (Get-Command Get-GuiWallpapers -ErrorAction SilentlyContinue) {
                    $files = @(Get-GuiWallpapers)
                }

                if ($null -eq $files -or $files.Count -eq 0) {
                    $empty = New-Object System.Windows.Forms.Label
                    $empty.Text = "No wallpapers found in DATA\Photos"
                    $empty.Font = New-Object System.Drawing.Font("Segoe UI", 10)
                    $empty.ForeColor = $colors.TextMuted
                    $empty.AutoSize = $true
                    $empty.Location = New-Object System.Drawing.Point(20, 20)
                    $gallery.Controls.Add($empty)
                }
                else {
                    foreach ($f in $files) {
                        $card = New-Object System.Windows.Forms.Panel
                        $card.Size = $script:WP_CardSize
                        $card.BackColor = $colors.Surface
                        $card.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
                        $card.Tag = $f.FullName
                        $card.Cursor = [System.Windows.Forms.Cursors]::Hand
                        $card.Margin = New-Object System.Windows.Forms.Padding(10)

                        $pic = New-Object System.Windows.Forms.PictureBox
                        $pic.Size = New-Object System.Drawing.Size($script:WP_ThumbSize, $script:WP_ThumbSize)
                        $pic.Location = New-Object System.Drawing.Point(20, 14)
                        $pic.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
                        $pic.BorderStyle = [System.Windows.Forms.BorderStyle]::None
                        $pic.Cursor = [System.Windows.Forms.Cursors]::Hand
                        $pic.Tag = $f.FullName

                        try {
                            $source = [System.Drawing.Image]::FromFile($f.FullName)
                            $thumb = New-Object System.Drawing.Bitmap($source, $script:WP_ThumbSize, $script:WP_ThumbSize)
                            $source.Dispose()
                            $pic.Image = $thumb
                            $script:WP_ImagePaths += $thumb
                        }
                        catch {
                            $pic.Image = $null
                            $pic.BackColor = $colors.DisabledBg
                        }

                        $name = New-Object System.Windows.Forms.Label
                        $name.Text = $f.BaseName
                        $name.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
                        $name.ForeColor = $colors.Text
                        $name.AutoSize = $false
                        $name.Size = New-Object System.Drawing.Size(160, 34)
                        $name.Location = New-Object System.Drawing.Point(20, 182)
                        $name.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
                        $name.Cursor = [System.Windows.Forms.Cursors]::Hand
                        $name.Tag = $f.FullName
                        $name.AutoEllipsis = $true

                        $clickHandler = {
                            param($s, $ev)
                            if ($script:WP_SelectedCard -ne $null) {
                                $script:WP_SelectedCard.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
                            }
                            $script:WP_SelectedCard = $s
                            $s.BorderStyle = [System.Windows.Forms.BorderStyle]::Fixed3D
                        }

                        $doubleClickHandler = {
                            param($s, $ev)
                            $path = $s.Tag
                            if (-not [string]::IsNullOrWhiteSpace($path)) {
                                if (Get-Command Set-GuiWallpaper -ErrorAction SilentlyContinue) {
                                    try {
                                        $applied = [bool](Set-GuiWallpaper -ImagePath $path)
                                        if ($applied) {
                                            [System.Windows.Forms.MessageBox]::Show(
                                                "Wallpaper applied successfully.",
                                                "Wallpapers",
                                                [System.Windows.Forms.MessageBoxButtons]::OK,
                                                [System.Windows.Forms.MessageBoxIcon]::Information
                                            ) | Out-Null
                                        }
                                        else {
                                            [System.Windows.Forms.MessageBox]::Show(
                                                "Failed to apply wallpaper.",
                                                "Wallpapers",
                                                [System.Windows.Forms.MessageBoxButtons]::OK,
                                                [System.Windows.Forms.MessageBoxIcon]::Error
                                            ) | Out-Null
                                        }
                                    }
                                    catch {
                                        [System.Windows.Forms.MessageBox]::Show(
                                            "Failed to apply wallpaper:`n$($_.Exception.Message)",
                                            "Wallpapers",
                                            [System.Windows.Forms.MessageBoxButtons]::OK,
                                            [System.Windows.Forms.MessageBoxIcon]::Error
                                        ) | Out-Null
                                    }
                                }
                            }
                        }

                        $card.Add_Click($clickHandler)
                        $pic.Add_Click($clickHandler)
                        $name.Add_Click($clickHandler)

                        $card.Add_DoubleClick($doubleClickHandler)
                        $pic.Add_DoubleClick($doubleClickHandler)
                        $name.Add_DoubleClick($doubleClickHandler)

                        $card.Controls.Add($pic)
                        $card.Controls.Add($name)

                        $gallery.Controls.Add($card)
                    }
                }

                $script:WP_SelectedCard = $null
            }
            catch {
                [System.Windows.Forms.MessageBox]::Show(
                    "Failed to add wallpaper:`n$($_.Exception.Message)",
                    "Wallpapers",
                    [System.Windows.Forms.MessageBoxButtons]::OK,
                    [System.Windows.Forms.MessageBoxIcon]::Error
                ) | Out-Null
            }
        }
    })

    $bottomToolbar.Controls.Add($addBtn)

    # ==========================================
    # ASSEMBLE - header top, gallery fill, toolbar bottom
    # ==========================================
    $ContentPanel.Controls.Add($header)
    $ContentPanel.Controls.Add($gallery)
    $ContentPanel.Controls.Add($bottomToolbar)
}
