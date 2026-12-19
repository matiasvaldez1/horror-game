extends Node3D
## Los planos fijos de los dos finales (docs/diseno/CINCO-DIAS-TECNICO.md §3.12). No se camina: se mira.
## Hay dos clases:
##   · con la cámara de Nico ("nico": true): Nico queda parado ahí. Es la única cámara que dibuja la capa
##     de culpa, así que el claro de ENTREGARSE va con ella;
##   · con cámara propia: el claro vacío, el auto gris, el patrullero al amanecer y la ruta de noche.
## Cada plano: "dur" segundos, "fov", "adentro" (cómo suena), "desde" y "hasta" como [posición de los ojos,
## hacia dónde mira]; "alba": el cielo aclara; "en": las coordenadas son del auto ("gris" o "movil");
## "prompt": ofrece un único verbo (_verbo()); "espera": no termina solo, lo suelta quien lo rodó
## (soltar()); "gira": [desde, hasta] la parte del plano en que la mirada pasa de un punto al otro.
## Con un prompt o una espera, la tecla de usar no saltea el plano: avisa con `pulsado`.
## pedir(verbo) es sólo el prompt, con la vista de Nico quieta: los tres golpes de HUIR.
##
## La utilería de los finales (lo que hay adentro del auto gris, el patrullero, el resplandor azul) se arma
## acá al montar, oculta: en pleno juego no se crea nada. Las balizas y el resplandor son material que
## brilla, sin ninguna luz.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")

const PLANOS := {
	# ENTREGARSE: el sendero de espaldas a Julián, el tala caído y el claro.
	"sendero_arriba":
	{
		"dur": 8.5,
		"fov": 62.0,
		"adentro": false,
		"nico": true,
		"desde": [Vector3(1.3, 1.62, 19.4), Vector3(-8.0, .7, 26.0)],
		"hasta": [Vector3(1.3, 1.62, 19.4), Vector3(-8.0, .7, 26.0)],
	},
	"tala":
	{
		"dur": 6.5,
		"fov": 62.0,
		"adentro": false,
		"nico": true,
		"desde": [Vector3(-7.75, 1.6, 30.1), Vector3(-7.0, .95, 34.0)],
		"hasta": [Vector3(-7.75, 1.6, 30.1), Vector3(-7.0, .95, 34.0)],
	},
	"claro":
	{
		"dur": 15.0,
		"fov": 60.0,
		"adentro": false,
		"nico": true,
		"prompt": true,
		"desde": [Vector3(-6.5, 1.56, 47.3), Vector3(-4.3, .6, 43.8)],
		"hasta": [Vector3(-6.5, 1.56, 47.3), Vector3(-4.3, .6, 43.8)],
	},
	# HUIR: el claro, vacío, desde la huella vieja; el auto gris con la puerta abierta.
	"claro_vacio":
	{
		"dur": 5.6,
		"fov": 58.0,
		"adentro": false,
		"desde": [Vector3(-6.9, 1.6, 36.8), Vector3(-4.6, .35, 44.6)],
		"hasta": [Vector3(-6.8, 1.6, 37.3), Vector3(-4.6, .35, 44.6)],
	},
	"auto_gris":
	{
		"dur": 9.0,
		"fov": 52.0,
		"adentro": false,
		"en": "gris",
		"prompt": true,
		"espera": true,
		"desde": [Vector3(-1.95, 1.52, .28), Vector3(.36, .9, -.36)],
		"hasta": [Vector3(-1.55, 1.44, .16), Vector3(.38, .92, -.4)],
	},
	# El último de cada final.
	"entrega":
	{
		"dur": 11.0,
		"fov": 56.0,
		"adentro": true,
		"en": "movil",
		"espera": true,
		"desde": [Vector3(.02, 1.2, .8), Vector3(-.9, 1.02, -8.0)],
		"hasta": [Vector3(.02, 1.2, .8), Vector3(-.6, 1.0, -8.0)],
	},
	"huida":
	{
		"dur": 24.0,
		"fov": 60.0,
		"adentro": true,
		"en": "gris",
		"espera": true,
		"gira": [.3, .42],
		"desde": [Vector3(-.39, 1.22, -.1), Vector3(-.2, 1.1, -8.0)],
		"hasta": [Vector3(-.39, 1.22, -.1), Vector3(.5, .78, -.5)],
	},
}
## Fundido a negro desde la vista de Nico, apertura del plano y cierre antes de los carteles.
const ENTRA := .8
const ABRE := 1.5
const CIERRA := 1.1
## La luz del alba sobre el Environment de la noche: fondo, ambiente y niebla.
const ALBA := {
	"background_color": Color("#56637a"),
	"ambient_light_color": Color("#b4bfd0"),
	"ambient_light_energy": .58,
	"fog_light_color": Color("#7b8899"),
}
## El patrullero, estacionado en el playón, de trompa a la casa de enfrente.
const MOVIL := Vector3(-8.5, 0, -7.5)
const MOVIL_MIRA := Vector3(-55.0, 0, -36.0)
const MOVIL_GUARDADO := Vector3(-8.5, -60.0, -7.5)
## El resplandor azul, entre los troncos, del lado de la estación visto desde el claro.
const RESPLANDOR := Vector3(-2.2, 1.6, 31.2)
## El auto gris en la ruta, de noche: de dónde a dónde va durante el plano, por la mano que va al oeste.
const RUTA := [Vector3(52.0, 0, -24.8), Vector3(-78.0, 0, -24.8)]
signal empezo(id: String)
signal pulsado(id: String)
signal terminado(id: String)
var j
var cam: Camera3D
var activo := false
var id := ""
var plano: Dictionary = {}
var t := 0.0
var fin := 0.0
var rodando := false
## Sólo el prompt, sin plano: la vista de Nico quieta (pedir()).
var pidiendo := false
var movil: Node3D
var resplandor: Node3D
var _azul: StandardMaterial3D
var nokio: Node3D
var _cosas: Node3D
var _pantalla: MeshInstance3D
var _llama: Label3D
var _sin_prompt := false
var _saltar := false
var _soltado := false
var _negro := false
var _mira := Vector3.ZERO
var _entorno: Environment
var _noche := {}
var _ocultos: Array[CanvasItem] = []
var _rotulo: Label
var _sub: Label
var _sub_t := 0.0


