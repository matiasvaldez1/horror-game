extends Node3D
## El generador de la casilla de chapa, detrás del depósito, y el pilar de luz del borde del playón.
##
## La casilla tiene candado. Con el candado puesto no se abre; con el candado colgando abierto
## (candado(true): alguien anduvo ahí) Nico abre la puerta y arranca: canilla de la nafta, cebador y tres
## tirones de la piola (falla, falla, arranca). Sin la nafta abierta se ahoga y hay que esperar. Al
## arrancar le avisa a la corriente (corriente.generar(true)): no hay tablero ni bidón.
## El pilar es una caja con tapa y una llave de cuchilla. Con la llave baja (pilar(true)) la estación queda
## sin red y apagar el generador no la devuelve: hay que subirla.
##
##   j.generador.candado(true)   # el jueves: el candado aparece abierto, colgando
##   j.generador.pilar(true)     # el jueves la baja Julián; Nico la sube en el cierre
##   j.generador.romper()        # el sábado: sin capuchón de bujía, no arranca más
##   j.generador.falta()         # "canilla" | "cebador" | "piola" | "esperar" | "" : para el empujón del día
##   j.generador.arrancar_solo() # el último recurso del día: queda andando sin que nadie tire
##
## Todo lo que guarda está en datos.generador; el motor andando se deduce de la corriente.
const Copy = preload("res://copy.gd")
## La casilla, detrás del depósito, sobre el ripio del fondo (el paquete del fondo la llama Fondo.GENERADOR).
const CASILLA := Vector3(10.6, 0, 8.2)
## El pilar de luz, en el borde del playón del lado de la ruta. La caja mira a la estación.
const PILAR := Vector3(10.4, 0, -16.7)
const ACCIONES := ["generador_puerta", "generador_canilla", "generador_cebador", "generador_piola", "generador_apagar"]
## Tirones que hacen falta con todo bien puesto: los dos primeros fallan.
const TIRONES := 3
## Segundos entre un tirón y el siguiente (lo que tarda la piola en volver) y lo que dura ahogado.
const ENTRE_TIRONES := 1.4
const AHOGO := 8.0
## A cuántos metros de la cámara el motor deja de temblar (el sonido sigue: es de audio.gd).
const TEMBLAR_HASTA := 14.0
const CHAPA := "#7e8689"
const CHAPA_OSCURA := "#5f6769"
const OXIDO := "#7a5139"
const HIERRO := "#2c2f30"
const ROJO := "#9c3528"
signal cambio(estado: String)
signal tiron(n: int, arranco: bool)
signal pilar_movido(baja: bool)
## "apagado" | "cebado" | "andando" | "ahogado" | "roto"
var estado := "apagado"
var nafta := false
var cebador := false
var puerta := false
var candado_abierto := false
var pilar_baja := false
var roto := false
var tirones := 0
var j
var g
var _raiz: Node3D
var _poste: Node3D
var _hoja: Node3D
var _candado: Node3D
var _motor: Node3D
var _canilla: Node3D
var _perilla: Node3D
var _piola: Node3D
var _capuchon: Node3D
var _tapa: Node3D
var _cuchilla: Node3D
var _usos := {}
var _marcha: AudioStreamPlayer3D
var _espera := 0.0
var _ahogo := 0.0
var _vuelve := 0.0
var _sin_cebar := 0
var _t := 0.0


func montar(juego):
	j = juego
	g = j.g
	_armar_casilla()
	_armar_pilar()
	j.corriente.cambio.connect(_corriente)
	_pintar()


# --- Lo que piden los días ---------------------------------------------------


## El candado colgando abierto (true) o puesto (false). Con el candado puesto la puerta se cierra.
func candado(abierto: bool):
	candado_abierto = abierto
	if not abierto:
		puerta = false
	_guardar()
	_pintar()


## La llave del pilar: baja deja la estación sin red; arriba la devuelve. Con el generador andando, al
## volver la red el motor sigue hasta que lo apaguen.
func pilar(baja: bool):
	if pilar_baja == baja:
		return
	pilar_baja = baja
	_guardar()
	_pintar()
	pilar_movido.emit(baja)
	var c = j.corriente
	if baja and c.estado == "red":
		c.cortar("estacion")
	elif not baja and c.estado in ["corte", "generador"]:
		c.volver()


