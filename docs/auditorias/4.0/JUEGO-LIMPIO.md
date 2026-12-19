# Juego limpio · revisión de la 4.0 «Ahora no»

Revisión a mano, clave por clave, de lo que Nico dice, piensa y anota, contra las reglas del guion (`docs/diseno/CINCO-DIAS.md` §3 y §12). No hay prueba automática: esta lista es el registro. Se hizo sobre `juego/copy/textos.md` con los cinco días ya unidos en `t3/4.0`.

Cómo se hizo:

1. Se cotejó cada clave de los bloques de texto del guion con `textos.md`. De 365 claves, 347 están idénticas. Cuatro difieren a propósito (`jueves.nico_pilas`, por dónde quedó el exhibidor; `viernes.irma_perro`, un salto de línea; `movi.cami_confirmar` y `sabado.nota_sergio`, que llevan variables). Catorce no existen con ese nombre porque el texto ya lo traía otro sistema (`generador.*`, `tele.*`, `fondo.accion.tapar`) o porque faltaban (las hojas de la libreta, ver abajo).
2. Lo que no viene del guion (lo escribieron los paquetes) se leyó entero. En las tablas figura como «paquete».
3. Se buscó en todo `textos.md`, no sólo en la campaña: «Ahora no», «Es un minuto», «un tipo», «alguien», «una mujer», «una clienta», «no sé dónde», «ojalá», «aparezca», «no hice nada», «la extraño» y los cortes a mitad de palabra.

## Las reglas

- Nico no afirma nada falso sobre Camila: no dice que no sabe dónde está, que espera que aparezca ni que no hizo nada. Omite, corta o tacha.
- Desde el miércoles a las 18:12, para lo que hace Julián no hay «un tipo» ni «alguien»: se omite el sujeto.
- Ningún cierre niega algo que estuvo en pantalla.
- En su voz, Camila no es «una mujer» ni «una clienta».
- «Ahora no.» sólo contesta la fila de Cami y «Llamar *555».
- Dos cortes a mitad de palabra en toda la campaña: el borrador y la casilla.
- «Es un minuto» en cuatro lugares: el SMS del 8/11, la clienta, Julián en el sendero y Julián en ENTREGARSE.
- Las mentiras a otros personajes existen, pero son opciones que elige quien juega.

## Lo que se corrigió

| Clave | Qué pasaba | Cómo quedó |
|---|---|---|
| `cosas.mochila.ahora_no` → `cosas.mochila.cerrada` | La mochila cerrada contestaba «Ahora no.» de martes a sábado: la frase quedaba gastada fuera de sus dos lugares. | «La dejo cerrada.» |
| `paseo.ahora_no` → `paseo.no_puede` | «Justo ahora no podía dejar la estación.» (modo Explorar). No es la frase, pero la roza. | «No era momento de dejar la estación.» |
| `cierre.viernes_sin_sobre` (nueva) | `cierre.viernes` decía «un sobre con fotos mías» también para quien nunca abrió el sobre. | Variante para quien no lo abrió: «Me dejaron un sobre en la bandeja. No lo abrí.» |
| `libreta.martes` y `libreta.miercoles` (nuevas, texto del guion §12) | El martes no anotaba nada. El miércoles copiaba pensamientos a la hoja Personal («Julián no es amigo mío.», «No pudo entrar.»): la libreta afirmaba lo que el guion manda empezar y tachar. | Las dos hojas del guion: el trabajo con cuidado y «~~Cami~~» tachado. Los pensamientos se siguen diciendo en pantalla y ya no se copian a la hoja. |
| `gomeria.sabado_11_mendez` | El libro de la gomería conservaba de la trama vieja a «un tipo de campera de cuero» que el lunes 13 preguntaba por un Renault 9 blanco. En esta historia nadie busca a Nico en el pueblo antes del miércoles 15. | Se quitaron esos dos renglones. |
| `bandeja.prender()` (código) | Al prender el Nokio el martes entraban a la cola de la red también los cuatro SMS del final (`mama_final_*`): cuatro timbres de «Mensaje de Mamá» que no existen. | La red sólo trae las filas de la bandeja de entrada. |

## Dudas que quedan para el dueño del guion

No se tocaron porque son texto del guion, pero rozan una regla:

1. `cierre.martes_fijo`: «Llamaron al fijo y cortaron. No dijeron nada. Yo tampoco.» En pantalla Nico dijo «YPN, buenas noches.» y «¿Hola?». Leído literal, «Yo tampoco» niega algo que se vio. Si se quiere despejar: «Llamaron al fijo y cortaron. No dijeron nada.»
2. `miercoles.sergio_op_alguien`: «Había alguien.», a las 20:30 del miércoles, después del SMS de las 18:12. Es una opción que elige quien juega y se la dice a Sergio, no un pensamiento, y Nico no vio quién era. Aun así es el único «alguien» en su boca después de las 18:12. Si molesta: «Había pasos.»
3. `final.pie` dice «FIN DE LA DEMO»: decidir si la 4.0 se sigue llamando demo.

## Fuera de esta revisión

Textos del pueblo y del modo Explorar que vienen de versiones anteriores y no nombran a Camila ni a Julián: `mundo.auto.renault_9_blanco`, `mundo.accion.mirar_renault`, `exploracion.comparar_patente_renault`, `paseo.*` (el sobre de Laura), `personas.nombre.mariana` (el actor base de Camila conserva ese id). No contradicen la campaña, pero nadie los releyó contra el guion nuevo.

## Resultado de las búsquedas

- «Ahora no»: `nico.ahora_no`; `prologo.relato_nico` («De lo otro, ahora no.», del guion); `hilo.cami` (dos veces, es de ella); el título (`menu.*`, `pausa.titulo_desvio`). Ninguna otra.
- «Es un minuto», textual: `hilo.cami` (8/11), `miercoles.clienta_pide`, `julian.c_minuto`. En ENTREGARSE, `final.e_julian_minuto` lo dice en cita indirecta («Ella me dijo que era un minuto.»), igual que el guion. `cierre.miercoles_clienta` y `miercoles.nico_minuto` hablan de «un minuto» sin la frase.
- «un tipo»: ninguno en la campaña (el de la gomería se quitó).
- «alguien»: `miercoles.sergio_op_alguien` (duda 2) y `jueves.tele_madre` (lo dice Norma en la tele). El resto son textos del pueblo.
- «una mujer», «una clienta», «una chica»: en boca de doña Irma, de Sergio, del aviso de contenido y de la tarjeta de 2012. En la voz de Nico, sólo `miercoles.sergio_op_mujer` («De una mujer.», opción del guion) y `cierre.jueves_pregunta`, que repite la pregunta de otro («solo o con una chica»).
- «no sé dónde», «ojalá», «aparezca», «no hice nada», «la extraño»: nada en la campaña. («Ojalá» aparece una vez, en el extintor.)
- Cortes a mitad de palabra: `hilo.borrador` («Yo no q») y `hilo.casilla` («Dejá la puerta abier»). Ningún otro.

## Claves revisadas

«Origen» dice si el texto está idéntico al guion o si lo escribió un paquete. Sin nota: revisada y sin observaciones.

### nico.* y prólogo (4)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `prologo.titulo` | otro personaje | guion | Martes 14 de noviembre de 2006 |  |
| `prologo.relato_nico` | Nico | guion | Llegué a El Tala un viernes, cuando amanecía. Había manejado toda la noche. /  / De chico venía los veranos. Mis abuelos tenían la casa frente a la… | «De lo otro, ahora no.» es del guion (tabla de §12). |
| `nico.ahora_no` | Nico | guion | Ahora no. | El único «Ahora no.» de interfaz: la fila de Cami y «Llamar *555». |
| `prologo.lugar` | otro personaje | paquete | Ruta Nacional 8, km 662  ·  El Tala, Córdoba |  |

