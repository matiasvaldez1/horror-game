extends RefCounted
## Todo el texto que ve el jugador sale de copy/textos.md, escrito como un guion de corrido.
## Cada texto empieza con su clave entre comillas invertidas, sola en una línea, y sigue abajo
## hasta la próxima clave o el próximo título (#). Las líneas que empiezan con > son notas para
## quien escribe y no se muestran. Las variables van entre llaves: {hora}, {nombre}.
## Uso: Copy.t("prologo.lugar") o Copy.t("lista.titulo",{"hora":"01:52"}).
const ARCHIVO := "res://copy/textos.md"
static var textos := {}
static var faltantes := {}
## Variables que cualquier texto puede pedir sin que la llamada las pase: las teclas que eligió quien
## juega ({tecla_usar}, {tecla_ronda}…). Las publica nico.gd al cargar o cambiar los controles.
const GLOBAL := "tecla_"
const TECLAS := {
	"tecla_usar": "E",
	"tecla_tomar": "R",
	"tecla_dejar": "Q",
	"tecla_inspeccionar": "Clic der.",
	"tecla_girar": "Z X",
	"tecla_enderezar": "T",
	"tecla_correr": "Shift",
	"tecla_celular": "C",
	"tecla_ronda": "Tab",
	"tecla_caminar": "WASD",
	"tecla_mapa": "M",
	"tecla_bolsillos": "I",
}
static var globales := {}


## Lee un archivo de textos y devuelve {clave: texto}. Las claves repetidas se avisan.
static func leer(ruta: String = ARCHIVO) -> Dictionary:
	var datos := {}
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		push_error("Copy: no se pudo abrir " + ruta)
		return datos
	var clave := ""
	var lineas: Array[String] = []
	var regla := RegEx.create_from_string("^`([a-z0-9_.]+)`$")
	for crudo in f.get_as_text().split("\n"):
		var linea := crudo.trim_suffix("\r").rstrip(" \t")
		var es_clave := regla.search(linea)
		if es_clave or linea.begins_with("#"):
			_guardar(datos, clave, lineas)
			clave = es_clave.get_string(1) if es_clave else ""
			lineas = []
		elif clave != "" and not linea.begins_with(">"):
			lineas.append(linea)
	_guardar(datos, clave, lineas)
	return datos


static func _guardar(datos: Dictionary, clave: String, lineas: Array[String]):
	if clave == "":
		return
	while not lineas.is_empty() and lineas[0] == "":
		lineas.pop_front()
	while not lineas.is_empty() and lineas[-1] == "":
		lineas.pop_back()
	if datos.has(clave):
		push_error("Copy: la clave %s está repetida" % clave)
	datos[clave] = "\n".join(lineas)


## El texto de una clave con sus variables reemplazadas. Si falta, avisa una vez y devuelve la clave.
static func t(clave: String, datos: Dictionary = {}) -> String:
	if textos.is_empty():
		textos = leer()
	if not textos.has(clave):
		if not faltantes.has(clave):
			faltantes[clave] = true
			push_error("Copy: falta la clave " + clave)
		return clave
	var texto: String = textos[clave]
	if GLOBAL in texto:
		var todos: Dictionary = TECLAS.merged(globales, true)
		todos.merge(datos, true)
		return texto.format(todos)
	return texto.format(datos) if not datos.is_empty() else texto


## Vuelve a leer el archivo, para probar cambios sin reiniciar.
static func recargar():
	textos = leer()
	faltantes.clear()
