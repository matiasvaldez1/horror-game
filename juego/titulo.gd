extends Node3D
## Planos de la portada. Cámara propia, cortes a negro y un auto que pasa por la ruta.
## También el plano de entrada a la noche: después del relato, Nico cruza el playón bajo la lluvia hacia
## el vidrio donde lo espera Sergio, y la imagen se funde en sus ojos detrás del mostrador.
## Sin ventana no arma nada: las pruebas no ven ni la cámara ni el auto (la entrada queda en un fundido).

const Carga = preload("res://carga.gd")
const PLANOS := [
	# Arranca a la derecha del poste de luz de x = -16: a dos metros de la lente partía el cuadro en dos.
	{
		"id": "exterior",
		"dur": 17.0,
		"fov": 34.0,
		"adentro": false,
		"desde": [Vector3(-15.4, 1.6, -32.0), Vector3(-4.6, 2.4, -12.0)],
		"hasta": [Vector3(-13.0, 1.65, -32.0), Vector3(-2.8, 2.4, -12.0)]
	},
	{
		"id": "surtidores",
		"dur": 15.0,
		"fov": 30.0,
		"adentro": false,
		# A ras del piso, de costado a los surtidores.
		"desde": [Vector3(-8.6, .55, -10.8), Vector3(0.0, 1.2, -9.4)],
		"hasta": [Vector3(-8.0, .65, -10.2), Vector3(0.4, 1.3, -9.2)]
	},
	{
		"id": "nico",
		"dur": 17.0,
		"fov": 36.0,
		"adentro": false,
		"nico": true,
		# Desde el segundo paño, el neón no tapa la cara de Nico cuando se agacha.
		# Un poco más alto y mirando más arriba: la bici de Nico queda debajo del cuadro.
		"desde": [Vector3(5.3, 1.85, -6.7), Vector3(3.75, 1.3, -1.8)],
		"hasta": [Vector3(4.6, 1.82, -6.7), Vector3(3.72, 1.3, -1.8)]
	},
	{
		"id": "auto",
		"dur": 15.0,
		"fov": 40.0,
		"adentro": false,
		"auto": true,
		# Desde la banquina del playón, a seis metros del carril: el auto pasa entero y con sus faros.
		"desde": [Vector3(-18.0, 1.5, -15.4), Vector3(-2.0, 1.1, -27.0)],
		"hasta": [Vector3(-18.0, 1.55, -15.4), Vector3(-2.8, 1.1, -26.6)]
	},
	{
		"id": "mostrador",
		"dur": 15.0,
		"fov": 36.0,
		"adentro": true,
		"desde": [Vector3(-3.1, 1.55, 4.35), Vector3(-2.3, 1.2, 1.0)],
		"hasta": [Vector3(-2.8, 1.5, 4.1), Vector3(-2.2, 1.2, 1.0)]
	},
	{
		"id": "retornables",
		"dur": 15.0,
		"fov": 40.0,
		"adentro": false,
		"desde": [Vector3(13.55, 1.22, 5.9), Vector3(13.05, .87, 9.25)],
		"hasta": [Vector3(13.05, 1.1, 6.1), Vector3(12.85, .82, 9.25)]
	},
]
const CORTE := .9
## Desde la banquina, detrás de Nico: la estación prendida en el medio de la lluvia.
const ENTRADA := {
	"id": "entrada",
	"dur": 9.5,
	"fov": 40.0,
	"adentro": false,
	"desde": [Vector3(-4.5, 1.6, -19.8), Vector3(-.7, 1.5, -6.2)],
	"hasta": [Vector3(-3.7, 1.6, -18.5), Vector3(-.5, 1.45, -6.0)]
}
const LLEGADA := [Vector3(-3.0, 0, -16.2), Vector3(-1.5, 0, -9.6), Vector3(-.3, 0, -5.5)]
## Apertura desde el negro del relato y fundido final hacia los ojos de Nico.
const ABRE := 1.8
const CIERRA := 1.0
var entrando := false
## Mientras calentar() recorre los planos detrás de la carga, la portada no mueve la cámara.
var _calentando := false
var _fin := 0.0
var _saltar := false
var _ocultos: Array[CanvasItem] = []
var j
var cam: Camera3D
var activo := false
var listo := false
var indice := -1
var t := 0.0
var negro: StandardMaterial3D
var coche: Node3D
var ruedas: Array[Node3D] = []
var motor: AudioStreamPlayer3D
var gotas: CPUParticles3D
var foco: SpotLight3D
## Objetos sueltos que la portada congeló. Tiemblan apenas sobre el mostrador y cada temblor
## obliga a redibujar la sombra del fluorescente: en la portada nadie los toca.
var quietos: Array[RigidBody3D] = []


