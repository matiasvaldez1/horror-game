extends SceneTree
## El reloj único de turno.gd (registrar, quitar y tick): lo que se registra avanza en orden, desde el juego
## (_physics_process) y desde un arnés (j.tick(DT)); lo que se saca del registro deja de avanzar en los
## dos; un nodo con _process propio sólo avanza acá cuando el motor no lo mueve; una interfaz abierta
## frena a Nico salvo con sin_congelar. Sin ventana; guarda en archivos propios.
const DT := 1.0 / 10.0
var fallos := 0
var j
var orden := []


## Un sistema cualquiera: su único reloj es tick.
class Sonda:
	extends RefCounted
	var nombre := ""
	var pasos := 0
	var segundos := 0.0
	var anota: Array

	func avanzar(dt: float):
		pasos += 1
		segundos += dt
		anota.append(nombre)


## Un nodo con reloj propio, como la gente o el HUD.
class Propio:
	extends Node
	var pasos := 0

	func _process(_dt: float):
		pasos += 1


## Un nodo con los dos: su avanzar es de otro (devuelve algo, lo llama su director).
class Doble:
	extends Node
	var pasos := 0
	var ajenos := 0

	func _process(_dt: float):
		pasos += 1

	func avanzar(_dt: float) -> bool:
		ajenos += 1
		return false


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://tick_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ  ", texto)


