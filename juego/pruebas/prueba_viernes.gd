extends "res://pruebas/arnes_dias.gd"
## El viernes 17 de punta a punta (dia_viernes.gd): Sergio que no lo mira, los tres mensajes con «Fui yo.»
## tachada, doña Irma con «Es ella» tachada según la noticia, el camionero, el sobre con sus copias (la
## de la pala sólo si tapó), las cubiertas con Julián en la Cámara 2, el volante, ella junto al surtidor (nunca
## con un testigo, en ninguna cámara, con el tubo anotado como hecho del mundo), el Nokio que sube solo, las
## tres salidas de «mensajes_cami» con el corte exacto en el SMS del 6/11, la casilla una sola vez y el
## cierre caminando.
const Lector = preload("res://lectura.gd")
const Culpa = preload("res://culpa.gd")
const Viernes = preload("res://dia_viernes.gd")
const Nokio = preload("res://celular.gd")
const TRES := "mama_viernes_tres"
var v
var c
var g


func punto(tramo: String, paso: String) -> int:
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == tramo and DiasDev.ESCENAS[i][1] == paso:
			return i
	ver(false, "no hay fila del panel para %s / %s" % [tramo, paso])
	return 0


func ir(tramo: String, paso: String, perfil := "mixto"):
	saltar(punto(tramo, paso), perfil)
	v = d._dia
	ver(d.fase == tramo and d.paso == paso, "salto a %s / %s" % [tramo, paso])


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


## Usa una zona como quien la mira y aprieta la tecla, sin bajar lo que se abra.
func tocar(id: String):
	var a := zona(id)
	ver(a != null and j.ui.modo == "" and j.lectura == "", "se puede usar «%s»" % id)
	if a == null:
		return
	j.blanco = a
	j.pista()
	j.usar(a)


func mirar(a: Vector3):
	var hacia: Vector3 = a - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


func aviso() -> String:
	return j.hud.texto.text


func hasta(cond: Callable, tope: float) -> bool:
	var t := 0.0
	while t < tope and not cond.call():
		correr(.5)
		t += .5
	return cond.call()


# --- 18:00 ------------------------------------------------------------------


func sergio(buscan: bool):
	ir("vie_turno", "sergio")
	if buscan:
		d.datos.jue_sergio = Viernes.JUE_BUSCAN
	var s = g._actores.sergio
	ver(j.tele.encendida() and j.tele.placa_puesta() == "viernes", "la tele está prendida con la placa del caso")
	ver(s.raiz.visible and s.mira == null, "Sergio está en la caja y no lo mira")
	ver(j.perro.tarea == "atado", "Chiquito amanece atado enfrente")
	correr(4)
	ver(j.tele.encendida(), "mientras Nico no entra, la tele sigue")
	DiasDev.mover(j, "Caja")
	correr(.6)
	ver(aviso() == Copy.t("viernes.tele_placa"), "la placa se llega a leer: " + aviso())
	ver(j.tele.encendida(), "dos segundos")
	correr(2.2)
	ver(not j.tele.encendida(), "Sergio la apaga")
	ver(aviso() == Copy.t("viernes.sergio_llega"), "«Llegaste.»: " + aviso())
	ver(is_equal_approx(s.rumbo, Viernes.RUMBO_SERGIO), "sin darse vuelta")
	correr(4)
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 2, "pregunta qué día llegó")
	ver(s.mira == null and is_equal_approx(s.rumbo, Viernes.RUMBO_SERGIO), "y pregunta sin mirarlo")
	resp(0 if buscan else 1)
	ver(d.datos.vie_sergio == ("viernes" if buscan else "por"), "queda lo que contestó")
	ver(j.ui.modo == "dialogo" and j.ui.opciones == [Copy.t("viernes.nico_calla")], "Nico no agrega nada")
	resp(0)
	if buscan:
		ver(j.ui.modo == "dialogo" and j.ui.texto.text == Copy.t("viernes.sergio_buscan"), "«¿Y la chica del verano?»")
		resp(0)
		correr(3.5)
		ver(aviso() != Copy.t("viernes.sergio_nada") and j.ui.modo == "", "cuatro segundos de silencio")
		correr(1)
		ver(aviso() == Copy.t("viernes.sergio_nada"), "«No, nada.»: " + aviso())
		correr(3.2)
	else:
		ver(j.ui.modo == "", "sin lo del jueves no pregunta por la chica")
		correr(2.7)
	ver(j.ui.modo == "dialogo" and j.ui.texto.text == Copy.t("viernes.sergio_padre"), "la línea del padre")
	ver(s.mira == null, "tampoco ahí lo mira")
	resp(0)
	correr(2.3)
	ver(d.paso == "sms", "siguen los mensajes: " + d.paso)
	for clave in ["viernes.sergio_llega", "viernes.sergio_dia", "viernes.sergio_padre", "viernes.sergio_se_va"]:
		ver(not "pibe" in Copy.t(clave), "hoy no le dice «pibe»: " + clave)


