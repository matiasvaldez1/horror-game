# Cinco días · guion de la campaña nueva (4.0)

Guion completo y jugable de la campaña que reemplaza a «El Desvío». Contiene **todos los spoilers**. Manda sobre `NICO.md` y `GUION-3.0.md`, que quedan como históricos de la 3.0: si algo de esos dos documentos contradice lo que dice acá (Nico no es culpable, nadie muere, Rocío, el Ruso, Beto), vale este. La biblia de personajes de la 4.0 es la sección «Quién es quién» de este archivo, hasta que `NICO.md` se reescriba con ella.

Los textos del juego están escritos como quedarían, en el formato de `juego/copy/textos.md` (clave entre comillas invertidas, sola en una línea; texto debajo; `>` son notas). Las claves son propuestas. Ningún texto escribe una letra de control: los prompts llevan sólo el verbo y la tecla la arma `hud.tecla()`.

Todo lo que acá figura como «decisión del dueño» viene dado y no se discute en este documento. Lo demás lo decidí yo y está marcado **(guion)** cuando conviene que alguien lo confirme.

Este guion y `CINCO-DIAS-TECNICO.md` describen **el mismo juego**. Donde los dos documentos se contradecían vale la tabla de la sección 0, que está firmada: ningún paquete de trabajo la reabre. Los ids de tramo, las claves de `datos` y las firmas de funciones son los del técnico; los textos, las horas y el orden de lo que pasa son los de acá.

## 0. Conciliación con el técnico

| # | Tema | Decía el guion | Decía el técnico | **Vale** |
|---|---|---|---|---|
| 1 | Tramos | 41 ids (`mie_llegada`, `mie_mate`, `mie_auto`…) | 23 ids | **Los 24 del técnico (§1.2).** Lo que acá era un tramo baja a `paso` del tramo que lo contiene. Cada título de escena de este guion dice su tramo y su paso. |
| 2 | Horas | Cierres entre 00:30 y 01:30 | Ningún día cruza la medianoche (D5) | **D5.** El turno va de 18:00 a un cierre entre 23:30 y 23:50. Ningún texto cita una hora posterior a las 23:59 del mismo día. |
| 3 | Tajamar | La laguna rebautizada (84, 162) | Un lugar nuevo y chico detrás del monte (D8) | **D8.** Tajamar nuevo al final del sendero, a 70 m de la tranquerita. La laguna de la 3.0 queda como laguna, cerrada con tranquera, fuera de la campaña. |
| 4 | Sendero | 150 m, claro a 95 m | 65 a 80 m | **70 m**, con el croquis único de la sección 2. |
| 5 | Dónde duerme Nico | La casa de los abuelos, jugable | Un catre en el depósito | **La casa, sin jugarla.** Es un plano fijo en la apertura del martes. Cada día cierra cuando Nico sube al auto (el viernes, cuando sale caminando del playón). No hay catre. |
| 6 | Doña Irma | Vive cruzando la ruta | Casa nueva al borde del fondo (S3) | **Cruzando la ruta**, en la casa que ya existe (`caserio.gd`). No se construye nada. |
| 7 | Clima del sábado | Relámpagos que suben la detección | Sin tormenta eléctrica (S4) | **Destellos de cielo, muy lejos, sin luz ni sombra** (los pinta el sombreador del cielo, no una `Light3D`). Sirven para orientarse. No tocan la detección. |
| 8 | La revelación | En el depósito, tercer armario, con la mochila | Al entrar a `sab_sendero` | **El depósito.** Es la única versión con objeto y con cara. La arena B deja de ser sistémica: es una escena guionada con un solo verbo. |
| 9 | Puntos | `enfrenta()` de 0 a 6, omisión en todo | Saldo de -6 a 6, tres decisiones que bloquean el cierre | **`enfrenta()` de 0 a 6**, las seis con valor por omisión. Y un cambio respecto de los dos (sección 13): **HUIR y ENTREGARSE no se tachan nunca**; los puntos tachan lo que Nico puede decir al entregarse. |
| 10 | Cómo mata en HUIR | La linterna de Julián, tres pulsaciones, sin fundido | El facón, fundido en el impacto | **La linterna, tres pulsaciones.** No depende de `manos.gd`. |
| 11 | Dónde se lee el hilo | Hoja completa (`hud.leer`) | En el LCD, modos `hilo` y `buzon` | **Hoja completa.** El Nokio suma dos modos (`opciones`, `confirmar`), no cuatro. |
| 12 | Claves de copy | `movi.*`, `cami.*`, literales en `Copy.t` | `sms.*`, `hilo.*`, `buzon.*`, guardadas como datos | **`sms.*`** (mensajes), **`hilo.*`** (el hilo de Cami, la casilla y el borrador) y **`movi.*`** sólo para la interfaz del aparato, que ya usa ese prefijo. La clave completa va escrita como literal, en `Copy.t("…")` o en `bandeja_datos.gd`. |
| 13 | Linterna de Nico | Con sombra, desde el miércoles | Sin sombra, se entrega el jueves | **Sin sombra, se la presta Sergio el miércoles.** El jueves no prende hasta cambiarle las pilas. |
| 14 | Agarres | Tres o más por arena | Dos por arena | **Dos por arena como mucho.** |
| 15 | Libreta en la persecución | Abierta, con el tiempo corriendo | No se abre | **No se abre.** El Nokio sí, con el tiempo corriendo, y su pantalla es luz. |
| 16 | La clienta del baño | 23:20, Nico solo | En `mie_turno`, con Sergio en la caja | **Con Nico solo**, en `mie_noche` (caja `nico`), a las 22:40. |
| 17 | Julián en la persecución | Rompe la puerta, voltea góndolas | Rondas fijas por listas de puntos | **Un grafo chico por arena** (técnico §3.11). Entra por el vidrio bajo; no rompe ni voltea nada más. |

Lo que este guion pedía de más y **se tacha** (no lo pidió el dueño y no tiene quién lo construya): la casa jugable; arrastrar ramas en el claro; el tablero con palanca de transferencia y el bidón con precinto; Sergio llegando en la chata; las góndolas volteadas y la puerta interior rota; la barranca y la zanja (el mundo es plano); los epílogos caminables (son planos de `plano_final.rodar`); el interior del auto de Julián con seis objetos (queda un plano con dos); las fotos sacadas de la partida (son arte fijo); la vela de doña Irma. Cada beat que queda tiene dueño en la matriz del técnico (§5.1).

## 1. Título y aviso

### Título de la campaña

| Opción | Por qué | Contra |
|---|---|---|
| **«Ahora no»** (recomendada) | Es lo que dice Nico cada vez que esquiva: los mensajes sin abrir, la mochila, la madre. El jugador lo lee veinte veces como cansancio. El viernes, si abre el hilo, descubre que la frase es de ella («Ahora no, Nico. Dame tiempo.») y que él se la apropió. El título cambia de sentido sin cambiar una letra. No adelanta nada. | Suena menos a «terror» en una vidriera. Se compensa con la marca: **MADRUGADA · Ahora no**. |
| «El tajamar» | El lugar donde termina todo y donde se sacó la foto. Sobrio, de género, fácil de recordar. | Promete un lugar y no un conflicto. |
| «Sin leer» | Los mensajes de Cami sin abrir; lo que el jugador tampoco quiso leer. | Más frío, y se confunde con un estado de interfaz. |

**Uso de la frase.** «Ahora no.» (`nico.ahora_no`) contesta sólo dos cosas en todo el juego: la fila de Cami y «Llamar *555». Ninguna otra negativa de interfaz la usa: si Nico no quiere llamar a Julián o borrar el borrador, cierra el teléfono sin texto. Si la frase se gasta en «no podés hacer eso», deja de ser de ella.

Claves: `menu.episodio` = «Ahora no»; `portada.lugar` y `prologo.lugar` = «Ruta Nacional 8, km 662  ·  El Tala, Córdoba» (no cambian); `final.gracias` se borra (ver finales: no se agradece nada después de esta historia; la pantalla final termina en los créditos sin frase).

### Aviso de contenido

Va antes del menú, **siempre que se empieza una partida nueva** (no depende de `ajustes.valores.calibrado`: quien jugó la 3.0 tiene que verlo igual; técnico §1.6). Tiene **dos niveles**, para avisar sin regalar el giro en la primera pantalla: el general se muestra siempre; el detalle se despliega sólo si el jugador lo pide, y avisa que adelanta la trama.

```text
`portada.aviso`
Esta historia tiene violencia contra una mujer, acoso, amenazas y una muerte violenta.
Nada de eso se suaviza.

Hay oscuridad, destellos de luz y sonidos repentinos.

Si hoy no es el día, cerrá el juego. Va a seguir acá.

`portada.aviso_detalle`
Ver detalle (adelanta la trama)

`portada.aviso_detalle_texto`
> Sólo si lo pide. Es el texto completo, con la palabra.
Esta historia trata sobre violencia de género y sobre un femicidio.

Hay acoso, amenazas escritas, una persona desaparecida y violencia física.
El crimen no se muestra.

`portada.aviso_seguir`
Empezar

`portada.aviso_salir`
Hoy no
```

Fuera de la ficción, en Pausa y en Créditos (texto actual, no de 2006; se localiza por país):

```text
`ayuda.linea`
Si vos o alguien cercano vive violencia de género: en Argentina, la Línea 144 atiende gratis las 24 horas. Ante una emergencia, llamá al número de la policía de tu provincia (911 o 101).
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
| Tajamar | **Nuevo y chico, detrás del monte de la estación** (conciliación 3). Un dique viejo: **paredón de piedra** de unos 14 m con una compuerta y una **pasarela** con cadena, un espejo de agua de 30 × 18 m, orilla de barro y un pajonal. Lo levantó la estancia vieja para regar; el pueblo lo usa de balneario en verano. En noviembre está bajo: se ve el barro al pie del paredón. La laguna de la 3.0 es otra cosa, queda del otro lado del pueblo y está cerrada con tranquera. | `tajamar.gd` (técnico §3.10). Reusa el agua y la neblina de `laguna.gd`. Sin pesca. |
| Sendero | **Nuevo.** Sale de la tranquerita detrás del depósito (junto a la casilla del generador) y cruza el monte hasta el paredón. **70 m** (croquis abajo). A los 22 m se abre a la izquierda **la huella vieja de la leña**; por ella, pasando un tala caído, está **el claro**. | La pieza de mundo más grande de la 4.0 (`fondo.gd`, técnico §3.9). Es la misma arena para el miércoles (perro), el jueves (el teléfono) y el sábado (clímax): se construye una vez y **todos** los jugadores la caminan entera antes de correrla a oscuras. |
| Reloj | **Reloj de la plaza**: una columna con reloj de cuatro caras frente a la capilla, parado desde hace años. Se ve por la ventana en el plano de apertura del martes. | Un hito chico en un lote de `afueras`. Marca las 8 y pico y nadie lo comenta: no significa nada, y si el jugador le encuentra sentido es cosa suya. |
| Estancia jesuítica | Los dos ranchos «de estancia» de enfrente (`afueras._estancia`) pasan a ser lo que queda del **Puesto del Tala**: un casco de piedra y adobe que en el pueblo dicen que fue puesto de los jesuitas. Un cartel de Turismo despintado lo afirma; la escritura dice otra cosa. Es ficticio: no se presenta como dato histórico de la zona real. El tajamar es obra de ese puesto. | Un cartel y dos líneas de vecinos. |
| Autovía | **No.** En 2006 la 8 ahí es de una mano por carril y el juego ya la tiene así (`playa._ruta`, `afueras._ruta`). Lo que la autovía aportaba (un lugar por donde se pasa sin parar) ya lo dan los camiones. | Ninguno. |
| Sierras con niebla | Niebla baja jueves y sábado por la densidad de niebla del entorno (`desvio_luz._bruma`). Subir un poco el telón de sierras al oeste. | Chico. |
| Nieve | **No** (ver fecha). | — |

#### Croquis del fondo (único; lo citan las misiones, la persecución y los finales)

Cotas en metros caminados desde la tranquerita. «Izquierda» y «derecha», siempre **bajando** hacia el tajamar. El mundo es plano: «bajar» y «el bajo» son el nombre que le da el pueblo, no un desnivel.

```text
 ESTACIÓN (depósito · casilla del generador · leña)
     │
   0 ┼ tranquerita (alambre, pasador)
     │
  22 ┼ BIFURCACIÓN ───── huella vieja de la leña (a la izquierda)
     │                        │
     │                     +8 ┼ tala caído (se pasa agachado)
     │                        │
  35 ┤ troncos gruesos    +18 ┼ EL CLARO
     │
  50 ┤ el bajo (matas, niebla)
     │
  70 ┴ PAREDÓN · compuerta · pasarela · pajonal · agua
