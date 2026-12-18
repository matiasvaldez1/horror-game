extends Node3D
## El reparo sobre la huella se reconoce de día. Después del llamado la radio
## está alimentada y aparecen los vales de quienes realmente tomaron el desvío.
const Copy = preload("res://copy.gd")
const CENTRO := Vector3(96, -.075, 26)
const RADIO := "desvio_casilla_radio"
const LIBRO := "desvio_casilla_libro"
const CINC := "#696b61"
const PERFIL := "#483e32"
const OXIDO := "#844631"
const OSCURO := "#202522"
const CHAPA := "#bbb39b"
const MESA := "#684732"
const BLANCO := "#e7d9ae"

var j
var g
var zonas := {}
var _fase := ""
var _lampara: OmniLight3D
var _tubo: MeshInstance3D
var _luz_radio: MeshInstance3D
var _perilla: MeshInstance3D
var _estatica: AudioStreamPlayer3D
var _noche := Node3D.new()
var _cubierto := false
var _susto := -1.0
var _piedras := AudioStreamPlayer3D.new()
var _espera_piedras := -1.
var _bici_afuera := false
var _estacionada := Vector3.ZERO


func montar(juego, ripio: ShaderMaterial):
	j = juego
	g = j.g
	position = CENTRO
	add_child(_piedras)
	_piedras.position = Vector3(1.42, 2.93, -.86)
	_piedras.bus = j.sonido.canal_de("clima_chapa")
	_piedras.stream = _pedregullo()
	_piedras.unit_size = 3.4
	_piedras.volume_db = -8.
	var casa := Node3D.new()
	add_child(casa)
	add_child(_noche)
	_estructura(casa)
	_mobiliario(casa)
	_senda(casa, ripio)
	g.fundir(casa, [_perilla], 8)
	_estatica = j.sonido.bucle("radio_estatica", self, -22.0, 2.2)
	_estatica.position = Vector3(1.55, 1.16, -1.28)
	_estatica.max_distance = 8.0
	zonas[RADIO] = g.action(self, _estatica.position, Vector3(.83, .56, .59), RADIO, texto(RADIO))
	zonas[LIBRO] = g.action(self, Vector3(-1.48, .98, -1.14), Vector3(.95, .32, .62), LIBRO, texto(LIBRO))


func _estructura(c: Node3D):
	# El suelo original sigue sosteniendo la cápsula. Sin escalón en ninguna salida.
	g.box(c, Vector3(0, -.006, 0), Vector3(5.12, .05, 4.16), "#716e60")
	g.box(c, Vector3(0, 2.84, 0), Vector3(5.54, .115, 4.75), CINC, true)
	for k in 23:
		g.box(c, Vector3((k - 11) * .24, 2.914, 0), Vector3(.044, .044, 4.75), PERFIL)
	for lado in [-1, 1]:
		var x: float = lado * 2.5
		g.box(c, Vector3(x, 1.4, 0), Vector3(.13, 2.8, 4.1), CINC, true)
		for k in 19:
			g.box(c, Vector3(x + lado * .068, 1.4, (k - 9) * .22), Vector3(.046, 2.8, .034), PERFIL)
		# Dos paños con ventanas de taller a cada lado del paso.
		for fin in [-1, 1]:
			var z: float = 2.0 * fin
			var eje: float = 1.61 * lado
			g.box(c, Vector3(eje, .57, z), Vector3(1.76, 1.14, .14), CINC, true)
			g.box(c, Vector3(eje, 2.45, z), Vector3(1.76, .70, .14), CINC, true)
			g.box(c, Vector3(eje, 1.13, z), Vector3(1.78, .06, .25), PERFIL)
			for dx in [-.83, 0., .83]:
				g.box(c, Vector3(eje + dx, 1.61, z), Vector3(.08, 1., .115), PERFIL)
			g.box(c, Vector3(eje, 1.68, z), Vector3(1.7, .036, .058), PERFIL)
			var vidrio: MeshInstance3D = g.box(c, Vector3(eje, 1.62, z), Vector3(1.69, .96, .023), "#283436", true)
			var cristal := StandardMaterial3D.new()
			cristal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cristal.albedo_color = Color(.14, .23, .24, .23)
			vidrio.material_override = cristal
			vidrio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.box(c, Vector3(lado * .74, 1.35, z), Vector3(.08, 2.7, .19), OXIDO, true)
			g.box(c, Vector3(lado * 2.49, 1.4, z), Vector3(.18, 2.8, .21), OXIDO)
		g.box(c, Vector3(0, 2.52, 2.0 * lado), Vector3(1.44, .56, .155), PERFIL, true)
	# Alero, marquesina y antena de la base.
	g.box(c, Vector3(0, 2.72, 2.57), Vector3(3.95, .073, 1.15), OXIDO).rotation.x = .09
	g.box(c, Vector3(0, 2.42, 2.103), Vector3(1.95, .43, .067), "#345044")
	g.label(c, Copy.t("casilla.sereno"), Vector3(0, 2.42, 2.144), 1.68)
	g.box(c, Vector3(-2.29, 3.27, 1.87), Vector3(.066, 1.22, .071), PERFIL)
	g.box(c, Vector3(-2.29, 3.48, 1.87), Vector3(.104, .82, 2.16), CHAPA)
	g.label(c, Copy.t("casilla.chapa"), Vector3(-2.35, 3.48, 1.87), 1.78, OSCURO, -PI / 2)
	g.cyl(c, Vector3(2.32, 4.11, -1.48), .041, 2.48, PERFIL)
	for h in [4.75, 5.18]:
		g.box(c, Vector3(2.32, h, -1.48), Vector3(1.16, .036, .039), CINC)
	g.box(c, Vector3(0, 2.68, -.36), Vector3(1.54, .093, .23), PERFIL)
	_tubo = g.box(self, Vector3(0, 2.61, -.36), Vector3(1.37, .047, .085), "#ffe1a2", false, 1.65)
	_lampara = g.light(self, Vector3(0, 2.46, -.36), "#ffd191", 2.1, 5.5)
	_lampara.distance_fade_enabled = true
	_lampara.distance_fade_begin = 32.
	_lampara.distance_fade_length = 11.
	g.box(_noche, Vector3(0, 2.62, 2.54), Vector3(.60, .064, .098), "#fbd078", false, 1.4)
	var foco: OmniLight3D = g.light(_noche, Vector3(0, 2.32, 2.67), "#ffbd71", 1.8, 5.6)
	foco.distance_fade_enabled = true
	foco.distance_fade_begin = 25.
	foco.distance_fade_length = 12.


