extends SceneTree
## El shop remodelado: góndolas bajas con la mercadería adentro, heladeras corredizas con resorte, mostrador
## con paso de los dos lados, estación de café, sobre de las fotos a la vista, monitor detrás de la caja,
## ventanilla del lado del freezer y teléfono público afuera. Y lo que suma «Ahora no»: la puerta del
## depósito con su cerradura dura, el pasador y el candado de la de servicio, el baño con llave, el vidrio
## bajo de la puerta del frente, el gancho de la llave, las pilas y los armarios. Además de ir a lo seguro,
## recorre el salón como alguien que no sabe dónde está nada: se para en cualquier lado, mira alrededor y
## cuenta desde cuántos lugares encuentra cada cosa.
## Ejecutar con --headless --script res://pruebas/prueba_interior.gd
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var o
var l


func _initialize():
	set_meta(&"tn_archivo_ajustes", "user://prueba_interior_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(t: float):
	await create_timer(t).timeout


## Para a Nico en `desde` (los pies).
func parar(desde: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, .002, desde.z)
	n.velocity = Vector3.ZERO


## Gira la cabeza de Nico hacia `hacia` y devuelve lo que apunta, sin esperar cuadros.
func apuntar_a(hacia: Vector3) -> CollisionObject3D:
	var n = j.nico
	var rumbo: Vector3 = hacia - (n.position + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.force_update_transform()
	j.blanco = n.apuntar(o.mano)
	return j.blanco


func mirar(desde: Vector3, hacia: Vector3) -> CollisionObject3D:
	parar(desde)
	await cuadros(2)
	return apuntar_a(hacia)


func id_de(b) -> String:
	return str(b.get_meta("id", "")) if is_instance_valid(b) else ""


## Nico entra parado en `p` sin tocar el escenario.
func cabe(p: Vector3) -> bool:
	var capsula := CapsuleShape3D.new()
	capsula.radius = .26
	capsula.height = 1.78
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = capsula
	q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, .92, p.z))
	q.collision_mask = 1
	return j.nico.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Se camina de punta a punta por la línea quebrada sin chocar.
func paso_libre(puntos: Array, nombre: String):
	for i in range(1, puntos.size()):
		var a: Vector3 = puntos[i - 1]
		var b: Vector3 = puntos[i]
		var n := ceili(a.distance_to(b) / .12)
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			if not cabe(p):
				verificar(false, "%s: Nico no pasa por %s" % [nombre, str(p)])
				return


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if id_de(a) == id and a.collision_layer != 0:
			return a
	return null


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	o = j.objetos
	l = j.local
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(1.2)
	j.poner_pausa(false)
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	gondolas()
	await circulacion()
	await heladeras()
	await corredizas()
	await barra()
	await muebles()
	await recorrido_a_ciegas()
	await mision()
	print("Interior · fallos %d" % fallos)
	await j.apagar_audio_de_prueba()
	quit(1 if fallos else 0)


## 1. Góndolas bajas: cada envase entra entero en su estante (no cuelga del borde ni toca el de arriba).
func gondolas():
	verificar(l.GONDOLA_ALTO <= 1.3, "las góndolas son bajas: %.2f" % l.GONDOLA_ALTO)
	verificar(l.GONDOLA_FONDO <= .6, "las góndolas son angostas: %.2f" % l.GONDOLA_FONDO)
	var azar := RandomNumberGenerator.new()
	var revisados := 0
	for clave in l.GONDOLAS:
		var partes: PackedStringArray = str(clave).split("/")
		var z := float(partes[0])
		var cara := float(partes[1])
		for fila in l.GONDOLAS[clave].size():
			var techo: float = (
				l.GONDOLA_ALTO + .01
				if fila == l.GONDOLA_ESTANTES.size() - 1
				else l.GONDOLA_ESTANTES[fila + 1] - l.GONDOLA_ESPESOR * .5
			)
			for i in 15:
				var marca: String = l.GONDOLAS[clave][fila][floori(i / 3.0)]
				for p in l.piezas(marca, l.lugar_gondola(i, fila, z, cara), cara, azar):
					if p[0] != "caja":
						continue
					revisados += 1
					var c: Vector3 = p[1]
					var t: Vector3 = p[2]
					var hondo := absf(c.z - z)
					var donde := "%s fila %d lugar %d (%s)" % [clave, fila, i, marca]
					if hondo + t.z * .5 > l.GONDOLA_FONDO * .5 - .005:
						verificar(false, "sobresale del estante: " + donde)
					if hondo - t.z * .5 < .02:
						verificar(false, "se mete en el panel del medio: " + donde)
					if c.y + t.y * .5 > techo:
						verificar(false, "toca el estante de arriba: " + donde)
					if absf(c.x - l.GONDOLA_X) + t.x * .5 > l.GONDOLA_LARGO * .5 - .02:
						verificar(false, "se sale por el lateral: " + donde)
	verificar(revisados > 300, "se revisaron los envases de las góndolas: %d" % revisados)


