extends RefCounted
## Todas las dimensiones están en metros. Las piezas estáticas comparten geometría y materiales.
var _cube := BoxMesh.new()
var _materials := {}
## Los mismos materiales como claves, y las caras del cubo: fundir() los consulta en cada llamada.
var _propios := {}
var _cubo := []
var _cylinders := {}
var _cube_shape := BoxShape3D.new()
var _texturas_mancha := {}
var _imagenes_mancha := {}
## Letras del mundo: cartel condensado y grueso para la cartelería, siete segmentos para los visores
## y birome para lo que alguien escribió a mano. Las tres son OFL y están en `fuentes/`.
var cartel := _variante(preload("res://fuentes/Oswald-Variable.ttf"), 600)
var visor := _variante(preload("res://fuentes/DSEG7Classic-Bold.ttf"), 0, [cartel])
var mano := _variante(preload("res://fuentes/Caveat-Variable.ttf"), 600)


func _variante(base: FontFile, peso: int, respaldo: Array[Font] = []) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = base
	if peso > 0:
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): peso}
	f.fallbacks = respaldo
	return f


## Etiquetas de la góndola: un atlas pintado por herramientas/etiquetas.py y la tabla de marcas.gd.
const MARCAS = preload("res://marcas.gd")
const ATLAS = preload("res://texturas/etiquetas.png")
var _quad := QuadMesh.new()
var _tubo: ArrayMesh
var _materiales_marca := {}
var _material_atlas: ShaderMaterial
## Para medir (TN_MEDIR_SOMBREADORES): de dónde sale cada firma de `calentar`, {clave: [rutas]}.
var origenes := {}
var _origen := ""


## La huella de un calzado, plana y con la punta hacia +Z: la planta y, separado, el taco.
func suela(tam: Vector2) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for parte in [[.17, Vector2(.5, .33)], [-.345, Vector2(.38, .155)]]:
		var centro := Vector3(0, 0, parte[0] * tam.y)
		var radio: Vector2 = parte[1] * tam
		for i in 14:
			var a := TAU * i / 14.0
			var b := TAU * (i + 1) / 14.0
			st.add_vertex(centro)
			st.add_vertex(centro + Vector3(cos(a) * radio.x, 0, sin(a) * radio.y))
			st.add_vertex(centro + Vector3(cos(b) * radio.x, 0, sin(b) * radio.y))
	return st.commit()


func material(color: String, glow: float = 0.0) -> StandardMaterial3D:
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
		_propios[m] = true
	return _materials[key]


func box(
	parent: Node3D, pos: Vector3, size: Vector3, color: String, solid: bool = false, glow: float = 0.0, yaw: float = 0.0
) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _cube
	n.material_override = material(color, glow)
	n.position = pos
	n.rotation.y = yaw
	n.scale = size
	parent.add_child(n)
	if solid:
		var body := StaticBody3D.new()
		parent.add_child(body)
		body.position = pos
		body.rotation.y = yaw
		shape(body, size)
	if glow > 0.0 or size.length_squared() < 0.045:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func shape(body: CollisionObject3D, size: Vector3):
	var col := CollisionShape3D.new()
	var form := BoxShape3D.new()
	form.size = size
	col.shape = form
	body.add_child(col)


func label(
	parent: Node3D,
	txt: String,
	pos: Vector3,
	width: float,
	color: String = "#ffefc8",
	yaw: float = 0.0,
	fuente: Font = null
) -> Label3D:
	var n := Label3D.new()
	var font: Font = fuente if fuente else cartel
	n.font = font
	n.text = txt
	n.font_size = 46
	n.outline_size = 0
	n.modulate = Color(color)
	n.position = pos
	n.rotation.y = yaw
	n.double_sided = false
	# Lo pintado recibe la luz como todo: en el apagón no queda flotando en el negro. Los dígitos de siete
	# segmentos son luz propia; las otras pantallas lo dicen al crearse (shaded = false).
	n.shaded = font != visor
	n.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(n)
	ancho(n, width)
	# Cada combinación de banderas de un Label3D es otro sombreador. Lo que es luz propia (visores, pantallas,
	# el neón) va de las dos caras: el neón cuelga en el vidrio y los demás tienen la caja detrás, así que se
	# ven igual. Se mira al terminar el cuadro, cuando quien lo armó ya le apagó `shaded`.
	# Con una referencia débil: un cartel que se libera en el mismo cuadro no deja una captura muerta.
	_dos_caras.call_deferred(weakref(n))
	return n


func _dos_caras(ref: WeakRef):
	var n: Label3D = ref.get_ref()
	if n and not n.shaded:
		n.double_sided = true


## Ajusta el tamaño de un cartel para que su renglón más largo mida `width` metros.
## Un cartel que nace vacío no se mide: sin texto, el renglón de un píxel lo volvería gigante.
func ancho(n: Label3D, width: float):
	var longest := 0.0
	for line in n.text.split("\n"):
		longest = maxf(longest, n.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, n.font_size).x)
	if longest > 0.0:
		n.pixel_size = width / longest


func cyl(parent: Node3D, pos: Vector3, radius: float, height: float, color: String, sides: int = 8) -> MeshInstance3D:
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
	n.scale = Vector3(radius, height, radius)
	n.position = pos
	parent.add_child(n)
	return n


func light(parent: Node3D, pos: Vector3, color: String, energy: float, radius: float) -> OmniLight3D:
	var n := OmniLight3D.new()
	n.position = pos
	n.light_color = Color(color)
	n.light_energy = energy
	n.omni_range = radius
	n.omni_attenuation = 1.35
	parent.add_child(n)
	return n


func action(parent: Node3D, pos: Vector3, size: Vector3, id: String, prompt: String) -> Area3D:
	var a := Area3D.new()
	a.name = "Uso_" + id
	a.position = pos
	a.collision_layer = 2
	a.collision_mask = 0
	a.monitoring = false
	a.set_meta("id", id)
	a.set_meta("prompt", prompt)
	parent.add_child(a)
	shape(a, size)
	a.add_to_group("interactivos")
	return a


