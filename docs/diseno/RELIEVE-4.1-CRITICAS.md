# Relieve 4.1 · críticas a la maqueta en gris
Dos revisores miraron la maqueta (commit 21dd6ea). Nada de esto está aplicado todavía.

## Paisaje (alguien que conoce el sur de Córdoba)

### Veredicto

No está para mostrársela al dueño como respuesta a "desolado y aburrido". El oeste mejoró; enfrente y la estación, que es lo que nombró primero, casi no cambiaron, y la ventana de la caja quedó peor que en la 4.0.3. Miré las cuatro láminas, las capturas de `con/`, `sin/`, `con_niebla/`, `con_cerros/` y `control/`, las dos plantas y `RELIEVE-4.1.md`; no toqué nada.

**1. ¿Dejó de verse desolado?**
- **Al oeste, sí.** Desde el playón ahora hay eucaliptos, un portillo, una huella que sube y un bajo con agua.
- **Desde la caja, no: es un retroceso.** Antes la vidriera tenía maíz, línea de monte, sierra azul y cielo. Ahora es una franja rosada pareja con lunares de árboles hasta el dintel (`tarde_caja`, `atardecer_caja`, `noche_caja`). De noche desaparece la silueta del horizonte.
- **Desde los surtidores mirando enfrente, apenas.** El primer plano es idéntico (banquina, auto, cartel, maíz); sólo cambió el telón, y la sierra azul quedó en una astilla sobre lo de Irma.
- **Al este y al sur, nada.** `tarde_ruta_este` y `tarde_calle_pueblo` son iguales a las de antes.
- **La estación en sí, nada.** No hay un solo volumen nuevo en el playón.
- **El gris engaña.** Bajo la luz de la tarde se lee como arena: el conjunto parece médano, o sea más desierto.

**2. ¿El horizonte tiene planos o es una pared?**
- Es una pared. La loma del Puesto es una cresta de 220 m paralela a la ruta, a distancia constante, con un perfil de una sola joroba y árboles repartidos parejo.
- En planta el relieve es un marco en U que copia el perímetro del mapa.
- Antes había tres planos flojos; ahora hay dos. La prueba de que los planos funcionan es el abra: `tarde_ruta_abra` y `tarde_mirador_oeste` son las mejores imágenes del juego nuevo, porque ahí hay loma cerca, monte al medio y sierra azul al fondo.
- Al atardecer se perdió la mejor imagen del horizonte viejo: el sol cayendo junto a la sierra oscura (`sin/atardecer_playon_morro`).
- Las dos variantes no arreglan nada: los cerros una vez y media más altos empeoran la pared, y la niebla a 0,55 casi no cambia.

**3. ¿Se parecen a la zona?**
- **La escala, sí:** 10 m son lomadas, no montañas de otro lado.
- **La forma, no.** Faldas de 27° a 37° son de médano o de terraplén; la lomada del pie de Comechingones es tendida (5° a 15°) y asimétrica.
- **El monte está al revés.** Allá el lomo va pelado, con pajonal y bochas de granito, y el monte se junta en las cañadas y al pie. Acá está salpicado parejo hasta la cresta.
- **No hay un cerro con identidad.** El morro del oeste no se ve como cerro desde ningún lado: lo tapan el lomo y sus propios árboles, y aparece como un paredón de cajas.
- **El lomo caminable parece un terraplén de ferrocarril:** recto, paralelo a la ruta, con la huella por el filo y una pirca corrida de parapeto.

**4. ¿El arroyo se entiende y dan ganas de bajar?**
- **En el bajo, sí.** Desde el mirador y la bajada es lo más lindo de la maqueta.
- **Como forma, es una acequia.** Una cinta de 3 m al ras, sin lecho ni barranca, casi recta.
- **Enfrente es una raya azul pintada sobre los surcos,** en el rincón más lejano del mapa (80 m).
- **Desde la caja y el playón nada lo anuncia:** falta la galería de árboles que hace leer un arroyo de lejos.
- **La quebrada no se lee:** es una muesca chica, y los dos sauces están justo en su eje.

**5. ¿El sendero se encuentra?**
- Sí, mirando al oeste desde el playón: portillo, eucaliptos y franja clara.
- Pero es una rampa de 49 m en línea recta que muestra su final desde la entrada, se lee de 3 a 4 m de ancho, y arriba no hay nada que marque "ahí hay un lugar".
- El mirador mira para atrás por su propio eje: la estación queda chica, entre la rampa y los eucaliptos, contra un este chato.
- Al atardecer la huella queda azul oscura contra todo naranja.
- La vuelta es una recta de 73 m pegada al alambrado de la ruta, y el circuito en planta es un rectángulo.

**6. ¿Dónde sigue vacío?**
- El playón y la estación.
- El medio del campo de enfrente (z −35 a −76), en 200 m de ancho.
- Todo el este, a los dos lados de la ruta.
- La cara norte del lomo, que es lo nuevo más visible desde la ruta y está pelada.
- La franja entre el lomo y la ruta.
- Lo que se ve por el abra: un plano verde liso.

