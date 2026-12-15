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
| `hud.gd` | Avisos en cola con prioridad (`aviso`, `libre`), ayuda que calla lo aprendido (`ayuda`, `conoce`, `usado`), atajo, pausa, papeles y rótulos de sonido (`rotular`). |
| `ajustes.gd`, `nico.gd` | Ajustes en cuatro fichas guardados en `ajustes.cfg` (con el conteo de ayudas en `[uso]`). `nico.traducir()` convierte las teclas reasignadas en las de fábrica antes de que las lea `turno.gd`. |
| `audio.gd` | Buses, sonidos con posición, capas de tensión y voces. |
| `edificio.gd`, `interior.gd`, `playa.gd` | Shop, depósito, baño, playón y ruta. |
| `pruebas/`, `medicion/` | Pruebas que se lanzan con `--script` (más `ensayo.gd` y `prueba_historia.gd`, que carga `turno.gd`) y scripts de medición y capturas de revisión. |
| `dev.gd`, `escenas_dev.gd` | Panel de desarrollo (F1) con saltos a los 21 tramos y pestañas Mundo, Registro, Mate y Tareas. |
| `circuito.gd` | Señal diferida del monitor y recorrido de la figura por el vidrio. |
| `registro.gd` | Contadores locales para ritmo.csv. Resumen con `python3 herramientas/ritmo.py`. |
| `inquietud.gd` | Microeventos de la hora muerta (la F-100 que pasa dos veces, la radio, la luz del baño, el reflejo…), una vez por partida y fuera de la vista. |
| `utileria.gd` | Lo que parece usable y no es de ningún sistema: teclas de luz, cajones, inodoro, café, puertas del paraje. |
| `luces.gd` | Glow, curva de tono, neón de la vidriera, charcos con reflejo plano y brillo de vidrios; sigue la calidad de Ajustes. |
| `copy.gd`, `copy/textos.md` | Todo el texto que ve el jugador (ver **Copy**). |

Capas de colisión: 1 escenario, 2 áreas de uso, 4 objetos sueltos, 16 Nico, 32 vidrios rotos.

## Pruebas (desde la raíz, en macOS)

```
perl -e 'alarm shift; exec @ARGV' 400 "./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_tareas.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_copy.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_objetos.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_personas.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_dev.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_ajustes.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_hud.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_caras.gd
"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_sonido.gd
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --prueba
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --alternativa
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --intermedia
for caso in circuito registro gomeria clima mate perro radio salto dialogos afueras mostrador inquietud interacciones luces; do
    perl -e 'alarm shift; exec @ARGV' 450 "./Jugar Turno Noche.command" --headless --script "res://pruebas/prueba_${caso}.gd"
done
```

`prueba_sonido.gd` cubre la oclusión (la chapa cerrada tapa, la abierta no), el cruce de reverb del shop al depósito, la pisada por superficie, el tráfico que se vacía de madrugada, la respiración de Nico y que la música no se adelante a las 03:12 ni a la alarma. La mezcla con audio real (RMS del Master por zona en «duda» y «espera») se mide con ventana y sin `--audio-driver Dummy`: `"./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --script res://medicion/medir_mezcla.gd`; los niveles están en `docs/auditorias/SONIDO-1.0.1.md`.

Rutas de `--historia`: la principal termina en *Amanecer* llamando a la comisaría; `--alternativa` retoma desde el archivo, calla con el hombre, le pregunta por la F-100 y termina en *Seguí trabajando*; `--intermedia` abre sin llamar y Mariana llama ella.

Todas tienen que terminar con 0 fallos o 0 errores. En esta Mac no existe `timeout`: hay que usar el envoltorio de `perl` que está arriba. Corridas con ventana (sin `--headless`) guardan capturas en `/tmp`.

En la 0.6, `prueba_salto.gd` cubre el reloj atrasado, la espera con las manos ocupadas el salto de las 03:12 y 48 combinaciones de carteles de final. Las rutas de historia pasan por la ventanilla del camionero y comprueban el CSV en un archivo temporal. El de partidas reales está en `~/Library/Application Support/Godot/app_userdata/Turno Noche/ritmo.csv` en macOS. Revisar también los mensajes de Godot en el registro, incluso si el script devuelve cero.

**Rendimiento (presupuesto vigilado, en cada versión).** Con ventana, sin vsync y sin tapar la ventana:

```
perl -e 'alarm shift; exec @ARGV' 400 "./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd -- --presupuesto --csv /tmp/rendimiento.csv
```

Sale con código 1 si una vista pasa sus topes (`PRESUPUESTO`: p95, llamadas de dibujo y peor cuadro), si un tirón pasa `TIRON_MAX` o si el peor cuadro del segundo que sigue a una de las 21 etapas pasa `ETAPA_MAX`. Barre las etapas desde una carga limpia (lo que compila un sombreador en pleno juego aparece ahí) y después mide las vistas sobre un turno recargado. `--calidad Baja` (o `--msaa 0 --escala .75`) simula un equipo modesto. Usa un `ajustes.cfg` propio. Las tablas y el detalle están en `docs/auditorias/RENDIMIENTO-0.9.md`; guardá el CSV de cada versión para comparar.

Un material que aparece recién en pleno juego (no está en el árbol al cargar, ni siquiera oculto) se anota al crearlo con `g.precalentar(material)` (y la malla si es una MultiMesh): `turno.precalentar()` lo dibuja durante la carga junto con todo lo demás.

