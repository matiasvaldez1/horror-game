extends SceneTree
## Recorrido largo, freno, arrastre externo y vuelta a pie sobre una pista plana.
var pasos := 0
var fallos := 0


func _initialize():
	call_deferred("probar")


func verificar(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func probar():
	var piso := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(12., 1., 800.)
	forma.shape = caja
	piso.add_child(forma)
	root.add_child(piso)
	piso.position.y = -.5
	var n = preload("res://nico.gd").new()
	root.add_child(n)
	n.position = Vector3(0, .02, 300)
	n.rotation = Vector3.ZERO
	n.pisada.connect(func(): pasos += 1)
	await physics_frame
	await physics_frame
	for i in 7200:
		n._desplazar(1. / 60., Vector3.FORWARD, 3.65)
	print("Tras 2 minutos de carrera: ", pasos, " pisadas, posición ", n.position)
	verificar(pasos > 380 and pasos < 430, "cadencia en carrera")
	var al_frenar := pasos
	for i in 120:
		n._desplazar(1. / 60., Vector3.ZERO, 2.04)
	verificar(pasos == al_frenar, "frenar al soltar")
	# Simular correcciones de posición de la física sin que el jugador pulse una tecla.
	for i in 600:
		n.velocity.x = .55 if i % 2 == 0 else -.55
		n._desplazar(1. / 60., Vector3.ZERO, 2.04)
	print("Pisadas extra sin marcar dirección: ", pasos - al_frenar)
	verificar(pasos == al_frenar, "el arrastre no es una pisada")
	n.velocidad_bici = 3.
	for i in 180:
		n._desplazar(1. / 60., Vector3.FORWARD, 2.04)
	verificar(pasos == al_frenar, "la bici no da pasos")
	n.velocidad_bici = 0.
	for i in 120:
		n._desplazar(1. / 60., Vector3.FORWARD, .95)
	verificar(pasos > al_frenar, "retomar agachado")
	print("PISADAS | fallos ", fallos)
	quit(int(fallos > 0))
