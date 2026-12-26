extends SceneTree
## Recorrido del viernes 17 con ventana: un jugador de guion entra por el panel al principio del día y lo
## juega entero con entrada real (las teclas llegan por Input.parse_input_event; camina manteniendo la tecla
## de avanzar y apunta la mirada a lo que va a usar), sacando capturas en cada beat.
## Desde la raíz:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/recorrido_viernes.gd -- --salida /tmp/viernes [--calidad Alta|Baja]
## Opciones: --ritmo 4 (corre el reloj del juego cuatro veces más rápido: la duración que informa es la de
## juego), --perfil enfrenta | evade | mixto (lo decidido hasta el jueves; con «evade» el sobre trae cinco copias).
## No reemplaza a una persona: no se pierde, no duda y no lee. Lo que no pudo hacer caminando o mirando
## queda contado al final («atajos» y «miras»): ahí salta al punto o usa la zona sin apuntarla.
const Copy = preload("res://copy.gd")
const DiasDev = preload("res://medicion/dias_dev.gd")
const Viernes = preload("res://dia_viernes.gd")
## Por dónde se camina: la puerta del frente (el vano va de x -0,73 a 0,73), la vuelta al mostrador por la
## punta este, la caja y el rodeo del edificio por el este hasta el auto.
const AFUERA := Vector3(0, 0, -5.6)
const ADENTRO := Vector3(0, 0, -2.9)
const VUELTA := [Vector3(2.7, 0, .4), Vector3(2.7, 0, 3.6)]
const SALE := [Vector3(2.7, 0, 3.6), Vector3(2.7, 0, .4), Vector3(0, 0, -2.9)]
const CAJA := Vector3(-.16, 0, 3.72)
const AL_AUTO := [Vector3(8.5, 0, -6.0), Vector3(13.4, 0, -4.8), Vector3(13.4, 0, 4.4), Vector3(13.2, 0, 6.3)]
const DEL_AUTO := [Vector3(13.2, 0, 6.3), Vector3(13.4, 0, 4.4), Vector3(13.4, 0, -4.8)]
## Segundos que se queda leyendo cada pantalla del hilo, cada cara de una copia y cada tramo de la lista
## de cierre que no camina: es lo que tardaría alguien, puesto a ojo.
const LEE_HILO := 12.0
const LEE_COPIA := 3.5
const CAMINA_LISTA := 12.0
var salida := "/tmp/viernes"
var ritmo := 1.0
var perfil := "mixto"
var calidad := ""
var j
var d
var fotos := 0
var atajos: Array = []
var miras: Array = []
var notas: Array = []
var fallos := 0


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("El recorrido necesita ventana")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		match args[i]:
			"--salida":
				salida = args[i + 1]
			"--ritmo":
				ritmo = maxf(1.0, float(args[i + 1]))
			"--perfil":
				perfil = args[i + 1]
			"--calidad":
				calidad = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://recorrido_viernes_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func nota(texto: String):
	notas.append("%5.1f min  %s  %s" % [d.h.jugado / 60.0, j.hud.reloj.text, texto])
	print(notas[-1])


func falla(texto: String):
	fallos += 1
	printerr("FALLÓ ", texto, "  (", d.fase, " / ", d.paso, ")")


func foto(nombre: String):
	fotos += 1
	for i in 3:
		await process_frame
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty() or imagen.save_png(salida.path_join("%02d_%s.png" % [fotos, nombre])) != OK:
		falla("captura " + nombre)


func espera(segundos: float):
	await create_timer(segundos).timeout


func hasta(cond: Callable, tope: float, que: String) -> bool:
	var fin: float = d.h.jugado + tope
	while not cond.call() and d.h.jugado < fin:
		await process_frame
	if not cond.call():
		falla("no llegó: " + que)
	return cond.call()


func pulsar(k: Key, apretada: bool):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apretada
	Input.parse_input_event(e)


func tecla(k: Key):
	pulsar(k, true)
	await process_frame
	await process_frame
	pulsar(k, false)
	await process_frame


func clic_derecho():
	for apretado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_RIGHT
		e.pressed = apretado
		e.position = Vector2(576, 324)
		Input.parse_input_event(e)
		await process_frame


func mirar(a: Vector3):
	var hacia: Vector3 = a - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


func metros(p: Vector3) -> float:
	var n: Vector3 = j.nico.position
	return Vector2(n.x - p.x, n.z - p.z).length()


