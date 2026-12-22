extends Node3D
## Lo de Nico: el auto con su baúl y la pala, la mochila bordó en el armario del depósito y el celular de ella.
## Todo existe desde la carga (nada se arma en pleno juego) y su estado sale de los datos de la partida:
## reponer(datos) deja el mundo como dicen y cada función que cambia algo lo anota ahí.
##   nico_mochila          "armario" | "hombro"
##   nico_mochila_abierta  bool
##   nico_revelado         bool: la billetera y el llavero ya salieron de la mochila (sábado)
##   celular_cami_donde    "mochila" | "encima" | "tajamar"
##   nico_baul             "cerrado" | "entreabierto" | "abierto"
##   pala                  "baul" | "encima" | "usada"
##   auto_nico             "sano" | "tajeado"
## El día escucha las señales; lo que no atiende nadie tiene una respuesta mínima acá.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
## El auto queda al costado del depósito, de trompa al fondo: para llegar a la puerta del conductor viniendo
## del frente se pasa por al lado del baúl, y la Cámara 2 del monitor lo tiene abajo.
const AUTO := Vector3(11.3, 0, 3.45)
const AUTO_GIRO := PI
## La alarma del celular de ella: suena esta cantidad de veces, una por minuto, y calla.
const ALARMA_VECES := 4
const ALARMA_CADA := 60.0
const ALARMA_DURA := 4.2
## Cuánto baja el auto con las cuatro cubiertas tajeadas.
const BAJA := .05
## Giro de la tapa del baúl en cada estado.
const TAPA := {"cerrado": 0.0, "entreabierto": -.15, "abierto": -1.2}
## Sonó la alarma (1 a ALARMA_VECES) y se calló (la cortaron o ya sonó la última).
signal alarma_sono(vez: int)
signal alarma_callo
## Nico tocó la mochila cerrada, agarró el celular de ella, agarró la pala o la dejó en el baúl.
signal mochila_tocada
signal celular_agarrado
signal pala_agarrada
signal pala_guardada
## Nico usó el baúl (estado nuevo) o la puerta del auto con la lista de cierre completa.
signal baul_usado(estado: String)
signal subio
var j
var g
var mochila: Node3D
var celular: RigidBody3D
var pala_cuerpo: RigidBody3D
var _auto: Node3D
var _tapa: Node3D
var _tapa_mochila: Node3D
var _adentro: Node3D
var _fondo_mochila: Node3D
var _pantalla: Label3D
var _tierra: Node3D
var _tajos: Array[Node3D] = []
## Las cuatro ruedas fundidas en una malla por material (el auto está estacionado: no giran).
var _ruedas: Array[MeshInstance3D] = []
var _area_mochila: Area3D
var _area_baul: Area3D
var _area_auto: Area3D
var _radio := .313
## Lo que rige fuera de la campaña (explorar la estación, pruebas sueltas).
var _propios := {}
var _sonando := false
var _veces := 0
var _falta := 0.0
var _voz: AudioStreamPlayer3D
var _giro_tapa: Tween


func montar(juego):
	j = juego
	g = j.g
	_armar_auto()
	_armar_mochila()
	_armar_celular()
	_armar_pala()
	reponer({})


# --- Armado ---------------------------------------------------------------


