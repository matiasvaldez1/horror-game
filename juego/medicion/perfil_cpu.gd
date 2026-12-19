extends SceneTree
## Perfil de CPU por sistema: qué _process, qué _physics_process y qué avanzar() del reloj único corren en
## cada cuadro, cuántos nodos los llevan y cuánto tarda cada uno, tramo por tramo. Con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/perfil_cpu.gd -- [--calidad Baja] [--csv <ruta>] [--segundos 2] [--solo <situación>]
## También corre sin ventana (--headless): mide lo mismo de scripts, sin lluvia ni dibujo.
## Cómo mide: durante `segundos` le saca al motor los _process y los _physics_process de todos los nodos
## con script y los llama él, uno por uno, con el reloj puesto antes y después (lo mismo con turno.tick(),
## que acá se repite paso a paso: si tick() cambia, _tick() cambia con él). Un nodo que se apaga solo deja
## de llamarse; uno que empieza a procesar en medio de la muestra entra en la revisión siguiente (cada 20
## cuadros). Lo que no es script (animaciones, partículas, física, audio) se cuenta, no se cronometra: va
## en las filas `conteo` junto con los monitores del motor.
## Columnas del CSV: situacion, calidad, tipo (proceso | fisica | tick | conteo), sistema, nodos,
## us (microsegundos por cuadro, o por paso de física en fisica y tick; el valor en conteo), llamadas.
const Ruta = preload("res://medicion/dias_dev.gd")
const Tramos = preload("res://tramos.gd")

var j
var csv := ""
var segundos := 2.0
var solo := ""
var filas := []
var _ajustes := "user://perfil_cpu_%d.cfg" % OS.get_process_id()
## Nodos tomados: [[nodo, clave]].
var _proc := []
var _fis := []
var _tomados := {}
var _tick_tomado := false
## clave → [microsegundos, llamadas, {nodos}]
var _suma := {}
var _midiendo := false
var _cuadros := 0
var _pasos := 0


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	csv = _arg("--csv", "")
	segundos = float(_arg("--segundos", "2"))
	solo = _arg("--solo", "")
	process_frame.connect(_cuadro)
	physics_frame.connect(_paso)
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame


func ejecutar():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var calidad := _arg("--calidad", "")
	if calidad != "":
		var cfg := ConfigFile.new()
		cfg.set_value("ajustes", "calidad", calidad)
		cfg.save(_ajustes)
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	if calidad != "" and j.ajustes.has_method("calidad"):
		j.ajustes.calidad(calidad)
	await cuadros(60)
	print("  perfil de CPU · calidad %s · vista %s" % [j.ajustes.valores.get("calidad", "-"), j.vista.size])
	if _toca("portada"):
		await perfilar("portada")
	await empezar()
	j.historia.jugar()
	await cuadros(10)
	var dia_en_curso := -1
	for fila in Tramos.TRAMOS:
		var id: String = fila[0]
		if not _toca(id):
			continue
		if fila[1] != dia_en_curso:
			dia_en_curso = fila[1]
		Ruta.iniciar(j, Ruta.fila(id))
		await asentar()
		await perfilar(id)
	await extras()
	if csv != "":
		_guardar()
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".partida.dias.tmp", ".ritmo"]:
		var ruta: String = _ajustes + sufijo
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("PERFIL OK")
	quit(0)


func _toca(nombre: String) -> bool:
	return solo == "" or solo == nombre


## Lo que la tabla de tramos no muestra sola: el pueblo con su gente y sus animales, la bici de noche con el
## faro, la lluvia fuerte y el Nokio abierto.
func extras():
	if _toca("pueblo_tarde"):
		Ruta.iniciar(j, Ruta.fila("mar_caja"))
		_llevar(Vector3(50, .02, 40), Vector3(62, 1.5, 80))
		await asentar()
		await perfilar("pueblo_tarde")
	if _toca("pueblo_noche"):
		Ruta.iniciar(j, Ruta.fila("vie_sola"))
		_llevar(Vector3(50, .02, 40), Vector3(62, 1.5, 80))
		await asentar()
		await perfilar("pueblo_noche")
	if _toca("lluvia"):
		Ruta.iniciar(j, Ruta.fila("mar_tormenta"))
		j.clima.forzar("tormenta", 600.0)
		j.clima.intensidad = 1.0
		_llevar(Vector3(.3, .02, -5.6), Vector3(2.0, 1.0, -12))
		await asentar()
		await perfilar("lluvia")
	if _toca("bici_noche"):
		Ruta.iniciar(j, Ruta.fila("mie_perro"))
		var bici = j.paseo.bici
		j.nico.position = Vector3(4.0, .02, -6.0)
		bici.position = Vector3(4.85, 0, -6.0)
		bici.rotation.y = 0.0
		await cuadros(10)
		bici.subir()
		if not bici.luz.visible:
			bici._faro(true)
		await asentar()
		await perfilar("bici_noche")
		bici.bajar()
	if _toca("nokio"):
		Ruta.iniciar(j, Ruta.fila("vie_mensajes"))
		await asentar()
		if j.celular.has_method("abrir"):
			j.celular.abrir()
		await cuadros(20)
		await perfilar("nokio")
		if j.celular.has_method("cerrar"):
			j.celular.cerrar()


