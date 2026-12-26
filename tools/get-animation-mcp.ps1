# Downloads the motion engine animation-mcp from its own page. It is made by ThatGuyTHD and is not part of this kit,
# because its license does not allow others to hand out copies. Free to use for your own videos and games; do not resell it.
param([string]$Dest = "$HOME\animation-mcp")
$ErrorActionPreference = 'Stop'
if (Test-Path $Dest) { Write-Host "Already there: $Dest"; exit 0 }
git clone --depth 1 https://github.com/ThatGuyTHD/animation-mcp.git $Dest
if ($LASTEXITCODE -ne 0) { throw 'The download failed. Is Git installed?' }
python -m venv "$Dest\.venv"
& "$Dest\.venv\Scripts\python.exe" -m pip install -q "mcp>=1.2,<2" pillow numpy
Write-Host "Done. Read $Dest\LICENSE, then:"
Write-Host "  $Dest\.venv\Scripts\python.exe skills\roblox-ai-animation\scripts\bake_moves.py skills\roblox-ai-animation\examples\duel.charts.json -o duel.anim.json --engine $Dest"
