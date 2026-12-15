extends SceneTree
## Guardado automático y «Retomar». Los cuatro puntos (después del relevo, después del descanso, antes de
## las 03:12 y a las 03:29) se cargan desde una escena recién abierta, como al volver a abrir el juego, y
## la historia se termina desde cada uno. También se sale a la portada en momentos críticos (duda, golpes,
## refugio, en pleno diálogo y en los carteles del final) y se retoma, y se cargan los archivos fijos de la
## 0.9 y la 1.0 de pruebas/datos/. Se ejecuta con --script res://pruebas/prueba_guardado.gd
const Copy = preload("res://copy.gd")
const Piloto = preload("res://pruebas/piloto.gd")
var fallos := 0
var j
var h
var piloto
var archivo := "user://prueba_guardado_%d.cfg" % OS.get_process_id()
var ritmo := "user://prueba_guardado_ritmo_%d.csv" % OS.get_process_id()
var ajustes := "user://prueba_guardado_ajustes_%d.cfg" % OS.get_process_id()
## Copia de cada punto automático a medida que se guarda: {punto: ruta}.
var copias := {}


func _initialize():
	set_meta(&"tn_partida", archivo)
	set_meta(&"tn_ritmo", ritmo)
	set_meta(&"tn_archivo_ajustes", ajustes)
	call_deferred("ejecutar")


func revisar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  etapa=", h.etapa if h else "", "  menú=", j.ui.modo if j else "")


func abrir():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	tomar(current_scene)


func tomar(juego):
	j = juego
	h = j.historia
	piloto.usar(j)


## «Volver al título» de la pausa: recarga la escena entera, como el juego de verdad.
func salir():
	var viejo: int = j.get_instance_id()
	j.salir(true)
	for k in 900:
		await process_frame
		var c := current_scene
		if c and c.get_instance_id() != viejo and c.is_node_ready():
			break
	await physics_frame
	await physics_frame
	tomar(current_scene)
	revisar(j.ui.modo == "inicio", "vuelve a la portada")


func leer() -> ConfigFile:
	var d := ConfigFile.new()
	if d.load(archivo) != OK:
		return null
	return d


func punto() -> String:
	var d := leer()
	return str(d.get_value("partida", "punto", "")) if d else ""


## Guarda una copia de cada punto nuevo que aparece en el archivo.
func anotar_puntos() -> bool:
	var p := punto()
	if p != "" and not copias.has(p):
		var copia := "user://prueba_guardado_%d_%s.cfg" % [OS.get_process_id(), p]
		DirAccess.copy_absolute(ProjectSettings.globalize_path(archivo), ProjectSettings.globalize_path(copia))
		copias[p] = copia
		print("  punto guardado: ", p, " a las ", leer().get_value("partida", "hora", ""))
	return false


func hasta(etapa: String, limite := 2400.0) -> bool:
	var ok: bool = await piloto.correr(func(): return anotar_puntos() or h.etapa == etapa, limite)
	revisar(ok and h.etapa == etapa, "el piloto llega a " + etapa + " (trabado en '" + piloto.trabado + "')")
	return ok


func al_final(nombre: String):
	var ok: bool = await piloto.correr(func(): return anotar_puntos() or j.ui.modo == "final", 2400.0)
	revisar(ok and j.ui.modo == "final", "la historia termina en " + nombre + " (trabado en '" + piloto.trabado + "')")
	revisar(h.final_nombre == Copy.t("final." + nombre + ".nombre"), "final " + nombre + ": " + h.final_nombre)
	revisar(not FileAccess.file_exists(archivo), "terminada la noche no queda nada para retomar")


## Elige «Retomar a las <hora>» en la portada y espera el cartel.
func retomar(hora: String):
	var texto := Copy.t("portada.retomar", {"hora": hora})
	var i: int = j.ui.opciones.find(texto)
	revisar(i >= 0, "la portada ofrece «" + texto + "»: " + str(j.ui.opciones))
	if i < 0:
		return
	h.responder(i)
	for k in 3:
		await physics_frame
	revisar(h.activo and not h.ensayo, "retomar arranca la historia")


func visible(id: String) -> bool:
	return j.gente._actores[id].raiz.visible


