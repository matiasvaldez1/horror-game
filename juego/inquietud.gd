extends Node3D
const Copy = preload("res://copy.gd")
## Inquietud: microeventos de lo cotidiano. Un perro lejos, la radio que se corta, una camioneta que pasa
## dos veces, una luz, una puerta, un cuaderno que no estaba ahí. Cosas que se pueden perder y que hacen
## dudar de la memoria. Nada sobrenatural.
##
## No hay planificador: cada evento lo pide el día que lo necesita con pedir(id), que lo deja pasar sólo si
## puede(id) (lo que cambia de lugar o de estado cambia fuera de la vista de Nico: a_la_vista) y no hay nada
## en pantalla que no sea el mundo. Cada uno ocurre una vez por partida. Nico no los comenta.
## Telemetría: «inquietud:» cuando pasa, «perceptible:» si Nico lo pudo oír (según la habitación y la lluvia)
## o ver, y «visto:» si lo tuvo en cuadro con la vista libre.
## estado() y restaurar() van con el guardado. forzar() es para el panel F1.

## Nivel de cada evento, en el orden del panel F1.
const EVENTOS := {
	"perro": 1,
	"radio": 1,
	"fijo": 1,
	"f100_ida": 1,
	"luz_bano": 2,
	"agua": 2,
	"cuaderno": 2,
	"banquina": 2,
	"puerta_bano": 3,
	"ripio": 3,
	"reflejo": 3,
	"f100_vuelta": 3,
}
const FIJO := Vector3(1.18, 1.15, 2.24)
const LAVABO := Vector3(9.54, .94, -1.37)
## El aplique de afuera, sobre la puerta del baño, y su luz (edificio.gd). Va en la tecla del baño
## (utileria.gd): la inquietud apaga esa tecla y Nico la vuelve a prender con la misma.
const APLIQUE := Vector3(9.74, 2.52, -.81)
const APLIQUE_LUZ := Vector3(9.74, 2.36, -.44)
const PUERTA_BANO := Vector3(11.23, 1.2, -1.0)
const CAMPO := Vector3(-30, 1.2, -72)
const BANQUINA := Vector3(22.5, 0, -17.7)
## La ruta: la F-100 va al este por la mano de acá y vuelve al oeste por la de enfrente.
const MANO_ESTE := -21.2
const MANO_OESTE := -24.8
const PUNTA := 100.0
## Paño de la derecha de la entrada: ahí se ve el reflejo.
const PANO := Vector3(2.45, 1.45, -4.0)
const COLOR_F100 := "#8b9095"
## Hasta dónde se oye cada señal (m) con lluvia normal y Nico en el mismo lugar que el sonido.
const OIDO := {
	"radio": 10.0,
	"fijo": 14.0,
	"motor": 32.0,
	"portazo": 35.0,
	"agua": 12.0,
	"bisagra": 12.0,
	"ripio": 14.0,
}
## Lo que se pierde de oído por cada pared o vidrio en el medio, y con la lluvia más fuerte.
const PARED := .7
const LLUVIA_TAPA := .45

var j
var g
var h
## Apagado en las pruebas automáticas de otros sistemas: no deben ver puertas ni cuadernos moverse solos.
var activo := true
var hechos := {}
## Lo que Nico pudo percibir (oír o ver): "f100_ida", "f100_vuelta", "banquina", "reflejo", "luz_bano"…
## El nombre viene de antes de separar lo oído de lo visto: los guardados lo usan así.
var vistos := {}
## Lo que Nico tuvo en cuadro, con la vista libre.
var mirados := {}
var ultimo := ""
var azar := RandomNumberGenerator.new()
var _t := 0.0
var _forzados: Array[String] = []
var _desde_ida := -1.0
var _disparo_t := -100.0
# F-100
var f100 := Node3D.new()
var f100_estado := ""
var _faros: Array[MeshInstance3D] = []
var _pilotos: Array[MeshInstance3D] = []
var _luz_f100: OmniLight3D
## Caja sólida de la F-100: Nico y lo que se revolea chocan contra ella (como el camión de afueras.gd).
var _cuerpo := AnimatableBody3D.new()
## La F-100 parada de tareas.gd es esta misma: mientras esta anda, aquella no está en la banquina.
var _escondida := false
var _brasa: MeshInstance3D
var _motor: AudioStreamPlayer3D
## Una cosa es escuchar el motor, otra poder reconocer la camioneta en la gomería.
var identificadas := {}
var _visto_t := 0.0
var _sin_ver := 0.0
var _quieta := 0.0
# Luz del baño
var _luz: OmniLight3D
var _tubo: MeshInstance3D
## La apagó la inquietud y Nico todavía no la volvió a prender.
var luz_apagada := false
var _luz_vista := false
var _luz_oculta := 0.0
# Agua
var _agua: AudioStreamPlayer3D
var _agua_t := 0.0
var _agua_fue := false
# Cuaderno
var _cuaderno: RigidBody3D
var _cuaderno_en := Vector3.ZERO
# Perro
var _perro_t := 0.0
# Reflejo
var _sombra := Node3D.new()
var _sombra_t := 0.0
var _sombra_desde := Transform3D()
var _transparentes: Array[RID] = []


