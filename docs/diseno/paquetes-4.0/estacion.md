# La estación: lista de cierre, utilería de misión, tele, cosas de Nico y arte fijo

Proyecto MADRUGADA (Godot 4.6.3, todo por código con juego/taller.gd: `g.box`, `g.cyl`, `g.label`, `g.action`). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0`. Leé CLAUDE.md y de docs/diseno/CINCO-DIAS-TECNICO.md §3.13, §3.14, §5.1 (matriz: todas las filas con `estacion`) y §5.2; del guion (CINCO-DIAS.md) §6 a §10 buscando cada objeto que nombro abajo.

Sos dueño de `edificio.gd`, `interior.gd`, `tele.gd`, `tareas.gd`, `mostrador.gd`, `utileria.gd`, `cosas_nico.gd`, `juego/afiches/` y `herramientas/afiches.py`, y de las secciones «Estación» y «Tele» de `textos.md`. Construís COSAS Y VERBOS; el guion de cada día lo escriben otros después, llamando a tus funciones. No toques `objetos.gd`, `desvio_auto.gd`, `corriente.gd` ni `personas.gd` (usá `j.objetos.nuevo(...)` con meta `trama`, `Autos.armar(g, "nico")`, `j.corriente.hay("shop")` y `j.corriente.registrar`).

1) LISTA DE CIERRE en `tareas.gd`: un papel junto a la caja con cinco renglones (contar la caja, apagar los tubos del salón, cerrar el baño con llave, candado de la puerta de servicio, llave en el gancho), el mismo los cinco días, con una función para sumar un renglón extra por día (jueves «apagar el generador»; viernes «Los mensajes.», con otra letra). Es un objeto del mundo, no HUD. Y la LISTA DE LA TORMENTA del martes: entrar el cartel caballete, balde bajo la gotera del pasillo del baño, atar la lona de la leña detrás del depósito.
2) `cosas_nico.gd` (API en §3.14): el armario de Nico en el depósito (el tercero, cinta RUBÉN tachada, se abre); la mochila bordó (`mochila_en("armario"|"hombro")`); el celular rojo con tapa de ella (objeto con meta `trama`, se inspecciona, no prende, pantalla externa con la alarma) arriba de un pañuelo; billetera y llavero con delfín ocultos hasta el sábado; `alarma(valor)` con el sonido `alarma_cami` posicional; el auto de Nico estacionado al costado del depósito con `baul("cerrado"|"entreabierto"|"abierto")`, la pala con barro seco adentro, `tajear()` (cuatro ruedas bajas, tajo visible) y la acción de subir (la usa el cierre de cada día); `reponer(datos)`.
3) En `edificio.gd` e `interior.gd`: el vidrio bajo de la puerta del frente que se puede romper (`vidrio_bajo`), la cerradura dura de la puerta del depósito (acción sostenida de 6 s con ruido), pasador y candado de la puerta de servicio (8 s), la góndola de pilas al lado de los encendedores, la gotera del pasillo, el gancho de la llave con su tabla de madera detrás de la caja, y el baño que se cierra con llave de verdad. Todo como acciones `g.action` con ids que después usan los días; nada se instancia en pleno juego (oculto desde la carga o `g.precalentar`).
4) `tele.gd` (API en §3.13): aparato de 14 pulgadas en una repisa sobre las heladeras; canales, volumen, `placa(id)`, `boletin(id)` con dos prompts durante 40 s que arrancan RECIÉN cuando `a_la_vista()` (rayo `j.blanco` sobre la tele o Nico en el salón) y a los 240 s arranca igual con el audio oyéndose desde el depósito; resultado `escucho` | `cambio` | `mudo`; registrada en `corriente`.
5) ARTE FIJO con `herramientas/afiches.py`: placa del canal y pronóstico, placa roja «Buscan a una joven», la foto del paredón (una chica sentada en un paredón de piedra con agua atrás), el portarretrato de dos hermanos, la placa del viernes, el volante «BUSCAMOS A CAMILA» (texto en guion §9), el sobre de laboratorio y las cinco fotos del sobre (guion §9: tabla de fotos; Camila no está en ninguna; granuladas y movidas). `interior.afiche()` ya pega un afiche en la columna del surtidor 2.
6) Pruebas: `prueba_tele`, `prueba_cosas_nico`; `prueba_interior`, `prueba_tareas` y `prueba_ventanilla` adaptadas.

Textos: agregá sólo las claves que tu código use (prompts de tus acciones, renglones de las listas), en tu sección, con su uso en el mismo commit; ninguna nombra una tecla. Tabs, nombres cortos en castellano. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/edificio.gd
- juego/interior.gd
- juego/tele.gd
- juego/tareas.gd
- juego/mostrador.gd
- juego/utileria.gd
- juego/cosas_nico.gd
- juego/afiches/
- herramientas/afiches.py
- juego/copy/textos.md (secciones «Estación» y «Tele»)
- juego/pruebas/prueba_tele.gd
- juego/pruebas/prueba_cosas_nico.gd
- juego/pruebas/prueba_interior.gd
- juego/pruebas/prueba_tareas.gd
- juego/pruebas/prueba_ventanilla.gd

## Aceptación

La lista de cierre se completa en los cinco días del esqueleto y admite un renglón extra. La mochila va y viene entre el hombro y el armario; la alarma suena cuatro veces y calla; el baúl tiene sus tres estados y la pala; el auto tajeado sobrevive a guardar y retomar (`reponer`). Cada tranca (cerradura, pasador y candado) es una acción visible, alcanzable y de la duración pedida. La tele da los tres resultados, el contador no arranca con Nico en el depósito, a los 240 s arranca igual y sin corriente no prende. Todas las piezas de arte existen en `juego/afiches/`. La vista `shop` no pasa de 900 llamadas con la tele prendida. `verificar_demo.py --solo prueba_tele prueba_cosas_nico prueba_interior prueba_tareas prueba_ventanilla prueba_despistado` verde; `gdformat --check` y `copy.py` limpios.