```

- De la tranquerita al paredón: 19 s corriendo, 34 caminando, 74 agachado.
- De la bifurcación al claro: 18 m. Del claro al paredón, por el sendero: 66 m; en línea recta, unos cuarenta.
- Desde el sendero principal **el claro no se ve**: lo tapan el tala caído y el monte. Desde el claro se ven, entre los troncos, las luces de la estación.
- Viniendo del tajamar hacia la estación, la huella vieja queda a la derecha. Por eso ningún personaje dice «izquierda» ni «derecha» para ir al claro: dicen **«por la huella vieja, pasando el tronco»**.

Sin señal por lugar, no por hora: **en el sendero y en el tajamar el Nokio no tiene señal** (es un bajo). En la estación y en el pueblo hay señal de día y de noche. Los mensajes que se mandaron mientras tanto entran juntos al volver al playón. Esto reemplaza la regla vieja de «de noche no hay señal».

### Fecha: del martes 14 al sábado 18 de noviembre de 2006

**Decisión (guion): la fecha no se mueve.** El juego ya corre el martes 14/11/06 (`hud.gd:210`, `libreta.gd:443`), el almanaque pintado, los afiches con fecha y los precios son de noviembre. Los cinco días son:

| Día | Fecha | Clima | Sol |
|---|---|---|---|
| Martes | 14/11/06 | Calor pesado, tormenta fuerte de 19:45 a 21:15 con un parpadeo de luz | Se pone 19:50 |
| Miércoles | 15/11/06 | Despejado, barro y charcos; noche clara | |
| Jueves | 16/11/06 | Húmedo; niebla baja desde las 20:40 | |
| Viernes | 17/11/06 | Nublado, sin viento, sin grillos | |
| Sábado | 18/11/06 | Viento norte toda la tarde, destellos sin trueno muy lejos sobre la sierra (cielo, no luz), niebla en el bajo | |

El turno de Nico es de **18:00 al cierre** (puerta cerrada y ventanilla desde las 22:00; cierra entre las 23:30 y las 23:50). **Ningún día cruza la medianoche** (conciliación 2): la fecha de pantalla, la libreta y el Nokio no cambian de día a mitad de un turno. Las dos primeras horas de cada día tienen luz; después, tubos, linterna y la tele.

**Nieve:** en noviembre no nieva en las sierras de Córdoba y menos al pie de Comechingones. Para tener nieve habría que pasar a invierno (por ejemplo martes 11 a sábado 15 de julio de 2006). Qué implica, para que el dueño decida con los números a la vista:

- Se pierde la tormenta del martes y la del sábado: el invierno cordobés es seco. Sin tormenta no hay barro para las huellas del perro ni excusa para el parpadeo de luz y el apagón del pueblo (habría que inventar otra causa).
- Cambian `hud.gd:207-210`, `libreta.gd:443`, el almanaque, los afiches con fecha (el recital del 25/11), el salario de referencia de `PRECIOS-2006.md` (en julio era $ 630), las horas de sol de `desvio_luz.gd` (oscurece 18:25) y el paisaje sonoro (sin chicharras ni grillos; `campo_sonoro.gd` entero).
- Hay que construir nieve (partículas, suelo, escarcha, sierras blancas en el sombreador), que el mapa de mundo marca como inexistente, y medirla contra el presupuesto.
- A favor: oscurece antes, el frío justifica la campera y el aliento, y el tajamar con escarcha es una imagen fuerte.

Recomendación: **no cambiar de mes**. La niebla da el mismo servicio (poca visibilidad, linterna que no alcanza) y es gratis.

## 3. Quién es quién

### Nico

- Nicolás, 30 años (nació el 9 de enero de 1976), de Sarandí, Avellaneda. De Racing. Mecánico de motos. Alquila **un PH: el taller en la planta baja y el departamento en el primer piso**, con entrada por un pasillo y portero eléctrico. No hay portera ni encargado. **El apellido no se dice nunca en pantalla**; en el noticiero es «la ex pareja, un hombre de treinta años» y, al final, «Nicolás».
- De chico pasaba los veranos en El Tala, en la casa de los abuelos maternos frente a la plaza (la casa 128). Jugaba en el monte de atrás de la estación y se bañaba en el tajamar. Por eso conoce el sendero. En enero de 2006 llevó a Camila un fin de semana: le sacó una foto sentada en el paredón.
- No tiene deudas que importen. **Lo de la plata es la mentira que le dijo a la madre** para explicar por qué se fue de golpe y por qué no tiene que decirle a nadie dónde está. El Ruso, el pagaré y la carta documento de la 3.0 no existen más.
- Cómo era con Camila: atento, gracioso, celoso desde el principio. Le revisaba el teléfono. En agosto de 2006 le rompió una puerta al lado de la cabeza y juró que no pasaba más. El viernes 27 de octubre la agarró del cuello contra la heladera y la soltó. Ella se fue a la mañana siguiente. Nada de esto se cuenta en pantalla salvo por los mensajes del viernes («lo de anoche», «ya me lo juraste en agosto»).
- Cómo lo ve el jugador de martes a jueves: un tipo callado, prolijo con el trabajo, bueno con el perro, que no quiere hablar de su ex y al que alguien sigue. Todo eso es verdad.
- **Voz.** Porteño, seco, humor de costado, frases cortas. No dice «tengo miedo»: dice qué hacen sus manos. **Nunca le miente al jugador**: en pensamientos, libreta y cierres de día Nico **omite, corta o tacha**, pero no afirma nada falso sobre Camila. No dice «no sé dónde está», no dice «ojalá aparezca», no dice «yo no hice nada». Dice «Ahora no». Las mentiras a otros personajes existen, pero son **opciones que elige el jugador**, nunca texto automático.
- **Tres reglas de redacción que salen de ahí** (se revisan clave por clave, sección 12): (1) **No finge ignorancia.** Desde el miércoles a las 18:12 sabe que Julián lo busca: de ahí en más, para lo que hace Julián no escribe «un tipo» ni «alguien»; omite el sujeto («Preguntaron…», «La llave estaba baja»). (2) **No niega lo que el jugador vio.** Si la foto estuvo en pantalla, el cierre no dice «no la miré»: dice qué hizo él («Cambié de canal»). (3) **Lo que ve de Camila lo cuenta con verbos de percepción y sin un sustantivo que la vuelva una desconocida**: no «una mujer pidió el baño» sino «Pidió el baño». No afirma sonidos ni presencias que no existieron como hechos del mundo.
- Lleva encima: el Nokio (apagado desde el jueves 9), las llaves del auto, la libreta, el facón del padre (herramienta; ver «Facón»).
- Tiene auto: un sedán blanco viejo, con el baúl que no cierra bien **(guion: sumar `"nico"` a `desvio_auto.DATOS`; la bici roja queda en la estación como bici de Sergio)**. Lo necesita la historia: en ese baúl vino Camila. **El baúl no se nombra ni se muestra hasta el cierre del miércoles**, cuando se abre con la pala adentro.

### Camila

- Camila Iriarte, 24 años, de Wilde. Vivía con la madre (Norma) y el hermano hasta noviembre de 2005, cuando se fue a vivir con Nico; volvió a lo de la madre el 28 de octubre de 2006. **(Nombre y apellido provisorios. Antes de publicar, verificar que el nombre completo no coincida con el de una víctima real.)**
- Trabajaba de mañana en una veterinaria de Avellaneda y cursaba de noche un terciario. Los perros la seguían. Conoció a Nico en 2004, cuando le llevó la moto al taller.
- En el Nokio de Nico es «Cami».
- El jueves 9 de noviembre llevaba campera de jean, un pañuelo al cuello y **una mochila bordó** que le había regalado el hermano. Llovía.
- **No aparece muerta en ningún momento. Está desaparecida.** Para el mundo, hasta el final. Lo que el jugador ve de ella son tres cosas, y sólo tres: su foto (noticiero y volante), sus mensajes (si los abre) y la figura que ve Nico, que no es ella.

### Julián

- Julián Iriarte, 28 años, hermano mayor de Camila. Electricista de mantenimiento en una fábrica de Avellaneda. Vive con la madre. Nunca le pegó a nadie.
- Vio los mensajes de Nico el 7 de noviembre: se los mostró ella, en la cocina. El 9 se ofreció a acompañarla y ella le dijo que no hacía falta, que era un minuto. Eso es lo que no se perdona.
- **La noche del 9.** A las 21:00 empezó a llamarla; a las 21:10 el teléfono de ella dio apagado. A las 22:40 fue al PH de Nico, a diez minutos de Wilde, y tocó el portero: nadie contestó, no había luz arriba y **el auto blanco ya no estaba** en la puerta del taller. Llamó a Nico hasta las 03:40 (las cinco perdidas del aviso). Se quedó con eso: se fueron juntos.
- Hizo la denuncia con la madre el viernes 10. En la comisaría les dijeron que era mayor de edad, que esperaran, que a lo mejor se había ido con el novio. Era lo mismo que él había visto: el auto no estaba. **Julián se agarró de eso**: hasta el viernes 17 a la mañana quiere creer que Camila está con Nico, viva, en Córdoba. Por eso mira y no entra: busca verla a ella. Por eso pregunta en el pueblo si el chico nuevo anda «solo o con una chica». Por eso el jueves baja la llave del pilar de luz: para ver quién sale.
- **El viernes 17 deja de esperar** (la sangre en el departamento). No vuelve a la policía porque la policía ya le dijo dos veces que esperara y porque no tiene qué llevarle: una foto de un tipo con una pala no es un lugar. Lo que hace desde ahí (las fotos, las gomas, el volante) es para que Nico **camine**: quiere que lo lleve. El sábado ya no pide la verdad: pide que le mientan.
- Auto: un sedán gris oscuro, viejo, con la chapa tapada de barro (el modelo `"noche"` de `desvio_auto.gd`, sin cambios). Duerme adentro. Lleva **la réflex vieja del padre** (lente luminoso, rollo de 800: fotos granuladas y movidas, sin flash salvo una vez), un mapa de rutas con las estaciones de la 8 tachadas y los volantes que fotocopió la madre.
- En el Nokio de Nico está agendado como «Julián». La madre de Nico lo conoce de dos cumpleaños y cree que son amigos.
- **Su teléfono.** Tiene el celular apagado toda la semana para que la madre no lo ubique ni lo haga volver. A su casa llama desde el teléfono público del kiosco de Elvira. El viernes le compra a Elvira una tarjeta; el sábado prende el celular para una sola llamada.
- Habla porteño. El sábado no amenaza: ruega, se quiebra y grita. Es más torpe que Nico y le tiene miedo.

### La madre

- Delia, 61 años, viuda, costurera. Vive en Sarandí, en la casa de siempre. **Nunca volvió a El Tala** (cambia respecto de la 3.0): la casa de sus padres está cerrada desde 2002. En el juego nunca se la ve ni se la oye salvo por teléfono; para el jugador es «Mamá».
- Escribe SMS cortos, sin tildes y sin signos de apertura cuando está apurada, y firma «Mamá» cuando el mensaje es grave.
- Sabe que Nico está en El Tala y le pidió a Sergio el trabajo. Cree lo de la deuda. Por eso, cuando Julián llamó, dijo «en Córdoba» y no dijo el pueblo. **Y por eso el jueves, cuando va la policía, hace lo mismo: Córdoba sí, el pueblo no, «como me pediste».** Lo cubre sin saber qué cubre. Es lo que deja a la policía sin dirección hasta el sábado.
- Le cree hasta el viernes a la tarde. El sábado a la tarde le da el pueblo a la policía y saca pasaje: va porque ya no puede seguir callando.

### Sergio

- Sin cambios de base: cordobés, dueño de la YPN del 662 desde 1987. En 1989 Osvaldo, el padre de Nico (camionero, murió en diciembre de 2001), le salió de garante y le fió tres meses de gasoil. Le da el trabajo a Nico **por Osvaldo**.
- En enero conoció a Camila: cargaron nafta, ella le compró un alfajor a Chiquito. Sólo la nombra si Nico le da pie (miércoles) y, de costado, el viernes.
- Martes y miércoles: cálido, enseña, hace chistes. Jueves: igual, apurado. **Viernes: vio el noticiero del mediodía** (la foto, «la ex pareja, un hombre de treinta años que no se presentó a declarar»). No está seguro. Habla poco, no lo mira, se va temprano. Sábado: no está; se fue a Sampacho, a la comisaría.
- Tonada cordobesa sutil.

### Doña Irma y Chiquito

- Doña Irma, 70 y pico, viuda, vive en la casa del oeste, cruzando la ruta (la que tiene la tele prendida toda la noche, `caserio.gd`). Usa el actor `vec_peaton`. Conoció a la abuela de Nico («la Chola»). No duerme: mira tele y mira por la ventana. Es la testigo del pueblo: ve el auto gris, habla con el forastero, reconoce a la chica del noticiero. Trata a Nico de vos; él a ella de usted.
- Chiquito es **de ella**, aunque come y duerme en la estación (la cucha del playón queda donde está). No le hace caso a nadie. El martes le huele **la mochila bordó** a Nico y no se le despega (es el olor de ella, y a ella la conocía: «Le caía bien al Chiquito»). El miércoles se mete al monte y escarba. El viernes se vuelve a escapar para el mismo lado; **doña Irma lo ataja en la tranquerita**, antes de que entre, y lo ata. El sábado, atado, ladra hacia donde está Julián.

### Qué pasó en Buenos Aires

| Cuándo | Qué | Quién lo sabe |
|---|---|---|
| Vie 27/10, noche | Nico agarra a Camila del cuello contra la heladera. La suelta. | Ellos dos. Ella se lo cuenta a Julián el 7/11. |
| Sáb 28/10, 11:00 | Camila se va a lo de su madre con lo que puede cargar. Deja una caja. | Norma, Julián. |
| 28/10 al 8/11 | Mensajes de él: ruega, vigila, insulta, pide perdón, amenaza. Ella contesta poco. La espera a la salida del trabajo y en la esquina de la casa. | Camila guarda todo. Julián los lee el martes 7. |
| Mié 8/11, 21:14 | Nico le escribe que tiene razón, que vaya a buscar la caja el jueves a las 8, **sola**. Ella acepta: «Es un minuto». | Ella le avisa a Julián. Él se ofrece a ir. Ella le dice que no, que es un minuto. |
| Jue 9/11, 19:31 | Camila sale de su casa. Llueve. | Norma la ve salir. Es lo último. |
| 19:52 a 19:58 | Tres SMS desde la vereda («Estoy abajo»). Nico no contesta ni baja. | Quedan **sin abrir** en el Nokio. |
| 20:01 | Ella lo llama; salta la casilla. Deja un mensaje de 38 segundos mientras él le habla por el portero. Sube. | Queda en la casilla de voz. |
| 20:05 a 20:30 | Discuten. Ella quiere irse. Él cierra la puerta. La mata con las manos. | Nico. |
| 21:10 | Él apaga el celular de ella, que no paraba de sonar (Julián). | — |
| 21:52 | Empieza a escribirle un mensaje al teléfono de ella y no lo termina. Queda en Borradores. Apaga el suyo. | — |
| 22:10 | Carga el auto **adentro del taller**, con el portón cerrado: ella, la mochila, un bolso. Sale por la 8. | Nadie. |
| 22:40 | Julián toca el portero de Nico. Nadie contesta. El auto blanco ya no está. | Julián. Explica las cinco perdidas y el «se habrá ido con el novio». |
| 22:50 | Suena la alarma del teléfono de ella (la de los jueves: «El último 17»), apagado, dentro de la mochila, en la ruta. | Nico. |
| Vie 10/11, 06:10 | Llega a El Tala amaneciendo, después de ocho horas de ruta. Entra a la casa de los abuelos con la llave de la maceta. | Doña Irma ve un auto blanco. |
| Vie 10/11, mañana | Norma y Julián hacen la denuncia en Wilde. «Esperen.» | — |
| Vie 10/11, 23:30 | Con la pala del galpón, la entierra en el claro del monte, donde jugaba de chico. A unos cuarenta metros en línea recta del paredón donde le sacó la foto. | Nico. |
| Sáb 11/11 | Llama a la madre desde el teléfono público del kiosco: que debe plata, que no le diga a nadie dónde está, que le pida trabajo a Sergio. | Delia, Elvira (lo vio llamar). |
| Dom 12/11, mediodía | Delia llama a Sergio. | — |
| Dom 12/11, tarde | Nico vuelve a llamar a la madre desde el kiosco: Sergio lo espera el lunes. A las 18:15 ella le manda un SMS que él no ve (teléfono apagado). | Delia. |
| Lun 13/11, tarde | Nico pasa por la estación. «Empezás mañana.» | Sergio. |
| Lun 13/11, 22:15 | Julián llama a Delia: que no lo ubica a Nico. Ella: «Está en Córdoba, trabajando en una estación de servicio. Más no te puedo decir, querido». Julián se acuerda del pueblo del tajamar, «pasando Río Cuarto, por la 8», pero no del nombre. | Julián. A Delia le queda dando vueltas: por eso el martes pregunta «¿por la plata o por lo de Cami?» y recién el miércoles lo cuenta. |
| Mar 14/11, desde las 20:00 | Julián llama desde un locutorio de Wilde a todas las estaciones de la 8 al oeste de Río Cuarto y escucha quién atiende. | — |
| Mar 14/11, 22:50 | Atiende Nico: «YPN, buenas noches… ¿Hola?». Julián corta. | **Primer susto real.** |
| Mié 15/11, 05:00 | Julián sale para Córdoba. Llega a las 15:30. | — |
| Jue 16/11 | La policía de Buenos Aires va a lo de Delia. Ella dice que Nico está en Córdoba, **no dice el pueblo**. La familia sale en el noticiero. Julián camina el monte y, a la noche, baja la llave del pilar de luz de la estación para ver quién sale. | Todo el país, salvo Nico si cambia de canal. |
| Vie 17/11, mañana | Allanan el departamento de Nico. Hay sangre en el baño y en el marco de la puerta. Julián llama a su madre desde el teléfono público del kiosco y se entera. Le compra una tarjeta a Elvira. | **Julián deja de esperar.** Elvira lo vio. |
| Sáb 18/11, tarde | **Delia le da el pueblo a la policía.** Sergio declara en Sampacho. Delia saca pasaje. | De ahí sale el patrullero que llega a las 22:10. |
| Sáb 18/11, 21:15 | Se corta la luz en todo el pueblo (el viento norte: una línea caída; no lo hizo nadie). | — |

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
| Elvira | **Se queda.** Su kiosco tiene el teléfono público: desde ahí llamó Nico el sábado 11 y el domingo 12, y desde ahí llama Julián a su madre. El viernes le vende a Julián una tarjeta de celular. Sabe más de lo que dice. |
| Tito (gomero) | **Se queda.** El viernes mira las cubiertas: «Esto no es un clavo». No tiene cuatro gomas hasta el lunes. |
| Aníbal (verdulero) | **Se queda** como primer cliente del martes (gasoil para la chata). |
| Don Oscar, la familia, el viajero, el camionero | **Se quedan** como clientes sin trama, uno o dos por día. |
| Gómez (destacamento) | **Se queda.** Aparece en ENTREGARSE. |
| Chiquito | **Cambia de dueña** (doña Irma) y de función (encuentra el lugar). |
| El aullido, la flecha, la cantera, la cinta, la planilla, las fotos de Elvira | **Se van.** |
| El facón del padre | **Se queda como herramienta** y nada más (un precinto, una soga). No amenaza ni hiere a nadie. No es el arma del final HUIR: matar con el cuchillo del padre le daría una épica que esta historia no tiene. `facon.gd` pierde `amenazar`, `trabar`, `asedio` y `epilogo`. |
| Casa 128 | **Cambia**: es la casa cerrada de los abuelos. Muebles con sábanas, un colchón en el piso. Sin madre (`casa_nico.gd` se borra). **No se juega**: es el plano fijo de apertura del martes y una foto del sobre del viernes. La puerta no abre. |
| La laguna, el muelle y la pesca | **Quedan fuera de la campaña**, cerrados con la tranquera. La laguna no es el tajamar. |

## 4. Las dos capas de sustos

Regla general: **nada sobrenatural**. Hay dos clases de sustos y nunca se mezclan en el mismo minuto de juego. **Única excepción, la misión del perro:** dentro de una misión las dos capas pueden compartir tramo, pero nunca el mismo plano ni los mismos 60 segundos, para que el jugador aprenda que son dos cosas.

En la 4.0 **todos los sustos son de guion**: los dispara el día en su paso. No hay planificador de sustos sueltos (técnico §3.8).

### Capa real · Julián

1. **Deja rastro que otro puede confirmar.** Huellas de cubiertas, una colilla, pisadas de zapatilla, un vecino que lo vio, un objeto que queda (fotos, volante, cubiertas tajeadas).
2. **Las cámaras lo registran cuando entra en cuadro.** El viernes, la Cámara 2 del monitor (el costado del depósito) lo muestra agachado junto al auto de Nico. La banquina de enfrente no la toma ninguna cámara: ahí el rastro son las huellas, una colilla y lo que vio Cacho.
3. **Se acerca un escalón por día**: martes, la voz por teléfono; miércoles, el auto del otro lado de la ruta y pasos a treinta metros; jueves, pregunta en el pueblo y baja la llave del pilar de luz; viernes, toca las cosas de Nico a diez metros de él; sábado, entra.
4. **No le habla a Nico hasta el sábado.** Su primera palabra es por el fijo.
5. Nunca hace nada que un electricista de 28 años desesperado no haría, **y todo lo que hace tiene un motivo que él mismo dice el sábado** (la luz del jueves, las gomas, por qué no fue a la policía). No es un asesino ni un fantasma: se le cae la linterna, se tropieza, llora.

### Capa culpa · Camila

Lo que ve Nico **no es ella**. Es lo que Nico no puede dejar de ver.

1. **De martes a viernes, sólo cuando Nico está solo**: ningún personaje a la vista ni a menos de veinte metros, ningún cliente en el playón. **El sábado aparece con Julián presente**: el haz de Julián la atraviesa y él no reacciona (regla 6). Es la demostración más clara de que nadie más la ve. El perro no cuenta como testigo: no la mira nunca.
2. **No deja rastro que dure ni que otro confirme.** Lo único que deja son pisadas mojadas, que desaparecen cuando Nico deja de mirarlas. No abre una puerta, no prende una luz, no deja una canilla goteando. El baño que «pidió» estaba con llave, y la llave nunca dejó el gancho o la mano de Nico.
3. **Ninguna cámara del mundo la registra.** No se dibuja en el monitor (ninguna de las dos cámaras) ni sale en las fotos de Julián. El que mire el monitor mientras ella está junto al surtidor ve el playón vacío. Las vistas de Nico (su cámara y los reflejos que él ve) sí la dibujan: empapada, con un charco a los pies, se refleja.
4. **No dice nada nuevo.** Sólo frases que Nico ya le leyó o le oyó: «Es un minuto.» (miércoles) y «Dejá la puerta abierta.» (viernes). Nada más en toda la campaña. El jugador puede verificarlo el viernes en el hilo y en la casilla.
5. **No toca, no corre, no persigue, no grita.** Está quieta y está donde no tendría que estar. Sin golpe de música. El recurso es el silencio (`campo_sonoro.silencio`) y que se vaya cuando la vista se mueve.
6. **Julián no la ve y ella no reacciona a Julián.**
7. **Está como estaba el jueves 9**: campera de jean, pañuelo al cuello. El miércoles, seca y con el pañuelo puesto. El viernes, empapada, sin pañuelo, con las marcas. El sábado, de espaldas.
8. **Después del final HUIR no aparece más.** En ENTREGARSE, sí: una vez.
9. **Si algo del mundo cambia cerca de ella, tiene dueño mundano y no lo hace ella.** El tubo del surtidor que parpadea el viernes es un tubo viejo: lo dispara el día por la corriente, queda anotado como hecho real y cualquiera lo vería.

El caso límite son las pisadas mojadas del miércoles: doblan la esquina del edificio y llegan hasta la puerta del baño, que está cerrada. No vuelven. Se dibujan en la capa de culpa (no con `g.ensuciar`: no son suciedad) mientras Nico está en el pasillo; cuando vuelve con el trapo, o diez segundos después de darles la espalda, **el piso está seco**. No se pueden trapear porque no están.

### El mensaje que se escribe solo

La adaptación a 2006 de «escribiendo…» (ver sección 14) junta las dos capas a propósito: el borrador existe (real, lo escribió Nico el 9/11 a las 21:52) y que el jueves aparezca en pantalla también tiene dueño (el aparato viajó sin bloqueo en el bolsillo). Lo que hace el cursor, no: eso es culpa.

## 5. Cómo se juega un día

Cada día dura entre 14 y 20 minutos y tiene la misma forma, para que el jugador aprenda el ritmo y note cuando se rompe:

1. **Llegada** (18:00, con luz): Sergio o su ausencia, el mensaje del día de la madre.
2. **Trabajo**: una o dos tareas cortas y un cliente. Es el descanso entre sustos.
3. **La misión del día**: una sola, de 4 a 6 minutos, con pasos concretos.
4. **Solo**: Sergio se va. Un susto real y uno de culpa, nunca en el mismo minuto, siempre en ese orden salvo el jueves.
5. **La decisión del día**.
6. **Cierre**: la lista de cierre (caja, luces, candado) y el auto. Al subir, funde a negro, **lo que Nico piensa** (texto a máquina, `ui.relato`), armado con lo que el jugador hizo, y la placa del día siguiente.

Duración objetivo: martes 18 a 20 min, miércoles 18 a 20, jueves 16 a 18, viernes 14 a 16, sábado 14 (unos 10 de persecución). Total, entre 80 y 90 minutos.

**Contra las trabas** (regla del repo: ningún tramo queda mudo más de 100 s): **todo paso termina solo**, también las seis decisiones (cada una tiene su valor por omisión, sección 13) y cada arena del sábado. La única espera sin tope de toda la campaña es la elección del final. Cada paso de misión tiene tres escalones. A los 100 s sin avanzar, un pensamiento de Nico que nombra el lugar. A los 240 s, el mundo empuja (alguien llama, algo suena, un personaje lo hace por él). A los 420 s el paso se resuelve solo con una pérdida chica (se pierde una línea, un susto o una decisión cae en su valor por omisión). Cada misión dice abajo cuál es su empujón.

### Tramos y pasos

Los tramos son los 24 del técnico (§1.2): son el contrato. Lo que este guion cuenta dentro de cada uno son **pasos**. Las horas son las de entrada. Ningún tramo pasa de las 23:50.

| Día | Tramo · hora | Pasos, en orden (hora de guion) |
|---|---|---|
| Mar | `mar_surtidor` 18:00 | Plano de la casa → `llegada` (Chiquito y la mochila, doña Irma) → `armario` → `cargar` (Aníbal) |
| | `mar_caja` 18:40 | `cobrar`, `vuelto` → `parabrisas` (opcional) → `numero` (19:10, Sergio pide el número) |
| | `mar_tormenta` 19:45 | `lista` (cartel, balde, lona) → `parpadeo` → `mate` |
| | `mar_ventanilla` 21:15 | `bandeja` (el camionero) → `sergio_se_va` (21:40) → `madre` (22:00, decisión 1) |
| | `mar_fijo` 22:50 | `suena` → `cerrar` (23:30) |
| Mié | `mie_turno` 18:00 | `sms` (18:12) → `tareas` → `mate` (18:45, decisión 2) |
| | `mie_perro` 19:40 | `irma` → `tranquera` → `huellas` → `paredon` → `huella_vieja` → `tala` → `claro` → `figura` → `pasos` → `luces` |
| | `mie_vuelta` 20:30 | `irma` («nunca se mete ahí») → `sergio` → `sergio_se_va` (21:15) |
| | `mie_noche` 21:30 | `auto` (21:40, real) → `clienta` (22:40, culpa) → `cerrar` (23:15) → `baul` (decisión 3) → `tapar` (sólo con la pala) |
| Jue | `jue_turno` 18:00 | `sms` (18:05) → `irma` (18:45, real) → `sergio_se_va` (20:40) |
| | `jue_corte` 20:50 | `corte` (21:00) → `borrador` (culpa) → `pilas` → `casilla` → `arrancar` |
| | `jue_noticia` 21:50 | `tele` (decisión 4) → `sms_foto` (22:20) |
| | `jue_mochila` 22:50 | `alarma` → `mochila` → `paredon` (decisión 5) → `cerrar` (23:30, el pilar) |
| Vie | `vie_turno` 18:00 | `sergio` → `sms` (18:20) → `irma` (19:00) |
| | `vie_sola` 20:15 | `sergio_se_va` → `camionero` |
| | `vie_fotos` 21:40 | `sobre` (real) → `cubiertas` (22:05, real) → `volante` (22:30, real) → `surtidor` (22:45, culpa) |
| | `vie_mensajes` 23:00 | `lista` → `nokio` (decisión 6) → `hilo` → `casilla` → `cerrar` (23:40) |
| Sáb | `sab_turno` 19:30 | `tito` → `nota` → `sms` (19:45) → `familia` → `calla` (21:10, Chiquito) |
| | `sab_apagon` 21:15 | `apagon` → `irma` → `generador` (opcional) → `fijo` (21:25) → `cruza` |
| | `sab_estacion` 21:30 | `arena` (A) |
| | `sab_deposito` 21:33 | `puerta` → `revelacion` → `salida` (B, guionada) |
| | `sab_sendero` 21:35 | `arena` (C) |
| | `sab_tajamar` 21:39 | `arena` (D) → `captura` |
| | `sab_final` 21:42 | `eleccion` → `entrega` o `huida` → `epilogo` |

### Prólogo

Texto a máquina antes del martes. Nico habla desde después, y no miente.

```text
`prologo.titulo`
Martes 14 de noviembre de 2006