func build(juego):
	j = juego
	g = juego.g
	h = juego.historia
	azar.randomize()
	# Las otras pruebas automáticas corren el turno a su ritmo: ahí la inquietud no se mete.
	activo = not j.prueba and not "--script" in OS.get_cmdline_args()
	_armar_f100()
	_armar_sombra()
	# Sin corriente en el baño, el aplique ya no tiene nada que volver a prender por su cuenta.
	j.corriente.registrar("bano", _corriente_bano)
	var afuera: Dictionary = j.edificio.luces_cuarto.bano.afuera
	_luz = afuera.foco
	_tubo = afuera.tubo
	for b in j.objetos.lista:
		if b.get_meta("id", "") == "cuaderno":
			_cuaderno = b
	# Los topes invisibles del playón y de las afueras no tapan la vista.
	for t in j.playa.topes:
		_transparentes.append(t.get_rid())
	if j.afueras:
		_transparentes.append(j.afueras._cuerpo.get_rid())
		if j.afueras.relieve:
			_transparentes.append(j.afueras.relieve.paredes.get_rid())
	# Las cajas de las dos F-100 tampoco: lo que se mira es la camioneta misma.
	_transparentes.append(_cuerpo.get_rid())
	_transparentes.append(j.utileria._camioneta_cuerpo.get_rid())


# --- Armado ---------------------------------------------------------------


## Una Ford F-100 gris de los setenta: capó largo, cabina, caja, paragolpes cromados y la goma de atrás
## con el parche que anotó Tito en el libro de la gomería. Sólida, pero nunca empuja a Nico: frena antes.
## El frente mira a -Z local.
func _armar_f100():
	add_child(f100)
	f100.hide()
	_cuerpo.sync_to_physics = false
	_cuerpo.collision_layer = 0
	_cuerpo.collision_mask = 0
	f100.add_child(_cuerpo)
	_cuerpo.position = Vector3(0, 1.0, .04)
	g.shape(_cuerpo, Vector3(2.0, 1.7, 5.3))
	var chapa := COLOR_F100
	g.box(f100, Vector3(0, .78, -1.45), Vector3(1.9, .55, 1.9), chapa)
	g.box(f100, Vector3(0, .98, -1.45), Vector3(1.8, .12, 1.85), "#8a8f94")
	g.box(f100, Vector3(0, 1.05, -.15), Vector3(1.94, 1.1, 1.3), chapa)
	g.box(f100, Vector3(0, 1.62, -.12), Vector3(1.86, .5, 1.24), "#8d9196")
	g.box(f100, Vector3(0, 1.62, -.75), Vector3(1.7, .42, .03), "#11161a")
	g.box(f100, Vector3(0, 1.62, .5), Vector3(1.5, .34, .03), "#11161a")
	for x in [-.94, .94]:
		g.box(f100, Vector3(x, 1.62, -.12), Vector3(.03, .36, .9), "#11161a")
	g.box(f100, Vector3(0, .62, 1.55), Vector3(1.94, .2, 2.0), "#5f6367")
	for x in [-.92, .92]:
		g.box(f100, Vector3(x, .95, 1.55), Vector3(.1, .55, 2.0), chapa)
	g.box(f100, Vector3(0, .95, 2.52), Vector3(1.94, .55, .08), chapa)
	g.box(f100, Vector3(0, .72, -2.45), Vector3(1.6, .34, .06), "#2a2d2f")
	for z in [-2.52, 2.6]:
		g.box(f100, Vector3(0, .45, z), Vector3(2.0, .14, .12), "#b9bcb6")
	# Patente: la misma adelante y atrás.
	for lado in [-1, 1]:
		var z := -2.6 if lado < 0 else 2.68
		g.box(f100, Vector3(0, .6, z), Vector3(.46, .14, .01), "#e8e6dc")
		g.label(
			f100, Copy.t("inquietud.patente"), Vector3(0, .6, z + .012 * lado), .4, "#15181a", 0.0 if lado > 0 else PI
		)
	for x in [-.78, .78]:
		var f: MeshInstance3D = g.cyl(f100, Vector3(x, .8, -2.48), .1, .04, "#fff1c4", 10)
		f.rotation.x = PI / 2
		_faros.append(f)
		_pilotos.append(g.box(f100, Vector3(x, .85, 2.57), Vector3(.14, .2, .03), "#c4241a", false, 2.2))
	for z in [-1.55, 1.45]:
		for x in [-.9, .9]:
			var r: MeshInstance3D = g.cyl(f100, Vector3(x, .38, z), .38, .24, "#111214", 12)
			r.rotation.z = PI / 2
	# El parche: un cuadrado de goma más clara en la cubierta trasera izquierda, del lado de afuera.
	g.box(f100, Vector3(-1.03, .42, 1.5), Vector3(.02, .16, .2), "#5a5953")
	_luz_f100 = g.light(f100, Vector3(0, .4, -6.5), "#ffe2b0", 1.2, 7.0)
	# La brasa de un cigarrillo detrás del parabrisas, del lado del que maneja.
	_brasa = g.box(f100, Vector3(-.4, 1.5, -.6), Vector3(.045, .045, .045), "#ff6a1e", false, 6.0)
	_faros_f100(false)
	_brasa.hide()


