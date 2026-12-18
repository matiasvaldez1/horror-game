extends RefCounted
## Lo que pasa de noche sin que nadie lo mande: el aullido que nadie explica, el silencio afuera fumando, una
## pisada de más, el privado que llama y no habla, un camionero que conoce a Nico de Buenos Aires, las vacas que
## miran para atrás de Nico, un silbido. Todo tiene una explicación posible en el mundo (el eco del alero, un
## zorro, el viento en la chapa, un compañero del padre) y ninguna se confirma.
##
## Reglas (docs/diseno/NICO.md, «La ambigüedad con Beto» y «El aullido»):
##   · Cada partida arma su PLAN: el aullido siempre, a veces un segundo, y del resto al menos uno que se pueda
##     leer como Beto, uno como el pasado de Nico y uno como paranoia. El jugador nunca junta pruebas de una sola.
##   · La intensidad sube con la noche (TOPE por tramo) y la espera entre uno y otro se acorta (ENTRE).
##   · Uno por tramo, nunca con un diálogo, un papel, la pausa, una llamada sonando, el cliente pidiendo algo,
##     Beto a la vista (ni en el minuto después) ni otro sobresalto reciente (`a._silencio`).
##   · El silencio de campo_sonoro es el recurso central: casi todo termina en el campo callado.
##   · A las 03:12, antes del golpe en el vidrio, se calla todo (silencio central).
## Telemetría en ritmo.csv: «espontaneo:<id>:<lectura>» al pasar y «percibe:<id>:<cómo>» después: `de_frente`
## (lo tenía en cuadro), `giro` (se dio vuelta hacia ahí), `quieto` (siguió en lo suyo), `atendida` o `perdida`.
const Copy = preload("res://copy.gd")
## [nivel, lectura, tramos donde puede pasar]. Nivel: 1 sutil, 2 algo raro, 3 alguien.
const EVENTOS := {
	"aullido": [2, "paranoia", ["matrimonio", "clio", "ruben"]],
	"aullido_dos": [2, "paranoia", ["comprobar", "buscar", "aviso"]],
	"pisada": [2, "paranoia", ["relevo", "familia", "matrimonio", "clio", "ruben", "comprobar", "aviso"]],
	"pucho": [2, "beto", ["familia", "matrimonio", "clio", "ruben", "aviso"]],
	"vacas": [3, "beto", ["clio", "ruben", "comprobar", "aviso"]],
	"muda": [3, "pasado", ["matrimonio", "clio", "ruben"]],
	"conocido": [3, "pasado", ["relevo", "familia", "matrimonio", "clio"]],
	"silbido": [2, "pasado", ["ruben", "comprobar", "aviso"]],
}
## Lo más intenso que se permite en cada tramo. En la cantera ya pasa bastante.
const TOPE := {
	"relevo": 2, "familia": 2, "matrimonio": 3, "clio": 3, "ruben": 3, "comprobar": 3, "buscar": 2, "aviso": 3
}
const ORDEN := ["relevo", "familia", "matrimonio", "clio", "ruben", "comprobar", "buscar", "aviso"]
## Cuántos del resto entran en el plan, además de los aullidos.
const OPCIONALES := 4
## Segundos entre uno y otro: al empezar la noche y en la madrugada.
const ENTRE := Vector2(110., 55.)
## Segundos de tramo antes del primero, y de calma después de ver a Beto.
const ARRANQUE := 20.0
const TRAS_BETO := 60.0
## Segundos que se mira si Nico se da vuelta hacia lo que sonó.
const VENTANA := 5.0
## De dónde viene el aullido: el noroeste, las sierras (el norte es -Z).
const SIERRAS := Vector3(-.6, 0, -.8)
const POTRERO := Vector3(100., 1., -52.)
## El alero de chapa del costado del shop, donde silba el viento.
const ALERO := Vector3(-6.4, 3.1, -4.4)
const PLAYON := Rect2(-18., -18., 36., 28.)

