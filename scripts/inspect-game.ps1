# Inspeccion de una copia local de Xbox 360. SOLO LECTURA.
[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string] $GameRoot,
  [string] $IsoPath = ''
)
$ErrorActionPreference = 'Stop'
$game = (Resolve-Path -LiteralPath $GameRoot).Path
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$repoPrefix = [IO.Path]::GetFullPath($repo).TrimEnd([char]'\') + '\'
$gamePrefix = [IO.Path]::GetFullPath($game).TrimEnd([char]'\') + '\'
if ($gamePrefix.StartsWith($repoPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'La carpeta del juego debe estar fuera del repositorio.'
}
$xex = Join-Path $game 'default.xex'
if (-not (Test-Path -LiteralPath $xex -PathType Leaf)) {
    throw 'No existe default.xex en esta carpeta. Verifica la ruta real de extraccion.'
}
$stream = [IO.File]::OpenRead($xex)
try {
    $buf = New-Object byte[] 4
    if ($stream.Read($buf,0,4) -ne 4) { throw 'Archivo demasiado corto' }
    $header = [Text.Encoding]::ASCII.GetString($buf)
} finally { $stream.Dispose() }
if ($header -ne 'XEX2') { throw "Cabecera inesperada: $header; se esperaba XEX2" }
Write-Host 'Cabecera XEX2: OK'
Write-Host ('Tamanio XEX: ' + (Get-Item -LiteralPath $xex).Length + ' bytes')
Write-Host ('SHA256 XEX (solo resumen, no distribuye archivos): ' + (Get-FileHash -LiteralPath $xex -Algorithm SHA256).Hash)
Write-Host 'Archivos en la raiz (hasta 30 nombres):'
Get-ChildItem -LiteralPath $game | Select-Object -First 30 Name,Mode | Format-Table -AutoSize
if ($IsoPath) {
    Write-Host ('ISO presente: ' + (Test-Path -LiteralPath $IsoPath -PathType Leaf))
}
Write-Host 'Ningun archivo copiado, modificado, compilado ni ejecutado.'
