extends "res://pruebas/arnes_persecucion.gd"
## El sábado jugado con ventana por un guion automático, y la medición de sus vistas. NO lo juega una
## persona: aprieta las mismas teclas (Input.parse_input_event) y guarda cuadros de la ventana del juego
## (nunca del escritorio) en los momentos del guion. Sirve para ver lo que una prueba sin ventana no ve:
## los planos fijos de los finales, las tarjetas, la linterna en el piso, el Nokio.
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/recorrido_sabado.gd -- --final entrega|huida
##     [--desde sab_turno|sab_apagon|sab_estacion|sab_deposito|sab_sendero|sab_tajamar|sab_final]
##     [--perfil enfrenta|evade|mixto] [--negar] [--calidad Alta|Baja] [--salida <carpeta>]
## Con --fixed-fps el reloj del juego avanza un paso por cuadro: corre más rápido que un reloj de pared y
## mide lo mismo. Las capturas quedan en <salida>/<final>/NN_<momento>.png, con resumen.txt.
##
## Medición (sin --fixed-fps y sin vsync):
##   … --script res://medicion/recorrido_sabado.gd -- --medir [--calidad Baja] [--csv <ruta>] [--segundos 6]
## Vistas: `apagon_shop` (la caja en el apagón, las dos linternas adentro, la de Julián barriendo),
## `apagon_playon` (desde la ventanilla, con la linterna cruzando la ruta), `apagon_deposito`, `sendero` y `tajamar`, con el sábado puesto como va a esa altura
## (el vidrio roto, los armarios, Camila en la pasarela) y la linterna de Julián como la lleva la arena
## (sin sombra adentro del salón; con sombra en el depósito y afuera). La mano de Julián da una vuelta por
## nodos de su grafo mientras se mide: el sigilo no corre, para que la vista sea siempre la misma.
## Sale con código 1 si una vista pasa su tope. Con --entradas mide antes el peor cuadro al entrar a cada
## arena con los ánimos del sábado ya recorridos (lo que hace la carga del día detrás de su placa).
const Ruta = preload("res://medicion/dias_dev.gd")
const ID := "hombre"
## [p95 ms, llamadas de dibujo, peor cuadro ms] (técnico §4.1).
const TOPES := {
	"apagon_shop": [10.0, 800, 40.0],
	"apagon_playon": [10.0, 600, 40.0],
	"apagon_deposito": [10.0, 600, 40.0],
	"sendero": [10.0, 600, 40.0],
	"tajamar": [10.0, 600, 40.0],
}
## [vista, arena, segundos de persecución antes de medir, desde, hacia, la vuelta de Julián (nodos)]
const VISTAS := [
	[
		"apagon_shop",
		0,
		62.0,
		Vector3(-.2, 1.7, 4.2),
		Vector3(0, 1.0, -4),
		["frente_e", "este_m", "medio_e", "frente_o"]
	],
	# El playón como se lo ve esa noche: desde la ventanilla, con la linterna cruzando la ruta hacia la puerta.
	[
		"apagon_playon",
		0,
		20.0,
		Vector3(1.44, 1.7, -2.46),
		Vector3(-3.0, 1.1, -16.0),
		[Vector3(-7.4, 0, -24.8), Vector3(-1.0, 0, -11.0), Vector3(0, 0, -4.95), Vector3(-1.0, 0, -11.0)]
	],
	["apagon_deposito", 1, 56.0, Vector3(6.4, 1.7, 1.9), Vector3(7.9, 1.1, 3.6), ["medio", "armarios", "medio"]],
	["sendero", 2, 16.0, Vector3(1.4, 1.6, 18.6), Vector3(-9.0, 1.1, 27.0), ["s15", "bif", "s28", "bif"]],
	["tajamar", 3, 20.0, Vector3(-43.0, 1.6, 52.4), Vector3(-54.0, .4, 46.0), ["d1", "playa", "pie", "playa"]],
]
var final_pedido := "entrega"
var desde := "sab_turno"
var perfil := "enfrenta"
var negar := false
var salida := "../capturas/4.0/sabado"
var calidad := ""
var n_captura := 0
var resumen: PackedStringArray = []
var _t0 := 0
var _sim := 0.0
# Medición.
var csv := ""
var segundos := 6.0
var filas := []
var excedidos := []
var _mira := []
var _vista_rid: RID


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func probar():
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	process_frame.connect(_despausar)
	final_pedido = _arg("--final", "entrega")
	desde = _arg("--desde", "sab_turno")
	perfil = _arg("--perfil", "enfrenta")
	negar = "--negar" in OS.get_cmdline_user_args()
	calidad = _arg("--calidad", "")
	csv = _arg("--csv", "")
	segundos = float(_arg("--segundos", "6"))
	salida = _arg("--salida", salida).path_join(final_pedido)
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.physics_ticks_per_second = roundi(1.0 / DTP)
	await escena()
	if calidad != "":
		j.ajustes.calidad(calidad)
	await campana(j, false, true)
	p = j.persecucion
	if "--medir" in OS.get_cmdline_user_args():
		await medicion()
		return
	DirAccess.make_dir_recursive_absolute(salida)
	# Como lo ve quien juega: las charlas se escriben, los planos se ruedan, los fundidos duran.
	j.ui.instantaneo = false
	_t0 = Time.get_ticks_msec()
	await recorrer()
	anotar("FIN %s · final=%s · errores=%d" % [final_pedido, d.final, fallos])
	var archivo := FileAccess.open(salida.path_join("resumen.txt"), FileAccess.WRITE)
	archivo.store_string("\n".join(resumen) + "\n")
	archivo.close()
	p.limpiar()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("RECORRIDO SABADO | final=", d.final, " capturas=", n_captura, " errores=", fallos)
	quit(1 if fallos or d.final != final_pedido else 0)


