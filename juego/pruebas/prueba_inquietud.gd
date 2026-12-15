extends SceneTree
## La inquietud de la hora muerta: cada microevento pasa en su condición y no fuera de ella (vista,
## distancia, radio prendida), pasa una sola vez, no pasa con pausa, papel, diálogo ni fijo sonando,
## deja de 54 a 74 s entre uno y otro, y lo que pasó y lo que se vio cruza el guardado de las 03:12.
## Con ventana (y --always-on-top) guarda capturas en capturas/0.9/inquietud/.
var fallos := 0
var j
var h
var q
var imagen := false
const Escenas = preload("res://escenas_dev.gd")
const Copy = preload("res://copy.gd")
const CARPETA := "res://../capturas/0.9/inquietud/"


func _initialize():
	imagen = DisplayServer.get_name() != "headless"
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func cuadros(n: int):
	for i in n:
		await physics_frame
	seguir()


## Con ventana, si otra aplicación toma el foco el juego se pausa solo: la prueba sigue igual.
func seguir():
	if j and j.pausa:
		j.poner_pausa(false)


## Segundos de juego (cuadros de física), no de reloj: los temporizadores de la escena van con el mundo.
func esperar(t: float):
	for i in ceili(t * Engine.physics_ticks_per_second):
		await physics_frame
		seguir()


func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


