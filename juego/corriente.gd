extends Node
## El único dueño de la corriente de la estación y del pueblo. Quien tenga luces o aparatos de red se
## anota con registrar() y deja de decidir solo: fuera de su aviso, nadie cambia una luz de red.
## Mínimo del corte: guarda el estado y reenvía a los avisos que ya existían en cada archivo. Los cuatro
## estados con la emergencia, los tubos al 60 % y el registro de sustos los completa el paquete de la luz.
signal cambio(estado: String)
## Qué lugares tienen corriente en cada estado. En «corte» el shop queda con la luz de emergencia.
const CON_CORRIENTE := {
	"red": ["shop", "deposito", "bano", "playon", "totem", "gomeria", "aparatos", "pueblo"],
	"corte": ["pueblo"],
	"generador": ["shop", "deposito", "bano", "aparatos", "pueblo"],
	"apagon": [],
}
## "red" | "corte" | "generador" | "apagon"
var estado := "red"
var j
## [lugar, aviso]: el aviso recibe si hay corriente en su lugar.
var _fichas: Array = []
## Parpadeos en curso: [lugar, segundos totales, segundos corridos, apagado].
var _parpadeos: Array = []


func montar(juego):
	j = juego


## Quien tenga luces de red se anota: al_cambiar(hay: bool) lo llama la corriente, y nadie más.
func registrar(lugar: String, al_cambiar: Callable):
	if not CON_CORRIENTE.red.has(lugar):
		push_error("Corriente: no hay lugar " + lugar)
		return
	_fichas.append([lugar, al_cambiar])


func registrados(lugar: String) -> int:
	var n := 0
	for f in _fichas:
		if f[0] == lugar:
			n += 1
	return n


## "shop" "deposito" "bano" "playon" "totem" "gomeria" "aparatos" "pueblo"
func hay(lugar: String) -> bool:
	if not lugar in CON_CORRIENTE[estado]:
		return false
	for p in _parpadeos:
		if p[0] == lugar and p[3]:
			return false
	return true


## "estacion" deja la estación sin red (corte); "pueblo", todo (apagón).
func cortar(alcance := "estacion", parpadeo := 0.0):
	if parpadeo > 0.0:
		parpadear("shop", parpadeo)
	_pasar("apagon" if alcance == "pueblo" else "corte")


func volver():
	_pasar("red")


## Lo llama el generador: del corte al generador y de vuelta. No saca de un apagón ni toca la red.
func generar(valor: bool):
	if valor and estado == "corte":
		_pasar("generador")
	elif not valor and estado == "generador":
		_pasar("corte")


## Un tubo viejo, la tormenta: el lugar se apaga y vuelve unas veces durante esos segundos.
func parpadear(lugar: String, segundos: float):
	if segundos <= 0.0 or not lugar in CON_CORRIENTE[estado]:
		return
	_parpadeos.append([lugar, segundos, 0.0, false])


## Deja la corriente como dicen los datos, sin transición.
func reponer(datos: Dictionary):
	var nuevo: String = datos.get("corriente", "red")
	if not CON_CORRIENTE.has(nuevo):
		nuevo = "red"
	_parpadeos.clear()
	if nuevo == estado:
		return
	estado = nuevo
	_avisar()
	cambio.emit(estado)


func avanzar(dt: float):
	for p in _parpadeos.duplicate():
		p[2] += dt
		var termino: bool = p[2] >= p[1]
		# Cinco guiños: apagado algo más largo que prendido, desparejo.
		var apagado: bool = not termino and fmod(p[2] / p[1] * 5.0, 1.0) < .55
		if termino:
			_parpadeos.erase(p)
		if apagado != p[3] or termino:
			p[3] = apagado
			_avisar(p[0])


func _pasar(nuevo: String):
	if nuevo == estado:
		return
	estado = nuevo
	if j.desvio.activo:
		j.desvio.datos.corriente = estado
	_avisar()
	cambio.emit(estado)


func _avisar(lugar := ""):
	for f in _fichas:
		if (lugar == "" or f[0] == lugar) and f[1].is_valid():
			f[1].call(hay(f[0]))


func texto(_id: String) -> String:
	return ""


func accion(_id: String) -> bool:
	return false
