# Turno Noche · Auditoría de la demo 0.8

**Contiene spoilers.** Revisé `main` (`d40f3a6`) en siete áreas. Un segundo agente verificó cada hallazgo medio o alto contra el código, las capturas o un script propio, y en muchos casos ajustó la severidad. Acá van las severidades **ya ajustadas**. Los hallazgos bajos no se verificaron. No se modificó código del juego: los scripts `tmp_*` y los guardados temporales ya están borrados.

Todas las capturas y los logs están bajo
`/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/`
(de ahora en más, `…/auditoria08/`, pero en las secciones de abajo van las rutas completas). Ojo: el scratchpad se puede borrar con un reinicio.

## Veredicto

Todavía no está para mostrar en público, pero le falta poco. La historia cierra bien, las tres rutas de `--historia` y toda la batería dan 0 fallos, y el export funciona.
Hay tres cosas que hay que sacar antes de mostrarla: «Explorar la estación» spoilea el giro desde la portada, el panel F1 está expuesto y el trapeador puede quedar perdido en el estante y trabar una tarea obligatoria.
Si además se suma una confirmación al salir, la versión correcta y el volumen de fábrica, la demo queda bien para mostrar a gente de confianza. Lo demás es pulido.

## Puntaje por área

| Área | Nota | Por qué |
|---|:-:|---|
| Primeros 10 minutos, interfaz y ayudas | 5 | La portada, el relato y el relevo están prolijos, pero el menú tiene el modo 0.1 que revela el giro, el F1 a la vista, Esc que cierra el juego y letra chica. |
| Interacciones y física | 6,5 | Lo que se lleva en la mano no tiembla y 113 de 120 revoleos quedan adentro. Restan las herramientas que se pierden en el estante y el clic que revolea cuando hay una acción con [E]. |
| Narrativa, copy y ritmo | 7,5 | Las pistas están bien sembradas y la voz rioplatense funciona. Restan el modo Explorar y errores de continuidad en los finales (arqueo, Sergio que llega dos veces). |
| Arte y pulido visual | 6,5 | El interior y la gomería tienen clima y no hay titileo. Restan las gotas de lluvia como palos, los carteles que aparecen de golpe a 26 m y unas afueras sin textura. |
| Sonido y mezcla | 5,5 | Los WAV están limpios y sin clipping. Restan una salida general a unos -46 dBFS, la lluvia que tapa la radio, las voces y los pasos, y el camión con la distancia horneada. |
| Exploración, afueras y easter eggs | 6 | El perímetro no tiene escapes (0 de 563) y la historia espera a Nico. Restan el camión que aparece a la vista, unas afueras casi mudas y hallazgos sin recompensa. |
| Estabilidad, guardado, rendimiento y export | 7 | Todo da rc=0, el guardado conserva el estado entre procesos y no hay fugas al recargar. Restan un solo punto de guardado, F1 y las pruebas dentro del release, y la versión que quedó en 0.7. |

## Antes de mostrar

Ordenado por impacto y esfuerzo: arriba, lo que más pesa y menos cuesta.

