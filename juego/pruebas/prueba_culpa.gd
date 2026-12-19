extends "res://pruebas/arnes.gd"
## La capa de culpa (culpa.gd): Camila como la percibe Nico. Las seis reglas de la sección 4 del guion,
## comprobadas sin ventana (las cámaras del monitor y el espejo se crean igual):
## 1. Sólo si nadie más mira, de martes a viernes (Julián y el perro no cuentan; el sábado no se consulta).
## 2. Sólo la dibujan las cámaras de Nico: una capa propia, sin la capa 1 y sin sombra.
## 3. No toca el mundo: puertas, objetos, tareas, teclas y corriente quedan idénticos. Y el archivo no nombra
##    a ningún sistema del mundo.
## 4. No deja rastro que otro confirme: las pisadas no son suciedad y se van solas.
## 5. El perro no cambia de estado.
## 6. Sólo dice dos frases.
## Y cómo se va: nunca a la vista.
const Culpa = preload("res://culpa.gd")
const Tramos = preload("res://tramos.gd")
## Por la ventanilla, del lado de afuera, y lo que mira: el fondo del edificio.
const VENTANILLA := Vector3(1.46, 0, -4.75)
const FONDO_EDIFICIO := Vector3(9.5, 1.2, -1.0)
## Junto al surtidor 2, de frente al papel de la columna.
const SURTIDOR := Vector3(3.0, 0, -9.6)
const COLUMNA := Vector3(3.0, 1.5, -10.7)
## El claro del monte y la tierra removida que mira.
const CLARO := Vector3(-6.0, 0, 44.0)
const TIERRA := Vector3(-4.0, 0, 46.0)
const PASARELA := Vector3(-50.0, 0, 55.0)
## Lo que culpa.gd no puede nombrar: sistemas del mundo, cuerpos, zonas de uso, luces y suciedad.
const PROHIBIDO := [
	"j.objetos",
	"j.edificio",
	"j.tareas",
	"j.utileria",
	"j.corriente",
	"j.perro",
	"j.animales",
	"g.action",
	"g.light",
	"ensuciar",
	"StaticBody",
	"Area3D",
	"Light3D",
	"collision_layer",
]
var c
var g
var idos := []


## Sólo la culpa y la gente: el resto del mundo no corre, así lo que cambie lo cambió ella.
func correr(segundos: float):
	for i in ceili(segundos / DT):
		c.avanzar(DT)
		g._process(DT)


func mirar(punto: Vector3):
	var hacia: Vector3 = punto - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


## Lo que la culpa no puede tocar: puertas, objetos, tareas, teclas, canilla, corriente y el perro.
func foto() -> String:
	var puertas := {}
	for id in j.edificio.puertas:
		var p: Dictionary = j.edificio.puertas[id]
		puertas[id] = [p.abierta, p.moviendo, p.hoja.position.snappedf(.001)]
	var objetos := []
	for b in j.objetos.lista:
		objetos.append([b.global_position.snappedf(.001), b.visible, b.freeze])
	var teclas := {}
	for id in j.utileria.luces:
		teclas[id] = j.utileria.luces[id].prendida
	var zonas := 0
	for a in get_nodes_in_group("interactivos"):
		if a.is_inside_tree() and a.collision_layer != 0:
			zonas += 1
	var luces := 0
	for l in j.mundo.find_children("*", "Light3D", true, false):
		if l.is_visible_in_tree() and l.light_energy > 0.0:
			luces += 1
	return var_to_str(
		{
			"puertas": puertas,
			"objetos": objetos,
			"mano": str(j.objetos.mano),
			"tareas": j.tareas.estado(),
			"teclas": teclas,
			"canilla": j.utileria.canilla,
			"corriente": j.corriente.estado,
			"perro": [j.perro.estado, j.perro._modo, j.perro.raiz.position.snappedf(.001)],
			"zonas": zonas,
			"luces": luces,
		}
	)


func solo():
	for id in g._actores:
		g.ocultar(id)


func mallas() -> Array:
	return g._actores[Culpa.ACTOR].raiz.find_children("*", "GeometryInstance3D", true, false)


