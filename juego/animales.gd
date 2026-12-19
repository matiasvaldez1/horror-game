extends Node3D
## Los animales del campo: dos caballos a soga bajo el árbol seco, las vacas del potrero del molino, la bandada
## de cotorras de los álamos, los conejos que cruzan los caminos, las gallinas sueltas de la chacra y dos gatos
## (el del contenedor del playón y el negro de la chacra). Chiquito los nota (perro.notar).
## Vive en turno.gd como `j.animales`. Rigs de cajas por código, con dos versiones según la distancia y proceso
## por cercanía (docs/Rendimiento.md): los caballos, las vacas y las gallinas se arman en sectores diferidos.
## Los WAV propios salen de herramientas/sonidos_animales.py.
##
## PARA LA HISTORIA (tanda C):
##   vacas_mirar(punto, segundos := 40.0) -> int
##       Todas las vacas dejan de comer, se dan vuelta y miran el mismo punto del campo, calladas, hasta que
##       pasan los segundos o se llama a vacas_soltar(). Pensado para la tormenta: un relámpago y están todas
##       mirando para el mismo lado, donde no hay nada. Devuelve cuántas miran.
##   vacas_soltar()                       Vuelven a lo suyo.
##   vacas_miran() -> bool                Si están mirando.
##   presencia(punto, segundos := 6.0)    Alguien que no se ve: Chiquito mira y gruñe bajito, los caballos levantan
##                                        la cabeza y resoplan, las vacas miran, las gallinas se alejan, el gato
##                                        se sube a algo y la bandada se vuela si está cerca. Ningún animal ladra.
##   oir(punto, fuerte := false)          Un ruido: miran hacia ahí. Fuerte (un portazo, un tiro de caño de
##                                        escape) espanta a los caballos y vuela a las cotorras.
##   callar(segundos)                     El silencio: ningún animal hace ruido ni se mueve de golpe; se quedan
##                                        duros, con la cabeza levantada. También cuando el campo calla
##                                        (j.sonido.campo.silencio).
##   mostrar(especie, valor)              Saca o devuelve una especie ("caballos", "vacas", "cotorras", "conejos",
##                                        "gallinas", "gatos") para un tramo que no la quiera en cuadro.
##
## Solos: los truenos espantan a los caballos y cacarean las gallinas; con tormenta las vacas se amontonan con
## la cola al viento; de noche las vacas se echan, las gallinas se guardan y los conejos cruzan más seguido. Los
## cimarrones, el zorro y la rama del campo sonoro también los oyen (y Chiquito con ellos).
const Copy = preload("res://copy.gd")
const Relieve = preload("res://relieve.gd")
const Cercania = preload("res://cercania.gd")

const SUELO := -.09
## Hasta dónde se dibuja el rig completo y desde dónde va el bulto de una malla.
const DETALLE := 30.0
const LEJOS := 120.0
const CHICOS := 32.0
## Caballos a soga entre el maizal y el arado, cerca del árbol seco de afueras.gd: [estaca, largo, pelo, crin].
const CABALLOS := [
	[Vector3(30.5, SUELO, -58.), 7.0, "#3a271d", "#14100d"],
	[Vector3(35.5, SUELO, -64.5), 6.5, "#8f8c86", "#3e3c39"],
]
const ZONA_CABALLOS := Rect2(23., -72., 19., 22.)
## El potrero del molino y el tanque australiano, frente a la ruta. El alambrado de la ruta está en z = -31,5.
const POTRERO := Rect2(89., -70., 22., 36.)
const ALAMBRADO_Z := -33.0
const OBSTACULOS_POTRERO := [
	[Vector3(100., 0, -56.), 2.2], [Vector3(108.5, 0, -61.), 5.3], [Vector3(102.4, 0, -61.), 1.7]
]
## Donde se amontonan con la tormenta: el rincón más reparado, contra el maizal.
const TROPA := Vector3(96.5, SUELO, -44.)
const VACAS := [
	["#1d1b1a", "#1d1b1a"],
	["#1d1b1a", "#1d1b1a"],
	["#4f2c20", "#4f2c20"],
	["#5c3323", "#d9cfbf"],
	["#24201e", "#24201e"],
]
## Gallinas sueltas entre el corral y el gallinero, y en el arado de atrás.
const ZONAS_GALLINAS := [Rect2(54.6, 12.3, 6.2, 4.1), Rect2(61.3, 12.3, 7.4, 12.5)]
const GALLINAS := ["#bd5326", "#efe1bf", "#8a4a24", "#efe1bf"]
## Gatos: [pelo, oscuro, piso, centro de paso, lugares]. Cada lugar alto lleva su pie: desde ahí salta.
const GATOS := [
	[
		"#77736b",
		"#3e3b37",
		0.0,
		Vector3(15.9, 0, -6.8),
		[
			{"p": Vector3(14.6, 1.15, -5.35), "pie": Vector3(14.6, 0, -6.35)},
			{"p": Vector3(18.0, 1.46, -8.0), "pie": Vector3(17.3, 0, -8.0)},
			{"p": Vector3(18.0, 1.46, -2.0), "pie": Vector3(17.3, 0, -2.0)},
			{"p": Vector3(12.6, 0, -7.4)},
			{"p": Vector3(16.8, 0, -3.2)},
		]
	],
	[
		"#1b1a19",
		"#0d0c0c",
		SUELO,
		Vector3(60.0, SUELO, 14.0),
		[
			{"p": Vector3(64.0, .81, 11.5), "pie": Vector3(64.0, SUELO, 12.4)},
			{"p": Vector3(58.5, .81, 11.5), "pie": Vector3(58.5, SUELO, 12.4)},
			{"p": Vector3(59.7, 1.6, 17.97), "pie": Vector3(59.7, SUELO, 16.1)},
			{"p": Vector3(57.0, SUELO, 13.6)},
			{"p": Vector3(62.5, SUELO, 14.6)},
			{"p": Vector3(55.6, SUELO, 13.2)},
		]
	],
]
const COTORRAS := 10
## Por donde no cruza un conejo: la estación y el centro del pueblo.
const SIN_CONEJOS := [Rect2(-22., -20., 44., 34.), Rect2(36., 46., 64., 80.)]


## Un animal: la raíz se mueve y gira; las piezas cuelgan de ella.
class Bicho:
	extends RefCounted
	var n: Node3D
	var detalle: Node3D
	var cuello: Node3D
	var cabeza: Node3D
	var cola: Node3D
	var patas: Array[Node3D] = []
	var alas: Array[Node3D] = []
	var estado := ""
	var t := 0.0
	var espera := 0.0
	var meta := Vector3.ZERO
	var vel := 0.0
	var fase := 0.0
	var paso := 0.0
	var mira := Vector3.INF
	var come := 0.0
	var alerta := 0.0
	var echada := 0.0
	var estaca := Vector3.ZERO
	var largo := 0.0
	var soga: MeshInstance3D
	var camino: Array = []
	var lugar := 0
	var alto := false
	var salto_desde := Vector3.ZERO
	var sentado := 0.0


## Una especie: su raíz (la que se oculta con mostrar) y sus animales. Se mueve a 12 Hz salvo de cerca.
class Grupo:
	extends RefCounted
	var raiz: Node3D
	var bichos: Array[Bicho] = []
	var acumulado := 0.0
	var centro := Vector3.ZERO
	var visible := true
	var sector := ""


var j
var g
var azar := RandomNumberGenerator.new()
var grupos := {}
var reloj := 0.0
## Lo que sonó, para las pruebas: los últimos ids.
var oidos: Array[String] = []
## Veces que cada cosa pasó, para las pruebas y el panel: "espantos", "vuelos", "conejos", "saltos", "huidas".
var cuenta := {"espantos": 0, "vuelos": 0, "conejos": 0, "saltos": 0, "huidas": 0, "notados": 0}
var _callar := 0.0
var _mirada := Vector3.INF
var _mirada_t := 0.0
var _truenos := 0
var _campo_cuenta := 0
var _mugido := 30.0
var _cacareo := 0.0
var _resoplido := 0.0
var _palmadas := 0
## Cotorras: árboles donde se posan (centro, copas), bandada en el aire y la malla de todas.
var arboledas: Array = []
var bandada := {"arboleda": 0, "vuela": false, "t": 0.0, "dura": 0.0, "calma": 0.0}
var _aves: Array = []
var _multi: MultiMesh
## Conejos: uno o dos a la vez, cerca de Nico.
var _conejos: Array[Bicho] = []
var proximo_conejo := 50.0
var _nico_antes := Vector3.ZERO
var _material: StandardMaterial3D


