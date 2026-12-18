extends Node
## Director de la música de «Ahora no» (4.0). Los WAV salen de herramientas/musica.mjs; el diseño, las reglas y
## la tabla de qué pide cada momento del guion están en docs/diseno/MUSICA-4.0.md.
##
## Lo que llaman los demás (j.musica):
##   tension(nivel, segundos)   0 apaga; de 0 a 1 entran las capas de a una (grave, pulso, aguda, latido).
##   persecucion(estado)        "" apaga; "recorre", "sospecha", "persigue", "agarra".
##   pieza(id)                  "corte_luz", "captura", "final_entregarse", "final_huir". Suena una vez.
##   callar(segundos)           Corta (0) o funde todo, y olvida lo pedido.
##   vedar(valor)               La capa de culpa: con veda no suena nada, pida quien pida.
##   sonando()                  Qué suena, para las pruebas y el panel F1.
##
## Las reglas viven acá y no dependen de quien llame: una veda o un silencio del campo (campo_sonoro.silencio)
## cortan en seco y matan lo que se había pedido antes; lo que sube espera RETARDO (la música llega después de
## lo que pasa, nunca antes); baja sola bajo los diálogos; y suena un solo grupo por vez.

const BUS := "Musica"
const CARPETA := "res://musica/"
## Las capas de cada grupo, en el orden en que entran. Todas las de un grupo miden lo mismo en muestras y van
## por un solo AudioStreamSynchronized: el motor las mezcla juntas y no se pueden correr entre sí.
const GRUPOS := {
	"tension": ["tension_grave", "tension_pulso", "tension_aguda", "tension_latido"],
	"persecucion":
	["persecucion_pulso", "persecucion_aire", "persecucion_tic", "persecucion_percusion", "persecucion_ostinato"],
}
## dB de cada WAV. Con esto cada capa queda donde dice la tabla de niveles del documento (prueba_musica lo mide).
const GAIN := {
	"tension_grave": -31.0,
	"tension_pulso": -27.5,
	"tension_aguda": -39.5,
	"tension_latido": -22.5,
	"persecucion_pulso": -30.5,
	"persecucion_aire": -31.0,
	"persecucion_tic": -21.5,
	"persecucion_percusion": -23.0,
	"persecucion_ostinato": -22.0,
	"pieza_corte_luz": -19.5,
	"pieza_captura": -25.0,
	"pieza_final_entregarse": -23.5,
	"pieza_final_huir": -21.5,
}
## Persecución: cuánto suena cada capa (en el orden de GRUPOS) según lo que hace Julián. En el agarre va todo
## tres dB arriba, y a los AGARRE segundos se corta en seco.
const ESTADOS := {
	"recorre": [1.0, 1.0, 0.0, 0.0, 0.0],
	"sospecha": [1.0, 1.0, 1.0, 0.0, 0.0],
	"persigue": [1.0, .7, .7, 1.0, 1.0],
	"agarra": [1.41, 1.0, 1.0, 1.41, 1.41],
}
## Segundos que tarda en entrar lo que suma cada estado. Lo que sobra al bajar de estado se va en BAJA.
const SUBE := {"recorre": 3.0, "sospecha": 1.2, "persigue": .4, "agarra": .08}
const BAJA := 4.0
const APAGA := 2.5
const PIEZAS := {
	"corte_luz": "pieza_corte_luz",
	"captura": "pieza_captura",
	"final_entregarse": "pieza_final_entregarse",
	"final_huir": "pieza_final_huir",
}
## No anticipa: todo lo que sube espera esto desde que se lo piden. El agarre, menos: es el golpe mismo.
const RETARDO := .7
const RETARDO_AGARRE := .15
const RETARDO_PIEZA := .35
## Cuánto dura el agarre antes del corte, y cuánto más espera el hueco entre dos notas para cortar ahí.
const AGARRE := 2.2
const AGARRE_MARGEN := .25
## Después de una veda o de un silencio del campo, lo que se pidió mientras tanto espera esto antes de subir.
const RESPIRO := 4.0
## Una pieza pedida durante una veda o un silencio espera a que terminen (y el respiro); si tarda más que
## esto, se pierde: una pieza que llega tarde ya no dice nada.
const PIEZA_VENCE := 12.0
## Bajo los diálogos y los pips de voz: cuánto baja, en cuánto, y cuánto aguanta después de la última letra.
const DUCK_DB := 12.0
const HABLA_ENTRA := .15
const HABLA_SALE := 1.2
const HABLA_COLA := .6
## El corte en seco es una rampa de un cuadro de audio y recién después el stop: sin esto, cortar un grave
## en la cresta hace clic.
const CORTE := .03
const UMBRAL := .0005
## Semicorchea de la persecución, en segundos (2450 muestras a 22050 Hz).
const SEMICORCHEA := 2450.0 / 22050.0

