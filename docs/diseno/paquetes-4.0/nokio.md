# El Nokio, las llamadas y la interfaz (tachadas, hoja de lectura, cierres, aviso)

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0`. Leé CLAUDE.md (sección Copy), docs/diseno/UI-3.0.md y de docs/diseno/CINCO-DIAS-TECNICO.md §1.6, §2.2, §3.1, §3.3 y §3.12 (cambios en `pantallas.gd`); del guion (CINCO-DIAS.md) §1 (aviso), §5 («El Nokio al empezar»), §9 («Los tres mensajes», «Los mensajes»), §12 (libreta) y §14. Los moldes viejos están en docs/auditorias/4.0/moldes/ (`pasado.gd`, `desvio_inquietud.gd`).

Sos dueño de `celular.gd`, `bandeja.gd`, `bandeja_datos.gd`, `llamadas.gd`, `pantallas.gd`, `hud.gd`, `libreta.gd`, `charlas.gd`, `ajustes.gd`, `menu_estilo.gd`, `medicion/capturas_nokio.gd`, `prueba_estilo` y la sección «El celular de Nico» y las de interfaz de `textos.md`. Construís el aparato y la interfaz; qué mensaje entra a qué hora lo decide cada día después, llamando a tus funciones.

A) Nokio. `bandeja_datos.gd` con la tabla de SMS por id estable y la clave de copy COMPLETA Y LITERAL (así la cuenta `copy.py`); `bandeja.gd` con la API de §3.3 (`visibles`, `estado`, `marcar`, `responder`, `sin_leer`, `llegar`, `pendientes_de_entrar`, `cami_estado`, `cami_abrir`, `cami_borrar`, `reponer`); `llamadas.gd` (motor de `pasado.gd` con otra tabla, líneas `nokio` y `fijo`, `callar()` público). En `celular.gd`: apagado al empezar (`datos.nokio_prendido`, `movi.prender`; al prender entran los acumulados con un timbre cada 1,2 s); `abrir()` ya no salta al último mensaje ni lo marca leído (L186-189, L258); el aviso de la compañía con números y «Usar número → Mamá»; la fila «Cami (3)» que de martes a jueves cierra con `nico.ahora_no` (esa clave se usa SÓLO ahí y en «Llamar *555»); `presentar(fila, modo)` para que un día lo abra con una fila marcada y un modo puesto; modos `opciones` (Abrir / Borrar todos / Atrás), `confirmar` («¿Borrar 10 recibidos y 17 enviados?») y `borradores` (un mensaje con fecha; una animación de cursor que el día dispara una vez; «Borrar» no hace nada); respuestas de SMS con una opción tachada; señal por lugar (2 estación y ruta, 4 pueblo, 0 en `Fondo.ZONAS`); batería desde el arranque del día; llamar a Cami da la operadora; llamar a Julián según §3.3; mensaje sin respuestas deja vacía la tecla izquierda.
B) El hilo y la casilla NO son modos del aparato: «Abrir» llama a `hud.leer` (hud.gd L917), que sumás: marco del Nokio arriba, cada mensaje con fecha y «Cami»/«Yo», marca «1/2 2/2» en los de ella, marca de avance consultable (para saber que pasó el SMS del 6/11), «mantener Atrás para salir», y para la casilla texto letra por letra con pausas, un pip por letra y el ambiente bajo; el texto se muestra siempre, con o sin subtítulos.
C) Interfaz. `pantallas.dialogo()` (L401) con `tachadas: Array` imposibles de elegir por número, tecla de usar o clic (los cuatro lugares de §3.12), y un modo «final» con gracia de 2 s y ninguna opción apuntada de entrada. `relato()` (L623-627) con placa de día y claves variables para el cierre. La fecha de pausa y libreta sale de `j.desvio.fecha()` (hud.gd L207-211, libreta.gd L443). Renglón tachado en la hoja Personal (`~~texto~~`). Conversaciones ordenadas por (día, hora). Aviso de contenido en dos niveles (`portada.aviso`, botón `portada.aviso_detalle`, `portada.aviso_detalle_texto`) que reaparece si `ajustes.valores.aviso_version` es menor que 4; `ayuda.linea` en Pausa y Créditos; `menu.partida_anterior` una vez. La libreta no se abre si `j.sin_congelar` (un aviso lo dice); el Nokio sí.
D) Pruebas: `prueba_bandeja` nueva; `prueba_nokio`, `prueba_celular`, `prueba_libreta` rehechas (quedaron pendientes en el corte); `prueba_menu`, `prueba_hud`, `prueba_ajustes`, `prueba_estilo` adaptadas.

Textos: volcá a tu sección sólo `movi.*`, `portada.aviso*`, `ayuda.linea` y lo que tu código use; los `sms.*` y `hilo.*` los agrega cada día con su fila en `bandeja_datos.gd`. Estética sobria de UI-3.0 (sin aspecto de plantilla). Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/celular.gd
- juego/bandeja.gd
- juego/bandeja_datos.gd
- juego/llamadas.gd
- juego/pantallas.gd
- juego/hud.gd
- juego/libreta.gd
- juego/charlas.gd
- juego/ajustes.gd
- juego/menu_estilo.gd
- juego/medicion/capturas_nokio.gd
- juego/copy/textos.md (secciones «El celular de Nico» e interfaz)
- juego/pruebas/prueba_bandeja.gd
- juego/pruebas/prueba_nokio.gd
- juego/pruebas/prueba_celular.gd
- juego/pruebas/prueba_libreta.gd
- juego/pruebas/prueba_menu.gd
- juego/pruebas/prueba_hud.gd
- juego/pruebas/prueba_ajustes.gd
- juego/pruebas/prueba_estilo.gd

## Aceptación

Insertar un mensaje en la tabla no corre el estado de los demás. El Nokio arranca apagado; ningún mensaje se marca leído sin abrirlo; la fila de Cami no abre hasta que un día llame a `presentar()`; salir de la hoja antes del SMS del 6/11 deja `cerrados` y después deja `abrio`; borrar pide confirmación con «10 recibidos y 17 enviados»; una respuesta tachada no se puede elegir. Una opción tachada de `dialogo()` no se elige por número, tecla ni clic, y un toque en los primeros 2 s del modo final no elige. El aviso de contenido aparece en una partida nueva aunque `calibrado` sea verdadero, y el detalle sólo si se pide. Capturas del Nokio y de la hoja de lectura con las tres letras de Ajustes sin texto recortado. `verificar_demo.py --solo prueba_bandeja prueba_nokio prueba_celular prueba_libreta prueba_menu prueba_hud prueba_ajustes prueba_estilo prueba_copy` verde; `gdformat --check` y `copy.py` limpios.