func montar(juego):
	j = juego
	if DisplayServer.get_name() == "headless":
		return
	listo = true
	cam = Camera3D.new()
	cam.near = .04
	cam.far = 135
	add_child(cam)
	_cortina()
	_auto(j.g)
	_lluvia()
	# Luz del patio, dirigida a los cajones sin iluminar el otro lado de la casilla.
	foco = SpotLight3D.new()
	add_child(foco)
	foco.position = Vector3(11.7, 2.5, 8.7)
	foco.look_at(j.tareas.RETORNABLES + Vector3.UP * .62)
	foco.light_color = Color("#e9c98a")
	foco.light_energy = 0.0
	foco.spot_angle = 65.0
	foco.spot_range = 6.0
	foco.spot_attenuation = 1.35
	j.ui.aceptada.connect(_aceptar)
	j.ui.saltar_plano.connect(func(): _saltar = entrando)
	hide()
	set_process(false)


# Un plano negro pegado a la lente hace los fundidos sin tocar la interfaz. Va apenas pasado el plano cercano
# y sin `no_depth_test`: nada de los planos queda tan cerca, y así comparte sombreador con lo transparente.
func _cortina():
	var q := QuadMesh.new()
	q.size = Vector2(4, 4)
	negro = StandardMaterial3D.new()
	negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	negro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	negro.render_priority = 100
	negro.albedo_color = Color(0, 0, 0, 1)
	var tapa := MeshInstance3D.new()
	tapa.mesh = q
	tapa.material_override = negro
	tapa.position = Vector3(0, 0, -.05)
	tapa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(tapa)


# Un sedán oscuro cualquiera. Viaja por el carril cercano hacia -X.
func _auto(g):
	coche = Node3D.new()
	add_child(coche)
	coche.rotation.y = -PI / 2
	g.box(coche, Vector3(0, .62, 0), Vector3(1.7, .56, 4.3), "#3b3f44")
	g.box(coche, Vector3(0, 1.08, -.15), Vector3(1.5, .44, 2.1), "#2c3034")
	g.box(coche, Vector3(0, 1.08, -.15), Vector3(1.52, .32, 1.9), "#0b0f12")
	# Parabrisas, luneta, parrilla y paragolpes del sedán noventoso.
	for lado in [-1, 1]:
		g.box(coche, Vector3(0, 1.085, -.15 + lado * 1.055), Vector3(1.38, .31, .02), "#101a20")
		g.box(coche, Vector3(0, .43, lado * 2.155), Vector3(1.72, .13, .09), "#181b1e")
	g.box(coche, Vector3(0, .68, 2.155), Vector3(.69, .16, .02), "#131819")
	for x in [-.78, .78]:
		g.box(coche, Vector3(signf(x) * .764, 1.08, -.24), Vector3(.02, .35, .09), "#373c42")
		for z in [-1.35, 1.35]:
			var eje := Node3D.new()
			coche.add_child(eje)
			eje.position = Vector3(x, .27, z)
			ruedas.append(eje)
			g.cyl(eje, Vector3.ZERO, .3, .2, "#0e0f10", 12).rotation.z = PI / 2
			g.cyl(eje, Vector3(signf(x) * .104, 0, 0), .16, .012, "#666b6a", 10).rotation.z = PI / 2
		g.box(coche, Vector3(x * .75, .68, 2.16), Vector3(.42, .18, .04), "#fff6d8", false, 5.0)
		g.box(coche, Vector3(x * .75, .7, -2.16), Vector3(.34, .12, .03), "#ff2a1a", false, 2.0)
		var haz := SpotLight3D.new()
		haz.position = Vector3(x * .75, .7, 2.3)
		haz.rotation.y = PI
		haz.rotation.x = -.06
		haz.light_color = Color("#ffe6b0")
		haz.light_energy = 5.0
		haz.spot_range = 26.0
		haz.spot_angle = 28.0
		coche.add_child(haz)
	# La luz de cola apunta al asfalto detrás del coche. La portada comparte el cupo
	# de luces omnidireccionales con la estación, incluido el neón de la vidriera.
	var cola := SpotLight3D.new()
	cola.position = Vector3(0, .7, -2.6)
	cola.rotation.x = -.55
	cola.light_color = Color("#ff3a24")
	cola.light_energy = .8
	cola.spot_angle = 68.0
	cola.spot_range = 3.0
	cola.spot_attenuation = 1.35
	coche.add_child(cola)
	g.fundir(coche)
	motor = AudioStreamPlayer3D.new()
	motor.stream = load("res://sonidos/camion.wav")
	motor.bus = "Efectos"
	motor.volume_db = -9.0
	motor.unit_size = 14.0
	motor.max_distance = 120.0
	motor.pitch_scale = 1.0
	coche.add_child(motor)
	coche.hide()


