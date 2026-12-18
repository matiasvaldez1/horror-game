# Jueves 16 · siluetas (corte de luz, noticia y el teléfono de ella)

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0` con la tanda 1 integrada. Leé CLAUDE.md (Copy), docs/diseno/CINCO-DIAS.md §3 (voz de Nico, reglas de redacción), §4, §8 ENTERO (tu guion, textos incluidos) y §12 (qué sabe el jugador desde esta noche). Del técnico: §1.2, §1.4, §3.2 (`noticia`, `celular_cami`), §3.3 (`presentar`, borradores, llamadas al Nokio), §3.5, §3.10, §3.13, §3.14 y §5.5.

Sos dueño de `juego/dia_jueves.gd`, la sección «Jueves» de `textos.md` (y `cierre.jueves*`, `hilo.borrador*`), tus filas de `bandeja_datos.gd`, tu bloque de `dias_dev.ESCENAS`, `prueba_jueves.gd` y `recorrido_jueves.gd`. No reescribís sistemas.

· `jue_turno` 18:00: 18:05 SMS de la madre («Vino la policia a preguntar por Camila…») y, para todos, «Les dije que estas en Cordoba. El pueblo no se lo dije, como me pediste. Hice bien?»; respuestas (no puntúan, `datos.jue_madre`). 18:45 doña Irma, con Sergio oyendo (REAL: «preguntando por el chico nuevo… si andabas solo o con una chica»); Sergio «¿Quién te anda buscando?»: «Uno de Buenos Aires.» / «Ni idea.» (`datos.jue_sergio`). Sergio se va 20:40 por la niebla.
· `jue_corte` 20:50: 21:00 `corriente.cortar("estacion")` (el pueblo sigue con luz); la linterna grande no prende; al sacar el Nokio está en Borradores (`celular.presentar` con el modo `borradores`; «Se desbloqueó en el bolsillo.»; el cursor escribe «Yo no quise» y lo borra, UNA vez; «Eso lo escribí yo. No lo terminé.») — CULPA sólo el cursor. A los 20 s Sergio llama AL NOKIO (no al fijo): fusible de la cooperativa, arrancá el generador. Misión de tres pasos: `pilas` (góndola, `linterna.cargar()`), `casilla` (el candado abierto, colgando), `arrancar` (canilla, cebador, tres tirones; vuelve la luz). Empujones: a los 100 s un pensamiento, a los 240 s Sergio vuelve a llamar al Nokio, a los 420 s fundido corto y el motor ya anda.
· `jue_noticia` 21:50: la tele se prende sola en la tanda; `tele.boletin(…)` espera a que Nico la tenga a la vista (o 240 s); placa, la foto del paredón (es la clienta, y es el paredón de ayer: nadie lo dice), dos prompts 40 s. Decisión 4, `noticia`: `escucho` (locutor con «Fue a buscar unas cosas que le habían quedado y no volvió», Norma con el portarretrato y «Mi hijo la salió a buscar», «Esa foto se la saqué yo.») / `cambio` / `mudo`. 22:20 SMS de la madre sobre la foto.
· `jue_mochila` 22:50: `cosas_nico.alarma(true)` (REAL, rótulo «(una alarma de celular, en el depósito)»; cuatro veces, una por minuto). Si abre el armario y la mochila: el teléfono rojo sobre un pañuelo, la pantalla «Alarma 22:50 · El ultimo 17 · ¿Encender el telefono?», «Agarrarlo» → «Acá no puede quedar. Diez minutos.» → baja al paredón por el sendero en la niebla (pisadas de zapatilla: `acecho.dejar("pisadas_sendero")`; «Acá se sentó.» sólo si escuchó la noticia). En el borde, decisión 5, `celular_cami`: «Tirarlo» = `tiro` (`tajamar.tirar_celular()`, queda al pie del paredón) / «Guardármelo» = `guardo` / darse vuelta sin elegir o 240 s = `guardo`. Si no abrió el armario = `sin_mirar`. 23:30 `cerrar`: la lista suma «apagar el generador»; al apagarlo no vuelve la red: el pilar con la llave baja (`generador.pilar`), «La llave del pilar es de cuchilla. No salta sola.», subirla. `cerrar_dia()` con `cierre.jueves*` (sin «alguien», sin «un tipo», sin negar lo que se vio).

Textos del guion tal cual, cada clave con su uso. Anotá los sustos. Entregá el recorrido con ventana. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/dia_jueves.gd
- juego/copy/textos.md (sección «Jueves», `cierre.jueves*`, `hilo.borrador*`)
- juego/bandeja_datos.gd (filas del jueves)
- juego/medicion/dias_dev.gd (bloque del jueves)
- juego/pruebas/prueba_jueves.gd
- juego/medicion/recorrido_jueves.gd

## Aceptación

`prueba_jueves`: corte, borrador (el cursor se mueve una sola vez), pilas, casilla y generador con sus tres empujones y el último recurso; los tres resultados de `noticia`, y el contador no arranca con Nico en el depósito; las tres salidas de `celular_cami` (`tiro`, `guardo` por elegir, `guardo` por darse vuelta) y `sin_mirar` por omisión; el teléfono tirado queda en el tajamar después de guardar y retomar; el cierre exige subir la llave del pilar. Ningún empujón de la misión llega por el fijo. `prueba_despistado` y `prueba_dias_dev_jueves` verdes en los cuatro tramos. Recorrido con ventana de 16 a 18 min sin errores de Godot, mirado en Alta y en Baja (corte y niebla). `copy.py` y `gdformat --check` limpios.
