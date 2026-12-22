extends "res://pruebas/arnes_dias.gd"
## Arnés de las pruebas de la persecución del sábado (persecucion.gd, persecucion_arenas.gd). No es una
## prueba: lo extienden prueba_persecucion (los cinco jugadores) y prueba_persecucion_azar (las semillas).
## Todo corre a paso fijo con el reloj del juego (j.tick). Los jugadores automáticos juegan de la estación
## a la captura apretando las mismas teclas que quien juega:
##   · el quieto: se esconde en el primer refugio de cada arena y no toca nada (cada máximo lo saca);
##   · el corredor: con la linterna prendida, derecho a cada tranca;
##   · el sigiloso: a oscuras y agachado, trabaja la tranca cuando responde y Julián está lejos;
##   · el que vuelve: camina hacia la ruta, contra el cerco, y Julián lo encuentra;
##   · el plantado: desde el sendero no aprieta nada (el quieto de después de la revelación).
## Y el azar: veinte semillas por arena con órdenes al azar cada medio segundo.
## En todos, en cada paso: Nico dentro del cerco y sobre piso, Julián a menos de medio metro de su grafo,
## como mucho dos agarres por arena, la revelación una vez y a menos de 5 m, la captura una vez, adentro
## de la zona y antes de los ocho minutos.
## Todo pasa en el mundo de verdad: el salón, el depósito, la tranquerita, el sendero de fondo.gd y el
## tajamar de tajamar.gd, con el sábado armado por su día (dia_sabado.gd).
const Arenas = preload("res://persecucion_arenas.gd")
const Linterna = preload("res://linterna.gd")
const DTP := 1.0 / 30.0
## Cada tantos pasos pasa un cuadro de verdad: lo que el juego deja para «el próximo cuadro de física»
## (objetos.gd al soltar algo) se cumple, como en una partida.
const CUADRO_CADA := 45
## Dónde se esconde cada jugador en cada arena (adentro de una cobertura o de un escondite).
const REFUGIOS := [Vector3(-3.2, 0, -.5), Vector3(6.0, 0, 1.2), Vector3(-.9, 0, 16.4), Vector3(-44.2, 0, 57.6)]
const REFUGIOS_SIGILO := [Vector3(-3.2, 0, -.5), Vector3(7.6, 0, 2.0), Vector3(-6.0, 0, 21.8), Vector3(-44.2, 0, 57.6)]
## Hacia dónde camina el que vuelve: la ruta desde la estación, y la estación desde el fondo.
const VUELTAS := [Vector3(0, 0, -9), Vector3(2.0, 0, 2.6), Vector3(8, 0, 4), Vector3(-20, 0, 40)]
## Del depósito a la tranquerita, por la puerta de servicio y el patio de atrás.
const PATIO := [Vector3(9.3, 0, 2.0), Vector3(9.6, 0, 6.6), Vector3(8.4, 0, 8.9)]
var p
var _teclas := {}
var _azar := RandomNumberGenerator.new()
var _orden := {}
var _orden_t := 0.0
var _ruta: Array = []
var _destino := Vector3.INF
var _resumen: Array = []
## Lo que se va midiendo en la partida en curso.
var _m := {}
var _eventos: Array = []
## Con `-- --traza`, una línea por segundo de cada partida: para ver dónde está cada uno.
var traza := "--traza" in OS.get_cmdline_user_args()
var _pasos := 0


## Arma la estación en el sábado, con el fondo de cajas, y deja la persecución lista para empezar.
func montar_mundo():
	# move_and_slide usa el paso de física del motor, no el dt que le pasa tick: con el paso de la prueba
	# en 1/30 y el motor en 1/60, Nico caminaría a la mitad y Julián (que se mueve con dt) no.
	Engine.physics_ticks_per_second = roundi(1.0 / DTP)
	await escena()
	await campana(j, false, false)
	p = j.persecucion
	await physics_frame
	await physics_frame
	var fila := -1
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == "sab_estacion":
			fila = i
			break
	ver(fila >= 0, "el panel tiene la fila de la estación del sábado")
	saltar(fila)
	# El salto mueve puertas y cuerpos: el mundo físico los ve en su lugar recién al cuadro siguiente.
	await physics_frame
	await physics_frame
	ver(d.fase == "sab_estacion" and j.ui.modo == "" and j.lectura == "", "la campaña está en la estación del sábado")
	ver(j.gente._actores.has("hombre"), "Julián está en el elenco")
	ver(
		p.foco.is_inside_tree() and not p.foco.visible and p.cono.is_inside_tree(),
		"el foco de Julián, oculto desde la carga"
	)
	p.agarre.connect(
		func(n):
			_eventos.append(
				(
					"agarre %d en %s a los %.0f s · Nico (%.1f, %.1f) agachado %.1f · Julián (%.1f, %.1f)"
					% [
						n,
						Arenas.ARENAS[p.arena].id,
						p.t_arena,
						j.nico.position.x,
						j.nico.position.z,
						j.nico._bajar,
						p._pie().x,
						p._pie().z
					]
				)
			)
	)


