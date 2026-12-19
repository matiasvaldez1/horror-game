extends SceneTree
## Capa de aspecto (aspecto.gd): se arma con el turno, los tres looks cambian el revelado y la resolución
## de la vista, la calidad Baja apaga lo caro y el brillo de Ajustes sigue llegando a la imagen. Lo que
## se tiene en la mano lleva el recorte y la persona de enfrente, el contraluz, sin tocar el escenario.
## Ejecutar con --headless --script res://pruebas/prueba_aspecto.gd
const Aspecto = preload("res://aspecto.gd")

var fallos := 0
var j
var a


func _initialize():
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func cuadros(n: int):
	for i in n:
		await process_frame


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	var capas := get_nodes_in_group(&"aspecto")
	verificar(capas.size() == 1, "capas de aspecto en el turno: %d" % capas.size())
	if capas.is_empty():
		quit(1)
		return
	a = capas[0]
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)

	# Lo que se arma una vez.
	verificar(a.armada, "la capa no se armó")
	verificar(a.look == Aspecto.POR_DEFECTO, "look de arranque: " + a.look)
	verificar(j.ajustes.valores.aspecto == Aspecto.POR_DEFECTO, "Ajustes sin el look de fábrica")
	verificar(Aspecto.etiquetas().keys() == Aspecto.LOOKS.keys(), "looks sin etiqueta")
	verificar(a.superficies.pueblo != null or j.afueras == null, "el pueblo quedó sin mugre: cambió su sombreador")
	if a.superficies.pueblo:
		verificar("aspecto_fuerza" in a.superficies.pueblo.shader.code, "la mugre no entró en el sombreador del pueblo")
		verificar(
			j.afueras.find_child("lote_suelo", false, false).material_override == a.superficies.pueblo,
			"otro material en el suelo"
		)
	verificar(a.filtro.get_parent() == j.pantalla, "el revelado no cuelga de la pantalla")
	verificar(a.filtro.mat.get_shader_parameter("imagen") == j.vista.get_texture(), "el revelado no lee la vista")
	verificar(a.aire.conos.multimesh.instance_count >= 6, "conos de luz: %d" % a.aire.conos.multimesh.instance_count)
	verificar(a.aire.bichos.multimesh.instance_count > 20, "motas: %d" % a.aire.bichos.multimesh.instance_count)
	verificar(not a.aire.contraluz.shadow_enabled, "el foco de la capa proyecta sombra")
	# Una sola luz propia, y con máscara: cualquier otra le pediría variantes nuevas a los materiales.
	var propias: Array = a.aire.find_children("*", "Light3D", true, false)
	verificar(propias == [a.aire.contraluz], "la capa suma luces: %s" % [propias])
	verificar(a.aire.conos.custom_aabb.has_volume(), "los conos no tienen su caja de recorte")
	verificar(a.aire.bichos.custom_aabb.has_volume(), "las motas no tienen su caja de recorte")
	verificar("sampler2D dura" not in a.filtro.mat.shader.code, "el revelado volvió a tener dos muestreadores")

	# Cada look: su camino del revelado y su resolución; la interfaz no cuelga de la vista.
	var medidas := {"Sobrio": Vector2i(576, 324), "Cinta": Vector2i(576, 324), "Consola": Vector2i(480, 270)}
	j.ajustes.calidad("Alta")
	for nombre in medidas:
		j.ajustes.cambiar("aspecto", nombre)
		await cuadros(2)
		verificar(a.look == nombre, "Ajustes no cambió el look a " + nombre)
		verificar(j.vista.size == medidas[nombre], "%s: vista de %s" % [nombre, j.vista.size])
		verificar(a.filtro.mat.get_shader_parameter("modo") == Aspecto.LOOKS[nombre].modo, nombre + ": otro revelado")
		verificar(
			a.filtro.mat.get_shader_parameter("interna") == Vector2(medidas[nombre]),
			nombre + ": revelado a otra medida"
		)
		verificar(
			j.ajustes.controles.aspecto.text == Aspecto.etiquetas()[nombre], nombre + ": el selector dice otra cosa"
		)
	verificar(not j.hud.is_ancestor_of(a.filtro) and not a.filtro.is_ancestor_of(j.hud), "el revelado alcanza al HUD")
	j.ajustes.cambiar("aspecto", "Cualquiera")
	verificar(a.look == Aspecto.POR_DEFECTO, "un look desconocido no volvió al de fábrica")
	j.ajustes.cambiar("aspecto", Aspecto.POR_DEFECTO)

	# La barra de intensidad escala el filtro final: de fábrica un escalón abajo del diseño, en cero nada.
	var grano: float = Aspecto.LOOKS[Aspecto.POR_DEFECTO].grano
	verificar(j.ajustes.valores.filtro == Aspecto.INTENSIDAD, "Ajustes sin la intensidad de fábrica")
	var puesto: float = a.filtro.mat.get_shader_parameter("grano")
	verificar(is_equal_approx(puesto, grano * Aspecto.INTENSIDAD / 100.), "grano de fábrica: %.4f" % puesto)
	j.ajustes.cambiar("filtro", 0)
	a.elegir("Cinta")
	for clave in ["grano", "vineta", "fuerza", "sangrado", "tramado"]:
		verificar(is_zero_approx(a.filtro.mat.get_shader_parameter(clave)), "intensidad 0 deja " + clave)
	a.elegir("")
	j.ajustes.cambiar("filtro", 100)
	verificar(
		is_equal_approx(a.filtro.mat.get_shader_parameter("grano"), grano), "intensidad 100 no es el diseño entero"
	)
	j.ajustes.cambiar("filtro", Aspecto.INTENSIDAD)
	verificar(j.ajustes.cifras.filtro.text == "%d%%" % Aspecto.INTENSIDAD, "la barra no muestra su valor")

	# La calidad: Baja saca el velo, los conos y las motas, manda Sobrio por el camino corto y achica la
	# vista sobre la del look, pero nunca por debajo de 216 de alto.
	j.ajustes.calidad("Baja")
	await create_timer(.5).timeout
	verificar(not a.aire.activo and not a.aire.velo.visible, "Baja dejó prendido el velo")
	verificar(not a.aire.conos.visible and not a.aire.bichos.visible, "Baja dejó prendidos los conos o las motas")
	verificar(j.vista.size == Vector2i(432, 243), "Baja con Sobrio: vista de %s" % j.vista.size)
	verificar(a.filtro.mat.get_shader_parameter("modo") == Aspecto.MODO_CORTO, "Baja con Sobrio sin el camino corto")
	a.elegir("Consola")
	verificar(j.vista.size == Vector2i(384, 216), "Baja con Consola: vista de %s" % j.vista.size)
	verificar(
		a.filtro.mat.get_shader_parameter("modo") == Aspecto.LOOKS.Consola.modo, "Baja le cambió el look a Consola"
	)
	a.elegir("")
	j.ajustes.calidad("Media")
	verificar(a.aire.velo.visible and a.aire.mat_velo.get_shader_parameter("pares") == 4, "Media sin la oclusión corta")
	j.ajustes.calidad("Alta")
	await cuadros(2)
	verificar(a.aire.velo.visible and a.aire.mat_velo.get_shader_parameter("pares") == 8, "Alta sin la oclusión entera")
	verificar(j.vista.size == Vector2i(576, 324), "Alta con Sobrio: vista de %s" % j.vista.size)
	verificar(a.filtro.mat.get_shader_parameter("modo") == 0, "Alta con Sobrio por el camino corto")

	# El brillo y las líneas de TV de Ajustes llegan al revelado, que tapa el filtro de la pantalla.
	j.ajustes.cambiar("brillo", 70)
	j.ajustes.cambiar("lineas", true)
	await cuadros(2)
	var exponente: float = a.filtro.mat.get_shader_parameter("exponente")
	verificar(is_equal_approx(exponente, j.ajustes.gamma_imagen()), "el brillo no llegó al revelado: %.3f" % exponente)
	verificar(a.filtro.mat.get_shader_parameter("trama") > 0., "las líneas de TV no llegaron al revelado")
	j.ajustes.cambiar("brillo", 50)
	j.ajustes.cambiar("lineas", false)
	await cuadros(2)
	verificar(is_equal_approx(a.filtro.mat.get_shader_parameter("exponente"), 1.), "el brillo no volvió a neutro")

	# El momento: de noche y afuera hay bruma; adentro, no. Lo que se tiene en la mano lleva el recorte.
	j.nico.position = Vector3(-9, .02, -27)
	await create_timer(1.2).timeout
	verificar(a.aire.mat_velo.get_shader_parameter("bruma") > 0., "sin bruma en el campo de noche")
	j.nico.position = Vector3(-.2, .02, 3.6)
	await create_timer(1.2).timeout
	verificar(is_zero_approx(a.aire.mat_velo.get_shader_parameter("bruma")), "bruma adentro del shop")
	var mate: RigidBody3D = j.mate.mate
	mate.global_position = j.nico.cam.global_position + j.nico.cam.global_basis * Vector3(0, -.1, -.6)
	var borde: ShaderMaterial = a.aire.mat_borde
	var vestidas := func() -> int:
		return (
			mate
			. find_children("*", "MeshInstance3D", true, false)
			. filter(func(n): return n.material_overlay == borde)
			. size()
		)
	verificar(vestidas.call() == 0, "el mate lleva el recorte sin estar en la mano")
	j.objetos.agarrar(mate)
	await create_timer(.8).timeout
	verificar(vestidas.call() > 0, "agarrar no le pone el recorte a lo que está en la mano")
	var en_mano: float = borde.get_shader_parameter("fuerza")
	verificar(en_mano > .2 and en_mano < .5, "recorte con el mate en la mano sin mirarlo: %.2f" % en_mano)
	j.objetos.inspeccionar(true)
	await create_timer(.8).timeout
	verificar(borde.get_shader_parameter("fuerza") > .95, "mirar de cerca no sube el recorte")
	verificar(a.aire.mat_velo.get_shader_parameter("foco") > .15, "mirar de cerca no apaga el fondo")
	verificar(a.filtro.mat.get_shader_parameter("foco") > .9, "mirar de cerca no desenfoca el fondo")
	for n in j.edificio.find_children("*", "MeshInstance3D", true, false):
		if n.material_overlay == borde:
			verificar(false, "el recorte alcanza al escenario: " + str(n.name))
			break
	j.objetos.inspeccionar(false)
	j.objetos.soltar()
	await create_timer(.8).timeout
	verificar(vestidas.call() == 0, "el recorte quedó puesto al soltar")
	verificar(a.filtro.mat.get_shader_parameter("foco") < .05, "el desenfoque quedó puesto al soltar")

	# Una persona enfrente y cerca recibe el contraluz, y solo ella: el foco no alumbra el escenario.
	j.nico.position = Vector3(-3.2, .02, -9.4)
	j.nico.rotation.y = -PI / 2
	j.nico.cam.rotation = Vector3.ZERO
	j.gente.ubicar("mariana", Vector3(-1.2, 0, -9.4), PI / 2)
	await create_timer(1.2).timeout
	verificar(a.aire.contraluz.visible and a.aire.contraluz.light_energy > .5, "sin contraluz con Mariana a dos metros")
	var capa: int = a.aire.contraluz.light_cull_mask
	var marcadas := 0
	for n in j.gente.find_children("*", "GeometryInstance3D", true, false):
		marcadas += int(n.layers & capa != 0)
	verificar(marcadas > 0, "la gente no lleva la capa del contraluz")
	for raiz in [j.edificio, j.playa]:
		for n in raiz.find_children("*", "GeometryInstance3D", true, false):
			if n.layers & capa != 0:
				verificar(false, "el contraluz alcanza al escenario: " + str(n.name))
				break
	j.gente.ocultar("mariana")
	await create_timer(1.2).timeout
	verificar(not a.aire.contraluz.visible, "el contraluz quedó prendido sin nadie")

	print(
		"aspecto: %d conos, %d motas" % [a.aire.conos.multimesh.instance_count, a.aire.bichos.multimesh.instance_count]
	)
	await j.apagar_audio_de_prueba()
	print("PRUEBA ASPECTO OK" if fallos == 0 else "PRUEBA ASPECTO: %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)