## 2. Circulación: los pasillos que usa cualquiera quedan libres (Nico de 52 cm de ancho).
func circulacion():
	await cuadros(2)
	paso_libre([Vector3(0, 0, -3.3), Vector3(0, 0, -.4), Vector3(2.4, 0, -.4), Vector3(3.6, 0, .72)], "puerta → café")
	paso_libre([Vector3(0, 0, -3.3), Vector3(-1, 0, -2.25), Vector3(-4.2, 0, -2.25)], "puerta → heladeras")
	paso_libre([Vector3(-1, 0, -.5), Vector3(-4.3, 0, -.5)], "pasillo entre góndolas")
	paso_libre([Vector3(-1, 0, 1.35), Vector3(-3.6, 0, 1.35)], "entre la góndola y el mostrador")
	paso_libre(
		[Vector3(-3.6, 0, 1.35), Vector3(-3.8, 0, 2.43), Vector3(-3.5, 0, 3.6), Vector3(-.3, 0, 3.6)],
		"vuelta por la punta del mostrador hasta la caja"
	)
	paso_libre(
		[Vector3(2.4, 0, -.4), Vector3(2.4, 0, 3.3), Vector3(1.2, 0, 3.75), Vector3(-.3, 0, 3.6)],
		"vuelta por el lado del café hasta la caja"
	)
	paso_libre([Vector3(2.4, 0, 3.3), Vector3(4.4, 0, 2.6)], "de la caja al depósito")
	# Las góndolas, más al centro: por el oeste se da la vuelta entera y por la puerta se sigue pasando.
	var oeste: float = l.GONDOLA_X - l.GONDOLA_LARGO * .5 + 4.93
	verificar(oeste >= 1.4, "pasillo del oeste de al menos 1,40 m: %.2f" % oeste)
	paso_libre([Vector3(-4.42, 0, -2.2), Vector3(-4.42, 0, 1.18), Vector3(-3.0, 0, 1.18)], "pasillo del oeste")
	paso_libre([Vector3(-.5, 0, -2.4), Vector3(-.5, 0, 1.1)], "por las puntas de las góndolas")
	for z in [-1.401, .392]:
		var punta: Vector3 = Vector3(l.FRENTE_GONDOLA, .75, z)
		var visto = await mirar(Vector3(.5, 0, z), punta)
		verificar(id_de(visto) == "ut_gondola", "cabecera de góndola tapada en z %.2f" % z)
	# La punta del mostrador deja casi dos metros hasta la pared oeste.
	verificar(l.MOSTRADOR_X.x + 4.9 > 1.7, "paso del lado oeste del mostrador: %.2f" % (l.MOSTRADOR_X.x + 4.9))


## 3. Heladeras con resorte: aguantan abiertas mientras Nico las mira de cerca; sacando algo, mirando a otro
## lado o yéndose, se cierran solas.
func heladeras():
	var m = j.mostrador
	for n in 2:
		var h: Dictionary = m.HELADERAS[n]
		var frente := Vector3(h.x, 0, -1.95)
		verificar(cabe(frente), "se llega parado a la heladera %d" % n)
		var vidrio := Vector3(h.x, 1.15, -2.84)
		var visto = await mirar(frente, vidrio)
		verificar(id_de(visto) == "heladera%d" % n, "se apunta la heladera %d: %s" % [n, id_de(visto)])
		if id_de(visto) != "heladera%d" % n:
			continue
		j.usar(visto)
		verificar(m.abierta(n), "se abre la heladera %d" % n)
		await segundos(2.6)
		verificar(m.abierta(n), "la heladera %d aguanta abierta mientras Nico la mira" % n)
		# Mira para otro lado: el resorte la cierra.
		apuntar_a(Vector3(h.x, 1.5, 3))
		await segundos(m.RESORTE_MIRA + .6)
		verificar(not m.abierta(n), "la heladera %d se cierra sola cuando Nico deja de mirarla" % n)
		# Abre, saca una botella y se queda mirando: se cierra igual, con la botella en la mano.
		apuntar_a(vidrio)
		await cuadros(2)
		j.usar(j.blanco)
		var lugar := -1
		for i in l.lugares.size():
			if l.lugares[i].zona == "heladera%d" % n and l.lugares[i].lleno:
				lugar = i
				break
		verificar(lugar >= 0, "la heladera %d tiene algo para sacar" % n)
		m.sacar(lugar)
		var botella: RigidBody3D = o.mano
		verificar(botella != null, "se saca una botella de la heladera %d" % n)
		await segundos(m.RESORTE_SACA + .6)
		verificar(not m.abierta(n), "después de sacar, la heladera %d se cierra sola" % n)
		if botella:
			m.devolver(botella)
			verificar(o.mano == null and l.lugares[lugar].lleno, "la botella vuelve a la heladera %d" % n)
		# Abre y se va: cerrada antes de que llegue al mostrador.
		apuntar_a(vidrio)
		await cuadros(2)
		j.usar(j.blanco)
		verificar(m.abierta(n), "vuelve a abrir la heladera %d" % n)
		parar(Vector3(h.x, 0, .9 if h.x < -3.5 else -.5))
		await segundos(m.RESORTE_LEJOS + .6)
		verificar(not m.abierta(n), "la heladera %d se cierra cuando Nico se va" % n)


