extends Node3D
## Puesta del playón. Una sola visita a la vez. El auto no bloquea el paso en movimiento.
const Autos = preload("res://desvio_auto.gd")
const Personas = preload("res://personas.gd")
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const SERGIO := Vector3(.3, 0, 1.15)
const PLAYA := Vector3(4.4, 0, -7.05)
const VIDRIO := Vector3(1.46, 0, -4.61)
# Paño a la izquierda de la entrada, lejos de la ventanilla y del lugar de la bici.
const PANO := Vector3(-.97, 0, -4.59)
const NUDILLOS := Vector3(-1.18, 1.47, -4.07)
const PUERTA := Vector3(-.12, 0, -4.55)
const LATERAL := Vector3(9.18, 0, 2.)
# El hueco entre el baño y el depósito tiene sólo un metro de ancho.
const RODEO := [
	Vector3(1.4, 0, -5.02),
	Vector3(5.55, 0, -5.05),
	Vector3(7.38, 0, -4.44),
	Vector3(8.19, 0, -1.23),
	Vector3(8.36, 0, -.49),
	Vector3(9.42, 0, -.49),
	Vector3(9.45, 0, .61),
	LATERAL
]
# Las visitas no pisan la misma baldosa. Los extremos evitan el parante y la bandeja.
const SITIOS := {
	"familia": Vector3(4.46, 0, -7.39),
	"clio": Vector3(3.92, 0, -6.32),
	"matrimonio": Vector3(1.28, 0, -4.72),
	"ruben": Vector3(1.57, 0, -4.55),
	"aviso": Vector3(1.22, 0, -4.9),
	"amenaza": Vector3(1.96, 0, -4.57),
	"decision": Vector3(1.96, 0, -4.57),
}
const CAJA := ["manana", "pueblo", "regreso", "siesta", "turno", "relevo"]
const VISITAS := {
	"vial": "hombre",
	"cartel": "hombre",
	"familia": "cliente",
	"matrimonio": "don_oscar",
	"clio": "mariana",
	"ruben": "ruben",
	"aviso": "viajero",
	"amenaza": "hombre",
	"decision": "hombre",
}
const A_CARGAR := ["vial", "cartel", "clio", "familia"]
const VIALES := ["vial", "cartel", "amenaza", "decision"]
const SALIR := [
	Vector3(.1, 0, -2.3), Vector3(0, 0, -5.3), Vector3(-6, 0, -5.6), Vector3(-16.5, 0, -6.3), Vector3(-17.3, 0, 4.1)
]
var j
var auto_actual: Node3D
var estado := ""
var etapa := ""
var _gente
var _chaleco: MeshInstance3D
var _gorra: MeshInstance3D
var _sombra := StandardMaterial3D.new()
var _piel: Array[MeshInstance3D] = []
var _piloto: MeshInstance3D
var _capucha: MeshInstance3D
var _vidrio: Material
var _visita := ""
var _id := ""
var _reloj := 0.0
var _curva: Curve3D
var _largo := 0.0
var _avance := 0.0
var _velocidad := 0.0
var _motor: AudioStreamPlayer3D
var _mezcla := 0.0
var _delfin: Node3D
var _impulso := 0.0
var _oyo_delfin := false
var _bocina := 0.0
var _aviso := false
var _veces := 0
var en_puerta := false
var en_lateral := false
var asedio := preload("res://desvio_asedio.gd").new()
var _mirar_en := 0.
var _volver_en := 0.
var _asomado := false
var _doblar := false
var _sergio_sale := false
var _chapa: Area3D


func montar(juego):
	j = juego
	_gente = j.gente
	_vidrio = j.playa._cristal()
	_reparto()
	asedio.montar(j)
	set_process(false)


