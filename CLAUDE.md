# Turno Noche — contexto para agentes

Juego corto de terror narrativo en primera persona, al estilo Fears to Fathom. Pasa en una estación de servicio de la Ruta 3, km 412, la noche del 14 de noviembre de 2006. Nico hace su primer turno solo. Hecho en **Godot 4.6.3** (renderer Compatibility). El flujo de trabajo parte de indicaciones en lenguaje natural. El agente implementa y verifica los cambios.

## Cómo trabajar

- Hablar con el usuario en **español rioplatense**. Identificadores, comentarios y textos del juego también en español.
- **Todo se construye por código**, sin escenas armadas en el editor. Los helpers están en `juego/taller.gd`: `g.box`, `g.cyl`, `g.label`, `g.light`, `g.action` (un Area3D en la capa 2 y el grupo `interactivos`, con meta `id` y `prompt`).
- Estilo GDScript del repo: indentar con tabs, tipos explícitos cuando la inferencia falla (`var x:MeshInstance3D = g.box(...)`) y nombres cortos en castellano.
- Respetar el estilo existente antes de escribir algo nuevo.
- Sonidos: se sintetizan en `herramientas/sonidos.mjs` con `node herramientas/sonidos.mjs` y se registran en `GAIN` y `RADIOS` de `juego/audio.gd`.
- Caras: `herramientas/pintar_caras.py` pinta los retratos y `herramientas/caras.py` los alinea a `juego/caras/<id>.png`.
- Mensajes de commit: en minúscula, en una sola línea.

## Mapa del código (`juego/`)

| Archivo | Qué hace |
|---|---|
| `turno.gd` | Raíz: arma el mundo, las entradas, el rayo de la vista (`blanco`) y la ayuda de pantalla (`pista`). |
| `episodio.gd` | Director de la historia: relevo con Sergio, etapas (`cambio`), hora de ficción (`correr_hora`), objetivos, `CLIMA` (tensión por etapa), diálogos (`hablar` y `responder`), finales (`terminar`) y guardado. |
| `tareas.gd` | Lista del turno de Sergio: basura, trapear, reponer, playón, baño y tanques. Incluye sobresaltos al azar y pistas de las 03:12. |
| `objetos.gd` | Unos 50 objetos que se agarran, se inspeccionan y se revolean (RigidBody3D, capa 4). Las herramientas usan la meta `pose`. |
| `mate.gd` | El ritual completo del mate: pava, anafe, termo, yerba y bombilla. |
| `personas.gd` | Sergio, Mariana, el hombre, el camionero y Rubén: rigs, caminata, mirada, gestos y caras de foto. |
| `conversacion.gd` | Cámara de las charlas, con barras de cine y encuadre. |
| `titulo.gd` | Seis planos de portada, cámara independiente y transición al jugador. Requiere prueba con ventana. |
| `pantallas.gd` | Portada, diálogos con texto letra por letra, celular, diario y pantalla de cierre de cada final. |
| `hud.gd` | Avisos, ayuda, pausa y lectura de papeles. |
| `audio.gd` | Buses, sonidos con posición, capas de tensión y voces. |
| `edificio.gd`, `interior.gd`, `playa.gd` | Shop, depósito, baño, playón y ruta. |
| `dev.gd`, `escenas_dev.gd` | Panel de desarrollo (F1) con saltos a los 21 tramos y pestañas Mundo, Registro, Mate y Tareas. |
| `copy.gd`, `copy/textos.md` | Todo el texto que ve el jugador (ver **Copy**). |

Capas de colisión: 1 escenario, 2 áreas de uso, 4 objetos sueltos, 16 Nico, 32 vidrios rotos.

## Pruebas (desde la raíz, en macOS)

```
perl -e 'alarm shift; exec @ARGV' 400 "./Jugar Turno Noche.command" --headless --script res://prueba_tareas.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_copy.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_objetos.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_personas.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_dev.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_ajustes.gd
"./Jugar Turno Noche.command" --headless --script res://prueba_caras.gd
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --prueba
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --alternativa
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --intermedia
for caso in gomeria clima mate perro radio salto dialogos; do
    perl -e 'alarm shift; exec @ARGV' 450 "./Jugar Turno Noche.command" --headless --script "res://prueba_${caso}.gd"
done
```

Rutas de `--historia`: la principal termina en *Amanecer* llamando a la comisaría; `--alternativa` retoma desde el archivo, calla con el hombre, le pregunta por la F-100 y termina en *Seguí trabajando*; `--intermedia` abre sin llamar y Mariana llama ella.

