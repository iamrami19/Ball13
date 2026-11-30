# Project memory — MLB 2K13 native Windows port

Updated 2026-11-15. Maintain this file after every milestone and significant experiment. **Never log game contents, private paths beyond what is necessary, keys, or copyrighted assets.**

## Decisions fixed by owner

- SDK: `rexglue/rexglue-sdk`, tag `v0.10.0` (commit prefix `f5337cd`).
- Work folder: `C:\Project` (not accessible from this session).
- Build goal: native Windows executable using SDK's kernel, D3D12 GPU and audio; no replacement renderer/kernel.
- Ordered milestones: title screen -> crash fixes -> input replay -> frame pacing at 60 fps -> QoL -> source-only GitHub release.
- No game data or generated recompiled code in repository. No installs/deletion/push/publish without prior approval. No test builds while playing.
- Measure before changes. One documented SDK patch diff, retain only improvements.

## Verified externally (source inspection, **not** local runtime)

- Official `v0.10.0` release and tag exist; official release identifies commit prefix `f5337cd`.
- v0.10.0 `rexglue init` requires an existing extracted XEX and accepts `--project-name`, `--project-root`, `--xex-path`, optionally `--game-root`.
- v0.10.0 `rexglue codegen` takes a manifest TOML as positional argument and can auto-discover `*_manifest.toml` in the working directory.
- SDK's v0.10.0 Windows preset includes `win-amd64` and `win-amd64-release`; project init template uses `win-amd64-debug` and `win-amd64-release`.
- SDK license file is BSD-3-Clause.

## Unverified / assumptions

- The user's ISO is from Xbox 360 and contains a usable extracted XEX.
- Exact ISO path, extracted XEX path, GPU model, controller model are placeholders, not facts.
- Clang, Ninja, Git, CMake, Visual Studio C++ tools, D3D12 GPU driver on the Windows PC.
- Successful compilation of the SDK and title codegen and app; game compatibility/boot; frame rate and input mapping.
- Exact downstream native executable path; inspect CMake output after building.

## Milestone summary

| Milestone | Status | Evidence | Next gate |
|---|---|---|---|
| 1 SDK + title screen | NOT STARTED | Official source/docs only; no Windows build | Confirm exact game XEX/path, hardware, approval and not playing |
| 2 Crash fixes | BLOCKED | none | Successful title-screen boot |
| 3 Input record/replay | BLOCKED | none | Crash baseline |
| 4 60fps frame pacing | BLOCKED | none | Replay baseline |
| 5 QoL | BLOCKED | none | Stable framerate |
| 6 Publish | BLOCKED | none | Owner approval, account and visibility |

## Experiment log (append only, include rollback)

| Date | Repro ID | Baseline measurement / stack | Patch ID | After measurement | Keep / Revert | Notes |
|---|---|---|---|---|---|---|
| | | | | | | |

## Milestone 1 checklist

- [ ] Owner explicitly approves install/build and confirms not playing
- [ ] Non-sensitive prerequisites confirmed with read-only script
- [ ] Extracted XEX found outside repository, ISO/game dump retained locally
- [ ] SDK checked out with `v0.10.0` and actual HEAD hash recorded
- [ ] SDK configured, built and installed; logs retained outside Git
- [ ] `rexglue init` produced app project with extracted XEX path
- [ ] `rexglue codegen` run, warnings and logs recorded locally
- [ ] Native game built and booted; screenshot/title screen observed
- [ ] User reviews results before milestone 2

## External references inspected 2026-11-15

- https://github.com/rexglue/rexglue-sdk/releases/tag/v0.10.0
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/init_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/codegen_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/CMakePresets.json
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/resources/templates/init/cmake_presets.inja
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/LICENSE

## 2026-11-15 — Segunda sesión: investigación, sin ejecución de builds

