extends Node
const Copy = preload("res://copy.gd")
## Cámara de seguridad. El monitor y su ampliación leen la misma textura.
## Sólo guardamos cuadros durante la visita, nunca se escribe video a disco.
const ATRASO := 3.0
const VIDRIO := Vector3(1.85, 0, -5.13)
const ESQUINA := Vector3(7.35, 0, -4.85)
const LATERAL := Vector3(9.4, 0, .48)
## El CRT dibuja a 6 cuadros por segundo; la cinta guarda uno sí y otro no.
const SALTEO := 2
## Lugares de la cinta: lo que entra en el atraso a 3 cuadros por segundo, más dos de margen.
const LUGARES := 11
## Capa que solo ve la cámara de seguridad: Mariana pasa por el monitor, nunca por el vidrio.
const CAPA_MONITOR := 9
## El recorrido del cuerpo en el playón termina antes que la señal: a los 12 s sin nadie mirando.
const DURACION := 12.0
var j
var salida: ImageTexture
var activo := false
var tiempo := 0.0
## Cinta circular: las imágenes se reemplazan en su lugar, la cola nunca crece.
var cuadros: Array[Image] = []
var tiempos := PackedFloat32Array()
var cabeza := 0
var cuantos := 0
var _salteo := 0
var salio := false
var llego := false
var pendiente := false
## Barro que dejó la figura en el umbral de la chapa si la encontró abierta. Nico lo nota una sola vez.
var barro: Array = []
var barro_visto := false
const UMBRAL := Vector3(8.2, 0, 2.05)


func montar(juego):
	j = juego
	j.historia.cambio_etapa.connect(_etapa)
	# Mariana dormida en el Renault respira y, si la miran, se acomoda una vez.
	j.gente.acostar(j.playa._dormida)
	set_process(false)
	set_physics_process(false)


func _etapa(nombre: String):
	# Al volver a las 03:12 (retomar o el panel) no queda barro de otra pasada.
	if nombre in ["partida", "monitor"] and not barro.is_empty():
		limpiar_barro()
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
	_salteo = 0
	vaciar()
	if j.local._crt:
		var imagen: Image = j.local._crt.get_texture().get_image()
		if imagen and not imagen.is_empty():
			salida = ImageTexture.create_from_image(imagen)
			j.local.senal(salida)
	j.gente.ubicar("mariana", VIDRIO, 0.0)
	j.gente.quitar_campera()
	j.gente.vigilar("mariana", j.nico.cam, true)
	# Del otro lado del vidrio no hay nadie: lo que pasa, pasa en el monitor y con tres segundos de atraso.
	j.gente.solo_capa("mariana", CAPA_MONITOR)
	j.nico.cam.set_cull_mask_value(CAPA_MONITOR, false)
	j.historia.medir("camara:vidrio")
	set_process(true)


func terminar():
	if not llego:
		j.gente.ocultar("mariana")
	j.gente.solo_capa("mariana", 0)
	activo = false
	vaciar()
	if salida:
		j.local.senal(j.local._crt.get_texture())
		salida = null
	set_process(false)


func vaciar():
	cabeza = 0
	cuantos = 0


func en_cola() -> int:
	return cuantos


## Guarda el cuadro en el lugar más viejo de la cinta, reusando la imagen si ya estaba.
func grabar(imagen: Image):
	var lugar := (cabeza + cuantos) % LUGARES
	if cuantos == LUGARES:
		cabeza = (cabeza + 1) % LUGARES
	else:
		cuantos += 1
	if cuadros.size() < LUGARES:
		cuadros.resize(LUGARES)
		tiempos.resize(LUGARES)
	if cuadros[lugar] == null or cuadros[lugar].get_size() != imagen.get_size():
		cuadros[lugar] = imagen
	else:
		cuadros[lugar].copy_from(imagen)
	tiempos[lugar] = tiempo


func _process(dt: float):
	tiempo += dt
	# El cuadro solicitado por el CRT se lee en el siguiente ciclo de dibujo, uno sí y otro no.
	if salida and pendiente:
		_salteo = (_salteo + 1) % SALTEO
		if _salteo == 0:
			var imagen: Image = j.local._crt.get_texture().get_image()
			if imagen and not imagen.is_empty():
				grabar(imagen)
		var mostrar := -1
		while cuantos > 0 and tiempos[cabeza] <= tiempo - ATRASO:
			mostrar = cabeza
			cabeza = (cabeza + 1) % LUGARES
			cuantos -= 1
		if mostrar >= 0:
			salida.update(cuadros[mostrar])
	pendiente = j.local._crt != null and j.local._elapsed == 0.0
	if not salio and tiempo >= 1.1:
		salio = true
		j.gente.vigilar("mariana", null, false)
		j.gente.andar("mariana", [ESQUINA, Vector3(7.6, 0, -.55), Vector3(8.8, 0, -.48), LATERAL], 2.25, 0.0)
	if salio and not llego and not j.gente.en_camino("mariana"):
		llego = true
		j.gente.ocultar("mariana")
		j.gente.solo_capa("mariana", 0)
		var abierta: bool = j.edificio.puertas.servicio.abierta
		var lugar := Vector3(8.54, 1.0, 2.05)
		j.sonido.play_fx("inq_ripio" if abierta else "inq_bisagra", lugar)
		j.historia.medir("camara:abierta" if abierta else "camara:cerrada")
		j.historia.puerta_de_la_camara(abierta)
		if abierta:
			embarrar()
	if tiempo >= DURACION and j.lectura != "monitor":
		terminar()


## Dos pisadas para adentro, una para afuera y el barro que chorreó en el umbral. Se pinta en el mismo piso
## del depósito: no hay material nuevo que compilar.
func embarrar():
	limpiar_barro()
	barro_visto = false
	var pasos := [
		[Vector3(8.36, .004, 2.16), -PI / 2], [Vector3(8.02, .004, 1.96), -PI / 2], [Vector3(8.2, .004, 2.3), PI / 2]
	]
	for k in pasos.size():
		barro.append(j.g.ensuciar(pasos[k][0], Vector2(.12, .29), "#3a3027", "pisada", k, pasos[k][1], j.edificio))
	barro.append(j.g.ensuciar(Vector3(8.42, .004, 2.05), Vector2(.3, .5), "#3a3027", "barro", 1, 0.0, j.edificio))
	set_physics_process(true)


func limpiar_barro():
	for m in barro:
		j.g.limpiar(m)
	barro.clear()
	set_physics_process(false)


## Nico ve el barro desde adentro del depósito, de cerca y mirando para abajo, hacia la chapa.
func _physics_process(_dt: float):
	if barro_visto or j.pausa or j.lectura != "":
		return
	var cam: Camera3D = j.nico.cam
	var p := cam.global_position
	var hacia := UMBRAL - p
	if not j.interior(p) or Vector2(hacia.x, hacia.z).length() > 3.2:
		return
	if hacia.normalized().dot(-cam.global_basis.z) < .82:
		return
	barro_visto = true
	j.historia.medir("camara:barro")
	j.hud.aviso(Copy.t("camara.barro"), 4.5)
	set_physics_process(false)