## Lo que vuelve del archivo y no se duplica: lo vendido, la lista, lo que ya pasó y quién está.
func sin_duplicados(datos: ConfigFile, quienes: Array):
	var n := {}
	for clave in datos.get_section_keys("noche"):
		n[clave] = datos.get_value("noche", clave)
	var vendidos: Array = n.get("mostrador", {}).get("vendidos", [])
	revisar(
		j.mostrador.vendidos.size() == vendidos.size(),
		"lo vendido no se duplica: %s / %s" % [j.mostrador.vendidos, vendidos]
	)
	var hechas := 0
	for v in n.get("tareas", {}).get("hecho", {}).values():
		if v:
			hechas += 1
	revisar(j.tareas.cuantas() == hechas, "la lista vuelve igual: %d / %d" % [j.tareas.cuantas(), hechas])
	var hechos: Array = n.get("inquietud", {}).get("hechos", [])
	revisar(
		j.inquietud.hechos.size() == hechos.size(),
		"la inquietud no repite lo que ya pasó: %s / %s" % [j.inquietud.hechos.keys(), hechos]
	)
	for id in ["sergio", "mariana", "hombre", "ruben", "cliente"]:
		revisar(visible(id) == (id in quienes), "%s %s al retomar" % [id, "a la vista" if id in quienes else "no está"])
	revisar(j.objetos.mano == null, "Nico retoma con las manos libres")
	var banderas: Dictionary = n.get("banderas", {})
	for b in banderas:
		revisar(h.get(b) == banderas[b], "la bandera %s vuelve: %s / %s" % [b, h.get(b), banderas[b]])


func instalar(origen: String):
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(origen), ProjectSettings.globalize_path(archivo))


