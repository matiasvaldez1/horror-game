extends Node3D
## Los Talas, mano a la ruta. Dos paradas. La noche devuelve sólo la bocina.
const Copy = preload("res://copy.gd")
const PARADAS := [73., 64.8, -13.]
const TOQUE = preload("res://sonidos/bocina_feria.wav")
const VOZ = preload("res://sonidos/pregon.wav")
var j
var d
var chata: Node3D
var voz := AudioStreamPlayer3D.new()
var motor: AudioStreamPlayer3D
var zona: Area3D
var parada := 0
var espera := 0.
var andando := false
var velocidad := 0.
var pregon := -1.


func montar(juego):
	j = juego
	d = j.desvio
	chata = preload("res://desvio_auto.gd").armar(j.g, "feria")
	add_child(chata)
	chata.get_node("Conductor").show()
	_cajones(j.g)
	zona = j.g.action(chata, Vector3(-.74, 1.12, -.43), Vector3(.51, .9, 1.12), "feriante", Copy.t("feria.saludar"))
	add_child(voz)
	voz.bus = "Ambiente"
	voz.max_distance = 42.
	voz.unit_size = 6.
	motor = j.sonido.bucle("motor", chata, -15., 3.)
	motor.position.y = .5
	j.historia.cambio_etapa.connect(_etapa)
	fase("")


func _cajones(g):
	var carga := Node3D.new()
	chata.add_child(carga)
	for lado in [-1, 1]:
		for z in [.31, 1.16, 1.95]:
			g.box(carga, Vector3(.815 * lado, 1.27, z), Vector3(.06, .75, .063), "#694531")
		for y in [1., 1.17, 1.55]:
			g.box(carga, Vector3(.78 * lado, y, 1.14), Vector3(.05, .13, 1.72), "#a38154")
		g.box(carga, Vector3(.855 * lado, 1.39, 1.13), Vector3(.028, .34, 1.68), "#e9d5a5")
		g.label(carga, Copy.t("feria.cartel"), Vector3(.874 * lado, 1.39, 1.13), 1.48, "#80301f", PI / 2 * lado)
	for k in 6:
		var centro := Vector3(.36 if k % 2 else -.36, 1., .56 + .54 * floorf(k * .5))
		g.box(carga, centro, Vector3(.69, .16, .51), "#543925")
		for lado in [-1, 1]:
			for h in [.13, .25]:
				g.box(carga, centro + Vector3(0, h, .247 * lado), Vector3(.69, .09, .02), "#b78956")
				g.box(carga, centro + Vector3(.338 * lado, h, 0), Vector3(.02, .09, .51), "#90653d")
		for i in 12:
			var p := centro + Vector3(-.238 + (i % 4) * .158, .27 + .035 * sin(i + k), -.154 + floorf(i / 4) * .154)
			g.box(carga, p, Vector3(.129, .123, .136), ["#c3462b", "#8a9949", "#d69838", "#a5b446", "#9c2721", "#d5a765"][k], false, 0., .22 * sin(i)).rotation.z = (
				.33 * sin(i + k)
			)
	g.box(carga, Vector3(0, 1.76, -.44), Vector3(.14, .18, .16), "#303b36")
	for i in 4:
		g.cyl(carga, Vector3(0, 1.92, -.34 - .082 * i), .075 + .036 * i, .086, "#a4ac9e", 12).rotation.x = PI / 2
	g.cyl(carga, Vector3(0, 1.92, -.633), .158, .016, "#333830", 12).rotation.x = PI / 2
	g.cyl(carga, Vector3(0, 1.92, -.66), .052, .07, "#bbb497", 8).rotation.x = PI / 2
	g.fundir(carga)


func _etapa(_nombre):
	fase(d.fase)


func fase(id):
	if id in ["pueblo", "regreso", "turno"] and andando:
		return
	voz.stop()
	motor.stop()
	velocidad = 0.
	espera = 0.
	parada = 0
	pregon = -1.
	andando = false
	chata.hide()
	chata.get_node("Casco").collision_layer = 0
	zona.collision_layer = 0
	set_process(id in ["pueblo", "regreso", "turno", "comprobar"])


