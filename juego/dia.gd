extends RefCounted
## Lo común a los cinco días de «Ahora no». Cada día (dia_martes.gd … dia_sabado.gd) extiende esto, dice
## sus pasos en pasos() y pisa lo que necesite: es dueño de sus pasos, de sus respuestas y de sus prompts.
## Lo que hay acá es el esqueleto caminable: cada paso tiene un objetivo de trabajo y termina por una
## acción o por su tope. Ningún paso espera para siempre, salvo el que la tabla de tramos declara.
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
## Segundos de un paso: al primero la pista pasa de breve a detallada; al segundo el mundo lo resuelve.
const TOPE := [40.0, 90.0]
var j
## El director (dias.gd).
var d


func montar(juego, director):
	j = juego
	d = director


## Los pasos de cada tramo del día, en orden: {tramo: [[paso, acción, decisión]]}.
## «acción» es el id de la zona que hace avanzar el paso ("" si sólo lo resuelve el tope) y «decisión», la
## de conciencia.gd que se toma en ese paso ("" si no hay).
func pasos() -> Dictionary:
	return {}


## Topes propios de un paso: {paso: [pista, tope]}. Lo que no está usa TOPE.
func topes() -> Dictionary:
	return {}


func tope(paso: String) -> Array:
	return topes().get(paso, TOPE)


func _fila(id: String, paso: String) -> Array:
	for f in pasos().get(id, []):
		if f[0] == paso:
			return f
	return []


## La fila del paso en curso: [paso, acción, decisión]. Vacía si el paso no es de este día.
func actual() -> Array:
	return _fila(d.fase, d.paso)


func tiene(id: String, paso: String) -> bool:
	return not _fila(id, paso).is_empty()


## El primer paso de un tramo.
func primero(id: String) -> String:
	var lista: Array = pasos().get(id, [])
	return "" if lista.is_empty() else lista[0][0]


## El paso que sigue dentro del tramo. "" si era el último.
func siguiente(id: String, paso: String) -> String:
	var lista: Array = pasos().get(id, [])
	for i in lista.size():
		if lista[i][0] == paso:
			return lista[i + 1][0] if i + 1 < lista.size() else ""
	return ""


## Entra a un tramo. Con retoma reconstruye la puesta sin repetir lo vivido.
func fase(_id: String, _retoma: bool):
	pass


## Las zonas (Rect2 en X y Z) donde Nico puede estar durante un tramo: el director se las pasa a
## afueras.cerco() al entrar. Vacío: anda suelto.
func cerco(_id: String) -> Array:
	return []


## Entra a un paso (lo llama el director al cambiar el objetivo).
func paso(_id: String):
	pass


## Un cuadro del día con Nico libre. Devuelve true si el día se hizo cargo del cuadro.
func avanzar(_dt: float) -> bool:
	if Tramos.rasgo(d.fase, "espera") and espera_al_jugador():
		return false
	if d.tiempo_paso >= tope(d.paso)[1]:
		resolver()
		return true
	return false


## Un cuadro con algo abierto en pantalla (un diálogo, un papel): el reloj del paso no corre.
func esperar(_dt: float):
	pass


## En el tramo con espera, el paso que no sigue solo.
func espera_al_jugador() -> bool:
	return false


## El paso terminó, por la acción o por el tope: lo que quedó sin decidir cae en su omisión y sigue el
## paso siguiente, el tramo siguiente o el cierre del día.
func resolver():
	var f := actual()
	if not f.is_empty() and f[2] != "" and d.decision(f[2]) == "":
		omitir(f[2])
	avanzar_paso()


## Aplica la omisión de una decisión: no hacer nada es evadir.
func omitir(id: String):
	for fila in d.conciencia.DECISIONES:
		if fila[0] == id:
			d.decidir(id, fila[4])


func avanzar_paso():
	var proximo := siguiente(d.fase, d.paso)
	if proximo != "":
		d.objetivo(proximo)
		return
	var tramo := Tramos.siguiente(d.fase)
	if tramo != "":
		d.ir(tramo)
	else:
		d.cerrar_dia()


## El objetivo, detallado.
func indicacion() -> String:
	var f := actual()
	if f.is_empty():
		return ""
	if f[1] == "":
		return Copy.t("dia.objetivo_solo", {"tramo": d.fase, "paso": d.paso})
	return Copy.t("dia.objetivo_accion", {"tramo": d.fase, "paso": d.paso, "accion": f[1]})


## El objetivo, breve.
func pista() -> String:
	return Copy.t("dia.objetivo", {"tramo": d.fase, "paso": d.paso})


## Lo que dice el mundo cuando el jugador se queda quieto. "" si no hay nada que agregar.
func empujon() -> String:
	return ""


## El prompt de [E] propio del día. "" si la zona no es suya.
func texto(id: String) -> String:
	var f := actual()
	if not f.is_empty() and f[1] != "" and f[1] == id:
		return Copy.t("dia.accion", {"paso": d.paso})
	return ""


## Devuelve true sólo si el día se quedó con la acción: si no, el mundo reacciona como siempre.
func accion(id: String) -> bool:
	var f := actual()
	if f.is_empty() or f[1] == "" or f[1] != id:
		return false
	if f[2] != "" and d.decision(f[2]) == "":
		preguntar(f[2])
		return true
	resolver()
	return false


## La decisión del paso, con sus valores como respuestas de trabajo.
func preguntar(id: String):
	var opciones := []
	for valor in d.conciencia.valores(id):
		opciones.append(Copy.t("dia.opcion", {"valor": valor}))
	d.hablar("decision_" + id, "nico", Copy.t("dia.decision", {"decision": id}), opciones)


func responder(nodo: String, i: int) -> bool:
	if not nodo.begins_with("decision_"):
		return false
	var id := nodo.trim_prefix("decision_")
	var valores: Array = d.conciencia.valores(id)
	if i >= 0 and i < valores.size():
		d.decidir(id, valores[i])
	var f := actual()
	if not f.is_empty() and f[2] == id:
		avanzar_paso()
	return true


## La tecla del celular. true si el día se quedó con ella.
func celular() -> bool:
	return false


## Renglones de la hoja Pendientes.
func pendientes() -> Array:
	return []


## [minutos absolutos, clave] para la hoja Personal.
func notas() -> Array:
	return []


## Lo que Nico anota en Conversaciones de un nodo de diálogo de este día: la clave del texto, o "" si de
## esa charla no anota nada.
func nota_de_charla(_nodo: String) -> String:
	return ""


## Claves del pensamiento de cierre, según lo decidido.
func cierre() -> Array:
	return []


## Dentro de un tramo sin punto de control (una arena del sábado) el paso no guarda.
func guarda() -> bool:
	return true


## Panel y pruebas: sólo llena «datos» con lo que el día habría dejado hasta ese punto, con esas decisiones.
## Con id vacío, el día entero. El mundo lo arma después el director con reponer().
func saltar(id: String, hasta: String, banderas: Dictionary):
	var hechas: Dictionary = d.datos.get("decisiones", {})
	for tramo in pasos():
		for f in pasos()[tramo]:
			if tramo == id and f[0] == hasta:
				d.datos.decisiones = hechas
				return
			if f[2] != "" and not hechas.has(f[2]):
				hechas[f[2]] = banderas.get(f[2], _omision(f[2]))
	d.datos.decisiones = hechas


func _omision(id: String) -> String:
	for fila in d.conciencia.DECISIONES:
		if fila[0] == id:
			return fila[4]
	return ""


func limpiar():
	pass
