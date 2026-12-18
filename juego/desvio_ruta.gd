extends Node3D
## Cruce en la segunda abertura del alambrado de Los Talas. El pueblo queda al sur (+Z).
## El ramal que sale a mano izquierda (+X) termina en una tranquera con candado.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
const CARTEL := Vector3(53.0, -.065, 31.5)
const LLAVERO := Vector3(82, -.058, 33)
const CLIO := Vector3(111, -.065, 33)
const TRANQUERA := Vector3(118, -.067, 33)
const ETAPAS := [
	"manana",
	"pueblo",
	"regreso",
	"siesta",
	"turno",
	"vial",
	"cartel",
	"relevo",
	"familia",
	"matrimonio",
	"clio",
	"ruben",
	"comprobar",
	"llamada",
	"buscar",
	"aviso",
	"amenaza",
	"decision",
	"salida",
	"amanecer"
]
const NEGRO := "#201f1d"
const HIERRO := "#50504b"
const NARANJA := "#f08628"
const PALO := "#514130"
const OXIDO := "#884b2d"

var j
var g
var colocado := false
var corregido := false
var recogido := false
var _etapa := ""
var _zonas := {}
var _barreras := {}
var _familia := false
var _matrimonio := false
var _autos := {}
var _poste := Node3D.new()
var _chapa := Node3D.new()
var _cartel := Node3D.new()
var _flecha := Node3D.new()
var _rastros := Node3D.new()
var _objeto := Node3D.new()
var _mano: Node3D
var _animacion: Tween
var _giro: Tween
var _baliza := 0.0
var _destello: Node3D
var _ripio := ShaderMaterial.new()
var _faroles := Node3D.new()
var casilla = preload("res://desvio_casilla.gd").new()


func montar(juego) -> void:
	j = juego
	g = j.g
	var lote := Node3D.new()
	add_child(lote)
	add_child(_faroles)
	_camino(lote)
	add_child(casilla)
	casilla.montar(j, _ripio)
	_zonas.merge(casilla.zonas)
	_tranquera(lote)
	g.fundir(lote, [], 20)
	_feria()
	_senal()
	_marcas()
	_objeto.position = LLAVERO
	add_child(_objeto)
	# Una cinta roja de llavero se reconoce aun desde la altura del asiento de la bici.
	_viga(_objeto, Vector3(.067, .006, 0), Vector3(.13, .006, -.17), .019, "#c9452a")
	_viga(_objeto, Vector3(.13, .006, -.17), Vector3(.28, .006, -.19), .019, "#c9452a")
	_viga(_objeto, Vector3(.28, .006, -.19), Vector3(.12, .006, -.11), .019, "#ad2a17")
	_llavero(_objeto)
	_zona(_objeto, "desvio_objeto", Vector3.UP * .12, Vector3(1.15, .38, 1.15))
	_auto("desvio_auto", "clio_abandonado", CLIO, -1.42)
	_auto("desvio_familia", "familia", Vector3(113.5, -.082, 24.6), -1.83)
	_auto("desvio_matrimonio", "matrimonio", Vector3(106.5, -.082, 26.9), -1.19)
	_destello = _autos.desvio_auto.get_node("Balizas")
	# La pintura del reflector se ve de lejos, los tornillos y las letras sólo al acercarse.
	for n in find_children("*", "GeometryInstance3D", true, false):
		if n.visibility_range_end == 0:
			n.visibility_range_end = 30 if n is Label3D else 95
	for n in find_children("*", "CollisionObject3D", true, false):
		_barreras[n] = n.collision_layer
	fase("")


func _zona(padre: Node3D, id: String, pos: Vector3, tam: Vector3):
	_zonas[id] = g.action(padre, pos, tam, id, texto(id))


func _activar(n: Node3D, activo: bool):
	n.visible = activo
	for b in _barreras:
		if n.is_ancestor_of(b):
			b.collision_layer = _barreras[b] if activo else 0


