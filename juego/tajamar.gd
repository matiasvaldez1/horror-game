extends Node3D
## El tajamar al final del sendero: un dique viejo. El paredón de piedra de 14 m sobre el lado este, con la
## compuerta y la pasarela (cadena y candado), el espejo de agua baja, la orilla de barro y el pajonal.
## En noviembre está bajo: se ve el barro al pie del paredón. No es la laguna (laguna.gd), que queda del
## otro lado del pueblo y está cerrada; de ella se reusan el sombreador del agua y la neblina baja.
##
## El mundo es plano: el agua es un plano con una zona que frena (frenar(), que llama afueras) y, más
## adentro, donde ya no se hace pie, una pared (HONDO). No es una salida.
##
## El celular de ella: no se revolea, se tira con una acción al borde (tirar_celular) o se guarda
## (guardar_celular). Tirado no se hunde del todo: queda al pie del paredón, en dos palmos de agua, a la
## vista con una luz encima. Dónde está lo dice datos.celular_cami_donde ("mochila" | "encima" | "tajamar"),
## que es de cosas_nico.gd: acá sólo se pasa de «encima» a «tajamar» o a «mochila», y se avisa por señal.
##
## Lo quieto de la orilla (el barro) va a los lotes de afueras; el resto, en el sector «tajamar» de j.cercania.
const Copy = preload("res://copy.gd")
const Fondo = preload("res://fondo.gd")
const CENTRO := Vector2(-58.0, 50.0)
## El pie del paredón: donde termina todo.
const CAPTURA := Rect2(-52, 46, 8, 10)
## El contorno del agua, en el plano: toca el pie del paredón al norte y se abre en barro hacia el sur.
const CONTORNO := [
	Vector2(-46.0, 41.5),
	Vector2(-46.0, 44.0),
	Vector2(-46.05, 46.2),
	Vector2(-46.7, 47.6),
	Vector2(-47.9, 49.2),
	Vector2(-49.0, 51.0),
	Vector2(-49.7, 53.0),
	Vector2(-50.0, 55.0),
	Vector2(-50.7, 57.0),
	Vector2(-52.6, 58.4),
	Vector2(-56.0, 58.9),
	Vector2(-60.0, 58.6),
	Vector2(-64.0, 59.0),
	Vector2(-68.0, 58.5),
	Vector2(-71.0, 57.4),
	Vector2(-72.6, 55.0),
	Vector2(-73.0, 51.0),
	Vector2(-72.7, 46.0),
	Vector2(-71.6, 43.0),
	Vector2(-69.0, 41.5),
	Vector2(-65.0, 41.1),
	Vector2(-60.0, 41.4),
	Vector2(-55.0, 41.0),
	Vector2(-50.0, 41.3),
]
## La caja que encierra el contorno (30 × 18 m con centro en CENTRO, menos el pie del paredón).
const AGUA := Rect2(-73, 41, 27, 18)
## Donde ya no se hace pie: barro hasta la rodilla, no se avanza. Lo cierran tres paredes.
const HONDO := Rect2(-73, 44, 21, 12)
const NIVEL := -.04
## Lo más rápido que se camina con el agua a media pierna.
const PASO_AGUA := .9
## El paredón: corre de norte a sur por esta X, entre estas Z. Alto y espesor.
const PARED_X := -45.4
const PARED_Z := Vector2(36.2, 50.2)
const PARED_ALTO := 1.25
const PARED_ANCHO := .9
## Donde está la compuerta, sobre el paredón.
const COMPUERTA_Z := 43.4
## El borde: donde Nico se para con el teléfono en la mano.
const BORDE := Rect2(-51.0, 49.0, 7.5, 6.5)
## Donde queda el teléfono tirado: al pie del paredón, adentro de CAPTURA.
const CELULAR := Vector3(-46.55, -.05, 46.9)
## Segundos de forcejeo con el candado de la pasarela. No abre.
const CANDADO := 6.0
const SECTOR := Rect2(-74, 36, 46, 26)
const MARGEN := 60.0
const PIEDRA := ["#5d5a52", "#6a665c", "#55534d", "#726c5f", "#4d4b46"]
const HIERRO := "#3a2f28"
const AGUA_DIA := Color("#2f3d37")
const AGUA_NOCHE := Color("#0b0f10")
const CIELO_DIA := Color("#8ea4b3")
const CIELO_NOCHE := Color("#23222e")

