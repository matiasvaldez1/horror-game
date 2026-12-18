extends Node
## El almuerzo queda de paso entre la llamada y el regreso al trabajo.
## La casa no cambia la misión principal, tampoco al cargar o salir a mitad de la charla.
const Copy = preload("res://copy.gd")
const PLANTA := preload("res://hogar.gd").PLANTA
const MAMA := "casa_mama"
var j
var d
var hogar
var madre
var sentandose: Tween
var _estaba := false
var _sentado := false
var _altura := 1.7


func montar(juego):
	j = juego
	d = j.desvio
	if not j.afueras:
		return
	hogar = j.afueras.hogar
	madre = j.gente.vecino(j.g, MAMA, Copy.t("casa.mama"), .946, "#cd9672", "#544035", "#813f45", "#57413a")
	j.historia.cambio_etapa.connect(_etapa)
	_etapa("")


func adentro() -> bool:
	return j != null and PLANTA.has_point(Vector2(j.nico.position.x, j.nico.position.z))


func retomar(en_casa: bool):
	if en_casa and hogar and d.fase in ["regreso", "pueblo"]:
		j.nico.position = Vector3(44., 0., 75.)
		j.nico.rotation.y = PI / 2
		j.nico.cam.rotation.x = 0.
		j.paseo.bici.position = Vector3(46.4, 0., 73.8)
		j.paseo.bici.rotation.y = 0.
		j.vecinos._alrededor(j.nico.position)
		_estaba = true


func _etapa(_id: String):
	if not hogar:
		return
	_pararse()
	_estaba = adentro()
	var abierto: bool = d.activo and d.fase in ["pueblo", "regreso"]
	hogar.gira = abierto and d.datos.get("ventilador_prendido", false)
	hogar.set_process(hogar.gira)
	hogar.tv.visible = d.datos.get("tele_prendida", true)
	hogar.abrir(abierto or _estaba, d.fase == "regreso" and not d.datos.get("almorzo", false))
	if abierto:
		j.gente.ubicar(MAMA, Vector3(42., -.07, 76.35), 1.7)
	else:
		j.gente.ocultar(MAMA)


func _process(_dt: float):
	if not hogar or not d.activo or j.pausa:
		return
	if _sentado and (not j.historia.pendiente.begins_with("d/casa_") or j.ui.modo == ""):
		_pararse()
	if d.fase not in ["pueblo", "regreso"] and not _estaba:
		return
	var dentro := adentro()
	if dentro != _estaba:
		_estaba = dentro
		if dentro or d.fase in ["pueblo", "regreso"]:
			d.guardar()
		elif d.fase not in ["pueblo", "regreso"]:
			hogar.abrir(false, false)
	if madre.raiz.visible and not madre.habla and j.nico.position.distance_squared_to(madre.raiz.position) < 10.:
		var dir: Vector3 = j.nico.position - madre.raiz.position
		madre.rumbo = atan2(dir.x, dir.z)


func texto(id: String) -> String:
	if id == "casa_plato":
		if d.datos.get("almorzo", false):
			return Copy.t("casa.accion_sobremesa")
		if d.fase == "regreso":
			return Copy.t("casa.accion_almorzar")
	if id == "casa_ventilador" and hogar and hogar.gira:
		return Copy.t("casa.apagar")
	return ""


func _decir(nodo: String, linea: String, opciones: Array):
	j.historia.hablar("d/casa_" + nodo, Copy.t("casa.mama"), linea, opciones, MAMA)


func accion(id: String) -> bool:
	if not hogar:
		return false
	if id == "casa_puerta":
		d.aviso(Copy.t("casa.cerrada"))
		return true
	if id not in [MAMA, "casa_plato"]:
		if not hogar.examinar(id):
			return false
		d.datos[id] = true
		if id == "casa_tele":
			d.datos.tele_prendida = hogar.tv.visible
		if id == "casa_ventilador":
			d.datos.ventilador_prendido = hogar.gira
		d.guardar()
		return true
	if d.fase not in ["pueblo", "regreso"]:
		return false
	if d.fase == "pueblo":
		_decir("fin", Copy.t("casa.temprano"), [Copy.t("casa.antes_de_comer")])
	elif d.datos.get("almorzo", false):
		_sobremesa()
	elif id == "casa_plato":
		_almorzar()
	else:
		_decir(
			"saludo",
			Copy.t("casa.reencuentro") if d.datos.get("saludo_mama", false) else Copy.t("casa.saludo"),
			[Copy.t("casa.acepto"), Copy.t("casa.cambiarse"), Copy.t("casa.apurado")]
		)
	return true