## Piso que se ensucia: una máscara en coordenadas de mundo (XZ) que tiñe el material del mismo piso.
## La tierra no es un plano apoyado encima, es el color del piso en ese lugar: no flota ni titila.
class Piso:
	extends RefCounted
	var zona: Rect2
	var alto: float
	var px: float
	var tam: Vector2i
	var color: Image
	var humedad: Image
	var tex_color: ImageTexture
	var tex_humedad: ImageTexture
	var marcas: Array = []
	var material: ShaderMaterial
	var _pendiente := false

	func _init(rect: Rect2, y: float, resolucion: float):
		zona = rect
		alto = y
		px = resolucion
		tam = Vector2i(ceili(rect.size.x * px), ceili(rect.size.y * px))
		color = Image.create(tam.x, tam.y, false, Image.FORMAT_RGBA8)
		humedad = Image.create(tam.x, tam.y, false, Image.FORMAT_L8)
		tex_color = ImageTexture.create_from_image(color)
		tex_humedad = ImageTexture.create_from_image(humedad)

	## Luz horneada sin sombreado (reflejos en el agua) en el rectángulo XZ `donde`.
	func reflejos(textura: Texture2D, donde: Rect2):
		material.set_shader_parameter("reflejos", textura)
		material.set_shader_parameter(
			"zona_reflejos", Vector4(donde.position.x, donde.position.y, 1.0 / donde.size.x, 1.0 / donde.size.y)
		)

	func contiene(p: Vector3) -> bool:
		return zona.has_point(Vector2(p.x, p.z)) and absf(p.y - alto) < .03

	## Rectángulo de píxeles que ocupa una mancha (con su giro), recortado a la máscara.
	func caja(m) -> Rect2i:
		var radio: float = m.tam.length() * .5
		var c := (Vector2(m.pos.x, m.pos.z) - zona.position) * px
		var r := Rect2i(
			Vector2i(floori(c.x - radio * px) - 1, floori(c.y - radio * px) - 1),
			Vector2i(ceili(radio * px * 2.0) + 3, ceili(radio * px * 2.0) + 3)
		)
		return r.intersection(Rect2i(Vector2i.ZERO, tam))

	## Vuelve a pintar un rectángulo desde cero con todas las manchas que lo tocan, en orden.
	func repintar(r: Rect2i):
		if r.size.x <= 0 or r.size.y <= 0:
			return
		color.fill_rect(r, Color(0, 0, 0, 0))
		humedad.fill_rect(r, Color(0, 0, 0))
		for m in marcas:
			if m.fuerza <= 0.0:
				continue
			var parte: Rect2i = m.caja.intersection(r)
			if parte.size.x <= 0 or parte.size.y <= 0:
				continue
			var forma: Image = m.muestra
			var ancho := forma.get_width()
			var largo := forma.get_height()
			var giro := Vector2(cos(m.yaw), sin(m.yaw))
			var tinte: Color = m.color
			var medida: Vector2 = m.tam
			var centro := Vector2(m.pos.x, m.pos.z)
			var fuerza: float = m.fuerza * tinte.a
			var humedo: float = m.humedad
			for y in range(parte.position.y, parte.end.y):
				for x in range(parte.position.x, parte.end.x):
					var d := zona.position + Vector2(x + .5, y + .5) / px - centro
					# Al espacio del plano que reemplaza: u sobre su X local y v sobre su Z local.
					var u := (d.x * giro.x - d.y * giro.y) / medida.x + .5
					var v := (d.x * giro.y + d.y * giro.x) / medida.y + .5
					if u < 0.0 or u >= 1.0 or v < 0.0 or v >= 1.0:
						continue
					var a := forma.get_pixel(int(u * ancho), int(v * largo)).a * fuerza
					if a <= .003:
						continue
					var antes := color.get_pixel(x, y)
					var junta := a + antes.a * (1.0 - a)
					var c := (
						(Color(tinte.r, tinte.g, tinte.b) * a + Color(antes.r, antes.g, antes.b) * antes.a * (1.0 - a))
						/ junta
					)
					c.a = junta
					color.set_pixel(x, y, c)
					var h := (humedo * a + humedad.get_pixel(x, y).r * antes.a * (1.0 - a)) / junta
					humedad.set_pixel(x, y, Color(h, h, h))
		if not _pendiente:
			_pendiente = true
			Engine.get_main_loop().process_frame.connect(_subir, CONNECT_ONE_SHOT)

	## Sube la máscara a la placa una vez por cuadro, por más manchas que hayan cambiado.
	func _subir():
		_pendiente = false
		tex_color.update(color)
		tex_humedad.update(humedad)


## Una mancha: vive pintada en un piso o, si no cae sobre ninguno, como plano suelto.
class Mancha:
	extends RefCounted
	# El piso guarda sus manchas; la mancha lo mira de reojo para no armar un ciclo que nunca se libera.
	var _piso: WeakRef
	var piso: Piso:
		get:
			return _piso.get_ref() if _piso else null
		set(v):
			_piso = weakref(v) if v else null
	var nodo: MeshInstance3D
	var pos: Vector3
	var tam: Vector2
	var color: Color
	var yaw: float
	var humedad: float
	var muestra: Image
	var caja: Rect2i
	var fuerza := 1.0:
		set(v):
			v = clampf(v, 0.0, 1.0)
			if v == fuerza:
				return
			fuerza = v
			if piso:
				piso.repintar(caja)
			elif nodo:
				nodo.material_override.albedo_color.a = v
				nodo.visible = v > 0.0


var _pisos: Array[Piso] = []
var _shader_piso: Shader
var _muestras := {}


