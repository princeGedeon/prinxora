$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$output = Join-Path $root 'assets\brand'
New-Item -ItemType Directory -Force $output | Out-Null
# Raster counterpart of assets/brand/prinxora.svg. No external fonts or images.
foreach ($transparent in @($false, $true)) {
  $bitmap = New-Object System.Drawing.Bitmap 1024,1024
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  if ($transparent) { $graphics.Clear([System.Drawing.Color]::Transparent) }
  else { $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml('#171D2C')) }
  $letter = New-Object System.Drawing.Drawing2D.GraphicsPath
  $letter.FillMode = [System.Drawing.Drawing2D.FillMode]::Alternate
  $letter.StartFigure()
  $letter.AddLine(288,776,288,248)
  $letter.AddLine(288,248,530,248)
  $letter.AddBezier(530,248,668,248,746,320,746,434)
  $letter.AddBezier(746,434,746,548,662,622,530,622)
  $letter.AddLine(530,622,400,622)
  $letter.AddLine(400,622,400,776)
  $letter.CloseFigure()
  $letter.StartFigure()
  $letter.AddLine(400,354,400,516)
  $letter.AddLine(400,516,526,516)
  $letter.AddBezier(526,516,598,516,634,488,634,434)
  $letter.AddBezier(634,434,634,380,598,354,526,354)
  $letter.CloseFigure()
  $brush = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#B4A3FF'))
  $graphics.FillPath($brush, $letter)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.ColorTranslator]::FromHtml('#6ACCB2')),50
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $points = [System.Drawing.PointF[]]@((New-Object System.Drawing.PointF 470,738),(New-Object System.Drawing.PointF 568,660),(New-Object System.Drawing.PointF 662,710),(New-Object System.Drawing.PointF 782,560))
  $graphics.DrawLines($pen, $points)
  $mint = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#6ACCB2'))
  $graphics.FillEllipse($mint,752,530,60,60)
  $name = if ($transparent) { 'prinxora-foreground.png' } else { 'prinxora.png' }
  $bitmap.Save((Join-Path $output $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $letter.Dispose()
  $brush.Dispose()
  $mint.Dispose()
  $pen.Dispose()
  $graphics.Dispose()
  $bitmap.Dispose()
}
Write-Output 'Prinxora brand PNGs generated from the vector design.'