### 1. «Explorar la estación» es el prototipo 0.1: revela el giro y dice «Fin de la prueba 0.1» — alta
- **Dónde:** `juego/pantallas.gd:125` (la opción siempre está en la portada); `juego/turno.gd:376-382` (sin historia activa, `etapa="fin"` y `vendido`, `pidio` y `volvio` quedan en true); `turno.gd:440-446` (la llamada); `juego/copy/textos.md:2656-2664` (`exploracion.hola_estacion_soy`).
- **Repro:** Portada → Explorar la estación → leer el ticket, mirar el Renault y cerrar la canilla → atender el fijo. Aparece «—Sí. Escuchame… El que volvió con mi auto no vino conmigo. [ Fin de la prueba 0.1 · Podés seguir explorando ]». Además la línea está invertida («Me habías pedido que te despertara»), la ronda habla de «cerrar la caja» y el auto ya dice «BXR 406. Era el mismo auto…».
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/narrativa/04_explorar_llamada.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/arranque/55_explorar_llamada.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/arranque/53_explorar_tab.png`.
- **Propuesta:** Para la demo, sacar la opción de la portada o moverla al panel de desarrollo. Si se queda, que sea un paseo sin ronda, sin fijo y sin estado «fin», y borrar «Fin de la prueba 0.1». Esfuerzo: mínimo.

### 2. La escoba y el trapeador se pierden en la ranura del estante del depósito y pueden trabar «trapear» — alta
- **Dónde:** `juego/objetos.gd:271` (con `pose`, `collision_mask=0` mientras se lleva); `objetos.gd:289` (devuelve la máscara al soltar); `juego/edificio.gd:214` (estante en z .13–.81, con la pared hasta .07). Solo `reponer` corre si y<-2 (`objetos.gd:444`), y `episodio.manos_libres` (`episodio.gd:553-555`) solo repone lo que está en la mano.
- **Repro:** Pararse a 0,26–0,4 m del frente del estante de cajas YPN (Nico en z≈1,07–1,21), mirar casi horizontal y apretar Q con la escoba o el trapeador. Pasa más o menos en 1 de cada 3 soltadas: la herramienta queda parada en z≈0,10, detrás de las cajas, y `nico.apuntar()` no la alcanza desde ningún punto. Con la mira baja no pasó (0 de 94). El trapeador arranca justo delante de ese estante (`tareas.gd:218`), y «trapear» es obligatoria (`tareas.gd:31`).
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/verif_escoba/trapeador_0.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/interacciones/27_escoba_en_pared_665.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/interacciones/03_escoba_contra_pared.png`.
- **Propuesta:** Al soltar una herramienta con `pose`, chequear `_libre()` en la posición. Si no hay lugar, retroceder hacia la cámara o apoyarla en el piso delante de Nico, y como última opción volver a `_inicio`. Como red de seguridad, `reponer(b)` si queda dormida adentro de colisión estática. Sumar el caso a `prueba_objetos`.

### 3. El panel de desarrollo (F1) está en el release y se anuncia en la portada y en la pausa — media
- **Dónde:** `juego/turno.gd:104-109` (monta `dev.gd` siempre que no sea prueba, sin `OS.is_debug_build()` ni feature tag); `juego/pantallas.gd:127` (rótulo de la portada); `juego/hud.gd:112-113` (botón de la pausa); `juego/dev.gd:86-101` (F1–F4, Ctrl+D/M/I/P); `juego/export_presets.cfg` (`custom_features=""`). El `.exe` exportado contiene `res://dev.gd`.
- **Repro:** Abrir el juego: abajo a la izquierda dice «F1 Panel de desarrollo». F1 salta a cualquiera de los 21 tramos, finales incluidos.
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/estabilidad/portada.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/estabilidad/pausa_menu.png`.
- **Propuesta:** Montar `dev` solo con `OS.is_debug_build()` o con un feature tag `demo` del preset, y esconder el rótulo y el botón en ese caso. F4 (captura) tiene que quedar disponible aparte, fuera de `dev.gd`. Ojo con LEEME.md:9, que dice que la cuenta de hallazgos se ve en F1.

### 4. Salir sin confirmar y un solo punto de guardado (03:12) — media
- **Dónde:** `juego/pantallas.gd:314` (Esc → `atras`) → `juego/episodio.gd:162-163` (en la portada, `j.salir()`); `juego/hud.gd:110-111` («Volver al título» y «Salir» directos); `juego/turno.gd:211-213` (cerrar la ventana → `salir()`); `turno.gd:448-457` (`salir()` no guarda); `episodio.gd:1404` (la única llamada a `guardar()`, en el café del cierre).
- **Repro:** (a) En la portada, apretar Esc: el juego se cierra, verificado con `input=false physics=false` en `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/verif_esc/log.txt`. Las teclas 4 o 5 también pueden ser Salir. (b) Jugar 20–30 min hasta las tareas → Esc → «Volver al título», que queda justo debajo de «Volver a la caja»: se pierde todo y se vuelve a empezar a las 00:48.
- **Propuesta:** Que Esc en la portada no haga nada o lleve el cursor a «Salir». Mostrar «¿Seguro? Se pierde lo hecho desde las 00:48» cuando la historia está activa. Puntos de control extra (después de Mariana, al empezar la lista) son un plus, no algo necesario para la demo.

### 5. La versión visible dice 0.7 — baja, pero aparece en cinco auditorías y en la primera pantalla
- **Dónde:** `juego/project.godot:6` (`config/version="0.7"`); `juego/export_presets.cfg:51-52`; LEEME.md:3 dice 0.8.
- **Repro:** Portada («PRUEBA 0.7»), pausa y carteles de final.
- **Captura:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/visual/recorrido/portada_a.png`.
- **Propuesta:** Pasar `config/version`, `short_version` y `version` a 0.8 juntos, como pide CLAUDE.md.

