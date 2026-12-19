extends SceneTree
## Las vistas de la maqueta del relieve (docs/diseno/RELIEVE-4.1.md §7): misma cámara y misma hora en cada
## corrida, para comparar el mundo de hoy (`--sin-relieve`) con la maqueta. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_relieve.gd -- --sin-presentar --salida <carpeta>
##     [--sin-relieve] [--aspecto Sobrio] [--calidad Alta] [--solo mirador,caja] [--horas tarde,noche] [--planta]
##     [--niebla .55]  (la niebla por ese factor, para decidir si de tarde se aclara: va a <con|sin>_niebla)
##     [--cerros 1.5]  (los cerros de fondo por ese factor de altura: va a con_cerros)
## Guarda <salida>/<con|sin>/<hora>_<vista>.png con la ventana del juego (1152x648) tal como sale, sin el
## HUD, y los controles (lo que no tiene que cambiar) en <salida>/control/<con|sin>/. Con --planta suma
## dos vistas cenitales (<salida>/<con|sin>/planta.png, el mapa entero, y planta_oeste.png, el campo del
## oeste de cerca) con sus medidas (planta.json, planta_oeste.json) para rotular el plano.
const Ruta = preload("res://medicion/dias_dev.gd")
const Relieve = preload("res://relieve.gd")
const Afueras = preload("res://afueras.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")