## El borde izquierdo y el derecho de una hoja, medidos sobre lo que se dibuja (con --sin-fundir o sin él).
func caja_de(hoja: Node3D) -> AABB:
	var caja := AABB()
	for n in hoja.find_children("*", "MeshInstance3D", true, false):
		var c: AABB = n.global_transform * n.get_aabb()
		caja = c if caja.size == Vector3.ZERO else caja.merge(c)
	return caja


## Las hojas corren por rieles separados: nunca se tocan, ni entre ellas ni con los envases, ni invaden la
## heladera de al lado. Se saca de las dos mitades y a través del vidrio no.
func corredizas():
	var m = j.mostrador
	for n in 2:
		var x: float = m.HELADERAS[n].x
		m.reiniciar()
		await cuadros(2)
		for mitad in [0, 1, 0]:
			m.abrir_mitad(n, mitad)
			for k in 60:
				await cuadros(1)
				var a: AABB = caja_de(m.puertas[n].hojas[0])
				var b: AABB = caja_de(m.puertas[n].hojas[1])
				if a.end.z > b.position.z - .003:
					verificar(false, "las hojas de la heladera %d se rozan: %.4f y %.4f" % [n, a.end.z, b.position.z])
					break
				if minf(a.position.x, b.position.x) < x - .572 or maxf(a.end.x, b.end.x) > x + .572:
					verificar(false, "una hoja de la heladera %d se sale del marco" % n)
					break
				if a.position.z < -2.8:
					verificar(false, "la hoja de la heladera %d toca los estantes: %.4f" % [n, a.position.z])
					break
				# El resorte no la cierra en medio de la medición.
				m._lejos[n] = 0.0
			verificar(m.destapada(n, mitad), "queda destapada la mitad %d de la heladera %d" % [mitad, n])
			# Los envases de esa mitad, sin nada adelante; los de la otra, detrás del vidrio.
			var libres := 0
			for lugar in l.lugares:
				if lugar.zona != "heladera%d" % n or m._mitad_de(n, lugar.pos.x) != mitad:
					continue
				libres += 1
				for hoja in m.puertas[n].hojas:
					var c := caja_de(hoja)
					if lugar.pos.x > c.position.x - .02 and lugar.pos.x < c.end.x + .02:
						verificar(false, "el vidrio tapa %s en %s" % [lugar.marca, str(lugar.pos)])
			verificar(libres > 8, "hay envases en la mitad %d de la heladera %d: %d" % [mitad, n, libres])
		# Mirando un envase de cada mitad: abre esa mitad, lo saca, lo devuelve, y lo de al lado pide correrla.
		m.reiniciar()
		parar(Vector3(x, 0, -1.95))
		await cuadros(2)
		var blancos := [null, null]
		for lugar in l.lugares:
			if lugar.zona == "heladera%d" % n and lugar.pos.y > 1.1 and lugar.pos.y < 1.4:
				var lado: int = m._mitad_de(n, lugar.pos.x)
				if blancos[lado] == null:
					blancos[lado] = lugar.pos
		for mitad in 2:
			for vez in 2:
				apuntar_a(blancos[mitad])
				var texto: String = m.accion(o.mano, j.blanco)
				if vez == 0:
					verificar(texto == Copy.t("mostrador.accion.abrir_heladera"), "ofrece abrir: " + texto)
				else:
					verificar(m.apuntado("heladera%d" % n) >= 0 and texto != "", "ofrece agarrar: " + texto)
				m.ejecutar(o.mano, j.blanco)
			var botella: RigidBody3D = o.mano
			verificar(botella != null, "se saca de la mitad %d de la heladera %d" % [mitad, n])
			if botella == null:
				continue
			# Cerrada con la botella en la mano, [E] vuelve a abrir su mitad y después la guarda.
			await segundos(m.RESORTE_SACA + .6)
			verificar(not m.abierta(n), "se cierra con la botella en la mano")
			apuntar_a(blancos[1 - mitad])
			m.ejecutar(o.mano, j.blanco)
			verificar(m.destapada(n, mitad), "abre la mitad de donde salió la botella")
			verificar(m.accion(o.mano, j.blanco) == Copy.t("mostrador.accion.devolver_heladera"), "ofrece devolverla")
			m.ejecutar(o.mano, j.blanco)
			verificar(o.mano == null, "la devuelve")
	m.reiniciar()
	for n in 2:
		var a := caja_de(m.puertas[n].hojas[0])
		var b := caja_de(m.puertas[n].hojas[1])
		verificar(b.position.x < a.end.x, "cerrada, la heladera %d no deja rendija" % n)