func probar():
	await escena()
	await campana(j, false, true)
	c = j.culpa
	g = j.gente
	# El director y lo suyo no corren solos: esta prueba avanza a mano sólo la culpa y la gente.
	aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	c.se_fue.connect(func(id, motivo): idos.append([id, motivo]))
	# Las dos frases son del guion de cada día: si todavía no están volcadas, valen las del guion.
	Copy.t("prologo.lugar")
	for clave in Culpa.FRASES:
		if not Copy.textos.has(clave):
			Copy.textos[clave] = "Es un minuto." if clave.begins_with("miercoles") else "Dejá la puerta abierta."
	contrato()
	await uno_testigos()
	dos_camaras()
	tres_no_toca_el_mundo()
	cuatro_pisadas()
	cinco_el_perro()
	seis_dos_frases()
	como_se_va()
	sabado()
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("CULPA | errores=", fallos)
	quit(1 if fallos else 0)


func contrato():
	ver(Culpa.CAPA == 9 and Culpa.ACTOR == "mariana", "capa 9 y el actor de siempre")
	for id in Culpa.EVENTOS:
		ver(Tramos.existe(Culpa.EVENTOS[id][0]), "el tramo de %s existe" % id)
		ver(Culpa.SE_VA.has(id), "se sabe cómo se va " + id)
	ver(Culpa.FRASES == ["miercoles.clienta_pide", "viernes.camila_puerta"], "las dos frases")
	# La capa no es de nadie más: ni la de todos, ni el espejo, ni una cara, ni una habitación.
	var bit := 1 << (Culpa.CAPA - 1)
	var ajenas: int = 1 | j.luces.CAPA_ESPEJO if j.luces else 1
	for capa in [j.CAPA_DEPOSITO, j.CAPA_BANO, j.CAPA_GOMERIA]:
		ajenas |= 1 << (capa - 1)
	for i in g.RELLENO.size():
		ajenas |= 1 << (g.CAPA_CARA + i)
	ver(bit & ajenas == 0, "la capa de culpa no pisa ninguna otra")
	var a = g._actores[Culpa.ACTOR]
	ver(a != null and not a.raiz.visible and a.raiz.is_inside_tree(), "Camila está en el árbol, oculta, desde la carga")
	ver(not j.gente._actores.hombre.raiz.visible, "Julián también")
	ver(c._charco.is_inside_tree() and not c._charco.visible, "el charco está armado y oculto")
	ver(c._huellas.is_inside_tree() and not c._huellas.visible, "las pisadas están armadas y ocultas")
	# El grep del archivo: sin referencias al mundo.
	var fuente := FileAccess.get_file_as_string("res://culpa.gd")
	for palabra in PROHIBIDO:
		ver(not palabra in fuente, "culpa.gd no nombra " + palabra)
	ver(c.find_children("*", "CollisionObject3D", true, false).is_empty(), "sin cuerpos ni zonas")
	ver(c.find_children("*", "Light3D", true, false).is_empty(), "sin luces")
	ver(c.texto("mariana") == "" and not c.accion("mariana"), "no ofrece ninguna acción")


