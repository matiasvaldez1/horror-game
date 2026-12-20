extends RefCounted
## Lo que cuelga y lo que trepa en el monte del fondo (fondo_monte.gd), para que el sendero quede encerrado:
##   Barba de viejo  la Tillandsia gris verdosa de los talas y los molles serranos: mechones de 30 cm a
##                   1,5 m que cuelgan de abajo de cada copa (de la cáscara real del bulto, no de un punto
##                   inventado). Se mueven apenas con el viento del material de lo plantado.
##   Enredaderas     zarzaparrilla, tasi y pasionaria (alguna en flor) trepando los troncos, y cortinas de
##                   enredadera colgadas de copa a copa que cierran los huecos del borde del monte.
##   Ramas secas     ramas muertas que salen de la horqueta y caen hacia los costados del camino.
##   Troncos         alguno caído, o inclinado y apoyado en el tronco de otro, a los costados.
## Se cuelga de lo que fondo_monte ya armó: lee sus mallas sólidas antes de que se cierren (la corteza da
## el eje de cada tronco; la cara de abajo de cada copa, de dónde cuelga la barba) y suma ahí, en las mismas
## mallas y las mismas celdas de cartas, con el mismo material: ninguna llamada de dibujo ni sombreador más.
## Es sólo dibujo. Sobre lo que se camina (Fondo.en_fondo), lo que fondo deja libre y los pasillos nada
## baja de ALTO_LIBRE; lo sólido que baja más (las cortinas, los troncos) queda del otro lado del borde.
## Lo cuelga fondo_monte.vestir(), así que con `-- --sin-relieve` no existe.
const Fondo = preload("res://fondo.gd")
const Plantas = preload("res://relieve_plantas.gd")

const BARBA := ["#a4ad96", "#98a28b", "#acb39f", "#8f9985"]
const ZARZA := ["#3c682d", "#45712f", "#355e29"]
const TASI := ["#5b8b3f", "#659341"]
const PASIONARIA := ["#4b7b34", "#568638"]
const TALLO := "#4c4434"
const SECA := "#7a6f62"
const MUERTO := "#5c5248"
## Nada baja de acá sobre lo que se camina.
const ALTO_LIBRE := 2.2
## Hasta cuántos metros de lo caminable se cuelga algo (más lejos es silueta: fondo_monte.LEJOS).
const LEJOS := 6.0

var m
var f
var azar := RandomNumberGenerator.new()
## Lo más bajo de cada pieza, [q, abajo] (para la prueba).
var piezas: Array = []
## La corteza por metro cuadrado (para el eje de cada tronco) y la cara de abajo de las copas.
var _corteza := {}
var _bajos := {}


## Cuelga todo de lo que armó el monte `monte`, con los árboles que le pasó fondo._monte().
func colgar(monte, arboles: Array) -> void:
	m = monte
	f = monte.f
	azar.seed = 181106
	m.set_meta("colgantes", self)
	_leer()
	var ejes: Array = []
	for a in arboles:
		var pie: Vector3 = a[0]
		ejes.append(_eje(Vector3(pie.x, 0, pie.z)))
	_barba()
	for i in arboles.size():
		var pie: Vector3 = arboles[i][0]
		pie.y = 0.0
		var eje: Array = ejes[i]
		if eje.size() < 2 or m._a_lo_caminable(pie) > LEJOS:
			continue
		if azar.randf() < (.6 if Fondo.al_sendero(pie) < 10.0 else .35):
			_trepa(eje)
		if Fondo.al_sendero(pie) < 9.0 and azar.randf() < .65:
			_rama_seca(eje)
		if not Fondo.en_fondo(pie) and azar.randf() < .22:
			_tronco(eje)
	_cortinas(arboles)


# --- Lo que ya está ---


## Recorre las mallas sólidas del monte: la corteza baja (con su color, que no es verde) y los puntos de
## abajo de cada copa (verdes, con la normal para abajo).
func _leer() -> void:
	for clave in m._solidos:
		var ma = m._solidos[clave]
		var vs: PackedVector3Array = ma.v
		var ns: PackedVector3Array = ma.n
		var cs: PackedColorArray = ma.c
		for i in vs.size():
			var c := cs[i]
			var p := vs[i]
			if c.g > c.r * 1.22:
				if ns[i].y < -.6 and p.y > 2.4:
					_bajos[Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0))] = p
			elif c.g < c.r * 1.18 and p.y < 3.6 and (p.y > .5 or (p.y > -.15 and p.y < -.05)):
				var celda := Vector2i(floori(p.x), floori(p.z))
				if not _corteza.has(celda):
					_corteza[celda] = []
				_corteza[celda].append(p)