func _faros_f100(prender: bool):
	for f in _faros:
		f.visible = prender
	for p in _pilotos:
		p.visible = prender
	_luz_f100.visible = prender


## Alguien parado en lo oscuro del playón, del otro lado del paño de la derecha. Visto desde el shop se
## confunde con el reflejo de Nico en el vidrio: oscuro, sin brillo y medio transparente.
func _armar_sombra():
	add_child(_sombra)
	_sombra.hide()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Antes iba de las dos caras con alfa .62: cada pieza son dos capas, 1 - .38² de tapado. Con una sola
	# cara y ese alfa queda igual y comparte sombreador con lo demás transparente sin luz.
	m.albedo_color = Color("#07090c", 1.0 - .38 * .38)
	# [forma, posición, radio, alto, achate en z]
	for parte in [
		["capsula", Vector3(-.1, .46, 0), .085, .92, 1.0],
		["capsula", Vector3(.1, .46, 0), .085, .92, 1.0],
		["capsula", Vector3(0, 1.2, 0), .23, .78, .55],
		["capsula", Vector3(-.27, 1.1, 0), .065, .66, 1.0],
		["capsula", Vector3(.27, 1.1, 0), .065, .66, 1.0],
		["esfera", Vector3(0, 1.68, 0), .11, .26, 1.0],
	]:
		var malla: PrimitiveMesh
		if parte[0] == "capsula":
			malla = CapsuleMesh.new()
			malla.radius = parte[2]
			malla.height = parte[3]
		else:
			malla = SphereMesh.new()
			malla.radius = parte[2]
			malla.height = parte[3]
		var n := MeshInstance3D.new()
		n.mesh = malla
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position = parte[1]
		n.scale.z = parte[4]
		# Los brazos un poco abiertos, caídos al costado.
		if absf(parte[1].x) > .2:
			n.rotation.z = signf(parte[1].x) * .12
		_sombra.add_child(n)


# --- Ciclo ----------------------------------------------------------------


func _physics_process(dt: float):
	paso(dt)


func paso(dt: float):
	if not j or not activo or not h.activo:
		return
	if j.pausa:
		return
	_t += dt
	_seguir_f100(dt)
	_seguir_parada()
	_seguir_luz(dt)
	_seguir_agua(dt)
	_seguir_perro(dt)
	_seguir_sombra(dt)
	_notar()
	if not _forzados.is_empty() and libre():
		disparar(_forzados.pop_front(), true)


## El día pide un evento. Pasa si todavía no pasó, si puede (cada uno tiene sus condiciones: puede()) y si no
## hay nada en pantalla que no sea el mundo. Devuelve si pasó: el día insiste o sigue de largo.
func pedir(id: String) -> bool:
	if not activo or hechos.has(id) or not libre() or not puede(id):
		return false
	disparar(id)
	return true


## Nada en pantalla que no sea el mundo: sin diálogo, papel, pausa, celular ni cartel.
func libre() -> bool:
	return not j.pausa and j.lectura == "" and j.ui.modo == "" and not j.conversacion.activo


## Algo que acaba de pasar, sigue pasando o Nico todavía tiene que decir: la gente no le habla encima.
func en_curso() -> bool:
	return (
		activo
		and (
			f100_estado in ["ida", "vuelta", "se_va"]
			or _sombra.visible
			or _agua_t > 0.0
			or _perro_t > 0.0
			or _t - _disparo_t < 8.0
		)
	)


func _nico() -> Vector3:
	return j.nico.global_position


func _en_bano(p: Vector3) -> bool:
	return p.x > 9.0 and p.x < 12.0 and p.z > -4.0 and p.z < -1.0


