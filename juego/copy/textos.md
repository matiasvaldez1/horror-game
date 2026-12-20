# MADRUGADA · Guion de «Ahora no»

Cinco días en la estación, del martes 14 al sábado 18 de noviembre de 2006. Buscá el día, el nombre del personaje o una frase. Las elecciones y sus variantes están junto a la escena donde aparecen.

Editá las líneas debajo de cada clave. Conservá la clave, los saltos de párrafo y las variables entre llaves. Las líneas con > son notas internas. El índice se regenera con `python3 herramientas/copy.py`.

Los textos del guion (docs/diseno/CINCO-DIAS.md) no se vuelcan de una vez: cada paquete agrega la clave en su sección junto con el código que la usa. Las claves van literales, `Copy.t("sms.mama_jueves")`, o enteras entre comillas en un archivo `*_datos.gd`. Nunca armadas por concatenación.

> GUÍA DE ESTILO · leela antes de escribir una línea nueva. Quién es quién: docs/diseno/NICO.md. El guion: docs/diseno/CINCO-DIAS.md.
>
> DÓNDE Y CUÁNDO. El Tala, pueblo chico del sur de Córdoba, Ruta Nacional 8, km 662, entre Sampacho (comisaría, banco) y Achiras; Río Cuarto es la ciudad (hospital, terminal, diario, fiscalía). Del martes 14 al sábado 18 de noviembre de 2006. Ningún día cruza la medianoche. En el pueblo hay destacamento, no comisaría; la urgencia policial es el 101. Plata en pesos de 2006 y nunca en miles (docs/diseno/PRECIOS-2006.md). Marcas de mentira: Nokio, Kilmes, Cola-Coca, Derbi.
> Nada que no existiera: ni WhatsApp, ni mail en el celular, ni wifi, ni Policía Caminera, ni «911» en el pueblo. El celular manda SMS, hace perdidas y se queda sin crédito.
>
> NICO. Treinta años, porteño de Sarandí, mecánico de motos. Seco, humor de costado, frases cortas. No dice «tengo miedo»: dice qué hacen sus manos. No explica lo que el jugador ya ve ni repite el objetivo con otras palabras. El apellido no se escribe nunca.
> NICO NO LE MIENTE AL JUGADOR. En pensamientos, libreta y cierres de día omite, corta o tacha, pero no afirma nada falso sobre Camila. No dice «no sé dónde está», no dice «ojalá aparezca», no dice «yo no hice nada». Dice «Ahora no». Las mentiras a otros personajes existen, pero son opciones que elige quien juega, nunca texto automático. La evasión se ve: la opción que Nico no puede decir aparece tachada.
> De ahí salen tres reglas, que se revisan clave por clave:
> 1. No finge ignorancia. Desde el miércoles a las 18:12 sabe quién lo busca: de ahí en más no escribe «un tipo» ni «alguien»; omite el sujeto («Preguntaron…», «La llave estaba baja»).
> 2. No niega lo que el jugador vio. Si la foto estuvo en pantalla, no dice «no la miré»: dice qué hizo él («Cambié de canal»).
> 3. Lo que ve de Camila lo cuenta con verbos de percepción y sin un sustantivo que la vuelva una desconocida: no «una mujer pidió el baño» sino «Pidió el baño». No afirma sonidos ni presencias que no existieron.
>
> LAS DOS CAPAS. Nada sobrenatural, y nunca las dos en el mismo minuto. Todos los sustos son de guion: los dispara el día en su paso.
> La capa real es Julián: deja rastro que otro puede confirmar (huellas, una colilla, un vecino que lo vio, algo que queda), las cámaras lo registran, se acerca un escalón por día y no le habla a Nico hasta el sábado. Todo lo que hace tiene un motivo que él mismo dice.
> La capa de culpa es lo que Nico no puede dejar de ver de Camila. No es ella y no es un fantasma: no deja rastro que dure, ninguna cámara la registra, nadie más la ve, no toca, no corre, no grita y no dice nada nuevo (sólo «Es un minuto.» y «Dejá la puerta abierta.»). Si algo del mundo cambia cerca, tiene dueño mundano. Sin golpe de música: silencio.
>
> LA GENTE. Julián y Camila son porteños, de Wilde: sin tonada. La madre no tiene tonada; para el jugador es «Mamá» y su nombre sólo lo dicen los vecinos. La gente del pueblo, tonada cordobesa sutil: una o dos marcas por charla («¿vistes?», «de una», «al pedo», «qué hacé'»), nunca la línea entera escrita fonética. La tienen Sergio, Elvira, Tito, Cacho, doña Irma y los vecinos.
> No existen más y no se nombran: la ex anterior de Nico, la hermana, los prestamistas y sus deudas, el hombre de la camioneta y la clienta del auto blanco de la campaña anterior (la lista, en docs/diseno/NICO.md).
>
> TRATAMIENTOS. Nico tutea a Sergio, a los de su edad y a la madre. Trata de usted a Elvira («doña»), a doña Irma, a los viajeros grandes y al destacamento. Los del pueblo lo tutean y le dicen Nico (los grandes, a veces Nicolás); a sus espaldas, «el porteño» o «el chico nuevo». El destacamento y los desconocidos lo tratan de usted.
>
> SMS. Los de la madre y los de Nico van sin tildes ni signos de apertura a propósito: no corregirlos. Los de Camila llevan todo. La madre firma «Mamá» cuando el mensaje es grave. Un SMS no pasa de 160 caracteres.
>
> PAUSAS. La caja de diálogo escribe letra por letra y frena en los signos: la coma poco, el punto más, los puntos suspensivos y la raya más todavía, y el salto de línea es la pausa más larga. Una línea de diálogo no lleva más de dos o tres oraciones de corrido: cuando cambia el tema o el tono, salto de línea simple. Nada de bloques. Los puntos suspensivos se escriben «…» (un solo carácter), pegados a la palabra. La raya de diálogo va pegada a la frase (—Nico.). La línea en blanco separa párrafos sólo en papeles, relatos y la libreta.
>
> SIGNOS. Preguntas y exclamaciones con apertura (¿ ¡), salvo en los SMS. Comillas latinas para lo leído o citado («Seguí derecho»). Horas 17:15 en papeles y pantallas; dichas en voz alta, en palabras («a las cinco y cuarto»). Patentes ABC 123.
>
> LIBRETA. Nico anota lo importante en una o dos líneas, en su voz, no transcribe charlas. Un dato concreto. Lo que no puede escribir, lo tacha. Sin lamentos.
>
> TECLAS Y PLATA. Ningún texto nombra una tecla (van las variables `{tecla_usar}` y compañía) ni un monto en miles.

[Martes](#martes) · [Miércoles](#miércoles) · [Jueves](#jueves) · [Viernes](#viernes) · [Sábado](#sábado) · [La persecución](#la-persecución) · [Finales](#finales) · [Cierres de día](#cierres-de-día) · [El celular de Nico](#el-celular-de-nico) · [Corriente y generador](#corriente-y-generador) · [Linterna](#linterna) · [Tele](#tele) · [El fondo y el tajamar](#el-fondo-y-el-tajamar) · [Pueblo](#pueblo) · [Estación](#estación) · [Entorno](#entorno) · [Interfaz](#interfaz) · [Días](#días)

## Martes

> Sección del paquete «martes». Prefijos: `prologo.*` (el relato de apertura), `martes.*`. Cada clave entra junto con su uso en el código.
> Lo que tiene que quedar: la estación es un buen lugar, Sergio es un buen tipo, el trabajo se entiende, la madre lo quiere y él la esquiva. Lo único raro es chico: un perro que no se le despega de la mochila y un teléfono que corta. Nada del martes apunta a lo que trajo: ni el auto por atrás, ni herramientas, ni preguntas.
> Los objetivos (`martes.obj.*`) son indicaciones, no la voz de Nico: van en imperativo y nombran el lugar. Los empujones (`martes.empuja.*`) los dice alguien del mundo cuando el paso se demora; lo que se resuelve solo (`martes.resuelve.*`) cuesta una línea.

### Lo que Nico contesta cuando no hay nada que decir

`martes.nico_dale`
> La respuesta de Nico a una explicación de Sergio o de un cliente.
Dale.

`martes.nico_calla`
> Nico no contesta: la línea sigue.
…

### Prólogo

`prologo.titulo`
> La fecha de la placa de apertura, antes del relato.
Martes 14 de noviembre de 2006

`prologo.relato_nico`
> Texto a máquina antes del martes. Nico habla desde después, y no miente.
Llegué a El Tala un viernes, cuando amanecía. Había manejado toda la noche.

De chico venía los veranos. Mis abuelos tenían la casa frente a la plaza. Atrás de la estación había un monte y, pasando el monte, el tajamar.

El martes empecé a trabajar. Tenía treinta años.

Tenía el celular apagado desde el jueves.

De lo otro, ahora no.

### 17:50 · La casa de los abuelos

> Plano fijo, no jugable, después del prólogo. Dos textos sobre el plano.

`martes.casa_cama`
No desarmé el bolso. Tampoco armé la cama.

`martes.casa_mochila`
> No dice de quién es. Vuelve a decirlo a la noche, si quiere subir al auto sin ella.
Acá no la dejo.

### 18:00 · Llegada

`martes.obj.llegada`
Entrá al shop. Sergio te espera.

`martes.obj.llegada_detalle`
La puerta del shop es la de vidrio, del lado de la ruta. Sergio está en la caja.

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
> Sergio, desde la caja, mirando al perro que quedó del otro lado del vidrio, pegado a la mochila.
Mirá vos. Le gustó la mochila.
Vení, que te muestro.

### 18:10 · El armario

`martes.obj.armario`
Dejá la mochila en tu armario, en el depósito.

`martes.obj.armario_detalle`
El depósito está pasando la caja, por la puerta de madera. Tu armario es el tercero, el de la cinta.

`martes.accion.mochila_guardar`
Guardar la mochila

`martes.sergio_armario`
> Le da la chomba y señala el depósito.
Este es tuyo. Era del Rubén, que se fue a Río Cuarto.
La llave del depósito, en el gancho de atrás de la caja. Siempre en el gancho. Si no está en el gancho, la perdimos.

`martes.sergio_mochila`
> Nico mete la mochila en el armario. Sergio, desde la puerta del depósito.
¿Eso es todo lo que trajiste?

`martes.nico_mochila`
Es… sí. Eso.

`martes.empuja.armario`
> Sergio, si Nico no va.
El armario, Nico. El de la cinta, en el depósito.

`martes.resuelve.armario`
> Sergio, si Nico no la guardó. La mochila sigue al hombro todo el turno, y el perro con ella.
Dejala para después. Vení, que hay gente.

### 18:20 · El surtidor

`martes.obj.cargar`
Atendé a Aníbal en el surtidor 2.

`martes.obj.cargar_detalle`
En el surtidor 2: descolgá el pico, cargá veinte pesos de gasoil y colgalo.

`martes.obj.gatillo`
Cargá veinte pesos de gasoil y soltá el gatillo.

`martes.obj.colgar`
Colgá el pico.

`martes.nombre.anibal`
Aníbal

`martes.sergio_surtidor`
Pico, gatillo, mirás los números y no el pico. Cuando llega a veinte soltás.
Si te pasás, la diferencia la ponés vos. Así se aprende, ¿vistes?

`martes.anibal_saluda`
> Aníbal, el verdulero. No sabe nada.
¿Vos sos el nuevo? Poneme veinte de gasoil, que con esto llego a Sampacho y vuelvo.

`martes.accion.descolgar`
Descolgar el pico

`martes.accion.gatillo`
Apretar el gatillo

`martes.accion.soltar`
Soltar el gatillo

`martes.accion.colgar`
Colgar el pico

`martes.nico_pasado`
> Nico, si soltó tarde.
Me pasé. La diferencia la ponía yo.

`martes.empuja.cargar`
> Aníbal descuelga el pico él.
Dejá, pibe, el pico lo descuelgo yo. Vos apretá.

`martes.resuelve.cargar`
> Aníbal, si Nico no cargó.
Dejá, cargo yo. Cobrame veinte.

### 18:40 · La caja

`martes.obj.cobrar`
Cobrale a Aníbal: marcá veinte en la caja.

`martes.obj.cobrar_detalle`
Llevá el billete de Aníbal a la caja, marcá los veinte y guardalo en el cajón.

`martes.obj.vuelto`
Sacá el vuelto del cajón y llevaselo a Aníbal.

`martes.obj.vuelto_detalle`
Son treinta de vuelto: sacalos del cajón de la caja y llevaselos a Aníbal, que espera en el surtidor.

`martes.anibal_paga`
> Le da un billete de cincuenta.
Cobrate de acá. No tengo más chico.

`martes.sergio_caja`
Marcás, cobrás, cerrás el cajón. Nunca dejés el cajón abierto con gente adentro.
Y anotá todo. Aunque no carguen.

`martes.sergio_padre`
> Mientras Nico cuenta el vuelto. La única vez que Sergio habla del padre hasta el viernes.
Tu viejo me fió tres meses de gasoil en el ochenta y nueve. Sin firmar nada.
Por eso estás acá. Para que sepas.

`martes.accion.dar_vuelto`
Darle el vuelto

`martes.anibal_chau`
Gracias, pibe. Aguantalo al Sergio.

`martes.empuja.cobrar`
> Sergio.
Marcá veinte y guardá el de cincuenta en el cajón.

`martes.empuja.vuelto`
> Sergio dicta el vuelto.
Veinte de cincuenta, treinta. Tres de diez, del cajón.

`martes.resuelve.cobrar`
> Sergio cobra él.
Correte. Mirá cómo se hace.

`martes.resuelve.vuelto`
> Sergio.
El vuelto se lo alcanzo yo.

### 18:55 · El parabrisas (si quiere)

`martes.obj.parabrisas`
Don Oscar pide el parabrisas. Si querés.

`martes.obj.parabrisas_detalle`
El balde con el secador está al lado del surtidor 2. El vidrio es opcional.

`martes.nombre.oscar`
Don Oscar

`martes.oscar_vidrio`
> Don Oscar, súper. Ya cargó.
Buenas. ¿Me le pasás el secador al vidrio? Vengo comiendo bichos desde Achiras.

`martes.oscar_gracias`
Así da gusto. Gracias, pibe.

`martes.sergio_vidrio`
> Si no lo hace.
El vidrio otro día.

### 19:10 · El número

`martes.obj.numero`
Hablá con Sergio en la caja.

`martes.obj.numero_detalle`
Sergio te llama desde la caja.

`martes.obj.prender`
Prendé el celular: [{tecla_celular}].

`martes.sergio_celular`
> 19:10. Si el Nokio sigue apagado.
Dame tu número, por si tengo que avisarte algo.
…¿Apagado? Prendelo, haceme el favor. Acá el teléfono se atiende.

`martes.sergio_numero`
> 19:10. Si Nico ya lo había prendido.
Dame tu número, por si tengo que avisarte algo.

`martes.nico_numero`
Anotá.

`martes.sergio_celular_suena`
> Después de los timbres.
Epa. Te extrañan.

`martes.empuja.numero`
> Sergio insiste.
Dale, Nico. Prendelo.

`martes.resuelve.numero`
> Nico, cuando ya no le queda otra.
Lo prendí.

### 19:45 · La tormenta

`martes.obj.lista`
Se viene el agua. Leé la lista de Sergio, junto a la caja.

`martes.obj.lista_detalle`
Entrá el cartel de la vereda, poné el balde bajo la gotera del baño y atá la lona de la leña, atrás del depósito.

`martes.tele_pronostico`
> La tele del shop (14 pulgadas, sobre las heladeras). Placa del canal de Río Cuarto.
ALERTA POR TORMENTAS FUERTES PARA EL SUR DE CÓRDOBA

`martes.empuja.lista`
> Sergio hace un renglón él, rezongando.
Dejá, dejá. Eso lo hago yo, que se larga.

`martes.obj.parpadeo`
Volvé al shop.

`martes.obj.parpadeo_detalle`
Volvé al shop. Sergio está en la caja.

`martes.sergio_luz`
Tranquilo, vuelve sola. Cuando no vuelve, hay un generador en la casilla de atrás.
La linterna grande está en el cajón de abajo de la caja. Las pilas, a veces.

`martes.sergio_se_queda`
Con esta agua no cruzo ni en pedo. Y vos tampoco te vas a ir.
Poné la pava.

`martes.obj.mate`
Poné la pava en el anafe, atrás del mostrador.

`martes.obj.mate_detalle`
El anafe está atrás del mostrador. Poné la pava y cebá un mate. A Sergio se le puede dar charla.

`martes.mate_sergio`
> Charla opcional mientras llueve. Ninguna pregunta personal: eso es mañana.
Qué manera de llover. Hasta que pare no hay nada que hacer.

`martes.mate_op_tajamar`
¿El tajamar sigue estando?

`martes.mate_op_monte`
¿Y el monte de atrás?

`martes.mate_op_nada`
Nada. Está bien así.

`martes.mate_resp_tajamar`
Sigue. En el verano se llena de gurises. Ahora está bajo, se ve el barro.

`martes.mate_resp_monte`
Igual que siempre. De ahí sacábamos leña con tu abuelo.

`martes.empuja.mate`
> Sergio.
Traé, que cebo yo.

### 21:15 · Ventanilla nocturna

`martes.obj.bandeja`
Atendé al camionero por la ventanilla.

`martes.obj.bandeja_detalle`
Lo que pide va en la bandeja de la ventanilla: los Derbi están en la cigarrera y la Cola-Coca, en la heladera. La plata se marca en la caja y va al cajón.

`martes.sergio_ventanilla`
Desde las diez, puerta cerrada y todo por acá. Bandeja para afuera, plata para adentro, bandeja para afuera.
No le abrás a nadie. Al que conozcas tampoco.

`martes.camionero_pide`
> El camionero, por la ventanilla. Paga con cambio.
Dos atados de Derbi y una Cola-Coca. ¿Fría tenés?

`martes.accion.pedido`
Preguntar qué lleva

`martes.camionero_no`
> Le pusieron otra cosa en la bandeja.
Eso no. Dos Derbi y una Cola-Coca.

`martes.camionero_paga`
> Deja la plata justa en la bandeja.
Nueve con sesenta. Está justo.

`martes.camionero_chau`
Buenas noches, pibe.

`martes.empuja.bandeja`
> Sergio.
Dos Derbi de la cigarrera y la Cola-Coca de la heladera. A la bandeja.

`martes.resuelve.bandeja`
> Sergio lo atiende él.
Yo lo atiendo. Mirá.

`martes.obj.sergio_se_va`
Sergio se va.

`martes.obj.sergio_se_va_detalle`
Sergio se va. Escuchá lo que te deja dicho.

`martes.sergio_fijo`
Si suena el fijo, atendés: «YPN, buenas noches». Son proveedores o es la Marta.
Me voy, que me mata. Mañana a las seis.

### 22:00 · Llama la madre

> Decisión 1 (`madre`): `medias` (enfrenta), `mentira` o `ignoro` (evaden). Suena veinte segundos. La pregunta de ella nace de un llamado de anoche, que no nombra. Si no atiende, a las 22:04 entra `sms.mama_martes` con las mismas dos respuestas; si al cierre no contestó, vale ignorar.

`martes.obj.madre`
Quedaste solo. La ventanilla es tuya.

`martes.obj.madre_suena`
Suena tu celular: [{tecla_celular}].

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

### 22:50 · El fijo

> Susto real. Sin opciones: Nico dice dos frases y cortan. Si no atiende, suena ocho veces y para; a los noventa segundos vuelve a sonar. Si tampoco atiende, queda para el miércoles. Susto de culpa: ninguno. Es martes.

`martes.obj.suena`
Quedaste solo en el shop.

`martes.obj.suena_fijo`
Suena el fijo, al lado de la caja.

`martes.accion.atender_fijo`
Atender

`martes.fijo_atiende`
YPN, buenas noches.

`martes.fijo_silencio`
> Rótulo de sonido. Se oye un lugar cerrado, un televisor lejos y una respiración por la nariz. El ambiente baja.
(una respiración)

`martes.fijo_hola`
¿Hola?

`martes.fijo_corta`
> Rótulo de sonido.
(cortaron)

`martes.fijo_paro`
> Nico, si lo dejó sonar.
Dejó de sonar.

### 23:30 · Cierre

`martes.obj.cerrar`
Cerrá. La lista está pegada junto a la caja.

`martes.obj.cerrar_detalle`
Contá la caja, apagá los tubos, cerrá el baño con llave, poné el candado de servicio y colgá la llave en el gancho.

`martes.obj.irse`
Sacá la mochila del armario y subí al auto.

`martes.obj.irse_detalle`
La mochila está en tu armario, en el depósito. El auto, al costado, saliendo por el frente.

`martes.obj.auto`
Subí al auto.

`martes.accion.mochila_llevar`
Colgarse la mochila

`martes.resuelve.cerrar`
> Nico, si se fue sin terminar la lista.
Cerré apurado. Mañana lo hago bien.

## Miércoles

> Sección del paquete «miercoles». Prefijos: `miercoles.*`. Cada clave entra junto con su uso en el código.
> Lo que tiene que quedar: lo busca Julián y la madre cree que es un amigo; el monte tiene un lugar al que el perro va y Nico no quiere ir; esa noche pasa algo que nadie más vio. Desde las 18:12 Nico sabe quién lo busca: ninguna nota suya dice «alguien» ni «un tipo». Lo de Camila, con verbos de percepción y sin sustantivo.

### 18:00 · Llegada y el mensaje

`miercoles.pista.mochila`
> Lo hace todos los días: no la deja en la casa.
Guardar la mochila en el armario.

`miercoles.nico_julian`
> Pensamiento al cerrar el teléfono. Es verdad. Desde acá Nico sabe quién lo busca.
Julián no es amigo mío.

`miercoles.pista.tareas`
Trapear el barro del salón y reponer la heladera.

`miercoles.sergio_llamaron`
> Sergio. Sólo si el martes no atendió el fijo.
Che, a la mañana llamó uno preguntando si acá trabajaba un Nicolás. Le dije que sí, que entrabas a las seis.
…¿Hice mal?

`miercoles.op_seguir`
> Nico no contesta: sigue. La respuesta única de una línea que no pregunta nada.
…

### 18:45 · El mate y la pregunta

`miercoles.pista.mate`
Sergio ceba mate en el mostrador.

`miercoles.sergio_pregunta`
> Sergio. Chiste de mostrador, no sentencia. Un solo «pibe».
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

### 19:40 · El perro

`miercoles.pista.irma`
Doña Irma está en el salón.

`miercoles.irma_pide`
> Doña Irma, agitada. Sergio está en la caja.
Nico. El Chiquito se me fue para el monte, por atrás de ustedes.
Lo llamo y no viene. Y yo con esta rodilla ahí no entro.

`miercoles.irma_op_solo`
Ya va a volver solo, doña.

`miercoles.irma_op_caja`
Estoy con la caja.

`miercoles.irma_op_voy`
Voy.

`miercoles.sergio_cubre`
> Sergio, si eligió cualquiera de las dos primeras. Nico tarda en querer ir: tiene que notarse.
Andá, andá, que yo me quedo.
Llevate la linterna grande, que en un rato ahí adentro no se ve nada.

`miercoles.irma_monte`
Vos lo conocés, ¿no? Si te criaste ahí adentro.

`miercoles.nico_monte`
De chico.

`miercoles.pista.buscar`
> En la hoja de pendientes. En pantalla, de la misión sólo aparece «Volver a las luces.».
Buscar a Chiquito en el monte.

`miercoles.nico_tranquera`
> A los 100 s sin abrirla.
La tranquerita está atrás del depósito, al lado de la leña.

`miercoles.indicacion.huellas`
> Las patas sólo levantan con el haz encima.
Hay patas en el barro. Con la linterna se ven. Bajan por el sendero.

`miercoles.nico_derecho`
> Si quiere doblar por la huella vieja antes de llegar al agua. Es verdad: las patas pasan de largo.
Las patas siguen derecho.

`miercoles.nico_tajamar`
> En la orilla. Es verdad.
Tomó agua y se volvió.

`miercoles.nico_huella`
> En la bifurcación, a los 15 s parado.
Por la huella vieja. Por ahí sacábamos la leña.

`miercoles.nico_tala`
> Antes del tronco. Es verdad: sabe por dónde se pasa.
Por abajo del tala caído. Siempre se pasó por abajo.

`miercoles.ayuda_agacharse`
> A los 20 s frente al tronco. La tecla la pone el código.
[{agacharse}]  Agacharse (mantener)

`miercoles.nico_chiquito`
Chiquito. Vení.

`miercoles.nico_sali`
Salí de ahí.
Salí. ¡Salí!

`miercoles.prompt_collar`
Agarrarlo del collar

`miercoles.indicacion.claro`
Agarrar a Chiquito del collar.

`miercoles.nico_collar`
Dale. Dale, vamos.

`miercoles.pista.sacar`
Sacar a Chiquito del monte.

`miercoles.prompt_quien`
> Opcional, después de los pasos.
Preguntar quién anda

`miercoles.nico_quien`
¿Quién anda?

`miercoles.objetivo_luces`
> El único objetivo de la misión que aparece en pantalla.
Volver a las luces.

### 20:30 · La vuelta

`miercoles.pista.marquesina`
Doña Irma y Sergio esperan bajo la marquesina.

`miercoles.irma_vuelve`
¡Ahí está! Vení para acá, bandido. Mirá cómo estás, embarrado hasta el codo.

`miercoles.irma_nunca`
> La frase del dueño, sin contradecirse: nunca entra; desde hace una semana, llora en la puerta. No se pierde nunca.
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

`miercoles.sergio_se_va`
> 21:15.
Mañana a las seis. La linterna dejala en el cajón.

### 21:40 · El auto de enfrente

`miercoles.pista.ventanilla`
Atender la ventanilla.

`miercoles.nico_auto`
> Si lo mira más de 20 s.
Hace un rato que está ahí.

`miercoles.cacho_auto`
> Cacho, por la ventanilla, a los 180 s. Dice cosas ciertas que nadie le cree.
Che, porteño. Ahí enfrente hay uno durmiendo en el auto. Desde la tarde.
No es de acá. Yo los conozco a todos los que duermen en auto.

`miercoles.nico_colilla`
> Al mirar la banquina.
Una colilla. Todavía tibia.

### 22:40 · El baño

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
> Las dos opciones terminan igual. Con la primera, se queda con la llave en la mano; con la segunda, la llave sigue colgada.
Ni la llave esperó.

`miercoles.nico_minuto`
> A los 60 s. El empujón es de él.
Le di un minuto.

`miercoles.nico_no_entro`
> Frente a la puerta del baño, cerrada con llave.
No pudo entrar.

`miercoles.nico_nada_trapear`
> Si vuelve con el trapo.
No hay nada que trapear.

### 23:15 · Cierre y la pala

`miercoles.pista.cerrar`
Cerrar la estación. La lista está al lado de la caja.

`miercoles.pista.irse`
> Del baúl no dice nada: no hay objetivo que lo señale.
Irse a casa.

`miercoles.nico_escarbo`
> Al acercarse al auto.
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

`miercoles.nico_flash`
Eso fue un flash.

## Jueves

> Sección del paquete «jueves». Prefijos: `jueves.*`. Cada clave entra junto con su uso en el código.
> Lo que tiene que quedar: Camila tiene cara y está desaparecida, preguntaron por Nico en el pueblo y Nico tiene el teléfono de ella. Desde esta noche el jugador atento sabe.
> Lo que dicen el generador, el pilar y los prompts de la tele está en sus secciones («Corriente y generador», «Tele»). Los mensajes de la madre y el borrador, en «El celular de Nico».

### 18:00 · El turno, doña Irma y Sergio

`jueves.objetivo.sms`
> Objetivos del día: primero el breve; si el paso se demora, el detallado.
Empezar el turno.

`jueves.detalle.sms`
Sergio está en la caja. Se quiere ir antes de que baje la niebla.

`jueves.objetivo.irma`
Doña Irma viene para el shop.

`jueves.detalle.irma`
Doña Irma te espera en el salón, al lado de la caja.

`jueves.nico_calla`
> La única respuesta de las líneas que Nico escucha sin contestar: doña Irma, Sergio por teléfono, la tele.
…

`jueves.irma_pregunto`
> Doña Irma, que vino a comprar pan lactal. Sergio está en la caja y oye. Susto real: lo cuenta un tercero.
Nico. Hoy a la mañana anduvo un muchacho por lo de la Elvira, preguntando por el chico nuevo de la YPN.
Porteño, como vos. Educado. Que si hacía mucho que estabas.
Que si andabas solo o con una chica.

`jueves.irma_solo`
Yo le dije que solo. ¿Hice mal?

`jueves.sergio_quien`
> Sergio, desde la caja. No puntúa: queda en datos.jue_sergio y cambia una línea suya el viernes.
¿Quién te anda buscando, Nico?

`jueves.sergio_op_uno`
> Verdad que esquiva, en su voz. No le cuenta al jugador quién es.
Uno de Buenos Aires.

`jueves.sergio_op_ni_idea`
> Mentira.
Ni idea.

`jueves.sergio_resp_uno`
Ah.
…¿Y se viene de Buenos Aires a buscarte a vos? Hay que tener ganas.

`jueves.sergio_resp_ni_idea`
Mm. Si es por plata, acá no quiero quilombo. ¿Estamos?

`jueves.objetivo.sergio_se_va`
Seguir el turno con Sergio.

`jueves.detalle.sergio_se_va`
Sergio se va antes de que baje la niebla. Después quedás solo hasta el cierre.

`jueves.sergio_se_va`
> 20:40
Se viene la niebla. Me voy antes de que no se vea la ruta.
Cualquier cosa me llamás al celular, que el fijo de casa anda cuando quiere.

### 21:00 · El corte, el borrador y el generador

`jueves.objetivo.corte`
Solo en la estación hasta el cierre.

`jueves.detalle.corte`
Atendé la caja. El turno cierra a las 23:30.

`jueves.objetivo.borrador`
Se cortó la luz.

`jueves.detalle.borrador`
La linterna grande no prende. Queda la luz del Nokio.    [{tecla_celular}]  Sacar el Nokio

`jueves.nico_bolsillo`
> Al ver la pantalla: el aparato no está en el menú, está en Borradores. Es verdad y es lo que pasaba con esos teléfonos.
Se desbloqueó en el bolsillo.

`jueves.nico_borrador`
> Después de que el cursor escribió «Yo no quise» y lo borró. Es verdad, y es lo que impide que el giro sea trampa.
Eso lo escribí yo. No lo terminé.

`jueves.sergio_llama`
> Por el Nokio, a los veinte segundos del corte. Un patrón de veinte años mira primero lo obvio y lo descarta en voz alta.
¿Se cortó ahí? Desde acá se ve el cartel apagado, y en el pueblo hay luz.
Será el fusible de la línea: eso es de la cooperativa. Mañana los llamo.
Arrancá el generador, no me dejés las heladeras sin frío. Canilla, cebador y tirás. Dale.

`jueves.objetivo.pilas`
Cambiarle las pilas a la linterna.

`jueves.detalle.pilas`
Las pilas están en el mostrador, al lado de los encendedores. La linterna, donde la dejaste.

`jueves.nico_pilas`
> A los 100 s. El guion decía «la góndola del fondo»: el exhibidor quedó en el mostrador.
Pilas. En el mostrador, al lado de los encendedores.

`jueves.sergio_empuja_pilas`
> A los 240 s, Sergio vuelve a llamar al Nokio. Nunca por el fijo.
Pilas hay en el mostrador, al lado de los encendedores.

`jueves.objetivo.generador`
Arrancar el generador.

`jueves.detalle.casilla`
La casilla del generador está atrás del depósito, pasando la leña. Se sale por la puerta de servicio.

`jueves.nico_casilla`
La casilla del generador. Atrás, pasando la leña.

`jueves.sergio_empuja_casilla`
La casilla está pasando la leña.

`jueves.detalle.arrancar`
Abrir la nafta, sacar el cebador y tirar de la piola.

`jueves.sergio_empuja_arrancar`
Cebador afuera y tirá con ganas, no con miedo.

`jueves.nico_arranca_tarde`
> Sólo en el último recurso: un fundido corto y el motor ya anda.
Arrancó al sexto tirón.

### 21:50 · La noticia

`jueves.objetivo.tele`
Volver al salón.

`jueves.detalle.tele`
Volvió la luz. La tele del salón se prendió sola.

`jueves.tele_placa`
> La placa roja del canal de Río Cuarto, leída abajo. La foto es la clienta del baño y el paredón es el de ayer: nadie lo dice.
AVELLANEDA · BUSCAN A UNA JOVEN DE 24 AÑOS

`jueves.tele_de_lejos`
> El empujón: a los 240 s sin entrar al salón, el volumen bajo se oye desde el depósito y el playón.
…de veinticuatro años…

`jueves.tele_nombre`
> Quién habla, en la caja de diálogo, con el volumen alto.
Noticiero

`jueves.tele_nombre_madre`
> El zócalo de la nota.
Norma, madre de Camila

`jueves.tele_locutor`
> Sólo si subió el volumen. ENFRENTA. El noticiero no calla el dato central para cuidar el giro: lo dice sin acusar.
Camila Iriarte, de veinticuatro años, falta de su casa de Wilde desde el jueves de la semana pasada.
Salió a las siete y media de la tarde. Fue a buscar unas cosas que le habían quedado y no volvió.
Vestía campera de jean y llevaba una mochila bordó.

`jueves.tele_madre`
> Norma, en la puerta de su casa. Detrás de ella, en el pasillo, un portarretrato: dos hermanos, ella y un muchacho de campera azul. Julián no está en la nota: está en la foto.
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
> Si no tocó nada con la placa adelante. EVADE.
No subí el volumen.

`jueves.objetivo.turno`
Seguir el turno.

`jueves.detalle.turno`
Falta para el cierre. Atendé la caja.

### 22:50 · La mochila y el paredón

`jueves.objetivo.alarma`
Suena una alarma en el depósito.

`jueves.detalle.alarma`
Viene de tu armario, en el depósito.

`jueves.rotulo_alarma`
> Rótulo de sonido. Es un sonido del mundo, con posición: la alarma suena aunque el teléfono esté apagado.
(una alarma de celular, en el depósito)

`jueves.objetivo.mochila`
La alarma viene de la mochila.

`jueves.detalle.mochila`
Abrí la mochila. Suena adentro.

`jueves.celular_cami_mirar`
Un Nokio con tapa, rojo. Un colgante de mostacillas. Una calcomanía de una huella de perro.

`jueves.celular_cami_pantalla`
> La pantalla externa del teléfono, con la tapa cerrada. Sin tildes: es el aparato.
Alarma  22:50
El ultimo 17
¿Encender el telefono?

`jueves.prompt_agarrar`
Agarrarlo

`jueves.nico_apagado`
> Es verdad. Los jueves a las 22:50, para no perder el último colectivo a la salida del terciario.
Está apagado. La alarma suena igual. Los jueves salía tarde.

`jueves.nico_lleva`
> Con el teléfono en la mano. La intención es de él; lo que hace con él lo decide el jugador en el paredón.
Acá no puede quedar. Diez minutos.

`jueves.objetivo.paredon`
Bajar al tajamar.

`jueves.detalle.paredon`
Por la puerta de servicio, la tranquerita y el sendero. Derecho en la bifurcación, hasta el paredón.

`jueves.nico_pisadas`
> En el barro del sendero. No dice de quién son: no finge no saber. Rastro real.
Zapatillas. No son mías.

`jueves.nico_paredon`
> En el borde. Sólo si escuchó la noticia.
Acá se sentó.

`jueves.prompt_tirar`
> Los dos prompts del borde van juntos, sobre el agua del pie del paredón: este con la tecla de usar y el otro con la del celular.
Tirarlo

`jueves.prompt_guardar`
Guardármelo

`jueves.nico_tiro`
> EVADE. Queda al pie del paredón, en dos palmos de agua: el sábado está.
Hizo menos ruido del que pensaba.

`jueves.nico_guarda`
> ENFRENTA. Sólo si lo eligió: el que se da vuelta sin elegir también se lo guarda, y no dice nada.
No.

### 23:30 · El cierre y el pilar

`jueves.objetivo.volver`
Volver a la estación.

`jueves.detalle.volver`
Por el sendero, hasta la tranquerita.

`jueves.objetivo.cerrar`
Cerrar la estación.

`jueves.detalle.cerrar`
La lista de cierre está pegada junto a la caja. Hoy suma apagar el generador.

`jueves.lista_generador`
> El renglón que suma la lista de cierre, con la letra de Sergio.
Apagar el generador

`jueves.nico_no_vuelve`
> Al apagar el generador. Susto real: no era el fusible de la cooperativa.
La luz de la calle no volvió.

`jueves.objetivo.pilar`
La estación quedó sin luz.

`jueves.detalle.pilar`
El pilar de luz está en el borde del playón, del lado de la ruta.

`jueves.nico_falta_pilar`
> Si prueba el auto con la estación todavía a oscuras.
Así las heladeras quedan sin frío.

`jueves.objetivo.auto`
Subir al auto.

`jueves.detalle.auto`
El auto está al costado del depósito.

`jueves.libreta_generador`
> Hoja Personal. Lo del trabajo lo anota con cuidado.
Generador: canilla, cebador, tirar.

`jueves.libreta_telefono`
> Hoja Personal. Lo otro lo empieza y lo tacha.
~~El teléfono~~

## Viernes

> Sección del paquete «viernes». Prefijos: `viernes.*`. Cada clave entra junto con su uso en el código.
> El pueblo empieza a saber y el que lo sigue ya no espera nada. El motor del día es la complicidad: se sigue cobrando y cerrando sabiendo lo que se sabe. Sustos del día: tres reales (el sobre, las cubiertas, el volante: los tres dejan rastro) y uno de culpa (junto al surtidor), nunca en el mismo minuto.

### 18:00 · Sergio

`viernes.tele_placa`
> La placa de la tele del shop, transcripta dos segundos: Sergio la apaga sin darse vuelta.
CASO CAMILA · ALLANARON EL DEPARTAMENTO DE LA EX PAREJA

`viernes.sergio_llega`
> No le dice «pibe» en todo el día. No lo mira.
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
> Nico no contesta. Es la única respuesta a las líneas de Sergio y de doña Irma que no llevan pregunta. Después de `viernes.sergio_buscan` el silencio dura cuatro segundos.
…

`viernes.sergio_nada`
No, nada.

`viernes.sergio_padre`
Tu viejo me sacó de una muy jodida. Yo eso no me lo olvido.
Pero tu viejo era tu viejo.

### 19:00 · Doña Irma

`viernes.irma_perro`
> El perro no llega al claro: lo ataja ella. Julián tampoco: estaba del lado de afuera, mirando.
El Chiquito se me volvió a ir para el monte. Para el mismo lado.
Lo atajé en la tranquerita de ustedes, a los gritos.
Ahí andaba el muchacho ese, el porteño que preguntaba por vos, mirando para adentro. De lo más amable. Dice que busca un campito para comprar.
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

### 20:15 · Solo

`viernes.sergio_se_va`
Hoy cerrás vos. Yo me voy.
La llave, en el gancho.

`viernes.camionero_pide`
> El camionero del martes, de vuelta. El guion no le da línea: son las dos que hacen falta para cargar y cobrar. Es el último rato normal del juego.
Buenas. Poneme treinta.

`viernes.camionero_paga`
Justo. Hasta la vuelta.

`viernes.prompt_cargar`
Cargar treinta

### 21:40 · El sobre

> Susto real. Un golpe en el vidrio de la ventanilla, uno solo. En la bandeja, del lado de adentro, un sobre de laboratorio con cinco copias (la tercera, sólo si el miércoles volvió a tapar). Camila no está en ninguna.

`viernes.sobre_tapa`
> Impreso en la tapa del sobre amarillo del laboratorio, el que Julián deja en la bandeja de la ventanilla.
FOTO COLOR

`viernes.sobre`
> La leyenda del sobre, arriba del visor de las copias.
FOTO COLOR · Río Cuarto
Revelado en 1 hora

`viernes.prompt_sobre`
Levantar el sobre

`viernes.reverso_corriendo`
> Atrás de cada copia, birome azul, mayúsculas. Nico de espaldas, corriendo hacia la marquesina con Chiquito.
MIÉRCOLES

`viernes.reverso_ventanilla`
> Nico en la ventanilla, de noche, tomada desde la ruta. Le habla a nadie.
¿CON QUIÉN HABLÁS?

`viernes.reverso_pala`
> Nico en la tranquerita con la pala, quemado por el flash.
MIÉRCOLES · CASI LAS 12

`viernes.reverso_surtidor`
> Nico en el surtidor, de tarde, tomada desde adentro del auto gris.
JUEVES

`viernes.reverso_casa`
> La casa de los abuelos, de día. El auto blanco en la puerta, con el baúl hacia la cámara.
¿DÓNDE ESTÁ?

`viernes.foto_ventanilla`
> No explica: no dice «ella», no dice «una mujer». El reverso hace el trabajo.
El miércoles. Cuando pidió el baño.

`viernes.foto_pala`
Me vio.

`viernes.ayuda_copias`
> Al pie del visor de las copias.
[{tecla_usar}]  Seguir     [{tecla_girar}]  Dar vuelta     [{tecla_inspeccionar}]  Acercar

### 22:05 · Las cubiertas

> Susto real. Un siseo largo afuera; en el monitor, la Cámara 2 muestra a un hombre agachado junto al auto de Nico. Cuando Nico sale, no hay nadie.

`viernes.monitor_costado`
Cámara 02    /    Costado

`viernes.nico_cubiertas`
Las cuatro. Un tajo en el costado de cada una.

`viernes.libreta`
> La hoja Personal del viernes, después de las cubiertas. Lo otro lo empieza y lo tacha.
Gomas: lunes.
~~Decirle a mi vieja~~

### 22:30 · El volante

`viernes.volante`
> Papel que se lee: la fotocopia pegada en la columna del surtidor 2, con la foto del paredón. El teléfono es ficticio: revisarlo antes de publicar.
BUSCAMOS A CAMILA

Camila Iriarte, 24 años.
Falta de su casa de Wilde, Buenos Aires, desde el jueves 9 de noviembre.
Campera de jean, pañuelo, mochila bordó.

Cualquier dato: (011) 4555-0147 · Comisaría de Wilde

SU FAMILIA LA ESPERA

`viernes.prompt_arrancar`
Arrancarlo

`viernes.ayuda_volante`
> Al pie del volante, con la fotocopia en pantalla.
[{tecla_usar}]  Arrancarlo     [{tecla_inspeccionar}]  Leer el texto     [{tecla_dejar}]  Dejarlo

`viernes.ayuda_volante_texto`
> Lo mismo, con el texto pasado en limpio.
[{tecla_usar}]  Arrancarlo     [{tecla_inspeccionar}]  Ver la fotocopia     [{tecla_dejar}]  Dejarlo

### 22:45 · Junto al surtidor

> Susto de culpa. Empapada, sin pañuelo, de frente al papel. No se va cuando la mira; el monitor muestra el playón vacío; Chiquito, atado enfrente, no ladra. Ningún pensamiento de Nico.

`viernes.camila_puerta`
> Lo único que dice en toda la campaña después del miércoles. Es del mensaje de voz.
Dejá la puerta abierta.

### 23:00 · Los mensajes

`viernes.lista_ultimo`
> Renglón agregado a mano al final de la lista de cierre. Al tildar los anteriores, Nico se sienta detrás de la caja y el Nokio sube solo.
Los mensajes.

`viernes.nico_leyo`
> Único pensamiento. Después de la casilla.
Lo escribí yo.

### 23:40 · Cierre

`viernes.prompt_mochila`
Llevarse la mochila

`viernes.nico_falta_mochila`
> Nico, si sale del playón sin la mochila. Es la del martes: «Acá no la dejo».
La mochila. Acá no la dejo.

### Objetivos del viernes

> Lo que dice la pantalla en cada paso: primero breve y, si el paso se demora, con el detalle. Ninguno adelanta un susto: el que nombra el monitor o el papel aparece después de que pasó.

`viernes.objetivo.sergio`
Entrar al shop.

`viernes.objetivo.sergio_detalle`
Sergio está en la caja. Entrar al shop.

`viernes.objetivo.sms`
El celular.

`viernes.objetivo.sms_detalle`
Entraron tres mensajes seguidos.     [{tecla_celular}]  Sacar el celular

`viernes.objetivo.irma`
Doña Irma.

`viernes.objetivo.irma_detalle`
Doña Irma está en la puerta del shop.

`viernes.objetivo.sergio_se_va`
Sergio se va.

`viernes.objetivo.turno`
> Mientras no pasa nada: el último rato normal.
Seguir el turno.

`viernes.objetivo.camionero`
Atender el surtidor.

`viernes.objetivo.camionero_detalle`
Hay un camión en el surtidor 2. Cargarle treinta.

`viernes.objetivo.sobre`
La ventanilla.

`viernes.objetivo.sobre_detalle`
Golpearon el vidrio de la ventanilla. Hay algo en la bandeja.

`viernes.objetivo.cubiertas`
El monitor.

`viernes.objetivo.cubiertas_detalle`
Un siseo largo, del lado del depósito. Mirar el monitor o salir a ver el auto.

`viernes.objetivo.auto`
El auto.

`viernes.objetivo.auto_detalle`
El auto quedó bajo. Salir a verlo, al costado del depósito.

`viernes.objetivo.volver`
Volver al shop.

`viernes.objetivo.volante`
El surtidor 2.

`viernes.objetivo.volante_detalle`
Hay un papel pegado en la columna del surtidor 2.

`viernes.objetivo.caja`
Volver a la caja.

`viernes.objetivo.caja_detalle`
Volver a la caja. Falta cerrar.

`viernes.objetivo.lista`
La lista de cierre.

`viernes.objetivo.lista_detalle`
La lista de cierre está junto a la caja. Hoy cierra Nico.

`viernes.objetivo.mensajes`
Los mensajes.

`viernes.objetivo.mensajes_detalle`
Los mensajes. El teléfono ya está en la mano.

`viernes.objetivo.cerrar`
La mochila. Y a pie.

`viernes.objetivo.cerrar_detalle`
El auto no sirve. Sacar la mochila del armario del depósito y salir caminando del playón.

## Sábado

> Sección del paquete «sabado». Prefijos: `sabado.*`, y los `sms.*` del sábado. Guion: docs/diseno/CINCO-DIAS.md §10. Julián habla por primera vez este día. Lo que dice en la persecución está en «La persecución».

### 19:30 · Llegada (`sab_turno`)

> Los objetivos son de obra, no del guion: una línea breve y, si el paso se demora, otra con el detalle. Nico no explica lo que se ve ni nombra a nadie que no deba.

`sabado.objetivo.tito`
Tito está con el auto.

`sabado.objetivo.tito_detalle`
Tito está agachado al lado del auto, al costado del depósito.

`sabado.objetivo.nota`
Hay un papel sobre la caja.

`sabado.objetivo.nota_detalle`
Sobre la caja hay una hoja del talonario. Es la letra de Sergio.

`sabado.objetivo.sms`
La caja. Hasta las diez.

`sabado.objetivo.sms_detalle`
Atender la caja hasta las diez. El Nokio, en el bolsillo.

`sabado.objetivo.familia`
Hay gente en el surtidor.

`sabado.objetivo.familia_detalle`
Una rural en el surtidor dos. Salir a despachar.

`sabado.objetivo.calla`
Falta poco para las diez.

`sabado.objetivo.calla_detalle`
Falta poco para cerrar. Chiquito ladra desde enfrente.

`sabado.tito_gomas`
> Tito, el gomero. Tonada.
Esto no es un clavo, porteño. Es un tajo. Trincheta o cuchillo, de costado. Las cuatro.
De esa medida no tengo. El lunes voy a Río Cuarto y te traigo.

`sabado.tito_debes`
¿A quién le debés, vos?

`sabado.tito_lunes`
> Nico no contesta.
Y bueh. El lunes.

`sabado.nico_calla`
> La única respuesta de Nico cuando no contesta: sigue la charla.
…

`sabado.accion.nota`
Leer la hoja

`sabado.nota_sergio`
> Papel. Sin «pibe», sin saludo. {volante} es el renglón extra, antes de la firma, o nada.
Nico:

Me fui a Sampacho con la Marta.
Cerrá a las diez. La plata dejala en la caja. La llave, en lo de la Irma.

El lunes no hace falta que vengas.
{volante}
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
> 19:52. Sólo si Nico contestó.
Ya estoy en la terminal. Perdoname, hijo.

`sabado.accion.despachar`
> La familia de la rural, de paso. Dos minutos de trabajo.
Despachar

### 21:15 · El apagón (`sab_apagon`)

`sabado.objetivo.apagon`
Se cortó la luz.

`sabado.objetivo.apagon_detalle`
No hay luz en ningún lado. Enfrente tampoco.

`sabado.objetivo.irma`
Doña Irma grita desde su puerta.

`sabado.objetivo.irma_detalle`
Doña Irma grita desde su puerta, del otro lado de la ruta.

`sabado.objetivo.generador`
El generador.

`sabado.objetivo.generador_detalle`
El generador está en la casilla, detrás del depósito.

`sabado.objetivo.fijo`
Suena el fijo.

`sabado.objetivo.fijo_detalle`
Suena el teléfono fijo, en el mostrador.

`sabado.objetivo.cruza`
Viene para acá.

`sabado.objetivo.cruza_detalle`
Cruza la ruta. Viene para acá.

`sabado.irma_apagon`
> Doña Irma, a los gritos desde su puerta, a oscuras.
¡Nico! ¡Se cortó en todo el pueblo! ¡Hasta el destacamento!
¡Cerrá y andate a tu casa, m'hijo!

`sabado.accion.fijo`
> El fijo suena en el shop a oscuras.
Atender

`sabado.fijo_nombre`
> Quién habla en la caja de diálogo mientras suena el fijo: el aparato no dice quién llama.
Teléfono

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

### La persecución · lo que piensa Nico

> Sin objetivo en pantalla y sin marcadores. Sólo como empujón, a los 60 s sin avanzar dentro de una arena.

`sabado.nico_gancho`
La llave. En el gancho.

`sabado.nico_luz_puerta`
Tiene la linterna pegada a la puerta. Esperá.

`sabado.nico_tranquera`
La tranquerita.

`sabado.nico_despues`
> Único pensamiento después de la revelación. No se repite.
Sabía que iba a venir.

### La captura (`sab_tajamar`, paso `captura`; la elección, en `sab_final`)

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
> Después de negar, sólo si el jueves lo tiró. El haz de la linterna caída lo alumbra, en dos palmos de agua. Julián lo levanta, chorreando.
…Ese es el teléfono de Cami.
Lo tiraste al agua.

`sabado.julian_espera`
> Si el jugador no elige: una cada 40 s, en orden, y vuelve a empezar. No hay final hasta que elija.
Decímelo.

`sabado.julian_espera_dos`
No me voy a ir, Nico.

`sabado.julian_espera_tres`
Tengo toda la noche.

## La persecución

> Sección del paquete «sigilo». Prefijos: `julian.*` (lo que dice Julián, guion §10) y `persecucion.*` (las trancas). Cada clave entra junto con su uso en el código.
>
> Julián no amenaza: pide. Antes de la revelación habla bajo; después grita lo que sabe. Las líneas salen como comentarios, sin abrir un diálogo, y el tiempo no se frena. Cada cosa que hizo en la semana tiene acá su motivo, dicho por él.

### Las trancas

`persecucion.accion.cerradura`
> Arena A. La puerta del depósito, con la llave del gancho: seis segundos manteniendo la tecla, con ruido.
Forzar la cerradura

`persecucion.accion.pasador`
> Arena B. La puerta de servicio: pasador y candado, ocho segundos. Sólo con Julián ya en los armarios.
Correr el pasador

`persecucion.accion.alambre`
> La tranquerita, atada con alambre: tres segundos. Al tocarla, el grito.
Desatar el alambre

`persecucion.trabando`
> La misma ayuda mientras se trabaja la tranca, con lo que va hecho. Soltarla la deja a medio hacer.
{verbo}  {barra}

### Arena A · la estación

`julian.a_abrime`
> Bajo, del otro lado del vidrio.
Nico. Abrime.

`julian.a_hablar`
Quiero hablar. Nada más.

`julian.a_kilometros`
> Alumbrando por la ventanilla.
Manejé setecientos kilómetros. Hablemos.

`julian.a_vieja`
> Ya adentro, mientras recorre. Una cada tanto, nunca dos seguidas.
Mi vieja no duerme desde el jueves.

`julian.a_conmigo`
> Ya no espera: desde ayer sabe lo de la sangre. Pide la mentira.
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

### Arena B · el depósito

`julian.b_abri`
> Golpeando la puerta de adentro.
¡Abrí! ¡Abrí la puerta!

`julian.b_mochila_uno`
> LA REVELACIÓN. Tercer armario. Primero, casi sin voz. El campo se calla y la música se corta. Nico está a tres metros, con las manos en el pasador.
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
> Texto del dueño. Gritado. Lo alcanza en la tranquerita, con las manos en el alambre; al que no trabajó la puerta lo desaloja.
¡DECIME DÓNDE LA DEJASTE!

### Arena C · el sendero

`julian.c_monte`
> Gritos sueltos, uno cada quince o veinte segundos, nunca dos seguidos.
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
> Sólo si el miércoles fue con la pala.
¡Te vi salir de acá con una pala! ¡Con una pala, hijo de puta!

`julian.c_juro`
¡No te voy a hacer nada! ¡Decime dónde y me voy! ¡Te lo juro!

`julian.c_anios`
> Más bajo. En presente.
Tiene veinticuatro años, Nico.

### Arena D · el tajamar

`julian.d_no_hay`
> Al bajar al tajamar, y otra vez cuando da la vuelta al paredón.
No hay por dónde, Nico. Ya está.

`julian.d_quieto`
> Si Nico se queda parado delante de él después de la revelación. Lo lleva de la campera.
Caminá. Al tajamar. Caminá.

## Finales

> Sección del paquete «sabado». Prefijos: `final.*`. Guion: docs/diseno/CINCO-DIAS.md §11. Dos finales, y la decisión la ejecuta quien juega. Ninguno tiene frase de agradecimiento. Las claves de la pantalla de cierre compartida (`final.volver_titulo`, `final.pie`…) están en «Interfaz».

### ENTREGARSE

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
> Siempre disponible. Con 0 o 1 es la única: sólo le salió el lugar. También es lo que queda si nadie contesta.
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

`final.e_tronco`
> Plano 1. Sin «izquierda» ni «derecha»: vale viniendo de cualquier lado.
En la bifurcación, por la huella vieja. Pasando el tronco.

`final.e_aca`
> Plano 3.
Acá.

`final.e_prompt_ayudar`
Ayudar

`final.e_no_toques`
> Si el jugador aprieta. Julián ya está de rodillas, cavando con las manos.
No la toques.

`final.e_gomez`
> La voz de Gómez, entre los troncos, del lado de la estación.
¡Policía! ¿Quién anda?

`final.e_sergio`
> La voz de Sergio. Una sola palabra.
¡Nico!

`final.e_tarjeta_sergio_hora`
22:10

`final.e_tarjeta_sergio`
Sergio había ido a Sampacho a decir lo que sabía. La madre de Nicolás había dicho el nombre del pueblo esa tarde. Llegaron juntos.

`final.e_tarjeta_domingo_hora`
Domingo 19/11 · 07:40

`final.e_tarjeta_domingo`
La sacaron a las siete y cuarenta de la mañana. La reconoció el hermano.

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

`final.e_epilogo_edad`
Camila Iriarte tenía 24 años.

`final.e_epilogo_condena`
> La figura legal, el año y la tarjeta de 2012 hay que revisarlos con alguien que sepa de derecho penal antes de publicar. Sin monto de pena.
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

### HUIR

`final.h_prompt_pegar`
Pegar

`final.h_julian_no`
> Al primer golpe. Entero: no se corta.
No.

`final.h_prompt_arrancar`
Arrancar

`final.h_llamando`
> En la pantalla del Nokio, sobre los volantes. Tres veces.
Mamá
llamando…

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

## Cierres de día

> Sección del paquete «nokio». Prefijos: `cierre.*`. Cada clave entra junto con su uso en el código.

### Martes

`cierre.martes`
> Texto a máquina sobre negro. Se arma con una línea de cada grupo (dia_martes.cierre).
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

`libreta.martes`
> La hoja Personal del martes, desde que Sergio le enseñó la caja. El trabajo lo anota con cuidado.
Súper 1,889. Gasoil 1,439. La llave del depósito, en el gancho.
Llamar a mamá.

### Miércoles

`cierre.miercoles`
Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico.

Escarbaba. No lo podía sacar.

`cierre.miercoles_perdido`
> Si no llegó al claro: Chiquito volvió solo. No dice lo que no vio.
Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico.

Volvió solo, embarrado hasta el codo.

`cierre.miercoles_pasos`
> Si oyó los pasos. No dice «alguien»: ya sabe quién lo busca.
Atrás mío había pasos. El perro los oyó antes que yo.

`cierre.miercoles_tapo`
Volví con la pala. Diez minutos. Me sacaron una foto.

`cierre.miercoles_miro`
No volví. La pala quedó en el baúl.

`cierre.miercoles_no_miro`
El baúl quedó entreabierto. No miré.

`cierre.miercoles_vio_pala`
> Le apuntó al baúl entreabierto (pensó «La pala del galpón del abuelo.») y no hizo nada más: lo vio, no lo tocó.
El baúl quedó entreabierto. Vi la pala y no la toqué.

`cierre.miercoles_pala_mano`
> Agarró la pala y no la usó ni la dejó: no volvió al claro.
Agarré la pala. No volví.

`cierre.miercoles_clienta`
> Verbos de percepción, sin sustantivo: no es «una mujer».
Pidió el baño. Dijo que era un minuto. El baño estaba con llave.

`cierre.miercoles_julian`
> Si leyó el mensaje de la madre.
Mi vieja le dijo a Julián que estoy en Córdoba.

Julián no es amigo mío.

`libreta.miercoles`
> La hoja Personal del miércoles, después del monte. Lo otro lo empieza y lo tacha.
Chiquito se mete al monte.
~~Cami~~

### Jueves

> Lo que piensa Nico al cerrar el jueves, armado con lo que hizo quien juega (las claves, en `juego/dia_jueves_datos.gd`). Sin «alguien», sin «un tipo» y sin negar lo que se vio.

`cierre.jueves`
> Arrancó el generador con tres tirones justos.
Se cortó la luz. Arranqué el generador al tercer tirón.

La llave del pilar estaba baja. Sola no se baja.

`cierre.jueves_generador`
> Lo arrancó, pero no al tercero (se le ahogó, o le faltó el cebador).
Se cortó la luz. Arranqué el generador.

La llave del pilar estaba baja. Sola no se baja.

`cierre.jueves_tarde`
> El último recurso.
Se cortó la luz. El generador arrancó al sexto tirón.

La llave del pilar estaba baja. Sola no se baja.

`cierre.jueves_pilar_antes`
> Encontró la llave del pilar antes de arrancar el generador.
Se cortó la luz.

La llave del pilar estaba baja. Sola no se baja.

`cierre.jueves_policia`
> Sólo si leyó el mensaje de las 18:06.
La policía fue a lo de mi vieja a preguntar por Cami. Les dijo Córdoba. El pueblo no.

`cierre.jueves_noticia_oyo`
En la tele pasaron la foto del paredón. Se la saqué yo, en enero. Dijeron lo de la mochila.

`cierre.jueves_noticia_cambio`
> Dice lo que hizo él, no niega lo que se vio.
En la tele había una foto. Cambié de canal.

`cierre.jueves_noticia_mudo`
> Sólo si la placa le pasó por adelante.
En la tele había una foto. No subí el volumen.

`cierre.jueves_guardo`
El teléfono de ella sigue en la mochila. Lo tuve en la mano, en el paredón. No lo tiré.

`cierre.jueves_guardo_sin_bajar`
> Abrió el armario y no llegó a bajar.
El teléfono de ella sigue en la mochila. Lo tuve en la mano.

`cierre.jueves_tiro`
Tiré el teléfono de ella al tajamar. Hizo menos ruido del que pensaba.

`cierre.jueves_sin_mirar`
> La alarma es real: lo puede afirmar.
Sonó una alarma en el armario. No abrí.

`cierre.jueves_pregunta`
> Sin sujeto. No es «un tipo»: sabe quién es. Sólo si doña Irma llegó a contárselo. Es también lo que anota de esa charla.
Preguntaron en el pueblo si yo andaba solo o con una chica.

`cierre.jueves_fin`
No dormí.

`cierre.viernes`
> Viernes. Texto a máquina sobre negro. Se arma con una línea de cada grupo: lo que pasó, los mensajes de Cami, la madre y el final.
Sergio no me miró en todo el día.

Me dejaron un sobre con fotos mías. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor.

`cierre.viernes_sin_sobre`
> En lugar de la anterior, si nunca abrió el sobre: no cuenta fotos que no vio.
Sergio no me miró en todo el día.

Me dejaron un sobre en la bandeja. No lo abrí. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor.

`cierre.viernes_abrio`
Leí todo. Lo que me escribió ella y lo que le escribí yo.

Lo escribí yo.

`cierre.viernes_borro`
Borré los mensajes. Veintisiete. El teléfono me preguntó si estaba seguro.

`cierre.viernes_cerrados`
Los mensajes siguen ahí. Sin abrir.

`cierre.viernes_empezados`
> Abrió la hoja y salió antes del mensaje del lunes 6 a la noche: los vio, no los terminó.
Empecé a leer. No terminé.

`cierre.viernes_madre_mintio`
Mi vieja me preguntó si sigo siendo su hijo. Le dije que no fui yo.

`cierre.viernes_madre_hijo`
Mi vieja me preguntó si fui yo y si sigo siendo su hijo. Le contesté una sola.

`cierre.viernes_madre_callo`
Mi vieja me preguntó si sigo siendo su hijo. No le contesté.

`cierre.viernes_fin`
Mañana le golpeo a Tito por las gomas.

Mañana es sábado.

## El celular de Nico

> Sección del paquete «nokio». Prefijos: `movi.*` (el aparato), `sms.*` (los mensajes) y `hilo.*` (el hilo de Cami, la casilla y el borrador). Cada clave entra junto con su uso en el código.

### El aparato

> El aparato arranca apagado. La agenda, los mensajes y las llamadas están en `juego/bandeja_datos.gd`: cada día agrega ahí su fila y acá, abajo de «Los mensajes», su texto.

`movi.prender`
Prender

`movi.apagado`
> La pantalla negra no dice nada: va en la ayuda de al lado del aparato, arriba de «Prender».
Apagado.

`movi.guardar`
> En la ayuda de al lado del aparato, con la tecla del celular.
Guardar

`movi.operador`
> Arriba, en reposo. Es una compañía inventada: nunca el nombre de una real. Sin señal dice `movi.red`.
AUSTRAL

`movi.menu`
> Tecla izquierda en reposo.
Menú

`movi.mama`
Mamá

`movi.cami`
Cami

`movi.julian`
Julián

`movi.sergio`
Sergio

`movi.yo`
> Cómo firma Nico en el hilo. La hoja de lectura reconoce sus mensajes por este nombre: tiene que ser el mismo que usa `hilo.cami`.
Yo

`movi.remitente_aviso`
> El servicio de llamadas perdidas de la compañía.
Aviso

`movi.remitente_casilla`
Casilla

`movi.numero_privado`
Número privado

`movi.numero_privado_corta`
> En la fila de Perdidas, donde al lado va la hora.
Privado

`movi.privado_no`
Número privado. No se puede devolver la llamada.

`movi.avisar`
> Aviso de pantalla cuando entra un mensaje con el teléfono guardado.
Mensaje de {nombre}

`movi.sonando`
> Aviso de pantalla mientras suena el Nokio.
Llama {quien}     [{tecla_celular}]  Atender

`movi.llamando`
> En la pantalla del aparato. El sábado, a Julián: suena en el mundo.
Llamando a {nombre}…

`movi.llamar_cami`
> Pista justa: el teléfono de ella está apagado.
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_julian`
> Viernes, y sábado antes de las 21:25. De martes a jueves Nico guarda el teléfono sin marcar y sin decir nada.
El celular al que usted llama se encuentra apagado o fuera del area de cobertura.

`movi.llamar_sergio`
Después del tono, deje su mensaje.

`movi.llamar_casilla`
> Tecla izquierda del mensaje de la casilla. Contesta `nico.ahora_no`: el mensaje de voz sólo se escucha al terminar el hilo.
Llamar *555

`nico.ahora_no`
> SÓLO acá: la fila de Cami de martes a jueves y «Llamar *555». Ninguna otra negativa de interfaz usa esta frase: es de ella («Ahora no, Nico. Dame tiempo.») y él se la apropió.
Ahora no.

`movi.inicio`
Mensajes

`movi.salida`
Enviados

`movi.agenda`
> También es la tecla derecha en reposo.
Contactos

`movi.agenda_corta`
> La misma tecla cuando «Contactos» no entra al lado de «Menú»: en el renglón de las teclas caben unas once letras entre las dos.
Contact.

`movi.historial`
Perdidas

`movi.responder`
Responder

`movi.responder_corta`
> Al lado de «Atrás» no entra entera.
Resp.

`movi.leer`
Leer

`movi.abrir`
Abrir

`movi.enviar`
Enviar

`movi.llamar`
Llamar

`movi.atras`
Atrás

`movi.cerrar`
> Tecla derecha del menú (vuelve al reposo) y de la viborita al perder.
Salir

`movi.atender`
> Teclas de una llamada que entra con el aparato en la mano.
Atender

`movi.cortar`
Cortar

`movi.llama`
> Debajo del nombre de quien llama.
llama

`movi.apagar`
> Tecla izquierda del menú con la linterna prendida. Apagada dice `movi.prender`.
Apagar

`movi.modo_escribir`
> Al lado del lápiz, al elegir una respuesta: el modo de letras del aparato.
Abc

`movi.enviado_el`
> Delante de la fecha de un mensaje de Enviados.
Enviado:

`movi.vacio`
Sin registros

`movi.red`
Sin servicio

`movi.enviado`
Mensaje enviado

`movi.fallo`
> Cartel del aparato, con la antena tachada: al llamar o al mandar un mensaje sin señal. Entra en un renglón del cristal.
Sin señal

`movi.ayuda`
> Al lado del aparato, una ayuda por renglón: se separan con cinco espacios.
↑ ↓  Elegir     [{tecla_usar}]  Aceptar     ←  Atrás     [{tecla_celular}]  Guardar

`movi.ayuda_llamada`
> Mientras entra una llamada con el aparato en la mano.
[{tecla_usar}]  Atender     Clic derecho  Cortar

`movi.marca`
N O K I O

> El Nokio es ficticio: nunca el nombre ni el logo de una marca real (docs/diseno/NICO.md).

`movi.linterna_prender`
> Opción del menú. La tecla izquierda dice `movi.prender` o `movi.apagar`.
Linterna

`movi.tono`
Tono

`movi.tono_clasico`
Clásico

`movi.tono_campanita`
Campanita

`movi.tono_vibrar`
Sólo vibrar

`movi.elegir`
Elegir

`movi.viborita`
Viborita

`movi.viborita_fin`
Perdiste

`movi.viborita_puntos`
Puntos: {puntos}

`movi.viborita_otra`
Otra

`movi.ayuda_viborita`
↑ ↓ ← →  Mover     Clic derecho  Salir     [{tecla_celular}]  Guardar

`movi.bateria_baja`
Batería baja

`movi.borradores`
> Opción del menú.
Borradores (1)

`movi.borradores_corta`
> Título de la carpeta, que lleva a la derecha el numerito de posición.
Borradores

`movi.borrar`
Borrar

`movi.numeros`
> Tecla izquierda de un aviso de la red que trae números, y título de la lista para elegir a cuál llamar.
Usar número

`movi.numeros_corta`
> La tecla, al lado de «Atrás».
Usar nro.

`movi.usar_numero`
> Debajo de cada número que manda la red, resuelto con la agenda y en negativo. En el cristal entran dieciséis letras por renglón: «Usar número» queda en la tecla y acá va sólo de quién es.
→ {nombre}

### La fila de Cami y la hoja de lectura

`movi.cami_fila`
> Fila de la bandeja. De martes a jueves no se abre: Nico guarda el teléfono con `nico.ahora_no`.
Cami (3)

`movi.cami_enviados`
> La misma fila, en Enviados.
Cami (17)

`movi.cami_abrir`
Abrir

`movi.cami_borrar`
Borrar todos

`movi.cami_atras`
Atrás

`movi.cami_confirmar`
> Cuenta los de los dos. Los números salen de `bandeja_datos.gd` (CAMI).
¿Borrar {recibidos} recibidos y {enviados} enviados?

`movi.cami_borrados`
Mensajes borrados.

`movi.hoja_ayuda`
> Al pie de la hoja de lectura del hilo.
↑ ↓  Leer     [{tecla_usar}]  Seguir     ←  Mantener para salir

`movi.hoja_ayuda_voz`
> Al pie de la hoja mientras se escucha el mensaje de voz.
←  Mantener para cortar

### Los mensajes

> Los `sms.*` y los `hilo.*` los agrega cada día acá, con su fila en `juego/bandeja_datos.gd`.

#### Martes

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

`sms.sergio_martes`
> 14/11 23:36. El empujón del cierre: sólo si Nico se demora con la lista.
Cerraste? Caja, tubos, baño con llave, candado y la llave al gancho. Hasta mañana.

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

#### Jueves 16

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

`sms.mama_jueves_foto`
> 16/11 22:20. La madre es de El Tala: reconoce el paredón.
No puedo dormir. En la tele pasaron la foto de Camila. Esa foto es en el tajamar, no? Se la sacaste vos.

`sms.mama_jueves_foto_r_si`
Si. En enero.

#### El borrador

> Existe: Nico lo escribió el 09/11 a las 21:52 y queda en Borradores toda la campaña. Lo que hace el cursor el jueves, no.

`hilo.borrador_cabeza`
Para: Cami
Guardado 09/11/06  21:52

`hilo.borrador`
> Uno de los dos únicos cortes a mitad de palabra de toda la campaña.
Cami perdoname. Yo no q

`hilo.borrador_sigue`
> Lo que el cursor escribe solo, letra por letra, y después borra hasta volver al anterior. Una sola vez, el jueves, en el corte de luz.
Cami perdoname. Yo no quise

#### Viernes 17

`sms.mama_viernes_uno`
> 17/11 18:20. Tres timbres seguidos: el texto del dueño, partido como lo mandaría ella.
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
> SIEMPRE TACHADA. Es la primera opción tachada que ve todo jugador: le enseña la regla un día antes del final. A esta hora ya no adelanta nada (hay sangre en el departamento) y prepara que el último mensaje de la madre no tenga respuesta posible.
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

#### El hilo de Cami

`hilo.cami`
> Hilo completo. «Cami» recibidos, «Yo» enviados. Cada bloque es un SMS. Los de él, sin tildes, entran en 160 caracteres. Los de ella llevan tildes: con tildes el SMS se parte a los 70, así que los suyos largos llegan en dos o tres partes y la hoja les pone la marca «1/2», «2/2» al costado de la hora. Es textura de época y es el «mensaje partido» de la premisa. Se lee sin filtro: no suavizar ni un mensaje.
> Formato de la hoja: un renglón solo es un día; «Quién», dos espacios y la hora abren un mensaje. La lectura cuenta al pasar el del lunes 6/11 a las 23:48.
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
> Se ofrece una sola vez, al terminar el hilo. No puntúa.
Llamar *555

`hilo.casilla_cabeza`
Casilla de mensajes.
Tiene un mensaje nuevo.
Recibido el nueve de noviembre a las veinte y un minutos.

`hilo.casilla`
> Texto letra por letra en la hoja, siempre visible (no depende de los subtítulos). Pips de voz baja, filtro de teléfono, lluvia de fondo. Entre corchetes, lo que se oye. Él le habla por el portero y no se entiende. Termina cortado a mitad de palabra: es uno de los dos únicos cortes así de toda la campaña.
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

## Corriente y generador

> Sección del paquete «luz». Prefijos: `corriente.*` y `generador.*`. Cada clave entra junto con su uso en el código.

### La casilla del generador

> Detrás del depósito. Prompts de [E] y lo que piensa Nico frente al aparato. Los empujones del jueves y
> las llamadas de Sergio son del día; acá sólo está lo que el generador contesta cuando lo tocan.

`generador.puerta.abrir`
Abrir la casilla

`generador.puerta.candado`
> Nico, con el candado puesto (martes y miércoles).
Tiene candado.

`generador.candado_abierto`
> Nico, al abrir la puerta con el candado colgando. Es un rastro real: alguien anduvo ahí.
El candado está abierto. Sergio lo deja puesto.

`generador.canilla.abrir`
Abrir la nafta

`generador.canilla.cerrar`
Cerrar la nafta

`generador.cebador.sacar`
Sacar el cebador

`generador.cebador.meter`
Meter el cebador

`generador.piola`
Tirar de la piola

`generador.espera`
> Prompt de la piola mientras el motor está ahogado.
Esperar que se desahogue

`generador.apagar`
Apagar el generador

`generador.orden`
> La pista de Nico si se demora frente al generador (la pide el día con generador.pista()).
Canilla. Cebador. Tirar.

`generador.ahogado`
> Nico, al tirar con la canilla cerrada.
Se ahogó. La canilla estaba cerrada.

`generador.sin_cebador`
> Nico, al segundo tirón en frío sin cebador.
El cebador.

`generador.arranca`
> Nico, al tercer tirón.
Ahí está.

`generador.sin_capuchon`
> Nico, el sábado, al tirar de la piola. Rastro real: lo hizo Julián.
Falta el capuchón de la bujía. Lo arrancaron.

### El pilar de luz

> En el borde del playón, del lado de la ruta. La llave sólo se puede subir: bajarla no es cosa de Nico.

`generador.pilar.subir`
Subir la llave

`generador.pilar.cuchilla`
> Nico, al subirla. No era el fusible de la cooperativa.
La llave del pilar es de cuchilla. No salta sola.

## Linterna

> Sección del paquete «sigilo». Prefijos: `linterna.*`. Cada clave entra junto con su uso en el código.

`linterna.nombre`
> El objeto, como lo nombra la ayuda al agarrarlo.
linterna

`linterna.prender`
> Con la linterna en la mano.
Prender

`linterna.apagar`
Apagar

`linterna.sin_pilas`
> Nico, al apretar y que no prenda.
No prende. Las pilas.

## Tele

> Sección del paquete «estacion». Prefijos: `tele.*`. Cada clave entra junto con su uso en el código.

`tele.accion.prender`
Prender la tele

`tele.accion.apagar`
Apagar la tele

`tele.accion.canal`
Cambiar de canal

`tele.accion.volumen`
> Sobre la pantalla, mientras dura la placa del boletín.
Subir el volumen

`tele.sin_corriente`
> Nico, si prueba la tele con la estación sin luz.
Sin luz no prende.

## El fondo y el tajamar

> Sección del paquete «fondo». Prefijos: `fondo.*` y `tajamar.*`. Cada clave entra junto con su uso en el código.

### La tranquerita y el monte

`fondo.accion.tranquera_abrir`
> Se sostiene tres segundos; la barra muestra lo que falta. Soltar la deja a medio hacer.
Sacar el alambre  {barra}

`fondo.accion.tranquera_cerrar`
Cerrar la tranquerita

`fondo.borde_monte`
> Lo que dice Nico contra el borde del fondo.
Monte cerrado. Por ahí no se pasa.

### El claro

`fondo.accion.tapar`
> Sólo con la pala en la mano. Tres paladas.
Tapar  {barra}

### El tajamar

`tajamar.borde_agua`
> Donde ya no se hace pie.
Barro hasta la rodilla. No se avanza.

`tajamar.accion.candado`
> La cadena de la pasarela. Seis segundos de hierro.
Probar el candado  {barra}

`tajamar.candado_no_abre`
No abre.

### En el croquis

`fondo.mapa.monte`
Monte

`tajamar.mapa.nombre`
Tajamar

### Doña Irma

`fondo.irma.nombre`
> El actor vec_peaton: vive enfrente, cruzando la ruta.
Doña Irma

## Los paseos

> El campo del oeste (el portillo, la huella al mirador, la vega del arroyo) y la huella de enfrente.
> Los seis hallazgos son cosas del campo: ninguno es un rastro. Nico las mira, dice una línea y las anota.

### El portillo y los carteles

`paseos.accion.portillo_abrir`
Abrir el portillo

`paseos.accion.portillo_cerrar`
Cerrar el portillo

`paseos.cartel.portillo`
> Tabla pintada a mano en la hoja del portillo, del lado del playón.
CIERRE EL PORTILLO

`paseos.cartel.mirador`
> Tablas de los dos postes de carteles: junto al portillo y en la bifurcación.
MIRADOR

`paseos.cartel.arroyo`
ARROYO

`paseos.cartel.estacion`
> Tabla del poste de la vega, donde arranca la huella de vuelta.
ESTACIÓN

### Los hallazgos

`paseos.accion.herradura`
Mirar la herradura

`paseos.herradura`
> En el poste del portillo, del lado del playón.
Una herradura clavada en el poste, con las puntas para abajo. Así dicen que la suerte se cae.

`paseos.nota.herradura`
> Lo que queda en «Cosas mías» de cada hallazgo. El trabajo y lo que ve lo anota con cuidado.
Portillo del oeste: una herradura en el poste. Puntas para abajo.

`paseos.accion.nido`
Mirar el nido

`paseos.nido`
> Arriba del poste de los carteles, en la bifurcación.
Un nido de hornero arriba del poste. Barro, paja y paciencia.

`paseos.nota.nido`
Nido de hornero en el poste de los carteles.

`paseos.accion.mojon`
Mirar el mojón

`paseos.mojon`
> En lo más alto del lomo, junto al banco.
Un mojón de cemento con una chapa de bronce: IGM, punto fijo. Hasta acá arriba subieron a medir.

`paseos.nota.mojon`
Arriba del lomo, un mojón del IGM.

`paseos.accion.bebedero`
Mirar el bebedero

`paseos.bebedero`
> En la vega, bajo el sauce.
Un bebedero de cemento, rajado. Seco. Hace rato que acá no toma agua ningún animal.

`paseos.nota.bebedero`
Bebedero seco en la vega del arroyo.

`paseos.accion.marca`
Mirar el poste

`paseos.marca`
> El esquinero del alambrado del sur de la vega.
Una marca a fuego en el quebracho: LT. Los Talas. Acá hasta los postes tienen dueño.

`paseos.cartel.marca`
> La marca de la estancia Los Talas, quemada en el esquinero.
LT

`paseos.nota.marca`
Esquinero de la vega: marca LT.

`paseos.accion.arado`
Mirar el arado

`paseos.arado`
> Enfrente, junto al arroyo, en la franja sin arar.
Un arado de mancera, comido por el óxido. Quedó donde se cansó el caballo.

`paseos.nota.arado`
Arado viejo del otro lado de la ruta, junto al arroyo.

`paseos.todos`
> Unos segundos después del sexto hallazgo.
Seis cosas que no le importan a nadie. Las anoté igual.

### El mirador y la vega

`paseos.accion.banco`
Sentarme en el banco

`paseos.mirador`
> La primera vez que se sienta en el banco del mirador.
Desde acá la estación entra en una mano.

`paseos.accion.piedra`
Sentarme en la piedra

### Los límites

`paseos.borde_barranca`
> Lo que dice Nico contra los límites del campo del oeste: el filo sur del lomo.
Barranca de piedra. Por acá no se baja.

`paseos.borde_pirca`
> La pirca en media luna del mirador.
La pirca. Del otro lado, la barranca.

`paseos.borde_alambrado`
> El alambrado del sur, en la llegada y en la vega.
Alambrado. Del otro lado, monte cerrado.

`paseos.borde_pena`
> La peña, del otro lado del arroyo.
La peña. Piedra lisa: no hay por dónde.

`paseos.accion.tranquera`
Probar la tranquera

`paseos.tranquera`
> La tranquera de alambre donde la huella de enfrente llega al alambrado del fondo.
Tranquera de alambre, con cadena y candado. Del otro lado la quebrada sigue sola.

## Pueblo

### Camino de El Tala · Los puestos y el gallinero

`campo.frasco`
Dar vuelta el frasco de Sergio

`campo.etiqueta`
Abajo tenía pegado un papelito con cinta.

«Sergio, los frascos. Y decile al pibe que se lleve el que está arriba de la heladera de la madre. Es de los míos.»

`campo.probar`
Probar un pedacito de queso

`campo.queso`
Picaba. Al segundo bocado me di cuenta de por qué había dejado el pan al lado.

`campo.alcanza`
Con eso ya estaba. Si seguía comiendo le iba a tener que pagar la tabla.

`campo.maiz`
Tirarles un puñado de maíz

`campo.gallinas`
La colorada siempre llegaba primera.

`campo.sin_hambre`
Todavía les quedaba en el piso.

Estas conversaciones son opcionales. Cada vecino tiene sus preguntas, respuestas y variantes de reencuentro en el mismo bloque.

### Los caballos a soga del árbol seco

> Prompt de [E] sobre cualquiera de los dos caballos.
`animales.caballo_prompt`
Palmearle el cuello

> Nico, la primera vez y las impares.

`animales.caballo_palmea`
Bajó la cabeza y me resopló en la mano. Olía a pasto y a tierra mojada.

`animales.caballo_palmea.otra`
Tenía el cuero tibio. Ni se movió.

> Nico, si el caballo está espantado, hay tormenta, las vacas miran o el campo se calló.

`animales.caballo_espantado`
No se dejó tocar. Tenía las orejas para atrás y no me miraba a mí.

### Elvira, los vecinos y el gato

`kiosco_timbre.timbre`
Tocar el timbre

`kiosco_timbre.timbre_aviso`
Se oyó hasta el fondo de la casa.

`kiosco_timbre.timbre_otra`
Ya me había escuchado. Mejor no insistir.

`kiosco_timbre.cartel`
TOQUE TIMBRE

`elvira.persiana`
Agachate un poco, Nico.
Si levanto un poquito más la persiana, se me sale de la guía.

`elvira.nico_ofrece_ayuda`
Te doy una mano, si querés.

`vecinos.elvira`
Elvira

`vecinos.remisero`
Remisero

`vecinos.pasajero`
Pasajero

`vecinos.elvira_turno`
Buenas noches. ¿Venís de la estación?
A Sergio le había dicho que me tocara el timbre. Mirá la hora que es, y yo con la persiana a medio subir.

`vecinos.elvira_turno.respuesta`
Sí, doña. Hoy me toca a mí.

`vecinos.elvira_gato`
Al colorado no le des más mortadela, ¿eh?
Te hace ese verso a vos y en diez minutos se lo hace al del remís.

`vecinos.elvira_gato.respuesta`
Mirá vos. Y yo que le creí.

`vecinos.elvira_foto`
¿Sabés qué me llama la atención? La cámara esa no salió del patio.
Si hasta le saqué yo el rollo.

`vecinos.elvira_foto.respuesta`
¿Y la de la estación, entonces?

`vecinos.remisero_motor`
Buenas. Disculpá, ¿me dejás pasar un poquito de luz?
Ahí está. Mirá dónde se me vino a cortar el cable.

`vecinos.remisero_motor.respuesta`
Uh, perdón.

`vecinos.remisero_viaje`
Si volvés a la estación, andá por la banquina.
Me crucé un camión de frente, con las altas. No veía nada.

`vecinos.remisero_viaje.respuesta`
Gracias por avisar.

`vecinos.remisero_gato`
El gato es de la señora del almacén. Se viene a dormir acá arriba cuando paro el motor.
Por eso le pego dos golpes antes de arrancar.

`vecinos.remisero_gato.respuesta`
Ah, con razón.

`vecinos.pasajero_micro`
Disculpá, ¿ya pasó el de la una? En la garita dice menos cuarto.
La del almacén me dijo que a veces ni para.

`vecinos.pasajero_micro.respuesta`
Desde que estoy yo no pasó ninguno.

`vecinos.pasajero_susto`
Ah, ¿estás solo? Recién te iba a pedir que le avisaras al otro que ya me voy.

`vecinos.pasajero_susto.respuesta`
¿A qué otro?

`vecinos.pasajero_vidrio`
Al que estaba ahí, atrás tuyo.
Bah… debe ser el reflejo mío. Disculpá.

`vecinos.pasajero_vidrio.respuesta`
Que te vaya bien.

`vecinos.gato_prompt`
Acariciar al gato

`vecinos.gato_llegada`
Con esa cara de hambre me había convencido hasta a mí.

`vecinos.gato_mimos`
Me dejó todos los pelos en el pantalón.

### La parada del micro y la casa de Lito

`parada.pide_cambio`
Al final me quedé a comer acá. ¿Me cambiás dos pesos por monedas para el de las cinco?

`lito.nombre`
Lito

### El abuelo de la plaza

`abuelo.nombre`
Hombre del banco

`abuelo.saludo`
¡Otra vez al banco! Pibe, corréte un poquito.
Después te ensucia la ropa, y el que escucha a la madre soy yo.

`abuelo.reencuentro`
¿Viste? Ahora dice que la que pegó en el banco vale doble.

`abuelo.pregunta_nieto`
¿Es su nieto?

`abuelo.respuesta_nieto`
Sí. Le dije «cinco más y nos vamos».
Ya van dos veces que pasan a buscarme a mí.

`abuelo.pregunta_horario`
¿Hasta qué hora se quedan?

`abuelo.respuesta_horario`
Hasta que prendan las luces.
Antes miraba el farol de esa esquina, pero hace como un mes que no anda. Ni en pedo lo arreglan.

`abuelo.retoma_nieto`
Cinco más, me dijo. Llevo la cuenta desde que te fuiste.

`abuelo.pregunta_alquiler`
¿Y si le cobra el alquiler de la cancha?

`abuelo.respuesta_alquiler`
Me funde. Con la jubilación le compré la pelota y todavía me debe el vuelto.

`abuelo.retoma_horario`
¿Ubicás el farol que te decía? Justo al lado del cartel.

`abuelo.pregunta_luz`
¿Hicieron el reclamo por la luz?

`abuelo.respuesta_luz`
Vinieron dos de la cooperativa. Le pusieron un foco nuevo.
Al otro día miré para arriba y no estaba más.

### El chico de la pelota

`nieto.nombre`
Pibe

`nieto.saludo`
¡No vale mano, eh! De acá hasta el árbol es el arco.

`nieto.reencuentro`
Ahora voy nueve a ocho.

`nieto.pregunta_rival`
¿Y contra quién jugás?

`nieto.respuesta_rival`
Contra mí. Cuando pateo para allá soy Boca.
Para acá soy el Rojo, por mi abuelo.

`nieto.pregunta_cancha`
¿Siempre venís acá?

`nieto.respuesta_cancha`
Antes jugábamos en la esquina. Pero el otro día uno dobló por la vereda y me hizo pelota la otra.
Mirá, ésta es nueva.

`nieto.retoma_rival`
Che, mi abuelo me anotó dos goles de más para el Rojo.

`nieto.pregunta_marcador`
¿Y ahora cómo van?

`nieto.respuesta_marcador`
Empatados. Si vamos a penales mi abuelo tiene que atajar.

`nieto.retoma_cancha`
Mirá, ni la saqué del pasto y ya le hice un raspón.

`nieto.pregunta_pelota`
¿La otra la pudiste arreglar?

`nieto.respuesta_pelota`
Mi papá le puso un parche de bici. Pica toda torcida, mirá si la voy a usar.

### El ciclista

`ciclista.nombre`
Ciclista

`ciclista.saludo`
¿Qué hacé'? Pará, que si freno del todo se me sale la cadena.

`ciclista.reencuentro`
Ahí va de nuevo. ¿Escuchás cómo raspa?

`ciclista.pregunta_llave`
¿Querés que te preste una llave?

`ciclista.respuesta_llave`
Gracias, tengo. Me falta la tuerca.
La perdí por el puente y volví tres veces a buscarla.

`ciclista.pregunta_cantera`
¿Cómo está para ir por la cantera?

`ciclista.respuesta_cantera`
Hoy a la mañana pasé bien. A la vuelta había un árbol caído en la huella.
Tuve que bajar con la bici al hombro.

`ciclista.retoma_llave`
Lo que daría por una ferretería abierta.

`ciclista.pregunta_eje`
¿Le va la del eje de mi bici?

`ciclista.respuesta_eje`
Si te saco la tuya, ¿después cómo volvés vos? Dejá, en casa tengo una lata llena.

`ciclista.retoma_cantera`
Si vas por la huella, agarrá por donde está seco. Me enterré hasta las medias.

`ciclista.pregunta_arbol`
¿Nadie te ayudó a correrlo?

`ciclista.respuesta_arbol`
Pasó uno de la cooperativa con el tractor y ni frenó. Me dio una bronca…
Lo corría en un minuto.

### En el alambrado de la granja

`corral.nombre`
Raúl

`corral.saludo`
¿Me hacés un favor? Quedate de este lado.
Si me ven con alguien, se vienen todas al alambre.

`corral.reencuentro`
Ahí está. ¿Ves la de la oreja blanca? Esa es la que arranca.

`corral.pregunta_a`
¿Les toca comer?

`corral.pregunta_b`
¿Se puede cortar por acá a la cantera?

`corral.respuesta_a`
Recién comieron.
Pero el del reparto les tira las hojas de la verdura y ya le conocen la bocina.

`corral.respuesta_b`
Con la bici, ni en pedo. Hay un bajo atrás del molino.
Parece pasto y es todo agua.

`corral.retoma_a`
Ahí vienen de nuevo. Escucharon el motor.

`corral.retoma_b`
Si vas para el cruce, mirá bien por dónde te metés.

`corral.repregunta_a`
¿Y el verdulero pasa todos los días?

`corral.repregunta_b`
¿Y los camiones por dónde entran?

`corral.detalle_a`
Martes y viernes.
El viernes trae sandía y me deja un enchastre bárbaro.

`corral.detalle_b`
Por la huella grande. Cuando sale uno cargado, me tiemblan los vidrios de la cocina.

### En la puerta de la FM

`fm.nombre`
Norma

`fm.saludo`
Disculpá, ¿vos sos el de la estación? ¿El hijo de la Delia?
Me quedaron dos avisos para Sergio.

`fm.reencuentro`
¿Pudiste avisarle a Sergio?

`fm.pregunta_a`
¿Qué le digo?

`fm.pregunta_b`
¿Se escucha bien la radio hasta la ruta?

`fm.respuesta_a`
Que pase por los recibos.
Y que el sábado el partido va a las cuatro, cambiamos el horario.

`fm.respuesta_b`
Hasta la curva, sí. Después se mete una de Río Cuarto.
A veces terminás escuchando dos partidos juntos.

`fm.retoma_a`
Si pasa a la tarde, los recibos se los dejo en el buzón.

`fm.retoma_b`
El otro día me llamó uno por la interferencia.

`fm.repregunta_a`
¿Hasta qué hora estás?

`fm.repregunta_b`
¿Desde dónde llamó?

`fm.detalle_a`
A las cinco me voy a buscar al nene. Después queda la música grabada.

`fm.detalle_b`
Desde el teléfono del kiosco de la Elvira.
Me gastó todas las monedas en contarme que allá se escucha bárbaro.

### Tito a la salida del club

`tito.nombre`
Tito

`tito.saludo`
¿Para qué lado queda mi casa, maestro?
No, pará. Ya sé. Me doy vuelta y te digo.

`tito.reencuentro`
No me mires así. La primera fue con la cena.

`tito.pregunta_llamada`
¿Quiere que llame a alguien?

`tito.respuesta_llamada`
A mi señora ni en pedo. A mi cuñado.
Bah, viven al lado. Dejame que se me pase un poco.

`tito.pregunta_espera`
¿Hace mucho que está acá afuera?

`tito.respuesta_espera`
Desde el entretiempo. Mi cuñado se llevó las llaves de casa.
Dijo que volvía en diez minutos.

`tito.retoma_llamada`
La llave la tenía acá. Mirá dónde la vine a guardar.

`tito.pregunta_auto`
¿Y el auto?

`tito.respuesta_auto`
Se lo llevó mi cuñado. Le di la del auto y me quedé con la del candado del club.

`tito.retoma_espera`
¿Qué te decía? Ah, mi cuñado.

`tito.pregunta_cunado`
¿Y no lo llamó?

`tito.respuesta_cunado`
¿De dónde? El teléfono del club tiene candado.
¿Qué sé yo? Acá a esta hora ni el kiosco te abre.

`ciclista.indica_kiosco`
Paré a comprar una soda. Si salgo de vuelta sin tomar nada me va a dar algo.

`conversacion.chau`
Te dejo, nos vemos.

`conversacion.seguir`
Dale, nos vemos.

### En la plaza, cuando uno ya habló con el otro

`abuelo.arquero`
¿Te dijo que atajo yo? Mirá cómo tengo esta rodilla.
Si quiere penales, que me los patee al cuerpo.

`abuelo.otra_pelota`
¿Te contó lo de la pelota? A mí me dijo que la había enganchado en un alambre.

`abuelo.vuelta`
Se acabó. La madre me dijo a las doce y a las doce lo quiere comiendo.

`abuelo.vuelta_tarde`
Como vuelva con barro en las zapatillas, mi hija me hace lavarlas a mí.

`abuelo.vuelta_pregunta`
¿Ya se van?

`abuelo.vuelta_respuesta`
Sí. Él se lleva la pelota y yo las dos camperas. Mirá qué negocio hice.

`abuelo.despedida`
A ver si me dejás mirar un rato. Después me pregunta quién ganó.

`nieto.cinco`
¿Mi abuelo te dijo cinco más? Son cinco goles. Él dice que eran minutos.

`nieto.vuelta`
Ya sé, ya sé. No la estoy picando. La llevo así, mirá.

`nieto.vuelta_pregunta`
¿Y quién ganó al final?

`nieto.vuelta_respuesta`
Boca. Igual en casa mi abuelo va a decir que empatamos.

`nieto.despedida`
Pará, que ahora viene el tiro libre.

### Mandados y vuelta del club

`tito.lluvia`
¿Tenés un diario, maestro? Uno viejo. Para sentarme un rato, que está todo mojado.

`tito.otra_vuelta`
Ah, sos vos. De acá veo la puerta, ¿sabés? Si sale mi cuñado, lo agarro.

`tito.ya_tarde`
Me quedé acá abajo por el agua.
Ahora resulta que llueve más de este lado del alero que afuera.

`tito.otra_cunado`
¿A usted también lo dejaron afuera, como a una vecina?

`tito.otra_respuesta`
No, a mí mi cuñado nomás. Le dije diez minutos y le creí.
¿Qué sé yo? Es de la familia.

`tito.despedida`
¿Me hacés un favor? Si ves salir al de la gorra, chiflame. Ése es mi cuñado.

`tito.demora`
Si ves que miro para allá es por la puerta. Mi cuñado sale y no me ve.

`abuelo.al_paso`
Esperá que me corra un poco. Ahí va. ¿Qué me decías?

`nieto.al_paso`
¡Pará que la piso! Ahora sí.

### Cacho, el de la plaza

> Toma desde que enviudó. De mañana está en la plaza, a la tarde en la garita y a la noche en la puerta del club. Dice cosas que son verdad y nadie le cree. Habla con tonada.

`cacho.nombre`
Cacho

`cacho.saludo_plaza`
¡El porteño! El de la Delia, ¿no? Vení, arrimate, que a vos todavía no te conté nada.

`cacho.saludo_garita`
Acá espero el de las once. Hace como diez años que lo espero, vistes.

`cacho.saludo_club`
Shh. Escuchá. Para el lado de las sierras. ¿No oíste nada?

`cacho.reencuentro`
¿Volviste? Sos el único que vuelve.

`cacho.despedida`
Andá, andá. Después no digas que Cacho no te avisó.

### Corrillos del pueblo

> Charlas entre vecinos que se oyen al pasar, abajo, con el nombre de quien habla. Si Nico se arrima, cambian de tema y lo saludan. Cada corrillo se oye una sola vez.

`corrillo.dicho`
{quien}: {linea}

> Elvira y Aníbal, con la chata parada frente al kiosco.

### Lo que el pueblo sabe

> Preguntas que aparecen en las charlas de siempre cuando Nico ya oyó o ya preguntó algo. Elvira, el cuñado y Aníbal las ofrecen en una charla propia; los de la plaza, al final de la suya.

`elvira.saludo_charla`
Decime, Nico, que tengo la pava en el fuego.

`mecanico.saludo_charla`
Mm. Decí.

### Objetos y lugares de El Tala

`pueblo.radio_antigua`
Mi viejo tenía una igual. Para que agarre la AM había que apoyarle la mano arriba.

`pueblo.remis_detenido`
Con el capot levantado, de vuelta. Ayer me llevó hasta casa en ese auto.

`pueblo.remis_ausente`
Se ve que lo pudo arrancar. Quedó la mancha de aceite en la tierra.

`pueblo.accion_mirar_bici`
Mirar la bici

`pueblo.bici_infantil`
Una bici rodado doce. Todavía le quedaba una ruedita de cada lado.

`pueblo.capilla_cerrada`
Tenía el pasador puesto de adentro.

`pueblo.capilla_a_oscuras`
Me quedé con la mano en la puerta, esperando que abrieran.

`casa.numero`
128

### Don Luis barre la vereda

`don_luis.nombre`
Don Luis

`don_luis.barre_vereda`
Me levanto a las seis, barro, y a las siete pasa el micro y me las trae todas de vuelta.

`don_luis.ruido_de_ruta`
Del otro lado de la ruta le deben estar dando las gracias.

`don_luis.pasa_colectivo`
¿Viste? Ahí tenés. Recién barrí.

`don_luis.nico_pide_permiso`
Permiso, don.

## Estación

### Mate, pava y termo

`mate.sorbo.gusto`
Rico.

`mate.sorbo.punto_justo`
Justo como me gusta.

`mate.sorbo.ruta`
Mate y ruta 8. No pedía mucho más.

`mate.sorbo.frio`
Con este frío era lo único que andaba bien.

`mate.sorbo.volver_a_caja`
Uno más y vuelvo a la caja.

`mate.accion.abrir_canilla`
Abrir la canilla

`mate.accion.prender_anafe`
Prender el anafe

`mate.accion.tacho`
Tacho de basura

`mate.accion.apagar_anafe`
Apagar el anafe

`mate.accion.cebar_pava`
Cebar con la pava

`mate.accion.llenar_pava`
Llenar la pava

`mate.accion.poner_pava_anafe`
Poner la pava en el anafe

`mate.accion.pasar_agua_termo`
Pasar el agua al termo

`mate.accion.cebar`
Cebar

`mate.accion.echar_yerba`
Echar yerba

`mate.accion.poner_bombilla`
Poner la bombilla

`mate.accion.vaciar_yerba`
Vaciar la yerba

`mate.accion.enjuagar_mate`
Enjuagar el mate

`mate.accion.convidar_mate`
Convidar un mate

`mate.accion.acomodar_bombilla`
Acomodar la bombilla

`mate.accion.tomar`
Tomar

`mate.accion.tapar_sacudir`
Tapar y sacudir

`mate.accion.sucio_enjuagalo_pileta`
Sucio  ·  enjuagalo en la pileta

`mate.accion.vacio_echale_yerba`
Vacío  ·  echale yerba

`mate.accion.lavado_tira_yerba`
Lavado  ·  tirá la yerba en el tacho

`mate.accion.sin_bombilla`
Sin bombilla

`mate.accion.sin_agua_cebalo`
Sin agua  ·  cebalo con el termo o la pava

`mate.agua_salia_helada`
El agua salía helada.

`mate.puchos_tickets_yerba`
Puchos, tickets y la yerba de Sergio.

`mate.pava.ya_llena`
Ya estaba llena.

`mate.pava.llena`
Llené la pava.

`mate.pava.llevar_al_anafe`
Llené la pava. Faltaba ponerla en el anafe.

`mate.pava.vacia`
La pava estaba vacía.

`mate.pava.prender_anafe`
Faltaba prender el anafe.

`mate.termo.lleno`
Llené el termo.

`mate.termo.agua_tibia`
Llené el termo. El agua estaba tibia.

`mate.estaba_vacio`
Estaba vacío.

`mate.limpieza.dejar_bombilla`
Golpecito contra el tacho. Dejé la bombilla en la mesada.

`mate.limpieza.cambiar_yerba`
Golpecito contra el tacho. Yerba nueva.

`mate.limpieza.vaciar_antes_de_lavar`
Primero tiraba la yerba en el tacho.

`mate.limpieza.enjuague_completo`
Lo enjuagué. Quedó listo.

`mate.convidar.ruben`
—Gracias, pibe.
Si golpean la chapa, preguntá quién es antes de abrir.

`mate.preparacion.ya_tiene_yerba`
Ya tenía yerba. Primero la tiraba en el tacho.

`mate.preparacion.falta_enjuagar`
Estaba sucio. Lo enjuagaba antes en la pileta.

`mate.preparacion.cantidad_yerba`
Hasta las tres cuartas partes. Ahora tapar y sacudir.  [{tecla_tomar}]

`mate.preparacion.primero_yerba`
Primero la yerba.

`mate.bombilla.ya_colocada`
Ya tenía bombilla.

`mate.bombilla.lista_para_tomar`
La bombilla en su lugar. Ahora sí.  [{tecla_tomar}]  Tomar

`mate.bombilla.lado_bajo`
La clavé del lado bajo. Sin moverla más.

`mate.preparacion.sin_sacudir`
Sin sacudir. Se me iba a tapar.

`mate.bombilla.destapada`
La destapé moviéndola un poquito. Mal hecho, pero salía.

`mate.sorbo.sin_bombilla`
Sin bombilla no se podía tomar.

`mate.sorbo.renovar_yerba`
Está lavado. Había que tirar la yerba en el tacho y armar otro.

`mate.sorbo.falta_cebar`
Estaba vacío. Lo cebaba con el termo o con la pava.

`mate.preparacion.sacudido`
Tapé con la mano, sacudí y lo incliné. La montañita.

`mate.cebada.sin_bombilla`
Le faltaba la bombilla.

`mate.cebada.sin_yerba`
Le faltaba yerba.

`mate.cebada.ya_tiene_agua`
Todavía tenía agua.  [{tecla_tomar}]  Tomar

`mate.cebada.llenar_pava`
La pava estaba vacía. La llenaba en la pileta.

`mate.cebada.llenar_termo`
El termo estaba vacío. Lo llenaba con la pava.

`mate.cebada.agua_hirviendo`
Uh. El agua estaba hirviendo. Quemé la yerba.

`mate.cebada.agua_tibia`
El agua estaba tibia.

`mate.sorbo.bombilla_tapada`
No salía nada. Se había tapado la bombilla.  [{tecla_tomar}]

`mate.sorbo.yerba_quemada`
Amargo. La yerba quemada no se arregla.

`mate.sorbo.tibio`
Tibio. Así no se puede.

`mate.sorbo.primero_amargo`
El primero, amargo. Como siempre.

`mate.sorbo.lavado`
Está lavado.

`mate.sorbo.perdiendo_sabor`
Se estaba lavando.

`mate.convidar.hombre`
—Gracias, maestro.

`mate.convidar.devuelto`
Me lo devolvió lleno. No había tomado. ¿Y la bombilla?

`mate.bombilla.movida`
Moví la bombilla. Se iba a tapar.

`mate.derrame.yerba`
Volcó la yerba por todos lados. Había que enjuagarlo.

`mate.derrame.mate`
Se volcó el mate. Yerba por todos lados.

`mate.pava.seco_al_fuego`
Se secó la pava. Olía a fierro quemado. Había que apagar el anafe.

`mate.pava.vacia_al_fuego`
La pava estaba vacía en el fuego. Había que llenarla en la pileta.

### Sentarse y fumar

`descanso.adentro`
Sentarme atrás del mostrador

`descanso.afuera`
Sentarme a mirar la lluvia

`descanso.levantar`
[Espacio]  Levantarme

`descanso.fumar`
[{tecla_tomar}]  Prender un pucho

`descanso.pitada`
[{tecla_tomar}]  Dar una pitada

`descanso.apagar`
[{tecla_dejar}]  Apagarlo

`descanso.apagado`
Lo apagué en el cenicero.

`descanso.acercate`
Me tenía que arrimar un poco más.

`descanso.manos`
Primero tenía que dejar lo que llevaba.

`descanso.ahora_no`
No me iba a sentar justo ahora.

### El patio, la parra y lo que riega Sergio

`vida.banco.accion`
> Lo verde del playón (estacion_vida.gd): el banco del patio y el sillón de la parra son asientos; el bebedero y la manguera, dos cosas para usar. Sin historia: nada de esto nombra a Camila ni a Julián.
Sentarme abajo del paraíso

`vida.sillon.accion`
Sentarme abajo de la parra

`vida.bebedero.accion`
Tomar agua

`vida.bebedero`
> Nico, la primera vez que toma.
Agua de pozo. Salía fría, con gusto a caño.

`vida.bebedero.otra`
Fría. Con gusto a caño.

`vida.canilla.accion`
Mirar la manguera

`vida.canilla`
La manguera de Sergio. Enrollada siempre para el mismo lado.

### Chiquito y la pelota

`perro.accion.acariciar_perro`
Acariciar al perro

`perro.di_pelota_echo`
Le di la pelota. Se echó a morderla.

`perro.temblaba_no_quiso`
Temblaba. No quiso salir de ahí.

`perro.ni_miro_tenia`
Ni me miró. Tenía los ojos clavados afuera.

`perro.accion.acariciar_chiquito`
Acariciar a Chiquito

`perro.collar`
Estaba empapado. Tenía un collar de cuero gastado con una chapita: CHIQUITO.

`perro.caricia.olio_mano_movio`
Me olió la mano y movió la cola.

`perro.caricia.apoyo_contra_pierna`
Se apoyó contra mi pierna. Pesaba como una bolsa de arena.

`perro.caricia.oreja`
Le rasqué atrás de la oreja. Cerró los ojos.

`perro.caricia.olor`
Olía a perro mojado y a gasoil.

`perro.caricia.lamio`
Me lamió los dedos. Tenía la lengua tibia.

`perro.accion.cucha_perro`
Cucha del perro

`perro.accion.cucha_chiquito`
Cucha de Chiquito

`perro.accion.manta_perro`
Manta del perro

`perro.accion.manta_chiquito`
Manta de Chiquito

`perro.accion.plato_perro`
Plato del perro

`perro.accion.plato_chiquito`
Plato de Chiquito

`perro.mirar.cucha`
Sergio la hizo con los cajones de la verdulería. Cuando llueve, el perro saca la manta y se acuesta afuera.

`perro.mirar.manta`
Una manta de cuadros llena de pelos negros. Estaba tibia todavía.

`perro.mirar.plato`
Un plato abollado con agua de lluvia y dos o tres bolitas de alimento.

`perro.accion.darle_pelota`
Darle la pelota

`perro.acariciar_chiquito`
Acariciar a Chiquito

`perro.acariciar_perro`
Acariciar al perro

### Caja, mostrador y heladeras

`mostrador.accion.cigarrera`
Cigarrera

`mostrador.accion.bandeja_ventanilla`
Bandeja de la ventanilla

`mostrador.accion.cajon_caja`
Cajón de la caja

`mostrador.accion.heladera`
Heladera

`mostrador.marca_grande`
{marca} 1,5 l

`mostrador.accion.devolver_cigarrera`
Devolver a la cigarrera

`mostrador.accion.abrir_heladera`
Abrir la heladera

`mostrador.accion.devolver_heladera`
Devolver a la heladera

`mostrador.accion.cerrar_heladera`
Cerrar la heladera

`mostrador.accion.dejar_bandeja`
Dejar en la bandeja

`mostrador.accion.guardar_plata_cajon`
Guardar la plata en el cajón

`mostrador.accion.sacar_vuelto`
Sacar el vuelto  ·  $ {pesos}

`mostrador.accion.cerrar_cajon`
Cerrar el cajón

`mostrador.accion.abrir_cajon`
Abrir el cajón

`mostrador.accion.marcar`
Marcar $ {pesos} y abrir el cajón

`mostrador.ayuda.cajon`
Cajón de la caja  ·  se abre al marcar una venta

### Puertas, surtidores y objetos del shop

`mundo.puerta.entrada`
Entrada

`mundo.puerta.servicio`
Servicio

`mundo.puerta.bano`
Baño

`mundo.accion.mirar_ventanilla`
Mirar por la ventanilla

`mundo.puerta.abrir`
Abrir · {puerta}

`mundo.puerta.paso_atras`
Da un paso atrás para cerrar.

`mundo.puerta.cerrar`
Cerrar · {puerta}

`mundo.accion.cerrar_canilla`
Cerrar la canilla

`mundo.accion.escuchar_rejilla`
Escuchar por la rejilla

`mundo.accion.revisar_caja`
Revisar la caja

`mundo.accion.leer_ticket`
Leer el ticket

`mundo.accion.mirar_monitor`
Mirar el monitor

`mundo.accion.levantar_tubo`
Levantar el tubo

`mundo.accion.preparar_cafe`
Preparar café

`mundo.accion.revisar_surtidor`
Revisar surtidor {n}

`mundo.accion.mirar_renault`
Mirar el Renault

`mundo.accion.leer_cartel_ruta`
Leer cartel de la ruta

`mundo.caja.treinta_super`
Treinta pesos de súper. Quedó anotado en la cuenta del taller.

`mundo.ticket.pie`
Tel. del shop   42-1148

`mundo.ticket.titulo`
YPN    /    Duplicado  000842

`mundo.ticket.cuerpo`
RUTA NACIONAL 8     ·     KM 662
14 NOV 2006                       {hora}

Surtidor 2    /    Súper          15,88 L
Patente                           BXR 406

Cuenta corriente            $ 30,00

{pie}

`mundo.monitor.camara_01_playon`
Cámara 02    /    Playón

`mundo.monitor.desde_aca_veia`
Desde acá se veía el surtidor dos.

`mundo.auto.renault_9_blanco`
Un Renault 9 blanco. BXR 406.

`mundo.radio.apague_radio`
Apagué la radio.

`mundo.cafe.numeros`
una,dos,tres,cuatro,cinco,seis

`mundo.cafe.casi_horas`
casi {n} horas

`mundo.cafe.mas_horas`
más de {n} horas

`mundo.cafe.mas_hora`
más de {n} hora

`mundo.cafe.doble`
Me hice un café doble. Faltaban {resto} para el relevo.

`mundo.lavabo.cerre_bien_fin`
La cerré bien. Por fin dejó de gotear.

`mundo.rejilla.desde_bano_escuchaba`
Desde el baño se escuchaba hasta la radio del shop.

`mundo.ventana.despues_dos_atendiamos`
Después de las dos atendíamos por la ventanilla.

`mundo.ruta.kilometro`
Ruta 8, kilómetro 662. A esta hora pasaban más camiones que autos.

`mundo.surtidor1.este_no_habia`
Este no se había usado en toda la noche.

`mundo.surtidor1.carga_super`
Súper  ·  15,88 litros  ·  $ 30,00

### Muebles y objetos interactivos

`utileria.gondola.accion`
Mirar la góndola

`utileria.gondola`
Papas, galletitas y puré en caja, todo con la etiqueta para adelante. Sergio es un obsesivo.

`utileria.freezer.accion`
Abrir el freezer

`utileria.freezer`
Palitos de agua y dos potes con escarcha de otra temporada. Lo cerré antes de que se escapara el frío.

`utileria.arbolitos.accion`
Oler los arbolitos

`utileria.arbolitos`
Pino, vainilla y uno que dice «auto nuevo». Los tres olían igual.

`utileria.golosinas.accion`
Mirar las golosinas

`utileria.golosinas`
Pastillas, obleas y chicles sueltos. Sergio cuenta las tiras al final del turno: mejor no tocar.

`utileria.vidriera.accion`
Mirar por la vidriera

`utileria.vidriera.adentro`
> Desde adentro.
Del otro lado del vidrio, la lluvia y el playón vacío. Y mi reflejo, encima de todo.

`utileria.vidriera.afuera`
> Desde la vereda.
Adentro, las góndolas y la caja, todo prendido para nadie.

`utileria.cajas.accion`
Revisar las cajas

`utileria.cajas`
Aceite YPN, de a doce. Sergio dijo que no se tocan hasta que venga el pedido del jueves.

`utileria.extintor.accion`
Revisar el matafuego

`utileria.extintor`
Cargado hasta marzo de 2007, con la aguja en verde. Ojalá nunca tuviera que leer las instrucciones.

`utileria.botiquin.accion`
Abrir el botiquín

`utileria.botiquin`
Curitas, gasa, una venda y una tira de aspirinas vencida en el 2004.

`utileria.telefono.accion`
Levantar el tubo

`utileria.telefono`
> El teléfono público de la estación, afuera, en la pared del costado.
Tenía tono. Monedas no tenía, y a esa hora tampoco a quién llamar.

`utileria.telefono.otra`
> Las veces siguientes.
El tono seguía ahí, esperando una moneda. Colgué despacio.

`utileria.luz.prender`
Prender la luz

`utileria.luz.apagar`
Apagar la luz

`utileria.luz_bano.apagada`
> La primera vez que apaga la luz del baño.
A oscuras, el baño se oía más grande. Me quedé con la mano en la tecla.

`utileria.luz_deposito.apagada`
> La primera vez que apaga la luz del depósito.
Quedó la luz del shop entrando por el vano. Las cajas parecían más altas.

`utileria.lavabo.accion.abrir`
Abrir la canilla

`utileria.lavabo.agua`
> La primera vez que abre la canilla del baño.
Agua helada, de pozo. Me mojé la cara y me despabilé un poco.

`utileria.inodoro.accion`
Tirar la cadena

`utileria.inodoro`
Funcionaba. Tardaba en cargar, como todo acá.

`utileria.inodoro.cargando`
La mochila todavía se estaba llenando.

`utileria.portarrollo.accion`
Sacar papel

`utileria.portarrollo`
Quedaba medio rollo. Hasta el cambio de turno alcanzaba, si nadie se ponía creativo.

`utileria.cartel_bano.accion`
Leer el cartel

`utileria.cartel_bano`
«No tirar papeles en el inodoro». Alguien había tirado igual.

`utileria.cajon.accion`
Abrir el cajón

`utileria.cajon.vales`
Bolsitas de nailon, un talonario de vales y gomitas para los billetes.

`utileria.cajon.facturas`
Facturas de la distribuidora atadas con un elástico. Nada que me tocara a mí.

`utileria.cajon.pilas`
Pilas de dudosa carga, un destornillador y una linterna sin foco.

`utileria.cajon.biromes`
Un paraguas roto y tres biromes. Ninguna escribía.

`utileria.cajon.vacio`
Vacío. Olía a nafta y a cigarrillo.

`utileria.cajon.llave`
Cerrado con llave. La llave la tiene Sergio.

`utileria.cafe.ya_servido`
> El café de la máquina: sale en un vasito que se agarra y se toma con R.
Ya tenía un café servido. Primero ese.

`utileria.cafe.accion.tomar`
Tomar el café

`utileria.cafe.sorbo`
Quemaba. Café de máquina, del que deja gusto a vaso.

`utileria.cafe.vacio`
Se terminó. Quedó el vasito vacío.

`utileria.cafe.accion.tirar`
Tirar el vasito

`utileria.gom_radio.accion`
Prender la radio de Tito

`utileria.gom_radio`
Ni un ruido. Tito le saca las pilas para que no se las lleven.

`utileria.gom_mate.accion`
Mirar el mate de Tito

`utileria.gom_mate`
La yerba lavada desde la tarde y la bombilla torcida. El mate de otro no se toca.

`utileria.gom_velador.accion`
Apagar el velador

`utileria.gom_velador`
Lo apagué y lo volví a prender. Tito lo deja así para que se vea que hay alguien.

`utileria.gom_batea.accion`
Mirar la batea

`utileria.gom_batea`
Agua negra de buscar pinchaduras. No pensaba meter la mano.

`utileria.gom_herramientas.accion`
Mirar las herramientas

`utileria.gom_herramientas`
Cada llave colgada en su silueta pintada. Si faltaba una, Tito se iba a dar cuenta.

`utileria.gom_pizarra.accion`
Leer la pizarra

`utileria.gom_pizarra`
Precios escritos con tiza, tachados y vueltos a escribir. El último cambio era de esa semana.

`utileria.camioneta.accion`
Mirar la F-100

`utileria.camioneta`
Una F-100 gris, barrosa hasta las manijas. No era mía y no pensaba tocarla.

`utileria.casa.accion`
> Las puertas del Paraje El Tala: se golpean, nadie abre.
Golpear la puerta

`utileria.casa.primera`
Golpeé dos veces. Nadie. A esa hora en El Tala dormían todos.

`utileria.casa.segunda`
Golpeé otra vez. Un perro ladró del fondo y nada más.

`utileria.casa.otra`
No iba a insistir. No a esa hora.

`utileria.capilla.accion`
Golpear la puerta de la capilla

`utileria.capilla`
Cerrada con candado. Del otro lado, ni un ruido.

`utileria.almacen.accion`
Golpear la persiana

`utileria.almacen`
Del otro lado golpearon dos veces. «¡Por la ventanita, querido!»

### Objetos que se pueden levantar

`objeto.paquete_yerba`
paquete de yerba

`objeto.billete`
billete de $ {pesos}

`objeto.vuelto`
vuelto de $ {pesos}

`objeto.agarrar`
Agarrar  {cosa}

`objeto.cuaderno_turnos`
cuaderno de turnos

`objeto.vino_termidol_caja`
vino Termidol en caja

`objeto.botella_de`
botella de {marca}

`objeto.bidon_aceite_elaion`
bidón de aceite Elaión

`objeto.cajon_envases`
cajón de envases

`objeto.rollo_papel`
rollo de papel

`objeto.envase_vidrio`
envase de vidrio

`objeto.lata_vacia`
lata vacía

`objeto.botella_agua_villa`
botella de agua Villa del Norte

`objeto.jabon`
jabón

`objeto.romper.sergio_1`
—¿Qué hacés, nene? Eso lo pago yo.

`objeto.romper.sergio_2`
—Pibe, dejá de romper las cosas.

`objeto.romper.sergio_3`
—Tranqui con la mercadería.

`objeto.pelota_tenis`
pelota de tenis

`objeto.bolsa_basura`
bolsa de basura

`objeto.caja`
caja de reposición

`objeto.rollo_toallas`
rollo de toallas

`objeto.vaso_cafe`
vasito de café

`objeto.jabon_liquido`
jabón líquido

`tareas.ayuda.manos_libres`
primero soltá lo que tenés en la mano

`objeto.caja_vacia`
caja vacía

### Manos, tragos y el facón del padre

`manos.accion.trago`
> [{tecla_tomar}] con una botella o una lata en la mano (manos.gd).
Tomar un trago

`manos.trago.birra`
Tibia. Después la pago.

`manos.trago.agua`
Agua de góndola. Después la anoto.

`manos.trago.gaseosa`
Dulce de más para esta hora. Después la anoto.

`facon.accion.abrir_caja`
> La caja de reposición con la cinta entera y el facón en el cinto.
Abrir la caja con el facón

`facon.caja_abierta`
Un tajo y la cinta se abrió. Mi viejo abría así las cajas de repuestos, sin mirar.

`facon.sergio_guarda_eso`
> Sergio, si Nico saca el facón en el shop con él cerca.
Guardá eso, ¿querés?

### Radio y sintonías

`radio.accion.prender_radio`
Prender la radio

`radio.sin_estacion`
Nada, puro ruido entre dos estaciones.

`radio.estacion.ruta`
> AM 740
Radio Ruta

`radio.estacion.movida`
> FM 89.5
La Movida

`radio.estacion.sin_frenos`
> FM 94.1
Sin Frenos

`radio.estacion.pampa`
> FM 97.3
Pampa Adentro

`radio.estacion.arrabal`
> FM 102.7
Arrabal

`radio.accion.apagar_radio`
Apagar la radio

`radio.prender_radio`
Prender la radio

`radio.accion.volumen`
{accion}    [Rueda o {tecla_girar}]  Volumen {volumen} %

`radio.accion.dial`
Cambiar de estación    [Rueda o {tecla_girar}]  Sintonizar    {estacion}

### Gomería El Cruce

`gomeria.accion.levantar_persiana`
Levantar la persiana

`gomeria.accion.bajar_persiana`
Bajar la persiana

`gomeria.accion.leer_libro_trabajos`
Leer el libro de trabajos

`gomeria.accion.mirar_almanaque`
Mirar el almanaque

`gomeria.accion.hacer_girar_rueda`
Hacer girar la rueda

`gomeria.accion.probar_compresor`
Probar el compresor

`gomeria.accion.prender_tubo`
Prender el tubo

`gomeria.accion.apagar_tubo`
Apagar el tubo

`gomeria.accion.volver_leer_libro`
Volver a leer el libro de trabajos

`gomeria.persiana_abajo`
Mejor me corro antes de bajarla.

`gomeria.persiana_algo_abajo`
Había algo abajo de la persiana. Así no bajaba.

`gomeria.libro.titulo`
Gomería El Cruce    /    Libro de trabajos

`gomeria.sabado_11_mendez`
Sábado 11  —  Méndez, acoplado. Dos recapadas. Debe $ 40.

Domingo 12  —  Cerrado.

Lunes 13  —  Chata de Aníbal, parche goma trasera. $ 8.

Martes 14  —

`gomeria.arranco_golpe_corto`
Arrancó con un golpe y cortó solo. Tenía presión de sobra.

`gomeria.13_estaba_marcado`
El 13 estaba marcado en birome. Al lado decía «Aníbal, debe».

`gomeria.giro_rato_largo`
Giró un rato largo. Tito la tenía bien aceitada.

### Ruidos y sobresaltos

`inquietud.patente`
> Patente de la F-100 gris (cartel 3D, adelante y atrás).
UGR 471

### Reacciones al acercarse o mirar fijo

`relevo.reaccion.cerca`
> Sergio, si Nico se le viene encima
—Epa, pibe. Dame un poco de aire.

`relevo.reaccion.mirada`
> Sergio, si Nico se le queda mirando
—¿Qué pasa? ¿Me quedó yerba en los dientes?

`camionero.reaccion.cerca`
> el camionero, si Nico se le viene encima
—Pará, que no te corro.

`camionero.reaccion.mirada`
> el camionero, si Nico se le queda mirando
—¿Me conocés de algún lado?

### Preparar el shop

`lista.orden`
Nico, antes de que caiga gente

`lista.basura`
Sacar la basura y cambiar las bolsas

`lista.trapear`
Trapear el shop

`lista.reponer`
Reponer las dos góndolas y la heladera

`lista.tanques`
Medir los tanques y anotar en la planilla

`lista.papel.nico`
Nico:

`lista.papel.despues`
Después:

`lista.papel.firma`
—S.

`lista.corto.basura`
Basura

`lista.corto.trapear`
Trapear

`lista.corto.tanques`
Tanques

`lista.avance.basura`
bolsas {bolsas}/3, nuevas {nuevas}/3

`lista.avance.trapear`
{limpias}/{total} manchas

`lista.avance.tanques`
medidos {medidos}/2, anotados {anotados}/2

`lista.nota_ojo`
Contenedor al frente, junto al baño. Pileta atrás del mostrador.

`lista.nota_cierre`
A las dos, atendé por ventanilla.  —S.

`lista.anotado_tanque`
{tanque} {nivel} m

`lista.anotado_mano`
Anotado en la mano:  {notas}

`lista.titulo`
Lista de Sergio   /   {hora}

`tareas.tanque.super`
súper

`tareas.listo.basura`
Basura lista. Me quedó olor a contenedor en las manos.

`tareas.listo.trapear`
El piso quedó brillando. Por un rato, por lo menos.

`tareas.listo.reponer`
Góndola y heladera completas. Sergio igual iba a contar los paquetes.

`tareas.listo.tanques`
Planilla de tanques completa.

`tareas.accion.lista_sergio`
Lista de Sergio

`tareas.accion.planilla_tanques`
Planilla de tanques

`tareas.accion.tacho_basura`
Tacho de basura

`tareas.accion.contenedor`
Contenedor

`tareas.accion.mancha_barro`
Mancha de barro

`tareas.accion.estante_vacio`
Estante vacío

`tareas.accion.hueco_vacio`
Hueco vacío

`tareas.accion.boca_tanque`
Boca del tanque de {tanque}

`tareas.accion.reponer`
Reponer

`tareas.accion.sacar_bolsa`
Sacar la bolsa

`tareas.accion.poner_bolsa_nueva`
Poner una bolsa nueva

`tareas.accion.leer_lista_sergio`
Leer la lista de Sergio

`tareas.accion.cerrar_tapa`
Cerrar la tapa

`tareas.accion.abrir_tapa`
Abrir la tapa

`tareas.accion.anotar_planilla`
Anotar en la planilla

`tareas.accion.tirar_bolsa`
Tirar la bolsa

`tareas.accion.llenar_balde`
Llenar el balde

`tareas.accion.mojar_trapeador`
Mojar el trapeador

`tareas.accion.medir_tanque`
Medir el tanque

`tareas.ayuda.trapeador_deposito`
con el trapeador del depósito

`tareas.ayuda.caja_en_deposito`
Buscá la caja de reposición en el depósito

`tareas.ayuda.midiendo`
Midiendo…

`tareas.ayuda.medidores_playon`
los medidores están en el playón, junto al baño

`tareas.ayuda.tacho_basura_primero`
Tacho de basura  ·  primero tirá esta bolsa

`tareas.ayuda.tacho_sin_bolsa`
Tacho de basura  ·  primero poné una bolsa nueva

`tareas.accion.trapear`
Trapear

`tareas.ayuda.piso_limpio`
Piso limpio

`tareas.ayuda.seco_mojalo_balde`
Seco: mojalo en el balde

`tareas.ayuda.balde_vacio_llenalo`
Balde vacío: llenalo en la pileta de atrás del mostrador

`tareas.ayuda.queda_1_mancha`
queda 1 mancha

`tareas.ayuda.quedan_manchas`
quedan {n} manchas

`tareas.ayuda.trapeando`
Trapeando

`tareas.ayuda.mantene_trapear`
Mantené clic para trapear

`tareas.ayuda.trapeador_mojado`
Trapeador mojado

`tareas.lectura_medidor`
{tanque} · {nivel} m. Falta pasarlo a la planilla azul del depósito.

`tareas.trapeador_estaba_seco`
El trapeador estaba seco. Tenía que mojarlo en el balde.

`tareas.primero_tenia_llenar`
Primero tenía que llenar el balde en la pileta de atrás del mostrador.

`tareas.accion.espejo`
Espejo

`tareas.susto.gato`
Un gato. Me hizo saltar como un pibe.

`tareas.susto.tapa`
El viento me cerró la tapa en la cara.

`tareas.accion.espejo_empanado`
Espejo empañado

`tareas.accion.mirarse_espejo`
Mirarse al espejo

`tareas.accion.mirar_espejo_empanado`
Mirar el espejo empañado

`tareas.espejo.limpio`
Treinta años y cara de cuarenta. Iba a tener esta cara hasta las seis.

`tareas.espejo.empanado`
En el vapor había una pasada de mano. A la altura de una cara.

`tareas.ayuda.reposicion`
Un clic por estante  ·  {hechos}/3

`tareas.ayuda.heladera`
Falta la heladera, junto a la entrada.

`tareas.ayuda.gondolas`
Fijate entre las dos góndolas.

`tareas.ayuda.ultimo`
Falta un estante en el pasillo del medio.

`relevo.cartel`
MEDICIONES

### El pasajero pide cambio en la ventanilla

`pasajero.saludo`
¿Trabajás ahí? Bárbaro, ahora te pido un favorcito.
Andá, que yo voy despacio.

`pasajero.nico_invita_ventanilla`
Dale, te veo en la ventanilla.

`pasajero.accion_atender`
Atender al muchacho del bolso

`pasajero.pide_monedas`
¿Me cambiás dos pesos por monedas? El de las cinco me hizo bajar la otra vez.
Un peso ochenta hasta el cruce, y no te agarra un billete.

`pasajero.nico_acepta`
A ver… tomá. Contalas, que hay un par de diez.

`pasajero.agradece`
Están bien, están bien.
Las dejo acá, en el bolsillo de adelante. Si no, después me vuelvo loco.

`pasajero.nico_rechaza`
Me mataste. ¿Probaste en lo de Elvira?

`pasajero.sin_cambio`
Recién vengo de ahí. Me quiso encajar veinte centavos de caramelos.
Bueno, gracias igual.

`pasajero.despedida`
Suerte, che.

`pasajero.espera_micro`
Ahí viene el micro, ¿no? Ah, no, es un camión.

`pasajero.nico_tranquiliza`
Se lo escucha de lejos, quedate tranquilo.

### Carga y cobro

`parabrisas.sacar`
Sacar el secador del balde

`parabrisas.buscar`
Buscar el secador al lado del surtidor

`parabrisas.agarre`
El balde está en la punta del auto, del lado del surtidor.

`parabrisas.uso`
Apuntá a los bichos del parabrisas y mantené el clic o apretá {tecla_usar}.

`parabrisas.vidrio`
Limpiar · {cuantos}/3   [Clic sostenido]

`parabrisas.siguiente`
Pasar el secador · {cuantos}/3

`parabrisas.mano`
Me faltaba una mano libre.

`parabrisas.fin`
Listo. Dejé el secador en el balde.

`venta.billete_cincuenta`
Me había dado cincuenta por los treinta de súper. En el cajón no quedaban billetes de veinte.

`venta.dar_dos_billetes`
Separar dos de diez.

`venta.dar_un_billete`
Sacar uno de diez.

`venta.falta_vuelto`
Treinta y diez, cuarenta. Me faltaban diez.

`venta.completar_vuelto`
Agregar otro de diez.

`venta.impresora_atascada`
La impresora hizo un ruido seco. Por la ranura asomaba una punta del papel, toda arrugada.

`venta.abrir_tapa`
Abrir la tapa y enderezar el rollo.

`venta.apretar_avance`
Apretar de nuevo «Avance».

`venta.rollo_trabado`
Peor. Ahora ni se veía la punta.

### Cierre, tormenta y trancas

> Lo que usan los días de «Ahora no» en la estación: la lista de cierre, la lista de la tormenta del martes, la llave del gancho, las puertas con llave y lo que se trabaja con las manos.

`tareas.accion.lista_cierre`
Lista de cierre

`tareas.accion.leer_lista_cierre`
Leer la lista de cierre

`lista.cierre.titulo`
Lista de cierre

`lista.cierre.orden`
> Encabezado de la hoja al leerla. La escribió Sergio; es la misma los cinco días.
Antes de irte, todos los días

`lista.cierre.papel`
> Encabezado del papel pegado al mostrador.
Cierre:

`lista.cierre.contar`
Contar la caja

`lista.cierre.tubos`
Apagar los tubos del salón

`lista.cierre.bano`
Cerrar el baño con llave

`lista.cierre.candado`
Candado de la puerta de servicio

`lista.cierre.llave`
Llave en el gancho

`lista.cierre.corto.contar`
Contar la caja

`lista.cierre.corto.tubos`
Tubos del salón

`lista.cierre.corto.bano`
Baño con llave

`lista.cierre.corto.candado`
Candado de servicio

`lista.cierre.corto.llave`
Llave al gancho

`lista.cierre.accion_contar`
Contar la caja

`lista.cierre.contada`
> Nico, al contar la caja en el cierre.
Cierra con el rollo de la registradora.

`lista.cierre.completa`
Todo cerrado.

`lista.tormenta.orden`
> Encabezado de la hoja de Sergio el martes, con la tormenta encima.
Nico, antes de que se largue

`lista.tormenta.papel`
Antes de que se largue:

`lista.tormenta.cartel`
Entrar el cartel caballete

`lista.tormenta.balde`
Poner el balde bajo la gotera del pasillo del baño

`lista.tormenta.lona`
Atar la lona de la leña, atrás del depósito

`lista.tormenta.corto.cartel`
Entrar el cartel

`lista.tormenta.corto.balde`
Balde en la gotera

`lista.tormenta.corto.lona`
Atar la lona

`lista.tormenta.completa`
Cartel, balde y lona.

`lista.tormenta.cartel_entrar`
Entrar el cartel

`lista.tormenta.cartel_sacar`
Sacar el cartel a la vereda

`lista.tormenta.gotera`
Gotera

`lista.tormenta.gotera_sin_balde`
Gotea del techo. El balde está en el depósito.

`lista.tormenta.balde_dejar`
Dejar el balde bajo la gotera

`lista.tormenta.lona_mirar`
Leña

`lista.tormenta.lona_atar`
Atar la lona

`lista.tormenta.lona_atada`
Leña de tala, con la lona atada.

`mundo.caballete.pizarra`
> Cartel caballete de la vereda, escrito a mano.
HAY LEÑA
HIELO · CAFÉ

`mundo.puerta.deposito`
Depósito

`mundo.puerta.con_llave`
{puerta}: con llave.

`mundo.puerta.bano_con_llave`
Con llave. La llave está en el gancho, atrás de la caja.

`mundo.puerta.servicio_con_candado`
Tiene el pasador corrido y el candado puesto.

`mundo.vidrio_bajo.accion`
Mirar el vidrio roto

`mundo.vidrio_bajo`
> Nico, mirando el paño roto de la puerta del frente.
El paño de abajo, entero en el piso.

`mundo.tranca.bano_cerrar`
Cerrar el baño con llave

`mundo.tranca.bano_abrir`
Abrir el baño con la llave

`mundo.tranca.deposito_abrir`
Abrir la cerradura

`mundo.tranca.deposito_sin_llave`
Cerradura del depósito

`mundo.tranca.falta_llave`
Con llave. La llave está en el gancho.

`mundo.tranca.candado_poner`
Correr el pasador y poner el candado

`mundo.tranca.candado_abrir`
Sacar el candado y correr el pasador

`mundo.gancho.agarrar`
Agarrar la llave

`mundo.gancho.colgar`
Colgar la llave

`mundo.gancho.tabla`
> Nico, la primera vez que la saca del gancho.
La del baño y la del depósito, atadas a una tabla. No entra en ningún bolsillo.

`mundo.pilas.accion`
Agarrar pilas

`mundo.pilas`
Pilas grandes. Si me llevo, las anoto.

`mundo.armario.abrir`
Abrir el armario

`mundo.armario.cerrar`
Cerrar el armario

`mundo.volante.leer`
Leer el volante

`mundo.armario.cinta`
> Cinta de papel en la puerta del tercer armario, tachada con birome.
RUBÉN

`utileria.luz_shop.apagada`
> Nico, la primera vez que apaga los tubos del salón.
Quedan las heladeras y lo que entra de la marquesina.

### Lo de Nico: el armario, la mochila y el auto

> La mochila bordó es la de ella. Nico no dice de quién es: dice «Ahora no».

`cosas.mochila.accion`
Abrir la mochila

`cosas.mochila.cerrar`
Cerrar la mochila

`cosas.mochila.cerrada`
> Nico, con la mano en el cierre de la mochila, cualquier día que no sea el jueves a la noche. No es «Ahora no»: esa frase es sólo de la fila de Cami y de la casilla.
La dejo cerrada.

`cosas.celular_cami.nombre`
celular rojo

`cosas.celular_cami.pantalla`
> La pantalla de afuera del teléfono con tapa, mientras suena la alarma.
Alarma 22:50

`cosas.pala.nombre`
pala

`cosas.baul.abrir`
Abrir el baúl

`cosas.baul.cerrar`
Cerrar el baúl

`cosas.baul.guardar_pala`
Guardar la pala

`cosas.auto.subir`
Subir al auto

`cosas.auto.turno`
> Nico, si prueba la puerta del auto antes del cierre.
Todavía es mi turno.

`cosas.auto.falta_cerrar`
> Nico, con la lista de cierre a medio hacer.
Primero, la lista de cierre.

`cosas.auto.tajeado`
> Nico, con las cuatro cubiertas tajeadas. No dice quién.
Así no llega ni a la banquina.

## Entorno

### Pampa Adentro · avisos al aire

`radio.pampa.manana`
FM 97.3 · «El domingo, en cancha del club. Y los chicos de quinta lleven el documento, por favor.»

`radio.pampa.mediodia`
FM 97.3 · «Va una chacarera. La pidió Elvira, que nos escucha desde el kiosco.»

`radio.pampa.tarde`
FM 97.3 · «Hasta las seis recibimos avisos. Déjenme un teléfono, si no, ¿cómo les van a contestar?»

`radio.pampa.avisos`
FM 97.3 · «Se perdió un manojo de llaves. Tiene un destapador de Kilmes. Si aparece, arrímenlo a la radio.»

`radio.pampa.noche`
FM 97.3 · «Un saludo a los que siguen en la ruta. Nosotros dejamos la música hasta el primer micro.»

`radio.pampa.alba`
FM 97.3 · «Buen día, El Tala. Enseguida, la entrada de hacienda en Liniers.»

### La ruta

> Después de editar carteles pintados, regenerá el atlas con `python3 herramientas/carteles.py`.

`campo.miel`
MIEL   ·   LOS TALAS

`campo.picada`
PICADAS DON ROQUE

`campo.fm`
97.3   FM   PAMPA ADENTRO

`campo.leer_miel`
Leer la hoja de pedidos

`campo.leer_picada`
Mirar los precios

`campo.leer_fm`
Leer los avisos de la radio

`campo.pedidos`
Elvira — dos de medio. Pagó.
Sergio, YPN — uno grande. Debe el frasco.

A los de la cooperativa no les den más a cuenta. Dejaron un teléfono que es de una escuela.

`campo.menu`
Salame de la colonia, queso, aceitunas y pan casero.
Para dos, $ 8. Para cuatro, $ 14.

Las tablas se devuelven. Me faltan tres del baile del sábado.

`campo.avisos`
Pampa Adentro · FM 97.3

El domingo se juega en cancha del club. Llevar documento.
Se perdió un manojo de llaves con un destapador de Kilmes.

Para salir en los avisos de las seis, dejar nombre y teléfono. No se leen más mensajes sin firma.

`afueras.borde_ruta`
> Lo que dice Nico al llegar a las puntas de la ruta.
¿Adónde voy a esta hora? Dejé la caja sola.

`afueras.bocina`
> Cuando un auto o el camión lo encuentran parado en el asfalto.
Me tocaron bocina. Estaba parado en el medio de la ruta.

`afueras.roce`
> Si Nico se tira contra el camión más cerca de lo que alcanza a esquivar.
El aire del acoplado me empujó a la banquina. Lo tuve a un palmo.

`afueras.cartel.obras`
> Placa amarilla de Vialidad junto a los caballetes de las dos puntas.
OBRAS EN LA
BANQUINA

`afueras.cartel.obras_pie`
DESVÍO A 300 m

`afueras.cartel.velocidad_80`
> Discos de velocidad máxima, uno en cada mano.
80

`afueras.cartel.velocidad_60`
60

`afueras.cartel.destinos`
> Placa de destinos sobre la banquina norte, hacia el oeste.
ACHIRAS 21
V. MERCEDES 118
SAN LUIS 213

`afueras.cartel.cola_coca`
> Los dos cartelones del campo, de cara a la ruta. Están apagados hace años.
Cola-Coca

`afueras.cartel.cola_coca_bajada`
Destapá la noche

`afueras.cartel.semillas`
SEMILLAS EL CARANCHO

`afueras.cartel.semillas_bajada`
Rinde más, aunque no llueva

`afueras.cartel.aguante`
> Garita del colectivo: pintadas en la pared del fondo y el horario pegado con cinta.
AGUANTE EL TALA

`afueras.cartel.sergio_89`
SERGIO 89

`afueras.cartel.pareja_2004`
Caro y Lucas
2004

`afueras.cartel.la_t`
> Pintada en la garita: Talleres de Córdoba.
VAMOS LA T

`afueras.cartel.veloz`
EL VELOZ DEL SUD

`afueras.cartel.veloz_horario`
Línea 8
Último 23:40

### El campo

`afueras.borde_campo`
El alambrado del fondo. Del otro lado empiezan las lomas.

`afueras.borde`
Más allá no había nada. Mejor no alejarme de la estación.

`afueras.cartel.molino`
> Chapa del fabricante en la cola del molino.
R. SOSA

`afueras.cartel.molino_pie`
MOLINOS · SAMPACHO

`afueras.cartel.se_vende`
> Chapa pintada sobre el alambrado, al lado del playón.
SE VENDE CAMPO
50 HAS · DUEÑO DIRECTO
0358-15-5

`afueras.campo.accion`
Leer el cartel

`afueras.campo`
«Se vende campo. 50 hectáreas. Dueño directo». El teléfono estaba borrado por el sol.

### Paraje El Tala

`afueras.cartel.pueblo`
> Placa verde de la entrada, sobre la ruta.
PARAJE EL TALA

`afueras.cartel.pueblo_pie`
Pob. 614 hab.

`afueras.pueblo.accion`
Leer el cartel

`afueras.pueblo`
Paraje El Tala, seiscientos catorce habitantes. A esa hora parecían menos.

`afueras.cartel.loteo`
LOTEO EL TALA
Lotes de 10 x 30
Financiación en 36 cuotas

`afueras.lotes.accion`
Leer el cartel

`afueras.lotes`
«Loteo El Tala. Lotes de 10 x 30, en 36 cuotas». Nunca vi a nadie construir nada.

`afueras.cartel.basura`
PROHIBIDO ARROJAR
BASURA · MULTA

`afueras.cartel.basura_pie`
Municipalidad

`afueras.basura.accion`
Leer el cartel

`afueras.basura`
«Prohibido arrojar basura. Multa». Al pie del cartel había bolsas, un televisor y dos cubiertas.

`afueras.cartel.bienvenidos`
> Pintado a mano a la entrada del camino de tierra.
BIENVENIDOS A EL TALA

`afueras.cartel.fiesta`
Fiesta del Tala · Enero

`afueras.cartel.almacen`
ALMACÉN Y DESPENSA LOS PRIMOS

`afueras.cartel.afiche_anio`
2007

`afueras.cartel.afiche`
¡RAMÍREZ
VUELVE!

`afueras.cartel.afiche_lista`
Frente Vecinal del Tala · Lista 503

`afueras.cartel.remis`
REMÍS

`afueras.cartel.remises`
REMISES EL TALA
24 HS · 42-0570

`afueras.cartel.club`
CLUB SOCIAL Y DEPORTIVO KM 662

`afueras.cartel.capilla`
> Cartón en la puerta de la capilla, escrito con fibrón.
Capilla Ntra. Sra.
del Camino

`afueras.cartel.misa`
Misa: domingos 10 hs
(cuando viene el padre)

`afueras.cartel.fin_asfalto`
FIN DEL ASFALTO

`afueras.asfalto.accion`
Leer el cartel

`afueras.asfalto`
Fin del asfalto. Lo habían prometido hasta la plaza; llegó hasta el cartel.

`afueras.cartel.propiedad_privada`
PROPIEDAD PRIVADA

`afueras.cartel.frente_tala`
> Poste de tablas frente a la estación, del otro lado de la ruta. Cada uno pintó la suya.
EL TALA

`afueras.cartel.frente_tala_pie`
Pueblo a 200 m

`afueras.cartel.frente_kiosco`
KIOSCO ELVIRA

`afueras.cartel.frente_kiosco_pie`
Cigarrillos · Golosinas · Carga virtual

`afueras.cartel.frente_miel`
MIEL PURA DE MONTE

`afueras.cartel.frente_miel_pie`
Los Talas · Polen · Propóleo

`afueras.cartel.frente_picadas`
PICADAS · SALAME · QUESO

`afueras.cartel.frente_picadas_pie`
Don Roque · Tablas de algarrobo

`afueras.frente.accion`
Leer los carteles

`afueras.frente`
El Tala, el kiosco de Elvira, la miel, las picadas de Don Roque. Cada uno pintó su tabla y la clavó en el mismo poste. La flecha del kiosco apuntaba un poco para el campo.

`afueras.cartel.granja`
> Tablas pintadas en el alambrado de la granja, sobre el camino de tierra.
GRANJA

`afueras.cartel.granja_pie`
Huevos de campo · Pollos
Lechones a pedido

`afueras.granja.accion`
Leer el cartel

`afueras.granja`
«Granja. Huevos de campo, pollos, lechones a pedido». Abajo, una lata con la tapa atada con alambre y la plata adentro. Nadie la cuidaba.

`afueras.cartel.tablas`
> Cartón en el caballete de las tablas, al lado del puesto de picadas.
TABLAS DE ALGARROBO

`afueras.cartel.tablas_precio`
Chica $ 12 · Grande $ 20

`afueras.tablas.accion`
Mirar las tablas

`afueras.tablas`
Tablas de algarrobo para la picada, con el agujero para colgarlas. Una tenía quemado a fuego «Recuerdo de El Tala». No sé quién se lleva un recuerdo de acá.

`afueras.campanario.accion`
Mirar el campanario

`afueras.campanario`
La puertita del campanario tenía candado. La soga de la campana bajaba por adentro; alguien le había hecho un nudo alto para que no la tocaran los chicos.

`afueras.borde_pueblo`
Hasta acá llegué. Tengo que volver a la estación.

### La laguna

> Al sur del pueblo, pasando la tranquera de Los Talas (juego/laguna.gd). Pesca opcional: caña de la casilla, carnada cortada con el facón, el cajón de la punta del muelle.

`afueras.borde_laguna`
> Al llegar al último alambrado lejos de la tranquera.
El último alambrado. Por la tranquera de Los Talas se baja a la laguna.

`laguna.llegar`
La laguna de El Tala. De chico me parecía más grande.

`laguna.orilla`
Barro y juncos. No me iba a meter con las zapatillas.

`laguna.pista_casilla`
> Si da vueltas por la orilla sin acercarse a la casilla.
En la casilla de chapa los pescadores dejan una caña para el que venga.

`laguna.cana.accion`
Agarrar la caña

`laguna.cana.colgar`
Colgar la caña

`laguna.cana.tomada`
Una caña de bambú con un reel que había visto tiempos mejores. Faltaba la carnada.

`laguna.cana.devuelta`
La dejé en los clavos.

`laguna.cana.se_queda`
> Si se aleja de la laguna con la caña.
La caña es de la casilla. La colgué antes de irme.

`laguna.carnada.accion`
Mirar el tarro

`laguna.carnada.cortar`
> Con el facón en el cinto.
Cortar carnada

`laguna.carnada.sin_filo`
> Sin el facón.
Mojarras en salmuera, enteras. Sin algo para cortarlas no me servían.

`laguna.carnada.cortada`
Tres pedazos de mojarra. El facón de papá debe haber cortado más carnada que otra cosa.

`laguna.carnada.otra`
Corté tres pedazos más.

`laguna.carnada.ya`
Ya tenía carnada cortada.

`laguna.sentarse`
Sentarse en el cajón

`laguna.de_pie`
Desde el cajón de la punta se tira mejor.

`laguna.sin_cana`
> Sentado en el muelle sin la caña.
Lindo lugar para sentarse. Para pescar me faltaba la caña de la casilla.

`laguna.sin_carnada`
El anzuelo pelado. La carnada estaba en el tarro de la casilla.

`laguna.mirar_agua`
Mirar el agua

`laguna.tirar`
Tirar la línea

`laguna.esperar`
Ahora se espera. Cuando la boya se hunde, se recoge.

`laguna.recoger`
Recoger

`laguna.recoger_pique`
Recoger ahora

`laguna.temprano`
Recogí antes de tiempo. La carnada seguía en el anzuelo.

`laguna.comida`
> Picó y no recogió a tiempo.
Tarde. Se comió la carnada y se fue.

`laguna.comida_vacio`
El anzuelo volvió pelado. Así no iba a sacar nada.

`laguna.levantado`
Recogí la línea antes de pararme.

`laguna.pez.mojarra`
Una mojarra del largo de un dedo. La devolví.

`laguna.pez.dientudo`
Un dientudo. Flaco, todo espinas. Al agua.

`laguna.pez.bagre`
Un bagre. Lo solté con cuidado: pinchan.

`laguna.pez.rama`
Una rama podrida. La pesca del día.

`laguna.pez.bolsa`
Una bolsa de supermercado llena de barro.

`laguna.reposera.accion`
Mirar la reposera

`laguna.reposera.dia`
Una reposera y un farol a querosén. Alguien viene a pescar de noche.

`laguna.reposera.noche`
La reposera vacía y el farol apagado, todavía tibio. El que estaba se había ido hacía un rato.

### Las casas de enfrente

`enfrente.puerta.accion`
Golpear la puerta

`enfrente.puerta_dia`
> Casas del otro lado de la ruta, de día. Contesta una mujer de adentro, con tonada, sin abrir.
Desde adentro, una mujer: «Si es por la luz, ya pagamo', eh». No abrió.

`enfrente.puerta_noche`
> De noche: nadie contesta y la luz de la ventana se apaga.
Golpeé. Adentro se apagó la luz. Nadie preguntó quién era.

`enfrente.rancho_dia`
> Los ranchos de la estancia, de día.
«¡Está abierto, pero no entrés que se escapan los gatos!». No entré.

`enfrente.rancho_noche`
Golpeé. La cortina de la ventana se quedó quieta, demasiado quieta.

`enfrente.puerta_otra`
Ya golpeé. No me van a abrir.

### Hallazgos

`afueras.colillas.accion`
Mirar el pasto aplastado

`afueras.colillas`
Abajo de la chapa, el pasto aplastado en redondo. Colillas de Derbi, secas, una al lado de la otra. Desde ahí se veía el mostrador entero.

`afueras.walkman.accion`
Mirar el walkman

`afueras.walkman`
Un walkman con auriculares de vincha, olvidado en el banco de la garita. Le quedaba pila: un enganchado de cuarteto del lado B, rebobinado con birome.

`afueras.diario.accion`
Leer el diario

`afueras.diario.titulo`
EL REGIONAL    /    Lunes 13 de noviembre de 2006

`afueras.diario`
ANUNCIAN CALOR PARA EL FIN DE SEMANA
Después de las lluvias, el Servicio Meteorológico prevé 34 grados.

RUTA 8: PIDEN BANQUINAS EN EL KM 662
Los vecinos del Paraje El Tala juntan firmas desde marzo.

CLASIFICADOS
Vendo Falcon 81, papeles al día. O permuto.
Se hacen changas. Albañilería, cercos. Preguntar por Ramón.
Remises El Tala, 24 hs. Viajes a la terminal.

Alguien había arrancado la página del horóscopo.

`afueras.pintadas.accion`
Mirar las pintadas

`afueras.pintadas`
«SERGIO 89», con aerosol, abajo de veinte capas de otros nombres. Sergio decía que se había criado por acá.

`afueras.huellas.accion`
Mirar las huellas

`afueras.huellas`
Huellas de tractor en el barro, de hace días. Se metían al campo y salían por la otra tranquera.

`afueras.afiche.accion`
Mirar el afiche

`afueras.afiche`
«2007: ¡RAMÍREZ VUELVE! · Frente Vecinal del Tala · Lista 503». Faltaba un año para votar y ya empapelaban el pueblo. Alguien le había dibujado anteojos.

`afueras.radio.accion`
Escuchar la radio

`afueras.radio`
Una radio a pilas en el alféizar, clavada en AM 1580. Entre la estática hablaba un camionero, como contestándole a alguien que nadie más oía. Adentro no había luz.

`afueras.remis.accion`
Leer el cartel del remís

`afueras.remis`
«REMISES EL TALA · 24 HS». El auto tenía el cartel en el techo y el capó todavía tibio. En la casa no había ninguna luz.

`afueras.lechuza.accion`
Mirar adentro del auto

`afueras.lechuza`
Un auto viejo sin ruedas, sobre ladrillos. En el asiento de atrás una lechuza me miraba sin moverse. No hice ruido.

`afueras.pelota.accion`
Mirar el tanque

`afueras.pelota`
En el tanque flotaba una pelota de tenis pelada, igual a la de Chiquito. Seguro la había traído él, de alguna escapada.

`afueras.todos`
> Después del décimo, unos segundos más tarde.
Ya había visto todo lo que había para ver. La estación seguía ahí, encendida, esperándome.

### Carteles y publicaciones

`carteles.cantera`
LA UNIÓN

`cartel.deposito`
DEPÓSITO

`cartel.banos`
BAÑOS

`cartel.servicio`
SERVICIO

`cartel.solo_personal`
SOLO PERSONAL

`cartel.ypn`
YPN

`cartel.lleno`
LLENO

`cartel.tienda_cafe_24`
TIENDA  ·  CAFÉ  ·  24 HS

`cartel.ventanilla`
VENTANILLA

`cartel.corrediza`
CORREDIZA

`cartel.correr`
CORRER

`cartel.luz`
LUZ

`cartel.envases`
ENVASES

`cartel.salida`
SALIDA

`cartel.no_tirar_papeles`
NO TIRAR
PAPELES

`cartel.gomeria_cruce`
GOMERÍA   EL CRUCE

`cartel.gomeria_cubiertas`
se arreglan
cubiertas

`cartel.parches_camaras_balanceo`
PARCHES   •   CÁMARAS   •   BALANCEO

`cartel.cerrado`
CERRADO

`cartel.guardia_shop`
GUARDIA EN EL SHOP

`cartel.parches`
PARCHES

`cartel.repuestos_sur`
REPUESTOS  DEL  SUR

`cartel.noviembre_2006`
NOVIEMBRE  2006

`cartel.alemania_2006`
ALEMANIA 2006

`cartel.fixture`
FIXTURE

`cartel.balansur_86`
BALANSUR   86

`cartel.industria_argentina`
INDUSTRIA ARGENTINA

`cartel.pizarra_gomeria`
PARCHE ....... $ 8
CÁMARA ...... $ 25
BALANCEO .... $ 6
NO FIAMOS

`cartel.caja_efectivo`
CAJA   •   EFECTIVO

`cartel.texvision`
TEXVISIÓN

`cartel.cafe_paso`
CAFÉ AL PASO

`cartel.bien_fria`
BIEN FRÍA

`cartel.papas_2_x`
PAPAS
2 x 1

`cartel.galletitas_3_x`
GALLETITAS
3 x 2

`cartel.alfajores_2_x`
ALFAJORES   2 x 1

`cartel.cigarrillos`
CIGARRILLOS

`cartel.fumar_perjudicial_para`
FUMAR ES PERJUDICIAL PARA LA SALUD

`cartel.cam_02`
CAM 02

`cartel.oferta`
OFERTA

`cartel.telefono_publico`
TELÉFONO PÚBLICO

`cartel.yacimientos_petroliferos_nacionales`
YACIMIENTOS PETROLÍFEROS NACIONALES

`cartel.ruta_km`
RUTA 8   ·   KM 662

`cartel.importe`
IMPORTE  $

`cartel.litros`
LITROS

`cartel.surtidor_precio`
PRECIO POR LITRO   $ {precio}

`cartel.super`
SÚPER

`cartel.gasoil`
GASOIL

`cartel.patente`
BXR 406

`cartel.r_9`
R 9

`cartel.descanso`
DESCANSO

`cartel.precio_litro`
PRECIO POR LITRO  ·  $

`cartel.abierto_24_hs`
ABIERTO 24 HS

`cartel.neon_abierto`
> Neón de la vidriera del shop (luces.gd), en dos tramos.
Abierto

`cartel.neon_24_hs`
24 hs

`cartel.rn`
RN 8

`cartel.km`
km 662

`cartel.ruta_nacional`
RUTA NACIONAL

`cartel.vialidad`
DIRECCIÓN NACIONAL DE CAMINOS

`cartel.fm_88_92`
FM  88    92    96   100   104   108
AM  530       740      1000     1300    1600

`cartel.volumen`
VOLUMEN

`cartel.dial`
DIAL

`cartel.tanques`
TANQUES

`cartel.municipalidad`
MUNICIPALIDAD

`cartel.no_arrojar_escombros`
NO ARROJAR ESCOMBROS

`cartel.falta`
FALTA

### Exploración libre · Bicicleta, sobre y recorrido de prueba

`paseo.subir`
Subirme a la bici de Sergio

`paseo.bajar`
[{tecla_usar}]  Bajar   ·   [Espacio]  Luz   ·   [{tecla_tomar}]  Timbre   ·   [{bolso}]  Bolsillos

`paseo.bici`
La luz andaba. Había que darle un poco al pedal.

`paseo.manos`
Para subir tenía que dejar eso primero.

`paseo.cerca`
Me tenía que arrimar a la bici.

`paseo.no_puede`
No era momento de dejar la estación.

`paseo.llama`
Sonaba el fijo. Sergio recién se había ido.

`paseo.atender`
Atender a la mujer que llamó

`paseo.laura`
Laura

`paseo.telefono`
Buenas noches. ¿Está Sergio? Habla Laura, de El Tala.
Le dejé un sobre para mi mamá. ¿Se fijaría si quedó al lado del teléfono? Uno amarillo.

`paseo.si`
Recién se fue. Acá está el sobre. ¿Se lo alcanzo?

`paseo.no`
Sergio ya salió y estoy solo. ¿Podrá esperar hasta mañana?

`paseo.direccion`
Si le queda de paso, se lo agradezco. Son las fotos del cumple. Mi mamá es Elvira, la del kiosco.
Doble en el cartel de El Tala. Es la primera ventanita con luz, a mano derecha.

`paseo.voy`
Bueno, en un rato me doy una vuelta.

`paseo.sobre`
Guardar el sobre de Elvira

`paseo.rotulo`
ELVIRA

`paseo.agenda`
Guardé el sobre. La bici de Sergio estaba afuera, contra el vidrio.  [{bolso}]  Bolsillos

`paseo.entregar`
Darle las fotos a Elvira

`paseo.entrega`
¿De parte de Laura? Ay, Nico, gracias, con esta lluvia…
A ver… Mirá qué grande está mi nieto. Pará un momento. ¿Y ésta?

`paseo.ver`
¿Me deja ver?

`paseo.revelado`
Quedátela. Es la de ustedes, ¿no? Mirá, se ve hasta el cartel de la nafta.
¿Quién se habrá parado ahí enfrente a sacarles una foto?

`paseo.volver`
No sé. Gracias, Elvira. Me vuelvo.

`paseo.guardada`
Me guardé la foto en el bolsillo.  [{bolso}]  Ver la foto

`paseo.regreso`
De vuelta miré para la otra banquina. Desde ahí se veía clarito quién estaba en la caja.

`paseo.titulo`
BOLSILLOS

`paseo.disponible`
Sobre amarillo al lado del fijo, para Elvira. Es de la hija.

`paseo.encargo`
Llevarle el sobre a Elvira · Kiosco Los Primos
A la derecha por la banquina. Doblar en el cartel de El Tala.

`paseo.foto`
Mirar la foto de la estación
Tiene el mismo número de revelado que las del cumpleaños.

`paseo.dorso`
EL TALA    /    13 NOV 06    ·    24 DE 24

`paseo.vacio`
Vacío

`paseo.usar`
Agarrá algo chico y elegí dónde guardarlo.

`paseo.grande`
Eso no entra. Probá con una lata, golosinas o un encendedor.

`paseo.sitio`
Necesitaba un poco de lugar adelante.

`paseo.atajo`
[{bolso}]  Bolsillos

`exploracion.sergio_dejo_anotado`
Sergio me dejó anotado lo que faltaba para cerrar la caja.

`exploracion.leer_duplicado_caja`
Leer el duplicado de la caja

`exploracion.comparar_patente_renault`
Comparar la patente del Renault en el surtidor 2

`exploracion.cerrar_canilla_bano`
Cerrar la canilla en el baño del costado

`exploracion.fin_ronda_podes`
Fin de la ronda. Podés seguir recorriendo la estación.

`exploracion.bano_llega_deposito`
Al baño se llega por el depósito o por el playón.

`exploracion.ypn_ronda_madrugada`
YPN    /    Ronda de madrugada

`exploracion.habia_tono_deje`
Había tono. Dejé el tubo en su lugar.

`guia.explorar.teclas`
[{movimiento}]  Caminar      [{tecla_usar}]  Usar      [{tecla_ronda}]  Ronda      [Esc]  Pausa

## Interfaz

### Guías · aprender el turno

`ajustes.guias`
Guías del turno

`ajustes.guias_ayuda`
Consejos de Sergio, atajos y ayuda para limpiar. Las acciones siguen a la vista.

`tutorial.llevar_balde`
Llevar a la pileta de atrás del mostrador

`tutorial.apoyar_balde`
Apoyá el balde y mojá el trapeador

`tutorial.balde_vacio`
Probar el trapeador

`tutorial.sin_agua`
Qué voy a mojar si ni le puse agua.

`tutorial.lleno`
Ya está lleno.

`tutorial.primera_pasada`
Con un poco de agua sale. Me faltan las otras dos.

### Portada y carga

`portada.explorar_estacion`
Explorar la estación

`portada.ajustes`
Ajustes

`portada.salir`
Salir

`portada.version`
DEMO  {version}

`portada.marca`
MADRUGADA

`portada.creditos`
Créditos

`portada.autoria`
Idea y dirección

`portada.autor`
matiasvaldez1

`portada.desarrollo`
Desarrollo asistido por Claude y Codex

`portada.motor`
Godot Engine  ·  godotengine.org/license

`portada.fuentes`
Tipografías

`portada.licencias`
EB Garamond, Barlow, Oswald, Caveat, Cousine y DSEG7  ·  SIL OFL 1.1
Special Elite  ·  Apache License 2.0

`portada.ver_licencias`
Licencias y atribuciones

`portada.volver_creditos`
Volver a créditos

`portada.desplazar`
Flechas o rueda para desplazarte

`portada.volver`
Volver al título

`portada.preparar`
Antes del turno

`portada.aviso`
> Primer nivel: se muestra siempre que se empieza una partida nueva. No adelanta el giro.
Esta historia tiene violencia contra una mujer, acoso, amenazas y una muerte violenta.
Nada de eso se suaviza.

Hay oscuridad, destellos de luz y sonidos repentinos.

Si hoy no es el día, cerrá el juego. Va a seguir acá.

`portada.aviso_detalle`
Ver detalle (adelanta la trama)

`portada.aviso_detalle_texto`
> Segundo nivel: sólo si se pide. Es el texto completo, con la palabra.
Esta historia trata sobre violencia de género y sobre un femicidio.

Hay acoso, amenazas escritas, una persona desaparecida y violencia física.
El crimen no se muestra.

`portada.aviso_seguir`
Empezar

`portada.aviso_salir`
Hoy no

`portada.auriculares`
Te recomendamos jugar con auriculares.

`portada.calibrar`
Ajustá el brillo hasta que apenas puedas distinguir el primer rectángulo.

`portada.flechas`
Usá las flechas o arrastrá la barra. Podés cambiarlo después en Ajustes.

`portada.lugar`
Ruta 8, km 662  ·  El Tala, Córdoba

`portada.continuar`
Continuar

`portada.ventana`
MADRUGADA — Ahora no

`menu.episodio`
Ahora no

`menu.empezar`
Empezar

`menu.explorar`
Explorar

`menu.inicio`
Ahora no

`menu.continuar`
Continuar Ahora no

`menu.partida_anterior`
> Un renglón en la portada, una sola vez, a quien tiene guardada una partida de la campaña anterior.
Tu partida de El Desvío era de otra historia: no sigue en esta versión.

`carga.estacion`
Cargando la estación

`carga.audio`
Cargando el sonido

`carga.error`
No se pudo abrir la estación.

`carga.pueblo`
Cargando El Tala

`carga.luces`
Preparando las luces

`carga.titulo`
Volviendo al título

`carga.turno`
Cargando la partida

`carga.lista`
Listo

`guardado.sin_espacio`
No pude guardar el turno. Revisá el espacio disponible.

### Libreta de Nico · hojas, índice y mapa

`libreta.pendientes`
Pendientes

`libreta.personal`
Personal

`libreta.mapa`
Mapa

`libreta.turno_fecha`
TURNO  /  {fecha}

`libreta.cerrar`
Cerrar  [Esc]

`libreta.conversaciones`
Conversaciones

`libreta.charla`
{nombre} — {texto}

`libreta.quien`
Quién: {nombre}

`libreta.quien_todos`
Todos

`libreta.sin_charlas`
Todavía no anoté ninguna charla.

`libreta.cambiar`
← →  Pestañas

`libreta.paginar`
↑ ↓  Pasar hoja

`libreta.apunte`
Nicolás

`libreta.sin_tiempo`
> Cuando el mundo no se detiene (la persecución), la libreta no se abre. El celular sí.
No saco la libreta. No hay tiempo.

### Anotaciones de turno

`libreta.titulo_pendientes`
Nico   /   Pendientes

`libreta.titulo`
Nico   /   Cosas mías

`libreta.ir_diario`
[← →]  Cosas mías       [M]  Mapa       [{tecla_usar}]  Cerrar

`libreta.ir_tareas`
[← →]  Pendientes       [M]  Mapa       [{tecla_usar}]  Cerrar

`mapa.titulo`
> Rótulos impresos y anotaciones a mano sobre el plano. Conviene mantenerlos cortos.
EL TALA

`mapa.puestos`
Miel y picadas

`mapa.granja`
Granja

`mapa.fm`
FM 97.3

`mapa.club`
Club

`mapa.ruta`
RUTA NACIONAL

`mapa.estacion`
Estación YPN

`mapa.km`
km 662

`mapa.acceso`
Acceso

`mapa.kiosco`
Kiosco de Elvira

`mapa.taller`
Remisero

`mapa.escuela`
A la escuela

`mapa.nico`
Estás acá

`bolsillos.bici`
Bajate de la bici para sacar algo.

`bolsillos.pucho`
Apagá el pucho antes de sacar algo.

`bolsillos.rojo`
Encendedor rojo

`bolsillos.azul`
Encendedor azul

`bolsillos.mano`
En la mano · {objeto}

`bolsillos.libre`
Manos libres

`bolsillos.vacio`
Está vacío. Agarrá algo chico para guardarlo.

`bolsillos.guardar`
GUARDAR ACÁ

`bolsillos.sacar`
SACAR

`bolsillos.cambiar`
INTERCAMBIAR

`bolsillos.atajos`
Elegí con un clic o usá las flechas y Enter.

`bolsillos.cerrar`
[Esc] Cerrar

### Nombres de personajes y acciones compartidas

`personaje.remisero`
El remisero

`personas.nombre.mariana`
Mariana

`personas.nombre.hombre`
el hombre

`personas.nombre.sergio`
Sergio

`personas.nombre.camionero`
el camionero

`personas.nombre.nico`
Nico

`personas.accion.hablar`
Hablar con {nombre}

`interfaz.dialogo.teclas`
↑ ↓  ·  {tecla_usar}

`interfaz.dialogo.seguir`
{tecla_usar}

`visita.correrse`
Me tuve que correr para dejarlo pasar.

`accion.hablar`
Hablar

### Ayudas de pantalla y subtítulos de sonido

`ayuda.atajo.ronda`
[{tecla_ronda}]  Ronda

`ayuda.atajo.celular`
[{tecla_celular}]  Celular

`ayuda.volver`
[{tecla_usar}]  Volver

`ayuda.linea`
> Fuera de la ficción, en la pausa y en los créditos. Texto de hoy, no de 2006; se localiza por país.
Si vos o alguien cercano vive violencia de género: en Argentina, la Línea 144 atiende gratis las 24 horas. Ante una emergencia, llamá al número de la policía de tu provincia (911 o 101).

`ayuda.dejar`
[{tecla_dejar}]  Dejar

`ayuda.inspeccionar`
[{tecla_inspeccionar}]  Acercar / alejar

`ayuda.tirar`
[Clic sostenido]  Tirar

`ayuda.fuerza`
Fuerza  {barra}

`ayuda.girar`
[Mouse o {tecla_girar}]  Girar

`ayuda.acercar`
[Rueda]  Acercar

`ayuda.enderezar`
[{tecla_enderezar}]  Enderezar

`ayuda.sonido.trueno_cerca`
> Rótulos de sonido (Ajustes → Texto): lo que suena y pesa en la historia, entre corchetes.
[ Un trueno, cerca ]

`ayuda.sonido.trueno_lejos`
[ Truena lejos ]

`ayuda.sonido.chapa`
[ Golpea una chapa suelta ]

`ayuda.sonido.ladrido`
[ Ladra Chiquito ]

`ayuda.sonido.perro_lejos`
[ Un perro ladra lejos ]

`ayuda.sonido.grunido`
[ Chiquito gruñe ]

`ayuda.sonido.gemido`
[ Chiquito gime ]

`ayuda.sonido.f100`
[ Motor de una camioneta vieja ]

`ayuda.sonido.radio_voz`
[ La radio cambia de voz ]

`ayuda.sonido.radio_corta`
[ La radio se corta ]

`ayuda.sonido.agua`
[ Corre agua en el baño ]

`ayuda.sonido.timbre_uno`
[ El teléfono suena una vez ]

`ayuda.sonido.ripio`
[ Pasos en el ripio ]

`ayuda.sonido.bisagra`
[ Cruje una bisagra ]

`ayuda.sonido.pasos`
[ Pasos afuera ]

`ayuda.sonido.nudillos`
[ Golpean el vidrio ]

`ayuda.sonido.golpes`
[ Golpes en la chapa ]

`ayuda.sonido.golpe`
[ Un golpe seco ]

`ayuda.sonido.puerta`
[ Empujan una puerta ]

`ayuda.sonido.portazo`
[ Un portazo ]

`ayuda.sonido.vidrio`
[ Se rompe un vidrio ]

`ayuda.sonido.motor`
[ Arranca un motor ]

`ayuda.sonido.bocina`
[ Una bocina en la ruta ]

`ayuda.sonido.alarma`
[ Suena el despertador ]

`ayuda.sonido.telefono`
[ Suena el teléfono ]

`ayuda.sonido.sms`
[ Vibra el celular ]

`ayuda.sonido.celular`
[ Suena el celular ]

`ayuda.sonido.persiana`
[ Baja una persiana ]

`ayuda.sonido.gato`
[ Un gato ]

`ayuda.sonido.aplausos`
Palmas

`ayuda.sonido.chiflado`
Silbido

`ayuda.sonido.campana`
> Paisaje sonoro (campo_sonoro.gd). Los pájaros, las cotorras y los chicos no se rotulan.
[ La campana de la capilla ]

`ayuda.sonido.silbido_lejos`
[ Alguien silba, lejos ]

`ayuda.sonido.cimarrones`
[ Perros, lejos, en el campo ]

`ayuda.sonido.pasos_lejos`
[ Pasos en el ripio ]

`ayuda.sonido.jadeo`
[ ¿Algo jadea? ]

`ayuda.sonido.zorro`
[ Un zorro ]

`ayuda.sonido.lechuza`
[ Chista una lechuza ]

`ayuda.sonido.rama`
[ Se quiebra una rama ]

`ayuda.sonido.respiracion`
[ ¿Una respiración? ]

`ayuda.sonido.murmullo`
[ ¿Un murmullo? ]

`ayuda.sonido.relincho`
[ Relincha un caballo ]

`ayuda.sonido.aleteo`
[ Aleteo en los árboles ]

`ayuda.sonido.cascos`
[ Cascos en la tierra ]

`ayuda.sonido.silencio`
> Un silencio de golpe (campo_sonoro.silencio): los grillos y el campo se callan a la vez.
[ De golpe, todo se calla ]

`ayuda.sonido.pisada`
[ Una pisada en el ripio ]

`llamada_extrana.campanita`
[Campanita de la bici]

### Pausa y controles

`pausa.titulo_desvio`
Ahora no  ·  {hora}

`pausa.titulo`
Pausa

`pausa.turno_hora`
Madrugada  ·  {hora}

`pausa.ayuda`
Controles

`pausa.opciones`
Más opciones

`pausa.volver_turno`
Volver al turno

`pausa.ajustes`
Ajustes

`pausa.volver_caja`
Volver a la caja

`pausa.volver_titulo`
Volver al título

`pausa.salir`
Salir

`pausa.seguro`
¿Seguro? Se pierde lo que no se guardó

`pausa.si`
Sí

`pausa.no`
No

`pausa.f1_panel_desarrollo`
F1    Panel de desarrollo

`pausa.controles.caminar`
CAMINAR
[{movimiento}]  Caminar
[{tecla_correr}]  Apurar
[{agacharse}]  Agacharse (mantener)
[Mouse]  Mirar
[{tecla_usar} o Clic]  Usar o agarrar
[{tecla_inspeccionar}]  Mirar de cerca

`pausa.controles.mano`
CON ALGO EN LA MANO
[Clic sostenido]  Tirar
[{tecla_inspeccionar}]  Acercar / alejar
[Mouse o {tecla_girar}]  Girar
[Rueda]  Acercar
[{tecla_enderezar}]  Enderezar
[{tecla_tomar}]  Tomar o usar
[{tecla_dejar}]  Dejar

`pausa.controles.herramientas`
TRAPEADOR, ESCOBA Y REJILLA
Mantené el clic para usarlos: no se tiran.
[Clic o {tecla_usar}]  Reponer un estante

`pausa.controles.atajos`
ATAJOS
[{tecla_celular}]  Celular
[{tecla_ronda}]  Ronda
[I / 0]  Bolsillos
[F11]  Pantalla completa
[Esc]  Pausa

`pausa.volver_cabina`
Volver a la cabina

### Ajustes

`ajustes.brillo`
Brillo

`ajustes.teclas_titulo`
Teclas

`ajustes.caminar`
Caminar

`ajustes.acciones`
Acciones

`ajustes.editar_teclas`
Cambiar teclas

`ajustes.teclas_resumen`
Caminar: {movimiento}
Usar {tecla_usar}  ·  Tomar {tecla_tomar}  ·  Dejar {tecla_dejar}  ·  Inspeccionar {tecla_inspeccionar}
Apurar {tecla_correr}  ·  Celular {tecla_celular}  ·  Ronda {tecla_ronda}

`ajustes.accion.usar`
Usar o agarrar

`ajustes.accion.tomar`
Tomar o usar lo que tenés

`ajustes.accion.dejar`
Dejar

`ajustes.accion.inspeccionar`
Inspeccionar o mirar de cerca

`ajustes.accion.girar`
Girar el objeto (un lado)

`ajustes.accion.girar_otro`
Girar el objeto (el otro)

`ajustes.accion.enderezar`
Enderezar

`ajustes.accion.correr`
Apurar el paso

`ajustes.accion.celular`
Celular

`ajustes.accion.ronda`
Ronda

`ajustes.acciones_pedir`
Pulsá la tecla o el botón del mouse que querés usar. Esc cancela el cambio.

`ajustes.acciones_no`
Esa no se puede asignar. Probá con una letra, Tab, Shift, Ctrl, Alt o un botón del mouse que no sea el izquierdo.

`ajustes.acciones_camina`
Esa tecla es para caminar. Elegí otra o cambiá primero las de caminar.

`ajustes.teclas_de_accion`
Esa tecla ya es de «{accion}». Cambiala ahí primero o elegí otra.

`ajustes.tecla.shift`
Shift

`ajustes.tecla.ctrl`
Ctrl

`ajustes.tecla.mayusculas`
Bloq Mayús

`ajustes.boton.der`
Clic der.

`ajustes.boton.medio`
Clic medio

`ajustes.boton.4`
Botón 4

`ajustes.boton.5`
Botón 5

`ajustes.avanzar`
Avanzar

`ajustes.izquierda`
Ir a la izquierda

`ajustes.retroceder`
Retroceder

`ajustes.derecha`
Ir a la derecha

`ajustes.teclas_ayuda`
Elegí una dirección o una acción para cambiarle la tecla. Las acciones aceptan también botones del mouse.

`ajustes.teclas_pedir`
Pulsá la tecla que querés usar. Esc cancela el cambio.

`ajustes.teclas_reservada`
Tecla no disponible. Probá con otra letra o flecha, o cancelá con Esc.

`ajustes.teclas_repetida`
Otra dirección usa esa tecla. Probá con una distinta o cancelá con Esc.

`ajustes.teclas_esquemas`
Esquemas rápidos

`ajustes.retro`
Efectos retro

`ajustes.lineas`
Líneas de TV

`ajustes.estetica.ps2`
PS2

`ajustes.estetica.suave`
Suave

`ajustes.estetica.nitida`
Nítida

`ajustes.aspecto`
> El look de la capa de aspecto (aspecto.gd): revelado y resolución de la vista.
Aspecto

`ajustes.aspecto_intensidad`
Intensidad del filtro

`ajustes.aspecto.retro`
Cámara retro

`ajustes.aspecto.sobrio`
Sobrio

`ajustes.aspecto.cinta`
Cinta

`ajustes.aspecto.consola`
Consola

`ajustes.pasos_camara`
Intensidad del balanceo

`ajustes.general`
General

`ajustes.ambiente`
Ambiente

`ajustes.radio`
Radio

`ajustes.efectos`
Efectos

`ajustes.pasos`
Pasos

`ajustes.alertas`
Alertas

`ajustes.musica`
Música

`ajustes.cambios_guardados`
Cambios guardados

`ajustes.no_pudo_guardar`
No se pudo guardar

`ajustes.guardando`
Guardando…

`ajustes.si`
Sí

`ajustes.no`
No

`ajustes.chico`
Chico

`ajustes.normal`
Normal

`ajustes.grande`
Grande

`ajustes.muy_grande`
Muy grande

`ajustes.probar`
Probar · {canal}

`ajustes.ajustes`
Ajustes

`ajustes.guardado_automatico`
Guardado automático

`ajustes.sonido`
Sonido

`ajustes.silenciar_todo`
Silenciar todo

`ajustes.ficha.sonido`
Sonido

`ajustes.ficha.imagen`
Imagen

`ajustes.ficha.equipo`
> La ficha de equipo.gd: lo que se elige según la computadora.
Equipo

`ajustes.ficha.controles`
Controles

`ajustes.ficha.texto`
Texto

`ajustes.escucha`
Cómo escuchás

`ajustes.salida`
Salida de audio

`ajustes.salida.parlantes`
Parlantes

`ajustes.salida.auriculares`
Auriculares

`ajustes.salida_ayuda`
Con auriculares los lados se separan más y lo lejano se oye más lejos.

`ajustes.pantalla`
Pantalla

`ajustes.movimiento_camara`
Movimiento

`ajustes.menos_destellos`
Menos destellos

`ajustes.menos_destellos_ayuda`
Relámpagos más suaves, sin picos fuertes en las alarmas y menos cabeceo al tomar mate.

`ajustes.mouse`
Mouse

`ajustes.invertir_y`
Invertir el eje vertical

`ajustes.suavizado`
Suavizado

`ajustes.teclado`
Teclado

`ajustes.lectura`
Lectura

`ajustes.velocidad`
Velocidad del texto

`ajustes.velocidad.lenta`
Lenta

`ajustes.velocidad.normal`
Normal

`ajustes.velocidad.rapida`
Rápida

`ajustes.velocidad.instante`
Al instante

`ajustes.subtitulos`
Subtítulos

`ajustes.fondo`
Fondo

`ajustes.subtitulos_ayuda`
Lo que piensa Nico y lo que se oye, abajo. Las charlas se leen siempre.

`ajustes.oido`
Lo que se oye

`ajustes.rotulos`
Rótulos de sonido

`ajustes.rotulos_ayuda`
Arriba a la izquierda, entre corchetes: truenos, golpes, el perro, la radio, motores. La flecha dice de qué lado.

`ajustes.sensibilidad`
Sensibilidad

`ajustes.campo_vision`
Campo de visión

`ajustes.balanceo_caminar`
Balanceo al caminar

`ajustes.pantalla_completa`
Pantalla completa

`ajustes.tamano_texto`
Tamaño de texto

`ajustes.calidad`
Calidad

`ajustes.calidad_ayuda`
Automática: la elige el juego después de medir la computadora. Baja: sin suavizado ni sombras, vista al 75 % y menos lluvia y pasto.

`ajustes.alta`
Alta

`ajustes.media`
Media

`ajustes.baja`
Baja

`ajustes.equipo.automatica`
> Calidad elegida por equipo.gd. También va sola en el botón de Calidad de la ficha Imagen.
Automática

`ajustes.equipo.automatica_valor`
> Una fila en automático con lo que quedó elegido: «Automática · 75 %».
Automática · {valor}

`ajustes.equipo.automatico_valor`
> Lo mismo para el tope de cuadros: «Automático · 60 FPS».
Automático · {valor}

`ajustes.equipo.perfil.minima`
> El perfil por debajo de Baja, que sólo elige la medición.
Mínima

`ajustes.equipo.rendimiento`
Rendimiento

`ajustes.equipo.escala`
Escala de render

`ajustes.equipo.porcentaje`
{valor} %

`ajustes.equipo.fps`
Tope de cuadros

`ajustes.equipo.fps_valor`
{valor} FPS

`ajustes.equipo.sin_tope`
Sin tope

`ajustes.equipo.vsync`
Sincronía vertical

`ajustes.equipo.dinamica`
Resolución dinámica

`ajustes.equipo.dinamica_ayuda`
Si el juego se pone lento varios segundos, achica la imagen del mundo hasta que vuelva a andar parejo. Cuando sobra, la agranda de nuevo. Los textos no cambian.

`ajustes.equipo.este_equipo`
Esta computadora

`ajustes.equipo.sin_placa`
Placa de video sin identificar

`ajustes.equipo.procesador`
{procesador} · {nucleos} núcleos · {memoria} GB

`ajustes.equipo.perfil_medido`
Calidad sugerida: {perfil} ({ms} ms por cuadro en la prueba)

`ajustes.equipo.perfil_sin_medir`
Calidad sugerida: {perfil} (por la placa, todavía sin medir)

`ajustes.equipo.calidad_manual`
Elegiste {calidad} a mano y así queda. Con Calidad en Automática se usa la sugerida.

`ajustes.equipo.detectar`
Detectar

`ajustes.equipo.midiendo`
Midiendo…

`ajustes.equipo.detectar_ayuda`
Mide un par de segundos y elige lo que está en Automática. Lo que cambiaste a mano no se toca.

`ajustes.ajusta_volumen_probalo`
Ajustá un volumen y probalo con el sonido de la caja.

`ajustes.restablecer`
Restablecer

`ajustes.volver_esc`
Volver  [Esc]

### Créditos y opinión

`creditos.motor_titulo`
Motor

`creditos.sonido_titulo`
Sonido

`creditos.sonido`
La lluvia, los motores, la radio, las voces y cada golpe se sintetizaron para el juego, sin grabaciones de nadie.

`creditos.imagen_titulo`
Retratos, afiches y carteles

`creditos.imagen`
Pintados por código. Las caras no son de nadie y las marcas son de mentira.

`creditos.gracias_titulo`
Gracias

`creditos.gracias`
A quienes juegan esta demo y nos cuentan qué sintieron. Este renglón es de ustedes.

`creditos.opinion_titulo`
Tu opinión

`creditos.opinion`
Contanos qué te dio miedo, qué te aburrió y dónde te trabaste.

`creditos.abrir_link`
Dejar mi opinión

`creditos.copiar`
Copiar

`creditos.copiado`
Copiado

`creditos.pausa`
Créditos y opinión

`creditos.volver_pausa`
Volver a la pausa

`creditos.hecho_aca`
MADRUGADA

Los sonidos, los retratos, los afiches, los carteles, las texturas y el logo se hicieron para este juego con herramientas propias, sin material de terceros. Las marcas que aparecen en la estación son parodias inventadas.

### Placas de lugar y relato

`prologo.lugar`
Ruta Nacional 8, km 662  ·  El Tala, Córdoba

`prologo.continuar`
[{tecla_usar}]  Continuar

### Pantalla de cierre

`final.volver_titulo`
Volver al título

`final.salir`
Salir

`final.diario.regional`
EL REGIONAL

`final.diario.fecha`
{fecha}   ·   Edición del sur

`final.diario.policiales_ruta`
POLICIALES   /   RUTA 8

`final.diario.cualquier_dato_comisaria`
Cualquier dato, a la comisaría más cercana o al 101.

`final.diario.seguir`
[{tecla_usar}]  Seguir

`final.pie`
MADRUGADA   /   FIN DE LA DEMO   ·   {version}

`final.opinion_titulo`
¿Cómo te fue en el turno?

`final.opinion`
Contanos qué sentiste. Son un par de minutos y nos ayudan a terminar el juego.

`final.carpeta`
Abrir carpeta de datos

`final.carpeta_texto`
Ahí quedan tu guardado y ritmo.csv, con los tiempos de cada tramo, lo que viste y dónde te trabaste. No tiene datos personales ni se envía solo. Si querés, mandalo con tu opinión.

## Días

> Claves de trabajo del esqueleto de «Ahora no». Los nombres de los días quedan. Lo demás es texto provisorio que no sale del guion: cada paquete de día lo reemplaza por sus claves cuando escribe sus pasos.

`dia.martes`
Martes

`dia.miercoles`
Miércoles

`dia.jueves`
Jueves

`dia.viernes`
Viernes

`dia.sabado`
Sábado

`dia.objetivo`
> El objetivo de trabajo de un paso, breve.
{tramo} · {paso}

`dia.objetivo_solo`
> El objetivo detallado de un paso que todavía no tiene acción.
{tramo} · {paso}. Este paso sigue solo.

`dia.objetivo_accion`
> El objetivo detallado de un paso con acción: nombra la zona que lo hace avanzar.
{tramo} · {paso}. Avanza al usar «{accion}», o sigue solo.

`dia.accion`
> El prompt de la zona que hace avanzar el paso.
Seguir con «{paso}»

`dia.decision`
> La pregunta de trabajo de una decisión: las respuestas son sus valores.
Decisión «{decision}»

`dia.opcion`
{valor}

`dia.cierre`
> Debajo de la hora, al terminar la partida.
Fin del {dia}.

`dia.final`
> El título de trabajo de la pantalla de cierre.
Final «{cual}»