## La capa de culpa (Camila) la prende mientras dura una aparición. Con veda no suena nada.
var vedada := false
var _j
var _fuentes := {}
var _flujos := {}
var _nivel := {}
var _meta := {}
var _vel := {}
var _parar := {}
var _pieza: AudioStreamPlayer
var _pieza_id := ""
var _pieza_pedida := ""
var _pieza_espera := 0.0
var _pieza_edad := 0.0
var _pieza_nivel := 1.0
var _pieza_vel := 0.0
var _piezas := {}
var _tension := 0.0
var _estado := ""
var _seg_sube := 2.0
var _seg_baja := 2.0
var _subiendo := false
var _espera := 0.0
var _respiro := 0.0
## Segundos desde que subió el agarre; -1 si no hay ninguno.
var _agarre := -1.0
var _reloj := Callable()
var _en_reloj := false
var _cortada := false
var _habla := 0.0
var _habla_cola := 0.0
var _mudo := false
var _campo_callado := false


func _ready():
	if AudioServer.get_bus_index(BUS) == -1:
		# audio.gd lo arma con los demás canales (CANALES); esto es por si el nodo se usa suelto.
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS)
	for grupo in GRUPOS:
		var flujo := AudioStreamSynchronized.new()
		var capas: Array = GRUPOS[grupo]
		flujo.stream_count = capas.size()
		for i in capas.size():
			flujo.set_sync_stream(i, bucle(capas[i]))
			flujo.set_sync_stream_volume(i, -80.0)
			_nivel[capas[i]] = 0.0
			_meta[capas[i]] = 0.0
			_vel[capas[i]] = 1.0
		var fuente := AudioStreamPlayer.new()
		fuente.bus = BUS
		fuente.stream = flujo
		add_child(fuente)
		_fuentes[grupo] = fuente
		_flujos[grupo] = flujo
		_parar[grupo] = -1.0
	_parar.pieza = -1.0
	for id in PIEZAS:
		_piezas[id] = load(CARPETA + PIEZAS[id] + ".wav")
	_pieza = AudioStreamPlayer.new()
	_pieza.bus = BUS
	add_child(_pieza)
	# Con el reloj único de la 4.0 (turno.registrar) corre ahí, como los demás sistemas con avanzar(), y los
	# arneses de las pruebas la mueven con j.tick(). Sin ese reloj, la mueve su propio _process.
	var j = _juego()
	if j and j.has_method("registrar"):
		j.registrar(self, 20)
		_en_reloj = true
		set_process(false)


## El WAV `id` listo para dar vueltas sin costura.
## Al dar la vuelta, el AudioStreamWAV del motor (4.6) toca la muestra de loop_end y sigue por loop_begin + 1:
## con loop_end en el largo del archivo mete una muestra de relleno en lugar de la primera, y eso es un clic
## por vuelta. Acá el bucle lleva adelante una copia de su última muestra y termina en la última de verdad, así
## que la vuelta cae justo en la primera. prueba_musica mezcla la costura con el motor y la compara.
static func bucle(id: String) -> AudioStreamWAV:
	var clip := load(CARPETA + id + ".wav") as AudioStreamWAV
	if clip == null:
		push_warning("Falta música " + id)
		return null
	var b := AudioStreamWAV.new()
	b.format = clip.format
	b.mix_rate = clip.mix_rate
	b.stereo = clip.stereo
	b.loop_mode = AudioStreamWAV.LOOP_FORWARD
	b.loop_begin = 0
	if clip.format == AudioStreamWAV.FORMAT_16_BITS and not clip.stereo:
		var datos := clip.data
		b.data = datos.slice(datos.size() - 2) + datos
		b.loop_end = datos.size() / 2
	else:
		# Importado con compresión no se puede coser: pierde una muestra por vuelta, igual en todas las capas.
		b.data = clip.data
		b.loop_end = roundi(clip.get_length() * clip.mix_rate) - 1
	return b