## Regla 1. Con un testigo, no aparece (miércoles y viernes). Julián a treinta metros no es testigo.
func uno_testigos():
	var casos := {
		"clienta_bano": [VENTANILLA, FONDO_EDIFICIO, "seca"],
		"entre_arboles": [CLARO, TIERRA, "seca"],
		"surtidor_empapada": [SURTIDOR, COLUMNA, "empapada"],
	}
	for id in casos:
		var caso: Array = casos[id]
		d.ir(Culpa.EVENTOS[id][0], true)
		solo()
		j.nico.position = Vector3(-3, 0, 1)
		var punto: Vector3 = caso[0]
		# Un testigo a doce metros.
		g.ubicar("cliente", punto + Vector3(-12, 0, 0), 0.0)
		ver(not c.puede(punto), "con un testigo cerca no puede: " + id)
		ver(not c.aparecer(id, punto, caso[1], caso[2]), "con un testigo, %s no aparece" % id)
		ver(c.activa() == "" and not g._actores.mariana.raiz.visible, "y no queda nadie parado")
		# A veintiocho metros, a la vista (más alto que todo lo que hay en el medio no: al ras, por la ruta).
		g.ubicar("cliente", punto + Vector3(0, 0, -28) if id != "entre_arboles" else punto + Vector3(0, 0, 28), 0.0)
		await physics_frame
		if g.ve(g._actores.cliente.ojos.global_position, punto + Vector3.UP * 1.45):
			ver(not c.aparecer(id, punto, caso[1], caso[2]), "con un testigo a 28 m que la ve, %s no aparece" % id)
		# A treinta y cinco, ya no cuenta.
		g.ubicar("cliente", punto + Vector3(0, 0, -35) if id != "entre_arboles" else punto + Vector3(0, 0, 35), 0.0)
		var sergio_en_caja: bool = Tramos.rasgo(d.fase, "caja") == "sergio"
		var en_la_estacion: bool = Vector2(punto.x - Culpa.ESTACION.x, punto.z - Culpa.ESTACION.z).length() < 42.0
		if not (sergio_en_caja and en_la_estacion):
			ver(c.aparecer(id, punto, caso[1], caso[2]), "con el testigo a 35 m, %s aparece" % id)
			ver(c.activa() == id and g._actores.mariana.raiz.visible, "y está ahí")
			ver(j.sustos.hecho(id), "queda en el registro de sustos")
			ver(j.desvio.datos.sustos[id][2] == "culpa", "como culpa")
		c.reponer({})
		ver(c.activa() == "" and not g._actores.mariana.raiz.visible, "reponer no deja a nadie")
		g.ocultar("cliente")
	# El miércoles Sergio se queda en la caja: en la estación no puede aparecer, en el claro sí.
	d.ir("mie_perro", true)
	solo()
	g.ubicar("sergio", Vector3(.3, 0, 1.15), 0.0)
	ver(Tramos.rasgo(d.fase, "caja") == "sergio", "Sergio atiende la caja en la misión del perro")
	ver(not c.aparecer("entre_arboles", SURTIDOR, COLUMNA), "con Sergio en la caja, en el playón no aparece")
	# Julián a treinta metros en el monte: aparece igual. El orden en que se lo ubica no cambia nada.
	g.ubicar("hombre", CLARO + Vector3(-30, 0, 0), 0.0)
	ver(c.puede(CLARO), "Julián no es testigo")
	ver(c.aparecer("entre_arboles", CLARO, TIERRA), "con Julián a 30 m, entre_arboles aparece")
	c.reponer({})
	g.ocultar("hombre")
	ver(c.aparecer("entre_arboles", CLARO, TIERRA), "sin Julián, también")
	g.ubicar("hombre", CLARO + Vector3(-30, 0, 0), 0.0)
	j.nico.position = CLARO + Vector3(12, 0, 0)
	mirar(CLARO + Vector3.UP * 1.4)
	correr(2.0)
	ver(c.activa() == "entre_arboles", "y que llegue Julián después no la saca")
	g.ubicar("hombre", CLARO + Vector3(-3, 0, 0), 0.0)
	correr(1.5)
	ver(c.activa() == "entre_arboles", "ni a tres metros: no la ve")
	# Con una visita en el playón, en la estación tampoco.
	c.reponer({})
	solo()
	d.ir("mie_noche", true)
	solo()
	ver(c.puede(VENTANILLA), "sola en el playón, puede")
	d.elenco.visitar({"quien": "cliente", "auto": "sedan"}, true)
	ver(not c.puede(VENTANILLA), "con un cliente en el playón, no")
	ver(not c.aparecer("clienta_bano", VENTANILLA, FONDO_EDIFICIO), "y la clienta no aparece")
	d.elenco.fase(d.fase, true)
	solo()
	# Un evento que no existe no hace nada.
	ver(not c.aparecer("fantasma", VENTANILLA, FONDO_EDIFICIO), "un evento que no es del guion no existe")


