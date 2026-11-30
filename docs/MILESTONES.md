# Fases y comprobaciones
Prohibido compilar cuando el dueño esté jugando. No clonar/instalar/borrar/compilar/publicar sin permiso. Se solicita aprobación al terminar cada fase.

## 1. SDK + título
- [x] Herramientas, versión, hash del tag y hardware identificados.
- [x] Con autorización: construir e instalar ReXGlue v0.10.0 bajo `_sdk/` (ignorado).
- [x] ISO propia extraída **fuera** de `C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp`; `default.xex` verificado como XEX2; guardar hash local sin distribuir fichero.
- [x] Con autorización: `rexglue init` y `rexglue codegen`; guardar errores y tiempos, sin inventar pistas de funciones.
- [x] Con autorización: compilar, arrancar y comprobar **visualmente** pantalla de título en PC (captura a 22 s).
- [ ] Menú principal visible y navegable; sesión de juego verificada. Bloqueado por la pantalla negra (`docs/BUGS.md`, fallo 1).
- [x] Entregar resumen corto de lo verificado y lo supuesto; pedir aprobación.

## 2. Crash fixes
- [ ] Fallo reproducible, pila de llamada y baseline antes de tocar código.
- [ ] Resolver límites de función, excepciones FP y funciones no registradas sólo según fallos concretos.
- [ ] Conservar sólo mejoras medidas; único parche SDK `patches/rexglue-v0.10.0.patch` si necesario.

## 3. Grabación/replay de control
- [ ] Instrumentar la entrada disponible en ReXGlue, no crear subsistema paralelo.
- [ ] Reproducir la misma secuencia de juego con logs y resultados consistentes.

## 4. 60 FPS sin tirones
- [ ] Replay fijo, captura >=60 segundos; mediana, p95, p99, peor hitch, frames >16.67 y >33.3 ms.
- [ ] Verificar velocidad de simulación (evitar 2× velocidad si lógica corre a 30 Hz).
- [ ] Documentar resultados antes/después; revertir experimentos sin beneficio.

## 5. Calidad de vida
- [ ] Menú en juego; selector ISO local; icono original; acceso directo; persistencia de configuración.

## 6. GitHub
- [x] Confirmar cuenta y visibilidad; licencias y README 'trae tu propia copia'.
- [x] Auditar historial y archivos: nunca ISO/XEX/PK4, activos ni código generado; releases con **fuente solamente**.
- [ ] Pedir permiso antes de publicar, enviar cambios o crear releases. Repositorio `iamrami19/Ball13` preparado; falta crearlo en GitHub y subir.