func _reparto():
	var a = _gente._actores.hombre
	_sombra.albedo_color = Color("#100f0f")
	_sombra.roughness = 1.
	for m in a.cabeza.find_children("*", "MeshInstance3D", true, false):
		if m.material_override == _gente._material:
			_piel.append(m)
	var p := Personas.Pieza.new()
	p.forma(
		[[.042, .249, .18], [.22, .232, .18], [.338, .244, .193], [.488, .249, .145], [.55, .132, .125]], "#dc5c20", 10
	)
	p.forma([[.155, .243, .184], [.201, .24, .184]], "#ece6b2", 10)
	p.forma([[.305, .247, .194], [.353, .248, .196]], "#e6e5c9", 10)
	for d in [-1, 1]:
		p.panel(
			Vector3(.101 * d - .02, .35, .182),
			Vector3(.128 * d - .02, .497, .144),
			Vector3(.128 * d + .02, .497, .144),
			Vector3(.101 * d + .02, .35, .182),
			"#e8e8bd"
		)
		p.frente(d * .084, .257, .181, .111, .056, "#97462a")
	p.frente(.003, .233, .19, .012, .33, "#5d3926")
	_chaleco = p.terminar(a.cuerpo, _gente._material)
	p = Personas.Pieza.new()
	p.forma([[.176, .111, .139], [.255, .112, .126], [.284, .066, .086]], "#363933", 10)
	p.forma([[.182, .108, .093, .121], [.194, .109, .094, .121]], "#474937", 10)
	p.frente(0, .224, .134, .043, .027, "#f29d43")
	_gorra = p.terminar(a.cabeza, _gente._material)
	# La abertura del piloto deja ver sólo una tira del chaleco.
	p = Personas.Pieza.new()
	p.forma(
		[[-.045, .266, .209], [.19, .257, .207], [.37, .264, .211], [.492, .254, .167], [.56, .131, .136]],
		"#202b2c",
		12
	)
	p.forma([[.47, .182, .167], [.64, .157, .16]], "#192224", 12)
	p.panel(
		Vector3(-.014, .15, .208),
		Vector3(-.061, .45, .208),
		Vector3(.061, .45, .208),
		Vector3(.014, .15, .208),
		"#874427"
	)
	p.frente(0, .335, .21, .081, .025, "#898972")
	p.frente(0, .296, .213, .008, .302, "#171c1b")
	for lado in [-1, 1]:
		p.frente(lado * .148, .325, .18, .115, .019, "#7b8278")
	_piloto = p.terminar(a.cuerpo, _gente._material)
	# Tres costuras longitudinales. La tela avanza sobre la frente y se
	# recoge contra el cuello. La cara interior se ve al mirar desde abajo.
	var tela: StandardMaterial3D = _gente._material.duplicate()
	tela.cull_mode = BaseMaterial3D.CULL_DISABLED
	p = Personas.Pieza.new()
	var perfil := [
		# altura, abertura, profundidad, ancho, nuca
		[-.074, .041, .153, .165, -.151],
		[.038, .072, .147, .145, -.154],
		[.122, .083, .168, .139, -.145],
		[.173, .064, .19, .134, -.139],
		[.201, .0, .205, .125, -.128]
	]
	for lado in [-1, 1]:
		var anterior := []
		for f in perfil:
			var borde := Vector3(lado * f[1], f[0], f[2])
			var fila := [
				borde - Vector3(lado * .012, 0, .036),
				borde,
				Vector3(lado * f[3], f[0], .038),
				Vector3(lado * f[3] * .8, f[0], f[4] * .7),
				Vector3(0, f[0], f[4])
			]
			if not anterior.is_empty():
				for i in 4:
					p.panel(
						anterior[i],
						fila[i],
						fila[i + 1],
						anterior[i + 1],
						["#11181a", "#263033", "#1d2628", "#182125"][i]
					)
			anterior = fila
		var alto := Vector3(0, .292, .012)
		for i in range(1, 4):
			p.tri(anterior[i], alto, anterior[i + 1], "#293335")
	_capucha = p.terminar(a.cabeza, tela)
	_piloto.hide()
	_capucha.hide()
	_gente._capas(a)
	_chaleco.hide()
	_gorra.hide()
	# Los visitantes secundarios tienen sus propias caras, ropa y maneras de esperar.
	var oscar = _gente.vecino(
		j.g, "don_oscar", Copy.t("personas.nombre.hombre"), .965, "#af8768", "#97887c", "#846043", "#403735"
	)
	p = Personas.Pieza.new()
	for lado in [-1, 1]:
		for alto in [.097, .125]:
			p.frente(.039 * lado, alto, .122, .061, .005, "#4a3b2c")
		for x in [-.029, .029]:
			p.frente(.039 * lado + x, .111, .123, .004, .028, "#4a3b2c")
	p.frente(0, .117, .123, .019, .005, "#695136")
	p.frente(0, .069, .116, .074, .014, "#806f62")
	p.terminar(oscar.cabeza, _gente._material)
	var viajero = _gente.vecino(
		j.g, "viajero", Copy.t("personas.nombre.hombre"), 1.024, "#c18d66", "#261b1c", "#385572", "#343f41"
	)
	p = Personas.Pieza.new()
	p.forma([[.48, .154, .142, -.055], [.537, .192, .137, -.054], [.602, .144, .111, -.048]], "#202638", 10)
	p.forma([[.21, .232, .169], [.241, .23, .169]], "#d8ccac", 10)
	p.terminar(viajero.cuerpo, _gente._material)


