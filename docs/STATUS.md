# Estado del proyecto

Última actualización: 2026-11-30.

## Hitos

| # | Hito | Estado | Qué falta |
|---|---|---|---|
| 1 | SDK instalado y el juego llega al título | **Parcial** | El título se ve, pero la interfaz queda en negro y no hay menú utilizable |
| 2 | Correcciones de fallos | **En curso** | Pantalla negra, escrituras inválidas, exports en stub |
| 3 | Grabación y reproducción de entrada | No iniciado | — |
| 4 | 60 FPS estables sin tirones | No iniciado | Depende del hito 1 |
| 5 | Calidad de vida | No iniciado | Depende del hito 1 |
| 6 | Publicación | **Parcial** | Repositorio creado; releases de fuente pendientes |

## Hito 1 en detalle

Completado y verificado:

- [x] SDK v0.10.0 (commit `f5337cd`) compilado e instalado en `out/install/win-amd64`.
- [x] `rexglue codegen` sobre `default.xex` — Title ID `545408AB`, Media ID `3BF30C64`,
      versión `0.0.0.2`.
- [x] Port compilado y enlazado (143/143 objetos).
- [x] Arranque verificado con captura de ventana a los 22 s: pantalla de título y
      «Press START to continue».
- [x] Diálogos de carga verificados entre 42 s y 65 s.

Pendiente:

- [ ] Menú principal visible y navegable.
- [ ] Sesión de juego verificada.

## Hito 2 en detalle

- [x] Fallo de enlace `_mm_xor_ps` resuelto (flags vacíos + parche de simde en clang < 20).
- [x] `MmAllocatePhysicalMemoryEx` medido y descartado como causa del negro.
- [x] Solapamiento de asignaciones descartado con medición de `Release`.
- [ ] Pantalla negra tras las cargas.
- [ ] Escritura inválida en `sub_822E8970`.
- [ ] Puntero corrupto en `sub_8258DD60`.
- [ ] Exports del kernel en stub.

## Qué está verificado y qué no

Verificado con herramientas en este equipo: compilación, enlace, codegen, arranque hasta el
título, diálogos de carga, negro a 85 s y 150 s, swaps y draws activos durante el negro,
secuencia de asignación y liberación del heap físico.

No verificado: que el negro sea un problema de resolve de EDRAM (es la hipótesis principal, sin
prueba), el impacto de los exports en stub, y cualquier comportamiento en GPU distinta de la
RX 6600 de referencia.

## Registro de decisiones

- El port enlaza contra el SDK **instalado**; todo cambio en `_sdk/rexglue-sdk/src` exige
  reinstalar antes de recompilar.
- Un único diff acumulado para el SDK: `patches/rexglue-v0.10.0.patch`.
- Los experimentos sin mejora medida se revierten y se anotan en `docs/RESEARCH.md`.
- No se declara un hito cerrado sin captura de ventana leída.
