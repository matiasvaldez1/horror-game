extends Node3D
## Cambios de El Tala entre visitas. Los objetos de día son los del paseo original.
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const PUERTA := Vector3(82.33, 1.25, 70)
const HAMACA := Vector3(59.3, 1.8, 65)
var j
var v
var af
var noche := false
var remis := true
var rendija: Node3D
var rodado: Area3D
var aceite: MeshInstance3D
var respuesta := 0.0
var balanceo := 0.0
var demora := 0.0
var azar := RandomNumberGenerator.new()


func montar(vecinos):
	v = vecinos
	j = v.j
	af = j.afueras
	hide()
	set_process(false)
	j.historia.cambio_etapa.connect(_etapa)


func _etapa(etapa: String):
	if Tramos.existe(etapa) and j.desvio.activo:
		fase(etapa)
	elif etapa.begins_with("desvio_") and j.desvio.activo:
		fase(etapa.trim_prefix("desvio_"))
	elif is_processing():
		fase("")


func fase(id: String):
	var dia := id in ["manana", "pueblo", "regreso", "siesta", "turno", "vial", "cartel", "relevo", "amanecer"]
	remis = id in ["", "manana", "pueblo", "regreso"]
	# «Ahora no»: de día o de noche lo dice el aspecto de luz del tramo. Los días empiezan a las 18:00:
	# a esa hora el remís ya se fue.
	if Tramos.existe(id):
		dia = Tramos.rasgo(id, "luz") in ["tarde", "atardecer"]
		remis = false
	noche = id != "" and not dia
	set_process(id != "")
	if id != "" and not aceite:
		aceite = j.g.mancha(af, Vector3(51.99, -.044, 84.4), Vector2(.61, .71), "#1d1916")
		aceite.visibility_range_end = 24
	if aceite:
		aceite.visible = id != ""
	af.auto_remis.visible = remis
	af.auto_remis.collision_layer = int(remis)
	af.lampara_remis.visible = remis
	v._bulto.collision_layer = int(remis)
	if not remis:
		v._gente.ocultar("vec_mecanico")
	v._gato.position = Vector3(45.74, 0, 63.5) if noche else v.GATO
	v._gato.scale = Vector3.ONE * (.86 if noche else 1.0)
	v._alrededor(j.nico.position)
	if id == "":
		af.TEXTOS.af_remis[1] = Copy.t("afueras.remis")
	else:
		af.TEXTOS.af_remis[1] = Copy.t("pueblo.remis_detenido") if remis else Copy.t("pueblo.remis_ausente")
	af.TEXTOS.af_radio[1] = Copy.t("pueblo.radio_antigua") if dia else Copy.t("afueras.radio")
	var radio: AudioStreamPlayer3D = af.radio_pilas
	var clip = j.sonido._clip("radio_tango" if dia else "radio_muerta", true)
	if radio.stream != clip:
		radio.stream = clip
		radio.play()
	if noche and not rodado:
		_armar()
	visible = noche
	if rodado:
		rodado.collision_layer = 2 if noche else 0
		rendija.visible = noche and not j.desvio.datos.get("pueblo_capilla", false)
	if not noche:
		respuesta = 0.0
		balanceo = 0.0
		demora = 0.0
		af.impulso_hamaca = 0.0


func _armar():
	# Dejar libre la cara de Elvira y la ventanilla, incluso durante el rescate.
	for i in 7:
		j.g.box(self, Vector3(45.38, 2.30 - .069 * i, 60.8), Vector3(.058, .066, 2.36), "#666860")
	j.g.box(self, Vector3(45.38, 1.83, 60.8), Vector3(.085, .05, 2.38), "#373f40")
	rendija = Node3D.new()
	add_child(rendija)
	# Dial ámbar a la derecha del parlante de la radio a pilas.
	var dial: MeshInstance3D = j.g.box(
		self, af.radio_pilas.position + Vector3(.05, .032, -.072), Vector3(.012, .025, .122), "#e6a456", false, .88
	)
	dial.visibility_range_end = 12
	j.g.box(rendija, Vector3(82.39, 1.28, 70), Vector3(.012, 2.15, .014), "#ffbf6b", false, 2.1)
	j.g.box(rendija, Vector3(82.38, .212, 70), Vector3(.025, .033, 1.26), "#ffe1a8", false, 1.8)
	var luz: OmniLight3D = j.g.light(rendija, Vector3(82.11, .29, 70), "#ffc37a", .68, 1.85)
	luz.distance_fade_enabled = true
	luz.distance_fade_begin = 15
	luz.distance_fade_length = 6
	_bici()
	j.g.fundir(self)


