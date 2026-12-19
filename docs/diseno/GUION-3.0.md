# El Desvío 3.0 · mapa del guion por hora

> **Documento histórico.** Describe la 3.0, «El pasado de Nico», que la 4.0 «Ahora no» reemplaza entera. No vale para escribir ni programar nada nuevo: el guion vigente es [CINCO-DIAS.md](CINCO-DIAS.md) y la biblia de personajes, [NICO.md](NICO.md).

Mapa de toda la campaña para la 3.0 «El pasado de Nico». Sirve para que cada agente sepa en qué hora cae su sistema, qué tiene que estar resuelto antes y cuánto tiempo de juego le toca. Quién es Nico, qué se puede decir de su pasado y **dónde queda El Tala** (sur de Córdoba, Ruta Nacional 8, km 662, entre Sampacho y Achiras, con las sierras de Comechingones al norte) está en [NICO.md](NICO.md). Spoilers completos.

## Reglas que valen para todas las horas

- **Las horas de `desvio.gd` (`HORAS`) son el esqueleto.** Un tramo nuevo se agrega como una hora nueva en `HORAS`, con su salto en el panel F1 (`medicion/desvio_dev.gd`) y su prueba. Un opcional se cuelga de una hora existente sin cambiar el objetivo principal.
- **Ningún tramo espera indefinidamente a que el jugador encuentre algo.** Si el objetivo depende de mirar un punto concreto (huellas, un cartel, una tapa), después de un tiempo razonable el mundo empuja: un auto que pasa, un ruido, una línea de Nico, una pista más precisa. Las pruebas de cada tramo tienen que incluir un jugador que **no** hace lo correcto y comprobar que el tramo avanza igual (ver «Pruebas» al final).
- **Sin señal de 00:10 a 03:25** en la estación y en la cantera. El Nokio funciona como agenda, linterna y reloj. Las llamadas entran por el fijo o por el teléfono amarillo.
- **Silencios.** Cada hora de la noche tiene al menos un momento en que el ambiente se calla con una causa posible (corte de luz, viento que gira, la radio que pierde la onda). Nunca dos seguidos.
- **Pasado de Nico.** Como mucho una pieza del pasado por hora, y nunca durante una visita o una decisión. Las piezas viven en `juego/pasado.gd` (ver «API para otros agentes»).
- **Córdoba.** La gente del pueblo habla con tonada cordobesa sutil; Nico y Rocío, como porteños. Las localidades, la ruta, la radio, el diario y la policía son los de la tabla «Dónde queda El Tala» de NICO.md. Ninguna línea nueva nombra la Ruta 3, el km 412, Azul ni Tres Arroyos.
- **Libreta · Conversaciones.** Nico anota **lo importante** de cada charla en una o dos líneas, en su voz. No se transcribe el diálogo. La tabla de abajo dice qué anota en cada hora.

## Duración objetivo

| Recorrido | Minutos |
|---|---|
| Directo (sólo lo obligatorio, sin perderse) | 88 a 95 |
| Normal (algunos opcionales, alguna pérdida) | 105 a 120 |
| Completo (todos los opcionales, pueblo, laguna, pesca, charlas) | 125 a 135 |

Las cifras por tramo de la tabla siguiente son **directo / completo**. La 2.9 medida en `ritmo.csv` daba 37 minutos en un recorrido apurado. El crecimiento viene de los tramos nuevos de día (Mariana, Chiquito, laguna), del 00:13 rehecho y de los opcionales del pueblo.

## Mapa

### Mañana

