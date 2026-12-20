extends SceneTree
## Las vistas de los paseos de la 4.1 (paseos.gd): misma cámara y misma hora en cada corrida, para comparar
## el relieve sin vestir (`--sin-paseos`) con los paseos armados. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_paseos.gd -- --sin-presentar --salida <carpeta>
##     [--sin-paseos] [--aspecto Retro] [--calidad Alta] [--solo banco,portillo] [--horas tarde,noche]
##     [--portillo abierto]
## Guarda <salida>/<con|sin>[_<aspecto>]/<hora>_<vista>.png con la ventana del juego (1152x648) tal como
## sale, sin el HUD. La lámina la arma herramientas/paseos_lamina.py.
const Ruta = preload("res://medicion/dias_dev.gd")
const Relieve = preload("res://relieve.gd")

## Las horas son tramos de «Ahora no»: la tarde del miércoles, el atardecer del jueves y la noche del viernes.
const HORAS := {"tarde": ["mie_turno", "sms"], "atardecer": ["jue_turno", "sms"], "noche": ["vie_sola", "sergio_se_va"]}
## [nombre, desde, hacia, horas]. La altura de `desde` va sobre el terreno (1,6 son los ojos de Nico de pie)
## y la de `hacia` también.
const VISTAS := [
	["portillo", Vector3(-13.6, 1.6, -.2), Vector3(-30, 1.0, 1.2), "tarde,atardecer,noche"],
	["portillo_cerca", Vector3(-15.9, 1.6, -.9), Vector3(-18.2, 1.05, -.2), "tarde"],
	["bifurcacion", Vector3(-24.6, 1.6, 1.7), Vector3(-31, 1.0, .5), "tarde,noche"],
	["subida", Vector3(-31, 1.6, 2.0), Vector3(-50, 1.6, -.8), "tarde,atardecer"],
	["silleta", Vector3(-44.6, 1.6, -.2), Vector3(-50, .6, -.8), "tarde,atardecer"],
	["llegada_al_mirador", Vector3(-61.6, 1.6, 1.9), Vector3(-66.6, .9, 3.6), "tarde,atardecer"],
	["banco", Vector3(-65.9, 1.2, 2.6), Vector3(-4, 1.5, -14), "tarde,atardecer,noche"],
	["banco_al_oeste", Vector3(-65.9, 1.2, 2.6), Vector3(-112, 4, -14), "atardecer"],
	["mojon", Vector3(-63.9, 1.6, 3.5), Vector3(-65.9, .3, 5.4), "tarde"],
	["bajada", Vector3(-69.6, 1.6, 1.4), Vector3(-80, .5, -3.4), "tarde"],
	["vega", Vector3(-82.0, 1.6, -2.4), Vector3(-79.3, .5, 4.0), "tarde,atardecer"],
	["esquinero", Vector3(-80.2, 1.6, 8.2), Vector3(-77.5, 1.0, 10.8), "tarde"],
	["piedra", Vector3(-84.3, 1.05, -5.7), Vector3(-91.5, .8, -4.0), "tarde,atardecer"],
	["vuelta", Vector3(-76.5, 1.6, -10.4), Vector3(-50, .8, -9.4), "tarde,noche"],
	["pirca", Vector3(-45.2, 1.6, -9.4), Vector3(-49.3, .3, -4.0), "tarde"],
	["surtidores_lomo", Vector3(-3, 1.6, -13.5), Vector3(-64, 6, 3), "tarde,atardecer"],
	["playon_oeste", Vector3(-6, 1.6, -6), Vector3(-66, 5, .6), "tarde,noche"],
	["ruta_lomo", Vector3(-38, 1.6, -21.2), Vector3(-58, 3.5, 2), "tarde"],
	["arado", Vector3(-68.4, 1.6, -49.6), Vector3(-66.1, .4, -52.9), "tarde"],
	["tranquera", Vector3(-84.2, 1.6, -71.4), Vector3(-85.9, .8, -75), "tarde"],
	# Los hallazgos, de cerca.
	["h_herradura", Vector3(-16.8, 1.6, .5), Vector3(-17.9, 1.36, 1.0), "tarde"],
	["h_nido", Vector3(-28.3, 1.6, 1.5), Vector3(-29.8, 1.75, .3), "tarde"],
	["h_mojon", Vector3(-64.6, 1.6, 4.1), Vector3(-65.7, .3, 5.2), "tarde"],
	["h_bebedero", Vector3(-81.3, 1.6, 2.0), Vector3(-79.4, .3, 3.1), "tarde"],
	["h_marca", Vector3(-78.6, 1.6, 9.7), Vector3(-77.5, 1.15, 10.8), "tarde"],
	["h_arado", Vector3(-68.6, 1.6, -54.6), Vector3(-66.1, .4, -52.7), "tarde"],
	["h_tranquera", Vector3(-85.3, 1.6, -72.6), Vector3(-85.2, .8, -75), "tarde"],
]