func interlocutor() -> String:
	if etapa in CAJA:
		return "sergio"
	return VISITAS.get(etapa, "")


func listo() -> bool:
	return etapa in CAJA or estado == "espera"


## Sergio atiende la caja en ese tramo. En «Ahora no» lo dice la tabla de tramos; CAJA es de El Desvío.
func _sergio_en_caja(id: String) -> bool:
	if Tramos.existe(id):
		return Tramos.rasgo(id, "caja") == "sergio"
	return id in CAJA


func fase(id: String, instantaneo := false):
	if etapa == id and not instantaneo:
		return
	var antes := etapa
	etapa = id
	if id == "":
		_limpiar()
		_gente.ocultar("sergio")
		_sergio_sale = false
		set_process(false)
		return
	set_process(true)
	if antes == "":
		j.playa.estacionar("ruta")
	if _sergio_en_caja(id) or id in ["vial", "cartel"]:
		if not _gente._actores.sergio.raiz.visible or instantaneo:
			_gente.ubicar("sergio", SERGIO, PI if id == "manana" and j.nico.position.z < SERGIO.z else -.15)
			_gente.mirar("sergio", j.nico.cam)
		_sergio_sale = false
	elif (antes == "relevo" or (Tramos.existe(antes) and _sergio_en_caja(antes))) and not instantaneo:
		_salir_sergio()
	elif not _sergio_sale or instantaneo:
		_gente.ocultar("sergio")
		_sergio_sale = false
	if not instantaneo and ((antes == "vial" and id == "cartel") or (antes == "amenaza" and id == "decision")):
		return
	if id == "salida":
		# Al retomar, la decisión ya fue tomada. El amanecer espera que el playón esté vacío.
		if instantaneo or estado not in ["espera", "rodea"] or not auto_actual:
			_limpiar()
		else:
			despedir(false)
		return
	if id == "relevo" and not instantaneo and auto_actual:
		despedir(true)
		return
	_limpiar()
	if not VISITAS.has(id):
		return
	_visita = id
	_id = interlocutor()
	_abrigo(id in ["amenaza", "decision"])
	_chaleco.visible = id in VIALES and not _piloto.visible
	_gorra.visible = _chaleco.visible
	var tipo := "vial" if id in VIALES else id
	auto_actual = Autos.armar(j.g, tipo, _vidrio)
	add_child(auto_actual)
	_motor = j.sonido.motor_visita(auto_actual, tipo in ["vial", "ruben"])
	_delfin = auto_actual.get_node_or_null("Delfin")
	_impulso = 0.
	_oyo_delfin = false
	auto_actual.get_node("Pasajeros").show()
	if tipo == "vial":
		# Ambos dominios se leen con E. Comparten id, área y prompt.
		_chapa = j.g.action(
			auto_actual,
			Vector3(0, .59, 2.125),
			Vector3(1.32, .63, .28),
			"desvio_chapa",
			Copy.t("registro_camioneta.accion_leer_patente")
		)
		var frente := CollisionShape3D.new()
		frente.shape = _chapa.get_child(0).shape
		frente.position.z = -4.25
		_chapa.add_child(frente)
	_colision(false)
	if instantaneo:
		_estacionar()
		_gente.ubicar(_id, _destino(), -.65 if id in A_CARGAR else 0.0)
		_esperar(false)
	else:
		_entrar()


func _salir_sergio():
	if not j.edificio.puertas.frente.abierta:
		j.accion_puerta("frente")
	_gente.mirar("sergio", null)
	_gente.andar("sergio", SALIR, 1.69, PI)
	_sergio_sale = true


func _abrigo(lluvia: bool):
	var a = _gente._actores.hombre
	_piloto.visible = lluvia
	_capucha.visible = lluvia
	for m in _piel:
		m.material_override = _sombra if lluvia else _gente._material
	a.encapuchado = lluvia
	if a.cara:
		a.cara.set_shader_parameter("capucha", 1. if lluvia else 0.)


func _limpiar():
	_abrigo(false)
	asedio.limpiar()
	en_puerta = false
	en_lateral = false
	if _id != "":
		_gente.ocultar(_id)
	_chaleco.hide()
	_gorra.hide()
	if auto_actual:
		_motor.stop()
		_motor = null
		_delfin = null
		_colision(false)
		auto_actual.hide()
		auto_actual.queue_free()
		auto_actual = null
	_chapa = null
	_id = ""
	_visita = ""
	estado = ""
	_reloj = 0
	_bocina = 0
	_aviso = false