func mensajes_madre():
	var b = d.bandeja
	ver(d.paso == "sms" and j.celular.prendido(), "el teléfono está prendido")
	correr(5.5)
	for id in Viernes.SMS:
		ver(b.estado(id) == "nuevo", "entró " + id)
	ver(j.hud.reloj.text >= "18:20", "a las 18:20: " + j.hud.reloj.text)
	var r: Array = b.respuestas(TRES)
	ver(r.size() == 3 and r[2][0] == Copy.t("sms.mama_viernes_r_fui") and r[2][2], "«Fui yo.» está y está tachada")
	ver(not r[0][2] and not r[1][2], "las otras dos, no")
	ver(not b.responder(TRES, 2) and b.respondido(TRES) < 0, "y no se puede mandar")
	# Por el aparato: la fila se ve tachada y la tecla no la manda.
	c.presentar(TRES, "leer")
	tecla(KEY_E)
	ver(c.modo == "responder" and c.lineas.size() == 3 and c.lineas[2][2], "en el Nokio se ve tachada")
	c.seleccion = 2
	tecla(KEY_E)
	ver(c.modo == "responder" and b.respondido(TRES) < 0, "apretar sobre ella no manda nada")
	ver(v.madre() == "callo", "sin contestar, calló")
	c.seleccion = 0
	tecla(KEY_E)
	ver(b.respondido(TRES) == 0 and v.madre() == "mintio", "«No fui yo, ma.» sí sale")
	j.cerrar()
	correr(Viernes.MADRE_TARDA + 1.0)
	ver(b.estado("mama_viernes_no_fui") != "" and b.estado("mama_viernes_hijo") == "", "ella contesta a la mentira")
	ver(d.paso == "irma", "y viene doña Irma: " + d.paso)


func irma(perfil: String, elige: int):
	ir("vie_turno", "irma", perfil)
	var escucho: bool = d.decision("noticia") == "escucho"
	var a = g._actores[Viernes.IRMA]
	ver(a.raiz.visible and d.vida.rutinas.irma_ocupada, "doña Irma viene para el shop")
	ver(hasta(func(): return not g.en_camino(Viernes.IRMA), 40.0), "llega a la puerta")
	correr(1)
	ver(j.ui.modo == "", "de lejos no arranca la charla")
	j.nico.position = Viernes.PUERTA_IRMA + Vector3(.3, 0, 2.6)
	ver(hasta(func(): return j.ui.modo == "dialogo", 2.0), "habla cuando queda a la vista")
	ver(j.ui.modo == "dialogo" and j.ui.texto.text == Copy.t("viernes.irma_perro"), "cuenta lo del perro")
	resp(0)
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 3, "y lo de la chica del noticiero")
	ver(j.ui.opciones[0] == Copy.t("viernes.irma_op_es_ella"), "«Es ella» es la primera")
	ver(j.ui.tachadas == ([] if escucho else [0]), "tachada si no escuchó la noticia: " + str(j.ui.tachadas))
	if not escucho:
		j.ui.elegir_respuesta(0)
		ver(j.ui.modo == "dialogo" and not d.datos.has("vie_irma"), "tachada, no se elige")
		j.ui.aceptada.emit(0)
		ver(j.ui.modo == "dialogo" and not d.datos.has("vie_irma"), "ni por la fuerza: vuelve a preguntar")
	resp(elige)
	ver(
		d.datos.vie_irma == ["es_ella", "soga", "silencio"][elige], "queda lo que dijo: " + str(d.datos.get("vie_irma"))
	)
	if elige == 0:
		ver(j.ui.texto.text == Copy.t("viernes.irma_resp_es_ella"), "«¿Y vos sabés algo, Nico?»")
		resp(0)
		ver(j.ui.texto.text == Copy.t("viernes.irma_resp_es_ella_dos"), "«Yo rezo.»")
	resp(0)
	ver(j.ui.modo == "" and g.en_camino(Viernes.IRMA), "se vuelve caminando")
	ver(j.perro.tarea == "atado" and j.perro.estado != "ladrar", "Chiquito sigue atado y callado")
	ver(hasta(func(): return d.fase == "vie_sola", 34.0), "y el día sigue: " + d.fase)


## Quien no contesta la pregunta de la tele: la charla se cierra sola, sin elegir por Nico, y el paso sigue.
func irma_sin_contestar():
	ir("vie_turno", "irma", "evade")
	ver(hasta(func(): return not g.en_camino(Viernes.IRMA), 40.0), "sin contestar: llega a la puerta")
	# Vista oblicua desde adentro, con el cartel a la altura de los ojos.
	j.nico.position = Vector3(-.6, 0, -2.7)
	j.edificio.abrir_de_una("frente", false)
	ver(not d._dia._vista_irma(j.nico.cam.global_position, Viernes.PUERTA_IRMA), "el cartel tapa la primera posición")
	ver(hasta(func(): return j.ui.modo == "dialogo", 5.0), "Irma se corre del cartel")
	ver(d._dia._vista_irma(j.nico.cam.global_position, g.posicion(Viernes.IRMA)), "la vista quedó limpia")
	resp(0)
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 3, "sin contestar: pregunta lo de la tele")
	correr(d.CHARLA_TOPE + 1.0)
	ver(j.ui.modo == "" and not d.datos.has("vie_irma"), "sin contestar: la charla se cierra sin respuesta")
	ver(hasta(func(): return d.paso != "irma", Viernes.TOPES.irma[1] + 5.0), "sin contestar: el paso sigue")


