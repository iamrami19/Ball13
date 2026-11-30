## Qué cambia

<!-- Una frase. Si toca varios fallos, sepáralos en varios PR. -->

## Fallo que corrige

<!-- Enlace al issue o a la entrada de docs/BUGS.md. -->

## Medición

| | Antes | Después |
|---|---|---|
| Métrica | | |
| Cómo se midió | | |

<!-- Sin número antes/después el PR queda como no verificado. -->

## Comprobaciones

- [ ] Una sola variable modificada.
- [ ] Instrumentación temporal revertida (grep sin coincidencias).
- [ ] Sin archivos del juego ni código generado en el diff.
- [ ] `docs/BUGS.md` o `docs/RESEARCH.md` actualizados si cambia lo que afirman.
- [ ] Compila con `cmake --build out\build\win-amd64-release --target mlb2k13`.
- [ ] Si toca el SDK, el cambio está en `patches/rexglue-v0.10.0.patch` y el SDK se reinstaló.

## Verificado / no verificado

<!-- Di qué comprobaste con una captura o un registro y qué sólo supusiste. -->
