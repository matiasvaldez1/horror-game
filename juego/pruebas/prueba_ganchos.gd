extends "res://pruebas/arnes_dias.gd"
## Los ganchos que el corte deja sembrados para los paquetes de «Ahora no» (CINCO-DIAS-TECNICO.md §5.2):
## cada uno existe y ya lo llama quien corresponde. La corriente con sus registros y el grupo «red», el
## parpadeo de la lista por la corriente, el alumbrado y el cerco de las afueras, las cámaras de Nico y
## las ajenas (creadas también sin ventana), el relleno de cara sin pisar las capas de las habitaciones,
## el impacto de los objetos y la meta «trama», la respiración contenida, el auto de Nico, los nombres
## públicos, la planta de la casa y los sistemas mínimos montados, en el reloj y atendidos por el director.
const Autos = preload("res://desvio_auto.gd")
const Pantallas = preload("res://pantallas.gd")
const MINIMOS := [
	"corriente",
	"linterna",
	"tele",
	"fondo",
	"tajamar",
	"cosas_nico",
	"generador",
	"culpa",
	"acecho",
	"sustos",
	"persecucion",
	"finales"
]
## Cuántos se anotan en la corriente por lugar, como mínimo, y quiénes.
const REGISTROS := {
	"shop": 3,  # los tubos (edificio), el zumbido (audio) y el neón (luces)
	"deposito": 1,  # la tecla (utileria)
	"bano": 2,  # la tecla (utileria) y el aplique de la inquietud
	"playon": 1,  # la marquesina y las columnas (playa)
	"gomeria": 1,
	"aparatos": 3,  # la heladera (audio), la radio y el monitor (interior)
	"pueblo": 2,  # las ventanas y la baliza (caserio) y el alumbrado (afueras)
}


## Un sistema de mentira: cuenta lo que le pide el director.
class Espia:
	extends RefCounted
	var repuestas := 0
	var textos := 0
	var acciones := 0

	func reponer(_datos: Dictionary):
		repuestas += 1

	func texto(_id: String) -> String:
		textos += 1
		return ""

	func accion(_id: String) -> bool:
		acciones += 1
		return false

	func avanzar(_dt: float):
		pass

	func notas() -> Array:
		return []