## Lo que pide cada evento para pasar ahora. Lo que se mueve o se prende, solo fuera de la vista.
func puede(id: String) -> bool:
	var n := _nico()
	match id:
		"perro":
			var p = j.perro
			if not p.visible_en_historia or p._modo != "libre" or p.estado not in ["pasear", "seguir"]:
				return false
			var cabeza: Vector3 = p.cabeza.global_position
			return a_la_vista(cabeza, 30.0) or (not j.interior(n) and n.distance_to(cabeza) < 25.0)
		"radio":
			var r = j.sonido.radio
			if not r or not r.encendida or r.corte or r.ruido >= .3 or n.distance_to(r.global_position) >= 10.0:
				return false
			# Con la mano en la radio, o la aguja todavía yendo adonde la dejó, el cambio sería suyo.
			return absf(r.dial - r._meta) < .001 and j.blanco not in [r.area, r.area_volumen, r.area_dial]
		"fijo":
			return n.distance_to(FIJO) < 14.0
		"f100_ida":
			return f100_estado == "" and _ruta_libre() and n.distance_to(BANQUINA) < 60.0
		"f100_vuelta":
			return (
				hechos.has("f100_ida")
				and f100_estado == ""
				and (hechos.has("banquina") or _t - _desde_ida > 200.0)
				and _ruta_libre()
			)
		"banquina":
			return (
				hechos.has("f100_ida")
				and f100_estado == ""
				and _parada_libre()
				and n.distance_to(BANQUINA) > 20.0
				and not a_la_vista(BANQUINA + Vector3.UP, 140.0)
			)
		"luz_bano":
			# Con la puerta abierta se vería el baño quedar a oscuras.
			var abierta: bool = j.edificio.puertas.bano.abierta
			return (
				_luz != null
				and _luz_vista
				and not luz_apagada
				and j.utileria.luces.bano.prendida
				and n.distance_to(APLIQUE) > 7.0
				and not (abierta and a_la_vista(PUERTA_BANO, 80.0))
				and not a_la_vista(APLIQUE, 80.0)
				and not a_la_vista(APLIQUE_LUZ + Vector3(0, -1.5, .8), 80.0)
			)
		"agua":
			# Si Nico dejó la canilla abierta, el agua que se oye es la suya.
			var d := n.distance_to(LAVABO)
			return j.utileria.canilla != "abierta" and d > 5.0 and d < 18.0 and not _en_bano(n)
		"cuaderno":
			var b := _cuaderno
			return (
				b != null
				and b != j.objetos.mano
				and not j.interior(n)
				and n.distance_to(b.global_position) > 9.0
				and b.linear_velocity.length() < .05
				and b.global_position.distance_to(j.objetos._inicio[b].origin) < .15
				and not a_la_vista(b.global_position, 40.0)
			)
		"puerta_bano":
			var puerta: Dictionary = j.edificio.puertas.bano
			return (
				not puerta.abierta
				and not puerta.moviendo
				and n.distance_to(PUERTA_BANO) > 6.0
				and not a_la_vista(PUERTA_BANO, 60.0)
			)
		"ripio":
			var detras := Vector3(clampf(n.x, -4.0, 7.5), 0, 5.9)
			return (
				j.interior(n)
				and not j.gomeria.interior(n)
				and n.z > -1.5
				and j.perro.raiz.position.distance_to(detras) > 8.0
			)
		"reflejo":
			return _mira_el_pano()
	return false


## Sin el camión de afueras ni el Renault en la ruta: la camioneta pasa sola.
func _ruta_libre() -> bool:
	var camion: AudioStreamPlayer3D = j.sonido._truck
	return not (camion and camion.playing) and not j.playa.moviendo and _parada_libre()


## La F-100 parada de la hora muerta (tareas.gd) es la misma: solo se va de la banquina sin que Nico mire.
func _parada_libre() -> bool:
	var parada: Node3D = j.tareas.camioneta
	return not parada.visible or not a_la_vista(parada.global_position + Vector3.UP, 140.0)


## Mientras esta anda, la parada no está; cuando termina y nadie mira el lugar, vuelve a estar.
func _seguir_parada():
	var parada: Node3D = j.tareas.camioneta
	if f100_estado != "":
		if parada.visible and not a_la_vista(parada.global_position + Vector3.UP, 140.0):
			parada.hide()
			_escondida = true
	elif _escondida:
		var lugar := parada.global_position + Vector3.UP
		if parada.visible:
			_escondida = false
		elif not a_la_vista(lugar, 140.0) and _nico().distance_to(lugar) > 12.0:
			parada.show()
			_escondida = false


## Desde adentro del shop, mirando derecho al paño de la derecha de la entrada, a unos pasos del vidrio.
func _mira_el_pano() -> bool:
	var n := _nico()
	if not j.interior(n) or n.x < -.5 or n.x > 5.0 or n.z < -3.4 or n.z > 1.5:
		return false
	var cam: Camera3D = j.nico.cam
	var hacia := (PANO - cam.global_position).normalized()
	return -cam.global_transform.basis.z.dot(hacia) > .95


