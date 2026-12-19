extends "res://pruebas/arnes.gd"
## La bandeja del Nokio (bandeja.gd): mensajes con id estable, el teléfono apagado al empezar, nada leído
## sin abrirlo, respuestas tachadas, la fila de Cami que no abre hasta que un día la presenta, el corte del
## hilo en el SMS del 6/11, borrar con confirmación, y las llamadas al Nokio y al fijo (llamadas.gd).
## Los mensajes de la campaña los agrega cada día: esta prueba trae su propia tabla (MUESTRA) y sus textos,
## que también usan prueba_nokio, prueba_celular y las capturas, y no depende de lo que el guion ya tenga.
const Lector = preload("res://lectura.gd")
## [id, día, minutos, remitente, clave, respuestas, carpeta, fecha a la vista]
const MUESTRA := [
	["p_buscaron", -1, -1, "aviso", "sms.p_buscaron", [], "", "13/11 21:40"],
	["p_casilla", -1, -1, "casilla", "sms.p_casilla", [], "", "09/11 20:02"],
	["p_domingo", -1, -1, "mama", "sms.p_domingo", [], "", "12/11 18:15"],
	["p_lunes", -1, -1, "mama", "sms.p_lunes", [], "", "13/11 21:35"],
	[
		"p_martes",
		0,
		1324,
		"mama",
		"sms.p_martes",
		[["sms.p_r_medias", "medias", false], ["sms.p_r_mentira", "mentira", false]],
		""
	],
	[
		"p_viernes",
		3,
		1101,
		"mama",
		"sms.p_viernes",
		[["sms.p_r_no_fui", "mintio", false], ["sms.p_r_hijo", "hijo", false], ["sms.p_r_fui", "", true]],
		""
	],
	["p_ultimo", 4, 1300, "mama", "sms.p_ultimo", [], "final"],
]
const LLAMADAS := [
	["p_mama", "", -1.0, "mama", "nokio"],
	["p_fijo", "", -1.0, "", "fijo"],
	["p_sergio", "mar_caja", 5.0, "sergio", "nokio"],
]
## Textos de la muestra. Los de la red, la madre y Nico van sin tildes, como en el guion.
const TEXTOS := {
	"sms.p_buscaron":
	"Te buscaron mientras tu linea estaba apagada:\n011 4555-0162   7 llamadas   ult. 13/11 21:35\n011 15 5555-0139   5 llamadas   ult. 10/11 03:40",
	"sms.p_casilla": "Tenes 1 mensaje de voz nuevo. Para escucharlo llama al *555.",
	"sms.p_domingo":
	"Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo.",
	"sms.p_lunes":
	"Te llame cuatro veces hoy. Empezas mañana no? Avisame como te fue. Abrigate que alla refresca de noche.",
	"sms.p_martes": "No me atendes. Decime al menos si te fuiste por la plata o por lo de Cami. Mamá",
	"sms.p_r_medias": "Por lo de Cami. No quiero hablar.",
	"sms.p_r_mentira": "Por la plata. Con Cami quedamos bien.",
	"sms.p_viernes": "Seguis siendo mi hijo? Mamá",
	"sms.p_r_no_fui": "No fui yo, ma.",
	"sms.p_r_hijo": "Soy tu hijo.",
	"sms.p_r_fui": "Fui yo.",
	"sms.p_ultimo": "Nicolas.",
	"hilo.fin": "Fin de los mensajes.",
	"hilo.casilla_prompt": "Llamar *555",
	"hilo.casilla_cabeza":
	"Casilla de mensajes.\nTiene un mensaje nuevo.\nRecibido el nueve de noviembre a las veinte y un minutos.",
	"hilo.casilla_fin": "Fin del mensaje. Para borrarlo, marque siete. Para guardarlo, marque nueve.",
	"hilo.borrador_cabeza": "Para: Cami\nGuardado 09/11/06  21:52",
	"hilo.borrador": "Cami perdoname. Yo no q",
	"hilo.borrador_sigue": "Cami perdoname. Yo no quise",
}
## Un tramo del hilo del guion (docs/diseno/CINCO-DIAS.md §9), tal cual: los mensajes más largos, los que
## llegan partidos y el del 6/11, que es el corte.
const HILO := """Sábado 28/10

Cami  11:02
Me llevé lo que pude. Quedó una caja con libros y la ropa de invierno. La llave te la dejo en el taller, arriba del banco. No me llames hoy, por favor.

Yo  11:05
Cami no hagas esto. Hablemos. Voy para alla ahora

Yo  14:20
Perdoname por lo de anoche. No soy asi, vos me conoces. Estaba sacado. No va a pasar mas te lo juro por mi vieja

Cami  14:48
Ya me lo juraste en agosto. No es solo por anoche. Me voy, Nico. Ya está.

Lunes 30/10

Yo  09:15
Buen dia. Te llevo al laburo como siempre? Estoy abajo de lo de tu vieja

Cami  09:22
No me esperes en la puerta. Ahora no, Nico. Dame tiempo.

Yo  09:23
Ahora no. Y cuando

Viernes 3/11

Cami  13:10
Nico: no me escribas más al trabajo ni vayas a lo de mi mamá. Julián te vio en la esquina. Si seguís hago la denuncia. Te lo digo en serio.

Yo  13:12
Denunciame. A ver que les decis. Que te quise demasiado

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

Jueves 9/11

Cami  19:52
Estoy abajo.

Cami  19:55
Nico, estoy abajo. Bajame la caja.

Cami  19:58
No me hagas subir."""
const CASILLA := """Nico. Estoy abajo, me estoy mojando. Bajame la caja y me voy.

[el portero eléctrico]

No. No voy a subir.

[el portero eléctrico]

Me dijiste que ibas a estar bien.

[lluvia]

…Bueno. Subo. Pero dejá la puerta abierta.

[la chicharra de la puerta]

Dejá la puerta abier"""
var respondidas := []
var eventos := []
var sonaron := []