func fase(id: String):
	_etapa = id
	var i := ETAPAS.find(id)
	_activar(self, i >= 0)
	casilla.fase(id, i >= ETAPAS.find("relevo") and id != "amanecer")
	if i < 0:
		_cancelar_mano()
		set_process(false)
		return
	if i < ETAPAS.find("cartel"):
		colocado = false
	if i < ETAPAS.find("familia"):
		corregido = false
	if i < ETAPAS.find("buscar"):
		recogido = false
	if i >= ETAPAS.find("relevo"):
		colocado = true
	_activar(_cartel, i >= ETAPAS.find("cartel"))
	_faroles.visible = i >= ETAPAS.find("relevo") and id != "amanecer"
	_ripio.set_shader_parameter("mojado", smoothstep(7., 10., float(i)) if id != "amanecer" else .55)
	var cambiado := i >= ETAPAS.find("familia") and not corregido
	_girar(0.0 if colocado and not cambiado else (PI / 2 if colocado else PI), false)
	_chapa.visible = i >= ETAPAS.find("familia")
	_activar(_rastros, i >= ETAPAS.find("familia"))
	var clio := i >= ETAPAS.find("buscar") and not bool(j.desvio.datos.get("advertida", false))
	_activar(_objeto, clio and not recogido)
	_activar(_autos.desvio_auto, clio)
	_refrescar_autos()
	_actualizar_prompt()
	set_process(_autos.desvio_auto.visible)


func victimas(familia: bool, matrimonio: bool):
	_familia = familia
	_matrimonio = matrimonio
	if not _autos.is_empty():
		_refrescar_autos()


func _refrescar_autos():
	var noche := ETAPAS.find(_etapa) >= ETAPAS.find("buscar")
	_activar(_autos.desvio_familia, noche and _familia)
	_activar(_autos.desvio_matrimonio, noche and _matrimonio)


func _process(dt: float):
	_baliza = fmod(_baliza + dt, .93)
	_destello.visible = _baliza < .43


func instalar():
	colocado = true
	_girar(0, true)
	_actualizar_prompt()


func orientar(bien: bool):
	colocado = true
	corregido = bien
	_girar(0 if bien else PI / 2, true)
	_actualizar_prompt()


func _girar(angulo: float, animar: bool):
	if _giro and _giro.is_valid():
		if not animar and is_equal_approx(_flecha.get_meta("destino"), angulo):
			return
		_giro.kill()
	_flecha.set_meta("destino", angulo)
	if animar:
		j.sonido.play_fx("varilla", _cartel.global_position + Vector3.UP)
		_giro = create_tween()
		_giro.tween_property(_flecha, "rotation:z", angulo, .51).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_giro.tween_callback(func(): j.sonido.play_fx("clic", _cartel.global_position + Vector3.UP))
	else:
		_flecha.rotation.z = angulo


func recoger():
	if recogido or not _objeto.is_visible_in_tree():
		return
	recogido = true
	_activar(_objeto, false)
	j.sonido.play_fx("agarrar", LLAVERO)
	mostrar_llavero()


func mostrar_llavero():
	_cancelar_mano()
	_mano = Node3D.new()
	j.nico.cam.add_child(_mano)
	_llavero(_mano)
	_mano.rotation = Vector3(PI * .48, -.17, -.24)
	_mano.position = Vector3(.15, -.34, -.27)
	_animacion = create_tween()
	_animacion.tween_property(_mano, "position", Vector3(.07, -.035, -.26), .36).set_trans(Tween.TRANS_SINE)
	_animacion.tween_property(_mano, "rotation:z", .13, 1.62).set_trans(Tween.TRANS_SINE)
	_animacion.tween_property(_mano, "position", Vector3(.13, -.39, -.31), .35)
	_animacion.tween_callback(_mano.queue_free)


func _cancelar_mano():
	if _animacion and _animacion.is_valid():
		_animacion.kill()
	if is_instance_valid(_mano):
		_mano.queue_free()


func _actualizar_prompt():
	for id in _zonas:
		_zonas[id].set_meta("prompt", texto(id))


func texto(id: String) -> String:
	match id:
		"desvio_feria":
			return Copy.t("cruce.ver_aviso")
		"desvio_cartel":
			if not colocado:
				return Copy.t("cartel.accion_acomodar")
			if not corregido and ETAPAS.find(_etapa) >= ETAPAS.find("familia"):
				return Copy.t("cruce.accion_revisar")
			return Copy.t("cruce.accion_ver_flecha")
		"desvio_tranquera":
			return Copy.t("cantera.tranquera")
		"desvio_huellas":
			return Copy.t("cruce.accion_mirar_barro")
		"desvio_objeto":
			return Copy.t("busqueda.accion_recoger_llavero")
		"desvio_auto":
			return Copy.t("busqueda.accion_mirar_clio")
		"desvio_familia":
			return Copy.t("cantera.familia")
		"desvio_matrimonio":
			return Copy.t("cantera.matrimonio")
	return casilla.texto(id)


