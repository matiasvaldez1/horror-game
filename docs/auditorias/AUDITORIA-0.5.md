# Turno Noche · Auditoría jugable de la 0.5

**Contiene spoilers de las tres rutas.** Revisé el proyecto de Godot en `main` (`bbe3131`). No modifiqué código del juego ni regeneré ejecutables. Los scripts de captura y sondeo vivieron en `juego/_aud_*.gd` mientras los usé y ya los borré.

## Veredicto

La 0.5 es la primera versión que se juega como un episodio entero. Tiene relevo, una primera hora con oficio (lista, mate, radio, perro, gomería), la visita, la hora muerta, el regreso, la decisión y dos finales con consecuencia. Los tres problemas graves de la 0.4 están resueltos y verificados: la caja ya no anticipa la venta, el guardado conserva la lista en una instancia nueva y el trapeador da una sola instrucción. La batería de pruebas pasa entera.

Lo que más falta ahora es **duración y contención**. Una partida atenta dura entre 20 y 30 minutos, no los 45 de [PLAN.md](../diseno/PLAN.md). Además, en el tramo de terror el juego todavía le habla al jugador más de lo que debería. Repite objetivos cada 33 segundos entre las 03:12 y las 03:23, el Tab sigue funcionando como lista de objetivos en el clímax y una línea («Podés atenderla») revela quién golpea la chapa antes de que hable la voz. Un par de cosas cruzan la elipsis de las 02:05 sin envejecer una hora: la pava hirviendo y lo que Nico tiene en la mano. Ninguno de estos problemas impide terminar el episodio. Todos le restan terror.

## Puntajes 0.4 → 0.5

La auditoría 0.4 no tenía números. Los puntajes de la 0.4 están **reconstruidos a partir de sus hallazgos** con el mismo criterio que apliqué a la 0.5, sobre 10.

| Área | 0.4 | 0.5 | Por qué |
|---|:-:|:-:|---|
| UX / UI | 6 | 7 | Hay una sola instrucción por herramienta, la lista dice dónde están el contenedor y la pileta, y el teléfono, la lista y el libro se leen bien. Restan los objetivos del Tab y los avisos en el clímax, el «reflejo» mentiroso de la ventanilla y el visor de la caja que marca «30.00». |
| Jugabilidad e interacciones | 6 | 7,5 | Seis tareas, reposición manteniendo E, ritual del mate, radio con dial, perro que juega a la pelota, gomería con persiana y guardado sin pérdidas. Restan los objetos que cruzan la elipsis y la pava que se seca en el clímax. |
| Ambientación y arte | 7 | 8 | La YPN parodia, la góndola con marcas de 2006, los afiches SVG, el clima vivo y la gomería tienen identidad. Restan el poste que parte el primer plano de la portada, el espejo empañado que no se distingue y la campera de Sergio, que se lee verde. |
| Narrativa | 6,5 | 8 | Los finales responden a lo que hiciste (alarma, F-100, abrir o no abrir), el libro de Tito es una pista que se puede perder y «Dale, dejame el termo ahí» funciona. Resta el Tab, que revela a Mariana detrás de la chapa. |
| Terror y ritmo | 5,5 | 6,5 | El hombre vigila y se pega al vidrio, el perro se calla a las 03:29, hay silencio antes de los golpes y relámpago en la visita. Restan la duración total (aproximadamente la mitad del objetivo), una hora muerta que puede durar 90 segundos, los avisos de objetivo y la radio con cumbia en pleno clímax. |
| Sonido (por código y eventos, sin escucha) | 6 | 7 | Tiene lluvia por capas, viento con silbidos, truenos con demora física, pava, radio con cinco estaciones y una frecuencia muerta, y ladridos dirigidos. Restan la mezcla dinámica pendiente de la 0.4, voces y golpes en el mismo bus, y una radio que la historia nunca toca. |
| Rendimiento | 8 | 8,5 | Sostiene 120 FPS con vsync en todas las vistas y sin vsync va de 237 a 790 FPS, con relámpagos sin tirones y una carga de 1,1 a 2,5 s. Restan un tirón de unos 300 ms al primer cuadro y 1.537 llamadas de dibujo en la portada, que en Windows con GPU integrada puede pesar. |
| Bugs y estabilidad | 5,5 | 8 | Los tres críticos de la 0.4 están resueltos, no encontré estados trabados en las rutas y quedan bugs medios de continuidad. |
| Pruebas automáticas | 7 | 8,5 | Hay 15 suites y 4 recorridos en verde. Hay 1 inestable al 2,5 %, con la causa encontrada. |