func _llevar(pie: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = pie
	n.velocity = Vector3.ZERO
	if j.vecinos:
		j.vecinos._alrededor(n.position)
	var rumbo: Vector3 = hacia - (pie + Vector3.UP * 1.6)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


## Un momento de juego para que el día ponga a su gente y sus luces. Sin foco la ventana pausa: acá no.
func asentar():
	var fin := Time.get_ticks_msec() + 1500
	while Time.get_ticks_msec() < fin:
		if j.pausa:
			j.poner_pausa(false)
		await process_frame


func empezar():
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	while j.carga:
		await process_frame
		if j.pausa:
			j.poner_pausa(false)
	await cuadros(10)
	var tope := Time.get_ticks_msec() + 40000
	var proxima := 0
	var martes = j.desvio._dias[0]
	while (
		Time.get_ticks_msec() < tope
		and (
			j.ui.modo != ""
			or j.vista.get_camera_3d() != j.nico.cam
			or martes.get("_abrir") == true
			or str(martes.get("_apertura")) != ""
		)
	):
		if j.pausa:
			j.poner_pausa(false)
		if Time.get_ticks_msec() >= proxima:
			proxima = Time.get_ticks_msec() + 400
			var e := InputEventKey.new()
			e.keycode = KEY_E
			e.physical_keycode = KEY_E
			e.pressed = true
			j._input(e)
		await process_frame


func _clave(n: Node) -> String:
	var s: Script = n.get_script()
	return s.resource_path.get_file().get_basename() if s and s.resource_path != "" else n.get_class()


## Toma los nodos con script que el motor está procesando y todavía no se tomaron.
func _tomar(n: Node):
	if n.get_script() != null and not _tomados.has(n.get_instance_id()):
		var id := n.get_instance_id()
		if n.is_processing() and n.has_method("_process"):
			_tomados[id] = true
			_proc.append([n, _clave(n)])
			n.set_process(false)
		if n.is_physics_processing() and n.has_method("_physics_process") and n != j:
			_tomados[id] = true
			_fis.append([n, _clave(n)])
			n.set_physics_process(false)
	for h in n.get_children():
		_tomar(h)


func _sumar(clave: String, us: int, n = null):
	if not _suma.has(clave):
		_suma[clave] = [0, 0, {}]
	var fila: Array = _suma[clave]
	fila[0] += us
	fila[1] += 1
	if n != null:
		fila[2][n.get_instance_id()] = true


func _cuadro():
	if not _midiendo:
		return
	if j.pausa:
		j.poner_pausa(false)
	_cuadros += 1
	if _cuadros % 20 == 0:
		_tomar(root)
	var dt := root.get_process_delta_time()
	var i := 0
	while i < _proc.size():
		var n: Node = _proc[i][0]
		if not is_instance_valid(n) or not n.is_inside_tree():
			_proc.remove_at(i)
			continue
		i += 1
		if not n.can_process():
			continue
		n.set_process(true)
		var t0 := Time.get_ticks_usec()
		n._process(dt)
		_sumar("proceso " + _proc[i - 1][1], Time.get_ticks_usec() - t0, n)
		if not is_instance_valid(n):
			continue
		if n.is_processing():
			n.set_process(false)
		else:
			# Se apagó solo: deja de llamarse.
			_tomados.erase(n.get_instance_id())
			i -= 1
			_proc.remove_at(i)


func _paso():
	if not _midiendo:
		return
	_pasos += 1
	var dt := root.get_physics_process_delta_time()
	if _tick_tomado and not (j.pausa or j.prueba):
		_tick(dt)
	var i := 0
	while i < _fis.size():
		var n: Node = _fis[i][0]
		if not is_instance_valid(n) or not n.is_inside_tree():
			_fis.remove_at(i)
			continue
		i += 1
		if not n.can_process():
			continue
		n.set_physics_process(true)
		var t0 := Time.get_ticks_usec()
		n._physics_process(dt)
		_sumar("fisica " + _fis[i - 1][1], Time.get_ticks_usec() - t0, n)
		if not is_instance_valid(n):
			continue
		if n.is_physics_processing():
			n.set_physics_process(false)
		else:
			_tomados.erase(n.get_instance_id())
			i -= 1
			_fis.remove_at(i)


## turno.tick(dt, true), paso a paso y con el reloj puesto.
func _tick(dt: float):
	var t0 := 0
	for fila in j._reloj.duplicate():
		var sistema = fila[1]
		if sistema is Callable or not is_instance_valid(sistema):
			continue
		if sistema.has_method("avanzar"):
			t0 = Time.get_ticks_usec()
			sistema.avanzar(dt)
			_sumar("tick " + _clave(sistema), Time.get_ticks_usec() - t0, sistema)
	if (j.lectura != "" or j.ui.modo != "") and not j.sin_congelar:
		return
	t0 = Time.get_ticks_usec()
	j.nico.caminar(dt)
	_sumar("tick nico.caminar", Time.get_ticks_usec() - t0)
	t0 = Time.get_ticks_usec()
	j.paseo.paso(dt)
	_sumar("tick paseo.paso", Time.get_ticks_usec() - t0)
	t0 = Time.get_ticks_usec()
	j.adentro = j.interior(j.nico.position)
	j.sonido.set_inside(j.adentro)
	_sumar("tick interior", Time.get_ticks_usec() - t0)
	t0 = Time.get_ticks_usec()
	j.blanco = j.nico.apuntar(j.objetos.mano)
	j.hud.foco(j.blanco)
	_sumar("tick apuntar", Time.get_ticks_usec() - t0)
	t0 = Time.get_ticks_usec()
	j.pista()
	_sumar("tick pista", Time.get_ticks_usec() - t0)


func perfilar(nombre: String):
	_suma = {}
	_proc = []
	_fis = []
	_tomados = {}
	_cuadros = 0
	_pasos = 0
	var calidad := str(j.ajustes.valores.get("calidad", "-"))
	_tomar(root)
	_tick_tomado = j.is_physics_processing()
	j.set_physics_process(false)
	var monitores := {"proceso_motor": 0.0, "fisica_motor": 0.0, "llamadas": 0.0, "objetos_dibujados": 0.0}
	_midiendo = true
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < segundos * 1e6:
		await process_frame
		monitores.proceso_motor += Performance.get_monitor(Performance.TIME_PROCESS) * 1e6
		monitores.fisica_motor += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1e6
		monitores.llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		monitores.objetos_dibujados += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
	var total := (Time.get_ticks_usec() - t0) / 1e6
	_midiendo = false
	for fila in _proc:
		if is_instance_valid(fila[0]):
			fila[0].set_process(true)
	for fila in _fis:
		if is_instance_valid(fila[0]):
			fila[0].set_physics_process(true)
	if _tick_tomado:
		j.set_physics_process(true)
	var n := maxi(_cuadros, 1)
	var pasos := maxi(_pasos, 1)
	var lista := []
	var suma_proceso := 0.0
	var suma_fisica := 0.0
	for clave in _suma:
		var fila: Array = _suma[clave]
		var tipo: String = clave.get_slice(" ", 0)
		var entre := n if tipo == "proceso" else pasos
		var us: float = float(fila[0]) / entre
		if tipo == "proceso":
			suma_proceso += us
		else:
			suma_fisica += us
		lista.append([us, tipo, clave.get_slice(" ", 1), fila[2].size(), float(fila[1]) / entre])
	lista.sort_custom(func(a, b): return a[0] > b[0])
	print(
		(
			"  %-14s %s · %s · %.0f cuadros/s · scripts: proceso %.0f µs/cuadro · física y reloj %.0f µs/paso · a 60 c/s %.0f µs · motor: proceso %.0f µs, física %.0f µs · llamadas %.0f"
			% [
				nombre,
				j.hud.reloj.text,
				"modo «%s»" % j.ui.modo if j.ui.modo != "" else "libre",
				n / total,
				suma_proceso,
				suma_fisica,
				suma_proceso + suma_fisica,
				monitores.proceso_motor / n,
				monitores.fisica_motor / n,
				monitores.llamadas / n
			]
		)
	)
	for i in mini(lista.size(), 12):
		var f: Array = lista[i]
		if f[0] < 1.0:
			break
		print("      %7.1f µs  %-8s %-22s %3d nodos  %.2f llamadas" % [f[0], f[1], f[2], f[3], f[4]])
	for f in lista:
		filas.append([nombre, calidad, f[1], f[2], f[3], "%.2f" % f[0], "%.2f" % f[4]])
	filas.append([nombre, calidad, "conteo", "scripts_proceso_us", _proc.size(), "%.1f" % suma_proceso, ""])
	filas.append([nombre, calidad, "conteo", "scripts_fisica_us", _fis.size(), "%.1f" % suma_fisica, ""])
	filas.append([nombre, calidad, "conteo", "cuadros_por_segundo", "", "%.1f" % (n / total), ""])
	for k in monitores:
		filas.append([nombre, calidad, "conteo", k, "", "%.1f" % (monitores[k] / n), ""])
	var c := _conteos()
	var partes := []
	for k in c:
		filas.append([nombre, calidad, "conteo", k, "", str(c[k]), ""])
		partes.append("%s %s" % [k, c[k]])
	print("      ", " · ".join(partes))


## Lo que el motor mueve por su cuenta en cada cuadro y lo que hay vivo.
func _conteos() -> Dictionary:
	var c := {
		"nodos": 0,
		"procesan": 0,
		"fisica_procesan": 0,
		"animaciones": 0,
		"particulas": 0,
		"particulas_gotas": 0,
		"sonando": 0,
		"reproductores": 0,
		"temporizadores": 0,
		"rigidos": 0,
		"rigidos_despiertos": 0,
		"cuerpos_personaje": 0,
		"areas_vigilando": 0,
		"luces": 0,
		"luces_con_sombra": 0,
		"mallas_visibles": 0,
		"letras_visibles": 0,
		"esqueletos": 0,
	}
	_contar(root, c)
	c["fisica_activos"] = int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS))
	c["fisica_pares"] = int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS))
	c["memoria_mb"] = "%.1f" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
	c["objetos"] = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	c["huerfanos"] = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	return c