## Las horas son tramos de «Ahora no»: la tarde del miércoles, el atardecer del jueves y la noche del viernes.
const HORAS := {"tarde": "mie_turno", "atardecer": "jue_turno", "noche": "vie_sola"}
## [nombre, desde, hacia, horas]. La altura de `desde` va sobre el terreno (1,6 son los ojos de Nico).
const VISTAS := [
	["caja", Vector3(-.16, 1.6, 3.72), Vector3(2, 1.6, -40), "tarde,atardecer,noche"],
	["playon_enfrente", Vector3(2, 1.6, -14), Vector3(-6, 1.4, -45), "tarde,noche"],
	["playon_oeste", Vector3(-6, 1.6, -6), Vector3(-66, 5, .6), "tarde,atardecer,noche"],
	["portillo", Vector3(-15.5, 1.6, -.6), Vector3(-45, 4.2, .5), "tarde"],
	["subida", Vector3(-36, 1.6, .3), Vector3(-66, 6.6, .6), "tarde"],
	["mirador", Vector3(-65, 1.6, .6), Vector3(0, 2, -6), "tarde,atardecer,noche"],
	["mirador_auto", Vector3(-65, 1.6, .6), Vector3(-9, .7, -26.8), "tarde,noche"],
	["mirador_oeste", Vector3(-65, 1.6, .6), Vector3(-112, 5, -14), "tarde"],
	["bajada", Vector3(-70, 1.6, .7), Vector3(-90, 1.5, 2.5), "tarde"],
	["bajo", Vector3(-84.8, 1.6, 7.2), Vector3(-88.5, .6, -6), "tarde"],
	["playon_morro", Vector3(-12, 1.6, -13), Vector3(-116, 9, 4), "tarde,atardecer"],
	["playon_noroeste", Vector3(-10, 1.6, -15), Vector3(-84, 4, -56), "tarde"],
	["ruta_abra", Vector3(-40, 1.6, -21.2), Vector3(-140, 5, -23), "tarde"],
	["bajo_sur", Vector3(-83, 1.6, -9), Vector3(-88, 2.5, 8), "tarde"],
	["ruta_oeste", Vector3(-90, 1.6, -21.2), Vector3(0, 2.5, -8), "tarde"],
	["ruta_este", Vector3(95, 1.6, -24.8), Vector3(-10, 2.5, -12), "tarde"],
	["calle_pueblo", Vector3(50, 1.6, 30), Vector3(0, 4, -10), "tarde"],
	["arroyo_enfrente", Vector3(-82, 1.6, -50), Vector3(-72, 3, -96), "tarde"],
	["campo_enfrente", Vector3(-22, 1.6, -34), Vector3(-80, 5, -84), "tarde"],
	["enfrente_este", Vector3(-22, 1.6, -34), Vector3(70, 4, -90), "tarde"],
]
## Lo que no tiene que cambiar: el fondo de la persecución, el plano «entrega», la fuga y la portada.
const CONTROLES := [
	["tajamar", Vector3(-43.0, 1.6, 52.4), Vector3(-54.0, .4, 46.0), "tarde,noche"],
	["desde_el_agua", Vector3(-51.4, 1.6, 54.0), Vector3(-45.4, 1.2, 44.0), "tarde"],
	["pajonal", Vector3(-47.0, 1.6, 53.0), Vector3(-43.0, .6, 57.0), "tarde"],
	["orilla_sur_al_morro", Vector3(-58, 1.6, 60.5), Vector3(-116, 6, 8), "tarde,noche"],
	["paredon_al_oeste", Vector3(-46.6, 1.6, 50), Vector3(-74, 1.0, 47), "tarde,noche"],
	["orilla_norte_a_la_boca", Vector3(-66, 1.6, 37.6), Vector3(-76, .2, 42), "tarde"],
	["claro", Vector3(-6.6, 1.6, 40.5), Vector3(-3.6, .2, 45.2), "tarde"],
	["claro_a_estacion", Vector3(-6.0, 1.6, 45.5), Vector3(0.0, 3.0, 0.0), "tarde"],
	["claro_al_oeste", Vector3(-6.0, 1.6, 44.0), Vector3(-80, 3.0, 20), "tarde"],
	["bifurcacion", Vector3(-6.0, 1.6, 24.4), Vector3(-10.0, 1.2, 29.0), "tarde"],
	["sendero_al_oeste", Vector3(-8.0, 1.6, 26.0), Vector3(-60, 3, 14), "tarde"],
	["llegada", Vector3(-39.0, 1.6, 50.0), Vector3(-48.0, 1.0, 51.5), "tarde"],
	["desde_el_playon", Vector3(-10.0, 1.6, 4.0), Vector3(-14.0, 2.0, 30.0), "tarde"],
	["entrega", Vector3(-8.5, 1.2, -7.5), Vector3(-55.2, 1.0, -35.2), "tarde"],
	["fuga", Vector3(-9, 1.6, -2), Vector3(-114, .7, -24.8), "tarde,noche"],
	["fondo_del_playon", Vector3(-17, 1.6, 9), Vector3(-114, .7, -24.8), "tarde"],
	# Los planos de la portada que miran hacia afuera (titulo.PLANOS), con la cámara de Nico.
	["portada_1", Vector3(-15.4, 1.6, -32.0), Vector3(-4.6, 2.4, -12.0), "tarde,noche"],
	["portada_2", Vector3(-11.8, .55, -15.2), Vector3(-4.6, 1.3, -9.6), "noche"],
	["portada_4", Vector3(-19.0, 1.3, -18.4), Vector3(-2.0, 1.3, -25.8), "noche"],
	["portada_llegada", Vector3(-4.5, 1.6, -19.8), Vector3(-.7, 1.5, -6.2), "noche"],
]

var j
var salida := "../capturas/4.1/relieve"
var calidad := "Alta"
var solo := ""
var horas := "tarde,atardecer,noche"
var modo := "con"
var niebla := 1.0


func _initialize():
	salida = _arg("--salida", salida)
	calidad = _arg("--calidad", calidad)
	solo = _arg("--solo", "")
	horas = _arg("--horas", horas)
	modo = "sin" if "--sin-relieve" in OS.get_cmdline_user_args() else "con"
	niebla = float(_arg("--niebla", "1"))
	if niebla != 1.0:
		modo += "_niebla"
	Relieve.cerros = float(_arg("--cerros", "1"))
	if Relieve.cerros != 1.0:
		modo += "_cerros"
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	for carpeta in [modo, "control/" + modo]:
		DirAccess.make_dir_recursive_absolute(salida.path_join(carpeta))
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://capturas_relieve_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


## La altura del piso en el punto: la del relieve donde lo hay.
func piso(x: float, z: float) -> float:
	var r = j.afueras.relieve
	return r.suelo(x, z) - Relieve.HUNDIDO if r and Relieve.a_lo_llano(x, z) > 0.0 else 0.0


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	var base := piso(desde.x, desde.z)
	n.position = Vector3(desde.x, base, desde.z)
	n.velocity = Vector3.ZERO
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - Vector3(desde.x, base + desde.y, desde.z)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)
	if j.vecinos:
		j.vecinos._alrededor(n.position)
	j.cercania.barrer()


