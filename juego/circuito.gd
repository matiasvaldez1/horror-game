extends Node
## Cámara de seguridad. El monitor y su ampliación leen la misma textura.
## Sólo guardamos cuadros durante la visita, nunca se escribe video a disco.
const ATRASO := 3.0
const VIDRIO := Vector3(1.85, 0, -5.13)
const ESQUINA := Vector3(7.35, 0, -4.85)
const LATERAL := Vector3(9.4, 0, .48)
var j
var salida: ImageTexture
var activo := false
var tiempo := 0.0
var cuadros: Array[Dictionary] = []
var salio := false
var llego := false
var pendiente := false


func montar(juego):
	j = juego
	j.historia.cambio_etapa.connect(_etapa)
	set_process(false)


func _etapa(nombre: String):
	if nombre == "regresa" and j.historia.activo and not j.historia.ensayo:
		empezar()
	elif activo:
		terminar()


func empezar():
	if activo:
		return
	activo = true
	tiempo = 0.0
	salio = false
	llego = false
	pendiente = false
	if j.local._crt:
		var imagen: Image = j.local._crt.get_texture().get_image()
		if imagen and not imagen.is_empty():
			salida = ImageTexture.create_from_image(imagen)
			j.local.senal(salida)
	j.gente.ubicar("mariana", VIDRIO, 0.0)
	j.gente.quitar_campera()
	j.gente.vigilar("mariana", j.nico.cam, true)
	j.historia.medir("camara:vidrio")
	set_process(true)


func terminar():
	if not llego:
		j.gente.ocultar("mariana")
	activo = false
	cuadros.clear()
	if salida:
		j.local.senal(j.local._crt.get_texture())
		salida = null
	set_process(false)


func _process(dt: float):
	tiempo += dt
	# El cuadro solicitado por el CRT se lee en el siguiente ciclo de dibujo.
	if salida and pendiente:
		var imagen: Image = j.local._crt.get_texture().get_image()
		if imagen and not imagen.is_empty():
			cuadros.append({"t": tiempo, "imagen": imagen})
		while not cuadros.is_empty() and cuadros[0].t <= tiempo - ATRASO:
			salida.update(cuadros.pop_front().imagen)
	pendiente = j.local._elapsed == 0.0
	if not salio and tiempo >= 1.1:
		salio = true
		j.gente.vigilar("mariana", null, false)
		j.gente.andar("mariana", [ESQUINA, Vector3(7.6, 0, -.55), Vector3(8.8, 0, -.48), LATERAL], 2.25, 0.0)
	if salio and not llego and not j.gente.en_camino("mariana"):
		llego = true
		j.gente.ocultar("mariana")
		var abierta: bool = j.edificio.puertas.servicio.abierta
		var lugar := Vector3(8.54, 1.0, 2.05)
		j.sonido.play_fx("inq_ripio" if abierta else "inq_bisagra", lugar)
		j.historia.medir("camara:abierta" if abierta else "camara:cerrada")
	if tiempo >= 12.0 and j.lectura != "monitor":
		terminar()
