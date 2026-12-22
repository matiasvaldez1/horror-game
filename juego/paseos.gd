extends Node3D
## Los paseos de la 4.1: lo que hace que valga la pena caminar el campo del oeste y la orilla del arroyo.
## Viste las huellas y los sitios que dejó la forma (relieve.gd, docs/diseno/RELIEVE-4.1.md §4 y §5) y no
## cambia ni una altura:
##   el portillo, con su hoja de tablas (se abre con la tecla o empujándola al pasar: no frena a nadie),
##     su cartel y la herradura del poste;
##   la huella, con su piso (tierra en el medio, pasto pisado en los bordes), piedras al costado, escalones
##     de palo donde se empina y estacas de punta blanca que se ven de noche;
##   el poste de los carteles en la bifurcación (MIRADOR, ARROYO) y el de la vega (ESTACIÓN);
##   arriba, el banco de tronco que mira a la estación, a la ruta y a la banquina de enfrente, y el mojón;
##   en la vega, el bebedero bajo el sauce, la piedra de la playita y el esquinero con la marca;
##   la pirca vieja que baja por la cara norte, caída a trechos;
##   enfrente, el arado junto al arroyo y la tranquera de alambre donde termina la huella.
## Los seis hallazgos son cosas del campo: Nico las mira, dice una línea y las anota en «Cosas mías».
## Ninguno es un rastro: las dos capas de sustos son de los días (acecho.gd y culpa.gd).
## Lo que se guarda va en datos.paseos, con la partida. Con `-- --sin-paseos` no se arma nada y el portillo
## queda como lo dejó el relieve.
const Copy = preload("res://copy.gd")
const Relieve = preload("res://relieve.gd")
const POSTE_VUELTA := Vector2(-79.4, -9.9)
const Datos = preload("res://paseos_datos.gd")
## Los que cuentan, en el orden en que se suelen encontrar.
## Los minutos, desde el martes a las 00:00, en que empieza el sábado.
const SABADO := 4 * 1440
const HALLAZGOS := ["herradura", "nido", "mojon", "bebedero", "marca", "arado"]
## El portillo: la bisagra en el poste sur, la hoja hasta el poste norte y cuánto se abre (radianes).
const BISAGRA := Vector3(-18.0, 0, .88)
const LARGO_HOJA := 2.74
const APERTURA := 1.75
## Los asientos: id → [x, z, hacia dónde mira (x, z), altura de los ojos].
const ASIENTOS := {
	"pa_banco": [Vector2(-65.9, 2.6), Vector2(-4, -14), 1.2],
	"pa_piedra": [Vector2(-84.3, -5.7), Vector2(-91.5, -4.0), 1.05],
}
## Dónde está cada hallazgo: (x, z).
const SITIOS := {
	"herradura": Vector2(-17.9, 1.0),
	"nido": Vector2(-29.8, .3),
	"mojon": Vector2(-65.7, 5.2),
	"bebedero": Vector2(-79.4, 3.1),
	"marca": Vector2(-77.5, 10.8),
	"arado": Vector2(-66.1, -52.9),
}
## La tranquera de alambre donde termina la huella de enfrente: sobre el alambrado del fondo, de qué X a
## qué X.
const TRANQUERA := Vector3(-87.5, -84.11, -74.92)
## La pirca vieja, que cruza el lomo por la silleta, de la barranca del sur a la vuelta: (x, z). Entre
## tramo y tramo queda un paso; por el primero pasa la huella.
const PIRCA := [
	[Vector2(-49.9, 4.2), Vector2(-49.7, .9)],
	[Vector2(-49.5, -2.0), Vector2(-49.1, -4.6)],
	[Vector2(-48.9, -6.0), Vector2(-48.5, -8.3)],
]
## La cinta de la huella va esto por encima del terreno.
const ALZA := .035
const MADERA := "#6a5a45"
const MADERA_VIEJA := "#7d7466"
const TABLA := "#8a8171"
const BANCO := "#9a9080"
const CAL := "#d9d5c6"
const HIERRO := "#3c322c"
const OXIDO := "#6e3d24"
const HERRUMBRE := "#8a4f2e"
const CEMENTO := "#a8a395"
const BARRO := "#9a7654"
const TIERRA := Color(.6, .5, .37)
const PISADO := Color(.5, .46, .28)

## Lo que dice cada hallazgo: [prompt, lo que dice Nico].
var TEXTOS := {
	"herradura": [Copy.t("paseos.accion.herradura"), Copy.t("paseos.herradura")],
	"nido": [Copy.t("paseos.accion.nido"), Copy.t("paseos.nido")],
	"mojon": [Copy.t("paseos.accion.mojon"), Copy.t("paseos.mojon")],
	"bebedero": [Copy.t("paseos.accion.bebedero"), Copy.t("paseos.bebedero")],
	"marca": [Copy.t("paseos.accion.marca"), Copy.t("paseos.marca")],
	"arado": [Copy.t("paseos.accion.arado"), Copy.t("paseos.arado")],
}
## Lo que dice Nico contra los límites del campo del oeste, por lo que se ve en cada tramo.
var BORDES := {
	"barranca": Copy.t("paseos.borde_barranca"),
	"pirca": Copy.t("paseos.borde_pirca"),
	"alambrado": Copy.t("paseos.borde_alambrado"),
	"peña": Copy.t("paseos.borde_pena"),
}
var j
var g
var af
var r
var azar := RandomNumberGenerator.new()
## Lo que se puso: [nombre, pie, alto, radio]. La prueba mira que nada corte una visual.
var piezas: Array = []
## Lo que no entró por cortar una visual o caer en un lugar vedado: [nombre, punto, motivo].
var vedadas: Array = []
## Las zonas de uso, por id sin prefijo.
var zonas := {}
## El portillo: abierto o cerrado, la hoja, su giro y adónde va.
var abierto := false
var hoja: Node3D
var cinta: MeshInstance3D
var _giro := 0.0
var _meta := 0.0
var _sueltos := {}
var _partida
var _t := 0.0
var _pulso := 0.0
var _avisos := {}
var _todos := -1.0
var _cuerpo: StaticBody3D