Para revisar la cámara de Sergio y Mariana y los dos atajos de captura con imagen, corré `"./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://pruebas/prueba_dialogos.gd`. El registro indica las rutas de las capturas temporales. La versión que usan el HUD y el panel sale de `config/version` en `project.godot`. Mantenela sincronizada con el preset de macOS.

## Copy

Diálogos, avisos, pensamientos de Nico, prompts de [E], lista de Sergio, relato, pantallas, carteles 3D, papeles, ajustes y pausa salen de `juego/copy/textos.md`. Está ordenado como se juega (portada, relevo, turno, lista, tareas, Mariana, Rubén, hora muerta, cierre, 03:12, finales) y después carteles e interfaz.

- Formato: la clave va entre comillas invertidas, sola en una línea (`` `relevo.rel_caja` ``). El texto sigue abajo hasta la próxima clave o el próximo título `#`. Las líneas que empiezan con `>` son notas (quién habla) y no se muestran. Los saltos de línea se respetan.
- En el código: `Copy.t("clave")` o, con variables, `Copy.t("lista.titulo",{"hora":hora})`, y en el texto `{hora}`. Cada script que lo usa lleva `const Copy = preload("res://copy.gd")` debajo del `extends`. Un `const` que arma textos pasa a `var`, porque `Copy.t` no es una expresión constante.
- Teclas: ningún texto escribe una letra de control. Se usan las variables globales `{tecla_usar}`, `{tecla_tomar}`, `{tecla_dejar}`, `{tecla_inspeccionar}`, `{tecla_girar}`, `{tecla_enderezar}`, `{tecla_correr}`, `{tecla_celular}`, `{tecla_ronda}` y `{tecla_caminar}`: las completa `Copy.t` solo con lo que eligió quien juega (las publica `nico.publicar()`), así que la llamada no las pasa. El formato de una ayuda es `[tecla]  Verbo`; en el código, `hud.tecla("usar") + texto`.
- Claves: `sección.qué`. En los diálogos la clave es el paso de `hablar` (`mariana.favor`) y las respuestas son `.r1`, `.r2`…. Los nombres de quien habla están en `quien.*`.
- Un texto nuevo se agrega en su sección de `textos.md` y se usa con `Copy.t`. Si el código compara con un texto visible (`junto==Copy.t("tareas.prompt.reponer")`), las dos puntas usan la misma clave.
- Validar: `python3 herramientas/copy.py` informa claves usadas sin definir, claves sin uso, variables que no cierran y literales visibles que quedaron en el código (`--sueltos` lista todos los sospechosos), y regenera `juego/copy/INDICE.md` con cada clave → `juego/copy/textos.md:línea` y los `juego/archivo.gd:línea` donde se usa. `prueba_copy.gd` hace lo mismo dentro de Godot y arranca el juego para ver que no falte ninguna clave.
- Quedan en el código a propósito: los nombres de productos de `marcas.gd` (los genera `herramientas/etiquetas.py`), los ids que también se ven (`alfajores`, `galletitas` y `gaseosas` en las cajas, `Chico`, `Normal`, `Grande` y `Muy grande` como valor guardado de la letra), las teclas `OK` y `Borrar` del celular como señal, y el formato fijo de pantalla (`"[%s]  "` con la tecla asignada, que arma `hud.tecla()`, casillas `[ x ]`, separadores `  ·  `, `--:--`, `LMMJVSD` del almanaque). El panel F1 y las pruebas no pasan por el guion.
- El export lleva el archivo por `include_filter` en `juego/export_presets.cfg`.

## Exportar

Las plantillas de Godot 4.6.3 van en `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`. Los presets están en `juego/export_presets.cfg`.

```
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "Windows" "../exportar/Turno Noche.exe"
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "macOS" "../exportar/Turno Noche.app"
```

`exportar/` y los `.zip` no van al repo (`.gitignore`), porque el `.exe` pesa más de 100 MB.

## Formato

`.gdformatrc` (gdtoolkit 4.5, tabs, 120 columnas) y `.editorconfig` en la raíz. Para reformatear y verificar:

```
python3 -m venv .venv_gd && .venv_gd/bin/pip install "gdtoolkit==4.5.0"
.venv_gd/bin/gdformat juego/
.venv_gd/bin/gdformat --check juego/
python3 herramientas/copy.py
```

`copy.py` regenera `juego/copy/INDICE.md`, que guarda números de línea. Una lambda de una línea con `if`/`for` adentro (`func(): if x: y`) no la parsea gdtoolkit: escribirla en varias líneas. Una lambda con `;` dentro de una llamada, sacarla a una `var` antes.

## Diseño

- `docs/diseno/PLAN.md`: el plan general del episodio, con los finales pendientes.
- `docs/diseno/RECURSOS.md`: guion de mezcla de sonido y recursos.
- `docs/historico/PLAN-0.3.md`: el plan de objetos, mate, charlas y movimiento.
- `docs/diseno/REVISION-TEORIA.md`: teoría de diseño aplicada al juego y pendientes por prioridad.
- `docs/auditorias/`: auditorías 0.4, 0.5 y 0.8, el plan de rendimiento (0.7) y su aplicación con mediciones (0.9); sus capturas están en `capturas/auditoria-0.4/`, `auditoria-0.5/` y `auditoria-0.8/`.
- `docs/guia/index.html`: guía visual del código.
- `LEEME.md`: novedades por versión, controles y panel de desarrollo.

Principios del juego: horror de lo cotidiano y sin nada sobrenatural, pistas que se pueden perder y nada de marcadores de objetivo en el clímax. La lista de Sergio es un papel dentro del mundo, no un HUD.