var j
var salida := "../capturas/4.1/paseos/sueltas"
var calidad := "Alta"
var solo := ""
var horas := "tarde,atardecer,noche"
var modo := "con"


func _initialize():
	salida = _arg("--salida", salida)
	calidad = _arg("--calidad", calidad)
	solo = _arg("--solo", "")
	horas = _arg("--horas", horas)
	modo = "sin" if "--sin-paseos" in OS.get_cmdline_user_args() else "con"
	var look := _arg("--aspecto", "Retro")
	if look != "Retro":
		modo += "_" + look.to_lower()
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida.path_join(modo))
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://capturas_paseos_%d_%s.tmp" % [OS.get_process_id(), k])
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
	var rumbo: Vector3 = (
		Vector3(hacia.x, piso(hacia.x, hacia.z) + hacia.y, hacia.z) - Vector3(desde.x, base + desde.y, desde.z)
	)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)
	if j.vecinos:
		j.vecinos._alrededor(n.position)
	j.cercania.barrer()


func foto(z: Array, hora_id: String):
	if not hora_id in (z[3] as String).split(","):
		return
	if solo != "" and not Array(solo.split(",")).any(func(s): return (z[0] as String).contains(s)):
		return
	camara(z[1], z[2])
	# El portillo, como se pidió: la cámara parada cerca no lo tiene que abrir de un empujón.
	var p = j.afueras.get("paseos")
	if p:
		p.portillo(_arg("--portillo", "cerrado") == "abierto", 1.0, true)
	await cuadros(24)
	var img: Image = root.get_texture().get_image()
	if img.get_size() != Vector2i(1152, 648):
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join(modo).path_join("%s_%s.png" % [hora_id, z[0]])
	img.save_png(ruta)
	print("  captura ", ruta)


## Salta a una hora de la campaña y deja el mundo quieto: sin HUD, sin relámpagos, sin lluvia, sin la gente
## del tramo y con el auto gris parado enfrente.
func hora(id: String):
	var tramo: Array = HORAS[id]
	var fila := Ruta.fila(tramo[0])
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == tramo[0] and Ruta.ESCENAS[i][1] == tramo[1]:
			fila = i
	Ruta.iniciar(j, fila)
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


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	var look := _arg("--aspecto", "Retro")
	get_nodes_in_group(&"aspecto").map(func(a): a.elegir(look))
	process_frame.connect(_sin_pausa)
	await create_timer(1.5).timeout
	var p = j.afueras.get("paseos")
	if p:
		print("  paseos: %d piezas, %d vedadas" % [p.piezas.size(), p.vedadas.size()])
		for v in p.vedadas:
			print("    vedada: ", v)
		# El físico de los paseos queda quieto: la hoja no se abre porque la cámara pase cerca.
		p.set_physics_process(false)
	for id in HORAS:
		if not id in horas.split(","):
			continue
		await hora(id)
		for z in VISTAS:
			await foto(z, id)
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