# --- 20:15 ------------------------------------------------------------------


func sola():
	ver(d.fase == "vie_sola" and d.paso == "sergio_se_va", "Sergio se va")
	ver(j.sonido.campo.estado(j) == "tenso", "sin viento ni grillos")
	correr(1.2)
	ver(aviso() == Copy.t("viernes.sergio_se_va"), "«Hoy cerrás vos.»: " + aviso())
	ver(hasta(func(): return d.paso == "camionero", 42.0), "queda solo")
	ver(hasta(func(): return d.elenco.auto_actual != null, 8.0), "llega un camión")
	j.nico.position = Vector3(-14, .02, -8)
	ver(v.texto("surtidor2") == "", "mientras llega no hay nada que cargar")
	ver(hasta(func(): return d.elenco.estado == "espera", 70.0), "el camionero baja y espera")
	correr(.5)
	ver(aviso() != Copy.t("viernes.camionero_pide"), "de lejos no pide")
	ver(d.indicador() == Copy.t("martes.obj.atender"), "el objetivo es atenderlo: " + d.indicador())
	j.nico.position = g.posicion("cliente") + Vector3(-3, .02, 0)
	correr(.5)
	ver(aviso() == Copy.t("viernes.camionero_pide"), "pide: " + aviso())
	ver(d.texto("surtidor2") == Copy.t("viernes.prompt_cargar"), "el surtidor ofrece cargar")
	ver(d.texto("cliente") == d.texto("surtidor2"), "el cliente y el pico permiten cargar")
	tocar("cliente")
	tocar("surtidor2")
	correr(Viernes.CARGA + .5)
	ver(aviso() == Copy.t("viernes.camionero_paga"), "paga y se va: " + aviso())
	ver(hasta(func(): return d.fase == "vie_fotos", 70.0), "termina el último rato normal")
	ver(j.hud.reloj.text >= "21:40", "a las 21:40: " + j.hud.reloj.text)
	# En este recorrido nadie le contestó a la madre: a las 21:10 entra «Nicolas.».
	ver(v.madre() == "callo" and d.bandeja.estado("mama_viernes_silencio") == "nuevo", "«Nicolas.» si no contestó")
	# Al que contestó, no.
	ir("vie_sola", "camionero")
	ver(d.bandeja.responder(TRES, 1) and v.madre() == "hijo", "contesta «Vos me conoces, ma.»")
	v.resolver()
	ver(d.fase == "vie_fotos" and d.bandeja.estado("mama_viernes_silencio") == "", "y «Nicolas.» no llega")


# --- 21:40 ------------------------------------------------------------------


func sobre():
	ir("vie_fotos", "sobre", "evade")
	d.datos.jue_surtidor = true
	var a = j.acecho
	ver(a.rastro("sobre_fotos"), "el sobre está en la bandeja")
	var tapa := []
	for l in a._cosas.sobre_fotos.find_children("*", "Label3D", true, false):
		tapa.append(l.text)
	ver(tapa == [Copy.t("viernes.sobre_tapa")], "la tapa dice lo del laboratorio, no un nombre: " + str(tapa))
	ver(d.datos.sustos.sobre_fotos[2] == "real", "anotado como real")
	ver(d.texto("bandeja") == Copy.t("viernes.prompt_sobre"), "la bandeja ofrece levantarlo")
	ver(d.decision("tapar") == "volvio" and v.copias().size() == 5, "tapó: son cinco copias")
	ver(v.copias()[2][0] == "foto_3" and v.copias()[2][2] == Copy.t("viernes.foto_pala"), "la tercera, la de la pala")
	ver(not v._golpe2, "un solo golpe")
	correr(Viernes.TOPES.sobre[0] + 1.0)
	ver(v._golpe2 and d.paso == "sobre", "a los cien segundos, el segundo")
	# Se asoma, ve una y lo deja: el sobre sigue ahí y retoma por la segunda.
	tocar("bandeja")
	var visor = v.visor
	ver(visor.abierta and j.lectura == "copias" and visor.hojas.size() == 5, "se abre el visor de las copias")
	visor.pasar()
	ver(visor.dorso and visor.i == 0, "la tecla primero la da vuelta")
	visor.pasar()
	ver(visor.i == 1 and not visor.dorso, "y después pasa a la siguiente")
	j.cerrar()
	ver(not visor.abierta and a.rastro("sobre_fotos") and d.datos.vie_copias == 1, "dejarlo a medias no lo saca")
	ver(d.paso == "sobre", "y el paso espera")
	tocar("bandeja")
	ver(visor.i == 1, "retoma por la que faltaba")
	visor.pasar()
	ver(visor.dorso and visor.hojas[1][1] == Copy.t("viernes.reverso_ventanilla"), "«¿Con quién hablás?»")
	ver(visor.hojas[1][2] == Copy.t("viernes.foto_ventanilla"), "«Cuando pidió el baño.»")
	visor.acercar()
	ver(not visor.cerca, "por atrás no hay nada que acercar")
	visor.voltear()
	visor.acercar()
	ver(visor.cerca and not visor.dorso, "de frente sí se acerca")
	for n in 12:
		if visor.abierta:
			visor.pasar()
	ver(not visor.abierta and j.lectura == "", "con la última se guarda el sobre")
	ver(not a.rastro("sobre_fotos") and d.datos.acecho.sobre_fotos == 2, "en la bandeja ya no hay nada")
	ver(d.datos.vie_copias == 5 and d.texto("bandeja") == "", "las vio todas")
	ver(
		is_equal_approx(j.musica.sonando().tension, .5),
		"la música sube después de las fotos: %s" % j.musica.sonando().tension
	)
	correr(4.5)
	ver(d.paso == "cubiertas", "sigue la noche: " + d.paso)
	# Sin haber tapado, la de la pala no existe.
	ir("vie_fotos", "sobre", "mixto")
	d.datos.jue_surtidor = true
	ver(d.decision("tapar") != "volvio" and v.copias().size() == 4, "sin tapar son cuatro")
	for copia in v.copias():
		ver(copia[0] != "foto_3", "y ninguna es la de la pala")