## Tiró el teléfono al agua, o se lo guardó de vuelta: el día anota la decisión.
signal celular_tirado
signal celular_guardado

var j
var g
var raiz: Node3D
var _agua: MeshInstance3D
var _agua_mat: ShaderMaterial
var _niebla: Array[MeshInstance3D] = []
var _niebla_mat: StandardMaterial3D
var _celular: Node3D
var _area_agua: Area3D
var _area_cadena: Area3D
var _cadena_t := 0.0
var _prompt_tirar := ""
var _noche := -1.0
var _t := 0.0
## Cuántos chapoteos hubo (para las pruebas y para quien quiera contarlos).
var chapoteos := 0
static var _poligono := PackedVector2Array()


func montar(juego):
	j = juego
	g = j.g
	name = "tajamar"
	raiz = j.cercania.sector("tajamar", SECTOR, MARGEN)
	_armar_agua()
	_paredon()
	_paredes()
	_juncos()
	for fila in Fondo.COBERTURAS:
		if fila[0] in Fondo.DEL_TAJAMAR:
			j.fondo.cubrir(raiz, fila)
	_armar_celular()
	_area_agua = g.action(raiz, Vector3(-47.4, .5, 48.9), Vector3(3.4, 1.6, 4.2), "tajamar_agua", "")
	j.nico.pisada.connect(_pisada)
	j.cercania.mirador("tajamar", Vector3(-43.0, 1.6, 52.4), Vector3(-54.0, .4, 46.0), "afuera")
	reponer({})


# --- Lo que usan los días ---


static func contorno() -> PackedVector2Array:
	if _poligono.is_empty():
		_poligono = PackedVector2Array(CONTORNO)
	return _poligono


## El punto está en el agua (en el plano).
static func en_agua(punto: Vector3) -> bool:
	var q := Vector2(punto.x, punto.z)
	return AGUA.has_point(q) and Geometry2D.is_point_in_polygon(q, contorno())


## Lo que queda de la velocidad de Nico con el agua a media pierna. Lo llama afueras en cada paso.
static func frenar(pos: Vector3, v: Vector3) -> Vector3:
	if not AGUA.has_point(Vector2(pos.x, pos.z)) or not en_agua(pos):
		return v
	var plano := Vector2(v.x, v.z).limit_length(PASO_AGUA)
	return Vector3(plano.x, v.y, plano.y)


static func en_borde(punto: Vector3) -> bool:
	return BORDE.has_point(Vector2(punto.x, punto.z))


## Dónde está el celular de ella: "mochila" | "encima" | "tajamar".
func celular_donde() -> String:
	if j.cosas_nico and j.cosas_nico.has_method("celular_cami"):
		return str(j.cosas_nico.celular_cami())
	return str(_datos().get("celular_cami_donde", "mochila"))


## El día ofrece tirarlo: con el teléfono encima, [E] sobre el agua del pie del paredón muestra `prompt`
## (el texto es del día). Con "" deja de ofrecerlo.
func ofrecer_tirar(prompt: String):
	_prompt_tirar = prompt
	_rotular()


## La decisión corresponde a la orilla completa, sin depender de la mira ni de la linterna.
func decide_celular() -> bool:
	return _prompt_tirar != "" and en_borde(j.nico.position) and celular_donde() == "encima"


## Lo tira al agua desde el borde. Hace falta tenerlo encima y estar en el borde. Devuelve si lo tiró.
func tirar_celular() -> bool:
	if celular_donde() != "encima" or not en_borde(j.nico.position):
		return false
	_pasar_celular("tajamar")
	chapoteo(CELULAR)
	celular_tirado.emit()
	return true


## Se lo guarda de vuelta: no lo tiró. Devuelve si lo tenía encima.
func guardar_celular() -> bool:
	if celular_donde() != "encima":
		return false
	_pasar_celular("mochila")
	celular_guardado.emit()
	return true


