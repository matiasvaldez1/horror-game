extends Node3D
## El acecho real: el auto gris y la utilería de Julián. Todo lo suyo deja un rastro que otro puede
## confirmar, lo ve cualquier cámara y queda en la partida (datos.acecho).
##
## No decide cuándo: cada cosa la pide el día en su paso.
##   auto()                 el sedán gris, sin patente (está oculto en el árbol desde la carga)
##   banquina(valor)        el auto enfrente, del otro lado de la ruta, con la brasa de un cigarrillo; si Nico
##                          cruza, arranca sin luces y deja las huellas y la colilla
##   guinada()              las ópticas se encienden dos veces (material emisivo: no suma una luz)
##   preparar_flash(punto)  lo que el destello va a alumbrar se prepara antes, de a poco y sin que se vea
##   flash(punto)           un destello de cámara de 0,1 s
##   dejar(id, camino)      pone el rastro en el mundo y lo anota; rastro(id) dice si está
##   retirar(id)            Nico se lo llevó o lo arrancó: deja de estar en el mundo
##   lugar(id)              dónde está el rastro, para que el día sepa si Nico lo mira
##   reponer(datos)         el mundo como dicen los datos
## Las zonas de [E] y los textos son de cada día: acá sólo hay cosas puestas.
const Autos = preload("res://desvio_auto.gd")
const Linterna = preload("res://linterna.gd")
const Copy = preload("res://copy.gd")
## [tramo, rastro]. «objeto»: algo que queda en el mundo. «llamada», «perro», «tercero» y «cinta»: lo que
## queda es de otro sistema (el historial del fijo, el perro, lo que cuenta doña Irma, la Cámara 2).
const EVENTOS := {
	"fijo_corta": ["mar_fijo", "llamada"],
	"pasos_atras": ["mie_perro", "perro"],
	"auto_enfrente": ["mie_noche", "objeto"],
	"flash": ["mie_noche", "objeto"],
	"pregunto": ["jue_turno", "tercero"],
	"pilar": ["jue_corte", "objeto"],
	"pisadas_sendero": ["jue_mochila", "objeto"],
	"sobre_fotos": ["vie_fotos", "objeto"],
	"cubiertas": ["vie_fotos", "cinta"],
	"volante": ["vie_fotos", "objeto"],
	"generador_roto": ["sab_apagon", "objeto"],
}
## La banquina de enfrente. La cámara del playón no la toma: queda a unos 96° del eje del lente.
const ENFRENTE := Vector3(-9.0, 0, -26.78)
## El auto mira al oeste, hacia Achiras: por ahí se va.
const RUMBO := PI / 2
const MANO_OESTE := -24.8
## A cuántos metros de Nico arranca, a cuántos de recorrido prende las luces y a cuántos ya no está. El
## guion las prende a doscientos metros; la vista de Nico llega a 135, así que las prende mientras todavía
## se ven.
const HUYE := 25.0
const LUCES_A := 105.0
const SE_FUE_A := 150.0
## Cada cuánto se pregunta si Nico lo está mirando (un rayo), mientras está parado.
const RONDA := .25
## La guiñada: prendido, apagado, prendido (segundos).
const GUINO := [.18, .22, .18]
const FLASH := .1
## El destello es una luz nueva sobre lo que tiene alrededor, y la primera vez que una luz toca un
## material el motor compila su programa (medido: un cuadro de 119 ms). Por eso se prepara antes: la misma
## luz, con una energía que no se ve, abre su alcance de a poco en PREPARA cuadros.
const FLASH_ENERGIA := 9.0
const FLASH_ALCANCE := 16.0
const PREPARA := 14
## Dónde va cada rastro que es una cosa.
const BANDEJA := Vector3(1.48, .972, -3.8)
const COLUMNA := Vector3(3.0, 1.56, -10.735)
const COLILLA := Vector3(-.7, .012, 1.18)
## El sendero, de la tranquerita para adentro: por donde quedan las pisadas si el día no dice otra cosa.
const SENDERO := [Vector3(6, 0, 10.6), Vector3(2, 0, 18), Vector3(-8, 0, 26)]
const PISADAS := 40
const ZANCADA := .7
## El auto arrancó de la banquina, y la segunda guiñada terminó: el día los usa para lo que viene después
## (la música sube después de que pasa algo, nunca antes: docs/diseno/MUSICA-4.0.md la pide desde el día).
signal auto_se_fue
signal guino
var j
## "" | "banquina" | "se_va"
var estado := ""
## Segundos que Nico lo tuvo en cuadro mientras estaba parado enfrente.
var mirado := 0.0
var _auto: Node3D
var _brasa: MeshInstance3D
## La brasa de la colilla que tira al irse: se ve recién cuando arranca y se apaga con la hora.
var _brasa_colilla: MeshInstance3D
var _motor: AudioStreamPlayer3D
var _recorrido := 0.0
var _velocidad := 0.0
var _t := 0.0
var _ronda := 0.0
var _guino := -1.0
var _luz: OmniLight3D
var _flash_t := 0.0
## Cuadros que le faltan a la preparación del destello (-1: no se está preparando).
var _prepara := -1
var _cosas := {}
var _pisadas: MultiMeshInstance3D
var _pisadas_puntos: Array[Vector3] = []


