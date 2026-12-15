extends SceneTree
## El cierre temprano y la pausa no saltean ni repiten la pasada frente al vidrio. Mide en tiempo del
## circuito (no en cuadros): pasa igual sin ventana, con --fixed-fps 30 y con ventana.
## Además: la vista directa queda vacía mientras el monitor muestra a la figura, la puerta de chapa deja
## su marca en la historia y la etapa del monitor sigue sin mirar el CRT.
var fallos := 0
## Segundos reales que puede tardar cada pasada antes de darla por trabada.
const TOPE_REAL := 90.0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr(detalle)


## La figura no se dibuja en la cámara de Nico: ninguna de sus mallas comparte capa con lo que ve.
func invisible_para(j, cam: Camera3D) -> bool:
	var raiz: Node3D = j.gente._actores["mariana"].raiz
	if not raiz.visible:
		return true
	for m: GeometryInstance3D in raiz.find_children("*", "GeometryInstance3D", true, false):
		if m.is_visible_in_tree() and (m.layers & cam.cull_mask) != 0:
			return false
	return true


func ejecutar():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://prueba_circuito_%s_%d.cfg" % [clave, OS.get_process_id()])
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.historia.ritmo = ""
	j.historia.jugar()
	j.historia.activo = true
	var c = j.circuito
	var h = j.historia
	var cam: Camera3D = j.nico.cam
	var grafica := DisplayServer.get_name() != "headless"
	for abierta in [false, true]:
		var chapa: Dictionary = j.edificio.puertas.servicio
		h.cambio("monitor")
		j.nico.position = Vector3(7.28, 0, 2.12)
		cam.look_at(chapa.area.global_position)
		await physics_frame
		await physics_frame
		verificar(j.blanco == chapa.area, "no se puede apuntar a la chapa desde el depósito")
		if abierta:
			var tecla := InputEventKey.new()
			tecla.keycode = KEY_E
			tecla.pressed = true
			j._input(tecla)
			tecla.pressed = false
			j._input(tecla)
			await create_timer(.6).timeout
			verificar(is_equal_approx(chapa.hoja.position.x, h.RENDIJA), "la hoja no se entreabre")
			verificar(chapa.hoja.position.x < .51, "Nico podría salir de la estación")
		verificar(chapa.abierta == abierta, "la interacción no deja la chapa como se esperaba")
		h.accion("monitor")
		var vivo: Array[Dictionary] = []
		var emitidos := {}
		var demoras: Array[float] = []
		var vacia := 0
		var en_cuadro := 0
		if grafica:
			verificar(c.salida != null and j.local._senal.get_shader_parameter("cam") == c.salida, "sin señal diferida")
		verificar(c.activo, "falta la figura")
		j.lectura = "monitor"
		j.poner_pausa(true)
		var inicio: float = c.tiempo
		for i in 6:
			await process_frame
		verificar(c.tiempo == inicio, "el video avanza en pausa")
		j.poner_pausa(false)
		var tope := Time.get_ticks_msec() + TOPE_REAL * 1000.0
		var fotos := [0.7, 3.7, 5.2, 7.2, 10.0]
		while c.tiempo < 12.1 and Time.get_ticks_msec() < tope:
			await process_frame
			# Nico desde la caja mira el vidrio, hacia donde está la figura de verdad.
			var donde: Vector3 = j.gente.cabeza_global("mariana")
			if j.gente._actores["mariana"].raiz.visible and donde.z < -3.0:
				j.nico.position = Vector3(1.2, 0, -2.6)
				cam.look_at(donde)
				if cam.is_position_in_frustum(donde):
					en_cuadro += 1
					vacia += int(invisible_para(j, cam))
			if c.salida and j.local._elapsed == 0.0:
				RenderingServer.force_draw(false)
				# Comparar los píxeles del material del monitor con el viewport, sin consultar la cola interna.
				var directo: Image = j.local._crt.get_texture().get_image()
				vivo.append({"t": c.tiempo, "firma": hash(directo.get_data())})
				if c.tiempo >= 3.5:
					var imagen: Image = j.local._senal.get_shader_parameter("cam").get_image()
					var firma := hash(imagen.get_data())
					emitidos[firma] = true
					var demora := -1.0
					for muestra in vivo:
						var edad: float = c.tiempo - muestra.t
						if muestra.firma == firma and absf(edad - 3.2) < absf(demora - 3.2):
							demora = edad
					demoras.append(demora)
					verificar(demora >= 2.99 and demora <= 3.6, "demora de señal fuera de rango %s" % demora)
			if j.pausa:
				j.poner_pausa(false)
			if abierta and c.salida and not fotos.is_empty() and c.tiempo >= fotos.front():
				var nombre := str(fotos.pop_front())
				print(nombre, " ", j.gente.posicion("mariana"), " cuadros ", c.en_cola())
				c.salida.get_image().save_png("/tmp/monitor_" + nombre + ".png")
				j.local._crt.get_texture().get_image().save_png("/tmp/vivo_" + nombre + ".png")
			verificar(c.en_cola() <= c.LUGARES, "la cinta crece: %d cuadros" % c.en_cola())
			if c.tiempo > 2.0 and not abierta:
				j.lectura = ""
			if not c.activo:
				break
		print("Circuito · puerta %s · t=%.2f · figura en cuadro %d, vacía %d" % [abierta, c.tiempo, en_cuadro, vacia])
		verificar(c.tiempo >= 7.5 or not c.activo, "la pasada no terminó a tiempo (t=%.2f)" % c.tiempo)
		verificar(en_cuadro > 10 and vacia == en_cuadro, "la figura se ve en vivo por el vidrio")
		if grafica:
			print(
				"Señal ",
				demoras.size(),
				" muestras, ",
				emitidos.size(),
				" distintas, ",
				demoras.min(),
				" a ",
				demoras.max(),
				" s"
			)
			verificar(demoras.size() >= 20 and emitidos.size() >= 4, "señal congelada o sin muestras")
		verificar(c.llego and c.salio, "recorrido incompleto")
		verificar(c.activo == abierta, "monitor cerrado o abierto")
		verificar(
			j.historia.marcas_ritmo.any(func(m): return m[3] == ("camara:abierta" if abierta else "camara:cerrada")),
			"falta eco"
		)
		verificar(h.camara_puerta == ("abierta" if abierta else "cerrada"), "marca de la cámara " + h.camara_puerta)
		verificar(c.barro.is_empty() != abierta, "barro en el umbral solo con la chapa abierta")
		j.lectura = ""
		await process_frame
		await process_frame
		if grafica:
			verificar(j.local._senal.get_shader_parameter("cam") == j.local._crt.get_texture(), "no vuelve al vivo")
		verificar(not c.activo and c.en_cola() == 0, "quedaron cuadros")
		verificar(j.gente._actores["mariana"].capa_sola == 0, "la figura no vuelve a su capa")
	# Con la chapa abierta, Nico ve el barro desde el depósito una sola vez.
	j.nico.position = Vector3(6.6, 0, 2.0)
	await physics_frame
	cam.look_at(c.UMBRAL)
	await physics_frame
	await physics_frame
	verificar(c.barro_visto, "Nico no nota el barro del umbral")
	h.cambio("visita")
	h.avanzar(.01)
	verificar(not h.abierta("servicio") and j.edificio.puertas.servicio.moviendo, "no empezó a cerrar")
	# Contestar durante el cierre por viento no debe dejar a Mariana atravesando la chapa.
	h.cambio("golpes")
	h.accion("servicio")
	h.responder(0)
	await create_timer(1.3).timeout
	verificar(h.abierta("servicio") and j.edificio.puertas.servicio.hoja.position.x > 1.0, "Mariana no puede entrar")
	# Sin mirar el CRT: dos insistencias del mundo y la etapa sigue sola.
	j.nico.position = Vector3(-1.0, 0, 3.6)
	cam.look_at(Vector3(-1.0, 1.0, 6.0))
	h.cambio("monitor")
	for i in 120:
		h.avanzar(1.0)
		if h.etapa != "monitor":
			break
	verificar(h.monitor_avisos == 2, "insistencias del monitor: %d" % h.monitor_avisos)
	verificar(h.etapa == "regresa" and h.reloj == 0.0, "la etapa del monitor no sigue sola: " + h.etapa)
	h.cambio("monitor")
	# Mirar el playón directo por el vidrio también alcanza.
	j.nico.position = Vector3(-.5, 0, -2.4)
	await physics_frame
	cam.look_at(Vector3(-.5, 1.4, -9.0))
	await physics_frame
	verificar(h.mira_playon(), "no cuenta mirar el playón por el vidrio")
	for i in 4:
		h.avanzar(.75)
	verificar(h.etapa == "regresa", "mirar el playón no destraba el monitor: " + h.etapa)
	h.cambio("visita")
	await process_frame
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		if FileAccess.file_exists(get_meta(clave)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(clave)))
	print("CIRCUITO | fallos ", fallos)
	quit(int(fallos > 0))
