# Pendientes de la 4.0 «Ahora no»

Lo que quedó sin hacer o sin comprobar después de la ronda de correcciones de los cuatro revisores (despistado, historia, código, visual y rendimiento). Contiene spoilers. Lo arreglado en esa ronda figura al final, para que no se vuelva a abrir.

Ninguna persona jugó estas correcciones con la pantalla adelante. Todo lo visual se miró en capturas del viewport del juego, tomadas con guiones, y todo lo medido se midió en la Mac M4 Pro.

## Decisiones para el dueño

- **El martes del que no sabe qué hacer dura unos 75 minutos.** Los revisores midieron entre 71 y 78 minutos de martes con jugadores automáticos que no tocan nada útil. Ninguno se trabó. Cada paso cumple los tres escalones del brief del martes: a los 100 s piensa Nico, a los 240 s empuja el mundo y a los 420 s se resuelve solo. Nueve pasos de 420 s suman eso. El objetivo de 18 a 20 minutos del técnico (§2) es para el recorrido directo, que dio 18,1 minutos. No se tocó porque bajar los topes contradice el brief. Si se quiere acortar, alcanza con bajar en `dia_martes.gd` los `TOPES` de 420 a 240 y `EMPUJON` a 150.
- **En 21:9 y en 16:10 la imagen queda en 16:9, con barras.** Lo hace `project.godot` (`stretch canvas_items` + `aspect keep`). No hay HUD corrido ni cortado en ninguna proporción. Si se acepta así, falta anotarlo en `docs/README.md`. Si no, 21:9 no está soportado.
- **Lo que queda de la trama vieja y no se ve en la campaña:** la F-100 estacionada de `tareas.gd` con su zona `ut_camioneta`, la F-100 que pasa dos veces en `inquietud.gd` (la inquietud no dispara en la 4.0) y la cantera como lugar del pueblo (el corral, los camiones). Las pistas que sí se veían ya se reescribieron (ver abajo). Borrarlas es una limpieza aparte.

## Historia y juego

- **El jugador eficiente queda corto en el miércoles y el viernes.** Con el autómata que contesta apenas termina la letra, el miércoles dura 8,7 minutos (objetivo 18 a 20) y el viernes, 10,7 (objetivo 14 a 16). Solo el recorrido del martes simula las pausas de una persona. Falta que una persona haga el camino directo de esos dos días y lo cronometre.
- **Julián en el plano del claro** («No la toques», «¡Policía! ¿Quién anda?») usa la pose `agachada` del rig genérico y parece sentado en el aire. Julián no tiene poses propias.
- **El letrero VENTANILLA** ahora está pintado del lado del playón. Ya recibe la luz y en el apagón no brilla. De noche, desde afuera, se lee oscuro contra el salón iluminado. Falta que alguien diga si se entiende.
- **La línea que se repite en el tajamar.** Julián vuelve a decir «No hay por dónde, Nico. Ya está.» a los 62 s, cuando da la vuelta al paredón. Así nadie pasa más de 100 s sin oír nada. El caso que encontró el revisor (semilla 22, contra la esquina NE del cerco) no se repitió con su guion de QA, que no está en el repositorio. `prueba_despistado` sigue en verde con los tres jugadores que entran por salto.

## Rendimiento

- **El monitor de la caja todavía produce un pico a la tarde.** Antes, el pico ocurría 6 veces por segundo y llegaba a 2.190 llamadas de dibujo contra una mediana de 1.070. Ahora ocurre 3 veces por segundo, solo con el monitor en cuadro, y llega a unas 1.845. Las cámaras de seguridad ven hasta 40 m, no dibujan el interior del depósito, del baño ni de la gomería y no tienen sombras de focos. Lo que queda es la sombra del sol de su propia vista, que Compatibility vuelve a dibujar en cada refresco. Godot no permite apagarla para una sola vista. Si en un equipo modesto se nota el tirón, habría que congelar la imagen de la tarde o bajar a 2 cuadros por segundo.
- **La medición del equipo se hace de noche y nunca ve el sol.** El banco se mide con el mundo de la portada: 850 llamadas y 4,1 ms. La tarde del martes cuesta entre un 35 y un 40 % más. Un equipo que pasa justo el banco queda en unos 16 a 17 ms al empezar cada día. La sombra del sol, que es la diferencia entre Alta y Media, tampoco entra en el banco. El comentario de `BANCO` en `equipo.gd` todavía habla de 1.200 llamadas.
- **`medir_rendimiento.gd --larga` no prueba la 4.0.** Pasa 45 minutos quieto en `mar_surtidor/llegada`, porque la historia espera al jugador. No cruza un cambio de día, la persecución ni el apagón. El recorrido de fugas del revisor (cuatro vueltas por las 81 entradas) dio estable, pero no está en el repositorio.
- **Tirones de compilación que siguen:** `mie_noche/tapar` (31 a 34 ms), `sab_final/huida` (28 ms), `mie_perro/tranquera` (25 ms en Alta; 54 ms una vez de cada nueve con el equipo modesto simulado) y `jue_noticia/tele` (25 ms). Todos quedan por debajo del tope de 50 en estas corridas. En una placa que compile más lento pueden pasarlo.
- **Un cuadro de 45,8 ms en la vista `tajamar`** (tope 40) apareció en una de tres corridas en Alta, 1,5 s después de entrar y sin ningún cambio en la escena. Las otras dos dieron 18,2 y 18,6 ms. No se encontró la causa.
- **Lo que no se midió:** Windows, una placa modesta real, la resolución dinámica en vivo y el audio real. Todas las corridas usaron `--audio-driver Dummy`.