## Nico lo puede estar viendo: adelante, dentro del cuadro y sin una pared en el medio.
## Los vidrios del frente no tapan.
func a_la_vista(p: Vector3, lejos: float, margen := .35) -> bool:
	var cam: Camera3D = j.nico.cam
	var desde := cam.global_position
	if desde.distance_to(p) > lejos or cam.is_position_behind(p) or not cam.is_position_in_frustum(p):
		return false
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(desde, p, 1)
	var fuera: Array[RID] = _transparentes.duplicate()
	for i in 4:
		consulta.exclude = fuera
		var r: Dictionary = espacio.intersect_ray(consulta)
		if r.is_empty() or r.position.distance_to(p) < margen:
			return true
		var q: Vector3 = r.position
		var vidrio := absf(q.z + 4.0) < .2 and q.x > -2.3 and q.x < 5.1 and q.y > .4 and q.y < 2.45
		if not vidrio:
			return false
		fuera.append(r.rid)
	return false


## En qué lugar está un punto: el sonido pierde fuerza en cada pared que cruza.
func _cuarto(p: Vector3) -> String:
	if j.gomeria.interior(p):
		return "gomeria"
	if not j.interior(p):
		return "afuera"
	if _en_bano(p) or (p.x > 9.0 and p.z < -1.0):
		return "bano"
	return "deposito" if p.x >= 5.0 else "shop"


## Al alcance del oído: la distancia de OIDO[clave], menos con la lluvia fuerte y con paredes en el medio.
func _oye(p: Vector3, clave: String) -> bool:
	var n := _nico()
	var alcance: float = OIDO[clave]
	var clima = j.get("clima")
	if clima:
		alcance *= 1.0 - LLUVIA_TAPA * clampf((clima.intensidad - .3) / .65, 0.0, 1.0)
	if _cuarto(n) != _cuarto(p):
		alcance *= PARED
	return n.distance_to(p) <= alcance


## Nico mira para ese lado, aunque algo se lo tape: lo nota si pasa algo en esa dirección.
func _de_frente(p: Vector3, cono := .75) -> bool:
	var cam: Camera3D = j.nico.cam
	return -cam.global_transform.basis.z.dot((p - cam.global_position).normalized()) > cono


## Nico lo tuvo en cuadro con la vista libre: también es perceptible.
func vio(id: String):
	perceptible(id)
	if not mirados.has(id):
		mirados[id] = true
		h.medir("visto:" + id)


## Para el panel F1: lo deja en cola y pasa en cuanto se vuelve al juego, aunque ya haya pasado.
func forzar(id: String):
	hechos.erase(id)
	_forzados.append(id)


## El estímulo estuvo en cuadro, se mostró su texto o se reprodujo cerca.
## No equivale a afirmar que el jugador lo notó.
func perceptible(id: String):
	if not vistos.has(id):
		vistos[id] = true
		h.medir("perceptible:" + id)


func disparar(id: String, forzado := false):
	hechos[id] = true
	ultimo = id
	_disparo_t = _t
	h.medir("inquietud:" + id)
	if j.dev:
		j.dev.anotar("Inquietud  /  " + id + ("  (F1)" if forzado else ""))
	var s = j.sonido
	match id:
		"perro":
			# Otro perro, lejos en el campo. Chiquito se va hasta el borde y se queda mirando.
			s.play_fx("perro_lejos", CAMPO)
			# Un ladrido de campo se oye afuera; adentro, solo se nota si se ve a Chiquito mirar.
			if a_la_vista(j.perro.cabeza.global_position, 30.0):
				vio("perro")
			elif not j.interior(_nico()):
				perceptible("perro")
			j.perro.ladrar_hacia(CAMPO, 0)
			_perro_t = 16.0
		"radio":
			_radio()
		"fijo":
			s.play_fx("inq_timbre_uno", FIJO)
			# Desde el baño, la gomería o el fondo del playón con lluvia, el timbre no llega.
			if _oye(FIJO, "fijo"):
				perceptible("fijo")
		"f100_ida":
			_desde_ida = _t
			_arrancar("ida")
		"f100_vuelta":
			_arrancar("vuelta")
		"banquina":
			_estacionar()
			if _nico().distance_to(BANQUINA) <= OIDO.portazo:
				var portazo: AudioStreamPlayer3D = s.play_fx("portazo", BANQUINA + Vector3.UP)
				if portazo:
					portazo.unit_size = 17.0
				# El aviso del portazo, solo si se oyó o Nico miraba para ese lado: si no, se pierde.
				if _oye(BANQUINA, "portazo") or _de_frente(BANQUINA):
					perceptible("banquina")
		"luz_bano":
			_prender(false)
		"agua":
			if not _agua:
				_agua = s.bucle("inq_agua", self, s.GAIN.inq_agua, s.RADIOS.inq_agua)
				_agua.global_position = LAVABO
			_agua.play()
			_agua_t = 11.0
			_agua_fue = true
			j.edificio.chorro.show()
			j.edificio.chorro.scale = j.edificio.CHORRO_ABIERTO
			if _oye(LAVABO, "agua"):
				perceptible("agua")
		"cuaderno":
			_correr_cuaderno()
		"puerta_bano":
			var d: Dictionary = j.edificio.puertas.bano
			d.abierta = true
			d.hoja.position.x = d.destino * .3
			d.area.set_meta("prompt", Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo}))
			if _nico().distance_to(PUERTA_BANO) < 20.0:
				s.play_fx("inq_bisagra", PUERTA_BANO)
			if _oye(PUERTA_BANO, "bisagra"):
				perceptible("puerta_bano")
		"ripio":
			var x := clampf(_nico().x, -4.0, 7.5)
			var pasos: AudioStreamPlayer3D = s.play_fx("inq_ripio", Vector3(x + 3.0, .2, 5.9))
			if pasos:
				create_tween().tween_property(pasos, "global_position:x", x - 3.0, 5.2)
			# Con la tormenta encima o desde la vidriera, los pasos del fondo se pierden.
			if _oye(Vector3(x, .2, 5.9), "ripio"):
				perceptible("ripio")
		"reflejo":
			# En la línea de lo que Nico mira, medio metro del otro lado del vidrio, de frente a él.
			var cam: Vector3 = j.nico.cam.global_position
			var rumbo := PANO - cam
			rumbo.y = 0.0
			var pie := PANO + rumbo.normalized() * .6
			_sombra.position = Vector3(pie.x, 0, pie.z)
			_sombra.rotation.y = atan2(rumbo.x, rumbo.z)
			_sombra.show()
			_sombra_t = .7
			_sombra_desde = j.nico.cam.global_transform
			vio("reflejo")


