extends Node3D
## El turno continúa mientras Nico se sienta. El reloj, la lluvia y el teléfono son los de la partida.
const Copy = preload("res://copy.gd")
const ASIENTOS := {
	"silla_caja": Vector3(-2.73, 0, 4.64),
	"silla_afuera": Vector3(-3.75, -.003, -4.46),
}
const ALTURA := 1.27
## Para los asientos de otros sistemas (el cajón del muelle de la laguna): mirada al sentarse.
const CABECEO := -.07
const DURACION := .63
const PITADAS := 5
var j
var silla := ""
## Asientos que suman otros sistemas con sumar(): id → [pie, rumbo, altura de los ojos, cabeceo].
var extras := {}
var pitadas := 0
var _pie := Vector3.ZERO
var _inicio := Vector2.ZERO
var _t := 0.0
var _saliendo := false
var _zona := {}
var _pucho := Node3D.new()
var _papel: MeshInstance3D
var _brasa: MeshInstance3D
var _ceniza: MeshInstance3D
var _humo: CPUParticles3D
var _aliento: CPUParticles3D
var _sonido := AudioStreamPlayer.new()
var _ciclo := 0.0
var _vida := 0.0
var _reposo := 0.0


func montar(juego):
	j = juego
	name = "Descanso"
	_armar_silla("silla_caja", Copy.t("descanso.adentro"))
	_armar_silla("silla_afuera", Copy.t("descanso.afuera"))
	_banquetas()
	_armar_pucho()
	# La mano y el mate se dibujan después de haber acomodado la cámara.
	process_priority = -15
	set_process(false)


func _armar_silla(id: String, texto: String):
	var n := Node3D.new()
	n.position = ASIENTOS[id]
	add_child(n)
	var g = j.g
	var afuera := id == "silla_afuera"
	var color := "#c5c6ae" if afuera else "#2a5364"
	var patas := "#a4aaa0" if afuera else "#484946"
	var ancho := .055 if afuera else .027
	# Una de jardín de plástico y una de caño con cuerina azul en la caja.
	g.box(n, Vector3(0, .448, 0), Vector3(.495, .058, .45), color, true)
	g.box(n, Vector3(0, .414, 0), Vector3(.462, .014, .421), patas)
	for lado in [-1, 1]:
		for z in [-1, 1]:
			var pie: MeshInstance3D = g.box(n, Vector3(.213 * lado, .225, .184 * z), Vector3(ancho, .442, ancho), patas)
			pie.rotation = Vector3(-.08 * z, 0, .07 * lado)
			g.box(n, Vector3(.228 * lado, .012, .201 * z), Vector3(ancho + .005, .024, ancho + .005), "#494a42")
		var parante: MeshInstance3D = g.box(n, Vector3(.21 * lado, .69, .215), Vector3(ancho, .475, ancho), patas)
		parante.rotation.x = .115
		if afuera:
			g.box(n, Vector3(.235 * lado, .556, -.143), Vector3(.028, .16, .065), color)
			g.box(n, Vector3(.231 * lado, .642, .018), Vector3(.064, .023, .402), color)
		else:
			g.box(n, Vector3(.21 * lado, .205, 0), Vector3(.018, .018, .393), patas)
	if afuera:
		for i in range(-3, 4):
			var liston: MeshInstance3D = g.box(n, Vector3(.053 * i, .746, .224), Vector3(.035, .361, .026), color)
			liston.rotation.x = .115
		g.box(n, Vector3(0, .922, .246), Vector3(.493, .07, .049), color)
	else:
		g.box(n, Vector3(0, .813, .20), Vector3(.5, .253, .047), color).rotation.x = .115
		g.box(n, Vector3(0, .81, .228), Vector3(.471, .229, .018), "#504139").rotation.x = .115
	# Un cenicero de lata sobre un taco de madera, dos colillas y el atado del turno.
	g.box(n, Vector3(.406, .206, 0), Vector3(.232, .412, .258), "#705339", true)
	g.box(n, Vector3(.406, .418, 0), Vector3(.25, .012, .28), "#a37c53")
	g.cyl(n, Vector3(.404, .439, .046), .068, .03, "#959489", 10)
	g.cyl(n, Vector3(.404, .455, .046), .059, .003, "#423d34", 10)
	for i in [-1, 1]:
		g.cyl(n, Vector3(.407 + .021 * i, .461, .04), .004, .026, "#c59562", 6).rotation.x = 1.45
	g.box(n, Vector3(.395, .436, -.075), Vector3(.085, .024, .056), "#b83127")
	g.etiqueta(n, Vector3(.395, .449, -.075), Vector2(.055, .084), "derbi", PI * .5, -PI * .5)
	_zona[id] = g.action(n, Vector3(0, .577, 0), Vector3(.57, .85, .54), id, texto)
	g.fundir(n)


