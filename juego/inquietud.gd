extends Node3D
const Copy = preload("res://copy.gd")
## Inquietud: microeventos de los tiempos lentos (el turno, el descanso de Mariana y la hora muerta de la lista).
## Nada sobrenatural: un perro lejos, la radio que se corta, una camioneta que pasa dos veces, una luz,
## una puerta, un cuaderno que no estaba ahí. Cosas que se pueden perder y que hacen dudar de la memoria.
##
## Reglas:
##   · solo con la historia en curso y en ETAPAS, nunca con un diálogo, un papel, la pausa, el fijo
##     sonando o el camionero en la ventanilla (todo eso es estímulo y vuelve a cero la quietud);
##   · entre uno y otro pasan de ENTRE.x a ENTRE.y segundos, y cada uno ocurre una sola vez por partida;
##   · cada evento tiene un nivel (1 sutil, 2 algo cambió, 3 alguien estuvo): la intensidad que se permite
##     sube por etapa. Se reserva parte del repertorio para después de los envases;
##   · lo que cambia de lugar o de estado solo cambia fuera de la vista de Nico (a_la_vista);
##   · uno de nivel 3 queda reservado para el final de la hora muerta (lista hecha, camionero ido): el tope
##     no se agota sin él y el cierre de las 02:05 lo espera un rato (remate_listo).
## Telemetría: «inquietud:» cuando pasa, «perceptible:» si Nico lo pudo oír (según la habitación y la lluvia)
## o ver, y «visto:» si lo tuvo en cuadro con la vista libre.
## estado() y restaurar() van con el punto de reanudación de episodio.gd. forzar() es para el panel F1.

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
## Tope acumulado. El que explora mucho no agota el repertorio antes de conocer a Mariana.
const ETAPAS := {"turno": 3, "descanso": 5, "tareas": 8}
## Segundos entre un evento y el siguiente (al azar en el rango) y antes del primero de la noche.
const ENTRE := Vector2(48.0, 65.0)
const PRIMERO := 35.0
## Segundos sin estímulos que pide cada nivel, y la quietud larga que sube un punto la intensidad.
const QUIETUD := [0.0, 14.0, 21.0, 29.0]
const LARGA := 120.0
## Lugares.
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
## Paño de la derecha de la entrada, donde a las 03:12 quedan las manos en el vidrio (tareas.gd).
const PANO := Vector3(2.45, 1.45, -4.0)
const COLOR_F100 := "#8b9095"
## Etapas del clímax en las que puede volver lo que se vio (ver _ecos).
const ECO_MANOS := ["partida", "monitor", "regresa", "arqueo", "planilla"]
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
## Cuánto puede esperar el cierre de las 02:05 al remate de nivel 3 (s).
const REMATE_TOPE := 80.0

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
## Segundos del final de la hora muerta sin el remate de nivel 3.
var _remate_espera := 0.0
## Lo que Nico ya dijo: cada comentario sale una vez.
var dichos := {}
var quietud := 0.0
var espera := PRIMERO
var ultimo := ""
var azar := RandomNumberGenerator.new()
var _t := 0.0
var _etapa := ""
var _forzados: Array[String] = []
var _cola: Array = []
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
var _manos_t := 0.0
var _leyendo_libro := false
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
	m.albedo_color = Color("#07090c", .62)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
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
		quietud = 0.0
		return
	_t += dt
	_seguir_f100(dt)
	_seguir_parada()
	_seguir_luz(dt)
	_seguir_agua(dt)
	_seguir_perro(dt)
	_seguir_sombra(dt)
	_notar()
	_ecos(dt)
	_hablar()
	if not _forzados.is_empty() and libre():
		disparar(_forzados.pop_front(), true)
	if h.etapa != _etapa:
		_etapa = h.etapa
		quietud = 0.0
		if _etapa == "turno":
			espera = maxf(espera, PRIMERO)
	if _etapa not in ETAPAS:
		# Fuera del turno y de la hora muerta (el cierre, el salto a las 03:12) la F-100 no sigue: se va en
		# cuanto Nico no la mira.
		if f100_estado != "" and not a_la_vista(f100.global_position + Vector3.UP, 70.0):
			_guardar_f100()
		return
	# El reloj de la historia también espera afuera del playón. Las señales que ya
	# empezaron siguen su curso, pero no gastamos otra mientras Nico está en El Tala.
	if _etapa in ["turno", "tareas"] and not h.ensayo and (j.paseo.fuera() or j.paseo.bici.montado):
		quietud = 0.0
		return
	if _final_hora_muerta() and falta_remate():
		# El cierre exige que haya sonado el fijo. La calma anterior puede durar 40 s
		# y el timbre vuelve a cero la quietud, así que esa calma no consume el tope.
		if not h.llamadas.is_empty():
			_remate_espera += dt
		# El remate no espera la tanda entera: apenas pasó el último un rato.
		if _t - _disparo_t > ENTRE.x * .6:
			espera = minf(espera, 4.0)
	if (hechos.size() >= ETAPAS[_etapa] and not (_etapa == "tareas" and falta_remate())) or estimulo():
		quietud = 0.0
		return
	quietud += dt
	espera -= dt
	# Con un aviso en pantalla (una queja de alguien, un pensamiento) espera a que se vaya: no se pisan.
	if espera > 0.0 or j.hud.tiempo > .3:
		return
	var id := elegir()
	if id != "":
		disparar(id)