### 6. El volumen general de fábrica es muy bajo: unos -46 dBFS RMS en el shop — media
- **Dónde:** `juego/ajustes.gd:6` (`"Master":35` → -9,1 dB, aplicado en `ajustes.gd:52`). Está documentado en LEEME.md:97.
- **Repro:** Partida nueva sin `ajustes.cfg`, tramo «Lista» (7), Nico en la Caja: `salida rms=-46.1 pk=-36.3` (`/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/verif_mezcla/run.log`). El evento más fuerte (un trueno cercano) queda en unos -15,8 dBFS: sobran unos 15 dB de margen.
- **Propuesta:** Llevar Master a 70–80 % (+6/+7 dB). No hace falta tocar los GAIN. El `ajustes.cfg` del desarrollador está en 6, por eso no se notaba.

### 7. Con algo en la mano, el clic revolea aunque la ayuda ofrezca [E] — media
- **Dónde:** `juego/turno.gd:286-293` (con algo en la mano: carga y `objetos.tirar()`) frente a `turno.gd:324-325` (con las manos vacías, el clic llama a `usar(blanco)`); `juego/objetos.gd:380-385` (un clic corto igual da 2,6 m/s).
- **Repro:** Agarrar la pava con clic, mirar el anafe («[E] Poner la pava en el anafe … Clic Tirar») y hacer un clic corto: la pava sale volando al piso. Pasa lo mismo con el mate, el termo, las cajas y la bandeja.
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/interacciones/20_pava_mirando_anafe.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/interacciones/21_pava_tras_clic.png`.
- **Propuesta:** Si hay una acción contextual (`tareas`, `mate` o `mostrador.accion != ""`), que el clic corto haga lo mismo que la E. El revoleo queda para cuando se mantiene el clic (carga > ~0,15 s).

### 8. Las gotas de lluvia cerca de la cámara se ven como palos blancos — media
- **Dónde:** `juego/clima.gd:60-79` (BoxMesh de 0,009×0,24 m, unshaded, sin fade); cámara con `near=.04` (`nico.gd:25`).
- **Repro:** En tormenta, en el playón o la gomería, mirar en diagonal o hacia arriba. A cielo abierto pasa una gota cercana cada 1–2 s.
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/visual/carteles/descanso.png` (barra de más de 300 px), `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/visual/recorrido/tormenta_rayo_b.png`.
- **Propuesta:** `proximity_fade` o un fade por distancia a la cámara (de 0,3 a 1,2 m) en el material de `clima.gd:76`. Jugando se ve como un destello, pero pega en cualquier screenshot o trailer.