# --- Jugar con ventana --------------------------------------------------------------


func anotar(linea: String):
	var texto := "%s  %s" % [mmss(_sim), linea]
	resumen.append(texto)
	print("  ", texto)


## Un paso del juego y un cuadro dibujado.
func cuadro(orden: Dictionary = {}):
	mandar(orden)
	j.tick(DTP)
	_sim += DTP
	await process_frame


func esperar_s(s: float, orden: Dictionary = {}):
	for n in ceili(s / DTP):
		await cuadro(orden)


func hasta_que(condicion: Callable, tope := 60.0, orden: Dictionary = {}) -> bool:
	var t := 0.0
	while t < tope and not condicion.call():
		await cuadro(orden)
		t += DTP
	return condicion.call()


## Un cuadro de la ventana del juego (con su interfaz), nunca del escritorio.
func capturar(nombre: String):
	await RenderingServer.frame_post_draw
	n_captura += 1
	var img: Image = root.get_texture().get_image()
	var ruta := salida.path_join("%02d_%s.png" % [n_captura, nombre])
	img.save_png(ruta)
	anotar("captura %02d_%s" % [n_captura, nombre])


func pulsar(k: Key):
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = apretada
		Input.parse_input_event(e)
		Input.flush_buffered_events()


## Se para en un lugar mirando algo, como quien llega caminando hasta ahí, y lo usa.
func usar_en(pie: Vector3, zona_id: String) -> bool:
	soltar_teclas()
	j.nico.position = pie
	j.nico.velocity = Vector3.ZERO
	var zona: Area3D
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == zona_id and a.is_inside_tree() and a.collision_layer != 0:
			zona = a
	if zona == null:
		ver(false, "no hay zona " + zona_id)
		return false
	var centro: Vector3 = zona.global_position
	if zona.get_child_count() > 0 and zona.get_child(0) is CollisionShape3D:
		centro = zona.get_child(0).global_position
	mirar(centro)
	await cuadro()
	await cuadro()
	ver(j.blanco == zona, "Nico mira «%s» (%s)" % [zona_id, j.blanco])
	pulsar(j.nico.acciones.usar)
	await cuadro()
	return true


## Pasa las charlas como quien lee: espera que termine de escribirse y contesta con ese número.
func contestar(nodo: String, numero := 1, captura := "") -> bool:
	if not await hasta_que(func(): return j.ui.modo == "dialogo" and h.pendiente == "d/" + nodo, 30.0):
		ver(false, "no llegó la charla " + nodo)
		return false
	await hasta_que(func(): return not j.ui.escribiendo and j.ui.gracia <= 0.0, 20.0)
	await esperar_s(1.6 if j.ui.opciones.size() > 1 else .5)
	if captura != "":
		await capturar(captura)
	pulsar(KEY_1 + numero - 1)
	await cuadro()
	return true