func montar(juego):
	j = juego
	g = j.g
	name = "animales"
	azar.seed = 1106
	var c = j.cercania
	grupos.caballos = _grupo("caballos")
	grupos.vacas = _grupo("vacas")
	grupos.gallinas = _grupo("gallinas")
	c.diferir("caballos", ZONA_CABALLOS, _armar_caballos, 70.0)
	c.diferir("vacas", POTRERO, _armar_vacas, 70.0)
	c.diferir("gallinas", Rect2(54.6, 12.3, 14.1, 12.5), _armar_gallinas, 36.0)
	grupos.gatos = _grupo("gatos")
	grupos.gatos.raiz = Node3D.new()
	grupos.gatos.raiz.name = "gatos"
	add_child(grupos.gatos.raiz)
	for i in GATOS.size():
		_armar_gato(i)
	grupos.conejos = _grupo("conejos")
	grupos.conejos.raiz = Node3D.new()
	grupos.conejos.raiz.name = "conejos"
	add_child(grupos.conejos.raiz)
	for i in 2:
		_armar_conejo()
	grupos.cotorras = _grupo("cotorras")
	_armar_cotorras()
	_truenos = j.clima.truenos


func _grupo(id: String) -> Grupo:
	var gr := Grupo.new()
	gr.sector = id
	return gr


# --- API de la historia ---


func vacas_mirar(punto: Vector3, segundos := 40.0) -> int:
	_mirada = Vector3(punto.x, 0, punto.z)
	_mirada_t = segundos
	return grupos.vacas.bichos.size() if grupos.vacas.visible else 0


func vacas_soltar() -> void:
	_mirada_t = 0.0
	_mirada = Vector3.INF


func vacas_miran() -> bool:
	return _mirada_t > 0.0


func presencia(punto: Vector3, segundos := 6.0) -> void:
	_notar(punto, true, segundos)


func oir(punto: Vector3, fuerte := false) -> void:
	_notar(punto, fuerte, 4.0, not fuerte)


func callar(segundos: float) -> void:
	_callar = maxf(_callar, segundos)


func callados() -> bool:
	if _callar > 0.0:
		return true
	var campo = j.sonido.campo if j and j.sonido else null
	return campo != null and campo.callado()


func mostrar(especie: String, valor: bool) -> void:
	if not grupos.has(especie):
		push_warning("Especie desconocida: " + especie)
		return
	var gr: Grupo = grupos[especie]
	gr.visible = valor
	if gr.raiz:
		gr.raiz.visible = valor
	if especie == "cotorras":
		_volando(false)
	if especie == "conejos" and not valor:
		for b in _conejos:
			b.estado = ""
			b.n.hide()


## Lo que nota cada animal. `presencia`: alguien; si no, un ruido (fuerte o no).
func _notar(punto: Vector3, presencia_: bool, segundos: float, suave := false) -> void:
	cuenta.notados += 1
	var plano := Vector3(punto.x, 0, punto.z)
	if j.perro and j.perro.has_method("notar"):
		j.perro.notar(punto, presencia_ and not suave)
	for b in _bichos("caballos"):
		if _plano(b.n.position).distance_to(plano) > 60.0:
			continue
		if presencia_ and not suave:
			_espantar(b, plano)
		else:
			_mirar_a(b, plano, segundos)
	if presencia_ and _resoplido <= 0.0 and not _bichos("caballos").is_empty():
		_resoplido = 8.0
		var b: Bicho = _bichos("caballos")[0]
		if _plano(b.n.position).distance_to(plano) < 60.0:
			_sonar("animal_resoplido", b.cabeza.global_position)
	for b in _bichos("vacas"):
		if _plano(b.n.position).distance_to(plano) < 70.0:
			_mirar_a(b, plano, segundos)
	for b in _bichos("gallinas"):
		if _plano(b.n.position).distance_to(plano) < 12.0:
			_huir(b, plano)
	for b in _bichos("gatos"):
		if _plano(b.n.position).distance_to(plano) < 15.0 and not b.alto:
			_gato_a_lo_alto(b)
	if not suave and arboledas.size() > 1 and not bandada.vuela:
		var centro: Vector3 = arboledas[bandada.arboleda].centro
		if _plano(centro).distance_to(plano) < (25.0 if presencia_ else 40.0):
			_volar(plano)


# --- Utilidades ---


func _bichos(especie: String) -> Array[Bicho]:
	var gr: Grupo = grupos[especie]
	var ninguno: Array[Bicho] = []
	return gr.bichos if gr.visible else ninguno


func _plano(p: Vector3) -> Vector3:
	return Vector3(p.x, 0, p.z)


## Dónde está Nico, si es él quien mira. En la portada, las charlas o los cortes, en ningún lado.
func _nico() -> Vector3:
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null or cam != j.nico.cam or not j.nico.is_inside_tree():
		return Vector3.INF
	return j.nico.global_position


func _ojo() -> Vector3:
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam and cam.is_inside_tree():
		return cam.global_position
	return j.nico.global_position


func _noche() -> bool:
	var m: float = j.historia.minutos
	return m >= 1230.0 or m < 390.0


func _tormenta() -> bool:
	return j.clima.intensidad > .72


func _sonar(id: String, pos: Vector3) -> void:
	if callados():
		return
	oidos.append(id)
	if oidos.size() > 64:
		oidos.pop_front()
	j.sonido.play_fx(id, pos)


## Gira hacia `meta` y avanza a `vel` m/s cuando ya mira para ese lado. Devuelve true al llegar.
func _andar(b: Bicho, meta: Vector3, vel: float, dt: float, giro := 2.5) -> bool:
	var p := b.n.position
	var rumbo := Vector3(meta.x - p.x, 0, meta.z - p.z)
	var d := rumbo.length()
	if d < .2:
		b.vel = move_toward(b.vel, 0.0, dt * 4.0)
		return true
	b.n.rotation.y = lerp_angle(b.n.rotation.y, atan2(rumbo.x, rumbo.z), minf(1.0, dt * giro))
	var frente := Vector3(sin(b.n.rotation.y), 0, cos(b.n.rotation.y))
	var alinea := clampf(frente.dot(rumbo / d), 0.0, 1.0)
	b.vel = move_toward(b.vel, vel * alinea * alinea, dt * vel * 2.0)
	b.n.position += frente * minf(b.vel * dt, d)
	return false


func _parar(b: Bicho, dt: float) -> void:
	b.vel = move_toward(b.vel, 0.0, dt * 4.0)
	if b.vel > 0.0:
		b.n.position += Vector3(sin(b.n.rotation.y), 0, cos(b.n.rotation.y)) * b.vel * dt


func _girar_hacia(b: Bicho, punto: Vector3, dt: float, vel := 1.2) -> void:
	var r := _plano(punto) - _plano(b.n.position)
	if r.length_squared() > .01:
		b.n.rotation.y = lerp_angle(b.n.rotation.y, atan2(r.x, r.z), minf(1.0, dt * vel))


## Patas al paso o al trote, pares en diagonal.
func _patas(b: Bicho, dt: float, zancada: float, amplitud := .42) -> void:
	b.paso += b.vel * dt / zancada * TAU
	var fuerza := clampf(b.vel / .5, 0.0, 1.0) * amplitud
	for i in b.patas.size():
		var desfase := 0.0 if i == 0 or i == 3 else PI
		b.patas[i].rotation.x = sin(b.paso + desfase) * fuerza


## Cuello y cabeza: `come` baja la cabeza al pasto; `mira` gira el cuello hacia un punto (lo que no
## alcanza el cuello lo gira el cuerpo, despacio).
func _cabeza(b: Bicho, dt: float, arriba: Vector2, abajo: Vector2) -> void:
	var yaw := 0.0
	if b.mira != Vector3.INF:
		var local := b.n.to_local(Vector3(b.mira.x, b.n.global_position.y, b.mira.z))
		yaw = atan2(local.x, local.z)
		if absf(yaw) > .75:
			_girar_hacia(b, b.mira, dt, .9)
		yaw = clampf(yaw, -.75, .75)
	var c := clampf(b.come, 0.0, 1.0)
	var x_cuello := lerpf(arriba.x, abajo.x, c)
	var x_cabeza := lerpf(arriba.y, abajo.y, c)
	if b.alerta > 0.0:
		x_cuello -= .25 * minf(1.0, b.alerta)
	# Mastica: la cabeza tiembla apenas mientras come.
	x_cabeza += .05 * sin(reloj * 9.0 + b.fase) * c
	b.cuello.rotation.x = lerp_angle(b.cuello.rotation.x, x_cuello, minf(1.0, dt * 2.5))
	b.cuello.rotation.y = lerp_angle(b.cuello.rotation.y, yaw * .7, minf(1.0, dt * 3.0))
	b.cabeza.rotation.x = lerp_angle(b.cabeza.rotation.x, x_cabeza, minf(1.0, dt * 2.5))
	b.cabeza.rotation.y = lerp_angle(b.cabeza.rotation.y, yaw * .3, minf(1.0, dt * 3.0))


