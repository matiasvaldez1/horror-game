extends SceneTree
## Las vistas del arroyo (arroyo.gd): misma cámara y misma hora en cada corrida, para comparar el agua
## provisoria de la maqueta con el arroyo de verdad. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_arroyo.gd -- --sin-presentar --salida <carpeta>
##     [--aspecto Retro] [--calidad Alta] [--solo vega,vado] [--horas tarde,noche,lluvia]
## Guarda <salida>/<hora>_<vista>.png con la ventana del juego (1152x648) tal como sale, sin el HUD.
## La hora «lluvia» es la tormenta del martes con el arroyo crecido (si hay arroyo que crezca).
const Ruta = preload("res://medicion/dias_dev.gd")
const Relieve = preload("res://relieve.gd")

const HORAS := {
	"tarde": ["mie_turno", "sms"],
	"atardecer": ["jue_turno", "sms"],
	"noche": ["vie_sola", "sergio_se_va"],
	"lluvia": ["mar_tormenta", "sergio_se_va"],
	"apagon": ["sab_tajamar", "arena"],
}
const M := Relieve.MIRADOR
## [nombre, desde, hacia, horas]. La altura de `desde` va sobre el terreno (1,6 son los ojos de Nico).
const VISTAS := [
	["vega", Vector3(-80.6, 1.6, 5.4), Vector3(-90.2, .4, -4.2), "tarde,atardecer,noche,lluvia"],
	["playita", Vector3(-84.2, 1.6, -3.6), Vector3(-91, .2, -4.8), "tarde,noche"],
	["vado", Vector3(-85.2, 1.6, -1.6), Vector3(-89.4, .1, 2.6), "tarde,lluvia"],
	["agua_cerca", Vector3(-85.6, 1.1, -2.2), Vector3(-88.0, 0, .2), "tarde,noche"],
	["olla", Vector3(-83.6, 1.6, -8.2), Vector3(-90, 0, -3.4), "tarde,atardecer"],
	["aguas_abajo", Vector3(-81, 1.6, -8.4), Vector3(-86, .6, 8), "tarde,noche,lluvia"],
	["rincon", Vector3(-89.6, 1.6, 3.2), Vector3(-84.5, .2, -4), "tarde"],
	["barranca_sur", Vector3(-88.2, 1.6, 4.2), Vector3(-81.6, .6, 7.2), "tarde,noche"],
	["barranca_norte", Vector3(-86.2, 1.6, -11.2), Vector3(-80.6, .5, -13), "tarde"],
	["alcantarilla_sur", Vector3(-82.2, 1.6, -11.4), Vector3(-84, .4, -17), "tarde,lluvia"],
	["mirador", Vector3(M.x, 1.6, M.y), Vector3(-88, 0, -2), "tarde,atardecer"],
	["bajada", Vector3(-70, 1.6, .7), Vector3(-90, 1.5, -2.5), "tarde"],
	["ruta_alcantarilla", Vector3(-74, 1.6, -21.2), Vector3(-86, .4, -30.5), "tarde,noche"],
	["alcantarilla_norte", Vector3(-80.5, 1.6, -34), Vector3(-84.2, .3, -29.6), "tarde"],
	["enfrente", Vector3(-72.5, 1.6, -41), Vector3(-72, 3, -96), "tarde,lluvia"],
	["enfrente_meandro", Vector3(-66.4, 1.6, -51), Vector3(-76, .2, -62), "tarde,atardecer,noche"],
	["enfrente_puente", Vector3(-71.6, 1.6, -67.6), Vector3(-80, .5, -64.4), "tarde"],
	["enfrente_quebrada", Vector3(-80.4, 1.6, -67.5), Vector3(-76, 2.4, -92), "tarde"],
	["playon_noroeste", Vector3(-13, 1.6, -17), Vector3(-84, 3, -44), "tarde,atardecer"],
	["playon_alcantarilla", Vector3(-17, 1.6, -12), Vector3(-84, 1.4, -23), "tarde"],
	["irma_al_arroyo", Vector3(-62, 1.6, -34.6), Vector3(-80, .4, -44), "tarde"],
	["boca_tajamar", Vector3(-66, 1.6, 37.6), Vector3(-76, .2, 42), "tarde,noche,apagon"],
	["boca_de_frente", Vector3(-65.5, 1.6, 46.5), Vector3(-76, -.1, 44), "tarde,noche,apagon"],
	["paredon_al_oeste", Vector3(-46.6, 1.6, 50), Vector3(-74, 1.0, 47), "tarde,noche,apagon"],
	["orilla_sur", Vector3(-58, 1.6, 60.5), Vector3(-74, .2, 47), "tarde,apagon"],
	["alambrado_sur", Vector3(-85.2, 1.6, 8.6), Vector3(-85.2, 0, 20), "tarde,noche"],
]

var j
var salida := "../capturas/4.1/arroyo/sueltas"
var calidad := "Alta"
var solo := ""
var horas := "tarde,atardecer,noche,lluvia"


func _initialize():
	salida = _arg("--salida", salida)
	calidad = _arg("--calidad", calidad)
	solo = _arg("--solo", "")
	horas = _arg("--horas", horas)
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://capturas_arroyo_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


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


func foto(z: Array, hora_id: String):
	if not hora_id in (z[3] as String).split(","):
		return
	if solo != "" and not Array(solo.split(",")).any(func(s): return (z[0] as String).contains(s)):
		return
	camara(z[1], z[2])
	await cuadros(24)
	var img: Image = root.get_texture().get_image()
	if img.get_size() != Vector2i(1152, 648):
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join("%s_%s.png" % [hora_id, z[0]])
	img.save_png(ruta)
	print("  captura ", ruta)


## Salta a una hora de la campaña y deja el mundo quieto: sin HUD, sin relámpagos, sin la gente del tramo
## y con el auto gris parado enfrente. Con «lluvia» llueve fuerte y el arroyo está crecido.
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
	var llueve := .8 if id == "lluvia" else 0.0
	j.clima.intensidad = llueve
	j.clima.meta = llueve
	j.clima._forzado = 600.0
	var arroyo = j.afueras.relieve.get("arroyo") if j.afueras.relieve else null
	if arroyo:
		arroyo.crecer(1.0 if id == "lluvia" else 0.0)
	if id == "apagon":
		if j.persecucion:
			j.persecucion.set_process(false)
			j.persecucion.set_physics_process(false)
		await create_timer(12.0).timeout
		return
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
	var look := _arg("--aspecto", "Sobrio")
	get_nodes_in_group(&"aspecto").map(func(a): a.elegir(look))
	process_frame.connect(_sin_pausa)
	await create_timer(1.5).timeout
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
