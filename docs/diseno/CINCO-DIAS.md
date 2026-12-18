# Cinco días · guion de la campaña nueva (4.0)

Guion completo y jugable de la campaña que reemplaza a «El Desvío». Contiene **todos los spoilers**. Manda sobre `NICO.md` y `GUION-3.0.md`, que quedan como históricos de la 3.0: si algo de esos dos documentos contradice lo que dice acá (Nico no es culpable, nadie muere, Rocío, el Ruso, Beto), vale este. La biblia de personajes de la 4.0 es la sección «Quién es quién» de este archivo, hasta que `NICO.md` se reescriba con ella.

Los textos del juego están escritos como quedarían, en el formato de `juego/copy/textos.md` (clave entre comillas invertidas, sola en una línea; texto debajo; `>` son notas). Las claves son propuestas. Ningún texto escribe una letra de control: los prompts llevan sólo el verbo y la tecla la arma `hud.tecla()`.

Todo lo que acá figura como «decisión del dueño» viene dado y no se discute en este documento. Lo demás lo decidí yo y está marcado **(guion)** cuando conviene que alguien lo confirme.

## 1. Título y aviso

### Título de la campaña

| Opción | Por qué | Contra |
|---|---|---|
| **«Ahora no»** (recomendada) | Es lo que dice Nico cada vez que esquiva: los mensajes sin abrir, la mochila, la madre. El jugador lo lee veinte veces como cansancio. El viernes, si abre el hilo, descubre que la frase es de ella («Ahora no, Nico. Dame tiempo.») y que él se la apropió. El título cambia de sentido sin cambiar una letra. No adelanta nada. | Suena menos a «terror» en una vidriera. Se compensa con la marca: **MADRUGADA · Ahora no**. |
| «El tajamar» | El lugar donde termina todo y donde se sacó la foto. Sobrio, de género, fácil de recordar. | Promete un lugar y no un conflicto. |
| «Sin leer» | Los mensajes de Cami sin abrir; lo que el jugador tampoco quiso leer. | Más frío, y se confunde con un estado de interfaz. |

Claves: `menu.episodio` = «Ahora no»; `portada.lugar` y `prologo.lugar` = «Ruta Nacional 8, km 662  ·  El Tala, Córdoba» (no cambian); `final.gracias` se borra (ver finales: no se agradece nada después de esta historia; la pantalla final termina en los créditos sin frase).

### Aviso de contenido

Va antes del menú, **siempre que se empieza una partida nueva** (no depende de `ajustes.valores.calibrado`: quien jugó la 3.0 tiene que verlo igual). No revela quién hace qué.

```text
`portada.aviso`
Esta historia trata sobre violencia de género y sobre un femicidio.

Hay acoso, amenazas escritas, una persona desaparecida y violencia física.
El crimen no se muestra. Tampoco se suaviza.

Hay oscuridad, destellos de luz y sonidos repentinos.

Si hoy no es el día, cerrá el juego. Va a seguir acá.

`portada.aviso_seguir`
Empezar

`portada.aviso_salir`
Hoy no
```

Fuera de la ficción, en Pausa y en Créditos (texto actual, no de 2006; se localiza por país):

```text
`ayuda.linea`
Si vos o alguien cercano vive violencia de género: en Argentina, la Línea 144 atiende gratis las 24 horas. Ante una emergencia, 911.
```

## 2. Dónde y cuándo

### Geografía: El Tala se queda donde está

**Decisión (guion): El Tala sigue en la Ruta Nacional 8, km 662, sur de Córdoba, entre Sampacho y Achiras.** No se muda a Paravachasca ni a Calamuchita. Lo que se hace es **arrimarle la sierra**: sumar al pueblo que ya existe las cuatro cosas de la referencia que la historia necesita.

Por qué quedarse:

- Mudarlo obliga a rehacer lo que la 3.0 acaba de pagar: tótem y mojón (`playa.gd:566-569`), `cartel.ruta_km`, `mapa.km`, el club «Km 662», `herramientas/carteles.py`, la radio, el diario, la característica 0358, el destacamento que depende de Sampacho y unas 150 claves de Pueblo y Entorno que nombran Río Cuarto, Sampacho o Achiras. Nada de eso mejora la historia.
- La historia necesita un pueblo **de paso sobre una ruta larga que viene de Buenos Aires**. Julián encuentra a Nico llamando una por una a las estaciones de la 8 pasando Río Cuarto. En un valle turístico con veinte estaciones y gente de afuera todo el año, un porteño nuevo no llama la atención y un forastero que pregunta tampoco. En El Tala, sí.
- Las sierras ya están (Comechingones al norte y noroeste, `desvio_luz.gd:59-73`) y Achiras, a veinte kilómetros, es pie de sierra. La niebla que baja de la sierra a la noche es creíble ahí.

Qué se toma de la referencia (Alta Gracia, Calamuchita) y cómo entra con el menor trabajo:

| De la referencia | En El Tala | Trabajo |
|---|---|---|
| Tajamar | **La laguna pasa a ser el tajamar.** Mismo espejo de agua (`laguna.gd`, centro 84,162), con el borde norte rehecho como **paredón de piedra con compuerta** y el muelle convertido en la pasarela de la compuerta. Lo levantó la estancia vieja para regar; el pueblo lo usa de balneario en verano. En noviembre está bajo: se ve el barro al pie del paredón. | Rebautizar, paredón, sacar la pesca de la trama (queda como actividad suelta o se va). |
| Sendero | **Nuevo.** Sale de la tranquerita detrás del depósito (junto a la casilla del generador), cruza en diagonal el monte del oeste y baja a la punta oeste del paredón. Unos 150 m. A los 95 m, veinte pasos a la izquierda del sendero, pasando un tala caído, está **el claro**. | La pieza de mundo más grande de la 4.0. Es la misma arena para el miércoles (perro), el jueves (tajamar), y el sábado (clímax): se construye una vez y el jugador la aprende dos veces antes de correrla a oscuras. |
| Reloj | **Reloj de la plaza**: una columna con reloj de cuatro caras frente a la capilla, parado desde hace años. Se ve desde la casa de los abuelos. | Un hito chico en un lote de `afueras`. Marca las 8 y pico y nadie lo comenta: no significa nada, y si el jugador le encuentra sentido es cosa suya. |
| Estancia jesuítica | Los dos ranchos «de estancia» de enfrente (`afueras._estancia`) pasan a ser lo que queda del **Puesto del Tala**: un casco de piedra y adobe que en el pueblo dicen que fue puesto de los jesuitas. Un cartel de Turismo despintado lo afirma; la escritura dice otra cosa. Es ficticio: no se presenta como dato histórico de la zona real. El tajamar es obra de ese puesto. | Un cartel y dos líneas de vecinos. |
| Autovía | **No.** En 2006 la 8 ahí es de una mano por carril y el juego ya la tiene así (`playa._ruta`, `afueras._ruta`). Lo que la autovía aportaba (un lugar por donde se pasa sin parar) ya lo dan los camiones. | Ninguno. |
| Sierras con niebla | Niebla baja jueves y sábado por la densidad de niebla del entorno (`desvio_luz._bruma`). Subir un poco el telón de sierras al oeste. | Chico. |
| Nieve | **No** (ver fecha). | — |

Sin señal por lugar, no por hora: **en el sendero y en el tajamar el Nokio no tiene señal** (es un bajo). En la estación y en el pueblo hay señal de día y de noche. Los mensajes que se mandaron mientras tanto entran juntos al volver al playón. Esto reemplaza la regla vieja de «de noche no hay señal».

### Fecha: del martes 14 al sábado 18 de noviembre de 2006

**Decisión (guion): la fecha no se mueve.** El juego ya corre el martes 14/11/06 (`hud.gd:210`, `libreta.gd:443`), el almanaque pintado, los afiches con fecha y los precios son de noviembre. Los cinco días son:

| Día | Fecha | Clima | Sol |
|---|---|---|---|
| Martes | 14/11/06 | Calor pesado, tormenta fuerte de 19:45 a 22:00 con un parpadeo de luz | Se pone 19:50 |
| Miércoles | 15/11/06 | Despejado, barro y charcos; noche clara | |
| Jueves | 16/11/06 | Húmedo; niebla baja desde las 21:00 | |
| Viernes | 17/11/06 | Nublado, sin viento, sin grillos | |
| Sábado | 18/11/06 | Viento norte toda la tarde, tormenta seca con relámpagos lejos, niebla en el bajo | |

El turno de Nico es de **18:00 al cierre** (puerta cerrada y ventanilla desde las 22:00; cierra entre 00:30 y 01:30). Las dos primeras horas de cada día tienen luz; después, tubos, linterna y la tele. Un día que empieza el 14 y cierra a las 00:30 sigue siendo «martes» para el director, la libreta y el celular (la fecha de pantalla sí cambia a 15/11 después de medianoche).

**Nieve:** en noviembre no nieva en las sierras de Córdoba y menos al pie de Comechingones. Para tener nieve habría que pasar a invierno (por ejemplo martes 11 a sábado 15 de julio de 2006). Qué implica, para que el dueño decida con los números a la vista:

- Se pierde la tormenta del martes y la del sábado: el invierno cordobés es seco. Sin tormenta no hay barro para las huellas del perro ni excusa para el parpadeo de luz y el apagón del pueblo (habría que inventar otra causa).
- Cambian `hud.gd:207-210`, `libreta.gd:443`, el almanaque, los afiches con fecha (el recital del 25/11), el salario de referencia de `PRECIOS-2006.md` (en julio era $ 630), las horas de sol de `desvio_luz.gd` (oscurece 18:25) y el paisaje sonoro (sin chicharras ni grillos; `campo_sonoro.gd` entero).
- Hay que construir nieve (partículas, suelo, escarcha, sierras blancas en el sombreador), que el mapa de mundo marca como inexistente, y medirla contra el presupuesto.
- A favor: oscurece antes, el frío justifica la campera y el aliento, y el tajamar con escarcha es una imagen fuerte.

Recomendación: **no cambiar de mes**. La niebla da el mismo servicio (poca visibilidad, linterna que no alcanza) y es gratis.

## 3. Quién es quién

### Nico

- Nicolás, 30 años (nació el 9 de enero de 1976), de Sarandí, Avellaneda. De Racing. Mecánico de motos con taller propio en la planta baja de la casa donde alquila. **El apellido no se dice nunca en pantalla**; en el noticiero es «la ex pareja, un hombre de treinta años» y, al final, «Nicolás».
- De chico pasaba los veranos en El Tala, en la casa de los abuelos maternos frente a la plaza (la casa 128). Jugaba en el monte de atrás de la estación y se bañaba en el tajamar. Por eso conoce el sendero. En enero de 2006 llevó a Camila un fin de semana: le sacó una foto sentada en el paredón.
- No tiene deudas que importen. **Lo de la plata es la mentira que le dijo a la madre** para explicar por qué se fue de golpe y por qué no tiene que decirle a nadie dónde está. El Ruso, el pagaré y la carta documento de la 3.0 no existen más.
- Cómo era con Camila: atento, gracioso, celoso desde el principio. Le revisaba el teléfono. En agosto de 2006 le rompió una puerta al lado de la cabeza y juró que no pasaba más. El viernes 27 de octubre la agarró del cuello contra la heladera y la soltó. Ella se fue a la mañana siguiente. Nada de esto se cuenta en pantalla salvo por los mensajes del viernes («lo de anoche», «ya me lo juraste en agosto»).
- Cómo lo ve el jugador de martes a jueves: un tipo callado, prolijo con el trabajo, bueno con el perro, que no quiere hablar de su ex y al que alguien sigue. Todo eso es verdad.
- **Voz.** Porteño, seco, humor de costado, frases cortas. No dice «tengo miedo»: dice qué hacen sus manos. **Nunca le miente al jugador**: en pensamientos, libreta y cierres de día Nico **omite, corta o tacha**, pero no afirma nada falso sobre Camila. No dice «no sé dónde está», no dice «ojalá aparezca», no dice «yo no hice nada». Dice «Ahora no». Las mentiras a otros personajes existen, pero son **opciones que elige el jugador**, nunca texto automático.
- Lleva encima: el Nokio (apagado desde el jueves 9), las llaves del auto, la libreta, el facón del padre (herramienta; ver «Facón»).
- Tiene auto: un sedán blanco viejo, con el baúl que no cierra bien **(guion: sumar `"nico"` a `desvio_auto.DATOS`; la bici roja queda en la estación como bici de Sergio)**. Lo necesita la historia: en ese baúl vino Camila.

### Camila

- Camila Iriarte, 24 años, de Wilde. Vivía con la madre (Norma) y el hermano hasta noviembre de 2005, cuando se fue a vivir con Nico; volvió a lo de la madre el 28 de octubre de 2006. **(Nombre y apellido provisorios. Antes de publicar, verificar que el nombre completo no coincida con el de una víctima real.)**
- Trabajaba de mañana en una veterinaria de Avellaneda y cursaba de noche un terciario. Los perros la seguían. Conoció a Nico en 2004, cuando le llevó la moto al taller.
- En el Nokio de Nico es «Cami».
- El jueves 9 de noviembre llevaba campera de jean, un pañuelo al cuello y **una mochila bordó** que le había regalado el hermano. Llovía.
- **No aparece muerta en ningún momento. Está desaparecida.** Para el mundo, hasta el final. Lo que el jugador ve de ella son tres cosas, y sólo tres: su foto (noticiero y volante), sus mensajes (si los abre) y la figura que ve Nico, que no es ella.

### Julián

- Julián Iriarte, 28 años, hermano mayor de Camila. Electricista de mantenimiento en una fábrica de Avellaneda. Vive con la madre. Nunca le pegó a nadie.
- Vio los mensajes de Nico el 7 de noviembre. El 9 se ofreció a acompañarla y ella le dijo que no hacía falta, que era un minuto. Eso es lo que no se perdona.
- Hizo la denuncia con la madre el viernes 10. En la comisaría les dijeron que era mayor de edad, que esperaran, que a lo mejor se había ido con el novio. **Julián se agarró de eso**: hasta el viernes 17 quiere creer que Camila está con Nico, viva, en Córdoba. Por eso mira y no entra: busca verla a ella. Por eso pregunta en el pueblo si el chico nuevo anda «solo o con una chica».
- Auto: un sedán gris oscuro, viejo, con la chapa tapada de barro (el modelo `"noche"` de `desvio_auto.gd`, sin cambios). Duerme adentro. Lleva una cámara de rollo, un mapa de rutas con las estaciones de la 8 tachadas y los volantes que fotocopió la madre.
- En el Nokio de Nico está agendado como «Julián». La madre de Nico lo conoce de dos cumpleaños y cree que son amigos.
- Habla porteño. El sábado no amenaza: ruega, se quiebra y grita. Es más torpe que Nico y le tiene miedo.