## La barra del café contra el vidrio: baja, sin tapar la ventanilla, el freezer ni el rincón, y con las dos
## banquetas usables.
func barra():
	var tapa := AABB(l.BARRA - l.BARRA_TAM * .5, l.BARRA_TAM)
	verificar(tapa.end.y < 1.09, "la barra queda por debajo de la franja del vidrio: %.2f" % tapa.end.y)
	verificar(tapa.position.x > j.edificio.VENTANILLA_X + .67, "la barra no pisa el marco de la ventanilla")
	verificar(tapa.position.z > -3.91, "la barra no se mete en el zócalo")
	paso_libre([Vector3(0, 0, -3.3), Vector3(1.48, 0, -3.3)], "puerta → ventanilla")
	paso_libre([Vector3(1.48, 0, -3.3), Vector3(1.9, 0, -2.6), Vector3(3.38, 0, -2.6)], "ventanilla → freezer")
	paso_libre([Vector3(3.38, 0, -3.1), Vector3(3.38, 0, -.6)], "a lo largo del freezer")
	paso_libre(
		[Vector3(3.38, 0, -3.1), Vector3(3.41, 0, -3.42), Vector3(3.5, 0, -3.57), Vector3(4.6, 0, -3.57)],
		"rincón de atrás del freezer"
	)
	for i in l.BANQUETAS.size():
		var id := "banqueta%d" % i
		var pie: Vector3 = l.BANQUETAS[i]
		var desde := Vector3(pie.x, 0, -2.75)
		verificar(cabe(desde), "hay lugar detrás de la " + id)
		var visto = await mirar(desde, pie + Vector3.UP * .6)
		verificar(id_de(visto) == id, "se apunta la %s: %s" % [id, id_de(visto)])
		if id_de(visto) != id:
			continue
		j.usar(visto)
		await segundos(.9)
		verificar(j.descanso.silla == id and j.nico.sentado, "Nico se sienta en la " + id)
		verificar(j.nico.cam.global_position.y > 1.4, "sentado mira por arriba de la barra")
		verificar(j.nico.cam.global_basis.z.z > .9, "y de cara al playón")
		var ojo: Vector3 = j.nico.cam.global_position
		var cristal = j.nico.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(ojo, ojo - j.nico.cam.global_basis.z * 3.0, 1)
		)
		verificar(not cristal.is_empty() and cristal.position.z < -3.95, "nada le tapa el vidrio: %s" % str(cristal))
		j.descanso._levantar()
		await segundos(.9)
		verificar(not j.nico.sentado and cabe(j.nico.position), "se levanta y queda en el pasillo")