El orden que propongo: primero la loma del Puesto y el telón, después enfrente y la estación, después el lomo. Los arreglos de forma van abajo, uno por problema.

Archivos: `/private/tmp/madrugada41/relieve/docs/diseno/RELIEVE-4.1.md`, `/private/tmp/madrugada41/relieve/juego/relieve.gd` (tablas `LOMOS`, `CAUCE`, `SUBIDA`, `VUELTA`, `CIERRE_SUR`) y `/private/tmp/madrugada41/relieve/capturas/4.1/relieve/`.

### Problemas y arreglos

**1. Loma del Puesto vista desde la caja y desde los surtidores (con/tarde_caja.png, con/noche_caja.png, con/tarde_playon_enfrente.png; LOMOS.puesto en juego/relieve.gd)**

- Problema: Es una cortina: una cresta de 220 m paralela a la ruta, de 5 a 10 m, con monte encima. Desde el mostrador subtiende unos 4,3° de terreno más los árboles, y el dintel corta cerca de 5,2° (según el documento), así que llena la vidriera y tapa la sierra pintada y el cielo. Se pasó de tres planos flojos a dos. De noche la franja queda más clara que el cielo y borra la silueta de la sierra.
- Arreglo: Partirla en tres lomadas desiguales con un solo cerro. Números de partida: cresta general de 3 a 5 m y pelada; una cumbre única de 9 a 9,5 m entre x 25 y 40, angosta (medio ancho de unos 22 m), que cae en el paño derecho de la vidriera; un portezuelo de 1,5 a 2 m entre x −15 y 0, que cae en el paño de la puerta y deja ver sierra y cielo; otro entre x 65 y 75. Perfil asimétrico: un lado tendido y otro más corto con piedra. Falda sur de 8° a 15°, no de 27°. Descartar la variante de cerros una vez y media más altos.

**2. El telón del cielo (sierra pintada en juego/desvio_luz.gd) contra los cerros de malla**

- Problema: No hay plano intermedio ni se puede hacer con malla: el plano lejano corta a 135 m (190 afuera) y la niebla deja el 13 % a 134 m. Los cerros de malla están todos a la misma distancia (106 a 134 m), y por eso el horizonte no tiene profundidad. La sierra pintada llega sólo a 4,2° al norte, menos que la loma con su monte.
- Arreglo: Repartir los planos entre malla y telón. Las lomadas de malla, bajas, son el plano cercano y medio. En el telón, pintar una segunda fila de lomadas lejanas, más pálidas, entre 1° y 2,5°. Subir la sierra del lado norte a unos 5,5° o 6°, para que asome siempre sobre la cresta rebajada. No se agrega malla ni se toca el plano lejano de la cámara.

**3. Cómo está repartido el monte en las faldas (197 volúmenes «chato» en el Puesto, la Aguada y el morro; con/planta.png)**

- Problema: Los árboles están salpicados parejo por toda la falda y la cresta, como lunares. Eso no es el pie de Comechingones y además es lo que convierte la loma en una franja uniforme: no hay masas ni vacíos, y la línea del horizonte es la de las copas.
- Arreglo: Dar vuelta el patrón. Cresta y media falda peladas (pajonal), con dos o tres afloramientos de granito como volúmenes de 2 a 4 m en la cumbre y en un espolón. El monte, en manchones de 8 a 15 árboles metidos en las cañadas de los portezuelos y al pie, con las copas por debajo de la línea de la cresta. Más o menos el 60 % de la falda queda sin árboles.

**4. El abra del oeste y la Aguada (con/tarde_playon_oeste.png, con/tarde_mirador_oeste.png, con/atardecer_playon_morro.png contra sin/)**

- Problema: El abra tiene 22 m de ancho entre caras de 37°: es una trinchera de ruta, no un abra. La Aguada con su monte tapa la sierra azul que antes se veía desde el playón a la derecha, y el atardecer perdió el sol cayendo junto a la sierra oscura. Detrás del abra se ve un plano verde liso de otro color.
- Arreglo: Abrirla a 50 o 60 m al nivel del piso, con flancos de 10° a 15°. Retirar la nariz sur de la Aguada hacia el norte y la nariz norte del morro hacia el sur, y dejarlas como dos espolones bajos (2 a 3 m) desfasados en x, uno de cada lado, para que la ruta entre entre lomas que se solapan. La parte más alta de la sierra pintada y la puesta del sol quedan en el eje de la ruta. El fondo del abra lo cierra la fila de lomadas pintadas.

**5. Morro del oeste (LOMOS.morro; con/tarde_bajada.png, con/tarde_bajo.png)**

