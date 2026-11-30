# Milestone 1 — permission-gated Windows command plan

**This file is a command PLAN. No commands in this file have been executed on your Windows PC.** Ask the owner immediately before any installation, checkout, SDK build, game codegen/build or launch; never build while they are playing. Do not automatically run this document as a script. Use a Developer PowerShell environment for Visual Studio C++/Clang.

## 0. Read-only checks (safe, no install)

```powershell
Set-Location 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp'
powershell -NoProfile -File .\scripts\check-prereqs.ps1
```

Check Git, CMake >= 3.25, Ninja, Clang 20+ (recomendacion oficial actual), Visual Studio Desktop development with C++; confirm genuine Xbox 360 game extraction at a **real** path outside `C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp`. Verify current GPU and controller details. No need to give this chat access to the game files.

## 1. Only after explicit approval and while away from the game: SDK checkout and install

```powershell
# Only with owner approval. Substitute if workspace differs.
Set-Location 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp'
New-Item -ItemType Directory -Force -Path '.\_sdk' | Out-Null
# Las fuentes v0.10.0 ya se descargaron en .\_sdk\rexglue-sdk.
Set-Location '.\_sdk\rexglue-sdk'
git rev-parse HEAD
# Save the resolved hash in docs/MEMORY.md; expected prefix f5337cd.
cmake --preset win-amd64
cmake --build --preset win-amd64-release --target install
```

If install fails, stop and capture the exact error; do not install extra dependencies or make speculative patches without approval. SDK install output is expected at `C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp\_sdk\rexglue-sdk\out\install\win-amd64`, according to pinned CMake preset.

## 2. Only after owner confirms real extracted XEX outside repo: scaffold

Antes de init se puede ejecutar la inspección local, de solo lectura:

```powershell
Set-Location 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp'
.\scripts\inspect-game.ps1 -GameRoot 'C:\Users\RAMII\Desktop\MLB 2K13'
```

Para extraer con una copia local ya instalada de `xdvdfs` (solo con permiso, los datos van fuera del repo):

```powershell
xdvdfs unpack 'RUTA_REAL_A_TU_MLB2K13.iso' 'C:\Users\RAMII\Desktop\MLB 2K13'
```

Verifica la salida exacta de la herramienta, porque el tipo de ISO puede variar.


```powershell
Set-Location 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp'
$rex = 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp\_sdk\rexglue-sdk\out\install\win-amd64\bin\rexglue.exe'
# Rutas locales verificadas en la inspeccion de solo lectura.
$xex = 'C:\Users\RAMII\Desktop\MLB 2K13\default.xex'
$gameRoot = 'C:\Users\RAMII\Desktop\MLB 2K13'
if (!(Test-Path -LiteralPath $xex -PathType Leaf)) { throw "Missing actual XEX: $xex" }
if (!(Test-Path -LiteralPath $gameRoot -PathType Container)) { throw "Missing game root: $gameRoot" }
& $rex init --project-name 'mlb2k13' --project-root 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp' --xex-path $xex --game-root $gameRoot
```

Version-specific CLI flags above were verified against v0.10.0 `src/rexglue/commands/init_command.cpp`. Do not use obsolete `--app_name` / `--app_root` examples from older docs. `init` will create CMakeLists, CMakePresets, manifest, `src` and ignored `generated` files; STOP if existing files would be overwritten.

## 3. Only after owner approval and not playing: codegen and native app build

```powershell
Set-Location 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp'
$sdkPrefix = 'C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp\_sdk\rexglue-sdk\out\install\win-amd64'
$rex = Join-Path $sdkPrefix 'bin\rexglue.exe'
if (!(Test-Path -LiteralPath $rex -PathType Leaf)) { throw 'Falta el SDK instalado; detente.' }
& $rex codegen '.\mlb2k13_manifest.toml'
if ($LASTEXITCODE -ne 0) { throw 'Codegen fallo; guarda el error y detente.' }
cmake --preset win-amd64-release "-DCMAKE_PREFIX_PATH=$sdkPrefix"
cmake --build --preset win-amd64-release
```

If codegen reports unresolved functions, save diagnostics and stop to assess; do not mask errors with `--force` by default. The executable's exact location depends on generated project CMake configuration: inspect build output rather than inventing a path. Build/boot are untested; title-screen evidence is needed to complete milestone 1.

## 4. Gate at title screen

Capture: SDK commit hash; `rexglue --version` output if supported; toolchain versions; XEX hash locally (not the file); sanitized codegen/build stderr; whether title screen appeared; first crash stack if not. Do not publish logs or screenshots that include copyrighted game data. Owner approves milestone 1 before starting crash fixes.

## 5. Patch discipline

SDK source is under ignored `_sdk/`. A necessary SDK change must be tiny and supported by a clear before/after reproducer. Maintain **one** patch: `patches/rexglue-v0.10.0.patch`, derived from reviewed `git diff` of the clean pinned tag. Do not create an empty or speculative patch; it doesn't exist yet. Put rationale/results in `docs/MEMORY.md`.