## Quedó al pie del paredón, en dos palmos de agua: se ve con una luz encima.
func celular_visible() -> bool:
	return _celular.visible


## Un chapoteo en `punto`, que la persecución oye.
func chapoteo(punto: Vector3):
	chapoteos += 1
	j.sonido.play_fx("chapoteo", Vector3(punto.x, NIVEL, punto.z))
	if j.persecucion and j.persecucion.has_method("ruido"):
		j.persecucion.ruido(punto, 1.0)


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel.
func reponer(datos: Dictionary):
	_celular.visible = str(datos.get("celular_cami_donde", "mochila")) == "tajamar"
	_cadena_t = 0.0
	_rotular()


func avanzar(dt: float):
	_t -= dt
	if _t > 0.0:
		return
	_t = .5
	if not j.cercania.activo("tajamar"):
		return
	# La hora en el agua y la neblina de la noche: sólo cuando cambia.
	var caserio = j.afueras.caserio if j.afueras else null
	var noche: float = snappedf(caserio._noche(), .02) if caserio else 0.0
	if noche != _noche:
		_noche = noche
		_agua_mat.set_shader_parameter("color", AGUA_DIA.lerp(AGUA_NOCHE, noche))
		_agua_mat.set_shader_parameter("quieta", noche)
		_agua_mat.set_shader_parameter("cielo", CIELO_DIA.lerp(CIELO_NOCHE, noche))
		_niebla_mat.albedo_color.a = .13 * noche
		for n in _niebla:
			n.visible = noche > .3
	if en_borde(j.nico.position):
		_rotular()


## El prompt de [E] de una zona suya. "" si no es suya.
func texto(id: String) -> String:
	match id:
		"tajamar_agua":
			return Fondo.ofrecido(_area_agua)
		"tajamar_cadena":
			return str(_area_cadena.get_meta("prompt"))
	return ""


## true si se quedó con la acción.
func accion(id: String) -> bool:
	match id:
		"tajamar_agua":
			return tirar_celular()
		"tajamar_cadena":
			j.sonido.play_fx("cadena", _area_cadena.global_position)
			j.fondo.obra(_area_cadena, CANDADO, _cadena_t, _forcejear, _no_abre)
			return true
	return false


func _datos() -> Dictionary:
	return j.desvio.datos if j.desvio else {}


func _pasar_celular(donde: String):
	var datos := _datos()
	datos["celular_cami_donde"] = donde
	_celular.visible = donde == "tajamar"
	# Lo que Nico llevaba en la mano es de cosas_nico: se repone solo con el dato nuevo.
	if j.cosas_nico:
		j.cosas_nico.reponer(datos)
	_rotular()


func _rotular():
	var prompt := _prompt_tirar if celular_donde() == "encima" else ""
	Fondo.ofrecer(_area_agua, prompt)
	var cadena := Copy.t("tajamar.accion.candado", {"barra": Fondo.barra(_cadena_t / CANDADO)})
	if _area_cadena.get_meta("prompt") != cadena:
		_area_cadena.set_meta("prompt", cadena)


func _forcejear(hecho: float, suena: bool):
	_cadena_t = hecho
	if suena:
		j.sonido.play_fx("cadena", _area_cadena.global_position)
	_rotular()


## Seis segundos de hierro y el candado sigue cerrado.
func _no_abre():
	_cadena_t = 0.0
	j.sonido.play_fx("candado", _area_cadena.global_position)
	j.hud.aviso(Copy.t("tajamar.candado_no_abre"), 3.0)
	_rotular()


## Cada paso en el agua chapotea y se oye.
func _pisada():
	var n: Vector3 = j.nico.position
	if AGUA.has_point(Vector2(n.x, n.z)) and en_agua(n):
		chapoteo(n)


# --- Armado ---


