extends "res://pruebas/arnes_dias.gd"
## Miércoles 15 (dia_miercoles.gd), de punta a punta y por sus ramas.
## - La misión entera, en orden: doña Irma, la tranquerita, las huellas, el paredón, la huella vieja, el
##   tala caído, el claro, la figura, los pasos y las luces. Con Julián ya ubicado a treinta metros antes
##   de la aparición, la figura aparece igual. La figura y los pasos quedan anotados a más de 60 s y en
##   lugares distintos, y el perro sólo nota los pasos.
## - El perdido: pista a los 100 s, Chiquito lo guía a los 360 y a los 600 vuelve solo. La línea de doña
##   Irma no se pierde.
## - La clienta: el baño estaba con llave y no cambia nada del mundo (puertas, luces, canilla, trancas).
## - Las cuatro salidas de «tapar» (cerrar el baúl, dejar la pala, volver a tapar, no hacer nada) dejan su
##   valor y cambian el cierre; las cuatro de «sergio» dejan el suyo.
## - Dar el día por vivido paso a paso y saltarlo dejan la misma partida.
const Fondo = preload("res://fondo.gd")
const Dia = preload("res://dia_miercoles.gd")
const Rutinas = preload("res://rutinas.gd")
var dia


## El reloj del juego y Chiquito, que tiene el suyo.
func pasar(s: float):
	for n in ceili(s / PASO):
		j.tick(PASO)
		for k in 3:
			j.perro.simular(PASO / 3.0)


func mirar(punto: Vector3):
	var hacia: Vector3 = punto - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


## Lleva a Nico caminando de punto en punto, con el reloj corriendo.
func caminar(puntos: Array, rapidez := 2.0):
	for meta in puntos:
		for k in 4000:
			var falta: Vector3 = meta - j.nico.position
			falta.y = 0
			if falta.length() <= rapidez * PASO or d.final != "":
				break
			j.nico.position += falta.normalized() * rapidez * PASO
			j.nico.rotation.y = atan2(-falta.x, -falta.z)
			pasar(PASO)
		j.nico.position = Vector3(meta.x, j.nico.position.y, meta.z)
	j.nico.velocity = Vector3.ZERO


func fila_de(tramo: String, paso: String) -> int:
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == tramo and DiasDev.ESCENAS[i][1] == paso:
			return i
	ver(false, "no hay fila para %s / %s" % [tramo, paso])
	return 0


func ir_a(tramo: String, paso: String, perfil := "mixto"):
	saltar(fila_de(tramo, paso), perfil)
	dia = d._dia
	j.perro.set_physics_process(false)
	ver(d.fase == tramo and d.paso == paso, "salto a %s / %s" % [tramo, paso])


func aviso() -> String:
	return j.hud.texto.text


## Espera hasta que se cumpla algo, con el reloj corriendo. Devuelve si se cumplió.
func hasta(que: Callable, tope := 60.0) -> bool:
	var t := 0.0
	while t < tope and not que.call():
		pasar(PASO)
		t += PASO
	return que.call()


## Lo que ella no puede tocar: puertas, trancas, la llave, las teclas de luz, la canilla y la corriente.
func foto() -> String:
	var puertas := {}
	for id in j.edificio.puertas:
		var p: Dictionary = j.edificio.puertas[id]
		puertas[id] = [p.abierta, p.get("trabada", false), p.hoja.position.snappedf(.001)]
	var teclas := {}
	for id in j.utileria.luces:
		teclas[id] = j.utileria.luces[id].prendida
	var mision: Dictionary = j.utileria.estado_mision()
	mision.erase("llave")
	return var_to_str([puertas, teclas, j.utileria.canilla, j.corriente.estado, mision, j.edificio.chorro.visible])


func probar():
	await escena()
	await campana(j, false, true)
	aquietar(j, ["vidrio"])
	soltar_pantallas()
	await mision()
	await perdido()
	await clienta()
	await tapar()
	await sergio()
	await vivido()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("MIERCOLES | errores=", fallos)
	quit(1 if fallos else 0)


# --- 1. La misión, de punta a punta ---------------------------------------------