## Las dos banquetas de la barra del café (interior.gd), de cara al playón.
func _banquetas():
	var alto: float = j.local.BANQUETA_ALTO
	for i in j.local.BANQUETAS.size():
		var id := "banqueta%d" % i
		var pie: Vector3 = j.local.BANQUETAS[i]
		var zona: Area3D = j.g.action(
			self, pie + Vector3.UP * alto * .5, Vector3(.36, alto + .06, .36), id, Copy.t("descanso.barra")
		)
		# La de la derecha mira apenas de costado: derecho adelante tiene el parante del ventanal.
		sumar(id, pie, .2 * i, alto + .77, CABECEO, zona)


## Un asiento armado por otro sistema (laguna.gd): `zona` es su área de uso, con la meta `id`.
func sumar(id: String, pie: Vector3, rumbo: float, altura: float, cabeceo: float, zona: Area3D):
	extras[id] = [pie, rumbo, altura, cabeceo]
	_zona[id] = zona


func _pie_de(id: String) -> Vector3:
	return ASIENTOS[id] if ASIENTOS.has(id) else extras[id][0]


func accion(id: String) -> bool:
	if not ASIENTOS.has(id) and not extras.has(id):
		return false
	if silla != "":
		_levantar()
		return true
	var n = j.nico
	if n.velocidad_bici > 0.0 or j.conversacion.activo or j.historia.etapa == "fin":
		j.hud.aviso(Copy.t("descanso.ahora_no"))
		return true
	if j.objetos.mano and j.tareas.clic(j.objetos.mano) != "":
		j.hud.aviso(Copy.t("descanso.manos"))
		return true
	if n.position.distance_to(_pie_de(id)) > 2.18 or (id == "silla_caja" and n.position.z < 3.0):
		j.hud.aviso(Copy.t("descanso.acercate"))
		return true
	silla = id
	_zona[id].collision_layer = 0
	_pie = n.position
	_inicio = Vector2(n.rotation.y, n.cam.rotation.x)
	_t = 0.0
	_saliendo = false
	n.sentado = true
	n.velocity = Vector3.ZERO
	n.enfocar = false
	j.objetos.inspeccionar(false)
	_roce()
	set_process(true)
	return true


func _roce():
	var a: AudioStreamPlayer3D = j.sonido.play_fx("agarrar", _pie_de(silla) + Vector3.UP * .5)
	if a:
		a.pitch_scale = .67


func _levantar():
	if _saliendo or silla == "":
		return
	_apagar()
	_saliendo = true
	_roce()


func reiniciar():
	if silla == "":
		return
	_apagar()
	_zona[silla].collision_layer = 2
	j.nico.sentado = false
	j.nico.cam.position.y = j.nico.altura
	silla = ""
	_t = 0.0
	_saliendo = false
	set_process(false)


func entrada(event: InputEvent) -> bool:
	if silla == "" or _saliendo:
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				_levantar()
				return true
			KEY_R:
				if not j.objetos.mano:
					if _ciclo <= 0.0 and _t >= 1.0:
						_pitar()
					return true
			KEY_Q:
				if pitadas > 0:
					_apagar()
					return true
	# Las dos manos quedan libres al volver a trabajar.
	if (
		pitadas > 0
		and event.is_pressed()
		and (
			(event is InputEventKey and event.keycode == KEY_E)
			or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
		)
	):
		_apagar()
	return false


func pista(texto: String) -> String:
	if silla == "" or _saliendo:
		return texto
	var partes: Array[String] = []
	if texto != "":
		partes.append(texto)
	if not j.objetos.mano:
		if pitadas > 0:
			if _ciclo <= 0.0:
				partes.append(Copy.t("descanso.pitada"))
			partes.append(Copy.t("descanso.apagar"))
		else:
			partes.append(Copy.t("descanso.fumar"))
	partes.append(Copy.t("descanso.levantar"))
	return "    ".join(partes)


