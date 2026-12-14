extends RefCounted
## Todas las dimensiones están en metros. Las piezas estáticas comparten geometría y materiales.
var _cube := BoxMesh.new()
var _materials := {}
var _cylinders := {}
var _cube_shape := BoxShape3D.new()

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

func label(parent:Node3D, txt:String, pos:Vector3, width:float, color:String="#ffefc8", yaw:float=0.0) -> Label3D:
	var n := Label3D.new()
	n.text = txt
	n.font_size = 46
	n.outline_size = 0
	n.modulate = Color(color)
	n.position = pos
	n.rotation.y = yaw
	n.double_sided = false
	n.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(n)
	var font := ThemeDB.fallback_font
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