## Nico parado en `donde`, mirando `hacia`.
func poner(donde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = donde
	n.velocity = Vector3.ZERO
	n.enfocar = false
	var rumbo: Vector3 = hacia - (donde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)
	await cuadros(2)


## Gira a Nico (y su cámara) hacia `hacia` sin moverlo.
func encarar(hacia: Vector3):
	var n = j.nico
	var rumbo: Vector3 = hacia - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Corre la inquietud `segundos` con el reloj de prueba, sin el programador (espera enorme).
func correr(segundos: float, paso := 1.0 / 30.0):
	var t := 0.0
	while t < segundos:
		q.paso(paso)
		t += paso


## Lo que estaba por decir Nico sale ya: sin otro aviso encima.
func hablar():
	j.hud.tiempo = 0.0
	q.paso(.01)


func disparar(id: String):
	q.disparar(id)
	q.espera = 1e9


func dijo(clave: String) -> bool:
	return q.dichos.has(clave)


func captura(nombre: String):
	if not imagen:
		return
	for i in 4:
		await process_frame
		seguir()
	await RenderingServer.frame_post_draw
	var ruta := ProjectSettings.globalize_path(CARPETA)
	DirAccess.make_dir_recursive_absolute(ruta)
	j.vista.get_texture().get_image().save_png(ruta.path_join(nombre + ".png"))
	print("  captura ", nombre)


## Ningún candidato del programador es `id` aunque todo lo pida.
func no_repite(id: String) -> bool:
	q.quietud = 500.0
	for i in 30:
		if q.elegir() == id:
			return false
	return true


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	q = j.inquietud
	# El mouse real no mueve la cámara de la prueba.
	j.set_process_input(false)
	verificar(not q.activo, "apagada en las pruebas de otros sistemas")
	verificar(q._luz != null and q._tubo != null, "encuentra el aplique del baño")
	verificar(q._cuaderno != null, "encuentra el cuaderno de turnos")
	verificar(q.EVENTOS.size() >= 8 and q.EVENTOS.size() <= 12, "entre 8 y 12 eventos: %d" % q.EVENTOS.size())
	# La prueba maneja el reloj de la inquietud a mano.
	q.activo = true
	q.set_physics_process(false)
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	# Nadie en la ventanilla ni en el fijo: el camionero ya pasó y Sergio ya llamó.
	h.cliente = "listo"
	h.llamadas = {"sergio": 2, "equivocado": 1}
	h.calma = 0.0
	j.sonido._truck.stop()
	j.sonido._traffic_wait = 1e9
	verificar(h.etapa == "tareas", "arranca en la hora muerta")
	await programador()
	await uno_por_uno()
	await pool()
	await cruces()
	await guardado()
	print("prueba_inquietud: %d fallos" % fallos)
	await j.apagar_audio_de_prueba()
	quit(1 if fallos else 0)


# --- El programador: reglas de pausa, diálogo, fijo y distancia entre eventos ---


func programador():
	await poner(Vector3(-.16, .02, 3.72), Vector3(-.5, 1.27, 2.2))
	q.reiniciar()
	q.paso(.01)
	# Con pausa, un papel o un diálogo no pasa nada, por más tiempo que corra.
	for caso in ["pausa", "lectura", "conversacion", "fijo", "camionero"]:
		q.espera = 0.0
		match caso:
			"pausa":
				j.pausa = true
			"lectura":
				j.lectura = "lista"
			"conversacion":
				j.conversacion.activo = true
			"fijo":
				h.llama = "sergio"
			"camionero":
				h.cliente = "espera"
		correr(150.0, .5)
		verificar(q.hechos.is_empty() and q.quietud == 0.0, "con %s no pasa nada: %s" % [caso, q.hechos])
		j.pausa = false
		j.lectura = ""
		j.conversacion.activo = false
		h.llama = ""
		h.cliente = "listo"
	# Fuera del turno y de la hora muerta, tampoco.
	h.etapa = "cierre"
	q.espera = 0.0
	correr(150.0, .5)
	verificar(q.hechos.is_empty(), "en el cierre no pasa nada")
	h.etapa = "tareas"
	# Con un aviso en pantalla (la queja de alguien, un pensamiento) espera a que se vaya.
	q.espera = 0.0
	q.quietud = q.QUIETUD[1] + 1.0
	j.hud.tiempo = 3.0
	q.paso(.5)
	verificar(q.hechos.is_empty(), "con un aviso en pantalla espera: %s" % [q.hechos])
	# Libre: el primero llega cuando hay quietud, y entre uno y otro pasan de 54 a 74 s.
	q.espera = 0.0
	q.quietud = 0.0
	var momentos: Array[float] = []
	var t := 0.0
	var antes := 0
	while t < 400.0 and momentos.size() < 3:
		# Este bucle no deja correr cuadros: el aviso se apaga a mano, al mismo ritmo.
		j.hud.tiempo = maxf(0.0, j.hud.tiempo - .5)
		q.paso(.5)
		t += .5
		if q.hechos.size() != antes:
			antes = q.hechos.size()
			momentos.append(t)
			print("  programador: %s a los %.1f s (intensidad %d)" % [q.ultimo, t, q.intensidad()])
	verificar(momentos.size() >= 2, "en la hora muerta pasan cosas: %s" % [momentos])
	# Recién pasado algo, la gente no se queja de que Nico se le viene encima (episodio.reacciona).
	verificar(q.en_curso() and not h.reacciona("mariana"), "con la inquietud en marcha nadie reacciona")
	verificar(h.reacciona("hombre"), "el hombre sí: solo mira")
	j.tareas.frotando = true
	verificar(h.trabajando(), "trapeando, Nico está trabajando")
	j.tareas.frotando = false
	var etapa_antes: String = h.etapa
	h.etapa = "refugio"
	verificar(not h.reacciona("mariana"), "en el clímax nadie reacciona")
	h.etapa = etapa_antes
	verificar(not momentos.is_empty() and momentos[0] >= q.QUIETUD[1], "el primero espera la quietud: %s" % [momentos])
	for i in range(1, momentos.size()):
		verificar(momentos[i] - momentos[i - 1] >= q.ENTRE.x, "dos seguidos muy cerca: %s" % [momentos])
	# Los de nivel 1 salen antes que los de nivel 3.
	for id in q.hechos:
		verificar(q.EVENTOS[id] <= 2, "con poca quietud no salta al nivel 3: " + id)
	q.reiniciar()
	h.etapa = "descanso"
	h.tramo = 2
	h.reloj = 65.0
	h.marca = 10.0
	q.paso(.1)
	q.espera = 0.0
	q.quietud = 30.0
	j.hud.tiempo = .0
	q.paso(.5)
	verificar(q.hechos.size() == 1 and q.intensidad() == 2, "el descanso admite inquietud")
	q.hechos = {"fijo": true, "perro": true, "radio": true, "agua": true, "cuaderno": true}
	q.espera = 0.0
	q.quietud = 100.0
	q.paso(.5)
	verificar(q.hechos.size() == 5, "se reserva el final para después de Rubén")
	h.etapa = "tareas"
	h.tramo = 0
	q.paso(.1)
	verificar(q.intensidad() == 3, "las tareas habilitan la intensidad máxima")
	q.reiniciar()
	verificar(q.hechos.is_empty() and not q.f100.visible, "reiniciar deja todo como al empezar")


# --- Cada evento en su condición, una sola vez ---


func uno_por_uno():
	q.espera = 1e9
	var radio = j.sonido.radio
	var caja := Vector3(-.16, .02, 3.72)
	var mostrador := Vector3(-.5, 1.27, 2.2)

	# Fijo: lejos no; en la caja sí. Suena una vez y Nico lo dice.
	await poner(Vector3(-14.34, .02, 1.9), Vector3(-13.6, 1.2, 7.6))
	verificar(not q.puede("fijo"), "fijo: desde la gomería no se oye")
	await poner(caja, mostrador)
	verificar(q.puede("fijo"), "fijo: desde la caja sí")
	disparar("fijo")
	correr(2.5)
	hablar()
	verificar(j.hud.texto.text == Copy.t("inquietud.fijo"), "fijo: Nico lo dice: " + j.hud.texto.text)
	verificar(no_repite("fijo"), "fijo: no se repite")
	await captura("01_fijo")

	# Radio: apagada no; prendida en AM 740, corta y vuelve con otra voz que dice mal la hora.
	radio.prendida(false)
	verificar(not q.puede("radio"), "radio: apagada no")
	radio.prendida(true)
	radio.estacion(0)
	radio.dial = radio._meta
	verificar(q.puede("radio"), "radio: prendida y cerca sí")
	disparar("radio")
	verificar(radio.corte, "radio: corta")
	await esperar(1.3)
	verificar("tres y doce" in j.hud.texto.text, "radio: la voz dice las tres y doce: " + j.hud.texto.text)
	await esperar(4.4)
	verificar(not radio.corte and radio.actual() == 0, "radio: vuelve la señal")
	correr(5.0)
	hablar()
	verificar(dijo("inquietud.radio_hora.nico"), "radio: Nico duda de la hora")
	verificar(no_repite("radio"), "radio: no se repite")
	# Forzada desde el panel en otra estación: vuelve en una distinta.
	radio.estacion(2)
	radio.dial = radio._meta
	q.forzar("radio")
	q.paso(.01)
	await esperar(1.3)
	verificar(radio.actual() not in [2, -1], "radio: vuelve en otra estación: %d" % radio.actual())
	radio.prendida(false)

	# Perro: con Nico afuera cerca, otro perro ladra lejos y Chiquito se queda mirando el campo.
	var p = j.perro
	p.modo("libre")
	await cuadros(2)
	await poner(caja, mostrador)
	verificar(not q.puede("perro"), "perro: adentro y sin verlo no")
	var cerca: Vector3 = p.raiz.position + Vector3(2.5, .02, 2.5)
	await poner(cerca, p.cabeza.global_position)
	verificar(q.puede("perro"), "perro: afuera y cerca sí (estado %s)" % p.estado)
	disparar("perro")
	verificar(p.estado == "ladrar" and p._foco == q.CAMPO, "perro: mira hacia el campo")
	verificar(no_repite("perro"), "perro: no se repite")
	q._perro_t = 0.0
	p.modo("libre")

	# F-100 de ida: pasa despacio al este; Nico la ve desde el playón.
	await poner(Vector3(2.0, .02, -12.0), Vector3(-10.0, 1.0, -21.2))
	verificar(q.puede("f100_ida"), "f100: la ruta libre")
	verificar(not q.puede("f100_vuelta"), "f100: no vuelve sin haber pasado")
	verificar(not q.puede("banquina"), "banquina: no sin la pasada")
	disparar("f100_ida")
	verificar(q.f100.visible and q.f100_estado == "ida", "f100: aparece en la ruta")
	var t := 0.0
	var en_cuadro := false
	while q.f100_estado == "ida" and t < 60.0:
		q.paso(1.0 / 30.0)
		t += 1.0 / 30.0
		var x: float = q.f100.position.x
		if not en_cuadro and x > -9.0:
			en_cuadro = true
			await captura("02_f100_ida")
		# Despacio frente a la estación.
		if absf(x) < 15.0:
			encarar(q.f100.global_position + Vector3.UP)
	verificar(q.f100_estado == "" and not q.f100.visible, "f100: termina de pasar en %.1f s" % t)
	verificar(t > 25.0, "f100: pasa despacio: %.1f s" % t)
	verificar(q.vistos.has("f100_ida"), "f100: Nico la vio pasar")
	verificar(no_repite("f100_ida"), "f100: la ida no se repite")

	# Banquina: mirando el lugar no aparece; de espaldas sí. Se ve, deja de mirarla y ya no está.
	await poner(Vector3(-1.0, .02, -14.0), q.BANQUINA + Vector3.UP)
	verificar(not q.puede("banquina"), "banquina: mirando no aparece")
	await poner(Vector3(-1.0, .02, -14.0), Vector3(0, 1, 3))
	verificar(q.puede("banquina"), "banquina: de espaldas sí")
	disparar("banquina")
	verificar(q.f100_estado == "banquina" and not q._luz_f100.visible, "banquina: parada sin luces")
	await poner(Vector3(-1.0, .02, -14.0), q.BANQUINA + Vector3.UP)
	correr(2.0)
	verificar(q.vistos.has("banquina"), "banquina: Nico la ve")
	await captura("03_banquina")
	await poner(Vector3(-1.0, .02, -14.0), Vector3(0, 1, 3))
	correr(25.0)
	verificar(q.f100_estado == "" and not q.f100.visible, "banquina: ya no está")
	# Forzada otra vez desde el panel: si Nico se acerca, prende las luces y se va.
	q.forzar("banquina")
	q.paso(.01)
	q.espera = 1e9
	await poner(q.BANQUINA + Vector3(-9, .02, 2), q.BANQUINA + Vector3.UP)
	q.paso(.1)
	verificar(q.f100_estado == "se_va" and q._luz_f100.visible, "banquina: se va con las luces prendidas")
	correr(40.0)
	verificar(q.f100_estado == "", "banquina: se fue")

	# F-100 de vuelta: frena delante de Nico parado en la ruta y sigue cuando se corre.
	await poner(Vector3(20.0, .02, q.MANO_OESTE), Vector3(40.0, 1.0, q.MANO_OESTE))
	verificar(q.puede("f100_vuelta"), "f100: vuelve después de la banquina")
	disparar("f100_vuelta")
	correr(30.0)
	var distancia: float = q.f100.position.x - j.nico.position.x
	verificar(
		q.f100_estado == "vuelta" and distancia > 1.5 and distancia < 10.5,
		"f100: frena antes de Nico: %.1f m" % distancia
	)
	await captura("04_f100_frena")
	await poner(Vector3(20.0, .02, -18.0), q.f100.global_position + Vector3.UP)
	t = 0.0
	while q.f100_estado == "vuelta" and t < 60.0:
		q.paso(1.0 / 30.0)
		t += 1.0 / 30.0
		encarar(q.f100.global_position + Vector3.UP)
	verificar(q.f100_estado == "", "f100: sigue viaje")
	verificar(q.vistos.has("f100_vuelta") and dijo("inquietud.f100_vuelta"), "f100: la misma camioneta")

	# Luz del baño: hasta que Nico no la vio prendida no se apaga; mirándola tampoco.
	await poner(caja, mostrador)
	verificar(not q.puede("luz_bano"), "luz: sin haberla visto no")
	await poner(Vector3(10.3, .02, 2.2), q.APLIQUE)
	q.paso(.01)
	verificar(q._luz_vista, "luz: Nico la vio prendida")
	verificar(not q.puede("luz_bano"), "luz: mirándola no")
	await poner(caja, mostrador)
	verificar(q.puede("luz_bano"), "luz: desde la caja sí")
	disparar("luz_bano")
	verificar(q._luz.light_energy == 0.0 and not j.utileria.luces.bano.prendida, "luz: apagada con la tecla")
	await poner(Vector3(10.3, .02, 2.2), q.APLIQUE)
	q.paso(.01)
	hablar()
	verificar(dijo("inquietud.luz_bano"), "luz: Nico duda")
	await captura("05_luz_bano")
	await poner(caja, mostrador)
	correr(95.0, .5)
	verificar(
		not q.luz_apagada and q._luz.light_energy > 0.0 and j.utileria.luces.bano.prendida,
		"luz: sin mirarla vuelve a estar prendida"
	)
	verificar(no_repite("luz_bano"), "luz: no se repite")

	# Agua: desde el baño no; desde la caja se oye correr y para justo antes de que Nico llegue.
	await poner(Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43))
	verificar(not q.puede("agua"), "agua: adentro del baño no")
	await poner(caja, mostrador)
	verificar(q.puede("agua"), "agua: desde la caja sí")
	disparar("agua")
	verificar(q._agua.playing, "agua: corre")
	await poner(Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43))
	q.paso(.1)
	verificar(not q._agua.playing and is_equal_approx(j.edificio.chorro.scale.x, .009), "agua: al llegar ya no corre")
	hablar()
	verificar(dijo("inquietud.agua.cerrada"), "agua: la canilla estaba cerrada")
	verificar(no_repite("agua"), "agua: no se repite")

	# Cuaderno: adentro no; afuera, de espaldas al shop, aparece corrido. Al volver, Nico lo nota.
	var b: RigidBody3D = q._cuaderno
	var inicio: Vector3 = j.objetos._inicio[b].origin
	await poner(caja, mostrador)
	verificar(not q.puede("cuaderno"), "cuaderno: adentro no")
	await poner(Vector3(3.18, .02, -8.29), Vector3(3, 1.21, -10))
	verificar(q.puede("cuaderno"), "cuaderno: afuera, de espaldas, sí")
	disparar("cuaderno")
	await cuadros(10)
	verificar(b.global_position.distance_to(inicio) > .2, "cuaderno: cambió de lugar")
	verificar(b.global_position.y > .95, "cuaderno: sigue sobre el mostrador: %.2f" % b.global_position.y)
	await poner(Vector3(-1.4, .02, 3.5), b.global_position)
	q.paso(.01)
	hablar()
	verificar(dijo("inquietud.cuaderno"), "cuaderno: Nico lo nota")
	await captura("06_cuaderno")
	verificar(no_repite("cuaderno"), "cuaderno: no se repite")

	# Puerta del baño: mirándola no; desde la caja queda entreabierta y se cierra con E.
	var puerta: Dictionary = j.edificio.puertas.bano
	await poner(Vector3(10.03, .02, 2.05), q.PUERTA_BANO)
	verificar(not q.puede("puerta_bano"), "puerta: mirándola no")
	await poner(caja, mostrador)
	verificar(q.puede("puerta_bano"), "puerta: desde la caja sí")
	disparar("puerta_bano")
	verificar(puerta.abierta and puerta.hoja.position.x != 0.0, "puerta: entreabierta")
	await poner(Vector3(10.6, .02, 2.4), q.PUERTA_BANO)
	q.paso(.01)
	hablar()
	verificar(dijo("inquietud.puerta"), "puerta: Nico duda")
	await captura("07_puerta_bano")
	verificar(j.edificio.mover("bano", j.nico.position) == "madera", "puerta: se cierra con E")
	await esperar(.6)
	verificar(not puerta.abierta and is_zero_approx(puerta.hoja.position.x), "puerta: cerrada del todo")
	verificar(no_repite("puerta_bano"), "puerta: no se repite")

	# Ripio: afuera no; adentro, con el perro lejos del fondo, pasos detrás del local.
	await poner(Vector3(3.18, .02, -8.29), Vector3(3, 1.21, -10))
	verificar(not q.puede("ripio"), "ripio: afuera no")
	p.raiz.position = Vector3(-6.3, 0, -12.3)
	await poner(caja, mostrador)
	verificar(q.puede("ripio"), "ripio: adentro sí")
	disparar("ripio")
	correr(6.0)
	hablar()
	verificar(dijo("inquietud.ripio"), "ripio: Nico los oye")
	verificar(no_repite("ripio"), "ripio: no se repite")

	# Reflejo: solo mirando el paño desde adentro; se va en cuanto Nico se mueve.
	await poner(caja, mostrador)
	verificar(not q.puede("reflejo"), "reflejo: mirando el mostrador no")
	await poner(Vector3(2.2, .02, -1.6), q.PANO)
	verificar(q.puede("reflejo"), "reflejo: mirando el vidrio sí")
	disparar("reflejo")
	verificar(q._sombra.visible, "reflejo: alguien del otro lado")
	await captura("08_reflejo")
	j.nico.rotation.y += .3
	q.paso(.05)
	verificar(not q._sombra.visible, "reflejo: al moverse ya no está")
	correr(1.5)
	hablar()
	verificar(dijo("inquietud.reflejo"), "reflejo: tenía que ser mi reflejo")
	verificar(no_repite("reflejo"), "reflejo: no se repite")
	verificar(q.hechos.size() == q.EVENTOS.size(), "pasaron todos: %s" % [q.hechos.keys()])
	verificar(q.elegir() == "", "no queda nada para elegir")

	# Eco del libro de la gomería: con las dos pasadas vistas, la F-100 del libro es la de la ruta.
	j.lectura = "gom_libro"
	q.paso(.01)
	j.lectura = ""
	correr(1.0)
	hablar()
	verificar(dijo("inquietud.eco.libro"), "eco: el libro de la gomería")