## Si los paseos se arman: hay relieve y nadie pidió el mundo sin vestir.
static func pedidos() -> bool:
	return Relieve.activo and not "--sin-paseos" in OS.get_cmdline_user_args()


func montar(afueras) -> void:
	af = afueras
	j = af.j
	g = af.g
	r = af.relieve
	name = "paseos"
	azar.seed = 4102
	_cuerpo = r._cuerpo
	_portillo()
	_carteles()
	_huellas()
	_mirador()
	_vega()
	_pirca_vieja()
	_enfrente()
	set_process(false)


# --- Dónde se apoya cada cosa ---


## El piso en el punto: la malla del relieve donde la hay y el piso de siempre en lo llano.
func pie(x: float, z: float) -> Vector3:
	return Vector3(x, r.suelo(x, z) - Relieve.HUNDIDO if Relieve.a_lo_llano(x, z) > 0.0 else 0.0, z)


## Anota una pieza de `alto` metros y `radio` de ancho en el punto. Devuelve falso (y no la anota) si
## cortaría una visual, la fuga del auto gris, su pasillo o el cruce de doña Irma.
func _cabe(nombre: String, x: float, z: float, alto: float, radio := .15) -> bool:
	var p := Vector2(x, z)
	var motivo: String = r.tapa(p, alto, radio)
	if Relieve.PASILLO_AUTO.has_point(p):
		motivo = "el pasillo del auto gris"
	elif Relieve.CRUCE_IRMA.has_point(p):
		motivo = "el cruce de doña Irma"
	if motivo != "":
		vedadas.append([nombre, p, motivo])
		return false
	piezas.append([nombre, pie(x, z), alto, radio])
	return true


## Una caja apoyada en el terreno: `sobre` es la altura de su centro sobre el piso del punto.
func _caja(x: float, z: float, sobre: float, size: Vector3, color: String, base := Basis.IDENTITY) -> void:
	af._p(pie(x, z) + Vector3.UP * sobre, size, color, base)


## Algo que frena, en el cuerpo del campo del oeste (sale de la física con su sector) o en el de afueras.
func _solido(centro: Vector3, size: Vector3, yaw := 0.0) -> void:
	if not Relieve.CAMPO.has_point(Vector2(centro.x, centro.z)):
		af._solido(centro, size, yaw)
		return
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = size
	col.shape = forma
	col.position = centro
	col.rotation.y = yaw
	_cuerpo.add_child(col)


func _zona(id: String, pos: Vector3, size: Vector3, prompt: String, padre: Node3D = null) -> Area3D:
	var a: Area3D = g.action(padre if padre else self, pos, size, "pa_" + id, prompt)
	zonas[id] = a
	return a


func _tono(color: String, de := .9, a := 1.08) -> String:
	var c := Color(color) * azar.randf_range(de, a)
	c.a = 1.0
	return "#" + c.to_html(false)


# --- El portillo ---


## Los dos postes (los del relieve), la huella pisada del lado del playón, la hoja de tablas con su cartel
## y la herradura clavada en el poste. La hoja no tiene cuerpo: se abre sola al empujarla.
func _portillo() -> void:
	for z in [Relieve.PORTILLO_Z.x, Relieve.PORTILLO_Z.y]:
		af._p(Vector3(-18, .78, z), Vector3(.17, 1.62, .17), Relieve.PALO)
		piezas.append(["poste del portillo", Vector3(-18, 0, z), 1.6, .1])
	af._p(Vector3(-17.2, -.03, Relieve.PORTILLO.y), Vector3(1.8, .05, 1.6), "#" + Relieve.HUELLA.to_html(false))
	hoja = Node3D.new()
	hoja.name = "portillo_hoja"
	hoja.position = BISAGRA
	add_child(hoja)
	# La hoja sale de la bisagra hacia -Z: cerrada, cruza el hueco hasta el poste norte.
	for z in [-.06, -LARGO_HOJA + .04]:
		g.box(hoja, Vector3(0, .64, z), Vector3(.07, 1.14, .09), MADERA)
	for y in [.2, .48, .76, 1.04]:
		g.box(hoja, Vector3(0, y, -LARGO_HOJA * .5), Vector3(.03, .11, LARGO_HOJA - .06), TABLA)
	var tirante: MeshInstance3D = g.box(hoja, Vector3(.03, .62, -LARGO_HOJA * .5), Vector3(.026, .09, 2.78), MADERA)
	tirante.rotation.x = atan2(.84, 2.62)
	# La vuelta de alambre que la tiene contra el poste y las dos bisagras.
	g.box(hoja, Vector3(0, .98, -LARGO_HOJA + .01), Vector3(.022, .2, .13), "#6f7070")
	for y in [.3, .96]:
		g.box(hoja, Vector3(0, y, .02), Vector3(.09, .05, .1), HIERRO)
	# El cartel, del lado del playón.
	g.box(hoja, Vector3(.03, .9, -LARGO_HOJA * .5), Vector3(.022, .22, .98), CAL)
	var letras: Label3D = g.label(
		hoja, Copy.t("paseos.cartel.portillo"), Vector3(.046, .9, -LARGO_HOJA * .5), .84, "#2b2a26", PI * .5
	)
	letras.visibility_range_end = af.RANGO_LETRAS
	g.fundir(hoja, [], 64.0)
	for m in hoja.get_children():
		if m is MeshInstance3D:
			m.visibility_range_end = 90.0
	_zona(
		"portillo",
		Vector3(0, .7, -LARGO_HOJA * .5),
		Vector3(.4, 1.3, 2.0),
		Copy.t("paseos.accion.portillo_abrir"),
		hoja
	)
	# La herradura, con las puntas para abajo, en la cara que da al playón del poste de la bisagra: el del
	# sur, el más lejano de la banquina de enfrente (quien se arrima a mirarla no espanta al auto gris).
	var h := Vector3(SITIOS.herradura.x, 1.36, SITIOS.herradura.y)
	af._p(h + Vector3(0, .07, 0), Vector3(.03, .045, .17), HERRUMBRE)
	for lado in [-1.0, 1.0]:
		af._p(h + Vector3(0, -.01, lado * .066), Vector3(.03, .15, .045), HERRUMBRE, Basis(Vector3(1, 0, 0), lado * .1))
	_zona("herradura", h + Vector3(.1, 0, 0), Vector3(.3, .4, .4), TEXTOS.herradura[0])


