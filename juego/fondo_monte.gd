extends "res://relieve_plantas.gd"
## El monte del fondo (fondo.gd) vestido con lo plantado del relieve: el mismo material, el mismo atlas,
## los mismos armadores por especie. Dónde va cada árbol lo sigue diciendo fondo._monte() (y con él los
## troncos que frenan); acá está qué es cada uno y lo que crece entre ellos. Es sólo dibujo: no suma
## colisión ni capa 64, así que la persecución, la linterna y la vista de Julián no cambian.
##   Dosel       talas, molles, algarrobos, espinillos y chañares, de alturas distintas. Talas y algarrobos
##               abren la copa en paraguas, con ramas largas casi horizontales, y los molles son anchos: las
##               copas se tocan con las de los vecinos y tapan casi todo el cielo. Detrás del borde de lo
##               que se camina, una segunda y una tercera fila (sólo dibujo) cierran el horizonte. Sobre lo
##               que se camina ninguna copa baja de PISO_COPA.
##   Sotobosque  renovales, piquillín, chañar chico y chilca; los cercos del claro y los bordes del monte
##               son una pared de matas con algún árbol chico encima.
##   Piso        pasto del monte, cardos, hojarasca y ramas caídas. A menos de Fondo.SIN_MATAS del sendero
##               sólo crece lo que no tapa a nadie agachado (BAJO_SENDERO).
## Nada nace en el sendero, la huella vieja, el claro, la entrada, el tajamar, las coberturas ni en los
## pasillos hasta los bordes (fondo._despejado y _libre).
## Con `-- --sin-relieve` (no hay lo plantado del relieve) el fondo queda con el monte de la 4.0.3.
const Fondo = preload("res://fondo.gd")

## El dosel, por turno (lo repetido pesa más). Adentro de lo caminable, sin molles: arrancan del suelo.
const DOSEL := ["tala", "molle", "tala", "algarrobo", "molle", "espinillo", "tala", "chanar", "molle", "tala"]
const DOSEL_ADENTRO := ["tala", "algarrobo", "tala", "espinillo", "chanar", "tala"]
## Lo bajo que no es de ESPECIES: el piquillín, oscuro y apretado, y el renoval de tala.
const PIQUILLIN := {"hojas": ["#3e6c30", "#37632c", "#46743a"], "tronco": "#3a3026", "carta": FRONDA}
const RENOVAL := {"hojas": ["#55893a", "#5f9240", "#4c7e35"], "tronco": "#5a4e42", "carta": FRONDA}
const HOJARASCA := ["#6e5c3c", "#7c6a44", "#605236", "#86744a"]
const PASTO_MONTE := ["#5c8a36", "#67943c", "#527c30", "#748f48"]
const RAMAS := "#4a3e32"
## Paso de la grilla del sotobosque, en metros.
const PASO_BAJO := 1.1
## Lo más alto que crece cerca del sendero: no tapa a nadie agachado.
const BAJO_SENDERO := .8
## Más allá de estos metros de lo caminable sólo se ve la silueta: copas de menos gajos y menos cartas
## (más grandes), y en el piso nada.
const LEJOS := 6.0
## Lo más bajo de una copa (con sus hojas) sobre lo que se camina, o pegada: por debajo de 2,6 m no hay nada.
const PISO_COPA := 2.75
## Las copas en paraguas: dónde se abre el tronco (fracción de alto), cuántas ramas, su largo y la altura y el
## radio de su bulto (fracciones de alto y de ancho), qué tan chato es, el grueso del tronco, la chance de un
## bulto a mitad de rama (el estrato medio), el tamaño de las cartas y las opciones de las hojas.
const PARAGUAS := {
	"tala":
	{
		"horqueta": .36,
		"ramas": 5,
		"largo": [.72, 1.0],
		"alto": [.72, .88],
		"radio": [.36, .46],
		"chata": .46,
		"grueso": .05,
		"medio": .5,
		"tam": Vector2(.85, 1.35),
		"op": {},
	},
	"algarrobo":
	{
		"horqueta": .28,
		"ramas": 6,
		"largo": [.82, 1.1],
		"alto": [.62, .82],
		"radio": [.32, .4],
		"chata": .36,
		"grueso": .07,
		"medio": .4,
		"tam": Vector2(.85, 1.3),
		"op": {"apaga": .86, "flor": CREMA},
	},
}
## Paso de la grilla de la segunda y la tercera fila, y hasta cuántos metros de lo caminable llegan.
const PASO_FILAS := 3.4
const HONDO_FILAS := 13.0

