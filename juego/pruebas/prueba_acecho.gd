extends "res://pruebas/arnes.gd"
## El acecho real (acecho.gd): el auto gris y lo que deja Julián. Es real: está en la capa de todos, lo
## ven las cámaras y queda en la partida.
## - El auto está armado y oculto desde la carga, sin patente y sin un solo foco: las ópticas son material.
## - Enfrente, con la brasa; no entra en el cuadro de la cámara del playón; si Nico cruza arranca sin luces,
##   deja las huellas y la colilla, y prende las luces lejos.
## - Cada evento cumple rastro(id) después de dejar(id), y sobrevive a guardar y retomar.
## - La guiñada y el flash no crean nada; con ventana, ninguno deja un cuadro de más de 60 ms.
const Acecho = preload("res://acecho.gd")
const Tramos = preload("res://tramos.gd")
const COSAS := ["auto_enfrente", "pisadas_sendero", "sobre_fotos", "volante"]
var a


func correr(segundos: float):
	for i in ceili(segundos / DT):
		a.avanzar(DT)


func mirar(punto: Vector3):
	var hacia: Vector3 = punto - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


func luces_del_auto() -> int:
	return a.auto().find_children("*", "Light3D", true, false).size()


func probar():
	await escena()
	await campana(j)
	a = j.acecho
	aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	contrato()
	await enfrente()
	rastros()
	# Con ventana sólo interesa el tirón de la guiñada y del flash: la retoma (que vuelve a cargar la
	# estación entera) se comprueba sin ventana.
	if DisplayServer.get_name() == "headless":
		await guardar_y_retomar()
	await guinada_y_flash()
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("ACECHO | errores=", fallos)
	quit(1 if fallos else 0)


func contrato():
	for id in Acecho.EVENTOS:
		ver(Tramos.existe(Acecho.EVENTOS[id][0]), "el tramo de %s existe" % id)
		ver(Acecho.EVENTOS[id][1] in ["llamada", "perro", "objeto", "tercero", "cinta"], "clase de rastro de " + id)
	var auto: Node3D = a.auto()
	ver(
		auto != null and auto.is_inside_tree() and not auto.visible,
		"el auto gris está en el árbol, oculto, desde la carga"
	)
	ver(auto.get_meta("modelo") == "noche" and auto.get_meta("patente") == "", "el sedán oscuro, sin patente")
	ver(luces_del_auto() == 0, "sin un solo foco: las ópticas son material que brilla")
	ver(auto.get_node("Casco").collision_layer == 0, "oculto no estorba")
	ver(not auto.get_node("Faros").visible, "con las luces apagadas")
	var brillan := 0
	for m: MeshInstance3D in auto.get_node("Faros").find_children("*", "MeshInstance3D", true, false):
		if m.material_override is BaseMaterial3D and m.material_override.emission_enabled:
			brillan += 1
	ver(brillan >= 4, "las ópticas existen y son emisivas: %d" % brillan)
	ver(
		a._luz.is_inside_tree() and not a._luz.visible and not a._luz.shadow_enabled,
		"el flash ya está en el árbol, apagado"
	)
	for id in COSAS:
		ver(a._cosas.has(id) and a._cosas[id].is_inside_tree() and not a._cosas[id].visible, id + " armado y oculto")
		ver(not a.rastro(id), "antes de dejarlo no hay rastro de " + id)
	ver(a.find_children("*", "Area3D", true, false).is_empty(), "sin zonas propias: las acciones son del día")
	ver(a.texto("volante") == "" and not a.accion("volante"), "no se queda con ninguna acción")
	# Todo en la capa de todos: lo real lo ve cualquier cámara.
	for m: GeometryInstance3D in a.find_children("*", "GeometryInstance3D", true, false):
		if m.layers & 1 == 0:
			ver(false, "algo del acecho no está en la capa de todos: " + str(m.get_path()))
			break