# --- Radio ----------------------------------------------------------------


## Corta un segundo y vuelve en otra estación, sin que nadie toque el dial.
func _radio():
	var r = j.sonido.radio
	r.cortar(true)
	j.temporizador(1.0).connect(
		func():
			if not r.encendida:
				r.cortar(false)
				return
			if _oye(r.global_position, "radio"):
				perceptible("radio")
			var antes: int = r.actual()
			var otras: Array[int] = []
			for i in r.ESTACIONES.size():
				if i != antes and not r.ESTACIONES[i].get("oculta", false):
					otras.append(i)
			var i: int = otras[azar.randi_range(0, otras.size() - 1)]
			r.dial = r.ESTACIONES[i].pos
			r._meta = r.dial
			r._mostrar()
			r.cortar(false)
	)


# --- F-100 ----------------------------------------------------------------


func _arrancar(sentido: String):
	f100_estado = sentido
	_visto_t = 0.0
	var este := sentido == "ida"
	f100.position = Vector3(-PUNTA if este else PUNTA, 0, MANO_ESTE if este else MANO_OESTE)
	f100.rotation.y = -PI / 2 if este else PI / 2
	f100.show()
	_brasa.hide()
	_faros_f100(true)
	_motor_f100(true)
	_seguir_parada()
	# El camión de afueras espera a que la camioneta termine de pasar.
	j.sonido._traffic_wait = maxf(j.sonido._traffic_wait, 45.0)


func _estacionar():
	f100_estado = "banquina"
	_visto_t = 0.0
	_sin_ver = 0.0
	f100.position = BANQUINA
	f100.rotation.y = -PI / 2
	f100.show()
	_faros_f100(false)
	_motor_f100(false)
	_brasa.show()
	_seguir_parada()


func _motor_f100(prender: bool):
	var s = j.sonido
	if not _motor:
		_motor = s.bucle("inq_f100", f100, s.GAIN.inq_f100, s.RADIOS.inq_f100)
		_motor.position = Vector3(0, .8, -1.5)
	if prender and not _motor.playing:
		_motor.play()
	elif not prender:
		_motor.stop()


func _guardar_f100():
	f100_estado = ""
	f100.hide()
	_cuerpo.collision_layer = 0
	_motor_f100(false)
	_faros_f100(false)
	_brasa.hide()