## Qué comprobé

- **Batería completa, headless.** Corrí `prueba_tareas`, `objetos`, `personas`, `dev` (21 escenas), `ajustes`, `caras`, `gomeria`, `perro`, `mate` y `radio`, todas con 0 fallos. `prueba_clima` dio 0 fallos en 5 corridas sueltas y 1 fallo en 40 corridas en paralelo. Los recorridos `--prueba`, `--historia`, `--historia --alternativa` y `--historia --intermedia` terminaron con 0 errores. Cada uno tarda unos 3 s con `--fixed-fps 30`.
- **Capturas con ventana.** Hice 76 capturas automatizadas: portada (seis planos), relato, relevo, turno, lista, radio, mate, perro, góndolas antes y después de reponer, gomería y libro, tormenta y relámpagos, Mariana, caja, ticket, celular, Rubén, las 03:12 (huellas, espejo, gomería), el hombre en la ventanilla, vigilando y pegado al vidrio, la llamada, los golpes, la entrada y los dos finales. Las 37 más útiles están en [capturas/auditoria-0.5/](../../capturas/auditoria-0.5/).
- **Sondas de lógica.** Guardé a las 02:05 con tareas parciales y retomé en un proceso nuevo. Probé objetos en la mano y la pava hirviendo a través del salto, el clímax sin intervención, la lista sin obligatorias y la radio prendida en el clímax.
- **Medición de rendimiento.** Medí con ventana de 1152 × 648 y vista 3D de 576 × 324, en Apple M4 Pro con pantalla de 120 Hz, con y sin vsync.
- **Lo que no hice.** No escuché el audio con auriculares, no probé en Windows ni hice partidas con personas. Los tiempos de ritmo están estimados a partir de los temporizadores y no de partidas reales.

## Resultados de pruebas

| Suite | Resultado | Duración |
|---|---|---:|
| prueba_tareas | 0 fallos | 22 s |
| prueba_objetos | 0 fallos | 13 s |
| prueba_personas | 0 errores | 8 s |
| prueba_dev | 21 escenas, 0 errores | 11 s |
| prueba_ajustes | 0 fallos | 2 s |
| prueba_caras | 0 fallos | 5 s |
| prueba_gomeria | 0 fallos | 7 s |
| prueba_perro | 0 fallos | 50 s |
| prueba_mate | 0 fallos | 40 s |
| prueba_radio | 0 fallos (avisa «1 resources still in use at exit») | 24 s |
| prueba_clima | 5/5 sueltas; 39/40 en paralelo | 2 s |
| `--prueba` | 0 errores | 2 s |
| `--historia` | 0 errores | 3 s |
| `--historia --alternativa` | 0 errores | 3 s |
| `--historia --intermedia` | 0 errores (avisa de un ObjectDB filtrado al salir) | 3 s |

### Por qué `--alternativa` e `--intermedia` no daban resultado

No es un cuelgue del juego ni un timeout de la prueba. Es un error de comillas en el comando del lote anterior:

```
for a in "--prueba" "--historia" "--historia --alternativa" "--historia --intermedia"; do
  … "./Jugar Turno Noche.command" --headless --fixed-fps 30 -- $a
```

En **zsh**, `$a` sin comillas **no se parte en palabras**. Godot recibió un solo argumento, `"--historia --alternativa"`. [turno.gd](../../juego/turno.gd) busca `"--historia" in OS.get_cmdline_user_args()` y no lo encuentra, así que arranca el **juego normal** en la portada, headless, con `--fixed-fps 30`. Así corre sin tope a unos 330 % de CPU, nunca llama a `quit()` y no imprime ninguna línea `HISTORIA`. Lo confirmé en vivo con `ps`, `lsof` y `sample` sobre el proceso que quedó colgado (PID 83563). Tenía un solo argumento `--historia --intermedia` y el hilo principal estaba en el bucle de física, sin bloqueo. `--prueba` y `--historia` sueltos funcionaban porque son una sola palabra.

**Arreglo:** usar `${=a}` en zsh o un arreglo, por ejemplo `args=(--historia --alternativa); … -- $args`. Corridas a mano con los argumentos separados, las dos rutas pasan en 3 s.

### `prueba_clima` inestable

