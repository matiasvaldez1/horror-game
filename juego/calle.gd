extends Node3D
## Vecinos de El Tala. Las charlas son opcionales y no consumen el próximo objetivo.
const Copy = preload("res://copy.gd")
const BANCO := Vector3(62.35, -.06, 72.18)
const ESQUINAS := [Vector3(54.6, -.07, 56.8), Vector3(90.7, -.07, 56.8)]
const CICLO := 62.
const RADIO := 1.52
var j
var banco
# Vereda de la FM y lado exterior del alambrado. Dejar libre la calle.
const ORILLAS := {
	"vec_corral": [Vector3(55.3, -.09, 4.1), Vector3(55.3, -.09, 9.7)],
	"vec_fm": [Vector3(71.3, -.08, 51.3), Vector3(66.5, -.08, 51.3)]
}
var _destino := {"vec_corral": 1, "vec_fm": 1}
var _demora := {"vec_corral": 4., "vec_fm": 7.}
var tito
var ciclista
var peaton
var bici := preload("res://bicicleta.gd").new()
var recorrido := 21.
var velocidad := 3.2
var descanso := 0.
var charlas := {}
var _ramas: Array[int] = []
var repreguntas := {}
var compra := Node3D.new()
var _parada := 0.
var _vuelta := 0
var _al_kiosco := false
var _tiempo_lito := 0.
var _paso_lito := 0
var _sentarse := 1.
var _salida := 0.
var _vecina := 0
# Cuadra, almacén y vuelta a la esquina. La mano del que sale queda libre.
const RECADO := [ESQUINAS[1], Vector3(53., -.07, 56.8), Vector3(46.23, 0., 59.93), ESQUINAS[0]]
const RADIO_LITO := Vector3(44.25, -.055, 87.87)
const KIOSCO := Vector3(46.26, 0., 61.78)
const PARADA := 21.8