## Nada en pantalla que no sea el mundo: sin diálogo, papel, pausa, celular ni cartel.
func libre() -> bool:
	return not j.pausa and j.lectura == "" and j.ui.modo == "" and not j.conversacion.activo


## Algo que acaba de pasar, sigue pasando o Nico todavía tiene que decir: la gente no le habla encima.
func en_curso() -> bool:
	return (
		activo
		and (
			not _cola.is_empty()
			or f100_estado in ["ida", "vuelta", "se_va"]
			or _sombra.visible
			or _agua_t > 0.0
			or _perro_t > 0.0
			or _t - _disparo_t < 8.0
		)
	)


## Algo de la historia que ocupa a Nico: vuelve a cero la quietud.
func estimulo() -> bool:
	return (
		not libre()
		or h.llama != ""
		or h.cliente not in ["", "listo"]
		or h.calma > 32.0
		or j.tareas.frotando
		or j.playa.moviendo
		or j.objetos.sorbiendo()
	)


func intensidad() -> int:
	if _etapa == "turno":
		return 2 if quietud >= LARGA or hechos.size() >= 2 else 1
	if _etapa == "descanso":
		return 2
	return 3 if hechos.size() >= 4 or quietud >= LARGA or _final_hora_muerta() else 2


## Todavía no pasó ninguno de «alguien estuvo».
func falta_remate() -> bool:
	for id in hechos:
		if EVENTOS.get(id, 0) == 3:
			return false
	return true


## El final de la hora muerta: la lista entera, el camionero ido y nadie en el fijo.
func _final_hora_muerta() -> bool:
	return _etapa == "tareas" and h.cliente == "listo" and h.llama == "" and j.tareas.obligatorias()


## El cierre de las 02:05 puede llegar: ya pasó uno de nivel 3, la inquietud está apagada o esperó bastante.
func remate_listo() -> bool:
	return not activo or not falta_remate() or _remate_espera >= REMATE_TOPE


## Si ya se perdió una pista, reservamos la próxima para un sonido que llegue
## a este ambiente o para un gesto que esté a la vista.
func _al_alcance(id: String) -> bool:
	match id:
		"agua":
			return _oye(LAVABO, "agua")
		"fijo":
			return _oye(FIJO, "fijo")
		"radio":
			return _oye(j.sonido.radio.global_position, "radio")
		"puerta_bano":
			return _oye(PUERTA_BANO, "bisagra")
		"banquina":
			return _oye(BANQUINA, "portazo") or _de_frente(BANQUINA)
		"f100_ida", "f100_vuelta":
			var z := MANO_ESTE if id == "f100_ida" else MANO_OESTE
			return _oye(Vector3(0, 1, z), "motor")
		"ripio":
			return _oye(Vector3(clampf(_nico().x, -4.0, 7.5), .2, 5.9), "ripio")
		"luz_bano", "cuaderno":
			return false
	return true


## La radio ocupa el lugar de uno de los dos ruidos habituales de la noche.
## La elección dura toda la partida, aunque cambie de estación o apague el aparato.
var reemplazo := ""


func _disponible(id: String) -> bool:
	return id != reemplazo and not hechos.has(id) and puede(id)


