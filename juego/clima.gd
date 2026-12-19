extends Node
## Director del clima: lluvia que sube y baja, viento de la pampa con ráfagas, relámpagos y truenos.
## Vive dentro de `mundo`, así que la pausa también lo congela. Sin ventana no arma partículas.
##
## Uso desde la historia (episodio.gd lo alcanza como j.clima):
##   j.clima.forzar("tormenta",120)   # la tormenta se carga para la llegada del hombre
##   j.clima.forzar("llovizna",90)    # amaina mientras Mariana espera en el shop
##   j.clima.forzar("calma",60)       # casi sin lluvia antes del amanecer
##   j.clima.relampago(true)          # un fogonazo ahora: el hombre aparece en el vidrio
##   j.clima.silencio(8)              # se corta el viento y no truena: un pozo de tensión
##   j.clima.intensidad, j.clima.viento, j.clima.rafaga   # para leer desde otros sistemas
##   j.clima.destellos(true)          # el apagón: el cielo se aclara un instante cada 20 a 40 s
##
## Los destellos de cielo no son relámpagos: no hay trueno, no hay luz y no proyectan nada. Son un número
## (`cielo`, de 0 a 1) que el sombreador del cielo de desvio_luz.gd pinta del lado de la sierra.

## Intensidad de referencia de cada estado. 0.5 es la lluvia de siempre.
const ESTADOS := {"calma": .06, "llovizna": .22, "lluvia": .5, "tormenta": .95}
## Hacia dónde sopla: casi paralelo al frente del shop, como venía cayendo la lluvia.
const RUMBO := Vector3(-.94, 0, .34)
## Capas de gotas por zona: [densidad relativa a la de antes, intensidad donde aparece, donde está entera].
const CAPAS := [[.45, 0.0, .12], [.55, .12, .45], [1.6, .5, 1.0]]
const ALFA := .21
## Metros a la cámara donde una gota es invisible y donde ya se ve entera.
const CERCA := Vector2(1.0, 4.0)
## Puntos donde una chapa floja golpetea con las ráfagas fuertes.
const CHAPAS := [Vector3(-14.34, 1.6, 3.6), Vector3(9.6, 2.8, 5.4), Vector3(-4.8, 3.2, -4.3)]
## Segundos entre un destello de cielo y el siguiente, y lo que dura cada uno.
const DESTELLO_CADA := Vector2(20.0, 40.0)
const DESTELLO_DURA := 1.1

var j
## La campaña puede tener horas de sol seco y una tormenta pautada. En exploración libre
## el clima queda libre y el pavimento siempre está mojado.
var rayos_automaticos := true
var humedad_piso := 1.0
var intensidad := .5
var meta := .5
var viento := Vector3.ZERO
var rafaga := 0.0
var destello := 0.0
## «Menos destellos» de Ajustes: cuánto del fogonazo llega a la imagen (el trueno suena igual).
var tenue := 1.0
## El destello de cielo del apagón, de 0 a 1. Lo lee el cielo; no toca el ambiente ni prende el rayo.
var cielo := 0.0
var destellos_cielo := 0
var relampagos := 0
var truenos := 0
## Segundos entre el último fogonazo y su trueno. Lo leen las pruebas.
var ultima_demora := 0.0
var t := 0.0
var azar := RandomNumberGenerator.new()
var _ruido := FastNoiseLite.new()
var _cambio := 40.0
var _forzado := 0.0
var _mudo := 0.0
var _calma := 1.0
var _proximo := 60.0
var _pulsos := []
var _t_pulso := 0.0
var _pendientes := []
var _chapa := 10.0
var _env: Environment
var _base := {}
var _rayo: DirectionalLight3D
var _capas := []
var _copas := []
var _charcos: ShaderMaterial
## Cuadros con el rayo prendido a cero al arrancar: compila sus sombreadores antes del primer fogonazo.
var _calentar := 4
var _con_destellos := false
var _prox_destello := 0.0
## Segundos corridos del destello en curso; negativo si no hay ninguno.
var _t_destello := -1.0
## Los picos del destello en curso: [desde, dura, brillo].
var _picos := []


