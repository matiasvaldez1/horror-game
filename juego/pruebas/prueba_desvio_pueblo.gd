extends SceneTree
## Los puntos de control se cargan desde disco en escenas nuevas, sin tocar la partida del jugador.
const Copy = preload("res://copy.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var j
var d
var fallos := 0


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print(
		"PENDIENTE corte3: el pueblo de la mañana y del mediodía, que la campaña nueva no tiene; la adapta el paquete del fondo"
	)
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://cont_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  ", d.fase, "/", d.paso)


func iniciar(continuar := true):
	if continuar:
		await j.apagar_audio_de_prueba()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	await Arnes.campana(j, continuar)


func ejecutar():
	await iniciar(false)
	var v = j.vecinos
	var af = j.afueras
	var p = v.pueblo
	Arnes.momento(j, "dia")
	j.nico.position = v.REMIS + Vector3.FORWARD * 2
	v._alrededor(j.nico.position)
	verificar(v._remisero.raiz.visible and af.auto_remis.visible and af.lampara_remis.visible, "mecánico de mañana")
	verificar(not p.visible and v._gato.position == v.GATO, "kiosco abierto")
	verificar(af.radio_pilas.stream == j.sonido._clip("radio_tango", true), "música de la mañana")
	Arnes.momento(j, "tarde")
	v._alrededor(j.nico.position)
	verificar(
		not v._remisero.raiz.visible and not af.auto_remis.visible and not af.lampara_remis.visible, "salió el remís"
	)
	verificar(
		not af.auto_remis.collision_layer and not v._bulto.collision_layer and not v._remisero.area.collision_layer,
		"calle libre"
	)
	verificar(p.aceite.visible and not p.noche, "mancha al irse")
	j.nico.position = v.KIOSCO + Vector3.RIGHT * 2
	Arnes.momento(j, "noche")
	verificar(p.visible and p.rodado.collision_layer == 2 and p.rendija.visible, "plaza y capilla al anochecer")
	verificar(v._gato.position != v.GATO and v._elvira.raiz.visible, "gato al reparo y Elvira presente")
	verificar(af.radio_pilas.stream == j.sonido._clip("radio_muerta", true), "estática")
	j.ui.limpiar()
	j.nico.position = p.HAMACA - Vector3.UP * 1.8
	p._process(.1)
	p._process(2)
	p._process(.3)
	verificar(abs(af.impulso_hamaca) > .1 and d.datos.get("pueblo_hamaca", false), "hamaca al pasar")
	p._process(9)
	p._process(2)
	verificar(af.impulso_hamaca == 0 and p.balanceo == 0, "la hamaca no insiste")
	verificar(v.accion("vec_rodado"), "mirar la bici chica")
	j.nico.position = p.PUERTA - Vector3(1, 1.25, 0)
	verificar(v.accion("ut_capilla") and p.respuesta > 0, "golpes en la capilla")
	j.poner_pausa(true)
	p._process(5)
	verificar(p.rendija.visible, "pausa respeta la demora")
	j.poner_pausa(false)
	p._process(5)
	p.fase(Arnes.tramo("noche_cerrada"))
	verificar(not p.rendija.visible and d.datos.get("pueblo_capilla", false), "apagaron la luz de adentro")
	d.detener()
	p._process(.1)
	verificar(
		not p.visible and not p.rodado.collision_layer and not p.aceite.visible, "sin rastros en el primer episodio"
	)
	verificar(af.auto_remis.visible and af.auto_remis.collision_layer and v._bulto.collision_layer, "vuelve el remís")
	verificar(v._gato.position == v.GATO and not v.accion("ut_capilla"), "interacciones restauradas")
	await j.apagar_audio_de_prueba()
	for ruta in [d.archivo(), get_meta(&"tn_archivo_ajustes"), get_meta(&"tn_ritmo")]:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("PUEBLO | fallos ", fallos)
	quit(int(fallos > 0))
