extends "res://pruebas/prueba_desvio.gd"
## 12:00 y 14:30. Mariana de día y la búsqueda de Chiquito: el recorrido de quien sigue las pistas, el de
## quien lo encuentra y no sabe cortar la tanza, y el de quien no sale nunca de la estación.
const ESTACION := Vector3(.3, .02, -.47)


## Los cuadros que no mueve `tiempo`: el perro, las manos y la tanza.
func correr(s: float):
	for n in ceili(s / DT):
		j.perro.simular(DT)
		j.manos._process(DT)
		d.siesta._process(DT)
		h.avanzar(DT)


func ir_a(pos: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = pos
	n.velocity = Vector3.ZERO
	var dir: Vector3 = hacia - (pos + Vector3.UP * 1.5)
	n.rotation.y = atan2(-dir.x, -dir.z)
	n.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	await physics_frame
	await process_frame


func preguntar(id: String, tema: String):
	ver(d.texto(id) == Copy.t("chiquito.accion_preguntar"), "se le puede preguntar a " + id)
	ver(d.accion(id), "pregunta a " + id)
	ver(j.ui.modo == "dialogo", "responde " + id)
	resp()
	ver(d.siesta.pistas().has(tema) and j.ui.modo == "", "pista de " + id)
	ver(d.texto(id) != Copy.t("chiquito.accion_preguntar"), id + " no repite")


func mariana_de_dia():
	var s = d.siesta
	d.ir("regreso", "libro", true)
	ver(s._mariana_puesta and s._rueda.visible, "Mariana frente a la gomería")
	ver(j.gente.posicion("mariana").distance_to(s.MARIANA) < .5, "lugar de Mariana")
	ver(d.texto("mariana") == Copy.t("accion.hablar"), "se le puede hablar")
	ver(d.accion("mariana"), "habla con Mariana")
	ver(j.ui.texto.text == Copy.t("mariana_dia.saluda"), "saluda")
	resp(0)
	ver(j.ui.texto.text == Copy.t("mariana_dia.se_presenta"), "se presenta")
	resp(1)
	ver(j.ui.texto.text == Copy.t("mariana_dia.delfin"), "el delfín")
	ver(d.datos.get("mariana_dia", false), "la conoció")
	ver(d.datos.get("charlas_propias", {}).has("mariana_dia.nota"), "anotada en Conversaciones")
	resp()
	ver(j.ui.modo == "" and not s._mariana_puesta and not s._rueda.visible, "Mariana se fue")
	ver(d.paso == "libro", "la charla no toca el objetivo")
	ver(d.leer().datos.get("mariana_dia", false), "guardado")


# Sigue las pistas, lo encuentra enganchado y corta la tanza con el facón.
func rescate():
	var s = d.siesta
	var p = j.perro
	d.ir("siesta", "chiquito")
	ver(j.ui.modo == "corte" and j.hud.reloj.text == "14:30", "placa de la siesta")
	d.seguir()
	ver(j.ui.modo == "", "control de Nico")
	ver(s.estado == "buscando" and not p.visible_en_historia, "Chiquito no está en el playón")
	ver(p.pelota.global_position.distance_to(s.PELOTA) < .6, "la pelota quedó en el atajo")
	ver(d.datos.get("facon_tiene", false), "el facón en el cinto")
	ver(d.meta().contains(Copy.t("chiquito.objetivo_buscar")), "objetivo: " + d.meta())
	ver(d.texto("sergio") == Copy.t("accion.hablar"), "Sergio tiene algo que decir")
	usar("sergio")
	ver(j.ui.texto.text == Copy.t("chiquito.sergio_pide"), "Sergio lo pide")
	resp(1)
	resp()
	ver(j.ui.modo == "" and d.fase == "siesta", "sigue la búsqueda")
	# La pelota en el atajo.
	await ir_a(s.PELOTA + Vector3(-2, 0, 0), s.PELOTA)
	correr(.2)
	ver(s.pistas().has("pelota"), "vio la pelota")
	# Lo que dicen en el pueblo: dos se contradicen.
	preguntar("vec_corral", "chata")
	preguntar("vec_pibe", "fondo")
	preguntar("vec_banco", "abuelo")
	preguntar("vec_kiosquera", "ladridos")
	ver(d.meta().contains(Copy.t("chiquito.objetivo_seguir_rastro")), "objetivo con rastro: " + d.meta())
	d.ronda()
	var hoja: String = j.hud.parrafo.text
	ver(Copy.t("chiquito.nota_chata") in hoja and Copy.t("chiquito.libreta_pelota") in hoja, "pendientes")
	j.cerrar()
	ver(d.datos.get("charlas_propias", {}).has("chiquito.nota_abuelo"), "conversaciones")
	# Ladridos desde la calle del club; más cerca, se calla.
	await ir_a(s.ENGANCHE + Vector3(-20, 0, -60), s.ENGANCHE)
	s._ladrar = 0.0
	correr(.2)
	ver(s.pistas().has("ladridos_oidos") and not d.datos.has("chiquito_visto"), "ladridos lejos")
	await ir_a(s.ENGANCHE + Vector3(-6, 0, -22), s.ENGANCHE)
	correr(.2)
	ver(s.pistas().has("silencio"), "se calló de golpe")
	ver(d.datos.get("chiquito_visto", "") == "enganchado" and s.estado == "buscando", "todavía no lo vio")
	ver(p.visible_en_historia and p.afuera, "Chiquito en el alambrado")
	ver(p.raiz.position.distance_to(s.ENGANCHE) < .3, "lugar del enganche")
	await ir_a(s.ENGANCHE + Vector3(-1.2, 0, -2.4), s.ENGANCHE + Vector3.UP * .4)
	correr(.2)
	ver(s.estado == "visto" and s._tanza.visible, "lo encontró")
	ver(d.meta().contains(Copy.t("chiquito.objetivo_cortar")), "objetivo cortar: " + d.meta())
	ver(d.leer().datos.get("chiquito_visto", "") == "enganchado", "guardado al encontrarlo")
	# El facón corta desde el perro o desde el poste.
	ver(j.facon.rotulo(p.area) == Copy.t("chiquito.accion_cortar"), "el facón ofrece cortar")
	ver(s._soga.collision_layer == 2 and j.facon.rotulo(s._soga) != "", "también desde el poste")
	j.blanco = p.area
	j.pista()
	j.usar(p.area)
	ver(j.manos.ocupado(), "saca el facón")
	correr(2.0)
	ver(d.datos.get("chiquito", "") == "solto" and d.paso == "traer", "suelto")
	ver(d.datos.get("chiquito_cantera", false) and d.datos.get("facon_usado", false), "pista de la cantera")
	ver(not p.area.has_meta("facon") and s._soga.collision_layer == 0, "ya no se corta")
	ver(d.meta().contains(Copy.t("chiquito.objetivo_volver")), "objetivo volver: " + d.meta())
	# Sale disparando y, fuera de la vista, ya está en la estación.
	await ir_a(s.ENGANCHE + Vector3(0, 0, -2), s.ENGANCHE + Vector3(0, 0, 30))
	correr(8.0)
	ver(s.estado == "suelto" and not p.afuera and not s._tanza.visible, "volvió por su cuenta: " + s.estado)
	ver(d.fase == "siesta", "el turno espera a Nico")
	await ir_a(ESTACION, ESTACION + Vector3(0, 1.4, 2))
	correr(.2)
	ver(d.fase == "turno" and d.paso == "limpiar", "empieza el turno")
	d.seguir()
	ver(p.visible_en_historia and p.raiz.position.distance_to(p.CUCHA) < 12.0, "Chiquito en el playón")
	ver(j.facon.disponible(), "el facón quedó en el cinto")
	# 03:25: si Beto lo agarra, Chiquito le ladra a las piernas, una sola vez.
	ver(s.epilogo()[0][1] == Copy.t("epilogo.chiquito_en_la_cucha"), "epílogo del rescate")
	j.facon.agarrado = true
	s.defensa()
	s.defensa()
	j.facon.agarrado = false
	ver(d.datos.get("chiquito_defendio", false), "Chiquito en el agarre")
	ver(s.epilogo()[0][1] == Copy.t("epilogo.chiquito_defendio"), "epílogo de la defensa")


# Tarda, lo encuentra escondido y no sabe que tiene el facón: la tanza cede sola.
func sin_facon():
	var s = d.siesta
	var p = j.perro
	d.datos.erase("chiquito")
	d.datos.erase("chiquito_visto")
	d.datos.erase("chiquito_defendio")
	d.datos.erase("chiquito_pistas")
	d.ir("siesta", "chiquito")
	d.seguir()
	ver(s.estado == "buscando" and not p.visible_en_historia, "otra vez perdido")
	d.tiempo_paso = s.PISTA - .1
	correr(.2)
	ver(d.meta().contains(Copy.t("chiquito.objetivo_fondo")), "pista precisa a los seis minutos: " + d.meta())
	await ir_a(s.ESCONDITE + Vector3(-2.5, 0, -2.5), s.ESCONDITE + Vector3.UP * .3)
	correr(.3)
	ver(d.datos.get("chiquito_visto", "") == "escondido" and s.estado == "visto", "escondido abajo del acoplado")
	ver(s._soga.collision_layer == 0, "escondido no hay tanza en el poste")
	# Aprieta [E] sobre el perro arriba de la bici y a mano limpia: no pasa de un aviso.
	ver(d.accion("perro") and s.estado == "visto", "a mano no sale")
	# Guardar y retomar con Chiquito a la vista.
	d.guardar()
	ver(d.leer().fase == "siesta" and d.leer().datos.get("chiquito_visto", "") == "escondido", "guardado")
	s._visto_t = s.CEDE - .1
	correr(.3)
	ver(d.datos.get("chiquito", "") == "solto" and d.paso == "traer", "la tanza cede sola")
	await ir_a(ESTACION, ESTACION + Vector3(0, 1.4, 2))
	correr(.3)
	ver(d.fase == "turno" and not p.afuera, "turno con Chiquito de vuelta")
	d.seguir()


# El jugador despistado: no sale de la estación y prueba todo lo que tiene a mano.
func despistado():
	var s = d.siesta
	var p = j.perro
	for clave in ["chiquito", "chiquito_visto", "chiquito_pistas", "chiquito_sergio", "chiquito_cantera"]:
		d.datos.erase(clave)
	d.ir("siesta", "chiquito")
	d.seguir()
	await ir_a(ESTACION, ESTACION + Vector3(0, 1.4, 2))
	var objetivos := {}
	var probados := 0
	for minuto in 10:
		# Toca lo que encuentra: nada de eso abre un diálogo sin salida ni cambia de hora.
		for a in get_nodes_in_group("interactivos"):
			if not a.is_inside_tree() or a.collision_layer == 0 or j.ui.modo != "" or j.lectura != "":
				continue
			if a.global_position.distance_to(j.nico.position) > 9.0:
				continue
			j.blanco = a
			j.pista()
			j.usar(a)
			probados += 1
			for k in 8:
				if j.ui.modo == "dialogo" and not j.ui.opciones.is_empty():
					j.ui.aceptada.emit(0)
			if j.lectura != "":
				j.cerrar()
			if j.ui.modo != "":
				j.cerrar()
			j.dejar_asiento()
		ver(j.ui.modo == "" and j.lectura == "", "minuto %d sin quedar trabado: %s" % [minuto, j.ui.modo])
		ver(d.fase == "siesta", "minuto %d sigue la siesta" % minuto)
		objetivos[d.meta()] = true
		ver(d.meta() != "", "siempre hay objetivo")
		j.nico.position = ESTACION
		d.tiempo_paso = 60.0 * (minuto + 1) - .1
		correr(.3)
		if d.fase != "siesta":
			break
	ver(probados > 5, "probó cosas: %d" % probados)
	ver(objetivos.size() >= 3, "el objetivo se fue precisando: %d" % objetivos.size())
	ver(d.fase == "turno" and d.paso == "limpiar", "a los diez minutos empieza el turno igual")
	ver(d.datos.get("chiquito", "") == "solo" and s.epilogo().is_empty(), "volvió solo, sin epílogo")
	ver(p.visible_en_historia and not p.afuera, "Chiquito en la estación")
	ver(d.datos.get("facon_tiene", false), "el facón igual queda en el cinto")
	d.seguir()
	# A la noche no lo defiende: no lo rescató.
	j.facon.agarrado = true
	s.defensa()
	j.facon.agarrado = false
	ver(not d.datos.get("chiquito_defendio", false), "sin rescate no hay defensa")


func probar():
	await escena()
	empezar(false)
	mariana_de_dia()
	await rescate()
	await sin_facon()
	await despistado()
	# Mariana a la noche: la saluda por el nombre.
	d.ir("clio", "cliente", true)
	ver(not d.siesta._mariana_puesta, "de noche no está en la gomería")
	await j.apagar_audio_de_prueba()
	print("SIESTA | fallos ", fallos)
	quit(int(fallos > 0))