func _colear(b: Bicho, dt: float, inquieto: bool) -> void:
	var f := 7.0 if inquieto else 3.2
	var a := .55 if inquieto else .32 * smoothstep(.2, .9, sin(reloj * .37 + b.fase))
	b.cola.rotation.z = sin(reloj * f + b.fase * 3.0) * a
	b.cola.rotation.x = lerp_angle(b.cola.rotation.x, .45 if inquieto else .1, minf(1.0, dt * 2.0))


func _mirar_a(b: Bicho, punto: Vector3, segundos: float) -> void:
	b.mira = punto
	b.alerta = maxf(b.alerta, segundos)
	b.come = 0.0


# --- Proceso ---


func _process(dt: float) -> void:
	if j == null or j.pausa:
		return
	dt = minf(dt, .25)
	reloj += dt
	_callar = maxf(0.0, _callar - dt)
	_resoplido = maxf(0.0, _resoplido - dt)
	_cacareo = maxf(0.0, _cacareo - dt)
	if _mirada_t > 0.0:
		_mirada_t -= dt
		if _mirada_t <= 0.0:
			vacas_soltar()
	_escuchar()
	var ojo := _ojo()
	for especie in ["caballos", "vacas", "gallinas", "gatos"]:
		var gr: Grupo = grupos[especie]
		if gr.raiz == null or not gr.visible or not gr.raiz.is_inside_tree() or not gr.raiz.can_process():
			continue
		gr.acumulado += dt
		if gr.acumulado < 1.0 / 12.0 and _plano(gr.centro).distance_squared_to(_plano(ojo)) > 400.0:
			continue
		var paso := minf(gr.acumulado, .25)
		gr.acumulado = 0.0
		call("_mover_" + especie, gr, paso)
	if grupos.cotorras.visible:
		_mover_cotorras(dt)
	if grupos.conejos.visible:
		_mover_conejos(dt)


## Truenos y sonidos del campo: los oyen todos.
func _escuchar() -> void:
	if j.clima.truenos != _truenos:
		_truenos = j.clima.truenos
		var cerca: bool = j.clima.ultima_demora < 4.0
		_trueno(cerca)
	var campo = j.sonido.campo
	if campo and campo.cuenta != _campo_cuenta:
		var nuevos: int = campo.cuenta - _campo_cuenta
		_campo_cuenta = campo.cuenta
		if nuevos > 0 and not campo.sonados.is_empty():
			var ultimo: Array = campo.sonados[-1]
			var tipo: String = ultimo[0]
			if tipo in ["cimarrones", "zorro", "rama", "remate", "silbido"]:
				var donde := _donde_suena(campo, ultimo[1])
				if donde != Vector3.INF:
					oir(donde, tipo == "cimarrones")


func _donde_suena(campo, clip: String) -> Vector3:
	var buscado = j.sonido._clip(clip)
	var mejor: AudioStreamPlayer3D = null
	for f in campo._voces:
		if buscado and f.stream == buscado:
			if mejor == null or f.get_meta("fin") > mejor.get_meta("fin"):
				mejor = f
	return mejor.global_position if mejor else Vector3.INF


func _trueno(cerca: bool) -> void:
	for b in _bichos("caballos"):
		if cerca or azar.randf() < .5:
			var desde := b.n.position + Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized() * 5.0
			_espantar(b, desde)
		else:
			b.alerta = maxf(b.alerta, 4.0)
	for b in _bichos("vacas"):
		b.alerta = maxf(b.alerta, 3.0)
		b.come = 0.0
	if not _bichos("gallinas").is_empty() and cerca:
		var b: Bicho = _bichos("gallinas")[0]
		_cacarear(b.n.position)
	for b in _bichos("gatos"):
		if cerca and not b.alto:
			_gato_a_lo_alto(b)
	if cerca and arboledas.size() > 1 and not bandada.vuela and not _noche():
		_volar(arboledas[bandada.arboleda].centro + Vector3(8, 0, 0))


# --- Rigs ---


## Un cuadrúpedo: cuerpo, cuatro patas, cola, cuello con cabeza, y un bulto de una malla para lejos.
## `m`: medidas [ancho, alto del cuerpo, largo, alto de la cadera, cuello, cabeza].
func _cuadrupedo(padre: Node3D, m: Array, pelo: String, oscuro: String, cara: String) -> Bicho:
	var b := Bicho.new()
	b.n = Node3D.new()
	padre.add_child(b.n)
	b.detalle = Node3D.new()
	b.detalle.name = "detalle"
	b.n.add_child(b.detalle)
	var ancho: float = m[0]
	var alto: float = m[1]
	var largo: float = m[2]
	var cadera: float = m[3]
	var y := cadera + alto * .45
	var bulto := Node3D.new()
	bulto.name = "bulto"
	b.n.add_child(bulto)
	for raiz in [b.detalle, bulto]:
		g.box(raiz, Vector3(0, y, 0), Vector3(ancho, alto, largo), pelo)
		g.box(raiz, Vector3(0, y + alto * .08, largo * .47), Vector3(ancho * .92, alto * .95, largo * .2), pelo)
		g.box(raiz, Vector3(0, y + alto * .12, -largo * .46), Vector3(ancho * 1.02, alto * .9, largo * .18), pelo)
		g.box(raiz, Vector3(0, y - alto * .45, 0), Vector3(ancho * .8, alto * .12, largo * .6), oscuro)
	for i in 4:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var z := largo * .38 * (1.0 if i < 2 else -1.0)
		var pie := Vector3(ancho * .32 * lado, cadera, z)
		var pata := Node3D.new()
		b.detalle.add_child(pata)
		pata.position = pie
		g.box(pata, Vector3(0, -cadera * .5, 0), Vector3(ancho * .2, cadera, ancho * .22), pelo)
		g.box(pata, Vector3(0, -cadera + .06, .01), Vector3(ancho * .23, .12, ancho * .26), oscuro)
		_juntar(pata)
		b.patas.append(pata)
		g.box(bulto, pie + Vector3(0, -cadera * .5, 0), Vector3(ancho * .2, cadera, ancho * .22), pelo)
	b.cola = Node3D.new()
	b.detalle.add_child(b.cola)
	b.cola.position = Vector3(0, y + alto * .4, -largo * .55)
	g.box(b.cola, Vector3(0, -alto * .65, -.03), Vector3(.08, alto * 1.3, .07), pelo)
	g.box(b.cola, Vector3(0, -alto * 1.25, -.03), Vector3(.13, alto * .35, .12), oscuro)
	_juntar(b.cola)
	_juntar(b.detalle)
	_juntar(bulto, false)
	# Cuello hacia arriba (su +Y) y la cabeza hacia adelante (su +Z), con sus pivotes en la cruz y la nuca.
	var cuello: float = m[4]
	var cabeza: float = m[5]
	b.cuello = Node3D.new()
	b.n.add_child(b.cuello)
	b.cuello.position = Vector3(0, y + alto * .3, largo * .5)
	g.box(b.cuello, Vector3(0, cuello * .5, 0), Vector3(ancho * .5, cuello, ancho * .62), pelo)
	b.cabeza = Node3D.new()
	b.cuello.add_child(b.cabeza)
	b.cabeza.position = Vector3(0, cuello, .02)
	g.box(b.cabeza, Vector3(0, 0, cabeza * .45), Vector3(ancho * .42, ancho * .45, cabeza), cara)
	var hocico := Color(cara).darkened(.35).to_html(false)
	g.box(b.cabeza, Vector3(0, -.02, cabeza * .92), Vector3(ancho * .36, ancho * .36, cabeza * .18), hocico)
	for lado in [-1.0, 1.0]:
		g.box(b.cabeza, Vector3(ancho * .14 * lado, ancho * .3, -.02), Vector3(.05, .14, .07), oscuro)
		g.box(b.cabeza, Vector3(ancho * .215 * lado, ancho * .08, cabeza * .3), Vector3(.02, .045, .045), "#0b0908")
	b.fase = azar.randf() * TAU
	return b


