extends SceneTree
## Comprobaciones con escena real, RNG fijo y reloj manual, sin tocar las partidas de usuario.
const Copy = preload("res://copy.gd")
var j
var d
var a
var fallos := 0


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: la inquietud y la casilla de El Desvío; se adapta al vaciar desvio_sobresaltos")
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://terror24_%d_%s.tmp" % [OS.get_process_id(), clave])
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
	a.contexto._azar.seed = 24
	d.ir("turno", "limpiar", true)
	var b = j.paseo.bici
	j.nico.position = b.position + Vector3.RIGHT * .62
	ver(b.subir() and not b.luz.visible, "de día el faro no se prende al subir")
	b.alternar_faro()
	b.paso(.7)
	ver(b.luz.visible, "el interruptor manual prevalece de día")
	b.bajar()
	ver(not b.luz.visible, "el faro se apaga al bajar")
	j.nico.position = Vector3(-2.9, 0, 1)
	j.sonido.radio.prendida(true)
	j.sonido.radio.estacion(0)
	j.sonido.radio._process(.5)
	pasar(19.)
	ver(a.eco_disponible() and d.texto("fijo") == Copy.t("llamada_extrana.accion_atender"), "línea cruzada")
	d.accion("fijo")
	ver(a._eco.playing and not a.eco_disponible() and d.paso == "limpiar", "la radio suena también en el tubo")
	pasar(4.)
	ver(not a._eco.playing and not a.atender_eco(), "cuelga y no repite")
	j.nico.position = Vector3(10.5, 0., -2.35)
	pasar(6.)
	ver(not a._hecho("contexto_tirador"), "silencio después del fijo")
	a._silencio = 0.
	var hoja = j.edificio.puertas.bano.hoja
	var origen: Vector3 = hoja.position
	a.avanzar(.05)
	a.avanzar(.02)
	ver(a._hecho("contexto_tirador") and hoja.position != origen, "vibra el tirador con la puerta cerrada")
	pasar(.9)
	ver(hoja.position == origen and not j.edificio.puertas.bano.abierta, "vuelve al marco sin abrir")
	j.objetos.mano = j.mate.mate
	j.objetos.sorbo = .85
	j.nico.position = Vector3(1.3, 0, 1.9)
	pasar(80.)
	ver(not a._hecho("contexto_vidrio"), "a lo sumo un sobresalto contextual por tramo")
	d.ir("relevo", "tanques", true)
	pasar(5.)
	ver(a._hecho("contexto_vidrio"), "nudillos al tomar mate")
	j.objetos.sorbo = 0.
	j.objetos.mano = null
	d.ir("comprobar", "revisar", true)
	j.nico.position = Vector3(-3.75, 0, -4.46)
	j.nico.sentado = true
	j.descanso.silla = "silla_afuera"
	j.descanso.pitadas = 1
	pasar(80.)
	ver(a._hecho("contexto_costado"), "alguien respira detrás del fumador")
	j.descanso.pitadas = 0
	j.descanso.silla = ""
	j.nico.sentado = false
	d.ir("matrimonio", "cliente", true)
	j.nico.position = Vector3(50., 0., 14.)
	j.nico.velocity = Vector3(0., 0., 5.4)
	j.nico.velocidad_bici = 5.6
	pasar(80.)
	ver(not a._hecho("contexto_alambrado"), "tres como máximo por partida")
	d.datos.ambiente = {}
	pasar(4.)
	ver(a._hecho("contexto_alambrado"), "ruido al costado del camino en bici")
	j.nico.velocity = Vector3.ZERO
	j.nico.velocidad_bici = 0.
	d.datos.advertida = true
	d.ir("buscar", "casilla", true)
	var c = d.ruta.casilla
	b.position = Vector3(96., 0., 30.)
	j.nico.position = b.position + Vector3.RIGHT * .62
	ver(b.subir(), "subir a la bici afuera de la casilla")
	b.paso(.7)
	b.bajar()
	var pos: Vector3 = b.position
	ver(not b.montado and b.luz.visible and b.reserva > 0., "luz de posición al estacionar")
	j.nico.position = Vector3(96., 0., 26.)
	j.nico.rotation.y = 0.
	d.accion(c.LIBRO)
	c._process(1.3)
	ver(c._piedras.playing and b.luz.visible, "pedregullo antes del corte")
	j.cerrar()
	d.accion(c.RADIO)
	j.cerrar()
	c._process(.5)
	ver(not b.luz.visible and not c._lampara.visible and not b._timbre.playing, "corte antes de la campanita")
	c._process(2.)
	ver(c._lampara.visible and b._timbre.playing and b._golpe > 0., "la bici real suena al volver la luz")
	b.paso(.05)
	ver(b.position == pos and b._palanca.rotation.y > 0., "sin teleportar ni tocar la posición")
	b.paso(.3)
	ver(b._palanca.rotation.y == 0., "el resorte vuelve")
	j.nico.position = b.position + Vector3.RIGHT * .62
	ver(b.subir() and b.luz.visible, "al subir se recupera el faro")
	b.paso(.7)
	b.bajar()
	ver(not b.luz.visible, "sin repetir la escena")
	await j.apagar_audio_de_prueba()
	print("SOBRESALTOS | fallos ", fallos)
	quit(int(fallos > 0))
