extends RefCounted
const Copy = preload("res://copy.gd")

# Coordenadas de pie y punto de mira. Evitan las hojas móviles y las góndolas.
const SITIOS = {
	"Caja": [Vector3(-.16, .02, 3.72), Vector3(-.5, 1.27, 2.2)],
	"Monitor": [Vector3(-1.12, .02, 3.74), Vector3(-1.51, 1.36, 2.24)],
	"Ventanilla": [Vector3(-1.44, .02, -2.46), Vector3(-1.46, 1.46, -4.61)],
	"Surtidor 2": [Vector3(3.18, .02, -8.29), Vector3(3, 1.21, -10)],
	"Renault": [Vector3(3.63, .02, -5.66), Vector3(4.01, 1.34, -7.08)],
	"Depósito": [Vector3(7.28, .02, 2.12), Vector3(8.55, 1.24, 2.05)],
	"Baño": [Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43)],
	"Servicio": [Vector3(10.03, .02, 2.05), Vector3(8.55, 1.24, 2.05)],
	"Teléfono": [Vector3(1.11, .02, 3.70), Vector3(1.18, 1.15, 2.24)],
	"Cafetera": [Vector3(-3.2, .02, 3.65), Vector3(-3.53, 1.36, 2.24)],
	"Gomería": [Vector3(-14.34, .02, 1.9), Vector3(-13.6, 1.2, 7.6)]
}


static func mover(j, sitio: String):
	if j.desvio.activo:
		j.desvio.detener()
	j.dejar_asiento()
	var destino: Array = SITIOS[sitio]
	var n = j.nico
	n.position = destino[0]
	n.velocity = Vector3.ZERO
	n.enfocar = false
	var rumbo: Vector3 = destino[1] - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.blanco = null
	j.hud.foco(null)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


static func abrir(j, puerta: String):
	var d: Dictionary = j.edificio.puertas[puerta]
	d.hoja.position.x = d.destino
	d.abierta = true
	d.area.set_meta("prompt", Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo}))