## El auto enfrente, del otro lado de la ruta.
func enfrente():
	d.ir("mie_noche", true)
	j.nico.position = Vector3(-3, 0, 1)
	var auto: Node3D = a.auto()
	a.banquina(true)
	ver(a.estado == "banquina" and auto.visible, "el auto está enfrente")
	ver(auto.position.distance_to(Acecho.ENFRENTE) < .01, "en la banquina del otro lado")
	ver(not auto.get_node("Faros").visible, "con las luces apagadas")
	ver(auto.get_node("Conductor").visible, "y alguien adentro")
	ver(auto.get_node("Casco").collision_layer == 1, "es sólido: está ahí")
	ver(d.datos.get("acecho_auto") == "banquina", "queda en la partida")
	# La brasa se aviva y se apaga.
	var brasa := {}
	for i in 200:
		a.avanzar(DT)
		brasa[a._brasa.visible] = true
	ver(brasa.size() == 2, "la brasa del cigarrillo va y viene")
	ver(a.estado == "banquina", "con Nico adentro del shop, se queda")
	# La cámara del playón no la toma.
	var lente: Camera3D = j.local.vistas_camara.CamaraPlaya.get_child(0)
	var punto := Acecho.ENFRENTE + Vector3.UP
	ver(lente.is_position_behind(punto) or not lente.is_position_in_frustum(punto), "no sale en el monitor")
	# Mirarlo de lejos suma: el día sabe cuánto hace que Nico lo mira.
	j.nico.position = Vector3(-9, 0, 2.5)
	mirar(punto)
	await physics_frame
	mirar(punto)
	var distancia: float = j.nico.position.distance_to(Acecho.ENFRENTE)
	ver(distancia > Acecho.HUYE, "desde el costado del shop no lo espanta: %.1f m" % distancia)
	correr(3.0)
	ver(a.mirado > 2.0, "cuenta lo que Nico lo mira: %.1f s" % a.mirado)
	mirar(Vector3(-6, 1.5, 30))
	var hasta: float = a.mirado
	correr(2.0)
	ver(is_equal_approx(a.mirado, hasta), "y si no lo mira, no")
	ver(not a.rastro("auto_enfrente"), "mientras está, todavía no dejó nada")
	# Nico cruza el playón: a veinticinco metros arranca, sin una luz.
	var avisos := []
	a.auto_se_fue.connect(func(): avisos.append("auto"))
	j.nico.position = Acecho.ENFRENTE + Vector3(3, 0, 24)
	a.avanzar(DT)
	ver(a.estado == "se_va", "arranca cuando Nico cruza")
	ver(avisos == ["auto"], "y le avisa al día, que es quien pide la música después")
	ver(not auto.get_node("Faros").visible, "sin prender las luces")
	ver(a.rastro("auto_enfrente"), "donde estuvo quedan las huellas y la colilla")
	ver(a._cosas.auto_enfrente.visible, "a la vista")
	ver(a.lugar("auto_enfrente").distance_to(Acecho.ENFRENTE) < 2.0, "en la banquina: " + str(a.lugar("auto_enfrente")))
	ver(j.sustos.hecho("auto_enfrente") and d.datos.sustos.auto_enfrente[2] == "real", "queda como susto real")
	ver(not d.datos.has("acecho_auto"), "el auto ya no figura enfrente")
	var a_oscuras := 0.0
	var con_luces := false
	var x_antes: float = auto.position.x
	for i in 1200:
		a.avanzar(DT)
		if a.estado == "":
			break
		if auto.get_node("Faros").visible:
			con_luces = true
		else:
			a_oscuras = Acecho.ENFRENTE.x - auto.position.x
		ver(luces_del_auto() == 0, "nunca un foco")
	ver(auto.position.x < x_antes - 100.0, "se va hacia el oeste")
	ver(a_oscuras > 95.0, "más de cien metros a oscuras: %.0f" % a_oscuras)
	ver(con_luces, "las prende lejos")
	ver(a.estado == "" and not auto.visible, "y ya no está")
	ver(
		auto.get_node("Casco").collision_layer == 0 and not auto.get_node("Faros").visible,
		"guardado, sin luces ni cuerpo"
	)
	# banquina(false) lo saca sin más (el cierre del día).
	j.nico.position = Vector3(-3, 0, 1)
	a.banquina(true)
	a.banquina(false)
	ver(a.estado == "" and not auto.visible and not d.datos.has("acecho_auto"), "el día lo puede sacar")


