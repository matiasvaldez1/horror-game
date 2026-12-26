extends RefCounted
## El modelo de la bandeja del Nokio: qué mensajes llegaron, cuáles se leyeron, qué contestó Nico y en qué
## quedó el hilo de Cami. No dibuja nada (eso es celular.gd) y no tiene tabla propia (bandeja_datos.gd).
## Todo el estado vive en datos, por id estable: datos.sms {id: "nuevo" | "leido" | "borrado"},
## datos.sms_envio {id: [opción, día, minutos]}, datos.sms_espera [ids que llegaron con el teléfono apagado
## o sin señal] y datos.cami_hilo ("" | "leido" | "borrado").
## Un mensaje entra cuando el día lo pide con llegar(id); los que «ya estaban» entran al prender el aparato.
const Copy = preload("res://copy.gd")
const Datos = preload("res://bandeja_datos.gd")
const Tramos = preload("res://tramos.gd")
## La fila de la bandeja que representa los mensajes de Cami.
const CAMI := "cami"
const ESTADOS := ["nuevo", "leido", "borrado"]
signal llego(id: String)
signal respondida(id: String, valor: String)
## Lo que pasa con el hilo: "abrio" (pasó el mensaje que cuenta), "salio" (dejó la hoja), "borro",
## "casilla" (llamó al *555) y "casilla_fin" (terminó el mensaje de voz).
signal cami(evento: String)
var j
var d
## Las tablas. Una prueba puede poner las suyas.
var tabla: Array = Datos.SMS
var hilo: Dictionary = Datos.CAMI


func montar(director, juego):
	d = director
	j = juego
	var hoja = j.hud.lector
	hoja.avance.connect(_avance)
	hoja.fin.connect(_fin)
	hoja.accion.connect(_casilla)
	hoja.salida.connect(_salio)


## Deja los diccionarios de la partida como tienen que estar. No hay nada del mundo que acomodar: la
## bandeja se lee siempre de «datos».
func reponer(datos: Dictionary):
	for clave in ["sms", "sms_envio"]:
		if not datos.get(clave) is Dictionary:
			datos[clave] = {}
	if not datos.get("sms_espera") is Array:
		datos.sms_espera = []


func _estados() -> Dictionary:
	if not d.datos.get("sms") is Dictionary:
		d.datos.sms = {}
	return d.datos.sms


func _envios() -> Dictionary:
	if not d.datos.get("sms_envio") is Dictionary:
		d.datos.sms_envio = {}
	return d.datos.sms_envio


func _espera() -> Array:
	if not d.datos.get("sms_espera") is Array:
		d.datos.sms_espera = []
	return d.datos.sms_espera


## La fila de un mensaje. Vacía si el id no existe.
func fila(id: String) -> Array:
	for f in tabla:
		if f[0] == id:
			return f
	return []


## "" si todavía no llegó; después "nuevo", "leido" o "borrado".
func estado(id: String) -> String:
	return str(_estados().get(id, ""))


func marcar(id: String, valor: String):
	if fila(id).is_empty() or not valor in ESTADOS or estado(id) == valor:
		return
	_estados()[id] = valor
	d.guardar()


## El nombre con que el aparato muestra a alguien de la agenda o a un remitente de la red.
func nombre(quien: String) -> String:
	for c in Datos.AGENDA:
		if c[0] == quien:
			return Copy.t(c[1])
	if Datos.REMITENTES.has(quien):
		return Copy.t(Datos.REMITENTES[quien])
	return Copy.t("movi.numero_privado")


func remitente(id: String) -> String:
	var f := fila(id)
	return "" if f.is_empty() else nombre(f[3])


## El texto de una clave que quizá todavía no escribió su dueño (los mensajes y el hilo entran con cada
## día): si falta, queda vacío en vez de mostrar la clave.
static func texto_de(clave: String) -> String:
	if Copy.textos.is_empty():
		Copy.textos = Copy.leer()
	return Copy.t(clave) if Copy.textos.has(clave) else ""


func texto(id: String) -> String:
	var f := fila(id)
	return "" if f.is_empty() else texto_de(f[4])


## Cuándo llegó, como lo muestra el aparato: "14/11 22:04". Corto: la hora si es de hoy; si no, el día.
func cuando(id: String, corto := false) -> String:
	var f := fila(id)
	if f.is_empty():
		return ""
	var fecha := ""
	var hora := ""
	if f[1] < 0:
		var partes: PackedStringArray = (str(f[7]) if f.size() > 7 else "").split(" ", false)
		fecha = partes[0] if partes.size() > 0 else ""
		hora = partes[1] if partes.size() > 1 else ""
	else:
		fecha = Tramos.FECHAS[clampi(f[1], 0, Tramos.FECHAS.size() - 1)].left(5)
		hora = "%02d:%02d" % [int(f[2]) / 60, int(f[2]) % 60]
	if corto:
		return hora if f[1] == d.dia and hora != "" else fecha
	return (fecha + " " + hora).strip_edges()