var f
## Lo que se está armando queda lejos de lo caminable (ver LEJOS).
var _lejos := false
## Cuánto hay de cada cosa (para la prueba).
var censo_monte := {}

## Arma el monte: `arboles` [pie, alto, radio, adentro], `matas` [pie, alto, radio] y `setos` [pie, radio]
## (las matas cerradas de los cercos y los bordes que puso fondo._cerrar).
## Milisegundos de cada parte del armado (lo lee prueba_fondo y la medición de carga).
var tiempos := {}


func vestir(fondo, arboles: Array, matas: Array, setos: Array) -> void:
	f = fondo
	j = fondo.j
	af = j.afueras
	r = af.relieve
	name = "monte"
	azar.seed = 151107
	_ruido.seed = 151107
	_ruido.frequency = .12
	# El material de lo plantado: ya está en las muestras de carga de la estación.
	material = r.plantas.material
	set_process(false)
	var t := Time.get_ticks_usec()
	for a in arboles:
		_arbol(a[0], a[1], a[2], a[3])
	_filas(arboles)
	tiempos.arboles = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	for m in matas:
		_matorral(m[0], m[1], m[2])
	for k in setos.size():
		_seto(setos[k][0], setos[k][1], k)
	_sotobosque()
	tiempos.sotobosque = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	preload("res://fondo_colgantes.gd").new().colgar(self, arboles)
	tiempos.colgantes = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	_cerrar()
	tiempos.cerrar = (Time.get_ticks_usec() - t) / 1000.0


func _anotar(que: String) -> void:
	censo_monte[que] = censo_monte.get(que, 0) + 1


## Lo sólido va en mallas por cuadro de 32 m: lo que queda detrás de la cámara no se dibuja.
func _zona(p: Vector3) -> String:
	return "monte_%d_%d" % [floori(p.x / 32.0), floori((p.z - 10.0) / 32.0)]


