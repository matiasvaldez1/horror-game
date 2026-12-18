extends Node
const Copy = preload("res://copy.gd")
const Charlas = preload("res://charlas.gd")
## Interfaz entre El Desvío, el modo de exploración y los sistemas de la estación.
signal cambio_etapa(nombre: String)
signal eleccion(detalle: String)
## Una fila de telemetría de ritmo: segundos jugados, hora, etapa y evento.
signal medida(fila: String)
var ensayo := false
var partida := "user://turno02.cfg"
const VIDRIO = Vector3(1.46, 0, -4.61)
const CHAPA = Vector3(9.32, 0, 2.05)
const FIJO = Vector3(1.18, 1.15, 2.24)
const MONITOR = Vector3(-.35, 1.74, 4.4)
const MOSTRADOR = Vector3(.08, 0, 1.13)
## La planilla de relevo, colgada en la pared de atrás de la caja (centro de la tabla).
const PLANILLA = Vector3(1.25, 1.5, 4.915)
## Paño de vidrio del frente, a la izquierda de la entrada (la ventanilla está a la derecha): ahí se pega
## el hombre.
const PANO = Vector3(-1.8, 0, -4.35)
const CAMIONETA := Vector3(-26, 1.0, -17.9)
var j
var ui
var gente
var playa
var audio
var hud
var etapa := "inicio"
var reloj := 0.0
var activo := false
var pendiente := ""
var quien := ""
var tramo := 0
var planilla: Area3D
var birome: MeshInstance3D
var reposo_birome: Transform3D
## Telemetría de ritmo: CSV en user:// con una fila por etapa, tarea y visita.
var ritmo := "user://ritmo.csv"
var sesion := ""
var jugado := 0.0
var marcas_ritmo: Array = []
var cliente := ""
var vida := ""
var pidio := ""
var llama := ""
var llamadas := {}
var calma := 0.0
var minutos := 48.0
const SIN_AVISO := ["desvio_amenaza", "desvio_decision", "fin"]
const Tramos = preload("res://tramos.gd")


func preparar(juego, actores, pantallas):
	j = juego
	gente = actores
	ui = pantallas
	playa = j.playa
	audio = j.sonido
	hud = j.hud
	# Las pruebas que recargan la escena guardan aparte, sin tocar la partida de verdad.
	partida = j.get_tree().get_meta(&"tn_partida", partida)
	ritmo = j.get_tree().get_meta(&"tn_ritmo", ritmo)
	ui.aceptada.connect(responder)
	ui.saltar_corte.connect(saltar_cartel)
	ui.relato_fin.connect(saltar_cartel)
	j.tareas.hecha.connect(func(id): medir("tarea:" + id))
	ui.pip.connect(audio.voz)
	# La boca de quien habla sigue cada sílaba; si Nico se les viene encima, reaccionan.
	ui.pip.connect(func(_voz): gente.silaba(quien))
	gente.atento(j.nico.cam, func(): return j.objetos.mano, reacciona)
	gente.reaccion.connect(comentar)
	# En la portada, Esc no cierra el juego: lleva el cursor a «Salir».
	ui.atras.connect(
		func():
			if ui.modo == "inicio":
				ui.apuntar(ui.opciones.size() - 1)
			else:
				j.poner_pausa(true)
	)
	# La planilla de relevo: Sergio firmó arriba, Nico firma abajo a la mañana. Cuelga de un clavo en la
	# pared de atrás, arriba de la mesada, en una tabla roja con broche. En la hoja, Y sale de la pared hacia
	# el salón y Z baja por el papel.
	var hoja := Node3D.new()
	j.mundo.add_child(hoja)
	hoja.position = PLANILLA
	hoja.basis = Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN)
	# Tabla de cuerina, carbónico y la hoja desprendible, apretados por el broche.
	j.g.box(hoja, Vector3(0, -.004, 0), Vector3(.25, .008, .36), "#8e2523")
	j.g.box(hoja, Vector3(.004, .0015, .02), Vector3(.214, .003, .3), "#355080")
	j.g.box(hoja, Vector3(0, .0045, .022), Vector3(.206, .003, .292), "#efe6cc")
	j.g.box(hoja, Vector3(0, .009, -.158), Vector3(.13, .014, .046), "#b9bcb8")
	j.g.box(hoja, Vector3(0, .017, -.146), Vector3(.1, .004, .016), "#8e918d")
	j.g.cyl(hoja, Vector3(0, -.002, -.205), .007, .016, "#6d6a62", 6)
	var titulo_libro = j.g.label(hoja, Copy.t("registro_camioneta.titulo"), Vector3(0, .0085, -.105), .18, "#832d1a")
	titulo_libro.rotation.x = -PI / 2
	for i in 6:
		j.g.box(
			hoja,
			Vector3(-.01 if i % 2 else 0, .0085, -.07 + i * .034),
			Vector3(.15 if i % 2 else .17, .0005, .004),
			"#6f6252"
		)
	# La birome cuelga del broche con un hilo, del costado de la tabla.
	birome = j.g.cyl(hoja, Vector3(-.105, .012, .03), .006, .13, "#1f3f8a")
	birome.rotation.x = PI / 2
	reposo_birome = birome.transform
	planilla = j.g.action(
		j.mundo, PLANILLA + Vector3(0, 0, -.04), Vector3(.3, .4, .1), "planilla_relevo", Copy.t("final.accion.planilla")
	)


