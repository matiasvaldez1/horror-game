extends "res://pruebas/arnes_dias.gd"
## El jugador despistado recorre «Ahora no». Para cada tramo de la tabla, tres jugadores: el que no hace
## nada, el que se va lo más lejos que puede y el que toca todo lo que tiene cerca. Ninguno puede trabar la
## historia: el objetivo nunca queda vacío ni pasan más de 100 s sin una pista. Los pasos con tope se
## resuelven a tiempo. Las acciones obligatorias del primer turno esperan a Nico y la elección del final
## sigue ofrecida hasta que alguien elija.
## También comprueba que toda acción de un paso se pueda alcanzar: hay camino pisable desde la entrada
## del tramo hasta menos de 1,6 m de la zona y, desde ahí, la mirada llega a la zona sin un cuerpo en el medio.
## Segundos que un jugador perdido aguanta sin ninguna pista nueva; y en la espera del final.
const SIN_PISTA := 100.0
const SIN_PISTA_ESPERA := 40.0
## Lo que se simula el tramo que espera al jugador: tiene que seguir ahí.
const ESPERA := 240.0
const LEJOS := Vector3(46.5, 0, 66.0)
## Dónde se busca camino: la estación con su playón y el costado del depósito.
const ZONA := Rect2(-22, -24, 46, 40)
const CELDA := .5
const ALCANCE := 1.6
var mudo := 0.0
var peor_mudo := 0.0
var peor_total := 0.0
var _aviso := ""
var _aviso_t := 0.0
var _habladas := 0
## Celdas pisables desde cada sitio de entrada: {sitio: {celda: altura del piso}}.
var _alcanzable := {}


## Un objetivo visible orienta mientras siga vigente, aun sin repetir avisos.
func mirar():
	var texto: String = j.hud.texto.text
	var tiempo_aviso: float = j.hud.tiempo
	var nueva: bool = texto != "" and (texto != _aviso or tiempo_aviso > _aviso_t + .5)
	if j.hud.objetivo.visible and j.hud.objetivo.text != "" and j.hud.objetivo.text == d.indicador():
		nueva = true
	if j.ui.modo == "dialogo" and d.paso == "eleccion":
		nueva = true
	if d.habladas != _habladas:
		nueva = true
	_habladas = d.habladas
	_aviso = texto
	_aviso_t = tiempo_aviso
	if nueva:
		mudo = 0.0
	else:
		mudo += PASO
		peor_mudo = maxf(peor_mudo, mudo)


func olvidar():
	mudo = 0.0
	peor_mudo = 0.0
	_aviso = ""
	_aviso_t = 0.0
	_habladas = d.habladas


## Toca todo lo que tiene a menos de nueve metros, en cualquier orden y sin leer nada.
func tocar_todo() -> int:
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
		if j.ui.modo != "" or j.lectura != "" or d.final != "":
			break
		j.blanco = a
		j.pista()
		j.usar(a)
		tocadas += 1
		for n in 5:
			j.tick(PASO)
	if j.objetos.mano:
		j.objetos.soltar(false)
	soltar_pantallas()
	return tocadas


