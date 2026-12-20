extends "res://relieve_plantas.gd"
## El techo del monte sobre el camino del fondo: ramas largas que salen de los troncos que bordean el
## sendero, la huella vieja y la bajada al tajamar, se arquean por encima y se cruzan con las de enfrente.
## Mirando para arriba desde el camino se ve poco cielo (CIERRE): un túnel de alturas desparejas, con ramas
## que bajan un poco hacia los costados, tramos más abiertos y huecos chicos por donde entra la luz.
## Sobre el claro y el tajamar el cielo queda abierto, y en la boca el techo recién empieza a cerrarse.
##   Las ramas  salen de los troncos que frenan (fondo.troncos_solidos) a la altura de la horqueta; donde
##              no hay tronco a mano, nacen de adentro de las copas de al lado, ya altas.
##   El follaje bultos chatos (lo sólido, que cierra) con cartas del atlas de lo plantado en el borde.
## Es sólo dibujo, con el material de lo plantado (ya en las muestras de carga): sin colisión, sin capa 64
## y sin sombra, así que la persecución, la linterna y la vista de Julián no cambian, y el piso del camino
## se sigue alumbrando como antes. Nada baja de PISO sobre lo que se camina.
## Lo arma fondo.gd con techar(); el perfil lo ralea con calidad(), como al monte. Con `-- --sin-techo` (o
## TN_SIN_TECHO=1) el camino queda como en la 4.1.2.
const Fondo = preload("res://fondo.gd")

## Los caminos que se techan: [puntos, desde qué metro cierra, hasta qué metro cierra].
const CAMINOS := [["sendero", 0.0, INF], ["huella", 0.0, 6.4]]
## Las especies que se cruzan por arriba (lo repetido pesa más). Sin espinillo ni algarrobo: en flor, desde abajo,
## eran un cielo de puntitos claros.
const RAMAJE := ["tala", "molle", "tala", "chanar", "tala", "molle"]
## Metros de camino entre una rama y la siguiente (alternan de lado).
const PASO := 1.2
## Lo más bajo que llega una hoja sobre lo que se camina.
const PISO := 2.75
## La cumbre del arco sobre el medio del camino, de menor a mayor.
const CUMBRE := Vector2(4.0, 5.6)
## Lo que se busca cerrar mirando para arriba desde el camino (la prueba lo mide con cierre()).
const CIERRE := Vector2(.7, .9)
## La parte de los bultos que caen justo encima del camino que no se pone: los huecos.
const HUECOS := .4
## Las ramas y el follaje dejan de dibujarse a estos metros.
const ALCANCE := 58.0

var f
## Cada bulto de follaje: [centro, radios]. Para medir cuánto cielo tapa.
var bultos: Array = []
var ramas := 0
var _usos := {}


static func techar(fondo) -> Node3D:
	if "--sin-techo" in OS.get_cmdline_user_args() or OS.has_environment("TN_SIN_TECHO"):
		return null
	var t = load("res://fondo_techo.gd").new()
	fondo.raiz.add_child(t)
	t.armar(fondo)
	return t


func armar(fondo) -> void:
	f = fondo
	j = fondo.j
	af = j.afueras
	r = af.relieve
	name = "techo"
	azar.seed = 151108
	_ruido.seed = 151108
	_ruido.frequency = .09
	material = r.plantas.material
	set_process(false)
	for fila in CAMINOS:
		var puntos: Array = Fondo.SENDERO if fila[0] == "sendero" else Fondo.HUELLA_VIEJA
		_techar(puntos, fila[1], fila[2], fila[0] == "huella")
	_cerrar()
	for n in solidas:
		n.visibility_range_end = ALCANCE + 8.0
	for n in mallas:
		n.visibility_range_end = ALCANCE


func _zona(p: Vector3) -> String:
	return "techo_%d_%d" % [floori(p.x / 32.0), floori((p.z - 10.0) / 32.0)]


## Cuánto cierra el techo en `q` (de 0 a 1): nada en la boca, el claro y el tajamar, y se abre de a poco
## al acercarse a cada uno.
func _cierra(q: Vector2) -> float:
	var w := smoothstep(13.0, 17.5, q.y)
	if f._en_claro(q, 2.2):
		return 0.0
	var tajamar := Fondo.ABRA_TAJAMAR.grow(1.0)
	if tajamar.has_point(q):
		return 0.0
	var c := Vector2(clampf(q.x, tajamar.position.x, tajamar.end.x), clampf(q.y, tajamar.position.y, tajamar.end.y))
	w *= smoothstep(1.0, 6.5, q.distance_to(c))
	w *= smoothstep(4.5, 10.0, q.distance_to(Vector2(-42.5, 53.5)))
	return w


