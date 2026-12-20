extends "res://pruebas/arnes.gd"
## El fondo (fondo.gd y lo que afueras.gd le arma): todo Fondo.ZONAS tiene piso; el sendero mide lo que
## dice el croquis y se pisa punto a punto, igual que la huella vieja; el tala caído frena de pie y deja
## pasar agachado; desde el sendero principal no hay línea de vista al claro; cada cobertura corta el haz
## (capa 64) y proyecta sombra; la tranquerita se trabaja tres segundos y queda a medio hacer si se suelta;
## la tierra del claro pasa por sus tres estados, se tapa con la pala y sin la pala no; el cerco no deja
## salir a Nico ni lo deja afuera al activarlo; y todo eso sobrevive a guardar y retomar.
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
## A la altura de los pies de Nico: el piso de afueras.
const PISO := -.05
var af
var f
var espacio: PhysicsDirectSpaceState3D


func pararse(p: Vector3):
	j.nico.position = Vector3(p.x, .002, p.z)
	j.nico.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame


## Camina en línea recta con la cápsula de Nico. Falso si algo lo frena.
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


## Camina de a un paso por cuadro de física, para que corra el cerco.
func andar(dir: Vector3, cuadros: int):
	for i in cuadros:
		j.nico.move_and_collide(dir.normalized() * .06)
		await physics_frame


## Recorre una tira de puntos caminando y devuelve los metros. -1 si algo lo frena.
func recorrer(puntos: Array) -> float:
	await pararse(puntos[0])
	var metros := 0.0
	for i in range(1, puntos.size()):
		var antes: Vector3 = j.nico.position
		if not caminar(puntos[i]):
			printerr("  frenado en ", j.nico.position, " yendo a ", puntos[i])
			return -1.0
		metros += Vector2(j.nico.position.x - antes.x, j.nico.position.z - antes.z).length()
	return metros


func rayo(desde: Vector3, hasta: Vector3, mascara: int) -> Dictionary:
	return espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, mascara))


## Hay piso a la altura de siempre debajo de ese punto.
func con_piso(x: float, z: float) -> bool:
	var r := rayo(Vector3(x, 4.5, z), Vector3(x, -2.0, z), 1)
	# Arriba puede haber un tronco o el paredón: lo que importa es que abajo no haya un hueco.
	var abajo := rayo(Vector3(x, .0, z), Vector3(x, -2.0, z), 1)
	# El piso de afueras está en PISO; la losa del playón, que asoma un metro del alambrado, apenas más arriba.
	return not r.is_empty() and not abajo.is_empty() and abajo.position.y > PISO - .03 and abajo.position.y < .01


func cuerpo_libre(p: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = .256
	capsula.height = 1.6
	consulta.shape = capsula
	consulta.collision_mask = 1
	consulta.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, .95, p.z))
	return espacio.intersect_shape(consulta, 1).is_empty()