func recorrer():
	var orden_tramos := [
		"sab_turno", "sab_apagon", "sab_estacion", "sab_deposito", "sab_sendero", "sab_tajamar", "sab_final"
	]
	var arranque := orden_tramos.find(desde)
	saltar(Ruta.fila(desde), perfil)
	if perfil == "evade":
		# El jueves lo tiró: quedó al pie del paredón.
		d.datos["celular_cami_donde"] = "tajamar"
		j.tajamar.reponer(d.datos)
	j.celular.prender("guion")
	anotar("empieza en %s con el perfil %s (enfrenta %d)" % [desde, perfil, d.conciencia.enfrenta()])
	if arranque <= 0:
		await turno()
	if arranque <= 1:
		await apagon()
	if arranque <= 5:
		await persecucion()
	await eleccion()
	if final_pedido == "huida":
		await huir()
	else:
		await entregarse()


func turno():
	await esperar_s(1.0)
	await capturar("llegada")
	await usar_en(Vector3(9.3, .05, 5.3), "vec_tito")
	await contestar("tito", 1, "tito_gomas")
	await contestar("tito_debes", 1, "tito_debes")
	ver(d.paso == "nota", "Tito se va y queda la nota")
	await esperar_s(1.5)
	await usar_en(Vector3(-.2, .05, 3.6), "sab_nota")
	await esperar_s(.8)
	await capturar("nota_de_sergio")
	pulsar(j.nico.acciones.usar)
	await esperar_s(.5)
	ver(await hasta_que(func(): return d.bandeja.estado("mama_sabado") != "", 12.0), "llega el pasaje")
	j.celular.presentar("mama_sabado", "leer")
	await esperar_s(.6)
	await capturar("sms_pasaje")
	d.bandeja.responder("mama_sabado", 0)
	j.cerrar()
	ver(await hasta_que(func(): return d.paso == "familia", 60.0), "la familia")
	ver(await hasta_que(func(): return d.elenco.estado == "espera", 60.0), "la rural llega al surtidor")
	await usar_en(Vector3(4.0, .05, -5.6), "cliente")
	await capturar("la_familia")
	ver(await hasta_que(func(): return d.paso == "calla", 90.0), "siguen viaje")
	j.nico.position = Vector3(1.4, .05, -2.5)
	mirar(Vector3(-51.4, 1.0, -36.6))
	ver(await hasta_que(func(): return d.fase == "sab_apagon", 60.0), "se corta la luz")


func apagon():
	await esperar_s(1.5)
	await capturar("apagon")
	ver(await hasta_que(func(): return d.paso == "irma", 20.0), "doña Irma")
	await esperar_s(1.6)
	await capturar("irma_grita")
	ver(await hasta_que(func(): return d.paso == "generador", 30.0), "el generador")
	j.nico.position = Vector3(10.2, .05, 7.2)
	mirar(j.generador.CASILLA + Vector3.UP)
	await esperar_s(.5)
	j.generador.puerta = true
	j.generador.nafta = true
	j.generador.accion("generador_piola")
	await esperar_s(.6)
	await capturar("generador_sin_capuchon")
	ver(await hasta_que(func(): return d.paso == "fijo" and d.llamadas.sonando == "fijo_sabado", 90.0), "suena el fijo")
	await usar_en(Vector3(1.11, .05, 3.7), "fijo")
	await contestar("fijo", 1, "fijo_julian")
	await contestar("fijo_dos", 2 if perfil == "evade" else 1, "fijo_pregunta")
	if j.ui.modo == "dialogo" or await hasta_que(func(): return j.ui.modo == "dialogo", 1.0):
		await contestar("fijo_fin", 1)
	ver(d.paso == "cruza", "cuelga: cruza")
	j.nico.position = Vector3(1.44, .05, -2.46)
	mirar(Vector3(-7.4, 1.1, -24.8))
	await hasta_que(func(): return p.foco_suelto(), 6.0)
	await esperar_s(2.5)
	await capturar("la_linterna_cruza")
	ver(await hasta_que(func(): return d.fase == "sab_estacion", 20.0), "empieza la persecución")