## Al principio del turno arranca bajo. Después de Rubén tienen prioridad las señales
## de alguien cerca. Si la posición de Nico no lo permite, se elige una más leve.
func elegir() -> String:
	# El remate: al final de la hora muerta, o con un lugar solo en el tope, nada más que nivel 3.
	if _etapa == "tareas" and falta_remate() and (_final_hora_muerta() or hechos.size() >= ETAPAS.tareas - 1):
		if quietud < QUIETUD[3]:
			return ""
		var remates: Array[String] = []
		for id in EVENTOS:
			if EVENTOS[id] == 3 and _disponible(id):
				if _al_alcance(id):
					remates.append(id)
				elif _remate_espera > 25.0 and remates.is_empty():
					remates.append(id)
		return "" if remates.is_empty() else remates[azar.randi_range(0, remates.size() - 1)]
	# Si la última pista pudo quedar fuera de cuadro, dar prioridad a una próxima
	# y audible. Se mantienen las condiciones de cada escena y el intervalo.
	if hechos.size() > vistos.size() or hechos.size() < 2:
		if hechos.is_empty() and reemplazo == "" and puede("radio") and _al_alcance("radio"):
			return "radio"
		var cercanos: Array[String] = []
		for id in EVENTOS:
			var nivel: int = EVENTOS[id]
			if nivel <= intensidad() and quietud >= QUIETUD[nivel] and _disponible(id) and _al_alcance(id):
				cercanos.append(id)
		if not cercanos.is_empty():
			return cercanos[azar.randi_range(0, cercanos.size() - 1)]
		# Tras perder una pista esperamos hasta 18 s a que cambie de ambiente.
		if espera > -18.0 and hechos.size() > vistos.size():
			return ""
	for nivel in range(intensidad(), 0, -1):
		if quietud < QUIETUD[nivel]:
			continue
		var candidatos: Array[String] = []
		for id in EVENTOS:
			if EVENTOS[id] == nivel and _disponible(id):
				if id in ["agua", "puerta_bano", "fijo", "f100_vuelta", "ripio"] and not _al_alcance(id):
					continue
				candidatos.append(id)
		if not candidatos.is_empty():
			return candidatos[azar.randi_range(0, candidatos.size() - 1)]
	return ""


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
			return h.llama == "" and n.distance_to(FIJO) < 14.0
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
	# El camionero en la ventanilla señala la parada: la que anda se va en cuanto nadie la mira.
	if f100_estado != "" and h.cliente not in ["", "listo"] and _escondida:
		if not a_la_vista(f100.global_position + Vector3.UP, 70.0):
			_guardar_f100()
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
	quietud = 0.0
	espera = azar.randf_range(ENTRE.x, ENTRE.y)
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
			decir(
				"inquietud.perro",
				Copy.t("inquietud.perro"),
				4.0,
				4.0,
				func(): return a_la_vista(j.perro.cabeza.global_position, 30.0)
			)
		"radio":
			if hechos.size() == 1:
				reemplazo = "fijo" if azar.randf() < .5 else "f100_ida"
			_radio()
		"fijo":
			s.play_fx("inq_timbre_uno", FIJO)
			# Desde el baño, la gomería o el fondo del playón con lluvia, el timbre no llega.
			if _oye(FIJO, "fijo"):
				perceptible("fijo")
				decir("inquietud.fijo", Copy.t("inquietud.fijo"), 3.0, 2.2)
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
					decir(
						"inquietud.apaga",
						Copy.t("inquietud.apaga"),
						3.2,
						.3,
						func(): return f100_estado == "banquina" and not mirados.has("banquina")
					)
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
				decir("inquietud.agua", Copy.t("inquietud.agua"), 3.0, 1.2)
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
				decir("inquietud.ripio", Copy.t("inquietud.ripio"), 3.5, 5.8)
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