func mision():
	ir_a("mie_perro", "irma")
	ver(j.perro.tarea == "escarbar", "Chiquito ya está en el monte, escarbando")
	ver(hasta(func(): return j.ui.modo == "dialogo", 12.0), "doña Irma pide ayuda")
	ver(h.pendiente == "d/mie_irma" and j.ui.opciones.size() == 3, "con tres respuestas")
	resp(0)
	ver(h.pendiente == "d/mie_cubre", "Nico tarda: Sergio lo cubre")
	resp(0)
	ver(h.pendiente == "d/mie_monte", "«Vos lo conocés, ¿no?»")
	resp(0)
	ver(d.paso == "tranquera" and j.linterna.estado == "tiene", "sale con la linterna grande de Sergio")
	ver(j.objetos.mano == j.linterna.cuerpo, "en la mano")
	ver(d.datos.mie_irma == "solo", "queda lo que contestó")
	# La tranquerita: se sostiene.
	j.nico.position = Vector3(6.2, .02, 8.7)
	mirar(Vector3(6.0, .9, 10.0))
	j.fondo.sostener = true
	usar("fondo_tranquera")
	pasar(Fondo.TRANCA + .5)
	j.fondo.sostener = false
	ver(j.fondo.tranquera_abierta() and d.paso == "huellas", "abre la tranquerita: " + d.paso)
	# El tope de la tranquerita se saca al cuadro siguiente.
	await physics_frame
	await physics_frame
	ver(j.fondo.con_rastro(), "las patas de Chiquito, en el barro")
	# El claro no se pisa antes de ver el agua.
	ver(j.afueras.fuera_del_cerco(Vector3(-6, 0, 40)) > 0.0, "antes del agua, el claro queda cerrado")
	ver(j.afueras.fuera_del_cerco(Fondo.PAREDON) == 0.0, "el sendero y el paredón, no")
	caminar([Fondo.SENDERO[1], Fondo.SENDERO[2], Fondo.SENDERO[3] + Vector3(-1, 0, 1)], 3.0)
	ver(d.paso == "paredon", "pasa de largo la bifurcación: " + d.paso)
	caminar([Fondo.SENDERO[4], Fondo.SENDERO[5], Dia.ORILLA + Vector3(2.5, 0, 0)], 3.0)
	ver(aviso() == Copy.t("miercoles.nico_tajamar"), "en la orilla: «Tomó agua y se volvió.»")
	ver(d.datos.get("mie_paredon", false), "llegó al paredón")
	ver(j.celular.senal() == 0, "sin señal")
	ver(hasta(func(): return d.paso == "huella_vieja", 8.0), "de vuelta")
	ver(j.afueras.fuera_del_cerco(Vector3(-6, 0, 40)) == 0.0, "ahora sí se puede entrar al claro")
	caminar([Fondo.SENDERO[4], Fondo.SENDERO[3], Fondo.BIFURCACION + Vector3(-1.5, 0, -1)], 3.0)
	pasar(15.5)
	ver(aviso() == Copy.t("miercoles.nico_huella"), "parado en la bifurcación 15 s: " + aviso())
	caminar([Fondo.BIFURCACION + Vector3(.4, 0, 3.6)], 2.0)
	ver(d.paso == "tala", "entra por la huella vieja: " + d.paso)
	caminar([Fondo.TALA_CAIDO + Vector3(-.2, 0, -2.0)], 2.0)
	ver(aviso() == Copy.t("miercoles.nico_tala"), "sabe por dónde se pasa")
	pasar(20.5)
	ver("Agacharse" in aviso(), "a los 20 s frente al tronco se enseña a agacharse: " + aviso())
	j.nico.agache_fijo = true
	pasar(.6)
	caminar([Fondo.TALA_CAIDO, Fondo.TALA_CAIDO + Vector3(.2, 0, 1.6)], .95)
	j.nico.agache_fijo = false
	ver(d.paso == "claro", "pasa por abajo del tala: " + d.paso)
	pasar(2.0)
	ver(aviso() == Copy.t("miercoles.nico_chiquito"), "lo llama")
	ver(j.perro.tarea == "escarbar" and j.perro.oidas.has("alerta"), "ladra una vez y sigue escarbando")
	ver(j.fondo.tierra() == "escarbada", "la tierra, escarbada")
	# Julián ya está, a treinta metros, antes de que aparezca nada.
	var julian = j.gente._actores.hombre
	ver(julian.raiz.visible, "Julián ya está en el monte")
	var a_julian: float = julian.raiz.position.distance_to(Dia.FIGURA)
	ver(a_julian > 28.0 and a_julian < 33.0, "a treinta metros de donde va a estar la figura (%.1f)" % a_julian)
	caminar([Vector3(-5.6, 0, 42.6)], 2.0)
	j.linterna.prender(false)
	mirar(Dia.FIGURA + Vector3.UP * 1.3)
	var notado: float = j.perro._notar_t
	usar("mie_collar")
	ver(d.paso == "figura" and j.nico.agache_fijo, "lo agarra del collar: Nico se agacha")
	ver(j.nico.position.distance_to(Dia.AGARRE) < .3, "del lado de la cabeza del perro")
	ver(d.datos.get("mie_claro", false), "llegó al claro")
	pasar(Dia.FIGURA_DEMORA + .3)
	ver(j.culpa.activa() == "entre_arboles", "con Julián ya ubicado, la figura aparece igual")
	ver(d.datos.sustos.has("entre_arboles") and d.datos.sustos.entre_arboles[2] == "culpa", "anotada como culpa")
	var a_figura: float = Dia.HOYO.distance_to(Dia.FIGURA)
	ver(a_figura > 9.0 and a_figura < 13.0, "en la otra punta del claro, a diez metros del hoyo (%.1f)" % a_figura)
	ver(j.nico.position.distance_to(Dia.FIGURA) > j.culpa.CERCA, "y no tan cerca como para que se vaya")
	ver(dia._luz_figura.visible and dia._luz_figura.light_cull_mask == 1 << (j.culpa.CAPA - 1), "sólo ella se ve")
	ver(not dia._luz_figura.shadow_enabled, "sin sombra")
	pasar(2.0)
	ver(j.culpa.vista(), "Nico la tuvo en cuadro")
	ver(j.perro.tarea == "escarbar" and j.perro._notar_t <= notado, "Chiquito no la mira: sigue escarbando")
	ver(j.musica.vedada, "sin música: silencio")
	pasar(Dia.FIGURA_DURA)
	ver(d.paso == "pasos", "dura seis segundos: " + d.paso)
	ver(not j.nico.agache_fijo and j.perro.tarea == "collar", "y lo lleva del collar")
	mirar(Dia.HOYO + Vector3(3, 1, 3))
	pasar(1.0)
	ver(j.culpa.activa() == "", "cuando deja de mirarla, no está")
	# Chiquito no obedece: se suelta y vuelve al hoyo.
	caminar([Vector3(-6.4, 0, 39.0)], 2.0)
	ver(hasta(func(): return dia._e.get("escape", "") == "escarba", 20.0), "se suelta y vuelve a escarbar")
	ver(Fondo.ofrecido(dia._collar) != "", "hay que agarrarlo otra vez")
	caminar([Vector3(-5.6, 0, 42.6)], 2.0)
	usar("mie_collar")
	ver(j.nico.agache_fijo, "lo saca a la rastra")
	pasar(4.5)
	ver(j.perro.tarea == "collar" and not j.nico.agache_fijo, "y ahora sí viene")
	ver(not d.datos.sustos.has("pasos_atras"), "todavía no hubo pasos")
	# Hasta el tala. Chiquito se planta: oye antes que Nico.
	caminar([Vector3(-6.6, 0, 38.0), Fondo.TALA_CAIDO + Vector3(.1, 0, 1.4)], 1.6)
	ver(hasta(func(): return d.segundos - dia._figura_t >= Dia.PASOS_DESDE - 4.0, 80.0), "pasa casi un minuto")
	ver(not dia._e.has("secuencia"), "antes del minuto no hay pasos")
	ver(j.perro._notar_t > 0.0, "Chiquito está plantado, mirando para el sendero")
	j.nico.agache_fijo = true
	caminar([Fondo.TALA_CAIDO + Vector3(0, 0, .2)], .95)
	ver(hasta(func(): return dia._e.has("secuencia"), 20.0), "abajo del tronco, pasado el minuto")
	ver(j.sonido.campo.callado(), "silencio total")
	ver(hasta(func(): return d.datos.sustos.has("pasos_atras"), 6.0), "dos pasos atrás")
	ver(d.datos.sustos.pasos_atras[2] == "real", "anotados como reales")
	pasar(.6)
	ver(j.perro._notar_t > 3.0, "Chiquito se planta y gruñe hacia ahí")
	ver(j.perro._notado.distance_to(Dia.JULIAN_PASOS) < 2.0, "hacia donde está Julián")
	var separa: float = d.datos.mie_pasos_t - d.datos.mie_figura_t
	ver(separa >= 60.0 and separa <= 90.0, "entre 60 y 90 s después de la figura (%.1f)" % separa)
	var metros: float = d.datos.mie_figura_en.distance_to(d.datos.mie_pasos_en)
	ver(metros > 20.0, "y a más de veinte metros (%.1f)" % metros)
	ver(d.datos.sustos.entre_arboles[1] < d.datos.sustos.pasos_atras[1], "en minutos distintos del reloj")
	ver(julian.raiz.position.distance_to(Dia.JULIAN_PASOS) < 1.0, "Julián, en el sendero, a treinta metros")
	ver(not dia._luz_figura.visible, "la luz de la figura ya no está")
	pasar(.8)
	ver(Fondo.ofrecido(dia._quien) != "", "se puede preguntar quién anda")
	usar("mie_quien")
	ver(aviso() == Copy.t("miercoles.nico_quien"), "«¿Quién anda?»")
	ver(j.gente.en_camino("hombre"), "la silueta se mete detrás del tronco")
	ver(hasta(func(): return d.paso == "luces", 6.0), "y queda un solo objetivo")
	pasar(.3)
	ver(
		j.hud.objetivo.text == Copy.t("miercoles.objetivo_luces") and aviso() != j.hud.objetivo.text,
		"las luces se indican sólo en la esquina"
	)
	ver(
		is_equal_approx(j.musica.sonando().tension, 1.0),
		"la música entera, para correr: %s" % j.musica.sonando().tension
	)
	ver(j.perro.tarea == "junto", "Chiquito corre al lado")
	ver(not d.datos.get("mie_corrida", false), "todavía no pasó por el encuadre de Julián")
	caminar([Fondo.TALA_CAIDO + Vector3(-.3, 0, -1.6)], .95)
	j.nico.agache_fijo = false
	caminar(
		[
			Fondo.BIFURCACION,
			Fondo.SENDERO[1],
			Fondo.BOCA + Vector3(0, 0, .6),
			Vector3(6, 0, 8.4),
			Vector3(16.4, 0, 7.6),
			Vector3(16.4, 0, -9.5),
			Dia.LUCES + Vector3(4, 0, 0)
		],
		3.6
	)
	ver(d.datos.get("mie_corrida", false), "pasó con Chiquito por el encuadre de la foto")
	ver(d.fase == "mie_vuelta", "llega a las luces: " + d.fase + " / " + d.paso)
	ver(j.musica.sonando().tension == 0.0, "bajo la marquesina la música se va: %s" % j.musica.sonando().tension)
	ver(mezclas(d.datos.sustos).is_empty(), "las dos capas, nunca en el mismo minuto")
	# La vuelta.
	ver(j.gente._actores.sergio.raiz.visible and j.gente._actores[Rutinas.IRMA].raiz.visible, "esperan los dos")
	ver(not julian.raiz.visible and not j.fondo.con_rastro(), "en el monte no queda nada armado")
	caminar([Dia.IRMA_AFUERA + Vector3(2.5, 0, -1.5)], 2.0)
	ver(hasta(func(): return h.pendiente == "d/mie_vuelve", 4.0), "«¡Ahí está!»")
	resp(0)
	ver(h.pendiente == "d/mie_nunca", "«Si este nunca se mete ahí.»")
	resp(0)
	ver(hasta(func(): return h.pendiente == "d/mie_blanco", 4.0), "«Estás blanco, pibe.»")
	resp(0)
	ver(h.pendiente == "d/mie_blanco_resp" and d.datos.mie_vio == "alguien", "«Liebreros, serán.»")
	resp(0)
	ver(hasta(func(): return h.pendiente == "d/mie_se_va", 4.0), "Sergio se despide")
	ver(j.hud.reloj.text == "21:15", "a las 21:15: " + j.hud.reloj.text)
	resp(0)
	ver(j.gente.en_camino("sergio"), "y se va caminando")
	ver(hasta(func(): return d.fase == "mie_noche", 14.0), "queda solo")
	ver(not j.gente._actores.sergio.raiz.visible, "Sergio ya no está")
	ver(j.linterna.estado == "tiene" and j.linterna.pilas() == 0.0, "la linterna grande, sin pilas")
	ver(j.objetos.mano != j.linterna.cuerpo, "y en el mostrador")
	ver(j.edificio.puertas.bano.trabada and j.utileria.llave == "gancho", "el baño, con llave; la llave, en el gancho")
	var claves: Array = dia.cierre()
	ver("cierre.miercoles" in claves and "cierre.miercoles_pasos" in claves, "el cierre cuenta el claro y los pasos")
	# El auto de enfrente. Mientras Nico lo tiene encima o mira para ahí, no aparece.
	pasar(4.0)
	ver(j.acecho.estado == "", "con Nico al lado de la ruta, todavía no está")
	j.nico.position = Vector3(1.44, .02, -2.46)
	mirar(Vector3(1.4, 1.4, 3.0))
	pasar(.5)
	ver(j.acecho.estado == "banquina" and j.hud.reloj.text == "21:40", "21:40: el auto gris, enfrente")
	ver(d.indicador() == Copy.t("martes.obj.madre"), "frente al auto sigue de guardia, nadie está en la ventanilla")
	ver(d.datos.sustos.auto_enfrente[2] == "real", "anotado como real")
	j.nico.position = Vector3(10.0, .02, -4.9)
	mirar(j.acecho.auto().position + Vector3.UP)
	ver(hasta(func(): return j.acecho.mirado >= 20.0, 30.0), "lo tiene en cuadro veinte segundos")
	pasar(.3)
	ver(aviso() == Copy.t("miercoles.nico_auto"), "si lo mira 20 s: " + aviso())
	caminar([Vector3(-8, 0, -20)], 3.0)
	ver(j.acecho.estado == "se_va", "si cruza, arranca")
	ver(j.acecho.rastro("auto_enfrente"), "y quedan las huellas y la colilla")
	var colilla: Vector3 = j.acecho.lugar("auto_enfrente")
	ver(j.acecho._brasa_colilla.is_visible_in_tree(), "la brasa de la colilla, prendida")
	j.nico.position = colilla + Vector3(.2, .02, 3.6)
	mirar(colilla)
	pasar(.4)
	ver(aviso() != Copy.t("miercoles.nico_colilla"), "de lejos la colilla no se distingue")
	j.nico.position = colilla + Vector3(.2, .02, 2.0)
	mirar(colilla)
	pasar(.4)
	ver(aviso() == Copy.t("miercoles.nico_colilla"), "«Dejó una colilla.»: " + aviso())
	ver(hasta(func(): return d.paso == "clienta", 30.0), "una hora después")
	ver(j.acecho.estado == "", "el auto ya no está")
	ver(not j.acecho._brasa_colilla.visible, "y la brasa se apagó")