### cierre.* (42)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `cierre.martes` | Nico | guion | Primer día. Sé cargar, sé cobrar y sé dónde va la llave del depósito. /  / Sergio dice que mi viejo le fió tres meses de gasoil sin firmar nada. Yo… |  |
| `cierre.martes_madre_medias` | Nico | guion | Le dije a mi vieja que fue por lo de Cami. Es verdad. No le dije más. |  |
| `cierre.martes_madre_mentira` | Nico | guion | Le dije a mi vieja que con Cami quedamos bien. Se quedó tranquila. Por hoy alcanza. |  |
| `cierre.martes_madre_ignoro` | Nico | guion | Mi vieja llamó ocho veces. Mañana la llamo. /  / Mañana. |  |
| `cierre.martes_celular_sergio` | Nico | guion | Prendí el teléfono porque me lo pidió Sergio. Si no, seguía apagado. |  |
| `cierre.martes_mensajes` | Nico | guion | Tengo tres mensajes sin abrir. Ahí se quedan. | Sólo entra si los otros cinco están leídos y lo de Cami sigue cerrado: si no, «tres» no sería verdad. |
| `cierre.martes_fijo` | Nico | guion | Llamaron al fijo y cortaron. No dijeron nada. Yo tampoco. | DUDA para el dueño (ver arriba): «Yo tampoco». |
| `cierre.martes_perro` | Nico | guion | El perro no se despegó de la mochila en toda la tarde. |  |
| `cierre.miercoles` | Nico | guion | Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico. /  / Escarbaba. No lo podía sacar. |  |
| `cierre.miercoles_perdido` | Nico | paquete | Chiquito se metió en el monte y lo fui a buscar. Ese sendero lo conozco de chico. /  / Volvió solo, embarrado hasta el codo. | Variante del paquete para quien no llegó al claro: no cuenta lo que no vio. |
| `cierre.miercoles_pasos` | Nico | guion | Atrás mío había pasos. El perro los oyó antes que yo. | Sin sujeto: no dice «alguien». |
| `cierre.miercoles_tapo` | Nico | guion | Volví con la pala. Diez minutos. Me sacaron una foto. |  |
| `cierre.miercoles_miro` | Nico | guion | No volví. La pala quedó en el baúl. |  |
| `cierre.miercoles_no_miro` | Nico | guion | El baúl quedó entreabierto. No miré. | Sólo si nunca le apuntó al baúl abierto ni agarró la pala. |
| `cierre.miercoles_vio_pala` | Nico | corrección | El baúl quedó entreabierto. Vi la pala y no la toqué. | Le apuntó (pensó «La pala del galpón del abuelo.») y subió al auto: «No miré.» negaba lo que vio. |
| `cierre.miercoles_pala_mano` | Nico | corrección | Agarré la pala. No volví. | La tuvo en la mano y no tapó ni la dejó. |
| `cierre.miercoles_clienta` | Nico | guion | Pidió el baño. Dijo que era un minuto. El baño estaba con llave. | Verbos de ella sin sustantivo. «Dijo que era un minuto» es cita indirecta. |
| `cierre.miercoles_julian` | Nico | guion | Mi vieja le dijo a Julián que estoy en Córdoba. /  / Julián no es amigo mío. |  |
| `cierre.jueves` | Nico | guion | Se cortó la luz. Arranqué el generador al tercer tirón. /  / La llave del pilar estaba baja. Sola no se baja. |  |
| `cierre.jueves_generador` | Nico | paquete | Se cortó la luz. Arranqué el generador. /  / La llave del pilar estaba baja. Sola no se baja. |  |
| `cierre.jueves_tarde` | Nico | paquete | Se cortó la luz. El generador arrancó al sexto tirón. /  / La llave del pilar estaba baja. Sola no se baja. |  |
| `cierre.jueves_pilar_antes` | Nico | paquete | Se cortó la luz. /  / La llave del pilar estaba baja. Sola no se baja. |  |
| `cierre.jueves_policia` | Nico | guion | La policía fue a lo de mi vieja a preguntar por Cami. Les dijo Córdoba. El pueblo no. |  |
| `cierre.jueves_noticia_oyo` | Nico | guion | En la tele pasaron la foto del paredón. Se la saqué yo, en enero. Dijeron lo de la mochila. |  |
| `cierre.jueves_noticia_cambio` | Nico | guion | En la tele había una foto. Cambié de canal. | Dice lo que hizo él; no niega la foto. |
| `cierre.jueves_noticia_mudo` | Nico | guion | En la tele había una foto. No subí el volumen. | Idem. Sólo si la placa le pasó por adelante. |
| `cierre.jueves_guardo` | Nico | guion | El teléfono de ella sigue en la mochila. Lo tuve en la mano, en el paredón. No lo tiré. |  |
| `cierre.jueves_guardo_sin_bajar` | Nico | paquete | El teléfono de ella sigue en la mochila. Lo tuve en la mano. | Abrió el armario y no bajó: la decisión cae en su omisión (`sin_mirar`, evade); el texto dice lo que vio sin darle el punto. |
| `cierre.jueves_tiro` | Nico | guion | Tiré el teléfono de ella al tajamar. Hizo menos ruido del que pensaba. |  |
| `cierre.jueves_sin_mirar` | Nico | guion | Sonó una alarma en el armario. No abrí. | La alarma es un hecho del mundo: puede afirmarla. |
| `cierre.jueves_pregunta` | Nico | guion | Preguntaron en el pueblo si yo andaba solo o con una chica. | Sin sujeto: «Preguntaron…». |
| `cierre.jueves_fin` | Nico | guion | No dormí. |  |
| `cierre.viernes` | Nico | guion | Sergio no me miró en todo el día. /  / Me dejaron un sobre con fotos mías. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor. | Sólo si abrió el sobre (vio las copias). |
| `cierre.viernes_sin_sobre` | Nico | paquete | Sergio no me miró en todo el día. /  / Me dejaron un sobre en la bandeja. No lo abrí. Me tajearon las cuatro gomas. Pegaron un papel en el surtidor. | NUEVA en el cierre: para quien no abrió el sobre. |
| `cierre.viernes_abrio` | Nico | guion | Leí todo. Lo que me escribió ella y lo que le escribí yo. /  / Lo escribí yo. |  |
| `cierre.viernes_borro` | Nico | guion | Borré los mensajes. Veintisiete. El teléfono me preguntó si estaba seguro. |  |
| `cierre.viernes_cerrados` | Nico | guion | Los mensajes siguen ahí. Sin abrir. |  |
| `cierre.viernes_empezados` | Nico | corrección | Empecé a leer. No terminé. | Abrió la hoja y salió antes del 6/11 23:48: no cuenta como abrir, pero «Sin abrir.» negaba lo que vio. |
| `cierre.viernes_madre_mintio` | Nico | guion | Mi vieja me preguntó si sigo siendo su hijo. Le dije que no fui yo. |  |
| `cierre.viernes_madre_hijo` | Nico | guion | Mi vieja me preguntó si fui yo y si sigo siendo su hijo. Le contesté una sola. |  |
| `cierre.viernes_madre_callo` | Nico | guion | Mi vieja me preguntó si sigo siendo su hijo. No le contesté. |  |
| `cierre.viernes_fin` | Nico | guion | Mañana le golpeo a Tito por las gomas. /  / Mañana es sábado. |  |

### libreta (hojas de Nico) (5)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `jueves.libreta_generador` | Nico (libreta) | paquete | Generador: canilla, cebador, tirar. |  |
| `jueves.libreta_telefono` | Nico (libreta) | paquete | ~~El teléfono~~ |  |
| `viernes.libreta` | Nico (libreta) | paquete | Gomas: lunes. / ~~Decirle a mi vieja~~ |  |
| `libreta.martes` | Nico | guion | Súper 1,889. Gasoil 1,439. La llave del depósito, en el gancho. / Llamar a mamá. | Del guion §12; la agregó el cierre (el martes no anotaba nada). |
| `libreta.miercoles` | Nico | guion | Chiquito se mete al monte. / ~~Cami~~ | Del guion §12; reemplaza los pensamientos que el paquete copiaba a la hoja. |

