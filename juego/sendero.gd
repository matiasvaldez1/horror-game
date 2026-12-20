extends RefCounted
## El piso del fondo: el sendero gastado, la huella vieja medio tapada, la tierra pelada del claro y la de la
## entrada. Lo arma afueras.gd (_fondo) en una sola malla con el material del pueblo, sin sombra y sin cuerpo:
## la colisión sigue siendo el piso plano de afueras.
##
## No hay cintas ni placas. Un campo de desgaste (`desgaste(p)`, de 0 a 1) dice cuánto se pisó cada punto: la
## malla es una grilla que sube un centímetro sobre el pastizal donde hay tierra y se hunde debajo donde no,
## así que el borde es el corte de la grilla con el piso y sale roto, con mordidas de pasto y manchones ralos
## en el medio. Encima van la hojarasca, las ramitas, las raíces que cruzan y alguna piedra, en la misma malla.
## El pasto del fondo esquiva lo que está pisado y se achica cerca (afueras._pasto_armar); las matitas del
## medio salen de `matas`.
const Fondo = preload("res://fondo.gd")

## Lado de la grilla, en metros.
const PASO := .2
## Alturas: hundida (pasto), arriba (tierra) y lo que baja una huella marcada. El pastizal está a -0,09 y el
## rastro de Chiquito a -0,068: la tierra queda entre los dos.
const HONDO := -.112
const ALTO := -.075
const SURCO := .005
## Medio ancho de las dos huellas de pisada, a cada lado del eje.
const PISADA := .27
## El claro: centro y radios de la tierra pelada (la tierra que se escarba es de fondo.gd y va encima).
const CLARO := Vector2(-6.0, 44.6)
const CLARO_RADIO := Vector2(3.9, 2.9)
## La entrada pisada detrás de la tranquerita.
const ENTRADA := Vector2(5.7, 11.7)
const ENTRADA_RADIO := Vector2(1.5, 2.0)
const ENTRADA_GIRO := .2
## Tonos de la tierra: polvo, más clara al sol, húmeda; la huella, el borde manchado de pasto y la vieja.
const POLVO := Color("#4b483b")
const CLARA := Color("#5c5747")
const HUMEDA := Color("#38322a")
const HUELLA := Color("#2e2922")
const MANCHADA := Color("#3a3c2b")
const VIEJA := Color("#423f30")
const HOJAS := ["#4f4330", "#463a2a", "#5a5038", "#3d3427", "#474a33", "#5e5640"]
const RAMA := ["#4a3f33", "#5a5044", "#3d332a"]
const RAIZ := "#3a2e24"
const PIEDRA := ["#6b665c", "#5a564e", "#77705f"]

## Matitas para el medio del sendero: [Vector2, alto]. Las siembra afueras con su pasto.
var matas: Array = []
var _sendero: Array[Vector2] = []
var _vieja: Array[Vector2] = []
var _borde := FastNoiseLite.new()
var _parche := FastNoiseLite.new()
var _tono := FastNoiseLite.new()
var _ancho := FastNoiseLite.new()
var _azar := RandomNumberGenerator.new()


func _init():
	for p in Fondo.SENDERO:
		_sendero.append(Vector2(p.x, p.z))
	for p in Fondo.HUELLA_VIEJA:
		_vieja.append(Vector2(p.x, p.z))
	_borde.seed = 2611
	_borde.frequency = 1.1
	_borde.fractal_octaves = 2
	_parche.seed = 818
	_parche.frequency = .42
	_tono.seed = 4402
	_tono.frequency = .23
	_ancho.seed = 95
	_ancho.frequency = .09
	_azar.seed = 1511


## Cuánto se pisó el punto: 0 es pasto, 1 tierra pelada.
func desgaste(p: Vector2) -> float:
	return _campo(p).x