func _armar_auto():
	# Lejos de la estación (en el pueblo) el auto no se dibuja ni tiene cuerpo.
	var sector: Node3D = j.cercania.sector("auto_nico", Rect2(AUTO.x - 2.0, AUTO.z - 3.0, 4.0, 6.0), 45.0)
	_auto = Autos.armar(g, "nico")
	_auto.name = "AutoNico"
	sector.add_child(_auto)
	_auto.position = AUTO
	_auto.rotation.y = AUTO_GIRO
	var datos: Array = Autos.DATOS.nico
	var ancho: float = datos[2]
	var largo: float = datos[3]
	var cola: float = datos[5]
	var piso := .93
	# Lo que se ve con la tapa levantada: el hueco oscuro del baúl.
	g.box(
		_auto,
		Vector3(0, piso + .004, (cola + largo) * .5 + .02),
		Vector3(ancho * 2 - .16, .008, largo - cola - .08),
		"#17181a"
	)
	_tapa = Node3D.new()
	_tapa.name = "TapaBaul"
	_auto.add_child(_tapa)
	_tapa.position = Vector3(0, piso + .006, cola + .02)
	var fondo: float = largo - cola - .02
	g.box(_tapa, Vector3(0, .012, fondo * .5), Vector3(ancho * 2 - .1, .024, fondo), datos[1])
	g.box(_tapa, Vector3(0, -.016, fondo - .01), Vector3(ancho * 2 - .1, .056, .02), datos[1])
	g.box(_tapa, Vector3(0, -.01, fondo + .002), Vector3(.1, .03, .012), "#a5a699")
	g.fundir(_tapa)
	_area_baul = g.action(
		_auto, Vector3(0, piso + .05, largo + .05), Vector3(1.5, .6, .5), "baul", Copy.t("cosas.baul.abrir")
	)
	_area_auto = g.action(
		_auto, Vector3(-ancho - .22, 1.0, -.48), Vector3(.5, 1.2, 1.15), "auto_nico", Copy.t("cosas.auto.subir")
	)
	# El tajo de cada cubierta, oculto hasta el viernes.
	for rueda in _auto.get_node("Ruedas").get_children():
		var lado: float = signf(rueda.position.x)
		var tajo := Node3D.new()
		rueda.add_child(tajo)
		var corte: MeshInstance3D = g.box(tajo, Vector3(lado * .109, -.07, .1), Vector3(.006, .15, .016), "#54575c")
		corte.rotation.x = .7
		corte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tajo.hide()
		_tajos.append(tajo)
		_radio = rueda.position.y + .009
	_abaratar_auto()
	# Desde la ruta el auto queda detrás del edificio: a más de 40 m no se dibuja. Las chapas patente se
	# leen de cerca.
	for n in _auto.find_children("*", "GeometryInstance3D", true, false):
		n.visibility_range_end = 18.0 if n is Label3D else 40.0


## El modelo trae cada rueda en cuatro piezas y cada vidrio suelto: veintidós llamadas de dibujo para un
## auto que no se mueve. Quedan una malla por material para las ruedas y una para los vidrios.
func _abaratar_auto():
	var al_auto: Transform3D = _auto.global_transform.affine_inverse()
	var por_material := {}
	for rueda in _auto.get_node("Ruedas").get_children():
		for n in rueda.get_children():
			if n is MeshInstance3D:
				if not por_material.has(n.material_override):
					por_material[n.material_override] = []
				por_material[n.material_override].append(n)
	for material in por_material:
		_ruedas.append(_juntar(por_material[material], material, al_auto, true))
	var vidrios: Array = []
	for n in _auto.get_node("Chapa").get_children() + _auto.get_node("Puerta").get_children():
		if (
			n is MeshInstance3D
			and n.mesh is ArrayMesh
			and n.material_override
			and not g._propios.has(n.material_override)
		):
			if (
				n.material_override is StandardMaterial3D
				and n.material_override.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
			):
				vidrios.append(n)
	if vidrios.size() > 1:
		_juntar(vidrios, vidrios[0].material_override, al_auto, false)


## Junta varias mallas del auto en una sola, en las coordenadas del auto, y saca las sueltas.
func _juntar(piezas: Array, material: Material, al_auto: Transform3D, sombra: bool) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in piezas:
		st.append_from(n.mesh, 0, al_auto * n.global_transform)
		n.get_parent().remove_child(n)
		n.queue_free()
	var junta := MeshInstance3D.new()
	junta.mesh = st.commit()
	junta.material_override = material
	junta.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	_auto.add_child(junta)
	return junta


