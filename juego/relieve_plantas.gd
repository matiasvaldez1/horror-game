extends Node3D
## Lo plantado del relieve de la 4.1 (docs/diseno/PLANTAS-4.1.md): la vegetación del pie de la sierra, por
## especie. Dónde va cada cosa lo dice relieve.gd (MANCHONES, vedado(), techo()); acá está qué es cada una
## y cómo se dibuja.
##   Árboles    espinillo (copa chata, en flor), tala, molle, algarrobo, chañar, sauce criollo, álamo,
##              paraíso y eucalipto: cada uno con su silueta, armado por código y distinto del de al lado.
##   Lo bajo    pajonal dorado en las faldas, pasto alto en lo llano, cortaderas y juncos contra el arroyo,
##              cardos en flor, chilcas, yuyos florecidos y piedras sueltas.
## CÓMO SE DIBUJA
##   Lo sólido  troncos, ramas y el bulto de cada copa van fundidos en una malla por zona (seis): es la
##              silueta de lejos, y no cuesta más llamadas por tener más árboles ni más especies.
##   Las cartas hojas, flores y matas son cuadrados de un atlas pintado acá (doce dibujos), un MultiMesh por
##              celda de CELDA metros que deja de dibujarse a RANGO: de lejos queda sólo lo sólido. La
##              especie es un dato de cada carta, no una malla aparte.
##   El viento  un solo sombreador para todo, con el viento del clima (j.clima.viento) en el vértice: las
##              matas se doblan desde el pie, las hojas tiemblan y las copas se hamacan. Nada se mueve por
##              código.
##   La luz     la del mundo (sol, ambiente, niebla, lámparas y el mapa de alumbrado de afueras), con la luz
##              envolvente de una hoja: a contraluz una copa queda verde, no negra.
##   La sombra  sólo cerca de donde se camina: una malla que no se ve por grupo de árboles.
##   El perfil  densidad(f) ralea las cartas (primero las que sobran) con la densidad de pasto del perfil.
## Nada de esto existe con `-- --sin-relieve`.
const Relieve = preload("res://relieve.gd")
const Paseos = preload("res://paseos.gd")

## Los dibujos del atlas (cuatro por fila, tres filas, 64 x 64 cada uno).
enum { LISO, FRONDA, ESPINILLO, SAUCE, ALAMO, PARAISO, EUCALIPTO, PASTO, CORTADERA, CARDO, FLORES, JUNCO }
## El color de lo que florece en cada carta (el canal verde del atlas): se elige por carta.
enum { BLANCA, AMARILLA, LILA, VIOLETA, CREMA, ROSADA }
const COLOR_FLOR := ["#efeee2", "#f0c224", "#b9a0d6", "#8a4fb4", "#e4d6a8", "#d98aa6"]
## Metros de lado de cada celda de cartas y hasta dónde se dibujan (en Alta; el perfil lo acorta).
const CELDA := 28.0
const RANGO := 62.0
const RANGO_SOMBRA := 48.0
## Al norte de esta Z las cosas cuelgan de relieve._norte (no se dibujan con la cámara en el fondo).
const NORTE_Z := -17.0
## Cada especie: los verdes de su hoja, la corteza y el dibujo de sus cartas.
const ESPECIES := {
	"espinillo": {"hojas": ["#6f9440", "#7c9e46", "#64883a"], "tronco": "#40342a", "carta": ESPINILLO},
	"tala": {"hojas": ["#4f8236", "#5a8c3c", "#467a33"], "tronco": "#665a4c", "carta": FRONDA},
	"molle": {"hojas": ["#3f7435", "#387032", "#4a7c38"], "tronco": "#54463a", "carta": FRONDA},
	"algarrobo": {"hojas": ["#7da24c", "#86a850", "#729a46"], "tronco": "#473a30", "carta": ESPINILLO},
	"chanar": {"hojas": ["#86a060", "#7c9a5c", "#90a868"], "tronco": "#8c9a40", "carta": FRONDA},
	"sauce": {"hojas": ["#8fb04e", "#9ab856", "#84a648"], "tronco": "#6a5a48", "carta": SAUCE},
	"alamo": {"hojas": ["#5f9a40", "#6aa646", "#56903c"], "tronco": "#b4ae9c", "carta": ALAMO},
	"paraiso": {"hojas": ["#5c8a3a", "#6b9a42", "#528036"], "tronco": "#6c6257", "carta": PARAISO},
	"eucalipto": {"hojas": ["#6c9478", "#78a084", "#628a70"], "tronco": "#cdc2aa", "carta": EUCALIPTO},
	"chilca": {"hojas": ["#5f913a", "#6a9c40", "#558636"], "tronco": "#4a4030", "carta": FRONDA},
}
const DORADOS := ["#d6c574", "#cbbb68", "#dccd82", "#b8b060"]
const PASTOS := ["#6fa03c", "#7cac42", "#84ae46", "#649638"]
const CORTADERAS := ["#8aa454", "#7e9c4c", "#94ac5c"]
const CARDOS := ["#8fa58a", "#86a080", "#9aae94"]
const JUNCOS := ["#74a452", "#6a9a4a", "#7eac58"]
const PIEDRAS := ["#8a8678", "#7e7b70", "#96917f"]
## El verde que toman las copas de los álamos de siempre (playa.gd) del lado de enfrente.
const VERDE_ALAMO_VIEJO := "#4f7f3a"
## Qué crece en cada manchón de relieve.MANCHONES (se reparte de la lista, por turno; lo repetido pesa
## más). El que no figura sale de POR_SILUETA.
const MANCHON := {
	"pie_oeste": ["espinillo", "espinillo", "chanar", "tala"],
	"pie_lomada": ["espinillo", "espinillo", "espinillo", "chanar"],
	"pie_medio": ["espinillo", "espinillo", "chanar"],
	"pie_abra": ["espinillo", "tala", "espinillo"],
	"falda_cerro": ["molle", "espinillo", "tala", "molle"],
	"cañada_cerro": ["molle", "tala", "molle", "espinillo"],
	"abra_este": ["tala", "algarrobo", "espinillo", "tala"],
	"pie_este_a": ["espinillo", "chanar", "algarrobo", "espinillo"],
	"pie_este_b": ["espinillo", "chanar", "espinillo"],
	"quebrada_o": ["molle", "tala", "molle", "espinillo"],
	"quebrada_e": ["tala", "molle", "espinillo"],
	"pie_aguada": ["espinillo", "chanar", "molle", "espinillo"],
	"monte_irma": ["tala", "algarrobo", "tala", "molle"],
	"talas_cabecera": ["tala", "algarrobo", "tala"],
	"ralo_fondo_b": ["espinillo", "chanar", "espinillo"],
	"llegada": ["paraiso"],
	"llegada_sur": ["eucalipto"],
	"hito": ["tala"],
	"talas_hombro": ["tala"],
	"cara_norte_a": ["espinillo", "espinillo", "chanar"],
	"cara_norte_b": ["espinillo"],
	"cara_norte_c": ["espinillo", "chanar", "espinillo"],
	"monte_peña": ["molle", "tala", "espinillo", "molle"],
	"matas_arroyo": ["cortadera", "cortadera", "junco", "chilca", "pajonal"],
	"matas_bajo": ["cortadera", "chilca", "cortadera", "junco"],
	"matas_lomo": ["chilca", "pajonal", "chilca", "cardo"],
	"matas_banquina_a": ["cardo", "chilca", "cardo", "pasto"],
	"matas_banquina_b": ["cardo", "pasto", "chilca"],
	"matas_banquina_c": ["cardo", "chilca", "pasto", "cardo"],
	"matas_banquina_d": ["cardo", "pasto"],
}
const POR_SILUETA := {
	"alamo": ["alamo"], "sauce": ["sauce"], "paraiso": ["paraiso"], "chato": ["espinillo", "tala"], "mata": ["chilca"]
}
## Lo que este paquete suma a los manchones de relieve.gd, con el mismo formato y por el mismo filtro
## (relieve._planta: las visuales, la fuga, el pasillo del auto gris, el cruce de Irma, las huellas, el agua).
## `especies` dice qué crece y `ancho`, si hace falta, el ancho por metro de alto (de, a).
## Los tres primeros son árboles que el plano pedía y el filtro rechazaba donde estaban: el del hito
## (por ancho cortaba una visual del mirador) y media galería del arroyo.
const MAS := [
	{
		"id": "hito_tala",
		"silueta": "chato",
		"zona": "oeste",
		"donde": [Vector2(-67.9, 5.7)],
		"n": 1,
		"alto": Vector2(5.2, 5.4),
		"ancho": Vector2(.62, .66),
		"solido": true,
		"especies": ["tala"]
	},
	{
		"id": "galeria_alamos_mas",
		"silueta": "alamo",
		"zona": "norte",
		"donde": "cauce",
		"tramo": Vector2(-74, -60),
		"orilla": Vector2(-7.5, -3.4),
		"n": 4,
		"alto": Vector2(7.5, 10),
		"aparte": 2.4,
		"solido": true,
		"especies": ["alamo"]
	},
	{
		"id": "galeria_sauces_mas",
		"silueta": "sauce",
		"zona": "norte",
		"donde": "cauce",
		"tramo": Vector2(-58, -34),
		"orilla": Vector2(2.8, 5.4),
		"n": 3,
		"alto": Vector2(5, 6.6),
		"aparte": 4.0,
		"solido": true,
		"especies": ["sauce"]
	},
	# Las cortaderas del arroyo: en el bajo y enfrente, contra la orilla.
	{
		"id": "cortaderas_bajo",
		"silueta": "mata",
		"zona": "bajo",
		"donde": "cauce",
		"tramo": Vector2(-10.5, 10.4),
		"orilla": Vector2(-4.6, 5.6),
		"n": 22,
		"alto": Vector2(1.5, 2.1),
		"aparte": 1.7,
		"especies": ["cortadera"]
	},
	{
		"id": "cortaderas_arroyo",
		"silueta": "mata",
		"zona": "enfrente_o",
		"donde": "cauce",
		"tramo": Vector2(-73, -32),
		"orilla": Vector2(-4.6, 4.6),
		"n": 24,
		"alto": Vector2(1.4, 2.0),
		"aparte": 2.2,
		"especies": ["cortadera"]
	},
	# Cardos en flor: contra el alambrado de la llegada y en el potrero de lo de Irma.
	{
		"id": "cardos_lomo",
		"silueta": "mata",
		"zona": "bajo",
		"donde": Vector4(-26.5, 5.3, 4.5, 1.4),
		"n": 10,
		"alto": Vector2(.7, 1.2),
		"aparte": 1.0,
		"especies": ["cardo"]
	},
	{
		"id": "cardos_irma",
		"silueta": "mata",
		"zona": "enfrente",
		"donde": Vector4(-55, -46.4, 5.5, 1.5),
		"n": 9,
		"alto": Vector2(.8, 1.4),
		"aparte": 1.0,
		"especies": ["cardo", "cardo", "pasto"]
	},
	# El potrero de lo de Irma, entre la casa y su montecito: una isleta de chañares y espinillos sueltos.
	{
		"id": "chanares_irma",
		"silueta": "chato",
		"zona": "enfrente",
		"donde": Vector4(-58.2, -49, 3, 2.8),
		"n": 5,
		"alto": Vector2(2.8, 3.8),
		"aparte": 2.0,
		"solido": true,
		"especies": ["chanar"]
	},
	{
		"id": "ralo_irma",
		"silueta": "chato",
		"zona": "enfrente",
		"donde": Vector4(-53, -51, 5, 4),
		"n": 4,
		"alto": Vector2(2.4, 3.2),
		"aparte": 3.4,
		"solido": true,
		"especies": ["espinillo"]
	},
]
## Lo bajo se siembra en estas zonas: [rectángulo, candidatos por metro cuadrado]. Qué brota en cada punto
## lo decide _brota(): la pendiente, la altura, el arroyo y el ruido.
const SIEMBRA := [
	[Rect2(-93.5, -16.6, 75.4, 27.6), 2.3],
	[Rect2(-96, -100, 156, 24.4), .6],
	[Rect2(42, -76, 46, 27), 1.0],
	[Rect2(-92, -76, 28, 46.5), .8],
	[Rect2(60, -100, 112, 24.4), .3],
]

