extends RefCounted
## Del maizal al último pucho antes del turno. El segundo plano usa la propia
## cámara jugable para que la primera acción sea caminar hasta el frente.
const Copy = preload("res://copy.gd")
const PIE := Vector3(-2.80, .025, -5.65)
const CORTE := 6.0
const FIN := 15.5
var t := 0.
var j
var campo: Camera3D
var llamado: Label
var ocultos: Array[CanvasItem] = []


static func ubicar(juego):
	var n = juego.nico
	n.position = PIE
	n.velocity = Vector3.ZERO
	n.rotation.y = atan2(PIE.x, PIE.z + 4.)
	n.cam.rotation = Vector3(-.09, 0, 0)
	n.cam.position.y = n.altura
	juego.adentro = false
	juego.sonido.set_inside(false)


func empezar(juego):
	j = juego
	ubicar(j)
	j.direccion.soltar()
	j.direccion.parar_fundidos()
	j.direccion.oscurecer(1.)
	j.direccion.volumen(0.)
	j.ui.plano()
	# El menú de pausa también es hijo del HUD.
	for elemento in [j.hud.reloj, j.hud.atajo]:
		if elemento.visible:
			elemento.hide()
			ocultos.append(elemento)
	campo = Camera3D.new()
	j.mundo.add_child(campo)
	campo.current = true
	j.gente.ubicar("nico", PIE, -2.85)
	j.gente.reposo("nico", "peso")
	llamado = j.ui.rotulo(Copy.t("encargo.sergio_llama"), 160, 542, 832, 48, 17, Color("#fff4e4"), true)
	llamado.add_theme_constant_override("outline_size", 4)
	llamado.add_theme_color_override("font_outline_color", Color("#141212de"))
	llamado.hide()
	avanzar(0.)


static func encuadrar(cam: Camera3D, u: float):
	cam.fov = 35.
	cam.far = 145.
	cam.position = Vector3(-10.2 + u * 2., 1.04 + u * .94, -39.2 + u * 1.6)
	cam.look_at(Vector3(.8, 2.35, -5.))


func avanzar(dt: float) -> bool:
	var antes := t
	t += dt
	var n = j.nico
	if t < CORTE:
		var u := t / CORTE
		encuadrar(campo, u)
		j.direccion.oscurecer(1. - smoothstep(0., 1.65, t))
		return false
	if antes < CORTE:
		n.cam.current = true
		j.direccion.oscurecer(0.)
		j.gente.ocultar("nico")
	j.descanso.ultima_pitada(t - CORTE, dt)
	if antes < 10.75 and t >= 10.75:
		j.sonido.play_fx("nudillos", Vector3(-1.4, 1.53, -4.))
	if antes < 11.23 and t >= 11.23:
		j.sonido.voz("diego")
		j.gente.murmurar("sergio", Copy.t("encargo.sergio_llama"))
	llamado.visible = t > 11.23 and t < 14.5
	llamado.modulate.a = smoothstep(11.23, 11.42, t) * (1. - smoothstep(14., 14.5, t))
	var giro := smoothstep(11.8, FIN, t)
	var bajar := smoothstep(10.95, 12.45, t) * (1. - smoothstep(12.45, 14.6, t))
	n.rotation.y = lerpf(-.19 + .34 * smoothstep(6., 10.75, t), atan2(PIE.x, PIE.z + 4.), giro)
	n.cam.rotation.x = -.09 - bajar * .21 + .012 * sin(2. * t) * (1. - giro)
	return t >= FIN


func cerrar():
	j.gente.ocultar("nico")
	j.descanso._apagar()
	j.nico.cam.current = true
	campo.queue_free()
	j.direccion.oscurecer(0.)
	j.ui.limpiar()
	for elemento in ocultos:
		elemento.show()
	ubicar(j)