### martes.* (120)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `martes.nico_dale` | Nico | paquete | Dale. |  |
| `martes.nico_calla` | Nico | paquete | … |  |
| `martes.casa_cama` | Nico | guion | No desarmé el bolso. Tampoco armé la cama. |  |
| `martes.casa_mochila` | Nico | guion | Acá no la dejo. |  |
| `martes.obj.llegada` | objetivo | paquete | Entrá al shop. Sergio te espera. |  |
| `martes.obj.llegada_detalle` | objetivo | paquete | La puerta del shop es la de vidrio, del lado de la ruta. Sergio está en la caja. |  |
| `martes.irma_perro` | otro personaje | guion | ¡Chiquito! Dejalo tranquilo al muchacho, che. |  |
| `martes.irma_reconoce` | otro personaje | guion | Vos sos el nieto de la Chola. El Nicolás. / Viniste en el verano con una chica, ¿no? Tan dada, ella. / ¿Y no vino? |  |
| `martes.irma_op_cortamos` | Nico | guion | Cortamos. |  |
| `martes.irma_op_perro` | Nico | guion | ¿El perro es suyo, doña? |  |
| `martes.irma_resp_cortamos` | otro personaje | guion | Ay. Qué lástima. / Le caía bien al Chiquito, y mirá que a este no le cae bien nadie. |  |
| `martes.irma_resp_perro` | otro personaje | guion | Mío, mío… Come acá y duerme acá. Es de él mismo. / Y no le hace caso a nadie, te aviso. |  |
| `martes.sergio_perro` | otro personaje | guion | Mirá vos. Le gustó la mochila. / Vení, que te muestro. |  |
| `martes.obj.armario` | objetivo | paquete | Dejá la mochila en tu armario, en el depósito. |  |
| `martes.obj.armario_detalle` | objetivo | paquete | El depósito está pasando la caja, por la puerta de madera. Tu armario es el tercero, el de la cinta. |  |
| `martes.accion.mochila_guardar` | interfaz / mundo | paquete | Guardar la mochila |  |
| `martes.sergio_armario` | otro personaje | guion | Este es tuyo. Era del Rubén, que se fue a Río Cuarto. / La llave del depósito, en el gancho de atrás de la caja. Siempre en el gancho. Si no está e… |  |
| `martes.sergio_mochila` | otro personaje | guion | ¿Eso es todo lo que trajiste? |  |
| `martes.nico_mochila` | Nico | guion | Es… sí. Eso. |  |
| `martes.empuja.armario` | objetivo | paquete | El armario, Nico. El de la cinta, en el depósito. |  |
| `martes.resuelve.armario` | objetivo | paquete | Dejala para después. Vení, que hay gente. |  |
| `martes.obj.cargar` | objetivo | paquete | Atendé a Aníbal en el surtidor 2. |  |
| `martes.obj.cargar_detalle` | objetivo | paquete | En el surtidor 2: descolgá el pico, cargá veinte pesos de gasoil y colgalo. |  |
| `martes.obj.gatillo` | objetivo | paquete | Cargá veinte pesos de gasoil y soltá el gatillo. |  |
| `martes.obj.colgar` | objetivo | paquete | Colgá el pico. |  |
| `martes.nombre.anibal` | interfaz / mundo | paquete | Aníbal |  |
| `martes.sergio_surtidor` | otro personaje | guion | Pico, gatillo, mirás los números y no el pico. Cuando llega a veinte soltás. / Si te pasás, la diferencia la ponés vos. Así se aprende, ¿vistes? |  |
| `martes.anibal_saluda` | otro personaje | guion | ¿Vos sos el nuevo? Poneme veinte de gasoil, que con esto llego a Sampacho y vuelvo. |  |
| `martes.accion.descolgar` | interfaz / mundo | paquete | Descolgar el pico |  |
| `martes.accion.gatillo` | interfaz / mundo | paquete | Apretar el gatillo |  |
| `martes.accion.soltar` | interfaz / mundo | paquete | Soltar el gatillo |  |
| `martes.accion.colgar` | interfaz / mundo | paquete | Colgar el pico |  |
| `martes.nico_pasado` | Nico | paquete | Me pasé. La diferencia la ponía yo. |  |
| `martes.empuja.cargar` | objetivo | paquete | Dejá, pibe, el pico lo descuelgo yo. Vos apretá. |  |
| `martes.resuelve.cargar` | objetivo | paquete | Dejá, cargo yo. Cobrame veinte. |  |
| `martes.obj.cobrar` | objetivo | paquete | Cobrale a Aníbal: marcá veinte en la caja. |  |
| `martes.obj.cobrar_detalle` | objetivo | paquete | Llevá el billete de Aníbal a la caja, marcá los veinte y guardalo en el cajón. |  |
| `martes.obj.vuelto` | objetivo | paquete | Sacá el vuelto del cajón y llevaselo a Aníbal. |  |
| `martes.obj.vuelto_detalle` | objetivo | paquete | Son treinta de vuelto: sacalos del cajón de la caja y llevaselos a Aníbal, que espera en el surtidor. |  |
| `martes.anibal_paga` | otro personaje | paquete | Cobrate de acá. No tengo más chico. |  |
| `martes.sergio_caja` | otro personaje | guion | Marcás, cobrás, cerrás el cajón. Nunca dejés el cajón abierto con gente adentro. / Y anotá todo. Aunque no carguen. |  |
| `martes.sergio_padre` | otro personaje | guion | Tu viejo me fió tres meses de gasoil en el ochenta y nueve. Sin firmar nada. / Por eso estás acá. Para que sepas. |  |
| `martes.accion.dar_vuelto` | interfaz / mundo | paquete | Darle el vuelto |  |
| `martes.anibal_chau` | otro personaje | paquete | Gracias, pibe. Aguantalo al Sergio. |  |
| `martes.empuja.cobrar` | objetivo | paquete | Marcá veinte y guardá el de cincuenta en el cajón. |  |
| `martes.empuja.vuelto` | objetivo | paquete | Veinte de cincuenta, treinta. Tres de diez, del cajón. |  |
| `martes.resuelve.cobrar` | objetivo | paquete | Correte. Mirá cómo se hace. |  |
| `martes.resuelve.vuelto` | objetivo | paquete | El vuelto se lo alcanzo yo. |  |
| `martes.obj.parabrisas` | objetivo | paquete | Don Oscar pide el parabrisas. Si querés. |  |
| `martes.obj.parabrisas_detalle` | objetivo | paquete | El balde con el secador está al lado del surtidor 2. El vidrio es opcional. |  |
| `martes.nombre.oscar` | interfaz / mundo | paquete | Don Oscar |  |
| `martes.oscar_vidrio` | otro personaje | paquete | Buenas. ¿Me le pasás el secador al vidrio? Vengo comiendo bichos desde Achiras. |  |
| `martes.oscar_gracias` | otro personaje | paquete | Así da gusto. Gracias, pibe. |  |
| `martes.sergio_vidrio` | otro personaje | paquete | El vidrio otro día. |  |
| `martes.obj.numero` | objetivo | paquete | Hablá con Sergio en la caja. |  |
| `martes.obj.numero_detalle` | objetivo | paquete | Sergio te llama desde la caja. |  |
| `martes.obj.prender` | objetivo | paquete | Prendé el celular: [{tecla_celular}]. |  |
| `martes.sergio_celular` | otro personaje | guion | Dame tu número, por si tengo que avisarte algo. / …¿Apagado? Prendelo, haceme el favor. Acá el teléfono se atiende. |  |
| `martes.sergio_numero` | otro personaje | paquete | Dame tu número, por si tengo que avisarte algo. |  |
| `martes.nico_numero` | Nico | paquete | Anotá. |  |
| `martes.sergio_celular_suena` | otro personaje | guion | Epa. Te extrañan. |  |
| `martes.empuja.numero` | objetivo | paquete | Dale, Nico. Prendelo. |  |
| `martes.resuelve.numero` | Nico | paquete | Lo prendí. |  |
| `martes.obj.lista` | objetivo | paquete | Se viene el agua. Leé la lista de Sergio, junto a la caja. |  |
| `martes.obj.lista_detalle` | objetivo | paquete | Entrá el cartel de la vereda, poné el balde bajo la gotera del baño y atá la lona de la leña, atrás del depósito. |  |
| `martes.tele_pronostico` | interfaz / mundo | guion | ALERTA POR TORMENTAS FUERTES PARA EL SUR DE CÓRDOBA |  |
| `martes.empuja.lista` | objetivo | paquete | Dejá, dejá. Eso lo hago yo, que se larga. |  |
| `martes.obj.parpadeo` | objetivo | paquete | Volvé al shop. |  |
| `martes.obj.parpadeo_detalle` | objetivo | paquete | Volvé al shop. Sergio está en la caja. |  |
| `martes.sergio_luz` | otro personaje | guion | Tranquilo, vuelve sola. Cuando no vuelve, hay un generador en la casilla de atrás. / La linterna grande está en el cajón de abajo de la caja. Las p… |  |
| `martes.sergio_se_queda` | otro personaje | guion | Con esta agua no cruzo ni en pedo. Y vos tampoco te vas a ir. / Poné la pava. |  |
| `martes.obj.mate` | objetivo | paquete | Poné la pava en el anafe, atrás del mostrador. |  |
| `martes.obj.mate_detalle` | objetivo | paquete | El anafe está atrás del mostrador. Poné la pava y cebá un mate. A Sergio se le puede dar charla. |  |
| `martes.mate_sergio` | otro personaje | paquete | Qué manera de llover. Hasta que pare no hay nada que hacer. |  |
| `martes.mate_op_tajamar` | Nico | paquete | ¿El tajamar sigue estando? |  |
| `martes.mate_op_monte` | Nico | paquete | ¿Y el monte de atrás? |  |
| `martes.mate_op_nada` | Nico | paquete | Nada. Está bien así. |  |
| `martes.mate_resp_tajamar` | otro personaje | paquete | Sigue. En el verano se llena de gurises. Ahora está bajo, se ve el barro. |  |
| `martes.mate_resp_monte` | otro personaje | paquete | Igual que siempre. De ahí sacábamos leña con tu abuelo. |  |
| `martes.empuja.mate` | objetivo | paquete | Traé, que cebo yo. |  |
| `martes.obj.bandeja` | objetivo | paquete | Atendé al camionero por la ventanilla. |  |
| `martes.obj.bandeja_detalle` | objetivo | paquete | Lo que pide va en la bandeja de la ventanilla: los Derbi están en la cigarrera y la Cola-Coca, en la heladera. La plata se marca en la caja y va al… |  |
| `martes.sergio_ventanilla` | otro personaje | guion | Desde las diez, puerta cerrada y todo por acá. Bandeja para afuera, plata para adentro, bandeja para afuera. / No le abrás a nadie. Al que conozcas… |  |
| `martes.camionero_pide` | otro personaje | guion | Dos atados de Derbi y una Cola-Coca. ¿Fría tenés? |  |
| `martes.accion.pedido` | interfaz / mundo | paquete | Preguntar qué lleva |  |
| `martes.camionero_no` | otro personaje | paquete | Eso no. Dos Derbi y una Cola-Coca. |  |
| `martes.camionero_paga` | otro personaje | paquete | Nueve con sesenta. Está justo. |  |
| `martes.camionero_chau` | otro personaje | paquete | Buenas noches, pibe. |  |
| `martes.empuja.bandeja` | objetivo | paquete | Dos Derbi de la cigarrera y la Cola-Coca de la heladera. A la bandeja. |  |
| `martes.resuelve.bandeja` | objetivo | paquete | Yo lo atiendo. Mirá. |  |
| `martes.obj.sergio_se_va` | objetivo | paquete | Sergio se va. |  |
| `martes.obj.sergio_se_va_detalle` | objetivo | paquete | Sergio se va. Escuchá lo que te deja dicho. |  |
| `martes.sergio_fijo` | otro personaje | guion | Si suena el fijo, atendés: «YPN, buenas noches». Son proveedores o es la Marta. / Me voy, que me mata. Mañana a las seis. |  |
| `martes.obj.madre` | objetivo | paquete | Quedaste solo. La ventanilla es tuya. |  |
| `martes.obj.madre_suena` | objetivo | paquete | Suena tu celular: [{tecla_celular}]. |  |
| `martes.mama_atiende` | otro personaje | guion | ¡Nicolás! Por fin. ¿Vos sabés las veces que te llamé? / ¿Estás bien? ¿Comiste? ¿Sergio cómo te trató? |  |
| `martes.nico_mama_bien` | Nico | guion | Bien, ma. Bien. |  |
| `martes.mama_pregunta` | otro personaje | guion | Decime la verdad, que soy tu madre. / ¿Te fuiste por lo de la plata o por lo de Cami? |  |
| `martes.mama_op_medias` | Nico | guion | Por lo de Cami. No quiero hablar. |  |
| `martes.mama_op_mentira` | Nico | guion | Por la plata, ya te dije. Con Cami quedamos bien. |  |
| `martes.mama_op_cortar` | Nico | guion | Tengo gente, ma. Te llamo. |  |
| `martes.mama_resp_medias` | otro personaje | guion | …Bueno. Bueno, hijo. Las cosas se terminan. / Es buena chica. Dejala tranquila y que el tiempo acomode. / Abrigate. |  |
| `martes.mama_resp_mentira` | otro personaje | guion | Ah, bueno. Mejor así. Porque esa chica te quería. / Cuando hables con ella mandale un beso de mi parte. |  |
| `martes.nico_mama_corta` | Nico | guion | Tengo que cortar, ma. Hay gente. |  |
| `martes.mama_resp_cortar` | otro personaje | guion | Siempre tenés gente. Llamame. No me hagas llamar a mí. |  |
| `martes.obj.suena` | objetivo | paquete | Quedaste solo en el shop. |  |
| `martes.obj.suena_fijo` | objetivo | paquete | Suena el fijo, al lado de la caja. |  |
| `martes.accion.atender_fijo` | interfaz / mundo | paquete | Atender |  |
| `martes.fijo_atiende` | Nico | guion | YPN, buenas noches. |  |
| `martes.fijo_silencio` | otro personaje | guion | (una respiración) |  |
| `martes.fijo_hola` | Nico | guion | ¿Hola? |  |
| `martes.fijo_corta` | otro personaje | guion | (cortaron) |  |
| `martes.fijo_paro` | Nico | paquete | Dejó de sonar. |  |
| `martes.obj.cerrar` | objetivo | paquete | Cerrá. La lista está pegada junto a la caja. |  |
| `martes.obj.cerrar_detalle` | objetivo | paquete | Contá la caja, apagá los tubos, cerrá el baño con llave, poné el candado de servicio y colgá la llave en el gancho. |  |
| `martes.obj.irse` | objetivo | paquete | Sacá la mochila del armario y subí al auto. |  |
| `martes.obj.irse_detalle` | objetivo | paquete | La mochila está en tu armario, en el depósito. El auto, al costado, saliendo por el frente. |  |
| `martes.obj.auto` | objetivo | paquete | Subí al auto. |  |
| `martes.accion.mochila_llevar` | interfaz / mundo | paquete | Colgarse la mochila |  |
| `martes.resuelve.cerrar` | Nico | paquete | Cerré apurado. Mañana lo hago bien. |  |

