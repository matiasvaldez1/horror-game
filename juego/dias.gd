extends Node
## Director de «Ahora no»: cinco días en la estación, del martes 14 al sábado 18 de noviembre de 2006.
## No tiene trama: guarda, lleva el día, el tramo, el paso y el reloj, y le pasa cada cosa al día que toca
## (dia_martes.gd … dia_sabado.gd). Lo que hay que saber de un tramo se le pregunta a la tabla (tramos.gd).
## Queda en j.desvio: es el nombre que ya usan los demás sistemas.
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const Conciencia = preload("res://conciencia.gd")
const DIAS := [
	preload("res://dia_martes.gd"),
	preload("res://dia_miercoles.gd"),
	preload("res://dia_jueves.gd"),
	preload("res://dia_viernes.gd"),
	preload("res://dia_sabado.gd"),
]
## Dónde aparece Nico al empezar cada día y hacia dónde mira: junto a su auto, al costado del depósito.
## El sábado llega caminando por la banquina.
const AUTO := [Vector3(10.6, 0, 6.4), Vector3(8.6, 1.2, 2.7)]
const BANQUINA := [Vector3(-14.0, 0, -16.5), Vector3(0, 1.5, -4)]
## Cada cuántos segundos de juego corre un minuto del reloj, hasta el tope del tramo.
const MINUTO := 45.0
## Ninguna charla espera para siempre: la que nadie contesta en estos segundos se cierra sin respuesta (el
## miércoles lleva su propio reloj de charla, más corto). Lo que quedaba por decidir cae en su omisión
## cuando vence el paso. La única espera sin tope es la elección del final (el tramo con `espera`).
const CHARLA_TOPE := 60.0
signal dia_cerrado(n: int)
signal dia_abierto(n: int)
var j
var h
var activo := false
## El id de tramo. Se llama «fase» porque así lo leen los demás sistemas.
var fase := ""
var paso := ""
var datos := {}
## "" | "entrega" | "huida"
var final := ""
## 0 martes … 4 sábado.
var dia := 0
# Los satélites que siguen, con el nombre de siempre.
var luz
var elenco
var vida
var vidrio
var mapa
var cobro = preload("res://desvio_cobro.gd").new()
# Los nuevos. La bandeja y las llamadas las trae el paquete del Nokio.
var conciencia := Conciencia.new()
var bandeja
var llamadas
var sustos
var persecucion
var finales
var tiempo_paso := 0.0
var segundos := 0.0
var cartel := 0.0
## Cuántas veces habló alguien por el director: una línea repetida también cuenta como pista.
var habladas := 0
var _dias: Array = []
var _dia
## Lo que está en pantalla entre un día y el otro: "" | "relato" | "placa".
var _cierre := ""
var _cargando := false
var _puertas := {}
var _dicho: Array = []
var _charla_t := 0.0


func archivo() -> String:
	return str(j.historia.partida) + ".dias"


func leer():
	var cfg := ConfigFile.new()
	if not FileAccess.file_exists(archivo()) or cfg.load(archivo()) != OK:
		return null
	var d = cfg.get_value("campana", "partida", {})
	if (
		d is Dictionary
		and d.get("version") == 3
		and d.get("fase") is String
		and Tramos.existe(d.fase)
		and d.get("datos") is Dictionary
		and d.get("paso") is String
		and d.get("tareas") is Dictionary
	):
		return d
	return null


func guardada() -> bool:
	return leer() != null


func guardar():
	if not activo or h.ensayo or fase.is_empty() or final != "":
		return
	var cfg := ConfigFile.new()
	var d := {
		"version": 3,
		"fase": fase,
		"paso": paso,
		"dia": dia,
		"datos": datos,
		"tareas": j.tareas.estado(),
		"paseo": j.paseo.guardar(),
		"bici": j.paseo.bici.position,
		"rumbo": j.paseo.bici.rotation.y,
		"servicio": j.edificio.puertas.servicio.abierta,
		"frente": j.edificio.puertas.frente.abierta,
		"corriente": j.corriente.estado,
		"posicion": [j.nico.position, j.nico.rotation.y],
		"minutos": int(h.minutos),
		"lavado": vidrio.estado(),
	}
	cfg.set_value("campana", "partida", d)
	var nombre := ProjectSettings.globalize_path(archivo())
	if cfg.save(nombre + ".tmp") != OK or DirAccess.rename_absolute(nombre + ".tmp", nombre) != OK:
		j.hud.aviso(Copy.t("guardado.sin_espacio"))