### La madre

- Delia, 61 años, viuda, costurera. Vive en Sarandí, en la casa de siempre. **Nunca volvió a El Tala** (cambia respecto de la 3.0): la casa de sus padres está cerrada desde 2002. En el juego nunca se la ve ni se la oye salvo por teléfono; para el jugador es «Mamá».
- Escribe SMS cortos, sin tildes y sin signos de apertura cuando está apurada, y firma «Mamá» cuando el mensaje es grave.
- Sabe que Nico está en El Tala y le pidió a Sergio el trabajo. Cree lo de la deuda. Por eso, cuando Julián llamó, dijo «en Córdoba» y no dijo el pueblo.
- Le cree hasta el viernes a la tarde. El sábado saca pasaje.

### Sergio

- Sin cambios de base: cordobés, dueño de la YPN del 662 desde 1987. En 1989 Osvaldo, el padre de Nico (camionero, murió en diciembre de 2001), le salió de garante y le fió tres meses de gasoil. Le da el trabajo a Nico **por Osvaldo**.
- En enero conoció a Camila: cargaron nafta, ella le compró un alfajor a Chiquito. Sólo la nombra si Nico le da pie (miércoles) y, de costado, el viernes.
- Martes y miércoles: cálido, enseña, hace chistes. Jueves: igual, apurado. **Viernes: vio el noticiero del mediodía** (la foto, «la ex pareja, un hombre de treinta años que no se presentó a declarar»). No está seguro. Habla poco, no lo mira, se va temprano. Sábado: no está; se fue a Sampacho, a la comisaría.
- Tonada cordobesa sutil.

### Doña Irma y Chiquito

- Doña Irma, 70 y pico, viuda, vive en la casa del oeste, cruzando la ruta (la que tiene la tele prendida toda la noche, `caserio.gd`). Usa el actor `vec_peaton`. Conoció a la abuela de Nico («la Chola»). No duerme: mira tele y mira por la ventana. Es la testigo del pueblo: ve el auto gris, habla con el forastero, reconoce a la chica del noticiero. Trata a Nico de vos; él a ella de usted.
- Chiquito es **de ella**, aunque come y duerme en la estación (la cucha del playón queda donde está). No le hace caso a nadie. El martes le huele el baúl al auto de Nico y no se quiere ir. El miércoles se mete al monte y escarba. El viernes se vuelve a escapar para el mismo lado y ella lo ata. El sábado, atado, ladra hacia donde está Julián.

### Qué pasó en Buenos Aires

| Cuándo | Qué | Quién lo sabe |
|---|---|---|
| Vie 27/10, noche | Nico agarra a Camila del cuello contra la heladera. La suelta. | Ellos dos. Ella se lo cuenta a Julián el 7/11. |
| Sáb 28/10, 11:00 | Camila se va a lo de su madre con lo que puede cargar. Deja una caja. | Norma, Julián. |
| 28/10 al 8/11 | Mensajes de él: ruega, vigila, insulta, pide perdón, amenaza. Ella contesta poco. La espera a la salida del trabajo y en la esquina de la casa. | Camila guarda todo. Julián los lee el martes 7. |
| Mié 8/11, 21:14 | Nico le escribe que tiene razón, que vaya a buscar la caja el jueves a las 8, **sola**. Ella acepta: «Es un minuto». | Ella le avisa a Julián. Él se ofrece a ir. Ella dice que no. |
| Jue 9/11, 19:31 | Camila sale de su casa. Llueve. | Norma la ve salir. Es lo último. |
| 19:52 a 19:58 | Tres SMS desde la vereda («Estoy abajo»). Nico no contesta ni baja. | Quedan **sin abrir** en el Nokio. |
| 20:01 | Ella lo llama; salta la casilla. Deja un mensaje de 38 segundos mientras él le habla por el portero. Sube. | Queda en la casilla de voz. |
| 20:05 a 20:30 | Discuten. Ella quiere irse. Él cierra la puerta. La mata con las manos. | Nico. |
| 21:10 | Él apaga el celular de ella, que no paraba de sonar (Julián). | — |
| 21:52 | Empieza a escribirle un mensaje al teléfono de ella y no lo termina. Queda en Borradores. Apaga el suyo. | — |
| Vie 10/11, 02:00 | Carga el auto: ella, la mochila, un bolso. Maneja la 8 toda la noche. | — |
| Vie 10/11, 06:10 | Llega a El Tala. Entra a la casa de los abuelos con la llave de la maceta. | Doña Irma ve un auto blanco. |
| Vie 10/11, mañana | Norma y Julián hacen la denuncia en Wilde. «Esperen.» | — |
| Vie 10/11, 23:30 | Con la pala del galpón, la entierra en el claro del monte, donde jugaba de chico. A ciento y pico de metros del paredón donde le sacó la foto. | Nico. |
| Sáb 11/11 | Llama a la madre desde el teléfono público del kiosco: que debe plata, que no le diga a nadie dónde está, que le pida trabajo a Sergio. | Delia, Elvira (lo vio llamar). |
| Dom 12/11 | Delia llama a Sergio. | — |
| Lun 13/11, tarde | Nico pasa por la estación. «Empezás mañana.» | Sergio. |
| Lun 13/11, 21:00 | Julián llama a Delia: que no lo ubica a Nico. Ella: «Está en Córdoba, trabajando en una estación de servicio. Más no te puedo decir, querido». Julián se acuerda del pueblo del tajamar, «pasando Río Cuarto, por la 8», pero no del nombre. | Julián. Delia se lo cuenta a Nico el miércoles. |
| Mar 14/11, desde las 20:00 | Julián llama desde un locutorio de Wilde a todas las estaciones de la 8 al oeste de Río Cuarto y escucha quién atiende. | — |
| Mar 14/11, 23:40 | Atiende Nico: «YPN, buenas noches… ¿Hola?». Julián corta. | **Primer susto real.** |
| Mié 15/11, 05:00 | Julián sale para Córdoba. Llega a las 15:30. | — |
| Jue 16/11 | La policía de Buenos Aires va a lo de Delia. La familia sale en el noticiero. | Todo el país, salvo Nico si cambia de canal. |
| Vie 17/11, mañana | Allanan el departamento de Nico. Hay sangre en el baño y en el marco de la puerta. Julián llama a su madre desde el teléfono público del kiosco y se entera. | Julián deja de esperar. |
| Sáb 18/11 | Sergio declara en Sampacho. Delia saca pasaje. Se corta la luz. | — |

### Quién se queda, quién cambia, quién se va

| De la 3.0 | En la 4.0 |
|---|---|
| Rocío | **Se va.** Camila ocupa su lugar y no hereda nada (ni la caja de tubos ni la tonada cansada). |
| Vero (la hermana) | **Se va.** La madre sola pesa más. |
| El Ruso, el Gallego, las deudas | **Se van** como hechos. Queda «debo plata» como la mentira de Nico. |
| Beto | **Se va.** Su actor (`hombre`) pasa a ser Julián con cara y ropa nuevas: campera de nailon azul, jean, zapatillas, sin gorra. |
| Mariana | **Se va.** Su actor pasa a ser la base de Camila: la clienta del baño, la figura y la foto son **la misma cara**. |
| Rubén | **Se va del elenco.** Queda su nombre: es el playero que se fue a Río Cuarto. El armario de Nico tiene una cinta que dice RUBÉN, tachada. |
| Cacho | **Se queda.** Dice cosas ciertas que nadie le cree: el auto gris sin luces, el muchacho que duerme en el auto. Capa real. |
| Elvira | **Se queda.** Su kiosco tiene el teléfono público: desde ahí llamó Nico el sábado 11 y desde ahí llama Julián a su madre. Sabe más de lo que dice. |
| Tito (gomero) | **Se queda.** El viernes mira las cubiertas: «Esto no es un clavo». No tiene cuatro gomas hasta el lunes. |
| Aníbal (verdulero) | **Se queda** como primer cliente del martes (gasoil para la chata). |
| Don Oscar, la familia, el viajero, el camionero | **Se quedan** como clientes sin trama, uno o dos por día. |
| Gómez (destacamento) | **Se queda.** Aparece en ENTREGARSE. |
| Chiquito | **Cambia de dueña** (doña Irma) y de función (encuentra el lugar). |
| El aullido, la flecha, la cantera, la cinta, la planilla, las fotos de Elvira | **Se van.** |
| El facón del padre | **Se queda como herramienta** y nada más (cortar el precinto del bidón, la soga del perro). No amenaza ni hiere a nadie. No es el arma del final HUIR: matar con el cuchillo del padre le daría una épica que esta historia no tiene. `facon.gd` pierde `amenazar`, `trabar`, `asedio` y `epilogo`. |
| Casa 128 | **Cambia**: es la casa cerrada de los abuelos. Muebles con sábanas, un colchón en el piso. Sin madre (`casa_nico.gd` se vacía). Se juega sólo en la apertura del martes. |

## 4. Las dos capas de sustos

Regla general: **nada sobrenatural**. Hay dos clases de sustos y nunca se mezclan en el mismo minuto de juego.

### Capa real · Julián

1. **Deja rastro que otro puede confirmar.** Huellas de cubiertas, una colilla, pisadas de zapatilla, un vecino que lo vio, un objeto que queda (fotos, volante, cubiertas tajeadas).
2. **Las cámaras lo registran.** El auto gris sale en el monitor CRT.
3. **Se acerca un escalón por día**: martes, la voz por teléfono; miércoles, el auto del otro lado de la ruta y pasos a treinta metros; jueves, pregunta en el pueblo y baja la llave del pilar de luz; viernes, toca las cosas de Nico a diez metros de él; sábado, entra.
4. **No le habla a Nico hasta el sábado.** Su primera palabra es por el fijo.
5. Nunca hace nada que un electricista de 28 años desesperado no haría. No es un asesino ni un fantasma: se le cae la linterna, se tropieza, llora.

### Capa culpa · Camila

Lo que ve Nico **no es ella**. Es lo que Nico no puede dejar de ver.

1. **Sólo cuando Nico está solo.** Ningún personaje a la vista ni a menos de veinte metros, ningún cliente en el playón.
2. **No deja rastro que dure ni que otro confirme.** Lo que deja (pisadas mojadas, una canilla abierta) desaparece cuando Nico deja de mirarlo o tiene dueño mundano. La llave del baño que ella «pidió» estuvo siempre en el gancho.
3. **Ninguna cámara la registra.** No se dibuja en el SubViewport del monitor (capa de render propia, como `CAPA_CARA`). El que mire el monitor mientras ella está junto al surtidor ve el playón vacío. Tampoco sale en las fotos de Julián.
4. **No dice nada nuevo.** Sólo frases que Nico ya le leyó o le oyó («Es un minuto», «Estoy abajo», «Dejá la puerta abierta»). El jugador puede verificarlo el viernes en el hilo.
5. **No toca, no corre, no persigue, no grita.** Está quieta y está donde no tendría que estar. Sin golpe de música. El recurso es el silencio (`campo_sonoro.silencio`) y que se vaya cuando la vista se mueve (`inquietud._a_la_vista`).
6. **Julián no la ve y ella no reacciona a Julián.**
7. **Está como estaba el jueves 9**: campera de jean, pañuelo al cuello. El miércoles, seca y con el pañuelo puesto. El viernes, empapada, sin pañuelo, con las marcas. El sábado, de espaldas.
8. **Después del final HUIR no aparece más.** En ENTREGARSE, sí: una vez.

El caso límite son las pisadas mojadas del miércoles: entran al baño y no salen. Se dibujan (`g.ensuciar`, forma `pisada`) mientras Nico está en el pasillo; cuando vuelve con el trapo, o diez segundos después de darles la espalda, **el piso está seco**. No se pueden trapear porque no están.

### El mensaje que se escribe solo

La adaptación a 2006 de «escribiendo…» (ver sección 14) junta las dos capas a propósito: el borrador existe (real, lo escribió Nico el 9/11 a las 21:52) y lo que hace el cursor el jueves no (culpa).

## 5. Cómo se juega un día

Cada día dura entre 14 y 20 minutos y tiene la misma forma, para que el jugador aprenda el ritmo y note cuando se rompe:

1. **Llegada** (18:00, con luz): Sergio o su ausencia, el mensaje del día de la madre.
2. **Trabajo**: una o dos tareas cortas y un cliente. Es el descanso entre sustos.
3. **La misión del día**: una sola, de 4 a 6 minutos, con pasos concretos.
4. **Solo**: Sergio se va. Un susto real y uno de culpa, nunca en el mismo minuto, siempre en ese orden salvo el jueves.
5. **La decisión del día**.
6. **Cierre**: caja, luces, candado. Funde a negro, placa del día siguiente y **lo que Nico piensa** (texto a máquina, `ui.relato`), armado con lo que el jugador hizo.

Duración objetivo: martes 18 a 20 min, miércoles 18 a 20, jueves 16 a 18, viernes 14 a 16, sábado 14 (unos 10 de persecución). Total, entre 80 y 90 minutos.

**Contra las trabas** (regla del repo: ningún tramo queda mudo más de 100 s): cada paso de misión tiene tres escalones. A los 100 s sin avanzar, un pensamiento de Nico que nombra el lugar. A los 240 s, el mundo empuja (alguien llama, algo suena, un personaje lo hace por él). A los 420 s el paso se resuelve solo con una pérdida chica (se pierde una línea, un susto o una decisión cae en su valor por omisión). Cada misión dice abajo cuál es su empujón.

### Tramos propuestos

Claves planas y ordenadas, para que el reloj siga topando en el tramo siguiente. El último tramo de cada día topa en su propia hora más 30 minutos, no en el día siguiente.

| Día | Tramos (clave · hora) |
|---|---|
| Martes | `mar_casa` 17:35 · `mar_surtidor` 18:00 · `mar_caja` 18:40 · `mar_tormenta` 19:45 · `mar_ventanilla` 21:30 · `mar_fijo` 23:40 · `mar_cierre` 00:30 |
| Miércoles | `mie_llegada` 18:00 · `mie_mate` 18:45 · `mie_perro` 19:55 · `mie_vuelta` 20:40 · `mie_auto` 22:15 · `mie_clienta` 23:20 · `mie_cierre` 01:00 · `mie_tapar` 01:20 (sólo si agarra la pala) |
| Jueves | `jue_llegada` 18:00 · `jue_vecina` 18:45 · `jue_corte` 22:10 · `jue_generador` 22:15 · `jue_noticia` 22:45 · `jue_mochila` 23:30 · `jue_tajamar` 23:50 (sólo si lo va a tirar) · `jue_cierre` 01:00 |
| Viernes | `vie_llegada` 18:00 · `vie_vecina` 19:00 · `vie_solo` 20:15 · `vie_sobre` 22:05 · `vie_cubiertas` 22:40 · `vie_volante` 23:15 · `vie_surtidor` 23:40 · `vie_mensajes` 00:30 · `vie_cierre` 01:10 |
| Sábado | `sab_llegada` 19:30 · `sab_apagon` 21:40 · `sab_fijo` 21:55 · `sab_estacion` 22:00 · `sab_deposito` 22:04 · `sab_sendero` 22:07 · `sab_tajamar` 22:12 · `sab_captura` 22:15 · `sab_final` |

