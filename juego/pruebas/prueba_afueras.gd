extends SceneTree
## Recorre las afueras: camina por la ruta y el camino de tierra hasta el pueblo, llega a cada hallazgo
## y lo activa, choca contra los bordes, prueba que no se cae del mapa, que en el clímax no se sale
## del playón, que el Renault frena en la ruta y que el perro no se va.
## Ejecutar con --headless --script res://pruebas/prueba_afueras.gd
## Con ventana guarda capturas en capturas/0.8/afueras/.
var fallos := 0
var j
var af
var areas := {}
var grafica := false
var carpeta := ""

## Dónde pararse para cada hallazgo y desde dónde llegar caminando (base, parada).
const PARADAS := {
	"af_colillas": [Vector3(-22, 0, -34), Vector3(-3, 0, -32.4)],
	"af_walkman": [Vector3(58.3, 0, -21), Vector3(58.3, 0, -15.6)],
	"af_diario": [Vector3(59.6, 0, -21), Vector3(59.6, 0, -15.6)],
	"af_pintadas": [Vector3(59, 0, -21), Vector3(59, 0, -15.7)],
	"af_huellas": [Vector3(50.8, 0, 10), Vector3(50.8, 0, 25.8)],
	"af_afiche": [Vector3(49, 0, 50), Vector3(46.8, 0, 58.9)],
	"af_radio": [Vector3(49, 0, 80), Vector3(46.6, 0, 87.7)],
	"af_remis": [Vector3(50, 0, 78), Vector3(53.9, 0, 84.5)],
	"af_lechuza": [Vector3(116, 0, 104), Vector3(111.5, 0, 113.45)],
	"af_pelota": [Vector3(95, 0, -62), Vector3(102.8, 0, -59.9)],
}