func empezar(continuar := false, ensayo := false):
	h = j.historia
	var anterior = leer() if continuar else null
	if continuar and anterior == null:
		h.portada()
		return
	h.jugar()
	h.activo = true
	h.ensayo = ensayo
	h.jugado = 0.0
	h.sesion = "dias-" + Time.get_datetime_string_from_system()
	h.marcas_ritmo.clear()
	activo = true
	j.hud.atajos(true)
	j.nico.inicio()
	j.local.venta(false, false)
	j.playa.estacionar("ruta")
	j.playa.carga(0)
	j.perro.modo("libre")
	if not luz:
		await _montar()
	datos = {}
	final = ""
	_cierre = ""
	habladas = 0
	if anterior:
		# En partidas anteriores a la simplificación, conservar lo ya cobrado y las decisiones.
		if anterior.fase == "mar_surtidor" and anterior.paso == "armario":
			anterior.paso = "cargar"
		elif anterior.fase == "mar_caja" and anterior.paso in ["vuelto", "parabrisas", "numero"]:
			anterior.fase = "mar_tormenta"
			anterior.paso = "sergio_se_va"
		datos = anterior.datos
		dia = clampi(int(anterior.get("dia", Tramos.dia(anterior.fase))), 0, DIAS.size() - 1)
		j.tareas.restaurar(anterior.tareas)
		j.paseo.restaurar(anterior.get("paseo", {}))
		_puerta("servicio", anterior.get("servicio", false))
		_puerta("frente", anterior.get("frente", _puertas.frente))
		var donde = anterior.get("posicion")
		if donde is Array and donde.size() == 2 and donde[0] is Vector3:
			j.nico.position = donde[0]
			j.nico.rotation.y = float(donde[1])
		ir(anterior.fase, true, anterior)
		return
	dia = 0
	ubicar(dia)
	ir(Tramos.primero(dia), true)
	placa(Copy.t("prologo.lugar"))


## Monta una sola vez los satélites que siguen y los cinco días. Con la barra de carga, de a un paso.
func _montar():
	vidrio = preload("res://desvio_parabrisas.gd").new()
	elenco = preload("res://desvio_actores.gd").new()
	luz = preload("res://desvio_luz.gd").new()
	vida = preload("res://desvio_vida.gd").new()
	var avance := .2
	for sistema in [elenco, luz, vidrio, vida]:
		j.mundo.add_child(sistema)
		sistema.montar(j)
		if j.carga:
			avance += .14
			await j.carga.paso(avance)
	# El reloj único: la puesta del playón y el parabrisas avanzan antes que el director.
	j.registrar(elenco, -30)
	j.registrar(vidrio, -10)
	conciencia.montar(self)
	sustos = j.sustos
	persecucion = j.persecucion
	finales = j.finales
	for guion in DIAS:
		var uno = guion.new()
		uno.montar(j, self)
		_dias.append(uno)
	for id in ["servicio", "frente"]:
		_puertas[id] = j.edificio.puertas[id].abierta
	j.tareas.hecha.connect(_hecha)
	vidrio.cambio.connect(guardar)
	if j.carga:
		await j.carga.paso(.8)


## Dibuja con la cámara detenida lo que la primera vista va a pedir, para que la carga no se note después.
func preparar_entrada(_nueva: bool):
	var original: Camera3D = j.vista.get_camera_3d()
	if not original:
		return
	var previa := Camera3D.new()
	j.mundo.add_child(previa)
	previa.global_transform = original.global_transform
	previa.fov = original.fov
	previa.make_current()
	var pasos := [.5, 1., 2., 3., 4., 5., 7., 10., 14., 22., 32., original.far]
	for i in pasos.size():
		previa.far = pasos[i]
		await j.carga.tramo(Copy.t("carga.luces"), .82 + .12 * i / pasos.size())
	if luz.sol.visible:
		previa.far = original.far
		await j.preparar_faro(previa)
		previa.global_transform = original.global_transform
	await j.cercania.recorrer(previa, j.carga, j.carga.fraccion, .995)
	original.make_current()
	j.cercania.barrer()
	previa.queue_free()


