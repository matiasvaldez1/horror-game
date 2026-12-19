extends SceneTree
## La luz por aspecto (desvio_luz.gd): se mueve con la jornada, no con el reloj de la computadora. Cada tramo
## pide el aspecto de su fila en la tabla, y cualquiera puede pedir otro con aspecto(nombre, segundos).
## Los ocho aspectos existen. La niebla es del entorno. El apagón es un estado propio: no es «de día» (ni
## sombras de lotes ni marquesina por la hora), los faroles se ocultan en vez de ir a cero y el cielo
## destella cada 20 a 40 s sin que exista ninguna luz: ni el ambiente ni el suelo se enteran.
const OCHO := ["tarde", "atardecer", "tormenta", "noche", "noche_cerrada", "niebla", "corte", "apagon"]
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
	await _aspectos(j, luz)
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


func _proyectan(luz) -> int:
	return luz._lotes.filter(func(l): return l.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF).size()


func _calle_visible(luz) -> int:
	return luz._calle.keys().filter(func(l): return l.visible).size()


## Los ocho aspectos con nombre, el pedido directo con fundido, la niebla, y el apagón como estado propio
## con sus destellos de cielo.
func _aspectos(j, luz):
	var c = j.clima
	var env: Environment = c._env
	var red = j.corriente
	verificar(Luz.ASPECTOS.keys().size() == 8 and OCHO.all(func(a): return Luz.ASPECTOS.has(a)), "los ocho aspectos")
	for a in OCHO:
		verificar(Luz.ASPECTOS[a].size() == 13 and Luz.NOCHE.has(a), "la fila de %s está entera" % a)
		luz.aspecto(a, 0.)
		verificar(luz.nombre == a and luz._valores == Luz.ASPECTOS[a], "aspecto(%s) entra de una" % a)
		verificar(is_equal_approx(luz._actual[12], Luz.ASPECTOS[a][12]), "niebla de %s" % a)
		verificar(luz.sol.visible == (Luz.ASPECTOS[a][5] > 0.), "el sol de %s" % a)
	# Pedido directo, con fundido: la niebla se espesa de a poco y es sólo del entorno.
	luz.aspecto("noche", 0.)
	c._process(.1)
	var seca: float = env.fog_density
	var luces_antes: int = j.mundo.find_children("*", "Light3D", true, false).size()
	luz.aspecto("niebla", 4.)
	luz._process(2.)
	c._process(.1)
	var media: float = env.fog_density
	luz._process(2.5)
	c._process(.1)
	verificar(
		seca < media and media < env.fog_density,
		"la niebla entra de a poco: %.4f %.4f %.4f" % [seca, media, env.fog_density]
	)
	verificar(env.fog_density > seca * 2.5, "y es bien más espesa que la noche")
	verificar(Luz.ASPECTOS.corte[12] == Luz.ASPECTOS.niebla[12], "el corte del jueves es con niebla")
	# De día los lotes proyectan y no hay un solo farol visible (se ocultan, no van a cero).
	luz.aspecto("tarde", 0.)
	verificar(luz._lotes.size() > 0 and _proyectan(luz) == luz._lotes.size(), "de día las casas proyectan")
	verificar(luz._calle.size() >= 4 and _calle_visible(luz) == 0, "de día los faroles están ocultos")
	verificar(
		luz._calle.keys().all(func(l): return l.light_energy > 0. and l.is_in_group("red")), "ocultos, no en cero"
	)
	verificar(not j.playa.marquesina and not luz._halos.any(func(h): return h.visible), "sin marquesina ni halos")
	# De noche, todo prendido. El apagón pedido por la corriente los oculta sin volverse «de día».
	luz.aspecto("noche_cerrada", 0.)
	verificar(
		_calle_visible(luz) == luz._calle.size() and _proyectan(luz) == 0, "de noche, faroles y sin sombras de lotes"
	)
	verificar(is_equal_approx(luz._alumbrado, 1.) and j.playa.marquesina, "alumbrado entero")
	var energias := {}
	for l in luz._calle:
		energias[l] = l.light_energy
	red.cortar("pueblo")
	verificar(luz._sin_red and luz.nombre == "noche_cerrada", "la corriente avisa el apagón; el aspecto no cambia")
	verificar(_calle_visible(luz) == 0 and is_zero_approx(luz._alumbrado), "ningún farol a la vista")
	verificar(get_nodes_in_group("red").all(func(l): return not l.visible), "ninguna luz del grupo «red» alumbra")
	verificar(_proyectan(luz) == 0, "y ningún lote proyecta: el apagón no es de día")
	verificar(j.playa.marquesina, "la marquesina sigue pedida por la hora (la apaga la corriente)")
	verificar(not luz._halos.any(func(h): return h.visible), "sin halos")
	verificar(luz._ventanas == null or luz._ventanas.albedo_color.r < .3, "ventanas a oscuras")
	for n in 40:
		luz._process(.5)
	verificar(_calle_visible(luz) == 0 and _proyectan(luz) == 0, "y sigue así con el correr del tramo")
	luz.aspecto("atardecer", 0.)
	verificar(_calle_visible(luz) == 0 and _proyectan(luz) == 0, "otro aspecto no prende nada en pleno apagón")
	luz.aspecto("noche_cerrada", 0.)
	red.volver()
	verificar(not luz._sin_red and _calle_visible(luz) == luz._calle.size(), "vuelve la red y vuelven los faroles")
	verificar(luz._calle.keys().all(func(l): return is_equal_approx(l.light_energy, energias[l])), "con su energía")
	# El aspecto «apagon» solo (sin la corriente) tampoco prende nada ni proyecta.
	var rayos: int = c.relampagos
	var truenos: int = c.truenos
	luz.aspecto("apagon", 3.)
	verificar(_calle_visible(luz) == 0 and _proyectan(luz) == 0, "el aspecto apagón se va de una")
	verificar(c._con_destellos and not c.rayos_automaticos, "con destellos de cielo y sin relámpagos")
	luz._process(3.5)
	verificar(is_equal_approx(luz._luna, 1.) and luz._mat.get_shader_parameter("luna") > .9, "algo de luna en el cielo")
	verificar(not luz.sol.visible, "sin sol")
	c._process(.1)
	var ambiente: float = env.ambient_light_energy
	var fondo: Color = env.background_color
	var visto := 0.
	var pintado := 0.
	var rayo_prendido := false
	for n in 1300:
		c._process(.1)
		luz._process(.1)
		visto = maxf(visto, c.cielo)
		pintado = maxf(pintado, luz._mat.get_shader_parameter("destello"))
		rayo_prendido = rayo_prendido or c._rayo.visible
		if not is_equal_approx(env.ambient_light_energy, ambiente) or env.background_color != fondo:
			verificar(false, "un destello de cielo tocó el ambiente")
			break
	verificar(c.destellos_cielo >= 3 and c.destellos_cielo <= 7, "en 130 s, de 3 a 7 destellos: %d" % c.destellos_cielo)
	verificar(
		visto > .5 and pintado > .5, "el cielo se aclara (%.2f) y el sombreador lo pinta (%.2f)" % [visto, pintado]
	)
	verificar(
		not rayo_prendido and c.relampagos == rayos and c.truenos == truenos, "sin rayo, sin relámpagos y sin trueno"
	)
	verificar(
		j.mundo.find_children("*", "Light3D", true, false).size() == luces_antes, "los destellos no crean ninguna luz"
	)
	verificar(_calle_visible(luz) == 0 and _proyectan(luz) == 0, "y nada proyecta en el apagón")
	# Con «menos destellos» el cielo se aclara menos.
	c.tenue = .3
	c.destello_de_cielo()
	c._process(.2)
	luz._process(.2)
	verificar(
		luz._mat.get_shader_parameter("destello") <= c.cielo * .3 + .001, "menos destellos también vale para el cielo"
	)
	c.tenue = 1.
	# Al salir del apagón se acaban.
	luz.aspecto("noche", 0.)
	verificar(
		not c._con_destellos and is_zero_approx(c.cielo) and is_zero_approx(luz._luna), "fuera del apagón no destella"
	)
	verificar(_calle_visible(luz) == luz._calle.size(), "y vuelven los faroles")
	await process_frame