func saltar_cartel():
	if j and j.desvio.activo:
		j.desvio.seguir()


func cursor(visible: bool):
	if visible:
		j.tareas.frotando = false
	if not j.prueba:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	j.nico.enfocar = false
	j.blanco = null


func portada():
	ui.portada()
	hud.visible = false
	cursor(true)
	j.titulo.empezar()


func jugar():
	if ui.modo == "dialogo":
		j.conversacion.terminar()
	j.titulo.parar()
	ui.limpiar()
	hud.visible = true
	cursor(false)


func elegir_modo(opcion: String):
	if j.carga:
		return
	if (
		ui.instantaneo
		or DisplayServer.get_name() == "headless"
		or opcion in [Copy.t("portada.ajustes"), Copy.t("portada.salir")]
	):
		_entrar_modo(opcion)
		return
	j.abrir_carga()
	await j.carga.tramo(Copy.t("carga.turno"), .2)
	# Evitar renderizar el mundo a medio montar en cada corte de la carga.
	var modo = j.vista.render_target_update_mode
	j.vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	await _entrar_modo(opcion)
	j.vista.render_target_update_mode = modo
	if opcion in [Copy.t("menu.inicio"), Copy.t("menu.continuar")] and j.desvio.activo:
		await j.desvio.preparar_entrada(opcion == Copy.t("menu.inicio"))
	await j.carga.tramo(Copy.t("carga.lista"), 1.)
	j.cerrar_carga()


func _entrar_modo(opcion: String):
	if opcion in [Copy.t("menu.inicio"), Copy.t("menu.continuar")]:
		await j.desvio.empezar(opcion == Copy.t("menu.continuar"))
		return
	if opcion == Copy.t("portada.ajustes"):
		j.ajustes.abrir()
		return
	if opcion == Copy.t("portada.salir"):
		hud.confirmar(j.salir)
		return
	jugar()
	if opcion == Copy.t("portada.explorar_estacion"):
		hud.aviso(Copy.t("guia.explorar.teclas", {"movimiento": j.nico.movimiento}), 6)


func fijar_hora(hora: String):
	hud.reloj.text = hora
	var partes := hora.split(":")
	if partes.size() == 2:
		minutos = int(partes[0]) * 60 + int(partes[1])


func abierta(id: String) -> bool:
	return j.edificio.puertas[id].abierta