## Convierte el material de un piso en uno que se puede ensuciar. `zona` es el rectángulo XZ de mundo
## donde se pinta y `px` los píxeles por metro de la máscara. Con `uv1_world_triplanar` el dibujo del
## piso sigue las coordenadas de mundo, como lo hacía el material original.
func piso(n: MeshInstance3D, base: StandardMaterial3D, zona: Rect2, alto: float, px := 64.0) -> Piso:
	if not _shader_piso:
		_shader_piso = Shader.new()
		_shader_piso.code = """shader_type spatial;
render_mode cull_back;
uniform sampler2D base : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tinte : source_color = vec4(1.0);
uniform bool mundo = false;
uniform vec2 escala = vec2(1.0);
uniform vec2 corrimiento = vec2(0.0);
uniform float rugosidad = 0.9;
uniform sampler2D suciedad : source_color, filter_linear, repeat_disable;
uniform sampler2D humedad : filter_linear, repeat_disable;
uniform vec4 zona;
uniform sampler2D reflejos : source_color, hint_default_transparent, filter_linear_mipmap, repeat_disable;
uniform vec4 zona_reflejos;
uniform float brillo_reflejos = 1.0;
varying vec3 pos_mundo;
varying vec3 normal_mundo;
// Fuera de su rectángulo una máscara no pinta nada (sin esto se estiraría el borde por todo el piso).
float dentro(vec2 m) {
	return step(0.0, m.x) * step(m.x, 1.0) * step(0.0, m.y) * step(m.y, 1.0);
}
void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec2 uv = UV;
	if (mundo) {
		vec3 n = abs(normal_mundo);
		uv = n.y > 0.5 ? pos_mundo.xz : (n.x > n.z ? pos_mundo.zy * vec2(-1.0, -1.0) : pos_mundo.xy * vec2(1.0, -1.0));
	}
	vec3 color = texture(base, uv * escala + corrimiento).rgb * tinte.rgb;
	float rug = rugosidad;
	if (normal_mundo.y > 0.5) {
		vec2 m = (pos_mundo.xz - zona.xy) * zona.zw;
		vec4 s = texture(suciedad, m);
		s.a *= dentro(m);
		// Barro húmedo brilla; la pisada seca queda mate.
		rug = mix(rug, mix(0.78, 0.26, texture(humedad, m).r), s.a);
		color = mix(color, s.rgb, s.a);
		// Reflejos horneados: tapan el piso iluminado como lo haría un plano sin luz encima, sin serlo.
		vec2 q = (pos_mundo.xz - zona_reflejos.xy) * zona_reflejos.zw;
		vec4 r = texture(reflejos, q);
		r.a *= dentro(q);
		color *= 1.0 - r.a;
		EMISSION = r.rgb * r.a * brillo_reflejos;
	}
	ALBEDO = color;
	ROUGHNESS = rug;
}"""
	var p := Piso.new(zona, alto, px)
	var m := ShaderMaterial.new()
	m.shader = _shader_piso
	m.set_shader_parameter("base", base.albedo_texture)
	m.set_shader_parameter("tinte", base.albedo_color)
	m.set_shader_parameter("mundo", base.uv1_world_triplanar)
	m.set_shader_parameter("escala", Vector2(base.uv1_scale.x, base.uv1_scale.y))
	m.set_shader_parameter("corrimiento", Vector2(base.uv1_offset.x, base.uv1_offset.y))
	m.set_shader_parameter("rugosidad", base.roughness)
	m.set_shader_parameter("suciedad", p.tex_color)
	m.set_shader_parameter("humedad", p.tex_humedad)
	m.set_shader_parameter("zona", Vector4(zona.position.x, zona.position.y, 1.0 / zona.size.x, 1.0 / zona.size.y))
	n.material_override = m
	p.material = m
	_pisos.append(p)
	return p


## Ensucia el piso que hay en `pos`: barro, aceite o una pisada pintados en el mismo piso, con el
## borde fundido. `tam` y `yaw` son los del plano que ocuparía. Si ahí no hay un piso que se pueda
## ensuciar (una mesada, la vereda de afuera), queda como plano pegado a la superficie en `padre`.
## Devuelve la mancha: con `fuerza` se desvanece al limpiarla.
func ensuciar(
	pos: Vector3,
	tam: Vector2,
	color: String,
	forma := "barro",
	semilla := 0,
	yaw := 0.0,
	padre: Node3D = null,
	fuerza := 1.0
) -> Mancha:
	var m := Mancha.new()
	m.pos = pos
	m.tam = tam
	m.color = Color(color)
	m.yaw = yaw
	m.humedad = .36 if forma == "pisada" else .92
	# El piso visible es el más alto de los que tocan ese punto: el del shop sobre el playón.
	for p in _pisos:
		if p.contiene(pos) and (not m.piso or p.alto > m.piso.alto):
			m.piso = p
	if m.piso:
		m.muestra = _muestra(
			forma, semilla % 4, Vector2i(ceili(tam.x * m.piso.px * 2.0), ceili(tam.y * m.piso.px * 2.0))
		)
		m.caja = m.piso.caja(m)
		m.fuerza = fuerza
		m.piso.marcas.append(m)
		if fuerza > 0.0:
			m.piso.repintar(m.caja)
	elif padre:
		m.nodo = mancha(padre, pos + Vector3.UP * .0015, tam, color, forma, semilla, yaw)
		m.fuerza = fuerza
		m.nodo.visible = fuerza > 0.0
	return m


## Saca la mancha del piso (o el plano suelto) para siempre.
func limpiar(m: Mancha):
	if not m:
		return
	if m.piso:
		m.piso.marcas.erase(m)
		m.piso.repintar(m.caja)
		m.piso = null
	elif m.nodo and is_instance_valid(m.nodo):
		m.nodo.queue_free()
		m.nodo = null


## Forma de la mancha achicada a la resolución de la máscara, así el borde no se serrucha.
func _muestra(forma: String, variante: int, lado: Vector2i) -> Image:
	lado = lado.clamp(Vector2i(4, 4), Vector2i(64, 64))
	var clave := "%s%d/%d/%d" % [forma, variante, lado.x, lado.y]
	if not _muestras.has(clave):
		var img: Image = _imagen_mancha(forma, variante).duplicate()
		img.resize(lado.x, lado.y, Image.INTERPOLATE_BILINEAR)
		_muestras[clave] = img
	return _muestras[clave]


## Mancha plana suelta, para lo que no es piso: el agua en la mesada o las manos en el vidrio.
## No tiene espesor y el borde se funde. Devuelve el plano con su propio material para poder desvanecerlo.
func mancha(
	parent: Node3D, pos: Vector3, tam: Vector2, color: String, forma := "barro", semilla := 0, yaw := 0.0
) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = tam
	n.mesh = plano
	var m := StandardMaterial3D.new()
	m.albedo_texture = _textura_mancha(forma, semilla % 4)
	m.albedo_color = Color(color)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = .32 if forma != "pisada" else .6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	return n


func _textura_mancha(forma: String, variante: int) -> ImageTexture:
	var clave := forma + str(variante)
	if not _texturas_mancha.has(clave):
		_texturas_mancha[clave] = ImageTexture.create_from_image(_imagen_mancha(forma, variante))
	return _texturas_mancha[clave]