## Abre o cierra la hoja. `lado` dice para dónde se abre: 1 hacia el campo, -1 hacia el playón.
func portillo(valor: bool, lado := 1.0, callado := false) -> void:
	if valor == abierto:
		return
	abierto = valor
	_meta = APERTURA * lado if valor else 0.0
	zonas.portillo.set_meta(
		"prompt", Copy.t("paseos.accion.portillo_cerrar") if valor else Copy.t("paseos.accion.portillo_abrir")
	)
	_anotar("portillo", valor)
	if callado:
		_giro = _meta
		hoja.rotation.y = _giro
		return
	j.sonido.play_fx("alambre", BISAGRA + Vector3(0, 1.0, -LARGO_HOJA))
	set_process(true)


## De qué lado de la hoja está Nico: 1 del lado del playón (se abre hacia el campo), -1 del otro.
func _lado() -> float:
	return 1.0 if j.nico.position.x > BISAGRA.x else -1.0


func _process(dt: float) -> void:
	# La hoja arranca rápido y llega mansa.
	var falta := _meta - _giro
	_giro += signf(falta) * minf(absf(falta), dt * (.5 + 2.6 * minf(1.0, absf(falta))))
	hoja.rotation.y = _giro
	if absf(_meta - _giro) < .002:
		_giro = _meta
		hoja.rotation.y = _giro
		if not abierto:
			j.sonido.golpe("madera", BISAGRA + Vector3(0, .8, -LARGO_HOJA), .5)
		set_process(false)


# --- Los carteles ---


## Un poste con tablas pintadas. Cada tabla: [texto, alto sobre el piso, ancho, hacia dónde apunta (yaw de
## su cara), punta (-1 a la izquierda de quien la lee, 1 a la derecha, 0 sin punta)].
func _poste_cartel(nombre: String, x: float, z: float, alto: float, tablas: Array) -> bool:
	if not _cabe(nombre, x, z, alto, .5):
		return false
	var base := pie(x, z)
	af._p(base + Vector3.UP * (alto * .5 - .1), Vector3(.11, alto + .2, .11), MADERA)
	for t in tablas:
		var cara := Basis(Vector3.UP, t[3])
		var centro: Vector3 = base + Vector3.UP * t[1] + cara * Vector3(0, 0, .07)
		af._p(centro, Vector3(t[2], .2, .028), _tono(TABLA, .95, 1.05), cara)
		if t[4] != 0.0:
			# La punta: un taco girado en el extremo.
			af._p(
				centro + cara * Vector3(t[4] * (t[2] * .5 + .01), 0, 0),
				Vector3(.14, .14, .026),
				TABLA,
				cara * Basis(Vector3(0, 0, 1), PI * .25)
			)
		var letras: Label3D = g.label(self, t[0], centro + cara * Vector3(0, 0, .017), t[2] - .16, CAL, t[3])
		letras.visibility_range_end = af.RANGO_LETRAS
	return true


func _carteles() -> void:
	# Junto al portillo, de cara al playón: lo que hay del otro lado.
	_poste_cartel(
		"cartel del portillo",
		-18.22,
		2.2,
		1.45,
		[
			[Copy.t("paseos.cartel.mirador"), 1.3, .92, PI * .5, 0.0],
			[Copy.t("paseos.cartel.arroyo"), 1.04, .8, PI * .5, 0.0],
		]
	)
	# En la bifurcación, en la cuña entre las dos huellas: el mirador a la izquierda y el arroyo a la
	# derecha de quien llega del portillo. Arriba, el nido de hornero.
	var s: Vector2 = SITIOS.nido
	if _poste_cartel(
		"cartel de la bifurcación",
		s.x,
		s.y,
		1.6,
		[
			[Copy.t("paseos.cartel.mirador"), 1.42, .86, PI * .5 + .32, -1.0],
			[Copy.t("paseos.cartel.arroyo"), 1.14, .78, PI * .5 - .5, 1.0],
		]
	):
		var arriba := pie(s.x, s.y) + Vector3.UP * 1.7
		# Una bola de barro en tres hiladas, con la boca a un costado.
		var giro := Basis(Vector3.UP, .35)
		af._p(arriba + Vector3.UP * .05, Vector3(.28, .1, .26), _tono(BARRO, .92, .98), giro)
		af._p(arriba + Vector3.UP * .16, Vector3(.35, .15, .32), BARRO, giro)
		af._p(arriba + Vector3.UP * .27, Vector3(.25, .09, .23), _tono(BARRO, 1.02, 1.08), giro)
		af._p(arriba + giro * Vector3(.176, .15, .06), Vector3(.012, .12, .085), "#2a1f17", giro)
		_zona("nido", arriba + Vector3.UP * .05, Vector3(.6, .7, .6), TEXTOS.nido[0])
	# En la vega, donde arranca la vuelta: para el que bajó y no sabe por dónde se vuelve.
	# La punta apunta al siguiente tramo pisado. La leyenda se lee también desde el vado.
	var rumbo := POSTE_VUELTA.direction_to(Vector2(Relieve.VUELTA[1].x, Relieve.VUELTA[1].y))
	var giro_vuelta := -rumbo.angle()
	var texto := Copy.t("paseos.cartel.estacion")
	_poste_cartel(
		"cartel de la vega",
		POSTE_VUELTA.x,
		POSTE_VUELTA.y,
		1.15,
		[[texto, 1.0, .96, giro_vuelta, 1.0], [texto, 1.0, .96, giro_vuelta + PI, -1.0]]
	)


# --- Las huellas ---