## [desgaste, huella marcada, cuánto es de la vieja, cuánto es del claro].
func _campo(p: Vector2) -> Vector4:
	var borde := _borde.get_noise_2dv(p)
	var parche := _parche.get_noise_2dv(p)
	var ancho := _ancho.get_noise_2dv(p)
	# El sendero: más ancho en la boca y en la bifurcación, donde se duda.
	var s := _cerca(p, _sendero)
	var abre := 1.0 - smoothstep(1.5, 4.5, p.distance_to(Vector2(Fondo.BIFURCACION.x, Fondo.BIFURCACION.z)))
	var medio := .6 + .24 * ancho + .3 * abre
	var w_s := 1.0 - smoothstep(medio - .3, medio + .22, s.x + .24 * borde)
	# Al final se pierde en el barro de la orilla (tajamar.gd).
	w_s *= smoothstep(-49.5, -46.5, p.x) if p.y > 50.0 else 1.0
	# Pasto ralo en el lomo del medio y algún manchón en cualquier lado.
	var lomo := 1.0 - smoothstep(.05, .2, absf(s.y))
	w_s *= 1.0 - .8 * lomo * smoothstep(.05, .4, parche)
	w_s *= 1.0 - .55 * smoothstep(.42, .7, -parche)
	# Las dos huellas de pisada; una se marca más que la otra, y se turnan.
	var lado := signf(s.y) * _ancho.get_noise_2d(p.y * 3.0, p.x * 3.0)
	var huella := (1.0 - smoothstep(.06, .19, absf(absf(s.y) - PISADA))) * (.55 + .45 * lado) * w_s
	# La huella vieja de la leña: angosta, a pedazos y con el pasto encima.
	var v := _cerca(p, _vieja)
	var w_v := 1.0 - smoothstep(.36 + .12 * ancho - .22, .36 + .12 * ancho + .16, v.x + .26 * borde)
	w_v *= .65 + .35 * smoothstep(-.35, .25, _tono.get_noise_2d(p.x * 2.6, p.y * 2.6))
	w_v *= 1.0 - .55 * smoothstep(.05, .45, parche)
	w_v = minf(w_v, .8)
	# El claro: tierra pelada con los bordes rotos y manchones de pasto, salvo donde está la tierra.
	var q := (p - CLARO) / CLARO_RADIO
	var w_c := 1.0 - smoothstep(.72, 1.02, q.length() + .2 * borde + .08 * ancho)
	w_c *= 1.0 - .6 * smoothstep(.4, .7, parche) * smoothstep(.25, .6, q.length())
	var t := Vector2(Fondo.TIERRA.x, Fondo.TIERRA.z)
	w_c = maxf(w_c, 1.0 - smoothstep(1.4, 2.0, p.distance_to(t) + .2 * borde))
	# La entrada, pisada contra la tranquerita.
	var e := (p - ENTRADA).rotated(-ENTRADA_GIRO) / ENTRADA_RADIO
	var w_e := 1.0 - smoothstep(.7, 1.05, e.length() + .16 * borde)
	var w := maxf(maxf(w_s, w_v), maxf(w_c, w_e))
	return Vector4(w, huella if w_s >= w - .01 else 0.0, w_v / maxf(w, .001), w_c / maxf(w, .001))


## Distancia a la tira y de qué lado del eje: [distancia, lateral con signo].
func _cerca(q: Vector2, puntos: Array[Vector2]) -> Vector2:
	var mejor := Vector2(INF, 0)
	for i in puntos.size() - 1:
		var a := puntos[i]
		var b := puntos[i + 1]
		var c := Geometry2D.get_closest_point_to_segment(q, a, b)
		var d := q.distance_to(c)
		if d < mejor.x:
			mejor = Vector2(d, signf((b - a).cross(q - a)) * d)
	return mejor


## Si vale la pena mirar la celda gruesa: algo pisado puede caer a menos de `margen` metros.
func _cerca_de_algo(q: Vector2, margen: float) -> bool:
	if _cerca(q, _sendero).x < 1.4 + margen or _cerca(q, _vieja).x < .8 + margen:
		return true
	if ((q - CLARO) / CLARO_RADIO).length() < 1.2 + margen / 2.9:
		return true
	return q.distance_to(ENTRADA) < 2.4 + margen


func _color(p: Vector2, c: Vector4) -> Color:
	var n := _tono.get_noise_2dv(p)
	var fino := _borde.get_noise_2d(p.x * 3.1, p.y * 3.1)
	var col := POLVO.lerp(CLARA, smoothstep(.0, .5, n)).lerp(HUMEDA, smoothstep(.0, .55, -n))
	col = col.lerp(HUMEDA, .25 * smoothstep(.2, .6, fino))
	col = col.lerp(VIEJA, c.z * .8)
	col = col.lerp(HUMEDA, c.w * .3)
	col = col.lerp(HUELLA, c.y * .8)
	return col.lerp(MANCHADA, (1.0 - smoothstep(.45, .85, c.x)) * .75)