func _techar(puntos: Array, desde: float, hasta: float, huella: bool) -> void:
	var largos: Array[float] = [0.0]
	for i in puntos.size() - 1:
		largos.append(largos[-1] + Vector3(puntos[i]).distance_to(puntos[i + 1]))
	var lado := 1.0 if azar.randf() < .5 else -1.0
	var s := desde + azar.randf_range(0, PASO)
	while s < minf(hasta, largos[-1]):
		var i := 0
		while i < puntos.size() - 2 and s > largos[i + 1]:
			i += 1
		var a: Vector3 = puntos[i]
		var b: Vector3 = puntos[i + 1]
		var p := a.lerp(b, (s - largos[i]) / (largos[i + 1] - largos[i]))
		var rumbo := Vector2(b.x - a.x, b.z - a.z).normalized()
		var cierra := _cierra(Vector2(p.x, p.z))
		if huella:
			cierra *= 1.0 - smoothstep(hasta - 2.0, hasta, s)
		# Tramos más abiertos: el ruido a lo largo del camino.
		var abierto := smoothstep(.05, .45, _ruido.get_noise_1d(s * 1.0 + (60.0 if huella else 0.0)))
		if azar.randf() < cierra * lerpf(1.0, .7, abierto):
			_arco(p, rumbo, lado, cierra * lerpf(1.0, .75, abierto), huella)
		lado = -lado
		s += PASO * azar.randf_range(.8, 1.2)


## Una rama del costado `lado` que cruza el camino en `p` (con rumbo `rumbo`).
func _arco(p: Vector3, rumbo: Vector2, lado: float, cierra: float, huella: bool) -> void:
	var t3 := Vector3(rumbo.x, 0, rumbo.y)
	var normal := Vector3(-rumbo.y, 0, rumbo.x)
	var libre: float = Fondo.LIBRE_HUELLA if huella else Fondo.LIBRE_SENDERO
	var base := _tronco_cerca(p, t3, normal * lado, libre)
	var nace: Vector3
	var de_tronco := base != Vector3.INF
	if de_tronco:
		nace = base - normal * lado * .12 + Vector3.UP * azar.randf_range(2.9, 3.7)
	else:
		# Sin tronco a mano: la rama sale de adentro de las copas del costado, ya alta.
		nace = p + normal * lado * azar.randf_range(5.0, 6.8) + t3 * azar.randf_range(-1.5, 1.5)
		nace.y = azar.randf_range(4.4, 5.2)
	var cumbre := lerpf(CUMBRE.x, CUMBRE.y, (_ruido.get_noise_2d(p.x * 2.0, p.z * 2.0) + 1.0) * .5)
	cumbre += azar.randf_range(-.3, .3)
	var cruza := azar.randf_range(2.0, 4.2)
	var punta := p - normal * lado * cruza + t3 * azar.randf_range(-1.2, 1.2)
	punta.y = maxf(cumbre - azar.randf_range(.4, 1.1), PISO + 1.0)
	var arriba := p + t3 * azar.randf_range(-.6, .6) - normal * lado * azar.randf_range(0, .8)
	arriba.y = cumbre + .55
	var especie: String = RAMAJE[azar.randi_range(0, RAMAJE.size() - 1)]
	var esp: Dictionary = ESPECIES[especie]
	var m := _malla_de(_solidos, _zona(p))
	m.pie_y = 0.0
	m.alto = 6.5
	m.fase = azar.randf() * TAU
	m.flex = .22
	var corteza := _lineal(esp.tronco, .55 if especie == "chanar" else .85)
	var tramo: Array = []
	for k in 6:
		var u := k / 5.0
		tramo.append(_bezier(nace, arriba, punta, u) + _al_azar() * .12 * sin(u * PI))
	_rama(m, tramo, .11 if de_tronco else .07, .025, corteza, 5)
	ramas += 1
	_usos[base] = _usos.get(base, 0) + 1
	# El follaje: a lo largo de toda la rama (cerca del tronco tapa el cielo de los costados, el que se ve
	# mirando hacia adelante), y en dos gajos que la abren a lo largo del camino.
	var u := azar.randf_range(.1, .2)
	while u <= 1.0:
		if azar.randf() < lerpf(.7, 1.0, cierra):
			_bulto(esp, _bezier(nace, arriba, punta, u), lerpf(.85, 1.15, u), p)
		u += azar.randf_range(.17, .24)
	for k in 2:
		var desde := _bezier(nace, arriba, punta, azar.randf_range(.55, .8))
		var hacia := desde + t3 * (1.0 if k == 0 else -1.0) * azar.randf_range(1.4, 2.4)
		hacia += normal * azar.randf_range(-.8, .8)
		hacia.y = maxf(desde.y + azar.randf_range(-.5, .35), PISO + .9)
		_rama(m, [desde, desde.lerp(hacia, .5) + Vector3.UP * .2, hacia], .045, .018, corteza, 4)
		if azar.randf() < lerpf(.6, 1.0, cierra):
			_bulto(esp, hacia, azar.randf_range(.8, 1.05), p)
		if azar.randf() < lerpf(.4, .85, cierra):
			_bulto(esp, desde.lerp(hacia, .5) + Vector3.UP * .15, .75, p)


