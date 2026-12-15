extends SceneTree
var j
var p
var o

func _initialize():
	call_deferred("correr")

func cuadros(n):
	for i in n:
		await physics_frame

func pararse(pos: Vector3, mira: Vector3):
	j.nico.position = pos + Vector3.UP * .002
	j.nico.velocity = Vector3.ZERO
	var rumbo: Vector3 = mira - (pos + Vector3.UP * j.nico.altura)
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)

func caso(nombre: String, desde: Vector3, mira: Vector3, fuerza: float, despues: Vector3, segundos: float):
	p.modo("libre")
	p._ganas = 999.0
	p._reponer = -1.0
	if o.mano:
		o.soltar(false)
	await cuadros(2)
	pararse(desde, mira)
	await cuadros(2)
	o.agarrar(p.pelota)
	await cuadros(15)
	pararse(desde, mira)
	await cuadros(1)
	o.carga = fuerza * .8
	o.tirar()
	await cuadros(30)
	j.nico.position = despues + Vector3.UP * .002
	var estados := []
	var ultimo := ""
	var t := 0.0
	var fuera := false
	var max_estado := {}
	var desde_t := 0.0
	var reapareció := false
	for i in int(segundos * 60):
		await physics_frame
		t += 1.0 / 60.0
		if p.estado != ultimo:
			estados.append("%s@%.0f" % [p.estado, t])
			ultimo = p.estado
			desde_t = t
		var r: Vector3 = p.raiz.position
		if absf(r.x) > 18.2 or r.z < -18.2 or r.z > 10.3:
			fuera = true
		if p.pelota.global_position.distance_to(p.CUCHA) < 1.0:
			reapareció = true
	var pb: Vector3 = p.pelota.global_position
	print("[", nombre, "] estados ", estados)
	print("[", nombre, "] pelota final ", pb, " freeze=", p.pelota.freeze, " alcanzable=", p._alcanzable(pb), " cucha=", reapareció, " perro=", p.raiz.position, " fuera=", fuera, " reponer=", p._reponer, " estado ", p.estado, " hace %.0f s" % (t - desde_t))

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	p = j.perro
	o = j.objetos
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(func():
		if j.pausa:
			j.poner_pausa(false))
	var args = OS.get_cmdline_user_args()
	var cuales = args[0] if args.size() > 0 else "ruta,campo,lejos,techo,gomeria,deposito,pueblo"
	for c in cuales.split(","):
		match c:
			"ruta":
				await caso("ruta", Vector3(0, 0, -15), Vector3(0, 2.5, -22), .5, Vector3(0, 0, -12), 120)
			"campo":
				await caso("campo", Vector3(-10, 0, -15), Vector3(-10, 4, -40), 1.0, Vector3(-5, 0, -12), 120)
			"lejos":
				await caso("lejos", Vector3(10, 0, -70), Vector3(10, 6, -80), 1.0, Vector3(0, 0, -12), 120)
			"techo":
				await caso("techo", Vector3(0, 0, -11), Vector3(0, 9, -6), 1.0, Vector3(0, 0, -13), 120)
			"gomeria":
				await caso("gomeria", Vector3(-14.34, 0, 1.9), Vector3(-13.6, .2, 5.0), .2, Vector3(-12, 0, -3), 120)
			"deposito":
				await caso("deposito", Vector3(7.28, 0, 2.12), Vector3(8.0, 0.2, 2.6), .1, Vector3(9.5, 0, -2), 200)
			"pueblo":
				await caso("pueblo", Vector3(50, 0, 30), Vector3(50, 2, 40), .6, Vector3(10, 0, -5), 400)
			"bano":
				await caso("bano", Vector3(11.26, 0, -2.36), Vector3(10.0, .2, -2.0), .1, Vector3(9, 0, -6), 120)
	await j.apagar_audio_de_prueba()
	quit(0)
