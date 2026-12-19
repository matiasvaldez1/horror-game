extends "res://pruebas/arnes.gd"
## La linterna grande (linterna.gd): Nico la recibe, la prende y la apaga con la tecla de tomar, gasta
## pilas, se le cargan, falla, la pierde en un agarre y queda sólo el Nokio; `reponer` la deja como dicen
## los datos. Y la regla del haz, `Linterna.alumbra()`: exacta contra una pared, contra una góndola de
## 1,25 m con Nico parado y agachado, y contra una cobertura de la capa 64. Los dos focos (el de Nico y el
## de Julián) están en el árbol, ocultos, desde la carga; el de Nico no proyecta sombra nunca.
## Sin ventana. Lo que cuesta prender y apagar con ventana lo mide medicion/medir_linterna.gd.
const Linterna = preload("res://linterna.gd")
const Gris = preload("res://pruebas/fondo_gris.gd")
var l
var o
var foco: SpotLight3D
var mano := Node3D.new()


func cuadros(n: int):
	for i in n:
		await physics_frame


func probar():
	await escena()
	await campana(j, false, true)
	l = j.linterna
	o = j.objetos
	Gris.armar(j)
	j.mundo.add_child(mano)
	foco = Linterna.colgar(mano)
	await cuadros(3)
	desde_la_carga()
	await en_la_mano()
	await pilas()
	await fallar()
	await perder()
	await reponer()
	haz_contra_pared()
	haz_contra_gondola()
	haz_contra_cobertura()
	sombra()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("LINTERNA | errores=", fallos)
	quit(1 if fallos else 0)


func desde_la_carga():
	ver(l.luz.is_inside_tree() and not l.luz.visible, "el foco de Nico está en el árbol, oculto")
	ver(not l.luz.shadow_enabled and l.luz.get_meta("sombra") == false, "el foco de Nico no proyecta sombra")
	ver(is_equal_approx(l.luz.spot_range, 14.0) and is_equal_approx(l.luz.spot_angle, 20.0), "14 m y 20°")
	var ajeno: SpotLight3D = j.persecucion.foco
	ver(ajeno.is_inside_tree() and not ajeno.visible, "el foco de Julián está en el árbol, oculto")
	ver(is_equal_approx(ajeno.spot_range, 11.0) and is_equal_approx(ajeno.spot_angle, 16.0), "11 m y 16°")
	var cono: MeshInstance3D = j.persecucion.cono
	ver(
		cono.is_inside_tree() and cono.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"el cono no da sombra"
	)
	var mat: ShaderMaterial = cono.material_override
	var modo: String = mat.shader.code.get_slice("render_mode", 1).get_slice(";", 0)
	ver("unshaded" in modo, "el cono es una malla sin luz")
	ver("blend_add" in modo and "depth_draw_never" in modo, "el cono suma: no tapa")
	ver("cull_front" in modo, "sólo la cara de atrás: de canto no se lee como un tubo")
	ver(ajeno.find_children("*", "Light3D", true, false).is_empty(), "el cono no trae otra luz")
	ver(
		ajeno.get_child_count() == 3 and ajeno.has_node("lente") and ajeno.has_node("halo"),
		"el foco de Julián suma tres mallas"
	)
	ver(l.estado == "" and not l.cuerpo.visible and l.cuerpo.collision_layer == 0, "antes de que se la den no está")
	ver(l.cuerpo.get_meta("trama", false) and l.cuerpo.has_meta("pose"), "es un objeto de trama, con su pose")
	ver(not l.luz_propia() and l.haz().is_empty(), "sin linterna y sin Nokio no hay luz propia")