var r
var af
var j
var azar := RandomNumberGenerator.new()
## Lo que se armó: las mallas de cartas (las que ralea densidad()), las sólidas y las de sombra.
var mallas: Array[MultiMeshInstance3D] = []
var solidas: Array[MeshInstance3D] = []
var sombras: Array[MeshInstance3D] = []
## Cuántos hay de cada especie, cuántas cartas y cuántos triángulos.
var censo := {}
## Cuántos quedaron plantados de cada manchón (los de relieve.MANCHONES y los de MAS).
var por_manchon := {}
var cartas_total := 0
var triangulos := 0
var material: ShaderMaterial
var _solidos := {}
var _sombras := {}
var _cartas := {}
var _restos := {}
var _viento := Vector2(INF, INF)
var _paseos: Array = []
## Donde no brota una mata porque ahí hay algo de otro: los asientos, los hallazgos y la pirca vieja de
## los paseos (paseos.gd) y las piedras del arroyo (arroyo.gd). Cada fila, [centro (x, z), radio].
var _claros: Array = []
## Cuántas matas quedaron sin brotar por caer en un claro.
var despejadas := 0
var _ruido := FastNoiseLite.new()


## Una malla que se va llenando: puntos con su normal, su color y cuánto los mueve el viento.
class Malla:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	## El árbol en curso: de qué altura a qué altura se hamaca, cuánto y con qué fase.
	var pie_y := 0.0
	var alto := 1.0
	var flex := 0.0
	var fase := 0.0

	func punto(p: Vector3, normal: Vector3, color: Color, mas := 1.0) -> int:
		v.append(p)
		n.append(normal)
		c.append(color)
		var f := clampf((p.y - pie_y) / alto, 0.0, 1.0)
		uv2.append(Vector2(flex * f * f * mas, fase))
		return v.size() - 1

	func malla() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = c
		var uv := PackedVector2Array()
		uv.resize(v.size())
		uv.fill(Vector2(.5, .5))
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m


func montar(relieve) -> void:
	r = relieve
	af = r.af
	j = r.j
	name = "plantas"
	azar.seed = 4106
	_ruido.seed = 4106
	_ruido.frequency = .085
	_paseos = [
		Relieve.SUBIDA,
		Relieve.BAJADA,
		Relieve.ORILLA,
		Relieve.A_LA_PLAYITA,
		Relieve.AL_RINCON,
		Relieve.VUELTA,
		Relieve.ENFRENTE
	]
	_despejar()
	_materiales()
	_plantar_mas()
	for planta in r.plantados:
		_armar(planta)
	_sembrar()
	_al_pie_de_la_piedra()
	_vestir_alamos()
	_cerrar()


# --- El material ---


func _materiales() -> void:
	var sh := Shader.new()
	sh.code = (
		"""shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_disabled, shadows_disabled;
// Lo plantado del relieve. Las cartas (MultiMesh): un atlas de 4 x 3 dibujos (rojo: claridad; verde:
// cuánto es flor), el color de cada una y, en sus datos, [dibujo + 16 x color de la flor, fase, cuánto la
// mueve el viento, si está plantada (1: se dobla desde el pie y abajo toma el color del suelo; -1: sin
// fundirse con el suelo, para la que crece sobre el pastizal oscuro de siempre) o cuelga (0)]. Lo sólido (una malla): el color
// va por vértice y el vaivén, en UV2 [cuánto, fase]; sus datos de instancia valen cero, o sea el
// dibujo liso.
uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform sampler2D alumbrado : filter_linear, repeat_disable;
uniform vec4 zona;
uniform float encendido = 1.0;
uniform vec2 viento = vec2(0.0);
uniform vec3 suelo = vec3(0.4, 0.4, 0.23);
const vec3 FLOR[6] = vec3[](%s);
varying vec3 tinte;
varying vec3 flor;
varying vec3 luces;
varying vec3 afuera;
varying float funde;
void vertex() {
	float alto = 1.0 - UV.y;
	float plantada = abs(INSTANCE_CUSTOM.a);
	funde = mix(1.0, smoothstep(0.0, 0.42, alto), step(0.5, INSTANCE_CUSTOM.a));
	float dato = floor(INSTANCE_CUSTOM.r + 0.5);
	float celda = mod(dato, 16.0);
	flor = FLOR[int(clamp(floor(dato / 16.0), 0.0, 5.0))];
	UV = (UV + vec2(mod(celda, 4.0), floor(celda / 4.0))) * vec2(0.25, 1.0 / 3.0);
	tinte = COLOR.rgb;
	float fase = INSTANCE_CUSTOM.g * 6.283 + UV2.y + dot(VERTEX.xz, vec2(0.37, 0.21));
	float vaiven = sin(TIME * 1.6 + fase) * 0.6 + sin(TIME * 3.7 + fase * 1.7) * 0.25;
	float peso = INSTANCE_CUSTOM.b * mix(1.0, alto * alto, plantada) + UV2.x;
	vec2 empuje = viento * (0.75 + 0.35 * vaiven) + vec2(0.02 * vaiven);
	VERTEX.xz += empuje * peso;
	VERTEX.y -= length(empuje) * peso * 0.3 * plantada;
	// La hoja recibe la luz como la copa entera, por las dos caras; la mata, como el suelo.
	vec3 n = normalize(NORMAL * mix(0.62, 0.12, plantada) + vec3(0.0, 0.6, 0.0));
	afuera = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
	luces = textureLod(alumbrado, (VERTEX.xz - zona.xy) * zona.zw, 0.0).rgb * encendido;
}
void fragment() {
	vec4 t = texture(atlas, UV);
	ALBEDO = mix(suelo, mix(tinte, flor, t.g) * t.r, funde);
	NORMAL = normalize(afuera);
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * luces;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
}
void light() {
	// Luz envolvente: la hoja deja pasar el sol. A contraluz la copa no queda negra.
	float envuelve = mix(0.3, 1.0, clamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, 0.0, 1.0));
	float trasluz = pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 3.0) * 0.2;
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (envuelve + trasluz) / PI;
}
"""
		% ", ".join(PackedStringArray(COLOR_FLOR.map(_vec3)))
	)
	material = ShaderMaterial.new()
	material.shader = sh
	material.set_shader_parameter("atlas", ImageTexture.create_from_image(_atlas()))
	material.set_shader_parameter("alumbrado", af._alumbrado)
	material.set_shader_parameter(
		"zona", Vector4(af.ORIGEN_LUZ.x, af.ORIGEN_LUZ.y, 1.0 / af.TAM_LUZ.x, 1.0 / af.TAM_LUZ.y)
	)
	af._alumbrados.append(material)