func accion(id: String) -> bool:
	if not visible or not _zonas.has(id) or _zonas[id].collision_layer == 0:
		return false
	if casilla.zonas.has(id):
		return casilla.accion(id)
	match id:
		"desvio_feria":
			var d = j.desvio
			var nota := Copy.t("cruce.aviso_dia")
			if _chapa.visible:
				nota = Copy.t("cruce.aviso_cambiado") if d.datos.has("feria_dia") else Copy.t("cruce.aviso_chapa")
			var clave := "feria_noche" if _chapa.visible else "feria_dia"
			if not d.datos.has(clave):
				d.datos[clave] = j.hud.reloj.text
				d.guardar()
			j.hud.aviso(nota, 5.)
		"desvio_tranquera":
			j.sonido.play_fx("chapa", TRANQUERA + Vector3.UP)
			j.hud.aviso(Copy.t("cantera.cerrada"), 4.0)
		"desvio_familia":
			j.hud.aviso(
				Copy.t("cantera.verde") if j.desvio.datos.get("evidencia", false) else Copy.t("casilla.familia_auto"),
				5.0
			)
		"desvio_matrimonio":
			j.hud.aviso(
				Copy.t("cantera.pareja") if j.desvio.datos.get("evidencia", false) else Copy.t("casilla.pareja_auto"),
				5.0
			)
		"desvio_objeto":
			recoger()
			j.hud.aviso(Copy.t("busqueda.aro_abierto"), 3.5)
		_:
			return false
	return true


## Viga rectangular entre dos puntos. El espesor de los alambres se exagera un poco para
## conservar su silueta a 324p.
func _viga(n: Node3D, a: Vector3, b: Vector3, espesor: float, color: String):
	var pieza: MeshInstance3D = g.box(n, (a + b) * .5, Vector3(espesor, espesor, a.distance_to(b)), color)
	pieza.quaternion = Quaternion(Vector3.BACK, (b - a).normalized())


func _obstaculo(n: Node3D, p: Vector3, tam: Vector3):
	var b := StaticBody3D.new()
	n.add_child(b)
	b.position = p
	g.shape(b, tam)


## El ripio usa una sola textura chica repetida a dos escalas. En las hondonadas se
## acumula agua al avanzar la tormenta. Los faroles se reflejan en la parte mojada.
func _material_ripio():
	var ruido := FastNoiseLite.new()
	ruido.seed = 3412
	ruido.frequency = .052
	var img := ruido.get_seamless_image(128, 128)
	img.generate_mipmaps()
	var shader := Shader.new()
	shader.code = """shader_type spatial;
uniform sampler2D ripio : filter_linear_mipmap, repeat_enable;
uniform float mojado;
varying vec2 suelo;
void vertex() {
	suelo = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}
void fragment() {
	float h = texture(ripio, suelo*vec2(.085,.165)).r;
	float grano = texture(ripio, suelo.yx*vec2(.84,.67)).r;
	float borde = abs(suelo.y - 33.);
	float agua = (1. - smoothstep(.32,.39,h+.13*(grano-.5))) * mojado;
	vec3 tierra = mix(vec3(.19,.145,.097), vec3(.49,.395,.27), .45*h+.55*grano);
	tierra *= 1. - .18*smoothstep(1.6,2.26,borde);
	ALBEDO = mix(tierra,vec3(.155,.192,.217),agua);
	ROUGHNESS = mix(.93,.28,agua);
	SPECULAR = .09+.5*agua;
	EMISSION = vec3(.064,.09,.13)*agua*(1.-.64*abs(dot(NORMAL,VIEW)));
}"""
	_ripio.shader = shader
	_ripio.set_shader_parameter("ripio", ImageTexture.create_from_image(img))