### Prólogo

Texto a máquina antes del martes. Nico habla desde después, y no miente.

```text
`prologo.titulo`
Martes 14 de noviembre de 2006

`prologo.relato_nico`
Llegué a El Tala un viernes, antes de que amaneciera, con el auto cargado.

De chico venía los veranos. Mis abuelos tenían la casa frente a la plaza. Atrás de la estación había un monte y, pasando el monte, el tajamar.

El martes empecé a trabajar. Tenía treinta años.

Tenía el celular apagado desde el jueves.

De lo otro, ahora no.
```

### El Nokio al empezar

Está **apagado**. La tecla del celular muestra la pantalla negra y un solo prompt (`movi.prender`). El jugador puede prenderlo cuando quiera; si a las 19:10 del martes sigue apagado, Sergio le pide el número y lo obliga. No da puntos: queda en `datos.nokio_prendio` = `"solo"` o `"sergio"` y cambia una línea del cierre.

Al prender entran, uno por uno, con un timbre cada uno (seis timbres seguidos en un shop en silencio):

```text
`movi.prender`
Prender

`movi.apagado`
Apagado.

`sms.red_buscaron`
> Remitente: «Aviso». Es el servicio de llamadas perdidas de la compañía.
Te buscaron mientras tu linea estaba apagada:
Mama   7 llamadas   ult. 13/11 21:35
Julian   5 llamadas   ult. 10/11 03:40

`sms.red_casilla`
> Remitente: «Casilla». 09/11 20:02. Hasta el viernes, la opción «Llamar *555» contesta `nico.ahora_no`.
Tenes 1 mensaje de voz nuevo. Para escucharlo llama al *555.

`sms.mama_viernes10`
> 10/11 09:40
Nico atendeme. Te llamo y da apagado. Estas bien?

`sms.mama_sabado11`
> 11/11 18:15. Después de que él la llamó desde el kiosco.
Ya hable con Sergio. Te espera el lunes. No le dije nada de la plata. Prende el telefono hijo.

`sms.mama_lunes13`
> 13/11 21:35
Te llame cuatro veces hoy. Empezas mañana no? Avisame como te fue. Abrigate que alla refresca de noche.

`movi.cami_fila`
> Fila de la bandeja. De martes a jueves no se abre: cierra el teléfono con `nico.ahora_no`.
Cami (3)

`nico.ahora_no`
Ahora no.
```

Agenda: Mamá, Cami, Julián, y Sergio desde las 19:10 del martes. Llamar a **Cami** desde la agenda da el mensaje de la operadora (es una pista justa: el teléfono de ella está apagado). Llamar a **Julián**: «Ahora no.» de martes a jueves; el viernes y el sábado da apagado (está sin crédito, llama desde locutorios).

```text
`movi.llamar_cami`
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_julian`
> Viernes y sábado.
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_sergio`
Después del tono, deje su mensaje.
```

## 6. Martes 14 · nada raro

Lo que tiene que quedar: la estación es un buen lugar, Sergio es un buen tipo, el trabajo se entiende, la madre lo quiere y él la esquiva. Lo único raro es chico: un perro que no se va del baúl y un teléfono que corta.

### 17:35 · La casa de los abuelos (`mar_casa`)

Apertura de dos minutos **(guion: se puede recortar a un plano fijo si el alcance aprieta; lo que no se puede perder es el celular apagado y la mochila)**. Muebles tapados con sábanas, un colchón en el piso, persianas bajas. Por la ventana, la plaza y el reloj parado.

Pasos: agarrar las llaves del auto (mesa) → el Nokio está al lado, apagado (se guarda solo; mirarlo da `movi.apagado`) → en la silla, la mochila bordó → salir → el auto.

```text
`martes.casa_mochila_mirar`
> Al apuntar a la mochila. No dice de quién es.
La mochila.

`martes.casa_mochila`
> Al intentar salir sin ella. La agarra solo.
Acá no la dejo.

`martes.casa_cama`
No desarmé el bolso. Tampoco armé la cama.

`martes.casa_hora`
Sergio dijo a las seis.

`martes.casa_auto`
Subir
```

Empujón: no hay forma de trabarse; a los 100 s, `martes.casa_hora` («Sergio dijo a las seis.»).

### 18:00 · Surtidor y caja (`mar_surtidor`, `mar_caja`)

Nico estaciona al costado del depósito. Chiquito se acerca, le huele el baúl, gime y rasca el paragolpes. Doña Irma cruza la ruta a buscarlo.

```text
`martes.irma_perro`
> Doña Irma. Tonada apenas. Primer encuentro.
¡Chiquito! Dejá ese auto, che.

`martes.irma_reconoce`
Vos sos el nieto de la Chola. El Nicolás.
Viniste en el verano con una chica, ¿no? Tan dada, ella.
¿Y no vino?

`martes.irma_op_cortamos`
Cortamos.

`martes.irma_op_perro`
¿El perro es suyo, doña?

`martes.irma_resp_cortamos`
Ay. Qué lástima.
Le caía bien al Chiquito, y mirá que a este no le cae bien nadie.

`martes.irma_resp_perro`
Mío, mío… Come acá y duerme acá. Es de él mismo.
Y no le hace caso a nadie, te aviso.

`martes.sergio_baul`
> Sergio, desde la puerta del shop, mirando al perro.
¿Qué traés en ese baúl, pibe? Te lo va a abollar.

`martes.nico_baul`
Herramientas.

`martes.sergio_baul_cierra`
Entonces le gustan los fierros. Es el único.
Vení, que te muestro.
```

**Misión: aprender la estación.** Cuatro pasos, cada uno con un cliente real. Sergio está al lado y habla poco.

| Paso | Qué hace el jugador | Cliente | Empujón |
|---|---|---|---|
| 1. Chomba y armario | Sergio le da la chomba y el armario del depósito (cinta RUBÉN, tachada). Nico deja la mochila adentro. | — | Sergio señala el armario y espera. |
| 2. Surtidor | Descolgar el pico, cargar $ 20 de gasoil, colgar. | Aníbal, con la chata de la verdura. | A los 100 s Sergio descuelga el pico y se lo da. |
| 3. Caja | Marcar, cobrar, dar el vuelto del cajón. | Aníbal paga con uno de cincuenta. | Sergio dicta el vuelto. |
| 4. Parabrisas (opcional) | Balde y secador. | Don Oscar, súper. | Si no lo hace, Sergio: «El vidrio otro día». |

```text
`martes.sergio_armario`
Este es tuyo. Era del Rubén, que se fue a Río Cuarto.
La llave del depósito, en el gancho de atrás de la caja. Siempre en el gancho. Si no está en el gancho, la perdimos.

`martes.sergio_mochila`
> Nico mete la mochila en el armario.
¿Eso es todo lo que trajiste?

`martes.nico_mochila`
Es… sí. Eso.

`martes.sergio_surtidor`
Pico, gatillo, mirás los números y no el pico. Cuando llega a veinte soltás.
Si te pasás, la diferencia la ponés vos. Así se aprende, ¿vistes?

`martes.anibal_saluda`
> Aníbal, el verdulero. No sabe nada.
¿Vos sos el nuevo? Poneme veinte de gasoil, que con esto llego a Sampacho y vuelvo.

`martes.sergio_caja`
Marcás, cobrás, cerrás el cajón. Nunca dejés el cajón abierto con gente adentro.
Y anotá todo. Aunque no carguen.

`martes.sergio_padre`
> Mientras Nico cuenta el vuelto. La única vez que Sergio habla del padre hasta el viernes.
Tu viejo me fió tres meses de gasoil en el ochenta y nueve. Sin firmar nada.
Por eso estás acá. Para que sepas.

`martes.sergio_celular`
> 19:10. Si el Nokio sigue apagado.
Dame tu número, por si tengo que avisarte algo.
…¿Apagado? Prendelo, haceme el favor. Acá el teléfono se atiende.

`martes.sergio_celular_suena`
> Después de los seis timbres.
Epa. Te extrañan.
```

### 19:45 · La tormenta (`mar_tormenta`)

Se oscurece antes de hora. Viento, tierra, primeras gotas gordas. Misión corta con lista de Sergio en un papel (objeto del mundo, no HUD):

1. Entrar el cartel caballete y el exhibidor de aceites.
2. Cerrar la ventana del depósito.
3. Poner el balde bajo la gotera del pasillo del baño.
4. Atar la lona de la leña (detrás del depósito: **primera vista de la tranquerita y de la casilla del generador**).

En el paso 4 cae un rayo cerca y **parpadea la luz dos segundos** (`tareas._parpadeo`). Sergio aprovecha para enseñar lo que hará falta el jueves y el sábado:

```text
`martes.sergio_luz`
Tranquilo, vuelve sola. Cuando no vuelve, hay un generador en la casilla de atrás.
La linterna grande está en el cajón de abajo de la caja. Las pilas, a veces.

`martes.sergio_se_queda`
Con esta agua no cruzo ni en pedo. Y vos tampoco te vas a ir.
Poné la pava.

`martes.tele_pronostico`
> La tele del shop (14 pulgadas, sobre las heladeras). Placa del canal de Río Cuarto.
ALERTA POR TORMENTAS FUERTES PARA EL SUR DE CÓRDOBA
```

Mate con Sergio (el ritual de `mate.gd` sirve tal cual). Charla opcional mientras llueve: el pueblo, el tajamar («En el verano se llena de gurises. Ahora está bajo, se ve el barro»), el monte («De ahí sacábamos leña con tu abuelo»). Ninguna pregunta personal: eso es mañana.

Empujón: cada paso de la lista se tacha solo a los 240 s (lo hace Sergio, rezongando).

### 21:30 · Ventanilla nocturna (`mar_ventanilla`)

Afloja. Sergio cierra la puerta del frente, baja la mitad de los tubos y le enseña la ventanilla con un camionero.

```text
`martes.sergio_ventanilla`
Desde las diez, puerta cerrada y todo por acá. Bandeja para afuera, plata para adentro, bandeja para afuera.
No le abrás a nadie. Al que conozcas tampoco.

`martes.sergio_fijo`
Si suena el fijo, atendés: «YPN, buenas noches». Son proveedores o es la Marta.
Me voy, que me mata. Mañana a las seis.

`martes.camionero_pide`
> El camionero, por la ventanilla. Paga con cambio.
Dos atados de Derbi y una Cola-Coca. ¿Fría tenés?
```

**22:30 · Llama la madre** al Nokio. Suena veinte segundos. Atender o dejar sonar.

```text
`martes.mama_atiende`
> Por teléfono. Voz de la madre: apurada, sin tonada.
¡Nicolás! Por fin. ¿Vos sabés las veces que te llamé?
¿Estás bien? ¿Comiste? ¿Sergio cómo te trató?

`martes.nico_mama_bien`
Bien, ma. Bien.

`martes.mama_pregunta`
Decime la verdad, que soy tu madre.
¿Te fuiste por lo de la plata o por lo de Cami?

`martes.mama_op_medias`
> Verdad a medias. ENFRENTA.
Por lo de Cami. No quiero hablar.

`martes.mama_op_mentira`
> Mentira. EVADE.
Por la plata, ya te dije. Con Cami quedamos bien.

`martes.mama_op_cortar`
> Cuenta como ignorar. EVADE.
Tengo gente, ma. Te llamo.

`martes.mama_resp_medias`
…Bueno. Bueno, hijo. Las cosas se terminan.
Es buena chica. Dejala tranquila y que el tiempo acomode.
Abrigate.

`martes.mama_resp_mentira`
Ah, bueno. Mejor así. Porque esa chica te quería.
Cuando hables con ella mandale un beso de mi parte.

`martes.nico_mama_corta`
> Después de la mentira. No promete el beso.
Tengo que cortar, ma. Hay gente.

`martes.mama_resp_cortar`
Siempre tenés gente. Llamame. No me hagas llamar a mí.
```

Si no atiende, queda la perdida y a las 22:34 entra el SMS con las mismas dos respuestas. Si al cierre no contestó, vale **ignorar**.

```text
`sms.mama_martes`
> 14/11 22:34. Sólo si no atendió.
No me atendes. Decime al menos si te fuiste por la plata o por lo de Cami. Mamá

`sms.mama_martes_r_medias`
Por lo de Cami. No quiero hablar.

`sms.mama_martes_r_mentira`
Por la plata. Con Cami quedamos bien.

`sms.mama_martes_medias`
> Respuesta de ella, 22:41.
Bueno hijo. Dejala tranquila. Abrigate.

`sms.mama_martes_mentira`
> Respuesta de ella, 22:41.
Mejor asi. Mandale un beso. Abrigate.
```

### 23:40 · El fijo (`mar_fijo`) · susto real

Nico está solo. El playón gotea. Suena el fijo.

```text
`martes.fijo_atiende`
YPN, buenas noches.

`martes.fijo_silencio`
> Rótulo de sonido. Se oye un lugar cerrado, un televisor lejos, alguien que respira por la nariz. El ambiente baja (`pasado._callar`).
(una respiración)

`martes.fijo_hola`
¿Hola?

`martes.fijo_corta`
> Rótulo de sonido.
(cortaron)
```

Sin opciones: Nico dice dos frases y cortan. **Era Julián.** Lo que reconoció fue la voz.

Empujón: si no atiende, suena ocho veces y para. A los 90 s vuelve a sonar. Si tampoco atiende, el tramo sigue igual, y el miércoles Sergio cuenta que a la mañana llamó uno preguntando si ahí trabajaba un Nicolás (`miercoles.sergio_llamaron`). Julián lo encuentra de las dos maneras.

Susto de culpa: **ninguno**. Es martes.

### 00:30 · Cierre (`mar_cierre`)

Lista de cierre (papel junto a la caja, la misma los cinco días): contar la caja, apagar los tubos del salón, cerrar el baño con llave, candado de la puerta de servicio, llave en el gancho. Sale por el frente. El auto.