## Regla 2. Ninguna cámara ajena dibuja la capa 9; todas las de Nico sí. Activa, ninguna malla suya está
## en la capa 1 ni proyecta sombra.
func dos_camaras():
	d.ir("vie_fotos", true)
	solo()
	j.nico.position = Vector3(-3, 0, 1)
	ver(c.aparecer("surtidor_empapada", SURTIDOR, COLUMNA, "empapada"), "aparece junto al surtidor")
	var ajenas: Array = j.camaras_ajenas()
	var propias: Array = j.camaras_de_nico()
	ver(
		ajenas.size() >= 3 and not propias.is_empty(),
		"hay cámaras de las dos clases: %d y %d" % [ajenas.size(), propias.size()]
	)
	for cam: Camera3D in ajenas:
		ver(not cam.get_cull_mask_value(Culpa.CAPA), "una cámara ajena dibuja la capa de culpa: " + str(cam.get_path()))
	for cam: Camera3D in propias:
		ver(cam.get_cull_mask_value(Culpa.CAPA), "una cámara de Nico no la dibuja: " + str(cam.get_path()))
	ver(j.local.camaras().size() == 2, "las dos del monitor están entre las ajenas")
	var bit := 1 << (Culpa.CAPA - 1)
	var revisadas := 0
	for m: GeometryInstance3D in mallas() + [c._charco, c._huellas]:
		revisadas += 1
		if m.layers != bit:
			ver(false, "una malla de Camila está en otra capa: %s (%d)" % [m.get_parent().name, m.layers])
			break
		if m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			ver(false, "una malla de Camila proyecta sombra: " + str(m.get_parent().name))
			break
	ver(revisadas > 12, "se revisaron todas sus mallas: %d" % revisadas)
	# Lo que ve una cámara del mundo: ninguna malla visible de ella en una capa que esa cámara tenga.
	for cam: Camera3D in ajenas:
		for m: GeometryInstance3D in mallas():
			if m.is_visible_in_tree() and m.layers & cam.cull_mask != 0:
				ver(false, "la cámara %s la dibujaría" % cam.name)
				break
	var a = g._actores.mariana
	ver(a.variante == "empapada" and c._charco.visible, "empapada, con un charco a los pies")
	ver(c._charco.global_position.distance_to(SURTIDOR) < .1, "el charco, donde está parada")
	correr(1.0)
	ver(a.rebote == null or not a.rebote.visible, "la luz de su cara no se prende")
	ver(a.area.collision_layer == 0, "no tiene zona de uso")
	ver(
		a.raiz.find_children("*", "CollisionObject3D", true, false).all(func(n): return n.collision_layer == 0),
		"ni cuerpo"
	)
	# Mira el papel, no a Nico.
	var frente: Vector3 = a.raiz.global_transform.basis.z
	ver(frente.dot(((COLUMNA - SURTIDOR) * Vector3(1, 0, 1)).normalized()) > .8, "de frente al papel")
	ver(j.musica.vedada, "con ella, la música está vedada")
	c.reponer({})
	ver(not j.musica.vedada and not c._charco.visible, "y al irse se levanta la veda y no queda charco")
	# Una cámara ajena que se cree después también queda afuera en la próxima aparición.
	j.local.camaras()[0].set_cull_mask_value(Culpa.CAPA, true)
	c.aparecer("surtidor_empapada", SURTIDOR, COLUMNA, "empapada")
	ver(not j.local.camaras()[0].get_cull_mask_value(Culpa.CAPA), "cada aparición repasa las cámaras")
	c.reponer({})