## El piso de las huellas (una sola malla, con el material del terreno), las piedras del costado, los
## escalones de palo donde se empina y las estacas.
func _huellas() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fila in [
		[Relieve.SUBIDA, .62],
		[Relieve.BAJADA, .58],
		[Relieve.ORILLA, .5],
		[Relieve.A_LA_PLAYITA, .46],
		[Relieve.AL_RINCON, .42],
		[Relieve.VUELTA, .6],
	]:
		_cinta(st, fila[0], fila[1])
	cinta = MeshInstance3D.new()
	cinta.name = "huella_paseos"
	cinta.mesh = st.commit()
	cinta.material_override = af._material_pueblo()
	cinta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cinta.visibility_range_end = af.RANGO
	add_child(cinta)
	for paseo in [Relieve.SUBIDA, Relieve.BAJADA, Relieve.ORILLA, Relieve.A_LA_PLAYITA]:
		_piedras_del_costado(paseo, 2.3)
		_escalones(paseo)
	_piedras_del_costado(Relieve.VUELTA, 5.5)
	# Las estacas: [huella, nodo, lado, alto]. En la vuelta van bajas: ahí pasa la mirada de la fuga.
	for e in [
		[Relieve.SUBIDA, 2, 1.0, .8],
		[Relieve.SUBIDA, 5, -1.0, .8],
		[Relieve.SUBIDA, 7, 1.0, .8],
		[Relieve.SUBIDA, 9, -1.0, .8],
		[Relieve.SUBIDA, 11, 1.0, .8],
		[Relieve.BAJADA, 2, -1.0, .8],
		[Relieve.BAJADA, 4, 1.0, .8],
		[Relieve.BAJADA, 6, -1.0, .8],
		[Relieve.VUELTA, 1, 1.0, .6],
		[Relieve.VUELTA, 3, -1.0, .6],
		[Relieve.VUELTA, 5, 1.0, .6],
		[Relieve.VUELTA, 7, -1.0, .6],
		[Relieve.ENFRENTE, 4, 1.0, .8],
		[Relieve.ENFRENTE, 6, -1.0, .8],
		[Relieve.ENFRENTE, 8, 1.0, .8],
		[Relieve.ENFRENTE, 10, -1.0, .8],
	]:
		_estaca(e[0], e[1], e[2], e[3])


func _linea(nodos: Array, paso: float) -> PackedVector2Array:
	var puntos := []
	for n: Vector3 in nodos:
		puntos.append(Vector2(n.x, n.y))
	return Relieve._suave(puntos, paso)


## La normal de la malla en el punto.
func _normal(x: float, z: float) -> Vector3:
	var e := .5
	return Vector3(r.suelo(x - e, z) - r.suelo(x + e, z), 2.0 * e, r.suelo(x, z - e) - r.suelo(x, z + e)).normalized()


## La cinta de una huella: tierra pisada en el medio, pasto pisado a los costados y, en el borde, el tono
## del terreno, para que no se note dónde termina.
func _cinta(st: SurfaceTool, nodos: Array, medio: float) -> void:
	var linea := _linea(nodos, .6)
	var antes := []
	for i in linea.size():
		var p := linea[i]
		if Relieve.a_cauce(p.x, p.y) < Relieve.medio_lecho(p.y) - .2 or not Relieve.CAMPO.has_point(p):
			antes = []
			continue
		var rumbo := (linea[mini(i + 1, linea.size() - 1)] - linea[maxi(i - 1, 0)]).normalized()
		var lado := rumbo.orthogonal()
		var ancho := medio * (1.0 + .24 * Relieve.ondas(p.x * 3.3, p.y * 3.3))
		var fila := []
		for paso in [-1.9, -1.0, -.42, .42, 1.0, 1.9]:
			var q: Vector2 = p + lado * ancho * paso
			var n := _normal(q.x, q.y)
			var tono: Color = r._tinte(q.x, q.y, n.y, true)
			if absf(paso) < 1.5:
				var borde_tono := PISADO.lerp(TIERRA, .3)
				tono = ((TIERRA if absf(paso) < .5 else borde_tono) * (.94 + .09 * Relieve.ondas(q.x * 6.1, q.y * 6.1)))
				tono.a = 1.0
			fila.append([Vector3(q.x, r.suelo(q.x, q.y) - Relieve.HUNDIDO + ALZA, q.y), tono, n])
		if not antes.is_empty():
			for k in fila.size() - 1:
				for par in [[antes[k], fila[k + 1], fila[k]], [antes[k], antes[k + 1], fila[k + 1]]]:
					for punto in par:
						st.set_normal(punto[2])
						# Alfa cero, como el terreno que pisa: toma su relleno del sol bajo.
						st.set_color(Color(punto[1], 0.0))
						st.add_vertex(punto[0])
		antes = fila


## Piedras sueltas a un costado de la huella, cada tantos metros: marcan el borde, también de noche.
func _piedras_del_costado(nodos: Array, cada: float) -> void:
	var linea := _linea(nodos, cada)
	for i in range(1, linea.size() - 1):
		if azar.randf() < .25:
			continue
		var p := linea[i]
		var rumbo := (linea[i + 1] - linea[i - 1]).normalized()
		var lado := rumbo.orthogonal() * (1.0 if azar.randf() < .5 else -1.0)
		var q := p + lado * azar.randf_range(1.0, 1.35) + rumbo * azar.randf_range(-.6, .6)
		if Relieve.a_cauce(q.x, q.y) < Relieve.medio_lecho(q.y) + .3 or not Relieve.CAMPO.grow(-.6).has_point(q):
			continue
		var ancho := azar.randf_range(.16, .3)
		if not _cabe("piedra de la huella", q.x, q.y, ancho * .5, ancho):
			continue
		_caja(
			q.x,
			q.y,
			ancho * .16,
			Vector3(ancho, ancho * .5, ancho * azar.randf_range(.7, 1.2)),
			_tono("#" + Relieve.PIEDRA.to_html(false), .82, 1.05),
			Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3(1, 0, 0), azar.randf_range(-.2, .2))
		)


## Palos atravesados donde la huella se empina: escalones de quebracho, medio hundidos.
func _escalones(nodos: Array) -> void:
	var linea := _linea(nodos, 1.7)
	for i in range(1, linea.size() - 1):
		var a := linea[i - 1]
		var b := linea[i + 1]
		var sube := absf(r.suelo(b.x, b.y) - r.suelo(a.x, a.y)) / a.distance_to(b)
		if sube < .22:
			continue
		var p := linea[i]
		var rumbo := (b - a).normalized()
		var n := _normal(p.x, p.y)
		# El palo cruza la huella y copia la caída del terreno a lo ancho.
		var eje := Vector3(rumbo.orthogonal().x, 0, rumbo.orthogonal().y)
		eje = (eje - n * eje.dot(n)).normalized()
		var base := Basis(n.cross(eje).normalized(), n, eje)
		af._p(pie(p.x, p.y) - n * .012, Vector3(.13, .12, 1.16), _tono(MADERA, .9, 1.1), base)
		piezas.append(["escalón", pie(p.x, p.y), .1, .6])


