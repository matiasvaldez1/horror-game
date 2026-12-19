# Sábado 18 · el clímax y los dos finales

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0` con la tanda 1 integrada. Leé CLAUDE.md, docs/auditorias/4.0/GRIS.md y BASE.md, docs/diseno/CINCO-DIAS.md §2 (croquis), §4 (regla 1: el sábado Camila aparece con Julián presente), §10 y §11 ENTEROS (tu guion, textos incluidos), §12 (qué revela el sábado) y §13 (qué tachan los puntos). Del técnico: §1.2, §3.2, §3.11, §3.12, §4 y §5.5. Decisiones del dueño que no se tocan: la captura es un lugar fijo (el pie del paredón), no un fallo; la revelación es «¡DECIME DÓNDE LA DEJASTE!»; hay dos finales y la decisión la ejecuta el jugador; tono crudo, sin suavizar y sin redención.

Sos dueño de `juego/dia_sabado.gd`, `juego/finales.gd`, `juego/plano_final.gd`, el ajuste de `persecucion_arenas.gd` sobre el mundo real, las secciones «Sábado» y «Finales» de `textos.md`, tus filas de `bandeja_datos.gd`, tu bloque de `dias_dev.ESCENAS`, `prueba_sabado.gd`, `prueba_finales.gd`, la `prueba_persecucion` completa y `recorrido_sabado.gd`.

· `sab_turno` 19:30: Nico llega caminando con la mochila; Tito junto al auto («Esto no es un clavo»); la nota de Sergio (renglón extra si `datos.volante == "pegado"`); 19:45 SMS del pasaje; la familia; a las 21:10 Chiquito, atado enfrente, se calla.
· `sab_apagon` 21:15: `corriente.cortar("pueblo")`; doña Irma a los gritos; el generador no arranca (`generador.romper()`, «Falta el capuchón de la bujía.»); 21:25 el fijo: Julián, tres opciones (no puntúa); `acecho.guinada()`; se prende una linterna y cruza.
· `sab_estacion`, `sab_deposito`, `sab_sendero`, `sab_tajamar`: `persecucion.empezar()` con las cuatro arenas ajustadas a las coordenadas reales (nodos, aristas, escondites, trancas); sin objetivo ni marcadores, sólo los pensamientos de empujón a los 60 s. En la arena B, la mochila: `julian.b_billetera` saca billetera y llavero (`cosas_nico`), `julian.b_telefono` sólo si el celular está adentro. Camila de espaldas en el claro (`claro_espaldas`) y del otro lado de la cadena en la pasarela (`pasarela_espaldas`): el haz de Julián la atraviesa. Chiquito ladra desde que se rompe el vidrio hasta la captura. Si Nico llama a Julián, su teléfono suena donde esté.
· Captura y `sab_final` (`finales.gd`, §3.12): `capturar()` ancla a Nico al pie del paredón, la linterna de Julián cae a dos palmos de su mano; «Acá le sacaste la foto» (o «No corriste» si `sab_quieto`); `ui.dialogo` en modo final (gracia de 2 s, nada apuntado) con ENTREGARSE («En el monte. Yo te llevo.»), negar (una vez; si lo tiró, Julián encuentra el teléfono en el agua) y la linterna. NINGUNA de las dos salidas se tacha nunca. Sin entrada, `sabado.julian_espera*` cada 40 s: es la única espera sin tope del juego.
· ENTREGARSE: «¿Está viva?» «No.» «¿Qué le hiciste?» con `conciencia.opciones_confesion()` («La maté yo.» desde 4, «No la dejé irse.» desde 2, «Perdoname.» SIEMPRE tachada, «…» siempre) y las extras `final.e_telefono` / `final.e_telefono_agua`; tres planos fijos de `plano_final.rodar` (sendero, tala caído, claro con el único prompt «Ayudar» → «No la toques.»); Camila de espaldas por última vez; resplandor azul emisivo, Gómez, «¡Nico!»; funde ANTES de que se vea nada en la tierra; tarjetas; plano `entrega` desde el patrullero al amanecer; el Nokio con el último SMS de la madre (variante por `vie_madre`) y la tecla de responder vacía; epílogo de una sola condena con sus variantes; `final.e_nombre`, `final.e_frase`; créditos y `ayuda.linea`. Sin frase de agradecimiento.
· HUIR: la mano se cierra sobre la linterna; TRES pulsaciones de «Pegar», sin fundido, no se ve el golpe (se mueve el haz), se oye; sin vuelta después de la primera; entre golpes espera sin quedar mudo; después, silencio de 10 s y Camila no está en la pasarela; dos planos fijos (el claro vacío; el auto gris con la puerta abierta, los volantes y la foto en el parasol) con el prompt «Arrancar»; plano `huida`: la ruta de noche, el Nokio vibrando, «Mamá llamando…» tres veces, negro con la vibración; tarjetas de víctimas y ausencia (ninguna cuenta un plan que salió bien); `final.h_nombre`, `final.h_frase`.

El guardado se borra al terminar. Textos del guion tal cual, cada clave con su uso. Medí las vistas `apagon_*` y `tajamar` con ventana en Alta y Baja. Entregá el recorrido con ventana de cada final. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/dia_sabado.gd
- juego/finales.gd
- juego/plano_final.gd
- juego/persecucion_arenas.gd (ajuste sobre el mundo real)
- juego/copy/textos.md (secciones «Sábado» y «Finales»)
- juego/bandeja_datos.gd (filas del sábado y de los finales)
- juego/medicion/dias_dev.gd (bloque del sábado)
- juego/pruebas/prueba_sabado.gd
- juego/pruebas/prueba_finales.gd
- juego/pruebas/prueba_persecucion.gd
- juego/medicion/recorrido_sabado.gd
- docs/auditorias/4.0/ (CSV del apagón)

## Aceptación

`prueba_persecucion` completa sobre el mundo real: los cinco jugadores automáticos llegan a la captura entre 7 y 12 min con todas las invariantes de técnico §3.11; la revelación y la captura ocurren exactamente una vez; la revelación siempre con Nico a menos de 5 m de Julián. `prueba_finales`: las dos salidas disponibles en las 64 combinaciones; las tachadas de la confesión con `enfrenta()` de 0 a 6 (7 / 35 / 22); «Perdoname» nunca se habilita; una tachada no se elige por número, tecla ni clic; un toque en los primeros 2 s no elige; HUIR pide exactamente tres pulsaciones; sin entrada no hay final y hay una línea cada 40 s; cada final con cada valor de `celular_cami`, con y sin «negar»; el guardado se borra; las tarjetas salen en orden. `prueba_sabado` y `prueba_despistado` verdes (el único tramo que espera es `sab_final`). Vistas `apagon_shop` (800), `apagon_playon`, `apagon_deposito`, `sendero` y `tajamar` (600) dentro del presupuesto en Alta y en Baja, con CSV. Dos recorridos con ventana, uno por final, sin errores de Godot. `copy.py` y `gdformat --check` limpios.