## El eje del tronco que nace en `pie`: [centro, radio] de abajo para arriba, leído de los anillos de su
## corteza. Sigue sólo lo que continúa al anillo anterior (no se va por una rama ni a la mata de al lado).
func _eje(pie: Vector3) -> Array:
	var cerca: Array = []
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for p: Vector3 in _corteza.get(Vector2i(floori(pie.x) + dx, floori(pie.z) + dz), []):
				if Vector2(p.x - pie.x, p.z - pie.z).length() < 1.1:
					cerca.append(p)
	# Los anillos: lo que queda junto en altura (un anillo ladeado no se parte en dos).
	cerca.sort_custom(func(a: Vector3, b: Vector3): return a.y < b.y)
	var tramos: Array = []
	for p: Vector3 in cerca:
		if tramos.is_empty() or p.y - tramos[-1][-1].y > .12:
			tramos.append([])
		tramos[-1].append(p)
	var eje: Array = []
	var va := Vector3(pie.x, -.1, pie.z)
	for tramo: Array in tramos:
		var juntos: Array = []
		for p: Vector3 in tramo:
			if Vector2(p.x - va.x, p.z - va.z).length() < .5 + .35 * maxf(p.y - va.y, 0.0):
				juntos.append(p)
		if juntos.size() < 3:
			continue
		var c := Vector3.ZERO
		for p: Vector3 in juntos:
			c += p
		c /= juntos.size()
		var radio := 0.0
		for p: Vector3 in juntos:
			radio += Vector2(p.x - c.x, p.z - c.z).length()
		radio /= juntos.size()
		if radio > .6 or (not eje.is_empty() and c.y - eje[-1][0].y < .3):
			continue
		eje.append([c, radio])
		va = c
	return eje


## El centro y el radio del tronco a la altura `y` (entre dos anillos).
static func _en_eje(eje: Array, y: float) -> Array:
	for i in eje.size() - 1:
		var a: Array = eje[i]
		var b: Array = eje[i + 1]
		if y <= b[0].y or i == eje.size() - 2:
			var t := clampf((y - a[0].y) / maxf(b[0].y - a[0].y, .01), 0.0, 1.0)
			return [a[0].lerp(b[0], t), lerpf(a[1], b[1], t)]
	return eje[0]


## Lo más bajo que puede llegar algo en `q`: sobre lo que se camina, lo que fondo deja libre y los
## pasillos, ALTO_LIBRE; del otro lado del borde, `afuera`.
func _piso(q: Vector2, afuera := 0.0) -> float:
	if Fondo.en_fondo(Vector3(q.x, 0, q.y)) or f._despejado(q, true) or f._en_pasillo(q):
		return ALTO_LIBRE
	return afuera


## Todos los puntos (y lo del medio) quedan por arriba de su piso.
func _cabe(puntos: Array, afuera := 0.0) -> bool:
	for i in puntos.size():
		var p: Vector3 = puntos[i]
		if p.y < _piso(Vector2(p.x, p.z), afuera):
			return false
		if i > 0:
			var medio: Vector3 = (p + puntos[i - 1]) * .5
			if medio.y < _piso(Vector2(medio.x, medio.z), afuera):
				return false
	return true


func _anotar(puntos: Array) -> void:
	for p: Vector3 in puntos:
		piezas.append([Vector2(p.x, p.z), p.y])


## La malla sólida del monte para lo que va en `p`, quieta.
func _malla(p: Vector3, flex := 0.0):
	var ma = m._malla_de(m._solidos, m._zona(p))
	ma.pie_y = 0.0
	ma.alto = 4.0
	ma.flex = flex
	ma.fase = azar.randf() * TAU
	return ma


# --- La barba de viejo ---