## Después de los agregados de cada especie (crin, cuernos): junta el cuello y la cabeza y reparte las distancias.
func _cerrar(b: Bicho) -> void:
	_juntar(b.cuello)
	_juntar(b.cabeza)
	var bulto: Node3D = b.n.get_node("bulto")
	Cercania.niveles(b.detalle, bulto, DETALLE)
	Cercania.detalle(b.cuello, LEJOS)
	for n in Cercania._geometrias(bulto):
		n.visibility_range_end = LEJOS
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Junta las cajas hijas de `raiz` en una sola malla con el color en los vértices: una llamada de dibujo por
## pieza que se mueve. Como taller.fundir, pero sin celdas (un animal entero cae en varias).
func _juntar(raiz: Node3D, sombra := true) -> void:
	var cajas: Array[MeshInstance3D] = []
	for n in raiz.get_children():
		if n is MeshInstance3D and n.mesh is BoxMesh and n.material_override is StandardMaterial3D:
			if not n.material_override.emission_enabled:
				cajas.append(n)
	if cajas.size() < 2:
		if cajas.size() == 1 and not sombra:
			cajas[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = .92
	var cubo := (cajas[0].mesh as BoxMesh).get_mesh_arrays()
	var vertices: PackedVector3Array = cubo[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = cubo[Mesh.ARRAY_NORMAL]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in cajas:
		var t: Transform3D = n.transform
		var giro := t.basis.inverse().transposed()
		var tinte: Color = n.material_override.albedo_color
		for i in cubo[Mesh.ARRAY_INDEX]:
			st.set_color(tinte)
			st.set_normal((giro * normales[i]).normalized())
			st.add_vertex(t * vertices[i])
		raiz.remove_child(n)
		n.queue_free()
	var junta := MeshInstance3D.new()
	junta.name = "junta"
	junta.mesh = st.commit()
	junta.material_override = _material
	junta.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	raiz.add_child(junta)
	raiz.move_child(junta, 0)


## Cuerpo sólido que acompaña al animal: Nico no lo atraviesa. En la capa del escenario.
func _solido(b: Bicho, tam: Vector3) -> void:
	var cuerpo := AnimatableBody3D.new()
	cuerpo.sync_to_physics = false
	cuerpo.collision_layer = 1
	cuerpo.collision_mask = 0
	b.n.add_child(cuerpo)
	cuerpo.position = Vector3(0, tam.y * .5, 0)
	g.shape(cuerpo, tam)


# --- Caballos ---


func _armar_caballos(raiz: Node3D) -> void:
	var gr: Grupo = grupos.caballos
	gr.raiz = Node3D.new()
	gr.raiz.name = "caballos"
	raiz.add_child(gr.raiz)
	gr.raiz.visible = gr.visible
	gr.centro = Vector3(ZONA_CABALLOS.get_center().x, 0, ZONA_CABALLOS.get_center().y)
	var estacas := Node3D.new()
	gr.raiz.add_child(estacas)
	for i in CABALLOS.size():
		var datos: Array = CABALLOS[i]
		var b := _cuadrupedo(gr.raiz, [.52, .74, 1.8, .9, .78, .62], datos[2], datos[3], datos[2])
		# Crin sobre el cuello y una mancha en la frente del zaino.
		g.box(b.cuello, Vector3(0, .42, -.17), Vector3(.07, .8, .08), datos[3])
		if i == 0:
			g.box(b.cabeza, Vector3(0, .1, .3), Vector3(.06, .02, .12), "#d9cfbd")
		_cerrar(b)
		b.estaca = datos[0]
		b.largo = datos[1]
		b.n.position = b.estaca + Vector3(azar.randf_range(-2, 2), 0, azar.randf_range(1, 3))
		b.n.position.y = SUELO
		b.n.rotation.y = azar.randf() * TAU
		b.estado = "pastar"
		b.meta = b.n.position
		b.come = 1.0
		b.espera = azar.randf_range(4, 12)
		_solido(b, Vector3(.6, 1.6, 1.9))
		g.action(
			b.n, Vector3(0, 1.3, .55), Vector3(.9, 1.0, 2.2), "animal_caballo%d" % i, Copy.t("animales.caballo_prompt")
		)
		g.box(estacas, b.estaca + Vector3(0, .28, 0), Vector3(.07, .56, .07), "#5a4332")
		b.soga = g.box(gr.raiz, b.estaca, Vector3.ONE, "#b39a6e")
		b.soga.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.soga.visibility_range_end = 60.0
		gr.bichos.append(b)
	_juntar(estacas)


func _mover_caballos(gr: Grupo, dt: float) -> void:
	var nico := _nico()
	var noche := _noche()
	var tormenta := _tormenta()
	var quietos := callados()
	for b in gr.bichos:
		b.t += dt
		b.alerta = maxf(0.0, b.alerta - dt)
		var cerca := nico != Vector3.INF and _plano(b.n.position).distance_to(_plano(nico)) < 10.0
		if b.alerta <= 0.0 and b.estado == "mirar" and not cerca:
			b.mira = Vector3.INF
			b.estado = "pastar"
			b.t = 0.0
		if quietos:
			if b.estado == "espantado":
				b.estado = "mirar"
				b.t = 0.0
			_parar(b, dt)
			b.come = move_toward(b.come, 0.0, dt)
			b.alerta = maxf(b.alerta, .5)
		else:
			match b.estado:
				"pastar":
					b.mira = Vector3.INF
					var ganas := .35 if noche else (.15 if tormenta else 1.0)
					b.come = move_toward(b.come, ganas if fmod(b.fase + b.t * .07, 1.0) < .75 else 0.0, dt * .6)
					if _andar(b, b.meta, .55, dt) and b.t > b.espera and not noche:
						b.meta = _en_soga(
							b, b.n.position + Vector3(azar.randf_range(-3, 3), 0, azar.randf_range(-3, 3))
						)
						b.espera = azar.randf_range(6, 16)
						b.t = 0.0
					if tormenta:
						# La grupa al viento.
						_girar_hacia(b, b.n.position + j.clima.RUMBO, dt, .4)
					if cerca or b.alerta > 0.0:
						b.estado = "mirar"
						b.t = 0.0
				"mirar":
					_parar(b, dt)
					b.come = move_toward(b.come, 0.0, dt * 2.0)
					if cerca:
						b.mira = nico
						b.alerta = maxf(b.alerta, 1.0)
				"espantado":
					b.come = 0.0
					b.alerta = maxf(b.alerta, 2.0)
					if _andar(b, b.meta, 3.4, dt, 5.0) or b.t > 4.5:
						b.estado = "mirar"
						b.t = 0.0
						b.alerta = 5.0
		_soga(b)
		_cabeza(b, dt, Vector2(.8, .2), Vector2(2.4, -.8))
		_colear(b, dt, b.estado == "espantado" or tormenta)
		_patas(b, dt, 1.6 if b.vel < 1.5 else 2.4, .32 if b.vel < 1.5 else .6)


func _en_soga(b: Bicho, p: Vector3) -> Vector3:
	var r := _plano(p) - _plano(b.estaca)
	if r.length() > b.largo - .4:
		r = r.normalized() * (b.largo - .4)
	var q := b.estaca + r
	q.y = SUELO
	return q


## La soga del bozal a la estaca; si el caballo tira, no lo deja pasar del largo.
func _soga(b: Bicho) -> void:
	var r := _plano(b.n.position) - _plano(b.estaca)
	if r.length() > b.largo:
		b.n.position = b.estaca + r.normalized() * b.largo
		b.n.position.y = SUELO
	var desde := b.estaca + Vector3.UP * .52
	var hasta := b.cabeza.global_position + b.cabeza.global_basis.z * .15 - Vector3.UP * .1
	var d := hasta - desde
	if d.length() < .05:
		return
	var eje := d.normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.FORWARD
	b.soga.global_transform = Transform3D(
		Basis.looking_at(eje, ref).scaled(Vector3(.025, .025, d.length())), (desde + hasta) * .5
	)


func _espantar(b: Bicho, desde: Vector3) -> void:
	if b.estado == "espantado":
		return
	# En el silencio no se mueven de golpe: levantan la cabeza y se quedan duros.
	if callados():
		_mirar_a(b, desde, 4.0)
		return
	cuenta.espantos += 1
	var lejos := _plano(b.n.position) - _plano(desde)
	if lejos.length_squared() < .01:
		lejos = Vector3(1, 0, 0)
	b.meta = _en_soga(b, b.n.position + lejos.normalized() * azar.randf_range(5, 8))
	# Contra la soga gira en redondo.
	if _plano(b.meta).distance_to(_plano(b.n.position)) < 2.0:
		var r := _plano(b.n.position) - _plano(b.estaca)
		b.meta = b.estaca + r.rotated(Vector3.UP, 1.6 * (1.0 if azar.randf() < .5 else -1.0))
		b.meta.y = SUELO
	b.estado = "espantado"
	b.t = 0.0
	b.mira = desde
	_sonar("animal_cascos", b.n.global_position)
	if azar.randf() < .6:
		_sonar("animal_relincho", b.cabeza.global_position)
	if j.perro and j.perro.has_method("notar"):
		j.perro.notar(b.n.global_position, false)


func accion(id: String) -> bool:
	if not id.begins_with("animal_caballo"):
		return false
	var i := int(id.trim_prefix("animal_caballo"))
	var bichos: Array[Bicho] = grupos.caballos.bichos
	if i < 0 or i >= bichos.size():
		return false
	var b := bichos[i]
	_palmadas += 1
	if b.estado == "espantado" or b.alerta > 1.5 or _tormenta() or vacas_miran() or callados():
		j.hud.aviso(Copy.t("animales.caballo_espantado"), 4.0)
		return true
	b.estado = "mirar"
	b.mira = j.nico.global_position
	b.alerta = 3.0
	b.t = 0.0
	_sonar("animal_resoplido", b.cabeza.global_position)
	var texto := Copy.t("animales.caballo_palmea") if _palmadas % 2 == 1 else Copy.t("animales.caballo_palmea.otra")
	j.hud.aviso(texto, 4.0)
	return true


# --- Vacas ---


func _armar_vacas(raiz: Node3D) -> void:
	var gr: Grupo = grupos.vacas
	gr.raiz = Node3D.new()
	gr.raiz.name = "vacas"
	raiz.add_child(gr.raiz)
	gr.raiz.visible = gr.visible
	gr.centro = Vector3(POTRERO.get_center().x, 0, POTRERO.get_center().y)
	for i in VACAS.size():
		var datos: Array = VACAS[i]
		var b := _cuadrupedo(gr.raiz, [.72, .74, 1.55, .66, .46, .5], datos[0], "#141110", datos[1])
		for lado in [-1.0, 1.0]:
			g.box(b.cabeza, Vector3(.17 * lado, .2, .02), Vector3(.13, .035, .035), "#d8cdb4")
		_cerrar(b)
		b.n.position = _en_potrero(TROPA + Vector3(azar.randf_range(-8, 12), 0, azar.randf_range(-14, 8)))
		b.n.rotation.y = azar.randf() * TAU
		b.estado = "pastar"
		b.meta = b.n.position
		b.come = 1.0
		b.espera = azar.randf_range(4, 14)
		_solido(b, Vector3(.8, 1.4, 1.9))
		gr.bichos.append(b)


func _en_potrero(p: Vector3) -> Vector3:
	var q := Vector3(
		clampf(p.x, POTRERO.position.x, POTRERO.end.x), SUELO, clampf(p.z, POTRERO.position.y, POTRERO.end.y)
	)
	for o: Array in OBSTACULOS_POTRERO:
		var c: Vector3 = o[0]
		var r := Vector3(q.x - c.x, 0, q.z - c.z)
		if r.length() < o[1]:
			r = (r if r.length_squared() > .01 else Vector3.RIGHT).normalized() * o[1]
			q = Vector3(c.x + r.x, SUELO, c.z + r.z)
	return q


func _mover_vacas(gr: Grupo, dt: float) -> void:
	var nico := _nico()
	var noche := _noche()
	var tormenta := _tormenta()
	var quietas := callados()
	var mirando := _mirada_t > 0.0
	# Nico del lado de la ruta, frente al alambrado: se arriman a mirarlo.
	var curiosas := (
		nico != Vector3.INF
		and nico.z > -31.5
		and nico.z < -13.0
		and nico.x > POTRERO.position.x - 8.0
		and nico.x < POTRERO.end.x + 8.0
	)
	for i in gr.bichos.size():
		var b := gr.bichos[i]
		b.t += dt
		b.alerta = maxf(0.0, b.alerta - dt)
		var hacia_echarse := 1.0 if noche and i % 5 < 3 and not tormenta and not mirando else 0.0
		var dn := _plano(b.n.position).distance_to(_plano(nico)) if nico != Vector3.INF else INF
		if dn < 5.0:
			hacia_echarse = 0.0
		b.echada = move_toward(b.echada, hacia_echarse, dt * .35)
		b.n.position.y = SUELO - .42 * smoothstep(0.0, 1.0, b.echada)
		if mirando:
			_parar(b, dt)
			b.mira = _mirada
			b.come = 0.0
			b.alerta = maxf(b.alerta, 1.0)
			_girar_hacia(b, _mirada, dt, .7)
		elif b.echada > .05:
			_parar(b, dt)
			b.come = .25
			b.mira = nico if dn < 12.0 else Vector3.INF
		elif quietas:
			_parar(b, dt)
			b.come = move_toward(b.come, 0.0, dt)
		elif tormenta:
			var lugar := _en_potrero(TROPA + Vector3((i % 3) - 1.0, 0, int(i / 3) - .5) * 1.5)
			if _andar(b, lugar, .9, dt):
				_girar_hacia(b, b.n.position + j.clima.RUMBO, dt, .5)
			b.come = move_toward(b.come, .15, dt)
			b.mira = Vector3.INF
		elif curiosas:
			var lugar := _en_potrero(Vector3(nico.x + (i - 2) * 1.7, 0, ALAMBRADO_Z))
			if _andar(b, lugar, .8, dt):
				_girar_hacia(b, nico, dt, .8)
			b.come = move_toward(b.come, 0.0, dt)
			b.mira = nico
		elif dn < 4.5:
			b.meta = _en_potrero(b.n.position + (_plano(b.n.position) - _plano(nico)).normalized() * 4.0)
			_andar(b, b.meta, 1.4, dt, 4.0)
			b.come = 0.0
			b.mira = nico
		else:
			b.mira = Vector3.INF if b.alerta <= 0.0 else b.mira
			b.come = move_toward(
				b.come, 1.0 if fmod(b.fase + b.t * .05, 1.0) < .8 and b.alerta <= 0.0 else 0.0, dt * .5
			)
			if _andar(b, b.meta, .4, dt) and b.t > b.espera:
				b.meta = _en_potrero(b.n.position + Vector3(azar.randf_range(-4, 4), 0, azar.randf_range(-4, 4)))
				b.espera = azar.randf_range(8, 22)
				b.t = 0.0
		_cabeza(b, dt, Vector2(1.05, -.25), Vector2(2.25, -.75))
		_colear(b, dt, tormenta and not mirando)
		_patas(b, dt, 1.4)
		if mirando:
			b.cola.rotation.z = 0.0
	# Algún mugido, nunca mientras miran ni en el silencio.
	_mugido -= dt
	if _mugido <= 0.0:
		_mugido = azar.randf_range(25, 70) * (2.0 if noche else 1.0)
		var ojo := _ojo()
		if not mirando and _plano(gr.centro).distance_to(_plano(ojo)) < 80.0 and not gr.bichos.is_empty():
			var b := gr.bichos[azar.randi_range(0, gr.bichos.size() - 1)]
			_sonar("campo_vaca", b.cabeza.global_position)


# --- Gallinas sueltas ---


func _armar_gallinas(raiz: Node3D) -> void:
	var gr: Grupo = grupos.gallinas
	gr.raiz = Node3D.new()
	gr.raiz.name = "gallinas"
	raiz.add_child(gr.raiz)
	gr.raiz.visible = gr.visible
	gr.centro = Vector3(60.0, 0, 15.0)
	for i in GALLINAS.size():
		var tono: String = GALLINAS[i]
		var b := Bicho.new()
		b.n = Node3D.new()
		gr.raiz.add_child(b.n)
		var cuerpo := Node3D.new()
		b.n.add_child(cuerpo)
		g.box(cuerpo, Vector3(0, .273, 0), Vector3(.234, .25, .356), tono)
		g.box(cuerpo, Vector3(0, .38, -.17), Vector3(.1, .15, .2), "#433934")
		for lado in [-1.0, 1.0]:
			g.box(cuerpo, Vector3(.06 * lado, .081, 0), Vector3(.024, .159, .026), "#c59646")
			var ala := Node3D.new()
			b.n.add_child(ala)
			ala.position = Vector3(.12 * lado, .34, 0)
			g.box(ala, Vector3(0, -.06, -.03), Vector3(.05, .14, .27), tono)
			b.alas.append(ala)
		_juntar(cuerpo, false)
		b.cabeza = Node3D.new()
		b.n.add_child(b.cabeza)
		b.cabeza.position = Vector3(0, .3, .15)
		g.box(b.cabeza, Vector3(0, .1, 0), Vector3(.12, .2, .12), tono)
		g.box(b.cabeza, Vector3(0, .22, .01), Vector3(.034, .058, .11), "#b92d1a")
		g.box(b.cabeza, Vector3(0, .15, .09), Vector3(.06, .04, .06), "#c59646")
		_juntar(b.cabeza, false)
		for k in b.alas.size():
			_juntar(b.alas[k], false)
		for n in Cercania._geometrias(b.n):
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.visibility_range_end = CHICOS
		var zona: Rect2 = ZONAS_GALLINAS[i % 2]
		b.n.position = Vector3(
			azar.randf_range(zona.position.x, zona.end.x), SUELO, azar.randf_range(zona.position.y, zona.end.y)
		)
		b.meta = b.n.position
		b.estado = "picotear"
		b.fase = azar.randf() * TAU
		gr.bichos.append(b)


func _en_zonas(p: Vector3) -> Vector3:
	var mejor := p
	var dist := INF
	for zona: Rect2 in ZONAS_GALLINAS:
		var q := Vector3(clampf(p.x, zona.position.x, zona.end.x), SUELO, clampf(p.z, zona.position.y, zona.end.y))
		var d := _plano(q).distance_to(_plano(p))
		if d < dist:
			dist = d
			mejor = q
	return mejor


func _huir(b: Bicho, de: Vector3) -> void:
	var lejos := _plano(b.n.position) - _plano(de)
	if lejos.length_squared() < .01:
		lejos = Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1))
	var giro := azar.randf_range(-.6, .6)
	b.meta = _en_zonas(b.n.position + lejos.normalized().rotated(Vector3.UP, giro) * azar.randf_range(3.5, 5.5))
	# Si el rincón no le deja escapar, sale para el costado.
	if _plano(b.meta).distance_to(_plano(de)) < 2.5:
		b.meta = _en_zonas(b.n.position + lejos.normalized().rotated(Vector3.UP, PI * .5 * signf(giro + .01)) * 4.0)
	if b.estado != "huir":
		cuenta.huidas += 1
	b.estado = "huir"
	b.t = 0.0
	_cacarear(b.n.position)