func _lluvia():
	gotas = CPUParticles3D.new()
	gotas.local_coords = true
	gotas.amount = 700
	gotas.lifetime = .61
	gotas.preprocess = .62
	gotas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	gotas.emission_box_extents = Vector3(7, .05, 7)
	gotas.direction = Vector3(-.08, -1, .03)
	gotas.spread = 1.1
	gotas.initial_velocity_min = 9
	gotas.initial_velocity_max = 11
	gotas.gravity = Vector3.DOWN * 2.0
	var m := BoxMesh.new()
	m.size = Vector3(.008, .165, .008)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(.56, .69, .74, .21)
	m.material = mat
	gotas.mesh = m
	gotas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gotas)


## La entrada de la portada (el tubo que prende y tres cuerdas lejos), el toque al moverse y la llave al
## elegir. herramientas/sonidos_menu.py.
var sintonia: AudioStreamPlayer
var _perilla: AudioStreamPlayer
var _aceptar_fx: AudioStreamPlayer
var _inicio_pendiente := false
var _opcion := -1
var _ficha := ""
var _rebote := 0.


func _sonido(id: String) -> AudioStreamPlayer:
	var voz := AudioStreamPlayer.new()
	voz.stream = j.sonido._clip(id)
	voz.bus = j.sonido.canal_de(id)
	voz.volume_db = j.sonido.GAIN[id]
	add_child(voz)
	return voz


func _aceptar(_i: int):
	if activo and j.ui.modo == "inicio" and not j.carga:
		_aceptar_fx.play()
		_rebote = .09


func _mando(dt: float):
	# No se gasta la cortina durante la precarga. El mando responde desde el primer cuadro.
	if j.carga or j.ui.modo != "inicio":
		return
	_rebote = maxf(0., _rebote - dt)
	if _inicio_pendiente:
		_inicio_pendiente = false
		sintonia.play()
	elif _rebote <= 0.:
		if j.ui.ficha != _ficha:
			_aceptar(0)
		elif j.ui.seleccion != _opcion:
			_perilla.play()
			_rebote = .055
	_opcion = j.ui.seleccion
	_ficha = j.ui.ficha


func empezar():
	if not listo:
		return
	if not sintonia:
		sintonia = _sonido("portada_entrada")
		_perilla = _sonido("menu_mover")
		_aceptar_fx = _sonido("menu_elegir")
		_aceptar_fx.process_mode = PROCESS_MODE_ALWAYS
		sintonia.process_mode = PROCESS_MODE_ALWAYS
	_inicio_pendiente = true
	activo = true
	j.actualizar_detalle()
	show()
	set_process(true)
	cam.current = true
	for b in j.objetos.lista:
		if b.freeze or b == j.objetos.mano:
			continue
		b.freeze = true
		quietos.append(b)
	indice = -1
	_siguiente()