## Arma las capas de gotas de una zona rectangular (x, z, ancho, largo). Lo llama turno.lluvia().
func zona(mundo: Node3D, z: Vector4):
	if DisplayServer.get_name() == "headless":
		return
	for i in CAPAS.size():
		var capa: Array = CAPAS[i]
		# El chaparrón trae gotas más largas: se leen como cortina aun a baja resolución.
		var m := BoxMesh.new()
		m.size = Vector3(.009, .24, .009) if i == 2 else Vector3(.008, .165, .008)
		var gotas := CPUParticles3D.new()
		gotas.position = Vector3(z.x, 5, z.y)
		gotas.amount = maxi(12, int(z.z * z.w * 1.35 * capa[0]))
		gotas.lifetime = .61
		gotas.preprocess = .62
		gotas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		gotas.emission_box_extents = Vector3(z.z * .5, .05, z.w * .5)
		gotas.direction = Vector3(-.08, -1, .03)
		gotas.spread = 1.1
		gotas.initial_velocity_min = 9
		gotas.initial_velocity_max = 11
		gotas.gravity = Vector3.DOWN * 2.0
		gotas.particle_flag_align_y = true
		gotas.mesh = m
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(.56, .69, .74, ALFA)
		# Pegadas a la cámara se veían como palos blancos: se apagan hasta CERCA y a media distancia quedan enteras.
		mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
		mat.distance_fade_min_distance = CERCA.x
		mat.distance_fade_max_distance = CERCA.y
		gotas.material_override = mat
		gotas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mundo.add_child(gotas)
		_capas.append({"nodo": gotas, "mat": mat, "desde": capa[1], "hasta": capa[2]})


func montar(juego):
	j = juego
	azar.randomize()
	_ruido.seed = azar.randi()
	_ruido.frequency = .09
	_ruido.fractal_octaves = 3
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			_env = n.environment
	_base = {
		"fondo": _env.background_color,
		"niebla": _env.fog_light_color,
		"densidad": _env.fog_density,
		"ambiente": _env.ambient_light_energy
	}
	# Las zonas ya quedaron recortadas por la gomería: la posición de ahora es la de reposo.
	for c in _capas:
		c["pos"] = c.nodo.position
	_rayo = DirectionalLight3D.new()
	_rayo.light_color = Color("#c9d6ff")
	_rayo.shadow_enabled = true
	# Una sola pasada cubre el shop, el playón y la banquina. Las cuatro
	# cascadas predeterminadas repetían el dibujo de la estación en cada pulso.
	_rayo.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_rayo.directional_shadow_max_distance = 26.0
	_rayo.visible = false
	j.mundo.add_child(_rayo)
	for n in get_tree().get_nodes_in_group("copas"):
		_copas.append([n, n.rotation, azar.randf() * TAU])
	var charcos := get_tree().get_nodes_in_group("charcos")
	if charcos.size() > 0:
		_charcos = charcos[0].material_override
	_cambio = azar.randf_range(25, 70)
	_proximo = azar.randf_range(25, 60)


## Fracción de gotas de la calidad gráfica (1 en Alta): las capas de cada zona, la de las afueras que
## sigue a Nico y la de la portada.
func densidad(f: float):
	var todas: Array = _capas.map(func(c): return c.nodo)
	if j and j.afueras and j.afueras.get("_lluvia"):
		todas.append(j.afueras.get("_lluvia"))
	if j and j.titulo.gotas:
		todas.append(j.titulo.gotas)
	for nodo: CPUParticles3D in todas:
		if not nodo.has_meta("gotas"):
			nodo.set_meta("gotas", nodo.amount)
		var n := maxi(8, roundi(nodo.get_meta("gotas") * f))
		if nodo.amount != n:
			nodo.amount = n


## Prende (a cero) o apaga el rayo para el precalentado de turno.gd: compila la sombra direccional.
func calentar_rayo(valor: bool):
	_calentar = 3 if valor else 0
	if _rayo:
		# Durante la pantalla de carga el mundo puede estar pausado. La primera
		# compilación con sombra tiene que ocurrir aunque no se ejecute _process.
		_rayo.light_energy = 0.0 if valor else destello * tenue * 1.2
		_rayo.visible = valor or destello * tenue > .01


## Lleva el clima a un estado y lo sostiene unos segundos. Después vuelve a cambiar solo.
func forzar(estado: String, segundos: float):
	if not ESTADOS.has(estado):
		push_warning("Clima desconocido " + estado)
		return
	meta = ESTADOS[estado]
	_forzado = segundos


## Un relámpago ya mismo. Cerca: fogonazo fuerte y trueno seco enseguida. Lejos: luz pálida y rumor tarde.
func relampago(cerca: bool):
	relampagos += 1
	var km := azar.randf_range(.25, 1.1) if cerca else azar.randf_range(3.0, 8.0)
	ultima_demora = km / .343
	var id := (
		"clima_trueno_cerca%d" % azar.randi_range(0, 1) if cerca else "clima_trueno_lejos%d" % azar.randi_range(0, 2)
	)
	_pendientes.append({"t": t + ultima_demora, "id": id, "cerca": cerca, "pedido": _mudo > 0.0})
	# De uno a tres parpadeos, el primero casi siempre el más fuerte.
	_pulsos.clear()
	_t_pulso = 0.0
	var pico := azar.randf_range(.85, 1.0) if cerca else azar.randf_range(.2, .38)
	var desde := 0.0
	for i in azar.randi_range(1, 3):
		var dura := azar.randf_range(.06, .16)
		_pulsos.append([desde, dura, pico * (1.0 if i == 0 else azar.randf_range(.45, .95))])
		desde += dura + azar.randf_range(.08, .22)
	if _rayo:
		_rayo.rotation = Vector3(-azar.randf_range(.5, 1.1), azar.randf() * TAU, 0)
	_proximo = _espera()


