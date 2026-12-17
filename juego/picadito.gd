extends Node3D
## Un chico ensaya pases cortos y corre a buscar la pelota antes de la tormenta.
const Copy = preload("res://copy.gd")
const ID := "vec_pibe"
const CENTRO := Vector3(61., -.07, 74.6)
const RADIO := .109
var j
var chico
var pelota := MeshInstance3D.new()
var sentido := 1.
var t := 0.
var tiro := false
var altura := 0.
var vertical := 0.
var avance := 0.
const DESTINO := Vector3(55.7, -.06, 72.85)
var atencion := 0.
var vuelta := false
var levantar := 0.
var _origen := Vector3.ZERO


func montar(juego):
	j = juego
	process_priority = 1
	chico = j.gente.vecino(j.g, ID, Copy.t("nieto.nombre"), .71, "#bf8865", "#38291e", "#60a5c8", "#1e2744")
	chico.cabeza.scale *= 1.14
	var esfera := SphereMesh.new()
	esfera.radius = RADIO
	esfera.height = RADIO * 2.
	esfera.radial_segments = 16
	esfera.rings = 8
	pelota.mesh = esfera
	var cuero := StandardMaterial3D.new()
	cuero.albedo_color = Color("#dfd7bf")
	pelota.material_override = cuero
	add_child(pelota)
	var parche := CylinderMesh.new()
	parche.radial_segments = 5
	parche.height = .012
	parche.top_radius = .039
	parche.bottom_radius = .042
	var negro := StandardMaterial3D.new()
	negro.albedo_color = Color("#302c29")
	parche.material = negro
	for eje in [Vector3.UP, Vector3.RIGHT, Vector3.BACK]:
		for signo in [-1., 1.]:
			var panel := MeshInstance3D.new()
			panel.mesh = parche
			panel.position = eje * signo * .099
			panel.quaternion = Quaternion(Vector3.UP, eje * signo)
			pelota.add_child(panel)
	dia(false)


func dia(hay_sol: bool):
	set_process(hay_sol)
	if not hay_sol:
		vuelta = false
		atencion = 0.
		_retirar()


func mirar_ruta():
	if visible and not vuelta and j.historia.quien != ID:
		atencion = 4.
		chico.camino.clear()
		chico.rumbo = PI
		j.gente.mirar(ID, Vector3(55., 1.6, -18.))


func regresar():
	vuelta = true
	levantar = 0.
	_origen = pelota.position
	chico.camino.clear()


func _guardar(dt: float):
	levantar += dt
	var mano := Vector3(-.2, .23, .15)
	var agacha := sin(PI * minf(1., levantar / 1.4))
	chico.cuerpo.rotation.x += agacha * 1.05
	chico.pelvis.position.y -= .25 * agacha
	for i in 2:
		chico.muslos[i].rotation.x -= .66 * agacha
		chico.rodillas[i].rotation.x += 1.3 * agacha
	var recoger := smoothstep(.45, 1.28, levantar)
	pelota.position = _origen.lerp(to_local(chico.cuerpo.to_global(mano)), recoger)
	j.gente._alcanzar(chico, 0, smoothstep(.05, .65, levantar), mano + Vector3(0, -.09, .015), Vector3(-1., -.65, 0.))
	if (
		levantar > 1.45
		and j.ui.modo == ""
		and chico.camino.is_empty()
		and chico.raiz.position.distance_to(DESTINO) > .14
	):
		j.gente.andar(ID, [DESTINO], 1.82, PI / 2.)


func _retirar():
	j.gente.ocultar(ID)
	hide()


func _process(dt: float):
	if j.pausa:
		return
	if j.nico.position.distance_squared_to(CENTRO) > 32. * 32.:
		if visible:
			_retirar()
		return
	if not visible:
		show()
		sentido = 1.
		t = 0.
		tiro = false
		if vuelta:
			levantar = 1.5
		j.gente.ubicar(ID, DESTINO if vuelta else CENTRO + Vector3.LEFT * 3.25, PI / 2.)
		pelota.position = CENTRO + Vector3(-2.93, RADIO, -.07)
	if vuelta:
		_guardar(dt)
		return
	var hablando: bool = j.historia.quien == ID and j.ui.modo == "dialogo"
	if hablando and not tiro:
		return
	if atencion > 0.:
		atencion = maxf(0., atencion - dt)
		if atencion <= 0.:
			j.gente.mirar(ID, null)
		elif not tiro:
			return
	if not tiro:
		chico.rumbo = sentido * PI / 2.
	t += dt
	if not tiro and t > .95:
		var golpe := minf((t - .95) / .48, 1.)
		chico.muslos[1].rotation.x = .54 * sin(golpe * TAU)
		chico.rodillas[1].rotation.x = .65 * sin(golpe * PI)
		if golpe >= .58:
			tiro = true
			t = 0.
			avance = 0.
			altura = 0.
			vertical = 2.3
			j.sonido.play_fx("perro_pique", pelota.global_position)
	elif tiro:
		var u := minf(t / 2.5, 1.)
		var x := 5.86 * u * (2. - u)
		pelota.rotate_z(-sentido * (x - avance) / RADIO)
		avance = x
		vertical -= 9.8 * dt
		altura += vertical * dt
		if altura < 0.:
			altura = 0.
			vertical = -vertical * .48 if vertical < -.5 else 0.
		pelota.position = CENTRO + Vector3(sentido * (x - 2.93), RADIO + altura, sentido * .07 * (2. * u - 1.))
		if not hablando and atencion <= 0. and t >= .34 and chico.camino.is_empty():
			if chico.raiz.position.distance_to(CENTRO + Vector3(sentido * 3.25, 0, 0)) < .1:
				sentido *= -1.
				tiro = false
				t = 0.
			else:
				j.gente.andar(ID, [CENTRO + Vector3(sentido * 3.25, 0, 0)], 2.35, -sentido * PI / 2.)