func _colision(activar: bool):
	auto_actual.get_node("Casco").collision_layer = 1 if activar else 0
	if _chapa:
		_chapa.collision_layer = 2 if activar else 0


func _estacionar():
	_motor.stop()
	auto_actual.position = j.playa.POS_DOS
	auto_actual.rotation.y = j.playa.ANG_DOS
	auto_actual.get_node("Faros").hide()
	auto_actual.get_node("Conductor").hide()
	_colision(not _estorba(auto_actual.transform))


func _destino() -> Vector3:
	if en_lateral:
		return LATERAL
	if en_puerta:
		return PUERTA
	return SITIOS.get(_visita, PLAYA if _visita in A_CARGAR else VIDRIO)


func _chofer() -> Vector3:
	return auto_actual.transform * Vector3(-1.33, 0, .29)


func _camino(llegada := false) -> Array:
	if llegada and _visita == "amenaza":
		return [Vector3(3.96, 0, -7.49), Vector3(2.62, 0, -5.91), PANO]
	if _visita in A_CARGAR:
		if _visita == "clio":
			return [Vector3(3.81, 0, -7.44), Vector3(3.65, 0, -6.75), _destino()]
		return [Vector3(3.968, 0, -7.65), _destino()]
	var meta := _destino()
	var borde := -5.65 if _visita == "matrimonio" else -5.24
	return [Vector3(3.96, 0, -7.49), Vector3(3.24, 0, -5.92), Vector3(meta.x + .17, 0, borde), meta]


# El trueno y el apagón esperan a que Nico entre, incluso si el chofer
# ya se bajó. Recién con el segundo golpe vuelve la luz del salón.
func _en_el_pano(dt: float):
	var d = j.desvio
	if estado == "al_costado":
		if d.activo and d.fase == "amenaza" and d.segundos < 18.08:
			return
		estado = "golpea_vidrio"
		_reloj = 0.
		_gente.gesto(_id, "doble_toque", NUDILLOS)
		j.clima.silencio(1.65)
		return
	for contacto in [.55, .88]:
		if _reloj >= contacto and _reloj - dt < contacto:
			# El clip normal contiene tres toques. Usar sólo el último
			# para sincronizar cada impacto con los nudillos del actor.
			var voz = j.sonido.play_fx("nudillos", NUDILLOS, .44)
			voz.pitch_scale = .9 if contacto < .6 else 1.04
	if _reloj < 1.95:
		return
	_gente.mirar(_id, null)
	_gente.andar(_id, [Vector3(-.58, 0, -4.88), Vector3(1.31, 0, -4.93), _destino()], 1.66, 0.)
	_gente._actores[_id].area.collision_layer = 0
	estado = "camina"


func _esperar(avisar: bool):
	estado = "espera"
	_reloj = 0
	_mirar_en = 5.4
	_volver_en = 0.
	_asomado = false
	_gente.mirar(_id, j.nico.cam)
	if _visita in ["amenaza", "decision"]:
		_gente.expresion(_id, .00083, .00017, true)
		# No dejar que el seguimiento libre lo arrastre a otro paño de vidrio.
		_gente.reposo(_id, "vidrio")
		if _visita == "amenaza":
			_gente.mirar(_id, Vector3(.86, 1.05, 2.6))
	elif _visita == "familia":
		_gente.mirar(_id, auto_actual.to_global(Vector3(.32, 1.1, .77)))
		_gente.gesto(_id, "retrovisor")
	elif _visita == "clio":
		_gente.gesto(_id, "abrigarse")
	elif _visita == "ruben":
		_gente.gesto(_id, "buscar_adentro")
	elif _visita == "matrimonio":
		_gente.gesto(_id, "anteojos")
	elif _visita == "vial":
		_gente.gesto(_id, "visera")
	elif _visita == "aviso":
		_gente.gesto(_id, "sacar_lluvia" if j.clima.intensidad > .1 else "buscar_adentro")
	if avisar:
		var fx := "chiflado" if _visita in ["familia", "vial", "ruben"] else "aplausos"
		if _visita in ["amenaza", "decision"]:
			fx = "nudillos"
		j.sonido.play_fx(fx, _destino() + Vector3.UP * 1.36)