## La mochila bordó, parada en el piso del tercer armario. Adentro, a la vista cuando se abre el cierre,
## el pañuelo doblado; más abajo, la billetera y el llavero con el delfín, que no se ven hasta el sábado.
func _armar_mochila():
	var boca: Vector3 = j.local.armarios[2].boca
	mochila = Node3D.new()
	mochila.name = "Mochila"
	add_child(mochila)
	mochila.position = Vector3(boca.x - .05, boca.y + .022, boca.z)
	var bordo := "#6e1f2b"
	var cuerpo := Node3D.new()
	mochila.add_child(cuerpo)
	g.box(cuerpo, Vector3(0, .2, 0), Vector3(.17, .4, .3), bordo)
	g.box(cuerpo, Vector3(-.095, .13, 0), Vector3(.03, .2, .22), "#5a1822")
	g.box(cuerpo, Vector3(-.112, .21, 0), Vector3(.006, .012, .2), "#8d8b82")
	for lado in [-1, 1]:
		g.box(cuerpo, Vector3(.09, .22, lado * .09), Vector3(.012, .34, .04), "#3b1218")
	g.box(cuerpo, Vector3(.02, .425, 0), Vector3(.02, .05, .09), "#3b1218")
	g.fundir(cuerpo)
	_tapa_mochila = Node3D.new()
	mochila.add_child(_tapa_mochila)
	_tapa_mochila.position = Vector3(.085, .4, 0)
	g.box(_tapa_mochila, Vector3(-.085, .012, 0), Vector3(.172, .024, .302), bordo)
	g.box(_tapa_mochila, Vector3(-.172, -.02, 0), Vector3(.012, .06, .302), bordo)
	g.fundir(_tapa_mochila)
	_adentro = Node3D.new()
	mochila.add_child(_adentro)
	g.box(_adentro, Vector3(0, .385, 0), Vector3(.15, .01, .28), "#1c0d10")
	g.box(_adentro, Vector3(-.01, .396, 0), Vector3(.12, .014, .2), "#d9d2bd")
	g.box(_adentro, Vector3(-.01, .404, .03), Vector3(.12, .002, .03), "#3d6a8a")
	g.fundir(_adentro)
	_fondo_mochila = Node3D.new()
	mochila.add_child(_fondo_mochila)
	# La billetera de ella y el llavero: tres llaves y un delfín de goma azul.
	g.box(_fondo_mochila, Vector3(-.2, -.01, -.06), Vector3(.1, .018, .08), "#5a3a26")
	g.box(_fondo_mochila, Vector3(-.2, .0, -.06), Vector3(.1, .002, .004), "#c9b35a")
	g.box(_fondo_mochila, Vector3(-.22, -.014, .08), Vector3(.03, .006, .03), "#a5a699")
	for k in 3:
		g.box(_fondo_mochila, Vector3(-.2 + k * .012, -.015, .11 + k * .004), Vector3(.008, .004, .05), "#b9b6a8").rotation.y = (
			.3 * (k - 1)
		)
	g.box(_fondo_mochila, Vector3(-.26, -.01, .09), Vector3(.05, .014, .022), "#2a78c2").rotation.y = .5
	g.box(_fondo_mochila, Vector3(-.285, -.008, .078), Vector3(.02, .014, .018), "#2a78c2").rotation.y = -.4
	g.fundir(_fondo_mochila)
	for n in mochila.find_children("*", "GeometryInstance3D", true, false):
		n.layers = 1 << (j.CAPA_DEPOSITO - 1)
	_area_mochila = g.action(
		mochila, Vector3(-.16, .22, 0), Vector3(.16, .5, .36), "mochila", Copy.t("cosas.mochila.accion")
	)


