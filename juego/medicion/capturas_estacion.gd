extends SceneTree
## Las vistas de la vida de la estación (estacion_vida.gd): misma cámara y misma hora en cada corrida, para
## comparar el playón de antes (`--sin-vida`) con el de ahora, y lo que cuesta en llamadas de dibujo.
## Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_estacion.gd -- --sin-presentar --salida <carpeta>
##     [--sin-vida] [--aspecto Retro|Sobrio] [--calidad Alta|Baja] [--solo patio,caja] [--horas tarde,noche]
##     [--planta] [--sin-portada]
## Guarda <salida>/<con|sin>/<hora>_<vista>.png con la ventana del juego (1152x648) tal como sale, sin el
## HUD; los controles (lo que no tiene que cambiar: la portada, los finales, el fondo) en
## <salida>/control/<con|sin>/; y <salida>/<con|sin>/llamadas.json con las llamadas de dibujo de cada
## vista (visibles y de sombra, promedio de doce cuadros). La lámina la arma herramientas/estacion_lamina.py.
const Ruta = preload("res://medicion/dias_dev.gd")
const Titulo = preload("res://titulo.gd")
const PlanoFinal = preload("res://plano_final.gd")

## Las horas son tramos de «Ahora no»: la tarde del miércoles, el atardecer del jueves y la noche del viernes.
const HORAS := {"tarde": "mie_turno", "atardecer": "jue_turno", "noche": "vie_sola"}
## [nombre, desde, hacia, horas]. Los ojos de Nico, a 1,6 m.
const VISTAS := [
	["caja", Vector3(-.16, 1.6, 3.72), Vector3(2, 1.6, -40), "tarde,atardecer,noche"],
	["ventanilla", Vector3(1.48, 1.6, -3.3), Vector3(-9, 1.2, -26.8), "tarde,noche"],
	["llegando", Vector3(-4, 1.6, -20.5), Vector3(4, 1.9, -4), "tarde,atardecer,noche"],
	["surtidores_al_shop", Vector3(1.2, 1.6, -13.4), Vector3(6.5, 1.5, -3), "tarde,noche"],
	["rincon", Vector3(7.6, 1.6, -8.4), Vector3(7, 1.5, -1.5), "tarde,noche"],
	["patio", Vector3(9.4, 1.6, -8.6), Vector3(15.6, 2.4, 3.2), "tarde,atardecer,noche"],
	["patio_sentado", Vector3(13.4, 1.25, 7.6), Vector3(15.6, 2.0, 1.2), "tarde"],
	["patio_desde_el_auto", Vector3(12.6, 1.6, -1.2), Vector3(15.8, 1.4, 5.5), "tarde,noche"],
	["vereda", Vector3(-7.4, 1.6, -7.2), Vector3(-2.6, .8, -4.2), "tarde,noche"],
	["pared_del_bano", Vector3(9.2, 1.6, -10.0), Vector3(10.7, 1.9, -4.2), "tarde,noche"],
	["canteros", Vector3(10.5, 1.6, -11.5), Vector3(17.4, .4, -10), "tarde,noche"],
	["borde_ruta", Vector3(6, 1.6, -15), Vector3(14, .2, -18.4), "tarde"],
	["desde_el_este", Vector3(31, 1.6, -9), Vector3(10, 2.2, -1), "tarde,noche"],
	["desde_enfrente", Vector3(6, 1.6, -30), Vector3(2, 2.2, -4), "tarde,noche"],
	["playon_enfrente", Vector3(2, 1.6, -14), Vector3(-6, 1.4, -45), "tarde,noche"],
	["cable", Vector3(8, 1.6, -15.5), Vector3(11, 6.6, -30), "tarde"],
	# Sentado: en el sillón de la parra, mirando a los surtidores, y en el banco del patio, mirando la mesa.
	["desde_el_sillon", Vector3(7.2, 1.13, -1.7), Vector3(-1.0, 1.0, -14.3), "tarde,noche"],
	["desde_el_banco", Vector3(15.6, 1.24, 8.28), Vector3(15.5, 1.3, -10.0), "tarde,atardecer,noche"],
]
## Lo que no tiene que cambiar o hay que mirar con cuidado: el auto gris, el fondo, el oeste, la medición.
const CONTROLES := [
	["tarde_llegada", Vector3(10.6, 1.7, 6.4), Vector3(8.6, 1.2, 2.7), "tarde"],
	["tarde_shop", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4), "tarde"],
	["playon_al_auto", Vector3(-9, 1.6, 2.5), Vector3(-9, .7, -26.78), "tarde,noche"],
	["oeste", Vector3(-6, 1.6, -6), Vector3(-66, 5, .6), "tarde"],
	["desde_el_playon_al_fondo", Vector3(-10.0, 1.6, 4.0), Vector3(-14.0, 2.0, 30.0), "tarde"],
	["tranquerita", Vector3(8.5, 1.6, 6.5), Vector3(5.5, 1.0, 12), "tarde,noche"],
	["sendero_a_estacion", Vector3(1.6, 1.6, 19.0), Vector3(8, 3.0, 0), "tarde,noche"],
	["claro_a_estacion", Vector3(-6.0, 1.6, 45.5), Vector3(4.0, 3.0, 0.0), "tarde,noche"],
	["mirador_a_estacion", Vector3(-65, 1.6, 5.5), Vector3(0, 2, -6), "tarde"],
]