func _bezier(a: Vector3, b: Vector3, c: Vector3, u: float) -> Vector3:
	return a.lerp(b, u).lerp(b.lerp(c, u), u)


## El tronco que frena más a mano del costado `hacia`, entre el borde de lo libre y unos metros monte
## adentro, y no muy corrido a lo largo del camino. INF si no hay.
func _tronco_cerca(p: Vector3, rumbo: Vector3, hacia: Vector3, libre: float) -> Vector3:
	var mejor := Vector3.INF
	var menos := INF
	for q: Vector2 in f.troncos_solidos:
		var d := Vector3(q.x - p.x, 0, q.y - p.z)
		var afuera := d.dot(hacia)
		var a_lo_largo := absf(d.dot(rumbo))
		var t := Vector3(q.x, 0, q.y)
		if afuera < libre - .2 or afuera > 7.5 or a_lo_largo > 2.6 or _usos.get(t, 0) >= 2:
			continue
		var costo := a_lo_largo + afuera * .35
		if costo < menos:
			menos = costo
			mejor = t
	return mejor


## Un bulto del follaje en `c`: chato, más ancho que alto, con las cartas en el borde. Nunca baja de PISO.
func _bulto(esp: Dictionary, c: Vector3, tam: float, camino: Vector3) -> void:
	var q := Vector2(c.x, c.z)
	if f._en_claro(q, 1.6) or Fondo.ABRA_TAJAMAR.grow(.5).has_point(q):
		return
	var radios := Vector3(azar.randf_range(.85, 1.25), azar.randf_range(.36, .52), azar.randf_range(.85, 1.25)) * tam
	var hoja := Vector2(.72, 1.15)
	# Sobre lo que se camina, cuanto más al borde más puede bajar; en el medio queda alto.
	var al_medio := Vector2(camino.x, camino.z).distance_to(q)
	# Justo encima del camino queda algún hueco: por ahí se filtra la luz (y de noche, el cielo).
	if al_medio < 1.4 and azar.randf() < HUECOS:
		return
	var piso := PISO + (.35 if al_medio < 1.6 else 0.0)
	c.y = maxf(c.y, piso + radios.y * 1.06 + hoja.y * .62)
	var m := _malla_de(_solidos, _zona(c))
	# El bulto queda adentro de las cartas: desde abajo no se le ven las caras.
	_bola(m, c, radios * .8, _tono(esp.hojas, .08) * .74, 6, 3, .2)
	_hojas(esp, c, radios, c + Vector3(0, .5, 0), 15, hoja, {"flex": .6, "flor": CREMA})
	bultos.append([c, radios])


# --- El perfil y la prueba ---


## La densidad de lo chico (la del pasto del perfil) y el alcance, de 0 a 1, como en fondo_monte.gd.
func calidad(densidad_pasto: float, alcance: float) -> void:
	densidad(densidad_pasto)
	for n in mallas:
		n.visibility_range_end = ALCANCE * alcance
	for n in solidas:
		n.visibility_range_end = (ALCANCE + 8.0) * alcance


## La parte del cielo que tapa el follaje mirando para arriba desde el camino techado (de la boca al
## último tramo antes del tajamar, y la huella hasta el tala): puntos cada medio metro, a lo ancho de lo
## que se camina, contra la planta de cada bulto. Es un piso: las cartas del borde tapan algo más.
func cierre() -> float:
	var tapados := 0
	var todos := 0
	for fila in CAMINOS:
		var puntos: Array = Fondo.SENDERO if fila[0] == "sendero" else Fondo.HUELLA_VIEJA
		var largo := 0.0
		for i in puntos.size() - 1:
			var a: Vector3 = puntos[i]
			var b: Vector3 = puntos[i + 1]
			var tramo := a.distance_to(b)
			var rumbo := Vector2(b.x - a.x, b.z - a.z).normalized()
			var n := ceili(tramo / .5)
			for k in n:
				largo += tramo / n
				if largo > fila[2] - 2.0:
					break
				var p := a.lerp(b, float(k) / n)
				for lado: float in [-1.2, -.4, .4, 1.2]:
					var q := Vector2(p.x, p.z) + rumbo.orthogonal() * lado
					if _cierra(q) < .99:
						continue
					todos += 1
					for bulto in bultos:
						var c: Vector3 = bulto[0]
						var rr: Vector3 = bulto[1]
						if Vector2((q.x - c.x) / rr.x, (q.y - c.z) / rr.z).length_squared() < .64:
							tapados += 1
							break
	return float(tapados) / maxf(todos, 1.0)


func cuenta_techo() -> Dictionary:
	var c := cuenta()
	c["ramas"] = ramas
	c["bultos"] = bultos.size()
	c["cierre"] = snappedf(cierre(), .01)
	return c
