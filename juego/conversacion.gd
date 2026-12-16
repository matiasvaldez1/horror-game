extends Node
## Cámara de las charlas. Entra suave, encuadra la cara, deja espiar un poco y vuelve.

const ALTO := 52.0
const ENTRADA := .6
const SALIDA := .4
# Dejar aire hacia el auto o la ruta. Al volver Beto, el centro queda para la capucha.
const AIRE := {"cliente": .13, "don_oscar": -.10, "mariana": .17, "ruben": -.14, "viajero": .15}
var j
var activo := false
var saliendo := false
var actor := ""
var barras := 0.0
var foco := 0.0
var _yaw0 := 0.0
var _pitch0 := 0.0
var _fov0 := 65.0
var _mira := Vector2.ZERO
var _ojos := Vector3.ZERO
var _lado0 := Vector2.ZERO
var _salida0 := 0.0
var _lado_salida := Vector2.ZERO
var _fov_salida := 0.0
var _lente := 0.0
var arriba: ColorRect
var abajo: ColorRect


func montar(juego):
	j = juego
	arriba = j.hud.rect(j.hud, Vector2(0, -ALTO), Vector2(1152, ALTO), Color("#020304"))
	abajo = j.hud.rect(j.hud, Vector2(0, 648), Vector2(1152, ALTO), Color("#020304"))


## Devuelve true si la charla ya estaba en pantalla, para no repetir la entrada del panel.
func empezar(id: String) -> bool:
	var seguia := activo and barras > 0.0 and actor == id
	if actor != "" and id != actor:
		_soltar_mirada(actor)
	if not seguia:
		foco = 0.0
		_yaw0 = j.nico.rotation.y
		_pitch0 = j.nico.cam.rotation.x
		_fov0 = j.nico.cam.fov
		_lado0 = Vector2(j.nico.cam.position.x, j.nico.cam.position.z)
		_mira = Vector2.ZERO
	actor = id
	if not seguia and actor != "":
		_ojos = _cabeza()
		_lente = 0.0
	activo = true
	saliendo = false
	if actor != "" and j.gente.has_method("mirar"):
		j.gente.mirar(actor, j.nico.cam)
	return seguia


func terminar():
	if not activo:
		return
	saliendo = true
	_salida0 = barras
	_lado_salida = Vector2(j.nico.cam.position.x, j.nico.cam.position.z)
	_fov_salida = j.nico.cam.fov
	# Si la respuesta abre otra línea en el mismo cuadro, la charla sigue sin cortar.
	await get_tree().process_frame
	if not saliendo:
		return
	var quien := actor
	get_tree().create_timer(2.5).timeout.connect(
		func():
			if actor != quien:
				_soltar_mirada(quien)
	)


func _soltar_mirada(id: String):
	if id != "" and j.gente.has_method("mirar"):
		j.gente.mirar(id, null)


func cortar():
	if actor != "":
		_soltar_mirada(actor)
	_asomarse(Vector2.ZERO)
	j.nico.cam.fov = j.nico.campo_visual
	activo = false
	saliendo = false
	barras = 0.0
	actor = ""
	_ubicar_barras()


func _asomarse(lado: Vector2):
	var nico = j.nico
	# Desde posiciones raras al lado de una pared, recortar la asomada antes de
	# que la lente la atraviese. La salida también puede coincidir con un paso.
	if not lado.is_zero_approx():
		var origen: Vector3 = nico.to_global(Vector3.UP * nico.cam.position.y)
		var destino: Vector3 = nico.to_global(Vector3(lado.x, nico.cam.position.y, lado.y))
		destino += origen.direction_to(destino) * .085
		var espacio: PhysicsDirectSpaceState3D = nico.get_world_3d().direct_space_state
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(origen, destino, 1))
		if not r.is_empty():
			lado = lado.limit_length(maxf(0.0, origen.distance_to(r.position) - .085))
	nico.cam.position.x = lado.x
	nico.cam.position.z = lado.y


func _cerca() -> bool:
	if actor == "" or not j.gente.is_inside_tree():
		return false
	return _cabeza().distance_to(j.nico.cam.global_position) < 4.1