## Cada visita se ocupa de lo suyo. Si Nico le habla, la conversación manda.
func _espera_viva():
	var a = _gente._actores[_id]
	if a.habla:
		if _visita == "amenaza" and not is_same(a.mira, j.nico.cam):
			_gente.mirar(_id, j.nico.cam)
		_volver_en = 0.
		_mirar_en = _reloj + 3.6
		return
	if _visita in ["amenaza", "decision"]:
		# Primero sigue la mano que escribe. Al oír a Nico alza la vista.
		if _visita == "amenaza" and etapa == "amenaza" and _reloj < 2.1:
			return
		# Después de pedir la hoja busca ver qué está haciendo Nico junto a la caja.
		# Sólo una vez, al perder de vista a Nico tras el mostrador.
		if etapa == "decision" and not _asomado and j.nico.position.z > .8 and j.ui.modo == "":
			_asomado = true
			_gente.mirar(_id, Vector3(.86, 1.05, 2.6))
			_gente.gesto(_id, "ver_detras")
		elif a.gesto == "":
			if j.nico.agachado:
				# Se queda mirando la caja cuando Nico desaparece de la ventanilla.
				if is_same(a.mira, j.nico.cam) and not _gente.ve(_gente.cabeza_global(_id), j.nico.cam.global_position):
					_gente.mirar(_id, Vector3(.86, 1.05, 2.6))
			elif not is_same(a.mira, j.nico.cam):
				_gente.mirar(_id, j.nico.cam)
		return
	if _volver_en > 0. and _reloj >= _volver_en:
		_volver_en = 0.
		_gente.mirar(_id, j.nico.cam)
	if _reloj < _mirar_en or a.gesto != "" or a.voz > .05:
		return
	_mirar_en = _reloj + a.azar.randf_range(8., 15.)
	_volver_en = _reloj + a.azar.randf_range(1.65, 2.6)
	match _visita:
		"familia":
			_gente.mirar(_id, auto_actual.to_global(Vector3(.32, 1.18, .77)))
			_gente.gesto(_id, "saludo_corto")
		"matrimonio":
			_gente.mirar(_id, auto_actual.to_global(Vector3(.39, 1.2, -.21)))
		"clio":
			_gente.mirar(_id, Vector3(7.35, 1.45, -4.85))
			_gente.gesto(_id, "sacar_lluvia" if j.clima.intensidad > .1 else "abrigarse")
		"vial":
			_gente.mirar(_id, SERGIO + Vector3.UP * 1.57)
		"ruben", "aviso":
			_gente.mirar(_id, Vector3(18., 1.5, -21.5))


## Cruza delante del vidrio. En puerta queda esperando la resolución del director.
func presionar():
	if en_puerta or estado != "espera" or not _visita in ["amenaza", "decision"]:
		return
	estado = "presiona"
	_gente.vigilar(_id, null, false)
	_gente.mirar(_id, null)
	_gente.reposo(_id, "", 0.)
	_gente.andar(_id, [Vector3(1.46, 0, -4.84), Vector3(.47, 0, -4.76), PUERTA], 1.16, 0.)
	_gente._actores[_id].area.collision_layer = 0


## Deja de seguir al jugador a través de las paredes. Espera la resolución junto a la chapa.
func rodear():
	if estado != "espera" or not en_puerta or en_lateral:
		return
	estado = "rodea"
	_gente.mirar(_id, null)
	_gente.andar(_id, RODEO, 2.15, -PI / 2.)
	_gente._actores[_id].area.collision_layer = 0


## Si se pide ayuda a mitad de camino, desanda sólo los tramos ya recorridos.
func _desde_lateral() -> Array:
	var pie: Vector3 = LATERAL if asedio.dentro else _gente.posicion(_id)
	var camino := asedio.volver()
	var distancia := INF
	var tramo := 0
	for k in range(1, RODEO.size()):
		var punto := Geometry3D.get_closest_point_to_segment(pie, RODEO[k - 1], RODEO[k])
		var d := punto.distance_squared_to(pie)
		if d < distancia:
			distancia = d
			tramo = k
	for k in range(tramo - 1, 0, -1):
		camino.append(RODEO[k])
	camino.append_array([Vector3(3.66, 0, -5.84), Vector3(3.74, 0, -7.49)])
	return camino