`prologo.relato_nico`
Llegué a El Tala un viernes, cuando amanecía. Había manejado toda la noche.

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
> Remitente: «Aviso». Es el servicio de llamadas perdidas de la compañía. La red no conoce la agenda: manda números. El Nokio los resuelve en la línea de abajo («Usar número → Mamá», «Usar número → Julián»).
Te buscaron mientras tu linea estaba apagada:
011 4555-0162   7 llamadas   ult. 13/11 21:35
011 15 5555-0139   5 llamadas   ult. 10/11 03:40

`sms.red_casilla`
> Remitente: «Casilla». 09/11 20:02. Hasta el viernes, la opción «Llamar *555» contesta `nico.ahora_no`.
Tenes 1 mensaje de voz nuevo. Para escucharlo llama al *555.

`sms.mama_viernes10`
> 10/11 09:40
Nico atendeme. Te llamo y da apagado. Estas bien?

`sms.mama_domingo12`
> 12/11 18:15. Después del segundo llamado de él desde el kiosco. No lo leyó: tenía el teléfono apagado.
Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo.

`sms.mama_lunes13`
> 13/11 21:35
Te llame cuatro veces hoy. Empezas mañana no? Avisame como te fue. Abrigate que alla refresca de noche.

`movi.cami_fila`
> Fila de la bandeja. De martes a jueves no se abre: cierra el teléfono con `nico.ahora_no`.
Cami (3)

`nico.ahora_no`
Ahora no.
```

Agenda: Mamá, Cami, Julián, y Sergio desde las 19:10 del martes. Llamar a **Cami** desde la agenda da el mensaje de la operadora (es una pista justa: el teléfono de ella está apagado). Llamar a **Julián**: de martes a jueves Nico cierra el teléfono sin marcar y sin decir nada; el viernes da apagado (lo tiene apagado a propósito: lo prende sólo para llamar él). **Si Nico lo llama el sábado después de las 21:25, suena**: un tono polifónico en lo oscuro, del otro lado de la ruta o donde esté Julián. Es un susto real más y un riesgo para Julián (en la persecución cuenta como ruido que lo delata a él).

```text
`movi.llamar_cami`
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_julian`
> Viernes, y sábado antes de las 21:25.
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_sergio`
Después del tono, deje su mensaje.
```

## 6. Martes 14 · nada raro

Lo que tiene que quedar: la estación es un buen lugar, Sergio es un buen tipo, el trabajo se entiende, la madre lo quiere y él la esquiva. Lo único raro es chico: un perro que no se le despega de la mochila y un teléfono que corta. **Nada del martes apunta a un cuerpo**: no hay baúl, no hay pala, no hay preguntas sobre qué trajo.

### 17:50 · La casa de los abuelos (plano de apertura de `mar_surtidor`)

**Plano fijo, no jugable** (conciliación 5), de unos veinte segundos, después del prólogo. Muebles tapados con sábanas, un colchón en el piso, persianas bajas; por la ventana, la plaza y el reloj parado. En la mesa, las llaves del auto y el Nokio, con la pantalla negra. En la silla, la mochila bordó. Dos textos sobre el plano; en el segundo, la mano de Nico levanta la mochila. Corte al playón.

```text
`martes.casa_cama`
No desarmé el bolso. Tampoco armé la cama.

`martes.casa_mochila`
> No dice de quién es.
Acá no la dejo.
```

### 18:00 · Surtidor y caja (`mar_surtidor`, `mar_caja`)

Nico estaciona al costado del depósito y baja con la mochila al hombro. Chiquito se acerca, le huele la mochila, gime bajito, mueve la cola y **no se le despega**: lo sigue pegado a la pierna hasta la puerta del shop. Doña Irma cruza la ruta a buscarlo.

```text
`martes.irma_perro`
> Doña Irma. Tonada apenas. Primer encuentro.
¡Chiquito! Dejalo tranquilo al muchacho, che.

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

`martes.sergio_perro`
> Sergio, desde la puerta del shop, mirando al perro pegado a la mochila.
Mirá vos. Le gustó la mochila.
Vení, que te muestro.
```

Primera vez se lee: al perro le gusta la mochila. Al rejugar: es el olor de ella.

**Misión: aprender la estación.** Cuatro pasos, cada uno con un cliente real. Sergio está al lado y habla poco.

| Paso | Qué hace el jugador | Cliente | Empujón |
|---|---|---|---|
| 1. Chomba y armario | Sergio le da la chomba y el armario del depósito (cinta RUBÉN, tachada). Nico deja la mochila adentro; Chiquito se echa del lado de afuera de la puerta de servicio y no se mueve en toda la tarde. | — | Sergio señala el armario y espera. |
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

Se oscurece antes de hora. Viento, tierra, primeras gotas gordas. Misión corta con lista de Sergio en un papel (objeto del mundo, no HUD). Tres renglones:

1. Entrar el cartel caballete.
2. Poner el balde bajo la gotera del pasillo del baño.
3. Atar la lona de la leña (detrás del depósito: **primera vista de la tranquerita y de la casilla del generador**).

En el paso 3 cae un rayo cerca y **parpadea la luz dos segundos** (`tareas._parpadeo`). Sergio aprovecha para enseñar lo que hará falta el jueves y el sábado:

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

### 21:15 · Ventanilla nocturna (`mar_ventanilla`)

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

**22:00 · Llama la madre** al Nokio (paso `madre`). Suena veinte segundos. Atender o dejar sonar. La pregunta de ella nace del llamado de Julián de anoche, que no nombra.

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

Si no atiende, queda la perdida y a las 22:04 entra el SMS con las mismas dos respuestas. Si al cierre no contestó, vale **ignorar**.

```text
`sms.mama_martes`
> 14/11 22:04. Sólo si no atendió.
No me atendes. Decime al menos si te fuiste por la plata o por lo de Cami. Mamá