## De abajo de las copas: más cerca del sendero, más.
func _barba() -> void:
	for p: Vector3 in _bajos.values():
		var q := Vector2(p.x, p.z)
		if m._a_lo_caminable(p) > LEJOS:
			continue
		var cerca := clampf((Fondo.al_sendero(p) - 3.0) / 12.0, 0.0, 1.0)
		if azar.randf() > lerpf(.75, .16, cerca):
			continue
		for k in azar.randi_range(1, 3 if cerca < .5 else 2):
			var arriba := p + Vector3(azar.randf_range(-.15, .15), .08, azar.randf_range(-.15, .15))
			var sobre := _piso(q, 1.0) == ALTO_LIBRE
			_mechon(arriba, lerpf(.3, .9 if sobre else 1.5, pow(azar.randf(), 1.6)), 1.0)


## Un mechón que cuelga de `arriba`, de `largo` metros (lo acorta el piso; si queda en nada, no va): dos
## cartas de hebras cruzadas, finas.
func _mechon(arriba: Vector3, largo: float, afuera: float) -> void:
	var q := Vector2(arriba.x, arriba.z)
	largo = minf(largo, arriba.y - _piso(q, afuera))
	if largo < .3:
		return
	var ancho := lerpf(.16, .3, largo / 1.5) * azar.randf_range(.85, 1.1)
	var giro := azar.randf() * TAU
	var color: Color = m._tono(BARBA, .08)
	var resto := azar.randf_range(.05, .95)
	for k in 2:
		var base := Basis(Vector3.UP, giro + k * PI * .5 + azar.randf_range(-.2, .2))
		var tam := Vector2(ancho * (1.0 if k == 0 else .8), largo * (1.0 if k == 0 else azar.randf_range(.7, .95)))
		m._carta(Plantas.SAUCE, Plantas.BLANCA, arriba - Vector3.UP * tam.y * .5, tam, base, color, .35, false, resto)
	_anotar([arriba - Vector3.UP * largo])
	m._anotar("barba de viejo")


# --- Las enredaderas ---


## Una enredadera que sube en espiral por el tronco hasta la horqueta, con sus hojas y alguna flor.
func _trepa(eje: Array) -> void:
	var cual := azar.randi_range(0, 2)
	var hojas: Array = [ZARZA, TASI, PASIONARIA][cual]
	var flor: int = [-1, Plantas.BLANCA, Plantas.LILA][cual]
	var tope := minf(eje[-1][0].y, 3.3)
	if tope < 1.0:
		return
	var ma = _malla(eje[0][0])
	var giro := azar.randf() * TAU
	var vuelta := azar.randf_range(1.0, 1.5) * (1.0 if azar.randf() < .5 else -1.0)
	var puntos: Array = []
	var y := -.05
	while y <= tope:
		var e := _en_eje(eje, y)
		var a := giro + TAU * y / vuelta
		var c: Vector3 = e[0]
		puntos.append(Vector3(c.x, y, c.z) + Vector3(cos(a), 0, sin(a)) * (e[1] + .03))
		y += .2
	if puntos.size() < 3:
		return
	m._rama(ma, puntos, .02, .011, m._lineal(TALLO), 3)
	var cada := 2 if cual == 0 else 3
	for i in range(1, puntos.size(), cada):
		var p: Vector3 = puntos[i]
		var e := _en_eje(eje, p.y)
		var afuera: Vector3 = (p - Vector3(e[0].x, p.y, e[0].z)).normalized()
		var lado := azar.randf_range(.26, .4)
		var resto := azar.randf_range(0.0, .8)
		var base: Basis = m._giro_hacia(afuera + Vector3.UP * .2, .7)
		m._carta(
			Plantas.FRONDA,
			Plantas.BLANCA,
			p + afuera * .08,
			Vector2(lado, lado),
			base,
			m._tono(hojas, .1),
			.2,
			false,
			resto
		)
		if flor >= 0 and azar.randf() < .3:
			var b: Basis = m._giro_hacia(afuera, .5)
			var verde: Color = m._tono(hojas, .1)
			m._carta(Plantas.FLORES, flor, p + afuera * .12, Vector2(.26, .26), b, verde, .2, false, resto)
	m._anotar(["zarzaparrilla", "tasi", "pasionaria"][cual])