func despedir(desvio: bool):
	if estado not in ["espera", "rodea"]:
		return
	_doblar = desvio
	_gente.vigilar(_id, null, false)
	_gente.mirar(_id, null)
	var camino: Array
	if en_lateral or estado == "rodea":
		camino = _desde_lateral()
	else:
		camino = _camino()
		camino.reverse()
		camino.pop_front()
	camino.append(_chofer())
	# Con la planilla o sorprendido por las luces, vuelve a la chata al trote.
	_gente.andar(
		_id, camino, 3.35 if etapa == "salida" else 1.82, PI / 2, j.clima.intensidad if _id != "hombre" else 0.0
	)
	_gente._actores[_id].area.collision_layer = 0
	_gente.reposo(_id, "", 0.)
	estado = "vuelve"
	_reloj = 0


func _entrar():
	estado = "llega"
	# Los que van a El Tala llegan desde el oeste. Rubén vuelve en sentido contrario.
	var puntos := [Vector4(-52, -21.5, -PI / 2, 8), Vector4(2, -21.5, -PI / 2, 5), Vector4(10.9, -12.4, -PI, 4)]
	if _visita in ["ruben", "amenaza", "decision"]:
		puntos = [Vector4(65, -24.4, PI / 2, 9), Vector4(18, -24.4, PI / 2, 5), Vector4(11.3, -11.4, 2.84, 2.8)]
	puntos.append_array([Vector4(8, -6.52, PI / 2, 1.65), Vector4(5.6, -9, j.playa.ANG_DOS, 1.56)])
	_recorrido(puntos)


func _salir():
	estado = "sale"
	var puntos := [Vector4(5.6, -9, j.playa.ANG_DOS, 2), Vector4(7.9, -16.85, -.57, 2.3)]
	if _doblar or _visita in ["familia", "clio"]:
		puntos.append_array(
			[
				Vector4(16, -21.5, -PI / 2, 5),
				Vector4(43, -21.5, -PI / 2, 3),
				Vector4(49, -14.4, -PI, 3.5),
				Vector4(49, 28.3, -PI, 2.7)
			]
		)
		if _doblar:
			# Pasar por detrás del caballete (x 53, z 31.5), entrar al ripio.
			puntos.append_array(
				[Vector4(54.7, 33.45, -PI / 2, 2.9), Vector4(72, 33, -PI / 2, 5), Vector4(110, 33, -PI / 2, 7)]
			)
		else:
			# Elvira queda en z 60.8, la escuela está más allá de las últimas casas.
			puntos.append_array([Vector4(49, 60, -PI, 7), Vector4(49, 118, -PI, 10)])
	elif _visita == "ruben":
		puntos = [
			Vector4(5.6, -9, j.playa.ANG_DOS, 2),
			Vector4(5.9, -17, .38, 3),
			Vector4(-4, -24.4, PI / 2, 4),
			Vector4(-89, -24.4, PI / 2, 16)
		]
	else:
		puntos.append_array([Vector4(17, -21.5, -PI / 2, 5), Vector4(115, -21.5, -PI / 2, 17)])
	_recorrido(puntos)


func _recorrido(puntos: Array):
	_reloj = 0
	_curva = Curve3D.new()
	_curva.bake_interval = .08
	for paso in puntos:
		var dir: Vector3 = Vector3(-sin(paso.z), 0, -cos(paso.z)) * paso.w
		_curva.add_point(Vector3(paso.x, 0, paso.y), -dir, dir)
	_largo = _curva.get_baked_length()
	_avance = 0.
	_velocidad = 16. if estado == "llega" else 0.
	_mezcla = 0.
	auto_actual.transform = _curva.sample_baked_with_rotation(0)
	auto_actual.get_node("Faros").show()
	auto_actual.get_node("Conductor").show()
	_colision(false)
	j.sonido.acelerar_visita(_motor, _velocidad, _visita in VIALES)
	_motor.play()


func _estorba(pose: Transform3D) -> bool:
	var n: Vector3 = pose.affine_inverse() * j.nico.position
	var tam: Vector3 = auto_actual.get_node("Casco").get_child(0).shape.size
	return absf(n.x) < tam.x / 2 + .41 and absf(n.z) < tam.z / 2 + .45


