extends "res://pruebas/arnes.gd"
## La puesta del playón (desvio_actores.gd): Sergio en la caja cuando lo dice la tabla de tramos y una visita
## con auto a la vez, pedida con visitar(). Entra, estaciona junto al pico, alguien baja y espera; si Nico
## estorba, frena y toca bocina; al despedirla vuelve al auto y se va por donde se le pidió. Cada modelo de
## auto se arma una sola vez.
const Actores = preload("res://desvio_actores.gd")
const Tramos = preload("res://tramos.gd")
var puesta


func pasar(segundos: float, hasta := Callable()) -> bool:
	for i in ceili(segundos / DT):
		j.gente._process(DT)
		puesta._process(DT)
		if hasta.is_valid() and hasta.call():
			return true
	return not hasta.is_valid()


func probar():
	await escena()
	await campana(j, false, true)
	puesta = d.elenco
	j.nico.position = Vector3(-3, 0, 1)
	# 1. Sergio atiende la caja en los tramos que dice la tabla.
	for nombre in ["tarde", "noche"]:
		momento(j, nombre)
		var en_caja: bool = Tramos.rasgo(d.fase, "caja") == "sergio"
		ver(j.gente._actores.sergio.raiz.visible == en_caja, "Sergio en la caja en " + d.fase)
		ver(puesta.interlocutor() == ("sergio" if en_caja else ""), "con quién se habla en " + d.fase)
		ver(puesta.listo() == en_caja and not puesta.auto_actual, "sin visita en " + d.fase)
	# 2. Una visita que carga: entra, estaciona y el que baja queda junto al surtidor.
	puesta.visitar({"quien": "cliente", "auto": "rural", "gesto": "retrovisor", "llama": "chiflado"})
	ver(puesta.estado == "llega" and puesta.auto_actual != null and not puesta.listo(), "el auto entra")
	ver(puesta.interlocutor() == "cliente", "la visita es con quien se habla")
	ver(await_llega(), "bajó y llegó al punto")
	ver(j.gente.posicion("cliente").distance_to(Actores.PLAYA) < .25, "junto al surtidor")
	ver(puesta.auto_actual.position.is_equal_approx(j.playa.POS_DOS), "al lado del pico")
	ver(puesta.auto_actual.get_node("Casco").collision_layer == 1, "estacionado y sólido")
	ver(not puesta.auto_actual.get_node("Faros").visible, "con los faros apagados")
	ver(puesta.auto_actual.get_node("Pasajeros").visible, "con los pasajeros a la vista")
	# 3. Pedir otra fase no toca la visita en curso.
	var anterior: Node3D = puesta.auto_actual
	puesta.fase(d.fase)
	ver(puesta.auto_actual == anterior and puesta.listo(), "el tramo repetido no la saca")
	# 4. Se va cuando la despiden: vuelve al auto, sube y sale.
	puesta.despedir()
	ver(puesta.estado == "vuelve" and not puesta.listo(), "vuelve al auto")
	ver(pasar(60., func(): return puesta.auto_actual == null), "sale por la ruta")
	ver(puesta.estado == "" and not j.gente._actores.cliente.raiz.visible, "no queda nadie")
	ver(puesta.interlocutor() == "", "sin visita ya no hay con quién hablar")
	# 5. Si Nico está en el medio, frena y toca bocina.
	puesta.visitar({"quien": "don_oscar", "auto": "sedan", "carga": false})
	ver(pasar(40., func(): return puesta.auto_actual.position.distance_to(j.playa.POS_DOS) < 4.), "se acerca al pico")
	j.nico.position = j.playa.POS_DOS
	pasar(1.5)
	ver(puesta.estado == "llega" and puesta._bocina > 0., "frena y toca bocina")
	j.nico.position = Vector3(-3, 0, 1)
	ver(await_llega(), "sigue cuando Nico se corre")
	ver(j.gente.posicion("don_oscar").distance_to(Actores.VIDRIO) < .25, "el que no carga va a la ventanilla")
	# 6. Las otras salidas se completan.
	for hacia in ["oeste", "pueblo"]:
		puesta.visitar({"quien": "viajero", "auto": "berlina", "hacia": hacia, "desde": "este"}, true)
		ver(puesta.listo() and j.gente._actores.viajero.raiz.visible, "al retomar ya está esperando (%s)" % hacia)
		ver(not puesta.auto_actual.get_node("Faros").visible, "los faros no quedan encendidos")
		puesta.despedir()
		ver(pasar(90., func(): return puesta.auto_actual == null), "completa la salida hacia el " + hacia)
	# 7. Un modelo que ya vino no se arma de nuevo: es el mismo auto, guardado y oculto entre visitas.
	puesta.visitar({"quien": "viajero", "auto": "berlina"}, true)
	var berlina: Node3D = puesta.auto_actual
	var nodos: int = puesta.get_child_count()
	puesta.despedir()
	ver(pasar(90., func(): return puesta.auto_actual == null), "la berlina se va")
	ver(is_instance_valid(berlina) and not berlina.visible, "y queda guardada, oculta")
	ver(berlina.get_node("Casco").collision_layer == 0 and not berlina.get_meta("motor").playing, "sin cuerpo ni motor")
	puesta.visitar({"quien": "viajero", "auto": "berlina"}, true)
	ver(puesta.auto_actual == berlina and puesta.get_child_count() == nodos, "la segunda visita no arma nada")
	ver(
		berlina.visible and is_zero_approx(berlina.get_node("Puerta").rotation.y),
		"vuelve entera, con la puerta cerrada"
	)
	# Ni Julián ni Camila son visitas: nadie los trae en auto al surtidor.
	ver(not Actores.VISITA.quien in ["hombre", "mariana"], "la visita de siempre es un cliente")
	# 8. Un sitio propio y la portada.
	var sitio := Vector3(1.28, 0, -4.72)
	puesta.visitar({"quien": "viajero", "auto": "pickup", "carga": false, "sitio": sitio}, true)
	ver(j.gente.posicion("viajero").distance_to(sitio) < .05, "se para donde se le pide")
	puesta.fase("")
	ver(puesta.estado == "" and not puesta.auto_actual, "al volver a la portada no quedan autos")
	ver(not j.gente._actores.sergio.raiz.visible and not j.gente._actores.viajero.raiz.visible, "ni gente")
	await sergio_deja_la_caja()
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("ACTORES | errores=", fallos)
	quit(1 if fallos else 0)


