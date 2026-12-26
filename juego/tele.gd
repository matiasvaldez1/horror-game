extends Node3D
## La tele del shop: catorce pulgadas en una repisa, arriba de la heladera del rincón, girada hacia la caja.
## Canales, volumen, placas fijas (el pronóstico del martes, la del viernes) y el boletín del jueves, con
## su decisión: subir el volumen, cambiar de canal o no tocar nada.
##   prender(valor)   volumen(alto)   cambiar()   placa(id)   boletin(id)   a_la_vista()
## La pantalla es un solo plano con un sombreador (programación, lluvia o una placa de juego/afiches/) y
## el aparato, una malla fundida: prendida o apagada dibuja lo mismo. No tiene luz propia.
## Va enchufada (corriente «aparatos»): sin corriente no prende y, cuando vuelve, se prende sola donde estaba.
## Arranca apagada; la prende el día. Fuera de un boletín no corre nada por cuadro.
const Copy = preload("res://copy.gd")
## El boletín terminó: "escucho" (subió el volumen), "cambio" (cambió de canal) o "mudo" (no tocó nada).
signal termino(id: String, resultado: String)
## Entró la placa del boletín: desde acá corren los segundos de los dos prompts.
signal empezo(id: String)
## El pie de la repisa (el centro, donde apoya el aparato) y hacia dónde mira la pantalla.
const LUGAR := Vector3(-4.5, 2.28, -3.2)
const GIRO := .5
## Canal 0, el de Río Cuarto (noticiero y tanda); 1, un bailable; 2, sin señal.
const CANALES := 3
## Placas: id → archivo de juego/afiches/.
const PLACAS := {
	"canal": "tele_canal",
	"pronostico": "tele_pronostico",
	"buscan": "tele_buscan",
	"paredon": "foto_paredon",
	"portarretrato": "tele_portarretrato",
	"viernes": "tele_viernes",
}
## Boletines: id → placas en orden, con los segundos de cada una. Suman VENTANA.
const BOLETINES := {"jueves": [["buscan", 7.0], ["paredon", 13.0], ["portarretrato", 12.0], ["buscan", 8.0]]}
## Segundos de los dos prompts desde que entra la placa, y los que espera a Nico antes de arrancar igual.
const VENTANA := 40.0
const EMPUJON := 240.0
## dB del parlante con el volumen bajo, alto y en el empujón (se oye desde el depósito y el playón).
const BAJO := -27.0
const ALTO := -13.0
## Las dos pantallas de tubo del shop, la tele y el monitor de la cámara (interior.gd), comparten un solo
## sombreador: se compila una vez. `modo` 4 es el monitor, con la imagen de `cam`.
const PANTALLA := """shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D placa : source_color, filter_linear, repeat_disable;
// La imagen de la cámara del playón, para el monitor de interior.gd.
uniform sampler2D cam : filter_nearest;
// 0 apagada, 1 programación, 2 placa, 3 sin señal, 4 el monitor.
uniform float modo = 0.0;
uniform float canal = 0.0;
float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
void fragment() {
	vec2 uv = UV;
	vec3 c = vec3(0.0);
	if (modo > 2.5) {
		c = vec3(ruido(floor(uv * vec2(88.0, 66.0)) + floor(TIME * 24.0))) * 0.75;
	} else if (modo > 1.5) {
		c = texture(placa, uv).rgb;
	} else if (modo > 0.5) {
		// La tanda vista de lejos: manchas de color que se mueven y cambian de plano cada tanto.
		float corte = floor(TIME * 0.42 + canal * 3.7);
		vec2 q = floor(uv * vec2(4.0, 3.0) + vec2(sin(TIME * 0.7 + corte), cos(TIME * 0.5 + corte)) * 0.7);
		float a = ruido(q + corte);
		float b = ruido(q.yx + corte * 1.7);
		c = mix(vec3(0.74, 0.52, 0.3), vec3(0.2, 0.42, 0.68), a);
		c = mix(c, vec3(0.86, 0.82, 0.74), step(0.72, b));
		if (canal > 0.5) {
			c = c.gbr * 0.9;
		}
	}
	// Líneas del tubo y bordes más oscuros. Apagada, el vidrio gris verdoso de siempre.
	float lineas = 0.84 + 0.16 * step(0.5, fract(uv.y * 102.0));
	float centro = smoothstep(0.78, 0.2, distance(uv, vec2(0.5)));
	ALBEDO = mix(vec3(0.02, 0.026, 0.024), c * lineas * (0.5 + 0.5 * centro), step(0.5, modo));
	if (modo > 3.5) {
		// El monitor: la cámara en verde de fósforo, con una línea oscura cada dos.
		vec3 m = texture(cam, uv).rgb;
		float y = dot(m, vec3(0.299, 0.587, 0.114));
		float scan = mod(floor(uv.y * 120.0), 2.0) * 0.18;
		ALBEDO = (0.066 + y * 1.8) * vec3(0.69, 0.94, 0.91) * (1.0 - scan);
	}
}
"""
var j
var g
var canal := 0
## Lo que quiere el interruptor; se ve prendida sólo si además hay corriente (encendida()).
var prendida := false
var alto := false
var _hay := true
var _placa := ""
var _pantalla: MeshInstance3D
var _senal: ShaderMaterial
var _texturas := {}
var _area: Area3D
var _area_canal: Area3D
var _programa: AudioStreamPlayer3D
var _baile: AudioStreamPlayer3D
var _lluvia: AudioStreamPlayer3D
## El boletín en curso: id, segundos esperando a Nico, segundos desde que entró la placa (-1: no entró),
## si ya dio su resultado y si arrancó por el empujón.
var _boletin := ""
var _espera := 0.0
var _cuenta := -1.0
var _resuelto := false
## La placa la puso el día con placa(): la cuenta del boletín no la cambia.
var _fija := false
var _empujon := false