func _bici():
	var b := Node3D.new()
	b.position = Vector3(61.82, -.05, 70.76)
	add_child(b)
	for x in [-.31, .31]:
		var rueda := MeshInstance3D.new()
		var aro := TorusMesh.new()
		aro.inner_radius = .117
		aro.outer_radius = .155
		aro.rings = 14
		aro.ring_segments = 5
		rueda.mesh = aro
		rueda.material_override = j.g.material("#222221")
		rueda.position = Vector3(x, .155, 0)
		rueda.rotation.x = PI / 2
		b.add_child(rueda)
		for i in 4:
			j.g.box(b, rueda.position, Vector3(.26, .008, .008), "#a4a198").rotation.z = i * PI / 4
	for d in [-1, 1]:
		j.g.cyl(b, Vector3(-.31, .056, .14 * d), .055, .032, "#eee0b8", 10).rotation.x = PI / 2
		j.g.box(b, Vector3(-.31, .103, .14 * d), Vector3(.02, .125, .02), "#9e9a89")
	j.g.box(b, Vector3(-.31, .155, 0), Vector3(.023, .023, .3), "#77757c")
	j.g.box(b, Vector3(-.19, .155, 0), Vector3(.25, .035, .034), "#aa3725")
	j.g.box(b, Vector3(-.10, .303, 0), Vector3(.03, .32, .03), "#b94222").rotation.z = .18
	j.g.box(b, Vector3(-.13, .466, 0), Vector3(.16, .046, .11), "#47332e")
	j.g.box(b, Vector3(.082, .282, 0), Vector3(.412, .048, .04), "#bf4022").rotation.z = .65
	j.g.box(b, Vector3(.263, .398, 0), Vector3(.033, .51, .034), "#a8a395").rotation.z = .19
	j.g.box(b, Vector3(.216, .644, 0), Vector3(.027, .028, .34), "#b8391b")
	j.g.fundir(b)
	rodado = j.g.action(b, Vector3(0, .34, 0), Vector3(.97, .72, .45), "vec_rodado", Copy.t("pueblo.accion_mirar_bici"))


func accion(id: String) -> bool:
	if not noche:
		return false
	if id == "vec_rodado":
		j.hud.aviso(Copy.t("pueblo.bici_infantil"), 3.5)
		return true
	if id != "ut_capilla":
		return false
	if respuesta <= 0.0:
		j.sonido.play_fx("nudillos", PUERTA)
		if rendija.visible:
			j.hud.aviso(Copy.t("pueblo.capilla_cerrada"), 2.0)
			respuesta = azar.randf_range(2.3, 3.7)
		else:
			j.hud.aviso(Copy.t("pueblo.capilla_a_oscuras"), 3.5)
	return true


func _process(dt: float):
	if not j.desvio.activo:
		fase("")
		return
	if not noche or j.pausa:
		return
	if balanceo > 0.0:
		balanceo = maxf(0.0, balanceo - dt)
		af.impulso_hamaca = sin((8.0 - balanceo) * 2.25) * .69 * pow(balanceo / 8.0, 2)
	if j.ui.modo != "" or j.lectura != "":
		return
	if respuesta > 0.0:
		respuesta -= dt
		if respuesta <= 0.0:
			rendija.hide()
			j.desvio.datos.pueblo_capilla = true
			j.sonido.play_fx("nudillos", PUERTA + Vector3.RIGHT * .45)
		return
	if j.desvio.datos.get("pueblo_hamaca", false):
		return
	if j.nico.position.distance_squared_to(HAMACA) > 7.5 * 7.5:
		demora = 0.0
	elif demora <= 0.0:
		demora = azar.randf_range(.45, 1.65)
	else:
		demora -= dt
		if demora <= 0.0:
			j.desvio.datos.pueblo_hamaca = true
			balanceo = 8.0
			j.sonido.play_fx("inq_bisagra", HAMACA).pitch_scale = azar.randf_range(.82, 1.07)