## Los pares de sustos de capas distintas en el mismo minuto del mismo día (la regla de prueba_sustos).
func mezclas(registro: Dictionary) -> Array:
	var pares := []
	var ids: Array = registro.keys()
	for i in ids.size():
		for k in range(i + 1, ids.size()):
			var a: Array = registro[ids[i]]
			var b: Array = registro[ids[k]]
			if a[2] != b[2] and not "mundo" in [a[2], b[2]] and a[0] == b[0] and a[1] == b[1]:
				pares.append([ids[i], ids[k]])
	return pares


# --- 2. El perdido ---------------------------------------------------------------


func perdido():
	ir_a("mie_perro", "tranquera")
	var pista_t := -1.0
	var t := 0.0
	while t < 106.0:
		pasar(PASO)
		t += PASO
		if pista_t < 0.0 and aviso() == Copy.t("miercoles.nico_tranquera"):
			pista_t = t
	ver(pista_t > 0.0 and pista_t <= 100.5, "pista antes de los 100 s (%.0f)" % pista_t)
	ver(aviso() == Copy.t("miercoles.nico_tranquera"), "a los 100 s nombra el lugar")
	pasar(Dia.GUIA - 106.0 - 2.0)
	ver(not dia._guia and d.paso == "tranquera", "antes de los seis minutos, nada")
	pasar(4.0)
	ver(dia._guia and j.perro.tarea == "rastro", "a los 360 s Chiquito aparece y lo guía")
	ver(j.perro.raiz.position.z > Fondo.BOCA.z, "del lado del monte")
	ver(j.afueras.fuera_del_cerco(Vector3(-6, 0, 40)) == 0.0, "y ya se puede entrar al claro")
	pasar(8.0)
	ver(j.perro._espera_nico, "lo espera")
	pasar(Dia.SOLO - Dia.GUIA - 12.0)
	ver(d.fase == "mie_perro", "antes de los diez minutos sigue la misión")
	pasar(6.0)
	ver(d.fase == "mie_vuelta" and d.datos.get("mie_solo", false), "a los 600 s vuelve solo: " + d.fase)
	ver(not j.perro.afuera, "Chiquito, en el playón")
	ver(not d.datos.get("mie_corrida", false), "sin correr no queda foto para el viernes")
	ver(not d.datos.get("sustos", {}).has("entre_arboles"), "se pierde la figura")
	ver(not d.datos.get("sustos", {}).has("pasos_atras"), "y se pierden los pasos")
	var oida := false
	t = 0.0
	while t < 50.0 and d.paso == "irma":
		pasar(PASO)
		t += PASO
	oida = aviso() == Copy.t("miercoles.irma_nunca")
	ver(oida and d.datos.get("mie_nunca", false), "la línea de doña Irma no se pierde: " + aviso())
	ver(hasta(func(): return d.fase == "mie_noche", 40.0), "y Sergio se va igual")
	var claves: Array = dia.cierre()
	ver("cierre.miercoles_perdido" in claves, "el cierre no cuenta lo que no vio: " + str(claves))
	ver(not "cierre.miercoles_pasos" in claves and not "cierre.miercoles" in claves, "ni el hoyo ni los pasos")