func contenido_del_sobre():
	ir("vie_fotos", "sobre", "mixto")
	d.datos.jue_surtidor = true
	for corrida in [true, false]:
		for ventana in [true, false]:
			d.datos.mie_corrida = corrida
			d.datos.mie_ventanilla = ventana
			var ids: Array = v.copias().map(func(foto): return foto[0])
			ver(ids.has("foto_1") == corrida, "la corrida se fotografía sólo si pasó")
			ver(ids.has("foto_2") == ventana, "la ventanilla depende de la respuesta")
			ver(ids.slice(-2) == ["foto_4", "foto_5"], "las últimas dos conservan el orden")
			ver(ids.size() == 2 + int(corrida) + int(ventana), "cantidad según el miércoles")
			j.persecucion.d = d
			ver(j.persecucion._vale("a_solo") == ventana, "Julián recuerda sólo lo que vio")
	d.datos.jue_surtidor = false
	ver(v.copias().size() == 1 and v.copias()[0][0] == "foto_5", "si no pasó por la isla queda la casa")
	v._abrir_copias()
	j.cerrar()
	ver("cierre.viernes_casa" in v.cierre(), "ver una foto sin darla vuelta cuenta como abrir el sobre")
	v._abrir_copias()
	v.visor.pasar()
	v.visor.pasar()
	ver(not v.visor.abierta and d.datos.vie_copias == 1, "una sola foto también permite avanzar")


func cubiertas():
	ir("vie_fotos", "cubiertas")
	var hombre = g._actores[Viernes.JULIAN]
	ver(v.pista() == Copy.t("viernes.objetivo.turno"), "antes del siseo nadie nombra el monitor")
	ver(not j.cosas_nico.tajeado() and not hombre.raiz.visible, "todavía no pasó nada")
	correr(2)
	ver(hombre.raiz.visible and not j.cosas_nico.tajeado(), "llega antes del siseo, sin que nadie lo vea")
	ver(v.pista() == Copy.t("viernes.objetivo.turno"), "y la pantalla sigue sin nombrarlo")
	correr(8.5)
	ver(j.cosas_nico.tajeado(), "las cuatro cubiertas, tajeadas")
	ver(j.acecho.rastro("cubiertas") and d.datos.sustos.cubiertas[2] == "real", "dejan su rastro, real")
	ver(hombre.raiz.visible and hombre.raiz.position.distance_to(Viernes.JULIAN_AUTO) < .1, "Julián, junto al auto")
	ver(v.pista() == Copy.t("viernes.objetivo.cubiertas"), "ahora sí: el monitor")
	# La Cámara 2 lo tiene en cuadro y lo dibuja: es real.
	var lente: Camera3D = j.local.vistas_camara["CamaraCostado"].find_children("*", "Camera3D", false, false)[0]
	ver(lente.is_position_in_frustum(Viernes.JULIAN_AUTO + Vector3.UP * .6), "la Cámara 2 lo tiene en cuadro")
	var dibujadas := 0
	for m: GeometryInstance3D in hombre.raiz.find_children("*", "GeometryInstance3D", true, false):
		if m.layers & lente.cull_mask:
			dibujadas += 1
	ver(dibujadas > 8, "y dibuja sus mallas: %d" % dibujadas)
	ver(d.texto("monitor") != "", "el monitor se puede mirar")
	tocar("monitor")
	ver(j.lectura == "monitor" and d.datos.get("vie_vio_julian", false), "lo vio en la Cámara 2")
	ver(
		is_equal_approx(j.musica.sonando().tension, .75),
		"y la música sube otro escalón: %s" % j.musica.sonando().tension
	)
	ver(j.hud.titulo.text == Copy.t("viernes.monitor_costado"), "con su rótulo: " + j.hud.titulo.text)
	correr(2)
	ver(hombre.raiz.visible, "mientras mira, sigue ahí")
	j.cerrar()
	# Cuando Nico sale del salón, se va caminando; cuando llega al auto, no hay nadie.
	DiasDev.mover(j, "Depósito")
	correr(.4)
	ver(g.en_camino(Viernes.JULIAN), "se va caminando, no desaparece")
	ver(hasta(func(): return not hombre.raiz.visible, 12.0), "y ya no está")
	ver(v.pista() == Copy.t("viernes.objetivo.auto"), "queda ir a ver el auto")
	j.nico.position = Vector3(9.9, 0, 4.6)
	mirar(Vector3(-20, 1.5, 4.6))
	correr(.6)
	ver(aviso() != Copy.t("viernes.nico_cubiertas"), "de espaldas al auto no las ve")
	mirar(j.cosas_nico.AUTO + Vector3.UP * .5)
	correr(.6)
	ver(not j.adentro, "afuera, junto al auto")
	ver(not hombre.raiz.visible, "al salir no hay nadie")
	ver(aviso() == Copy.t("viernes.nico_cubiertas"), "«Las cuatro.»: " + aviso())
	correr(6.4)
	ver(d.paso == "volante", "sigue el volante: " + d.paso)


