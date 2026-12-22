extends SceneTree
## Las copias del sobre de Julián, tomadas en el escenario y reveladas una vez, fuera del juego.
## godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 \
##     --script res://medicion/fotos_viernes.gd -- --sin-aspecto [--salida /tmp/copias]
const Ruta = preload("res://medicion/dias_dev.gd")
var j
var cam: Camera3D
var salida := "res://afiches"
var actor
var utileria := Node3D.new()


func _initialize():
	var args := OS.get_cmdline_user_args()
	if "--salida" in args:
		salida = args[args.find("--salida") + 1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(salida))
	RenderingServer.render_loop_enabled = false
	process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://copias_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	j.ajustes.calidad("Alta")
	Ruta.iniciar(j, Ruta.fila("mie_noche"))
	await create_timer(.6).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.ui.limpiar()
	j.cercania.forzar(true)
	j.acecho.banquina(false)
	for id in j.gente._actores:
		j.gente.ocultar(id)
	j.mundo.add_child(utileria)
	j.gente.set_process(false)
	actor = j.gente._actores.nico
	actor.mopa.hide()
	j.clima.intensidad = 0.
	j.clima.meta = 0.
	j.clima.rayos_automaticos = false
	cam = Camera3D.new()
	cam.cull_mask = j.nico.cam.cull_mask & ~(1 << 8)
	j.mundo.add_child(cam)
	cam.make_current()
	j.fondo.tranquera(true)
	await corriendo()
	await ventana()
	await pala()
	await surtidor()
	await casa()
	await j.apagar_audio_de_prueba()
	quit()


func foto(n: int, desde: Vector3, hacia: Vector3, angulo: float, inclinacion: float = 0.0):
	cam.position = desde
	cam.look_at(hacia)
	cam.rotate_object_local(Vector3.BACK, deg_to_rad(inclinacion))
	cam.fov = angulo
	j.nico.position = Vector3(desde.x, 0, desde.z)
	j.vista.size = Vector2i(1440, 960)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = j.vista.get_texture().get_image()
	print("Copia ", n, " ", img.get_size())
	img.resize(810, 540, Image.INTERPOLATE_LANCZOS)
	revelar(img, n)
	if img.save_webp(salida.path_join("foto_%d.webp" % n), true, .94) != OK:
		quit(1)
	for p in utileria.get_children():
		p.free()
	j.gente.ocultar("nico")
	j.perro.raiz.hide()


func luz(p: Vector3, color: Color, energia: float, radio: float):
	var foco := OmniLight3D.new()
	utileria.add_child(foco)
	foco.position = p
	foco.light_color = color
	foco.omni_range = radio
	foco.light_energy = energia
	return foco


func ubicar(posicion: Vector3, rumbo: float):
	j.gente.ubicar("nico", posicion, rumbo)
	actor.pelvis.position = Vector3(0, .887, 0)
	actor.pelvis.rotation = Vector3.ZERO
	for i in 2:
		actor.muslos[i].rotation = Vector3(-.09, 0., .08 * (2 * i - 1))
		actor.rodillas[i].rotation.x = .17
		actor.pies[i].rotation.x = -.08


func corriendo():
	j.desvio.luz.aspecto("tormenta", 0)
	var p := Vector3(3.1, 0, 16.4)
	var dir := Vector3(.46, 0, -.89)
	var rumbo := atan2(dir.x, dir.z)
	ubicar(p, rumbo)
	actor.pelvis.position.y = .84
	actor.cuerpo.rotation = Vector3(.31, .18, .08)
	actor.muslos[0].rotation.x = -1.03
	actor.rodillas[0].rotation.x = .87
	actor.muslos[1].rotation.x = .68
	actor.rodillas[1].rotation.x = 1.
	actor.brazos[0].rotation.x = .77
	actor.brazos[1].rotation.x = -.65
	actor.codos[0].rotation.x = -1.
	actor.codos[1].rotation.x = -1.2
	var perro = j.perro
	var origen := p + Vector3(1, 0, .5)
	perro.atar(origen - dir * 3., rumbo, "parado")
	perro.disparar(origen + dir * 6.)
	perro.raiz.show()
	for i in 61:
		perro._andar(1. / 60.)
		perro._cuerpo(1. / 60.)
		perro._patas(1. / 60.)
		perro._cola(1. / 60.)

	luz(p + Vector3(1, 2, -3), Color("ffb873"), 6., 6.).shadow_enabled = true
	luz(p + Vector3(-1, 3, 2), Color("a4c9ff"), .82, 6.)
	await foto(1, Vector3(-1.96, 1.24, 21.2), Vector3(3.6, 1.14, 16.6), 27., -2.7)


func ventana():
	j.desvio.luz.aspecto("noche", 0)
	ubicar(Vector3(1.33, 0, -3.49), PI - .33)
	actor.cuerpo.rotation.x = .3
	actor.cabeza.rotation.y = -.24
	actor.cabeza.rotation.x = -.12
	actor.codos[0].rotation.x = -2.22
	actor.brazos[0].rotation.x = -.37
	luz(Vector3(1.23, 1.76, -3.98), Color("fff1c5"), .24, 1.)
	actor.brazos[1].rotation.x = -.6
	actor.codos[1].rotation.x = -1.12
	await foto(2, Vector3(-.65, 1.26, -26), Vector3(1.32, 1.23, -4), 10.3, .55)