## Cada evento: después de dejar(id), rastro(id).
func rastros():
	for id in Acecho.EVENTOS:
		if id == "auto_enfrente":
			continue
		ver(not a.rastro(id), "sin dejarlo no hay rastro: " + id)
		a.dejar(id)
		ver(a.rastro(id), "dejar deja rastro: " + id)
		ver(j.sustos.hecho(id) and d.datos.sustos[id][2] == "real", "y queda como susto real: " + id)
	for id in COSAS:
		ver(a._cosas[id].visible, "la cosa está en el mundo: " + id)
		ver(a.lugar(id).is_finite(), "y se sabe dónde: " + id)
	ver(a.lugar("pregunto") == Vector3.INF, "lo que cuenta un tercero no tiene lugar")
	ver(a._pisadas.multimesh.visible_instance_count > 10, "pisadas de zapatilla en el sendero")
	ver(a.lugar("sobre_fotos").distance_to(j.mostrador.BANDEJA) < .1, "el sobre, en la bandeja de la ventanilla")
	ver(a.lugar("volante").distance_to(Vector3(3.0, 1.56, -10.735)) < .1, "el volante, en la columna del surtidor 2")
	# Dejarlo dos veces no lo anota dos veces.
	var cuando = d.datos.sustos.volante.duplicate()
	a.dejar("volante")
	ver(d.datos.sustos.volante == cuando, "uno por partida")
	# Un camino propio para las pisadas.
	var camino := [Vector3(-8, 0, 26), Vector3(-7, 0, 34), Vector3(-6, 0, 44)]
	a.dejar("pisadas_sendero", camino)
	ver(a.lugar("pisadas_sendero") == camino[0], "las pisadas van por donde dice el día")
	# Un rastro que no es del guion no existe.
	ver(not a.rastro("fantasma"), "un rastro que no existe no está")


## El rastro sobrevive a guardar y retomar; lo que Nico se llevó, no vuelve.
func guardar_y_retomar():
	a.retirar("volante")
	ver(not a.rastro("volante") and not a._cosas.volante.visible, "arrancado, el volante ya no está")
	ver(j.sustos.hecho("volante"), "pero pasó")
	a.banquina(true)
	d.guardar()
	ver(d.guardada(), "hay partida")
	await escena()
	await campana(j, true)
	a = j.acecho
	aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	for id in Acecho.EVENTOS:
		if id == "volante":
			continue
		ver(a.rastro(id), "al retomar sigue el rastro: " + id)
	for id in COSAS:
		ver(a._cosas[id].visible == (id != "volante"), "y la cosa en el mundo: " + id)
	ver(not a.rastro("volante"), "el volante arrancado no vuelve")
	ver(a.lugar("pisadas_sendero") == Vector3(-8, 0, 26), "las pisadas, por el mismo camino")
	ver(a.estado == "banquina" and a.auto().visible, "y el auto sigue enfrente")
	a.banquina(false)
	# reponer con una partida vacía: no queda nada.
	var guardados: Dictionary = d.datos.duplicate(true)
	d.datos.erase("acecho")
	a.reponer(d.datos)
	for id in COSAS:
		ver(not a._cosas[id].visible, "sin datos no hay cosa: " + id)
	d.datos = guardados
	a.reponer(d.datos)


