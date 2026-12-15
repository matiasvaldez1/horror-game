# Revisión editorial 1.0.1

Revisión completa de `juego/copy/textos.md` en el orden en que se juega, más la plata de 2006. El objetivo es que cada personaje suene a una persona de la Ruta 3 en noviembre de 2006 y que Nico no le explique al jugador lo que el jugador ya entendió o tiene que descubrir.

Reglas de convivencia: solo se reescribió el texto de claves que existen en 969f381. No se renombró, borró ni movió ninguna clave. Las claves reservadas a otros paquetes (`mariana.desvio`, `ayuda.*`, `pausa.controles`, `ajustes.*`, `portada.*`, `final.*`, `creditos.*`) no se tocaron. Más abajo hay sugerencias para que el director las aplique al integrar.

Resultado: 42 claves reescritas, ninguna clave nueva y ninguna para borrar. `python3 herramientas/copy.py` pasa en verde, con el chequeo de miles incluido. `prueba_copy` da 0 fallos y las tres rutas de `--historia` terminan con 0 errores.

## Pasada por personaje

Cada personaje se revisó con todas sus claves. Lo que funciona quedó como estaba. Los cambios están en la tabla de la sección siguiente.

- **Sergio** (`relevo.*`, `mariana.ser_*`, `telefono.ser_*`, `telefono.recordatorio.*`, `objeto.romper.*`, `madrugada.casa`, `madrugada.ayuda_viene.sergio`). Encargado de unos cincuenta años. Habla con frases cortas, dice «pibe», «¿eh?» y «che» y repite las órdenes. El registro se sostiene. Se corrigió una repetición y una frase que sonaba traducida. `mariana.ser_viaje` explica ahora cómo sabía que era «la chica», en línea con lo que dice el hombre en `madrugada.insiste_encargado`.
- **Mariana** (`mariana.*` salvo `desvio`, `madrugada.fijo`, `llave`, `pasos`, `perdida`, `puerta`, `dos_golpes`, `protegida.*`, `nico_*`). Treinta y cuatro años, trabaja en un taller y se está escapando. Es amable y apurada y pide disculpas por todo. La panadería de la madre y los libritos le dan una vida propia. Se ajustaron su reacción al susto (ahora queda como indicio al revisarla después), una repetición y «ventana/ventanilla».
- **Rubén** (`ruben.*`, `mate.convidar.ruben`). Repartidor conocido de Sergio, de trato familiar («pibe», «flaco»). Se aclaró a qué se refiere «dejale luz».
- **El camionero** (`camionero.*`). Es correcto, con «pibe» en cada línea, como un cliente apurado. Se cerró una sola frase que no tenía verbo. «Cola-Coca» y «Derbi» quedan como marcas parodiadas, igual que en el resto del juego.
- **El hombre** (`madrugada.agua`, `buscar*`, `termo*`, `ronda*`, `duda`, `f100`, `duplicado*`, `insiste_*`, `firma`, `espera_afuera`, `agua.revela`, `no_ibas_despertar`, `vas_atender_eso`). Usa «maestro», tiene una cortesía de más y nunca levanta la voz. Se quitó el «Sí» que no respondía la pregunta, el «pobrecita» y la doble negación después de la F-100.
- **La comisaría** (`madrugada.comisaria*`, `madrugada.ayuda_viene.comisaria`). Trata de usted y usa fórmulas del oficio («Ya sale un móvil»). No necesitó cambios.
- **El muchacho del número equivocado** (`telefono.eq_*`). «Remises La Estrella» y Tres Arroyos están bien. No necesitó cambios.
- **Nico.** Diecinueve años y tres semanas de trabajo. Relata en pasado, desde un tiempo posterior. Se unificó el tiempo verbal en avisos que se habían pasado al presente (casa, gomería, perro y afueras). Se recortaron los pensamientos que cerraban pistas (siguiente sección) y se corrigió «primer turno» por «primera noche».
- **Relato** (`intro.*`). Ortografía, fecha y lugar en orden: el 14/11/2006 cae martes, y también se verificaron el sábado 11, el lunes 13, el sábado 25/11 y el viernes 17. No necesitó cambios.
- **Avisos y objetivos** (`objetivo.*`, `guia.*`, `tareas.*`, `mundo.*`). Se corrigieron la concordancia de tiempos («quería… antes de que cayera») y la tilde de «da».
- **La lista de Sergio** (`lista.*`). Es un papel escrito por Sergio, con abreviaturas propias. Se sostiene tal cual.
- **Papeles** (`gomeria.sabado_11_mendez`, `mundo.ticket.*`, `afueras.diario`, `final.planilla*`). El libro de Tito y el ticket cierran (15,88 L × $ 1,889 = $ 30,00). Al diario le faltaba el nombre del Servicio Meteorológico.