## El celular de ella: rojo, con tapa, un colgante de mostacillas y la calcomanía de una huella. No prende.
func _armar_celular():
	celular = j.objetos.nuevo(
		"celular_cami",
		Copy.t("cosas.celular_cami.nombre"),
		mochila.global_position + Vector3(-.01, .42, 0),
		"piedra",
		Vector3(.046, .022, .09),
		"#b3202a",
		.09,
		"plastico",
		false,
		true
	)
	g.box(celular, Vector3(0, 0, -.046), Vector3(.04, .018, .006), "#3a0d12")
	g.box(celular, Vector3(0, .0115, .012), Vector3(.026, .002, .02), "#1d2a22")
	g.box(celular, Vector3(.012, .0115, -.028), Vector3(.012, .002, .012), "#e9e4d4")
	for k in 5:
		g.box(
			celular,
			Vector3(-.02 - k * .007, -.004, .05 + k * .004),
			Vector3(.006, .006, .006),
			["#f0c23a", "#2a8a5a", "#e8e4d8", "#c23a6a", "#3a6ac2"][k]
		)
	g.fundir(celular)
	_pantalla = g.label(celular, Copy.t("cosas.celular_cami.pantalla"), Vector3(0, .0128, .012), .022, "#b9f2c4")
	_pantalla.rotation.x = -PI / 2
	_pantalla.shaded = false
	_pantalla.hide()


## La pala del baúl: mango de madera y la hoja con barro seco. Con tierra fresca cuando vuelve del claro.
func _armar_pala():
	pala_cuerpo = j.objetos.nuevo(
		"pala",
		Copy.t("cosas.pala.nombre"),
		AUTO,
		"piedra",
		Vector3(1.15, .036, .036),
		"#8a6a44",
		1.6,
		"madera",
		false,
		true
	)
	g.box(pala_cuerpo, Vector3(.6, 0, 0), Vector3(.1, .04, .11), "#6a4f33")
	g.box(pala_cuerpo, Vector3(-.67, -.008, 0), Vector3(.26, .014, .2), "#5e6266")
	g.box(pala_cuerpo, Vector3(-.56, 0, 0), Vector3(.08, .03, .05), "#4a4e52")
	g.box(pala_cuerpo, Vector3(-.72, .001, .03), Vector3(.14, .008, .11), "#8a7556")
	g.box(pala_cuerpo, Vector3(-.64, .001, -.06), Vector3(.08, .008, .05), "#7d6a4d")
	g.fundir(pala_cuerpo)
	_tierra = Node3D.new()
	pala_cuerpo.add_child(_tierra)
	g.box(_tierra, Vector3(-.7, .008, -.02), Vector3(.18, .012, .15), "#2e2219")
	g.box(_tierra, Vector3(-.62, .01, .05), Vector3(.07, .012, .06), "#3a2b1f")
	g.fundir(_tierra)
	_tierra.hide()
	j.tareas._herramienta(pala_cuerpo)
	# Si se pierde donde la mira no llega, vuelve al baúl y no adentro del auto.
	j.objetos._inicio[pala_cuerpo] = _lugar_pala()


# --- Estado ---------------------------------------------------------------


func _datos() -> Dictionary:
	return j.desvio.datos if j.desvio.activo else _propios


func _anotar(clave: String, valor):
	_datos()[clave] = valor
	_aplicar(_datos())


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel.
func reponer(datos: Dictionary):
	alarma(false, false)
	if not j.desvio.activo:
		_propios = datos.duplicate()
	_aplicar(datos)