- Consultados repositorios: The Bigs 2 Recompiled (el ejemplo más similar), Army of Two, Splatterhouse y Sonic Unleashed; 360tools para triage.
- Corroborados desde el tag v0.10.0 los flags `init --project-name --xex-path --game-root --project-root`, `codegen [manifest]` y preset `win-amd64`. La wiki antigua ofrece ejemplos con opciones obsoletas.
- Incorporados `docs/RESEARCH.md`, `docs/MILESTONES.md`, `scripts/inspect-game.ps1`; corregido el plan para definir `$rex` antes de codegen y usar el prefijo CMake explícito.
- Sin instalación, extracción, compilación, codegen, pruebas de juego, código generado ni publicación. Milestone 1 PENDIENTE.
- Espera permiso para operaciones arriesgadas, ISO/XEX reales y confirmación de que el dueño no está jugando.

## 2026-11-15 — Inspección y preparación local

- El proyecto se ubica en la subcarpeta MLB2K13-Recomp. La carpeta superior contiene los archivos del juego y queda fuera del repositorio.
- default.xex: 4 792 320 bytes, cabecera XEX2. La integridad completa y la compatibilidad siguen pendientes. No se encontró ISO en la carpeta.
- Versiones comprobadas: Git 2.56.0, CMake 4.4.4, Clang x64 19.1.5 y Ninja 1.12.1. Clang y Ninja están en VS 2022 Build Tools. Windows SDK localizado: 10.0.26100.0.
- No se ha instalado ni compilado el SDK. No se ha inicializado, recompilado ni arrancado el juego.
- Los cambios del SDK se consolidarán en patches/rexglue-v0.10.0.patch cuando exista un cambio comprobado.
- Windows bloqueó el acceso al ZIP oficial win-amd64 durante la verificación SHA-256. Su integridad quedó sin verificar.
- Fuentes descargadas: v0.10.0, commit f5337cdc947ff6d4c4196737e2c807a48f2a1fc2, 23 submódulos verificados.
- Primer build Release: falló en lzxd.c porque el enlace simbólico quedó como texto. Se guardó un único diff que usa el fuente y los encabezados originales de libmspack.
- El SDK se compiló en Release, se instaló localmente y se comprobó su CLI.
- CLI verificado: 0.10.0. SHA-256 del XEX local: F722C338A6BD14E0B6AB8C61502F4398E93E721A43E488E3269ED11795C87D0F.
- rexglue init completado. Código de salida de codegen: 0. Diagnóstico local: codegen-phase1.log.
- Configuración del port: win-amd64-release. Resultado de compilación: 0. Diagnóstico: build-phase1.log.
- Código generado: 283 archivos. Avisos: dos vmaxuw sin implementar, una rama condicional sin resolver y una función que supera el tamaño objetivo del archivo generado.
- El port enlazó correctamente en Release. Ejecutable: out/build/win-amd64-release/mlb2k13.exe.
- La revisión automática rechazó abrir el port y solicitó un permiso específico para el arranque. No se ejecutó la prueba.
- Prueba de arranque autorizada: PID 4128. Sigue activo, ventana: mlb2k13 [rexglue-v0.10.0-Release]. Diagnóstico: boot-phase1.log.
- Segundo arranque con el complemento Xenos del SDK. PID 19924. Terminó con código 1. Diagnóstico: boot-phase1-xenos.log.
- Tercer arranque con rexgpu-xenos.dll junto al ejecutable y --gpu_plugin xenos. PID 20136. Terminó con código -1073740791. Diagnóstico: boot-phase1-d3d12.log.
- Se comprobó que 0x82949080 contiene código del XEX y faltaba de la tabla. Manifiesto corregido con rango hasta 0x82949178. Registro y compilación verificados. Nuevo arranque: Terminó con código -1073740791. Ver boot-function-registration.log.
- La nueva prueba superó la llamada a 0x82949080, inicializó audio y se detuvo por una llamada sin registrar a 0x828E1A30. La pantalla de título sigue pendiente. Los avisos de MmAllocatePhysicalMemoryEx persisten.
- Se registró 0x828E1A30 con fin exclusivo 0x828E1A68. 0x828E1A44 quedó como bloque interno y se resolvió la rama a 0x828E1A3C. Compilación Release verificada. Arranque: Terminó con código -1073740791. [2026-11-15 13:00:01.565] [critical] [core] [t7668] [FATAL] Call to invalid or unregistered function at guest address 0x82943900 Ver boot-828e1a30.log.
- Auditoría del XEX: 54 destinos indirectos añadidos al manifiesto y comprobados en la tabla de 43775 entradas. Criterios: referencias en tablas con al menos tres destinos ya conocidos, inicio tras una transferencia de control y límites verificados mediante flujo PPC. SDK sin cambios adicionales. Arranque: Terminó con código -1073741795.  Ver boot-function-audit.log.
- La prueba superó el fallo en 0x82943900. El proceso terminó con 0xC000001D (instrucción ilegal); el log no identifica la instrucción exacta y la pantalla de título sigue pendiente. La auditoría estática no demuestra cobertura total de los destinos calculados en ejecución.
- El usuario oyó audio en la prueba anterior antes del cierre. El diagnóstico capturó UD2 en mlb2k13.exe+0x1A50EDF, función 0x822ED210, causado por un switch generado con un solo caso. La tabla del XEX en 0x822ED3CC tiene doce destinos. Añadida al manifiesto y verificados los doce casos tras compilar.
- Nueva prueba tras corregir la tabla: Sigue activo, ventana: mlb2k13 [rexglue-v0.10.0-Release].  Ver boot-switch-822ed3c8.log.
- Confirmación visual tras corregir la tabla: el juego renderizó Saving Roster, Saving Difficulty Sliders y Saving MLB Today. Se crearon archivos de guardado, incluido Player Progression.PPF, en out/phase1-user. Última captura: fondo negro; proceso 21052 seguía abierto y respondía. No se verificó la pantalla de título. Pila nativa parcial y bytes de la excepción original en debug-illegal-instruction.log.
- Con los guardados existentes se reprodujo pantalla negra seguida de 0xC0000005 tras 27–29 s. El depurador capturó RVA nativo 0x1CF660D, que el mapa de enlace ubicó en sub_82893818. La instrucción PPC en 0x82893868 (stw r9,12(r8)) usa r8=0, leído de 8(r4). El origen del nulo y su relación con las asignaciones físicas rechazadas no se han confirmado. Ver boot-existing-saves.log, debug-null-write.log y boot-null-write-trace.log.
- Prueba de perfil limpio: pantalla negra sin cierre inmediato; se crearon guardados. El muestreo observó un hilo activo en 0x828F86C0 y varios hilos en espera. La traza mostró asignaciones físicas alternativas exitosas tras los dos rechazos. Se corrigieron vmaxuw y los saltos condicionales de CTR a funciones conocidas en el único diff del SDK. Compilación y código generado comprobados.
- Prueba con el SDK corregido y guardados existentes. Salida: -1073741819. Ver boot-after-ppc-fixes.log.
- Control con copia del perfil sin User.USR ni su cabecera. Salida: -1073741819. Ver boot-profile-without-usr.log.
- Tras las correcciones PPC, el perfil existente y una copia sin User.USR reproducen la misma escritura en 0x0000000C. Omitir ese archivo no impide el fallo. Las dos correcciones eliminan errores comprobados de traducción, pero no mejoraron el arranque. Fase 1 abierta; falta rastrear quién puso a cero el enlace del bloque que usa 0x82893868.
- Punto de vigilancia y desensamblado: ByteStream::Write sobrescribía el enlace al cargar un ajuste del perfil. 0x63E83FFF almacenaba 1024 bytes y codifica una reserva de 1000. XamUserReadProfileSettings ahora calcula el mayor de ambos tamaños y devuelve la longitud requerida con búfer insuficiente. Runtime recompilado, diff único actualizado. Prueba con guardado existente: Activo tras 42 s. Ver boot-after-profile-buffer.log.
- Tras corregir el tamaño del búfer, con guardados existentes se superaron 42 s sin la violación previa; la comprobación visual mostró negro. Control con perfil nuevo: Activo tras 45 s. Ver boot-profile-buffer-new.log.
- Verificación visual del perfil nuevo: apareció Saving MLB Today y, después, la pantalla volvió a negro. La pantalla de título no se confirmó. La corrección del búfer superó el tiempo del cierre anterior en ambos controles.
- Pantalla negra: el muestreo del hilo principal señaló NtWaitForSingleObjectEx. Con instrumentación temporal, el evento F800009C devolvió éxito repetidamente y D3D12 siguió recibiendo swaps (al menos 4200, 1280x720). Se observó la portada de MLB 2K13 con Loading Player Progression durante la carga y luego negro. La compilación normal también mostró negro, tanto con presentación en el hilo de la ventana como con una copia del perfil sin Player Progression. El menú interactivo sigue pendiente. Próxima medición: comprobar si el fotograma invitado contiene color antes de llegar a la ventana. Ver boot-black-probe.log y post-save-stacks.log.
- Direct3D 12, lectura de los píxeles del presentador: muestra 2520 con 837239 de 921600 píxeles con color; muestra 2700 y posteriores totalmente negras, aunque continuaron los intercambios de fotogramas. Se vio la portada mientras cargaba MLB Today / Living Season. Tanto la ruta ROV como readback_resolve=full reprodujeron la transición a 0 píxeles con color. El negro ya existe en la imagen de salida de ReXGlue antes de mostrarse en la ventana. Queda por distinguir si el juego deja de emitir los dibujos de la interfaz o si se pierden durante el renderizado o la conversión del fotograma. Diagnóstico temporal revertido en fuentes. Logs boot-pixel-probe.log, boot-pixel-probe-rov.log y boot-pixel-probe-readback.log.

