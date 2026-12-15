extends SceneTree
## De la ventanilla a la planilla y de vuelta a la camioneta, con la puerta real.
const Actores = preload("res://desvio_actores.gd")
const DT := 1. / 30.
var j
var elenco
var a
var fallos := 0
var caso := ""
var pie: Vector3
var libre: bool


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://asedio_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", caso, " ", texto, " ", a.estado, " ", elenco.estado)


func paso():
	j.gente._process(DT)
	elenco._process(DT)
	var punto: Vector3 = j.gente.posicion("hombre")
	if punto.distance_to(pie) > .14:
		if libre and not j.gente._pisable(pie, punto):
			print("Colisión ", caso, " ", pie, " -> ", punto, " ", a.estado)
			libre = false
		pie = punto


func recorrer(nombre: String, abierta: bool, esperado: String):
	caso = nombre
	j.nico.position = Vector3(-2., 0, -2.47)
	j.nico.velocity = Vector3.ZERO
	if abierta != j.edificio.puertas.servicio.abierta:
		j.accion_puerta("servicio")
		await create_timer(.7).timeout
	elenco.fase("decision", true)
	libre = true
	pie = j.gente.posicion("hombre")
	elenco.presionar()
	for i in 125:
		paso()
	elenco.rodear()
	for i in 400:
		paso()
		if elenco.en_lateral:
			break
	ver(elenco.en_lateral, "llegada a la puerta de servicio")
	if caso == "visto":
		j.nico.position = Vector3(6.7, 0, 3.4)
	if caso == "pasos":
		j.nico.position = Vector3(3.3, 0, -.8)
		j.nico.velocity = Vector3(3., 0., 0.)
	var entro := false
	var segundos := 0.
	var resultado := ""
	for i in 900:
		paso()
		segundos += DT
		resultado = a.avanzar(DT, caso == "cerrojo", (caso == "telefono" and segundos > 4.) or (caso == "tarde" and a._robo), caso == "patrulla", caso == "viajero")
		entro = entro or a.dentro
		if j.edificio.puertas.servicio.moviendo:
			await create_timer(.7).timeout
		if resultado != "":
			break
	print(nombre, " ", snappedf(segundos,.01), "s ", resultado, " vio ", a.detectado, " oyó ", a.escucho)
	ver(resultado == esperado, "resultado")
	ver(a.avanzar(DT, false, false, true, true) == resultado, "mantiene resultado si hay una lectura")
	ver(entro == (caso != "cerrojo"), "cruza la hoja sólo si la puerta quedó sin traba")
	ver(a._hoja.visible == (resultado == "salvo"), "las hojas quedan donde corresponde")
	if caso == "visto":
		ver(a.detectado, "reacciona a Nico al entrar")
	if caso == "pasos":
		ver(a.escucho, "oye los pasos")
	if caso == "cerrojo":
		ver(not j.edificio.puertas.servicio.abierta, "la traba aguanta")
	if caso == "forzar":
		ver(j.edificio.puertas.servicio.abierta and segundos > 6.2, "fuerza la puerta si nadie actúa")
	elenco.fase("salida")
	for i in 1100:
		paso()
		if elenco.estado == "sube":
			break
	ver(libre and not a.dentro and elenco.estado == "sube", "vuelve hasta la camioneta")
	for i in 650:
		paso()
		if not elenco.auto_actual:
			break
	ver(elenco.estado == "" and not a.dentro, "sale del playón")
	elenco.fase("amanecer")
	ver(a._hoja.visible and not a._objeto.visible, "parte de la mañana disponible")


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	elenco = Actores.new()
	j.mundo.add_child(elenco)
	elenco.montar(j)
	a = elenco.asedio
	elenco.set_process(false)
	j.gente.set_process(false)
	await recorrer("abierta", true, "robo")
	await recorrer("forzar", false, "robo")
	await recorrer("cerrojo", false, "salvo")
	await recorrer("telefono", true, "salvo")
	await recorrer("patrulla", false, "salvo")
	await recorrer("viajero", false, "salvo")
	await recorrer("viajero", true, "robo")
	await recorrer("tarde", true, "robo")
	await recorrer("visto", true, "robo")
	await recorrer("pasos", true, "robo")
	print("ASEDIO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
