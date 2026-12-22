extends RefCounted
## Lotes de noviembre. Cada rectángulo deja libre la cabecera, la cuneta y el acceso.
## Se comparte una mata de maíz entre todos los surcos. No hay nodos por planta.
const ARADO := [
	Rect2(-94, -73, 31, 38),
	Rect2(32, -47, 58, 13),
	Rect2(21, -13, 21, 27),
	Rect2(70, 1, 20, 26),
	Rect2(61, 12, 9, 15),
	Rect2(102, -13, 26, 30),
	Rect2(-93, -13, 33, 33),
	Rect2(-48, -73, 23, 38),
	Rect2(42, -73, 46, 24),
	Rect2(104, 54, 23, 10),
	Rect2(132, 1, 19, 49),
	Rect2(58, 117, 31, 16)
]
const MAIZ := [
	Rect2(-16, -72, 39, 36),
	Rect2(112, -72, 35, 37),
	Rect2(21, 16, 21, 30),
	Rect2(58, -12, 41, 11),
	Rect2(99, 36, 28, 14),
	Rect2(-56, -12, 25, 31)
]
var azar := RandomNumberGenerator.new()
var planta: ArrayMesh
var tierra: StandardMaterial3D


func montar(af):
	azar.seed = 141106
	var ruido := FastNoiseLite.new()
	ruido.seed = 412
	ruido.frequency = .11
	var textura := NoiseTexture2D.new()
	textura.width = 128
	textura.height = 128
	textura.seamless = true
	textura.noise = ruido
	var tonos := Gradient.new()
	tonos.colors = PackedColorArray([Color("#382522"), Color("#916951")])
	textura.color_ramp = tonos
	tierra = StandardMaterial3D.new()
	tierra.albedo_texture = textura
	tierra.vertex_color_use_as_albedo = true
	tierra.roughness = 1.
	tierra.metallic_specular = 0.
	planta = _maiz()
	for lote in ARADO + MAIZ:
		af._evitar.append(lote)
		_sembrar(af, lote, lote in MAIZ)


func _sembrar(af, lote: Rect2, verde: bool):
	# Eje local Z a lo largo de la hilera. Al costado de Los Talas se ven de punta.
	var cruzado := lote.position.y > -17 or lote.size.x > 45
	var ancho := lote.size.y if cruzado else lote.size.x
	var largo := lote.size.x if cruzado else lote.size.y
	var filas := roundi(ancho / (.8 if verde else .65))
	var paso := ancho / filas
	var raiz := MeshInstance3D.new()
	raiz.name = ("maiz_" if verde else "arado_") + str(int(lote.position.x)) + "_" + str(int(lote.position.y))
	raiz.position = Vector3(lote.get_center().x, -.078, lote.get_center().y)
	raiz.rotation.y = PI / 2 if cruzado else 0.
	raiz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	af.add_child(raiz)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(tierra)
	var matas: Array[Transform3D] = []
	for i in filas:
		var x := (i + .5) * paso - ancho / 2.
		var huella := i % 17 in [3, 6]
		var alto := .013 if huella else azar.randf_range(.045, .07)
		var tono := azar.randf_range(.63, .93) * (.62 if verde or huella else 1.)
		for lado in [-1., 1.]:
			var a := Vector3(x, alto, -largo * .5)
			var b := Vector3(x + paso * .5 * lado, 0., -largo * .5)
			var fin := Vector3.BACK * largo
			var puntos := [a, b, b + fin, a + fin]
			for k in [0, 1, 2, 0, 2, 3] if lado > 0 else [0, 2, 1, 0, 3, 2]:
				var p: Vector3 = puntos[k]
				var c := tono * (1. if p.y > 0 else .57)
				st.set_color(Color(c, c, c))
				st.set_normal(Vector3(lado * alto * 3., 1., 0.).normalized())
				st.set_uv(Vector2(p.x, p.z) * .39)
				st.add_vertex(p)
		if not verde or huella:
			continue
		var z := -largo * .5 + azar.randf_range(.18, .6)
		while z < largo * .5 - .15:
			var h := azar.randf_range(.54, .97) * (1. + .13 * sin(x + z * .4))
			var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(.82, h, .82))
			matas.append(Transform3D(base, Vector3(x + azar.randf_range(-.06, .06), alto - .012, z)))
			z += azar.randf_range(.42, .66)
	raiz.mesh = st.commit()
	if not verde:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = planta
	mm.instance_count = matas.size()
	for i in matas.size():
		mm.set_instance_transform(i, matas[i])
	var hojas := MultiMeshInstance3D.new()
	hojas.multimesh = mm
	hojas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hojas.visibility_range_end = 94.
	raiz.add_child(hojas)


func _maiz() -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.metallic_specular = 0.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	# Hojas alternas plegadas. El cogollo claro se mantiene erguido.
	for i in 8:
		var giro := Basis(Vector3.UP, i * 2.87)
		var alto := i * .093
		var raiz := Vector3.UP * maxf(0., alto - .16)
		var codo := Vector3(.20 - .019 * i, alto + .29, 0)
		var punta := Vector3(.5 - .06 * i, alto + .16 + i * .038, 0)
		var lado := Vector3.BACK * .067
		var puntos := [raiz, codo - lado, codo + lado, punta]
		# Las dos caras van en la malla, el revés con la normal dada vuelta (lo que hace cull_disabled): así
		# el material es el mismo programa que el de las cajas del pueblo y no compila uno propio.
		for cara in [[Vector3.UP, [0, 1, 2, 2, 1, 3]], [Vector3.DOWN, [0, 2, 1, 2, 3, 1]]]:
			for k in cara[1]:
				st.set_normal(cara[0])
				st.set_color(Color("#223922") if k == 0 else Color("#527039").lerp(Color("#95a94b"), i / 9.))
				st.add_vertex(giro * puntos[k])
	return st.commit()
