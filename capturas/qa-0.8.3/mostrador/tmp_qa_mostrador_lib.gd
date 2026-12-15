extends SceneTree
## Base de QA del mostrador: helpers copiados de prueba_mostrador.
var j
var h
var m
var o
const Escenas = preload("res://escenas_dev.gd")
const BANDEJA_DESDE := Vector3(-1.44, 0, -2.95)
const CAJA_DESDE := Vector3(-.3, 0, 3.4)
var avisos: Array = []

func _initialize():
	call_deferred("_arrancar")

func qlog(s):
	print("QA| ", s)

func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)
	var u := InputEventKey.new()
	u.keycode = k
	u.pressed = false
	j._input(u)

func cuadros(n: int):
	for i in n:
		await physics_frame

func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1

func mirar(desde: Vector3, hacia: Vector3) -> String:
	if j.pausa:
		j.poner_pausa(false)
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)
	return m.accion(o.mano, j.blanco)

func lugar(zona: String, marca: String) -> int:
	for i in j.local.lugares.size():
		var l: Dictionary = j.local.lugares[i]
		if l.zona == zona and l.marca == marca and l.lleno:
			return i
	return -1

func desde_lugar(i: int) -> Vector3:
	var p: Vector3 = j.local.lugares[i].pos
	return Vector3(p.x, 0, 3.95) if j.local.lugares[i].zona == "cigarrera" else Vector3(p.x, 0, -2.15)

func sacar(zona: String, marca: String) -> int:
	var i := lugar(zona, marca)
	if i < 0:
		qlog("NO HAY " + marca)
		return -1
	var p: Vector3 = j.local.lugares[i].pos
	if zona.begins_with("heladera") and not m.abierta(int(zona.trim_prefix("heladera"))):
		await mirar(desde_lugar(i), p)
		tecla(KEY_E)
		await cuadros(40)
	var texto := await mirar(desde_lugar(i), p)
	tecla(KEY_E)
	if o.mano and o.mano.has_meta("lugar"):
		i = o.mano.get_meta("lugar")
	qlog("sacar " + marca + " prompt=" + texto + " mano=" + (str(o.mano.get_meta("nombre")) if o.mano else "null"))
	return i

func a_la_bandeja() -> String:
	var texto := await mirar(BANDEJA_DESDE, m.BANDEJA)
	tecla(KEY_E)
	return texto

func correr(segundos: float):
	var t := 0.0
	while t < segundos:
		if j.pausa:
			j.poner_pausa(false)
		h.avanzar(.1)
		t += .1
		await physics_frame

func con_camionero():
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	if h.llama != "":
		qlog("AVISO: al saltar a Lista el fijo sigue sonando: llama=" + h.llama)
		h.llama = ""
	for t in ["basura", "trapear", "reponer", "tanques"]:
		j.tareas.resolver(t)
	h.calma = 0.0
	h.reloj = h.CLIENTE_DESDE + 1.0
	h.avanzar(.1)
	for k in 6000:
		if h.cliente == "espera":
			break
		if j.pausa:
			j.poner_pausa(false)
		h.avanzar(1.0 / 30.0)
		await process_frame
	qlog("camionero: " + h.cliente)

func pedir():
	j.nico.position = Vector3(-1.44, 0, -2.46)
	j.nico.cam.look_at(h.VIDRIO + Vector3.UP * 1.4)
	h.accion("ventana")
	tecla(KEY_E)
	qlog("pedido: cliente=" + h.cliente + " importe=" + str(m.importe))

func objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if str(b.get_meta("id", "")) == id:
			return b
	return null

func estado_bandeja() -> String:
	var s := []
	for b in m.en_bandeja():
		s.append("%s(%s)%s dev=%s acep=%s" % [b.get_meta("id",""), b.get_meta("nombre",""), str(b.global_position.snappedf(.01)), b.get_meta("devuelto", false), b.get_meta("aceptado", false)])
	return "bandeja=[" + ", ".join(s) + "]"

func _arrancar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	m = j.mostrador
	o = j.objetos
	Engine.time_scale = 3.0
	j.ui.instantaneo = true
	h.ritmo = ""
	h.partida = "user://tmp_qa_mostrador_%d.cfg" % OS.get_process_id()

	await caso()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	Engine.time_scale = 1.0
	qlog("FIN")
	await j.apagar_audio_de_prueba()
	quit(0)

func caso():
	pass
