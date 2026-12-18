extends SceneTree
## Cuatro recorridos desde portada. Simula los movimientos de los NPC y las entradas en el orden de juego.
## El raycast, la física del aseo y cada mecanismo del vehículo se prueban también por separado.
const Copy = preload("res://copy.gd")
var j
var d
var h
var fallos := 0
const DT := 1.0 / 30.0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://desvio_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", texto, " ", d.fase, " / ", d.paso, " ", h.pendiente, " ", j.ui.modo)
		if fallos > 7:
			quit(1)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func usar(id: String):
	ver(j.ui.modo == "" and j.lectura == "", "libre para " + id)
	if id in ["vec_kiosquera", "vec_mecanico"]:
		j.nico.position = j.vecinos.KIOSCO
		j.vecinos._alrededor(j.nico.position)
	var zona
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			zona = a
			break
	if not zona:
		ver(false, "no hay zona " + id)
		return
	j.blanco = zona
	j.pista()
	j.usar(zona)
	if j.lectura != "":
		j.cerrar()


func resp(i := 0):
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() > i, "diálogo " + str(i))
	if j.ui.modo == "dialogo" and j.ui.opciones.size() > i:
		j.ui.aceptada.emit(i)


func tiempo(s: float):
	for n in ceili(s / DT):
		j.gente._process(DT)
		d.elenco._process(DT)
		if d.vidrio.activo:
			d.vidrio._process(DT)
		d.vigilia._process(DT)
		h.avanzar(DT)


# 00:13. El auto del surtidor, el libro, el playón vacío, la cámara y la calma.
func madrugada(partida: int):
	ver(d.fase == "comprobar" and d.paso == "luces", "la flecha no espera las huellas")
	j.nico.position = Vector3(3.2, 0, -3.6)
	for n in 60:
		if d.paso != "luces":
			break
		tiempo(1)
	ver(d.paso == "planilla_noche" and d.vigilia.auto.visible, "auto en el surtidor")
	j.nico.position = Vector3(.77, 0, 3.74)
	usar("planilla_relevo")
	ver(d.paso == "afuera", "planilla roja en la mano")
	j.nico.rotation.y = 0.0
	j.nico.cam.rotation.x = 0.0
	tiempo(.5)
	if d.vigilia.estado != "fuera":
		j.nico.rotation.y = PI
		tiempo(.5)
	ver(d.vigilia.estado == "fuera" and not d.vigilia.auto.visible, "el auto se fue sin que nadie lo viera")
	j.nico.position = Vector3(3.2, 0, -6.2)
	tiempo(.5)
	ver(d.paso == "monitor_noche", "playón vacío")
	usar("monitor")
	ver(d.paso == "calma" and d.datos.get("camara_noche", false), "algo en la cámara")
	if partida == 1:
		d.accion("cafe")
		j.objetos.agarrar(j.utileria.vaso)
		tiempo(9)
		ver(d.datos.get("calma", "") == "cafe", "café para calmarse")
	else:
		tiempo(80)
	ver(d.fase == "llamada" and d.paso == "atender", "suena el fijo igual")
	ver(d.registro().contains(Copy.t("vigilia.registro")), "el auto queda en el libro")


func visita(f: String):
	j.nico.position = Vector3(1.44, 0, -2.9)
	for n in 65:
		if d.fase == f and d.elenco.listo():
			break
		tiempo(1)
	ver(d.fase == f and d.elenco.listo(), "esperaba " + f)
	ver(d.meta() != "", "indicación de visita")
	ver(not j.edificio.sin_luz, "vuelve la luz")
	print(f, " ", j.hud.reloj.text)


