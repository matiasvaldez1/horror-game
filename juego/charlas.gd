extends RefCounted
## Conversaciones de la libreta: Nico anota lo importante de cada charla, con la hora y quién.
## episodio.hablar() avisa cada nodo de diálogo; acá se guarda la primera vez que se oyó y la
## libreta decide qué anotar con lo que se eligió. No se transcribe nada: una o dos líneas por charla.
const Copy = preload("res://copy.gd")


## Primera vez que suena un nodo de charla en la partida. [hora, quien lo dijo]
static func anotar(d, accion: String, nombre: String):
	if not d.activo or d.fase.is_empty():
		return
	var nodo := accion.trim_prefix("d/")
	if not d.datos.has("charlas"):
		d.datos.charlas = {}
	if not d.datos.charlas.has(nodo):
		d.datos.charlas[nodo] = [d.j.hud.reloj.text, nombre]


## Para otros sistemas (los vecinos, Chiquito): una anotación propia con su clave de textos.md.
## Se guarda una sola vez por clave, con la hora del reloj y el nombre como lo conoce Nico.
static func agregar(d, clave: String, nombre: String):
	if not d.datos.has("charlas_propias"):
		d.datos.charlas_propias = {}
	if not d.datos.charlas_propias.has(clave):
		d.datos.charlas_propias[clave] = [d.j.hud.reloj.text, nombre]


## Qué anota de cada nodo según lo que pasó: la clave del texto, o "" si de esa charla no anota nada.
## Lo dice el día que trajo el diálogo (dia.gd, nota_de_charla).
static func _nota(d, nodo: String) -> String:
	var clave: String = d.nota_de_charla(nodo) if d.has_method("nota_de_charla") else ""
	return Copy.t(clave) if clave != "" else ""


## [hora, quien, texto], de la más vieja a la más nueva. `quien` vacío trae todas.
static func lista(d, quien := "") -> Array:
	var r := []
	var charlas: Dictionary = d.datos.get("charlas", {})
	for nodo in charlas:
		var texto := _nota(d, nodo)
		var c: Array = charlas[nodo]
		if texto != "" and (quien == "" or c[1] == quien):
			r.append([c[0], c[1], texto])
	var propias: Dictionary = d.datos.get("charlas_propias", {})
	for clave in propias:
		var c: Array = propias[clave]
		if quien == "" or c[1] == quien:
			r.append([c[0], c[1], Copy.t(clave)])
	r.sort_custom(func(a, b): return _minutos(a[0]) < _minutos(b[0]))
	return r


## Los nombres que aparecen en las charlas anotadas, en el orden en que Nico los conoció.
static func gente(d) -> Array:
	var r := []
	for c in lista(d):
		if c[1] not in r:
			r.append(c[1])
	return r


static func _minutos(hora: String) -> int:
	return int(hora.left(2)) * 60 + int(hora.right(2))
