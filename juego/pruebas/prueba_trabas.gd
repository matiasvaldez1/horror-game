extends SceneTree
## Un jugador despistado recorre la noche: salta a cada tramo del panel F1, se queda quieto,
## se va a otro lado y no hace lo esperado. Ningún paso puede quedar mudo: o la historia
## sigue sola, o la pista vuelve y escala. Las esperas del cruce tienen salida por tiempo.
const Copy = preload("res://copy.gd")
const DesvioDev = preload("res://medicion/desvio_dev.gd")
const DT := 1.0 / 10.0
# Segundos que un jugador perdido aguanta sin ninguna pista nueva en pantalla.
const SIN_PISTA := 100.0
# Lo que tarda como máximo la madrugada en seguir sola, del cruce al fijo.
const NOCHE_MAX := 420.0
const LEJOS := Vector3(46.5, 0, 66.0)
var j
var d
var h
var fallos := 0
var vistos := {}
var veces := {}
var mudo := 0.0
var peor_mudo := 0.0
var _antes := 0.0
var peor_total := 0.0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://trabas_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", texto, "  ", d.fase, " / ", d.paso, "  ", j.ui.modo, " ", j.lectura)


## El reloj del juego sin dibujar: lo que esté registrado en turno.tick (personas, autos, el director,
## los avisos). Un sistema que no se registró no corre acá ni en el juego.
func tiempo(s: float):
	for n in ceili(s / DT):
		j.tick(DT)
		mirar_aviso()


## Un aviso nuevo, o el mismo que vuelve a aparecer, cuenta como pista.
func mirar_aviso():
	var texto: String = j.hud.texto.text
	var tiempo_aviso: float = j.hud.tiempo
	if texto != "" and (tiempo_aviso > _antes + .5 or not vistos.has(texto)):
		vistos[texto] = true
		veces[texto] = veces.get(texto, 0) + 1
		mudo = 0.0
	else:
		mudo += DT
		peor_mudo = maxf(peor_mudo, mudo)
		peor_total = maxf(peor_total, peor_mudo)
	_antes = tiempo_aviso


func olvidar():
	vistos.clear()
	veces.clear()
	mudo = 0.0
	peor_mudo = 0.0


## Lo que haría alguien sin idea: diálogos abiertos se cierran eligiendo lo primero, papeles se bajan.
func soltar_pantallas():
	if j.lectura != "":
		j.cerrar()
	for i in 6:
		if j.ui.modo != "dialogo":
			break
		j.ui.aceptada.emit(0)
	if j.ui.modo == "corte":
		d.seguir()


func usar(id: String):
	soltar_pantallas()
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			j.blanco = a
			j.pista()
			j.usar(a)
			return
	ver(false, "no hay zona " + id)


func saltar(i: int):
	soltar_pantallas()
	# Como el botón del panel: lo hecho en otro salto no cuenta para este.
	j.objetos.reiniciar()
	j.mate.reiniciar()
	j.tareas.reiniciar()
	DesvioDev.iniciar(j, i, true, false)
	soltar_pantallas()
	olvidar()


## Quieto, después lejos, después de vuelta. Devuelve si el paso cambió solo.
func despistado(fila: Array) -> bool:
	var inicio: String = d.fase + "/" + d.paso
	var meta_inicial: String = d.meta()
	ver(meta_inicial != "", "objetivo vacío al llegar a " + fila[2])
	tiempo(70)
	soltar_pantallas()
	var meta_media: String = d.meta()
	j.nico.position = LEJOS
	j.vecinos._alrededor(j.nico.position)
	tiempo(70)
	soltar_pantallas()
	var cambio: bool = d.fase + "/" + d.paso != inicio or d.final != ""
	if not cambio:
		ver(d.meta() != "", "objetivo vacío tras esperar en " + fila[2])
		ver(vistos.size() >= 2, "menos de dos pistas en " + fila[2] + ": " + str(vistos.keys()))
		ver(
			peor_mudo <= SIN_PISTA or d.fase in ["amenaza", "decision", "salida"],
			"%s sin pista %.0f s" % [fila[2], peor_mudo]
		)
		if d.paso in d.CON_PISTAS:
			ver(meta_media != meta_inicial, "la pista no escala en " + fila[2])
	print(
		(
			"%-12s %-22s pistas=%d  mudo=%.0fs  %s"
			% [fila[2], inicio, vistos.size(), peor_mudo, "siguió solo" if cambio else "espera al jugador"]
		)
	)
	return cambio