func montar(juego):
	j = juego
	cam = Camera3D.new()
	cam.near = .04
	cam.far = 135
	add_child(cam)
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			_entorno = n.environment
	j.ui.saltar_plano.connect(saltar)
	_armar()
	set_process(false)


# --- La utilería de los finales ---------------------------------------------------


func _armar():
	var g = j.g
	# El patrullero del destacamento: oculto hasta el amanecer de ENTREGARSE.
	movil = Autos.armar(g, "movil", j.playa._cristal())
	movil.name = "Patrullero"
	add_child(movil)
	# Guardado lejos del playón: sus piezas no entran al espejo de los charcos ni a ninguna cuenta.
	movil.position = MOVIL_GUARDADO
	var rumbo: Vector3 = MOVIL_MIRA - MOVIL
	movil.rotation.y = atan2(-rumbo.x, -rumbo.z)
	movil.get_node("Casco").collision_layer = 0
	for nodo in ["Faros", "Conductor", "Pasajeros"]:
		movil.get_node(nodo).hide()
	for foco in movil.find_children("*", "Light3D", true, false):
		foco.get_parent().remove_child(foco)
		foco.free()
	movil.hide()
	# El resplandor azul entre los troncos: una mancha blanda que brilla y late, sin luz. Los troncos y la
	# ramazón del tala la recortan.
	var mancha := GradientTexture2D.new()
	mancha.fill = GradientTexture2D.FILL_RADIAL
	mancha.fill_from = Vector2(.5, .5)
	mancha.fill_to = Vector2(1.0, .5)
	mancha.width = 64
	mancha.height = 64
	var caida := Gradient.new()
	caida.set_color(0, Color(.3, .5, 1.0, 1.0))
	caida.set_color(1, Color(.1, .22, 1.0, 0.0))
	caida.add_point(.5, Color(.16, .32, 1.0, .5))
	mancha.gradient = caida
	_azul = StandardMaterial3D.new()
	_azul.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_azul.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_azul.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_azul.albedo_texture = mancha
	_azul.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_azul.disable_fog = true
	var pano := QuadMesh.new()
	pano.size = Vector2(15.0, 8.0)
	var brillo := MeshInstance3D.new()
	brillo.name = "Resplandor"
	brillo.mesh = pano
	brillo.material_override = _azul
	brillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	brillo.position = RESPLANDOR
	add_child(brillo)
	resplandor = brillo
	resplandor.hide()
	g.precalentar(_azul, pano)
	# Lo que hay adentro del auto gris: los volantes en el asiento del acompañante, la foto del paredón
	# en el parasol y el Nokio que queda encima de los volantes.
	var gris: Node3D = j.acecho.auto()
	_cosas = Node3D.new()
	_cosas.name = "CosasDelFinal"
	gris.add_child(_cosas)
	for i in 5:
		var hoja: Node3D = j.local.afiche(
			"volante", .39 + (i % 2) * .012, .862 + i * .0035, -.36 - (i % 3) * .01, 0.0, .21, .297
		)
		hoja.reparent(_cosas, false)
		hoja.rotation = Vector3(-PI / 2, .08 * (i - 2), 0)
	var parasol: MeshInstance3D = g.box(_cosas, Vector3(.39, 1.33, -.62), Vector3(.36, .012, .15), "#2b2c2e")
	parasol.rotation.x = -1.2
	var foto: Node3D = j.local.afiche("foto_paredon", .39, 1.3, -.598, 0.0, .15, .1)
	foto.reparent(_cosas, false)
	foto.rotation = Vector3(-.36, PI, 0)
	nokio = Node3D.new()
	nokio.name = "Nokio"
	nokio.position = Vector3(.43, .886, -.36)
	nokio.rotation.y = .5
	_cosas.add_child(nokio)
	g.box(nokio, Vector3.ZERO, Vector3(.046, .018, .104), "#30353d")
	_pantalla = g.box(nokio, Vector3(0, .0095, -.02), Vector3(.034, .002, .03), "#bad093", false, 2.2)
	_llama = g.label(nokio, Copy.t("final.h_llamando"), Vector3(0, .0112, -.02), .027, "#182923")
	_llama.rotation.x = -PI / 2
	_llama.shaded = false
	_llama.hide()
	_pantalla.hide()
	nokio.hide()
	_cosas.hide()
	g.precalentar(_pantalla.material_override, _pantalla.mesh)