### miercoles.* (69)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `miercoles.pista.mochila` | objetivo | paquete | Guardar la mochila en el armario. |  |
| `miercoles.nico_julian` | Nico | guion | Julián no es amigo mío. |  |
| `miercoles.pista.tareas` | objetivo | paquete | Trapear el barro del salón y reponer la heladera. |  |
| `miercoles.sergio_llamaron` | otro personaje | guion | Che, a la mañana llamó uno preguntando si acá trabajaba un Nicolás. Le dije que sí, que entrabas a las seis. / …¿Hice mal? |  |
| `miercoles.op_seguir` | Nico | paquete | … |  |
| `miercoles.pista.mate` | objetivo | paquete | Sergio ceba mate en el mostrador. |  |
| `miercoles.sergio_pregunta` | otro personaje | guion | Un taller andando en Buenos Aires y te venís a cargar nafta acá. / ¿Y vos de qué te escapás, pibe? |  |
| `miercoles.sergio_op_mujer` | Nico | guion | De una mujer. | Opción que elige quien juega, a Sergio; no es narración. Del guion. |
| `miercoles.sergio_op_plata` | Nico | guion | Debo plata. |  |
| `miercoles.sergio_op_chiste` | Nico | guion | Del calor. ¿Está lavado ese mate? |  |
| `miercoles.sergio_resp_mujer` | otro personaje | guion | ¡Ja! Como todos. / …¿La del verano? Linda chica. Le compró un alfajor al perro. / Bueno. No me meto. |  |
| `miercoles.sergio_resp_plata` | otro personaje | guion | Ah. Algo me dijo tu vieja. / Mientras no te vengan a cobrar acá, es cosa tuya. |  |
| `miercoles.sergio_resp_chiste` | otro personaje | guion | Ja. Tomá, tomá. Lavado está, lo que no sé es desde cuándo. |  |
| `miercoles.sergio_resp_nada` | otro personaje | guion | Era un chiste, che. Qué cara. |  |
| `miercoles.pista.irma` | objetivo | paquete | Doña Irma está en el salón. |  |
| `miercoles.irma_pide` | otro personaje | guion | Nico. El Chiquito se me fue para el monte, por atrás de ustedes. / Lo llamo y no viene. Y yo con esta rodilla ahí no entro. |  |
| `miercoles.irma_op_solo` | Nico | guion | Ya va a volver solo, doña. |  |
| `miercoles.irma_op_caja` | Nico | guion | Estoy con la caja. |  |
| `miercoles.irma_op_voy` | Nico | guion | Voy. |  |
| `miercoles.sergio_cubre` | otro personaje | guion | Andá, andá, que yo me quedo. / Llevate la linterna grande, que en un rato ahí adentro no se ve nada. |  |
| `miercoles.irma_monte` | otro personaje | guion | Vos lo conocés, ¿no? Si te criaste ahí adentro. |  |
| `miercoles.nico_monte` | Nico | guion | De chico. |  |
| `miercoles.pista.buscar` | objetivo | paquete | Buscar a Chiquito en el monte. |  |
| `miercoles.nico_tranquera` | Nico | guion | La tranquerita está atrás del depósito, al lado de la leña. |  |
| `miercoles.indicacion.huellas` | objetivo | paquete | Hay patas en el barro. Con la linterna se ven. Bajan por el sendero. |  |
| `miercoles.nico_derecho` | Nico | paquete | Las patas siguen derecho. |  |
| `miercoles.nico_tajamar` | Nico | guion | Tomó agua y se volvió. |  |
| `miercoles.nico_huella` | Nico | guion | Por la huella vieja. Por ahí sacábamos la leña. |  |
| `miercoles.nico_tala` | Nico | guion | Por abajo del tala caído. Siempre se pasó por abajo. |  |
| `miercoles.ayuda_agacharse` | interfaz / mundo | paquete | [{agacharse}]  Agacharse (mantener) |  |
| `miercoles.nico_chiquito` | Nico | guion | Chiquito. Vení. |  |
| `miercoles.nico_sali` | Nico | guion | Salí de ahí. / Salí. ¡Salí! |  |
| `miercoles.prompt_collar` | interfaz / mundo | guion | Agarrarlo del collar |  |
| `miercoles.indicacion.claro` | objetivo | paquete | Agarrar a Chiquito del collar. |  |
| `miercoles.nico_collar` | Nico | guion | Dale. Dale, vamos. |  |
| `miercoles.pista.sacar` | objetivo | paquete | Sacar a Chiquito del monte. |  |
| `miercoles.prompt_quien` | interfaz / mundo | guion | Preguntar quién anda |  |
| `miercoles.nico_quien` | Nico | guion | ¿Quién anda? |  |
| `miercoles.objetivo_luces` | objetivo | guion | Volver a las luces. |  |
| `miercoles.pista.marquesina` | objetivo | paquete | Doña Irma y Sergio esperan bajo la marquesina. |  |
| `miercoles.irma_vuelve` | otro personaje | guion | ¡Ahí está! Vení para acá, bandido. Mirá cómo estás, embarrado hasta el codo. |  |
| `miercoles.irma_nunca` | otro personaje | guion | Qué raro. Si este nunca se mete ahí. / Desde la semana pasada se me para en la tranquera y llora. |  |
| `miercoles.sergio_blanco` | otro personaje | guion | Estás blanco, pibe. ¿Qué viste? |  |
| `miercoles.sergio_op_alguien` | Nico | guion | Había alguien. | DUDA para el dueño (ver arriba): «alguien» después de las 18:12, en una opción. |
| `miercoles.sergio_op_nada` | Nico | guion | Nada. Me agité. |  |
| `miercoles.sergio_resp_alguien` | otro personaje | guion | Liebreros, serán. Entran por el tajamar con los galgos. / Igual, de noche ahí no te metás. |  |
| `miercoles.sergio_resp_agite` | otro personaje | guion | Dejá el pucho, entonces. |  |
| `miercoles.sergio_se_va` | otro personaje | paquete | Mañana a las seis. La linterna dejala en el cajón. |  |
| `miercoles.pista.ventanilla` | objetivo | paquete | Atender la ventanilla. |  |
| `miercoles.nico_auto` | Nico | paquete | Hace un rato que está ahí. | Sin sujeto. |
| `miercoles.cacho_auto` | otro personaje | guion | Che, porteño. Ahí enfrente hay uno durmiendo en el auto. Desde la tarde. / No es de acá. Yo los conozco a todos los que duermen en auto. |  |
| `miercoles.nico_colilla` | Nico | guion | Una colilla. Todavía tibia. |  |
| `miercoles.clienta_pide` | otro personaje | guion | Es un minuto. | Uno de los cuatro «Es un minuto». |
| `miercoles.nico_bano` | Nico | guion | ¿El baño? A la vuelta. |  |
| `miercoles.clienta_op_llave` | Nico | guion | Esperá, que te doy la llave. |  |
| `miercoles.clienta_op_abro` | Nico | guion | Está con llave. Ahora te abro. |  |
| `miercoles.nico_llave` | Nico | guion | Ni la llave esperó. |  |
| `miercoles.nico_minuto` | Nico | guion | Le di un minuto. | «Le di un minuto.»: no es la frase de ella. |
| `miercoles.nico_no_entro` | Nico | guion | No pudo entrar. | Percepción, sin sustantivo. |
| `miercoles.nico_nada_trapear` | Nico | guion | No hay nada que trapear. |  |
| `miercoles.pista.cerrar` | objetivo | paquete | Cerrar la estación. La lista está al lado de la caja. |  |
| `miercoles.pista.irse` | objetivo | paquete | Irse a casa. |  |
| `miercoles.nico_escarbo` | Nico | guion | El perro escarbó. |  |
| `miercoles.baul_pala` | Nico | guion | La pala del galpón del abuelo. |  |
| `miercoles.prompt_pala` | interfaz / mundo | guion | Agarrar la pala |  |
| `miercoles.prompt_cerrar_baul` | interfaz / mundo | guion | Cerrar el baúl |  |
| `miercoles.nico_diez` | Nico | guion | Taparlo mejor. Diez minutos. |  |
| `miercoles.prompt_dejar_pala` | interfaz / mundo | guion | Dejar la pala |  |
| `miercoles.nico_flash` | Nico | guion | Eso fue un flash. |  |