var a
var j
var _azar := RandomNumberGenerator.new()
var _espera := 0.0
var _beto := TRAS_BETO
var _luego: Array = []
var _central := false
## Percepción del último: dónde sonó, desde cuándo y si ya se anotó.
var _fuente := Vector3.INF
var _fuente_id := ""
var _fuente_t := 0.0
## La pisada: cuánto viene caminando Nico y cuándo se frenó.
var _caminando := 0.0
var _parado := -1.0
## El camión del conocido, mientras viene.
var _camion := -1.0
var _forzado := ""


func montar(ambiente):
	a = ambiente
	j = a.j
	_azar.randomize()


func _datos() -> Dictionary:
	var d: Dictionary = j.desvio.datos
	if not d.has("espontaneos"):
		d.espontaneos = {}
	return d.espontaneos


func hecho(id: String) -> bool:
	return _datos().get("hechos", {}).has(id)


## El plan de la partida: {id: tramo desde el que puede pasar}. Se guarda con la partida.
func plan() -> Dictionary:
	var x := _datos()
	if x.has("plan"):
		return x.plan
	var elegidos := ["aullido"]
	if _azar.randf() < .6:
		elegidos.append("aullido_dos")
	var resto := []
	for id in EVENTOS:
		if not id.begins_with("aullido"):
			resto.append(id)
	_mezclar(resto)
	# Una de cada lectura, después las que salgan.
	for lectura in ["beto", "pasado", "paranoia"]:
		for id in resto:
			if EVENTOS[id][1] == lectura and id not in elegidos:
				elegidos.append(id)
				break
	for id in resto:
		if elegidos.size() - (2 if "aullido_dos" in elegidos else 1) >= OPCIONALES:
			break
		if id not in elegidos:
			elegidos.append(id)
	var p := {}
	for id in elegidos:
		var tramos: Array = EVENTOS[id][2]
		# Desde algún tramo de la primera mitad de su ventana: el resto queda para buscar la ocasión.
		p[id] = tramos[_azar.randi_range(0, maxi(0, (tramos.size() - 1) / 2))]
	x.plan = p
	return p


func _mezclar(lista: Array):
	for i in range(lista.size() - 1, 0, -1):
		var k := _azar.randi_range(0, i)
		var t = lista[i]
		lista[i] = lista[k]
		lista[k] = t


func fase(id: String):
	_luego.clear()
	_central = false
	_camion = -1.0
	_caminando = 0.0
	_parado = -1.0
	# La espera sigue de un tramo al otro (la curva), pero ningún tramo se pierde entero por ella.
	_espera = minf(_espera, 60.0)
	_cerrar_percepcion()


## Para el panel F1 o una prueba: pasa en cuanto haya lugar, aunque no esté en el plan.
func forzar(id: String):
	_datos().get("hechos", {}).erase(id)
	_forzado = id
	_espera = 0.0


func avanzar(dt: float):
	var d = j.desvio
	if not d.activo:
		return
	if a.etapa == "amenaza":
		_silencio_central(d)
		return
	if j.lectura != "" or j.ui.modo != "":
		return
	_muda_atendida(d)
	_beto = 0.0 if _beto_a_la_vista() else _beto + dt
	_seguir_percepcion(dt)
	_espera -= dt
	for i in range(_luego.size() - 1, -1, -1):
		_luego[i][0] -= dt
		if _luego[i][0] <= 0.0:
			var f: Callable = _luego[i][1]
			_luego.remove_at(i)
			f.call()
	if _camion >= 0.0:
		_conocido_pasa(dt)
	_pisadas(dt)
	if a.etapa not in ORDEN or not _hay_lugar(d):
		return
	var id := _elegir()
	if id != "" and _disparar(id):
		_marcar(id)


func _beto_a_la_vista() -> bool:
	if a._espia != "" or a._chata.visible:
		return true
	var hombre = j.gente._actores.get("hombre")
	return (
		hombre != null
		and hombre.raiz.is_visible_in_tree()
		and hombre.raiz.global_position.distance_to(j.nico.position) < 60.0
	)


func _hay_lugar(d) -> bool:
	if _espera > 0.0 or _beto < TRAS_BETO or a._silencio > 0.0 or a._tiempo < ARRANQUE:
		return false
	if d.despedida != "" or d.aviso_pendiente or d.elenco.estado not in ["", "espera"]:
		return false
	if d.paso in ["caja", "ticket", "anotar_venta", "presion"] or j.tareas.frotando:
		return false
	if d.pasado.sonando != "" or j.hud.tiempo > .3 or not _luego.is_empty() or _camion >= 0.0:
		return false
	if j.sonido.campo.callado():
		return false
	return _forzado != "" or _datos().get("ultimo_tramo", "") != a.etapa