| Hora · clave | Qué pasa | Nuevo en la 3.0 | Dueño | Min |
|---|---|---|---|---|
| Prólogo | Relato corto de Nico, ya después de todo: el diario, ocho meses en lo de la madre, la policía que pregunta primero por Buenos Aires. | Texto reescrito (`prologo.relato_nico`). | Agente 1 | 1 / 1 |
| 10:37 `manana` | Sergio encarga las fotos para Elvira. Bici. El sobre junto al fijo. | SMS de Rocío (caja de tubos) y de la madre (revista), ya existentes y ajustados a la biografía. Arreglos del interior (góndolas, mostrador, sobre visible, heladeras). | Agentes 1, 3 | 4 / 7 |
| 11:05 `pueblo` | Kiosco de Elvira, foto del cumple con la chata, remisero, tubo de la cantera. | Vecinos nuevos (viejo cascarrabias, nieto, borracho, doña del kiosco, vecina, verdulero con bocina), puestos de miel y picadas, carteles del pueblo, animales (caballos, cotorras, conejos). | Agentes 7, 8, 9 | 9 / 22 |
| 12:00 `regreso` | Libro de la gomería, charla con Sergio, almuerzo opcional con la madre. | **Mariana de día**: está en la gomería inflando una goma del Clio; charla corta, Nico la ayuda (ver abajo). **Número privado** llama al Nokio y nadie habla. Casa: bolso sin desarmar y carta documento del Ruso. | Agentes 11, 1 | 7 / 16 |
| 14:30 `siesta` (nueva) | Sergio llama: Chiquito no volvió del pueblo. Nico sale a buscarlo. | **Chiquito perdido**: pistas por el pueblo (cartel «CHIQUITO VOLVÉ», vecinos que lo vieron, ladridos lejanos). Lo encuentra enredado en un alambrado cerca de la laguna; corta la soga con el facón del padre. **Laguna y pesca** opcional en el mismo viaje. | Agentes 11, 10, 5 | 10 / 25 |

### Tarde

| Hora · clave | Qué pasa | Nuevo en la 3.0 | Dueño | Min |
|---|---|---|---|---|
| 16:20 `turno` | Lista de Sergio: bolsas, trapear, reponer. | **SMS de la madre**: «vino un señor a preguntar por vos». **Llama Rocío** (opcional, con decisiones). **Charla con Sergio** sobre el taller y Osvaldo (opcional). Interacciones con animación (Agente 4). | Agentes 1, 4, 5 | 9 / 16 |
| 17:15 `vial` | Beto en el surtidor 2. La flecha. | Beto lo llama por su nombre: primera rima con las llamadas. Sin cambios de guion. | — | 3 / 5 |
| 18:00 `cartel` | La flecha en el cruce. | Carteles del pueblo frente a la estación (Agente 8). | Agente 8 | 4 / 8 |
| 19:46 `relevo` | Tanques, patente en la pared, relevo con Sergio. | **Medir arreglado** (Agente 5). Papel de la patente colgado en la pared (Agente 3). **Un 011 pregunta por Nicolás** y corta. Sergio se despide con una línea que depende de la charla de las 16:20. | Agentes 5, 3, 1 | 6 / 10 |

### Noche

| Hora · clave | Qué pasa | Nuevo en la 3.0 | Dueño | Min |
|---|---|---|---|---|
| 20:15 `familia` | La familia de Villa Mercedes rumbo a Monte Hermoso (bajan por la 35 desde Río Cuarto), carga y cobro. | Máquina de café en lugar de la mesa de ofertas (Agente 3). | Agente 3 | 5 / 8 |
| 21:35 `matrimonio` | Oscar y el parte de tránsito de la AM de Río Cuarto. | Sonido de noche: lechuza, perros lejos, **primer aullido** lejos del lado de las sierras, primer silencio (Agentes 6, 13). | Agente 6 | 4 / 6 |
| 22:13 `clio` | Mariana carga nafta. | Ahora **ya la conocemos**: saluda a Nico por el nombre, se acuerda de la goma de la mañana. El delfín ya lo vimos de día. Las pausas de diálogo arregladas (Agente 4/2). | Agentes 11, 2 | 5 / 8 |
| 23:35 `ruben` | Rubén, el libro rojo, el monitor. | Tele de cámaras en el depósito o detrás del escritorio (Agente 3). | Agente 3 | 6 / 10 |

### Madrugada