func volante():
	ver(j.acecho.rastro("volante") and d.datos.sustos.volante[2] == "real", "el volante deja su rastro, real")
	ver(j.local.volante_pegado() and d.datos.volante == "pegado" and zona("volante") != null, "pegado en la columna")
	ver(v.pista() == Copy.t("viernes.objetivo.volver"), "nadie lo nombra hasta que lo ve")
	DiasDev.mover(j, "Surtidor 2")
	correr(.5)
	ver(v.pista() == Copy.t("viernes.objetivo.volante"), "al pasar cerca, sí")
	ver(d.texto("volante") == Copy.t("mundo.volante.leer"), "primero se lee")
	tocar("volante")
	var visor = v.visor
	ver(visor.abierta and visor.como == "volante" and visor.cabeza == Copy.t("viernes.volante"), "se lee el papel")
	visor.acercar()
	ver(visor.en_limpio, "con el texto en limpio si hace falta")
	visor.dejar()
	ver(not visor.abierta and d.datos.get("vie_volante_leido", false), "leído")
	ver(j.local.volante_pegado() and d.datos.volante == "pegado", "dejarlo es dejarlo pegado")
	ver(d.texto("volante") == Copy.t("viernes.prompt_arrancar"), "ahora ofrece arrancarlo")
	ver(d.paso == "volante", "y el paso espera a que se aleje")


func surtidor():
	var culpa = j.culpa
	var pie: Vector3 = Viernes.CAMILA
	var cabeza := pie + Vector3.UP * 1.4
	DiasDev.mover(j, "Caja")
	correr(.5)
	ver(d.paso == "surtidor", "se alejó del papel: " + d.paso)
	ver(j.hud.reloj.text >= "22:45", "a las 22:45: " + j.hud.reloj.text)
	correr(4)
	ver(culpa.activa() == "", "a menos de un minuto del volante no aparece")
	v._volante_en = -1000.0
	# Con un testigo, no aparece.
	g.ubicar("cliente", pie + Vector3(7, 0, 0), 0.0)
	correr(2)
	ver(culpa.activa() == "", "con alguien en el playón no aparece")
	g.ocultar("cliente")
	var perro: String = j.perro.estado
	# De espaldas al playón: aparece cuando no mira para ahí.
	mirar(Vector3(-.2, 1.5, 9))
	correr(.6)
	ver(culpa.activa() == Viernes.CULPA, "sola sí: junto al surtidor")
	ver(d.datos.sustos[Viernes.CULPA][2] == "culpa", "anotada como culpa")
	ver(d.datos.sustos[Viernes.CULPA][1] != d.datos.sustos.volante[1], "y no en el minuto del volante")
	ver(g._actores[Culpa.ACTOR].variante == "empapada", "empapada")
	# Ninguna cámara ajena la dibuja: en el monitor el playón está vacío.
	var bit := 1 << (Culpa.CAPA - 1)
	for cam: Camera3D in j.camaras_ajenas():
		ver(not cam.get_cull_mask_value(Culpa.CAPA), "una cámara ajena la dibujaría: " + str(cam.get_path()))
	ver(j.local.camaras().size() == 2, "las dos del monitor están entre ellas")
	for m: GeometryInstance3D in g._actores[Culpa.ACTOR].raiz.find_children("*", "GeometryInstance3D", true, false):
		if m.layers != bit:
			ver(false, "una malla suya está en una capa del mundo")
			break
	# No se va cuando la mira. A los ocho segundos seguidos y cerca de la vidriera, dice su frase, una vez.
	mirar(cabeza)
	ver(j.inquietud.a_la_vista(cabeza, 90.0, .6), "desde la caja se la ve por la vidriera")
	correr(9.0)
	ver(aviso() != Copy.t("viernes.camila_puerta"), "desde la caja no se la oye")
	j.nico.position = Vector3(1.4, .02, -2.6)
	mirar(cabeza)
	ver(j.inquietud.a_la_vista(cabeza, 90.0, .6), "y desde la vidriera también se la ve")
	correr(7.4)
	ver(culpa.activa() == Viernes.CULPA and aviso() != Copy.t("viernes.camila_puerta"), "siete segundos: nada")
	correr(1.2)
	ver(aviso() == Copy.t("viernes.camila_puerta"), "a los ocho: «Dejá la puerta abierta.»")
	ver(d.datos.get("vie_camila_hablo", false), "queda dicho")
	mirar(pie + Vector3(-40, 0, 40))
	correr(3)
	ver(culpa.activa() == Viernes.CULPA, "deja de mirarla: sigue")
	ver(j.perro.estado == perro and j.perro.tarea == "atado", "Chiquito, atado, no ladra: " + j.perro.estado)
	ver(not d.datos.sustos.has("tubo_surtidor"), "el tubo todavía no parpadeó")
	# Se acerca: el tubo parpadea (lo pide el día por la corriente) y no hay nadie.
	mirar(cabeza)
	j.nico.position = pie + Vector3(-4.5, 0, 2)
	correr(.3)
	ver(culpa.activa() == "", "a menos de seis metros no hay nadie")
	ver(d.datos.sustos.has("tubo_surtidor"), "el tubo parpadeó")
	ver(d.datos.sustos.tubo_surtidor[2] == "mundo", "y quedó anotado como hecho del mundo")
	ver(d.datos.vie_camila == "cerca" and j.perro.estado == perro, "el perro ni se enteró")
	correr(7.4)
	ver(d.fase == "vie_mensajes" and d.paso == "lista", "las once: la lista de cierre")


