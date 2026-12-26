# Copies every skill in this kit into Claude Code (Windows). Right-click > Run with PowerShell.
# A skill you already have with the same name is moved to a backup folder first.
$ErrorActionPreference = 'Stop'
$dest = Join-Path $HOME '.claude\skills'; $back = Join-Path $HOME ('.claude\skills-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force $dest | Out-Null
Get-ChildItem (Join-Path $PSScriptRoot 'skills') -Directory | ForEach-Object {
  $to = Join-Path $dest $_.Name
  if (Test-Path $to) { New-Item -ItemType Directory -Force $back | Out-Null; Move-Item $to (Join-Path $back $_.Name); Write-Host "backed up $($_.Name)" }
  Copy-Item $_.FullName $to -Recurse
  $old = Join-Path $back "$($_.Name)\LOCAL.md"; if (Test-Path $old) { Copy-Item $old (Join-Path $to 'LOCAL.md') }
  Write-Host "installed $($_.Name)"
}
Write-Host "`nDone. Restart Claude Code and say: make a Roblox animation"
