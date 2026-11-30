# Read-only Windows inventory. Makes no directory changes and performs no builds.
[CmdletBinding()]
param(
  [string] $IsoPath = '',
  [string] $XexPath = ''
)
$ErrorActionPreference = 'Continue'
Write-Host 'MLB 2K13 / ReXGlue v0.10.0 read-only preflight'
Write-Host ('Local time: ' + (Get-Date -Format o))
Write-Host ('Working directory: ' + (Get-Location).Path)
foreach ($tool in @('git','cmake','ninja','clang++','clang')) {
  $found = Get-Command $tool -ErrorAction SilentlyContinue
  if (-not $found) { Write-Host "MISSING $tool"; continue }
  Write-Host "$tool -> $($found.Source)"
  try { & $tool --version 2>&1 | Select-Object -First 2 | ForEach-Object { Write-Host "  $_" } }
  catch { Write-Host "  Could not query version: $_" }
}
try {
  Get-CimInstance -ClassName Win32_VideoController |
    Select-Object Name, DriverVersion, VideoProcessor |
    Format-Table -AutoSize | Out-String | Write-Host
} catch { Write-Host "GPU query unavailable: $_" }
try {
  Write-Host 'Possible connected controller devices (not exhaustive):'
  Get-PnpDevice -PresentOnly -ErrorAction Stop |
    Where-Object { $_.FriendlyName -match 'Xbox|Controller|Gamepad|DualSense|DualShock' } |
    Select-Object -First 20 FriendlyName, Status, Class |
    Format-Table -AutoSize | Out-String | Write-Host
} catch { Write-Host "Controller enumeration unavailable: $_" }
if ($IsoPath) { Write-Host "ISO exists: $(Test-Path -LiteralPath $IsoPath -PathType Leaf) (path not echoed)" }
if ($XexPath) { Write-Host "XEX exists: $(Test-Path -LiteralPath $XexPath -PathType Leaf) (path not echoed)" }
Write-Host 'No SDK install, codegen, game launch, or test build performed.'
