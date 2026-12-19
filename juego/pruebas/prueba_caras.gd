extends SceneTree
## Primeros planos de los personajes que tienen cara de foto, para revisarlas.
## Con ventana guarda /tmp/turno_cara_<id>.png. Sin ventana solo verifica que carguen.
## El elenco de «Ahora no» tiene que estar: Julián (hombre), Camila (mariana, seca y empapada), doña Irma
## (vec_peaton) y Sergio. Todos ocultos en el árbol desde la carga.
const Arnes = preload("res://pruebas/arnes.gd")
const ELENCO := ["hombre", "mariana", "vec_peaton", "sergio"]
var fallos := 0


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ  ", texto)


func _initialize():
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	while j.carga:
		await process_frame
	# Dentro de la campaña (en ensayo, sin guardar): la gente del pueblo, doña Irma entre ella, se monta ahí.
	await Arnes.campana(j, false, true)
	Arnes.aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	j.prueba = true
	await create_timer(1.0).timeout
	j.hud.visible = false
	var g = j.gente
	# Todos los que tienen cara de foto, sean quienes sean en la campaña.
	var con_cara: Array = g._actores.keys().filter(func(k): return FileAccess.file_exists("res://caras/" + k + ".png"))
	for id in ELENCO:
		ver(g._actores.has(id), "falta el actor " + id)
		ver(id in con_cara, id + " no tiene cara de foto")
		if g._actores.has(id):
			var a = g._actores[id]
			# Sergio atiende la caja; Julián y Camila no se ven hasta que el día los pide.
			ver(a.raiz.is_inside_tree(), id + " no está en el árbol")
			ver(id == "sergio" or id == "vec_peaton" or not a.raiz.visible, id + " no está oculto desde la carga")
			ver(a.foto != null and a.cara != null, id + " no cargó su cara")
	ver(not g._actores.has("ruben"), "Rubén se fue del elenco")
	var camila = g._actores.get("mariana")
	if camila:
		ver(camila.fotos.has("seca") and camila.fotos.has("empapada"), "Camila no tiene las dos caras")
		ver(camila.fotos.get("seca") != camila.fotos.get("empapada"), "las dos caras de Camila son la misma textura")
		# La misma cara: los ojos y la boca, en el mismo lugar de las dos imágenes.
		var seca: Image = camila.fotos.seca.get_image()
		var mojada: Image = camila.fotos.empapada.get_image()
		ver(seca.get_size() == mojada.get_size(), "las dos caras de Camila no miden lo mismo")
	if g._actores.has("vec_peaton"):
		ver(g._actores.vec_peaton.pelo == g.VESTUARIO.vec_peaton.pelo, "doña Irma no es canosa")
	for id in con_cara:
		var foto := FileAccess.file_exists("res://caras/" + id + ".png")
		var cara = g._actores[id].cabeza.get_node_or_null("Cara")
		if foto and cara == null:
			fallos += 1
			printerr("FALLÓ  falta la máscara de ", id)
		for k in con_cara:
			g.ocultar(k)
		g.ubicar(id, Vector3(1.0, 0, -1.2), -.21)
		j.nico.position = Vector3(.82, .02, -.35)
		g.mirar(id, j.nico.cam)
		await create_timer(1.2).timeout
		var hacia: Vector3 = g.cabeza_global(id) - j.nico.cam.global_position
		j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
		j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
		j.nico.cam.fov = 30
		await process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/turno_cara_" + id + ".png")
		print(id, "  foto ", "sí" if foto else "no")
		if id == "mariana" and DisplayServer.get_name() != "headless":
			g.variante(id, "empapada")
			await create_timer(.3).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/turno_cara_mariana_empapada.png")
			g.variante(id, "seca")
	print("CARAS | fallos ", fallos)
	j.desvio.detener()
	await j.apagar_audio_de_prueba()
	await create_timer(.2).timeout
	quit(0 if fallos == 0 else 1)
