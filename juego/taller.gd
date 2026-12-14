extends RefCounted
## Todas las dimensiones están en metros. Las piezas estáticas comparten geometría y materiales.
var _cube := BoxMesh.new()
var _materials := {}
var _cylinders := {}
var _cube_shape := BoxShape3D.new()
var _texturas_mancha := {}
## Letras del mundo: cartel condensado y grueso para la cartelería, siete segmentos para los visores
## y birome para lo que alguien escribió a mano. Las tres son OFL y están en `fuentes/`.
var cartel := _variante(preload("res://fuentes/Oswald-Variable.ttf"),600)
var visor := _variante(preload("res://fuentes/DSEG7Classic-Bold.ttf"),0,[cartel])
var mano := _variante(preload("res://fuentes/Caveat-Variable.ttf"),600)

func _variante(base:FontFile, peso:int, respaldo:Array[Font]=[]) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = base
	if peso > 0:
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):peso}
	f.fallbacks = respaldo
	return f
## Etiquetas de la góndola: un atlas pintado por herramientas/etiquetas.py y la tabla de marcas.gd.
const MARCAS = preload("res://marcas.gd")
const ATLAS = preload("res://texturas/etiquetas.png")
var _quad := QuadMesh.new()
var _tubo:ArrayMesh
var _materiales_marca := {}
var _material_atlas:ShaderMaterial

func material(color:String, glow:float = 0.0) -> StandardMaterial3D:
	var key := color + "/" + str(glow)
	if not _materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.92
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = Color(color)
			m.emission_energy_multiplier = glow
		_materials[key] = m
	return _materials[key]

func box(parent:Node3D, pos:Vector3, size:Vector3, color:String, solid:bool=false, glow:float=0.0, yaw:float=0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _cube
	n.material_override = material(color,glow)
	n.position = pos
	n.rotation.y = yaw
	n.scale = size
	parent.add_child(n)
	if solid:
		var body := StaticBody3D.new()
		parent.add_child(body)
		body.position = pos
		body.rotation.y = yaw
		shape(body,size)
	if glow > 0.0 or size.length_squared() < 0.045:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func shape(body:CollisionObject3D, size:Vector3):
	var col := CollisionShape3D.new()
	var form := BoxShape3D.new()
	form.size = size
	col.shape = form
	body.add_child(col)

func label(parent:Node3D, txt:String, pos:Vector3, width:float, color:String="#ffefc8", yaw:float=0.0, fuente:Font=null) -> Label3D:
	var n := Label3D.new()
	var font:Font = fuente if fuente else cartel
	n.font = font
	n.text = txt
	n.font_size = 46
	n.outline_size = 0
	n.modulate = Color(color)
	n.position = pos
	n.rotation.y = yaw
	n.double_sided = false
	n.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(n)
	var longest := 1.0
	for line in txt.split("\n"):
		longest = maxf(longest, font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,46).x)
	n.pixel_size = width / longest
	return n

func cyl(parent:Node3D, pos:Vector3, radius:float, height:float, color:String, sides:int=8) -> MeshInstance3D:
	if not _cylinders.has(sides):
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 1.0
		cylinder.bottom_radius = 1.0
		cylinder.height = 1.0
		cylinder.radial_segments = sides
		cylinder.rings = 0
		_cylinders[sides] = cylinder
	var n := MeshInstance3D.new()
	n.mesh = _cylinders[sides]
	n.material_override = material(color)
	n.scale = Vector3(radius,height,radius)
	n.position = pos
	parent.add_child(n)
	return n

func light(parent:Node3D, pos:Vector3, color:String, energy:float, radius:float) -> OmniLight3D:
	var n := OmniLight3D.new()
	n.position = pos
	n.light_color = Color(color)
	n.light_energy = energy
	n.omni_range = radius
	n.omni_attenuation = 1.35
	parent.add_child(n)
	return n

func action(parent:Node3D, pos:Vector3, size:Vector3, id:String, prompt:String) -> Area3D:
	var a := Area3D.new()
	a.name = "Uso_" + id
	a.position = pos
	a.collision_layer = 2
	a.collision_mask = 0
	a.monitoring = false
	a.set_meta("id",id)
	a.set_meta("prompt",prompt)
	parent.add_child(a)
	shape(a,size)
	a.add_to_group("interactivos")
	return a

