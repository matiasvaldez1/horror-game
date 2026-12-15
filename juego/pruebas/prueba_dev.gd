extends SceneTree
## Ensayo aislado. Se ejecuta con --script res://pruebas/prueba_dev.gd
var fallos := 0
var j
var d
var imagen := false
var juego := preload("res://turno.tscn")


func _initialize():
	set_meta(&"tn_partida", "user://qa_dev_%d.cfg" % OS.get_process_id())
	imagen = DisplayServer.get_name() != "headless"
	call_deferred("ejecutar")


func validar(b: bool, mensaje: String):
	if not b:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func tecla(k):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func captura(nombre: String):
	if not imagen:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/turno_dev_" + nombre + ".png")


func boton(b: Button):
	var e := InputEventMouseButton.new()
	e.position = b.get_global_rect().get_center()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func esperar_escena():
	await scene_changed
	j = current_scene
	d = j.dev
	await process_frame
	await physics_frame


func ejecutar():
	change_scene_to_packed(juego)
	await esperar_escena()
	tecla(KEY_F1)
	validar(paused and d.panel.visible, "F1 desde el título")
	if not paused:
		quit(1)
		return
	tecla(KEY_ESCAPE)
	validar(not paused and j.ui.modo == "inicio", "volver al título")
	j.historia.ritmo = ""
	j.historia.elegir_modo("Empezar la historia")
	tecla(KEY_F1)
	var tiempo: float = j.historia.reloj
	await process_frame
	await process_frame
	validar(j.historia.reloj == tiempo, "pausar reloj")
	boton(d.velocidades[2])
	validar(Engine.time_scale == 2, "velocidad")
	boton(d.velocidades[1])
	boton(d.ver)
	validar(d.visor.visible, "visor")
	for indice in [10, 11, 14, 5, 1, 2, 3, 4, 6, 7, 8, 9, 12, 13, 15, 16, 17, 18, 19, 20, 0]:
		if not paused:
			tecla(KEY_F1)
		d.cambiar_pagina(0)
		boton(d.destinos[indice])
		validar(d.elegida == indice, "elegir escena %d" % indice)
		if indice == 15:
			d.con_alarma = true
			d.con_dato = true
		boton(d.saltar)
		if paused:
			printerr("No funcionó el salto")
			quit(1)
			return
		await esperar_escena()
		var h = j.historia
		var etapa: String = d.Escenas.ESCENAS[indice][0]
		validar(h.etapa == etapa and h.ensayo and h.activo, "reconstruir " + etapa)
		validar(d.visor.visible, "mantener visor")
		print("Salto ", etapa)
		if indice == 11:
			await captura("visor")
			tecla(KEY_F1)
			await captura("panel")
			boton(d.pestanas[1])
			await captura("mundo")
			boton(d.pestanas[2])
			await captura("eventos")
			tecla(KEY_F1)
			h.accion("ventana")
			tecla(KEY_F1)
			tecla(KEY_2)
			tecla(KEY_F1)
			validar(h.pendiente == "agua" and j.ui.modo == "dialogo", "respetar conversación")
		if indice == 12:
			validar(j.sonido._timbre.playing, "llamada")
			tecla(KEY_F1)
			tecla(KEY_ESCAPE)
			h.accion("fijo")
			validar(j.ui.modo == "dialogo" and not j.sonido._timbre.playing, "atender el fijo")
		if indice == 15:
			h.avanzar(h.SILENCIO_0329 + .1)
			validar(h.tocando and h.conto, "banderas de alarma")
			tecla(KEY_F1)
			d.cambiar_pagina(1)
			boton(d.activar)
			validar(not h.tocando and not j.sonido._alarma.playing, "silenciar alarma")
			tecla(KEY_ESCAPE)
		if indice == 5:
			tecla(KEY_F2)
			validar(d.marcas.visible, "mostrar áreas")
			await captura("areas")
			tecla(KEY_F2)
			validar(not d.marcas.visible, "ocultar áreas")
			tecla(KEY_C)
			tecla(KEY_F1)
			tecla(KEY_1)
			tecla(KEY_ESCAPE)
			validar(h.digitos == "" and j.ui.modo == "celular", "respetar teclado del celular")
			tecla(KEY_C)
		if indice == 7:
			tecla(KEY_TAB)
			validar(j.lectura == "lista", "Tab abre la lista en el tramo de tareas")
			tecla(KEY_E)
		if indice == 8:
			h.partida = "user://ensayo_dev_" + str(OS.get_process_id()) + ".cfg"
			h.guardar()
			validar(not FileAccess.file_exists(h.partida), "aislar autoguardado")
			tecla(KEY_F1)
			d.viaje("Caja")
			validar(not paused and j.nico.position.z > 3, "teletransporte")
		if indice == 9:
			tecla(KEY_ESCAPE)
			tecla(KEY_F1)
			tecla(KEY_ESCAPE)
			validar(j.pausa and not paused, "respetar pausa previa")
			tecla(KEY_ESCAPE)
		if indice == 16:
			h.accion("servicio")
			validar(h.pendiente == "puerta", "decisión de la puerta")
		if indice == 17:
			h.accion("mariana")
			validar(h.pendiente == "protegida", "diálogo de refugio")
		if indice == 1:
			validar(j.gente._actores["sergio"].raiz.visible, "sergio en el shop")
			h.accion("sergio")
			validar(h.pendiente == "rel_caja", "relevo con Sergio")
		if indice == 18:
			h.accion("fijo")
			validar(h.pendiente == "marcar", "pedir ayuda por el fijo")
		if indice == 19:
			h.accion("planilla_relevo")
			validar(h.pendiente == "firma", "firmar la planilla")
		if indice == 20:
			h.accion("caja")
			validar(h.pendiente == "arqueo", "terminar el arqueo")
	tecla(KEY_F3)
	validar(not d.visor.visible, "F3")
	await j.apagar_audio_de_prueba()
	print("DEV | %d escenas | errores=" % d.Escenas.ESCENAS.size(), fallos)
	quit(1 if fallos else 0)
