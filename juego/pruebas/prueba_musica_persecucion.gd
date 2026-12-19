extends "res://pruebas/arnes_persecucion.gd"
## La música de la persecución del sábado, tramo por tramo (docs/diseno/MUSICA-4.0.md), sobre una partida
## entera del corredor (arnes_persecucion.gd: pasa por los agarres) y dos escenas sueltas. En cada paso:
##   · lo pedido es lo que hace Julián (sospecha, persigue, agarra; con su recorrido, «recorre»; siguiendo
##     su línea de tiempo, lo que pidió el guion de la arena), y se pide en el paso en que cambia;
##   · nada entra antes de lo que pasó: una capa nueva espera lo que dice el director (0,7 s; el agarre,
##     0,15 s);
##   · con veda (una aparición de culpa) o con el silencio del campo no suena nada;
##   · cada agarre se corta solo y no vuelve hasta el próximo cambio de Julián;
##   · la revelación la corta en seco, y la línea se oye sola;
##   · el depósito suena a sospecha desde el golpe en la puerta; el sendero entra persiguiendo y afloja
##     cuando Julián deja de correr; el tajamar es de ella (la pasarela): silencio hasta la captura;
##   · la captura trae su pieza, después, y limpiar la persecución lo calla todo.
const TIC := "persecucion_tic"
const PERCUSION := "persecucion_percusion"
## Lo que espera una capa nueva antes de entrar (musica.gd: RETARDO y RETARDO_AGARRE), con un paso de margen.
const ESPERA := .7 - 2.0 * DTP
const ESPERA_AGARRE := .15 - 2.0 * DTP
## Lo que tarda un corte en seco en dejar todo en cero (musica.gd: CORTE), con margen.
const CORTE := .45
## Hasta cuándo puede sonar un agarre (musica.gd: AGARRE + AGARRE_MARGEN + CORTE), con margen.
const AGARRE_TOPE := 3.0

var _antes := {}
var _estado_antes := ""
var _desde_pedido := 99.0
var _callada := 0.0
var _agarre_t := -1.0
var _agarre_entero := false
var _agarres_oidos := 0
var _revelada_t := -1.0
var _sonaba_antes_de_revelar := false
var _suena := {}
var _por_arena := {}
var _en_arena := 0.0
var _pedidos := {}


func probar():
	await montar_mundo()
	await claro()
	await partida_oida()
	await captura_quieta()
	await terminar("MUSICA DE LA PERSECUCION")


## Lo que tiene que estar pedido según lo que hace Julián.
func esperado() -> String:
	if p.estado in ["sospecha", "persigue", "agarra"]:
		return p.estado
	if p.estado == "guion":
		return p._musica_guion
	return "recorre"


func callado(m: Dictionary) -> bool:
	return m.capas.is_empty() and m.pieza == ""


## Un paso de escucha, después del paso de juego.
func oir(arena_antes: int, estado_antes: String, revelaciones_antes: int, agarres_antes: int):
	var m: Dictionary = j.musica.sonando()
	var arena: String = Arenas.ARENAS[p.arena].id
	_en_arena = 0.0 if p.arena != arena_antes else _en_arena + DTP
	# Lo pedido cambia en el paso en que cambia lo que hace Julián.
	if m.estado != _estado_antes:
		_desde_pedido = 0.0
		_pedidos[m.estado] = _pedidos.get(m.estado, 0) + 1
	else:
		_desde_pedido += DTP
	_estado_antes = m.estado
	var revelo: bool = p.revelaciones != revelaciones_antes
	if p.activa and not p.terminada and p._transito <= 0.0:
		# La veda, el silencio y el corte de la revelación olvidan lo pedido: vuelve con el próximo cambio.
		ver(
			m.estado == "" or m.estado == esperado(),
			"%s: pedido «%s» con Julián en %s (se esperaba «%s»)" % [arena, m.estado, p.estado, esperado()]
		)
		if p.estado != estado_antes and not revelo and p.estado != "captura":
			ver(m.estado == esperado(), "%s: Julián pasa a %s y la música queda en «%s»" % [arena, p.estado, m.estado])
		if p.arena != arena_antes:
			ver(m.estado == "recorre", "%s: se entra con «recorre» (%s)" % [arena, m.estado])
	# Nada entra antes de lo que pasó.
	for capa in m.capas:
		if not _antes.has(capa):
			var espera := ESPERA_AGARRE if m.estado == "agarra" else ESPERA
			ver(
				_desde_pedido >= espera,
				"%s: %s entra a los %.2f s del pedido «%s»" % [arena, capa, _desde_pedido, m.estado]
			)
	# Con veda o con el silencio del campo no suena nada.
	_callada = _callada + DTP if m.vedada or m.silencio else 0.0
	if _callada > CORTE:
		ver(callado(m), "%s: suena %s con veda o silencio" % [arena, m.capas.keys()])
	# El agarre: sube todo, se corta solo y no vuelve hasta el próximo cambio.
	if p.agarres != agarres_antes:
		ver(m.estado == "agarra", "%s: el agarre pide «agarra» (%s)" % [arena, m.estado])
		_agarre_t = 0.0
		_agarre_entero = false
		_agarres_oidos += 1
	elif _agarre_t >= 0.0:
		_agarre_t += DTP
		if m.estado != "agarra":
			_agarre_t = -1.0
		else:
			if m.capas.size() == 5 and m.capas.get(PERCUSION, 0.0) > 1.2:
				_agarre_entero = true
			if _agarre_t > AGARRE_TOPE:
				ver(m.cortada and callado(m), "%s: el agarre no se cortó solo (%s)" % [arena, m.capas.keys()])
	# La revelación: corte en seco, y la línea se oye sola.
	if revelo:
		_revelada_t = 0.0
		_sonaba_antes_de_revelar = not _antes.is_empty()
		ver(m.estado == "" and m.linea > 0.0, "la revelación olvida lo pedido y abre su silencio (%s)" % m.estado)
	elif _revelada_t >= 0.0:
		_revelada_t += DTP
		if _revelada_t > CORTE and _revelada_t < 6.0:
			ver(callado(m), "a los %.1f s de la revelación suena %s" % [_revelada_t, m.capas.keys()])
	# Cuánto sonó cada cosa, en total y en cada arena.
	for capa in m.capas:
		_suena[capa] = _suena.get(capa, 0.0) + DTP
		_por_arena[arena + ":" + capa] = _por_arena.get(arena + ":" + capa, 0.0) + DTP
	if m.estado == "persigue" and m.capas.has(PERCUSION):
		_por_arena[arena + ":persigue"] = _por_arena.get(arena + ":persigue", 0.0) + DTP
	if arena == "sendero" and _en_arena < 21.0 and m.capas.has(PERCUSION):
		_por_arena["sendero:entrada"] = _por_arena.get("sendero:entrada", 0.0) + DTP
	if arena == "tajamar" and _en_arena > 1.0 and not p.terminada and not callado(m):
		_por_arena["tajamar:suena"] = _por_arena.get("tajamar:suena", 0.0) + DTP
	_antes = m.capas


