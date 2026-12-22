extends "res://pruebas/arnes.gd"
## El tránsito del playón (desvio_actores.gd, playa.gd): las visitas y el Renault recorren sus curvas de
## verdad con la caja de todo lo que se dibuja del vehículo, y nada sólido (la isla, el pilar, las paredes)
## queda adentro ni al ras. El que baja camina siempre fuera de la chapa y de la isla, queda atendible, y el
## pico llega a la boca del tanque de cada modelo.
const Autos = preload("res://desvio_auto.gd")
const Generador = preload("res://generador.gd")
const Vecinos = preload("res://vecinos.gd")
## Lo que viene en los días y lo que las demás pruebas traen.
const MODELOS := ["feria", "rural", "camion", "pickup", "sedan"]
const PASO := .1
## Aire alrededor de un vehículo en marcha y entre la isla y uno parado, en metros.
const AIRE := .25
const PASILLO := 1.2
## Lo que ocupa de costado el que baja.
const CUERPO := .25
## Media isla (el cordón pintado) y su centro.
const ISLA := Rect2(2.259, -11.558, 1.482, 2.556)
var puesta
var espacio: PhysicsDirectSpaceState3D
var ajenos: Array[RID] = []


## La caja, en los ejes del vehículo, de todo lo que se dibuja de él con la puerta cerrada.
func medir(auto: Node3D) -> AABB:
	var caja := AABB()
	for m in auto.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var suya: AABB = (auto.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
		caja = suya if caja.size == Vector3.ZERO else caja.merge(suya)
	return caja


## Qué cuerpo sólido hay a menos de `aire` de la caja en esa pose. "" si ninguno.
func toca(pose: Transform3D, caja: AABB, aire: float) -> String:
	var forma := BoxShape3D.new()
	# Desde cinco centímetros del piso: el cordón de la isla cuenta, el pavimento no.
	var alto := caja.end.y - .05
	forma.size = Vector3(caja.size.x + aire * 2., alto, caja.size.z + aire * 2.)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	var medio := caja.get_center()
	q.transform = pose * Transform3D(Basis.IDENTITY, Vector3(medio.x, .05 + alto * .5, medio.z))
	q.collision_mask = 1
	q.exclude = ajenos
	for r in espacio.intersect_shape(q, 4):
		return "%s en %s" % [r.collider.get_path(), r.collider.global_position]
	return ""


## Recorre la curva por la distancia real, como la recorre el vehículo.
func barrer(curva: Curve3D, caja: AABB, rotulo: String, reversa := false):
	var largo := curva.get_baked_length()
	var hechos := 0
	for i in int(largo / PASO) + 1:
		var pose := curva.sample_baked_with_rotation(minf(largo, i * PASO), true)
		if absf(pose.origin.x) > 24. or pose.origin.z < -26.:
			continue
		if reversa:
			pose.basis = pose.basis.rotated(Vector3.UP, PI)
		hechos += 1
		var que := toca(pose, caja, AIRE)
		if que != "":
			ver(false, "%s pasa a menos de %.2f m de %s, en %s" % [rotulo, AIRE, que, pose.origin])
			return
	ver(hechos > 60, "%s cruza el playón (%d poses)" % [rotulo, hechos])


## Metros en planta de `p` a un rectángulo (cero adentro).
func a_rect(r: Rect2, p: Vector2) -> float:
	return p.distance_to(p.clamp(r.position, r.end))


func a_chapa(auto: Node3D, caja: AABB, p: Vector3) -> float:
	var q := auto.global_transform.affine_inverse() * p
	return a_rect(Rect2(caja.position.x, caja.position.z, caja.size.x, caja.size.z), Vector2(q.x, q.z))


## Corre la puesta hasta que se cumpla y devuelve [lo más cerca de la chapa, lo más cerca de la isla].
func seguir(caja: AABB, hasta: Callable) -> Array:
	var cerca := [INF, INF]
	for i in ceili(90. / DT):
		j.gente._process(DT)
		puesta._process(DT)
		if puesta.estado in ["baja", "camina", "espera", "vuelve", "sube"]:
			var p: Vector3 = j.gente.posicion(puesta._id)
			cerca[0] = minf(cerca[0], a_chapa(puesta.auto_actual, caja, p))
			cerca[1] = minf(cerca[1], a_rect(ISLA, Vector2(p.x, p.z)))
		if hasta.call():
			return cerca
	ver(false, "la visita no se quedó en " + puesta.estado)
	return cerca


func probar():
	await escena()
	await campana(j, false, true)
	puesta = d.elenco
	momento(j, "noche")
	j.nico.position = Vector3(-3, 0, 1)
	for i in 4:
		await physics_frame
	espacio = j.playa.get_world_3d().direct_space_state
	# Las paredes invisibles del borde no son de verdad: los autos entran y salen por la ruta.
	for t in j.playa.topes:
		ajenos.append(t.get_rid())
	pilar()
	for modelo in MODELOS:
		await visita(modelo)
	renault()
	puesta.fase("")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("TRANSITO | errores=", fallos)
	quit(1 if fallos else 0)


## El pilar es sólido, está donde dice y la llave se alcanza parado enfrente.
func pilar():
	var forma := AABB(Vector3(-.2, 0, -.1), Vector3(.4, 1.6, .2))
	var hay := toca(Transform3D(Basis.IDENTITY, Generador.PILAR), forma, 0.)
	ver(hay.contains("Pilar"), "la prueba ve el pilar (%s)" % hay)
	ver(toca(Transform3D(Basis.IDENTITY, Vector3(3, 0, -9.2)), forma, 0.) != "", "la prueba ve la isla")
	var parado := Generador.PILAR + Vector3(0, 0, 1.1)
	ver(toca(Transform3D(Basis.IDENTITY, parado), forma, .1) == "", "hay lugar para pararse frente a la llave")
	j.generador.pilar(true)
	ver(mira(parado + Vector3.UP * 1.6, Generador.PILAR + Vector3(0, 1., .36)) == "pilar_llave", "la llave se alcanza")
	j.generador.pilar(false)


## El id de lo primero que encuentra la vista de `ojo` a `punto`.
func mira(ojo: Vector3, punto: Vector3) -> String:
	var q := PhysicsRayQueryParameters3D.create(ojo, ojo + (punto - ojo).normalized() * 2.6, 3)
	q.collide_with_areas = true
	var r := espacio.intersect_ray(q)
	return "" if r.is_empty() else str(r.collider.get_meta("id", r.collider.name))


func visita(modelo: String):
	var caja := AABB()
	for desde in ["oeste", "este"]:
		puesta.visitar({"quien": "cliente", "auto": modelo, "desde": desde})
		if caja.size == Vector3.ZERO:
			caja = medir(puesta.auto_actual)
		barrer(puesta._curva, caja, "%s que llega del %s" % [modelo, desde])
	ver(caja.size.x > 1.6 and caja.size.z > 3.6, "%s medido: %s" % [modelo, caja.size])
	# Baja y camina hasta el surtidor.
	var cerca := seguir(caja, func(): return puesta.listo())
	ver(cerca[0] >= CUERPO, "el que baja de %s no pisa la chapa (%.2f m)" % [modelo, cerca[0]])
	ver(cerca[1] >= CUERPO, "ni la isla (%.2f m)" % cerca[1])
	parado(modelo, caja)
	# Atendible: desde donde se para Nico a despachar, la vista llega a la persona.
	for i in 3:
		await physics_frame
	var quien: Vector3 = j.gente.posicion("cliente")
	ver(j.gente._actores.cliente.area.collision_layer == 2, "la visita de %s se puede usar" % modelo)
	ver(mira(Vector3(3.18, 1.6, -8.29), quien + Vector3.UP * 1.2) == "cliente", "Nico alcanza al de %s" % modelo)
	ver(mira(Vector3(3.18, 1.6, -8.29), Vector3(3, 1.21, -10)) == "surtidor2", "y al surtidor")
	# Vuelve, sube y se va por las tres salidas.
	puesta.despedir()
	cerca = seguir(caja, func(): return puesta.estado == "sale")
	ver(cerca[0] >= CUERPO, "el que sube a %s no pisa la chapa (%.2f m)" % [modelo, cerca[0]])
	ver(cerca[1] >= CUERPO, "ni la isla al volver (%.2f m)" % cerca[1])
	for hacia in ["este", "oeste", "pueblo"]:
		puesta.visita.hacia = hacia
		puesta._salir()
		barrer(puesta._curva, caja, "%s que sale al %s" % [modelo, hacia])
	puesta._limpiar()
	# El que no carga va a la ventanilla también por fuera de la chapa.
	puesta.visitar({"quien": "cliente", "auto": modelo, "carga": false}, true)
	puesta.despedir()
	cerca = seguir(caja, func(): return puesta.estado == "sale")
	ver(cerca[0] >= CUERPO, "de la ventanilla a %s sin pisar la chapa (%.2f m)" % [modelo, cerca[0]])
	puesta._limpiar()


## Estacionado: el pasillo contra la isla y el pico adentro de la boca.
func parado(modelo: String, caja: AABB):
	var auto: Node3D = puesta.auto_actual
	var aire := INF
	for i in 27:
		aire = minf(aire, a_chapa(auto, caja, Vector3(ISLA.end.x, 0, lerpf(ISLA.position.y, ISLA.end.y, i / 26.))))
	ver(aire >= PASILLO, "entre la isla y %s se pasa (%.2f m)" % [modelo, aire])
	# El pasajero viene de la garita y vuelve por el mismo camino.
	var margen := INF
	for i in range(1, Vecinos.CAMINO.size()):
		var a: Vector3 = Vecinos.CAMINO[i - 1]
		var b: Vector3 = Vecinos.CAMINO[i]
		var pasos := ceili(a.distance_to(b) / PASO)
		for k in pasos + 1:
			margen = minf(margen, a_chapa(auto, caja, a.lerp(b, float(k) / pasos)))
	ver(margen >= CUERPO + AIRE, "el pasajero pasa junto a %s (%.2f m)" % [modelo, margen])
	var a_auto: Transform3D = auto.global_transform.affine_inverse() * j.playa._en_uso.global_transform
	var punta: Vector3 = a_auto * j.playa.PICO_PUNTA
	var mango: Vector3 = a_auto * j.playa.PICO_MANGO
	var ancho: float = Autos.DATOS[modelo][2]
	ver(punta.x > -ancho and mango.x < caja.position.x, "el pico entra en %s y el mango queda afuera" % modelo)
	# Donde el pico cruza la chapa está la boca.
	var cruce := mango.lerp(punta, (-ancho - mango.x) / (punta.x - mango.x))
	var falta := Vector2(cruce.y - Autos.BOCA.y, cruce.z - Autos.BOCA.z)
	ver(absf(falta.x) < .04 and absf(falta.y) < .05, "y da en la boca del tanque (%s)" % falta)


## El Renault usa los mismos puntos de paso, con su propio movimiento.
func renault():
	var pl = j.playa
	for t in pl.coche.get_children():
		if t is StaticBody3D:
			ajenos.append(t.get_rid())
	pl.estacionar("dos")
	var caja := AABB(Vector3(-.9, 0, -2.08), Vector3(1.8, 1.43, 4.16))
	ver(toca(pl.coche.global_transform, caja, AIRE) == "", "el Renault estacionado queda libre")
	for tramo in [["ruta", "dos"], ["dos", "descanso"]]:
		pl.estacionar(tramo[0])
		pl.trasladar(tramo[1])
		pl._trayecto.pause()
		var malo := ""
		for i in 400:
			if not pl.moviendo:
				break
			pl._trayecto.custom_step(DT * .5)
			# El tope de cemento del descanso se arrima a propósito.
			var lejos: bool = pl.coche.position.distance_to(pl.POS_DESCANSO) > 3.
			if lejos and pl.coche.position.x < 24. and malo == "":
				malo = toca(pl.coche.global_transform, caja, AIRE)
		ver(malo == "", "el Renault de %s a %s pasa libre: %s" % [tramo[0], tramo[1], malo])
		ver(not pl.moviendo, "y llega")
	pl.estacionar("ruta")