## Deja la muestra puesta en un juego ya armado: sus textos y las dos tablas. Las pruebas pisan con la
## muestra lo que el guion ya tenga escrito (cuentan sus mensajes); las capturas, con «pisar» en falso,
## muestran el hilo del guion cuando existe.
static func sembrar(juego, pisar := true):
	Copy.t("movi.marca")
	var todos := TEXTOS.duplicate()
	todos["hilo.cami"] = HILO
	todos["hilo.casilla"] = CASILLA
	for clave in todos:
		if pisar or not Copy.textos.has(clave):
			Copy.textos[clave] = todos[clave]
	juego.desvio.bandeja.tabla = MUESTRA
	juego.desvio.llamadas.tabla = LLAMADAS


## Borra lo que la bandeja guardó en la partida, para probar otro jugador sin recargar el mundo.
static func limpiar(juego, prendido := true):
	var datos: Dictionary = juego.desvio.datos
	for clave in [
		"sms",
		"sms_envio",
		"sms_espera",
		"cami_hilo",
		"cami_abre",
		"cami_casilla",
		"vie_casilla",
		"llamadas",
		"llamadas_hora",
		"nokio_cursor",
		"nokio_agenda",
		"nokio_luz",
		"decisiones"
	]:
		datos.erase(clave)
	datos.nokio_prendido = prendido
	juego.desvio.llamadas.reponer(datos)
	if juego.lectura != "":
		juego.cerrar()
	juego.hud.aviso("")


func clic(donde: Vector2):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = donde
	e.global_position = donde
	j._input(e)


