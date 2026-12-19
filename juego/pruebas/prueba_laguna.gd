extends "res://pruebas/arnes.gd"
## La laguna de El Tala (laguna.gd) queda fuera de la campaña: la tranquera de Los Talas está cerrada, Nico
## no la cruza caminando ni por el alambrado, la orilla no cuenta como lugar caminable y desde el camino se
## sigue viendo el agua. Al llegar al alambre Nico dice lo del borde, como en cualquier otro.
var af
var lag


## Camina en línea recta con la cápsula de Nico. Falso si algo lo frena.
func caminar(meta: Vector3) -> bool:
	for i in int(j.nico.position.distance_to(meta) / .05) + 60:
		var falta: Vector3 = meta - j.nico.position
		falta.y = 0
		if falta.length() < .05:
			return true
		var hit = j.nico.move_and_collide(falta.limit_length(.05))
		if hit and hit.get_normal().y < .5:
			return false
	return false


func pararse(p: Vector3):
	j.nico.position = p + Vector3.UP * .002
	j.nico.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame


func probar():
	await escena()
	await campana(j, false, true)
	af = j.afueras
	lag = af.laguna
	ver(lag != null and lag._agua != null and lag._niebla_mat != null, "el agua y la neblina siguen armadas")
	ver(lag.en_agua(lag.CENTRO) and not lag.en_agua(Vector2(50, 130)), "el contorno del agua")
	# La tranquera, de frente.
	await pararse(Vector3(50, 0, 128))
	ver(af.dentro(j.nico.position), "el camino hasta la tranquera se camina")
	ver(not caminar(Vector3(50, 0, 140)), "la tranquera de Los Talas no se cruza")
	ver(j.nico.position.z < 135.2, "Nico queda del lado del pueblo (z %.1f)" % j.nico.position.z)
	# El alambrado, a los costados.
	for x in [30.0, 70.0, 110.0]:
		await pararse(Vector3(x, 0, 130))
		ver(not caminar(Vector3(x, 0, 140)), "el alambrado no se cruza en x %d" % x)
	# Del otro lado no es lugar.
	for p in [Vector3(60, 0, 150), Vector3(80, 0, 150), Vector3(100, 0, 175)]:
		ver(not af.dentro(p), "la orilla queda fuera de lo caminable en " + str(p))
	# Contra el alambre, lo que dice Nico es lo del borde.
	af._avisos.clear()
	j.hud.aviso("")
	await pararse(Vector3(70, 0, 134.4))
	for i in 20:
		j.nico.move_and_collide(Vector3(0, 0, .02))
		await physics_frame
	ver(j.hud.texto.text == af.TEXTOS.borde_laguna, "contra el alambre dice lo de la laguna: " + j.hud.texto.text)
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("LAGUNA | errores=", fallos)
	quit(1 if fallos else 0)