func _cabeza() -> Vector3:
	if j.gente.has_method("cabeza_global"):
		return j.gente.cabeza_global(actor)
	return j.gente.posicion(actor) + Vector3.UP * 1.55


func _ubicar_barras():
	var e := smoothstep(0.0, 1.0, barras)
	arriba.position.y = -ALTO + ALTO * e
	abajo.position.y = 648 - ALTO * e


func _process(dt: float):
	if not activo or j.pausa:
		return
	var nico = j.nico
	if saliendo:
		barras = move_toward(barras, 0.0, dt / SALIDA)
		var resto := smoothstep(0.0, maxf(_salida0, .001), barras)
		nico.cam.fov = lerpf(nico.campo_visual, _fov_salida, resto)
		_asomarse(_lado_salida * resto)
		_ubicar_barras()
		if barras <= 0.0:
			activo = false
			saliendo = false
			actor = ""
		return
	barras = move_toward(barras, 1.0, dt / ENTRADA)
	foco = move_toward(foco, 1.0, dt / ENTRADA)
	_ubicar_barras()
	if not _cerca():
		return
	# La mirada llega primero. El cambio de focal termina un instante después.
	var e := smoothstep(0.0, .87, foco)
	var zoom := smoothstep(.15, 1.0, foco)
	# Al hablar desde la caja, Nico se asoma por el costado del visor.
	# El cuerpo queda quieto y el rayo de uso sigue saliendo de la cámara.
	var lado := Vector2.ZERO
	var caja: bool = actor == "sergio" and nico.position.z > 2.65
	if caja:
		lado.x = clampf(.48 - nico.position.x, 0.0, .29)
		lado.y = -minf(.27, nico.position.z - 2.65)
	_asomarse(_lado0.lerp(lado, e))
	# Seguir la cabeza sin copiar cada cabeceo, asentimiento o gesto: lo chico queda dentro del cuadro
	# y la cámara solo acompaña, despacio, lo que se corre de verdad (un paso atrás, un giro). Sin mareo.
	var falta := _cabeza() - _ojos
	_ojos += falta * smoothstep(.012, .06, falta.length()) * (1.0 - exp(-dt * 5.0))
	var hacia: Vector3 = _ojos - nico.cam.global_position
	var distancia := hacia.length()
	var plano := clampf(52.0 - (distancia - 1.35) * 19.0, 36.0, 60.0)
	# En una charla casi cara a cara se abre el plano incluso detrás de la caja.
	var cerca := 1.0 - smoothstep(.45, .95, distancia)
	var meta := minf(lerpf(38.0 if caja else plano, nico.campo_visual, cerca), nico.campo_visual)
	# El lente cambia más despacio todavía: si el otro retrocede, el plano se abre sin zoom brusco.
	_lente = meta if _lente <= 0.0 else lerpf(_lente, meta, 1.0 - exp(-dt * 1.5))
	var lente := _lente
	hacia.y -= distancia * tan(deg_to_rad(lente * .5)) * .24
	if not j.prueba:
		var vista: Vector2 = j.get_viewport().get_visible_rect().size
		var m: Vector2 = (j.get_viewport().get_mouse_position() / vista * 2.0 - Vector2.ONE).clamp(
			-Vector2.ONE, Vector2.ONE
		)
		# Recorrer las respuestas con el cursor no inclina la cámara hacia el piso.
		var margen := Vector2(signf(m.x) * smoothstep(.68, 1.0, absf(m.x)), minf(m.y, 0.0))
		_mira = _mira.lerp(-margen * Vector2(.09, .05), 1.0 - exp(-dt * 4.0))
	var yaw := atan2(-hacia.x, -hacia.z) + _mira.x
	var aire: float = AIRE.get(actor, 0.)
	yaw -= atan(tan(deg_to_rad(lente * .5)) * aire) * (1. - cerca)
	var pitch := atan2(hacia.y, Vector2(hacia.x, hacia.z).length()) + _mira.y
	nico.rotation.y = lerp_angle(_yaw0, yaw, e)
	nico.cam.rotation.x = lerpf(_pitch0, pitch, e)
	nico.cam.rotation.z = 0.0
	nico.cam.fov = lerpf(_fov0, lente, zoom)