`sms.mama_martes_r_medias`
Por lo de Cami. No quiero hablar.

`sms.mama_martes_r_mentira`
Por la plata. Con Cami quedamos bien.

`sms.mama_martes_medias`
> Respuesta de ella, 22:11.
Bueno hijo. Dejala tranquila. Abrigate.

`sms.mama_martes_mentira`
> Respuesta de ella, 22:11.
Mejor asi. Mandale un beso. Abrigate.
```

### 22:50 · El fijo (`mar_fijo`, paso `suena`) · susto real

Nico está solo. El playón gotea. Suena el fijo.

```text
`martes.fijo_atiende`
YPN, buenas noches.

`martes.fijo_silencio`
> Rótulo de sonido. Se oye un lugar cerrado, un televisor lejos, alguien que respira por la nariz. El ambiente baja (`llamadas.callar`).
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

### 23:30 · Cierre (`mar_fijo`, paso `cerrar`)

**La lista de cierre** (un papel junto a la caja, el mismo los cinco días; es la lista de `tareas.gd` con otros renglones): contar la caja, apagar los tubos del salón, cerrar el baño con llave, candado de la puerta de servicio, llave en el gancho. Nico saca la mochila del armario, sale por el frente y sube al auto. Chiquito lo sigue hasta la puerta del auto.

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
El perro no se despegó de la mochila en toda la tarde.
```

## 7. Miércoles 15 · algo no cierra

Lo que tiene que quedar: alguien lo busca y la madre cree que es un amigo; el monte tiene un lugar al que el perro va y Nico no quiere ir; esa noche pasa algo que nadie más vio. Y, para todos los jugadores: **el sendero entero y el tajamar, caminados una vez con luz de linterna.**

### 18:00 · Llegada y el mensaje (`mie_turno`, pasos `sms` y `tareas`)

Sol bajo, barro, charcos que reflejan la marquesina. Nico llega con la mochila y la guarda en el armario (lo hace todos los días: no la deja en la casa). Tareas cortas: trapear el barro del salón, reponer la heladera. A las 18:12 vibra el Nokio.

```text
`sms.mama_miercoles`
> 15/11 18:12. Texto del dueño. Es lo que le quedó dando vueltas desde el lunes a la noche.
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
> Pensamiento al cerrar el teléfono. Es verdad. Desde acá Nico sabe quién lo busca: ninguna nota suya vuelve a decir «un tipo» ni «alguien».
Julián no es amigo mío.

`miercoles.sergio_llamaron`
> Sólo si el martes no atendió el fijo.
Che, a la mañana llamó uno preguntando si acá trabajaba un Nicolás. Le dije que sí, que entrabas a las seis.
…¿Hice mal?
```

No da puntos. Se guarda en `datos.mie_madre`.

### 18:45 · El mate y la pregunta (`mie_turno`, paso `mate`) · decisión 2

Sergio ceba en el mostrador. Es el momento más cálido de la campaña y va justo antes del monte.

```text
`miercoles.sergio_pregunta`
> Chiste de mostrador, no sentencia. Un solo «pibe».
Un taller andando en Buenos Aires y te venís a cargar nafta acá.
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

### 19:40 · El perro (`mie_perro`) · la misión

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

Pasos (5 a 7 minutos). Atardece afuera; adentro del monte ya es de noche. La linterna grande es de Sergio, **no proyecta sombra** (conciliación 13) y gasta pilas: mañana no va a prender. El recorrido es el croquis de la sección 2, **entero**: primero hasta el tajamar, después de vuelta hasta la huella vieja y el claro.

| Paso | Qué pasa | Cómo se avanza | Empujón |
|---|---|---|---|
| 1. `tranquera` | Detrás del depósito. Linterna grande en la mano. | Abrir. | A los 100 s, `miercoles.nico_tranquera`. |
| 2. `huellas` | Patas de perro en el barro de la tormenta, visibles sólo con el haz. Bajan derecho por el sendero y **pasan de largo la bifurcación**. Un ladrido lejos, uno solo. | Seguirlas. | A los 100 s sin avanzar, un gemido con posición. |
| 3. `paredon` (cota 70) | El monte se abre: el tajamar, con la última luz del día sobre el agua baja. El paredón de piedra, la compuerta, la pasarela con su cadena, el pajonal. Las huellas llegan al barro de la orilla y vuelven. **Sin señal** (el Nokio lo muestra). Es la primera vez que el jugador ve este lugar; mañana lo va a reconocer en la tele sin que nadie se lo diga. | Llegar a la orilla. | — |
| 4. `huella_vieja` (cota 22) | De vuelta, las huellas doblan por la huella vieja de la leña. Nico se queda parado. | Entrar. | A los 15 s parado, `miercoles.nico_huella`: **conoce el lugar demasiado bien y tarda en querer ir.** |
| 5. `tala` (+8) | Hay que pasar por abajo del tala caído (agacharse: se enseña acá lo que hace falta el sábado). | Agacharse y pasar. | Prompt de agacharse a los 20 s. |
| 6. `claro` (+18) | Chiquito escarba la tierra, gime. Tierra removida, más oscura que el resto. | Llamarlo: ladra una vez y sigue. Agarrarlo del collar: Nico se agacha. | A los 60 s, `miercoles.nico_sali`. |
| 7. `figura` · **culpa** | Agachado, con el haz en el piso y **Chiquito de espaldas, escarbando sin parar**: entre dos talas, a doce metros, alguien parado. Campera clara, pañuelo. Mira la tierra, no a Nico. Si el haz sube, hay un tronco y una bolsa de nailon enganchada. Chiquito no la mira en ningún momento. | Mirar o no mirar. Dura 6 s. | Ninguno: se puede perder. |
| 8. `pasos` · **real** | **Entre 60 y 90 s después y en otro lugar** (regla de la sección 4): a la vuelta, con el perro del collar, cuando Nico está agachado debajo del tala caído y no puede girar. Silencio total (`campo_sonoro.silencio`). Dos pasos en la hojarasca, atrás, del lado del sendero. **Chiquito se planta, orejas arriba, y gruñe hacia ahí** (`perro.notar`). | Salir de abajo del tronco. Si alumbra: una silueta a treinta metros se mete detrás de un tronco. | — |
| 9. `luces` | Objetivo nuevo, único del día que aparece en pantalla. Correr con el perro al lado hasta la marquesina. Los pasos siguen un trecho y se quedan. | Llegar al playón. | El perro tironea hacia la estación. |

La diferencia entre las dos capas tiene que poder aprenderse con miedo: la figura es quietud, sin sonido, y el perro no se entera; los pasos son sonido, atrás, y el perro es el primero en oírlos. Van separados por un minuto largo y por veinte metros.

```text
`miercoles.nico_tranquera`
La tranquerita está atrás del depósito, al lado de la leña.

`miercoles.nico_tajamar`
> En la orilla. Es verdad.
Tomó agua y se volvió.

`miercoles.nico_huella`
> En la bifurcación, a los 15 s parado.
Por la huella vieja. Por ahí sacábamos la leña.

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

### 20:30 · La vuelta (`mie_vuelta`)

Sergio y doña Irma bajo la marquesina.

```text
`miercoles.irma_vuelve`
¡Ahí está! Vení para acá, bandido. Mirá cómo estás, embarrado hasta el codo.

`miercoles.irma_nunca`
> La frase del dueño, sin contradecirse: nunca entra; desde hace una semana, llora en la puerta.
Qué raro. Si este nunca se mete ahí.
Desde la semana pasada se me para en la tranquera y llora.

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

Sergio se va a las 21:15 (`miercoles.sergio_se_va`: «Mañana a las seis. La linterna dejala en el cajón.»).

**Contra las trabas, la misión entera:** a los 360 s sin llegar al claro, Chiquito aparece en el sendero, ladra, vuelve hacia el claro y espera (lo guía). A los 600 s vuelve solo a la estación con las patas embarradas; se pierden la figura y los pasos, **no** la línea de doña Irma («nunca se mete ahí») ni el cierre del día. El que no llegó al paredón lo ve igual el jueves a la noche o el sábado.

### 21:40 · El auto de enfrente (`mie_noche`, paso `auto`) · susto real

Nico está solo desde las 21:15. En la banquina del otro lado de la ruta, un sedán gris con las luces apagadas y alguien adentro: se ve la brasa de un cigarrillo. **No sale en el monitor**: la cámara del playón no toma la banquina de enfrente. El rastro es otro: lo que queda en el piso y lo que vio Cacho.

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

### 22:40 · La clienta del baño (`mie_noche`, paso `clienta`) · susto de culpa

Condición: nadie en el playón, ningún auto, el sedán gris ya se fue (una hora después del susto real). El baño está **cerrado con llave**: lo cerró Sergio antes de irse, y la llave, con su tabla de madera, cuelga del gancho de atrás de la caja. Llega **caminando** desde lo oscuro de la ruta. Campera de jean, pañuelo al cuello, el pelo sobre la cara. Es la cara que mañana va a estar en la tele.

No pide nada con palabras: se para del otro lado de la ventanilla, señala con la cabeza el fondo del edificio y dice una sola frase. El pedido lo completa Nico.

```text
`miercoles.clienta_pide`
> Por la ventanilla. Voz baja. Es lo único que dice. Es de un SMS que el jugador puede leer el viernes.
Es un minuto.

`miercoles.nico_bano`
> Nico completa el pedido.
¿El baño? A la vuelta.

`miercoles.clienta_op_llave`
Esperá, que te doy la llave.

`miercoles.clienta_op_abro`
Está con llave. Ahora te abro.

`miercoles.nico_llave`
> Las dos opciones terminan igual: Nico se da vuelta hacia el gancho y, cuando vuelve a mirar, ella ya dobló la esquina. Con la primera, se queda con la llave en la mano; con la segunda, la llave sigue colgada.
Ni la llave esperó.

`miercoles.nico_minuto`
> A los 60 s. El empujón es de él.
Le di un minuto.

`miercoles.nico_no_entro`
> Frente a la puerta del baño, cerrada con llave. Adentro, al abrir: luz apagada, piso seco, nadie.
No pudo entrar.

`miercoles.nico_nada_trapear`
> Si vuelve con el trapo.
No hay nada que trapear.
```

Secuencia: ella dobla la esquina del edificio. Pisadas mojadas en el piso del pasillo (no llovió hoy), que llegan hasta la puerta del baño. A los 60 s, `miercoles.nico_minuto`. La puerta del baño está **con llave**; la llave está en la mano de Nico o en el gancho, donde estuvo toda la noche. Abre: la luz apagada, el piso seco, nadie. Afuera, la ruta vacía hasta donde da la vista. Si vuelve a mirar el pasillo, no hay pisadas.

Nada del mundo cambió: ni una luz, ni una canilla, ni una puerta (regla 2 de la capa). Empujón: `miercoles.nico_minuto` a los 60 s; si tampoco va, la lista de cierre lo lleva («cerrar el baño con llave»: ya está cerrado).

### 23:15 · Cierre y la pala (`mie_noche`, pasos `cerrar`, `baul` y `tapar`) · decisión 3

Lista de cierre. Nico saca la mochila del armario y va al auto. **El baúl está entreabierto** (no cierra bien) y por la rendija se ve un mango de madera. Para subir al auto hay que pasar por al lado. No hay objetivo en pantalla ni en la libreta. Es la primera vez que el juego muestra el baúl.

```text
`miercoles.nico_escarbo`
> Al acercarse.
El perro escarbó.

`miercoles.baul_pala`
> Al apuntar al baúl. Adentro: una pala con barro seco, una frazada, una soga.
La pala del galpón del abuelo.

`miercoles.prompt_pala`
Agarrar la pala

`miercoles.prompt_cerrar_baul`
Cerrar el baúl

`miercoles.nico_diez`
> Con la pala en la mano. La intención se dice antes de comprometerse.
Taparlo mejor. Diez minutos.

`miercoles.prompt_dejar_pala`
> En la tranquerita, mientras tenga la pala. Arrepentirse cuenta como mirar y cerrar.
Dejar la pala
```

- **Cerrar el baúl**: la mira, lo cierra, sube al auto. **No vuelve. ENFRENTA** (`tapar` = `"miro"`). Es un acto, no una omisión.
- **Agarrar la pala**: **EVADE** (`"volvio"`). Sendero de noche, solo, con la linterna del Nokio (la grande quedó en el cajón, sin pilas). Por la huella vieja hasta el claro: tres paladas (mantener la tecla). No aparece nadie: no hace falta. Al volver, en la tranquerita, **un flash de cámara** desde lo oscuro del otro lado del alambrado (el único flash de toda la campaña), pasos que corren por el ripio, una puerta de auto, un motor. Susto real: el viernes esa foto está en el sobre.
- **Dejar la pala** en la tranquerita (se arrepiente): vuelve al auto, la guarda, cierra. Vale `"miro"`.
- **No hacer nada** (subir al auto sin tocar el baúl, o esperar): a los 240 s, o al subir, el día cierra con el baúl entreabierto. `"no_miro"`. **EVADE por omisión**: no hacer nada es no mirar.

```text
`miercoles.prompt_tapar`
Tapar

`miercoles.nico_flash`
Eso fue un flash.
```

```text
`cierre.miercoles`
Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico.

Escarbaba. No lo podía sacar.

`cierre.miercoles_pasos`
> Si llegó al claro. No dice «alguien»: ya sabe quién lo busca.
Atrás mío había pasos. El perro los oyó antes que yo.

`cierre.miercoles_tapo`
Volví con la pala. Diez minutos. Me sacaron una foto.

`cierre.miercoles_miro`
No volví. La pala quedó en el baúl.

`cierre.miercoles_no_miro`
El baúl quedó entreabierto. No miré.

`cierre.miercoles_clienta`
> Verbos de percepción, sin sustantivo: no es «una mujer».
Pidió el baño. Dijo que era un minuto. El baño estaba con llave.

`cierre.miercoles_julian`
Mi vieja le dijo a Julián que estoy en Córdoba.

Julián no es amigo mío.
```

## 8. Jueves 16 · siluetas

Lo que tiene que quedar: Camila tiene cara y está desaparecida; alguien pregunta por Nico en el pueblo; Nico tiene el teléfono de ella. **El jugador atento sabe desde esta noche** (sección 12): de acá en adelante el juego no esconde, acompaña.

### 18:00 · Llegada y el mensaje (`jue_turno`, paso `sms`)

Húmedo, cielo blanco. Sergio apurado: quiere irse antes de la niebla.

```text
`sms.mama_jueves`
> 16/11 18:05. Texto del dueño.
Vino la policia a preguntar por Camila. Hace una semana que no aparece. Ustedes no habian cortado?

`sms.mama_jueves_dos_bien`
> 18:06. Sólo si el martes le mintió.
Vos me dijiste que habian quedado bien. Cuando hablaste con ella?

`sms.mama_jueves_dos`
> 18:06. Para todos (después del anterior, si lo hubo). Lo cubre sin saber qué cubre: por esto la policía no tiene el pueblo hasta el sábado.
Les dije que estas en Cordoba. El pueblo no se lo dije, como me pediste. Hice bien?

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

### 18:45 · Lo que cuenta doña Irma (`jue_turno`, paso `irma`) · susto real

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

`jueves.sergio_op_uno`
> Verdad que esquiva, en su voz. La etiqueta de la opción no le cuenta al jugador quién es: que es el hermano lo gana el que sube el volumen de la tele o el que abre el hilo.
Uno de Buenos Aires.

`jueves.sergio_op_ni_idea`
> Mentira.
Ni idea.

`jueves.sergio_resp_uno`
Ah.
…¿Y se viene de Buenos Aires a buscarte a vos? Hay que tener ganas.

`jueves.sergio_resp_ni_idea`
Mm. Si es por plata, acá no quiero quilombo. ¿Estamos?

`jueves.sergio_se_va`
> 20:40
Se viene la niebla. Me voy antes de que no se vea la ruta.
Cualquier cosa me llamás al celular, que el fijo de casa anda cuando quiere.
```