func _process(dt: float):
	var n = j.nico
	var destino: Vector3 = _pie_de(silla)
	# Reinicio, salto del panel o traslado de guion. Nunca arrastrar a Nico de vuelta.
	if not n.sentado or n.position.distance_to(_pie.lerp(destino, smoothstep(0, 1, _t))) > .3:
		reiniciar()
		return
	if j.ui.modo != "" or j.lectura != "":
		_pucho.hide()
		return
	if _t >= 1.0 and n.direccion_marcha().length_squared() > 0:
		_levantar()
	_t = move_toward(_t, 0.0 if _saliendo else 1.0, dt / DURACION)
	var f := smoothstep(0.0, 1.0, _t)
	n.position = _pie.lerp(destino, f)
	var otro: Array = extras.get(silla, [])
	var alto: float = otro[2] if otro else ALTURA
	n.cam.position.y = lerpf(n.altura, alto, f) - sin(_t * PI) * .043 * n.intensidad_balanceo
	if not _saliendo and _t < 1.0:
		var rumbo: float = otro[1] if otro else (-.45 if silla == "silla_caja" else .26)
		n.rotation.y = lerp_angle(_inicio.x, rumbo, f)
		n.cam.rotation.x = lerp_angle(_inicio.y, otro[3] if otro else CABECEO, f)
	if _saliendo and _t <= 0:
		reiniciar()
		return
	if pitadas:
		_animar_pucho(dt)


func _armar_pucho():
	j.nico.cam.add_child(_pucho)
	_pucho.name = "Pucho"
	_pucho.hide()
	var g = j.g
	g.cyl(_pucho, Vector3(0, .011, 0), .0044, .022, "#b5824a", 8)
	g.cyl(_pucho, Vector3(0, .019, 0), .00455, .002, "#eee0b5", 8)
	_papel = g.cyl(_pucho, Vector3(0, .054, 0), .0044, .064, "#efe2c6", 8)
	_brasa = g.cyl(_pucho, Vector3(0, .086, 0), .0043, .003, "#ea591f", 8)
	_brasa.material_override = g.material("#ea591f", .8).duplicate()
	_ceniza = g.cyl(_pucho, Vector3(0, .091, 0), .0041, .006, "#635e53", 6)
	if DisplayServer.get_name() != "headless":
		_humo = _vapor(false)
		_aliento = _vapor(true)
	for m in _pucho.get_children():
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sonido.bus = "Efectos"
	_sonido.volume_db = -13.0
	_sonido.stream = _pitada()
	add_child(_sonido)


## Hilos de humo que quedan en el aire al mover la mirada.
func _vapor(exhalar: bool) -> CPUParticles3D:
	var tex := GradientTexture2D.new()
	tex.width = 32
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5, .5)
	tex.fill_to = Vector2(1, .5)
	tex.gradient = Gradient.new()
	tex.gradient.colors = PackedColorArray([Color(.74, .82, .9, .14), Color(.65, .72, .8, 0)])
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = tex
	var plano := QuadMesh.new()
	plano.size = Vector2.ONE * (.079 if exhalar else .020)
	plano.material = mat
	var p := CPUParticles3D.new()
	p.mesh = plano
	p.emitting = false
	p.one_shot = exhalar
	p.amount = 14 if exhalar else 19
	p.lifetime = .95 if exhalar else 1.28
	p.explosiveness = .57 if exhalar else 0.0
	p.direction = Vector3(0, 1, .16) if exhalar else Vector3(0, 0, 1)
	p.spread = 19.0
	p.initial_velocity_min = .15 if exhalar else .012
	p.initial_velocity_max = .24 if exhalar else .035
	p.gravity = Vector3(-.065, .16, 0)
	p.scale_amount_curve = Curve.new()
	p.scale_amount_curve.max_value = 2.7
	p.scale_amount_curve.add_point(Vector2(0, .45))
	p.scale_amount_curve.add_point(Vector2(1, 2.45))
	p.color_ramp = Gradient.new()
	p.color_ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	_pucho.add_child(p)
	return p