func montar(juego):
	j = juego
	var g = j.g
	_auto = Autos.armar(g, "noche", j.playa._cristal())
	_auto.name = "AutoGris"
	add_child(_auto)
	# Las ópticas de este auto son sólo material que brilla: sin el foco, prenderlas no suma una luz a la
	# escena (en el apagón sería una combinación de luces nueva).
	for foco in _auto.get_node("Faros").find_children("*", "SpotLight3D", true, false):
		_auto.get_node("Faros").remove_child(foco)
		foco.free()
	_brasa = g.box(_auto, Vector3(-.36, 1.2, -.36), Vector3(.032, .032, .032), "#ff6a1e", false, 6.0)
	_brasa.hide()
	_guardar_auto()
	_luz = g.light(self, Vector3.ZERO, "#f3f6ff", FLASH_ENERGIA, FLASH_ALCANCE)
	_luz.name = "Flash"
	_luz.shadow_enabled = false
	_luz.hide()
	_armar_banquina(g)
	_armar_sobre(g)
	_armar_volante(g)
	_armar_pisadas(g)


func _cosa(id: String, donde: Vector3, yaw := 0.0) -> Node3D:
	var n := Node3D.new()
	n.name = id.capitalize()
	n.position = donde
	n.rotation.y = yaw
	n.hide()
	add_child(n)
	_cosas[id] = n
	return n


func _sin_sombra(n: Node3D):
	for m: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Lo que queda donde estuvo el auto: las huellas de las cuatro cubiertas en el ripio y una colilla del
## lado del que maneja.
func _armar_banquina(g):
	var n := _cosa("auto_enfrente", ENFRENTE, RUMBO)
	for x in [-.78, .78]:
		g.box(n, Vector3(x, .007, 0), Vector3(.19, .006, 4.5), "#2c2722")
		for z in [-1.9, -.4, 1.2]:
			g.box(n, Vector3(x, .009, z), Vector3(.21, .006, .09), "#211d1a")
	g.fundir(n)
	g.cyl(n, COLILLA, .0045, .03, "#e6dfce", 6).rotation.z = PI / 2
	g.cyl(n, COLILLA + Vector3(.021, 0, 0), .0047, .012, "#c98f4b", 6).rotation.z = PI / 2
	_brasa_colilla = g.box(n, COLILLA + Vector3(.03, .008, 0), Vector3.ONE * .02, "#ff6a1e", false, 2.0)
	_brasa_colilla.hide()
	_sin_sombra(n)


## El sobre del laboratorio, del lado de adentro de la bandeja de la ventanilla.
func _armar_sobre(g):
	var n := _cosa("sobre_fotos", BANDEJA, .22)
	g.box(n, Vector3.ZERO, Vector3(.29, .012, .18), "#f2c014")
	g.box(n, Vector3(-.02, .008, 0), Vector3(.17, .004, .075), "#f7f0dc")
	g.box(n, Vector3(.12, .007, 0), Vector3(.026, .002, .178), "#c8321e")
	g.label(n, Copy.t("viernes.sobre_tapa"), Vector3(-.02, .014, 0), .142, "#26324c").rotation.x = -PI / 2
	_sin_sombra(n)