```text
`cierre.martes`
> Texto a máquina sobre negro. Se arma con una línea de cada grupo.
Primer día. Sé cargar, sé cobrar y sé dónde va la llave del depósito.

Sergio dice que mi viejo le fió tres meses de gasoil sin firmar nada. Yo no sabía.

`cierre.martes_madre_medias`
Le dije a mi vieja que fue por lo de Cami. Es verdad. No le dije más.

`cierre.martes_madre_mentira`
Le dije a mi vieja que con Cami quedamos bien. Se quedó tranquila. Por hoy alcanza.

`cierre.martes_madre_ignoro`
Mi vieja llamó ocho veces. Mañana la llamo.

Mañana.

`cierre.martes_celular_sergio`
> Sólo si lo prendió porque Sergio se lo pidió.
Prendí el teléfono porque me lo pidió Sergio. Si no, seguía apagado.

`cierre.martes_mensajes`
Tengo tres mensajes sin abrir. Ahí se quedan.

`cierre.martes_fijo`
> Si atendió.
Llamaron al fijo y cortaron. No dijeron nada. Yo tampoco.

`cierre.martes_perro`
El perro no se quería ir del auto.
```

## 7. Miércoles 15 · algo no cierra

Lo que tiene que quedar: alguien lo busca y la madre cree que es un amigo; el monte tiene un lugar al que el perro va y Nico no quiere ir; esa noche pasa algo que nadie más vio.

### 18:00 · Llegada y el mensaje (`mie_llegada`)

Sol bajo, barro, charcos que reflejan la marquesina. Tareas cortas: trapear el barro del salón, reponer la heladera. A las 18:12 vibra el Nokio.

```text
`sms.mama_miercoles`
> 15/11 18:12
Julian anduvo preguntando por vos, que bueno que tengas amigos asi. Le dije que estabas en Cordoba.

`sms.mama_miercoles_r_que`
Que le dijiste exactamente?

`sms.mama_miercoles_r_nadie`
Ma no le digas a nadie donde estoy. A nadie.

`sms.mama_miercoles_que`
> 18:20, si preguntó.
Que estabas en Cordoba trabajando en una estacion de servicio. El pueblo no se lo dije, quedate tranquilo. Es buen chico Julian.

`sms.mama_miercoles_nadie`
> 18:20, si pidió silencio.
A nadie mas. Perdoname, pense que era amigo tuyo. El pueblo no se lo dije.

`sms.mama_miercoles_silencio`
> 21:00, si no contestó.
El pueblo no se lo dije. Contestame cuando puedas.

`miercoles.nico_julian`
> Pensamiento al cerrar el teléfono. Es verdad.
Julián no es amigo mío.

`miercoles.sergio_llamaron`
> Sólo si el martes no atendió el fijo.
Che, a la mañana llamó uno preguntando si acá trabajaba un Nicolás. Le dije que sí, que entrabas a las seis.
…¿Hice mal?
```

No da puntos. Se guarda en `datos.mie_madre`.

### 18:45 · El mate y la pregunta (`mie_mate`)

Sergio ceba en el mostrador. Es el momento más cálido de la campaña y va justo antes del monte.

```text
`miercoles.sergio_pregunta`
A El Tala no se viene, pibe. A El Tala se llega porque se rompió algo.
Treinta años, porteño, un taller andando… y te venís a cargar nafta acá.
¿Y vos de qué te escapás, pibe?

`miercoles.sergio_op_mujer`
> Verdad a medias. ENFRENTA.
De una mujer.

`miercoles.sergio_op_plata`
> La mentira que ya le dijo a la madre. EVADE.
Debo plata.

`miercoles.sergio_op_chiste`
> Cambia de tema. EVADE.
Del calor. ¿Está lavado ese mate?

`miercoles.sergio_resp_mujer`
¡Ja! Como todos.
…¿La del verano? Linda chica. Le compró un alfajor al perro.
Bueno. No me meto.

`miercoles.sergio_resp_plata`
Ah. Algo me dijo tu vieja.
Mientras no te vengan a cobrar acá, es cosa tuya.

`miercoles.sergio_resp_chiste`
Ja. Tomá, tomá. Lavado está, lo que no sé es desde cuándo.

`miercoles.sergio_resp_nada`
> A los 12 s sin elegir. EVADE.
Era un chiste, che. Qué cara.
```

### 19:55 · El perro (`mie_perro`) · la misión

Doña Irma entra agitada. Sergio está en la caja.

```text
`miercoles.irma_pide`
Nico. El Chiquito se me fue para el monte, por atrás de ustedes.
Lo llamo y no viene. Y yo con esta rodilla ahí no entro.

`miercoles.irma_op_solo`
Ya va a volver solo, doña.

`miercoles.irma_op_caja`
Estoy con la caja.

`miercoles.irma_op_voy`
Voy.

`miercoles.sergio_cubre`
> Si eligió cualquiera de las dos primeras. Nico tarda en querer ir: tiene que notarse.
Andá, andá, que yo me quedo.
Llevate la linterna grande, que en un rato ahí adentro no se ve nada.

`miercoles.irma_monte`
Vos lo conocés, ¿no? Si te criaste ahí adentro.

`miercoles.nico_monte`
De chico.
```

Pasos (4 a 6 minutos). Atardece afuera; adentro del monte ya es de noche.

| Paso | Qué pasa | Cómo se avanza | Empujón |
|---|---|---|---|
| 1. La tranquerita | Detrás del depósito. Linterna grande en la mano (cono con sombra). | Abrir. | A los 100 s, `miercoles.nico_tranquera`. |
| 2. Las huellas | Patas de perro en el barro de la tormenta, visibles sólo con el haz. Un ladrido lejos, uno solo. | Seguirlas. | A los 100 s sin avanzar, un gemido con posición. |
| 3. La bifurcación (40 m) | El sendero sigue al tajamar; las huellas doblan a la izquierda. | Doblar. | Nico piensa la indicación exacta: **conoce el sendero demasiado bien.** |
| 4. El tala caído (75 m) | Hay que pasar por abajo (agacharse: se enseña acá lo que hace falta el sábado). | Agacharse y pasar. | Prompt de agacharse a los 20 s. |
| 5. El claro | Chiquito escarba la tierra, gime. Tierra removida, más oscura que el resto. | Llamarlo: ladra una vez y sigue. Agarrarlo del collar: Nico se agacha. | A los 60 s, `miercoles.nico_sali`. |
| 6. La figura | Agachado, con el haz en el piso: entre dos talas, a doce metros, **alguien parado**. Campera clara, pañuelo. Mira el pozo, no a Nico. Si el haz sube, hay un tronco y una bolsa de nailon enganchada. Chiquito no la mira en ningún momento. | Mirar o no mirar. Dura 6 s. | Ninguno: se puede perder. |
| 7. Los pasos | Silencio total (`campo_sonoro.silencio`, remate `rama`, a espaldas). Después, dos pasos en la hojarasca. **Chiquito gruñe hacia ahí** (`perro.notar`). | Darse vuelta o no. Si alumbra: una silueta a treinta metros se mete detrás de un tronco. | — |
| 8. Las luces | Objetivo nuevo, único del día que aparece en pantalla. Correr con el perro al lado hasta la marquesina. Los pasos siguen un trecho y se quedan. | Llegar al playón. | El perro tironea hacia la estación. |

```text
`miercoles.nico_tranquera`
La tranquerita está atrás del depósito, al lado de la leña.

`miercoles.nico_izquierda`
> En la bifurcación, a los 15 s parado.
A la izquierda. Derecho se va al tajamar.

`miercoles.nico_tala`
> Antes del tronco. Es verdad: sabe por dónde se pasa.
Por abajo del tala caído. Siempre se pasó por abajo.

`miercoles.nico_chiquito`
Chiquito. Vení.

`miercoles.nico_sali`
Salí de ahí.
Salí. ¡Salí!

`miercoles.prompt_collar`
Agarrarlo del collar

`miercoles.nico_collar`
Dale. Dale, vamos.

`miercoles.prompt_quien`
> Opcional, después de los pasos.
Preguntar quién anda

`miercoles.nico_quien`
¿Quién anda?

`miercoles.objetivo_luces`
Volver a las luces.
```

Vuelta. Sergio y doña Irma bajo la marquesina.

```text
`miercoles.irma_vuelve`
¡Ahí está! Vení para acá, bandido. Mirá cómo estás, embarrado hasta el codo.

`miercoles.irma_nunca`
Qué raro. Si este nunca se mete ahí.
Le tiene idea a ese monte, vistes. Desde la semana pasada, más.

`miercoles.sergio_blanco`
Estás blanco, pibe. ¿Qué viste?

`miercoles.sergio_op_alguien`
Había alguien.

`miercoles.sergio_op_nada`
Nada. Me agité.

`miercoles.sergio_resp_alguien`
Liebreros, serán. Entran por el tajamar con los galgos.
Igual, de noche ahí no te metás.

`miercoles.sergio_resp_agite`
Dejá el pucho, entonces.
```

**Contra las trabas, la misión entera:** a los 360 s sin llegar al claro, Chiquito aparece en el sendero, ladra, vuelve hacia el claro y espera (lo guía). A los 600 s vuelve solo a la estación con las patas embarradas; se pierden la figura y los pasos, **no** la línea de doña Irma («nunca se mete ahí») ni el cierre del día.

### 22:15 · El auto de enfrente (`mie_auto`) · susto real

Sergio se fue a las 21:30. En la banquina del otro lado de la ruta, un sedán gris con las luces apagadas y alguien adentro: se ve la brasa de un cigarrillo. Sale en el monitor de cámaras.

- Si Nico lo mira más de 20 s: `miercoles.nico_auto` («Hace un rato que está ahí.»).
- Si cruza el playón hacia la ruta: a 25 m arranca y se va hacia Achiras **sin prender las luces**; las prende a doscientos metros. En la banquina quedan las huellas y una colilla.
- Si no lo nota en 180 s: Cacho golpea la ventanilla por una caja de vino.

```text
`miercoles.cacho_auto`
> Cacho. Dice cosas ciertas que nadie le cree.
Che, porteño. Ahí enfrente hay uno durmiendo en el auto. Desde la tarde.
No es de acá. Yo los conozco a todos los que duermen en auto.

`miercoles.nico_colilla`
> Al mirar la banquina.
Una colilla. Todavía tibia.
```

### 23:20 · La clienta del baño (`mie_clienta`) · susto de culpa

Condición: nadie en el playón, ningún auto. Llega **caminando** desde lo oscuro de la ruta. Campera de jean, pañuelo al cuello, el pelo sobre la cara. Es la cara que mañana va a estar en la tele.

```text
`miercoles.clienta_pide`
> Por la ventanilla. Voz baja. Segunda frase: es de un SMS que el jugador puede leer el viernes.
Hola. ¿Me prestás el baño?
Es un minuto.

`miercoles.clienta_op_llave`
Tomá la llave. Está a la vuelta.

`miercoles.clienta_op_abierto`
A la vuelta. Está abierto.

`miercoles.nico_llave`
> Si eligió la llave: Nico la descuelga, y al darse vuelta ella ya va para el fondo.
Ni la llave esperó.

`miercoles.nico_minuto`
> A los 60 s.
Un minuto, dijo.

`miercoles.nico_no_salio`
> Frente al baño vacío.
No la vi salir.

`miercoles.nico_nada_trapear`
> Si vuelve con el trapo.
No hay nada que trapear.
```

Secuencia: ella dobla la esquina del edificio. Pisadas mojadas en el piso del pasillo (no llovió hoy). A los 60 s, `miercoles.nico_minuto`. En el baño: puerta entornada, luz prendida, la canilla goteando, nadie. Las pisadas entran y no salen. Afuera, la ruta vacía hasta donde da la vista. La llave del baño, con su tabla de madera, **está en el gancho**. Si vuelve, el piso está seco.

Empujón: a los 150 s sin ir a mirar, la luz del baño se ve apagarse desde el salón. Si tampoco va, la lista de cierre lo obliga («cerrar el baño con llave»).

### 01:00 · Cierre y la pala (`mie_cierre`, `mie_tapar`)

Al acercarse al auto aparece un pensamiento y **dos prompts sobre el auto**. No hay objetivo en pantalla ni en la libreta.

```text
`miercoles.nico_escarbo`
El perro escarbó.

`miercoles.prompt_baul`
Abrir el baúl

`miercoles.prompt_irse`
Irse

`miercoles.baul_pala`
> Al abrir. En el baúl: una pala con barro seco, una frazada, soga, un bidón vacío.
La pala del galpón del abuelo.

`miercoles.prompt_pala`
Agarrar la pala

`miercoles.prompt_cerrar_baul`
Cerrar

`miercoles.nico_diez`
> Con la pala en la mano.
Diez minutos.
```

- **Irse** (o cerrar el baúl): **no vuelve. ENFRENTA.** Es el valor por omisión.
- **Agarrar la pala**: **EVADE.** Sendero de noche, solo, con la linterna. En el claro: tres paladas (mantener la tecla), arrastrar dos ramas encima. No aparece nadie: no hace falta. Al volver, en la tranquerita, **un flash de cámara** desde lo oscuro del otro lado del alambrado, pasos que corren por el ripio, una puerta de auto, un motor. Susto real: el viernes esa foto está en el sobre.

```text
`miercoles.prompt_tapar`
Tapar

`miercoles.prompt_ramas`
Arrastrar las ramas

`miercoles.nico_flash`
Eso fue un flash.
```

```text
`cierre.miercoles`
Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico.

Escarbaba. No lo podía sacar.

`cierre.miercoles_pasos`
> Si llegó al claro.
Atrás mío había alguien. Eso lo oí. El perro también.

`cierre.miercoles_tapo`
Volví con la pala. Diez minutos. Alguien me sacó una foto.

`cierre.miercoles_no_tapo`
No volví. La pala quedó en el baúl. No sé si eso es mejor.

`cierre.miercoles_clienta`
Una mujer pidió el baño. No la vi salir. La llave estaba en el gancho.

`cierre.miercoles_julian`
Mi vieja le dijo a Julián que estoy en Córdoba.

Julián no es amigo mío.
```

## 8. Jueves 16 · siluetas

Lo que tiene que quedar: Camila tiene cara y está desaparecida; alguien pregunta por Nico en el pueblo; Nico tiene el teléfono de ella.

### 18:00 · Llegada y el mensaje (`jue_llegada`)

Húmedo, cielo blanco. Sergio apurado: quiere irse antes de la niebla.