func _elegir() -> String:
	if _forzado != "":
		var f := _forzado
		if _puede(f):
			_forzado = ""
			return f
		return ""
	var p := plan()
	var ahora := ORDEN.find(a.etapa)
	var urgente := ""
	var candidatos := []
	for id in p:
		if hecho(id):
			continue
		var e: Array = EVENTOS[id]
		var tramos: Array = e[2]
		if a.etapa not in tramos or ahora < ORDEN.find(p[id]) or e[0] > TOPE.get(a.etapa, 0):
			continue
		if not _puede(id):
			continue
		# El último tramo donde todavía puede pasar va primero.
		if tramos[-1] == a.etapa:
			urgente = id
		candidatos.append(id)
	if urgente != "":
		return urgente
	if candidatos.is_empty():
		return ""
	return candidatos[_azar.randi_range(0, candidatos.size() - 1)]


func _afuera() -> bool:
	return not j.interior(j.nico.position)


func _en_playon() -> bool:
	var p: Vector3 = j.nico.position
	return _afuera() and PLAYON.has_point(Vector2(p.x, p.z))


## Lo que pide cada uno de Nico y del lugar.
func _puede(id: String) -> bool:
	var n = j.nico
	match id:
		"aullido", "aullido_dos":
			# Afuera se oye mejor. Si Nico no sale, igual llega por el vidrio.
			return n.velocidad_bici <= 0.0 and (_afuera() or a._tiempo > 75.0)
		"pisada":
			return _parado >= 0.0 and _parado < .5 and _en_playon()
		"pucho":
			return n.sentado and j.descanso.silla == "silla_afuera" and j.descanso.pitadas > 0
		"vacas":
			var animales = j.get("animales")
			return (
				animales != null
				and _afuera()
				and n.position.distance_to(POTRERO) < 95.0
				and _mira_hacia(POTRERO, .82)
				and not animales.vacas_miran()
			)
		"muda":
			return j.celular.senal() > 0 and not j.paseo.bici.montado and n.velocidad_bici <= 0.0
		"conocido":
			var p: Vector3 = n.position
			return (
				_en_playon()
				and p.z < -2.0
				and absf(p.x) < 16.0
				and not j.sonido._truck.playing
				and not j.sonido._auto.playing
			)
		"silbido":
			return n.position.distance_to(ALERO) < 22.0 and n.velocidad_bici <= 0.0
	return false


func _mira_hacia(punto: Vector3, cono: float) -> bool:
	var cam: Camera3D = j.nico.cam
	var hacia := punto - cam.global_position
	var frente := -cam.global_basis.z
	hacia.y = 0.0
	frente.y = 0.0
	if hacia.length_squared() < .01 or frente.length_squared() < .01:
		return false
	return frente.normalized().dot(hacia.normalized()) > cono


func _marcar(id: String):
	var x := _datos()
	if not x.has("hechos"):
		x.hechos = {}
	x.hechos[id] = j.hud.reloj.text
	x.ultimo_tramo = a.etapa
	var orden: float = clampf(ORDEN.find(a.etapa) / float(ORDEN.size() - 1), 0.0, 1.0)
	_espera = lerpf(ENTRE.x, ENTRE.y, orden) * _azar.randf_range(.85, 1.2)
	a._silencio = maxf(a._silencio, 40.0)
	a.contexto.registrar(a, "espontaneo")
	j.historia.medir("espontaneo:%s:%s" % [id, EVENTOS[id][1]])
	if j.dev:
		j.dev.anotar("Noche  /  " + id)


func _luego_hacer(segundos: float, f: Callable):
	_luego.append([segundos, f])


func _pensar(texto: String, segundos := 6.0):
	j.hud.aviso(texto, segundos)


