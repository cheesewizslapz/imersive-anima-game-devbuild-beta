param([string[]]$Names)
$hud = Join-Path (Split-Path $PSScriptRoot -Parent) 'hud'
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($n in $Names) {
  $html = Join-Path $hud "$n.html"
  $png = Join-Path $hud "$n.png"
  $url = 'file:///' + ($html -replace '\\','/')
  & $edge --headless=new --disable-gpu --hide-scrollbars --window-size=1920,1080 --virtual-time-budget=6000 "--screenshot=$png" $url 2>$null | Out-Null
  if (Test-Path $png) { "rendered $png" } else { "FAILED $n" }
}
