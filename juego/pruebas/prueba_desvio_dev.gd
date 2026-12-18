extends "res://pruebas/prueba_dev.gd"
## F1 desde portada, saltos de El Desvío por ratón y protección del guardado.


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://desvio_dev_%d_%s.cfg" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_packed(juego)
	await esperar_escena()
	var archivo: String = j.desvio.archivo()
	var centinela := ConfigFile.new()
	centinela.set_value("ruta", "partida", {"version": 2})
	centinela.save(archivo)
	var anterior := FileAccess.get_file_as_string(archivo)
	tecla(KEY_F1)
	boton(d.ver)
	for i in d.DesvioDev.ESCENAS.size():
		var fila: Array = d.DesvioDev.ESCENAS[i]
		var hora: String = j.desvio.HORAS[fila[0]]
		validar(d.destinos[i].text.begins_with(hora), "hora del botón " + fila[2])
		boton(d.destinos[i])
		if i in [14, 15]:
			boton(d.boton_flecha)
		if i in [18, 19]:
			boton(d.boton_patrulla)
		boton(d.saltar)
		if paused:
			printerr("No salió del panel de saltos")
			quit(1)
			return
		await esperar_escena()
		await physics_frame
		await physics_frame
		var ep = j.desvio
		validar(ep.activo and j.historia.ensayo and d.visor.visible, "ensayo " + fila[2])
		validar(ep.fase == fila[0] and ep.paso == fila[1], "fase y paso " + fila[2])
		validar(j.hud.reloj.text == hora and j.ui.modo == "", "inicio " + fila[2])
		validar(j.tareas.obligatorias("turno") == (i >= 6), "tareas " + fila[2])
		validar(j.tareas.hecho.tanques == (i >= 9), "tanques " + fila[2])
		validar(ep.ruta.corregido == (i >= 15), "flecha " + fila[2])
		validar(ep.datos.get("patrulla", false) == (i >= 19), "patrulla " + fila[2])
		ep.guardar()
		validar(FileAccess.get_file_as_string(archivo) == anterior, "guardado " + fila[2])
		tecla(KEY_F1)
		validar(d.elegida == i, "escena seleccionada " + fila[2])
		validar(d.objetivo.text == ep.meta() and not ep.meta().is_empty(), "objetivo " + fila[2])
		var focos := {
			0: "sergio",
			1: "vec_kiosquera",
			2: "desvio_auxilio",
			6: "hombre",
			7: "desvio_cartel",
			9: "cliente",
			11: "mariana",
			13: "desvio_cartel",
			15: "fijo",
			17: "desvio_auxilio",
			22: "planilla_relevo"
		}
		if focos.has(i):
			validar(d.ultima_mira == focos[i], "mira de " + fila[2])
		if i == 8:
			d.viaje("Caja")
			validar(not paused and ep.activo and ep.fase == fila[0], "viaje conserva episodio")
			tecla(KEY_F1)
		print("Salto ", fila[2], "  ", d.ultima_mira)
	j.desvio.terminar()
	validar(FileAccess.get_file_as_string(archivo) == anterior, "guardado protegido al terminar")
	await j.apagar_audio_de_prueba()
	for ruta in [archivo, get_meta(&"tn_archivo_ajustes"), get_meta(&"tn_partida"), get_meta(&"tn_ritmo")]:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("DESVÍO DEV | errores=", fallos)
	quit(1 if fallos else 0)