Todas tienen que terminar con 0 fallos o 0 errores. En esta Mac no existe `timeout`: hay que usar el envoltorio de `perl` que está arriba. Corridas con ventana (sin `--headless`) guardan capturas en `/tmp`.

En la 0.6, `prueba_salto.gd` cubre el reloj atrasado, la espera con las manos ocupadas el salto de las 03:12 y 48 combinaciones de carteles de final. Las rutas de historia pasan por la ventanilla del camionero y comprueban el CSV en un archivo temporal. El de partidas reales está en `~/Library/Application Support/Godot/app_userdata/Turno Noche/ritmo.csv` en macOS. Revisar también los mensajes de Godot en el registro, incluso si el script devuelve cero.

Para revisar la cámara de Sergio y Mariana y los dos atajos de captura con imagen, corré `"./Jugar Turno Noche.command" --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://prueba_dialogos.gd`. El registro indica las rutas de las capturas temporales. La versión que usan el HUD y el panel sale de `config/version` en `project.godot`. Mantenela sincronizada con el preset de macOS.

## Copy

Diálogos, avisos, pensamientos de Nico, prompts de [E], lista de Sergio, relato, pantallas, carteles 3D, papeles, ajustes y pausa salen de `juego/copy/textos.md`. Está ordenado como se juega (portada, relevo, turno, lista, tareas, Mariana, Rubén, hora muerta, cierre, 03:12, finales) y después carteles e interfaz.

- Formato: la clave va entre comillas invertidas, sola en una línea (`` `relevo.rel_caja` ``). El texto sigue abajo hasta la próxima clave o el próximo título `#`. Las líneas que empiezan con `>` son notas (quién habla) y no se muestran. Los saltos de línea se respetan.
- En el código: `Copy.t("clave")` o, con variables, `Copy.t("lista.titulo",{"hora":hora})`, y en el texto `{hora}`. Cada script que lo usa lleva `const Copy = preload("res://copy.gd")` debajo del `extends`. Un `const` que arma textos pasa a `var`, porque `Copy.t` no es una expresión constante.
- Claves: `sección.qué`. En los diálogos la clave es el paso de `hablar` (`mariana.favor`) y las respuestas son `.r1`, `.r2`…. Los nombres de quien habla están en `quien.*`.
- Un texto nuevo se agrega en su sección de `textos.md` y se usa con `Copy.t`. Si el código compara con un texto visible (`junto==Copy.t("tareas.prompt.reponer")`), las dos puntas usan la misma clave.
- Validar: `python3 herramientas/copy.py` informa claves usadas sin definir, claves sin uso, variables que no cierran y literales visibles que quedaron en el código (`--sueltos` lista todos los sospechosos), y regenera `juego/copy/INDICE.md` con cada clave → `juego/copy/textos.md:línea` y los `juego/archivo.gd:línea` donde se usa. `prueba_copy.gd` hace lo mismo dentro de Godot y arranca el juego para ver que no falte ninguna clave.
- Quedan en el código a propósito: los nombres de productos de `marcas.gd` (los genera `herramientas/etiquetas.py`), los ids que también se ven (`alfajores`, `galletitas` y `gaseosas` en las cajas, `Chico`, `Normal` y `Grande` como valor guardado de la letra), las teclas `OK` y `Borrar` del celular como señal, y el formato fijo de pantalla (`[E]  `, `[R]  `, casillas `[ x ]`, separadores `  ·  `, `--:--`, `LMMJVSD` del almanaque). El panel F1 y las pruebas no pasan por el guion.
- El export lleva el archivo por `include_filter` en `juego/export_presets.cfg`.

## Exportar

Las plantillas de Godot 4.6.3 van en `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`. Los presets están en `juego/export_presets.cfg`.

```
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "Windows" "../exportar/Turno Noche.exe"
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "macOS" "../exportar/Turno Noche.app"
```

`exportar/` y los `.zip` no van al repo (`.gitignore`), porque el `.exe` pesa más de 100 MB.

## Diseño

- `produccion/PLAN.md`: el plan general del episodio, con los finales pendientes.
- `produccion/RECURSOS.md`: guion de mezcla de sonido y recursos.
- `produccion/PLAN-0.3.md`: el plan de objetos, mate, charlas y movimiento.
- `produccion/REVISION-TEORIA.md`: teoría de diseño aplicada al juego y pendientes por prioridad.
- `capturas/auditoria/` contiene vistas de la portada y del recorrido de la 0.4.
- `LEEME.md`: novedades por versión, controles y panel de desarrollo.

Principios del juego: horror de lo cotidiano y sin nada sobrenatural, pistas que se pueden perder y nada de marcadores de objetivo en el clímax. La lista de Sergio es un papel dentro del mundo, no un HUD.