## El patrullero en el playón (el amanecer de ENTREGARSE) o guardado.
func poner_movil(valor: bool):
	movil.position = MOVIL if valor else MOVIL_GUARDADO
	movil.visible = valor


## Muestra u oculta lo que hay adentro del auto gris (los finales) y le abre la puerta.
func cosas_del_auto(valor: bool, puerta := false):
	_cosas.visible = valor
	nokio.visible = false
	_pantalla.visible = false
	_llama.visible = false
	var gris: Node3D = j.acecho.auto()
	gris.get_node("Puerta").rotation.y = -1.05 if puerta else 0.0


## La baliza gira: el resplandor late. `fase` son los segundos desde que apareció.
func latir(fase: float):
	var vuelta := .5 + .5 * sin(fase * 5.2)
	_azul.albedo_color = Color(1, 1, 1, .25 + .75 * vuelta * vuelta)


## El Nokio encima de los volantes, y si tiene la pantalla prendida («Mamá llamando…»).
func nokio_llama(visible_: bool, prendido: bool):
	nokio.visible = visible_
	_pantalla.visible = prendido
	_llama.visible = prendido


# --- Rodar ------------------------------------------------------------------------


func rodar(nuevo: String):
	cortar()
	if j.ui.instantaneo or not PLANOS.has(nuevo):
		empezo.emit(nuevo)
		terminado.emit(nuevo)
		return
	id = nuevo
	plano = PLANOS[id]
	activo = true
	rodando = false
	_saltar = false
	_soltado = false
	_sin_prompt = false
	_negro = j.direccion.velo.color.a > .9
	t = -ENTRA
	fin = plano.dur
	j.direccion.soltar()
	j.direccion.parar_fundidos()
	j.ui.plano()
	_ocultar_hud()
	set_process(true)