func _vec3(html: String) -> String:
	var c := _claro(Color(html))
	return "vec3(%.4f, %.4f, %.4f)" % [c.r, c.g, c.b]


func _process(_dt: float) -> void:
	if j == null or material == null:
		return
	var c = j.clima
	var v: Vector3 = c.viento if c else Vector3.ZERO
	var w := Vector2(v.x, v.z) * .011
	if not w.is_equal_approx(_viento):
		_viento = w
		material.set_shader_parameter("viento", w)


# --- El atlas ---


func _pinta(img: Image, o: Vector2i, x: int, y: int, claro: float, flor := 0.0) -> void:
	# Dos píxeles de margen en cada dibujo: al achicarse no se mancha con el vecino.
	if x < 2 or x > 61 or y < 2 or y > 61:
		return
	img.set_pixel(o.x + x, o.y + y, Color(clampf(claro, 0.0, 1.0), flor, 0.0, 1.0))


## Un óvalo girado: una hoja, un folíolo, una flor.
func _ovalo(img: Image, o: Vector2i, c: Vector2, radios: Vector2, giro: float, claro: float, flor := 0.0) -> void:
	var tope := ceili(maxf(radios.x, radios.y)) + 1
	var cs := cos(giro)
	var sn := sin(giro)
	for y in range(floori(c.y) - tope, ceili(c.y) + tope + 1):
		for x in range(floori(c.x) - tope, ceili(c.x) + tope + 1):
			var d := Vector2(x + .5, y + .5) - c
			var q := Vector2(d.x * cs + d.y * sn, -d.x * sn + d.y * cs) / radios
			var m := q.length_squared()
			if m <= 1.0:
				# El borde, un punto más oscuro: la hoja se recorta contra la de atrás.
				_pinta(img, o, x, y, claro * (1.0 - .2 * m), flor)


## Un trazo que se afina, con comba: una brizna, un tallo, una hoja larga.
func _trazo(
	img: Image, o: Vector2i, a: Vector2, b: Vector2, ancho: Vector2, claro: Vector2, comba := 0.0, flor := 0.0
) -> void:
	var pasos := int(a.distance_to(b) * 1.6) + 2
	var lado := (b - a).orthogonal().normalized()
	for k in pasos + 1:
		var f := float(k) / pasos
		var p := a.lerp(b, f) + lado * sin(f * PI) * comba
		var medio := maxf(lerpf(ancho.x, ancho.y, f) * .5, .5)
		for dx in range(-ceili(medio), ceili(medio) + 1):
			for dy in range(-ceili(medio), ceili(medio) + 1):
				if Vector2(dx, dy).length() <= medio + .2:
					_pinta(img, o, int(p.x) + dx, int(p.y) + dy, lerpf(claro.x, claro.y, f), flor)


## El atlas, pintado una vez: doce dibujos en gris que cada carta tiñe con su verde y con su flor.
func _atlas() -> Image:
	var img := Image.create(256, 192, false, Image.FORMAT_RGBA8)
	img.fill(Color(.62, 0, 0, 0))
	var p := RandomNumberGenerator.new()
	p.seed = 2006
	# 0 · Liso: lo sólido.
	img.fill_rect(Rect2i(0, 0, 64, 64), Color(1, 0, 0, 1))
	# 1 · Fronda: hojas chicas apiñadas (tala, molle, chañar, chilca).
	var o := Vector2i(64, 0)
	for k in 64:
		var a := p.randf() * TAU
		var d := sqrt(p.randf()) * 27.0
		var c := Vector2(32, 32) + Vector2(cos(a), sin(a) * .92) * d
		_ovalo(
			img, o, c, Vector2(p.randf_range(3.6, 5.4), p.randf_range(2.0, 3.0)), p.randf() * PI, p.randf_range(.6, 1.0)
		)
	# 2 · Espinillo: hoja de pluma, finita, y los pompones.
	o = Vector2i(128, 0)
	for k in 46:
		var a := p.randf() * TAU
		var d := sqrt(p.randf())
		var c := Vector2(32, 34) + Vector2(cos(a) * 27.0, sin(a) * 21.0) * d
		var rumbo := Vector2.from_angle(p.randf_range(-.5, .5) + (PI if p.randf() < .5 else 0.0))
		var claro := p.randf_range(.6, .95)
		_trazo(img, o, c - rumbo * 5.0, c + rumbo * 5.0, Vector2(1.6, 1.2), Vector2(claro, claro))
		for hoja in range(-4, 5, 2):
			var q := c + rumbo * hoja
			_trazo(
				img,
				o,
				q - rumbo.orthogonal() * 2.6,
				q + rumbo.orthogonal() * 2.6,
				Vector2(1.3, 1.3),
				Vector2(claro, claro)
			)
	for k in 15:
		var a := p.randf() * TAU
		var c := Vector2(32, 32) + Vector2(cos(a) * 25.0, sin(a) * 20.0) * sqrt(p.randf())
		_ovalo(img, o, c, Vector2.ONE * p.randf_range(2.3, 3.2), 0.0, 1.0, 1.0)
	# 3 · Sauce: hebras que caen, con la hojita larga a los dos lados.
	o = Vector2i(192, 0)
	for k in 11:
		var x := 6.0 + k * 5.2 + p.randf_range(-1.6, 1.6)
		var largo := p.randf_range(30.0, 57.0)
		var punta := Vector2(x + p.randf_range(-5.0, 5.0), 3.0 + largo)
		var claro := p.randf_range(.66, .96)
		_trazo(img, o, Vector2(x, 3), punta, Vector2(1.2, 1.0), Vector2(claro * .8, claro), p.randf_range(-2.5, 2.5))
		var hojas := int(largo / 4.2)
		for h in hojas:
			var f := (h + .6) / hojas
			var q := Vector2(x, 3).lerp(punta, f)
			var cae := Vector2(1.9 if h % 2 == 0 else -1.9, 2.9)
			_ovalo(img, o, q + cae, Vector2(3.3, 1.15), cae.angle(), claro * p.randf_range(.9, 1.06))
	# 4 · Álamo: la hoja en rombo, apretada.
	o = Vector2i(0, 64)
	for k in 58:
		var a := p.randf() * TAU
		var d := sqrt(p.randf())
		var c := Vector2(32, 32) + Vector2(cos(a) * 23.0, sin(a) * 28.0) * d
		_ovalo(
			img,
			o,
			c,
			Vector2(p.randf_range(3.2, 4.4), p.randf_range(2.6, 3.4)),
			p.randf() * PI,
			p.randf_range(.58, 1.0)
		)
	# 5 · Paraíso: el racimo de folíolos y la flor lila.
	o = Vector2i(64, 64)
	for raquis in 5:
		var a := -1.15 + raquis * .57 + p.randf_range(-.12, .12)
		var rumbo := Vector2(sin(a), -cos(a))
		var base := Vector2(32, 50)
		var largo := p.randf_range(30.0, 40.0)
		var claro := p.randf_range(.66, .95)
		_trazo(img, o, base, base + rumbo * largo, Vector2(1.3, 1.0), Vector2(claro * .8, claro * .8))
		for h in 6:
			var q := base + rumbo * largo * (h + 1.4) / 7.0
			for lado in [-1.0, 1.0]:
				var hoja: Vector2 = rumbo.rotated(lado * .95)
				_ovalo(img, o, q + hoja * 4.2, Vector2(4.0, 1.7), hoja.angle(), claro * p.randf_range(.9, 1.08))
	for racimo in 5:
		var c := Vector2(p.randf_range(12.0, 52.0), p.randf_range(8.0, 30.0))
		for k in 7:
			_ovalo(
				img,
				o,
				c + Vector2(p.randf_range(-4.5, 4.5), p.randf_range(-3.5, 3.5)),
				Vector2.ONE * p.randf_range(1.5, 2.2),
				0.0,
				p.randf_range(.86, 1.0),
				1.0
			)
	# 6 · Eucalipto: la hoja en hoz, colgando de la ramita.
	o = Vector2i(128, 64)
	for rama in 4:
		var desde := Vector2(8.0 + rama * 15.0 + p.randf_range(-3.0, 3.0), p.randf_range(4.0, 12.0))
		var hasta := desde + Vector2(p.randf_range(-9.0, 9.0), p.randf_range(8.0, 16.0))
		_trazo(img, o, desde, hasta, Vector2(1.4, 1.0), Vector2(.5, .56))
		for h in 5:
			var q := desde.lerp(hasta, p.randf())
			var punta := q + Vector2(p.randf_range(-7.0, 7.0), p.randf_range(15.0, 24.0))
			var claro := p.randf_range(.66, 1.0)
			_trazo(img, o, q, punta, Vector2(3.0, 1.0), Vector2(claro * .86, claro), p.randf_range(-3.5, 3.5))
	# 7 · Pasto: la mata de briznas (pajonal, pasto alto).
	o = Vector2i(192, 64)
	for k in 17:
		var pie := Vector2(32.0 + p.randf_range(-9.0, 9.0), 61)
		var punta := Vector2(pie.x + p.randf_range(-24.0, 24.0), p.randf_range(4.0, 30.0))
		var claro := p.randf_range(.72, 1.0)
		_trazo(img, o, pie, punta, Vector2(3.0, .9), Vector2(claro * .78, claro), (punta.x - pie.x) * .12)
	# 8 · Cortadera: la fuente de hojas largas que se doblan y los penachos.
	o = Vector2i(0, 128)
	for k in 20:
		var pie := Vector2(32.0 + p.randf_range(-5.0, 5.0), 61)
		var abre := p.randf_range(-1.0, 1.0)
		var codo := pie + Vector2(abre * 17.0, p.randf_range(-36.0, -24.0))
		var punta := codo + Vector2(abre * p.randf_range(8.0, 13.0), p.randf_range(4.0, 15.0))
		var claro := p.randf_range(.66, .96)
		_trazo(img, o, pie, codo, Vector2(2.4, 1.5), Vector2(claro * .66, claro), -abre * 2.0)
		_trazo(img, o, codo, punta, Vector2(1.5, .8), Vector2(claro, claro * 1.04), -abre * 2.0)
	for k in 4:
		var x := 32.0 + (k - 1.5) * 8.0 + p.randf_range(-2.0, 2.0)
		var alto := p.randf_range(5.0, 12.0)
		_trazo(img, o, Vector2(32, 60), Vector2(x, alto + 14.0), Vector2(1.3, 1.1), Vector2(.56, .8))
		_ovalo(img, o, Vector2(x, alto + 8.5), Vector2(1.9, 8.5), (x - 32.0) * .02, 1.0, 1.0)
	# 9 · Cardo: la hoja con espinas, los tallos y las cabezas violetas.
	o = Vector2i(64, 128)
	for k in 9:
		var pie := Vector2(32.0 + p.randf_range(-4.0, 4.0), 61)
		var punta := Vector2(pie.x + p.randf_range(-27.0, 27.0), p.randf_range(26.0, 50.0))
		var claro := p.randf_range(.7, .98)
		_trazo(img, o, pie, punta, Vector2(4.6, 1.4), Vector2(claro * .7, claro), (punta.x - pie.x) * .1)
		var eje := (punta - pie).normalized()
		for d in 6:
			var q := pie.lerp(punta, (d + 1.0) / 7.0)
			for lado in [-1.0, 1.0]:
				_trazo(img, o, q, q + eje.rotated(lado * 1.1) * 5.0, Vector2(1.9, .6), Vector2(claro, claro))
	for k in 4:
		var x := 32.0 + (k - 1.5) * 11.0 + p.randf_range(-3.0, 3.0)
		var alto := p.randf_range(8.0, 20.0)
		_trazo(img, o, Vector2(32, 60), Vector2(x, alto + 4.0), Vector2(1.8, 1.4), Vector2(.56, .8))
		_ovalo(img, o, Vector2(x, alto + 4.5), Vector2(4.2, 3.2), 0.0, .7)
		_ovalo(img, o, Vector2(x, alto), Vector2(4.3, 3.6), 0.0, 1.0, 1.0)
	# 10 · Yuyos en flor: hojas bajas y las flores sueltas arriba.
	o = Vector2i(128, 128)
	for k in 12:
		var pie := Vector2(32.0 + p.randf_range(-16.0, 16.0), 61)
		var punta := Vector2(pie.x + p.randf_range(-14.0, 14.0), p.randf_range(26.0, 46.0))
		var claro := p.randf_range(.68, .96)
		_trazo(img, o, pie, punta, Vector2(2.6, .9), Vector2(claro * .7, claro), (punta.x - pie.x) * .1)
	for k in 12:
		var c := Vector2(p.randf_range(8.0, 56.0), p.randf_range(8.0, 34.0))
		_trazo(img, o, Vector2(c.x + p.randf_range(-3.0, 3.0), 60), c, Vector2(1.1, 1.0), Vector2(.56, .8))
		_ovalo(img, o, c, Vector2.ONE * p.randf_range(2.4, 3.3), 0.0, 1.0, 1.0)
	# 11 · Junco: varas derechas, algunas con la punta parda.
	o = Vector2i(192, 128)
	for k in 15:
		var pie := Vector2(8.0 + k * 3.4 + p.randf_range(-1.2, 1.2), 61)
		var punta := Vector2(pie.x + p.randf_range(-5.0, 5.0), p.randf_range(4.0, 26.0))
		var claro := p.randf_range(.7, 1.0)
		_trazo(img, o, pie, punta, Vector2(2.2, 1.3), Vector2(claro * .82, claro), p.randf_range(-1.2, 1.2))
		if k % 3 == 0:
			_trazo(img, o, punta, punta + Vector2(0, 6.5), Vector2(2.8, 2.8), Vector2(.55, .6))
	img.generate_mipmaps()
	return img