func _contar(n: Node, c: Dictionary):
	c.nodos += 1
	# Los tomados quedaron sin proceso mientras se medía: ya se les devolvió.
	if n.is_processing() and n.can_process():
		c.procesan += 1
	if n.is_physics_processing() and n.can_process():
		c.fisica_procesan += 1
	if n is AnimationPlayer:
		if n.is_playing() and n.can_process():
			c.animaciones += 1
	elif n is CPUParticles3D:
		if n.emitting and n.is_visible_in_tree() and n.can_process():
			c.particulas += 1
			c.particulas_gotas += n.amount
	elif n is AudioStreamPlayer3D or n is AudioStreamPlayer:
		c.reproductores += 1
		if n.playing:
			c.sonando += 1
	elif n is Timer:
		if not n.is_stopped():
			c.temporizadores += 1
	elif n is RigidBody3D:
		c.rigidos += 1
		if not n.sleeping and not n.freeze and n.can_process():
			c.rigidos_despiertos += 1
	elif n is CharacterBody3D:
		c.cuerpos_personaje += 1
	elif n is Area3D:
		if n.monitoring and n.can_process():
			c.areas_vigilando += 1
	elif n is Light3D:
		if n.is_visible_in_tree():
			c.luces += 1
			if n.shadow_enabled:
				c.luces_con_sombra += 1
	elif n is Label3D:
		if n.is_visible_in_tree():
			c.letras_visibles += 1
	elif n is Skeleton3D:
		c.esqueletos += 1
	elif n is MeshInstance3D:
		if n.is_visible_in_tree():
			c.mallas_visibles += 1
	for h in n.get_children():
		_contar(h, c)


func _guardar():
	var f := FileAccess.open(csv, FileAccess.WRITE)
	f.store_line("situacion,calidad,tipo,sistema,nodos,us,llamadas")
	for fila in filas:
		var valores := []
		for v in fila:
			valores.append(str(v))
		f.store_line(",".join(valores))