## Regla 3. La foto del mundo, idéntica antes y después de cada evento.
func tres_no_toca_el_mundo():
	var lugares := {
		"clienta_bano": [VENTANILLA, FONDO_EDIFICIO, "seca"],
		"entre_arboles": [CLARO, TIERRA, "seca"],
		"surtidor_empapada": [SURTIDOR, COLUMNA, "empapada"],
		"claro_espaldas": [CLARO, TIERRA, "seca"],
		"pasarela_espaldas": [PASARELA, PASARELA + Vector3(-6, 0, 2), "seca"],
		"claro_ultima": [CLARO, TIERRA, "seca"],
	}
	ver(lugares.size() == Culpa.EVENTOS.size(), "todos los eventos tienen su comprobación")
	for id in Culpa.EVENTOS:
		var caso: Array = lugares[id]
		d.ir(Culpa.EVENTOS[id][0], true)
		solo()
		j.nico.position = caso[0] + Vector3(9, 0, 9)
		mirar(caso[0] + Vector3.UP * 1.4)
		var antes := foto()
		ver(c.aparecer(id, caso[0], caso[1], caso[2]), "aparece " + id)
		ver(foto() == antes, "aparecer no toca el mundo: " + id)
		correr(3.0)
		c.decir(Culpa.FRASES[0])
		c.pisadas([caso[0], caso[0] + Vector3(3, 0, 0), caso[0] + Vector3(3, 0, 4)])
		correr(3.0)
		ver(foto() == antes, "mientras está, el mundo sigue igual: " + id)
		c.desaparecer(id)
		mirar(caso[0] + Vector3(40, 0, 40))
		correr(4.0)
		# Las pisadas que Nico no llegó a ver esperan; el día las seca cuando el paso termina.
		c.secar()
		ver(c.activa() == "" and not c.hay_pisadas(), "se fue ella y se fueron las pisadas: " + id)
		ver(foto() == antes, "y el mundo quedó idéntico: " + id)
		ver(not g._actores.mariana.raiz.visible, "no queda nada suyo a la vista")
	j.hud.aviso("")


## Regla 4. Las pisadas mojadas: en la capa de culpa, no son suciedad ni tarea, y se van solas.
func cuatro_pisadas():
	d.ir("mie_noche", true)
	solo()
	var tareas := var_to_str(j.tareas.estado())
	var nodos: int = c.get_child_count()
	# Doblan la esquina del edificio y llegan a la puerta del baño.
	var camino := [Vector3(5.6, 0, -4.8), Vector3(9.4, 0, -4.9), Vector3(11.2, 0, -4.4), Vector3(11.23, 0, -1.6)]
	j.nico.position = Vector3(8.0, 0, -9.0)
	mirar(Vector3(9.4, 0, -4.9))
	c.pisadas(camino)
	ver(c.hay_pisadas() and c._huellas.multimesh.visible_instance_count > 8, "hay pisadas hasta la puerta del baño")
	ver(c._huellas.multimesh.visible_instance_count <= Culpa.PISADAS, "nunca más de las que hay armadas")
	ver(c._huellas.layers == 1 << (Culpa.CAPA - 1), "en la capa de culpa")
	ver(c.get_child_count() == nodos, "sin crear un solo nodo")
	ver(var_to_str(j.tareas.estado()) == tareas, "no entran en las tareas")
	var ultima: Vector3 = c._huellas_puntos[-1]
	ver(ultima.distance_to(Vector3(11.23, 0, -1.6)) < 1.0, "la última, frente a la puerta: " + str(ultima))
	ver(j.musica.vedada, "con las pisadas a la vista sigue el silencio")
	correr(6.0)
	ver(c.hay_pisadas() and c._huellas_vistas, "mientras Nico las mira, siguen")
	# Les da la espalda: dos segundos y el piso está seco.
	mirar(Vector3(8.0, 0, -30.0))
	correr(1.2)
	ver(c.hay_pisadas(), "un vistazo para otro lado no alcanza")
	correr(1.6)
	ver(not c.hay_pisadas(), "pasados dos segundos sin mirarlas, no hay pisadas")
	ver(not j.musica.vedada, "y la música puede volver")
	ver(var_to_str(j.tareas.estado()) == tareas, "no hay nada que trapear")
	# Si entra otro, no llega a verlas.
	mirar(Vector3(9.4, 0, -4.9))
	c.pisadas(camino)
	correr(1.0)
	ver(c.hay_pisadas(), "vuelven a estar")
	g.ubicar("cliente", Vector3(9.0, 0, -9.0), 0.0)
	correr(1.0)
	ver(not c.hay_pisadas(), "con otro a menos de doce metros no queda ninguna")
	g.ocultar("cliente")
	# Si Nico nunca las mira, tampoco quedan para siempre.
	mirar(Vector3(8.0, 0, -30.0))
	c.pisadas(camino)
	correr(Culpa.PISADAS_TOPE + 1.0)
	ver(not c.hay_pisadas(), "sin mirarlas, se van igual")