### 9. El camión aparece y desaparece en el medio de la ruta, con la distancia horneada en el WAV — media
- **Dónde:** `juego/audio.gd:239-247` (`x = 15*(t-5)`, de -75 a +75, atado al clip de 10 s); `juego/afueras.gd:945-966` (`visible` solo mientras suena); `herramientas/sonidos.mjs:93-99` (amplitud `13/(dist+8)` para un oyente en x=0, sumada a la atenuación 3D).
- **Repro:** Caminar por la ruta hasta x≈-88 o x≈100 y esperar (cada 34–75 s): el camión se materializa a 13 m o se esfuma a 25 m con los faros prendidos. Desde x=45 suena más fuerte en x=+17 que cuando pasa al lado (`/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/audio/camion.log`). Desde el playón suena bien.
- **Capturas:** `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/exploracion/22_camion_aparece.png`, `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/exploracion/24_camion_desaparece.png`.
- **Propuesta:** Un motor en bucle a nivel constante, con una fuente que tenga su propio reloj de -140 a +190 (fuera de lo caminable y de la niebla), y que la atenuación 3D se encargue de la distancia.

## Pulido rápido

Medios y bajos verificados que se arreglan en minutos u horas.

**Interfaz y ayudas**
- **Letra del HUD chica y «Grande» casi sin efecto** (media). `hud.gd:81-90` (atajo 11 px, prompt 12, aviso 13 sobre una base de 648) y `hud.gd:24` (Grande = 1,14). El juego arranca en ventana por defecto. Subir la base a unos 16 px para el prompt y el aviso, y Grande a 1,3–1,4. Captura: `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/arranque/11_relevo_inicio.png`.
- **El HUD se ve detrás de la pausa, con el aviso congelado** (baja; viene de tres auditorías). `turno.gd:217-227` no esconde `hud.texto`, el reloj ni el atajo; el menú es `#06090ceb` (`hud.gd:99`). Esconderlos mientras `menu.visible`. Captura: `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/verif_pausa/b_pausa.png`.
- **La ayuda con algo en la mano es una tira de siete instrucciones** (baja; tres auditorías). `turno.gd:182-206` y `ayuda.clic_tirar_clic`. Dos renglones: arriba la acción de [E] y abajo los controles en gris, completos solo las primeras veces. Captura: `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/arranque/29_en_la_mano.png`.
- **Tab tiene tres nombres** («Turno», «Lista del turno», «Ronda») y el panel cambia de título (baja; tres auditorías). `textos.md:148`, `:2320`, `:2700`. Un solo nombre, por ejemplo «Tab  Lista». «[Tab] Ronda» de Explorar es coherente dentro de ese modo.
- **«Despertador Sin programar» desde las 00:48 en Tab y en el celular** (baja; dos auditorías). `episodio.gd:404-406`. Mostrar la línea solo desde la etapa `favor`. Lo del importe en la ronda no rompe nada: el diálogo ya repite la cifra tres veces.
- **El primer [E] del juego es «Revisar la caja»** (baja). `relevo.teclas` (`textos.md:80`) no nombra la E. Sumar «E Hablar» o inclinar unos grados hacia Sergio el punto inicial de la vista (`turno.gd:500`).

**Copy y continuidad**
- **El arqueo dice «El resto, en cero»** aunque el camionero pagó en efectivo (baja). `textos.md:1925-1927` y `:1985`; `episodio.gd:1385` y `:1024`. Cambiarlo por algo neutro («Y lo del camionero, en el cajón»).
- **Sergio llega dos veces en Amanecer** si Nico lo llamó a él (baja). `episodio.gd:1018` y `textos.md:1973-1974`. Agregar `final.amanecer.0600_sergio` («A las seis Sergio seguía ahí…»).
- **El SMS de Diego dice «a las 3 de la mañana»** aunque salga cerca de la una (baja). `mate.gd:688-692` y `textos.md:721`. Texto sin hora («¿mate solo a esta hora?») y bloquearlo en `SIN_AVISO`.
- **Objetivos con voz mezclada** (baja; dos auditorías). `objetivo.relevo`, `objetivo.turno` y `objetivo.tareas` (`textos.md:2440-2482`) van en primera persona en pasado y el resto en imperativo. Pasar esos tres al imperativo, que además le da una instrucción clara al jugador en el minuto 1.
- Erratas y detalles (bajos, sin verificar): «Dá un paso atrás» → «Da», y «Está lavado» → «Estaba lavado» (`textos.md:816`, `673`, `715`); Rubén se queja con `objeto.romper.sergio_*` (`objetos.gd:609`); Elaión es una marca real (`marcas.gd:34`); el ticket y la planilla dicen 14 NOV de madrugada (`textos.md:874`, `1907-1910`); hay narración dentro de globos de diálogo (`textos.md:1484`, `1496`, `1726`, `1796`).

