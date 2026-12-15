extends SceneTree
var j
var carpeta := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/afuera"

func _initialize():
	call_deferred("correr")

func foto(nombre):
	if DisplayServer.get_name() == "headless":
		return
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = j.vista.get_texture().get_image()
	img.save_png(carpeta + "/" + nombre + ".png")
	print("captura ", carpeta + "/" + nombre + ".png")

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(func():
		if j.pausa:
			j.poner_pausa(false))
	var pel = j.perro.pelota
	j.nico.position = Vector3(0, .02, -12)
	await physics_frame
	j.objetos.agarrar(pel)
	for i in 20:
		await physics_frame
	j.nico.cam.rotation.x = -.35
	await foto("mano_playon")
	print("playon: en mano=", j.objetos.mano == pel, " visible_en_arbol=", pel.is_visible_in_tree(), " objetos.visible=", j.objetos.visible)
	j.nico.position = Vector3(50, .02, 60)
	j.nico.rotation.y = 0
	for i in 40:
		await physics_frame
	j.nico.cam.rotation.x = -.35
	await foto("mano_pueblo")
	print("pueblo: en mano=", j.objetos.mano == pel, " visible_en_arbol=", pel.is_visible_in_tree(), " objetos.visible=", j.objetos.visible, " prompt/rotulo mano='", j.hud.texto.text, "'")
	# soltarla en el pueblo y apuntarle
	j.objetos.soltar(true)
	for i in 60:
		await physics_frame
	var b: Vector3 = pel.global_position
	var desde: Vector3 = j.nico.cam.global_position
	var rumbo := b - desde
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	for i in 3:
		await physics_frame
	await foto("suelta_pueblo")
	print("pueblo suelta en ", b, ": visible_en_arbol=", pel.is_visible_in_tree(), " apuntar=", j.nico.apuntar() == pel, " blanco=", j.blanco == pel)
	await j.apagar_audio_de_prueba()
	quit(0)
