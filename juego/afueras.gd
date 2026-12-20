extends Node3D
const Copy = preload("res://copy.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
const Relieve = preload("res://relieve.gd")
const Arroyo = preload("res://arroyo.gd")
const Paseos = preload("res://paseos.gd")
## Las afueras de la estación: el campo de enfrente, la ruta caminable, el camino de tierra y el
## Paraje El Tala, un caserío de pocas cuadras al sudeste. Todo es estático y va en lotes por celda:
## una malla por celda de 40 m (más el suelo, las luces y el pasto en MultiMesh), así el campo entero
## cuesta pocas llamadas. Lo lejano se apaga con visibility_range y lo tapa la niebla.
##
## El norte es -Z. La ruta corre sobre X en Z=-23. El playón ocupa X ±18, Z -18..10.
## Lo caminable: la ruta y el campo de enfrente (X -95..150, Z -75..-16.6) y el campo del sudeste con
## el pueblo (X 18.4..130, Z -16.6..135). Pasando la tranquera de Los Talas, que está cerrada, se ve la laguna
## (X 44..113.5, Z 135..184, laguna.gd). Afuera de eso hay alambrados y topes.
## Detrás del playón, pasando la tranquerita, el fondo: el sendero del monte, la huella vieja, el claro y el
## tajamar (Fondo.ZONAS; el mundo lo arman fondo.gd y tajamar.gd, acá van el piso, los bordes y la huella).
##
## Cuando la campaña necesita encerrar a Nico (la persecución), el director pide un cerco: cerco().

## Lo que se lee afuera (textos en copy/textos.md, sección Afueras): [prompt, lo que dice Nico] o,
## para leer en pantalla, [prompt, título, texto]. Los bordes y avisos son un texto solo.
var TEXTOS := {
	"af_miel": [Copy.t("campo.leer_miel"), Copy.t("campo.miel"), Copy.t("campo.pedidos")],
	"af_picada": [Copy.t("campo.leer_picada"), Copy.t("campo.picada"), Copy.t("campo.menu")],
	"af_fm": [Copy.t("campo.leer_fm"), Copy.t("campo.fm"), Copy.t("campo.avisos")],
	# Hallazgos (cuentan para el contador).
	"af_walkman": [Copy.t("afueras.walkman.accion"), Copy.t("afueras.walkman")],
	"af_diario": [Copy.t("afueras.diario.accion"), Copy.t("afueras.diario.titulo"), Copy.t("afueras.diario")],
	"af_afiche": [Copy.t("afueras.afiche.accion"), Copy.t("afueras.afiche")],
	"af_radio": [Copy.t("afueras.radio.accion"), Copy.t("afueras.radio")],
	"af_pintadas": [Copy.t("afueras.pintadas.accion"), Copy.t("afueras.pintadas")],
	"af_colillas": [Copy.t("afueras.colillas.accion"), Copy.t("afueras.colillas")],
	"af_huellas": [Copy.t("afueras.huellas.accion"), Copy.t("afueras.huellas")],
	"af_lechuza": [Copy.t("afueras.lechuza.accion"), Copy.t("afueras.lechuza")],
	"af_pelota": [Copy.t("afueras.pelota.accion"), Copy.t("afueras.pelota")],
	"af_remis": [Copy.t("afueras.remis.accion"), Copy.t("afueras.remis")],
	# Carteles que se leen pero no cuentan.
	"af_pueblo": [Copy.t("afueras.pueblo.accion"), Copy.t("afueras.pueblo")],
	"af_asfalto": [Copy.t("afueras.asfalto.accion"), Copy.t("afueras.asfalto")],
	"af_basura": [Copy.t("afueras.basura.accion"), Copy.t("afueras.basura")],
	"af_campo": [Copy.t("afueras.campo.accion"), Copy.t("afueras.campo")],
	"af_lotes": [Copy.t("afueras.lotes.accion"), Copy.t("afueras.lotes")],
	# Lo que dice Nico en los bordes.
	"borde": Copy.t("afueras.borde"),
	"borde_ruta": Copy.t("afueras.borde_ruta"),
	"borde_pueblo": Copy.t("afueras.borde_pueblo"),
	"borde_campo": Copy.t("afueras.borde_campo"),
	"borde_laguna": Copy.t("afueras.borde_laguna"),
	"borde_monte": Copy.t("fondo.borde_monte"),
	"borde_agua": Copy.t("tajamar.borde_agua"),
	"bocina": Copy.t("afueras.bocina"),
	"roce": Copy.t("afueras.roce"),
	"todos": Copy.t("afueras.todos"),
}
## Los diez que cuentan, en el orden en que se suelen encontrar.
const HALLAZGOS := [
	"af_colillas",
	"af_walkman",
	"af_diario",
	"af_pintadas",
	"af_huellas",
	"af_afiche",
	"af_radio",
	"af_remis",
	"af_lechuza",
	"af_pelota"
]
## Rectángulos caminables (x, z, ancho, largo) además del playón.
const CAMINABLE := [
	Rect2(-95, -75, 245, 58.4), Rect2(18.4, -16.6, 111.6, 151.6), Fondo.ZONAS[0], Fondo.ZONAS[1], Fondo.ZONAS[2]
]
const PLAYON := Rect2(-18, -18.1, 36, 28.2)
## Perímetro con lo que dice Nico al llegar: [desde, hasta, texto].
const BORDES := [
	[Vector2(-95, -75), Vector2(150, -75), "borde_campo"],
	[Vector2(-95, -75), Vector2(-95, -31.5), "borde"],
	[Vector2(150, -75), Vector2(150, -31.5), "borde"],
	[Vector2(-95, -31.5), Vector2(-95, -16.6), "borde_ruta"],
	[Vector2(150, -31.5), Vector2(150, -16.6), "borde_ruta"],
	[Vector2(130, -16.6), Vector2(130, 135), "borde"],
	[Vector2(18.4, 135), Vector2(130, 135), "borde_laguna"],
	[Vector2(18.4, 10.1), Vector2(18.4, 135), "borde"],
	# El fondo: el contorno de Fondo.ZONAS (monte cerrado) y, adentro del tajamar, donde ya no se hace pie.
	[Vector2(10, 10.1), Vector2(10, 22.1), "borde_monte"],
	[Vector2(2, 22.1), Vector2(10, 22.1), "borde_monte"],
	[Vector2(2, 22.1), Vector2(2, 48), "borde_monte"],
	[Vector2(-30, 48), Vector2(2, 48), "borde_monte"],
	[Vector2(-30, 48), Vector2(-30, 62), "borde_monte"],
	[Vector2(-70, 62), Vector2(-30, 62), "borde_monte"],
	[Vector2(-70, 56), Vector2(-70, 62), "borde_monte"],
	[Vector2(-70, 36), Vector2(-70, 44), "borde_monte"],
	[Vector2(-70, 36), Vector2(-36, 36), "borde_monte"],
	[Vector2(-36, 18), Vector2(-36, 36), "borde_monte"],
	[Vector2(-36, 18), Vector2(-4, 18), "borde_monte"],
	[Vector2(-4, 10.1), Vector2(-4, 18), "borde_monte"],
	[Tajamar.HONDO.position, Vector2(Tajamar.HONDO.end.x, Tajamar.HONDO.position.y), "borde_agua"],
	[Vector2(Tajamar.HONDO.end.x, Tajamar.HONDO.position.y), Tajamar.HONDO.end, "borde_agua"],
	[Vector2(Tajamar.HONDO.position.x, Tajamar.HONDO.end.y), Tajamar.HONDO.end, "borde_agua"],
]
const CELDA := 40.0
## Hasta dónde se dibuja cada celda: más allá la niebla ya la tapó.
const RANGO := 125.0
const RANGO_PASTO := 58.0
const RANGO_LETRAS := 26.0
## Desde el pueblo lo suelto se apaga por distancia y no entero: lo del shop queda a más de 50 m (el
## cambio es a 62 del centro y lo más alejado arranca a 11), y lo que Nico lleva o dejó cerca se sigue viendo.
const RANGO_SUELTOS := 45.0
const PASTIZAL := "#353e2a"
const TIERRA := "#4a3f30"
const BARRO := "#3b3326"
const QUEBRACHO := "#4b3428"
const ALAMBRE := "#5d6366"
const CHAPA := "#6f7066"
const OXIDO := "#6e3d24"
const VIDRIO := "#141c22"
const LUZ := "#e9b468"
const SODIO := "#ffb766"

var j
var g
var azar := RandomNumberGenerator.new()
var hallados := {}
var hogar
var chacra
## Casas de enfrente, carteles del frente, campanario, caminos y monte (caserio.gd).
var caserio
## La laguna con su muelle y la casilla de los pescadores, del otro lado de la tranquera (laguna.gd).
var laguna
## El relieve de la 4.1: los cerros, el lomo del oeste y el arroyo (relieve.gd). Sin él, null.
var relieve
## Lo que viste los paseos del relieve: el portillo, las huellas, el mirador y los hallazgos (paseos.gd).
var paseos
var activo := true
## Para la prueba: fuerza el clímax sin tocar la historia.
var _lotes := {}
var _padres := {}
var auto_remis := StaticBody3D.new()
var lampara_remis: SpotLight3D
var radio_pilas: AudioStreamPlayer3D
var impulso_hamaca := 0.0
var _armando_remis := false
var _cubo_v := PackedVector3Array()
var _cubo_n := PackedVector3Array()
var _cuerpo := StaticBody3D.new()
var _tope_playon: StaticBody3D
var _camioneta: CollisionShape3D
var _pasto: ShaderMaterial
var _celdas_pasto := {}
var _evitar: Array[Rect2] = []
## Lo que el pasto esquiva en el fondo (el sendero, el claro, el agua): pedazos chicos que sólo se consultan
## adentro de FONDO_CAJA, para no alargar la siembra del resto del campo.
var _evitar_fondo: Array[Rect2] = []
const FONDO_CAJA := Rect2(-76, 9, 96, 58)
var _rueda := Node3D.new()
var _hamaca := Node3D.new()
var _tele: MeshInstance3D
var _ojos: MeshInstance3D
var _camion := Node3D.new()
## La caja del camión es sólida para Nico: no se lo puede atravesar caminando ni tirándose encima.
var _camion_cuerpo := AnimatableBody3D.new()
var _camion_z := -21.2
var _camion_listo := false
## Donde espera la caja del camión mientras no pasa (bajo tierra, al principio de la ruta).
const CAMION_DESDE_X := -300.0
## Medio largo hacia la trompa y hacia la cola, medio ancho y alto de la caja (coordenadas del camión).
const CAMION_TROMPA := 5.64
const CAMION_COLA := -7.74
const CAMION_ANCHO := 1.25
const CAMION_ALTO := 3.6
var _bocinazo := false
var _lluvia: CPUParticles3D
var _lluvia_mat: StandardMaterial3D
var _frenado := false
var _libre_t := 0.0
var _rumbo := Vector3.FORWARD
var _auto_antes := Vector3.ZERO
var _avisos := {}
var _recordo_caja := false
## El aviso de los diez queda acá hasta que no haya lectura ni pantalla abierta.
var _todos_pendiente := false
var _ladridos := 25.0
var _t := 0.0
var _lejos := false
var _tele_t := 0.0
var _parpadeo := 4.0
var _ultimo_timbre := -10.0


func build(juego) -> void:
	j = juego
	j.nico.limite_camino = frenar_en_la_punta
	j.corriente.registrar("pueblo", func(hay: bool): alumbrado(1.0 if hay else 0.0))
	g = j.g
	azar.seed = 4122006
	var cubo := BoxMesh.new().get_mesh_arrays()
	for i in cubo[Mesh.ARRAY_INDEX]:
		_cubo_v.append(cubo[Mesh.ARRAY_VERTEX][i])
		_cubo_n.append(cubo[Mesh.ARRAY_NORMAL][i])
	_cuerpo.name = "topes"
	add_child(_cuerpo)
	_suelo()
	_ruta()
	_postes()
	_alambrados()
	_estancia()
	if j.carga:
		await j.carga.paso(0.46)
	for r in [
		Rect2(-20, -47.5, 7.5, 8.7),
		Rect2(18.5, -47.5, 6.5, 8.7),
		Rect2(-13, -47.5, 3, 3),
		Rect2(102, -67, 13, 12),
		Rect2(97, -59, 6, 6),
		Rect2(56.5, -16.4, 5, 2.8),
		Rect2(107, 110, 6, 8),
		Rect2(36, -52, 4, 4)
	]:
		_evitar.append(r)
	_campo()
	_carteles()
	_garita()
	if j.carga:
		await j.carga.paso(0.48)
	_pueblo()
	if j.carga:
		await j.carga.paso(0.5)
	_plaza()
	_baldio()
	_camion_armar()
	_topes()
	_veredas()
	_acceso()
	if j.carga:
		await j.carga.paso(0.52)
	caserio = preload("res://caserio.gd").new()
	caserio.reservar(self)
	_alumbrado = ImageTexture.create_from_image(_mapa)
	_mapa = null
	_evitar.append(Rect2(92.7, 22.6, 6.6, 7.7))
	preload("res://sembrados.gd").new().montar(self)
	if j.carga:
		await j.carga.paso(0.55)
	_evitar.append(Rect2(39., 85.5, 7.7, 7.))
	chacra = preload("res://chacra.gd").new()
	add_child(chacra)
	chacra.montar(self)
	add_child(caserio)
	caserio.montar(self)
	laguna = preload("res://laguna.gd").new()
	add_child(laguna)
	laguna.montar(self)
	_fondo()
	if Relieve.activo:
		# Los paseos visten el portillo: el relieve pregunta por ellos al armar el suyo.
		if Paseos.pedidos():
			paseos = Paseos.new()
		relieve = Relieve.new()
		add_child(relieve)
		relieve.montar(self)
		if paseos:
			add_child(paseos)
			paseos.montar(self)
	if j.carga:
		await j.carga.paso(0.57)
	_pasto_armar()
	if j.carga:
		await j.carga.paso(0.59)
	_cerrar_lotes()
	if j.carga:
		await j.carga.paso(0.61)
	_lluvia_armar()
	_faro()
	_abrir_playon()
	if relieve:
		relieve.abrir_portillo()


# --- Lotes: cajas sueltas que terminan en una malla por celda ---


func _clave(pos: Vector3) -> String:
	return "k%d_%d" % [floori(pos.x / CELDA), floori(pos.z / CELDA)]


## Una caja de `size` en `pos`, girada por `base`. Sin clave va a la celda que le toca.
func _p(pos: Vector3, size: Vector3, color: String, base := Basis.IDENTITY, clave := "") -> void:
	if _armando_remis:
		clave = "luz_remis" if clave == "luz" else "k_remis"
	elif clave == "":
		clave = _clave(pos)
	if not _lotes.has(clave):
		_lotes[clave] = []
	_lotes[clave].append([pos, size, Color(color), base])


## Un palo de sección `d` entre dos puntos.
func _t3(a: Vector3, b: Vector3, d: float, color: String, clave := "") -> void:
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.FORWARD
	_p(
		(a + b) * .5,
		Vector3(d, d, a.distance_to(b)),
		color,
		Basis.looking_at(eje, ref),
		clave if clave != "" else _clave((a + b) * .5)
	)


## Caja en coordenadas de un transform (casas, carteles girados).
func _pt(t: Transform3D, pos: Vector3, size: Vector3, color: String, giro := Basis.IDENTITY) -> void:
	_p(t * pos, size, color, t.basis * giro)


## Ventana encendida: emite sin luz real.
func _luz(pos: Vector3, size: Vector3, color := LUZ, base := Basis.IDENTITY) -> void:
	_p(pos, size, color, base, "luz")


func _cerrar_lotes() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .9
	var pueblo := _material_pueblo()
	var brillo := StandardMaterial3D.new()
	brillo.vertex_color_use_as_albedo = true
	brillo.vertex_color_is_srgb = true
	brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for clave in _lotes:
		var piezas: Array = _lotes[clave]
		var v := PackedVector3Array()
		var nr := PackedVector3Array()
		var co := PackedColorArray()
		v.resize(piezas.size() * 36)
		nr.resize(v.size())
		co.resize(v.size())
		var k := 0
		for pieza in piezas:
			var pos: Vector3 = pieza[0]
			var size: Vector3 = pieza[1]
			var tinte: Color = pieza[2]
			var base: Basis = pieza[3]
			# Los hastiales se cortan en oblicuo. Las normales siguen perpendiculares a las caras.
			var normales := base.inverse().transposed()
			for i in 36:
				v[k] = pos + base * (_cubo_v[i] * size)
				nr[k] = (normales * _cubo_n[i]).normalized()
				co[k] = tinte
				k += 1
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nr
		arr[Mesh.ARRAY_COLOR] = co
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := MeshInstance3D.new()
		m.name = "lote_" + clave
		m.mesh = malla
		m.material_override = brillo if clave.begins_with("luz") else mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if clave == "suelo" or clave.begins_with("k"):
			m.material_override = pueblo
		if clave.begins_with("k"):
			m.visibility_range_end = RANGO
		var padre: Node3D = _padres.get(clave, self)
		padre.add_child(m)
		if clave == "luz_tele":
			_tele = m
			m.material_override = StandardMaterial3D.new()
			m.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		elif clave == "luz_ojos":
			_ojos = m
	_lotes.clear()


func _solido(pos: Vector3, size: Vector3, yaw := 0.0) -> void:
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = size
	col.shape = forma
	col.position = pos
	col.rotation.y = yaw
	(auto_remis if _armando_remis else _cuerpo).add_child(col)


## Pared invisible de A a B (en el plano), de cuatro metros de alto.
func _muro(a: Vector2, b: Vector2) -> void:
	var c := (a + b) * .5
	var d := b - a
	_solido(Vector3(c.x, 1.5, c.y), Vector3(.4, 4, d.length() + .4), atan2(d.x, d.y))


## Cartel pintado `id` del atlas (herramientas/carteles.py) con el centro en `pos`, mirando a `yaw`.
## Se apaga a una distancia que crece con su tamaño: un cartelón se ve de lejos, un papel no.
func _letrero(id: String, pos: Vector3, yaw := 0.0) -> MeshInstance3D:
	var c: MeshInstance3D = g.letrero(self, id, pos, yaw)
	var tam: Vector2 = g.tam_cartel(id)
	c.visibility_range_end = clampf(maxf(tam.x, tam.y) * 25.0, RANGO_LETRAS, RANGO)
	return c


## Arma con los helpers del taller (poste, bastidor, ménsula) en un nodo suelto y pasa sus cajas y
## caños a los lotes por celda: el montaje de los carteles no suma llamadas de dibujo.
func _montaje(armar: Callable) -> void:
	var suelto := Node3D.new()
	armar.call(suelto)
	for n in suelto.get_children():
		if not n is MeshInstance3D:
			continue
		var color: String = "#" + n.material_override.albedo_color.to_html(false)
		if n.mesh is CylinderMesh:
			# El caño de ocho lados queda como dos cajas cruzadas: de lejos es redondo.
			var r: float = n.scale.x * 1.8
			for giro in [0.0, PI / 4]:
				_p(n.position, Vector3(r, n.scale.y, r), color, Basis(Vector3.UP, giro))
		else:
			_p(n.position, n.scale, color, Basis(Vector3.UP, n.rotation.y))
	suelto.free()


# --- Alumbrado del paraje ---

# Una textura de luz en planta para las fachadas, la calle y los yuyos. Dos píxeles por metro.
# No se suman luces dinámicas a la malla del terreno que cruza toda la escena.
const ORIGEN_LUZ := Vector2(-32, -60)
const TAM_LUZ := Vector2(144, 196)
var _mapa := Image.create(288, 392, false, Image.FORMAT_RGB8)
var _alumbrado: ImageTexture
## Los materiales que pintan el alumbrado del pueblo sobre las paredes y el pasto, y cuánto llega (0 a 1).
var _alumbrados: Array[ShaderMaterial] = []
var _mat_pueblo: ShaderMaterial
var luz_red := 1.0
## Las zonas donde Nico puede estar mientras dura un cerco (cerco()). Vacío: anda suelto.
var _cerco: Array = []
## Cuánto le faltaba para estar adentro en el paso anterior (INF: todavía no se midió) y dónde estaba.
var _cerco_antes := INF
var _cerco_ultimo := Vector3.ZERO
## Hasta acá de afuera es un paso (se devuelve al borde); más es un salto que dio otro.
const PASO_DE_CERCO := .5


func _manchon(p: Vector3, radio: Vector2, tono: Color) -> void:
	var c := (Vector2(p.x, p.z) - ORIGEN_LUZ) * 2.0
	var r := radio * 2.0
	for y in range(maxi(0, floori(c.y - r.y)), mini(_mapa.get_height(), ceili(c.y + r.y))):
		for x in range(maxi(0, floori(c.x - r.x)), mini(_mapa.get_width(), ceili(c.x + r.x))):
			var d := ((Vector2(x + .5, y + .5) - c) / r).length_squared()
			if d < 1.0:
				_mapa.set_pixel(x, y, _mapa.get_pixel(x, y) + tono * (1.0 - d) * (1.0 - d))


func _material_pueblo() -> ShaderMaterial:
	# Uno solo para los lotes y para el terreno del relieve: el mismo programa, nada más que compilar.
	if _mat_pueblo:
		return _mat_pueblo
	# El grano da textura de revoque viejo a los volúmenes grandes, sin UV por edificio.
	var img := Image.create(64, 64, false, Image.FORMAT_L8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 1948
	ruido.frequency = .29
	for y in 64:
		for x in 64:
			var v := clampf(.72 + ruido.get_noise_2d(x, y) * .34, .2, 1.0)
			img.set_pixel(x, y, Color(v, v, v))
	img.generate_mipmaps()
	var sh := Shader.new()
	sh.code = """shader_type spatial;
uniform sampler2D alumbrado : filter_linear, repeat_disable;
uniform sampler2D grano : filter_linear_mipmap, repeat_enable;
uniform vec4 zona;
uniform float encendido = 1.0;
// El relleno del relieve (relieve.gd): con el sol bajo, la claridad del cielo en la ladera que queda a la
// sombra. Sólo lo llevan los vértices de alfa cero (el terreno del relieve, el lecho y las huellas).
uniform vec3 relleno = vec3(0.0);
varying vec3 pos;
varying vec2 pared;
void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = abs((MODEL_MATRIX * vec4(NORMAL,0.0)).xyz);
	pared = n.y > .7 ? pos.xz : vec2(n.x > n.z ? pos.z : pos.x, pos.y);
}
void fragment() {
	float v = texture(grano, pared * .31).r;
	ALBEDO = COLOR.rgb * (.75 + .35 * v);
	vec3 luces = texture(alumbrado, (pos.xz - zona.xy) * zona.zw).rgb * encendido;
	EMISSION = ALBEDO * (luces * (1.0 - .78 * smoothstep(2.8, 6.0, pos.y)) + relleno * step(COLOR.a, .01));
	ROUGHNESS = .91;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("alumbrado", _alumbrado)
	mat.set_shader_parameter("zona", Vector4(ORIGEN_LUZ.x, ORIGEN_LUZ.y, 1.0 / TAM_LUZ.x, 1.0 / TAM_LUZ.y))
	mat.set_shader_parameter("grano", ImageTexture.create_from_image(img))
	_alumbrados.append(mat)
	_mat_pueblo = mat
	return mat


## En el kiosco y la parada de remís, la luz también alcanza a los actores.
func _foco(pos: Vector3, hacia: Vector3, tono: String, potencia: float) -> void:
	var l := SpotLight3D.new()
	if _armando_remis:
		lampara_remis = l
	add_child(l)
	l.position = pos
	l.look_at(hacia)
	l.light_color = Color(tono)
	l.light_energy = potencia
	l.spot_range = 4.6
	l.spot_angle = 55
	l.spot_attenuation = .8
	l.distance_fade_enabled = true
	l.distance_fade_begin = 20
	l.distance_fade_length = 12


func _acceso() -> void:
	# Lámparas de sodio sujetas a los postes de la cooperativa. Entre los conos queda penumbra.
	for z in [-12.0, 18.0, 52.0, 80.0, 112.0]:
		var p := Vector3(55.2, 0, z)
		_t3(p + Vector3(0, 5.45, 0), p + Vector3(-2.55, 5.9, 0), .077, ALAMBRE)
		_t3(p + Vector3(0, 5.13, 0), p + Vector3(-1.65, 5.75, 0), .044, ALAMBRE)
		_p(p + Vector3(-2.65, 5.88, 0), Vector3(.62, .15, .32), "#463f35")
		_luz(p + Vector3(-2.65, 5.78, 0), Vector3(.5, .085, .26), "#ffd68d")
		_manchon(p + Vector3(-4.1, 0, 0), Vector2(9.2, 14.8), Color(.89, .55, .22))
		_p(p + Vector3(0, 1.1, 0), Vector3(.19, .38, .19), "#d1c8b8")
	# Dos charcos de luz fría entre columnas, nacidos de las luces de las tranqueras.
	for z in [3.0, 35.0]:
		var p := Vector3(44.5, 0, z)
		_p(p + Vector3.UP * 1.74, Vector3(.14, 3.56, .14), QUEBRACHO)
		_p(p + Vector3(.16, 3.45, 0), Vector3(.54, .09, .42), CHAPA)
		_luz(p + Vector3(.25, 3.32, 0), Vector3(.16, .2, .16), "#c7dee7")
		_solido(p + Vector3.UP, Vector3(.24, 2, .24))
		_manchon(p + Vector3(1.9, 0, 0), Vector2(9.6, 11.0), Color(.25, .37, .45))
		_tranquera(p, PI / 2, 0.0)
		_muro(Vector2(p.x, z - 4), Vector2(p.x, z))
	for tramo in [[-15.8, -1.0], [3.0, 10.5], [20.5, 31.0], [35.0, 48.0]]:
		_alambrado(Vector2(44.5, tramo[0]), Vector2(44.5, tramo[1]), .47)
	for tramo in [[-11, 2.5], [20.76, 29], [36, 49]]:
		_alambrado(Vector2(56, tramo[0]), Vector2(56, tramo[1]), .58)
	# Caños de alcantarilla, balizas y pasos de la cuneta a los campos.
	for z in [1.0, 16.0, 33.0]:
		_evitar.append(Rect2(42.5, z - 1.7, 5., 3.4))
		_p(Vector3(45.3, -.06, z), Vector3(4.1, .06, 3.2), "#726b5b")
		for lado in [-1, 1]:
			var p := Vector3(46.3, 0, z + 1.56 * lado)
			_p(p + Vector3.UP * .1, Vector3(.96, .28, .14), "#8b8372")
			_p(p + Vector3.UP * .43, Vector3(.08, .78, .08), "#b6b29e")
			_luz(p + Vector3.UP * .76, Vector3(.09, .07, .09), "#b27540")
	# Huellones, banquinas desparejas, ripio y espejo de agua interrumpido.
	var r := RandomNumberGenerator.new()
	r.seed = 7412
	for i in 60:
		var z := -17.9 + i * .92
		for d in [-1.0, 1.0]:
			if i < 38 and (i + int(d)) % 9 != 0:
				_p(Vector3(49.4 + .78 * d + .09 * sin(z * .36), -.071, z), Vector3(.23, .004, .95), "#392f24")
			var x: float = 50 + d * r.randf_range(2.36, 3.12)
			_p(
				Vector3(x, -.071, z),
				Vector3(r.randf_range(.11, .49), .009, r.randf_range(.25, .87)),
				"#534531" if i % 2 else "#403829",
				Basis(Vector3.UP, r.randf())
			)
			if i % 5 == 0:
				_p(Vector3(x - d * .75, -.068, z), Vector3(.31, .01, .75), "#353a3c", Basis(Vector3.UP, .13))
				_p(Vector3(x - d * .76, -.059, z), Vector3(.12, .009, .54), "#48545c")
	for x in [46.8, 53.2]:
		for z in range(-12, 46, 8):
			_p(Vector3(x, .29, z), Vector3(.1, .7, .12), "#adab96")
			_luz(Vector3(x, .56, z), Vector3(.104, .065, .125), "#987040" if x > 50 else "#814632")
	_manchon(Vector3(43, 0, -17.5), Vector2(10, 8), Color(.24, .21, .17))
	_manchon(Vector3(68, 0, 69), Vector2(22, 19), Color(.12, .18, .22))
	_manchon(Vector3(46, 0, 61), Vector2(9, 8), Color(.36, .28, .15))
	_manchon(Vector3(52, 0, 84), Vector2(7, 6), Color(.25, .22, .17))


# --- Suelo, ruta y calles ---


func _suelo() -> void:
	# El pastizal de playa.gd cubre ±120 x ±87,5. Se completa hacia el este y el sur.
	_p(Vector3(140, -.23, 25), Vector3(40, .28, 230), PASTIZAL, Basis.IDENTITY, "suelo")
	_p(Vector3(0, -.23, 116.25), Vector3(240, .28, 57.5), PASTIZAL, Basis.IDENTITY, "suelo")
	# Banquinas de ripio a los dos lados de la ruta, afuera del playón.
	_p(Vector3(25, -.09, -28.5), Vector3(270, .04, 2.2), "#48433a", Basis.IDENTITY, "suelo")
	for tramo in [[-64.0, 92.0], [89.0, 142.0]]:
		_p(Vector3(tramo[0], -.09, -17.6), Vector3(tramo[1], .04, 2.0), "#48433a", Basis.IDENTITY, "suelo")
	# Lo que falta de la ruta hacia los dos lados, con sus líneas.
	for tramo in [[-103.0, 14.0], [128.0, 64.0]]:
		_p(Vector3(tramo[0], -.082, -23), Vector3(tramo[1], .101, 8.8), "#43464a", Basis.IDENTITY, "suelo")
		for z in [-19.67, -26.33]:
			_p(Vector3(tramo[0], -.024, z), Vector3(tramo[1], .007, .111), "#cfcbc0", Basis.IDENTITY, "suelo")
	for x in range(-105, 161, 8):
		if absf(x) > 66:
			_p(Vector3(x, -.024, -23), Vector3(3.44, .007, .15), "#c9bf7c", Basis.IDENTITY, "suelo")
	# Calle Los Talas, de tierra, desde la ruta hasta el fondo del paraje.
	_p(Vector3(50, -.095, 58.2), Vector3(6, .04, 153.6), TIERRA, Basis.IDENTITY, "suelo")
	_evitar.append(Rect2(46.5, -18, 7, 153))
	for z in [55.0, 100.0]:
		_p(Vector3(70, -.094, z), Vector3(96, .04, 6), TIERRA, Basis.IDENTITY, "suelo")
		_evitar.append(Rect2(21.5, z - 3.5, 97, 7))
	_p(Vector3(95, -.093, 88.5), Vector3(6, .04, 73), TIERRA, Basis.IDENTITY, "suelo")
	_evitar.append(Rect2(91.5, 51.5, 7, 74))
	# Asfalto roto en el centro del pueblo, con baches de barro.
	_p(Vector3(50, -.075, 75), Vector3(4.6, .04, 70), "#393b3c", Basis.IDENTITY, "suelo")
	for i in 22:
		var z := azar.randf_range(41, 109)
		_p(
			Vector3(50 + azar.randf_range(-1.8, 1.8), -.052, z),
			Vector3(azar.randf_range(.4, 1.3), .01, azar.randf_range(.4, 1.6)),
			BARRO,
			Basis(Vector3.UP, azar.randf()),
			"suelo"
		)
	# Cunetas con agua: tiras oscuras a los costados de las calles.
	for x in [46.2, 53.8]:
		_p(Vector3(x, -.085, 60), Vector3(.9, .04, 150), "#1c2328", Basis.IDENTITY, "suelo")
	for z in [51.6, 58.4, 96.6, 103.4]:
		_p(Vector3(73, -.085, z), Vector3(42, .04, .9), "#1c2328", Basis.IDENTITY, "suelo")
	# Huellas de la camioneta: dos surcos que entran al pueblo y vuelven.
	for lado in [-1, 1]:
		for k in 26:
			var z := 18.0 + k * 1.1
			_p(
				Vector3(50.6 + lado * .82 + sin(k * .4) * .12, -.07, z),
				Vector3(.24, .01, 1.16),
				"#2d271e",
				Basis(Vector3.UP, .05 * sin(k * .7)),
				"suelo"
			)
			if lado > 0 and k % 3 == 0:
				_p(
					Vector3(51.42 + sin(k * .4) * .12, -.066, z),
					Vector3(.26, .01, .18),
					"#1e1a14",
					Basis.IDENTITY,
					"suelo"
				)
	# Senda de la tranquera a los ranchos de la estancia.
	_p(Vector3(-21.4, -.094, -36.5), Vector3(2.6, .04, 10), TIERRA, Basis(Vector3.UP, .18), "suelo")


func _ruta() -> void:
	# Mojones blancos cada cincuenta metros sobre la banquina norte.
	for x in range(-90, 150, 50):
		if absf(x) < 45:
			continue
		_p(Vector3(x, .35, -28.6), Vector3(.18, .8, .12), "#cfcac0")
		_p(Vector3(x, .6, -28.6), Vector3(.185, .12, .125), "#9b2a20")
	# La ruta visual sigue después del límite físico. Todo va en el lote del
	# suelo, sin luces, sombras, cuerpos ni lógica por poste o por línea.
	for lado in [-1, 1]:
		var borde := -110.0 if lado < 0 else 160.0
		var centro: float = borde + lado * 70.0
		_p(Vector3(centro, -.082, -23), Vector3(140, .101, 8.8), "#43464a", Basis.IDENTITY, "suelo")
		_p(Vector3(centro, -.19, -23), Vector3(140, .18, 96), PASTIZAL, Basis.IDENTITY, "suelo")
		for z in [-19.67, -26.33]:
			_p(Vector3(centro, -.024, z), Vector3(140, .007, .111), "#cfcbc0", Basis.IDENTITY, "suelo")
		# Continuar el ritmo de la línea discontinua y el tendido eléctrico.
		for k in 15:
			var x: float = (112 + 8 * k) * -1 if lado < 0 else 168 + 8 * k
			_p(Vector3(x, -.024, -23), Vector3(3.44, .007, .15), "#c9bf7c", Basis.IDENTITY, "suelo")
		for k in range(1, 7):
			var x: float = (-96 if lado < 0 else 144) + lado * k * 16
			_p(Vector3(x, 3.4, -30), Vector3(.17, 6.9, .17), "#594939", Basis.IDENTITY, "suelo")
			_p(Vector3(x, 6.6, -30), Vector3(.12, .1, 2.3), "#594939", Basis.IDENTITY, "suelo")
			_p(Vector3(x - lado * 8, 6.69, -30), Vector3(16, .025, .025), "#242321", Basis.IDENTITY, "suelo")
	_p(Vector3(50, -.095, 205), Vector3(6, .04, 140), TIERRA, Basis.IDENTITY, "suelo")
	_p(Vector3(50, -.20, 205), Vector3(120, .18, 140), PASTIZAL, Basis.IDENTITY, "suelo")
	# Surcos de ripio que continúan más allá del último alambrado.
	for x in [49.2, 50.8]:
		_p(Vector3(x, -.068, 199), Vector3(.42, .006, 152), "#977f63", Basis.IDENTITY, "suelo")
	for k in 6:
		_p(Vector3(55.2, 3.4, 140 + k * 28), Vector3(.17, 6.9, .17), "#594939", Basis.IDENTITY, "suelo")


func _distancia_salida(pos: Vector3) -> float:
	if pos.z >= -31.5 and pos.z <= -16.6:
		return minf(pos.x + 95.0, 150.0 - pos.x)
	if absf(pos.x - 50.0) <= 3.0:
		return 184.0 - pos.z
	return INF


## Sólo se reduce el avance hacia afuera. Doblar y volver conservan la velocidad.
func frenar_en_la_punta(pos: Vector3, v: Vector3) -> Vector3:
	v = Arroyo.frenar(pos, Tajamar.frenar(pos, v))
	var falta := _distancia_salida(pos)
	if falta < 6.0:
		var tope := maxf(.18, (falta - .25) * 1.05)
		if pos.z > 0:
			v.z = minf(v.z, tope)
		elif pos.x < 0:
			v.x = maxf(v.x, -tope)
		else:
			v.x = minf(v.x, tope)
	return v


func _postes() -> void:
	# El tendido de playa.gd va de -48 a 64. Se sigue hacia los dos lados con el mismo paso.
	var nuevos := [-96, -80, -64, 80, 96, 112, 128, 144]
	for x in nuevos:
		_poste(Vector3(x, 0, -30))
	for x in range(-96, 145, 16):
		_solido(Vector3(x, 1, -30), Vector3(.3, 2, .3))
	for x in [-96, -80, -64, 80, 96, 112, 128]:
		for z in [-31, -30, -29]:
			_cable(Vector3(x, 6.88, z), Vector3(x + 16, 6.88, z), 1.56)
	# Ramal de dos hilos por el camino de tierra hasta el pueblo, con el transformador en la esquina.
	var antes := Vector3(48, 6.6, -30)
	for z in [-12.0, 18.0, 52.0, 80.0, 112.0]:
		var p := Vector3(55.2, 0, z)
		_p(p + Vector3.UP * 3.4, Vector3(.17, 6.9, .17), "#594939")
		_p(p + Vector3.UP * 6.6, Vector3(1.3, .09, .09), "#554638")
		_solido(p + Vector3.UP, Vector3(.3, 2, .3))
		for d in [-.5, .5]:
			_p(p + Vector3(d, 6.7, 0), Vector3(.05, .12, .05), "#cfd5cf")
			_cable(antes + Vector3(d, 0, 0), p + Vector3(d, 6.7, 0), .9)
		antes = p + Vector3(0, 6.7, 0)
	_p(Vector3(55.6, 5.2, 52), Vector3(.55, .8, .5), "#6f7672")
	_t3(Vector3(55.2, 4.6, 52), Vector3(55.6, 4.6, 52), .1, "#4a4f4c")


func _poste(p: Vector3) -> void:
	_p(p + Vector3.UP * 3.5, Vector3(.18, 7.35, .18), "#594939")
	_p(p + Vector3.UP * 6.8, Vector3(.097, .12, 2.28), "#554638")
	for z in [-1, 0, 1]:
		_p(p + Vector3(0, 6.9, z), Vector3(.06, .12, .06), "#cfd5cf")


## Cable colgando entre dos puntos, en seis tramos con su panza.
func _cable(a: Vector3, b: Vector3, panza: float) -> void:
	var antes := a
	for i in range(1, 7):
		var f := i / 6.0
		var p := a.lerp(b, f) - Vector3.UP * panza * 4.0 * f * (1.0 - f) * .25
		_t3(antes, p, .025, "#181d23")
		antes = p


# --- Alambrados rurales ---


## Alambrado de quebracho de A a B. `estado` 0 es firme y 1 es caído del todo.
## Si `tope`, deja una pared invisible a lo largo.
func _alambrado(a: Vector2, b: Vector2, estado := .3, tope := true) -> void:
	var largo := a.distance_to(b)
	var tramos := maxi(1, int(round(largo / 5.5)))
	var dir := (b - a) / largo
	var lado := Vector3(-dir.y, 0, dir.x)
	var postes: Array[Vector3] = []
	var caidos: Array[bool] = []
	for i in tramos + 1:
		var q := a.lerp(b, float(i) / tramos)
		var caido := estado > .8 and i > 0 and i < tramos and azar.randf() < .7
		var torcido := azar.randf_range(-.16, .16) * (.3 + estado)
		var pie := Vector3(q.x, 0, q.y)
		var giro := Basis(Vector3(dir.x, 0, dir.y), torcido) * Basis(lado, azar.randf_range(-.05, .05))
		if caido:
			# Volteado sobre el pasto, con la base todavía clavada.
			var cuerpo := Basis(Vector3(dir.x, 0, dir.y), 1.45 * (1.0 if azar.randf() < .5 else -1.0))
			_p(pie + cuerpo * Vector3(0, .7, 0) + Vector3.UP * .05, Vector3(.12, 1.4, .12), QUEBRACHO, cuerpo)
			postes.append(pie + Vector3.UP * .15)
		else:
			var alto := 1.45 if i % 4 == 0 else 1.3
			_p(
				pie + giro * Vector3(0, alto * .5 - .1, 0),
				Vector3(.12 if i % 4 else .17, alto, .12 if i % 4 else .17),
				QUEBRACHO,
				giro
			)
			postes.append(pie + giro * Vector3(0, alto - .15, 0))
		caidos.append(caido)
		# Varillas entre poste y poste en los firmes.
		if i < tramos and estado < .5 and azar.randf() < .6:
			var v := Vector3(q.x, 0, q.y) + Vector3(dir.x, 0, dir.y) * largo / tramos * .5
			_p(v + Vector3.UP * .62, Vector3(.04, 1.15, .04), "#6b5a45", Basis(lado, azar.randf_range(-.1, .1)))
	for i in tramos:
		var p0: Vector3 = postes[i]
		var p1: Vector3 = postes[i + 1]
		var pie0 := Vector3(p0.x, 0, p0.z)
		var pie1 := Vector3(p1.x, 0, p1.z)
		for k in 4:
			if azar.randf() < .12 * (1.0 + estado * 2.0):
				continue
			var h := .32 + k * .3
			var y0 := minf(h, p0.y - .05) if not caidos[i] else .1 + k * .03
			var y1 := minf(h, p1.y - .05) if not caidos[i + 1] else .1 + k * .03
			var panza := .03 + estado * .35 * azar.randf()
			var m := pie0.lerp(pie1, .5) + Vector3.UP * ((y0 + y1) * .5 - panza)
			_t3(pie0 + Vector3.UP * y0, m, .012, ALAMBRE)
			_t3(m, pie1 + Vector3.UP * y1, .012, ALAMBRE)
	if tope:
		_muro(a, b)


func _alambrados() -> void:
	# Frente al campo de enfrente, con la tranquera de la estancia y un tramo volteado.
	_alambrado(Vector2(-95, -31.5), Vector2(-24, -31.5), .35)
	_tranquera(Vector3(-24, 0, -31.5), 0.0, 1.15)
	_alambrado(Vector2(-20, -31.5), Vector2(60, -31.5), .45)
	_alambrado(Vector2(60, -31.5), Vector2(72, -31.5), 1.0, false)
	_alambrado(Vector2(72, -31.5), Vector2(150, -31.5), .3)
	# Del lado del playón: el campo del oeste está cerrado; el del sudeste tiene un tramo caído.
	_alambrado(Vector2(-95, -16.6), Vector2(-18.3, -16.6), .25)
	_alambrado(Vector2(18.3, -16.6), Vector2(28, -16.6), .5)
	_alambrado(Vector2(28, -16.6), Vector2(34, -16.6), 1.0, false)
	_alambrado(Vector2(34, -16.6), Vector2(46.4, -16.6), .4)
	_alambrado(Vector2(63, -16.6), Vector2(130, -16.6), .35)
	# El perímetro.
	_alambrado(Vector2(-95, -75), Vector2(150, -75), .5)
	_alambrado(Vector2(-95, -75), Vector2(-95, -31.5), .4)
	_alambrado(Vector2(150, -75), Vector2(150, -31.5), .4)
	_alambrado(Vector2(130, -16.6), Vector2(130, 135), .45)
	_alambrado(Vector2(18.4, 10.1), Vector2(18.4, 135), .35)
	_alambrado(Vector2(18.4, 135), Vector2(47, 135), .4)
	_alambrado(Vector2(53, 135), Vector2(130, 135), .4)
	# Entre 47 y 53, la tranquera de Los Talas, cerrada: la laguna queda del otro lado (laguna.gd).
	# Último límite de física, detrás de la zona de frenado.
	_muro(Vector2(-95, -31.5), Vector2(-95, -16.6))
	_muro(Vector2(150, -31.5), Vector2(150, -16.6))
	_muro(Vector2(130, -16.6), Vector2(150, -16.6))


## Tranquera de caño: pivota sobre su poste izquierdo; `abre` en radianes.
func _tranquera(pie: Vector3, yaw: float, abre: float) -> void:
	var base := Basis(Vector3.UP, yaw)
	for d in [0.0, 4.0]:
		_p(pie + base * Vector3(d, .85, 0), Vector3(.24, 1.9, .24), QUEBRACHO)
	var hoja := Transform3D(base * Basis(Vector3.UP, abre), pie + base * Vector3(.15, 0, 0))
	for k in 5:
		_pt(hoja, Vector3(1.85, .3 + k * .26, 0), Vector3(3.7, .05, .05), "#8b8f86")
	_pt(hoja, Vector3(.05, .85, 0), Vector3(.07, 1.2, .07), "#8b8f86")
	_pt(hoja, Vector3(3.65, .85, 0), Vector3(.07, 1.2, .07), "#8b8f86")
	var a := hoja * Vector3(.1, .3, 0)
	var b := hoja * Vector3(3.6, 1.34, 0)
	_t3(a, b, .045, "#7c8078")
	if abre == 0.0:
		_p(pie + base * Vector3(3.85, 1.0, 0), Vector3(.1, .24, .1), "#45484a")


# --- La estancia de enfrente: las ventanas encendidas de playa.gd ya tienen rancho ---


## Las aberturas se arman sobre la pared local +Z. La radio descansa en el alféizar del frente.
func _abertura(t: Transform3D, p: Vector3, luz: bool, tono: String, postigos := true) -> void:
	var marco := "#45352a"
	if luz:
		_luz(t * p, Vector3(1.02, .83, .024), tono, t.basis)
		_manchon(t * (p + Vector3.BACK * .7), Vector2(4.2, 4.2), Color(.35, .25, .12))
	else:
		_pt(t, p, Vector3(1.02, .83, .024), VIDRIO)
	for d in [-1.0, 1.0]:
		_pt(t, p + Vector3(.53 * d, 0, .025), Vector3(.07, .95, .09), marco)
		_pt(t, p + Vector3(0, .44 * d, .025), Vector3(1.12, .07, .09), marco)
		if postigos:
			_pt(t, p + Vector3(.82 * d, 0, .018), Vector3(.47, .9, .039), "#405144")
			for y in [-.33, -.21, -.09, .03, .15, .27, .39]:
				_pt(t, p + Vector3(.82 * d, y, .05), Vector3(.41, .06, .026), "#576852", Basis(Vector3.RIGHT, -.34))
		if luz:
			_pt(t, p + Vector3(.4 * d, 0, .018), Vector3(.17, .82, .008), "#784131")
			_pt(t, p + Vector3(.31 * d, .19, .019), Vector3(.09, .4, .01), "#975442", Basis(Vector3.BACK, d * .22))
	_pt(t, p + Vector3(0, 0, .028), Vector3(.04, .85, .046), marco)
	_pt(t, p + Vector3(0, .13, .032), Vector3(1.02, .04, .04), marco)
	_pt(t, p + Vector3(0, -.5, .054), Vector3(1.25, .07, .19), "#a19985")


func _puerta(t: Transform3D, p: Vector3, color: String) -> void:
	_pt(t, p, Vector3(.91, 2, .04), color)
	for d in [-.485, .485]:
		_pt(t, p + Vector3(d, .03, .04), Vector3(.075, 2.06, .085), "#544435")
	_pt(t, p + Vector3(0, 1.05, .04), Vector3(1.05, .095, .085), "#544435")
	for d in [-.19, .19]:
		for y in [-.42, .49]:
			_pt(t, p + Vector3(d, y, .032), Vector3(.31, .71, .03), "#584436")
			_pt(t, p + Vector3(d, y, .055), Vector3(.255, .66, .02), color)
	_pt(t, p + Vector3(.39, 0, .043), Vector3(.045, .15, .035), "#ac9571")
	_pt(t, p + Vector3(.34, .04, .09), Vector3(.14, .033, .048), "#b19160")
	_pt(t, p + Vector3(0, -.985, .3), Vector3(1.2, .09, .6), "#8a857b")
	_pt(t, p + Vector3(.04, -.93, .3), Vector3(.68, .02, .38), "#4c3320", Basis(Vector3.UP, .06))


## Detalles que se leen desde la ruta. Alternan el tanque y la antena para romper la silueta.
func _azotea(t: Transform3D, ancho: float, alto: float, variante: int) -> void:
	var p := Vector3(ancho * .28, alto, -.5)
	if variante == 0:
		_pt(t, p + Vector3.DOWN * .15, Vector3(1.29, .38, 1.29), "#595953")
		var tanque: MeshInstance3D = g.cyl(self, t * (p + Vector3.UP * .63), .61, 1.2, "#757976", 10)
		tanque.visibility_range_end = 75
		for y in [.15, 1.24]:
			var aro: MeshInstance3D = g.cyl(self, t * (p + Vector3.UP * y), .65, .08, "#4d5050", 10)
			aro.visibility_range_end = 75
		_pt(t, p + Vector3(.69, .34, 0), Vector3(.047, .95, .047), ALAMBRE)
		_pt(t, p + Vector3(.55, .78, 0), Vector3(.34, .05, .05), ALAMBRE)
	elif variante == 1:
		_pt(t, p + Vector3.UP * 1.33, Vector3(.045, 3.0, .045), ALAMBRE)
		_pt(t, p + Vector3.UP * 2.7, Vector3(1.25, .032, .032), ALAMBRE)
		for i in 5:
			_pt(t, p + Vector3(-.54 + .27 * i, 2.7, 0), Vector3(.021, .022, 1.3 - .18 * i), "#a1a5a1")
		for d in [-1, 1]:
			_t3(t * (p + Vector3.UP * 1.5), t * (p + Vector3(1.5 * d, -.18, 0)), .012, ALAMBRE)
	else:
		_pt(t, p + Vector3.UP * .4, Vector3(.49, 1.25, .52), "#98593b")
		_pt(t, p + Vector3.UP * 1.04, Vector3(.6, .08, .62), "#afa08a")
		_pt(t, p + Vector3.UP * 1.15, Vector3(.42, .18, .45), "#2e2827")
		_pt(t, p + Vector3.UP * 1.29, Vector3(.62, .1, .65), "#89735c")


## Los detalles chicos comparten los lotes y el material de la pared.
func _revoque(t: Transform3D, ancho: float, z: float, variante: int):
	var semilla := RandomNumberGenerator.new()
	semilla.seed = hash(t.origin)
	# Juntas húmedas del zócalo y salitre a ambos lados de la bajada.
	var borde := ancho * .5
	for k in 18:
		var x := semilla.randf_range(-borde + .14, borde - .14)
		if absf(x + ancho * .3) < .65:
			continue
		var h := semilla.randf_range(.03, .165)
		_pt(
			t,
			Vector3(x, .60 + h * .5, z + .005),
			Vector3(semilla.randf_range(.055, .255), h, .012),
			"#6a6354" if k % 3 else "#918772"
		)
	for k in 6:
		var h := semilla.randf_range(.14, .76)
		_pt(
			t,
			Vector3(borde - .39 + k * .061, 2.53 - h * .5, z + .005),
			Vector3(.057, h, .012),
			"#514d40" if k % 2 else "#696654"
		)
	# Buzón con el sobre del gas mal metido, o una descascaradura con ladrillo a la vista.
	if variante == 0:
		for fila in 3:
			for k in 3 - fila:
				var x := borde - 1.26 + k * .25 + fila * .12
				_pt(
					t,
					Vector3(x, .698 + fila * .108, z + .014),
					Vector3(.235, .092, .012),
					"#9c5a3f" if fila % 2 else "#75482e"
				)
	else:
		var p := Vector3(-ancho * .3 + .86, 1.35, z + .06)
		_pt(t, p, Vector3(.38, .32, .135), "#7e3a2e" if variante == 1 else "#2e4c41")
		_pt(t, p + Vector3(0, .157, .02), Vector3(.405, .038, .19), "#49382e", Basis(Vector3.RIGHT, .18))
		_pt(t, p + Vector3(0, .068, .07), Vector3(.31, .034, .014), "#2c241e")
		_pt(t, p + Vector3(-.028, .023, .089), Vector3(.19, .1, .008), "#beb99b", Basis(Vector3.RIGHT, -.31))
		_pt(t, p + Vector3(.098, -.097, .071), Vector3(.048, .05, .016), "#a1a092")


func _fachada(t: Transform3D, ancho: float, fondo: float, alto: float, variante: int) -> void:
	var z := fondo * .5
	_revoque(t, ancho, z, variante)
	# Canaleta de chapa y bajada con codos, soporte de la acometida y medidor embutido.
	_pt(t, Vector3(0, alto - .16, z + .26), Vector3(ancho + .48, .12, .11), "#535a5b")
	var x := ancho * .5 - .16
	_pt(t, Vector3(x, (alto - .33) * .5, z + .09), Vector3(.085, alto - .33, .085), "#707d79")
	_t3(t * Vector3(x, alto - .33, z + .09), t * Vector3(x, alto - .16, z + .28), .083, "#707d79")
	for y in [.43, 1.98]:
		_pt(t, Vector3(x, y, z + .1), Vector3(.14, .04, .11), "#464943")
	_pt(t, Vector3(-x, 1.4, z + .05), Vector3(.27, .4, .11), "#737772")
	_pt(t, Vector3(-x, 1.47, z + .113), Vector3(.18, .13, .02), "#1d2b32")
	_pt(t, Vector3(-x, 2.2, z + .06), Vector3(.04, 1.3, .04), ALAMBRE)
	# La galería ocupa sólo la entrada, con una lámpara bajo el alero.
	var eje := -ancho * .3
	_pt(t, Vector3(eje, 2.32, z + .55), Vector3(2, .09, 1.22), "#655343", Basis(Vector3.RIGHT, .13))
	for d in [-.79, .79]:
		_t3(t * Vector3(eje + d, 1.91, z), t * Vector3(eje + d, 2.23, z + .85), .052, "#3e3229")
	_pt(t, Vector3(eje, 2.23, z + .62), Vector3(.31, .055, .26), "#3b3832")
	if variante != 1:
		_luz(t * Vector3(eje, 2.178, z + .62), Vector3(.15, .08, .15), "#f2cf88", t.basis)
		_manchon(t * Vector3(eje, 0, z + 1.0), Vector2(4.3, 4.3), Color(.48, .3, .14))
	# Lateral con una abertura enrejada, friso, cimiento y ladrillos de revoque caído.
	for d in [-1, 1]:
		var lat := t * Transform3D(Basis(Vector3.UP, d * PI * .5), Vector3(d * ancho * .5, 0, 0))
		_pt(lat, Vector3(0, .26, .015), Vector3(fondo, .52, .03), "#514a42")
		_abertura(lat, Vector3(.2, 1.45, .025), false, "", false)
		for k in range(-2, 3):
			_pt(lat, Vector3(.2 + k * .2, 1.46, .105), Vector3(.026, 1.05, .026), "#2b302d")
		for k in 8:
			_pt(
				lat,
				Vector3(-1.7 + k % 3 * .28 + .125 * (k % 2), .58 + floorf(k / 3.0) * .12, .012),
				Vector3(.255, .105, .02),
				"#8d5035" if k % 2 else "#79472e"
			)
	_pt(t, Vector3(0, .26, -z - .01), Vector3(ancho, .52, .02), "#514a42")
	var atras := t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -z))
	_abertura(atras, Vector3(-ancho * .2, 1.45, .03), false, "", false)
	_pt(atras, Vector3(ancho * .27, 1.15, .05), Vector3(.85, 1.8, .1), "#514635")
	_pt(atras, Vector3(ancho * .27, .12, .26), Vector3(1.11, .24, .52), "#756b59")


## Corredor de la estancia. Las ventanitas luminosas ya existen en playa.gd.
func _galeria(c: Vector3, ancho: float, ventanas: Array) -> void:
	var t := Transform3D(Basis.IDENTITY, c)
	_puerta(t, Vector3(-ancho * .32, 1.0, 2.92), "#443724")
	_azotea(t, ancho, 2.69, 1 if c.x > 0 else 2)
	_pt(t, Vector3(0, 2.52, 3.77), Vector3(ancho + .62, .095, 2.15), "#715542", Basis(Vector3.RIGHT, .12))
	_pt(t, Vector3(0, 2.31, 4.69), Vector3(ancho + .52, .14, .14), "#503822")
	_pt(t, Vector3(0, -.026, 3.86), Vector3(ancho + .2, .052, 2.0), "#796957")
	for x in [-ancho * .48, 0, ancho * .48]:
		_pt(t, Vector3(x, 1.16, 4.64), Vector3(.13, 2.32, .13), QUEBRACHO)
		_pt(t, Vector3(x, .19, 4.64), Vector3(.27, .38, .27), "#8a7e68")
		_solido(t * Vector3(x, 1, 4.64), Vector3(.17, 2, .17))
		for d in [-1, 1]:
			_t3(t * Vector3(x, 1.82, 4.64), t * Vector3(x + d * .47, 2.34, 4.64), .066, QUEBRACHO)
	for x in ventanas:
		var p := Vector3(x, 1.79, -40.885)
		for d in [-1, 1]:
			_p(p + Vector3(.214 * d, 0, -.021), Vector3(.048, .397, .041), "#3e3226")
			_p(p + Vector3(0, .17 * d, -.021), Vector3(.477, .057, .041), "#3e3226")
		_p(p, Vector3(.027, .29, .03), "#322a20")
		for d in [-.34, .34]:
			_p(p + Vector3(d, 0, -.025), Vector3(.15, .4, .028), "#486055")
		_p(p + Vector3(0, -.22, .03), Vector3(.61, .055, .23), "#ab967e")
	_manchon(c + Vector3(0, 0, 3.68), Vector2(6, 4), Color(.38, .23, .11))


func _estancia() -> void:
	for datos in [[-16.35, 6.6], [21.64, 5.4]]:
		var x: float = datos[0]
		var ancho: float = datos[1]
		var c := Vector3(x, 0, -44)
		_p(c + Vector3(0, 1.25, 0), Vector3(ancho, 2.5, 5.8), "#867862")
		_p(c + Vector3(0, .25, 2.91), Vector3(ancho, .5, .02), "#5d5243")
		_p(c + Vector3(0, 2.64, .1), Vector3(ancho + .6, .08, 6.6), CHAPA, Basis(Vector3.RIGHT, .06))
		_galeria(c, ancho, [-17.3, -15.4] if x < 0 else [21.0, 22.28])
		_solido(c + Vector3(0, 1.25, 0), Vector3(ancho, 2.5, 5.8))
	# Un tanque de agua sobre caballete y un sulky viejo al costado del rancho grande.
	_p(Vector3(-11.5, 2.8, -46), Vector3(1.2, 1.0, 1.2), "#8e918a")
	for d in [Vector3(-.5, 0, -.5), Vector3(.5, 0, -.5), Vector3(-.5, 0, .5), Vector3(.5, 0, .5)]:
		_t3(Vector3(-11.5, 0, -46) + d * 1.6, Vector3(-11.5, 2.3, -46) + d, .08, "#5b4a3a")
	_solido(Vector3(-11.5, 1, -46), Vector3(1.6, 2, 1.6))


# --- El campo de enfrente: árbol seco, molino, tanque, cascarón, colillas y carteles grandes ---


func _campo() -> void:
	_arbol_seco(Vector3(38, 0, -52))
	_molino(Vector3(100, 0, -56))
	_tanque(Vector3(108.5, 0, -61))
	_cascaron(Transform3D(Basis(Vector3.UP, .7), Vector3(-56, 0, -47)), true)
	_colillas(Vector3(-3, 0, -34.2))
	_cartelon(Vector3(28, 0, -36), 0.0, "cola_coca_ruta")
	_cartelon(Vector3(-62, 0, -36.5), 0.0, "semillas_ruta")
	# Los álamos de playa.gd que quedaron adentro de lo caminable tienen tronco sólido.
	for copa in get_tree().get_nodes_in_group("copas"):
		var p: Vector3 = copa.global_position
		if dentro(p):
			_solido(Vector3(p.x, 1, p.z), Vector3(.4, 2, .4))


func _arbol_seco(pie: Vector3) -> void:
	_rama(pie, Vector3(.15, 1, .05).normalized(), 4.2, .42, 0)
	_solido(pie + Vector3.UP, Vector3(.6, 2, .6))


func _rama(desde: Vector3, dir: Vector3, largo: float, grueso: float, nivel: int) -> void:
	var hasta := desde + dir * largo
	_t3(desde, hasta, grueso, "#3b342e" if nivel < 2 else "#4a423a")
	if nivel >= 3:
		return
	for i in 3 if nivel == 0 else 2:
		var giro := Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3.RIGHT, azar.randf_range(.45, .9))
		var nuevo := (giro * dir).normalized()
		nuevo.y = absf(nuevo.y) * .8 + .15
		_rama(
			desde.lerp(hasta, azar.randf_range(.55, 1.0)),
			nuevo.normalized(),
			largo * azar.randf_range(.45, .65),
			grueso * .55,
			nivel + 1
		)


func _molino(pie: Vector3) -> void:
	# Torre de cuatro patas que se cierran arriba, plataforma, rueda de chapa y veleta.
	var alto := 9.0
	for d in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1)]:
		_t3(pie + d * 1.3, pie + d * .3 + Vector3.UP * alto, .1, "#5f625e")
		_solido(pie + d * 1.25 + Vector3.UP, Vector3(.25, 2, .25))
	for h in [2.5, 5.0, 7.5]:
		var r := lerpf(1.3, .3, h / alto)
		for e in [
			[Vector3(-1, 0, -1), Vector3(1, 0, -1)],
			[Vector3(1, 0, -1), Vector3(1, 0, 1)],
			[Vector3(1, 0, 1), Vector3(-1, 0, 1)],
			[Vector3(-1, 0, 1), Vector3(-1, 0, -1)]
		]:
			_t3(pie + e[0] * r + Vector3.UP * h, pie + e[1] * r + Vector3.UP * h, .05, "#5f625e")
	_p(pie + Vector3.UP * (alto + .1), Vector3(1.0, .12, 1.0), "#5f625e")
	add_child(_rueda)
	_rueda.position = pie + Vector3(0, alto + .9, -.6)
	_padres["rueda"] = _rueda
	for i in 18:
		var b := Basis(Vector3.BACK, TAU * i / 18.0)
		_p(b * Vector3(0, 1.15, 0), Vector3(.32, 1.5, .02), "#7d817b", b * Basis(Vector3.UP, .35), "rueda")
	_p(Vector3.ZERO, Vector3(.3, .3, .25), "#4a4d4a", Basis.IDENTITY, "rueda")
	_p(pie + Vector3(0, alto + .9, 1.2), Vector3(.08, .08, 2.4), "#5f625e")
	_p(pie + Vector3(0, alto + 1.1, 2.5), Vector3(.03, 1.0, 1.2), "#8a8d86")
	_t3(pie + Vector3(0, alto, 0), pie + Vector3(0, .5, 0), .04, "#5f625e")
	_letrero("molino_sosa", Vector3(pie.x + .018, alto + 1.1, pie.z + 2.5), PI / 2)


func _tanque(c: Vector3) -> void:
	# Tanque australiano: aro de chapa, agua oscura y un bebedero de cemento.
	var r := 4.5
	for i in 28:
		var a := TAU * i / 28.0
		var b := Basis(Vector3.UP, -a)
		_p(c + Vector3(cos(a) * r, .7, sin(a) * r), Vector3(.12, 1.4, 1.03), "#6f736e", b)
	var agua: MeshInstance3D = g.cyl(self, c + Vector3(0, 1.15, 0), r - .05, .04, "#162227", 24)
	agua.visibility_range_end = RANGO
	_p(c + Vector3(-r - 1.6, .3, 0), Vector3(2.6, .6, .8), "#8d8b83")
	var col := CollisionShape3D.new()
	var forma := CylinderShape3D.new()
	forma.radius = r + .15
	forma.height = 3
	col.shape = forma
	col.position = c + Vector3.UP * 1.5
	_cuerpo.add_child(col)
	# La pelota, contra el borde que da al bebedero.
	_p(c + Vector3(-r + 1.3, 1.19, .3), Vector3(.1, .1, .1), "#d8d66a", Basis(Vector3.UP, .5))
	g.action(self, c + Vector3(-r + .05, 1.1, .3), Vector3(1.2, .9, 1.6), "af_pelota", TEXTOS.af_pelota[0])


## Carrocería sin ruedas sobre ladrillos. Con `pickup`, la caja de atrás abierta.
func _cascaron(t: Transform3D, pickup: bool) -> void:
	var o := OXIDO
	_pt(t, Vector3(0, .72, 0), Vector3(1.75, .55, 4.5), o)
	# Cabina hueca: techo, parantes y el asiento de atrás. Los vidrios ya no están.
	var largo := 1.6 if pickup else 2.1
	var centro := -.3 if pickup else 0.0
	_pt(t, Vector3(0, 1.5, centro), Vector3(1.6, .06, largo), "#5b3220")
	_pt(t, Vector3(0, 1.04, centro + largo * .3), Vector3(1.5, .16, .6), "#2e2620")
	for d in [-1, 1]:
		for z in [-largo * .5, largo * .5]:
			_pt(t, Vector3(.76 * d, 1.24, centro + z), Vector3(.07, .5, .07), "#5b3220")
		for z in [-1.4, 1.4]:
			_pt(t, Vector3(.6 * d, .25, z), Vector3(.25, .5, .25), "#6d3b2b")
	if pickup:
		_pt(t, Vector3(0, 1.02, 1.5), Vector3(1.7, .05, 1.5), "#4b2a1c")
	# Sólida hasta la cintura: por arriba se mira adentro sin que la carrocería tape la mira.
	_solido(t * Vector3(0, .5, 0), Vector3(1.8, 1.0, 4.5), t.basis.get_euler().y)


func _colillas(c: Vector3) -> void:
	# Una chapa apoyada en dos postes, el pasto aplastado y el puchero de colillas.
	_t3(c + Vector3(-1, 0, -.6), c + Vector3(-1, 1.3, -.6), .08, QUEBRACHO)
	_t3(c + Vector3(1, 0, -.6), c + Vector3(1, 1.3, -.6), .08, QUEBRACHO)
	_p(c + Vector3(0, 1.0, 0), Vector3(2.4, .03, 1.5), "#6d6e66", Basis(Vector3.RIGHT, -.45))
	_p(c + Vector3(0, -.07, .1), Vector3(2.0, .02, 1.8), "#4d5032", Basis(Vector3.UP, .3))
	_evitar.append(Rect2(c.x - 1.6, c.z - 1.4, 3.2, 2.8))
	for i in 14:
		var p := c + Vector3(azar.randf_range(-.6, .6), -.045, azar.randf_range(.2, .9))
		_p(p, Vector3(.055, .014, .014), "#d8d1bd" if i % 3 else "#c07a3a", Basis(Vector3.UP, azar.randf() * TAU))
	_p(c + Vector3(.4, -.03, .5), Vector3(.09, .024, .055), "#1d3f8a", Basis(Vector3.UP, .6))
	_solido(c + Vector3(0, .9, -.55), Vector3(2.4, 1.8, .3))
	g.action(self, c + Vector3(0, .35, .4), Vector3(2.0, .8, 1.4), "af_colillas", TEXTOS.af_colillas[0])


## Cartelón de caja de luz sobre dos patas, mirando a la ruta. Hace años que nadie le cambia los tubos.
func _cartelon(pie: Vector3, yaw: float, id: String) -> void:
	var t := Transform3D(Basis(Vector3.UP, yaw), pie)
	var tam: Vector2 = g.tam_cartel(id)
	for d in [-2.2, 2.2]:
		_pt(t, Vector3(d, 2.3, -.3), Vector3(.2, 4.6, .2), "#4c4f4d")
		_solido(t * Vector3(d, 1, -.3), Vector3(.3, 2, .3))
	# La caja: chapa de atrás, cantos y una pasarela con baranda para cambiar los tubos.
	_pt(t, Vector3(0, 4.6, -.2), Vector3(tam.x + .2, tam.y + .2, .36), "#3e3a35")
	_pt(t, Vector3(0, 3.0, .12), Vector3(tam.x + .3, .06, .5), "#4c4f4d")
	for k in 7:
		_pt(t, Vector3(-3.0 + k, 3.35, .34), Vector3(.03, .7, .03), "#4c4f4d")
	_pt(t, Vector3(0, 3.68, .34), Vector3(tam.x + .3, .03, .03), "#4c4f4d")
	_letrero(id, t * Vector3(0, 4.6, .0), yaw)
	# Las manchas de óxido ahora vienen pintadas, pero el azar se consume igual que antes: así el pasto,
	# la basura y los baches no cambian de lugar.
	for i in 36:
		azar.randf()


# --- Carteles de ruta y del campo ---


## Cartel `id` en uno o dos caños, con el borde de abajo a `alto` metros, mirando hacia `yaw`.
## Con `marco`, bastidor de chapa plegada; sin él, una contrachapa lisa que tapa el revés de la placa,
## un poco más chica para que no asome por las esquinas romas (o el disco de velocidad).
func _cartel(
	id: String, pie: Vector3, yaw: float, alto: float, postes := 2, marco := "", color_poste := "#7c7a72"
) -> MeshInstance3D:
	var tam: Vector2 = g.tam_cartel(id)
	var giro := Basis(Vector3.UP, yaw)
	var centro := pie + Vector3.UP * (alto + tam.y * .5)
	var xs := [0.0] if postes == 1 else [-tam.x * .34, tam.x * .34]
	var redondo := id.begins_with("velocidad")
	_montaje(
		func(n: Node3D):
			for x in xs:
				g.poste(
					n,
					pie + giro * Vector3(x, 0, -.08),
					alto + tam.y - .05,
					.04,
					color_poste,
					[alto + .12, alto + tam.y - .15]
				)
			if marco != "":
				g.bastidor(n, centro, tam, yaw, marco, .025, .035)
			else:
				var lado := tam * (.68 if redondo else 1.0) - Vector2(.06, .06)
				g.box(
					n, centro + giro * Vector3(0, 0, -.012), Vector3(lado.x, lado.y, .016), "#8d9190", false, 0.0, yaw
				)
	)
	for x in xs:
		_solido(pie + giro * Vector3(x, 1, -.08), Vector3(.25, 2, .25))
	return _letrero(id, centro, yaw)


func _carteles() -> void:
	_cartel("velocidad_80", Vector3(-40, 0, -17.6), -PI / 2, 1.89, 1)
	_cartel("velocidad_60", Vector3(118, 0, -28.6), PI / 2, 1.89, 1)
	_cartel("destinos", Vector3(-70, 0, -28.8), PI / 2, 1.7)
	_cartel("paraje_tala", Vector3(44.2, 0, -17.7), PI, 1.4)
	g.action(self, Vector3(44.2, 2.0, -17.7), Vector3(2.2, 1.1, .4), "af_pueblo", TEXTOS.af_pueblo[0])
	# Cartel pintado a mano a la entrada del pueblo.
	_cartel("bienvenidos_tala", Vector3(46.0, 0, -4), PI / 2, 1.0, 2, "#4b3a2a", QUEBRACHO)
	_cartel("fin_asfalto", Vector3(53.9, 0, 111), PI, 1.3, 1)
	g.action(self, Vector3(53.9, 1.7, 111), Vector3(1.6, .7, .4), "af_asfalto", TEXTOS.af_asfalto[0])
	_cartel("se_vende_campo", Vector3(24.5, 0, -17.1), PI, .8, 2, "#4a4038", QUEBRACHO)
	g.action(self, Vector3(24.5, 1.5, -17.1), Vector3(2.0, 1.2, .4), "af_campo", TEXTOS.af_campo[0])
	_cartel("loteo_tala", Vector3(40, 0, -15.8), PI, 1.5, 2, "#3f4446")
	g.action(self, Vector3(40, 2.2, -15.8), Vector3(2.6, 1.4, .4), "af_lotes", TEXTOS.af_lotes[0])
	# El basural al pie del cartel que lo prohíbe.
	_cartel("prohibido_basura", Vector3(68, 0, -15.2), PI, 1.2)
	g.action(self, Vector3(68, 1.8, -15.2), Vector3(1.9, 1.0, .4), "af_basura", TEXTOS.af_basura[0])
	for i in 9:
		_p(
			Vector3(68 + azar.randf_range(-2.2, 2.2), .12, -14.2 + azar.randf_range(-.6, .9)),
			Vector3(.55, .32, .45),
			"#17191b" if i % 2 else "#2b3a2c",
			Basis(Vector3.UP, azar.randf() * TAU)
		)
	_p(Vector3(66.4, .25, -13.8), Vector3(.62, .5, .5), "#2a2724", Basis(Vector3.UP, .4))
	_p(Vector3(66.36, .28, -13.52), Vector3(.44, .34, .02), "#1b2a2e", Basis(Vector3.UP, .4))
	for p in [Vector3(69.4, .12, -13.6), Vector3(69.9, .36, -13.7)]:
		var cubierta: MeshInstance3D = g.cyl(self, p, .33, .22, "#181a1d", 10)
		cubierta.rotation.x = .1
		cubierta.visibility_range_end = 60.0


# --- La garita del colectivo, del otro lado del alambrado sobre la ruta ---


func _garita() -> void:
	var t := Transform3D(Basis(Vector3.UP, PI), Vector3(59, 0, -15.1))
	# Abierta hacia la ruta (-Z del mundo). Ladrillo revocado, techo de losa y un banco de cemento.
	_pt(t, Vector3(0, 1.2, -.8), Vector3(3.2, 2.4, .16), "#9a9283")
	for d in [-1.55, 1.55]:
		_pt(t, Vector3(d, 1.2, 0), Vector3(.16, 2.4, 1.7), "#9a9283")
	_pt(t, Vector3(0, 2.48, .1), Vector3(3.6, .16, 2.1), "#7f7a70")
	_pt(t, Vector3(0, .42, -.52), Vector3(2.8, .08, .42), "#8d887d")
	for d in [-1.1, 1.1]:
		_pt(t, Vector3(d, .2, -.52), Vector3(.15, .4, .36), "#8d887d")
	_solido(t * Vector3(0, 1.2, -.8), Vector3(3.2, 2.4, .16))
	for d in [-1.55, 1.55]:
		_solido(t * Vector3(d, 1.2, 0), Vector3(.16, 2.4, 1.7))
	# Pintadas en la pared del fondo, del lado de adentro.
	var adentro := PI
	var fondo := t * Vector3(0, 0, -.71)
	_letrero("pintada_aguante", fondo + Vector3(.6, 1.85, -.002), adentro)
	_letrero("pintada_sergio", fondo + Vector3(-.1, 1.45, -.004), adentro)
	_letrero("pintada_pareja", fondo + Vector3(.85, 1.2, -.003), adentro)
	_letrero("pintada_la_t", fondo + Vector3(-.5, .95, -.002), adentro)
	g.action(self, fondo + Vector3(0, 1.45, -.15), Vector3(2.4, 1.2, .3), "af_pintadas", TEXTOS.af_pintadas[0])
	# Horario de la empresa, pegado con cinta.
	_letrero("horario_veloz", t * Vector3(1.0, 1.55, -.703), adentro)
	# El walkman y el diario sobre el banco.
	var banco := t * Vector3(0, .47, -.52)
	_p(banco + Vector3(-.7, .018, 0), Vector3(.08, .03, .115), "#2a2d33", Basis(Vector3.UP, .3))
	_p(banco + Vector3(-.82, .01, .06), Vector3(.15, .012, .02), "#111214", Basis(Vector3.UP, 1.2))
	g.action(self, banco + Vector3(-.72, .1, 0), Vector3(.5, .35, .45), "af_walkman", TEXTOS.af_walkman[0])
	_p(banco + Vector3(.6, .012, 0), Vector3(.42, .02, .3), "#cfc7b0", Basis(Vector3.UP, -.2))
	_p(banco + Vector3(.6, .024, 0), Vector3(.3, .004, .05), "#2f2c28", Basis(Vector3.UP, -.2))
	g.action(self, banco + Vector3(.6, .1, 0), Vector3(.6, .35, .45), "af_diario", TEXTOS.af_diario[0])


# --- Paraje El Tala ---


## Casita baja de material. El frente mira a +Z local. `luces` prende la ventana del frente.
func _casa(
	c: Vector3,
	yaw: float,
	ancho: float,
	fondo: float,
	color: String,
	luces: bool,
	tejas := false,
	con_ventana := true,
	abierta := false
) -> Transform3D:
	var t := Transform3D(Basis(Vector3.UP, yaw), c)
	var alto := 2.7
	if abierta:
		preload("res://casa_lito.gd").new().armar(self)
	elif con_ventana:
		_pt(t, Vector3(0, alto * .5, 0), Vector3(ancho, alto, fondo), color)
		_pt(t, Vector3(0, .3, fondo * .5 + .01), Vector3(ancho + .02, .6, .02), "#4f4a42")
		_solido(t * Vector3(0, 1.4, 0), Vector3(ancho, 2.8, fondo), yaw)
	else:
		_kiosco(t)
	if tejas:
		for d in [-1, 1]:
			_pt(
				t,
				Vector3(0, alto + .615, d * fondo * .26),
				Vector3(ancho + .5, .1, fondo * .6),
				"#6a3426",
				Basis(Vector3.RIGHT, .4 * d)
			)
			# El hastial continúa la pared de cada extremo. Su borde inferior
			# queda dentro del muro de 16 cm, nunca del lado del comedor.
			var corte := Basis.IDENTITY
			corte.z.y = -tan(.4) * d
			var medio := fondo * .5
			var altura := tan(.4) * medio
			for lado in [-1, 1]:
				_pt(
					t,
					Vector3(lado * (ancho * .5 - .075), alto - .01, d * medio * .5),
					Vector3(.13, altura + .06, medio),
					color,
					corte
				)
		_pt(t, Vector3(0, alto + 1.29, 0), Vector3(ancho + .58, .115, .19), "#894531")
	else:
		_pt(t, Vector3(0, alto + .08, .1), Vector3(ancho + .5, .08, fondo + .5), CHAPA, Basis(Vector3.RIGHT, .05))
	# Puerta, ventana con postigos y un umbral.
	var puerta := -ancho * .3
	if not abierta:
		_puerta(t, Vector3(puerta, 1.0, fondo * .5 + .02), "#3a2b20")
	var variante := int(c.x + c.z * 2) % 3
	_azotea(t, ancho, alto + (1.05 if tejas else .1), variante)
	if con_ventana and ancho < 10:
		_fachada(t, ancho, fondo, alto, variante)
		_manchon(t * Vector3(0, 0, fondo * .5 + 1), Vector2(8, 8), Color(.11, .15, .18))
	# La puerta no se abre, pero se golpea (utileria.gd).
	if not abierta:
		_golpear(
			t, Vector3(puerta, 1.0, fondo * .5 + .15), Vector3(1.0, 2.0, .3), "ut_casa", Copy.t("utileria.casa.accion")
		)
	var ventana := Vector3(ancho * .18, 1.45, fondo * .5 + .025)
	if con_ventana:
		_abertura(t, ventana, luces, LUZ)
	return t


## Área de utilería girada como la fachada: lo que no se abre y Nico igual prueba.
func _golpear(t: Transform3D, pos: Vector3, tam: Vector3, id: String, prompt: String) -> void:
	var a: Area3D = g.action(self, t * pos, tam, id, prompt)
	a.basis = t.basis


func _pueblo() -> void:
	# Al oeste de la calle principal: el almacén, una casa con luz y la de la radio.
	_almacen()
	_evitar.append(Rect2(35, 70, 10, 10))
	hogar = preload("res://hogar.gd").new()
	hogar.montar(self)
	var radio := _casa(Vector3(42, 0, 89), PI / 2, 7, 6, "#6f776c", false, true, true, true)
	_radio(radio)
	# Malvones en latas de pintura. Se funden con la fachada.
	for maceta in [
		Vector3(45.27, 0, 73.17),
		Vector3(45.26, 0, 73.64),
		Vector3(45.28, 0, 86.3),
		Vector3(45.31, 0, 89.56),
		Vector3(98.68, 0, 74.54)
	]:
		_p(maceta + Vector3.UP * .121, Vector3(.277, .28, .277), "#9b684b")
		_p(maceta + Vector3.UP * .23, Vector3(.303, .051, .303), "#c0b39a")
		_p(maceta + Vector3.UP * .267, Vector3(.241, .024, .241), "#473627")
		for i in 5:
			var flor: Vector3 = maceta + Vector3(.158 * sin(i * 2.4), .61 - i * .031, .162 * cos(i * 2.4))
			_t3(maceta + Vector3.UP * .242, flor, .025, "#495533")
			_p(flor - Vector3.UP * .095, Vector3(.14, .042, .115), "#60703e", Basis(Vector3.RIGHT, .26 * i))
			_p(flor, Vector3(.079, .064, .071), "#b34b46" if i % 2 else "#b86460")
	# Al este: la del remís y, sobre la otra calle, más casas sueltas.
	var remis := _casa(Vector3(58.5, 0, 86), -PI / 2, 7, 6, "#8a7f6a", false)
	_remis(remis)
	_casa(Vector3(60, 0, 107), PI, 7, 6, "#6a7067", false, true)
	_casa(Vector3(102, 0, 72), -PI / 2, 7, 6, "#8b7a58", false)
	_casa(Vector3(88, 0, 90), PI / 2, 6, 6, "#766c5e", false)
	_casa(Vector3(70, 0, 47), 0.0, 7, 6, "#7d7463", true, true)
	_tele_armar(Vector3(98.958, 1.45, 73.26))
	_club()
	# Ligustrinas, un tapial y la canilla comunitaria.
	for datos in [
		[Vector3(45.6, .5, 70.5), Vector3(.7, 1.0, 4)],
		[Vector3(54.6, .55, 91.5), Vector3(.7, 1.1, 4.5)],
		[Vector3(65.5, .5, 103.7), Vector3(3.5, 1.0, .7)],
		[Vector3(98.4, .5, 77.5), Vector3(.7, 1.0, 3)]
	]:
		_ligustrina(datos[0], datos[1])
		_solido(datos[0], datos[1])
	_p(Vector3(45.5, .9, 82), Vector3(.25, 1.8, 5.5), "#8f887a")
	_solido(Vector3(45.5, .9, 82), Vector3(.25, 1.8, 5.5))
	_p(Vector3(54.4, .5, 60), Vector3(.1, 1.0, .1), "#5b6062")
	_p(Vector3(54.4, 1.0, 60.12), Vector3(.06, .06, .25), "#5b6062")
	# Faroles en dos esquinas. El de la esquina de la plaza está quemado.
	_farol(Vector3(53.3, 0, 57.8), true)
	_farol(Vector3(91.8, 0, 97.6), true, 1.0)
	_farol(Vector3(53.3, 0, 97.8), false)
	# El de las changas, otra copia, en el poste del farol.
	var hoja := QuadMesh.new()
	hoja.size = Vector2(.32, .42)
	var papel := MeshInstance3D.new()
	papel.mesh = hoja
	papel.material_override = j.local._papel("changas")
	papel.position = Vector3(53.3, 1.65, 57.69)
	papel.rotation = Vector3(0, PI, .04)
	papel.visibility_range_end = RANGO_LETRAS
	papel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(papel)
	# Frentes y patios que quedan libres de yuyos.
	for r in [
		Rect2(37.5, 57, 8.5, 10),
		Rect2(38.3, 70.6, 7.3, 8.4),
		Rect2(38.3, 85, 7.3, 8.0),
		Rect2(54.75, 82, 7.5, 8.5),
		Rect2(55.4, 102.5, 9, 8),
		Rect2(98.3, 67, 7, 9),
		Rect2(84, 86.5, 8, 7),
		Rect2(65, 43, 10, 8),
		Rect2(71, 103, 14, 10),
		Rect2(81, 66, 9, 8),
		Rect2(46, 58, 1.2, 8.6),
		Rect2(45.2, 86, 1.4, 6.6),
		Rect2(53, 81, 2, 5)
	]:
		_evitar.append(r)


## Conservar el paso original. Las puntas recortadas rompen la línea recta del seto.
func _ligustrina(centro: Vector3, tam: Vector3):
	var r := RandomNumberGenerator.new()
	r.seed = hash(centro)
	var giro := Basis(Vector3.UP, PI / 2 if tam.x > tam.z else 0.)
	var largo := maxf(tam.x, tam.z)
	var m := ceili(largo / .27)
	_p(centro - Vector3.UP * .05, tam - Vector3(.14, .16, .14), "#22301f")
	for k in m:
		var z := largo * ((k + .5) / m - .5)
		for lado in [-1., 1.]:
			var alto := tam.y + r.randf_range(-.135, .09)
			var tono: String = ["#2e4027", "#314329", "#394c2d", "#293820"][r.randi_range(0, 3)]
			var p := centro + giro * Vector3(lado * .182, (alto - tam.y) * .5, z)
			_p(p, Vector3(.34, alto, .356), tono, giro * Basis(Vector3.UP, r.randf_range(-.32, .32)))
			if k % 2 == 0:
				_p(p + Vector3.UP * alto * .5, Vector3(.18, .17, .21), "#475935", giro * Basis(Vector3.RIGHT, .57))


func _farol(pie: Vector3, prendido: bool, lado := -1.0) -> void:
	_p(pie + Vector3.UP * 2.9, Vector3(.16, 5.8, .16), "#55585a")
	_t3(pie + Vector3.UP * 5.6, pie + Vector3(1.3 * lado, 5.85, 0), .07, "#55585a")
	_p(pie + Vector3(1.45 * lado, 5.8, 0), Vector3(.55, .14, .3), "#3d4042")
	_solido(pie + Vector3.UP, Vector3(.3, 2, .3))
	if prendido:
		_luz(pie + Vector3(1.45 * lado, 5.72, 0), Vector3(.4, .04, .2), "#ffd59a")
		var l: OmniLight3D = g.light(self, pie + Vector3(1.45 * lado, 5.2, 0), SODIO, 1.7, 13.0)
		l.distance_fade_enabled = true
		l.distance_fade_begin = 55.0
		l.distance_fade_length = 20.0
	else:
		_p(pie + Vector3(1.45 * lado, 5.72, 0), Vector3(.4, .04, .2), "#4b4a44")


## Despensa nocturna. El mismo atlas del shop en una sola llamada para todos los paquetes.
func _estantes(t: Transform3D) -> void:
	var filas := [
		["taragua", "playerito", "reunion", "la_merce", "mate_cocido", "termidol"],
		["traviatta", "criolladas", "oreco", "sonrisitas", "pepitas", "rumbita"],
		["leis", "chitos", "pejuamar", "mani", "palitroques", "cuatro_d"]
	]
	var etiquetas := MultiMesh.new()
	etiquetas.transform_format = MultiMesh.TRANSFORM_3D
	etiquetas.use_custom_data = true
	etiquetas.mesh = QuadMesh.new()
	etiquetas.instance_count = 36
	for k in 3:
		var y := 1.04 + k * .38
		_pt(t, Vector3(1.2, y, 2.63), Vector3(2.29, .045, .29), "#805634")
		for i in 12:
			var id: String = filas[k][i >> 1]
			var x := .16 + .19 * i
			var alto := .19 + .036 * ((i + k) % 3)
			var p := Vector3(x, y + .0225 + alto * .5, 2.63)
			_pt(t, p, Vector3(.16, alto, .15), g.marca(id).color)
			var r: Rect2 = g.celda(id)
			etiquetas.set_instance_transform(
				k * 12 + i, t * Transform3D(Basis.from_scale(Vector3(.16, alto, 1)), p + Vector3.BACK * .078)
			)
			etiquetas.set_instance_custom_data(k * 12 + i, Color(r.position.x, r.position.y, r.size.x, r.size.y))
	var lote := MultiMeshInstance3D.new()
	lote.multimesh = etiquetas
	lote.material_override = g.material_atlas()
	lote.visibility_range_end = 19
	lote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lote)


## Veredas, dos maceteros de cubierta y una pequeña gruta a los pies del campanario.
func _frente_capilla(t: Transform3D) -> void:
	_pt(t, Vector3(0, .23, 3.53), Vector3(5, .46, .06), "#8a785c")
	_pt(t, Vector3(0, .038, 4.2), Vector3(3, .076, 1.48), "#978f81")
	_pt(t, Vector3(0, .132, 3.91), Vector3(2.5, .12, .82), "#b3a79b")
	for d in [-1, 1]:
		_pt(t, Vector3(.75 * d, 1.32, 3.57), Vector3(.17, 2.49, .17), "#d2c2ac")
		_pt(t, Vector3(2.33 * d, 1.81, 3.59), Vector3(.28, 3.62, .21), "#c8b798")
		_pt(t, Vector3(.324 * d, 1.3, 3.58), Vector3(.63, 2.22, .052), "#463527")
		for y in [.79, 1.81]:
			_pt(t, Vector3(.324 * d, y, 3.61), Vector3(.5, .88, .035), "#644833")
			_pt(t, Vector3(.324 * d, y, 3.65), Vector3(.42, .79, .055), "#4e3626")
		_pt(t, Vector3(.082 * d, 1.27, 3.71), Vector3(.06, .16, .08), "#b79852")
		for z in [-2, 0, 2]:
			var p := Vector3(2.51 * d, 1.92, z)
			_pt(t, p, Vector3(.06, 1.7, .82), "#534638")
			_luz(t * (p + Vector3(d * .04, 0, 0)), Vector3(.026, 1.49, .66), "#986339", t.basis)
			for i in [-.44, 0, .44]:
				_pt(t, p + Vector3(.08 * d, i, 0), Vector3(.038, .045, .72), "#462c1d")
			_pt(t, p + Vector3(.09 * d, 0, 0), Vector3(.036, 1.52, .06), "#462c1d")
	_pt(t, Vector3(0, 2.43, 3.6), Vector3(1.95, .15, .24), "#d1c2a3")
	_pt(t, Vector3(0, 3.48, 3.57), Vector3(5.07, .16, .23), "#c3ad8c")
	_pt(t, Vector3(0, 5.11, 3.76), Vector3(.62, 1.0, .037), "#231f1d")
	_pt(t, Vector3(0, 5.15, 3.8), Vector3(.28, .33, .15), "#90724a")
	_pt(t, Vector3(0, 4.95, 3.82), Vector3(.45, .092, .18), "#aa824f")
	_pt(t, Vector3(0, 5.88, 3.52), Vector3(1.18, .16, .74), "#884730")
	_manchon(t * Vector3(0, 0, 4.4), Vector2(6, 5), Color(.6, .43, .26))
	# Velas sobre el nicho de azulejo celeste.
	_pt(t, Vector3(-1.54, 1.4, 3.58), Vector3(.65, .97, .076), "#7a9894")
	_pt(t, Vector3(-1.54, .92, 3.71), Vector3(.89, .08, .35), "#b5afa7")
	for k in 4:
		var h := .07 + ((3 * k) % 4) * .028
		var x := -1.8 + .15 * k
		_pt(t, Vector3(x, .96 + h * .5, 3.73), Vector3(.066, h, .068), "#f3e9cf")
		if k != 2:
			_luz(t * Vector3(x, .987 + h, 3.73), Vector3(.026, .059, .03), "#ffb548")


func _veredas() -> void:
	# Pasarelas de hormigón que cruzan la cuneta. Los portones dejan libres los accesos.
	for p in [Vector3(46, 0, 77.1), Vector3(46, 0, 91.1), Vector3(54.26, 0, 83.9), Vector3(62.1, 0, 103.0)]:
		var t := Transform3D(Basis(Vector3.UP, PI * .5 if p.z > 100 else 0.0), p)
		_evitar.append(Rect2(p.x - 1.7, p.z - 1.7, 3.4, 3.4))
		_pt(t, Vector3.DOWN * .04, Vector3(2.64, .075, 1.48), "#938574")
		for z in [-.69, .69]:
			_pt(t, Vector3(0, .04, z), Vector3(2.35, .095, .1), "#7a7368")
	for p in [
		Vector3(42.6, 0, 70),
		Vector3(43.5, 0, 94.3),
		Vector3(58.7, 0, 81.2),
		Vector3(83, 0, 102.3),
		Vector3(73, 0, 102.3)
	]:
		for k in 11:
			var x := k * .31 - 1.55
			var alto := .9 + sin(k * .9) * .07
			_p(
				p + Vector3(x, alto * .5 - .06, 0),
				Vector3(.23, alto, .069),
				"#755744" if k % 3 else "#54412e",
				Basis(Vector3.BACK, .07 * sin(k * 2.1))
			)
		for h in [.18, .62]:
			_p(p + Vector3(0, h, .06), Vector3(3.38, .075, .075), QUEBRACHO)
		_solido(p + Vector3.UP * .43, Vector3(3.38, .98, .12))
	# En los laterales se conserva la sombra del árbol y el cantero bajo de ladrillo visto.
	for p in [Vector3(59, 0, 76), Vector3(74.8, 0, 64), Vector3(78, 0, 77), Vector3(37, 0, 67), Vector3(61, 0, 91)]:
		_evitar.append(Rect2(p.x - 1.1, p.z - 1.1, 2.2, 2.2))
		_p(p + Vector3.UP * 1.61, Vector3(.28, 3.35, .31), QUEBRACHO)
		_solido(p + Vector3.UP, Vector3(.34, 2.0, .34))
		for k in 5:
			var giro := k * TAU / 5
			var rama := Vector3(cos(giro), .7 + k * .16, sin(giro))
			_t3(p + Vector3.UP * 2.25, p + Vector3.UP * 2.25 + rama, .15, QUEBRACHO)
			_p(
				p + Vector3.UP * 2.82 + rama,
				Vector3(1.68, 1.77, 2.2),
				"#203627" if k % 2 else "#354333",
				Basis.from_euler(Vector3(.35, giro, .26 * k))
			)
		_p(p + Vector3.UP * .044, Vector3(1.6, .22, 1.6), "#48311f")
		for d in [-.8, .8]:
			_p(p + Vector3(d, .1, 0), Vector3(.13, .38, 1.68), "#7a4c3a")
			_p(p + Vector3(0, .1, d), Vector3(1.53, .38, .13), "#895742")
	for p in [Vector3(63, 0, 71.9), Vector3(71, 0, 68.1)]:
		_p(p + Vector3.UP * 1.53, Vector3(.092, 3.06, .092), "#39443c")
		_p(p + Vector3.UP * 3.03, Vector3(.52, .09, .52), "#26352c")
		_luz(p + Vector3.UP * 2.87, Vector3(.28, .23, .28), "#d9edeb")
		_manchon(p, Vector2(7, 7), Color(.22, .34, .32))
		_solido(p + Vector3.UP, Vector3(.17, 2, .17))
	# Tendido de ropa olvidado bajo la lluvia, en el patio de la casa de la radio.
	for x in [35.2, 38.1]:
		_p(Vector3(x, 1.04, 89), Vector3(.07, 2.18, .08), ALAMBRE)
		_solido(Vector3(x, 1, 89), Vector3(.14, 2, .14))
	_t3(Vector3(35.2, 2, 89), Vector3(38.1, 2, 89), .02, "#797568")
	for k in 4:
		var p := Vector3(35.67 + .64 * k, 2, 89)
		var largo := .61 + .24 * sin(k * 1.4)
		_p(
			p - Vector3.UP * largo * .5,
			Vector3(.56, largo, .038),
			"#7d6158" if k % 2 else "#8a8780",
			Basis(Vector3.RIGHT, .076)
		)
		for d in [-.23, .23]:
			_p(p + Vector3(d, 0, 0), Vector3(.029, .11, .051), "#c29a64")


## La persiana del almacén se baja de noche. Atienden por la ventanilla contigua.
func _kiosco(t: Transform3D) -> void:
	var chapa := "#80877e"
	# Vano real con estantes al fondo. La dependienta queda entre las dos paredes.
	_pt(t, Vector3(0, 1.35, -.53), Vector3(8, 2.7, 5.94), "#a39a82")
	for tramo in [[-2.01, 3.98], [3.21, 1.58]]:
		_pt(t, Vector3(tramo[0], 1.35, 2.97), Vector3(tramo[1], 2.7, 1.06), "#a39a82")
		_pt(t, Vector3(tramo[0], .31, 3.52), Vector3(tramo[1], .62, .04), "#635344")
	_pt(t, Vector3(1.2, 2.5, 2.97), Vector3(2.44, .4, 1.06), "#665a4d")
	_pt(t, Vector3(0, -.05, 3.89), Vector3(8.2, .1, 3.24), "#867e6c")
	_solido(t * Vector3(0, 1.35, -.52), Vector3(8, 2.7, 5.96), PI / 2)
	_solido(t * Vector3(-2.01, 1.35, 2.98), Vector3(3.98, 2.7, 1.04), PI / 2)
	_solido(t * Vector3(3.21, 1.35, 2.98), Vector3(1.58, 2.7, 1.04), PI / 2)
	_pt(t, Vector3(1.2, 1.36, 2.47), Vector3(2.4, 1.91, .05), "#31271a")
	var envoltorios := ["#af3822", "#d89521", "#327267", "#e3ce90", "#2e4469"]
	_estantes(t)
	# Mostrador de fórmica con listones, un frasco de caramelos y el pulsador de la casa.
	_pt(t, Vector3(1.2, .46, 3.84), Vector3(2.48, .92, .32), "#752b23")
	for i in 15:
		_pt(t, Vector3(.05 + .163 * i, .47, 4.01), Vector3(.13, .86, .025), "#953528")
	_pt(t, Vector3(1.2, .96, 3.88), Vector3(2.58, .08, .57), "#d3c297")
	_solido(t * Vector3(1.2, .5, 3.89), Vector3(2.58, 1, .56), PI / 2)
	for d in [-.02, 2.42]:
		_pt(t, Vector3(d, 1.63, 3.83), Vector3(.08, 1.33, .08), "#563627")
		_pt(t, Vector3(d, 1.62, 3.55), Vector3(.055, 1.3, .5), "#653827")
	# Rejilla parcial sobre los frascos. A la altura de los ojos queda libre.
	for k in [0, 1, 2, 8, 9, 10]:
		_pt(t, Vector3(.135 + k * .212, 1.66, 3.83), Vector3(.026, 1.32, .03), "#514237")
	for y in [1.16, 1.71, 2.18]:
		for x in [.32, 2.08]:
			_pt(t, Vector3(x, y, 3.83), Vector3(.63, .032, .035), "#514237")
	for i in 3:
		var p := t * Vector3(.17 + i * .21, 1.12, 3.62)
		g.cyl(self, p, .085, .24, envoltorios[i], 8).visibility_range_end = 17
		g.cyl(self, p + Vector3.UP * .13, .092, .027, "#e7ccb2", 8).visibility_range_end = 17
	var timbre := t * Vector3(2.09, 1.38, 4.02)
	_pt(t, Vector3(2.09, 1.38, 3.97), Vector3(.135, .17, .09), "#443935")
	_p(timbre, Vector3(.039, .085, .08), "#e0d5b5")
	_golpear(t, Vector3(2.09, 1.38, 4.06), Vector3(.29, .35, .19), "pueblo_timbre", Copy.t("kiosco_timbre.timbre"))
	_pt(t, Vector3(2.09, 1.58, 3.94), Vector3(.56, .15, .04), "#f0d99a")
	g.label(self, Copy.t("kiosco_timbre.cartel"), t * Vector3(2.09, 1.58, 3.967), .49, "#381c14", PI / 2).visibility_range_end = 14
	# Rayas de lona del toldo y faldón con el borde vencido.
	for i in 20:
		var x := -.32 + i * .16
		var tela := "#b33625" if i % 2 == 0 else "#e2cf9f"
		_pt(t, Vector3(x, 2.47, 4.23), Vector3(.16, .044, 1.53), tela, Basis(Vector3.RIGHT, .19))
		_pt(t, Vector3(x, 2.25, 4.97), Vector3(.16, .17, .04), tela)
	_pt(t, Vector3(1.2, 2.42, 4.18), Vector3(1.65, .066, .19), "#71746b")
	_luz(t * Vector3(1.2, 2.375, 4.18), Vector3(1.45, .043, .1), "#fff0c6", t.basis)
	_foco(t * Vector3(1.2, 2.34, 4.45), t * Vector3(1.2, 1.22, 3.32), "#ffe7c5", 2.25)
	for k in 14:
		_pt(t, Vector3(-.96, .12 + k * .16, 3.53), Vector3(1.66, .135, .04), chapa if k % 2 else "#6b706d")
	_pt(t, Vector3(-.96, 2.38, 3.55), Vector3(1.77, .22, .12), "#53575a")
	_golpear(t, Vector3(-.96, 1.42, 3.67), Vector3(1.6, 1.65, .28), "ut_almacen", Copy.t("utileria.almacen.accion"))


func _motor(a: Transform3D) -> void:
	var chapa := "#424f54"
	# La bisagra está debajo del parabrisas. El extremo libre sube hacia la calle.
	var giro := Basis(Vector3.RIGHT, 1.13)
	var bisagra := Vector3(0, .945, -.96)
	_pt(a, bisagra + giro * Vector3(0, 0, -.61), Vector3(1.61, .058, 1.22), chapa, giro)
	for x in [-.61, .61]:
		_pt(a, bisagra + giro * Vector3(x, -.055, -.58), Vector3(.068, .056, 1.01), "#283034", giro)
		_pt(a, Vector3(x, .82, -1.57), Vector3(.28, .25, 1.24), chapa)
	_t3(a * Vector3(.61, .96, -2.01), a * (bisagra + giro * Vector3(.61, -.074, -.97)), .022, ALAMBRE)
	_pt(a, Vector3(0, .711, -1.58), Vector3(1.12, .06, 1.19), "#121519")
	_pt(a, Vector3(.07, .84, -1.63), Vector3(.66, .21, .56), "#5a5855")
	for i in 5:
		_pt(a, Vector3(-.17 + i * .11, .968, -1.57), Vector3(.047, .05, .39), "#8a8a80")
	_pt(a, Vector3(-.39, .835, -1.96), Vector3(.29, .19, .25), "#252626")
	_pt(a, Vector3(-.45, .97, -1.96), Vector3(.064, .07, .06), "#c84a2e")
	_pt(a, Vector3(0, .59, -2.208), Vector3(.62, .21, .019), "#11171a")
	_pt(a, Vector3(0, .357, -2.218), Vector3(1.76, .14, .085), "#222328")
	for y in [.53, .59, .65]:
		_pt(a, Vector3(0, y, -2.222), Vector3(.59, .015, .017), ALAMBRE)
	# Lámpara de taller enganchada al capot. Cable hasta la batería.
	var p := a * (bisagra + giro * Vector3(-.41, -.13, -.94))
	_t3(p, a * Vector3(-.45, .97, -1.96), .014, "#291e1c")
	_luz(p, Vector3(.14, .19, .13), "#fff2c3")
	_foco(p, a * Vector3(.02, .92, -2.42), "#ffdc9f", 1.5)
	_pt(a, Vector3(0, 1.17, -.857), Vector3(1.42, .405, .03), VIDRIO)
	_pt(a, Vector3(0, 1.17, 1.26), Vector3(1.42, .405, .03), VIDRIO)
	for d in [-1, 1]:
		_pt(a, Vector3(d * .8, 1.16, -.79), Vector3(.28, .135, .16), chapa)
		_pt(a, Vector3(d * .761, 1.18, .17), Vector3(.038, .39, .09), chapa)
		_pt(a, Vector3(d * .55, .72, 2.211), Vector3(.36, .18, .035), "#88251c")
		for z in [-1.35, 1.35]:
			var llanta: MeshInstance3D = g.cyl(auto_remis, a * Vector3(d * .91, .3, z), .155, .023, "#8b857b", 8)
			llanta.rotation.z = PI / 2
			llanta.visibility_range_end = 50


func _almacen() -> void:
	var t := _casa(Vector3(41.5, 0, 62), PI / 2, 8, 7, "#a39a82", false, false, false)
	_pt(t, Vector3(0, 2.95, 3.56), Vector3(7.6, .55, .04), "#c8bd9e")
	_letrero("almacen_primos", t * Vector3(0, 2.95, 3.582), PI / 2)
	for d in [-1.0, 1.0]:
		var lado := t * Transform3D(Basis(Vector3.UP, d * PI / 2), Vector3(d * 4, 0, 0))
		_pt(lado, Vector3(0, .305, .02), Vector3(7, .61, .04), "#635344")
		for z in [-1.4, 1.37]:
			_abertura(lado, Vector3(z, 1.67, .035), false, "", false)
			for i in 6:
				_pt(lado, Vector3(z - .46 + i * .184, 1.67, .133), Vector3(.024, 1, .024), "#484139")
	# La chapa enlozada cuelga de una ménsula clavada en la pared, al lado de la puerta.
	_montaje(func(n: Node3D): g.mensula(n, t * Vector3(-3.35, 2.5, 3.6), .7, .13, PI / 2))
	_letrero("chapa_cola_coca", t * Vector3(-3.35, 2.1, 3.6), PI / 2)
	# Tender paralelo al cerco. Las prendas se sacan antes de la tormenta.
	for z in [67.25, 71.25]:
		_p(Vector3(45.16, 1., z), Vector3(.064, 2.18, .064), "#616858")
		_solido(Vector3(45.16, 1., z), Vector3(.08, 2.18, .08))
	_t3(Vector3(45.16, 2., 67.25), Vector3(45.16, 2., 71.25), .016, "#413e36")
	# El afiche electoral, pegado sobre la pared al lado de la persiana.
	_letrero("afiche_ramirez", t * Vector3(3.1, 1.5, 3.53), PI / 2)
	g.action(self, t * Vector3(3.1, 1.5, 3.7), Vector3(1.1, 1.3, .4), "af_afiche", TEXTOS.af_afiche[0])
	# Aplique sobre el banco de los cajones.
	_pt(t, Vector3(-1.64, 2.54, 3.72), Vector3(.38, .09, .51), "#59432d")
	_luz(t * Vector3(-1.64, 2.43, 3.85), Vector3(.15, .15, .15), "#e5bf87")
	_foco(t * Vector3(-1.64, 2.34, 3.9), t * Vector3(-1.37, 0, 4.95), "#ffdca8", .96)
	# Un banco de madera en la vereda y cajones de envases.
	_pt(t, Vector3(-1.5, .45, 4.1), Vector3(1.6, .06, .35), "#6b5038")
	for d in [-.7, .7]:
		_pt(t, Vector3(-1.5 + d, .22, 4.1), Vector3(.06, .44, .3), "#5b432f")
	_pt(t, Vector3(-3.4, .2, 4.0), Vector3(.5, .4, .36), "#a77a2a")
	_pt(t, Vector3(-3.4, .6, 4.0), Vector3(.5, .4, .36), "#8a2a20")


func _radio(t: Transform3D) -> void:
	# Radio a pilas en el alféizar, del lado de afuera del vidrio, con su antena.
	var pos := t * Vector3(1.26, 1.07, 3.18)
	_p(pos, Vector3(.32, .18, .09), "#2d2f33", t.basis)
	_p(t * Vector3(1.18, 1.07, 3.234), Vector3(.12, .12, .005), "#121314", t.basis)
	_t3(t * Vector3(1.38, 1.16, 3.18), t * Vector3(1.6, 1.6, 3.18), .008, "#9aa0a0")
	_p(t * Vector3(1.26, 1.0, 3.2), Vector3(1.2, .05, .25), "#8a857b", t.basis)
	radio_pilas = j.sonido._place("radio_muerta", pos, -17.0, 1.4, true)
	g.action(self, pos, Vector3(.6, .5, .6), "af_radio", TEXTOS.af_radio[0])


func _remis(t: Transform3D) -> void:
	# El auto del remís estacionado en la calle, de punta hacia la ruta.
	var a := Transform3D(Basis.IDENTITY, Vector3(52.1, 0, 86))
	# Lote independiente para que se pueda ir sin dejar atrás el capot, las ruedas ni la colisión.
	add_child(auto_remis)
	_padres["k_remis"] = auto_remis
	_padres["luz_remis"] = auto_remis
	_armando_remis = true
	_motor(a)
	_pt(a, Vector3(0, .50, 0), Vector3(1.7, .4, 4.4), "#424f54")
	_pt(a, Vector3(0, .816, .6), Vector3(1.7, .232, 3.2), "#424f54")
	_pt(a, Vector3(0, 1.18, .2), Vector3(1.5, .5, 2.1), "#2d3438")
	for d in [-1, 1]:
		_pt(a, Vector3(.76 * d, 1.18, .2), Vector3(.02, .36, 1.8), VIDRIO)
		for z in [-1.35, 1.35]:
			var r: MeshInstance3D = g.cyl(auto_remis, a * Vector3(.8 * d, .3, z), .3, .2, "#141516", 10)
			r.rotation.z = PI / 2
			r.visibility_range_end = 70.0
	_pt(a, Vector3(0, 1.53, .2), Vector3(.7, .2, .22), "#e3dfcf")
	_letrero("remis_techo", a * Vector3(0, 1.53, .311), 0.0).reparent(auto_remis)
	_letrero("remis_techo", a * Vector3(0, 1.53, .089), PI).reparent(auto_remis)
	_pt(a, Vector3(-.5, .7, -2.21), Vector3(.32, .14, .02), "#cfc9b0")
	_pt(a, Vector3(.5, .7, -2.21), Vector3(.32, .14, .02), "#cfc9b0")
	_solido(Vector3(52.1, .8, 86), Vector3(1.8, 1.6, 4.4))
	_armando_remis = false
	# Chapa del frente de la casa, junto a la puerta.
	_pt(t, Vector3(-.866, 1.75, 3.056), Vector3(1.52, .62, .03), "#4a4d4c")
	_letrero("remises_tala", t * Vector3(-.866, 1.75, 3.08), -PI / 2)
	g.action(self, t * Vector3(-.866, 1.6, 3.19), Vector3(.5, 1.0, 1.8), "af_remis", TEXTOS.af_remis[0])


func _tele_armar(pos: Vector3) -> void:
	# Una ventana con el azul del televisor, que cambia solo. Es su propia malla.
	_p(pos, Vector3(.012, .7, .92), "#ffffff", Basis.IDENTITY, "luz_tele")
	_padres["luz_tele"] = self


func _club() -> void:
	var t := _casa(Vector3(78, 0, 108), PI, 12, 8, "#8c8879", false)
	_pt(t, Vector3(0, 2.3, 4.03), Vector3(10, .5, .03), "#1f4d33")
	_letrero("club_km412", t * Vector3(0, 2.3, 4.047), PI)
	_luz(t * Vector3(-3.6, 2.15, 4.1), Vector3(.25, .12, .18), "#f0f4ff", t.basis)
	var l: OmniLight3D = g.light(self, t * Vector3(-3.6, 1.9, 4.6), "#dfe8ff", 1.1, 7.0)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 15.0
	var hoja := QuadMesh.new()
	hoja.size = Vector2(.46, .6)
	var papel := MeshInstance3D.new()
	papel.mesh = hoja
	papel.material_override = j.local._papel("callejeritos")
	papel.position = t * Vector3(-2.2, 1.5, 4.06)
	papel.rotation = Vector3(0, PI, -.03)
	papel.visibility_range_end = RANGO_LETRAS
	papel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(papel)


func _plaza() -> void:
	# Plaza Rivadavia en miniatura: senderos en cruz, bancos, mástil sin bandera, busto y juegos.
	var c := Vector3(67, 0, 70)
	_p(c + Vector3(0, -.07, 0), Vector3(24, .04, 2), "#5b5141", Basis.IDENTITY, "suelo")
	_p(c + Vector3(0, -.07, 0), Vector3(2, .04, 18), "#5b5141", Basis.IDENTITY, "suelo")
	_evitar.append(Rect2(56.8, 71.8, 9., 4.6))
	# El arco se arma con una mochila y un buzo doblado.
	var bolso := Vector3(64.38, -.07, 73.66)
	_p(bolso + Vector3.UP * .166, Vector3(.216, .345, .278), "#31374a")
	_p(bolso + Vector3(.123, .118, 0), Vector3(.066, .182, .231), "#91362a")
	_p(bolso + Vector3(0, .351, 0), Vector3(.04, .055, .122), "#3a3741")
	for i in 3:
		_p(
			Vector3(64.38, -.04 + i * .048, 75.54),
			Vector3(.264, .054, .353),
			"#c3c0aa" if i == 1 else "#4b7292",
			Basis(Vector3.UP, .15 * i)
		)
	_evitar.append(Rect2(c.x - 12, c.z - 1.2, 24, 2.4))
	_evitar.append(Rect2(c.x - 1.2, c.z - 9, 2.4, 18))
	_p(c + Vector3(0, .5, 0), Vector3(1.2, 1.0, 1.2), "#a9a395")
	_p(c + Vector3(0, 1.3, 0), Vector3(.45, .6, .35), "#4f5b55")
	_p(c + Vector3(0, 1.75, 0), Vector3(.3, .32, .32), "#4f5b55")
	_solido(c + Vector3(0, .8, 0), Vector3(1.3, 1.6, 1.3))
	_p(c + Vector3(4, 4, -4), Vector3(.1, 8, .1), "#9aa09e")
	for p in [c + Vector3(-5, 0, 2.2), c + Vector3(5, 0, -2.2), c + Vector3(-2.2, 0, -5), c + Vector3(2.2, 0, 5)]:
		_p(p + Vector3(0, .45, 0), Vector3(1.6, .06, .4), "#6b5038")
		for d in [-.6, .6]:
			_p(p + Vector3(d, .22, 0), Vector3(.08, .44, .36), "#3e3f3d")
	# Hamaca: dos caballetes y un travesaño. Una hamaca se mueve con el viento; la otra está rota.
	var h := c + Vector3(-7, 0, -5)
	for d in [-1.6, 1.6]:
		_t3(h + Vector3(d, 0, -.9), h + Vector3(d, 2.6, 0), .08, "#5f3b2b")
		_t3(h + Vector3(d, 0, .9), h + Vector3(d, 2.6, 0), .08, "#5f3b2b")
		_solido(h + Vector3(d, 1, 0), Vector3(.25, 2, 1.8))
	_t3(h + Vector3(-1.7, 2.6, 0), h + Vector3(1.7, 2.6, 0), .08, "#5f3b2b")
	add_child(_hamaca)
	_hamaca.position = h + Vector3(-.7, 2.6, 0)
	_padres["hamaca"] = _hamaca
	for d in [-.25, .25]:
		_p(Vector3(d, -1.018, 0), Vector3(.02, 1.964, .02), "#6b6f6c", Basis.IDENTITY, "hamaca")
	_p(Vector3(0, -2.0, 0), Vector3(.6, .04, .24), "#4f3a2a", Basis.IDENTITY, "hamaca")
	_t3(h + Vector3(.45, 2.6, 0), h + Vector3(.48, .6, 0), .02, "#6b6f6c")
	_p(h + Vector3(.75, .38, .05), Vector3(.6, .04, .24), "#4f3a2a", Basis(Vector3.BACK, -.6))
	_t3(h + Vector3(1.0, 2.6, 0), h + Vector3(1.0, 1.6, 0), .02, "#6b6f6c")
	# Subibaja oxidado.
	var s := c + Vector3(6, 0, 5)
	_p(s + Vector3(0, .3, 0), Vector3(.2, .6, .2), "#5f625e")
	_p(s + Vector3(0, .55, 0), Vector3(3.4, .07, .22), OXIDO, Basis(Vector3.BACK, .22))
	# La capilla, mirando a la plaza: frente a dos aguas, campanario chico y una cruz.
	var t := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(86, 0, 70))
	_pt(t, Vector3(0, 1.8, 0), Vector3(5, 3.6, 7), "#a8a291")
	for d in [-1, 1]:
		_pt(t, Vector3(d * 1.3, 4.25, 0), Vector3(3.0, .12, 7.4), "#5f3226", Basis(Vector3.BACK, -.6 * d))
		var corte := Basis.IDENTITY
		corte.x.y = -tan(.6) * d
		_pt(t, Vector3(1.19 * d, 3.45, 0), Vector3(2.38, 1.75, 6.95), "#a8a291", corte)
	_pt(t, Vector3(0, 5.2, 3.5), Vector3(.9, 1.4, .5), "#a8a291")
	_pt(t, Vector3(0, 6.2, 3.5), Vector3(.08, .7, .08), "#2c2c2c")
	_pt(t, Vector3(0, 6.35, 3.5), Vector3(.4, .08, .08), "#2c2c2c")
	_pt(t, Vector3(0, 1.2, 3.52), Vector3(1.3, 2.4, .04), "#4a3424")
	_frente_capilla(t)
	_golpear(t, Vector3(0, 1.2, 3.65), Vector3(1.4, 2.4, .3), "ut_capilla", Copy.t("utileria.capilla.accion"))
	_luz(t * Vector3(0, 2.7, 3.55), Vector3(.3, .3, .03), "#ffe6b0", t.basis)
	_solido(t * Vector3(0, 1.8, 0), Vector3(5, 3.6, 7), -PI / 2)
	_letrero("capilla_misa", t * Vector3(1.6, 1.6, 3.525), -PI / 2)


func _baldio() -> void:
	# El baldío del fondo: yuyos altos, una montaña de escombro y el auto de la lechuza.
	var t := Transform3D(Basis(Vector3.UP, .35), Vector3(110, 0, 114))
	_cascaron(t, false)
	for i in 6:
		_p(
			Vector3(104 + azar.randf_range(-2, 2), .12, 121 + azar.randf_range(-2, 2)),
			Vector3(.4, .24, .2),
			"#8a4a34",
			Basis(Vector3.UP, azar.randf() * TAU)
		)
	# La lechuza: un bulto en el asiento de atrás y dos ojos que parpadean.
	# Mira hacia la puerta del lado del baldío, por donde uno se asoma.
	_pt(t, Vector3(0, 1.2, .62), Vector3(.22, .34, .26), "#4f4334")
	var ojos := t * Vector3(0, 1.29, .62)
	for d in [-.06, .06]:
		_p(ojos + t.basis * Vector3(0, 0, d), Vector3(.3, .07, .07), "#f0c040", t.basis, "luz_ojos")
	_padres["luz_ojos"] = self
	g.action(self, t * Vector3(0, 1.2, .4), Vector3(1.9, 1.0, 2.2), "af_lechuza", TEXTOS.af_lechuza[0])
	# La huella fresca en la entrada del pueblo.
	g.action(self, Vector3(50.8, .15, 28), Vector3(2.4, .3, 3.2), "af_huellas", TEXTOS.af_huellas[0])


## La estación vista desde lejos: un halo sobre la marquesina y otro en el tótem que la niebla no apaga.
## Solo aparecen pasados los 40 m, cuando las luces de verdad ya se perdieron en la lluvia.
func _faro() -> void:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x / 31.5 - 1.0, (y / 31.5 - 1.0) * 1.25).length()
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 2.2)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	for datos in [
		[Vector3(0, 3.9, -10), Vector2(30, 13), Color(.5, .66, .86)],
		[Vector3(-12, 5.2, -15), Vector2(8, 7), Color(.62, .36, .32)]
	]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.disable_fog = true
		m.albedo_texture = tex
		m.albedo_color = datos[2]
		var q := QuadMesh.new()
		q.size = datos[1]
		var h := MeshInstance3D.new()
		h.name = "halo"
		h.mesh = q
		h.material_override = m
		h.position = datos[0]
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h.visibility_range_begin = 40.0
		add_child(h)


# --- Tránsito: un camión que se ve y una banquina segura ---


func _camion_armar() -> void:
	add_child(_camion)
	_camion.visible = false
	_padres["camion"] = _camion
	_padres["luz_camion"] = _camion
	# El frente mira a +X. Los ojos de gato y los reflectivos viajan con la misma raíz.
	for lado in [-1.0, 1.0]:
		_p(Vector3(-2.2, 1.29, lado * 1.262), Vector3(10.9, .13, .018), "#762a23", Basis.IDENTITY, "camion")
		for i in 7:
			_p(
				Vector3(-7.52 + 1.77 * i, 2.42, lado * 1.268),
				Vector3(.09, 2.12, .044),
				"#656664",
				Basis.IDENTITY,
				"camion"
			)
			_p(
				Vector3(-7.51 + 1.77 * i, .65, lado * 1.268),
				Vector3(.55, .05, .028),
				"#987f64",
				Basis.IDENTITY,
				"luz_camion"
			)
		_p(Vector3(4.7, 2.08, lado * 1.235), Vector3(1.54, .86, .024), VIDRIO, Basis.IDENTITY, "camion")
		_p(Vector3(4.51, 1.5, lado * 1.236), Vector3(1.78, .19, .02), "#bdb28c", Basis.IDENTITY, "camion")
		_p(Vector3(4.48, 2.9, lado * .94), Vector3(1.66, .2, .16), "#625c51", Basis.IDENTITY, "camion")
	_p(Vector3(4.4, 3.13, 0), Vector3(1.8, .69, 2.34), "#46423e", Basis.IDENTITY, "camion")
	_p(Vector3(5.62, 1.29, 0), Vector3(.05, .48, 1.26), "#12181a", Basis.IDENTITY, "camion")
	for y in [1.12, 1.28, 1.44]:
		_p(Vector3(5.65, y, 0), Vector3(.025, .047, 1.19), "#959489", Basis.IDENTITY, "camion")
	_p(Vector3(4.6, 1.6, 0), Vector3(2.0, 2.4, 2.45), "#2a2f33", Basis.IDENTITY, "camion")
	_p(Vector3(-2.2, 2.0, 0), Vector3(11, 3.0, 2.5), "#3b3f42", Basis.IDENTITY, "camion")
	_p(Vector3(5.62, 2.15, 0), Vector3(.02, .8, 2.1), VIDRIO, Basis.IDENTITY, "camion")
	for x in [4.4, -4.0, -6.0]:
		for d in [-1, 1]:
			_p(Vector3(x, .5, d * 1.05), Vector3(1.0, 1.0, .3), "#111214", Basis.IDENTITY, "camion")
	for d in [-.85, .85]:
		_p(Vector3(5.62, .8, d), Vector3(.04, .2, .35), "#fff4cf", Basis.IDENTITY, "luz_camion")
	for x in [-7.5, -5.0, -2.5, 0.0, 2.5]:
		for d in [-1.27, 1.27]:
			_p(Vector3(x, .9, d), Vector3(.1, .08, .02), "#ffa43a", Basis.IDENTITY, "luz_camion")
	for d in [-.95, .95]:
		_p(Vector3(-7.72, .9, d), Vector3(.04, .18, .25), "#ff2a1a", Basis.IDENTITY, "luz_camion")
	_p(Vector3(5.32, 3.41, 0), Vector3(.1, .08, 1.6), "#ffb34a", Basis.IDENTITY, "luz_camion")
	# Cuerpo cinemático en la capa del escenario: frena a Nico y a lo que se revolea contra la caja.
	_camion_cuerpo.name = "camion_cuerpo"
	_camion_cuerpo.sync_to_physics = false
	_camion_cuerpo.collision_layer = 0
	_camion_cuerpo.collision_mask = 0
	add_child(_camion_cuerpo)
	_guardar_camion()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(CAMION_TROMPA - CAMION_COLA, CAMION_ALTO, CAMION_ANCHO * 2)
	forma.shape = caja
	forma.position = Vector3((CAMION_TROMPA + CAMION_COLA) * .5, CAMION_ALTO * .5, 0)
	_camion_cuerpo.add_child(forma)


func _camion_mover(dt: float) -> void:
	var tr: AudioStreamPlayer3D = j.sonido._truck if j.sonido.get("_truck") else null
	if not tr or not tr.playing:
		_camion.visible = false
		_guardar_camion()
		_bocinazo = false
		_camion_z = -21.2
		return
	var x: float = tr.global_position.x
	var n: Vector3 = j.nico.global_position
	var en_ruta := n.z < -17.6 and n.z > -28.4
	var meta := -21.2
	var volantazo := 2.4
	# Si Nico está en la mano del camión y adelante, se abre al otro carril y toca bocina.
	if en_ruta and n.x > x + CAMION_TROMPA - .5 and n.x < x + 60.0 and n.z > -23.1:
		meta = -25.0
		# Si se le cruza encima, el volantazo tiene que terminar antes de que llegue la trompa.
		var llega: float = (n.x - x - 5.9) / j.sonido.CAMION_VEL
		volantazo = clampf(absf(meta - _camion_z) / maxf(llega, .1), 2.4, 15.0)
	elif en_ruta and n.x > x + CAMION_COLA - 1.0 and n.x < x + 60.0:
		# Con Nico al costado no da un volantazo hacia él: sigue en el carril que traía.
		meta = _camion_z
	# La bocina es para Nico en la calzada, entre las líneas de los bordes, no en la banquina.
	var en_calzada := n.z > -26.6 and n.z < -19.4
	if en_calzada and n.x > x and n.x < x + 42.0 and not _bocinazo:
		_bocinazo = true
		j.sonido.play_fx("bocina", Vector3(x + 5, 1.5, _camion_z))
		_aviso("bocina", 8.0, 3.0)
	_camion_z = move_toward(_camion_z, meta, dt * volantazo)
	_camion.visible = true
	_camion.position = Vector3(x, 0, _camion_z)
	_camion.rotation.y = clampf((meta - _camion_z) * .04, -.08, .08)
	# Primero se mueve y en el cuadro que sigue se vuelve sólido: el servidor de física toma la posición
	# nueva recién en el próximo paso, y sólido donde estaba guardado empujaría a quien esté ahí.
	_camion_cuerpo.global_transform = _camion.global_transform
	if _camion_cuerpo.collision_layer == 0:
		_camion_cuerpo.collision_layer = 1 if _camion_listo else 0
		_camion_listo = true
	_correr_de_camion()


## Sin camión, la caja queda apagada y enterrada lejos de todo.
func _guardar_camion() -> void:
	_camion_cuerpo.collision_layer = 0
	_camion_cuerpo.global_transform = Transform3D(Basis.IDENTITY, Vector3(CAMION_DESDE_X, -60, -21.2))
	_camion_listo = false


## Si Nico se le tira encima más cerca de lo que alcanza a esquivar, la caja no lo atraviesa: el
## golpe de aire y el espejo lo corren a la banquina del lado donde estaba, sin arrastrarlo con el camión.
func _correr_de_camion() -> void:
	var nico = j.nico
	var radio := .256
	var local: Vector3 = _camion.global_transform.affine_inverse() * nico.global_position
	if local.y > CAMION_ALTO or local.x < CAMION_COLA - radio or local.x > CAMION_TROMPA + radio:
		return
	if absf(local.z) >= CAMION_ANCHO + radio:
		return
	var lado := signf(local.z) if local.z != 0.0 else 1.0
	local.z = lado * (CAMION_ANCHO + radio + .05)
	var afuera: Vector3 = _camion.global_transform * local
	nico.global_position = Vector3(afuera.x, nico.global_position.y, afuera.z)
	nico.velocity = Vector3(0, nico.velocity.y, lado * 1.5)
	if _avisos.get("roce", 0.0) <= _t:
		j.sonido.play_fx("bocina", _camion.global_position + Vector3(5, 1.5, 0))
	_aviso("roce", 20.0, 3.5)


## El Renault frena si Nico se le cruza, y toca bocina. En el playón va despacio: frena más cerca y
## Nico no dice nada de la ruta.
func _frenar(dt: float) -> void:
	var pl = j.playa
	if not pl.moviendo:
		_frenado = false
		return
	var c: Vector3 = pl.coche.global_position
	var mov := c - _auto_antes
	mov.y = 0
	_auto_antes = c
	if mov.length() > .002 and mov.length() < 2.0:
		_rumbo = mov.normalized()
	var tw: Tween = pl._trayecto
	if not tw or not tw.is_valid():
		return
	var n: Vector3 = j.nico.global_position
	var rel := n - c
	rel.y = 0
	var adelante := rel.dot(_rumbo)
	var costado := (rel - _rumbo * adelante).length()
	var en_ruta := c.z < -17.0 and n.z < -17.2 and n.z > -28.6
	var peligro := adelante > -.5 and adelante < (7.5 if en_ruta else 3.0) and costado < 1.8
	if peligro:
		_libre_t = 0.0
		if not _frenado:
			_frenado = true
			tw.pause()
			j.sonido.play_fx("bocina", c + Vector3.UP)
			if en_ruta:
				_aviso("bocina", 8.0, 3.0)
	elif _frenado:
		_libre_t += dt
		if _libre_t > .8:
			_frenado = false
			tw.play()


# --- Lluvia que acompaña a Nico afuera del playón ---


func _lluvia_armar() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var m := BoxMesh.new()
	m.size = Vector3(.008, .2, .008)
	_lluvia = CPUParticles3D.new()
	_lluvia.local_coords = false
	_lluvia.amount = 420
	_lluvia.lifetime = .61
	_lluvia.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_lluvia.emission_box_extents = Vector3(8, .05, 8)
	_lluvia.direction = Vector3(-.08, -1, .03)
	_lluvia.spread = 1.1
	_lluvia.initial_velocity_min = 9
	_lluvia.initial_velocity_max = 11
	_lluvia.gravity = Vector3.DOWN * 2.0
	_lluvia.particle_flag_align_y = true
	_lluvia.mesh = m
	_lluvia_mat = StandardMaterial3D.new()
	_lluvia_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lluvia_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_lluvia_mat.albedo_color = Color(.56, .69, .74, .2)
	_lluvia.material_override = _lluvia_mat
	_lluvia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lluvia.emitting = false
	add_child(_lluvia)


func _lluvia_seguir() -> void:
	if not _lluvia:
		return
	var n: Vector3 = j.nico.global_position
	var afuera := (
		not PLAYON.grow(-1.0).has_point(Vector2(n.x, n.z))
		and not preload("res://casa_lito.gd").PLANTA.has_point(Vector2(n.x, n.z))
		and not preload("res://hogar.gd").PLANTA.has_point(Vector2(n.x, n.z))
	)
	var c = j.clima
	var a: float = c.ALFA * smoothstep(0.0, .45, c.intensidad) * lerpf(.8, 1.6, c.intensidad)
	_lluvia.emitting = afuera and a > .004
	if not _lluvia.emitting:
		return
	var tumbe := Vector3(c.viento.x, 0, c.viento.z) / 11.0
	tumbe = tumbe.limit_length(.24)
	_lluvia_mat.albedo_color.a = a
	_lluvia.direction = Vector3(tumbe.x, -1, tumbe.z)
	_lluvia.global_position = n + Vector3(0, 5, 0) - tumbe * 2.5 + Vector3(j.nico.velocity.x, 0, j.nico.velocity.z) * .5


# --- Pasto alto en MultiMesh, con vaivén por viento en el sombreador ---


func _pasto_armar() -> void:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for k in 30:
		var x0 := r.randf_range(4, 60)
		var alto := r.randf_range(.45, 1.0)
		var curva := r.randf_range(-7, 7)
		for y in int(64 * alto):
			var f := y / 64.0 / alto
			var x := x0 + curva * f * f
			var ancho := lerpf(.9, .1, f)
			for dx in range(int(x - ancho), int(x + ancho) + 1):
				if dx < 0 or dx > 63:
					continue
				var v := lerpf(.55, 1.0, f) * r.randf_range(.85, 1.0)
				img.set_pixel(dx, 63 - y, Color(v, v, v, 1))
	img.generate_mipmaps()
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_disabled;
uniform sampler2D hojas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 viento = vec2(0.0);
uniform sampler2D alumbrado : filter_linear, repeat_disable;
uniform vec4 zona;
uniform float encendido = 1.0;
uniform vec3 pie : source_color = vec3(0.13, 0.15, 0.08);
uniform vec3 punta : source_color = vec3(0.37, 0.45, 0.24);
varying float alto;
varying vec3 tinte;
void vertex() {
	alto = 1.0 - UV.y;
	tinte = COLOR.rgb * (vec3(1.0) + textureLod(alumbrado, (VERTEX.xz - zona.xy) * zona.zw, 0.0).rgb * 2.2 * encendido);
	float fase = dot(VERTEX.xz, vec2(0.37, 0.21));
	float vaiven = sin(TIME * 1.7 + fase) * 0.6 + sin(TIME * 3.9 + fase * 1.7) * 0.25;
	vec2 empuje = viento * (0.75 + 0.35 * vaiven) + vec2(0.035 * vaiven);
	VERTEX.xz += empuje * alto * alto;
	VERTEX.y -= length(empuje) * alto * alto * 0.35;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec4 t = texture(hojas, UV);
	ALBEDO = mix(pie, punta, alto) * tinte * t.r;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.95;
}"""
	_pasto = ShaderMaterial.new()
	_pasto.shader = sh
	_pasto.set_shader_parameter("hojas", ImageTexture.create_from_image(img))
	_pasto.set_shader_parameter("alumbrado", _alumbrado)
	_alumbrados.append(_pasto)
	_pasto.set_shader_parameter("zona", Vector4(ORIGEN_LUZ.x, ORIGEN_LUZ.y, 1.0 / TAM_LUZ.x, 1.0 / TAM_LUZ.y))
	# Dos planos cruzados de un metro, con la base en el suelo.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 2]:
		var b := Basis(Vector3.UP, giro)
		var esq := [b * Vector3(-.5, 0, 0), b * Vector3(.5, 0, 0), b * Vector3(.5, 1, 0), b * Vector3(-.5, 1, 0)]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[i])
			st.set_normal(Vector3.UP)
			st.add_vertex(esq[i])
	var mata := st.commit()
	var ruido := FastNoiseLite.new()
	ruido.seed = 412
	ruido.frequency = .07
	# [rectángulo, matas por metro cuadrado, altura]
	var zonas := [
		[Rect2(18.8, -16, 26, 72), .55, 1.0],
		[Rect2(56, -16, 73, 60), .25, .95],
		[Rect2(18.8, 56, 17, 78), .35, 1.0],
		[Rect2(-60, -74, 170, 40), .16, 1.05],
		[Rect2(-30, -35, 60, 4), .5, .9],
		[Rect2(99, 104, 30, 30), .9, 1.25],
		[Rect2(56, 113, 70, 21), .3, 1.0],
		[Rect2(-94, -74, 34, 42), .12, 1.0],
		[Rect2(110, -74, 39, 42), .12, 1.0],
		[Rect2(43.1, -15, 2.8, 57), 1.35, .67],
		[Rect2(54.25, -10, 2.9, 57), 1.25, .84],
		[Rect2(32, 50, 3.6, 54), 1.0, .72],
		[Rect2(104, 53, 5, 44), .78, .8],
		[Rect2(36, 56, 10, 47), .82, .57],
		[Rect2(54, 60, 26, 20), .64, .47],
		[Rect2(54, 80, 44, 18), .76, .88],
		[Rect2(-95, -16, 74, 53), .32, .85],
		[Rect2(-96, -87, 242, 12), .17, 1.1],
		[Rect2(129, -15, 20, 136), .21, .94],
		[Rect2(20, 135, 110, 12), .27, 1.05],
		[Rect2(76, 58, 16, 9), .55, .57],
		# El fondo: yuyos bajos entre los talas, del playón al tajamar.
		[Rect2(-21, 10.6, 39, 55), .3, .7],
		[Rect2(-76, 37, 55, 29), .3, .7],
	]
	var por_celda := {}
	for z in zonas:
		var rect: Rect2 = z[0]
		var n := int(rect.get_area() * z[1])
		for i in n:
			var p := Vector2(
				azar.randf_range(rect.position.x, rect.end.x), azar.randf_range(rect.position.y, rect.end.y)
			)
			if ruido.get_noise_2dv(p) < -.25 and azar.randf() < .7:
				continue
			var choca := false
			for e in _evitar:
				if e.has_point(p):
					choca = true
					break
			if choca:
				continue
			var celda := Vector2i(floori(p.x / 24.0), floori(p.y / 24.0))
			if not por_celda.has(celda):
				por_celda[celda] = []
			var h: float = z[2] * azar.randf_range(.55, 1.15)
			var w := azar.randf_range(.6, 1.1)
			var t := Transform3D(
				Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(w, h, w)),
				Vector3(p.x, Relieve.altura(p.x, p.y) - .08, p.y)
			)
			var tono := azar.randf_range(.75, 1.15)
			var tinte := Color(tono * azar.randf_range(.95, 1.08), tono, tono * azar.randf_range(.85, 1.0))
			# El fondo se esquiva después de tirar los dados: el resto del campo queda sembrado igual que antes.
			if FONDO_CAJA.has_point(p):
				for e in _evitar_fondo:
					if e.has_point(p):
						choca = true
						break
				if choca:
					continue
			if Relieve.sin_pasto(p):
				continue
			# Enfrente, con el relieve, el pasto toma el verde de noviembre (relieve.verdor).
			por_celda[celda].append([t, tinte * Relieve.verdor(p)])
	for celda in por_celda:
		var lista: Array = por_celda[celda]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mata
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i][0])
			mm.set_instance_color(i, lista[i][1])
		var inst := MultiMeshInstance3D.new()
		inst.name = "pasto_%d_%d" % [celda.x, celda.y]
		inst.multimesh = mm
		inst.material_override = _pasto
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end = RANGO_PASTO
		add_child(inst)
		_celdas_pasto[celda] = lista.size()