## El barro de la orilla, en los lotes de afueras (lo llama afueras antes de cerrarlos), y lo que el pasto
## tiene que esquivar.
static func orilla(af) -> void:
	var puntos := contorno()
	var n := puntos.size()
	for i in n:
		var a: Vector2 = puntos[i]
		var b: Vector2 = puntos[(i + 1) % n]
		var medio := (a + b) * .5
		var afuera := (medio - CENTRO).normalized()
		var giro := Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y))
		var p := medio + afuera * .7
		var tono: String = af.BARRO if i % 3 else "#332b20"
		af._p(Vector3(p.x, -.086 + .003 * (i % 3), p.y), Vector3(2.6, .02, a.distance_to(b) + .6), tono, giro, "suelo")
	# El pie del paredón y la playita donde llega el sendero: barro pisado.
	var r := RandomNumberGenerator.new()
	r.seed = 5206
	for k in 30:
		var p := Vector2(r.randf_range(-49.6, -43.4), r.randf_range(50.6, 58.2))
		if k < 9:
			p = Vector2(r.randf_range(-48.4, -46.2), r.randf_range(46.6, 51.0))
		var tam := Vector3(r.randf_range(1.0, 2.0), .02, r.randf_range(.9, 1.7))
		var tono: String = [af.BARRO, "#372f23", "#332b20"][k % 3]
		af._p(Vector3(p.x, -.086 + k * .0004, p.y), tam, tono, Basis(Vector3.UP, r.randf() * TAU), "suelo")
	# El terraplén seco del otro lado del paredón.
	af._p(Vector3(PARED_X + 1.7, -.084, 43.6), Vector3(2.6, .02, 14.6), af.TIERRA, Basis.IDENTITY, "suelo")
	af._evitar_fondo.append(Rect2(-74, 40, 31.5, 20.5))
	af._evitar_fondo.append(Rect2(PARED_X - .8, PARED_Z.x - .6, 3.6, 15.4))


func _armar_agua():
	var puntos := contorno()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := puntos.size()
	for i in n:
		for q in [CENTRO, puntos[(i + 1) % n], puntos[i]]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, NIVEL, q.y))
	var Laguna = load("res://laguna.gd")
	_agua_mat = ShaderMaterial.new()
	_agua_mat.shader = Laguna.sombreador_agua()
	_agua = MeshInstance3D.new()
	_agua.name = "agua"
	_agua.mesh = st.commit()
	_agua.material_override = _agua_mat
	_agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(_agua)
	# La neblina baja: tres planos casi transparentes sobre el agua del oeste, lejos de la orilla donde
	# llega el sendero (y del haz de una linterna parada ahí).
	_niebla_mat = Laguna.material_niebla()
	var plano := QuadMesh.new()
	plano.size = Vector2(15, 9)
	for k in 3:
		var m := MeshInstance3D.new()
		m.name = "niebla_%d" % k
		m.mesh = plano
		m.material_override = _niebla_mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.rotation.x = -PI / 2
		m.position = Vector3(-67.5 + k * 3.2, .24 + k * .1, 46.0 + (k % 2) * 7.0)
		m.visible = false
		raiz.add_child(m)
		_niebla.append(m)