- Problema: El «cerro cerca que se ve» no se ve. Desde el playón lo tapan el lomo (5,5 m a 60 m) y sus árboles; desde el mirador y el bajo lo tapan los álamos y sauces, y aparece como un paredón de cajas apiladas. Gasta altura sin dar una silueta.
- Arreglo: Decidir qué es. Opción A: asumir que es la pared del bajo, bajarlo y sacarle la fila de álamos de adelante, para que se lea una barranca de piedra con monte arriba. Opción B: si tiene que ser el cerro del oeste, concentrar la cumbre en la punta norte (z −8 a 0), con cabeza de piedra, y verificar con los controles del tajamar que no asome; si asoma, volver a la opción A. En los dos casos el cerro protagonista del juego pasa a ser la cumbre del Puesto, que es la que se ve desde la caja.

**6. El lomo caminable: forma (LOMOS.lomo, CIERRE_SUR; con/tarde_subida.png, con/tarde_ruta_abra.png, con/tarde_ruta_oeste.png)**

- Problema: Parece un terraplén: cresta recta de 60 m paralela a la ruta, lomo parejo, caras de 40° a 49° y una pirca corrida de 36 m que hace de parapeto. La cara norte, que es lo nuevo más visible desde el playón y la ruta, está pelada.
- Arreglo: Hacerlo asimétrico dentro de los mismos 28 m. Correr la cresta al sur (z de 4 a 5): la cara norte queda larga y tendida, de 10° a 14°, y la sur es una barranca corta de piedra. Eso además mejora el despeje de la fuga del auto. Ondular la cresta con una silleta a mitad y un cabezo redondeado en la punta oeste. Dejar la pirca sólo en media luna en el mirador y en tramos rotos. Antes de subir, 10 a 12 m llanos bajo los eucaliptos, como lugar de llegada. Poner tres o cuatro manchones de espinillos y piedra en la cara norte, por debajo de las visuales.

**7. La huella al mirador y la vuelta (SUBIDA, VUELTA; con/tarde_portillo.png, con/tarde_mirador.png, con/atardecer_mirador.png)**

- Problema: Se encuentra, pero no invita. Es una rampa recta que muestra su final desde el portillo, se lee de 3 a 4 m de ancho, y arriba no hay hito. El mirador mira para atrás por su propio eje y la estación queda chica entre la rampa y los eucaliptos. Al atardecer la subida, que mira al este, queda azul oscura. La vuelta son 73 m rectos contra el alambrado de la ruta; el circuito es un rectángulo.
- Arreglo: Subir en diagonal por la cara norte en una S (dos tramos de unos 25 m, 8° a 10°), con la huella de 1,2 a 1,5 m. Así recibe luz de costado al atardecer y no se ve el final desde abajo. Llegar al cabezo desde el norte, para que lo último que se abra sea el oeste (abra, sierra, arroyo al pie), y girar para ver la estación en tres cuartos, no por el eje. Un hito arriba, visible desde los surtidores: una bocha grande y un solo árbol (tala o molle de 5 a 6 m) del lado sur de la cuña. La vuelta, a media falda o serpenteando a 6 u 8 m del alambrado. Marco del portillo más liviano.

**8. El arroyo en el bajo (CAUCE entre z −17 y 11,4; con/tarde_bajo.png, con/tarde_bajo_sur.png)**

- Problema: Es lo mejor de la maqueta, pero tiene forma de canal: 3 m de agua al ras del piso, casi recto, sin lecho ni barranca. No se «baja» al agua: el terreno llega llano a la orilla. El bajo tiene 8 m de ancho y no es un lugar donde estar. La alcantarilla queda con el agua al ras de la banquina.
- Arreglo: Agua de 1,2 a 1,8 m dentro de un lecho de piedra y arena de 4 a 5 m, ancha sólo en la olla. Del lado este, una terraza a +0,8 o +1 m con una barranquita de 35° a 45° y una playita de rodados: ese último metro es el que se baja (el terreno ahí no es llano obligado, se puede). Dos meandros de verdad. Para que entren, terminar el lomo 5 m antes (x −78) y llevar el bajo a 12 o 14 m de ancho, como una vega chica.

**9. El arroyo de enfrente y la quebrada (con/tarde_arroyo_enfrente.png, con/tarde_playon_noroeste.png)**

- Problema: Es una cinta azul apoyada sobre los surcos, sin orilla, en el rincón más lejano (x −80 a −86, a unos 80 m del playón). Desde la caja y el playón no se ve ni se anuncia. La quebrada es una muesca de 4 m que no se lee a esa distancia, y los dos sauces están plantados en su eje.
- Arreglo: Anunciarlo con su galería: una hilera sinuosa de álamos (10 a 12 m) y sauces desde la quebrada hasta la alcantarilla, toda al oeste de lo de Irma y lejos del auto, que se lea desde el playón como una línea que cruza el campo. Una franja sin arar de 8 a 10 m a lo largo del cauce, con piedra clara. Más amplitud de meandro. Abrir la quebrada en una V de 40 m o más de ancho a media altura que baje a 2 m o menos, y plantar en los flancos, no en el eje. Evaluar un cauce más cercano sólo si con la galería sigue sin leerse.

