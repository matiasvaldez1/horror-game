extends SceneTree
## Caras coplanares (titileo de z-fighting): dos mallas distintas con caras paralelas, mirando para el
## mismo lado, a menos de TOLERANCIA y que se pisan en más de AREA_MIN. Mira cada caja suelta (arranca
## con --sin-fundir) y los carteles de texto como el rectángulo que ocupan.
##   "./Jugar El Desvío.command" --headless --script res://pruebas/prueba_coplanares.gd -- --sin-fundir
## Opciones: --ocultos (también lo que está oculto al cargar: lo de las 03:12, la gente, los carteles
## que se prenden), --todo (lista cada par, no solo los primeros 40).
const TOLERANCIA := .002
const AREA_MIN := .0001
## Lo que no entra: lo que se mueve o se anima (gente, perro, objetos sueltos, la lluvia) y el reflejo.
const AFUERA := ["Gente", "Perro", "Objetos", "Clima", "Espejo"]

## Pares conocidos que no se arreglan acá: piezas que se mueven o que son de otro sistema, y caras que dan
## contra una pared o quedan ocultas en el escondite de lo que todavía no aparece. [zona, motivo]
var CONOCIDOS := [
	[AABB(Vector3(-1.3, .85, 1.9), Vector3(1.6, .45, .9)), "cajón de la caja (mostrador.gd), se abre y se cierra"],
	[AABB(Vector3(1.18, .9, -3.75), Vector3(.6, .15, .3)), "bandeja de la ventanilla (mostrador.gd)"],
	[AABB(Vector3(-2.5, 1.1, 2.1), Vector3(.4, .3, .3)), "dial de la radio (radio.gd)"],
	[AABB(Vector3(11.4, .2, -1.7), Vector3(.5, .4, .5)), "tapa y bolsa del tacho del baño (tareas.gd)"],
	[AABB(Vector3(-2.2, .2, -8.9), Vector3(.5, .4, .6)), "tapa y bolsa del tacho del playón (tareas.gd)"],
	[AABB(Vector3(2.3, .2, 4.4), Vector3(.6, .4, .6)), "tapa y bolsa del tacho del shop (mate.gd, tareas.gd)"],
	[AABB(Vector3(51, 1.2, 85.5), Vector3(2, .6, 1.2)), "techo del remís estacionado (afueras.gd)"],
	[AABB(Vector3(-1.5, 0, -1), Vector3(3, 2, 3.2)), "camión guardado bajo el piso hasta la hora muerta"],
	[AABB(Vector3(11.7, 2.2, -1.1), Vector3(.2, .6, .2)), "canto del dintel del baño contra el muro"],
	[AABB(Vector3(.6, .6, -4.25), Vector3(.25, .3, .2)), "herraje de la puerta corrediza (se mueve)"],
	[AABB(Vector3(-.85, .6, -4.25), Vector3(.25, .3, .2)), "herraje de la puerta corrediza (se mueve)"],
	[AABB(Vector3(-1.6, 1.2, 4.85), Vector3(.6, 1.0, .1)), "fondo de la cigarrera contra la pared"],
	[AABB(Vector3(-16, -.05, 5.1), Vector3(7, .1, .3)), "base del zócalo de la gomería sobre su piso pintado"],
	[AABB(Vector3(1.6, -.2, 4.9), Vector3(.2, .2, .3)), "canto de las losas del shop y del depósito, dentro del muro"],
	[AABB(Vector3(10.3, .25, .5), Vector3(2.0, .7, 4.4)), "auto de Nico estacionado (desvio_auto.gd)"],
]
var conocidos := 0
var fallos := 0
var j
var tris := []
var cubetas := {}


func _initialize():
	call_deferred("ejecutar")