## Regla 5. El perro no reacciona: su estado no cambia con ella a metros.
func cinco_el_perro():
	d.ir("mie_perro", true)
	solo()
	var p = j.perro
	p.raiz.position = TIERRA
	var antes := [p.estado, p._modo, p._sub, p.raiz.position, p.raiz.rotation]
	j.nico.position = CLARO + Vector3(10, 0, 4)
	mirar(CLARO + Vector3.UP * 1.4)
	ver(c.aparecer("entre_arboles", CLARO, TIERRA), "la figura entre los talas, con el perro en la tierra")
	correr(6.0)
	c.desaparecer()
	mirar(CLARO + Vector3(40, 0, 0))
	correr(1.0)
	ver([p.estado, p._modo, p._sub, p.raiz.position, p.raiz.rotation] == antes, "el perro no se enteró")
	ver(c.activa() == "", "y ella ya no está")


## Regla 6. Sólo dice dos frases.
func seis_dos_frases():
	d.ir("mie_noche", true)
	solo()
	j.nico.position = Vector3(1.5, 0, -2.4)
	mirar(VENTANILLA + Vector3.UP * 1.45)
	ver(not c.decir("miercoles.clienta_pide"), "sin ella no dice nada nadie")
	ver(c.aparecer("clienta_bano", VENTANILLA, FONDO_EDIFICIO), "la clienta en la ventanilla")
	for otra in ["miercoles.nico_bano", "viernes.volante", "prologo.lugar", "", "Hola", "final.h_tarjeta_camila"]:
		j.hud.aviso("")
		ver(not c.decir(otra), "rechaza «%s»" % otra)
		ver(j.hud.texto.text == "", "y no aparece ningún texto")
	ver(c.decir("miercoles.clienta_pide"), "dice la del miércoles")
	ver(j.hud.texto.text == Copy.t("miercoles.clienta_pide"), "tal cual está en el guion: " + j.hud.texto.text)
	ver(j.ui.modo == "", "sin abrir un diálogo")
	correr(2.0)
	ver(c._silabas == 0, "la voz dura lo que dura la frase")
	ver(c.decir("viernes.camila_puerta"), "y la del viernes")
	j.hud.aviso("")
	c.reponer({})


## Cómo se va: nunca a la vista.
func como_se_va():
	var a = g._actores.mariana
	# La clienta: cuando Nico se da vuelta hacia el gancho, ya no está.
	d.ir("mie_noche", true)
	solo()
	j.nico.position = Vector3(1.5, 0, -2.4)
	mirar(VENTANILLA + Vector3.UP * 1.45)
	c.aparecer("clienta_bano", VENTANILLA, FONDO_EDIFICIO)
	idos.clear()
	correr(2.0)
	ver(c.vista() and c.activa() == "clienta_bano", "a dos pasos, por el vidrio, mientras la mira está")
	c.desaparecer()
	correr(2.0)
	ver(c.activa() == "clienta_bano" and a.raiz.visible, "pedirle que se vaya no la borra a la vista")
	mirar(Vector3(1.2, 1.2, 4.5))
	correr(.2)
	ver(c.activa() == "" and not a.raiz.visible, "Nico se da vuelta y ya no está")
	ver(idos == [["clienta_bano", "cuadro"]], "se fue de cuadro: " + str(idos))
	# Sin pedírselo también: alcanza con que la haya visto y deje de mirarla.
	mirar(VENTANILLA + Vector3.UP * 1.45)
	c.aparecer("clienta_bano", VENTANILLA, FONDO_EDIFICIO)
	correr(1.0)
	mirar(Vector3(1.2, 1.2, 4.5))
	correr(.2)
	ver(c.activa() == "", "la vio, miró para otro lado, no está")
	# Si nunca la miró, sigue ahí: se puede perder, pero no se va sola.
	c.aparecer("clienta_bano", VENTANILLA, FONDO_EDIFICIO)
	correr(5.0)
	ver(c.activa() == "clienta_bano" and not c.vista(), "sin haberla visto, sigue parada")
	c.reponer({})
	# La figura del claro: si Nico se le acerca a menos de seis metros, no hay nadie.
	d.ir("mie_perro", true)
	solo()
	j.nico.position = CLARO + Vector3(12, 0, 0)
	mirar(CLARO + Vector3.UP * 1.4)
	c.aparecer("entre_arboles", CLARO, TIERRA)
	idos.clear()
	correr(1.0)
	ver(c.activa() == "entre_arboles", "a doce metros, está")
	j.nico.position = CLARO + Vector3(5.5, 0, 0)
	correr(.1)
	ver(c.activa() == "" and idos == [["entre_arboles", "cerca"]], "a menos de seis, no: " + str(idos))
	# El viernes no se va al mirarla ni al dejar de mirarla: se queda mientras Nico esté lejos.
	d.ir("vie_fotos", true)
	solo()
	j.nico.position = SURTIDOR + Vector3(-9, 0, 5)
	mirar(SURTIDOR + Vector3.UP * 1.4)
	c.aparecer("surtidor_empapada", SURTIDOR, COLUMNA, "empapada")
	idos.clear()
	correr(9.0)
	ver(c.activa() == "surtidor_empapada" and c.vista(), "ocho segundos mirándola: sigue")
	mirar(SURTIDOR + Vector3(-40, 0, 40))
	correr(3.0)
	ver(c.activa() == "surtidor_empapada", "deja de mirarla: sigue")
	mirar(SURTIDOR + Vector3.UP * 1.4)
	j.nico.position = SURTIDOR + Vector3(-5, 0, 2)
	correr(.1)
	ver(c.activa() == "" and idos == [["surtidor_empapada", "cerca"]], "se acerca: no hay nadie " + str(idos))
	ver(not c._charco.visible, "y el piso está seco")
	# Si llega alguien, tampoco.
	j.nico.position = SURTIDOR + Vector3(-9, 0, 5)
	c.aparecer("surtidor_empapada", SURTIDOR, COLUMNA, "empapada")
	idos.clear()
	correr(1.0)
	g.ubicar("cliente", SURTIDOR + Vector3(8, 0, 0), 0.0)
	correr(1.1)
	ver(c.activa() == "" and idos == [["surtidor_empapada", "testigo"]], "con otro cerca no está: " + str(idos))
	g.ocultar("cliente")


