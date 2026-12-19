extends Node
## Dirección de cámara fuera de las charlas. Dos trabajos:
## - Fundidos de imagen y sonido entre tramos: un velo negro sobre la vista 3D (debajo de la interfaz) y un
##   amplificador propio al final del bus Master, que no pisa los volúmenes de Ajustes.
## - La tensión: sin sacarle el control a Nico le cierra un poco el campo de visión, oscurece los bordes del
##   lente y, si hace falta, le ladea la mirada hacia un golpe. Cuánto, lo pide quien arma el momento
##   (tension, foco y pulso). Con el balanceo apagado en Ajustes casi no interviene. Nunca marca nada.

const NOMBRE_AMPLIFICADOR := "fundido_direccion"
var j
var velo: ColorRect
var lente: TextureRect
var amplificador: AudioEffectAmplify
var _imagen: Tween
var _sonido: Tween
## Lo que sumó la dirección esta vuelta y se descuenta antes de que Nico camine: así nico.gd sigue mandando.
var _puesto_campo := 0.0
var _puesto_ladeo := 0.0
var _campo_dejado := -1.0
var _ladeo_dejado := 0.0
var estrechez := 0.0
var cierre := 0.0
var ladeo := 0.0
var _pulso := 0.0
var _meta := [0.0, 0.0, 0.0]
var _t := 0.0
## Un foco en curso: [yaw total, cabeceo total, duración, tiempo, fracción ya aplicada].
var _foco: Array = []


func montar(juego):
	j = juego
	velo = ColorRect.new()
	velo.color = Color(0, 0, 0, 0)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# El cierre de lente: bordes negros que entran hacia el centro.
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, .52, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, .92)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(.5, .5)
	t.fill_to = Vector2(1.08, .5)
	t.width = 128
	t.height = 72
	lente = TextureRect.new()
	lente.texture = t
	lente.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lente.stretch_mode = TextureRect.STRETCH_SCALE
	lente.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lente.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lente.modulate.a = 0.0
	lente.hide()
	j.pantalla.add_child(lente)
	j.pantalla.add_child(velo)
	# El AudioServer sobrevive a «Volver al título»: se reusa el amplificador de la partida anterior.
	var master := AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(master):
		var e := AudioServer.get_bus_effect(master, i)
		if e is AudioEffectAmplify and e.resource_name == NOMBRE_AMPLIFICADOR:
			amplificador = e
	if amplificador == null:
		amplificador = AudioEffectAmplify.new()
		amplificador.resource_name = NOMBRE_AMPLIFICADOR
		AudioServer.add_bus_effect(master, amplificador)
	amplificador.volume_db = 0.0
	get_tree().physics_frame.connect(_antes)


func _exit_tree():
	if amplificador:
		amplificador.volume_db = 0.0


func instantaneo() -> bool:
	return j.ui.instantaneo


## Lleva el velo a `negro` (0 deja ver, 1 tapa) en `dur` segundos, después de `demora`.
func fundir(negro: float, dur: float, demora := 0.0) -> Tween:
	if _imagen and _imagen.is_valid():
		_imagen.kill()
	if instantaneo():
		dur = 0.0
		demora = 0.0
	_imagen = create_tween()
	if demora > 0.0:
		_imagen.tween_interval(demora)
	_imagen.tween_method(oscurecer, velo.color.a, negro, maxf(dur, .001)).set_trans(Tween.TRANS_SINE)
	return _imagen


## Lleva el amplificador del fundido a `db` en `dur` segundos, después de `demora`.
func sonar(db: float, dur: float, demora := 0.0) -> Tween:
	if _sonido and _sonido.is_valid():
		_sonido.kill()
	if instantaneo():
		dur = 0.0
		demora = 0.0
	_sonido = create_tween()
	if demora > 0.0:
		_sonido.tween_interval(demora)
	_sonido.tween_method(volumen, amplificador.volume_db, db, maxf(dur, .001)).set_trans(Tween.TRANS_SINE)
	return _sonido


## Para los planos que manejan el velo cuadro a cuadro (y se detienen con la pausa): antes, parar_fundidos().
func oscurecer(negro: float):
	velo.color.a = clampf(negro, 0.0, 1.0)
	velo.visible = velo.color.a > .001


func volumen(db: float):
	amplificador.volume_db = clampf(db, -60.0, 0.0)


func parar_fundidos():
	for tw in [_imagen, _sonido]:
		if tw and tw.is_valid():
			tw.kill()


## Del cartel de las 03:12 a la caja: la imagen vuelve desde negro y el sonido sube, como quien se despierta.
func despertar():
	parar_fundidos()
	oscurecer(1.0)
	volumen(minf(amplificador.volume_db, -10.0))
	fundir(0.0, 2.2, .35)
	sonar(0.0, 1.8)


