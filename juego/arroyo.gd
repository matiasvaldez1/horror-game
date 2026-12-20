extends Node3D
## El arroyo de la 4.1, sobre la traza y las cotas de relieve.gd (CAUCE, medio_cauce, medio_lecho,
## nivel_agua): baja por la quebrada, cruza el campo de enfrente en dos meandros, pasa por la alcantarilla
## debajo de la ruta, corre por el bajo (la olla contra la peña, el vado, la playita) y entra al monte del
## fondo hasta la punta oeste del tajamar. No cambia la altura de nada: viste el cauce.
##
##   El agua      Cuatro cintas con un sombreador propio (sombreador()): la corriente se ve correr, en lo
##                bajo es transparente y deja ver el lecho, hace espuma donde hay una piedra, en el vado y
##                en los saltos, y a ras devuelve el cielo (un color, sin reflejo plano). Sin luces nuevas.
##   El lecho     Canto rodado, piedras grandes, las piedras para cruzar los dos vados y la barranca de la
##                orilla este del bajo (con cuerpo: se baja, no se sube; al agua se llega por la playita).
##                Enfrente, donde el campo es llano, la ribera es una malla propia: el lecho, la barra de
##                rodados de adentro de cada meandro y la barranquita de afuera.
##   La ruta      Las cabeceras de la alcantarilla con sus caños, sus alas, la baranda y el cuerpo.
##   Pisarla      en_agua(p) y frenar(pos, v) (estáticas: las usan afueras y audio): con el agua a los
##                tobillos se camina despacio y cada paso suena a charco; sobre las piedras de un vado, no.
##   El sonido    El agua se oye desde OIR metros y sube al acercarse (nivel()); los saltos, de más cerca.
##                De noche cantan ranas, sapos y grillos en la orilla (CORO): el que tiene a Nico encima se
##                calla y vuelve cuando se queda quieto o se va. Todo se calla con el silencio del campo
##                (campo_sonoro.silencio) y con la veda de la música, y baja mientras alguien habla. Al sur de z 12 (el monte del
##                fondo, el sendero, el claro y el tajamar) no suena nada.
##   La lluvia    crecida (0 a 1) sigue a la lluvia: el agua sube unos centímetros, se ensancha, corre más
##                rápido, se enturbia, hace más espuma y suena más fuerte. crecer(valor) la fija a mano.
##   Para los demás  `rocas` ([centro, tamaño, si está en el agua]) y `barrancas` ([labio, arriba, pie])
##                dicen dónde hay piedra y dónde hay corte; pasos(), las piedras de los dos vados; `oido`,
##                lo que se oye ahora (la corriente, los saltos, cuántos cantan y cuántos callaron).
const Relieve = preload("res://relieve.gd")
const Tajamar = preload("res://tajamar.gd")

## De qué Z a qué Z va cada tramo. Debajo de la ruta (Relieve.ALCANTARILLA) no hay agua a la vista: las
## cintas llegan hasta la boca de cada cabecera, un palmo más allá de donde se la pisa.
const QUEBRADA := Vector2(-126.0, -75.0)
const ENFRENTE := Vector2(-75.0, -29.1)
const BAJO := Vector2(-17.3, 11.4)
const MONTE := Vector2(11.4, 48.0)
## La cota del agua de enfrente, sobre la ribera (que es una malla de esta casa: el campo ahí es llano).
const NIVEL_ENFRENTE := .07
## Cuánto sube el agua con la crecida entera y cuánto se ensancha de cada lado.
const SUBE := .07
const ENSANCHE := .3
## Lo más rápido que se camina con el agua a los tobillos, y con el arroyo crecido.
const PASO_AGUA := 1.2
const PASO_CRECIDA := .95
## Las piedras para cruzar: el centro del vado, hacia dónde se cruza, cuántas a cada lado y cada cuánto.
const VADOS := [
	[Vector2(-87.6, .6), Vector2(-.563, .826), 2, .76],
	[Vector2(-76.0, -65.0), Vector2(-.9, .44), 2, .74],
]
const RADIO_PASO := .43
## Las piedras del bajo: [z sobre el eje, lado (en medios anchos del agua: 0 el medio, ±1 la orilla; el
## oeste es negativo), ancho en metros, alto por ancho]. Las que quedan en el agua hacen espuma.
const ROCAS_BAJO := [
	# la salida de la alcantarilla
	[-15.4, -.8, .55, .6],
	[-15.0, 1.1, .5, .55],
	[-12.2, .25, .6, .6],
	# el escalón de la entrada a la olla: una fila de piedras por donde el agua salta
	[-9.3, -1.0, .75, .7],
	[-9.1, -.3, .55, .55],
	[-9.2, .45, .65, .6],
	[-9.0, 1.25, .85, .7],
	# la olla: las bochas de la peña que entran al agua y una que asoma en lo hondo
	[-5.8, -1.05, 1.5, .8],
	[-3.3, -1.12, 1.15, .75],
	[-4.2, -.5, .7, .5],
	# la orilla de la playita
	[-5.2, 1.22, .36, .6],
	[-3.3, 1.2, .3, .6],
	[-4.4, 1.5, .46, .55],
	# arriba y abajo del vado
	[-1.0, .65, .42, .6],
	[-.9, -.85, .5, .6],
	[2.5, -.3, .6, .55],
	[3.9, .85, .5, .6],
	# el rincón: dos piedras para sentarse
	[3.3, -1.75, .85, .55],
	[2.1, -2.0, .6, .6],
	# hacia el alambrado del sur
	[6.4, .1, .7, .55],
	[8.2, -.95, .5, .6],
	[8.4, .75, .42, .6],
	[10.3, .3, .5, .55],
]
## Las de enfrente: bochas claras en las orillas de afuera de cada meandro, que es lo que se ve de lejos.
const ROCAS_ENFRENTE := [
	[-31.6, 1.7, .7, .65],
	[-31.9, -1.6, .9, .7],
	[-36.0, .3, .5, .55],
	[-40.2, -1.5, 1.1, .8],
	[-43.6, 1.9, 1.3, .7],
	[-44.8, 1.5, .7, .6],
	[-47.0, .2, .6, .55],
	[-50.4, -1.7, 1.0, .75],
	[-56.0, -1.6, 1.2, .75],
	[-57.6, -2.0, .8, .65],
	[-61.5, .3, .55, .55],
	[-63.6, -.5, .5, .6],
	[-63.4, .9, .45, .6],
	[-68.2, 1.5, 1.0, .7],
	[-71.0, -1.6, 1.2, .8],
	[-71.6, .2, .6, .55],
]
## Los tonos. El agua de día y de noche: lo hondo, lo bajo (por donde se ve el lecho) y el agua turbia de
## la crecida. El remanso es el agua del tajamar: el tramo del monte llega con su color.
const HONDO_DIA := Color("#28443d")
const HONDO_NOCHE := Color("#0a1213")
const CLARO_DIA := Color("#6f8068")
const CLARO_NOCHE := Color("#141c1c")
const TURBIA := Color("#6a5b45")
const CIELO_DIA := Color("#a9c0cf")
const CIELO_NOCHE := Color("#23222e")
const ESPUMA := Color("#d3d9d5")
const LECHO := Color(.25, .28, .26)
const FONDO := Color(.45, .43, .36)
const ARENA := Color(.66, .6, .47)
const MOJADO := Color(.36, .35, .31)
const TIERRA := Color(.44, .34, .24)
const HUMUS := Color(.26, .22, .17)
const RODADOS := [
	Color(.66, .64, .57), Color(.8, .78, .73), Color(.68, .58, .53), Color(.47, .47, .46), Color(.64, .57, .44)
]
const GRANITO := [Color(.6, .57, .53), Color(.66, .6, .56), Color(.52, .5, .47), Color(.58, .56, .5)]
const HORMIGON := "#c9c6ba"
const MANCHA := "#8f8f84"
const BOCA := "#1b1e20"
## El sonido. Desde cuántos metros se oye el agua y a cuántos está entera; al sur de CALLA_Z (el monte del
## fondo) se apaga, y en CALLA_Z + CALLA_EN ya no suena.
const OIR := 42.0
const PEGADO := 2.5
const CALLA_Z := 12.0
const CALLA_EN := 5.0
## Donde el agua salta: [dónde, desde cuántos metros se oye, cuánto de fuerte (de 0 a 1)]. El vado, el
## escalón de la olla, las dos bocas de la alcantarilla y el vado de enfrente.
const SALTOS := [
	[Vector3(-87.6, .1, .6), 17.0, .8],
	[Vector3(-86.6, .1, -9.1), 13.0, .7],
	[Vector3(-84.0, .2, -16.4), 19.0, 1.0],
	[Vector3(-84.0, .2, -30.0), 14.0, .6],
	[Vector3(-76.0, .1, -65.0), 15.0, .75],
]
## Cuánto baja el agua mientras dura el silencio del campo (queda este resto) y mientras alguien habla.
const RESTO_SILENCIO := .12
const BAJA_HABLANDO := .35
## Lo que canta de noche: [dónde (x, z), qué]. A menos de ESPANTA metros de Nico caminando (o de ENCIMA,
## aunque esté quieto) se calla; vuelve después de VUELVE segundos sin que lo molesten.
const CORO := [
	[Vector2(-92.0, -5.6), "amb_rana0"],
	[Vector2(-90.8, 4.6), "amb_rana1"],
	[Vector2(-85.6, 9.8), "amb_rana2"],
	[Vector2(-84.8, -13.6), "amb_rana1"],
	[Vector2(-80.0, 8.0), "amb_grillo_arroyo"],
	[Vector2(-79.4, -7.4), "amb_grillo_arroyo"],
	[Vector2(-83.6, -35.6), "amb_rana0"],
	[Vector2(-79.6, -45.8), "amb_rana1"],
	[Vector2(-70.4, -52.6), "amb_rana2"],
	[Vector2(-72.4, -61.6), "amb_rana0"],
	[Vector2(-78.4, -70.4), "amb_rana1"],
	[Vector2(-66.0, -47.0), "amb_grillo_arroyo"],
	[Vector2(-81.2, -58.0), "amb_grillo_arroyo"],
]
const ESPANTA := 6.5
const ENCIMA := 2.6
const VUELVE := Vector2(7.0, 13.0)
## Cada cuánto canta cada uno, en segundos (de, a).
const CADA := {
	"amb_rana0": Vector2(3.5, 8.0),
	"amb_rana1": Vector2(2.5, 6.0),
	"amb_rana2": Vector2(6.0, 13.0),
	"amb_grillo_arroyo": Vector2(3.0, 6.5),
}
const VOCES := 3