func _initialize():
	grafica = DisplayServer.get_name() != "headless"
	set_meta(&"tn_archivo_ajustes", "user://prueba_afueras_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func pararse(p: Vector3):
	j.nico.position = p + Vector3.UP * .002
	j.nico.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame


func mirar_a(p: Vector3):
	var desde: Vector3 = j.nico.cam.global_position
	var rumbo: Vector3 = p - desde
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Si alguna malla del objeto se dibuja desde la cámara de Nico: visible y dentro de su rango.
func se_dibuja(b: Node3D) -> bool:
	var cam: Vector3 = j.nico.cam.global_position
	for m in b.find_children("*", "GeometryInstance3D", true, false):
		if not m.is_visible_in_tree():
			continue
		if m.visibility_range_end == 0.0 or m.global_position.distance_to(cam) < m.visibility_range_end:
			return true
	return false


# Camina en línea recta con la cápsula de Nico. Devuelve false si algo lo frena.
func caminar(meta: Vector3) -> bool:
	for i in int(j.nico.position.distance_to(meta) / .05) + 60:
		var falta: Vector3 = meta - j.nico.position
		falta.y = 0
		if falta.length() < .05:
			return true
		var hit = j.nico.move_and_collide(falta.limit_length(.05))
		if hit and hit.get_normal().y < .5:
			return false
	return false


## Camina de a un paso por cuadro de física, para que corran los topes que dependen del cuadro.
func andar(dir: Vector3, cuadros: int):
	for i in cuadros:
		j.nico.move_and_collide(dir * .06)
		await physics_frame


func ruta(puntos: Array) -> bool:
	for p in puntos:
		if not caminar(p):
			verificar(false, "camino cortado hacia " + str(p) + " desde " + str(j.nico.position))
			return false
	return true


func foto(nombre: String, desde: Vector3, hacia: Vector3):
	if not grafica:
		return
	await pararse(desde)
	mirar_a(hacia)
	print("    foto ", nombre, " ", Time.get_ticks_msec())
	for i in 30:
		await process_frame
	print("    cuadros ", Time.get_ticks_msec())
	await RenderingServer.frame_post_draw
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var ruta_png := carpeta.path_join(nombre + ".png")
	img.save_png(ruta_png)
	print("  captura ", ruta_png)


## Distancia entre la cápsula de Nico y la caja del camión, en coordenadas del camión (va un poco girado
## cuando da el volantazo). Negativa si se meten uno en el otro.
func separacion() -> float:
	var l: Vector3 = af._camion.global_transform.affine_inverse() * j.nico.global_position
	var dx := maxf(maxf(af.CAMION_COLA - l.x, l.x - af.CAMION_TROMPA), 0.0)
	var dz := maxf(absf(l.z) - af.CAMION_ANCHO, 0.0)
	return Vector2(dx, dz).length() - .256


## Hace pasar el camión con Nico parado en `nico` desde que la trompa le queda a `a` metros.
## Devuelve la menor separación entre la cápsula y la caja del camión, y si tocó bocina.
func camion(nico: Vector3, a: float) -> Array:
	var tr: AudioStreamPlayer3D = j.sonido._truck
	tr.stop()
	await pararse(Vector3(nico.x, 0, -12))
	af._bocinazo = false
	af._avisos.clear()
	tr.global_position.x = nico.x - 60.0
	tr.play()
	var adentro := false
	var peor := INF
	for i in 30 * 8:
		await physics_frame
		var x: float = tr.global_position.x
		if not adentro and nico.x - x - 5.6 <= a:
			adentro = true
			j.nico.position = nico + Vector3.UP * .002
			j.nico.velocity = Vector3.ZERO
			# Recién puesto: el camión se acomoda en el cuadro que sigue.
			continue
		if not adentro or not af._camion.visible:
			continue
		peor = minf(peor, separacion())
		if x > nico.x + 10.0:
			break
	tr.stop()
	return [peor, af._bocinazo]


## Nico espera en el otro carril y, cuando tiene la trompa al lado, camina hacia el camión. Devuelve la
## menor separación y si llegó a tenerlo al lado.
func camion_costado() -> Array:
	var tr: AudioStreamPlayer3D = j.sonido._truck
	tr.stop()
	await pararse(Vector3(20, 0, -23.4))
	af._avisos.clear()
	j.nico.rotation.y = 0.0
	tr.global_position.x = 20.0 - 14.0
	tr.play()
	var peor := INF
	var al_lado := false
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_S
	for i in 30 * 3:
		await physics_frame
		if not af._camion.visible:
			continue
		var l: Vector3 = af._camion.global_transform.affine_inverse() * j.nico.global_position
		if l.x > af.CAMION_COLA and l.x < af.CAMION_TROMPA:
			if not al_lado:
				tecla.pressed = true
				Input.parse_input_event(tecla)
			al_lado = true
			peor = minf(peor, separacion())
		if tr.global_position.x > 40.0:
			break
	tecla.pressed = false
	Input.parse_input_event(tecla)
	tr.stop()
	await physics_frame
	return [peor, al_lado]


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	# Con ventana, perder el foco pausa el juego (y saca a Nico del espacio físico): acá no.
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	af = j.afueras
	carpeta = ProjectSettings.globalize_path("res://").path_join("../capturas/0.8/afueras")
	if grafica:
		DirAccess.make_dir_recursive_absolute(carpeta)
	verificar(af != null, "las afueras no se armaron")
	if af == null:
		quit(1)
		return
	for a in get_nodes_in_group("interactivos"):
		var id: String = a.get_meta("id")
		if id.begins_with("af_"):
			verificar(not areas.has(id), "id repetido " + id)
			areas[id] = a
	verificar(areas.size() == 20 and areas.has("af_viajes") and areas.has("af_tubo") and areas.has("af_miel") and areas.has("af_picada") and areas.has("af_fm"), "veinte usos afuera, hay " + str(areas.size()))
	for id in af.HALLAZGOS:
		verificar(areas.has(id), "falta el hallazgo " + id)
	var sembrados = preload("res://sembrados.gd")
	var plantas := 0
	for lote in sembrados.MAIZ + sembrados.ARADO:
		var verde: bool = lote in sembrados.MAIZ
		var nombre := ("maiz_" if verde else "arado_") + str(int(lote.position.x)) + "_" + str(int(lote.position.y))
		var surcos = af.get_node_or_null(nombre)
		verificar(surcos != null and lote in af._evitar, "sin pasto sobre " + nombre)
		if surcos == null:
			continue
		verificar(surcos.get_child_count() == int(verde), "un lote agrupado por cultivo")
		if verde and surcos.get_child_count():
			plantas += surcos.get_child(0).multimesh.instance_count
	verificar(plantas > 3000 and plantas < 12000, "cantidad de plantas " + str(plantas))
	print("  plantas de maíz ", plantas)
	print("  matas de pasto ", af.matas())
	verificar(af.matas() > 2500 and af.matas() < 9000, "densidad de pasto fuera de rango: " + str(af.matas()))
	verificar(af._tope_playon != null and af._tope_playon.collision_layer == 0, "la ruta sigue cerrada desde el playón")

	# 1. Del playón a la ruta y por el camino de tierra hasta la plaza del pueblo.
	await pararse(Vector3(0, 0, -12))
	verificar(
		await ruta(
			[
				Vector3(0, 0, -21),
				Vector3(49.5, 0, -21),
				Vector3(49.5, 0, -10),
				Vector3(49.5, 0, 60),
				Vector3(49.5, 0, 95),
				Vector3(60, 0, 99),
				Vector3(80, 0, 99)
			]
		),
		"del playón al pueblo"
	)
	verificar(af.dentro(j.nico.position), "el recorrido terminó afuera de lo caminable")

	# 2. Cada hallazgo: llegar caminando, mirarlo y activarlo.
	for id in PARADAS:
		var base: Vector3 = PARADAS[id][0]
		var parada: Vector3 = PARADAS[id][1]
		await pararse(base)
		verificar(caminar(parada), "no se llega caminando a " + id + " (quedó en " + str(j.nico.position) + ")")
		await physics_frame
		var a: Area3D = areas[id]
		mirar_a(a.global_position)
		await physics_frame
		var visto = j.nico.apuntar()
		verificar(
			visto == a,
			(
				"desde "
				+ str(j.nico.position)
				+ " esperaba "
				+ id
				+ ", recibió "
				+ str(visto.get_meta("id") if visto else null)
			)
		)
		var antes: int = af.hallados.size()
		j.usar(a)
		verificar(af.hallados.size() == antes + 1, "el hallazgo no contó: " + id)
		if id == "af_diario":
			verificar(j.lectura == "af_diario", "el diario no se abrió para leer")
			j.cerrar()
		else:
			verificar(j.hud.texto.text == af.TEXTOS[id][1], "Nico no dijo nada en " + id)
		j.usar(a)
		if j.lectura != "":
			j.cerrar()
		verificar(af.hallados.size() == antes + 1, "un hallazgo contó dos veces: " + id)
	verificar(
		af.hallados.size() == af.HALLAZGOS.size(), "hallazgos %d de %d" % [af.hallados.size(), af.HALLAZGOS.size()]
	)
	verificar(af.cuenta() == "10/10", "cuenta " + af.cuenta())
	if j.dev:
		verificar(j.dev.resumen_estado().contains("Afueras 10/10"), "el panel F1 no muestra la cuenta")
	for id in ["af_pueblo", "af_asfalto", "af_basura", "af_campo", "af_lotes"]:
		verificar(af.accion(id) and j.hud.texto.text == af.TEXTOS[id][1], "cartel " + id)
	verificar(af.hallados.size() == 10, "los carteles no suman hallazgos")

	print("  %.1f s  2b. El diario como último hallazgo" % (Time.get_ticks_msec() / 1000.0))
	# 2b. Si el diario es el último y Nico lo lee más de 6 s, el aviso de los diez sale al cerrarlo.
	await create_timer(6.5).timeout
	af._todos_pendiente = false
	af.hallados.erase("af_diario")
	af._avisos.erase("todos")
	j.hud.aviso("", .1)
	verificar(af.accion("af_diario") and j.lectura == "af_diario", "el diario no se abrió como último hallazgo")
	verificar(af.cuenta() == "10/10", "cuenta con el diario al final " + af.cuenta())
	await create_timer(7.0).timeout
	verificar(j.hud.texto.text != af.TEXTOS.todos, "el aviso de los diez salió con el diario abierto")
	j.cerrar()
	await process_frame
	await process_frame
	verificar(
		j.hud.texto.text == af.TEXTOS.todos,
		"al cerrar el diario no salió el aviso de los diez (" + j.hud.texto.text + ")"
	)
	af.accion("af_diario")
	j.cerrar()
	await process_frame
	verificar(not af._todos_pendiente, "el aviso de los diez quedó pendiente otra vez")

	for par in [
		[Vector3(-94, 0, -23), Vector3.LEFT], [Vector3(149, 0, -23), Vector3.RIGHT], [Vector3(50, 0, 134), Vector3.BACK]
	]:
		var limite: Vector3 = par[0]
		var salida: Vector3 = par[1] * 5
		verificar(af.frenar_en_la_punta(limite, salida).length() < 1.0, "no desacelera al salir")
		verificar(af.frenar_en_la_punta(limite, -salida) == -salida, "frena al volver")
		af._avisos.clear()
		await pararse(limite - salida * 5)
		await pararse(limite - salida)
		await physics_frame
		var clave := "borde_pueblo" if limite.z > 0 else "borde_ruta"
		verificar(af._avisos.has(clave), "falta aviso anticipado")
		af._avisos.clear()
		await physics_frame
		verificar(not af._avisos.has(clave), "aviso repetido")
	await pararse(Vector3(0, 0, -12))
	# 3. Bordes: desde adentro, caminar hacia afuera frena y Nico lo dice.
	for b in af.BORDES:
		var a2: Vector2 = b[0]
		var c2: Vector2 = b[1]
		var m := (a2 + c2) * .5
		var d := (c2 - a2).normalized()
		var normal := Vector2(-d.y, d.x)
		if not af.dentro(Vector3(m.x + normal.x * 3, 0, m.y + normal.y * 3)):
			normal = -normal
		var adentro := Vector3(m.x + normal.x * 3, 0, m.y + normal.y * 3)
		var afuera := Vector3(m.x - normal.x * 6, 0, m.y - normal.y * 6)
		af._avisos.clear()
		await pararse(adentro)
		verificar(not caminar(afuera), "se puede salir por " + str(m))
		verificar(af.dentro(j.nico.position), "quedó afuera en " + str(j.nico.position))
		await physics_frame
		await physics_frame
		verificar(
			j.hud.texto.text == af.TEXTOS[b[2]],
			"Nico no dice nada en el borde " + str(m) + " (" + j.hud.texto.text + ")"
		)
	# Alambrados de la ruta: no se cruzan salvo por la tranquera y el tramo caído.
	for prueba in [
		[Vector3(20, 0, -28), Vector3(20, 0, -36), false],
		[Vector3(-22, 0, -28), Vector3(-22, 0, -36), true],
		[Vector3(66, 0, -28), Vector3(66, 0, -36), true],
		[Vector3(-50, 0, -20), Vector3(-50, 0, -12), false],
		[Vector3(80, 0, -20), Vector3(80, 0, -12), false],
		[Vector3(31, 0, -20), Vector3(31, 0, -12), true]
	]:
		await pararse(prueba[0])
		verificar(
			caminar(prueba[1]) == prueba[2],
			"alambrado en " + str(prueba[0]) + (" debería dejar pasar" if prueba[2] else " no frena")
		)

	# 4. No se cae del mapa: en una grilla de lo caminable, Nico apoya y queda arriba del piso.
	var consulta := PhysicsShapeQueryParameters3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = .256
	capsula.height = 1.78
	consulta.shape = capsula
	consulta.collision_mask = 1
	var probados := 0
	var caidos := 0
	for r in af.CAMINABLE:
		var x: float = r.position.x + 2.0
		while x < r.end.x - 1.0:
			var z: float = r.position.y + 2.0
			while z < r.end.y - 1.0:
				var p := Vector3(x, .3, z)
				consulta.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * .95)
				if (
					j.nico.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()
					and not j.interior(p)
				):
					j.nico.position = p
					j.nico.velocity = Vector3.ZERO
					for k in 5:
						await physics_frame
					probados += 1
					if j.nico.position.y < -.2 or Vector2(j.nico.position.x - x, j.nico.position.z - z).length() > 1.0:
						caidos += 1
						printerr("  se cayó en ", p, " -> ", j.nico.position)
				z += 11.0
			x += 11.0
	print("  piso: %d puntos, %d caídas" % [probados, caidos])
	verificar(probados > 200 and caidos == 0, "Nico se cae del mapa en %d de %d puntos" % [caidos, probados])

	print("  %.1f s  5. Clímax" % (Time.get_ticks_msec() / 1000.0))
	# 5. Clímax: el playón se cierra hacia la ruta y desde afuera solo se puede volver.
	af.forzar_climax = true
	await pararse(Vector3(0, 0, -15))
	await physics_frame
	verificar(not caminar(Vector3(0, 0, -22)), "en el clímax se sale a la ruta")
	verificar(j.nico.position.z > -18.2, "en el clímax quedó en la ruta")
	af._avisos.clear()
	await pararse(Vector3(50, 0, 30))
	verificar(
		af.afuera_del_playon(j.nico.position) < 1.0,
		"en el clímax, el mundo no lo trae de vuelta (quedó en " + str(j.nico.position) + ")"
	)
	verificar(j.hud.texto.text == af.TEXTOS.climax, "en el clímax Nico no dice nada")
	af.forzar_climax = false
	await pararse(Vector3(50, 0, 30))
	af.forzar_climax = true
	await physics_frame
	var antes_climax: Vector3 = j.nico.position
	await andar(Vector3(0, 0, 1), 30)
	verificar(
		j.nico.position.z < antes_climax.z + .2,
		"en el clímax se aleja más (%.2f)" % (j.nico.position.z - antes_climax.z)
	)
	await andar(Vector3(0, 0, -1), 30)
	verificar(j.nico.position.z < antes_climax.z - 1.0, "en el clímax no puede volver hacia la estación")
	af.forzar_climax = false
	await pararse(Vector3(0, 0, -15))
	await physics_frame
	verificar(caminar(Vector3(0, 0, -22)), "después del clímax la ruta sigue cerrada")

	print("  %.1f s  6. El Renault" % (Time.get_ticks_msec() / 1000.0))
	# 6. El Renault frena y toca bocina si Nico está en la ruta.
	var pl = j.playa
	pl.estacionar("ruta")
	await pararse(Vector3(30, 0, -20.6))
	af._avisos.clear()
	pl.trasladar("dos")
	await create_timer(2.0).timeout
	verificar(pl.moviendo and af._frenado, "el Renault no frenó")
	verificar(pl.coche.global_position.distance_to(j.nico.position) > 1.6, "el Renault pasó por encima de Nico")
	verificar(j.hud.texto.text == af.TEXTOS.bocina, "no hubo bocina")
	await pararse(Vector3(30, 0, -12))
	for i in 20:
		if not pl.moviendo:
			break
		await create_timer(.5).timeout
	verificar(not pl.moviendo and pl._estado == "dos", "el Renault no siguió viaje")
	# Adentro del playón también frena, sin el aviso de la ruta.
	for caso in [["ruta", "dos", Vector3(11.3, 0, -11.4)], ["descanso", "ruta", Vector3(-9.04, 0, -14.75)]]:
		pl.estacionar(caso[0])
		await pararse(caso[2])
		af._avisos.clear()
		j.hud.aviso("", .01)
		var cerca := INF
		pl.trasladar(caso[1])
		var quieto := 0
		for i in 600:
			await physics_frame
			cerca = minf(cerca, pl.coche.global_position.distance_to(j.nico.position))
			quieto = quieto + 1 if af._frenado else 0
			if quieto > 30 or not pl.moviendo:
				break
		verificar(pl.moviendo and af._frenado, "el Renault no frenó en el playón (%s-%s)" % [caso[0], caso[1]])
		verificar(cerca > 1.6, "el Renault pasó por encima de Nico en el playón (%.2f m)" % cerca)
		verificar(j.hud.texto.text != af.TEXTOS.bocina, "en el playón Nico dice que estaba en la ruta")
		await pararse(Vector3(30, 0, -12))
		for i in 20:
			if not pl.moviendo:
				break
			await create_timer(.5).timeout
		verificar(not pl.moviendo and pl._estado == caso[1], "el Renault no siguió viaje en el playón")
	# El camión: en la banquina no toca bocina; si Nico se le cruza con la trompa a 6 m, el volantazo lo esquiva.
	var pasada: Array = await camion(Vector3(20, 0, -27.5), 999.0)
	verificar(not pasada[1], "el camión toca bocina con Nico en la banquina")
	pasada = await camion(Vector3(20, 0, -21.2), 6.4)
	verificar(pasada[0] > 0.0 and pasada[1], "el camión atraviesa a Nico (%.2f m)" % pasada[0])
	pasada = await camion(Vector3(20, 0, -23.5), 999.0)
	verificar(pasada[0] > 0.0, "el camión atraviesa a Nico en el medio (%.2f m)" % pasada[0])
	# Tirarse encima a menos de un cuerpo: no hay volantazo que alcance, pero la caja no lo atraviesa.
	# El aire del acoplado lo corre a la banquina, sin arrastrarlo con el camión.
	pasada = await camion(Vector3(20, 0, -21.2), .15)
	verificar(pasada[0] > -.02, "el camión atraviesa a Nico encima de la trompa (%.2f m)" % pasada[0])
	verificar(absf(j.nico.position.x - 20.0) < 1.5, "el camión arrastra a Nico: " + str(j.nico.position))
	verificar(j.hud.texto.text == af.TEXTOS.roce, "Nico no dice nada del roce: " + j.hud.texto.text)
	# Caminar contra el costado: la caja es sólida y Nico se frena contra la chapa.
	var lado: Array = await camion_costado()
	verificar(lado[0] > -.02, "Nico atraviesa el costado del camión (%.2f m)" % lado[0])
	verificar(lado[1] and lado[0] < .3, "Nico no llegó a tocar el costado del camión (%.2f m)" % lado[0])
	verificar(not af._camion_cuerpo.collision_layer, "el cuerpo del camión queda sólido después de pasar")

	print("  %.1f s  7. El perro" % (Time.get_ticks_msec() / 1000.0))
	# 7. El perro no se va del playón aunque Nico ande por el pueblo.
	var p = j.perro
	await pararse(Vector3(-2, 0, -8))
	await create_timer(3.0).timeout
	await pararse(Vector3(50, 0, 60))
	await create_timer(8.0).timeout
	var r2: Vector3 = p.raiz.position
	verificar(absf(r2.x) < 18.5 and r2.z > -18.5 and r2.z < 10.5, "el perro se fue del playón: " + str(r2))

	print("  %.1f s  7b. Lo que Nico lleva al pueblo" % (Time.get_ticks_msec() / 1000.0))
	# 7b. Desde el pueblo el shop no se dibuja, pero lo que Nico lleva en la mano y lo que suelta ahí sí.
	var lata: RigidBody3D = j.objetos.lista.filter(func(b): return b.get_meta("id") == "lata_vacia")[0]
	await pararse(Vector3(0, 0, -12))
	j.objetos.agarrar(lata)
	await pararse(Vector3(50, 0, 60))
	for i in 10:
		await process_frame
	verificar(se_dibuja(lata), "en el pueblo no se ve lo que Nico tiene en la mano")
	verificar(not se_dibuja(j.mate.mate), "desde el pueblo se dibuja el mate del shop")
	j.objetos.soltar(false)
	for i in 30:
		await process_frame
	verificar(se_dibuja(lata), "lo que Nico suelta en el pueblo queda invisible")
	j.objetos.reponer(lata)
	await pararse(Vector3(0, 0, -12))
	await process_frame
	verificar(se_dibuja(j.mate.mate), "al volver al playón el mate no se dibuja")

	print("  %.1f s  8. Capturas." % (Time.get_ticks_msec() / 1000.0))
	# 8. Capturas.
	if grafica:
		j.clima.forzar("lluvia", 600)
		await foto("campo", Vector3(2, 0, -17.0), Vector3(12, 1.2, -48))
		await foto("campo_este", Vector3(16.5, 0, -19.5), Vector3(42, 1.0, -4))
		await foto("ruta", Vector3(30, 0, -21), Vector3(80, 1.6, -22))
		await foto("molino", Vector3(80, 0, -45), Vector3(103, 4, -58))
		await foto("calle", Vector3(50, 0, 30), Vector3(50, 1.6, 70))
		await foto("pueblo", Vector3(49, 0, 52), Vector3(66, 1.6, 70))
		await foto("plaza", Vector3(55, 0, 62), Vector3(70, 1.6, 72))
		await foto("faro", Vector3(50, 0, 96), Vector3(2, 3, -6))
		await foto("garita", Vector3(59, 0, -17.2), Vector3(59, 1.0, -14.4))
		await foto("colillas", Vector3(-3, 0, -32.2), Vector3(-3, .1, -33.9))
		await foto("almacen", Vector3(48.6, 0, 60), Vector3(45, 1.6, 61))
		await foto("radio", Vector3(46.8, 0, 86.6), Vector3(45.18, 1.1, 87.74))
		await foto("lechuza", Vector3(111.9, 0, 113.3), Vector3(110.1, 1.2, 114.4))
		await foto("tanque", Vector3(102.6, 0, -59.4), Vector3(104.2, 1.1, -60.8))
	print("  %.1f s  9. Retomar a las 03:12" % (Time.get_ticks_msec() / 1000.0))
	# 9. Los hallazgos cruzan el guardado de las 03:12: retomar no vuelve la cuenta a cero.
	var h = j.historia
	h.ensayo = false
	h.partida = "user://prueba_afueras_%d_partida.cfg" % OS.get_process_id()
	h.guardar()
	var datos := ConfigFile.new()
	verificar(
		datos.load(h.partida) == OK and (datos.get_value("noche", "hallazgos", []) as Array).size() == 10,
		"el guardado no tiene los hallazgos"
	)
	af.hallados.clear()
	h.tarde()
	await process_frame
	verificar(af.cuenta() == "10/10", "al retomar la cuenta quedó en " + af.cuenta())
	verificar(af._avisos.get("todos", 0.0) == INF, "al retomar, el aviso de los diez podría repetirse")
	datos.set_value("noche", "hallazgos", ["af_walkman", "af_lechuza", "no_existe"])
	datos.save(h.partida)
	h.tarde()
	await process_frame
	verificar(af.cuenta() == "2/10", "al retomar con dos hallazgos la cuenta quedó en " + af.cuenta())
	datos.erase_section_key("noche", "hallazgos")
	datos.save(h.partida)
	h.tarde()
	await process_frame
	verificar(af.cuenta() == "0/10", "un guardado viejo sin hallazgos dejó " + af.cuenta())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	print("PRUEBA AFUERAS ", "OK" if fallos == 0 else "FALLÓ")
	print("fallos: ", fallos)
	await j.apagar_audio_de_prueba()
	quit(0 if fallos == 0 else 1)