# --- Cruces con la utilería, la F-100 parada de la lista y el camión de afueras ---


func cruces():
	q.espera = 1e9
	var u = j.utileria
	var caja := Vector3(-.16, .02, 3.72)
	var mostrador := Vector3(-.5, 1.27, 2.2)
	var tecla: Area3D = u.luces.bano.area

	# Luz: la tecla del baño gobierna también el aplique de afuera.
	u.luz("bano", false)
	verificar(q._luz.light_energy == 0.0, "luz: la tecla apaga el aplique de afuera")
	u.luz("bano", true)
	verificar(q._luz.light_energy > 0.0, "luz: la tecla prende el aplique de afuera")
	# Si Nico la apagó con la tecla, la inquietud no la «apaga» ni le hace dudar.
	q.dichos.erase("inquietud.luz_bano")
	q._luz_vista = true
	u.luz("bano", false)
	await poner(caja, mostrador)
	verificar(not q.puede("luz_bano"), "luz: apagada por Nico no se apaga otra vez")
	await poner(Vector3(10.3, .02, 2.2), q.APLIQUE)
	q.paso(.01)
	hablar()
	verificar(not dijo("inquietud.luz_bano"), "luz: Nico no duda de lo que apagó él")
	u.luz("bano", true)
	# Apagada por la inquietud: la tecla ofrece prenderla y la prende de verdad.
	await poner(caja, mostrador)
	verificar(q.puede("luz_bano"), "luz: prendida y sin mirar, se puede apagar")
	q.disparar("luz_bano")
	q.espera = 1e9
	verificar(j.rotulo(tecla) == Copy.t("utileria.luz.prender"), "luz: la tecla ofrece prenderla")
	j.usar(tecla)
	q.paso(.01)
	verificar(u.luces.bano.prendida and q._luz.light_energy > 0.0, "luz: la tecla prende lo que apagó la inquietud")
	verificar(not q.luz_apagada, "luz: la inquietud se entera de que Nico la prendió")
	await poner(Vector3(10.3, .02, 2.2), q.APLIQUE)
	q.paso(.01)
	hablar()
	verificar(not dijo("inquietud.luz_bano"), "luz: prendida por Nico, no duda")
	# Con la puerta del baño abierta y a la vista, no se apaga: se vería el baño quedar a oscuras.
	Escenas.abrir(j, "bano")
	await poner(Vector3(10.6, .02, 6.5), Vector3(11.2, .4, -1.5))
	verificar(not q.puede("luz_bano"), "luz: con la puerta abierta a la vista no")
	j.edificio.mover("bano", Vector3(10.6, 0, 6.5))
	await esperar(.6)

	# Agua: con la canilla abierta por Nico no hay agua «de la nada».
	u.canilla = "cerrada"
	await poner(Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43))
	j.usar(lavabo())
	verificar(u.canilla == "abierta", "agua: Nico abre la canilla")
	verificar(
		j.edificio.chorro.scale.is_equal_approx(j.edificio.CHORRO_ABIERTO), "agua: el chorro abierto es un hilo de agua"
	)
	await poner(caja, mostrador)
	verificar(not q.puede("agua"), "agua: con la canilla abierta no")
	await poner(Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43))
	j.usar(lavabo())
	verificar(u.canilla == "cerrada" and not j.edificio.chorro.visible, "agua: Nico la cierra")
	# Cerrada bien: el agua corre y, al llegar, Nico no dice que goteaba.
	q.dichos.erase("inquietud.agua")
	q.dichos.erase("inquietud.agua.cerrada")
	await poner(caja, mostrador)
	verificar(q.puede("agua"), "agua: cerrada, desde la caja sí")
	q.disparar("agua")
	q.espera = 1e9
	await poner(Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43))
	q.paso(.1)
	verificar(not j.edificio.chorro.visible, "agua: cerrada bien, el chorro no queda a la vista")
	verificar(j.edificio.chorro.scale.is_equal_approx(j.edificio.CHORRO_GOTA), "agua: el chorro vuelve a su tamaño")
	correr(1.0)
	hablar()
	verificar(j.hud.texto.text == Copy.t("inquietud.agua.cerrada_bien"), "agua: Nico no miente: " + j.hud.texto.text)

	# Puerta: si Nico la cerró y la volvió a abrir, no duda de cómo estaba.
	var puerta: Dictionary = j.edificio.puertas.bano
	q.dichos.erase("inquietud.puerta")
	await poner(caja, mostrador)
	q.disparar("puerta_bano")
	q.espera = 1e9
	var lejos := Vector3(10.6, 0, 6.5)
	j.edificio.mover("bano", lejos)
	await esperar(.6)
	j.edificio.mover("bano", lejos)
	await esperar(.6)
	await poner(Vector3(10.6, .02, 2.4), q.PUERTA_BANO)
	q.paso(.01)
	hablar()
	verificar(not dijo("inquietud.puerta"), "puerta: abierta por Nico, no duda")
	j.edificio.mover("bano", lejos)
	await esperar(.6)

	# F-100: es sólida en la ruta y la parada de la lista se va de la banquina mientras anda.
	var parada: Node3D = j.tareas.camioneta
	parada.show()
	await poner(Vector3(5.0, .02, -8.0), Vector3(5, 1, 3))
	await cuadros(2)
	verificar(u._camioneta_cuerpo.collision_layer == 1, "parada: la F-100 de la lista es sólida")
	verificar(q._parada_libre(), "parada: de espaldas puede irse")
	q._arrancar("ida")
	q.paso(1.0 / 30.0)
	q.paso(1.0 / 30.0)
	verificar(not parada.visible, "parada: mientras pasa, la de la banquina no está")
	verificar(q._cuerpo.collision_layer == 1, "f100: sólida en la ruta")
	verificar(j.sonido._traffic_wait >= 20.0, "f100: el camión espera")
	# Frenada por Nico parado en la ruta, el camión sigue esperando.
	q.f100.position.x = -20.0
	await poner(Vector3(-12.0, .02, q.MANO_ESTE), Vector3(-30.0, 1.0, q.MANO_ESTE))
	j.sonido._traffic_wait = 0.0
	correr(5.0)
	verificar(q.f100_estado == "ida" and j.sonido._traffic_wait > 0.0, "f100: frenada, el camión no la atraviesa")
	# Nico no la atraviesa caminando: el cuerpo choca.
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var rayo := PhysicsRayQueryParameters3D.create(
		q.f100.global_position + Vector3(0, 1, 4), q.f100.global_position + Vector3(0, 1, 0), 1
	)
	var choque: Dictionary = espacio.intersect_ray(rayo)
	verificar(not choque.is_empty() and choque.collider == q._cuerpo, "f100: la caja de la camioneta choca")
	# Llega el cierre: se va en cuanto Nico no la mira y la parada vuelve a su lugar.
	h.etapa = "cierre"
	await poner(Vector3(5.0, .02, -8.0), Vector3(5, 1, 3))
	q.paso(.1)
	q.paso(.1)
	verificar(q.f100_estado == "" and not q.f100.visible, "f100: fuera de la hora muerta, se va sin que la miren")
	verificar(q._cuerpo.collision_layer == 0, "f100: guardada, no choca")
	verificar(parada.visible, "parada: vuelve a la banquina sin que la miren")
	# El camionero en la ventanilla señala la parada: la que anda se va y la parada vuelve.
	h.etapa = "tareas"
	q._arrancar("ida")
	q.paso(.1)
	verificar(not parada.visible, "camionero: con la F-100 en la ruta, la parada no está")
	h.cliente = "espera"
	q.paso(.1)
	q.paso(.1)
	verificar(q.f100_estado == "" and parada.visible, "camionero: la parada está cuando la señala")
	h.cliente = "listo"
	# Mirando la parada, la F-100 de la ruta no arranca: serían dos.
	await poner(Vector3(-20.0, .02, -12.0), parada.global_position + Vector3.UP)
	verificar(not q._ruta_libre(), "f100: con la parada a la vista no pasa")
	verificar(not q.puede("banquina"), "banquina: con la parada a la vista no")
	j.sonido._traffic_wait = 1e9
	await poner(caja, mostrador)


