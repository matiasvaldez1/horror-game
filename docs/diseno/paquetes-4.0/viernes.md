# Viernes 17 · escalada (las fotos, el surtidor y los mensajes de Cami)

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0` con la tanda 1 integrada. Leé CLAUDE.md (Copy), docs/diseno/CINCO-DIAS.md §3, §4, §9 ENTERO (tu guion, con el hilo completo y la casilla) y §12. Del técnico: §1.2, §1.4, §3.2 (`mensajes_cami`), §3.3 (`presentar`, hoja de lectura, respuestas tachadas), §3.7, §3.8 y §5.5. El tono es crudo por decisión del dueño: el hilo se lee SIN FILTRO, no suavices ni un mensaje.

Sos dueño de `juego/dia_viernes.gd`, la sección «Viernes» de `textos.md` (y `cierre.viernes*`, `hilo.cami`, `hilo.casilla*`, `hilo.fin`), tus filas de `bandeja_datos.gd`, tu bloque de `dias_dev.ESCENAS`, `prueba_viernes.gd` y `recorrido_viernes.gd`. No reescribís sistemas.

· `vie_turno` 18:00: al entrar, la tele con la placa «CASO CAMILA · ALLANARON EL DEPARTAMENTO DE LA EX PAREJA» dos segundos; Sergio la apaga sin darse vuelta, no lo mira en todo el día (`gente.mirar("sergio", null)`), no dice «pibe»: «¿Vos qué día llegaste al pueblo?», la línea del padre. 18:20 TRES SMS seguidos (sangre / «Decime que no fuiste vos.» / «Seguis siendo mi hijo? Mamá») con respuestas «No fui yo, ma.», «Soy tu hijo.» y «Fui yo.» SIEMPRE TACHADA (`datos.vie_madre`: `mintio` / `hijo` / `callo`; no puntúa). 19:00 doña Irma: atajó al perro en la tranquerita, el porteño andaba mirando para adentro; lo ató (`perro.atado`); «una chica igualita»: opción «Es ella» tachada si `noticia` no es `escucho` (`datos.vie_irma`).
· `vie_sola` 20:15: «Hoy cerrás vos.»; el camionero; dos minutos normales, sin viento ni grillos (`campo_sonoro` tenso).
· `vie_fotos` 21:40: `sobre` (REAL: un golpe en la ventanilla, el sobre en la bandeja con `acecho.dejar("sobre_fotos")`; cinco copias con `desvio_foto.gd`, la 3 sólo si `tapar == "volvio"`; reversos; «El miércoles. Cuando pidió el baño.»; segundo golpe a los 100 s, se abre solo a los 240). `cubiertas` 22:05 (REAL: un siseo largo; en el monitor, Cámara 2, el actor `hombre` agachado junto al auto; al salir no hay nadie; `cosas_nico.tajear()`). `volante` 22:30 (REAL: en la columna del surtidor 2 con `interior.afiche`, se lee con `hud.leer`; arrancarlo o dejarlo, `datos.volante`). `surtidor` 22:45 (CULPA: al alejarse y volver a mirar, `culpa.aparecer("surtidor_empapada", …, "empapada")`; no se va al mirarla; el monitor muestra el playón vacío; a los 8 s de mirarla dice «Dejá la puerta abierta.»; a menos de 6 m, `corriente.parpadear` del tubo de esa isla —lo hacés vos, no `culpa.gd`— y no hay nadie; Chiquito, atado, no ladra).
· `vie_mensajes` 23:00: la lista de cierre con el renglón «Los mensajes.»; al tildar lo anterior Nico se sienta detrás de la caja y EL NOKIO SUBE SOLO (`celular.presentar` con la fila de Cami y `opciones` abierto). Decisión 6, `mensajes_cami`: «Abrir» → hoja de lectura con `hilo.cami`; vale `abrio` recién al pasar el SMS del 6/11, salir antes deja `cerrados`; al final, «Llamar *555» una sola vez (`hilo.casilla`, letra por letra; `datos.vie_casilla`; no puntúa; después «Lo escribí yo.»). «Borrar todos» → confirmar → `borro`. «Atrás» o 120 s → `cerrados`. 23:40 `cerrar`: el auto no sirve; mochila al hombro y sale caminando del playón: `cerrar_dia()` con `cierre.viernes*`.

Textos del guion tal cual (los de él sin tildes, los de ella con todo y marca 1/2 en los largos), cada clave con su uso. Anotá los sustos. Entregá el recorrido con ventana. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/dia_viernes.gd
- juego/copy/textos.md (sección «Viernes», `cierre.viernes*`, `hilo.cami`, `hilo.casilla*`, `hilo.fin`)
- juego/bandeja_datos.gd (filas del viernes)
- juego/medicion/dias_dev.gd (bloque del viernes)
- juego/pruebas/prueba_viernes.gd
- juego/medicion/recorrido_viernes.gd

## Aceptación

`prueba_viernes`: «Fui yo.» aparece tachada y no se puede elegir; «Es ella» tachada según `noticia`; sobre, cubiertas y volante dejan su rastro (`acecho.rastro`), la foto 3 sólo si tapó, y Julián se ve en la Cámara 2 pero Camila en ninguna; Camila empapada no aparece con un testigo y el parpadeo del tubo queda anotado como hecho del mundo; el Nokio sube solo con el submenú abierto; las tres salidas de `mensajes_cami` con el corte exacto en el SMS del 6/11; la casilla se ofrece una sola vez; el día cierra caminando. `prueba_despistado` y `prueba_dias_dev_viernes` verdes en los cuatro tramos (el que no toca nada queda en `cerrados` a los 120 s). Recorrido con ventana de 14 a 16 min sin errores de Godot; el hilo se lee entero con las tres letras de Ajustes sin recortes. `copy.py` y `gdformat --check` limpios.