static var _sombreador: Shader


static func sombreador() -> Shader:
	if not _sombreador:
		_sombreador = Shader.new()
		_sombreador.code = PANTALLA
	return _sombreador


func montar(juego):
	j = juego
	g = j.g
	position = LUGAR
	rotation.y = GIRO
	_armar()
	for id in PLACAS:
		_texturas[id] = j.local._papel(PLACAS[id]).albedo_texture
	_programa = j.sonido.bucle("amb_radio_vecino", self, BAJO, 2.0)
	_baile = j.sonido.bucle("amb_radio_vecino1", self, BAJO, 2.0)
	_lluvia = j.sonido.bucle("tele_estatica", self, BAJO, 2.0)
	for parlante in [_programa, _baile, _lluvia]:
		parlante.position = Vector3(0, .18, .2)
	j.corriente.registrar("aparatos", _corriente)
	_hay = j.corriente.hay("aparatos")
	_pintar()


## El aparato y su repisa, armados con la pantalla hacia +Z local.
func _armar():
	var caja := Node3D.new()
	add_child(caja)
	# La repisa: una tabla apoyada arriba de la heladera.
	g.box(caja, Vector3(0, -.014, -.02), Vector3(.52, .028, .46), "#6b5038")
	# Gabinete de plástico gris oscuro, con el frente más claro, las dos perillas y la rejilla del parlante.
	g.box(caja, Vector3(0, .175, -.02), Vector3(.42, .34, .36), "#2f2e30")
	g.box(caja, Vector3(0, .175, .163), Vector3(.43, .35, .012), "#44423f")
	g.box(caja, Vector3(-.045, .185, .1695), Vector3(.3, .235, .004), "#141516")
	for y in [.27, .2]:
		g.box(caja, Vector3(.158, y, .176), Vector3(.045, .045, .02), "#1c1c1d")
		g.box(caja, Vector3(.158, y + .012, .187), Vector3(.008, .02, .004), "#b9b6a8")
	for k in 5:
		g.box(caja, Vector3(.158, .06 + k * .016, .1705), Vector3(.05, .005, .003), "#1c1c1d")
	g.box(caja, Vector3(-.13, .02, .1705), Vector3(.05, .012, .003), "#b3241c")
	# Antena de conejo.
	for lado in [-1, 1]:
		g.box(caja, Vector3(lado * .11, .5, -.1), Vector3(.006, .34, .006), "#a5a699").rotation.z = -lado * .5
	g.fundir(caja)
	# Desde la ruta (la portada) un aparato de catorce pulgadas no se ve: no se dibuja a más de 28 m.
	for n in caja.find_children("*", "GeometryInstance3D", true, false):
		n.visibility_range_end = 28.0
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	cuerpo.position = Vector3(0, .16, -.02)
	g.shape(cuerpo, Vector3(.42, .37, .36))
	_pantalla = MeshInstance3D.new()
	var plano := QuadMesh.new()
	plano.size = Vector2(.27, .205)
	_pantalla.mesh = plano
	_pantalla.position = Vector3(-.045, .185, .1755)
	_pantalla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pantalla.visibility_range_end = 28.0
	_senal = ShaderMaterial.new()
	_senal.shader = sombreador()
	_pantalla.material_override = _senal
	add_child(_pantalla)
	_area = g.action(self, Vector3(-.045, .19, .27), Vector3(.3, .34, .2), "tele", Copy.t("tele.accion.prender"))
	_area_canal = g.action(
		self, Vector3(.165, .19, .27), Vector3(.12, .34, .2), "tele_canal", Copy.t("tele.accion.canal")
	)