## 4. Cada mueble donde tiene que estar y a mano.
func muebles():
	# El sobre de las fotos: nada encima y a la vista desde la puerta y desde el lado del cliente.
	var sobre: Area3D = area("sobre_fotos")
	verificar(sobre != null, "está el sobre de las fotos")
	if sobre:
		var arriba := AABB(j.paseo.sobre.global_position + Vector3(-.17, .02, -.17), Vector3(.34, .07, .34))
		for raiz in [l, o, j.mate, j.mostrador]:
			for n in raiz.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				if not mi.visible or mi.mesh == null:
					continue
				var caja: AABB = mi.global_transform * mi.mesh.get_aabb()
				# Los lotes fundidos (golosinas, mercadería) traen una caja enorme que no dice nada.
				if caja.size.x > .9 or caja.size.y > .9 or caja.size.z > .9:
					continue
				if caja.intersects(arriba):
					verificar(false, "%s %s tapa el sobre de las fotos" % [mi.get_parent().name, str(caja)])
		for b in o.lista:
			if arriba.grow(.03).has_point(b.global_position):
				verificar(false, "%s está encima del sobre" % b.get_meta("id"))
		# A la vista: ni lo sólido ni lo que solo se dibuja (el exhibidor de golosinas) se cruza en el medio.
		var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
		var tapa: Vector3 = j.paseo.sobre.global_position + Vector3.UP * .015
		var cajas := []
		for raiz in [l, o, j.mate, j.mostrador, j.tareas]:
			for n in raiz.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				if not mi.is_visible_in_tree() or mi.mesh == null or j.paseo.sobre.is_ancestor_of(mi):
					continue
				var caja: AABB = mi.global_transform * mi.mesh.get_aabb()
				if caja.size.x < .9 and caja.size.y < .9 and caja.size.z < .9:
					cajas.append([caja, mi.get_parent().name])
		for ojo in [Vector3(0, 1.65, -3.3), Vector3(.9, 1.65, .5), Vector3(-.4, 1.65, 3.6)]:
			var q := PhysicsRayQueryParameters3D.create(ojo, tapa, 1 | 4)
			var r := espacio.intersect_ray(q)
			verificar(r.is_empty(), "el sobre se ve desde %s: tapa %s" % [str(ojo), str(r.get("collider"))])
			for c in cajas:
				if c[0].intersects_segment(ojo, tapa):
					verificar(false, "el sobre se ve desde %s: tapa %s %s" % [str(ojo), c[1], str(c[0])])
		var visto = await mirar(Vector3(.75, 0, 1.0), sobre.global_position)
		verificar(visto == sobre, "el sobre se agarra desde el lado del cliente: %s" % id_de(visto))
	# El monitor, en la pared de atrás, mira a quien atiende y deja libre el mostrador.
	var monitor: Area3D = area("monitor")
	verificar(monitor != null and monitor.global_position.z > 4.2, "el monitor está detrás de la caja")
	if monitor:
		var pantalla: Vector3 = l.get_node("Monitor").global_basis.z
		var hacia_caja: Vector3 = (Vector3(-.3, 1.6, 3.5) - monitor.global_position).normalized()
		verificar(pantalla.dot(hacia_caja) > .85, "la pantalla da a la caja")
		var visto = await mirar(Vector3(-.3, 0, 3.5), monitor.global_position)
		verificar(visto == monitor, "el monitor se mira desde la caja: %s" % id_de(visto))
	# La estación de café, contra la pared este.
	var cafe: Area3D = area("cafe")
	verificar(cafe != null and cafe.global_position.x > 4.2, "la máquina de café está en su estación")
	if cafe:
		var visto = await mirar(Vector3(3.6, 0, .72), cafe.global_position)
		verificar(visto == cafe, "la máquina de café se usa parado enfrente: %s" % id_de(visto))
	# La ventanilla, del lado del freezer: la bandeja, el cartel y los que esperan afuera van con ella.
	var vx: float = j.edificio.VENTANILLA_X
	verificar(vx > .8, "la ventanilla está a la derecha de la puerta")
	verificar(absf(j.mostrador.BANDEJA.x - vx) < .01, "la bandeja va en la ventanilla")
	var actores = load("res://desvio_actores.gd")
	for p in [actores.VIDRIO, j.historia.VIDRIO, load("res://desvio_vida.gd").VIDRIO]:
		verificar(absf(p.x - vx) < .1 and p.z < -4.3, "el cliente de la ventanilla se para frente a ella: %s" % p)
	var ventana = await mirar(Vector3(vx, 0, -2.46), Vector3(vx, 1.34, -4))
	verificar(id_de(ventana) == "ventana", "la ventanilla se mira desde adentro: %s" % id_de(ventana))
	# El teléfono público: afuera, en la pared oeste. Desde adentro no se alcanza.
	var publico: Area3D = area("ut_telefono")
	verificar(publico != null and publico.global_position.x < -5, "el teléfono público está afuera")
	if publico:
		var visto = await mirar(Vector3(-5.9, 0, publico.global_position.z), publico.global_position)
		verificar(visto == publico, "el teléfono público se usa desde afuera: %s" % id_de(visto))
		visto = await mirar(Vector3(-4.5, 0, publico.global_position.z), publico.global_position)
		verificar(visto != publico, "el teléfono público no se alcanza a través de la pared")


## 5. Alguien que no sabe dónde está nada: se para en cualquier lugar del salón donde entra, da la vuelta
## con la mirada en cuatro alturas y anota qué encuentra. Lo importante tiene que aparecer desde varios lados.
func recorrido_a_ciegas():
	var hallado := {}
	var puntos := 0
	for x in range(-44, 45, 8):
		for z in range(-34, 46, 8):
			var pie := Vector3(x / 10.0, 0, z / 10.0)
			if not cabe(pie):
				continue
			puntos += 1
			parar(pie)
			await cuadros(1)
			var aca := {}
			for k in 20:
				var ang := TAU * k / 20
				for alto in [.25, .6, .95, 1.6]:
					var visto = apuntar_a(pie + Vector3(cos(ang) * 1.6, alto, sin(ang) * 1.6))
					var id := id_de(visto)
					if id != "":
						aca[id] = true
			for id in aca:
				hallado[id] = hallado.get(id, 0) + 1
	print("  a ciegas: %d lugares, %d cosas distintas" % [puntos, hallado.size()])
	verificar(puntos > 50, "hay lugar para pararse en el salón: %d" % puntos)
	for id in ["sobre_fotos", "cafe", "monitor", "fijo", "caja", "heladera0", "heladera1", "banqueta0"]:
		print("    %s desde %d lugares" % [id, hallado.get(id, 0)])
		verificar(hallado.get(id, 0) >= 2, "%s se encuentra mirando alrededor desde varios lugares" % id)