func montar(juego):
	j = juego
	process_priority = 2
	# Nombre, primer encuentro, reencuentro, dos preguntas y sus respuestas.
	charlas = {
		"vec_banco":
		[
			Copy.t("abuelo.nombre"),
			Copy.t("abuelo.saludo"),
			Copy.t("abuelo.reencuentro"),
			Copy.t("abuelo.pregunta_nieto"),
			Copy.t("abuelo.pregunta_horario"),
			Copy.t("abuelo.respuesta_nieto"),
			Copy.t("abuelo.respuesta_horario")
		],
		"vec_ciclista":
		[
			Copy.t("ciclista.nombre"),
			Copy.t("ciclista.saludo"),
			Copy.t("ciclista.reencuentro"),
			Copy.t("ciclista.pregunta_llave"),
			Copy.t("ciclista.pregunta_cantera"),
			Copy.t("ciclista.respuesta_llave"),
			Copy.t("ciclista.respuesta_cantera")
		],
		"vec_peaton":
		[
			Copy.t("vecina.nombre"),
			Copy.t("vecina.saludo"),
			Copy.t("vecina.reencuentro"),
			Copy.t("vecina.pregunta_horario"),
			Copy.t("vecina.pregunta_cierre"),
			Copy.t("vecina.respuesta_horario"),
			Copy.t("vecina.respuesta_cierre")
		],
		"vec_pibe":
		[
			Copy.t("nieto.nombre"),
			Copy.t("nieto.saludo"),
			Copy.t("nieto.reencuentro"),
			Copy.t("nieto.pregunta_rival"),
			Copy.t("nieto.pregunta_cancha"),
			Copy.t("nieto.respuesta_rival"),
			Copy.t("nieto.respuesta_cancha")
		]
	}
	# Cada tema vuelve con un comentario y una repregunta. Las partidas
	# 2.5 sólo guardaban el saludo, de modo que ambos temas quedan disponibles.
	repreguntas = {
		"vec_banco":
		[
			Copy.t("abuelo.retoma_nieto"),
			Copy.t("abuelo.retoma_horario"),
			Copy.t("abuelo.pregunta_alquiler"),
			Copy.t("abuelo.pregunta_luz"),
			Copy.t("abuelo.respuesta_alquiler"),
			Copy.t("abuelo.respuesta_luz")
		],
		"vec_peaton":
		[
			Copy.t("vecina.retoma_horario"),
			Copy.t("vecina.retoma_cierre"),
			Copy.t("vecina.pregunta_marido"),
			Copy.t("vecina.pregunta_procedencia"),
			Copy.t("vecina.respuesta_marido"),
			Copy.t("vecina.respuesta_procedencia")
		],
		"vec_ciclista":
		[
			Copy.t("ciclista.retoma_llave"),
			Copy.t("ciclista.retoma_cantera"),
			Copy.t("ciclista.pregunta_eje"),
			Copy.t("ciclista.pregunta_camioneta"),
			Copy.t("ciclista.respuesta_eje"),
			Copy.t("ciclista.respuesta_camioneta")
		],
		"vec_pibe":
		[
			Copy.t("nieto.retoma_rival"),
			Copy.t("nieto.retoma_cancha"),
			Copy.t("nieto.pregunta_marcador"),
			Copy.t("nieto.pregunta_pelota"),
			Copy.t("nieto.respuesta_marcador"),
			Copy.t("nieto.respuesta_pelota")
		]
	}
	charlas.vec_tito = [
		Copy.t("tito.nombre"),
		Copy.t("tito.saludo"),
		Copy.t("tito.reencuentro"),
		Copy.t("tito.pregunta_llamada"),
		Copy.t("tito.pregunta_espera"),
		Copy.t("tito.respuesta_llamada"),
		Copy.t("tito.respuesta_espera")
	]
	repreguntas.vec_tito = [
		Copy.t("tito.retoma_llamada"),
		Copy.t("tito.retoma_espera"),
		Copy.t("tito.pregunta_auto"),
		Copy.t("tito.pregunta_camioneta"),
		Copy.t("tito.respuesta_auto"),
		Copy.t("tito.respuesta_camioneta")
	]
	charlas.vec_corral = [
		Copy.t("corral.nombre"),
		Copy.t("corral.saludo"),
		Copy.t("corral.reencuentro"),
		Copy.t("corral.pregunta_a"),
		Copy.t("corral.pregunta_b"),
		Copy.t("corral.respuesta_a"),
		Copy.t("corral.respuesta_b")
	]
	repreguntas.vec_corral = [
		Copy.t("corral.retoma_a"),
		Copy.t("corral.retoma_b"),
		Copy.t("corral.repregunta_a"),
		Copy.t("corral.repregunta_b"),
		Copy.t("corral.detalle_a"),
		Copy.t("corral.detalle_b")
	]
	charlas.vec_fm = [
		Copy.t("fm.nombre"),
		Copy.t("fm.saludo"),
		Copy.t("fm.reencuentro"),
		Copy.t("fm.pregunta_a"),
		Copy.t("fm.pregunta_b"),
		Copy.t("fm.respuesta_a"),
		Copy.t("fm.respuesta_b")
	]
	repreguntas.vec_fm = [
		Copy.t("fm.retoma_a"),
		Copy.t("fm.retoma_b"),
		Copy.t("fm.repregunta_a"),
		Copy.t("fm.repregunta_b"),
		Copy.t("fm.detalle_a"),
		Copy.t("fm.detalle_b")
	]
	j.gente.vecino(j.g, "vec_corral", charlas.vec_corral[0], 1.01, "#ae7955", "#675544", "#7b6746", "#3b493f")
	j.gente.vecino(j.g, "vec_fm", charlas.vec_fm[0], .96, "#c68e72", "#413338", "#567372", "#3b3e54")
	for id in ORILLAS:
		j.gente.ocultar(id)
	tito = j.gente.vecino(j.g, "vec_tito", charlas.vec_tito[0], 1.02, "#ad7350", "#54504a", "#454e68", "#584939")
	j.gente.ocultar("vec_tito")
	banco = j.gente.vecino(j.g, "vec_banco", charlas.vec_banco[0], .98, "#ba8563", "#aaa49a", "#837448", "#474341")
	peaton = j.gente.vecino(j.g, "vec_peaton", charlas.vec_peaton[0], .94, "#d29a76", "#573a2d", "#925647", "#343a55")
	ciclista = j.gente.vecino(
		j.g, "vec_ciclista", charlas.vec_ciclista[0], 1., "#bd8465", "#372819", "#547569", "#303444"
	)
	peaton.munecas[0].add_child(compra)
	j.g.box(compra, Vector3(0, -.34, .02), Vector3(.21, .28, .23), "#b3b7a3")
	for z in [-.06, .09]:
		for lado in [-1., 1.]:
			var asa = j.g.box(compra, Vector3(.033 * lado, -.143, z), Vector3(.023, .155, .025), "#cacbb8")
			asa.rotation.z = .45 * lado
	j.g.box(compra, Vector3(-.107, -.32, .02), Vector3(.005, .063, .18), "#577659")
	j.g.fundir(compra)
	compra.hide()
	banco.area.position.y -= .32
	ciclista.area.position.y += .15
	add_child(bici)
	bici.montar(j, true)
	bici.hide()


