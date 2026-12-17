extends Node3D
## Primer plano del epílogo. La patente y el equipaje identifican al auto que
## Nico mandó por la huella. Si no desvió a nadie queda Sergio en la ventana.
const Autos = preload("res://desvio_auto.gd")
const Copy = preload("res://copy.gd")
const DURACION := 6.
var j
var remolque := Node3D.new()
var ruedas: Array[Node3D] = []
var baliza: MeshInstance3D
var motor: AudioStreamPlayer3D
var victima := ""
var sergio
var mirada
var original: Node3D


func armar(juego):
	j = juego
	var datos: Dictionary = j.desvio.datos
	for id in ["familia", "matrimonio"]:
		if datos.get(id, false):
			victima = id
			break
	if victima.is_empty():
		remolque.free()
		sergio = j.gente._actores.sergio
		mirada = sergio.mira
		j.gente.mirar("sergio", Vector3(-2.6, .7, -3.))
		j.gente.gesto("sergio", "ojos")
		return
	original = j.desvio.ruta._autos["desvio_" + victima]
	original.hide()
	add_child(remolque)
	remolque.rotation.y = PI * .5
	var g = j.g
	var coche := Autos.armar(g, victima)
	remolque.add_child(coche)
	coche.name = "Coche"
	coche.position.y = .94
	for pieza in ["Conductor", "Pasajeros", "Faros", "Balizas"]:
		coche.get_node(pieza).hide()
	coche.get_node("Casco").collision_layer = 0
	# El parte de las 08:20 menciona el robo si hubo un solo desviado y
	# Mariana no recibió el aviso. Quedan las mazas apoyadas en tacos.
	if not datos.get("advertida", false) and datos.get("familia", false) != datos.get("matrimonio", false):
		coche.position.y -= .15
		coche.get_node("Ruedas").hide()
		for r in coche.get_node("Ruedas").get_children():
			var eje: Vector3 = r.position
			g.cyl(coche, eje, .143, .214, "#63524c", 10).rotation.z = PI / 2
			eje.y = .214
			eje.x *= .85
			g.box(coche, eje, Vector3(.19, .15, .36), "#775337")
	# Plataforma con guías, cinchas, reflectivos y cabina de auxilio.
	g.box(remolque, Vector3(0, .8, 0), Vector3(2.26, .24, 5.36), "#394042")
	g.box(remolque, Vector3(0, .53, -.81), Vector3(1.62, .36, 5.63), "#242222")
	g.box(remolque, Vector3(0, 1.02, -3.53), Vector3(2.22, 1.02, 1.74), "#c49035")
	g.box(remolque, Vector3(0, 1.95, -3.53), Vector3(2.1, .84, 1.54), "#28393b")
	g.box(remolque, Vector3(0, 2.43, -3.53), Vector3(2.25, .14, 1.72), "#cc9c49")
	g.box(remolque, Vector3(0, .66, -4.43), Vector3(2.37, .21, .18), "#3c3935")
	g.box(remolque, Vector3(0, 1.05, -4.41), Vector3(1.27, .39, .06), "#393c3a")
	for lado in [-1., 1.]:
		for z in [-4.3, -2.79]:
			g.box(remolque, Vector3(lado * 1.043, 1.94, z), Vector3(.12, .88, .1), "#cc9c49")
		g.box(remolque, Vector3(lado * .86, 1.01, -4.44), Vector3(.32, .25, .04), "#ffe4a5", false, .8)
		g.box(remolque, Vector3(lado * 1.17, 1.86, -4.22), Vector3(.19, .39, .14), "#292a29")
		g.label(
			remolque,
			Copy.t("retirada.rotulo_auxilio"),
			Vector3(lado * 1.12, 1.22, -3.53),
			1.16,
			"#292625",
			lado * PI / 2.
		)
		g.box(remolque, Vector3(lado * 1.075, .95, 0), Vector3(.085, .1, 5.3), "#9b7941")
		for k in 8:
			g.box(
				remolque,
				Vector3(lado * 1.14, .82, -2.3 + k * .65),
				Vector3(.025, .084, .41),
				"#e6dfbd" if k % 2 else "#bc3d22"
			)
		for z in [-3.44, .65, 1.61]:
			var rueda := Node3D.new()
			remolque.add_child(rueda)
			rueda.position = Vector3(lado * 1., .403, z)
			ruedas.append(rueda)
			g.cyl(rueda, Vector3.ZERO, .411, .28, "#222326", 14).rotation.z = PI / 2.
			g.cyl(rueda, Vector3(lado * .14, 0, 0), .237, .04, "#807c70", 10).rotation.z = PI / 2.
			for k in 6:
				g.box(
					rueda,
					Vector3(lado * .165, .15, 0).rotated(Vector3.RIGHT, k * PI / 3.),
					Vector3(.02, .045, .045),
					"#292626"
				)
		for z in [-1.37, 1.36]:
			g.box(remolque, Vector3(lado * .855, 1.14, z), Vector3(.11, .51, .066), "#c16b27").rotation.x = (
				signf(z) * .58
			)
		g.box(remolque, Vector3(lado * .91, .79, 2.69), Vector3(.34, .134, .045), "#f8412e", false, .55)
	baliza = g.cyl(remolque, Vector3(0, 2.62, -3.53), .134, .22, "#f49a31", 10)
	motor = j.sonido.bucle("camion", remolque, -14., 5.)
	motor.pitch_scale = .85
	motor.play()


func encuadrar(cam: Camera3D, u: float):
	if sergio:
		cam.fov = 39.
		cam.position = Vector3(-3.5, 1.53, -6.12).lerp(Vector3(-3., 1.49, -6.06), u)
		cam.look_at(sergio.raiz.position + Vector3.UP * 1.41)
		return
	var metros := u * 18.
	remolque.position = Vector3(92. - metros, -.071, 33.)
	for rueda in ruedas:
		rueda.rotation.x = -metros / .411
	baliza.material_override = j.g.material("#ffad33", 1.6 if fmod(u * DURACION, .83) < .18 else .15)
	cam.fov = lerpf(39., 48., u)
	cam.position = Vector3(83.5, 1.24, 28.1)
	cam.look_at(remolque.position + Vector3(.47, 1.56, 0.))


func cerrar():
	if sergio:
		j.gente.mirar("sergio", mirada)
	if original:
		original.show()
	if motor:
		motor.stop()
	hide()
	queue_free()