## Prende o apaga los destellos de cielo. El primero tarda lo que cualquiera: nunca cae justo al empezar.
func destellos(valor: bool):
	if _con_destellos == valor:
		return
	_con_destellos = valor
	_prox_destello = azar.randf_range(DESTELLO_CADA.x, DESTELLO_CADA.y)
	_t_destello = -1.0
	cielo = 0.0


## Un destello de cielo ya mismo (lo usan el día, las pruebas y el panel).
func destello_de_cielo():
	destellos_cielo += 1
	_t_destello = 0.0
	_picos.clear()
	# Dos o tres hinchadas blandas, sin el golpe de un relámpago: es luz que viene de muy lejos.
	var desde := 0.0
	for i in azar.randi_range(2, 3):
		var dura := azar.randf_range(.18, .34)
		_picos.append([desde, dura, azar.randf_range(.55, 1.0) * (1.0 if i == 0 else .8)])
		desde += dura * azar.randf_range(.6, 1.0)
	_prox_destello = azar.randf_range(DESTELLO_CADA.x, DESTELLO_CADA.y)


func _destellar(dt: float):
	if _t_destello < 0.0:
		_prox_destello -= dt
		if _prox_destello <= 0.0:
			destello_de_cielo()
		return
	_t_destello += dt
	cielo = 0.0
	for p in _picos:
		var u: float = (_t_destello - p[0]) / p[1]
		if u > 0.0 and u < 2.5:
			# Sube en medio pico y se va despacio.
			cielo = maxf(cielo, p[2] * (smoothstep(0.0, .5, u) if u < .5 else exp(-(u - .5) * 2.4)))
	if _t_destello > DESTELLO_DURA:
		_t_destello = -1.0
		cielo = 0.0


## Un pozo de tensión: el viento cae casi a cero y no truena por un rato. La lluvia sigue.
func silencio(segundos: float):
	_mudo = maxf(_mudo, segundos)
	_pendientes = _pendientes.filter(func(p): return p.pedido)


func _espera() -> float:
	return clampf(lerpf(150.0, 40.0, intensidad) * azar.randf_range(.8, 1.15), 40.0, 150.0)


func _elegir():
	var r := azar.randf()
	var estado := "llovizna" if r < .3 else ("lluvia" if r < .75 else "tormenta")
	meta = clampf(ESTADOS[estado] + azar.randf_range(-.06, .06), .05, 1.0)
	_cambio = azar.randf_range(25, 150)


func _process(dt: float):
	if not j:
		return
	t += dt
	if _forzado > 0.0:
		_forzado -= dt
	else:
		_cambio -= dt
		if _cambio <= 0.0:
			_elegir()
	intensidad = clampf(move_toward(intensidad, meta, dt * (.06 if _forzado > 0.0 else .03)), 0.0, 1.0)
	_mudo = maxf(0.0, _mudo - dt)
	_soplar(dt)
	# Relámpagos solos, más seguidos cuanto más llueve. Callan durante el silencio.
	if rayos_automaticos and _mudo <= 0.0:
		_proximo -= dt
		if _proximo <= 0.0:
			relampago(azar.randf() < lerpf(.15, .55, intensidad))
	var indice := 0
	while indice < _pendientes.size():
		var pendiente: Dictionary = _pendientes[indice]
		if t < pendiente.t:
			indice += 1
			continue
		_pendientes.remove_at(indice)
		if _mudo <= 0.0 or pendiente.pedido:
			truenos += 1
			j.sonido.trueno(pendiente.id, pendiente.cerca)
	if not _pulsos.is_empty():
		_t_pulso += dt
		destello = 0.0
		# Cada pulso sube en un instante, se sostiene lo que dura y se apaga en un cuarto de segundo.
		for p in _pulsos:
			var u: float = _t_pulso - p[0]
			if u < 0.0:
				continue
			# Con menos destellos la luz sube despacio, sin el golpe blanco de un cuadro.
			var subida := .012 if tenue >= 1.0 else .14
			var forma := minf(1.0, u / subida) if u <= p[1] + subida else exp(-(u - p[1] - subida) / .09)
			destello = maxf(destello, p[2] * forma)
		var ultimo: Array = _pulsos[-1]
		if _t_pulso > ultimo[0] + ultimo[1] + .6:
			_pulsos.clear()
			destello = 0.0
	else:
		destello = 0.0
	if _con_destellos or _t_destello >= 0.0:
		_destellar(dt)
	_pintar()