## Sólo el prompt, con la vista de Nico quieta. Cada pulsación avisa con `pulsado("")`. Con "" no ofrece
## nada (la vista sigue quieta): para el silencio de después. Termina con soltar().
func pedir(verbo: String):
	if activo:
		return
	if not pidiendo:
		pidiendo = true
		j.ui.plano()
		_ocultar_hud()
	_ofrecer(verbo)


## El reloj y el atajo no van sobre un plano.
func _ocultar_hud():
	for c in [j.hud.reloj, j.hud.atajo]:
		if c.visible:
			c.hide()
			_ocultos.append(c)


## Suelta un plano que espera (cierra en negro) o el prompt de pedir().
func soltar():
	if pidiendo:
		pidiendo = false
		_quitar_rotulo()
		_mostrar_hud()
		if j.ui.modo == "plano":
			j.ui.limpiar()
		return
	if activo and not _soltado:
		_soltado = true
		if rodando:
			fin = maxf(t, ABRE) + CIERRA


## Corta lo que hubiera, sin fundido ni aviso: al limpiar los finales.
func cortar():
	if pidiendo:
		soltar()
	if not activo:
		return
	activo = false
	rodando = false
	set_process(false)
	_restaurar()
	_quitar_rotulo()
	if j.ui.modo == "plano":
		j.ui.limpiar()


func saltar():
	if pidiendo:
		pulsado.emit("")
		return
	if not activo:
		return
	if plano.has("prompt") or plano.get("espera", false):
		if rodando and t >= ABRE:
			pulsado.emit(id)
		return
	_saltar = true
	if rodando:
		fin = minf(fin, t + CIERRA)


func _ofrecer(verbo: String):
	_quitar_rotulo()
	if verbo == "" or not is_instance_valid(j.ui.base):
		return
	_rotulo = j.hud.rotulo(j.ui.base, j.hud.tecla("usar") + verbo, Vector2(0, 520), Vector2(1152, 30), 17, true)
	_rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Una línea dicha durante un plano o un pedido: el renglón de abajo, esos segundos. La interfaz está
## vacía mientras tanto, así que el aviso de siempre no se vería.
func subtitulo(texto: String, segundos := 3.2):
	if is_instance_valid(_sub):
		_sub.queue_free()
	_sub = null
	if texto == "" or not is_instance_valid(j.ui.base) or j.ui.modo != "plano" or not j.hud.subtitulos:
		return
	_sub = j.hud.rotulo(j.ui.base, texto, Vector2(126, 548), Vector2(900, 56), 19, true)
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_t = segundos
	set_process(true)


## El único verbo que ofrece cada plano con prompt.
func _verbo() -> String:
	if id == "claro":
		return Copy.t("final.e_prompt_ayudar")
	return Copy.t("final.h_prompt_arrancar")


func _quitar_rotulo():
	if is_instance_valid(_rotulo):
		_rotulo.queue_free()
	_rotulo = null


## El prompt de un plano se va (ya se usó).
func sin_prompt():
	_sin_prompt = true
	_quitar_rotulo()


func _marco() -> Transform3D:
	match plano.get("en", ""):
		"gris":
			return j.acecho.auto().global_transform
		"movil":
			return movil.global_transform
	return Transform3D.IDENTITY


func _empezar():
	rodando = true
	j.sonido.set_inside(plano.adentro)
	if plano.get("alba", false) and _entorno:
		_noche.clear()
		for k in ALBA:
			_noche[k] = _entorno.get(k)
	var desde: Array = plano.desde
	_mira = _marco() * desde[1]
	if plano.get("nico", false):
		var n = j.nico
		var ojos: Vector3 = desde[0]
		n.position = Vector3(ojos.x, 0, ojos.z)
		n.velocity = Vector3.ZERO
		n.agachado = false
		n._bajar = 0.0
		n.cam.position = Vector3.UP * ojos.y
		n.cam.fov = plano.fov
		n.cam.current = true
		j.adentro = false
	else:
		cam.fov = plano.fov
		cam.current = true
	_encuadrar(0.0, 0.0)
	empezo.emit(id)