func _camino(n: Node3D):
	var azar := RandomNumberGenerator.new()
	azar.seed = 141106
	_material_ripio()
	g.box(n, Vector3(85.5, -.091, 33), Vector3(65.2, .046, 4.54), "#56432e").material_override = _ripio
	# Apartadero de tierra apisonada junto a la tranquera.
	g.box(n, Vector3(109, -.091, 26.7), Vector3(16.6, .028, 9.1), "#423829").material_override = _ripio
	for lado in [-1, 1]:
		for k in 65:
			var x := 53.5 + k
			var z: float = 33 + lado * azar.randf_range(2.16, 2.49)
			var p := Vector3(x, -.078, z)
			g.box(
				n,
				p,
				Vector3(azar.randf_range(.23, 1.48), .022, azar.randf_range(.23, .53)),
				"#4a3f30",
				false,
				0.0,
				azar.randf_range(-.32, .32)
			)
			if k % 3 == 0:
				g.box(n, p + Vector3(0, .02, -.28 * lado), Vector3(.19, .046, .14), "#706656", false, 0, x)
		# Alambrado roto del lado de la manga. Deja libre la entrada a los autos.
		var z: float = 33 + lado * 3.75
		for k in 15:
			var x := 58.0 + 4.0 * k
			if lado < 0 and x > 98:
				break
			var p := Vector3(x, .55, z)
			g.box(n, p, Vector3(.133, 1.33, .13), PALO).rotation.z = azar.randf_range(-.08, .08)
			var cinta := Vector3(.146, .072, .145)
			if k % 3 == 0:
				g.box(n, p + Vector3.UP * .44, cinta, "#cfbc8e")
			if k > 0 and not (lado < 0 and x == 98):
				for h in [.31, .58, .85]:
					var a := Vector3(x - 4, h, z)
					var medio := a + Vector3(2, -.08, 0)
					_viga(n, a, medio, .018, HIERRO)
					_viga(n, medio, a + Vector3.RIGHT * 4, .018, HIERRO)
		# Portillo del sereno entre los postes 94 y 98.
		if lado < 0:
			_obstaculo(n, Vector3(98, .55, z), Vector3(.15, 1.33, .15))
		var largo := 36.0 if lado < 0 else 56.0
		_obstaculo(n, Vector3(58 + largo / 2, .48, z), Vector3(largo, 1.25, .15))
	for x in [66, 81, 97, 114]:
		var p := Vector3(x, 0, 36.75)
		g.box(n, p + Vector3.UP * 2.39, Vector3(.168, 5, .168), "#634b36", true)
		g.box(n, p + Vector3.UP * 4.65, Vector3(.16, .14, .98), "#624f3a")
		for d in [-.37, .37]:
			g.box(n, p + Vector3(0, 4.75, d), Vector3(.075, .15, .075), "#aca492")
			if x != 66:
				var anterior := 66 if x == 81 else (81 if x == 97 else 97)
				var a := Vector3(anterior, 4.76, 36.75 + d)
				var b := Vector3(x, 4.76, 36.75 + d)
				var medio := (a + b) * .5 + Vector3.DOWN * .53
				_viga(n, a, medio, .026, NEGRO)
				_viga(n, medio, b, .026, NEGRO)
		if x != 97:
			_viga(n, p + Vector3.UP * 4.18, p + Vector3(0, 4.28, -1.45), .072, HIERRO)
			g.box(n, p + Vector3(0, 4.21, -1.42), Vector3(.46, .14, .53), HIERRO)
			g.box(_faroles, p + Vector3(0, 4.12, -1.42), Vector3(.37, .055, .45), "#ffcc8c", false, 1.55)
			g.light(_faroles, p + Vector3(0, 3.92, -1.42), "#ffbc70", 3.0, 10.8)
	# Mojones con reflector. Son la guía que queda cuando desde acá no se ve el empalme.
	for x in [58, 69, 76, 89, 99, 115]:
		for z in [30.42, 35.58]:
			g.box(n, Vector3(x, .36, z), Vector3(.115, .87, .13), "#b2a997")
			g.box(n, Vector3(x, .64, z), Vector3(.12, .12, .14), NEGRO)
			for s in [-1, 1]:
				g.box(
					n,
					Vector3(x + s * .063, .65, z),
					Vector3(.01, .071, .113),
					"#ffb641" if s == -1 else "#c03b21",
					false,
					.65
				)