# --- Las piezas ---


static func _marco(eje: Vector3) -> Basis:
	var ref := Vector3.UP if absf(eje.y) < .9 else Vector3.RIGHT
	var x := ref.cross(eje).normalized()
	return Basis(x, eje, eje.cross(x).normalized())


## El color como lo espera el sombreador. No es la curva entera del sRGB: con ella lo verde queda negro
## al lado del terreno, que lleva sus colores tal cual (lo mismo que hacen las cartas de la estación).
static func _claro(c: Color) -> Color:
	return Color(pow(c.r, 1.35), pow(c.g, 1.35), pow(c.b, 1.35))


func _lineal(html: String, f := 1.0) -> Color:
	var c := _claro(Color(html))
	return Color(c.r * f, c.g * f, c.b * f)


## Un tono de la lista, en lineal (así llega al sombreador), con su variación.
func _tono(lista: Array, variar := .1) -> Color:
	var f := azar.randf_range(1.0 - variar, 1.0 + variar)
	var c := _claro(Color(lista[azar.randi_range(0, lista.size() - 1)]))
	return Color(c.r * f * azar.randf_range(.96, 1.04), c.g * f, c.b * f * azar.randf_range(.9, 1.04))


func _al_azar() -> Vector3:
	return Vector3(azar.randf_range(-1, 1), azar.randf_range(-1, 1), azar.randf_range(-1, 1)).normalized()


## Un giro cualquiera con el frente más o menos hacia `normal`.
func _giro_hacia(normal: Vector3, desorden := .6) -> Basis:
	var n := (normal + _al_azar() * desorden).normalized()
	var ref := Vector3.UP if absf(n.y) < .9 else Vector3.RIGHT
	return Basis.looking_at(-n, ref).rotated(n, azar.randf() * TAU)


## Un caño de `lados` caras entre dos puntos, con un radio y un color en cada punta.
func _tubo(m: Malla, a: Vector3, b: Vector3, ra: float, rb: float, ca: Color, cb: Color, lados := 5) -> void:
	var marco := _marco((b - a).normalized())
	var desde := m.v.size()
	for k in lados:
		var d := marco * Vector3(cos(TAU * k / lados), 0, sin(TAU * k / lados))
		m.punto(a + d * ra, d, ca)
		m.punto(b + d * rb, d, cb)
	for k in lados:
		var i0 := desde + k * 2
		var i1 := desde + ((k + 1) % lados) * 2
		m.idx.append_array([i0, i0 + 1, i1 + 1, i0, i1 + 1, i1])


## Un tronco o una rama por varios puntos, que se afina de `r0` a `r1`.
func _rama(m: Malla, puntos: Array, r0: float, r1: float, color: Color, lados := 5) -> void:
	for i in puntos.size() - 1:
		var fa := float(i) / (puntos.size() - 1)
		var fb := float(i + 1) / (puntos.size() - 1)
		_tubo(
			m,
			puntos[i],
			puntos[i + 1],
			lerpf(r0, r1, fa),
			lerpf(r0, r1, fb),
			color * lerpf(.78, 1.0, fa),
			color * lerpf(.78, 1.0, fb),
			lados
		)


## El bulto de una copa: una bola de pocos gajos, abollada, más oscura abajo que arriba.
func _bola(
	m: Malla, centro: Vector3, radios: Vector3, tono: Color, gajos := 6, anillos := 4, bulto := .14, giro := -1.0
) -> void:
	var base := Basis(Vector3.UP, azar.randf() * TAU if giro < 0.0 else giro)
	var desde := m.v.size()
	for a in anillos + 1:
		var phi := PI * a / anillos
		for s in gajos:
			var th := TAU * (s + .5 * (a % 2)) / gajos
			var d := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var f := 1.0
			if a > 0 and a < anillos:
				f += azar.randf_range(-bulto, bulto)
			var sombra := lerpf(.6, 1.0, smoothstep(-.7, .6, d.y)) * azar.randf_range(.95, 1.05)
			m.punto(centro + base * (d * radios * f), (base * (d / radios)).normalized(), tono * sombra)
	for a in anillos:
		for s in gajos:
			var i0 := desde + a * gajos + s
			var i1 := desde + a * gajos + (s + 1) % gajos
			m.idx.append_array([i0, i0 + gajos, i1 + gajos, i0, i1 + gajos, i1])