### jueves.* (76)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `jueves.objetivo.sms` | objetivo | paquete | Empezar el turno. |  |
| `jueves.detalle.sms` | objetivo | paquete | Sergio está en la caja. Se quiere ir antes de que baje la niebla. |  |
| `jueves.objetivo.irma` | objetivo | paquete | Doña Irma viene para el shop. |  |
| `jueves.detalle.irma` | objetivo | paquete | Doña Irma te espera en el salón, al lado de la caja. |  |
| `jueves.nico_calla` | Nico | paquete | … |  |
| `jueves.irma_pregunto` | otro personaje | guion | Nico. Hoy a la mañana anduvo un muchacho por lo de la Elvira, preguntando por el chico nuevo de la YPN. / Porteño, como vos. Educado. Que si hacía … |  |
| `jueves.irma_solo` | otro personaje | guion | Yo le dije que solo. ¿Hice mal? |  |
| `jueves.sergio_quien` | otro personaje | guion | ¿Quién te anda buscando, Nico? |  |
| `jueves.sergio_op_uno` | Nico | guion | Uno de Buenos Aires. | Verdad que esquiva, opción a Sergio. |
| `jueves.sergio_op_ni_idea` | Nico | guion | Ni idea. | Mentira a un personaje: la elige quien juega. |
| `jueves.sergio_resp_uno` | otro personaje | guion | Ah. / …¿Y se viene de Buenos Aires a buscarte a vos? Hay que tener ganas. |  |
| `jueves.sergio_resp_ni_idea` | otro personaje | guion | Mm. Si es por plata, acá no quiero quilombo. ¿Estamos? |  |
| `jueves.objetivo.sergio_se_va` | objetivo | paquete | Seguir el turno con Sergio. |  |
| `jueves.detalle.sergio_se_va` | objetivo | paquete | Sergio se va antes de que baje la niebla. Después quedás solo hasta el cierre. |  |
| `jueves.sergio_se_va` | otro personaje | guion | Se viene la niebla. Me voy antes de que no se vea la ruta. / Cualquier cosa me llamás al celular, que el fijo de casa anda cuando quiere. |  |
| `jueves.objetivo.corte` | objetivo | paquete | Solo en la estación hasta el cierre. |  |
| `jueves.detalle.corte` | objetivo | paquete | Atendé la caja. El turno cierra a las 23:30. |  |
| `jueves.objetivo.borrador` | objetivo | paquete | Se cortó la luz. |  |
| `jueves.detalle.borrador` | objetivo | paquete | La linterna grande no prende. Queda la luz del Nokio.    [{tecla_celular}]  Sacar el Nokio |  |
| `jueves.nico_bolsillo` | Nico | guion | Se desbloqueó en el bolsillo. |  |
| `jueves.nico_borrador` | Nico | guion | Eso lo escribí yo. No lo terminé. | Verdad. |
| `jueves.sergio_llama` | otro personaje | guion | ¿Se cortó ahí? Desde acá se ve el cartel apagado, y en el pueblo hay luz. / Será el fusible de la línea: eso es de la cooperativa. Mañana los llamo… |  |
| `jueves.objetivo.pilas` | objetivo | paquete | Cambiarle las pilas a la linterna. |  |
| `jueves.detalle.pilas` | objetivo | paquete | Las pilas están en el mostrador, al lado de los encendedores. La linterna, donde la dejaste. |  |
| `jueves.nico_pilas` | Nico | paquete | Pilas. En el mostrador, al lado de los encendedores. |  |
| `jueves.sergio_empuja_pilas` | otro personaje | paquete | Pilas hay en el mostrador, al lado de los encendedores. |  |
| `jueves.objetivo.generador` | objetivo | paquete | Arrancar el generador. |  |
| `jueves.detalle.casilla` | objetivo | paquete | La casilla del generador está atrás del depósito, pasando la leña. Se sale por la puerta de servicio. |  |
| `jueves.nico_casilla` | Nico | guion | La casilla del generador. Atrás, pasando la leña. |  |
| `jueves.sergio_empuja_casilla` | otro personaje | paquete | La casilla está pasando la leña. |  |
| `jueves.detalle.arrancar` | objetivo | paquete | Abrir la nafta, sacar el cebador y tirar de la piola. |  |
| `jueves.sergio_empuja_arrancar` | otro personaje | paquete | Cebador afuera y tirá con ganas, no con miedo. |  |
| `jueves.nico_arranca_tarde` | Nico | guion | Arrancó al sexto tirón. |  |
| `jueves.objetivo.tele` | objetivo | paquete | Volver al salón. |  |
| `jueves.detalle.tele` | objetivo | paquete | Volvió la luz. La tele del salón se prendió sola. |  |
| `jueves.tele_placa` | interfaz / mundo | guion | AVELLANEDA · BUSCAN A UNA JOVEN DE 24 AÑOS |  |
| `jueves.tele_de_lejos` | interfaz / mundo | paquete | …de veinticuatro años… |  |
| `jueves.tele_nombre` | interfaz / mundo | paquete | Noticiero |  |
| `jueves.tele_nombre_madre` | interfaz / mundo | paquete | Norma, madre de Camila |  |
| `jueves.tele_locutor` | interfaz / mundo | guion | Camila Iriarte, de veinticuatro años, falta de su casa de Wilde desde el jueves de la semana pasada. / Salió a las siete y media de la tarde. Fue a… |  |
| `jueves.tele_madre` | interfaz / mundo | guion | Mi hija no se va sin avisar. Mi hija avisa hasta cuando llega tarde del trabajo. / Mi hijo la salió a buscar. / Alguien sabe dónde está. |  |
| `jueves.tele_cierre` | interfaz / mundo | guion | Cualquier dato, a la comisaría de Wilde. |  |
| `jueves.nico_foto` | Nico | guion | Esa foto se la saqué yo. |  |
| `jueves.tele_otro_canal` | interfaz / mundo | guion | (música) |  |
| `jueves.nico_tele_mudo` | Nico | guion | No subí el volumen. |  |
| `jueves.objetivo.turno` | objetivo | paquete | Seguir el turno. |  |
| `jueves.detalle.turno` | objetivo | paquete | Falta para el cierre. Atendé la caja. |  |
| `jueves.objetivo.alarma` | objetivo | paquete | Suena una alarma en el depósito. |  |
| `jueves.detalle.alarma` | objetivo | paquete | Viene de tu armario, en el depósito. |  |
| `jueves.rotulo_alarma` | interfaz / mundo | guion | (una alarma de celular, en el depósito) |  |
| `jueves.objetivo.mochila` | objetivo | paquete | La alarma viene de la mochila. |  |
| `jueves.detalle.mochila` | objetivo | paquete | Abrí la mochila. Suena adentro. |  |
| `jueves.celular_cami_mirar` | otro personaje | guion | Un Nokio con tapa, rojo. Un colgante de mostacillas. Una calcomanía de una huella de perro. |  |
| `jueves.celular_cami_pantalla` | otro personaje | guion | Alarma  22:50 / El ultimo 17 / ¿Encender el telefono? |  |
| `jueves.prompt_agarrar` | interfaz / mundo | guion | Agarrarlo |  |
| `jueves.nico_apagado` | Nico | guion | Está apagado. La alarma suena igual. Los jueves salía tarde. |  |
| `jueves.nico_lleva` | Nico | guion | Acá no puede quedar. Diez minutos. |  |
| `jueves.objetivo.paredon` | objetivo | paquete | Bajar al tajamar. |  |
| `jueves.detalle.paredon` | objetivo | paquete | Por la puerta de servicio, la tranquerita y el sendero. Derecho en la bifurcación, hasta el paredón. |  |
| `jueves.nico_pisadas` | Nico | guion | Zapatillas. No son mías. | No dice de quién son. |
| `jueves.nico_paredon` | Nico | guion | Acá se sentó. |  |
| `jueves.prompt_tirar` | interfaz / mundo | guion | Tirarlo |  |
| `jueves.prompt_guardar` | interfaz / mundo | guion | Guardármelo |  |
| `jueves.nico_tiro` | Nico | guion | Hizo menos ruido del que pensaba. |  |
| `jueves.nico_guarda` | Nico | guion | No. |  |
| `jueves.objetivo.volver` | objetivo | paquete | Volver a la estación. |  |
| `jueves.detalle.volver` | objetivo | paquete | Por el sendero, hasta la tranquerita. |  |
| `jueves.objetivo.cerrar` | objetivo | paquete | Cerrar la estación. |  |
| `jueves.detalle.cerrar` | objetivo | paquete | La lista de cierre está pegada junto a la caja. Hoy suma apagar el generador. |  |
| `jueves.lista_generador` | interfaz / mundo | paquete | Apagar el generador |  |
| `jueves.nico_no_vuelve` | Nico | paquete | La luz de la calle no volvió. |  |
| `jueves.objetivo.pilar` | objetivo | paquete | La estación quedó sin luz. |  |
| `jueves.detalle.pilar` | objetivo | paquete | El pilar de luz está en el borde del playón, del lado de la ruta. |  |
| `jueves.nico_falta_pilar` | Nico | paquete | Así las heladeras quedan sin frío. |  |
| `jueves.objetivo.auto` | objetivo | paquete | Subir al auto. |  |
| `jueves.detalle.auto` | objetivo | paquete | El auto está al costado del depósito. |  |