func paso_oido(quien: String, orden: Dictionary):
	var arena_antes: int = p.arena
	var estado_antes: String = p.estado
	var revelaciones_antes: int = p.revelaciones
	var agarres_antes: int = p.agarres
	await paso(quien, orden)
	campo(DTP)
	oir(arena_antes, estado_antes, revelaciones_antes, agarres_antes)


## El silencio del campo corre con los cuadros de verdad (audio.gd lo mueve en su _process) y esta prueba
## corre con el reloj del juego, decenas de pasos por cuadro: sin esto, los nueve segundos de silencio de
## la revelación durarían media persecución. Acá el campo avanza con cada paso, como en una partida.
func campo(dt: float):
	j.sonido.campo.avanzar(j.sonido, j, dt)


## Pasos de reloj sin jugador (Nico quieto donde está), con el campo al mismo paso.
func correr_oyendo(pasos: int):
	for i in pasos:
		j.tick(DTP)
		campo(DTP)


## La captura del quieto, desde la estación: Camila no estaba en la pasarela y aparece en la captura. Su
## veda entra y sale ahí, y la pieza igual llega.
func captura_quieta():
	if j.culpa.activa() != "":
		j.culpa.desaparecer(j.culpa.activa())
	preparar(0, false)
	correr_oyendo(int(5.0 / DTP))
	p.forzar("captura")
	var sono := false
	for i in int(20.0 / DTP):
		await paso("quieto", {})
		campo(DTP)
		var m: Dictionary = j.musica.sonando()
		sono = sono or (m.pieza == "captura" and m.grupo == "pieza")
	ver(sono, "la captura del quieto, con Camila recién aparecida, también trae su pieza")