## Cambios, clave por clave

### Sergio

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `relevo.rel_chapa` | El depósito da afuera por la puerta de chapa. Si golpean la chapa, fijate bien quién es. Rubén golpea dos veces, cortito. | El depósito da afuera por la puerta de chapa. Si golpean ahí, fijate bien quién es. Rubén golpea dos veces, cortito. | «chapa» dos veces en dos oraciones seguidas. Sergio habla corto y sin repetir. |
| `telefono.recordatorio.donde.trapear` | El balde y el trapeador están en el depósito. El shop se marca todo con el barro. | El balde y el trapeador están en el depósito. Con este barro, el shop se marca enseguida. | «El shop se marca todo con el barro» se leía como traducido. Ahora es una queja de encargado. |
| `mariana.ser_viaje` | Llamó un tipo a casa por eso. Que se le quedó la mujer en la ruta. Le dije que hasta que me fui no había parado nadie. | Llamó un tipo a casa preguntando. Que se le había quedado la mujer en la ruta, con el Renault del Vasco. Le dije que hasta que me fui no había parado nadie. | Explica cómo Sergio sabía que era «la chica»: el hombre ya había llamado preguntando por el Renault del Vasco. Esto prepara la línea del hombre «soy el que lo llamó por la chica» (insiste_encargado), y Sergio entregó a Mariana sin saberlo. Sirve como indicio retrospectivo y no adelanta nada. |

### Mariana

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `mariana.reaccion.cerca` | —Uy… perdón. Estás muy encima. | —¡Ay! Me asustaste. | «Perdón. Estás muy encima» la hacía pedir disculpas por algo que hacía Nico. Ahora se sobresalta como alguien que se escapa, y la escena cobra sentido al revisarla después. |
| `mariana.favor` | ¿Te molesta si paro un rato donde están los camiones? Hace un rato cabeceé al volante. | ¿Te molesta si paro un rato donde están los camiones? Recién cabeceé al volante. | «Un rato» dos veces en la misma línea. |
| `madrugada.llave` | Es mi ex. Todavía tiene una copia de la llave. Me encerré cuando lo vi bajar de una camioneta. ¿Sigue en la ventana? | Es mi ex. Todavía tiene una copia de la llave. Me encerré cuando lo vi bajar de una camioneta. ¿Sigue en la ventanilla? | «Ventana» por «ventanilla», como dicen el cartel y el resto del juego. Así el jugador ubica el lugar sin dudar. |

### Rubén

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `ruben.envases` | Te traje los envases, pibe. Dos golpes cortitos y sabés que soy yo. Ah, dejale luz a la chica del Renault. | Te traje los envases, pibe. Dos golpes cortitos y sabés que soy yo. Ah, y dejale prendida la luz del playón a la chica del Renault. | «Dejale luz» era ambiguo. Ahora se entiende como un gesto de cuidado concreto. |