## Cortinas de enredadera colgadas de copa a copa: cierran los huecos entre árboles del borde. Del lado de
## lo que se camina quedan arriba (ALTO_LIBRE); del otro lado del borde bajan hasta el pasto.
func _cortinas(arboles: Array) -> void:
	# La cara de abajo de cada copa, por árbol.
	var por_celda := {}
	for i in arboles.size():
		var celda := Vector2i(floori(arboles[i][0].x / 3.0), floori(arboles[i][0].z / 3.0))
		if not por_celda.has(celda):
			por_celda[celda] = []
		por_celda[celda].append(i)
	var de := {}
	for p: Vector3 in _bajos.values():
		if p.y < 2.6:
			continue
		var mejor := -1
		var cerca := 3.0
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for i: int in por_celda.get(Vector2i(floori(p.x / 3.0) + dx, floori(p.z / 3.0) + dz), []):
					var d := Vector2(p.x - arboles[i][0].x, p.z - arboles[i][0].z).length()
					if d < cerca:
						cerca = d
						mejor = i
		if mejor >= 0:
			if not de.has(mejor):
				de[mejor] = []
			de[mejor].append(p)
	var hechas := 0
	var cuales := de.keys()
	for x in cuales.size():
		for y in range(x + 1, cuales.size()):
			var a: Vector3 = arboles[cuales[x]][0]
			var b: Vector3 = arboles[cuales[y]][0]
			var lejos := Vector2(a.x - b.x, a.z - b.z).length()
			if lejos < 2.5 or lejos > 6.0:
				continue
			var medio := (a + b) * .5
			if m._a_lo_caminable(medio) > LEJOS or Fondo.al_sendero(medio) > 14.0 or azar.randf() > .55:
				continue
			if _cortina(_mas_cerca(de[cuales[x]], b), _mas_cerca(de[cuales[y]], a)):
				hechas += 1
			if hechas >= 140:
				return


static func _mas_cerca(lista: Array, hacia: Vector3) -> Vector3:
	var mejor: Vector3 = lista[0]
	for p: Vector3 in lista:
		if Vector2(p.x - hacia.x, p.z - hacia.z).length() < Vector2(mejor.x - hacia.x, mejor.z - hacia.z).length():
			mejor = p
	return mejor


## Un tallo que cuelga de `a` a `b` como una guirnalda y lo que cae de él.
func _cortina(a: Vector3, b: Vector3) -> bool:
	a += Vector3.UP * .1
	b += Vector3.UP * .1
	var panza := azar.randf_range(.4, 1.1)
	var n := maxi(ceili(a.distance_to(b) / .35), 4)
	var puntos: Array = []
	for k in n + 1:
		var t := float(k) / n
		puntos.append(a.lerp(b, t) - Vector3.UP * panza * 4.0 * t * (1.0 - t))
	if not _cabe(puntos):
		return false
	var hojas: Array = ZARZA if azar.randf() < .6 else TASI
	m._rama(_malla(a), puntos, .018, .014, m._lineal(TALLO), 3)
	var rumbo := (b - a) * Vector3(1, 0, 1)
	var giro := atan2(-rumbo.z, rumbo.x)
	var abajo: Array = []
	for k in range(1, n):
		var p: Vector3 = puntos[k]
		var largo := minf(azar.randf_range(.35, 1.1), p.y - _piso(Vector2(p.x, p.z)) - .02)
		if largo < .25:
			continue
		var tam := Vector2(azar.randf_range(.4, .58), largo)
		var base := Basis(Vector3.UP, giro + azar.randf_range(-.25, .25))
		var resto := azar.randf_range(0.0, .9)
		var dibujo := Plantas.FRONDA if k % 2 == 0 else Plantas.SAUCE
		m._carta(dibujo, Plantas.BLANCA, p - Vector3.UP * largo * .45, tam, base, m._tono(hojas, .12), .3, false, resto)
		if k % 3 == 1:
			var cruzada := Basis(Vector3.UP, giro + PI * .5 + azar.randf_range(-.3, .3))
			var corta := Vector2(tam.x * .8, largo * .7)
			m._carta(
				Plantas.FRONDA,
				Plantas.BLANCA,
				p - Vector3.UP * corta.y * .45,
				corta,
				cruzada,
				m._tono(hojas, .12),
				.3,
				false,
				resto
			)
		abajo.append(p - Vector3.UP * largo)
	_anotar(puntos + abajo)
	m._anotar("cortina")
	return true


# --- Lo seco ---