## El volante, pegado con cinta en la columna del surtidor 2: una fotocopia. Acá va la hoja; lo que dice
## se lee con el papel del día.
func _armar_volante(g):
	var n := _cosa("volante", COLUMNA)
	g.box(n, Vector3.ZERO, Vector3(.21, .297, .002), "#dedbd0")
	g.box(n, Vector3(0, .118, .0015), Vector3(.17, .03, .001), "#2b2b2c")
	g.box(n, Vector3(0, .012, .0015), Vector3(.13, .15, .001), "#77756f")
	g.box(n, Vector3(0, .02, .002), Vector3(.07, .1, .001), "#4a4845")
	for i in 3:
		g.box(n, Vector3(0, -.085 - .018 * i, .0015), Vector3(.16 - .03 * i, .006, .001), "#3c3c3d")
	g.box(n, Vector3(0, -.137, .0015), Vector3(.15, .012, .001), "#2b2b2c")
	for x in [-.085, .085]:
		g.box(n, Vector3(x, .14, .0025), Vector3(.05, .02, .001), "#d4cdaa").rotation.z = .5 * signf(x)
	_sin_sombra(n)


## Pisadas de zapatilla en el barro del sendero: una sola malla repetida.
func _armar_pisadas(g):
	var suela: ArrayMesh = g.suela(Vector2(.11, .29))
	var barro: StandardMaterial3D = g.material("#272019")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = suela
	mm.instance_count = PISADAS
	mm.visible_instance_count = 0
	_pisadas = MultiMeshInstance3D.new()
	_pisadas.name = "PisadasSendero"
	_pisadas.multimesh = mm
	_pisadas.material_override = barro
	_pisadas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pisadas.hide()
	add_child(_pisadas)
	_cosas["pisadas_sendero"] = _pisadas
	g.precalentar(barro, suela)


## Alguna pisada del sendero está adentro de la luz que lleva Nico (la linterna o el celular).
func pisada_alumbrada() -> bool:
	var haz: Array = j.linterna.haz()
	if haz.is_empty() or not _pisadas.visible:
		return false
	for pie in _pisadas_puntos:
		# Bien adentro del haz: en el borde la suela no se distingue.
		if pie.distance_to(haz[0]) < 4.5 and Linterna.en_haz(haz[0], haz[1], haz[2], haz[3] * .7, pie, j.nico):
			return true
	return false


func _poner_pisadas(camino: Array):
	var mm := _pisadas.multimesh
	_pisadas_puntos.clear()
	var n := 0
	var resto := ZANCADA * .5
	for i in range(1, camino.size()):
		var desde: Vector3 = camino[i - 1]
		var hasta: Vector3 = camino[i]
		var tramo := hasta - desde
		var largo := tramo.length()
		if largo < .01:
			continue
		var rumbo := tramo / largo
		var giro := Basis(Vector3.UP, atan2(rumbo.x, rumbo.z))
		var costado := Vector3(rumbo.z, 0, -rumbo.x)
		var d := resto
		while d < largo and n < PISADAS:
			var lado := -1.0 if n % 2 == 0 else 1.0
			var pie := desde + rumbo * d + costado * .1 * lado + Vector3.UP * .012
			mm.set_instance_transform(n, Transform3D(giro, pie))
			_pisadas_puntos.append(pie)
			n += 1
			d += ZANCADA
		resto = d - largo
	mm.visible_instance_count = n


# --- El auto ---------------------------------------------------------------


func auto() -> Node3D:
	return _auto


func _guardar_auto():
	estado = ""
	_auto.hide()
	_auto.get_node("Casco").collision_layer = 0
	_auto.get_node("Faros").hide()
	_auto.get_node("Conductor").hide()
	_brasa.hide()
	if _motor:
		_motor.stop()