## La falda del sauce: lo que cuelga de una copa, con el borde de abajo en flecos.
func _falda(m: Malla, centro: Vector3, arriba: float, abajo: float, largo: float, tono: Color, gajos := 11) -> void:
	var desde := m.v.size()
	for s in gajos:
		var th := TAU * s / gajos + azar.randf_range(-.18, .18)
		var d := Vector3(cos(th), 0, sin(th))
		var cae := largo * (azar.randf_range(.5, .74) if s % 2 == 0 else azar.randf_range(.84, 1.0))
		m.punto(centro + d * arriba, (d + Vector3.UP * .5).normalized(), tono * .96)
		m.punto(
			centro + d * abajo * azar.randf_range(.9, 1.1) - Vector3.UP * cae,
			(d + Vector3.UP * .2).normalized(),
			tono * azar.randf_range(.74, .88),
			1.9
		)
	for s in gajos:
		var i0 := desde + s * 2
		var i1 := desde + ((s + 1) % gajos) * 2
		m.idx.append_array([i0, i0 + 1, i1 + 1, i0, i1 + 1, i1])


## El huso del álamo: anillos de [altura, radio] (fracciones de `alto` y `radio`) sobre el pie.
func _huso(m: Malla, pie: Vector3, alto: float, radio: float, perfil: Array, tono: Color, gajos := 6) -> void:
	var desde := m.v.size()
	var giro := azar.randf() * TAU
	for a in perfil.size():
		for s in gajos:
			var th := giro + TAU * (s + .5 * (a % 2)) / gajos
			var d := Vector3(cos(th), 0, sin(th))
			var ancho: float = radio * perfil[a][1] * azar.randf_range(.86, 1.12)
			var sombra := lerpf(.66, 1.0, float(a) / (perfil.size() - 1)) * azar.randf_range(.94, 1.06)
			m.punto(
				pie + d * ancho + Vector3.UP * alto * perfil[a][0], (d + Vector3.UP * .35).normalized(), tono * sombra
			)
	for a in perfil.size() - 1:
		for s in gajos:
			var i0 := desde + a * gajos + s
			var i1 := desde + a * gajos + (s + 1) % gajos
			m.idx.append_array([i0, i0 + gajos, i1 + gajos, i0, i1 + gajos, i1])


## Una carta del atlas: `tam` en metros, `base` su giro, `flex` cuánto la mueve el viento. Con `pie`, el
## borde de abajo queda en `pos` y se dobla desde ahí; sin él va centrada y tiembla entera. `resto`, de 0 a
## 1: las de resto alto son las primeras que se dejan de dibujar en los perfiles bajos.
func _carta(
	dibujo: int, flor: int, pos: Vector3, tam: Vector2, base: Basis, color: Color, flex: float, pie: bool, resto: float
) -> void:
	var t := Transform3D(base.scaled_local(Vector3(tam.x, tam.y, 1.0)), pos)
	var planta := 0.0
	if pie:
		t = t * Transform3D(Basis.IDENTITY, Vector3(0, .5, 0))
		# Sobre el relieve la mata toma abajo el color de la tierra; sobre el pastizal de siempre, no.
		planta = -1.0 if Relieve.a_lo_llano(pos.x, pos.z) <= 0.0 else 1.0
	var clave := Vector3i(0 if pos.z < NORTE_Z else 1, floori(pos.x / CELDA), floori(pos.z / CELDA))
	if not _cartas.has(clave):
		_cartas[clave] = []
	_cartas[clave].append([t, color, Color(dibujo + 16 * flor, azar.randf(), flex, planta), resto])


## Las cartas de un bulto de la copa: pegadas a la cáscara, hacia afuera del árbol y hacia arriba.
func _hojas(
	esp: Dictionary, c: Vector3, radios: Vector3, centro: Vector3, cuantas: int, tam: Vector2, opciones := {}
) -> void:
	var flor: int = opciones.get("flor", BLANCA)
	var cuelga: bool = opciones.get("cuelga", false)
	var tope: float = opciones.get("tope", INF)
	var flex: float = opciones.get("flex", .5)
	for i in cuantas:
		var d := (_al_azar() + (c - centro).normalized() * .6 + Vector3(0, .32, 0)).normalized()
		var p := c + d * radios * azar.randf_range(.9, 1.06)
		var lado := azar.randf_range(tam.x, tam.y)
		var forma := Vector2(lado, lado)
		var base: Basis
		if cuelga:
			# Hebras que caen: cartas paradas, de cara hacia afuera.
			base = Basis(Vector3.UP, atan2(d.x, d.z) + azar.randf_range(-.6, .6))
			forma = Vector2(lado * .72, lado * 1.25)
			p.y -= lado * .4
		else:
			base = _giro_hacia((d / radios).normalized(), .75)
		p.y = minf(p.y, tope - forma.y * .4)
		_carta(esp.carta, flor, p, forma, base, _tono(esp.hojas, .13), flex, false, [0.0, .3, .7][i % 3])


## Una mata de cartas cruzadas, plantada en `pie`. En un claro no brota, pero tira los mismos dados: lo que
## se siembra después cae donde caía.
func _mata(
	dibujo: int, flor: int, pie: Vector3, tam: Vector2, color: Color, flex: float, resto: float, planos := 2
) -> void:
	var giro := azar.randf() * TAU
	var brota := not _en_claro(Vector2(pie.x, pie.z), tam.x * .5)
	if not brota:
		despejadas += 1
	for k in planos:
		var base := Basis(Vector3.UP, giro + k * PI / planos + azar.randf_range(-.2, .2))
		if brota:
			_carta(dibujo, flor, pie, tam, base, color * (1.0 if k == 0 else .93), flex, true, resto)
		else:
			azar.randf()


## Los claros: lo que pusieron los paseos y el arroyo. Los paseos se arman después de lo plantado, así que
## se leen de sus tablas; las piedras del arroyo ya están.
func _despejar() -> void:
	if Paseos.pedidos():
		for id in Paseos.ASIENTOS:
			_claros.append([Paseos.ASIENTOS[id][0], 1.25])
		for id in Paseos.SITIOS:
			_claros.append([Paseos.SITIOS[id], 1.5 if id in ["bebedero", "arado"] else .7])
		for tramo in Paseos.PIRCA:
			var a: Vector2 = tramo[0]
			var b: Vector2 = tramo[1]
			for k in ceili(a.distance_to(b) / .6) + 1:
				_claros.append([a.lerp(b, k / float(ceili(a.distance_to(b) / .6))), .55])
	if r.arroyo:
		for roca in r.arroyo.rocas:
			var tam: Vector3 = roca[1]
			_claros.append([Vector2(roca[0].x, roca[0].z), maxf(tam.x, tam.z) * .5])


## La mata de medio ancho `medio` plantada en `q` pisa un claro.
func _en_claro(q: Vector2, medio: float) -> bool:
	for claro in _claros:
		if q.distance_to(claro[0]) < claro[1] + medio * .5:
			return true
	return false


# --- Las especies ---


## En qué malla sólida va lo que se planta en el punto.
func _zona(p: Vector3) -> String:
	if p.z >= NORTE_Z:
		return "llegada" if p.x > -32.0 else ("lomo" if p.x > -76.0 else "vega")
	return "norte_o" if p.x < -45.0 else ("norte_c" if p.x < 45.0 else "norte_e")


func _malla_de(grupo: Dictionary, clave: String) -> Malla:
	if not grupo.has(clave):
		grupo[clave] = Malla.new()
	return grupo[clave]


## Arma lo que relieve.gd plantó: [pie, alto, radio, silueta, zona, id del manchón].
func _armar(planta: Array) -> void:
	var pie: Vector3 = planta[0]
	var alto: float = planta[1]
	var ancho: float = planta[2] * 2.0
	var lista: Array = MANCHON.get(planta[5], POR_SILUETA.get(planta[3], ["tala"]))
	for fila in MAS:
		if fila.id == planta[5]:
			lista = fila.especies
	# De la lista, por turno: cada manchón queda con la mezcla que dice, sin depender de la suerte.
	var especie: String = lista[por_manchon.get(planta[5], 0) % lista.size()]
	censo[especie] = censo.get(especie, 0) + 1
	por_manchon[planta[5]] = por_manchon.get(planta[5], 0) + 1
	var m := _malla_de(_solidos, _zona(pie))
	m.pie_y = pie.y
	m.alto = alto
	m.fase = azar.randf() * TAU
	m.flex = .5
	# La sombra, sólo cerca de donde se camina: el campo del oeste y la galería del arroyo de enfrente.
	var s: Malla = null
	if planta[3] != "mata":
		if pie.z >= NORTE_Z:
			s = _malla_de(_sombras, _zona(pie))
		elif pie.x < -45.0 and pie.z > -78.0:
			s = _malla_de(_sombras, "arroyo" if pie.z > -56.0 else "galeria")
	match especie:
		"espinillo":
			_espinillo(m, s, pie, alto, ancho)
		"tala":
			_tala(m, s, pie, alto, ancho)
		"molle":
			_molle(m, s, pie, alto, ancho)
		"algarrobo":
			_algarrobo(m, s, pie, alto, ancho)
		"chanar":
			_chanar(m, s, pie, alto, ancho)
		"sauce":
			_sauce(m, s, pie, alto, ancho)
		"alamo":
			_alamo(m, s, pie, alto, ancho)
		"paraiso":
			_paraiso(m, s, pie, alto, ancho)
		"eucalipto":
			_eucalipto(m, s, pie, alto, ancho)
		"chilca":
			_chilca(m, pie, alto, ancho)
		"cortadera":
			_mata(CORTADERA, CREMA, pie, Vector2(maxf(ancho, alto * .9), alto), _tono(CORTADERAS), .8, 0.0, 3)
		"cardo":
			_mata(CARDO, VIOLETA, pie, Vector2(maxf(ancho * .8, alto * .8), alto), _tono(CARDOS), .45, 0.0)
		"junco":
			_mata(JUNCO, BLANCA, pie, Vector2(alto * .7, alto), _tono(JUNCOS), .7, 0.0)
		"pajonal":
			_mata(PASTO, BLANCA, pie, Vector2(alto * 1.3, alto), _tono(DORADOS), .8, 0.0, 3)
		_:
			_mata(PASTO, BLANCA, pie, Vector2(alto * 1.2, alto), _tono(PASTOS), .9, 0.0, 3)