func _hecha(_id: String):
	if activo:
		guardar()


func detener():
	if not activo:
		return
	activo = false
	if _dia:
		_dia.limpiar()
	vidrio.limpiar()
	for sistema in [luz, elenco, vida]:
		sistema.fase("")
	j.sonido.descolgar()
	if j.get("musica"):
		j.musica.callar()
	j.corriente.reponer({})
	if j.afueras:
		j.afueras.cerco([])
	j.paseo.estado = "pendiente"
	j.paseo._actualizar()
	j.paseo.bici.position = j.paseo.bici.ORIGEN
	_fin_de_carga()
	h.activo = false
	cartel = 0
	_cierre = ""


## Cambia de tramo. Con retoma no repite lo vivido: reconstruye la puesta. «guardado» trae el paso (y lo
## que haga falta) cuando se retoma una partida o se salta desde el panel.
func ir(id: String, retoma := false, guardado: Dictionary = {}):
	if not Tramos.existe(id):
		push_error("Días: no existe el tramo " + id)
		return
	j.sonido.descolgar()
	if _dia and Tramos.dia(id) != dia:
		_dia.limpiar()
	fase = id
	dia = Tramos.dia(id)
	_dia = _dias[dia]
	segundos = 0.0
	h.etapa = id
	h.reloj = 0.0
	h.fijar_hora(Tramos.rasgo(id, "hora"))
	var minutos := int(guardado.get("minutos", -1))
	if minutos >= Tramos.minutos(id) and minutos < Tramos.reloj(Tramos.rasgo(id, "hasta")):
		h.fijar_hora("%02d:%02d" % [minutos / 60, minutos % 60])
	h.cambio_etapa.emit(h.etapa)
	h.medir("etapa")
	vidrio.limpiar()
	elenco.fase(id, retoma)
	luz.fase(id, retoma)
	if retoma:
		reponer()
		vidrio.restaurar(guardado.get("lavado", {}))
	_dia.fase(id, retoma)
	if j.afueras:
		j.afueras.cerco(_dia.cerco(id))
	var entra: String = guardado.get("paso", "")
	if not _dia.tiene(id, entra):
		entra = _dia.primero(id)
	objetivo(entra, j.ui.modo == "", true)


## Cambia el paso y guarda. Dentro de una arena del sábado sólo guarda la entrada.
func objetivo(id: String, mostrar := true, entrada := false):
	paso = id
	tiempo_paso = 0.0
	h.medir("paso:" + id)
	# Al retomar o cambiar de tramo no arrastrar voces ni avisos del anterior.
	if entrada and j.ui.modo == "" and j.lectura == "":
		j.hud.aviso("")
	_dia.paso(id)
	if mostrar:
		j.hud.actualizar_objetivo()
	if entrada or _dia.guarda():
		guardar()


## La placa de un tramo o de un día: la hora o la fecha arriba y una línea abajo.
func placa(linea: String):
	j.ui.corte(nombre_dia() + "  ·  " + fecha(), linea)
	cartel = 4.5
	_cierre = "placa"


func seguir():
	if not activo or j.ui.modo != "corte":
		return
	if final != "":
		j.ui.final(
			Copy.t("dia.final", {"cual": final}),
			Copy.t("dia.cierre", {"dia": nombre_dia()}),
			[Copy.t("final.volver_titulo"), Copy.t("final.salir")]
		)
		h.cursor(true)
		return
	if _cierre == "relato":
		_abrir_dia(dia + 1)
		return
	cartel = 0.0
	if _cierre == "placa":
		_cierre = ""
		_fin_de_carga()
		j.direccion.despertar()
	h.jugar()
	j.hud.actualizar_objetivo()


func avanzar(dt: float):
	h.jugado += dt
	if j.ui.modo == "corte":
		if cartel < 0:
			if j.ui.relato_listo:
				cartel = 10.0
		else:
			cartel -= dt
			if cartel <= 0.0:
				seguir()
		return
	if final != "":
		return
	if j.ui.modo != "" or j.lectura != "":
		_dia.esperar(dt)
		_callar_charla(dt)
		return
	_charla_t = 0.0
	tiempo_paso += dt
	segundos += dt
	h.reloj = segundos
	if int(segundos / MINUTO) != int((segundos - dt) / MINUTO):
		var limite: int = Tramos.reloj(Tramos.rasgo(fase, "hasta"))
		if int(h.minutos) + 1 < limite:
			var m := int(h.minutos) + 1
			h.fijar_hora("%02d:%02d" % [m / 60, m % 60])
	_dia.avanzar(dt)