## Detrás de la pantalla de carga, cada plano con lo que se prende en él (el auto con sus faros, la luz
## del patio, la lluvia y el relámpago a cero): lo que compilaba en plena portada congelaba la imagen
## entre 100 y 575 ms (medicion/capturas_portada.gd --tirones). Deja todo como estaba.
func calentar(carga) -> void:
	if not listo:
		return
	var antes: Camera3D = j.vista.get_camera_3d()
	_calentando = true
	cam.current = true
	show()
	gotas.visible = true
	foco.light_energy = 2.2
	for rayo in [false, true]:
		Carga.anotar("titulo.calentar.rayo" if rayo else "titulo.calentar.planos")
		j.clima.calentar_rayo(rayo)
		for i in PLANOS.size():
			var p: Dictionary = PLANOS[i]
			cam.fov = p.fov
			j.sonido.set_inside(p.adentro)
			if p.get("auto", false):
				coche.show()
			# El auto, en cada tramo de su pasada: sus faros alumbran cosas distintas según dónde va.
			var tramos: Array = [100.0, 60.0, 35.0, 20.0, 5.0, -10.0, -40.0] if p.get("auto", false) else [0.0]
			for u in [0.0, .5, 1.0]:
				_encuadrar_plano(p, u)
				negro.albedo_color.a = 0.0
				for x: float in tramos:
					coche.position.x = x
					await RenderingServer.frame_post_draw
			coche.hide()
			if carga:
				carga.avance(.985)
	j.clima.calentar_rayo(false)
	foco.light_energy = 0.0
	negro.albedo_color.a = 1.0
	_calentando = false
	# La portada ya puede estar corriendo detrás de la carga: vuelve a su plano, entero.
	if activo:
		indice -= 1
		_siguiente()
		return
	hide()
	cam.current = false
	if is_instance_valid(antes) and antes.is_inside_tree():
		antes.make_current()


func parar():
	if not listo or not activo:
		return
	activo = false
	j.actualizar_detalle()
	# Las cuerdas no se cortan en seco al entrar: se apagan mientras carga.
	if sintonia.playing:
		var t := sintonia.create_tween()
		t.tween_property(sintonia, "volume_db", -50.0, 1.4)
		t.tween_callback(sintonia.stop)
		t.tween_callback(func(): sintonia.volume_db = j.sonido.GAIN.portada_entrada)
	_perilla.stop()
	set_process(false)
	_limpiar()
	for b in quietos:
		b.freeze = false
	quietos.clear()
	hide()
	cam.current = false
	j.nico.cam.current = true
	j.sonido.set_inside(j.interior(j.nico.position))
	# Del menú a la estación (o al relato, que tapa esto) sin corte seco.
	j.direccion.oscurecer(1.0)
	j.direccion.fundir(0.0, .8)


func _limpiar():
	coche.hide()
	motor.stop()
	if j.gente._actores.has("nico"):
		j.gente.ocultar("nico")


## Del relato a la noche. Con ventana, un plano de Nico llegando; sin ventana, solo el fundido.
func entrada():
	if j.ui.instantaneo:
		return
	var d = j.direccion
	d.parar_fundidos()
	if not listo or not j.gente._actores.has("nico"):
		# El relato se apaga sobre la caja y la estación sube desde abajo.
		d.oscurecer(1.0)
		d.volumen(-18.0)
		d.fundir(0.0, 1.4, .5)
		d.sonar(0.0, 1.8, .3)
		return
	entrando = true
	_saltar = false
	t = 0.0
	_fin = ENTRADA.dur
	j.ui.plano()
	# Sin reloj ni atajos sobre el plano; el aviso del relevo espera a que Nico esté adentro.
	_ocultos.clear()
	for c in [j.hud.reloj, j.hud.atajo]:
		if c.visible:
			c.hide()
			_ocultos.append(c)
	j.hud.set_process(false)
	show()
	set_process(true)
	negro.albedo_color.a = 0.0
	cam.fov = ENTRADA.fov
	cam.current = true
	j.sonido.set_inside(false)
	gotas.visible = true
	foco.light_energy = 0.0
	var camino: Array = LLEGADA
	var hacia: Vector3 = camino[1] - camino[0]
	j.gente.ubicar("nico", camino[0], atan2(-hacia.x, -hacia.z))
	j.gente.andar("nico", camino.slice(1), 1.3, PI)
	d.oscurecer(1.0)
	d.volumen(-20.0)
	_encuadrar_plano(ENTRADA, 0.0)