## Sin capuchón de bujía: no arranca más. Si estaba andando, se para.
func romper():
	roto = true
	_parar("roto")
	_guardar()


## Lo que falta para arrancar, para el empujón del día. "" si ya anda o no hay nada que hacer.
func falta() -> String:
	if estado in ["andando", "roto"]:
		return ""
	if estado == "ahogado":
		return "esperar"
	if not nafta:
		return "canilla"
	if not cebador:
		return "cebador"
	return "piola"


## La pista de Nico cuando se demora frente al generador.
func pista() -> String:
	return Copy.t("generador.orden")


## El último recurso del día: queda andando, con todo puesto, sin que nadie haya tirado.
func arrancar_solo():
	if roto:
		return
	candado_abierto = true
	puerta = true
	nafta = true
	cebador = true
	_arrancar()


## Deja la casilla y el pilar como dicen los datos de la partida, y de nada más.
func reponer(datos: Dictionary):
	var d: Dictionary = datos.get("generador", {})
	candado_abierto = d.get("candado", false)
	puerta = d.get("puerta", false) and candado_abierto
	nafta = d.get("nafta", false)
	cebador = d.get("cebador", false)
	pilar_baja = d.get("pilar", false)
	roto = d.get("roto", false)
	tirones = 0
	_sin_cebar = 0
	_espera = 0.0
	_ahogo = 0.0
	_vuelve = 0.0
	# El motor anda si la corriente dice que la estación está con el generador.
	if roto:
		estado = "roto"
	elif j.corriente.estado == "generador":
		estado = "andando"
		nafta = true
	else:
		estado = "cebado" if nafta and cebador else "apagado"
	_sonar()
	_pintar()


func avanzar(dt: float):
	if _espera > 0.0:
		_espera -= dt
	if _vuelve > 0.0:
		_vuelve -= dt
		if _vuelve <= 0.0:
			_piola.position.z = 0.0
	if _ahogo > 0.0:
		_ahogo -= dt
		if _ahogo <= 0.0 and estado == "ahogado":
			_estado("cebado" if nafta and cebador else "apagado")
	if estado != "andando" or not _raiz.is_visible_in_tree():
		return
	# El motor tiembla sólo si hay quien lo mire de cerca.
	if j.nico.global_position.distance_squared_to(CASILLA) > TEMBLAR_HASTA * TEMBLAR_HASTA:
		return
	_t += dt
	_motor.position = Vector3(sin(_t * 61.0) * .0025, absf(sin(_t * 47.0)) * .002, 0)


## El prompt de [E] de una zona suya. "" si no es suya.
func texto(id: String) -> String:
	match id:
		"generador_puerta":
			return Copy.t("generador.puerta.abrir")
		"generador_canilla":
			return Copy.t("generador.canilla.cerrar") if nafta else Copy.t("generador.canilla.abrir")
		"generador_cebador":
			return Copy.t("generador.cebador.meter") if cebador else Copy.t("generador.cebador.sacar")
		"generador_piola":
			return Copy.t("generador.espera") if estado == "ahogado" else Copy.t("generador.piola")
		"generador_apagar":
			return Copy.t("generador.apagar")
		"pilar_llave":
			return Copy.t("generador.pilar.subir")
	return ""


## true si se quedó con la acción.
func accion(id: String) -> bool:
	match id:
		"generador_puerta":
			_abrir()
		"generador_canilla":
			nafta = not nafta
			_clic(_canilla)
			_ajustar()
		"generador_cebador":
			cebador = not cebador
			_clic(_perilla)
			_ajustar()
		"generador_piola":
			_tirar()
		"generador_apagar":
			if estado == "andando":
				_clic(_motor)
				_parar("apagado")
				# Si la llave del pilar está baja, la luz de la calle no vuelve: recién ahí se nota.
				if pilar_baja and j.get("musica"):
					j.musica.tension(1.0, 1.5)
		"pilar_llave":
			if pilar_baja:
				j.sonido.play_fx("llave_cuchilla", PILAR + Vector3(0, 1.2, .2))
				pilar(false)
				_decir(Copy.t("generador.pilar.cuchilla"))
		_:
			return false
	return true


# --- El arranque ---------------------------------------------------------------


