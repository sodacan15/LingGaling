# Generates the LingGaling brand assets from one vector drawing:
#   - Android launcher icons (mipmap-*)
#   - iOS AppIcon.appiconset PNGs
#   - web icons + favicon
#   - app/assets/brand/logo.png for the in-app header
#
# The mark is the leaf + pulse logo from the design bible: a white leaf
# outline and a cyan pulse on a green badge. Run from the repository root:
#   powershell -ExecutionPolicy Bypass -File tool/generate_brand_assets.ps1

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'app'
$brandDir = Join-Path $app 'assets\brand'
New-Item -ItemType Directory -Force $brandDir | Out-Null

$green = [System.Drawing.Color]::FromArgb(255, 29, 158, 117) # #1D9E75
$peach = [System.Drawing.Color]::FromArgb(255, 254, 201, 183) # #FEC9B7
$white = [System.Drawing.Color]::White

function New-Mark {
  $bmp = New-Object System.Drawing.Bitmap(1024, 1024)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.Clear([System.Drawing.Color]::Transparent)

  # Leaf outline: pointed top, heart-like bottom with a stem notch.
  $leaf = New-Object System.Drawing.Drawing2D.GraphicsPath
  $leaf.StartFigure()
  $leaf.AddBezier(512, 170, 380, 200, 240, 360, 230, 540)
  $leaf.AddBezier(230, 540, 220, 720, 350, 800, 470, 790)
  $leaf.AddBezier(470, 790, 500, 787, 508, 770, 512, 740)
  $leaf.AddBezier(512, 740, 516, 770, 524, 787, 554, 790)
  $leaf.AddBezier(554, 790, 674, 800, 804, 720, 794, 540)
  $leaf.AddBezier(794, 540, 784, 360, 644, 200, 512, 170)

  # Stem.
  $leaf.StartFigure()
  $leaf.AddLine(512, 740, 512, 905)

  $leafPen = New-Object System.Drawing.Pen($white, 30)
  $leafPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $leafPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $leafPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($leafPen, $leaf)

  # Pulse line (ECG).
  $points = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(280, 555),
    [System.Drawing.PointF]::new(400, 555),
    [System.Drawing.PointF]::new(420, 555),
    [System.Drawing.PointF]::new(435, 480),
    [System.Drawing.PointF]::new(450, 555),
    [System.Drawing.PointF]::new(470, 555),
    [System.Drawing.PointF]::new(485, 375),
    [System.Drawing.PointF]::new(505, 640),
    [System.Drawing.PointF]::new(525, 470),
    [System.Drawing.PointF]::new(540, 555),
    [System.Drawing.PointF]::new(555, 555),
    [System.Drawing.PointF]::new(568, 510),
    [System.Drawing.PointF]::new(580, 555),
    [System.Drawing.PointF]::new(595, 555),
    [System.Drawing.PointF]::new(605, 528),
    [System.Drawing.PointF]::new(615, 555),
    [System.Drawing.PointF]::new(744, 555)
  )
  $pulse = New-Object System.Drawing.Drawing2D.GraphicsPath
  $pulse.AddLines($points)

  $pulsePen = New-Object System.Drawing.Pen($peach, 26)
  $pulsePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pulsePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pulsePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($pulsePen, $pulse)

  # End dots.
  $dot = New-Object System.Drawing.SolidBrush($peach)
  $g.FillEllipse($dot, 280 - 17, 555 - 17, 34, 34)
  $g.FillEllipse($dot, 744 - 17, 555 - 17, 34, 34)

  $dot.Dispose()
  $pulsePen.Dispose()
  $pulse.Dispose()
  $leafPen.Dispose()
  $leaf.Dispose()
  $g.Dispose()
  return $bmp
}

function Save-Icon {
  param(
    [System.Drawing.Bitmap]$Mark,
    [string]$Path,
    [int]$Size
  )
  $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear($green)
  $g.DrawImage($Mark, 0, 0, $Size, $Size)
  $g.Dispose()
  $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

$mark = New-Mark

# Header logo (the Flutter header clips it to a rounded square).
Save-Icon -Mark $mark -Path (Join-Path $brandDir 'logo.png') -Size 512

# Android launcher icons.
$android = [ordered]@{
  'mipmap-mdpi'    = 48
  'mipmap-hdpi'    = 72
  'mipmap-xhdpi'   = 96
  'mipmap-xxhdpi'  = 144
  'mipmap-xxxhdpi' = 192
}
foreach ($key in $android.Keys) {
  $dir = Join-Path $app "android\app\src\main\res\$key"
  Save-Icon -Mark $mark -Path (Join-Path $dir 'ic_launcher.png') -Size $android[$key]
}

# iOS AppIcon set (sizes match Contents.json).
$iosDir = Join-Path $app 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$ios = [ordered]@{
  'Icon-App-20x20@1x.png'     = 20
  'Icon-App-20x20@2x.png'     = 40
  'Icon-App-20x20@3x.png'     = 60
  'Icon-App-29x29@1x.png'     = 29
  'Icon-App-29x29@2x.png'     = 58
  'Icon-App-29x29@3x.png'     = 87
  'Icon-App-40x40@1x.png'     = 40
  'Icon-App-40x40@2x.png'     = 80
  'Icon-App-40x40@3x.png'     = 120
  'Icon-App-60x60@2x.png'     = 120
  'Icon-App-60x60@3x.png'     = 180
  'Icon-App-76x76@1x.png'     = 76
  'Icon-App-76x76@2x.png'     = 152
  'Icon-App-83.5x83.5@2x.png' = 167
  'Icon-App-1024x1024@1x.png' = 1024
}
foreach ($key in $ios.Keys) {
  Save-Icon -Mark $mark -Path (Join-Path $iosDir $key) -Size $ios[$key]
}

# Web icons.
$webIcons = Join-Path $app 'web\icons'
Save-Icon -Mark $mark -Path (Join-Path $webIcons 'Icon-192.png') -Size 192
Save-Icon -Mark $mark -Path (Join-Path $webIcons 'Icon-512.png') -Size 512
Save-Icon -Mark $mark -Path (Join-Path $webIcons 'Icon-maskable-192.png') -Size 192
Save-Icon -Mark $mark -Path (Join-Path $webIcons 'Icon-maskable-512.png') -Size 512
Save-Icon -Mark $mark -Path (Join-Path $app 'web\favicon.png') -Size 32

$mark.Dispose()
Write-Host 'Brand assets generated.'

