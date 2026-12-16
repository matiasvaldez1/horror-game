extends SceneTree
## Una jornada de visitas sin adelantar sus movimientos. Incluye carga, diálogo, chapa y ambas salidas.
const Actores = preload("res://desvio_actores.gd")
const DT := 1.0 / 30
var fallos := 0
var j
var puesta


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://actores2_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func revisar(ok: bool, motivo: String):
	if not ok:
		printerr("FALLÓ ", motivo, " en ", puesta.etapa, " ", puesta.estado)
		fallos += 1


func pasar():
	j.gente._process(DT)
	puesta._process(DT)


func apuntar(pie: Vector3, punto: Vector3) -> String:
	j.nico.position = pie
	var dir := punto - (j.nico.cam.global_position as Vector3)
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	var a = j.nico.apuntar()
	return a.get_meta("id", "") if a else ""


func comprobar_rodeo(corte: float):
	puesta.fase("decision", true)
	j.nico.position = Vector3(.8, 0, 3.5)
	for k in 28:
		pasar()
	revisar(j.gente._actores.hombre.gesto == "ver_detras", "espía cuando Nico busca la planilla")
	for k in 98:
		pasar()
	revisar(is_same(j.gente._actores.hombre.mira, j.nico.cam), "vuelve a mirar a Nico")
	j.nico.position = Vector3(-1.44, 0, -2.92)
	puesta.presionar()
	for k in 125:
		pasar()
	puesta.rodear()
	var anterior: Vector3 = j.gente.posicion("hombre")
	var libre := true
	var llegada := 0.
	for k in 1250:
		if k == roundi(corte / DT):
			if corte > 10.:
				revisar(
					puesta.en_lateral and j.gente.posicion("hombre").distance_to(Actores.LATERAL) < .05,
					"espera junto a servicio"
				)
				revisar(not j.gente.ve(j.nico.cam.global_position, j.gente.cabeza_global("hombre")), "fuera de vista")
			puesta.fase("salida")
			revisar(puesta.estado == "vuelve", "vuelve sin desaparecer")
		if puesta.estado == "sube":
			break
		pasar()
		if puesta.en_lateral and llegada == 0.:
			llegada = k * DT
		var pie: Vector3 = j.gente.posicion("hombre")
		if anterior.distance_to(pie) < .16:
			continue
		if libre and not j.gente._pisable(anterior, pie):
			print("Obstáculo ", anterior, " -> ", pie)
			libre = false
		anterior = pie
	revisar(libre and puesta.estado == "sube", "llega al vehículo sin atravesar paredes")
	print("Rodeo ", corte, " llegada ", llegada)
	for k in 700:
		pasar()
	revisar(not puesta.auto_actual and not puesta.en_lateral, "termina el rodeo")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	puesta = Actores.new()
	j.mundo.add_child(puesta)
	puesta.montar(j)
	puesta.set_process(false)
	j.gente.set_process(false)
	j.nico.position = Vector3(-1.44, 0, -2.92)
	for id in [
		"manana",
		"pueblo",
		"regreso",
		"turno",
		"vial",
		"cartel",
		"relevo",
		"familia",
		"matrimonio",
		"clio",
		"ruben",
		"comprobar",
		"llamada",
		"buscar",
		"aviso",
		"amenaza",
		"decision",
		"salida",
		"amanecer"
	]:
		puesta.fase(id)
		var nombre: String = puesta.interlocutor()
		if nombre == "sergio":
			revisar(j.gente._actores.sergio.raiz.visible and puesta.listo(), "Sergio en el mostrador")
			continue
		if nombre == "":
			if id == "salida":
				for k in 1050:
					pasar()
			revisar(not puesta.auto_actual, "no quedan autos ni luces")
			continue
		if id == "familia":
			j.nico.position = j.playa.POS_DOS
			for k in 375:
				pasar()
			revisar(not puesta.listo() and puesta._bocina > 0, "frena y toca bocina")
			j.nico.position = Vector3(-1.44, 0, -2.92)
		var dur := 0.
		var max_entrada := 0.
		var vaiven := 0.
		for k in 1050:
			if puesta.listo():
				break
			pasar()
			if puesta.estado == "llega" and puesta.auto_actual.position.distance_to(j.playa.POS_DOS) < 4.:
				max_entrada = maxf(max_entrada, puesta._velocidad)
			if puesta._delfin:
				vaiven = maxf(vaiven, puesta._delfin.rotation.x)
			dur += DT
		revisar(max_entrada < 3.5, "frena antes del surtidor")
		revisar(not puesta._motor.playing, "apaga motor al llegar")
		if id == "clio":
			revisar(vaiven > .215, "el delfín oscila y golpea al bajar Mariana")
		if id == "amenaza":
			revisar(dur > 14. and puesta._destino().x < -1.8, "la camioneta tarda y el hombre espera al costado")
		await physics_frame
		await physics_frame
		print(id, " llegada ", dur, " conductor ", nombre, " en ", j.gente.posicion(nombre))
		revisar(
			puesta.listo() and j.gente.posicion(nombre).distance_to(puesta._destino()) < .22, "bajó y llegó al punto"
		)
		revisar(puesta.auto_actual.position.is_equal_approx(j.playa.POS_DOS), "al lado del pico")
		revisar(puesta.auto_actual.get_node("Casco").collision_layer == 1, "estacionado")
		if id in ["familia", "matrimonio"]:
			var grupo = puesta.auto_actual.get_node("Pasajeros")
			revisar(grupo.visible and grupo.get_child_count() >= 4, "acompañante en el asiento")
			for k in 186:
				pasar()
			if id == "familia":
				revisar(grupo.get_node("Nene").rotation.y > 1., "el nene ve que el padre lo saluda")
			revisar(j.gente._actores[nombre].mira is Vector3, "se fija en el acompañante")
		var anterior: Node3D = puesta.auto_actual
		puesta.fase(id)
		revisar(puesta.auto_actual == anterior, "la fase repetida no duplica")
		if id == "vial":
			var auto: Node3D = puesta.auto_actual
			var sello := false
			for rotulo in auto.get_node("Puerta").find_children("*", "Label3D", true, false):
				if rotulo.text == Actores.Copy.t("carteles.cantera"):
					sello = true
			revisar(sello, "La Unión sobre la hoja de la puerta")
			for lado in [-1, 1]:
				var chapa := auto.to_global(Vector3(0, .52, 2.13 * lado))
				var pie := auto.to_global(Vector3(0, 0, 3.4 * lado))
				var blanco := apuntar(pie, chapa)
				revisar(blanco == "desvio_chapa", "apuntar a patente " + blanco)
		if id in Actores.A_CARGAR:
			var blanco := apuntar(Vector3(3.08, 0, -8.3), Vector3(3.55, 1.24, -9.74))
			revisar(blanco == "surtidor2", "pico libre " + blanco)
			blanco = apuntar(Vector3(3.08, 0, -6.3), j.gente.cabeza_global(nombre))
			revisar(blanco == nombre, "puedo hablar en playa " + blanco)
		j.nico.position = Vector3(-1.44, 0, -2.92)
		if id in ["vial", "cartel", "amenaza", "decision"]:
			continue
		var doblar: bool = id in ["familia", "clio"]
		puesta.despedir(doblar)
		var ultimo := Vector3.ZERO
		dur = 0
		for k in 1050:
			if puesta.auto_actual == null:
				break
			ultimo = puesta.auto_actual.position
			pasar()
			dur += DT
		print(id, " salida ", dur, " al final en ", ultimo)
		revisar(not puesta.auto_actual and not j.gente._actores[nombre].raiz.visible, "salió")
		revisar(
			(
				(ultimo.x > 100. and absf(ultimo.z - 33.) < .5)
				if doblar
				else (ultimo.x < -84. if id == "ruben" else ultimo.x > 100.)
			),
			"tomó la dirección elegida"
		)
	# La indicación alternativa de los dos clientes que van a la escuela cruza el pueblo.
	for fila in [["familia", false], ["clio", false], ["matrimonio", true], ["aviso", true]]:
		puesta.fase(fila[0], true)
		puesta.despedir(fila[1])
		var paso_kiosco := false
		var paso_cantera := false
		var arranco := false
		for k in 1050:
			if not puesta.auto_actual:
				break
			if puesta.estado == "sale":
				arranco = true
				var pos: Vector3 = puesta.auto_actual.position
				paso_kiosco = paso_kiosco or pos.distance_to(Vector3(49, 0, 60)) < 1.
				paso_cantera = paso_cantera or pos.distance_to(Vector3(99, 0, 33)) < 1.
				if not puesta._motor.playing or puesta._motor.stream.loop_mode != AudioStreamWAV.LOOP_FORWARD:
					revisar(false, "motor continuo durante la salida")
					break
			pasar()
		revisar(arranco and not puesta.auto_actual, "completa salida alternativa")
		revisar(paso_cantera == fila[1] and paso_kiosco != fila[1], "toma el camino correcto")
	for id in Actores.VISITAS:
		puesta.fase(id, true)
		var noche: bool = id in ["amenaza", "decision"]
		revisar(puesta._capucha.visible == noche and puesta._piloto.visible == noche, "piloto bajo la lluvia")
		revisar(j.gente._actores.hombre.encapuchado == noche, "sombra sólo durante el asedio")
		if id == "amenaza":
			revisar(not puesta._piel.is_empty() and not puesta._gorra.visible, "sin piel iluminada ni gorra")
			revisar(not is_same(j.gente._actores.hombre.mira, j.nico.cam), "primero mira la planilla")
			for k in 82:
				pasar()
			revisar(is_same(j.gente._actores.hombre.mira, j.nico.cam), "levanta la vista")
		revisar(puesta.listo() and j.gente._actores[puesta.interlocutor()].raiz.visible, "retoma sin repetir llegada")
		revisar(not puesta.auto_actual.get_node("Faros").visible, "los faros no quedan encendidos")
	puesta.fase("decision", true)
	puesta.presionar()
	revisar(puesta.estado == "presiona" and not puesta.listo(), "se despega de la ventana")
	for k in 125:
		pasar()
	revisar(
		puesta.en_puerta and puesta.listo() and j.gente.posicion("hombre").distance_to(Actores.PUERTA) < .15,
		"golpea la puerta"
	)
	puesta.fase("salida")
	revisar(puesta.estado == "vuelve", "sale a pie si se juega de corrido")
	for k in 650:
		pasar()
	revisar(not puesta.auto_actual and not puesta.en_puerta, "se retira desde el frente")
	for corte in [1.4, 5.8, 12.]:
		comprobar_rodeo(corte)
	puesta.fase("salida", true)
	revisar(
		puesta.estado == "" and not puesta.auto_actual and not j.gente._actores.hombre.raiz.visible, "salida al retomar"
	)
	puesta.fase("amanecer", true)
	revisar(puesta.estado == "" and not puesta.auto_actual, "amanecer con el playón libre")
	puesta.fase("")
	revisar(not puesta.auto_actual and not puesta._chaleco.visible and not puesta._gorra.visible, "restaura vestuario")
	revisar(not j.gente._actores.hombre.encapuchado and not puesta._capucha.visible, "sin sombra al salir")
	for m in puesta._piel:
		revisar(m.material_override == j.gente._material, "recupera el material de día")
	print("ACTORES DESVÍO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