### El hombre

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `madrugada.buscar` | Sí, mi señora. Viene atrás, tapada con la campera. La pobrecita no da más. | Mi señora. Viene atrás, tapada con la campera. La pobre no da más. | Contesta a «¿Y la mujer que manejaba el Renault?», que no admite sí o no. El «Sí» inicial no cerraba y «pobrecita» le quitaba frialdad. |
| `madrugada.duplicado_f100` | Ni idea de qué me hablás. Buscame el vale del Renault, dale. En la copia que te quedaste figura la hora, ¿no? | Preguntás mucho vos. Buscame el vale del Renault, dale. En la copia que te quedaste figura la hora, ¿no? | Llega después de «No. ¿Quién te habló de una F-100?» y de «Nadie. Pregunto.». Con «Ni idea de qué me hablás» negaba dos veces y perdía amenaza. «Preguntás mucho vos» muestra que la pregunta le molestó y deja la conclusión al jugador. |
| `madrugada.duplicado_relevo` | Mejor. Así le preguntamos a los dos. ¿Me das un duplicado del vale del Renault? En la copia de ella no se lee la hora. | Mejor, así lo espero. Mientras tanto pasame un duplicado del vale del Renault, que en la copia de ella no se lee la hora. | Responde a «El encargado. Está por llegar.». En «Así le preguntamos a los dos» no se sabía a quiénes se refería. Ahora finge calma («así lo espero») y vuelve al vale. Se mantiene «en la copia de ella» a propósito. Ver la nota sobre la mentira. |

### Nico

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `mariana.descanso` | Se estacionó al costado. Podía consultar con Sergio lo del vale por el fijo. | Se estacionó al costado. Si me quedaba alguna duda con el vale, podía llamar a Sergio por el fijo. | «Podía consultar con Sergio lo del vale» sonaba a objetivo de menú. Ahora es una duda propia de un pibe en su primer turno. |
| `mariana.renault` | Se había hecho un ovillo en el asiento de atrás. Apenas se le veía el sol de la campera. | Se había hecho un ovillo en el asiento de atrás. Apenas se le veía el borde de la campera. | «El sol de la campera» no se entendía porque la campera no tiene estampado. |
| `ruben.ruben_fue_sergio` | Rubén se fue. Sergio me había dejado una lista pegada al lado de la caja. | Rubén se fue. Quedaba lo de la lista. | Repetía al jugador dónde estaba la lista, algo que ya sabía desde el relevo. Alcanza con recordar que quedan tareas. |
| `camionero.cli_paga.r1` | Ni idea. Capaz que alguno durmiendo. | Ni idea. Capaz que es alguno durmiendo. | Faltaba el verbo («Capaz que alguno durmiendo»). |
| `madrugada.agua.r2` | ¿Viene con la chica que me pidió que la despierte a las tres y media? | ¿Viene con la chica que me pidió que la despertara a las tres y media? | Concordancia de tiempos: «me pidió que la despertara». |
| `madrugada.perdida.r1` | Voy a la ventana. Quedate ahí. | Voy a la ventanilla. Quedate ahí. | Ventanilla, por la misma razón. |
| `madrugada.duda.r3` | ¿Usted tiene una F-100 gris? | ¿Esa F-100 gris es tuya? | Nico tutea al hombre en todas las respuestas («Esperá», «dejame»). El «usted» aparecía solo en esta. «¿Esa F-100 gris es tuya?» suena a pregunta de playero. |
| `madrugada.insiste.r2` | Esperá afuera. Ahora te averiguo. | Esperá ahí. Ahora te averiguo. | El hombre ya está afuera, en la ventanilla. «Esperá afuera» no tenía sentido. |
| `tareas.espejo.limpio` | Ojeras de primer turno y el pelo aplastado. Iba a tener esta cara hasta las seis. | Ojeras de primera noche y el pelo aplastado. Iba a tener esta cara hasta las seis. | Hace tres semanas que trabaja, así que no es su primer turno. Es su primera noche. |
| `utileria.freezer` | Palitos de agua y dos potes con escarcha de otra temporada. Lo cerré antes de que se escape el frío. | Palitos de agua y dos potes con escarcha de otra temporada. Lo cerré antes de que se escapara el frío. | Concordancia: «antes de que se escapara». |
| `utileria.extintor` | Cargado hasta marzo de 2007, con la aguja en verde. Ojalá no tener que leer las instrucciones. | Cargado hasta marzo de 2007, con la aguja en verde. Ojalá nunca tuviera que leer las instrucciones. | «Ojalá no tener que leer» no es natural en castellano. |
| `utileria.casa.primera` | Golpeé dos veces. Nadie. A esta hora en El Tala duermen todos. | Golpeé dos veces. Nadie. A esa hora en El Tala dormían todos. | Relato en pasado, como el resto de la voz de Nico. |
| `utileria.casa.otra` | No iba a insistir. Eran las tres de la mañana. | No iba a insistir. No a esa hora. | «Eran las tres de la mañana» falla si el jugador golpea antes de las tres. Se puede llegar al paraje desde el relevo. |
| `gomeria.persiana_algo_abajo` | Hay algo abajo de la persiana. Así no baja. | Había algo abajo de la persiana. Así no bajaba. | Relato en pasado. |
| `perro.mirar.cucha` | Un cartón con una manta encima, contra la pared seca. Alguien le armó un lugar. | Un cartón con una manta encima, contra la pared seca. Alguien le había armado un lugar. | Relato en pasado (pluscuamperfecto). |
| `perro.mirar.manta` | Una manta de cuadros llena de pelos negros. Está tibia todavía. | Una manta de cuadros llena de pelos negros. Estaba tibia todavía. | Relato en pasado. |
| `afueras.borde` | Más allá no hay nada. Mejor no alejarme de la estación. | Más allá no había nada. Mejor no alejarme de la estación. | Relato en pasado. |