**10. El campo de enfrente entre la banquina y el pie de la loma (z −35 a −76), y la franja de la banquina (con/tarde_playon_enfrente.png)**

- Problema: Es lo que el dueño nombró primero y es donde menos se hizo. No hay plano medio: 40 m de lotes llanos iguales a los de hoy. Las matas de la banquina se leen como una fila de piedras alineadas contra el alambrado. Los postes torcidos y el monte ralo del este no aparecen en ninguna captura.
- Arreglo: Crear el plano medio sin tocar el pasillo del auto. Dejar la franja x −34 a 16 baja y clara detrás del coche, para que su silueta oscura siga recortada. A los costados (x mayor que 20 y x menor que −35), dos grupos aislados de dos o tres talas o algarrobos de 6 a 8 m a z de −55 a −65, y un vertical (molino o tanque) a media distancia. Divisiones de lote con alambrado y alguna hilera baja, para que el campo tenga líneas en fuga. Romper la fila de matas en tres o cuatro grupos desiguales con huecos, ninguno en x −17 a −3. Verificar las visuales al auto con `prueba_relieve` y `prueba_acecho`.

**11. La estación y el playón, y todo el este (con/tarde_ruta_este.png, con/tarde_calle_pueblo.png, con/tarde_mirador.png)**

- Problema: «La gasolinera en sí» no recibió un solo volumen: el documento la deja para la etapa de arte, pero entonces el dueño no puede aprobarla en la maqueta. El este es idéntico a la 4.0.3, y es el fondo de la vista principal del mirador: una raya chata.
- Arreglo: Bloquear en volúmenes, para aprobar ahora: un grupo de sombra del lado este o sudeste del shop (tres o cuatro paraísos de 6 a 8 m), fuera de la grilla del perro; canteros bajos en los bordes del playón; y hacia el este una lomada baja (2 a 3 m) o una cortina de árboles lejana, de un solo lado de la ruta, para que el mirador tenga un final. Mirar qué planos de la portada cambian y decidirlo a conciencia: el plano 1 ya cambió con los eucaliptos.

**12. La presentación de la maqueta (lamina.jpg, lamina_variantes.jpg)**

- Problema: El gris bajo la luz de la tarde se ve arena rosada: los cerros parecen médanos y el dueño, que pidió menos desolación, va a juzgar un desierto. Las láminas no muestran el oeste al atardecer desde el mirador ni la vidriera de cerca, que es donde está el problema principal.
- Arreglo: Mantener sólo volúmenes, pero en dos tonos planos (pasto y piedra) en vez de gris, y las masas de monte en un tercero. Agregar a la lámina: la vidriera de la caja ampliada, antes y después; el mirador mirando al oeste al atardecer; los surtidores mirando al lomo. Sacar las dos variantes actuales y reemplazarlas por «loma partida con cumbre» y «con fila pintada en el telón», que es la decisión real.

## Historia y jugabilidad

### Veredicto

La maqueta respeta lo que no se negocia de la historia, pero no está para mostrársela al dueño sin retocar la forma de los cerros: tapan el cielo de la vidriera, el destello del apagón y el plano final «entrega».

Trabajé de solo lectura sobre /private/tmp/madrugada41/relieve (rama t3/4.1-relieve, 21dd6ea), con guiones propios fuera del repo. Todo lo medido son pares con y sin `--sin-relieve`.

**Lo que pasa**
- **Auto gris:** la regla del juego (`inquietud.a_la_vista`) da igual con y sin relieve desde los 17 puestos probados (caja ×5, ventanilla, puerta, playón ×6, portillo, subida, mirador, vuelta), de tarde, de noche y en el apagón. Los píxeles que ocupa coinciden dentro del ruido.
- **Guiñada en el apagón:** mismos píxeles en los puestos donde se ve (32/32, 84/84, 44/44, 16/16).
- **Destello del miércoles:** 390.283 píxeles contra 390.262.
- **Persecución de noche:** en sab_sendero y sab_tajamar, con el ánimo asentado, 20 vistas difieren menos de 0,16 %. La única que se sale, pasarela_al_oeste en sab_sendero (4,66 %), no la revisé. Tajamar, claro y tranquerita no cambian de forma: `fondo.gd` no se tocó y la siembra del pasto conserva sus dados.
- **Portada y finales:** los seis planos y la entrada, con su cámara, difieren 0,05 a 0,43 % (lluvia). Los planos del fondo y la huida componen igual.
- **Despistado:** dos semillas de 10 minutos (campo del oeste, arroyo de enfrente, alcantarilla y bici). Cero salidas del mapa, cero caídas (mínimo −0,06 m), cero vuelos; el cerco desde el lomo lo deja en el playón.
- **Niebla del jueves y apagón:** los cerros se funden como el monte viejo. No encontré corte del plano lejano al pasar de 135 a 190 m.
- **Brillo:** nada quedó más oscuro (luminancia de tarde y atardecer −0 a −4 %; el paseo de noche 0,09 a 0,13 contra 0,13 del playón).
- **Costo:** +8 a +25 llamadas por vista en pares limpios; la caja de tarde +13 a +15; el fondo de noche +0 a +18. Ninguna luz nueva.
- **Batería:** 90 de 90 con relieve y 90 de 90 con `TN_SIN_RELIEVE=1`.