**Visual**
- **Los carteles de las afueras aparecen de golpe a 26 m** (media; dos auditorías). `afueras.gd:61` (`RANGO_LETRAS := 26.0`) y `:236`. Usar `max(26, ancho*8)` o el rango del tablero en los carteles grandes. No contar con `VISIBILITY_RANGE_FADE_SELF` en Compatibility. Captura: `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/visual/letras/club_par.png`.
- **El cartel VENTANILLA mira hacia adentro y cruza la cintura del hombre en el plano de las 03:17** (media). `edificio.gd:153`. Ponerlo afuera con yaw PI, o sacarlo durante la visita. Captura: `/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/visual/recorrido/climax_visita.png`.
- **El cielo es plano y hay un escalón de niebla en el horizonte** (baja). `turno.gd:114-123`. Subir `fog_sky_affect` hacia 1 o usar un degradé del color de la niebla.

**Sonido**
- **La lluvia de la ventana tapa la radio** (media). `radio.gd:27` (BASE -12) contra `audio.gd:171/231`. AM740: unos 10 dB abajo, incluso con la perilla al máximo (`/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/auditoria08/verif_radio/medida3.log`). Subir BASE 4–6 dB y el `db` de rock y chamamé. No se pierden pistas: el habla de la radio es un balbuceo.
- **Los pasos de afuera de las 03:29 quedan al ras de la lluvia y debajo de los ladridos** (baja). `episodio.gd:305`, `audio.gd:16`. Subir el GAIN a 0 o normalizar el WAV, y retrasarlos 2–3 s respecto del perro.
- **Los llamados del clímax** («¿Y el agua?», «El termo», «Nico…») son un pip sin posición (baja). `episodio.gd:364-370` y `:1144`. Sacarlos con `play_fx` desde VIDRIO o la chapa y subir el pip 3–4 dB.
- **Las cuerdas de tensión no se escuchan en tormenta** (baja). `audio.gd:43`. El drone y el pulso sí asoman en graves. Subir las cuerdas 3–4 dB.

**Exploración**
- **El aviso de 10/10 se pierde para siempre** si a los 6 s hay una lectura o una UI abierta (media). `afueras.gd:1295-1297` marca `INF` antes de mostrarlo. Dejar un pendiente que se muestre cuando `ui.modo==""` y `lectura==""`, y sumar el caso a `prueba_afueras`.
- **Los textos de los hallazgos duran 5,5 s con hasta 188 caracteres** (baja). `afueras.gd:1294`. Usar `max(5.5, len/16.0)`, y que `_aviso` de bordes y bocina no pise un hallazgo.
- **La pelota del tanque nombra a Chiquito** antes de que Nico sepa su nombre (baja, sin verificar). `afueras.gd:24`. Variante según `perro._sabe_nombre`.

**Interacciones**
- **El área del fijo tapa el atado** desde el lugar de la caja, y el monitor y la radio tapan el cuaderno (baja). `interior.gd:308`. Correr el atado a x≈1,6 o achicar el área.
- **La inspección con clic derecho casi no acerca** (baja). `objetos.gd:487` (`.42`) y `:431` (mínimo `.32`). Calcular la distancia según el tamaño del objeto, con un mínimo de ~.2 m.

**Export**
- **El .pck lleva pruebas, mediciones y `tmp_*`** (baja). `export_presets.cfg:8-10` y `:38-40`. Usar `exclude_filter="prueba_*.gd, medir_*.gd, capturas_*.gd, diagnostico_*.gd, tmp_*"`. **No excluir `ensayo.gd`**: `turno.gd:481` lo precarga y el build no arrancaría. Correr `git status juego/` antes de exportar.