# --- 3. La clienta ---------------------------------------------------------------


func clienta():
	for opcion in [1, 0]:
		ir_a("mie_noche", "clienta")
		ver(j.edificio.puertas.bano.trabada, "el baño estaba con llave")
		ver(j.utileria.llave == "gancho", "y la llave, en el gancho")
		ver(not j.acecho.auto().visible, "el auto gris ya se fue")
		var antes := foto()
		var tareas := var_to_str(j.tareas.estado())
		ver(hasta(func(): return j.culpa.activa() == "clienta_bano", 8.0), "llega caminando desde lo oscuro")
		ver(d.indicador() != Copy.t("miercoles.pista.ventanilla"), "no anticipa a la clienta mientras camina")
		ver(j.hud.reloj.text == "22:40", "a las 22:40: " + j.hud.reloj.text)
		ver(d.datos.sustos.clienta_bano[2] == "culpa", "anotada como culpa")
		for cam in j.camaras_ajenas():
			ver(not cam.get_cull_mask_value(j.culpa.CAPA), "ninguna cámara ajena la dibuja")
		mirar(Dia.CLIENTA_VIENE[-1] + Vector3.UP * 1.4)
		ver(hasta(func(): return aviso() == Copy.t("miercoles.clienta_pide"), 45.0), "«Es un minuto.»")
		ver(d.indicador() == Copy.t("miercoles.pista.ventanilla"), "recién al llegar pide atenderla")
		ver(hasta(func(): return h.pendiente == "d/mie_clienta", 5.0), "Nico completa el pedido")
		ver(j.ui.opciones.size() == 2, "con dos respuestas que terminan igual")
		ver(not d.datos.get("mie_ventanilla", false), "oírla no alcanza para la foto")
		j.nico.position = Vector3(1.35, .02, -3.5)
		resp(opcion)
		ver(d.datos.get("mie_ventanilla", false), "Nico habló en la ventanilla")
		ver(j.utileria.llave == ("nico" if opcion == 0 else "gancho"), "la llave: " + j.utileria.llave)
		mirar(Dia.CLIENTA_VIENE[-1] + Vector3.UP * 1.4)
		pasar(2.0)
		ver(j.culpa.activa() == "", "cuando vuelve a mirar, ya dobló la esquina")
		ver(aviso() == Copy.t("miercoles.nico_llave"), "«No esperó la llave.»")
		ver(j.culpa.hay_pisadas(), "pisadas mojadas hasta el baño")
		if opcion == 1:
			ver(foto() == antes, "nada del mundo cambió")
		pasar(59.0)
		ver(aviso() == Copy.t("miercoles.nico_minuto"), "a los 60 s: «Le di un minuto.»")
		j.nico.position = Dia.PUERTA_BANO + Vector3(.2, .02, 1.0)
		mirar(Dia.PUERTA_BANO + Vector3.UP)
		pasar(.3)
		ver(aviso() == Copy.t("miercoles.nico_no_entro"), "frente a la puerta: «Está con llave. No pudo entrar.»")
		ver(not j.culpa.hay_pisadas(), "el piso, seco")
		ver(j.edificio.puertas.bano.trabada and not j.edificio.puertas.bano.abierta, "la puerta, con llave")
		if opcion == 1:
			ver(foto() == antes, "ni una luz, ni una canilla, ni una puerta")
			ver(var_to_str(j.tareas.estado()) == tareas, "ni la lista")
		ver(hasta(func(): return d.paso == "cerrar", 12.0), "sigue el cierre")
		pasar(1.2)
		ver(j.hud.reloj.text == "23:15" and j.tareas.en_cierre, "23:15: la lista de cierre")
		ver("cierre.miercoles_clienta" in dia.cierre(), "y queda en lo que piensa a la noche")
	# Si el baño quedó abierto de antes, Nico no puede decir que está con llave.
	ir_a("mie_noche", "clienta")
	j.utileria.trabar_bano(false)
	ver(hasta(func(): return h.pendiente == "d/mie_clienta", 60.0), "otra vez pide el baño")
	j.nico.position = Vector3(1.35, .02, -3.5)
	resp(1)
	mirar(Dia.CLIENTA_VIENE[-1] + Vector3.UP * 1.4)
	pasar(2.0)
	j.nico.position = Dia.PUERTA_BANO + Vector3(.2, .02, 1.0)
	mirar(Dia.PUERTA_BANO + Vector3.UP)
	pasar(.3)
	ver(aviso() == Copy.t("miercoles.nico_nada_trapear"), "sin llave, sólo ve el piso seco: " + aviso())
	var piensa: Array = dia.cierre()
	ver(
		"cierre.miercoles_clienta_abierto" in piensa and not "cierre.miercoles_clienta" in piensa,
		"y a la noche no dice que estaba con llave"
	)