No da puntos. `datos.jue_sergio` cambia una línea de Sergio el viernes.

### 21:00 · El corte y el borrador (`jue_corte`, pasos `corte` y `borrador`) · susto de culpa

Se apaga todo a la vez: tubos, marquesina, heladeras, la tele. Queda la luz de emergencia de la caja, que dura lo que dura. Afuera, niebla y la ruta. Del otro lado, las ventanas del pueblo siguen prendidas.

La linterna grande está en el cajón. **No prende**: las pilas se gastaron ayer en el monte (`martes.sergio_luz`: «Las pilas, a veces»). Lo único con luz es el Nokio. Al sacarlo, **el teléfono no está en el menú**: está en Borradores, con un mensaje abierto. Tiene dueño mundano: Nico nunca le pone el bloqueo, y las teclas se apretaron solas en el bolsillo.

```text
`jueves.nico_bolsillo`
> Al ver la pantalla. Es verdad y es lo que pasaba con esos teléfonos.
Se desbloqueó en el bolsillo.

`movi.borradores`
Borradores (1)

`hilo.borrador_cabeza`
Para: Cami
Guardado 09/11/06  21:52

`hilo.borrador`
Cami perdoname. Yo no q

`hilo.borrador_sigue`
> Lo que el cursor escribe solo, letra por letra, con el clic de las teclas: «Yo no quise». Un segundo quieto. Después se borra letra por letra hasta volver a «Yo no q». Al tocar cualquier tecla, vuelve a `hilo.borrador` de golpe. Es lo único irreal de la escena.
Cami perdoname. Yo no quise

`jueves.nico_borrador`
> Después. Es verdad, y es lo que impide que el giro sea trampa.
Eso lo escribí yo. No lo terminé.
```

Regla: el borrador **existe** (queda en Borradores toda la campaña, con su fecha y su hora). Lo que hizo el cursor, no: si el jugador vuelve a abrirlo, dice «Yo no q» y nada se mueve. «Borrar borrador» no hace nada: Nico vuelve al menú sin decir una palabra.

A los veinte segundos suena el Nokio (Sergio tiene el número desde el martes y en la estación hay señal). Sergio, desde su casa:

```text
`jueves.sergio_llama`
> Por el Nokio. Un patrón de veinte años mira primero lo obvio y lo descarta en voz alta.
¿Se cortó ahí? Desde acá se ve el cartel apagado, y en el pueblo hay luz.
Será el fusible de la línea: eso es de la cooperativa. Mañana los llamo.
Arrancá el generador, no me dejés las heladeras sin frío. Canilla, cebador y tirás. Dale.
```

### 21:10 · El generador (`jue_corte`, pasos `pilas`, `casilla` y `arrancar`) · la misión

Tres pasos (conciliación: sin bidón, sin precinto y sin tablero; al arrancar, la luz vuelve sola).

| Paso | Qué hace el jugador | Empujón |
|---|---|---|
| 1. `pilas` | Con la luz del Nokio, ir a la góndola de pilas. Cargar la linterna grande. | A los 100 s, pensamiento: `jueves.nico_pilas`. A los 240 s Sergio vuelve a llamar al Nokio: «Pilas hay en la góndola del fondo, al lado de los encendedores.» |
| 2. `casilla` | Detrás del depósito, en la niebla. **El candado está abierto**, colgando. | A los 100 s, `jueves.nico_casilla`. A los 240 s, Sergio: «La casilla está pasando la leña.» |
| 3. `arrancar` | Canilla de la nafta, cebador, tres tirones de la piola: falla, falla, arranca. Vuelve la luz. | A los 100 s, `jueves.nico_cebador`. A los 240 s, Sergio: «Cebador afuera y tirá con ganas, no con miedo.» |

Los empujones son pensamientos de Nico o llamadas al Nokio: **nunca el fijo**, que está en el salón y no se oye desde la casilla con el motor. Último recurso, a los 420 s de cualquier paso: un fundido corto y Nico ya está en la casilla con el motor andando (`jueves.nico_arranca_tarde`). Se pierde la niebla; la noticia pasa igual.

```text
`jueves.nico_pilas`
Pilas. En la góndola del fondo.

`jueves.nico_casilla`
La casilla del generador. Atrás, pasando la leña.

`jueves.nico_candado`
El candado está abierto. Sergio lo deja puesto.

`jueves.nico_cebador`
Canilla. Cebador. Tirar.

`jueves.nico_arranca`
> Al tercer tirón.
Ahí está.

`jueves.nico_arranca_tarde`
> Sólo en el último recurso.
Arrancó al sexto tirón.
```

Mientras el motor arranca no se oye nada más. Es a propósito: el jugador mira la niebla.

### 21:50 · La noticia (`jue_noticia`, paso `tele`) · decisión 4

Al volver la luz, **la tele se prende sola** donde estaba, con el volumen bajo, en la tanda. Canal de Río Cuarto que retransmite el noticiero de Buenos Aires.

**La decisión no corre sin el jugador adelante.** La placa roja entra recién cuando la tele está en la vista de Nico (el rayo `blanco`) o él pisa el salón. Hasta entonces el canal sigue en la tanda. Si a los 240 s de vuelta la luz no entró al salón, el volumen bajo se oye desde el depósito y desde el playón («…de veinticuatro años…») como empujón, y la placa entra igual. Recién ahí vale no hacer nada.

Una placa roja y una foto: una chica sentada en un paredón de piedra, con agua atrás, entrecerrando los ojos por el sol. **Es la clienta del baño. Y es el paredón de ayer.** Nadie lo dice.

Dos prompts sobre la tele durante cuarenta segundos, contados desde que entra la placa.

```text
`jueves.tele_placa`
AVELLANEDA · BUSCAN A UNA JOVEN DE 24 AÑOS

`jueves.prompt_volumen`
Subir el volumen

`jueves.prompt_canal`
Cambiar de canal

`jueves.tele_locutor`
> Sólo si subió el volumen. ENFRENTA. El noticiero no calla el dato central para cuidar el giro: lo dice sin acusar.
Camila Iriarte, de veinticuatro años, falta de su casa de Wilde desde el jueves de la semana pasada.
Salió a las siete y media de la tarde. Fue a buscar unas cosas que le habían quedado y no volvió.
Vestía campera de jean y llevaba una mochila bordó.

`jueves.tele_madre`
> Norma, la madre, en la puerta de su casa, grabada hoy. Detrás de ella, en el pasillo, un portarretrato: dos hermanos, ella y un muchacho de campera azul. Julián no está en la nota: está en la foto.
Mi hija no se va sin avisar. Mi hija avisa hasta cuando llega tarde del trabajo.
Mi hijo la salió a buscar.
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

Lo que gana el que enfrenta: sabe **antes** adónde iba ella esa tarde, que la mochila bordó es de ella y que el que pregunta en el pueblo es el hermano. El que cambia de canal sigue en la niebla hasta el viernes. Es exactamente lo que los puntos prometen medir.

A las 22:20, para todos:

```text
`sms.mama_jueves_foto`
> 16/11 22:20. La madre es de El Tala: reconoce el paredón.
No puedo dormir. En la tele pasaron la foto de Camila. Esa foto es en el tajamar, no? Se la sacaste vos.

`sms.mama_jueves_foto_r_si`
Si. En enero.
```

Si no contesta, no pasa nada. No da puntos.

### 22:50 · La mochila (`jue_mochila`, pasos `alarma`, `mochila` y `paredon`) · decisión 5

Desde el depósito suena una alarma. No es el Nokio ni el fijo: es una melodía polifónica, de las de celular con tapa. Viene del armario. **Es real**: en esos teléfonos la alarma suena aunque el aparato esté apagado, y la oiría cualquiera que estuviera ahí. Camila tenía una alarma los jueves a las 22:50, para no perder el último colectivo a la salida del terciario. Sonó también el jueves pasado, a esta hora, en la ruta.

- Al abrir el cierre de la mochila la alarma sigue; al abrir la tapa del teléfono, **se corta**. Adentro de la mochila se ve sólo eso: **un celular rojo con tapa, arriba de un pañuelo doblado.** (La billetera y el llavero están más abajo; los saca Julián el sábado.)
- Si no abre el armario, suena cuatro veces, cada minuto, y calla. `celular_cami` = `"sin_mirar"`. **EVADE.**

```text
`jueves.rotulo_alarma`
> Rótulo de sonido. Es un sonido del mundo, con posición.
(una alarma de celular, en el depósito)

`jueves.celular_cami_pantalla`
> La pantalla externa del teléfono, con la tapa cerrada.
Alarma  22:50
El ultimo 17
¿Encender el telefono?

`jueves.celular_cami_mirar`
Un Nokio con tapa, rojo. Un colgante de mostacillas. Una calcomanía de una huella de perro.

`jueves.nico_apagado`
> Es verdad.
Está apagado. La alarma suena igual. Los jueves salía tarde.

`jueves.prompt_agarrar`
Agarrarlo

`jueves.nico_lleva`
> Con el teléfono en la mano. La intención es de él; lo que hace con él lo decide el jugador en el paredón.
Acá no puede quedar. Diez minutos.
```

**Todos los que abren el armario bajan al paredón** (3 minutos): la tranquerita, el sendero en la niebla, derecho en la bifurcación. En el barro del sendero hay pisadas que no son suyas. La huella vieja queda a un costado y no hace falta entrar; si entra, el claro está como lo dejó anoche y no pasa nada. El monte se abre: el agua, negra y baja, el paredón de piedra, la pasarela de la compuerta con su cadena. Sin señal.

En el borde del paredón, con el teléfono en la mano, dos prompts:

```text
`jueves.nico_pisadas`
> No dice de quién son: no finge no saber.
Zapatillas. No son mías.

`jueves.nico_paredon`
> Sólo si escuchó la noticia.
Acá se sentó.

`jueves.prompt_tirar`
Tirarlo

`jueves.prompt_guardar`
Guardármelo

`jueves.nico_tiro`
> EVADE.
Hizo menos ruido del que pensaba.

`jueves.nico_guarda`
> ENFRENTA.
No.
```

- **Tirarlo. EVADE** (`"tiro"`). Cae al pie del paredón, en dos palmos de agua y barro. **Queda ahí** (objeto persistente: el sábado está).
- **Guardármelo. ENFRENTA** (`"guardo"`). Vuelve a la mochila, arriba del pañuelo.
- **Si se da vuelta sin elegir** (sale de la orilla con el teléfono, o pasan 240 s): vuelve a la mochila. Vale `"guardo"`: lo tuvo en la mano y no lo tiró.

Al volver al playón recupera la señal y entra lo que esperaba.

### 23:30 · Cierre (`jue_mochila`, paso `cerrar`) · susto real

La lista de cierre suma un renglón escrito por Sergio: «apagar el generador». Con el generador apagado tiene que volver la luz de la calle, y no vuelve. El pilar de luz está en el borde del playón, del lado de la ruta. La tapa está abierta y la llave, baja. No era el fusible de la cooperativa.

```text
`jueves.nico_pilar`
La llave del pilar es de cuchilla. No salta sola.

`jueves.prompt_pilar`
Subir la llave

`cierre.jueves`
Se cortó la luz. Arranqué el generador al tercer tirón.

La llave del pilar estaba baja. Sola no se baja.

`cierre.jueves_policia`
La policía fue a lo de mi vieja a preguntar por Cami. Les dijo Córdoba. El pueblo no.

`cierre.jueves_noticia_oyo`
En la tele pasaron la foto del paredón. Se la saqué yo, en enero. Dijeron lo de la mochila.

`cierre.jueves_noticia_cambio`
> Dice lo que hizo él, no niega lo que se vio.
En la tele había una foto. Cambié de canal.

`cierre.jueves_noticia_mudo`
En la tele había una foto. No subí el volumen.

`cierre.jueves_guardo`
El teléfono de ella sigue en la mochila. Lo tuve en la mano, en el paredón. No lo tiré.

`cierre.jueves_tiro`
Tiré el teléfono de ella al tajamar. Hizo menos ruido del que pensaba.

`cierre.jueves_sin_mirar`
> La alarma es real: lo puede afirmar.
Sonó una alarma en el armario. No abrí.

`cierre.jueves_pregunta`
> Sin sujeto. No es «un tipo»: sabe quién es.
Preguntaron en el pueblo si yo andaba solo o con una chica.

`cierre.jueves_fin`
No dormí.
```

## 9. Viernes 17 · escalada

Lo que tiene que quedar: el pueblo empieza a saber; el que lo sigue ya no espera nada; Nico puede leer lo que hizo o borrarlo. El motor del día ya no es «¿qué pasó?» sino **la complicidad**: el jugador sigue cobrando, cerrando y contestando mensajes sabiendo lo que sabe.

### 18:00 · Sergio (`vie_turno`, paso `sergio`)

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

`viernes.sergio_buscan`
> Sólo si el jueves Nico dijo «Uno de Buenos Aires».
Uno de Buenos Aires, me dijiste. El que te anda buscando.
…¿Y la chica del verano?

`viernes.nico_calla`
> Nico no contesta. El silencio dura cuatro segundos.
…

`viernes.sergio_nada`
No, nada.

`viernes.sergio_padre`
Tu viejo me sacó de una muy jodida. Yo eso no me lo olvido.
Pero tu viejo era tu viejo.
```

### 18:20 · Los tres mensajes (`vie_turno`, paso `sms`)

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

`sms.mama_viernes_r_fui`
> SIEMPRE TACHADA. Es la primera opción tachada que ve **todo** jugador: le enseña la regla un día antes del final. A esta hora ya no adelanta nada (hay sangre en el departamento) y prepara que el último mensaje de la madre no tenga respuesta posible.
Fui yo.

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

### 19:00 · Doña Irma (`vie_turno`, paso `irma`)

```text
`viernes.irma_perro`
> El perro no llega al claro: lo ataja ella. Julián tampoco: estaba del lado de afuera, mirando.
El Chiquito se me volvió a ir para el monte. Para el mismo lado.
Lo atajé en la tranquerita de ustedes, a los gritos. Ahí andaba el muchacho ese, el porteño que preguntaba por vos, mirando para adentro. De lo más amable. Dice que busca un campito para comprar.
Lo até. No me gusta, pero lo até.

`viernes.irma_tele`
Che, y en el noticiero había una chica igualita a la que trajiste en el verano. Igualita.
Hasta el paredón de atrás parecía el del tajamar.

`viernes.irma_op_es_ella`
> TACHADA si el jueves no escuchó la noticia. La regla de las tachadas ya la enseñó «Fui yo.», a las 18:20, a todos.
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

### 20:15 · Solo (`vie_sola`)

```text
`viernes.sergio_se_va`
Hoy cerrás vos. Yo me voy.
La llave, en el gancho.
```

Un cliente (el camionero del martes, de vuelta). Carga, paga, se va. Es el último rato normal del juego y dura dos minutos. Afuera no hay viento ni grillos (`campo_sonoro.forzar("tenso")`).

### 21:40 · El sobre (`vie_fotos`, paso `sobre`) · susto real

Un golpe en el vidrio de la ventanilla. Uno solo. No hay nadie. En la bandeja, del lado de adentro, un sobre de laboratorio.

```text
`viernes.sobre`
FOTO COLOR · Río Cuarto
Revelado en 1 hora
```

Cinco copias 10×15 (visor de `desvio_foto.gd`: acercar y dar vuelta). Atrás, birome azul, mayúsculas. **Camila no está en ninguna.** Son de una réflex vieja con rollo de 800: granuladas, movidas, sin flash salvo la tercera. **Arte fijo** (conciliación): no se sacan de la partida.

| Foto | Qué se ve | Reverso | Nico |
|---|---|---|---|
| 1 | Nico **de espaldas**, corriendo hacia la marquesina con Chiquito al lado, movida. Tomada desde adentro del monte. | MIÉRCOLES | — |
| 2 | Nico en la ventanilla iluminada por los tubos, de noche, tomada desde la ruta. **Le habla a nadie.** | ¿CON QUIÉN HABLÁS? | `viernes.foto_ventanilla` |
| 3 (sólo si tapó) | Nico en la tranquerita con la pala, quemado por el flash, los ojos rojos. | MIÉRCOLES · CASI LAS 12 | `viernes.foto_pala` |
| 4 | Nico en el surtidor, de tarde, cargándole a un auto, tomada desde adentro del auto gris (se ve el borde del parabrisas). | JUEVES | — |
| 5 | La casa de los abuelos, de día. El auto blanco en la puerta, con el baúl hacia la cámara. | ¿DÓNDE ESTÁ? | — |

```text
`viernes.foto_ventanilla`
> No explica: no dice «ella», no dice «una mujer». El reverso hace el trabajo.
El miércoles. Cuando pidió el baño.