## La copa que hace sombra: el mismo bulto, más chico, para que abajo quede sol entre las hojas.
func _sombra(s: Malla, c: Vector3, radios: Vector3) -> void:
	if s == null:
		return
	_bola(s, c, radios * .8, Color.BLACK, 7, 3, .22)


## Un bulto de copa con sus hojas (y su sombra).
func _copa(
	m: Malla,
	s: Malla,
	esp: Dictionary,
	c: Vector3,
	radios: Vector3,
	centro: Vector3,
	cartas: int,
	tam: Vector2,
	op := {}
) -> void:
	var gajos := 7 if radios.x > 1.5 else 6
	var apaga: float = op.get("apaga", .82)
	_bola(m, c, radios, _tono(esp.hojas, .08) * apaga, gajos, 4, op.get("bulto", .14))
	_sombra(s, c, radios)
	_hojas(esp, c, radios, centro, cartas, tam, op)


## Espinillo: varios tallos oscuros desde el pie y la copa chata, más ancha que alta, toda en flor.
func _espinillo(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.espinillo
	var corteza := _lineal(esp.tronco)
	var centro := pie + Vector3(0, alto * .8, 0)
	var tallos := azar.randi_range(2, 3)
	var giro := azar.randf() * TAU
	for k in tallos:
		var a := giro + TAU * k / tallos + azar.randf_range(-.4, .4)
		var d := Vector3(cos(a), 0, sin(a))
		var codo := pie + d * ancho * .1 + Vector3.UP * alto * azar.randf_range(.3, .4)
		var punta := pie + d * ancho * azar.randf_range(.2, .28) + Vector3.UP * alto * azar.randf_range(.66, .74)
		_rama(m, [pie + d * .06 - Vector3.UP * .1, codo, punta], alto * .028, alto * .012, corteza)
		var radios := Vector3(ancho * azar.randf_range(.28, .36), alto * azar.randf_range(.1, .13), ancho * .3)
		_copa(m, s, esp, punta + Vector3.UP * alto * .08, radios, centro, 9, Vector2(.7, 1.05), {"flor": AMARILLA})
	# La tapa: un disco que junta las tres copas en un paraguas.
	var tapa := Vector3(ancho * .4, alto * .1, ancho * .38)
	_copa(m, s, esp, pie + Vector3.UP * alto * .84, tapa, centro, 10, Vector2(.7, 1.05), {"flor": AMARILLA})


## Tala: tronco gris quebrado, ramas en zigzag y la copa redonda, despareja, apenas más ancha que alta.
func _tala(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.tala
	var corteza := _lineal(esp.tronco)
	var cae := Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized() * ancho * .07
	var horqueta := pie + cae + Vector3.UP * alto * .34
	_rama(
		m,
		[pie - Vector3.UP * .1, pie + cae * 1.6 + Vector3.UP * alto * .17, horqueta],
		alto * .05,
		alto * .034,
		corteza,
		6
	)
	var centro := pie + cae + Vector3.UP * alto * .68
	var bultos := 5
	var giro := azar.randf() * TAU
	for k in bultos:
		var a := giro + TAU * k / (bultos - 1)
		var lejos := ancho * (.0 if k == 0 else azar.randf_range(.2, .27))
		var c := centro + Vector3(cos(a) * lejos, alto * (.1 if k == 0 else azar.randf_range(-.1, .06)), sin(a) * lejos)
		var radio := ancho * (.3 if k == 0 else azar.randf_range(.2, .27))
		var radios := Vector3(radio, minf(radio * .82, alto * .2), radio * azar.randf_range(.85, 1.0))
		var codo := horqueta.lerp(c, .5) + Vector3(azar.randf_range(-.2, .2), -radios.y * .3, azar.randf_range(-.2, .2))
		_rama(m, [horqueta, codo, c], alto * .026, alto * .01, corteza, 4)
		_copa(m, s, esp, c, radios, centro, 8, Vector2(.75, 1.2), {"tope": pie.y + alto})


## Molle: una bola apretada y oscura que arranca casi desde el suelo.
func _molle(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.molle
	ancho *= .88
	_rama(m, [pie - Vector3.UP * .1, pie + Vector3.UP * alto * .3], alto * .05, alto * .04, _lineal(esp.tronco), 5)
	var centro := pie + Vector3.UP * alto * .56
	_copa(m, s, esp, centro, Vector3(ancho * .4, alto * .4, ancho * .38), centro, 14, Vector2(.7, 1.1), {"apaga": .78})
	var giro := azar.randf() * TAU
	for k in 3:
		var a := giro + TAU * k / 3.0 + azar.randf_range(-.3, .3)
		var c := centro + Vector3(cos(a) * ancho * .26, -alto * azar.randf_range(.1, .2), sin(a) * ancho * .26)
		var radios := Vector3(ancho * .24, alto * .22, ancho * .24)
		_copa(m, s, esp, c, radios, centro, 6, Vector2(.7, 1.05), {"apaga": .76})


## Algarrobo: tronco grueso y corto, ramas largas casi horizontales y la copa en capas, abierta.
func _algarrobo(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.algarrobo
	var corteza := _lineal(esp.tronco)
	var horqueta := pie + Vector3(azar.randf_range(-.15, .15), alto * .3, azar.randf_range(-.15, .15))
	_rama(m, [pie - Vector3.UP * .1, horqueta], alto * .075, alto * .055, corteza, 6)
	var centro := pie + Vector3.UP * alto * .72
	var giro := azar.randf() * TAU
	for k in 5:
		var a := giro + TAU * k / 5.0 + azar.randf_range(-.25, .25)
		var arriba := k % 2 == 0
		var lejos := ancho * (azar.randf_range(.26, .32) if not arriba else azar.randf_range(.12, .2))
		var c := pie + Vector3(cos(a) * lejos, alto * (.84 if arriba else azar.randf_range(.58, .66)), sin(a) * lejos)
		var radios := Vector3(ancho * azar.randf_range(.2, .25), alto * .11, ancho * azar.randf_range(.18, .23))
		var codo := horqueta.lerp(c, .6) + Vector3.UP * alto * .03
		_rama(m, [horqueta, codo, c], alto * .034, alto * .012, corteza, 4)
		_copa(m, s, esp, c, radios, centro, 8, Vector2(.75, 1.15), {"tope": pie.y + alto, "apaga": .86, "flor": CREMA})


## Chañar: el tronco verde amarillento a la vista, ramas que suben y poca hoja gris arriba: un vaso.
func _chanar(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.chanar
	var corteza := _lineal(esp.tronco)
	ancho *= .7
	var horqueta := pie + Vector3(azar.randf_range(-.2, .2), alto * .42, azar.randf_range(-.2, .2))
	_rama(
		m,
		[pie - Vector3.UP * .1, pie.lerp(horqueta, .5) + Vector3(.12, 0, -.08), horqueta],
		alto * .034,
		alto * .024,
		corteza,
		5
	)
	var centro := pie + Vector3.UP * alto * .8
	var giro := azar.randf() * TAU
	for k in 4:
		var a := giro + TAU * k / 3.0
		var lejos := ancho * (.0 if k == 3 else azar.randf_range(.26, .34))
		var c := pie + Vector3(cos(a) * lejos, alto * (.86 if k == 3 else azar.randf_range(.7, .8)), sin(a) * lejos)
		_rama(m, [horqueta, horqueta.lerp(c, .55) + Vector3.UP * alto * .06, c], alto * .018, alto * .008, corteza, 4)
		var radios := Vector3(ancho * .22, alto * .1, ancho * .22)
		_copa(m, s, esp, c, radios, centro, 6, Vector2(.6, .9), {"tope": pie.y + alto, "apaga": .9})


## Sauce criollo: el tronco ladeado, la copa alta y clara, y lo que cuelga.
func _sauce(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.sauce
	var corteza := _lineal(esp.tronco)
	m.flex = .75
	var cae := Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized() * ancho * .12
	var horqueta := pie + cae + Vector3.UP * alto * .46
	_rama(
		m,
		[pie - Vector3.UP * .1, pie + cae * .3 + Vector3.UP * alto * .22, horqueta],
		alto * .05,
		alto * .032,
		corteza,
		6
	)
	var centro := pie + cae + Vector3.UP * alto * .74
	var giro := azar.randf() * TAU
	for k in 4:
		var a := giro + TAU * k / 3.0
		var lejos := ancho * (.0 if k == 3 else azar.randf_range(.2, .26))
		var c := (
			centro + Vector3(cos(a) * lejos, alto * (.08 if k == 3 else azar.randf_range(-.06, .02)), sin(a) * lejos)
		)
		var radio := ancho * (.26 if k == 3 else .22)
		var radios := Vector3(radio, alto * .15, radio)
		_rama(m, [horqueta, c], alto * .022, alto * .01, corteza, 4)
		var tono := _tono(esp.hojas, .08)
		_bola(m, c, radios, tono * .86, 7, 4, .12)
		_sombra(s, c, radios)
		if k < 3:
			# Lo que cuelga, hasta poco más arriba de una cabeza.
			var largo := maxf(minf(alto * azar.randf_range(.36, .5), c.y - pie.y - 2.0), .5)
			_falda(m, c - Vector3.UP * radios.y * .2, radio * .86, radio * .94, largo, tono * .64)
			var fleco := c - Vector3.UP * largo * .62
			var ancho_fleco := Vector3(radio * 1.12, largo * .4, radio * 1.12)
			_hojas(esp, fleco, ancho_fleco, centro, 14, Vector2(1.1, 1.7), {"cuelga": true, "flex": 1.0})
		_hojas(esp, c, radios * Vector3(1.05, 1.0, 1.05), centro, 10, Vector2(1.0, 1.5), {"cuelga": true, "flex": 1.0})
		_hojas(esp, c, radios, centro, 4, Vector2(.9, 1.3), {"tope": pie.y + alto, "flex": .8})


## Álamo: una columna. El tronco claro abajo y el huso de hoja que tiembla.
func _alamo(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.alamo
	m.flex = .9
	_rama(m, [pie - Vector3.UP * .1, pie + Vector3.UP * alto * .3], alto * .024, alto * .017, _lineal(esp.tronco), 5)
	var tono := _tono(esp.hojas, .08)
	var perfil := [[.12, .3], [.2, .78], [.38, 1.0], [.6, .86], [.8, .56], [.93, .28], [1.0, .03]]
	_huso(m, pie, alto, ancho * .5, perfil, tono * .84)
	if s != null:
		_huso(s, pie, alto, ancho * .4, [[.14, .5], [.4, 1.0], [.8, .5], [.98, .05]], Color.BLACK, 5)
	var centro := pie + Vector3.UP * alto * .55
	for k in 4:
		var c := pie + Vector3.UP * alto * lerpf(.26, .84, k / 3.0)
		var radio := ancho * lerpf(.5, .3, absf(k - 1.2) / 2.0)
		_hojas(
			esp, c, Vector3(radio, alto * .12, radio), centro, 7, Vector2(.9, 1.3), {"tope": pie.y + alto, "flex": 1.0}
		)


## Paraíso: tronco derecho, ramas en abanico y el paraguas redondo, con la flor lila de noviembre.
func _paraiso(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.paraiso
	var corteza := _lineal(esp.tronco)
	var horqueta := pie + Vector3.UP * alto * .42
	_rama(m, [pie - Vector3.UP * .1, pie + Vector3.UP * alto * .2, horqueta], alto * .032, alto * .024, corteza, 7)
	var centro := pie + Vector3.UP * alto * .74
	var giro := azar.randf() * TAU
	for k in 6:
		var a := giro + TAU * k / 5.0 + azar.randf_range(-.2, .2)
		var lejos := ancho * (.0 if k == 5 else azar.randf_range(.24, .3))
		var c := pie + Vector3(cos(a) * lejos, alto * (.82 if k == 5 else azar.randf_range(.66, .74)), sin(a) * lejos)
		var radio := ancho * (.3 if k == 5 else azar.randf_range(.22, .26))
		var radios := Vector3(radio, alto * (.15 if k == 5 else .16), radio)
		_rama(
			m, [horqueta, horqueta.lerp(c, .55) - Vector3.UP * radios.y * .2, c], alto * .017, alto * .008, corteza, 5
		)
		_copa(m, s, esp, c, radios, centro, 10, Vector2(.95, 1.35), {"flor": LILA, "tope": pie.y + alto})


## Eucalipto (joven): el tronco claro y largo, pocas ramas que suben y penachos de hoja gris azulada.
func _eucalipto(m: Malla, s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.eucalipto
	var corteza := _lineal(esp.tronco)
	ancho *= .58
	m.flex = .7
	var cae := Vector3(azar.randf_range(-.3, .3), 0, azar.randf_range(-.3, .3))
	var punta := pie + cae + Vector3.UP * alto * .9
	_rama(
		m, [pie - Vector3.UP * .1, pie + cae * .4 + Vector3.UP * alto * .45, punta], alto * .034, alto * .01, corteza, 6
	)
	var centro := pie + cae * .7 + Vector3.UP * alto * .7
	var giro := azar.randf() * TAU
	for k in 5:
		var f := lerpf(.5, .9, k / 4.0)
		var a := giro + k * 2.4
		var nudo := pie.lerp(punta, f / .9)
		var lejos := ancho * (.0 if k == 4 else azar.randf_range(.3, .42))
		var c := nudo + Vector3(cos(a) * lejos, alto * .05, sin(a) * lejos)
		_rama(m, [nudo - Vector3.UP * alto * .06, c], alto * .014, alto * .007, corteza, 4)
		var radios := Vector3(ancho * .26, alto * .075, ancho * .26)
		_copa(
			m,
			s,
			esp,
			c,
			radios,
			centro,
			7,
			Vector2(.9, 1.3),
			{"cuelga": true, "tope": pie.y + alto + .4, "flex": .9, "apaga": .86}
		)


## Chilca: una mata redonda y tupida, hasta la rodilla o la cintura.
func _chilca(m: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.chilca
	m.flex = .25
	var c := pie + Vector3.UP * alto * .5
	var radios := Vector3(ancho * .42, alto * .5, ancho * .42)
	_bola(m, c, radios, _tono(esp.hojas, .1) * .8, 5, 3, .18)
	_hojas(esp, c, radios, c - Vector3.UP * alto * .4, 6, Vector2(.4, .62), {"tope": pie.y + alto + .1, "flex": .5})


## Una piedra suelta: un bulto gris, medio enterrado.
func _piedra(pie: Vector3, tam: float) -> void:
	var m := _malla_de(_solidos, _zona(pie))
	m.flex = 0.0
	_bola(m, pie + Vector3.UP * tam * .12, Vector3(tam * .5, tam * .34, tam * .42), _tono(PIEDRAS, .08), 5, 3, .2)


# --- Dónde ---


## Lo que suma este paquete (MAS), por el mismo filtro que los manchones. Los dados de relieve.gd quedan
## como estaban: lo que arma después (las pircas) no se mueve.
func _plantar_mas() -> void:
	var estado: int = r.azar.state
	r.azar.seed = 4107
	for fila: Dictionary in MAS:
		var alto: Vector2 = fila.alto
		var ancho: Vector2 = fila.get("ancho", Relieve.ANCHOS[fila.silueta])
		for p: Vector2 in r._lugares(fila):
			var h: float = r.azar.randf_range(alto.x, alto.y)
			var w: float = h * r.azar.randf_range(ancho.x, ancho.y)
			# No encima de lo que ya está plantado: un árbol, lejos de otra copa; una mata, del tronco y de
			# otra mata.
			var libre := true
			for otra in r.plantados:
				var lejos := Vector2(otra[0].x - p.x, otra[0].z - p.y).length()
				var chica: bool = fila.silueta == "mata" or otra[3] == "mata"
				if lejos < (.7 if chica else (otra[2] + w * .5) * .7):
					libre = false
					break
			if libre:
				r._planta(fila, p, h, w)
	r.azar.state = estado


## Algo bajo de `alto` metros cabe en el punto: no asoma en una visual ni en la fuga, no pisa una huella
## y no cae en el pasillo del auto gris ni en el cruce de doña Irma.
func _cabe(q: Vector2, alto: float) -> bool:
	if Relieve.PASILLO_AUTO.has_point(q) or Relieve.CRUCE_IRMA.has_point(q):
		return false
	if r.suelo(q.x, q.y) + alto > Relieve.techo(q.x, q.y, .3) - .15:
		return false
	if q.x < -17.0 and q.x > -94.0:
		for paseo in _paseos:
			if Relieve.a_linea(q.x, q.y, paseo) < 1.0:
				return false
	return true


## Los grados de pendiente de la malla en el punto.
func _pendiente(q: Vector2) -> float:
	var gx: float = r.suelo(q.x + .7, q.y) - r.suelo(q.x - .7, q.y)
	var gz: float = r.suelo(q.x, q.y + .7) - r.suelo(q.x, q.y - .7)
	return rad_to_deg(atan(Vector2(gx, gz).length() / 1.4))


func _sembrar() -> void:
	for zona in SIEMBRA:
		var rect: Rect2 = zona[0]
		for i in int(rect.get_area() * zona[1]):
			var q := Vector2(
				azar.randf_range(rect.position.x, rect.end.x), azar.randf_range(rect.position.y, rect.end.y)
			)
			_brota(q)


## Qué crece en el punto: nada en el agua ni en el monte del fondo; juncos en el borde del agua; pasto
## verde y flores en la ribera y en lo llano; pajonal dorado en las faldas; alguna piedra y algún cardo.
## El ruido lo junta en manchones: hay parches tupidos y parches pelados, no una mata cada tanto.
func _brota(q: Vector2) -> void:
	# El monte del fondo y todo lo que hay al sur no se toca.
	if q.y > Relieve.LLANO[3].position.y - .25:
		return
	var con_agua := not (q.y > Relieve.ALCANTARILLA.x and q.y < Relieve.ALCANTARILLA.y)
	var cauce: float = Relieve.a_cauce(q.x, q.y) if con_agua and q.y < 11.4 else INF
	var llano := Relieve.a_lo_llano(q.x, q.y) <= 0.0
	# Sobre el campo de siempre (que tiene su pasto) sólo se viste la ribera del arroyo de enfrente.
	if llano and cauce > 4.6:
		return
	if cauce < Relieve.medio_cauce(q.y) + .2:
		return
	var mancha := smoothstep(-.35, .45, _ruido.get_noise_2d(q.x, q.y))
	var suerte := azar.randf()
	var resto := azar.randf_range(.05, 1.0)
	var suelo := Vector3(q.x, r.suelo(q.x, q.y) - Relieve.HUNDIDO - .03, q.y)
	if cauce < Relieve.medio_lecho(q.y) + .3:
		# El canto rodado: juncos contra el agua, de a grupos.
		if suerte < .55 * mancha and _cabe(q, 1.4):
			var h := azar.randf_range(.8, 1.3)
			_mata(JUNCO, BLANCA, suelo, Vector2(h * .7, h), _tono(JUNCOS), .7, resto * .6)
			censo["junco"] = censo.get("junco", 0) + 1
		return
	var orilla := cauce < Relieve.medio_lecho(q.y) + 3.6
	var pendiente := 0.0 if llano else _pendiente(q)
	if pendiente > 40.0:
		return
	var falda := not orilla and (pendiente > 8.0 or suelo.y > .9)
	if falda:
		if suerte < .02 and _cabe(q, .5):
			_piedra(suelo, azar.randf_range(.3, .7))
			censo["piedra"] = censo.get("piedra", 0) + 1
		elif suerte < .035 and _cabe(q, 1.0):
			var h := azar.randf_range(.6, .95)
			_mata(CARDO, VIOLETA, suelo, Vector2(h * .9, h), _tono(CARDOS), .45, resto * .5)
			censo["cardo"] = censo.get("cardo", 0) + 1
		elif suerte < .035 + .75 * lerpf(.18, 1.0, mancha) and _cabe(q, 1.0):
			# El pajonal: dorado, con alguna mata que todavía está verde. Más alto donde está tupido.
			var h := azar.randf_range(.5, .8) * lerpf(.8, 1.25, mancha)
			var tono := _tono(DORADOS, .12) if azar.randf() < .78 else _tono(PASTOS, .12)
			_mata(PASTO, BLANCA, suelo, Vector2(h * 1.7, h), tono, .85, resto)
			censo["pajonal"] = censo.get("pajonal", 0) + 1
		return
	if suerte < .1 and _cabe(q, .55):
		var flor: int = [AMARILLA, VIOLETA, BLANCA, AMARILLA, ROSADA][azar.randi_range(0, 4)]
		var h := azar.randf_range(.34, .52)
		_mata(FLORES, flor, suelo, Vector2(h * 1.5, h), _tono(PASTOS, .1), .6, resto)
		censo["yuyo en flor"] = censo.get("yuyo en flor", 0) + 1
	elif suerte < .1 + (.8 if orilla else .7) * lerpf(.2, 1.0, mancha) and _cabe(q, 1.1):
		var h := azar.randf_range(.45, .85) * lerpf(.75, 1.3, mancha)
		var tono := _tono(PASTOS, .12) if orilla or azar.randf() < .72 else _tono(DORADOS, .1)
		_mata(PASTO, BLANCA, suelo, Vector2(h * 1.6, h), tono, .95, resto)
		censo["pasto alto"] = censo.get("pasto alto", 0) + 1


## Al pie de cada bocha de granito y de las pircas, lo que crece donde no llega el diente de la vaca.
func _al_pie_de_la_piedra() -> void:
	for bocha in r.bochas:
		var centro: Vector3 = bocha[0]
		var tam: Vector3 = bocha[1]
		for k in 3:
			var a := azar.randf() * TAU
			var q := Vector2(centro.x + cos(a) * tam.x * .62, centro.z + sin(a) * tam.z * .62)
			if Relieve.a_lo_llano(q.x, q.y) <= 0.0 or not _cabe(q, .9):
				continue
			var h := azar.randf_range(.45, .8)
			var tono := _tono(DORADOS, .1) if k > 0 else _tono(PASTOS, .1)
			_mata(PASTO, BLANCA, Vector3(q.x, r.suelo(q.x, q.y) - .1, q.y), Vector2(h * 1.3, h), tono, .85, .3 + k * .3)
	for tramo in Relieve.CIERRE_SUR:
		if tramo[2] != "pirca":
			continue
		var a: Vector2 = tramo[0]
		var b: Vector2 = tramo[1]
		for k in int(a.distance_to(b) / .9):
			var q := a.lerp(b, azar.randf()) + Vector2(azar.randf_range(-.3, .3), -azar.randf_range(.45, .8))
			if azar.randf() < .4 or not _cabe(q, .7):
				continue
			var h := azar.randf_range(.35, .6)
			_mata(PASTO, BLANCA, Vector3(q.x, r.suelo(q.x, q.y) - .1, q.y), Vector2(h * 1.3, h), _tono(PASTOS), .9, .5)


## Los álamos de siempre (playa.gd, el grupo «copas»): conos lisos y oscuros. Los dos grupos de enfrente
## y el del lomo toman el verde y la hoja de los álamos nuevos. Los del este del playón y los del fondo
## quedan como están.
func _vestir_alamos() -> void:
	var esp: Dictionary = ESPECIES.alamo
	var verde: StandardMaterial3D = af.g.material(VERDE_ALAMO_VIEJO)
	for copa: MeshInstance3D in get_tree().get_nodes_in_group("copas"):
		var c: Vector3 = copa.global_position
		if c.z > NORTE_Z and (c.x > -18.5 or c.z > Relieve.LLANO[3].position.y - .2):
			continue
		copa.material_override = verde
		var alto: float = copa.scale.y
		var radio: float = copa.scale.x
		for k in 20:
			var f := azar.randf_range(-.42, .46)
			var a := azar.randf() * TAU
			var ancho := radio * lerpf(1.0, .4, f + .5) * .86
			var p := c + Vector3(cos(a) * ancho, f * alto, sin(a) * ancho)
			var lado := azar.randf_range(.8, 1.15)
			var base := _giro_hacia(Vector3(cos(a), .25, sin(a)), .5)
			_carta(ALAMO, BLANCA, p, Vector2(lado, lado), base, _tono(esp.hojas, .12), 1.0, false, [0.0, .3, .7][k % 3])
		censo["alamo de antes, vestido"] = censo.get("alamo de antes, vestido", 0) + 1


# --- El armado ---


func _cerrar() -> void:
	for clave in _solidos:
		var m: Malla = _solidos[clave]
		if m.idx.is_empty():
			continue
		var n := MeshInstance3D.new()
		n.name = "plantas_" + clave
		n.mesh = m.malla()
		n.material_override = material
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(r._norte if clave.begins_with("norte") else self).add_child(n)
		solidas.append(n)
		triangulos += m.idx.size() / 3
	# Las sombras: mallas que no se ven, con el material de siempre (ningún programa nuevo).
	var oscuro := StandardMaterial3D.new()
	oscuro.cull_mode = BaseMaterial3D.CULL_DISABLED
	for clave in _sombras:
		var m: Malla = _sombras[clave]
		if m.idx.is_empty():
			continue
		var n := MeshInstance3D.new()
		n.name = "sombra_" + clave
		n.mesh = m.malla()
		n.material_override = oscuro
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		n.visibility_range_end = RANGO_SOMBRA
		(r._norte if clave in ["arroyo", "galeria"] else self).add_child(n)
		sombras.append(n)
	var cuadro := QuadMesh.new()
	for clave: Vector3i in _cartas:
		var lista: Array = _cartas[clave]
		# De la más necesaria a la que sobra: con menos densidad ralea parejo, sin pelar un árbol entero.
		lista.sort_custom(func(a, b): return a[3] < b[3])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = cuadro
		mm.instance_count = lista.size()
		var restos := PackedFloat32Array()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i][0])
			mm.set_instance_color(i, lista[i][1])
			mm.set_instance_custom_data(i, lista[i][2])
			restos.append(lista[i][3])
		var n := MultiMeshInstance3D.new()
		n.name = "cartas_%d_%d_%d" % [clave.x, clave.y, clave.z]
		n.multimesh = mm
		n.material_override = material
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end = RANGO
		(self if clave.x == 1 else r._norte).add_child(n)
		mallas.append(n)
		_restos[n] = restos
		cartas_total += lista.size()
	triangulos += cartas_total * 2
	_solidos.clear()
	_sombras.clear()
	_cartas.clear()


## La densidad de lo chico, de 0 a 1 (la del pasto del perfil de equipo.gd): quedan las cartas de resto
## menor o igual. Las copas pierden un tercio de sus hojas; el pasto ralea parejo.
func densidad(f: float) -> void:
	for n in mallas:
		var restos: PackedFloat32Array = _restos[n]
		n.multimesh.visible_instance_count = -1 if f >= 1.0 else restos.bsearch(f + .0001, true)


## Para la prueba y el plano: cuánto hay de cada cosa.
func cuenta() -> Dictionary:
	return {
		"especies": censo,
		"manchones": por_manchon,
		"cartas": cartas_total,
		"triangulos": triangulos,
		"solidas": solidas.size(),
		"mallas_de_cartas": mallas.size(),
		"sombras": sombras.size()
	}