## Después

- **Afueras:** casi no tienen ambiente propio, solo la radio muerta y un perro (media): faltan molino, grillos, transformador y tele. Los hallazgos no tienen contador ni consecuencia, y `af_huellas` podría activar `gomeria.pista` (media). Los pasos siempre suenan a ripio (baja). Hay zonas vacías al oeste de x=-3 y el cascarón no tiene uso (baja). El pueblo son cajas de un color sin textura (baja). Los Label3D brillan solos: conviene activar `shaded` solo en `_letrero` (baja). La lechuza está hecha de cajas, y en `mapa-afueras.html` hay enlaces rotos y faltan el club y la capilla (bajas, sin verificar).
- **Copy de las afueras:** hay 71 literales fuera de `textos.md` y el validador no los ve en modo normal (baja). Migrarlos a una sección `# Afueras`.
- **Mezcla:** la música de tensión no tiene un bus propio (baja). Las radios se repiten cada 27–36 s (baja). Todo está en mono a 22 kHz y la lluvia es un bucle de 14 s (bajas). Las puertas usan el mismo sonido al abrir y al cerrar (baja).
- **Visual:** el relámpago lava la imagen y deja ver el camión de `afueras.gd:924-937` como un bloque (baja). Las caras tienen un borde serruchado de cerca (baja). El espejo del baño es opaco. El cartel DESCANSO tapa la gomería. El gasoil de la columna se lee mal. El plano «contenedor» de la portada se ve casi negro (bajas, sin verificar).
- **Interacciones (bajas, sin verificar):** la bandeja acepta el cajón de envases; la pelota queda medio enterrada en la ruta (`perro.gd:1341`); hay objetos chicos que se meten bajo la puerta de entrada.
- **Interfaz (bajas, sin verificar):** la lista de Tab es densa y en Grande corta mal; Ajustes no tiene brillo ni inversión del eje Y; en la primera línea, el brazo de Sergio tapa la cámara.
- **Estabilidad y export:** el guardado no tiene versión y un tipo inesperado corta `tarde()` en `episodio.gd:500`; el juego nunca lo genera solo (baja). Las afueras traban una vez, de 60 a 80 ms al ver el pueblo, y `PRESUPUESTO` no las mide (baja). No hay ícono propio (baja). Bajas sin verificar: tres segundos de negro al arrancar; firma ad-hoc sin notarizar (sumar al zip las instrucciones de «clic derecho → Abrir»); instancias de audio que quedan sin liberar al salir; `ritmo.csv` mezcla corridas de scripts con partidas reales.
- **Precios en pesos de hoy** (baja): es una decisión documentada (`playa.gd:12`, LEEME.md:18 y :60, commit `0ce65d7`) y coherente en todo el juego. Lo único que queda es la tensión estética de «2099» al lado de «14 NOV 2006» en el tótem, y el billete de $10.000. Es una decisión del autor.

## Descartados

- **«Los hallazgos no se guardan al retomar»:** es cierto en el código, pero el contador solo se ve en F1, no afecta ningún final y desde las 03:12 las afueras están cerradas.
- **«Rubén con la visera sobre los ojos en la charla»:** no se reprodujo. Durante el diálogo, `habla=true` bloquea los gestos de cabeza baja (`personas.gd:1142`). La captura era de Rubén en reposo.
- **«El contenedor de la Municipalidad brilla»:** no es un Label3D, es un `g.letrero` con material sombreado y foco propio. El problema de Label3D sí existe en otros textos (ver Después).
- **«Las pistas de la AM740 se pierden»:** la radio no dice palabras. Las pistas llegan por texto.
- **«Afueras: 585–668 llamadas de dibujo en el pueblo»:** no se reprodujo. En estado estable dio 17–32 en el pueblo y 564 en pueblo → estación, debajo del tope de 600. El exceso del playón → shop ya existía antes de las afueras.
