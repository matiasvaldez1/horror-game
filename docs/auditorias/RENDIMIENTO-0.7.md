# Rendimiento — presupuesto, mediciones y plan (0.7)

Godot 4.6.3, renderer Compatibility (OpenGL 3.3; en macOS va sobre Metal), vista 3D en un `SubViewport` de 576 × 324 escalado sin filtrar, MSAA 4x. Hoy se exporta a macOS universal y a Windows x86_64.

Este documento es un **plan con mediciones**. No es una refactorización. Solo se aplicó un arreglo trivial: el tirón de las 03:12 (sección 4).

## 1. Presupuesto por cuadro

| Plataforma objetivo | Meta | Presupuesto por cuadro | Reparto orientativo |
|---|---|---|---|
| Mac de desarrollo (Apple M4 Pro, 120 Hz) | 120 FPS con vsync | **8,3 ms** | Hoy usa ~4,5 ms; sobra margen. |
| Mac modesta (M1 / Intel Iris Plus) | 60 FPS | **16,6 ms** | — |
| **PC Windows modesta con iGPU Intel** (UHD 620 / Iris Xe, 8 GB, 1080p) | 60 FPS estables; piso 30 FPS en modo bajo | **16,6 ms** (33,3 ms en modo bajo) | CPU de juego ≤ 4 ms · física ≤ 2 ms · render CPU ≤ 4 ms · GPU ≤ 10 ms |
| Cualquier plataforma | Sin tirones | **Ningún cuadro > 50 ms** después de la carga | Un cambio de etapa entra en 3 cuadros. |

Límites duros para Compatibility, según la [doc de renderers](https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html):

- **Llamadas de dibujo**: ≤ 600 por vista de juego y ≤ 1.000 en la portada. Es lo que una iGPU Intel con un driver GL de Windows aguanta cómodo con margen. Compatibility **no tiene instanciado automático**: dos mallas iguales son dos llamadas, salvo que vayan en MultiMesh.
- **Luces**: ≤ 8 omni por malla (`rendering/limits/opengl/max_lights_per_object`, valor por defecto 8). Las luces con sombra se dibujan en **varias pasadas**, así que cada malla alcanzada por una luz con sombra se vuelve a dibujar. Tope: 2 sombras activas a la vez.
- **Memoria de video**: ≤ 256 MB. Hoy usa 77 MB.

## 2. Cómo se mide

`juego/medicion/medir_rendimiento.gd` es nuevo. Corre con ventana porque la lluvia no se arma en headless. `--always-on-top` evita que macOS deje de dibujar una ventana tapada: si queda tapada, todas las vistas dan el mismo número.

```
"./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
    --script res://medicion/medir_rendimiento.gd -- [--segundos 4] [--csv /tmp/r.csv] [--presupuesto] [--desglose] [--msaa 0|2|4|8] [--escala .75] [--vsync]
```

Qué mide:

- **Por vista** (portada, shop, góndolas, playón, depósito, baño, gomería, clímax en la caja y en el playón con tormenta):
  - ms por cuadro: promedio, p95 y peor;
  - llamadas de dibujo, objetos y primitivas;
  - tiempo de proceso y de física (`Performance.TIME_PROCESS` es el **máximo del último segundo**, no el promedio);
  - render CPU de la vista (`viewport_get_measured_render_time_cpu`);
  - nodos, VRAM y texturas;
  - reproductores de audio sonando y cuerpos activos.
- **Tirones**: el tiempo de la llamada más los dos cuadros que le siguen, para `de_madrugada()`, el salto completo a las 03:12 y un relámpago cercano.
- **Carga**: el armado de la escena y el primer cuadro dibujado.
- **Luces**: luces visibles, luces con sombra, partículas y MultiMesh.
- **`--desglose`**: apaga el proceso de cada sistema y compara el cuadro medio.

Limitación: en esta Mac `viewport_get_measured_render_time_gpu` da 0. Las consultas de tiempo de GPU no funcionan en GL sobre Metal. Para GPU hay que medir en Windows o usar Xcode Instruments / Metal HUD (`MTL_HUD_ENABLED=1`).

## 3. Mediciones actuales

Apple M4 Pro, ventana de 1152 × 648, sin vsync, 4 s por vista tras 30 cuadros de asentado. Valores después del arreglo de la sección 4 (son iguales a los de antes salvo los tirones).