## Cuánto creció con la lluvia, de 0 a 1. Estática: la leen en_agua() y frenar().
static var crecida := 0.0
static var _pasos := PackedVector2Array()

var rel
var af
var j
var azar := RandomNumberGenerator.new()
## Las cintas de agua por nombre (agua_quebrada, agua_enfrente, agua_bajo, agua_monte) y su altura sin crecer.
var aguas := {}
var material: ShaderMaterial
## Las piedras grandes: [centro, tamaño, si está en el agua]. Para la prueba y el plano.
var rocas: Array = []
## Metros de barranca con cuerpo, el medio de cada paño ([labio, arriba, pie], para la prueba) y cuántas
## piedritas hay en el lecho.
var barranca := 0.0
var barrancas: Array = []
var rodados := 0
## Cuántos pasos dio Nico en el agua y cuántas veces cantó el coro.
var chapoteos := 0
var cantos := 0
## Lo que suena: el agua que corre (una fuente por tramo, que sigue a quien escucha por el cauce), los
## saltos y las voces del coro. `oido` es lo último que se calculó, para la prueba y el panel.
var oido := {"corre": 0.0, "salto": 0.0, "cantan": 0, "callados": 0}
var _corre: Array[AudioStreamPlayer3D] = []
var _salto: Array[AudioStreamPlayer3D] = []
var _voces: Array[AudioStreamPlayer3D] = []
var _coro: Array = []
var _ejes := {}
var _brotes: Array = []
var _meta_crecida := -1.0
var _t := 0.0
var _t_luz := 0.0
var _noche := -1.0
var _crecida_puesta := -1.0
var _hora_tajamar := -1.0
var _cielo_puesto := Color.BLACK
var _habla := 0.0
var _antes := Vector3.INF
## Reloj propio: cuándo termina cada voz del coro, aunque el motor de audio no mezcle.
var _reloj := 0.0
var _v: PackedVector3Array
var _nr: PackedVector3Array
var _co: PackedColorArray
static var _sombreador: Shader

# --- Lo que usan los demás ---


## Las piedras para cruzar de los dos vados, en el plano.
static func pasos() -> PackedVector2Array:
	if _pasos.is_empty():
		for vado in VADOS:
			var centro: Vector2 = vado[0]
			var rumbo: Vector2 = vado[1]
			for k in range(-int(vado[2]), int(vado[2]) + 1):
				_pasos.append(centro + rumbo * (k * float(vado[3])) + rumbo.orthogonal() * sin(k * 1.7) * .16)
	return _pasos