func _cacarear(p: Vector3) -> void:
	if _cacareo > 0.0:
		return
	_cacareo = 6.0
	_sonar("animal_gallinas", p + Vector3.UP * .3)


func _mover_gallinas(gr: Grupo, dt: float) -> void:
	# De noche están adentro del gallinero.
	var noche := _noche()
	if gr.raiz.visible == noche:
		gr.raiz.visible = not noche
	if noche:
		return
	var nico := _nico()
	var quietas := callados()
	for b in gr.bichos:
		b.t += dt
		var dn := _plano(b.n.position).distance_to(_plano(nico)) if nico != Vector3.INF else INF
		if dn < 3.0 and not quietas and (b.estado != "huir" or _plano(b.meta).distance_to(_plano(nico)) < 2.5):
			_huir(b, nico)
		var aleteo := 0.0
		if quietas and b.estado != "huir":
			_parar(b, dt)
			b.cabeza.rotation.x = lerp_angle(b.cabeza.rotation.x, -.2, minf(1.0, dt * 4.0))
		elif b.estado == "huir":
			aleteo = 1.0
			if _andar(b, b.meta, 2.7, dt, 9.0) or b.t > 3.0:
				b.estado = "picotear"
				b.t = 0.0
				b.espera = azar.randf_range(1, 4)
		else:
			if _andar(b, b.meta, .5, dt, 6.0) and b.t > b.espera:
				b.meta = _en_zonas(b.n.position + Vector3(azar.randf_range(-1.5, 1.5), 0, azar.randf_range(-1.5, 1.5)))
				b.espera = azar.randf_range(1.5, 6)
				b.t = 0.0
			var picoteo := 2.2 * smoothstep(-.3, .5, cos(reloj * 6.0 + b.fase)) if b.vel < .1 else .3
			b.cabeza.rotation.x = lerp_angle(b.cabeza.rotation.x, picoteo, minf(1.0, dt * 10.0))
		var anda := b.vel > .05
		b.n.position.y = SUELO + (absf(sin(reloj * 20.0 + b.fase)) * .035 if anda else 0.0)
		for k in b.alas.size():
			var lado := -1.0 if k == 0 else 1.0
			b.alas[k].rotation.z = lado * (aleteo * (.6 + .6 * sin(reloj * 30.0 + k)))