func _tranquera(n: Node3D):
	var t := Node3D.new()
	t.position = TRANQUERA
	t.rotation.y = -PI / 2
	n.add_child(t)
	for s in [-1, 1]:
		g.box(t, Vector3(2.5 * s, .88, 0), Vector3(.24, 1.84, .24), PALO)
		g.box(t, Vector3(2.31 * s, .85, 0), Vector3(.118, 1.38, .12), OXIDO)
		for h in [.28, 1.34]:
			g.box(t, Vector3(2.5 * s, h, 0), Vector3(.262, .12, .262), HIERRO)
		for x in [3.75, 5.9, 8.05, 10.2]:
			var p := Vector3(x * s, .77, 0)
			g.box(t, p, Vector3(.16, 1.74, .17), PALO)
			for h in [.25, .67, 1.15]:
				_viga(t, Vector3((x - 2.15) * s, h, 0), Vector3(x * s, h, 0), .021, HIERRO)
		g.box(t, Vector3(s * 2.5, 1.58, .13), Vector3(.12, .14, .03), "#ca4629", false, .65)
	for h in [.24, .57, .90, 1.23, 1.48]:
		g.box(t, Vector3(0, h, 0), Vector3(4.6, .093, .093), "#845333")
	_viga(t, Vector3(-2.2, .25, .085), Vector3(2.2, 1.48, .085), .084, OXIDO)
	_obstaculo(t, Vector3(0, .82, 0), Vector3(20.5, 1.66, .22))
	g.box(t, Vector3(-.46, 1.22, .173), Vector3(1.53, .55, .034), "#ded2b5")
	g.box(t, Vector3(-.46, 1.34, .2), Vector3(1.49, .256, .021), "#802e20")
	g.label(t, Copy.t("cantera.privado"), Vector3(-.46, 1.34, .217), 1.32, "#f2e2cb")
	g.label(t, Copy.t("cantera.paso"), Vector3(-.46, 1.086, .2), 1.23, NEGRO)
	for i in 12:
		var c := Vector3(2.18 + .039 * i, 1.195 - .11 * sin(i * PI / 11), .16)
		g.box(t, c, Vector3(.055, .026 if i % 2 == 1 else .057, .03), "#73716a")
	g.box(t, Vector3(2.34, 1.011, .17), Vector3(.117, .125, .05), "#d4aa53")
	_zona(t, "desvio_tranquera", Vector3(0, .91, .09), Vector3(5.28, 1.81, .43))
	g.fundir(t, [], 20)


## La cooperadora clavó el aviso antes de que llegara el caballete.
## La chapa que tapa la dirección se reconoce por las franjas del desvío.
func _feria():
	add_child(_poste)
	_poste.position = Vector3(53.65, -.073, 28.55)
	_poste.rotation.y = -2.02
	g.box(_poste, Vector3(0, .88, 0), Vector3(.117, 2.02, .112), PALO)
	_obstaculo(_poste, Vector3(0, .88, 0), Vector3(.13, 1.91, .13))
	var aviso := Node3D.new()
	_poste.add_child(aviso)
	aviso.position = Vector3(0, 1.39, .087)
	aviso.rotation.z = -.048
	g.box(aviso, Vector3.ZERO, Vector3(1.08, .84, .052), "#826044")
	g.box(aviso, Vector3(0, .008, .028), Vector3(1.044, .792, .009), "#e5d3a5")
	for lado in [-1, 1]:
		g.box(aviso, Vector3(lado * .49, 0, .034), Vector3(.009, .742, .003), "#a34035")
		g.box(aviso, Vector3(0, lado * .367, .034), Vector3(.99, .009, .003), "#a34035")
		for y in [.339, -.34]:
			g.box(aviso, Vector3(lado * .46, y, .038), Vector3(.023, .021, .012), OXIDO)
	# Banderines recortados y la tira de papel escrita a mano.
	for i in 9:
		var x := (i - 4) * .096
		var y := .284 + x * x * .27
		var tinta: String = ["#a94032", "#427b90", "#bf862c"][i % 3]
		for k in 3:
			g.box(aviso, Vector3(x, y - k * .02, .036), Vector3(.071 - k * .022, .021, .004), tinta)
	g.label(aviso, Copy.t("cruce.feria"), Vector3(0, .129, .04), .88, "#933827", 0, g.mano)
	g.label(aviso, Copy.t("cruce.domingo"), Vector3(0, -.012, .04), .71, "#3b3a32")
	g.box(aviso, Vector3(0, -.21, .038), Vector3(.929, .21, .008), "#ebdfbf")
	g.label(aviso, Copy.t("cruce.derecho"), Vector3(0, -.207, .045), .825, "#1c4962", 0, g.mano)
	aviso.add_child(_chapa)
	_chapa.position = Vector3(.028, -.202, .057)
	_chapa.rotation.z = .073
	g.box(_chapa, Vector3.ZERO, Vector3(1.02, .256, .018), "#d4c7ac")
	for i in 5:
		g.box(_chapa, Vector3((i - 2) * .194, 0, .011), Vector3(.089, .228, .006), "#a53828").rotation.z = -.44
	for x in [-.465, .465]:
		g.box(_chapa, Vector3(x, 0, .017), Vector3(.025, .025, .02), HIERRO)
	_zona(aviso, "desvio_feria", Vector3(0, 0, .05), Vector3(1.10, .87, .19))
	g.fundir(aviso, [_chapa])
	g.fundir(_chapa)


