extends SceneTree
## La luz por aspecto (desvio_luz.gd): se mueve con la jornada, no con el reloj de la computadora. Cada tramo
## pide el aspecto de su fila en la tabla.
const Luz = preload("res://desvio_luz.gd")
const Tramos = preload("res://tramos.gd")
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
	var luz = Luz.new()
	j.mundo.add_child(luz)
	luz.montar(j)
	var env: Environment = c._env
	var antes: Dictionary = c._base.duplicate()
	var isla: OmniLight3D = j.playa.luces_marquesina.back()
	var mostrador: OmniLight3D = j.edificio.luces_shop.front()
	var potencia_isla := isla.light_energy
	var potencia_caja := mostrador.light_energy
	var color_caja := mostrador.light_color
	var vidrio: Color = j.edificio.vidrio.albedo_color
	var espejo = j.luces.cam_espejo.environment if j.luces else null
	verificar(env.background_mode == Environment.BG_COLOR and not luz.sol, "la portada conserva la noche")
	# Tarde: cielo, sol y nada de agua.
	luz.fase("mar_surtidor")
	c._process(.1)
	verificar(env.background_mode == Environment.BG_SKY and env.sky != null, "cielo de la tarde")
	verificar(luz.sol.visible and luz.sol.basis.z.y > .5, "sol todavía alto")
	verificar(luz.sol.light_color.r > luz.sol.light_color.b + .15, "luz cálida de la tarde")
	verificar(c.intensidad == 0 and c.humedad_piso == 0 and j.sonido.lluvia_db < -65, "tarde seca")
	verificar(j.playa.luces_marquesina.all(func(l): return not l.visible), "marquesina apagada")
	if j.afueras:
		verificar(luz._ventanas and luz._ventanas.albedo_color.r < .3, "ventanas sin luz")
		verificar(luz._lotes.size() > 0, "casas con sombra")
	var calido := mostrador.light_color
	verificar(calido.r > calido.b, "el tubo de la caja arranca cálido")
	j.aplicar_calidad(j.ajustes.CALIDADES.Baja)
	verificar(not luz.sol.shadow_enabled, "Baja sin sombras")
	j.aplicar_calidad(j.ajustes.CALIDADES.Alta)
	verificar(luz.sol.shadow_enabled, "Alta recupera sombras")
	var antes_sol: Basis = luz.sol.basis
	var rayos: int = c.relampagos
	for i in 600:
		luz._process(.5)
		c._process(.5)
	verificar(not luz.sol.basis.is_equal_approx(antes_sol), "avance dentro del mismo tramo")
	verificar(c.relampagos == rayos and c.intensidad == 0, "sin tormenta al quedarse tomando mate")
	# Atardecer y la entrada gradual de la tormenta.
	luz.fase("mar_caja", true)
	var horizonte: Color = luz._actual[1]
	verificar(horizonte.r > horizonte.b + .3, "al atardecer el horizonte vira al naranja")
	verificar(j.playa.luces_marquesina.all(func(l): return l.visible), "se encienden los plafones")
	var sodio := isla.light_color
	var energia: float = luz.sol.light_energy
	luz.fase("mar_tormenta")
	luz._process(6.)
	var mitad: float = luz.sol.light_energy
	var mixto := isla.light_color
	verificar(mixto.r < sodio.r and isla.light_energy > 0, "la marquesina pierde el sodio de a poco")
	luz._process(6.)
	verificar(energia > mitad and mitad > luz.sol.light_energy, "transición gradual")
	verificar(not luz.sol.visible and c.intensidad > .7 and c.rayos_automaticos, "la tormenta llega con lluvia y rayos")
	for i in 600:
		luz._process(.1)
		c._process(.1)
	verificar(c.relampagos > rayos, "relámpago de tormenta")
	c._process(.1)
	verificar(c.humedad_piso == 1., "agua en el asfalto")
	# De noche: sin rayos, tubo frío y la mezcla no pisa un corte del salón.
	j.edificio.corte_shop(true)
	luz.fase("mar_ventanilla", true)
	verificar(not c.rayos_automaticos, "de noche ya no truena sola")
	verificar(not mostrador.visible, "la mezcla no vuelve a prender los tubos durante el corte")
	j.edificio.corte_shop(false)
	verificar(
		mostrador.visible and mostrador.light_energy > 0. and mostrador.light_color.b > mostrador.light_color.r,
		"restaura tubo frío"
	)
	verificar(isla.light_color.r < mixto.r and isla.light_color.g > isla.light_color.r, "tono nocturno")
	if j.luces:
		var mascara: Image = j.luces.mascara.get_image()
		verificar(mascara.get_pixel(94, 30).b > .2 and mascara.get_pixel(64, 30).b == 0., "sombra bajo el cordón")
		j.luces.estetica("Nítida")
		verificar(j.luces.estilo == "limpia" and not env.adjustment_color_correction, "Nítida retira la curva")
		j.luces.estetica("PS2")
		verificar(env.adjustment_color_correction != null, "PS2 recupera la curva progresiva")
	# Cada tramo pide el aspecto de su fila y deriva hacia el del que sigue.
	var vistos := {}
	for f in Tramos.TRAMOS:
		luz.fase(f[0], true)
		verificar(luz.etapa == f[0] and luz._valores == Luz.ASPECTOS[f[4]], "el aspecto de %s es %s" % [f[0], f[4]])
		verificar(is_equal_approx(luz._destino.x, Luz.NOCHE[f[4]]) and luz._destino.y == 0., "cuánta noche en " + f[0])
		var sigue: String = Tramos.siguiente(f[0])
		var hacia: Array = Luz.ASPECTOS[Tramos.rasgo(sigue, "luz")] if sigue != "" else Luz.ASPECTOS[f[4]]
		verificar(luz._siguiente == hacia, "el cielo de %s deriva hacia el del tramo que sigue" % f[0])
		vistos[f[4]] = true
	verificar(vistos.size() == Luz.ASPECTOS.size(), "la tabla usa los ocho aspectos: " + str(vistos.keys()))
	if espejo:
		verificar(j.luces.cam_espejo.environment.background_color == c._base.niebla, "el espejo ve el cielo del tramo")
	luz.fase("")
	verificar(j.edificio.vidrio.albedo_color == vidrio, "vuelve el vidrio original")
	verificar(is_equal_approx(isla.light_energy, potencia_isla), "la marquesina recupera la potencia inicial")
	verificar(
		is_equal_approx(mostrador.light_energy, potencia_caja) and mostrador.light_color == color_caja,
		"vuelve el tubo de portada"
	)
	verificar(not luz.sol.visible and env.background_mode == Environment.BG_COLOR, "vuelve el cielo de la portada")
	verificar(c._base == antes and c.rayos_automaticos and c.humedad_piso == 1., "clima original")
	if espejo:
		verificar(j.luces.cam_espejo.environment == espejo, "vuelve el reflejo original")
	luz.fase("mar_tormenta", true)
	c.relampago(true)
	luz.fase("")
	verificar(c._pendientes.is_empty() and c._pulsos.is_empty(), "no se lleva los truenos a la portada")
	print("LUZ · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