## La persecución la juega «el sigiloso» de prueba_persecucion: la llave, el pasillo del medio, la
## cerradura con Julián lejos, el pasador, la mata de la bifurcación y el pajonal.
func persecucion():
	d.datos.linterna = "tiene"
	d.datos.linterna_pilas = 1.0
	_destino = Vector3.INF
	_ruta = []
	var arena := -1
	var hitos := {}
	var tope := 800.0
	while not p.terminada and tope > 0.0:
		if p.arena != arena:
			arena = p.arena
			_destino = Vector3.INF
			anotar("arena %s" % Arenas.ARENAS[arena].id)
			await esperar_s(.7)
			await capturar("arena_" + Arenas.ARENAS[arena].id)
		if arena == 0 and not hitos.has("vidrio") and j.edificio.vidrio_roto():
			hitos.vidrio = true
			anotar("rompe el vidrio bajo y entra")
			await esperar_s(2.0, ordenar("sigiloso"))
			await capturar("julian_adentro")
		if arena == 1 and not hitos.has("revela") and p.revelaciones > 0:
			hitos.revela = true
			await esperar_s(3.4, ordenar("sigiloso"))
			var guardada: float = j.nico.rotation.y
			mirar(Vector3(7.5, 1.3, 3.55))
			await cuadro()
			await capturar("la_revelacion")
			j.nico.rotation.y = guardada
		if arena == 3 and not hitos.has("pasarela") and p.t_arena > 24.0:
			hitos.pasarela = true
			soltar_teclas()
			mirar(Vector3(-45.4, 2.2, 46.4))
			await cuadro()
			await cuadro()
			await capturar("camila_en_la_pasarela")
		await cuadro(ordenar("sigiloso"))
		tope -= DTP
	soltar_teclas()
	anotar("captura a los %s de persecución · agarres %d · desalojos %d" % [mmss(p.reloj), p.agarres, p.desalojos])
	ver(p.terminada and p.revelaciones == 1 and p.capturas == 1, "la revelación y la captura, una vez")


func eleccion():
	if desde == "sab_final":
		# El salto deja la pregunta puesta: la captura ya pasó.
		await esperar_s(1.2)
	else:
		await contestar("captura", 1, "captura_la_foto")
	ver(await hasta_que(func(): return j.ui.modo == "dialogo" and h.pendiente == "d/eleccion", 6.0), "la pregunta")
	await hasta_que(func(): return not j.ui.escribiendo, 10.0)
	await capturar("la_pregunta")
	# Quien viene apretando la tecla de usar no elige sin leer.
	pulsar(j.nico.acciones.usar)
	pulsar(KEY_1)
	await cuadro()
	ver(d.paso == "eleccion", "un toque en la gracia no elige")
	if negar:
		await contestar("eleccion", 2)
		await contestar("negar", 1, "negar_mirame")
		if d.decision("celular_cami") == "tiro":
			await contestar("negar_telefono", 1, "el_telefono_en_el_agua")
		ver(
			await hasta_que(func(): return j.ui.modo == "dialogo" and h.pendiente == "d/eleccion", 6.0),
			"vuelve la pregunta"
		)
		await hasta_que(func(): return not j.ui.escribiendo and j.ui.gracia <= 0.0, 10.0)
		await capturar("la_pregunta_con_negar_tachada")
	# Sin entrada no hay final: se lo deja esperar una vuelta.
	await esperar_s(41.0)
	ver(d.final == "" and d.paso == "eleccion", "sin entrada no hay final")
	await hasta_que(func(): return not j.ui.escribiendo, 10.0)
	await capturar("julian_espera")
	await contestar("eleccion", 3 if final_pedido == "huida" else 1)
	ver(d.paso == final_pedido, "eligió %s" % final_pedido)
	anotar("elige %s" % final_pedido)