## Un jugador en un tramo. Devuelve una línea para el informe.
func jugador(i: int, quien: String) -> String:
	var fila: Array = DiasDev.ESCENAS[i]
	var tramo: String = fila[0]
	var dia: int = Tramos.dia(tramo)
	var espera: bool = Tramos.rasgo(tramo, "espera")
	saltar(i)
	ver(d.fase == tramo and d.paso == fila[1], "salto a " + fila[2])
	ver(d.meta() != "", "objetivo vacío al llegar a " + fila[2])
	var tocadas := 0
	if quien == "lejos":
		j.nico.position = LEJOS
		j.vecinos._alrededor(j.nico.position)
	elif quien == "toca" and not espera:
		tocadas = tocar_todo()
	olvidar()
	var tope_total := tiempo_del_tramo(tramo)
	var cobro: bool = tramo == "mar_caja" and (d.fase != tramo or j.mostrador.cobrado())
	if espera:
		tope_total = ESPERA
	var t := 0.0
	var paso: String = d.paso
	var en_paso := 0.0
	var pasos := 1
	while t < tope_total and d.activo and d.fase == tramo and d.dia == dia and d.final == "":
		j.tick(PASO)
		mirar()
		t += PASO
		en_paso += PASO
		if d.paso != paso or d.fase != tramo:
			ver(
				en_paso <= d._dias[dia].tope(paso)[1] + 1.0,
				"%s / %s tardó %.0f s en seguir (%s)" % [tramo, paso, en_paso, quien]
			)
			paso = d.paso
			en_paso = 0.0
			pasos += 1
		if int(t / 5.0) != int((t - PASO) / 5.0) and d.fase == tramo:
			ver(d.meta() != "", "objetivo vacío en %s / %s (%s)" % [tramo, d.paso, quien])
		if not espera and j.ui.modo == "dialogo":
			# Quien no sabe qué hacer con una pregunta contesta lo primero.
			soltar_pantallas()
	var termino: bool = d.fase != tramo or d.dia != dia or d.final != ""
	if espera:
		ver(not termino, "%s sigue sin que nadie elija (%s)" % [tramo, quien])
		ver(d.paso == "eleccion" and d.final == "", "la elección sigue esperando (%s): %s" % [quien, d.paso])
		ver(j.ui.modo == "dialogo", "la elección sigue ofrecida (%s)" % quien)
		ver(peor_mudo <= SIN_PISTA_ESPERA, "%s mudo %.0f s (%s)" % [tramo, peor_mudo, quien])
	elif tramo in ["mar_surtidor", "mar_fijo"] or (tramo == "mar_caja" and not cobro):
		var pendiente: String = {"mar_surtidor": "llegada", "mar_fijo": "cerrar", "mar_caja": "cobrar"}[tramo]
		ver(not termino and d.paso == pendiente, "%s espera en %s (%s)" % [tramo, pendiente, quien])
		ver(peor_mudo <= SIN_PISTA, "%s sin pista %.0f s (%s)" % [tramo, peor_mudo, quien])
	else:
		ver(termino, "%s no termina solo en %.0f s (%s): quedó en %s" % [tramo, tope_total, quien, d.paso])
		ver(peor_mudo <= SIN_PISTA, "%s sin pista %.0f s (%s)" % [tramo, peor_mudo, quien])
	peor_total = maxf(peor_total, peor_mudo)
	soltar_pantallas()
	return (
		"%s %.0fs/%d pasos mudo=%.0fs%s"
		% [quien, t, pasos, peor_mudo, (" tocó %d" % tocadas) if quien == "toca" else ""]
	)


# --- Alcanzabilidad -------------------------------------------------------


func _piso(q: Vector2) -> float:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var desde := Vector3(q.x, 2.2, q.y)
	var piso := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 3.0, 1))
	return piso.position.y if not piso.is_empty() and piso.normal.y > .8 else INF


## Todas las celdas a las que se llega caminando desde un punto, con las dos puertas abiertas.
func _inundar(desde: Vector3) -> Dictionary:
	var inicio := Vector2i(roundi(desde.x / CELDA), roundi(desde.z / CELDA))
	var vistas := {inicio: _piso(Vector2(inicio) * CELDA)}
	if vistas[inicio] == INF:
		return {}
	var cola: Array[Vector2i] = [inicio]
	while not cola.is_empty():
		var c: Vector2i = cola.pop_back()
		var a := Vector3(c.x * CELDA, vistas[c], c.y * CELDA)
		for paso in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + paso
			var q := Vector2(n) * CELDA
			if vistas.has(n) or not ZONA.has_point(q):
				continue
			var alto := _piso(q)
			if alto == INF or not j.gente._pisable(a, Vector3(q.x, alto, q.y)):
				continue
			vistas[n] = alto
			cola.append(n)
	return vistas


## Hay una celda alcanzable a menos de 1,6 m de la zona desde donde la mirada le pega sin nada en el medio.
func _alcanza(celdas: Dictionary, zona: Area3D) -> bool:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var centro: Vector3 = zona.global_position
	if zona.get_child_count() > 0 and zona.get_child(0) is CollisionShape3D:
		centro = zona.get_child(0).global_position
	var radio := ceili(ALCANCE / CELDA)
	var medio := Vector2i(roundi(centro.x / CELDA), roundi(centro.z / CELDA))
	for dx in range(-radio, radio + 1):
		for dz in range(-radio, radio + 1):
			var c := medio + Vector2i(dx, dz)
			if not celdas.has(c):
				continue
			var pie := Vector3(c.x * CELDA, celdas[c], c.y * CELDA)
			if Vector2(pie.x - centro.x, pie.z - centro.z).length() > ALCANCE:
				continue
			var ojos: Vector3 = pie + Vector3.UP * j.nico.altura
			var rayo := PhysicsRayQueryParameters3D.create(ojos, ojos + (centro - ojos) * 1.05, 1 | 2)
			rayo.collide_with_areas = true
			var golpe := espacio.intersect_ray(rayo)
			if not golpe.is_empty() and golpe.collider == zona:
				return true
	return false