`viernes.foto_pala`
Me vio.
```

La foto 2 demuestra sola la regla 3 de la capa de culpa.

Empujón: si no levanta el sobre en 100 s, segundo golpe. A los 240 s, el sobre se abre al pasar por la caja para el cierre.

### 22:05 · Las cubiertas (`vie_fotos`, paso `cubiertas`) · susto real

Un siseo largo afuera. En el monitor, **Cámara 2 (el costado del depósito)**: un hombre agachado junto al auto de Nico (las cámaras lo registran: es real). Cuando Nico sale, no hay nadie. El motivo lo dice Julián el sábado: que vaya a pie.

```text
`viernes.nico_cubiertas`
Las cuatro. Un tajo en el costado de cada una.
```

### 22:30 · El volante (`vie_fotos`, paso `volante`) · susto real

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

### 22:45 · Junto al surtidor (`vie_fotos`, paso `surtidor`) · susto de culpa

Cuando Nico se aleja del volante y vuelve a mirar: **ella está parada ahí**, de frente al papel, bajo el tubo. Empapada. Sin pañuelo. Las marcas en el cuello se ven. Gotea; a sus pies hay un charco y el playón está seco. No lo mira.

- A diferencia del miércoles, **no se va cuando la mira**. Se queda mientras Nico se quede.
- En el monitor de adentro, en las dos cámaras, el playón está vacío.
- Si Nico la mira ocho segundos seguidos, dice una sola frase, sin darse vuelta.
- Si se acerca a menos de seis metros, el tubo de esa isla parpadea (es viejo: lo dispara el día por la corriente, no ella; regla 9) y no hay nadie. El piso está seco.

```text
`viernes.camila_puerta`
> Lo único que dice en toda la campaña después del miércoles. Es del mensaje de voz.
Dejá la puerta abierta.
```

Chiquito, atado enfrente, **no ladra**. Ningún pensamiento de Nico.

### 23:00 · Los mensajes (`vie_mensajes`, pasos `lista`, `nokio`, `hilo` y `casilla`) · decisión 6

**El juego pone la decisión adelante; el jugador la ejecuta.** Tres días le enseñó que la fila de Cami contesta «Ahora no»: no puede esperar que vuelva a probar por su cuenta. El último renglón de la lista de cierre de hoy lo escribió Nico, no Sergio:

```text
`viernes.lista_ultimo`
> Renglón agregado a mano al final de la lista de cierre. Al tildar los anteriores, Nico se sienta detrás de la caja con los tubos apagados.
Los mensajes.
```

Al sentarse, **el Nokio sube solo a la mano**, con la fila de Cami marcada y el submenú ya abierto. No hay que encontrarlo.

```text
`movi.cami_abrir`
Abrir

`movi.cami_borrar`
Borrar todos

`movi.cami_atras`
Atrás

`movi.cami_confirmar`
> Cuenta los de los dos.
¿Borrar 10 recibidos y 17 enviados?

`movi.cami_borrados`
Mensajes borrados.
```

- **Abrir. ENFRENTA** (`"abrio"`), pero **recién cuenta al pasar el SMS del 6/11 («Si no es conmigo no es con nadie»)**. Salir antes (hay que mantener «Atrás») deja `"cerrados"`: asomarse no es leer. Después de ese mensaje se puede salir y vale igual.
- **Borrar todos. EVADE** (`"borro"`). El teléfono pregunta si está seguro. El mensaje de voz queda en la casilla: nadie lo va a escuchar.
- **Atrás**, o 120 s sin tocar nada. **EVADE** (`"cerrados"`), y a conciencia: el menú estaba abierto delante de él.

**La casilla** se ofrece una sola vez, al terminar el hilo (`hilo.casilla_prompt`). Escucharla o no **no puntúa**; queda en `datos.vie_casilla` y cambia una línea del epílogo. Si no llama, «Llamar *555» vuelve a contestar «Ahora no.» para siempre.

**Dónde se lee (conciliación 11):** no en el LCD de 242 px. Al abrir, la vista pasa a una hoja de lectura a pantalla completa con la letra de Ajustes (`hud.leer`), con el marco del Nokio arriba y cada mensaje con su fecha. Es el texto más importante del juego y no puede depender de una letra fija de 15 px. **La hoja es un recurso del juego, no del aparato**: en el Nokio de 2006 no hay hilos; hay «Recibidos: Cami (10)» y «Enviados», y la hoja los ordena por fecha para que se puedan leer.

Ella escribe con cuidado. Él, sin tildes.

```text
`hilo.cami`
> Hilo completo. «Cami» recibidos, «Yo» enviados. Cada bloque es un SMS. Los de él, sin tildes, entran en 160 caracteres. Los de ella llevan tildes: con tildes el SMS se parte a los 70, así que los suyos largos llegan en dos o tres partes y la hoja les pone la marca «1/2», «2/2» al costado de la hora. Es textura de época y es el «mensaje partido» de la premisa.

Sábado 28/10

Cami  11:02
Me llevé lo que pude. Quedó una caja con libros y la ropa de invierno. La llave te la dejo en el taller, arriba del banco. No me llames hoy, por favor.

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

`hilo.fin`
Fin de los mensajes.

`hilo.casilla_prompt`
Llamar *555

`hilo.casilla_cabeza`
Casilla de mensajes.
Tiene un mensaje nuevo.
Recibido el nueve de noviembre a las veinte y un minutos.

`hilo.casilla`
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

`hilo.casilla_fin`
Fin del mensaje. Para borrarlo, marque siete. Para guardarlo, marque nueve.

`viernes.nico_leyo`
> Único pensamiento. Después de la casilla.
Lo escribí yo.
```

Ninguna opción después de la casilla: el teléfono se cierra solo a los diez segundos. El texto de la casilla termina cortado a mitad de palabra («abier»): es uno de los **dos únicos cortes a mitad de palabra de toda la campaña** (el otro es el borrador, «Yo no q»). Nadie más habla así.

### 23:40 · Cierre (`vie_mensajes`, paso `cerrar`)

El auto no sirve. Nico saca la mochila del armario y sale caminando del playón: ahí funde.

```text
`cierre.viernes`
Sergio no me miró en todo el día.

Me dejaron un sobre con fotos mías. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor.

`cierre.viernes_abrio`
Leí todo. Lo que me escribió ella y lo que le escribí yo.

Lo escribí yo.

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

### 19:30 · Llegada (`sab_turno`)

Viento norte, tierra en el aire, destellos sin trueno muy lejos, del lado de la sierra. Nico llega caminando con la mochila y la guarda en el armario. Tito está agachado al lado del auto blanco.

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
> 18/11 19:45. No cuenta lo que acaba de hacer: a la tarde le dio el pueblo a la policía.
Saque pasaje. Salgo esta noche de Retiro y llego a Rio Cuarto a las 7. No me digas que no vaya. Mamá

`sms.mama_sabado_r_no`
No vengas, ma.

`sms.mama_sabado_no`
> 19:52
Ya estoy en la terminal. Perdoname, hijo.
```

Un cliente (la familia, de paso; el nene saluda a Chiquito, que está atado enfrente y no para de ladrar hacia la banquina). Dos minutos de trabajo. A las 21:10, Chiquito se calla de golpe.

### 21:15 · El apagón (`sab_apagon`)

Se va todo: la estación, los faroles, las ventanas de enfrente, la baliza de la FM, el resplandor del pueblo. No lo hizo nadie: es el viento. Queda el cielo, que cada tanto se aclara un instante del lado de la sierra (un destello pintado en el cielo: no ilumina ni proyecta nada). Hace falta el estado de apagón propio (técnico §3.5).

```text
`sabado.irma_apagon`
> Doña Irma, a los gritos desde su puerta, a oscuras.
¡Nico! ¡Se cortó en todo el pueblo! ¡Hasta el destacamento!
¡Cerrá y andate a tu casa, m'hijo!
```

Si el jugador va al generador (tiene pilas: las cambió el jueves): el motor no arranca.

```text
`sabado.nico_bujia`
Falta el capuchón de la bujía. Lo arrancaron.
```

### 21:25 · El fijo (`sab_apagon`, pasos `fijo` y `cruza`)

Suena el fijo en el shop a oscuras. Es la primera vez que Julián habla. Llama desde su celular: lo prendió para esto.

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

No da puntos. Cualquiera sea la respuesta (o si no atiende en tres timbres): del otro lado de la ruta, el auto gris **hace dos guiñadas de luces** (las ópticas se encienden como material emisivo: no suman una luz a la escena) y queda a oscuras. Se prende una linterna. Cruza la ruta y viene.

**Sin objetivo en pantalla y sin marcadores**, como manda el diseño. Sólo pensamientos de Nico cuando el jugador se traba.

### La persecución · reglas

- **No se puede perder.** Que Julián lo vea nunca termina la partida: empuja a la arena siguiente y cuesta algo.
- **Julián camina sobre un grafo chico por arena** (técnico §3.11): no atraviesa góndolas, no queda trabado contra un balde, no necesita navegación libre. Durante la persecución las puertas no cambian de estado salvo las tres que abre el guion.
- **Detección** como medidor de 0 a 1 (no se muestra): sube dentro del cono de la linterna de Julián sin nada sólido en el medio, medido con dos rayos (cabeza y pecho) a la altura real de Nico: agachado detrás de una góndola de 1,25 m no lo ve. Sube más si Nico corre a menos de ocho metros o si tiene una luz prendida. Baja con el tiempo. **Los destellos del cielo no cuentan.**
- **Regla que el jugador puede leer:** si el haz te toca, te está viendo. La linterna de Julián tiene un cono visible. Afuera proyecta sombra, y las coberturas del monte (el tala caído, los troncos gruesos, las matas) son mallas de verdad que la cortan: lo que tapa en pantalla tapa en la detección.
- **Agarres** (medidor lleno y Julián a menos de tres metros por el grafo): una embestida guionada, cámara anclada, forcejeo de dos o tres segundos. Antes de la revelación, Nico zafa siempre. **Como mucho dos por arena.** **El primero de la noche:** pierde la linterna grande (rueda y se apaga). **El segundo:** se tuerce el tobillo; no corre más. **Los demás:** unos segundos sin aire.
- **Luz mínima garantizada.** El Nokio no se pierde nunca: su pantalla alcanza para ver el piso a dos metros, y cuenta como luz prendida.
- **El paso de una arena a otra** es un fundido de medio segundo y Nico ya está del otro lado. No hay carreras automáticas.
- **Después de la revelación, quedarse quieto significa algo.** Si Nico se queda parado a la vista de Julián cuatro segundos (sin caminar ni agacharse), no zafa: Julián lo agarra de la campera y lo baja él al paredón (`julian.d_quieto`). Se llega a la misma captura, sin que Nico se escape solo contra la voluntad de quien juega. No da puntos; queda en `datos.sab_quieto` y cambia la primera línea de Julián en el paredón.
- **El celular.** Si el jugador abre el Nokio, el tiempo **no** se detiene. La libreta no se abre (un aviso lo dice). Si llama a Julián, el teléfono de Julián suena donde esté: lo delata a él.
- **Tiempo mínimo y máximo por arena**, para que dure unos diez minutos corra o se esconda. El mínimo lo dan trancas **visibles y lentas** (una cerradura dura, un pasador, un alambre): nunca una salida que no responde. El máximo lo da Julián, que acorta el recorrido.
- **Guardado:** un punto de control al entrar a cada arena. Retomar reproduce la entrada de esa arena; no se guarda adentro.
- **Chiquito**, atado enfrente, vuelve a ladrar cuando se rompe el vidrio y no para hasta la captura. Es lo único que se oye del pueblo.
- **Camila** aparece dos veces (el claro y la pasarela), de espaldas, quieta, **con Julián a metros** (regla 1 de su capa: el sábado es la excepción, y el haz de él la atraviesa). No cambia nada del sigilo salvo lo que el jugador quiera esquivar.

| Arena | Dura | Qué hace Julián | Qué puede hacer Nico | Tranca (mínimo) | Si se queda quieto (máximo) |
|---|---|---|---|---|---|
| **A. Estación** `sab_estacion` | 2:30 | 0:00 golpea el vidrio de la puerta. 0:25 alumbra por la ventanilla. 0:50 rompe el vidrio bajo de la puerta y entra agachado. Recorre: pasillo 1, caja, pasillo 2, heladeras. Habla bajo. | Agacharse entre góndolas, tirar un objeto para distraerlo (una vez), sacar la llave del gancho, abrir el depósito. | La llave del depósito está en el gancho de atrás de la caja (se enseñó el martes) y la cerradura está dura: 6 s a la vista, con ruido. | 2:30 se planta en la caja. 3:00 revisa pasillo por pasillo, alumbrando por abajo de las góndolas. 3:30 lo encuentra: agarre, y Nico queda del lado del depósito. |
| **B. Depósito** `sab_deposito` | 1:30 | **Escena guionada, un solo verbo.** Golpea la puerta de adentro. Sale y da la vuelta: se le ve la luz por abajo de la puerta de servicio. Vuelve; la puerta de adentro cede con un golpe (sonido y medio segundo de negro: no se anima). Entra y abre los armarios uno por uno, de espaldas a los tambores. En el tercero está la mochila. **La revelación.** | Correr el pasador y abrir el candado de la puerta de servicio (8 s, con ruido). **Sólo se puede cuando Julián ya está adentro, en los armarios**: antes, su luz está bajo esa puerta o él está en la otra, y el prompt no aparece (`sabado.nico_luz_puerta`). | Pasador y candado. Afuera, la tranquerita está atada con alambre (3 s). | El que no trabajó la puerta es desalojado por el grito: Julián se da vuelta con la mochila en la mano y alumbra los tambores. Nico corre el pasador de un tirón y sale. |
| **C. Sendero** `sab_sendero` | 3:30 | Ya no habla bajo. Corre, se frena, barre con la linterna, escucha. Grita lo que sabe. Se tropieza. En la bifurcación duda y elige el tajamar. | A oscuras (conoce el camino: lo caminó entero el miércoles). Escondites: debajo del tala caído, los troncos gruesos, las matas de la bifurcación, el claro, las matas del bajo. | La tranquerita. El tala caído se pasa agachado. La niebla. El tobillo, si lo agarraron dos veces. | 3:30 a Nico se le escapa el aire que venía conteniendo (un sollozo, involuntario): Julián lo ubica y lo corre hacia el bajo. |
| **D. Tajamar** `sab_tajamar` | 2:00 | Baja despacio. Sabe que no hay salida. Alumbra el paredón, el agua, la pasarela. | La pasarela tiene cadena y candado (6 s, con ruido de hierro; no abre). El agua: barro hasta la rodilla, no se avanza. El pajonal de la orilla. Volver por el sendero: viene él. | — | 2:00 va derecho al pajonal. **Captura.** |

Suma: unos diez minutos con la llamada y la captura. El que corre llega antes a cada tranca y la trabaja ahí, con él cerca. El que se esconde es desalojado por Julián.

**La línea del dueño se oye siempre de cerca.** La salida del depósito está atada a la revelación: los ocho segundos de pasador y candado se superponen con «…No. / Esta es la mochila de Cami. / Se la regalé yo.», dichos a tres metros; el jugador sale en «¿Qué hace acá?» y el grito lo alcanza con las manos en el alambre de la tranquerita. Nadie llega al sendero antes de oírlo.

**En el claro:** ella está parada en el borde, de espaldas, mirando la tierra. Es el escondite más seguro de la arena C (queda fuera del sendero y el haz no llega), y para usarlo hay que agacharse al lado. No se da vuelta.

**En la pasarela:** ella está del otro lado de la cadena. De espaldas. El haz de Julián pasa por ahí y sigue.

### Lo que dice Julián

Cada cosa que hizo en la semana tiene acá su motivo, dicho por él.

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
> Ya no espera: desde ayer sabe lo de la sangre. Pide la mentira. Es lo que hace insoportable todo lo demás.
Decime que está con vos.
Mentime. Decime eso y me voy.

`julian.a_luz`
> El motivo del jueves.
El jueves te corté la luz para ver si salía ella.
Saliste vos solo.

`julian.a_solo`
Te vi hablar solo en la ventanilla, Nico.

`julian.visto`
> Al llenarse el medidor, en cualquier arena.
¡Pará! ¡Pará, por favor!

`julian.b_abri`
> Arena B.
¡Abrí! ¡Abrí la puerta!

`julian.b_mochila_uno`
> LA REVELACIÓN. Tercer armario. Primero, casi sin voz. El campo se calla (`campo_sonoro.silencio`). Nico está a tres metros, con las manos en el pasador.
…No.

`julian.b_mochila_dos`
Esta es la mochila de Cami.
Se la regalé yo.

`julian.b_billetera`
> Saca las cosas una por una: lo que el jueves el jugador no vio.
La billetera. Las llaves de casa.

`julian.b_telefono`
> Sólo si el celular está adentro (guardado o sin mirar).
Y el teléfono. Tenés el teléfono.

`julian.b_mochila_tres`
¿Qué hace acá? ¡¿Qué hace acá, Nico?!

`julian.b_donde`
> Texto del dueño. Gritado. Lo alcanza en la tranquerita.
¡DECIME DÓNDE LA DEJASTE!

`julian.c_monte`
> Arena C. Gritos sueltos, uno cada quince o veinte segundos, nunca dos seguidos.
¡Dos días caminé este monte! ¡Dos días!

`julian.c_aviso`
¡Ella me avisó que iba a tu casa! ¡Me avisó!

`julian.c_acompanar`
¡Yo le dije que la acompañaba!

`julian.c_minuto`
> «Me dijo»: se lo dijo en la cocina, no por mensaje.
¡«Es un minuto», me dijo! ¡Un minuto!

`julian.c_comisaria`
> Por qué no fue a la policía.
¡En la comisaría me dijeron que esperara! ¡Esperé una semana!

`julian.c_gomas`
> Por qué las gomas y las fotos.
¡Te corté las gomas para que fueras a pie! ¡Pensé que me ibas a llevar!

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

`julian.d_quieto`
> Si Nico se queda parado delante de él después de la revelación. Lo lleva de la campera.
Caminá. Al tajamar. Caminá.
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

### La captura (`sab_tajamar`, paso `captura`; la elección, en `sab_final`)

Es **el lugar**, no un fallo. Lo atrapen en el pajonal, en la pasarela o en el barro, el forcejeo los lleva tres pasos hasta el pie del paredón (cámara anclada). Julián lo tiene de la campera contra las piedras. La linterna se le cae y queda prendida, a dos palmos de la mano derecha de Nico. Por primera vez se le ve la cara: veintiocho años, llorando, con mocos. Chiquito, lejos, deja de ladrar.

```text
`sabado.julian_foto`
Acá.
Acá le sacaste la foto.
Mi vieja la tiene en la heladera.

