extends RefCounted
## Contadores locales. Un latido por medio minuto, sin grabar teclas, coordenadas ni texto libre.
## Lo que se escribe en ritmo.csv (ver episodio.medir y herramientas/ritmo.py):
##   sesion:version=…;calidad=…;resolucion=…;letra=…;teclas=…   al empezar la partida
##   zona:<lugar>                                              la primera vez que Nico entra a un lugar
##   latido:fps:lentos:intentos:vacios:fallidas:rechazados:quieto:zona   cada 30 s de juego
##   sin_progreso:<tramo>:<mayor intervalo sin avanzar>:<segundos quieto>   al dejar cada tramo
##   rechazo:<id>, fallida:<en la mano>:<blanco>, repite:<id>   una vez por partida cada uno
##   zonas:<lugar>=<segundos>;…                                al salir
const LATIDO := 30.0
## Tres usos seguidos del mismo blanco, sin más de REPITE_ENTRE segundos entre uno y otro.
const REPITE := 3
const REPITE_ENTRE := 4.0
## Más lento que esto, Nico está quieto (m/s).
const QUIETO := .3
## Un tramo más corto que esto no deja fila de tiempo sin progresar.
const TRAMO_MINIMO := 10.0
var zonas := {}
## Segundos de juego en cada lugar en toda la partida.
var por_zona := {}
var lugar := ""
var segundos := 0.0
var cuadros := 0
var lentos := 0
var intentos := 0
var vacios := 0
var fallidas := 0
var rechazados := 0
var quieto := 0.0
var sesion := ""
## Tiempo sin progresar: el tramo en curso, cuándo avanzó por última vez, el mayor intervalo y lo quieto.
var tramo := ""
var tramo_desde := 0.0
var avance_t := 0.0
var mayor := 0.0
var quieto_tramo := 0.0
## Lo que ya se anotó (rechazo, fallida, repite): una fila por cosa y por partida.
var anotados := {}
var _ultimo_uso := ""
var _uso_t := -100.0
var _usos := 0


func zona(j) -> String:
	var p: Vector3 = j.nico.position
	if j.gomeria.interior(p):
		return "gomeria"
	if j.interior(p):
		return "bano" if p.x > 9 else ("deposito" if p.x >= 5 else "shop")
	if j.afueras and j.afueras.afuera_del_playon(p) > 0:
		return "afueras"
	return "playon"


## Lo que describe la sesión sin datos personales: versión, calidad, resolución, letra y teclas.
func cabecera(j) -> String:
	var ventana: Vector2i = j.get_window().size if j.is_inside_tree() else Vector2i.ZERO
	var v: Dictionary = j.ajustes.valores if j.get("ajustes") else {}
	var campos := [
		"version=" + str(ProjectSettings.get_setting("application/config/version", "")),
		"calidad=" + str(v.get("calidad", "")),
		"resolucion=%dx%d" % [ventana.x, ventana.y],
		"letra=" + str(v.get("letra", "")),
		"teclas=" + str(v.get("movimiento", "")),
	]
	# Ni comas ni dos puntos: la fila es CSV y el evento se parte por «:».
	return ";".join(campos).replace(",", " ").replace(":", ".")


func cuadro(j, dt: float):
	var h = j.historia
	if not h.activo or h.ensayo or h.sesion == "" or j.pausa:
		return
	if sesion != h.sesion:
		sesion = h.sesion
		zonas.clear()
		por_zona.clear()
		anotados.clear()
		lugar = ""
		tramo = ""
		_limpiar()
	segundos += dt
	cuadros += 1
	if dt > .05:
		lentos += 1
	var trabajando: bool = j.tareas.frotando if j.get("tareas") else false
	if j.nico.velocity.length() < QUIETO and not trabajando and j.ui.modo == "" and j.lectura == "":
		quieto += dt
		quieto_tramo += dt
	if cuadros % 15 == 1 or lugar == "":
		lugar = zona(j)
		if not zonas.has(lugar):
			zonas[lugar] = true
			h.medir("zona:" + lugar)
	por_zona[lugar] = float(por_zona.get(lugar, 0.0)) + dt
	if segundos >= LATIDO:
		latir(h)


func latir(h):
	if segundos >= 1.0:
		h.medir(
			(
				"latido:%d:%d:%d:%d:%d:%d:%d:%s"
				% [
					roundi(cuadros / segundos),
					lentos,
					intentos,
					vacios,
					fallidas,
					rechazados,
					roundi(quieto),
					lugar if lugar != "" else "?"
				]
			)
		)
	_limpiar()


## Al salir (al título, por la ventana o al terminar): el último latido, el tramo en curso y el tiempo por lugar.
func resumir(h):
	latir(h)
	cerrar_tramo(h, h.jugado)
	if not por_zona.is_empty():
		var partes: Array[String] = []
		for z in por_zona:
			partes.append("%s=%d" % [z, roundi(por_zona[z])])
		h.medir("zonas:" + ";".join(partes))


## Un avance de la historia (tarea, etapa u opción). Lo llama episodio.medir con el segundo jugado.
func avance(h, evento: String, t: float):
	if h.ensayo or h.sesion == "":
		return
	if evento == "etapa":
		cerrar_tramo(h, t)
		tramo = h.etapa
		tramo_desde = t
		avance_t = t
		mayor = 0.0
		quieto_tramo = 0.0
		return
	if evento.begins_with("tarea:") or evento.begins_with("opcion:"):
		mayor = maxf(mayor, t - avance_t)
		avance_t = t


func cerrar_tramo(h, t: float):
	if tramo == "" or t - tramo_desde < TRAMO_MINIMO:
		tramo = ""
		return
	mayor = maxf(mayor, t - avance_t)
	var nombre := tramo
	tramo = ""
	h.medir("sin_progreso:%s:%d:%d" % [nombre, roundi(mayor), roundi(quieto_tramo)])


## E o clic sobre un blanco que no responde a nada (sin prompt que lo explique).
func rechazo(h, id: String):
	rechazados += 1
	_anotar(h, "rechazo:" + id)


## E con algo en la mano sobre un blanco que no lo acepta: el objeto se suelta o no pasa nada.
func fallida(h, mano: String, id: String):
	fallidas += 1
	_anotar(h, "fallida:%s:%s" % [mano, id])
	usar(h, id)


## Cada uso de un blanco: tres seguidos sobre el mismo, sin pausa, es alguien que no entiende qué pasa.
func usar(h, id: String):
	var t: float = h.jugado
	if id == _ultimo_uso and t - _uso_t <= REPITE_ENTRE:
		_usos += 1
	else:
		_usos = 1
	_ultimo_uso = id
	_uso_t = t
	if _usos == REPITE:
		_anotar(h, "repite:" + id)


func _anotar(h, evento: String):
	if not h.activo or h.ensayo or h.sesion == "" or anotados.has(evento):
		return
	anotados[evento] = true
	h.medir(evento)


func _limpiar():
	cuadros = 0
	segundos = 0.0
	lentos = 0
	intentos = 0
	vacios = 0
	fallidas = 0
	rechazados = 0
	quieto = 0.0
