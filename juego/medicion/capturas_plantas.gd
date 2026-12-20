extends "res://medicion/capturas_relieve.gd"
## Lo plantado del relieve (relieve_plantas.gd, docs/diseno/PLANTAS-4.1.md): las vistas de capturas_relieve.gd
## y, además, cada especie de cerca. Con ventana corta y sin presentar:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_plantas.gd -- --sin-presentar --salida <carpeta>
##     [--aspecto Retro] [--calidad Alta] [--horas tarde,noche] [--solo sauce,caja] [--cerca] [--medir]
## Guarda <salida>/<con|sin>/<hora>_<vista>.png, como capturas_relieve.gd. Con --cerca, sólo las vistas de
## cerca (CERCA). Con --medir no guarda nada: imprime, por vista, las llamadas de dibujo y los triángulos
## con lo plantado y sin lo plantado («PLANTAS|hora|vista|llamadas con|sin|triángulos con|sin») y, una
## vez, cuánto dobla el viento del clima el pajonal y cuánto lo mueve en medio segundo («VIENTO|...»).
## Corre también sobre la rama del relieve sin vestir: ahí lo plantado son los volúmenes de la maqueta.

## [nombre, desde, hacia, horas]: una especie o un rincón por vista.
const CERCA := [
	["paraisos_llegada", Vector3(-19.4, 1.6, -1.6), Vector3(-25.5, 3.6, 6.4), "tarde,noche"],
	["bajo_los_paraisos", Vector3(-22.4, 1.6, 2.4), Vector3(-34, 3.2, 3.6), "tarde,atardecer"],
	["espinillos_cara_norte", Vector3(-39, 1.6, -8.6), Vector3(-44.5, 2.6, -3.2), "tarde,atardecer"],
	["tala_del_hito", Vector3(-59, 1.6, 1.6), Vector3(-67.4, 8.6, 5.2), "tarde,noche"],
	["pajonal_del_lomo", Vector3(-53, 1.6, -.4), Vector3(-62, 5.4, 2.6), "tarde"],
	["sauce_de_la_vega", Vector3(-80.6, 1.6, -1.4), Vector3(-79.6, 3.6, 6.0), "tarde,atardecer,noche"],
	["juncos_de_la_playita", Vector3(-84.6, 1.6, -5.4), Vector3(-88.6, .3, -1.2), "tarde"],
	["alamos_de_la_pena", Vector3(-82.4, 1.6, -7.8), Vector3(-95.6, 6.5, -10.2), "tarde,atardecer"],
	["cortaderas_del_bajo", Vector3(-80.4, 1.6, 3.4), Vector3(-86.4, .6, 6.6), "tarde"],
	["cardos_de_la_banquina", Vector3(30, 1.6, -34.4), Vector3(36, .6, -37.6), "tarde"],
	["galeria_del_arroyo", Vector3(-68.6, 1.6, -47), Vector3(-76, 4, -64), "tarde,atardecer"],
	["sauces_del_arroyo", Vector3(-72, 1.6, -40), Vector3(-80, 2.6, -47), "tarde"],
	["monte_de_irma", Vector3(-63.6, 1.6, -50), Vector3(-56, 2.6, -63), "tarde"],
	["espinillos_en_flor", Vector3(-38, 1.6, -73.6), Vector3(-31, 2.0, -79.6), "tarde,atardecer,noche"],
	["pie_de_la_lomada", Vector3(-70, 1.6, -73.4), Vector3(-52, 3.0, -84), "tarde"],
	["talas_de_la_cabecera", Vector3(46, 1.6, -42), Vector3(52, 3.2, -48.4), "tarde"],
	["cerro_desde_la_pirca", Vector3(60, 1.6, -47.6), Vector3(66, 9, -68), "tarde,atardecer"],
	["alamos_de_enfrente", Vector3(-24, 1.6, -31.4), Vector3(-31, 5, -37), "tarde,noche"],
	# Con la niebla del jueves y en el apagón del sábado, desde el playón.
	["playon_al_lomo", Vector3(-12, 1.6, -4), Vector3(-45, 4, .5), "niebla,apagon"],
]


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	var look := _arg("--aspecto", "Sobrio")
	get_nodes_in_group(&"aspecto").map(func(a): a.elegir(look))
	process_frame.connect(_sin_pausa)
	await create_timer(1.5).timeout
	var r = j.afueras.relieve
	if r:
		print("  relieve: ", r.cuenta())
		if r.get("plantas"):
			print("  plantas: ", r.plantas.cuenta())
	var args := OS.get_cmdline_user_args()
	var vistas: Array = CERCA.duplicate() if "--cerca" in args else VISTAS + CERCA
	for id in HORAS:
		if not id in horas.split(","):
			continue
		await hora(id)
		for z in vistas:
			if "--medir" in args:
				await medir(z, id)
			else:
				await foto(z, id, modo)
		if "--medir" in args and id == "tarde":
			await viento()
	process_frame.disconnect(_sin_pausa)
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("CAPTURAS OK · ", salida)
	quit(0)