func _senal():
	add_child(_cartel)
	_cartel.position = CARTEL
	_cartel.rotation.y = PI
	var c := _cartel
	for s in [-1, 1]:
		_viga(c, Vector3(.56 * s, .04, .37), Vector3(.56 * s, 1.55, 0), .075, HIERRO)
		_viga(c, Vector3(.56 * s, .04, -.37), Vector3(.56 * s, 1.55, 0), .075, OXIDO)
		g.box(c, Vector3(.56 * s, .06, 0), Vector3(.14, .106, .86), "#6a645c")
		g.box(c, Vector3(.58 * s, .13, -.32), Vector3(.42, .18, .31), "#9d906d", false, 0, .23 * s)
	g.box(c, Vector3(0, 1.16, .21), Vector3(1.51, 1.24, .075), HIERRO)
	g.box(c, Vector3(0, 1.16, .254), Vector3(1.49, 1.22, .023), NARANJA, false, .21)
	for s in [-1, 1]:
		g.box(c, Vector3(.7 * s, 1.16, .269), Vector3(.023, 1.16, .006), NEGRO)
		g.box(c, Vector3(0, 1.16 + s * .57, .269), Vector3(1.4, .02, .006), NEGRO)
		for h in [.64, 1.67]:
			g.box(c, Vector3(.646 * s, h, .276), Vector3(.031, .031, .019), HIERRO)
	g.label(c, Copy.t("cantera.vial"), Vector3(0, 1.54, .282), 1.08, NEGRO)
	# La flecha está sujeta por un bulón central. Desde la ruta, izquierda lleva al campo.
	c.add_child(_flecha)
	_flecha.position = Vector3(0, .977, .3)
	g.box(_flecha, Vector3(0, -.092, 0), Vector3(.136, .49, .033), NEGRO)
	for s in [-1, 1]:
		_viga(_flecha, Vector3(.26 * s, .022, 0), Vector3(0, .272, 0), .125, NEGRO)
	g.box(_flecha, Vector3(0, 0, .036), Vector3(.063, .063, .057), "#a19985")
	g.box(c, Vector3(0, .39, .305), Vector3(1.55, .189, .07), "#e5dac0")
	for k in 7:
		g.box(c, Vector3(-.64 + k * .214, .39, .345), Vector3(.108, .178, .014), "#ad3821").rotation.z = -.44
	g.light(c, Vector3(.32, 1.87, .83), "#ffd38d", .65, 3.45)
	# Sobre el empalme, el faro del caballete alumbra la primera curva de las marcas.
	g.light(_faroles, Vector3(54.4, 1.48, 32.55), "#edb977", 1.5, 6.45)
	g.box(c, Vector3(-.58, 1.81, .21), Vector3(.187, .093, .17), NEGRO)
	g.box(c, Vector3(-.58, 1.924, .21), Vector3(.14, .14, .14), "#ffa338", false, 1.6)
	_obstaculo(c, Vector3(0, .885, .115), Vector3(1.52, 1.79, .63))
	_zona(c, "desvio_cartel", Vector3(0, 1.07, .119), Vector3(1.72, 1.94, .79))
	g.fundir(c, [], 6)
	g.fundir(_flecha)


