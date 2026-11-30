# Read-only check of source repository tracked files, including staged additions.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) { throw 'Git is not installed or not on PATH.' }
$top = & git rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0) { throw 'Not in a Git repository. Run only after repo initialization.' }
Set-Location -LiteralPath $top
$raw = & git ls-files -z
if ($LASTEXITCODE -ne 0) { throw 'Cannot enumerate tracked files.' }
$paths = @($raw -split "`0" | Where-Object { $_ -ne '' })
# All generated outputs, extracted game folders, archives and binaries forbidden.
$patterns = @(
  '(?i)(^|/)(generated|_sdk|rexglue-sdk|gamedata|game|disc|dumps|roms|out|build|dist)(/|$)',
  '(?i)\.(iso|xex|pk4|pak|wad|xcp|god|stfs|zar|arc|7z|rar|zip|cab|bin|dat|img|vhd|vhdx|exe|dll|lib|pdb|obj|o|so|dylib)$'
)
$bad = @($paths | Where-Object { $p = $_; @($patterns | Where-Object { $p -match $_ }).Count -gt 0 })
if ($bad.Count -gt 0) {
  Write-Host 'BLOCKED: tracked files need review/removal from index:' -ForegroundColor Red
  $bad | ForEach-Object { Write-Host "  $_" }
  throw 'Source-only policy violation. Stop before publishing.'
}
Write-Host "Source-only filename check passed for $($paths.Count) tracked paths."
Write-Host 'IMPORTANT: This cannot detect embedded copyrighted data in allowed text files. Manually review changes before any push/release.'