func _mobiliario(c: Node3D):
	for lado in [-1, 1]:
		var x: float = 1.57 * lado
		g.box(c, Vector3(x, .87, -1.34), Vector3(1.57, .09, .92), MESA, true)
		for dx in [-.69, .69]:
			for dz in [-.36, .36]:
				g.box(c, Vector3(x + dx, .45, -1.34 + dz), Vector3(.075, .84, .075), PERFIL)
		g.box(c, Vector3(x, .72, -1.31), Vector3(1.36, .19, .7), PERFIL)
		g.box(c, Vector3(x, .72, -.943), Vector3(.22, .034, .055), CINC)
	# Talonario, lomo encolado, carbónico y lápiz de carpintero.
	g.box(c, Vector3(-1.48, .945, -1.19), Vector3(.6, .058, .41), "#355067")
	g.box(c, Vector3(-1.48, .981, -1.19), Vector3(.585, .015, .39), BLANCO)
	g.box(c, Vector3(-1.74, .993, -1.19), Vector3(.039, .014, .39), OXIDO)
	for i in 6:
		g.box(c, Vector3(-1.44, .99, -1.32 + i * .049), Vector3(.45 if i else .26, .002, .009), "#65594c")
	g.box(c, Vector3(-1.075, .931, -1.24), Vector3(.022, .028, .32), "#b5291b", false, 0., -.28)
	g.cyl(c, Vector3(-2.1, .996, -1.35), .085, .16, CHAPA)
	g.cyl(c, Vector3(-2.1, 1.078, -1.35), .07, .006, "#261d19")
	# Transceptor de sobremesa y micrófono independiente.
	g.box(c, Vector3(1.55, 1.083, -1.34), Vector3(.67, .326, .425), OSCURO)
	g.box(c, Vector3(1.55, 1.08, -1.12), Vector3(.638, .292, .026), "#454540")
	for k in 6:
		g.box(c, Vector3(1.38, .986 + k * .036, -1.098), Vector3(.21, .016, .02), OSCURO)
	g.box(c, Vector3(1.68, 1.148, -1.098), Vector3(.294, .094, .02), OSCURO)
	g.label(c, Copy.t("casilla.dial"), Vector3(1.68, 1.148, -1.083), .233, "#ffcf82")
	_luz_radio = g.box(self, Vector3(1.563, 1.022, -1.077), Vector3(.038, .046, .039), "#f14928", false, 2.)
	_perilla = g.box(c, Vector3(1.74, 1.02, -1.067), Vector3(.095, .048, .083), CHAPA)
	g.box(c, Vector3(1.08, .952, -1.25), Vector3(.15, .07, .22), OSCURO, false, 0., .38)
	for i in 10:
		g.box(c, Vector3(1.08 + i * .023, .93, -1.40 + .019 * (i % 2)), Vector3(.029, .017, .037), OSCURO)
	g.box(c, Vector3(2.04, 1.066, -1.38), Vector3(.26, .30, .34), "#343836")
	for dx in [-.075, .075]:
		g.cyl(c, Vector3(2.04 + dx, 1.228, -1.38), .024, .04, OXIDO)
	# Banco de madera contra la pared.
	g.box(c, Vector3(-2.1, .49, .85), Vector3(.48, .083, 1.45), MESA, true)
	for z in [.23, 1.47]:
		g.box(c, Vector3(-2.1, .235, z), Vector3(.44, .46, .08), PERFIL, true)