### Nico (explica de más)

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `mundo.auto.bxr_406_era` | BXR 406. Era el mismo auto que había atendido hacía dos horas. | Un Renault 9 blanco. BXR 406. El capó todavía estaba caliente. | «Era el mismo auto que había atendido hacía dos horas» resolvía la pregunta de la prueba (PLAN: «si el jugador reconoce el auto»). Ahora repite la descripción de la primera visita y agrega un dato físico. El jugador saca la conclusión. |
| `tareas.espejo.empanado` | Alguien se había mirado antes que yo. La pasada de la mano seguía ahí, a la altura de una cara. | En el vapor había una pasada de mano, a la altura de una cara. | «Alguien se había mirado antes que yo» era la conclusión. Queda solo la marca en el vapor. |
| `afueras.colillas` | Abajo de la chapa el pasto estaba aplastado en redondo. Colillas de Derbi, secas, una al lado de la otra. Alguien había estado parado acá mucho rato. Desde acá se veía el mostrador entero. | Abajo de la chapa, el pasto aplastado en redondo. Colillas de Derbi, secas, una al lado de la otra. Desde ahí se veía el mostrador entero. | Se cortó «Alguien había estado parado acá mucho rato», que era la conclusión. Quedan el pasto aplastado, las colillas secas y la línea de visión. |
| `inquietud.f100_vuelta` | La misma camioneta gris. Ahora para el otro lado, igual de despacio. | Una camioneta gris, para el otro lado. Igual de despacio. | «La misma camioneta gris» hacía la conexión por el jugador. Ahora describe lo que se ve, y la repetición la nota quien la vio antes. |
| `inquietud.motor_ida` | Un motor regulando despacito, como si buscara la entrada. | Un motor regulando despacito, sobre la ruta. | «Como si buscara la entrada» atribuía una intención. Queda el sonido y su dirección. |
| `inquietud.motor_vuelta` | Otra vez ese motor. Esta vez venía del otro lado. | Ese motor otra vez. Del otro lado. | Más corta. Reconoce el motor sin interpretarlo. |
| `inquietud.motor_solo` | El motor bajó de vueltas justo al pasar por el frente. | Un motor bajó de vueltas frente a la estación. | En esta variante Nico no vio la ida. Ahora describe el sonido, no la conducta. |
| `inquietud.eco.libro` | Una F-100 gris. La que pasó dos veces por la ruta. | Una F-100 gris. Me quedé mirando el renglón. | «La que pasó dos veces por la ruta» cerraba la pista. Ahora muestra la reacción de Nico y deja el vínculo al jugador, que vio las dos pasadas. |