## Tensión de los días. 0 apaga; de 0 a 1 entran el grave, el pulso, la textura aguda y el latido, de a una
## (.25 es sólo el grave; 1, las cuatro). Sube y baja en `segundos`. Mientras hay persecución, espera.
func tension(nivel: float, segundos := 2.0) -> void:
	_tension = clampf(nivel, 0.0, 1.0)
	if _tension > 0.0:
		_pieza_pedida = ""
	if _estado == "":
		_seg_sube = maxf(segundos, .05)
		_seg_baja = maxf(segundos, .05)


## Persecución, por lo que hace Julián: "recorre" (pulso grave y aire), "sospecha" (entra el tic), "persigue"
## (percusión y ostinato) y "agarra" (todo arriba y, a los AGARRE segundos, corte en seco: no vuelve hasta
## el próximo pedido). "" la apaga. Empezar una persecución olvida la tensión que hubiera pedida.
func persecucion(estado: String) -> void:
	if estado != "" and not ESTADOS.has(estado):
		push_warning("Estado de persecución desconocido: " + estado)
		return
	# Pedir otra vez lo mismo no reinicia nada: quien llama puede hacerlo en cada cambio de Julián.
	if estado == _estado and not _cortada:
		return
	if estado != "":
		_pieza_pedida = ""
		if _estado == "":
			_tension = 0.0
	_estado = estado
	_cortada = false
	_agarre = -1.0
	# Un pedido nuevo vuelve a esperar: lo que estaba por subir era del estado anterior.
	_subiendo = false
	_seg_sube = SUBE.get(estado, 2.0)
	_seg_baja = BAJA if estado != "" else APAGA


## Corta todo y olvida lo pedido: nada vuelve hasta que alguien lo pida. Con 0 es un corte en seco (la línea
## de la revelación); con más, un fundido de esos segundos.
func callar(segundos := 0.0) -> void:
	_olvidar()
	if segundos <= 0.0:
		_cortar()
		return
	for capa in _meta:
		_meta[capa] = 0.0
		_vel[capa] = maxf(_nivel[capa], .01) / segundos
	_pieza_vel = 1.0 / segundos


## Una pieza corta, una vez: "corte_luz", "captura", "final_entregarse", "final_huir". Corta lo que sonaba y
## entra RETARDO_PIEZA después (primero se oye lo que pasó). Devuelve false si el id no existe.
func pieza(id: String) -> bool:
	if not PIEZAS.has(id):
		push_warning("Pieza de música desconocida: " + id)
		return false
	_olvidar()
	_cortar()
	_pieza_pedida = id
	_pieza_espera = RETARDO_PIEZA
	_pieza_edad = 0.0
	return true


## La capa de culpa: mientras dura una aparición de Camila no suena nada, pida quien pida. Entrar en veda
## corta en seco y mata lo pedido antes; lo que se pida durante la veda espera a que termine, y RESPIRO más.
func vedar(valor := true) -> void:
	if valor and not vedada:
		_olvidar()
		_cortar()
	vedada = valor


## Qué suena ahora. `grupo` es "", "tension", "persecucion" o "pieza"; `capas`, el nivel de cada una que
## suena (1 es su nivel de mezcla; el agarre llega a 1,41).
func sonando() -> Dictionary:
	var capas := {}
	var grupo := ""
	for g in GRUPOS:
		for capa in GRUPOS[g]:
			if _nivel[capa] > UMBRAL:
				capas[capa] = _nivel[capa]
				grupo = g
	if grupo == "" and _pieza_id != "":
		grupo = "pieza"
	return {
		"grupo": grupo,
		"capas": capas,
		"pieza": _pieza_id,
		"pieza_pedida": _pieza_pedida,
		"tension": _tension,
		"estado": _estado,
		"vedada": vedada,
		"silencio": _campo_callado,
		"habla": _habla,
		"espera": maxf(_espera, 0.0) if _subiendo else 0.0,
		"respiro": _respiro,
		"cortada": _cortada,
	}


## Para el panel F1: la música sigue sonando con el juego en pausa mientras se la prueba.
func escuchar_en_pausa(valor: bool) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS if valor else Node.PROCESS_MODE_INHERIT
	# Con el árbol en pausa el reloj único no corre: mientras se la prueba, la mueve su _process.
	set_process(valor or not _en_reloj)
	_pausar()


func _process(dt: float) -> void:
	avanzar(dt)