func ejecutar():
	if not "--sin-fundir" in OS.get_cmdline_user_args():
		printerr("Correr con -- --sin-fundir: las cajas fundidas por celda no se distinguen entre sí.")
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await process_frame
	j = current_scene
	var ocultos := "--ocultos" in OS.get_cmdline_user_args()
	var t0 := Time.get_ticks_msec()
	var mallas := 0
	for n in j.mundo.find_children("*", "GeometryInstance3D", true, false):
		if _afuera(n) or (not ocultos and not n.is_visible_in_tree()):
			continue
		if n is MeshInstance3D and n.mesh:
			_mallas(n)
			mallas += 1
		elif n is Label3D and n.text != "":
			_letras(n)
			mallas += 1
	var pares := _pares()
	pares.sort_custom(func(a, b): return a[2] > b[2])
	var vistos := {}
	var lista := []
	for p in pares:
		var clave := "%s|%s" % [_nombre(p[0]), _nombre(p[1])]
		if vistos.has(clave):
			continue
		vistos[clave] = true
		var motivo := _conocido(p[3])
		if motivo != "":
			conocidos += 1
			if "--todo" in OS.get_cmdline_user_args():
				print("conocido  %s  ↔  %s  (%s)" % [_nombre(p[0]), _nombre(p[1]), motivo])
			continue
		lista.append(p)
	var tope := lista.size() if "--todo" in OS.get_cmdline_user_args() else mini(lista.size(), 40)
	for i in tope:
		var p: Array = lista[i]
		printerr(
			(
				"COPLANAR  %s  ↔  %s  en %s  separación %.1f mm  área %.0f cm²"
				% [_nombre(p[0]), _nombre(p[1]), _redondo(p[3]), p[4] * 1000.0, p[2] * 1e4]
			)
		)
	fallos = lista.size()
	print(
		(
			"COPLANARES | %d mallas, %d triángulos, %d pares nuevos, %d conocidos · %.1f s"
			% [mallas, tris.size(), lista.size(), conocidos, (Time.get_ticks_msec() - t0) / 1000.0]
		)
	)
	print("COPLANARES | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(1 if fallos > 0 else 0)


func _conocido(p: Vector3) -> String:
	for c in CONOCIDOS:
		if (c[0] as AABB).has_point(p):
			return c[1]
	return ""


func _afuera(n: Node) -> bool:
	var p := n.get_parent()
	while p and p != j.mundo:
		if p is RigidBody3D or p.name in AFUERA or p is CharacterBody3D:
			return true
		if p == j.perro or p == j.gente or p == j.objetos or p == j.clima:
			return true
		p = p.get_parent()
	if n is GeometryInstance3D:
		var m = n.material_override
		# Las manchas transparentes y los vidrios se ordenan, no titilan contra la pared.
		if m is BaseMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return true
	return n.name in AFUERA


func _mallas(n: MeshInstance3D):
	var t := n.global_transform
	var caras := n.mesh.get_faces()
	for i in range(0, caras.size(), 3):
		_tri(n, t * caras[i], t * caras[i + 1], t * caras[i + 2])


## Un Label3D es un rectángulo en su plano XY, mirando a +Z (o a los dos lados).
func _letras(n: Label3D):
	var a := n.get_aabb()
	var t := n.global_transform
	var p0 := t * Vector3(a.position.x, a.position.y, 0)
	var p1 := t * Vector3(a.end.x, a.position.y, 0)
	var p2 := t * Vector3(a.end.x, a.end.y, 0)
	var p3 := t * Vector3(a.position.x, a.end.y, 0)
	_tri(n, p0, p2, p1)
	_tri(n, p0, p3, p2)


func _tri(n: Node, a: Vector3, b: Vector3, c: Vector3):
	# Godot dibuja de frente los triángulos en sentido horario.
	var normal := (c - a).cross(b - a)
	if normal.length_squared() < 1e-10:
		return
	normal = normal.normalized()
	var centro := (a + b + c) / 3.0
	# Lo que nadie ve: la base apoyada en el piso y los techos desde arriba.
	if (normal.y < -.99 and absf(centro.y) < .01) or (normal.y > .99 and centro.y > 3.4):
		return
	# Cantos enterrados: lo que no asoma sobre el pavimento.
	if normal.y < .99 and maxf(a.y, maxf(b.y, c.y)) < .005:
		return
	var d := normal.dot(a)
	var i := tris.size()
	tris.append([n, a, b, c, normal, d])
	var clave := _clave(normal, floori(d / TOLERANCIA))
	if not cubetas.has(clave):
		cubetas[clave] = []
	cubetas[clave].append(i)


func _clave(normal: Vector3, franja: int) -> String:
	return "%d,%d,%d|%d" % [roundi(normal.x * 40), roundi(normal.y * 40), roundi(normal.z * 40), franja]


func _pares() -> Array:
	var pares := []
	for clave in cubetas:
		var partes: PackedStringArray = (clave as String).split("|")
		var franja := int(partes[1])
		var lista: Array = cubetas[clave]
		for vecina in [franja, franja + 1]:
			var otra: Array = cubetas.get(partes[0] + "|" + str(vecina), [])
			for ia in lista:
				for ib in otra:
					if vecina == franja and ib <= ia:
						continue
					var ta: Array = tris[ia]
					var tb: Array = tris[ib]
					if ta[0] == tb[0] or ta[4].dot(tb[4]) < .9995 or absf(ta[5] - tb[5]) >= TOLERANCIA - 1e-5:
						continue
					if _mismo_material(ta[0], tb[0]) or (ta[0] is Label3D and tb[0] is Label3D):
						continue
					# Dos caras apenas inclinadas entre sí (el terreno del relieve contra una losa) pueden
					# coincidir en la cuenta del plano y estar a diez centímetros donde se pisan: vale la
					# separación de verdad, medida en el centro de la primera.
					if absf(tb[4].dot((ta[1] + ta[2] + ta[3]) / 3.0) - tb[5]) >= TOLERANCIA:
						continue
					var area := _solape(ta, tb)
					if area > AREA_MIN and not _tapada(ta, area) and not _tapada(tb, area):
						pares.append([ta[0], tb[0], area, (ta[1] + ta[2] + ta[3]) / 3.0, absf(ta[5] - tb[5])])
	return pares


## Una cara pegada a la cara opuesta de otro sólido (la tapa de un muro bajo la losa, el canto de un
## marco contra la pared) es interior: no se ve desde ningún lado.
func _tapada(t: Array, area: float) -> bool:
	var normal: Vector3 = -t[4]
	var d: float = -t[5]
	var franja := floori(d / TOLERANCIA)
	for f in [franja - 1, franja, franja + 1]:
		for i in cubetas.get(_clave(normal, f), []):
			var o: Array = tris[i]
			if o[0] == t[0] or absf(o[5] - d) >= TOLERANCIA or o[4].dot(normal) < .9995:
				continue
			if _solape(t, o) >= area * .9:
				return true
	return false


## Dos caras del mismo material y sin textura se pintan igual: si se pisan, no se nota.
func _mismo_material(a: Node, b: Node) -> bool:
	if not (a is MeshInstance3D and b is MeshInstance3D):
		return false
	var ma = a.material_override
	var mb = b.material_override
	if ma == mb:
		return true
	return (
		ma is BaseMaterial3D
		and mb is BaseMaterial3D
		and ma.albedo_texture == null
		and mb.albedo_texture == null
		and ma.albedo_color.is_equal_approx(mb.albedo_color)
		and ma.emission_enabled == mb.emission_enabled
	)


## Área común de dos triángulos casi coplanares, proyectados al plano del primero.
func _solape(ta: Array, tb: Array) -> float:
	var n: Vector3 = ta[4]
	var u := n.cross(Vector3.UP if absf(n.y) < .9 else Vector3.RIGHT).normalized()
	var v := n.cross(u)
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for k in 3:
		a.append(Vector2(u.dot(ta[1 + k]), v.dot(ta[1 + k])))
		b.append(Vector2(u.dot(tb[1 + k]), v.dot(tb[1 + k])))
	if Geometry2D.is_polygon_clockwise(a):
		a.reverse()
	if Geometry2D.is_polygon_clockwise(b):
		b.reverse()
	var total := 0.0
	for poli in Geometry2D.intersect_polygons(a, b):
		total += absf(_area(poli))
	return total


func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return s * .5


func _nombre(n: Node) -> String:
	var ruta := str(j.mundo.get_path_to(n))
	if n is MeshInstance3D and n.material_override is BaseMaterial3D:
		ruta += " (" + n.material_override.albedo_color.to_html(false) + ")"
	elif n is Label3D:
		ruta += " «" + n.text.left(16).replace("\n", " ") + "»"
	return ruta


func _redondo(p: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [p.x, p.y, p.z]