En 40 corridas (de a 8 en paralelo) falló 1, lo que da **2,5 %**. Falló «trueno lejano». En esa corrida, la vuelta libre de 20 minutos terminó con `relámpagos 15  truenos 14`: un relámpago lejano del final todavía tenía su trueno pendiente, con 8,7 a 23 s de demora. Ese trueno cayó dentro de la ventana en la que la prueba espera exactamente uno, así que contó `antes+2`.

- La prueba no es determinista porque `clima.montar()` hace `azar.randomize()` y sortea `_cambio` y `_proximo` **antes** de que la prueba fije la semilla 412. La prueba reinicia `_proximo` pero no `_cambio`, `meta` ni `t`, y el primer `process_frame` real también avanza el reloj. Bajo carga ese primer cuadro es más largo, por eso falla más en lote.
- **Arreglo en la prueba** ([prueba_clima.gd](../../juego/pruebas/prueba_clima.gd)): vaciar `c._pendientes` antes de «Un relámpago cercano a pedido». Fijar además `c._cambio`, `c.meta`, `c.intensidad` y `c.t = 0` junto con la semilla.

## Qué mejoró desde la 0.4

- **Los tres críticos de la 0.4 están cerrados.**
  - A las 00:48 la caja marca cero, el ticket no tiene área hasta que se imprime y el surtidor dice que todavía no cargó a nadie.
  - Al retomar en un **proceso nuevo** la lista vuelve idéntica: tildes, bolsas, manchas, huecos parciales (3 de 33), papeles, rollo del baño, medición a medias, tapa del contenedor, más la alarma y la pista de la gomería. Comparé el `estado()` guardado con el de la misma instancia y con el de una instancia nueva, y la única diferencia esperada es `madrugada`. A las 03:12 aparecen las huellas, el espejo empañado, la gomería de madrugada y la camioneta. En la duda, el hombre ofrece la F-100.
  - El trapeador da una sola instrucción.
- **Relevo con Sergio.** La [escena](../../capturas/auditoria-0.5/03_relevo_dialogo.png) enseña la E mirándolo. Si Nico no se acerca, Sergio lo llama a los 9 s y cierra la puerta al irse. Enseña los dos golpes, la ventanilla y el fijo antes de que importen.
- **El reloj ya no salta.** `correr_hora` lleva la hora de pantalla a la meta sin saltos. Mariana espera a que Nico tenga las manos libres.
- **El hombre.** [Vigila](../../capturas/auditoria-0.5/15_hombre_ventanilla.png), se reacomoda y se [pega al vidrio](../../capturas/auditoria-0.5/15_hombre_pegado.png). La respuesta neutral funciona como trampa: nadie nombra a la mujer y él dice «la señora».
- **La gomería** es la mejor pista ambiental del juego. El [libro](../../capturas/auditoria-0.5/08_gomeria_libro.png) no se anuncia, se cruza con la F-100 de la duda y aparece en los dos finales. A las 03:12 la [persiana queda a media altura con huellas y una mancha](../../capturas/auditoria-0.5/14_gomeria_0312.png).
- **Dos finales y un caso intermedio** con carteles que resumen tus decisiones. El [diario](../../capturas/auditoria-0.5/19_seguir_carta4.png) de *Seguí trabajando* («Su ex pareja declaró que esa noche ella siguió viaje sola») es el golpe más fuerte del episodio.
- **Mundo.** La estación YPN, la [góndola](../../capturas/auditoria-0.5/07_gondola_llena.png) con marcas cambiadas, los huecos con «FALTA» en la heladera, el almanaque de noviembre de 2006 con el 14 en martes, los afiches nítidos y la [tormenta](../../capturas/auditoria-0.5/09_relampago_1.png) con relámpagos que se ven desde el shop.
- **Rendimiento.** Pese a la góndola y los afiches, todo corre a 120 FPS estables.

## Problemas, por prioridad

Para los saltos uso el panel de desarrollo, **F1**, con las escenas «Cierre», «Monitor», «Ventanilla», «Dos golpes», etc.

### Alta, antes de probar con gente

