extends Node3D
## Por la ventanilla del primer servicio a El Tala. El coche sigue derecho
## mientras la cámara gira hacia el caballete y después lo pierde de vista.
const Autos = preload("res://desvio_auto.gd")
const Copy = preload("res://copy.gd")
const CENTRO := Vector3(53, 1.1, 31.5)
var j
var viaje := Node3D.new()
var variante: int
var coche: Node3D
var motor: AudioStreamPlayer3D
var miro := false
var gesto := false
var actor := ""
var cartel_previo: Transform3D
var chapa_previa: Transform3D
var chapa_visible: bool


func armar(juego, numero: int):
	j = juego
	variante = numero
	add_child(viaje)
	var g = j.g
	var ruta = j.desvio.ruta
	cartel_previo = ruta._cartel.transform
	chapa_previa = ruta._chapa.transform
	chapa_visible = ruta._chapa.visible
	ruta._chapa.visible = numero != 1
	ruta._girar(0. if numero != 2 else PI / 2, false)
	# Dos paños, burlete, pasamanos, respaldo de cuerina y costura del asiento.
	for y in [-.36, .47]:
		g.box(viaje, Vector3(.56, y, 0), Vector3(.09, .09, 3.5), "#343632")
		g.box(viaje, Vector3(.508, y, 0), Vector3(.014, .023, 3.5), "#89877a")
	for z in [-1.13, 1.32]:
		g.box(viaje, Vector3(.55, .04, z), Vector3(.12, .81, .085), "#43423f")
	g.box(viaje, Vector3(.56, -.64, 0), Vector3(.12, .5, 3.5), "#58594c")
	g.box(viaje, Vector3(.56, .61, 0), Vector3(.12, .25, 3.5), "#9a8c6a")
	g.cyl(viaje, Vector3(.44, -.284, 0), .016, 3.5, "#918979", 10).rotation.x = PI / 2.
	g.box(viaje, Vector3(-.17, -.39, .95), Vector3(.85, .74, .144), "#29404c")
	g.box(viaje, Vector3(-.17, .007, .95), Vector3(.82, .082, .131), "#405561")
	g.box(viaje, Vector3(-.17, -.053, .875), Vector3(.80, .009, .01), "#99835b")
	motor = j.sonido.bucle("camion", viaje, -17., 2.5)
	motor.pitch_scale = .74
	motor.play()
	if numero == 1:
		coche = Autos.armar(g, "movil")
		g.box(coche, Vector3(0, 1.52, 0), Vector3(1.12, .132, .21), "#3468aa", false, .57)
		for lado in [-1, 1]:
			g.label(coche, Copy.t("personaje.policia"), Vector3(.86 * lado, .7, 0), 1.25, "#ebe8de", lado * PI / 2.)
		actor = "inspector"
		_trabajador(actor, "#233755", Vector3(54.12, 0, 31.25))
		j.gente.reposo(actor, "motor")
	elif numero == 2:
		if not j.desvio.datos.get("testigo", false):
			return
		coche = Autos.armar(g, "aviso")
		coche.get_node("Conductor").show()
		coche.get_node("Balizas").show()
	else:
		coche = Autos.armar(g, "vial")
		actor = "reemplazo"
		_trabajador(actor, "#255679", Vector3(53.47, 0, 30.18))
		j.gente.reposo(actor, "motor")
		j.gente.ubicar("hombre", Vector3(51.99, 0, 31.94), 1.52)
		j.gente._actores.hombre.area.collision_layer = 0
		j.desvio.elenco._chaleco.show()
		j.desvio.elenco._gorra.show()
		j.gente.mirar("hombre", CENTRO)
	add_child(coche)
	coche.get_node("Casco").collision_layer = 0
	coche.position = Vector3(56.2, -.055, 33.32)
	coche.rotation.y = 1.31


func _trabajador(id: String, remera: String, pie: Vector3):
	if not j.gente._actores.has(id):
		j.gente.vecino(j.g, id, Copy.t("personas.nombre.hombre"), .98, "#b88867", "#362218", remera, "#383733")
	j.gente.ubicar(id, pie, -1.68)
	j.gente._actores[id].area.collision_layer = 0
	j.gente.mirar(id, CENTRO)


func encuadrar(cam: Camera3D, u: float):
	var t := 10. * u
	var z := 20.8 + 1.65 * t + .135 * pow(maxf(t - 6., 0.), 2.)
	viaje.position = Vector3(49.22, 2.04 + .016 * sin(t * 4.) + .003 * sin(t * 37.), z)
	cam.position = viaje.position
	# Primero la letra de mamá, después el caballete. En el final
	# intermedio la tira queda colgando de un tornillo y oscila con el viento.
	var ruta = j.desvio.ruta
	if variante == 2:
		var pivote := Vector3(-.465, 0, 0)
		ruta._chapa.rotation.z = -1.38 + .18 * sin(t * 3.6)
		ruta._chapa.position = chapa_previa * pivote - ruta._chapa.basis * pivote
	var aviso: Vector3 = ruta._poste.global_position + Vector3.UP * 1.35
	var cruce := CENTRO + Vector3(.15, .02, .12 * sin(t * .72))
	cam.look_at(aviso.lerp(cruce, smoothstep(2.1, 3.8, t)))
	motor.pitch_scale = .73 + .23 * smoothstep(6., 9., t)
	if not gesto and t > 3.2:
		gesto = true
		if variante == 3:
			j.gente.gesto("hombre", "senalar", CENTRO)
		elif variante == 2 and coche:
			j.sonido.play_fx("bocina", coche.position)
	if variante == 1:
		var u_baja := smoothstep(4., 6.4, t)
		j.desvio.ruta._cartel.rotation.x = -u_baja * 1.5
		j.desvio.ruta._cartel.position.z = 31.5 + u_baja * .2
	if not miro and t >= 6.:
		miro = true
		if variante == 3:
			j.gente.mirar("hombre", cam)
		elif variante == 1:
			j.sonido.play_fx("chapa", CENTRO)
			j.gente.reposo(actor, "reloj")


func cerrar():
	motor.stop()
	j.desvio.ruta._cartel.transform = cartel_previo
	j.desvio.ruta._chapa.transform = chapa_previa
	j.desvio.ruta._chapa.visible = chapa_visible
	j.desvio.ruta._girar(0. if j.desvio.ruta.corregido else PI / 2, false)
	if actor != "":
		j.gente.ocultar(actor)
	if variante == 3:
		j.gente.ocultar("hombre")
		j.desvio.elenco._chaleco.hide()
		j.desvio.elenco._gorra.hide()
	hide()
	queue_free()
