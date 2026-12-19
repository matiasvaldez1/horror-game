extends "res://pruebas/arnes.gd"
## El Nokio como lo usa quien juega, con las teclas del juego y con el mouse sobre las del aparato: apagado
## al empezar, prenderlo, el reposo, leer por pantallas sin que nada se marque solo, los números del aviso
## de la red, la casilla que contesta «Ahora no», responder (y la respuesta tachada), la agenda, llamar a
## cada uno según el día, una llamada que entra con el aparato en la mano, la señal por lugar y el celular
## en la persecución (se abre y alumbra). Lo que se ve en el cristal se compara con la pantalla del kit
## (nokio_pantallas.gd) dibujada aparte con los datos que tiene que mostrar.
## Los mensajes son los de la muestra de prueba_bandeja: los de la campaña los trae cada día.
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
const Lcd = preload("res://nokio_lcd.gd")
const Pant = preload("res://nokio_pantallas.gd")
const Fuente = preload("res://nokio_fuente.gd")
var cerradas := 0
## Un cristal suelto donde se dibuja lo que se espera ver.
var patron: Control


## Va del reposo a una opción del menú y la abre.
func menu(id: String):
	var c = j.celular
	if c.modo == "reposo":
		tecla(KEY_E)
	# Con mensajes sin leer, el reposo lleva derecho a la bandeja: de ahí se vuelve al menú.
	if c.modo == "inicio":
		tecla(KEY_LEFT)
	ver(c.modo == "menu", "en el menú para ir a " + id)
	for n in c.lineas.size():
		if c.lineas[c.seleccion][1] == id:
			break
		tecla(KEY_DOWN)
	ver(c.lineas[c.seleccion][1] == id, "el menú tiene " + id)
	tecla(KEY_E)


func fila(id: String):
	var c = j.celular
	for n in c.lineas.size():
		if str(c.lineas[c.seleccion][1]) == id:
			return
		tecla(KEY_DOWN)
	ver(false, "no está la fila " + id)


## El cristal del teléfono muestra lo mismo que el patrón.
func igual(texto: String):
	j.celular.pintar()
	ver(j.celular.nokio.lcd.puntos == patron.puntos, texto)


## El renglón de abajo del cristal dice esas dos etiquetas, enteras: ninguna quedó abreviada sola.
func teclas_son(izquierda: String, derecha: String, texto: String):
	var c = j.celular
	c.pintar()
	patron.limpiar()
	var escritas: PackedStringArray = patron.teclas(izquierda, derecha)
	ver(escritas[0] == izquierda and escritas[1] == derecha, "%s: entran sin abreviar (%s)" % [texto, escritas])
	var desde: int = Lcd.Y_TECLAS * Lcd.ANCHO
	ver(c.nokio.lcd.puntos.slice(desde) == patron.puntos.slice(desde), texto)


## Lo que el aparato escribe en las teclas no lo tiene que abreviar el cristal.
func entran(texto: String):
	var par: Array = j.celular._etiquetas()
	patron.limpiar()
	var escritas: PackedStringArray = patron.teclas(par[0], par[1])
	ver(escritas[0] == par[0] and escritas[1] == par[1], "%s: «%s» y «%s» entran enteras" % [texto, par[0], par[1]])


## Un clic del mouse en el medio de una tecla del aparato.
func clic_en(id: String):
	var n = j.celular.nokio
	var medio := Vector2.ZERO
	for f in n.FUNCIONES:
		if f[0] == id:
			medio = Vector2(f[1] + f[3] * .5, f[2] + f[4] * .5)
	var lados := {"arriba": Vector2.UP, "abajo": Vector2.DOWN, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}
	if lados.has(id):
		medio = n.NAVEGAR.get_center() + lados[id] * 12.
	for i in n.NUMEROS.size():
		if n.NUMEROS[i][0] == id:
			medio = n._centro_numero(i)
	ver(n.tecla_en(medio * n.escala) == id, "la tecla %s está donde se la busca" % id)
	clic_a(j.celular.en_pantalla(medio * n.escala))


func clic_a(donde: Vector2, boton := MOUSE_BUTTON_LEFT):
	var e := InputEventMouseButton.new()
	e.button_index = boton
	e.pressed = true
	e.position = donde
	e.global_position = donde
	j._input(e)