func _orden(f: Array, i: int) -> float:
	if f[1] < 0:
		return -100000.0 + i
	return (f[1] * 1440.0 + f[2]) * 100.0 + i


## Las filas de la bandeja de entrada, la más nueva arriba: ids de mensajes llegados y no borrados, y CAMI
## (los mensajes de ella son los más viejos: van al final) mientras no se hayan borrado.
func visibles() -> Array:
	var filas := []
	for i in tabla.size():
		var f: Array = tabla[i]
		if f[6] == "" and estado(f[0]) in ["nuevo", "leido"]:
			filas.append([_orden(f, i), f[0]])
	filas.sort_custom(func(a, b): return a[0] > b[0])
	var ids := []
	for par in filas:
		ids.append(par[1])
	if cami_visible():
		ids.append(CAMI)
	return ids


## Mensajes llegados que nadie abrió. La fila de Cami no cuenta: de ella habla cami_estado().
func sin_leer() -> int:
	var n := 0
	for f in tabla:
		if f[6] == "" and estado(f[0]) == "nuevo":
			n += 1
	return n


## Hace entrar un mensaje. Con el teléfono apagado o sin señal queda esperando y entra después, de a uno.
## Devuelve si entró ahora.
func llegar(id: String) -> bool:
	if fila(id).is_empty():
		push_error("Bandeja: no existe el mensaje " + id)
		return false
	if estado(id) != "":
		return false
	if not (j.celular.prendido() and j.celular.senal() > 0):
		if id not in _espera():
			_espera().append(id)
			d.guardar()
		return false
	_entrar(id)
	return true


## Lo que llegó con el teléfono apagado o sin señal y todavía no entró.
func pendientes_de_entrar() -> Array:
	return _espera().duplicate()


## Entra el primero de los que esperaban. Lo llama llamadas.gd cada tanto, con el aparato prendido y señal.
func entrar_pendiente() -> String:
	var cola := _espera()
	while not cola.is_empty():
		var id: String = cola.pop_front()
		if not fila(id).is_empty() and estado(id) == "":
			_entrar(id, true)
			return id
	return ""


func _entrar(id: String, en_tanda := false):
	_espera().erase(id)
	_estados()[id] = "nuevo"
	d.guardar()
	j.celular.sonar_mensaje(id, en_tanda)
	llego.emit(id)


## Al prender el aparato: lo que la red tenía guardado queda en la cola, en el orden de la tabla. Lo que
## va a otra carpeta (los del final) no es de la red: lo abre su dueño.
func prender():
	for f in tabla:
		if f[1] < 0 and f[6] == "" and estado(f[0]) == "" and f[0] not in _espera():
			_espera().append(f[0])


## Las respuestas que ofrece un mensaje: [[texto, valor, tachada]].
func respuestas(id: String) -> Array:
	var lista := []
	var f := fila(id)
	if f.is_empty():
		return lista
	for r in f[5]:
		lista.append([texto_de(r[0]), r[1], r.size() > 2 and r[2]])
	return lista


## La opción que Nico mandó. -1 si no contestó.
func respondido(id: String) -> int:
	var e = _envios().get(id)
	return int(e[0]) if e is Array and not e.is_empty() else -1


## Guarda lo que Nico contesta y le avisa al día. Una tachada no se puede elegir, y no se contesta dos
## veces. Devuelve si quedó enviada.
func responder(id: String, opcion: int) -> bool:
	var lista := respuestas(id)
	if estado(id) in ["", "borrado"] or respondido(id) >= 0:
		return false
	if opcion < 0 or opcion >= lista.size() or lista[opcion][2]:
		return false
	_envios()[id] = [opcion, d.dia, int(d.h.minutos)]
	if estado(id) == "nuevo":
		_estados()[id] = "leido"
	if d.h:
		d.h.medir("sms:" + id)
	d.guardar()
	respondida.emit(id, str(lista[opcion][1]))
	d.responder("sms:" + id, opcion)
	return true


## Lo enviado, lo más nuevo arriba: [id, texto, "día/mes hora"].
func enviados() -> Array:
	var filas := []
	var envios := _envios()
	for id in envios:
		var e: Array = envios[id]
		var lista := respuestas(id)
		if e.size() < 3 or int(e[0]) >= lista.size():
			continue
		var fecha: String = Tramos.FECHAS[clampi(int(e[1]), 0, Tramos.FECHAS.size() - 1)].left(5)
		var hora := "%02d:%02d" % [int(e[2]) / 60, int(e[2]) % 60]
		filas.append([int(e[1]) * 1440 + int(e[2]), [id, lista[int(e[0])][0], fecha + " " + hora]])
	filas.sort_custom(func(a, b): return a[0] > b[0])
	var salida := []
	for par in filas:
		salida.append(par[1])
	return salida


## Los números de la agenda que nombra un mensaje, en el orden en que aparecen: [[número, contacto]].
func numeros(id: String) -> Array:
	var t := texto(id)
	var hallados := []
	for c in Datos.AGENDA:
		var donde := t.find(c[2])
		if donde >= 0:
			hallados.append([donde, [c[2], c[0]]])
	hallados.sort_custom(func(a, b): return a[0] < b[0])
	var lista := []
	for par in hallados:
		lista.append(par[1])
	return lista