func _seguir_f100(dt: float):
	if f100_estado == "":
		return
	# Sólida un cuadro después de aparecer: la física toma recién ahora el lugar nuevo.
	_cuerpo.collision_layer = 1
	var centro := f100.global_position + Vector3.UP
	var visto := a_la_vista(centro, 70.0)
	if f100_estado != "banquina":
		# El camión de afueras espera a que termine de pasar, aunque se quede frenada por Nico.
		j.sonido._traffic_wait = maxf(j.sonido._traffic_wait, 20.0)
		# Si el Renault sale a la ruta y nadie la mira, la camioneta ya pasó.
		if j.playa.moviendo and not visto:
			_guardar_f100()
			return
	if f100_estado == "banquina":
		# La brasa se aviva cada tanto: alguien fuma adentro, con las luces apagadas.
		_brasa.visible = fmod(_t, 4.3) < 1.4
		if visto:
			_visto_t += dt
			_sin_ver = 0.0
			if _visto_t > 1.0:
				identificadas["banquina"] = true
				vio("banquina")
		else:
			_sin_ver += dt
		# Si Nico se acerca, prende las luces y se va despacio. Si no, ya no está la próxima vez que mira.
		if _nico().distance_to(f100.global_position) < 12.0:
			f100_estado = "se_va"
			_brasa.hide()
			_faros_f100(true)
			_motor_f100(true)
		elif (identificadas.has("banquina") and _sin_ver > 20.0) or _sin_ver > 300.0:
			_guardar_f100()
		return
	# El motor baja de vueltas al pasar por el frente. Si Nico escucha el cambio
	# de espaldas a la ruta, puede darse vuelta y alcanzar a verla.
	if f100_estado in ["ida", "vuelta"]:
		var id := "f100_" + f100_estado
		_motor.pitch_scale = lerpf(.69, 1.04, smoothstep(11.0, 35.0, absf(centro.x)))
		if _motor.playing and absf(centro.x) < 18.0 and _oye(centro, "motor"):
			perceptible(id)
	if visto:
		_visto_t += dt
		if _visto_t > 1.2 and f100_estado in ["ida", "vuelta"] and not identificadas.has("f100_" + f100_estado):
			identificadas["f100_" + f100_estado] = true
			vio("f100_" + f100_estado)
	var rumbo := -f100.global_transform.basis.z
	rumbo.y = 0
	rumbo = rumbo.normalized()
	# Si Nico está delante, para y espera. No toca bocina.
	var rel := _nico() - f100.global_position
	rel.y = 0
	var adelante := rel.dot(rumbo)
	if adelante > -1.0 and adelante < 9.0 and (rel - rumbo * adelante).length() < 2.2:
		_quieta = .8
	_quieta -= dt
	if _quieta > 0.0:
		return
	var x := absf(f100.position.x)
	var vel := lerpf(4.5, 9.0, clampf((x - 25.0) / 30.0, 0.0, 1.0))
	f100.position += rumbo * vel * dt
	if absf(f100.position.x) > PUNTA + 1.0:
		_guardar_f100()


# --- Luz, agua, perro, reflejo ---------------------------------------------


func _corriente_bano(hay: bool):
	if not hay:
		luz_apagada = false


func _prender(prender: bool):
	luz_apagada = not prender
	_luz_oculta = 0.0
	j.utileria.luz("bano", prender)


func _seguir_luz(dt: float):
	if not luz_apagada:
		return
	# Nico la prendió con la tecla: ya no hay nada que volver a prender.
	if j.utileria.luces.bano.prendida:
		luz_apagada = false
		return
	# Apagada y ya vista así: un rato largo sin mirarla y vuelve a estar prendida, como si nada.
	if a_la_vista(APLIQUE, 60.0):
		_luz_oculta = 0.0
	else:
		_luz_oculta += dt
		if mirados.has("luz_bano") and _luz_oculta > 90.0:
			_prender(true)


func _seguir_agua(dt: float):
	if _agua_t <= 0.0:
		return
	_agua_t -= dt
	if _oye(LAVABO, "agua"):
		perceptible("agua")
	var n := _nico()
	# Para justo antes de que Nico llegue: adentro la canilla está como siempre.
	if _agua_t <= 0.0 or n.distance_to(LAVABO) < 3.6 or _en_bano(n):
		_agua_t = 0.0
		_agua.stop()
		_canilla_como_estaba()


## El chorro vuelve a lo que dejó Nico: la gotera de siempre o cerrada del todo (utileria.gd).
func _canilla_como_estaba():
	var chorro: MeshInstance3D = j.edificio.chorro
	chorro.scale = j.edificio.CHORRO_GOTA
	chorro.visible = j.utileria.canilla == "gotea"


func _seguir_perro(dt: float):
	if _perro_t <= 0.0:
		return
	_perro_t -= dt
	var p = j.perro
	if p.estado != "ladrar" or p._modo != "libre":
		_perro_t = 0.0
		return
	# Gruñe bajito y se queda agachado mirando el campo hasta que se le pasa.
	if p._sub == 2 and _perro_t > 0.0:
		p._t = minf(p._t, 1.0)


func _seguir_sombra(dt: float):
	if not _sombra.visible:
		return
	_sombra_t -= dt
	var cam: Transform3D = j.nico.cam.global_transform
	var movio: bool = (
		cam.origin.distance_to(_sombra_desde.origin) > .25 or cam.basis.z.dot(_sombra_desde.basis.z) < .996
	)
	if _sombra_t <= 0.0 or movio:
		_sombra.hide()