## Aspiración corta, silencio y exhalación más grave. Una sola muestra reutilizable por turno.
func _pitada() -> AudioStreamWAV:
	const HZ := 16000
	var datos := PackedByteArray()
	datos.resize(HZ * 4)
	var ruido := RandomNumberGenerator.new()
	ruido.seed = 412
	var bajo := 0.0
	var aire := 0.0
	for i in HZ * 2:
		var t := float(i) / HZ
		var aspirar := sin(PI * clampf(t / .71, 0, 1))
		var soltar := sin(PI * clampf((t - .97) / 1.03, 0, 1))
		var blanco := ruido.randf_range(-1, 1)
		bajo = lerpf(bajo, blanco, .09)
		aire = lerpf(aire, blanco, .48)
		var v := aspirar * (aire - bajo) * .52 + soltar * bajo * (1.0 - .12 * sin(19 * t))
		datos.encode_s16(i * 2, clampi(roundi(v * 32767), -32767, 32767))
	var clip := AudioStreamWAV.new()
	clip.mix_rate = HZ
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = datos
	return clip


## En el primer plano de Nico el cigarrillo ya estaba encendido.
func ultima_pitada(t: float, dt: float):
	if t >= 6.65:
		_apagar()
		return
	if pitadas == 0:
		pitadas = 2
		_vida = 12.
		_reposo = 0.
		if _humo:
			_humo.emitting = true
	if pitadas == 2 and t >= 1.35:
		_pitar()
	_animar_pucho(dt)
	_pucho.position.y -= .17 * smoothstep(5.7, 6.6, t)


func _pitar():
	if pitadas == 0:
		j.sonido.play_fx("clic", j.nico.cam.global_position)
		_vida = 60.0
		_reposo = 0.0
		if _humo:
			_humo.emitting = true
	pitadas += 1
	_ciclo = 2.65
	_sonido.pitch_scale = 1.0 + sin(pitadas * 2.4) * .045


func _animar_pucho(dt: float):
	if j.objetos.mano:
		_apagar()
		return
	var antes := _ciclo
	_ciclo = maxf(0.0, _ciclo - dt)
	_vida -= dt
	_reposo += dt
	if _vida <= 0 or (pitadas == PITADAS and _ciclo <= 0):
		j.hud.aviso(Copy.t("descanso.apagado"), 1.8)
		_apagar()
		return
	_pucho.show()
	var t := 2.65 - _ciclo
	var cerca := smoothstep(0, .52, t) * (1.0 - smoothstep(1.23, 1.82, t))
	# El filtro queda en la mano, justo por debajo del encuadre, incluso al cambiar el FOV.
	var borde := .235 * tan(deg_to_rad(j.nico.cam.fov * .5))
	var mano := Vector3(.138, -borde - .008 + sin(_reposo * 2.3) * .004, -.235)
	_pucho.position = mano.lerp(Vector3(.016, -.036, -.047), cerca)
	_pucho.rotation = Vector3(lerpf(-.81, -1.57, cerca), lerpf(.62, -.15, cerca), 0)
	var calor := smoothstep(.39, .76, t) * (1.0 - smoothstep(.97, 1.58, t))
	_brasa.material_override.emission_energy_multiplier = .75 + calor * 2.15
	var largo := .065 - .011 * (pitadas - 1 + smoothstep(.6, 1.24, t))
	_papel.scale.y = largo
	_papel.position.y = .022 + largo * .5
	_brasa.position.y = .023 + largo
	_ceniza.position.y = .027 + largo
	if _humo:
		_humo.position.y = .031 + largo
	if antes > 2.16 and _ciclo <= 2.16:
		_sonido.play()
	if _aliento and antes > 1.02 and _ciclo <= 1.02:
		_aliento.position = _pucho.to_local(j.nico.cam.to_global(Vector3(.012, -.05, -.124)))
		_aliento.restart()
		_aliento.emitting = true


func _apagar():
	if pitadas == 0:
		return
	if _humo:
		_humo.emitting = false
		_aliento.emitting = false
	_sonido.stop()
	_pucho.hide()
	pitadas = 0
	_ciclo = 0.0
	j.sonido.play_fx("soltar", j.nico.global_position + Vector3(.4, .43, 0))