# --- El hilo de Cami ---------------------------------------------------------------------------


## En qué quedaron los mensajes de ella: "cerrados", "abrio" o "borro". Es la decisión «mensajes_cami» si
## ya se tomó; si no, lo que pasó con el hilo. Asomarse y salir antes del mensaje que cuenta no es abrir.
func cami_estado() -> String:
	var decidido: String = d.decision("mensajes_cami")
	if decidido != "":
		return decidido
	return {"leido": "abrio", "borrado": "borro"}.get(str(d.datos.get("cami_hilo", "")), "cerrados")


func cami_visible() -> bool:
	return str(d.datos.get("cami_hilo", "")) != "borrado"


## La fila de Cami no se abre hasta que un día la presente (celular.presentar): antes, «Ahora no».
func cami_abre() -> bool:
	return d.datos.get("cami_abre", false) and cami_visible()


## Abre el hilo en la hoja de lectura. La lectura cuenta recién al pasar el mensaje de hilo.corte.
func cami_abrir():
	if not cami_visible():
		return
	# La hoja se lee con el aparato en la mano: si un día la pide con el Nokio guardado, primero lo saca.
	if not j.celular.abierto:
		j.celular.presentar(CAMI, "opciones")
	# Asomarse no es leer (no decide nada), pero el cierre no puede decir «Sin abrir.».
	if d.activo:
		d.datos.cami_asomo = true
	var ofrece: bool = str(d.datos.get("cami_casilla", "")) == "" and texto_de(hilo.casilla) != ""
	(
		j
		. hud
		. leer(
			nombre(CAMI),
			texto_de(hilo.hilo),
			null,
			{
				"como": "hilo",
				"yo": Copy.t("movi.yo"),
				"fin": texto_de(hilo.fin),
				"accion": texto_de(hilo.casilla_prompt) if ofrece else "",
			}
		)
	)
	j.celular.a_la_hoja()


## Lo que avisa la hoja de lectura sólo cuenta con la campaña en marcha y el celular en la mano.
func _leyendo() -> bool:
	return d.activo and j.celular != null and j.celular.abierto


func _avance(marca: String):
	if not _leyendo():
		return
	# Haber visto la amenaza decide la confesión. El diario sólo da por leído el hilo entero.
	if j.hud.lector.como == "hilo" and j.hud.lector.progreso() == 1.0 and not d.datos.get("cami_fin", false):
		d.datos.cami_fin = true
		d.guardar()
	if marca != hilo.corte or str(d.datos.get("cami_hilo", "")) != "":
		return
	d.datos.cami_hilo = "leido"
	d.decidir("mensajes_cami", "abrio")
	d.guardar()
	cami.emit("abrio")


## Llegó al final del hilo: la casilla se ofrece ahí, una sola vez.
func _fin():
	if not _leyendo():
		return
	if j.hud.lector.como == "hilo" and str(d.datos.get("cami_casilla", "")) == "" and j.hud.lector.pie_accion != "":
		d.datos.cami_casilla = "ofrecida"


## Llamó al *555 desde el final del hilo: el mensaje de voz, letra por letra, con el ambiente bajo.
func _casilla():
	if not _leyendo() or str(d.datos.get("cami_casilla", "")) == "escucho":
		return
	d.datos.cami_casilla = "escucho"
	d.datos.vie_casilla = true
	d.guardar()
	if d.llamadas:
		d.llamadas.callar(true)
	# Se escucha el mensaje y nada más: lo que sonara de música se va antes de la primera palabra.
	if j.get("musica"):
		j.musica.callar(1.5)
	(
		j
		. hud
		. leer(
			nombre("casilla"),
			texto_de(hilo.casilla),
			null,
			{
				"como": "casilla",
				"cabeza": texto_de(hilo.casilla_cabeza),
				"fin": texto_de(hilo.casilla_fin),
				"sonidos": hilo.casilla_sonidos,
				"voz": hilo.voz,
			}
		)
	)
	cami.emit("casilla")


func _salio(como: String):
	if not d.activo:
		return
	if como == "casilla":
		if d.llamadas:
			d.llamadas.callar(false)
		cami.emit("casilla_fin")
		# Después del mensaje de voz no queda nada que elegir: el teléfono se guarda solo.
		j.cerrar()
		return
	# Vio el ofrecimiento y no llamó: «Llamar *555» no se vuelve a ofrecer.
	if str(d.datos.get("cami_casilla", "")) == "ofrecida":
		d.datos.cami_casilla = "no"
		d.datos.vie_casilla = false
		d.guardar()
	cami.emit("salio")
	j.celular.de_la_hoja()


## Borra los mensajes de los dos. El de voz queda en la casilla: nadie lo va a escuchar.
func cami_borrar():
	if not cami_visible():
		return
	d.datos.cami_hilo = "borrado"
	d.decidir("mensajes_cami", "borro")
	d.guardar()
	cami.emit("borro")