## Mancha plana pegada al piso: barro, aceite o una pisada. No tiene espesor y el borde se funde,
## así no parece un disco apoyado. Devuelve el plano con su propio material para poder desvanecerlo.
func mancha(parent:Node3D, pos:Vector3, tam:Vector2, color:String, forma:="barro", semilla:=0, yaw:=0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = tam
	n.mesh = plano
	var m := StandardMaterial3D.new()
	m.albedo_texture = _textura_mancha(forma,semilla%4)
	m.albedo_color = Color(color)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = .32 if forma!="pisada" else .6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	return n

func _textura_mancha(forma:String, variante:int) -> ImageTexture:
	var clave := forma+str(variante)
	if _texturas_mancha.has(clave): return _texturas_mancha[clave]
	var lado := 64
	var img := Image.create(lado,lado,false,Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 412+variante*31+(7 if forma=="pisada" else 0)
	ruido.frequency = .09
	for y in lado:
		for x in lado:
			var u := (x+.5)/lado*2.0-1.0
			var v := (y+.5)/lado*2.0-1.0
			var a := 0.0
			if forma=="mano":
				# Palma apoyada en un vidrio: la palma carga más barro que los dedos y el pulgar se abre.
				var palma := 1.0-Vector2(u/.5,(v-.3)/.42).length()
				var dedos := 0.0
				for d in [[-.36,-.62,.1],[-.12,-.78,.11],[.12,-.74,.11],[.35,-.52,.095]]:
					dedos = maxf(dedos,_trazo(Vector2(u,v),Vector2(d[0]*.85,-.05),Vector2(d[0],d[1]),d[2]))
				var pulgar := _trazo(Vector2(u,v),Vector2(.38,.3),Vector2(.74,-.02),.1)
				a = clampf(maxf(palma*4.0,maxf(dedos,pulgar)*.8),0.0,1.0)
				a *= .55+.45*ruido.get_noise_2d(x*3.0,y*3.0)
			elif forma=="pisada":
				# Suela de bota: puntera ancha, arco angosto y taco, con dibujo de tacos.
				var punta := 1.0-Vector2(u/.82,(v+.38)/.58).length()
				var taco := 1.0-Vector2(u/.66,(v-.58)/.36).length()
				var arco := 1.0-Vector2(u/.5,(v-.12)/.45).length()
				a = clampf(maxf(maxf(punta,taco),arco)*5.0,0.0,1.0)
				if int((v+1.0)*9.0)%2==0: a *= .78
				a *= .75+.25*ruido.get_noise_2d(x*2.0,y*2.0)
			else:
				# Borde irregular que se desvanece y un centro más cargado.
				var r := Vector2(u,v).length()+ruido.get_noise_2d(x,y)*.32
				a = clampf((1.0-r)*2.6,0.0,1.0)
				a *= .78+.22*ruido.get_noise_2d(x*3.0+50,y*3.0)
			img.set_pixel(x,y,Color(1,1,1,clampf(a,0.0,1.0)))
	var t := ImageTexture.create_from_image(img)
	_texturas_mancha[clave] = t
	return t

# Cápsula de `a` a `b` con radio `r`: 1 en el eje, 0 en el borde.
func _trazo(p:Vector2, a:Vector2, b:Vector2, r:float) -> float:
	var ab := b-a
	var k := clampf((p-a).dot(ab)/ab.length_squared(),0.0,1.0)
	return clampf((1.0-p.distance_to(a+ab*k)/r)*3.0,0.0,1.0)

## Rectángulo de la etiqueta en el atlas (posición y tamaño en UV), sin el margen de la celda.
func celda(id:String) -> Rect2:
	var n:int = MARCAS.PRODUCTOS[id].celda
	var paso := Vector2(1.0/MARCAS.COLUMNAS,1.0/MARCAS.FILAS)
	var borde := paso*MARCAS.MARGEN*1.06
	return Rect2(Vector2(n%MARCAS.COLUMNAS,n/MARCAS.COLUMNAS)*paso+borde,paso-borde*2.0)

func marca(id:String) -> Dictionary:
	return MARCAS.PRODUCTOS[id]

## Material compartido por las etiquetas en MultiMesh: cada instancia lleva su celda en INSTANCE_CUSTOM.
func material_atlas() -> ShaderMaterial:
	if _material_atlas: return _material_atlas
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_back;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
void vertex() { UV = INSTANCE_CUSTOM.xy + UV * INSTANCE_CUSTOM.zw; }
void fragment() {
	ALBEDO = texture(atlas, UV).rgb;
	ROUGHNESS = 0.72;
}"""
	_material_atlas = ShaderMaterial.new()
	_material_atlas.shader = sh
	_material_atlas.set_shader_parameter("atlas",ATLAS)
	return _material_atlas

## Material de una sola marca, para piezas sueltas fuera de los lotes.
func material_marca(id:String) -> StandardMaterial3D:
	if not _materiales_marca.has(id):
		var r := celda(id)
		var m := StandardMaterial3D.new()
		m.albedo_texture = ATLAS
		m.uv1_scale = Vector3(r.size.x,r.size.y,1)
		m.uv1_offset = Vector3(r.position.x,r.position.y,0)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = .72
		_materiales_marca[id] = m
	return _materiales_marca[id]

## Plano impreso de ancho x alto que mira a +Z local; `inclinar` lo acuesta (-PI/2 mira arriba).
func etiqueta(parent:Node3D, pos:Vector3, tam:Vector2, id:String, yaw:=0.0, inclinar:=0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _quad
	n.material_override = material_marca(id)
	n.position = pos
	n.rotation = Vector3(inclinar,yaw,0)
	n.scale = Vector3(tam.x,tam.y,1)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

## Etiqueta envolvente de botella o lata, con un logo de frente hacia +Z.
func etiqueta_tubo(parent:Node3D, pos:Vector3, radio:float, alto:float, id:String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = tubo()
	n.material_override = material_marca(id)
	n.position = pos
	n.rotation.y = -PI/2
	n.scale = Vector3(radio,alto,radio)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

## Tubo abierto de radio y alto 1, con U alrededor y V de arriba abajo.
func tubo() -> ArrayMesh:
	if _tubo: return _tubo
	var lados := 14
	var v := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in lados+1:
		var a := float(i)/lados*TAU
		var d := Vector3(sin(a),0,cos(a))
		for k in 2:
			v.append(d+Vector3.UP*(.5-k))
			nor.append(d)
			uv.append(Vector2(float(i)/lados,k))
	for i in lados:
		var b := i*2
		idx.append_array([b,b+2,b+1,b+1,b+2,b+3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	_tubo = ArrayMesh.new()
	_tubo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return _tubo

## Funde en pocas mallas las cajas sueltas de `raiz` que nadie más vuelve a tocar: color liso, sin
## brillo ni transparencia y sin hijos. Cada caja era una llamada de dibujo (más una por luz).
## Las agrupa por celdas de `celda` metros, así cada malla sigue alcanzada por las mismas pocas luces.
## No toca lo que el script de `raiz` guarda en sus variables ni lo que se pasa en `guardar`.
func fundir(raiz:Node3D, guardar:Array = [], celda := 4.0) -> int:
	var tocados := {}
	for n in guardar: tocados[n] = true
	for p in raiz.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: _referidos(raiz.get(p.name),tocados)
	var lisos := {}
	for m in _materials.values():
		if not m.emission_enabled: lisos[m] = true
	var grupos := {}
	var fundidas := 0
	for n in raiz.get_children():
		if not (n is MeshInstance3D) or tocados.has(n) or n.mesh!=_cube or not n.visible: continue
		if n.get_child_count()>0 or not lisos.has(n.material_override) or n.get_groups().size()>0: continue
		var clave := Vector3i(floori(n.position.x/celda),floori(n.position.z/celda),n.cast_shadow)
		if not grupos.has(clave): grupos[clave] = []
		grupos[clave].append(n)
	var cubo := _cube.get_mesh_arrays()
	var vertices:PackedVector3Array = cubo[Mesh.ARRAY_VERTEX]
	var normales:PackedVector3Array = cubo[Mesh.ARRAY_NORMAL]
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.92
	for clave in grupos:
		if grupos[clave].size()<2: continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n in grupos[clave]:
			var t:Transform3D = n.transform
			var giro := t.basis.inverse().transposed()
			var tinte:Color = n.material_override.albedo_color
			for i in cubo[Mesh.ARRAY_INDEX]:
				st.set_color(tinte)
				st.set_normal((giro*normales[i]).normalized())
				st.add_vertex(t*vertices[i])
			raiz.remove_child(n)
			n.queue_free()
			fundidas += 1
		var junta := MeshInstance3D.new()
		junta.name = "Fundidas"
		junta.mesh = st.commit()
		junta.material_override = mat
		junta.cast_shadow = clave.z
		raiz.add_child(junta)
	return fundidas

func _referidos(v, tocados:Dictionary):
	if v is Node: tocados[v] = true
	elif v is Array:
		for x in v: _referidos(x,tocados)
	elif v is Dictionary:
		for k in v:
			_referidos(k,tocados)
			_referidos(v[k],tocados)