func armar(material: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_grilla(st)
	_encima(st)
	st.index()
	var m := MeshInstance3D.new()
	m.name = "sendero_fondo"
	m.mesh = st.commit()
	m.material_override = material
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## La grilla del piso, sólo en las celdas gruesas (de 2 m) que tocan algo pisado.
func _grilla(st: SurfaceTool):
	var caja := Rect2(-50.5, 8.6, 60.5, 49.0)
	var grueso := 2.0
	var por := int(grueso / PASO)
	var puntos := {}
	for gx in ceili(caja.size.x / grueso):
		for gz in ceili(caja.size.y / grueso):
			var centro := caja.position + Vector2(gx + .5, gz + .5) * grueso
			if not _cerca_de_algo(centro, 1.5):
				continue
			for ix in por:
				for iz in por:
					var i := Vector2i(gx * por + ix, gz * por + iz)
					var esq := [i, i + Vector2i(1, 0), i + Vector2i(0, 1), i + Vector2i(1, 1)]
					var hay := false
					for k in esq:
						if not puntos.has(k):
							var p: Vector2 = caja.position + Vector2(k) * PASO
							puntos[k] = [p, _campo(p)]
						if puntos[k][1].x > .3:
							hay = true
					if not hay:
						continue
					for k in [esq[0], esq[1], esq[2], esq[1], esq[3], esq[2]]:
						var p: Vector2 = puntos[k][0]
						var c: Vector4 = puntos[k][1]
						var y := lerpf(HONDO, ALTO, smoothstep(.25, .55, c.x)) - SURCO * c.y
						st.set_color(_color(p, c))
						st.set_normal(Vector3.UP)
						st.add_vertex(Vector3(p.x, y, p.y))
	# Matitas: donde el pasto resiste adentro de lo pisado.
	for k in puntos:
		var c: Vector4 = puntos[k][1]
		if c.x > .08 and c.x < .32 and _cerca(puntos[k][0], _sendero).x < 1.0 and _azar.randf() < .16:
			var p: Vector2 = puntos[k][0] + Vector2(_azar.randf_range(-.1, .1), _azar.randf_range(-.1, .1))
			matas.append([p, _azar.randf_range(.18, .42)])


## Hojarasca, ramitas, raíces y piedras: sobre la tierra y su borde.
func _encima(st: SurfaceTool):
	var caja := Rect2(-49.0, 9.0, 58.0, 48.0)
	var hechas := 0
	var intentos := 0
	while hechas < 1500 and intentos < 50000:
		intentos += 1
		var p := caja.position + Vector2(_azar.randf() * caja.size.x, _azar.randf() * caja.size.y)
		if not _cerca_de_algo(p, 0.0):
			continue
		var c := _campo(p)
		# Más en el borde, en la vieja y en el claro; poca en el medio pisado.
		var quiere := smoothstep(.2, .45, c.x) * (1.0 - .7 * smoothstep(.75, 1.0, c.x) * (1.0 - c.z) * (1.0 - c.w))
		quiere *= .6 + .8 * c.z + .4 * c.w
		if _azar.randf() > quiere:
			continue
		hechas += 1
		var y := lerpf(HONDO, ALTO, smoothstep(.25, .55, c.x)) - SURCO * c.y
		var tam := _azar.randf_range(.05, .1)
		var giro := Basis(Vector3.UP, _azar.randf() * TAU) * Basis(Vector3.RIGHT, _azar.randf_range(-.35, .35))
		var tono := Color(HOJAS[_azar.randi() % HOJAS.size()]) * _azar.randf_range(.75, 1.0)
		_hoja(st, Vector3(p.x, maxf(y, -.088) + .005, p.y), Vector2(tam * .6, tam), giro, tono)
	# Ramitas sueltas.
	hechas = 0
	while hechas < 90:
		var p := caja.position + Vector2(_azar.randf() * caja.size.x, _azar.randf() * caja.size.y)
		if not _cerca_de_algo(p, 0.0) or desgaste(p) < .35:
			continue
		hechas += 1
		var largo := _azar.randf_range(.2, .7)
		var base := Basis(Vector3.UP, _azar.randf() * TAU) * Basis(Vector3.RIGHT, _azar.randf_range(-.06, .06))
		var d := _azar.randf_range(.012, .025)
		_caja(st, Vector3(p.x, ALTO + d * .3, p.y), Vector3(d, d, largo), Color(RAMA[hechas % 3]), base)
	# Raíces que cruzan el sendero: de un costado al otro, medio enterradas, en tres tramos que se tuercen.
	var tramos := [0.08, .2, .31, .38, .52, .6, .71, .8, .9]
	for f in tramos:
		var p := _sobre(_sendero, f)
		var rumbo: float = p[1] + PI / 2 + _azar.randf_range(-.6, .6)
		var largo := _azar.randf_range(1.6, 2.6)
		var grueso := _azar.randf_range(.045, .075)
		var a := Vector2(p[0]) - Vector2(sin(rumbo), cos(rumbo)) * largo * .5
		for k in 3:
			rumbo += _azar.randf_range(-.3, .3)
			var b := a + Vector2(sin(rumbo), cos(rumbo)) * largo / 3.0
			var m := (a + b) * .5
			var base := Basis(Vector3.UP, rumbo)
			var tono := Color(RAIZ) * _azar.randf_range(.85, 1.15)
			_caja(
				st,
				Vector3(m.x, ALTO + grueso * .15, m.y),
				Vector3(grueso, grueso * .6, a.distance_to(b) + .05),
				tono,
				base
			)
			grueso *= .78
			a = b
	# Piedras, medio enterradas: más en la vieja y en las orillas.
	hechas = 0
	while hechas < 55:
		var p := caja.position + Vector2(_azar.randf() * caja.size.x, _azar.randf() * caja.size.y)
		if not _cerca_de_algo(p, 0.0):
			continue
		var w := desgaste(p)
		if w < .3 or w > .9 and _azar.randf() < .7:
			continue
		hechas += 1
		var t := _azar.randf_range(.06, .22)
		var base := (
			Basis(Vector3.UP, _azar.randf() * TAU)
			* Basis(Vector3.RIGHT, _azar.randf_range(-.25, .25))
			* Basis(Vector3.FORWARD, _azar.randf_range(-.25, .25))
		)
		var tam := Vector3(t, t * _azar.randf_range(.35, .6), t * _azar.randf_range(.6, 1.0))
		var tono := Color(PIEDRA[hechas % 3]) * _azar.randf_range(.85, 1.1)
		_caja(st, Vector3(p.x, ALTO + tam.y * .15, p.y), tam, tono, base)


## Un punto a la fracción `f` del largo de la tira: [Vector2, rumbo].
func _sobre(puntos: Array[Vector2], f: float) -> Array:
	var total := 0.0
	for i in puntos.size() - 1:
		total += puntos[i].distance_to(puntos[i + 1])
	var falta := total * f
	for i in puntos.size() - 1:
		var a := puntos[i]
		var b := puntos[i + 1]
		var largo := a.distance_to(b)
		if falta <= largo:
			return [a.lerp(b, falta / largo), atan2(b.x - a.x, b.y - a.y)]
		falta -= largo
	return [puntos[-1], 0.0]


func _hoja(st: SurfaceTool, pos: Vector3, tam: Vector2, base: Basis, tono: Color):
	var esq := [
		Vector3(-tam.x, 0, -tam.y), Vector3(tam.x, 0, -tam.y), Vector3(tam.x, 0, tam.y), Vector3(-tam.x, 0, tam.y)
	]
	for i in [0, 1, 3, 1, 2, 3]:
		st.set_color(tono)
		st.set_normal(base * Vector3.UP)
		st.add_vertex(pos + base * (esq[i] * .5))


func _caja(st: SurfaceTool, pos: Vector3, tam: Vector3, tono: Color, base: Basis):
	var h := tam * .5
	# Cinco caras: la de abajo no se ve nunca.
	var caras := [
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK],
		[Vector3.RIGHT, Vector3.BACK, Vector3.UP],
		[Vector3.LEFT, Vector3.FORWARD, Vector3.UP],
		[Vector3.BACK, Vector3.LEFT, Vector3.UP],
		[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP],
	]
	for cara in caras:
		var n: Vector3 = cara[0]
		var u: Vector3 = cara[1]
		var v: Vector3 = cara[2]
		var c := n * h
		var esq := [c - u * h - v * h, c + u * h - v * h, c + u * h + v * h, c - u * h + v * h]
		var orden := [0, 1, 2, 0, 2, 3] if u.cross(v).dot(n) < 0 else [0, 2, 1, 0, 3, 2]
		for i in orden:
			st.set_color(tono)
			st.set_normal(base * n)
			st.add_vertex(pos + base * esq[i])
