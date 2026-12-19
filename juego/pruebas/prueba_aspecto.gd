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
	# Las únicas luces propias son las dos de las muestras de carga: sin energía, apagadas fuera de una
	# carga y con máscara. Una luz nueva sobre el mundo le pide variantes a cada material que toca.
	var propias: Array = a.aire.find_children("*", "Light3D", true, false)
	var bits: int = a.aire.capas_propias()
	verificar(propias.size() == 2, "la capa suma luces: %s" % [propias])
	for l: Light3D in propias:
		verificar(l.light_energy == 0. and not l.shadow_enabled, "una luz de muestra alumbra: " + str(l.name))
		verificar(l.light_cull_mask & ~bits == 0, "una luz de muestra toca el mundo: " + str(l.name))
		verificar(not l.is_visible_in_tree(), "una luz de muestra quedó prendida fuera de la carga: " + str(l.name))
	# Y ninguna luz del mundo toca las capas propias: el velo, los conos y las motas no cambian de variante.
	var entrometidas := 0
	for l: Light3D in root.find_children("*", "Light3D", true, false):
		if not l in propias and l.light_cull_mask & bits != 0:
			entrometidas += 1
	verificar(entrometidas == 0, "%d luces del mundo alumbran las capas de la capa de aspecto" % entrometidas)
	var nueva := OmniLight3D.new()
	j.mundo.add_child(nueva)
	verificar(nueva.light_cull_mask & bits == 0, "una luz nueva alumbra las capas de la capa de aspecto")
	nueva.free()
	for n: GeometryInstance3D in [a.aire.velo, a.aire.conos, a.aire.bichos]:
		verificar(n.layers == 1 << (a.aire.CAPA_VELO - 1), "%s fuera de la capa propia" % n.name)
	verificar(j.pantalla.texture == null, "la pantalla sigue dibujando la vista debajo del revelado")
	# El velo va en su capa de dibujo, que no es la de la culpa ni la del espejo de los charcos.
	verificar(a.aire.velo.layers == 1 << (a.aire.CAPA_VELO - 1), "el velo cambió de capa: %d" % a.aire.velo.layers)
	verificar(a.aire.CAPA_VELO != j.culpa.CAPA, "el velo comparte la capa de la culpa")
	verificar(j.luces.cam_espejo.cull_mask & a.aire.velo.layers == 0, "el espejo de los charcos dibuja el velo")
	verificar(j.nico.cam.cull_mask & a.aire.velo.layers != 0, "la cámara de Nico no dibuja el velo")
	verificar(a.aire.conos.custom_aabb.has_volume(), "los conos no tienen su caja de recorte")
	verificar(a.aire.bichos.custom_aabb.has_volume(), "las motas no tienen su caja de recorte")
	verificar("sampler2D dura" not in a.filtro.mat.shader.code, "el revelado volvió a tener dos muestreadores")

	# Cada look: su camino del revelado y su resolución; la interfaz no cuelga de la vista.
	var medidas := {
		"Retro": Vector2i(576, 324),
		"Sobrio": Vector2i(576, 324),
		"Cinta": Vector2i(576, 324),
		"Consola": Vector2i(480, 270)
	}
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
	verificar(
		a.aire.velo.visible and a.aire.mat_velo.get_shader_parameter("muestras") == 8, "Media sin la oclusión corta"
	)
	j.ajustes.calidad("Alta")
	await cuadros(2)
	verificar(
		a.aire.velo.visible and a.aire.mat_velo.get_shader_parameter("muestras") == 16, "Alta sin la oclusión entera"
	)
	verificar(j.vista.size == Vector2i(576, 324), "Alta con Sobrio: vista de %s" % j.vista.size)
	verificar(
		a.filtro.mat.get_shader_parameter("modo") == Aspecto.LOOKS[Aspecto.POR_DEFECTO].modo,
		"Alta con el look de fábrica por el camino corto"
	)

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
	# El fondo baja y se desenfoca, a la mitad de la primera versión: el shop se sigue leyendo detrás.
	var fondo: float = a.aire.mat_velo.get_shader_parameter("foco")
	verificar(fondo > .08 and fondo < .14, "mirar de cerca apaga el fondo en %.2f" % fondo)
	var borroso: float = a.filtro.mat.get_shader_parameter("foco")
	verificar(borroso > .4 and borroso < .6, "mirar de cerca desenfoca el fondo en %.2f" % borroso)
	for n in j.edificio.find_children("*", "MeshInstance3D", true, false):
		if n.material_overlay == borde:
			verificar(false, "el recorte alcanza al escenario: " + str(n.name))
			break
	j.objetos.inspeccionar(false)
	j.objetos.soltar()
	await create_timer(.8).timeout
	verificar(vestidas.call() == 0, "el recorte quedó puesto al soltar")
	verificar(a.filtro.mat.get_shader_parameter("foco") < .05, "el desenfoque quedó puesto al soltar")

	# Una persona enfrente y cerca recibe el contraluz, y solo ella: es una pasada sobre sus mallas.
	j.nico.position = Vector3(-3.2, .02, -9.4)
	j.nico.rotation.y = -PI / 2
	j.nico.cam.rotation = Vector3.ZERO
	j.gente.ubicar("mariana", Vector3(-1.2, 0, -9.4), PI / 2)
	await create_timer(1.2).timeout
	var contra: ShaderMaterial = a.aire.mat_contra
	var con_canto := func(raiz: Node) -> int:
		return (
			raiz
			. find_children("*", "MeshInstance3D", true, false)
			. filter(func(n): return n.material_overlay == contra)
			. size()
		)
	var mariana: Node3D = j.gente._actores["mariana"].raiz
	verificar(con_canto.call(mariana) > 0, "sin contraluz con Mariana a dos metros")
	verificar(
		contra.get_shader_parameter("fuerza") > .3, "contraluz sin fuerza: %.2f" % contra.get_shader_parameter("fuerza")
	)
	verificar(con_canto.call(j.edificio) + con_canto.call(j.playa) == 0, "el contraluz alcanza al escenario")
	var capas_antes: int = mariana.find_children("*", "GeometryInstance3D", true, false)[0].layers
	verificar(capas_antes & (1 << (j.culpa.CAPA - 1)) == 0, "el contraluz mete a la gente en la capa de la culpa")
	# La figura de la culpa no es del mundo: la capa de aspecto no la toca ni le cambia las capas.
	j.gente.solo_capa("mariana", j.culpa.CAPA)
	await create_timer(.6).timeout
	verificar(con_canto.call(mariana) == 0, "el contraluz viste a la figura de la culpa")
	for n in mariana.find_children("*", "GeometryInstance3D", true, false):
		if n.layers != 1 << (j.culpa.CAPA - 1):
			verificar(false, "la capa de aspecto le cambió las capas a la figura de la culpa: %d" % n.layers)
			break
	j.gente.solo_capa("mariana", 0)
	await create_timer(1.2).timeout
	verificar(con_canto.call(mariana) > 0, "el contraluz no vuelve cuando deja de ser la figura de la culpa")
	# Sin corriente no hay lámpara que lo explique: se apaga solo.
	j.corriente.cortar("pueblo")
	await create_timer(1.6).timeout
	verificar(contra.get_shader_parameter("fuerza") < .05 or con_canto.call(mariana) == 0, "contraluz en el apagón")
	j.corriente.volver()
	await create_timer(1.6).timeout
	j.gente.ocultar("mariana")
	await create_timer(1.2).timeout
	verificar(con_canto.call(mariana) == 0, "el contraluz quedó puesto sin nadie")

	# El perfil del equipo dice qué se prende: en Mínima, ni velo ni conos ni desenfoque, y la vista del perfil.
	var e = j.ajustes.equipo
	j.ajustes.valores.automatica = true
	e.decidir({"perfil": "Mínima", "fps": 30, "ms": {"Mínima": 30.0}})
	await cuadros(2)
	verificar(not a.perfil.desenfoque and a.perfil.corto and a.perfil.velo == 0, "Mínima: %s" % [a.perfil])
	verificar(not a.aire.velo.visible and not a.aire.conos.visible, "Mínima dejó prendido el velo o los conos")
	verificar(j.vista.size == Vector2i(346, 194), "Mínima: vista de %s" % j.vista.size)
	verificar(a.filtro.mat.get_shader_parameter("interna") == Vector2(346, 194), "Mínima: revelado a otra medida")
	verificar(a.filtro.mat.get_shader_parameter("modo") == Aspecto.MODO_CORTO, "Mínima con Sobrio sin el camino corto")
	j.objetos.agarrar(mate)
	j.objetos.inspeccionar(true)
	await create_timer(.8).timeout
	verificar(is_zero_approx(a.filtro.mat.get_shader_parameter("foco")), "Mínima desenfoca el fondo")
	j.objetos.inspeccionar(false)
	j.objetos.soltar()
	e.decidir({"perfil": "Alta", "fps": 0, "ms": {"Alta": 3.0}})
	await cuadros(2)
	verificar(a.perfil.velo == 16 and a.aire.velo.visible, "volver a Alta no prende el velo")
	verificar(j.vista.size == Vector2i(576, 324), "volver a Alta: vista de %s" % j.vista.size)

	print(
		"aspecto: %d conos, %d motas" % [a.aire.conos.multimesh.instance_count, a.aire.bichos.multimesh.instance_count]
	)
	await j.apagar_audio_de_prueba()
	print("PRUEBA ASPECTO OK" if fallos == 0 else "PRUEBA ASPECTO: %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)