func _marcas():
	add_child(_rastros)
	# La rodada muerde la esquina y sigue justo por el medio del carril.
	for s in [-1.0, 1.0]:
		var radio := 4 + .71 * float(s)
		var a := Vector3(54.7 - radio, -.055, 29)
		for i in range(1, 13):
			var t := PI / 2 * i / 12
			var b := Vector3(54.7 - cos(t) * radio, -.055, 29 + sin(t) * radio)
			_rodada(a, b)
			a = b
		for i in 28:
			var b := Vector3(56.7 + 2 * i, -.055, 33 + s * .71 + .075 * sin(.6 * i))
			_rodada(a, b)
			a = b
	_zona(_rastros, "desvio_huellas", Vector3(58, .05, 33), Vector3(6.5, .32, 2.88))
	# El mismo uso de mirar huellas cubre la curva, el tramo recto y las pisadas junto al Clio.
	for tramo in [
		[50.7, 29.35, 2.5, 2.6],
		[52.6, 32.2, 4.4, 2.85],
		[70, 33, 17.5, 2.62],
		[94.5, 33, 19.0, 2.62],
		[109.5, 30.1, 3.45, 3.1]
	]:
		var uso: Area3D = _zonas.desvio_huellas
		var caja := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(tramo[2], .16, tramo[3])
		caja.shape = forma
		caja.position = Vector3(tramo[0], -.01, tramo[1]) - uso.position
		uso.add_child(caja)
	for k in 8:
		var punto := Vector3(110.75 - k * .34, -.043, 31.55 - k * .41 + .124 * (-1 if k % 2 == 0 else 1))
		g.mancha(_rastros, punto, Vector2(.162, .31), "#20180f", "pisada", k, .65)
	g.fundir(_rastros, [], 16)


func _rodada(a: Vector3, b: Vector3):
	var paso := b - a
	var tramo: MeshInstance3D = g.box(_rastros, (a + b) * .5, Vector3(.158, .008, paso.length() + .004), "#30251b")
	tramo.rotation.y = atan2(paso.x, paso.z)
	for i in 3:
		var marca: MeshInstance3D = g.box(_rastros, a.lerp(b, (i + .3) / 3), Vector3(.129, .012, .044), "#211b15")
		marca.rotation.y = tramo.rotation.y + .42


func _auto(id: String, modelo: String, posicion: Vector3, yaw: float):
	var n: Node3D = Autos.armar(g, modelo, j.playa._cristal())
	_autos[id] = n
	add_child(n)
	n.position = posicion
	n.rotation.y = yaw
	_zona(n, id, Vector3(0, .83, 0), Vector3(2.12, 1.67, 4.7))
	if id == "desvio_auto":
		# Un reflejo intermitente y local sobre el barro, sin tocar el cielo ni el brillo del HUD.
		g.light(n.get_node("Balizas"), Vector3(.4, .52, 2.32), "#ff6d18", 1.54, 3.25)


func _llavero(n: Node3D):
	# Acrílico ovalado, aro abierto y silueta azul de un delfín. Todo sobre el plano XZ.
	var disco: MeshInstance3D = g.cyl(n, Vector3.ZERO, .05, .012, "#f2dd95", 16)
	disco.scale.z = .032
	disco.material_override = g.material("#f2dd95", .48)
	for k in 10:
		var a := k * .56
		var b := a + .56
		_viga(
			n,
			Vector3(.064 + .018 * cos(a), 0, .018 * sin(a)),
			Vector3(.064 + .018 * cos(b), 0, .018 * sin(b)),
			.004,
			"#c4c8cb"
		)
	var color := "#2c617f"
	g.box(n, Vector3(0, .0069, -.005), Vector3(.038, .003, .012), color)
	g.box(n, Vector3(-.019, .007, -.001), Vector3(.017, .003, .011), color, false, 0, .44)
	g.box(n, Vector3(-.029, .007, .005), Vector3(.012, .003, .005), color, false, 0, .39)
	g.box(n, Vector3(.004, .007, -.011), Vector3(.01, .003, .011), color, false, 0, -.56)
	g.box(n, Vector3(.02, .007, 0), Vector3(.015, .003, .008), color, false, 0, -.63)
	g.box(n, Vector3(.029, .007, .002), Vector3(.01, .003, .014), color, false, 0, .47)
	var letra: Label3D = g.label(n, Copy.t("cantera.mdp"), Vector3(0, .01, .014), .056, NEGRO)
	letra.rotation.x = -PI / 2
	g.fundir(n)
