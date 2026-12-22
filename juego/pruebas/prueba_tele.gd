extends "res://pruebas/arnes_dias.gd"
## La tele del shop (tele.gd): prende y apaga, cambia de canal, muestra placas y da el boletín con sus tres
## resultados (subir el volumen, cambiar de canal o no tocar nada). El boletín no corre sin Nico adelante:
## con Nico en el depósito el contador no arranca, a los 240 s arranca igual, sobre un diálogo espera y
## sin corriente la tele no prende.
var t
var resultados: Array = []
var entradas := 0


func ubicar(sitio: String):
	DiasDev.mover(j, sitio)
	j.blanco = null


func conectar():
	t = j.tele
	resultados.clear()
	entradas = 0
	t.termino.connect(func(id: String, resultado: String): resultados.append([id, resultado]))
	t.empezo.connect(func(_id: String): entradas += 1)


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


## Para a Nico delante de las heladeras y apunta a un punto de la tele (en sus coordenadas).
func apuntar(punto: Vector3) -> CollisionObject3D:
	var n = j.nico
	n.position = Vector3(-3.9, .002, -2.1)
	n.velocity = Vector3.ZERO
	var hacia: Vector3 = t.global_transform * punto
	var rumbo: Vector3 = hacia - (n.position + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.force_update_transform()
	j.blanco = n.apuntar(j.objetos.mano)
	return j.blanco


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	conectar()
	for n in 3:
		await physics_frame
	# 1. El aparato: en su repisa, arriba de la heladera, a la vista desde la caja y al alcance de la mano.
	ver(t.is_inside_tree() and t.global_position.y > 2.2, "la tele está en su repisa")
	ver(j.registrado(t) and j.corriente.registrados("aparatos") >= 2, "corre en el reloj único y está enchufada")
	for id in t.PLACAS:
		ver(FileAccess.file_exists("res://afiches/%s.svg" % t.PLACAS[id]), "existe la placa " + id)
		ver(t._texturas[id] is Texture2D and t._texturas[id].get_width() > 32, "la placa %s está cargada" % id)
	# El resto del arte fijo de la campaña: el volante, el sobre del laboratorio y las cinco copias.
	for nombre in ["volante", "sobre_laboratorio", "foto_paredon"]:
		ver(FileAccess.file_exists("res://afiches/%s.svg" % nombre), "existe el arte " + nombre)
		var imagen := Image.new()
		var leida := imagen.load_svg_from_string(FileAccess.get_file_as_string("res://afiches/%s.svg" % nombre))
		ver(leida == OK and imagen.get_width() >= 256, "el arte %s se rasteriza" % nombre)
	var copias: Dictionary = d._dias[Tramos.dia("vie_fotos")].visor._texturas
	for numero in range(1, 6):
		var nombre := "foto_%d" % numero
		var foto = copias.get(nombre)
		ver(
			(
				foto is Texture2D
				and foto.get_size() == Vector2(810, 540)
				and foto.resource_path == "res://afiches/%s.webp" % nombre
			),
			"el visor tiene precargada la copia %d a resolución de zoom" % numero
		)
	ver(
		j.local.volante != null and not j.local.volante_pegado() and zona("volante") == null,
		"el volante está armado y oculto"
	)
	j.local.pegar_volante(true)
	ver(j.local.volante_pegado() and zona("volante") != null, "pegado en la columna del surtidor 2, se puede leer")
	ver(zona("volante").global_position.distance_to(Vector3(3.0, 1.6, -10.7)) < .3, "debajo del calco del candidato")
	j.tareas.reiniciar()
	ver(not j.local.volante_pegado(), "y reiniciar lo saca")
	ver(apuntar(Vector3(-.045, .19, .2)) == zona("tele"), "se llega a la pantalla desde el piso")
	t.prender(true)
	ver(apuntar(Vector3(.165, .19, .2)) == zona("tele_canal"), "y a las perillas")
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var ojos: Vector3 = Escenas.SITIOS["Caja"][0] + Vector3.UP * j.nico.altura
	var pantalla: Vector3 = t._pantalla.global_position
	var rayo := PhysicsRayQueryParameters3D.create(ojos, pantalla + (ojos - pantalla).normalized() * .12, 1)
	ver(espacio.intersect_ray(rayo).is_empty(), "desde la caja no hay nada entre Nico y la pantalla")
	ver((t.global_basis.z).dot((ojos - pantalla).normalized()) > .5, "la pantalla mira hacia la caja")
	# 2. Prender, apagar, canales, volumen y placas.
	t.prender(false)
	ver(not t.encendida() and zona("tele_canal") == null, "apagada no ofrece cambiar de canal")
	ver(zona("tele").get_meta("prompt") == Copy.t("tele.accion.prender"), "ofrece prenderla")
	ubicar("Caja")
	usar("tele")
	ver(t.encendida() and t._programa.playing, "se prende y suena bajo")
	ver(zona("tele").get_meta("prompt") == Copy.t("tele.accion.apagar"), "prendida ofrece apagarla")
	ver(is_equal_approx(t._senal.get_shader_parameter("modo"), 1.0), "muestra la programación")
	usar("tele_canal")
	ver(t.canal == 1 and t._baile.playing and not t._programa.playing, "cambia al otro canal")
	usar("tele_canal")
	ver(t.canal == 2 and is_equal_approx(t._senal.get_shader_parameter("modo"), 3.0), "el tercero no tiene señal")
	usar("tele_canal")
	ver(t.canal == 0, "y vuelve al de Río Cuarto")
	t.volumen(true)
	ver(t._programa.volume_db > t.BAJO + 5.0, "el volumen sube")
	t.volumen(false)
	t.placa("pronostico")
	ver(
		t.placa_puesta() == "pronostico" and is_equal_approx(t._senal.get_shader_parameter("modo"), 2.0),
		"la placa del pronóstico"
	)
	ver(t._senal.get_shader_parameter("placa") == t._texturas.pronostico, "con su textura")
	t.cambiar()
	ver(t.placa_puesta() == "", "en otro canal la placa no está")
	t.cambiar()
	t.cambiar()
	t.placa("")
	ver(t.placa_puesta() == "", "se saca")
	usar("tele")
	ver(not t.encendida() and not t._programa.playing, "se apaga")
	# 3. Sin corriente no prende; cuando vuelve, se prende sola donde estaba, con el volumen bajo.
	j.corriente.cortar("estacion")
	ver(not j.corriente.hay("aparatos"), "corte: los aparatos sin corriente")
	j.hud.aviso("")
	usar("tele")
	ver(not t.encendida() and not t.prendida, "sin corriente no prende")
	ver(j.hud.texto.text == Copy.t("tele.sin_corriente"), "y Nico lo dice")
	t.prender(true)
	t.volumen(true)
	ver(not t.encendida() and not t._programa.playing, "con el interruptor puesto tampoco da imagen")
	ver(is_equal_approx(t._senal.get_shader_parameter("modo"), 0.0), "la pantalla queda negra")
	j.corriente.volver()
	ver(t.encendida() and t._programa.playing and not t.alto, "vuelve la luz: se prende sola, bajo")
	# 4. El boletín espera a Nico: con Nico en el depósito el contador no arranca.
	ubicar("Depósito")
	t.boletin("jueves")
	ver(
		t.boletin_en_curso() == "jueves" and t.encendida() and t.canal == 0,
		"el boletín deja la tele prendida en el canal"
	)
	correr(60)
	ver(not t.a_la_vista() and entradas == 0 and t.placa_puesta() == "", "con Nico en el depósito sigue la tanda")
	ver(not t.en_ventana() and resultados.is_empty(), "y no corre ninguna cuenta")
	# No arranca sobre un diálogo: Nico entra al salón con una charla abierta.
	ubicar("Caja")
	d.hablar("prueba_tele", "nico", "…", ["Sí", "No"])
	ver(j.ui.modo == "dialogo", "hay un diálogo abierto")
	correr(20)
	ver(entradas == 0 and t.placa_puesta() == "", "sobre un diálogo el boletín no arranca")
	j.ui.aceptada.emit(0)
	soltar_pantallas()
	correr(1)
	ver(entradas == 1 and t.placa_puesta() == "buscan" and t.en_ventana(), "al cerrar el diálogo entra la placa roja")
	ver(zona("tele").get_meta("prompt") == Copy.t("tele.accion.volumen"), "la pantalla ofrece subir el volumen")
	ver(zona("tele_canal").get_meta("prompt") == Copy.t("tele.accion.canal"), "y las perillas, cambiar de canal")
	# Primer resultado: subir el volumen.
	correr(10)
	ver(t.placa_puesta() == "paredon", "a los diez segundos está la foto del paredón")
	usar("tele")
	ver(resultados == [["jueves", "escucho"]] and t.alto, "subir el volumen: escuchó")
	correr(15)
	ver(t.placa_puesta() == "portarretrato", "la nota sigue: el portarretrato de los dos hermanos")
	usar("tele_canal")
	ver(resultados.size() == 1, "después de decidir no hay otro resultado")
	correr(30)
	ver(t.boletin_en_curso() == "" and resultados.size() == 1, "y la nota termina sola")
	# Segundo resultado: cambiar de canal.
	t.reponer({})
	ver(not t.encendida() and t.boletin_en_curso() == "", "reponer la deja apagada y sin boletín")
	resultados.clear()
	t.boletin("jueves")
	correr(2)
	ver(t.en_ventana(), "con Nico en el salón arranca enseguida")
	usar("tele_canal")
	ver(resultados == [["jueves", "cambio"]] and t.canal == 1 and t.placa_puesta() == "", "cambiar de canal: cambió")
	correr(45)
	ver(resultados.size() == 1, "un solo resultado")
	# Tercer resultado: cuarenta segundos con la placa adelante sin tocar nada.
	t.reponer({})
	resultados.clear()
	t.boletin("jueves")
	correr(t.VENTANA - 2.0)
	ver(resultados.is_empty() and t.en_ventana(), "a los 38 segundos todavía puede decidir")
	# Con un papel abierto la cuenta espera.
	j.tareas.leer_cierre()
	correr(20)
	ver(resultados.is_empty(), "leyendo un papel no se le pasa la decisión")
	j.cerrar()
	correr(4)
	ver(resultados == [["jueves", "mudo"]], "no tocó nada: mudo")
	ver(t.boletin_en_curso() == "" and t.placa_puesta() == "", "y vuelve la tanda")
	# 5. El empujón: si a los 240 s no vino, se oye desde el depósito y la placa entra igual.
	t.reponer({})
	resultados.clear()
	entradas = 0
	ubicar("Depósito")
	t.boletin("jueves")
	correr(t.EMPUJON - 5.0)
	ver(entradas == 0, "a los 235 s todavía espera")
	correr(8)
	ver(entradas == 1 and t.en_ventana(), "a los 240 s arranca igual")
	ver(t._programa.max_distance > 30.0 and t._programa.volume_db > t.BAJO, "y se oye desde el depósito")
	correr(t.VENTANA + 2.0)
	ver(resultados == [["jueves", "mudo"]], "recién ahí no hacer nada vale como mudo")
	# 6. Sin corriente el boletín no corre: espera a que vuelva.
	t.reponer({})
	resultados.clear()
	entradas = 0
	ubicar("Caja")
	j.corriente.cortar("estacion")
	t.boletin("jueves")
	correr(30)
	ver(entradas == 0 and resultados.is_empty(), "sin corriente no hay boletín")
	j.corriente.volver()
	correr(2)
	ver(entradas == 1 and t.en_ventana(), "al volver la luz, entra")
	t.reponer({})
	j.corriente.reponer({})
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("TELE | errores=", fallos)
	quit(1 if fallos else 0)