## Una estaca de punta blanca a un metro del nodo de la huella, del lado que se pide.
func _estaca(nodos: Array, i: int, lado: float, alto: float) -> void:
	var p := Vector2(nodos[i].x, nodos[i].y)
	var sigue: Vector3 = nodos[mini(i + 1, nodos.size() - 1)]
	var viene: Vector3 = nodos[i - 1]
	var rumbo := Vector2(sigue.x - viene.x, sigue.y - viene.y).normalized()
	var q := p + rumbo.orthogonal() * lado * 1.15
	if Relieve.a_cauce(q.x, q.y) < Relieve.medio_lecho(q.y) + .4:
		return
	if not _cabe("estaca", q.x, q.y, alto, .08):
		return
	var torcida := (
		Basis(Vector3(1, 0, 0), azar.randf_range(-.07, .07)) * Basis(Vector3(0, 0, 1), azar.randf_range(-.07, .07))
	)
	var base := pie(q.x, q.y)
	af._p(base + torcida * Vector3(0, alto * .5 - .1, 0), Vector3(.07, alto + .2, .07), MADERA, torcida)
	af._p(base + torcida * Vector3(0, alto - .07, 0), Vector3(.078, .15, .078), CAL, torcida)


# --- El mirador ---


## El banco de tronco, en el borde norte de la repisa, y el mojón del Instituto Geográfico en lo más alto.
func _mirador() -> void:
	var a: Array = ASIENTOS.pa_banco
	_banco(a[0], a[1], a[2])
	var m: Vector2 = SITIOS.mojon
	if _cabe("mojón", m.x, m.y, .5, .2):
		var base := pie(m.x, m.y)
		var giro := Basis(Vector3.UP, .4) * Basis(Vector3(1, 0, 0), .04)
		af._p(base + Vector3.UP * .2, Vector3(.24, .5, .24), CEMENTO, giro)
		af._p(base + giro * Vector3(0, .452, 0), Vector3(.1, .012, .1), "#a98a4a", giro)
		af._p(base + Vector3.UP * .02, Vector3(.42, .1, .42), _tono(CEMENTO, .8, .9), giro)
		_solido(base + Vector3.UP * .3, Vector3(.26, .7, .26), .4)
		af._evitar.append(Rect2(m.x - .4, m.y - .4, .8, .8))
		_zona("mojon", base + Vector3.UP * .35, Vector3(.6, .8, .6), TEXTOS.mojon[0])


## Medio tronco sobre dos piedras, mirando a `hacia`. El asiento queda a nivel aunque el piso caiga.
func _banco(donde: Vector2, hacia: Vector2, ojos: float) -> void:
	if not _cabe("banco", donde.x, donde.y, .5, .9):
		return
	var frente := (hacia - donde).normalized()
	var yaw := atan2(-frente.x, -frente.y)
	var giro := Basis(Vector3.UP, yaw)
	var base := pie(donde.x, donde.y)
	var asiento := base.y + .42
	# El tronco, partido al medio: la cara plana arriba.
	af._p(Vector3(base.x, asiento - .05, base.z), Vector3(1.62, .1, .34), BANCO, giro)
	af._p(Vector3(base.x, asiento - .135, base.z), Vector3(1.5, .07, .22), _tono(BANCO, .78, .84), giro)
	# Dos tacos del mismo tronco, cada uno con el alto que le pide el piso.
	for lado in [-1.0, 1.0]:
		var apoyo: Vector3 = base + giro * Vector3(lado * .54, 0, 0)
		var piso := pie(apoyo.x, apoyo.z).y
		var alto: float = asiento - .16 - piso + .1
		af._p(
			Vector3(apoyo.x, piso + alto * .5 - .1, apoyo.z),
			Vector3(.24, alto, .28),
			_tono(BANCO, .7, .8),
			giro * Basis(Vector3.UP, lado * .15)
		)
	_solido(Vector3(base.x, base.y + .25, base.z), Vector3(1.6, .5, .4), yaw)
	af._evitar.append(Rect2(donde.x - 1.0, donde.y - 1.0, 2.0, 2.0))
	var zona := _zona(
		"banco", Vector3(base.x, asiento + .2, base.z), Vector3(1.1, .8, 1.1), Copy.t("paseos.accion.banco")
	)
	j.descanso.sumar("pa_banco", base, yaw, ojos, -.09, zona)


# --- La vega ---