### viernes.* (72)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `viernes.tele_placa` | interfaz / mundo | guion | CASO CAMILA · ALLANARON EL DEPARTAMENTO DE LA EX PAREJA |  |
| `viernes.sergio_llega` | otro personaje | guion | Llegaste. |  |
| `viernes.sergio_dia` | otro personaje | guion | Che, Nico. ¿Vos qué día llegaste al pueblo? |  |
| `viernes.sergio_op_viernes` | Nico | guion | El viernes. |  |
| `viernes.sergio_op_por` | Nico | guion | ¿Por? |  |
| `viernes.sergio_resp_viernes` | otro personaje | guion | El viernes. / …Mirá vos. |  |
| `viernes.sergio_resp_por` | otro personaje | guion | Por nada. Por saber. |  |
| `viernes.sergio_buscan` | otro personaje | guion | Uno de Buenos Aires, me dijiste. El que te anda buscando. / …¿Y la chica del verano? |  |
| `viernes.nico_calla` | Nico | guion | … |  |
| `viernes.sergio_nada` | otro personaje | guion | No, nada. |  |
| `viernes.sergio_padre` | otro personaje | guion | Tu viejo me sacó de una muy jodida. Yo eso no me lo olvido. / Pero tu viejo era tu viejo. |  |
| `viernes.irma_perro` | otro personaje | paquete | El Chiquito se me volvió a ir para el monte. Para el mismo lado. / Lo atajé en la tranquerita de ustedes, a los gritos. / Ahí andaba el muchacho es… |  |
| `viernes.irma_tele` | otro personaje | guion | Che, y en el noticiero había una chica igualita a la que trajiste en el verano. Igualita. / Hasta el paredón de atrás parecía el del tajamar. |  |
| `viernes.irma_op_es_ella` | Nico | guion | Es ella. |  |
| `viernes.irma_op_soga` | Nico | guion | ¿Lo ató con soga o con cadena, doña? |  |
| `viernes.irma_op_silencio` | Nico | guion | … |  |
| `viernes.irma_resp_es_ella` | otro personaje | guion | Ay, Dios mío. / ¿Y vos sabés algo, Nico? |  |
| `viernes.irma_resp_es_ella_dos` | otro personaje | guion | Bueno. Bueno. Yo rezo. |  |
| `viernes.irma_resp_soga` | otro personaje | guion | Con soga. / …Igualita era. |  |
| `viernes.irma_resp_silencio` | otro personaje | guion | Será otra. Hay tantas chicas. |  |
| `viernes.sergio_se_va` | otro personaje | guion | Hoy cerrás vos. Yo me voy. / La llave, en el gancho. |  |
| `viernes.camionero_pide` | otro personaje | paquete | Buenas. Poneme treinta. |  |
| `viernes.camionero_paga` | otro personaje | paquete | Justo. Hasta la vuelta. |  |
| `viernes.prompt_cargar` | interfaz / mundo | paquete | Cargar treinta |  |
| `viernes.sobre` | otro personaje | guion | FOTO COLOR · Río Cuarto / Revelado en 1 hora |  |
| `viernes.prompt_sobre` | interfaz / mundo | paquete | Levantar el sobre |  |
| `viernes.reverso_corriendo` | interfaz / mundo | paquete | MIÉRCOLES |  |
| `viernes.reverso_ventanilla` | interfaz / mundo | paquete | ¿CON QUIÉN HABLÁS? | Letra de Julián, no de Nico. |
| `viernes.reverso_pala` | interfaz / mundo | paquete | MIÉRCOLES · CASI LAS 12 |  |
| `viernes.reverso_surtidor` | interfaz / mundo | paquete | JUEVES |  |
| `viernes.reverso_casa` | interfaz / mundo | paquete | ¿DÓNDE ESTÁ? |  |
| `viernes.foto_ventanilla` | otro personaje | guion | El miércoles. Cuando pidió el baño. |  |
| `viernes.foto_pala` | otro personaje | guion | Me vio. |  |
| `viernes.ayuda_copias` | interfaz / mundo | paquete | [{tecla_usar}]  Seguir     [{tecla_girar}]  Dar vuelta     [{tecla_inspeccionar}]  Acercar |  |
| `viernes.monitor_costado` | interfaz / mundo | paquete | Cámara 02    /    Costado |  |
| `viernes.nico_cubiertas` | Nico | guion | Las cuatro. Un tajo en el costado de cada una. |  |
| `viernes.volante` | otro personaje | guion | BUSCAMOS A CAMILA /  / Camila Iriarte, 24 años. / Falta de su casa de Wilde, Buenos Aires, desde el jueves 9 de noviembre. / Campera de jean, pañue… |  |
| `viernes.prompt_arrancar` | interfaz / mundo | guion | Arrancarlo |  |
| `viernes.ayuda_volante` | interfaz / mundo | paquete | [{tecla_usar}]  Arrancarlo     [{tecla_inspeccionar}]  Leer el texto     [{tecla_dejar}]  Dejarlo |  |
| `viernes.ayuda_volante_texto` | interfaz / mundo | paquete | [{tecla_usar}]  Arrancarlo     [{tecla_inspeccionar}]  Ver la fotocopia     [{tecla_dejar}]  Dejarlo |  |
| `viernes.camila_puerta` | otro personaje | guion | Dejá la puerta abierta. |  |
| `viernes.lista_ultimo` | interfaz / mundo | guion | Los mensajes. |  |
| `viernes.nico_leyo` | Nico | guion | Lo escribí yo. |  |
| `viernes.prompt_mochila` | interfaz / mundo | paquete | Llevarse la mochila |  |
| `viernes.nico_falta_mochila` | Nico | paquete | La mochila. Acá no la dejo. | Del paquete; repite «Acá no la dejo» del martes. |
| `viernes.objetivo.sergio` | objetivo | paquete | Entrar al shop. |  |
| `viernes.objetivo.sergio_detalle` | objetivo | paquete | Sergio está en la caja. Entrar al shop. |  |
| `viernes.objetivo.sms` | objetivo | paquete | El celular. |  |
| `viernes.objetivo.sms_detalle` | objetivo | paquete | Entraron tres mensajes seguidos.     [{tecla_celular}]  Sacar el celular |  |
| `viernes.objetivo.irma` | objetivo | paquete | Doña Irma. |  |
| `viernes.objetivo.irma_detalle` | objetivo | paquete | Doña Irma está en la puerta del shop. |  |
| `viernes.objetivo.sergio_se_va` | objetivo | paquete | Sergio se va. |  |
| `viernes.objetivo.turno` | objetivo | paquete | Seguir el turno. |  |
| `viernes.objetivo.camionero` | objetivo | paquete | Atender el surtidor. |  |
| `viernes.objetivo.camionero_detalle` | objetivo | paquete | Hay un camión en el surtidor 2. Cargarle treinta. |  |
| `viernes.objetivo.sobre` | objetivo | paquete | La ventanilla. |  |
| `viernes.objetivo.sobre_detalle` | objetivo | paquete | Golpearon el vidrio de la ventanilla. Hay algo en la bandeja. |  |
| `viernes.objetivo.cubiertas` | objetivo | paquete | El monitor. |  |
| `viernes.objetivo.cubiertas_detalle` | objetivo | paquete | Un siseo largo, del lado del depósito. Mirar el monitor o salir a ver el auto. |  |
| `viernes.objetivo.auto` | objetivo | paquete | El auto. |  |
| `viernes.objetivo.auto_detalle` | objetivo | paquete | El auto quedó bajo. Salir a verlo, al costado del depósito. |  |
| `viernes.objetivo.volver` | objetivo | paquete | Volver al shop. |  |
| `viernes.objetivo.volante` | objetivo | paquete | El surtidor 2. |  |
| `viernes.objetivo.volante_detalle` | objetivo | paquete | Hay un papel pegado en la columna del surtidor 2. |  |
| `viernes.objetivo.caja` | objetivo | paquete | Volver a la caja. |  |
| `viernes.objetivo.caja_detalle` | objetivo | paquete | Volver a la caja. Falta cerrar. |  |
| `viernes.objetivo.lista` | objetivo | paquete | La lista de cierre. |  |
| `viernes.objetivo.lista_detalle` | objetivo | paquete | La lista de cierre está junto a la caja. Hoy cierra Nico. |  |
| `viernes.objetivo.mensajes` | objetivo | paquete | Los mensajes. |  |
| `viernes.objetivo.mensajes_detalle` | objetivo | paquete | Los mensajes. El teléfono ya está en la mano. |  |
| `viernes.objetivo.cerrar` | objetivo | paquete | La mochila. Y a pie. |  |
| `viernes.objetivo.cerrar_detalle` | objetivo | paquete | El auto no sirve. Sacar la mochila del armario del depósito y salir caminando del playón. |  |

### sabado.* (53)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `sabado.objetivo.tito` | objetivo | paquete | Tito está con el auto. |  |
| `sabado.objetivo.tito_detalle` | objetivo | paquete | Tito está agachado al lado del auto, al costado del depósito. |  |
| `sabado.objetivo.nota` | objetivo | paquete | Hay un papel sobre la caja. |  |
| `sabado.objetivo.nota_detalle` | objetivo | paquete | Sobre la caja hay una hoja del talonario. Es la letra de Sergio. |  |
| `sabado.objetivo.sms` | objetivo | paquete | La caja. Hasta las diez. |  |
| `sabado.objetivo.sms_detalle` | objetivo | paquete | Atender la caja hasta las diez. El Nokio, en el bolsillo. |  |
| `sabado.objetivo.familia` | objetivo | paquete | Hay gente en el surtidor. |  |
| `sabado.objetivo.familia_detalle` | objetivo | paquete | Una rural en el surtidor dos. Salir a despachar. |  |
| `sabado.objetivo.calla` | objetivo | paquete | Falta poco para las diez. |  |
| `sabado.objetivo.calla_detalle` | objetivo | paquete | Falta poco para cerrar. Chiquito ladra desde enfrente. |  |
| `sabado.tito_gomas` | otro personaje | guion | Esto no es un clavo, porteño. Es un tajo. Trincheta o cuchillo, de costado. Las cuatro. / De esa medida no tengo. El lunes voy a Río Cuarto y te tr… |  |
| `sabado.tito_debes` | otro personaje | guion | ¿A quién le debés, vos? |  |
| `sabado.tito_lunes` | otro personaje | guion | Y bueh. El lunes. |  |
| `sabado.nico_calla` | Nico | paquete | … |  |
| `sabado.accion.nota` | interfaz / mundo | paquete | Leer la hoja |  |
| `sabado.nota_sergio` | otro personaje | paquete | Nico: /  / Me fui a Sampacho con la Marta. / Cerrá a las diez. La plata dejala en la caja. La llave, en lo de la Irma. /  / El lunes no hace falta … |  |
| `sabado.nota_sergio_volante` | otro personaje | guion | Vi el papel del surtidor. |  |
| `sabado.accion.despachar` | interfaz / mundo | paquete | Despachar |  |
| `sabado.objetivo.apagon` | objetivo | paquete | Se cortó la luz. |  |
| `sabado.objetivo.apagon_detalle` | objetivo | paquete | No hay luz en ningún lado. Enfrente tampoco. |  |
| `sabado.objetivo.irma` | objetivo | paquete | Doña Irma grita desde su puerta. |  |
| `sabado.objetivo.irma_detalle` | objetivo | paquete | Doña Irma grita desde su puerta, del otro lado de la ruta. |  |
| `sabado.objetivo.generador` | objetivo | paquete | El generador. |  |
| `sabado.objetivo.generador_detalle` | objetivo | paquete | El generador está en la casilla, detrás del depósito. |  |
| `sabado.objetivo.fijo` | objetivo | paquete | Suena el fijo. |  |
| `sabado.objetivo.fijo_detalle` | objetivo | paquete | Suena el teléfono fijo, en el mostrador. |  |
| `sabado.objetivo.cruza` | objetivo | paquete | Viene para acá. |  |
| `sabado.objetivo.cruza_detalle` | objetivo | paquete | Cruza la ruta. Viene para acá. |  |
| `sabado.irma_apagon` | otro personaje | guion | ¡Nico! ¡Se cortó en todo el pueblo! ¡Hasta el destacamento! / ¡Cerrá y andate a tu casa, m'hijo! |  |
| `sabado.accion.fijo` | interfaz / mundo | paquete | Atender |  |
| `sabado.fijo_nombre` | interfaz / mundo | paquete | Teléfono |  |
| `sabado.fijo_julian` | otro personaje | guion | Nico. / Soy Julián. / Estoy enfrente. Te veo la linterna. |  |
| `sabado.fijo_julian_dos` | otro personaje | guion | No cortes. No vine a hacerte nada. / Decime dónde está mi hermana y me voy. |  |
| `sabado.fijo_op_no_se` | Nico | guion | No sé de qué me hablás. | Mentira a Julián: la elige quien juega. |
| `sabado.fijo_op_andate` | Nico | guion | Andate, Julián. |  |
| `sabado.fijo_op_colgar` | Nico | guion | … |  |
| `sabado.fijo_resp_no_se` | otro personaje | guion | No me mientas. Por favor. No me mientas. |  |
| `sabado.fijo_resp_andate` | otro personaje | guion | No me voy a ir. |  |
| `sabado.nico_gancho` | Nico | guion | La llave. En el gancho. |  |
| `sabado.nico_luz_puerta` | Nico | guion | Tiene la linterna pegada a la puerta. Esperá. |  |
| `sabado.nico_tranquera` | Nico | guion | La tranquerita. |  |
| `sabado.nico_despues` | Nico | guion | Sabía que iba a venir. | Único pensamiento después de la revelación. |
| `sabado.julian_foto` | otro personaje | guion | Acá. / Acá le sacaste la foto. / Mi vieja la tiene en la heladera. |  |
| `sabado.julian_quieto` | otro personaje | guion | No corriste. / ¿Por qué no corriste? |  |
| `sabado.julian_pregunta` | otro personaje | guion | ¿Dónde está? / Decime dónde está y te suelto. Te lo juro por mi vieja. |  |
| `sabado.op_entregarse` | Nico | guion | En el monte. Yo te llevo. |  |
| `sabado.op_negar` | Nico | guion | No sé de qué me hablás. | Idem, una sola vez. |
| `sabado.op_huir` | Nico | guion | Estirar la mano hasta la linterna. |  |
| `sabado.julian_negar` | otro personaje | guion | Mirame. / Mirame a la cara y decímelo de nuevo. / Tenías la mochila en tu armario. |  |
| `sabado.julian_telefono_agua` | otro personaje | guion | …Ese es el teléfono de Cami. / Lo tiraste al agua. |  |
| `sabado.julian_espera` | otro personaje | guion | Decímelo. |  |
| `sabado.julian_espera_dos` | otro personaje | guion | No me voy a ir, Nico. |  |
| `sabado.julian_espera_tres` | otro personaje | guion | Tengo toda la noche. |  |