func _sonar(clip, altura := 1.):
	voz.stream = clip
	voz.pitch_scale = altura
	voz.volume_db = -7. if clip == TOQUE else -3.
	voz.play()


func _process(dt):
	if not d.activo or j.pausa or j.ui.modo != "" or j.lectura != "":
		return
	var p: Vector3 = j.nico.position
	if d.fase == "comprobar":
		if d.datos.get("feria_oida", false) and not d.datos.has("eco_feria") and p.distance_to(Vector3(50, 0, 31)) < 9.:
			d.datos.eco_feria = true
			voz.position = Vector3(50, 1.7, 49)
			_sonar(TOQUE, .74)
			set_process(false)
		return
	if not andando:
		if d.datos.has("fin_feria") or absf(p.x - 50.) > 29. or p.z < 34. or p.z > 95.:
			return
		andando = true
		chata.position = Vector3(51.53, -.052, 114.)
		chata.show()
		chata.get_node("Casco").collision_layer = 1
		motor.play()
	voz.position = chata.position + Vector3(0, 1.9, -.5)
	if pregon >= 0:
		pregon -= dt
		if pregon < 0:
			_sonar(VOZ)
			if p.distance_squared_to(voz.position) < 900.:
				d.datos.feria_oida = true
	if espera > 0:
		if p.distance_squared_to(chata.position) > 6.25:
			espera -= dt
		if espera <= 0:
			zona.collision_layer = 0
			motor.play()
		return
	var falta: float = chata.position.z - PARADAS[parada]
	# El remís ocupa media calzada frente al taller. Dejar libre la mano contraria.
	var bici = d.vida.calle.bici
	if (
		bici.visible
		and absf(bici.position.x - chata.position.x) < 1.45
		and chata.position.z - bici.position.z > 0.
		and chata.position.z - bici.position.z < 5.
	):
		velocidad = 0.
		return
	var delante: float = chata.position.z - p.z
	if absf(chata.position.x - p.x) < 1.75 and delante > 0. and delante < 4.5:
		velocidad = 0.
		return
	velocidad = move_toward(velocidad, minf(4.9, sqrt(5. * falta)), dt * 3.)
	var paso := minf(velocidad * dt, falta)
	chata.position.z -= paso
	var z := chata.position.z
	chata.position.x = _carril(z)
	chata.rotation.y = atan((_carril(z + .2) - _carril(z - .2)) / .4)
	for rueda in chata.get_node("Ruedas").get_children():
		rueda.rotation.x -= paso / .313
	if falta - paso > .01:
		return
	parada += 1
	if parada == 3:
		d.datos.fin_feria = true
		fase("")
		return
	velocidad = 0.
	motor.stop()
	zona.collision_layer = 2
	espera = 17. if parada == 1 else 32.
	if parada == 1:
		_sonar(TOQUE)
		pregon = 1.45
	else:
		pregon = .4


func saludar():
	if espera <= 0.:
		return
	voz.stop()
	pregon = -1.
	# Desde la segunda vez, Aníbal cuenta los vehículos que reconoce (rutinas.gd).
	if d.datos.has("feriante") and d.vida.rutinas.hablar("feriante"):
		return
	if d.datos.has("feriante"):
		d.hablar("feria_fin", "feriante", Copy.t("feria.otra"), [Copy.t("feria.chau")])
	else:
		d.hablar("feria_inicio", "feriante", Copy.t("feria.saludo"), [Copy.t("feria.pedido"), Copy.t("feria.ruta")])


func responder(nodo, i):
	if nodo == "feria_inicio":
		d.datos.feriante = i
		d.guardar()
		d.hablar(
			"feria_fin",
			"feriante",
			Copy.t("feria.encargo") if i == 0 else Copy.t("feria.camino"),
			[Copy.t("feria.chau")]
		)


func _carril(z: float) -> float:
	return 51.53 - 1.59 * (smoothstep(73., 80., z) - smoothstep(91., 99., z))