## El paredón de piedra con la compuerta en el medio, la pasarela de tablones arriba y, en la punta del
## sur, los dos escalones con la cadena y el candado.
func _paredon():
	var f = j.fondo
	var st: SurfaceTool = f.lote()
	var r := RandomNumberGenerator.new()
	r.seed = 1987
	var largo := PARED_Z.y - PARED_Z.x
	var hiladas := 5
	var alto_hilada := PARED_ALTO / hiladas
	# Piedra en hiladas trabadas, cada bloque un poco salido y de otro gris; la compuerta deja un vano.
	for h in hiladas:
		var z := PARED_Z.x - (.35 if h % 2 else 0.0)
		while z < PARED_Z.y:
			var tramo := minf(r.randf_range(.7, 1.25), PARED_Z.y - z)
			var centro_z := z + tramo * .5
			z += tramo
			if h >= 3 and absf(centro_z - COMPUERTA_Z) < .75:
				continue
			var tono: String = PIEDRA[r.randi_range(0, PIEDRA.size() - 1)]
			f.caja(
				st,
				Vector3(PARED_X + r.randf_range(-.03, .03), (h + .5) * alto_hilada, centro_z),
				Vector3(PARED_ANCHO + r.randf_range(-.05, .06), alto_hilada - .012, tramo - .02),
				tono
			)
	# El pie, más ancho del lado del agua, con verdín.
	f.caja(
		st, Vector3(PARED_X - .06, .03, PARED_Z.x + largo * .5), Vector3(PARED_ANCHO + .4, .3, largo + .2), "#45463c"
	)
	# La compuerta: dos parantes de hierro, el travesaño con el tornillo y el volante, y la chapa en el vano.
	for lado in [-1.0, 1.0]:
		f.caja(st, Vector3(PARED_X, 1.5, COMPUERTA_Z + lado * .72), Vector3(.12, 2.3, .1), HIERRO)
	f.caja(st, Vector3(PARED_X, 2.62, COMPUERTA_Z), Vector3(.14, .1, 1.6), HIERRO)
	f.tubo(st, Vector3(PARED_X, .9, COMPUERTA_Z), Vector3(PARED_X, 2.86, COMPUERTA_Z), .03, "#4a3a2e")
	f.pieza(
		st,
		"tubo",
		Transform3D(
			Basis(Vector3.RIGHT, 0.0).scaled_local(Vector3(.26, .035, .26)), Vector3(PARED_X, 2.9, COMPUERTA_Z)
		),
		"#5a2f22"
	)
	f.caja(st, Vector3(PARED_X - .2, .86, COMPUERTA_Z), Vector3(.05, .9, 1.36), "#4f3527")
	# La pasarela: tablones sobre el paredón y la baranda de caño del lado del agua.
	var z0 := PARED_Z.x + .2
	while z0 < PARED_Z.y - .1:
		var tabla := minf(2.2, PARED_Z.y - z0)
		for k in 3:
			f.caja(
				st,
				Vector3(PARED_X - .26 + k * .26, PARED_ALTO + .04 + r.randf_range(0, .01), z0 + tabla * .5),
				Vector3(.24, .045, tabla - .03),
				"#6d5a45" if k % 2 else "#7a6650"
			)
		z0 += tabla
	for z in [PARED_Z.x + .3, PARED_Z.x + 3.8, COMPUERTA_Z + 1.3, PARED_Z.y - 3.4, PARED_Z.y - .2]:
		f.caja(st, Vector3(PARED_X - .5, PARED_ALTO + .5, z), Vector3(.045, 1.0, .045), HIERRO)
	f.palo(
		st,
		Vector3(PARED_X - .5, PARED_ALTO + .98, PARED_Z.x + .3),
		Vector3(PARED_X - .5, PARED_ALTO + .98, PARED_Z.y - .2),
		.04,
		HIERRO
	)
	f.palo(
		st,
		Vector3(PARED_X - .5, PARED_ALTO + .52, PARED_Z.x + .3),
		Vector3(PARED_X - .5, PARED_ALTO + .52, PARED_Z.y - .2),
		.03,
		HIERRO
	)
	# Los dos escalones de piedra en la punta del sur.
	for k in 2:
		f.caja(
			st,
			Vector3(PARED_X, (2 - k) * .21 - .06, PARED_Z.y + .22 + k * .44),
			Vector3(PARED_ANCHO, (2 - k) * .42 + .12, .44),
			PIEDRA[k + 1]
		)
	# Los dos caños de la cadena, al pie de los escalones.
	var pie_z := PARED_Z.y + .98
	for lado in [-1.0, 1.0]:
		f.caja(st, Vector3(PARED_X + lado * .5, .49, pie_z), Vector3(.06, 1.22, .06), HIERRO)
	f.malla(st, "paredon", raiz, true)
	# La cadena, en eslabones que cuelgan, y el candado: aparte, sin sombra.
	var fina: SurfaceTool = f.lote()
	var antes := Vector3(PARED_X - .5, .98, pie_z)
	for k in range(1, 11):
		var t := k / 10.0
		var p := Vector3(PARED_X - .5 + t, .98 - sin(t * PI) * .2, pie_z)
		f.palo(fina, antes, p, .028 if k % 2 else .02, "#4d4038" if k % 2 else "#5d4e43")
		antes = p
	f.caja(fina, Vector3(PARED_X + .46, .86, pie_z - .03), Vector3(.07, .09, .035), "#6b6350")
	f.palo(fina, Vector3(PARED_X + .44, .9, pie_z - .03), Vector3(PARED_X + .48, .98, pie_z), .014, "#8a8470")
	f.malla(fina, "cadena", raiz)
	_area_cadena = g.action(raiz, Vector3(PARED_X, .85, pie_z), Vector3(1.2, .8, .4), "tajamar_cadena", "")