func _aplicar(datos: Dictionary):
	if j.objetos.mano in [celular, pala_cuerpo] and not _en_mano_vale(datos):
		j.objetos.soltar(false)
	# La mochila y lo que lleva adentro.
	var en_armario: bool = datos.get("nico_mochila", "armario") == "armario"
	var abierta: bool = en_armario and bool(datos.get("nico_mochila_abierta", false))
	mochila.visible = en_armario
	_area_mochila.collision_layer = 2 if en_armario else 0
	_tapa_mochila.rotation.z = -1.9 if abierta else 0.0
	_adentro.visible = abierta
	_fondo_mochila.visible = en_armario and bool(datos.get("nico_revelado", false))
	_area_mochila.set_meta("prompt", Copy.t("cosas.mochila.cerrar") if abierta else Copy.t("cosas.mochila.accion"))
	var donde: String = datos.get("celular_cami_donde", "mochila")
	if donde == "mochila":
		_fijar(celular, Transform3D(Basis(Vector3.UP, .25), mochila.global_position + Vector3(-.01, .417, 0)), abierta)
	elif donde == "tajamar" or j.objetos.mano != celular:
		# En el bolsillo de Nico o en el fondo del tajamar: no está en el mundo.
		if donde == "tajamar" or celular.freeze or not celular.visible:
			_fijar(celular, celular.global_transform, false)
	# El auto: la tapa, la pala y las cubiertas.
	var baul_estado: String = datos.get("nico_baul", "cerrado")
	if not TAPA.has(baul_estado):
		baul_estado = "cerrado"
	if _giro_tapa:
		_giro_tapa.kill()
	_tapa.rotation.x = TAPA[baul_estado]
	_area_baul.collision_layer = 0 if baul_estado == "cerrado" else 2
	var tajeado: bool = datos.get("auto_nico", "sano") == "tajeado"
	_auto.position.y = -BAJA if tajeado else 0.0
	# Las ruedas se aplastan contra el piso: el auto baja y ellas quedan apoyadas donde estaban.
	var aplaste: float = (2.0 * _radio - BAJA) / (2.0 * _radio) if tajeado else 1.0
	for malla in _ruedas:
		malla.scale.y = aplaste
		malla.position.y = -.009 * (1.0 - aplaste) + (BAJA if tajeado else 0.0)
	for tajo in _tajos:
		tajo.visible = tajeado
	var pala_estado: String = datos.get("pala", "baul")
	_tierra.visible = pala_estado == "usada"
	if pala_estado != "encima":
		_fijar(pala_cuerpo, _lugar_pala(), baul_estado != "cerrado", baul_estado == "abierto")
	_rotular_baul(baul_estado)


## Con algo de esto en la mano, los datos tienen que decir que Nico lo lleva encima.
func _en_mano_vale(datos: Dictionary) -> bool:
	if j.objetos.mano == celular:
		return datos.get("celular_cami_donde", "mochila") == "encima"
	return datos.get("pala", "baul") == "encima"


## Deja un objeto de trama quieto en su lugar: a la vista o no, y se puede agarrar o no.
func _fijar(b: RigidBody3D, donde: Transform3D, visible_: bool, agarrable := true):
	if j.objetos.mano == b:
		j.objetos.soltar(false)
	b.freeze = true
	b.global_transform = donde
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.visible = visible_
	b.collision_layer = j.objetos.CAPA if visible_ and agarrable else 0
	b.collision_mask = 0


## Suelta un objeto de trama: vuelve a caer y a chocar como cualquier otro.
func _soltar(b: RigidBody3D):
	b.show()
	b.freeze = false
	b.collision_layer = j.objetos.CAPA
	b.collision_mask = 1 | j.objetos.CAPA


## La pala cruzada en el baúl, con el mango hacia la cola: por la rendija de la tapa mal cerrada se ve.
func _lugar_pala() -> Transform3D:
	var datos: Array = Autos.DATOS.nico
	var local := Transform3D(Basis(Vector3.UP, -.5), Vector3(.02, .93 + .028, (datos[5] + datos[3]) * .5 + .09))
	return _auto.global_transform * local


func _rotular_baul(estado: String):
	var texto := Copy.t("cosas.baul.abrir")
	if estado == "abierto":
		texto = Copy.t("cosas.baul.guardar_pala") if j.objetos.mano == pala_cuerpo else Copy.t("cosas.baul.cerrar")
	_area_baul.set_meta("prompt", texto)


