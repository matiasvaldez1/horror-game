extends Node
## Cámara de las charlas. Entra suave, encuadra la cara, deja espiar un poco y vuelve.

const ALTO := 52.0
const FOV := 52.0
const ENTRADA := .6
const SALIDA := .4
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
var arriba:ColorRect
var abajo:ColorRect

func montar(juego):
	j = juego
	arriba = j.hud.rect(j.hud,Vector2(0,-ALTO),Vector2(1152,ALTO),Color("#020304"))
	abajo = j.hud.rect(j.hud,Vector2(0,648),Vector2(1152,ALTO),Color("#020304"))

## Devuelve true si la charla ya estaba en pantalla, para no repetir la entrada del panel.
func empezar(id:String) -> bool:
	var seguia := activo and barras>.5
	if actor!="" and id!=actor: _soltar_mirada(actor)
	if id!=actor or not seguia:
		foco = 0.0
		_yaw0 = j.nico.rotation.y
		_pitch0 = j.nico.cam.rotation.x
		_fov0 = j.nico.cam.fov
	actor = id
	activo = true
	saliendo = false
	if actor!="" and j.gente.has_method("mirar"): j.gente.mirar(actor,j.nico.cam)
	return seguia

func terminar():
	if not activo: return
	saliendo = true
	_fov0 = j.nico.cam.fov
	# Si la respuesta abre otra línea en el mismo cuadro, la charla sigue sin cortar.
	await get_tree().process_frame
	if not saliendo: return
	var quien := actor
	get_tree().create_timer(2.5).timeout.connect(func(): if actor!=quien: _soltar_mirada(quien))

func _soltar_mirada(id:String):
	if id!="" and j.gente.has_method("mirar"): j.gente.mirar(id,null)

func cortar():
	activo = false
	saliendo = false
	barras = 0.0
	actor = ""
	_ubicar_barras()

func _cerca() -> bool:
	if actor=="" or not j.gente.is_inside_tree(): return false
	return _cabeza().distance_to(j.nico.cam.global_position)<4.1

func _cabeza() -> Vector3:
	if j.gente.has_method("cabeza_global"): return j.gente.cabeza_global(actor)
	return j.gente.posicion(actor)+Vector3.UP*1.55

func _ubicar_barras():
	var e := smoothstep(0.0,1.0,barras)
	arriba.position.y = -ALTO+ALTO*e
	abajo.position.y = 648-ALTO*e

func _process(dt:float):
	if not activo or j.pausa: return
	var nico = j.nico
	if saliendo:
		barras = move_toward(barras,0.0,dt/SALIDA)
		nico.cam.fov = lerpf(nico.campo_visual,_fov0,smoothstep(0.0,1.0,barras))
		_ubicar_barras()
		if barras<=0.0:
			activo = false
			saliendo = false
			actor = ""
		return
	barras = move_toward(barras,1.0,dt/ENTRADA)
	foco = move_toward(foco,1.0,dt/ENTRADA)
	_ubicar_barras()
	if not _cerca(): return
	var e := smoothstep(0.0,1.0,foco)
	# La cara queda arriba del panel de subtítulos.
	var hacia:Vector3 = _cabeza()+Vector3.DOWN*.17-nico.cam.global_position
	if not j.prueba:
		var vista:Vector2 = j.get_viewport().get_visible_rect().size
		var m:Vector2 = (j.get_viewport().get_mouse_position()/vista*2.0-Vector2.ONE).clamp(-Vector2.ONE,Vector2.ONE)
		_mira = _mira.lerp(Vector2(-m.x*.2,-m.y*.11),minf(dt*3.5,1.0))
	var yaw := atan2(-hacia.x,-hacia.z)+_mira.x
	var pitch := atan2(hacia.y,Vector2(hacia.x,hacia.z).length())+_mira.y
	nico.rotation.y = lerp_angle(_yaw0,yaw,e)
	nico.cam.rotation.x = lerpf(_pitch0,pitch,e)
	nico.cam.rotation.z = 0.0
	nico.cam.fov = lerpf(_fov0,FOV,e)