## Dar, prender y apagar con la tecla de tomar, y lo que dice la ayuda.
func en_la_mano():
	l.prender(true)
	ver(not l.prendida(), "sin la linterna no se prende nada")
	l.dar()
	await cuadros(4)
	ver(l.estado == "tiene" and l.cuerpo.visible, "Sergio se la da")
	ver(o.mano == l.cuerpo, "con las manos libres queda en la mano")
	ver(d.datos.get("linterna") == "tiene", "queda anotada en los datos")
	ver(not j.manos.dos_manos(l.cuerpo), "se lleva con una mano")
	j.tick(DT)
	ver(is_equal_approx(o.distancia, l.EN_MANO), "va cerca, no como una escoba")
	j.blanco = null
	j.pista()
	ver(Copy.t("linterna.prender") in j.hud.prompt.text, "la ayuda ofrece prenderla: " + j.hud.prompt.text)
	tecla(KEY_R)
	ver(l.prendida() and l.luz.visible, "la tecla de tomar la prende")
	ver(l.luz_propia(), "prendida en la mano es una luz propia")
	var haz: Array = l.haz()
	ver(haz.size() == 4 and is_equal_approx(haz[2], 14.0) and is_equal_approx(haz[3], 20.0), "el haz de Nico")
	if haz.size() == 4:
		var frente: Vector3 = -j.nico.cam.global_basis.z
		ver(haz[1].dot(frente) > .9, "alumbra hacia donde mira (%.2f)" % haz[1].dot(frente))
	j.pista()
	ver(Copy.t("linterna.apagar") in j.hud.prompt.text, "la ayuda ofrece apagarla")
	tecla(KEY_R)
	ver(not l.prendida() and not l.luz.visible and not l.luz_propia(), "la misma tecla la apaga")
	# Prender y apagar no crea ni libera nada.
	var antes: int = j.mundo.find_children("*", "Light3D", true, false).size()
	for i in 6:
		l.prender(i % 2 == 0)
	ver(j.mundo.find_children("*", "Light3D", true, false).size() == antes, "prender y apagar no arma luces")
	# Dejada en el piso, prendida, sigue alumbrando; lejos de Nico ya no lo delata.
	l.prender(true)
	o.soltar(false)
	await cuadros(3)
	ver(l.luz.visible and l.luz_propia(), "tirada a sus pies sigue siendo su luz")
	var lugar: Vector3 = j.nico.position
	j.nico.position += Vector3(0, 0, -3.5)
	ver(l.luz.visible and not l.luz_propia(), "si la deja y se aleja, no lo delata")
	j.nico.position = lugar
	l.prender(false)


func pilas():
	l.reponer({"linterna": "tiene", "linterna_pilas": 1.0})
	l.prender(true)
	var antes: float = l.pilas()
	for i in 300:
		l.avanzar(DT)
	ver(l.pilas() < antes and l.pilas() > .98, "prendida gasta pilas de a poco (%.3f)" % l.pilas())
	l.prender(false)
	antes = l.pilas()
	for i in 300:
		l.avanzar(DT)
	ver(is_equal_approx(l.pilas(), antes), "apagada no gasta")
	# El miércoles se gastan en el monte: se queda sin luz sola.
	l.prender(true)
	for i in int(l.DURA * 1.05):
		l.avanzar(1.0)
	ver(l.pilas() <= 0.0 and not l.prendida() and not l.luz.visible, "sin pilas se apaga")
	l.prender(true)
	ver(not l.prendida(), "sin pilas no prende")
	o.agarrar(l.cuerpo)
	await cuadros(2)
	j.hud.aviso("")
	tecla(KEY_R)
	ver(not l.prendida() and j.hud.texto.text == Copy.t("linterna.sin_pilas"), "Nico dice por qué no prende")
	l.cargar()
	ver(is_equal_approx(l.pilas(), 1.0), "con pilas nuevas vuelve a cargar")
	ver(is_equal_approx(float(d.datos.get("linterna_pilas", 0.0)), 1.0), "las pilas quedan en los datos")
	tecla(KEY_R)
	ver(l.prendida() and l.luz.visible, "y prende")


func fallar():
	l.fallar(2.0)
	var apagada := 0
	for i in int(1.5 / DT):
		l.avanzar(DT)
		if not l.luz.visible:
			apagada += 1
	ver(apagada > int(1.0 / DT), "al fallar se queda sin luz (%d pasos)" % apagada)
	ver(l.prendida(), "sigue prendida: es una falla, no un apagado")
	for i in int(1.0 / DT):
		l.avanzar(DT)
	ver(l.luz.visible, "pasada la falla vuelve sola")
	await cuadros(1)