## Durante la persecución los pensamientos de Nico son pistas, no órdenes.
func indicador() -> String:
	if not activo or not _dia or paso == "" or final != "" or _cierre != "":
		return ""
	if llamadas and llamadas.linea_atendida == "fijo":
		return ""
	if dia == 4 and fase not in ["sab_turno", "sab_apagon"]:
		return ""
	return _dia.pista()


## Para el diagnóstico se conserva la indicación ampliada al vencer el primer plazo.
func meta() -> String:
	if _dia == null:
		return ""
	return _dia.pista() if tiempo_paso < _dia.tope(paso)[0] else _dia.indicacion()


## La hoja Pendientes.
func ronda():
	var filas := PackedStringArray([_dia.indicacion()])
	for fila in _dia.pendientes():
		filas.append(fila)
	j.ver("ronda", Copy.t("libreta.titulo_pendientes") + "   /   " + j.hud.reloj.text, "\n\n".join(filas))
	j.hud.volver.text = Copy.t("libreta.ir_diario")


## Los renglones de la hoja Personal, del más nuevo al más viejo: [hora, texto]. Sólo lo que pasó en
## esta partida: lo que anotó cada día y lo que quedó en el registro de sustos.
func apuntes() -> Array:
	var notas: Array = []
	for uno in _dias:
		notas.append_array(uno.notas())
	notas.append_array(sustos.notas())
	# Lo que encontró caminando (paseos.gd): un renglón por hallazgo.
	if j.afueras and j.afueras.get("paseos"):
		notas.append_array(j.afueras.paseos.notas())
	notas.sort_custom(func(a, b): return a[0] > b[0])
	var renglones := []
	for nota in notas:
		var cuando: int = int(nota[0]) / 1440
		var minutos: int = int(nota[0]) % 1440
		# Lo de hoy lleva la hora; lo de otro día, la fecha.
		var margen := "%02d:%02d" % [minutos / 60, minutos % 60]
		if cuando != dia:
			margen = Tramos.FECHAS[clampi(cuando, 0, Tramos.FECHAS.size() - 1)].left(5)
		renglones.append([margen, Copy.t(nota[1])])
	return renglones


## Lo que se anota en Conversaciones de un nodo de diálogo: lo dice el día que lo trajo (charlas.gd).
func nota_de_charla(nodo: String) -> String:
	for uno in _dias:
		var clave: String = uno.nota_de_charla(nodo)
		if clave != "":
			return clave
	return ""


## La hoja Personal.
func diario():
	var filas := PackedStringArray([nombre_dia() + "  ·  " + fecha()])
	for renglon in apuntes():
		filas.append(renglon[0] + "   " + renglon[1])
	j.ver("diario", Copy.t("libreta.titulo"), "\n\n".join(filas))
	j.hud.volver.text = Copy.t("libreta.ir_tareas")


func croquis():
	if not mapa:
		mapa = preload("res://desvio_mapa.gd").new()
		j.hud.panel.add_child(mapa)
	j.ver("desvio_mapa", "", "")
	mapa.abrir(j)


func celular():
	if not _dia.celular():
		j.celular.abrir()


## Lo que vale todos los días (generador, linterna, tele, lo de Nico, el fondo…) y después el día.
func _comunes() -> Array:
	return [
		j.generador, j.linterna, j.tele, j.cosas_nico, j.fondo, j.tajamar, j.acecho, j.culpa, j.persecucion, j.finales
	]


func texto(id: String) -> String:
	if id == "tajamar_agua" and not j.tajamar.decide_celular():
		return ""
	for sistema in _comunes():
		var suyo: String = sistema.texto(id)
		if suyo != "":
			return suyo
	var del_dia: String = _dia.texto(id) if _dia else ""
	if del_dia != "" or not vida:
		return del_dia
	# La gente del pueblo: lo que el día no usa para otra cosa se puede charlar.
	if vida.calle.charlas.has(id) or (id == vida.rutinas.CACHO and vida.rutinas.temas.has(id)):
		return Copy.t("accion.hablar")
	return vida.prompt() if vida.atiende(id) else ""