## Metros de `p` a lo caminable del fondo (cero adentro).
static func _a_lo_caminable(p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	var menos := INF
	for zona: Rect2 in Fondo.ZONAS:
		var c := Vector2(clampf(q.x, zona.position.x, zona.end.x), clampf(q.y, zona.position.y, zona.end.y))
		menos = minf(menos, q.distance_to(c))
	return menos


## El bulto de cada copa con menos gajos que en el relieve (las cartas le hacen el borde); de lejos, además,
## la mitad de las cartas, más grandes.
func _copa(
	m: Malla,
	s: Malla,
	esp: Dictionary,
	c: Vector3,
	radios: Vector3,
	centro: Vector3,
	cartas: int,
	tam: Vector2,
	op := {}
) -> void:
	var tono := _tono(esp.hojas, .08) * float(op.get("apaga", .82))
	_bola(m, c, radios, tono, 5 if _lejos or radios.x < 1.3 else 6, 2 if _lejos else 3, op.get("bulto", .14))
	_sombra(s, c, radios)
	if _lejos:
		_hojas(esp, c, radios, centro, ceili(cartas * .45), tam * 1.3, op)
	else:
		_hojas(esp, c, radios, centro, cartas, tam, op)


# --- Dosel ---


## A la sombra del monte el chañar no luce el tronco claro del campo abierto: con el sol bajo era un poste
## amarillo.
func _lineal(html: String, cuanto := 1.0) -> Color:
	if html == ESPECIES.chanar.tronco:
		cuanto *= .5
	return super(html, cuanto)


func _arbol(pie: Vector3, alto: float, radio: float, adentro: bool) -> void:
	var lista: Array = DOSEL_ADENTRO if adentro else DOSEL
	var especie: String = lista[azar.randi_range(0, lista.size() - 1)]
	# Adentro la copa queda por encima de la cabeza; afuera hay de todo, del arbolito al tala viejo.
	var h := azar.randf_range(5.8, 7.4) if adentro else azar.randf_range(3.2, 7.2)
	if especie == "molle":
		h *= .72
	var ancho := radio * 2.0 * azar.randf_range(.85, 1.15)
	var p := Vector3(pie.x, 0, pie.z)
	var borde := _a_lo_caminable(p)
	_lejos = borde > LEJOS
	# Pegado a lo caminable la copa se abre por encima de PISO_COPA: el árbol tiene que dar el alto. El molle,
	# que arranca del suelo, no crece ahí.
	if borde < ancho:
		h = maxf(h, 5.0)
		if especie == "molle":
			especie = "tala"
	var m := _malla_de(_solidos, _zona(p))
	m.pie_y = 0.0
	m.alto = h
	m.fase = azar.randf() * TAU
	m.flex = .4
	# Sin malla de sombra: con el sol bajo del atardecer las copas tiraban manchas negras de bordes duros
	# sobre el sendero. Lo que da sombra en el fondo siguen siendo las coberturas.
	var s: Malla = null
	match especie:
		"tala":
			_tala(m, s, p, h, ancho)
		"molle":
			_molle(m, s, p, h, ancho)
		"algarrobo":
			_algarrobo(m, s, p, h, ancho)
		"espinillo":
			_espinillo(m, s, p, h, ancho * .9)
		_:
			_chanar(m, s, p, h, ancho)
	_anotar(especie)
	# Al pie de los árboles de afuera, lo que nace a la sombra.
	if not adentro and not _lejos and azar.randf() < .4:
		var a := azar.randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * ancho * .3
		_piquillin(q, azar.randf_range(.9, 1.6), azar.randf_range(1.1, 1.8))


## La segunda y la tercera fila: detrás del borde de lo que se camina, donde nadie llega, más árboles (sólo
## dibujo) entre los que ya había, para que entre los troncos no se vea el horizonte.
func _filas(arboles: Array) -> void:
	var pies := PackedVector2Array()
	for a in arboles:
		pies.append(Vector2(a[0].x, a[0].z))
	for franja in Fondo.MONTE:
		var zona: Rect2 = franja[0]
		var x := zona.position.x
		while x < zona.end.x:
			var z := zona.position.y
			while z < zona.end.y:
				var q := Vector2(x, z) + Vector2(azar.randf_range(-1, 1), azar.randf_range(-1, 1)) * PASO_FILAS * .3
				var radio := azar.randf_range(1.9, 2.7)
				var tira := azar.randf()
				z += PASO_FILAS
				var p := Vector3(q.x, -.1, q.y)
				var borde := _a_lo_caminable(p)
				if tira < .2 or borde < 1.2 or borde > HONDO_FILAS or Fondo.en_fondo(p) or f._despejado(q, false):
					continue
				var junto := false
				for o in pies:
					if o.distance_squared_to(q) < 4.8:
						junto = true
						break
				if junto:
					continue
				pies.append(q)
				_arbol(p, 0.0, radio, false)
				_anotar("segunda fila")
			x += PASO_FILAS


## Talas y algarrobos del monte: la copa en paraguas (ver _paraguas).
func _tala(m: Malla, _s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	_paraguas(m, ESPECIES.tala, PARAGUAS.tala, pie, alto, ancho)


func _algarrobo(m: Malla, _s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	_paraguas(m, ESPECIES.algarrobo, PARAGUAS.algarrobo, pie, alto, ancho)


## Copa en paraguas: el tronco hasta la horqueta y de ahí ramas largas que suben un poco y se abren casi
## horizontales, cada una con su bulto chato lejos del pie y, a veces, otro más chico a mitad de camino (el
## estrato medio). Arriba, un bulto que junta todo. Lejos de lo caminable, además, una falda baja que tapa
## el horizonte entre los troncos.
func _paraguas(m: Malla, esp: Dictionary, forma: Dictionary, pie: Vector3, alto: float, ancho: float) -> void:
	var corteza := _lineal(esp.tronco)
	var borde := _a_lo_caminable(pie)
	var cae := Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized() * ancho * .05
	var hy: float = alto * forma.horqueta
	if borde < ancho:
		hy = maxf(hy, PISO_COPA - .1)
	var horqueta := pie + cae + Vector3.UP * hy
	var grueso: float = alto * forma.grueso
	var lados := 5 if _lejos else 6
	_rama(
		m,
		[pie - Vector3.UP * .1, pie + cae * .6 + Vector3.UP * hy * .5, horqueta],
		grueso,
		grueso * .72,
		corteza,
		lados
	)
	var centro := horqueta + Vector3.UP * alto * .3
	var tam: Vector2 = forma.tam
	var op: Dictionary = forma.op
	var ramas: int = forma.ramas - (1 if _lejos else 0)
	var giro := azar.randf() * TAU
	for k in ramas:
		var a := giro + TAU * k / ramas + azar.randf_range(-.3, .3)
		var d := Vector3(cos(a), 0, sin(a))
		var largo: float = ancho * azar.randf_range(forma.largo[0], forma.largo[1])
		var radio: float = ancho * azar.randf_range(forma.radio[0], forma.radio[1])
		var radios := Vector3(radio, radio * forma.chata, radio * azar.randf_range(.8, 1.0))
		var arriba: float = pie.y + alto * azar.randf_range(forma.alto[0], forma.alto[1])
		var c := _ubicar(horqueta, d * largo, arriba, radios, tam.y)
		if c == Vector3.INF:
			continue
		var codo := horqueta + (c - horqueta) * Vector3(.4, .8, .4)
		_rama(m, [horqueta, codo, c - d * radio * .3], grueso * .5, grueso * .16, corteza, 4)
		_copa(m, null, esp, c, radios, centro, _cuantas(radios), tam, op)
		if azar.randf() < forma.medio:
			var rm := radio * azar.randf_range(.55, .7)
			var rads := Vector3(rm, rm * .6, rm)
			var cm := _ubicar(horqueta, d * largo * azar.randf_range(.38, .55), lerpf(hy, c.y, .45), rads, tam.y)
			if cm != Vector3.INF:
				_copa(m, null, esp, cm, rads, centro, _cuantas(rads), tam, op)
		# La falda: de lejos, casi en cada rama y más ancha, es la pared que tapa el horizonte.
		if borde > 1.5 and azar.randf() < (.85 if _lejos else .35):
			var rf := radio * (azar.randf_range(.65, .8) if _lejos else azar.randf_range(.5, .65))
			var radf := Vector3(rf, rf * .7, rf)
			var cf := _ubicar(
				pie, d * largo * azar.randf_range(.5, .8), pie.y + azar.randf_range(1.5, 2.4), radf, tam.y
			)
			if cf != Vector3.INF:
				_rama(m, [codo.lerp(c, .2), cf], grueso * .22, grueso * .1, corteza, 3)
				_copa(m, null, esp, cf, radf, centro, _cuantas(radf), tam, op)
	var rt := ancho * .3
	var arriba_t := Vector3(rt, rt * .55, rt)
	var ct := _ubicar(centro, Vector3.ZERO, pie.y + alto * .92, arriba_t, tam.y)
	if ct != Vector3.INF:
		_copa(m, null, esp, ct, arriba_t, centro, _cuantas(arriba_t), tam, op)


## Molle del monte: una bola ancha y oscura que arranca casi del suelo, con un anillo de bultos más bajos.
func _molle(m: Malla, _s: Malla, pie: Vector3, alto: float, ancho: float) -> void:
	var esp: Dictionary = ESPECIES.molle
	_rama(m, [pie - Vector3.UP * .1, pie + Vector3.UP * alto * .3], alto * .05, alto * .04, _lineal(esp.tronco), 5)
	var centro := pie + Vector3.UP * alto * .56
	var tam := Vector2(.8, 1.25)
	# Pegado a un borde de lo caminable (los molles de los cercos) no se ensancha hacia adentro.
	var r := minf(ancho * .5, maxf(_a_lo_caminable(pie) - .2, ancho * .35))
	var radios := Vector3(r, alto * .42, r * .96)
	_copa(m, null, esp, centro, radios, centro, _cuantas(radios), tam, {"apaga": .78})
	var giro := azar.randf() * TAU
	var bultos := 3 if _lejos else 4
	for k in bultos:
		var a := giro + TAU * k / bultos + azar.randf_range(-.3, .3)
		var rb := ancho * azar.randf_range(.26, .32)
		var rads := Vector3(rb, alto * .26, rb)
		var y := pie.y + alto * azar.randf_range(.3, .45)
		var c := _ubicar(centro, Vector3(cos(a), 0, sin(a)) * ancho * .42, y, rads, tam.y)
		if c != Vector3.INF:
			_copa(m, null, esp, c, rads, centro, _cuantas(rads), tam, {"apaga": .76})


## Cuántas cartas lleva un bulto según su tamaño.
func _cuantas(radios: Vector3) -> int:
	return clampi(roundi(radios.x * radios.z * 1.4), 5, 10)


## Dónde va el centro de un bulto de copa que sale de `desde` corrido `hacia` a la altura `y`. Si invade el
## cielo del claro, el abra del tajamar o el alambrado del playón, se acerca al tronco (o no va: INF); si
## queda sobre lo que se camina (o pegado), sube hasta que lo más bajo, hojas incluidas, quede sobre PISO_COPA.
func _ubicar(desde: Vector3, hacia: Vector3, y: float, radios: Vector3, tam: float) -> Vector3:
	var ancho := maxf(radios.x, radios.z)
	for t in [1.0, .7, .45]:
		var p := Vector3(desde.x + hacia.x * t, y, desde.z + hacia.z * t)
		var q := Vector2(p.x, p.z)
		if f._en_claro(q, ancho + 1.0) or Fondo.ABRA_TAJAMAR.grow(ancho * .8).has_point(q):
			continue
		if q.y - ancho < 10.8 and absf(q.x) < 20.0:
			continue
		if _a_lo_caminable(p) < ancho + tam:
			p.y = maxf(p.y, PISO_COPA + radios.y * 1.14 + tam * .72)
		return p
	return Vector3.INF


# --- Sotobosque ---


## Las matas que eligió fondo._monte(): piquillín, chilca, chañar chico o un renoval.
func _matorral(pie: Vector3, alto: float, radio: float) -> void:
	var p := Vector3(pie.x, 0, pie.z)
	var adentro := Fondo.en_fondo(p)
	_lejos = _a_lo_caminable(p) > LEJOS
	var tira := azar.randf()
	if tira < .4:
		_piquillin(p, alto, radio * 2.0)
	elif tira < .62:
		var m := _malla_de(_solidos, _zona(p))
		m.pie_y = 0.0
		m.alto = alto
		_chilca(m, p, alto * .85, radio * 1.8)
		_anotar("chilca")
	elif tira < .8 or adentro:
		_renoval(p, alto * azar.randf_range(1.0, 1.35) if not adentro else alto)
	else:
		var m := _malla_de(_solidos, _zona(p))
		m.pie_y = 0.0
		m.alto = alto * 1.6
		m.flex = .5
		_chanar(m, null, p, alto * 1.6, radio * 1.6)
		_anotar("chañar chico")


## Piquillín: una mata espinosa, oscura y cerrada, más ancha que alta, de varios bultos.
func _piquillin(pie: Vector3, alto: float, ancho: float) -> void:
	var m := _malla_de(_solidos, _zona(pie))
	m.pie_y = pie.y
	m.alto = alto
	m.flex = .2
	var giro := azar.randf() * TAU
	var bultos := 2 if ancho < 1.6 or _lejos else 3
	for k in bultos:
		var a := giro + TAU * k / bultos
		var c := pie + Vector3(cos(a) * ancho * .18, alto * azar.randf_range(.42, .56), sin(a) * ancho * .18)
		var radios := Vector3(ancho * azar.randf_range(.3, .36), alto * azar.randf_range(.42, .52), ancho * .32)
		_bola(m, c, radios, _tono(PIQUILLIN.hojas, .1) * .72, 5, 2 if _lejos else 3, .22)
		_hojas(PIQUILLIN, c, radios, pie, 5, Vector2(.42, .7), {"tope": pie.y + alto + .15, "flex": .35})
	_anotar("piquillín")


## Un renoval: el tala chico que crece a la sombra de los grandes. Tallo fino y dos o tres manojos.
func _renoval(pie: Vector3, alto: float) -> void:
	var m := _malla_de(_solidos, _zona(pie))
	m.pie_y = pie.y
	m.alto = alto
	m.flex = .7
	var corteza := _lineal(RENOVAL.tronco)
	var cae := Vector3(azar.randf_range(-.25, .25), 0, azar.randf_range(-.25, .25))
	var punta := pie + cae + Vector3.UP * alto * .9
	_rama(m, [pie - Vector3.UP * .05, pie + cae * .4 + Vector3.UP * alto * .5, punta], .035, .015, corteza, 4)
	for k in azar.randi_range(2, 3):
		var c := pie + cae * azar.randf_range(.5, 1.0) + Vector3.UP * alto * azar.randf_range(.55, .9)
		c += Vector3(azar.randf_range(-.3, .3), 0, azar.randf_range(-.3, .3))
		var radios := Vector3(.38, .3, .38) * alto * .32
		_hojas(RENOVAL, c, radios, pie + Vector3.UP * alto * .5, 4, Vector2(.4, .62), {"flex": .7})
	_anotar("renoval")


## Una mata del cerco o del borde: la pared del monte. Cada tanto, un árbol chico asoma por encima.
func _seto(pie: Vector3, radio: float, k: int) -> void:
	var p := Vector3(pie.x, 0, pie.z)
	_lejos = _a_lo_caminable(p) > LEJOS
	_piquillin(p, azar.randf_range(1.6, 2.3), radio * azar.randf_range(1.6, 2.0))
	if azar.randf() < .4:
		var a := azar.randf() * TAU
		_renoval(p + Vector3(cos(a), 0, sin(a)) * radio * .5, azar.randf_range(2.2, 3.4))
	if k % 4 == 0:
		var m := _malla_de(_solidos, _zona(p))
		var h := azar.randf_range(3.6, 5.4)
		m.pie_y = 0.0
		m.alto = h
		m.flex = .4
		if azar.randf() < .5:
			_molle(m, null, p, h * .8, radio * 2.4)
			_anotar("molle")
		else:
			_tala(m, null, p, h, radio * 2.6)
			_anotar("tala")


## Lo que crece entre los árboles: una grilla con ruido (manchones tupidos y claros), que respeta lo que
## fondo deja libre. Cerca del sendero, sólo lo bajo.
func _sotobosque() -> void:
	for franja in Fondo.MONTE:
		var zona: Rect2 = franja[0]
		var x := zona.position.x
		while x < zona.end.x:
			var z := zona.position.y
			while z < zona.end.y:
				var q := Vector2(x + azar.randf_range(-.45, .45), z + azar.randf_range(-.45, .45))
				_brota_monte(q)
				z += PASO_BAJO
			x += PASO_BAJO


func _brota_monte(q: Vector2) -> void:
	var suerte := azar.randf()
	var resto := azar.randf_range(.05, 1.0)
	if not _libre(q):
		return
	var p := Vector3(q.x, -.04, q.y)
	var mancha := smoothstep(-.4, .4, _ruido.get_noise_2d(q.x, q.y))
	# Detrás de la pared del monte no se ve el piso: ahí sólo alguna mata alta, de silueta.
	_lejos = _a_lo_caminable(p) > LEJOS
	if _lejos:
		if suerte < .05 * mancha and not f._despejado(q, true):
			_renoval(p, azar.randf_range(2.0, 3.0))
		return
	var cerca := Fondo.en_fondo(p) and Fondo.al_sendero(p) < Fondo.SIN_MATAS
	if cerca:
		# Al lado del sendero: pasto, algún cardo, hojarasca y alguna rama. Nada que tape a alguien.
		if suerte < .06:
			var h := azar.randf_range(.55, BAJO_SENDERO)
			_mata(CARDO, VIOLETA, p, Vector2(h * .9, h), _tono(CARDOS), .45, resto * .6)
			_anotar("cardo")
		elif suerte < .2:
			_hojarasca(p, resto)
		elif suerte < .23:
			_rama_caida(p)
		elif suerte < .2 + .55 * mancha:
			var h := azar.randf_range(.35, BAJO_SENDERO) * lerpf(.8, 1.0, mancha)
			_mata(PASTO, BLANCA, p, Vector2(h * 1.5, h), _pasto(), .85, resto)
			_anotar("pasto")
		return
	# Monte adentro: renovales y piquillín donde está tupido, pasto alto y hojarasca en todo.
	if suerte < .09 * mancha:
		if not f._despejado(q, true):
			_renoval(p, azar.randf_range(1.4, 2.8))
	elif suerte < .16 * mancha:
		if not f._despejado(q, true):
			_piquillin(p, azar.randf_range(.8, 1.5), azar.randf_range(1.0, 1.7))
	elif suerte < .22:
		_hojarasca(p, resto)
	elif suerte < .25:
		_rama_caida(p)
	elif suerte < .29:
		var h := azar.randf_range(.6, 1.0)
		_mata(CARDO, VIOLETA, p, Vector2(h * .9, h), _tono(CARDOS), .45, resto * .6)
		_anotar("cardo")
	elif suerte < .3 + .6 * mancha:
		var h := azar.randf_range(.45, 1.05) * lerpf(.8, 1.2, mancha)
		_mata(PASTO, BLANCA, p, Vector2(h * 1.5, h), _pasto(), .85, resto)
		_anotar("pasto")


## Un verde de pasto del monte, con algo de seco.
func _pasto() -> Color:
	return _tono(PASTO_MONTE, .12) if azar.randf() < .78 else _tono(DORADOS, .1) * .8


## Ahí puede crecer algo bajo: no en el sendero ni en la huella (con medio metro de más), no en el claro,
## la entrada, el tajamar, las coberturas, los pasillos ni pegado al alambrado del playón.
func _libre(q: Vector2) -> bool:
	if Fondo.ENTRADA.has_point(q) or Fondo.ABRA_TAJAMAR.has_point(q):
		return false
	if q.distance_to(Vector2(-42.5, 53.5)) < 4.6:
		return false
	if Fondo._a_tira(q, Fondo.SENDERO) < Fondo.LIBRE_SENDERO + .5:
		return false
	if Fondo._a_tira(q, Fondo.HUELLA_VIEJA) < Fondo.LIBRE_HUELLA + .5:
		return false
	if f._en_claro(q, 1.2) or f._en_pasillo(q):
		return false
	for fila in Fondo.COBERTURAS:
		var c: Vector3 = fila[1]
		if q.distance_to(Vector2(c.x, c.z)) < maxf(fila[2].x, fila[2].z) * .5 + .8:
			return false
	return not (q.y < 11.6 and absf(q.x) < 19.0)


## Hojarasca: un manchón de hojas secas en el piso, acostado.
func _hojarasca(p: Vector3, resto: float) -> void:
	var lado := azar.randf_range(.7, 1.3)
	var base := Basis(Vector3.RIGHT, -PI * .5).rotated(Vector3.UP, azar.randf() * TAU)
	_carta(FRONDA, BLANCA, Vector3(p.x, .03, p.z), Vector2(lado, lado), base, _tono(HOJARASCA, .12), 0.0, false, resto)
	_anotar("hojarasca")


## Una rama seca en el suelo, con una horqueta.
func _rama_caida(p: Vector3) -> void:
	var m := _malla_de(_solidos, _zona(p))
	m.flex = 0.0
	var a := azar.randf() * TAU
	var largo := azar.randf_range(.9, 2.2)
	var d := Vector3(cos(a), 0, sin(a))
	var desde := Vector3(p.x, .05, p.z) - d * largo * .5
	var hasta := desde + d * largo + Vector3.UP * azar.randf_range(0, .12)
	var color := _lineal(RAMAS, azar.randf_range(.85, 1.1))
	_rama(m, [desde, hasta], .045, .02, color, 4)
	var nace := desde.lerp(hasta, azar.randf_range(.4, .7))
	var b := a + azar.randf_range(.5, 1.0) * (1.0 if azar.randf() < .5 else -1.0)
	_rama(m, [nace, nace + Vector3(cos(b), .1, sin(b)) * largo * .4], .025, .012, color, 4)
	_anotar("rama")


# --- El perfil ---


## La densidad de lo chico (como densidad()) y el alcance de las cartas, de 0 a 1 (la fila de calidad).
func calidad(densidad_pasto: float, alcance: float) -> void:
	densidad(densidad_pasto)
	for n in mallas:
		n.visibility_range_end = RANGO * alcance


func cuenta_monte() -> Dictionary:
	var c := cuenta()
	c["especies"] = censo_monte
	return c