## Un paso del director. Lo llama _process (o el reloj único); las pruebas, a mano con el paso que quieran.
func avanzar(dt: float) -> void:
	# En pausa no corre aunque el reloj siga: la música queda donde estaba.
	if not can_process():
		return
	_escuchar(dt)
	var mudo := vedada or _campo_callado
	if _mudo and not mudo:
		_respiro = RESPIRO
	_mudo = mudo
	if not mudo:
		_respiro = maxf(0.0, _respiro - dt)
	var callado := mudo or _respiro > 0.0
	var objetivo := _objetivo(callado)
	var grupo := ""
	for g in GRUPOS:
		if objetivo.has(GRUPOS[g][0]):
			grupo = g
	# Un grupo por vez: lo que suena de otro (o una pieza) se va antes de que entre nada.
	var otro := false
	for g in GRUPOS:
		if g != grupo and (_suena(g) or _parar[g] >= 0.0):
			otro = true
	if grupo != "" and (_pieza_id != "" or _parar.pieza >= 0.0):
		otro = true
		_pieza_vel = maxf(_pieza_vel, 2.0)
	var sube := false
	for capa in _meta:
		var o: float = objetivo.get(capa, 0.0)
		if o < _meta[capa]:
			_meta[capa] = o
			_vel[capa] = 1.0 / (.6 if not objetivo.has(capa) and grupo != "" else _seg_baja)
		elif o > _meta[capa]:
			sube = true
	if sube and not otro:
		if not _subiendo:
			_subiendo = true
			_espera = RETARDO_AGARRE if _estado == "agarra" else RETARDO
		_espera -= dt
		if _espera <= 0.0:
			_subiendo = false
			for capa in objetivo:
				if objetivo[capa] > _meta[capa]:
					_meta[capa] = objetivo[capa]
					_vel[capa] = 1.0 / _seg_sube
			if _estado == "agarra":
				_agarre = 0.0
	elif not sube:
		_subiendo = false
	_agarrar(dt)
	_mover(dt)
	_tocar_pieza(dt, callado)


## El nivel que hoy le toca a cada capa según lo pedido. Vacío si no puede sonar nada.
func _objetivo(callado: bool) -> Dictionary:
	var objetivo := {}
	if callado:
		return objetivo
	if _estado != "":
		if not _cortada:
			var capas: Array = GRUPOS.persecucion
			for i in capas.size():
				objetivo[capas[i]] = ESTADOS[_estado][i]
	elif _tension > 0.0:
		var capas: Array = GRUPOS.tension
		for i in capas.size():
			objetivo[capas[i]] = clampf(_tension * capas.size() - i, 0.0, 1.0)
	return objetivo


## El agarre: todo arriba AGARRE segundos y corte en seco. Si el hueco entre dos notas llega dentro de
## AGARRE_MARGEN, corta ahí: los últimos 35 ms de cada semicorchea están vacíos y el corte no parte ninguna nota.
func _agarrar(dt: float) -> void:
	if _agarre < 0.0:
		return
	_agarre += dt
	if _agarre < AGARRE:
		return
	if _agarre < AGARRE + AGARRE_MARGEN and SEMICORCHEA - fmod(_posicion(), SEMICORCHEA) > .035:
		return
	_agarre = -1.0
	_cortada = true
	_cortar()


## Por dónde va el bucle de la persecución, en segundos. Las pruebas ponen su propio reloj en `_reloj`.
func _posicion() -> float:
	if _reloj.is_valid():
		return _reloj.call()
	var fuente: AudioStreamPlayer = _fuentes.persecucion
	return fuente.get_playback_position() + AudioServer.get_time_since_last_mix()


func _mover(dt: float) -> void:
	var baja := db_to_linear(-DUCK_DB * _habla)
	for grupo in GRUPOS:
		var fuente: AudioStreamPlayer = _fuentes[grupo]
		var flujo: AudioStreamSynchronized = _flujos[grupo]
		var capas: Array = GRUPOS[grupo]
		# Volver de una pausa antes de mirar si suena: en pausa, `playing` da falso.
		if fuente.stream_paused:
			fuente.stream_paused = false
		if _parar[grupo] >= 0.0:
			# Terminando un corte en seco: la rampa ya salió, ahora se para de verdad.
			_parar[grupo] -= dt
			if _parar[grupo] < 0.0:
				fuente.stop()
				fuente.volume_db = 0.0
			else:
				continue
		var algo := false
		for i in capas.size():
			var capa: String = capas[i]
			_nivel[capa] = move_toward(_nivel[capa], _meta[capa], _vel[capa] * dt)
			algo = algo or _nivel[capa] > UMBRAL
			flujo.set_sync_stream_volume(i, maxf(-80.0, GAIN[capa] + linear_to_db(maxf(_nivel[capa] * baja, .00001))))
		if algo and not fuente.playing:
			fuente.volume_db = 0.0
			fuente.play()
		elif not algo and fuente.playing:
			fuente.stop()