## El bebedero bajo el sauce, la piedra de la playita (un asiento frente a la olla y a la peña) y el
## esquinero del alambrado del sur, con la marca de la estancia.
func _vega() -> void:
	var b: Vector2 = SITIOS.bebedero
	if _cabe("bebedero", b.x, b.y, .52, 1.2):
		var base := pie(b.x, b.y)
		var giro := Basis(Vector3.UP, .12)
		for lado in [-1.0, 1.0]:
			af._p(base + giro * Vector3(lado * .34, .2, 0), Vector3(.1, .56, 2.3), _tono(CEMENTO, .9, 1.0), giro)
			af._p(base + giro * Vector3(0, .2, lado * 1.1), Vector3(.6, .56, .1), _tono(CEMENTO, .9, 1.0), giro)
		# El fondo, seco, con hojas del sauce, y la rajadura de una punta.
		af._p(base + giro * Vector3(0, .1, 0), Vector3(.6, .06, 2.14), "#5d5a4c", giro)
		af._p(base + giro * Vector3(.1, .14, .3), Vector3(.3, .012, .7), "#8a7a45", giro * Basis(Vector3.UP, .5))
		af._p(
			base + giro * Vector3(.392, .24, -.62),
			Vector3(.012, .44, .03),
			"#3a382f",
			giro * Basis(Vector3(1, 0, 0), .3)
		)
		# El caño que traía el agua, con su flotante.
		af._p(base + giro * Vector3(.1, .5, 1.26), Vector3(.04, .04, .5), "#5a4636", giro)
		af._p(base + giro * Vector3(.1, .26, 1.5), Vector3(.04, .52, .04), "#5a4636", giro)
		af._p(base + giro * Vector3(.1, .44, .92), Vector3(.13, .1, .13), "#6b5540", giro)
		_solido(base + Vector3.UP * .3, Vector3(.8, .7, 2.3), .12)
		af._evitar.append(Rect2(b.x - .6, b.y - 1.4, 1.2, 2.8))
		_zona("bebedero", base + Vector3.UP * .4, Vector3(1.0, .8, 2.4), TEXTOS.bebedero[0])
	# La piedra de la playita.
	var a: Array = ASIENTOS.pa_piedra
	var p: Vector2 = a[0]
	if _cabe("piedra de la playita", p.x, p.y, .45, .6):
		var base := pie(p.x, p.y)
		var frente: Vector2 = (a[1] - p).normalized()
		var yaw := atan2(-frente.x, -frente.y)
		var giro := Basis(Vector3.UP, yaw + .15)
		var gris := "#" + (Relieve.RODADOS * .9).to_html(false)
		af._p(base + Vector3.UP * .17, Vector3(1.0, .46, .66), gris, giro * Basis(Vector3(0, 0, 1), .05))
		af._p(
			base + giro * Vector3(.62, .08, .1),
			Vector3(.4, .26, .36),
			_tono(gris, .85, .95),
			giro * Basis(Vector3.UP, .6)
		)
		_solido(base + Vector3.UP * .2, Vector3(1.0, .5, .66), yaw + .15)
		var zona := _zona("piedra", base + Vector3.UP * .6, Vector3(1.0, .8, .9), Copy.t("paseos.accion.piedra"))
		j.descanso.sumar("pa_piedra", base, yaw, a[2], -.12, zona)
	# El esquinero: un quebracho grueso con su puntal, donde el alambrado del sur dobla. La marca, a fuego.
	var e: Vector2 = SITIOS.marca
	if _cabe("esquinero", e.x, e.y, 1.7, .2):
		var base := pie(e.x, e.y)
		# Una cara mira al noroeste, a quien llega por la vega: ahí está la marca, sobre la madera labrada.
		var cara := PI * 1.25
		var giro := Basis(Vector3.UP, cara)
		af._p(base + Vector3.UP * .75, Vector3(.26, 1.9, .26), af.QUEBRACHO, giro)
		af._t3(base + Vector3(-.1, 1.2, 0), pie(e.x - 1.6, e.y) + Vector3.UP * .05, .12, af.QUEBRACHO)
		af._t3(base + Vector3(0, 1.2, -.1), pie(e.x, e.y - 1.6) + Vector3.UP * .05, .12, af.QUEBRACHO)
		af._p(base + Vector3.UP * 1.2 + giro * Vector3(0, 0, .131), Vector3(.24, .24, .012), "#8c6a4c", giro)
		var letras: Label3D = g.label(
			self,
			Copy.t("paseos.cartel.marca"),
			base + Vector3.UP * 1.2 + giro * Vector3(0, 0, .14),
			.18,
			"#241812",
			cara
		)
		letras.visibility_range_end = 12.0
		_zona("marca", base + Vector3(-.2, 1.1, -.2), Vector3(.7, 1.0, .7), TEXTOS.marca[0])


# --- La pirca vieja ---


## Piedra seca, baja y caída a trechos: cruza el lomo por la silleta y baja por la cara norte hasta la
## vuelta. Se ve desde la ruta y desde el playón, y la huella pasa por uno de sus pasos. Cada piedra se
## achica hasta quedar por debajo de las visuales; la que no entra, no va.
func _pirca_vieja() -> void:
	var gris: String = Relieve.MURO
	for tramo in PIRCA:
		var a: Vector2 = tramo[0]
		var b: Vector2 = tramo[1]
		var largo := a.distance_to(b)
		var n := maxi(2, roundi(largo / .52))
		var yaw := atan2((b - a).x, (b - a).y)
		var puestas := 0
		for k in n:
			var p := a.lerp(b, (k + .5) / n) + Vector2(azar.randf_range(-.06, .06), azar.randf_range(-.04, .04))
			# Las puntas, más bajas: ahí se fue cayendo.
			var punta := minf(k, n - 1 - k) < 1
			var alto := azar.randf_range(.24, .34) if punta else azar.randf_range(.36, .5)
			while alto > .2 and r.tapa(p, alto + .2, .3) != "":
				alto -= .06
			if not _cabe("pirca vieja", p.x, p.y, alto, .3):
				continue
			puestas += 1
			var giro := Basis(Vector3.UP, yaw + azar.randf_range(-.14, .14))
			_caja(
				p.x,
				p.y,
				alto * .5 - .07,
				Vector3(azar.randf_range(.42, .56), alto, largo / n + .06),
				_tono(gris, .84, 1.06),
				giro
			)
			# La hilada de arriba, donde queda: piedras más chicas, corridas.
			if not punta and azar.randf() < .62 and r.tapa(p, alto + .2, .3) == "":
				var tapa := azar.randf_range(.14, .22)
				_caja(
					p.x + azar.randf_range(-.05, .05),
					p.y,
					alto - .07 + tapa * .5 - .02,
					Vector3(azar.randf_range(.28, .4), tapa, azar.randf_range(.3, .44)),
					_tono(gris, .9, 1.12),
					giro * Basis(Vector3.UP, azar.randf_range(-.3, .3))
				)
		if puestas > 0:
			var c := (a + b) * .5
			_solido(Vector3(c.x, (pie(a.x, a.y).y + pie(b.x, b.y).y) * .5 + .3, c.y), Vector3(.5, 1.5, largo), yaw)
		# Lo que se cayó: piedras sueltas a los costados de cada punta.
		for punta in [a, b]:
			for k in 3:
				var q: Vector2 = punta + Vector2(azar.randf_range(-.8, .8), azar.randf_range(-.6, .6))
				var ancho := azar.randf_range(.18, .32)
				if Relieve.a_linea(q.x, q.y, Relieve.SUBIDA) < 1.1 or Relieve.a_linea(q.x, q.y, Relieve.VUELTA) < 1.0:
					continue
				if _cabe("piedra caída", q.x, q.y, ancho * .5, ancho):
					_caja(
						q.x,
						q.y,
						ancho * .15,
						Vector3(ancho, ancho * .6, ancho * .8),
						_tono(gris, .8, 1.0),
						Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3(1, 0, 0), azar.randf_range(-.25, .25))
					)