| Vista | ms medio | p95 | peor | FPS | Llamadas | Primitivas | Render CPU | Proceso (máx/s) | Física | Sonando |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Portada | 5,27 | 7,93 | 11,2 | 190 | **890** | 81 k | 2,94 | 11,1 | 0,46 | 9 |
| Shop (caja) | 4,36 | 7,00 | 9,8 | 230 | 625 | 122 k | 2,17 | 10,2 | 0,73 | 9 |
| Góndolas | 3,00 | 5,12 | 9,2 | 333 | 343 | 90 k | 1,34 | 8,5 | 0,53 | 10 |
| Playón | 1,98 | 3,72 | 9,3 | 504 | 116 | 13 k | 0,61 | 7,1 | 0,77 | 11 |
| Depósito | 1,89 | 3,51 | 7,9 | 530 | 71 | 9 k | 0,49 | 7,9 | 0,57 | 10 |
| Baño (desde el pasillo) | 4,76 | 7,18 | 11,4 | 210 | **768** | **142 k** | 2,62 | 10,4 | 0,54 | 10 |
| Gomería | 1,98 | 4,07 | 8,5 | 505 | 131 | 19 k | 0,64 | 9,0 | 0,59 | 9 |
| Clímax 03:12, caja, tormenta | 4,34 | 6,58 | 10,1 | 230 | 592 | 133 k | 2,09 | **15,9** | 0,63 | 11 |
| Clímax 03:12, playón, tormenta | 2,21 | 4,07 | 8,7 | 453 | 92 | 23 k | 0,58 | 8,2 | 0,56 | 12 |

Otros datos:

- **Carga**: la escena se arma en 0,81–0,90 s y el primer cuadro se dibuja a los ~3,4 s. Ese tiempo incluye compilar los sombreadores de la portada.
- **Arranque**: el peor de los primeros 90 cuadros fue de 22–40 ms. La 0.5 medía ~300 ms; ese tirón hoy está tapado por la carga.
- **Escena**: 2.193 nodos, 20 omni y 1 direccional visibles, **2 con sombra** (el foco de la caja y el rayo). 33 `CPUParticles3D` y 4 MultiMesh.
- **Memoria**: 77 MB de VRAM, de los cuales 68 MB son texturas.
- **Audio**: 33–34 reproductores y 9–12 sonando a la vez. Cada golpe, cada `play_fx` y **cada letra de diálogo** crean un reproductor nuevo y lo liberan.
- **MSAA**: en el M4 cuesta poco. Sin MSAA, el shop baja de 4,36 a 4,05 ms y la VRAM de 77,8 a 72,1 MB. En una iGPU pesa más, porque allí el límite es el ancho de banda. La entrada de MSAA en `Viewport.msaa_3d` usa el enum: el `2` que imprime el script es 4x.
- **Desglose** en el shop, con un cuadro de 4,43 ms. `objetos` (los ~50 cuerpos más su `_physics_process`) cuesta **0,81 ms**. `titulo` sigue costando 0,18 ms en pleno juego, `sonido` 0,12 y `clima` 0,09. Perro, gente, mate, tareas, mostrador y gomería cuestan menos de 0,1 ms cada uno.

**Lectura.** En la Mac el cuello es **CPU**: entre el render CPU y el proceso se van 4–5 ms, y la GPU sobra. En Windows con iGPU el riesgo cambia de lado. Las vistas con 600–900 llamadas (portada, baño, caja) van a depender del costo por llamada del driver GL de Intel. Sumadas al MSAA 4x y a las pasadas extra de las luces con sombra, ahí es donde se va a caer primero. **Hay que medir en una iGPU real antes de publicar** (prioridad 1).

## 4. Tirón de las 03:12: causa y arreglo aplicado

| Momento | Antes | Después |
|---|---:|---:|
| `de_madrugada()`, la llamada | 30–54 ms | 7 ms |
| `de_madrugada()`, cuadro siguiente | **108–117 ms** | 5 ms |
| Salto a las 03:12 completo (`tarde()` desde el panel), llamada + cuadro siguiente | 70 + 117 ≈ **187 ms** | 23 + 13 ≈ **36 ms** |

La causa, aislada parte por parte con una sonda:

1. **`_textura_vaho()`** pinta 128 × 128 píxeles con `set_pixel` y tres muestras de ruido por píxel: **24 ms** ([tareas.gd:1189](../../juego/tareas.gd)).
2. **La primera mancha `"mano"`** se pinta igual, con `set_pixel` sobre 64 × 64, y tarda ~23 ms ([taller.gd:390](../../juego/taller.gd)).
3. **El cuadro siguiente tardaba ~110 ms.** Las manos del vidrio usan un `StandardMaterial3D` transparente con `CULL_DISABLED`. Esa variante no existía antes en ninguna malla, así que el driver compilaba su sombreador justo en ese cuadro. Compatibility **no tiene ubershaders ni precompilación de pipelines**: la [doc](https://docs.godotengine.org/en/4.6/tutorials/performance/pipeline_compilations.html) recomienda mostrar cada material al menos un cuadro durante la carga.

El arreglo, `tareas._calentar()`, llamado desde `build`:

- Pinta el vaho y las texturas de las manos al cargar. Suma unos 47 ms a la carga.
- Deja un plano de 5 × 5 cm **con alfa 0** y el mismo material, pegado al vidrio de la caja.

Mientras ese plano exista, el sombreador queda vivo, porque `BaseMaterial3D` libera el sombreador cuando no lo usa ningún material. Además, se dibuja (cuesta 1 llamada) cada vez que se mira el frente desde la caja. Lo que queda de los 23 ms del salto son `mate.envejecer` (4,5 ms), `gomeria.madrugada` (2,6 ms) y las pisadas, que van en `set_pixel` (~6 ms).

## 5. Problemas principales, con causa y evidencia

1. **Sin medición en el hardware objetivo.** Todo lo de arriba es de un M4 Pro. La auditoría 0.5 ya avisaba del riesgo con iGPU Intel. Se exporta a Windows y nunca se corrió ahí.
2. **Llamadas de dibujo en las vistas largas.** La portada tiene 890 y el baño visto desde el pasillo 768, con 142 k primitivas. Hoy `g.fundir` junta las cajas lisas por celdas de 4 m ([taller.gd:533](../../juego/taller.gd)), pero quedan sin fundir:
   - todo lo que tiene textura, emisión o transparencia;
   - los cilindros;
   - los `Label3D`;
   - los cuerpos.
   - `playa.gd` **no llama a `g.fundir`**: tiene 34 `g.box`, mientras que edificio, interior, gomería y mostrador sí funden.
   - No se usa `visibility_range` ni ningún culling por habitación. Desde la caja se dibujan el depósito, el baño y la gomería aunque no se vean.
3. **Pintar con `set_pixel` en GDScript.** `Piso.repintar` mezcla cada píxel en GDScript, con `get_pixel` y `set_pixel` sobre color y humedad ([taller.gd:174-206](../../juego/taller.gd)). Lo hace en cada frotada del trapeador y en cada pisada. Lo mismo pasa con `_imagen_mancha` y `_textura_vaho`. Unas 25 pisadas cuestan ~3 ms; una mano nueva, 23 ms.
4. **Compilación de sombreadores en caliente.** Cualquier material nuevo que aparezca a mitad del juego puede costar ~100 ms la primera vez: una variante transparente, de doble cara, emisiva o con sombra. Pasó a las 03:12. Pasaba con el rayo, que ya está calentado en `clima._calentar`. Va a volver a pasar con el exterior nuevo (pasto en MultiMesh, el caserío) si sus materiales no se precalientan.
5. **Audio sin pool.** `golpe()`, `play_fx()` y `voz()` hacen `AudioStreamPlayer(3D).new()`, `add_child`, `play` y `queue_free` en cada sonido ([audio.gd:139](../../juego/audio.gd), [audio.gd:262](../../juego/audio.gd), [audio.gd:283](../../juego/audio.gd)). `voz()` lo hace **por letra** del texto, a 34–48 letras/s. No hay tope de voces: una ráfaga de golpes (revolear la caja de envases) puede sumar decenas.
6. **Recorrido por cuadro de todos los objetos.** `objetos._physics_process` ([objetos.gd:401](../../juego/objetos.gd)) recorre los ~50 cuerpos a 60 Hz, con 6–8 `get_meta`/`set_meta` por cuerpo despierto. Es lo más caro del desglose: 0,81 ms con la física incluida. Con Jolt el costo de la física cambia, pero el bucle en GDScript queda.
7. **Lluvia en CPUParticles.** 7 zonas × 3 capas dan 21 emisores, más otros 12 `CPUParticles3D` ([clima.gd:62](../../juego/clima.gd)). La CPU simula y sube los buffers en cada cuadro, aunque la capa esté en alfa 0 en la calma.
8. **Proceso que no hace falta.** `titulo._process` sigue activo en el juego (0,18 ms). El `SubViewport` de la vista está en `UPDATE_ALWAYS` también detrás de pantallas opacas: pausa, diario, cierre ([turno.gd:43](../../juego/turno.gd)).

## 6. Plan priorizado

Escalas: impacto (I), esfuerzo (E) y riesgo (R), cada uno en 1–3. Primero va lo que más reduce el riesgo de publicar en Windows.

### Prioridad 1 — Medir en Windows con iGPU y armar el modo bajo (I3 · E1 · R1)

- Exportar con el preset "Windows" y correr `medir_rendimiento.gd` en una PC con Intel UHD/Iris Xe. Agregar `--csv` y pegar los resultados acá.
- Sumar a **Ajustes** un selector «Calidad: Alta / Baja». La opción Baja hace esto:
  - `vista.msaa_3d = MSAA_DISABLED`;
  - `vista.size` al 75 % (432 × 243), escalado *nearest*, que ya es la estética;
  - sombras apagadas en el foco de la caja y en el rayo;
  - `positional_shadow/atlas_size` en 1024;
  - lluvia al 50 %;
  - `max_lights_per_object = 4` (lo lee el proyecto al arrancar).
- En el primer arranque, elegir Baja si `RenderingServer.get_video_adapter_name()` contiene "Intel" y no "Arc".
- Ref.: [resolución](https://docs.godotengine.org/en/4.6/tutorials/3d/resolution_scaling.html) (en Compatibility solo hay escalado bilineal, sin FSR), [antialiasing](https://docs.godotengine.org/en/4.6/tutorials/3d/3d_antialiasing.html), [GPU](https://docs.godotengine.org/en/4.6/tutorials/performance/gpu_optimization.html).

### Prioridad 2 — Presupuesto vigilado en cada versión (I3 · E1 · R1)

- `medir_rendimiento.gd --presupuesto` sale con código 1 en estos casos:
  - el p95, las llamadas o el peor cuadro de una vista pasan su tope (`PRESUPUESTO` en el script);
  - un tirón supera 60 ms (`TIRON_MAX`).
- Correrlo antes de cada versión, junto a la batería de CLAUDE.md. Guardar el CSV en `capturas/<versión>/rendimiento.csv` para comparar.
- Los topes son de la Mac y tienen holgura, para atrapar regresiones grandes. Cuando haya datos de Windows, sumar una tabla de topes por plataforma.
- Agregar vistas del exterior nuevo (pasto, caserío) apenas se integren.

### Prioridad 3 — Precalentar sombreadores y quitar `set_pixel` de los momentos calientes (I3 · E2 · R1)

- **Calentador general.** Al cargar, detrás de la portada, recorrer los materiales únicos del árbol. Por cada combinación (transparente, doble cara, emisivo, sin sombreado, `ShaderMaterial`) dibujar un quad de 1 cm delante de la cámara de la portada durante 2 cuadros. Conservar una referencia al material. Generaliza `clima._calentar` y `tareas._calentar`, e incluye el pasto y el caserío nuevos.
- **Las máscaras de suciedad:**
  - pintar la forma con `Image.blend_rect`/`blit_rect_mask` sobre una imagen girada y cacheada por (forma, variante, giro redondeado), en vez de mezclar píxel por píxel;
  - o moverlas a un shader: la máscara como textura chica con las manchas en un `uniform` array de hasta N manchas;
  - mantener `ImageTexture.update` (sin reasignar), que ya se usa bien en `_subir`.
- **Texturas procedurales de una sola vez** (`_imagen_mancha`, `_textura_vaho`, `_textura_mancha`): generarlas en un `WorkerThreadPool.add_task` durante la carga. `Image` se puede usar fuera del hilo principal, y solo `ImageTexture.create_from_image` vuelve al principal. O guardarlas como PNG en `res://texturas/`.
- Ref.: [compilación de pipelines](https://docs.godotengine.org/en/4.6/tutorials/performance/pipeline_compilations.html), [Image](https://docs.godotengine.org/en/4.6/classes/class_image.html), [ImageTexture.update](https://docs.godotengine.org/en/4.6/classes/class_imagetexture.html), [hilos](https://docs.godotengine.org/en/4.6/tutorials/performance/using_multiple_threads.html), [APIs seguras en hilos](https://docs.godotengine.org/en/4.6/tutorials/performance/thread_safe_apis.html).

### Prioridad 4 — Menos llamadas de dibujo: culling por ambiente y más fusión (I3 · E2 · R2)

1. **`visibility_range_end`** en los ambientes cerrados que se ven por una puerta: depósito, baño, gomería. Sus mallas fundidas y sus objetos chicos dejan de dibujarse a más de N m de la cámara. En Compatibility conviene `fade_mode = DISABLED`, porque el fundido obliga a mezclar alfa. Es barato y no necesita bake.
2. **Culling por habitación con `OccluderInstance3D`.** La doc no lo restringe a Forward+: es rasterizado en CPU con Embree. Hace falta `rendering/occlusion_culling/use_occlusion_culling = true` y probar en Compatibility que realmente funciona. Usar `BoxOccluder3D` en las paredes del shop, el depósito y la gomería, que son estáticas y no necesitan bake. Ojo con el costo de CPU: medir con el script.
3. **`g.fundir` en `playa.gd`**, y extender `fundir` a cilindros (`_cyl`) y a cajas con textura que comparten material, agrupándolas por material.
4. **Productos y etiquetas**: ya van en MultiMesh ([interior.gd:89](../../juego/interior.gd)). Partir por góndola, para que se recorte por frustum (una MultiMesh se recorta entera), y llevar las etiquetas sueltas al atlas `material_atlas`.
- Ref.: [visibility ranges](https://docs.godotengine.org/en/4.6/tutorials/3d/visibility_ranges.html), [occlusion culling](https://docs.godotengine.org/en/4.6/tutorials/3d/occlusion_culling.html), [optimizar 3D](https://docs.godotengine.org/en/4.6/tutorials/performance/optimizing_3d_performance.html), [MultiMesh](https://docs.godotengine.org/en/4.6/tutorials/performance/using_multimesh.html).

### Prioridad 5 — Pool de audio con tope de voces (I2 · E1 · R2)

- `audio.gd`:
  - un pool de 12 `AudioStreamPlayer3D` y 4 `AudioStreamPlayer` creados en `preparar_canales`;
  - `_place`, `golpe` y `voz` toman el libre más viejo y lo reposicionan;
  - si no hay libre, se roba el de menor volumen;
  - `voz()` usa un solo reproductor con `max_polyphony = 2` en vez de uno por letra.
- Tope de golpes simultáneos: 6.
- Revisar `max_distance` en los bucles. Un 3D fuera de rango no se mezcla, pero sigue procesando.
- Ref.: [AudioStreamPlayer3D](https://docs.godotengine.org/en/4.6/classes/class_audiostreamplayer3d.html) (`max_polyphony`, `max_distance`), [buses](https://docs.godotengine.org/en/4.6/tutorials/audio/audio_buses.html). Los buses sin señal se apagan solos.

### Después (ordenado por impacto/esfuerzo)

| # | Mejora | I/E/R | Detalle |
|---|---|---|---|
| 6 | Lista de **despiertos** en `objetos` | 2/1/1 | Conectar `sleeping_state_changed` y recorrer solo los cuerpos despiertos. Guardar `v`, `quieto` y `ultimo` en `Dictionary` o arrays tipados por índice, en vez de `meta`. Ref.: [CPU](https://docs.godotengine.org/en/4.6/tutorials/performance/cpu_optimization.html), [tipado estático](https://docs.godotengine.org/en/4.6/tutorials/scripting/gdscript/static_typing.html). |
| 7 | Jolt (ya en curso en otra rama) | 2/1/2 | Desde la 4.6, Jolt es el motor por defecto en proyectos nuevos. Revisar `jolt_physics_3d/simulation/sleep_*` contra el sueño propio de `objetos`, que hoy compensa a Godot Physics. Ref.: [Jolt](https://docs.godotengine.org/en/4.6/tutorials/physics/using_jolt_physics.html). |
| 8 | **Interpolación de física** | 2/2/2 | `physics/common/physics_interpolation = true` y `reset_physics_interpolation()` en `escenas_dev.mover`, en `nico.inicio` y en cada teletransporte. Sacaría el temblor a 120 Hz sin subir los ticks. Choca con `objetos._vista`, que ya resuelve la mano: probar primero en una rama. Ref.: [guía rápida](https://docs.godotengine.org/en/4.6/tutorials/physics/interpolation/physics_interpolation_quick_start_guide.html). |
| 9 | Lluvia en `GPUParticles3D` o en una MultiMesh por zona con desplazamiento en el vértice | 2/2/2 | Compatibility soporta GPUParticles, salvo estelas y colisión SDF. Apagar (`emitting = false`, `visible = false`) las capas con alfa 0 en la calma. Ref.: [partículas](https://docs.godotengine.org/en/4.6/tutorials/3d/particles/index.html). |
| 10 | Apagar lo que no se ve | 1/1/1 | `titulo.set_process(false)` fuera de la portada. `vista.render_target_update_mode = UPDATE_DISABLED` mientras hay una pantalla opaca (pausa, cierre, diario). |
| 11 | Mover la lógica por cuadro a timers o eventos | 1/2/1 | Papeles del playón (`tareas._physics_process`) a `_process` con LOD por distancia. `pista()` y `hud.foco` solo si cambió el `blanco`. |
| 12 | Luces | 2/1/2 | Tope de 2 sombras activas. Apagar luces de ambientes vacíos con `visibility_range` en la luz (`distance_fade_enabled`). Bajar `max_lights_per_object` a 4–6 si las mallas fundidas por celda lo permiten, porque reduce las variantes de sombreador. |
| 13 | Exterior nuevo (pasto y caserío) | 3/2/2 | El pasto en varias MultiMesh por celda de 16 m, con `visibility_range_end` de 25–40 m y sin sombras. El caserío fundido por casa, con `visibility_range` y LOD a mano (`ArrayMesh` con `lods`). Las mallas procedurales **no** reciben LOD automático. Ref.: [LOD](https://docs.godotengine.org/en/4.6/tutorials/3d/mesh_lod.html). |
| 14 | Carga en hilos | 1/3/2 | Armar `playa`, `edificio` e `interior` fuera del árbol con `WorkerThreadPool` y `add_child.call_deferred`. Solo vale la pena si la carga pasa de 3 s en Windows. |
| 15 | Profiler | — | Para lo fino: el profiler del editor y monitores propios (`Performance.add_custom_monitor`) por sistema. La 4.6 trae trazas por script en Tracy/Perfetto/Instruments, pero requiere un motor compilado con `profiler=tracy`. Ref.: [profiler](https://docs.godotengine.org/en/4.6/tutorials/scripting/debug/the_profiler.html), [monitores propios](https://docs.godotengine.org/en/4.6/tutorials/scripting/debug/custom_performance_monitors.html), [Tracy](https://docs.godotengine.org/en/4.6/engine_details/development/profiling/tracy.html). |

## 7. Referencias

- Generales:
  - Optimización [general](https://docs.godotengine.org/en/4.6/tutorials/performance/general_optimization.html), [CPU](https://docs.godotengine.org/en/4.6/tutorials/performance/cpu_optimization.html) y [GPU](https://docs.godotengine.org/en/4.6/tutorials/performance/gpu_optimization.html).
  - [Optimizar 3D](https://docs.godotengine.org/en/4.6/tutorials/performance/optimizing_3d_performance.html): el instanciado automático es solo de Forward+, y conviene usar pocos transparentes.
  - [Usar servidores](https://docs.godotengine.org/en/4.6/tutorials/performance/using_servers.html).
- Compatibility:
  - [Renderers](https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html): 8 omni y 8 spot por malla; las luces con sombra van en varias pasadas; no hay FSR, TAA ni FXAA.
  - [ProjectSettings](https://docs.godotengine.org/en/4.6/classes/class_projectsettings.html): `max_lights_per_object`, `max_renderable_lights`.
  - Novedades: [4.3](https://godotengine.org/releases/4.3/) (MSAA, escalado, glow) y [4.6](https://godotengine.org/releases/4.6/) (Jolt por defecto).
- Medición:
  - [Performance](https://docs.godotengine.org/en/4.6/classes/class_performance.html).
  - [RenderingServer](https://docs.godotengine.org/en/4.6/classes/class_renderingserver.html): `viewport_set_measure_render_time` hay que activarlo antes de leer. Con el cuadro limitado, la GPU baja el reloj y los tiempos se inflan, así que conviene medir sin vsync.
- iGPU: la guía de Intel [Xe-LP API Developer and Optimization Guide](https://www.intel.com/content/www/us/en/developer/articles/guide/lp-api-developer-optimization-guide.html) y el [índice de guías de Intel](https://www.intel.com/content/www/us/en/developer/articles/guide/intel-graphics-developers-guides.htm).
- Presupuesto: 60 FPS son 16,67 ms y 120 FPS son 8,33 ms (1000 / FPS).