func _imagen_mancha(forma: String, variante: int) -> Image:
	var clave := forma + str(variante)
	if _imagenes_mancha.has(clave):
		return _imagenes_mancha[clave]
	var lado := 64
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 412 + variante * 31 + (7 if forma == "pisada" else 0)
	ruido.frequency = .09
	for y in lado:
		for x in lado:
			var u := (x + .5) / lado * 2.0 - 1.0
			var v := (y + .5) / lado * 2.0 - 1.0
			var a := 0.0
			if forma == "mano":
				# Palma apoyada en un vidrio: la palma carga más barro que los dedos y el pulgar se abre.
				var palma := 1.0 - Vector2(u / .5, (v - .3) / .42).length()
				var dedos := 0.0
				for d in [[-.36, -.62, .1], [-.12, -.78, .11], [.12, -.74, .11], [.35, -.52, .095]]:
					dedos = maxf(dedos, _trazo(Vector2(u, v), Vector2(d[0] * .85, -.05), Vector2(d[0], d[1]), d[2]))
				var pulgar := _trazo(Vector2(u, v), Vector2(.38, .3), Vector2(.74, -.02), .1)
				a = clampf(maxf(palma * 4.0, maxf(dedos, pulgar) * .8), 0.0, 1.0)
				a *= .55 + .45 * ruido.get_noise_2d(x * 3.0, y * 3.0)
			elif forma == "pisada":
				# Suela de bota: puntera ancha, arco angosto y taco, con dibujo de tacos.
				var punta := 1.0 - Vector2(u / .82, (v + .38) / .58).length()
				var taco := 1.0 - Vector2(u / .66, (v - .58) / .36).length()
				var arco := 1.0 - Vector2(u / .5, (v - .12) / .45).length()
				a = clampf(maxf(maxf(punta, taco), arco) * 5.0, 0.0, 1.0)
				if int((v + 1.0) * 9.0) % 2 == 0:
					a *= .78
				a *= .75 + .25 * ruido.get_noise_2d(x * 2.0, y * 2.0)
			else:
				# Borde irregular que se desvanece y un centro más cargado.
				var r := Vector2(u, v).length() + ruido.get_noise_2d(x, y) * .32
				a = clampf((1.0 - r) * 2.6, 0.0, 1.0)
				a *= .78 + .22 * ruido.get_noise_2d(x * 3.0 + 50, y * 3.0)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	_imagenes_mancha[clave] = img
	return img


# Cápsula de `a` a `b` con radio `r`: 1 en el eje, 0 en el borde.
func _trazo(p: Vector2, a: Vector2, b: Vector2, r: float) -> float:
	var ab := b - a
	var k := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return clampf((1.0 - p.distance_to(a + ab * k) / r) * 3.0, 0.0, 1.0)


## Rectángulo de la etiqueta en el atlas (posición y tamaño en UV), sin el margen de la celda.
func celda(id: String) -> Rect2:
	var n: int = MARCAS.PRODUCTOS[id].celda
	var paso := Vector2(1.0 / MARCAS.COLUMNAS, 1.0 / MARCAS.FILAS)
	var borde := paso * MARCAS.MARGEN * 1.06
	return Rect2(Vector2(n % MARCAS.COLUMNAS, n / MARCAS.COLUMNAS) * paso + borde, paso - borde * 2.0)


func marca(id: String) -> Dictionary:
	return MARCAS.PRODUCTOS[id]


## Material compartido por las etiquetas en MultiMesh: cada instancia lleva su celda en INSTANCE_CUSTOM.
func material_atlas() -> ShaderMaterial:
	if _material_atlas:
		return _material_atlas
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
	_material_atlas.set_shader_parameter("atlas", ATLAS)
	return _material_atlas


## Material de una sola marca, para piezas sueltas fuera de los lotes.
func material_marca(id: String) -> StandardMaterial3D:
	if not _materiales_marca.has(id):
		var r := celda(id)
		var m := StandardMaterial3D.new()
		m.albedo_texture = ATLAS
		m.uv1_scale = Vector3(r.size.x, r.size.y, 1)
		m.uv1_offset = Vector3(r.position.x, r.position.y, 0)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = .72
		_materiales_marca[id] = m
	return _materiales_marca[id]