func _mover(dt: float):
	# Velocidad en m/s según la distancia al surtidor. Separar el último giro
	# de la recta evita pasar la bomba a velocidad de ruta.
	var resta := _largo - _avance
	var meta: float
	if estado == "llega":
		meta = minf(sqrt(4.6 * resta), 3.05 + 13. * smoothstep(10., 46., resta))
	else:
		meta = 3.2 + 13.0 * smoothstep(9., 34., _avance)
		if _doblar or _visita in ["familia", "clio"]:
			meta = minf(meta, 5.0 + 6. * smoothstep(0., 17., absf(_avance - 57.)))
			if _doblar:
				meta = minf(meta, 4.3 + 5. * smoothstep(0., 15., absf(_avance - 106.)))
	var apuro := etapa == "salida" and estado == "sale"
	if apuro:
		meta = 4.4 + 16. * smoothstep(7., 29., _avance)
	_velocidad = minf(meta, _velocidad + dt * (5.4 if apuro else 3.2))
	var distancia := minf(_largo, _avance + dt * _velocidad)
	var pose := _curva.sample_baked_with_rotation(distancia, true)
	_mezcla -= dt
	if _mezcla <= 0:
		j.sonido.acelerar_visita(_motor, _velocidad, _visita in VIALES)
		_mezcla = .1
	if _estorba(pose):
		_velocidad = 0.
		if _bocina <= 0:
			j.sonido.play_fx("bocina", auto_actual.position)
			_bocina = 8.0
			# Al despistado que sigue en el medio se le repite cada tres bocinazos.
			_veces += 1
			if not _aviso or _veces % 3 == 0:
				j.hud.aviso(Copy.t("visita.correrse"), 3.5)
				_aviso = true
		return
	_reloj += dt
	var avance := auto_actual.position.distance_to(pose.origin)
	auto_actual.transform = pose
	_avance = distancia
	for rueda in auto_actual.get_node("Ruedas").get_children():
		rueda.rotate_x(-avance / rueda.get_child(0).scale.x)
	# A esta distancia ya superó las casas. Si se sigue mirando la ruta
	# conservar el coche hasta la niebla, sin cortarlo en plena toma.
	if apuro and distancia > 52. and not j.nico.cam.is_position_in_frustum(pose.origin + Vector3.UP):
		_limpiar()
		return
	if distancia < _largo:
		return
	if estado == "sale":
		_limpiar()
		return
	_estacionar()
	estado = "baja"
	_reloj = 0
	_gente.ubicar(_id, _chofer(), -.6)
	_gente.transicion(_id, "bajar_auto")
	_gente._actores[_id].area.collision_layer = 0


## Tres contactos sobre la hoja, separados como los golpes de nudillos.wav.
## Se resuelve después de la marcha para que la mano no atraviese el vidrio
## mientras el torso termina de girar hacia él.
func _golpear(dt: float):
	var t := _reloj - .48
	if t >= .86:
		return
	if t >= 0.0 and t - dt < 0.0:
		j.sonido.play_fx("nudillos", PUERTA + Vector3.UP * 1.5)
	var a = _gente._actores[_id]
	var peso := smoothstep(-.42, -.04, t) * (1. - smoothstep(.48, .86, t))
	var retroceso := .15 * pow(sin(PI * clampf(t, 0., .44) / .22), 2)
	var palma := Vector3(PUERTA.x + .22, 1.46, -4.115 - retroceso)
	_gente._alcanzar(a, 1, peso, a.cuerpo.to_local(palma), Vector3(.82, -1., 0.))


func _tantear(dt: float):
	var puerta: Dictionary = j.edificio.puertas.servicio
	if puerta.abierta or puerta.moviendo:
		_gente.mirar(_id, Vector3(6.6, 1.56, 2.4))
		return
	var t := _reloj - .75
	if t > 1.1:
		return
	# Mano sobre el tirador exterior, dos tirones. Del otro lado se oye antes de verlo.
	var a = _gente._actores[_id]
	var palma: Vector3 = puerta.hoja.to_global(Vector3(.16, 1.1, .086))
	if t >= 0. and t - dt < 0.:
		j.sonido.play_fx("puerta_tension", palma)
	palma.x += .047 * pow(sin(PI * clampf(t, 0., .54) / .27), 2)
	var peso := smoothstep(-.66, -.03, t) * (1. - smoothstep(.58, 1.1, t))
	_gente._alcanzar(a, 1, peso, a.cuerpo.to_local(palma), Vector3(1., -1., .1))


