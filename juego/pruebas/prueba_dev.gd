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
	j.ui.instantaneo = true
	j.historia.elegir_modo(preload("res://copy.gd").t("portada.explorar_estacion"))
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
	# La hoja de escenas muestra un día por vez, entero y sin pisar los botones de abajo.
	var Tramos = preload("res://tramos.gd")
	var total := 0
	for n in d.botones_dia.size():
		boton(d.botones_dia[n])
		var a_la_vista := 0
		for i in d.destinos.size():
			var b: Button = d.destinos[i]
			if not b.visible:
				continue
			a_la_vista += 1
			validar(Tramos.dia(d.lista()[i][0]) == n, "la fila %s es del día %d" % [b.text, n])
			validar(b.position.y + 19 <= d.boton_perfil.position.y, "la fila %s entra en la hoja" % b.text)
		validar(a_la_vista > 0, "el día %d tiene filas" % n)
		total += a_la_vista
		await captura("escenas_%d" % n)
	validar(total == d.destinos.size(), "entre los cinco días están todas las filas: %d" % total)
	# La pestaña Trama: sin campaña avisa; en una arena del sábado, mueve la persecución.
	d.cambiar_pagina(6)
	d.accion_trama("alerta")
	validar(d.aviso.text != "", "sin campaña, la trama avisa")
	var arena := -1
	for i in d.lista().size():
		if d.lista()[i][0] == "sab_estacion":
			arena = i
	preload("res://medicion/dias_dev.gd").iniciar(j, arena, "mixto")
	validar(j.desvio.fase == "sab_estacion" and j.persecucion.activa, "salto a la estación del sábado")
	d.actualizar()
	validar("sab_estacion" in d.informe_trama.text, "la trama dice dónde está la campaña")
	d.accion_trama("alerta")
	validar(is_equal_approx(j.persecucion.alerta, 1.0), "«Alerta a 1» lo deja viéndolo")
	d.accion_trama("arena")
	for n in 60:
		j.tick(.1)
	validar(j.persecucion.arena == 1 or j.desvio.fase == "sab_deposito", "«Arena siguiente» pasa al depósito")
	d.accion_trama("susto_real")
	validar(d.aviso.text != "", "forzar un susto contesta qué hizo")
	await captura("trama")
	tecla(KEY_F1)
	await j.apagar_audio_de_prueba()
	print("DEV | fallos ", fallos)
	quit(int(fallos > 0))
