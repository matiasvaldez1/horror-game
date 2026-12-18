extends SceneTree
## Los puntos de control se cargan desde disco en escenas nuevas, sin tocar la partida del jugador.
const Copy = preload("res://copy.gd")
var j
var d
var fallos := 0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://cont_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  ", d.fase, "/", d.paso)


func iniciar(continuar := true):
	if continuar:
		await j.apagar_audio_de_prueba()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	d.empezar(continuar)
	if not continuar:
		d.seguir()
	d.vidrio.set_process(false)


func comprobar_pausa(fecha: String, rescate: String):
	j.poner_pausa(true)
	var marca := false
	for l in j.hud.fondo_pausa.get_children():
		if l is Label and l.text.begins_with(fecha):
			marca = true
	verificar(marca, "fecha de la cámara " + fecha)
	verificar(j.hud.boton_caja.text == rescate, "destino de rescate")


func ejecutar():
	await iniciar(false)
	d.ir("pueblo", "mecanico", true)
	j.paseo.estado = "dado"
	j.nico.position = j.vecinos.KIOSCO + Vector3.RIGHT * 1.55
	j.vecinos._alrededor(j.nico.position)
	j.vecinos.accion("vec_kiosquera")
	verificar(j.ui.texto.text == Copy.t("vecinos.elvira_gato"), "Elvira reconoce a Nico tras la entrega")
	j.ui.aceptada.emit(0)
	j.conversacion.cortar()
	j.paseo.bici.position = j.nico.position
	d.guardar()
	await iniciar()
	verificar(j.nico.position.distance_to(j.vecinos.KIOSCO) < 2, "reanudar al lado del kiosco")
	verificar(j.paseo.bici.position.distance_to(j.nico.position) < 2, "bici en la vereda")
	d.objetivo("cantera")
	await iniciar()
	verificar(j.nico.position.distance_to(j.vecinos.REMIS) < 2, "reanudar al lado del remisero")
	verificar(j.paseo.bici.position.distance_to(j.nico.position) < 2, "bici junto al remisero")
	comprobar_pausa("14/11/06", Copy.t("pausa.volver_caja"))
	j.hud.boton_caja.pressed.emit()
	verificar(j.paseo.bici.position == j.paseo.bici.ORIGEN, "la bici vuelve al frente")
	verificar(not j.pausa and j.interior(j.nico.position), "Nico vuelve a la caja")
	d.ir("familia", "surtidor", true)
	d.accion("surtidor2")
	d.avanzar(2.5)
	var importe: String = j.playa._importe.text
	j.poner_pausa(true)
	await iniciar()
	verificar(d.paso == "cargando" and is_equal_approx(d.demora, 3.5), "reanudar carga parcial")
	verificar(j.playa._importe.text == importe and j.playa._en_uso.visible, "importe parcial y pico")
	d.avanzar(3.6)
	verificar(d.paso == "lavar" and j.playa._importe.text.ends_with("30.00"), "terminar la carga")
	d.accion("desvio_secador")
	d.vidrio._frotar(.8, "desvio_vidrio_1", true)
	d.vidrio._frotar(.375, "desvio_vidrio_0", true)
	d.vidrio._frotar(.1, "", false)
	await iniciar()
	verificar(d.paso == "lavar" and d.vidrio.en_mano, "reanudar con el secador")
	verificar(d.vidrio._progreso == [.5, 1., 0.], "paños parcial, completo y pendiente")
	for i in 3:
		var visibles: int = d.vidrio._suciedad[i].get_children().filter(func(m): return m.visible).size()
		verificar(visibles == [3, 0, 6][i], "manchas del paño " + str(i))
	verificar(j.playa._importe.text.ends_with("30.00") and j.playa._en_uso.visible, "pico durante lavado")
	d.vidrio._frotar(.5, "desvio_vidrio_0", true)
	d.vidrio._frotar(.8, "desvio_vidrio_2", true)
	d.avanzar(.1)
	await iniciar()
	verificar(d.paso == "pico" and j.playa._en_uso.visible, "el pico todavía no se colgó")
	d.accion("surtidor2")
	verificar(d.paso == "caja" and j.playa._en_soporte.visible, "colgar sólo una vez")
	d.accion("caja")
	if j.historia.pendiente == "d/vuelto":
		j.ui.aceptada.emit(0)
	d.accion("ticket")
	await iniciar()
	verificar(d.paso == "anotar_venta", "retomar con el ticket en mano")
	d.accion("planilla_relevo")
	verificar(d.paso == "indicar", "anotar y seguir con la misma venta")
	verificar(d.texto("ventana") != Copy.t("venta.accion_entregar_ticket"), "el ticket no se entrega por la ventana")
	verificar(d.texto("cliente") == Copy.t("venta.accion_entregar_ticket"), "el ticket se entrega al cliente")
	d.ruta.orientar(true)
	d.despedir("matrimonio", true)
	await iniciar()
	verificar(
		not d.datos.familia and Copy.t("libreta.indicar_flecha") in d.registro(),
		"flecha corregida, indicación original"
	)
	d.accion("fijo")
	verificar(j.ui.texto.text == Copy.t("telefono.elvira_ultimo_micro"), "una llamada de Elvira")
	j.ui.aceptada.emit(0)
	await iniciar()
	d.accion("fijo")
	verificar(j.ui.modo == "", "no se repite la llamada al retomar")
	d.ir("ruben", "volver_ruben", true)
	d.responder("duda", 0)
	verificar("BFA 745" in d.registro(), "queda el camión de Rubén")
	d.ir("buscar", "salir", true)
	d.accion("fijo")
	j.ui.aceptada.emit(0)
	verificar(d.datos.patrulla, "el móvil salió antes del viaje")
	j.nico.position = Vector3(111, 0, 33)
	d.accion("desvio_auto")
	j.cerrar()
	verificar(d.paso == "regresar" and d.auxilio.descolgado, "no hace falta volver a pedir un móvil")
	await iniciar()
	verificar(d.auxilio.descolgado, "la cabina queda como la encontramos al no usarla")
	d.ir("buscar", "regresar", true)
	j.nico.position = Vector3(93, 0, 33)
	j.paseo.bici.position = j.vecinos.KIOSCO
	comprobar_pausa("15/11/06", Copy.t("pausa.volver_cabina"))
	j.hud.boton_caja.pressed.emit()
	d.avanzar(.2)
	verificar(j.paseo.fuera() and d.paso == "regresar", "rescatar sin saltarse el regreso")
	verificar(j.paseo.bici.position.distance_to(j.nico.position) < 2.25, "bici al alcance")
	# Las dos decisiones que antes terminaban el juego desde la caja tienen que
	# poder reanudarse sin repetir una elección ni perder al visitante.
	d.datos.solo = false
	d.ir("aviso", "cliente", true)
	d.responder("ultimo", 1)
	verificar(not d.datos.testigo and Copy.t("libreta.viajero_avisado") not in d.registro(), "no avisamos al último")
	d.elenco.estado = ""
	for pie in [Vector3(10.5, 0, -2.5), Vector3(6, 0, 2), j.gomeria.to_global(Vector3.ZERO)]:
		j.nico.position = pie
		d.avanzar(18.0)
		verificar(d.fase == "aviso", "esperar a que esté en el shop")
	j.nico.position = Vector3(1.44, 0, -2.9)
	d.avanzar(.1)
	verificar(d.fase == "amenaza", "la amenaza arranca al entrar al shop")
	await iniciar()
	verificar(d.elenco.estado == "llega" and d.aviso_pendiente, "retomar antes del apagón")
	j.nico.position = Vector3(10.5, 0, -2.5)
	d.avanzar(21.)
	verificar(d.aviso_pendiente and d.segundos < 13.5, "el corte espera aunque se salga durante la llegada")
	j.nico.position = Vector3(-1, 0, -2)
	d.avanzar(3.)
	verificar(j.edificio.sin_luz, "apagón al volver del baño")
	d.ir("decision", "resolver", true)
	d.accion("planilla_relevo")
	j.ui.aceptada.emit(0)
	await iniciar()
	verificar(d.paso == "entrega_copia" and d.datos.copia, "seguir con el original")
	d.accion("fijo")
	j.ui.aceptada.emit(0)
	verificar(d.datos.denuncia and d.paso == "entrega_copia", "la denuncia no borra la copia")
	d.accion("ventana")
	j.ui.aceptada.emit(0)
	verificar(d.fase == "salida" and d.datos.prueba, "el hombre recibió el original")
	d.ir("decision", "resolver", true)
	d.accion("planilla_relevo")
	j.ui.aceptada.emit(1)
	await iniciar()
	verificar(d.paso == "presion" and d.elenco.estado == "presiona", "retomar los golpes")
	d.accion("fijo")
	j.ui.aceptada.emit(0)
	await iniciar()
	verificar(d.linea_abierta and d.datos.patrulla, "no se corta la llamada al continuar")
	d.accion("servicio")
	await iniciar()
	verificar(d.cerrojo and not j.edificio.puertas.servicio.abierta, "pasador puesto al retomar")
	await j.apagar_audio_de_prueba()
	for ruta in [d.archivo(), get_meta(&"tn_archivo_ajustes"), get_meta(&"tn_ritmo")]:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("CONTINUIDAD | fallos ", fallos)
	quit(int(fallos > 0))