func _process(dt: float):
	if j.pausa:
		return
	# Nico ahora llega desde la playa y puede acercarse por ambos lados de la caja.
	if _sergio_en_caja(etapa) and not _sergio_sale:
		var hacia: Vector3 = j.nico.position - SERGIO
		var metros := Vector2(hacia.x, hacia.z).length()
		if metros > .38 and metros < 5.5:
			_gente._actores.sergio.rumbo = atan2(hacia.x, hacia.z)
	if _sergio_sale and not _gente.en_camino("sergio"):
		_gente.ocultar("sergio")
		_sergio_sale = false
	if not auto_actual:
		return
	if estado == "vuelve":
		asedio.salida()
	elif etapa == "decision" and (estado == "presiona" or en_puerta):
		asedio.avisar_cobertura()
	_bocina -= dt
	if _delfin:
		# Aunque Nico haya llegado mucho después del portazo, al acercarse por
		# primera vez se oye la medalla antes de que pueda preguntar por ella.
		if not _oyo_delfin and estado == "espera" and j.nico.position.distance_squared_to(_destino()) < 5.76:
			_oyo_delfin = true
			if absf(_impulso) < .4 and absf(_delfin.rotation.x) < .08:
				_impulso = 2.65
		# Péndulo de 17,5 cm. El golpe de la puerta vuelve a excitarlo.
		var antes := _delfin.rotation.x
		var tiron := .12 if estado == "llega" and _largo - _avance < 5 else 0.
		var n := maxi(1, ceili(dt * 60.))
		var paso := dt / n
		var angulo := antes
		for i in n:
			_impulso += (-56. * angulo - 1.65 * _impulso + tiron * 56.) * paso
			angulo += _impulso * paso
		_delfin.rotation.x = angulo
		if antes < .215 and _delfin.rotation.x >= .215:
			j.sonido.golpe("vidrio", _delfin.global_position, clampf(_impulso * 1.45, .65, 2.3))
	if _visita == "familia":
		# El de atrás se da vuelta al ver que el padre le hace señas.
		var nene: Node3D = auto_actual.get_node("Pasajeros/Nene")
		var saludo: bool = estado == "espera" and _gente._actores[_id].gesto == "saludo_corto"
		nene.rotation.y = lerp_angle(nene.rotation.y, 1.6 if saludo else 0., 1. - exp(-dt * 3.))
		if estado == "espera" and _reloj < 1.25 and (_reloj + dt >= 1.25 or _gente._actores[_id].habla):
			_gente.mirar(_id, j.nico.cam)
	if _chapa and _visita in ["vial", "cartel"]:
		auto_actual.get_node("Balizas").visible = fmod(_reloj, 1.3) < .46
	if estado in ["llega", "sale"]:
		_mover(dt)
		return
	if auto_actual.get_node("Casco").collision_layer == 0 and not _estorba(auto_actual.transform):
		_colision(true)
	_reloj += dt
	match estado:
		"baja", "sube":
			var sube := estado == "sube"
			var dur := .9 if sube else 1.1
			auto_actual.get_node("Puerta").rotation.y = -.76 * sin(PI * minf(1., _reloj / dur))
			if _reloj < dur:
				return
			j.sonido.play_fx("portazo", _chofer() + Vector3.UP)
			if _delfin:
				_impulso = 3.8
			if sube:
				_gente.ocultar(_id)
				_salir()
			else:
				estado = "al_vidrio" if _visita == "amenaza" else "camina"
				_reloj = 0
				var apuro: float = j.clima.intensidad if _id != "hombre" else 0.
				var paso: float = {"ruben": 2.25, "clio": 1.88, "matrimonio": 1.28, "amenaza": 1.4}.get(_visita, 1.52)
				_gente.andar(_id, _camino(true), paso, -.65 if _visita in A_CARGAR else 0.0, apuro)
				_gente._actores[_id].area.collision_layer = 0
		"espera":
			if en_lateral:
				if asedio.estado in ["", "chapa"]:
					_tantear(dt)
				else:
					asedio.animar()
			elif en_puerta:
				_golpear(dt)
			else:
				_espera_viva()
		"rodea":
			if not _gente.en_camino(_id):
				en_lateral = true
				estado = "espera"
				_reloj = 0.
				_gente.mirar(_id, Vector3(8.7, 1.13, 2.54))
				_gente.reposo(_id, "escuchar")
		"presiona":
			if not _gente.en_camino(_id):
				en_puerta = true
				estado = "espera"
				_gente.mirar(_id, j.nico.cam)
				_reloj = 0.
		"al_vidrio":
			if not _gente.en_camino(_id):
				estado = "al_costado"
				_gente.mirar(_id, j.nico.cam)
		"al_costado", "golpea_vidrio":
			_en_el_pano(dt)
		"camina":
			if not _gente.en_camino(_id):
				_gente._actores[_id].area.collision_layer = 2
				_esperar(_visita != "amenaza")
		"vuelve":
			if not _gente.en_camino(_id):
				_gente.transicion(_id, "subir_auto")
				estado = "sube"
				_reloj = 0
