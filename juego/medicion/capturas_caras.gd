extends SceneTree
## Las caras del elenco en charla, con la cámara de conversación, y un retrato cerrado de cada una. Camila
## va dos veces: seca y empapada. Y un plano entero de Julián y de las dos Camilas.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_caras.gd -- --salida <carpeta> [--prefijo antes_]
var j
var salida := "/tmp"
var prefijo := ""
const Arnes = preload("res://pruebas/arnes.gd")
const GENTE := ["sergio", "mariana", "mariana:empapada", "hombre", "vec_peaton", "cliente"]
const NOMBRES := {
	"cliente": "camionero",
	"mariana": "camila",
	"mariana:empapada": "camila_empapada",
	"hombre": "julian",
	"vec_peaton": "irma"
}


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
		if args[i] == "--prefijo" and i + 1 < args.size():
			prefijo = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func guardar(nombre: String):
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(prefijo + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	# Dentro de la campaña, en ensayo: la gente del pueblo (doña Irma) se monta ahí.
	await Arnes.campana(j, false, true)
	Arnes.aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	# La calle maneja a su gente en cada cuadro: acá la pone y la saca esta herramienta.
	j.desvio.vida.calle.set_process(false)
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.hud.visible = false
	var g = j.gente
	for cual in GENTE:
		var id: String = cual.get_slice(":", 0)
		if not g._actores.has(id):
			continue
		for k in g._actores:
			g.ocultar(k)
		var a = g._actores[id]
		if id == "mariana":
			g.variante(id, "empapada" if cual.ends_with("empapada") else "seca")
		g.ubicar(id, Vector3(1.0, 0, -1.2), -.21)
		j.nico.position = Vector3(.82, .02, -.35)
		j.nico.velocity = Vector3.ZERO
		j.conversacion.empezar(id)
		await create_timer(2.4).timeout
		# Sin parpadeo en la foto, para comparar lo mismo antes y después.
		a.parpadeo = 4.0
		var nombre: String = NOMBRES.get(cual, id)
		await cuadros(2)
		guardar(nombre + "_charla")
		g.hablando(id, true)
		await create_timer(.9).timeout
		a.parpadeo = 4.0
		await cuadros(2)
		guardar(nombre + "_habla")
		g.hablando(id, false)
		j.conversacion.cortar()
		# Retrato cerrado: la misma luz de charla, el lente largo.
		g.mirar(id, j.nico.cam)
		await create_timer(1.5).timeout
		var hacia: Vector3 = g.cabeza_global(id) + Vector3(0, -.04, 0) - j.nico.cam.global_position
		j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
		j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
		j.nico.cam.fov = 13
		a.parpadeo = 4.0
		await cuadros(4)
		guardar(nombre + "_retrato")
		g.mirar(id, null)
		# De cuerpo entero, a tres metros.
		hacia = g.posicion(id) + Vector3(0, .95, 0) - j.nico.cam.global_position
		j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
		j.nico.cam.fov = 62
		await cuadros(4)
		guardar(nombre + "_entero")
		j.nico.cam.fov = j.nico.campo_visual
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