func sonda(nombre: String) -> Sonda:
	var s := Sonda.new()
	s.nombre = nombre
	s.anota = orden
	return s


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	var h = j.historia
	var d = j.desvio
	# 1. Lo que el juego registra solo: la gente, el director y los avisos.
	ver(j.registrado(j.gente) and j.registrado(h) and j.registrado(j.hud), "gente, historia y HUD están en el reloj")
	d.empezar(false, true)
	d.seguir()
	j.ui.limpiar()
	j.lectura = ""
	ver(d.activo and j.ui.modo == "", "la campaña corre sin nada abierto")
	ver(j.registrado(d.elenco), "el elenco del playón está en el reloj")
	# 2. El director avanza con tick y con el cuadro de física del juego; sacado del registro, con ninguno.
	var antes: float = h.jugado
	j.tick(DT)
	ver(is_equal_approx(h.jugado, antes + DT), "tick avanza al director")
	j.prueba = false
	j._physics_process(DT)
	j.prueba = true
	ver(is_equal_approx(h.jugado, antes + 2 * DT), "el cuadro de física del juego avanza al director")
	j.quitar(h)
	ver(not j.registrado(h), "quitar lo saca del registro")
	j.tick(DT)
	j.prueba = false
	j._physics_process(DT)
	j.prueba = true
	ver(is_equal_approx(h.jugado, antes + 2 * DT), "sin registro el director no avanza ni en la prueba ni en el juego")
	j.registrar(h)
	j.tick(DT)
	ver(is_equal_approx(h.jugado, antes + 3 * DT), "registrado de nuevo, vuelve a avanzar")
	# 3. En pausa o en modo prueba el cuadro de física no mueve nada.
	var a := sonda("a")
	j.registrar(a)
	j._physics_process(DT)
	ver(a.pasos == 0, "con prueba en true el cuadro de física no corre")
	j.prueba = false
	j.pausa = true
	j._physics_process(DT)
	ver(a.pasos == 0, "en pausa el cuadro de física no corre")
	j.pausa = false
	j._physics_process(DT)
	j.prueba = true
	ver(a.pasos == 1 and is_equal_approx(a.segundos, DT), "fuera de la pausa corre una vez, con su dt")
	j.tick(DT)
	ver(a.pasos == 2, "y el arnés lo avanza igual")
	j.quitar(a)
	j.tick(DT)
	j.prueba = false
	j._physics_process(DT)
	j.prueba = true
	ver(a.pasos == 2, "un sistema sacado del registro deja de avanzar en la prueba y en el juego")
	# 4. El orden: de menor a mayor; a igual orden, el que se registró primero. Registrar de nuevo lo mueve.
	var b := sonda("b")
	var c := sonda("c")
	var e := sonda("e")
	j.registrar(b, 5)
	j.registrar(c, -100)
	j.registrar(e, 5)
	j.registrar(a, 1000)
	orden.clear()
	j.tick(DT)
	ver(orden == ["c", "b", "e", "a"], "orden de avance: " + str(orden))
	j.registrar(b, 2000)
	orden.clear()
	j.tick(DT)
	ver(orden == ["c", "e", "a", "b"], "registrar de nuevo cambia el lugar y no duplica: " + str(orden))
	for s in [a, b, c, e]:
		j.quitar(s)
	orden.clear()
	j.tick(DT)
	ver(orden.is_empty(), "sin sondas registradas no avanza ninguna")
	# 5. Un nodo con _process propio: el arnés lo avanza, el cuadro del juego se lo deja al motor, y si el
	# nodo apagó su reloj no corre.
	var p := Propio.new()
	j.add_child(p)
	j.registrar(p)
	j.tick(DT)
	ver(p.pasos == 1, "el arnés avanza un nodo con _process propio")
	j.tick(DT, true)
	ver(p.pasos == 1, "en el juego ese nodo es del motor: tick no lo llama dos veces")
	p.set_process(false)
	j.tick(DT)
	ver(p.pasos == 1, "con set_process(false) no corre")
	p.set_process(true)
	j.quitar(p)
	j.tick(DT)
	ver(p.pasos == 1, "sacado del registro, el arnés no lo avanza")
	# 6. Un nodo con avanzar ajeno entra por su _process, a mano.
	var doble := Doble.new()
	j.add_child(doble)
	j.registrar(doble._process)
	ver(j.registrado(doble._process), "se registra el _process de un nodo")
	j.tick(DT)
	ver(doble.pasos == 1 and doble.ajenos == 0, "corre su _process y no su avanzar")
	j.tick(DT, true)
	ver(doble.pasos == 1, "en el juego también es del motor")
	if j.heredada:
		ver(j.registrado(d.vigilia._process) and not j.registrado(d.vigilia), "la vigilia entra por su _process")
	else:
		ver(j.registrado(j.corriente) and j.registrado(j.persecucion), "los sistemas nuevos están en el reloj")
	# 7. Con el motor andando de verdad: un paso por cuadro de física para lo que tiene avanzar, y el
	# nodo con _process propio corre una vez por cuadro dibujado, no dos.
	j.registrar(p)
	j.registrar(a)
	p.pasos = 0
	a.pasos = 0
	antes = h.jugado
	var cuadros := [0, 0]
	var contar_fisica := func(): cuadros[0] += 1
	var contar_dibujo := func(): cuadros[1] += 1
	j.prueba = false
	await physics_frame
	physics_frame.connect(contar_fisica)
	process_frame.connect(contar_dibujo)
	a.pasos = 0
	p.pasos = 0
	antes = h.jugado
	for i in 40:
		await physics_frame
	physics_frame.disconnect(contar_fisica)
	process_frame.disconnect(contar_dibujo)
	j.prueba = true
	var fisica: int = cuadros[0]
	var dibujo: int = cuadros[1]
	ver(fisica >= 39, "corrieron los cuadros de física (%d)" % fisica)
	ver(absi(a.pasos - fisica) <= 1, "en el juego, un paso por cuadro de física: %d de %d" % [a.pasos, fisica])
	ver(
		absf((h.jugado - antes) - fisica / 60.0) < 2.5 / 60.0,
		"el director avanza el tiempo real, no el doble: %.3f s en %d cuadros" % [h.jugado - antes, fisica]
	)
	ver(
		dibujo > 0 and absi(p.pasos - dibujo) <= 1,
		"el nodo propio corre una vez por cuadro: %d de %d" % [p.pasos, dibujo]
	)
	j.quitar(a)
	# 8. Lo que se libera sale solo del registro, sin errores.
	p.free()
	doble.free()
	var filas: int = j._reloj.size()
	j.tick(DT)
	ver(j._reloj.size() == filas - 2, "un sistema liberado sale del registro")
	# 9. Una interfaz abierta frena a Nico y lo que cuelga de su mirada, no al reloj. Con sin_congelar, no.
	j.nico.position = Vector3(0, 0, -12)
	j.adentro = true
	j.lectura = "papel"
	antes = h.jugado
	j.tick(DT)
	ver(j.adentro, "con un papel abierto Nico queda congelado")
	ver(is_equal_approx(h.jugado, antes + DT), "y el reloj de lo registrado sigue")
	j.sin_congelar = true
	j.tick(DT)
	ver(not j.adentro, "con sin_congelar la interfaz abierta no frena a Nico")
	j.sin_congelar = false
	j.adentro = true
	j.lectura = ""
	j.tick(DT)
	ver(not j.adentro, "sin nada abierto tick mueve a Nico")
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".desvio"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("TICK | sistemas=", j._reloj.size(), " errores=", fallos)
	quit(1 if fallos else 0)
