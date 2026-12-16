extends Node3D
## Vecinos de El Tala. Las charlas son opcionales y no consumen el próximo objetivo.
const Copy = preload("res://copy.gd")
const BANCO := Vector3(62.35, -.06, 72.18)
const ESQUINAS := [Vector3(54.6, -.07, 56.8), Vector3(90.7, -.07, 56.8)]
const CICLO := 62.
const RADIO := 1.52
var j
var banco
var ciclista
var peaton
var bici := preload("res://bicicleta.gd").new()
var recorrido := 21.
var velocidad := 3.2
var destino := 1
var descanso := 0.
var charlas := {}


func montar(juego):
	j = juego
	process_priority = 2
	# Nombre, primer encuentro, reencuentro, dos preguntas y sus respuestas.
	charlas = {
		"vec_banco": [Copy.t("plaza.nombre"), Copy.t("plaza.hola"), Copy.t("plaza.otra"),
			Copy.t("plaza.a"), Copy.t("plaza.b"), Copy.t("plaza.ra"), Copy.t("plaza.rb")],
		"vec_ciclista": [Copy.t("pedal.nombre"), Copy.t("pedal.hola"), Copy.t("pedal.otra"),
			Copy.t("pedal.a"), Copy.t("pedal.b"), Copy.t("pedal.ra"), Copy.t("pedal.rb")],
		"vec_peaton": [Copy.t("vereda.nombre"), Copy.t("vereda.hola"), Copy.t("vereda.otra"),
			Copy.t("vereda.a"), Copy.t("vereda.b"), Copy.t("vereda.ra"), Copy.t("vereda.rb")],
		"vec_pibe": [Copy.t("lito.pibe"), Copy.t("gol.hola"), Copy.t("gol.otra"),
			Copy.t("gol.a"), Copy.t("gol.b"), Copy.t("gol.ra"), Copy.t("gol.rb")]
	}
	banco = j.gente.vecino(j.g, "vec_banco", charlas.vec_banco[0], .98, "#ba8563", "#aaa49a", "#837448", "#474341")
	peaton = j.gente.vecino(j.g, "vec_peaton", charlas.vec_peaton[0], .94, "#d29a76", "#573a2d", "#925647", "#343a55")
	ciclista = j.gente.vecino(j.g, "vec_ciclista", charlas.vec_ciclista[0], 1., "#bd8465", "#372819", "#547569", "#303444")
	banco.area.position.y -= .32
	ciclista.area.position.y += .15
	add_child(bici)
	bici.montar(j, true)
	bici.hide()


func dia(visible_de_dia: bool):
	set_process(visible_de_dia)
	if not visible_de_dia:
		for a in [banco, peaton, ciclista]:
			j.gente.ocultar(a.id)
		bici.hide()


func hablar(id: String):
	var ficha: Array = charlas[id]
	var visto: bool = j.desvio.datos.get(id, false)
	if id == peaton.id or id == "vec_pibe":
		var a = j.gente._actores[id]
		a.camino.clear()
		var dir: Vector3 = j.nico.position - a.raiz.position
		a.rumbo = atan2(dir.x, dir.z)
	if id == ciclista.id:
		velocidad = 0.
	j.historia.hablar("d/barrio_" + id, ficha[0], ficha[2 if visto else 1],
		[ficha[3], ficha[4], Copy.t("calle.chau")], id)


func responder(id: String, i: int):
	if i >= 2:
		return
	var ficha: Array = charlas[id]
	j.desvio.datos[id] = true
	j.desvio.guardar()
	j.historia.hablar("d/barrio_fin", ficha[0], ficha[5 + i], [Copy.t("calle.seguir")], id)