func terminar(rotulo: String):
	soltar_teclas()
	p.limpiar()
	ver(not j.sin_congelar and not p.activa, "al limpiar, la persecución suelta el reloj")
	for linea in _resumen:
		print(linea)
	# La pieza de la captura puede estar sonando: se corta y se le da tiempo a soltar el archivo.
	j.musica.callar()
	for i in 20:
		j.tick(DTP)
	for i in 6:
		await process_frame
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print(rotulo, " | errores=", fallos)
	quit(1 if fallos else 0)


# --- Teclas: las mismas que aprieta quien juega ---------------------------------


func apretar(k: Key, valor: bool):
	if _teclas.get(k, false) == valor:
		return
	_teclas[k] = valor
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = valor
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func soltar_teclas():
	for k in _teclas.keys():
		apretar(k, false)


## Aplica una orden: {hacia (punto del mundo o INF), correr, agachar, usar}.
func mandar(o: Dictionary):
	var n = j.nico
	var hacia: Vector3 = o.get("hacia", Vector3.INF)
	var camina: bool = hacia != Vector3.INF and Vector2(hacia.x - n.position.x, hacia.z - n.position.z).length() > .12
	if camina and not p.terminada and p.estado != "agarra":
		n.rotation.y = atan2(-(hacia.x - n.position.x), -(hacia.z - n.position.z))
	apretar(n.teclas[0], camina)
	apretar(n.acciones.correr, o.get("correr", false))
	apretar(n.tecla_agacharse(), o.get("agachar", false))
	apretar(n.acciones.usar, o.get("usar", false))


## Mira una zona de uso desde donde está (la cámara, con el cabeceo que haga falta).
func mirar(punto: Vector3):
	var n = j.nico
	var rumbo: Vector3 = punto - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation.x = clampf(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), -1.4, 1.4)


# --- Navegación de los jugadores: por el grafo de la arena ----------------------