## Cada acción de cada paso: la zona existe en ese paso, se llega caminando y se la puede mirar.
func alcanzabilidad() -> int:
	var revisadas := 0
	for i in DiasDev.ESCENAS.size():
		var fila: Array = DiasDev.ESCENAS[i]
		var dia: int = Tramos.dia(fila[0])
		var entrada: Array = DiasDev.PUNTOS.get(fila[3], Escenas.SITIOS.get(fila[3]))
		for f in d._dias[dia].pasos()[fila[0]]:
			if f[1] == "":
				continue
			saltar(i)
			d.objetivo(f[0], false)
			Escenas.abrir(j, "frente")
			Escenas.abrir(j, "servicio")
			for n in 3:
				await physics_frame
			if not _alcanzable.has(fila[3]):
				_alcanzable[fila[3]] = _inundar(entrada[0])
				ver(
					_alcanzable[fila[3]].size() > 200,
					"desde %s casi no se camina: %d celdas" % [fila[3], _alcanzable[fila[3]].size()]
				)
			var zona: Area3D
			for a in get_nodes_in_group("interactivos"):
				if a.get_meta("id", "") == f[1] and a.is_inside_tree() and a.collision_layer != 0:
					zona = a
					break
			revisadas += 1
			if zona == null:
				ver(false, "%s / %s pide la zona «%s» y no está" % [fila[0], f[0], f[1]])
				continue
			# Las zonas temporales sólo ofrecen la acción cuando llega el auto o suena el teléfono.
			if [fila[0], f[0]] in [["mar_surtidor", "cargar"], ["mar_fijo", "suena"]]:
				for k in 400:
					if d.texto(f[1]) != "" or d.paso != f[0]:
						break
					j.tick(PASO)
			ver(d.texto(f[1]) != "", "%s / %s no ofrece su acción en «%s»" % [fila[0], f[0], f[1]])
			ver(
				_alcanza(_alcanzable[fila[3]], zona),
				"%s / %s: no se alcanza «%s» desde %s" % [fila[0], f[0], f[1], fila[3]]
			)
	return revisadas


func probar():
	await escena()
	# Es una prueba de la campaña: los días corren con su puesta.
	d.set_meta(&"puesta", true)
	await campana(j, false, true)
	soltar_pantallas()
	ver(DiasDev.ESCENAS.size() >= Tramos.TRAMOS.size(), "hay una fila del panel por tramo")
	var esperas := 0
	# 1. Los tres jugadores en cada tramo de la tabla.
	for fila_tramo in Tramos.TRAMOS:
		var tramo: String = fila_tramo[0]
		var i: int = DiasDev.fila(tramo)
		ver(i >= 0, "el tramo %s tiene fila en el panel" % tramo)
		if i < 0:
			continue
		esperas += int(fila_tramo[8])
		var informe := PackedStringArray()
		for quien in ["quieto", "lejos", "toca"]:
			informe.append(jugador(i, quien))
		print("%-15s %s" % [tramo, "   ".join(informe)])
	ver(esperas == 1, "solo el tramo de la decisión final deja abierto el diálogo indefinidamente")
	# 2. En la espera, elegir sí termina: entregarse y huir, las dos.
	for cual in [[0, "entrega"], [2, "huida"]]:
		saltar(DiasDev.fila("sab_final"))
		correr(2)
		ver(j.ui.modo == "dialogo", "la elección está ofrecida")
		j.ui.aceptada.emit(cual[0])
		var t := 0.0
		var pulsaciones := 0
		while d.final == "" and t < 400.0:
			correr(1)
			t += 1.0
			# Huir se ejecuta: cada golpe espera la tecla de usar, como la elección. Quien la aprieta, termina.
			if d.paso == "huida" and j.ui.modo == "plano" and j.finales.golpes < 3:
				j.ui.saltar_plano.emit()
				pulsaciones += 1
		ver(d.final == cual[1], "elegir %s termina la partida (%s)" % [cual[1], d.final])
		if cual[1] == "huida":
			ver(j.finales.golpes == 3, "huir pide tres pulsaciones: %d (%d)" % [j.finales.golpes, pulsaciones])
	# 3. Toda acción obligatoria se alcanza.
	var revisadas: int = await alcanzabilidad()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print(
		"DESPISTADO | tramos=",
		Tramos.TRAMOS.size(),
		" acciones=",
		revisadas,
		" peor silencio=%.0f s" % peor_total,
		" errores=",
		fallos
	)
	quit(1 if fallos else 0)