## Corta un segundo y vuelve: en AM 740 con otra voz que dice mal la hora; en otra, en otra estación.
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
			if r.actual() == 0:
				var voz: AudioStreamPlayer3D = j.sonido.play_fx("inq_radio_hora", r.global_position)
				if voz:
					voz.bus = "Radio"
				j.hud.aviso(Copy.t("inquietud.radio_hora"), 3.6)
				j.temporizador(4.4).connect(func(): r.cortar(false))
				decir(
					"inquietud.radio_hora.nico",
					Copy.t("inquietud.radio_hora.nico", {"hora": j.hud.reloj.text}),
					4.0,
					4.8
				)
			else:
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
				decir(
					"inquietud.radio_otra.nico",
					Copy.t("inquietud.radio_otra.nico", {"estacion": r.rotulo(i)}),
					4.0,
					1.6
				)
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
			decir("inquietud.banquina.se_va", Copy.t("inquietud.banquina.se_va"), 3.5, 1.5)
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
			# Nico lo comenta solo si estaba cerca de la ruta o mirando para ese lado: si no, se pierde.
			var atento := centro.distance_to(_nico()) < 16.0 or _de_frente(centro)
			if not visto and not mirados.has(id) and atento and not estimulo():
				var frase := Copy.t("inquietud.motor_ida")
				if f100_estado == "vuelta":
					frase = (
						Copy.t("inquietud.motor_vuelta") if vistos.has("f100_ida") else Copy.t("inquietud.motor_solo")
					)
				decir(
					"motor_" + id,
					frase,
					3.4,
					.1,
					func(): return not mirados.has(id) and _motor.playing and not estimulo()
				)
	if visto:
		_visto_t += dt
		if _visto_t > 1.2 and f100_estado in ["ida", "vuelta"] and not identificadas.has("f100_" + f100_estado):
			identificadas["f100_" + f100_estado] = true
			vio("f100_" + f100_estado)
			if f100_estado == "vuelta" and identificadas.has("f100_ida"):
				decir("inquietud.f100_vuelta", Copy.t("inquietud.f100_vuelta"), 4.0, .6)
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
		decir("inquietud.reflejo", Copy.t("inquietud.reflejo"), 3.5, .9)


## Lo que Nico registra al pasar: si vio la luz prendida, y lo que cambió cuando lo vuelve a ver.
func _notar():
	if not libre():
		return
	var n := _nico()
	if not luz_apagada and j.utileria.luces.bano.prendida and a_la_vista(APLIQUE, 25.0):
		_luz_vista = true
	if luz_apagada and not mirados.has("luz_bano") and a_la_vista(APLIQUE, 14.0):
		vio("luz_bano")
		decir("inquietud.luz_bano", Copy.t("inquietud.luz_bano"), 3.5, .5)
	var puerta: Dictionary = j.edificio.puertas.bano
	# Solo mientras siga como la dejó la inquietud: si Nico la movió, ya sabe cómo estaba.
	var entreabierta: bool = puerta.abierta and absf(puerta.hoja.position.x - puerta.destino * .3) < .02
	if hechos.has("puerta_bano") and entreabierta and n.distance_to(PUERTA_BANO) < 7.0:
		# La hoja corrida tapa el centro del vano: alcanza con ver el marco.
		if a_la_vista(PUERTA_BANO, 7.0, .8):
			vio("puerta_bano")
			decir("inquietud.puerta", Copy.t("inquietud.puerta"), 3.5, .4)
	if _cuaderno_en != Vector3.ZERO and _cuaderno:
		var b := _cuaderno
		if b.global_position.distance_to(_cuaderno_en) > .2:
			_cuaderno_en = Vector3.ZERO
		elif n.distance_to(b.global_position) < 2.6 and a_la_vista(b.global_position, 2.6):
			_cuaderno_en = Vector3.ZERO
			vio("cuaderno")
			decir("inquietud.cuaderno", Copy.t("inquietud.cuaderno"), 3.5, .5)
	if _agua_fue and _agua_t <= 0.0 and n.distance_to(LAVABO) < 2.4:
		_agua_fue = false
		# Lo que dice depende de cómo la había dejado: goteando o cerrada bien.
		match j.utileria.canilla:
			"gotea":
				decir("inquietud.agua.cerrada", Copy.t("inquietud.agua.cerrada"), 3.5, .6)
			"cerrada":
				decir("inquietud.agua.cerrada", Copy.t("inquietud.agua.cerrada_bien"), 3.5, .6)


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
func _ecos(dt: float):
	if j.lectura == "gom_libro":
		_leyendo_libro = true
	elif _leyendo_libro:
		_leyendo_libro = false
		if identificadas.has("f100_ida") and identificadas.has("f100_vuelta"):
			decir("inquietud.eco.libro", Copy.t("inquietud.eco.libro"), 4.5, .8)
	if h.etapa not in ECO_MANOS or not libre():
		return
	var cam: Camera3D = j.nico.cam
	# La puerta del baño que encontró entreabierta: a las 03:12 las pisadas terminan ahí.
	if mirados.has("puerta_bano") and _de_frente(PUERTA_BANO, .9) and a_la_vista(PUERTA_BANO, 9.0, .8):
		decir("inquietud.eco.puerta", Copy.t("inquietud.eco.puerta"), 4.0, .6)
	# Las manos en el vidrio remiten al reflejo solo si el reflejo pasó y se vio. Si no, quedan solas.
	if not mirados.has("reflejo"):
		return
	var hacia := (PANO - cam.global_position).normalized()
	if cam.global_position.distance_to(PANO) < 3.5 and -cam.global_transform.basis.z.dot(hacia) > .96:
		_manos_t += dt
		if _manos_t > 1.2:
			decir("inquietud.eco.manos", Copy.t("inquietud.eco.manos"), 4.0, 0.0)
	else:
		_manos_t = 0.0