func probar():
	await escena()
	empezar(false)
	Muestra.sembrar(j)
	var c = j.celular
	var b = d.bandeja
	var ll = d.llamadas
	patron = Lcd.new()
	ll.tabla = Muestra.LLAMADAS + [["p_privado", "", -1.0, "", "nokio"]]
	c.cerrado.connect(func(): cerradas += 1)
	var atajo := Copy.t("ayuda.atajo.celular")

	# Apagado en la mochila: el atajo no enseña la tecla hasta que alguien lo trae o se prende.
	ver(not c.prendido() and atajo not in j.hud.atajo.text, "apagado, el atajo no nombra el celular")
	c.ensenar()
	ver(atajo in j.hud.atajo.text, "cuando el guion lo trae, sí: " + j.hud.atajo.text)
	d.datos.erase("nokio_atajo")
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.modo == "apagado" and c.abierto, "la tecla lo saca apagado")
	ver(c.nokio.visible and c.nokio.tapa == "azul", "con el cuerpo del kit, de tapa azul")
	c._process(.02)
	ver(not c.nokio.lcd.encendido and c.nokio.lcd.luz == 0.0, "el cristal sin corriente ni luz")
	ver(not c.foco_prendido(), "apagado no alumbra")
	ver(Copy.t("movi.apagado") in c.pie.text and Copy.t("movi.prender") in c.pie.text, "la ayuda dice que se prende")
	ver(c.pie.position.x >= c.donde.x + c.nokio.size.x, "y va al costado del aparato, no encima")
	for k in [KEY_UP, KEY_DOWN]:
		tecla(k)
	ver(c.modo == "apagado", "las flechas no hacen nada con la pantalla negra")
	ver(c.nokio._hundidas.has("abajo"), "pero la tecla se hunde igual")
	tecla(KEY_LEFT)
	ver(not c.abierto and j.lectura == "" and cerradas == 1, "Atrás lo guarda")
	tecla(KEY_C)
	tecla(KEY_E)
	ver(c.prendido() and c.modo == "encendiendo" and d.datos.nokio_prendio == "solo", "prenderlo lo hace buscar red")
	ver(c.nokio._hundidas.has("izq"), "con la tecla izquierda del aparato")
	var pintadas := 0
	for n in 60:
		c._process(DT)
		if c._pendiente:
			pintadas += 1
			c.pintar()
	ver(c.modo == "reposo" and pintadas <= 6, "la antena suma rayitas y queda en reposo (%d dibujos)" % pintadas)
	ver(c.nokio.lcd.encendido and c.nokio.lcd.luz > .9, "con el cristal prendido y la luz de fondo")
	ver(atajo in j.hud.atajo.text or j.hud.conoce("celular", 1), "prendido, el atajo ya lo puede nombrar")
	ver(c.foco_prendido(), "la pantalla prendida cuenta como luz de Nico")
	ver(not c.luz.visible, "de día no prende ninguna luz en el mundo")

	# El reposo: operador, hora, fecha, señal y carga; a la derecha dice Contactos, en su forma corta.
	var reposo := {
		"operador": Copy.t("movi.operador"),
		"hora": j.hud.reloj.text,
		"fecha": "mar 14/11",
		"senal": 2,
		"bateria": 4,
		"marcas": [],
		"izquierda": Copy.t("movi.menu"),
		"derecha": Copy.t("movi.agenda_corta"),
	}
	Pant.reposo(patron, reposo)
	igual("el reposo, como lo dibuja el kit")
	teclas_son(Copy.t("movi.menu"), Copy.t("movi.agenda_corta"), "Menú y Contactos, en su forma corta del guion")
	ver(c._etiquetas()[1] != Copy.t("movi.agenda"), "«Contactos» entera no entra al lado de «Menú»")
	for n in 8:
		tiempo(1.25)
	ver(b.sin_leer() == 4, "entran los cuatro acumulados")
	reposo.marcas = ["sobre"]
	reposo.izquierda = Copy.t("movi.leer")
	reposo.derecha = Copy.t("movi.agenda")
	Pant.reposo(patron, reposo)
	igual("con mensajes sin leer aparece el sobrecito y la tecla izquierda pasa a decir Leer")
	teclas_son(Copy.t("movi.leer"), Copy.t("movi.agenda"), "al lado de «Leer», «Contactos» entra entera")
	ver(c.mensajes().size() == 4 and c.mensajes()[0][0] == "p_lunes", "mensajes() los lista, lo más nuevo arriba")
	ver(c.mensajes()[0][1] == Copy.t("movi.mama") and c.mensajes()[0][3] == Copy.t("sms.p_lunes"), "con quién y qué")

	# Quieto no se pinta: sólo cuando cambia algo. La luz de fondo se apaga sola y vuelve con una tecla.
	# El aparato se ve a través de una lámina que sólo se revela cuando algo pide dibujo.
	for n in 3:
		await process_frame
	ver(c.nokio.get_parent() == c.lamina and c.foto.texture == c.lamina.get_texture(), "el aparato vive en su lámina")
	ver(c.foto.position == c.donde - Vector2.ONE * c.AIRE * c.nokio.escala, "que se muestra donde va el cuerpo")
	ver(c.foto.size.x > c.nokio.size.x and c.foto.size.y < c.nokio.size.y, "y no dibuja lo que queda fuera de cuadro")
	var reveladas: int = c.laminas
	pintadas = 0
	for n in 240:
		c._process(DT)
		if c._pendiente:
			pintadas += 1
			c.pintar()
	await process_frame
	ver(pintadas == 0, "ocho segundos en reposo sin tocar nada: el cristal no se pinta (%d)" % pintadas)
	ver(c.laminas == reveladas, "ni se revela la lámina (%d)" % (c.laminas - reveladas))
	for n in 60:
		c._process(DT)
	ver(c.nokio.lcd.luz == 0.0, "a los nueve segundos la luz de fondo se apagó sola")
	await process_frame
	reveladas = c.laminas
	tecla(KEY_UP)
	c._process(.1)
	ver(c.nokio.lcd.luz == 1.0 and c.nokio._hundidas.has("arriba"), "cualquier tecla la prende y se hunde")
	await process_frame
	ver(c.laminas > reveladas, "y la lámina se revela")
	c._process(.2)
	ver(c.nokio._hundidas.is_empty(), "y la tecla vuelve a subir")

	# Las teclas del juego son las del aparato; un clic sobre una tecla hace lo mismo.
	tecla(KEY_E)
	ver(c.modo == "inicio" and c.nokio._hundidas.has("izq"), "usar es la tecla de función izquierda: Leer")
	ver(b.sin_leer() == 4, "que lleva a la bandeja sin abrir ni marcar nada")
	tecla(KEY_LEFT)
	ver(c.modo == "menu" and c.lineas[c.seleccion][1] == "inicio", "y de la bandeja se vuelve al menú")
	entran("menú")
	tecla(KEY_DOWN)
	ver(c.seleccion == 1 and c.nokio._hundidas.has("abajo"), "abajo es la de navegar")
	clic_en("arriba")
	ver(c.seleccion == 0 and c.nokio._hundidas.has("arriba"), "un clic en la tecla de navegar elige")
	tecla(KEY_BACKSPACE)
	ver(c.modo == "reposo" and c.nokio._hundidas.has("der"), "Retroceso es la de función derecha: Salir")
	clic_en("der")
	ver(c.modo == "agenda", "en reposo esa tecla abre los contactos, como dice")
	tecla(KEY_LEFT)
	ver(c.modo == "menu" and c.lineas[c.seleccion][1] == "agenda", "← vuelve al menú, parado en Contactos")
	ver(c.nokio._hundidas.has("izquierda"), "y hunde la flecha izquierda")
	clic_en("cortar")
	ver(c.modo == "reposo", "la tecla roja vuelve al reposo")
	tecla(KEY_DOWN)
	ver(c.modo == "agenda", "abajo, en reposo, también abre los contactos")
	clic_en("cortar")
	clic_en("llamar")
	ver(c.modo == "historial" and c.lineas.is_empty() and c.tecla == "", "la verde muestra las perdidas: ninguna")
	Pant.lista(
		patron, {"titulo": Copy.t("movi.historial"), "vacio": Copy.t("movi.vacio"), "derecha": Copy.t("movi.atras")}
	)
	igual("una lista vacía lo dice")
	clic_en("izq")
	ver(c.modo == "menu", "aceptar en una lista vacía vuelve")
	clic_en("1")
	ver(c.modo == "menu" and c.nokio._hundidas.has("1"), "un número se hunde y no hace nada")
	clic_a(c.en_pantalla(Vector2(-60, 200)))
	ver(not c.abierto, "un clic fuera del aparato lo guarda")
	tecla(KEY_C)
	ver(c.modo == "reposo", "al sacarlo de nuevo está en reposo")
	clic_a(c.en_pantalla(Vector2(240, 60)))
	ver(c.abierto and c.modo == "reposo", "un clic sobre el cuerpo, fuera de las teclas, no hace nada")
	clic_a(Vector2(600, 300), MOUSE_BUTTON_RIGHT)
	ver(not c.abierto, "el clic derecho vuelve: en reposo, lo guarda")
	tecla(KEY_C)

	# La bandeja: una fila por mensaje con su sobre, y la de Cami sin abrir.
	menu("inicio")
	ver(c.modo == "inicio" and c.lineas.size() == 5, "la bandeja")
	ver(c._filas[0] == [Copy.t("movi.mama"), "sobre", "13/11"], "cada fila con quién, el sobre cerrado y la fecha")
	ver(c._filas[4] == [Copy.t("movi.cami_fila"), "sobre"], "y «Cami (3)», sin abrir")
	var lista := {
		"titulo": Copy.t("movi.inicio"),
		"indice": "1-1",
		"filas": c._filas,
		"elegida": 0,
		"izquierda": Copy.t("movi.leer"),
		"derecha": Copy.t("movi.atras"),
	}
	Pant.lista(patron, lista)
	igual("la bandeja, como lo dibuja el kit")
	for n in 4:
		tecla(KEY_DOWN)
	ver(c.seleccion == 4, "abajo llega a la fila de Cami")
	c.pintar()
	ver(c.primera == 1, "y la lista se corre para que quede a la vista (%d)" % c.primera)
	tecla(KEY_DOWN)
	ver(c.seleccion == 0, "y da la vuelta")

	# Un SMS largo se lee por pantallas: la flecha de «sigue», y la fecha al final.
	fila("p_domingo")
	tecla(KEY_E)
	ver(c.modo == "leer" and b.estado("p_domingo") == "leido" and b.sin_leer() == 3, "leer marca sólo ese")
	ver(c.paginas == 2 and c.pagina == 0, "el de la madre ocupa dos pantallas (%d)" % c.paginas)
	var sms := {
		"de": Copy.t("movi.mama"),
		"texto": Copy.t("sms.p_domingo"),
		"fecha": "12/11 18:15",
		"pagina": 0,
		"derecha": Copy.t("movi.atras"),
	}
	ver(Pant.leer(patron, sms) == 2, "el kit lo parte igual")
	igual("la primera pantalla, con «1/2» y la flecha")
	ver(c.tecla == "" and c._etiquetas()[0] == "", "sin respuestas ni números, la tecla izquierda queda vacía")
	tecla(KEY_UP)
	ver(c.pagina == 0, "arriba, en la primera, no hace nada")
	tecla(KEY_DOWN)
	ver(c.pagina == 1, "abajo pasa a la segunda")
	sms.pagina = 1
	Pant.leer(patron, sms)
	igual("la segunda pantalla, con la fecha al final")
	tecla(KEY_DOWN)
	ver(c.pagina == 1, "y no se pasa del final")
	tecla(KEY_E)
	ver(c.modo == "leer", "la tecla vacía no hace nada")
	tecla(KEY_LEFT)
	ver(c.modo == "inicio" and c.lineas[c.seleccion][1] == "p_domingo", "Atrás vuelve a la bandeja, en su fila")
	ver(c._filas[c.seleccion][1] == "sobre_abierto", "con el sobre abierto")

	# El aviso de la red: números, y debajo de cada uno, en negativo, de quién es.
	fila("p_buscaron")
	tecla(KEY_E)
	ver(c.modo == "leer" and b.estado("p_buscaron") == "leido" and b.sin_leer() == 2, "el aviso de la red")
	var resueltos := []
	for renglon in c.cuerpo:
		if renglon[1] == "numero":
			resueltos.append(renglon[0])
		ver(Fuente.ancho(renglon[0], renglon[1] == "numero") <= Lcd.ANCHO - 2, "entra en el cristal: «%s»" % renglon[0])
	ver(
		(
			resueltos
			== [
				Copy.t("movi.usar_numero", {"nombre": Copy.t("movi.mama")}),
				Copy.t("movi.usar_numero", {"nombre": Copy.t("movi.julian")})
			]
		),
		"cada número con su dueño: %s" % [resueltos]
	)
	ver(c.paginas == ceili(c.cuerpo.size() / 4.0) and c.paginas >= 3, "se lee en %d pantallas" % c.paginas)
	for n in 30:
		tecla(KEY_DOWN)
	ver(c.pagina == c.paginas - 1, "un mensaje largo se pasa hasta el final (%d)" % c.pagina)
	for n in 30:
		tecla(KEY_UP)
	ver(c.pagina == 0, "y vuelve al principio")
	ver(c.tecla == Copy.t("movi.numeros"), "ofrece usar un número")
	teclas_son(Copy.t("movi.numeros_corta"), Copy.t("movi.atras"), "con su forma corta al lado de Atrás")
	tecla(KEY_E)
	ver(c.modo == "numeros" and c.lineas.size() == 2, "los dos números")
	ver(c._titulo() == Copy.t("movi.numeros") and c._filas[0] == [Copy.t("movi.mama"), "persona"], "por nombre")
	entran("usar número")
	j.hud.aviso("")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == "", "a la madre no la llama: guarda el teléfono sin decir nada")

	# La casilla: «Llamar *555» contesta la frase de Nico.
	tecla(KEY_C)
	menu("inicio")
	fila("p_casilla")
	tecla(KEY_E)
	ver(c.tecla == Copy.t("movi.llamar_casilla"), "el mensaje de la casilla ofrece llamar")
	teclas_son(Copy.t("movi.llamar"), Copy.t("movi.atras"), "en el cristal, «Llamar»")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == Copy.t("nico.ahora_no"), "y Nico guarda el teléfono: ahora no")
	ver(not j.hud.lector.abierta and b.cami_estado() == "cerrados", "sin escuchar nada")
	j.hud.aviso("")

	# Responder con las teclas, de a una respuesta por pantalla, y Enviados.
	b.llegar("p_martes")
	tecla(KEY_C)
	menu("inicio")
	ver(c.lineas[0][1] == "p_martes" and c._filas[0][1] == "sobre", "el nuevo, arriba y sin leer")
	ver(c._filas[0][2] == "22:04", "el de hoy muestra la hora")
	tecla(KEY_E)
	ver(c.tecla == Copy.t("movi.responder"), "ofrece responder")
	teclas_son(Copy.t("movi.responder_corta"), Copy.t("movi.atras"), "con su forma corta")
	tecla(KEY_E)
	ver(c.modo == "responder" and c.lineas.size() == 2, "dos respuestas")
	var respuesta := {
		"texto": Copy.t("sms.p_r_medias"),
		"opcion": 0,
		"opciones": 2,
		"modo": Copy.t("movi.modo_escribir"),
		"tachada": false,
		"cursor": c._cuadro % 2 == 0,
		"izquierda": Copy.t("movi.enviar"),
		"derecha": Copy.t("movi.atras"),
	}
	Pant.escribir(patron, respuesta)
	igual("la primera respuesta en el editor, con «1/2»")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.enviado"), "mensaje enviado")
	Pant.aviso(patron, {"texto": Copy.t("movi.enviado"), "icono": "listo", "derecha": Copy.t("movi.atras")})
	igual("con su cartel")
	ver(d.leer().datos.sms_envio.p_martes[0] == 1, "la respuesta queda guardada")
	tecla(KEY_LEFT)
	ver(c.modo == "salida" and c.lineas.size() == 2, "Enviados: la respuesta y la fila de Cami")
	ver(c._filas[0][1] == "sobre_enviado" and c._filas[1][0] == Copy.t("movi.cami_enviados"), "con su sobre")
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("sms.p_r_mentira"), "se puede releer lo enviado")
	var enviado := {
		"de": Copy.t("movi.mama"),
		"texto": Copy.t("sms.p_r_mentira"),
		"fecha": b.enviados()[0][2],
		"enviado": Copy.t("movi.enviado_el"),
		"pagina": 0,
		"derecha": Copy.t("movi.atras"),
	}
	Pant.leer(patron, enviado)
	igual("como un mensaje, con a quién y cuándo")
	tecla(KEY_LEFT)
	ver(c.modo == "salida", "y se vuelve a Enviados")
	fila(b.CAMI)
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == Copy.t("nico.ahora_no"), "la fila de Cami en Enviados tampoco abre")
	j.hud.aviso("")
	tecla(KEY_C)
	menu("inicio")
	tecla(KEY_E)
	ver(c.modo == "leer" and c.tecla == "", "ya contestado, no ofrece responder otra vez")
	j.cerrar()

	# La respuesta tachada se ve, con su raya, y no se puede mandar.
	b.llegar("p_viernes")
	c.presentar("p_viernes", "leer")
	tecla(KEY_E)
	ver(c.modo == "responder" and c.seleccion == 0, "empieza en una que se puede mandar")
	tecla(KEY_UP)
	ver(c.seleccion == 2 and c.lineas[2][2], "la tachada se alcanza con las flechas")
	respuesta = {
		"texto": Copy.t("sms.p_r_fui"),
		"opcion": 2,
		"opciones": 3,
		"modo": Copy.t("movi.modo_escribir"),
		"tachada": true,
		"izquierda": "",
		"derecha": Copy.t("movi.atras"),
	}
	Pant.escribir(patron, respuesta)
	igual("se lee, tachada y sin «Enviar»")
	var raya: int = c.nokio.lcd.contar(0, Lcd.Y_CUERPO + 5, Lcd.ANCHO, 1)
	ver(raya >= Fuente.ancho(Copy.t("sms.p_r_fui")), "la raya cruza todo el renglón (%d puntos)" % raya)
	tecla(KEY_E)
	clic_en("izq")
	ver(c.modo == "responder" and b.respondido("p_viernes") < 0, "ni la tecla ni el clic la mandan")
	j.cerrar()

	# La agenda y a quién se puede llamar.
	ver(c.contactos() == ["mama", "cami", "julian"], "la agenda del principio")
	c.agendar("sergio")
	c.agendar("sergio")
	ver(c.contactos() == ["mama", "cami", "julian", "sergio"], "Sergio entra cuando pide el número")
	tecla(KEY_C)
	menu("agenda")
	ver(c._filas[1] == [Copy.t("movi.cami"), "persona"], "cada contacto con su figurita")
	fila("cami")
	clic_en("llamar")
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.llamar_cami"), "Cami, con la tecla verde: la operadora")
	var marcando := {
		"quien": Copy.t("movi.llamando", {"nombre": Copy.t("movi.cami")}),
		"cuadro": c._cuadro,
		"senal": 2,
		"bateria": c.pilas(),
		"izquierda": "",
		"derecha": Copy.t("movi.cortar"),
	}
	Pant.llamada(patron, marcando)
	igual("primero se ve que está llamando")
	c._process(c.MARCA + .1)
	ver(c.paginas == 2, "y después lo que contesta, que se lee en dos pantallas")
	var operadora := {
		"de": Copy.t("movi.cami"),
		"texto": Copy.t("movi.llamar_cami"),
		"pagina": 0,
		"derecha": Copy.t("movi.atras"),
	}
	Pant.leer(patron, operadora)
	igual("con el nombre arriba y la flecha de «sigue»")
	tecla(KEY_DOWN)
	ver(c.pagina == 1, "abajo pasa a la segunda")
	tecla(KEY_LEFT)
	ver(c.modo == "agenda" and c.lineas[c.seleccion][1] == "cami", "Atrás vuelve a la agenda, en su fila")
	fila("sergio")
	tecla(KEY_E)
	ver(c.aviso == Copy.t("movi.llamar_sergio"), "Sergio: el contestador")
	tecla(KEY_LEFT)
	ver(c.modo == "agenda", "cortar mientras llama vuelve a la agenda")
	fila("julian")
	j.hud.aviso("")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == "", "Julián, el martes: cierra sin marcar y sin texto")
	momento(j, "visita")
	c.llamar("julian")
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.llamar_julian"), "Julián, el viernes: apagado")
	d.ir("sab_turno", true)
	c.llamar("julian")
	ver(c.aviso == Copy.t("movi.llamar_julian") and not d.datos.has("sab_llamo_julian"), "el sábado temprano, igual")
	d.ir("sab_estacion", true)
	j.sin_congelar = true
	c.presentar("", "inicio")
	c.llamar("julian")
	ver(d.datos.get("sab_llamo_julian", false), "el sábado después del fijo, suena en el mundo")
	ver(c.aviso == Copy.t("movi.llamando", {"nombre": Copy.t("movi.julian")}), "y el aparato dice que llama")
	c._process(c.MARCA * 3.)
	ver(c._marcando > 0.0, "y sigue llamando hasta que se corta")
	tecla(KEY_BACKSPACE)
	ver(c.modo == "inicio", "con la tecla de cortar")

	# En la persecución el mundo no se detiene: el Nokio se abre igual y su pantalla es luz.
	j.adentro = false
	c._process(.02)
	ver(c.abierto and c.foco_prendido(), "abierto con el mundo andando, es una luz")
	ver(c.luz.visible and c.luz.spot_range < 5.0 and not c.luz.shadow_enabled, "de noche y afuera alumbra apenas")
	# El cuerpo mira la luz del lugar dos veces por segundo.
	for n in 3:
		c._process(.2)
	ver(is_equal_approx(c.nokio.ambiente, c.luz_del_lugar()) and c.nokio.ambiente < .2, "el aparato se ve a oscuras")
	c.nokio.lcd.fijar_luz(1.0, 5.0)
	c._process(.02)
	var plena: float = c.luz.light_energy
	c.nokio.lcd.fijar_luz(0.0)
	c._process(.02)
	ver(c.luz.visible and c.luz.light_energy < plena * .6, "sin la luz de fondo el resplandor baja, y no se pierde")
	tecla(KEY_DOWN)
	for n in 6:
		c._process(DT)
	ver(is_equal_approx(c.luz.light_energy, plena), "y vuelve con cualquier tecla")
	var corriente: String = j.corriente.estado
	j.adentro = true
	j.corriente.estado = "red"
	c._process(.02)
	ver(not c.luz.visible and c.foco_prendido(), "adentro y con corriente no hace falta: sólo se ve la pantalla")
	j.corriente.estado = "apagon"
	c._process(.02)
	ver(c.luz.visible, "en el apagón, adentro también alumbra")
	j.corriente.estado = corriente
	var antes: float = d.segundos
	tiempo(1.0)
	ver(d.segundos == antes, "el director espera con el celular abierto")
	j.cerrar()
	c._process(.02)
	ver(not c.foco_prendido() and not c.luz.visible, "guardado, no alumbra")
	ver(c.nokio.lcd.luz == 0.0, "y la luz de fondo queda apagada")
	j.sin_congelar = false

	# Una llamada que entra con el aparato en la mano: el cristal dice quién es, y se atiende o se corta ahí.
	momento(j, PRIMERO)
	c.presentar("", "borradores")
	ver(ll.llamar("p_privado") and c.modo == "llamada", "suena con el teléfono abierto: pasa a la llamada")
	var entra := {
		"quien": Copy.t("movi.numero_privado"),
		"estado": Copy.t("movi.llama"),
		"cuadro": c._cuadro,
		"senal": 2,
		"bateria": c.pilas(),
		"izquierda": Copy.t("movi.atender"),
		"derecha": Copy.t("movi.cortar"),
	}
	Pant.llamada(patron, entra)
	igual("número privado, llama")
	teclas_son(Copy.t("movi.atender"), Copy.t("movi.cortar"), "Atender y Cortar")
	ver(Copy.t("movi.atender") in c.pie.text, "la ayuda dice cómo atender")
	tecla(KEY_LEFT)
	ver(c.modo == "llamada" and ll.sonando == "p_privado", "← no la pierde")
	c._process(1.2)
	ver(c._pendiente, "el tubo se mueve dos veces por segundo")
	tecla(KEY_BACKSPACE)
	ver(ll.sonando == "" and ll.estado("p_privado") == "perdida", "la tecla derecha la corta: queda perdida")
	ver(c.abierto and c.modo == "reposo", "y el aparato vuelve al reposo")
	clic_en("llamar")
	ver(c.modo == "historial" and c._filas[0][0] == Copy.t("movi.numero_privado_corta"), "queda en Perdidas")
	ver(c._filas[0][1] == "perdida" and c._filas[0][2] == j.hud.reloj.text, "con su flechita y la hora")
	var ancho_fila: int = 9 + Fuente.ancho(c._filas[0][0], true) + 4 + Fuente.ancho(c._filas[0][2], true)
	ver(ancho_fila <= Lcd.ANCHO - 2, "el nombre corto deja lugar para la hora (%d puntos)" % ancho_fila)
	tecla(KEY_E)
	ver(c.aviso == Copy.t("movi.privado_no"), "y no se puede devolver")
	Pant.aviso(patron, {"texto": Copy.t("movi.privado_no"), "icono": "", "derecha": Copy.t("movi.atras")})
	igual("lo dice en un cartel, entero")
	ver(Fuente.partir(Copy.t("movi.privado_no"), Lcd.ANCHO - 6, true).size() <= 5, "que entra en el cristal")
	ver(ll.llamar("p_mama") and c.modo == "llamada", "llama la madre")
	clic_en("llamar")
	ver(not c.abierto and ll.estado("p_mama") == "atendida", "la verde atiende y guarda el aparato")
	ll.colgar()
	ver(ll.llamar("p_mama", true) == false, "una atendida no vuelve a sonar")

	# Sin señal no se llama ni se contesta; lo guardado se sigue leyendo.
	b.llegar("p_viernes")
	j.nico.global_position = Vector3(-10, 0, 40)
	ver(c.senal() == 0, "sin señal en el fondo")
	tecla(KEY_C)
	reposo.operador = Copy.t("movi.red")
	reposo.hora = j.hud.reloj.text
	reposo.senal = 0
	reposo.bateria = c.pilas()
	reposo.marcas = ["sobre"] if b.sin_leer() > 0 else []
	Pant.reposo(patron, reposo)
	igual("el reposo dice «Sin servicio», con la antena tachada")
	c.presentar("p_viernes", "leer")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.fallo") and b.respondido("p_viernes") < 0, "no manda sin señal")
	Pant.aviso(patron, {"texto": Copy.t("movi.fallo"), "icono": "sin_red", "derecha": Copy.t("movi.atras")})
	igual("con su cartel")
	tecla(KEY_LEFT)
	ver(c.modo == "leer", "y vuelve al mensaje")
	c.llamar("cami")
	ver(c.aviso == Copy.t("movi.fallo") and c._marcando <= 0.0, "tampoco llama")
	j.nico.global_position = Vector3(0.5, 0, 2.5)

	# Con poca carga lo dice al sacarlo, una vez por día.
	j.cerrar()
	d.datos.nokio_gasto = 1400.0
	ver(c.bateria() < .25 and c.pilas() == 1, "con la linterna prendida horas, queda una raya")
	tecla(KEY_C)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.bateria_baja"), "al sacarlo avisa")
	Pant.aviso(patron, {"texto": Copy.t("movi.bateria_baja"), "icono": "pila_baja", "derecha": Copy.t("movi.atras")})
	igual("con la pila casi vacía")
	tecla(KEY_LEFT)
	ver(c.modo == "reposo", "y sigue andando: nunca se apaga")
	j.cerrar()
	tecla(KEY_C)
	ver(c.modo == "reposo", "la segunda vez no insiste")
	d.datos.erase("nokio_gasto")

	# Con «Muy grande» el aparato crece y la ayuda sigue al costado.
	j.cerrar()
	j.hud.reescalar(j, j.hud.ESCALAS["Muy grande"])
	tecla(KEY_C)
	ver(c.nokio.escala == 4.0, "con la letra más grande el aparato se agranda")
	ver(c.pie.position.x >= c.donde.x + c.nokio.size.x, "y la ayuda no lo pisa")
	ver(c.pie.position.x + c.pie.size.x <= 1152.0, "ni se sale del cuadro")
	clic_en("izq")
	ver(c.modo != "reposo" and c.nokio._hundidas.has("izq"), "las teclas se encuentran igual con el mouse")
	j.cerrar()
	j.hud.reescalar(j, 1.0)
	tecla(KEY_C)
	ver(c.nokio.escala == 3.0, "y vuelve a su tamaño")

	# Otro papel baja el celular.
	j.ver("ticket", "Ticket", "1")
	ver(not c.abierto and j.lectura == "ticket", "abrir otro papel guarda el celular")
	j.cerrar()
	ver(cerradas >= 12, "cada vez que se guarda, avisa (%d)" % cerradas)
	patron.free()
	print("CELULAR | errores=", fallos)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	quit(1 if fallos else 0)