func plano(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


## Camino de puntos hasta `meta`: por los nodos de la arena (sin cruzar aberturas) y un tramo recto final.
func ruta_a(meta: Vector3) -> Array:
	var a: Dictionary = Arenas.ARENAS[p.arena]
	var n: Vector3 = j.nico.position
	var libres := {}
	for e in a.aristas:
		if e.size() == 2:
			libres[e[0]] = true
			libres[e[1]] = true
	var desde := ""
	var hasta := ""
	for id in libres:
		if id == "afuera_v" or id == "afuera_p" or id == "alto":
			continue
		var q: Vector3 = a.nodos[id]
		if desde == "" or plano(q - n) < plano(a.nodos[desde] - n):
			desde = id
		if hasta == "" or plano(q - meta) < plano(a.nodos[hasta] - meta):
			hasta = id
	var puntos := []
	if p.arena == 1 and p._patio:
		for q in PATIO:
			if q.z > n.z + .3 or (n.x < 8.9 and n.z < 5.0):
				puntos.append(q)
		puntos.append(meta)
		return puntos
	# Si la meta queda más cerca que el primer nodo, va derecho.
	if plano(meta - n) > plano(a.nodos[desde] - n) + .5:
		var u := desde
		var nodos := [u]
		while u != hasta and nodos.size() < 40:
			u = p.sig[u][hasta]
			nodos.append(u)
		# Ya está sobre el primer tramo: no vuelve atrás a buscar el nodo.
		if nodos.size() > 1 and plano(a.nodos[nodos[1]] - n) < plano(a.nodos[nodos[1]] - a.nodos[nodos[0]]):
			nodos.pop_front()
		for id in nodos:
			puntos.append(a.nodos[id])
	puntos.append(meta)
	return puntos


## El punto al que hay que caminar ahora para llegar a `meta`. INF si ya está.
func hacia(meta: Vector3) -> Vector3:
	if _destino != meta:
		_destino = meta
		_ruta = ruta_a(meta)
	while not _ruta.is_empty() and plano(_ruta[0] - j.nico.position) < .35:
		_ruta.pop_front()
	return Vector3.INF if _ruta.is_empty() else _ruta[0]


## Dónde pararse para trabajar una tranca: a un paso, del lado de adentro del cerco.
func frente_a(tranca: Dictionary) -> Vector3:
	var punto: Vector3 = tranca.punto
	var mejor := Vector3.INF
	for lado in [Vector3(-.75, 0, 0), Vector3(.75, 0, 0), Vector3(0, 0, -.75), Vector3(0, 0, .75)]:
		var q: Vector3 = Vector3(punto.x, 0, punto.z) + lado
		if p._fuera(q) < .01 and (mejor == Vector3.INF or plano(q - j.nico.position) < plano(mejor - j.nico.position)):
			mejor = q
	return mejor


## Va a la tranca que toca, la mira y mantiene la tecla. Devuelve la orden.
func trabajar(correr: bool, agachar := false) -> Dictionary:
	var t: Dictionary = p._tranca_actual()
	if t.is_empty():
		return {}
	var donde := frente_a(t)
	var paso := hacia(donde)
	if paso != Vector3.INF:
		return {"hacia": paso, "correr": correr, "agachar": false}
	mirar(p._zonas[t.accion].global_position)
	# Suelta y vuelve a apretar mientras no esté trabajando: la tecla sostenida no vuelve a llamar a usar.
	var aprieta: bool = p._tranca_en != "" or int(p.t_arena * 4.0) % 2 == 0
	return {"usar": aprieta and p._tranca_disponible(t), "agachar": agachar}


## La llave del depósito está en el gancho de atrás de la caja: quien va a forzar la cerradura la saca
## primero, apenas empieza (Julián todavía está del otro lado del vidrio). {} si ya la tiene.
func buscar_llave() -> Dictionary:
	if p.arena != 0 or j.utileria.llave == "nico":
		return {}
	var gancho: Vector3 = j.utileria._area_gancho.global_position
	var frente := Vector3(gancho.x, 0, gancho.z - .8)
	if plano(frente - j.nico.position) > .25:
		return {"hacia": frente}
	mirar(gancho)
	return {"usar": int(p.t_arena * 4.0) % 2 == 0}


func ordenar(perfil: String) -> Dictionary:
	var i: int = p.arena
	var n = j.nico
	if perfil in ["corredor", "sigiloso", "plantado"]:
		var llave := buscar_llave()
		if not llave.is_empty():
			return llave
	match perfil:
		"quieto":
			var paso := hacia(REFUGIOS[i])
			return {"hacia": paso, "agachar": paso == Vector3.INF}
		"corredor":
			if i == 2:
				# El sendero: derecho al bajo.
				return {"hacia": hacia(Vector3(-37.8, 0, 48.6)), "correr": true}
			if i == 3:
				# No hay salida: va y viene por la orilla.
				var ida := int(p.t_arena / 5.0) % 2 == 0
				return {"hacia": hacia(Vector3(-47.2, 0, 50.4) if ida else Vector3(-45.4, 0, 54.0)), "correr": true}
			return trabajar(true)
		"sigiloso":
			var t: Dictionary = p._tranca_actual()
			# La ventana de la estación: Julián en la punta de un pasillo de afuera, del otro lado del salón.
			var lejos: bool = not p._presente or (p._pie().x < -1.2 and absf(p._pie().z + .5) > 1.2)
			if i == 0 and lejos and p._abierta:
				_m.va = true
			lejos = lejos or _m.get("va", false)
			if i == 2:
				# Espera en la mata de la bifurcación a que Julián se meta por la huella vieja y baja.
				if p._abierta or _m.get("baja", false):
					_m.baja = true
					return {"hacia": hacia(Vector3(-37.8, 0, 48.6))}
			elif i == 1 or (not t.is_empty() and p._tranca_disponible(t) and (lejos or p._tranca_en != "")):
				if i == 1 and not p._tranca_disponible(t):
					var espera := hacia(REFUGIOS_SIGILO[i])
					return {"hacia": espera, "agachar": espera == Vector3.INF}
				return trabajar(false)
			var paso := hacia(REFUGIOS_SIGILO[i])
			return {"hacia": paso, "agachar": paso == Vector3.INF}
		"vuelve":
			return {"hacia": VUELTAS[i]}
		"plantado":
			if i < 2:
				return trabajar(false)
			return {}
	return {}


# --- Invariantes ----------------------------------------------------------------


## Lo que tiene que valer en cada paso de cualquier partida.
func invariantes(quien: String):
	var n = j.nico
	if p._transito <= 0.0:
		var fuera: float = p._fuera(n.position)
		if fuera > .4:
			_m.fuera = maxf(_m.get("fuera", 0.0), fuera)
		if n.position.y < -.6 or n.position.y > 1.2:
			_m.sin_piso = true
	if p._presente and p._actor.raiz.visible:
		var lejos := INF
		var pie: Vector3 = p._pie()
		var suelo := Vector3(pie.x, 0, pie.z)
		for e in Arenas.ARENAS[p.arena].aristas:
			var a: Dictionary = Arenas.ARENAS[p.arena]
			lejos = minf(
				lejos, suelo.distance_to(Geometry3D.get_closest_point_to_segment(suelo, a.nodos[e[0]], a.nodos[e[1]]))
			)
		_m.grafo = maxf(_m.get("grafo", 0.0), lejos)
	_m.agarres_arena = maxi(_m.get("agarres_arena", 0), p.agarres_arena)
	if p.revelaciones > 1 or p.capturas > 1:
		_m.repetido = true
	if d.final != "":
		_m.final = quien


## Lo que se comprueba al terminar una partida (entera o de una arena).
func cierre(quien: String, entera: bool):
	ver(_m.get("fuera", 0.0) <= .4, "%s: Nico nunca sale del cerco (quedó a %.2f m)" % [quien, _m.get("fuera", 0.0)])
	ver(not _m.get("sin_piso", false), quien + ": Nico siempre sobre piso")
	ver(_m.get("grafo", 0.0) < .5, "%s: Julián a menos de medio metro del grafo (%.2f)" % [quien, _m.get("grafo", 0.0)])
	ver(
		_m.get("agarres_arena", 0) <= 2,
		"%s: como mucho dos agarres por arena (%d)" % [quien, _m.get("agarres_arena", 0)]
	)
	ver(not _m.get("repetido", false), quien + ": la revelación y la captura no se repiten")
	ver(not _m.has("final") and d.final == "", quien + ": ningún agarre termina la partida")
	if entera:
		ver(p.revelaciones == 1, "%s: la revelación pasa exactamente una vez (%d)" % [quien, p.revelaciones])
		ver(
			p.revelada_a >= 0.0 and p.revelada_a < 5.0,
			"%s: la revelación con Nico a menos de 5 m (%.1f)" % [quien, p.revelada_a]
		)
		ver(d.datos.get("sab_revelada", false), quien + ": queda anotada la revelación")


func capturado(quien: String):
	var n: Vector3 = j.nico.position
	ver(p.terminada and p.capturas == 1, "%s: la captura pasa exactamente una vez (%d)" % [quien, p.capturas])
	ver(Arenas.captura(j.tajamar).has_point(Vector2(n.x, n.z)), "%s: la captura es al pie del paredón %s" % [quien, n])
	ver(p.reloj < 480.0, "%s: la captura llega antes de los ocho minutos (%.0f s)" % [quien, p.reloj])
	ver(
		d.fase == "sab_tajamar" and d.paso == "captura",
		"%s: el director queda en la captura (%s / %s)" % [quien, d.fase, d.paso]
	)


# --- Las cinco partidas ---------------------------------------------------------


func preparar(desde: int, con_luz: bool):
	soltar_teclas()
	p.limpiar()
	d.final = ""
	for clave in ["sab_agarres", "sab_tobillo", "sab_revelada", "sab_quieto", "sab_vistas", "sab_arena"]:
		d.datos.erase(clave)
	if desde > 1:
		d.datos.sab_revelada = true
	if d.fase != Arenas.ARENAS[desde].tramo:
		d.ir(Arenas.ARENAS[desde].tramo, true)
	soltar_pantallas()
	j.hud.aviso("")
	# La linterna grande: se la dio Sergio el miércoles.
	d.datos.linterna = "tiene"
	d.datos.linterna_pilas = 1.0
	j.linterna.reponer(d.datos)
	if con_luz:
		j.objetos.agarrar(j.linterna.cuerpo)
		j.linterna.prender(true)
	_m = {}
	_eventos = []
	_destino = Vector3.INF
	_ruta = []
	p.empezar(desde)


## Un paso de partida: la orden del jugador, el reloj del juego y las invariantes.
func paso(quien: String, orden: Dictionary):
	_pasos += 1
	if _pasos % CUADRO_CADA == 0:
		await physics_frame
	mandar(orden)
	var arena_antes: int = p.arena
	var agarres_antes: int = p.agarres
	var revelaciones_antes: int = p.revelaciones
	j.tick(DTP)
	if p.revelaciones != revelaciones_antes:
		ver(j.hud.texto.text == p._lineas.b_mochila_uno, quien + ": el cambio de objetivo conserva la revelación")
	if p.arena != arena_antes:
		_m["entra_%d" % p.arena] = p.reloj
		if p.arena == 3:
			ver(p._demora <= 16.0, quien + ": adelantar a Julián no suma la parte del sendero que no caminó")
			_m.hasta_tajamar = p._dichas.keys().filter(func(id): return id.begins_with("c_"))
		_m["agarres_%d" % arena_antes] = _m.get("agarres_arena_actual", 0)
		_m.agarres_arena_actual = 0
		_destino = Vector3.INF
	if j.sonido.contenido > .5:
		_m.contuvo = true
	if p.estado == "agarra":
		# Agarrado no se mueve, y la manga queda tironeada.
		_m.manga = _m.get("manga", true) and j.manos.agarrada
		_m.anclado = _m.get("anclado", true) and plano(j.nico.velocity) < .01
	if p.agarres != agarres_antes:
		_m.agarres_arena_actual = _m.get("agarres_arena_actual", 0) + 1
		if p.agarres == 1:
			_m.perdio = j.linterna.estado == "perdida"
	invariantes(quien)
	if traza and int(p.reloj) != int(p.reloj - DTP):
		print(
			(
				"TRAZA %s %s %s t=%.0f nico (%.1f, %.1f) baja %.1f v %.1f · julián (%.1f, %.1f) %s %s→%s alerta %.2f ve %s"
				% [
					quien,
					mmss(p.reloj),
					Arenas.ARENAS[p.arena].id,
					p.t_arena,
					j.nico.position.x,
					j.nico.position.z,
					j.nico._bajar,
					plano(j.nico.velocity),
					p._pie().x if p._presente else 0.0,
					p._pie().z if p._presente else 0.0,
					p.estado,
					p.en.a,
					p.en.b,
					p.alerta,
					str(p._veo)
				]
			)
		)


func partida(perfil: String):
	preparar(0, perfil == "corredor")
	if perfil == "corredor":
		ver(j.linterna.luz_propia(), "el corredor sale con la linterna prendida")
	var tope := 800.0
	while not p.terminada and p.reloj < tope:
		await paso(perfil, ordenar(perfil))
	# La captura termina de ponerse detrás del negro.
	for i in 30:
		await paso(perfil, {})
	var agarres: int = p.agarres
	var monte: Array = p._dichas.keys().filter(func(id): return id.begins_with("c_"))
	ver(monte == _m.hasta_tajamar, perfil + ": el diálogo del monte no se arrastra al tajamar")
	var fila := (
		"PARTIDA %-9s captura %s · depósito %s · sendero %s · tajamar %s · agarres %d · desalojos %d · quieto %s"
		% [
			perfil,
			mmss(p.reloj),
			mmss(_m.get("entra_1", 0.0)),
			mmss(_m.get("entra_2", 0.0)),
			mmss(_m.get("entra_3", 0.0)),
			agarres,
			p.desalojos,
			str(d.datos.get("sab_quieto", false))
		]
	)
	_resumen.append(fila + " · monte " + str(monte))
	for e in _eventos:
		_resumen.append("        " + e)
	cierre(perfil, true)
	capturado(perfil)
	if perfil in ["corredor", "sigiloso"]:
		ver(monte.has("c_acompanar") and monte.has("c_minuto"), perfil + ": el recuerdo del miércoles")
		ver(monte.size() <= 5, perfil + ": en el camino directo no recita la lista entera")
		ver(p.reloj - _m.entra_3 < 72.0, "%s: nadie espera al pie del agua más de una bajada y una búsqueda" % perfil)
	match perfil:
		"quieto":
			ver(
				p.reloj >= 402.0 and p.reloj <= 480.0,
				"el escondido pasa por los desalojos y llega antes de ocho minutos (%s)" % mmss(p.reloj)
			)
			ver(not d.datos.get("sab_quieto", false), "el que se esconde no es «el que no corrió»")
			ver(_m.get("contuvo", false), "escondido con Julián cerca, contiene la respiración")
			ver(j.sonido.contenido == 0.0, "capturado, ya no contiene nada")
		"corredor":
			ver(p.reloj >= 250.0 and p.reloj <= 330.0, "al corredor le rinde bajar rápido (%s)" % mmss(p.reloj))
			ver(agarres >= 1, "el corredor pasa por los agarres (%d)" % agarres)
			ver(_m.get("perdio", false), "el primer agarre de la noche le cuesta la linterna")
			ver(_m.get("manga", false) and _m.get("anclado", false), "agarrado no se mueve y la manga queda tironeada")
			ver(not j.linterna.luz_propia(), "sin la linterna grande queda a oscuras (le queda el Nokio)")
			ver(d.datos.get("sab_agarres", 0) == agarres, "los agarres quedan en los datos")
			if agarres >= 2:
				ver(p.tobillo and d.datos.get("sab_tobillo", false), "el segundo agarre le cuesta el tobillo")
		"sigiloso":
			ver(p.reloj >= 300.0 and p.reloj <= 360.0, "el sigiloso llega entre 5 y 6 min (%s)" % mmss(p.reloj))
			ver(agarres == 0, "el sigiloso llega sin agarres (%d)" % agarres)
		"vuelve":
			ver(agarres + p.desalojos >= 1, "al que vuelve Julián lo encuentra")
		"plantado":
			ver(d.datos.get("sab_quieto", false), "el quieto de después de la revelación llega con sab_quieto")


func mmss(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]


# --- Aristas, retoma, Nokio y azar ----------------------------------------------


## Cada arista se pisa con cada estado de las puertas. La que cruza una abertura del guion (el vidrio bajo,
## la puerta del depósito que cede) sólo tiene que tener piso en las dos puntas.
func aristas():
	var puertas := ["frente", "servicio"]
	var contadas := 0
	for estado in 4:
		for k in puertas.size():
			var abierta: bool = (estado >> k) & 1 == 1
			var hoja: Dictionary = j.edificio.puertas[puertas[k]]
			hoja.hoja.position.x = hoja.destino if abierta else 0.0
			hoja.abierta = abierta
		for a in Arenas.ARENAS:
			for e in a.aristas:
				var u: Vector3 = a.nodos[e[0]]
				var v: Vector3 = a.nodos[e[1]]
				if e.size() > 2:
					continue
				contadas += 1
				ver(
					j.gente._pisable(u, v) and j.gente._pisable(v, u),
					"%s: %s–%s se pisa (puertas %d)" % [a.id, e[0], e[1], estado]
				)
	for k in puertas:
		var hoja: Dictionary = j.edificio.puertas[k]
		hoja.hoja.position.x = 0.0
		hoja.abierta = false
	var nodos := 0
	for a in Arenas.ARENAS:
		nodos += a.nodos.size()
		ver(a.nodos.size() <= 17, a.id + ": un grafo chico")
		for id in a.recorrido + a.get("revisa", []):
			ver(a.nodos.has(id), "%s: el recorrido pasa por nodos del grafo (%s)" % [a.id, id])
		for beat in a.guion:
			if beat[1] in ["va", "aparece", "planta"]:
				ver(a.nodos.has(beat[2]), "%s: el guion nombra nodos del grafo (%s)" % [a.id, beat[2]])
		ver(
			Arenas.momento(a, "abre") >= 0.0 and Arenas.momento(a, "desaloja") > Arenas.momento(a, "abre"),
			a.id + ": abre y desaloja"
		)
		ver(is_equal_approx(Arenas.momento(a, "desaloja"), a.maximo), a.id + ": el máximo es su desalojo")
		ver(p._fuera_de(a.zonas, a.entrada[0]) < .01, a.id + ": Nico entra adentro del cerco")
	_resumen.append("GRAFOS  %d nodos y %d aristas pisables en los cuatro estados de puertas" % [nodos, contadas / 4])


## El punto de control: cada arena guarda al entrar y retomar reproduce esa entrada.
func retomar():
	# Los saltos del panel son un ensayo (no guardan): acá hace falta el guardado de verdad.
	h.ensayo = false
	for i in Arenas.ARENAS.size():
		preparar(maxi(i - 1, 0), false)
		if i > 0:
			p.forzar("arena")
			for k in 40:
				await paso("retoma", {})
		ver(p.arena == i and d.fase == Arenas.ARENAS[i].tramo, "retoma: entra a %s" % Arenas.ARENAS[i].id)
		var guardado = d.leer()
		ver(
			guardado != null and guardado.fase == Arenas.ARENAS[i].tramo,
			"retoma: %s guarda al entrar" % Arenas.ARENAS[i].id
		)
		if guardado != null and i > 0:
			ver(
				int(guardado.datos.get("sab_arena", -1)) == i,
				"retoma: queda el punto de control de %s" % Arenas.ARENAS[i].id
			)
		# Un rato adentro: lo corren, se mueve.
		for k in 300:
			await paso("retoma", {"hacia": REFUGIOS[i]})
		var entrada: Vector3 = Arenas.ARENAS[i].entrada[0]
		p.limpiar()
		ver(not p.activa and not j.gente._actores.hombre.raiz.visible, "retoma: sin persecución, Julián no está")
		p.empezar(int(d.datos.get("sab_arena", 0)))
		ver(
			p.arena == i and p.t_arena == 0.0 and p.agarres_arena == 0,
			"retoma: %s arranca de cero" % Arenas.ARENAS[i].id
		)
		ver(plano(j.nico.position - entrada) < .05, "retoma: Nico en la entrada de %s" % Arenas.ARENAS[i].id)
		ver(p.estado == "guion" and p.alerta == 0.0, "retoma: Julián vuelve al principio de su guion")
		ver(j.sin_congelar, "retoma: el reloj no se congela en la arena")
	h.ensayo = true


## Lo que no sale en una partida entera: por qué no responde la salida, el objeto que distrae (una vez),
## el teléfono de Julián y las puertas, que no cambian de estado.
func detalles():
	preparar(0, false)
	ver(p.traba() == "vidrio", "al principio la cerradura no responde: Julián mira por el vidrio")
	ver(p.texto("deposito_cerradura") == "", "y no ofrece nada")
	for k in int(70.0 / DTP):
		await paso("detalles", {"hacia": hacia(REFUGIOS[0]), "agachar": plano(j.nico.position - REFUGIOS[0]) < .4})
	ver(p.traba() == "adentro", "recién entrado anda por el lado del depósito: todavía no")
	ver(
		p.estado == "recorre" and p.alerta < .2,
		"escondido en el pasillo del medio no lo vio (%s, %.2f)" % [p.estado, p.alerta]
	)
	ver(p.oculto(), "Nico está oculto")
	# Las puertas no cambian de estado durante la persecución.
	var frente: bool = j.edificio.puertas.frente.abierta
	ver(p.accion("frente") and j.edificio.puertas.frente.abierta == frente, "la puerta del frente no responde")
	# Un objeto que cae: va a ver, una sola vez.
	var lejos := Vector3(2.7, 0, -2.0)
	j.objetos.impacto.emit(lejos, 2.0)
	await paso("detalles", {"agachar": true})
	ver(
		p.estado == "sospecha" and plano(p.punto - lejos) < .1,
		"un golpe lo pone a sospechar hacia el ruido (%s)" % p.estado
	)
	for k in int(2.0 / DTP):
		await paso("detalles", {"agachar": true})
	var cerca: float = plano(p._pie() - lejos)
	for k in int(6.0 / DTP):
		await paso("detalles", {"agachar": true})
	ver(plano(p._pie() - lejos) < maxf(cerca, 1.2), "y va hacia donde sonó")
	for k in int(14.0 / DTP):
		await paso("detalles", {"agachar": true})
	ver(p.estado in ["recorre", "vuelve"], "después vuelve a su recorrido (%s)" % p.estado)
	j.objetos.impacto.emit(Vector3(-4, 0, -2.4), 2.0)
	await paso("detalles", {"agachar": true})
	ver(p.estado in ["recorre", "vuelve"], "el segundo golpe de la arena ya no lo distrae")
	# El teléfono de Julián: si Nico lo llama, suena donde esté y lo frena.
	p.sonar_telefono()
	var pie: Vector3 = p._pie()
	for k in int(2.0 / DTP):
		await paso("detalles", {"agachar": true})
	ver(plano(p._pie() - pie) < .3, "con el teléfono sonando se frena a atender")
	# Cuando el guion la abre, la cerradura responde y se trabaja manteniendo la tecla.
	p.t_arena = 119.5
	for k in int(1.0 / DTP):
		await paso("detalles", {"agachar": true})
	ver(p.traba() == "" and p._abierta, "a los dos minutos la cerradura responde")
	ver(p.texto("deposito_cerradura") == Copy.t("persecucion.accion.cerradura"), "y ofrece forzarla")
	soltar_teclas()
	p.limpiar()
	# El depósito: el pasador no existe hasta que Julián está en los armarios.
	preparar(1, false)
	for k in int(30.0 / DTP):
		await paso("detalles", {})
	ver(
		p.traba() == "luz_puerta" and p.texto("servicio_pasador") == "",
		"su luz bajo la puerta de servicio: no hay pasador"
	)
	ver(p._rendija.visible, "la luz por abajo de la puerta se ve")
	ver(p.accion("servicio_pasador") and p._tranca_en == "", "apretar igual no hace nada")


## Con los dos agarres gastados, contra el rincón del frente este (lejos del grafo): desde `abre` lo saca
## de la arena. Antes se quedaba a dos pasos alumbrándolo hasta el máximo.
func rincon():
	preparar(0, false)
	var esquina := Vector3(4.75, 0, -3.85)
	var parado := 0.0
	var peor := 0.0
	for k in int(200.0 / DTP):
		if k == 1:
			p.agarres_arena = 2
		var lejos := plano(j.nico.position - esquina) > .3
		await paso("rincon", {"hacia": hacia(esquina) if lejos else Vector3.INF})
		if p.arena != 0:
			break
		var alumbra: bool = p.estado == "persigue" and plano(p._pie() - j.nico.position) < 6.5
		parado = parado + DTP if alumbra and p._abierta else 0.0
		peor = maxf(peor, parado)
	ver(
		p.arena == 1 and p.desalojos == 1 and peor < 10.0,
		"rincón: con los agarres gastados lo saca apenas responde la salida (%d, %.0f s)" % [p.arena, peor]
	)
	soltar_teclas()
	p.limpiar()


## Abrir el Nokio no detiene nada, y su pantalla es una luz propia.
func nokio():
	preparar(0, false)
	for k in int(70.0 / DTP):
		await paso("nokio", {"hacia": hacia(REFUGIOS[0])})
	ver(p._presente and p._suelto, "nokio: Julián ya entró al salón")
	ver(not j.linterna.luz_propia(), "nokio: a oscuras no hay luz propia")
	j.celular.abrir()
	ver(j.lectura == "sms", "nokio: el celular se abre durante la persecución")
	ver(j.linterna.luz_propia(), "nokio: la pantalla abierta cuenta como luz propia")
	var t: float = p.t_arena
	var pie: Vector3 = p._pie()
	var antes: Vector3 = j.nico.position
	for k in int(5.0 / DTP):
		await paso("nokio", {"hacia": Vector3(-1.6, 0, -.5)})
	ver(p.t_arena > t + 4.9, "nokio: el tiempo de la arena sigue corriendo")
	ver(plano(p._pie() - pie) > .5, "nokio: Julián sigue caminando")
	ver(plano(j.nico.position - antes) > .5, "nokio: Nico se puede mover con el celular abierto")
	j.cerrar()
	soltar_teclas()


## Veinte semillas por arena: entradas al azar cada medio segundo, hasta que la arena termina.
func azar():
	var corridas := 0
	for i in Arenas.ARENAS.size():
		var a: Dictionary = Arenas.ARENAS[i]
		for semilla in 20:
			_azar.seed = 1811 * (i + 1) + semilla
			preparar(i, semilla % 2 == 0)
			_orden = {}
			_orden_t = 0.0
			var quien := "azar %s #%d" % [a.id, semilla]
			var tope: float = a.maximo + 200.0
			while p.arena == i and not p.terminada and p.t_arena < tope:
				_orden_t -= DTP
				if _orden_t <= 0.0:
					_orden_t = .5
					var n: Vector3 = j.nico.position
					var rumbo := _azar.randf() * TAU
					_orden = {
						"hacia": n + Vector3(cos(rumbo), 0, sin(rumbo)) * 30.0 if _azar.randf() < .8 else Vector3.INF,
						"correr": _azar.randf() < .4,
						"agachar": _azar.randf() < .3,
						"usar": _azar.randf() < .5,
					}
					# A veces se para delante de la tranca y la mira: que también trabaje cosas.
					var t: Dictionary = p._tranca_actual()
					if not t.is_empty() and _azar.randf() < .25 and frente_a(t) != Vector3.INF:
						j.nico.position = frente_a(t) + Vector3.UP * j.nico.position.y
						mirar(p._zonas[t.accion].global_position)
						_orden = {"usar": true}
				await paso(quien, _orden)
			for k in 30:
				await paso(quien, {})
			corridas += 1
			ver(p.terminada or p.arena == i + 1, "%s: la arena termina (%s, %.0f s)" % [quien, p.estado, p.t_arena])
			cierre(quien, false)
			if i == 1:
				ver(p.revelaciones == 1 and p.revelada_a < 5.0, "%s: la revelación, una vez y de cerca" % quien)
			if p.terminada:
				var n: Vector3 = j.nico.position
				ver(
					p.capturas == 1 and Arenas.captura(j.tajamar).has_point(Vector2(n.x, n.z)),
					quien + ": captura al pie del paredón"
				)
	_resumen.append(
		"AZAR    %d corridas sin romper una invariante" % corridas if fallos == 0 else "AZAR    %d corridas" % corridas
	)