func matas() -> int:
	var n := 0
	for c in _celdas_pasto:
		n += _celdas_pasto[c]
	return n


# --- El fondo: lo que tiene que estar antes de sembrar el pasto y de cerrar los lotes ---


## La huella del sendero y la de la leña, la tierra pelada del claro y de la entrada, el barro del tajamar,
## lo que el pasto esquiva y las paredes del contorno. El monte, las coberturas, la tranquerita y el agua
## los arman fondo.gd y tajamar.gd en sus sectores (turno.gd los monta después).
func _fondo() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1511
	var sendero: Array = Fondo.SENDERO.map(func(p): return Vector2(p.x, p.z))
	var vieja: Array = Fondo.HUELLA_VIEJA.map(func(p): return Vector2(p.x, p.z))
	# El sendero se camina seguido; la huella vieja está medio tapada: más angosta y a pedazos.
	caserio.huella(sendero, 1.25, false, false)
	caserio.huella(vieja, .7, false, false)
	for tira in [[sendero, 1.5], [vieja, 1.0]]:
		var puntos: Array = tira[0]
		var medio: float = tira[1]
		for i in puntos.size() - 1:
			var a: Vector2 = puntos[i]
			var b: Vector2 = puntos[i + 1]
			var n := ceili(a.distance_to(b) / 1.6)
			for k in n + 1:
				var p := a.lerp(b, float(k) / n)
				_evitar_fondo.append(Rect2(p - Vector2(medio, medio), Vector2(medio, medio) * 2.0))
	# La entrada, pisada, detrás de la tranquerita.
	_p(
		Vector3(Fondo.BOCA.x - .3, -.087, Fondo.BOCA.z + 1.6),
		Vector3(2.6, .03, 3.4),
		TIERRA,
		Basis(Vector3.UP, .2),
		"suelo"
	)
	_evitar_fondo.append(Rect2(Fondo.BOCA.x - 2.0, Fondo.BOCA.z - .2, 4.0, 4.0))
	# El claro: tierra pelada a manchones, con hojarasca en los bordes.
	var claro := Vector2(Fondo.CLARO.x, Fondo.CLARO.z + .6)
	for k in 70:
		var a := r.randf() * TAU
		var d := sqrt(r.randf()) * 3.4
		var p := claro + Vector2(cos(a) * d * 1.15, sin(a) * d * .85)
		var tam := Vector3(r.randf_range(1.1, 2.0), .03, r.randf_range(.9, 1.7))
		var tono: String = [TIERRA, "#463b2c", "#443a2c"][k % 3]
		_p(Vector3(p.x, -.089 + k * .0002, p.y), tam, tono, Basis(Vector3.UP, r.randf() * TAU), "suelo")
	_evitar_fondo.append(Rect2(claro - Vector2(5.2, 4.6), Vector2(10.4, 8.6)))
	Tajamar.orilla(self)
	# El contorno: paredes a lo largo de los bordes del fondo (el del playón ya tiene su alambrado).
	for b in BORDES:
		if b[2] == "borde_monte":
			_muro(b[0], b[1])
	# El borde del oeste, entre las dos orillas, cae en lo hondo: nadie llega, pero tampoco queda abierto.
	_muro(Vector2(-70, 44), Vector2(-70, 56))