func _abrir():
	if puerta:
		return
	if not candado_abierto:
		j.sonido.play_fx("candado", CASILLA + Vector3(0, .9, -.6))
		_decir(Copy.t("generador.puerta.candado"))
		return
	puerta = true
	j.sonido.play_fx("cadena", CASILLA + Vector3(0, .9, -.6))
	_decir(Copy.t("generador.candado_abierto"))
	_guardar()
	_pintar()


## Canilla o cebador cambiaron con el motor parado: listo para tirar o no.
func _ajustar():
	if estado == "andando" and not nafta:
		# Sin nafta se queda: tose y se para.
		j.sonido.play_fx("generador_ahogo", CASILLA + Vector3(0, .5, 0))
		_parar("apagado")
	elif estado in ["apagado", "cebado"]:
		tirones = 0
		_estado("cebado" if nafta and cebador else "apagado")
	_guardar()
	_pintar()


func _tirar():
	if _espera > 0.0 or estado in ["andando", "ahogado"]:
		return
	_espera = ENTRE_TIRONES
	_piola.position.z = -.22
	_vuelve = .45
	var boca := CASILLA + Vector3(.3, .5, -.3)
	j.sonido.play_fx("generador_tiron", boca)
	# El guion pide que mientras arranca no se oiga nada más que el motor.
	if tirones == 0 and j.get("musica"):
		j.musica.callar(1.0)
	if roto:
		tiron.emit(tirones, false)
		_decir(Copy.t("generador.sin_capuchon"))
		if j.get("musica"):
			j.musica.tension(.5, 2.0)
		return
	if not nafta:
		# Sin nafta abierta se ahoga: hay que esperar.
		tirones = 0
		_ahogo = AHOGO
		j.sonido.play_fx("generador_ahogo", boca)
		_estado("ahogado")
		tiron.emit(0, false)
		_decir(Copy.t("generador.ahogado"))
		return
	if not cebador:
		# En frío y sin cebador no agarra nunca. Al segundo tirón Nico se acuerda.
		_sin_cebar += 1
		tiron.emit(0, false)
		if _sin_cebar >= 2:
			_sin_cebar = 0
			_decir(Copy.t("generador.sin_cebador"))
		return
	tirones += 1
	if tirones < TIRONES:
		tiron.emit(tirones, false)
		return
	tiron.emit(tirones, true)
	_arrancar()
	_decir(Copy.t("generador.arranca"))


func _arrancar():
	tirones = 0
	_sin_cebar = 0
	_estado("andando")
	_guardar()
	_pintar()
	j.corriente.generar(true)


## Para el motor y se lo dice a la corriente.
func _parar(nuevo: String):
	var andaba := estado == "andando"
	tirones = 0
	_estado(nuevo)
	_pintar()
	if andaba:
		j.corriente.generar(false)


func _estado(nuevo: String):
	if nuevo == estado:
		return
	estado = nuevo
	_sonar()
	cambio.emit(estado)


## La corriente cambió por otro lado (el día, el panel, el pilar): el motor la sigue.
func _corriente(nuevo: String):
	if nuevo == "generador" and estado != "andando" and not roto:
		nafta = true
		_estado("andando")
		_pintar()
	elif nuevo in ["corte", "apagon"] and estado == "andando":
		_estado("apagado")
		_pintar()
	elif nuevo == "red" and pilar_baja:
		# Si la red volvió, la llave está arriba.
		pilar_baja = false
		_guardar()
		_pintar()


func _sonar():
	var anda := estado == "andando"
	if _marcha == null:
		if not anda:
			return
		var s = j.sonido
		_marcha = s._place(
			"generador_marcha",
			CASILLA + Vector3(0, .5, 0),
			s.GAIN.generador_marcha,
			s.RADIOS.generador_marcha,
			true,
			false
		)
	if anda and not _marcha.playing:
		_marcha.play()
	elif not anda and _marcha.playing:
		_marcha.stop()


func _guardar():
	var d = j.desvio
	if not d.activo:
		return
	d.datos.generador = {
		"candado": candado_abierto,
		"puerta": puerta,
		"nafta": nafta,
		"cebador": cebador,
		"pilar": pilar_baja,
		"roto": roto
	}


func _decir(txt: String):
	if j.desvio.activo:
		j.desvio.aviso(txt, 5.0)
	else:
		j.hud.aviso(txt, 5.0)


func _clic(nodo: Node3D):
	j.sonido.play_fx("clic", nodo.global_position)