func accion(id: String) -> bool:
	for sistema in _comunes():
		if sistema.accion(id):
			return true
	if _dia.accion(id):
		return true
	if vida and vida.atiende(id):
		return vida.accion()
	return vida != null and vida.barrio(id)


## Una línea con respuestas. Las tachadas se ven y no se pueden elegir: elegir una vuelve a preguntar.
func hablar(nodo: String, actor: String, linea: String, opciones: Array = [], tachadas: Array = []):
	habladas += 1
	_dicho = [nodo, actor, linea, opciones, tachadas]
	var nombre: String = nombre_de(actor)
	h.hablar("d/" + nodo, nombre, linea, opciones, "" if actor in ["nico", "voz", "telefono"] else actor)


## El nombre con que la caja de diálogo presenta a quien habla: la gente del pueblo que charla con Nico en
## algún día. Lo que no figura (una voz por teléfono, la tele) lo nombra su día.
func nombre_de(actor: String) -> String:
	match actor:
		"sergio":
			return Copy.t("personas.nombre.sergio")
		"vec_peaton":
			return Copy.t("fondo.irma.nombre")
		"vec_borracho":
			return Copy.t("cacho.nombre")
		"vec_tito":
			return Copy.t("tito.nombre")
		"vec_anibal":
			return Copy.t("martes.nombre.anibal")
		"don_oscar":
			return Copy.t("martes.nombre.oscar")
		"cliente":
			return Copy.t("personas.nombre.camionero")
	return Copy.t("personas.nombre.nico")


## La charla que nadie contesta se cierra sola a los CHARLA_TOPE segundos, sin elegir nada por Nico.
func _callar_charla(dt: float):
	if j.ui.modo != "dialogo" or not h.pendiente.begins_with("d/") or Tramos.rasgo(fase, "espera"):
		_charla_t = 0.0
		return
	_charla_t += dt
	if _charla_t < CHARLA_TOPE:
		return
	_charla_t = 0.0
	if h.quien != "":
		j.gente.hablando(h.quien, false)
	h.pendiente = ""
	h.quien = ""
	h.jugar()


func responder(nodo: String, i: int):
	if _dicho.size() == 5 and _dicho[0] == nodo and i in _dicho[4]:
		hablar(_dicho[0], _dicho[1], _dicho[2], _dicho[3], _dicho[4])
		return
	if _dia.responder(nodo, i):
		return
	# Lo que no es del día: la incidencia de cobro y las charlas con la gente del pueblo.
	if nodo in cobro.INCIDENCIAS:
		cobro.responder(self, nodo, i)
	elif nodo.begins_with("barrio_"):
		vida.responder_barrio(nodo, i)
	elif nodo.begins_with("rutina_"):
		vida.rutinas.responder(nodo, i)


func aviso(txt: String, segundos_aviso := 6.0):
	if Tramos.existe(fase) and Tramos.rasgo(fase, "caja") == "nadie":
		j.hud.aviso("")
		j.hud.aviso(txt, minf(segundos_aviso, 4.0), 2)
	else:
		j.hud.aviso(txt, segundos_aviso)


## El final que eligió quien juega: "entrega" o "huida". Borra la partida: no se retoma un final.
func terminar(cual: String):
	final = cual
	h.medir("final:" + cual)
	if not h.ensayo:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo()))
	h.etapa = "fin"
	j.ui.corte(j.hud.reloj.text, Copy.t("dia.cierre", {"dia": nombre_dia()}))
	cartel = 4.0


# --- El paso de un día al otro ---------------------------------------------


## Lo llama el último paso de cada día. Vencen las decisiones, se piensa el día y se abre el siguiente.
func cerrar_dia():
	if not activo or final != "" or _cierre != "":
		return
	conciencia.vencer(dia)
	j.direccion.fundir(1.0, 1.6)
	j.direccion.sonar(-60.0, 1.6)
	h.medir("cierre")
	dia_cerrado.emit(dia)
	var claves: Array = _dia.cierre()
	if dia + 1 >= DIAS.size():
		# El sábado no cierra: termina. Si un día llega acá sin final, la partida no queda colgada.
		terminar("entrega" if datos.get("sab_final", "") != "huida" else "huida")
		return
	if claves.is_empty():
		_abrir_dia(dia + 1)
		return
	var texto_cierre := PackedStringArray()
	for clave in claves:
		texto_cierre.append(Copy.t(clave))
	_cierre = "relato"
	j.ui.relato(fecha(), "\n\n".join(texto_cierre), nombre_dia())
	cartel = -1.0