### Subtítulo (explica de más)

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `inquietud.apaga` | [ Se cerró una puerta del lado de la banquina ] | [ Un portazo, del lado de la ruta ] | «Una puerta del lado de la banquina» le decía al jugador dónde había un vehículo estacionado. El subtítulo conserva el sonido y la dirección, que es la función de accesibilidad. |

### Aviso

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `mundo.puerta.paso_atras` | Dá un paso atrás para cerrar. | Da un paso atrás para cerrar. | Ortografía: «da» va sin tilde, también en el voseo imperativo. |
| `objetivo.turno` | Sergio quería la basura y el piso hechos antes de que caiga alguien. La lista está al lado de la caja. | Sergio quería la basura y el piso hechos antes de que cayera alguien. La lista estaba al lado de la caja. | Concordancia de tiempos en el relato («quería… antes de que cayera»; «estaba»). |
| `objetivo.turno.basura` | Faltaba sacar la basura. Sergio la quería hecha antes de que caiga alguien. | Faltaba sacar la basura. Sergio la quería hecha antes de que cayera alguien. | Concordancia («cayera»). |
| `objetivo.turno.trapear` | Faltaba trapear. Sergio quería el piso limpio antes de que caiga alguien. | Faltaba trapear. Sergio quería el piso limpio antes de que cayera alguien. | Concordancia («cayera»). |

### Papel

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `afueras.diario` | … el servicio prevé 34 grados. … | … el Servicio Meteorológico prevé 34 grados. … | «El servicio prevé» quedaba trunco. En 2006 el diario diría «el Servicio Meteorológico». |

### SMS de Diego

| Clave | Antes | Después | Por qué |
|---|---|---|---|
| `mate.sms_diego` | SMS  Diego:  ¿estás tomando mate solo a las 3 de la mañana? jaja | SMS  Diego:  q onda la primer noche solo? no te duermas jaja | El mensaje podía llegar a cualquier hora y decía «a las 3». Además Diego sabía que Nico tomaba mate, lo que daba a entender que alguien lo vigilaba. Ahora es un SMS de 2006 (sin signo de apertura, «q», «d») que vale para toda la noche. |

### Nota: la mentira del duplicado

`madrugada.duplicado_relevo` dice «en la copia de ella no se lee la hora». Mariana se quedó con la copia, porque saca el teléfono del ticket (`madrugada.pasos`) y salió del auto con la billetera (PLAN, «El auto»). Por eso el hombre no puede tenerla. Es una mentira que el jugador atento puede detectar. Se dejó a propósito, como pista que se puede perder. Si el director prefiere evitar la ambigüedad, puede cambiar el final por «…, que la hora no me la acuerdo».

### Cómo se lee cada respuesta del clímax (textos nuevos de la WIP)

Los recorridos se verificaron contra `episodio.gd` (pasos `duda` → `f100` → `duplicado` → `insiste` → `soltar_vale`). Las nueve líneas se capturaron con ventana a 1152×648, todas en uno o dos renglones y sin desbordes. Las capturas son temporales.

| Respuesta previa de Nico | Línea del hombre | Cómo queda |
|---|---|---|
| `duda.r1` «Mi vieja. Siempre llama a esta hora.» | `duplicado` | Cambia de tema con «Bueno, maestro. Antes de que me olvide…». Se lee bien. |
| `duda.r2` «El encargado. Está por llegar.» | `duplicado_relevo` | Reescrita (ver la tabla). |
| `duda.r3` → `f100` → «Nadie. Pregunto.» | `duplicado_f100` | Reescrita: «Preguntás mucho vos.» |
| `duplicado.r1` «Lo guardé con los del taller…» | `insiste_carpeta` | Conoce la carpeta azul y el lugar («yo cargaba acá»). Se lee bien. |
| `duplicado.r2` «Los duplicados los da el encargado.» | `insiste_encargado` | «Sergio me dijo que te lo pidiera a vos» funciona también después de `duplicado_relevo`. Ahora `mariana.ser_viaje` lo respalda. |
| `insiste.r1` «Primero necesito la firma de ella. ¿La llamás?» | `firma` | «Te dije que está durmiendo» se sostiene en las tres ramas, porque `buscar`, `buscar.conto` o `termo.callado` ya lo dijeron. |
| `insiste.r2` «Esperá ahí. Ahora te averiguo.» | `espera_afuera` | «Acá te espero… desde acá veo las dos puertas.» Se lee bien. La respuesta de Nico se corrigió. |
| `firma` o `espera_afuera` | `soltar_vale.r1` «Dame un minuto, entonces.» | Cierra bien las dos ramas. |