# --- Gatos ---


func _armar_gato(i: int) -> void:
	var datos: Array = GATOS[i]
	var pelo: String = datos[0]
	var oscuro: String = datos[1]
	var b := Bicho.new()
	b.n = Node3D.new()
	b.n.name = "gato%d" % i
	grupos.gatos.raiz.add_child(b.n)
	b.detalle = Node3D.new()
	b.n.add_child(b.detalle)
	# El cuerpo gira sobre la cadera cuando se sienta.
	b.detalle.position = Vector3(0, .13, -.14)
	g.box(b.detalle, Vector3(0, .07, .14), Vector3(.14, .14, .36), pelo)
	for lado in [-1.0, 1.0]:
		g.box(b.detalle, Vector3(.045 * lado, -.05, .02), Vector3(.035, .17, .04), pelo)
		g.box(b.detalle, Vector3(.05 * lado, .0, .06), Vector3(.04, .1, .14), pelo)
	_juntar(b.detalle, false)
	# Las manos quedan apoyadas: cuando se sienta se estiran hasta el pecho.
	var manos := Node3D.new()
	manos.name = "manos"
	b.n.add_child(manos)
	manos.position = Vector3(0, 0, .13)
	for lado in [-1.0, 1.0]:
		g.box(manos, Vector3(.04 * lado, .085, 0), Vector3(.035, .17, .04), pelo)
	_juntar(manos, false)
	b.alas.append(manos)
	b.cabeza = Node3D.new()
	b.detalle.add_child(b.cabeza)
	b.cabeza.position = Vector3(0, .16, .33)
	g.box(b.cabeza, Vector3(0, 0, .03), Vector3(.12, .1, .1), pelo)
	g.box(b.cabeza, Vector3(0, -.015, .085), Vector3(.06, .045, .03), pelo)
	for lado in [-1.0, 1.0]:
		g.box(b.cabeza, Vector3(.038 * lado, .065, .02), Vector3(.03, .045, .02), oscuro)
		g.box(b.cabeza, Vector3(.03 * lado, .015, .081), Vector3(.018, .014, .005), "#c9b347")
	_juntar(b.cabeza, false)
	b.cola = Node3D.new()
	b.detalle.add_child(b.cola)
	b.cola.position = Vector3(0, .1, -.03)
	g.box(b.cola, Vector3(0, 0, -.15), Vector3(.03, .03, .3), pelo)
	_juntar(b.cola, false)
	for n in Cercania._geometrias(b.n):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end = CHICOS
	var lugares: Array = datos[4]
	b.lugar = 0
	b.n.position = lugares[0].p
	b.alto = lugares[0].has("pie")
	b.estado = "sentado"
	b.sentado = 1.0
	b.espera = azar.randf_range(4, 12)
	b.fase = azar.randf() * TAU
	b.n.set_meta("gato", i)
	grupos.gatos.bichos.append(b)
	j.cercania.actor(b.n, 35.0)


func _lugares(b: Bicho) -> Array:
	return GATOS[b.n.get_meta("gato")][4]


## Arma el camino: bajar del lugar alto, pasar por el centro, llegar al pie y subir.
func _gato_ir(b: Bicho, destino: int, apurado := false) -> void:
	var datos: Array = GATOS[b.n.get_meta("gato")]
	var lugares: Array = datos[4]
	var desde: Dictionary = lugares[b.lugar]
	var hacia: Dictionary = lugares[destino]
	b.camino.clear()
	if b.alto and desde.has("pie"):
		b.camino.append([desde.pie, true])
	b.camino.append([datos[3], false])
	if hacia.has("pie"):
		b.camino.append([hacia.pie, false])
		b.camino.append([hacia.p, true])
	else:
		b.camino.append([hacia.p, false])
	b.lugar = destino
	b.estado = "huir" if apurado else "caminar"
	b.t = 0.0


func _gato_a_lo_alto(b: Bicho) -> void:
	var lugares := _lugares(b)
	var mejor := -1
	var dist := INF
	for k in lugares.size():
		if not lugares[k].has("pie") or not _lugar_libre(lugares[k]):
			continue
		var d := _plano(lugares[k].pie).distance_to(_plano(b.n.position))
		if d < dist:
			dist = d
			mejor = k
	if mejor >= 0 and mejor != b.lugar:
		_gato_ir(b, mejor, true)


## La tapa abierta del contenedor no es un lugar.
func _lugar_libre(lugar: Dictionary) -> bool:
	if lugar.p.distance_to(Vector3(14.6, 1.15, -5.35)) < .1 and j.tareas.get("_tapa"):
		return absf(j.tareas._tapa.rotation.x) < .05
	return true