## 2026-11-29 — Órdenes de dibujo durante la pantalla negra
- El port sigue emitiendo dibujos. En el primer muestreo, al pasar a negro el intervalo de 180 fotogramas pasó de aproximadamente 12000 a 159080 llamadas de dibujo y mantuvo 180 copias.
- Segunda copia diagnóstica: todas las llamadas observadas alcanzaron el retorno de éxito final de IssueDraw (línea temporal 2741); no se observaron retornos de error ni descartes anticipados. Esto verifica la ruta de CPU del SDK; no demuestra que cada dibujo produzca píxeles.
- Desactivar d3d12_bindless mediante un argumento de prueba mantuvo el proceso activo durante 55 segundos y la comprobación visual volvió a mostrar negro.
- La instrumentación se revirtió en las fuentes. El parche único conserva las correcciones anteriores. El menú sigue pendiente. Logs boot-draw-probe.log, boot-draw-reasons.log y boot-no-bindless.log.
- Siguiente diagnóstico concreto: comparar máscaras de escritura de color, shaders activos y la rampa de gamma entre la carga con imagen y la escena negra para localizar la etapa que elimina el color.
- 2026-11-29: ColorProbe confirmó gamma estable (tabla roja media 503, máxima 1023; PWL media 33024, máxima 65472) y cero dibujos con máscara de color vacía en los intervalos medidos. Los dibujos con pixel shader y escritura de color continúan durante la transición.
- La prueba ColorProbe terminó con escritura inválida en 0x4806A87C. Se reprodujo el mismo cierre con la compilación normal bajo depuración. RVA 0x2932EB1, función 0x822E8970. El desensamblado lo sitúa en stw r10,124(r11), después de leer el enlace 116(r29); el destino implica r11=0x4806A800. Falta capturar quién escribe ese enlace. No se ha demostrado que esta corrupción sea la causa de todos los casos de pantalla negra.
- Evidencia nueva: boot-color-probe.log, debug-scene.log y boot-scene-debug.log. Instrumentación temporal restaurada en fuentes; el parche de correcciones se mantiene único. Fase 1 sigue abierta.