# --- Estado ---------------------------------------------------------------


func _corriente(hay: bool):
	if hay == _hay:
		return
	_hay = hay
	if hay and prendida:
		# Vuelve la luz: se prende sola donde estaba, con el volumen bajo.
		alto = false
		j.sonido.play_fx("tele_prende", global_position)
	_pintar()


## La tele está dando imagen: el interruptor puesto y con corriente.
func encendida() -> bool:
	return prendida and _hay


func prender(valor: bool):
	if prendida == valor:
		return
	prendida = valor
	if valor and _hay:
		j.sonido.play_fx("tele_prende", global_position)
	if not valor:
		alto = false
	_pintar()


## Pasa al canal siguiente. Una placa es del canal de Río Cuarto: en otro canal no está.
func cambiar():
	canal = (canal + 1) % CANALES
	_pintar()


## Volumen alto (true) o bajo.
func volumen(valor: bool):
	alto = valor
	_pintar()


## Una placa fija por arriba de la programación del canal de Río Cuarto. "" la saca.
func placa(id: String):
	if id != "" and not PLACAS.has(id):
		push_error("Tele: no hay placa " + id)
		return
	_placa = id
	_fija = id != ""
	_pintar()


func placa_puesta() -> String:
	return _placa if encendida() and canal == 0 else ""


## La nota entera, con sus dos prompts. Deja la tele prendida en el canal de Río Cuarto con el volumen
## bajo y espera a Nico: la placa entra recién cuando la tele está a la vista (y no hay un diálogo ni un
## papel abierto). Si a los EMPUJON segundos no vino, se oye desde lejos y entra igual.
func boletin(id: String):
	if not BOLETINES.has(id):
		push_error("Tele: no hay boletín " + id)
		return
	_boletin = id
	_espera = 0.0
	_cuenta = -1.0
	_resuelto = false
	_empujon = false
	canal = 0
	alto = false
	_placa = ""
	_fija = false
	prender(true)
	_pintar()


## Saca el boletín sin resultado (retoma, salto, cambio de día).
func cancelar():
	_boletin = ""
	_cuenta = -1.0
	_empujon = false
	_placa = ""
	_fija = false
	_pintar()


## El boletín que espera o está en pantalla ("" si no hay) y si ya entró la placa.
func boletin_en_curso() -> String:
	return _boletin


func en_ventana() -> bool:
	return _boletin != "" and _cuenta >= 0.0 and not _resuelto


## La tele está en el rayo de la vista de Nico o Nico está en el salón.
func a_la_vista() -> bool:
	if is_instance_valid(j.blanco) and (j.blanco == _area or j.blanco == _area_canal):
		return true
	var p: Vector3 = j.nico.global_position
	return absf(p.x) < 5.0 and p.z > -4.0 and p.z < 5.0