# --- 23:00 ------------------------------------------------------------------


## Llega al Nokio que sube solo: la lista hecha, Nico sentado y el submenú de Cami abierto.
func al_nokio(perfil := "mixto"):
	ir("vie_mensajes", "lista", perfil)
	# Sin cuadros de dibujo, la charla de un salto anterior no termina de cerrarse sola.
	j.conversacion.activo = false
	var t = j.tareas
	ver(t.en_cierre and "mensajes" in t.faltan_cierre(), "la lista de cierre con el renglón de Nico")
	ver(t.cierre_extras[0][1] == Copy.t("viernes.lista_ultimo") and t.cierre_extras[0][2] == "nico", "«Los mensajes.»")
	ver(d.bandeja.cami_estado() == "cerrados" and not d.bandeja.cami_abre(), "hasta ahora, «Ahora no»")
	for id in t.CIERRE:
		ver(d.paso == "lista", "falta " + id)
		t.tachar(id)
	ver(d.paso == "nokio" and not c.abierto, "al tildar lo anterior, los mensajes")
	correr(3.6)
	ver(
		j.descanso.silla == "silla_caja",
		"Nico se sienta detrás de la caja: %s %s %s" % [j.conversacion.activo, j.nico.position, aviso()]
	)
	ver(c.abierto and j.lectura == "sms" and c.modo == "opciones", "el Nokio sube solo con el submenú abierto")
	ver(c.lineas.size() == 3 and c.lineas[0][0] == Copy.t("movi.cami_abrir") and c.seleccion == 0, "en «Abrir»")
	ver(d.decision("mensajes_cami") == "", "todavía no eligió nada")


func cerrado(valor: String, clave: String):
	ver(d.decision("mensajes_cami") == valor, "mensajes_cami = %s (%s)" % [valor, d.decision("mensajes_cami")])
	ver(d.paso == "cerrar" and not c.abierto and j.lectura == "", "el teléfono se guardó y falta irse")
	ver(j.tareas.cierre_listo(), "el renglón quedó tildado")
	ver(clave in v.cierre(), "el cierre lo dice: " + str(v.cierre()))


func abrir_y_leer():
	al_nokio()
	var b = d.bandeja
	var hoja = j.hud.lector
	tecla(KEY_E)
	ver(
		hoja.abierta and hoja.como == "hilo" and hoja._mensajes == 27,
		"la hoja con los 27 mensajes: %d" % hoja._mensajes
	)
	correr(.2)
	ver(d.paso == "hilo", "el paso es el hilo")
	# El corte exacto: la lectura cuenta al pasar el SMS del 6/11 a las 23:48, ni uno antes.
	var antes := false
	for n in 4000:
		if hoja.paso(b.hilo.corte):
			break
		antes = antes or hoja.paso("3/11 13:30")
		ver(d.decision("mensajes_cami") == "", "antes del 6/11 no cuenta")
		hoja._correr(6.0)
	ver(antes, "pasó por el del 3/11 sin que contara")
	ver(hoja.paso(b.hilo.corte) and not hoja.paso("6/11 23:55"), "justo en el del 6/11 a las 23:48")
	ver(d.decision("mensajes_cami") == "abrio" and b.cami_estado() == "abrio", "ahí cuenta: abrio")
	# Al final se ofrece la casilla.
	hoja._correr(99999.0)
	ver(hoja.pie_accion == Copy.t("hilo.casilla_prompt") and d.datos.cami_casilla == "ofrecida", "«Llamar *555»")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.como == "casilla" and d.datos.vie_casilla == true, "llama a la casilla")
	correr(.2)
	ver(d.paso == "casilla", "el paso es la casilla")
	for n in 3000:
		if not hoja.abierta:
			break
		hoja.avanzar(.1)
	ver(not hoja.abierta, "el mensaje de voz termina y el teléfono se guarda solo")
	ver(Copy.t("hilo.casilla").ends_with("abier"), "termina cortado a mitad de palabra")
	cerrado("abrio", "cierre.viernes_abrio")
	correr(1.8)
	ver(aviso() == "", "queda el silencio de la casilla: " + aviso())
	# La casilla se ofrece una sola vez.
	ver(b.cami_abre(), "lo que leyó se puede volver a leer")
	b.cami_abrir()
	hoja._correr(99999.0)
	ver(hoja.abierta and hoja.pie_accion == "", "pero «Llamar *555» ya no está")
	j.cerrar()