func _disparar(id: String) -> bool:
	var campo = j.sonido.campo
	var pie: Vector3 = j.nico.position
	match id:
		"aullido", "aullido_dos":
			var lejos := _azar.randf_range(70.0, 100.0)
			var donde := pie + SIERRAS.rotated(Vector3.UP, _azar.randf_range(-.35, .35)) * lejos
			donde.y = .6
			var voz = campo.sonar("aullido", donde)
			if voz == null:
				return false
			_percibir(id, donde)
			var largo: float = voz.stream.get_length() if voz.stream else 5.0
			# Después del aullido se calla todo: los perros del pueblo se quedan quietos.
			_luego_hacer(largo * .9, func(): _callar_despues(donde, id))
			_datos().aullidos = int(_datos().get("aullidos", 0)) + 1
		"pisada":
			var cam: Camera3D = j.nico.cam
			var atras := cam.global_basis.z
			atras.y = 0.0
			var donde := pie + atras.normalized() * 4.6
			donde.y = .05
			var paso = j.sonido.play_fx("paso_ripio%d" % _azar.randi_range(0, 3), donde)
			if paso == null:
				return false
			paso.unit_size = 5.0
			paso.pitch_scale = _azar.randf_range(.9, 1.0)
			j.hud.rotular("pisada", donde)
			_percibir(id, donde)
			_luego_hacer(.25, func(): campo.silencio(6.0, ""))
			_luego_hacer(2.6, func(): _pensar(Copy.t("noche.pisada_piensa")))
		"pucho":
			# La pisada del remate, atrás y al costado de la silla: donde el que fuma no ve.
			var donde := pie + Vector3(_azar.randf_range(-3.0, 3.0), .05, 9.5)
			if not campo.silencio(11.0, "ripio", donde):
				return false
			if j.get("animales"):
				j.animales.callar(11.0)
			_percibir(id, donde)
			_luego_hacer(1.4, func(): _pensar(Copy.t("noche.pucho_silencio"), 4.5))
			_luego_hacer(5.2, func(): _pensar(Copy.t("noche.pucho_vuelve")))
		"vacas":
			var cam: Camera3D = j.nico.cam
			var atras := cam.global_basis.z
			atras.y = 0.0
			# Miran a un punto a espaldas de Nico. Ahí no hay nada (o un zorro, o alguien).
			var punto := pie + atras.normalized() * 7.0
			if j.animales.vacas_mirar(punto, 28.0) <= 0:
				return false
			j.clima.relampago(false)
			campo.silencio(9.0, "")
			_percibir(id, punto)
			_luego_hacer(2.4, func(): _pensar(Copy.t("noche.vacas_piensa"), 7.0))
		"muda":
			if not j.desvio.pasado.llamar("muda"):
				return false
		"conocido":
			j.sonido.pasar("camion")
			if not j.sonido._truck.playing:
				return false
			# Baja de cambio frente a la estación, como los que frenan.
			j.sonido._frena = true
			j.sonido._frenando = false
			_camion = 0.0
		"silbido":
			if campo.sonar("silbido", ALERO) == null:
				return false
			_percibir(id, ALERO)
			_luego_hacer(3.2, func(): _pensar(Copy.t("noche.silbido_piensa"), 7.0))
		_:
			return false
	return true


func _callar_despues(donde: Vector3, id: String):
	j.sonido.campo.silencio(10.0, "")
	if j.get("animales"):
		j.animales.callar(10.0)
		j.animales.vacas_mirar(donde, 24.0)
	if id == "aullido":
		_luego_hacer(
			1.6, func(): _pensar(Copy.t("noche.aullido_cacho") if _oyo_lobo() else Copy.t("noche.aullido_piensa"), 7.0)
		)
	else:
		_luego_hacer(1.6, func(): _pensar(Copy.t("noche.aullido_otra_vez"), 6.0))


## Si Nico oyó en el pueblo lo del lobo (Cacho, el abuelo, Tito, el nieto).
func _oyo_lobo() -> bool:
	var x: Dictionary = j.desvio.datos
	if int(x.get("corrillo_plaza", 0)) >= 1 or int(x.get("corrillo_club", 0)) >= 1:
		return true
	var vida = j.desvio.vida
	if vida and vida.get("rutinas"):
		return vida.rutinas.sabe(vida.rutinas.CACHO, "lobo") or vida.rutinas.sabe("vec_pibe", "lobo")
	return false