`sabado.julian_quieto`
> En lugar de la anterior, si `sab_quieto`.
No corriste.
¿Por qué no corriste?

`sabado.julian_pregunta`
> «Te lo juro por mi vieja» es lo que Nico le escribió a ella el 28/10.
¿Dónde está?
Decime dónde está y te suelto. Te lo juro por mi vieja.

`sabado.op_entregarse`
> NUNCA TACHADA. Lo mínimo que cualquier Nico puede decir es el lugar.
En el monte. Yo te llevo.

`sabado.op_negar`
> Disponible una sola vez.
No sé de qué me hablás.

`sabado.op_huir`
> Es una acción, no una frase. NUNCA TACHADA: esa mano siempre está.
Estirar la mano hasta la linterna.

`sabado.julian_negar`
Mirame.
Mirame a la cara y decímelo de nuevo.
Tenías la mochila en tu armario.

`sabado.julian_telefono_agua`
> Después de negar, sólo si el jueves lo tiró. Al sacudirlo, el haz de la linterna caída barre el pie del paredón y lo alumbra, en dos palmos de agua. Julián lo levanta, chorreando.
…Ese es el teléfono de Cami.
Lo tiraste al agua.

`sabado.julian_espera`
> Si el jugador no elige: una cada 40 s, en orden, y vuelve a empezar. No hay final hasta que elija.
Decímelo.

`sabado.julian_espera_dos`
No me voy a ir, Nico.

`sabado.julian_espera_tres`
Tengo toda la noche.
```

Después de negar, la pregunta vuelve con esa opción tachada. **Siempre hay dos caminos reales**, con cualquier puntaje (sección 13). **Gracia de dos segundos** antes de aceptar entrada y **ninguna opción apuntada de entrada**: hay que elegir con número o con clic, para que quien venía apretando la tecla de usar no elija sin leer. **Es la única espera sin tope de la campaña**: el juego no elige por nadie, pero tampoco queda mudo (Julián habla cada 40 s).

## 11. Los dos finales

### ENTREGARSE

```text
`final.e_viva`
> Julián. Sabe la respuesta. La pregunta igual.
¿Está viva?

`final.e_no`
No.

`final.e_que`
> Después de cinco segundos de silencio. Lo suelta. Se sienta en las piedras.
¿Qué le hiciste?

`final.e_op_mate`
> TACHADA si `enfrenta()` es menor que 4. Nombrarlo entero es lo que cuesta.
La maté yo. El jueves. En mi casa.

`final.e_op_irse`
> TACHADA si `enfrenta()` es menor que 2.
No la dejé irse.

`final.e_op_perdon`
> SIEMPRE TACHADA. Ningún puntaje la habilita. No hay redención y la interfaz lo dice.
Perdoname.

`final.e_op_callar`
> Siempre disponible. Con 0 o 1 es la única: sólo le salió el lugar.
…

`final.e_julian_minuto`
> Si dijo algo.
Ella me dijo que era un minuto.
Yo le dije que la acompañaba.

`final.e_julian_callar`
> Si calló.
Ni eso.

`final.e_telefono`
> Opción extra, sólo si el celular de ella está en la mochila y Nico lo miró (`guardo`). Lo usa como prueba.
El teléfono de ella está en la mochila. Está todo ahí. Lo que le escribí.

`final.e_telefono_agua`
> Opción extra, sólo si lo tiró y Julián todavía no lo encontró (no hubo «negar»). Decir dónde está es entregar la prueba.
El teléfono está ahí abajo. Lo tiré yo.

`final.e_julian_telefono`
Ya sé lo que le escribiste. Me los mostró ella.

`final.e_caminar`
Levantate.
Caminá adelante.
```

No se camina: son **tres planos** de `plano_final.rodar`, con la cámara de Nico. Nadie habla más que esto.

1. **El sendero, de espaldas a Julián.** El haz de él en la espalda, la sombra de Nico larga adelante. En el plano, la bifurcación.
2. **El tala caído.**
3. **El claro.** Un solo prompt.

```text
`final.e_tronco`
> Plano 1. Sin «izquierda» ni «derecha»: vale viniendo de cualquier lado (croquis, sección 2).
En la bifurcación, por la huella vieja. Pasando el tronco.

`final.e_aca`
> Plano 3.
Acá.

`final.e_prompt_ayudar`
Ayudar

`final.e_no_toques`
> Si el jugador aprieta. Julián ya está de rodillas, cavando con las manos.
No la toques.
```

En el claro, ella está parada en el borde, de espaldas. El haz de Julián le pasa por encima y no hay nadie. **Es la última vez, y no es un alivio.**

Entre los troncos, del lado de la estación, un resplandor azul que gira (material emisivo, sin luz nueva). La voz de Gómez («¡Policía! ¿Quién anda?»). La voz de Sergio, una sola palabra: «¡Nico!». Funde a negro **antes** de que se vea nada en la tierra.

Tarjetas (cola `tarjetas`, hora y texto):

```text
`final.e_tarjeta_sergio`
> 22:10
Sergio había ido a Sampacho a decir lo que sabía. La madre de Nicolás había dicho el nombre del pueblo esa tarde. Llegaron juntos.

`final.e_tarjeta_domingo`
> Domingo 19/11 · 07:40
La sacaron a las siete y cuarenta de la mañana. La reconoció el hermano.
```

**Plano final** (`plano_final`, plano nuevo `entrega`): amanece. Desde el asiento de atrás del móvil, estacionado en el playón. Volvió la luz: los tubos de la marquesina prendidos de día. Doña Irma en su puerta, con Chiquito de la soga. Sergio de espaldas, hablando con Gómez. Nadie mira al auto. En el bolsillo de la campera vibra el Nokio. Nico tiene las manos esposadas atrás: el teléfono aparece en pantalla, abierto en el mensaje, **con la tecla de responder vacía**.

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

Epílogo y pantalla final. **Una sola condena**: lo que cambia no es cuánto le dieron sino quién tuvo que cargar con la prueba.

```text
`final.e_epilogo_edad`
Camila Iriarte tenía 24 años.

`final.e_epilogo_condena`
En 2008 a Nicolás lo condenaron por homicidio simple.

`final.e_epilogo_mensajes_juicio`
> Si los mensajes llegaron a la causa: el teléfono de ella apareció (estaba en la mochila, o Nico dijo dónde, o lo levantó Julián), o Nico no borró el hilo de su Nokio.
Los mensajes se leyeron en el juicio.

`final.e_epilogo_mensajes_memoria`
> Si borró el hilo y el teléfono de ella quedó en el agua sin que nadie lo señalara.
Los mensajes los contó Julián de memoria. La defensa dijo que no había constancia.

`final.e_epilogo_voz`
> Si el viernes no llamó a la casilla.
El mensaje de voz lo escuchó primero un perito. Nicolás no lo había escuchado nunca.

`final.e_epilogo_ley`
En 2012 la ley argentina incorporó como agravante matar a una mujer por violencia de género. En 2006 no tenía nombre.

`final.e_nombre`
Dijo dónde estaba.

`final.e_frase`
No arregla nada.
```

**(Guion: la figura legal, el año de la condena y la tarjeta de 2012 hay que revisarlos con alguien que sepa de derecho penal antes de publicar. No se pone monto de pena. En 2006 el agravante por vínculo no alcanzaba a una ex pareja sin matrimonio; por eso «homicidio simple».)**

### HUIR

Al elegir, la mano de Nico se cierra sobre la linterna. No hay cinemática que lo haga por el jugador.

```text
`final.h_prompt_pegar`
Pegar

`final.h_julian_no`
> Al primer golpe. Entero: no se corta.
No.
```

- **Hay que apretar tres veces.** Entre una y otra el juego espera lo que haga falta: es la misma espera sin tope de la elección, y tampoco queda muda (el agua, la respiración de Julián, y a los 40 s su mano en el tobillo de Nico).
- No se ve el golpe: la cámara es la de Nico y lo que se mueve es **el haz de la linterna**, que barre el paredón, el agua, el cielo. Se oye.
- Después del primero no hay vuelta a la pregunta.
- Después del tercero: la linterna queda alumbrando el agua. Silencio completo, diez segundos. **Ella no está en la pasarela. No vuelve a aparecer.** «Camila no aparece nunca» vale también para Nico.

No se camina de vuelta: son **dos planos** de `plano_final.rodar` y un prompt.

1. **El claro, vacío**, desde la huella vieja. Tres segundos.
2. **El auto gris**, del otro lado de la ruta, con la puerta abierta y la luz de cortesía apagada. Adentro se ven dos cosas: en el asiento del acompañante, una pila de volantes con la cara de ella; en el parasol, la foto del paredón.

```text
`final.h_prompt_arrancar`
Arrancar
```

**Plano final** (plano nuevo `huida`; sirve de base el `renault`): la ruta de noche desde adentro del auto. Empieza a llover. Sobre los volantes, el Nokio vibra y se le prende la pantalla.

```text
`final.h_llamando`
Mamá
llamando…
```

Tres veces. Funde a negro y **la vibración sigue** sobre el negro. Después, nada.

Las tarjetas dicen víctimas y ausencia. **Ninguna cuenta un plan que salió bien**: tirar el teléfono no despistó a nadie, y a ella no la encuentran por desidia, no por astucia de Nico.

```text
`final.h_tarjeta_julian`
A Julián Iriarte lo encontraron el lunes 20 de noviembre en el tajamar de El Tala. Tenía 28 años.

`final.h_tarjeta_madre`
La madre de Nicolás llegó a Río Cuarto el domingo a las siete. No la fue a buscar nadie.

`final.h_tarjeta_auto`
El auto apareció en Villa Mercedes, sin nafta.

`final.h_tarjeta_monte`
Rastrillaron el monte una tarde, con lluvia.

`final.h_tarjeta_perro`
Doña Irma no volvió a soltar al perro.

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
| **Lo guardó** (`guardo`) | Julián lo encuentra en la mochila: `julian.b_telefono`. | — | Nico puede ofrecerlo como prueba (`final.e_telefono`). Los mensajes se leen en el juicio. | Sin variante. |
| **No abrió el armario** (`sin_mirar`) | Igual que arriba. | — | Sin `final.e_telefono`: Nico no sabe decir qué hay ahí. Los mensajes se leen igual. | Sin variante. |
| **Lo tiró** (`tiro`) | La mochila sin teléfono. | Si niega, el haz lo alumbra en el agua y Julián lo levanta: `sabado.julian_telefono_agua`. | Si Julián no lo encontró, Nico puede decir dónde está (`final.e_telefono_agua`): lo usa como prueba. Si calla y además borró el hilo, los mensajes los cuenta Julián de memoria. | Sin variante: el teléfono queda donde estaba. |

Ningún final tiene frase de agradecimiento. Después de la pantalla final van los créditos y `ayuda.linea`.

## 12. Cómo se siembra el giro sin trampa

Regla: todo lo que el jugador necesita para saberlo **estuvo en pantalla antes** y dicho con verdad.

**Hasta cuándo se sostiene el secreto.** El giro tiene tres escalones, y el juego está escrito para cada uno:

1. **Martes y miércoles: no hay forma honesta de saberlo.** Nada apunta a un cuerpo. Un tipo callado, una ex que no contesta, un perro que escarba, alguien que lo sigue. La lectura ingenua es la natural.
2. **Desde el jueves a la noche, el jugador atento sabe.** La madre dice que Camila falta hace una semana, la foto de la tele es la clienta del baño, y Nico tiene el teléfono de ella. No se pretende que a esa altura alguien lea «se lo habrá olvidado». **De ahí en más el motor no es la sorpresa: es la complicidad.** El jugador sigue cargando nafta, cerrando la caja y contestándole a la madre sabiendo lo que sabe, con las manos de Nico. El viernes es eso.
3. **Lo que el sábado revela de verdad no es qué hizo Nico.** La revelación del depósito («Esta es la mochila de Cami») le revela algo a Julián, no al jugador. Lo que el jugador descubre esa noche es **quién era el que acechaba**: no un cobrador ni un celoso, sino el hermano, que hasta ayer esperaba encontrarla viva y que ahora pide que le mientan. El que da miedo durante cuatro días es la víctima.

Para el que jugó sin atender (cambió de canal, no abrió el armario, no abrió el hilo), el sábado sí es sorpresa, y la tabla de abajo le muestra al rejugar que todo estuvo.