func dia(visible_de_dia: bool):
	set_process(visible_de_dia)
	if not visible_de_dia:
		j.desvio.vida.picadito.dia(false)
		bici.rotation.z = 0.
		_tiempo_lito = 0.
		_paso_lito = 0
		_salida = 0.
		_sentarse = 1.
		_parada = 0.
		_al_kiosco = false
		for id in ORILLAS:
			j.gente.ocultar(id)
		for a in [banco, peaton, ciclista]:
			j.gente.ocultar(a.id)
		bici.hide()


func club(abierto: bool):
	if abierto:
		j.gente.ubicar("vec_tito", Vector3(79.5, -.07, 103.2), PI - .32)
		j.gente.gesto("vec_tito", "peso")
	else:
		j.gente.ocultar("vec_tito")


func hablar(id: String):
	if id == "vec_tito":
		j.gente.gesto(id, "negar" if j.desvio.datos.has(id) else "buscar_adentro")
	var ficha: Array = charlas[id]
	var visto: bool = j.desvio.datos.get(id, false)
	if id in ORILLAS or id == peaton.id or id == "vec_pibe" or (id == banco.id and _salida > 0.):
		var a = j.gente._actores[id]
		a.camino.clear()
		var dir: Vector3 = j.nico.position - a.raiz.position
		a.rumbo = atan2(dir.x, dir.z)
	if id == ciclista.id:
		velocidad = 0.
		if _parada > 0.:
			ciclista.camino.clear()
	# Cada opción apunta a su tema original aun cuando el otro ya se agotó.
	# Así una pregunta omitida no mueve la pista que usa Beto más adelante.
	var datos: Dictionary = j.desvio.datos
	var temas := int(datos.get("temas_" + id, 0))
	var agotados := int(datos.get("agotados_" + id, 0))
	var otra: Array = repreguntas[id]
	var saludo := _saludo(id, ficha[2 if visto else 1], temas, agotados)
	var opciones := []
	_ramas.clear()
	if id in ["vec_banco", "vec_pibe"] and j.desvio.vida.picadito.vuelta:
		# Ahora caminan juntos. Ya no tiene sentido preguntar cuánto se quedan.
		var abuelo := id == "vec_banco"
		if (agotados & 4) == 0:
			_ramas.append(2)
			opciones.append(Copy.t("abuelo.vuelta_pregunta") if abuelo else Copy.t("nieto.vuelta_pregunta"))
	elif (agotados & 3) != 3:
		for tema in 2:
			if agotados & (1 << tema):
				continue
			_ramas.append(tema)
			if temas & (1 << tema):
				opciones.append(Copy.t("tito.otra_camioneta") if _cruce(id, tema) else otra[2 + tema])
			else:
				opciones.append(ficha[3 + tema])
	# Lo que sabe por otros (rutinas.gd) va al final, antes de despedirse.
	opciones.append_array(j.desvio.vida.rutinas.extras(id))
	opciones.append(Copy.t("conversacion.chau"))
	j.historia.hablar("d/barrio_" + id, ficha[0], saludo, opciones, id)


func _cruce(id: String, tema: int) -> bool:
	return id == "vec_tito" and tema == 1 and (int(j.desvio.datos.get("temas_vec_peaton", 0)) & 2) != 0