func venta(id: String, opcion: int):
	usar(id)
	resp(opcion if id == "mariana" else 0)
	resp()
	usar("surtidor2")
	j.nico.position = Vector3(4.0, 0, -7.1)
	tiempo(6.2)
	if id == "cliente":
		ver(d.paso == "lavar", "lavado")
		usar("desvio_secador")
		for i in 3:
			usar("desvio_secador")
			tiempo(.9)
	else:
		ver(not d.vidrio.activo and d.ambiente._hecho("bocina"), "dos bocinazos en lugar del lavado")
	ver(d.paso == "pico", "colgar pico")
	usar("surtidor2")
	usar("caja")
	if h.pendiente in ["d/vuelto", "d/rollo"]:
		resp()
	usar("ticket")
	ver(d.paso == "anotar_venta" and d.leer().paso == "anotar_venta", "ticket antes de anotar")
	usar("planilla_relevo")
	ver(d.paso == "indicar", "patente anotada")
	usar(id)
	resp(opcion)


func escena():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	d = j.desvio
	h = j.historia
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	j.gente.set_process(false)
	h.ritmo = ""


func empezar(continuar: bool):
	var opciones := [
		Copy.t("menu.inicio"),
		Copy.t("portada.explorar_estacion"),
		Copy.t("portada.ajustes"),
		Copy.t("portada.creditos"),
		Copy.t("portada.salir")
	]
	if d.guardada():
		opciones.push_front(Copy.t("menu.continuar"))
	ver(j.ui.opciones == opciones, "la portada solo ofrece El Desvío y las herramientas de desarrollo")
	var idx: int = j.ui.opciones.find(Copy.t("menu.continuar") if continuar else Copy.t("menu.inicio"))
	ver(idx >= 0, "opción de portada")
	if idx < 0:
		return
	j.ui.aceptada.emit(idx)
	ver(d.activo, "director en marcha")
	d.elenco.set_process(false)
	d.vidrio.set_process(false)
	if not continuar:
		ver(j.ui.modo == "corte", "introducción")
		d.seguir()
	ver(j.ui.modo == "", "control de Nico")
	ver(d.guardada(), "punto de control")


