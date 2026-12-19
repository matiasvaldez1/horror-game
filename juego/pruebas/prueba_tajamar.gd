extends "res://pruebas/arnes.gd"
## El tajamar (tajamar.gd): el agua frena y no es una salida (el que se mete vuelve), nada revoleado pasa
## a lo hondo ni se cae del mundo, el candado de la pasarela se trabaja seis segundos y no abre, y el
## celular de ella se tira o se guarda con una acción al borde: tirado queda al pie del paredón, a la
## vista, y sigue ahí después de guardar y retomar.
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
const PISO := -.05
var t
var espacio: PhysicsDirectSpaceState3D
var tirados := 0
var guardados := 0


func pararse(p: Vector3):
	j.nico.position = Vector3(p.x, .002, p.z)
	j.nico.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame


func caminar(meta: Vector3) -> bool:
	for i in int(j.nico.position.distance_to(meta) / .05) + 60:
		var falta: Vector3 = meta - j.nico.position
		falta.y = 0
		if falta.length() < .05:
			return true
		var hit = j.nico.move_and_collide(falta.limit_length(.05))
		if hit and hit.get_normal().y < .5:
			return false
	return false


func probar():
	await escena()
	await campana(j)
	t = j.tajamar
	espacio = j.nico.get_world_3d().direct_space_state
	t.celular_tirado.connect(func(): tirados += 1)
	t.celular_guardado.connect(func(): guardados += 1)
	await pararse(Fondo.PAREDON)
	j.cercania.barrer()
	await physics_frame
	ver(j.cercania.activo("tajamar"), "el sector del tajamar prende de cerca")

	# 1. La geometría del croquis: 30 × 18 con centro en (-58, 50), el paredón de 14 m al este.
	var caja := Rect2(Tajamar.CONTORNO[0], Vector2.ZERO)
	for q in Tajamar.CONTORNO:
		caja = caja.expand(q)
	ver(
		caja.size.x > 25.0 and caja.size.x <= 30.0 and absf(caja.size.y - 18.0) < .6,
		"el espejo mide %s" % str(caja.size)
	)
	ver(Tajamar.CENTRO.distance_to(Vector2(-58, 50)) < .01, "con centro en (-58, 50)")
	ver(absf(Tajamar.PARED_Z.y - Tajamar.PARED_Z.x - 14.0) < .01, "el paredón mide 14 m")
	ver(Tajamar.PARED_X > Tajamar.CENTRO.x + 10.0, "y está del lado este")
	ver(Tajamar.CAPTURA == Rect2(-52, 46, 8, 10), "la captura es el pie del paredón")
	ver(
		Tajamar.CAPTURA.has_point(Vector2(Fondo.PAREDON.x, Fondo.PAREDON.z)), "el sendero termina adentro de la captura"
	)
	ver(
		Tajamar.CAPTURA.has_point(Vector2(Tajamar.CELULAR.x, Tajamar.CELULAR.z)),
		"el teléfono tirado queda adentro de la captura"
	)
	ver(
		Tajamar.en_agua(Vector3(-58, 0, 50)) and Tajamar.en_agua(Tajamar.CELULAR),
		"el centro y el pie del paredón son agua"
	)
	ver(not Tajamar.en_agua(Fondo.PAREDON) and not Tajamar.en_agua(Vector3(-40, 0, 52)), "donde llega el sendero, no")
	ver(
		t._agua.material_override.shader == load("res://laguna.gd").sombreador_agua(),
		"el agua usa el sombreador de la laguna"
	)
	ver(t._niebla.size() > 0 and t._niebla.size() <= 4, "la neblina son a lo sumo cuatro planos")
	ver(
		j.afueras.laguna._agua.material_override.shader == t._agua.material_override.shader,
		"el mismo programa que la laguna"
	)

	# 2. El agua frena: lo más rápido que se anda es PASO_AGUA, y afuera no cambia nada.
	var corre := Vector3(-3.65, -1.4, 0)
	ver(Tajamar.frenar(Vector3(0, 0, -10), corre) == corre, "en el playón no frena")
	ver(Tajamar.frenar(Fondo.PAREDON, corre) == corre, "en la orilla tampoco")
	var mojado := Tajamar.frenar(Vector3(-50.5, 0, 50), corre)
	ver(
		absf(Vector2(mojado.x, mojado.z).length() - Tajamar.PASO_AGUA) < .01 and mojado.y == corre.y,
		"en el agua camina a %.2f" % mojado.length()
	)
	ver(j.afueras.frenar_en_la_punta(Vector3(-50.5, 0, 50), corre) == mojado, "afueras lo aplica en cada paso")
	# Con el motor: corriendo hacia adentro avanza despacio y no pasa de donde se hace pie.
	await pararse(Vector3(-48.6, 0, 52.0))
	j.nico.rotation.y = PI * .5
	var antes: Vector3 = j.nico.position
	for i in 45:
		j.nico._desplazar(DT, Vector3(0, 0, -1), 3.65)
		await physics_frame
	var hecho := antes.distance_to(j.nico.position)
	ver(Tajamar.en_agua(j.nico.position), "entró al agua: " + str(j.nico.position))
	ver(hecho > .8 and hecho < 3.65 * 1.5 * .7, "en 1,5 s corriendo hizo %.1f m" % hecho)
	for i in 400:
		j.nico._desplazar(DT, Vector3(0, 0, -1), 3.65)
		await physics_frame
	ver(j.nico.position.x > Tajamar.HONDO.end.x - .1, "no pasa de donde se hace pie (x %.1f)" % j.nico.position.x)
	ver(j.nico.position.y > -.2, "ni se hunde")
	ver(not j.afueras.dentro(Vector3(-60, 0, 50)), "lo hondo no cuenta como lugar")
	# El que se mete vuelve: da media vuelta y sale por donde entró.
	ver(caminar(Vector3(-48.2, 0, 52.4)), "y vuelve a la orilla caminando")
	ver(not Tajamar.en_agua(j.nico.position), "ya afuera del agua")
	# Por los tres lados lo hondo está cerrado.
	for par in [
		[Vector3(-60, 0, 42.2), Vector3(-60, 0, 50)],
		[Vector3(-60, 0, 58.2), Vector3(-60, 0, 50)],
		[Vector3(-49.6, 0, 50), Vector3(-60, 0, 50)]
	]:
		await pararse(par[0])
		ver(not caminar(par[1]), "a lo hondo no se entra desde " + str(par[0]))
	# Cada paso en el agua chapotea.
	await pararse(Vector3(-50.5, 0, 50))
	var voces: int = t.chapoteos
	j.nico.pisada.emit()
	ver(t.chapoteos > voces, "un paso en el agua chapotea")
	await pararse(Fondo.PAREDON + Vector3(3, 0, 0))
	voces = t.chapoteos
	j.nico.pisada.emit()
	ver(t.chapoteos == voces, "en seco no")

	# 3. El paredón no se cruza ni se sube; la pasarela tiene cadena y candado: seis segundos y no abre.
	await pararse(Vector3(-43.6, 0, 44))
	ver(not caminar(Vector3(-47.5, 0, 44)), "el paredón no se atraviesa")
	await pararse(Vector3(-45.4, 0, 52.4))
	ver(not caminar(Vector3(-45.4, 0, 47)), "a la pasarela no se sube")
	await pararse(Vector3(-45.4, 0, 52.3))
	ver(t.texto("tajamar_cadena").begins_with("Probar el candado"), "ofrece probar el candado")
	usar("tajamar_cadena")
	ver(j.fondo.en_obra(), "forcejea con el candado")
	j.fondo.sostener = true
	tiempo(3.0)
	ver(
		j.fondo.en_obra() and t.texto("tajamar_cadena").count("▮") >= 2, "a los 3 s sigue: " + t.texto("tajamar_cadena")
	)
	tiempo(3.2)
	j.fondo.sostener = false
	ver(not j.fondo.en_obra(), "a los seis segundos termina")
	ver(j.hud.texto.text == Copy.t("tajamar.candado_no_abre"), "y no abre: " + j.hud.texto.text)
	await pararse(Vector3(-45.4, 0, 52.4))
	ver(not caminar(Vector3(-45.4, 0, 47)), "la pasarela sigue cerrada")

	# 4. Nada revoleado pasa a lo hondo ni se cae del mundo.
	var piedra: RigidBody3D = j.objetos.nuevo(
		"cascote", "cascote", Vector3(-49, 1.4, 52), "piedra", Vector3(.1, .08, .1), "#777", .4, "madera"
	)
	for tiro in [Vector3(-9, 3, -1.5), Vector3(-7, 4, 2), Vector3(6, 2, 0), Vector3(-2, 6, -8)]:
		piedra.freeze = false
		piedra.global_position = Vector3(-49, 1.4, 52)
		piedra.linear_velocity = tiro
		piedra.angular_velocity = Vector3.ZERO
		piedra.sleeping = false
		for i in 150:
			await physics_frame
		var q := Vector2(piedra.global_position.x, piedra.global_position.z)
		ver(piedra.global_position.y > -.3, "lo revoleado no se cae del mundo: " + str(piedra.global_position))
		ver(not Tajamar.HONDO.grow(-.4).has_point(q), "ni queda en lo hondo: " + str(q))
	piedra.freeze = true
	piedra.hide()

	# 5. El celular de ella: se tira o se guarda, sólo teniéndolo encima y en el borde.
	ver(t.celular_donde() == "mochila" and not t.celular_visible(), "arranca en la mochila")
	await pararse(Fondo.PAREDON)
	ver(not t.tirar_celular() and not t.guardar_celular(), "sin tenerlo encima no hay nada que tirar ni guardar")
	t.ofrecer_tirar("Tirarlo")
	ver(t.texto("tajamar_agua") == "", "ni se ofrece")
	d.datos["celular_cami_donde"] = "encima"
	t.reponer(d.datos)
	ver(
		t.celular_donde() == "encima" and t.texto("tajamar_agua") == "Tirarlo",
		"con el teléfono encima, el día ofrece tirarlo"
	)
	await pararse(Fondo.BIFURCACION)
	ver(not Tajamar.en_borde(j.nico.position) and not t.tirar_celular(), "lejos del borde no se tira")
	ver(t.celular_donde() == "encima", "sigue encima")
	# Guardárselo.
	await pararse(Fondo.PAREDON)
	ver(t.guardar_celular() and t.celular_donde() == "mochila" and guardados == 1, "se lo guarda")
	ver(not t.celular_visible() and t.texto("tajamar_agua") == "", "guardado no queda nada en el agua")
	# Tirarlo, por la acción.
	d.datos["celular_cami_donde"] = "encima"
	t.reponer(d.datos)
	voces = t.chapoteos
	usar("tajamar_agua")
	ver(t.celular_donde() == "tajamar" and tirados == 1, "lo tira")
	ver(t.chapoteos > voces, "con su chapoteo")
	ver(t.celular_visible(), "queda al pie del paredón")
	var caido: Node3D = t._celular
	ver(Tajamar.en_agua(caido.global_position), "en el agua")
	ver(caido.global_position.y + .02 > Tajamar.NIVEL, "en dos palmos: asoma")
	# A la vista desde el borde: nada lo tapa.
	var ojo := Fondo.PAREDON + Vector3(0, 1.6, -.6)
	ver(
		(
			espacio
			. intersect_ray(PhysicsRayQueryParameters3D.create(ojo, caido.global_position + Vector3.UP * .03, 1 | 64))
			. is_empty()
		),
		"se ve desde el borde con una luz encima"
	)
	ver(not t.tirar_celular() and tirados == 1, "no se tira dos veces")
	ver(t.texto("tajamar_agua") == "", "ya no se ofrece")

	# 6. Guardar y retomar: el teléfono sigue en el tajamar.
	d.guardar()
	await escena()
	ver(d.guardada(), "hay partida para continuar")
	await campana(j, true)
	t = j.tajamar
	ver(t.celular_donde() == "tajamar" and t.celular_visible(), "al retomar el teléfono sigue al pie del paredón")
	t.reponer({})
	ver(not t.celular_visible(), "sin el dato, no está")
	t.reponer({"celular_cami_donde": "tajamar"})
	ver(t.celular_visible(), "con el dato, vuelve")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("TAJAMAR | errores=", fallos)
	quit(1 if fallos else 0)
