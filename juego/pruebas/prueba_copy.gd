extends SceneTree
## Los textos de copy/textos.md: toda clave usada existe, cada llamada completa las variables
## que pide su texto y el juego arranca sin pedir claves que no están.
## En un archivo `*_datos.gd` la clave va entera como literal entre comillas: ahí cuenta como uso cualquier
## literal que coincida exactamente con una clave definida (lo mismo que herramientas/copy.py).
const Copy = preload("res://copy.gd")
## Pruebas, panel y diagnósticos no muestran texto al jugador.
const FUERA := [
	"prueba_", "dev", "escenas_dev", "areas_dev", "capturas_", "medir_", "diagnostico_", "ensayo", "copy.gd"
]
## Plata de 2006: el mismo chequeo que herramientas/copy.py (MILES y MILES_PERMITIDOS).
const PLATA := [
	"juego/copy/textos.md", "herramientas/afiches.py", "herramientas/carteles.py", "herramientas/etiquetas.py"
]
const MILES := (
	"\\$\\s?\\d{1,3}(?:\\.\\d{3})+|\\$\\s?\\d{4,}|\\b\\d+(?:[.,]\\d+)?\\s?mil\\b"
	+ "|\\bmil\\s+(?:pesos|mangos|del\\s+ala)\\b|\\b(?:lucas?|luquitas?|palos\\s+verdes)\\b"
)
const MILES_PERMITIDOS := ["herramientas/afiches.py|$ 4.500"]
## Archivos de datos: la clave va entera como literal.
const DATOS := "_datos.gd"
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, nombre: String):
	if ok:
		return
	fallos += 1
	printerr("FALLÓ  ", nombre)


## Claves del archivo contadas a mano: si una se repite, el diccionario tiene menos.
func contar_claves() -> int:
	var regla := RegEx.create_from_string("(?m)^`[a-z0-9_.]+`\\r?$")
	return regla.search_all(FileAccess.get_file_as_string(Copy.ARCHIVO)).size()


## Variables que completa una llamada: las claves de texto del diccionario hasta su paréntesis.
func variables_dadas(src: String, desde: int) -> Array:
	var prof := 0
	var i := desde
	var comillas := ""
	while i < src.length():
		var c := src[i]
		if comillas != "":
			if c == "\\":
				i += 1
			elif c == comillas:
				comillas = ""
		elif c == '"' or c == "'":
			comillas = c
		elif c == "(":
			prof += 1
		elif c == ")":
			prof -= 1
			if prof == 0:
				break
		i += 1
	var dadas := []
	for m in RegEx.create_from_string('"(\\w+)"\\s*:').search_all(src.substr(desde, i - desde)):
		dadas.append(m.get_string(1))
	dadas.sort()
	return dadas


func pedidas(texto: String) -> Array:
	var lista := []
	for m in RegEx.create_from_string("\\{(\\w+)\\}").search_all(texto):
		# Las teclas ({tecla_usar}…) las completa Copy.t solo.
		if m.get_string(1).begins_with(Copy.GLOBAL):
			continue
		if m.get_string(1) not in lista:
			lista.append(m.get_string(1))
	lista.sort()
	return lista


## Montos en miles fuera de la lista blanca, en el guion y en los generadores de carteles.
func revisar_plata():
	var raiz := ProjectSettings.globalize_path("res://").path_join("..")
	var regla := RegEx.create_from_string(MILES)
	for rel in PLATA:
		var src := FileAccess.get_file_as_string(raiz.path_join(rel))
		verificar(src != "", "se lee %s para revisar la plata" % rel)
		var lineas := src.split("\n")
		for n in lineas.size():
			for m in regla.search_all(lineas[n]):
				var monto := m.get_string()
				verificar(
					"%s|%s" % [rel, monto] in MILES_PERMITIDOS,
					"%s:%d  plata en miles: %s (pesos de 2006)" % [rel, n + 1, monto]
				)