func _abrir_dia(n: int):
	# Con la placa puesta se rearma el mundo: la medición lo cuenta como carga de día, no como tramo
	# (medicion/medir_rendimiento.gd lee esta marca del árbol).
	_cargando = true
	get_tree().set_meta(&"carga_dia", true)
	_dia.limpiar()
	j.tareas.reiniciar()
	j.objetos.reiniciar()
	j.mate.reiniciar()
	for id in _puertas:
		_puerta(id, _puertas[id])
	j.dejar_asiento()
	j.paseo.bici.bajar()
	j.paseo.bici.position = j.paseo.bici.ORIGEN
	j.corriente.volver()
	datos.erase("nokio_gasto")
	dia = n
	ubicar(n)
	# ir() guarda y, por la retoma, repone el mundo como dicen los datos.
	ir(Tramos.primero(n), true)
	dia_abierto.emit(n)
	placa(Copy.t("prologo.lugar"))


## Deja los objetos de trama como dicen los datos. Es lo único que usan el cierre de día, la retoma y
## el salto del panel: cada sistema dueño deriva su parte del mundo de «datos» y de nada más.
func reponer():
	for sistema in [j.corriente, j.linterna, j.generador, j.tele, j.cosas_nico, j.fondo, j.tajamar]:
		sistema.reponer(datos)
	for sistema in [j.acecho, j.culpa, j.sustos, j.persecucion, j.finales]:
		sistema.reponer(datos)


## La placa del día se va: desde acá rige el tope de entrada de tramo, no el de carga de día.
func _fin_de_carga():
	if _cargando:
		_cargando = false
		get_tree().set_meta(&"carga_dia", false)


## Nico en el punto de entrada del día.
func ubicar(n: int):
	var sitio: Array = BANQUINA if n == DIAS.size() - 1 else AUTO
	j.dejar_asiento()
	j.nico.position = sitio[0]
	j.nico.velocity = Vector3.ZERO
	var rumbo: Vector3 = sitio[1] - (sitio[0] + Vector3.UP * j.nico.altura)
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3.ZERO
	j.adentro = j.interior(j.nico.position)
	j.sonido.set_inside(j.adentro)


func _puerta(id: String, abierta: bool):
	if j.edificio.puertas[id].abierta != abierta:
		j.accion_puerta(id)


## Cómo quedó lo que cuenta la historia: lo mismo al guardar, al retomar y al saltar al mismo punto.
func volcado() -> Dictionary:
	var v := {"fase": fase, "paso": paso, "dia": dia, "datos": datos.duplicate(true), "nodos": {}}
	v.corriente = j.corriente.estado
	for n in get_tree().get_nodes_in_group("trama"):
		var fila := [n.visible if "visible" in n else true]
		if n is Node3D:
			fila.append(n.global_position.snappedf(.01))
			fila.append(n.global_rotation.snappedf(.01))
		v.nodos[str(j.get_path_to(n))] = fila
	return v


# --- Lo que antes cada sistema sacaba de HORAS y NOCHE por su cuenta ---------


## La fila de la tabla del tramo actual.
func tramo() -> Array:
	return Tramos.fila(fase)


func de_noche() -> bool:
	if not Tramos.existe(fase):
		return false
	return not Tramos.rasgo(fase, "luz") in ["tarde", "atardecer"]


## "15/11/06"
func fecha() -> String:
	return Tramos.FECHAS[clampi(dia, 0, Tramos.FECHAS.size() - 1)]


func nombre_dia() -> String:
	var nombres := [
		Copy.t("dia.martes"), Copy.t("dia.miercoles"), Copy.t("dia.jueves"), Copy.t("dia.viernes"), Copy.t("dia.sabado")
	]
	return nombres[clampi(dia, 0, nombres.size() - 1)]


## Minutos desde el martes a las 00:00.
func ahora() -> int:
	return Tramos.absoluto(dia, int(h.minutos) if h else 0)


func decision(id: String) -> String:
	return conciencia.decision(id)


func decidir(id: String, valor: String):
	if conciencia.decidir(id, valor):
		guardar()