# --- Lo que dice Nico ------------------------------------------------------


## Un comentario de Nico, una sola vez por clave. Sale cuando no hay otro aviso en pantalla y se pierde
## si en seis segundos no encontró lugar (o si `cuando` deja de cumplirse).
func decir(clave: String, texto: String, segundos: float, demora: float, cuando := Callable(), senal := ""):
	if dichos.has(clave):
		return
	dichos[clave] = true
	_cola.append({"texto": texto, "dura": segundos, "desde": _t + demora, "cuando": cuando, "senal": senal})


func _hablar():
	for i in range(_cola.size() - 1, -1, -1):
		var c: Dictionary = _cola[i]
		if _t < c.desde:
			continue
		if _t > c.desde + 6.0:
			_cola.remove_at(i)
			continue
		if not libre() or j.hud.tiempo > .25:
			continue
		_cola.remove_at(i)
		var cuando: Callable = c.cuando
		if cuando.is_valid() and not cuando.call():
			continue
		j.hud.aviso(c.texto, c.dura)
		if c.senal != "":
			perceptible(c.senal)
		return


# --- Guardado --------------------------------------------------------------


func estado() -> Dictionary:
	return {
		"hechos": hechos.keys(),
		"vistos": vistos.keys(),
		"dichos": dichos.keys(),
		"identificadas": identificadas.keys(),
		"mirados": mirados.keys(),
		"reemplazo": reemplazo
	}


## Al retomar a las 03:12: lo que pasó y lo que se vio sigue contando; lo que estaba en marcha se apaga.
func restaurar(d: Dictionary):
	reemplazo = str(d.get("reemplazo", ""))
	hechos.clear()
	vistos.clear()
	dichos.clear()
	identificadas.clear()
	mirados.clear()
	for clave in ["hechos", "vistos", "dichos", "identificadas", "mirados"]:
		# Antes de la señal sonora sólo se anotaban las F-100 vistas; antes de la 1.0.1 lo mirado
		# no se separaba de lo percibido.
		var lista = d.get(clave, d.get("vistos", []) if clave in ["identificadas", "mirados"] else [])
		if lista is Array:
			for id in lista:
				get(clave)[str(id)] = true
	_forzados.clear()
	_cola.clear()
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
	quietud = 0.0
	espera = PRIMERO
	_remate_espera = 0.0


## Para el panel: todo como al empezar la noche.
func reiniciar():
	restaurar({})


func resumen() -> String:
	var faltan: Array[String] = []
	for id in EVENTOS:
		if not hechos.has(id):
			faltan.append(id)
	return (
		"Intensidad %d  ·  quietud %.0f s  ·  próximo en %.0f s\nÚltimo  %s   ·   F-100  %s\nPasaron  %s\nPercibidos  %s\nFaltan  %s"
		% [
			intensidad(),
			quietud,
			maxf(espera, 0.0),
			ultimo if ultimo != "" else "—",
			f100_estado if f100_estado != "" else "—",
			", ".join(hechos.keys()) if hechos else "nada",
			", ".join(vistos.keys()) if vistos else "nada",
			", ".join(faltan) if faltan else "nada",
		]
	)