func guardar(ruta: String):
	var img: Image = root.get_texture().get_image()
	if img.get_size() != Vector2i(1152, 648):
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	img.save_png(ruta)
	print("  captura ", ruta)


func foto(z: Array, hora_id: String, carpeta: String):
	if not hora_id in (z[3] as String).split(","):
		return
	if solo != "" and not Array(solo.split(",")).any(func(s): return (z[0] as String).contains(s)):
		return
	camara(z[1], z[2])
	await cuadros(24)
	guardar(salida.path_join(carpeta).path_join("%s_%s.png" % [hora_id, z[0]]))


## Salta a una hora de la campaña y deja el mundo quieto: sin HUD, sin relámpagos, sin lluvia, sin la gente
## del tramo y con el auto gris parado enfrente.
func hora(id: String):
	Ruta.iniciar(j, Ruta.fila(HORAS[id]))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.ui.limpiar()
	for actor in j.gente._actores:
		j.gente.ocultar(actor)
	j.set_process_input(false)
	j.set_process_unhandled_input(false)
	j.clima.rayos_automaticos = false
	j.clima._pulsos.clear()
	j.clima._pendientes.clear()
	j.clima.destello = 0.
	j.clima.intensidad = 0.
	j.clima.meta = 0.
	# El auto gris, quieto: con Nico a menos de 25 m se iría.
	j.acecho.banquina(false)
	j.acecho.banquina(true)
	j.acecho.estado = ""


func _sin_pausa():
	if j.pausa:
		j.poner_pausa(false)


## La niebla del cuadro por el factor pedido: clima.gd la escribe en cada cuadro desde su base.
func _aclarar():
	var env: Environment = j.clima._env
	if env and env.fog_enabled:
		env.fog_density = j.clima._base.densidad * (.7 + .6 * j.clima.intensidad) * niebla


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	var look := _arg("--aspecto", "Sobrio")
	get_nodes_in_group(&"aspecto").map(func(a): a.elegir(look))
	process_frame.connect(_sin_pausa)
	if niebla != 1.0:
		RenderingServer.frame_pre_draw.connect(_aclarar)
	await create_timer(1.5).timeout
	if j.afueras.relieve:
		print("  relieve: ", j.afueras.relieve.cuenta())
	for id in HORAS:
		if not id in horas.split(","):
			continue
		await hora(id)
		for z in VISTAS:
			await foto(z, id, modo)
		for z in CONTROLES:
			await foto(z, id, "control/" + modo)
		if id == "tarde" and "--planta" in OS.get_cmdline_user_args():
			await planta("planta", Rect2(-146, -140, 334, 240))
			await planta("planta_oeste", Rect2(-112, -38, 112, 63))
	process_frame.disconnect(_sin_pausa)
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("CAPTURAS OK · ", salida)
	quit(0)


## La vista de plano: cámara aparte, ortogonal y cenital, sin niebla y con la vista 3D agrandada. Guarda
## también las medidas para rotular (herramientas/relieve_lamina.py): qué metros cubre la imagen.
func planta(nombre: String, zona: Rect2):
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var alto := maxf(zona.size.y, zona.size.x * 9.0 / 16.0)
	cam.size = alto
	cam.far = 400.0
	j.mundo.add_child(cam)
	var centro := zona.get_center()
	cam.position = Vector3(centro.x, 150, centro.y)
	cam.rotation = Vector3(-PI / 2, 0, 0)
	var env: Environment = j.clima._env
	var niebla := env.fog_enabled if env else false
	if env:
		env.fog_enabled = false
	var antes: Vector2i = j.vista.size
	j.vista.size = Vector2i(2304, 1296)
	# Desde arriba la cercanía apagaría los sectores y el interior: todo prendido para la foto.
	j.cercania.forzar(true)
	cam.make_current()
	await cuadros(10)
	var img: Image = j.vista.get_texture().get_image()
	var ruta := salida.path_join(modo).path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)
	var medidas := {
		"centro": [centro.x, centro.y],
		"alto_m": alto,
		"ancho_m": alto * 16.0 / 9.0,
		"px": [img.get_width(), img.get_height()],
	}
	if j.afueras.relieve:
		var r = j.afueras.relieve
		medidas["cuenta"] = r.cuenta()
		medidas["plantados"] = r.plantados.map(func(p): return [p[0].x, p[0].z, p[1], p[2], p[3]])
		medidas["geometria"] = _geometria()
	var archivo := FileAccess.open(salida.path_join(modo).path_join(nombre + ".json"), FileAccess.WRITE)
	archivo.store_string(JSON.stringify(medidas))
	archivo.close()
	j.cercania.forzar(false)
	j.vista.size = antes
	if env:
		env.fog_enabled = niebla
	j.nico.cam.make_current()
	cam.queue_free()
	await cuadros(4)


