param([string]$SourceDirectory = (Join-Path $PSScriptRoot '../art_sources'))

Add-Type -AssemblyName System.Drawing
$outputDirectory = Join-Path $PSScriptRoot '../assets'

function Export-Character {
    param([string]$Source, [System.Drawing.Rectangle]$Crop, [string]$Destination,
          [int[][]]$InteriorSeeds)
    $original = [System.Drawing.Bitmap]::new($Source)
    $bitmap = $original.Clone($Crop, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $original.Dispose()
    $width = $bitmap.Width
    $height = $bitmap.Height
    $eligible = [bool[,]]::new($width, $height)
    $seen = [bool[,]]::new($width, $height)
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            $pixel = $bitmap.GetPixel($x, $y)
            $minimum = [Math]::Min([int]$pixel.R, [Math]::Min([int]$pixel.G, [int]$pixel.B))
            $maximum = [Math]::Max([int]$pixel.R, [Math]::Max([int]$pixel.G, [int]$pixel.B))
            $eligible[$x, $y] = $minimum -ge 225 -and ($maximum - $minimum) -le 25
        }
    }
    $queue = [System.Collections.Generic.Queue[int]]::new()
    for ($x = 0; $x -lt $width; $x++) {
        $queue.Enqueue($x)
        $queue.Enqueue(($height - 1) * $width + $x)
    }
    for ($y = 0; $y -lt $height; $y++) {
        $queue.Enqueue($y * $width)
        $queue.Enqueue($y * $width + $width - 1)
    }
    foreach ($seed in $InteriorSeeds) {
        $sx = $seed[0] - $Crop.X
        $sy = $seed[1] - $Crop.Y
        if ($sx -ge 0 -and $sx -lt $width -and $sy -ge 0 -and $sy -lt $height) {
            $queue.Enqueue($sy * $width + $sx)
        }
    }
    while ($queue.Count -gt 0) {
        $index = $queue.Dequeue()
        $x = $index % $width
        $y = [int][Math]::Floor($index / [double]$width)
        if ($seen[$x, $y] -or -not $eligible[$x, $y]) { continue }
        $seen[$x, $y] = $true
        $bitmap.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
        if ($x -gt 0) { $queue.Enqueue($index - 1) }
        if ($x + 1 -lt $width) { $queue.Enqueue($index + 1) }
        if ($y -gt 0) { $queue.Enqueue($index - $width) }
        if ($y + 1 -lt $height) { $queue.Enqueue($index + $width) }
    }
    $bounds = [System.Drawing.Rectangle]::Empty
    $minX = $width; $minY = $height; $maxX = 0; $maxY = 0
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            if (-not $seen[$x, $y]) {
                $minX = [Math]::Min($minX, $x); $minY = [Math]::Min($minY, $y)
                $maxX = [Math]::Max($maxX, $x); $maxY = [Math]::Max($maxY, $y)
            }
        }
    }
    $bounds = [System.Drawing.Rectangle]::new($minX, $minY, $maxX - $minX + 1, $maxY - $minY + 1)
    $trimmed = $bitmap.Clone($bounds, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $trimmed.Save($Destination, [System.Drawing.Imaging.ImageFormat]::Png)
    $trimmed.Dispose()
    $bitmap.Dispose()
}

Export-Character -Source (Join-Path $SourceDirectory '1798025539559.jpeg') `
    -Crop ([System.Drawing.Rectangle]::new(60, 42, 245, 397)) `
    -Destination (Join-Path $outputDirectory 'karen_character.png') `
    -InteriorSeeds @(@(140,254), @(183,254), @(151,270), @(180,270))
Export-Character -Source (Join-Path $SourceDirectory '1798025533965.jpeg') `
    -Crop ([System.Drawing.Rectangle]::new(25, 50, 275, 380)) `
    -Destination (Join-Path $outputDirectory 'sponge_character.png') `
    -InteriorSeeds @()

# Isolate Sandy's face from the supplied portrait. The suit and helmet are
# drawn separately so the portrait's frame and pink backdrop stay out.
$source = [System.Drawing.Bitmap]::new((Join-Path $SourceDirectory '1798025616930.png'))
$portrait = [System.Drawing.Bitmap]::new(480, 480)
$graphics = [System.Drawing.Graphics]::FromImage($portrait)
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.DrawImage($source, [System.Drawing.Rectangle]::new(0,0,480,480),
    [System.Drawing.Rectangle]::new(95,72,150,145), [System.Drawing.GraphicsUnit]::Pixel)
$graphics.Dispose()
$mask = [System.Drawing.Drawing2D.GraphicsPath]::new()
$mask.StartFigure()
$mask.AddBezier(148,82, 140,55, 142,23, 164,24)
$mask.AddBezier(164,24, 195,25, 192,57, 180,82)
$mask.AddBezier(180,82, 238,89, 282,99, 321,111)
$mask.AddBezier(321,111, 363,85, 422,85, 425,108)
$mask.AddBezier(425,108, 428,129, 401,144, 379,147)
$mask.AddBezier(379,147, 365,162, 359,184, 365,202)
$mask.AddBezier(365,202, 401,222, 418,254, 405,290)
$mask.AddBezier(405,290, 371,342, 316,402, 269,424)
$mask.AddBezier(269,424, 248,434, 233,431, 217,421)
$mask.AddBezier(217,421, 177,397, 140,362, 107,326)
$mask.AddBezier(107,326, 62,279, 39,246, 40,217)
$mask.AddBezier(40,217, 44,186, 79,171, 117,181)
$mask.AddBezier(117,181, 135,150, 140,113, 148,82)
$mask.CloseFigure()
$face = [System.Drawing.Bitmap]::new(480,480,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($face)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$brush = [System.Drawing.TextureBrush]::new($portrait)
$graphics.FillPath($brush, $mask)
$graphics.Dispose()
for ($y = 0; $y -lt 280; $y++) {
    for ($x = 0; $x -lt 480; $x++) {
        if ($x -ge 150 -and $x -le 340 -and $y -ge 110) { continue }
        $pixel = $face.GetPixel($x, $y)
        if ($pixel.R -gt 1.25 * $pixel.G -and $pixel.B -gt 1.1 * $pixel.G) {
            $face.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
        }
    }
}
$face.Save((Join-Path $outputDirectory 'sandy_face.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$brush.Dispose(); $graphics.Dispose(); $face.Dispose(); $mask.Dispose()
$portrait.Dispose(); $source.Dispose()