func pala():
	j.desvio.luz.aspecto("noche_cerrada", 0)
	var p := Vector3(5.95, 0, 9.42)
	ubicar(p, -2.23)
	actor.cabeza.rotation.y = .43
	actor.cabeza.rotation.x = .13
	actor.cuerpo.rotation = Vector3(.14, .17, 0.)
	actor.muslos[1].rotation.x = -.49
	actor.rodillas[1].rotation.x = .53
	var pala = j.cosas_nico.pala_cuerpo
	pala.show()
	j.cosas_nico._tierra.show()
	pala.global_transform = (
		actor.cuerpo.global_transform
		* Transform3D(Basis(Vector3.BACK, .71) * Basis(Vector3.RIGHT, 1.54), Vector3(-.01, .1, .32))
	)
	for i in 2:
		var lado := i * 2 - 1
		var meta: Vector3 = pala.to_global(Vector3(lado * .28, 0, 0))
		j.gente._alcanzar(actor, i, 1., actor.cuerpo.to_local(meta), Vector3(lado, -1., -.1))
	var desde := preload("res://dia_miercoles.gd").FLASH
	luz(desde, Color("f2f7ff"), 10.5, 7.).shadow_enabled = true
	await foto(3, desde, Vector3(5.84, 1., 9.84), 25., 2.8)
	pala.hide()


func surtidor():
	j.desvio.luz.aspecto("atardecer", 0)
	ubicar(Vector3(4.72, 0, -10.36), -1.4)
	actor.brazos[0].rotation.x = -.49
	actor.codos[0].rotation.x = -1.27
	actor.cabeza.rotation.x = .23
	luz(Vector3(4.06, 2.93, -12.3), Color("ffbd8b"), 1.3, 4.)
	var auto = j.acecho.auto()
	auto.show()
	auto.get_node("Conductor").hide()
	auto.position = j.acecho.ENFRENTE
	auto.rotation.y = j.acecho.RUMBO
	var ojo: Vector3 = auto.to_global(Vector3(-.33, .966, -.477))
	await foto(4, ojo, Vector3(4.22, 1.3, -10.2), 12.1, -.6)
	auto.hide()


func casa():
	j.desvio.luz.aspecto("tarde", 0)
	var auto = j.cosas_nico._auto
	auto.global_position = Vector3(59, 0, 100.6)
	auto.rotation.y = PI - .24
	var g = j.g
	# La persiana del dormitorio del prólogo, vista desde la vereda.
	var frente := Vector3(58.74, 1.45, 103.88)
	for i in 15:
		g.box(utileria, frente + Vector3(0, i * .071 - .51, 0), Vector3(1.32, .061, .06), "#54634a").rotation.x = -.1
	g.box(utileria, frente + Vector3(0, -.58, -.07), Vector3(1.96, .08, .23), "#aaa995")
	# La ligustrina y dos columnas de ladrillo en la entrada.
	for lado in [-1., 1.]:
		var base := Vector3(59.5 + 2.83 * lado, 0., 98.)
		g.box(utileria, base + Vector3(0, .5, 0), Vector3(.26, 1., .26), "#975641")
		g.box(utileria, base + Vector3(0, 1., 0), Vector3(.31, .07, .31), "#a99f8b")
		g.box(utileria, base + Vector3(2. * lado, .24, 0), Vector3(4., .48, .17), "#957961")
		for i in 14:
			var alto := .76 + .095 * sin(i * 2.)
			g.box(utileria, base + Vector3((.3 + i * .34) * lado, alto * .5, .38), Vector3(.42, alto, .49), "#475831").rotation.z = (
				sin(i * .65) * .12
			)
	await foto(5, Vector3(62, 1.59, 90), Vector3(60, 1.52, 103), 26.3, .6)


## Revelado en la copia, sin un shader ni un viewport adicional en la partida.
## La primera quedó corrida, la tercera lleva flash frontal. El grano de luminancia
## se nota más en los medios tonos. La densidad en el borde cae como en la lente.
func revelar(img: Image, n: int):
	var azar := RandomNumberGenerator.new()
	azar.seed = 606 + n
	var tam := img.get_size()
	var halo := Image.create_from_data(tam.x, tam.y, false, img.get_format(), img.get_data())
	halo.resize(62, 42, Image.INTERPOLATE_BILINEAR)
	halo.resize(tam.x, tam.y, Image.INTERPOLATE_BILINEAR)
	var exposicion: float = [0., 1.28, 1.07, 1.15, 1.13, 1.02][n]
	var grano := .028 if n <= 3 else .018
	for y in tam.y:
		var v: float = (y - tam.y * .5) / (tam.y * .5)
		for x in tam.x:
			var u: float = (x - tam.x * .5) / (tam.x * .5)
			var c := img.get_pixel(x, y)
			if n == 1:
				c = c.lerp(img.get_pixel(mini(x + 3, tam.x - 1), mini(y + 1, tam.y - 1)), .32)
			var r2 := v * v + u * u
			var luz := halo.get_pixel(x, y)
			var velo := smoothstep(.34, .9, luz.get_luminance()) * .115
			var borde := 1. - .23 * r2 - .062 * r2 * r2
			var densidad := maxf(.25, borde) * exposicion
			var ruido := azar.randfn(0., grano) * (.45 + .55 * sin(PI * c.get_luminance()))
			var gris := c.get_luminance()
			var base := Color(gris, gris, gris)
			c = base.lerp(c, .85) * densidad
			c.r += ruido + velo + .028
			c.g += ruido + velo * .81 + .023
			c.b += ruido + velo * .54 + .037
			c.a = 1.
			img.set_pixel(x, y, c.clamp())
