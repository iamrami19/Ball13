# Investigación comparativa — Xbox 360 static recompilation
Fecha: 2026-11-15. Este documento contiene resultados de investigación, no pruebas del juego.

## Decisión de arquitectura
ReXGlue SDK **v0.10.0** es la única base: recompilación PowerPC→C++, kernel, GPU D3D12, audio y entrada. No crear otro renderer/kernel ni usar XenonRecomp como reemplazo. Las herramientas externas son auxiliares de extracción, inspección y depuración.

| Referencia | Técnicas aprovechables | Precaución |
|---|---|---|
| The Bigs 2 Recompiled: https://github.com/mdomangue26/The-Bigs-2-Recompiled | Juego de béisbol 2K con ReXGlue; extracción `default.xex`, manifiesto TOML, builds, hooks, ajustes de frame pacing, logs y pruebas de rendimiento | SDK propio con parches: no copiar ni aplicar sin medir |
| Army of Two: https://github.com/nikolaygorb/ArmyOfTwoRecomp | ReXGlue, extract-xiso, configuración de controles, render D3D12, puntos de integración | Hooks específicos al juego |
| Splatterhouse: https://github.com/0c0de/splatterhouse-decomp | ReXGlue y un flujo que pide al dueño su ISO; menú/config y 60 fps reportados | Funcionalidad reportada por mantenedor, no verificada aquí |
| Sonic Unleashed: https://github.com/hedge-dev/UnleashedRecomp | Buenas prácticas de ports y compilaciones | XenonRecomp + XenosRecomp y runtime propio: NO reutilizar ese runtime |
| 360tools: https://github.com/sp00nznet/360tools | `xex_info.py`, diagnóstico de `UnresolvedCall`, ejemplo de harness | Su guía es de v0.8.0 y los flags no coinciden necesariamente con v0.10.0 |

## Herramientas para MLB 2K13
1. `xdvdfs` (https://github.com/antangelo/xdvdfs): extraer la ISO personal en `C:\GameData\MLB2K13` o cualquier ruta **fuera** del repo.
2. ReXGlue SDK v0.10.0: `rexglue init`, `rexglue codegen` y runtime (ya incluye kernel/D3D12/audio).
3. Git, CMake >=3.25, Ninja, Clang 20+, Visual Studio 2022 C++/LLVM.
4. `360tools` como inspección **opcional** si la salida de ReXGlue requiere diagnóstico; no ejecutar harness que haga builds sin permiso.
5. Logs y pilas de llamadas antes de cualquier cambio; benchmark de tiempos por fotograma en la fase 4.

## Comandos verificados en el código fuente exacto de v0.10.0
- `src/rexglue/commands/init_command.cpp`: `--project-name`, `--xex-path` obligatorios; `--project-root`, `--game-root` opcionales; exige que XEX exista y esté dentro de game-root.
- `src/rexglue/commands/codegen_command.cpp`: `rexglue codegen [manifest.toml]`; manifiesto autodetectable en CWD.
- `CMakePresets.json`: `win-amd64` (Ninja Multi-Config), `out/build/win-amd64`, instalación `out/install/win-amd64`.
- La wiki antigua `Getting Started` aún contiene ejemplos `--app_name` y `--app_root`: no usarlos con v0.10.0.

## Estado
**Confirmado:** existencia y documentación de las referencias; argumentos del CLI upstream v0.10.0; contenido fuente-only de este paquete.
**Sin comprobar:** ruta/versión/hash del MLB 2K13 real, compatibilidad GPU efectiva, extracción, generación de C++, arranque, pantalla de inicio, rendimiento, replay y estabilidad. No se ha hecho ningún build ni instalación en la PC del dueño.

## Fuentes principales
- https://github.com/rexglue/rexglue-sdk/releases/tag/v0.10.0
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/init_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/codegen_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/CMakePresets.json
- https://github.com/mdomangue26/The-Bigs-2-Recompiled/blob/master/docs/BUILDING.md
- https://github.com/sp00nznet/360tools/blob/main/docs/rexglue-workflow.md
- https://consolemods.org/wiki/Xbox_360:ISO_Extraction

## Fuentes y experimentos descartados (2026-11-29)

Referencias consultadas en esta ronda:

- https://github.com/sp00nznet/xboxrecomp — `docs/pipeline/06-debugging.md`. Aporta el patrón
  "el título sondeó un dispositivo, recibió un no y omitió su inicialización" y la tabla de
  rangos de dirección de crash. No aporta nada específico sobre `MmAllocatePhysicalMemoryEx`.
- https://github.com/xenia-project/xenia — `src/xenia/kernel/xboxkrnl/xboxkrnl_memory.cc`.
  Mismo chequeo de `protect_bits` y mismo `sat_sub` para `min_addr_range`.
- https://github.com/rexglue/rexglue-sdk/issues/97 — ChromeHounds, mismas dos líneas
  `bad protection bits`, cerrado como comportamiento del título.
- https://github.com/hedge-dev/XenonRecomp y https://github.com/freefrank/LostOdysseyRecomp —
  consultados como referencia de flujo de trabajo; no se usó código de ellos.

Experimentos descartados (no repetir):

- `--gpu_allow_invalid_fetch_constants`: la diferencia de tiempo se atribuyó a la variación
  entre ejecuciones; la bandera no es la causa del negro.
- Sonda de fecha de invitado (2013-06-01): sin efecto; mismo patrón de contenido hasta el
  fotograma ~2160 y negro en ~2340.
- `work\simde_compat.h` con `-include`: rompe `_mm_xor_ps`; no usar.

Pendiente de consolidar en `patches/rexglue-v0.10.0.patch`:

- `simde/x86/sse.h`, `simde_mm_stream_pi`: excluir `__builtin_nontemporal_store` en clang < 20.
  Aplicado solo en `out/install`, no en el árbol fuente; debe portarse o documentarse.
- `xboxkrnl_memory.cpp`: bits write-combined implican READWRITE y `min_addr_range == 0xFFFFFFFF`
  sin límite inferior.