func suelta(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = false
	j._input(e)


## Todo lo que entró a la cola pasa a la bandeja, un timbre por vez.
func entrar_todo():
	for n in 20:
		if b().pendientes_de_entrar().is_empty():
			return
		tiempo(1.25)


func b():
	return d.bandeja


func probar():
	await escena()
	await campana(j)
	sembrar(j)
	var c = j.celular
	var ll = d.llamadas
	b().respondida.connect(func(id, valor): respondidas.append([id, valor]))
	b().cami.connect(func(evento): eventos.append(evento))
	ll.suena.connect(func(id): sonaron.append(id))

	# 1. Arranca apagado: nada en la bandeja salvo la fila de Cami, y nada entra aunque el día lo pida.
	ver(not c.prendido() and b().visibles() == [b().CAMI], "arranca apagado y con la bandeja vacía")
	ver(b().sin_leer() == 0 and b().estado("p_lunes") == "", "lo que la red guardó todavía no entró")
	ver(not b().llegar("p_martes") and b().estado("p_martes") == "", "con el teléfono apagado no entra nada")
	ver(b().pendientes_de_entrar() == ["p_martes"], "y queda esperando")
	tiempo(4.0)
	ver(b().estado("p_martes") == "", "apagado no entra aunque pase el tiempo")
	ver(not ll.llamar("p_mama") and ll.sonando == "", "apagado tampoco suena una llamada")
	d.datos.sms_espera.clear()

	# 2. La tecla del celular lo muestra apagado. Prenderlo hace entrar lo acumulado, un timbre cada 1,2 s.
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.abierto and c.modo == "apagado", "la tecla muestra la pantalla negra")
	ver(c.tecla == Copy.t("movi.prender"), "con un solo prompt: prender")
	var antes: int = j.sonido.cuerpos.count("nokio_tono")
	tecla(KEY_E)
	ver(c.prendido() and c.modo == "encendiendo" and d.datos.nokio_prendio == "solo", "se prende y busca red")
	c._process(c.ARRANQUE + .1)
	ver(c.modo == "reposo", "y queda en reposo")
	ver(b().pendientes_de_entrar().size() == 4, "lo acumulado queda en la cola: %s" % [b().pendientes_de_entrar()])
	tiempo(.2)
	ver(b().sin_leer() == 1 and b().estado("p_buscaron") == "nuevo", "entra el primero enseguida")
	tiempo(1.0)
	ver(b().sin_leer() == 1, "el segundo espera su timbre")
	tiempo(.4)
	ver(b().sin_leer() == 2, "y entra a los 1,2 s")
	entrar_todo()
	ver(b().sin_leer() == 4 and b().pendientes_de_entrar().is_empty(), "entran los cuatro")
	ver(j.sonido.cuerpos.count("nokio_tono") - antes == 4, "un timbre por mensaje")
	ver(d.leer().datos.get("nokio_prendido", false), "queda guardado que está prendido")

	# 3. Nada se lee solo: abrir el aparato, mirar la bandeja o cerrarlo no marca ningún mensaje.
	ver(c.modo == "reposo", "no salta al último mensaje")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.modo == "inicio" and c.lineas.size() == 5, "la bandeja lista los cuatro y la fila de Cami")
	ver(c.lineas[0][1] == "p_lunes" and c.lineas[4][1] == b().CAMI, "lo más nuevo arriba y Cami al final")
	ver(c._filas[0][1] == "sobre" and c._filas[4] == [Copy.t("movi.cami_fila"), "sobre"], "todo con el sobre cerrado")
	tecla(KEY_C)
	tecla(KEY_C)
	ver(c.abierto and c.modo == "reposo" and b().sin_leer() == 4, "cerrar y volver a abrir no lee nada")
	tecla(KEY_E)
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.modo == "leer" and c.actual == "p_lunes" and b().estado("p_lunes") == "leido", "abrirlo sí lo lee")
	ver(b().sin_leer() == 3, "y sólo ese")
	ver(c.tecla == "", "un mensaje sin respuestas deja vacía la tecla izquierda")
	tecla(KEY_E)
	ver(c.modo == "leer", "y esa tecla no hace nada")
	j.cerrar()

	# 4. Ids estables: insertar una fila en la tabla no corre el estado de las demás.
	ver(b().llegar("p_martes"), "prendido y con señal, el mensaje del día entra")
	b().marcar("p_domingo", "borrado")
	var foto := {}
	for f in MUESTRA:
		foto[f[0]] = b().estado(f[0])
	var con_nueva: Array = MUESTRA.duplicate()
	con_nueva.insert(1, ["p_nuevo", -1, -1, "mama", "sms.p_lunes", [], "", "11/11 10:00"])
	con_nueva.insert(5, ["p_otro", 1, 1092, "mama", "sms.p_lunes", [], ""])
	b().tabla = con_nueva
	for f in MUESTRA:
		ver(b().estado(f[0]) == foto[f[0]], "insertar no corre el estado de " + f[0])
	ver(b().estado("p_nuevo") == "" and b().estado("p_otro") == "", "las filas nuevas todavía no llegaron")
	ver("p_domingo" not in b().visibles() and "p_nuevo" not in b().visibles(), "ni lo borrado ni lo que no llegó")
	ver(b().visibles()[0] == "p_martes", "el del martes queda arriba de los que ya estaban")
	b().tabla = MUESTRA

	# 5. Responder: se guarda una sola vez, le avisa al día, y una tachada no se puede elegir.
	ver(not b().responder("p_lunes", 0), "un mensaje sin respuestas no se contesta")
	ver(b().responder("p_martes", 1), "la respuesta queda enviada")
	ver(respondidas == [["p_martes", "mentira"]], "y el día se entera: %s" % [respondidas])
	ver(d.datos.sms_envio.p_martes == [1, 0, int(h.minutos)], "con la opción, el día y la hora")
	ver(not b().responder("p_martes", 0) and b().respondido("p_martes") == 1, "no se contesta dos veces")
	ver(b().enviados().size() == 1 and b().enviados()[0][1] == Copy.t("sms.p_r_mentira"), "queda en Enviados")
	ver(b().llegar("p_viernes"), "entra el del viernes")
	ver(not b().responder("p_viernes", 2) and b().respondido("p_viernes") < 0, "«Fui yo.» no se puede mandar")
	ver(b().respuestas("p_viernes")[2][2], "y figura como tachada")
	c.presentar("p_viernes", "leer")
	ver(c.modo == "leer" and c.tecla == Copy.t("movi.responder"), "el que tiene respuestas ofrece responder")
	tecla(KEY_E)
	ver(c.modo == "responder" and c.lineas.size() == 3 and c.seleccion == 0, "las tres respuestas, de a una")
	ver(c._etiquetas()[0] == Copy.t("movi.enviar"), "la que se puede mandar ofrece Enviar")
	tecla(KEY_DOWN)
	tecla(KEY_DOWN)
	ver(c.seleccion == 2 and c.lineas[2][2], "la tachada se ve como las demás (%d)" % c.seleccion)
	ver(c._etiquetas()[0] == "", "y su tecla izquierda queda vacía")
	tecla(KEY_E)
	ver(c.modo == "responder" and b().respondido("p_viernes") < 0, "con la tecla no se manda la tachada")
	# La tecla de función izquierda del aparato, con un clic.
	var aceptar: Array = c.nokio.FUNCIONES[0]
	var medio: Vector2 = Vector2(aceptar[1] + aceptar[3] * .5, aceptar[2] + aceptar[4] * .5) * c.nokio.escala
	clic(c.nokio.get_global_transform_with_canvas() * medio)
	ver(c.nokio._hundidas.has("izq"), "el clic cae en la tecla izquierda")
	ver(c.modo == "responder" and b().respondido("p_viernes") < 0, "con un clic tampoco")
	tecla(KEY_UP)
	ver(c.seleccion == 1, "arriba vuelve a la anterior (%d)" % c.seleccion)
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.enviado") and b().respondido("p_viernes") == 1, "la otra sí")
	ver(respondidas.back() == ["p_viernes", "hijo"], "y llega con su valor")
	j.cerrar()

	# 6. El que no contesta: la decisión vence en su omisión al cerrar el día.
	limpiar(j)
	b().llegar("p_martes")
	d.conciencia.vencer(0)
	ver(d.decision("madre") == "ignoro" and b().respondido("p_martes") < 0, "no contestar vence como ignorar")

	# 7. Sin señal no entra nada; al volver, entra lo que esperaba.
	limpiar(j)
	j.nico.global_position = Vector3(-10, 0, 40)
	ver(c.senal() == 0, "en el fondo no hay señal")
	ver(not b().llegar("p_martes") and b().pendientes_de_entrar() == ["p_martes"], "sin señal queda esperando")
	ver(not ll.llamar("p_mama"), "y no entra una llamada")
	# Sólo el reloj de las llamadas: el mundo todavía no tiene piso en el fondo y devolvería a Nico.
	for n in 90:
		ll.avanzar(DT)
	ver(b().estado("p_martes") == "", "sigue sin entrar")
	j.nico.global_position = Vector3(60, 0, 70)
	ver(c.senal() == 4, "en el pueblo hay cuatro rayitas")
	for n in 45:
		ll.avanzar(DT)
	ver(b().estado("p_martes") == "nuevo", "con señal entra")
	j.nico.global_position = Vector3(0.5, 0, 2.5)
	ver(c.senal() == 2, "en la estación, dos")

	# 8. La fila de Cami no abre hasta que un día la presenta: antes, Nico guarda el teléfono.
	limpiar(j)
	c.abrir()
	c._cambiar("inicio")
	c._elegir_fila(b().CAMI)
	ver(c.lineas[c.seleccion][1] == b().CAMI, "la fila de Cami está en la bandeja")
	tecla(KEY_E)
	ver(not c.abierto and j.lectura == "", "aceptar sobre ella guarda el teléfono")
	ver(j.hud.texto.text == Copy.t("nico.ahora_no"), "con la frase de Nico: " + j.hud.texto.text)
	ver(b().cami_estado() == "cerrados" and not b().cami_abre(), "y los mensajes siguen cerrados")
	ver(not j.hud.lector.abierta and eventos.is_empty(), "la hoja no se abrió")
	j.hud.aviso("")
	c.presentar(b().CAMI, "opciones")
	ver(c.abierto and c.modo == "opciones" and b().cami_abre(), "presentar() deja el submenú abierto")
	ver(c.lineas.size() == 3 and c.lineas[0][0] == Copy.t("movi.cami_abrir"), "Abrir, Borrar todos y Atrás")
	ver(c.lineas[1][0] == Copy.t("movi.cami_borrar") and c.lineas[2][0] == Copy.t("movi.cami_atras"), "en ese orden")

	# 9. La hoja de lectura: salir antes del SMS del 6/11 deja «cerrados»; pasarlo deja «abrio».
	tecla(KEY_E)
	var hoja = j.hud.lector
	ver(hoja.abierta and hoja.como == "hilo" and j.lectura == "sms" and not c.visible, "Abrir pasa a la hoja")
	ver(not hoja.paso(b().hilo.corte) and hoja.progreso() < .5, "al abrir todavía no pasó el 6/11")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(hoja.desplazamiento > 0.0 and not hoja.paso(b().hilo.corte), "leer un poco no alcanza")
	# Un toque de Atrás no saca: hay que mantenerla.
	tecla(KEY_LEFT)
	hoja.avanzar(.3)
	suelta(KEY_LEFT)
	hoja.avanzar(.5)
	ver(hoja.abierta, "un toque de Atrás no cierra la hoja")
	tecla(KEY_LEFT)
	hoja.avanzar(Lector.SOSTEN + .1)
	ver(not hoja.abierta and c.abierto and c.modo == "opciones", "mantenerla vuelve al submenú")
	ver(b().cami_estado() == "cerrados" and d.decision("mensajes_cami") == "", "asomarse no es leer")
	ver("salio" in eventos and "abrio" not in eventos, "el día se entera de que salió")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.desplazamiento == 0.0, "se vuelve a abrir desde el principio")
	for n in 60:
		if hoja.paso(b().hilo.corte):
			break
		tecla(KEY_E)
	ver(hoja.paso(b().hilo.corte), "pasó el SMS del 6/11")
	ver(b().cami_estado() == "abrio" and d.decision("mensajes_cami") == "abrio", "ahí cuenta como abierto")
	ver(eventos.count("abrio") == 1, "y avisa una sola vez")
	tecla(KEY_LEFT)
	hoja.avanzar(Lector.SOSTEN + .1)
	ver(not hoja.abierta and b().cami_estado() == "abrio", "salir después vale igual")
	ver(d.leer().datos.decisiones.get("mensajes_cami", "") == "abrio", "y queda guardado")
	j.cerrar()

	# 10. Borrar pide confirmación con la cuenta de los dos. Atrás no borra.
	limpiar(j)
	eventos.clear()
	c.presentar(b().CAMI, "opciones")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "confirmar" and b().cami_visible(), "Borrar todos pregunta antes")
	var pregunta: String = Copy.t(
		"movi.cami_confirmar", {"recibidos": b().hilo.recibidos, "enviados": b().hilo.enviados}
	)
	ver("10 recibidos y 17 enviados" in pregunta, "con la cuenta de los dos: " + pregunta)
	tecla(KEY_LEFT)
	ver(c.modo == "opciones" and c.seleccion == 1 and b().cami_estado() == "cerrados", "Atrás no borra nada")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(b().cami_estado() == "borro" and d.decision("mensajes_cami") == "borro", "confirmar los borra")
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.cami_borrados"), "y el aparato lo dice")
	ver(b().CAMI not in b().visibles() and eventos == ["borro"], "la fila ya no está")
	tecla(KEY_LEFT)
	ver(c.modo == "inicio" and c.lineas.is_empty(), "queda la bandeja vacía")
	j.cerrar()

	# 11. El que no abre nunca el celular: nada se lee y los mensajes quedan cerrados.
	limpiar(j)
	for id in ["p_martes", "p_viernes"]:
		b().llegar(id)
	tiempo(3.0)
	ver(b().sin_leer() == 2 and b().cami_estado() == "cerrados", "sin abrir el celular no se lee nada")
	ver(j.hud.texto.text == Copy.t("movi.avisar", {"nombre": Copy.t("movi.mama")}), "el aviso dice de quién es")
	d.conciencia.vencer(3)
	ver(d.decision("mensajes_cami") == "cerrados", "y el viernes vence como cerrados")
	j.hud.aviso("")

	# 12. Llamadas: suena, se pierde, vuelve a sonar, se atiende. Al Nokio y al fijo.
	limpiar(j)
	ver(ll.llamar("p_mama") and ll.sonando == "p_mama" and ll.sonando_en() == "nokio", "llama la madre")
	ver(sonaron == ["p_mama"], "y el día se entera")
	ver(Copy.t("movi.mama") in j.hud.texto.text, "el aviso dice quién llama: " + j.hud.texto.text)
	ver(not ll.llamar("p_fijo"), "con una sonando no entra otra")
	tiempo(ll.TIMBRE.nokio + .5)
	ver(ll.sonando == "" and ll.estado("p_mama") == "perdida", "veinte segundos sin atender: perdida")
	ver(ll.perdidas().size() == 1 and ll.perdidas()[0][1] == "mama", "queda en Perdidas")
	ver(not ll.llamar("p_mama"), "una perdida no vuelve a sonar sola")
	ver(ll.llamar("p_mama", true), "salvo que el día insista")
	tecla(KEY_C)
	ver(ll.sonando == "" and ll.estado("p_mama") == "atendida" and not c.abierto, "la tecla del celular atiende")
	ver(ll.callado(), "y el ambiente baja")
	ll.colgar()
	ver(not ll.callado() and not ll.llamar("p_mama", true), "al cortar vuelve; una atendida no suena más")
	ver(ll.perdidas().is_empty(), "y ya no figura como perdida")
	ver(ll.llamar("p_fijo") and ll.sonando_en() == "fijo", "suena el fijo")
	ver(not ll.atender("nokio") and ll.sonando == "p_fijo", "el fijo no se atiende con el celular")
	ver(ll.atender("fijo") and ll.estado("p_fijo") == "atendida", "se atiende desde su zona")
	ll.colgar()
	# La que tiene hora suena sola en su tramo.
	limpiar(j)
	momento(j, "atardecer")
	sonaron.clear()
	tiempo(4.0)
	ver(ll.sonando == "", "antes de su hora no suena")
	tiempo(2.0)
	ver(ll.sonando == "p_sergio" and sonaron == ["p_sergio"], "a los cinco segundos del tramo suena")
	momento(j, "noche")
	tiempo(.2)
	ver(ll.sonando == "" and ll.estado("p_sergio") == "perdida", "si cambia el tramo, se pierde")
	limpiar(j)

	# 13. Una charla que abre el director con una respuesta tachada llega tachada a la pantalla.
	momento(j, PRIMERO)
	d.hablar("p_tachada", "nico", "…", ["Uno.", "Dos.", "Tres."], [0])
	ver(j.ui.modo == "dialogo" and j.ui.tachadas == [0] and j.ui.seleccion == 1, "la tachada del director se ve")
	tecla(KEY_1)
	ver(j.ui.modo == "dialogo", "y no se elige con su número")
	j.ui.seleccion = 0
	tecla(KEY_E)
	ver(j.ui.modo == "dialogo", "ni con la tecla de usar")
	tecla(KEY_3)
	ver(j.ui.modo == "", "las otras sí")
	d.hablar("p_comun", "nico", "…", ["Uno.", "Dos."])
	ver(j.ui.tachadas.is_empty() and j.ui.seleccion == 0, "la charla siguiente no hereda la tachada")
	resp(0)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("BANDEJA | errores=", fallos)
	quit(1 if fallos else 0)