func _process(dt: float):
	if j.pausa:
		return
	var p: Vector3 = j.nico.position
	if p.distance_squared_to(BANCO) < 36. * 36.:
		if not banco.raiz.visible:
			j.gente.ubicar(banco.id, BANCO, -.35)
		_sentado()
	elif banco.raiz.visible:
		j.gente.ocultar(banco.id)
	if p.distance_squared_to(Vector3(73, 0, 56.8)) < 53. * 53.:
		if not peaton.raiz.visible:
			j.gente.ubicar(peaton.id, ESQUINAS[1 - destino], PI / 2. if destino else -PI / 2.)
		if peaton.camino.is_empty() and j.ui.modo == "":
			descanso -= dt
			if descanso <= 0.:
				if peaton.raiz.position.distance_to(ESQUINAS[destino]) < .3:
					destino = 1 - destino
					descanso = 5.6
					j.gente.gesto(peaton.id, "reloj")
				else:
					j.gente.andar(peaton.id, [ESQUINAS[destino]], 1.28, PI if destino else 0.)
	elif peaton.raiz.visible:
		j.gente.ocultar(peaton.id)
	_pedalear(p, dt)


# Rectas por ambas manos de Los Talas, unidas con dos medias vueltas tangentes.
func _circuito(metros: float) -> Vector3:
	var tramo := CICLO + PI * RADIO
	var lado := 1. if metros < tramo else -1.
	var s := fposmod(metros, tramo)
	var ang := maxf(s - CICLO, 0.) / RADIO
	return Vector3(50. - lado * RADIO * cos(ang), -.074,
		73. + lado * (minf(s, CICLO) - CICLO * .5 + RADIO * sin(ang)))


func _pedalear(p: Vector3, dt: float):
	var origen := _circuito(recorrido)
	var rumbo := (_circuito(recorrido + .04) - origen).normalized()
	var cerca := p.distance_squared_to(origen) < 40. * 40.
	var frenar: bool = j.historia.quien == ciclista.id and j.ui.modo == "dialogo"
	if cerca and p.distance_squared_to(origen + rumbo * 1.55) < 1.38 * 1.38:
		frenar = true
	var curva := fposmod(recorrido, CICLO + PI * RADIO) > CICLO - 1.6
	velocidad = move_toward(velocidad, 0. if frenar else (1.65 if curva else 3.45), dt * (7. if frenar else 2.1))
	var paso := velocidad * dt
	recorrido = fposmod(recorrido + paso, 2. * (CICLO + PI * RADIO))
	if not cerca:
		if bici.visible:
			bici.hide()
			j.gente.ocultar(ciclista.id)
		return
	var yaw := atan2(rumbo.x, rumbo.z)
	if not bici.visible:
		bici.show()
		j.gente.ubicar(ciclista.id, origen, yaw)
	bici.position = origen
	bici.rotation.y = yaw + PI
	for rueda in bici.ruedas:
		rueda.rotate_x(-paso / .33)
	bici.pedales.rotate_x(-paso / .76)
	ciclista.raiz.position = origen - rumbo * .21
	ciclista.raiz.rotation.y = yaw
	ciclista.rumbo = yaw
	ciclista.pelvis.position = Vector3(0, 1.048, 0)
	ciclista.cuerpo.rotation.x = .38
	for i in 2:
		var lado := float(i * 2 - 1)
		var mano := bici.to_global(Vector3(-lado * .255, 1.12, -.36))
		j.gente._alcanzar(ciclista, i, 1., ciclista.cuerpo.to_local(mano), Vector3(lado, -1., 0.))
		var pie := bici.pedales.to_global(Vector3(-lado * .12, -lado * .15, 0))
		var local: Vector3 = ciclista.pelvis.to_local(pie)
		_pierna(ciclista, i, local.z - .06, -local.y - .092)


func _sentado():
	banco.pelvis.position = Vector3(0, .625, 0)
	banco.cuerpo.rotation.x = .14
	if j.historia.quien != banco.id:
		banco.cabeza.rotation.y = .53 * sin(banco.tiempo * .83)
	for i in 2:
		var lado := float(i * 2 - 1)
		_pierna(banco, i, .42, .52)
		j.gente._alcanzar(banco, i, 1., Vector3(lado * .122, .106, .35), Vector3(lado, -.75, -.25))


func _pierna(a, i: int, z: float, y: float):
	var flex := acos(clampf((z*z + y*y - .42*.42 - .41*.41) / (2. * .42 * .41), -1., 1.))
	var giro := -atan2(z, y) - atan2(.41 * sin(flex), .42 + .41 * cos(flex))
	a.muslos[i].rotation = Vector3(giro, 0, 0)
	a.rodillas[i].rotation.x = flex
	a.pies[i].rotation = Vector3(-giro - flex, 0, 0)