## El centro de la forma de un área (su caja puede estar corrida del nodo).
func centro_de(a: Area3D) -> Vector3:
	if a.get_child_count() > 0 and a.get_child(0) is CollisionShape3D:
		return a.get_child(0).global_position
	return a.global_position


func usar_e():
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	j._input(e)


## 6. La utilería de misión de «Ahora no»: cada cosa está, se ve y se alcanza, y cada tranca tarda lo suyo.
func mision():
	var e = j.edificio
	var u = j.utileria
	j.tareas.reiniciar()
	o.reiniciar()
	await cuadros(3)
	var ruidos: Array = []
	var abiertas: Array = []
	u.tranca_ruido.connect(func(id: String, _pos: Vector3): ruidos.append(id))
	u.tranca_abierta.connect(func(id: String): abiertas.append(id))
	# La puerta del depósito: de día abierta, guardada contra la pared, y el paso queda libre.
	var dep: Dictionary = e.puertas.deposito
	verificar(dep.abierta and not dep.trabada, "la puerta del depósito arranca abierta")
	paso_libre([Vector3(3.6, 0, 2.6), Vector3(5.0, 0, 2.6), Vector3(6.4, 0, 2.6)], "del salón al depósito")
	verificar(area("deposito_cerradura") == null, "abierta no ofrece la cerradura")
	var hoja: Area3D = dep.area
	var visto = await mirar(Vector3(3.9, 0, 4.1), centro_de(hoja))
	verificar(visto == hoja, "la hoja abierta se alcanza desde atrás del mostrador: %s" % id_de(visto))
	usar_e()
	await segundos(.7)
	verificar(not dep.abierta, "se cierra")
	verificar(not cabe(Vector3(5.0, 0, 2.6)), "cerrada, tapa el paso")
	visto = await mirar(Vector3(3.9, 0, 2.6), centro_de(hoja))
	usar_e()
	await segundos(.7)
	verificar(dep.abierta, "y se vuelve a abrir")
	# El gancho de la llave, detrás de la caja, y las pilas, del lado del cliente.
	var gancho: Area3D = area("gancho")
	verificar(
		gancho != null and gancho.global_position.z > 4.6 and l.llave_vis.visible,
		"la llave cuelga del gancho, detrás de la caja"
	)
	visto = await mirar(Vector3(.4, 0, 3.9), centro_de(gancho))
	verificar(visto == gancho, "el gancho se alcanza desde atrás del mostrador: %s" % id_de(visto))
	var pilas: Area3D = area("pilas")
	verificar(pilas != null, "está el exhibidor de pilas")
	var encendedor: RigidBody3D
	for b in o.lista:
		if b.get_meta("id") == "encendedor":
			encendedor = b
	verificar(
		encendedor != null and pilas.global_position.distance_to(encendedor.global_position) < .7,
		"las pilas están al lado de los encendedores"
	)
	visto = await mirar(Vector3(.6, 0, .95), centro_de(pilas))
	verificar(visto == pilas, "las pilas se agarran desde el salón: %s" % id_de(visto))
	visto = await mirar(Vector3(.6, 0, 3.3), centro_de(pilas))
	verificar(visto == pilas, "y desde atrás del mostrador: %s" % id_de(visto))
	# La cerradura dura del depósito: con llave puesta la puerta no abre; sin la llave del gancho no se trabaja.
	u.trancar("deposito_cerradura", true)
	verificar(
		not dep.abierta and dep.trabada and u.trancada("deposito_cerradura"),
		"con la cerradura puesta, cerrada y trabada"
	)
	var cerradura: Area3D = area("deposito_cerradura")
	verificar(cerradura != null, "la cerradura está a la vista")
	var frente_cerradura := Vector3(3.75, 0, centro_de(cerradura).z)
	verificar(cabe(frente_cerradura), "hay lugar para pararse frente a la cerradura")
	j.usar(hoja)
	await segundos(.6)
	verificar(not dep.abierta, "la puerta con llave no abre")
	visto = await mirar(frente_cerradura, centro_de(cerradura))
	verificar(visto == cerradura, "la cerradura se alcanza: %s" % id_de(visto))
	u.sosten_forzado = true
	usar_e()
	await segundos(1.0)
	verificar(u.trabajando == "" and u.avance_tranca("deposito_cerradura") == 0.0, "sin la llave no se trabaja")
	u.llave_en("nico")
	visto = await mirar(frente_cerradura, centro_de(cerradura))
	usar_e()
	verificar(u.trabajando == "deposito_cerradura", "con la llave, la trabaja")
	await segundos(3.0)
	var medio: float = u.avance_tranca("deposito_cerradura")
	verificar(
		medio > .4 and medio < .6 and u.trancada("deposito_cerradura"),
		"a los tres segundos va por la mitad: %.2f" % medio
	)
	verificar("▮" in str(cerradura.get_meta("prompt")), "y la ayuda muestra el avance")
	verificar(ruidos.count("deposito_cerradura") >= 2, "hace ruido mientras tanto: %s" % [ruidos])
	# Soltarla la deja a medio hacer.
	u.sosten_forzado = false
	await segundos(1.5)
	verificar(
		u.trabajando == "" and is_equal_approx(u.avance_tranca("deposito_cerradura"), medio),
		"soltada queda a medio hacer"
	)
	u.sosten_forzado = true
	visto = await mirar(frente_cerradura, centro_de(cerradura))
	usar_e()
	await segundos(2.0)
	verificar(u.trancada("deposito_cerradura"), "a los cinco segundos todavía no cedió")
	await segundos(1.6)
	verificar(
		not u.trancada("deposito_cerradura") and abiertas == ["deposito_cerradura"], "a los seis cede: %s" % [abiertas]
	)
	await segundos(.7)
	verificar(dep.abierta and not dep.trabada and area("deposito_cerradura") == null, "y la puerta se abre")
	u.llave_en("gancho")
	# El pasador y el candado de la puerta de servicio: ponerlos es un gesto; sacarlos, ocho segundos.
	var ser: Dictionary = e.puertas.servicio
	var pasador: Area3D = area("servicio_pasador")
	verificar(pasador != null and not ser.abierta, "el pasador está en la puerta de servicio, del lado de adentro")
	var frente_pasador := Vector3(7.6, 0, centro_de(pasador).z)
	visto = await mirar(frente_pasador, centro_de(pasador))
	verificar(visto == pasador, "se alcanza desde adentro del depósito: %s" % id_de(visto))
	visto = await mirar(Vector3(9.6, 0, centro_de(pasador).z), centro_de(pasador))
	verificar(visto != pasador, "y no desde afuera: %s" % id_de(visto))
	visto = await mirar(frente_pasador, centro_de(pasador))
	usar_e()
	verificar(u.trancada("servicio_pasador") and ser.trabada, "un gesto pone el pasador y el candado")
	verificar(e.trancas.servicio.pasador.position.x < -.09, "el pasador queda corrido")
	j.usar(ser.area)
	await segundos(.6)
	verificar(not ser.abierta, "con el candado la puerta no abre")
	u.habilitar("servicio_pasador", false)
	verificar(area("servicio_pasador") == null, "el guion puede sacar la acción")
	u.habilitar("servicio_pasador", true)
	ruidos.clear()
	visto = await mirar(frente_pasador, centro_de(area("servicio_pasador")))
	usar_e()
	verificar(u.trabajando == "servicio_pasador", "se trabaja sosteniendo la tecla")
	await segundos(7.0)
	verificar(
		u.trancada("servicio_pasador") and u.avance_tranca("servicio_pasador") > .8, "a los siete segundos todavía no"
	)
	verificar(e.trancas.servicio.pasador.position.x > -.01, "el pasador ya corrió")
	await segundos(1.6)
	verificar(not u.trancada("servicio_pasador") and abiertas.has("servicio_pasador"), "a los ocho cede")
	verificar(ruidos.count("servicio_pasador") >= 4, "con ruido: %d" % ruidos.count("servicio_pasador"))
	await segundos(.7)
	verificar(ser.abierta and not ser.trabada, "y la puerta de servicio se abre")
	u.sosten_forzado = false
	j.usar(ser.area)
	await segundos(.7)
	# El baño se cierra con llave de verdad: sin la llave en la mano la cerradura no se ofrece.
	var bano: Dictionary = e.puertas.bano
	verificar(area("bano_llave") == null, "sin la llave, la cerradura del baño no se ofrece")
	u.llave_en("nico")
	var llave_bano: Area3D = area("bano_llave")
	verificar(llave_bano != null, "con la llave, sí")
	var frente_bano := Vector3(centro_de(llave_bano).x, 0, -.12)
	verificar(cabe(frente_bano), "hay lugar entre el baño y el auto de Nico")
	visto = await mirar(frente_bano, centro_de(llave_bano))
	verificar(visto == llave_bano, "la cerradura del baño se alcanza desde afuera: %s" % id_de(visto))
	usar_e()
	verificar(bano.trabada, "queda con llave")
	j.usar(bano.area)
	await segundos(.6)
	verificar(not bano.abierta, "y con llave no abre")
	visto = await mirar(frente_bano, centro_de(llave_bano))
	usar_e()
	j.usar(bano.area)
	await segundos(.6)
	verificar(not bano.trabada and bano.abierta, "abierta con la llave, vuelve a abrir")
	verificar(area("bano_llave") == null, "con la puerta abierta no hay nada que cerrar con llave")
	j.usar(bano.area)
	await segundos(.6)
	u.llave_en("gancho")
	# El vidrio bajo de la puerta del frente: entero tapa; roto, se pasa por abajo del travesaño.
	var frente: Dictionary = e.puertas.frente
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var abajo := PhysicsRayQueryParameters3D.create(Vector3(0, .6, -3.2), Vector3(0, .6, -5.0), 1)
	var arriba := PhysicsRayQueryParameters3D.create(Vector3(0, 1.7, -3.2), Vector3(0, 1.7, -5.0), 1)
	verificar(not espacio.intersect_ray(abajo).is_empty() and frente.bajo.visible, "el paño de abajo está entero")
	verificar(area("vidrio_bajo") == null, "entero no ofrece nada")
	u.vidrio_bajo(true)
	await cuadros(3)
	verificar(e.vidrio_roto() and frente.astillas.visible and frente.piso_roto.visible, "roto: quedan las astillas")
	verificar(espacio.intersect_ray(abajo).is_empty(), "por abajo se pasa")
	verificar(not espacio.intersect_ray(arriba).is_empty(), "el paño de arriba sigue en su lugar")
	visto = await mirar(Vector3(0, 0, -2.9), centro_de(area("vidrio_bajo")))
	verificar(id_de(visto) == "vidrio_bajo", "el vidrio roto se mira desde adentro: %s" % id_de(visto))
	u.vidrio_bajo(false)
	await cuadros(3)
	verificar(not e.vidrio_roto() and not espacio.intersect_ray(abajo).is_empty(), "y se repone entero")
	# Los tres armarios del depósito: abren, y abierto no hay nada sólido entre la mano y lo de adentro.
	verificar(l.armarios.size() == 3, "hay tres armarios")
	for n in 3:
		var arm: Dictionary = l.armarios[n]
		# El tercero se abre parado un paso al costado: enfrente está la punta de la estantería.
		var frente_arm := Vector3(7.25, 0, minf(arm.boca.z, 3.75))
		verificar(cabe(frente_arm), "hay lugar frente al armario %d" % (n + 1))
		visto = await mirar(frente_arm, arm.boca + Vector3(-.25, .9, 0))
		verificar(visto == arm.area, "el armario %d se alcanza: %s" % [n + 1, id_de(visto)])
		var adentro := PhysicsRayQueryParameters3D.create(frente_arm + Vector3.UP * 1.5, arm.boca + Vector3.UP * .5, 1)
		verificar(not espacio.intersect_ray(adentro).is_empty(), "cerrado, el armario %d es sólido" % (n + 1))
		usar_e()
		await segundos(.5)
		await cuadros(2)
		verificar(arm.abierto and absf(arm.puerta.rotation.y) > 1.5, "el armario %d se abre" % (n + 1))
		verificar(espacio.intersect_ray(adentro).is_empty(), "abierto, se llega adentro del armario %d" % (n + 1))
		l.abrir_armario(n, false, false)
	verificar(l.armarios[2].puerta.get_node_or_null("Cinta") != null, "el tercero lleva la cinta de Rubén")
	paso_libre(
		[Vector3(6.4, 0, 2.6), Vector3(7.4, 0, 2.0), Vector3(7.9, 0, 2.0)], "del depósito a la puerta de servicio"
	)
	# La tecla del salón, detrás de la caja.
	var tecla_salon: Area3D = area("ut_luz_shop")
	verificar(tecla_salon != null, "está la tecla de los tubos del salón")
	visto = await mirar(Vector3(.6, 0, 3.9), centro_de(tecla_salon))
	verificar(visto == tecla_salon, "y se alcanza: %s" % id_de(visto))
	usar_e()
	verificar(not e.tubos_prendidos and not e.tubos_shop[0].foco.visible, "apaga los tubos")
	j.corriente.cortar("estacion")
	j.corriente.volver()
	verificar(not e.tubos_shop[0].foco.visible, "apagados a mano, la corriente que vuelve no los prende")
	usar_e()
	verificar(e.tubos_shop[0].foco.visible, "y la tecla los prende")
	j.tareas.reiniciar()