func rojas_visibles() -> Array:
	var lista := []
	for n in get_nodes_in_group("red"):
		if n.visible:
			lista.append(n)
	return lista


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	var c = j.corriente
	# 1. La corriente: un solo dueño, con todos anotados.
	for lugar in REGISTROS:
		ver(c.registrados(lugar) >= REGISTROS[lugar], "en «%s» se anotaron %d" % [lugar, c.registrados(lugar)])
	var red := get_nodes_in_group("red")
	ver(red.size() >= 12, "las luces de red están en el grupo: %d" % red.size())
	ver(red.all(func(n): return n is Light3D), "en el grupo «red» sólo hay luces")
	j.utileria.luz("deposito", true)
	j.utileria.luz("bano", true)
	j.gomeria._interruptor(true, false)
	j.playa.corriente(true)
	var antes := rojas_visibles()
	var tubos: Array = j.edificio.tubos_shop
	ver(c.estado == "red" and c.hay("shop") and tubos.all(func(p): return p.foco.visible), "con la red hay luz")
	ver(j.gomeria._luz.visible and j.gomeria._luz in antes, "el tubo de la gomería prende con la red")
	c.cortar("estacion")
	ver(c.estado == "corte" and d.datos.corriente == "corte", "el corte queda en los datos")
	ver(
		tubos.all(func(p): return (not p.foco.visible or p == tubos[c.CAJA]) and p.foco.light_energy > 0.0),
		"los tubos se ocultan, no van a cero; de la caja queda la emergencia"
	)
	ver(j.edificio.sin_luz and j.sonido.sin_corriente and not j.luces.red, "el salón, su zumbido y el neón lo saben")
	ver(j.playa.luces_marquesina.all(func(l): return not l.visible), "la marquesina se apaga")
	j.playa.corriente(false)
	j.playa.corriente(true)
	ver(j.playa.luces_marquesina.all(func(l): return not l.visible), "y la hora no la prende sin corriente")
	ver(j.playa.luces_columnas.all(func(l): return not l.visible), "las columnas del playón se apagan")
	ver(not j.edificio.luces_cuarto.deposito.foco.visible, "el depósito queda sin luz")
	ver(not j.edificio.luces_cuarto.bano.foco.visible, "el baño queda sin luz")
	ver(not j.gomeria._luz.visible and j.gomeria.sin_red, "la gomería queda sin luz")
	ver(j.sonido.sin_aparatos and j.sonido.radio.sin_red and j.local.sin_red, "heladera, radio y monitor sin corriente")
	ver(c.hay("pueblo") and not j.afueras.caserio.sin_red and j.afueras.luz_red == 1.0, "el pueblo sigue con luz")
	# La tecla se mueve y no prende: fuera de su aviso nadie prende una luz de red.
	j.utileria.luz("deposito", false)
	j.utileria.luz("deposito", true)
	ver(not j.edificio.luces_cuarto.deposito.foco.visible, "la tecla no prende sin corriente")
	j.inquietud._prender(true)
	ver(not j.edificio.luces_cuarto.bano.afuera.foco.visible, "la inquietud tampoco")
	c.generar(true)
	ver(c.estado == "generador" and c.hay("shop") and c.hay("aparatos") and not c.hay("playon"), "el generador")
	ver(tubos.all(func(p): return p.foco.visible), "con el generador vuelven los tubos")
	ver(j.edificio.luces_cuarto.deposito.foco.visible, "y la luz del depósito, como dice su tecla")
	ver(j.playa.luces_marquesina.all(func(l): return not l.visible), "la marquesina no")
	c.generar(false)
	ver(c.estado == "corte", "sin generador vuelve el corte")
	c.cortar("pueblo")
	ver(c.estado == "apagon" and not c.hay("pueblo"), "apagón")
	ver(j.afueras.caserio.sin_red and j.afueras.luz_red == 0.0, "el pueblo y su alumbrado se apagan")
	ver(j.afueras._alumbrados.size() >= 2, "el alumbrado va por un uniforme en los dos sombreadores")
	for m in j.afueras._alumbrados:
		ver(m.get_shader_parameter("encendido") == 0.0, "el sombreador recibe el apagón")
	c.generar(true)
	ver(c.estado == "apagon", "el generador no saca de un apagón")
	correr(30)
	ver(
		rojas_visibles().is_empty(),
		(
			"cero luces de red visibles en el apagón: %s"
			% str(rojas_visibles().map(func(n): return str(n.get_parent().name) + " " + str(n.position)))
		)
	)
	c.volver()
	ver(c.estado == "red" and d.datos.corriente == "red", "vuelve la red")
	var despues := rojas_visibles()
	ver(
		despues.size() == antes.size() and antes.all(func(n): return n in despues),
		(
			"cada luz queda como estaba: %s"
			% str(
				(
					antes
					. filter(func(n): return not n in despues)
					. map(func(n): return str(n.get_parent().name) + " " + str(n.position))
				)
			)
		)
	)
	ver(j.afueras.luz_red == 1.0 and not j.afueras.caserio.sin_red and not j.sonido.sin_aparatos, "y el pueblo")
	# El parpadeo es de la corriente: el salón se apaga y vuelve, y termina prendido.
	var apagones := 0
	var estaba := true
	c.parpadear("shop", 1.0)
	for n in 20:
		j.tick(PASO)
		var hay: bool = tubos[0].foco.visible
		apagones += int(estaba and not hay)
		estaba = hay
	ver(apagones >= 2 and tubos.all(func(p): return p.foco.visible), "el parpadeo apaga y devuelve (%d)" % apagones)
	# El sobresalto de la lista parpadea por la corriente, sin tocar las energías por su cuenta.
	j.tareas.sustos["trapear"] = 0
	j.tareas._asustado.erase("trapear")
	j.tareas._silencioso = false
	j.tareas._susto("trapear")
	ver(c._parpadeos.size() == 1 and c._parpadeos[0][0] == "shop", "la lista parpadea por la corriente")
	correr(2)
	ver(c._parpadeos.is_empty() and tubos.all(func(p): return p.foco.visible), "y termina con la luz prendida")
	# reponer() deja la corriente como dicen los datos, sin transición.
	c.reponer({"corriente": "apagon"})
	ver(c.estado == "apagon" and rojas_visibles().is_empty(), "reponer deja el apagón")
	c.reponer({})
	ver(c.estado == "red" and rojas_visibles().size() == antes.size(), "y sin dato, la red")
	# 2. El cerco de las afueras: no deja salir, y el director lo pide al entrar a cada tramo.
	var af = j.afueras
	af.cerco([Rect2(-5, -5, 10, 10)])
	j.nico.position = Vector3(1, 0, 1)
	af._cercar(j.nico.position)
	j.nico.position = Vector3(9, 0, 1)
	af._cercar(j.nico.position)
	ver(j.nico.position.distance_to(Vector3(1, 0, 1)) < .01, "el cerco no deja salir: %s" % j.nico.position)
	ver(af.fuera_del_cerco(Vector3(9, 0, 1)) > 3.9 and af.fuera_del_cerco(Vector3(0, 0, 0)) == 0.0, "mide lo que falta")
	# Si quedó afuera, sólo puede acercarse.
	af.cerco([Rect2(-5, -5, 10, 10)])
	j.nico.position = Vector3(9, 0, 1)
	af._cercar(j.nico.position)
	j.nico.position = Vector3(10, 0, 1)
	af._cercar(j.nico.position)
	ver(absf(j.nico.position.x - 9.0) < .01, "afuera del cerco no se aleja más")
	j.nico.position = Vector3(7, 0, 1)
	af._cercar(j.nico.position)
	ver(absf(j.nico.position.x - 7.0) < .01, "pero puede volver")
	d.ir("mar_caja", true)
	ver(af._cerco.is_empty(), "el director pide el cerco del tramo al entrar (hoy, ninguno)")
	j.nico.position = Vector3(20, 0, 1)
	af._cercar(j.nico.position)
	ver(absf(j.nico.position.x - 20.0) < .01, "sin cerco anda suelto")
	# 3. Las cámaras: las de Nico y las ajenas, sin mezclarse; las de seguridad existen sin ventana.
	var propias: Array = j.camaras_de_nico()
	var ajenas: Array = j.camaras_ajenas()
	ver(j.nico.cam in propias, "la cámara de Nico es de Nico")
	ver(ajenas.size() >= 3 and ajenas.all(func(cam): return cam is Camera3D), "cámaras ajenas: %d" % ajenas.size())
	ver(ajenas.all(func(cam): return not cam in propias), "ninguna cámara es de los dos")
	ver(j.local.camaras().size() == 2 and j.local.camaras().all(func(cam): return cam in ajenas), "las dos del monitor")
	ver(j.local.vistas_camara.has("CamaraPlaya") and j.local.vistas_camara.has("CamaraCostado"), "playón y costado")
	var costado: Camera3D = j.local.vistas_camara.CamaraCostado.get_child(0)
	ver(costado.global_position.distance_to(Vector3(11.2, 3.3, 3.6)) < .01, "la cámara 2 mira el costado del depósito")
	if DisplayServer.get_name() == "headless":
		ver(j.local.vista_camara("costado") == null and j.local._crt == null, "sin ventana no dibujan")
	if j.luces:
		ver(j.luces.cam_espejo in ajenas, "el espejo de los charcos es ajeno")
	# 4. El relleno de cara: cinco actores, y ninguna capa de cara pisa las de las habitaciones.
	var relleno: Dictionary = j.gente.RELLENO
	ver(relleno.keys() == ["mariana", "hombre", "sergio", "cliente", "vec_peaton"], "relleno: %s" % str(relleno.keys()))
	var habitaciones: int = (1 << (j.CAPA_DEPOSITO - 1)) | (1 << (j.CAPA_BANO - 1)) | (1 << (j.CAPA_GOMERIA - 1))
	var con_relleno := 0
	for id in j.gente._actores:
		var a = j.gente._actores[id]
		if a.rebote:
			con_relleno += 1
			ver(a.rebote.light_cull_mask & habitaciones == 0, "la luz de la cara de %s alumbra una habitación" % id)
		for m in a.raiz.find_children("*", "MeshInstance3D", true, false):
			if m.layers & habitaciones != 0:
				ver(false, "una malla de %s está en la capa de una habitación" % id)
				break
	ver(con_relleno >= 4 and con_relleno <= 5, "actores con relleno: %d" % con_relleno)
	# 5. Los objetos: el impacto es una señal general y lo de la trama no se reinicia.
	var golpes := []
	var fuertes := []
	j.objetos.impacto.connect(func(pos, fuerza): golpes.append([pos, fuerza]))
	j.objetos.impacto_en_el_shop.connect(func(pos): fuertes.append(pos))
	j.objetos._reaccion(Vector3(1, 0, 1), 1.5)
	j.objetos._reaccion(Vector3(60, 0, 60), 5.0)
	ver(golpes.size() == 2 and golpes[0][1] == 1.5 and golpes[1][0] == Vector3(60, 0, 60), "impacto: %s" % str(golpes))
	ver(fuertes.size() == 1, "impacto_en_el_shop sigue siendo el de los golpes fuertes")
	var suelto: RigidBody3D
	var de_trama: RigidBody3D
	for b in j.objetos.lista:
		if not b.has_meta("mostrador") and not b.has_meta("pose"):
			if suelto == null:
				suelto = b
			elif de_trama == null:
				de_trama = b
	var lugar: Vector3 = suelto.global_position
	de_trama.set_meta("trama", true)
	suelto.global_position += Vector3(3, 0, 0)
	de_trama.global_position += Vector3(3, 0, 0)
	var movido: Vector3 = de_trama.global_position
	j.objetos.reiniciar()
	ver(suelto.global_position.distance_to(lugar) < .05, "un objeto suelto vuelve a su lugar")
	ver(de_trama.global_position.distance_to(movido) < .05, "uno de la trama no se toca")
	de_trama.remove_meta("trama")
	j.objetos.reiniciar()
	# 6. La respiración contenida por pedido.
	j.sonido.agitacion = 0.0
	j.sonido.contener(.8)
	for n in 60:
		j.sonido._respirar(.2)
	ver(j.sonido.contenido == .8 and j.sonido.agitacion > .5, "contener sube la agitación: %.2f" % j.sonido.agitacion)
	j.sonido.contener(0.0)
	for n in 60:
		j.sonido._respirar(.2)
	ver(j.sonido.agitacion < .05, "y al soltar se calma")
	# 7. El auto de Nico.
	ver(Autos.DATOS.has("nico") and Autos.DATOS.nico[0] != "", "la fila de Nico, con chapa")
	var auto: Node3D = Autos.armar(j.g, "nico")
	ver(auto != null and auto.get_node_or_null("Casco") != null, "el auto de Nico se arma")
	auto.free()
	# 8. Lo que usan otros ya es público.
	ver(j.inquietud.has_method("a_la_vista") and not j.inquietud.has_method("_a_la_vista"), "inquietud.a_la_vista")
	ver(j.local.has_method("afiche") and not j.local.has_method("_afiche"), "interior.afiche")
	ver(j.libreta.has_method("renglones") and not j.libreta.has_method("_renglones"), "libreta.renglones")
	ver(Pantallas.pausa("a. b", 1) > 0.0, "Pantallas.pausa")
	ver(j.afueras.caserio.has_method("huella") and not j.afueras.caserio.has_method("_huella"), "caserio.huella")
	ver(j.celular.has_method("foco_prendido") and not j.celular.foco_prendido(), "celular.foco_prendido")
	# 9. La planta de la casa vive en hogar.gd.
	var planta: Rect2 = preload("res://hogar.gd").PLANTA
	ver(planta.has_area() and j.interior(Vector3(planta.get_center().x, 0, planta.get_center().y)), "hogar.PLANTA")
	# 10. Los sistemas mínimos: montados, en el reloj único y atendidos por el director.
	for nombre in MINIMOS:
		var s = j.get(nombre)
		ver(s is Node and s.is_inside_tree(), nombre + " está montado")
		if not s is Node:
			continue
		ver(s.j == j, nombre + " conoce el juego")
		ver(s.has_method("reponer") and s.has_method("avanzar"), nombre + " tiene reponer y avanzar")
		ver(j.registrado(s), nombre + " corre en el reloj único")
	ver(d.sustos == j.sustos and d.persecucion == j.persecucion and d.finales == j.finales, "el director los expone")
	var originales := {}
	var espias := {}
	for nombre in MINIMOS:
		originales[nombre] = j.get(nombre)
		espias[nombre] = Espia.new()
		j.set(nombre, espias[nombre])
	d.sustos = espias.sustos
	d.reponer()
	d.texto("zona_que_no_existe")
	d.accion("zona_que_no_existe")
	for nombre in MINIMOS:
		ver(espias[nombre].repuestas == 1, "el director repone " + nombre)
		if not nombre in ["corriente", "sustos"]:
			ver(
				espias[nombre].textos == 1 and espias[nombre].acciones == 1,
				"el director le pasa prompts y acciones a " + nombre
			)
	for nombre in MINIMOS:
		j.set(nombre, originales[nombre])
	d.sustos = j.sustos
	# 11. El registro de sustos: uno por partida, con su capa.
	j.sustos.anotar("prueba", "real")
	j.sustos.anotar("prueba", "culpa")
	ver(j.sustos.hecho("prueba") and d.datos.sustos.prueba[2] == "real", "un susto se anota una sola vez")
	ver(d.datos.sustos.prueba[0] == d.dia, "con el día en que pasó")
	ver(not j.sustos.hecho("otro"), "lo que no pasó no está")
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("GANCHOS | red=", red.size(), " ajenas=", ajenas.size(), " errores=", fallos)
	quit(1 if fallos else 0)