func ejecutar():
	Engine.time_scale = 4.0
	piloto = Piloto.new(self)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	await abrir()

	# --- Archivos fijos de versiones anteriores: se migran explícitamente y retoman a las 03:12.
	for version in ["0.9", "1.0"]:
		instalar("res://pruebas/datos/turno02_" + version + ".cfg")
		await salir()
		var original := ConfigFile.new()
		original.load("res://pruebas/datos/turno02_" + version + ".cfg")
		revisar(not original.has_section("partida"), "el archivo de la " + version + " no tiene versión")
		await retomar("03:12")
		revisar(h.etapa == "partida" and j.hud.reloj.text == "03:12", "la " + version + " retoma a las 03:12")
		revisar(h.programada == (version == "1.0"), "la alarma de la " + version)
		revisar(h.charla_viaje == (version == "1.0"), "la charla con Mariana de la " + version)
		revisar(j.gomeria.pista == (version == "1.0"), "la pista de la gomería de la " + version)
		revisar(j.tareas.cuantas() == 4, "la lista entera de la " + version)
		revisar(j.mostrador.vendidos.size() == 2, "lo vendido de la " + version + ": " + str(j.mostrador.vendidos))
		revisar(j.inquietud.hechos.has("radio") and j.inquietud.vistos.has("f100_ida"), "la inquietud de la " + version)
		var jugado: float = 1234.5 if version == "1.0" else 987.0
		revisar(h.jugado >= jugado and h.jugado < jugado + 5.0, "el tiempo jugado de la %s: %.1f" % [version, h.jugado])
		var migrado = h.leer_partida()
		revisar(
			migrado != null and int(migrado.get_value("partida", "version", 0)) == h.GUARDADO,
			"la " + version + " se migra a la versión nueva"
		)
		revisar(migrado != null and migrado.get_value("partida", "juego", "") == version, "se reconoce la " + version)
	# La 1.0 se juega hasta el final.
	piloto.ruta = "amanecer"
	await al_final("amanecer")

	# --- Un archivo de una versión futura o roto se descarta con un aviso, sin trabar la portada.
	for contenido in ['[partida]\nversion=99\npunto="espera"\n', "esto no es un cfg {{{"]:
		var f := FileAccess.open(archivo, FileAccess.WRITE)
		f.store_string(contenido)
		f.close()
		await salir()
		revisar(h.descartado, "se descarta el guardado que no se entiende")
		revisar(not FileAccess.file_exists(archivo), "el archivo descartado se borra")
		revisar(not j.ui.opciones.any(func(o): return o.begins_with("Retomar")), "sin opción de retomar")

	# --- La noche de corrido, desde la portada, saliendo y retomando en los momentos críticos.
	for f in copias.values():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	copias.clear()
	h.responder(j.ui.opciones.find(Copy.t("portada.empezar_historia")))
	piloto.ruta = "amanecer"
	await hasta("tareas")
	revisar(copias.has("turno") and copias.has("tareas"), "se guardan el relevo y el descanso: " + str(copias.keys()))
	revisar(h.programada, "la alarma quedó programada antes del descanso")
	var datos := leer()
	var hora: String = datos.get_value("partida", "hora", "")
	revisar(hora == "01:52", "el punto del descanso es a las 01:52: " + hora)
	await salir()
	await retomar(hora)
	revisar(h.etapa == "tareas" and j.ui.modo == "corte", "el cartel muestra la hora al retomar")
	sin_duplicados(datos, [])
	revisar(j.playa._estado == "descanso", "el Renault sigue en el descanso")
	revisar(j.local.visor.text == "30,00", "la venta de Mariana sigue cobrada")

	h.charla_hermana = true
	h.ofreci_fijo = true
	await hasta("duda")
	revisar(copias.has("salto"), "se guarda antes de las 03:12")
	await salir()
	await retomar("03:12")
	revisar(h.charla_hermana and h.ofreci_fijo, "recuerda la charla de la ventanilla a las 03:12")
	revisar(h.etapa == "partida", "salir en la duda retoma a las 03:12")

	await hasta("golpes")
	revisar(copias.has("espera") and punto() == "espera", "se guarda a las 03:29, antes de los golpes")
	datos = leer()
	await salir()
	await retomar("03:29")
	revisar(h.charla_hermana and h.ofreci_fijo, "recuerda la charla de la ventanilla a las 03:29")
	revisar(h.etapa == "espera" and j.hud.reloj.text == "03:29", "salir en los golpes retoma a las 03:29")
	sin_duplicados(datos, ["hombre", "mariana"])

	await hasta("refugio")
	await salir()
	await retomar("03:29")
	revisar(h.etapa == "espera", "salir en el refugio retoma a las 03:29")

	# En pleno diálogo: Mariana en el depósito.
	var ok: bool = await piloto.correr(func(): return h.pendiente == "protegida" and j.ui.modo == "dialogo", 600.0)
	revisar(ok, "llega a la charla del refugio")
	await salir()
	revisar(j.ui.modo == "inicio" and h.pendiente == "", "la charla no sigue en la portada")
	await retomar("03:29")
	revisar(h.etapa == "espera" and h.pendiente == "", "salir en pleno diálogo retoma sin la charla a medias")

	# En los carteles del final.
	ok = await piloto.correr(func(): return h.etapa == "fin" and j.ui.modo == "corte", 900.0)
	revisar(ok, "llega a los carteles del final")
	revisar(not FileAccess.file_exists(archivo), "el final borra el punto de reanudación")
	await salir()
	revisar(not j.ui.opciones.any(func(o): return o.begins_with("Retomar")), "después del final no se ofrece retomar")

	# --- Cada punto automático se carga y la historia se termina desde ahí.
	for caso in [
		["turno", "amanecer", []],
		["tareas", "seguir", []],
		["salto", "seguir", []],
		["espera", "seguir", ["hombre", "mariana"]]
	]:
		if not copias.has(caso[0]):
			revisar(false, "falta el punto " + caso[0])
			continue
		instalar(copias[caso[0]])
		datos = leer()
		await salir()
		await retomar(datos.get_value("partida", "hora", ""))
		print("  retomado ", caso[0], " -> ", h.etapa, " ", j.hud.reloj.text)
		revisar(h.etapa == ("partida" if caso[0] == "salto" else caso[0]), "retomar " + caso[0])
		if caso[0] != "salto":
			sin_duplicados(datos, caso[2])
		piloto.ruta = caso[1]
		await al_final(caso[1])

	for f in copias.values() + [archivo, ritmo, ajustes]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	Engine.time_scale = 1.0
	await j.apagar_audio_de_prueba()
	print("GUARDADO | juego %.0f s | fallos %d" % [piloto.corrido, fallos])
	quit(1 if fallos else 0)