func ejecutar():
	var textos := Copy.leer()
	verificar(textos.size() > 500, "se leen los textos (%d)" % textos.size())
	verificar(
		contar_claves() == textos.size(),
		"ninguna clave repetida (%d claves, %d textos)" % [contar_claves(), textos.size()]
	)
	for clave in textos:
		verificar(str(textos[clave]).strip_edges() != "", "%s tiene texto" % clave)
	verificar(not "conversaciones son opcionales" in textos["campo.sin_hambre"], "el maíz no muestra notas internas")
	verificar("01" in textos["mundo.monitor.camara_01_playon"], "el playón es la cámara uno")
	verificar("02" in textos["viernes.monitor_costado"], "el costado es la cámara dos")
	for clave in ["lista.nota_cierre", "mundo.ventana.bandeja", "tareas.espejo.limpio", "mundo.cafe.doble"]:
		var texto := str(textos[clave]).to_lower()
		verificar(not ("las dos" in texto or "las seis" in texto or "relevo" in texto), "horario de campaña en " + clave)
	# Cada Copy.t del código pide una clave que existe y completa justo sus variables.
	var usadas := {}
	var uso := RegEx.create_from_string('Copy\\.t\\(\\s*"([a-z0-9_.]+)"')
	var literal := RegEx.create_from_string('"([a-z0-9_.]+)"')
	for archivo in DirAccess.get_files_at("res://"):
		if not archivo.ends_with(".gd") or FUERA.any(func(p): return archivo.begins_with(p)):
			continue
		var src := FileAccess.get_file_as_string("res://" + archivo)
		if archivo.ends_with(DATOS):
			for m in literal.search_all(src):
				if textos.has(m.get_string(1)):
					usadas[m.get_string(1)] = true
		for m in uso.search_all(src):
			var clave := m.get_string(1)
			var donde := "%s:%d" % [archivo, src.count("\n", 0, m.get_start()) + 1]
			usadas[clave] = true
			if not textos.has(clave):
				verificar(false, "%s usa %s, que no está en textos.md" % [donde, clave])
				continue
			var dadas := variables_dadas(src, m.get_start() + "Copy.t".length())
			verificar(
				dadas == pedidas(textos[clave]),
				"%s: %s pide %s y recibe %s" % [donde, clave, pedidas(textos[clave]), dadas]
			)
	verificar(usadas.size() > 500, "el código usa los textos (%d claves)" % usadas.size())
	for clave in textos:
		if not usadas.has(clave):
			print("sin uso  ", clave)
	# Con sus variables completas ningún texto deja llaves a la vista.
	for clave in textos:
		var datos := {}
		for v in pedidas(textos[clave]):
			datos[v] = "x"
		var final := Copy.t(clave, datos)
		verificar(
			not RegEx.create_from_string("\\{\\w+\\}").search(final), "%s sin variables pendientes: %s" % [clave, final]
		)
	revisar_plata()
	# El export lleva el archivo de textos.
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	verificar(presets.count("copy/textos.md") >= 2, "los presets de Windows y macOS exportan copy/textos.md")
	# El juego arranca y explora sin pedir claves que no existen.
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find(Copy.t("portada.explorar_estacion")))
	await create_timer(1.0).timeout
	verificar(
		j.hud.texto.text.begins_with("[%s]" % j.nico.movimiento),
		"el aviso de explorar sale del archivo: " + j.hud.texto.text
	)
	var acciones: Dictionary = j.nico.acciones.duplicate()
	j.nico.acciones.tomar = KEY_M
	j.nico.acciones.dejar = KEY_I
	j.nico.publicar()
	verificar("[F6]" in Copy.t("libreta.ir_diario"), "si M está ocupada se ofrece F6 para el mapa")
	verificar("[0]" in Copy.t("pausa.controles.atajos"), "si I está ocupada se ofrece 0 para bolsillos")
	j.nico.acciones = acciones
	j.nico.publicar()
	verificar(Copy.faltantes.is_empty(), "ninguna clave faltante en juego: %s" % [Copy.faltantes.keys()])
	print("COPY | textos ", textos.size(), " | usadas ", usadas.size(), " | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await create_timer(.2).timeout
	quit(0 if fallos == 0 else 1)