## Deja su parte del mundo como dicen los datos de la partida: apagada, en el canal de Río Cuarto y sin
## boletín. Lo que tenga que estar pasando lo vuelve a pedir el día en su paso.
func reponer(_datos: Dictionary):
	_boletin = ""
	_cuenta = -1.0
	_empujon = false
	_placa = ""
	_fija = false
	canal = 0
	alto = false
	prendida = false
	_pintar()


func avanzar(dt: float):
	if _boletin == "" or not encendida():
		return
	var libre: bool = j.ui.modo == "" and j.lectura == ""
	if _cuenta < 0.0:
		# Esperando a Nico: el canal sigue en la tanda.
		_espera += dt
		if libre and (a_la_vista() or _espera >= EMPUJON):
			_empujon = not a_la_vista()
			_arrancar()
		return
	# Con un diálogo o un papel abierto la cuenta no corre: nadie pierde la decisión leyendo.
	if not libre:
		return
	_cuenta += dt
	var entra := _placa_de(_cuenta)
	if entra != _placa and not _fija and not (_resuelto and canal != 0):
		_placa = entra
		_pintar()
	if _cuenta >= VENTANA:
		if not _resuelto:
			_resolver("mudo")
		var id := _boletin
		cancelar()
		if j.get("musica") and id != "":
			# La nota terminó: lo que el día pida después entra limpio.
			j.musica.callar(2.0)


func _placa_de(t: float) -> String:
	var acumulado := 0.0
	for fila in BOLETINES[_boletin]:
		acumulado += fila[1]
		if t < acumulado:
			return fila[0]
	return ""


func _arrancar():
	_cuenta = 0.0
	canal = 0
	_placa = _placa_de(0.0)
	# Nada de música encima: suena la tele (docs/diseno/MUSICA-4.0.md).
	if j.get("musica"):
		j.musica.callar(1.5)
	j.sonido.play_fx("tele_cortina", global_position)
	_pintar()
	empezo.emit(_boletin)


func _resolver(resultado: String):
	if _resuelto:
		return
	_resuelto = true
	_empujon = false
	_pintar()
	termino.emit(_boletin, resultado)


## Pone al día la pantalla, el parlante y los prompts. Se llama cuando algo cambia, no por cuadro.
func _pintar():
	var hay := encendida()
	var modo := 0.0
	if hay:
		modo = 3.0 if canal == 2 else (2.0 if canal == 0 and _placa != "" else 1.0)
	_senal.set_shader_parameter("modo", modo)
	_senal.set_shader_parameter("canal", float(canal))
	if modo == 2.0:
		_senal.set_shader_parameter("placa", _texturas[_placa])
	var parlantes := [_programa, _baile, _lluvia]
	var db := ALTO if alto else BAJO
	for i in parlantes.size():
		var p: AudioStreamPlayer3D = parlantes[i]
		var suena: bool = hay and canal == i
		if suena:
			p.volume_db = db + (9.0 if _empujon else 0.0)
			p.unit_size = 7.0 if _empujon else (3.5 if alto else 2.0)
			p.max_distance = 45.0 if _empujon else 14.0
			if not p.playing:
				p.play()
		elif p.playing:
			p.stop()
	if not _area:
		return
	if en_ventana():
		_area.set_meta("prompt", Copy.t("tele.accion.volumen"))
	else:
		_area.set_meta("prompt", Copy.t("tele.accion.apagar") if prendida else Copy.t("tele.accion.prender"))
	_area_canal.collision_layer = 2 if hay else 0


# --- Prompts y acciones ---------------------------------------------------


## El prompt de [E] de una zona suya. Los prompts van en el área (cambian con el estado): no pisa nada.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción.
func accion(id: String) -> bool:
	match id:
		"tele":
			if en_ventana():
				# Subir el volumen: escucha la nota.
				volumen(true)
				_resolver("escucho")
			elif not _hay and not prendida:
				j.sonido.play_fx("clic", global_position)
				j.hud.aviso(Copy.t("tele.sin_corriente"), 3.0)
			else:
				j.sonido.play_fx("clic", global_position)
				prender(not prendida)
			return true
		"tele_canal":
			j.sonido.play_fx("clic", global_position)
			var en_nota := en_ventana()
			cambiar()
			if en_nota:
				# Cambiar de canal: no la quiso oír.
				_resolver("cambio")
			return true
	return false
