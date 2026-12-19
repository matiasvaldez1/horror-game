extends SceneTree
## De qué están hechas las llamadas de dibujo de una vista: cuántas son de la pasada visible y cuántas del
## mapa de sombras, y qué sistema pone cada superficie que entra en el cuadro. Con ventana:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/perfil_dibujo.gd -- [--calidad Baja] [--csv <ruta>] [--solo <vista>,<vista>] [--detalle] [--sombras] [--fotos <carpeta>]
## Por vista anota lo que informa el servidor (llamadas visibles y de sombra, objetos, primitivas) y cuenta,
## por sistema (el script del antepasado más cercano que tenga uno), las superficies de las mallas visibles
## cuya caja toca el cono de la cámara, cuántas de esas proyectan sombra y cuántas proyectan a menos de
## SOMBRA metros aunque no se vean (entran al mapa de sombras igual). No es exacto (el motor recorta por
## caja y por rango, junta instancias iguales y suma una pasada por luz con sombra), pero dice dónde mirar.
## Con --detalle lista, por sistema, las mallas repetidas (misma malla y mismo material): candidatas a fundir.
const Ruta = preload("res://medicion/dias_dev.gd")
## Alcance del mapa de sombras del sol (desvio_luz.gd).
const SOMBRA := 32.0
## [vista, tramo, paso, desde, hacia]
const VISTAS := [
	["tarde_shop", "mar_caja", "cobrar", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["tarde_llegada", "mar_caja", "cobrar", Vector3(10.6, 1.7, 6.4), Vector3(8.6, 1.2, 2.7)],
	["tarde_playon", "mar_surtidor", "llegada", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12)],
	["tarde_surtidor", "mar_surtidor", "cargar", Vector3(3.0, 1.7, -9.0), Vector3(0, 1.2, 0)],
	["tarde_pueblo", "mar_caja", "cobrar", Vector3(50, 1.7, 40), Vector3(62, 1.5, 80)],
	["atardecer_shop", "jue_turno", "sms", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["noche_shop", "vie_sola", "sergio_se_va", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["noche_gondolas", "vie_sola", "sergio_se_va", Vector3(-.2, 1.7, -.4), Vector3(-1.32, .9, -2.6)],
	["noche_bano", "vie_sola", "sergio_se_va", Vector3(11.26, 1.7, -2.36), Vector3(9.55, .96, -1.43)],
	["noche_playon", "vie_sola", "sergio_se_va", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12)],
	["noche_desde_ruta", "vie_sola", "sergio_se_va", Vector3(2, 1.7, -17), Vector3(0, 1.4, 0)],
	["apagon_shop", "sab_estacion", "arena", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["claro", "mie_perro", "figura", Vector3(-3.35, 1.0, 45.55), Vector3(-9.2, 1.3, 37.0)],
]

var j
var csv := ""
var solo := ""
var detalle := false
var filas := []
var _ajustes := "user://perfil_dibujo_%d.cfg" % OS.get_process_id()
var _fija := []


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	csv = _arg("--csv", "")
	solo = _arg("--solo", "")
	detalle = "--detalle" in OS.get_cmdline_user_args()
	process_frame.connect(_sostener)
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame


func ejecutar():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var calidad := _arg("--calidad", "")
	if calidad != "":
		var cfg := ConfigFile.new()
		cfg.set_value("ajustes", "calidad", calidad)
		cfg.save(_ajustes)
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	if calidad != "" and j.ajustes.has_method("calidad"):
		j.ajustes.calidad(calidad)
	await cuadros(60)
	print("  perfil de dibujo · calidad %s · vista %s" % [j.ajustes.valores.get("calidad", "-"), j.vista.size])
	if solo == "" or "portada" in solo.split(","):
		await anotar("portada")
	await empezar()
	j.historia.jugar()
	await cuadros(10)
	var puesto := ""
	for v in VISTAS:
		if solo != "" and not (v[0] in solo.split(",")):
			continue
		if puesto != v[1] + "/" + v[2]:
			puesto = v[1] + "/" + v[2]
			_fija = []
			Ruta.iniciar(j, _fila(v[1], v[2]))
			j.prueba = true
			j.hud.hide()
			for n in 45:
				j.tick(1.0 / 30.0)
			if j.ui.modo == "dialogo":
				j.ui.aceptada.emit(0)
			await cuadros(10)
		_fija = [v[3], v[4]]
		_sostener()
		await cuadros(40)
		await anotar(v[0])
	if csv != "":
		var f := FileAccess.open(csv, FileAccess.WRITE)
		f.store_line("vista,calidad,sistema,en_cuadro,proyectan_en_cuadro,proyectan_cerca,mallas")
		for fila in filas:
			f.store_line(",".join(fila.map(func(x): return str(x))))
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".partida.dias.tmp", ".ritmo"]:
		var ruta: String = _ajustes + sufijo
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("PERFIL OK")
	quit(0)


func _fila(tramo: String, paso: String) -> int:
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == tramo and Ruta.ESCENAS[i][1] == paso:
			return i
	return Ruta.fila(tramo)


func _sostener():
	if _fija.is_empty() or j == null:
		return
	var n = j.nico
	var desde: Vector3 = _fija[0]
	var hacia: Vector3 = _fija[1]
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


func empezar():
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	while j.carga:
		await process_frame
		if j.pausa:
			j.poner_pausa(false)
	await cuadros(10)
	var tope := Time.get_ticks_msec() + 40000
	var proxima := 0
	var martes = j.desvio._dias[0]
	while (
		Time.get_ticks_msec() < tope
		and (
			j.ui.modo != ""
			or j.vista.get_camera_3d() != j.nico.cam
			or martes.get("_abrir") == true
			or str(martes.get("_apertura")) != ""
		)
	):
		if j.pausa:
			j.poner_pausa(false)
		if Time.get_ticks_msec() >= proxima:
			proxima = Time.get_ticks_msec() + 400
			var e := InputEventKey.new()
			e.keycode = KEY_E
			e.physical_keycode = KEY_E
			e.pressed = true
			j._input(e)
		await process_frame


func _sistema(n: Node) -> String:
	var partes := []
	var p := n
	while p != null and p != j.mundo and p != root:
		var s: Script = p.get_script()
		if s != null and s.resource_path != "":
			partes.push_front(s.resource_path.get_file().get_basename())
		elif p.get_parent() == j.mundo:
			partes.push_front(str(p.name))
		p = p.get_parent()
	if partes.is_empty():
		return "mundo"
	return "/".join(partes.slice(0, 2))


func _malla(m: Mesh) -> String:
	if m is BoxMesh or m is QuadMesh or m is CylinderMesh or m is SphereMesh or m is PlaneMesh:
		return m.get_class()
	return "%s de %d sup." % [m.get_class(), m.get_surface_count()]


func _material(m) -> String:
	if m is StandardMaterial3D:
		var rasgos := []
		if m.albedo_texture:
			rasgos.append("textura")
		if m.emission_enabled:
			rasgos.append("emite")
		if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			rasgos.append("transparente")
		if m.vertex_color_use_as_albedo:
			rasgos.append("color por vértice")
		return "Std#%d %s %s" % [m.get_instance_id() % 100000, m.albedo_color.to_html(false), " ".join(rasgos)]
	if m is ShaderMaterial:
		return "Shader#%d" % (m.get_instance_id() % 100000)
	return str(m)


## Quieta: no cuelga de un cuerpo que se mueve ni de algo con script propio distinto del sistema.
func _quieta(n: Node) -> String:
	var p := n.get_parent()
	var hondo := 0
	while p != null and p != j.mundo:
		if p is PhysicsBody3D and not p is StaticBody3D:
			return "en cuerpo"
		hondo += 1
		p = p.get_parent()
	return "hija directa" if hondo == 1 else "a %d niveles" % hondo


## De qué clase es una malla a la hora de fundirla con otras.
func _clase(n: GeometryInstance3D) -> String:
	if n is MultiMeshInstance3D:
		return "multimalla"
	if not n is MeshInstance3D:
		return n.get_class()
	var p := n.get_parent()
	var hondo := 0
	var movil := false
	while p != null and p != j.mundo:
		if (p is PhysicsBody3D and not p is StaticBody3D) or p is Skeleton3D or p is BoneAttachment3D:
			movil = true
		hondo += 1
		p = p.get_parent()
	var sistema := _sistema(n).get_slice("/", 0)
	if movil:
		return "en cuerpo"
	if sistema in ["personas", "perro", "desvio_actores", "vecinos", "animales", "nico", "paseo", "manos"]:
		return "actor"
	if n.name.begins_with("Fundidas"):
		return "ya fundida"
	var mat = n.material_override if n.material_override else n.mesh.surface_get_material(0)
	var tipo := "otro material"
	if mat is BaseMaterial3D and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		tipo = "transparente"
	elif mat is ShaderMaterial:
		tipo = "sombreador"
	elif j.g._propios.has(mat):
		tipo = "liso que emite" if mat.emission_enabled else "liso"
	elif mat is BaseMaterial3D and mat.vertex_color_use_as_albedo and mat.albedo_texture == null:
		tipo = "color por vértice"
	elif mat is BaseMaterial3D and mat.albedo_texture != null:
		tipo = "con textura"
	var forma := "caja" if n.mesh is BoxMesh else ("cilindro" if n.mesh is CylinderMesh else "malla")
	return "%s %s %s" % ["directa" if hondo == 1 else "anidada", forma, tipo]


func _superficies(n: GeometryInstance3D) -> int:
	if n is MeshInstance3D:
		return n.mesh.get_surface_count() if n.mesh else 0
	if n is MultiMeshInstance3D:
		return n.multimesh.mesh.get_surface_count() if n.multimesh and n.multimesh.mesh else 0
	return 1


func anotar(nombre: String):
	var rid: RID = j.vista.get_viewport_rid()
	var visibles := 0.0
	var sombra := 0.0
	var total := 0.0
	var objetos := 0.0
	var objetos_sombra := 0.0
	var primitivas := 0.0
	var primitivas_sombra := 0.0
	var n := 30
	for i in n:
		await process_frame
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
		objetos += RenderingServer.viewport_get_render_info(
			rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME
		)
		objetos_sombra += RenderingServer.viewport_get_render_info(
			rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME
		)
		primitivas += RenderingServer.viewport_get_render_info(
			rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME
		)
		primitivas_sombra += RenderingServer.viewport_get_render_info(
			rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
			RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME
		)
		total += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var cam: Camera3D = j.vista.get_camera_3d()
	var planos := cam.get_frustum()
	var ojo := cam.global_position
	var luces := {"con_sombra": 0, "sin_sombra": 0}
	for l in j.mundo.find_children("*", "Light3D", true, false):
		if l.is_visible_in_tree():
			luces["con_sombra" if l.shadow_enabled else "sin_sombra"] += 1
	var grupos := {}
	var clases := {}
	var clases_sistema := {}
	for l in j.mundo.find_children("*", "Label3D", true, false):
		if l.is_visible_in_tree() and l.layers & cam.cull_mask != 0:
			var dl: float = l.global_position.distance_to(ojo)
			if (
				(l.visibility_range_end == 0.0 or dl < l.visibility_range_end)
				and cam.is_position_in_frustum(l.global_position)
			):
				clases["letras"] = clases.get("letras", 0) + 1
	var repetidas := {}
	var mascara: int = cam.cull_mask
	for g in j.mundo.find_children("*", "GeometryInstance3D", true, false):
		if not g.is_visible_in_tree() or g.layers & mascara == 0:
			continue
		var s := _superficies(g)
		if s == 0:
			continue
		var caja: AABB = g.global_transform * g.get_aabb()
		var centro := caja.get_center()
		var radio := caja.size.length() * .5
		var d := centro.distance_to(ojo)
		if g.visibility_range_end > 0.0 and d - radio > g.visibility_range_end:
			continue
		var adentro := true
		for p in planos:
			if p.distance_to(centro) > radio:
				adentro = false
				break
		var proyecta: bool = g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not adentro and not (proyecta and d - radio < SOMBRA):
			continue
		var clave := _sistema(g)
		if adentro:
			var c := _clase(g)
			clases[c] = clases.get(c, 0) + s
			if detalle:
				var cs := c + " · " + clave
				clases_sistema[cs] = clases_sistema.get(cs, 0) + s
		if not grupos.has(clave):
			grupos[clave] = [0, 0, 0, 0]
		var fila: Array = grupos[clave]
		fila[3] += 1
		if adentro:
			fila[0] += s
			if proyecta:
				fila[1] += s
		if proyecta and d - radio < SOMBRA:
			fila[2] += s
		if detalle and g is MeshInstance3D and (adentro or proyecta):
			var mat = g.material_override if g.material_override else g.mesh.surface_get_material(0)
			var rep := "%s · %s · %s · %s" % [clave, _malla(g.mesh), _material(mat), _quieta(g)]
			repetidas[rep] = repetidas.get(rep, 0) + 1
	var orden := grupos.keys()
	orden.sort_custom(func(a, b): return grupos[a][0] + grupos[a][2] > grupos[b][0] + grupos[b][2])
	var suma := [0, 0, 0]
	for k in orden:
		for i in 3:
			suma[i] += grupos[k][i]
	print(
		(
			"  %-16s %s · llamadas %4.0f (visibles %4.0f · sombra %4.0f) · objetos %4.0f + %4.0f · primitivas %6.0f + %6.0f · luces con sombra %d, sin %d · superficies en cuadro %d (proyectan %d) · proyectan a %d m: %d"
			% [
				nombre,
				j.hud.reloj.text,
				total / n,
				visibles / n,
				sombra / n,
				objetos / n,
				objetos_sombra / n,
				primitivas / n,
				primitivas_sombra / n,
				luces.con_sombra,
				luces.sin_sombra,
				suma[0],
				suma[1],
				int(SOMBRA),
				suma[2]
			]
		)
	)
	var calidad := str(j.ajustes.valores.get("calidad", "-"))
	var fotos := _arg("--fotos", "")
	if fotos != "":
		# Un cuadro de la vista del juego (nunca el escritorio), para comparar dos corridas a ojo o por píxel.
		await RenderingServer.frame_post_draw
		j.vista.get_texture().get_image().save_png("%s/%s_%s.png" % [fotos, nombre, calidad.to_lower()])
	if "--sombras" in OS.get_cmdline_user_args():
		# Cuánto pone cada luz con sombra: su mapa y la pasada de más de las mallas que toca con otra.
		for l in j.mundo.find_children("*", "Light3D", true, false):
			if not l.is_visible_in_tree() or not l.shadow_enabled:
				continue
			l.shadow_enabled = false
			await cuadros(6)
			var sin := RenderingServer.viewport_get_render_info(
				rid,
				RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
				RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
			)
			l.shadow_enabled = true
			await cuadros(6)
			print(
				(
					"      sin la sombra de %s (%s): %d llamadas visibles (%+d)"
					% [l.name, l.get_class(), sin, sin - visibles / n]
				)
			)
			filas.append([nombre, calidad, "(sin la sombra de %s)" % l.name, sin, "", "", ""])
	filas.append([nombre, calidad, "(servidor: visibles)", "%.0f" % (visibles / n), "", "", ""])
	filas.append([nombre, calidad, "(servidor: sombra)", "%.0f" % (sombra / n), "", "", ""])
	filas.append([nombre, calidad, "(servidor: total del cuadro)", "%.0f" % (total / n), "", "", ""])
	for i in orden.size():
		var k: String = orden[i]
		var fila: Array = grupos[k]
		filas.append([nombre, calidad, k, fila[0], fila[1], fila[2], fila[3]])
		if i < 14:
			print(
				(
					"      %-34s en cuadro %4d (proyectan %4d) · proyectan cerca %4d · %4d mallas"
					% [k, fila[0], fila[1], fila[2], fila[3]]
				)
			)
	var orden_clases := clases.keys()
	orden_clases.sort_custom(func(a, b): return clases[a] > clases[b])
	var partes := []
	for k in orden_clases:
		partes.append("%s %d" % [k, clases[k]])
		filas.append([nombre, calidad, "(clase) " + k, clases[k], "", "", ""])
	print("      clases en cuadro: ", " · ".join(partes))
	if detalle:
		var ocs := clases_sistema.keys()
		ocs.sort_custom(func(a, b): return clases_sistema[a] > clases_sistema[b])
		for i in mini(ocs.size(), 60):
			print("        %4d  %s" % [clases_sistema[ocs[i]], ocs[i]])
	if detalle:
		var rep := repetidas.keys()
		rep.sort_custom(func(a, b): return repetidas[a] > repetidas[b])
		for i in mini(rep.size(), 70):
			if repetidas[rep[i]] < 3:
				break
			print("        ×%3d  %s" % [repetidas[rep[i]], rep[i]])