| Hora · clave | Qué pasa | Nuevo en la 3.0 | Dueño | Min |
|---|---|---|---|---|
| 00:10 `comprobar` | El cruce: la flecha movida, la mariposa en el pasto, trabarla o dejarla. | — | — | 3 / 5 |
| 00:13 (dentro de `comprobar`) | **Rehecho.** Hoy, si el jugador no mira las huellas, `desvio.gd` `_seguir_rastro()` espera sin fin. 3.0: (1) a los 40 s sin mirar el barro, Nico piensa en voz alta dónde mirar; (2) a los 75 s **viene un auto** por la ruta, despacio; sus faros barren las huellas (las deja a la vista). Si Nico va a anotarle la patente, el auto apaga las luces y **se pierde** por la huella de la cantera (explicable: dobló sin luces). (3) De vuelta en el shop, **espera**: la libreta pide «Hacete algo»; mate, birra, café, agua o un pucho. Al terminar el ritual, o a los 90 s, suena el fijo (00:30). | Agentes 5, 13, 4 | 4 / 9 |
| 00:30 `llamada` | Mariana llama desde la cantera o desde el kiosco. | La desaparición duele porque la conocimos de día. «Buscar a la chica desaparecida» como objetivo explícito. | Agente 11 | 3 / 5 |
| 01:00 `buscar` | La cantera: el Clio, el ticket, el delfín, la casilla del sereno. | El teléfono amarillo se queda en la cantera para el pueblo; la estación usa su fijo (Agente 3/8). El facón abre la caja de vales (opcional). | Agentes 11, 8 | 10 / 18 |
| 02:00 `aviso` | El último viajero. | — | — | 2 / 4 |
| 03:12 `amenaza` | Beto en la ventanilla. | Silencio central: se calla todo antes del golpe (Agente 13). **Facón, momento 1:** opción de sacarlo y dejarlo ver por el vidrio (ver NICO.md, «El facón del padre»). | Agente 13 | 3 / 5 |
| 03:16 `decision` | La planilla. | — | — | 2 / 4 |
| 03:25 `salida` | La retirada y la última llamada. | **Facón, momento 2:** si Beto lo agarra, cortar para zafar o trabar la puerta. Consecuencias en el amanecer y en los finales. | Agentes 13, 5 | 2 / 4 |

### Amanecer y finales

| Hora · clave | Qué pasa | Nuevo en la 3.0 | Dueño | Min |
|---|---|---|---|---|
| 06:14 `amanecer` | Depósito, teléfono, Sergio, declaración. | Vuelve la señal: **«Te buscaron: Número privado, 03:14»**. El jugador sabe que a esa hora Beto estaba en la ventanilla. Nadie lo explica. | Agente 1 | 5 / 8 |
| Final | Uno de los tres finales. | Variantes por `datos.facon` (la policía se lo pide, el diario lo menciona, Delia lo guarda). | Agentes 5, 13 | 1 / 2 |

Suma directa ≈ 88 a 95 min (incluye caminatas). Suma completa ≈ 130 a 135 min.

## La mudanza a Córdoba (qué cambió en la 3.0)

La 3.0 muda El Tala al sur de Córdoba. Lo hizo el Agente 1 en código, carteles y guion; los demás agentes lo respetan en todo lo nuevo:

| Antes (2.9) | Ahora (3.0) |
|---|---|
| Ruta Nacional 3, km 412 | Ruta Nacional 8, km 662 (`cartel.ruta_km`, `mapa.km`, tótem, ticket, club) |
| Azul (ciudad cercana, donde vive Vero, la mentira a Rocío) | Río Cuarto |
| «En la tres, entre Azul y Bahía Blanca» | «En la ocho, entre Río Cuarto y Villa Mercedes» |
| Mariana de Bahía Blanca | Mariana de Villa María |
| Osvaldo murió en Azul | Osvaldo murió en Venado Tuerto |
| Recital en La Plata | Recital en Córdoba |
| Diario «El Regional», edición del sur | El mismo, de Río Cuarto; «Policiales / Ruta 8» |
| Comisaría sin nombre | Destacamento de El Tala, comisaría de Sampacho |

Hecho por el Agente 8 (ver «Mapa de El Tala» abajo): **sierras de Comechingones** en el horizonte norte y noroeste y la cartelería del frente. Pendiente de otros agentes: **tonada** fina en todas las líneas de la gente del pueblo (Agente 2), música de la FM del pueblo con algo de cuarteto y folclore cordobés (Agente 6 o 15).

## Mapa de El Tala (3.0)

Para todos los agentes que sumen algo al pueblo. Coordenadas del mundo en metros: el norte es -Z, la Ruta 8 corre sobre X en Z = -23 (hacia +X, Río Cuarto) y el playón de la YPN ocupa X ±18, Z -18 a 10. Lo caminable está en `afueras.gd` (`CAMINABLE`, `BORDES`); lo nuevo de esta tanda, en `juego/caserio.gd`.

