extends "res://pruebas/arnes_dias.gd"
## Lo de Nico (cosas_nico.gd): el auto al costado del depósito, la mochila que va y viene entre el hombro
## y el armario, el celular de ella con la alarma que suena cuatro veces y calla, el baúl con sus tres
## estados y la pala, y las cubiertas tajeadas, que sobreviven a guardar y retomar.
var c
var sonadas := 0
var calladas := 0
var subidas := 0


func mirar_a(desde: Vector3, hacia: Vector3) -> CollisionObject3D:
	var n = j.nico
	n.position = Vector3(desde.x, .002, desde.z)
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (n.position + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.force_update_transform()
	j.blanco = n.apuntar(j.objetos.mano)
	return j.blanco


## Cuadros del motor: lo que se mueve con un tween (la puerta del armario) llega a su lugar.
func cuadros(n: int):
	for i in n:
		await process_frame


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


func conectar():
	c = j.cosas_nico
	sonadas = 0
	calladas = 0
	c.alarma_sono.connect(func(_vez: int): sonadas += 1)
	c.alarma_callo.connect(func(): calladas += 1)
	c.subio.connect(func(): subidas += 1)


func probar():
	await escena()
	await campana(j)
	soltar_pantallas()
	conectar()
	for n in 4:
		await physics_frame
	# 1. El auto: armado, a la vista de la Cámara 2 y sin pisar el paso a la puerta de servicio ni al baño.
	var auto: Node3D = c.auto()
	ver(
		auto != null and auto.is_inside_tree() and auto.get_node_or_null("Casco") != null, "el auto de Nico está armado"
	)
	ver(auto.get_meta("patente", "") == "CQM 482", "con su chapa")
	for sitio in ["Auto", "Servicio", "Baño", "Depósito"]:
		DiasDev.mover(j, sitio)
		await physics_frame
		ver(sobre_piso(), "Nico cabe en el sitio «%s» con el auto estacionado" % sitio)
	# La Cámara 2 mira el costado del depósito: tiene en cuadro la cola del auto y la rueda de ese lado.
	var lente: Camera3D = j.local.vistas_camara["CamaraCostado"].get_child(0)
	for punto in [Vector3(.6, .6, 1.5), Vector3(.83, .3, 1.36), Vector3(0, .95, 1.9)]:
		ver(
			lente.is_position_in_frustum(auto.global_transform * punto),
			"la Cámara 2 tiene en cuadro el punto %s del auto" % punto
		)
	ver(zona("baul") == null, "el baúl cerrado no ofrece nada")
	# 2. La mochila va y viene.
	ver(c.mochila_lugar() == "armario" and c.mochila.visible, "la mochila arranca en el armario")
	c.mochila_en("hombro")
	ver(
		c.mochila_lugar() == "hombro" and not c.mochila.visible and zona("mochila") == null,
		"al hombro no queda en el mundo"
	)
	ver(d.datos.get("nico_mochila") == "hombro", "y queda anotado en la partida")
	c.mochila_en("armario")
	ver(c.mochila.visible and zona("mochila") != null, "vuelve al armario")
	var boca: Vector3 = j.local.armarios[2].boca
	ver(c.mochila.global_position.distance_to(boca) < .3, "adentro del tercer armario")
	ver(j.local.armarios[2].puerta.get_node_or_null("Cinta") != null, "que lleva la cinta con el nombre tachado")
	# Con la puerta cerrada no se llega; abierta, sí, y cerrada la mochila dice que no.
	var frente := Vector3(7.2, 0, boca.z - .17)
	ver(
		str(mirar_a(frente, boca + Vector3(-.2, .3, 0)).get_meta("id", "")) == "armario_nico",
		"la puerta del armario tapa la mochila"
	)
	usar("armario_nico")
	await cuadros(16)
	ver(j.local.armarios[2].abierto, "el armario de Nico se abre")
	ver(
		mirar_a(frente, c.mochila.global_position + Vector3(-.14, .22, 0)) == zona("mochila"),
		"con el armario abierto se llega a la mochila"
	)
	ver(not c.celular.visible, "con el cierre puesto el teléfono no se ve")
	j.hud.aviso("")
	usar("mochila")
	ver(
		j.hud.texto.text == Copy.t("cosas.mochila.cerrada") and not c.mochila_abierta(),
		"la mochila cerrada: «La dejo cerrada.»"
	)
	# 3. La alarma: cuatro veces, una por minuto, y calla.
	c.alarma(true)
	ver(c.alarma_sonando() and sonadas == 0, "la alarma arranca")
	tiempo(1.0)
	ver(sonadas == 1, "suena enseguida: %d" % sonadas)
	tiempo(c.ALARMA_CADA * 3 + 1.0)
	ver(sonadas == 4 and c.alarma_sonando(), "a los tres minutos sonó cuatro veces: %d" % sonadas)
	tiempo(c.ALARMA_DURA + 1.0)
	ver(not c.alarma_sonando() and calladas == 1, "y calla sola")
	tiempo(c.ALARMA_CADA * 2)
	ver(sonadas == 4, "no vuelve a sonar: %d" % sonadas)
	# Abrir la tapa del teléfono (el día llama alarma(false)) la corta en la primera.
	c.alarma(true)
	tiempo(1.0)
	c.alarma(false)
	tiempo(c.ALARMA_CADA * 2)
	ver(sonadas == 5 and calladas == 2 and not c.alarma_sonando(), "cortada no sigue: %d" % sonadas)
	# 4. El celular de ella: en la mochila abierta, arriba del pañuelo; se agarra y se guarda.
	c.abrir_mochila()
	ver(
		c.mochila_abierta() and c.celular.visible and c.celular_cami() == "mochila",
		"con el cierre abierto se ve el teléfono"
	)
	ver(c.celular.get_meta("trama", false) and j.objetos.es_objeto(c.celular), "es un objeto de trama")
	ver(not c._fondo_mochila.visible, "la billetera y el llavero no se ven")
	var visto = mirar_a(frente, c.celular.global_position)
	ver(visto == c.celular, "se llega al teléfono con la mano: %s" % visto)
	j.usar(c.celular)
	tiempo(.3)
	ver(j.objetos.mano == c.celular and c.celular_cami() == "encima", "agarrado, Nico lo lleva encima")
	j.objetos.reiniciar()
	ver(c.celular_cami() == "encima", "reiniciar los objetos no toca lo que es de trama")
	c.celular_a("mochila")
	ver(j.objetos.mano == null and c.celular_cami() == "mochila" and c.celular.freeze, "vuelve a la mochila")
	c.celular_a("tajamar")
	ver(not c.celular.visible and c.celular_cami() == "tajamar", "tirado al tajamar no está más")
	c.celular_a("mochila")
	c.revelar()
	ver(c._fondo_mochila.visible, "el sábado salen la billetera y el llavero")
	c.revelar(false)
	c.abrir_mochila(false)
	# 5. El baúl: cerrado, entreabierto (se ve el mango), abierto; y la pala.
	ver(
		c.baul_estado() == "cerrado" and not c.pala_cuerpo.visible and c.pala() == "baul",
		"baúl cerrado, la pala adentro"
	)
	c.baul("entreabierto", false)
	ver(c.baul_estado() == "entreabierto" and zona("baul") != null, "entreabierto ofrece abrirlo")
	ver(c.pala_cuerpo.visible and c.pala_cuerpo.collision_layer == 0, "por la rendija se ve la pala y no se agarra")
	var cola: Vector3 = auto.global_transform * Vector3(0, 1.0, 2.0)
	var punta: Vector3 = c.pala_cuerpo.global_transform * Vector3(.57, 0, 0)
	ver(auto.to_local(punta).z > 2.0, "el mango asoma por atrás de la tapa: %s" % auto.to_local(punta))
	var parado: Vector3 = auto.global_transform * Vector3(0, 0, 2.9)
	ver(mirar_a(parado, cola) == zona("baul"), "desde atrás del auto se llega al baúl")
	usar("baul")
	tiempo(.6)
	ver(c.baul_estado() == "abierto" and c.pala_cuerpo.collision_layer != 0, "abierto, la pala se puede agarrar")
	visto = mirar_a(parado, c.pala_cuerpo.global_position)
	ver(visto == c.pala_cuerpo, "se llega a la pala con la mano: %s" % visto)
	j.usar(c.pala_cuerpo)
	tiempo(.3)
	ver(j.objetos.mano == c.pala_cuerpo and c.pala() == "encima", "con la pala en la mano")
	ver(zona("baul").get_meta("prompt") == Copy.t("cosas.baul.guardar_pala"), "el baúl ofrece guardarla")
	d.datos.fondo_tierra = "tapada"
	usar("baul")
	ver(j.objetos.mano == null and c.pala() == "usada" and c._tierra.visible, "vuelve al baúl con tierra fresca")
	d.datos.erase("fondo_tierra")
	usar("baul")
	tiempo(.6)
	ver(c.baul_estado() == "cerrado" and zona("baul") == null, "y el baúl se cierra")
	c.pala_a("baul")
	# 6. Subir al auto: sólo con la lista de cierre completa.
	var puerta: Vector3 = auto.global_transform * Vector3(-1.6, 0, -.48)
	ver(
		mirar_a(puerta, auto.global_transform * Vector3(-.9, 1.0, -.48)) == zona("auto_nico"),
		"se llega a la puerta del auto"
	)
	usar("auto_nico")
	ver(subidas == 0, "antes del cierre no se sube")
	j.tareas.abrir_cierre()
	usar("auto_nico")
	ver(subidas == 0, "con la lista a medias tampoco")
	for id in j.tareas.CIERRE:
		j.tareas.resolver(id)
	usar("auto_nico")
	ver(subidas == 1, "con todo cerrado, sube")
	j.tareas.reiniciar()
	# 7. Las cubiertas tajeadas sobreviven a guardar y retomar.
	var alto: float = auto.position.y
	c.tajear()
	ver(c.tajeado() and auto.position.y < alto - .03, "tajeado, el auto queda bajo")
	ver(c._tajos.size() == 4 and c._tajos.all(func(t): return t.visible), "con el tajo a la vista en las cuatro")
	usar("auto_nico")
	ver(subidas == 1, "y no se sube")
	c.baul("entreabierto", false)
	c.mochila_en("hombro")
	d.guardar()
	var antes: Dictionary = c.foto()
	await escena()
	ver(d.guardada(), "hay partida para continuar")
	await campana(j, true)
	soltar_pantallas()
	conectar()
	ver(c.tajeado() and c.auto().position.y < -.03, "retomada, el auto sigue tajeado")
	ver(c._tajos.all(func(t): return t.visible), "y los tajos siguen a la vista")
	ver(c.baul_estado() == "entreabierto" and c.mochila_lugar() == "hombro", "el baúl y la mochila, como quedaron")
	var despues: Dictionary = c.foto()
	for nombre in antes:
		ver(
			var_to_str(antes[nombre]) == var_to_str(despues[nombre]),
			"%s igual al retomar: %s / %s" % [nombre, antes[nombre], despues[nombre]]
		)
	# reponer() con otros datos lo deja sano: el estado sale sólo de los datos.
	c.reponer({})
	ver(not c.tajeado() or d.datos.get("auto_nico") == "tajeado", "los datos de la partida mandan")
	ver(
		is_zero_approx(c.auto().position.y) and not c._tajos[0].visible,
		"con datos sin tajo, el auto vuelve a estar sano"
	)
	d.reponer()
	ver(c.auto().position.y < -.03, "y con los de la partida, tajeado otra vez")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("COSAS DE NICO | errores=", fallos)
	quit(1 if fallos else 0)
