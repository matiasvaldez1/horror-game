extends SceneTree
## Arnés común de las pruebas de mundo. Arma la estación, entra a la campaña y deja el mundo en un momento
## del día sin que cada prueba nombre fases ni toque el director por dentro: lo que depende de la campaña
## en curso está acá, en un solo lugar, y cambia acá cuando cambia el director.
## Una prueba nueva extiende este archivo y escribe probar(). Las que ya tienen su armado usan las
## funciones estáticas: const Arnes = preload("res://pruebas/arnes.gd").
const Copy = preload("res://copy.gd")
const DT := 1.0 / 30.0
## Los momentos del día que piden las pruebas de mundo, como [tramo, paso] del director.
## «visita» es de noche con un auto entrando al playón; «climax», lo más tenso de la campaña.
## La campaña no tiene mañana ni mediodía (cada día empieza a las 18:00): esos momentos caen en su tramo
## con más sol, y «visita» no trae auto mientras los días sean esqueleto.
const MOMENTOS := {
	"manana": ["mar_surtidor", "llegada"],
	"dia": ["mar_surtidor", "llegada"],
	"mediodia": ["mar_surtidor", "llegada"],
	"tarde": ["mar_surtidor", "cargar"],
	"atardecer": ["mar_caja", "cobrar"],
	"noche": ["mar_ventanilla", "bandeja"],
	"noche_cerrada": ["mar_fijo", "suena"],
	"madrugada": ["mie_noche", "auto"],
	"visita": ["vie_sola", "camionero"],
	"climax": ["sab_final", "eleccion"],
}
## El primer tramo de la campaña: donde queda el mundo al empezar.
const PRIMERO := "manana"
var j
var d
var h
var fallos := 0


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://arnes_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


## La prueba. Cada archivo escribe la suya.
func probar():
	quit(1)


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", texto, " ", d.fase, " / ", d.paso, " ", h.pendiente, " ", j.ui.modo)
		if fallos > 7:
			quit(1)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


## Usa la zona con ese id como si Nico la mirara y apretara la tecla. Baja el papel que se abra.
func usar(id: String):
	ver(j.ui.modo == "" and j.lectura == "", "libre para " + id)
	if id in ["vec_kiosquera", "vec_mecanico"]:
		j.nico.position = j.vecinos.KIOSCO
		j.vecinos._alrededor(j.nico.position)
	var zona
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			zona = a
			break
	if not zona:
		ver(false, "no hay zona " + id)
		return
	j.blanco = zona
	j.pista()
	j.usar(zona)
	if j.lectura != "":
		j.cerrar()


func resp(i := 0):
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() > i, "diálogo " + str(i))
	if j.ui.modo == "dialogo" and j.ui.opciones.size() > i:
		j.ui.aceptada.emit(i)


## El reloj del juego sin dibujar: lo mismo que corre en una partida (turno.tick).
func tiempo(s: float):
	for n in ceili(s / DT):
		j.tick(DT)


## Carga la estación de cero y la deja en modo prueba, parada en la portada.
func escena():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	d = j.desvio
	h = j.historia
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	h.ritmo = ""


## Entra a la campaña por la portada, como quien juega: Empezar o Continuar, y pasa la introducción.
func empezar(continuar: bool):
	var opciones := [
		Copy.t("menu.inicio"),
		Copy.t("portada.explorar_estacion"),
		Copy.t("portada.ajustes"),
		Copy.t("portada.creditos"),
		Copy.t("portada.salir")
	]
	if d.guardada():
		opciones.push_front(Copy.t("menu.continuar"))
	ver(j.ui.opciones == opciones, "la portada ofrece la campaña y las herramientas")
	var idx: int = j.ui.opciones.find(Copy.t("menu.continuar") if continuar else Copy.t("menu.inicio"))
	ver(idx >= 0, "opción de portada")
	if idx < 0:
		return
	sin_puesta(j)
	j.ui.aceptada.emit(idx)
	ver(d.activo, "director en marcha")
	aquietar(j)
	if not continuar:
		ver(j.ui.modo == "corte", "introducción")
		d.seguir()
	ver(j.ui.modo == "", "control de Nico")
	ver(d.guardada(), "punto de control")


## Entra a la campaña sin pasar por la portada y deja a Nico con el control. Con «continuar» retoma la
## partida guardada; con «ensayo» no guarda ni mide.
static func campana(juego, continuar := false, ensayo := false):
	sin_puesta(juego)
	await juego.desvio.empezar(continuar, ensayo)
	if not continuar:
		juego.desvio.seguir()
	aquietar(juego, ["vidrio"])


## Las pruebas de mundo usan la campaña de telón de fondo (la hora, la luz, quién anda): un día que ya
## tiene su guion queda sin su puesta, como esqueleto caminable, para que nadie le hable a Nico ni le
## estacione un auto en el medio de lo que se prueba. La prueba que sí es de la campaña lo dice antes de
## empezar: d.set_meta(&"puesta", true). Cada día lee la meta del director (dia_martes.gd, _quieto).
static func sin_puesta(juego):
	if not juego.desvio.has_meta(&"puesta"):
		juego.desvio.set_meta(&"puesta", false)


## Lo del director que tiene reloj propio y que la prueba avanza a mano: que no corra solo entre cuadros.
static func aquietar(juego, cuales := ["elenco", "vidrio"]):
	for nombre in cuales:
		var sistema = juego.desvio.get(nombre)
		if sistema is Node:
			sistema.set_process(false)


## Lleva el mundo a un momento del día: la hora, la luz, el pueblo y quién anda por el playón.
static func momento(juego, nombre: String):
	sin_puesta(juego)
	var m: Array = MOMENTOS[nombre]
	juego.desvio.ir(m[0], true, {"paso": m[1]})


## El id de tramo de un momento, para lo que todavía se llama por tramo (sistema.fase(id)).
static func tramo(nombre: String) -> String:
	return MOMENTOS[nombre][0]


## El director está en ese momento del día.
static func en_momento(juego, nombre: String) -> bool:
	return juego.desvio.fase == tramo(nombre)


## Borra los archivos propios de la prueba (ajustes, partida y ritmo) al terminar.
func borrar_temporales():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		if not has_meta(k):
			continue
		var ruta: String = get_meta(k)
		for sufijo in ["", ".tmp", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