## El sábado no se consulta a nadie: aparece con Julián a metros, de espaldas, y se queda.
func sabado():
	for id in ["claro_espaldas", "pasarela_espaldas", "claro_ultima"]:
		d.ir(Culpa.EVENTOS[id][0], true)
		solo()
		var punto := PASARELA if id == "pasarela_espaldas" else CLARO
		var tierra := punto + Vector3(-3, 0, 3)
		g.ubicar("hombre", punto + Vector3(4, 0, -2), 0.0)
		j.nico.position = punto + Vector3(2.5, 0, -5)
		mirar(punto + Vector3.UP * 1.4)
		ver(c.aparecer(id, punto, tierra), "con Julián a cuatro metros, aparece: " + id)
		var a = g._actores.mariana
		ver(a.variante == "seca", "como estaba el jueves")
		# De espaldas a Nico: lo que mira queda del otro lado.
		var frente: Vector3 = a.raiz.global_transform.basis.z
		var hacia_nico: Vector3 = (j.nico.position - punto).normalized()
		ver(frente.dot(hacia_nico) < -.3, "de espaldas a Nico: %.2f" % frente.dot(hacia_nico))
		idos.clear()
		correr(4.0)
		ver(c.activa() == id, "Nico a tres metros y Julián al lado: sigue ahí")
		mirar(punto + Vector3(40, 0, -40))
		correr(3.0)
		ver(c.activa() == id, "y si no la mira, también")
		var julian := [g._actores.hombre.raiz.position, g._actores.hombre.vigila, g._actores.hombre.mira]
		correr(1.0)
		ver(
			[g._actores.hombre.raiz.position, g._actores.hombre.vigila, g._actores.hombre.mira] == julian,
			"Julián no reacciona"
		)
		# El día la saca: se va cuando Nico no la tiene en cuadro.
		mirar(punto + Vector3.UP * 1.4)
		correr(.5)
		c.desaparecer(id)
		correr(1.0)
		ver(c.activa() == id, "a la vista no se borra")
		mirar(punto + Vector3(40, 0, -40))
		correr(.2)
		ver(c.activa() == "" and idos == [[id, "cuadro"]], "se va fuera de cuadro: " + str(idos))
		g.ocultar("hombre")