## Deja cada pieza donde dice el estado. Sólo se llama cuando algo cambia.
func _pintar():
	if _hoja == null:
		return
	_hoja.rotation.y = 1.95 if puerta else 0.0
	# El candado abierto cuelga torcido del pasador, con el arco suelto.
	_candado.rotation.z = .55 if candado_abierto else 0.0
	_candado.position.y = .7 if candado_abierto else .74
	_candado.get_node("Arco").position.x = .02 if candado_abierto else 0.0
	_canilla.rotation.z = 0.0 if nafta else PI / 2
	_perilla.position.z = -.06 if cebador else 0.0
	_capuchon.visible = not roto
	_tapa.rotation.x = -1.9 if pilar_baja else 0.0
	_cuchilla.rotation.x = 1.1 if pilar_baja else 0.0
	if estado != "andando":
		_motor.position = Vector3.ZERO
	var adentro := 2 if puerta else 0
	_usos.generador_puerta.collision_layer = 0 if puerta else 2
	_usos.generador_canilla.collision_layer = adentro
	_usos.generador_cebador.collision_layer = adentro
	_usos.generador_piola.collision_layer = adentro if estado != "andando" else 0
	_usos.generador_apagar.collision_layer = adentro if estado == "andando" else 0
	_usos.pilar_llave.collision_layer = 2 if pilar_baja else 0


# --- La casilla y el generador -------------------------------------------------