func _senda(c: Node3D, ripio: ShaderMaterial):
	# La tranquera del ramal no se abre. Por el fondo se puede salir con la
	# bicicleta y cortar el potrero hasta el hueco del alambrado de Los Talas.
	var a := Vector3(-2.25, .016, -3.8)
	var b := Vector3(-40., .016, -12.)
	var rumbo := (b - a).normalized()
	var giro := atan2(rumbo.x, rumbo.z)
	var lado := Vector3(-rumbo.z, 0, rumbo.x)
	for x in [-.46, .46]:
		var camino: MeshInstance3D = g.box(
			c, (a + b) * .5 + lado * x, Vector3(.43, .007, a.distance_to(b)), MESA, false, 0., giro
		)
		camino.material_override = ripio
	for i in 7:
		var pie := a.lerp(b, i / 6.) + lado * (1.12 if i % 2 else -1.12)
		g.box(c, pie + Vector3.UP * .34, Vector3(.09, .74, .09), PERFIL)
		g.box(c, pie + Vector3.UP * .59, Vector3(.10, .094, .10), "#fcf5d3", false, .77)
	g.box(c, Vector3(-1.75, .9, -3.4), Vector3(.077, 1.9, .076), PERFIL)
	g.box(c, Vector3(-1.75, 1.69, -3.4), Vector3(1.67, .36, .071), CHAPA)
	g.label(c, Copy.t("casilla.salida"), Vector3(-1.75, 1.69, -3.357), 1.41, OSCURO)
	g.box(c, Vector3(0, .003, 2.93), Vector3(2.35, .011, 1.85), "#715e46").material_override = ripio


# Tres rebotes breves contra el techo de cinc. Una sola fuente en el techo,
# separada del golpe en la pared que se oye después de cerrar el último papel.
func _pedregullo() -> AudioStreamWAV:
	const HZ := 22050
	var datos := PackedByteArray()
	datos.resize(2 * HZ)
	var rng := RandomNumberGenerator.new()
	rng.seed = 232
	for i in HZ:
		var v := 0.
		for inicio in [0., .126, .416]:
			var t: float = float(i) / HZ - inicio
			if t < 0.:
				continue
			var golpe := rng.randf_range(-.45, .45) * exp(-110. * t)
			var chapa := sin(TAU * 437. * t) + .62 * sin(TAU * 1281. * t) + .31 * sin(TAU * 2350. * t)
			v += (golpe + .3 * chapa * exp(-14. * t)) * (1. - inicio)
		datos.encode_s16(2 * i, clampi(roundi(v * 32767.), -32767, 32767))
	var clip := AudioStreamWAV.new()
	clip.mix_rate = HZ
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = datos
	return clip


func admite_bici(pie: Vector3) -> bool:
	return (
		_fase == "buscar"
		and not j.desvio.datos.get("evidencia", false)
		and not adentro(pie)
		and pie.distance_squared_to(CENTRO) < 14. * 14.
	)


func ocupada(pie: Vector3) -> bool:
	return adentro(pie) or _susto >= 0.


func adentro(pie: Vector3) -> bool:
	return absf(pie.x - CENTRO.x) < 2.48 and absf(pie.z - CENTRO.z) < 2.05


func _techo(valor: bool):
	if _cubierto == valor:
		return
	_cubierto = valor
	if j.afueras and is_instance_valid(j.afueras._lluvia):
		j.afueras._lluvia.visible = not valor


func fase(id: String, noche: bool):
	j.paseo.bici.apagar_reserva()
	_bici_afuera = false
	_piedras.stop()
	_espera_piedras = -1.
	_fase = id
	_techo(false)
	_noche.visible = noche
	_lampara.visible = noche
	_tubo.visible = noche
	_estatica.stop()
	_susto = -1.
	_luz_radio.visible = id == "buscar" and not j.desvio.datos.get("casilla_radio", false)
	if _luz_radio.visible:
		_estatica.play()
	set_process(id != "")