## La guiñada del sábado y el flash del miércoles: nada se crea, y con ventana no hay tirón.
func guinada_y_flash():
	var con_ventana := DisplayServer.get_name() != "headless"
	d.ir("sab_apagon", true)
	j.nico.position = Vector3(0, 0, -5.5)
	mirar(Acecho.ENFRENTE + Vector3.UP)
	var nodos: int = a.find_children("*", "", true, false).size()
	var faros: Node3D = a.auto().get_node("Faros")
	if con_ventana:
		for i in 30:
			await process_frame
	var peor := 0.0
	var guinos := []
	a.guino.connect(func(): guinos.append(1))
	a.guinada()
	ver(a.auto().visible and faros.visible, "primera guiñada")
	var secuencia := [true]
	var t := Time.get_ticks_usec()
	for i in 40:
		if con_ventana:
			await process_frame
			peor = maxf(peor, (Time.get_ticks_usec() - t) / 1000.0)
			t = Time.get_ticks_usec()
		a.avanzar(DT)
		if faros.visible != secuencia[-1]:
			secuencia.append(faros.visible)
	ver(secuencia == [true, false, true, false], "prende, apaga, prende y queda a oscuras: " + str(secuencia))
	ver(luces_del_auto() == 0, "sin sumar un foco")
	ver(guinos.size() == 1, "avisa una vez, cuando terminó la segunda")
	ver(a.find_children("*", "", true, false).size() == nodos, "la guiñada no crea nodos")
	if con_ventana:
		ver(peor < 60.0, "la guiñada no deja un tirón: %.1f ms" % peor)
		print("ACECHO | guiñada, peor cuadro %.1f ms" % peor)
	a.reponer(d.datos)
	# El flash: la luz que ya estaba, una décima de segundo, y la foto queda anotada. De noche, en la
	# tranquerita, con Nico volviendo del monte.
	d.ir("mie_noche", true)
	d.datos.acecho.erase("flash")
	var punto := Vector3(6.0, 1.5, 12.0)
	j.nico.position = Vector3(6, 0, 9.5)
	mirar(punto)
	if con_ventana:
		for i in 10:
			await process_frame
	# Se prepara antes: la misma luz, sin que se vea, abriendo el alcance de a poco.
	t = Time.get_ticks_usec()
	peor = 0.0
	a.preparar_flash(punto)
	ver(a._luz.visible and a._luz.light_energy < .01 and a._luz.omni_range < 1.0, "se prepara sin que se note")
	var alcances := []
	for i in Acecho.PREPARA + 4:
		if con_ventana:
			await process_frame
			peor = maxf(peor, (Time.get_ticks_usec() - t) / 1000.0)
			t = Time.get_ticks_usec()
		a.avanzar(DT)
		if a._luz.visible:
			alcances.append(a._luz.omni_range)
	ver(alcances.size() >= Acecho.PREPARA - 1 and alcances[-1] > alcances[0] * 8.0, "abre el alcance de a poco")
	ver(not a._luz.visible, "y queda apagada")
	ver(is_equal_approx(a._luz.light_energy, Acecho.FLASH_ENERGIA), "con su energía de siempre para el destello")
	ver(not a.rastro("flash"), "preparar no es sacar la foto")
	if con_ventana:
		ver(peor < 60.0, "preparar el flash no deja un tirón: %.1f ms" % peor)
		print("ACECHO | preparar el flash, peor cuadro %.1f ms" % peor)
	t = Time.get_ticks_usec()
	peor = 0.0
	a.flash(punto)
	ver(a._luz.visible and a._luz.global_position.distance_to(punto) < .01, "el destello, donde se pidió")
	ver(a.rastro("flash"), "la foto existe: es la tercera del sobre")
	var prendido := 0.0
	for i in 20:
		if con_ventana:
			await process_frame
			peor = maxf(peor, (Time.get_ticks_usec() - t) / 1000.0)
			t = Time.get_ticks_usec()
		if a._luz.visible:
			prendido += DT
		a.avanzar(DT)
	ver(prendido > .05 and prendido < .16, "dura una décima de segundo: %.2f" % prendido)
	ver(not a._luz.visible, "y se apaga")
	ver(a.find_children("*", "", true, false).size() == nodos, "el flash no crea nodos")
	if con_ventana:
		ver(peor < 60.0, "el flash no deja un tirón: %.1f ms" % peor)
		print("ACECHO | flash, peor cuadro %.1f ms" % peor)