func _entrar(dt: float):
	t += dt
	if _saltar and _fin > t + CIERRA:
		_fin = t + CIERRA
	_encuadrar_plano(ENTRADA, minf(t / ENTRADA.dur, 1.0))
	var cierre := smoothstep(_fin - CIERRA, _fin, t)
	j.direccion.oscurecer(maxf(1.0 - smoothstep(.2, ABRE, t), cierre))
	j.direccion.volumen(lerpf(-20.0, 0.0, smoothstep(0.0, ABRE + .6, t)) - 9.0 * cierre)
	if t < _fin:
		return
	entrando = false
	set_process(false)
	j.gente.ocultar("nico")
	hide()
	cam.current = false
	j.nico.cam.current = true
	j.sonido.set_inside(j.interior(j.nico.position))
	for c in _ocultos:
		c.show()
	_ocultos.clear()
	j.hud.set_process(true)
	j.ui.limpiar()
	j.direccion.fundir(0.0, 1.3, .15)
	j.direccion.sonar(0.0, 1.2)


func _siguiente():
	_limpiar()
	indice = (indice + 1) % PLANOS.size()
	t = 0.0
	var p: Dictionary = PLANOS[indice]
	# El primer cuadro de cada plano queda negro incluso al volver desde pausa.
	negro.albedo_color.a = 1.0
	cam.fov = p.fov
	j.sonido.set_inside(p.adentro)
	gotas.visible = not p.adentro
	foco.light_energy = 0.0
	if p.get("nico", false) and j.gente._actores.has("nico"):
		j.gente.ubicar("nico", Vector3(2.9, 0, -1.8), -2.3)
		j.gente.reposo("nico", "trapear")
	if p.get("auto", false):
		coche.position = Vector3(51, 0, -21.2)
		# El auto cruza a velocidad de ruta en el centro del plano.
		coche.hide()
	_encuadrar(0.0)


func _encuadrar(u: float):
	_encuadrar_plano(PLANOS[indice], u)


func _encuadrar_plano(p: Dictionary, u: float):
	var e := lerpf(u, smoothstep(0.0, 1.0, u), .6)
	var desde: Array = p.desde
	var hasta: Array = p.hasta
	var pos: Vector3 = desde[0].lerp(hasta[0], e)
	var mira: Vector3 = desde[1].lerp(hasta[1], e)
	cam.global_position = pos
	cam.look_at(mira)
	# La lluvia cae siempre delante de la lente.
	gotas.global_position = pos - cam.global_basis.z * 6.0 + Vector3.UP * 4.0
	gotas.global_rotation = Vector3.ZERO


func _process(dt: float):
	if _calentando:
		return
	if entrando:
		_entrar(dt)
		return
	if not activo:
		return
	_mando(dt)
	var p: Dictionary = PLANOS[indice]
	t += dt
	if t >= p.dur:
		_siguiente()
		return
	_encuadrar(t / p.dur)
	# El auto se prende desde el primer cuadro, todavía en negro y a cien metros: lo que compilen sus faros
	# cae en el corte y no en el medio del plano.
	if p.id == "auto" and not coche.visible:
		coche.show()
		motor.pitch_scale = 1.04
		motor.play()
	if coche.visible:
		var recorrido: float = 14.0 * (t - (p.dur * .5 - 4.0))
		coche.position.x = minf(51.0 - recorrido, 125.0)
		for eje in ruedas:
			eje.rotation.x = fposmod(recorrido / .3, TAU)
		# La nota del motor cae al pasar delante de la cámara.
		motor.pitch_scale = lerpf(.96, 1.04, smoothstep(-5.0, 5.0, coche.position.x - cam.position.x))
	if p.id == "retornables":
		var zumba := 2.2 + .3 * sin(t * 31.0)
		if fmod(t, 2.9) < .09 or fmod(t + .7, 4.3) < .05:
			zumba = .3
		foco.light_energy = zumba
	negro.albedo_color.a = maxf(1.0 - smoothstep(0.0, CORTE, t), smoothstep(p.dur - CORTE, p.dur, t))