## El auto enfrente, con alguien adentro y las luces apagadas. Con false se lo saca sin más (el cierre
## del día); que se vaya andando pasa solo, cuando Nico cruza.
func banquina(valor: bool):
	if not valor:
		_guardar_auto()
		_anotar_auto("")
		return
	if estado != "":
		return
	estado = "banquina"
	mirado = 0.0
	_ronda = 0.0
	_auto.position = ENFRENTE
	_auto.rotation = Vector3(0, RUMBO, 0)
	_auto.show()
	_auto.get_node("Casco").collision_layer = 1
	_auto.get_node("Conductor").show()
	_auto.get_node("Faros").hide()
	_anotar_auto("banquina")


func _arrancar():
	estado = "se_va"
	_recorrido = 0.0
	_velocidad = 0.0
	_brasa.hide()
	_auto.get_node("Casco").collision_layer = 0
	if not _motor:
		_motor = j.sonido.motor_visita(_auto, false)
	j.sonido.acelerar_visita(_motor, 0.0, false)
	_motor.play()
	_anotar_auto("")
	# Lo que queda donde estuvo.
	dejar("auto_enfrente")
	brasa(true)
	auto_se_fue.emit()


## La brasa de la colilla en el piso.
func brasa(valor: bool):
	_brasa_colilla.visible = valor


func _seguir_auto(dt: float):
	var nico: Vector3 = j.nico.global_position
	if estado == "banquina":
		# Alguien fuma adentro: la brasa se aviva cada tanto.
		_brasa.visible = fmod(_t, 4.3) < 1.4
		_ronda -= dt
		if _ronda <= 0.0:
			_ronda = RONDA
			if j.inquietud.a_la_vista(_auto.position + Vector3.UP, 120.0, 2.5):
				mirado += RONDA
		if nico.distance_to(_auto.position) < HUYE:
			_arrancar()
		return
	# Se va despacio y sin una luz; las prende cuando ya está lejos.
	_velocidad = minf(17.0, _velocidad + dt * 3.0)
	var avance := _velocidad * dt
	_recorrido += avance
	_auto.position.x -= avance
	_auto.position.z = lerpf(ENFRENTE.z, MANO_OESTE, smoothstep(2.0, 34.0, _recorrido))
	for rueda in _auto.get_node("Ruedas").get_children():
		rueda.rotate_x(-avance / rueda.get_child(0).scale.x)
	j.sonido.acelerar_visita(_motor, _velocidad, false)
	j.sonido._traffic_wait = maxf(j.sonido._traffic_wait, 20.0)
	if _recorrido > LUCES_A:
		_auto.get_node("Faros").show()
	if _recorrido > SE_FUE_A:
		_guardar_auto()


func _anotar_auto(valor: String):
	var datos := _datos()
	if valor == "":
		datos.erase("acecho_auto")
	else:
		datos["acecho_auto"] = valor


## Sábado: del otro lado de la ruta, las ópticas se encienden dos veces y queda a oscuras. Es material
## emisivo: no hay ningún foco.
func guinada():
	if not _auto.visible:
		_auto.position = ENFRENTE
		_auto.rotation = Vector3(0, RUMBO, 0)
		_auto.show()
	_guino = 0.0
	_auto.get_node("Faros").show()


func _seguir_guino(dt: float):
	_guino += dt
	var prendido := _guino < GUINO[0] or (_guino >= GUINO[0] + GUINO[1] and _guino < GUINO[0] + GUINO[1] + GUINO[2])
	_auto.get_node("Faros").visible = prendido
	if _guino >= GUINO[0] + GUINO[1] + GUINO[2]:
		_guino = -1.0
		guino.emit()


## Un destello de cámara en ese punto: una luz que ya estaba en el árbol, prendida una décima de segundo.
## Es la foto 3 del sobre del viernes.
func flash(punto: Vector3):
	_prepara = -1
	_luz.global_position = punto
	_luz.light_energy = FLASH_ENERGIA
	_luz.omni_range = FLASH_ALCANCE
	_luz.show()
	_flash_t = FLASH
	dejar("flash")