## Las llamadas de dibujo y los triángulos de la vista (lo que se ve y las sombras), promediados.
func _costo() -> Vector2:
	var suma := Vector2.ZERO
	var rid: RID = j.vista.get_viewport_rid()
	for i in 6:
		await cuadros(1)
		for tipo in [
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW
		]:
			suma.x += RenderingServer.viewport_get_render_info(
				rid, tipo, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
			)
			suma.y += RenderingServer.viewport_get_render_info(
				rid, tipo, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME
			)
	return suma / 6.0


## Lo que cuesta lo plantado en una vista: se mide con todo y sin sus mallas.
func medir(z: Array, hora_id: String):
	if not hora_id in (z[3] as String).split(","):
		return
	if solo != "" and not Array(solo.split(",")).any(func(s): return (z[0] as String).contains(s)):
		return
	var plantas = j.afueras.relieve.get("plantas") if j.afueras.relieve else null
	if plantas == null:
		return
	camara(z[1], z[2])
	await cuadros(24)
	var con: Vector2 = await _costo()
	var nodos: Array = plantas.solidas + plantas.mallas + plantas.sombras
	for n in nodos:
		n.hide()
	await cuadros(4)
	var sin: Vector2 = await _costo()
	for n in nodos:
		n.show()
	print("PLANTAS|%s|%s|%d|%d|%d|%d" % [hora_id, z[0], con.x, sin.x, con.y, sin.y])


## El viento está en el sombreador. Se mide en la mitad de abajo de la imagen (el pajonal del lomo): cuánto
## cambia al pasar del aire quieto al viento del clima (lo que se dobla) y cuánto se mueve en medio
## segundo con ese viento (el vaivén). Sin presentar, el reloj de los sombreadores no corre solo: el medio
## segundo se le da a mano.
func viento():
	var plantas = j.afueras.relieve.get("plantas") if j.afueras.relieve else null
	if plantas == null:
		return
	camara(Vector3(-53, 1.6, -.4), Vector3(-62, 4.4, 2.6))
	await cuadros(24)
	# El clima escribe su viento en cada cuadro: se frena su proceso mientras dura la medida.
	j.clima.set_process(false)
	j.clima.viento = Vector3.ZERO
	await cuadros(6)
	var quieto: Image = j.vista.get_texture().get_image()
	j.clima.viento = Vector3(9, 0, -4)
	await cuadros(6)
	var soplando: Image = j.vista.get_texture().get_image()
	if "--sin-presentar" in OS.get_cmdline_user_args():
		RenderingServer.force_draw(false, .5)
		await cuadros(2)
	else:
		await cuadros(15)
	var despues: Image = j.vista.get_texture().get_image()
	j.clima.set_process(true)
	print(
		(
			"VIENTO|del aire quieto al viento cambia el %.2f %% de los píxeles|en medio segundo de viento, el %.2f %%"
			% [_movidos(quieto, soplando), _movidos(soplando, despues)]
		)
	)


## Porcentaje de píxeles de la mitad de abajo que cambian entre dos cuadros.
func _movidos(a: Image, b: Image) -> float:
	var distintos := 0
	var mitad := a.get_height() / 2
	for y in range(mitad, a.get_height()):
		for x in a.get_width():
			if absf(a.get_pixel(x, y).get_luminance() - b.get_pixel(x, y).get_luminance()) > .03:
				distintos += 1
	return distintos * 100.0 / (a.get_width() * (a.get_height() - mitad))
