extends "res://pruebas/arnes.gd"
## Las manos de Nico (manos.gd), la linterna en la mano (linterna.gd) y el facón del padre (facon.gd).
## Las manos toman lo que se lleva donde se ve, lo grande va con las dos, se estiran a lo que se usa y
## bajan cuando no hay nada que hacer. La linterna se lleva con una sola mano, el foco mira adonde mira
## Nico y se prende con la tecla de tomar. El facón es una herramienta: abre la caja de reposición y corta
## lo que otro sistema registre; no se saca, no se muestra, no defiende. En un agarre de la persecución la
## manga izquierda queda tironeada y al zafar da un tirón.
const DTM := 1.0 / 30.0
var m
var o
var f
var l


func cuadros(n: int):
	for i in n:
		await process_frame


func segundos(s: float):
	for i in ceili(s / DTM):
		await process_frame


func objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if is_instance_valid(b) and str(b.get_meta("id", "")) == id:
			return b
	return null


## Para a Nico delante de algo, mirándolo.
func mirar(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)


func probar():
	await escena()
	await campana(j, false, true)
	m = j.manos
	o = j.objetos
	f = j.facon
	l = j.linterna
	await cuadros(3)
	armado()
	await sostener()
	await alcanzar()
	await con_linterna()
	await con_facon()
	await agarre()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("MANOS | errores=", fallos)
	quit(1 if fallos else 0)


func armado():
	ver(m.get_parent() == j.nico.cam, "las manos cuelgan de la cámara")
	ver(not m.derecha.visible and not m.izquierda.visible, "sin nada que hacer no se dibujan")
	ver(not m.facon_vista.visible, "el facón va en el cinto: no se ve")
	for malla in m.find_children("*", "MeshInstance3D", true, false):
		ver(malla.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "las manos no dan sombra")
	# El facón es una herramienta: no queda nada de sacarlo, mostrarlo ni defenderse.
	for viejo in ["sacar_facon", "guardar_facon", "clavar", "zafar"]:
		ver(not m.has_method(viejo), "manos.gd ya no tiene " + viejo)
	ver(not "facon_afuera" in m, "el facón no queda afuera")
	for viejo in ["asedio", "zafar", "amenazar", "trabar"]:
		ver(not f.has_method(viejo), "facon.gd ya no tiene " + viejo)
	ver(f.disponible(), "en la campaña lo lleva en el cinto")


## Lo que se lleva: la mano donde se ve el objeto, y las dos para lo grande.
func sostener():
	var chico := objeto("encendedor")
	ver(chico != null, "hay un encendedor en el mostrador")
	await mirar(Vector3(.1, .04, 3.25), chico.global_position)
	o.agarrar(chico)
	await segundos(.8)
	ver(m.derecha.visible and not m.izquierda.visible, "lo chico se lleva con la derecha")
	var vista: Node3D = chico.get_meta(&"vista_mano", chico)
	ver(m.derecha.global_position.distance_to(vista.global_position) < .25, "la mano está donde se ve el objeto")
	ver(not m.dos_manos(chico), "un encendedor no pide dos manos")
	o.soltar()
	await segundos(1.2)
	ver(not m.derecha.visible, "al dejarlo la mano se va")
	var caja: RigidBody3D = j.tareas.caja
	ver(m.dos_manos(caja) and m.peso(caja) > .4, "la caja de reposición pesa y pide las dos manos")
	var escoba := objeto("escoba")
	if escoba:
		ver(m.dos_manos(escoba), "la escoba se lleva con las dos")


func alcanzar():
	var punto: Vector3 = j.nico.cam.global_position - j.nico.cam.global_basis.z * .5
	m.alcanzar(punto)
	ver(m.gesto == "tocar" and not m.ocupado(), "estirarse a tocar no ocupa las manos")
	await segundos(.3)
	ver(m.derecha.visible, "con las manos libres toca con la derecha")
	await segundos(.8)
	ver(m.gesto == "", "el gesto termina solo")
	await segundos(.6)
	ver(not m.derecha.visible, "y la mano baja")