func _mover_gatos(gr: Grupo, dt: float) -> void:
	var nico := _nico()
	var perro: Vector3 = j.perro.raiz.global_position if j.perro and j.perro.visible_en_historia else Vector3.INF
	var quietos := callados()
	for b in gr.bichos:
		if not b.n.can_process():
			continue
		b.t += dt
		var lugares := _lugares(b)
		var dn := _plano(b.n.position).distance_to(_plano(nico)) if nico != Vector3.INF else INF
		var dp := _plano(b.n.position).distance_to(_plano(perro)) if perro != Vector3.INF else INF
		if b.estado == "sentado":
			if not b.alto and (dn < 2.2 or dp < 5.0) and not quietos:
				_gato_a_lo_alto(b)
				if dp < 5.0 and j.perro.has_method("notar"):
					j.perro.notar(b.n.global_position, false)
			elif b.alto and (dn < 1.1 or not _lugar_libre(lugares[b.lugar])):
				_gato_ir(b, _lejano(b, nico), true)
			elif b.t > b.espera and not quietos:
				var k := azar.randi_range(0, lugares.size() - 1)
				if k != b.lugar and _lugar_libre(lugares[k]):
					_gato_ir(b, k)
				b.espera = azar.randf_range(8, 25)
				b.t = 0.0
			elif dn < 4.0 and b.t > 3.0 and azar.randf() < dt * .03:
				_sonar("gato", b.cabeza.global_position)
		match b.estado:
			"sentado":
				b.sentado = move_toward(b.sentado, 1.0, dt * 2.5)
				b.mira = nico if dn < 8.0 else Vector3.INF
			"caminar", "huir":
				b.sentado = move_toward(b.sentado, 0.0, dt * 4.0)
				b.mira = Vector3.INF
				if b.camino.is_empty():
					b.estado = "sentado"
					b.t = 0.0
					b.espera = azar.randf_range(6, 20)
				else:
					var punto: Vector3 = b.camino[0][0]
					if b.camino[0][1]:
						b.salto_desde = b.n.position
						b.estado = "agacharse"
						b.t = 0.0
						_girar_hacia(b, punto, 1.0, 1.0)
					elif _andar(b, punto, 2.4 if b.estado == "huir" else .9, dt, 8.0):
						b.n.position = punto
						b.camino.pop_front()
						b.alto = false
			"agacharse":
				_girar_hacia(b, b.camino[0][0], dt, 8.0)
				if b.t > (.15 if quietos else .35):
					b.estado = "saltar"
					b.t = 0.0
					cuenta.saltos += 1
			"saltar":
				var punto: Vector3 = b.camino[0][0]
				var u := clampf(b.t / .5, 0.0, 1.0)
				var p := b.salto_desde.lerp(punto, u)
				p.y += 4.0 * .35 * u * (1.0 - u)
				b.n.position = p
				if u >= 1.0:
					b.camino.pop_front()
					b.alto = punto.y > float(GATOS[b.n.get_meta("gato")][2]) + .2
					b.estado = "caminar" if not b.camino.is_empty() else "sentado"
					b.t = 0.0
		# Pose: sentado levanta el pecho; al agacharse baja; la cola se enrosca o va en alto.
		var agachado := 1.0 if b.estado == "agacharse" else 0.0
		b.detalle.rotation.x = -.45 * b.sentado + .12 * agachado
		b.detalle.position.y = .13 - .05 * agachado - .04 * b.sentado
		b.alas[0].scale.y = 1.0 + .75 * b.sentado - .25 * agachado
		b.alas[0].position.z = .13 - .04 * b.sentado
		# Sentado, la cola descansa en el piso y se enrosca; caminando va levantada.
		b.cola.rotation.x = lerp_angle(b.cola.rotation.x, .2 if b.sentado > .5 else .9, minf(1.0, dt * 4.0))
		b.cola.rotation.y = (.9 + .25 * sin(reloj * 1.3 + b.fase)) if b.sentado > .5 else .2 * sin(reloj * 3.0)
		var yaw := 0.0
		if b.mira != Vector3.INF:
			var local := b.n.to_local(b.mira)
			yaw = clampf(atan2(local.x, local.z), -1.1, 1.1)
		b.cabeza.rotation.y = lerp_angle(b.cabeza.rotation.y, yaw, minf(1.0, dt * 5.0))
		b.cabeza.rotation.x = .45 * b.sentado


func _lejano(b: Bicho, de: Vector3) -> int:
	var lugares := _lugares(b)
	var mejor := 0
	var dist := -1.0
	for k in lugares.size():
		if k == b.lugar or not _lugar_libre(lugares[k]):
			continue
		var d: float = _plano(lugares[k].p).distance_to(_plano(de)) if de != Vector3.INF else azar.randf()
		if d > dist:
			dist = d
			mejor = k
	return mejor


# --- Cotorras ---


func _armar_cotorras() -> void:
	# Las arboledas de álamos de playa.gd: cada una con sus copas.
	for copa in get_tree().get_nodes_in_group("copas"):
		var p: Vector3 = copa.global_position
		var junto := false
		for a in arboledas:
			if _plano(a.centro).distance_to(_plano(p)) < 10.0:
				a.copas.append(copa)
				junto = true
				break
		if not junto:
			arboledas.append({"centro": p, "copas": [copa]})
	for a in arboledas:
		var suma := Vector3.ZERO
		for copa in a.copas:
			suma += copa.global_position
		a.centro = suma / a.copas.size()
	if arboledas.is_empty():
		grupos.cotorras.visible = false
		return
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .9
	_multi = MultiMesh.new()
	_multi.transform_format = MultiMesh.TRANSFORM_3D
	_multi.use_colors = true
	_multi.mesh = BoxMesh.new()
	_multi.instance_count = COTORRAS * 3
	var malla := MultiMeshInstance3D.new()
	malla.name = "cotorras"
	malla.multimesh = _multi
	malla.material_override = mat
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	malla.visibility_range_end = 90.0
	add_child(malla)
	grupos.cotorras.raiz = malla
	g.precalentar(mat, _multi.mesh)
	for i in COTORRAS:
		_aves.append({"desde": Vector3.ZERO, "hasta": Vector3.ZERO, "p": Vector3.ZERO, "rumbo": 0.0, "demora": 0.0})
		_multi.set_instance_color(i * 3, Color("#5f9b3a"))
		_multi.set_instance_color(i * 3 + 1, Color("#3f7a2e"))
		_multi.set_instance_color(i * 3 + 2, Color("#3f7a2e"))
	# Empiezan en la arboleda que da al playón por el este, si está.
	var mejor := 0
	for k in arboledas.size():
		if (
			_plano(arboledas[k].centro).distance_to(Vector3(25, 0, 1))
			< _plano(arboledas[mejor].centro).distance_to(Vector3(25, 0, 1))
		):
			mejor = k
	_posar(mejor)
	_pintar_aves(0.0)


## Un lugar en la copa: sobre el cono, entre la mitad y la punta.
func _rama(arboleda: int) -> Vector3:
	var copas: Array = arboledas[arboleda].copas
	var copa: MeshInstance3D = copas[azar.randi_range(0, copas.size() - 1)]
	var cono: CylinderMesh = copa.mesh
	var f := azar.randf_range(.5, .85)
	var radio := lerpf(cono.bottom_radius, cono.top_radius, f) + .05
	var a := azar.randf() * TAU
	return copa.global_position + Vector3(cos(a) * radio, (f - .5) * cono.height, sin(a) * radio)


func _posar(arboleda: int) -> void:
	bandada.arboleda = arboleda
	bandada.vuela = false
	for ave in _aves:
		ave.p = _rama(arboleda)
		ave.hasta = ave.p
		ave.rumbo = azar.randf() * TAU


func _volar(desde: Vector3) -> void:
	if bandada.vuela or bandada.calma > 0.0 or arboledas.size() < 2 or callados():
		return
	# A la arboleda más lejos de lo que las espantó (entre las dos más lejanas).
	var lejos := -1
	var segundo := -1
	for k in arboledas.size():
		if k == bandada.arboleda:
			continue
		var d := _plano(arboledas[k].centro).distance_to(_plano(desde))
		if lejos < 0 or d > _plano(arboledas[lejos].centro).distance_to(_plano(desde)):
			segundo = lejos
			lejos = k
		elif segundo < 0 or d > _plano(arboledas[segundo].centro).distance_to(_plano(desde)):
			segundo = k
	var destino := lejos if segundo < 0 or azar.randf() < .65 else segundo
	var largo: float = _plano(arboledas[destino].centro).distance_to(_plano(arboledas[bandada.arboleda].centro))
	bandada.vuela = true
	bandada.t = 0.0
	bandada.dura = clampf(largo / 9.0, 3.5, 12.0) + 1.5
	bandada.arboleda = destino
	for ave in _aves:
		ave.desde = ave.p
		ave.hasta = _rama(destino)
		ave.demora = azar.randf_range(0.0, .6)
	cuenta.vuelos += 1
	var centro := arboledas[destino].centro as Vector3
	var origen: Vector3 = _aves[0].desde
	_sonar("animal_aleteo", origen)
	if not _noche() and j.clima.intensidad < .5:
		_sonar("amb_cotorras", origen.lerp(centro, .2))
	if j.perro and j.perro.has_method("notar"):
		j.perro.notar(origen, false)