**1 · El episodio es corto y su hora muerta puede desaparecer.** Ver la sección de [Ritmo](#ritmo). Con las tres obligatorias hechas antes de Mariana, el cierre de las 02:05 llega a los 90 s de etapa (`MINIMO_TAREAS`). El tramo que el plan imagina de 7 minutos, en el que Nico ve el lugar vacío, puede quedar en un minuto y medio.

**2 · El Tab revela que es Mariana quien golpea.** En [episodio.gd](../../juego/episodio.gd), `ronda()` agrega a la etapa `golpes` el texto «Podés **atenderla** o pedirle que espere afuera.» La acción y la cabecera dicen «Escuchar detrás de la chapa» y «Una voz», pero la lista ya dice que es ella.

- *Pasos:* F1 → «Dos golpes» → Tab.
- *Arreglo:* «Podés abrir o esperar.»

En general, después de las 02:05 el Tab funciona como **panel de objetivos**: «Respondé al hombre por la ventanilla», «Mariana va a salir del baño. Escuchá». Eso va contra el principio de la lista como papel del mundo. Propongo que después de las 02:05 Tab muestre la lista de Sergio tal como quedó, con alguna nota del jugador, y nada más.

**3 · Avisos de objetivo en pleno clímax.** `SIN_AVISO` no incluye `partida`, `monitor`, `regresa`, `visita`, `agua`, `termo` ni `llamada`. Cada 33 s se repite, por ejemplo, «Algo se mueve en el estacionamiento. **Acercate al monitor de la caja.**» o «Revisá el monitor junto a la caja. **Con C podés cambiar la alarma.**». Esto último directamente le sopla al jugador la decisión moral. Lo reproduje dejando correr el clímax sin tocar nada desde las 03:12.

- *Pasos:* F1 → «Portazo», esperar 40 s.
- *Arreglo:* sumar esas etapas a `SIN_AVISO` y reemplazar los avisos por estímulos del mundo: el motor, los faros barriendo el shop, el perro, los nudillos que se repiten. Si hace falta una red, que se dispare cuando el jugador está trabado (por ejemplo, 90 s sin mirar el blanco), no por reloj.

**4 · La pava cruza la elipsis hirviendo y se seca en el clímax.** `tarde()` no toca `mate.gd`. Si la pava estaba en el anafe prendido a las 02:05, a las 03:12 sigue igual, como si no hubiera pasado una hora. Unos 3 minutos después salen el chirrido y el aviso «Se secó la pava. Olía a fierro quemado. **Había que apagar el anafe.**», tapando el aviso de la historia. Lo reproduje: a las 03:12 el agua estaba al 96 % y a 100 °C, y en la etapa `monitor` llegó a 0 con `secada = true`.

- *Pasos:* F1 → «Cierre» → llenar la pava, ponerla en el anafe y prenderlo → cerrar las dos puertas → café → esperar en la caja.
- *Arreglo:* en `tarde()`, apagar el anafe y dejar la pava tibia y medio vacía. Mejor todavía: un aviso de Nico a las 03:12 del tipo «Me había quedado dormido con el anafe prendido».

### Media

**5 · Lo que Nico tiene en la mano cruza la hora.** Con el trapeador, una bolsa o la pelota en la mano se puede apretar E en la cafetera, porque `tareas.bloquea()` no bloquea `cafe`. A las 03:12, `nico.inicio()` lo pone detrás de la caja todavía con el objeto. Lo comprobé con el trapeador.

- *Pasos:* F1 → «Cierre», agarrar el trapeador, cerrar y hacer el café.
- *Arreglo:* en la etapa `cierre`, el café exige las manos libres («Primero dejé el trapeador»), o `tarde()` hace `objetos.soltar()` y repone el objeto en su lugar.

**6 · «El vidrio me devolvía mi propio reflejo» con el hombre del otro lado.** En `accion("hombre"/"ventana")` la rama `_` cubre `agua`, `llamada`, `perdida`, `espera`, `alarma` y `golpes`, que son etapas en las que el hombre está pegado a la ventanilla. El prompt dice «Mirar por la ventanilla» y la respuesta lo niega.

- *Pasos:* F1 → «Ventanilla» → atenderlo → mientras busca el agua, E en la ventanilla.
- *Arreglo:* una línea por etapa: «Me miraba sin parpadear.», «No le saqué los ojos de encima mientras sonaba el teléfono.».

**7 · La radio sigue con cumbia en el clímax.** La historia nunca toca la radio. `radio.gd` sólo la baja 8 dB mientras suenan el timbre o la alarma, y al descolgar vuelve entera, debajo de la llamada susurrada de Mariana. Si el jugador la dejó en La Movida, el clímax tiene güiro. La API `interferencia()` está documentada y nadie la usa.

- *Arreglo:* a las 03:12, estática creciente en `partida`; al llegar el hombre, la radio «se pierde» y queda la frecuencia muerta; después de la retirada vuelve AM 740 con la hora oficial. Esto también resuelve el pendiente «alivio después del susto» de [REVISION-TEORIA.md](../diseno/REVISION-TEORIA.md).

**8 · El visor de la caja dice «30.00».** Lo fija `venta()` en [interior.gd](../../juego/interior.gd). El ticket dice «$ 30.000,00» y el diálogo, «$ 30.000,00». Se ve en la [captura del ticket](../../capturas/auditoria-0.5/11_ticket_prompt.png) y en todo el clímax.

- *Arreglo:* «30000.00» o «30.000» con DSEG7.

**9 · Las pistas de las 03:12 no se ven desde donde está Nico.** Es el pendiente de la 0.4. Las [huellas](../../capturas/auditoria-0.5/14_huellas_playon.png) van del playón al baño, del lado de los tanques. Desde la [ventanilla](../../capturas/auditoria-0.5/14_huellas_desde_ventanilla.png), la caja o el monitor no se ven, y con las puertas cerradas Nico no sale.

- *Arreglo:* agregar un rastro en el borde del cuadro de la cámara del CRT o en el umbral del vidrio, porque el monitor es justo lo que el juego te pide mirar.

**10 · El espejo empañado no se distingue.** `#c3cdca` con α 0,5 parece un [espejo limpio](../../capturas/auditoria-0.5/14_espejo.png). Si el baño no se hizo antes de las 02:05, a las 03:12 el espejo sucio se vuelve empañado, se puede frotar y completa la tarea en pleno clímax con «El baño quedó presentable».

- *Arreglo:* vaho con una mano o un trazo de dedo, y que no se pueda limpiar después de las 03:12.

**11 · Sin las tres obligatorias, la hora se congela en 02:04.** Medí 880 s de juego sin hacerlas: el reloj se clavó en 02:04 y la única salida es el aviso de la lista cada 90 s. El gate es intencional, pero el reloj quieto se lee como un juego trabado.

- *Arreglo:* a los 10 minutos, Sergio llama al fijo («¿Hiciste lo de arriba?»), o el cierre llega igual con un comentario en el final.

**12 · Primer cuadro de la portada.** Durante los primeros segundos del plano exterior, un poste negro en primer plano [parte la imagen en dos](../../capturas/auditoria-0.5/00_portada_menu.png). Es lo primero que ve el jugador. Ver también la [mitad del plano](../../capturas/auditoria-0.5/01_plano_0_exterior.png).

- *Arreglo:* correr el punto `desde` del plano o sacar ese poste del encuadre.

**13 · `prueba_clima` inestable (2,5 %)** y **avisos de recursos filtrados al salir** en `--intermedia` («ObjectDB instances leaked», «1 resources still in use») y `prueba_radio`. No afectan al jugador, pero ensucian el lote.

### Baja

- **Celular.** Tiene «Aceptar» y «OK» que hacen lo mismo ([captura](../../capturas/auditoria-0.5/12_celular.png)). Dejaría sólo OK, como un Nokia de 2006.
- **Sergio.** El LEEME dice campera azul de la estación. En pantalla se [lee verde azulada](../../capturas/auditoria-0.5/03_relevo_dialogo.png) y se confunde con la paleta de la ruta.
- **Encuadre de la charla de Sergio.** En la [captura](../../capturas/auditoria-0.5/03_relevo_dialogo.png), el visor de la caja queda cortado en primer plano a la izquierda.
- **Dos luces amarillas lejanas** quedan justo arriba de la cabeza de Mariana en la [charla](../../capturas/auditoria-0.5/10_mariana_dialogo.png). Parecen una aureola.
- **El arranque tiene un tirón de unos 300 ms** en el primer cuadro (compilación). Está tapado por la portada, pero se podría precalentar detrás de un fundido.
- **Advertencias «Loaded resource as image file»** al cargar las caras. Funciona en el export gracias al `include_filter`, pero ensucia cada log.
- Al arrancar la historia el mate se asienta 6 mm. Descarté un vuelco que vi con el reloj acelerado: no se reproduce a velocidad normal.

## Ritmo

Estimación a velocidad normal a partir de los temporizadores de [episodio.gd](../../juego/episodio.gd), con la máquina de escribir a 34 letras/s en el relato y 48 letras/s en los diálogos.

| Tramo | Qué lo regula | Mínimo | Primera partida (estimado) | PLAN.md |
|---|---|---:|---:|---:|
| Relato | 657 letras + pausas ≈ 25 s; sigue con E o a los 12 s | 0:15 | 0:40 | — |
| Relevo con Sergio | 6 líneas + salida a pie | 1:00 | 1:30 | 5 min |
| Turno hasta Mariana | `MINIMO_TURNO` 150 s con 2 tareas, 300 s con 1, 540 s con 0; +40 s de calma por tarea; manos libres | 2:30 | 5–7 min | 8 min |
| Visita de Mariana | Diálogo, surtidor (4 s), pico, patente, caja, ticket y alarma | 2:00 | 3–4 min | 6 min |
| Descanso y Rubén | Estacionar + 25 s + charla | 0:45 | 1:15 | (incl.) |
| Tareas hasta el cierre | `MINIMO_TAREAS` 90 s con las obligatorias hechas; sin ellas, nunca | 1:30 | 4–8 min | 7 min |
| Cierre, café y elipsis | Dos puertas + café + 6,5 s | 0:40 | 1:00 | (incl.) |
| 03:12 → decisión | Monitor, regreso, termo, llamada (24 s), duda, 03:29, alarma (3 s), golpes | 3:00 | 5–7 min | 14 min |
| Desenlace y carteles | Refugio y ayuda (Mariana llama sola a los 55 s), planilla, 2–5 carteles de 6 s y diario de 12 s | 1:00 | 2–3 min | 5 min |
| **Total** | | **≈ 13 min** | **≈ 23–32 min** | **45 min** |

- El objetivo es **45 minutos** ([PLAN.md](../diseno/PLAN.md), entre 40 y 55 con exploración). La 0.4 lo citaba como meta. La 0.5 llega a la mitad o a dos tercios.
- Lo más comprimido es lo que más importa para el terror: la **hora muerta** y el **clímax**. Entre la entrada del Renault a las 03:17 y los golpes de las 03:30 pasan unos 4 minutos reales. En la llamada, la espera de 24 s es justa. La de 3 s entre 03:29 y la alarma no deja escuchar el silencio que acaba de construir el perro.
- **Propuesta:**
  - Subir `MINIMO_TAREAS` a 240–300 s.
  - Sumar una o dos situaciones cotidianas en la hora muerta: un camión que pide gasoil por ventanilla antes de las 03:12, para enseñar la ventanilla con alguien inofensivo, y un llamado equivocado al fijo.
  - Darle 8–10 s a la espera de las 03:29.
  - Medir con telemetría real, que es el pendiente número 1 de [REVISION-TEORIA.md](../diseno/REVISION-TEORIA.md) y sigue sin hacerse. El panel no exporta tiempos por etapa.

## Narrativa y terror

- **El arco funciona.** Sergio dice «fijate bien quién es» y «ni conocidos», Rubén enseña los dos golpes, Mariana pide el favor y el hombre usa el favor. Los dos golpes cambian de sentido tres veces: Rubén, Mariana y «así golpeaba él cuando volvía de trabajar». Es el mejor motivo del guion y está bien sembrado.
- **La pista de la gomería** es exactamente lo que pedía la 0.4: se puede perder, no se anuncia, cambia una opción de diálogo y reaparece en el final. Haría una pista parecida para la alarma, por ejemplo que el celular muestre la alarma en la pantalla de bloqueo cuando el hombre lo ve por el vidrio.
- **«Dale, dejame el termo ahí» y la «señora».** Es una trampa muy buena para quien presta atención. Hoy sólo se dice una vez, por aviso de HUD. Le daría voz o subtítulo propio, porque es el instante en que el jugador cuidadoso entiende que el hombre miente.
- **Qué asusta y qué no.** Asustan el hombre que vigila y ladea la cabeza, el perro que se calla de golpe, el relámpago que lo muestra y el diario. Le quitan fuerza los avisos de objetivo, el Tab y la radio sin reacción, porque devuelven el control de la información al juego. El terror de lo cotidiano necesita que el jugador *dude*, y hoy la interfaz le resuelve las dudas. Eso es lo que más pesa en la nota de Terror.
- **Posibles contradicciones de guion.**
  - En la llamada, Nico pregunta «¿Cómo hizo para llevarse el auto?» antes de que Mariana diga que el auto se lo llevó él. Se infiere porque Nico vio irse al Renault, pero «¿Y el auto?» sería más honesto.
  - En *Amanecer* cuando Nico llamó pero no abrió, los carteles dicen «La encontraron sentada contra la chapa del baño». Funciona, pero conviene una prueba que recorra todas las combinaciones de cartas: `abrio` × `pidio` × `encaro`/`callado`/`conto`. Hoy hay 3 rutas y unas 12 combinaciones.
- **El hombre se ve «demasiado normal»** (punto 11 de la teoría). Mejoró con la mirada, pero de cerca en la ventanilla sigue siendo un señor barbudo con campera. Una segunda textura de cara para la visita, con ojos un poco más juntos o una sombra que no coincide con la luz, haría mucho.

## Sonido

Evalué por código y por eventos, sin escuchar.

- **Bien:**
  - Lluvia en tres capas que sigue a `intensidad`.
  - Viento que se oye tapado adentro.
  - Silbidos de rejilla y depósito con ráfagas fuertes.
  - Chapas que golpetean.
  - Trueno con demora real según la distancia (0,7–3,2 s cerca, 8,7–23 s lejos).
  - `silencio(9)` antes de los golpes.
  - Ladrido dirigido y perro que se calla.
  - Compresor que se corta a las 03:29.
  - Pava con hervor, borbotones, silbido y chirrido.
  - Radio con desintonía y estática.
- **Pendiente desde la 0.4:**
  - Voces y golpes comparten el bus «Efectos». Las voces van a −19 dB sin bus propio.
  - Ninguna capa de tensión se apaga antes de cada pico: `CLIMA` asigna una capa a casi todas las etapas desde `partida` hasta `fin`.
  - La lluvia no baja al atender el fijo.
  - La radio, ver el punto 7.
- **Sugerencia:**
  - Un bus «Voces» y otro «Música».
  - Bajar la lluvia −6 dB mientras el tubo está en la oreja.
  - Dos segundos sin capa antes de `golpes` y de `duda`.

## Rendimiento

Godot 4.6.3 Compatibility, Apple M4 Pro, ventana de 1152 × 648, vista 3D de 576 × 324. Medí 6 s por vista tras 1,5 s de asentado. El tiempo de cuadro es el intervalo entre `process_frame`.

| Vista | Con vsync (120 Hz): FPS · p95 · máx. | Sin vsync: FPS · p95 · máx. | Llamadas de dibujo |
|---|---|---|---:|
| Portada | 120 · 14,5 ms · 15,0 ms | 237 · 4,8 ms · 6,7 ms | 1.537 |
| Shop, caja | 120 · 13,2 ms · 15,7 ms | 386 · 3,5 ms · 7,1 ms | 573–774 |
| Góndolas | 120 · 13,3 ms · 14,8 ms | 499 · 3,2 ms · 7,5 ms | 701 |
| Pasillo de góndolas | 120 · 13,4 ms · 14,9 ms | 445 · 3,7 ms · 7,6 ms | 354–707 |
| Gomería abierta | 120 · 14,7 ms · 18,5 ms | 794 · 2,4 ms · 7,6 ms | 133 |
| Playón con lluvia | 120 · 14,4 ms · 15,1 ms | 755 · 2,5 ms · 6,4 ms | 122 |
| Playón con tormenta | 120 · 14,7 ms · 17,0 ms | 660 · 2,7 ms · 6,7 ms | 169 |
| Playón con el perro | 120 · 14,7 ms · 16,3 ms | 284 · 4,6 ms · 9,6 ms | 1.202 |

- **Relámpagos.** El peor cuadro en el segundo posterior a cada uno de 10 fogonazos fue de 14,2–15,4 ms con vsync y de 3,8–7,4 ms sin vsync. **No hay tirón:** el calentamiento de `_calentar` funciona.
- **Perro.** No vi picos de pathfinding. La vista con el perro y el shop de fondo sube a 1.200 llamadas de dibujo, pero el cuadro no pasa de 9,6 ms sin vsync.
- **Carga.** Desde el cambio de escena hasta el primer cuadro: **1,5–2,5 s** en frío, con los afiches SVG incluidos, y 1,1 s en una recarga. Los primeros 120 cuadros tienen un pico de **~300 ms** (compilación de sombreadores) tapado por la portada.
- **Riesgo.** La portada tiene 1.537 llamadas de dibujo porque ve la estación entera. En Windows con GPU integrada y el motor Compatibility, conviene medir antes de publicar. Si cae, la solución es fusionar en mallas estáticas los productos de la góndola y los surtidores. En esta revisión tampoco se exportó.

## Plan recomendado para la 0.6

1. **Contención de información en el clímax** (problemas 2, 3, 6 y 7):
   - Sacar de `SIN_AVISO` todo lo posterior a las 02:05.
   - Hacer que Tab muestre la lista vieja.
   - Corregir «atenderla».
   - Darle una línea al vidrio por etapa.
   - Conectar la radio a la historia: estática a las 03:12 y vuelta a AM 740 en la retirada.
2. **La elipsis también envejece las cosas** (problemas 4, 5 y 10):
   - En `tarde()`, apagar el anafe y enfriar la pava.
   - Soltar y reponer lo que tenga Nico en la mano.
   - Fijar el espejo empañado.
   - Probar las tres cosas en `prueba_historia`.
3. **Ritmo:**
   - `MINIMO_TAREAS` a 240–300 s.
   - Un cliente inofensivo por ventanilla entre las 02:05 y las 03:12.
   - Una llamada de Sergio si la lista se traba.
   - 8–10 s de espera a las 03:29.
   - Telemetría por etapa en CSV desde el panel F1.
4. **Pistas visibles desde adentro**: el barro en el monitor CRT o en el umbral (problema 9).
5. **Pruebas:**
   - Arreglar la semilla y `_pendientes` en `prueba_clima`.
   - Una prueba combinatoria de carteles de final.
   - Corregir el lote con `${=a}`.
6. **Pulido:** visor «30.000», poste de la portada, celular sin «Aceptar», color de Sergio.
7. **Prueba a ciegas con tres personas**, con la consigna de la 0.4 más dos preguntas:
   - ¿En qué momento sentiste que tenías que decidir solo, sin ayuda de la pantalla?
   - ¿Notaste que el hombre dijo «la señora»?

## Capturas

Todas en [capturas/auditoria-0.5/](../../capturas/auditoria-0.5/). Las más útiles:

- [Portada, primer cuadro con el poste](../../capturas/auditoria-0.5/00_portada_menu.png) · [Plano de Nico](../../capturas/auditoria-0.5/01_plano_2_nico.png) · [Relato](../../capturas/auditoria-0.5/02_intro_b.png)
- [Relevo](../../capturas/auditoria-0.5/03_relevo_dialogo.png) · [Lista](../../capturas/auditoria-0.5/04_lista.png) · [Radio](../../capturas/auditoria-0.5/05_radio.png) · [Chiquito](../../capturas/auditoria-0.5/06_perro_b.png)
- [Góndola vacía](../../capturas/auditoria-0.5/07_gondola_vacia.png) · [Góndola llena](../../capturas/auditoria-0.5/07_gondola_llena.png) · [Heladera con «FALTA»](../../capturas/auditoria-0.5/07_heladeras.png)
- [Gomería](../../capturas/auditoria-0.5/08_gomeria_adentro.png) · [Libro de Tito](../../capturas/auditoria-0.5/08_gomeria_libro.png) · [Tormenta](../../capturas/auditoria-0.5/09_tormenta.png) · [Relámpago](../../capturas/auditoria-0.5/09_relampago_1.png)
- [Mariana](../../capturas/auditoria-0.5/10_mariana_dialogo.png) · [Caja y patente](../../capturas/auditoria-0.5/11_caja_patente.png) · [Visor «30.00»](../../capturas/auditoria-0.5/11_ticket_prompt.png) · [Celular](../../capturas/auditoria-0.5/12_celular.png) · [Rubén](../../capturas/auditoria-0.5/13_ruben.png)
- [Huellas](../../capturas/auditoria-0.5/14_huellas_playon.png) · [Desde la ventanilla no se ven](../../capturas/auditoria-0.5/14_huellas_desde_ventanilla.png) · [Espejo](../../capturas/auditoria-0.5/14_espejo.png) · [Gomería a las 03:12](../../capturas/auditoria-0.5/14_gomeria_0312.png)
- [El hombre en la ventanilla](../../capturas/auditoria-0.5/15_hombre_ventanilla.png) · [Pegado al vidrio](../../capturas/auditoria-0.5/15_hombre_pegado.png) · [Llamada](../../capturas/auditoria-0.5/16_llamada_dialogo.png) · [Una voz](../../capturas/auditoria-0.5/17_golpes_voz.png) · [La puerta](../../capturas/auditoria-0.5/17_entrada.png)
- [Planilla](../../capturas/auditoria-0.5/18_planilla.png) · [Cartel 03:41](../../capturas/auditoria-0.5/18_amanecer_carta1.png) · [Amanecer](../../capturas/auditoria-0.5/18_amanecer_final.png) · [Diario](../../capturas/auditoria-0.5/19_seguir_carta4.png) · [Seguí trabajando](../../capturas/auditoria-0.5/19_seguir_final.png)