## El punto cae sobre una de las piedras para cruzar: ahí no se pisa el agua.
static func sobre_paso(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for paso in pasos():
		if paso.distance_squared_to(q) < RADIO_PASO * RADIO_PASO:
			return true
	return false


## Medio ancho del agua en `z`, con lo que ensancha la crecida.
static func medio_agua(z: float) -> float:
	return Relieve.medio_cauce(z) + ENSANCHE * crecida


## El punto está en el agua del arroyo (en el plano): no debajo de la ruta ni sobre una piedra de un vado.
static func en_agua(p: Vector3) -> bool:
	if not Relieve.activo or p.x > -50.0 or p.x < -102.0:
		return false
	if p.z > Relieve.ALCANTARILLA.x and p.z < Relieve.ALCANTARILLA.y:
		return false
	return Relieve.a_cauce(p.x, p.z) < medio_agua(p.z) and not sobre_paso(p)


## Lo que queda de la velocidad de Nico con el agua a los tobillos: el arroyo se vadea, despacio, y
## crecido, más despacio. Lo llama afueras en cada paso.
static func frenar(pos: Vector3, v: Vector3) -> Vector3:
	if not en_agua(pos):
		return v
	var plano := Vector2(v.x, v.z).limit_length(lerpf(PASO_AGUA, PASO_CRECIDA, crecida))
	return Vector3(plano.x, v.y, plano.y)


## Cuánto se oye el agua a `d` metros, de 0 a 1: se empieza a oír a `oir` metros y a PEGADO está entera.
static func nivel(d: float, oir := OIR) -> float:
	return pow(1.0 - clampf((d - PEGADO) / (oir - PEGADO), 0.0, 1.0), 1.6)


## Fija la crecida a mano (las capturas, la prueba y el panel): -1 vuelve a seguir a la lluvia.
func crecer(valor: float) -> void:
	_meta_crecida = valor
	if valor >= 0.0:
		crecida = clampf(valor, 0.0, 1.0)
		_pintar(true)


## El tono del terreno del bajo en el punto (lo llama relieve._tinte para los paños que se pisan): el
## fondo debajo del agua (oscuro sólo en la olla), la franja mojada de la orilla, el canto rodado de las
## barras y la arena de las playas.
func tinte(x: float, z: float, tono: Color) -> Color:
	var d := Relieve.a_cauce(x, z)
	if d > 9.0 or z < -16.0:
		return tono
	var agua := Relieve.medio_cauce(z)
	var lecho := Relieve.medio_lecho(z)
	var playa := 0.0
	for p in Relieve.PLAYAS:
		playa = maxf(playa, 1.0 - smoothstep(p.z * .5, p.z + .6, Vector2(x - p.x, z - p.y).length()))
	var grano := .5 + .5 * Relieve.ondas(x * 5.3, z * 5.3)
	var seco := Color(RODADOS[0]).lerp(ARENA, clampf(playa * 1.2 - .25 * grano, 0.0, 1.0))
	tono = tono.lerp(seco, 1.0 - smoothstep(lecho + .2 + 2.6 * playa, lecho + 1.5 + 3.4 * playa, d))
	tono = tono.lerp(MOJADO, 1.0 - smoothstep(agua + .15, agua + .75, d))
	# Debajo del agua, arena y rodados mojados; oscuro sólo en lo hondo de la olla.
	var olla := 1.0 - smoothstep(1.2, 3.6, absf(z + 4.4))
	return tono.lerp(FONDO.lerp(LECHO, olla), 1.0 - smoothstep(agua - .5, agua + .2, d))


# --- El armado ---


func montar(relieve) -> void:
	rel = relieve
	af = rel.af
	j = rel.j
	name = "arroyo"
	azar.seed = 4107
	Relieve.a_cauce(-84.0, 0.0)
	material = ShaderMaterial.new()
	material.shader = sombreador()
	material.set_shader_parameter("ruido", _textura_ruido())
	af.g.precalentar(material)
	_ejes = {
		"quebrada": _eje(QUEBRADA, 1.0),
		"enfrente": _eje(ENFRENTE, .75),
		"bajo": _eje(BAJO, .4),
		"monte": _eje(MONTE, 1.0),
	}
	# Primero el lecho: las piedras que quedan en el agua dicen dónde hace espuma.
	_lecho_bajo()
	_ribera_enfrente()
	_agua("agua_quebrada", "quebrada", rel._norte)
	_agua("agua_enfrente", "enfrente", rel._sector_enfrente)
	_agua("agua_bajo", "bajo", rel._sector_bajo)
	_agua("agua_monte", "monte", rel._sector_bajo)
	_alcantarilla()
	_palos_colgados()
	_sonar()
	if j.nico and j.nico.has_signal("pisada"):
		j.nico.pisada.connect(_pisada)
	crecida = 0.0
	_pintar(true)


## El eje de un tramo, cada `paso` metros como mucho: [{p, t, l, s, w}] con el punto, el rumbo aguas
## abajo, el costado (hacia la orilla izquierda de quien baja: en el bajo, el este), los metros recorridos
## y el medio ancho del agua.
func _eje(tramo: Vector2, paso: float) -> Array:
	var eje: PackedVector2Array = Relieve._eje
	var salida: Array = []
	var s := 0.0
	for i in eje.size() - 1:
		var a := eje[i]
		var b := eje[i + 1]
		var largo := a.distance_to(b)
		var n := maxi(1, ceili(largo / paso))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			if p.y >= tramo.x - .01 and p.y <= tramo.y + .01:
				salida.append({"p": p, "s": s + largo * k / n})
		s += largo
	if eje[-1].y <= tramo.y + .01:
		salida.append({"p": eje[-1], "s": s})
	for i in salida.size():
		var antes: Vector2 = salida[maxi(i - 1, 0)].p
		var despues: Vector2 = salida[mini(i + 1, salida.size() - 1)].p
		var t := (despues - antes).normalized()
		salida[i]["t"] = t
		salida[i]["l"] = t.orthogonal()
		salida[i]["w"] = Relieve.medio_cauce(salida[i].p.y)
	# Cuánto dobla: positivo si dobla hacia `l` (ese lado es el de adentro del meandro).
	for i in salida.size():
		var antes: Vector2 = salida[maxi(i - 4, 0)].t
		var despues: Vector2 = salida[mini(i + 4, salida.size() - 1)].t
		salida[i]["dobla"] = clampf((despues - antes).dot(salida[i].l) * 1.6, -1.0, 1.0)
	return salida


## El punto del eje de un tramo más cercano a esa Z.
func _en_z(tramo: String, z: float) -> Dictionary:
	var eje: Array = _ejes[tramo]
	var mejor: Dictionary = eje[0]
	for m: Dictionary in eje:
		if absf(m.p.y - z) < absf(mejor.p.y - z):
			mejor = m
	return mejor


## La altura de lo que hay debajo del agua en el punto: en el bajo y en la quebrada, la malla del terreno;
## enfrente, la ribera; en el monte, el piso de siempre.
func _fondo(tramo: String, m: Dictionary, o: float) -> float:
	var q: Vector2 = m.p + m.l * o
	match tramo:
		"enfrente":
			return _perfil_ribera(m, o).x
		"monte":
			return -.09
	return rel.suelo(q.x, q.y) - Relieve.HUNDIDO


## La cota del agua de un tramo en un punto de su eje (sin la crecida).
func _cota(tramo: String, m: Dictionary) -> float:
	match tramo:
		"quebrada":
			var alto := -INF
			for o in [-m.w, 0.0, m.w]:
				var q: Vector2 = m.p + m.l * o
				alto = maxf(alto, rel.suelo(q.x, q.y))
			return alto + .08
		"enfrente":
			return NIVEL_ENFRENTE
		"monte":
			return -.03
	return Relieve.nivel_agua(m.p.y)


## Una cinta de agua: por cada punto del eje, una fila de vértices de orilla a orilla (y un poco más: la
## orilla la corta el lecho). Cada vértice lleva en el color lo hondo, la espuma, lo rápido y cuánto se ve,
## en UV los metros (a lo ancho y a lo largo) y en UV2 cuánto tiene de remanso.
func _agua(nombre: String, tramo: String, padre: Node3D) -> void:
	var eje: Array = _ejes[tramo]
	var columnas: Array = [-1.0, -.6, -.25, 0.0, .25, .6, 1.0]
	var afuera: Array = [.3, .6]
	if tramo in ["quebrada", "monte"]:
		columnas = [-1.0, -.5, 0.0, .5, 1.0]
		afuera = [.5 if tramo == "monte" else .3]
	var ancho := columnas.size() + afuera.size() * 2
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var co := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var indices := PackedInt32Array()
	var base := INF
	for m: Dictionary in eje:
		base = minf(base, _cota(tramo, m))
	for i in eje.size():
		var m: Dictionary = eje[i]
		var z: float = m.p.y
		var w: float = m.w
		var cota := _cota(tramo, m)
		var manso := 0.0
		var rapido := .7
		var hondura := .55
		var brota := 0.0
		match tramo:
			"quebrada":
				rapido = 1.0
				hondura = .35
				brota = .34
			"enfrente":
				rapido = .6
				hondura = .5
			"monte":
				manso = smoothstep(MONTE.x, 26.0, z)
				rapido = lerpf(.6, .1, manso)
				hondura = lerpf(.6, 1.0, manso)
				w += .6 * smoothstep(42.0, 48.0, z)
			_:
				var olla := 1.0 - smoothstep(1.2, 3.6, absf(z + 4.4))
				var vado := 1.0 - smoothstep(.6, 2.0, absf(z - .6))
				hondura = lerpf(lerpf(.55, 1.0, olla), .25, vado)
				rapido = lerpf(lerpf(.7, .3, olla), 1.0, vado)
				# El vado es una corredera: el agua pasa baja sobre los rodados y se pone blanca.
				brota = .38 * vado + .75 * (1.0 - smoothstep(0.0, 1.6, z - BAJO.x))
		if tramo == "enfrente":
			var vado := 1.0 - smoothstep(.6, 2.2, absf(z + 65.0))
			hondura = lerpf(hondura, .25, vado)
			rapido = lerpf(rapido, 1.0, vado)
			brota = .4 * vado + .5 * smoothstep(1.4, 0.0, ENFRENTE.y - z)
		# El medio ancho de cada lado: en el bajo, hasta donde de verdad se pisa agua (en_agua), que en las
		# vueltas y donde el cauce se ensancha no es el mismo de un lado y del otro.
		var anchos := [w, w]
		if tramo == "bajo":
			anchos = [_orilla(m, -1.0), _orilla(m, 1.0)]
		var fila: Array = []
		for o: float in afuera:
			fila.push_front([-(anchos[0] + o), anchos[0]])
		for c: float in columnas:
			var de_lado: float = anchos[0] if c < 0.0 else anchos[1]
			fila.append([c * de_lado, de_lado])
		for o: float in afuera:
			fila.append([anchos[1] + o, anchos[1]])
		for par: Array in fila:
			var o: float = par[0]
			var w_lado: float = par[1]
			var q: Vector2 = m.p + m.l * o
			var lejos := absf(o) / w_lado
			var hondo := cota - _fondo(tramo, m, o)
			# Cuánto se ve: nada donde el lecho la tapa, y de a poco hacia la orilla.
			var se_ve := smoothstep(0.0, .06, hondo) * (1.0 - smoothstep(w_lado, w_lado + afuera[-1], absf(o)) * .999)
			if tramo == "quebrada":
				se_ve = 1.0 - smoothstep(.85, 1.0 + afuera[-1] / w_lado, lejos)
			var centro := pow(clampf(1.0 - lejos, 0.0, 1.0), .7)
			var espuma := maxf(brota * (.75 + .25 * centro), _espuma(m, q))
			# Una puntilla de espuma en la orilla del agua rápida.
			espuma = maxf(espuma, .16 * rapido * smoothstep(.8, 1.0, lejos) * (1.0 - manso))
			v.append(Vector3(q.x, cota - base, q.y))
			nr.append(Vector3.UP)
			co.append(Color(hondura * (.12 + .88 * centro), espuma, rapido, se_ve))
			uv.append(Vector2(o, m.s))
			uv2.append(Vector2(manso, 0.0))
		if i > 0:
			var a := (i - 1) * ancho
			for k in ancho - 1:
				indices.append_array([a + k, a + ancho + k + 1, a + ancho + k, a + k, a + k + 1, a + ancho + k + 1])
			rel.metros.agua += eje[i].p.distance_to(eje[i - 1].p)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nr
	arr[Mesh.ARRAY_COLOR] = co
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = indices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = malla
	n.material_override = material
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position.y = base
	n.set_meta("base", base)
	padre.add_child(n)
	aguas[nombre] = n


## Hasta dónde llega el agua desde el eje hacia un lado (-1 o 1), en metros: donde en_agua deja de valer.
func _orilla(m: Dictionary, lado: float) -> float:
	var d := .2
	while d < 4.5:
		var q: Vector2 = m.p + m.l * (d * lado)
		if q.y > Relieve.ALCANTARILLA.y and Relieve.a_cauce(q.x, q.y) >= Relieve.medio_cauce(q.y):
			break
		if q.y <= Relieve.ALCANTARILLA.y and d >= float(m.w):
			break
		d += .1
	return d


## La espuma que le toca al punto por las piedras que tiene aguas arriba: la estela de cada una.
func _espuma(m: Dictionary, q: Vector2) -> float:
	var total := 0.0
	for b: Vector4 in _brotes:
		var r := Vector2(q.x - b.x, q.y - b.y)
		if r.length_squared() > 16.0:
			continue
		var abajo: float = r.dot(m.t)
		var costado: float = r.dot(m.l)
		var estela := exp(-costado * costado / (b.z * b.z * .55))
		estela *= smoothstep(-b.z * .7, b.z * .2, abajo) * (1.0 - smoothstep(b.z * .6, b.z * 4.5, abajo))
		total = maxf(total, b.w * estela)
	return total


# --- El lecho ---


func _abrir() -> void:
	_v = PackedVector3Array()
	_nr = PackedVector3Array()
	_co = PackedColorArray()


func _cerrar(nombre: String, padre: Node3D) -> MeshInstance3D:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	# Alfa cero, como el terreno del relieve: toma su relleno del sol bajo (relieve._rellenar).
	for i in _co.size():
		_co[i].a = 0.0
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_NORMAL] = _nr
	arr[Mesh.ARRAY_COLOR] = _co
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = malla
	n.material_override = af._material_pueblo()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(n)
	return n