### final.* (lo que dice o elige Nico y lo que le contestan) (47)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `final.e_viva` | otro personaje | guion | ¿Está viva? |  |
| `final.e_no` | otro personaje | guion | No. |  |
| `final.e_que` | otro personaje | guion | ¿Qué le hiciste? |  |
| `final.e_op_mate` | Nico | guion | La maté yo. El jueves. En mi casa. |  |
| `final.e_op_irse` | Nico | guion | No la dejé irse. |  |
| `final.e_op_perdon` | Nico | guion | Perdoname. |  |
| `final.e_op_callar` | Nico | guion | … |  |
| `final.e_julian_minuto` | otro personaje | guion | Ella me dijo que era un minuto. / Yo le dije que la acompañaba. | El cuarto lugar: Julián en ENTREGARSE, en cita indirecta, como en el guion. |
| `final.e_julian_callar` | otro personaje | guion | Ni eso. |  |
| `final.e_telefono` | otro personaje | guion | El teléfono de ella está en la mochila. Está todo ahí. Lo que le escribí. |  |
| `final.e_telefono_agua` | otro personaje | guion | El teléfono está ahí abajo. Lo tiré yo. |  |
| `final.e_julian_telefono` | otro personaje | guion | Ya sé lo que le escribiste. Me los mostró ella. |  |
| `final.e_caminar` | otro personaje | guion | Levantate. / Caminá adelante. |  |
| `final.e_tronco` | otro personaje | guion | En la bifurcación, por la huella vieja. Pasando el tronco. |  |
| `final.e_aca` | otro personaje | guion | Acá. |  |
| `final.e_prompt_ayudar` | interfaz / mundo | guion | Ayudar |  |
| `final.e_no_toques` | otro personaje | guion | No la toques. |  |
| `final.e_gomez` | otro personaje | paquete | ¡Policía! ¿Quién anda? |  |
| `final.e_sergio` | otro personaje | paquete | ¡Nico! |  |
| `final.e_tarjeta_sergio_hora` | otro personaje | paquete | 22:10 |  |
| `final.e_tarjeta_sergio` | otro personaje | guion | Sergio había ido a Sampacho a decir lo que sabía. La madre de Nicolás había dicho el nombre del pueblo esa tarde. Llegaron juntos. |  |
| `final.e_tarjeta_domingo_hora` | otro personaje | paquete | Domingo 19/11 · 07:40 |  |
| `final.e_tarjeta_domingo` | otro personaje | guion | La sacaron a las siete y cuarenta de la mañana. La reconoció el hermano. |  |
| `final.e_sms_mintio` | otro personaje | guion | Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Me dijiste que no habias sido vos. Me lo dijiste a mi. Mamá |  |
| `final.e_sms_hijo` | otro personaje | guion | Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Me dijiste que eras mi hijo. No se que hago con eso ahora. Mamá |  |
| `final.e_sms_callo` | otro personaje | guion | Estoy en la terminal de Rio Cuarto. En el bar esta la tele prendida. Dicen tu nombre. No me contestaste y ahora entiendo por que. Mamá |  |
| `final.e_sms_dos` | otro personaje | guion | Rezo por esa chica. Por vos no me sale. |  |
| `final.e_epilogo_edad` | otro personaje | guion | Camila Iriarte tenía 24 años. |  |
| `final.e_epilogo_condena` | otro personaje | guion | En 2008 a Nicolás lo condenaron por homicidio simple. |  |
| `final.e_epilogo_mensajes_juicio` | otro personaje | guion | Los mensajes se leyeron en el juicio. |  |
| `final.e_epilogo_mensajes_memoria` | otro personaje | guion | Los mensajes los contó Julián de memoria. La defensa dijo que no había constancia. |  |
| `final.e_epilogo_voz` | otro personaje | guion | El mensaje de voz lo escuchó primero un perito. Nicolás no lo había escuchado nunca. |  |
| `final.e_epilogo_ley` | otro personaje | guion | En 2012 la ley argentina incorporó como agravante matar a una mujer por violencia de género. En 2006 no tenía nombre. |  |
| `final.e_nombre` | interfaz / mundo | guion | Dijo dónde estaba. |  |
| `final.e_frase` | otro personaje | guion | No arregla nada. |  |
| `final.h_prompt_pegar` | interfaz / mundo | guion | Pegar |  |
| `final.h_julian_no` | otro personaje | guion | No. |  |
| `final.h_prompt_arrancar` | interfaz / mundo | guion | Arrancar |  |
| `final.h_llamando` | otro personaje | guion | Mamá / llamando… |  |
| `final.h_tarjeta_julian` | otro personaje | guion | A Julián Iriarte lo encontraron el lunes 20 de noviembre en el tajamar de El Tala. Tenía 28 años. |  |
| `final.h_tarjeta_madre` | otro personaje | guion | La madre de Nicolás llegó a Río Cuarto el domingo a las siete. No la fue a buscar nadie. |  |
| `final.h_tarjeta_auto` | otro personaje | guion | El auto apareció en Villa Mercedes, sin nafta. |  |
| `final.h_tarjeta_monte` | otro personaje | guion | Rastrillaron el monte una tarde, con lluvia. |  |
| `final.h_tarjeta_perro` | otro personaje | guion | Doña Irma no volvió a soltar al perro. |  |
| `final.h_tarjeta_camila` | otro personaje | guion | A Camila Iriarte la siguen buscando. |  |
| `final.h_nombre` | interfaz / mundo | guion | Se fue. |  |
| `final.h_frase` | otro personaje | guion | Camila no apareció. |  |

### julian.* (para la regla de «Es un minuto» y los cortes) (26)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `julian.a_abrime` | Julián | guion | Nico. Abrime. |  |
| `julian.a_hablar` | Julián | guion | Quiero hablar. Nada más. |  |
| `julian.a_kilometros` | Julián | guion | Manejé setecientos kilómetros. Hablemos. |  |
| `julian.a_vieja` | Julián | guion | Mi vieja no duerme desde el jueves. |  |
| `julian.a_conmigo` | Julián | guion | Decime que está con vos. / Mentime. Decime eso y me voy. |  |
| `julian.a_luz` | Julián | guion | El jueves te corté la luz para ver si salía ella. / Saliste vos solo. |  |
| `julian.a_solo` | Julián | guion | Te vi hablar solo en la ventanilla, Nico. |  |
| `julian.visto` | Julián | guion | ¡Pará! ¡Pará, por favor! |  |
| `julian.b_abri` | Julián | guion | ¡Abrí! ¡Abrí la puerta! |  |
| `julian.b_mochila_uno` | Julián | guion | …No. |  |
| `julian.b_mochila_dos` | Julián | guion | Esta es la mochila de Cami. / Se la regalé yo. |  |
| `julian.b_billetera` | Julián | guion | La billetera. Las llaves de casa. |  |
| `julian.b_telefono` | Julián | guion | Y el teléfono. Tenés el teléfono. |  |
| `julian.b_mochila_tres` | Julián | guion | ¿Qué hace acá? ¡¿Qué hace acá, Nico?! |  |
| `julian.b_donde` | Julián | guion | ¡DECIME DÓNDE LA DEJASTE! |  |
| `julian.c_monte` | Julián | guion | ¡Dos días caminé este monte! ¡Dos días! |  |
| `julian.c_aviso` | Julián | guion | ¡Ella me avisó que iba a tu casa! ¡Me avisó! |  |
| `julian.c_acompanar` | Julián | guion | ¡Yo le dije que la acompañaba! |  |
| `julian.c_minuto` | Julián | guion | ¡«Es un minuto», me dijo! ¡Un minuto! | Uno de los cuatro «Es un minuto». |
| `julian.c_comisaria` | Julián | guion | ¡En la comisaría me dijeron que esperara! ¡Esperé una semana! |  |
| `julian.c_gomas` | Julián | guion | ¡Te corté las gomas para que fueras a pie! ¡Pensé que me ibas a llevar! |  |
| `julian.c_pala` | Julián | guion | ¡Te vi salir de acá con una pala! ¡Con una pala, hijo de puta! |  |
| `julian.c_juro` | Julián | guion | ¡No te voy a hacer nada! ¡Decime dónde y me voy! ¡Te lo juro! |  |
| `julian.c_anios` | Julián | guion | Tiene veinticuatro años, Nico. |  |
| `julian.d_no_hay` | Julián | guion | No hay por dónde, Nico. Ya está. |  |
| `julian.d_quieto` | Julián | guion | Caminá. Al tajamar. Caminá. |  |

