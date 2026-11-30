# Cómo colaborar en Ball13

Gracias por querer ayudar. El proyecto está bloqueado en un fallo concreto —la pantalla negra
tras las cargas— y cualquier mano extra sirve. Estas reglas existen para que las conclusiones
se puedan comprobar, no para poner trabas.

## Lo primero: no traigas el juego

No subas ISO, XEX, PK4, recursos extraídos, capturas con activos reconocibles del juego ni
código C++ generado. Los pull requests que los incluyan se cierran sin revisar. Trae tu propia
copia y pásale la ruta con `--game_data_root`.

## Entorno

| Pieza | Versión usada y verificada |
|---|---|
| Windows | 10.0.26300 x64 |
| Visual Studio Build Tools | 2022, MSVC 14.44.35207 |
| Clang | 19.1.5 (`VC\Tools\Llvm\x64\bin`) |
| CMake | ≥ 3.25 con Ninja |
| ReXGlue SDK | v0.10.0, commit `f5337cd` |
| GPU de referencia | AMD RX 6600, Direct3D 12 |

Otros equipos son bienvenidos, pero dilo en el issue: un fallo de GPU no se reproduce igual en
todas las marcas.

## Reglas de trabajo

1. **Una variable por experimento.** Un cambio, una medición, una conclusión.
2. **Mide antes de cambiar.** Registro, captura o pila de llamada del fallo, y el mismo registro
   después. Sin número antes/después no hay mejora demostrada.
3. **Revierte lo que no mejora.** Los experimentos descartados se anotan en `docs/RESEARCH.md`
   para que nadie los repita.
4. **No simules éxito.** No vale «compila», «suena audio» o «sigue abierto» como prueba de que
   algo funciona. Una pantalla se verifica con una captura leída, no con una suposición.
5. **No toques el juego del usuario.** Nada de borrar datos, cambiar la fecha del sistema ni
   modificar archivos originales.
6. **Un parche del SDK, un diff.** Cualquier corrección del SDK va en
   `patches/rexglue-v0.10.0.patch`, acumulado y mínimo, con el fallo reproducible que lo
   justifica.

## Flujo de un pull request

```bat
git clone https://github.com/iamrami19/Ball13.git
cd Ball13
git checkout -b fix/descripcion-corta
```

1. Describe el fallo y cómo lo reprodujiste.
2. Aplica el cambio mínimo.
3. Adjunta la medición antes y después en la descripción del PR.
4. Actualiza `docs/BUGS.md` o `docs/RESEARCH.md` si tu cambio altera lo que allí se afirma.
5. Abre el PR contra `main`. No lo fusiones tú: lo revisa el dueño.

## Dónde hace falta ayuda

- **Pantalla negra a los ~85 s.** Es el bloqueante. Ver `docs/BUGS.md`, fallo 1.
- **Resolve de EDRAM hacia el búfer frontal.** Los draws y los swaps siguen; el sospechoso es el
  resolve, no la emisión de geometría.
- **Escrituras en dirección inválida** en `sub_822E8970` y `sub_8258DD60`.
- **Exports del kernel en stub** que el título consulta al arrancar.
- **Reproducción de entrada determinista** para poder comparar ejecuciones (hito 3).

## Estilo de código

- C++20, sin dependencias nuevas sin justificarlo en el PR.
- Comentarios en español o inglés, pero coherentes dentro del archivo.
- Nada de instrumentación temporal en un PR: se revierte antes de enviarlo.
- Los registros y capturas van a `out/`, que está ignorado por Git.

## Licencia de tu aportación

Al enviar un pull request aceptas que tu contribución se distribuya bajo
**GPL-2.0-or-later**, la misma licencia del proyecto.