func hablar(accion: String, nombre: String, linea: String, opciones: Array, actor: String = ""):
	# Conversaciones de la libreta: la primera vez de cada charla, con la hora y quién.
	if j.desvio and j.desvio.activo:
		Charlas.anotar(j.desvio, accion, nombre)
	pendiente = accion
	quien = actor
	if actor != "":
		gente.hablando(actor, true, linea)
		var gesto := gesto_de(accion, linea)
		if gesto != "" and gente.has_method("gesto"):
			gente.gesto(actor, gesto, GESTOS_LUGAR.get(accion))
		var cara: Array = expresion_de(accion, linea)
		gente.expresion(actor, cara[0], cara[1], cara[2])
	var seguido: bool = j.conversacion.empezar(actor)
	var voz: String = (
		{
			"casa_mama": "mariana",
			"vec_kiosquera": "mariana",
			"vec_mecanico": "diego",
			"vec_cliente": "ruben",
			"vec_barrendero": "ruben",
			"vec_lito": "ruben"
		}
		. get(actor, actor)
	)
	if actor.begins_with("vec_"):
		voz = (
			{
				"vec_banco": "ruben",
				"vec_peaton": "mariana",
				"vec_ciclista": "diego",
				"vec_pibe": "nico",
				"vec_borracho": "ruben"
			}
			. get(actor, voz)
		)
	if accion in ["paseo_llamada", "paseo_direccion"]:
		voz = "mariana"
	if voz == "don_oscar":
		voz = "diego"
	if voz == "viajero":
		voz = "ruben"
	if accion.begins_with("d/llamada"):
		voz = "mariana"
	if accion.begins_with("d/pasado_"):
		voz = preload("res://pasado.gd").VOCES.get(accion, voz)
	if voz == "sergio" or accion.begins_with("ser_"):
		voz = "diego"
	if voz == "cliente" or accion.begins_with("eq_"):
		voz = "ruben"
	# La voz sale de quién habla, no del texto: el nombre se puede reescribir en copy/textos.md.
	if (
		voz == ""
		and (
			nombre
			in [
				Copy.t("quien.mariana_telefono"), Copy.t("quien.voz_otro_lado_chapa"), Copy.t("quien.voz_desde_costado")
			]
		)
	):
		voz = "mariana"
	ui.dialogo(nombre, linea, opciones, voz, seguido)
	cursor(true)


func comentar(id: String, texto: String):
	if ui.modo != "" or j.pausa or hud.tiempo > .3:
		return
	hud.aviso(texto, 2.6)
	audio.voz({"sergio": "diego", "cliente": "ruben"}.get(id, id))
	gente.murmurar(id, texto)


## Lo más tenso de la campaña no se interrumpe con avisos de la caja, del mate ni de la gente. En «Ahora
## no» es cuando ya no hay nadie en la caja (la persecución y el final); SIN_AVISO es de El Desvío.
func sin_aviso() -> bool:
	if Tramos.existe(etapa):
		return Tramos.rasgo(etapa, "caja") == "nadie"
	return etapa in SIN_AVISO


func reacciona(id: String) -> bool:
	if id == "hombre":
		return true
	if sin_aviso() or trabajando():
		return false
	return not j.inquietud.en_curso()


func trabajando() -> bool:
	var t = j.tareas
	return (
		t.frotando
		or t._reponiendo != ""
		or (t._medicion != null and t._medicion.is_valid())
		or j.objetos.sorbiendo()
		or j.objetos.mirando
		or j.playa.moviendo
	)


const GESTOS := {
	"d/inicio": "saludo_corto",
	"d/mandado": "asentir",
	"d/fotos": "leer_foto",
	"d/elvira1": "leer_foto",
	"d/vecino": "senalar",
	"d/remis": "peso",
	"d/huella": "negar",
	"d/cubiertas": "negar",
	"d/llega": "inclinar",
	"d/vial": "doble_toque",
	"d/vial2": "desestimar",
	"d/favor": "asentir",
	"d/confirmar": "buscar_adentro",
	"d/relevo": "reloj",
	"d/familia": "retrovisor",
	"d/cargar": "hombros",
	"d/oscar": "escuchar",
	"d/ruta_oscar": "retrovisor",
	"d/clio": "sin_senal",
	"d/nombre": "retrovisor",
	"d/ruta_clio": "pedir",
	"d/mentira": "negar",
	"d/duda": "escuchar",
	"d/ultimo": "retrovisor",
	"d/delfin": "abrigarse",
	"d/visita": "abrigarse",
	"d/exige": "pedir",
	"d/entregar": "pedir",
}

const GESTOS_LUGAR := {
	"d/vecino": Vector3(52.1, 1.1, 83.35),
}