## Camina hasta cada punto manteniendo la tecla de avanzar. Si algo lo traba, salta al punto y lo anota.
func andar(puntos: Array):
	for p: Vector3 in puntos:
		var tope: float = d.h.jugado + metros(p) / 1.15 + 3.5
		pulsar(KEY_W, true)
		while metros(p) > .4 and d.h.jugado < tope and j.ui.modo == "" and j.lectura == "":
			mirar(Vector3(p.x, j.nico.cam.global_position.y, p.z))
			await process_frame
		pulsar(KEY_W, false)
		if j.ui.modo != "" or j.lectura != "":
			return
		if metros(p) > .8:
			atajos.append("%s / %s → %s" % [d.fase, d.paso, p])
			j.nico.position = Vector3(p.x, j.nico.position.y, p.z)
			j.nico.velocity = Vector3.ZERO
		await process_frame


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


func centro(a: Area3D) -> Vector3:
	if a.get_child_count() > 0 and a.get_child(0) is CollisionShape3D:
		return a.get_child(0).global_position
	return a.global_position


## Mira la zona y aprieta la tecla de usar. Si la mirada no le pega, la usa igual y lo anota.
func usar(id: String) -> bool:
	var a := zona(id)
	if a == null:
		falla("no hay zona " + id)
		return false
	mirar(centro(a))
	for i in 4:
		await process_frame
	if j.blanco == a:
		await tecla(KEY_E)
	else:
		miras.append("%s / %s → %s" % [d.fase, d.paso, id])
		j.usar(a)
	await process_frame
	return true


func puerta(id: String, abierta := true):
	if j.edificio.puertas[id].abierta != abierta:
		j.accion_puerta(id)
		await espera(.8)


## Espera la línea, la deja terminar de escribirse y elige la respuesta con su número.
func responder(i: int, que: String, captura := ""):
	if not await hasta(func(): return j.ui.modo == "dialogo", 45.0, que):
		return
	await hasta(func(): return not j.ui.escribiendo, 30.0, que + " (texto)")
	await espera(.6)
	if captura != "":
		await foto(captura)
	if i in j.ui.tachadas:
		falla(que + ": la respuesta %d está tachada" % i)
		return
	await tecla((KEY_1 + i) as Key)
	await espera(.3)