func _almorzar():
	_sentado = true
	_altura = j.nico.cam.position.y
	_altura_camara(1.15)
	_decir("mesa", Copy.t("casa.comida"), [Copy.t("casa.taller"), Copy.t("casa.hambre"), Copy.t("casa.turno")])


func _altura_camara(y: float):
	if sentandose and sentandose.is_valid():
		sentandose.kill()
	if j.ui.instantaneo:
		j.nico.cam.position.y = y
	else:
		sentandose = create_tween().set_trans(Tween.TRANS_SINE)
		sentandose.tween_property(j.nico.cam, "position:y", y, .48)


func _pararse():
	if _sentado:
		_sentado = false
		_altura_camara(_altura)


func _sobremesa():
	if d.datos.get("campo_frasco", false) and not d.datos.get("mama_frasco", false):
		_decir("frasco", Copy.t("campo.mama_frasco"), [Copy.t("campo.respuesta_frasco")])
		return
	var temas := int(d.datos.get("sobremesa", 0))
	if temas == 3:
		_decir("fin", Copy.t("casa.despedida"), [Copy.t("casa.adios")])
	else:
		var opciones := []
		if (temas & 1) == 0:
			opciones.append(Copy.t("casa.pregunta_azul"))
		if (temas & 2) == 0:
			opciones.append(Copy.t("casa.pregunta_sabado"))
		opciones.append(Copy.t("casa.adios"))
		_decir("sobremesa", Copy.t("casa.pan") if not temas else Copy.t("casa.otra"), opciones)


func responder(nodo: String, i: int):
	match nodo:
		"casa_frasco":
			d.datos.mama_frasco = true
			_sobremesa()
		"casa_saludo":
			d.datos.saludo_mama = true
			if i == 0:
				_almorzar()
			elif i == 1:
				_decir("fin", Copy.t("casa.chomba"), [Copy.t("casa.ya_vuelvo")])
			else:
				_decir("fin", Copy.t("casa.vianda"), [Copy.t("casa.adios")])
		"casa_mesa":
			d.datos.almorzo = true
			hogar.plato(false)
			j.sonido.play_fx("campo_vajilla", j.nico.position + Vector3.UP)
			var respuesta := [Copy.t("casa.vuelve_taller"), Copy.t("casa.hambre_mama"), Copy.t("casa.horario")]
			_decir("cubierto", respuesta[i], [Copy.t("casa.noche"), Copy.t("casa.preocupa")])
		"casa_cubierto":
			_decir(
				"promesa",
				Copy.t("casa.bici") if i == 0 else Copy.t("casa.acordate"),
				[Copy.t("casa.prometo"), Copy.t("casa.no_prometo")]
			)
		"casa_promesa":
			d.datos.promesa_mama = i == 0
			_decir(
				"quedarse",
				Copy.t("casa.levanto") if i == 0 else Copy.t("casa.vecina"),
				[Copy.t("casa.un_rato"), Copy.t("casa.adios")]
			)
		"casa_quedarse":
			if i == 0:
				_sobremesa()
		"casa_sobremesa":
			var temas := int(d.datos.get("sobremesa", 0))
			if i == 0 and (temas & 1) == 0:
				d.datos.sobremesa = temas | 1
				_decir("mentira", Copy.t("casa.telefono"), [Copy.t("casa.verguenza"), Copy.t("casa.mentira")])
			elif i == (0 if temas & 1 else 1) and (temas & 2) == 0:
				d.datos.sobremesa = temas | 2
				_decir("sabado", Copy.t("casa.feria"), [Copy.t("casa.hermana"), Copy.t("casa.helado")])
		"casa_mentira":
			_decir(
				"quedarse",
				Copy.t("casa.sueldo") if i == 0 else Copy.t("casa.rotiseria"),
				[Copy.t("casa.un_rato"), Copy.t("casa.adios")]
			)
		"casa_sabado":
			_decir(
				"quedarse",
				Copy.t("casa.visita") if i == 0 else Copy.t("casa.chocolate"),
				[Copy.t("casa.un_rato"), Copy.t("casa.adios")]
			)
	d.guardar()