func _armar_casilla():
	# Un sector: desde el pueblo no se dibuja ni tiene cuerpos en el espacio físico.
	var sector: Node3D = j.cercania.sector("generador", Rect2(CASILLA.x - 1.5, CASILLA.z - 1.5, 3, 3), 45.0)
	_raiz = Node3D.new()
	_raiz.name = "Casilla"
	_raiz.position = CASILLA
	sector.add_child(_raiz)
	var fijo := Node3D.new()
	_raiz.add_child(fijo)
	# Contrapiso, tres paredes de chapa acanalada y el techo a un agua. El frente mira a la estación (-Z).
	g.box(fijo, Vector3(0, .03, 0), Vector3(1.7, .06, 1.3), "#6a6964")
	g.box(fijo, Vector3(0, .72, .55), Vector3(1.5, 1.32, .03), CHAPA, true)
	for lado in [-1, 1]:
		g.box(fijo, Vector3(.75 * lado, .74, 0), Vector3(.03, 1.36, 1.1), CHAPA, true)
		g.box(fijo, Vector3(.75 * lado, .74, -.55), Vector3(.05, 1.4, .05), HIERRO)
		for k in 4:
			g.box(fijo, Vector3(.767 * lado, .74, -.36 + k * .24), Vector3(.012, 1.34, .05), CHAPA_OSCURA)
	for k in 6:
		g.box(fijo, Vector3(-.6 + k * .24, .72, .567), Vector3(.05, 1.3, .012), CHAPA_OSCURA)
	g.box(fijo, Vector3(0, 1.4, -.57), Vector3(1.55, .05, .05), HIERRO)
	var techo: MeshInstance3D = g.box(fijo, Vector3(0, 1.47, -.03), Vector3(1.72, .03, 1.34), CHAPA_OSCURA)
	techo.rotation.x = -.09
	# Óxido donde chorrea el agua.
	g.box(fijo, Vector3(.767, .3, .2), Vector3(.013, .5, .3), OXIDO)
	g.box(fijo, Vector3(-.3, .22, .568), Vector3(.5, .36, .013), OXIDO)
	# El bastidor del generador, a 8 cm del piso.
	for x in [-.48, .48]:
		g.box(fijo, Vector3(x, .2, .08), Vector3(.03, .4, .03), HIERRO)
		g.box(fijo, Vector3(x, .4, .08), Vector3(.03, .03, .56), HIERRO)
	g.box(fijo, Vector3(0, .09, .08), Vector3(1.0, .03, .56), HIERRO)
	g.fundir(fijo)
	# El generador no se atraviesa.
	var bulto := StaticBody3D.new()
	bulto.position = Vector3(0, .4, .1)
	_raiz.add_child(bulto)
	g.shape(bulto, Vector3(1.0, .8, .56))
	# El motor: lo que tiembla cuando anda.
	_motor = Node3D.new()
	_motor.name = "Motor"
	_raiz.add_child(_motor)
	g.box(_motor, Vector3(-.2, .3, .1), Vector3(.44, .34, .4), "#3d4245")
	g.box(_motor, Vector3(.26, .3, .1), Vector3(.36, .3, .34), "#565c5f")
	g.box(_motor, Vector3(-.2, .56, .1), Vector3(.54, .14, .46), ROJO)
	g.cyl(_motor, Vector3(-.34, .65, .1), .045, .03, "#1c1e1f")
	g.box(_motor, Vector3(.3, .5, .2), Vector3(.2, .08, .12), "#33291f")
	# El tablero del frente, con los dos tomas.
	g.box(_motor, Vector3(.26, .32, -.08), Vector3(.3, .2, .02), "#24282a")
	for x in [.19, .33]:
		g.box(_motor, Vector3(x, .34, -.092), Vector3(.06, .06, .01), "#d9d4c4")
	# La bujía, con su capuchón negro y el cable. Sin el capuchón queda el electrodo pelado.
	g.cyl(_motor, Vector3(-.36, .42, -.11), .013, .05, "#d8d6cc").rotation.x = PI / 2
	_capuchon = Node3D.new()
	_capuchon.name = "Capuchon"
	_motor.add_child(_capuchon)
	g.box(_capuchon, Vector3(-.36, .42, -.15), Vector3(.045, .045, .07), "#111213")
	g.box(_capuchon, Vector3(-.36, .5, -.14), Vector3(.014, .14, .014), "#111213")
	# La canilla de la nafta: una palanquita roja bajo el tanque. Cruzada, cerrada; a lo largo, abierta.
	_canilla = Node3D.new()
	_canilla.name = "Canilla"
	_canilla.position = Vector3(-.12, .47, -.115)
	_motor.add_child(_canilla)
	g.box(_canilla, Vector3(0, .03, 0), Vector3(.022, .09, .016), "#c8372a")
	g.cyl(_motor, Vector3(-.12, .47, -.105), .02, .02, "#b9b39f").rotation.x = PI / 2
	# El cebador: una perilla negra que sale.
	_perilla = Node3D.new()
	_perilla.name = "Cebador"
	_motor.add_child(_perilla)
	g.cyl(_perilla, Vector3(.04, .42, -.12), .022, .05, "#16181a").rotation.x = PI / 2
	g.cyl(_perilla, Vector3(.04, .42, -.09), .008, .1, "#9a9a92").rotation.x = PI / 2
	# La piola: una manija en T del lado del arranque.
	_piola = Node3D.new()
	_piola.name = "Piola"
	_motor.add_child(_piola)
	g.box(_piola, Vector3(-.02, .22, -.14), Vector3(.1, .028, .028), "#16181a")
	g.box(_piola, Vector3(-.02, .22, -.115), Vector3(.012, .012, .05), "#c9c3ac")
	g.cyl(_motor, Vector3(-.02, .22, -.1), .07, .02, "#2b2e30", 10).rotation.x = PI / 2
	# La llave de corte: un botón rojo en el tablero.
	g.cyl(_motor, Vector3(.38, .26, -.095), .018, .02, "#c8372a").rotation.x = PI / 2
	# La puerta de chapa, con bisagras del lado izquierdo, el pasador y el candado.
	_hoja = Node3D.new()
	_hoja.name = "Puerta"
	_hoja.position = Vector3(-.74, 0, -.57)
	_raiz.add_child(_hoja)
	g.box(_hoja, Vector3(.74, .72, 0), Vector3(1.46, 1.3, .025), CHAPA, true)
	for k in 5:
		g.box(_hoja, Vector3(.2 + k * .27, .72, -.018), Vector3(.05, 1.28, .012), CHAPA_OSCURA)
	g.box(_hoja, Vector3(.9, 1.1, -.019), Vector3(.4, .3, .013), OXIDO)
	g.box(_hoja, Vector3(1.38, .78, -.03), Vector3(.14, .035, .02), HIERRO)
	_candado = Node3D.new()
	_candado.name = "Candado"
	_candado.position = Vector3(1.44, .74, -.05)
	_hoja.add_child(_candado)
	g.box(_candado, Vector3(0, -.05, 0), Vector3(.06, .055, .022), "#a8903f")
	var arco := Node3D.new()
	arco.name = "Arco"
	_candado.add_child(arco)
	g.box(arco, Vector3(-.018, 0, 0), Vector3(.008, .05, .008), "#bfc1bd")
	g.box(arco, Vector3(.018, 0, 0), Vector3(.008, .05, .008), "#bfc1bd")
	g.box(arco, Vector3(0, .026, 0), Vector3(.044, .008, .008), "#bfc1bd")
	# Las zonas de uso. Asoman del frente del generador: el rayo de la vista no las usa a través de una pared.
	_usos.generador_puerta = g.action(_hoja, Vector3(.74, .8, -.03), Vector3(1.4, 1.2, .12), "generador_puerta", "")
	_usos.generador_canilla = g.action(_raiz, Vector3(-.14, .56, -.2), Vector3(.2, .22, .16), "generador_canilla", "")
	_usos.generador_cebador = g.action(_raiz, Vector3(.1, .5, -.2), Vector3(.2, .22, .16), "generador_cebador", "")
	_usos.generador_piola = g.action(_raiz, Vector3(-.04, .2, -.22), Vector3(.34, .24, .16), "generador_piola", "")
	_usos.generador_apagar = g.action(_raiz, Vector3(.36, .3, -.2), Vector3(.24, .3, .16), "generador_apagar", "")
	for id in ACCIONES:
		_usos[id].set_meta("prompt", texto(id))