## 2026-11-29 — Capturas reales de ventana, swap y superficies
- Acceso verificado al equipo y a todas las rutas. No había procesos mlb2k13 ni rexgpu en ejecución.
- Prueba de fecha interna (out\guest-date-probe, 2013-06-01): sin efecto. Mismo patrón que boot-pixel-probe-readback.log, contenido hasta el fotograma ~2160 y negro en 2340. Ver boot-guest-date-probe.log.
- Capturas reales de la ventana con PrintWindow (work\capture-window.ps1): 22 s portada con "Press START to continue"; 45–65 s diálogos Loading Player Progression y Loading User Profile; 85 s y 150 s negro puro con el proceso vivo. No es una transición larga. Ver out\window-capture\.
- Control sin --gpu_allow_invalid_fetch_constants con las mismas marcas: imagen a 65 s, más lejos que con el flag (negro a 45 s). El flag no es la causa; la diferencia fue de tiempo. Descartado.
- Ejecución de 150 s: cero accesos inválidos. El negro no depende de los fallos A/B/C.
- Sonda IssueSwap: el búfer frontal nunca cambia, 0x0282A000 a 1280x720 en 2641 intercambios. No hay cambio de swap. Ver boot-swap-probe.log.
- Sonda IssueDraw: antes y después del negro, edram=4, pitch=1280, z_en=1, z_func=3 (less-equal), z_write=0, zb=0x000002D0, zfmt=0, cb=0x00000000, cfmt=0. No hay cambio de superficie de color ni de profundidad. Los dibujos posteriores son tiras de triángulo pequeñas (idx=4, 9, 15, 82), compatibles con quads de interfaz. Ver boot-surf-probe.log.
- Fallo C confirmado en la instrucción: sub_8258EC58 pasa r4=r31+80 y r3=*(r31); sub_8258DD60 compara r4 con *(r3+1716)+80 y, si coinciden, lee *(r4+20) y *(r4+24). Traza: r4=0xBB1CE220, +20=0x65F99DAF, +24=0x01DE0999, y la violación ocurre en la primera llamada. El objeto en 0xBB1CE1D0 tiene basura en +100 y +104. Es intermitente: no apareció en la ejecución de 150 s.
- MmAllocatePhysicalMemoryEx rechaza dos llamadas al arranque porque protect_bits no incluye X_PAGE_READONLY (0x2) ni X_PAGE_READWRITE (0x4) y devuelve 0. Código en _sdk\rexglue-sdk\src\kernel\xboxkrnl\xboxkrnl_memory.cpp:355. Falta registrar los bits reales que pasa el título.
- Instrumentación temporal revertida en generated\default\mlb2k13_recomp.{47,132,133}.cpp y en _sdk\rexglue-sdk\src\graphics\d3d12\command_processor.cpp. Verificado con grep: cero restos.
- Toolchain: el enlace fallaba por _mm_xor_ps indefinido. Causa: CMakeCache.txt conservaba CMAKE_CXX_FLAGS=-isystem .../MSVC/14.44/include, que anteponía el xmmintrin.h de MSVC al de clang. Con vcvars64 de VS2022 y CMAKE_CXX_FLAGS vacío el enlace completa 146/146. Además hizo falta excluir simde_mm_stream_pi en clang < 20 en simde/x86/sse.h.
- El enlace fallido borra mlb2k13.exe. Copia intacta en out\guest-date-baseline\mlb2k13.exe, SHA-256 1395f7a3eb3115a08bd47eb393a7ad610a611868d0111af14b4e3a09b014b395.
- Siguiente paso concreto: registrar los protect_bits reales de MmAllocatePhysicalMemoryEx y determinar si el título usa el 0 devuelto; y comprobar si los quads de interfaz posteriores al negro llegan con vértices fuera de pantalla o con textura negra.