# --- Topes, playón y clímax ---


func _topes() -> void:
	# La camioneta de la banquina (tareas.gd) se vuelve sólida solo cuando está.
	_camioneta = CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(4.9, 1.6, 1.8)
	_camioneta.shape = forma
	_camioneta.position = Vector3(-26, .8, -17.9)
	_camioneta.disabled = true
	_cuerpo.add_child(_camioneta)
	# Piso firme de todo lo caminable, un poco abajo del pastizal y de la ruta.
	var piso := StaticBody3D.new()
	piso.name = "piso_afueras"
	add_child(piso)
	for r in CAMINABLE:
		var col := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(r.size.x + 2, .2, r.size.y + 2)
		col.shape = b
		col.position = Vector3(r.get_center().x, -.15, r.get_center().y)
		piso.add_child(col)


## Saca la pared invisible del lado de la ruta: el playón se abre hacia afuera.
func _abrir_playon() -> void:
	for t in j.playa.get("topes"):
		# Los laterales terminan en el alambrado. Antes obligaban a salir al asfalto
		# para doblar hacia El Tala, incluso con la banquina completamente libre.
		if absf(absf(t.position.x) - 18.1) < .05:
			var lateral: CollisionShape3D = t.get_child(0)
			lateral.shape.size.z = 27.1
			lateral.position.z = .95
		if absf(t.position.z + 18.1) < .05 and absf(t.position.x) < .05:
			_tope_playon = t
	if _tope_playon:
		_tope_playon.collision_layer = 0