# --- 4. El baúl: las cuatro salidas de «tapar» -------------------------------------


func al_baul():
	ir_a("mie_noche", "baul")
	ver(j.cosas_nico.baul_estado() == "entreabierto", "el baúl, entreabierto")
	ver(d.decision("tapar") == "", "sin decidir")
	ver(d.texto("baul") != "" and dia.pista() == Copy.t("miercoles.pista.irse"), "ningún objetivo lo señala")


func cerro(valor: String, clave: String):
	ver(hasta(func(): return j.ui.modo == "corte", 12.0), "el día cierra")
	ver(d.decision("tapar") == valor, "tapar = %s (%s)" % [valor, d.decision("tapar")])
	var claves: Array = dia.cierre()
	ver(clave in claves, "el cierre dice %s: %s" % [clave, str(claves)])
	var otras := ["cierre.miercoles_tapo", "cierre.miercoles_miro", "cierre.miercoles_no_miro"]
	for otra in otras + ["cierre.miercoles_vio_pala", "cierre.miercoles_pala_mano"]:
		ver(otra == clave or not otra in claves, "y no dice " + otra)


func tapar():
	# Cerrar el baúl: lo mira.
	al_baul()
	usar("baul")
	ver(j.cosas_nico.baul_estado() == "abierto", "lo abre")
	ver(d.texto("baul") == Copy.t("miercoles.prompt_cerrar_baul"), "se puede cerrar")
	ver(d.texto("pala") == Copy.t("miercoles.prompt_pala"), "o agarrar la pala")
	usar("baul")
	cerro("miro", "cierre.miercoles_miro")
	ver(d.datos.nico_baul == "cerrado", "cerrado")
	# Agarrar la pala y dejarla en la tranquerita: arrepentirse también es mirar.
	al_baul()
	usar("baul")
	j.objetos.agarrar(j.cosas_nico.pala_cuerpo)
	pasar(.3)
	ver(d.paso == "tapar" and aviso() == Copy.t("miercoles.nico_diez"), "«Taparlo mejor. Diez minutos.»")
	j.nico.position = Vector3(6.6, .02, 8.9)
	mirar(dia._dejar.global_position)
	pasar(.3)
	ver(Fondo.ofrecido(dia._dejar) == Copy.t("miercoles.prompt_dejar_pala"), "en la tranquerita se puede dejar")
	usar("mie_dejar_pala")
	ver(j.cosas_nico.pala() == "baul" and j.objetos.mano == null, "la pala vuelve al baúl")
	cerro("miro", "cierre.miercoles_miro")
	# Volver a tapar: tres paladas y, a la vuelta, el flash.
	al_baul()
	usar("baul")
	j.objetos.agarrar(j.cosas_nico.pala_cuerpo)
	pasar(.3)
	j.fondo.tranquera(true)
	j.nico.position = Fondo.TIERRA + Vector3(-.6, .02, -1.5)
	mirar(Fondo.TIERRA + Vector3.UP * .2)
	pasar(.4)
	for palada in Fondo.PALADAS:
		usar("fondo_tierra")
		pasar(.2)
	ver(j.fondo.tierra() == "tapada" and d.decision("tapar") == "volvio", "tapa: " + j.fondo.tierra())
	ver(not d.datos.get("mie_flash", false), "en el claro no aparece nadie")
	j.nico.position = Fondo.BOCA + Vector3(.2, .02, 1.6)
	pasar(.3)
	ver(d.datos.get("mie_flash", false) and aviso() == Copy.t("miercoles.nico_flash"), "al volver, el flash")
	ver(
		is_equal_approx(j.musica.sonando().tension, 1.0),
		"después del flash, la música entera: %s" % j.musica.sonando().tension
	)
	ver(d.datos.sustos.flash[2] == "real" and j.acecho.rastro("flash"), "real, con su rastro")
	j.nico.position = Vector3(10.03, .02, 2.05)
	mirar(j.cosas_nico._area_baul.global_position)
	usar("baul")
	ver(j.cosas_nico.pala() == "usada", "la pala vuelve con tierra fresca")
	cerro("volvio", "cierre.miercoles_tapo")
	# No hacer nada: subir al auto sin tocar el baúl.
	al_baul()
	for id in j.tareas.faltan_cierre():
		j.tareas._resolver_renglon(id)
	usar("auto_nico")
	cerro("no_miro", "cierre.miercoles_no_miro")
	ver(d.datos.nico_baul == "entreabierto", "el baúl queda entreabierto")
	# O esperar: a los 240 s el día cierra igual.
	al_baul()
	pasar(238.0)
	ver(j.ui.modo == "", "antes de los 240 s sigue ahí")
	pasar(3.0)
	cerro("no_miro", "cierre.miercoles_no_miro")
	# Mirar sin tocar: apuntarle al baúl entreabierto ya es ver la pala. No miró, pero no dice «No miré.».
	al_baul()
	j.blanco = j.cosas_nico._area_baul
	pasar(.3)
	ver(aviso() == Copy.t("miercoles.baul_pala"), "«La pala del galpón del abuelo.»")
	for id in j.tareas.faltan_cierre():
		j.tareas._resolver_renglon(id)
	usar("auto_nico")
	cerro("no_miro", "cierre.miercoles_vio_pala")
	# La tuvo en la mano y subió al auto con ella: tampoco.
	al_baul()
	usar("baul")
	j.objetos.agarrar(j.cosas_nico.pala_cuerpo)
	pasar(.3)
	ver(d.paso == "tapar", "con la pala, el paso de tapar")
	for id in j.tareas.faltan_cierre():
		j.tareas._resolver_renglon(id)
	usar("auto_nico")
	cerro("no_miro", "cierre.miercoles_pala_mano")