## El primer agarre del sábado: rueda y se apaga. Queda el Nokio.
func perder():
	ver(o.mano == l.cuerpo and l.prendida(), "la lleva prendida")
	l.perder()
	await cuadros(3)
	ver(l.estado == "perdida" and d.datos.get("linterna") == "perdida", "perdida, y anotado")
	ver(o.mano == null, "se le va de la mano")
	ver(not l.luz.visible and not l.prendida(), "se apaga")
	ver(l.cuerpo.collision_layer == 0, "no se vuelve a levantar")
	ver(l.cuerpo.visible and l.cuerpo.linear_velocity.length() > .1, "queda rodando")
	l.prender(true)
	ver(not l.prendida(), "perdida no prende")
	ver(not l.luz_propia(), "sin linterna y sin Nokio, a oscuras")
	# Con todo perdido menos el Nokio: su linterna y su pantalla son luz propia.
	# El aparato arranca apagado: apagado no da luz.
	d.datos.nokio_prendido = true
	d.datos.nokio_luz = true
	j.celular._process(DT)
	ver(j.celular.foco_prendido() and l.luz_propia(), "la linterna del Nokio es luz propia")
	ver(l.haz().size() == 4, "y tiene su haz")
	d.datos.nokio_luz = false
	j.celular._process(DT)
	ver(not l.luz_propia(), "apagada, no")
	j.celular.abrir()
	ver(l.luz_propia(), "la pantalla del Nokio abierta es luz propia")
	j.cerrar()
	ver(not l.luz_propia(), "cerrado, no")


func reponer():
	l.reponer({"linterna": "tiene", "linterna_pilas": .5})
	await cuadros(3)
	ver(l.estado == "tiene" and l.cuerpo.visible and not l.prendida(), "repuesta: la tiene, apagada")
	ver(is_equal_approx(l.pilas(), .5), "con las pilas que decían los datos")
	ver(l.cuerpo.collision_layer == o.CAPA and l.cuerpo.has_meta("pose"), "se puede agarrar de nuevo")
	var p: Vector3 = l.cuerpo.global_position
	ver(p.y > .9 and p.y < 1.4 and Vector2(p.x - l.CASA.x, p.z - l.CASA.z).length() < .1, "sobre el mostrador %s" % p)
	l.reponer({"linterna": "perdida"})
	ver(l.estado == "perdida" and not l.cuerpo.visible and l.cuerpo.collision_layer == 0, "perdida: no está a la vista")
	l.reponer({})
	ver(l.estado == "" and not l.cuerpo.visible and not l.luz.visible, "sin datos: todavía no se la dieron")


# --- La regla del haz -----------------------------------------------------------


func apuntar(desde: Vector3, hacia: Vector3):
	mano.look_at_from_position(desde, hacia)
	foco.show()


## Contra el paredón: lo que está delante se alumbra, lo de atrás no, y el borde del cono es exacto.
func haz_contra_pared():
	foco.hide()
	ver(not Linterna.alumbra(foco, Vector3(-48, 1, 52)), "apagado no alumbra")
	var desde := Vector3(-46, 1.1, 52)
	apuntar(desde, desde + Vector3(-1, 0, 0))
	ver(Linterna.alumbra(foco, Vector3(-51.9, 1.1, 52)), "alumbra lo que está delante de la pared")
	ver(not Linterna.alumbra(foco, Vector3(-53.6, 1.1, 52)), "no alumbra detrás de la pared")
	# El cono: a 5 m, el borde queda a 5·tan(16°) = 1,434 m del eje.
	ver(Linterna.alumbra(foco, desde + Vector3(-5, 0, 1.42)), "adentro del cono, a 1,42 m del eje")
	ver(not Linterna.alumbra(foco, desde + Vector3(-5, 0, 1.45)), "afuera del cono, a 1,45 m del eje")
	ver(Linterna.alumbra(foco, desde + Vector3(-5, 1.42, 0)), "el cono es redondo: arriba también")
	ver(
		(
			not Linterna.alumbra(foco, desde + Vector3(-5, -1.45, 0))
			and not Linterna.alumbra(foco, desde + Vector3(1, 0, 0))
		),
		"ni abajo de más ni atrás"
	)
	# El alcance: 11 m.
	apuntar(desde, desde + Vector3(0, 0, -1))
	ver(Linterna.alumbra(foco, desde + Vector3(0, 0, -10.95)), "a 10,95 m llega")
	ver(not Linterna.alumbra(foco, desde + Vector3(0, 0, -11.05)), "a 11,05 m no")
	ver(
		Linterna.en_haz(desde, Vector3(0, 0, -1), 14.0, 20.0, desde + Vector3(0, 0, -13.9), mano),
		"el haz dado a mano, a 13,9 m"
	)
	ver(not Linterna.en_haz(desde, Vector3(0, 0, -1), 14.0, 20.0, desde + Vector3(0, 0, -14.1), mano), "y a 14,1 no")


