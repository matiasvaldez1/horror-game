extends "res://pruebas/prueba_desvio.gd"


func apuntar(id: String):
	await physics_frame
	for zona in get_nodes_in_group("interactivos"):
		if zona.get_meta("id", "") != id or not zona.collision_layer:
			continue
		var n = j.nico
		var dir: Vector3 = zona.global_position - n.cam.global_position
		n.rotation.y = atan2(-dir.x, -dir.z)
		n.cam.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
		ver(n.apuntar() == zona, "rayo hasta " + id)
		return
	ver(false, "sin zona " + id)


func probar():
	await escena()
	empezar(false)
	d.ir("pueblo", "cantera", true)
	var n = j.nico
	for sitio in [
		["af_miel", Vector3(46.9, 0, 12.)],
		["campo_frasco", Vector3(46.9, 0, 12.5)],
		["af_picada", Vector3(46.9, 0, 19.)],
		["campo_tabla", Vector3(46.9, 0, 19.8)],
		["campo_maiz", Vector3(54.6, 0., 18.8)]
	]:
		n.position = sitio[1]
		await apuntar(sitio[0])
		usar(sitio[0])
	var chacra = j.afueras.chacra
	ver(not chacra.queso.visible and d.datos.get("campo_frasco", false), "tabla y etiqueta")
	var corral = chacra.gallinero
	for i in 130:
		chacra._process(DT)
	ver(corral.maiz.visible, "maíz en el suelo")
	for ave in corral.aves:
		ver(ave.position.x < -1.3, "acude al maíz")
	for i in 240:
		chacra._process(DT)
	ver(not corral.maiz.visible, "terminaron de comer")
	n.position = Vector3(46.8, 0, 75.)
	await physics_frame
	n.move_and_collide(Vector3.LEFT * 3.)
	ver(n.position.x < 44. and j.interior(n.position), "entrada " + str(n.position))
	await apuntar("casa_mama")
	usar("casa_mama")
	resp()
	ver(not d.datos.get("almorzo", false), "todavía no es mediodía")
	d.ir("regreso", "libro", true)
	n.position = Vector3(43.5, 0., 75.)
	usar("casa_mama")
	resp(2)
	resp()
	ver(not d.datos.get("almorzo", false), "me puedo ir")
	await apuntar("casa_plato")
	usar("casa_plato")
	var alto = n.cam.position.y
	for i in [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]:
		resp(i)
	ver(d.datos.get("mama_frasco", false), "charla por la etiqueta de miel")
	d.casa._process(DT)
	ver(alto < n.cam.position.y and j.ui.modo == "", "me levanté")
	ver(d.datos.get("sobremesa", 0) == 3 and d.datos.get("promesa_mama", false), "charla y promesa")
	for mueble in [
		["casa_foto", Vector3(43.42, 0., 77.01)],
		["casa_tele", Vector3(43.28, 0., 73.82)],
		["casa_ventilador", Vector3(41.72, 0., 73.82)],
		["casa_taller", Vector3(39.97, 0., 73.82)],
		["casa_carta", Vector3(38.98, 0., 74.91)],
		["casa_cuaderno", Vector3(38.98, 0., 74.13)],
		["casa_bolso", Vector3(39.22, 0., 76.)],
		["casa_racing", Vector3(38.63, 0., 75.94)]
	]:
		var id: String = mueble[0]
		n.position = mueble[1]
		await apuntar(id)
		usar(id)
		ver(d.datos.get(id, false), "examinar " + id)
	ver(d.leer().get("en_casa", false) and d.leer().datos.get("almorzo", false), "guardado")
	await j.apagar_audio_de_prueba()
	await escena()
	empezar(true)
	ver(d.casa.adentro() and d.paso == "libro", "retomar sin perder misión")
	ver(j.afueras.hogar.gira and not j.afueras.hogar.tv.visible, "aparatos al retomar")
	await physics_frame
	j.nico.move_and_collide(Vector3.RIGHT * 2.5)
	ver(not d.casa.adentro(), "salida")
	await j.apagar_audio_de_prueba()
	print("CASA | fallos ", fallos)
	quit(int(fallos > 0))
