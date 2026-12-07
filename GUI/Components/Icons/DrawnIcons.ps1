<#
.SYNOPSIS
    Strawberry Windows - Drawn Icons.
    Crisp, theme-tintable glyph bitmaps drawn with GDI+ so the UI never depends on
    missing icon assets. All icons are drawn on a transparent background.
#>

Add-Type -AssemblyName System.Drawing

function New-DrawnIconPen {
    param([System.Drawing.Color]$Color, [float]$Width = 2.2)

    $pen = New-Object System.Drawing.Pen($Color, $Width)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    return $pen
}

# Draws a rounded rectangle outline path and returns the GraphicsPath.
function Get-RoundedRectPath {
    param([System.Drawing.Rectangle]$Rect, [int]$Radius)

    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    if ($Radius -le 0) {
        $path.AddRectangle($Rect)
        return $path
    }
    $d = $Radius * 2
    $path.AddArc($Rect.X, $Rect.Y, $d, $d, 180, 90)
    $path.AddArc($Rect.Right - $d, $Rect.Y, $d, $d, 270, 90)
    $path.AddArc($Rect.Right - $d, $Rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($Rect.X, $Rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

# Creates a drawn icon bitmap. $Name: plus, refresh, edit, remove, check, install,
# link, globe, chevronDown.
function New-DrawnIconBitmap {
    param(
        [string]$Name,
        [int]$Size = 24,
        [System.Drawing.Color]$Color
    )

    $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $c = $Size / 2
    $pen = New-DrawnIconPen -Color $Color -Width ([math]::Max(1.6, $Size * 0.10))
    $brush = New-Object System.Drawing.SolidBrush($Color)

    switch ($Name) {
        "plus" {
            $bar = [math]::Max(2, [int]($Size * 0.28))
            $half = [int]($bar / 2)
            $g.FillRectangle($brush, $c - $half, $c - [int]($bar / 2), $bar, [int]($Size * 0.55))
            $g.FillRectangle($brush, $c - [int]($Size * 0.55), $c - $half, [int]($Size * 0.55), $bar)
        }
        "refresh" {
            $r = [int]($Size * 0.34)
            $d = $r * 2
            $start = 30.0
            $sweep = -280.0
            $g.DrawArc($pen, $c - $r, $c - $r, $d, $d, $start, $sweep)
            $rad = [math]::PI / 180.0
            $endA = ($start + $sweep) * $rad
            $endX = $c + $r * [math]::Cos($endA)
            $endY = $c + $r * [math]::Sin($endA)
            # CCW tangent at end point
            $tx = -[math]::Sin($endA)
            $ty = [math]::Cos($endA)
            $len = $Size * 0.22
            $g.DrawLine($pen, [float]$endX, [float]$endY, [float]($endX - $tx * $len), [float]($endY - $ty * $len))
            $px = -$ty
            $py = $tx
            $w = $Size * 0.14
            $g.DrawLine($pen, [float]$endX, [float]$endY, [float]($endX + $px * $w), [float]($endY + $py * $w))
            $g.DrawLine($pen, [float]$endX, [float]$endY, [float]($endX - $px * $w), [float]($endY - $py * $w))
        }
        "edit" {
            $g.DrawLine($pen, $c - 6, $c + 6, $c + 6, $c - 6)
            $g.FillPolygon($brush, @(
                [System.Drawing.PointF]([float]($c + 5.5), [float]($c - 6.5)),
                [System.Drawing.PointF]([float]($c + 8.5), [float]($c - 3.5)),
                [System.Drawing.PointF]([float]($c + 6.5), [float]($c - 1.5))
            ))
        }
        "remove" {
            $pad = $Size * 0.22
            $g.DrawLine($pen, $c - $pad, $c - $pad, $c + $pad, $c + $pad)
            $g.DrawLine($pen, $c + $pad, $c - $pad, $c - $pad, $c + $pad)
        }
        "check" {
            $g.DrawLines($pen, @(
                [System.Drawing.PointF]([float]($c - 5), [float]($c)),
                [System.Drawing.PointF]([float]($c - 1), [float]($c + 3)),
                [System.Drawing.PointF]([float]($c + 5), [float]($c - 4))
            ))
        }
        "install" {
            $g.DrawLine($pen, $c, $c - 5, $c, $c + 3)
            $g.DrawLine($pen, $c, $c + 3, $c - 5, $c - 1)
            $g.DrawLine($pen, $c, $c + 3, $c + 5, $c - 1)
        }
        "link" {
            $r = [int]($Size * 0.22)
            $g.DrawEllipse($pen, $c - 9 - $r / 2, $c - $r / 2, $r, $r)
            $g.DrawEllipse($pen, $c + 9 - $r / 2, $c - $r / 2, $r, $r)
            $g.DrawLine($pen, $c - 5, $c, $c + 5, $c)
        }
        "globe" {
            $r = [int]($Size * 0.36)
            $g.DrawEllipse($pen, $c - $r, $c - $r, $r * 2, $r * 2)
            $g.DrawLine($pen, $c - $r, $c, $c + $r, $c)
            $g.DrawArc($pen, $c - [int]($r * 0.6), $c - [int]($r * 0.7), [int]($r * 1.2), [int]($r * 1.4), 180, 180)
        }
        "chevronDown" {
            $g.DrawLine($pen, $c - 5, $c - 2, $c, $c + 3)
            $g.DrawLine($pen, $c, $c + 3, $c + 5, $c - 2)
        }
        "chevronUp" {
            $g.DrawLine($pen, $c - 5, $c + 2, $c, $c - 3)
            $g.DrawLine($pen, $c, $c - 3, $c + 5, $c + 2)
        }
        "toggleOn" {
            $r = [int]($Size * 0.34)
            $g.FillEllipse($brush, $c - $r, $c - $r, $r * 2, $r * 2)
            $whitePen = New-DrawnIconPen -Color [System.Drawing.Color]::White -Width ([math]::Max(1.6, $Size * 0.10))
            $g.DrawLines($whitePen, @(
                [System.Drawing.PointF]([float]($c - [int]($r * 0.45)), [float]($c)),
                [System.Drawing.PointF]([float]($c - [int]($r * 0.15)), [float]($c + [int]($r * 0.35))),
                [System.Drawing.PointF]([float]($c + [int]($r * 0.5)), [float]($c - [int]($r * 0.45)))
            ))
            $whitePen.Dispose()
        }
        "toggleOff" {
            $r = [int]($Size * 0.34)
            $g.DrawEllipse($pen, $c - $r, $c - $r, $r * 2, $r * 2)
            $pad = [int]($r * 0.65)
            $g.DrawLine($pen, $c - $pad, $c - $pad, $c + $pad, $c + $pad)
        }
        "cloud" {
            $g.FillEllipse($brush, $c - 7, $c - 4, 7, 7)
            $g.FillEllipse($brush, $c - 3, $c - 7, 7, 7)
            $g.FillEllipse($brush, $c + 1, $c - 4, 7, 7)
        }
        "folder" {
            $g.DrawArc($pen, $c - 7, $c - 2, 10, 6, 180, 180)
            $g.DrawLine($pen, $c - 7, $c + 1, $c - 2, $c + 1)
            $g.DrawLine($pen, $c + 3, $c + 1, $c + 7, $c + 1)
            $g.DrawLine($pen, $c - 2, $c + 1, $c - 2, $c - 4)
            $g.DrawLine($pen, $c - 2, $c - 4, $c + 7, $c - 4)
        }
        default {
            $g.DrawLine($pen, $c - 5, $c - 5, $c + 5, $c + 5)
            $g.DrawLine($pen, $c + 5, $c - 5, $c - 5, $c + 5)
        }
    }

    $pen.Dispose()
    $brush.Dispose()
    $g.Dispose()
    return $bmp
}