func _saludo(id: String, normal: String, temas: int, agotados: int) -> String:
	var datos: Dictionary = j.desvio.datos
	var vuelta: bool = j.desvio.vida.picadito.vuelta
	if id == "vec_banco" and vuelta:
		return Copy.t("abuelo.vuelta_tarde") if j.desvio.fase == "turno" else Copy.t("abuelo.vuelta")
	if id == "vec_pibe" and vuelta:
		return Copy.t("nieto.vuelta")
	if (agotados & 3) == 3:
		match id:
			"vec_banco":
				return Copy.t("abuelo.despedida")
			"vec_pibe":
				return Copy.t("nieto.despedida")
			"vec_peaton":
				return Copy.t("vecina.despedida")
			"vec_tito":
				return Copy.t("tito.despedida")
		return normal
	if temas != 0:
		var ultimo := int(datos.get("ultimo_" + id, 0))
		if temas & ~agotados:
			# Una repregunta en el otro tema puede seguir pendiente.
			return repreguntas[id][1 - ultimo if agotados & (1 << ultimo) else ultimo]
		match id:
			"vec_banco":
				return Copy.t("abuelo.al_paso")
			"vec_pibe":
				return Copy.t("nieto.al_paso")
			"vec_peaton":
				return Copy.t("vecina.al_paso")
			"vec_tito":
				return Copy.t("tito.otra_vuelta") if j.desvio.fase in ["clio", "ruben"] else Copy.t("tito.demora")
		return normal
	match id:
		"vec_banco":
			if int(datos.get("agotados_vec_pibe", 0)) & 1:
				return Copy.t("abuelo.arquero")
			if int(datos.get("temas_vec_pibe", 0)) & 2:
				return Copy.t("abuelo.otra_pelota")
		"vec_pibe":
			if int(datos.get("temas_vec_banco", 0)) & 1:
				return Copy.t("nieto.cinco")
		"vec_peaton":
			if j.desvio.fase == "turno":
				return Copy.t("vecina.tarde")
			if compra.visible:
				return Copy.t("vecina.bolsas")
		"vec_tito":
			if j.desvio.fase in ["clio", "ruben"]:
				return Copy.t("tito.ya_tarde")
			if j.desvio.fase == "matrimonio":
				return Copy.t("tito.lluvia")
		"vec_ciclista":
			if _parada > 0.:
				return Copy.t("ciclista.indica_kiosco")
	return normal


func responder(id: String, i: int):
	if i >= _ramas.size():
		j.desvio.vida.rutinas.elegir(id, i - _ramas.size())
		return
	var tema := _ramas[i]
	var ficha: Array = charlas[id]
	var datos: Dictionary = j.desvio.datos
	var temas := int(datos.get("temas_" + id, 0))
	var respuesta: String
	if tema == 2 or temas & (1 << tema):
		datos["agotados_" + id] = int(datos.get("agotados_" + id, 0)) | (1 << tema)
		if tema == 2:
			respuesta = Copy.t("abuelo.vuelta_respuesta") if id == "vec_banco" else Copy.t("nieto.vuelta_respuesta")
		else:
			respuesta = Copy.t("tito.otra_respuesta") if _cruce(id, tema) else repreguntas[id][4 + tema]
	else:
		respuesta = ficha[5 + tema]
		datos["ultimo_" + id] = tema
		datos["temas_" + id] = temas | (1 << tema)
	datos[id] = true
	j.desvio.guardar()
	j.historia.hablar("d/barrio_fin", ficha[0], respuesta, [Copy.t("conversacion.seguir")], id)


func _process(dt: float):
	if j.pausa:
		return
	var p: Vector3 = j.nico.position
	_orillas(dt, p)
	_casa(dt, p)
	_plaza(dt, p)
	_mandado(dt, p)
	_pedalear(p, dt)


func _orillas(dt: float, p: Vector3):
	for id in ORILLAS:
		var a = j.gente._actores[id]
		var puntos: Array = ORILLAS[id]
		var lejos := p.distance_squared_to(puntos[0])
		if lejos > 48. * 48.:
			if a.raiz.visible:
				j.gente.ocultar(id)
			continue
		var rumbo := PI / 2. if id == "vec_corral" else PI
		if not a.raiz.visible:
			if lejos > 42. * 42.:
				continue
			j.gente.ubicar(id, puntos[1 - _destino[id]], rumbo)
		if j.ui.modo != "" or p.distance_squared_to(a.raiz.position) < 3.24:
			a.camino.clear()
			continue
		if not a.camino.is_empty():
			continue
		_demora[id] -= dt
		if _demora[id] > 0.:
			continue
		var destino: Vector3 = puntos[_destino[id]]
		if a.raiz.position.distance_to(destino) > .25:
			j.gente.andar(id, [destino], .92 if id == "vec_corral" else 1.12, rumbo)
		else:
			_destino[id] = 1 - _destino[id]
			_demora[id] = 12. if id == "vec_corral" else 17.
			j.gente.gesto(id, "menton" if id == "vec_corral" else "reloj")


