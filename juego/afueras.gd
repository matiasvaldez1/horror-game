extends Node3D
const Copy = preload("res://copy.gd")
## Las afueras de la estación: el campo de enfrente, la ruta caminable, el camino de tierra y el
## Paraje El Tala, un caserío de pocas cuadras al sudeste. Todo es estático y va en lotes por celda:
## una malla por celda de 40 m (más el suelo, las luces y el pasto en MultiMesh), así el campo entero
## cuesta pocas llamadas. Lo lejano se apaga con visibility_range y lo tapa la niebla.
##
## El norte es -Z. La ruta corre sobre X en Z=-23. El playón ocupa X ±18, Z -18..10.
## Lo caminable: la ruta y el campo de enfrente (X -95..150, Z -75..-16.6) y el campo del sudeste con
## el pueblo (X 18.4..130, Z -16.6..135). Afuera de eso hay alambrados, caballetes y topes.
##
## Desde las 03:12 la ruta se cierra otra vez: Nico no deja la estación sola.

## Lo que se lee afuera (textos en copy/textos.md, sección Afueras): [prompt, lo que dice Nico] o,
## para leer en pantalla, [prompt, título, texto]. Los bordes y avisos son un texto solo.
var TEXTOS := {
	# Hallazgos (cuentan para el contador).
	"af_walkman": [Copy.t("afueras.walkman.prompt"), Copy.t("afueras.walkman")],
	"af_diario": [Copy.t("afueras.diario.prompt"), Copy.t("afueras.diario.titulo"), Copy.t("afueras.diario")],
	"af_afiche": [Copy.t("afueras.afiche.prompt"), Copy.t("afueras.afiche")],
	"af_radio": [Copy.t("afueras.radio.prompt"), Copy.t("afueras.radio")],
	"af_pintadas": [Copy.t("afueras.pintadas.prompt"), Copy.t("afueras.pintadas")],
	"af_colillas": [Copy.t("afueras.colillas.prompt"), Copy.t("afueras.colillas")],
	"af_huellas": [Copy.t("afueras.huellas.prompt"), Copy.t("afueras.huellas")],
	"af_lechuza": [Copy.t("afueras.lechuza.prompt"), Copy.t("afueras.lechuza")],
	"af_pelota": [Copy.t("afueras.pelota.prompt"), Copy.t("afueras.pelota")],
	"af_remis": [Copy.t("afueras.remis.prompt"), Copy.t("afueras.remis")],
	# Carteles que se leen pero no cuentan.
	"af_pueblo": [Copy.t("afueras.pueblo.prompt"), Copy.t("afueras.pueblo")],
	"af_asfalto": [Copy.t("afueras.asfalto.prompt"), Copy.t("afueras.asfalto")],
	"af_basura": [Copy.t("afueras.basura.prompt"), Copy.t("afueras.basura")],
	"af_campo": [Copy.t("afueras.campo.prompt"), Copy.t("afueras.campo")],
	"af_lotes": [Copy.t("afueras.lotes.prompt"), Copy.t("afueras.lotes")],
	# Lo que dice Nico en los bordes.
	"borde": Copy.t("afueras.borde"),
	"borde_ruta": Copy.t("afueras.borde_ruta"),
	"borde_pueblo": Copy.t("afueras.borde_pueblo"),
	"borde_campo": Copy.t("afueras.borde_campo"),
	"climax": Copy.t("afueras.climax"),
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
## Etapas del clímax en las que Nico no sale del playón (desde las 03:12 hasta el final).
const CLIMAX := [
	"salto",
	"partida",
	"monitor",
	"regresa",
	"visita",
	"agua",
	"termo",
	"llamada",
	"perdida",
	"duda",
	"espera",
	"alarma",
	"golpes",
	"entrada",
	"refugio",
	"ayuda",
	"retirada",
	"planilla",
	"arqueo"
]
## Rectángulos caminables (x, z, ancho, largo) además del playón.
const CAMINABLE := [Rect2(-95, -75, 245, 58.4), Rect2(18.4, -16.6, 111.6, 151.6)]
const PLAYON := Rect2(-18, -18.1, 36, 28.2)
## Perímetro con lo que dice Nico al llegar: [desde, hasta, texto].
const BORDES := [
	[Vector2(-95, -75), Vector2(150, -75), "borde_campo"],
	[Vector2(-95, -75), Vector2(-95, -31.5), "borde"],
	[Vector2(150, -75), Vector2(150, -31.5), "borde"],
	[Vector2(-95, -31.5), Vector2(-95, -16.6), "borde_ruta"],
	[Vector2(150, -31.5), Vector2(150, -16.6), "borde_ruta"],
	[Vector2(130, -16.6), Vector2(130, 135), "borde"],
	[Vector2(18.4, 135), Vector2(130, 135), "borde_pueblo"],
	[Vector2(18.4, 10.1), Vector2(18.4, 135), "borde"],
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
var activo := true
## Para la prueba: fuerza el clímax sin tocar la historia.
var forzar_climax := false
var _lotes := {}
var _padres := {}
var _cubo_v := PackedVector3Array()
var _cubo_n := PackedVector3Array()
var _cuerpo := StaticBody3D.new()
var _tope_playon: StaticBody3D
var _camioneta: CollisionShape3D
var _pasto: ShaderMaterial
var _celdas_pasto := {}
var _evitar: Array[Rect2] = []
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
## El aviso de los diez queda acá hasta que no haya lectura ni pantalla abierta.
var _todos_pendiente := false
var _dist_antes := 0.0
var _ladridos := 25.0
var _t := 0.0
var _ultimo := Vector3.ZERO
var _iniciado := false
var _lejos := false
var _tele_t := 0.0
var _parpadeo := 4.0


func build(juego) -> void:
	j = juego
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
	for r in [
		Rect2(-20, -47.5, 7.5, 7),
		Rect2(18.5, -47.5, 6.5, 7),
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
	_pueblo()
	_plaza()
	_baldio()
	_camion_armar()
	_topes()
	_pasto_armar()
	_cerrar_lotes()
	_lluvia_armar()
	_faro()
	_abrir_playon()


# --- Lotes: cajas sueltas que terminan en una malla por celda ---


func _clave(pos: Vector3) -> String:
	return "k%d_%d" % [floori(pos.x / CELDA), floori(pos.z / CELDA)]


## Una caja de `size` en `pos`, girada por `base`. Sin clave va a la celda que le toca.
func _p(pos: Vector3, size: Vector3, color: String, base := Basis.IDENTITY, clave := "") -> void:
	if clave == "":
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
			for i in 36:
				v[k] = pos + base * (_cubo_v[i] * size)
				nr[k] = base * _cubo_n[i]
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
	_cuerpo.add_child(col)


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
	# Calle Los Talas, de tierra, desde la ruta hasta la tranquera del fondo.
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
	# Caballetes de Vialidad en las dos puntas de lo caminable.
	for punta in [[-93.0, 1.0], [148.0, -1.0]]:
		var x: float = punta[0]
		for z in [-25.6, -23.0, -20.4]:
			for d in [-.45, .45]:
				_t3(Vector3(x + d, 0, z - .9), Vector3(x, 1.1, z - .9), .06, "#7a7466")
				_t3(Vector3(x + d, 0, z + .9), Vector3(x, 1.1, z + .9), .06, "#7a7466")
			for k in 6:
				_p(Vector3(x, .95, z - .75 + k * .3), Vector3(.05, .22, .3), "#d9d4c4" if k % 2 == 0 else "#c2381f")
		_cartel("obras_banquina", Vector3(x, 0, -17.4), PI / 2 * punta[1], 1.35, 1)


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
	_tranquera(Vector3(47, 0, 135), 0.0, 0.0)
	_muro(Vector2(47, 135), Vector2(53, 135))
	# Puntas de la ruta: la niebla y los caballetes.
	_muro(Vector2(-95, -31.5), Vector2(-95, -16.6))
	_muro(Vector2(150, -31.5), Vector2(150, -16.6))
	_muro(Vector2(130, -16.6), Vector2(150, -16.6))
	_p(Vector3(50.6, 1.2, 135.2), Vector3(.48, .3, .03), "#55524a")
	_letrero("propiedad_privada", Vector3(50.6, 1.2, 135.18), PI)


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


func _estancia() -> void:
	for datos in [[-16.35, 6.6], [21.64, 5.4]]:
		var x: float = datos[0]
		var ancho: float = datos[1]
		var c := Vector3(x, 0, -44)
		_p(c + Vector3(0, 1.25, 0), Vector3(ancho, 2.5, 5.8), "#867862")
		_p(c + Vector3(0, .25, 2.91), Vector3(ancho, .5, .02), "#5d5243")
		_p(c + Vector3(0, 2.64, .1), Vector3(ancho + .6, .08, 6.6), CHAPA, Basis(Vector3.RIGHT, .06))
		_p(c + Vector3(-ancho * .32, .95, 2.92), Vector3(.9, 1.9, .04), "#2b241d")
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
	_letrero("pintada_vero", fondo + Vector3(.85, 1.2, -.003), adentro)
	_letrero("pintada_chiquito", fondo + Vector3(-.5, .95, -.002), adentro)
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
	c: Vector3, yaw: float, ancho: float, fondo: float, color: String, luces: bool, tejas := false, con_ventana := true
) -> Transform3D:
	var t := Transform3D(Basis(Vector3.UP, yaw), c)
	var alto := 2.7
	_pt(t, Vector3(0, alto * .5, 0), Vector3(ancho, alto, fondo), color)
	_pt(t, Vector3(0, .3, fondo * .5 + .01), Vector3(ancho + .02, .6, .02), "#4f4a42")
	if tejas:
		for d in [-1, 1]:
			_pt(
				t,
				Vector3(0, alto + .55, d * fondo * .26),
				Vector3(ancho + .5, .1, fondo * .6),
				"#6a3426",
				Basis(Vector3.RIGHT, .4 * d)
			)
		_pt(t, Vector3(0, alto + .3, 0), Vector3(ancho - .1, .6, fondo * .6), color)
	else:
		_pt(t, Vector3(0, alto + .08, .1), Vector3(ancho + .5, .08, fondo + .5), CHAPA, Basis(Vector3.RIGHT, .05))
	# Puerta, ventana con postigos y un umbral.
	var puerta := -ancho * .3
	_pt(t, Vector3(puerta, 1.0, fondo * .5 + .02), Vector3(.9, 2.0, .04), "#3a2b20")
	_pt(t, Vector3(puerta, .04, fondo * .5 + .3), Vector3(1.2, .08, .6), "#8a857b")
	# La puerta no se abre, pero se golpea (utileria.gd).
	_golpear(
		t, Vector3(puerta, 1.0, fondo * .5 + .15), Vector3(1.0, 2.0, .3), "ut_casa", Copy.t("utileria.casa.prompt")
	)
	var ventana := Vector3(ancho * .18, 1.45, fondo * .5 + .025)
	if not con_ventana:
		pass
	elif luces:
		_luz(t * ventana, Vector3(1.0, .8, .02), LUZ, t.basis)
		_pt(t, ventana + Vector3(0, 0, .015), Vector3(.04, .8, .02), "#3a2b20")
	else:
		_pt(t, ventana, Vector3(1.0, .8, .02), VIDRIO)
	for d in [-.75, .75] if con_ventana else []:
		_pt(t, ventana + Vector3(d, 0, .03), Vector3(.5, .86, .03), "#4d5a4a")
	_solido(t * Vector3(0, 1.4, 0), Vector3(ancho, 2.8, fondo), yaw)
	return t


## Área de utilería girada como la fachada: lo que no se abre y Nico igual prueba.
func _golpear(t: Transform3D, pos: Vector3, tam: Vector3, id: String, prompt: String) -> void:
	var a: Area3D = g.action(self, t * pos, tam, id, prompt)
	a.basis = t.basis


func _pueblo() -> void:
	# Al oeste de la calle principal: el almacén, una casa con luz y la de la radio.
	_almacen()
	_casa(Vector3(42, 0, 75), PI / 2, 7, 6, "#857b67", true)
	var radio := _casa(Vector3(42, 0, 89), PI / 2, 7, 6, "#6f776c", false, true)
	_radio(radio)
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
		_p(datos[0], datos[1], "#22301f")
		_solido(datos[0], datos[1])
	_p(Vector3(45.5, .9, 82), Vector3(.25, 1.8, 5.5), "#8f887a")
	_solido(Vector3(45.5, .9, 82), Vector3(.25, 1.8, 5.5))
	_p(Vector3(54.4, .5, 60), Vector3(.1, 1.0, .1), "#5b6062")
	_p(Vector3(54.4, 1.0, 60.12), Vector3(.06, .06, .25), "#5b6062")
	# Faroles en dos esquinas. El de la esquina de la plaza está quemado.
	_farol(Vector3(53.3, 0, 57.8), true)
	_farol(Vector3(91.8, 0, 97.6), true, 1.0)
	_farol(Vector3(53.3, 0, 97.8), false)
	# El afiche de Chiquito, otra copia, en el poste del farol.
	var hoja := QuadMesh.new()
	hoja.size = Vector2(.32, .42)
	var papel := MeshInstance3D.new()
	papel.mesh = hoja
	papel.material_override = j.local._papel("chiquito")
	papel.position = Vector3(53.3, 1.65, 57.69)
	papel.rotation = Vector3(0, PI, .04)
	papel.visibility_range_end = RANGO_LETRAS
	papel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(papel)
	# Ladridos lejanos de los perros del pueblo: suenan desde estos patios.
	_evitar.append(Rect2(36, 41, 62, 73))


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


func _almacen() -> void:
	var t := _casa(Vector3(41.5, 0, 62), PI / 2, 8, 7, "#a39a82", false, false, false)
	# Persiana metálica cerrada, el nombre pintado y una chapa de Cola-Coca oxidada.
	for k in 14:
		_pt(t, Vector3(1.2, .12 + k * .16, 3.53), Vector3(2.6, .13, .04), "#7b807c" if k % 2 else "#6b706d")
	_pt(t, Vector3(1.2, 2.38, 3.55), Vector3(2.8, .22, .12), "#53575a")
	_golpear(t, Vector3(1.2, 1.2, 3.7), Vector3(2.7, 2.3, .3), "ut_almacen", Copy.t("utileria.almacen.prompt"))
	_pt(t, Vector3(0, 2.95, 3.56), Vector3(7.6, .55, .04), "#c8bd9e")
	_letrero("almacen_primos", t * Vector3(0, 2.95, 3.582), PI / 2)
	# La chapa enlozada cuelga de una ménsula clavada en la pared, al lado de la puerta.
	_montaje(func(n: Node3D): g.mensula(n, t * Vector3(-3.35, 2.5, 3.6), .7, .13, PI / 2))
	_letrero("chapa_cola_coca", t * Vector3(-3.35, 2.1, 3.6), PI / 2)
	# El afiche electoral, pegado sobre la pared al lado de la persiana.
	_letrero("afiche_ramirez", t * Vector3(3.1, 1.5, 3.53), PI / 2)
	g.action(self, t * Vector3(3.1, 1.5, 3.7), Vector3(1.1, 1.3, .4), "af_afiche", TEXTOS.af_afiche[0])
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
	j.sonido._place("radio_muerta", pos, -17.0, 1.4, true)
	g.action(self, pos, Vector3(.6, .5, .6), "af_radio", TEXTOS.af_radio[0])


func _remis(t: Transform3D) -> void:
	# El auto del remís estacionado en la calle, de punta hacia la ruta.
	var a := Transform3D(Basis.IDENTITY, Vector3(52.1, 0, 86))
	_pt(a, Vector3(0, .62, 0), Vector3(1.7, .62, 4.4), "#2d3438")
	_pt(a, Vector3(0, 1.18, .2), Vector3(1.5, .5, 2.1), "#2d3438")
	for d in [-1, 1]:
		_pt(a, Vector3(.76 * d, 1.18, .2), Vector3(.02, .36, 1.8), VIDRIO)
		for z in [-1.35, 1.35]:
			var r: MeshInstance3D = g.cyl(self, a * Vector3(.8 * d, .3, z), .3, .2, "#141516", 10)
			r.rotation.z = PI / 2
			r.visibility_range_end = 70.0
	_pt(a, Vector3(0, 1.53, .2), Vector3(.7, .2, .22), "#e3dfcf")
	_letrero("remis_techo", a * Vector3(0, 1.53, .311), 0.0)
	_letrero("remis_techo", a * Vector3(0, 1.53, .089), PI)
	_pt(a, Vector3(-.5, .7, -2.21), Vector3(.32, .14, .02), "#cfc9b0")
	_pt(a, Vector3(.5, .7, -2.21), Vector3(.32, .14, .02), "#cfc9b0")
	_solido(Vector3(52.1, .8, 86), Vector3(1.8, 1.6, 4.4))
	# Chapa del frente de la casa.
	_pt(t, Vector3(-1.5, 1.75, 3.03), Vector3(1.52, .62, .03), "#4a4d4c")
	_letrero("remises_tala", t * Vector3(-1.5, 1.75, 3.047), -PI / 2)
	g.action(self, t * Vector3(-1.5, 1.6, 3.2), Vector3(.5, 1.0, 1.8), "af_remis", TEXTOS.af_remis[0])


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
		_p(Vector3(d, -1.0, 0), Vector3(.02, 2.0, .02), "#6b6f6c", Basis.IDENTITY, "hamaca")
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
	_pt(t, Vector3(0, 4.0, 3.5), Vector3(3.4, 1.0, .04), "#a8a291")
	_pt(t, Vector3(0, 5.2, 3.5), Vector3(.9, 1.4, .5), "#a8a291")
	_pt(t, Vector3(0, 6.2, 3.5), Vector3(.08, .7, .08), "#2c2c2c")
	_pt(t, Vector3(0, 6.35, 3.5), Vector3(.4, .08, .08), "#2c2c2c")
	_pt(t, Vector3(0, 1.2, 3.52), Vector3(1.3, 2.4, .04), "#4a3424")
	_golpear(t, Vector3(0, 1.2, 3.65), Vector3(1.4, 2.4, .3), "ut_capilla", Copy.t("utileria.capilla.prompt"))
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
	# El frente mira a +X (va hacia el este por la mano de la derecha).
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
	_p(Vector3(5.6, 3.55, 0), Vector3(.1, .08, 1.6), "#ffb34a", Basis.IDENTITY, "luz_camion")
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
	var afuera := not PLAYON.grow(-1.0).has_point(Vector2(n.x, n.z))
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
uniform vec3 pie : source_color = vec3(0.13, 0.15, 0.08);
uniform vec3 punta : source_color = vec3(0.46, 0.43, 0.26);
varying float alto;
varying vec3 tinte;
void vertex() {
	alto = 1.0 - UV.y;
	tinte = COLOR.rgb;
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
				Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(w, h, w)), Vector3(p.x, -.08, p.y)
			)
			var tono := azar.randf_range(.75, 1.15)
			por_celda[celda].append(
				[t, Color(tono * azar.randf_range(.95, 1.08), tono, tono * azar.randf_range(.85, 1.0))]
			)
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
		if absf(t.position.z + 18.1) < .05 and absf(t.position.x) < .05:
			_tope_playon = t
	if _tope_playon:
		_tope_playon.collision_layer = 0


func dentro(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	if PLAYON.has_point(q):
		return true
	for r in CAMINABLE:
		if r.has_point(q):
			return true
	return false


func climax() -> bool:
	if forzar_climax:
		return true
	var h = j.historia
	return h and h.activo and h.etapa in CLIMAX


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
	var n: Vector3 = j.nico.position
	var q := Vector2(n.x, n.z)
	_camioneta.disabled = not j.tareas.camioneta.visible
	# Desde las 03:12 el playón se cierra otra vez y, si Nico quedó afuera, solo puede volver.
	var en_playon := PLAYON.has_point(q)
	var cerrar := climax()
	if _tope_playon:
		_tope_playon.collision_layer = 1 if cerrar and en_playon else 0
	var lejos := afuera_del_playon(n)
	if not _iniciado:
		_iniciado = true
		_ultimo = n
		_dist_antes = lejos
	if cerrar and lejos > .5 and lejos > _dist_antes + .001:
		j.nico.position = Vector3(_ultimo.x, n.y, _ultimo.z)
		j.nico.velocity = Vector3.ZERO
		_aviso("climax", 6.0)
	else:
		_dist_antes = lejos
		_ultimo = n
	# Lo que dice Nico contra el perímetro.
	for b in BORDES:
		var a: Vector2 = b[0]
		var c: Vector2 = b[1]
		var cerca := Geometry2D.get_closest_point_to_segment(q, a, c)
		if cerca.distance_to(q) < .95:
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
		m.visibility_range_end = RANGO_SUELTOS if valor else 0.0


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
	_hamaca.rotation.x = sin(_t * 1.4) * .12 * (.3 + rafaga) + v.z * .006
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


## Para el guardado de las 03:12.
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