## La partida entera del corredor, escuchada paso por paso.
func partida_oida():
	var perfil := "corredor"
	preparar(0, true)
	var m: Dictionary = j.musica.sonando()
	ver(m.estado == "recorre", "al empezar en la estación se pide «recorre» (%s)" % m.estado)
	ver(callado(m), "y todavía no suena: primero el golpe en el vidrio")
	_estado_antes = m.estado
	_desde_pedido = 0.0
	_antes = {}
	while not p.terminada and p.reloj < 800.0:
		await paso_oido(perfil, ordenar(perfil))
	ver(p.terminada, "el corredor llega a la captura (%s)" % mmss(p.reloj))
	# La captura termina de ponerse detrás del negro; la pieza llega después.
	for i in 30:
		await paso_oido(perfil, {})
	m = j.musica.sonando()
	ver(not m.vedada, "en la captura se levanta la veda de la pasarela")
	ver(m.pieza_pedida == "captura" or m.pieza == "captura", "la captura pide su pieza (%s)" % [m])
	var sono := false
	for i in 240:
		await paso_oido(perfil, {})
		m = j.musica.sonando()
		sono = sono or (m.pieza == "captura" and m.grupo == "pieza")
	ver(sono, "y la pieza de la captura suena, después")
	ver(m.estado == "", "con la pieza no queda ningún estado de persecución pedido (%s)" % m.estado)
	print(
		(
			"MUSICA corredor: captura %s · agarres %d · pedidos %s · sonó %s"
			% [
				mmss(p.reloj),
				p.agarres,
				_pedidos,
				_suena.keys().map(func(c): return "%s %.0f s" % [c.trim_prefix("persecucion_"), _suena[c]])
			]
		)
	)
	# Cada estado se pidió y se oyó.
	for estado in ["recorre", "sospecha", "persigue", "agarra"]:
		ver(_pedidos.get(estado, 0) > 0, "en toda la persecución nunca se pidió «%s»" % estado)
	ver(
		_suena.get("persecucion_pulso", 0.0) > 20.0,
		"«recorre» casi no sonó (%.0f s)" % _suena.get("persecucion_pulso", 0.0)
	)
	ver(_suena.get(TIC, 0.0) > 10.0, "el tic de la sospecha casi no sonó (%.0f s)" % _suena.get(TIC, 0.0))
	ver(_suena.get(PERCUSION, 0.0) > 5.0, "la percusión casi no sonó (%.0f s)" % _suena.get(PERCUSION, 0.0))
	ver(p.agarres >= 1 and _agarres_oidos == p.agarres, "cada agarre se oyó (%d de %d)" % [_agarres_oidos, p.agarres])
	ver(_agarre_entero, "en el agarre entra todo, 3 dB arriba")
	# Tramo por tramo.
	ver(_por_arena.get("estacion:persecucion_pulso", 0.0) > 5.0, "en la estación suena el recorrido de Julián")
	ver(
		_por_arena.get("deposito:" + TIC, 0.0) > 20.0,
		"el depósito suena a sospecha desde el golpe en la puerta (%.0f s)" % _por_arena.get("deposito:" + TIC, 0.0)
	)
	ver(p.revelaciones == 1 and _revelada_t > 6.0, "la revelación pasó y su silencio se escuchó entero")
	ver(_sonaba_antes_de_revelar, "antes de la revelación sonaba algo: el corte es un corte")
	ver(
		_por_arena.get("sendero:entrada", 0.0) > 3.0,
		"el sendero entra persiguiendo (%.1f s de percusión en la bajada)" % _por_arena.get("sendero:entrada", 0.0)
	)
	ver(
		_por_arena.get("tajamar:suena", 0.0) < .5,
		"el tajamar es de ella: silencio hasta la captura (%.1f s)" % _por_arena.get("tajamar:suena", 0.0)
	)
	# Limpiar la persecución lo calla todo.
	soltar_teclas()
	p.limpiar()
	correr_oyendo(45)
	m = j.musica.sonando()
	ver(callado(m) and m.estado == "" and m.pieza_pedida == "", "al limpiar la persecución no queda música (%s)" % [m])


## Camila en el claro, en plena bajada: la música se veda y no vuelve sola.
func claro():
	preparar(2, false)
	_antes = {}
	_estado_antes = j.musica.sonando().estado
	_desde_pedido = 0.0
	_revelada_t = -1.0
	_agarre_t = -1.0
	# Nico corre sendero abajo, Julián baja corriendo atrás y la música lo sigue.
	for i in 330:
		await paso_oido("claro", ordenar("corredor"))
	var m: Dictionary = j.musica.sonando()
	ver(p.arena == 2 and not p.terminada, "sigue en el sendero (%s)" % Arenas.ARENAS[p.arena].id)
	ver(m.capas.has(PERCUSION), "en la bajada del sendero suena la persecución (%s)" % [m])
	soltar_teclas()
	# Del otro lado del tala caído, ella: de espaldas, mirando la tierra.
	j.nico.position = Vector3(-6.4, .05, 41.0)
	correr_oyendo(30)
	ver(j.culpa.activa() == "claro_espaldas", "en el claro aparece ella (%s)" % j.culpa.activa())
	m = j.musica.sonando()
	ver(m.vedada and callado(m), "con ella, silencio (%s)" % [m.capas.keys()])
	ver(m.estado == "" or m.respiro > 0.0 or m.vedada, "la veda olvida lo pedido")
	# Aunque Julián cambie de estado mientras tanto, no suena nada.
	for i in 150:
		correr_oyendo(1)
		ver(callado(j.musica.sonando()), "con veda suena algo en el paso %d" % i)
		if fallos > 0:
			break
	# Sale del claro: ella se va, la veda se levanta y queda el respiro.
	j.nico.position = Vector3(-8.0, .05, 27.0)
	j.nico.rotation.y = 0.0
	correr_oyendo(30)
	ver(j.culpa.activa() == "", "al salir del claro ya no está (%s)" % j.culpa.activa())
	m = j.musica.sonando()
	ver(not m.vedada and m.respiro > 0.0, "se levanta la veda y queda el respiro (%s)" % [m])
	ver(callado(m), "y durante el respiro no suena nada")
	p.limpiar()
	correr_oyendo(30)