func _casa(dt: float, p: Vector3):
	var lito = j.gente._actores.vec_lito
	if not lito.raiz.visible:
		_tiempo_lito = 0.
		_paso_lito = 0
		return
	if j.historia.quien == lito.id or p.distance_squared_to(lito.raiz.position) < 3.6:
		lito.camino.clear()
		return
	if not lito.camino.is_empty():
		return
	_tiempo_lito += dt
	if _tiempo_lito < 5.:
		return
	_tiempo_lito = 0.
	_paso_lito = (_paso_lito + 1) % 4
	match _paso_lito:
		1:
			j.gente.andar(lito.id, [Vector3(44.21, -.055, 89.16), RADIO_LITO], .88, PI / 2.)
		2:
			j.gente.gesto(lito.id, "reloj")
		3:
			j.gente.andar(lito.id, [Vector3(44.21, -.055, 89.16), j.desvio.vida.CASA.LITO], .93, 2.65)
		0:
			j.gente.reposo(lito.id, "menton", 2.2)


func _mandado(dt: float, p: Vector3):
	if p.distance_squared_to(Vector3(69, 0, 56.8)) > 54. * 54.:
		if peaton.raiz.visible:
			j.gente.ocultar(peaton.id)
		return
	if not peaton.raiz.visible:
		j.gente.ubicar(peaton.id, RECADO[(_vecina + 3) % 4], PI / 2. if _vecina == 0 else -PI / 2.)
	if not peaton.camino.is_empty() or j.ui.modo != "":
		return
	descanso -= dt
	if descanso > 0.:
		if _vecina == 3 and descanso < 3.:
			compra.show()
		return
	if peaton.raiz.position.distance_to(RECADO[_vecina]) < .3:
		if _vecina == 0:
			compra.hide()
			j.gente.gesto(peaton.id, "reloj")
			descanso = 6.1
		elif _vecina == 2:
			j.gente.gesto(peaton.id, "pedir")
			descanso = 8.2
		_vecina = (_vecina + 1) % 4
	else:
		j.gente.andar(peaton.id, [RECADO[_vecina]], 1.16 if compra.visible else 1.34, -PI / 2. if _vecina == 2 else 0.)


func _plaza(dt: float, p: Vector3):
	if p.distance_squared_to(BANCO) > 38. * 38.:
		if banco.raiz.visible:
			j.gente.ocultar(banco.id)
		return
	var juego = j.desvio.vida.picadito
	if not banco.raiz.visible:
		if juego.vuelta:
			_sentarse = 0.
			j.gente.ubicar(banco.id, juego.DESTINO + Vector3(-.68, 0, 0), PI / 2.)
		else:
			j.gente.ubicar(banco.id, BANCO, -.35)
	if j.ui.modo == "" and j.desvio.fase in ["regreso", "turno"]:
		_salida += dt
		if _salida >= 12. and juego.visible and not juego.vuelta and not juego.tiro and juego.atencion <= 0.:
			juego.regresar()
	if not juego.vuelta:
		_sentado()
		return
	_sentarse = move_toward(_sentarse, 0., dt * 1.45)
	if _sentarse > 0.:
		_sentado()
		return
	banco.area.position.y = 1.327 * banco.escala
	if j.ui.modo == "" and banco.camino.is_empty() and banco.raiz.position.distance_to(juego.DESTINO) > 1.:
		var camino := [juego.DESTINO + Vector3(-.68, 0, 0)]
		if banco.raiz.position.z < 72.6:
			camino.push_front(BANCO + Vector3(0., 0., .68))
		j.gente.andar(banco.id, camino, 1.08, PI / 2.)


# Rectas por ambas manos de Los Talas, unidas con dos medias vueltas tangentes.
func _circuito(metros: float) -> Vector3:
	var tramo := CICLO + PI * RADIO
	var lado := 1. if metros < tramo else -1.
	var s := fposmod(metros, tramo)
	var ang := maxf(s - CICLO, 0.) / RADIO
	var z := 73. + lado * (minf(s, CICLO) - CICLO * .5 + RADIO * sin(ang))
	var x := 50. - lado * RADIO * cos(ang)
	# En la vuelta hay que abrirse para no atravesar el remís ni al mecánico.
	if lado < 0.:
		x -= 1.63 * (smoothstep(76., 82., z) - smoothstep(90., 96., z))
	elif _al_kiosco:
		x -= 1.50 * (smoothstep(57., 63., z) - smoothstep(65., 70., z))
	return Vector3(x, -.074, z)