```text
`sms.mama_jueves`
> 16/11 18:05. Texto del dueño.
Vino la policia a preguntar por Camila. Hace una semana que no aparece. Ustedes no habian cortado?

`sms.mama_jueves_dos_bien`
> 18:06. Sólo si el martes le mintió.
Vos me dijiste que habian quedado bien. Cuando hablaste con ella?

`sms.mama_jueves_dos`
> 18:06. En los otros casos.
Les dije que estas en Cordoba desde el viernes. Hice bien?

`sms.mama_jueves_r_cortamos`
> Verdad.
Cortamos, si. Hace tres semanas.

`sms.mama_jueves_r_no_la_veo`
> Mentira: la vio hace una semana.
Hace mucho que no la veo.

`sms.mama_jueves_cortamos`
> 18:15
Eso les dije. La madre esta desesperada, pobre mujer. Si sabes algo llamalos, Nico.

`sms.mama_jueves_no_la_veo`
> 18:15
Bueno. Si te llaman deciles eso. La madre esta desesperada.

`sms.mama_jueves_silencio`
> 20:30, si no contestó.
Nico contestame. Me dejaron un telefono para que llames.
```

No da puntos. `datos.jue_madre`.

### 18:45 · Lo que cuenta doña Irma (`jue_vecina`) · susto real

Doña Irma viene a comprar pan lactal. Sergio está en la caja y oye.

```text
`jueves.irma_pregunto`
Nico. Hoy a la mañana anduvo un muchacho por lo de la Elvira, preguntando por el chico nuevo de la YPN.
Porteño, como vos. Educado. Que si hacía mucho que estabas.
Que si andabas solo o con una chica.

`jueves.irma_solo`
Yo le dije que solo. ¿Hice mal?

`jueves.sergio_quien`
¿Quién te anda buscando, Nico?

`jueves.sergio_op_hermano`
> Verdad.
El hermano de mi ex.

`jueves.sergio_op_ni_idea`
> Mentira.
Ni idea.

`jueves.sergio_resp_hermano`
Ah.
…¿Y se viene de Buenos Aires a buscarte a vos? Hay que tener ganas.

`jueves.sergio_resp_ni_idea`
Mm. Si es por plata, acá no quiero quilombo. ¿Estamos?

`jueves.sergio_se_va`
> 21:00
Se viene la niebla. Me voy antes de que no se vea la ruta.
Cualquier cosa, el fijo.
```

No da puntos. `datos.jue_sergio` cambia una línea de Sergio el viernes.

### 22:10 · El corte y el borrador (`jue_corte`) · susto de culpa

Se apaga todo a la vez: tubos, marquesina, heladeras, la tele. Queda la luz de emergencia de la caja, que dura lo que dura. Afuera, niebla y la ruta.

La linterna grande está en el cajón. **No prende**: las pilas se gastaron ayer en el monte (`martes.sergio_luz`: «Las pilas, a veces»). Lo único con luz es el Nokio. Al sacarlo, **el teléfono no está en el menú**: está en Borradores, con un mensaje abierto.

```text
`movi.borradores`
Borradores (1)

`cami.borrador_cabeza`
Para: Cami
Guardado 09/11/06  21:52

`cami.borrador`
Cami perdoname. Yo no q

`cami.borrador_sigue`
> Lo que el cursor escribe solo, letra por letra, con el clic de las teclas: «Yo no quise». Un segundo quieto. Después se borra letra por letra hasta volver a «Yo no q». Al tocar cualquier tecla, vuelve a `cami.borrador` de golpe.
Cami perdoname. Yo no quise

`jueves.nico_borrador`
> Después. Es verdad, y es lo que impide que el giro sea trampa.
Eso lo escribí yo. No lo terminé.
```

Regla: el borrador **existe** (queda en Borradores toda la campaña, con su fecha y su hora: después de las 20:30 del jueves 9). Lo que hizo el cursor, no: si el jugador vuelve a abrirlo, dice «Yo no q» y nada se mueve. «Borrar borrador» contesta `nico.ahora_no`.

Suena el fijo (anda sin luz). Sergio, desde su casa:

```text
`jueves.sergio_fijo`
¿Se cortó ahí? Desde acá se ve el cartel apagado, y en el pueblo hay luz.
Arrancá el generador, no me dejés las heladeras sin frío.
Bidón, llave de paso, cebador y tirás. Después bajás la palanca del tablero. Dale.
```

### 22:15 · El generador (`jue_generador`) · la misión

| Paso | Qué hace el jugador | Empujón (Sergio vuelve a llamar) |
|---|---|---|
| 1. Pilas | Con la luz del Nokio, ir a la góndola de pilas. Cargar la linterna grande. | «Pilas hay en la góndola del fondo, al lado de los encendedores.» |
| 2. La casilla | Detrás del depósito, en la niebla. La llave del candado está en el llavero del gancho. **El candado está abierto**, colgando. | «La casilla está pasando la leña.» |
| 3. El bidón | Cortar el precinto con el facón. Cargar el tanque. | «El bidón rojo. El precinto cortalo con lo que tengas.» |
| 4. Arrancar | Llave de paso, cebador, tres tirones: falla, falla, arranca. | «Cebador afuera y tirá con ganas, no con miedo.» |
| 5. El tablero | En el depósito, bajar la palanca de transferencia. Vuelve la luz. | «La palanca grande, la de abajo.» |

Último recurso, a los diez minutos: Sergio llega en la chata, lo arranca él, rezonga y se va. La noticia de la tele pasa igual.

```text
`jueves.nico_candado`
El candado está abierto. Sergio lo deja puesto.

`jueves.nico_arranca`
> Al tercer tirón.
Ahí está.
```

Mientras el motor arranca no se oye nada más. Es a propósito: el jugador mira la niebla.

### 22:45 · La noticia (`jue_noticia`) · la pista

Al volver la luz, **la tele se prende sola** donde estaba, con el volumen bajo. Canal de Río Cuarto que retransmite el noticiero de Buenos Aires. Una placa roja y una foto: una chica sentada en un paredón de piedra, con agua atrás, entrecerrando los ojos por el sol. **Es la clienta del baño.**

Dos prompts sobre la tele durante cuarenta segundos. No hacer nada también es elegir.

```text
`jueves.tele_placa`
AVELLANEDA · BUSCAN A UNA JOVEN DE 24 AÑOS

`jueves.prompt_volumen`
Subir el volumen

`jueves.prompt_canal`
Cambiar de canal

`jueves.tele_locutor`
> Sólo si subió el volumen. ENFRENTA.
Camila Iriarte, de veinticuatro años, falta de su casa de Wilde desde el jueves de la semana pasada.
Salió a las siete y media de la tarde. Vestía campera de jean y llevaba una mochila bordó.
La familia hizo la denuncia al día siguiente.

`jueves.tele_madre`
> Norma, la madre, en la puerta de su casa. Atrás, un muchacho de campera azul que no mira a la cámara: Julián (la nota se grabó el martes, antes de que saliera para Córdoba).
Mi hija no se va sin avisar. Mi hija avisa hasta cuando llega tarde del trabajo.
Alguien sabe dónde está.

`jueves.tele_cierre`
Cualquier dato, a la comisaría de Wilde.

`jueves.nico_foto`
> Si escuchó. Es verdad.
Esa foto se la saqué yo.

`jueves.tele_otro_canal`
> Si cambió. EVADE. Otro canal: un bailable de cuarteto, sin gente.
(música)

`jueves.nico_tele_mudo`
> Si no tocó nada. EVADE.
No subí el volumen.
```

Lo que gana el que enfrenta: sabe **antes** que la mochila bordó es de ella, y ve a Julián en pantalla (campera azul) dos días antes de verlo en persona.

### 23:30 · La mochila (`jue_mochila`) · la decisión fuerte

Desde el depósito suena un teléfono. No es el Nokio ni el fijo: es una melodía polifónica, de las de celular con tapa. Viene del armario.

- Al abrir el cierre de la mochila, **el sonido se corta en seco**. Adentro: un pañuelo, una billetera, un llavero con un delfín, un celular rojo con tapa. Apagado.
- Si no abre el armario, suena cuatro veces y calla. `celular_cami` = `"sin_mirar"`. **EVADE.**

```text
`jueves.rotulo_tono`
> Rótulo de sonido.
(un teléfono, en el depósito)

`jueves.celular_cami_mirar`
Un Nokio con tapa, rojo. Un colgante de mostacillas. Una calcomanía de una huella de perro.

`jueves.nico_apagado`
Está apagado. Desde el jueves.

`jueves.prompt_guardar`
Guardarlo

`jueves.prompt_llevar`
Llevarlo al tajamar

`jueves.nico_guarda`
> ENFRENTA.
Lo dejo donde estaba.

`jueves.nico_lleva`
> EVADE.
Diez minutos.
```

**Si lo lleva** (`jue_tajamar`, 3 minutos): la tranquerita, el sendero en la niebla, derecho en la bifurcación. En el barro del sendero hay pisadas que no son suyas. El claro queda a veinte pasos a la izquierda y no hace falta entrar; si entra, está como lo dejó anoche y no pasa nada. El sendero baja y se abre: el agua, negra y baja, el paredón de piedra, la pasarela de la compuerta con una cadena. **Es el paredón de la foto.** Sin señal.

```text
`jueves.nico_pisadas`
Zapatillas. No son mías. De doña Irma tampoco.

`jueves.nico_paredon`
> Sólo si escuchó la noticia.
Acá se sentó.

`jueves.prompt_tirar`
Tirarlo

`jueves.nico_tiro`
Hizo menos ruido del que pensaba.
```

El celular cae al pie del paredón, en dos palmos de agua y barro. **Queda ahí** (objeto persistente: el sábado está). Al volver al playón recupera la señal y entra lo que esperaba.

A las 23:58, para todos:

```text
`sms.mama_jueves_foto`
> 16/11 23:58. La madre es de El Tala: reconoce el paredón.
No puedo dormir. En la tele pasaron la foto de Camila. Esa foto es en el tajamar, no? Se la sacaste vos.

`sms.mama_jueves_foto_r_si`
Si. En enero.
```

Si no contesta, no pasa nada. No da puntos.

### 01:00 · Cierre (`jue_cierre`) · susto real

La lista de cierre suma un renglón escrito por Sergio: «apagar el generador». Para eso hay que volver a la corriente de la calle: el pilar de luz está en el borde del playón, del lado de la ruta. La tapa está abierta.

```text
`jueves.nico_pilar`
La llave del pilar es de cuchilla. No salta sola.

`jueves.prompt_pilar`
Subir la llave

`cierre.jueves`
Se cortó la luz. Arranqué el generador al tercer tirón.

Alguien había bajado la llave del pilar.

`cierre.jueves_policia`
La policía fue a lo de mi vieja a preguntar por Cami.

`cierre.jueves_noticia_oyo`
En la tele pasaron la foto del paredón. Se la saqué yo, en enero. Dijeron lo de la mochila.

`cierre.jueves_noticia_no`
En la tele había una foto. No la miré.

`cierre.jueves_guardo`
El teléfono de ella sigue en la mochila. Lo tuve en la mano. No lo prendí.

`cierre.jueves_tiro`
Tiré el teléfono de ella al tajamar. Hizo menos ruido del que pensaba.

`cierre.jueves_sin_mirar`
Sonó algo en el armario. No abrí.

`cierre.jueves_pregunta`
Un tipo preguntó en el pueblo si yo andaba solo o con una chica.

`cierre.jueves_fin`
No dormí.
```

## 9. Viernes 17 · escalada

Lo que tiene que quedar: el pueblo empieza a saber; el que lo sigue ya no espera nada; Nico puede leer lo que hizo o borrarlo.

### 18:00 · Sergio (`vie_llegada`)

Cuando Nico entra, la tele está prendida. Se llega a leer la placa dos segundos. Sergio la apaga sin darse vuelta.

```text
`viernes.tele_placa`
CASO CAMILA · ALLANARON EL DEPARTAMENTO DE LA EX PAREJA

`viernes.sergio_llega`
> No le dice «pibe» en todo el día. No lo mira (`gente.mirar(id, null)`).
Llegaste.

`viernes.sergio_dia`
Che, Nico. ¿Vos qué día llegaste al pueblo?

`viernes.sergio_op_viernes`
El viernes.

`viernes.sergio_op_por`
¿Por?

`viernes.sergio_resp_viernes`
El viernes.
…Mirá vos.

`viernes.sergio_resp_por`
Por nada. Por saber.

`viernes.sergio_hermano`
> Sólo si el jueves Nico dijo «El hermano de mi ex».
El hermano de tu ex, me dijiste. El que te anda buscando.
…¿Y ella?

`viernes.nico_calla`
> Nico no contesta. El silencio dura cuatro segundos.
…

`viernes.sergio_nada`
No, nada.

`viernes.sergio_padre`
Tu viejo me sacó de una muy jodida. Yo eso no me lo olvido.
Pero tu viejo era tu viejo.
```

### 18:20 · Los tres mensajes

Tres timbres seguidos. Texto del dueño, partido como lo mandaría ella.

```text
`sms.mama_viernes_uno`
> 17/11 18:20
Encontraron sangre en tu departamento.

`sms.mama_viernes_dos`
> 18:20
Decime que no fuiste vos.

`sms.mama_viernes_tres`
> 18:21
Seguis siendo mi hijo? Mamá

`sms.mama_viernes_r_no_fui`
> Mentira.
No fui yo, ma.

`sms.mama_viernes_r_hijo`
> Contesta sólo la última.
Soy tu hijo.

`sms.mama_viernes_no_fui`
> 18:31
Gracias a Dios. Entonces volve y decilo vos. Yo te acompaño.

`sms.mama_viernes_hijo`
> 18:31
Eso no es lo que te pregunte.

`sms.mama_viernes_silencio`
> 21:10, si no contestó.
Nicolas.
```

No da puntos. `datos.vie_madre` (`"mintio"`, `"hijo"`, `"callo"`) elige el último mensaje de la madre en los finales.

### 19:00 · Doña Irma (`vie_vecina`)

```text
`viernes.irma_perro`
El Chiquito se me volvió a ir para el monte. Para el mismo lado.
Me lo trajo el muchacho ese, el porteño que preguntaba por vos. De lo más amable. Andaba caminando por ahí adentro. Dice que busca un campito para comprar.
Lo até. No me gusta, pero lo até.

`viernes.irma_tele`
Che, y en el noticiero había una chica igualita a la que trajiste en el verano. Igualita.
Hasta el paredón de atrás parecía el del tajamar.

`viernes.irma_op_es_ella`
> TACHADA si el jueves no escuchó la noticia. Es la primera vez que el jugador ve una opción tachada: le enseña la regla antes del final.
Es ella.

`viernes.irma_op_soga`
¿Lo ató con soga o con cadena, doña?

`viernes.irma_op_silencio`
…

`viernes.irma_resp_es_ella`
Ay, Dios mío.
¿Y vos sabés algo, Nico?

`viernes.irma_resp_es_ella_dos`
> Nico no contesta.
Bueno. Bueno. Yo rezo.

`viernes.irma_resp_soga`
Con soga.
…Igualita era.

`viernes.irma_resp_silencio`
Será otra. Hay tantas chicas.
```

No da puntos. `datos.vie_irma`.