func _encuadrar(u: float, dt: float):
	var e := lerpf(u, smoothstep(0.0, 1.0, u), .6)
	if plano.has("gira"):
		e = smoothstep(plano.gira[0], plano.gira[1], u)
	var desde: Array = plano.desde
	var hasta: Array = plano.hasta
	var marco := _marco()
	var ojos: Vector3 = marco * desde[0].lerp(hasta[0], e)
	var mira: Vector3 = marco * desde[1].lerp(hasta[1], e)
	_mira = mira if dt <= 0.0 or plano.has("en") else _mira.lerp(mira, 1.0 - exp(-dt * 1.8))
	mira = _mira
	if plano.get("nico", false):
		var n = j.nico
		var rumbo: Vector3 = mira - ojos
		n.rotation.y = atan2(-rumbo.x, -rumbo.z)
		n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
		return
	cam.global_position = ojos
	cam.look_at(mira)


func _process(dt: float):
	if is_instance_valid(_sub):
		_sub_t -= dt
		if _sub_t <= 0.0:
			_sub.queue_free()
			_sub = null
	if not activo:
		if not is_instance_valid(_sub):
			set_process(false)
		return
	t += dt
	var velo := 0.0
	if t < 0.0:
		velo = 1.0 if _negro else 1.0 + t / ENTRA
		if not _negro:
			j.direccion.volumen(lerpf(0.0, -16.0, velo))
	elif not rodando:
		if _saltar:
			_cerrar()
			return
		_empezar()
	if rodando:
		var espera: bool = plano.get("espera", false) and not _soltado
		if espera and t > fin - CIERRA - .05:
			# Se queda en el último cuadro hasta que lo suelten.
			fin = t + CIERRA + .05
		if plano.has("prompt") and not _sin_prompt and not is_instance_valid(_rotulo) and t >= ABRE and not _soltado:
			_ofrecer(_verbo())
		var u := clampf(t / plano.dur, 0.0, 1.0)
		_encuadrar(u, dt)
		velo = maxf(1.0 - smoothstep(0.0, ABRE, t), smoothstep(fin - CIERRA, fin, t))
		var db := lerpf(-16.0, 0.0, smoothstep(0.0, ABRE + .4, t))
		j.direccion.volumen(minf(db, lerpf(0.0, -20.0, smoothstep(fin - CIERRA, fin, t))))
		if plano.get("alba", false) and _entorno:
			var luz := smoothstep(0.0, minf(plano.dur, 6.0), t)
			for k in ALBA:
				_entorno.set(k, _mezclar(_noche[k], ALBA[k], luz))
		if t >= fin:
			_cerrar()
			return
	j.direccion.oscurecer(velo)


func _mezclar(a, b, u: float):
	if a is Color:
		return a.lerp(b, u)
	return lerpf(a, b, u)


func _restaurar():
	if _entorno and not _noche.is_empty():
		for k in _noche:
			_entorno.set(k, _noche[k])
		_noche.clear()
	if cam.current:
		cam.current = false
		j.nico.cam.current = true
	j.nico.cam.fov = j.nico.campo_visual
	_mostrar_hud()


func _mostrar_hud():
	for c in _ocultos:
		if is_instance_valid(c):
			c.show()
	_ocultos.clear()


## Cierra en negro y queda en negro: lo que sigue (otro plano, una tarjeta) entra sobre él.
func _cerrar():
	var cual := id
	activo = false
	rodando = false
	set_process(false)
	j.direccion.oscurecer(1.0)
	_restaurar()
	_quitar_rotulo()
	j.sonido.set_inside(j.interior(j.nico.position))
	j.ui.limpiar()
	j.direccion.sonar(0.0, 2.5, .3)
	terminado.emit(cual)