## Lo que rotula el plano, con los números de relieve.gd y de los dueños de cada zona.
func _geometria() -> Dictionary:
	var rect := func(r: Rect2): return [r.position.x, r.position.y, r.size.x, r.size.y]
	var lomos := {}
	var cumbres := {}
	for nombre in Relieve.LOMOS:
		lomos[nombre] = Relieve.LOMOS[nombre].map(
			func(n): return [n.x, n.y, n.z * (Relieve.cerros if nombre != "lomo" and nombre != "morro" else 1.0), n.w]
		)
		var cumbre := Vector3.ZERO
		for nodo: Vector4 in Relieve.LOMOS[nombre]:
			for dx in range(-8, 9, 2):
				for dz in range(-8, 9, 2):
					var h := Relieve.altura(nodo.x + dx, nodo.y + dz)
					if h > cumbre.z:
						cumbre = Vector3(nodo.x + dx, nodo.y + dz, h)
		cumbres[nombre] = [cumbre.x, cumbre.y, cumbre.z]
	var paseos := {}
	var largos := {}
	for par in [
		["subida", Relieve.SUBIDA],
		["bajada", Relieve.BAJADA],
		["orilla", Relieve.ORILLA],
		["vuelta", Relieve.VUELTA],
		["enfrente", Relieve.ENFRENTE]
	]:
		var nodos: Array = par[1]
		paseos[par[0]] = nodos.map(func(n): return [n.x, n.y, n.z])
		var largo := 0.0
		for i in nodos.size() - 1:
			var pasos := maxi(
				1, int(Vector2(nodos[i].x, nodos[i].y).distance_to(Vector2(nodos[i + 1].x, nodos[i + 1].y)) / .5)
			)
			for k in pasos:
				var a: Vector3 = nodos[i].lerp(nodos[i + 1], float(k) / pasos)
				var b: Vector3 = nodos[i].lerp(nodos[i + 1], float(k + 1) / pasos)
				largo += Vector3(a.x, Relieve.altura(a.x, a.y), a.y).distance_to(
					Vector3(b.x, Relieve.altura(b.x, b.y), b.y)
				)
		largos[par[0]] = largo
	return {
		"llano": Relieve.LLANO.map(rect),
		"lomos": lomos,
		"cumbres": cumbres,
		"cauce": Relieve.CAUCE.map(func(q): return [q.x, q.y]),
		"alcantarilla": [Relieve.ALCANTARILLA.x, Relieve.ALCANTARILLA.y],
		"paseos": paseos,
		"largos": largos,
		"portillo": [Relieve.PORTILLO.x, Relieve.PORTILLO.y],
		"mirador": [Relieve.MIRADOR.x, Relieve.MIRADOR.y, Relieve.MIRADOR.z],
		"campo": rect.call(Relieve.CAMPO),
		"cierre_sur": Relieve.CIERRE_SUR.map(func(c): return [c[0].x, c[0].y, c[1].x, c[1].y, c[2]]),
		"cierre_oeste": Relieve.CIERRE_OESTE.map(func(q): return [q.x, q.y]),
		"fondo_zonas": Fondo.ZONAS.map(rect),
		"fondo_monte": Fondo.MONTE.map(func(f): return rect.call(f[0])),
		"tajamar": rect.call(Tajamar.AGUA),
		"playon": rect.call(Afueras.PLAYON),
		"auto": [Relieve.AUTO_GRIS.x, Relieve.AUTO_GRIS.z],
	}