## Se asoma y sale antes del 6/11; después, «Atrás». Y el que llega al final y no llama.
func asomarse():
	al_nokio()
	var hoja = j.hud.lector
	tecla(KEY_E)
	hoja._correr(300.0)
	ver(hoja.abierta and not hoja.paso(d.bandeja.hilo.corte), "leyó el principio")
	tecla(KEY_LEFT)
	hoja.avanzar(Lector.SOSTEN + .1)
	correr(.2)
	ver(not hoja.abierta and c.abierto and c.modo == "opciones", "salir antes vuelve al submenú")
	ver(d.paso == "nokio" and d.decision("mensajes_cami") == "", "asomarse no es leer")
	tecla(KEY_LEFT)
	correr(.2)
	# Lo que vio no se niega: el cierre no dice «Sin abrir.».
	cerrado("cerrados", "cierre.viernes_empezados")
	ver(not "cierre.viernes_cerrados" in v.cierre(), "asomado, el cierre no dice «Sin abrir.»")
	ver(not d.bandeja.cami_abre(), "y la fila vuelve a contestar «Ahora no»")
	# Leyó todo y no llamó: la casilla no se ofrece otra vez.
	al_nokio()
	tecla(KEY_E)
	hoja._correr(99999.0)
	ver(hoja.pie_accion != "" and d.decision("mensajes_cami") == "abrio", "llegó al final")
	tecla(KEY_LEFT)
	hoja.avanzar(Lector.SOSTEN + .1)
	correr(.2)
	cerrado("abrio", "cierre.viernes_abrio")
	ver(d.datos.cami_casilla == "no" and d.datos.vie_casilla == false, "no llamó")
	d.bandeja.cami_abrir()
	hoja._correr(99999.0)
	ver(hoja.pie_accion == "", "y no se le vuelve a ofrecer")
	j.cerrar()


func lectura_parcial():
	for cantidad in [19, 26, 27]:
		al_nokio()
		var hoja = j.hud.lector
		tecla(KEY_E)
		correr(.2)
		for n in 4000:
			if hoja._pasadas.size() >= cantidad:
				break
			hoja._correr(6.0)
		ver(hoja._pasadas.size() == cantidad, "probando la salida en el SMS %d" % cantidad)
		tecla(KEY_LEFT)
		hoja.avanzar(Lector.SOSTEN + .1)
		correr(.2)
		var entero: bool = cantidad == 27
		cerrado("abrio", "cierre.viernes_abrio" if entero else "cierre.viernes_empezados")
		ver(("cierre.viernes_abrio" in v.cierre()) == entero, "sólo lo leyó todo con los 27 SMS")
		if not entero:
			d.bandeja.cami_abrir()
			hoja._correr(99999.0)
			ver("cierre.viernes_abrio" in v.cierre(), "puede terminarlo al releer")
			j.cerrar()


func borrar():
	al_nokio()
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "confirmar" and d.decision("mensajes_cami") == "", "«Borrar todos» pregunta antes")
	tecla(KEY_E)
	ver(d.decision("mensajes_cami") == "borro" and not d.bandeja.cami_visible(), "confirmar los borra")
	ver(c.abierto and c.aviso == Copy.t("movi.cami_borrados"), "el aparato lo dice")
	correr(3)
	cerrado("borro", "cierre.viernes_borro")


func sin_tocar():
	al_nokio()
	correr(Viernes.NOKIO_AVISA - 1.0)
	ver(c.abierto and not v._avisado, "un minuto sin tocarlo: sigue ahí")
	correr(2)
	ver(c.abierto and c.modo == "opciones" and c.seleccion == 0 and v._avisado, "al minuto vuelve a «Abrir»")
	correr(Viernes.NOKIO_CIERRA - Viernes.NOKIO_AVISA - 2.0)
	ver(c.abierto and d.decision("mensajes_cami") == "", "todavía espera")
	correr(2.2)
	cerrado("cerrados", "cierre.viernes_cerrados")


## El hilo y la casilla con cada letra de Ajustes: ningún renglón pasa del ancho de la hoja y se llega al
## final con los 27 mensajes pasados.
func letras():
	for letra in j.hud.ESCALAS:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		al_nokio()
		tecla(KEY_E)
		var hoja = j.hud.lector
		ver(hoja.abierta and is_equal_approx(hoja._escala, j.hud.ESCALAS[letra]), "la hoja con letra " + letra)
		var anchos := 0
		for item in hoja._items:
			if item.tipo != "msj":
				continue
			for linea in item.lineas:
				var ancho: float = Nokio.LETRA.get_string_size(linea, HORIZONTAL_ALIGNMENT_LEFT, -1, item.tam).x
				if ancho > hoja._ancho - item.sangria:
					anchos += 1
		ver(anchos == 0, "%s: %d renglones del hilo no entran en la hoja" % [letra, anchos])
		hoja._correr(99999.0)
		ver(
			hoja._pasadas.size() == 27 and hoja._en_fin,
			"%s: el hilo se lee entero (%d)" % [letra, hoja._pasadas.size()]
		)
		tecla(KEY_E)
		ver(hoja.como == "casilla", letra + ": la casilla")
		anchos = 0
		for item in hoja._items:
			for linea in item.lineas:
				if Nokio.LETRA.get_string_size(linea, HORIZONTAL_ALIGNMENT_LEFT, -1, item.tam).x > hoja._ancho:
					anchos += 1
		ver(anchos == 0, "%s: %d renglones de la casilla no entran" % [letra, anchos])
		j.cerrar()
	j.hud.reescalar(j, 1.0)