## 2026-11-29 — MmAllocatePhysicalMemoryEx: bits reales y solapamiento de asignaciones

Hechos medidos (no hipótesis), con el port compilado contra el SDK instalado:

1. El título pide dos bloques write-combined de 4 MB con alineación de 64 MB:
   `size=0x400000 protect=0x20000400 min=0xFFFFFFFF max=0x04000000 align=0x4000000`.
   `0x20000000` = `X_MEM_LARGE_PAGES`, `0x400` = `X_PAGE_WRITECOMBINE`; no incluye
   `X_PAGE_READWRITE`. Llamadores: `sub_8287A278` (recomp.103.cpp:29161), en
   `lr=8287A2E8` y `lr=8287A314`, ambos vía `sub_82924C38` (recomp.14.cpp).
   Sonda temporal `[PROTECT-PROBE]` en `sub_82924CC0`/`sub_82924C38`: 2 líneas, luego revertida.

2. Xenia aplica el mismo rechazo (`bad protection bits` → return 0), así que el 0 no es
   exclusivo de ReXGlue. El issue rexglue#97 (ChromeHounds) muestra el mismo par de líneas
   y fue cerrado como comportamiento específico del título.

3. Cambio conservado en el SDK (`src/kernel/xboxkrnl/xboxkrnl_memory.cpp`):
   - si faltan READONLY/READWRITE pero hay WRITECOMBINE o NOCACHE, se añade READWRITE
     (memoria write-combined sigue siendo legible/escribible);
   - `min_addr_range == 0xFFFFFFFF` se trata como "sin límite inferior" en vez de
     `sat_sub` → 0.
   Con esto la asignación ya no se rechaza en el chequeo, pero **sigue devolviendo 0**
   porque el heap no encuentra rango contiguo. No cambia el comportamiento visible.

