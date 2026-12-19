# MADRUGADA · Guion de El Desvío

Buscá la hora del reloj, el nombre del personaje o una frase. Las elecciones y sus variantes están junto a la escena donde aparecen. Los horarios marcan el inicio de cada tramo.

Editá las líneas debajo de cada clave. Conservá la clave, los saltos de párrafo y las variables entre llaves. Las líneas con > son notas internas. El índice se regenera con `python3 herramientas/copy.py`.

> GUÍA DE ESTILO · leela antes de escribir una línea nueva (3.0, «El pasado de Nico»). Quién es Nico y dónde queda El Tala: docs/diseno/NICO.md. El informe editorial: docs/auditorias/3.0/EDITORIAL.md.
>
> DÓNDE Y CUÁNDO. El Tala, pueblo chico del sur de Córdoba, Ruta Nacional 8, km 662, entre Sampacho (comisaría, banco) y Achiras; Río Cuarto es la ciudad (hospital, terminal, diario, fiscalía). Martes 14 de noviembre de 2006. Nada de Ruta 3, km 412, Azul, Tres Arroyos ni Bahía Blanca. En el pueblo hay destacamento, no comisaría; la urgencia policial es el 101. Plata en pesos de 2006 y nunca en miles (docs/diseno/PRECIOS-2006.md). Marcas de mentira: Nokio, Kilmes, Cola-Coca, Derbi.
> Nada que no existiera: ni WhatsApp, ni mail en el celular, ni wifi, ni Policía Caminera, ni «911» en el pueblo. El celular manda SMS, hace perdidas y se queda sin crédito.
>
> NICO. Treinta años, porteño de Sarandí, separado de Rocío, con deudas. Seco, cansado, irónico de costado. Frases cortas. No dice «tengo miedo»: dice qué hacen sus manos. No explica lo que el jugador ya ve ni repite el objetivo con otras palabras. No nombra la deuda con cifras. Habla porteño: no usa la tonada, y si se le pega un «vistes», lo nota. Con la madre, arisco y tierno; con Sergio, formal y a la defensiva; con Rocío, cansado; con un número desconocido, «¿Hola?» dos veces y después nada.
>
> LA GENTE DEL PUEBLO. Tonada cordobesa sutil: una o dos marcas por charla, nunca la línea entera escrita fonética. Marcas: «¿vistes?», «de una», «al pedo», «ni en pedo», «qué hacé'», y algún «culiado» sólo entre hombres y nunca como insulto a Nico. La tienen Sergio, Elvira, Beto, Rubén, Lito, Tito, Aníbal, los vecinos y Mariana (de Villa María). Nico y Rocío, nada; la madre, casi nada (cuarenta años en Avellaneda).
>
> TRATAMIENTOS. Nico tutea a Sergio, Rubén, Mariana, los de su edad y la madre. Trata de usted a Elvira («doña»), a Beto, a Oscar, a los viajeros grandes y al destacamento. Los del pueblo lo tutean y le dicen Nico (los grandes, a veces Nicolás); a sus espaldas, «el porteño» o «el de la Delia». El destacamento y los desconocidos lo tratan de usted. La madre le dice Nico, y Nicolás cuando se asusta o se enoja; para el jugador ella es «Mamá» y su nombre sólo lo dicen los vecinos. El apellido de Nico no se escribe nunca.
>
> PAUSAS. La caja de diálogo escribe letra por letra y frena en los signos: la coma poco, el punto más, los puntos suspensivos y la raya más todavía, y el salto de línea es la pausa más larga. Una línea de diálogo no lleva más de dos o tres oraciones de corrido: cuando cambia el tema o el tono, salto de línea simple. Nada de bloques. Los puntos suspensivos se escriben «…» (un solo carácter), pegados a la palabra. La raya de diálogo va pegada a la frase (—Nico.). La línea en blanco separa párrafos sólo en papeles, relatos y la libreta.
>
> SIGNOS. Preguntas y exclamaciones con apertura (¿ ¡), salvo en los SMS apurados de la madre, que van sin tildes y sin apertura. Comillas latinas para lo leído o citado («Seguí derecho»). Horas 17:15 en papeles y pantallas; dichas en voz alta, en palabras («a las cinco y cuarto»). Patentes ABC 123.
>
> AMBIGÜEDAD. Ninguna línea confirma si Beto tiene que ver con el pasado de Nico, si encontró una víctima conveniente o si todo es paranoia. Nada sobrenatural: lo que lo parece tiene una causa posible en el mundo. El aullido no tiene dueño y nadie dice que vio al animal.
>
> LIBRETA. Nico anota lo importante en una o dos líneas, en su voz, no transcribe charlas. Un dato concreto y, a lo sumo, una línea que se le escapa sobre Rocío o el padre. Sin lamentos.

