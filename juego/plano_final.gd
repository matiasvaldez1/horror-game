extends Node3D
## El último plano de cada final, en el mundo y con cámara propia (como la portada), antes de los carteles.
## Se salta con el mismo gesto que el relato. Con la pausa se detiene.
## Los planos los trae el paquete de los finales. Cada uno:
##   "dur" segundos, "fov", "adentro" (cómo suena), "desde" y "hasta" como [posición, hacia dónde mira],
##   y "alba": true si el cielo aclara durante el plano.

const PLANOS := {}
## Fundido a negro desde la vista de Nico, apertura del plano y cierre antes de los carteles.
const ENTRA := .8
const ABRE := 1.5
const CIERRA := 1.1
## La luz del alba sobre el Environment de la noche: fondo, ambiente y niebla.
const ALBA := {
	"background_color": Color("#56637a"),
	"ambient_light_color": Color("#b4bfd0"),
	"ambient_light_energy": .58,
	"fog_light_color": Color("#7b8899"),
}
signal terminado(id: String)
var j
var cam: Camera3D
var activo := false
var id := ""
var plano: Dictionary = {}
var t := 0.0
var fin := 0.0
var rodando := false
var _saltar := false
var _mira := Vector3.ZERO
var _entorno: Environment
var _noche := {}
var _ocultos: Array[CanvasItem] = []


func montar(juego):
	j = juego
	cam = Camera3D.new()
	cam.near = .04
	cam.far = 135
	add_child(cam)
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			_entorno = n.environment
	j.ui.saltar_plano.connect(saltar)
	set_process(false)


func rodar(nuevo: String):
	if j.ui.instantaneo or not PLANOS.has(nuevo):
		terminado.emit(nuevo)
		return
	id = nuevo
	plano = PLANOS[id]
	activo = true
	rodando = false
	_saltar = false
	t = -ENTRA
	fin = plano.dur
	j.direccion.soltar()
	j.direccion.parar_fundidos()
	j.ui.plano()
	_ocultos.clear()
	for c in [j.hud.reloj, j.hud.atajo]:
		if c.visible:
			c.hide()
			_ocultos.append(c)
	set_process(true)


func saltar():
	if activo:
		_saltar = true
		if rodando:
			fin = minf(fin, t + CIERRA)


func _empezar():
	rodando = true
	cam.fov = plano.fov
	cam.current = true
	j.sonido.set_inside(plano.adentro)
	if plano.get("alba", false) and _entorno:
		_noche.clear()
		for k in ALBA:
			_noche[k] = _entorno.get(k)
	var desde: Array = plano.desde
	_mira = desde[1]
	_encuadrar(0.0, 0.0)


func _encuadrar(u: float, dt: float):
	var e := lerpf(u, smoothstep(0.0, 1.0, u), .6)
	var desde: Array = plano.desde
	var hasta: Array = plano.hasta
	cam.global_position = desde[0].lerp(hasta[0], e)
	var mira: Vector3 = desde[1].lerp(hasta[1], e)
	_mira = mira if dt <= 0.0 else _mira.lerp(mira, 1.0 - exp(-dt * 1.8))
	mira = _mira
	cam.look_at(mira)


func _process(dt: float):
	if not activo:
		return
	t += dt
	var velo := 0.0
	if t < 0.0:
		velo = 1.0 + t / ENTRA
		j.direccion.volumen(lerpf(0.0, -16.0, velo))
	elif not rodando:
		if _saltar:
			_cerrar()
			return
		_empezar()
	if rodando:
		var u := clampf(t / plano.dur, 0.0, 1.0)
		_encuadrar(u, dt)
		velo = maxf(1.0 - smoothstep(0.0, ABRE, t), smoothstep(fin - CIERRA, fin, t))
		var db := lerpf(-16.0, 0.0, smoothstep(0.0, ABRE + .4, t))
		j.direccion.volumen(minf(db, lerpf(0.0, -20.0, smoothstep(fin - CIERRA, fin, t))))
		if plano.get("alba", false) and _entorno:
			var luz := smoothstep(0.0, plano.dur, t)
			for k in ALBA:
				_entorno.set(k, _mezclar(_noche[k], ALBA[k], luz))
		if t >= fin:
			_cerrar()
			return
	j.direccion.oscurecer(velo)


func _mezclar(a, b, u: float):
	if a is Color:
		return a.lerp(b, u)
	return lerpf(a, b, u)


func _cerrar():
	activo = false
	rodando = false
	set_process(false)
	j.direccion.oscurecer(1.0)
	if _entorno and not _noche.is_empty():
		for k in _noche:
			_entorno.set(k, _noche[k])
		_noche.clear()
	cam.current = false
	j.nico.cam.current = true
	j.sonido.set_inside(j.interior(j.nico.position))
	for c in _ocultos:
		c.show()
	_ocultos.clear()
	j.ui.limpiar()
	# El primer cartel entra sobre el negro; el velo se levanta detrás de él.
	j.direccion.fundir(0.0, .4, 1.1)
	j.direccion.sonar(0.0, 2.5, .3)
	terminado.emit(id)