# --- 23:40 ------------------------------------------------------------------


func cierre():
	ver(d.paso == "cerrar" and v.pista() == Copy.t("viernes.objetivo.cerrar"), "la mochila, y a pie")
	ver(
		j.cosas_nico.tajeado() and j.cosas_nico.mochila_lugar() == "armario",
		"el auto no sirve y la mochila está guardada"
	)
	correr(1)
	j.dejar_asiento()
	# Sin la mochila no se va.
	j.nico.position = Vector3(0, 0, -17)
	correr(.5)
	ver(aviso() == Copy.t("viernes.nico_falta_mochila") and j.ui.modo == "", "sin la mochila no se va: " + aviso())
	DiasDev.mover(j, "Depósito")
	correr(.5)
	j.local.abrir_armario(2, true, false)
	ver(d.texto("mochila") == Copy.t("viernes.prompt_mochila"), "la mochila ofrece llevársela")
	tocar("mochila")
	await process_frame
	ver(j.cosas_nico.mochila_lugar() == "hombro", "mochila al hombro")
	ver(v.indicacion() == Copy.t("viernes.objetivo.a_pie"), "y Pendientes ya no la manda a buscar: " + v.indicacion())
	ver(aviso() != Copy.t("cosas.mochila.cerrada"), "sin «La dejo cerrada»: " + aviso())
	tocar("auto_nico")
	ver(aviso() == Copy.t("cosas.auto.tajeado") and d.dia == 3, "el auto no lo saca de acá")
	# Llegó acá por el salto: el sobre quedó en la bandeja, sin abrir, y el cierre no cuenta las fotos.
	var claves: Array = v.cierre()
	ver(claves[0] == "cierre.viernes_sin_sobre", "sin abrir el sobre, el cierre no habla de las fotos: " + claves[0])
	d.datos.vie_copias = 4
	claves = v.cierre()
	ver(claves[0] == "cierre.viernes" and claves[-1] == "cierre.viernes_fin", "el cierre abre y termina como el guion")
	ver("cierre.viernes_madre_callo" in claves, "a la madre no le contestó")
	j.hud.aviso("")
	j.nico.position = Vector3(0, 0, -17)
	correr(.5)
	ver(j.ui.modo == "corte", "al salir caminando del playón, funde")
	ver(d.datos.vie_madre == "callo", "y queda qué le contestó a la madre: " + str(d.datos.get("vie_madre")))
	d.seguir()
	ver(d.dia == 4 and d.fase == "sab_turno", "y es sábado: %d %s" % [d.dia, d.fase])
	ver(not j.local.volante_pegado(), "lo del viernes no queda a cargo de nadie")
	# La madre, en las otras dos.
	ir("vie_mensajes", "cerrar")
	ver(d.bandeja.responder(TRES, 1) and v.madre() == "hijo", "«Vos me conoces, ma.»")
	ver("cierre.viernes_madre_hijo" in v.cierre(), "queda en el cierre")
	ir("vie_mensajes", "cerrar", "evade")
	ver(d.bandeja.responder(TRES, 0) and "cierre.viernes_madre_mintio" in v.cierre(), "y la mentira")
	ver(d.decision("mensajes_cami") == "borro" and d.datos.cami_hilo == "borrado", "el salto deja los datos del perfil")
	ver(j.cosas_nico.tajeado() and j.acecho.rastro("volante") and j.local.volante_pegado(), "y el mundo del viernes")
	ver(v.notas().size() == 1 and v.notas()[0][1] == "viernes.libreta", "la hoja Personal, con lo de las gomas")


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	c = j.celular
	g = j.gente
	# El día corrido, del turno a las once, con sus variantes por salto.
	sergio(false)
	mensajes_madre()
	sergio(true)
	irma("evade", 1)
	irma("mixto", 0)
	irma_sin_contestar()
	irma("mixto", 0)
	sola()
	sobre()
	contenido_del_sobre()
	cubiertas()
	volante()
	surtidor()
	abrir_y_leer()
	asomarse()
	lectura_parcial()
	borrar()
	letras()
	sin_tocar()
	await cierre()
	# El volante arrancado.
	ir("vie_fotos", "volante")
	DiasDev.mover(j, "Surtidor 2")
	correr(.5)
	tocar("volante")
	v.visor.pasar()
	ver(d.datos.volante == "arrancado" and not j.acecho.rastro("volante"), "arrancarlo lo saca de la columna")
	ver(not j.local.volante_pegado() and zona("volante") == null, "y ya no está para leer")
	soltar_pantallas()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("VIERNES | errores=", fallos)
	quit(1 if fallos else 0)
