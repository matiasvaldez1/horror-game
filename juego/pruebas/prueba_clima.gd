extends SceneTree
## Corre el clima con tiempo simulado: intensidad, viento, relámpagos, truenos, forzar y silencio.
## Ejecutar con --headless --script res://pruebas/prueba_clima.gd
var fallos := 0
var j
var c


func _initialize():
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


# Avanza el clima a mano, en pasos de una décima, sin esperar cuadros reales.
func correr(segundos: float, paso := .1) -> Dictionary:
	var r := {"min": 1.0, "max": 0.0, "viento_max": 0.0, "viento_min": 99.0, "destello": 0.0}
	for i in int(segundos / paso):
		c._process(paso)
		r.min = minf(r.min, c.intensidad)
		r.max = maxf(r.max, c.intensidad)
		r.viento_max = maxf(r.viento_max, c.viento.length())
		r.viento_min = minf(r.viento_min, c.viento.length())
		r.destello = maxf(r.destello, c.destello)
		verificar(c.intensidad >= 0.0 and c.intensidad <= 1.0, "intensidad fuera de rango " + str(c.intensidad))
		verificar(c.rafaga >= 0.0 and c.rafaga <= 1.0, "ráfaga fuera de rango " + str(c.rafaga))
		verificar(absf(c.viento.y) < .001, "viento con componente vertical")
		verificar(j.sonido.lluvia_db >= -16.0 and j.sonido.lluvia_db <= 5.0, "lluvia_db " + str(j.sonido.lluvia_db))
		verificar(j.sonido.viento >= 0.0 and j.sonido.viento <= 1.0, "viento del audio " + str(j.sonido.viento))
	return r


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	c = j.clima
	verificar(c.j == j, "clima sin montar")
	verificar(c._capas.is_empty(), "sin ventana no hay partículas")
	verificar(c._copas.size() >= 30, "álamos en el grupo copas: " + str(c._copas.size()))
	verificar(c._charcos != null, "charcos del playón")
	c.set_process(false)
	# La portada precalienta sin activar la simulación del clima.
	c.calentar_rayo(true)
	verificar(c._rayo.visible and c._rayo.light_energy == 0., "compila la sombra sin destello")
	verificar(c._rayo.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL, "una pasada de sombra")
	c.calentar_rayo(false)
	verificar(not c._rayo.visible, "sin rayo al terminar la carga")
	# montar() ya sorteó con randomize() y el primer cuadro real avanzó el reloj: todo lo que
	# depende del azar vuelve a un punto fijo para que la corrida sea siempre la misma.
	c.azar.seed = 412
	c._ruido.seed = 412
	c._proximo = 50.0
	c._cambio = 40.0
	c.meta = .5
	c.intensidad = .5
	c.t = 0.0
	c._pendientes.clear()
	c.relampagos = 0
	c.truenos = 0
	var base: float = c._base.densidad

	# Veinte minutos sueltos: la lluvia tiene que moverse y los relámpagos llegar solos.
	var r := correr(1200.0)
	print(
		"CLIMA  intensidad ",
		snappedf(r.min, .01),
		"–",
		snappedf(r.max, .01),
		"  viento ",
		snappedf(r.viento_min, .1),
		"–",
		snappedf(r.viento_max, .1),
		" m/s  relámpagos ",
		c.relampagos,
		"  truenos ",
		c.truenos
	)
	verificar(r.max - r.min > .3, "la intensidad casi no cambió")
	verificar(r.viento_max > 10.0 and r.viento_min < 9.0, "sin ráfagas")
	verificar(r.viento_min > 2.0, "la pampa sin viento")
	verificar(c.relampagos >= 8 and c.relampagos <= 31, "relámpagos en 20 min: " + str(c.relampagos))
	verificar(c.truenos >= c.relampagos - 2, "truenos que no llegaron: " + str(c.truenos) + " de " + str(c.relampagos))
	verificar(r.destello > .25, "ningún destello visible")
	var niebla: float = j.mundo.get_children().filter(func(n): return n is WorldEnvironment)[0].environment.fog_density
	verificar(niebla >= base * .69 and niebla <= base * 1.31, "niebla fuera de rango " + str(niebla))

	# Un relámpago cercano a pedido: destello ya y trueno con demora. Un trueno lejano de la vuelta
	# libre todavía puede estar en camino (llegan hasta 23 s tarde) y se contaría como este.
	c._proximo = 999.0
	c._pendientes.clear()
	var antes: int = c.truenos
	c.relampago(true)
	var demora: float = c.ultima_demora
	verificar(demora > .5 and demora < 4.0, "demora del trueno cercano " + str(demora))
	correr(.03, .03)
	verificar(c.destello > .3, "el fogonazo no prendió: " + str(c.destello))
	var esperado := .03
	while c.truenos == antes and esperado < 30.0:
		correr(.05, .05)
		esperado += .05
	verificar(absf(esperado - demora) < .25, "el trueno llegó a %.2f s, esperaba %.2f" % [esperado, demora])
	correr(2.0)
	verificar(c.destello == 0.0, "el destello no se apagó")
	c.relampago(false)
	verificar(c.ultima_demora > 8.0, "un trueno lejano llega tarde: " + str(c.ultima_demora))
	antes = c.truenos
	correr(c.ultima_demora + .3)
	verificar(c.truenos == antes + 1, "trueno lejano")

	# forzar: tormenta, después calma, y vuelve a cambiar solo.
	c.forzar("tormenta", 60.0)
	correr(30.0)
	verificar(c.intensidad > .85, "tormenta forzada: " + str(c.intensidad))
	verificar(j.sonido.lluvia_db > 2.0, "la tormenta no sube la lluvia: " + str(j.sonido.lluvia_db))
	c.forzar("calma", 60.0)
	correr(40.0)
	verificar(c.intensidad < .12, "calma forzada: " + str(c.intensidad))
	verificar(j.sonido.lluvia_db < -8.0, "la calma no baja la lluvia: " + str(j.sonido.lluvia_db))
	c.forzar("llovizna", 20.0)
	correr(15.0)
	verificar(absf(c.intensidad - .22) < .03, "llovizna forzada: " + str(c.intensidad))
	c.forzar("granizo", 10.0)
	verificar(c.meta == .22, "un estado desconocido no cambia nada")

	# silencio: el trueno ya en camino se pierde, el viento cae y no hay relámpagos solos.
	c.forzar("tormenta", 60.0)
	correr(20.0)
	c._proximo = 999.0
	antes = c.truenos
	var fogonazos: int = c.relampagos
	c.relampago(true)
	c.silencio(12.0)
	c._proximo = .5
	correr(8.0)
	verificar(c.truenos == antes, "tronó durante el silencio")
	verificar(c.relampagos == fogonazos + 1, "relámpago solo durante el silencio")
	verificar(c.viento.length() < 3.0, "el silencio no bajó el viento: " + str(c.viento.length()))
	verificar(j.sonido.silbido < .01, "silbido durante el silencio")
	# Un relámpago pedido en pleno silencio sí trae su trueno: es una decisión de la historia.
	c.relampago(true)
	correr(c.ultima_demora + .2)
	verificar(c.truenos == antes + 1, "el relámpago pedido perdió su trueno")
	correr(20.0)
	verificar(c.viento.length() > 4.0, "el viento no volvió después del silencio")
	correr(160.0)
	verificar(c.relampagos > fogonazos + 2, "no volvieron los relámpagos")

	# El papel del playón sigue cerca de su origen aunque sople fuerte.
	j.tareas._physics_process(.016)
	for p in j.tareas.papeles:
		verificar(p.global_position.distance_to(p.get_meta("origen")) < 1.3, "papel volado")
	c.set_process(true)
	await process_frame
	await j.apagar_audio_de_prueba()
	print("CLIMA | fallos ", fallos)
	quit(0 if fallos == 0 else 1)