func indicacion() -> String:
	if not adentro(j.nico.position):
		return Copy.t("casilla.busca")
	if j.desvio.datos.get("casilla_libro", false):
		return Copy.t("casilla.falta_radio")
	return Copy.t("casilla.falta_libro")


func texto(id: String) -> String:
	if id == LIBRO:
		return Copy.t("casilla.libro")
	if id == RADIO:
		return Copy.t("casilla.releer") if j.desvio.datos.get("casilla_radio", false) else Copy.t("casilla.radio")
	return ""


func _vales() -> String:
	var datos: Dictionary = j.desvio.datos
	var filas := PackedStringArray([Copy.t("casilla.recibo")])
	if datos.get("familia", false):
		filas.append(Copy.t("casilla.familia"))
	if datos.get("matrimonio", false):
		filas.append(Copy.t("casilla.pareja"))
	filas.append(Copy.t("casilla.anterior") if filas.size() == 1 else Copy.t("casilla.aviso"))
	filas.append(Copy.t("casilla.ojos"))
	return "\n\n".join(filas)


func accion(id: String) -> bool:
	if not zonas.has(id) or not is_visible_in_tree():
		return false
	var d = j.desvio
	var activo: bool = _fase == "buscar" or d.datos.get("evidencia", false)
	var titulo := Copy.t("casilla.escucha") if id == RADIO else Copy.t("casilla.orden")
	if id == RADIO:
		j.sonido.play_fx("clic", _estatica.global_position)
		create_tween().tween_property(_perilla, "rotation:z", _perilla.rotation.z - 1.6, .24)
		j.ver("casilla_radio", titulo, Copy.t("casilla.voz") if activo else Copy.t("casilla.vacia"))
		if activo:
			d.datos.casilla_radio = true
			_estatica.stop()
			_luz_radio.hide()
			zonas[RADIO].set_meta("prompt", texto(RADIO))
	else:
		j.sonido.play_fx("papel", zonas[id].global_position)
		j.ver("casilla_libro", titulo, _vales() if activo else Copy.t("casilla.diurno"))
		if activo:
			d.datos.casilla_libro = true
	if activo and not d.datos.get("evidencia", false):
		if not d.datos.has("pedregullo"):
			_espera_piedras = 1.25
			d.datos.pedregullo = true
		if d.datos.get("casilla_radio", false) and d.datos.get("casilla_libro", false):
			var bici = j.paseo.bici
			_bici_afuera = not bici.montado and admite_bici(bici.global_position)
			_estacionada = bici.global_position
			d.datos.evidencia = true
			_susto = 0.
			if d.paso == "casilla":
				d.casilla_resuelta()
		d.guardar()
	return true


func _process(dt: float):
	if j.pausa:
		return
	var dentro := adentro(j.nico.position)
	_techo(dentro)
	if _espera_piedras >= 0.:
		_espera_piedras -= dt
		if _espera_piedras <= 0.:
			_espera_piedras = -1.
			if dentro:
				j.clima.silencio(3.0)
				_piedras.play()
				j.hud.rotular("chapa", _piedras.global_position)
	if _susto < 0 or j.lectura != "" or j.ui.modo != "":
		return
	# Si leyó todo de corrido, dejar terminar los rebotes antes del corte.
	if _espera_piedras >= 0.:
		return
	var bici = j.paseo.bici
	if bici.montado or bici.global_position.distance_squared_to(_estacionada) > .01:
		_bici_afuera = false
	var antes := _susto
	_susto += dt
	if antes < .45 and _susto >= .45:
		j.clima.silencio(4.)
		if _bici_afuera:
			bici.apagar_reserva()
			j.sonido.play_fx("clic", bici.luz.global_position)
		else:
			j.sonido.play_fx("golpes", CENTRO + Vector3(2.51, 1.48, .55))
		_tubo.hide()
		_lampara.hide()
	if antes < 1.6 and _susto >= 1.6:
		_tubo.show()
		_lampara.show()
		if not _bici_afuera:
			j.sonido.play_fx("inq_ripio", CENTRO + Vector3(-2, .15, 3))
	if antes < 2.42 and _susto >= 2.42 and _bici_afuera:
		if not j.inquietud._a_la_vista(bici._timbre.global_position, 16.):
			bici.campanita_sola()
		else:
			j.sonido.play_fx("inq_ripio", CENTRO + Vector3(-2, .15, 3))
	if _susto > 3.35:
		_susto = -1.
		if dentro and j.desvio.paso == "regresar":
			j.hud.aviso(Copy.t("casilla.atajo"), 4.)