```
         Z -98 ┌──────────────────── monte (talas y caldenes) ─────────────────────┐   sierras de Comechingones
               │  casa del oeste    rancho   estancia   rancho      casa del molino │   (pintadas en el cielo,
         Z -75 │  (-54,-40)        (-16,-44)          (22,-44)     (77,-40)  molino │    al norte y noroeste)
         Z -31 │ ─ alambrado ─ tranquera ─────── poste de tablas (8,-30) ──────────  │
         Z -23 │═══════════════════════ RUTA NACIONAL 8 · km 662 ════════════════════│
         Z -17 │  gomería  [ YPN · playón ]   alambrado caído → atajo   garita (59)   │
         Z  10 │                               puestos miel/picadas (45, 12-19)    │
               │  monte          tablas (45,21)   │ granja/corral (62,7) · gallinero │
         Z  50 │                     FM (70,50)   │ Los Talas (calle de tierra X 50) │
         Z  70 │           kiosco (45,61)  plaza (67,70)  capilla y campanario (84,72)│
         Z 100 │           casa 128, radio, remís     club (78,108)   huella tambos →│
         Z 135 │ ─────────── último alambrado ─── tranquera (50,135) ───────────────│
         Z 147 │                          ╭─ LAGUNA (60..108, 146..178) ─╮          │
               │        monte             │ muelle (80,147)              │  monte   │
         Z 194 │                          ╰──────────────────────────────╯          │
         Z 210 └──────────── monte ─────── boca del camino (X 44..56) ─────── monte ─┘
              X -116                   X 0          X 50                X 130     X 172
```

| Lugar | Dónde | Qué hay | Dónde está el código |
|---|---|---|---|
| Casas de enfrente | Ranchos de la estancia (-16,-44) y (22,-44); casa del oeste (-54,-40); casa del molino (77,-40.5), al lado del potrero de las vacas | Ventanas con cortinas: alguien cruza, alguien corre la cortina para mirar. Golpear: de día contesta una voz sin abrir; de noche se apaga la luz. La del oeste tiene la tele prendida toda la noche; la del molino se acuesta a las 23:35 y cada tanto se desvela a la madrugada. | `caserio.gd` (`Ventana`, `_vivir`, `golpear`) |
| Poste de tablas | Banquina norte, frente al playón (8,-29.7) | EL TALA, Kiosco Elvira, Miel pura de monte, Picadas Don Roque. Se lee (`af_frente`). | `caserio._poste_frente`, `herramientas/carteles.py` (estilo `tabla`) |
| Granja | En la esquina del corral, al costado de la senda de la casilla (53.8, 12.2) | Cartel de tablas y la lata de los huevos (`af_granja`). | `caserio._granja` |
| Tablas de algarrobo | Al lado del puesto de picadas (45.2, 21.1) | Caballete con cinco tablas y el cartón de precios (`af_tablas`). | `caserio._tablas` |
| Capilla y campanario | Plaza, costado sur de la capilla (83.4, 74.6) | Torre de 10 m con la campana que se hamaca cuando toca la capilla (`campo_sonoro` llama a `caserio.campana()`). | `caserio._campanario` |
| FM Pampa Adentro | (70, 50) | Baliza roja en la antena (titila de noche, sin niebla) y lamparita «al aire» que se apaga de 23:35 a la mañana. `caserio.baliza_apagada` la calla. | `caserio._antena`, `chacra._emisora` |
| Caminos secundarios | Atajo del alambrado caído a los puestos; huella a la casa del molino; huella a la casa del oeste; huella de los tambos (X 98 a 153, Z 101 a 108); huella de la laguna (de Los Talas en Z 139 al muelle) | Tierra pisada; las de vehículos con dos surcos. | `caserio._caminos` |
| Monte | Franjas `MONTE` detrás de todo el perímetro | Talas, caldenes y matas en MultiMesh, sin sombra ni cuerpos. Deja libres la ruta, la boca del camino al sur y la laguna. | `caserio._monte` |
| **Laguna (reservada)** | `caserio.LAGUNA` = Rect2(60, 146, 48, 32); muelle en `caserio.MUELLE` = (80, 0, 147) | **La arma la tanda C** (Agente 10). Hoy hay pasto, la huella que baja desde Los Talas hasta el muelle y el monte alrededor. Para abrirla: sumar el rectángulo de la laguna y la huella a `afueras.CAMINABLE`, mover el tramo sur de `BORDES` y del alambrado (`afueras._alambrados`, Z = 135) y poner la tranquera de Los Talas abierta. El monte ya deja 8 m de orilla libre. | `caserio.gd` |

Reglas para lo que se sume: lo quieto va a los lotes de `afueras` (`_p`, `_pt`); lo que se mueve, en un sector de `j.cercania` con margen igual a la distancia desde la que se ve; cada lugar nuevo, con su mirador. Ver [Rendimiento](../Rendimiento.md).

## Mariana de día (12:00)

Para el Agente 11. Lo que tiene que quedar:

- Mariana tiene 26 años, es de Villa María (Córdoba, con tonada) y vino a ayudar a su hermana, maestra de la escuela de El Tala, con la feria del domingo. A la tarde se va a Río Cuarto a buscar cosas para la feria; vuelve de noche por la 8 (eso explica el 22:13 y «quedé en llamarla desde Río Cuarto»). El delfín del espejo se lo trajo la hermana de Mar del Plata.
- A las 12:00 está en la gomería con una goma baja del Clio. Nico la ayuda con el inflador. Ella cuelga el delfín del espejo delante de él («a las dos cuadras lo saco»). Le pregunta si es de acá; Nico dice «más o menos». Es la única persona del día que no sabe nada de él.
- Nada de romance explícito. Simpatía, una broma, un nombre. A la noche saluda «¡Nico! El de la goma».

## Chiquito perdido (14:30, nueva hora `siesta`)

Para los Agentes 11, 10 y 5. Lo que tiene que quedar:

- Chiquito es el perro de la estación. A la siesta Sergio llama a lo de la madre (o al Nokio, con señal): «Chiquito no volvió. Si lo ves, traelo». Es el objetivo de la hora.
- Pistas que se pueden perder: la pintada «CHIQUITO VOLVÉ» (ya existe), el nieto que lo vio ir para la laguna, ladridos lejanos que se callan de golpe (silencio con causa: el perro se queda quieto enredado).
- Lo encuentra enredado en un alambrado o una soga de pesca cerca de la laguna. **Usa el facón del padre** para cortar la soga. Primera vez que el jugador lo tiene en la mano; Nico piensa algo del padre (una línea). Desde acá el facón queda en el cinto para el resto de la campaña (herramienta siempre; defensa sólo en los dos momentos del clímax).
- La pesca es opcional en la misma salida. Con el facón corta la carnada.
- Prueba obligatoria: un jugador que no encuentra a Chiquito en 6 minutos de juego tiene que recibir una pista más precisa, y a los 10 Chiquito vuelve solo a la estación (el tramo nunca se traba).

## Conversaciones en la libreta (qué anota Nico)

Para el Agente 12. Una entrada por charla importante, una o dos líneas, en la voz de Nico, con la hora:

| Hora | Charla | Qué anota (idea, no copy final) |
|---|---|---|
| 10:37 | Sergio, el encargo | Fotos a Elvira. Probar el tubo de la cantera. |
| 11:05 | Elvira | La chata en la foto: VDL 731. (Si la vio.) |
| 12:00 | Mariana en la gomería | Mariana, la del Clio blanco. Va a la escuela. |
| 12:00 | Mamá (opcional) | Rocío llamó a casa. Sabe lo de la piecita. |
| 14:30 | Vecinos sobre Chiquito | Dónde lo vieron. |
| 16:20 | Rocío (opcional) | Lo que le dijo de dónde está. La caja de tubos. |
| 16:20 | Sergio, el historial (opcional) | Lo de Osvaldo y el gasoil. Lo que Sergio espera. |
| 17:15 | Beto | Que sabía su nombre. La flecha para la escuela. |
| 19:46 | Sergio, relevo | A las seis lo releva. Cerrar el frente si llueve. |
| 20:15 a 22:13 | Visitas | Patente, monto y qué camino le indicó. |
| 23:35 | Rubén | VDL 731 es de Beto. Beto preguntó a qué hora entraba. |
| 00:30 | Mariana por teléfono | Dónde está, qué dijo del de chaleco. |
| 03:12 | Beto | Lo que pidió que firme. |
| 06:14 | Sergio | Lo que va a declarar. |

Las anotaciones de las llamadas del pasado ya están en `juego/copy/textos.md` bajo «Pasado de Nico» (`pasado.nota_*`): `pasado.gd` las expone en `notas()`.

## Sonido por hora (resumen para el Agente 6)

- 10:37 a 14:30: pájaros, cotorras, horneros, chimangos, camiones en la ruta, viento suave, radio FM del pueblo, perros, campana de la iglesia a las 12, chicos jugando.
- 16:20 a 19:46: chicharras, viento que crece, primeros truenos lejos, la radio de la estación.
- 20:15 a 23:35: lechuza, zorro, perros cimarrones lejos, hojas, viento con lluvia, camiones espaciados. El **aullido** (como de lobo; en Córdoba no hay lobos y nunca se ve) suena como mucho dos veces por noche, lejos, y después el campo se calla.
- 00:10 a 03:25: **silencios**. Sobre el silencio: pasos en el ripio, un silbido que podría ser el viento en la chapa, respiración en la línea, murmullo de radio de la casilla. Nunca música de suspenso tapando un diálogo.
- 06:14: pájaros que vuelven de a uno, el primer micro.