func probar():
	await escena()
	await campana(j)
	af = j.afueras
	f = j.fondo
	espacio = j.nico.get_world_3d().direct_space_state
	await pararse(Fondo.BOCA + Vector3(0, 0, 2))
	j.cercania.barrer()
	await physics_frame
	ver(j.cercania.activo("fondo") and j.cercania.activo("tajamar"), "los sectores del fondo prenden de cerca")

	# 1. Todo Fondo.ZONAS tiene piso, y es parte de lo caminable.
	var puntos := 0
	var huecos := 0
	for z: Rect2 in Fondo.ZONAS:
		ver(z in af.CAMINABLE, "la zona %s está en afueras.CAMINABLE" % str(z))
		var x := z.position.x + .25
		while x < z.end.x:
			var zz := z.position.y + .25
			while zz < z.end.y:
				puntos += 1
				if not con_piso(x, zz):
					huecos += 1
					if huecos < 6:
						printerr("  sin piso en ", Vector2(x, zz))
				zz += 1.0
			x += 1.0
	print("  piso: %d puntos, %d huecos" % [puntos, huecos])
	ver(puntos > 2000 and huecos == 0, "el fondo tiene %d huecos de piso" % huecos)
	ver(Fondo.en_fondo(Fondo.CLARO) and Fondo.en_fondo(Fondo.PAREDON), "el claro y el paredón están en el fondo")
	ver(
		not Fondo.en_fondo(Vector3(0, 0, -10)) and not Fondo.en_fondo(Vector3(50, 0, 60)), "la estación y el pueblo, no"
	)
	# Nico apoya y no se cae, parado en cualquier lugar libre de la grilla.
	var parados := 0
	var caidos := 0
	for z: Rect2 in Fondo.ZONAS:
		var x := z.position.x + 1.5
		while x < z.end.x - 1.0:
			var zz := z.position.y + 1.5
			while zz < z.end.y - 1.0:
				var p := Vector3(x, 0, zz)
				if cuerpo_libre(p):
					j.nico.position = Vector3(x, .3, zz)
					j.nico.velocity = Vector3.ZERO
					for k in 4:
						j.nico.velocity.y -= 9.8 * DT
						j.nico.move_and_slide()
					parados += 1
					if j.nico.position.y < -.2 or Vector2(j.nico.position.x - x, j.nico.position.z - zz).length() > 1.0:
						caidos += 1
						printerr("  se cayó en ", p, " -> ", j.nico.position)
				zz += 4.0
			x += 4.0
	ver(parados > 100 and caidos == 0, "Nico se cae en %d de %d puntos del fondo" % [caidos, parados])

	# El contorno no tiene huecos: ningún rayo sale de lo caminable (las zonas y el playón) sin que algo
	# lo frene. Es lo que busca medicion/buscar_huecos.gd -- --fondo, con la grilla más abierta.
	var escapes := 0
	for z: Rect2 in Fondo.ZONAS:
		var x := z.position.x + .9
		while x < z.end.x:
			var zz := z.position.y + .9
			while zz < z.end.y:
				var o := Vector3(x, .9, zz)
				var aca := PhysicsPointQueryParameters3D.new()
				aca.position = o
				aca.collision_mask = 1
				if espacio.intersect_point(aca, 1).is_empty():
					for k in 32:
						var dir := Vector3(cos(TAU * k / 32.0), 0, sin(TAU * k / 32.0))
						var r := rayo(o, o + dir * 60.0, 1)
						var hasta: float = o.distance_to(r.position) if r else 60.0
						var paso := .5
						while paso < hasta and caminable(o + dir * paso):
							paso += .5
						if paso < hasta - .6:
							escapes += 1
							if escapes < 4:
								printerr("  se sale por ", o + dir * paso, " desde ", o)
				zz += 5.0
			x += 5.0
	ver(escapes == 0, "el contorno del fondo tiene %d huecos" % escapes)

	# 2. La tranquerita: cerrada no se pasa; se trabaja tres segundos; soltarla la deja a medio hacer.
	ver(not f.tranquera_abierta(), "la tranquerita arranca cerrada")
	await pararse(Vector3(6, 0, 8.6))
	ver(not caminar(Vector3(6, 0, 12.5)), "con la tranquerita cerrada no se pasa al fondo")
	for x in [-10.0, 0.0, 4.6, 7.4, 14.0]:
		await pararse(Vector3(x, 0, 8.8))
		ver(not caminar(Vector3(x, 0, 12.5)), "el alambrado del sur no se cruza en x %.1f" % x)
	await pararse(Vector3(6, 0, 8.9))
	j.nico.rotation.y = PI
	j.nico.cam.rotation = Vector3.ZERO
	ver(
		f.texto("fondo_tranquera").begins_with(Copy.t("fondo.accion.tranquera_abrir", {"barra": ""}).strip_edges()),
		"ofrece sacar el alambre"
	)
	usar("fondo_tranquera")
	ver(f.en_obra(), "empezó a trabajar la tranquerita")
	f.sostener = true
	tiempo(1.4)
	ver(not f.tranquera_abierta() and f.en_obra(), "a los 1,4 s todavía no abrió")
	f.sostener = false
	tiempo(.2)
	ver(not f.en_obra() and not f.tranquera_abierta(), "soltarla corta el trabajo")
	var medio: String = f.texto("fondo_tranquera")
	ver(medio.count("▮") >= 2 and medio.count("▯") >= 2, "quedó a medio hacer: " + medio)
	usar("fondo_tranquera")
	f.sostener = true
	tiempo(1.0)
	ver(not f.tranquera_abierta(), "con 2,4 s todavía no")
	tiempo(.8)
	f.sostener = false
	ver(f.tranquera_abierta() and not f.en_obra(), "a los tres segundos de trabajo cede")
	ver(d.datos.get("fondo_tranquera") == true, "queda anotada en los datos")
	ver(f.texto("fondo_tranquera") == Copy.t("fondo.accion.tranquera_cerrar"), "abierta, ofrece cerrarla")
	await physics_frame
	await physics_frame
	await pararse(Vector3(6, 0, 8.6))
	ver(caminar(Vector3(6, 0, 12.5)), "con la tranquerita abierta se pasa")
	usar("fondo_tranquera")
	ver(not f.tranquera_abierta(), "se puede volver a cerrar")
	# Al cerrar el día el dato se va: detrás de la placa la tranquerita amanece cerrada.
	f.tranquera(true)
	d.dia_cerrado.emit(d.dia)
	ver(not d.datos.has("fondo_tranquera"), "el cierre del día saca el dato de la tranquerita")
	f.reponer(d.datos)
	ver(not f.tranquera_abierta(), "y al reponer el mundo queda cerrada")
	f.tranquera(true)
	await physics_frame
	await physics_frame

	# Los álamos que caían sobre la boca y sobre el monte ya no están en el fondo.
	var copas := get_nodes_in_group("copas")
	ver(copas.size() >= 30, "los álamos de siempre siguen (%d)" % copas.size())
	for copa: Node3D in copas:
		var pie := Vector3(copa.global_position.x, 0, copa.global_position.z)
		ver(not Fondo.en_fondo(pie) and Fondo.al_sendero(pie) > 3.0, "un álamo quedó en el fondo: " + str(pie))

	# 3. El sendero: 70 m caminados de la boca al paredón, y pisable punto a punto.
	var metros := await recorrer(Fondo.SENDERO)
	print("  sendero: %.1f m" % metros)
	ver(metros >= 68.0 and metros <= 72.0, "de la boca al paredón son %.1f m (entre 68 y 72)" % metros)
	ver(pisable(Fondo.SENDERO), "el sendero es pisable punto a punto")
	# La huella vieja: 18 m, y se pisa (agachado en el tala).
	await pararse(Fondo.BIFURCACION)
	f.paso_tala(true)
	await physics_frame
	metros = await recorrer(Fondo.HUELLA_VIEJA)
	print("  huella vieja: %.1f m" % metros)
	ver(metros >= 17.5 and metros <= 18.7, "la huella vieja mide %.1f m (18)" % metros)
	ver(pisable(Fondo.HUELLA_VIEJA), "la huella vieja es pisable punto a punto")
	ver(Fondo.BIFURCACION.distance_to(Fondo.SENDERO[2]) < .01, "la bifurcación es un punto del sendero")
	var cota := Fondo.SENDERO[0].distance_to(Fondo.SENDERO[1]) + Fondo.SENDERO[1].distance_to(Fondo.SENDERO[2])
	ver(absf(cota - 22.0) < 1.0, "la bifurcación queda en la cota 22 (%.1f)" % cota)

	# 4. El tala caído: de pie frena, agachado se pasa, y no vuelve a frenar con Nico abajo.
	f.paso_tala(false)
	await pararse(Vector3(-7.3, 0, 31.5))
	j.nico.agachado = false
	j.nico._bajar = 0.0
	f.avanzar(DT)
	await physics_frame
	ver(not caminar(Vector3(-6.8, 0, 36.5)), "de pie, el tala caído no se pasa")
	for x in [-9.6, -8.2, -5.6, -4.4]:
		await pararse(Vector3(x, 0, 32.4))
		ver(not caminar(Vector3(x, 0, 35.8)), "al costado del paso tampoco (x %.1f)" % x)
	await pararse(Vector3(-7.3, 0, 31.5))
	j.nico.agachado = true
	j.nico._bajar = .82
	f.avanzar(DT)
	await physics_frame
	ver(caminar(Vector3(-7.0, 0, 34.0)), "agachado entra abajo del tronco")
	j.nico.agachado = false
	j.nico._bajar = 0.0
	f.avanzar(DT)
	await physics_frame
	var antes: Vector3 = j.nico.position
	await physics_frame
	ver(j.nico.position.distance_to(antes) < .05, "pararse abajo del tronco no lo empuja")
	ver(caminar(Vector3(-6.8, 0, 36.5)), "sale del otro lado")
	f.avanzar(DT)
	await physics_frame
	ver(not caminar(Vector3(-7.3, 0, 31.5)), "y de pie no vuelve por donde vino")

	# 5. Desde ningún punto del sendero principal hay línea de vista al claro.
	var blancos: Array[Vector3] = [Fondo.TIERRA + Vector3.UP * .05, Fondo.TIERRA + Vector3.UP * .4]
	for alto in [1.0, 1.6]:
		blancos.append(Fondo.CLARO + Vector3.UP * alto)
		blancos.append(Fondo.TIERRA + Vector3.UP * alto)
	for k in 4:
		blancos.append(Fondo.CLARO + Vector3(cos(k * PI / 2), 0, sin(k * PI / 2)) * 2.5 + Vector3.UP)
	var vistos := 0
	var miradas := 0
	for i in Fondo.SENDERO.size() - 1:
		var a: Vector3 = Fondo.SENDERO[i]
		var b: Vector3 = Fondo.SENDERO[i + 1]
		var n := ceili(a.distance_to(b))
		for k in n + 1:
			var ojo := a.lerp(b, float(k) / n) + Vector3.UP * 1.6
			for blanco in blancos:
				miradas += 1
				if rayo(ojo, blanco, 1 | 64).is_empty():
					vistos += 1
					if vistos < 5:
						printerr("  se ve ", blanco, " desde ", ojo)
	print("  miradas al claro: %d, con línea de vista: %d" % [miradas, vistos])
	ver(vistos == 0, "desde el sendero se ve el claro en %d miradas" % vistos)
	# Y desde la huella vieja, pasando el tronco, sí.
	ver(
		rayo(Vector3(-6.6, 1.6, 38.0), Fondo.TIERRA + Vector3.UP * .4, 1 | 64).is_empty(),
		"pasando el tala, el claro se ve"
	)

	# 6. Coberturas: entre 10 y 15, cada una corta el haz (capa 64) y proyecta sombra.
	ver(f.coberturas.size() >= 10 and f.coberturas.size() <= 15, "hay %d coberturas" % f.coberturas.size())
	ver(f.coberturas.size() == Fondo.COBERTURAS.size(), "todas las de la tabla están armadas")
	for c: StaticBody3D in f.coberturas:
		var id: String = c.get_meta("id")
		ver(c.collision_layer & 64 != 0, id + " está en la capa 64")
		ver(c.is_in_group("coberturas") and c.is_visible_in_tree(), id + " está a la vista")
		var m: MeshInstance3D = c.get_node("malla")
		ver(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, id + " proyecta sombra")
		ver(m.mesh.get_faces().size() > 60, id + " es una malla de verdad")
		# El haz, de un lado al otro, a la altura del pecho de quien se agacha detrás.
		var centro := c.global_position
		var alto := minf(centro.y, .8)
		var a_traves := c.global_basis.z.normalized()
		var espesor: float = (c.get_child(0) as CollisionShape3D).shape.size.z * .5
		var desde := Vector3(centro.x, alto, centro.z) + a_traves * (espesor + .9)
		var hasta := Vector3(centro.x, alto, centro.z) - a_traves * (espesor + .6)
		if id == "tala_caido":
			desde.y = 1.2
			hasta.y = 1.2
		var choque := rayo(desde, hasta, 64)
		ver(not choque.is_empty() and choque.collider == c, id + " corta el haz")
		ver(not alumbra(desde, hasta), id + " tapa a quien está detrás")
		ver(alumbra(desde, desde - a_traves * .7), "delante de " + id + " el haz llega")
	for id in ["tronco_a", "tronco_b", "tronco_c"]:
		var c: StaticBody3D = f.coberturas.filter(func(x): return x.get_meta("id") == id)[0]
		ver(c.collision_layer & 1 != 0, id + " además frena")
	ver(f.arboles > 250 and f.troncos_solidos.size() > 40, "el monte nuevo tiene árboles (%d)" % f.arboles)
	for p in f.troncos_solidos:
		ver(Fondo.al_sendero(Vector3(p.x, 0, p.y)) > 1.2, "un tronco quedó sobre el sendero en " + str(p))
	_monte()
	_techo()

	# 7. El claro: tres estados, tapar con y sin pala.
	ver(f.tierra() == "removida", "la tierra arranca removida")
	ver(solo_visible("removida"), "se ve una sola de las tres tierras")
	await pararse(Fondo.CLARO + Vector3(.6, 0, .2))
	ver(not f.tiene_pala() and not f.tapar() and f.tierra() == "removida", "sin pala no se tapa")
	tiempo(.1)
	ver(f.texto("fondo_tierra") == "", "sin pala la tierra no ofrece nada")
	f.escarbar()
	ver(f.tierra() == "escarbada" and solo_visible("escarbada"), "Chiquito la deja escarbada")
	ver(d.datos.get("fondo_tierra") == "escarbada", "queda en los datos")
	f.escarbar()
	ver(f.tierra() == "escarbada", "escarbar dos veces no cambia nada")
	ver(not f.tapar() and f.tierra() == "escarbada", "escarbada y sin pala, tampoco se tapa")
	var pala: RigidBody3D = j.objetos.nuevo(
		"pala",
		"pala",
		Fondo.CLARO + Vector3(1, .6, 0),
		"escoba",
		Vector3(.03, 1.2, .03),
		"#6b5a45",
		1.4,
		"madera",
		false,
		true
	)
	j.objetos.agarrar(pala)
	ver(f.tiene_pala(), "con la pala en la mano")
	tiempo(.1)
	ver(f.texto("fondo_tierra").begins_with("Tapar"), "con la pala ofrece tapar: " + f.texto("fondo_tierra"))
	ver(not f.tapar() and f.paladas() == 1 and f.tierra() == "escarbada", "primera palada")
	usar("fondo_tierra")
	ver(f.paladas() == 2 and f.tierra() == "escarbada", "segunda palada, por la acción")
	ver(f.tapar() and f.tierra() == "tapada" and solo_visible("tapada"), "a la tercera queda tapada")
	ver(not f.tapar() and f.paladas() == 0, "tapada no se vuelve a tapar")
	tiempo(.1)
	ver(f.texto("fondo_tierra") == "", "tapada no ofrece nada")
	f.escarbar()
	ver(f.tierra() == "tapada", "tapada no se escarba")
	j.objetos.soltar(false)
	for estado in ["removida", "escarbada", "tapada"]:
		f.reponer({"fondo_tierra": estado})
		ver(f.tierra() == estado and solo_visible(estado), "reponer deja la tierra " + estado)
	f.reponer({"fondo_tierra": "cualquiera"})
	ver(f.tierra() == "removida", "un dato raro deja la tierra como estaba al principio")
	# Tapar desde removida (el que no vio escarbar) también lleva tres paladas.
	j.objetos.agarrar(pala)
	f.tapar()
	f.tapar()
	ver(f.tierra() == "removida" and f.tapar() and f.tierra() == "tapada", "de removida a tapada, tres paladas")
	j.objetos.soltar(false)
	f.reponer(d.datos)

	# 8. El rastro de Chiquito es un dato y nada más.
	ver(not f.con_rastro(), "sin rastro hasta que el día lo pida")
	f.rastro(true)
	ver(f.con_rastro() and d.datos.get("fondo_rastro") == true, "el rastro queda en los datos")
	ver(f._rastro.multimesh.instance_count > 150, "hay patas a lo largo del sendero")

	# 9. El cerco: no deja salir y no deja a Nico afuera al activarlo.
	var pasillo := []
	for i in Fondo.SENDERO.size() - 1:
		pasillo.append([Fondo.SENDERO[i], Fondo.SENDERO[i + 1], 4.5])
	var cercos := [
		["el playón", [af.PLAYON], Vector3(0, 0, -24), Vector3(0, 0, -1)],
		["el fondo entero", Fondo.ZONAS, Vector3(40, 0, 40), Vector3(1, 0, 0)],
		["el pasillo del sendero", pasillo, Vector3(-20, 0, 20), Vector3(-1, 0, -1)],
		["el tajamar", [Fondo.ZONAS[2]], Vector3(0, 0, -5), Vector3(1, 0, -1)],
		["el pie del paredón", [Tajamar.CAPTURA], Vector3(-20, 0, 34), Vector3(0, 0, -1)],
	]
	for fila in cercos:
		var nombre: String = fila[0]
		# El que vuelve: estaba afuera cuando se cerró.
		await pararse(fila[2])
		af.cerco(fila[1])
		ver(af.cercado(), "hay cerco en " + nombre)
		ver(
			af.fuera_del_cerco(j.nico.position) < .01,
			"al activar %s Nico queda adentro (%s)" % [nombre, j.nico.position]
		)
		ver(cuerpo_libre(j.nico.position), "y con lugar para el cuerpo en " + nombre)
		await physics_frame
		await physics_frame
		ver(j.nico.position.y > -.2, "y sobre el piso en " + nombre)
		# Empuja hacia afuera un buen rato: no sale.
		var peor := 0.0
		for dir: Vector3 in [fila[3], -fila[3], fila[3].cross(Vector3.UP)]:
			for i in 220:
				j.nico.move_and_collide(dir.normalized() * .06)
				await physics_frame
				peor = maxf(peor, af.fuera_del_cerco(j.nico.position))
		ver(peor < .08, "con %s no se sale (%.2f m afuera)" % [nombre, peor])
		ver(j.nico.position.y > -.2, "ni se cae empujando en " + nombre)
	# Ya adentro, activarlo no lo mueve.
	af.cerco([])
	await pararse(Vector3(0, 0, -10))
	af.cerco([af.PLAYON])
	ver(Vector2(j.nico.position.x, j.nico.position.z + 10.0).length() < .05, "adentro del cerco no lo mueve")
	af.cerco([])
	ver(not af.cercado() and af.fuera_del_cerco(Vector3(500, 0, 500)) == 0.0, "sin zonas, lo suelta")
	await pararse(Vector3(0, 0, -15))
	ver(caminar(Vector3(0, 0, -22)), "suelto, vuelve a salir a la ruta")

	# 10. Guardar y retomar: la tierra, la tranquerita y el rastro vuelven como estaban.
	f.reponer({})
	f.escarbar()
	f.tranquera(true)
	f.rastro(true)
	j.objetos.agarrar(pala)
	f.tapar()
	j.objetos.soltar(false)
	d.guardar()
	var hoja: float = f._hoja.rotation.y
	await escena()
	ver(d.guardada(), "hay partida para continuar")
	await campana(j, true)
	f = j.fondo
	ver(f.tierra() == "escarbada" and solo_visible("escarbada"), "al retomar la tierra sigue escarbada: " + f.tierra())
	ver(f.paladas() == 1, "con su palada a medias")
	ver(f.tranquera_abierta() and is_equal_approx(f._hoja.rotation.y, hoja), "la tranquerita sigue abierta")
	ver(f.con_rastro(), "y el rastro, puesto")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("FONDO | errores=", fallos)
	quit(1 if fallos else 0)