La ruta principal recorre `duplicado` → `insiste_carpeta` → `firma`. `--alternativa` recorre `f100` → `duplicado_f100` → `insiste_carpeta` → `espera_afuera`. `--intermedia` recorre `duplicado` → `insiste_encargado` → `firma`. Ninguna ruta automática pasa por `duplicado_relevo` (`duda.r2`). Esa línea se revisó solo en captura.

## Nico explica de más

Criterio: Nico informa lo que ve, oye o hace y no dice qué significa. Recortes aplicados: `afueras.colillas`, `inquietud.motor_ida`, `inquietud.motor_vuelta`, `inquietud.motor_solo`, `inquietud.apaga`, `inquietud.f100_vuelta`, `inquietud.eco.libro`, `tareas.espejo.empanado`, `mundo.auto.bxr_406_era` y `ruben.ruben_fue_sergio`.

Quedaron como estaban, con su razón:

- `inquietud.reflejo` («Tenía que ser mi reflejo»): no explica. Es negación y miedo.
- `inquietud.eco.manos` («Ahí era donde vi mi reflejo»): señala el lugar. La conclusión, que no era un reflejo, queda para el jugador.
- `inquietud.ripio` («Chiquito no ladró»): es un dato observable.
- `madrugada.renault_no_estaba` («Capaz que había decidido seguir viaje»): es autoengaño de Nico, no una explicación.
- `madrugada.monitor_caja_imagen` («Algo había cruzado»): describe lo que muestra el monitor.
- `afueras.huellas` («como un parche»): es la descripción de la marca. Unirla con el libro de Tito queda a cargo del jugador.
- `gomeria.sabado_11_mendez`: es un papel escrito por Tito, que anota lo que vio. Un papel dentro del mundo puede ser explícito.

## Lista de control de anacronismos (14/11/2006)

| Elemento | Dónde | Veredicto |
|---|---|---|
| Celular TELSUR de teclas, alarma, SMS y operadora «SUR» | `celular.*`, `pantallas.gd` | Bien. Marca ficticia con forma de Nokia 1100, común en 2006. Sin cámara ni internet. |
| SMS de Diego | `mate.sms_diego` | Reescrito con la escritura de SMS de la época. |
| «2007: ¡RAMÍREZ VUELVE! · Lista 503» | `afueras.cartel.afiche*`, `afueras.afiche` | Bien. Las elecciones generales fueron en octubre de 2007, a once meses de la noche del juego, y las listas vecinales con números de tres cifras son habituales. El afiche pintado a destiempo es parte del chiste. |
| Walkman con casete de cuarteto | `afueras.walkman` | Bien. En 2006 ya era un objeto viejo, verosímil en una garita rural. |
| Fixture «ALEMANIA 2006» | `cartel.alemania_2006` | Bien. El Mundial fue en junio y julio de 2006, y en noviembre sigue pegado en la gomería. |
| Calendario NOVIEMBRE 2006 (el 1 cae miércoles) | `afiches.py` | Correcto. |
| Matafuego cargado hasta 03/2007, aspirinas vencidas en 2004 y pintada «2004» | `utileria.*`, `afueras.cartel.vero_lucas` | Bien. |
| Monitor CRT y cámara de playón | `mundo.monitor.*` | Bien para una estación de ruta de 2006. |
| Teléfonos 42-1148 y 42-0570 (locales de 6 cifras), 15-412-0631 y 02983-15-… | varios | Bien. Es el formato de antes de 2008 en el interior bonaerense: celular con 15 y característica 02983. |
| «Handy» de Sergio, «móvil» policial, remís | `final.amanecer.0341_sergio` y otros | Bien. |
| Afiche de Callejeritos con entrada a $ 8 | `afiches.py` | Es una parodia. Después de Cromañón (diciembre de 2004) tiene una carga fuerte. Se deja, porque el cartel SUSPENDIDO del mismo set lo vuelve verosímil. Hay que revisarlo antes de una publicación comercial. |
| Marcas parodiadas (Cola-Coca, Derbi, Kilmes, Marlbro…) | `marcas.gd`, `etiquetas.py` | Todas existían en 2006 con su nombre real. Sin anacronismos. |
| Precios del shop, la gomería y los afiches | ver `docs/diseno/PRECIOS-2006.md` | Todos dentro del rango de 2006. No se corrigió ningún monto. |
| Montos en miles | `copy.py` y `prueba_copy` | Blindado. El único permitido es el Falcon 81 a $ 4.500. |