## La góndola de 1,25 m: desde el pasillo de al lado, con el foco a la altura de la mano, a Nico parado
## le ve la cabeza; agachado, nada. Es la misma medida que usa la persecución (cabeza y pecho reales).
func haz_contra_gondola():
	var p = j.persecucion
	var n = j.nico
	var z: float = -1.401
	var desde := Vector3(-2.8, 1.08, z - 1.02)
	n.position = Vector3(-2.8, .04, z + .9)
	n._bajar = 0.0
	apuntar(desde, p._cabeza())
	ver(Linterna.alumbra(foco, p._cabeza()), "parado detrás de la góndola, la cabeza se ve")
	apuntar(desde, p._pecho())
	ver(not Linterna.alumbra(foco, p._pecho()), "parado, el pecho queda tapado")
	n._bajar = .82
	apuntar(desde, p._cabeza())
	ver(p._cabeza().y < 1.0, "agachado la cabeza baja de la góndola (%.2f)" % p._cabeza().y)
	ver(not Linterna.alumbra(foco, p._cabeza()), "agachado detrás de la góndola no le ve la cabeza")
	apuntar(desde, p._pecho())
	ver(not Linterna.alumbra(foco, p._pecho()), "ni el pecho")
	# En el mismo pasillo no hay góndola que valga.
	apuntar(Vector3(-.9, 1.08, n.position.z), p._cabeza())
	ver(
		Linterna.alumbra(foco, p._cabeza()) or Linterna.alumbra(foco, p._pecho()),
		"por la punta del pasillo lo ve igual"
	)
	n._bajar = 0.0


## Una cobertura del fondo (capa 64): corta el haz aunque no frene a nadie.
func haz_contra_cobertura():
	var mata := Vector3(-5.4, .58, 22.6)
	var desde := Vector3(-5.4, .9, 19.0)
	var atras := Vector3(-5.4, .6, 24.6)
	apuntar(desde, atras)
	ver(not Linterna.alumbra(foco, atras), "detrás de la mata el haz no llega")
	ver(not Linterna.alumbra(foco, mata), "adentro de la mata tampoco")
	ver(Linterna.alumbra(foco, atras, 1), "sin mirar la capa 64 pasaría: la mata no es escenario")
	ver(Linterna.alumbra(foco, Vector3(-5.4, .7, 21.2)), "delante de la mata sí")
	# Nada de la capa 64 frena a Nico: no está en lo que él choca.
	ver(j.nico.collision_mask & Linterna.CAPA_TAPA == 0, "las tapas de vista no frenan a Nico")
	# El tronco grueso es sólido además: tapa y frena.
	var tronco := Vector3(-16.3, 1.0, 36.4)
	apuntar(tronco + Vector3(3, 0, 0), tronco + Vector3(-3, 0, 0))
	ver(not Linterna.alumbra(foco, tronco + Vector3(-1.2, 0, 0)), "detrás del tronco no alumbra")
	ver(not Linterna.alumbra(foco, tronco + Vector3(-1.2, 0, 0), 1), "y el tronco además es escenario")


## La sombra del foco de Julián se pide por lugar y la calidad decide (la meta la lee aplicar_calidad).
func sombra():
	ver(not foco.shadow_enabled and foco.get_meta("sombra") == false, "colgado, sin sombra hasta que se pida")
	Linterna.sombrear(foco, true, true)
	ver(foco.shadow_enabled and foco.get_meta("sombra") == true, "afuera proyecta")
	Linterna.sombrear(foco, true, false)
	ver(not foco.shadow_enabled and foco.get_meta("sombra") == true, "en Baja no, pero queda pedida")
	Linterna.sombrear(foco, false, true)
	ver(not foco.shadow_enabled and foco.get_meta("sombra") == false, "adentro del salón, sin sombra")
	# La calidad no le prende la sombra a la de Nico ni a una que no la pidió.
	j.aplicar_calidad(j.ajustes.CALIDADES["Alta"])
	ver(not l.luz.shadow_enabled and not foco.shadow_enabled, "en Alta la de Nico sigue sin sombra")
	Linterna.sombrear(foco, true, true)
	j.aplicar_calidad(j.ajustes.CALIDADES["Baja"])
	ver(not foco.shadow_enabled, "en Baja la de Julián no proyecta")
	j.aplicar_calidad(j.ajustes.CALIDADES["Alta"])
	ver(foco.shadow_enabled, "y vuelve en Alta")
	Linterna.sombrear(foco, false, true)