## Un triángulo visto desde afuera en sentido antihorario (a, b, c), con una sola normal: facetado.
func _cara(a: Vector3, b: Vector3, c: Vector3, tono: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	_v.append_array([a, c, b])
	_nr.append_array([n, n, n])
	_co.append_array([tono, tono, tono])


func _cuadro(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tono: Color) -> void:
	_cara(a, b, c, tono)
	_cara(a, c, d, tono)


const OCTA := [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
const OCTA_CARAS := [[2, 4, 0], [2, 0, 5], [2, 5, 1], [2, 1, 4], [3, 0, 4], [3, 5, 0], [3, 1, 5], [3, 4, 1]]


## Un canto rodado: un octaedro aplastado, liso.
func _rodado(centro: Vector3, tam: Vector3, giro: float, tono: Color) -> void:
	var base := Basis(Vector3.UP, giro)
	for cara in OCTA_CARAS:
		for k in [0, 2, 1]:
			var dir: Vector3 = OCTA[cara[k]]
			_v.append(centro + base * (dir * tam * .5))
			# La normal, casi para arriba: se alumbra como el piso donde está apoyado, no a contraluz.
			_nr.append((base * (dir / tam)).normalized().lerp(Vector3.UP, .75).normalized())
			_co.append(tono * (1.06 if dir.y > 0.0 else .92))
	rodados += 1


## Una piedra: el octaedro partido una vez y abollado, con las caras planas. `mojada` es la altura hasta
## donde queda oscura (la línea del agua).
func _roca(centro: Vector3, tam: Vector3, base: Basis, tono: Color, mojada := -INF) -> void:
	var bollos := {}
	var punto := func(dir: Vector3) -> Vector3:
		var clave := Vector3i((dir * 100.0).round())
		if not bollos.has(clave):
			bollos[clave] = azar.randf_range(.82, 1.08)
		var radio: float = bollos[clave]
		return centro + base * (dir * radio * tam * .5)
	for cara in OCTA_CARAS:
		var a: Vector3 = OCTA[cara[0]]
		var b: Vector3 = OCTA[cara[1]]
		var c: Vector3 = OCTA[cara[2]]
		var ab := (a + b).normalized()
		var bc := (b + c).normalized()
		var ca := (c + a).normalized()
		for tri in [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]:
			var p0: Vector3 = punto.call(tri[0])
			var p1: Vector3 = punto.call(tri[1])
			var p2: Vector3 = punto.call(tri[2])
			var n := (p1 - p0).cross(p2 - p0).normalized()
			var cara_tono := tono * (.86 + .2 * maxf(n.y, 0.0) + azar.randf_range(-.03, .03))
			if (p0.y + p1.y + p2.y) / 3.0 < mojada:
				cara_tono = cara_tono * .58
			_cara(p0, p1, p2, cara_tono)


## Pone una piedra de una tabla (ROCAS_*) y devuelve su centro. Las que quedan en el agua anotan su
## espuma; las grandes de la orilla frenan.
func _piedra(tramo: String, fila: Array, solida: Callable) -> void:
	var m := _en_z(tramo, fila[0])
	var lado: float = fila[1]
	var ancho: float = fila[2]
	var q: Vector2 = m.p + m.l * lado * float(m.w)
	var en_el_agua := absf(lado) < 1.0 + ancho * .5 / float(m.w)
	var alto: float = ancho * float(fila[3])
	var tam := Vector3(ancho, alto, ancho * azar.randf_range(.72, 1.0))
	var piso := _fondo(tramo, m, lado * float(m.w))
	var techo := Relieve.techo(q.x, q.y, ancho * .5)
	if piso + alto * .8 > techo - .3 or Relieve.PASILLO_AUTO.has_point(q) or Relieve.CRUCE_IRMA.has_point(q):
		return
	var centro := Vector3(q.x, piso + alto * .28, q.y)
	var base := (
		Basis(Vector3.UP, azar.randf() * TAU)
		* Basis(Vector3.RIGHT, azar.randf_range(-.16, .16))
		* Basis(Vector3.BACK, azar.randf_range(-.16, .16))
	)
	var cota := _cota(tramo, m)
	_roca(centro, tam, base, GRANITO[azar.randi() % GRANITO.size()], cota + .05 if en_el_agua else -INF)
	rocas.append([centro, tam, en_el_agua])
	if en_el_agua and absf(lado) < 1.05:
		_brotes.append(Vector4(q.x, q.y, ancho * .7, clampf(.45 + ancho * .5, 0.0, .9)))
	if ancho >= .7:
		solida.call(centro, tam * Vector3(.8, 1.0, .8), base)


## El lecho del bajo: el canto rodado de las barras y del fondo, las piedras, las de cruzar el vado y la
## barranca de la orilla este. Una sola malla, con el material del terreno.
func _lecho_bajo() -> void:
	_abrir()
	var solida := func(centro: Vector3, tam: Vector3, base: Basis) -> void:
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = tam
		col.shape = forma
		col.transform = Transform3D(Basis(Vector3.UP, base.get_euler().y), centro)
		rel._cuerpo.add_child(col)
	for fila in ROCAS_BAJO:
		_piedra("bajo", fila, solida)
	_piedras_de_cruzar(0, Relieve.nivel_agua(VADOS[0][0].y))
	_sembrar_rodados("bajo", 20.0)
	_barranca()
	_cerrar("arroyo_lecho", rel._sector_bajo)


## Las piedras chatas de un vado: asoman un palmo del agua, una cada paso.
func _piedras_de_cruzar(cual: int, cota: float) -> void:
	var vado: Array = VADOS[cual]
	var n: int = int(vado[2]) * 2 + 1
	var todos := pasos()
	var desde := 0
	for k in cual:
		desde += int(VADOS[k][2]) * 2 + 1
	for k in n:
		var q := todos[desde + k]
		var ancho := azar.randf_range(.74, .9)
		var tam := Vector3(ancho, .3, ancho * azar.randf_range(.78, .95))
		var centro := Vector3(q.x, cota + .11 - tam.y * .5, q.y)
		_roca(centro, tam, Basis(Vector3.UP, azar.randf() * TAU), GRANITO[k % GRANITO.size()] * 1.05, cota + .04)
		_brotes.append(Vector4(q.x, q.y, .5, .6))


## Canto rodado a lo largo de un tramo: en las barras secas de las orillas, en la orilla mojada y, más
## ralo, en el fondo. `por_metro` es cuántos por metro de cauce.
func _sembrar_rodados(tramo: String, por_metro: float) -> void:
	var eje: Array = _ejes[tramo]
	var largo: float = eje[-1].s - eje[0].s
	for k in int(largo * por_metro):
		var m: Dictionary = eje[azar.randi() % eje.size()]
		var z: float = m.p.y
		var w: float = m.w
		var lecho := Relieve.medio_lecho(z) if tramo == "bajo" else w + 1.6
		var corredera := 0.0
		for vado in VADOS:
			corredera = maxf(corredera, 1.0 - smoothstep(1.0, 2.6, m.p.distance_to(vado[0])))
		# Dos de cada tres en las barras; el resto, en el agua (en la corredera del vado, casi todos).
		var en_el_agua := azar.randf() < lerpf(.3, .75, corredera)
		var d := azar.randf_range(0.0, w) if en_el_agua else azar.randf_range(w - .1, lecho + .9)
		var o := d * (1.0 if azar.randf() < .5 else -1.0) + azar.randf_range(-.2, .2)
		var q: Vector2 = m.p + m.l * o
		if tramo == "bajo" and Relieve.a_cauce(q.x, q.y) > lecho + 1.2:
			continue
		var grande := azar.randf() < lerpf(.08, .3, corredera)
		var ancho := azar.randf_range(.2, .34) if grande else azar.randf_range(.07, .19)
		var tam := Vector3(ancho, ancho * azar.randf_range(.38, .6), ancho * azar.randf_range(.62, 1.0))
		var piso := _fondo(tramo, m, o)
		var tono: Color = RODADOS[azar.randi() % RODADOS.size()] * azar.randf_range(.9, 1.08)
		var cota := _cota(tramo, m)
		if piso < cota + .03:
			tono = tono * .7
		var centro := Vector3(q.x, piso + tam.y * .22, q.y)
		if grande:
			_roca(centro, tam, Basis(Vector3.UP, azar.randf() * TAU), tono)
			rodados += 1
		else:
			_rodado(centro, tam, azar.randf() * TAU, tono)
		if corredera > .5 and grande and piso < cota:
			_brotes.append(Vector4(q.x, q.y, .3, .5))


## La barranca de la orilla este del bajo: donde no hay playa ni baja una huella, la terraza termina en un
## corte de tierra de medio metro, con el pasto encima. Tiene cuerpo: se baja de un paso, no se sube.
func _barranca() -> void:
	var eje: Array = _ejes.bajo
	var cortes: Array = []
	for m: Dictionary in eje:
		var z: float = m.p.y
		var lecho := Relieve.medio_lecho(z)
		var arriba: Vector2 = m.p + m.l * (lecho + Relieve.RAMPA + .45)
		var labio: Vector2 = m.p + m.l * (lecho + Relieve.RAMPA * .2 + .12 * Relieve.ondas(z * 3.1, 7.0))
		var libre := z > BAJO.x + 1.2 and z < 10.6
		for playa in Relieve.PLAYAS:
			if Vector2(labio.x - playa.x, labio.y - playa.y).length() < playa.z + 1.2:
				libre = false
		for paseo in [Relieve.A_LA_PLAYITA, Relieve.AL_RINCON, Relieve.BAJADA, Relieve.VUELTA]:
			if Relieve.a_linea(labio.x, labio.y, paseo) < 2.0 or Relieve.a_linea(arriba.x, arriba.y, paseo) < 1.2:
				libre = false
		var techo: float = rel.suelo(arriba.x, arriba.y) - Relieve.HUNDIDO
		var pie: float = rel.suelo(labio.x, labio.y) - Relieve.HUNDIDO
		cortes.append({"ok": libre and techo - pie > .42, "arriba": arriba, "labio": labio, "techo": techo, "pie": pie})
	# Cada corrida de puntos libres es un paño de barranca; en las puntas se funde con la falda.
	var i := 0
	while i < cortes.size():
		if not cortes[i].ok:
			i += 1
			continue
		var fin := i
		while fin + 1 < cortes.size() and cortes[fin + 1].ok:
			fin += 1
		if fin - i >= 6:
			_paño_de_barranca(cortes.slice(i, fin + 1))
		i = fin + 1


func _paño_de_barranca(cortes: Array) -> void:
	var n := cortes.size()
	var filas: Array = []
	for k in n:
		var c: Dictionary = cortes[k]
		# En las dos puntas el labio se retira hacia la terraza: la barranca nace de la falda.
		var punta := smoothstep(0.0, 4.0, float(mini(k, n - 1 - k)))
		var labio: Vector2 = (c.arriba as Vector2).lerp(c.labio, punta)
		var techo: float = c.techo - .02
		var pie: float = rel.suelo(labio.x, labio.y) - Relieve.HUNDIDO
		var afuera: Vector2 = (labio - (c.arriba as Vector2)).normalized()
		(
			filas
			. append(
				{
					"arriba": Vector3(c.arriba.x, techo - .03, c.arriba.y),
					"labio": Vector3(labio.x, techo - .06, labio.y),
					"medio": Vector3(labio.x + afuera.x * .05, lerpf(pie, techo, .68), labio.y + afuera.y * .05),
					"pie": Vector3(labio.x + afuera.x * .16, pie - .12, labio.y + afuera.y * .16),
				}
			)
		)
	var medio: Dictionary = filas[n / 2]
	barrancas.append([medio.labio, medio.arriba, medio.pie])
	for k in n - 1:
		var a: Dictionary = filas[k]
		var b: Dictionary = filas[k + 1]
		# La tapa lleva el tono del terreno que tiene debajo: es el mismo pasto, que llega hasta el corte.
		var pasto: Color = rel._tinte(a.arriba.x, a.arriba.z, 1.0, true)
		_cuadro(a.arriba, a.labio, b.labio, b.arriba, pasto)
		_cuadro(a.labio, a.medio, b.medio, b.labio, HUMUS * (1.0 + .12 * Relieve.ondas(a.labio.z * 4.0, 1.0)))
		_cuadro(a.medio, a.pie, b.pie, b.medio, TIERRA * (1.0 + .1 * Relieve.ondas(a.labio.z * 2.3, 4.0)))
		barranca += Vector2(a.labio.x, a.labio.z).distance_to(Vector2(b.labio.x, b.labio.z))
	# El cuerpo: una caja cada metro y pico, del labio hacia la terraza, con la tapa a la altura del pasto.
	var paso := 3
	var desde := 0
	while desde < n - 1:
		var a: Dictionary = filas[desde]
		var b: Dictionary = filas[mini(desde + paso, n - 1)]
		var la := Vector2(a.labio.x, a.labio.z)
		var lb := Vector2(b.labio.x, b.labio.z)
		var ta := Vector2(a.arriba.x, a.arriba.z)
		var tb := Vector2(b.arriba.x, b.arriba.z)
		var fondo := minf(la.distance_to(ta), lb.distance_to(tb))
		var alto := maxf(a.labio.y - a.pie.y, b.labio.y - b.pie.y)
		if fondo > .5 and alto > .3:
			var largo := la.distance_to(lb)
			var adentro := ((ta + tb) * .5 - (la + lb) * .5).normalized()
			var centro := (la + lb) * .5 + adentro * fondo * .5
			var col := CollisionShape3D.new()
			var forma := BoxShape3D.new()
			forma.size = Vector3(fondo, 1.2, largo + .1)
			col.shape = forma
			col.position = Vector3(centro.x, minf(a.labio.y, b.labio.y) - .6, centro.y)
			col.rotation.y = atan2((lb - la).x, (lb - la).y)
			rel._cuerpo.add_child(col)
		desde += paso


## El perfil de la ribera de enfrente a `o` metros del eje: (altura, de qué está hecha: 0 el lecho, 1 la
## orilla mojada, 2 los rodados, 3 la tierra de la barranquita, 4 el pasto de la ribera, 5 el campo).
## Del lado de adentro del meandro la barra de rodados es ancha y tendida; del de afuera, corta y alta.
func _nodos_ribera(m: Dictionary, lado: float) -> Array:
	var w: float = m.w
	var dobla: float = m.dobla * lado
	var adentro := maxf(dobla, 0.0)
	var afuera := maxf(-dobla, 0.0)
	var barra := lerpf(1.3, 3.4, adentro) * lerpf(1.0, .5, afuera)
	var tope := lerpf(.17, .13, adentro) + .15 * afuera
	var borde: float = 4.2 + .9 * Relieve.ondas(m.p.x * 2.3 + lado * 5.0, m.p.y * 2.3)
	borde = maxf(borde, w + barra + 1.4) + 1.2 * adentro
	return [
		Vector3(0.0, .015, 0),
		Vector3(w * .6, .02, 0),
		Vector3(w, .035, 1),
		Vector3(w + .35, .085, 1 if afuera < .3 else 3),
		Vector3(w + barra, tope, 2 if afuera < .3 else 3),
		Vector3(w + barra + lerpf(1.3, .5, afuera), .1, 4),
		Vector3(borde, .012, 5),
	]


func _perfil_ribera(m: Dictionary, o: float) -> Vector2:
	var nodos := _nodos_ribera(m, 1.0 if o >= 0.0 else -1.0)
	var d := absf(o)
	for k in nodos.size() - 1:
		if d <= nodos[k + 1].x:
			var u := inverse_lerp(nodos[k].x, nodos[k + 1].x, d)
			return Vector2(lerpf(nodos[k].y, nodos[k + 1].y, u), nodos[k].z)
	return Vector2(.012, 5)


func _tono_ribera(tipo: int, q: Vector2) -> Color:
	var onda := .5 + .5 * Relieve.ondas(q.x * 3.1, q.y * 3.1)
	match tipo:
		0:
			return FONDO
		1:
			return MOJADO
		2:
			return Color(RODADOS[0]).lerp(RODADOS[1], onda * .6)
		3:
			return TIERRA.lerp(HUMUS, onda * .4)
		4:
			return Relieve.PASTO_SECO.lerp(Relieve.PASTO, .3 + .4 * onda)
	return Relieve.PASTO.lerp(Relieve.PASTO_SECO, .25)


## La ribera del arroyo de enfrente: el campo es llano y no se cava, así que el cauce es una malla apoyada
## encima, de un palmo de alto: el lecho, las orillas, la barra de rodados y la franja sin arar. Lleva
## también sus piedras, las de cruzar el vado y el canto rodado. Sigue visible desde el playón.
func _ribera_enfrente() -> void:
	_abrir()
	var eje: Array = _ejes.enfrente
	var filas: Array = []
	for m: Dictionary in eje:
		var fila: Array = []
		for lado: float in [-1.0, 1.0]:
			var nodos := _nodos_ribera(m, lado)
			var de_un_lado: Array = []
			for k in nodos.size():
				if lado > 0.0 and k == 0:
					continue
				var q: Vector2 = m.p + m.l * (nodos[k].x * lado)
				de_un_lado.append([Vector3(q.x, nodos[k].y, q.y), _tono_ribera(int(nodos[k].z), q)])
			if lado < 0.0:
				de_un_lado.reverse()
			fila.append_array(de_un_lado)
		filas.append(fila)
	# Liso y con el color por vértice: los tonos se funden de una franja a la otra.
	for i in filas.size() - 1:
		var a: Array = filas[i]
		var b: Array = filas[i + 1]
		for k in a.size() - 1:
			for tri in [[a[k], b[k + 1], b[k]], [a[k], a[k + 1], b[k + 1]]]:
				var n := ((tri[2][0] - tri[0][0]) as Vector3).cross(tri[1][0] - tri[0][0]).normalized()
				for punto in tri:
					_v.append(punto[0])
					_nr.append(n.lerp(Vector3.UP, .6).normalized())
					_co.append(punto[1])
	var solida := func(centro: Vector3, tam: Vector3, base: Basis) -> void: af._solido(centro, tam, base.get_euler().y)
	for fila in ROCAS_ENFRENTE:
		_piedra("enfrente", fila, solida)
	_piedras_de_cruzar(1, NIVEL_ENFRENTE)
	_sembrar_rodados("enfrente", 9.0)
	_cerrar("ribera_enfrente", rel._norte)


# --- La alcantarilla ---


## Dos cabeceras de hormigón blanqueado, una en cada banquina: los dos caños, las alas, la losa donde cae
## el agua y la baranda de caños contra el asfalto. Es lo que anuncia el arroyo desde el playón y desde la
## ruta. Tienen cuerpo: ni la cabecera ni la baranda se atraviesan.
func _alcantarilla() -> void:
	var x: float = Relieve.ALCANTARILLA_X
	for lado: float in [-1.0, 1.0]:
		var z: float = Relieve.ALCANTARILLA.x + .5 if lado < 0.0 else Relieve.ALCANTARILLA.y - .5
		# La cabecera, con su remate, y los dos caños: bocas oscuras con el aro de hormigón.
		af._p(Vector3(x, .5, z), Vector3(4.8, 1.1, .4), HORMIGON)
		af._p(Vector3(x, 1.08, z), Vector3(5.0, .1, .52), "#d6d3c8")
		# Las bocas miran hacia afuera: al norte, por donde entra el agua; al sur, por donde sale.
		for boca: float in [-.62, .62]:
			af._p(Vector3(x + boca, .36, z + lado * .2), Vector3(1.0, .82, .06), MANCHA)
			af._p(Vector3(x + boca, .33, z + lado * .22), Vector3(.84, .66, .08), BOCA)
			# El chorreado: la marca oscura que deja el agua debajo de cada caño.
			af._p(Vector3(x + boca, .02, z + lado * .215), Vector3(.7, .12, .07), "#6e7168")
		af._muro(Vector2(x - 2.4, z), Vector2(x + 2.4, z))
		for ala: float in [-1.0, 1.0]:
			af._p(
				Vector3(x + ala * 2.9, .3, z + lado * .5),
				Vector3(1.6, .7, .3),
				HORMIGON,
				Basis(Vector3.UP, -ala * lado * .9)
			)
		# La losa de la salida (al sur): el agua cae del caño y se abre.
		if lado > 0.0:
			af._p(Vector3(x, -.02, z + .95), Vector3(3.4, .1, 1.7), "#b4b1a4")
		# La baranda, contra el asfalto: postes blancos y dos caños.
		var borde := -27.9 if lado < 0.0 else -18.1
		for poste: float in [-3.4, -1.7, 0.0, 1.7, 3.4]:
			af._p(Vector3(x + poste, .45, borde), Vector3(.14, 1.0, .14), "#d8d5c8")
		for alto: float in [.55, .9]:
			af._p(Vector3(x, alto, borde), Vector3(7.0, .07, .07), "#d8d5c8")
		af._muro(Vector2(x - 3.5, borde), Vector2(x + 3.5, borde))


## Donde los dos alambrados de la banquina cruzan el agua, la compuerta de palos: una fila de palos
## colgados de los hilos, atados con un travesaño, que tapa el hueco por donde se iría la hacienda.
func _palos_colgados() -> void:
	for cruce in [["enfrente", -31.5], ["bajo", -16.6]]:
		var m := _en_z(cruce[0], cruce[1])
		var z: float = cruce[1]
		var medio: float = m.p.x
		for k in range(-3, 4):
			var x := medio + k * .31 + azar.randf_range(-.05, .05)
			var largo := azar.randf_range(.5, .62)
			var arriba := Vector3(x, .66, z)
			var abajo := Vector3(x + azar.randf_range(-.04, .04), .66 - largo, z + azar.randf_range(-.07, .07))
			af._t3(arriba, abajo, azar.randf_range(.035, .05), "#5d4f3f" if k % 2 else "#6b5a45")
		af._t3(Vector3(medio - 1.08, .4, z + .03), Vector3(medio + 1.08, .37, z + .03), .03, "#54483a")


# --- El agua que cambia: la hora y la lluvia ---


static func sombreador() -> Shader:
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// El color lleva: r lo hondo, g la espuma, b lo rápido, a cuánto se ve. UV: metros a lo ancho y a lo largo.
uniform vec3 hondo : source_color = vec3(0.16, 0.27, 0.24);
uniform vec3 claro : source_color = vec3(0.43, 0.5, 0.41);
uniform vec3 remanso : source_color = vec3(0.18, 0.24, 0.21);
uniform vec3 cielo_remanso : source_color = vec3(0.5, 0.6, 0.68);
uniform vec3 cielo : source_color = vec3(0.66, 0.75, 0.81);
uniform vec3 espuma : source_color = vec3(0.87, 0.89, 0.87);
uniform float corre = 0.6;
uniform float crecida = 0.0;
uniform float brillo = 0.8;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying float manso;
void vertex() {
	manso = UV2.x;
}
void fragment() {
	float rapido = COLOR.b;
	float t = TIME * corre;
	// Tres capas del mismo ruido, estiradas a lo largo, que bajan con la corriente a distinto paso.
	float a = texture(ruido, vec2(UV.x * 0.31, (UV.y - t) * 0.085)).r;
	float b = texture(ruido, vec2(UV.x * 0.74 + 0.37, (UV.y - t * 1.35) * 0.21)).r;
	float c = texture(ruido, vec2(UV.x * 3.1 + 0.11, (UV.y - t * 0.9) * 1.15)).r;
	float fuerza = mix(0.06, 0.24, rapido) * (1.0 - 0.75 * manso);
	vec3 n = normalize(vec3((a - b) * fuerza * 2.0, 1.0, (a + b - 1.0) * fuerza * 2.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// Sin reflejo de verdad: a ras del agua se ve el cielo, y la corriente lo corta en vetas.
	float mira = 1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0);
	// En el remanso, el brillo del agua quieta del tajamar (el de laguna.gd): la boca no se distingue.
	float rasante = mix(0.1 + 0.9 * pow(mira, 1.8), pow(mira, 3.0), manso);
	vec3 agua = mix(mix(claro, hondo, COLOR.r), remanso, manso);
	agua *= 1.0 + (a * b - 0.25) * 0.6 * rapido * (1.0 - manso);
	vec3 color = mix(agua, mix(cielo, cielo_remanso, manso), rasante * mix(0.5, 0.75, manso));
	// La espuma: donde brota (una piedra, el vado, un salto) y, con el arroyo crecido, motas en lo rápido.
	float grano = c * 0.78 + b * 0.22;
	float umbral = 1.02 - COLOR.g * 0.75 - crecida * 0.07 * rapido;
	float blanca = smoothstep(umbral - 0.12, umbral + 0.05, grano) * (1.0 - manso);
	ALBEDO = mix(color, espuma, blanca * 0.82);
	// Lo que el agua devuelve del cielo no lo alumbra el sol: brilla lo que brilla el cielo de esa hora.
	EMISSION = cielo * rasante * brillo * (1.0 - manso) * (1.0 - blanca);
	ROUGHNESS = mix(0.06, 0.7, blanca);
	METALLIC = 0.12 * (1.0 - blanca);
	SPECULAR = 0.55;
	// En lo bajo se ve el lecho; lo hondo, el remanso y lo que refleja el cielo tapan.
	float tapa = mix(mix(0.34, 0.9, COLOR.r) + rasante * 0.55, 1.0, manso) + blanca * 0.5 + crecida * 0.25;
	ALPHA = clamp(COLOR.a * tapa, 0.0, 1.0);
}"""
	return _sombreador


## El ruido de la corriente: una textura chica que se repite sin costura, hecha una vez.
func _textura_ruido() -> ImageTexture:
	var ruido := FastNoiseLite.new()
	ruido.seed = 4107
	ruido.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido.frequency = .045
	ruido.fractal_octaves = 3
	var img := ruido.get_seamless_image(128, 128)
	img.convert(Image.FORMAT_L8)
	# Estirada de punta a punta: el sombreador cuenta con todo el rango.
	var bajo := 1.0
	var alto := 0.0
	for y in 128:
		for x in 128:
			var v := img.get_pixel(x, y).r
			bajo = minf(bajo, v)
			alto = maxf(alto, v)
	for y in 128:
		for x in 128:
			var v := inverse_lerp(bajo, alto, img.get_pixel(x, y).r)
			img.set_pixel(x, y, Color(v, v, v))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Pone en el sombreador y en las cintas lo que cambió: la hora (el color del agua y el del cielo que
## devuelve) y la crecida (la altura, la velocidad, lo turbio). Con `todo`, aunque no haya cambiado.
func _pintar(todo := false) -> void:
	var caserio = j.afueras.caserio if j and j.afueras else null
	var noche: float = snappedf(caserio._noche(), .02) if caserio else 0.0
	# El cielo que devuelve es el del día: el horizonte y el fondo del ánimo de luz en curso. Y lo oscuro
	# de la imagen, lo que dice ese ánimo (al atardecer el pueblo ya prendió las luces y todavía es de día).
	var luz = j.desvio.luz if j and j.get("desvio") and j.desvio else null
	var animo = luz.get("_actual") if luz else null
	var aspecto = luz.get("_aspecto") if luz else null
	if aspecto is Vector2 and j.desvio.activo:
		noche = snappedf(aspecto.x, .02)
	var cielo := CIELO_DIA.lerp(CIELO_NOCHE, noche)
	if animo is Array and animo.size() > 1 and animo[0] is Color and animo[1] is Color:
		# Con el sol alto, el azul de arriba; con el sol bajo, el horizonte encendido.
		var sol_alto := smoothstep(5.0, 35.0, float(animo[6])) if animo.size() > 6 else 1.0
		cielo = (animo[0] as Color).lerp(animo[1], lerpf(.55, .12, sol_alto)).lerp(Color.WHITE, .22 * (1.0 - noche))
	# Con el sol bajo el agua toma el color del cielo: no queda oscura contra la orilla encendida.
	var tinte_cielo := 0.0
	if animo is Array and animo.size() > 6:
		tinte_cielo = .4 * (1.0 - smoothstep(5.0, 35.0, float(animo[6]))) * (1.0 - noche)
	var crece := snappedf(crecida, .01)
	# El remanso lleva la hora del tajamar (tajamar.gd la saca de las luces del pueblo), no la de la imagen.
	var hora_tajamar: float = snappedf(caserio._noche(), .02) if caserio else noche
	var igual := noche == _noche and hora_tajamar == _hora_tajamar and crece == _crecida_puesta
	if not todo and igual and cielo.is_equal_approx(_cielo_puesto):
		return
	_noche = noche
	_hora_tajamar = hora_tajamar
	_crecida_puesta = crece
	_cielo_puesto = cielo
	var hondo := HONDO_DIA.lerp(HONDO_NOCHE, noche).lerp(cielo * .7, tinte_cielo)
	var claro := CLARO_DIA.lerp(CLARO_NOCHE, noche).lerp(cielo, tinte_cielo)
	var turbia := TURBIA.lerp(TURBIA * .2, noche)
	material.set_shader_parameter("hondo", hondo.lerp(turbia * .7, crece * .7))
	material.set_shader_parameter("claro", claro.lerp(turbia, crece * .8))
	material.set_shader_parameter("remanso", Tajamar.AGUA_DIA.lerp(Tajamar.AGUA_NOCHE, hora_tajamar))
	material.set_shader_parameter("cielo_remanso", Tajamar.CIELO_DIA.lerp(Tajamar.CIELO_NOCHE, hora_tajamar))
	material.set_shader_parameter("cielo", cielo)
	material.set_shader_parameter("espuma", ESPUMA)
	material.set_shader_parameter("corre", lerpf(.55, 1.15, crece))
	material.set_shader_parameter("crecida", crece)
	for nombre in aguas:
		var n: MeshInstance3D = aguas[nombre]
		var sube := SUBE if nombre in ["agua_bajo", "agua_enfrente"] else SUBE * .4
		n.position.y = float(n.get_meta("base")) + sube * crece


## La crecida sigue a la lluvia: sube en medio minuto de aguacero y baja en dos. Con el arroyo lejos (sus
## dos sectores apagados) se pone de una: nadie lo ve crecer de golpe.
func _crecer(dt: float) -> void:
	if _meta_crecida >= 0.0 or j.clima == null:
		return
	var meta := smoothstep(.25, .8, j.clima.intensidad)
	if not (j.cercania.activo("bajo") or j.cercania.activo("arroyo_enfrente")):
		crecida = meta
	else:
		crecida = move_toward(crecida, meta, dt / (30.0 if meta > crecida else 120.0))


# --- El sonido ---


func _sonar() -> void:
	var s = j.sonido
	if s == null or not s.has_method("_clip"):
		return
	for tramo in ["bajo", "enfrente"]:
		var f := _fuente("amb_arroyo_corre", true)
		f.set_meta("tramo", tramo)
		_corre.append(f)
	for salto in SALTOS:
		var f := _fuente("amb_arroyo_salto", true)
		f.position = salto[0]
		_salto.append(f)
	for k in VOCES:
		var f := _fuente("amb_rana0", false)
		f.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_voces.append(f)
	for fila in CORO:
		var p: Vector2 = fila[0]
		var cada: Vector2 = CADA[fila[1]]
		_coro.append(
			{
				"p": Vector3(p.x, rel.suelo(p.x, p.y) + .15, p.y),
				"id": fila[1],
				"susto": 0.0,
				"t": azar.randf_range(0.0, cada.y),
				"voz": null
			}
		)


## Una fuente del arroyo. El volumen lo pone avanzar() con la distancia (nivel()): el motor no atenúa.
func _fuente(id: String, lazo: bool) -> AudioStreamPlayer3D:
	var s = j.sonido
	var f := AudioStreamPlayer3D.new()
	f.bus = s.canal_de(id)
	f.stream = s._clip(id, lazo)
	f.volume_db = -80.0
	f.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	f.max_distance = 0.0
	f.attenuation_filter_cutoff_hz = 6100.0
	f.attenuation_filter_db = -12.0
	f.panning_strength = s.get("_paneo") if s.get("_paneo") != null else 1.0
	add_child(f)
	return f


func _process(dt: float) -> void:
	_t += dt
	if _t < .066 or j == null or material == null:
		return
	avanzar(_t)
	_t = 0.0


## Un paso del arroyo: la crecida, los colores (dos veces por segundo) y lo que suena.
func avanzar(dt: float) -> void:
	_crecer(dt)
	_t_luz -= dt
	if _t_luz <= 0.0:
		_t_luz = .5
		_pintar()
	if _corre.is_empty() or j.sonido == null:
		return
	_reloj += dt
	var oyente: Vector3 = j.sonido._oyente()
	_escuchar(dt, oyente)
	_cantar(dt, oyente)


## El punto del agua de un tramo más cercano a quien escucha.
func cerca_de(tramo: String, oyente: Vector3) -> Vector3:
	var mejor := Vector3.INF
	var lejos := INF
	for m: Dictionary in _ejes[tramo]:
		var d := Vector2(m.p.x - oyente.x, m.p.y - oyente.z).length_squared()
		if d < lejos:
			lejos = d
			mejor = Vector3(m.p.x, .1, m.p.y)
	return mejor


## La veda de la música (musica.vedar: una aparición de la culpa): lo que hay es silencio, también acá.
func vedado() -> bool:
	return j.get("musica") != null and j.musica != null and j.musica.vedada


## Cuánto deja oír el lugar y el momento, de 0 a 1: nada al sur de CALLA_Z, un resto durante el silencio
## del campo y menos mientras alguien habla o se lee.
func permiso(oyente: Vector3) -> float:
	var s = j.sonido
	var campo = s.get("campo") if s else null
	var calma: float = campo.calma if campo else 1.0
	if (campo and campo.callado()) or vedado():
		calma = minf(calma, .3)
	var deja := 1.0 - smoothstep(CALLA_Z, CALLA_Z + CALLA_EN, oyente.z)
	deja *= lerpf(RESTO_SILENCIO, 1.0, smoothstep(.3, 1.0, calma))
	return deja * lerpf(1.0, BAJA_HABLANDO, _habla)


func _escuchar(dt: float, oyente: Vector3) -> void:
	var s = j.sonido
	var hablando: bool = j.ui.modo != "" or j.lectura != ""
	_habla = move_toward(_habla, 1.0 if hablando else 0.0, dt * 3.0)
	var deja := permiso(oyente)
	var mas := 1.0 + .6 * crecida
	oido.corre = 0.0
	oido.salto = 0.0
	for f in _corre:
		var punto := cerca_de(f.get_meta("tramo"), oyente)
		var fuerza := nivel(punto.distance_to(oyente)) * deja * mas
		# La fuente sigue a quien escucha por el cauce, sin saltos: el paneo no pega tirones.
		f.position = punto if f.position.distance_to(punto) > 20.0 else f.position.move_toward(punto, dt * 14.0)
		_volumen(f, s.GAIN.get("amb_arroyo_corre", -18.0), fuerza, lerpf(1.0, .93, crecida))
		oido.corre = maxf(oido.corre, fuerza)
	for i in _salto.size():
		var salto: Array = SALTOS[i]
		var fuerza: float = nivel((salto[0] as Vector3).distance_to(oyente), salto[1]) * float(salto[2]) * deja * mas
		_volumen(_salto[i], s.GAIN.get("amb_arroyo_salto", -20.0), fuerza, 1.0)
		oido.salto = maxf(oido.salto, fuerza)


## Pone el volumen de un lazo; lo arranca cuando se empieza a oír y lo corta cuando deja de oírse.
func _volumen(f: AudioStreamPlayer3D, db: float, fuerza: float, tono: float) -> void:
	if fuerza < .004:
		if f.playing:
			f.stop()
		return
	f.volume_db = db + linear_to_db(fuerza)
	f.pitch_scale = tono
	if not f.playing:
		f.play(azar.randf_range(0.0, 3.0))


## El coro de la noche. Cada lugar canta por su cuenta; el que tiene a Nico encima se calla.
func _cantar(dt: float, oyente: Vector3) -> void:
	var s = j.sonido
	var campo = s.get("campo")
	var nico: Vector3 = j.nico.global_position
	var anda := _antes != Vector3.INF and nico.distance_to(_antes) > dt * .4
	_antes = nico
	# De noche es cuando la imagen es de noche o cuando el pueblo ya prendió las luces (el atardecer): en el
	# apagón no hay una luz prendida y es de noche igual.
	var caserio = j.afueras.caserio
	var noche: float = smoothstep(.35, .8, maxf(_noche, caserio._noche() if caserio else 0.0))
	var callado: bool = (campo != null and campo.callado()) or vedado()
	if callado:
		for f in _voces:
			f.stop()
			f.set_meta("fin", 0.0)
	var puede := noche > 0.0 and not callado and _habla < .5 and oyente.z < CALLA_Z + CALLA_EN
	var tenso: bool = campo != null and campo.estado(j) == "tenso"
	oido.cantan = 0
	oido.callados = 0
	for lugar: Dictionary in _coro:
		var p: Vector3 = lugar.p
		var d := Vector2(p.x - nico.x, p.z - nico.z).length()
		if d < ENCIMA or (d < ESPANTA and anda):
			lugar.susto = azar.randf_range(VUELVE.x, VUELVE.y)
			var voz = lugar.voz
			if voz != null and float(voz.get_meta("fin", 0.0)) > _reloj and voz.get_meta("lugar") == p:
				voz.stop()
				voz.set_meta("fin", 0.0)
		elif lugar.susto > 0.0:
			lugar.susto -= dt
		if lugar.susto > 0.0:
			oido.callados += 1
			continue
		if not puede or p.distance_to(oyente) > 60.0:
			continue
		oido.cantan += 1
		# Con el campo tenso canta la mitad: los silencios largos pesan más que cualquier ruido.
		lugar.t -= dt * noche * (.5 if tenso else 1.0)
		if lugar.t > 0.0:
			continue
		var cada: Vector2 = CADA[lugar.id]
		lugar.t = azar.randf_range(cada.x, cada.y)
		lugar.voz = _voz(lugar.id, p)


## Una voz del coro en `p`, si hay una libre.
func _voz(id: String, p: Vector3) -> AudioStreamPlayer3D:
	var s = j.sonido
	for f in _voces:
		if float(f.get_meta("fin", 0.0)) > _reloj:
			continue
		var radio: float = s.RADIOS.get(id, 6.0)
		f.stop()
		f.stream = s._clip(id)
		f.volume_db = s.GAIN.get(id, -20.0)
		f.max_db = f.volume_db
		f.unit_size = radio
		f.max_distance = radio * 7.0
		f.pitch_scale = azar.randf_range(.94, 1.06)
		f.position = p
		f.set_meta("lugar", p)
		f.set_meta("fin", _reloj + f.stream.get_length() / f.pitch_scale + .3)
		f.play()
		cantos += 1
		return f
	return null


## Cada paso en el agua suena a charco (lo pone audio.superficie) y, si hay persecución, Julián lo oye.
func _pisada() -> void:
	var n: Vector3 = j.nico.position
	if not en_agua(n):
		return
	chapoteos += 1
	if j.get("persecucion") and j.persecucion and j.persecucion.has_method("ruido"):
		j.persecucion.ruido(n, .6)


## Para la prueba y el panel: cuánto hay de cada cosa.
func cuenta() -> Dictionary:
	var en_el_agua := 0
	for r in rocas:
		if r[2]:
			en_el_agua += 1
	return {
		"rocas": rocas.size(),
		"en_el_agua": en_el_agua,
		"rodados": rodados,
		"barranca": barranca,
		"pasos": pasos().size(),
		"fuentes": _corre.size() + _salto.size() + _voces.size(),
	}