func _soplar(dt: float):
	# Viento de base que crece con la lluvia y ráfagas que vienen del ruido.
	var n := _ruido.get_noise_1d(t)
	rafaga = clampf(.35 + n * 1.4, 0.0, 1.0)
	_calma = move_toward(_calma, .1 if _mudo > 0.0 else 1.0, dt * (.6 if _mudo > 0.0 else .25))
	var fuerza := (lerpf(4.5, 8.0, intensidad) + 8.0 * rafaga) * _calma
	var giro := _ruido.get_noise_1d(t * .31 + 400.0) * .45
	viento = RUMBO.rotated(Vector3.UP, giro) * fuerza
	var s = j.sonido
	s.lluvia_db = clampf(linear_to_db(maxf(intensidad, .01) / .5) * 1.1, -16.0, 5.0)
	if intensidad < .05:
		s.lluvia_db = lerpf(-80.0, s.lluvia_db, smoothstep(0.0, .05, intensidad))
	s.viento = clampf(fuerza / 16.0, 0.0, 1.0)
	s.silbido = clampf((fuerza - 8.0) / 7.0, 0.0, 1.0)
	_chapa -= dt
	if fuerza > 13.0 and _chapa <= 0.0:
		s.play_fx("clima_chapa", CHAPAS[azar.randi_range(0, CHAPAS.size() - 1)])
		_chapa = azar.randf_range(7, 20)


## El cielo y la niebla en el pico de un relámpago.
const FONDO_RAYO := Color("#8ea2c6")
const NIEBLA_RAYO := Color("#7d93b8")
## Hay alguna capa de gotas emitiendo, y con qué lluvia y cuántas capas se escribieron por última vez.
var _llueve := true
var _lluvia_puesta := -1.0
var _capas_puestas := -1


func _pintar():
	var f := destello * tenue
	_env.background_color = _base.fondo.lerp(FONDO_RAYO, f * .8)
	_env.fog_light_color = _base.niebla.lerp(NIEBLA_RAYO, f * .75)
	_env.ambient_light_energy = _base.ambiente + f * .25
	_env.fog_density = _base.densidad * (.7 + .6 * intensidad)
	if _rayo:
		_rayo.visible = f > .01 or _calentar > 0
		_rayo.light_energy = f * 1.2
		if _calentar > 0:
			_calentar -= 1
	if _charcos:
		var brillo := lerpf(.7, 1.2, intensidad) + f * 1.4
		_charcos.set_shader_parameter("brillo_reflejos", brillo * humedad_piso)
	# Las gotas se inclinan con el viento. El emisor se corre contra el viento para que caigan en su zona.
	var tumbe := Vector3(viento.x, 0, viento.z) / 11.0
	tumbe = tumbe.limit_length(.24)
	var dir := Vector3(tumbe.x, -1, tumbe.z)
	var rapidez := lerpf(8.6, 12.0, intensidad)
	# Sin una gota en el aire y con la misma lluvia que en el cuadro anterior, las capas quedan como están.
	if _llueve or intensidad != _lluvia_puesta or _capas.size() != _capas_puestas:
		_lluvia_puesta = intensidad
		_capas_puestas = _capas.size()
		_llueve = false
		for c in _capas:
			var a := ALFA * smoothstep(c.desde, c.hasta, intensidad) * lerpf(.8, 1.6, intensidad)
			var nodo: CPUParticles3D = c.nodo
			if not is_equal_approx(c.mat.albedo_color.a, a):
				c.mat.albedo_color.a = a
			if nodo.emitting != (a > .004):
				nodo.emitting = a > .004
			if not nodo.emitting:
				continue
			_llueve = true
			nodo.direction = dir
			nodo.initial_velocity_min = rapidez - 1.0
			nodo.initial_velocity_max = rapidez + 1.0
			nodo.position = c.pos - tumbe * 2.5
	if j.titulo.listo and j.titulo.gotas:
		j.titulo.gotas.direction = dir
		j.titulo.gotas.mesh.material.albedo_color.a = ALFA * lerpf(.45, 1.35, intensidad)
	for c in _copas:
		var copa: Node3D = c[0]
		var base: Vector3 = c[1]
		var vaiven := sin(t * 1.7 + c[2]) * .025 * (.4 + rafaga) + sin(t * 3.9 + c[2] * 2.0) * .008
		copa.rotation = base + Vector3(viento.z * .006 + vaiven, 0, -viento.x * .006 + vaiven * .6)
