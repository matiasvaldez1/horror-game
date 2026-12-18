extends SceneTree
## Comprobaciones con escena real, RNG fijo y reloj manual, sin tocar las partidas de usuario.
var j
var d
var a
var fallos := 0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://terror25_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func ver(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func pasar(seg: float):
	for i in ceili(seg * 30.):
		a.avanzar(1. / 30.)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	d.empezar()
	d.seguir()
	a = d.ambiente
	a.contexto._azar.seed = 25
	d.ir("turno", "limpiar", true)
	j.nico.position = Vector3(.3, 0., 3.6)
	pasar(32.)
	var h: Dictionary = d.datos.ambiente
	ver(a._hecho("timbre") and not h.has("refuerzos"), "el fijo tiene prioridad")
	var antes: float = h.sin_senal
	j.poner_pausa(true)
	pasar(25.)
	j.poner_pausa(false)
	ver(h.sin_senal == antes, "la pausa no acumula tensión")
	pasar(45.)
	a.fase("cartel")
	ver(h.sin_senal > 49., "el cambio de tramo conserva el tiempo libre")
	d.paso = "caja"
	pasar(100.)
	ver(not h.has("refuerzos"), "no pisar una venta")
	d.paso = "limpiar"
	pasar(1.)
	ver(
		a._hecho("refuerzo_cartel") and h.get("ultimo_sonido", "") == "nudillos",
		"recorrido directo sin actividades opcionales"
	)
	pasar(150.)
	ver(h.get("refuerzos", 0) == 1, "sin repetir en un mismo tramo")
	a.fase("relevo")
	pasar(8.)
	ver(h.get("refuerzos", 0) == 2 and h.ultimo_sonido != "nudillos", "la próxima señal cambia de origen")
	a.fase("comprobar")
	a._marcar("espia")
	pasar(30.)
	ver(h.perdida and h.refuerzos == 2, "espera tras aparición fuera de cuadro")
	pasar(7.)
	ver(not h.perdida and h.refuerzos == 3, "recupera una aparición perdida")
	a.fase("cartel")
	pasar(140.)
	ver(h.refuerzos == 3, "tope por partida")
	d.datos.observado_en = "familia"
	h.erase("espia")
	a.fase("familia")
	j.nico.rotation.y = PI
	a.al_cobrar()
	for i in 210:
		j.gente._process(1. / 30.)
		a.avanzar(1. / 30.)
	ver(a._hecho("llamo_vidrio") and h.perdida, "el observador llama la atención si estamos de espaldas")
	j.nico.cam.look_at(Vector3(-1.82, 1.58, -4.54))
	pasar(.5)
	ver(a._hecho("espia_visto") and not h.perdida and h.sin_senal < .5, "una mirada real descarta la compensación")
	var puerta: Dictionary = j.edificio.puertas.servicio
	var origen: Vector3 = puerta.hoja.position
	for abierta in [false, true]:
		a.fase("salida")
		puerta.abierta = abierta
		for i in range(1, 238):
			a.falsa_calma(1. / 30., i / 30.)
		ver(is_instance_valid(a.contragolpe._haz), "linterna en el umbral")
		ver((puerta.hoja.position == origen) == abierta, "sólo sacude la chapa cerrada")
		for i in range(238, 481):
			a.falsa_calma(1. / 30., i / 30.)
		ver(
			puerta.abierta == abierta and puerta.hoja.position == origen and not is_instance_valid(a.contragolpe._haz),
			"sin alterar la puerta ni dejar luz"
		)
	a.fase("salida")
	puerta.abierta = false
	a.falsa_calma(.06, 7.84)
	a.fase("")
	ver(
		puerta.hoja.position == origen and not is_instance_valid(a.contragolpe._haz),
		"limpieza al salir durante el golpe"
	)
	await j.apagar_audio_de_prueba()
	print("TENSIÓN | fallos ", fallos)
	quit(int(fallos > 0))