### 20:15 · Solo (`vie_solo`)

```text
`viernes.sergio_se_va`
Hoy cerrás vos. Yo me voy.
La llave, en el gancho.
```

Un cliente (el camionero del martes, de vuelta). Carga, paga, se va. Es el último rato normal del juego y dura dos minutos. Afuera no hay viento ni grillos (`campo_sonoro.forzar("tenso")`).

### 22:05 · El sobre (`vie_sobre`) · susto real

Un golpe en el vidrio de la ventanilla. Uno solo. No hay nadie. En la bandeja, del lado de adentro, un sobre de laboratorio.

```text
`viernes.sobre`
FOTO COLOR · Río Cuarto
Revelado en 1 hora
```

Cinco copias 10×15 (visor de `desvio_foto.gd`: acercar y dar vuelta). Atrás, birome azul, mayúsculas. **Camila no está en ninguna.**

| Foto | Qué se ve | Reverso | Nico |
|---|---|---|---|
| 1 | Nico saliendo del monte al trote con Chiquito, movida. | MIÉRCOLES | — |
| 2 | Nico en la ventanilla, de noche, tomada desde la ruta. Tiene una llave en la mano y **le habla a nadie**. | ¿CON QUIÉN HABLÁS? | `viernes.foto_ventanilla` |
| 3 (sólo si tapó) | Nico en la tranquerita con la pala, quemado por el flash, los ojos rojos. | 2 DE LA MAÑANA | `viernes.foto_pala` |
| 4 | Nico en la casilla del generador, con la linterna alumbrándole la cara desde abajo. | — | — |
| 5 | La casa de los abuelos, de día. El auto blanco en la puerta, con el baúl hacia la cámara. | ¿DÓNDE ESTÁ? | — |

```text
`viernes.foto_ventanilla`
Ahí estaba ella. En la foto no está.

`viernes.foto_pala`
Me vio.
```

Arte: copias fijas por defecto. Si se quiere, las fotos 1, 2 y 4 pueden ser cuadros reales de la partida (`_guardar_cuadro`), con una cámara en la banquina; la 2 demuestra sola la regla 3 de la capa de culpa.

Empujón: si no levanta el sobre en 100 s, segundo golpe. A los 240 s, el sobre se abre al pasar por la caja para el cierre.

### 22:40 · Las cubiertas (`vie_cubiertas`) · susto real

Un siseo largo afuera. En el monitor de cámaras, **un hombre agachado junto al auto de Nico** (las cámaras lo registran: es real). Cuando Nico sale, no hay nadie.

```text
`viernes.nico_cubiertas`
Las cuatro. Un tajo en el costado de cada una.
```

### 23:15 · El volante (`vie_volante`) · susto real

Pegado con cinta en la columna del surtidor 2 (el lugar del afiche de `interior._afiche`). Una fotocopia.

```text
`viernes.volante`
> Papel que se lee (`hud.leer` con imagen: la foto del paredón). El teléfono es ficticio: revisarlo antes de publicar.
BUSCAMOS A CAMILA

Camila Iriarte, 24 años.
Falta de su casa de Wilde, Buenos Aires, desde el jueves 9 de noviembre.
Campera de jean, pañuelo, mochila bordó.

Cualquier dato: (011) 4555-0147 · Comisaría de Wilde

SU FAMILIA LA ESPERA

`viernes.prompt_arrancar`
Arrancarlo
```

Arrancarlo o dejarlo no da puntos (`datos.volante`). Si lo deja, Sergio lo ve el sábado a la mañana y la nota cambia una línea.

### 23:40 · Junto al surtidor (`vie_surtidor`) · susto de culpa

Cuando Nico se aleja del volante y vuelve a mirar: **ella está parada ahí**, de frente al papel, bajo el tubo. Empapada. Sin pañuelo. Las marcas en el cuello se ven. Gotea; a sus pies hay un charco y el playón está seco. No lo mira.

- A diferencia del miércoles, **no se va cuando la mira**. Se queda mientras Nico se quede.
- En el monitor de adentro, el playón está vacío.
- Si Nico la mira ocho segundos seguidos, dice una sola frase, sin darse vuelta.
- Si se acerca a menos de seis metros, el tubo parpadea (es viejo) y no hay nadie. El piso está seco.

```text
`viernes.camila_puerta`
> Lo único que dice en toda la campaña después del miércoles. Es del mensaje de voz.
Dejá la puerta abierta.
```

Chiquito, atado enfrente, **no ladra**. Ningún pensamiento de Nico. A partir de acá la fila «Cami (3)» del Nokio se abre.

### 00:30 · Los mensajes (`vie_mensajes`) · la decisión

Nico se sienta detrás de la caja con los tubos apagados. Al elegir la fila de Cami aparece un submenú.

```text
`movi.cami_abrir`
Abrir

`movi.cami_borrar`
Borrar todos

`movi.cami_atras`
Atrás

`movi.cami_confirmar`
¿Borrar 27 mensajes de Cami?

`movi.cami_borrados`
Mensajes borrados.
```

- **Abrir. ENFRENTA.** Se lee todo, en orden, sin filtro. No se puede salir a la mitad con una tecla sola (hay que mantener «Atrás»). Al final, la casilla de voz.
- **Borrar todos. EVADE.** El teléfono pregunta si está seguro. El mensaje de voz queda en la casilla: nadie lo va a escuchar.
- **Atrás** o no tocarlo. **EVADE.** Siguen sin abrir.

**Dónde se lee (guion):** no en el LCD de 242 px. Al abrir, la vista pasa a una hoja de lectura a pantalla completa con la letra de Ajustes (`hud.leer`), con el marco del Nokio arriba y cada mensaje con su fecha. Es el texto más importante del juego y no puede depender de una letra fija de 15 px.

Ella escribe con cuidado. Él, sin tildes.

```text
`cami.hilo`
> Hilo completo. «Cami» recibidos, «Yo» enviados. Cada bloque es un SMS (ninguno pasa de 160 caracteres).

Sábado 28/10

Cami  11:02
Me llevé lo que pude. Quedó una caja con libros y la ropa de invierno. La llave te la dejo con la portera. No me llames hoy, por favor.

Yo  11:05
Cami no hagas esto. Hablemos. Voy para alla ahora

Yo  11:31
Atendeme

Yo  14:20
Perdoname por lo de anoche. No soy asi, vos me conoces. Estaba sacado. No va a pasar mas te lo juro por mi vieja

Cami  14:48
Ya me lo juraste en agosto. No es solo por anoche. Me voy, Nico. Ya está.

Domingo 29/10

Yo  02:13
No puedo dormir. La casa tiene tu olor. Decime que tengo que hacer y lo hago

Yo  02:40
Te amo

Lunes 30/10

Yo  09:15
Buen dia. Te llevo al laburo como siempre? Estoy abajo de lo de tu vieja

Cami  09:22
No me esperes en la puerta. Ahora no, Nico. Dame tiempo.

Yo  09:23
Ahora no. Y cuando

Miércoles 1/11

Yo  19:50
Quien era el que te acompaño a la parada

Cami  20:05
¿Me estás siguiendo? Un compañero. No tengo que explicarte nada.

Yo  20:06
Dos años y no tenes que explicarme nada

Yo  20:07
Sos una hija de puta

Yo  20:31
Perdon. Perdon. No quise decir eso

Viernes 3/11

Cami  13:10
Nico: no me escribas más al trabajo ni vayas a lo de mi mamá. Julián te vio en la esquina. Si seguís hago la denuncia. Te lo digo en serio.

Yo  13:12
Denunciame. A ver que les decis. Que te quise demasiado

Yo  13:30
Nadie te va a aguantar como te aguante yo

Lunes 6/11

Yo  23:48
Si no es conmigo no es con nadie. Pensalo

Yo  23:55
Se a que hora salis y se por donde volves

Martes 7/11

Cami  08:02
Guardé todos los mensajes. Mi hermano ya los vio. No me escribas más.

Miércoles 8/11

Yo  21:14
Tenes razon en todo. No te jodo mas. Veni a buscar la caja el jueves a las 8 y listo. Veni sola, que con tu hermano va a ser para quilombo

Cami  21:40
Paso el jueves a las 8. Es un minuto, Nico. Me bajás la caja a la puerta y me voy.

Yo  21:41
Dale. Un minuto

Jueves 9/11

Cami  19:52
Estoy abajo.

Cami  19:55
Nico, estoy abajo. Bajame la caja.

Cami  19:58
No me hagas subir.

`cami.hilo_fin`
Fin de los mensajes.

`cami.casilla_prompt`
Llamar *555

`cami.casilla_cabeza`
Casilla de mensajes.
Tiene un mensaje nuevo.
Recibido el nueve de noviembre a las veinte y un minutos.

`cami.casilla`
> Texto letra por letra en la hoja, siempre visible (no depende de los subtítulos). Pips de voz baja, filtro de teléfono, lluvia de fondo. Entre corchetes, lo que se oye. Él le habla por el portero y no se entiende.
Nico. Estoy abajo, me estoy mojando. Bajame la caja y me voy.

[el portero eléctrico]

No. No voy a subir.

[el portero eléctrico]

Me dijiste que ibas a estar bien.

[lluvia]

…Bueno. Subo. Pero dejá la puerta abierta.

[la chicharra de la puerta]

Dejá la puerta abier

`cami.casilla_fin`
Fin del mensaje. Para borrarlo, marque siete. Para guardarlo, marque nueve.

`viernes.nico_leyo`
> Único pensamiento. Después de la casilla.
Lo escribí yo.
```

Ninguna opción después de la casilla: el teléfono se cierra solo a los diez segundos.

### 01:10 · Cierre (`vie_cierre`)

El auto no sirve. Nico vuelve caminando: no se juega.

```text
`cierre.viernes`
Sergio no me miró en todo el día.

Me dejaron un sobre con fotos mías. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor.

`cierre.viernes_abrio`
Leí todo. Lo que me escribió ella y lo que le escribí yo.

Lo escribí yo. No hay otra forma de decirlo.

`cierre.viernes_borro`
Borré los mensajes. Veintisiete. El teléfono me preguntó si estaba seguro.

`cierre.viernes_cerrados`
Los mensajes siguen ahí. Sin abrir.

`cierre.viernes_madre_mintio`
Mi vieja me preguntó si sigo siendo su hijo. Le dije que no fui yo.

`cierre.viernes_madre_hijo`
Mi vieja me preguntó si fui yo y si sigo siendo su hijo. Le contesté una sola.

`cierre.viernes_madre_callo`
Mi vieja me preguntó si sigo siendo su hijo. No le contesté.

`cierre.viernes_fin`
Mañana le golpeo a Tito por las gomas.

Mañana es sábado.
```

## 10. Sábado 18 · el clímax

### 19:30 · Llegada (`sab_llegada`)

Viento norte, tierra en el aire, relámpagos sin trueno del lado de la sierra. Nico llega caminando. Tito está agachado al lado del auto blanco.

```text
`sabado.tito_gomas`
> Tito, el gomero. Tonada.
Esto no es un clavo, porteño. Es un tajo. Trincheta o cuchillo, de costado. Las cuatro.
De esa medida no tengo. El lunes voy a Río Cuarto y te traigo.

`sabado.tito_debes`
¿A quién le debés, vos?

`sabado.tito_lunes`
> Nico no contesta.
Y bueh. El lunes.
```

Sergio no está. Sobre la caja, una hoja del talonario.

```text
`sabado.nota_sergio`
> Papel. Sin «pibe», sin saludo.
Nico:

Me fui a Sampacho con la Marta.
Cerrá a las diez. La plata dejala en la caja. La llave, en lo de la Irma.

El lunes no hace falta que vengas.

S.

`sabado.nota_sergio_volante`
> Renglón extra antes de la firma, sólo si el viernes dejó el volante pegado.
Vi el papel del surtidor.

`sms.mama_sabado`
> 18/11 19:45
Saque pasaje. Salgo esta noche de Retiro y llego a Rio Cuarto a las 7. No me digas que no vaya. Mamá

`sms.mama_sabado_r_no`
No vengas, ma.

`sms.mama_sabado_no`
> 19:52
Ya estoy en la terminal.
```

Un cliente (la familia, de paso; el nene saluda a Chiquito, que está atado enfrente y no para de ladrar hacia la banquina). Dos minutos de trabajo. A las 21:10, Chiquito se calla de golpe.

### 21:40 · El apagón (`sab_apagon`)

Se va todo: la estación, los faroles, las ventanas de enfrente, la baliza de la FM, el resplandor del pueblo. Quedan los relámpagos. Hace falta el estado de apagón propio (no `_luces(0.0)`).

```text
`sabado.irma_apagon`
> Doña Irma, a los gritos desde su puerta, con una vela.
¡Nico! ¡Se cortó en todo el pueblo! ¡Hasta el destacamento!
¡Cerrá y andate a tu casa, m'hijo!
```

Si el jugador va al generador (tiene pilas: las cambió el jueves): el bidón tiene nafta y el motor no arranca.

```text
`sabado.nico_bujia`
Falta el capuchón de la bujía. Lo arrancaron.
```

### 21:55 · El fijo (`sab_fijo`)

Suena el fijo en el shop a oscuras. Es la primera vez que Julián habla.

```text
`sabado.fijo_julian`
> Julián. Porteño. Habla bajo, se le corta la voz. No amenaza.
Nico.
Soy Julián.
Estoy enfrente. Te veo la linterna.

`sabado.fijo_julian_dos`
No cortes. No vine a hacerte nada.
Decime dónde está mi hermana y me voy.

`sabado.fijo_op_no_se`
No sé de qué me hablás.

`sabado.fijo_op_andate`
Andate, Julián.

`sabado.fijo_op_colgar`
> Cuelga.
…

`sabado.fijo_resp_no_se`
No me mientas. Por favor. No me mientas.

`sabado.fijo_resp_andate`
No me voy a ir.
```

No da puntos. Cualquiera sea la respuesta (o si no atiende en tres timbres): del otro lado de la ruta **se prenden los faros del auto gris**, apuntando al salón. Una silueta cruza por delante de la luz y viene.

**Sin objetivo en pantalla y sin marcadores**, como manda el diseño. Sólo pensamientos de Nico cuando el jugador se traba.

### La persecución · reglas