# --- Lo que llaman los días -----------------------------------------------


## La mochila en el armario de Nico o al hombro (no se ve: Nico la lleva puesta).
func mochila_en(lugar: String):
	var d := _datos()
	d["nico_mochila"] = "hombro" if lugar == "hombro" else "armario"
	if lugar == "hombro":
		d["nico_mochila_abierta"] = false
	_aplicar(d)


func mochila_lugar() -> String:
	return _datos().get("nico_mochila", "armario")


## Abre el cierre de la mochila: el teléfono de ella arriba de un pañuelo doblado, y nada más a la vista.
func abrir_mochila(valor := true):
	_anotar("nico_mochila_abierta", valor)
	if valor:
		j.sonido.play_fx("bolsa", mochila.global_position)


func mochila_abierta() -> bool:
	return bool(_datos().get("nico_mochila_abierta", false))


## La billetera y el llavero de ella salen de la mochila (el sábado, en el depósito).
func revelar(valor := true):
	_anotar("nico_revelado", valor)


## Dónde está el celular de ella: "mochila" | "encima" | "tajamar".
func celular_cami() -> String:
	return _datos().get("celular_cami_donde", "mochila")


## Lo lleva a "mochila" (arriba del pañuelo), a "encima" (Nico se lo guarda) o a "tajamar" (lo tiró).
func celular_a(donde: String):
	if not donde in ["mochila", "encima", "tajamar"]:
		push_error("Cosas de Nico: el celular no puede ir a " + donde)
		return
	if donde != "encima" and j.objetos.mano == celular:
		j.objetos.soltar(false)
	if donde == "encima" and j.objetos.mano != celular:
		_fijar(celular, celular.global_transform, false)
	_anotar("celular_cami_donde", donde)


## La alarma de los jueves: suena aunque el teléfono esté apagado. Es un sonido del mundo, con posición.
## Suena ALARMA_VECES veces, una por minuto, y calla; con false se corta ya.
func alarma(valor: bool, avisar := true):
	if valor:
		_sonando = true
		_veces = 0
		_falta = 0.0
		_pantalla.show()
		# Nada de música encima: se oye la alarma (docs/diseno/MUSICA-4.0.md).
		if j.get("musica"):
			j.musica.callar(2.0)
		return
	var sonaba := _sonando
	_sonando = false
	if is_instance_valid(_voz) and _voz.playing:
		_voz.stop()
	if _pantalla:
		_pantalla.hide()
	if sonaba and avisar:
		alarma_callo.emit()


func alarma_sonando() -> bool:
	return _sonando


## Cuántas veces sonó la alarma desde la última vez que arrancó.
func alarma_veces() -> int:
	return _veces


func auto() -> Node3D:
	return _auto


## Cómo quedó lo suyo en el mundo: lo mismo al guardar, al retomar y al saltar al mismo punto.
## {nombre: [a la vista, posición, giro]}
func foto() -> Dictionary:
	var f := {}
	for fila in [
		["auto", _auto],
		["tapa", _tapa],
		["mochila", mochila],
		["cierre", _tapa_mochila],
		["fondo", _fondo_mochila],
		["celular", celular],
		["pala", pala_cuerpo],
		["tierra", _tierra],
		["tajo", _tajos[0]]
	]:
		var n: Node3D = fila[1]
		f[fila[0]] = [n.visible, n.global_position.snappedf(.01), n.global_rotation.snappedf(.01)]
	return f


## El baúl: "cerrado" | "entreabierto" (no cierra bien: se ve el mango) | "abierto".
func baul(estado: String, animar := true):
	if not TAPA.has(estado):
		push_error("Cosas de Nico: el baúl no tiene estado " + estado)
		return
	var antes: float = _tapa.rotation.x
	_anotar("nico_baul", estado)
	if animar and is_inside_tree() and not is_equal_approx(antes, TAPA[estado]):
		_tapa.rotation.x = antes
		_giro_tapa = create_tween().set_trans(Tween.TRANS_SINE)
		_giro_tapa.tween_property(_tapa, "rotation:x", TAPA[estado], .4)
		j.sonido.play_fx("chapa", _area_baul.global_position)


