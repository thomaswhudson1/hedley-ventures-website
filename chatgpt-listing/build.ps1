# Builds the three 600x600 PNGs for the Hedley Ventures ChatGPT business listing from existing brand assets:
# the high-resolution logo (G drive brand pack), the website headshot (dist/assets/thomas-final.jpg) and the
# website's fonts and colours. Run: powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$repo = Split-Path $root -Parent
$out = Join-Path $root 'images'; $work = Join-Path $root '_html'
New-Item -ItemType Directory -Force $out, $work | Out-Null
$assets = ($repo + '\dist\assets').Replace('\', '/')
$logo = 'G:/My Drive/Hedley Ventures/Marketing material/Branding/Hedley Ventures complete Brand Pack/Logo/High-resolution PNG/Hedley Ventures logo - white (for dark backgrounds).png'
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
Add-Type -AssemblyName System.Drawing

# Brand tokens from dist/assets/site.css
$navy = '#001e2a'; $cream = '#eeebe8'; $goldLight = '#b9a16a'
$base = @"
@font-face{font-family:DMSerif;src:url('file:///$assets/dm-serif.ttf')}
@font-face{font-family:Rethink;src:url('file:///$assets/rethink-medium.ttf');font-weight:500}
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:600px;height:600px;overflow:hidden;background:$navy}
"@

function Shot($name, $body) {
  $html = Join-Path $work "$name.html"; $png = Join-Path $out "$name.png"
  [IO.File]::WriteAllText($html, "<!doctype html><html><head><meta charset='utf-8'><style>$base</style></head><body>$body</body></html>", (New-Object Text.UTF8Encoding($false)))
  Start-Process -FilePath $edge -ArgumentList @('--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', '--window-size=600,600', '--virtual-time-budget=3000', "--screenshot=$png", "--user-data-dir=$work\profile", "file:///$($html.Replace('\','/'))") -Wait -WindowStyle Hidden
  "built $name"
}

# 1. Logo: the website/brochure logo (white with gold accent) centred on brand navy.
Shot 'hedley-ventures-logo' "<div style='display:flex;align-items:center;justify-content:center;width:600px;height:600px'><img src='file:///$logo' style='width:430px;display:block'></div>"

# 2. Headshot: square crop of the website photograph, resized only (no retouching).
$src = [Drawing.Image]::FromFile("$repo\dist\assets\thomas-final.jpg")
$dst = New-Object Drawing.Bitmap 600, 600
$g = [Drawing.Graphics]::FromImage($dst); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.SmoothingMode = 'HighQuality'
$g.DrawImage($src, (New-Object Drawing.Rectangle 0, 0, 600, 600), (New-Object Drawing.Rectangle 105, 60, 900, 900), 'Pixel')
$g.Dispose(); $src.Dispose()
$dst.Save((Join-Path $out 'thomas-hudson-headshot.png'), [Drawing.Imaging.ImageFormat]::Png); $dst.Dispose(); 'built thomas-hudson-headshot'

# 3. Credentials: figures as published on the homepage. No logo here (it has its own image), so the figures can be large enough to read as a thumbnail.
$stat = { param($n, $label) "<div style='padding:16px 0 18px;text-align:center'><div style='font-family:DMSerif,Georgia,serif;font-size:88px;line-height:1;color:$goldLight;letter-spacing:-.01em'>$n</div><div style='margin-top:10px;font-family:Rethink,Arial,sans-serif;font-weight:500;font-size:29px;letter-spacing:.02em;color:$cream'>$label</div></div>" }
$rule = "<div style='width:72px;height:2px;background:$goldLight;opacity:.6;margin:0 auto'></div>"
Shot 'hedley-ventures-credentials' @"
<div style='width:600px;height:600px;display:flex;flex-direction:column;align-items:center;justify-content:center'>
  $(& $stat '20+' 'Transactions')
  $rule
  $(& $stat '&pound;100m+' 'Combined transaction value')
  $rule
  $(& $stat '400+' 'Investor network')
</div>
"@

Get-ChildItem $out -Filter *.png | ForEach-Object { $i = [Drawing.Image]::FromFile($_.FullName); "{0}: {1}x{2}" -f $_.Name, $i.Width, $i.Height; $i.Dispose() }