4. **Corrección de un hallazgo previo mío (era erróneo).** Con traza en
   `PhysicalHeap::AllocRange` y en `BaseHeap::Release` se ve la secuencia real:
   - alloc 1 `size=0x1eb80000` → `parent_address=0x1120000`, `free_after=295`
   - `Release self=<heap padre> base_page=4384 pages=125824 free_after=126119`
   - `Release self=<heap 0xa0000000> base_page=274 pages=7864 free_after=8140`
   - alloc 2 `size=0x1da80000` → `parent_address=0x2220000`, `free_after=4647`
   El título **sí libera** el bloque de 492 MB antes de pedir el de 474 MB. No hay
   solapamiento ni bug del asignador: mi conclusión anterior era incorrecta y queda anulada.
   `MmFreePhysicalMemory` no aparece en la traza porque la liberación llega por otra ruta.

5. Consecuencia real: tras la alloc 2 quedan 4647 páginas de 4 KB (~18 MB) libres en el heap
   de 512 MB, y el bloque de 4 MB con alineación de 64 MB no cabe. En hardware real ocurre lo
   mismo (474 MB + resto > 512 MB), así que devolver 0 es el comportamiento esperado y el
   título lo maneja. **Esta asignación no es la causa del negro.**

6. Estado: todas las sondas revertidas. `git checkout` de `xmemory.cpp` y
   `xboxkrnl_memory.cpp`; 0 coincidencias de `HEAP-PROBE`/`PROTECT-PROBE`. El cambio de
   `protect_bits` y el de `min_addr_range` también se revirtieron por no aportar mejora
   medible. Permanece solo el parche de simde en el submódulo `thirdparty/simde`.

Siguiente línea de investigación (no la asignación): el negro con dibujos y swaps activos
apunta al resolve de EDRAM hacia el búfer frontal. Instrumentar el resolve en
`src/graphics/d3d12/command_processor.cpp` y contar resolves antes y después del negro.