func baul_estado() -> String:
	return _datos().get("nico_baul", "cerrado")


## Dónde está la pala: "baul" | "encima" | "usada" (de vuelta en el baúl, con tierra fresca).
func pala() -> String:
	return _datos().get("pala", "baul")


func pala_a(estado: String):
	if not estado in ["baul", "encima", "usada"]:
		push_error("Cosas de Nico: la pala no tiene estado " + estado)
		return
	if estado == "encima" and pala_cuerpo.freeze:
		_soltar(pala_cuerpo)
	_anotar("pala", estado)


## Las cuatro cubiertas tajeadas: el auto queda bajo y el tajo se ve. No vuelve atrás en la partida.
func tajear(sonar := false):
	_anotar("auto_nico", "tajeado")
	if sonar:
		j.sonido.play_fx("cubiertas_siseo", _auto.global_position)


func tajeado() -> bool:
	return _datos().get("auto_nico", "sano") == "tajeado"


# --- Reloj, prompts y acciones --------------------------------------------


func avanzar(dt: float):
	# Lo que Nico agarra con la mano cambia de lugar en los datos (un par de comparaciones por paso).
	var mano = j.objetos.mano
	if mano == celular and celular_cami() != "encima":
		_anotar("celular_cami_donde", "encima")
		celular_agarrado.emit()
	elif mano == pala_cuerpo and pala() != "encima":
		_anotar("pala", "encima")
		pala_agarrada.emit()
	if not _sonando:
		return
	_falta -= dt
	if _falta > 0.0:
		return
	if _veces >= ALARMA_VECES:
		alarma(false)
		return
	_veces += 1
	var pos: Vector3 = celular.global_position if celular_cami() != "tajamar" else mochila.global_position
	_voz = j.sonido.play_fx("alarma_cami", pos)
	alarma_sono.emit(_veces)
	_falta = ALARMA_CADA if _veces < ALARMA_VECES else ALARMA_DURA


## El prompt de [E] de una zona suya. Los prompts van en el área (cambian con el estado): no pisa nada.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción.
func accion(id: String) -> bool:
	match id:
		"mochila":
			if not j.local.armarios[2].abierto:
				return false
			if mochila_abierta():
				abrir_mochila(false)
			else:
				mochila_tocada.emit()
				j.hud.aviso(Copy.t("cosas.mochila.cerrada"), 3.0)
			return true
		"baul":
			var estado := baul_estado()
			if estado == "cerrado":
				return false
			if estado == "entreabierto":
				baul("abierto")
			elif j.objetos.mano == pala_cuerpo:
				# La pala vuelve al baúl: con tierra fresca si la tierra del claro quedó tapada.
				var usada: bool = _datos().get("fondo_tierra", "") == "tapada"
				j.objetos.soltar(false)
				_anotar("pala", "usada" if usada else "baul")
				j.sonido.play_fx("chapa", _area_baul.global_position)
				pala_guardada.emit()
			else:
				baul("cerrado")
			baul_usado.emit(baul_estado())
			return true
		"auto_nico":
			if tajeado():
				j.hud.aviso(Copy.t("cosas.auto.tajeado"), 4.0)
			elif j.tareas.en_cierre and j.tareas.cierre_listo():
				j.sonido.play_fx("chapa", _area_auto.global_position)
				subio.emit()
			elif j.tareas.en_cierre:
				j.hud.aviso(Copy.t("cosas.auto.falta_cerrar"), 4.0)
			else:
				j.hud.aviso(Copy.t("cosas.auto.turno"), 4.0)
			return true
	return false