# --- 5. El mate: las cuatro salidas de «sergio» -------------------------------------


func sergio():
	var casos := [
		[0, "mujer", "miercoles.sergio_resp_mujer"],
		[1, "plata", "miercoles.sergio_resp_plata"],
		[2, "chiste", "miercoles.sergio_resp_chiste"],
		[-1, "nada", "miercoles.sergio_resp_nada"],
	]
	for caso in casos:
		ir_a("mie_turno", "mate")
		ver(hasta(func(): return h.pendiente == "d/mie_mate", 6.0), "«¿Y vos de qué te escapás, pibe?»")
		ver(j.hud.reloj.text == "18:45" and j.ui.opciones.size() == 3, "18:45, con tres respuestas")
		if caso[0] >= 0:
			resp(caso[0])
		else:
			pasar(11.0)
			ver(h.pendiente == "d/mie_mate", "espera doce segundos")
			pasar(1.5)
		ver(d.decision("sergio") == caso[1], "sergio = %s (%s)" % [caso[1], d.decision("sergio")])
		ver(h.pendiente == "d/mie_mate_resp" and j.ui.texto.text == Copy.t(caso[2]), "contesta lo suyo")
		ver((d.conciencia.enfrenta() == 1) == (caso[1] == "mujer"), "sólo «De una mujer.» enfrenta")
		resp(0)
		ver(hasta(func(): return d.fase == "mie_perro", 10.0), "y sigue con doña Irma")


# --- 6. Dar el día por vivido y saltarlo dejan la misma partida -----------------------


func vivido():
	for perfil in ["mixto", "evade", "enfrenta"]:
		ir_a("mie_turno", "sms", perfil)
		var decisiones: Dictionary = DiasDev.PERFILES[perfil]
		ver(await jugar_hasta(func(): return d.dia == 2, decisiones), "cierra el miércoles (%s)" % perfil)
		soltar_pantallas()
		var jugado := var_to_str(d.datos)
		saltar(DiasDev.fila("jue_turno"), perfil)
		var saltado := var_to_str(d.datos)
		ver(jugado == saltado, "misma partida jugando y saltando (%s)" % perfil)
		if jugado != saltado:
			print(jugado)
			print(saltado)