[Mañana](#mañana) · [Tarde](#tarde) · [Noche](#noche) · [Madrugada](#madrugada) · [Amanecer](#amanecer) · [Finales](#finales) · [Pueblo](#pueblo) · [Estación](#estación) · [Entorno](#entorno) · [Interfaz](#interfaz)

## Mañana

### Prólogo · El diario de Nico

`prologo.titulo`
Martes 14 de noviembre de 2006

`prologo.relato_nico`
Mi vieja todavía tiene el diario. En la foto de tapa estoy de espaldas, con la chomba de la estación.

Hacía ocho meses que vivía con ella en El Tala. Tenía treinta años, un bolso sin desarmar y un trabajo que me había conseguido ella.

Abajo dice que yo les indiqué el camino.

Cuando fui a declarar, lo primero que me preguntaron fue por qué me había ido de Buenos Aires. Después, a cada uno qué le dije.

Del primero me acordaba hasta cuánto había cargado.

`prologo.lugar`
Ruta Nacional 8, km 662  ·  El Tala, Córdoba

`prologo.continuar`
[{tecla_usar}]  Continuar

### 10:37 · Sergio encarga las fotos

`encargo.grasa_timbre`
Qué pegote. Me quedó el pulgar negro.
Grasa nueva. Alguien le había estado metiendo mano.

`encargo.sergio_llama`
¡Nico! ¿Venís un segundo?

`encargo.objetivo_hablar_con_sergio`
Entrá al shop y hablá con Sergio en la caja.  [{tecla_celular}] Celular

`encargo.sergio_pide_favor`
Nico, llamó tu vieja. Que no le caigas a las tres a comer, como ayer.
¿Le arrimás esto a la mamá de Laura? Ahí, al lado del teléfono.

> Elegís una de las tres preguntas. Después de cada una figura lo que contesta Sergio.

`encargo.nico_pregunta_por_elvira`
¿A Elvira, la del kiosco?

`encargo.sergio_da_indicaciones`
Sí, a Elvira. Andá en la bici mía.
Y a la vuelta probame el teléfono de la cantera, a ver si da tono. Cacho dice que lo dieron de baja… y la boleta le sigue llegando, ¿vistes?

`encargo.nico_pide_bici`
¿Me prestás la bici? A pie no llego ni a comer.

`encargo.sergio_presta_bici`
Llevátela. Está contra el vidrio.
A la vuelta, ¿me levantás el tubo de la cantera? A ver si da tono. A Cacho le siguen cobrando la línea.

`encargo.nico_pregunta_si_no_esta`
¿Y si no la encuentro?

`encargo.sergio_confirma_kiosco`
A esta hora está en el kiosco, no se mueve de ahí. Llevate la bici.
Y a la vuelta fijate si da tono el teléfono de la cantera, que le siguen cobrando a Cacho.

`encargo.nico_promete_devolverla`
Bueno. Te la dejo acá antes de irme. Entera.

`encargo.objetivo_buscar_sobre`
Agarrá el sobre amarillo junto al fijo. Hay una bici afuera.

`encargo.pista_sobre`
Buscar el sobre de Elvira.

`encargo.pista_junto_al_fijo`
Sergio lo dejó junto al teléfono del shop.

> Tercera vuelta de la pista, si pasó más de minuto y medio sin encontrar el sobre.
`encargo.sergio_sobre`
Sergio · El sobre, Nico. Atrás de la caja, al ladito del teléfono, ¿vistes? Marrón, grandote.

`encargo.objetivo_ir_al_kiosco`
Llevá las fotos a Elvira. Seguí la banquina a la derecha y doblá en El Tala. [M] Mapa

`encargo.pista_kiosco`
Llevar las fotos al kiosco de Elvira. [M] Mapa

`encargo.pista_camino`
El kiosco está en El Tala. Salí a la ruta y seguí a la derecha. [M] Mapa

`mensaje_mama.revista`
Pasá por lo de Elvira. Preguntale si me guardó la revista.

Y llamame cuando salgas. No vuelvas en la bici si llueve.

Mamá

### El celular de Nico · 14 y 15 de noviembre

`movi.avisar`
{nombre}   ·   Mensaje nuevo   [{tecla_celular}]

`movi.perdida`
Mamá   ·   Llamada perdida   [{tecla_celular}]

`movi.hermana`
Vero

`movi.rocio`
Rocío

`movi.mama`
Mamá

`movi.sergio`
Sergio

`movi.taller`
Nico, quedó tu caja de tubos en el taller. El viernes le damos la llave al dueño. ¿Te la despacho a lo de Vero, a Río Cuarto?

`movi.hermana_micro`
El domingo voy en el de las 9. No me hagas llevar el ventilador en el micro, te lo pido por favor.

`movi.lluvia`
Se voló la chapa del lavadero. Ya la ató Raúl. Avisame cuando salgas y le digo que te busque.

`movi.promesa`
Me dijiste que me ibas a llamar. Estoy despierta. No salgas solo.

`movi.amanecer`
Ya llamé a tu hermana. Te espero en la cocina, venite como estés.

`movi.revista`
Le pregunto a Elvira. Guardame un plato.

`movi.bici`
Voy en la bici de Sergio. Antes de salir te llamo.

`movi.herramientas`
Sí, a lo de Vero. Cerrala con cinta, que tiene doble fondo.

`movi.buscar`
Mandala en el micro del viernes. No le digas a nadie que es para mí.

`movi.ventilador`
Entonces traeme hielo.

`movi.micro`
Te espero en la parada. Avisame al pasar la cantera.

`movi.espero`
Que me espere. Me falta cerrar.

`movi.quedo`
Me quedo acá hasta que afloje.

`movi.bien`
Estoy bien, ma. Ya voy.

`movi.llamar_mama`
—¿Nico? Pará que bajo la tele.
¿Comiste algo? Cuando salgas haceme una perdida, ¿sí?

`movi.llamar_vero`
—¿Te llegó lo que te mandé? Pará… me quedé sin monedas para el micro. Te llamo de casa.

`movi.llamar_rocio`
—¿Hola? Ah. Nico.
Por un segundo pensé que era el teléfono del taller. Qué costumbre, ¿no?

`movi.llamar_sergio`
Después del tono, deje su mensaje.

`movi.inicio`
Mensajes

`movi.salida`
Enviados

`movi.agenda`
Contactos

`movi.historial`
Perdidas

`movi.responder`
Responder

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
Salir

`movi.vacio`
Sin registros

`movi.red`
Sin servicio

`movi.enviado`
Mensaje enviado

`movi.fallo`
Sin señal. No se pudo comunicar. Los mensajes guardados siguen disponibles.

`movi.ayuda`
↑ ↓  Elegir     [{tecla_usar}]  Aceptar     ←  Atrás     [{tecla_celular}]  Guardar

`movi.marca`
N O K I O

> El Nokio es ficticio: nunca el nombre ni el logo de una marca real (docs/diseno/NICO.md).

`movi.linterna_prender`
Linterna

`movi.linterna_apagar`
Apagar linterna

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

`movi.viborita_marcador`
{puntos}   ·   Récord {record}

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

`movi.sin_senal_dia`
Ni una rayita. Acá el celular es un reloj.

`movi.marcar_casa`
Llamar a casa

`movi.despierta`
Nico, ¿por qué me llamás de la estación?
Tengo el teléfono acá al lado desde las once.

`movi.dormida`
¿Hola? ¿Nico? No, no dormía. Pará que prendo la luz.

`movi.contar`
Ma, ya viene la policía. Cerrá con llave. Después te explico.

`movi.callar`
Me voy a demorar con la caja. Era para avisarte, nada más.

`movi.luz`
¿Y vos estás adentro?
Haceme el favor de poner el pasador, Nicolás. Te espero levantada.

`movi.desconfiar`
Vos la caja la hacés en diez minutos.
Bueno. Dejo la luz de afuera prendida.

`movi.cuelgo`
Te tengo que cortar, ma.

`movi.copia`
Mamá cayó a la comisaría de Sampacho con la otra chomba en una bolsa. La que tenía puesta se la habían quedado para la causa.

`movi.auto`
Mi vieja se quedó en la parada hasta que me vio bajar. Cuando me abrazó me di cuenta de que había salido en pantuflas.

`movi.cartel`
A mamá le dije que se había hecho tarde. A la mañana siguiente compró el diario antes que yo.


> Piezas del pasado de Nico en el celular (juego/pasado.gd). Ver docs/diseno/NICO.md.

`pasado.sonando`
{quien}   ·   Llamada entrante   [{tecla_celular}] Atender

`pasado.privado`
Número privado

`pasado.capital_numero`
011 4204-1187

`pasado.remitente_avisos`
Avisos

`pasado.devolver_privado`
Número privado. No se puede devolver la llamada.

`pasado.devolver_capital`
Suena y suena. No atiende nadie.

`pasado.colgar`
Colgar.


### Las fotos del cumpleaños

`foto_cumple.controles`
[F] Acercar   [X] Dar vuelta

`foto_cumple.controles_zoom`
[F] Alejar   [X] Dar vuelta

`foto_cumple.ver_frente`
[X] Ver la foto

`foto_cumple.dedicatoria`
Los seis de Julián. Club El Tala.

### 11:05 · Elvira recibe el sobre en el kiosco

`kiosco.elvira_recibe_fotos`
¡Nico! Mirá quién se acordó del kiosco.
A ver las fotos… Mirá cómo salió mi nieto. ¿Vistes la boca toda roja? Cuando trajeron la torta ya se había comido las cerezas.

> Elegís un tema. Si preguntás por la revista, la charla sigue por el club. Si preguntás por la camioneta o por el hombre, sigue por la cantera.

`kiosco.nico_pide_revista`
Dice mamá si le guardó la revista.

`kiosco.elvira_guarda_revista`
Abajo de la caja la tengo, decile.
Mirá el vestido que le hizo mi hermana a la nena. Le duró limpio lo que tardaron en abrir la gaseosa.

`kiosco.nico_pregunta_por_camioneta`
¿Y esa chata naranja? ¿Es de acá?

`kiosco.elvira_reconoce_camioneta`
¿La de atrás del nene? Nos trajo las mesas del club.
Se quedó a comer una porción de torta ahí en la vereda, con el motor andando.

`kiosco.nico_pregunta_por_hombre`
¿Quién es el que quedó cortado en la foto?

`kiosco.elvira_reconoce_hombre`
¿El de la campera? Vino en la chata a traer los tablones.
Fijate, ahí atrás del nene se ve la trompa.

`kiosco.nico_pregunta_por_cantera`
¿No es la de la cantera?

`kiosco.nico_pregunta_por_club`
¿Ése de la foto es el salón del club?

`kiosco.elvira_confirma_club`
El del club, sí. Si vas para la cantera, preguntale a mi cuñado.
Ahí está, con el capot levantado.

`kiosco.elvira_indica_remis`
Preguntale a mi cuñado. Ahí lo tenés, con el capot levantado.
Desde las nueve dice que en diez minutos lo tiene andando.

`kiosco.nico_confirma_remis`
¿El del remís? Gracias, doña.

`kiosco.nico_agradece`
Gracias, Elvira.

### El remisero y el camino a la cantera

`remis.objetivo_buscar_remisero`
Buscá al remisero junto al auto pasando el kiosco. [M] Mapa

`remis.pista_auto`
Hablar con el cuñado de Elvira.

`remis.pista_ubicacion`
Buscá el auto con el capot levantado cerca del kiosco.

`remis.remisero_reconoce_a_beto`
La de Beto. A mí me sacó del barro en agosto y no me quiso cobrar.
Me tuvo que aguantar a mi suegra todo el viaje, encima. Un santo, el culiado.

`remis.remisero_vuelve_del_telefono`
¿Al teléfono vas? Justo venía de allá cuando me empezó a levantar temperatura.
Con la bici llegás antes que yo.

`remis.nico_pregunta_por_bici`
¿Se podrá pasar por ahí con la bici?

`remis.remisero_indica_camino`
Por la escuela, sí. Si vas al teléfono agarrá el camino de tierra.
Pero después te toca pegar la vuelta, ¿eh? El portón está con cadena.

`remis.nico_pregunta_por_radio`
¿De quién es la casa esa con la radio a todo lo que da?

`remis.vecino_indica_casa`
De Lito, el del remís. Del costado tiene la puerta abierta.
Para la cantera seguí por la de tierra, hasta el portón.

`lito.preguntar_domicilio`
¿Por acá vive Lito?

`lito.indicar_casa`
Ahí, donde se escucha la radio. Entrá por el costado.
Si vas a la cantera seguí por la de tierra. Ojo que el portón está con cadena.

`remis.nico_agradece`
Bueno, gracias. Suerte con eso.

`telefono_cantera.objetivo_probar`
Probá el teléfono amarillo al fondo de la huella de la cantera. [M] Mapa

`telefono_cantera.pista_camino`
Probar el teléfono de la cantera. [M] Mapa

`telefono_cantera.pista_cabina`
Seguí el camino de tierra hasta el portón. [M] Mapa

`cabina.rotulo`
CANTERA LA UNIÓN

`cabina.acceso`
ACCESO 2

`cabina.cabina`
AUXILIO

`cabina.cartel`
LÍNEA EXTERNA · 0

`cabina.probar`
Probar el teléfono

`cabina.tubo`
Levantar el tubo

`cabina.grabacion`
[Grabación] Cantera La Unión. Para llamar afuera, marque cero.

### 12:00 · Regreso a la gomería y charla con Sergio

`regreso.objetivo_buscar_libro`
Volvé a la estación. Buscá el libro sobre el escritorio de la gomería, a la izquierda del shop.

`regreso.pista_gomeria`
Volver a la estación y revisar el libro de la gomería.

`regreso.pista_estante`
La gomería queda a la izquierda del shop.

`regreso.accion_leer_libro`
Leer las últimas reparaciones

`regreso.titulo_libro`
Gomería   /   Trabajos a cuenta

`regreso.registro_cubiertas`
Gomería   /   Lunes 13

La Unión   ·   VDL 731
Dos usadas atrás. Una pierde por la válvula.

Beto dejó la llave del dos en el cajón de las mechas.
Acordate de darle el vuelto.

                   — Cacho

`regreso.almuerzo`
Mamá me espera a comer frente a la plaza. Puedo pasar antes de volver. [M] Mapa

`regreso.sergio_almuerzo`
Con Cacho dimos vuelta la oficina buscando esa llave.
¿Comiste? Te guardé media milanesa.

`regreso.nico_almuerzo`
Pasé por casa. Guardámela para la noche, que a las cuatro vuelvo.

`regreso.nota_patente`
Gomería · VDL 731. Dos cubiertas usadas, a cuenta de la cantera.

`regreso.objetivo_contarle_a_sergio`
Contale a Sergio lo que anotó el gomero.

`regreso.sergio_reconoce_cubiertas`
Ah, mirá dónde la puso. Con Cacho dimos vuelta la oficina buscando esa llave.
¿Te guardo la milanesa o comés en tu casa?

`regreso.nico_se_despide`
Me voy a casa. A las cuatro estoy de vuelta.


### 12:00 · Mariana en la gomería

> Frente a la gomería, con la rueda de auxilio del Clio en el piso. Mariana es de Villa María: tonada apenas. Es la única del día que no sabe nada de Nico. Charla opcional: si pasa, a la noche lo saluda por el nombre.

`mariana_dia.nombre`
La del Clio

`mariana_dia.saluda`
> Mariana.
Disculpá, ¿vos sos de acá? El gomero no está y a este aparato no le saco ni un soplido.
Tengo la de auxilio más baja que la que pinché.

`mariana_dia.nico_ayuda`
A ver, dejame. Hay que apretarle el pico.

`mariana_dia.nico_gomero`
Cacho vuelve a la una. Dejame que te la inflo yo.

`mariana_dia.se_presenta`
> Mariana, con la rueda inflada.
Ahí va. Me salvaste. Soy Mariana.
Vine a darle una mano a mi hermana con la feria de la escuela. ¿Y vos? ¿Sos de acá?

`mariana_dia.nico_nombre`
Nico. Más o menos de acá.

`mariana_dia.nico_delfin`
Nico. Más o menos. ¿Y ese delfín?

`mariana_dia.despedida`
> Mariana. Si Nico sólo dijo el nombre.
«Más o menos.» Bueno, Nico más o menos: si pincho de nuevo ya sé a quién buscar.
A la tarde me voy a Río Cuarto a buscar cosas para la feria. Vuelvo de noche por la 8.

`mariana_dia.delfin`
> Mariana. Si Nico preguntó por el delfín: lo cuelga del espejo delante de él.
Me lo trajo mi hermana de Mar del Plata. Lo cuelgo y a las dos cuadras lo saco, porque golpea.
A la tarde me voy a Río Cuarto y vuelvo de noche. Si pincho de nuevo, ya sé a quién buscar.

`mariana_dia.nico_chau`
Buen viaje.

`mariana_dia.nota`
> Conversaciones de la libreta.
Mariana, la del Clio blanco. Le inflé la de auxilio en la gomería. Ayuda a la hermana con la feria de la escuela. No me preguntó nada más.


### 12:00 · La casa frente a la plaza

> Almuerzo opcional de Nico. Si pasa antes de hacer el llamado todavía no están los fideos.

`casa.mama`
Mamá

`casa.numero`
128

`casa.accion_puerta`
Golpear la puerta de casa

`casa.cerrada`
Tenía la llave en el otro pantalón.

`casa.temprano`
¡Ahí vas a pisar! Recién pasé el trapo.
¿Te quedás? Todavía no puse el agua.

`casa.antes_de_comer`
Me falta un mandado. A la vuelta paso.

`casa.saludo`
¿Te lavaste las manos? Mirá el cuello que tenés.
¿Qué hiciste, te metiste abajo de un auto?

`casa.reencuentro`
Te tapé el plato con otro plato. Cuidado que está caliente.

`casa.acepto`
Es grasa de la cadena. ¿Me servís?

`casa.cambiarse`
¿Dónde me dejaste la otra chomba?

`casa.chomba`
En tu cama. Puse el bolso encima porque con la ventana abierta se me vuela todo.

`casa.ya_vuelvo`
Bancame que voy a ver.

`casa.apurado`
Tengo que volver a la estación, ma.

`casa.vianda`
Bueno, comé algo allá. Y traeme el táper que quedó en la heladera de Sergio. El cuadrado, el de la tapa celeste.

`casa.plato`
Mirar el plato

`casa.accion_almorzar`
Almorzar con mamá

`casa.accion_sobremesa`
Quedarse a charlar

`casa.comida`
Pasame el queso.
Ah… te llamó Rocío. Dos veces. Yo le dije que a esta hora ya estabas.

`casa.taller`
¿Te dijo si volvieron a abrir el taller?

`casa.hambre`
¿Me dejás comer un segundo?

`casa.turno`
¿Y vos le dijiste dónde trabajo?

`casa.vuelve_taller`
No, hijo. Le devolvió la llave al dueño.
Te manda la caja con tu hermana. Yo le dije que sí.

`casa.hambre_mama`
Comé, comé.
Te iba a decir que el domingo te trae las herramientas. Y que dejé el reloj en la mesita, por si dormís la siesta.

`casa.horario`
Le dije que estabas con Sergio. ¿Qué querías que le dijera?
Lo de la estación ya lo sabía. Me lo preguntó antes de que yo abriera la boca.

`casa.noche`
No pongas el despertador. Hoy me toca la noche.

`casa.preocupa`
¿Otra vez me dejaste la luz del pasillo prendida?

`casa.bici`
¿Con lo que se viene? Anoche junté la ropa a las corridas.
Cuando salgas llamame al fijo. Si llueve, ni se te ocurra volver pedaleando.

`casa.acordate`
La dejé para que no te lleves el aparador por delante.
¿Me hacés un favor? Llamame cuando salgas. Con lluvia, la bici queda allá.

`casa.prometo`
Te llamo. Si llueve le pido a Sergio que me alcance.

`casa.no_prometo`
No me esperes despierta. Voy viendo.

`casa.levanto`
Al primer ring corto y te llamo yo. Así no te gastás el crédito.

`casa.vecina`
Después te quejás de que pregunto.
La de enfrente sabe a qué hora llegás antes que yo.

`casa.un_rato`
¿Quedó algo para el postre?

`casa.adios`
Me voy, ma. Dejame la luz.

`casa.pan`
Duraznos en lata. Abrila vos, que al abrelatas le falta una patita.
El plato chico es para mí.

`casa.otra`
Dejá el almíbar en la lata que después lo uso para el bizcochuelo.

`casa.pregunta_azul`
¿Rocío te preguntó si me quedaba acá?

`casa.pregunta_sabado`
¿Qué es esa bolsa de ropa del pasillo?

`casa.telefono`
Me preguntó si todavía dormías en la piecita.
Qué sé yo qué le contaste vos. ¿Te da cosa que sepa?

`casa.verguenza`
Tengo treinta años y vos me estás lavando la ropa.

`casa.mentira`
Le había dicho que conseguí algo en Río Cuarto.

`casa.sueldo`
Y vos me pagaste la garrafa el jueves.
La chomba lavátela, si querés. Hay jabón blanco atrás de la canilla.

`casa.rotiseria`
Entonces llamala antes del domingo.
No me hagas andar acordándome de qué le dije a quién.

`casa.feria`
Es para la feria de la escuela. Dejé afuera el buzo de Racing.
Tenía una entrada cosida adentro del bolsillo, ¿puede ser?

`casa.hermana`
El buzo no, ma. ¿Vero viene el domingo?

`casa.helado`
Me la cosiste vos. Papá la quería tirar.

`casa.visita`
Tu hermana dice que sí. Viene en el de las nueve.
Anotátelo, que después me la dejás sola en la parada.

`casa.chocolate`
Y mirá si te lo iba a tirar yo.
Guardalo donde no tenga que andar revisando cada cosa que doy.

`casa.despedida`
Andá, que después te ponés a correr con la bicicleta y llegás todo transpirado.
Ah, y el táper, Nico. El celeste.

`casa.foto`
Mirar la foto de la heladera

`casa.foto_nota`
Necochea, enero del 96.

Papá sacó la foto con el dedo arriba del lente. Mi hermana se había cortado sola el flequillo y mamá la obligó a quedarse con la gorra hasta para entrar al agua.

Yo tenía veinte años y cara de saberlo todo.

`casa.tele`
Tocar la perilla del televisor

`casa.tele_nota`
El tres se veía mejor dejando la perilla a mitad de camino entre el dos y el tres.

El control seguía en la bolsa de plástico en la que había venido.

`casa.ventilador`
Prender el ventilador

`casa.apagar`
Apagar el ventilador

`casa.ventilador_nota`
En el dos hacía caminar la base. En el uno zafaba, si le doblabas un cartón y se lo ponías abajo de la pata.

`casa.herramientas`
Abrir la caja de tubos

`casa.taller_nota`
Del ocho al veintidós. Faltaba el trece.

Siempre lo llevaba en el bolsillo del mameluco. El último día lo dejé en el taller, en la mesa donde Rocío hacía las facturas.

`casa.bolso`
Revisar el bolso de Buenos Aires

`casa.bolso_nota`
Ocho meses y el bolso seguía a medio desarmar.

Entre la chomba y un jean, el boleto de Retiro y la llave del departamento de Sarandí. Había devuelto una sola copia. No sé para qué me quedé con la otra.

`casa.intimacion`
Leer el papel del bolsillo del bolso

`casa.intimacion_nota`
CARTA DOCUMENTO   ·   Sarandí, 2 de marzo de 2006

Intimo a usted a que en el plazo de 48 horas abone el saldo del pagaré firmado a mi favor, bajo apercibimiento de iniciar las acciones legales que correspondan.

Abajo, en birome y con otra letra: «No hace falta abogado, Nico. Vos sabés dónde estoy».


`casa.carta`
Leer las cuentas de marzo

`casa.carta_nota`
Última quincena .......... $ 305
Pieza .................... $ 230
Micros ................... $  64
Al Ruso .................. lo que se pueda

Quedan once.

Sergio me espera el viernes en la parada con la chata. Sacarle las patas a la cama antes.

`casa.racing`
Mirar la calcomanía

`casa.racing_nota`
A los trece la pegué por adentro. Desde la calle se leía al revés.

Un verano traté de despegar la R para llevármela a Sarandí. Me quedó la marca de la uña en el vidrio.

`casa.cuaderno`
Abrir el cuaderno de las vacaciones

`casa.cuaderno_nota`
Vacaciones de invierno, 1988. Rifa del club El Tala.

Le vendí seis números a Sergio. Se ganó la bicicleta roja y la dejó en la estación. Todavía tenía el mismo timbre.



### 12:00 · Número privado

> Suena el celular de Nico camino a la estación o en la casa. Si no atiende, queda en Perdidas.

`pasado.privado_silencio`
…

`pasado.nico_hola`
¿Hola?

`pasado.nico_quien`
¿Hola? ¿Quién habla?

`pasado.privado_ruta`
Del otro lado, nadie. Tránsito, como de ruta. Un camión pasó cerca del tubo.
Dije «hola» dos veces más y cortaron.


## Tarde

### 14:30 · La siesta: Chiquito

> Misión secundaria. Chiquito no volvió del pueblo. Las pistas se pueden perder; a los seis minutos la pista se vuelve precisa y a los diez vuelve solo. Sergio y los vecinos, tonada apenas.

`chiquito.relato_nico`
Comí en lo de mi vieja. A las dos y media sonó el teléfono de la casa. Era Sergio: Chiquito se había ido a la mañana y no había vuelto. Fui antes de hora.

`chiquito.objetivo_buscar`
Buscá a Chiquito. Salió para el lado del pueblo.

`chiquito.objetivo_preguntar`
Buscá a Chiquito. En el pueblo alguien lo tiene que haber visto.

`chiquito.objetivo_seguir_rastro`
Buscá a Chiquito por el fondo del pueblo, pasando el club.

`chiquito.objetivo_fondo`
Chiquito ladra en el alambrado del fondo, pasando el club.

`chiquito.objetivo_cortar`
Cortá la tanza para soltar a Chiquito.

`chiquito.objetivo_volver`
Volvé a la estación. Chiquito ya agarró para allá.

`chiquito.sergio_pide`
> Sergio, en la caja.
Desde las once que no aparece. Se va seguido, pero a comer vuelve siempre.
Pegate una vuelta por el pueblo antes de entrar. Si lo ves, traelo.

`chiquito.nico_voy`
Voy. En algún lado tiene que estar.

`chiquito.nico_pregunta_si_se_fue`
¿Se fue solo o atrás de alguien?

`chiquito.sergio_con_quien`
Y qué sé yo. Se le va atrás a cualquier chata que le silbe.
La pelota no está en la cucha. Fijate si la ves.

`chiquito.accion_preguntar`
Preguntar por Chiquito

`chiquito.testigo_chata`
> Raúl, el del corral.
¿El perro de la YPN? Lo vi a la mañana, sí. Iba al trote atrás de una chata naranja, para el lado del club.
La chata iba despacito, como esperándolo.

`chiquito.nota_chata`
Raúl vio a Chiquito a la mañana atrás de una chata naranja, para el lado del club. La chata iba despacio.

`chiquito.testigo_fondo`
> El nieto.
Ladraba allá en el fondo, pasando la cancha. Yo no fui porque mi abuelo no me deja ir al alambrado.

`chiquito.nota_fondo`
El pibe lo oyó ladrar en el fondo, pasando la cancha del club.

`chiquito.testigo_abuelo`
> El hombre del banco. Contradice al nieto.
No, no. Ese perro agarró para la ruta, para el lado de Sampacho. Lo vi con estos ojos.
No le haga caso al chico, que inventa.

`chiquito.nota_abuelo`
El del banco jura que agarró para la ruta. El nieto dice que para el fondo.

`chiquito.testigo_ladridos`
> Elvira, en el kiosco.
Desde el mediodía que oigo ladrar para el lado del club. Pensé que era el cimarrón ese que anda de noche.
Si es Chiquito, debe estar muerto de sed.

`chiquito.nota_ladridos`
Elvira oye ladridos desde el mediodía, del lado del club.

`chiquito.nico_agradece`
Gracias. Voy a ver.

`chiquito.libreta_pelota`
La pelota de Chiquito estaba tirada en el atajo.

`chiquito.pelota_atajo`
La pelota de Chiquito, en el medio de la huella. No la suelta ni para comer.

`chiquito.ladridos_lejos`
Un ladrido, lejos. Del lado del club. Era el de él.

`chiquito.se_callo`
> Silencio con causa: el perro se queda quieto.
Se calló de golpe. Me quedé quieto para oír y no oí nada.

`chiquito.pista_fondo`
> A los seis minutos sin encontrarlo.
Ladraba del lado del club. En el fondo, donde termina la calle y empieza el alambrado.

`chiquito.enganchado`
Ahí estaba. Enganchado al alambrado con una tanza de pescar, dos vueltas en el collar y un nudo. Los perros no hacen nudos.

`chiquito.escondido`
Estaba abajo del acoplado viejo, temblando, con un pedazo de tanza colgando del collar. No quería salir.

`chiquito.accion_cortar`
Cortar la tanza

`chiquito.empuje_cortar`
Con la mano no salía. Tenía el facón en el cinto.

`chiquito.del_otro_lado`
> Lo ve desde la orilla de la laguna, con el alambrado en el medio.
Desde ese lado no llegaba: el alambrado estaba en el medio. Había que dar la vuelta por la tranquera.

`chiquito.bajar_de_la_bici`
Arriba de la bici no llegaba. Tenía que bajarme.

`chiquito.tanza_cede`
Tiró tanto que la tanza se cortó sola.

`chiquito.facon_del_viejo`
> La primera vez que lo saca.
El facón de mi viejo. Él lo usaba para carnear y para pelar naranjas. Cortó la tanza sin que yo hiciera fuerza.

`chiquito.sale_disparando`
Salió disparando para el lado de la estación. Ni me miró.

`chiquito.barro_cantera`
> La pista del camino de la cantera.
Tenía las patas coloradas hasta la panza. Tosca. Por acá hay tosca en un solo lado: el camino de la cantera.

`chiquito.volvio_solo`
> A los diez minutos sin encontrarlo.
Sonó el Nokio. Sergio: Chiquito había vuelto solo, con media tanza colgando del collar.

`chiquito.sergio_recibe`
¿Con tanza, en el alambrado? Del lado del club no pesca nadie. Y mirale las patas: eso es tosca de la cantera.

`chiquito.sergio_solo`
Apareció solo, embarrado hasta las orejas. Dejá, ya está. Andá entrando.

`chiquito.se_le_tira`
> 03:25, si Nico lo soltó a la siesta y Beto lo agarra de la manga.
Chiquito le ladraba a las piernas, con el lomo erizado. Nunca lo había oído ladrar así.


### 16:20 · Preparar el shop

`turno.relato_nico`
A los treinta volví a dormir en la cama de una plaza. Ese día mi vieja me dejó la chomba en el respaldo de la silla. Me la puse húmeda. Sergio ya me había llamado dos veces.

`turno.objetivo_preparar_shop`
Dejá listo el shop. En {tecla_ronda} tenés la lista de Sergio.

> Al terminar la limpieza y la reposición.

`turno.soltar_antes_de_hablar`
Listo. Dejá lo que tenés en la mano y avisale a Sergio en la caja.

`turno.objetivo_avisar_a_sergio`
Avisale a Sergio que terminaste. Está en el mostrador.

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

### 16:20 · Mamá escribe por un señor

`pasado.sms_madre_senor`
Vino un senor a preguntar por vos. Dijo que era amigo de Buenos Aires. No le abri. Quien es?

Mamá

`pasado.sms_madre_como`
¿Cómo era?

`pasado.sms_madre_no_abras`
No le abras a nadie, ma. Esta noche te explico.

### 16:20 · Rocío llama al celular

> Opcional. Suena mientras Nico tiene la lista de Sergio.

`pasado.rocio_hola`
¿Nico? Soy yo. No cortes.
¿Te agarro trabajando?

`pasado.nico_rocio_apurado`
Estoy en el trabajo, Ro. Rápido.

`pasado.nico_rocio_paso`
¿Pasó algo?

`pasado.rocio_caja`
Le mandé la caja de tubos a tu hermana. La cerré con cinta, no la abrí.
Y llamaron otra vez al departamento. Preguntaban por vos.

`pasado.nico_rocio_quien`
¿Quién llamó?

`pasado.nico_rocio_nadie`
No le digas a nadie dónde estoy.

> Rocío contesta según la pregunta anterior.

`pasado.rocio_hombre`
Un hombre. No dejó nombre. Preguntó si seguías en la estación.
Yo no le dije nada, Nico. ¿No me habías dicho que estabas en Río Cuarto?

`pasado.rocio_donde`
¿A quién le voy a decir? Si ni yo sé.
Tu mamá me dijo que en una estación. ¿No era que estabas en Río Cuarto, en una agencia?

`pasado.nico_rocio_mentira`
Te dije Río Cuarto para que no me busques.

`pasado.nico_rocio_corta`
Te tengo que cortar. Estoy atendiendo.

`pasado.rocio_numero`
Ya sé.
Cambiá el número, Nico. Es lo único que no cambiaste.

`pasado.rocio_chau`
Siempre estás atendiendo.
Chau, Nico.

### 16:20 · Sergio pregunta por el taller

> Opcional. Al hablar con Sergio mientras queda algo de la lista. Se juega una sola vez.

`pasado.sergio_pregunta`
Nico, vení un segundo, que estamos solos.
Tu vieja me dijo que allá tenías un taller. ¿Por qué lo cerraste?

`pasado.nico_verdad`
No me daban los números. Le pedí plata a quien no tenía que pedirle.

`pasado.nico_excusa`
La crisis, Sergio. Cerraron todos.

`pasado.nico_corto`
¿Me lo preguntás vos o mi vieja?

`pasado.sergio_valora`
Por lo menos lo decís.
¿Y hay alguien allá que te recomiende? Un cliente. Alguien a quien yo pueda llamar.

`pasado.sergio_duda`
La crisis fue hace cinco años, pibe.
¿Hay alguien allá que te recomiende? Alguien a quien yo pueda llamar.

`pasado.sergio_corta`
Te lo pregunto yo, que te pago.
Seguí con lo tuyo.

`pasado.nico_cliente`
Atilio. Uno de una moto roja. Le hice el motor tres veces.

`pasado.nico_nadie`
No. Allá no me queda nadie.

`pasado.sergio_osvaldo`
Tu viejo me fió tres meses de gasoil en el ochenta y nueve. Sin firmar un papel.
Por eso estás acá.
Anotá todo, aunque no carguen. Y que no falte un peso.

`pasado.nico_promete`
No te va a faltar nada.

`pasado.nico_sabe`
Ya sé por qué estoy acá.

`pasado.nico_sigo`
Bueno. Sigo.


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

### La llamada con la radio de fondo

`llamada_extrana.accion_atender`
Atender el fijo

`llamada_extrana.radio_repetida`
Era la misma radio que tenía al lado. Salía por el tubo, un poquito después.

`llamada_extrana.respiracion`
¿Hola?… Nada. Se quedó ahí, respirando.

`llamada_extrana.campanita`
[Campanita de la bici]

### 17:15 · Beto llega al surtidor

`visita_beto.sergio_anuncia_beto`
¡Beto! Mirá quién se acordó de nosotros.
Nico, andá vos, que tengo las manos llenas de grasa. Si pregunta por el vuelto, se lo dejé a Cacho.

`visita_beto.nico_responde`
Voy.

`visita_beto.objetivo_salir`
Hay un hombre de chaleco en el surtidor 2. Salí a atenderlo.

`visita_beto.beto_saluda`
¿Vos sos Nico?
Te acomodé la cadena de la bici. Estaba flojita, ojo si te parás en los pedales. ¿Está Sergio por ahí?

`visita_beto.nico_ofrece_llamar_sergio`
Sí, ahí lo llamo.

`visita_beto.beto_explica_corte`
Dejalo, después paso. Se hundió una alcantarilla en la curva y tengo a un pibe solo ahí.
¿Me ponés la flecha que dejé en el cruce? Para el lado de la escuela.

`visita_beto.nico_pregunta_por_cantera`
Disculpe, ¿usted trabaja en la cantera?

`visita_beto.beto_explica_auxilios`
Sí, hago los auxilios. Se vino abajo una alcantarilla en la curva.
¿Me das una mano? En el cruce dejé una flecha. Hay que ponerla para el lado de la escuela.

> Preguntas opcionales según lo que Nico descubrió en El Tala.

`preguntas_beto.nico_foto`
¿La 731 es suya? Está en las fotos del cumple.

`preguntas_beto.beto_foto`
Mirá vos. Le dije que me avisara y corría la chata.
Escuchame, cedió una alcantarilla en la curva. ¿Me ponés la flecha del cruce para la escuela?

`preguntas_beto.nico_ciclista`
¿Es la suya la que estaba cruzada en la huella?

`preguntas_beto.beto_ciclista`
Sí. Le hice señas al de la bici y se mandó igual.
Se hundió la alcantarilla de la curva. ¿Me acomodás la flecha del cruce para la escuela?

`preguntas_beto.nico_horario`
¿Usted anduvo diciendo que cerrábamos a las diez?

`preguntas_beto.beto_horario`
¿Yo? Si a las once vengo a cargar acá.
Se cayó una alcantarilla en la curva. ¿Me apuntás la flecha del cruce para la escuela?

`visita_beto.nico_pregunta_por_remis`
¿Usted le pidió un coche a Lito de parte nuestra?

`visita_beto.beto_evade_pregunta`
¿Otra vez Lito con eso? Después te cuento.
Se cayó la alcantarilla de la curva. ¿Me girás la flecha del cruce para la escuela?

`visita_beto.nico_pregunta_por_salida`
¿Y los autos por dónde salen después?

`visita_beto.beto_indica_silos`
Por los silos salen a la ocho.

`visita_beto.beto_entrega_mariposa`
Tomá, llevate otra mariposa.
Ponela del lado de atrás, que con el viento se afloja.

`visita_beto.nico_acepta`
Gracias. Voy hasta el cruce y le aviso.

### 18:00 · La flecha en el cruce

`cruce.feria`
Feria escolar

`cruce.domingo`
DOMINGO 19   ·   11 HS

`cruce.derecho`
Seguí derecho

`cruce.ver_aviso`
Leer el aviso de la escuela

`cruce.aviso_dia`
«Seguí derecho». La erre de mi vieja. La hace igual en la lista del súper.

`cruce.aviso_cambiado`
Le atornillaron una chapa al cartel de mi vieja. Justo arriba de «Seguí derecho».

`cruce.aviso_chapa`
Los dos tornillos de la chapa están nuevos. El resto del cartel se cae a pedazos.

`cartel.objetivo_apuntar_escuela`
En el cruce de El Tala, apuntá la flecha hacia la escuela. [M] Mapa

`cartel.consultar_a_sergio`
Antes de ir al cruce podía preguntarle a Sergio.

`cartel.sergio_indica_escuela`
Por la escuela salís bien. A mi viejo lo sacó Beto el día de la inundación.
Si te dice que pases por ahí, hacele caso.

`cartel.sergio_repite_camino`
Sí, Nico, por la escuela. Ojo al cruzar la ocho.

`cartel.nico_confirma`
Bueno, ya voy.

`cartel.accion_acomodar`
Acomodar la flecha hacia El Tala

`cartel.flecha_caida`
La flecha estaba boca abajo. De frente tenía el kiosco. A la izquierda, la cantera.

`cartel.opcion_enderezar`
Ajustarla derecho, hacia la escuela.

`cartel.opcion_revisar_tornillos`
Mirar los tornillos antes de tocarla.

`cartel.una_mariposa`
Tenía una sola mariposa. Abajo de la pintura naranja se leía «Acceso 2». La ajusté todo lo que pude.

`cartel.con_repuesto`
Puse la de Beto del otro lado. Abajo de la pintura naranja se leía «Acceso 2».

`cartel.accion_ajustar`
Apuntar hacia la escuela.

`cartel.camino_escuela`
Derecho al kiosco. La escuela queda pasando las casas.

`cartel.objetivo_volver_a_beto`
Volvé al surtidor 2 y avisale al hombre del chaleco.

`despedida_beto.beto_pregunta_horario`
¿Agarró bien la rosca? Te debo una.
A la vuelta paso a buscar el cartel. ¿Hasta qué hora lo encuentro al gordo?

`despedida_beto.nico_queda_solo`
Hasta las ocho. Después quedo yo.

`despedida_beto.nico_dice_que_son_dos`
Hoy hacemos la noche los dos.

### 19:46 · Los tanques y el relevo

`relevo.cartel`
MEDICIONES

`registro_camioneta.titulo`
PLANILLA DE GUARDIA

`relevo.objetivo_medir_tanques`
Medí los dos tanques del playón y pasá los niveles a la planilla azul del depósito.

`relevo.ubicacion_medidores`
Junto al baño, en el piso. Abrí la tapa verde y la amarilla con las manos libres.

`relevo.pista_medicion`
Las tapas verde y amarilla, en el piso del playón junto al baño. {tecla_ronda} Detalles

`relevo.pista_planilla`
Parate sobre cada tapa con las manos libres y usala. Después, la planilla azul del depósito. {tecla_ronda} Detalles

> Con un tanque medido. Nombra el que falta.
`relevo.falta_tanque`
Falta el tanque de {tanque}. La otra tapa está al lado.

> Tercera vuelta de la pista. Sergio sigue en la caja hasta el relevo.
`relevo.sergio_tapas`
Sergio · Las tapas, Nico. La verde y la amarilla, en el piso al ladito del baño. Se levantan con la mano, nomás.

`relevo.sergio_planilla`
Sergio · La planilla azul está colgada en el depósito, entrando a la izquierda. Pasá los dos números, ¿viste?

`registro_camioneta.accion_leer_patente`
Anotar la patente de la camioneta

`registro_camioneta.pintura_patente`
VDL 731. Abajo de la pintura nueva todavía se leía «La Unión».

`registro_camioneta.objetivo_registrar`
Anotá la camioneta en la planilla roja colgada detrás de la caja.

`registro_camioneta.accion_anotar`
Anotar VDL 731

`registro_camioneta.asiento_planilla`
17:15   ·   VDL 731   ·   Sin carga.

`relevo.objetivo_volver_al_mostrador`
Volvé al mostrador para el cambio de turno.

`relevo.sergio_pide_anotar`
¿Anotaste la chata? Hacé lo mismo con todos, aunque no carguen.
Si después me vienen a reclamar algo, por lo menos sé a qué hora fue.

`relevo.nico_pregunta_por_corte`
¿Hasta qué hora está cortada la ruta?

`relevo.sergio_explica_corte`
¿El de la curva? Me dijo Beto que iban a estar un rato.
Si llueve cerrá el frente y atendé por la ventanilla. A las seis te relevo.

`relevo.nico_pide_bici`
¿Me dejás la bici?

`relevo.sergio_pide_dejarla_bajo_techo`
Sí, pero dejámela bajo techo. La última vez me volví parado de lo mojado que estaba el asiento.
Si llueve, cerrá el frente y atendé por la ventanilla.

`relevo.nico_se_despide`
Hasta mañana, Sergio.

### 19:46 · Un 011 pregunta por Nicolás

> Suena el celular antes del relevo. Si no atiende, queda en Perdidas.

`pasado.capital_pregunta`
¿Nicolás?

`pasado.nico_capital_si`
Sí. ¿Quién habla?

`pasado.nico_capital_no`
Está equivocado.

`pasado.capital_bueno`
Ah, bueno.
Bueno.

`pasado.capital_silencio`
…

`pasado.capital_corto`
Cortaron. 011, cuarenta y dos cero cuatro. Sarandí.

`pasado.capital_escucha`
No cortó. Se quedó escuchando hasta que corté yo.

> Sergio se despide con una línea según la charla de las 16:20.

`pasado.sergio_cierre_verdad`
Nico.
Lo que me contaste a la tarde queda entre nosotros. Pero la caja la cuento igual.

`pasado.sergio_cierre_excusa`
Nico.
A la mañana cuento la caja. No lo tomes a mal.

`pasado.sergio_cierre_corto`
Nico.
La llave de la caja queda en el platito. A las seis la cuento delante tuyo.

`pasado.nico_cierre`
Está bien, Sergio.


### Consulta opcional a Elvira sobre el corte

> Disponible desde el cruce hasta la visita de la familia si Nico desconfió de Beto.

`verificar_corte.accion_llamar`
Llamar a Elvira por el corte

`verificar_corte.pista_llamar`
Podés llamar al kiosco desde el fijo y preguntar por el corte.

`verificar_corte.elvira_confirma_sodas`
¿La curva? Recién me trajeron las sodas por ahí.
Esperá que le pregunto al muchacho… Dice que pasó lo más bien, Nico.

`verificar_corte.nico_agradece`
Gracias, Elvira. Si llega a saber algo, ¿me avisa?

## Noche

### 20:15 · La familia rumbo a Monte Hermoso

`familia.relato_nico`
Sergio se fue a buscar al nene. Me dejó la llave de la caja en el platito del vuelto.

`familia.objetivo_salir_al_surtidor`
Salí al playón. Te esperan junto al surtidor 2.

`familia.padre_pide_nafta`
Buenas. Treinta de súper, por favor.
¿Te puedo pedir que le pases el secador al vidrio? El de atrás viene contando los bichos y ya me tiene loco.

`familia.nico_pregunta_destino`
Dale. ¿Hasta dónde van?

`familia.padre_cuenta_viaje`
Monte Hermoso. Le dije que cuando llegara a cien íbamos a ver el mar.
Ya va por doscientos.

`familia.nico_ofrece_cargar`
Le dejo dos o tres, así sigue contando.

### Carga y cobro · Secuencia compartida con Mariana

`venta.objetivo_cargar`
En el surtidor 2, usá el pico para cargar $30 de súper.

`venta.accion_cargar`
Cargar $30 de súper

`venta.cargando`
Cargando súper…

`venta.objetivo_lavar`
Sacá el secador del balde junto al auto. Pasalo por el vidrio o usá {tecla_usar} en el balde tres veces.

`venta.pista_secador`
Limpiar el parabrisas.

`venta.pista_vidrio`
El secador está en el balde junto al auto.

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

`parabrisas.delfin`
Del espejo colgaba un delfín azul. Tenía uno igual mi hermana.

`venta.objetivo_colgar_pico`
Volvé a colgar el pico en el surtidor 2.

`venta.accion_colgar_pico`
Colgar el pico

`venta.objetivo_cobrar`
Cobrá los $30 en la caja del shop.

`venta.accion_cobrar`
Cobrar $30 e imprimir ticket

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

`venta.objetivo_retirar_ticket`
Retirá el ticket de la impresora junto a la caja.

`venta.accion_retirar_ticket`
Retirar ticket

`venta.accion_anotar`
Anotar la venta

`venta.pista_planilla`
Pasá las dos medidas a la planilla azul. En el depósito, entrando a la izquierda.

`venta.objetivo_entregar_ticket`
Llevale el ticket a quien espera en el surtidor 2.

`venta.accion_entregar_ticket`
Entregar ticket y dar indicaciones

### Indicaciones para la familia

`familia.objetivo_anotar`
Anotá la patente en la planilla roja colgada detrás de la caja.

`familia.registro`
CTP 219   ·   $30. Le llevo el ticket al padre.

`familia.padre_pregunta_camino`
Antes de salir, una más. El del chaleco me mandó a preguntar acá. ¿En el cruce hay que doblar o sigo derecho?

`familia.nico_indica_flecha`
Sigan la flecha naranja en el cruce.

`familia.nico_indica_kiosco`
Todo derecho por el kiosco. No doblen a la cantera.

`familia.nico_sugiere_kiosco`
Yo seguiría derecho hasta el kiosco. Es todo asfalto.

`familia.nico_confirma_con_sodero`
Derecho por el kiosco. Recién me confirmaron que se puede pasar.

### 21:35 · Oscar y el parte de tránsito

`matrimonio.objetivo_atender_ventanilla`
Atendé por la ventanilla del shop.

`matrimonio.oscar_pide_radio`
Buenas noches. ¿Usted tiene radio ahí?
Mi señora dice que habilitaron la ruta. Yo escuché «habilitada», pero no alcancé a oír cuál.

`matrimonio.nico_enciende_radio`
Un segundito que la pongo.

`matrimonio.objetivo_buscar_parte`
Buscá el parte de tránsito en la radio del mostrador.

`matrimonio.accion_escuchar`
Escuchar el parte de tránsito

`matrimonio.titulo_boletin`
AM 740   /   Boletín de las nueve y media

`matrimonio.boletin`
Lluvias aisladas al sur de la provincia. Demoras por obras en la ruta 35.

«En la ocho, entre Río Cuarto y Villa Mercedes, se circula con normalidad…»

La última palabra se perdió con la estática.

`matrimonio.objetivo_volver_a_oscar`
Contale a Oscar qué dijeron en la radio. Volvé a la ventanilla.

`matrimonio.oscar_pregunta_demoras`
¿Qué dijeron, al final? Tengo a mi señora recién operada.
Si me meto en el ripio, me hace bajar a mí.

`matrimonio.nico_indica_ruta`
Las demoras son en la 35. Por la ocho puede ir tranquilo.

`matrimonio.nico_indica_desvio`
Acá me avisaron otra cosa. Siga la flecha de El Tala.

### 22:13 · Mariana y el Clio

> La carga y el cobro usan los textos de la sección de las 20:15.

`mariana.pide_nafta`
Hola, ¿me ponés treinta de súper?
Perdón, te vi venir y justo me apareció una rayita en el teléfono. Ahí se fue.

`mariana_dia.saluda_de_noche`
> En lugar de la anterior, si Nico la conoció al mediodía.
¡Nico! El de la goma. ¿Me ponés treinta de súper?
Perdón, te vi venir y justo me apareció una rayita en el teléfono. Ahí se fue.

`mariana.nico_ofrece_telefono`
Si querés llamar, te presto el de acá.

`mariana.explica_llamada`
Gracias. Era para avisarle a mi hermana que ya llego.
Quedé en llamarla desde Río Cuarto y me colgué, ¿vistes? Si llama acá y pregunta por Mariana, soy yo.

`mariana.nico_pregunta_por_delfin`
¿Ese golpecito es el delfín del espejo?

`mariana.recuerda_regalo`
Sí. Me lo trajo mi hermana de Mar del Plata.
Cada vez que la veo lo cuelgo, y a las dos cuadras lo saco. Soy Mariana, por si llama preguntando por mí.

`mariana.nico_anota_telefono`
Nico. Te anoto el fijo atrás del ticket, por las dudas.

`mariana.objetivo_anotar`
En la planilla roja de detrás de la caja, anotá el Clio y escribí el teléfono en el ticket.

`mariana.registro`
BXR 406   ·   $30. Al dorso del ticket, el teléfono de acá.

`mariana.pregunta_camino`
¿Escuchaste esos dos bocinazos? Mi hermana me hace así.
Quedamos en la escuela de El Tala. ¿Por dónde voy?

`mariana.nico_indica_flecha`
Sí, en el cruce seguí la flecha naranja.

`mariana.nico_confirma_flecha`
Seguí la flecha, la acabo de enderezar. Te deja en la escuela.

`mariana.nico_indica_kiosco`
Derecho al kiosco. Si te paran en la curva no los sigas.

`mariana.nico_sugiere_kiosco`
Seguí derecho hasta el kiosco. Ahí preguntale a Elvira.

`mariana.nico_menciona_sodero`
A la tarde el de la soda pasó por el kiosco. Yo iría por ahí.

### 23:35 · Rubén pregunta por la camioneta

`ruben.pregunta_por_flecha`
Nico, ¿quién puso la flecha a la entrada de El Tala?
Casi me llevo puesto a un culiado que estaba ahí agachado.

`ruben.nico_admite_colocacion`
Yo la puse. ¿Cómo que había alguien?

`ruben.nico_avisa_cambio`
La puse yo, Rubén. Después me la cambiaron de lado.

`ruben.describe_chaleco`
Uno de chaleco. Le hice luces y se tapó la cara con el brazo.
La chata la tenía de culata, sin luces. ¿No habrá parado acá?

`ruben.nico_busca_patente`
A la tarde paró uno así. Bancame que busco la patente y me fijo en la cámara.

`ruben.objetivo_revisar_planilla`
Buscá la hora de la camioneta en la planilla roja, detrás de la caja.

`ruben.pregunta_hora`
Anoté la chata en la planilla roja, la que cuelga detrás de la caja.

`ruben.hora_registrada`
17:15. Voy a mirar las grabaciones en el monitor de la caja.

`ruben.falta_revisar_planilla`
A la mañana ya había estado acá. Me falta la patente para Rubén: está en la planilla roja.

`ruben.registro_sin_carga`
Una sola entrada de la chata en todo el día.

### Monitor de la caja · El surtidor y la entrada

`camara.objetivo_revisar_tomas`
Revisá las tres tomas con las flechas en el monitor de la caja.

`camara.accion_revisar`
Revisar la cámara del playón

`camara.descripcion`
Desde ahí se veía el playón.

`camara.titulo_en_vivo`
CÁMARA 02    /    PLAYÓN    ·    EN VIVO

`camara.accion_ver_grabacion`
Revisar las grabaciones del día

`camara.controles_rebobinar`
[{tecla_tomar}]  Volver a la cinta      [{tecla_usar}]  Cerrar

`camara.titulo_grabacion`
01/03    ·    PLAYÓN     17:15

`camara.hora_surtidor`
01/03    ·    SURTIDOR 2     17:15

`camara.descripcion_camioneta`
El de chaleco bajó de la camioneta. La dejó al lado del surtidor dos.

`camara.controles_volver_al_vivo`
[← →] o rueda   Cambiar toma      [{tecla_tomar}]  En vivo      [{tecla_usar}]  Cerrar

`camara.hora_timbre`
02/03    ·    ENTRADA     10:32:17

`camara.hora_mirada`
03/03    ·    ENTRADA     10:32:22

`camara.nota_playon`
Ésa es la chata. A ver si al tipo se le ve la cara en la otra cámara.

`camara.nota_timbre`
Me dijo que me había ajustado la cadena. Ahí está con la mano en el timbre.

`camara.nota_mirada`
Ahí levantó la vista. Miraba fijo a la cámara. Yo todavía no había llegado.

`camara.controles_hablar_con_ruben`
[{tecla_usar}]  Cerrar y hablar con Rubén en la ventanilla

`ruben.objetivo_contar_patente`
VDL 731. Volvé a la ventanilla y contale a Rubén lo que viste.

`ruben.reconoce_a_beto`
¿Siete tres uno, me dijiste? Es Beto.
En julio me cobró ochenta mangos por sacarme de ese barro. Y el que me hizo entrar por ahí también fue él.

`ruben.pregunta_por_alambre`
¿VDL 731? La de Beto. ¿Viste si el cartel ese decía «Acceso 2»?
En julio me hizo doblar ahí. Después vino él mismo a cobrarme el auxilio.

`ruben.nico_avisa_al_pueblo`
Andá avisando en el pueblo. Yo me voy hasta el cruce.

`ruben.nico_pregunta_por_bici`
A las diez y media ya estaba acá, tocando la bici de Sergio. ¿Qué hacía a esa hora?

`ruben.beto_pregunto`
¿A las diez y media? A las diez me lo crucé en la gomería.
Me preguntó a qué hora entrabas vos.

`ruben.esperar_salida`
En cuanto se fuera Rubén, me iba al cruce.

`ruben.registro`
Rubén · avisar

### Llamadas opcionales desde la estación

`telefono.elvira_ultimo_micro`
¿Nico? Elvira. Pasó el último micro.
El chofer me dijo que vino por la ocho y que de corte, nada. ¿Quién te dijo a vos que estaba cortada?

`telefono.nico_pide_aviso`
Un hombre de chaleco. ¿Me avisa si lo ve?

`telefono.linea_ocupada`
Me daba ocupado.

`telefono.saludo_preventivo`
Destacamento de El Tala. Buenas noches.

`telefono.nico_denuncia_desvio`
En el cruce del kiosco están desviando autos hacia la cantera. Manden a alguien, por favor.

`telefono.responde_destacamento`
Destacamento de El Tala. ¿Hola? Lo escucho lejos.

`telefono.nico_pide_movil`
Nicolás, de la estación. Manden un móvil al portón dos.

`telefono.colgar`
Colgar.

`telefono.movil_en_camino`
Ya les di el número del portón. ¿Cuánto pueden tardar desde El Tala?

### De noche, sin dueño

> Acontecimientos espontáneos (desvio_espontaneos.gd), de las 19:46 a las 02:00. Cada partida trae algunos, en distinto orden. Ninguno se explica: cada uno se puede leer como Beto, como el pasado de Nico o como paranoia, y todos tienen una causa posible en el mundo.

> La llamada muda: suena el Nokio con «Número privado», entre las 21:35 y las 23:35, si hay señal.
`noche.muda_linea`
…

`noche.muda_corta`
Nadie. Del otro lado, viento, igual al de acá afuera. Algo que podía ser una respiración o la línea.
Dije «hola» una vez más y cortaron.

> El aullido. Lejos, del lado de las sierras. Después se calla el campo. Si Nico oyó a Cacho o a los de la plaza, piensa en ellos.
`noche.aullido_piensa`
Eso no fue un perro. O sí. Qué sé yo cómo aúlla un perro en el campo.

`noche.aullido_cacho`
Cacho dice lobo. El de la plaza dice perro. Yo soy de Sarandí: para mí todo lo que aúlla es un perro.

`noche.aullido_otra_vez`
Otra vez, para el lado de las sierras. Después, nada. Ni los grillos.

> Nico se frena en el playón y suena un paso más, atrás. El alero hace eco.
`noche.pisada_piensa`
Me paré y sonó un paso más. El eco del techo del playón. Tiene que ser el eco.

> Fumando en la silla de afuera: se calla todo y, al rato, una pisada en el ripio.
`noche.pucho_silencio`
Se calló todo. Los grillos, la ruta, los perros. Todo junto, como cuando alguien entra a una pieza.

`noche.pucho_vuelve`
Una pisada en el ripio, atrás. Una sola. Cambió el viento, nada más. Terminé el pucho igual.

> Con un relámpago, las vacas del molino miran todas a un punto a espaldas de Nico.
`noche.vacas_piensa`
Con el relámpago las vi: las vacas del molino, todas paradas, mirando para acá. Para atrás mío.

> Un camión frena frente a la estación y alguien grita desde la cabina. Osvaldo hacía la 8: puede ser un compañero del padre.
`noche.conocido_grito`
Un camión baja un cambio frente a la estación. Desde la cabina, a los gritos: «¡Eh, Nicolás! ¡Saludos al Osvaldo!»

`noche.conocido_piensa`
Mi viejo hizo la 8 veinte años. Cualquiera de esos lo conocía. Lo que no sé es cómo me reconoció a mí, de noche y de espaldas.

> El viento en la chapa del alero, o alguien atrás del local.
`noche.silbido_piensa`
Alguien silba atrás del local. Lo que silbaba mi viejo cuando cargaba gasoil. Es el viento en la chapa del alero. Es el viento.

## Madrugada

### 00:10 · Volver al cruce

`cruce.objetivo_revisar_flecha`
Volvé al cruce. Fijate si la flecha sigue como la dejaste. [M] Mapa

`cruce.nico_quiere_comprobar`
Quería ver con mis propios ojos para dónde apuntaba.

`cruce.accion_ver_flecha`
Ver la flecha del desvío

`cruce.accion_revisar`
Revisar la flecha

`cruce.flecha_movida`
La había apretado con las dos manos. Ahora apuntaba a la cantera. Encontré la mariposa en el pasto.

`cruce.con_mariposa_extra`
La de adelante seguía puesta. La otra estaba en el pasto, a dos metros del poste. Y la flecha apuntaba a la cantera.

`cruce.opcion_trabar`
Enderezarla y trabarla con alambre.

`cruce.opcion_conservar_prueba`
Dejarla así para que la vea la policía.

`cruce.flecha_corregida`
La flecha seguía como la había dejado la segunda vez. El alambre aguantó.

> En Pendientes, mientras no se miraron. Es opcional: la noche sigue igual.
`cruce.objetivo_buscar_huellas`
Si vuelvo al cruce: las marcas en el barro, a la entrada de la huella.

`cruce.accion_mirar_barro`
Mirar las marcas en el barro

`cruce.marcas_finas`
Dos marcas finitas doblaban hacia la cantera. Una huella ancha les pasaba por encima. De vuelta, nada más que la ancha.

`cruce.huella_ancha`
Una sola huella ancha. Venía de la cantera, frenaba junto al cartel y volvía por el mismo lugar.

> Al revisar la flecha sin haber mirado el barro.
`cruce.huellas_de_reojo`
En el barro, a la entrada de la huella, había marcas de cubiertas. Las vi de reojo. No me quedé a mirarlas.

### 00:13 · Un auto en el surtidor

> Unos segundos después de la flecha, o solo si Nico no fue al cruce en más de tres minutos.
`vigilia.luces`
Unas luces dejaron la ruta y doblaron hacia la estación. A esta hora no entra nadie.

`vigilia.objetivo_volver`
Un auto entró a la estación. Volvé al playón. [M] Mapa

`vigilia.objetivo_volver_detalle`
El auto paró en el surtidor dos. Volvé a la estación por el camino del pueblo. [M] Mapa

> Al llegar al playón con el auto estacionado.
`vigilia.nadie_baja`
Un auto oscuro en el surtidor dos. Luces prendidas, motor apagado. Nadie se bajaba. La patente estaba tapada de barro.

`vigilia.objetivo_planilla`
Anotá el auto en la planilla roja colgada detrás de la caja.

`vigilia.objetivo_planilla_detalle`
La planilla roja cuelga de un clavo en la pared, detrás de la caja. Sergio quiere todo anotado, aunque no carguen.

`vigilia.accion_planilla`
Descolgar la planilla roja

`vigilia.descuelga_planilla`
Descolgué la planilla con la birome atada. Afuera no se oía nada.

`vigilia.objetivo_salir`
Salí al playón a anotar el auto.

> Si Nico no le saca los ojos de encima, el auto se va igual, sin motor.
`vigilia.auto_rueda`
Las luces del auto se apagaron. Empezó a irse para atrás, despacio, sin motor.

`vigilia.auto_no_esta`
El surtidor estaba vacío. No había escuchado el motor. Ni una puerta.

`vigilia.desde_adentro`
Por el vidrio vi el surtidor vacío. No había escuchado el motor.

`vigilia.objetivo_camara`
Revisá la cámara del playón en el monitor de la caja.

`vigilia.objetivo_camara_detalle`
El monitor está en la pared, detrás de la caja. Tiene que haber quedado grabado para dónde se fue.

`vigilia.titulo_camara`
CAM 02 · EN VIVO · {hora}

> Con la silueta todavía en su lugar. Si Nico ya miró hacia ahí, se ve el salto de la cinta.
`vigilia.camara_figura`
Al fondo de la toma, pasando el surtidor, hay alguien parado. No se mueve. Puede ser el poste. Puede ser la sombra del cartel.

`vigilia.camara_salto`
La cinta salta. En un cuadro está el auto, en el siguiente el surtidor vacío. Entre los dos falta un minuto entero.

`vigilia.levanto_vista`
Levanté la vista del monitor. Afuera no había nadie. Era el poste. Seguro.

> Opcional. Cualquiera de las cinco cosas sirve. El fijo suena igual, con o sin calma.
`vigilia.calma`
Me temblaban las manos. Mate, café, una birra, agua… un pucho afuera. Algo.

`vigilia.objetivo_calma`
Calmate un poco: mate, café, birra, agua o un pucho. Si querés.

`vigilia.calma_mate`
El mate estaba lavado. Igual me hizo bien tener algo caliente en las manos.

`vigilia.calma_cafe`
El café de la máquina era agua sucia. Me lo tomé igual.

`vigilia.calma_birra`
Una Kilmes en pleno turno. Si Sergio se enteraba, me echaba con razón. Un trago y la guardé.

`vigilia.calma_agua`
El agua fría me bajó un poco el pulso.

`vigilia.calma_pucho`
Fumé mirando la ruta. No pasaba nadie. Eso tampoco ayudó.

`vigilia.registro`
00:14   sin patente   Auto oscuro. No cargó. No lo vi irse.

`vigilia.diario`
Pasada la medianoche paró un auto oscuro en el dos. Nadie se bajó. Fui a buscar la planilla y cuando salí ya no estaba. No escuché el motor.

`vigilia.diario_camara`
Pasada la medianoche paró un auto oscuro en el dos. Nadie se bajó. Cuando salí con la planilla ya no estaba, y no escuché el motor. En la cámara había algo al fondo. Debe haber sido el poste.

### 00:30 · Mariana llama desde la cantera

`llamada_mariana.objetivo_atender`
Está sonando el fijo de la estación. Volvé al mostrador.

`llamada_mariana.siguio_flecha`
¿Nico? Mariana, la del Clio.
Me mandaste por la flecha y terminé en un portón con cadena. Estoy en un teléfono amarillo… ¿Me escuchás?

`llamada_mariana.fue_por_kiosco`
Nico, soy Mariana. Iba bien, por el kiosco.
Me paró uno de chaleco. Me dijo que mi hermana había chocado y que lo siguiera.
Acá no hay ningún accidente.

`llamada_mariana.nico_pregunta_porton`
¿El portón tiene un dos pintado?

`llamada_mariana.mariana_confirma_porton`
Sí, un dos blanco. Pará… está volviendo la camioneta.
El tipo me dijo «Nico me avisó que venías sola». ¿Vos hablaste con él?

`llamada_mariana.nico_pregunta_si_esta_sola`
¿Estás sola ahí?

`llamada_mariana.mariana_ve_camioneta`
Ahora sí. Pará… ahí vuelve la camioneta.
Cuando me bajé, el tipo me dijo «Nico me avisó que venías sola». ¿Vos hablaste con él?

`llamada_mariana.nico_indica_alambrado`
No, Mariana. Cruzá el alambrado. Andá hacia las luces de las casas.

`llamada_mariana.nico_pide_esperar`
No. Quedate cerca del teléfono. Voy a pedir un patrullero.

`llamada_mariana.mariana_cuelga`
Me engancho toda con esto. Pará, voy a dejar el tubo acá.
Si escuchás que atienden, no digas dónde estoy.

`llamada_mariana.mariana_deja_tubo`
No cortes. Pará… se bajó.
Voy a dejar el tubo acá.

`llamada_mariana.nico_sin_respuesta`
¿Mariana? ¿Hola?

### Variante · Mariana está a salvo en el kiosco

`mariana_a_salvo.llego_al_kiosco`
¿Nico? Soy Mariana. Estoy en el kiosco. Hice lo que me dijiste.
El de la chata me tocó dos veces bocina y me hizo señas para que lo siguiera. Seguí de largo.

`mariana_a_salvo.siguio_flecha_corregida`
¿Nico? Mariana. Seguí la flecha hasta la escuela.
Uno de la chata me hizo señas para que frenara. Me volví al kiosco. ¿Lo conocés?

`mariana_a_salvo.nico_pide_avisar`
Pedile a Elvira que llame al destacamento. Que vaya un móvil a la cantera.

`mariana_a_salvo.nico_ya_aviso`
Ya llamé al destacamento. ¿Qué viste?

`mariana_a_salvo.nico_pregunta_destino`
¿Pudiste ver adónde fue?

`mariana_a_salvo.familia_en_kiosco`
Elvira me pasó un papel para anotar la patente. Pará…
Acaba de entrar un nene con el papá. El tipo está descalzo. Dice que le dejaron el auto en el barro.

`mariana_a_salvo.nico_pide_hablar_con_padre`
¿Están bien? Alcanzale el tubo al papá.

`mariana_a_salvo.matrimonio_en_kiosco`
Acá hay un señor pidiendo que le consigan un remís.
La mujer está recién operada y la hicieron bajar del auto igual. ¿Vos los atendiste?

`mariana_a_salvo.nico_pide_hablar_con_oscar`
Sí, pararon acá. ¿Me lo pasás?

`mariana_a_salvo.sin_testigos`
Se metió en el camino de tierra. Elvira dice que por ahí no se va a ningún lado.
Después lo escuchamos por la radio del remís.

`mariana_a_salvo.elvira_sube_volumen`
Pará, Nico. Elvira subió el volumen de la radio del remís. Es el de la chata otra vez.

`mariana_a_salvo.nico_pregunta_por_radio`
¿Por la radio? ¿Qué dijo?

`mariana_a_salvo.mensaje_sobre_vales`
«De los vales me ocupo yo. Al de la estación dejámelo a mí».
Elvira dice que guardan los duplicados en la casilla del sereno, antes del portón.

`mariana_a_salvo.nico_va_a_investigar`
Quedate con Elvira. Voy a mirar esos vales.

### 01:00 · Buscar el Clio en la cantera

`busqueda.objetivo_buscar_balizas`
Andá a la cantera por la huella. Buscá las balizas del Clio. [M] Mapa

`busqueda.accion_levantar_bici`
Enderezar la bici y subir

`busqueda.accion_mirar_clio`
Asomarse al Clio

`busqueda.titulo_clio`
BXR 406   /   Luces de emergencia

`busqueda.asiento_corrido`
El asiento del acompañante estaba corrido del todo para adelante. En el piso, entre el riel y la alfombra, estaba el ticket doblado en cuatro.

Lo abrí. La tinta se había corrido. Apenas se leía el teléfono que le anoté.

`busqueda.ticket_con_pista`
En el asiento estaba el ticket. Abajo de mi número, con otra letra: «VDL 731».
Le había tomado la patente antes de seguirlo.

`busqueda.accion_recoger_llavero`
Levantar el llavero

`busqueda.reconocer_delfin`
El delfincito del espejo. Todavía tenía un pedazo de elástico.

`busqueda.aro_abierto`
Un delfín de Mar del Plata. El aro estaba abierto.

`busqueda.delfin_en_bolsillo`
En el bolsillo · delfín de Mar del Plata

`cantera.vial`
DESVÍO

`cantera.privado`
CAMINO PARTICULAR

`cantera.paso`
PROHIBIDO EL PASO

`cantera.mdp`
MAR DEL PLATA

`cantera.tranquera`
Probar la tranquera

`cantera.cerrada`
Cadena y candado. Hasta acá llegaba el camino.

`cantera.familia`
Mirar el auto verde

`cantera.matrimonio`
Mirar la patente

`cantera.verde`
CTP 219. El de la familia. Los asientos estaban vacíos.

`cantera.pareja`
RNV 058. El matrimonio que había parado en la estación. No se veía a nadie.

### Variante · La casilla del sereno

`casilla.chapa`
LA UNIÓN

`casilla.sereno`
SERENO   /   02

`casilla.salida`
←  A LA RUTA

`casilla.dial`
CANAL  3

`casilla.libro`
Leer el talonario

`casilla.radio`
Subir el volumen

`casilla.releer`
Recordar la transmisión

`casilla.busca`
Entrá a la casilla del sereno. Queda a la izquierda de la huella, antes de la tranquera. [M] Mapa

`casilla.falta_radio`
La base de radio está sobre la mesa, al lado de la ventana.

`casilla.falta_libro`
Revisá el talonario abierto sobre el escritorio, debajo del tubo.

`casilla.escucha`
Canal 3   /   La Unión

`casilla.vacia`
Le di toda la vuelta a la perilla. Nada. La batería estaba desconectada.

`casilla.diurno`
NO DEJAR VALES EN BLANCO
Los de auxilio van con firma y patente. Sin eso no se paga.

`casilla.orden`
Auxilios   /   Duplicado

`casilla.voz`
—¿Me copiás, Beto? Ya pasé por la estación.

Un soplido largo. Después, la voz del hombre del chaleco.

—¿Y quién te pensás que dejó la luz prendida en la casilla?

`casilla.recibo`
La Unión       Móvil VDL 731       Beto
Concepto     Sacar del barro y arrimar hasta los silos

`casilla.familia`
14/11   20:40      CTP 219      $ 80
El nene había dibujado un sol con anteojos en el margen.

`casilla.pareja`
14/11   21:55      RNV 058      $ 80
Al pie, con otra letra, «Mi señora no puede caminar».

`casilla.anterior`
En el de ayer, la misma firma donde decía chofer y donde decía cliente.

`casilla.aviso`
Los recibos estaban hechos. Faltaba la firma de conformidad.

`casilla.ojos`
Entre los vales encontré el papelito de los turnos de la estación. Mi apellido estaba subrayado.

`casilla.familia_auto`
CTP 219. Atrás quedó un cuaderno abierto. Había contado los bichos con palitos, de a cinco.

`casilla.pareja_auto`
RNV 058. La ventanilla del acompañante había quedado baja. El asiento estaba empapado.

`casilla.atajo`
Detrás de la casilla hay una senda al camino de la ruta. Se ven los reflectores blancos.

### Pedir auxilio y volver al shop

`auxilio.objetivo_pedir_ayuda`
Usá el teléfono amarillo junto al Clio para pedir ayuda.

`auxilio.objetivo_denunciar_vales`
Avisá al destacamento desde el teléfono amarillo, junto al portón.

`auxilio.respuesta_destacamento`
Destacamento de El Tala. Le escucho muy bajo. ¿Desde dónde llama?

`auxilio.nico_informa_clio`
Cantera La Unión, acceso dos. Hay un Clio vacío.

`auxilio.nico_informa_ticket`
Cantera La Unión, acceso dos. Encontré el Clio. Anote una patente, VDL 731. Es el que la trajo hasta acá.

`auxilio.nico_informa_vales`
Cantera La Unión, acceso dos. Encontré los vales del auxilio y tienen mis horarios. Soy el playero de la YPN.

`auxilio.opcion_cortar`
Cortar. Volver a llamar desde la estación.

`auxilio.objetivo_volver`
Volvé al shop. Necesitás avisar al próximo que pare.

`auxilio.objetivo_pasar_por_kiosco`
Volvé al shop. Si pasás por el kiosco, fijate si llegó Mariana.

`auxilio.objetivo_volver_con_pruebas`
Volvé a la estación. Podés pasar por el kiosco o salir por detrás de la casilla.

### Encuentro opcional con Mariana y Elvira

`reencuentro.elvira_indica_patio`
Está acá al costado. Me tiró piedritas a la persiana hasta que le abrí.
Y yo gritándole que ya no vendía más. Mirá qué tarada.

`reencuentro.mariana_cruza_zanjon`
Me saqué las zapatillas para cruzar el zanjón. Las dejé ahí nomás.
¿Podés creer que lo único que pienso es cómo voy a manejar descalza?

`reencuentro.nico_ofrece_delfin`
¿Es tuyo este delfín? Lo encontré al lado del auto.

`reencuentro.mariana_recuerda_regalo`
Me lo trajo mi hermana de Mar del Plata.
Si te llama al negocio, decile que estoy en lo de Elvira. Que no venga sola.

`reencuentro.nico_vuelve_al_shop`
Dejá el auto. Quedate con Elvira, yo vuelvo a la estación.

`reencuentro.mariana_anota_patente`
Anoté la hora y la patente en el dorso del ticket. Elvira me hizo hacer otra copia.
¿Siempre es así de mandona?

`reencuentro.guardar_ticket`
Desde que la conozco. Guardalo vos, por las dudas.

`reencuentro.elvira_ofrece_te`
Le di un té a la chica. A vos te vendría bien uno también.

### 02:00 · El último viajero

`viajero.encuentro_con_camioneta`
El de la camioneta me hizo bajar el vidrio en la curva.
Me dijo que si no le creía a él, le preguntara al chico de la estación. ¿Está cortado o no?

`viajero.nico_pide_avisar`
Está abierta. Si pasa por el destacamento, avise que hay gente en la cantera.

`viajero.nico_remite_al_cartel`
Yo no vi nada. Fíjese en el cartel.

### 03:12 · Beto vuelve a la ventanilla

`regreso_beto.objetivo_entrar`
Volvé al shop. Cerrá el frente desde adentro.

`regreso_beto.objetivo_cerrar_frente`
Cerrá la puerta de vidrio desde adentro.

`regreso_beto.esperar_adentro`
Se escuchó un motor. Mejor me quedo adentro.

`regreso_beto.objetivo_atender`
Hay alguien en la ventanilla. Dejá la puerta cerrada.

`regreso_beto.saludo_si_nico_solo`
¿Cómo andás, Nico?
Al final te dejaron solo a las ocho en punto. Ni un minuto más se quedó Sergio.

`regreso_beto.saludo_si_espera_sergio`
¿Me lo llamás a Sergio? Me dijiste que hacían la noche los dos.
Le traje los guantes que se olvidó cuando se fue.

`regreso_beto.nico_pregunta_por_mariana`
¿Dónde está la chica del Clio?

`regreso_beto.nico_pregunta_que_quiere`
¿Qué quiere a esta hora?

`regreso_beto.nico_saca_facon`
> Sólo con el facón en el cinto. Lo apoya contra el vidrio, de canto (facon.gd).
Sacar el facón de mi viejo y que lo vea.

`regreso_beto.beto_ve_facon`
> Beto mira la hoja, sonríe y da un paso atrás. No se va.
Mirá vos. El porteño. Guardá eso, Nico, que te vas a cortar. Yo vine a hablar de una hoja, nada más.

`regreso_beto.nico_guarda_facon`
Guardarlo despacio, sin soltar el cabo.

`regreso_beto.nico_cuestiona_mentira`
¿Por qué le dijo a Mariana que yo le había avisado?

`regreso_beto.nico_reclama_por_senas`
¿Por qué le hizo señas a la chica del Clio?

`regreso_beto.beto_exige_anotar`
¿La del Clio? Ya la vinieron a buscar.
En la hoja donde anotás los autos poné que el auxilio lo pidió la estación. Firmá abajo y pasámela.

`regreso_beto.beto_dicta_parte`
En la hoja donde anotás los autos poné que el auxilio lo pidió la estación. Firmá abajo.
Sergio me dijo que con vos estaba todo bien.

`regreso_beto.beto_niega_aviso`
¿Eso te dijo? Escuchame.
Poné que la estación pidió los auxilios en la hoja donde anotaste los autos. Firmala y dámela.

`regreso_beto.beto_menciona_kiosco`
¿La del kiosco te dijo eso?
Anotá en la hoja de las patentes que el auxilio lo pidieron ustedes. Con tu firma me alcanza.

`regreso_beto.nico_pregunta_por_registro`
¿Y usted cómo sabe que anoto los autos?

`regreso_beto.beto_describe_birome`
Te vas a tragar la tapita de la birome, Nico.
Hoy, cuando anotaste a la del Clio, casi te la tragás.

`regreso_beto.nico_pide_esperar`
Espere acá.

`regreso_beto.beto_pide_planilla`
No hace falta que abras. Doblala al medio que pasa.

`regreso_beto.nico_entrega_todo`
Pasarle la planilla completa.

`regreso_beto.nico_gana_tiempo`
Un segundo. La tengo que buscar.

`regreso_beto.beto_recibe_hojas`
Mirá vos. Sergio les hace firmar hasta los tachones.
Bueno. A vos no te vi, y vos a mí tampoco.

`regreso_beto.nico_cierra_ventanilla`
Cierro la ventanilla.

### 03:16 · Qué hacer con la planilla

`decision.objetivo_decidir`
La planilla roja seguía colgada detrás de la caja. Todavía podía llamar o darle todo por la ventanilla.

`decision.objetivo_con_patrulla`
Ya venían. Tenía que decidir qué hacer con la planilla.

`decision.nico_lee_parte`
«Auxilios solicitados por la estación». Si escribía eso, quedaba en las dos hojas. El carbónico marcaba hasta los tachones.

`decision.opcion_esconder_copia`
Esconder la copia. Darle el original sin firmar.

`decision.opcion_retener_hojas`
Quedarme con las dos. Que espere.

`decision.opcion_firmar`
Firmar lo que pide. Guardarme la copia.

`decision.opcion_postergar`
Dejar la planilla por ahora.

`decision.objetivo_pasar_original`
Pasale el original por la ventanilla. Todavía podés llamar.

`decision.objetivo_tras_denuncia`
Ya avisaste al destacamento. Pasale el original por la ventanilla.

`decision.accion_entregar_original`
Pasar el original

`decision.beto_pregunta_por_copia`
Doblala al medio, que pasa. Eso.
¿Y el papel azul que estaba abajo?

`decision.nico_disimula`
Es papel carbónico. Si lo quiere, venga mañana y se lo pide a Sergio.

`decision.beto_recibe_firma`
Acá está. Nicolás…
¿Ves? Era eso nomás. Si te llaman, vos pediste la grúa.

`decision.nico_exige_salida`
Ya firmé. Váyase.

`denuncia.accion_llamar`
Llamar al destacamento

`denuncia.destacamento_responde`
Destacamento. Sí, lo escucho. ¿Usted puede hablar?

`denuncia.patrulla_en_camino`
El móvil ya salió para la cantera. ¿El de la camioneta está ahí con usted?

`denuncia.nico_da_patente`
La YPN del 662, sobre la ocho. VDL 731. Está en la ventanilla.

`denuncia.colgar_en_silencio`
Colgar sin decir nada.

### La puerta del depósito y la línea abierta

`asedio.beto_se_aparta`
Se apartó del vidrio. ¿Dónde se metió?

`asedio.pasador_abierto`
Escuché la chapa del depósito. El pasador está del lado de adentro.

`asedio.tiempo_para_trabar`
Se fue para el depósito. Todavía tengo tiempo de trabar la puerta.

`asedio.accion_trabar`
Trabar la puerta de servicio

`asedio.pasador_puesto`
Pasador puesto

`asedio.facon_accion_trabar`
> Segunda tecla sobre la puerta del depósito, con el facón en el cinto. Aguanta como el pasador, pero el facón queda ahí.
Clavar el facón en el marco

`asedio.facon_trabado`
Le metí la hoja entre la chapa y el marco, hasta el gavilán. La puerta corcoveó una vez y se quedó.

`asedio.agarre`
> Beto encara a Nico adentro y lo agarra de la manga.
Me agarró de la manga de la campera. No me podía mover.

`asedio.agarre_cortar`
Cortar la manga con el facón

`asedio.agarre_tirar`
Tirar para zafar

`asedio.facon_corta`
Le corté la manga, no la mano. Me saqué la campera de un tirón y se la dejé.

`asedio.agarre_tiron`
Tiré con todo. Se me descosió el hombro, pero me soltó.

`asedio.agarre_suelta`
Me soltó solo. No me buscaba a mí: buscaba la planilla.

`asedio.nico_escucha`
El pasador entró hasta el fondo. Me quedé escuchando.

`asedio.llave_puesta`
La llave estaba puesta de mi lado. La dejé ahí.

`asedio.puerta_cerrada`
Cerrada con llave

`asedio.picaporte`
Probó el picaporte. Una vez.
Después, despacito, otra vez.

`asedio.riesgo_de_robo`
Se fue para el costado. Si entra, lo primero que va a ver es la planilla.

`asedio.accion_esconder_planilla`
Meter la planilla abajo de la caja

`asedio.planilla_a_salvo`
La planilla está abajo de la caja.

`asedio.accion_ver_lateral`
Ver la puerta de servicio

`asedio.titulo_camara_lateral`
CAM 03   ·   LATERAL

`asedio.destacamento_vuelve_a_llamar`
¿Nicolás? No corte. ¿Sigue ahí?

`asedio.destacamento_oye_bajo`
Destacamento. ¿Hola? Lo escucho muy bajito.

`asedio.nico_pide_ayuda`
La YPN del 662. Es el de la chata. Me quiere entrar.
Le dejo el tubo acá.

`asedio.linea_abierta`
Línea abierta

`asedio.sonido_del_tubo`
Dejé el tubo sobre la caja. Del otro lado se oía la radio del móvil.

`asedio.alguien_del_otro_lado`
Hay alguien del otro lado.

`asedio.beto_adentro`
Entró. Desde acá le oigo hasta las llaves.

`asedio.beto_adentro_con_llamada`
Entró. Del otro lado del tubo me pidieron que no hiciera ruido.

`asedio.ruido_de_papeles`
Lo oí manotear los papeles. Paró un segundo y empezó de vuelta.

`asedio.hojas_robadas`
Se llevó las dos hojas.

`asedio.voz_llama_a_nico`
—Nico. ¿Me oís?

`asedio.voz_tras_el_vidrio`
—Dejá, voy yo.

`intruso.llama`
—¿Nico? Soy yo, Beto.

`intruso.visto`
—Quedate ahí. Las busco yo.

`intruso.ruido`
—¿Se te cayó algo?

`intruso.cubrirse`
Mantené {tecla} para agacharte detrás de la góndola.

`escondite.quieto`
—Pará ahí, Nico. Dejame verte las manos.

`escondite.oculto`
—No te voy a hacer nada. Salí de ahí, dale.

`escondite.pasos`
—Te oigo, che.

### 03:25 · La retirada y la última llamada

`retirada.motor_encendido`
Todavía se oía el motor de la camioneta.

`retirada.ruido_deposito`
Venía del depósito. La puerta seguía sin traba.

`retirada.suena_telefono`
Sonaba el fijo de la caja.

`retirada.nombre_desconocido`
Alguien en la línea

`retirada.aviso_dos_personas`
¿Estás solo ahí? De la camioneta se bajaron dos.
Al otro lo vi irse por atrás de la gomería.

`retirada.nico_pregunta_quien_habla`
¿Hola? ¿Quién habla?

`retirada.cortan_llamada`
Cortaron. Me quedé escuchando del lado del depósito.

`retirada.bocina_testigo`
Dos bocinazos desde la ruta. Era el del auto azul, que había pegado la vuelta.

`retirada.bocina_patrulla`
Una bocina en el playón. Por fin llegaba el móvil.

`retirada.puerta_camioneta`
La puerta de la camioneta. Me quedé quieto hasta que arrancó.

`retirada.copia_en_bolsillo`
Me quedó la copia doblada en el bolsillo.

`retirada.rotulo_auxilio`
AUXILIO

## Amanecer

### 06:14 · Revisar el depósito y atender el teléfono

`amanecer.relato_nico`
A eso de las seis aflojó la lluvia. Salió el primer micro de El Tala. Yo seguía con la birome en la mano.

`amanecer.objetivo_revisar_marco`
Sonó el fijo. Antes de abrir podía revisar la puerta del depósito.

`amanecer.accion_revisar`
Revisar el marco

`amanecer.telarana_intacta`
La telaraña entre el marco y la chapa seguía entera. Por acá no entró.

`amanecer.resto_carbonico`
En la punta de la chapa quedó prendido un pedacito azul. Me manché los dedos al sacarlo.

`amanecer.pasador_rayado`
El pasador había aguantado. Lo que se movía ahora era el marco entero.

`amanecer.pisada`
Había pisado donde trapeé ayer. Se leía hasta el número de la suela.

`amanecer.facon_en_el_marco`
> Si Nico trabó la puerta con el facón.
El facón de mi viejo seguía clavado en el marco. No lo toqué: lo tenía que ver la policía.

`amanecer.mancha_en_la_chapa`
> Si Nico cortó para zafar del agarre.
En la chapa había una mancha oscura, a la altura de la mano. Podía ser de él o mía.

`amanecer.nico_se_limpia`
Me limpié las manos en el pantalón.

`amanecer.objetivo_atender`
Suena el fijo. Atendé en el mostrador.

`amanecer.mariana_con_delfin`
Nico, soy Mariana. Mi hermana ya me pasó a buscar.
Te quería decir que el delfín… lo voy a dejar colgado, al final.

`amanecer.mariana_con_hermana`
Nico, soy Mariana. Estoy con mi hermana. Me trajo medias secas.
No sé cómo se le ocurrió traerme medias.

`amanecer.nico_responde_mariana`
Me alegro. Avisame cuando lleguen.

`amanecer.policia_confirma_hallazgo`
Habla Gómez, del destacamento. La chica ya está con los muchachos.
Se golpeó la frente, nada más. ¿Tenés a quién avisarle?

`amanecer.nico_informa_a_policia`
La hermana la esperaba en la escuela. Pregunte en el kiosco de Elvira.

`amanecer.nombre_mujer`
Una mujer

`amanecer.hermana_busca_mariana`
¿La estación? Me dieron este número en la escuela.
Estoy buscando a mi hermana. Salió anoche en un Clio blanco.

`amanecer.nico_indica_cantera`
Sí, la atendí yo. Anote, por favor. Cantera La Unión, entrada dos.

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

### 06:14 · Te buscaron

> Al volver la señal entra el aviso de la compañía. A las 03:14 Beto estaba en la ventanilla.

`pasado.sms_buscaron`
Te buscaron:
Número privado   03:14

Para devolver la llamada marcá el número.


### Sergio vuelve · Declaración y firma

`parte_manana.objetivo_atender_sergio`
Es Sergio. Atendelo por la ventanilla del shop.

`parte_manana.sergio_se_acerca`
Ya viene Sergio. Lo espero en la ventanilla.

`parte_manana.accion_hablar`
Hablar con Sergio

`parte_manana.sergio_ve_copia`
Nico, abrime cuando puedas. ¿Eso es lo de anoche? Dejame ver…
Che, acá dice a qué hora pasaron. ¿Y lo que les dijiste?

`parte_manana.sergio_busca_planilla`
No encuentro la planilla por ningún lado.
Bueno, sacá una hoja del fiado y lo hacemos de vuelta. ¿Quién puso ese cartel, Nico?

`parte_manana.sergio_pregunta_firma`
Pará, Nico. Despacio.
¿Qué te hicieron firmar?

`parte_manana.nico_rectifica`
Un auxilio que no hubo. Me apuraron. Y la flecha se la puse yo.

`parte_manana.nico_posterga`
Después te cuento. Dejame cerrar la caja primero.

`parte_manana.sergio_pide_otra_hoja`
No escribas arriba de la firma. Agarrá otra hoja. Yo te acompaño al destacamento.

`parte_manana.sergio_pregunta_por_robo`
¿Estás bien vos? La plata que la arregle el seguro.
Me preguntaron quién puso la flecha.

`parte_manana.sergio_menciona_denuncia`
Me llamó Gómez a casa. Dice que lo llamaste vos primero.
¿Qué le dijiste del cartel?

`parte_manana.sergio_recuerda_consulta`
Ayer, cuando me preguntaste por la escuela…
¿Vos ya sabías para qué era la flecha?

`parte_manana.sergio_pregunta_por_sodero`
¿Y qué te dijo el sodero, Nico? ¿Que se podía pasar?

`parte_manana.nico_admite`
Lo puse yo, Sergio. Me lo pidió Beto. Lo voy a anotar.

`parte_manana.nico_admite_flecha`
No, Sergio. Pero la puse yo. Eso lo voy a dejar por escrito.

`parte_manana.nico_calla`
Voy a poner las patentes y las horas. El resto te lo cuento después.

`parte_manana.sergio_insiste`
¿Y cuando me pregunten a mí qué les digo, Nico?

`parte_manana.sergio_asume_responsabilidad`
Poné también que me preguntaste. Y que yo te dije que sí.
Prestame la birome cuando termines.

`parte_manana.sergio_pide_escribir`
Bueno. Escribí eso mismo, como me lo estás contando a mí.
Yo me encargo de abrir.

`parte_manana.sergio_se_desliga`
Es tu turno, Nico. Yo a las ocho me fui.
Acordate de eso cuando firmes.

`parte_manana.sergio_busca_candado`
Anotalo. Yo voy a buscar el candado de la gomería.
No toques nada de atrás.

`parte_manana.sergio_pide_hora`
Poné la hora de la llamada también. Aunque sea más o menos.
Después la buscan ellos.

`parte_manana.sergio_pide_anotar_llamada`
Poné que llamaste al kiosco. El de la soda viene a las seis, lo espero yo.

`parte_manana.nico_pide_tiempo`
Dame un minuto.

`parte_manana.objetivo_firmar`
Firmá el parte de la mañana en la planilla roja, detrás de la caja.

`parte_manana.accion_firmar`
Firmar el parte

`parte_manana.dos_firmas`
Abajo de mi firma, Sergio puso la suya.

`parte_manana.firma_nico`
Anoté la hora a la que puse la flecha. Tuve que escribir en el margen.

`parte_manana.sin_observaciones`
Dejé en blanco el renglón de las observaciones.

## Finales

### La copia

`final_copia.titulo`
La copia

`final_copia.relato`
La segunda hoja seguía marcada aunque la de arriba ya no estuviera.

`final_copia.conserva_duplicado`
En la comisaría de Sampacho me pidieron el original. El duplicado todavía lo tengo yo.

### Un auto más

`final_auto.titulo`
Un auto más

`final_auto.relato`
Del primero me acordaba hasta cuánto había cargado. Del último no me acordaba ni la cara.

### Por donde dice el cartel

`final_cartel.titulo`
Por donde dice el cartel

`final_cartel.relato`
Al pibe que entró por mí le dieron mi chomba. Hasta le quedó la mancha de birome en el bolsillo.

### Variantes según las pruebas, los viajeros y la declaración

`epilogo.hallazgo_en_tranquera`
Del otro lado de la tranquera encontraron la cartera de Mariana. El auto seguía en marcha.

`epilogo.testimonio_auto_azul`
El del auto azul se quedó hasta las seis y media. Antes de irse me dio su teléfono, por si había que declarar.

`epilogo.dos_autos_vacios`
En la cantera había otros dos autos vacíos. En el verde encontraron el ticket con mi letra.

`epilogo.un_auto_vacio`
Uno de los autos que mandé por la flecha apareció sin las cuatro ruedas. A los pasajeros los encontraron en los silos.

`epilogo.facon_mostro`
> Si Nico le mostró el facón a Beto por el vidrio. Tarjeta propia, después de la casa.
En Sampacho me pidieron el facón «para la causa». Sergio me miró distinto cuando lo puse en la bolsa.

`epilogo.facon_corto`
> Si Nico cortó para zafar. La mancha de la chapa es prueba contra los dos.
El Regional puso «el playero, que portaba un arma blanca». La mancha de la chapa la mandaron a Río Cuarto. Contra él y contra mí.

`epilogo.facon_trabo`
> Si Nico trabó la puerta del depósito con el facón.
El facón lo sacó del marco un policía con guantes. Quedó en una bolsa con número. Mamá preguntó dos veces si me lo iban a devolver.

`epilogo.facon_ropero`
> Se suma a la tarjeta de la casa si el facón volvió sin usarse.
El facón de mi viejo lo guardó mamá en el ropero, envuelto en un repasador. No me preguntó nada.

`epilogo.chiquito_defendio`
> Si Nico lo soltó a la siesta y Chiquito le ladró a Beto en el agarre.
Chiquito duerme atravesado en la puerta del depósito. Sergio dice que desde esa noche le gruñe a cualquiera que entre con chaleco.

`epilogo.chiquito_en_la_cucha`
> Si Nico lo soltó a la siesta.
A Chiquito le quedó la marca de la tanza en el cogote. Sergio le sacó el collar y no se lo volvió a poner.

`epilogo.viajeros_a_salvo`
Llamaron de la comisaría de Sampacho. La familia y el matrimonio habían seguido viaje sin problemas.

`epilogo.patente_registrada`
Con la patente y las horas de mi planilla encontraron la camioneta en un galpón. Adentro había otros cinco carteles.

`epilogo.ticket_y_planilla`
En el ticket de Mariana y en mi planilla figuraba la misma patente. Beto había declarado que no salía del galpón desde el mediodía.

`epilogo.destino_planilla`
Al mediodía volví a buscar la hoja. Sergio la había guardado abajo de las monedas de diez.

`epilogo.declaracion`
Me leyeron la declaración antes de firmar. Habían puesto «doble a la izquierda». Les hice tachar esa parte.

`epilogo.firma_responsable`
Donde decía «Responsable del turno» firmé yo. Sergio me había dejado el lugar en blanco.

`epilogo.resto_carbonico`
Sergio encontró la punta del carbónico enganchada en el broche. De la planilla no quedó nada más.

`epilogo.hoja_nueva`
Sergio arrancó una hoja del cuaderno de fiados. Ahí hicimos el parte.

`epilogo.copias_de_beto`
En el cajón de Beto encontraron las copias de los vales. En todos, al lado de «Autorizó», estaba mi apellido.

`epilogo.regresa_familia`
El papá del nene volvió con la grúa. En el camino encontraron a los del otro auto. Venían a pie, del lado de los silos.

`epilogo.auto_verde`
Elvira me pidió que le alcanzara un par de alpargatas al papá del nene. Las que tenía se le habían quedado en el barro.

`epilogo.matrimonio`
El del remís llevó al matrimonio al hospital. Después pasó a cargar y me devolvió la frazada del kiosco.

`epilogo.rectificacion`
En el destacamento me hicieron escribir otra vez lo que había pasado. Esta vez, con la puerta abierta y Sergio al lado.

`epilogo.declaracion_original`
Cuando me preguntaron quién había pedido la grúa, dije que yo. Y cuando me preguntaron a qué número había llamado, me quedé en blanco.

`epilogo.factura_auxilios`
Al dueño le llegó la factura por los auxilios. Abajo de todo estaba mi firma.

`epilogo.marca_pasador`
Cuando sacaron el pasador para cambiarlo, la chapa del otro lado estaba doblada. Desde adentro no se veía.

`final.volver_titulo`
Volver al título

`final.salir`
Salir

`final.accion.planilla`
Consultar la planilla de guardia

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

`final.gracias`
Gracias por jugar El Desvío.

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

## Pueblo

### Los Talas · el verdulero

`feria.saludar`
Saludar al verdulero

`feria.nombre`
Aníbal

`feria.cartel`
QUINTA DON ANÍBAL

`feria.saludo`
¡Nicolás! ¿Qué hacé'? ¿Así que ahora andás en la estación vos?
Pará, que te iba a dar una cosa.

`feria.pedido`
¿Te encargó algo mi vieja?

`feria.ruta`
¿Venís por la cantera, Aníbal?

`feria.encargo`
No, le debo el vuelto del martes.
Decile que me haga acordar, que ya van dos veces que le cobro el cajón.

`feria.camino`
Por ahí rompí un elástico una vez, yendo vacío.
Ahora doy toda la vuelta por el club.

`feria.otra`
Dale, andá, que me vas a hacer llegar a la escuela justo a la salida.

`feria.chau`
Dale, Aníbal. Nos vemos.


### Camino de El Tala · Los puestos y el gallinero

`campo.frasco`
Dar vuelta el frasco de Sergio

`campo.etiqueta`
Abajo tenía pegado un papelito con cinta.

«Sergio, los frascos. Y decile al pibe que se lleve el que está arriba de la heladera de la madre. Es de los míos.»

`campo.mama_frasco`
Ah, ¿y sabés qué me acordé? El frasco de la miel, el de arriba de la heladera.
No se lo devuelvas todavía, que puse los porotos en remojo.

`campo.respuesta_frasco`
Entre vos y Sergio lo van a fundir a ese hombre.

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
Me crucé una camioneta de frente, sin una luz. De pedo la vi.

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

`parada.pasajero_pregunta`
Disculpá, ¿lo viste pasar al de las once?

`parada.pasajero_sigue_esperando`
Todavía nada. Me tendría que haber quedado tomando mate.

`parada.nico_pregunta_espera`
No lo vi. ¿Hace mucho que espera?

`parada.pasajero_cuenta_espera`
Desde las diez. Me paró uno de la cantera, me dijo «subí que te dejo en lo de tu hija».
Yo a ese tipo no lo vi en mi vida.

`parada.nico_sugiere_remis`
¿Y un remís?

`parada.pasajero_menciona_lito`
Lito me dejó acá. Le pedí que me busque a la vuelta y me dijo que de noche no sale más.
Antes dormía en el auto, ése.

`parada.nico_sugiere_llamar`
¿Y si lo llama a Lito de nuevo?

`parada.pasajero_sin_respuesta`
Me dejó el número de la casa, pero no atiende. Me gasté las últimas monedas probando.

`parada.nico_pregunta_por_viaje`
¿Y al que le ofreció llevarlo lo volvió a ver?

`parada.pasajero_vio_camioneta`
Pasó para allá. Ahora venía con uno más.
Me hice el que buscaba algo en el bolso.

`parada.despedida`
Bueno, lo dejo.

`parada.pide_cambio`
Al final me quedé a comer acá. ¿Me cambiás dos pesos por monedas para el de las cinco?

`lito.nombre`
Lito

`lito.saludo`
Pasá, está abierto. Si es por un viaje, hasta las seis te llevo.

`lito.reencuentro`
¿Te acordaste de algo?

`lito.pregunta_viajes_nocturnos`
¿Y de noche ya no sale?

`lito.respuesta_cantera`
Anteanoche me hicieron ir a la cantera a las dos. De parte de ustedes, dijeron.
Al pedo, ¿eh? ¿Sabés lo que es dar la vuelta ahí arriba en plena oscuridad?

`lito.pregunta_telefono`
¿Le anda el teléfono?

`lito.respuesta_telefono`
Lo desenchufé yo. Anoche otra vez, a las dos y diez.
Hasta la misma tos antes de pedirme el coche.

`lito.pregunta_pasajeros`
¿A quién tenía que buscar en la cantera?

`lito.respuesta_pasajeros`
A una mujer con dos chicos.
Me quedé tocando bocina hasta que se prendió una luz en la casilla. Ahí pegué la vuelta.

`lito.pregunta_voz`
¿Le reconoció la voz al que llamó?

`lito.respuesta_partido`
La voz no. De fondo se escuchaba el partido.
Y acá en la radio ya había terminado hacía rato.

`lito.accion_leer_cuaderno`
Leer el cuaderno de viajes

`lito.titulo_cuaderno`
Remís Lito · Noviembre

`lito.viajes`
12/11   21.40   Estela al club. Debe la vuelta.
13/11   02.10   Llaman de la YPN. Buscar una pareja en la cantera.
          02.35   No hay nadie.
          03.05   Pasé por la YPN. El de la noche dice que él no llamó.

`lito.accion_levantar_tubo`
Levantar el tubo

`lito.telefono_desconectado`
Ni tono. El cable terminaba atrás de la mesa.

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
Hoy a la mañana pasé bien. A la vuelta había una camioneta cruzada.
Tuve que bajar con la bici al hombro.

`ciclista.retoma_llave`
Lo que daría por una ferretería abierta.

`ciclista.pregunta_eje`
¿Le va la del eje de mi bici?

`ciclista.respuesta_eje`
Si te saco la tuya, ¿después cómo volvés vos? Dejá, en casa tengo una lata llena.

`ciclista.retoma_cantera`
Si vas por la huella, agarrá por donde está seco. Me enterré hasta las medias.

`ciclista.pregunta_camioneta`
¿Te dieron una mano los de la camioneta?

`ciclista.respuesta_camioneta`
El que manejaba se quedó adentro. Me dio una bronca…
La tenía arrancada y no me la corrió ni medio metro.

### La vecina

`vecina.nombre`
Vecina

`vecina.saludo`
Vos sos el chico de la estación, ¿no? El de la Delia.
¿Hoy cierran temprano?

`vecina.reencuentro`
Decile a Sergio que mañana le llevo el frasco. Él sabe.

`vecina.pregunta_horario`
Quedo yo a la noche. ¿Necesitaba algo?

`vecina.respuesta_horario`
No, era por mi marido.
Sale tarde del club y si los ve abiertos se te instala a escuchar el partido.

`vecina.pregunta_cierre`
¿Quién le dijo que cerrábamos?

`vecina.respuesta_cierre`
El que vino a preguntar a qué hora salía el último micro.
Me dijo que después de las diez no iba a quedar nadie en la estación.

`vecina.retoma_horario`
Si cae mi marido, decile que venga a comer, ¿querés?

`vecina.pregunta_marido`
¿Y cómo lo reconozco?

`vecina.respuesta_marido`
Tiene una campera del club con el ocho atrás.
No se la saca ni en enero, vistes.

`vecina.retoma_cierre`
Me quedé pensando en lo que me preguntaste. Al tipo ése ya lo había visto.

`vecina.pregunta_procedencia`
¿Se acuerda de dónde venía?

`vecina.respuesta_procedencia`
Del lado de la escuela. Llevaba uno de esos chalecos que brillan.
Yo pensé que estaba esperando el colectivo.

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
Marta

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
Desde el teléfono de la cantera.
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
Desde el entretiempo. Pasó uno dos veces, despacito.
Me preguntó si en la estación quedaba alguien.

`tito.retoma_llamada`
La llave la tenía acá. Mirá dónde la vine a guardar.

`tito.pregunta_auto`
¿Y el auto?

`tito.respuesta_auto`
Se lo llevó mi cuñado. Le di la del auto y me quedé con la del candado del club.

`tito.retoma_espera`
¿Qué te decía? Ah, el de la chata.

`tito.pregunta_camioneta`
¿Qué le contestó?

`tito.respuesta_camioneta`
Que sí. Yo pensé que quería cargar.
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

`vecina.bolsas`
Me traje de todo menos la sal.
Che, vos que estás en la estación, ¿hoy cierran temprano?

`vecina.tarde`
Dejé las sábanas afuera y mirá cómo se puso.
Una cosa: ¿hoy cierran temprano?

`vecina.despedida`
Si lo ves a Sergio mandale saludos de parte de Norma.

`tito.lluvia`
¿Tenés un diario, maestro? Uno viejo. Para sentarme un rato, que está todo mojado.

`tito.otra_vuelta`
Ah, sos vos. De acá veo la puerta, ¿sabés? Si sale mi cuñado, lo agarro.

`tito.ya_tarde`
Me quedé acá abajo por el agua.
Ahora resulta que llueve más de este lado del alero que afuera.

`tito.otra_camioneta`
¿Le preguntó también por el último micro, como a una vecina?

`tito.otra_respuesta`
No, a mí por la estación nomás. Le dije que sí, que quedaba gente.
¿Qué sé yo? Pensé que quería cargar.

`tito.despedida`
¿Me hacés un favor? Si ves salir al de la gorra, chiflame. Ése es mi cuñado.

`vecina.al_paso`
Perdoná, te dejé con la palabra en la boca. ¿Qué me ibas a decir?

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

`cacho.pregunta_lobo`
¿Qué es eso del lobo?

`cacho.respuesta_lobo`
En el 98 volcó el camión del circo en la curva de la cantera. Juntaron los monos, el león, todo. Faltó uno.
Yo lo vi cruzar el campo. Por eso nadie me cree: porque lo vi yo.

`cacho.pregunta_chata`
¿Usted anda de noche por la ruta?

`cacho.respuesta_chata`
Yo duermo donde me agarra la noche. Hay una chata naranja que pasa sin luces para la cantera, a eso de las tres. Desde el lunes.
Contáselo a Gómez, a ver si a vos te cree.

`cacho.pregunta_forastero`
¿Alguien le preguntó por mí?

`cacho.respuesta_forastero`
El domingo, en el club. Un señor de campera de cuero. Preguntó por el hijo de la Delia, el porteño.
Le dije que yo no conozco a nadie. Pagó una vuelta y se fue para Sampacho. O para Achiras. No me acuerdo.

`cacho.despedida`
Andá, andá. Después no digas que Cacho no te avisó.

### Corrillos del pueblo

> Charlas entre vecinos que se oyen al pasar, abajo, con el nombre de quien habla. Si Nico se arrima, cambian de tema y lo saludan. Cada corrillo se oye una sola vez.

`corrillo.dicho`
{quien}: {linea}

> Elvira y Aníbal, con la chata parada frente al kiosco.

`corrillo.anibal_trae_zapallo`
¡Elvira! Le traje el zapallo que me pidió. El grande.

`corrillo.elvira_reclama_precio`
¿Doce pesos el cajón de tomate, Aníbal? ¿Con qué los regás, con vino?

`corrillo.anibal_culpa_a_la_nafta`
Con lo que llueve, doña. Y la nafta no me la fía nadie.

`corrillo.elvira_no_le_cree`
Hace veinte años me decís lo mismo. Y la nafta te la carga Sergio.

`corrillo.anibal_rebaja`
Bueno, diez. Pero no le cuente a la Norma, que después me lo pide a ocho.

`corrillo.anibal_cambia_de_tema`
…y eso, que para el sábado anuncian calor. ¡Buen día, Nicolás!

> Elvira y Norma, la vecina, en la ventanilla del kiosco. Hablan de Nico.

`corrillo.vecina_taller`
¿Vos lo viste al de la Delia? Dicen que en Buenos Aires dejó un taller fundido.

`corrillo.elvira_dicen`
Dicen, dicen. Vos decís, Norma.

`corrillo.vecina_rocio`
Y la chica, Rocío. Que se quedó con todo menos con las deudas. Me lo contó la de la mercería.

`corrillo.elvira_defiende`
La Delia no duerme, eso sí te lo puedo decir. Dejalo trabajar al chico.

`corrillo.vecina_buena_fuente`
Yo no digo nada. Pero a Sergio le preguntaron por él. Lo sé de buena fuente.

`corrillo.vecina_cambia_de_tema`
…así que la sal la tenés a uno con veinte, ¿no? Hola, querido.

> El hombre del banco y Cacho, en la plaza.

`corrillo.cacho_lobo`
Anoche lo escuché de nuevo, Ramón. Para el lado de las sierras. Un lobo.

`corrillo.abuelo_perro`
Un perro, Cacho. Un perro cimarrón. Lobos no hay en Córdoba desde que Cristo era cabo.

`corrillo.cacho_circo`
Del circo. El del 98, el que volcó en la curva. Uno se escapó.

`corrillo.abuelo_hospital`
Lo único que se escapó en el 98 fuiste vos, del hospital de Sampacho.

`corrillo.cacho_chata`
¿Y la chata que pasa sin luces? ¿También me la invento?

`corrillo.abuelo_dormila`
También. Andá a dormirla, Cacho.

`corrillo.abuelo_cambia_de_tema`
…y la cooperativa, ¿eh? Un mes sin farol. ¡Pibe, ojo con la pelota, que pasa el muchacho!

> Tito y Cacho, a la noche, en la puerta del club.

`corrillo.cacho_escucha`
¿Escuchaste, Tito? Ahí. Ése no es un zorro.

`corrillo.tito_zorro`
Es un zorro, Cacho. Vos no sabés cómo gritan los zorros.

`corrillo.cacho_de_cerca`
Sé cómo grita un lobo. Lo tuve así de cerca, en el 98.

`corrillo.tito_damajuana`
En el 98 tenías así de cerca la damajuana.

`corrillo.tito_cambia_de_tema`
…bueno, la cosa es que Talleres no levanta más. Eh, el de la estación.

### Lo que el pueblo sabe

> Preguntas que aparecen en las charlas de siempre cuando Nico ya oyó o ya preguntó algo. Elvira, el cuñado y Aníbal las ofrecen en una charla propia; los de la plaza, al final de la suya.

`elvira.saludo_charla`
Decime, Nico, que tengo la pava en el fuego.

`elvira.pregunta_vecina`
¿Qué decían de mí con la señora?

`elvira.respuesta_vecina`
Nada que valga la pena. La Norma habla porque tiene boca.
Lo que yo sé es que le arreglaste la cadena de la bici al nene de los Ferreyra y no le cobraste. Eso no lo cuenta nadie.

`elvira.pregunta_anibal`
¿Siempre discuten así con Aníbal?

`elvira.respuesta_anibal`
Desde el 84. El día que no le discuta el precio va a venir a ver si me morí.

`elvira.pregunta_cacho`
¿Y el señor que anda por la plaza?

`elvira.respuesta_cacho`
Cacho. Era el mejor tornero de acá a Río Cuarto hasta que enviudó. Ahora ve lobos. Le fío el pan y la leche. El vino no.

> El cuñado de Elvira contesta poco. Sólo después de la cantera.

`mecanico.saludo_charla`
Mm. Decí.

`mecanico.pregunta_chata`
¿Le arregló alguna vez la chata a Beto?

`mecanico.respuesta_chata`
Una vez. El burro de arranque. Pagó en efectivo. Yo no pregunto.

`mecanico.pregunta_beto`
¿Y qué clase de tipo es?

`mecanico.respuesta_beto`
De los que te sacan del barro. Y después se acuerdan de que te sacaron.

> Aníbal reconoce cualquier vehículo por el ruido. Desde la segunda vez que Nico lo saluda.

`feria.saludo_charla`
¡Nicolás! Dale, rápido, que se me pasa la salida de la escuela.

`feria.pregunta_chata`
¿Conocés una chata naranja, vieja?

`feria.respuesta_chata`
Una Ford del setenta y pico, con el paragolpes atado con alambre.
Tiene el escape roto: la escucho pasar de noche por la huella de la cantera, desde la quinta. Suena como un tractor.

`feria.pregunta_auto`
¿Viste algún auto de afuera estos días?

`feria.respuesta_auto`
Un Corsa gris con la calco de una concesionaria de Rosario. Dos veces esta semana, despacito por la cuadra de tu vieja.
Capaz que buscaban una dirección. Capaz que no.

> El hombre del banco es cascarrabias. El nieto pregunta lo que oye en la casa.

`abuelo.pregunta_chico`
¿Usted me conoce de chico?

`abuelo.respuesta_chico`
Te conocí meando en la fuente de la plaza, en el 85. Tu abuelo te sacó de una oreja. Los porteños vuelven todos, eh. Cuando se les acaba la plata.

`abuelo.pregunta_cacho`
¿Por qué lo reta tanto a Cacho?

`abuelo.respuesta_cacho`
Porque es un vago. Y porque la mitad de las veces tiene razón, que es peor. Igual nadie le cree.

`nieto.pregunta_curioso`
¿Qué tanto me mirás?

`nieto.respuesta_curioso`
Mi abuelo dice que te conoció meando en la fuente.
¿Es verdad que en Buenos Aires te roban las zapatillas puestas? ¿Y que hay trenes abajo de las casas?

`nieto.pregunta_lobo`
¿Vos creés lo del lobo?

`nieto.respuesta_lobo`
Cacho dice que se escapó del circo. Mi abuelo dice que el que se escapó del circo es Cacho. Yo de noche no salgo, por las dudas.

> Norma, la vecina, sabe del pasado de Nico por la madre.

`vecina.pregunta_delia`
¿Usted la conoce a mi vieja?

`vecina.respuesta_delia`
¿A la Delia? Desde la primaria, querido. Me contó lo del taller en Buenos Aires. Bah, contar… se le escapó. Y lo de la chica, Rocío. ¿Ya no te llama?

`vecina.pregunta_llamadas`
¿Quién le dijo que me llaman?

`vecina.respuesta_llamadas`
Nadie. Pero tu mamá anda con el teléfono en la mano todo el día, y vos saltás cada vez que suena el tuyo. Uno ata cabos, querido.

> Lo que Nico anota en la libreta.

`rumor.cacho_chata`
Cacho: una chata naranja pasa sin luces para la cantera a las tres. Nadie le cree.

`rumor.cacho_forastero`
Según Cacho, el domingo uno preguntó en el club por «el hijo de la Delia». Cacho también ve lobos.

`rumor.anibal_auto`
Aníbal: un Corsa gris con calco de Rosario pasó dos veces por la cuadra de mamá.

`rumor.vecina_delia`
Norma sabe lo del taller y lo de Rocío. Si lo sabe Norma, lo sabe el pueblo.

`rumor.mecanico_chata`
El cuñado de Elvira le cambió el burro de arranque a la chata de Beto. «Yo no pregunto».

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

`mate.sms_diego`
SMS  Diego:  q onda la primer noche solo? no te duermas jaja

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

`pasado.billetera_ayuda`
[{tecla_inspeccionar}]  Mirar la billetera

`pasado.billetera_titulo`
SARANDÍ   /   MAYO DE 2003

`pasado.billetera_nota`
El día que abrimos el taller. Rocío tenía la sidra.
La doblé justo donde empezaba el Ruso. La mano me quedó en el hombro igual.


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

`mundo.accion.revisar_tablero`
Revisar el tablero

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

`mundo.tablero.sergio_habia_marcado`
Sergio había marcado la llave del playón con cinta roja.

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

Lunes 13  —  Camioneta F-100 gris, parche goma trasera. $ 8.
Pagó un tipo de campera de cuero. Preguntó si por acá paraba un Renault 9 blanco. Dijo que era de la señora.
No le dije nada. Se quedó un rato mirando la ruta.

Martes 14  —

`gomeria.arranco_golpe_corto`
Arrancó con un golpe y cortó solo. Tenía presión de sobra.

`gomeria.13_estaba_marcado`
El 13 estaba marcado en birome. Al lado decía «F-100».

`gomeria.giro_rato_largo`
Giró un rato largo. Tito la tenía bien aceitada.

### Ruidos y sobresaltos

`inquietud.patente`
> Patente de la F-100 gris (cartel 3D, adelante y atrás).
UGR 471

`inquietud.radio_hora`
> La radio vuelve después de un corte con otra voz, que dice mal la hora.
«…y en Radio Ruta son las tres y doce minutos.»

`inquietud.radio_hora.nico`
¿Tres y doce? Miré la hora. Eran las {hora}.

`inquietud.radio_otra.nico`
Cuando volvió el sonido estaba en {estacion}. Yo ni había tocado el dial.

`inquietud.fijo`
Llegó a sonar una sola vez el fijo.

`inquietud.perro`
Chiquito tenía la vista clavada en el campo. Me quedé un rato mirando con él.

`inquietud.f100_vuelta`
Una camioneta gris, igual de despacio. Esta vez para el otro lado.

`inquietud.luz_bano`
¿La luz del baño no estaba prendida?

`inquietud.agua`
Se sentía correr el agua del baño.

`inquietud.agua.cerrada`
La canilla estaba cerrada. Goteaba, nada más.

`inquietud.agua.cerrada_bien`
> Si Nico ya había cerrado bien la gotera.
La canilla estaba cerrada. Ni una gota.

`inquietud.cuaderno`
¿Quién me había dejado el cuaderno ahí?

`inquietud.puerta`
¿No estaba cerrada la puerta del baño?

`inquietud.ripio`
Sentí que pisaban las piedras atrás del local. Chiquito ni ladró.

`inquietud.motor_ida`
> Solo si Nico estaba cerca de la ruta o mirando para ese lado y no llegó a verla.
Se sentía un motor regulando.

`inquietud.motor_vuelta`
Otra vez el motor. Ahora se escuchaba del otro lado.

`inquietud.motor_solo`
Al pasar por el frente bajó de vueltas.

`inquietud.apaga`
> Solo si el portazo se oyó desde donde estaba Nico o miraba para ese lado.
[ Se cerró una puerta del lado de la banquina ]

`inquietud.banquina.se_va`
Prendió las luces y se fue, despacio.

`inquietud.reflejo`
Me corrí un poco para ver si era yo en el vidrio.

`inquietud.eco.libro`
> Al cerrar el libro de la gomería, si vio pasar la F-100 las dos veces.
Una F-100 gris. Volví a leer el renglón.

`inquietud.eco.manos`
> Desde las 03:12, mirando las manos en el vidrio, si vio el reflejo. Si no lo vio, las manos quedan sin comentario.
Justo ahí había visto el reflejo. Donde estaban las manos.

`inquietud.eco.puerta`
> Desde las 03:12, mirando la puerta del baño, si antes la encontró entreabierta.
La misma puerta.

### Reacciones al acercarse o mirar fijo

`relevo.reaccion.cerca`
> Sergio, si Nico se le viene encima
—Epa, pibe. Dame un poco de aire.

`relevo.reaccion.mirada`
> Sergio, si Nico se le queda mirando
—¿Qué pasa? ¿Me quedó yerba en los dientes?

`mariana.reaccion.cerca`
> Mariana, si Nico se le viene encima
—¡Ay! Me asustaste.

`mariana.reaccion.mirada`
> Mariana, si Nico se le queda mirando
—¿Qué? ¿Pasa algo?

`ruben.reaccion.cerca`
> Rubén, si Nico se le viene encima
—Eh, eh. Tranqui, flaco.

`ruben.reaccion.mirada`
> Rubén, si Nico se le queda mirando
—¿Qué mirás? ¿Te debo algo?

`camionero.reaccion.cerca`
> el camionero, si Nico se le viene encima
—Pará, que no te corro.

`camionero.reaccion.mirada`
> el camionero, si Nico se le queda mirando
—¿Me conocés de algún lado?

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

Al que pasa con la camioneta de la cantera no le den más a cuenta. Me dejó un teléfono que es de una escuela.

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

`afueras.climax`
> Desde las 03:12, si intenta alejarse del playón.
No podía dejar la estación sola. No esa noche.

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

`afueras.cartel.vero_lucas`
Vero y Lucas
2004

`afueras.cartel.chiquito_volve`
CHIQUITO VOLVÉ

`afueras.cartel.veloz`
EL VELOZ DEL SUD

`afueras.cartel.veloz_horario`
Línea 8
Último 23:40

### El campo

`afueras.borde_campo`
El alambrado del fondo. Del otro lado, campo y después el monte, cerrado como una pared.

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

`laguna.recoger_trabado`
Tirar despacio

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

`laguna.enganche`
> La línea se traba en algo que no es un pez.
La boya se fue abajo y se quedó ahí. Eso no tiraba como un pez.

`laguna.hallazgo.llave.titulo`
Una llave

`laguna.hallazgo.llave`
> Lo raro que sale de la laguna. No confirma nada: es una llave como cualquiera.
Una llave de bronce con un llavero de plástico verde, enganchada en el anzuelo por la argolla.

El llavero tenía un número escrito con birome. El agua se lo había comido casi todo: un 4, o un 9.

Se parece a la que tengo en el bolso. Todas las llaves de departamento se parecen.

Me la guardé. No sé para qué.

`laguna.nota.llave`
> Apunte personal de la libreta.
Saqué una llave de la laguna, con llavero verde. Se parece a la del departamento. Todas se parecen.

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
Se perdió perro negro, grande. Responde a Chiquito. 15-412-0631.
Remises El Tala, 24 hs. Viajes a la terminal.

Alguien había arrancado la página del horóscopo.

`afueras.pintadas.accion`
Mirar las pintadas

`afueras.pintadas`
«SERGIO 89», con aerosol, abajo de veinte capas de otros nombres. Sergio decía que se había criado por acá.

`afueras.huellas.accion`
Mirar las huellas

`afueras.huellas`
Huellas de camioneta en el barro, frescas. Una cubierta de atrás marcaba distinto, como un parche. Doblaban hacia el pueblo y volvían.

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

`carteles.calendario`
NOVIEMBRE   2006

`carteles.diario`
EL REGIONAL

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

`paseo.ahora_no`
Justo ahora no podía dejar la estación.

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

`objetivo.descanso`
Mariana se va a estacionar a un costado. Dejá libre la entrada.

## Interfaz

### Guías · aprender el turno

`tutorial.sergio_limpieza`
¿Ves el barro que me dejaron? En el depósito tenés el balde y el trapo. Cargá agua en la pileta de acá atrás.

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
Esta historia incluye amenazas y desapariciones.
Hay destellos de luz y sonidos repentinos.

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
MADRUGADA — Historias de ruta

`menu.episodio`
El Desvío

`menu.empezar`
Empezar

`menu.explorar`
Explorar

`menu.inicio`
El desvío

`menu.continuar`
Continuar El desvío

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

### Libreta, mapa e inventario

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

`libreta.margen`
Antes

`mapa.casa_nico`
Almuerzo en casa

### Apuntes personales · mañana y mediodía

`libreta.sobre`
A Sergio le cuesta más decirle que no a Laura que hacerme pedalear hasta El Tala.

`libreta.fotos_club`
Cómo le voy a preguntar si era el salón del club. Si en ese mismo salón me festejaron los seis a mí.

`libreta.fotos_chata`
En la foto del cumple de Julián se ve un pedacito de la chata. La miré tanto que ya no me acuerdo de qué color era la torta.

`libreta.cabina`
De chico, con mi hermana, levantábamos el tubo de la cantera a ver si del otro lado había alguien. Hoy hice lo mismo, por encargo.

`libreta.almuerzo`
En casa sigo comiendo en la punta, con la pata de la mesa entre las rodillas. Ahora que sobran sillas también.

`libreta.promesa`
Le dije a mamá que si llovía dejaba la bici. Más me vale acordarme de llamarla cuando salga.

### Apuntes personales · tarde y relevo

`libreta.trapo`
Cada vez que termino de pasar el trapo me doy cuenta de que dejé el balde del otro lado.

`libreta.mariposa`
Me quedó la marca de la mariposa en la palma. Tanto apretarla para que no se me pierda.

`libreta.consulta`
Elvira dice que el sodero acaba de pasar por la curva. A ése lo espero los martes. Viene siempre por el mismo lado.

`libreta.solo`
Me preguntó a qué hora se iba Sergio y yo le dije hasta quién se quedaba. ¿Para qué?

`libreta.dos`
Le dije que nos quedábamos los dos. Sergio ni enterado de que hoy hace doble turno.

`libreta.chata`
VDL 731. La anoté en la hoja de las cargas y en la columna de los litros le hice una raya.

### Apuntes personales · noche y madrugada

`libreta.familia_auto`
Monte Hermoso. Mi hermana y yo llegábamos al mar con la malla puesta desde Sarandí.

`libreta.oscar`
La radio dijo la 35. Oscar me preguntó por la 8. Me hubiera gustado que escuchara el parte él.

`libreta.mariana`
Mariana. Lo anoto acá porque si llama la hermana voy a terminar diciendo «la del Clio».

`libreta.ruben`
Rubén le hizo luces a uno en el cruce. Dice que se tapó la cara. Ahora, cada vez que cierro los ojos, lo veo haciendo el gesto.

`libreta.corregido`
La dejé para el lado de la escuela. Esta vez me paré en la ruta para verla como la ve el que viene manejando.

`libreta.delfin`
Era chiquito el delfín. Desde el surtidor me había parecido más grande.

`libreta.patrulla`
Ya avisé. Ahora cada vez que oigo un motor espero ver el azul en el techo del shop.

`libreta.testigo`
Al del auto azul le pedí que avisara en el destacamento. Le tendría que haber pedido que se quedara.

`libreta.amanecer`
Me quedó la tinta en el canto de la mano. Me la saqué con jabón y me volví a manchar al abrir el libro.

> Lo que pasó de noche sin dueño (desvio_espontaneos.gd). Solo lo que le pasó en esta partida.
`noche.nota_conocido`
Un camionero me gritó «saludos al Osvaldo». El viejo murió hace casi cinco años. Por ahí no se enteró.

`noche.nota_aullido`
Algo aulló para el lado de las sierras. Escribí «lobo» y lo taché. Perro. Zorro. Qué sé yo.

`noche.nota_aullido_dos`
Lo volví a oír a la madrugada. Después no se oyó nada, ni un grillo.

`noche.nota_pisada`
En el playón, un paso después del mío. Caminé y me paré dos veces más. No lo hizo más.

`noche.nota_pucho`
Fumando afuera se calló el campo de golpe. Una pisada atrás. Tardé en darme vuelta y no sé por qué.

`noche.nota_vacas`
Las vacas del molino miraban para atrás mío. Me di vuelta y nada. Un zorro, diría cualquiera de acá.

`noche.nota_silbido`
Silbaban la que silbaba el viejo. El alero de chapa silba con el viento. Lo anoto para acordarme de que es el alero.

`noche.nota_muda`
Otro privado, de noche. No habló nadie. Se oía viento, como el de acá. Esta vez no era una ruta.

`noche.nota_muda_perdida`
Una perdida de un privado a la noche. Por ahí Rocío. Por ahí no.

### Conversaciones · lo que anota Nico de cada charla

> Las arma juego/charlas.gd: una o dos líneas por charla, en la voz de Nico, nunca la transcripción.
> La hora y el nombre los pone la libreta (el nombre, como lo conocía Nico en ese momento).

`charla.sergio_encargo`
Las fotos del cumple a lo de Elvira, en la bici de él. A la vuelta, levantar el tubo de la cantera a ver si da tono: a Cacho le siguen cobrando la línea.

`charla.elvira_revista`
La revista de mamá está abajo de la caja. De la foto, sólo me mostró el vestido de la nena.

`charla.elvira_chata`
La chata de atrás del nene trajo las mesas del club. El que manejaba comió torta en la vereda, con el motor andando.

`charla.remisero`
El cuñado de Elvira, el del remís. Desde las nueve dice que en diez minutos lo tiene andando.

`charla.sergio_llave`
Sergio y Cacho dieron vuelta la oficina buscando una llave. Me guardó media milanesa.

`charla.mama_rocio`
Rocío llamó a casa. Le preguntó a mamá si sigo durmiendo en la piecita.

`charla.privado`
Número privado. Dije «¿hola?» dos veces. Del otro lado se oía una ruta.

`charla.rocio`
Rocío. La caja de tubos del taller.

`charla.rocio_mentira`
Rocío. Un hombre preguntó por mí en el departamento. Le volví a decir lo de Río Cuarto. Quiere que cambie el número.

`charla.rocio_corto`
Rocío. Un hombre preguntó por mí en el departamento. Le corté antes de que me preguntara dónde estoy.

`charla.sergio_osvaldo`
Mi viejo le fió tres meses de gasoil en el 89, sin firmar nada. Por eso estoy acá. Anotar todo, aunque no carguen, y que no falte un peso.

`charla.beto_nombre`
«¿Vos sos Nico?». Yo no le había dicho el nombre. Me acomodó la cadena de la bici y me dio una mariposa para la flecha.

`charla.beto_solo`
Preguntó a qué hora se va Sergio. Le dije que a la noche me quedo solo.

`charla.beto_dos`
Preguntó a qué hora se va Sergio. Le dije que nos quedamos los dos. No es cierto.

`charla.sergio_relevo`
Si llueve, cerrar el frente y atender por la ventanilla. Anotar todos los autos, aunque no carguen. A las seis me releva.

`charla.capital_si`
Un 011. «¿Nicolás?». Le dije que sí. «Ah, bueno», y cortó.

`charla.capital_no`
Un 011. «¿Nicolás?». Le dije que estaba equivocado. Se quedó callado un rato largo y cortó.

`charla.familia`
Una familia de Villa Mercedes, a Monte Hermoso. El nene va contando los kilómetros.

`charla.familia_flecha`
Una familia de Villa Mercedes, a Monte Hermoso. Les dije que siguieran la flecha.

`charla.familia_kiosco`
Una familia de Villa Mercedes, a Monte Hermoso. Les dije que fueran derecho al kiosco.

`charla.oscar`
Oscar y la señora. Oyeron «habilitada» en la radio y no alcanzaron a oír cuál.

`charla.mariana_hermana`
Mariana, la del Clio. Si llama la hermana preguntando por Mariana, es ella. Quedó en llamarla desde Río Cuarto.

`charla.mariana_delfin`
Mariana, la del Clio. El delfín del espejo se lo trajo la hermana de Mar del Plata.

`charla.ruben_chaleco`
Le hizo luces a uno de chaleco en el cruce. Se tapó la cara con el brazo. La chata, de culata y sin luces.

`charla.ruben_beto`
A las diez Beto le preguntó a Rubén a qué hora entraba yo.

`charla.mariana_porton`
Desde el portón. El de la camioneta le dijo «Nico me avisó que venías sola». Yo no hablé con nadie.

`charla.elvira_vales`
Los duplicados de los vales los guardan en la casilla del sereno, antes del portón.

`charla.viajero_avisa`
El último. El de la camioneta lo paró en la curva. Le pedí que avisara en el destacamento.

`charla.viajero_cartel`
El último. El de la camioneta lo paró en la curva y lo mandó a preguntarme a mí. Le dije que mirara el cartel.

`charla.beto_ventanilla`
En la ventanilla. Quería que pusiera en la hoja de los autos que el auxilio lo pidió la estación, y que firmara.

`charla.sergio_declara`
Quiere todo por escrito. Le dije que iba a contar todo, también lo mío.

`charla.sergio_callo`
Quiere todo por escrito. Le dije que ponía las patentes y las horas. El resto, después.

### Apuntes personales · el pasado de Nico

> Las suma juego/pasado.gd según lo que pasó con cada llamada, mensaje o charla.

`pasado.nota_privado`
A las doce me llamaron de un privado. No habló nadie. Se oía una ruta.

`pasado.nota_privado_perdida`
Una perdida de un privado al mediodía. Desde marzo me llega una por semana.

`pasado.nota_madre`
Un señor fue a casa a preguntar por mí. Mamá no le abrió.

`pasado.nota_rocio`
Rocío le mandó la caja a Vero. Llamaron al departamento preguntando por mí. Sabían lo de la estación.

`pasado.nota_rocio_perdida`
Rocío me llamó a la tarde y no la atendí. Para qué.

`pasado.nota_sergio_verdad`
Le conté a Sergio lo del Ruso. Me dijo que papá le fió el gasoil sin firmar nada. Por eso estoy acá.

`pasado.nota_sergio_excusa`
A Sergio le dije que fue la crisis. No me creyó. Me habló de papá y del gasoil.

`pasado.nota_sergio_corto`
Sergio me preguntó por el taller y le contesté mal. Ahora va a contar la caja dos veces.

`pasado.nota_capital_si`
Un 011 de Sarandí. Preguntó por Nicolás. Le dije que sí, como un boludo.

`pasado.nota_capital_no`
Un 011 de Sarandí. Le dije que estaba equivocado. Se quedó escuchando hasta que corté yo.

`pasado.nota_capital_perdida`
Una perdida de un 011 a la tardecita. No la devolví.

`pasado.nota_billetera`
Llevo la foto doblada desde marzo. No sé por qué no la tiro.

`pasado.nota_buscaron`
Me buscaron a las 03:14 desde un privado. A esa hora a Beto lo tenía delante, del otro lado del vidrio.


### Anotaciones de turno

`libreta.titulo_pendientes`
Nico   /   Pendientes

`libreta.tiempo_libre`
Hasta que pare otro, tengo un rato.

`libreta.registro_camioneta`
17:15   VDL 731   Sin carga

`libreta.indicar_flecha`
Seguir la flecha

`libreta.viajero_avisado`
Avisado

`libreta.indicar_ruta`
Seguir por la 8

`libreta.indicar_kiosco`
Derecho al kiosco

`libreta.casa`
En marzo cerré el taller de Sarandí. Micro hasta Río Cuarto, el bolso, la cama desarmada en la bodega. Sergio me esperó en la parada con la chata y al otro día me enseñó a usar el surtidor. La piecita de las vacaciones estaba igual. Hasta la calcomanía de Racing.

`libreta.familia`
Llamar a Vero a la tarde. Si viene el domingo, que traiga el ventilador. En lo de mamá, con la chapa, a las ocho ya te cocinás.

`libreta.libro`
El gomero anota hasta los parches de bici. A mí me tiene todavía por dos cámaras del invierno pasado.

`libreta.turno`
Encontré la cuenta que hice en Sarandí. Después de la pieza y los micros me quedaban once pesos. Del otro lado, el número de Sergio y el horario del turno.

`libreta.cinta_anterior`
En la cinta figura la chata en el dos. A las cinco y cuarto, igual que en la planilla.

> Recompensa de quien se agachó a mirar el barro del cruce.
`libreta.huellas`
En el cruce, una huella ancha iba y volvía de la cantera. Las cubiertas de una chata como la de Beto. O de cualquier chata.

> Tercera vuelta de cualquier pista, alternada con el objetivo.
`libreta.pista_perdido`
Si no sé qué sigue: {tecla_ronda} Pendientes  ·  [M] Mapa

`libreta.cinta`
10:32. El del chaleco tenía la mano en el timbre de la bici de Sergio. Cuando levantó la cabeza miró justo donde está la cámara.

`libreta.titulo`
Nico   /   Cosas mías

`libreta.ir_diario`
[← →]  Cosas mías       [M]  Mapa       [{tecla_usar}]  Cerrar

`libreta.ir_tareas`
[← →]  Pendientes       [M]  Mapa       [{tecla_usar}]  Cerrar

`libreta.limpieza`
Traer el balde del depósito. Llenarlo en la pileta de la caja.

`libreta.mojar`
Mojar el trapeador en el balde lleno.

`libreta.trapear`
Mantener el clic sobre cada mancha hasta que salga.

`libreta.bolsas`
Llevar las bolsas al contenedor del frente, junto al baño. Volver a cada tacho vacío y ponerle una nueva.

`libreta.reponer`
Traer la caja del depósito. Un clic en cada góndola y otro en la heladera.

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

`mapa.cruce`
Cruce

`mapa.kiosco`
Kiosco de Elvira

`mapa.taller`
Remisero

`mapa.escuela`
A la escuela

`mapa.tranquera`
Tranquera

`mapa.huella`
huella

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

`mapa.casilla`
Casilla

### Nombres de personajes y acciones compartidas

`personaje.remisero`
El remisero

`personaje.hombre_chaleco`
El del chaleco

`personaje.padre`
El papá

`personaje.viajero`
El viajero

`personaje.mujer`
Una mujer

`personaje.destacamento`
Destacamento

`personaje.chica_clio`
La del Clio

`personaje.policia`
POLICÍA

`personas.nombre.mariana`
Mariana

`personas.nombre.hombre`
el hombre

`personas.nombre.ruben`
Rubén

`personas.nombre.sergio`
Sergio

`personas.nombre.camionero`
el camionero

`personas.nombre.nico`
Nico

`personas.accion.hablar`
Hablar con {nombre}

`quien.mariana_telefono`
Mariana  /  Por teléfono

`quien.voz_desde_costado`
Una voz  /  Desde el costado

`quien.voz_otro_lado_chapa`
Una voz  /  Al otro lado de la chapa

`interfaz.dialogo.teclas`
↑ ↓  ·  {tecla_usar}

`interfaz.dialogo.seguir`
{tecla_usar}

`visita.correrse`
Me tuve que correr para dejarlo pasar.

`accion.hablar`
Hablar

`accion.consultar_planilla`
Revisar la planilla del turno

`accion.atender_fijo`
Atender el teléfono

`accion.marcar_fijo`
Usar el fijo

`accion.ver_partida`
Ver cómo se aleja

`accion.responder_al_hombre`
Responder al hombre

`ventanilla.llegando`
Ver quién viene

`ventanilla.cerrar`
Revisar la puerta del shop

`ventanilla.pendiente`
Repasar el pedido

`ventanilla.parte`
Pasarle el parte a Oscar

`ventanilla.ruben`
Contarle a Rubén

`accion.atender_persona`
Atender

`accion.surtidor_fuera_de_servicio`
El uno estaba fuera de servicio.

`accion.consultar_tarea`
Ver qué falta en el playón

`accion.escuchar`
Escuchar

### Ayudas de pantalla y subtítulos de sonido

`ayuda.atajo.ronda`
[{tecla_ronda}]  Ronda

`ayuda.atajo.celular`
[{tecla_celular}]  Celular

`ayuda.volver`
[{tecla_usar}]  Volver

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

`ayuda.sonido.aullido`
> Lobos no hay en Córdoba; el rótulo no dice qué es.
[ Algo aúlla, lejos ]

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

### Pausa y controles

`pausa.titulo_desvio`
El Desvío  ·  {hora}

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