### sms.* e hilo.* (48)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `sms.mama_sabado` | otro personaje | guion | Saque pasaje. Salgo esta noche de Retiro y llego a Rio Cuarto a las 7. No me digas que no vaya. Mamá |  |
| `sms.mama_sabado_r_no` | Nico (SMS) | guion | No vengas, ma. |  |
| `sms.mama_sabado_no` | otro personaje | guion | Ya estoy en la terminal. Perdoname, hijo. |  |
| `sms.red_buscaron` | otro personaje | guion | Te buscaron mientras tu linea estaba apagada: / 011 4555-0162   7 llamadas   ult. 13/11 21:35 / 011 15 5555-0139   5 llamadas   ult. 10/11 03:40 |  |
| `sms.red_casilla` | otro personaje | guion | Tenes 1 mensaje de voz nuevo. Para escucharlo llama al *555. |  |
| `sms.mama_viernes10` | otro personaje | guion | Nico atendeme. Te llamo y da apagado. Estas bien? |  |
| `sms.mama_domingo12` | otro personaje | guion | Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo. |  |
| `sms.mama_lunes13` | otro personaje | guion | Te llame cuatro veces hoy. Empezas mañana no? Avisame como te fue. Abrigate que alla refresca de noche. |  |
| `sms.mama_martes` | otro personaje | guion | No me atendes. Decime al menos si te fuiste por la plata o por lo de Cami. Mamá |  |
| `sms.mama_martes_r_medias` | Nico (SMS) | guion | Por lo de Cami. No quiero hablar. |  |
| `sms.mama_martes_r_mentira` | Nico (SMS) | guion | Por la plata. Con Cami quedamos bien. |  |
| `sms.mama_martes_medias` | otro personaje | guion | Bueno hijo. Dejala tranquila. Abrigate. |  |
| `sms.mama_martes_mentira` | otro personaje | guion | Mejor asi. Mandale un beso. Abrigate. |  |
| `sms.sergio_martes` | otro personaje | paquete | Cerraste? Caja, tubos, baño con llave, candado y la llave al gancho. Hasta mañana. |  |
| `sms.mama_miercoles` | otro personaje | guion | Julian anduvo preguntando por vos, que bueno que tengas amigos asi. Le dije que estabas en Cordoba. |  |
| `sms.mama_miercoles_r_que` | Nico (SMS) | guion | Que le dijiste exactamente? |  |
| `sms.mama_miercoles_r_nadie` | Nico (SMS) | guion | Ma no le digas a nadie donde estoy. A nadie. |  |
| `sms.mama_miercoles_que` | otro personaje | guion | Que estabas en Cordoba trabajando en una estacion de servicio. El pueblo no se lo dije, quedate tranquilo. Es buen chico Julian. |  |
| `sms.mama_miercoles_nadie` | otro personaje | guion | A nadie mas. Perdoname, pense que era amigo tuyo. El pueblo no se lo dije. |  |
| `sms.mama_miercoles_silencio` | otro personaje | guion | El pueblo no se lo dije. Contestame cuando puedas. |  |
| `sms.mama_jueves` | otro personaje | guion | Vino la policia a preguntar por Camila. Hace una semana que no aparece. Ustedes no habian cortado? |  |
| `sms.mama_jueves_dos_bien` | otro personaje | guion | Vos me dijiste que habian quedado bien. Cuando hablaste con ella? |  |
| `sms.mama_jueves_dos` | otro personaje | guion | Les dije que estas en Cordoba. El pueblo no se lo dije, como me pediste. Hice bien? |  |
| `sms.mama_jueves_r_cortamos` | Nico (SMS) | guion | Cortamos, si. Hace tres semanas. |  |
| `sms.mama_jueves_r_no_la_veo` | Nico (SMS) | guion | Hace mucho que no la veo. | Mentira a la madre: la elige quien juega. |
| `sms.mama_jueves_cortamos` | otro personaje | guion | Eso les dije. La madre esta desesperada, pobre mujer. Si sabes algo llamalos, Nico. |  |
| `sms.mama_jueves_no_la_veo` | otro personaje | guion | Bueno. Si te llaman deciles eso. La madre esta desesperada. |  |
| `sms.mama_jueves_silencio` | otro personaje | guion | Nico contestame. Me dejaron un telefono para que llames. |  |
| `sms.mama_jueves_foto` | otro personaje | guion | No puedo dormir. En la tele pasaron la foto de Camila. Esa foto es en el tajamar, no? Se la sacaste vos. |  |
| `sms.mama_jueves_foto_r_si` | Nico (SMS) | guion | Si. En enero. |  |
| `hilo.borrador_cabeza` | otro personaje | guion | Para: Cami / Guardado 09/11/06  21:52 |  |
| `hilo.borrador` | otro personaje | guion | Cami perdoname. Yo no q | Corte a mitad de palabra 1 de 2. |
| `hilo.borrador_sigue` | otro personaje | guion | Cami perdoname. Yo no quise |  |
| `sms.mama_viernes_uno` | otro personaje | guion | Encontraron sangre en tu departamento. |  |
| `sms.mama_viernes_dos` | otro personaje | guion | Decime que no fuiste vos. |  |
| `sms.mama_viernes_tres` | otro personaje | guion | Seguis siendo mi hijo? Mamá |  |
| `sms.mama_viernes_r_no_fui` | Nico (SMS) | guion | No fui yo, ma. | Idem. |
| `sms.mama_viernes_r_hijo` | Nico (SMS) | guion | Soy tu hijo. |  |
| `sms.mama_viernes_r_fui` | Nico (SMS) | guion | Fui yo. | Siempre tachada. |
| `sms.mama_viernes_no_fui` | otro personaje | guion | Gracias a Dios. Entonces volve y decilo vos. Yo te acompaño. |  |
| `sms.mama_viernes_hijo` | otro personaje | guion | Eso no es lo que te pregunte. |  |
| `sms.mama_viernes_silencio` | otro personaje | guion | Nicolas. |  |
| `hilo.cami` | otro personaje | guion | Sábado 28/10 /  / Cami  11:02 / Me llevé lo que pude. Quedó una caja con libros y la ropa de invierno. La llave te la dejo en el taller, arriba del… | Acá están el «Es un minuto» del 8/11 y el «Ahora no, Nico» de ella. |
| `hilo.fin` | otro personaje | guion | Fin de los mensajes. |  |
| `hilo.casilla_prompt` | interfaz / mundo | guion | Llamar *555 |  |
| `hilo.casilla_cabeza` | otro personaje | guion | Casilla de mensajes. / Tiene un mensaje nuevo. / Recibido el nueve de noviembre a las veinte y un minutos. |  |
| `hilo.casilla` | otro personaje | guion | Nico. Estoy abajo, me estoy mojando. Bajame la caja y me voy. /  / [el portero eléctrico] /  / No. No voy a subir. /  / [el portero eléctrico] /  /… | Corte a mitad de palabra 2 de 2. «Dejá la puerta abierta» sale de acá. |
| `hilo.casilla_fin` | otro personaje | guion | Fin del mensaje. Para borrarlo, marque siete. Para guardarlo, marque nueve. |  |

### Sistemas con voz de Nico: cosas, generador, tele, fondo, tajamar, linterna, facón, persecución (56)

| Clave | Quién | Origen | Texto | Nota |
|---|---|---|---|---|
| `persecucion.accion.cerradura` | interfaz / mundo | paquete | Forzar la cerradura |  |
| `persecucion.accion.pasador` | interfaz / mundo | paquete | Correr el pasador |  |
| `persecucion.accion.alambre` | interfaz / mundo | paquete | Desatar el alambre |  |
| `persecucion.trabando` | otro personaje | paquete | {verbo}  {barra} |  |
| `generador.puerta.abrir` | otro personaje | paquete | Abrir la casilla |  |
| `generador.puerta.candado` | otro personaje | paquete | Tiene candado. |  |
| `generador.candado_abierto` | otro personaje | paquete | El candado está abierto. Sergio lo deja puesto. | Rastro real, sin sujeto. |
| `generador.canilla.abrir` | otro personaje | paquete | Abrir la nafta |  |
| `generador.canilla.cerrar` | otro personaje | paquete | Cerrar la nafta |  |
| `generador.cebador.sacar` | otro personaje | paquete | Sacar el cebador |  |
| `generador.cebador.meter` | otro personaje | paquete | Meter el cebador |  |
| `generador.piola` | otro personaje | paquete | Tirar de la piola |  |
| `generador.espera` | otro personaje | paquete | Esperar que se desahogue |  |
| `generador.apagar` | otro personaje | paquete | Apagar el generador |  |
| `generador.orden` | otro personaje | paquete | Canilla. Cebador. Tirar. |  |
| `generador.ahogado` | otro personaje | paquete | Se ahogó. La canilla estaba cerrada. |  |
| `generador.sin_cebador` | otro personaje | paquete | El cebador. |  |
| `generador.arranca` | otro personaje | paquete | Ahí está. |  |
| `generador.sin_capuchon` | otro personaje | paquete | Falta el capuchón de la bujía. Lo arrancaron. | «Lo arrancaron»: impersonal, sin «alguien». |
| `generador.pilar.subir` | otro personaje | paquete | Subir la llave |  |
| `generador.pilar.cuchilla` | otro personaje | paquete | La llave del pilar es de cuchilla. No salta sola. |  |
| `linterna.nombre` | interfaz / mundo | paquete | linterna |  |
| `linterna.prender` | otro personaje | paquete | Prender |  |
| `linterna.apagar` | otro personaje | paquete | Apagar |  |
| `linterna.sin_pilas` | otro personaje | paquete | No prende. Las pilas. |  |
| `tele.accion.prender` | interfaz / mundo | paquete | Prender la tele |  |
| `tele.accion.apagar` | interfaz / mundo | paquete | Apagar la tele |  |
| `tele.accion.canal` | interfaz / mundo | paquete | Cambiar de canal |  |
| `tele.accion.volumen` | interfaz / mundo | paquete | Subir el volumen |  |
| `tele.sin_corriente` | otro personaje | paquete | Sin luz no prende. |  |
| `fondo.accion.tranquera_abrir` | interfaz / mundo | paquete | Sacar el alambre  {barra} |  |
| `fondo.accion.tranquera_cerrar` | interfaz / mundo | paquete | Cerrar la tranquerita |  |
| `fondo.borde_monte` | otro personaje | paquete | Monte cerrado. Por ahí no se pasa. |  |
| `fondo.accion.tapar` | interfaz / mundo | paquete | Tapar  {barra} |  |
| `tajamar.borde_agua` | otro personaje | paquete | Barro hasta la rodilla. No se avanza. |  |
| `tajamar.accion.candado` | interfaz / mundo | paquete | Probar el candado  {barra} |  |
| `tajamar.candado_no_abre` | otro personaje | paquete | No abre. |  |
| `fondo.mapa.monte` | otro personaje | paquete | Monte |  |
| `tajamar.mapa.nombre` | interfaz / mundo | paquete | Tajamar |  |
| `fondo.irma.nombre` | interfaz / mundo | paquete | Doña Irma |  |
| `facon.accion.abrir_caja` | interfaz / mundo | paquete | Abrir la caja con el facón |  |
| `facon.caja_abierta` | otro personaje | paquete | Un tajo y la cinta se abrió. Mi viejo abría así las cajas de repuestos, sin mirar. |  |
| `facon.sergio_guarda_eso` | otro personaje | paquete | Guardá eso, ¿querés? |  |
| `cosas.mochila.accion` | interfaz / mundo | paquete | Abrir la mochila |  |
| `cosas.mochila.cerrar` | otro personaje | paquete | Cerrar la mochila |  |
| `cosas.mochila.cerrada` | otro personaje | paquete | La dejo cerrada. | CORREGIDA: decía «Ahora no.». |
| `cosas.celular_cami.nombre` | interfaz / mundo | paquete | celular rojo |  |
| `cosas.celular_cami.pantalla` | otro personaje | paquete | Alarma 22:50 |  |
| `cosas.pala.nombre` | interfaz / mundo | paquete | pala |  |
| `cosas.baul.abrir` | otro personaje | paquete | Abrir el baúl |  |
| `cosas.baul.cerrar` | otro personaje | paquete | Cerrar el baúl |  |
| `cosas.baul.guardar_pala` | otro personaje | paquete | Guardar la pala |  |
| `cosas.auto.subir` | otro personaje | paquete | Subir al auto |  |
| `cosas.auto.turno` | otro personaje | paquete | Todavía es mi turno. |  |
| `cosas.auto.falta_cerrar` | otro personaje | paquete | Primero, la lista de cierre. |  |
| `cosas.auto.tajeado` | otro personaje | paquete | Así no llega ni a la banquina. | No dice quién. |