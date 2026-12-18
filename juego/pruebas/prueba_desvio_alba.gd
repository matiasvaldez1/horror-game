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
		set_meta(clave, "user://alba25_%d_%s.tmp" % [OS.get_process_id(), clave])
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


func ejecutar():
	await iniciar(false)
	d.datos = {"firmo_beto": true, "denuncia": true, "prueba": true, "patrulla": true}
	d.ir("amanecer", "umbral", true)
	verificar(d.texto("fijo") == Copy.t("accion.atender_fijo"), "atender aunque no miré el depósito")
	verificar(d.accion("fijo"), "teléfono primero")
	j.ui.aceptada.emit(0)
	verificar(d.paso == "reencuentro" and d.alba.entrando, "viene Sergio")
	await iniciar()
	verificar(d.paso == "reencuentro" and not d.alba.entrando, "al recargar ya llegó")
	verificar(
		d.accion("ventana") and j.ui.texto.text == Copy.t("parte_manana.sergio_pregunta_firma"), "pregunta por la firma"
	)
	j.ui.aceptada.emit(0)
	verificar(d.datos.declaro and j.ui.texto.text == Copy.t("parte_manana.sergio_pide_otra_hoja"), "rectificar")
	j.ui.aceptada.emit(0)
	verificar(d.paso == "firmar" and d.accion("servicio"), "inspección tardía")
	j.ui.aceptada.emit(0)
	await iniciar()
	verificar(
		d.paso == "firmar" and d.datos.declaro and d.datos.marco and not d.alba.accion("servicio"),
		"volver a la firma sin repetir el marco"
	)
	for caso in [
		["consulto", "parte_manana.sergio_recuerda_consulta", "parte_manana.sergio_asume_responsabilidad"],
		["denuncia", "parte_manana.sergio_menciona_denuncia", "parte_manana.sergio_pide_hora"],
		["robo", "parte_manana.sergio_pregunta_por_robo", "parte_manana.sergio_busca_candado"],
		["prueba", "parte_manana.sergio_ve_copia", "parte_manana.sergio_pide_escribir"],
		["firmo_beto", "parte_manana.sergio_pregunta_firma", "parte_manana.sergio_pide_otra_hoja"],
	]:
		for opcion in 2:
			d.datos = {caso[0]: true}
			d.ir("amanecer", "reencuentro", true)
			verificar(d.accion("sergio") and j.ui.texto.text == Copy.t(caso[1]), "pregunta " + caso[0])
			j.ui.aceptada.emit(opcion)
			var cierre: String = (
				caso[2]
				if opcion == 0
				else ("parte_manana.sergio_insiste" if caso[0] == "consulto" else "parte_manana.sergio_se_desliga")
			)
			verificar(d.datos.declaro == (opcion == 0) and j.ui.texto.text == Copy.t(cierre), "consecuencia " + caso[0])
			j.ui.aceptada.emit(0)
			verificar(d.paso == "firmar", "sin bloquear la firma")
	await j.apagar_audio_de_prueba()
	for ruta in [d.archivo(), get_meta(&"tn_archivo_ajustes"), get_meta(&"tn_ritmo")]:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("ALBA | fallos ", fallos)
	quit(int(fallos > 0))