**Lo que no pude cerrar**
- **Tiempos:** la Mac estaba a batería (22 %), así que sólo valen las llamadas. Falta `medir_rendimiento --presupuesto` enchufada, con y sin.
- **Objeto soltado en el lomo:** no logré moverlo en la prueba; qué pasa cuando se apaga el sector «bajo» queda sin verificar.
- **Fuga del auto:** el conteo de píxeles salió con más ruido que señal. Sólo tengo la cuenta geométrica.
- **Calidad Baja:** no la corrí.

Una salvedad de método: la intensidad de la niebla varía entre corridas, así que en el fondo sólo doy por ciertas las diferencias localizadas (bultos sobre el monte), no las de toda la orilla.

Evidencia, guiones y registros en /private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/director: láminas en `pares/`, capturas en `vistas`, `vistas2`, `vistas3` y `vistas4`, guiones `dir_vistas.gd`, `dir_despistado.gd` y `dir_puntual.gd`.

### Problemas y arreglos

**1. ALTA · Vidriera de la caja: loma del Puesto (LOMOS.puesto, nodos x −30, 0 y 30; plantas «norte/chato»)**

- Problema: Desde la caja la loma con su monte tapa todo el cielo del vidrio, que es lo que el jugador mira los cinco días. Medido en la hoja de la puerta (columnas 525 a 600 de capturas/4.1/relieve/{con,sin}/*_caja.png): de tarde la franja de cielo (#cdaa9a) pasa a ladera (#976e5e); de noche las filas 292 a 316 quedan en un solo color liso (#1c6086) donde había cielo con nubes y horizonte (#144f85 a #195d83). El constructor lo anotó de tarde como decisión 6; de noche, que es casi todo el juego, es una pared celeste sin nada. Reproducir: capturas_relieve.gd --solo caja con y sin --sin-relieve, o mirar pares/caja_noches.png y pares/auto_noche_caja_centro.png.
- Arreglo: Abrir un portezuelo frente a la vidriera: bajar los nodos de x −30, 0 y 30 a 2 o 3 m (hoy 7,5, 9 y 10) y dejar los hombros altos fuera del sector de la caja (x ≤ −52 y x ≥ 62, que desde el mostrador ya es 31° al este). No plantar en la cresta entre x −35 y 55. Tope a verificar con la captura: loma más monte ≤ 3° desde (−0,16, 1,6, 3,72), o sea ≤ 5,8 m a 111 m. Si el dueño quiere montaña a la vista, subir la sierra pintada (desvio_luz.gd) hasta unos 5° al norte en vez de levantar malla: no pelea con la niebla ni con el plano lejano.

**2. ALTA · Destello de cielo del apagón (sábado): playón al norte y al noroeste, ventanilla**

- Problema: En cada destello la sierra pintada «queda recortada en negro» (desvio_luz.gd). Con relieve las lomas, que toman el color de la niebla, la tapan: no hay silueta negra sino una banda pálida. Diferencia en el cuadro más claro: 2,9 % desde la ventanilla, 2,8 % playón al noroeste, 2,5 % al oeste, 1,2 % al norte. Reproducir: saltar a sab_sendero/arena, llamar j.clima.destello_de_cielo() y guardar el cuadro más claro de los 30 siguientes desde (0, 1,6, −12)→(20, 8, −106), (−10, 1,6, −15)→(−84, 6, −56) y (1,48, 1,6, −3,3)→(−9, 1,4, −26,8). Ver pares/destello_a.png. No estaba entre los controles de la maqueta.
- Arreglo: El portezuelo del punto anterior más la punta sur de la Aguada más baja (punto siguiente); o subir la sierra pintada para que asome por encima de las lomas. Sumar el destello a los CONTROLES de capturas_relieve.gd.

**3. MEDIA · Plano final «entrega» (plano_final.PLANOS.entrega, cámara en el patrullero): la Aguada**

- Problema: Con la cámara y la puesta del juego, la Aguada con el monte viejo subido a su cresta queda justo detrás de Sergio y Gómez: las cabezas ya no recortan contra el cielo naranja y la sierra pintada sino contra una masa oscura de copas (1,2 a 2,0 % de píxeles distintos). El §11 dice que la puerta de Irma queda limpia, pero ese control se sacó con la cámara de Nico y de tarde, no con fov 56 ni la luz del alba. Reproducir: Ruta.iniciar en sab_final/eleccion, j.ui.instantaneo = false, j.finales._plano("entrega"), capturar j.vista a los 3,5 y 8 s. Ver pares/entrega_zoom.png.
- Arreglo: En el rumbo de 10° a 45° al norte del oeste visto desde MOVIL (−8,5, −7,5): bajar (−118, −54) de 8 a 4 m y (−120, −64) de 11,5 a 8 m, y no subir a la cresta el monte viejo de la franja x −116..−102, z −82..−33 ni plantar «noroeste/chato» sobre la línea del horizonte. Que la Aguada quede pelada y clara detrás de la casa de Irma. Agregar el plano real (y «auto_gris») a los controles.

**4. MEDIA · Morro del oeste al sur de z 20 (LOMOS.morro, nodos de z 24 a 86) visto desde el tajamar**

- Problema: En la persecución (sab_tajamar), desde el pie del paredón (−46,6, 1,6, 50) mirando al oeste y desde la orilla sur (−58, 1,6, 60,5) asoma un bulto pálido sobre el monte, lo más claro del horizonte. Por rumbo y altura es el monte viejo subido al morro: 5,5 m más árboles da unos 10,5 m a 75 m, y la regla relevada era ≤ 0,15 × distancia (7,5 m). El plano decía «si el control lo muestra, se baja la cumbre»: lo muestra (pares/z4_paredon.png, pares/z_paredon_apagon.png). El §11 afirma que de noche los controles quedan iguales, pero se sacaron en vie_sola, no en el apagón.
- Arreglo: Cortar el morro en z ≈ 22: sacar los nodos de z 36, 48, 62 y 86 y bajar el de z 24 a 2 m. El bajo (z −17 a 11) no necesita pared más al sur. Repetir el control en sab_tajamar/arena esperando 12 s a que asiente el ánimo.

**5. MEDIA · Eucaliptos de la gomería (x −31..−21, z 5..9, 11 a 13,4 m) vistos desde el fondo**

- Problema: El jueves con niebla (jue_mochila/paredon) se ven como una masa pálida grande sobre el monte: desde el claro mirando a la estación (1,23 % de píxeles; es la forma más clara del cuadro después del resplandor de la estación), desde el claro al oeste (1,35 %) y desde la entrada del sendero (0,47 %). Es la visual claro → estación, que no debía recibir nada nuevo; están a 10–18 m de lo caminable del fondo. El sábado y el miércoles de noche no se ven (0,01 a 0,02 %); de día sí, como ya anotó el constructor. Ver pares/z4_jue_claro.png y vistas4/{con,sin}/fondo_jue_bajada_*.
- Arreglo: Cortina de paraísos de 6 a 7 m en vez de eucaliptos de 11 a 13 (siguen siendo lo más alto junto al portillo: la gomería mide unos 4 m), o correrla al oeste de x −30. Control nuevo: claro_a_estacion y entrada_al_oeste en jue_mochila/paredon, con y sin.

**6. MEDIA · Paseo «vuelta» (Relieve.VUELTA, nodo (−28, −12,6)) y RELIEVE-4.1.md §3**

- Problema: El documento dice «no espanta al auto gris… todo el paseo se aleja». No es cierto para la vuelta: pasa a 23,7 m de acecho.ENFRENTE (HUYE = 25), con 7,7 m de huella y 108 m² del campo del oeste adentro del radio. El miércoles, el que vuelve del paseo hace arrancar el auto sin haber cruzado la ruta. Reproducir: distancia de la polilínea VUELTA a (−9, −26,78).
- Arreglo: Llevar la vuelta por (−40, −14) → (−34, −13,2) → (−30, −8) → (−24,5, −2,5) → portillo (mínimo 28 m) y sumar a prueba_relieve que todo punto de SUBIDA, BAJADA, ORILLA y VUELTA quede a más de HUYE + 2 m. O decidir que está bien que lo espante y corregir el documento; es decisión de guion.

**7. BAJA · Banquina de enfrente y cruce de doña Irma (matas «enfrente/mata», z −31,5..−27,4)**

- Problema: 18 matas quedaron en la banquina de enfrente, entre el asfalto y el alambrado. Una de 0,58 m en (−20,8, −30,2) está a 0,68 m del cruce de Irma (−21,6, −30,4)→(−21, −28,2), en la boca de la tranquera de la estancia; hay otras dos en (−24,2, −30,5) y (−24,6, −29,3). No tienen cuerpo: Irma y Nico las atraviesan. En gris se leen como piedras de un metro pegadas a la ruta. No tapan el auto (quedan al norte de él). Reproducir: capturas/4.1/relieve/con/planta.json contra Rutinas.IRMA_CRUCE.
- Arreglo: En el filtro `bajo` de _plantar_todo, excluir 1,5 m alrededor de IRMA_CRUCE y la franja x −25..−19 hasta z −36, y empezar las matas recién del alambrado para adentro (z ≤ −32).

**8. BAJA · Alcantarilla (relieve._alcantarilla): cabeceras y guardarraíles**

- Problema: No tienen cuerpo. Corriendo de (−84, −20) a (−84, −14) Nico atraviesa la cabecera sur de hormigón (0,9 m) y frena recién en el muro del alambrado (z −17,06); la norte igual (frena en −31,04). El guardarraíl se cruza de lado a lado. Reproducir: scratchpad/director/dir_despistado.gd, líneas EMBESTIR.
- Arreglo: Un af._muro corto por cabecera y por guardarraíl en el cuerpo de afueras (que ya es transparente para a_la_vista), o bajarlas a un cordón de 0,3 m. Los autos van por z −24,8 y −21,2: no los toca.

**9. BAJA · Visual de la fuga del auto (playón → x −159) y herramientas/relieve_croquis.py**

- Problema: Por cuenta geométrica la fuga se ve, pero con poco margen: la mata de 0,93 m en (−42,9, −7,9) deja unos 0,3 m bajo la visual desde el playón (x −4..−18, z −2..−3) hacia el auto en x −120..−150. El poste norte del portillo (2 m de alto, 0,2 de grueso, en (−18, −2)) y el travesaño a 1,95 m quedan en la visual desde el rincón (−16, −1,8), que es desde donde se lo espanta. Además relieve_croquis.py ya no coincide con relieve.gd (anchos del lomo 10/11/11,5 contra 9/8,6/10,2; «oeste» contra «morro»): con sus tablas esa mata tapa la visual por 15 cm. Las VISUALES protegen cinco rectas, no la zona; el pajonal de la etapa de arte se come ese margen.
- Arreglo: Tratar la fuga como cuña: desde todo punto del playón con z ≤ −1,8 a menos de 25 m del auto hasta x −30..−159, nada plantado ni pasto por encima de la visual menos 0,5 m. Postes del portillo de 1,5 m como los del alambrado y sin travesaño, o correr el portillo a z 1..4. Sincronizar el croquis con relieve.gd o hacer que prueba_relieve compare las tablas.

**10. BAJA · Rincón de los eucaliptos (CIERRE_SUR, tramo (−34, 3)→(−34, 10,6), y troncos sólidos)**

- Problema: Entre el alambrado, el cierre del sur y los ocho troncos con cuerpo queda un bolsillo sin salida al sur de la huella. En bici (semilla 77) Nico quedó 12 s sin poder salir en (−33,5, 5,3). A pie se sale; el rincón de la pirca del mirador (−68,9, 2,3), donde se trabó el caminante de la semilla 4101, también se deja caminando.
- Arreglo: Llevar el alambrado sur por z ≈ 3,5 desde x −20, así los eucaliptos quedan del otro lado y sin cuerpo; o sacarles el cuerpo a esos troncos.

**11. PENDIENTE · Rendimiento en tiempo, objetos en el lomo y «las luces del auto» desde el mirador**

- Problema: (a) Sólo valen las llamadas de dibujo: la Mac estaba a batería y la corrida del constructor ya había salido con código 1 por p95 de tarde_llegada con y sin relieve. (b) El piso del lomo y su red de seguridad viven en el sector «bajo», que sale de la física con Nico a más de 55 m. No pude verificar qué le pasa a un objeto dejado ahí; por lectura de objetos.gd, si despierta sin piso cae y vuelve a su lugar de origen. (c) De noche el auto ocupa unos 39 píxeles desde el mirador y 4 a 16 desde la caja, con y sin relieve: lo que se le prometió al dueño («las luces de un auto parado») no existe, como ya decía la decisión 5.
- Arreglo: (a) Repetir medir_rendimiento.gd --presupuesto enchufada, con y sin, en Alta y en Baja. (b) Sumar una caja llana del campo del oeste a piso_afueras, fuera del sector, y probarlo soltando un objeto en el mirador y yéndose al pueblo. (c) Decírselo al dueño junto con las láminas; es guion, no paisaje.

## Lo que dejó anotado quien armó la maqueta

La maqueta en gris está armada, medida y commiteada en /private/tmp/madrugada41/relieve (rama t3/4.1-relieve, cuatro commits sobre 511b90f, el último 21dd6ea, sin push). Queda prendida de fábrica en la rama; `-- --sin-relieve` (o `TN_SIN_RELIEVE=1` para la batería) deja el mundo de la 4.0.3.

Qué hay: la función de altura (`Relieve.altura`, cero exacto en lo llano), seis paños de terreno, el campo del oeste caminable con su colisión, el lomo con el mirador a 5,5 m, el portillo abierto en el alambrado del playón, el arroyo con agua provisoria de la quebrada al tajamar, la alcantarilla, los límites (pirca, alambrado, piedra) y 333 volúmenes grises en MultiMesh (8 eucaliptos, 6 álamos, 14 sauces, 197 chatos, 108 matas).

Lo que mostraron las capturas, después de tres vueltas de crítica:
- El lomo se nota y se encuentra solo; el mirador rinde de tarde y de noche; el arroyo se lee en el bajo, desde el mirador y desde la ruta.
- Los cerros de fondo se leen como lomas con monte, no como cerros: son 10 m a 106 m (4°) y la niebla de la tarde los lava.
- Tapan lo que no debían: la sierra pintada del cielo y el cielo de la ventana de la caja. El paisaje pasa de «llanura con la sierra azul al fondo» a «hondonada entre lomas con monte». Es la decisión principal para el dueño.
- Enfrente sigue abierto en primer plano (lo pide el auto gris): cambia el fondo, no lo cercano.

En qué me aparté del plano (todo anotado en §11 de docs/diseno/RELIEVE-4.1.md):
- El arroyo entra al tajamar entre los troncos, sin sacar un árbol: con el corredor de 5 m el control mostró que desde el paredón, de noche, cambiaban las masas de árboles. `fondo.gd`, `tajamar.gd` y `persecucion*.gd` quedaron sin tocar.
- Bajé los eucaliptos a 11–13,5 m y los álamos a 8,5–11 m porque asomaban sobre el monte desde el claro y la orilla sur.
- Angosté el lomo del lado de la ruta para que la fuga del auto hasta x −159 pase con 0,69 m (pasaba con 0,17).
- Toqué `prueba_coplanares.gd`: ahora mide la separación donde las caras se pisan, porque el terreno inclinado daba un falso positivo. Da los mismos 33 pares conocidos con y sin relieve.
- Sumé `herramientas/relieve_lamina.py`, dos vistas al presupuesto (`loma_mirador`, `arroyo`), un material compartido entre lotes y terreno en `afueras.gd`, y dos variantes de captura (`--niebla`, `--cerros`).

Rendimiento: medido en Alta con la Mac a batería y en bajo consumo, así que los tiempos sólo valen entre las dos corridas del mismo día. Ningún tope de llamadas se pasa, pero la medición salió con código 1 por tiempo (ver pendientes).

Archivos: juego/relieve.gd, juego/pruebas/prueba_relieve.gd, juego/medicion/capturas_relieve.gd, herramientas/relieve_lamina.py; ganchos en turno.gd, playa.gd, afueras.gd, caserio.gd, animales.gd, inquietud.gd y medir_rendimiento.gd.

Pendientes:
- Decisión del dueño, la principal: las lomas tapan la sierra pintada y el cielo de la ventana de la caja. Opciones: aceptarlo, bajar la loma del Puesto (a unos 6 m deja una franja de cielo y sierra) o subir la sierra en el cielo. `lamina_variantes.jpg` muestra además los cerros una vez y media más altos y la niebla de la tarde a 0,55.
- Decisión: los árboles altos junto a la estación y en el bajo (11–13 m) se ven de día desde el claro y desde la orilla sur del tajamar, y el morro asoma por un hueco desde la orilla sur. No tapan nada del fondo; con 6 m no se verían, pero el bajo deja de ser frondoso.
- Decisión: el arroyo en el monte del fondo quedó entre los troncos sin sacar árboles. La alternativa del plano es terminarlo en un bañado antes del alambrado sur.
- La medición de rendimiento salió con código 1 en las dos corridas por tiempo: `tarde_llegada` pasa el p95 de 12 ms con y sin relieve (13,1 y 13,5 ms) y la entrada a `mie_noche/tapar` dio 50,1 ms con relieve contra 49,2 sin él (tope 50). Hay que repetirla con la Mac enchufada, y falta en Baja y `medir_tirones.gd`.
- Los cerros de fondo no parecen cerros: con las alturas del plano y la niebla no dan más. El atardecer deja la cara este del lomo en sombra azul contra todo lo demás naranja.
- El plano «entrega» gana el lomo en el tercio izquierdo (la puerta de Irma queda limpia) y el plano 1 de la portada gana la copa de los eucaliptos a la derecha. Lo comprobé con la cámara de Nico, no con las cámaras reales de `titulo.gd` y `plano_final.gd`.
- Desde el fondo del playón el lomo tapa la ruta al oeste, como anticipaba el plano. La fuga hasta x −159 pasa con 0,69 m, pero el pasto del flanco puede rozarla.
- Sin hacer, por ser de la etapa de arte: las líneas de Nico contra los límites nuevos, el sonido del arroyo, los palos colgados donde el alambrado cruza el agua, texturas y especies.
- Los PNG de las capturas (110 MB) quedaron en disco sin commitear; sólo commiteé las cuatro láminas JPG y los dos CSV.
- No actualicé el mapa del código del CLAUDE.md del repo con `relieve.gd`, ni `docs/Pruebas.md`.
- El viernes, salir por el portillo con la mochila cuenta como irse (`dia_viernes.gd`, |x| > 17,5): no lo probé.
- El cerco conserva la altura al reubicar a Nico: cae 5 m sobre el playón sin consecuencias; no lo probé con la persecución del sábado en curso.
- No se midió en Windows ni en un equipo modesto.
