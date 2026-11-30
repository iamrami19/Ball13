# Fallos conocidos

Cada entrada separa **verificado** (medido con registro, captura o pila) de **hipótesis**
(pendiente de comprobar). Las direcciones de invitado son estables; las nativas cambian en cada
recompilación, así que se citan por nombre de función generada.

---

## 1. Pantalla negra tras las cargas — BLOQUEANTE

**Verificado.**

| Tiempo | Ventana |
|---|---|
| 22 s | Título, «Press START to continue», «Loading Settings from Dummy HDD» |
| 42–65 s | «Loading Player Progression», «Loading User Profile» |
| 85 s | Negro uniforme, proceso vivo |
| 150 s | Negro uniforme, proceso vivo |

Comprobado además:

- **No es una transición larga.** A los 150 s sigue negro.
- **Los swaps continúan.** Sonda de `IssueSwap`: el búfer frontal se mantiene en
  `0x0282A000`, 1280×720, durante 2641 swaps. No hay cambio de superficie.
- **Los draws continúan.** Sonda de `IssueDraw`: el estado antes y después del negro es
  idéntico (`edram=4`, `pitch=1280`, `z_en=1`, `z_func=3`, `z_write=0`, `zb=0x2D0`, `zfmt=0`,
  `cb=0`, `cfmt=0`). Los draws tardíos son tiras de triángulos pequeñas (índices 4, 9, 15, 82),
  compatibles con quads de interfaz.
- **No depende de los fallos 2, 3 y 4.** Una ejecución de 150 s terminó con cero
  «Unhandled guest access violation».

**Hipótesis principal:** el resolve de EDRAM hacia el búfer frontal deja de escribir, o escribe
en una superficie que ya no se presenta. Los quads de interfaz llegarían con vértices fuera de
pantalla o muestreando una textura negra; ambas posibilidades están sin distinguir.

**Siguiente experimento:** instrumentar el resolve en
`src/graphics/d3d12/command_processor.cpp` y contar resolves antes y después del negro.

---

## 2. Escritura en dirección inválida `0x078B3702`

**Verificado en una ejecución instrumentada.**

- Función: `sub_822E8970` (`generated/default/mlb2k13_recomp.132.cpp`, alrededor de la línea 6546).
- Instrucción: `stw r10,124(r11)`.
- La ruta que llega ahí es la que asigna el recurso alternativo en el campo `+116` del objeto.

**Hipótesis:** `r11` procede de un objeto cuyo campo `+116` nunca se inicializó porque la
asignación previa devolvió 0. No confirmado.

---

## 3. Lectura de puntero corrupto en `sub_8258DD60`

**Verificado en una ejecución instrumentada.**

- `sub_8258EC58` pasa `r4 = r31+80` y `r3 = *(r31)`.
- `sub_8258DD60` comprueba `r4 == *(r3+1716)+80` y después lee `*(r4+20)` y `*(r4+24)`.
- Traza: `r4=0xBB1CE220`, `+20=0x65F99DAF`, `+24=0x01DE0999` → violación en la primera llamada.
- El objeto `0xBB1CE1D0` tiene basura en `+100` y `+104`.

**Hipótesis:** el mismo origen que el fallo 2 — campos de objeto sin inicializar por una
asignación fallida. La estructura se inicializa en `sub_8258D860`
(`mlb2k13_recomp.14.cpp`, líneas 17720–18355), que escribe `+100`/`+104` desde la pila.

---

## 4. `MmAllocatePhysicalMemoryEx` devuelve 0 para 4 MB write-combined

**Verificado, y descartado como causa del negro.**

Petición real del título, capturada con sonda temporal:

```
size=0x400000  protect=0x20000400  min=0xFFFFFFFF  max=0x04000000  align=0x4000000
```

`0x20000000` = `X_MEM_LARGE_PAGES`, `0x400` = `X_PAGE_WRITECOMBINE`. No incluye
`X_PAGE_READWRITE`, por eso el SDK registraba `bad protection bits` y devolvía 0. Llamadores:
`sub_8287A278` (`mlb2k13_recomp.103.cpp:29161`), en `lr=8287A2E8` y `lr=8287A314`.

Secuencia real del heap `0xa0000000`, tamaño `0x20000000`, página `0x10000`:

| Paso | Medida |
|---|---|
| alloc 1 `0x1eb80000` | `parent_address=0x1120000`, `free_after=295` |
| Release heap padre | `base_page=4384 pages=125824 free_after=126119` |
| Release heap `0xa0000000` | `base_page=274 pages=7864 free_after=8140` |
| alloc 2 `0x1da80000` | `parent_address=0x2220000`, `free_after=4647` |
| alloc 4 MB alineada 64 MB | falla: sólo quedan 4647 páginas (~18 MB) |

El título **sí libera** el bloque de 492 MB antes de pedir el de 474 MB. No hay solapamiento ni
defecto del asignador. En hardware real ocurre lo mismo: 474 MB más el resto no dejan hueco para
4 MB alineados a 64 MB. Devolver 0 es el comportamiento esperado y el título lo maneja.

Xenia aplica el mismo rechazo (`xboxkrnl_memory.cc`), y el issue
[rexglue#97](https://github.com/rexglue/rexglue-sdk/issues/97) muestra el mismo par de líneas en
ChromeHounds, cerrado como comportamiento específico del título.

**Conclusión:** no perseguir esta vía. Los cambios de `protect_bits` y de `min_addr_range` que
se probaron se revirtieron por no aportar mejora medible.

---

## 5. Dispositivo `UPDATE:\` inexistente

**Verificado.**

```
[warning] [fs] VFS: 'UPDATE:\' -> [no device]
[error]   [fs] ResolvePath(UPDATE:\) failed - device not found
```

El título sondea una unidad de actualización que no existe en el port. No se ha comprobado si
el título omite inicialización dependiente tras ese «no».

---

## 6. Exports del kernel en stub

**Verificado en el registro de arranque.**

- `XFileFsDeviceInformation` — stub.
- `IoDismountVolumeByFileHandle(0xf800004c)` — stub, dos veces.

Son consultas de arranque; no se ha medido su impacto en el fallo 1.

---

## Cómo añadir un fallo

Abre un issue con la plantilla de fallo e incluye: versión del SDK, GPU, ruta de
`--game_data_root` (sin adjuntar archivos), registro de `out/`, captura si aplica y la pila de
llamada. Sin evidencia el fallo queda como «no confirmado».