## Plano impreso de ancho x alto que mira a +Z local; `inclinar` lo acuesta (-PI/2 mira arriba).
func etiqueta(parent: Node3D, pos: Vector3, tam: Vector2, id: String, yaw := 0.0, inclinar := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _quad
	n.material_override = material_marca(id)
	n.position = pos
	n.rotation = Vector3(inclinar, yaw, 0)
	n.scale = Vector3(tam.x, tam.y, 1)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n


## Etiqueta envolvente de botella o lata, con un logo de frente hacia +Z.
func etiqueta_tubo(parent: Node3D, pos: Vector3, radio: float, alto: float, id: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = tubo()
	n.material_override = material_marca(id)
	n.position = pos
	n.rotation.y = -PI / 2
	n.scale = Vector3(radio, alto, radio)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n


## Tubo abierto de radio y alto 1, con U alrededor y V de arriba abajo.
func tubo() -> ArrayMesh:
	if _tubo:
		return _tubo
	var lados := 14
	var v := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in lados + 1:
		var a := float(i) / lados * TAU
		var d := Vector3(sin(a), 0, cos(a))
		for k in 2:
			v.append(d + Vector3.UP * (.5 - k))
			nor.append(d)
			uv.append(Vector2(float(i) / lados, k))
	for i in lados:
		var b := i * 2
		idx.append_array([b, b + 2, b + 1, b + 1, b + 2, b + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	_tubo = ArrayMesh.new()
	_tubo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _tubo


## Funde en pocas mallas las cajas sueltas de `raiz` que nadie más vuelve a tocar: color liso, sin
## brillo ni transparencia y sin hijos. Cada caja era una llamada de dibujo (más una por luz).
## Las agrupa por celdas de `celda` metros, así cada malla sigue alcanzada por las mismas pocas luces.
## No toca lo que el script de `raiz` guarda en sus variables ni lo que se pasa en `guardar`.
func fundir(raiz: Node3D, guardar: Array = [], celda := 4.0) -> int:
	# El diagnóstico de titileo necesita ver cada caja por separado.
	if "--sin-fundir" in OS.get_cmdline_user_args():
		return 0
	var tocados := {}
	for n in guardar:
		tocados[n] = true
	for p in raiz.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_referidos(raiz.get(p.name), tocados)
	var grupos := {}
	var fundidas := 0
	for n in raiz.get_children():
		if not (n is MeshInstance3D) or tocados.has(n) or n.mesh != _cube or not n.visible:
			continue
		var liso: bool = _propios.has(n.material_override) and not n.material_override.emission_enabled
		if n.get_child_count() > 0 or not liso or n.get_groups().size() > 0:
			continue
		var clave := Vector3i(floori(n.position.x / celda), floori(n.position.z / celda), n.cast_shadow)
		if not grupos.has(clave):
			grupos[clave] = []
		grupos[clave].append(n)
	if _cubo.is_empty():
		_cubo = _cube.get_mesh_arrays()
	var cubo := _cubo
	var vertices: PackedVector3Array = cubo[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = cubo[Mesh.ARRAY_NORMAL]
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.92
	for clave in grupos:
		if grupos[clave].size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n in grupos[clave]:
			var t: Transform3D = n.transform
			var giro := t.basis.inverse().transposed()
			var tinte: Color = n.material_override.albedo_color
			for i in cubo[Mesh.ARRAY_INDEX]:
				st.set_color(tinte)
				st.set_normal((giro * normales[i]).normalized())
				st.add_vertex(t * vertices[i])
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


## Lo que fundir_todo() sacó del dibujo. Sigue vivo y fuera del mundo: si algo que el barrido de
## referencias no ve (una lambda, una corrutina a medias) le cambia algo, no pasa nada en vez de fallar.
var retirados: Node3D
var _arreglos := {}


## Segunda pasada de fundir(), con el mundo ya armado: en cada contenedor de `raices` (y en los que
## cuelgan de ellos) junta en una malla las piezas lisas que nadie nombra, cualquiera sea su forma (cajas,
## caños, esferas, tornos). Las que emiten se juntan sólo con las de su mismo material, que conservan.
## La malla queda en el mismo contenedor, así lo que se le haga al contenedor (moverlo, ocultarlo,
## liberarlo) vale igual; un Node3D pelado que nadie nombra (un armado suelto: un estante, un caño con
## sus codos) no cuenta como contenedor y sus piezas suben al de arriba. No toca lo que un script del
## árbol guarda en una variable, en un meta o atado a una señal (referidos_del_arbol), lo que tiene nombre
## propio, hijos, grupos o metas, ni lo que cuelga de `saltear`. Las piezas fundidas pasan a `deposito`
## (oculto); con la variable de entorno TN_FUNDIR_ESTRICTO se liberan, para que una prueba delate al que
## las siga usando. Devuelve cuántas piezas fundió y en cuántas mallas.
func fundir_todo(arbol: Node, raices: Array, deposito: Node3D, saltear: Array = [], celda := 4.0) -> Vector2i:
	if "--sin-fundir" in OS.get_cmdline_user_args():
		return Vector2i.ZERO
	retirados = deposito
	var tocados := referidos_del_arbol(arbol)
	var fuera := {}
	for n in saltear:
		fuera[n] = true
	var cuenta := Vector2i.ZERO
	for raiz in raices:
		if raiz == null:
			continue
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.92
		cuenta += _fundir_rama(raiz, tocados, fuera, mat, celda)
	return cuenta


func _fundir_rama(c: Node, tocados: Dictionary, fuera: Dictionary, mat: Material, celda: float) -> Vector2i:
	var cuenta := Vector2i.ZERO
	if fuera.has(c) or c is Viewport or c is Skeleton3D:
		return cuenta
	var grupos := {}
	var ramas: Array = []
	_juntar(c, Transform3D.IDENTITY, grupos, ramas, tocados, fuera, celda, c is Node3D)
	for rama in ramas:
		cuenta += _fundir_rama(rama, tocados, fuera, mat, celda)
	var estricto := OS.get_environment("TN_FUNDIR_ESTRICTO") != ""
	for clave in grupos:
		var piezas: Array = grupos[clave]
		if piezas.size() < 2:
			continue
		var propio: Material = clave[0]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for par in piezas:
			var n: MeshInstance3D = par[0]
			_sumar_pieza(st, n, par[1], propio == null)
			n.get_parent().remove_child(n)
			if estricto or retirados == null:
				n.queue_free()
			else:
				retirados.add_child(n)
		# Con índices: los vértices que comparten lugar, normal y color quedan una sola vez en memoria.
		st.index()
		var junta := MeshInstance3D.new()
		junta.name = "Fundidas"
		junta.mesh = st.commit()
		junta.material_override = mat if propio == null else propio
		junta.cast_shadow = clave[3]
		junta.layers = clave[4]
		junta.visibility_range_begin = clave[5]
		junta.visibility_range_end = clave[6]
		junta.visibility_range_begin_margin = clave[7]
		junta.visibility_range_end_margin = clave[8]
		junta.visibility_range_fade_mode = clave[9]
		# Con nombre legible: la segunda del contenedor queda «Fundidas2», no un nombre del motor.
		c.add_child(junta, true)
		cuenta += Vector2i(piezas.size(), 1)
	return cuenta


## Reparte en `grupos` las piezas fundibles de `c` (con `t`, su lugar en el contenedor que las va a juntar)
## y deja en `ramas` los hijos que son contenedores por derecho propio.
func _juntar(
	c: Node,
	t: Transform3D,
	grupos: Dictionary,
	ramas: Array,
	tocados: Dictionary,
	fuera: Dictionary,
	celda: float,
	junta: bool
) -> void:
	for n in c.get_children():
		var clase := _fundible(n, tocados) if junta else 0
		if clase == 0:
			if junta and _pasante(n, tocados, fuera):
				_juntar(n, t * n.transform, grupos, ramas, tocados, fuera, celda, true)
			elif n.get_child_count() > 0:
				ramas.append(n)
			continue
		var lugar: Transform3D = t * n.transform
		var clave := [
			n.material_override if clase == 2 else null,
			floori(lugar.origin.x / celda),
			floori(lugar.origin.z / celda),
			n.cast_shadow,
			n.layers,
			n.visibility_range_begin,
			n.visibility_range_end,
			n.visibility_range_begin_margin,
			n.visibility_range_end_margin,
			n.visibility_range_fade_mode,
		]
		if not grupos.has(clave):
			grupos[clave] = []
		grupos[clave].append([n, lugar])


## Un Node3D pelado, a la vista, que nadie nombra: agrupa piezas y nada más.
func _pasante(n: Node, tocados: Dictionary, fuera: Dictionary) -> bool:
	if n.get_class() != "Node3D" or n.get_script() != null or tocados.has(n) or fuera.has(n):
		return false
	if not n.visible or n.top_level or n.get_groups().size() > 0 or not n.get_meta_list().is_empty():
		return false
	var nombre := str(n.name)
	return nombre.begins_with("@") or nombre == "Node3D"


## Una pieza que nadie va a volver a tocar por separado: 1 si es lisa, 2 si además emite, 0 si no se funde.
func _fundible(n: Node, tocados: Dictionary) -> int:
	if not (n is MeshInstance3D) or not n.visible or n.mesh == null or tocados.has(n):
		return 0
	if n.get_script() != null or n.get_child_count() > 0 or n.get_groups().size() > 0:
		return 0
	if not n.get_meta_list().is_empty():
		return 0
	# Sin nombre propio: el que le pone el motor a lo que se agrega sin nombrar.
	var nombre := str(n.name)
	if not (nombre.begins_with("@") or nombre == "MeshInstance3D"):
		return 0
	var m: Material = n.material_override
	if not _propios.has(m) or not _liso(m):
		return 0
	if n.material_overlay != null or n.transparency != 0.0 or n.extra_cull_margin != 0.0:
		return 0
	if n.custom_aabb != AABB() or n.sorting_offset != 0.0 or n.lod_bias != 1.0:
		return 0
	var malla: Mesh = n.mesh
	if malla.get_surface_count() != 1 or n.get_surface_override_material(0) != null:
		return 0
	if malla is ArrayMesh and malla.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return 0
	return 2 if m.emission_enabled else 1


## El material de material() tal como sale de ahí: color liso (y, si acaso, su brillo) y nada más.
func _liso(m: StandardMaterial3D) -> bool:
	return (
		m.albedo_texture == null
		and m.emission_texture == null
		and m.albedo_color.a == 1.0
		and is_equal_approx(m.roughness, 0.92)
		and m.metallic == 0.0
		and is_equal_approx(m.metallic_specular, 0.5)
		and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED
		and m.cull_mode == BaseMaterial3D.CULL_BACK
		and m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL
		and m.diffuse_mode == BaseMaterial3D.DIFFUSE_BURLEY
		and m.specular_mode == BaseMaterial3D.SPECULAR_SCHLICK_GGX
		and m.blend_mode == BaseMaterial3D.BLEND_MODE_MIX
		and m.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		and m.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED
		and m.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_DISABLED
		and not m.vertex_color_use_as_albedo
		and not m.normal_enabled
		and not m.rim_enabled
		and not m.clearcoat_enabled
		and not m.ao_enabled
		and not m.no_depth_test
		and not m.disable_receive_shadows
		and not m.disable_fog
		and not m.grow
		and not m.proximity_fade_enabled
		and m.next_pass == null
	)


## Los triángulos de una pieza, llevados por `t` al espacio del contenedor. Con `tenir`, su color va en
## cada vértice (la malla lleva el material común); sin él, la malla conserva el material de la pieza.
func _sumar_pieza(st: SurfaceTool, n: MeshInstance3D, t: Transform3D, tenir: bool) -> void:
	var clave := n.mesh.get_instance_id()
	if not _arreglos.has(clave):
		var a: Array = n.mesh.surface_get_arrays(0)
		var indice = a[Mesh.ARRAY_INDEX]
		_arreglos[clave] = [
			a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], indice if indice != null else PackedInt32Array()
		]
	var datos: Array = _arreglos[clave]
	var vertices: PackedVector3Array = datos[0]
	var normales: PackedVector3Array = datos[1]
	var indices: PackedInt32Array = datos[2]
	var giro := t.basis.inverse().transposed()
	# Una pieza espejada (escala negativa) invierte el sentido de sus caras.
	var espejada := t.basis.determinant() < 0.0
	var tinte: Color = n.material_override.albedo_color
	var cantidad := indices.size() if not indices.is_empty() else vertices.size()
	for k in range(0, cantidad - 2, 3):
		for paso in 3:
			var orden := (2 - paso) if espejada else paso
			var i := indices[k + orden] if not indices.is_empty() else k + orden
			if tenir:
				st.set_color(tinte)
			st.set_normal((giro * normales[i]).normalized())
			st.add_vertex(t * vertices[i])


## Todo nodo que algún script del árbol guarda en una variable (suelto o adentro de un Array, un
## Dictionary o un objeto propio), en un meta o atado a una señal. Las lambdas no se ven.
func referidos_del_arbol(arbol: Node) -> Dictionary:
	var tocados := {}
	var vistos := {}
	_referidos_de(arbol, tocados, vistos)
	return tocados


func _referidos_de(n: Node, tocados: Dictionary, vistos: Dictionary) -> void:
	if n.get_script() != null:
		_variables(n, tocados, vistos)
	for clave in n.get_meta_list():
		_referidos_hondo(n.get_meta(clave), tocados, vistos)
	if n.get_script() != null or n is Area3D or n is Timer or n is BaseButton or n is VisibleOnScreenNotifier3D:
		for senal in n.get_signal_list():
			for conexion in n.get_signal_connection_list(senal.name):
				_referidos_hondo(conexion.callable, tocados, vistos)
	for h in n.get_children():
		_referidos_de(h, tocados, vistos)


func _variables(objeto: Object, tocados: Dictionary, vistos: Dictionary) -> void:
	for p in objeto.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_referidos_hondo(objeto.get(p.name), tocados, vistos)


func _referidos_hondo(v, tocados: Dictionary, vistos: Dictionary) -> void:
	match typeof(v):
		TYPE_OBJECT:
			if not is_instance_valid(v):
				return
			if v is Node:
				tocados[v] = true
				# Un nodo que todavía no entró al árbol no lo recorre nadie más.
				if not v.is_inside_tree() and v.get_script() != null and not vistos.has(v):
					vistos[v] = true
					_variables(v, tocados, vistos)
			elif not (v is Resource) and v.get_script() != null and not vistos.has(v):
				vistos[v] = true
				_variables(v, tocados, vistos)
		TYPE_ARRAY:
			var tipo: int = v.get_typed_builtin()
			if tipo != TYPE_NIL and tipo not in [TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY, TYPE_CALLABLE]:
				return
			for x in v:
				_referidos_hondo(x, tocados, vistos)
		TYPE_DICTIONARY:
			for k in v:
				_referidos_hondo(k, tocados, vistos)
				_referidos_hondo(v[k], tocados, vistos)
		TYPE_CALLABLE:
			if v.is_valid():
				for x in v.get_bound_arguments():
					_referidos_hondo(x, tocados, vistos)


func _referidos(v, tocados: Dictionary):
	if v is Node:
		tocados[v] = true
	elif v is Array:
		for x in v:
			_referidos(x, tocados)
	elif v is Dictionary:
		for k in v:
			_referidos(k, tocados)
			_referidos(v[k], tocados)


## Carteles de afuera y de los locales chicos: un atlas pintado por herramientas/carteles.py y la tabla
## carteles.gd (página, celda, medida en metros, luz y recorte). Cada página es una textura: la 0 lleva
## el shop, la gomería y el playón; la 1, las afueras. Comparten pocos materiales por página.
const CARTELES = preload("res://carteles.gd")
const ATLAS_CARTELES := [preload("res://texturas/carteles.png"), preload("res://texturas/carteles_2.png")]
var _mallas_cartel := {}
var _materiales_cartel := {}


## Material de los carteles: recortado por alfa (pintura sobre la pared, chapa con esquinas) o
## retroiluminado con `luz` de brillo. Todos recortan: en el atlas los opacos (`recorte` falso) tienen alfa
## entero en su celda y alrededor, así que no pierden nada y comparten sombreador con los recortados.
func material_cartel(recorte: bool, luz: float, pagina := 0) -> StandardMaterial3D:
	var clave := "%s/%s/%d" % [recorte, luz, pagina]
	if not _materiales_cartel.has(clave):
		var m := StandardMaterial3D.new()
		m.albedo_texture = ATLAS_CARTELES[pagina]
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.roughness = .8
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = .5
		if luz > 0.0:
			m.emission_enabled = true
			m.emission_texture = ATLAS_CARTELES[pagina]
			m.emission = Color.WHITE
			m.emission_energy_multiplier = luz
		_materiales_cartel[clave] = m
	return _materiales_cartel[clave]


## Medida en metros del cartel `id`.
func tam_cartel(id: String) -> Vector2:
	return CARTELES.CARTELES[id].tam


## Un lugar marcado en la pintura del cartel (carteles.py `L.punto`), en metros desde el centro, +y arriba.
func punto_cartel(id: String, nombre: String) -> Vector2:
	return CARTELES.CARTELES[id].puntos[nombre]


## Plano del cartel con sus coordenadas del atlas ya puestas: así todos comparten material.
func _malla_cartel(id: String) -> ArrayMesh:
	if _mallas_cartel.has(id):
		return _mallas_cartel[id]
	var d: Dictionary = CARTELES.CARTELES[id]
	var t: Vector2 = d.tam * .5
	var r: Rect2 = d.uv
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3(-t.x, t.y, 0), Vector3(t.x, t.y, 0), Vector3(t.x, -t.y, 0), Vector3(-t.x, -t.y, 0)]
	)
	arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array(
		[r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	)
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mallas_cartel[id] = malla
	return malla


## Cartel pintado `id` mirando a +Z local, con el centro en `pos`; `inclinar` lo acuesta (-PI/2 mira
## arriba, para lo pintado en el piso). Lleva la meta `leyenda` con lo que dice, sacado del guion.
func letrero(parent: Node3D, id: String, pos: Vector3, yaw := 0.0, inclinar := 0.0) -> MeshInstance3D:
	var d: Dictionary = CARTELES.CARTELES[id]
	var n := MeshInstance3D.new()
	n.name = "Cartel_" + id
	n.mesh = _malla_cartel(id)
	n.material_override = material_cartel(d.recorte, d.luz, d.pagina)
	n.position = pos
	n.rotation = Vector3(inclinar, yaw, 0)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("leyenda", CARTELES.leyenda(id))
	parent.add_child(n)
	return n


## Marco de chapa plegada para un cartel de `tam` que mira a +Z girado `yaw`: contrachapa atrás de
## `prof` metros, cuatro cantos que asoman medio centímetro y bulones en las esquinas.
## Son cajas sueltas en `parent`: fundir() las junta en la malla del lugar.
func bastidor(
	parent: Node3D,
	pos: Vector3,
	tam: Vector2,
	yaw := 0.0,
	color := "#3a3f40",
	canto := .03,
	prof := .04,
	bulones := true
):
	var giro := Basis(Vector3.UP, yaw)
	box(
		parent,
		pos + giro * Vector3(0, 0, -(prof + .004) * .5),
		Vector3(tam.x + canto * 2, tam.y + canto * 2, prof - .004),
		color,
		false,
		0.0,
		yaw
	)
	for s in [-1, 1]:
		box(
			parent,
			pos + giro * Vector3(0, s * (tam.y + canto) * .5, -prof * .5 + .003),
			Vector3(tam.x + canto * 2, canto, prof + .006),
			color,
			false,
			0.0,
			yaw
		)
		box(
			parent,
			pos + giro * Vector3(s * (tam.x + canto) * .5, 0, -prof * .5 + .003),
			Vector3(canto, tam.y, prof + .006),
			color,
			false,
			0.0,
			yaw
		)
	if bulones:
		for x in [-1, 1]:
			for y in [-1, 1]:
				box(
					parent,
					pos + giro * Vector3(x * (tam.x + canto) * .5, y * (tam.y + canto) * .5, .008),
					Vector3(.016, .016, .008),
					"#8b8a82",
					false,
					0.0,
					yaw
				)


## Caño de poste galvanizado con su dado de hormigón y abrazaderas a la altura de `abrazaderas`.
func poste(parent: Node3D, base: Vector3, alto: float, radio := .04, color := "#8d8b82", abrazaderas: Array = []):
	cyl(parent, base + Vector3.UP * alto * .5, radio, alto, color, 8)
	box(parent, base + Vector3.UP * .04, Vector3(radio * 6, .1, radio * 6), "#7e7a70", false)
	for y in abrazaderas:
		box(parent, base + Vector3.UP * y, Vector3(radio * 2.6, .05, radio * 2.6), "#5d5f5a", false)


## Ménsula de hierro ángulo que sale de la pared en `pos` hacia +Z girada `yaw`, con dos tiras de
## alambre que bajan a los agujeros de un cartel colgado de `ancho` metros a `caida` por debajo.
func mensula(parent: Node3D, pos: Vector3, ancho: float, caida: float, yaw := 0.0, color := "#2c2f30"):
	var giro := Basis(Vector3.UP, yaw)
	box(parent, pos, Vector3(ancho + .1, .03, .03), color, false, 0.0, yaw)
	for s in [-1, 1]:
		box(
			parent,
			pos + giro * Vector3(s * (ancho * .5 + .03), -.04, -.01),
			Vector3(.03, .1, .03),
			color,
			false,
			0.0,
			yaw
		)
		box(
			parent,
			pos + giro * Vector3(s * ancho * .45, -caida * .5, 0),
			Vector3(.006, caida, .006),
			"#9a988e",
			false,
			0.0,
			yaw
		)


# --- Precalentado de sombreadores ---
# Compatibility compila el sombreador de un material (y cada variante: instanciado, sombra, luces) la
# primera vez que se dibuja, en pleno cuadro: un personaje que aparece, un cartel lejano o la noche de las
# 03:12 congelaban 70-140 ms. `calentar` dibuja durante la carga, detrás de la portada, una copia diminuta
# de cada material del árbol, también de lo que está oculto. Lo que se arma después, en pleno juego, se
# anota al crearlo con `g.precalentar(material)` (y la malla si es una MultiMesh o lleva colores por
# vértice): la referencia queda viva acá, así BaseMaterial3D no libera el sombreador cuando nadie lo usa.
var _anotados: Array = []
var _vivos: Array[Material] = []


## Registra un material que va a aparecer en pleno juego. Se puede llamar antes o después de calentar():
## lo que llega tarde se dibuja en el próximo calentar() o se calienta solo con `calentar_ya`.
func precalentar(material: Material, malla: Mesh = null) -> void:
	if material == null or material in _vivos:
		return
	_vivos.append(material)
	_anotados.append([material, malla])


## Arma bajo `camara` las copias diminutas de cada material de `raiz` y de los anotados, corridas `lado`
## metros a un costado. Hay que dejarlas un par de cuadros dibujadas y liberar el nodo que devuelve.
func calentar(raiz: Node, camara: Camera3D, lado := 0.0) -> Node3D:
	var nodo := Node3D.new()
	nodo.name = "calentador"
	camara.add_child(nodo)
	# Delante del plano cercano y del tamaño de una mota: se dibuja (pasa el recorte) pero no se ve.
	nodo.position = Vector3(lado, 0, -maxf(camara.near * 4.0, .2))
	nodo.scale = Vector3.ONE * .0004
	var vistos := {}
	origenes.clear()
	var cuadrado := QuadMesh.new()
	for n in raiz.find_children("*", "GeometryInstance3D", true, false):
		if n.get_parent() == nodo:
			continue
		_origen = str(raiz.get_path_to(n))
		if n is MeshInstance3D:
			if n.mesh == null:
				continue
			var mats: Array = [n.material_override, n.material_overlay]
			for i in n.mesh.get_surface_count():
				mats.append(n.get_surface_override_material(i))
				mats.append(n.mesh.surface_get_material(i))
			for m in mats:
				_copia(nodo, vistos, m, n.mesh, n.cast_shadow, false)
		elif n is MultiMeshInstance3D:
			var mm: MultiMesh = n.multimesh
			if mm == null or mm.mesh == null:
				continue
			_copia(nodo, vistos, n.material_override, mm.mesh, n.cast_shadow, true, mm.use_colors, mm.use_custom_data)
			for i in mm.mesh.get_surface_count():
				_copia(nodo, vistos, mm.mesh.surface_get_material(i), mm.mesh, n.cast_shadow, true, mm.use_colors)
		elif n is CPUParticles3D:
			if n.mesh == null:
				continue
			_copia(nodo, vistos, n.material_override, n.mesh, n.cast_shadow, true, true, true)
			for i in n.mesh.get_surface_count():
				_copia(nodo, vistos, n.mesh.surface_get_material(i), n.mesh, n.cast_shadow, true, true, true)
		elif n is Label3D or n is SpriteBase3D:
			# Sus materiales los arma el motor según las banderas: una copia por combinación.
			var clave := [n.get_class(), n.shaded, n.double_sided, n.no_depth_test, n.fixed_size, n.billboard]
			clave.append_array([n.alpha_cut, n.texture_filter, n.get("transparent"), n.material_override])
			if vistos.has(str(clave)):
				continue
			vistos[str(clave)] = true
			var copia: GeometryInstance3D = n.duplicate(0)
			copia.visible = true
			copia.visibility_range_end = 0.0
			copia.transform = Transform3D.IDENTITY
			if copia is Label3D:
				copia.text = "a"
			nodo.add_child(copia)
	for a in _anotados:
		_origen = "anotado:" + str(a[0].resource_name)
		var malla: Mesh = a[1] if a[1] else cuadrado
		_copia(nodo, vistos, a[0], malla, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, false)
	return nodo


func _copia(
	nodo: Node3D,
	vistos: Dictionary,
	m: Material,
	malla: Mesh,
	sombra: int,
	multi: bool,
	colores := false,
	datos := false
) -> void:
	if m == null:
		return
	# El color, la textura concreta y los uniformes no cambian el programa.
	var firma: Variant = m.get_instance_id()
	if m is StandardMaterial3D:
		firma = [
			m.shading_mode,
			m.transparency,
			m.cull_mode,
			m.vertex_color_use_as_albedo,
			m.vertex_color_is_srgb,
			m.emission_enabled,
			m.normal_enabled,
			m.billboard_mode,
			m.distance_fade_mode,
			m.texture_filter,
			m.albedo_texture != null,
			m.blend_mode,
			m.depth_draw_mode,
			m.no_depth_test,
			m.disable_receive_shadows,
			m.disable_fog,
			m.specular_mode,
			m.diffuse_mode,
			m.roughness_texture != null,
			m.metallic_texture != null
		]
	elif m is ShaderMaterial and m.shader:
		firma = m.shader.get_instance_id()
	var clave := [firma, multi, colores, datos, sombra]
	origenes.get_or_add(str(clave), []).append(_origen)
	if vistos.has(clave):
		return
	vistos[clave] = true
	var g3: GeometryInstance3D
	if multi:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = colores
		mm.use_custom_data = datos
		mm.mesh = malla
		mm.instance_count = 1
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		g3 = mmi
	else:
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		g3 = mi
	g3.material_override = m
	g3.cast_shadow = sombra
	g3.extra_cull_margin = 1.0
	g3.set_meta(&"firma", str(clave))
	nodo.add_child(g3)
