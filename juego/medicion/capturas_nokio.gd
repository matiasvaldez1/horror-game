extends SceneTree
## Revisión visual del Nokio y de la libreta de cuatro secciones. Desde la raíz, con ventana:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_nokio.gd
## Cambiar el destino con -- --salida /tmp/nokio
const Copy = preload("res://copy.gd")
const Charlas = preload("res://charlas.gd")
var salida := "/tmp/nokio"
var fallos := 0
var j


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Las capturas requieren un dispositivo gráfico")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var i := args.find("--salida")
	if i >= 0 and i + 1 < args.size():
		salida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://capturas_nokio_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func foto(nombre: String):
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty() or imagen.save_png(salida.path_join(nombre + ".png")) != OK:
		fallos += 1
		printerr("FALLÓ ", nombre)


func ejecutar():
	create_timer(60.0).timeout.connect(func(): quit(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	var c = j.celular
	c.abrir()
	c._cambiar("menu")
	for n in 5:
		c._mover(1)
	await foto("01_menu")
	c._cambiar("tono")
	await foto("02_tono")
	c._cambiar("viborita")
	for n in 30:
		c.avanzar_vibora()
	await foto("03_viborita")
	j.cerrar()
	d.ir("comprobar", "revisar", true)
	d.datos.nokio_luz = true
	j.nico.global_position = Vector3(3, 0, -9)
	await create_timer(1.0).timeout
	await foto("04_linterna")
	d.datos.nokio_luz = false
	d.datos.charlas = {"inicio": ["10:37", "Sergio"], "fotos": ["11:12", "Elvira"], "vial": ["17:20", "Beto"]}
	d.datos.pregunto_chata = true
	j.libreta.charlas(j)
	await foto("05_conversaciones")
	j.cerrar()
	c.abrir()
	c._cambiar("menu")
	await foto("06_noche")
	print("Capturas en ", salida, " · ", fallos, " fallos")
	quit(int(fallos > 0))