# --- Enfrente ---


## El arado de mancera junto al arroyo, sobre la franja sin arar, y la tranquera de alambre donde la huella
## llega al alambrado del fondo: cerrada con cadena, es el límite a la vista.
func _enfrente() -> void:
	var s: Vector2 = SITIOS.arado
	if _cabe("arado", s.x, s.y, 1.1, 1.6):
		var base := Vector3(s.x, 0, s.y)
		var giro := Basis(Vector3.UP, -.5)
		# De adelante (-Z) hacia atrás: la rueda, el timón, la reja con su vertedera y las dos manceras.
		var madera := _tono(BANCO, .9, 1.0)
		af._p(base + giro * Vector3(0, .46, -.1), Vector3(.09, .1, 2.0), madera, giro * Basis(Vector3(1, 0, 0), .1))
		af._p(base + giro * Vector3(0, .3, .5), Vector3(.07, .5, .09), HIERRO, giro * Basis(Vector3(1, 0, 0), .25))
		af._p(base + giro * Vector3(0, .12, .28), Vector3(.06, .2, .62), HIERRO, giro * Basis(Vector3(1, 0, 0), -.2))
		af._p(
			base + giro * Vector3(.13, .24, .5),
			Vector3(.035, .42, .62),
			HERRUMBRE,
			giro * Basis(Vector3.UP, .3) * Basis(Vector3(0, 0, 1), .35)
		)
		for lado in [-1.0, 1.0]:
			af._p(
				base + giro * Vector3(lado * .22, .7, 1.25),
				Vector3(.055, .055, 1.3),
				madera,
				giro * Basis(Vector3.UP, lado * -.16) * Basis(Vector3(1, 0, 0), .5)
			)
			af._p(base + giro * Vector3(lado * .32, 1.0, 1.78), Vector3(.06, .06, .2), _tono(BANCO, .7, .8), giro)
		af._p(base + giro * Vector3(0, .62, 1.1), Vector3(.5, .04, .04), HIERRO, giro)
		# La rueda, torcida: seis tacos en redondo y el eje.
		var rueda := giro * Basis(Vector3(0, 0, 1), .14)
		for k in 6:
			var vuelta := rueda * Basis(Vector3(1, 0, 0), k * TAU / 6.0)
			af._p(
				base + giro * Vector3(.05, .25, -1.05) + vuelta * Vector3(0, .22, 0),
				Vector3(.045, .04, .26),
				HIERRO,
				vuelta
			)
		af._p(base + giro * Vector3(.05, .25, -1.05), Vector3(.3, .04, .04), HIERRO, rueda)
		_solido(base + giro * Vector3(0, .45, .3), Vector3(.7, .9, 3.0), -.5)
		af._evitar.append(Rect2(s.x - 1.6, s.y - 1.6, 3.2, 3.2))
		_zona("arado", base + giro * Vector3(0, .5, .3), Vector3(1.2, 1.1, 3.2), TEXTOS.arado[0]).rotation.y = -.5
	# La tranquera de alambre, ocho centímetros adelante del alambrado: dos postes gruesos, cinco hilos con
	# sus varillas, el palo de cierre contra el poste, la cadena y el candado.
	var x0 := TRANQUERA.x
	var x1 := TRANQUERA.y
	var z := TRANQUERA.z
	for x in [x0, x1]:
		if _cabe("poste de la tranquera", x, z, 1.65, .15):
			af._p(Vector3(x, .73, z - .02), Vector3(.22, 1.66, .22), af.QUEBRACHO, Basis(Vector3.UP, .1))
	for k in 5:
		var y := .24 + k * .25
		var medio := Vector3((x0 + x1) * .5, y - .04 - .012 * k, z + .05)
		af._t3(Vector3(x0 + .12, y, z + .05), medio, .014, af.ALAMBRE)
		af._t3(medio, Vector3(x1 - .3, y, z + .05), .014, af.ALAMBRE)
	for x in [x0 + .6, x0 + 1.25, x0 + 1.9, x0 + 2.55]:
		af._p(
			Vector3(x, .74, z + .05),
			Vector3(.06, 1.3, .06),
			_tono(BANCO, .8, .95),
			Basis(Vector3(0, 0, 1), azar.randf_range(-.07, .07))
		)
	# El palo de cierre, contra el poste, con el aro de abajo y el de arriba; la cadena y el candado.
	af._p(Vector3(x1 - .32, .76, z + .07), Vector3(.09, 1.4, .09), BANCO, Basis(Vector3(0, 0, 1), -.05))
	for y in [.16, 1.36]:
		af._p(Vector3(x1 - .17, y, z + .04), Vector3(.42, .035, .3), af.ALAMBRE)
	for k in 4:
		af._p(
			Vector3(x1 - .3 + k * .075, .98 - k * .05, z + .13),
			Vector3(.07, .045, .03),
			HIERRO,
			Basis(Vector3(0, 0, 1), -.5 + (k % 2) * .9)
		)
	af._p(Vector3(x1 - .04, .76, z + .14), Vector3(.1, .13, .045), "#b3953f")
	af._p(Vector3(x1 - .04, .85, z + .14), Vector3(.07, .07, .02), HIERRO)
	# La huella llega hasta ahí.
	var fin: Vector3 = Relieve.ENFRENTE[-1]
	var hasta := Vector2((x0 + x1) * .5 + .9, z + .7)
	var desde := Vector2(fin.x, fin.y)
	var pasos := ceili(desde.distance_to(hasta) / 1.2)
	for k in pasos:
		var c := desde.lerp(hasta, (k + .5) / pasos)
		af._p(
			Vector3(c.x, .004, c.y),
			Vector3(1.0, .03, desde.distance_to(hasta) / pasos + .1),
			"#" + Relieve.HUELLA.to_html(false),
			Basis(Vector3.UP, atan2((hasta - desde).x, (hasta - desde).y))
		)
	_zona(
		"tranquera", Vector3((x0 + x1) * .5, .8, z + .2), Vector3(x1 - x0, 1.3, .5), Copy.t("paseos.accion.tranquera")
	)