## Una rama muerta que sale de la horqueta hacia el camino y se dobla para abajo, con alguna ramita y, a
## veces, barba de viejo.
func _rama_seca(eje: Array) -> void:
	var nace: Vector3 = eje[-1][0]
	if nace.y < 1.4:
		return
	var q := Vector2(nace.x, nace.z)
	var al := q
	var mejor := INF
	for i in Fondo.SENDERO.size() - 1:
		var s := Geometry2D.get_closest_point_to_segment(
			q, Vector2(Fondo.SENDERO[i].x, Fondo.SENDERO[i].z), Vector2(Fondo.SENDERO[i + 1].x, Fondo.SENDERO[i + 1].z)
		)
		if q.distance_to(s) < mejor:
			mejor = q.distance_to(s)
			al = s
	var hacia := (al - q).normalized().rotated(azar.randf_range(-.7, .7))
	var d := Vector3(hacia.x, 0, hacia.y)
	var largo := azar.randf_range(1.4, 2.8)
	for intento in 3:
		var sube := .25 + intento * .4
		var puntos: Array = [
			nace,
			nace + d * largo * .35 + Vector3.UP * sube,
			nace + d * largo * .7 + Vector3.UP * (sube * .6),
			nace + d * largo + Vector3.UP * (sube * .3 - azar.randf_range(.3, .7)),
		]
		if not _cabe(puntos.slice(1)):
			continue
		var ma = _malla(nace)
		var color: Color = m._lineal(SECA, azar.randf_range(.85, 1.1))
		m._rama(ma, puntos, .05, .015, color, 4)
		var ramitas: Array = []
		for k in 2:
			var desde: Vector3 = puntos[1 + k]
			var a := atan2(d.z, d.x) + azar.randf_range(.6, 1.2) * (1.0 if k == 0 else -1.0)
			var punta := desde + Vector3(cos(a), azar.randf_range(-.25, .15), sin(a)) * azar.randf_range(.4, .75)
			if _cabe([punta]):
				m._rama(ma, [desde, punta], .022, .008, color, 3)
				ramitas.append(punta)
		_anotar(puntos.slice(1) + ramitas)
		if azar.randf() < .55:
			for k in azar.randi_range(1, 3):
				var p: Vector3 = puntos[1].lerp(puntos[3], azar.randf())
				_mechon(p, lerpf(.3, .8, azar.randf()), 0.0)
		m._anotar("rama seca")
		return


## Del otro lado del borde: un tronco muerto apoyado en este (o, si no hay dónde, caído al lado).
func _tronco(eje: Array) -> void:
	var apoyo := _en_eje(eje, minf(eje[-1][0].y, azar.randf_range(1.6, 2.6)))
	var r: Vector3 = apoyo[0]
	var color: Color = m._lineal(MUERTO, azar.randf_range(.85, 1.05))
	for intento in 6:
		var a := azar.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var tope: Vector3 = r - d * (apoyo[1] + .12)
		var pie := Vector3(tope.x, 0, tope.z) + d * azar.randf_range(1.8, 3.2) * -1.0
		var puntos: Array = [pie, pie.lerp(tope, .5) + Vector3.UP * .05, tope + Vector3.UP * .08]
		if not _cabe(puntos):
			continue
		m._rama(_malla(pie), [pie - Vector3.UP * .08] + puntos.slice(1), .17, .1, color, 6)
		var nudo: Vector3 = pie.lerp(tope, .6)
		var b := a + azar.randf_range(.8, 1.4)
		var brote := nudo + Vector3(cos(b), .5, sin(b)) * .55
		if _cabe([brote]):
			m._rama(_malla(pie), [nudo, brote], .05, .03, color, 4)
		_anotar(puntos)
		m._anotar("tronco apoyado")
		return
	# Caído: echado al pie, con la punta para afuera.
	for intento in 6:
		var a := azar.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var desde := Vector3(r.x, .14, r.z) + d * azar.randf_range(.8, 1.4)
		var hasta := desde + d.rotated(Vector3.UP, azar.randf_range(-.4, .4)) * azar.randf_range(2.8, 4.6)
		hasta.y = .1
		if not _cabe([desde, hasta]):
			continue
		m._rama(_malla(desde), [desde, desde.lerp(hasta, .5) + Vector3.UP * .03, hasta], .16, .09, color, 6)
		_anotar([desde, hasta])
		m._anotar("tronco caído")
		return
