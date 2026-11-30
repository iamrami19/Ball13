# SDK patches

Un único diff acumulado contra el SDK fijado **v0.10.0** (commit `f5337cd`):
`rexglue-v0.10.0.patch`.

Reglas:

- Un solo archivo de parche. Nada de parches sueltos por experimento.
- Cada entrada necesita un fallo reproducible y una medición antes/después anotada en
  `docs/MEMORY.md`.
- Los experimentos que no mejoran la medida se revierten y se anotan en `docs/RESEARCH.md`.
- No se incluye el árbol del SDK en el repositorio.

## Contenido actual

| Archivo | Cambio | Motivo |
|---|---|---|
| `thirdparty/simde/simde/x86/sse.h` | `simde_mm_stream_pi` no usa `__builtin_nontemporal_store` con clang < 20 | Clang 19 rechaza el almacenamiento no temporal sobre `simde__m64` y el enlace falla con `_mm_xor_ps` indefinido |

`thirdparty/simde` es un submódulo. El cambio vive en el submódulo y debe exportarse con
`git -C thirdparty/simde diff` al generar el parche acumulado.

## Revertidos

- `xboxkrnl_memory.cpp`: aceptar `X_PAGE_WRITECOMBINE` sin `X_PAGE_READWRITE` y tratar
  `min_addr_range == 0xFFFFFFFF` como sin límite inferior. No cambió el comportamiento visible;
  la asignación sigue devolviendo 0 por falta de hueco real. Ver `docs/BUGS.md`, fallo 4.
