# Martes 14 · nada raro

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0` con la tanda 1 integrada. Leé CLAUDE.md (Copy), docs/diseno/CINCO-DIAS.md §3 (voz de Nico y las tres reglas de redacción), §5 (cómo se juega un día, prólogo, «El Nokio al empezar») y §6 ENTERO: es tu guion, textos incluidos. Del técnico: §1.2 (tus cinco tramos y sus pasos), §1.4 (interfaz de un día), §1.5, §1.8 y §5.5.

Sos dueño de `juego/dia_martes.gd` (reemplazá el esqueleto), `juego/desvio_entrada.gd`, la sección «Martes» y el prólogo de `textos.md`, tus filas de `bandeja_datos.gd` (los SMS acumulados y `sms.mama_martes*`), tu bloque de `medicion/dias_dev.ESCENAS`, `pruebas/prueba_martes.gd` y `medicion/recorrido_martes.gd`. Usás los sistemas, no los reescribís: si te falta una función, agregala AL FINAL del archivo del sistema en un commit aparte y anotalo para `cierre`.

Qué pasa, por tramo y paso:
· Prólogo (`prologo.relato_nico`) y PLANO FIJO de la casa de los abuelos (20 s, no jugable: la casa cerrada, el Nokio apagado en la mesa, la mochila bordó en la silla; dos textos; `desvio_entrada.gd`).
· `mar_surtidor` 18:00: Nico baja del auto con la mochila al hombro; Chiquito NO se le despega de la mochila (`perro.pegado`); doña Irma cruza la ruta («¿Y no vino?» / «Cortamos.»); Sergio («Le gustó la mochila»); armario y chomba (`cosas_nico.mochila_en("armario")`); cargar $ 20 de gasoil a Aníbal. NADA de baúl, de pala ni de preguntas sobre qué trajo.
· `mar_caja` 18:40: cobrar y dar el vuelto; parabrisas opcional; a las 19:10 Sergio pide el número y, si el Nokio sigue apagado, lo hace prender (seis timbres; `datos.nokio_prendio`).
· `mar_tormenta` 19:45: la lista de la tormenta (cartel, balde, lona: primera vista de la tranquerita y la casilla), el rayo y `corriente.parpadear` de 2 s, Sergio explica generador y linterna, la tele con el pronóstico, mate con Sergio (charla opcional: el tajamar, el monte, la leña).
· `mar_ventanilla` 21:15: Sergio enseña la ventanilla con el camionero y se va 21:40; a las 22:00 LLAMA LA MADRE (decisión 1, `madre`: `medias` / `mentira` / `ignoro`; si no atiende, SMS 22:04 con las mismas respuestas; omisión `ignoro`).
· `mar_fijo` 22:50: suena el fijo, «YPN, buenas noches… ¿Hola?», una respiración, cortan (`llamadas`, línea `fijo`; `sustos.anotar("fijo_corta", "real")`); si no atiende, vuelve a sonar a los 90 s y queda para el miércoles. Ningún susto de culpa. 23:30 lista de cierre, mochila al hombro, subir al auto: `cerrar_dia()` con `cierre.martes*` armado según lo hecho.

Cada paso con sus tres escalones contra las trabas (100 s pensamiento, 240 s el mundo empuja, 420 s se resuelve solo) y `TOPES` declarados. Los textos son los del guion, tal cual (los SMS de la madre van sin tildes A PROPÓSITO); cada clave entra con su uso en el mismo commit; ninguna nombra una tecla. `saltar()` sólo llena `datos`. Entregá `recorrido_martes.gd`: un recorrido con ventana, con entrada real (`Input.parse_input_event`) y capturas en los beats. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/dia_martes.gd
- juego/desvio_entrada.gd
- juego/copy/textos.md (secciones «Prólogo» y «Martes», y `cierre.martes*`)
- juego/bandeja_datos.gd (filas del martes y acumulados)
- juego/medicion/dias_dev.gd (bloque del martes)
- juego/pruebas/prueba_martes.gd
- juego/medicion/recorrido_martes.gd

## Aceptación

`prueba_martes`: recorrido feliz de punta a punta; las tres salidas de `madre` más la omisión dejan el valor correcto en `datos.decisiones` y cambian el relato de cierre; el fijo suena y corta (atendido y sin atender); el día cierra y guarda. En ningún texto ni objeto del martes aparece el baúl ni la pala. `prueba_despistado` y `prueba_dias_dev_martes` verdes para los cinco tramos: todos terminan solos, ninguno más de 100 s sin pista, cada acción obligatoria alcanzable. El recorrido con ventana dura de 18 a 20 min en el camino directo y no deja errores de Godot. `copy.py` sin claves faltantes; `gdformat --check` limpio.
