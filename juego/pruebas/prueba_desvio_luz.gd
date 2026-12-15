extends SceneTree
## El desvío. La luz y las sombras se mueven con la jornada, no con el reloj de la computadora.
var fallos := 0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://luz_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("probar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.prueba = true
	var c = j.clima
	var luz = preload("res://desvio_luz.gd").new()
	j.mundo.add_child(luz)
	luz.montar(j)
	var env: Environment = c._env
	var antes: Dictionary = c._base.duplicate()
	var vidrio: Color = j.edificio.vidrio.albedo_color
	var espejo = j.luces.cam_espejo.environment if j.luces else null
	verificar(env.background_mode == Environment.BG_COLOR and not luz.sol, "la portada conserva la noche")
	luz.fase("manana")
	c._process(.1)
	verificar(env.background_mode == Environment.BG_SKY and env.sky != null, "cielo de la mañana")
	verificar(luz.sol.visible and luz.sol.basis.z.y > .6, "sol alto")
	verificar(luz.sol.light_energy < .9 and luz.sol.light_specular < .16, "mañana sin brillo excesivo")
	verificar(luz.sol.light_color.r > luz.sol.light_color.g + .15, "luz cálida de la mañana")
	verificar(c.intensidad == 0 and c.humedad_piso == 0 and j.sonido.lluvia_db < -65, "mañana seca")
	verificar(j.playa.luces_marquesina.all(func(l): return not l.visible), "marquesina apagada")
	if j.afueras:
		verificar(luz._ventanas and luz._ventanas.albedo_color.r < .3, "ventanas sin luz")
		verificar(luz._lotes.size() > 0, "casas con sombra")
	var antes_sol: Basis = luz.sol.basis
	var rayos: int = c.relampagos
	for i in 600:
		luz._process(.5)
		c._process(.5)
	verificar(not luz.sol.basis.is_equal_approx(antes_sol), "avance en la misma etapa")
	verificar(c.relampagos == rayos and c.intensidad == 0, "sin tormenta al quedarse tomando mate")
	luz.fase("cartel", true)
	var energia: float = luz.sol.light_energy
	luz.fase("relevo")
	luz._process(6.)
	var mitad: float = luz.sol.light_energy
	luz._process(6.)
	verificar(energia > mitad and mitad > luz.sol.light_energy and luz.sol.light_energy > 0., "transición gradual")
	verificar(j.playa.luces_marquesina.all(func(l): return l.visible), "se encienden los plafones")
	luz.fase("familia", true)
	verificar(c.intensidad > 0. and c.intensidad < .2, "primeras gotas")
	luz.fase("matrimonio", true)
	verificar(j.edificio.vidrio.albedo_color.a < vidrio.a, "ventanilla despejada")
	verificar(not c.rayos_automaticos, "no truena antes del Clio")
	luz.fase("clio", true)
	verificar(not luz.sol.visible and c.intensidad > .7, "el Clio llega bajo la lluvia")
	for i in 200:
		luz._process(.1)
		c._process(.1)
	verificar(c.relampagos == rayos + 1, "relámpago de tormenta")
	luz.fase("buscar", true)
	c._process(.1)
	verificar(c.intensidad > .9 and c.humedad_piso == 1., "agua en el asfalto")
	luz.fase("amanecer", true)
	verificar(luz.sol.visible and c.intensidad < .1 and c.humedad_piso > .5, "amanece con charcos")
	if espejo:
		verificar(j.luces.cam_espejo.environment.background_color == c._base.niebla, "el espejo ve el alba")
	j.aplicar_calidad(j.ajustes.CALIDADES.Baja)
	verificar(not luz.sol.shadow_enabled, "Baja sin sombras")
	j.aplicar_calidad(j.ajustes.CALIDADES.Alta)
	verificar(luz.sol.shadow_enabled, "Alta recupera sombras")
	luz.fase("")
	verificar(j.edificio.vidrio.albedo_color == vidrio, "vuelve el vidrio original")
	verificar(not luz.sol.visible and env.background_mode == Environment.BG_COLOR, "vuelve el cielo de la portada")
	verificar(c._base == antes and c.rayos_automaticos and c.humedad_piso == 1., "clima original")
	if espejo:
		verificar(j.luces.cam_espejo.environment == espejo, "vuelve el reflejo original")
	luz.fase("buscar", true)
	c.relampago(true)
	luz.fase("")
	verificar(c._pendientes.is_empty() and c._pulsos.is_empty(), "no se lleva los truenos a la portada")
	print("EL DESVÍO · luz · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
