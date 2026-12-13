Add-Type -AssemblyName System.Drawing

$outputDir = Join-Path $PSScriptRoot "..\assets"
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
$width = 1200
$height = 675

function New-Brush([int]$r, [int]$g, [int]$b) {
    return [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb($r, $g, $b))
}

function Draw-Text($graphics, [string]$text, [float]$x, [float]$y, [float]$size, [System.Drawing.Brush]$brush, [bool]$bold = $false) {
    $style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $font = [System.Drawing.Font]::new("Segoe UI", $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
    $graphics.DrawString($text, $font, $brush, $x, $y)
    $font.Dispose()
}

function Get-RoundedPath([System.Drawing.Rectangle]$rect, [int]$radius) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $radius * 2
    $path.AddArc($rect.X, $rect.Y, $diameter, $diameter, 180, 90)
    $path.AddArc($rect.Right - $diameter, $rect.Y, $diameter, $diameter, 270, 90)
    $path.AddArc($rect.Right - $diameter, $rect.Bottom - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Fill-RoundedRectangle($graphics, [System.Drawing.Brush]$brush, [System.Drawing.Rectangle]$rect, [int]$radius) {
    $path = Get-RoundedPath $rect $radius
    $graphics.FillPath($brush, $path)
    $path.Dispose()
}

function Draw-RoundedRectangle($graphics, [System.Drawing.Pen]$pen, [System.Drawing.Rectangle]$rect, [int]$radius) {
    $path = Get-RoundedPath $rect $radius
    $graphics.DrawPath($pen, $path)
    $path.Dispose()
}

function New-Canvas([string]$path) {
    $bitmap = [System.Drawing.Bitmap]::new($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.Rectangle]::new(0, 0, $width, $height),
        [System.Drawing.Color]::FromArgb(12, 12, 24),
        [System.Drawing.Color]::FromArgb(39, 25, 72),
        25
    )
    $graphics.FillRectangle($background, 0, 0, $width, $height)
    $background.Dispose()
    return @{ Bitmap = $bitmap; Graphics = $graphics; Path = $path }
}

function Save-Canvas($canvas) {
    $canvas.Bitmap.Save($canvas.Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $canvas.Graphics.Dispose()
    $canvas.Bitmap.Dispose()
}

$white = New-Brush 246 244 255
$muted = New-Brush 183 180 204
$purple = New-Brush 196 181 253
$teal = New-Brush 94 234 212
$panel = New-Brush 22 21 37
$panel2 = New-Brush 30 28 49
$line = New-Brush 65 58 94
$accent = New-Brush 142 103 255
$surface = New-Brush 39 35 62

# Graphic 1: product preview card
$c = New-Canvas (Join-Path $outputDir "gemini-assistant-linkedin.png")
$g = $c.Graphics
Draw-Text $g "PROJECT SHOWCASE  /  PYTHON + GENERATIVE AI" 68 48 17 $purple $true
Draw-Text $g "Gemini Research" 68 86 55 $white $true
Draw-Text $g "Assistant" 68 144 55 $white $true
Draw-Text $g "Conversation memory, live search, cited answers." 70 218 22 $muted

$card = [System.Drawing.Rectangle]::new(585, 50, 548, 460)
Fill-RoundedRectangle $g $panel $card 22
$borderPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(74, 68, 105), 1)
Draw-RoundedRectangle $g $borderPen $card 22
$borderPen.Dispose()
Draw-Text $g "GEMINI ASSISTANT" 617 74 17 $purple $true
Draw-Text $g "Your AI research workspace" 617 110 14 $muted
Fill-RoundedRectangle $g $surface ([System.Drawing.Rectangle]::new(617, 164, 390, 76)) 15
Draw-Text $g "Explain how Google Search grounding" 635 179 15 $white
Draw-Text $g "works with Gemini." 635 201 15 $white
Fill-RoundedRectangle $g $panel2 ([System.Drawing.Rectangle]::new(707, 260, 395, 116)) 15
Draw-Text $g "Gemini can search the web for current" 727 279 15 $white
Draw-Text $g "information, then ground its answer in" 727 303 15 $white
Draw-Text $g "source pages. You can inspect citations." 727 327 15 $white
Fill-RoundedRectangle $g (New-Brush 43 34 70) ([System.Drawing.Rectangle]::new(727, 346, 148, 22)) 9
Draw-Text $g "3 sources" 738 347 12 $purple $true
$g.DrawLine([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(64, 59, 84), 1), 617, 408, 1100, 408)
Fill-RoundedRectangle $g $panel2 ([System.Drawing.Rectangle]::new(617, 426, 484, 52)) 14
Draw-Text $g "Message Gemini…" 637 440 15 $muted
Draw-Text $g "GEMINI AI" 70 322 14 $teal $true
Draw-Text $g "MEMORY" 186 322 14 $teal $true
Draw-Text $g "LIVE SOURCES" 300 322 14 $teal $true
Draw-Text $g "Built with Streamlit | Google Gen AI SDK" 70 590 17 $muted
Draw-Text $g "PYTHON  /  GEMINI API  /  STREAMLIT" 70 625 13 $purple $true
Save-Canvas $c

# Graphic 2: compact architecture / features card
$c = New-Canvas (Join-Path $outputDir "gemini-assistant-features.png")
$g = $c.Graphics
Draw-Text $g "BUILT FOR USEFUL, CURRENT ANSWERS" 68 50 16 $purple $true
Draw-Text $g "From prompt to cited response" 68 89 43 $white $true
Draw-Text $g "A small, clear architecture for a conversational AI product." 70 148 19 $muted
$items = @(
    @{ X = 70; Title = "01  ASK"; Desc = "Streamlit chat UI"; Tone = $accent },
    @{ X = 355; Title = "02  REMEMBER"; Desc = "Gemini interaction chain"; Tone = $teal },
    @{ X = 640; Title = "03  SEARCH"; Desc = "Google Search grounding"; Tone = $purple },
    @{ X = 925; Title = "04  CITE"; Desc = "Clickable source links"; Tone = $accent }
)
foreach ($item in $items) {
    Fill-RoundedRectangle $g $panel ([System.Drawing.Rectangle]::new($item.X, 256, 245, 152)) 20
    $g.FillEllipse($item.Tone, [System.Drawing.Rectangle]::new(($item.X + 22), 280, 14, 14))
    Draw-Text $g $item.Title ($item.X + 46) 273 15 $white $true
    Draw-Text $g $item.Desc ($item.X + 22) 325 17 $muted
}
for ($x = 316; $x -le 875; $x += 285) {
    $g.DrawLine([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(142, 103, 255), 2), $x, 332, ($x + 35), 332)
}
Fill-RoundedRectangle $g $panel2 ([System.Drawing.Rectangle]::new(70, 460, 1060, 100)) 20
Draw-Text $g "USER-CONTROLLED SEARCH" 98 482 14 $teal $true
Draw-Text $g "Toggle live web grounding on or off. Export a chat transcript whenever you need it." 98 514 19 $white
Draw-Text $g "PYTHON  /  STREAMLIT  /  GOOGLE GEN AI SDK" 70 612 14 $purple $true
Save-Canvas $c

$white.Dispose(); $muted.Dispose(); $purple.Dispose(); $teal.Dispose()
$panel.Dispose(); $panel2.Dispose(); $line.Dispose(); $accent.Dispose(); $surface.Dispose()
Write-Output "Created LinkedIn graphics in $outputDir"