## Lo que se arregló en esta ronda

| Hallazgo | Desenlace | Prueba |
|---|---|---|
| Julián quieto en el rincón del frente este con los agarres gastados | Los dos pasos que guarda de distancia cuentan para «encima»: desde `abre` lo desaloja | `prueba_persecucion` (rincón) |
| Charlas con opciones fuera del miércoles sin tope | `dias.CHARLA_TOPE` (60 s): se cierran sin elegir por Nico y el paso sigue | `prueba_viernes` (sin contestar) |
| Cierre del viernes «Sin abrir.» después de asomarse | `cierre.viernes_empezados`: «Empecé a leer. No terminé.» | `prueba_viernes` (asomarse) |
| Cierre del miércoles «No miré.» después de ver la pala o agarrarla | `cierre.miercoles_vio_pala` y `cierre.miercoles_pala_mano` | `prueba_miercoles` (tapar) |
| La decisión 5 da ENFRENTA por omisión | Sin bajar al tajamar cae en `sin_mirar`; el cierre dice que lo tuvo en la mano | `prueba_jueves` |
| La Línea 144 se pisaba con el pie de la versión con letra grande | El pie sube lo que ocupa la ayuda (`pantallas.despejar_pie`) | `prueba_finales` (cuatro letras) |
| SMS de Diego en el mate | Borrado con su clave | `prueba_mate` (avisos con demora) |
| Sobre del viernes con «ELVIRA» | `viernes.sobre_tapa`: «FOTO COLOR» | `prueba_viernes` (sobre) |
| La pieza de la captura se perdía cuando Camila aparecía en la captura | Se pide después de `capturar()`; un silencio del campo ya empezado no la olvida, y lo que tarda alguien en hablar no la vence | `prueba_musica_persecucion` (captura del quieto) |
| El haz de Julián se veía como un tubo | Sombreador `Linterna.HAZ`: solo la cara de atrás, se pierde hacia la punta y desaparece de cerca | `prueba_linterna`, capturas |
| Carteles 3D brillando en el apagón y el corte | `g.label` recibe la luz. Siguen siendo luz propia los dígitos de siete segmentos, el neón, las pantallas y el visor de la caja | `prueba_corriente` |
| Monitor sin corriente con «CAM 02» y LED prendidos | Se apagan con la pantalla, junto con el visor de la caja | `prueba_corriente` |
| Tarjetas de ENTREGARSE corridas a la derecha | El corte de renglón va antes que el tamaño (`update_minimum_size`) | `prueba_finales` |
| VENTANILLA hacia adentro y aplique sobre el esténcil | El cartel mira al playón y el aplique sube 7 cm | `prueba_coplanares`, capturas |
| Camioneta, F-100 y cantera de la trama vieja | Remisero, ciclista, Tito, libro y almanaque de la gomería, huellas y hoja de la miel reescritos sin la camioneta | `prueba_gomeria` |
| Chiquito perdido (diario, pintada y afiches) | El afiche del shop y el del farol pasan a ser de changas; cambian el clasificado y la pintada («VAMOS LA T») | |
| La de la FM se llamaba Marta | Ahora se llama Norma; llamó desde el kiosco de la Elvira | |
| El aullido como contenido muerto | Borrados el tipo, los dos WAV, el rótulo y la ganancia | `prueba_paisaje_sonoro` |
| Título de la ventana | «MADRUGADA — Ahora no» | |
| `sab_apagon/cruza` sobre el tope de etapa | La lente, el halo y el haz de Julián compilaban 13 ms cada uno; la carga del sábado los dibuja de lejos en los ánimos con foco. Peor etapa de Alta: de 40 a 53 ms pasó a 31 ms | `correcciones_alta.csv` |
| Clasificación de placas por nombre | APU de AMD (760M, 780M, HD con D/G) e Intel Arc integrada como integradas; Arc A/B y Radeon HD como dedicadas | `prueba_equipo` |
| `medir_linterna.gd` en Alta salía con 1 | Recorre los ánimos del día detrás de la placa, como el juego: 0 excedidos | `linterna_alta.csv` |
| Etapas medidas con la ventana sin dibujar | Una etapa en la que no se dibujaron 10 cuadros invalida la corrida | |
| Recorridos colgados al perder el foco | Se despausan en cada cuadro | |
| Panel F1 con el Nokio abierto en el día siguiente | El salto cierra el Nokio y los papeles | |
| Impulso de Jolt a un objeto fuera del árbol | `_despejar_aristas` saltea lo que no está en el árbol (no se reprodujo) | |
| Tres `.gd.uid` sin seguir | Agregados | |

Medición final: `medir_rendimiento.gd --presupuesto` salió con 0 en Alta ([correcciones_alta.csv](correcciones_alta.csv)) y en Baja ([correcciones_baja.csv](correcciones_baja.csv)), en la M4 Pro, enchufada y sin otras ventanas de Godot.