func _pedalear(p: Vector3, dt: float):
	if _parada > 0.:
		_comprar(dt)
		return
	var origen := _circuito(recorrido)
	var rumbo := (_circuito(recorrido + .04) - origen).normalized()
	var cerca := p.distance_squared_to(origen) < 40. * 40.
	var frenar: bool = j.historia.quien == ciclista.id and j.ui.modo == "dialogo"
	if cerca and p.distance_squared_to(origen + rumbo * 1.55) < 1.38 * 1.38:
		frenar = true
	if j.heredada and j.desvio.activo and j.desvio.feria and j.desvio.feria.andando and rumbo.z < -.5:
		var chata: Vector3 = j.desvio.feria.chata.position
		if absf(origen.x - chata.x) < 1.7 and origen.z > chata.z and origen.z - chata.z < 5.:
			frenar = true
	var curva := fposmod(recorrido, CICLO + PI * RADIO) > CICLO - 1.6
	var meta := 1.65 if curva else 3.45
	if _al_kiosco and recorrido < PARADA:
		meta = minf(meta, maxf(.44, sqrt((PARADA - recorrido) * 4.)))
	velocidad = move_toward(velocidad, 0. if frenar else meta, dt * (7. if frenar else 2.1))
	var paso := velocidad * dt
	if recorrido + paso >= 2. * (CICLO + PI * RADIO):
		_vuelta += 1
		_al_kiosco = _vuelta % 3 == 1
	elif _al_kiosco and recorrido < PARADA and recorrido + paso >= PARADA and cerca:
		_parada = .001
		paso = PARADA - recorrido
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


func _comprar(dt: float):
	if j.ui.modo != "":
		return
	_parada += dt
	if _parada < .85:
		var bajar := smoothstep(0., .85, _parada)
		_apoyar(bajar)
	elif _parada < 10.:
		if ciclista.camino.is_empty() and ciclista.raiz.position.distance_to(KIOSCO) > .15:
			j.gente.andar(ciclista.id, [KIOSCO], 1.15, -PI / 2.)
		if _parada - dt < 4. and _parada >= 4.:
			j.gente.gesto(ciclista.id, "pedir")
	elif _parada < 11.:
		if (
			ciclista.camino.is_empty()
			and ciclista.raiz.position.distance_to(bici.position + Vector3(-.48, 0, -.21)) > .12
		):
			j.gente.andar(ciclista.id, [bici.position + Vector3(-.48, 0, -.21)], 1.17, 0.)
		if not ciclista.camino.is_empty():
			_parada = 10.3
	else:
		_apoyar(1. - smoothstep(11., 11.85, _parada))
		if _parada >= 11.85:
			_parada = 0.
			velocidad = 0.


func _apoyar(bajar: float):
	bici.rotation.z = -.18 * bajar
	ciclista.raiz.position = bici.position + Vector3(-.48 * bajar, 0., -.21)
	ciclista.raiz.rotation.y = 0.
	ciclista.pelvis.position.y = lerpf(1.048, .887, bajar)
	ciclista.muslos[1].rotation.z = 1.42 * sin(PI * bajar)


func _sentado():
	banco.pelvis.position = banco.pelvis.position.lerp(Vector3(0, .625, 0), _sentarse)
	banco.area.position.y = 1.327 * banco.escala - .32 * _sentarse
	banco.cuerpo.rotation.x = .14
	if j.historia.quien != banco.id:
		var pelota = j.desvio.vida.picadito.pelota
		var dir: Vector3 = banco.raiz.to_local(pelota.global_position)
		var mirar := clampf(atan2(dir.x, dir.z), -.75, .75)
		banco.cabeza.rotation.y = mirar * _sentarse
	for i in 2:
		var lado := float(i * 2 - 1)
		_pierna(banco, i, .42 * _sentarse, lerpf(.795, .52, _sentarse))
		j.gente._alcanzar(banco, i, _sentarse, Vector3(lado * .122, .106, .35), Vector3(lado, -.75, -.25))


func _pierna(a, i: int, z: float, y: float):
	var flex := acos(clampf((z * z + y * y - .42 * .42 - .41 * .41) / (2. * .42 * .41), -1., 1.))
	var giro := -atan2(z, y) - atan2(.41 * sin(flex), .42 + .41 * cos(flex))
	a.muslos[i].rotation = Vector3(giro, 0, 0)
	a.rodillas[i].rotation.x = flex
	a.pies[i].rotation = Vector3(-giro - flex, 0, 0)
