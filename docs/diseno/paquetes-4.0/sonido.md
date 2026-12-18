# Sonidos de la 4.0: lista cerrada, con dueño único

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `main`. Tu rama se integra ANTES de que empiece `corte2`. Leé CLAUDE.md (línea de Sonidos), docs/diseno/CINCO-DIAS-TECNICO.md §5.2 (lista y regla del marcador) y, para saber cómo tiene que sonar cada cosa, CINCO-DIAS.md §8 (alarma, generador), §9 (sobre, cubiertas, casilla) y §10–§11 (persecución y finales).

Sos el único dueño del sonido en esta tanda: `herramientas/sonidos.mjs` (o un generador nuevo con el patrón del más reciente, p. ej. herramientas/sonidos30.py: seguí lo que el repo usa hoy para los últimos sonidos), los WAV, y las tablas `GAIN` y `RADIOS` de `juego/audio.gd`. De `audio.gd` no toques nada más (el resto lo migra el corte).

Sintetizá y registrá estos 35 ids, cada uno con nivel y radio: generador_tiron, generador_marcha (lazo), generador_ahogo, llave_cuchilla, linterna_clic, linterna_falla, linterna_rueda, tele_prende, tele_estatica, tele_cortina (cortina de noticiero de canal del interior), casilla_beep, linea_muerta, portero (portero eléctrico, voz ininteligible del otro lado), chicharra (la puerta de un PH), respiracion_telefono, alarma_cami (melodía polifónica de celular con tapa de 2006, 4 s, reconocible y distinta del Nokio), tono_julian (otro polifónico, para un teléfono que suena en lo oscuro), chapoteo, pala_tierra, escarbar (un perro en tierra blanda), sobre_papel, golpe_ventanilla (un nudillo en vidrio, uno solo), tranquera_pasador, alambre, candado, cadena, cerradura_dura, vidrio_bajo (un vidrio chico que se rompe), puerta_cede, forcejeo (ropa, respiración, sin golpes), golpe_seco (se oye, no se ve: sin sangre ni exageración), cubiertas_siseo (aire saliendo, largo), flash_camara, sollozo (un aire que se escapa, de hombre, involuntario), viento_norte (lazo).

Además dejá una función pública para registrar un id que todavía no existe con un PIP MARCADOR reconocible (un pip corto y agudo, nunca silencio), y sumá a `prueba_sonido` un chequeo, apagado por una constante, que falle si algún id registrado es el marcador (lo prende el paquete `cierre`). El tono del juego es crudo y sobrio: nada de golpes de música ni de sustos de volumen. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- herramientas/sonidos.mjs
- juego/audio.gd (sólo GAIN, RADIOS y la función del marcador)
- juego/sonidos/ (los WAV nuevos, en la carpeta que use el repo)
- juego/pruebas/prueba_sonido.gd

## Aceptación

Los 35 ids existen como WAV, están en `GAIN` y `RADIOS` y suenan desde el juego. Ninguno es silencio ni el marcador. `python3 herramientas/verificar_demo.py --solo prueba_sonido prueba_paisaje_sonoro` verde, sin errores de Godot en los registros. Una tabla en la descripción de la entrega con id, duración, nivel y radio. `git diff --stat` muestra que de `audio.gd` sólo cambiaron las dos tablas y la función del marcador.
