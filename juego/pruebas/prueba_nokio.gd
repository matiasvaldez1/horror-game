extends "res://pruebas/prueba_desvio.gd"
## El Nokio de Nico y la libreta de cuatro secciones. Una vuelta de quien lo usa todo (señal por lugar,
## linterna, batería, tono, viborita, charlas anotadas) y una de quien no sabe qué hacer: se queda sin
## señal en la cantera, juega a la viborita con el teléfono sonando, abre la libreta sin haber hablado
## con nadie. Nada de eso traba el turno ni pierde lo que tenía que llegar.
const Charlas = preload("res://charlas.gd")


# Pendiente con dueño: el paquete la entrega rehecha. Mientras tanto corre contra El Desvío.
func _initialize():
	print(
		"PENDIENTE nokio: rehacer sobre la bandeja con ids, el hilo y las llamadas; por ahora prueba el aparato con El Desvío"
	)
	super()


func esperar(s: float):
	for n in ceili(s / DT):
		j.hud.tiempo = 0.
		h.avanzar(DT)


func clic(p: Vector2):
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	j._input(e)


func textos(paginas: Array) -> String:
	var todo := ""
	for hoja in paginas:
		for renglon in hoja:
			todo += renglon[1] + " "
	return todo


func probar():
	await escena()
	empezar(false)
	var c = j.celular
	var l = j.libreta
	ver(Copy.t("movi.marca").replace(" ", "") == "NOKIO", "es un Nokio, no una marca real")

	# Señal según dónde está Nico. De día ya se aprende que en la cantera no agarra.
	j.nico.global_position = Vector3(2, 0, 0)
	var estacion: int = c.senal()
	ver(estacion >= 1 and estacion <= 3, "en la estación agarra a medias")
	j.nico.global_position = Vector3(50, 0, 70)
	ver(c.senal() == 4, "en el pueblo, todas las rayitas")
	j.nico.global_position = Vector3(105, 0, 33)
	ver(c.senal() == 1, "llegando a la cantera, una rayita")
	j.nico.global_position = Vector3(120, 0, 33)
	ver(c.senal() == 0, "pasando la tranquera, nada")
	j.hud.tiempo = 0.
	c.aviso_pendiente(.1)
	ver(
		d.datos.get("nokio_sin_senal", false) and j.hud.texto.text == Copy.t("movi.sin_senal_dia"),
		"Nico se da cuenta de día"
	)
	j.hud.tiempo = 0.
	c.aviso_pendiente(9.)
	ver(not d.datos.has("aviso_manana"), "sin señal no entra el mensaje")
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.modo == "leer", "los mensajes guardados se leen igual")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.aviso == Copy.t("movi.fallo") and not d.datos.has("envio_1"), "sin rayitas no sale la respuesta")
	j.cerrar()
	j.nico.global_position = Vector3(2, 0, 0)

	# Siete opciones en una pantalla de cinco: la lista se corre con la selección.
	tecla(KEY_C)
	ver(c.modo == "menu" and c.lineas.size() == 7, "menú del Nokio")
	for n in 6:
		tecla(KEY_DOWN)
	ver(c.seleccion == 6 and c.primera == 2, "la lista se corre")
	tecla(KEY_DOWN)
	ver(c.seleccion == 0 and c.primera == 0, "vuelve arriba")

	# Linterna chica: queda prendida con el teléfono guardado y gasta batería.
	for n in 4:
		tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.linterna() and c.modo == "menu" and c.lineas[4][0] == Copy.t("movi.linterna_apagar"), "prender linterna")
	j.cerrar()
	c._process(.1)
	ver(c.luz.visible and c.luz.get_parent() == j.nico.cam, "la luz sale de la mano de Nico")
	var carga: float = c.bateria()
	c._process(120.)
	ver(c.bateria() < carga - .05, "la linterna gasta batería")
	j.poner_pausa(true)
	c._process(.1)
	ver(not c.luz.visible, "en pausa no alumbra")
	j.poner_pausa(false)
	c._process(.1)
	tecla(KEY_C)
	c.seleccion = 4
	tecla(KEY_E)
	ver(not c.linterna(), "apagar linterna")
	c._process(.1)
	ver(not c.luz.visible, "se apaga")

	# Tono monofónico. Lo elegido suena al llamar.
	c._cambiar("tono")
	ver(c.lineas.size() == 3 and c.seleccion == 0, "tres tonos, el clásico de fábrica")
	tecla(KEY_DOWN)
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(int(d.datos.get("nokio_tono", 0)) == 2 and j.sonido.cuerpos.back() == "nokio_vibra", "sólo vibrar")
	ver(c.lineas[2][0].begins_with("*") and c.seleccion == 2, "queda marcado")
	tecla(KEY_LEFT)

	# Viborita.
	c.seleccion = 6
	tecla(KEY_E)
	ver(c.modo == "viborita" and c.vibora.size() == 4 and not c.perdio, "empieza la viborita")
	c.comida = c.vibora[0] + Vector2i.RIGHT
	c.avanzar_vibora()
	ver(c.puntos == 1 and c.vibora.size() == 5, "come y crece")
	tecla(KEY_LEFT)
	ver(c._proximo == Vector2i.RIGHT and c.modo == "viborita", "no da media vuelta ni sale con la flecha")
	tecla(KEY_2)
	ver(c._proximo == Vector2i.UP, "el 2 del teclado sube, como en el teléfono")
	for n in 40:
		if c.perdio:
			break
		c.avanzar_vibora()
	ver(c.perdio and int(d.datos.get("viborita_record", 0)) >= 1, "choca contra el borde y guarda el récord")
	tecla(KEY_E)
	ver(not c.perdio and c.puntos == 0, "otra partida")
	var cabeza: Vector2i = c.vibora[0]
	c._process(.5)
	ver(c.vibora[0] != cabeza, "avanza sola con el tiempo")
	tecla(KEY_BACKSPACE)
	ver(c.modo == "menu", "salir de la viborita")
	j.cerrar()

	# De noche no hay señal en ningún lado y la batería baja, pero el teléfono sigue andando.
	d.ir("comprobar", "revisar", true)
	j.nico.global_position = Vector3(50, 0, 70)
	ver(c.senal() == 0, "de noche, ni en el pueblo")
	d.ir("amanecer", "umbral", true)
	j.nico.global_position = Vector3(2, 0, 0)
	ver(c.senal() > 0 and c.bateria() < .3 and c.bateria() > 0., "a la mañana, batería baja pero viva")
	await j.apagar_audio_de_prueba()

	# Libreta: cuatro secciones, y Conversaciones con lo que Nico anota de cada charla.
	await escena()
	empezar(false)
	c = j.celular
	l = j.libreta
	tecla(KEY_TAB)
	ver(l.SECCIONES.size() == 4 and j.lectura == "ronda", "cuatro secciones")
	clic(l._pestana(3).get_center())
	ver(j.lectura == "charlas" and l.visible, "pestaña de conversaciones")
	ver(textos(l.paginas) == Copy.t("libreta.sin_charlas") + " ", "sin hablar con nadie, la hoja lo dice")
	tecla(KEY_RIGHT)
	ver(j.lectura == "ronda", "de la última pestaña vuelve a la primera")
	tecla(KEY_LEFT)
	ver(j.lectura == "charlas", "y al revés")
	tecla(KEY_LEFT)
	ver(j.lectura == "desvio_mapa" and d.mapa.visible, "el mapa queda al lado")
	tecla(KEY_RIGHT)
	ver(j.lectura == "charlas" and not d.mapa.visible, "volver del mapa a las charlas")
	tecla(KEY_TAB)
	ver(j.lectura == "" and not l.visible, "cerrar la libreta")
	usar("sergio")
	resp(0)
	resp()
	usar("sobre_fotos")
	usar("vec_kiosquera")
	tiempo(.52)
	resp(1)
	resp()
	resp()
	var lista: Array = Charlas.lista(d)
	ver(lista.size() == 2, "dos charlas anotadas, no cada línea")
	ver(lista[0][1] == "Sergio" and lista[0][2] == Copy.t("charla.sergio_encargo"), "lo que dijo Sergio")
	ver(lista[1][1] == "Elvira" and lista[1][2] == Copy.t("charla.elvira_chata"), "lo que importa de Elvira")
	ver(lista[0][0] == d.HORAS.manana, "con la hora de la charla")
	j.nico.global_position = Vector3(2, 0, 0)
	tecla(KEY_TAB)
	clic(l._pestana(3).get_center())
	var hoja := textos(l.paginas)
	ver(hoja.find("Elvira") < hoja.find("Sergio") and hoja.find("Elvira") >= 0, "la más nueva arriba")
	ver(j.hud.parrafo.text.contains(Copy.t("charla.sergio_encargo")), "el panel tiene el texto plano")
	clic(l.QUIEN.get_center())
	ver(
		l.quien == "Sergio" and not textos(l.paginas).contains(Copy.t("charla.elvira_chata")),
		"sólo las charlas de Sergio"
	)
	tecla(KEY_E)
	ver(l.quien == "Elvira", "la siguiente persona")
	tecla(KEY_E)
	ver(l.quien == "" and textos(l.paginas).contains("Sergio"), "vuelven a ser todas")
	clic(l._pestana(0).get_center())
	tecla(KEY_E)
	ver(j.lectura == "" and not l.visible, "en pendientes la tecla de usar sigue cerrando")
	# Las variantes salen de lo que se eligió, y otros sistemas pueden sumar sus propias notas.
	Charlas.anotar(d, "d/pasado_rocio", Copy.t("movi.rocio"))
	d.datos.rocio_dijo = "mentira"
	Charlas.agregar(d, "charla.oscar", "Oscar")
	Charlas.agregar(d, "charla.oscar", "Otro")
	var todo := str(Charlas.lista(d))
	ver(todo.contains(Copy.t("charla.rocio_mentira")), "lo que le dijo a Rocío")
	ver(Charlas.lista(d, "Oscar").size() == 1, "una nota propia, una sola vez")
	ver(Charlas.gente(d).has(Copy.t("movi.rocio")), "Rocío entre la gente")

	# Quien no sabe qué hacer: a la hora del privado se fue a la cantera, sin señal.
	d.ir("regreso", "libro", true)
	j.nico.global_position = Vector3(120, 0, 33)
	esperar(45)
	ver(d.pasado.sonando == "" and not d.datos.has("pasado_privado"), "sin señal no suena")
	# Vuelve. Suena con el tono de fábrica; en vez de atender abre la libreta y juega a la viborita.
	j.nico.global_position = Vector3(2, 0, 0)
	esperar(1)
	ver(d.pasado.sonando == "privado" and j.sonido.cuerpos.has("nokio_tono"), "con señal, suena el Nokio")
	tecla(KEY_TAB)
	j.cerrar()
	esperar(16)
	ver(d.pasado.sonando == "" and d.datos.get("pasado_privado", "") == "perdida", "se pierde sola")
	tecla(KEY_C)
	c._cambiar("menu")
	c.seleccion = 6
	tecla(KEY_E)
	ver(c.modo == "viborita", "juega con la llamada perdida en el bolsillo")
	c._process(2.)
	tecla(KEY_C)
	ver(j.lectura == "" and not c.visible and c.modo == "menu", "guardar el teléfono corta el juego")
	tecla(KEY_C)
	c._cambiar("historial")
	ver(c.lineas.size() == 1 and c.lineas[0][1] == "privado", "la perdida queda en el historial")
	j.cerrar()
	ver(d.fase == "regreso" and j.ui.modo == "" and j.lectura == "", "el tramo sigue libre")
	print("Nokio · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
