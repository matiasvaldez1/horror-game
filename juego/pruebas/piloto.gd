extends RefCounted
## Juega la historia solo, desde cualquier etapa y hasta un final, como un jugador apurado que ya se
## sabe el camino: usa lo que pide cada etapa, contesta las charlas y deja correr las esperas.
## Lo usan prueba_guardado.gd y prueba_romper.gd. `ruta` elige el final: "amanecer" (abre la chapa y
## llama a la comisaría) o "seguir" (deja la chapa cerrada y termina el arqueo).
var arbol: SceneTree
var j
var h
var ruta := "amanecer"
## Segundos de juego que lleva corriendo y la etapa más larga, para cazar trabas.
var corrido := 0.0
var trabado := ""
var _pausa := 0
var _etapa := ""
var _en_etapa := 0.0
## Tope de una etapa sin moverse. Las esperas más largas del juego (tareas con camionero) rondan los 400 s.
const ETAPA_MAX := 700.0


func _init(t: SceneTree):
	arbol = t


func usar(juego):
	j = juego
	h = j.historia
	_etapa = ""
	_en_etapa = 0.0
	trabado = ""


func quietos() -> bool:
	if j.playa.moviendo:
		return false
	for id in ["mariana", "hombre", "ruben", "sergio", "cliente"]:
		if j.gente.en_camino(id):
			return false
	return true


## Corre hasta que `listo` dé true o pasen `limite` segundos de juego. Devuelve si llegó.
func correr(listo: Callable, limite := 2400.0) -> bool:
	var t := 0.0
	while t < limite:
		if not is_instance_valid(j) or listo.call():
			return is_instance_valid(j)
		await arbol.physics_frame
		if not is_instance_valid(j):
			return false
		var dt: float = Engine.time_scale / float(Engine.physics_ticks_per_second)
		if paso():
			h.avanzar(.4)
			dt += .4
		t += dt
		corrido += dt
		if h.etapa != _etapa:
			_etapa = h.etapa
			_en_etapa = 0.0
		_en_etapa += dt
		if _en_etapa > ETAPA_MAX and h.etapa != "fin" and trabado == "":
			trabado = h.etapa
			printerr("PILOTO trabado en ", h.etapa, " tramo=", h.tramo, " menú=", j.ui.modo)
			return false
	return false


## Un cuadro del piloto. Devuelve true si se puede apurar la espera.
func paso() -> bool:
	if j.pausa:
		j.poner_pausa(false)
	if j.lectura != "":
		j.cerrar()
		return false
	match j.ui.modo:
		"dialogo":
			h.responder(eleccion())
			return false
		"celular":
			h.jugar()
			return false
		"inicio", "final":
			return false
		"corte":
			if h.etapa == "intro":
				h.intro_seguir = true
			return quietos()
	_pausa -= 1
	if _pausa <= 0:
		_pausa = 6
		actuar()
	return quietos() and j.ui.modo == ""


func eleccion() -> int:
	var abre := ruta == "amanecer"
	match h.pendiente:
		"importe":
			return 1
		"chapa":
			return 2
		"puerta", "negativa":
			return 0 if abre else 1
	return 0


func ir(x: float, z: float):
	j.nico.position = Vector3(x, .02, z)
	j.nico.velocity = Vector3.ZERO


func actuar():
	var e: String = h.etapa
	if e in ["turno", "tareas"]:
		if h.llama != "":
			h.accion("fijo")
			return
		for t in j.tareas.faltan(e):
			j.tareas.resolver(t)
		# El camionero tiene su prueba (prueba_mostrador): acá no viene.
		if e == "tareas" and h.cliente == "":
			h.cliente = "listo"
		return
	match e:
		"intro":
			h.intro_seguir = true
		"relevo":
			if h.tramo < 2:
				h.accion("sergio")
		"saludo":
			h.accion("mariana")
		"importe", "pico":
			h.accion("surtidor2")
		"patente":
			h.accion("auto")
		"caja":
			ir(-.16, 3.45)
			h.accion("caja")
		"ticket":
			if not j.gente.en_camino("mariana"):
				ir(-.16, 3.45)
				h.accion("ticket")
		"favor":
			h.celular()
			for c in ["0", "3", "3", "0", "OK"]:
				h.teclear(c)
		"ruben":
			ir(6.4, 3.6)
			h.accion("servicio")
		"envases":
			h.accion("ruben")
		"cierre":
			ir(-.16, 3.45)
			for id in ["frente", "servicio"]:
				var d: Dictionary = j.edificio.puertas[id]
				if d.moviendo:
					return
				if d.abierta:
					j.accion_puerta(id)
					return
			ir(-3.2, 3.65)
			h.accion("cafe")
		"monitor":
			h.accion("monitor")
		"visita", "duda":
			ir(-1.44, -2.46)
			h.accion("ventana")
		"agua":
			h.accion("cafe")
		"termo":
			if h.tramo == 0:
				h.accion("ventana")
		"llamada":
			h.accion("fijo")
		"perdida", "golpes":
			ir(7.3, 2.13)
			h.accion("servicio")
		"entrada":
			var d: Dictionary = j.edificio.puertas.servicio
			if h.tramo == 2 and d.abierta and not d.moviendo:
				ir(6.2, 3.6)
				j.accion_puerta("servicio")
		"refugio":
			ir(7.92, 2.68)
			h.accion("mariana")
		"ayuda":
			h.accion("fijo")
		"planilla":
			h.accion("planilla_relevo")
		"arqueo":
			ir(-.16, 3.45)
			h.accion("caja")