## Suelta todo lo que la dirección le estaba haciendo a la cámara de Nico, sin transición.
func soltar():
	_restar()
	estrechez = 0.0
	cierre = 0.0
	ladeo = 0.0
	_pulso = 0.0
	_foco.clear()
	lente.modulate.a = 0.0
	lente.hide()


func _escala() -> float:
	var v: Dictionary = j.ajustes.valores
	if not v.get("balanceo", true):
		return .2
	return lerpf(.35, 1.0, clampf(float(v.get("intensidad", 100)) / 100.0, 0.0, 1.0))


func _libre() -> bool:
	return (
		j.historia.activo
		and not j.prueba
		and j.ui.modo == ""
		and j.lectura == ""
		and not j.pausa
		and not j.conversacion.activo
		and not j.nico.enfocar
	)


## Antes de que Nico camine se descuenta lo que la dirección sumó la vuelta anterior.
func _antes():
	if not is_inside_tree() or not can_process():
		return
	_restar()


func _restar():
	if not j:
		return
	var cam: Camera3D = j.nico.cam
	# Si otro puso la cámara a mano (una charla, un salto del panel), lo suyo manda y no hay nada que devolver.
	if is_equal_approx(cam.fov, _campo_dejado):
		cam.fov += _puesto_campo
	if is_equal_approx(cam.rotation.z, _ladeo_dejado):
		cam.rotation.z -= _puesto_ladeo
	_puesto_campo = 0.0
	_puesto_ladeo = 0.0


## Ladea la mirada de Nico hacia `punto`: una fracción del giro, repartida en `dur` segundos y sumada
## de a poco, así el mouse sigue mandando todo el tiempo.
func foco(punto: Vector3, fuerza: float, dur: float):
	var cam: Camera3D = j.nico.cam
	var hacia := punto - cam.global_position
	if Vector2(hacia.x, hacia.z).length() < .3:
		return
	var yaw := angle_difference(j.nico.rotation.y, atan2(-hacia.x, -hacia.z))
	# Lo que está a la espalda no se busca: girar media vuelta sola marea y le saca la escena al jugador.
	if absf(yaw) > 2.5:
		return
	var cabeceo := atan2(hacia.y, Vector2(hacia.x, hacia.z).length()) - cam.rotation.x
	var k := fuerza * _escala()
	_foco = [clampf(yaw, -.62, .62) * k, clampf(cabeceo, -.22, .22) * k, dur, 0.0, 0.0]


func pulso(cuanto: float):
	_pulso = maxf(_pulso, cuanto)


## Lo que el lente se cierra (grados), lo que se oscurecen los bordes (de 0 a 1) y lo que se ladea (grados)
## mientras dure el momento. Sin argumentos lo suelta. Lo pide el día o la persecución.
func tension(campo := 0.0, bordes := 0.0, grados := 0.0):
	_meta = [campo, bordes, grados]


func _physics_process(dt: float):
	if not j or not j.historia.activo:
		return
	var k := _escala()
	var m_campo: float = _meta[0] * k
	var m_cierre: float = _meta[1] * (.6 if k < .3 else 1.0)
	var m_ladeo: float = _meta[2] * (0.0 if k < .3 else k)
	_t += dt
	_pulso = move_toward(_pulso, 0.0, dt / 1.6)
	var golpe := sin(_pulso * PI * .5)
	estrechez = move_toward(estrechez, m_campo + golpe * 3.0 * k, dt * (6.0 if golpe > 0.0 else 2.2))
	cierre = move_toward(cierre, minf(.75, m_cierre + golpe * .22), dt * (.9 if golpe > 0.0 else .3))
	ladeo = move_toward(ladeo, m_ladeo, dt * .5)
	lente.modulate.a = cierre
	lente.visible = cierre > .002
	if not _libre():
		_foco.clear()
		return
	var cam: Camera3D = j.nico.cam
	if not _foco.is_empty():
		_foco[3] += dt
		var u := smoothstep(0.0, 1.0, minf(1.0, _foco[3] / _foco[2]))
		var paso: float = u - _foco[4]
		_foco[4] = u
		j.nico.rotation.y += _foco[0] * paso
		cam.rotation.x = clampf(cam.rotation.x + _foco[1] * paso, -1.45, 1.45)
		if u >= 1.0:
			_foco.clear()
	_puesto_campo = estrechez
	_puesto_ladeo = deg_to_rad(ladeo) * (.6 + .4 * sin(_t * .7))
	cam.fov -= _puesto_campo
	cam.rotation.z += _puesto_ladeo
	_campo_dejado = cam.fov
	_ladeo_dejado = cam.rotation.z
