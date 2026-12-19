extends RefCounted
## La tabla de tramos de «Ahora no»: una fila por tramo, en orden de juego. Los ids son el contrato entre
## el director, la luz, el sonido, el celular, las pruebas y la medición. Nadie más lleva una lista de ids:
## lo que haga falta saber de un tramo se pregunta con Tramos.rasgo(id, columna).
## Ningún día cruza la medianoche: el reloj absoluto es dia * 1440 + minutos.
## «Hasta» es el tope del reloj dentro del tramo. «Dormido»: la gente de enfrente ya se acostó (los tramos
## que empiezan a las 22:50 o después y el cierre del miércoles). «Espera»: el tramo no sigue solo.
## [id, día, hora, hasta, luz, sonido, quién está en la caja, pueblo dormido, espera]
const TRAMOS := [
	["mar_surtidor", 0, "18:00", "18:40", "tarde", "calmo", "sergio", false, false],
	["mar_caja", 0, "18:40", "19:45", "atardecer", "calmo", "sergio", false, false],
	["mar_tormenta", 0, "19:45", "21:15", "tormenta", "inquieto", "sergio", false, false],
	["mar_ventanilla", 0, "21:15", "22:50", "noche", "calmo", "nico", false, false],
	["mar_fijo", 0, "22:50", "23:40", "noche_cerrada", "inquieto", "nico", true, false],
	["mie_turno", 1, "18:00", "19:40", "tarde", "calmo", "sergio", false, false],
	["mie_perro", 1, "19:40", "20:30", "noche", "inquieto", "sergio", false, false],
	["mie_vuelta", 1, "20:30", "21:30", "noche", "tenso", "sergio", false, false],
	["mie_noche", 1, "21:30", "23:45", "noche_cerrada", "inquieto", "nico", true, false],
	["jue_turno", 2, "18:00", "20:50", "atardecer", "inquieto", "sergio", false, false],
	["jue_corte", 2, "20:50", "21:50", "corte", "tenso", "nico", false, false],
	["jue_noticia", 2, "21:50", "22:50", "niebla", "inquieto", "nico", false, false],
	["jue_mochila", 2, "22:50", "23:50", "niebla", "inquieto", "nico", true, false],
	["vie_turno", 3, "18:00", "20:15", "atardecer", "inquieto", "sergio", false, false],
	["vie_sola", 3, "20:15", "21:40", "noche", "tenso", "nico", false, false],
	["vie_fotos", 3, "21:40", "23:00", "noche", "tenso", "nico", false, false],
	["vie_mensajes", 3, "23:00", "23:50", "noche_cerrada", "tenso", "nico", true, false],
	["sab_turno", 4, "19:30", "21:15", "atardecer", "inquieto", "nico", false, false],
	["sab_apagon", 4, "21:15", "21:30", "apagon", "tenso", "nico", false, false],
	["sab_estacion", 4, "21:30", "21:33", "apagon", "tenso", "nadie", false, false],
	["sab_deposito", 4, "21:33", "21:35", "apagon", "tenso", "nadie", false, false],
	["sab_sendero", 4, "21:35", "21:39", "apagon", "tenso", "nadie", false, false],
	["sab_tajamar", 4, "21:39", "21:42", "apagon", "tenso", "nadie", false, false],
	["sab_final", 4, "21:42", "21:50", "apagon", "tenso", "nadie", false, true],
]
const COLUMNAS := ["id", "dia", "hora", "hasta", "luz", "sonido", "caja", "dormido", "espera"]
const DIAS := ["martes", "miercoles", "jueves", "viernes", "sabado"]
const FECHAS := ["14/11/06", "15/11/06", "16/11/06", "17/11/06", "18/11/06"]


## La fila entera de un tramo. Vacía si el id no existe.
static func fila(id: String) -> Array:
	var i := orden(id)
	return [] if i < 0 else TRAMOS[i]


## La única forma de preguntar algo por tramo. Un id o una columna que no existen dejan un error a la
## vista y devuelven null: nada falla en silencio.
static func rasgo(id: String, columna: String):
	var c := COLUMNAS.find(columna)
	var f := fila(id)
	if c < 0 or f.is_empty():
		push_error("Tramos: no hay %s en %s" % [columna, id])
		return null
	return f[c]


static func existe(id: String) -> bool:
	return orden(id) >= 0


## La posición en TRAMOS. -1 si no existe.
static func orden(id: String) -> int:
	for i in TRAMOS.size():
		if TRAMOS[i][0] == id:
			return i
	return -1


## El día del tramo, de 0 (martes) a 4 (sábado). -1 si no existe.
static func dia(id: String) -> int:
	var i := orden(id)
	return -1 if i < 0 else TRAMOS[i][1]


## El tramo que sigue dentro del mismo día. "" si es el último del día o no existe.
static func siguiente(id: String) -> String:
	var i := orden(id)
	if i < 0 or i + 1 >= TRAMOS.size() or TRAMOS[i + 1][1] != TRAMOS[i][1]:
		return ""
	return TRAMOS[i + 1][0]


static func primero(d: int) -> String:
	for f in TRAMOS:
		if f[1] == d:
			return f[0]
	return ""


static func ultimo(d: int) -> String:
	var id := ""
	for f in TRAMOS:
		if f[1] == d:
			id = f[0]
	return id


## La hora de entrada, en minutos del día. -1 si no existe.
static func minutos(id: String) -> int:
	var f := fila(id)
	return -1 if f.is_empty() else reloj(f[2])


## Minutos desde el martes a las 00:00.
static func absoluto(d: int, m: int) -> int:
	return d * 1440 + m


## "21:15" en minutos del día.
static func reloj(hora: String) -> int:
	var partes := hora.split(":")
	return int(partes[0]) * 60 + int(partes[1])