func entregarse():
	await contestar("e_viva", 1, "esta_viva")
	ver(await hasta_que(func(): return j.ui.modo == "dialogo" and h.pendiente == "d/e_que", 10.0), "«¿Qué le hiciste?»")
	await hasta_que(func(): return not j.ui.escribiendo, 10.0)
	await esperar_s(1.6)
	await capturar("la_confesion_y_sus_tachadas")
	if j.finales.ofrecidas.size() > 4:
		await contestar("e_que", 5)
		await contestar("e_telefono", 1, "el_telefono_como_prueba")
	# Dice lo más que puede decir.
	var frase := "callar"
	for fila in j.finales.confesion():
		if fila[2] and fila[0] in ["mate", "irse"]:
			frase = fila[0]
			break
	await contestar("e_que", j.finales.ofrecidas.find(frase) + 1)
	anotar("confiesa «%s»" % frase)
	await contestar("e_julian", 1, "julian_contesta")
	await contestar("e_caminar", 1)
	for id in ["sendero_arriba", "tala", "claro"]:
		ver(await hasta_que(func(): return j.plano_final.rodando and j.plano_final.id == id, 12.0), "el plano " + id)
		await esperar_s(3.2)
		await capturar("plano_" + id)
		if id == "claro":
			pulsar(j.nico.acciones.usar)
			await esperar_s(.6)
			await capturar("no_la_toques")
			await hasta_que(func(): return j.plano_final.t > 10.6, 12.0)
			await capturar("el_resplandor_azul")
	await tarjetas_y_cierre(["entrega"])


func huir():
	ver(await hasta_que(func(): return j.ui.modo == "plano" and j.finales.etapa == "golpes", 4.0), "se ofrece «Pegar»")
	await esperar_s(.4)
	await capturar("la_mano_en_la_linterna")
	for n in 3:
		pulsar(j.nico.acciones.usar)
		await esperar_s(.3)
		await capturar("golpe_%d" % (n + 1))
		await esperar_s(1.6)
		ver(j.finales.golpes == n + 1, "golpe %d" % (n + 1))
		if n == 0:
			# Entre golpe y golpe espera lo que haga falta.
			await esperar_s(4.0)
			ver(d.final == "" and j.finales.golpes == 1, "no pega solo")
	await esperar_s(3.0)
	await capturar("el_silencio_y_el_agua")
	for id in ["claro_vacio", "auto_gris"]:
		ver(await hasta_que(func(): return j.plano_final.rodando and j.plano_final.id == id, 20.0), "el plano " + id)
		await esperar_s(2.4)
		await capturar("plano_" + id)
	pulsar(j.nico.acciones.usar)
	ver(
		await hasta_que(func(): return j.plano_final.rodando and j.plano_final.id == "huida", 12.0),
		"el plano de la ruta"
	)
	await esperar_s(3.0)
	await capturar("plano_ruta_de_noche")
	await hasta_que(func(): return j.plano_final.t > 13.4, 20.0)
	await capturar("mama_llamando")
	await tarjetas_y_cierre([])


## Las tarjetas (cada una, una captura), el amanecer con el Nokio en ENTREGARSE y la pantalla de cierre.
func tarjetas_y_cierre(planos: Array):
	var vistas := 0
	var sms := 0
	var tope := 400.0
	var amanecer := false
	while d.final == "" and tope > 0.0:
		await cuadro()
		tope -= DTP
		if j.ui.modo == "corte" and j.finales.tarjetas.size() > vistas:
			vistas = j.finales.tarjetas.size()
			await esperar_s(1.2)
			await capturar("tarjeta_%02d" % vistas)
			await esperar_s(1.5)
			pulsar(j.nico.acciones.usar)
		if "entrega" in planos and j.plano_final.rodando and j.plano_final.id == "entrega":
			if not amanecer and j.plano_final.t > 3.5:
				amanecer = true
				await capturar("plano_amanecer")
			if j.lectura == "sms" and sms < 2 and j.celular.actual != "":
				sms += 1
				await esperar_s(1.0)
				await capturar("sms_final_%d" % sms)
				await esperar_s(1.5)
				pulsar(j.nico.acciones.usar)
				await esperar_s(.8)
	anotar("tarjetas: %s" % ", ".join(j.finales.tarjetas))
	ver(d.final == final_pedido, "la partida termina en %s (%s)" % [final_pedido, d.final])
	await esperar_s(1.5)
	await capturar("pantalla_de_cierre")
	ver(j.ui.modo == "final", "la pantalla de cierre")
	pulsar(KEY_DOWN)
	pulsar(j.nico.acciones.usar)
	await esperar_s(1.5)
	ver(j.ui.modo == "regional", "abre el diario desde el cierre")
	await capturar("diario_opcional")
	pulsar(j.nico.acciones.usar)
	await esperar_s(.5)
	ver(j.ui.modo == "final", "vuelve del diario")


# --- Medir las vistas del sábado ------------------------------------------------------