const EXPRESIONES := {
	"d/fotos": [0.0, .0012, false],
	"d/cubiertas": [.0007, -.0003, false],
	"d/confirmar": [.0002, .0002, true],
	"d/cargar": [0.0, .0007, false],
	"d/oscar": [.0005, .0002, false],
	"d/mentira": [.0004, .0011, false],
	"d/duda": [.0009, -.0004, true],
	"d/delfin": [.0012, .0013, true],
	"d/visita": [.0012, .0013, true],
	"d/amenaza": [.00083, .00017, true],
	"d/exige": [.0006, 0.0, true],
	"d/prueba": [0.0, 0.0, true],
	"d/entregar": [.001, -.0003, true],
}


func gesto_de(accion: String, _linea: String) -> String:
	return GESTOS.get(accion, "")


func expresion_de(accion: String, _linea: String) -> Array:
	return EXPRESIONES.get(accion, [0.0, 0.0, false])


func manos_libres():
	var b: RigidBody3D = j.objetos.mano
	j.tareas.frotando = false
	if not b:
		return
	var mate = j.mate
	if b in [mate.mate, mate.pava, mate.termo, mate.yerba, mate.bombilla]:
		j.objetos.soltar(false)
		mate.volver(b)
	elif b.has_meta("pose") or b.get_meta("id") == "balde":
		j.objetos.soltar(false)
		j.objetos.reponer(b)
	else:
		j.objetos.soltar()


func corte_shop(cortar: bool):
	j.edificio.corte_shop(cortar)
	playa.corriente(not cortar)
	audio.sin_corriente = cortar
	# El ojo tarda en adaptarse al corte. Sólo oscurecer la vista 3D desde el local.
	var p: Vector3 = j.nico.position
	var dentro := absf(p.x) < 5 and p.z > -4 and p.z < 5
	j.pantalla.modulate = Color(.22, .25, .32) if cortar and dentro else Color.WHITE


func medir(evento: String):
	var marca := [snappedf(jugado, .1), hud.reloj.text, etapa, evento]
	marcas_ritmo.append(marca)
	var fila := "%.1f,%s,%s,%s" % marca
	medida.emit(fila)
	# El registro mide el tiempo sin progresar entre una tarea, una etapa o una opción y la siguiente.
	j.registro.avance(self, evento, jugado)
	if ensayo or ritmo == "" or sesion == "":
		return
	var nuevo := not FileAccess.file_exists(ritmo)
	var f := FileAccess.open(ritmo, FileAccess.WRITE if nuevo else FileAccess.READ_WRITE)
	if f == null:
		return
	if nuevo:
		f.store_line("sesion,segundos,hora,etapa,evento")
	f.seek_end()
	f.store_line(sesion + "," + fila)


func resumen_ritmo() -> String:
	var lineas: Array[String] = []
	var previa := ""
	var desde := 0.0
	for m in marcas_ritmo:
		if m[3] != "etapa":
			continue
		if previa != "":
			lineas.append("%s  %.0f s" % [previa, m[0] - desde])
		previa = m[2]
		desde = m[0]
	if previa != "" and previa != "fin":
		lineas.append("%s  %.0f s" % [previa, jugado - desde])
	lineas.append("Total  %.0f s  (%.1f min)" % [jugado, jugado / 60.0])
	return "\n".join(lineas)


func responder(i: int):
	if ui.modo == "dialogo" and ui.opciones.size() > 1:
		medir("opcion:%s:%d" % [pendiente, i + 1])
	eleccion.emit((pendiente if pendiente != "" else ui.modo) + "  /  " + str(i + 1) + "  " + ui.opciones[i])
	if ui.modo == "inicio":
		elegir_modo(ui.opciones[i])
		return
	if ui.modo == "final":
		j.salir(i == 0)
		return
	if ui.modo != "dialogo":
		return
	if quien != "":
		gente.hablando(quien, false)
	var turno := pendiente
	pendiente = ""
	quien = ""
	jugar()
	if j and j.desvio.activo and turno.begins_with("d/"):
		j.desvio.responder(turno.trim_prefix("d/"), i)
		return
	if j.paseo.responder(turno, i):
		return


func avanzar(dt: float):
	if j and j.desvio.activo and not j.pausa:
		j.desvio.avanzar(dt)


func ronda():
	j.desvio.ronda()


func celular():
	j.desvio.celular()


func texto_accion(id: String) -> String:
	return j.desvio.texto(id)