## Lo que Nico registra al pasar: si vio la luz prendida, y lo que cambió cuando lo vuelve a ver.
func _notar():
	if not libre():
		return
	var n := _nico()
	if not luz_apagada and j.utileria.luces.bano.prendida and a_la_vista(APLIQUE, 25.0):
		_luz_vista = true
	if luz_apagada and not mirados.has("luz_bano") and a_la_vista(APLIQUE, 14.0):
		vio("luz_bano")
	var puerta: Dictionary = j.edificio.puertas.bano
	# Solo mientras siga como la dejó la inquietud: si Nico la movió, ya sabe cómo estaba.
	var entreabierta: bool = puerta.abierta and absf(puerta.hoja.position.x - puerta.destino * .3) < .02
	if hechos.has("puerta_bano") and entreabierta and n.distance_to(PUERTA_BANO) < 7.0:
		# La hoja corrida tapa el centro del vano: alcanza con ver el marco.
		if a_la_vista(PUERTA_BANO, 7.0, .8):
			vio("puerta_bano")
	if _cuaderno_en != Vector3.ZERO and _cuaderno:
		var b := _cuaderno
		if b.global_position.distance_to(_cuaderno_en) > .2:
			_cuaderno_en = Vector3.ZERO
		elif n.distance_to(b.global_position) < 2.6 and a_la_vista(b.global_position, 2.6):
			_cuaderno_en = Vector3.ZERO
			vio("cuaderno")
	if _agua_fue and _agua_t <= 0.0 and n.distance_to(LAVABO) < 2.4:
		_agua_fue = false


## El cuaderno de turnos aparece corrido sobre el mostrador, girado, más cerca del borde.
func _correr_cuaderno():
	var b := _cuaderno
	if not b:
		return
	var base: Transform3D = j.objetos._inicio[b]
	var giro := Basis(Vector3.UP, .55) * base.basis
	for corrido in [Vector3(-.32, .015, -.12), Vector3(.05, .015, -.22), Vector3(-.2, .015, .25)]:
		var donde := Transform3D(giro, base.origin + corrido)
		if _cabe(b, donde):
			b.global_transform = donde
			b.linear_velocity = Vector3.ZERO
			b.angular_velocity = Vector3.ZERO
			b.sleeping = false
			_cuaderno_en = donde.origin
			return


## Con ese giro y en ese lugar no toca el escenario ni otro objeto.
func _cabe(b: RigidBody3D, donde: Transform3D) -> bool:
	for c in b.get_children():
		if c is CollisionShape3D:
			var consulta := PhysicsShapeQueryParameters3D.new()
			consulta.shape = c.shape
			consulta.transform = donde * c.transform
			consulta.collision_mask = 1 | j.objetos.CAPA
			consulta.exclude = [b.get_rid()]
			return b.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()
	return true


## Lo que se vio vuelve después, como un pensamiento: el libro de la gomería y las manos en el vidrio.
# --- Guardado --------------------------------------------------------------


func estado() -> Dictionary:
	return {
		"hechos": hechos.keys(),
		"vistos": vistos.keys(),
		"identificadas": identificadas.keys(),
		"mirados": mirados.keys(),
	}


## Al retomar: lo que pasó y lo que se vio sigue contando; lo que estaba en marcha se apaga.
func restaurar(d: Dictionary):
	hechos.clear()
	vistos.clear()
	identificadas.clear()
	mirados.clear()
	for clave in ["hechos", "vistos", "identificadas", "mirados"]:
		# Antes de la señal sonora sólo se anotaban las F-100 vistas; antes de la 1.0.1 lo mirado
		# no se separaba de lo percibido.
		var lista = d.get(clave, d.get("vistos", []) if clave in ["identificadas", "mirados"] else [])
		if lista is Array:
			for id in lista:
				get(clave)[str(id)] = true
	_forzados.clear()
	_guardar_f100()
	_escondida = false
	_prender(true)
	_agua_t = 0.0
	_agua_fue = false
	if _agua:
		_agua.stop()
	_canilla_como_estaba()
	_sombra.hide()
	_perro_t = 0.0
	_cuaderno_en = Vector3.ZERO


## Para el panel: todo como al empezar la noche.
func reiniciar():
	restaurar({})


func resumen() -> String:
	var faltan: Array[String] = []
	for id in EVENTOS:
		if not hechos.has(id):
			faltan.append(id)
	return (
		"Último  %s   ·   F-100  %s\nPasaron  %s\nPercibidos  %s\nFaltan  %s"
		% [
			ultimo if ultimo != "" else "—",
			f100_estado if f100_estado != "" else "—",
			", ".join(hechos.keys()) if hechos else "nada",
			", ".join(vistos.keys()) if vistos else "nada",
			", ".join(faltan) if faltan else "nada",
		]
	)
