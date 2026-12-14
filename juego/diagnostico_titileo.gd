extends SceneTree
## Busca caras que se pelean por el mismo lugar en la profundidad: triángulos de mallas visibles con
## la misma orientación, a menos de 2 mm entre planos y que se solapan. Lista los pares por pieza.
## Ejecutar con --headless --script res://diagnostico_titileo.gd [-- --todos]
const DISTANCIA := .002
const AREA_MINIMA := .00002
var j
var cajas := []

func _initialize():
	call_deferred("ejecutar")

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	await process_frame
	var tris := []
	var mallas := _mallas(j.mundo)
	for n in mallas:
		if n.mesh is BoxMesh: cajas.append(n)
	for n in mallas:
		var caras:PackedVector3Array = n.mesh.get_faces()
		var t:Transform3D = n.global_transform
		for i in range(0,caras.size(),3):
			var a:Vector3 = t*caras[i]
			var b:Vector3 = t*caras[i+1]
			var c:Vector3 = t*caras[i+2]
			# Godot arma las caras de frente en sentido horario.
			var nor := (c-a).cross(b-a)
			if nor.length_squared()<1e-12: continue
			nor = nor.normalized()
			tris.append([a,b,c,nor,nor.dot(a),n,i/3])
	print("triángulos: ",tris.size())
	# Baldes por orientación redondeada y por plano cada medio centímetro.
	var baldes := {}
	for k in tris.size():
		var nor:Vector3 = tris[k][3]
		var clave := [roundi(nor.x*200),roundi(nor.y*200),roundi(nor.z*200),floori(tris[k][4]/.005)]
		var s := str(clave)
		if not baldes.has(s): baldes[s] = []
		baldes[s].append(k)
	var pares := {}
	for s in baldes:
		var lista:Array = baldes[s]
		var clave = str_to_var(s)
		var vecinos:Array = lista.duplicate()
		var otro := str([clave[0],clave[1],clave[2],clave[3]+1])
		if baldes.has(otro): vecinos.append_array(baldes[otro])
		for x in lista.size():
			var p:Array = tris[lista[x]]
			for y in range(x+1,vecinos.size()):
				var q:Array = tris[vecinos[y]]
				if p[5]==q[5] and (not _fundida(p[5]) or p[6]/12==q[6]/12): continue
				if p[3].dot(q[3])<.9995 or absf(p[4]-q[4])>DISTANCIA: continue
				var centro := Vector3.ZERO
				var area := _solape(p,q)
				if area<AREA_MINIMA: continue
				# Si el punto del solape apenas afuera de la cara cae dentro de otra caja, no se ve.
				if _tapado(_centro,p[3],p[5],q[5]): continue
				var etiqueta := _nombre(p[5])+"  <>  "+_nombre(q[5])
				centro = _centro
				if not pares.has(etiqueta): pares[etiqueta] = {"area":0.0,"veces":0,"lugar":centro,"normal":p[3],"dist":absf(p[4]-q[4])}
				pares[etiqueta].area += area
				pares[etiqueta].veces += 1
	var orden := pares.keys()
	orden.sort_custom(func(a,b): return pares[a].area>pares[b].area)
	var total := 0.0
	for e in orden: total += pares[e].area
	print("pares coplanares con solape: %d  ·  área total %.2f m²" % [orden.size(),total])
	for e in orden.slice(0,orden.size() if "--todos" in OS.get_cmdline_user_args() else 80):
		var d:Dictionary = pares[e]
		print("%7.4f m²  %3d tri  d=%.1fmm  n=%s  en %s  %s" % [d.area,d.veces,d.dist*1000.0,_corto(d.normal),_corto(d.lugar),e])
	quit(0)

func _mallas(raiz:Node) -> Array:
	var r := []
	for n in raiz.get_children():
		if n is Node3D and not n.visible: continue
		if n is MeshInstance3D and n.mesh: r.append(n)
		r.append_array(_mallas(n))
	return r

func _fundida(n:MeshInstance3D) -> bool:
	return n.name.begins_with("Fundidas")

func _nombre(n:MeshInstance3D) -> String:
	var color := ""
	if n.material_override is StandardMaterial3D:
		color = n.material_override.albedo_color.to_html(false)
	var tam := n.scale
	if n.mesh is BoxMesh: tam *= (n.mesh as BoxMesh).size
	var tipo := "caja" if n.mesh is BoxMesh else n.mesh.get_class().replace("Mesh","").to_lower()
	return "%s/%s %s en %s%s" % [_bloque(n),tipo,_corto(tam),_corto(n.global_position),(" #"+color) if color!="" else ""]

func _bloque(n:Node) -> String:
	while n and n.get_parent()!=j.mundo: n = n.get_parent()
	if not n: return "?"
	if n.get_script(): return n.get_script().resource_path.get_file().get_basename()
	return n.name

func _corto(v:Vector3) -> String:
	return "(%.2f,%.2f,%.2f)" % [v.x,v.y,v.z]

# Área común de dos triángulos casi coplanares, proyectados sobre el plano del primero.
func _solape(p:Array, q:Array) -> float:
	var nor:Vector3 = p[3]
	var u := nor.cross(Vector3.UP if absf(nor.y)<.9 else Vector3.RIGHT).normalized()
	var v := nor.cross(u)
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for i in 3:
		a.append(Vector2(p[i].dot(u),p[i].dot(v)))
		b.append(Vector2(q[i].dot(u),q[i].dot(v)))
	if Geometry2D.is_polygon_clockwise(a): a.reverse()
	if Geometry2D.is_polygon_clockwise(b): b.reverse()
	var area := 0.0
	var suma := Vector2.ZERO
	for poli in Geometry2D.intersect_polygons(a,b):
		var s := absf(_area(poli))
		area += s
		var c := Vector2.ZERO
		for punto in poli: c += punto
		suma += c/poli.size()*s
	if area>0.0:
		var c2 := suma/area
		_centro = u*c2.x+v*c2.y+nor*p[4]
	return area

var _centro := Vector3.ZERO

func _tapado(punto:Vector3, nor:Vector3, a:MeshInstance3D, b:MeshInstance3D) -> bool:
	var afuera := punto+nor*.004
	for c in cajas:
		if c==a or c==b: continue
		var l:Vector3 = c.global_transform.affine_inverse()*afuera
		var m:Vector3 = (c.mesh as BoxMesh).size*.5
		if absf(l.x)<m.x and absf(l.y)<m.y and absf(l.z)<m.z: return true
	return false

func _area(poli:PackedVector2Array) -> float:
	var s := 0.0
	for i in poli.size():
		s += poli[i].cross(poli[(i+1)%poli.size()])
	return s*.5