- **No se puede perder.** Que Julián lo vea nunca termina la partida: empuja a la arena siguiente y cuesta algo.
- **Detección** como medidor de 0 a 1 (no se muestra): sube dentro del cono de la linterna de Julián sin nada sólido en el medio; sube más si Nico corre a menos de ocho metros, si tiene una luz prendida o si un relámpago lo agarra en descubierto; baja agachado y dentro de un escondite declarado.
- **Regla que el jugador puede leer:** si el haz te toca, te está viendo. La linterna de Julián es una luz con sombra (la que libera el foco de la caja en el apagón) más un cono visible.
- **Agarres** (al llenarse el medidor y alcanzarlo a 1,5 m): forcejeo corto, Nico zafa siempre. **Primero:** pierde la linterna grande (rueda y se apaga). **Segundo:** se tuerce el tobillo; no corre más. **Tercero en adelante:** Julián ya no lo sostiene, pero la arena se da por cumplida.
- **El celular.** Si el jugador abre el Nokio o la libreta, el tiempo **no** se detiene (excepción como `presion`); la pantalla del Nokio cuenta como luz prendida.
- **Tiempo mínimo y máximo por arena**, para que dure unos diez minutos corra o se esconda.
- **Guardado:** un punto de control al entrar a cada arena. Retomar reproduce la entrada de esa arena; no se guarda adentro.
- **Chiquito**, atado enfrente, vuelve a ladrar cuando se rompe el vidrio y no para hasta la captura. Es lo único que se oye del pueblo.
- **Camila** aparece dos veces (sendero y tajamar), de espaldas, quieta. No cambia nada del sigilo salvo lo que el jugador quiera esquivar.

| Arena | Dura | Qué hace Julián | Qué puede hacer Nico | Tranca (mínimo) | Si se queda quieto (máximo) |
|---|---|---|---|---|---|
| **A. Estación** `sab_estacion` | 2:30 | 0:00 golpea el vidrio de la puerta. 0:25 alumbra por la ventanilla. 0:50 rompe el vidrio bajo de la puerta y entra. Ronda fija: pasillo 1, caja, pasillo 2, heladeras. Habla bajo. | Agacharse entre góndolas, tirar un objeto para distraerlo (`_golpe`, una vez), sacar la llave del gancho, abrir el depósito. | La llave del depósito está en el gancho de atrás de la caja (se enseñó el martes) y abrir tarda 2,5 s. | 2:30 se planta en la caja. 3:00 empieza a voltear góndolas, una por una. 3:30 lo encuentra: agarre, y Nico zafa hacia el depósito. |
| **B. Depósito** `sab_deposito` | 2:00 | Golpea la puerta de adentro. Sale y da la vuelta: se le ve la luz por abajo de la puerta de servicio. Vuelve. A 1:30, o apenas oye el candado, rompe la puerta de adentro y entra. Abre los armarios uno por uno, buscándolo. En el tercero está la mochila. **La revelación.** | Correr el pasador y abrir el candado de la puerta de servicio (8 s en total, con ruido) cuando la luz no está abajo de la puerta. Esconderse detrás de los tambores. | Pasador y candado. Afuera, la tranquerita está atada con alambre (3 s): mientras la desata, se oye todo por la ventana del depósito. | 2:00 termina los armarios y revisa los tambores. Agarre; Nico zafa por la puerta de servicio. |
| **C. Sendero** `sab_sendero` | 3:30 | Ya no habla bajo. Corre, se frena, barre con la linterna, escucha. Grita lo que sabe. Se tropieza. En la bifurcación duda y elige el tajamar. | A oscuras (conoce el camino: lo hizo dos veces). Escondites: la zanja de la tranquerita, abajo del tala caído, las matas de la bifurcación, el claro, la barranca. | El tala caído se pasa agachado. La niebla. El tobillo, si lo agarraron dos veces. | 3:30 a Nico se le escapa el aire que venía conteniendo (un sollozo, involuntario): Julián lo ubica y lo corre barranca abajo. |
| **D. Tajamar** `sab_tajamar` | 2:00 | Baja despacio. Sabe que no hay salida. Alumbra el paredón, el agua, la pasarela. | La pasarela tiene cadena y candado (6 s, con ruido de hierro). El agua: barro hasta la rodilla, no se avanza. El pajonal de la orilla. Volver por el sendero: viene él. | — | 2:00 va derecho al pajonal. **Captura.** |

Suma: unos diez minutos. El que corre llega antes a cada tranca y espera ahí, con él cerca. El que se esconde es desalojado por el reloj.

**En el claro:** ella está parada en el borde, de espaldas, mirando la tierra. Es el escondite más seguro de la arena C (queda fuera del sendero y el haz no llega), y para usarlo hay que agacharse al lado. No se da vuelta.

**En la pasarela:** ella está del otro lado de la cadena. De espaldas.

### Lo que dice Julián

```text
`julian.a_abrime`
> Arena A. Bajo, del otro lado del vidrio.
Nico. Abrime.

`julian.a_hablar`
Quiero hablar. Nada más.

`julian.a_kilometros`
Manejé setecientos kilómetros. Hablemos.

`julian.a_vieja`
Mi vieja no duerme desde el jueves.

`julian.a_conmigo`
> La esperanza. Es lo que hace insoportable todo lo demás.
Decime que está con vos.
Decime eso y me voy.

`julian.a_solo`
Te vi hablar solo en la ventanilla, Nico.

`julian.visto`
> Al llenarse el medidor, en cualquier arena.
¡Pará! ¡Pará, por favor!

`julian.b_abri`
> Arena B.
¡Abrí! ¡Abrí la puerta!

`julian.b_mochila_uno`
> LA REVELACIÓN. Tercer armario. Primero, casi sin voz. El campo se calla (`campo_sonoro.silencio`).
…No.

`julian.b_mochila_dos`
Esta es la mochila de Cami.
Se la regalé yo.

`julian.b_telefono`
> Sólo si el celular está adentro (guardado o sin mirar).
Y el teléfono. Tenés el teléfono.

`julian.b_mochila_tres`
¿Qué hace acá? ¡¿Qué hace acá, Nico?!

`julian.b_donde`
> Texto del dueño. Gritado. Se oye desde la tranquerita.
¡DECIME DÓNDE LA DEJASTE!

`julian.c_monte`
> Arena C. Gritos sueltos, uno cada quince o veinte segundos, nunca dos seguidos.
¡Dos días caminé este monte! ¡Dos días!

`julian.c_aviso`
¡Ella me avisó que iba a tu casa! ¡Me avisó!

`julian.c_acompanar`
¡Yo le dije que la acompañaba!

`julian.c_minuto`
¡«Es un minuto», me puso! ¡Un minuto!

`julian.c_pala`
> Sólo si el miércoles tapó.
¡Te vi salir de acá con una pala! ¡Con una pala, hijo de puta!

`julian.c_juro`
¡No te voy a hacer nada! ¡Decime dónde y me voy! ¡Te lo juro!

`julian.c_anios`
> Más bajo. En presente.
Tiene veinticuatro años, Nico.

`julian.d_no_hay`
> Arena D.
No hay por dónde, Nico. Ya está.
```

Pensamientos de Nico, sólo como empujón (a los 60 s sin avanzar dentro de una arena):

```text
`sabado.nico_gancho`
La llave. En el gancho.

`sabado.nico_luz_puerta`
Tiene la linterna pegada a la puerta. Esperá.

`sabado.nico_tranquera`
La tranquerita.

`sabado.nico_despues`
> Único pensamiento después de la revelación. No se repite.
Sabía que iba a venir.
```

### La captura (`sab_captura`)

Es **el lugar**, no un fallo. Lo atrapen en el pajonal, en la pasarela o en el barro, el forcejeo los lleva tres pasos hasta el pie del paredón (movimiento de cámara guiado). Julián lo tiene de la campera contra las piedras. La linterna se le cae y queda prendida, a dos palmos de la mano derecha de Nico. Por primera vez se le ve la cara: veintiocho años, llorando, con mocos. Chiquito, lejos, deja de ladrar.

```text
`sabado.julian_foto`
Acá.
Acá le sacaste la foto.
Mi vieja la tiene en la heladera.

`sabado.julian_telefono_agua`
> Sólo si el jueves lo tiró. El haz de la linterna caída lo alumbra al pie del paredón, en dos palmos de agua. Julián lo levanta, chorreando.
…Ese es el teléfono de Cami.
Lo tiraste al agua.

`sabado.julian_pregunta`
> «Te lo juro por mi vieja» es lo que Nico le escribió a ella el 28/10.
¿Dónde está?
Decime dónde está y te suelto. Te lo juro por mi vieja.

`sabado.op_entregarse`
> TACHADA si enfrenta es 0 o 1.
En el monte. Yo te llevo.

`sabado.op_negar`
> Disponible una sola vez. TACHADA de entrada si Julián tiene el teléfono mojado en la mano.
No sé de qué me hablás.

`sabado.op_huir`
> Es una acción, no una frase. TACHADA si enfrenta es 5 o 6.
Estirar la mano hasta la linterna.

`sabado.julian_negar`
Mirame.
Mirame a la cara y decímelo de nuevo.
Tenías la mochila en tu armario.
```

Después de negar, la pregunta vuelve con esa opción tachada. Siempre queda al menos una opción (ver tabla de puntos). **Gracia de dos segundos** antes de aceptar entrada y **ninguna opción apuntada de entrada**: hay que elegir con número o con clic, para que quien venía apretando la tecla de usar no elija sin leer.

## 11. Los dos finales

### ENTREGARSE

```text
`final.e_viva`
> Julián. No termina la primera.
¿Está…?
¿Está viva?

`final.e_no`
No.

`final.e_que`
> Después de cinco segundos de silencio. Lo suelta. Se sienta en las piedras.
¿Qué le hiciste?

`final.e_op_mate`
La maté yo. El jueves. En mi casa.

`final.e_op_irse`
No la dejé irse.

`final.e_op_perdon`
> SIEMPRE TACHADA. Ningún puntaje la habilita. No hay redención y la interfaz lo dice.
Perdoname.

`final.e_julian_minuto`
Ella me dijo que era un minuto.
Yo le dije que la acompañaba.

`final.e_telefono`
> Sólo si el celular de ella estaba en la mochila. Nico lo usa como prueba.
El teléfono es el de ella. Está todo ahí. Lo que le escribí.

`final.e_julian_telefono`
Ya sé lo que le escribiste. Los leí antes que la policía.

`final.e_caminar`
Levantate.
Caminá adelante.
```

El jugador camina sendero arriba, rengueando, con el haz de Julián en la espalda. Nadie habla. En el tala caído:

```text
`final.e_tronco`
Pasando el tronco. A la izquierda.

`final.e_aca`
Acá.

`final.e_prompt_ayudar`
Ayudar

`final.e_no_toques`
> Si el jugador aprieta. Julián ya está de rodillas, corriendo las ramas con las manos.
No la toques.
```

En el claro, ella está parada en el borde, de espaldas. El haz de Julián le pasa por encima y no hay nadie. **Es la última vez, y no es un alivio.**

Entre los troncos, del lado de la estación, luces azules. La voz de Gómez («¡Policía! ¿Quién anda?»). La voz de Sergio, una sola palabra: «¡Nico!». Funde a negro **antes** de que se vea nada en la tierra.

Tarjetas (cola `tarjetas`, hora y texto):

```text
`final.e_tarjeta_sergio`
> 22:41
Sergio había ido a Sampacho a decir lo que sabía. Volvió con ellos.

`final.e_tarjeta_domingo`
> Domingo 19/11 · 07:40
La sacaron a las siete y cuarenta de la mañana. La reconoció el hermano.
```

**Plano final** (`plano_final`, plano nuevo `patrullero`): amanece. Desde el asiento de atrás del móvil, estacionado en el playón. Volvió la luz: los tubos de la marquesina prendidos de día. Doña Irma en su puerta, con Chiquito de la soga. Sergio de espaldas, hablando con Gómez. Nadie mira al auto. En el bolsillo de la campera vibra el Nokio. Nico tiene las manos esposadas atrás: el teléfono aparece en pantalla, abierto en el mensaje, **con la tecla de responder vacía**.

```text
`final.e_sms_mintio`
> 19/11 07:52. Si el viernes contestó «No fui yo».
Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Me dijiste que no habias sido vos. Me lo dijiste a mi. Mamá

`final.e_sms_hijo`
> Si el viernes contestó «Soy tu hijo».
Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Me dijiste que eras mi hijo. No se que hago con eso ahora. Mamá

`final.e_sms_callo`
> Si el viernes no contestó.
Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Dicen tu nombre. No me contestaste y ahora entiendo por que. Mamá

`final.e_sms_dos`
> 07:53. Para todos. Último texto de la campaña dentro de la ficción.
Rezo por esa chica. Por vos no me sale.
```

Epílogo y pantalla final:

```text
`final.e_epilogo_edad`
Camila Iriarte tenía 24 años.

`final.e_epilogo_con_pruebas`
> Si el celular de ella estaba en la mochila, o si Nico no borró el hilo de su Nokio.
En 2008 a Nicolás lo condenaron a veintiún años por homicidio simple. Los mensajes fueron la prueba principal.

`final.e_epilogo_sin_pruebas`
> Si tiró el celular y borró el hilo. Evadir rinde, y el juego lo dice sin comentario.
En 2008 a Nicolás lo condenaron a trece años por homicidio simple. Los mensajes no aparecieron nunca.

`final.e_epilogo_ley`
La palabra femicidio entró al Código Penal argentino en 2012.

`final.e_nombre`
Dijo dónde estaba.

`final.e_frase`
No arregla nada.
```

**(Guion: los montos de pena y la figura legal hay que revisarlos con alguien que sepa de derecho penal antes de publicar. En 2006 el agravante por vínculo no alcanzaba a una ex pareja sin matrimonio; por eso «homicidio simple».)**

### HUIR

Al elegir, la mano de Nico se cierra sobre la linterna. No hay cinemática que lo haga por el jugador.

```text
`final.h_prompt_pegar`
Pegar

`final.h_julian_no`
> Al primer golpe.
No, Nic
```

- **Hay que apretar tres veces.** Entre una y otra el juego espera lo que haga falta.
- No se ve el golpe: la cámara es la de Nico y lo que se mueve es **el haz de la linterna**, que barre el paredón, el agua, el cielo. Se oye.
- Después del primero no hay vuelta a la pregunta. Si el jugador no aprieta más, Julián, aturdido, le agarra el tobillo y no lo suelta. El prompt sigue ahí.
- Después del tercero: la linterna queda alumbrando el agua. Silencio completo, diez segundos. **Ella no está en la pasarela. No vuelve a aparecer.** «Camila no aparece nunca» vale también para Nico.

```text
`final.h_prompt_bolsillos`
Revisarle los bolsillos

`final.h_prompt_agua`
Empujarlo al agua

`final.h_prompt_subir`
Subir

`final.h_prompt_arrancar`
Arrancar
```

El jugador vuelve solo por el sendero. El claro está vacío. La estación, a oscuras. Del otro lado de la ruta, el auto gris con los faros todavía prendidos y la puerta abierta. Adentro, sin que Nico diga nada: el mapa de rutas con las estaciones de la 8 tachadas una por una, la cámara, una frazada, un termo, y en el asiento del acompañante una pila de volantes con la cara de ella. En el parasol, la foto del paredón.