# --- El pilar de luz -----------------------------------------------------------


func _armar_pilar():
	var sector: Node3D = j.cercania.sector("pilar", Rect2(PILAR.x - 1, PILAR.z - 1, 2, 2), 60.0)
	_poste = Node3D.new()
	_poste.name = "Pilar"
	_poste.position = PILAR
	sector.add_child(_poste)
	var fijo := Node3D.new()
	_poste.add_child(fijo)
	# Pilar de mampostería revocada con el caño de la acometida, el medidor y, abajo, la caja de la llave.
	g.box(fijo, Vector3(0, .9, 0), Vector3(.5, 1.8, .36), "#9a968a", true)
	g.box(fijo, Vector3(0, 1.83, 0), Vector3(.58, .06, .44), "#7f7c72")
	g.box(fijo, Vector3(0, .1, .01), Vector3(.52, .2, .38), "#6f6c63")
	g.box(fijo, Vector3(.17, 2.5, -.08), Vector3(.045, 1.4, .045), "#8b8e8c")
	g.box(fijo, Vector3(.17, 3.2, -.02), Vector3(.045, .045, .17), "#8b8e8c")
	g.box(fijo, Vector3(0, 1.42, .19), Vector3(.3, .34, .05), "#3a4043")
	g.box(fijo, Vector3(0, 1.44, .218), Vector3(.2, .18, .012), "#aeb5b3")
	g.box(fijo, Vector3(0, .98, .2), Vector3(.3, .36, .07), "#4b5154")
	g.box(fijo, Vector3(0, .98, .238), Vector3(.24, .3, .01), "#1d2021")
	g.box(fijo, Vector3(-.06, .98, .246), Vector3(.02, .2, .012), "#b98b4a")
	g.box(fijo, Vector3(.06, .98, .246), Vector3(.02, .2, .012), "#b98b4a")
	g.fundir(fijo)
	# La cuchilla: arriba cierra el circuito; baja queda colgando hacia afuera.
	_cuchilla = Node3D.new()
	_cuchilla.name = "Cuchilla"
	_cuchilla.position = Vector3(0, .9, .25)
	_poste.add_child(_cuchilla)
	g.box(_cuchilla, Vector3(0, .09, .01), Vector3(.16, .18, .014), "#c9a24e")
	g.box(_cuchilla, Vector3(0, .2, .03), Vector3(.2, .035, .04), "#14161a")
	# La tapa de chapa, con la bisagra arriba.
	_tapa = Node3D.new()
	_tapa.name = "Tapa"
	_tapa.position = Vector3(0, 1.17, .245)
	_poste.add_child(_tapa)
	g.box(_tapa, Vector3(0, -.19, .03), Vector3(.32, .38, .014), "#5b6164")
	_usos.pilar_llave = g.action(_poste, Vector3(0, 1.0, .36), Vector3(.44, .6, .26), "pilar_llave", "")
	_usos.pilar_llave.set_meta("prompt", texto("pilar_llave"))