## Las paredes: el paredón con su pasarela (no se sube: tiene cadena), los escalones y donde ya no se
## hace pie. Nada revoleado pasa al agua honda.
func _paredes():
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "paredes_tajamar"
	raiz.add_child(cuerpo)
	var largo := PARED_Z.y - PARED_Z.x
	_caja(cuerpo, Vector3(PARED_X, 1.5, PARED_Z.x + largo * .5 + .5), Vector3(PARED_ANCHO + .1, 3.0, largo + 1.0))
	var h := HONDO
	_caja(cuerpo, Vector3(h.end.x, 1.5, h.get_center().y), Vector3(.3, 4.0, h.size.y + .3))
	for z in [h.position.y, h.end.y]:
		_caja(cuerpo, Vector3(h.get_center().x, 1.5, z), Vector3(h.size.x, 4.0, .3))


func _caja(cuerpo: StaticBody3D, pos: Vector3, tam: Vector3):
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	col.position = pos
	cuerpo.add_child(col)


## Juncos y totoras en matas a lo largo del agua, menos donde llega el sendero. Una MultiMesh sin sombra.
func _juncos():
	var r := RandomNumberGenerator.new()
	r.seed = 4406
	var lugares: Array[Transform3D] = []
	var tonos: Array[Color] = []
	var puntos := contorno()
	for i in puntos.size():
		var a: Vector2 = puntos[i]
		# El pie del paredón y la playita quedan limpios: ahí se llega al agua.
		if a.x > -52.0 and a.y > 43.5 and a.y < 57.5:
			continue
		if r.randf() < .25:
			continue
		var afuera := (a - CENTRO).normalized()
		var mata := a + afuera * r.randf_range(-.9, .5)
		for k in r.randi_range(7, 13):
			var p := mata + Vector2(r.randf_range(-1.2, 1.2), r.randf_range(-1.2, 1.2))
			var alto := r.randf_range(.7, 1.7)
			var giro := Basis(Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)).normalized(), .2 * r.randf())
			lugares.append(
				Transform3D(giro.scaled_local(Vector3(.025, alto, .025)), Vector3(p.x, NIVEL + alto * .5 - .05, p.y))
			)
			var seco := r.randf() < .25
			tonos.append(Color("#8a7d55") if seco else Color("#55613a").lerp(Color("#6d7444"), r.randf()))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .9
	var forma := BoxMesh.new()
	forma.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = forma
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		mm.set_instance_color(i, tonos[i])
	var n := MultiMeshInstance3D.new()
	n.name = "juncos"
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(n)


## El teléfono de ella como queda tirado: rojo, de tapa, cerrado, de canto en el barro, medio tapado por
## el agua. Una malla en el árbol desde la carga, oculta hasta que se tira.
func _armar_celular():
	var f = j.fondo
	var st: SurfaceTool = f.lote()
	f.caja(st, Vector3.ZERO, Vector3(.046, .019, .088), "#8f1f1c")
	f.caja(st, Vector3(0, .0105, -.012), Vector3(.03, .002, .024), "#1a1d22")
	f.caja(st, Vector3(0, .0105, .028), Vector3(.012, .002, .012), "#b9b4a6")
	_celular = Node3D.new()
	_celular.name = "celular_cami"
	_celular.position = CELULAR
	_celular.rotation = Vector3(.22, .7, .12)
	raiz.add_child(_celular)
	f.malla(st, "malla", _celular)
	_celular.visible = false