**Plano final** (plano nuevo `ruta`; sirve de base el `renault`): la ruta de noche desde adentro del auto. Empieza a llover. Sobre los volantes, el Nokio vibra y se le prende la pantalla.

```text
`final.h_llamando`
Mamá
llamando…
```

Tres veces. Funde a negro y **la vibración sigue** sobre el negro. Después, nada.

```text
`final.h_tarjeta_julian`
A Julián Iriarte lo encontraron el lunes 20 de noviembre en el tajamar de El Tala. Tenía 28 años.

`final.h_tarjeta_telefono`
> Sólo si el jueves tiró el celular: Julián lo tenía en la mano.
Tenía en la mano un teléfono que no era suyo. Por ese teléfono dragaron el tajamar nueve días. Al monte no entró nadie.

`final.h_tarjeta_mochila`
> Si el celular estaba en la mochila: quedó tirada en el depósito.
La mochila de Camila estaba en el depósito de la estación. La buscaron en la casa, en el tajamar y en el monte. Llovió hasta el lunes.

`final.h_tarjeta_madre`
La madre de Nicolás llegó a Río Cuarto el domingo a las siete. No la fue a buscar nadie.

`final.h_tarjeta_auto`
El auto apareció en Villa Mercedes, sin nafta.

`final.h_tarjeta_camila`
A Camila Iriarte la siguen buscando.

`final.h_nombre`
Se fue.

`final.h_frase`
Camila no apareció.
```

### Variantes por el celular de Camila

| El jueves | En la revelación (B) | En la captura (D) | ENTREGARSE | HUIR |
|---|---|---|---|---|
| **Lo guardó** (lo miró) | Julián lo encuentra en la mochila: `julian.b_telefono`. | Lo tiene en el bolsillo. «No sé de qué me hablás» sigue disponible una vez. | Nico lo ofrece como prueba (`final.e_telefono`). Epílogo con pruebas. | La mochila queda en el depósito. `final.h_tarjeta_mochila`. |
| **No abrió el armario** | Igual que arriba. | Igual. | Igual, pero sin `final.e_telefono`: Nico no sabe decir qué hay ahí. Epílogo con pruebas. | Igual. |
| **Lo tiró** | La mochila sola. | El haz lo alumbra en el agua: `sabado.julian_telefono_agua`. «No sé de qué me hablás» sale tachada. | Sin teléfono como prueba. Epílogo con pruebas sólo si no borró el hilo de su Nokio. | Se va al agua con Julián. `final.h_tarjeta_telefono`: buscan en el lugar equivocado. |

Ningún final tiene frase de agradecimiento. Después de la pantalla final van los créditos y `ayuda.linea`.

## 12. Cómo se siembra el giro sin trampa

Regla: todo lo que el jugador necesita para saberlo **estuvo en pantalla antes** y dicho con verdad. Lo que cambia al rejugar es cómo se lee.

| Día | Señal | Primera vez se lee | Al rejugar |
|---|---|---|---|
| Prólogo | «Con el auto cargado». «De lo otro, ahora no.» | Una mudanza. Un duelo. | Lo que cargaba. |
| Mar | El Nokio apagado «desde el jueves». | No quiere hablar con la ex. | El jueves 9. |
| Mar | La mochila: «Acá no la dejo». «Es… sí. Eso.» | Es lo único que trajo. | No es de él. |
| Mar | Chiquito no se va del baúl. «Herramientas.» | Un perro pesado. Un chiste de Sergio. | Qué viajó en ese baúl. La pala es una herramienta. |
| Mar | «¿Y no vino?» / «Cortamos.» | Charla de vecina. | Vino. |
| Mar | Tres mensajes de Cami sin abrir y un mensaje de voz. «Ahora no.» | No quiere remover. | Son de la vereda. |
| Mar | La madre: «Dejala tranquila». | Consejo de madre. | — |
| Mar | El fijo: dice dos frases y cortan. | Equivocado. | Alguien necesitaba oírle la voz. |
| Mié | «Julián no es amigo mío.» | Un cobrador, un ex amigo. | El hermano. |
| Mié | Conoce el sendero sin mirar: «Por abajo del tala caído». Tarda en querer ir. | Se crió ahí. | Lo hizo el viernes, de noche, cargado. |
| Mié | «Desde la semana pasada» el perro le tiene idea al monte. | Cosas de perros. | Desde el viernes 10. |
| Mié | Chiquito gruñe a los pasos y no mira la figura. | Un susto doble. | Uno era real. |
| Mié | La pala con barro seco en el baúl. | Rara, nada más. | El barro es del viernes. |
| Mié | La clienta se tapa el cuello. «Es un minuto.» La llave nunca salió del gancho. | Una mujer rara. | Su cara, su pañuelo, su frase. |
| Jue | La foto de la tele es la clienta. «Esa foto se la saqué yo.» | Era la novia. Qué horror. | — |
| Jue | El borrador: «Cami perdoname. Yo no q», guardado el 09/11 a las 21:52. «Eso lo escribí yo.» | No pudo pedirle perdón por la pelea. | La hora. |
| Jue | Tiene el teléfono de ella. «Está apagado. Desde el jueves.» | Se lo habrá olvidado al irse. | Lo apagó él. |
| Jue | «Si andabas solo o con una chica.» | Un celoso. | Un hermano que todavía espera. |
| Jue | El candado de la casilla abierto. Las pisadas en el sendero. | Alguien ronda. | Julián la busca a ella. |
| Vie | La foto 2: Nico le habla a nadie. «Ahí estaba ella. En la foto no está.» | Mala foto. | — |
| Vie | «¿Dónde está?» atrás de la foto del baúl. | Una amenaza. | Una pregunta. |
| Vie | Sergio: «¿Vos qué día llegaste?». | Frío porque sí. | Hizo la cuenta. |
| Vie | Chiquito no le ladra a la figura del surtidor; el monitor muestra el playón vacío. | — | — |
| Sáb | La nota: «a Sampacho». «El lunes no hace falta que vengas.» | Lo echaron. | La comisaría. |
| Sáb | Julián: «Decime que está con vos». | El que acecha miente. | El que acecha es la víctima. |

**Lo que Nico nunca dice** (para revisar clave por clave, a mano, todo `nico.*`, `cierre.*` y la libreta): que no sabe dónde está, que espera que aparezca, que no hizo nada, que la extraña. Tampoco se asusta «de Julián» en voz alta: lo evita.

**La libreta** sigue la misma regla. Nico anota el trabajo con cuidado (precios, la llave en el gancho, los pasos del generador) y lo otro lo empieza y lo tacha. Hace falta una marca de renglón tachado en la hoja Personal (propuesta: `~~texto~~`).

```text
`libreta.martes`
Súper 1,889. Gasoil 1,439. La llave del depósito, en el gancho.
Llamar a mamá.

`libreta.miercoles`
Chiquito se mete al monte.
~~Cami~~

`libreta.jueves`
Generador: bidón, llave de paso, cebador, tirar. Palanca de abajo.
~~El teléfono~~

`libreta.viernes`
Gomas: lunes.
~~Decirle a mi vieja~~

`libreta.sabado`
> La hoja del sábado no tiene nada escrito.
```

## 13. Puntos: enfrentar o evadir

Invisibles. No miden ser bueno: miden si Nico mira lo que hizo o lo tapa. Se derivan de banderas en `datos` (no hay contador acumulado): `enfrenta()` cuenta las seis. Nunca van al HUD ni a la libreta; a `ritmo.csv`, con ids neutros (`d1` a `d6`).

| # | Día | Decisión | Bandera | ENFRENTA (+1) | EVADE (0) | Si no hace nada |
|---|---|---|---|---|---|---|
| 1 | Mar | La madre pregunta si fue por la plata o por Cami | `madre` | «Por lo de Cami. No quiero hablar.» | Mentir («quedamos bien») o cortar | Evade |
| 2 | Mié | Sergio: «¿de qué te escapás?» | `sergio` | «De una mujer.» | «Debo plata» o el chiste | Evade (12 s) |
| 3 | Mié | La pala, de noche | `tapar` | No volver | Volver a tapar | **Enfrenta** |
| 4 | Jue | La noticia en la tele | `noticia` | Subir el volumen | Cambiar de canal | Evade |
| 5 | Jue | El celular de ella | `celular_cami` | Mirarlo y guardarlo | Tirarlo al tajamar | Evade (`sin_mirar`) |
| 6 | Vie | Los mensajes de Cami | `mensajes_cami` | Abrirlos | Borrarlos | Evade (`cerrados`) |

No puntúan, pero quedan guardadas y cambian texto: las respuestas a la madre del miércoles, jueves, viernes y sábado; «¿Quién te anda buscando?»; «Es ella»; el volante; atender o no el fijo; quién prendió el Nokio.

### Qué habilita y qué tacha

| `enfrenta()` | En el tajamar | Sentido |
|---|---|---|
| 0 o 1 | **ENTREGARSE tachada.** Queda HUIR (y negar, una vez). | El que no miró nada en cinco días no puede decirlo en voz alta. |
| 2, 3 o 4 | Las dos abiertas. | Elige el jugador. |
| 5 o 6 | **HUIR tachada.** Queda ENTREGARSE (y negar, una vez). | El que miró todo no puede hacerlo de nuevo. |

- **Siempre queda una opción**: cada rango deja abierta ENTREGARSE o HUIR, y negar no cierra ninguna de las dos.
- **La decisión la ejecuta el jugador** aun con una sola abierta: la tachada se ve, y hay que apretar la otra (tres veces, en HUIR).
- El jugador que no toca nada opcional llega con 1 (la pala, por omisión) o 2: cae en HUIR obligado o en el borde. Es a propósito: no hacer nada es evadir.
- De las 64 combinaciones, 7 dejan sólo HUIR, 7 sólo ENTREGARSE y 50 las dos. La prueba las recorre todas.
- Otras tachadas: «Es ella» (viernes) si no escuchó la noticia; «No sé de qué me hablás» si tiró el celular; «Perdoname», siempre.

## 14. Adaptación a 2006

| Lo de hoy | En el juego |
|---|---|
| Chat con historial | La **bandeja de SMS** del Nokio y, el viernes, el **hilo** de Cami: recibidos y enviados intercalados con fecha y hora, cada uno de hasta 160 caracteres, él sin tildes. |
| Mensajes sin leer con vista previa | La fila **«Cami (3)»** que no se abre: «Ahora no.» El jugador ve que están y que él no los toca. |
| «Escribiendo…» | **Borradores.** Un mensaje de Nico a Cami, sin terminar, guardado el 09/11 a las 21:52. El jueves, en el corte de luz, el cursor lo sigue escribiendo solo y lo borra. El borrador es real; el cursor, no. |
| Notas de voz | La **casilla de mensajes** (*555), con el aviso de la compañía por SMS. Se lee letra por letra, con pips y filtro de teléfono; el texto se muestra siempre, con o sin subtítulos. |
| Llamadas perdidas | El SMS **«Te buscaron»** de la compañía, que lista quién llamó con el teléfono apagado. |
| «Visto», «en línea», última conexión | «El celular al que usted llama se encuentra apagado» al marcar a Cami desde la agenda. |
| Fotos por mensaje | **Copias reveladas** 10×15 en un sobre de laboratorio de Río Cuarto, dejadas en la bandeja de la ventanilla, con birome atrás. Nada de MMS: el LCD del Nokio es de dos tintas. |
| Publicación de búsqueda en redes | El **volante fotocopiado** con cinta en el surtidor, y el **noticiero** en la tele del shop. |
| Ubicación, rastreo | Un **mapa de rutas** con las estaciones tachadas y un locutorio: Julián llamó a todas y escuchó quién atendía. |
| Videollamada, la voz de alguien lejos | El **fijo**, que anda sin luz. El martes corta; el sábado habla. |
| Cámara del teléfono | Una **cámara de rollo con flash**. El flash en el monte es el susto; la foto llega dos días después. |
| Grupo de vecinos | Doña Irma, la tele prendida toda la noche y el teléfono público del kiosco de Elvira. |

Cosas que no existen y no se escriben: WhatsApp, MSN en el celular, mail, redes, 911 en el pueblo (es el 101), Línea 144 dentro de la ficción.

## 15. Lo que queda para confirmar

1. **Título:** «Ahora no».
2. **Nombres:** Camila y Julián Iriarte, Norma, doña Irma. Verificar que «Camila Iriarte» no sea el nombre de una víctima real y que el teléfono del volante no exista.
3. **La casa de los abuelos** como apertura jugable o como plano fijo.
4. **El auto de Nico** (sedán blanco) y que el final HUIR sea en el auto de Julián.
5. **El arma de HUIR es la linterna de Julián**, no el facón, y hay que apretar tres veces.
6. **«Perdoname» siempre tachada** en ENTREGARSE.
7. **Las penas del epílogo** y la tarjeta de 2012, con revisión legal.
8. **El hilo se lee en hoja completa**, no en el LCD.
9. **Umbrales de puntos** (0-1 / 2-4 / 5-6) y que la pala cuente como enfrentar por omisión.
10. **La laguna pasa a ser el tajamar** y el sendero cruza el monte del oeste; la pesca sale de la campaña.

## 16. Para pasar a `textos.md`

- Secciones nuevas en este orden: Prólogo, Martes, Miércoles, Jueves, Viernes, Sábado, Finales, y dentro de Interfaz «El celular de Nico» (`movi.*`, `sms.*`, `cami.*`) y «Cierres de día» (`cierre.*`). Reemplazan a Mañana, Tarde, Noche, Madrugada, Amanecer y Finales de El Desvío, en el mismo commit que borra el código que las usaba.
- Las claves van **literales** en el código (`Copy.t("sms.mama_jueves")`), no armadas por concatenación: si no, ni `herramientas/copy.py` ni `prueba_copy.gd` las ven.
- `cami.hilo` y `cami.casilla` son textos largos de una sola clave. Hay que sumar los prefijos `sms.`, `cami.`, `cierre.`, `final.` y `viernes.volante` a `PAPELES` de `prueba_estilo.gd`, y reemplazar ahí la regla sobre `pasado.rocio`.
- La guía de estilo de la cabecera de `textos.md` se reescribe con: la voz de Nico (omite, no miente), las dos capas (sección 4), que la madre no tiene tonada y escribe sin tildes, y que Julián y Camila son porteños. Se va el párrafo AMBIGÜEDAD sobre Beto.
- Los SMS de la madre y los de Nico van sin tildes ni signos de apertura **a propósito**: no corregirlos. Los de Camila llevan todo.
- Ningún texto de estas secciones nombra una tecla ni un monto en miles.