func ejecutar():
	create_timer(1500.0, true, false, true).timeout.connect(func(): quit(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	process_frame.connect(_despausar)
	while j.carga:
		await process_frame
	d = j.desvio
	j.poner_pausa(false)
	if calidad != "":
		j.ajustes.calidad(calidad)
	await d.empezar(false, true)
	d.seguir()
	var fila := 0
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == "vie_turno" and DiasDev.ESCENAS[i][1] == "sergio":
			fila = i
	DiasDev.iniciar(j, fila, perfil)
	d.h.jugado = 0.0
	Engine.time_scale = ritmo
	await espera(1.0)
	await turno()
	await sola()
	await sobre()
	await cubiertas()
	await volante()
	await surtidor()
	await lista()
	await mensajes()
	await cierre()
	Engine.time_scale = 1.0
	var minutos: float = d.h.jugado / 60.0
	var resumen := PackedStringArray(notas)
	resumen.append("")
	resumen.append("Duración de juego: %.1f min   Perfil: %s   Ritmo: x%.0f" % [minutos, perfil, ritmo])
	resumen.append("Atajos (saltó al punto): %d   %s" % [atajos.size(), "  ·  ".join(atajos)])
	resumen.append("Miras (usó la zona sin apuntarla): %d   %s" % [miras.size(), "  ·  ".join(miras)])
	resumen.append("Fallos: %d" % fallos)
	var f := FileAccess.open(salida.path_join("recorrido.txt"), FileAccess.WRITE)
	f.store_string("\n".join(resumen) + "\n")
	f.close()
	print("\n".join(resumen.slice(notas.size())))
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(clave)
		for sufijo in ["", ".tmp", ".dias"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	quit(1 if fallos else 0)


# --- 18:00 ------------------------------------------------------------------


func turno():
	nota("llega: la tele prendida, Sergio en la caja")
	await foto("llegada")
	# Del auto a la puerta del frente, rodeando el edificio por el este.
	await andar([Vector3(13.4, 0, 4.4), Vector3(13.4, 0, -4.8), Vector3(8.5, 0, -6.0), AFUERA])
	await puerta("frente")
	await andar([ADENTRO])
	mirar(j.tele.LUGAR)
	await espera(.7)
	await foto("tele_placa")
	await andar([Vector3(.9, 0, -.5)])
	mirar(j.gente.cabeza_global("sergio"))
	await espera(2.5)
	await foto("sergio_de_espaldas")
	await responder(1, "¿Vos qué día llegaste?", "sergio_pregunta")
	await responder(0, "Por nada. Por saber.")
	if d.datos.get("jue_sergio", "") == Viernes.JUE_BUSCAN:
		await responder(0, "¿Y la chica del verano?")
	await responder(0, "la línea del padre", "sergio_padre")
	nota("Sergio habló sin mirarlo: " + str(j.gente._actores.sergio.mira == null))
	# Los tres mensajes.
	await hasta(func(): return d.bandeja.estado(Viernes.SMS[2]) != "", 20.0, "los tres mensajes")
	await espera(1.5)
	await foto("tres_mensajes")
	await tecla(KEY_C)
	await espera(.6)
	await tecla(KEY_E)
	await espera(.5)
	await foto("bandeja")
	await tecla(KEY_E)
	await espera(.8)
	await foto("seguis_siendo_mi_hijo")
	await tecla(KEY_E)
	await espera(.5)
	await foto("fui_yo_tachada")
	# Baja dos veces: la tachada se saltea sola.
	await tecla(KEY_DOWN)
	await tecla(KEY_DOWN)
	nota("con dos abajo desde la primera queda en la %d (la tercera está tachada)" % (j.celular.seleccion + 1))
	j.celular.seleccion = 1
	await tecla(KEY_E)
	await espera(1.2)
	await tecla(KEY_C)
	nota("le contestó a la madre: " + d._dia.madre())
	# Doña Irma.
	await hasta(func(): return d.paso == "irma", 20.0, "doña Irma")
	await andar([Vector3(-.3, 0, -2.7)])
	mirar(Viernes.PUERTA_IRMA + Vector3.UP * 1.3)
	await responder(0, "doña Irma cuenta lo del perro", "irma_perro")
	await responder(0 if d.decision("noticia") == "escucho" else 1, "igualita a la del noticiero", "irma_es_ella")
	if d.decision("noticia") == "escucho":
		await responder(0, "¿Y vos sabés algo, Nico?")
	await responder(0, "doña Irma se va")
	nota("doña Irma: " + str(d.datos.get("vie_irma")))
	mirar(j.gente.posicion(Viernes.IRMA) + Vector3.UP * 1.2)
	await espera(2.0)
	await foto("irma_se_va")
	await hasta(func(): return d.fase == "vie_sola", 40.0, "Sergio se va")


# --- 20:15 ------------------------------------------------------------------


func sola():
	await espera(1.2)
	mirar(j.gente.cabeza_global("sergio"))
	await foto("hoy_cerras_vos")
	await hasta(func(): return d.paso == "camionero", 45.0, "queda solo")
	await andar(VUELTA + [CAJA])
	nota("solo: campo sonoro " + j.sonido.campo.estado(j))
	await hasta(func(): return d.elenco.estado == "espera", 90.0, "el camionero espera")
	await puerta("frente")
	await andar(SALE + [AFUERA, Vector3(2.6, 0, -8.5)])
	await espera(.5)
	await foto("camionero")
	await usar("surtidor2")
	await espera(4.0)
	await foto("cargando")
	await hasta(func(): return d._dia._sub in ["se_va", "fue"], 20.0, "termina de cargar")
	await andar([AFUERA, ADENTRO, Vector3(.6, 0, -1.4)])
	await hasta(func(): return d.fase == "vie_fotos", 70.0, "el último rato normal termina")


# --- 21:40 ------------------------------------------------------------------


func sobre():
	nota("un golpe en la ventanilla; el sobre: " + str(j.acecho.rastro("sobre_fotos")))
	await andar([Vector3(1.44, 0, -2.5)])
	mirar(j.acecho.BANDEJA)
	await espera(.8)
	await foto("sobre_en_la_bandeja")
	await usar("bandeja")
	await espera(.8)
	var visor = d._dia.visor
	if not visor.abierta:
		falla("el visor de las copias no abrió")
		return
	var total: int = visor.hojas.size()
	for n in total:
		await foto("copia_%d" % (n + 1))
		if n == 1:
			await clic_derecho()
			await espera(.5)
			await foto("copia_2_cerca")
			await clic_derecho()
		await espera(LEE_COPIA)
		await tecla(KEY_E)
		await espera(.7)
		await foto("copia_%d_reverso" % (n + 1))
		await espera(LEE_COPIA)
		await tecla(KEY_E)
		await espera(.7)
	nota(
		(
			"copias vistas: %d de %d; el sobre sigue en la bandeja: %s"
			% [d.datos.get("vie_copias", 0), total, j.acecho.rastro("sobre_fotos")]
		)
	)
	await hasta(func(): return d.paso == "cubiertas", 10.0, "siguen las cubiertas")


func cubiertas():
	await andar(VUELTA + [Vector3(-.35, 0, 3.45)])
	mirar(Vector3(-.35, 1.74, 4.4))
	await hasta(func(): return d._dia._sub == "julian", 30.0, "el siseo")
	await espera(1.0)
	await foto("monitor_camara_2")
	await usar("monitor")
	await espera(1.5)
	await foto("camara_2_julian")
	await espera(2.5)
	await tecla(KEY_E)
	nota("lo vio en la Cámara 2: " + str(d.datos.get("vie_vio_julian", false)))
	# Sale a ver el auto: por el frente y rodeando por el este.
	await puerta("frente")
	await andar(SALE + [AFUERA] + AL_AUTO + [Vector3(10.0, 0, 6.3), Vector3(9.9, 0, 4.8)])
	nota("al llegar al auto, Julián a la vista: " + str(j.gente._actores[Viernes.JULIAN].raiz.visible))
	mirar(j.cosas_nico.AUTO + Vector3(-.6, .3, -1.2))
	await espera(1.2)
	await foto("las_cuatro_cubiertas")
	await hasta(func(): return d.paso == "volante", 15.0, "sigue el volante")


func volante():
	await andar([Vector3(10.0, 0, 6.3)] + DEL_AUTO + [Vector3(8.6, 0, -7.4), Vector3(4.6, 0, -9.5)])
	nota("el volante: pista «%s»" % d._dia.pista())
	mirar(j.local.VOLANTE)
	await espera(.8)
	await foto("volante_en_la_columna")
	await andar([Vector3(4.35, 0, -10.55)])
	await usar("volante")
	await espera(.8)
	await foto("volante_fotocopia")
	await clic_derecho()
	await espera(.5)
	await foto("volante_en_limpio")
	await tecla(KEY_Q)
	await espera(.5)
	nota("volante: " + str(d.datos.get("volante")) + ", leído: " + str(d.datos.get("vie_volante_leido", false)))


func surtidor():
	# Vuelve a la caja, de espaldas al playón.
	await andar([Vector3(2.0, 0, -7.0), AFUERA, ADENTRO] + VUELTA + [CAJA])
	mirar(Vector3(-.5, 1.3, 6.0))
	await hasta(func(): return d.paso == "surtidor", 10.0, "el paso del surtidor")
	if not await hasta(func(): return j.culpa.activa() == Viernes.CULPA, 100.0, "ella junto al surtidor"):
		return
	nota("apareció sin que la mirara; música vedada: " + str(j.musica.vedada))
	await espera(1.5)
	mirar(Viernes.CAMILA + Vector3.UP * 1.3)
	await espera(1.5)
	await foto("junto_al_surtidor_desde_la_caja")
	mirar(Vector3(-.35, 1.74, 4.4))
	await espera(1.2)
	await foto("monitor_playon_vacio")
	# De la caja no se la oye: la frase es desde la vidriera.
	await andar([Vector3(2.7, 0, 3.6), Vector3(2.7, 0, .4), Vector3(1.4, 0, -2.6)])
	mirar(Viernes.CAMILA + Vector3.UP * 1.3)
	await hasta(func(): return d.datos.get("vie_camila_hablo", false), 14.0, "«Dejá la puerta abierta.»")
	await espera(.4)
	await foto("deja_la_puerta_abierta")
	nota("perro: %s, %s" % [j.perro.tarea, j.perro.estado])
	# Sale a verla de cerca.
	await puerta("frente")
	await andar(SALE + [AFUERA, Vector3(7.4, 0, -5.4)])
	mirar(Viernes.CAMILA + Vector3.UP * 1.3)
	await espera(.6)
	await foto("junto_al_surtidor_desde_afuera")
	await andar([Vector3(6.4, 0, -7.2)])
	mirar(Viernes.CAMILA + Vector3.UP * 1.3)
	await espera(.4)
	await foto("no_hay_nadie")
	await espera(.9)
	await foto("el_tubo_parpadea")
	nota(
		(
			"de cerca no hay nadie: %s; el tubo, anotado: %s"
			% [j.culpa.activa() == "", str(d.datos.sustos.get("tubo_surtidor"))]
		)
	)
	await andar([AFUERA, ADENTRO] + VUELTA + [CAJA])
	await hasta(func(): return d.fase == "vie_mensajes", 20.0, "las once")


# --- 23:00 ------------------------------------------------------------------


## Los cinco renglones. Entre uno y otro salta de punto en punto (son los puntos de prueba_tareas): lo que
## se camina y se apunta de verdad es cada renglón.
func lista():
	mirar(j.tareas.LISTA_CIERRE)
	await espera(1.0)
	await foto("lista_de_cierre")
	for renglon in [
		[Vector3(-.16, .02, 3.72), "caja"],
		[Vector3(.6, .02, 3.9), "ut_luz_shop"],
		[Vector3(.4, .02, 3.9), "gancho"],
		[Vector3(11.5, .02, -.12), "bano_llave"],
		[Vector3(7.6, .02, 2.45), "servicio_pasador"],
		[Vector3(.4, .02, 3.9), "gancho"]
	]:
		await espera(CAMINA_LISTA)
		j.nico.position = renglon[0]
		j.nico.velocity = Vector3.ZERO
		await espera(.4)
		await usar(renglon[1])
		# El candado y la llave del baño se trabajan manteniendo la tecla.
		var fin: float = d.h.jugado + 8.0
		while d.paso == "lista" and renglon[1] in ["bano_llave", "servicio_pasador"] and d.h.jugado < fin:
			var falta: Array = j.tareas.faltan_cierre()
			if not ("bano" in falta if renglon[1] == "bano_llave" else "candado" in falta):
				break
			await usar(renglon[1])
			await espera(.5)
		await espera(.8)
	nota("lista de cierre: falta %s" % str(j.tareas.faltan_cierre()))
	await foto("tubos_apagados")


func mensajes():
	var c = j.celular
	if not await hasta(func(): return c.abierto and c.modo == "opciones", 12.0, "el Nokio sube solo"):
		return
	nota("el Nokio subió solo; sentado: " + j.descanso.silla)
	await espera(.8)
	await foto("nokio_sube_solo")
	await tecla(KEY_E)
	await espera(.8)
	var hoja = j.hud.lector
	if not hoja.abierta:
		falla("la hoja de lectura no abrió")
		return
	var pagina := 0
	var corte := -1
	while hoja.abierta and hoja.como == "hilo" and hoja.desplazamiento < hoja._tope() - .5 and pagina < 60:
		pagina += 1
		await foto("hilo_%02d" % pagina)
		await espera(LEE_HILO)
		await tecla(KEY_E)
		await espera(.4)
		if corte < 0 and d.decision("mensajes_cami") == "abrio":
			corte = pagina
			nota("pasó el SMS del 6/11 en la pantalla %d: mensajes_cami = abrio" % pagina)
	await foto("hilo_fin")
	nota("hilo leído en %d pantallas; se ofrece la casilla: %s" % [pagina, hoja.pie_accion != ""])
	await espera(2.5)
	await tecla(KEY_E)
	await espera(1.5)
	var n := 0
	while hoja.abierta and hoja.como == "casilla" and n < 40:
		n += 1
		if n % 3 == 1:
			await foto("casilla_%02d" % n)
		await espera(2.0)
	await hasta(func(): return d.paso == "cerrar", 20.0, "el teléfono se guarda")
	await espera(2.0)
	await foto("lo_escribi_yo")
	nota("casilla: %s; decisión: %s" % [str(d.datos.get("vie_casilla")), d.decision("mensajes_cami")])


# --- 23:40 ------------------------------------------------------------------


func cierre():
	await tecla(KEY_SPACE)
	await espera(1.2)
	# Al depósito por la mochila (salta a la puerta del armario) y de ahí a pie, por el frente.
	# El punto de entrada al depósito mira a la puerta de servicio. Ir de frente
	# al tercer armario para que el lateral del segundo no tape la mochila.
	var boca: Vector3 = j.local.armarios[2].boca
	j.nico.position = Vector3(7.2, .02, boca.z - .17)
	j.nico.velocity = Vector3.ZERO
	await espera(.5)
	await usar("armario_nico")
	await espera(.8)
	await foto("armario")
	await usar("mochila")
	await espera(.8)
	nota("mochila: " + j.cosas_nico.mochila_lugar() + " · aviso: " + j.hud.texto.text)
	await espera(CAMINA_LISTA)
	j.nico.position = ADENTRO + Vector3.UP * .02
	await puerta("frente")
	await andar([AFUERA, Vector3(-1.0, 0, -11.0)])
	await foto("sale_caminando")
	await andar([Vector3(-1.0, 0, -16.4)])
	await hasta(func(): return j.ui.modo == "corte", 8.0, "el día funde")
	nota("cierre: " + str(d._dia.cierre()))
	await hasta(func(): return j.ui.relato_listo, 90.0, "el pensamiento de cierre")
	await foto("pensamiento_de_cierre")


## Otra ventana que toma el foco pausa el juego (turno.gd): el recorrido lo despausa en cada cuadro en vez de
## quedarse colgado esperando un reloj que no corre.
func _despausar():
	if j and j.pausa:
		j.poner_pausa(false)