# --- Lo que se guarda ---


## Lo guardado de los paseos: en la campaña viaja con la partida (datos.paseos); fuera de ella, queda acá.
func _leer() -> Dictionary:
	var d = j.desvio
	if d == null or not d.activo:
		return _sueltos
	var guardado = d.datos.get("paseos")
	return guardado if guardado is Dictionary else {}


func _anotar(clave: String, valor) -> void:
	var d = j.desvio
	if d == null or not d.activo:
		_sueltos[clave] = valor
		return
	if not d.datos.get("paseos") is Dictionary:
		d.datos.paseos = {}
	d.datos.paseos[clave] = valor
	d.guardar()


## Los hallazgos vistos: {id: minutos desde el martes a las 00:00}.
func hallados() -> Dictionary:
	var vistos = _leer().get("hallazgos")
	return vistos if vistos is Dictionary else {}


func cuenta() -> String:
	return "%d/%d" % [hallados().size(), HALLAZGOS.size()]


## Para la hoja «Cosas mías»: un renglón por hallazgo, con su hora. [minutos absolutos, clave].
func notas() -> Array:
	var lista := []
	var vistos := hallados()
	for id in HALLAZGOS:
		# La hoja del sábado queda en blanco: lo que encuentra ese día lo dice y no lo anota.
		if vistos.has(id) and int(vistos[id]) < SABADO:
			lista.append([int(vistos[id]), Datos.NOTAS[id]])
	return lista


# --- Lo que se usa ---


func accion(id: String) -> bool:
	if not id.begins_with("pa_"):
		return false
	var cual := id.trim_prefix("pa_")
	if cual == "portillo":
		portillo(not abierto, _lado())
		return true
	if cual == "tranquera":
		j.sonido.play_fx("cadena", Vector3(TRANQUERA.y - .2, .9, TRANQUERA.z))
		j.hud.aviso(Copy.t("paseos.tranquera"), 5.0)
		return true
	if not cual in HALLAZGOS:
		return false
	var vistos := hallados()
	if not vistos.has(cual):
		vistos = vistos.duplicate()
		vistos[cual] = j.desvio.ahora() if j.desvio and j.desvio.activo else 0
		_anotar("hallazgos", vistos)
		if j.dev:
			j.dev.anotar("paseos  /  %s  (%s)" % [cual, cuenta()])
		if vistos.size() == HALLAZGOS.size():
			_todos = 7.0
	j.hud.aviso(TEXTOS[cual][1], 5.5)
	return true


func _aviso(clave: String, texto: String, espera: float, dura := 4.0) -> void:
	if j.ui.modo != "" or j.lectura != "" or _avisos.get(clave, 0.0) > _t:
		return
	_avisos[clave] = _t + espera
	j.hud.aviso(texto, dura)


func _physics_process(dt: float) -> void:
	if j == null or not af.activo:
		return
	_t += dt
	var n: Vector3 = j.nico.position
	# La hoja cerrada cede al que la empuja: a pie o en bici, nadie se queda del otro lado.
	if not abierto and absf(n.x - BISAGRA.x) < .7 + j.nico.velocity.length() * .16:
		if n.z > Relieve.PORTILLO_Z.x and n.z < Relieve.PORTILLO_Z.y:
			portillo(true, _lado())
	_pulso -= dt
	if _pulso > 0.0:
		return
	_pulso = .25
	_seguir_partida()
	# Desde el fondo no se ve nada de esto (queda detrás del monte): con la cámara al sur, ni se dibuja.
	var camara: Camera3D = j.vista.get_camera_3d()
	if camara and camara.is_inside_tree():
		var sur := camara.global_position.z
		if visible and sur > Relieve.SUR_OCULTA:
			hide()
		elif not visible and sur < Relieve.SUR_MUESTRA:
			show()
	if _todos > 0.0:
		_todos -= .25
		if _todos <= 0.0:
			_aviso("todos", Copy.t("paseos.todos"), INF, 5.0)
	if j.descanso.silla == "pa_banco" and not _leer().get("mirador", false):
		_anotar("mirador", true)
		_aviso("mirador", Copy.t("paseos.mirador"), 30.0, 5.0)
	var q := Vector2(n.x, n.z)
	if not Relieve.CAMPO.grow(1.0).has_point(q):
		return
	# Lo que dice Nico contra los límites del campo del oeste.
	for tramo in Relieve.CIERRE_SUR:
		if Geometry2D.get_closest_point_to_segment(q, tramo[0], tramo[1]).distance_to(q) < .95:
			_aviso("borde", BORDES[tramo[2]], 14.0)
			return
	for i in Relieve.CIERRE_OESTE.size() - 1:
		var cerca := Geometry2D.get_closest_point_to_segment(q, Relieve.CIERRE_OESTE[i], Relieve.CIERRE_OESTE[i + 1])
		if cerca.distance_to(q) < 1.1:
			_aviso("borde", BORDES["peña"], 14.0)
			return


## Otra partida, o un salto del panel: el portillo queda como dice lo guardado.
func _seguir_partida() -> void:
	var d = j.desvio
	var fuente = d.datos if d and d.activo else _sueltos
	if is_same(fuente, _partida):
		return
	_partida = fuente
	_todos = -1.0
	_avisos.clear()
	var guardado: bool = _leer().get("portillo", false)
	if guardado != abierto:
		abierto = guardado
		_meta = APERTURA if abierto else 0.0
		_giro = _meta
		hoja.rotation.y = _giro
		zonas.portillo.set_meta(
			"prompt", Copy.t("paseos.accion.portillo_cerrar") if abierto else Copy.t("paseos.accion.portillo_abrir")
		)
		set_process(false)