## El que toca todo lo que tiene cerca, en cualquier orden, sin leer nada. Después
## se queda quieto: el objetivo no puede quedar vacío y la pista tiene que volver.
func manoseo(i: int):
	saltar(i)
	var fila: Array = DesvioDev.ESCENAS[i]
	var zonas := []
	for a in get_nodes_in_group("interactivos"):
		if a.is_inside_tree() and a.collision_layer != 0 and a.global_position.distance_to(j.nico.position) < 9.:
			zonas.append(a)
	zonas.sort_custom(func(x, y): return str(x.get_meta("id", "")) < str(y.get_meta("id", "")))
	var tocadas := 0
	for a in zonas:
		if not is_instance_valid(a) or not a.is_inside_tree() or a.collision_layer == 0:
			continue
		soltar_pantallas()
		j.blanco = a
		j.pista()
		j.usar(a)
		tocadas += 1
		tiempo(.5)
	if j.objetos.mano:
		j.objetos.soltar(false)
	soltar_pantallas()
	olvidar()
	tiempo(90)
	soltar_pantallas()
	ver(d.final != "" or d.meta() != "", "objetivo vacío después de tocar todo en " + fila[2])
	ver(d.final != "" or vistos.size() >= 1, "sin pista después de tocar todo en " + fila[2])
	print("%-12s tocó %d  ->  %s/%s" % [fila[2], tocadas, d.fase, d.paso])


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	d = j.desvio
	h = j.historia
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	d.empezar(false, true)
	d.seguir()
	# 1. Cada tramo del panel, con alguien que no hace nada útil.
	for i in DesvioDev.ESCENAS.size():
		var fila: Array = DesvioDev.ESCENAS[i]
		saltar(i)
		ver(d.fase == fila[0] and d.paso == fila[1], "salto a " + fila[2])
		despistado(fila)
		# En el turno la pista baja a la tarea concreta, no repite el título de la lista.
		if fila[1] == "limpiar":
			ver(vistos.has(Copy.t("libreta.bolsas")), "el turno nombra la próxima tarea")
	# 2. El tramo del bug: la flecha enderezada sin mirar las huellas, y Nico lejos de todo.
	saltar(DesvioDev.ESCENAS.find(["comprobar", "revisar", "Desvío", "Cruce"]))
	usar("desvio_cartel")
	if j.ui.modo == "dialogo":
		j.ui.aceptada.emit(0)
	ver(d.paso == "luces" and not d.datos.get("huella", false), "la flecha ya no espera las huellas")
	d.ronda()
	ver(j.hud.parrafo.text.contains(Copy.t("cruce.objetivo_buscar_huellas")), "las huellas quedan como opcionales")
	j.cerrar()
	j.nico.position = LEJOS
	var espera := 0.0
	while d.fase == "comprobar" and espera < NOCHE_MAX:
		tiempo(5)
		espera += 5
	ver(d.fase == "llamada", "el fijo suena aunque Nico no vuelva (%.0f s)" % espera)
	print("Cruce lejos  -> llamada en %.0f s" % espera)
	# 3. Vuelve, pero se queda mirando el auto y nunca toca nada.
	saltar(DesvioDev.ESCENAS.find(["comprobar", "luces", "Luces", "Cruce"]))
	j.nico.position = Vector3(1.2, 0, -3.2)
	j.nico.rotation.y = atan2(-(j.playa.POS_DOS.x - 1.2), -(j.playa.POS_DOS.z + 3.2))
	j.nico.cam.rotation.x = 0.0
	espera = 0.0
	var pasos := {}
	while d.fase == "comprobar" and espera < NOCHE_MAX:
		tiempo(1)
		soltar_pantallas()
		pasos[d.paso] = true
		espera += 1
	ver(d.fase == "llamada", "mirando el auto la noche sigue (%.0f s)" % espera)
	ver(
		pasos.has("planilla_noche") and pasos.has("afuera") and pasos.has("monitor_noche"),
		"pasos del auto " + str(pasos.keys())
	)
	ver(not d.vigilia.auto.visible, "el auto se fue rodando")
	print("Mirando      -> llamada en %.0f s  %s" % [espera, pasos.keys()])
	# 4. Sin ir al cruce nunca: las luces llegan igual.
	saltar(DesvioDev.ESCENAS.find(["comprobar", "revisar", "Desvío", "Cruce"]))
	j.nico.position = Vector3(-2.9, 0, 1)
	tiempo(d.vigilia.TOPE.revisar + 1)
	ver(d.paso in ["luces", "planilla_noche"], "las luces llegan sin ir al cruce")
	# 5. Medir los tanques: la pista dice dónde y Sergio lo repite.
	saltar(DesvioDev.ESCENAS.find(["relevo", "tanques", "Tanques", "Depósito"]))
	ver(d.meta().contains(Copy.t("relevo.pista_medicion").left(12)), "la pista dice dónde están las tapas")
	tiempo(150)
	ver(vistos.has(Copy.t("relevo.sergio_tapas")), "Sergio indica las tapas")
	usar("boca_super")
	ver(
		j.tareas.medidas.size() == 1 and d.meta() == Copy.t("relevo.falta_tanque", {"tanque": "gasoil"}),
		"nombra el tanque que falta"
	)
	usar("boca_gasoil")
	ver(d.meta() == Copy.t("venta.pista_planilla"), "después de medir, la planilla azul")
	usar("planilla")
	tiempo(1)
	ver(j.tareas.hecho.tanques and d.paso == "anotar_chata", "planilla de tanques completa")
	# 6. El sobre de las fotos: Sergio dice dónde está si Nico no lo encuentra.
	saltar(0)
	usar("sergio")
	soltar_pantallas()
	ver(d.paso == "sobre", "Sergio pide el favor")
	olvidar()
	tiempo(150)
	ver(vistos.has(Copy.t("encargo.sergio_sobre")), "Sergio indica el sobre")
	# 7. Parado justo donde estaciona la familia: la bocina y el aviso se repiten.
	saltar(DesvioDev.ESCENAS.find(["relevo", "tanques", "Tanques", "Depósito"]))
	j.tareas.dar_por_hechas(["tanques"])
	d.ir("familia", "cliente")
	j.nico.position = Vector3(5.6, 0, -9.0)
	tiempo(60)
	ver(veces.get(Copy.t("visita.correrse"), 0) >= 2, "se repite que hay que correrse")
	j.nico.position = Vector3(-1.44, 0, -2.9)
	for n in 40:
		if d.elenco.listo():
			break
		tiempo(1)
	ver(d.elenco.listo(), "la familia estaciona cuando Nico se corre")
	# 8. Toca todo lo que tiene a mano en los tramos con más cosas cerca.
	for fila in [
		["manana", "sergio", "Sergio", "Sergio"],
		["turno", "limpiar", "Tareas", "Caja"],
		["relevo", "tanques", "Tanques", "Depósito"],
		["comprobar", "luces", "Luces", "Cruce"],
		["llamada", "atender", "Llamada", "Teléfono"],
	]:
		manoseo(DesvioDev.ESCENAS.find(fila))
	print("Peor silencio sin pista: %.0f s" % peor_total)
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("TRABAS | errores=", fallos)
	quit(1 if fallos else 0)