func dentro(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	if PLAYON.has_point(q):
		return true
	if laguna and laguna.en_agua(q):
		return false
	if Tajamar.HONDO.has_point(q):
		return false
	if relieve != null and relieve.cerrado(q):
		return false
	for r in CAMINABLE:
		if r.has_point(q):
			return true
	return relieve != null and relieve.dentro(q)


## Cuánto del alumbrado del pueblo llega a las paredes y al pasto: 1 con la red, 0 en el apagón. Lo llama
## la corriente; es un uniforme de los dos sombreadores, no una variante nueva.
func alumbrado(f: float):
	luz_red = clampf(f, 0.0, 1.0)
	for m in _alumbrados:
		m.set_shader_parameter("encendido", luz_red)


## Encierra a Nico en esas zonas: no lo deja salir de la unión y, si al pedirlo estaba afuera, lo trae al
## lugar libre más cercano de adentro (el director lo pide detrás de un fundido). Cada zona es un Rect2
## sobre X y Z del mundo o un pasillo [desde, hasta, radio] (dos Vector3 y los metros a cada lado). Con una
## lista vacía lo suelta. Lo pide el director al entrar a cada tramo.
func cerco(zonas: Array):
	_cerco = zonas
	_cerco_antes = INF
	_cerco_ultimo = j.nico.position
	if _cerco.is_empty():
		return
	var n: Vector3 = j.nico.position
	if fuera_del_cerco(n) > 0.0:
		var q := _lugar_en_cerco(n)
		j.nico.position = Vector3(q.x, n.y, q.y)
		j.nico.velocity = Vector3.ZERO
		_cerco_ultimo = j.nico.position


## Metros que le faltan a un punto para estar adentro del cerco. 0 si está adentro o no hay cerco.
func fuera_del_cerco(p: Vector3) -> float:
	if _cerco.is_empty():
		return 0.0
	var q := Vector2(p.x, p.z)
	return q.distance_to(_adentro(q))


## El punto del cerco más cercano a `q` (el mismo `q` si ya está adentro).
func _adentro(q: Vector2) -> Vector2:
	var mejor := q
	var lejos := INF
	for z in _cerco:
		var c := _en_zona(z, q)
		var d := q.distance_squared_to(c)
		if d < lejos:
			lejos = d
			mejor = c
	return mejor


func _en_zona(z, q: Vector2) -> Vector2:
	if z is Rect2:
		return q.clamp(z.position, z.end)
	var a := Vector2(z[0].x, z[0].z)
	var b := Vector2(z[1].x, z[1].z)
	var eje := Geometry2D.get_closest_point_to_segment(q, a, b)
	var radio: float = z[2]
	return q if q.distance_to(eje) <= radio else eje + (q - eje).normalized() * radio


## El centro de una zona, para arrimar hacia adentro a quien quedó contra algo.
func _centro_zona(z) -> Vector2:
	if z is Rect2:
		return z.get_center()
	return (Vector2(z[0].x, z[0].z) + Vector2(z[1].x, z[1].z)) * .5


## Dónde parar a Nico adentro del cerco: lo más cerca posible de `n`, con lugar para el cuerpo.
func _lugar_en_cerco(n: Vector3) -> Vector2:
	var q := Vector2(n.x, n.z)
	var borde := _adentro(q)
	var consulta := PhysicsShapeQueryParameters3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = .27
	capsula.height = 1.5
	consulta.shape = capsula
	consulta.collision_mask = 1
	var espacio := get_world_3d().direct_space_state
	# Primero hacia el centro de la zona que le queda más cerca y después hacia las demás.
	var zonas := _cerco.duplicate()
	zonas.sort_custom(func(a, b): return q.distance_squared_to(_en_zona(a, q)) < q.distance_squared_to(_en_zona(b, q)))
	for z in zonas:
		var desde := _en_zona(z, q)
		var centro := _centro_zona(z)
		var largo := desde.distance_to(centro)
		var pasos := maxi(1, ceili(largo / .5))
		for i in range(1, pasos + 1):
			var c := desde.move_toward(centro, minf(i * .5, largo))
			consulta.transform = Transform3D(Basis.IDENTITY, Vector3(c.x, 1.0, c.y))
			if espacio.intersect_shape(consulta, 1).is_empty():
				return c
	return borde


## Cada paso de física con cerco. Caminando no sale: lo que se pasó del borde vuelve al borde y resbala a
## lo largo. Si alguien lo dejó lejos, afuera (un salto, no un paso), no lo trae de un tirón: sólo puede
## acercarse, y lo que se aleje vuelve a donde estaba.
func _cercar(n: Vector3):
	if _cerco.is_empty():
		return
	var q := Vector2(n.x, n.z)
	var c := _adentro(q)
	var lejos := q.distance_to(c)
	if lejos < .005:
		_cerco_antes = 0.0
		_cerco_ultimo = n
		return
	if lejos <= PASO_DE_CERCO and (_cerco_antes < .005 or _cerco_antes == INF):
		var afuera := (q - c).normalized()
		var v: Vector3 = j.nico.velocity
		var sale := v.x * afuera.x + v.z * afuera.y
		if sale > 0.0:
			j.nico.velocity = v - Vector3(afuera.x, 0, afuera.y) * sale
		j.nico.position = Vector3(c.x, n.y, c.y)
		_cerco_antes = 0.0
		_cerco_ultimo = j.nico.position
	elif lejos > _cerco_antes + .001:
		j.nico.position = Vector3(_cerco_ultimo.x, n.y, _cerco_ultimo.z)
		j.nico.velocity = Vector3.ZERO
	else:
		_cerco_antes = lejos
		_cerco_ultimo = n


## Hay un cerco puesto: Nico no puede irse de donde está.
func cercado() -> bool:
	return not _cerco.is_empty()


func _aviso(clave: String, espera: float, dura := 4.0) -> void:
	if j.ui.modo != "" or j.lectura != "":
		return
	if _avisos.get(clave, 0.0) > _t:
		return
	_avisos[clave] = _t + espera
	j.hud.aviso(TEXTOS[clave], dura)


func _physics_process(dt: float) -> void:
	if j:
		_camion_mover(dt)
	if not j or not activo:
		return
	_t += dt
	_cercar(j.nico.position)
	var n: Vector3 = j.nico.position
	var q := Vector2(n.x, n.z)
	_camioneta.disabled = not j.tareas.camioneta.visible
	# Avisar antes de que Nico frene. Para repetir hay que alejarse de la punta.
	var salida := _distancia_salida(n)
	if salida > 20.0:
		_recordo_caja = false
	elif salida < 11.0 and not _recordo_caja and j.ui.modo == "" and j.lectura == "":
		_aviso("borde_pueblo" if n.z > 0 else "borde_ruta", 20.0)
		_recordo_caja = true
	# Lo que dice Nico contra el perímetro.
	for b in BORDES:
		var a: Vector2 = b[0]
		var c: Vector2 = b[1]
		var cerca := Geometry2D.get_closest_point_to_segment(q, a, c)
		if cerca.distance_to(q) < .95 and salida > 11.0:
			_aviso(b[2], 14.0)
			break
	_frenar(dt)


## El interior del shop, el mate y el mostrador. Solo cambia `visible` de las raíces: la lógica mira el
## `visible` de cada objeto, que no se toca. Lo suelto no se apaga con la raíz, porque ahí cuelga lo que
## Nico tiene en la mano: cada malla se corta sola a RANGO_SUELTOS de la cámara.
func _ocultar_interior(valor: bool) -> void:
	_lejos = valor
	for n in [j.local, j.mate, j.mostrador]:
		n.visible = not valor
	for m in j.objetos.find_children("*", "GeometryInstance3D", true, false):
		# En los perfiles bajos lo suelto ya trae un corte más corto (turno._detallar, meta `detalle`).
		var corto: float = m.get_meta("detalle", 0.0)
		m.visibility_range_end = (corto if corto > 0.0 else RANGO_SUELTOS) if valor else corto


## Metros que separan a `p` del rectángulo del playón (cero adentro).
func afuera_del_playon(p: Vector3) -> float:
	var dx := maxf(maxf(PLAYON.position.x - p.x, p.x - PLAYON.end.x), 0.0)
	var dz := maxf(maxf(PLAYON.position.y - p.z, p.z - PLAYON.end.y), 0.0)
	return Vector2(dx, dz).length()


func _process(dt: float) -> void:
	if not j:
		return
	if _todos_pendiente and j.ui.modo == "" and j.lectura == "":
		_todos_pendiente = false
		j.hud.aviso(TEXTOS.todos, 5.0)
	_lluvia_seguir()
	var c = j.clima
	var v: Vector3 = c.viento if c else Vector3.ZERO
	_pasto.set_shader_parameter("viento", Vector2(v.x, v.z) * .011)
	var rafaga: float = c.rafaga if c else 0.0
	_rueda.rotation.z += dt * (.6 + v.length() * .22)
	_hamaca.rotation.x = sin(_t * 1.4) * .12 * (.3 + rafaga) + v.z * .006 + impulso_hamaca
	# El televisor de la casa del fondo y los ojos de la lechuza.
	_tele_t -= dt
	if _tele and _tele_t <= 0.0:
		_tele_t = azar.randf_range(.08, .35)
		var b := azar.randf_range(.35, 1.0)
		_tele.material_override.albedo_color = Color(.45 * b, .6 * b, 1.0 * b)
	_parpadeo -= dt
	if _ojos:
		if _parpadeo <= 0.0:
			_ojos.visible = not _ojos.visible
			_parpadeo = .16 if not _ojos.visible else azar.randf_range(2.5, 7.0)
	# Afuera la vista llega más lejos: desde el pueblo, la estación es el faro.
	var n: Vector3 = j.nico.position
	var lejos := not PLAYON.grow(6.0).has_point(Vector2(n.x, n.z))
	j.nico.cam.far = 190.0 if lejos else 135.0
	# Desde el pueblo el shop es un punto entre la niebla: lo de adentro no se dibuja.
	var d := Vector2(n.x, n.z + 4.0).length()
	if _lejos and d < 58.0:
		_ocultar_interior(false)
	elif not _lejos and d > 62.0:
		_ocultar_interior(true)
	# Perros del pueblo que se ladran entre ellos cuando Nico anda por ahí.
	_ladridos -= dt
	if _ladridos <= 0.0:
		_ladridos = azar.randf_range(18, 40)
		if n.z > 30.0 and n.x > 20.0:
			j.sonido.play_fx("perro_lejos", Vector3(azar.randf_range(40, 105), 1, azar.randf_range(60, 115)))


# --- Hallazgos ---


func accion(id: String) -> bool:
	if chacra and id.begins_with("campo_"):
		return chacra.accion(id)
	if caserio and caserio.accion(id):
		return true
	if laguna and laguna.accion(id):
		return true
	if paseos and paseos.accion(id):
		return true
	if id == "pueblo_timbre":
		if _t - _ultimo_timbre >= 1.0:
			j.sonido.play_fx("inq_timbre_uno", Vector3(45.52, 1.38, 59.91))
			j.hud.aviso(
				(
					Copy.t("kiosco_timbre.timbre_otra")
					if _t - _ultimo_timbre < 8
					else Copy.t("kiosco_timbre.timbre_aviso")
				),
				3.0
			)
			_ultimo_timbre = _t
		return true
	if not TEXTOS.has(id) or not id.begins_with("af_"):
		return false
	var datos: Array = TEXTOS[id]
	if id in HALLAZGOS and not hallados.has(id):
		hallados[id] = true
		if j.dev:
			j.dev.anotar("hallazgo  /  %s  (%d/%d)" % [id, hallados.size(), HALLAZGOS.size()])
	if datos.size() > 2:
		j.sonido.play_fx("papel", j.nico.position + Vector3.UP)
		j.ver(id, datos[1], datos[2])
	else:
		j.hud.aviso(datos[1], 5.5)
	if id in HALLAZGOS and hallados.size() == HALLAZGOS.size() and not _avisos.has("todos"):
		_avisos["todos"] = INF
		get_tree().create_timer(6.0).timeout.connect(func(): _todos_pendiente = true)
	return true


func cuenta() -> String:
	return "%d/%d" % [hallados.size(), HALLAZGOS.size()]


## Para el guardado.
func estado() -> Array:
	return hallados.keys()


func restaurar(lista: Array) -> void:
	hallados.clear()
	for id in lista:
		if id in HALLAZGOS:
			hallados[id] = true
	_todos_pendiente = false
	if hallados.size() == HALLAZGOS.size():
		_avisos["todos"] = INF
	else:
		_avisos.erase("todos")