## Un camión que frena frente a la estación. Al pasar, dos bocinazos y alguien grita el nombre de Nico.
func _conocido_pasa(dt: float):
	_camion += dt
	var camion: AudioStreamPlayer3D = j.sonido._truck
	if not camion.playing or _camion > 45.0:
		_camion = -1.0
		return
	var x := camion.global_position.x
	if x < j.nico.position.x - 10.0:
		return
	_camion = -1.0
	var donde := camion.global_position
	j.sonido.play_fx("bocina", donde)
	_luego_hacer(.5, func(): j.sonido.play_fx("bocina", donde + Vector3.RIGHT * 4.0))
	_percibir("conocido", donde)
	j.hud.aviso(Copy.t("noche.conocido_grito"), 6.0)
	_luego_hacer(6.5, func(): _pensar(Copy.t("noche.conocido_piensa"), 7.0))


## Nico se frena después de caminar un rato por el playón: el paso que sobra llega un instante después.
func _pisadas(dt: float):
	if j.nico.velocidad_bici > 0.0 or not _en_playon():
		_caminando = 0.0
		_parado = -1.0
		return
	var rapido: float = Vector2(j.nico.velocity.x, j.nico.velocity.z).length()
	if rapido > 1.0:
		_caminando += dt
		_parado = -1.0
	elif rapido < .3:
		if _caminando >= 3.0:
			_parado = 0.0
		elif _parado >= 0.0:
			_parado += dt
		_caminando = 0.0


## A las 03:12, mientras Beto llega: el campo, los animales y los truenos se callan antes del golpe.
func _silencio_central(d):
	if _central or not d.aviso_pendiente or d.segundos < 6.0:
		return
	_central = true
	j.sonido.campo.silencio(15.0, "")
	j.clima.silencio(8.0)
	if j.get("animales"):
		j.animales.callar(16.0)
	j.historia.medir("espontaneo:silencio_central:beto")


## Lo que hace el jugador después: si se da vuelta hacia donde sonó.
func _percibir(id: String, donde: Vector3):
	_cerrar_percepcion()
	_fuente_id = id
	_fuente = donde
	_fuente_t = 0.0
	if _mira_hacia(donde, .8):
		_anotar_percepcion("de_frente")


func _seguir_percepcion(dt: float):
	if _fuente_id == "":
		return
	_fuente_t += dt
	if _mira_hacia(_fuente, .8):
		_anotar_percepcion("giro")
	elif _fuente_t >= VENTANA:
		_anotar_percepcion("quieto")


func _anotar_percepcion(como: String):
	if _fuente_id == "":
		return
	j.historia.medir("percibe:%s:%s" % [_fuente_id, como])
	_datos()["percibe_" + _fuente_id] = como
	_fuente_id = ""


func _cerrar_percepcion():
	if _fuente_id != "":
		_anotar_percepcion("quieto")


## La llamada muda la atiende pasado.gd. Acá sólo se anota si la atendió o se perdió.
func _muda_atendida(d):
	var estado := str(d.datos.get("pasado_muda", ""))
	if estado != "" and not _datos().has("percibe_muda"):
		_datos().percibe_muda = estado
		j.historia.medir("percibe:muda:" + estado)


## Apuntes personales de la libreta: [hora, texto]. La llamada muda la anota pasado.gd.
func notas() -> Array:
	var r := []
	var hechos: Dictionary = _datos().get("hechos", {})
	for id in hechos:
		var texto := _nota(id)
		if texto != "":
			r.append([str(hechos[id]), texto])
	return r


func _nota(id: String) -> String:
	match id:
		"aullido":
			return Copy.t("noche.nota_aullido")
		"aullido_dos":
			return Copy.t("noche.nota_aullido_dos")
		"pisada":
			return Copy.t("noche.nota_pisada")
		"pucho":
			return Copy.t("noche.nota_pucho")
		"vacas":
			return Copy.t("noche.nota_vacas")
		"conocido":
			return Copy.t("noche.nota_conocido")
		"silbido":
			return Copy.t("noche.nota_silbido")
	return ""