## Las dos vistas de la tarde que vigila el presupuesto, tal como las mide medicion/perfil_dibujo.gd: sobre
## «Mar · Caja», con la gente del tramo. [vista, desde, hacia]
const OFICIALES := [
	["tarde_shop", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["tarde_llegada", Vector3(10.6, 1.7, 6.4), Vector3(8.6, 1.2, 2.7)],
]

var j
var salida := "../capturas/4.1/estacion"
var calidad := "Alta"
var solo := ""
var horas := "tarde,atardecer,noche"
var modo := "con"
var llamadas := {}
var _fija := []
var _fov := 0.0


func _initialize():
	salida = _arg("--salida", salida)
	calidad = _arg("--calidad", calidad)
	solo = _arg("--solo", "")
	horas = _arg("--horas", horas)
	modo = "sin" if "--sin-vida" in OS.get_cmdline_user_args() else "con"
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	for carpeta in [modo, "control/" + modo]:
		DirAccess.make_dir_recursive_absolute(salida.path_join(carpeta))
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://capturas_estacion_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func _elegida(nombre: String) -> bool:
	return solo == "" or Array(solo.split(",")).any(func(s): return nombre.contains(s))


## Nico parado en `desde` mirando a `hacia`. Se sostiene en cada cuadro: nada lo corre mientras se mide.
func camara(desde: Vector3, hacia: Vector3, fov := 0.0):
	_fija = [desde, hacia]
	if _fov == 0.0:
		_fov = j.nico.cam.fov
	j.nico.cam.fov = fov if fov > 0.0 else _fov
	_sostener()
	if j.vecinos:
		j.vecinos._alrededor(j.nico.position)
	j.cercania.barrer()


func _sostener():
	if j == null:
		return
	if j.pausa:
		j.poner_pausa(false)
	if _fija.is_empty():
		return
	var n = j.nico
	var desde: Vector3 = _fija[0]
	var hacia: Vector3 = _fija[1]
	var base := 0.0
	var r = j.afueras.relieve if j.afueras else null
	if r and r.has_method("suelo") and r.get_script().a_lo_llano(desde.x, desde.z) > 0.0:
		base = r.suelo(desde.x, desde.z) - r.get_script().HUNDIDO
	n.position = Vector3(desde.x, base, desde.z)
	n.velocity = Vector3.ZERO
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - Vector3(desde.x, base + desde.y, desde.z)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


func guardar(ruta: String):
	var img: Image = root.get_texture().get_image()
	if img.get_size() != Vector2i(1152, 648):
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	img.save_png(ruta)
	print("  captura ", ruta)


## Las llamadas de dibujo de la vista del juego, promedio de doce cuadros: [visibles, de sombra].
func medir(nombre: String):
	var rid: RID = j.vista.get_viewport_rid()
	var visibles := 0.0
	var sombra := 0.0
	var n := 12
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw
		visibles += RenderingServer.viewport_get_render_info(
			rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
		sombra += RenderingServer.viewport_get_render_info(
			rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
	llamadas[nombre] = [roundi(visibles / n), roundi(sombra / n)]
	print("  llamadas %-34s visibles %5d  sombra %5d" % [nombre, llamadas[nombre][0], llamadas[nombre][1]])


func foto(z: Array, hora_id: String, carpeta: String):
	if not hora_id in (z[3] as String).split(",") or not _elegida(z[0]):
		return
	camara(z[1], z[2])
	await cuadros(24)
	await medir("%s_%s" % [hora_id, z[0]])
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


## Los seis planos de la portada, con su cámara, a mitad de su recorrido y sin el fundido.
func portada():
	var t = j.titulo
	if not t.listo or not t.activo:
		print("  la portada no está en marcha: sin planos")
		return
	await cuadros(30)
	await medir("portada")
	t.set_process(false)
	for i in Titulo.PLANOS.size():
		var p: Dictionary = Titulo.PLANOS[i]
		if not _elegida("portada"):
			continue
		t.indice = i - 1
		t._siguiente()
		t._encuadrar(.5)
		t.negro.albedo_color.a = 0.0
		await cuadros(20)
		await medir("portada_%d_%s" % [i + 1, p.id])
		guardar(salida.path_join("control/" + modo).path_join("portada_%d_%s.png" % [i + 1, p.id]))
	t.indice = -1
	t._siguiente()
	t.set_process(true)


## El plano «entrega» del final y la entrada del martes, con su encuadre y su apertura, desde la cámara de Nico.
func planos_fijos(hora_id: String):
	if hora_id != "tarde" or not _elegida("plano"):
		return
	var e: Dictionary = PlanoFinal.PLANOS.entrega
	var rumbo: Vector3 = PlanoFinal.MOVIL_MIRA - PlanoFinal.MOVIL
	var movil := Transform3D(Basis(Vector3.UP, atan2(-rumbo.x, -rumbo.z)), PlanoFinal.MOVIL)
	camara(movil * e.desde[0], movil * e.desde[1], e.fov)
	await cuadros(24)
	await medir("plano_entrega")
	guardar(salida.path_join("control/" + modo).path_join("plano_entrega.png"))
	var en: Dictionary = Titulo.ENTRADA
	camara(en.desde[0], en.desde[1], en.fov)
	await cuadros(24)
	guardar(salida.path_join("control/" + modo).path_join("plano_entrada.png"))
	camara(en.desde[0], en.desde[1])


## Las vistas del presupuesto, con el mundo como lo deja el salto del panel (no quieto: con su gente).
func oficiales():
	if not _elegida("oficial"):
		return
	var fila := Ruta.fila("mar_caja")
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == "mar_caja" and Ruta.ESCENAS[i][1] == "cobrar":
			fila = i
	Ruta.iniciar(j, fila)
	j.prueba = true
	j.hud.hide()
	for n in 45:
		j.tick(1.0 / 30.0)
	if j.ui.modo == "dialogo":
		j.ui.aceptada.emit(0)
	await cuadros(10)
	for v in OFICIALES:
		camara(v[1], v[2])
		await cuadros(40)
		await medir("oficial_" + v[0])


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
	process_frame.connect(_sostener)
	await create_timer(1.5).timeout
	var vida = j.get("verde")
	print("  estación · %s · calidad %s · look %s" % [modo, calidad, look])
	if vida and vida.has_method("cuenta"):
		print("  vida: ", vida.cuenta())
	if not "--sin-portada" in OS.get_cmdline_user_args():
		await portada()
	await oficiales()
	for id in HORAS:
		if not id in horas.split(","):
			continue
		await hora(id)
		for z in VISTAS:
			await foto(z, id, modo)
		for z in CONTROLES:
			await foto(z, id, "control/" + modo)
		await planos_fijos(id)
		if id == "tarde" and "--planta" in OS.get_cmdline_user_args():
			await planta("planta", Rect2(-23, -22, 46, 34))
	var archivo := FileAccess.open(
		salida.path_join(modo).path_join("llamadas_%s.json" % calidad.to_lower()), FileAccess.WRITE
	)
	archivo.store_string(JSON.stringify(llamadas, "\t"))
	archivo.close()
	process_frame.disconnect(_sostener)
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("CAPTURAS OK · ", salida)
	quit(0)


## La vista de plano: cámara aparte, ortogonal y cenital, sin niebla y con la vista 3D agrandada.
func planta(nombre: String, zona: Rect2):
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var alto := maxf(zona.size.y, zona.size.x * 9.0 / 16.0)
	cam.size = alto
	cam.far = 200.0
	j.mundo.add_child(cam)
	var centro := zona.get_center()
	cam.position = Vector3(centro.x, 60, centro.y)
	cam.rotation = Vector3(-PI / 2, 0, 0)
	var env: Environment = j.clima._env
	var niebla := env.fog_enabled if env else false
	if env:
		env.fog_enabled = false
	var antes: Vector2i = j.vista.size
	j.vista.size = Vector2i(2304, 1296)
	j.cercania.forzar(true)
	cam.make_current()
	await cuadros(10)
	var img: Image = j.vista.get_texture().get_image()
	var ruta := salida.path_join(modo).path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)
	var medidas := {"centro": [centro.x, centro.y], "alto_m": alto, "px": [img.get_width(), img.get_height()]}
	var vida = j.get("verde")
	if vida and vida.has_method("plano"):
		medidas["vida"] = vida.plano()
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
