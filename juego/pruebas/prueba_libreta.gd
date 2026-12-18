extends SceneTree
## Probar entradas reales del turno. El ratón no tiene que arrojar el objeto ni cerrar el mapa al tocar una pestaña.
const Copy = preload("res://copy.gd")
var fallos := 0
var j


func _initialize():
	# Pendiente con dueño: el paquete la entrega rehecha. Mientras tanto corre contra El Desvío.
	print(
		"PENDIENTE nokio: rehacer sobre la libreta de la campaña nueva (renglón tachado, Conversaciones por día y hora); por ahora prueba la de El Desvío"
	)
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://libreta_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", texto)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func clic(p: Vector2, boton := MOUSE_BUTTON_LEFT):
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = boton
	e.pressed = true
	j._input(e)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	var d = j.desvio
	var l = j.libreta
	d.empezar(false, true)
	d.seguir()
	tecla(KEY_TAB)
	ver(l.visible and j.lectura == "ronda" and not j.hud.hoja.visible, "tab abre pendientes")
	clic(l._pestana(1).get_center())
	ver(j.lectura == "diario" and l.apuntes(d).size() == 1, "sin adelantar la historia")
	tecla(KEY_RIGHT)
	ver(j.lectura == "desvio_mapa" and d.mapa.visible and not d.mapa.almuerzo, "mapa sin revelar almuerzo")
	tecla(KEY_LEFT)
	ver(j.lectura == "diario" and not d.mapa.visible, "volver del mapa")
	tecla(KEY_TAB)
	ver(j.lectura == "" and not l.visible and j.hud.parrafo.visible, "restaurar HUD")
	d.ir("regreso", "libro", true)
	tecla(KEY_M)
	ver(d.mapa.almuerzo, "destino opcional en regreso")
	clic(l._pestana(0).get_center())
	ver(j.lectura == "ronda" and not d.mapa.visible and l.visible, "volver del mapa con mouse")
	d.datos.almorzo = true
	clic(l._pestana(2).get_center())
	ver(not d.mapa.almuerzo, "almuerzo tachado")
	clic(l.SALIR.get_center())
	ver(j.lectura == "" and not d.mapa.visible and not l.visible, "cerrar croquis")
	d.ir("turno", "limpiar", true)
	j.tareas.dar_por_hechas(["basura"])
	d.ronda()
	ver("[x]" in str(l.paginas) and "[ ]" in str(l.paginas), "tildes por estado")
	tecla(KEY_ESCAPE)
	ver(not j.pausa and not l.visible, "escape cierra sin pausar")
	d.ir("amanecer", "firmar", true)
	d.datos.merge(
		{
			"pregunto_chata": true,
			"cabina": true,
			"promesa_mama": true,
			"libro": true,
			"repuesto": true,
			"verifico": true,
			"solo": false,
			"anotada": true,
			"familia": true,
			"matrimonio": false,
			"nombre": true,
			"ruben": false,
			"cinta": true,
			"patrulla": true,
			"testigo": true
		},
		true
	)
	d.ruta.corregido = true
	d.ruta.recogido = true
	j.tareas.dar_por_hechas(["trapear"])
	ver(l.apuntes(d).size() == 24, "hasta 24 notas")
	ver(
		Copy.t("libreta.dos") in str(l.apuntes(d)) and not Copy.t("libreta.solo") in str(l.apuntes(d)),
		"sólo una respuesta"
	)
	for escala in [.9, 1., 1.2, 1.35]:
		j.hud.escala = escala
		d.diario()
		ver(l.paginas.size() >= 2, "varias páginas")
		for hoja in l.paginas:
			ver(hoja.size() * l.alto <= 357, "alto máximo")
			for renglon in hoja:
				ver(
					l.fuente.get_string_size(renglon[1], HORIZONTAL_ALIGNMENT_LEFT, -1, l.tam).x <= 638., "ancho máximo"
				)
		tecla(KEY_DOWN)
		ver(l.pagina == 1, "bajar una página")
		clic(l.PREV.get_center())
		ver(l.pagina == 0, "flecha anterior")
		clic(Vector2(411, 333), MOUSE_BUTTON_WHEEL_DOWN)
		ver(l.pagina == 1, "rueda")
	j.ver("ticket", "T", "Caja")
	ver(not l.visible and j.hud.parrafo.visible and j.hud.parrafo.text == "Caja", "otro documento sobre la libreta")
	j.cerrar()
	print("Libreta · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