## Una sola de las tres tierras a la vista: la de ese estado.
func solo_visible(estado: String) -> bool:
	for id in f._tierras:
		if f._tierras[id].visible != (id == estado):
			return false
	return true


## Como Linterna.alumbra(): el punto se ve desde el foco si no hay nada de las capas 1 y 64 en el medio.
func alumbra(desde: Vector3, punto: Vector3) -> bool:
	return rayo(desde, punto, 1 | 64).is_empty()


## Cada tramo de la tira, de a dos metros, lo camina alguien de la gente (personas._pisable).
func pisable(tira: Array) -> bool:
	var bien := true
	for i in tira.size() - 1:
		var a: Vector3 = tira[i]
		var b: Vector3 = tira[i + 1]
		var n := ceili(a.distance_to(b) / 2.0)
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			p.y = PISO
			q.y = PISO
			if not j.gente._pisable(p, q) or not j.gente._pisable(q, p):
				printerr("  no se pisa de ", p, " a ", q)
				bien = false
	return bien


## Adentro de lo que se camina por atrás: las zonas del fondo o el playón (se pasa por la boca).
func caminable(p: Vector3) -> bool:
	return Fondo.en_fondo(p) or af.PLAYON.grow(.3).has_point(Vector2(p.x, p.z))


## El monte vestido (fondo_monte.gd): sólo dibujo, con el material de lo plantado, barato y fuera de lo
## que se deja libre (el sendero, la huella, el claro y los pasillos). Sin relieve queda el de antes.
func _monte():
	var m = f.monte
	if not (j.afueras and j.afueras.relieve):
		ver(m == null and f.raiz.get_node_or_null("copas") != null, "sin relieve queda el monte de antes")
		return
	ver(m != null, "el monte está vestido")
	var cuenta: Dictionary = m.cuenta_monte()
	print("  monte: ", cuenta)
	# Las copas en paraguas y la segunda fila (4.1.3) más lo que cuelga y trepa (fondo_colgantes.gd).
	ver(cuenta.cartas > 8000 and cuenta.cartas < 52000, "%d cartas en el monte" % cuenta.cartas)
	ver(cuenta.triangulos < 320000, "%d triángulos en el monte" % cuenta.triangulos)
	ver(
		m.solidas.size() <= 16 and m.mallas.size() <= 16,
		"%d mallas sólidas y %d de cartas" % [m.solidas.size(), m.mallas.size()]
	)
	ver(m.find_children("*", "CollisionObject3D", true, false).is_empty(), "el monte no suma colisión")
	ver(m.find_children("*", "Light3D", true, false).is_empty(), "el monte no suma luces")
	for n: GeometryInstance3D in m.solidas + m.mallas:
		ver(n.material_override == j.afueras.relieve.plantas.material, "%s lleva el material de lo plantado" % n.name)
		ver(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s no proyecta sombra" % n.name)
	for n in m.mallas:
		ver(n.visibility_range_end > 0.0, "%s se corta lejos" % n.name)
	var malas := {"sendero": 0, "huella": 0, "pasillo": 0, "claro": 0, "alto_al_sendero": 0, "copa_baja": 0}
	for n in m.mallas:
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var t: Transform3D = n.global_transform * mm.get_instance_transform(i)
			# Las hojas de una copa pueden cruzar por arriba de lo que se camina, pero nunca por debajo de 2,6 m.
			if mm.get_instance_custom_data(i).a == 0.0:
				var bajo: float = t.origin.y - .5 * (absf(t.basis.x.y) + absf(t.basis.y.y))
				if bajo < 2.6 and Fondo.en_fondo(Vector3(t.origin.x, 0, t.origin.z)):
					malas.copa_baja += 1
				continue
			var q := Vector2(t.origin.x, t.origin.z)
			if Fondo._a_tira(q, Fondo.SENDERO) < Fondo.LIBRE_SENDERO:
				malas.sendero += 1
			if Fondo._a_tira(q, Fondo.HUELLA_VIEJA) < Fondo.LIBRE_HUELLA:
				malas.huella += 1
			if f._en_pasillo(q):
				malas.pasillo += 1
			if f._en_claro(q):
				malas.claro += 1
			var p := Vector3(q.x, 0, q.y)
			var punta: float = t.origin.y + .5 * absf(t.basis.y.y)
			if Fondo.en_fondo(p) and Fondo.al_sendero(p) < Fondo.SIN_MATAS and punta > 1.0:
				malas.alto_al_sendero += 1
	print("  matas del monte donde no deben: ", malas)
	for motivo in malas:
		ver(malas[motivo] == 0, "ninguna mata del monte en «%s» (%d)" % [motivo, malas[motivo]])
	# Lo que cuelga y lo que trepa (fondo_colgantes.gd): sobre lo que se camina nada baja de ALTO_LIBRE.
	var colgantes = m.get_meta("colgantes", null)
	var especies: Dictionary = cuenta.especies
	ver(
		colgantes != null and especies.get("barba de viejo", 0) > 150 and especies.get("cortina", 0) > 10,
		"el monte tiene barba de viejo, enredaderas y ramas secas"
	)
	var bajos := 0
	for pieza in colgantes.piezas if colgantes else []:
		var q: Vector2 = pieza[0]
		var libre: bool = Fondo.en_fondo(Vector3(q.x, 0, q.y)) or f._despejado(q, true) or f._en_pasillo(q)
		if libre and pieza[1] < colgantes.ALTO_LIBRE - .01:
			bajos += 1
	ver(bajos == 0, "nada de lo que cuelga baja sobre lo que se camina (%d)" % bajos)
	# El perfil: Baja ralea y acorta.
	m.calidad(.35, .7)
	var quedan := 0
	var total := 0
	for n in m.mallas:
		var mm: MultiMesh = n.multimesh
		total += mm.instance_count
		quedan += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	ver(
		quedan < total * .8 and m.mallas[0].visibility_range_end < m.RANGO,
		"en Baja quedan %d cartas de %d" % [quedan, total]
	)
	m.calidad(1.0, 1.0)


## El techo de ramas sobre el camino (fondo_techo.gd): sólo dibujo, sin sombra, cierra el cielo sin bajar
## sobre lo que se camina y deja abiertos el claro y el tajamar.
func _techo():
	var t = f.techo
	if not (j.afueras and j.afueras.relieve):
		ver(t == null, "sin relieve no hay techo")
		return
	if OS.has_environment("TN_SIN_TECHO"):
		return
	ver(t != null, "el camino tiene techo")
	var cuenta: Dictionary = t.cuenta_techo()
	print("  techo: ", cuenta)
	ver(
		cuenta.cierre >= t.CIERRE.x and cuenta.cierre <= t.CIERRE.y,
		"el techo tapa el %d %% del cielo sobre el camino" % roundi(cuenta.cierre * 100.0)
	)
	ver(
		cuenta.cartas < 9000 and cuenta.triangulos < 60000,
		"%d cartas y %d triángulos" % [cuenta.cartas, cuenta.triangulos]
	)
	ver(t.find_children("*", "CollisionObject3D", true, false).is_empty(), "el techo no suma colisión")
	ver(t.find_children("*", "Light3D", true, false).is_empty(), "el techo no suma luces")
	for n: GeometryInstance3D in t.solidas + t.mallas:
		ver(n.material_override == j.afueras.relieve.plantas.material, "%s lleva el material de lo plantado" % n.name)
		ver(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s no proyecta sombra" % n.name)
		ver(n.visibility_range_end > 0.0, "%s se corta lejos" % n.name)
	var malas := {"bajo": 0, "claro": 0, "tajamar": 0}
	for n in t.mallas:
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var x: Transform3D = n.global_transform * mm.get_instance_transform(i)
			var q := Vector2(x.origin.x, x.origin.z)
			var abajo: float = x.origin.y - .5 * (absf(x.basis.x.y) + absf(x.basis.y.y))
			if Fondo.en_fondo(Vector3(q.x, 0, q.y)) and Fondo.al_sendero(Vector3(q.x, 0, q.y)) < 3.0 and abajo < 2.6:
				malas.bajo += 1
			if f._en_claro(q):
				malas.claro += 1
			if Fondo.ABRA_TAJAMAR.has_point(q):
				malas.tajamar += 1
	print("  hojas del techo donde no deben: ", malas)
	for motivo in malas:
		ver(malas[motivo] == 0, "ninguna hoja del techo en «%s» (%d)" % [motivo, malas[motivo]])
	t.calidad(.35, .7)
	var quedan := 0
	var total := 0
	for n in t.mallas:
		var mm: MultiMesh = n.multimesh
		total += mm.instance_count
		quedan += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	ver(quedan < total * .8, "en Baja quedan %d hojas del techo de %d" % [quedan, total])
	t.calidad(1.0, 1.0)