## API para otros agentes (`juego/pasado.gd`)

Nodo del director (`desvio.pasado`). Lo que exporta:

| Miembro | Qué hace | Quién lo usa |
|---|---|---|
| `mensajes(lista: Array) -> Array` | Suma a la bandeja los SMS del pasado (madre a las 16:20, aviso «Te buscaron» a las 06:14) con el mismo formato que `celular.mensajes()`: `[contacto, hora, texto, respuestas]`. | `celular.gd` (Agente 12 si lo rehace) |
| `perdidas() -> Array` | Líneas para «Perdidas» (`"Número privado  12:00"`…). | `celular.gd` |
| `sonando: String` | Id de la llamada que está sonando o `""`. | `celular.gd`, HUD |
| `atender()` | Atiende la llamada que suena (abre el diálogo). `desvio.celular()` lo llama antes de abrir el teléfono. | `desvio.gd` |
| `avanzar(dt)` | Programa y hace sonar las llamadas. Se llama desde `desvio.avanzar()` con el jugador libre. | `desvio.gd` |
| `notas() -> Array` | Anotaciones personales ganadas (`[hora, texto]`). | Libreta (Agente 12) |
| `billetera()` | Muestra la foto de la billetera. Hoy se abre sentado con {tecla_inspeccionar}. | `descanso.gd`, inventario |
| `datos` usados | `pasado_<id>` (`atendida`, `perdida`) y `pasado_hora_<id>`; `pasado_sms_madre`, `pasado_sms_avisos`; `sergio_historial` (`verdad`, `excusa`, `corto`), `sergio_recomienda`, `sergio_cierre`; `rocio_pregunto` (`quien`, `nadie`), `rocio_dijo` (`mentira`, `corto`); `capital_dijo` (`si`, `no`); `billetera`. | Todos |

## Pruebas

- `prueba_pasado.gd` recorre las tres llamadas atendidas y perdidas, la bandeja, la billetera y la charla con Sergio, y comprueba que ninguna llamada suene durante una visita, una decisión ni sin señal.
- Cada tramo nuevo de esta tabla trae su prueba con un **jugador perdido**: no hace lo que pide el objetivo, camina hacia otro lado, abre la libreta, y el tramo tiene que avanzar o empujar igual dentro de un tiempo acotado.

## El Nokio y Conversaciones (`juego/celular.gd`, `juego/charlas.gd`)

API para los demás sistemas. Detalles de juego en [Pruebas](../Pruebas.md#el-nokio).

| Miembro | Qué hace |
|---|---|
| `celular.senal() -> int` | Rayitas de 0 a 4 según dónde está Nico (antena del lado del pueblo; pasando la tranquera de la cantera, 0). De noche (`NOCHE`) siempre 0. `pasado.gd` no hace sonar nada sin rayitas y el aviso de SMS espera a que vuelva la señal. |
| `celular.bateria() -> float` | Carga de 0 a 1: baja con la hora del reloj y con `datos.nokio_gasto` (linterna, viborita). Nunca llega a 0. |
| `celular.timbre()` | Un toque del tono elegido (`nokio_tono`, `nokio_tono2` o `nokio_vibra`, de `herramientas/sonidos_nokio.py`) con su rótulo. Lo usa `pasado.gd` en cada toque. |
| `celular.linterna() -> bool` | Si la linterna chica está prendida (`datos.nokio_luz`). La luz es un `SpotLight3D` sin sombra colgado de la cámara de Nico. |
| `Charlas.agregar(d, clave, nombre)` | Una anotación propia en Conversaciones (clave de `textos.md`, nombre como lo conoce Nico), una sola vez por clave, con la hora del reloj. Para vecinos, Mariana de día, Chiquito. |
| `Charlas.anotar(d, accion, nombre)` | Lo llama `episodio.hablar()` con cada nodo de diálogo: guarda la primera vez (`datos.charlas`). Qué se anota de cada nodo está en `Charlas._nota()`; un nodo sin entrada no deja nota. |
| `Charlas.lista(d, quien = "") -> Array` | `[hora, nombre, texto]` de la más vieja a la más nueva. |

`datos` del Nokio: `nokio_luz`, `nokio_gasto`, `nokio_tono` (0 clásico, 1 campanita, 2 vibrar), `nokio_sin_senal`, `viborita_record`. De Conversaciones: `charlas`, `charlas_propias`.