func camara(de: Vector3, hacia_donde: Vector3):
	var n = j.nico
	n.position = Vector3(de.x, 0, de.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * de.y
	var rumbo: Vector3 = hacia_donde - de
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


## Julián y su linterna en la fracción `f` de la vuelta, barriendo hacia donde mira Nico.
func llevar(nodos: Array, f: float):
	var a: Dictionary = Arenas.ARENAS[p.arena]
	var k := nodos.size()
	var tramo := fposmod(f, 1.0) * k
	var desde_n: Vector3 = _punto(a, nodos[int(tramo) % k])
	var hasta_n: Vector3 = _punto(a, nodos[(int(tramo) + 1) % k])
	var pie: Vector3 = desde_n.lerp(hasta_n, tramo - floorf(tramo))
	var actor = j.gente._actores[ID]
	actor.raiz.show()
	actor.raiz.position = pie
	var hacia_nico: Vector3 = _mira[0] - pie
	hacia_nico.y = 0
	actor.raiz.rotation.y = atan2(hacia_nico.x, hacia_nico.z)
	var origen: Vector3 = pie + Vector3.UP * 1.08
	var giro := sin(f * TAU * 5.0) * .8
	var objetivo: Vector3 = origen + hacia_nico.normalized().rotated(Vector3.UP, giro) * 5.0 + Vector3.DOWN * .4
	p._mano.look_at_from_position(origen, objetivo)
	p.foco.show()


## Un punto de la vuelta: un nodo del grafo de la arena o un lugar del mundo.
func _punto(a: Dictionary, donde) -> Vector3:
	return donde if donde is Vector3 else a.nodos[donde]


func medicion():
	_vista_rid = j.vista.get_viewport_rid()
	j.hud.hide()
	print("  calidad %s · sombras permitidas %s" % [j.ajustes.valores.calidad, str(p._sombras())])
	if "--entradas" in OS.get_cmdline_user_args():
		await entradas()
	for v: Array in VISTAS:
		await vista(v)
	if csv != "":
		var archivo := FileAccess.open(csv, FileAccess.WRITE)
		var columnas: Array = filas[0].keys()
		archivo.store_line(",".join(columnas))
		for f in filas:
			var celdas := PackedStringArray()
			for c in columnas:
				celdas.append(str(f[c]))
			archivo.store_line(",".join(celdas))
		archivo.close()
		print("  csv ", csv)
	p.limpiar()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("SABADO VISTAS OK" if excedidos.is_empty() else "SABADO VISTAS EXCEDIDAS: " + ", ".join(excedidos))
	quit(0 if excedidos.is_empty() else 1)


## El peor cuadro al entrar a cada arena y al final, con los ánimos del sábado ya recorridos como detrás
## de la placa del día (cercania.recorrer_dia): lo que tiraría en una partida, no en un salto del panel.
func entradas():
	var hecho: bool = await j.cercania.recorrer_dia(4)
	print("  ánimos del sábado recorridos: %s" % str(hecho))
	for tramo in ["sab_apagon", "sab_estacion", "sab_deposito", "sab_sendero", "sab_tajamar", "sab_final"]:
		saltar(Ruta.fila(tramo), "enfrenta")
		var peor := 0.0
		var antes := Time.get_ticks_usec()
		for n in 60:
			j.tick(DTP)
			await process_frame
			var ahora := Time.get_ticks_usec()
			peor = maxf(peor, (ahora - antes) / 1000.0)
			antes = ahora
		(
			filas
			. append(
				{
					"vista": "entrada " + tramo,
					"calidad": j.ajustes.valores.calidad,
					"tramo": tramo,
					"segundos": 2.0,
					"ms": 0.0,
					"p95": 0.0,
					"peor": snappedf(peor, .001),
					"llamadas": 0.0,
					"llamadas_max": 0,
					"luces": 0,
					"sombras": 0,
					"previa_peor": 0.0,
				}
			)
		)
		print("  entrada %-13s peor cuadro %.1f ms" % [tramo, peor])
	p.limpiar()


func vista(v: Array):
	saltar(Ruta.fila(Arenas.ARENAS[v[1]].tramo), "enfrenta")
	# La linterna grande de Nico, prendida: son las dos adentro.
	d.datos.linterna = "tiene"
	d.datos.linterna_pilas = 1.0
	j.linterna.reponer(d.datos)
	j.objetos.agarrar(j.linterna.cuerpo)
	j.linterna.prender(true)
	# La persecución hasta el momento de la vista, con Nico escondido; después se la deja quieta.
	var refugio: Vector3 = REFUGIOS[v[1]]
	for n in ceili(float(v[2]) / DTP):
		j.nico.position = Vector3(refugio.x, j.nico.position.y, refugio.z)
		apretar(j.nico.tecla_agacharse(), true)
		j.tick(DTP)
	soltar_teclas()
	j.nico._bajar = 0.0
	_mira = [v[3], v[4]]
	camara(v[3], v[4])
	# Lo que Nico lleva en la mano llega con él.
	for n in 4:
		j.tick(DTP)
		camara(v[3], v[4])
	var sostener := func(): camara(_mira[0], _mira[1])
	process_frame.connect(sostener)
	llevar(v[5], 0.0)
	for n in 40:
		await process_frame
	var fila: Dictionary = await medir(v[0], v[5])
	process_frame.disconnect(sostener)
	filas.append(fila)
	var tope: Array = TOPES[v[0]]
	var pasa: bool = fila.p95 <= tope[0] and fila.llamadas_max <= tope[1] and fila.peor <= tope[2]
	if not pasa:
		excedidos.append(v[0])
	print(
		(
			"  %-16s p95 %.2f ms · llamadas %.0f (máx %d, tope %d) · peor %.1f ms · luces %d, con sombra %d%s"
			% [
				v[0],
				fila.p95,
				fila.llamadas,
				fila.llamadas_max,
				tope[1],
				fila.peor,
				fila.luces,
				fila.sombras,
				"" if pasa else "  EXCEDIDA"
			]
		)
	)
	var carpeta := csv.get_base_dir() if csv != "" else ""
	if carpeta != "":
		llevar(v[5], .1)
		await process_frame
		await RenderingServer.frame_post_draw
		j.vista.get_texture().get_image().save_png(
			"%s/sabado_%s_%s.png" % [carpeta, v[0], str(j.ajustes.valores.calidad).to_lower()]
		)
	p.limpiar()


## Una vuelta rápida (lo que tira ahí es compilación) y después `segundos` con Julián dando otra.
func medir(nombre: String, nodos: Array) -> Dictionary:
	var antes := Time.get_ticks_usec()
	var t0 := antes
	var previo := 0.0
	while Time.get_ticks_usec() - t0 < 2e6:
		llevar(nodos, (Time.get_ticks_usec() - t0) / 2e6)
		await process_frame
		var ahora := Time.get_ticks_usec()
		previo = maxf(previo, (ahora - antes) / 1000.0)
		antes = ahora
	var tiempos := PackedFloat64Array()
	var llamadas := 0.0
	var tope := 0
	antes = Time.get_ticks_usec()
	t0 = antes
	while Time.get_ticks_usec() - t0 < segundos * 1e6:
		llevar(nodos, (Time.get_ticks_usec() - t0) / (segundos * 1e6))
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		var k: int = RenderingServer.viewport_get_render_info(
			_vista_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
		llamadas += k
		tope = maxi(tope, k)
	var n := tiempos.size()
	var orden := tiempos.duplicate()
	orden.sort()
	var suma := 0.0
	for t in tiempos:
		suma += t
	var sombras := 0
	var focos := 0
	for l in root.find_children("*", "Light3D", true, false):
		if l.is_visible_in_tree():
			focos += 1
			if l.shadow_enabled:
				sombras += 1
	return {
		"vista": nombre,
		"calidad": j.ajustes.valores.calidad,
		"tramo": d.fase,
		"segundos": segundos,
		"ms": snappedf(suma / n, .001),
		"p95": snappedf(orden[int(n * .95)], .001),
		"peor": snappedf(orden[n - 1], .001),
		"llamadas": snappedf(llamadas / n, .1),
		"llamadas_max": tope,
		"luces": focos,
		"sombras": sombras,
		"previa_peor": snappedf(previo, .001),
	}


## Otra ventana que toma el foco pausa el juego (turno.gd): el recorrido lo despausa en cada cuadro en vez de
## quedarse colgado esperando un reloj que no corre.
func _despausar():
	if j and j.pausa:
		j.poner_pausa(false)