func _volando(valor: bool) -> void:
	if not valor and bandada.vuela:
		_posar(bandada.arboleda)
		_pintar_aves(0.0)


func _mover_cotorras(dt: float) -> void:
	bandada.calma = maxf(0.0, bandada.calma - dt)
	var nico := _nico()
	if not bandada.vuela:
		var centro: Vector3 = arboledas[bandada.arboleda].centro
		var radio := 7.0 if _noche() else 12.0
		if nico != Vector3.INF and _plano(centro).distance_to(_plano(nico)) < radio and not callados():
			_volar(nico)
		# Posadas y lejos, no hay nada que mover.
		if not bandada.vuela:
			if _plano(centro).distance_squared_to(_plano(_ojo())) < 45.0 * 45.0:
				_pintar_aves(dt)
			return
	bandada.t += dt
	var t: float = bandada.t
	var dura: float = bandada.dura
	for i in _aves.size():
		var ave: Dictionary = _aves[i]
		var u := clampf((t - ave.demora) / (dura - .6), 0.0, 1.0)
		var a: Vector3 = ave.desde
		var b: Vector3 = ave.hasta
		var alto := maxf(a.y, b.y) + 7.0 + 2.0 * sin(i * 1.7)
		var c1 := a + Vector3(0, alto - a.y, 0) + (b - a) * .2
		var c2 := b + Vector3(0, alto - b.y, 0) - (b - a) * .2
		var s := 1.0 - u
		var p := s * s * s * a + 3.0 * s * s * u * c1 + 3.0 * s * u * u * c2 + u * u * u * b
		# La bandada ondula y se abre en el medio del vuelo.
		p += Vector3(sin(t * 2.1 + i), sin(t * 3.3 + i * 2.0) * .5, cos(t * 1.7 + i * 1.3)) * 1.4 * sin(u * PI)
		var antes: Vector3 = ave.p
		ave.p = p
		var d := p - antes
		if d.length_squared() > .00001:
			ave.rumbo = atan2(d.x, d.z)
	_pintar_aves(dt)
	if t >= dura:
		bandada.vuela = false
		bandada.calma = 6.0
		for ave in _aves:
			ave.p = ave.hasta


func _pintar_aves(_dt: float) -> void:
	if _multi == null:
		return
	for i in _aves.size():
		var ave: Dictionary = _aves[i]
		var vuela: bool = bandada.vuela and bandada.t > ave.demora
		var base := Transform3D(Basis(Vector3.UP, ave.rumbo), ave.p)
		if not vuela:
			# Posada: se acomoda, gira la cabeza.
			base = base.rotated_local(Vector3.UP, .4 * sin(reloj * .8 + i * 2.0))
		_multi.set_instance_transform(i * 3, base * Transform3D(Basis.from_scale(Vector3(.13, .12, .36)), Vector3.ZERO))
		var batir := sin(reloj * 26.0 + i) * 1.0 if vuela else 1.35
		for k in 2:
			var lado := -1.0 if k == 0 else 1.0
			var ala := Transform3D(
				Basis(Vector3.BACK, lado * batir * (1.0 if vuela else -1.0)), Vector3(.06 * lado, .03, 0)
			)
			ala = ala * Transform3D(Basis.from_scale(Vector3(.3, .02, .15)), Vector3(.15 * lado, 0, 0))
			_multi.set_instance_transform(i * 3 + 1 + k, base * ala)


# --- Conejos ---


func _armar_conejo() -> void:
	var b := Bicho.new()
	b.n = Node3D.new()
	b.n.name = "conejo%d" % _conejos.size()
	grupos.conejos.raiz.add_child(b.n)
	b.detalle = Node3D.new()
	b.n.add_child(b.detalle)
	var pelo := "#7b6a55"
	g.box(b.detalle, Vector3(0, .12, 0), Vector3(.15, .15, .27), pelo)
	g.box(b.detalle, Vector3(0, .17, .15), Vector3(.1, .1, .12), pelo)
	for lado in [-1.0, 1.0]:
		g.box(b.detalle, Vector3(.025 * lado, .27, .13), Vector3(.025, .13, .04), "#5f5243")
		g.box(b.detalle, Vector3(.05 * lado, .05, -.08), Vector3(.05, .08, .14), pelo)
	g.box(b.detalle, Vector3(0, .15, -.15), Vector3(.06, .06, .05), "#e8e2d2")
	_juntar(b.detalle, false)
	for n in Cercania._geometrias(b.n):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end = 45.0
	b.n.hide()
	_conejos.append(b)


func _conejo_posible(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for r: Rect2 in SIN_CONEJOS:
		if r.has_point(q):
			return false
	# Los conejos corren con la altura fija: no nacen en la loma.
	return Relieve.altura(p.x, p.z) < .2 and (j.afueras == null or j.afueras.dentro(p))


## Uno (a veces dos) cruza adelante de Nico de un lado al otro del camino y se mete en el pasto.
func soltar_conejo() -> bool:
	var nico := _nico()
	if nico == Vector3.INF or j.adentro:
		return false
	var cam: Camera3D = j.nico.cam
	var frente := -cam.global_basis.z
	frente.y = 0
	if frente.length_squared() < .01:
		return false
	frente = frente.normalized()
	var lado := frente.cross(Vector3.UP).normalized() * (1.0 if azar.randf() < .5 else -1.0)
	var centro := nico + frente * azar.randf_range(9, 14)
	var desde := centro + lado * 5.0
	var hasta := centro - lado * 4.0
	var escondite := hasta - lado * 2.5 + frente * azar.randf_range(-1, 1)
	for p in [desde, hasta, escondite]:
		if not _conejo_posible(p):
			return false
	var cuantos := 2 if azar.randf() < .3 else 1
	for k in cuantos:
		var b := _conejos[k]
		var atras := -lado * (.9 * k) - frente * (.4 * k)
		b.camino = [hasta + atras, escondite + atras]
		b.n.position = Vector3(desde.x, SUELO, desde.z) + atras
		b.n.rotation.y = atan2(-lado.x, -lado.z)
		b.n.scale = Vector3.ONE
		b.n.show()
		b.estado = "cruzar"
		b.t = -.5 * k
		b.vel = 0.0
	cuenta.conejos += 1
	return true


func _mover_conejos(dt: float) -> void:
	var activo := false
	for b in _conejos:
		if b.estado == "":
			continue
		activo = true
		b.t += dt
		if b.t < 0.0:
			continue
		match b.estado:
			"cruzar":
				if _andar(b, b.camino[0], 4.6, dt, 12.0):
					b.estado = "duro"
					b.t = 0.0
			"duro":
				# Se queda duro un segundo, mirando, antes de meterse.
				if b.t > 1.1:
					b.estado = "esconderse"
					b.t = 0.0
			"esconderse":
				var llego := _andar(b, b.camino[1], 1.3, dt, 8.0)
				var u := clampf(b.t / 2.0, 0.0, 1.0)
				b.n.scale = Vector3(1.0, 1.0 - .45 * u, 1.0)
				if llego or b.t > 2.5:
					b.estado = "oculto"
					b.t = 0.0
			"oculto":
				b.n.position.y = move_toward(b.n.position.y, SUELO - .25, dt * .3)
				if b.t > 1.0:
					b.estado = ""
					b.n.hide()
		var salta := b.vel > .2
		b.n.position.y = (
			SUELO + absf(sin(b.paso)) * (.16 if b.estado == "cruzar" else .05) if salta else b.n.position.y
		)
		b.paso += dt * (14.0 if b.estado == "cruzar" else 8.0)
		b.detalle.rotation.x = -.25 * cos(b.paso) if salta else 0.0
	if activo:
		return
	# El próximo: más seguido al anochecer y de noche, nunca con lluvia fuerte ni con Nico quieto.
	var nico := _nico()
	var anda := nico != Vector3.INF and _plano(nico).distance_to(_plano(_nico_antes)) > .5 * dt
	_nico_antes = nico if nico != Vector3.INF else _nico_antes
	if not anda or j.ui.modo != "" or j.clima.intensidad > .6 or callados():
		return
	proximo_conejo -= dt * (2.0 if _noche() else 1.0)
	if proximo_conejo <= 0.0:
		proximo_conejo = azar.randf_range(10, 25) if not soltar_conejo() else azar.randf_range(70, 150)
