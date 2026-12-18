extends SceneTree
## La laguna de El Tala (laguna.gd): se llega caminando desde el pueblo por la tranquera de Los Talas, el agua no
## se pisa, y la pesca se hace como la haría alguien que no sabe: se sienta sin caña, quiere tirar de pie, mira
## el tarro sin el facón, deja pasar el primer pique. Después saca una mojarra, la línea se engancha en la llave
## (una sola vez por partida) y Nico la anota en la libreta. De noche hay neblina, luz química en la boya y un
## farol del otro lado que se apaga al acercarse. Un jugador perdido camina al azar por la orilla.
## Con ventana guarda capturas en capturas/3.0/laguna/.
const Copy = preload("res://copy.gd")
const Libreta = preload("res://libreta.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var fallos := 0
var j
var d
var af
var c
var lag
var grafica := false
var carpeta := ""


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: los textos y la llave de la laguna, que en la campaña nueva queda cerrada")
	set_meta(&"tn_campana", "desvio")
	grafica = DisplayServer.get_name() != "headless"
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://laguna_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func cuadros(n: int):
	for i in n:
		await process_frame


func pararse(p: Vector3):
	j.nico.position = Vector3(p.x, p.y + .002, p.z)
	j.nico.velocity = Vector3.ZERO
	if j.vista.get_camera_3d() != j.nico.cam:
		j.nico.cam.make_current()
	c.barrer()
	await physics_frame
	await physics_frame


func mirar_a(p: Vector3):
	var desde: Vector3 = j.nico.cam.global_position
	var rumbo: Vector3 = p - desde
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Camina en línea recta con la cápsula de Nico, subiendo lo que sea rampa. Falso si algo lo frena.
func caminar(meta: Vector3) -> bool:
	var n = j.nico
	for i in int(n.position.distance_to(meta) / .05) + 80:
		var falta: Vector3 = meta - n.position
		falta.y = 0
		if falta.length() < .06:
			return true
		var hit = n.move_and_collide(falta.limit_length(.05))
		if hit:
			if hit.get_normal().y < .5:
				printerr("  frenado en ", n.position, " por ", hit.get_collider().get_path())
				return false
			n.move_and_collide(hit.get_remainder().slide(hit.get_normal()) + Vector3.UP * .02)
		if n.position.y > .01:
			n.move_and_collide(Vector3.DOWN * .08)
	return false


## Lo que tiene Nico en la mira mirando a `p`.
func apuntar(p: Vector3) -> CollisionObject3D:
	mirar_a(p)
	await physics_frame
	await physics_frame
	j.blanco = j.nico.apuntar(null)
	return j.blanco


func id_de(b) -> String:
	return str(b.get_meta("id", "")) if b else ""


## Usa lo que hay delante del cajón (el agua) como lo haría el jugador: con la mira y la tecla de usar.
func usar_agua() -> String:
	var b = await apuntar(Vector3(lag.MUELLE_X, lag.PISO + .6, lag.fin + 3.0))
	if id_de(b) != "laguna_agua":
		return ""
	var rotulo := str(b.get_meta("prompt", ""))
	j.usar(b)
	await cuadros(2)
	return rotulo


## Espera (acortando la espera de la boya) hasta que la pesca llegue a una de las `fases`.
func hasta(fases: Array, tope := 900) -> bool:
	for i in tope:
		if lag.fase in fases:
			return true
		if lag.fase == "espera" and lag._espera > .3:
			lag._espera = .3
		await process_frame
	return false


func sentarse() -> bool:
	var b = await apuntar(Vector3(lag.MUELLE_X, lag.PISO + .3, lag.fin - .8))
	if id_de(b) != lag.ASIENTO:
		return false
	j.usar(b)
	await cuadros(40)
	return j.descanso.silla == lag.ASIENTO


func levantarse():
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.pressed = true
	j.descanso.entrada(e)
	await cuadros(45)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	await Arnes.campana(j)
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	af = j.afueras
	c = j.cercania
	lag = af.laguna if af else null
	if lag == null:
		verificar(false, "afueras arma la laguna")
		quit(1)
		return
	carpeta = ProjectSettings.globalize_path("res://").path_join("../capturas/3.0/laguna")
	if grafica:
		DirAccess.make_dir_recursive_absolute(carpeta)

	# --- Armado ---
	verificar(lag != null and lag.get_parent() == af, "afueras arma la laguna")
	verificar(c.sectores.has("laguna"), "sector laguna")
	for id in ["laguna", "muelle"]:
		verificar(c.miradores.has(id), "mirador " + id)
	verificar(lag.en_agua(Vector2(84, 162)) and not af.dentro(Vector3(84, 0, 162)), "el agua no es caminable")
	verificar(af.dentro(Vector3(50, 0, 140)) and af.dentro(Vector3(56, 0, 150)), "la orilla es caminable")
	verificar(af.dentro(Vector3(lag.MUELLE_X, 0, lag.costa - 1.0)), "el pie del muelle es caminable")
	for clave in lag.TEXTOS:
		verificar(str(lag.TEXTOS[clave]).strip_edges() != "", "texto " + clave)

	# --- De noche y de día ---
	Arnes.momento(j, "noche")
	await pararse(Vector3(76, 0, 140.5))
	await cuadros(6)
	verificar(c.activo("laguna"), "desde la orilla la laguna está prendida")
	verificar(lag._noche() > .5, "de noche")
	verificar(lag._niebla[0].visible and lag._niebla_mat.albedo_color.a > .05, "de noche sube la neblina")
	verificar(lag._quimica.visible, "de noche la boya lleva luz química")
	verificar(float(lag._agua_mat.get_shader_parameter("quieta")) > .5, "de noche el agua se aquieta")
	verificar(lag._farol.material_override == lag._farol_on, "de noche hay un farol del otro lado")
	if grafica:
		await foto("noche_orilla", Vector3(76, 1.65, 140.5), Vector3(92, .2, 165))
	# Acercarse: el farol se apaga antes de llegar.
	await pararse(Vector3(100, 0, 150.5))
	verificar(lag._farol.material_override == lag._farol_on, "a media laguna el farol sigue prendido")
	await pararse(Vector3(110, 0, 160))
	await cuadros(4)
	verificar(lag._farol_apagado and lag._farol.material_override == lag._farol_off, "al acercarse, el farol se apaga")
	verificar(caminar(Vector3(110, 0, 174.6)) and caminar(Vector3(103.4, 0, 174.6)), "se llega a la reposera")
	var rep = await apuntar(lag.REPOSERA + Vector3(0, .5, 0))
	verificar(id_de(rep) == "laguna_reposera", "la mira encuentra la reposera")
	if rep:
		j.usar(rep)
		verificar(lag.ultimo_aviso == "laguna.reposera.noche", "de noche la reposera está vacía y el farol tibio")
	Arnes.momento(j, "dia")
	await pararse(Vector3(76, 0, 140.5))
	await cuadros(6)
	verificar(lag._noche() < .5, "de día")
	verificar(not lag._niebla[0].visible and not lag._quimica.visible, "de día no hay neblina ni luz química")
	verificar(lag._farol.material_override == lag._farol_off, "de día el farol está apagado")
	if grafica:
		await foto("dia_orilla", Vector3(76, 1.65, 140.5), Vector3(88, .2, 162))

	# --- Llegar caminando desde el pueblo, sin el facón ---
	d.datos.facon_tiene = false
	await pararse(Vector3(50, 0, 128))
	var camino := [Vector3(50, 0, 137.5), Vector3(54.2, 0, 145), Vector3(54.2, 0, 151.6), Vector3(52.7, 0, 151.6)]
	for p in camino:
		if not caminar(p):
			verificar(false, "camino cortado hacia %s desde %s" % [p, j.nico.position])
			break
	await cuadros(4)
	verificar(d.datos.get("laguna_vino", false), "Nico dice algo al llegar a la laguna")
	# El que no sabe mira el tarro sin nada para cortar.
	var tarro = await apuntar(lag.CASILLA + Vector3(-.72, .65, -.4))
	verificar(id_de(tarro) == "laguna_carnada", "la mira encuentra el tarro de carnada")
	if tarro:
		j.usar(tarro)
		await cuadros(4)
		verificar(lag.carnada == 0 and lag.ultimo_aviso == "laguna.carnada.sin_filo", "sin el facón no hay carnada")
	# Se va al muelle sin la caña, quiere tirar de pie y se sienta.
	for p in [
		Vector3(54.2, 0, 151.6), Vector3(56.5, 0, 143), Vector3(71, 0, 144), Vector3(lag.MUELLE_X, 0, lag.costa - 3.0)
	]:
		verificar(caminar(p), "camino a pie del muelle, hasta %s" % p)
	verificar(caminar(Vector3(lag.MUELLE_X, 0, lag.fin - 2.1)), "se sube al muelle por la rampa")
	verificar(absf(j.nico.position.y - lag.PISO) < .12, "parado sobre las tablas (%.2f)" % j.nico.position.y)
	verificar(not caminar(Vector3(lag.MUELLE_X + 3, 0, lag.fin - 2.1)), "del muelle no se cae al agua")
	verificar(caminar(Vector3(lag.MUELLE_X, 0, lag.fin - 2.1)), "vuelve al medio del muelle")
	var de_pie = await apuntar(Vector3(lag.MUELLE_X, lag.PISO + 1.2, lag.fin + 2.0))
	if id_de(de_pie) == "laguna_agua":
		j.usar(de_pie)
		verificar(lag.fase == "" and lag.ultimo_aviso == "laguna.de_pie", "de pie no se tira")
	verificar(await sentarse(), "se sienta en el cajón de la punta")
	await cuadros(4)
	verificar(lag.ultimo_aviso == "laguna.sin_cana", "sentado sin caña, Nico dice dónde está")
	verificar(await usar_agua() == Copy.t("laguna.mirar_agua"), "sin caña, el agua sólo se mira")
	verificar(lag.fase == "", "sin caña no hay lance")
	if grafica:
		await foto("muelle_sentado", Vector3.INF, Vector3(lag.MUELLE_X + 1, 0, lag.fin + 10))
	await levantarse()
	verificar(j.descanso.silla == "", "se levanta del cajón")

	# --- La caña y la carnada ---
	await pararse(Vector3(52.7, 0, 151.6))
	var clavos = await apuntar(lag.CASILLA + Vector3(-1.0, 1.5, 0))
	verificar(id_de(clavos) == "laguna_cana", "la mira encuentra la caña")
	if grafica:
		await foto("casilla", Vector3(55.4, 1.65, 152.6), lag.CASILLA + Vector3(-.6, 1.1, 0))
		await pararse(Vector3(52.7, 0, 151.6))
		clavos = await apuntar(lag.CASILLA + Vector3(-1.0, 1.5, 0))
	if clavos:
		j.usar(clavos)
	await cuadros(3)
	verificar(lag.cana == "mano" and lag._cana.get_parent() == j.nico.cam, "Nico lleva la caña")
	# Con la caña y sin carnada: sentado, el anzuelo está pelado.
	await pararse(Vector3(lag.MUELLE_X, lag.PISO, lag.fin - 2.1))
	verificar(await sentarse(), "se sienta con la caña")
	verificar(await usar_agua() == Copy.t("laguna.tirar"), "con la caña, se puede tirar")
	verificar(lag.fase == "" and lag.ultimo_aviso == "laguna.sin_carnada", "sin carnada no se tira")
	await levantarse()
	# Ahora con el facón del padre.
	d.datos.facon_tiene = true
	await pararse(Vector3(52.7, 0, 151.6))
	tarro = await apuntar(lag.CASILLA + Vector3(-.72, .65, -.4))
	verificar(j.facon.rotulo(tarro) == Copy.t("laguna.carnada.cortar"), "con el facón, el tarro ofrece cortar carnada")
	if tarro:
		j.usar(tarro)
	for i in 150:
		if lag.carnada > 0:
			break
		await process_frame
	verificar(lag.carnada == 3 and d.datos.get("laguna_carnada", false), "el facón corta tres pedazos de carnada")
	verificar(lag.cana == "mano", "cortar carnada no suelta la caña")
	await cuadros(30)

	# --- La pesca ---
	await pararse(Vector3(lag.MUELLE_X, lag.PISO, lag.fin - 2.1))
	verificar(lag.cana == "mano", "la caña sigue en la mano por la orilla")
	verificar(await sentarse(), "se sienta a pescar")
	verificar(await usar_agua() == Copy.t("laguna.tirar"), "tira la línea")
	verificar(lag.fase == "tiro" and lag.encarnado and lag.carnada == 2, "el lance gasta un pedazo de carnada")
	verificar(await hasta(["espera"], 120), "la boya cae al agua")
	verificar(lag.cana == "muelle" and lag._boya.visible and lag._linea.visible, "la caña queda en la horquilla")
	verificar(lag._espera >= 9.0 and lag._espera <= 26.0, "la espera dura entre 9 y 26 s (%.1f)" % lag._espera)
	verificar(lag._boya.global_position.distance_to(j.nico.position) > 5.0, "la boya cae lejos del muelle")
	if grafica:
		await foto("linea_afuera", Vector3.INF, lag._boya.global_position)
	# Mientras espera se puede fumar sin perder el lance.
	var pitar := InputEventKey.new()
	pitar.keycode = KEY_R
	pitar.pressed = true
	j.descanso.entrada(pitar)
	await cuadros(20)
	verificar(j.descanso.pitadas > 0 and lag.fase == "espera", "se puede fumar mientras la boya espera")
	# El que no sabe deja pasar el primer pique: la pesca sigue, no se traba.
	verificar(await hasta(["pique"]), "pica")
	verificar(await hasta(["espera", "enganche"], 200), "si no recoge, el pez se va y la boya vuelve a esperar")
	# Y recoge antes de tiempo: con carnada, no pierde nada.
	if lag.fase == "espera" and lag.encarnado:
		verificar(await usar_agua() == Copy.t("laguna.recoger"), "en la espera se puede recoger")
		verificar(await hasta([""], 200), "recoger antes de tiempo termina el lance")
		verificar(lag.encarnado and lag.ultimo_aviso == "laguna.temprano", "recoger temprano no gasta la carnada")
	# Lances hasta sacar un pez y hasta que la línea se enganche.
	var sacadas := []
	var piques := 0
	for lance in 8:
		if not lag.hallados().is_empty():
			break
		if lag.fase == "":
			if lag.carnada == 0 and not lag.encarnado:
				# Se quedó sin carnada: vuelve a cortar.
				lag._cortar_carnada()
			verificar(await usar_agua() == Copy.t("laguna.tirar"), "lance %d" % lance)
		verificar(await hasta(["pique", "enganche"]), "algo pasa con la boya (lance %d)" % lance)
		var era: String = lag.fase
		await cuadros(12)
		var rotulo := await usar_agua()
		if era == "pique":
			piques += 1
			verificar(rotulo == Copy.t("laguna.recoger_pique"), "el rótulo avisa del pique")
		else:
			verificar(rotulo == Copy.t("laguna.recoger_trabado"), "el rótulo avisa que la línea está trabada")
		verificar(lag.fase == "recoge", "recoge (%s)" % lag.fase)
		sacadas.append(lag.presa)
		if grafica and lag.presa in ["mojarra", "llave"]:
			await hasta(["muestra"], 120)
			await cuadros(8)
			await foto("sale_" + lag.presa, Vector3.INF, Vector3.INF)
		for i in 300:
			if lag.fase == "" or j.lectura != "":
				break
			await process_frame
		await cuadros(3)
	verificar(
		piques >= 1 and sacadas.size() > 0 and sacadas[0] == "mojarra",
		"lo primero que sale es una mojarra %s" % [sacadas]
	)
	verificar("llave" in sacadas, "a los pocos lances la línea se engancha en la llave %s" % [sacadas])
	verificar(sacadas.size() <= 4, "la llave sale en menos de cinco lances (%d)" % sacadas.size())
	verificar(j.lectura == "laguna_llave", "la llave se mira de cerca")
	verificar(lag.hallados().size() == 1 and lag.hallados()[0][0] == "llave", "la llave queda en la partida")
	j.cerrar()
	await cuadros(4)
	verificar(j.lectura == "" and lag.fase == "", "al bajar la llave, Nico sigue sentado con la caña")
	verificar(j.descanso.silla == lag.ASIENTO and lag.cana == "mano", "sentado y con la caña")
	var anotado := false
	for nota in Libreta.apuntes(d):
		if nota[1] == Copy.t("laguna.nota.llave"):
			anotado = true
	verificar(anotado, "la libreta anota la llave en lo personal")
	# La llave sale una sola vez: después, por más que espere, sólo pica.
	lag._ocasiones = 12
	verificar(not lag._toca_enganche() and lag._raro() == "rama", "la llave no sale dos veces")
	if lag.carnada == 0 and not lag.encarnado:
		lag._cortar_carnada()
	verificar(await usar_agua() == Copy.t("laguna.tirar"), "sigue pescando")
	verificar(await hasta(["pique"]), "después de la llave vuelve a picar")

	# --- Levantarse con la línea afuera y llevarse la caña ---
	await levantarse()
	await cuadros(6)
	verificar(lag.fase == "" and lag.cana == "mano" and not lag._boya.visible, "al pararse recoge la línea")
	await pararse(Vector3(50, 0, 137))
	await cuadros(3)
	verificar(lag.cana == "mano", "por la orilla lleva la caña")
	verificar(caminar(Vector3(50, 0, 133.5)), "sale por la tranquera")
	await cuadros(2)
	verificar(caminar(Vector3(50, 0, 129.5)), "vuelve al pueblo")
	await cuadros(3)
	verificar(lag.cana == "casilla" and lag._cana.get_parent() == lag.raiz, "la caña no sale de la laguna")
	verificar(lag.ultimo_aviso == "laguna.cana.se_queda", "Nico avisa que la colgó")

	# --- De noche, con la línea afuera: el enganche calla el campo y apaga el farol ---
	Arnes.momento(j, "noche")
	d.datos.facon_tiene = true
	await pararse(Vector3(52.7, 0, 151.6))
	clavos = await apuntar(lag.CASILLA + Vector3(-1.0, 1.5, 0))
	if clavos:
		j.usar(clavos)
	lag._cortar_carnada()
	await pararse(Vector3(lag.MUELLE_X, lag.PISO, lag.fin - 2.1))
	verificar(await sentarse(), "de noche se sienta en el muelle")
	verificar(await usar_agua() == Copy.t("laguna.tirar"), "de noche tira")
	verificar(await hasta(["espera"], 120), "de noche la boya cae")
	verificar(lag._farol.material_override == lag._farol_on, "desde el muelle se ve el farol prendido")
	if grafica:
		await foto("noche_muelle", Vector3.INF, lag._boya.global_position)
	lag._enganchar()
	await cuadros(4)
	verificar(lag._farol_apagado, "cuando la línea se traba de noche, el farol de enfrente se apaga")
	verificar(await usar_agua() == Copy.t("laguna.recoger_trabado"), "de noche la saca despacio")
	verificar(lag.presa == "rama", "lo trabado, sin nada raro pendiente, es una rama")
	verificar(await hasta([""], 300), "termina el lance de noche")
	await levantarse()

	# --- Un jugador perdido camina al azar por la orilla ---
	Arnes.momento(j, "dia")
	var azar := RandomNumberGenerator.new()
	azar.seed = 2006
	var trabado := 0
	var afuera := 0
	var mojado := 0
	var focos := [
		Vector3(50, 0, 138),
		Vector3(77.2, 0, lag.costa - 2.0),
		Vector3(82.8, 0, lag.costa - 2.0),
		Vector3(60, 0, 158),
		Vector3(100, 0, 148),
		Vector3(96, 0, 180),
		Vector3(54, 0, 150),
	]
	for foco in focos:
		await pararse(foco)
		var dir := Vector3.FORWARD.rotated(Vector3.UP, azar.randf() * TAU)
		for paso in 1200:
			var hit = j.nico.move_and_collide(dir * .08)
			if hit and hit.get_normal().y < .5 or azar.randf() < .01:
				dir = Vector3.FORWARD.rotated(Vector3.UP, azar.randf() * TAU)
			elif hit:
				j.nico.move_and_collide(hit.get_remainder().slide(hit.get_normal()) + Vector3.UP * .02)
			if j.nico.position.y > .01:
				j.nico.move_and_collide(Vector3.DOWN * .08)
			if paso % 150 == 0:
				var libre := false
				for k in 8:
					if not j.nico.test_move(
						j.nico.global_transform, Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8) * .1
					):
						libre = true
						break
				if not libre:
					trabado += 1
			var q := Vector2(j.nico.position.x, j.nico.position.z)
			var en_muelle: bool = absf(q.x - lag.MUELLE_X) <= lag.MUELLE_MEDIO and q.y <= lag.fin + .3
			if lag.en_agua(q) and not en_muelle:
				mojado += 1
			elif not en_muelle and not af.dentro(j.nico.position):
				afuera += 1
	verificar(trabado == 0, "el jugador perdido no queda encajado (%d)" % trabado)
	verificar(afuera == 0, "el jugador perdido no sale de lo caminable (%d)" % afuera)
	verificar(mojado == 0, "el jugador perdido no entra al agua (%d)" % mojado)

	await j.apagar_audio_de_prueba()
	print("prueba_laguna: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)


## Guarda una captura. Con `desde` en INF no mueve a Nico; con `hacia` en INF mira el agua desde el cajón.
func foto(nombre: String, desde: Vector3, hacia: Vector3):
	if desde != Vector3.INF:
		await pararse(Vector3(desde.x, 0, desde.z))
		j.nico.cam.position.y = desde.y
	# Con ventana, el mouse de verdad mueve la mirada: se la vuelve a poner en cada cuadro.
	var mira := hacia if hacia != Vector3.INF else Vector3(lag.MUELLE_X, lag.PISO + .6, lag.fin + 3.0)
	for i in 20:
		mirar_a(mira)
		if lag.fase == "espera":
			lag._espera = maxf(lag._espera, 5.0)
		await process_frame
	mirar_a(mira)
	await RenderingServer.frame_post_draw
	var img: Image = j.vista.get_texture().get_image()
	img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	var ruta := carpeta.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)