## La linterna grande: una sola mano, el foco adonde se mira, la tecla de tomar.
func con_linterna():
	await mirar(Vector3(-.2, .04, -1.5), Vector3(2.5, 1.4, -1.5))
	l.dar()
	# El reloj del juego: ahí la linterna nota que está en la mano y se acerca.
	j.tick(DTM)
	await segundos(.9)
	ver(o.mano == l.cuerpo, "Sergio se la da y queda en la mano")
	ver(m.derecha.visible and not m.izquierda.visible, "la linterna se lleva con una sola mano")
	var vista: Node3D = l.cuerpo.get_meta(&"vista_mano", l.cuerpo)
	ver(m.derecha.global_position.distance_to(vista.global_position) < .22, "el puño está en la linterna")
	ver(m.trago(l.cuerpo) == Copy.t("linterna.prender"), "la tecla de tomar ofrece prenderla")
	tecla(KEY_R)
	await cuadros(3)
	ver(l.prendida() and l.luz.visible, "se prende")
	var frente: Vector3 = -j.nico.cam.global_basis.z
	ver(
		(-l.luz.global_basis.z).dot(frente) > .93,
		"el foco alumbra adonde mira Nico (%.2f)" % (-l.luz.global_basis.z).dot(frente)
	)
	ver(l.luz.global_position.distance_to(j.nico.cam.global_position) < .8, "y sale de la mano, no del piso")
	# Con la linterna en la derecha, lo que se toca se toca con la izquierda.
	m.alcanzar(j.nico.cam.global_position - j.nico.cam.global_basis.z * .5)
	await segundos(.3)
	ver(m.izquierda.visible, "con la linterna en la mano toca con la izquierda")
	await segundos(1.2)
	ver(m.trago(l.cuerpo) == Copy.t("linterna.apagar"), "prendida, ofrece apagarla")
	ver(m.tomar(l.cuerpo) and not l.prendida(), "y la apaga")
	# Una botella sigue siendo un trago: la linterna no le pisa la tecla a nada más.
	ver(m.trago(objeto("encendedor")) == "", "un encendedor no ofrece nada")
	o.soltar()
	await segundos(1.0)
	l.reponer({})


## El facón: abre la caja de reposición de un tajo y corta lo que otro sistema registre. Con algo en la mano
## no se ofrece.
func con_facon():
	var caja: RigidBody3D = j.tareas.caja
	d.datos.erase("facon_caja")
	j.tareas.hecho.reponer = false
	ver(f.rotulo(caja) == Copy.t("facon.accion.abrir_caja"), "con las manos libres ofrece abrir la caja")
	var chico := objeto("encendedor")
	o.agarrar(chico)
	ver(f.rotulo(caja) == "", "con algo en la mano no hay facón")
	o.soltar()
	await cuadros(2)
	await mirar(caja.global_position + Vector3(-.8, -caja.global_position.y + .04, 0), caja.global_position)
	ver(f.usar(caja), "usar la caja la abre con el facón")
	ver(m.gesto == "cortar" and m.ocupado(), "el tajo ocupa las manos")
	ver(f.usar(caja), "mientras corta no hace otra cosa")
	await segundos(.5)
	ver(m.facon_vista.visible and m.derecha.visible, "el facón se ve en la mano durante el tajo")
	await segundos(1.2)
	ver(d.datos.get("facon_caja", false), "la caja queda abierta")
	ver(m.gesto == "" and not m.facon_vista.visible, "terminado el tajo, el facón vuelve al cinto")
	ver(f.rotulo(caja) == "", "abierta, ya no se ofrece")
	if o.mano:
		o.soltar()
		await cuadros(2)
	# Lo que registra otro sistema (una soga, un precinto).
	var soga := Area3D.new()
	j.mundo.add_child(soga)
	soga.global_position = j.nico.cam.global_position - j.nico.cam.global_basis.z * .6
	var cortes := [0]
	f.cortable(soga, "cortar", func(): cortes[0] += 1)
	ver(f.rotulo(soga) == "cortar", "un área cortable ofrece su texto")
	ver(f.usar(soga) and m.gesto == "cortar", "y se corta con el mismo tajo")
	m.terminar()
	ver(cortes[0] == 1 and m.gesto == "", "el corte corre una vez")
	soga.queue_free()
	f.reiniciar()
	ver(not m.derecha.visible and not m.facon_vista.visible, "reiniciar baja las manos")


## Un agarre de la persecución: la manga izquierda tironeada; al zafar, un tirón, y las manos bajan.
func agarre():
	m.agarrada = true
	await segundos(.6)
	ver(m.izquierda.visible, "agarrado, la manga izquierda queda a la vista")
	var z: float = m.izquierda.position.z
	ver(z < -.3, "tironeada hacia adelante (%.2f)" % z)
	m.agarrada = false
	m.tironear()
	ver(m.gesto == "tiron" and not m.ocupado(), "zafa de un tirón")
	await segundos(.4)
	ver(not m.facon_vista.visible, "sin facón: no hay defensa")
	await segundos(1.6)
	ver(m.gesto == "" and not m.izquierda.visible, "suelto, las manos bajan")
