param([string]$Name = 'r4c', [string]$Query = '', [string]$OutName = '', [string]$Out = '')
# Renders <Name>.html<Query> from this folder at 1920x1080 with headless Edge and saves a JPG.
# Example: .\render.ps1 -Name r4c -Query '?bg=interior&ts=2&lvl=7' -OutName r4c-200 -Out <repo round-4 folder>
$d = $PSScriptRoot
if (-not $OutName) { $OutName = $Name }
if (-not $Out) { $Out = $d }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$png = Join-Path $d "$OutName.png"
if (Test-Path $png) { Remove-Item $png }
$url = 'file:///' + ((Join-Path $d "$Name.html") -replace '\\','/') + $Query
& $edge --headless=new --disable-gpu --hide-scrollbars --window-size=1920,1080 --virtual-time-budget=8000 "--screenshot=$png" $url 2>$null | Out-Null
Start-Sleep -Milliseconds 400
if (-not (Test-Path $png)) { "FAILED $OutName"; exit 1 }
python -I -c "from PIL import Image; import sys; Image.open(sys.argv[1]).convert('RGB').save(sys.argv[2], quality=90)" $png (Join-Path $Out "$OutName.jpg")
"rendered $OutName.jpg"