func probar():
	for caso in 4:
		var partida := mini(caso, 2)
		await escena()
		empezar(false)
		tecla(KEY_M)
		ver(j.lectura == "desvio_mapa" and d.mapa.visible, "croquis")
		tecla(KEY_M)
		tecla(KEY_F6)
		ver(j.lectura == "desvio_mapa", "atajo alternativo")
		tecla(KEY_F6)
		tecla(KEY_TAB)
		ver(j.lectura == "ronda", "libreta")
		tecla(KEY_RIGHT)
		ver(j.lectura == "diario" and not j.hud.parrafo.text.contains("VDL"), "diario sin adelantar pistas")
		tecla(KEY_LEFT)
		ver(j.lectura == "ronda", "volver a pendientes")
		tecla(KEY_M)
		ver(j.lectura == "desvio_mapa" and d.mapa.visible, "mapa desde la libreta")
		j.cerrar()
		usar("sergio")
		resp(partida % 2)
		resp()
		usar("sobre_fotos")
		usar("vec_kiosquera")
		tiempo(.52)
		j.vecinos._process(.02)
		ver(j.vecinos._papel.visible, "Elvira sostiene la foto")
		resp(partida % 2)
		ver(
			(
				j.ui.texto.text
				== (
					Copy.t("kiosco.elvira_guarda_revista")
					if partida % 2 == 0
					else Copy.t("kiosco.elvira_reconoce_camioneta")
				)
			),
			"respuesta de Elvira"
		)
		resp()
		resp()
		usar("vec_mecanico")
		resp()
		resp()
		usar("desvio_auxilio")
		usar("gom_libro")
		usar("sergio")
		resp()
		ver(d.fase == "siesta" and d.paso == "chiquito", "siesta")
		d.seguir()
		# Quien no lo encuentra: a los diez minutos Chiquito vuelve solo y el turno empieza cuando llega Nico.
		d.tiempo_paso = d.siesta.SOLO
		tiempo(.2)
		ver(d.fase == "siesta" and d.paso == "traer", "desde el pueblo, el turno espera")
		j.nico.position = Vector3(.3, .02, -.47)
		tiempo(.2)
		ver(d.fase == "turno" and d.datos.get("chiquito", "") == "solo", "turno")
		d.seguir()
		for id in j.tareas.faltan("turno"):
			j.tareas.resolver(id)
		tiempo(.2)
		usar("sergio")
		resp()
		visita("vial")
		usar("desvio_chapa")
		usar("hombre")
		resp(partida % 2)
		ver(
			(
				j.ui.texto.text
				== (
					Copy.t("visita_beto.beto_explica_corte")
					if partida % 2 == 0
					else Copy.t("visita_beto.beto_explica_auxilios")
				)
			),
			"respuesta del vial"
		)
		resp()
		resp()
		if partida == 1:
			usar("sergio")
			resp()
		usar("desvio_cartel")
		resp(1)
		resp()
		ver(d.ruta.colocado, "flecha hacia escuela")
		usar("hombre")
		resp(partida % 2)
		j.tareas.resolver("tanques")
		tiempo(.3)
		ver(d.paso == "anotar_chata", "anotar el primer vehículo")
		usar("planilla_relevo")
		ver(d.datos.anotada and d.paso == "despedir", "planilla de la caja")
		usar("sergio")
		resp(partida % 2)
		resp()
		d.seguir()
		visita("familia")
		ver(is_equal_approx(d.ruta._flecha.get_meta("destino"), PI / 2), "flecha desviada antes del primer viajero")
		venta("cliente", partida % 2)
		ver(d.leer().fase == "matrimonio", "guardar la indicación durante la despedida")
		visita("matrimonio")
		usar("ventana")
		resp()
		usar("radio")
		usar("ventana")
		resp(0 if caso == 3 else 1)
		visita("clio")
		venta("mariana", partida % 2)
		visita("ruben")
		usar("fijo")
		ver(j.ui.cabecera.text == "Elvira", "llamada del kiosco")
		resp()
		if partida == 0:
			var cuadro := Image.create(160, 120, false, Image.FORMAT_RGB8)
			cuadro.fill(Color.ORANGE)
			d._guardar_cuadro(cuadro)
			await j.apagar_audio_de_prueba()
			await escena()
			empezar(true)
			ver(
				d.imagenes.has("vial") and d.imagenes.vial.get_size() == Vector2(160, 120),
				"conservar el cuadro tras cargar"
			)
			ver(d.fase == "ruben" and d.datos.chapa and j.tareas.obligatorias(), "restaurar surtidores y tareas")
		usar("ventana")
		resp()
		resp()
		if partida != 1:
			usar("planilla_relevo")
		var paso_inicial := "registro" if partida == 1 else "camara"
		usar("monitor")
		ver(d.paso == paso_inicial and not d.datos.has("cinta"), "abrir el monitor no resuelve la investigación")
		d.accion("monitor")
		if partida == 0:
			ver(j.hud.video.visible, "el guardado conserva la imagen")
		tecla(KEY_RIGHT)
		ver(d.paso == paso_inicial and j.hud.video.texture == d.TIMBRE, "toma de la bici")
		if partida == 0:
			j.cerrar()
			await j.apagar_audio_de_prueba()
			await escena()
			empezar(true)
			d.accion("monitor")
			ver(d.paso == paso_inicial and j.hud.video.texture == d.TIMBRE, "retomar a mitad de la cinta")
		tecla(KEY_R)
		ver(not d.cinta_en_pantalla and j.lectura == "monitor" and j.hud.nota_cinta.text == "", "volver al vivo")
		tecla(KEY_R)
		ver(d.cinta_en_pantalla and j.hud.video.texture == d.TIMBRE and d.paso == paso_inicial, "R conserva la toma")
		var rueda := InputEventMouseButton.new()
		rueda.button_index = MOUSE_BUTTON_WHEEL_DOWN
		rueda.pressed = true
		j._input(rueda)
		ver(j.hud.video.texture == d.MIRADA and d.datos.get("cinta", false), "ver al hombre mirando la cámara")
		tecla(KEY_LEFT)
		ver(j.hud.video.texture == d.TIMBRE, "retroceder sin perder evidencia")
		j.cerrar()
		if partida == 1:
			ver(d.paso == "volver_parte", "ver la cinta no salta el libro")
			usar("planilla_relevo")
		ver(d.paso == "volver_ruben", "volver después de comparar el libro y las dos tomas")
		var escala_anterior: float = j.hud.escala
		for escala in [.9, 1., 1.2, 1.35]:
			j.hud.escala = escala
			d.diario()
			ver(j.hud.parrafo.get_minimum_size().y + j.hud.parrafo.position.y <= 532., "el diario cabe en la hoja")
			d.ronda()
			ver(j.hud.parrafo.get_minimum_size().y + j.hud.parrafo.position.y <= 532., "la planilla cabe en la hoja")
		j.hud.escala = escala_anterior
		j.cerrar()
		usar("ventana")
		if partida == 1:
			resp(1)
			ver(j.ui.modo == "dialogo", "Rubén aclara por quién preguntó Beto")
		resp()
		tiempo(20)
		if partida == 1:
			usar("desvio_huellas")
		usar("desvio_cartel")
		resp(int(partida == 2))
		if partida == 0:
			usar("desvio_huellas")
		ver(d.ruta.corregido == (partida != 2) and d.datos.get("huella", false) == (partida != 2), "giro del cartel")
		madrugada(partida)
		if j.objetos.mano:
			j.objetos.soltar(false)
		usar("fijo")
		if partida == 1:
			resp(1)
			ver(
				j.ui.opciones[0] == Copy.t("mariana_a_salvo.nico_pide_hablar_con_oscar"),
				"no preguntar por la radio antes de oírla"
			)
			resp()
			ver(j.ui.texto.text == Copy.t("mariana_a_salvo.elvira_sube_volumen"), "Elvira sube la radio")
			resp()
			resp()
			ver(d.paso == "casilla" and d.datos.advertida, "Mariana llegó al kiosco")
			j.nico.position = Vector3(96, 0, 26)
			usar("desvio_casilla_radio")
			usar("desvio_casilla_libro")
			ver(d.datos.evidencia and d.paso == "auxilio", "vales y radio")
			j.nico.position = Vector3(111, 0, 33)
			usar("desvio_auxilio")
			resp(1)
		else:
			resp(partida % 2)
			ver(
				(
					j.ui.texto.text
					== (
						Copy.t("llamada_mariana.mariana_confirma_porton")
						if partida % 2 == 0
						else Copy.t("llamada_mariana.mariana_ve_camioneta")
					)
				),
				"respuesta del teléfono"
			)
			resp(int(partida == 2))
			resp()
			j.nico.position = Vector3(82, 0, 33)
			tiempo(.2)
			usar("desvio_objeto")
			ver(d.ruta.recogido, "llavero")
			j.nico.position = Vector3(111, 0, 33)
			tiempo(.2)
			usar("desvio_auto")
			ver(d.datos.pista_ticket == (partida == 1), "Mariana anota la patente si desconfía")
			usar("desvio_auxilio")
			resp(int(partida != 0))
		if partida == 0:
			await j.apagar_audio_de_prueba()
			await escena()
			empezar(true)
			ver(d.paso == "regresar" and j.paseo.fuera(), "reanudar en la cantera")
			ver(j.paseo.bici.position.distance_to(j.nico.position) < 3, "bici cerca al retomar")
			j.nico.position = Vector3(45, 0, 61.65)
			usar("mariana")
			resp()
			resp()
			ver(d.datos.get("entrego", false), "devolución del delfín")
		visita("aviso")
		usar("ventana")
		resp(int(partida == 2))
		for n in 45:
			if d.fase == "amenaza":
				break
			tiempo(1)
		ver(d.fase == "amenaza", "regreso del hombre")
		if partida == 1:
			tecla(KEY_TAB)
		tiempo(15.25 - d.segundos)
		ver(j.edificio.sin_luz and j.lectura == "", "el corte interrumpe la lectura")
		if partida == 2:
			tecla(KEY_M)
			tiempo(4)
			ver(not j.edificio.sin_luz, "el mapa no prolonga el apagón")
			j.cerrar()
		visita("amenaza")
		tiempo(.55)
		ver(j.gente._actores.hombre.ceno < .003, "ceño del hombre en el vidrio")
		if j.edificio.puertas.frente.abierta:
			await create_timer(.8).timeout
			usar("frente")
			ver(not j.edificio.puertas.frente.abierta, "cerrar el shop")
		usar("ventana")
		if partida == 0:
			ver(j.ui.opciones[0] == Copy.t("regreso_beto.nico_cuestiona_mentira"), "sabe dónde está Mariana")
		resp()
		resp()
		resp()
		usar("planilla_relevo")
		resp(2)
		ver(d.paso == "resolver", "revisar la planilla no decide")
		if partida == 0:
			usar("fijo")
			resp()
			tiempo(44.5)
			usar("planilla_relevo")
			resp()
			ver(d.paso == "entrega_copia", "llevar el original")
			tiempo(9.)
			ver(d.paso == "entrega_copia", "margen para cruzar el salón")
			usar("ventana")
			resp()
		elif caso == 3:
			j.nico.position = Vector3(-2, 0, -2.47)
			if not j.edificio.puertas.servicio.abierta:
				j.accion_puerta("servicio")
				await create_timer(.8).timeout
			tiempo(44)
			ver(d.paso == "resolver", "margen antes de perder la opción de entregar")
			tiempo(2)
			ver(d.paso == "presion", "Beto deja de esperar")
			for n in 110:
				if d.fase == "salida":
					break
				tiempo(.5)
			ver(d.datos.get("robo", false), "se llevó la planilla por la puerta abierta")
		elif partida == 1:
			usar("planilla_relevo")
			resp(1)
			tiempo(5)
			ver(d.paso == "presion" and d.elenco.en_puerta, "el hombre prueba la puerta")
			for n in 20:
				if d.elenco.en_lateral:
					break
				tiempo(1)
			ver(d.paso == "presion" and d.elenco.en_lateral, "esperar a oscuras no resuelve el peligro")
			j.nico.position = Vector3(7.32, 0, 2.0)
			usar("servicio")
			ver(d.cerrojo, "cerrar el pasador por dentro")
			await create_timer(.8).timeout
			ver(d.pasador.position.x < -.105, "se desliza el pasador")
			tiempo(3)
		else:
			usar("ventana")
			resp()
			resp()
		ver(d.fase == "salida", "salida tras reacción")
		ver(is_instance_valid(d.ambiente.testigo) == (partida != 2), "vuelve solo el viajero advertido")
		tiempo(52)
		ver(d.fase == "amanecer", "amanecer")
		d.seguir()
		ver(d.paso == "umbral", "quedó algo que revisar al amanecer")
		usar("servicio")
		resp()
		ver(d.paso == "noticias", "el fijo al amanecer")
		tiempo(3)
		usar("fijo")
		resp()
		# Desde el auto hasta la ventanilla, que está del otro lado de la puerta.
		tiempo(8)
		ver(d.paso == "reencuentro" and not d.alba.entrando, "llegó Sergio")
		usar("ventana")
		resp(caso % 2)
		resp()
		ver(d.paso == "firmar" and d.datos.declaro == (caso % 2 == 0), "qué se declara")
		usar("planilla_relevo")
		var finales := [Copy.t("final_copia.titulo"), Copy.t("final_auto.titulo"), Copy.t("final_cartel.titulo")]
		ver(d.final == finales[partida], "final " + str(partida))
		if partida == 1:
			ver(["08:20", Copy.t("epilogo.matrimonio")] in d.tarjetas, "el matrimonio consiguió el remís")
		print("Final ", d.final)
		for i in 5:
			d.seguir()
		ver(j.ui.modo == "final" and not d.guardada(), "fin sin punto de reanudación")
		await j.apagar_audio_de_prueba()
		if fallos:
			break
	print("EL DESVÍO | fallos ", fallos)
	quit(int(fallos > 0))