## Antes del destello (al entrar al paso, con Nico lejos): la luz en ese punto, sin que se note, abriendo
## el alcance cuadro a cuadro. Así el destello no compila nada cuando pasa.
func preparar_flash(punto: Vector3):
	if _flash_t > 0.0:
		return
	_luz.global_position = punto
	_luz.light_energy = .002
	_luz.omni_range = .5
	_luz.show()
	_prepara = PREPARA


func _seguir_prepara():
	_prepara -= 1
	if _prepara < 0:
		_luz.hide()
		_luz.light_energy = FLASH_ENERGIA
		_luz.omni_range = FLASH_ALCANCE
		return
	_luz.omni_range = lerpf(FLASH_ALCANCE, .5, float(_prepara) / PREPARA)


# --- Los rastros -------------------------------------------------------------


func _datos() -> Dictionary:
	return j.desvio.datos if j.desvio else {}


func _anotados() -> Dictionary:
	var datos := _datos()
	if not datos.has("acecho"):
		datos["acecho"] = {}
	return datos["acecho"]


## Pone el rastro en el mundo y lo anota en la partida y en el registro de sustos. «camino» sólo vale para
## las pisadas del sendero (puntos del piso); sin él van por el sendero, de la tranquerita para adentro.
func dejar(id: String, camino: Array = []):
	if not EVENTOS.has(id):
		push_error("Acecho: no hay rastro " + id)
		return
	_anotados()[id] = 1
	if id == "pisadas_sendero" and not camino.is_empty():
		_datos()["acecho_camino"] = camino
	_mostrar(id)
	if not (j.desvio and j.desvio.activo):
		return
	# El registro anota una sola vez (y guarda); si ya estaba, se guarda acá lo que cambió del mundo.
	if j.sustos and not j.sustos.hecho(id):
		j.sustos.anotar(id, "real")
	else:
		j.desvio.guardar()


## Nico se lo llevó o lo arrancó (el sobre, el volante): queda anotado que pasó, pero ya no está ahí.
func retirar(id: String):
	var hechos := _anotados()
	if not hechos.has(id):
		return
	hechos[id] = 2
	_mostrar(id)
	if j.desvio and j.desvio.activo:
		j.desvio.guardar()


## El rastro existe en el mundo en este momento.
func rastro(id: String) -> bool:
	if int(_anotados().get(id, 0)) != 1:
		return false
	return not _cosas.has(id) or _cosas[id].visible


## Dónde está el rastro (para saber si Nico lo mira). Vector3.INF si no es una cosa puesta en el mundo.
func lugar(id: String) -> Vector3:
	match id:
		"auto_enfrente":
			return _cosas[id].to_global(COLILLA)
		"pisadas_sendero":
			var camino: Array = _datos().get("acecho_camino", SENDERO)
			return camino[0]
	return _cosas[id].global_position if _cosas.has(id) else Vector3.INF


func _mostrar(id: String):
	if not _cosas.has(id):
		return
	var esta := int(_anotados().get(id, 0)) == 1
	if id == "pisadas_sendero" and esta:
		_poner_pisadas(_datos().get("acecho_camino", SENDERO))
	_cosas[id].visible = esta


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel.
func reponer(datos: Dictionary):
	for id in _cosas:
		_mostrar(id)
	_luz.hide()
	_flash_t = 0.0
	_prepara = -1
	_guino = -1.0
	brasa(false)
	_guardar_auto()
	if datos.get("acecho_auto", "") == "banquina":
		banquina(true)


func avanzar(dt: float):
	if estado == "" and _guino < 0.0 and _flash_t <= 0.0 and _prepara < 0:
		return
	if j.pausa:
		return
	_t += dt
	if _prepara >= 0:
		_seguir_prepara()
	if _flash_t > 0.0:
		_flash_t -= dt
		if _flash_t <= 0.0:
			_luz.hide()
	if _guino >= 0.0:
		_seguir_guino(dt)
	if estado != "":
		_seguir_auto(dt)


## El prompt de [E] de una zona suya. No tiene: las zonas son del día.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción.
func accion(_id: String) -> bool:
	return false
