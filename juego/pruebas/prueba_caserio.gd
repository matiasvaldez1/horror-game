extends SceneTree
## El pueblo de la 3.0 (caserio.gd): las casas de enfrente con gente adentro, el poste de tablas frente a la
## estación, la granja, las tablas del puesto de picadas, el campanario, la antena de la FM, el monte, las
## sierras del cielo y el lugar de la laguna. Además de los casos armados, llega a cada cosa nueva caminando
## como un jugador y la apunta con la mira, y deja a un jugador perdido caminar al azar alrededor de todo lo
## nuevo: no se puede quedar trabado en un sólido ni salir de lo caminable, y el monte nunca se alcanza.
## Con ventana guarda capturas en capturas/3.0/pueblo/.
const Copy = preload("res://copy.gd")
const Caserio = preload("res://caserio.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var fallos := 0
var j
var d
var af
var c
var grafica := false
var carpeta := ""

## Cómo llega un jugador a cada cosa que se usa: [id, desde dónde sale, por dónde pasa..., parada, adónde mira].
const LLEGADAS := [
	["af_frente", [Vector3(8, 0, -21), Vector3(8, 0, -27.6)], Vector3(8, 2.3, -29.5)],
	["af_granja", [Vector3(50, 0, 14), Vector3(51.8, 0, 12.2)], Vector3(53.7, 1.35, 12.2)],
	["af_tablas", [Vector3(50, 0, 21.15), Vector3(47.3, 0, 21.15)], Vector3(45.5, .85, 21.15)],
	["af_campanario", [Vector3(72, 0, 76.5), Vector3(81.0, 0, 76.4), Vector3(81.0, 0, 74.6)], Vector3(82.2, 1.3, 74.6)],
	[
		"enfrente_puerta",
		[Vector3(-22, 0, -25), Vector3(-22, 0, -34.5), Vector3(-50, 0, -36.2), Vector3(-56.1, 0, -35.8)],
		Vector3(-56.1, 1.1, -37.05)
	],
	[
		"enfrente_puerta",
		[Vector3(66, 0, -25), Vector3(66, 0, -33), Vector3(75.08, 0, -36.2)],
		Vector3(75.08, 1.1, -37.55)
	],
	[
		"enfrente_puerta",
		[Vector3(-22, 0, -25), Vector3(-22, 0, -34.5), Vector3(-18.46, 0, -39.0)],
		Vector3(-18.46, 1.1, -40.75)
	],
	[
		"enfrente_puerta",
		[
			Vector3(-22, 0, -25),
			Vector3(-22, 0, -34.5),
			Vector3(-19, 0, -37),
			Vector3(19.91, 0, -37),
			Vector3(19.91, 0, -39.0)
		],
		Vector3(19.91, 1.1, -40.75)
	],
]


func _initialize():
	grafica = DisplayServer.get_name() != "headless"
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://caserio_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func pararse(p: Vector3):
	j.nico.position = Vector3(p.x, .002, p.z)
	j.nico.velocity = Vector3.ZERO
	if j.vista.get_camera_3d() != j.nico.cam:
		j.nico.cam.make_current()
	c.barrer()
	await physics_frame
	await physics_frame


func mirar_a(p: Vector3):
	var desde: Vector3 = j.nico.cam.global_position
	var rumbo: Vector3 = p - desde
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Camina en línea recta con la cápsula de Nico. Devuelve false si algo lo frena.
func caminar(meta: Vector3) -> bool:
	for i in int(j.nico.position.distance_to(meta) / .05) + 60:
		var falta: Vector3 = meta - j.nico.position
		falta.y = 0
		if falta.length() < .05:
			return true
		var hit = j.nico.move_and_collide(falta.limit_length(.05))
		if hit and hit.get_normal().y < .5:
			return false
	return false


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	# Con ventana el mundo se arma de a pedazos detrás de la barra de carga.
	while current_scene.carga:
		await process_frame
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	await Arnes.campana(j)
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	af = j.afueras
	c = j.cercania
	var cas = af.caserio
	carpeta = ProjectSettings.globalize_path("res://").path_join("../capturas/3.0/pueblo")
	if grafica:
		DirAccess.make_dir_recursive_absolute(carpeta)

	# --- Armado ---
	verificar(cas != null and cas.get_parent() == af, "afueras arma el caserío")
	verificar(cas.ventanas.size() == Caserio.CASAS.size() + Caserio.RANCHOS.size(), "ventanas habitadas")
	for id in ["enfrente_0", "enfrente_1", "ranchos", "campanario"]:
		verificar(c.sectores.has(id), "sector " + id)
	for id in ["enfrente", "campanario"]:
		verificar(c.miradores.has(id), "mirador " + id)
	for id in ["frente_tala", "frente_kiosco", "frente_miel", "frente_picadas", "granja_tala", "tablas_precio"]:
		var cartel: Node = af.get_node_or_null("Cartel_" + id)
		verificar(cartel != null, "cartel " + id)
		if cartel:
			verificar(String(cartel.get_meta("leyenda")).strip_edges() != "", "el cartel %s dice algo" % id)
	for id in ["af_frente", "af_granja", "af_tablas", "af_campanario"]:
		verificar(af.TEXTOS.has(id) and af.accion(id), "se lee " + id)
	var sky: ShaderMaterial = d.luz._cielo.sky_material if d.luz._cielo else null
	verificar(sky != null and "cresta" in sky.shader.code, "las sierras van en el cielo")

	# --- Monte: fuera de lo caminable, lejos de la laguna y de la ruta ---
	var montes: Array = cas.find_children("monte*", "MultiMeshInstance3D", false, false)
	verificar(montes.size() >= Caserio.MONTE.size() * 2, "monte en franjas")
	verificar(cas.arboles > 300, "monte tupido (%d árboles)" % cas.arboles)
	var adentro := 0
	for m in montes:
		verificar(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "el monte no proyecta")
	for q in cas.monte_puntos:
		var p := Vector3(q.x, 0, q.y)
		if af.dentro(p) or Caserio.LAGUNA.grow(4).has_point(q) or absf(p.z + 23) < 9:
			adentro += 1
			if adentro <= 3:
				printerr("  árbol en ", p)
	verificar(adentro == 0, "%d árboles en lo caminable, la laguna o la ruta" % adentro)
	verificar(not af.dentro(Vector3(84, 0, 162)), "el agua de la laguna no es caminable")

	# --- La casa del oeste, la de la tele, es la de doña Irma (rutinas.gd) ---
	var rut = d.vida.rutinas
	var su_puerta: Vector3 = cas._puerta(0)
	verificar(cas.ventanas[0].tele and cas.ventanas[0].trasnoche, "la casa del oeste es la de la tele prendida")
	verificar(
		Vector2(rut.IRMA_CASA.x - su_puerta.x, rut.IRMA_CASA.z - su_puerta.z).length() < 1.5,
		"doña Irma sale a su galería, frente a la puerta"
	)
	verificar(rut.IRMA_CASA.z > su_puerta.z + .5, "del lado de la ruta, no adentro de la pared")
	verificar(
		af.dentro(rut.IRMA_CASA) and af.dentro(rut.IRMA_ATADERO), "la galería y el poste del perro, en lo caminable"
	)
	verificar(rut.IRMA_ATADERO.distance_to(rut.IRMA_CASA) < 6.0, "el perro queda atado al lado de la puerta")

	# --- Llegar a cada cosa caminando y apuntarla con la mira ---
	var casas_vistas := {}
	for l in LLEGADAS:
		var id: String = l[0]
		var camino: Array = l[1]
		await pararse(camino[0])
		var llego := true
		for p in camino.slice(1):
			if not caminar(p):
				llego = false
				verificar(false, "camino cortado hacia %s (%s) desde %s" % [p, id, j.nico.position])
				break
		if not llego:
			continue
		await physics_frame
		mirar_a(l[2])
		await physics_frame
		var blanco = j.nico.apuntar(null)
		verificar(
			blanco is Area3D and blanco.get_meta("id", "") == id,
			"la mira encuentra %s desde %s" % [id, j.nico.position]
		)
		if blanco is Area3D and blanco.has_meta("casa"):
			casas_vistas[blanco.get_meta("casa")] = true
			j.blanco = blanco
			verificar(af.accion(id), "golpear " + id)
	verificar(casas_vistas.size() == Caserio.CASAS.size() + Caserio.PUERTAS_RANCHO.size(), "todas las puertas")

	# --- Las casas de enfrente de noche ---
	cas._golpes.clear()
	Arnes.momento(j, "noche")
	await pararse(Vector3(0, 0, -6))
	verificar(
		c.activo("ranchos") and c.activo("enfrente_0") and c.activo("enfrente_1"), "desde el playón se ve enfrente"
	)
	verificar(cas._noche() > .5, "de noche el alumbrado está prendido")
	var vistos := {}
	var asomos := 0
	for i in 600:
		cas._process(.25)
		for k in cas.ventanas.size():
			var v = cas.ventanas[k]
			if v.silueta.visible:
				vistos[k] = true
			if v.modo == "asoma":
				asomos += 1
	verificar(vistos.size() == cas.ventanas.size(), "en 150 s se mueve alguien en cada ventana (%d)" % vistos.size())
	verificar(asomos > 0, "alguien corre la cortina para mirar")
	for v in cas.ventanas:
		if v.luz:
			verificar(v.luz.material_override != cas._apagada, "de noche la ventana tiene luz")
	cas.golpear(1)
	cas._process(.1)
	verificar(cas.ventanas[1].luz.material_override == cas._apagada, "golpear de noche apaga la luz")
	for i in 400:
		cas._process(.25)
	verificar(cas.ventanas[1].luz.material_override != cas._apagada, "al rato vuelve la luz")
	cas.golpear(1)
	cas.golpear(1)
	verificar(cas._golpes[1] == 3, "tres golpes")
	# La antena titila de noche.
	var cambios := 0
	var antes: bool = cas.antena.visible
	for i in 40:
		cas._process(.1)
		if cas.antena.visible != antes:
			cambios += 1
			antes = cas.antena.visible
	verificar(cambios >= 2, "la luz roja de la antena titila")

	# Ya acostados: la del molino se apaga, la de la tele sigue.
	Arnes.momento(j, "madrugada")
	await pararse(Vector3(0, 0, -6))
	var desvelos := 0
	for i in 2400:
		cas._process(.25)
		if cas.ventanas[1].modo == "desvelo":
			desvelos += 1
	verificar(cas.ventanas[0].luz.material_override != cas._apagada, "la tele sigue prendida a la madrugada")
	verificar(desvelos > 0, "la casa del molino se desvela alguna vez")
	verificar(not cas.al_aire.visible, "la FM no está al aire de madrugada")

	# --- De día ---
	Arnes.momento(j, "dia")
	await pararse(Vector3(0, 0, -6))
	for i in 10:
		cas._process(.25)
	verificar(cas._noche() < .5, "de día")
	for v in cas.ventanas:
		if v.luz:
			verificar(v.luz.material_override == cas._apagada, "de día las ventanas no brillan")
	verificar(not cas.antena.visible, "de día la antena no titila")
	verificar(cas.al_aire.visible, "de día la FM está al aire")
	cas.golpear(0)

	# --- La campana ---
	cas.campana()
	cas._process(.4)
	verificar(absf(cas.campana_nodo.rotation.x) > .05, "la campana se hamaca")
	for i in 80:
		cas._process(.25)
	verificar(absf(cas.campana_nodo.rotation.x) < .02, "y se queda quieta")

	# --- Lejos, lo de enfrente se apaga ---
	await pararse(Vector3(67, 0, 76))
	verificar(not c.activo("ranchos") and not c.activo("enfrente_0"), "desde la plaza lo de enfrente no gasta")
	verificar(c.activo("campanario"), "desde la plaza la campana está")

	# --- Un jugador perdido: camina al azar alrededor de todo lo nuevo ---
	var azar := RandomNumberGenerator.new()
	azar.seed = 31106
	var trabado := 0
	var afuera := 0
	var focos := [
		Caserio.POSTE + Vector3(0, 0, 2),
		Caserio.GRANJA + Vector3(-2, 0, 0),
		Caserio.TABLAS + Vector3(2, 0, 0),
		Caserio.CAMPANARIO + Vector3(-2.5, 0, 0),
		Vector3(-54, 0, -35.5),
		Vector3(77, 0, -36),
		Vector3(-17, 0, -38.5),
		Vector3(0, 0, -72),
		Vector3(120, 0, 130),
	]
	for foco in focos:
		await pararse(foco)
		var dir := Vector3.FORWARD.rotated(Vector3.UP, azar.randf() * TAU)
		for paso in 900:
			var hit = j.nico.move_and_collide(dir * .08)
			if hit and hit.get_normal().y < .5 or azar.randf() < .01:
				dir = Vector3.FORWARD.rotated(Vector3.UP, azar.randf() * TAU)
			if paso % 150 == 0:
				var libre := false
				for k in 8:
					if not j.nico.test_move(
						j.nico.global_transform, Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8) * .1
					):
						libre = true
						break
				if not libre:
					trabado += 1
			if not af.dentro(j.nico.position):
				afuera += 1
	verificar(trabado == 0, "el jugador perdido no queda encajado (%d)" % trabado)
	verificar(afuera == 0, "el jugador perdido no sale de lo caminable (%d)" % afuera)

	if grafica:
		await capturas(cas)
	await j.apagar_audio_de_prueba()
	print("prueba_caserio: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)


## [nombre, momento del día (Arnes.MOMENTOS), desde, hacia]
const FOTOS := [
	["poste_de_dia", "dia", Vector3(6.5, 1.65, -12), Vector3(8, 2.6, -29.7)],
	["enfrente_de_dia", "dia", Vector3(1, 1.65, -9), Vector3(10, 2.2, -42)],
	["enfrente_de_noche", "noche", Vector3(1, 1.65, -9), Vector3(4, 2.0, -42)],
	["casa_oeste_noche", "noche_cerrada", Vector3(-46, 1.65, -26), Vector3(-53, 1.6, -38)],
	["casa_molino", "tarde", Vector3(86, 1.65, -27), Vector3(77, 2.0, -40)],
	["granja", "dia", Vector3(48.5, 1.65, 8.5), Vector3(53.8, 1.4, 12.2)],
	["tablas", "dia", Vector3(49, 1.65, 23.5), Vector3(45.2, .8, 21.1)],
	["campanario", "tarde", Vector3(68, 1.65, 82), Vector3(83.4, 6.0, 74.6)],
	["sierras_manana", "manana", Vector3(-5, 1.65, -27), Vector3(-60, 3.0, -120)],
	["sierras_atardecer", "atardecer", Vector3(-5, 1.65, -27), Vector3(-80, 3.0, -100)],
	["monte_sur", "mediodia", Vector3(50, 1.65, 128), Vector3(60, 2.0, 190)],
	["antena_noche", "noche_cerrada", Vector3(51, 1.65, 18), Vector3(70, 8.5, 47.5)],
]


func capturas(cas):
	for f in FOTOS:
		Arnes.momento(j, f[1])
		await pararse(f[2])
		j.nico.cam.position.y = f[2].y
		mirar_a(f[3])
		# La baliza titila cada 1,6 s: 40 cuadros a 30 por segundo después cae en la parte prendida.
		cas._t = .37
		for i in 40:
			await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = j.vista.get_texture().get_image()
		img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_BILINEAR)
		var ruta := carpeta.path_join(f[0] + ".png")
		img.save_png(ruta)
		print("  captura ", ruta)