func _tocar_pieza(dt: float, callado: bool) -> void:
	if _parar.pieza >= 0.0:
		_parar.pieza -= dt
		if _parar.pieza < 0.0:
			_pieza.stop()
	if _pieza_pedida != "":
		_pieza_edad += dt
		if _pieza_edad > PIEZA_VENCE:
			_pieza_pedida = ""
		elif not callado:
			_pieza_espera -= dt
			if _pieza_espera <= 0.0:
				_pieza_id = _pieza_pedida
				_pieza_pedida = ""
				_pieza_nivel = 1.0
				_pieza_vel = 0.0
				_pieza.stream = _piezas[_pieza_id]
				_pieza.stream_paused = false
				_pieza.volume_db = GAIN[PIEZAS[_pieza_id]]
				_pieza.play()
	if _pieza_id == "":
		return
	if _pieza.stream_paused:
		_pieza.stream_paused = false
	_pieza_nivel = move_toward(_pieza_nivel, 0.0, _pieza_vel * dt)
	if not _pieza.playing or _pieza_nivel <= UMBRAL:
		_pieza.stop()
		_pieza_id = ""
		return
	_pieza.volume_db = maxf(-80.0, GAIN[PIEZAS[_pieza_id]] + linear_to_db(_pieza_nivel) - DUCK_DB * _habla)


## Olvida lo pedido: tensión, persecución y la pieza que estuviera por entrar.
func _olvidar() -> void:
	_tension = 0.0
	_estado = ""
	_cortada = false
	_agarre = -1.0
	_subiendo = false
	_pieza_pedida = ""


## Corte en seco de lo que suena: una rampa de CORTE segundos y stop.
func _cortar() -> void:
	for capa in _meta:
		_meta[capa] = 0.0
		_nivel[capa] = 0.0
	for grupo in GRUPOS:
		var fuente: AudioStreamPlayer = _fuentes[grupo]
		if fuente.playing and _parar[grupo] < 0.0:
			fuente.volume_db = -80.0
			_parar[grupo] = CORTE
	if _pieza_id != "":
		_pieza_id = ""
		_pieza.volume_db = -80.0
		_parar.pieza = CORTE


## El silencio del campo y quién habla. Un silencio que empieza corta como una veda.
func _escuchar(dt: float) -> void:
	var j = _juego()
	var callado := false
	var habla := false
	if j:
		var sonido = j.get("sonido")
		if sonido and sonido.get("campo"):
			callado = sonido.campo.callado()
		# Los diálogos, y cualquier voz que suene letra por letra fuera de ellos (lo que grita Julián).
		habla = j.ui.modo == "dialogo"
		var letra = sonido.get("_letra") if sonido else null
		habla = habla or (letra != null and letra.playing)
	if callado and not _campo_callado:
		_olvidar()
		_cortar()
	_campo_callado = callado
	_habla_cola = HABLA_COLA if habla else maxf(0.0, _habla_cola - dt)
	_habla = move_toward(_habla, 1.0 if _habla_cola > 0.0 else 0.0, dt / (HABLA_ENTRA if habla else HABLA_SALE))


func _suena(grupo: String) -> bool:
	for capa in GRUPOS[grupo]:
		if _nivel[capa] > UMBRAL:
			return true
	return false


func _juego():
	if _j == null:
		var n := get_parent()
		while n and n.get("historia") == null:
			n = n.get_parent()
		_j = n
	return _j


## Con el mundo en pausa (el menú, el panel F1) la música queda donde estaba y sigue al volver.
func _notification(que: int) -> void:
	if que in [NOTIFICATION_PAUSED, NOTIFICATION_UNPAUSED, NOTIFICATION_DISABLED, NOTIFICATION_ENABLED]:
		# Diferido: las fuentes reciben el aviso después que este nodo y se despausan solas.
		_pausar.call_deferred()


func _pausar() -> void:
	if not is_inside_tree():
		return
	var quieta := not can_process()
	for fuente in get_children():
		if fuente is AudioStreamPlayer:
			fuente.stream_paused = quieta
