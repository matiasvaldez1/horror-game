extends "res://dia.gd"
## Sábado 18 · el clímax. El apagón, las cuatro arenas, la captura y la elección.
## Esqueleto caminable: cada paso de la tabla de tramos con un objetivo de trabajo, y avanza por la acción
## que dice su fila o por el tope. El guion, las puestas y los textos los trae el paquete del día.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"sab_turno": [["tito", "", ""], ["nota", "", ""], ["sms", "", ""], ["familia", "caja", ""], ["calla", "", ""]],
	"sab_apagon":
	[["apagon", "", ""], ["irma", "", ""], ["generador", "", ""], ["fijo", "fijo", ""], ["cruza", "", ""]],
	"sab_estacion": [["arena", "", ""]],
	"sab_deposito": [["puerta", "", ""], ["revelacion", "", ""], ["salida", "", ""]],
	"sab_sendero": [["arena", "", ""]],
	"sab_tajamar": [["arena", "", ""], ["captura", "", ""]],
	"sab_final": [["eleccion", "", ""], ["entrega", "", ""], ["huida", "", ""], ["epilogo", "", ""]],
}
## Las arenas no tienen punto de control adentro: se retoma desde la entrada.
const ARENAS := ["sab_estacion", "sab_deposito", "sab_sendero", "sab_tajamar"]
## En la elección Julián repite cada tanto: es la única espera sin tope de la campaña.
const REPITE := 30.0
var _repite := 0.0


func pasos() -> Dictionary:
	return PASOS


func guarda() -> bool:
	return not d.fase in ARENAS


func paso(id: String):
	_repite = 0.0
	if d.fase == "sab_apagon" and id == "apagon":
		j.corriente.cortar("pueblo")


func espera_al_jugador() -> bool:
	return d.paso == "eleccion"


## La elección no vence: sin entrada no hay final. Entregarse y huir están siempre.
func avanzar(dt: float) -> bool:
	if d.fase == "sab_final" and d.paso == "eleccion":
		_repite -= dt
		if _repite <= 0.0:
			_repite = REPITE
			_elegir()
		return true
	return super(dt)


## Con la elección abierta el paso sigue hablando: no queda mudo.
func esperar(dt: float):
	if d.fase != "sab_final" or d.paso != "eleccion" or j.ui.modo != "dialogo":
		return
	_repite -= dt
	if _repite <= 0.0:
		_repite = REPITE
		_elegir()


func _elegir():
	var opciones := []
	var tachadas := []
	for fila in d.conciencia.opciones_final():
		if not fila[2]:
			tachadas.append(opciones.size())
		opciones.append(Copy.t("dia.opcion", {"valor": fila[0]}))
	d.hablar("eleccion", "nico", Copy.t("dia.decision", {"decision": "final"}), opciones, tachadas)


func responder(nodo: String, i: int) -> bool:
	if nodo != "eleccion":
		return super(nodo, i)
	var cual: String = d.conciencia.opciones_final()[i][0]
	if cual == "negar":
		# Negar se gasta: la pregunta vuelve, con esa respuesta tachada.
		d.datos.sab_nego = true
		d.guardar()
		_repite = 1.0
		return true
	d.datos.sab_final = cual
	d.objetivo(cual)
	return true


func avanzar_paso():
	if d.fase != "sab_final":
		super()
	elif d.paso in ["entrega", "huida"]:
		d.objetivo("epilogo")
	elif d.paso == "epilogo":
		d.terminar(d.datos.get("sab_final", "entrega"))


func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	var orden := PASOS.keys().find(id)
	if orden >= PASOS.keys().find("sab_apagon") and not (id == "sab_apagon" and hasta == "apagon"):
		d.datos.corriente = "apagon"
	if id == "sab_final" and hasta in ["entrega", "huida"]:
		d.datos.sab_final = hasta