## 9. Durante el cobro Sergio da la vuelta y espera junto a la radio, y se va sin cortar camino.
func sergio_deja_la_caja():
	var tramo := "mar_caja"
	j.nico.position = Vector3(-.16, 0, 3.72)
	await physics_frame
	await physics_frame
	puesta.fase(tramo, true)
	ver(j.gente.posicion("sergio").distance_to(Actores.SERGIO) < .05, "la primera charla, del lado del público")
	puesta.visitar({"quien": "vec_anibal", "auto": "feria"}, true)
	puesta.pasar_a_caja(false)
	var choques := []
	var cerca := INF
	for i in ceili(40. / DT):
		j.gente._process(DT)
		puesta._process(DT)
		_tocar("sergio", choques)
		_tocar("vec_anibal", choques)
		cerca = minf(cerca, j.gente.posicion("sergio").distance_to(j.gente.posicion("vec_anibal")))
		if puesta.listo() and not puesta._sergio_va:
			break
	ver(choques.is_empty(), "nadie atraviesa un mueble al ir a la caja: %s" % [choques.slice(0, 3)])
	ver(cerca > 1.2, "Sergio y el cliente no se cruzan: %.2f" % cerca)
	ver(j.gente.posicion("sergio").distance_to(Actores.SERGIO_APARTE) < .1, "Sergio espera junto a la radio")
	ver(j.gente.posicion("vec_anibal").distance_to(Actores.CAJA) < .1, "el cliente, frente a la caja")
	ver(j.gente._actores.sergio.mira == j.nico.cam, "y Sergio vuelve a mirar a Nico")
	# Sale por la puerta desde ahí, y también si lo despiden a mitad de la vuelta.
	for a_medias in [false, true]:
		if a_medias:
			puesta.fase(tramo, true)
			puesta.apartar_sergio()
			pasar(3.2)
		choques.clear()
		puesta._salir_sergio()
		for i in ceili(40. / DT):
			j.gente._process(DT)
			puesta._process(DT)
			if j.gente.posicion("sergio").z > -3.0 and puesta._sergio_sale:
				_tocar("sergio", choques)
			if not puesta._sergio_sale:
				break
		ver(choques.is_empty(), "Sergio sale sin atravesar nada (%s): %s" % [a_medias, choques.slice(0, 3)])
		ver(not puesta._sergio_sale and not j.gente._actores.sergio.raiz.visible, "y se va (%s)" % a_medias)
	# Al retomar en pleno cobro ya está de su lado.
	puesta.fase(tramo, true)
	puesta.visitar({"quien": "vec_anibal", "auto": "feria"}, true)
	puesta.pasar_a_caja(true)
	ver(j.gente.posicion("sergio").distance_to(Actores.SERGIO_APARTE) < .05, "al retomar no vuelve a la fila")
	puesta.fase("")


## Anota si el cuerpo de alguien, a la altura de la cadera, toca lo sólido del edificio.
func _tocar(quien: String, choques: Array):
	var pie: Vector3 = j.gente.posicion(quien)
	if pie.z < -3.0:
		return
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = SphereShape3D.new()
	q.shape.radius = .2
	q.transform.origin = pie + Vector3.UP * .8
	q.collision_mask = 1
	q.exclude = [j.nico.get_rid()]
	if not j.nico.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
		choques.append([quien, pie])


func await_llega() -> bool:
	return pasar(90., func(): return puesta.listo())