## Literales sueltos

`python3 herramientas/copy.py --sueltos` devuelve 227 sospechosos. Ninguno es texto visible fuera del guion:

- Señales internas del celular: `"Volver"`, `"Aceptar"`, `"OK"` y `"Borrar"` en `episodio.gd` y `pantallas.gd`. Los botones visibles ya usan `Copy.t("celular.*")`. `"Volver"` y `"Aceptar"` no figuran en la lista blanca de CLAUDE.md. **Sugerencia** para quien edite CLAUDE.md: agregar «`Volver` y `Aceptar` del celular como señal» junto a `OK` y `Borrar`.
- Nombres de buses de audio y valores guardados («Master», «Ambiente», «Alta», «Chico»…), nombres de nodo, `push_warning` y anotaciones del panel F1 (`j.dev.anotar`). No los ve el jugador.
- Productos de `marcas.gd` y esquemas de teclas (`WASD + IJKL`). Están en la lista blanca.
- `episodio.gd:759/761` (`Sí`/`No` de `gesto_de`) pertenece al paquete cctv y no se tocó.

No hizo falta pasar ningún literal a `textos.md`.

## Pendientes de decisión del usuario

- **Créditos.** `portada.autor` («matiasvaldez1») y `portada.desarrollo` («Desarrollo asistido por Claude y Codex») quedan como están. Falta decidir el nombre que se muestra (usuario o nombre real) y si la línea de desarrollo se mantiene, se reformula o se quita.

## Sugerencias para claves reservadas (las aplica el director al integrar)

- `final.amanecer.0430_revelo` («Nadie le había hablado de ninguna señora esa noche. La nombró él solo, del otro lado del vidrio.»): explica la pista. Propuesta: «Nadie le había hablado de ninguna señora esa noche.»
- `final.amanecer.0341_mariana` («Llamó ella. Yo no me había movido de al lado de la caja. …»): «de al lado de» suena forzado. Propuesta: «Llamó ella. Yo no me había movido de la caja. El Renault se fue antes de que llegara el móvil.»
- `final.seguir.0540` («Cerraba justo, al centavo»): bien. `final.seguir.frase`: muy buena, dejarla.
- `final.diario.cuerpo`: correcto para 2006, con «averiguación de paradero» y «expareja». Se puede agregar «, oriunda de Tres Arroyos» si el paquete climax lo confirma.
- `mariana.desvio` (climax): «Mañana a primera hora ya se iba a enterar…» no deja claro quién se enteraría. Si la intención es el hombre, propuesta: «De día me conocen todos los del taller. A primera hora él ya se iba a enterar… Bueno. Mejor así.»
- `pausa.controles` y `ayuda.*` (interfaz): «Clic der.» y «Mantené el clic» se usan con criterios mezclados. Conviene unificar en «Clic derecho» si entra en el renglón.
- `portada.calibrar`, `portada.flechas` y `portada.auriculares`: sin observaciones.

## Claves que podrían desaparecer

No se borró ninguna. `perro.acariciar_chiquito` y `perro.acariciar_perro` repiten el texto de `perro.prompt.acariciar_*`, pero las dos se usan en el código. Se pueden unificar más adelante, en un cambio de código que no le corresponde a este paquete.