func lavabo() -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == "lavabo":
			return a
	return null


# --- Guardado: lo que pasó y lo que se vio cruza a las 03:12 ---


func guardado():
	var hechos: Array = q.hechos.keys()
	var vistos: Array = q.vistos.keys()
	h.ensayo = false
	h.partida = "user://prueba_inquietud.cfg"
	h.guardar()
	q.reiniciar()
	q._prender(false)
	q.forzar("f100_ida")
	q._forzados.clear()
	q._arrancar("ida")
	h.tarde()
	await cuadros(2)
	verificar(h.etapa == "partida", "retoma a las 03:12")
	verificar(q.hechos.keys().size() == hechos.size(), "guardado: lo que pasó: %s" % [q.hechos.keys()])
	for id in vistos:
		verificar(q.vistos.has(id), "guardado: lo que se vio: " + id)
	verificar(not q.f100.visible and not q.luz_apagada, "guardado: nada queda en marcha")
	# Desde las 03:12 no pasa nada nuevo, pero lo visto vuelve: las manos en el vidrio.
	q.espera = 0.0
	await poner(Vector3(2.4, .02, -2.0), q.PANO)
	j.hud.tiempo = 0.0
	correr(2.0)
	hablar()
	verificar(dijo("inquietud.eco.manos"), "eco: las manos en el vidrio")
	# Un guardado de la 0.8 no tiene inquietud: nada pasó todavía.
	var viejo := ConfigFile.new()
	viejo.load(h.partida)
	viejo.erase_section_key("noche", "inquietud")
	viejo.save(h.partida)
	h.tarde()
	await cuadros(2)
	verificar(q.hechos.is_empty() and q.vistos.is_empty(), "guardado viejo: nada pasó")
	# El punto de reanudación en memoria (saltos del panel) también la lleva.
	q.restaurar({"hechos": ["radio", "cuaderno"], "vistos": ["reflejo"]})
	h.ensayo = true
	h.guardar()
	q.reiniciar()
	h.tarde()
	await cuadros(2)
	verificar(q.hechos.has("radio") and q.hechos.has("cuaderno") and q.vistos.has("reflejo"), "ensayo: cruza la hora")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://prueba_inquietud.cfg"))


## Con el canal de efectos lleno de golpes, el ripio de la hora muerta (5 s, una vez por partida) no
## se corta para hacer lugar: se corta un golpe.
func pool():
	var s = j.sonido
	var ripio: AudioStreamPlayer3D = s.play_fx("inq_ripio", Vector3(0, .2, 5.9))
	for i in s.VOCES.Efectos + 4:
		s.golpe("lata", Vector3(0, 1, 0), 3.0)
	await cuadros(1)
	verificar(ripio.stream == s._clip("inq_ripio"), "pool: un golpe le sacó la fuente al ripio")
	verificar(ripio.playing, "pool: con el canal lleno se cortó el ripio")
	ripio.stop()
