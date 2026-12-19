extends RefCounted
## El patrón de un plano de apertura: una cámara propia mira la estación desde afuera, funde desde negro y,
## al cortar, la vista pasa a la cámara de Nico, que queda parado donde va a empezar a caminar.
## El plano de cada día (qué se ve y qué se oye) lo trae el paquete del día: esto es sólo el esqueleto.
const PIE := Vector3(-2.80, .025, -5.65)
const CORTE := 6.0
const FIN := 8.0
var t := 0.
var j
var campo: Camera3D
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
	avanzar(0.)


static func encuadrar(cam: Camera3D, u: float):
	cam.fov = 35.
	cam.far = 145.
	cam.position = Vector3(-10.2 + u * 2., 1.04 + u * .94, -39.2 + u * 1.6)
	cam.look_at(Vector3(.8, 2.35, -5.))


## Devuelve true cuando el plano terminó y hay que cerrar().
func avanzar(dt: float) -> bool:
	var antes := t
	t += dt
	if t < CORTE:
		encuadrar(campo, t / CORTE)
		j.direccion.oscurecer(1. - smoothstep(0., 1.65, t))
		return false
	if antes < CORTE:
		j.nico.cam.current = true
		j.direccion.oscurecer(0.)
	return t >= FIN


func cerrar():
	j.nico.cam.current = true
	campo.queue_free()
	j.direccion.oscurecer(0.)
	j.ui.limpiar()
	for elemento in ocultos:
		elemento.show()
	ubicar(j)
