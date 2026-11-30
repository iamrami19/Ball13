# Ball13

Recompilación estática de **MLB 2K13** (Xbox 360) para Windows, construida sobre el
[ReXGlue SDK](https://github.com/rexglue/rexglue-sdk) **v0.10.0**.

El objetivo es ejecutar el juego de forma nativa en PC: sin emulador de CPU, con el kernel,
la GPU (Direct3D 12) y el audio que ya aporta ReXGlue. Este repositorio contiene **sólo código
fuente propio, parches y documentación**. No contiene ni distribuye el juego.

> **Estado: hito 1 incompleto.** El juego arranca y muestra la pantalla de título, pero la
> interfaz se queda en negro al terminar las cargas. Todavía **no es jugable**. Consulta
> [`docs/STATUS.md`](docs/STATUS.md) y [`docs/BUGS.md`](docs/BUGS.md).

---

## Trae tu propia copia del juego

**Necesitas una copia de MLB 2K13 de Xbox 360 obtenida legítimamente.** Este proyecto no
incluye, no descarga y no enlaza el juego.

Está prohibido añadir al repositorio, a los issues o a las releases:

- ISO, GOD/STFS, XEX, PK4/PAK, ni ningún archivo del juego;
- recursos originales, texturas, audio, vídeo o datos extraídos;
- código C++ generado por la recompilación (`generated/`);
- ejecutables o DLL que incorporen código o datos del juego.

La distribución prevista es **sólo del código fuente propio**. Nada en este repositorio
concede derechos sobre MLB 2K13, sus marcas o sus activos.

---

## Estado verificado

Todo lo que sigue se comprobó ejecutando el port en este equipo. Lo que no se comprobó se
marca explícitamente como no verificado.

| Elemento | Estado | Evidencia |
|---|---|---|
| SDK v0.10.0 compilado e instalado | Verificado | `cmake --build ... --target install`, árbol `out/install/win-amd64` |
| `rexglue codegen` sobre `default.xex` | Verificado | Title ID `545408AB`, Media ID `3BF30C64`, versión `0.0.0.2` |
| Port compilado y enlazado | Verificado | 143/143 objetos + enlace correcto |
| Arranque hasta pantalla de título | Verificado | Captura de ventana a los 22 s: título y «Press START to continue» |
| Diálogos de carga | Verificado | Capturas a 42–65 s: «Loading Settings from Dummy HDD», «Loading Player Progression», «Loading User Profile» |
| Menú principal utilizable | **No conseguido** | Pantalla negra a los 85 s y 150 s con el proceso vivo |
| Sesión de juego | **No verificada** | Bloqueada por el punto anterior |

Datos del ejecutable de origen usados para el codegen (no se distribuye):

- `default.xex`, 4 792 320 bytes, SHA-256 `F722C338…7D0F`
- Title ID `545408AB`, Media ID `3BF30C64`, versión `0.0.0.2`

---

## Fallos conocidos

Resumen; el detalle con direcciones, pilas y evidencia está en [`docs/BUGS.md`](docs/BUGS.md).

1. **Pantalla negra tras las cargas** (bloqueante). A los ~85 s la ventana queda en negro con
   el proceso vivo, los swaps siguen y los draws siguen llegando. No es una transición larga.
2. **Escritura en dirección inválida** `0x078B3702` en `sub_822E8970`.
3. **Lectura de puntero corrupto** en `sub_8258DD60` (campos `+20`/`+24` del objeto).
4. **`MmAllocatePhysicalMemoryEx` devuelve 0** para 4 MB write-combined alineados a 64 MB.
   Medido: también ocurre en hardware real por falta de hueco; **no** es la causa del negro.
5. **Dispositivo `UPDATE:\` inexistente** y varios exports del kernel en stub.

---

## Compilar

Requisitos: Windows x64, Visual Studio 2022 Build Tools (MSVC 14.44), CMake ≥ 3.25, Ninja,
Python 3 y el SDK de ReXGlue v0.10.0.

```bat
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
```

### 1. SDK

```bat
cd _sdk\rexglue-sdk
cmake --build out\build\win-amd64 --config Release --target install
```

El port enlaza contra el SDK **instalado** (`out/install/win-amd64`), no contra el árbol
fuente. Cualquier cambio en `_sdk/rexglue-sdk/src` exige reinstalar antes de recompilar el port.

### 2. Port

```bat
cmake --preset win-amd64-release -DCMAKE_CXX_FLAGS= -DCMAKE_C_FLAGS=
cmake --build out\build\win-amd64-release --target mlb2k13
```

`CMAKE_CXX_FLAGS` debe quedar vacío: si se hereda un `-isystem` hacia las cabeceras de MSVC,
`xmmintrin.h` de MSVC gana a la de clang y el enlace falla con `_mm_xor_ps` indefinido.

### 3. Ejecutar

Copia `rexgpu-xenos.dll` junto a `mlb2k13.exe` y ejecuta:

```bat
mlb2k13.exe --gpu_plugin xenos ^
  --game_data_root "D:\ruta\a\tu\copia" ^
  --user_data_root "out\user" ^
  --cache_root "out\cache"
```

`--game_data_root` debe apuntar a la carpeta que contiene `default.xex`. Esa carpeta queda
fuera del repositorio.

---

## Estructura

```
CMakeLists.txt            configuración del port
CMakePresets.json         presets win-amd64-release / win-amd64-debug
mlb2k13_manifest.toml     manifiesto de codegen (entrypoint + objetivos indirectos)
src/                      código propio del port (main.cpp, mlb2k13_app.h)
patches/                  parches del SDK, en un único diff acumulado
scripts/                  comprobaciones de requisitos y auditoría de fuentes
docs/                     estado, fallos, investigación y notas
generated/                (ignorado) código recompilado
_sdk/                     (ignorado) SDK y su instalación
out/                      (ignorado) builds, capturas y registros
```

---

## Colaborar

Las contribuciones son bienvenidas, sobre todo para desbloquear el fallo 1. Antes de abrir un
issue o un pull request lee [`CONTRIBUTING.md`](CONTRIBUTING.md).

- **Issues:** usa las plantillas de `.github/ISSUE_TEMPLATE/`. Un fallo sin registro, captura
  o pila de llamada no se puede confirmar.
- **Pull requests:** una variable por cambio, con medición antes/después. Los experimentos que
  no mejoran la medida se revierten.
- **Nunca** adjuntes archivos del juego ni código generado.

---

## Licencias

El código propio del port se distribuye bajo **GPL-2.0-or-later** (`LICENSE`,
`LICENSE-NOTICE`). ReXGlue y sus dependencias conservan sus licencias. MLB 2K13 y sus activos
pertenecen a sus titulares.

## Referencias

- [ReXGlue SDK](https://github.com/rexglue/rexglue-sdk) — base del runtime y la recompilación.
- [sp00nznet/xboxrecomp](https://github.com/sp00nznet/xboxrecomp) — documentación de depuración.
- [hedge-dev/XenonRecomp](https://github.com/hedge-dev/XenonRecomp) — análisis de límites de función.
- [freefrank/LostOdysseyRecomp](https://github.com/freefrank/LostOdysseyRecomp) — flujo de trabajo y validación.