| Día | Señal | Primera vez se lee | Al rejugar |
|---|---|---|---|
| Prólogo | «Había manejado toda la noche.» «De lo otro, ahora no.» | Una mudanza apurada. Un duelo. | Qué llevaba. |
| Mar | El Nokio apagado «desde el jueves». | No quiere hablar con la ex. | El jueves 9. |
| Mar | La mochila: «Acá no la dejo». «Es… sí. Eso.» | Es lo único que trajo. | No es de él. |
| Mar | Chiquito no se le despega de la mochila. «Le gustó la mochila.» | Un perro cariñoso. | Es el olor de ella: «Le caía bien al Chiquito». |
| Mar | «¿Y no vino?» / «Cortamos.» | Charla de vecina. | Vino. |
| Mar | Tres mensajes de Cami sin abrir y un mensaje de voz. «Ahora no.» | No quiere remover. | Son de la vereda. |
| Mar | La madre: «Dejala tranquila». | Consejo de madre. | — |
| Mar | El fijo: dice dos frases y cortan. | Equivocado. | Alguien necesitaba oírle la voz. |
| Mié | «Julián no es amigo mío.» | Un cobrador, un ex amigo. | El hermano. |
| Mié | Conoce la huella vieja sin mirar: «Por abajo del tala caído». Tarda en querer ir. | Se crió ahí. | Lo hizo el viernes, de noche, cargado. |
| Mié | «Desde la semana pasada se me para en la tranquera y llora.» | Cosas de perros. | Desde el viernes 10. |
| Mié | Chiquito no mira la figura; un minuto después, les gruñe a los pasos. | Dos sustos. | Uno solo era real. |
| Mié | La pala con barro seco en el baúl. | Rara, nada más. | El barro es del viernes. |
| Mié | La clienta tiene el pañuelo al cuello. «Es un minuto.» El baño estaba con llave. | Una mujer rara. | Su cara, su pañuelo, su frase. |
| Jue | La foto de la tele es la clienta, y el paredón es el de ayer. «Esa foto se la saqué yo.» | **El atento ya sabe.** El resto: era la novia. | — |
| Jue | «Fue a buscar unas cosas que le habían quedado y no volvió.» (sólo con volumen) | Adónde fue. | — |
| Jue | El borrador: «Cami perdoname. Yo no q», guardado el 09/11 a las 21:52. «Eso lo escribí yo.» | No pudo pedirle perdón. | La hora. |
| Jue | Tiene el teléfono de ella. «Está apagado. La alarma suena igual.» | **El atento ya sabe.** | La alarma sonó también el jueves 9, en la ruta. |
| Jue | «Si andabas solo o con una chica.» | El que lo busca cree que están juntos. | Un hermano que todavía espera. |
| Jue | El candado de la casilla abierto. Las pisadas en el sendero. La llave del pilar baja. | Ronda. | La busca a ella: cortó la luz para ver si salía. |
| Vie | «Fui yo.», tachada. | No puede decirlo. | — |
| Vie | La foto 2: Nico le habla a nadie. «Cuando pidió el baño.» | Lo que vio el miércoles no estaba. | — |
| Vie | «¿Dónde está?» atrás de la foto del baúl. | Una amenaza. | Una pregunta. |
| Vie | Sergio: «¿Vos qué día llegaste?». | Hizo la cuenta. | — |
| Vie | Chiquito no le ladra a la figura del surtidor; el monitor muestra el playón vacío. | — | — |
| Sáb | La nota: «a Sampacho». «El lunes no hace falta que vengas.» | Lo echaron. | La comisaría. |
| Sáb | Julián: «Decime que está con vos. Mentime.» | **Lo que revela el sábado:** el que acecha es la víctima. | — |

**Lo que Nico nunca dice** (para revisar clave por clave, a mano, todo `nico.*`, `cierre.*`, `martes.*` a `sabado.*` en su voz y la libreta):

- Que no sabe dónde está, que espera que aparezca, que no hizo nada, que la extraña. Tampoco se asusta «de Julián» en voz alta: lo evita.
- **«Un tipo» o «alguien» para lo que hace Julián, desde el miércoles a las 18:12.** Sabe quién es: omite el sujeto, no inventa uno.
- **Cualquier cierre que niegue algo que el jugador vio en pantalla** («No la miré», con la foto cuarenta segundos adelante).
- **Un sustantivo que vuelva a Camila una desconocida** («una mujer», «una clienta») en su voz, y cualquier afirmación de un hecho del mundo que no existió. Para la capa de culpa: verbos de percepción o el verbo de ella sin sujeto («Pidió el baño»).
- **«Ahora no»** fuera de la fila de Cami y de la casilla.

Y dos reglas de oído, para todo el elenco: **sólo dos cortes a mitad de palabra** en toda la campaña (el borrador y la casilla); **«Es un minuto»** aparece en cuatro lugares y en ninguno más: el SMS del 8/11, la clienta, Julián en el sendero y Julián en ENTREGARSE. No es muletilla de nadie.

**La libreta** sigue la misma regla. Nico anota el trabajo con cuidado (precios, la llave en el gancho, los pasos del generador) y lo otro lo empieza y lo tacha. Hace falta una marca de renglón tachado en la hoja Personal (propuesta: `~~texto~~`).

```text
`libreta.martes`
Súper 1,889. Gasoil 1,439. La llave del depósito, en el gancho.
Llamar a mamá.

`libreta.miercoles`
Chiquito se mete al monte.
~~Cami~~

`libreta.jueves`
Generador: canilla, cebador, tirar.
~~El teléfono~~

`libreta.viernes`
Gomas: lunes.
~~Decirle a mi vieja~~

`libreta.sabado`
> La hoja del sábado no tiene nada escrito.
```

## 13. Puntos: enfrentar o evadir

Invisibles. No miden ser bueno: miden si Nico mira lo que hizo o lo tapa. Se derivan de `datos.decisiones` (no hay contador acumulado): `enfrenta()` cuenta las seis, de 0 a 6. Nunca van al HUD ni a la libreta; a `ritmo.csv`, con ids neutros (`d1` a `d6`).

**No hacer nada es evadir, en las seis.** Ningún punto se gana por omisión: cada ENFRENTA exige un acto.

| # | Día | Decisión | Clave | ENFRENTA (+1) | EVADE (0) | Si no hace nada |
|---|---|---|---|---|---|---|
| 1 | Mar | La madre pregunta si fue por la plata o por Cami | `madre` | `medias`: «Por lo de Cami. No quiero hablar.» | `mentira` («quedamos bien») o `ignoro` (cortar) | `ignoro` |
| 2 | Mié | Sergio: «¿de qué te escapás?» | `sergio` | `mujer`: «De una mujer.» | `plata`, `chiste` | `nada` (12 s) |
| 3 | Mié | La pala, de noche | `tapar` | `miro`: mirar la pala y cerrar el baúl (o agarrarla y dejarla) | `volvio`: volver a tapar | `no_miro` (240 s o subir al auto) |
| 4 | Jue | La noticia en la tele | `noticia` | `escucho`: subir el volumen | `cambio`: cambiar de canal | `mudo` (40 s con la placa adelante) |
| 5 | Jue | El celular de ella | `celular_cami` | `guardo`: tenerlo en la mano en el paredón y no tirarlo | `tiro`: tirarlo al tajamar | `sin_mirar` (no abrió el armario) |
| 6 | Vie | Los mensajes de Cami | `mensajes_cami` | `abrio`: leer hasta el 6/11 | `borro`: borrarlos | `cerrados` (Atrás, o 120 s) |

No puntúan, pero quedan guardadas y cambian texto: las respuestas a la madre del miércoles, jueves, viernes y sábado; «¿Quién te anda buscando?»; «Es ella»; el volante; atender o no el fijo; quién prendió el Nokio; la casilla; quedarse quieto el sábado.

### Qué habilita y qué tacha

**HUIR y ENTREGARSE están siempre las dos.** Los puntos no eligen el final ni lo regalan: gradúan **qué puede decir Nico cuando se entrega**. Así miden lo que dicen medir (poder nombrarlo) y no bondad.

| `enfrenta()` | En el tajamar | Al entregarse, «¿Qué le hiciste?» | Sentido |
|---|---|---|---|
| 0 o 1 | Las dos abiertas. | Sólo «…». Dijo el lugar y camina sin una palabra. | El que no miró nada en cinco días puede señalar, no puede nombrar. |
| 2 o 3 | Las dos abiertas. | Se abre «No la dejé irse.» | Lo dice de costado. |
| 4, 5 o 6 | Las dos abiertas. | Se abre «La maté yo.» | Lo dice entero. |
| cualquiera | — | «Perdoname.», siempre tachada. | No hay redención. |

- **Por qué HUIR no se tacha nunca:** tacharla al que miró todo sería una redención por puntaje. El jugador aplicado recibiría un Nico incapaz de violencia una semana después de estrangularla, y ENTREGARSE pasaría a ser «el final bueno que se gana». Esa mano siempre está.
- **Por qué ENTREGARSE no se tacha nunca:** con una sola salida no hay decisión, hay un pasillo. El dueño pidió que la decisión la ejecute el jugador: tiene que existir en las 64 combinaciones.
- **La decisión la ejecuta el jugador**: una frase para entregarse; tres pulsaciones para huir.
- **El quieto:** sin entrada, Julián repite cada 40 s y no hay final hasta que el jugador elija. Es la única espera sin tope de la campaña.
- De las 64 combinaciones de enfrentar o evadir, 7 dejan sólo «…», 35 abren «No la dejé irse.» y 22 abren además «La maté yo.». La prueba las recorre todas (`prueba_conciencia`).
- Otras tachadas: «Fui yo.» (viernes, siempre: enseña la regla a todos); «Es ella» (viernes) si no escuchó la noticia; «No sé de qué me hablás» después de usarla una vez.

**(Para el dueño: su decisión decía «los puntos habilitan o tachan opciones del final». Se cumple, pero las opciones que se tachan son las de la confesión, no los dos finales. Está en la lista de la sección 15.)**

## 14. Adaptación a 2006

| Lo de hoy | En el juego |
|---|---|
| Chat con historial | La **bandeja de SMS** del Nokio. En el aparato no hay hilos: hay Recibidos y Enviados. El viernes, **la hoja de lectura** (recurso del juego) ordena por fecha los 10 de ella y los 17 de él; él, sin tildes. |
| Mensajes sin leer con vista previa | La fila **«Cami (3)»** que no se abre: «Ahora no.» El jugador ve que están y que él no los toca. |
| «Escribiendo…» | **Borradores.** Un mensaje de Nico a Cami, sin terminar, guardado el 09/11 a las 21:52. El jueves, en el corte de luz, el aparato aparece ahí (se desbloqueó en el bolsillo) y el cursor lo sigue escribiendo solo y lo borra. El borrador es real; el cursor, no. |
| Mensaje que llega cortado | Los SMS de ella con tildes, que la red parte a los 70 caracteres: «1/2», «2/2». |
| Notas de voz | La **casilla de mensajes** (*555), con el aviso de la compañía por SMS. Se lee letra por letra, con pips y filtro de teléfono; el texto se muestra siempre, con o sin subtítulos. |
| Llamadas perdidas | El SMS **«Te buscaron»** de la compañía, que lista los números que llamaron con el teléfono apagado; la agenda del Nokio les pone nombre. |
| «Visto», «en línea», última conexión | «El celular al que usted llama se encuentra apagado» al marcar a Cami desde la agenda. |
| Recordatorios | La **alarma** del teléfono de ella, que suena aunque esté apagado: los jueves a las 22:50. |
| Fotos por mensaje | **Copias reveladas** 10×15 en un sobre de laboratorio de Río Cuarto, dejadas en la bandeja de la ventanilla, con birome atrás. Nada de MMS: el LCD del Nokio es de dos tintas. |
| Publicación de búsqueda en redes | El **volante fotocopiado** con cinta en el surtidor, y el **noticiero** en la tele del shop. |
| Ubicación, rastreo | Un **mapa de rutas** con las estaciones tachadas y un locutorio: Julián llamó a todas y escuchó quién atendía. |
| Videollamada, la voz de alguien lejos | El **fijo**, que anda sin luz. El martes corta; el sábado habla. |
| Cámara del teléfono | Una **réflex de rollo**, la del padre, con rollo de 800 y sin flash salvo una vez. El flash en el monte es el susto; la foto llega dos días después. |
| Grupo de vecinos | Doña Irma, la tele prendida toda la noche y el teléfono público del kiosco de Elvira. |

Cosas que no existen y no se escriben: WhatsApp, MSN en el celular, mail, redes, hilos de conversación en el aparato, 911 en el pueblo (es el 101), Línea 144 dentro de la ficción.

## 15. Lo que tiene que decidir el dueño

Lo demás está decidido en este documento y en la conciliación de la sección 0. Esto es lo que cambia algo que el dueño dijo, o que sólo él puede resolver:

1. **Los puntos no tachan un final: tachan lo que Nico puede decir al entregarse** (sección 13). Recomendación: sí. La alternativa (tachar HUIR o ENTREGARSE por puntaje) convierte a ENTREGARSE en premio y deja al jugador pasivo con un solo botón.
2. **Geografía y clima:** El Tala se queda en la RN 8, km 662, con tajamar, reloj y puesto jesuítico arrimados; **sin autovía y sin nieve** (es noviembre). Recomendación: sí; la niebla da el mismo servicio.
3. **Título: «Ahora no».**
4. **El aviso de contenido en dos niveles** (el general no dice «femicidio»; el detalle, sí, a pedido). Recomendación: sí. No suaviza el juego: cuida el giro.
5. **Nombres:** Camila y Julián Iriarte, Norma, Delia, doña Irma. Antes de publicar, verificar que «Camila Iriarte» no sea el nombre de una víctima real y que los teléfonos del volante y del aviso no existan.
6. **La voz del mensaje de voz:** texto letra por letra con pips y respiración (lo que el juego sabe hacer), o una voz grabada para esa sola pieza. Recomendación: texto; grabar sólo si aparece la persona indicada.
7. **Revisión legal** del epílogo (figura, año, la tarjeta de 2012) y de `ayuda.linea`, con alguien del oficio.

## 16. Para pasar a `textos.md`

- **Los textos de este guion no se vuelcan a `textos.md` de una vez.** Cada paquete agrega la clave y su uso en el mismo commit (técnico §2.2): si no, `copy.py` queda en rojo por claves sin uso durante toda la obra, o con una lista blanca que tapa las huérfanas de verdad.
- Secciones nuevas en este orden: Prólogo, Martes, Miércoles, Jueves, Viernes, Sábado, La persecución (`julian.*`), Finales, y dentro de Interfaz «El celular de Nico» (`movi.*` para el aparato, `sms.*` para los mensajes, `hilo.*` para el hilo, la casilla y el borrador) y «Cierres de día» (`cierre.*`). Reemplazan a Mañana, Tarde, Noche, Madrugada, Amanecer y Finales de El Desvío.
- Las claves van **literales**: `Copy.t("sms.mama_jueves")` en el código, o la clave completa entre comillas en `bandeja_datos.gd` (`copy.py` cuenta como uso un literal que coincide con una clave definida dentro de un archivo `*_datos.gd`). Nunca armadas por concatenación.
- `hilo.cami` y `hilo.casilla` son textos largos de una sola clave. Hay que sumar los prefijos `sms.`, `hilo.`, `cierre.`, `final.`, `julian.` y `viernes.volante` a `PAPELES` de `prueba_estilo.gd`, y reemplazar ahí la regla sobre `pasado.rocio`.
- La guía de estilo de la cabecera de `textos.md` se reescribe con: la voz de Nico (omite, no miente, y las tres reglas de redacción de la sección 3), las dos capas (sección 4), que la madre no tiene tonada y escribe sin tildes, y que Julián y Camila son porteños. Se va el párrafo AMBIGÜEDAD sobre Beto.
- Los SMS de la madre y los de Nico van sin tildes ni signos de apertura **a propósito**: no corregirlos. Los de Camila llevan todo.
- Ningún texto de estas secciones nombra una tecla ni un monto en miles.
