extends Node
## Luz de ruta y nubarrones sobre la pampa, por aspecto. Las horas son de ficción.
## El director llama fase() al cambiar de tramo (pide el aspecto de la tabla) y fase("") al devolver el
## mundo a la portada. Un día puede pedir otro aspecto a mitad de un tramo con aspecto(nombre, segundos).
## El apagón es un estado propio (apagon(valor)): lo pide la corriente cuando el pueblo se queda sin luz,
## y no es «de día»: no prende nada y nada proyecta.
## El cielo toma la posición real del sol, el fogonazo del clima y, en el apagón, los destellos de cielo
## (un uniforme del sombreador: no hay ninguna luz detrás). No usa otra cámara.

const Tramos = preload("res://tramos.gd")
const Relieve = preload("res://relieve.gd")
## Los ocho aspectos. Nadie nombra horas: cada tramo pide su aspecto por la tabla (Tramos, columna «luz»).
## Columnas: cénit, horizonte, ambiente, sol, energía ambiente, energía solar, altura, azimut, nubosidad,
## lluvia, suelo mojado, luces del pueblo y niebla (por cuánto se multiplica la densidad de siempre).
## El sol cruza por el norte (-Z).
## «corte» es la niebla del jueves con la estación sin corriente (eso lo pone la corriente, no esta fila).
## «apagon» no tiene alumbrado en ningún lado: niebla en el fondo y un cielo apenas más claro que el monte.
const ASPECTOS := {
	"tarde": ["577ca9", "dfa98f", "bcc9e0", "ffa37c", .72, 1.36, 45, -58, .36, 0., 0., 0., 1.],
	"atardecer": ["48446b", "f47d4e", "aba8c7", "ff8c45", .54, .97, 7, -83, .63, 0., 0., .64, 1.],
	"tormenta": ["111d33", "324357", "90a0c8", "bbcbff", .35, 0., -8, -94, .9, .8, 1., 1., 1.],
	"noche": ["0d162b", "22354b", "8799bd", "ccddff", .32, 0., -14, -95, .6, 0., .3, 1., 1.],
	"noche_cerrada": ["0c1424", "20354a", "90a6c8", "ccddff", .32, 0., -24, -100, .7, 0., .3, 1., 1.],
	"niebla": ["0a1325", "24394e", "96abd4", "ccddff", .34, 0., -26, -180, .96, 0., .5, 1., 3.2],
	"corte": ["0a1325", "24394e", "96abd4", "ccddff", .3, 0., -26, -180, .96, 0., .5, 1., 3.2],
	"apagon": ["091123", "1c2d42", "889abf", "ccddff", .23, 0., -20, -215, .98, 0., .3, 0., 1.7],
}
## Cuánto de noche tiene la imagen en cada aspecto, de 0 a 1.
const NOCHE := {
	"tarde": 0.,
	"atardecer": 0.,
	"tormenta": .64,
	"noche": 1.,
	"noche_cerrada": 1.,
	"niebla": 1.,
	"corte": 1.,
	"apagon": 1.
}
## Cuánta claridad de luna queda detrás de las nubes en cada aspecto. Sólo el apagón la necesita: sin un
## solo farol, el cielo tiene que quedar un punto más claro que el monte para que se lea la silueta.
const LUNA := {"apagon": 1.}
const FUNDIDO := 12.0
## Segundos que el cielo sigue derivando hacia el del tramo que sigue, después del fundido.
const DERIVA := 228.0
const CIELO := """shader_type sky;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 cenit : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 direccion;
uniform vec3 tinte : source_color;
uniform float nubes;
uniform float claridad;
uniform float rayo;
// El apagón: claridad de luna detrás de las nubes y destellos de cielo del lado de la sierra. Son color
// del cielo y nada más: no hay luz, no alumbran el suelo y no proyectan.
uniform float luna;
uniform float destello;
// El telón de la 4.1 (1) o la sierra de la 4.0.3 (0, con --sin-relieve): para comparar un mundo con el otro.
uniform float paisaje = 1.0;

void sky() {
	float altura = max(EYEDIR.y, 0.0);
	vec3 fondo = mix(horizonte, cenit, pow(smoothstep(0.0, .75, altura), .38));
	float cerca = clamp(dot(EYEDIR, direccion), 0.0, 1.0);
	float halo = pow(cerca, 16.0) * .14 + pow(cerca, 100.0) * .30;
	float disco = smoothstep(.99978, .9999, cerca);
	fondo += tinte * claridad * (halo + disco * 1.28);
	// Dos mantos de nubes con distinta altura y deriva. El horizonte queda velado.
	vec2 p = EYEDIR.xz / (altura + .065) * vec2(.14,.23);
	vec2 viento = vec2(.0021,-.0007) * TIME;
	float ruido_nube = texture(ruido, p + viento).r * .73 + texture(ruido, p*2.3 + viento*1.25).r * .27;
	float bruma = smoothstep(.018, .2, altura);
	float cubierto = smoothstep(.68 - nubes*.47, .82 - nubes*.47, ruido_nube) * bruma;
	vec3 nube = mix(horizonte, cenit, .4) * mix(1.08,.64, nubes);
	nube += tinte * claridad * (.16 + halo) * (1.0 - smoothstep(.4, .85, ruido_nube));
	nube *= mix(1.15, .61, ruido_nube);
	// La luna no se ve: aclara el manto hacia el sur, sobre el monte del fondo.
	float hacia_luna = clamp(dot(EYEDIR, normalize(vec3(.35, .5, .8))), 0.0, 1.0);
	nube += vec3(.5, .6, .8) * luna * (.022 + .05 * pow(hacia_luna, 3.0)) * mix(1.25, .7, ruido_nube);
	vec3 cielo = mix(fondo, nube, cubierto);
	// Debajo del horizonte, donde ya no llega el suelo: campo lejano y no cielo (de lejos parecía mar).
	cielo = mix(cielo, horizonte * vec3(.5, .56, .46), smoothstep(.0, -.012, EYEDIR.y));
	// Las sierras de Comechingones: telón del oeste al nor-noreste, en tres planos. Van en el cielo para no
	// gastar geometría ni pelearse con la niebla y el plano lejano de la cámara. Adelante, las lomadas del
	// pie (el plano intermedio entre los cerros de malla de relieve.gd y la sierra); en el medio, la sierra;
	// atrás, la cresta lejana, más pálida. El macizo, lo más alto, queda al oeste-noroeste, a la derecha de
	// la ruta: no detrás de la puerta de Irma, que es el fondo del plano «entrega». Donde cae el sol del
	// atardecer (rumbo -83°) la sierra baja en un portezuelo, para que el disco se vea entero.
	float rumbo = atan(EYEDIR.x, -EYEDIR.z);
	float tramo = smoothstep(-1.85, -1.45, rumbo) * (1.0 - smoothstep(.1, .55, rumbo));
	float macizo = exp(-pow((rumbo + 1.31) / .27, 2.0)) * (1.0 - .6 * exp(-pow((rumbo + 1.45) / .15, 2.0)));
	float filo = .03 + .05 * smoothstep(.3, .78, texture(ruido, vec2(rumbo * .42, .31)).r)
		+ .012 * texture(ruido, vec2(rumbo * 3.1, .67)).r;
	float cresta = tramo * mix(mix(1.35, .75, smoothstep(-1.5, .3, rumbo)) * filo,
		mix(.8, 1.9, macizo) * filo + .1 * macizo * macizo, paisaje);
	float lejana = tramo * mix(1.0, mix(1.0, 1.7, macizo), paisaje)
		* (.042 + .04 * smoothstep(.35, .8, texture(ruido, vec2(rumbo * .7 + .43, .83)).r));
	float al_pie = smoothstep(-2.25, -1.75, rumbo) * (1.0 - smoothstep(.55, 1.15, rumbo));
	float lomadas = al_pie * (.011 + .02 * smoothstep(.3, .75, texture(ruido, vec2(rumbo * 1.3 + .2, .12)).r));
	vec3 roca = mix(horizonte, cenit, .55) * vec3(.6, .68, .84) * (1.0 - .5 * pow(cerca, 3.0));
	// Las quebradas: vetas que bajan de la cresta. Y la bruma del llano, que aclara el pie de la sierra.
	float veta = texture(ruido, vec2(rumbo * 5.3, EYEDIR.y * 9.0 + .4)).r;
	vec3 sierra = roca * mix(.88, 1.1, veta);
	sierra = mix(mix(sierra, horizonte, .3), sierra, smoothstep(0.0, .7, EYEDIR.y / max(cresta, .001)));
	sierra = mix(roca, sierra, paisaje);
	float atras = 1.0 - smoothstep(lejana - .002, lejana + .0006, EYEDIR.y);
	float frente = 1.0 - smoothstep(cresta - .0016, cresta + .0006, EYEDIR.y);
	float pie = (1.0 - smoothstep(lomadas - .0012, lomadas + .0005, EYEDIR.y)) * paisaje;
	float arriba = step(-.004, EYEDIR.y);
	cielo = mix(cielo, mix(roca, horizonte, .45), atras * arriba);
	cielo = mix(cielo, sierra, frente * arriba);
	cielo = mix(cielo, mix(horizonte, roca, .42) * vec3(.93, .97, .86), pie * arriba);
	float pintado = max(max(atras, frente), pie) * arriba;
	cielo += vec3(.38,.49,.74)*rayo*(1.0 - ruido_nube*.4)*(1.0 - .75*pintado);
	// Destello de cielo: una tormenta que no llega, detrás de la sierra. Se enciende la panza de las nubes
	// bajas al noroeste y la sierra queda recortada en negro.
	float lado = exp(-pow((rumbo + .75) / .8, 2.0)) * step(-.004, EYEDIR.y);
	float panza = exp(-altura * 4.5) * mix(.5, 1.2, ruido_nube);
	COLOR = cielo + vec3(.7,.82,1.1) * destello * lado * panza * (1.0 - pintado);
}"""

var j
var sol: DirectionalLight3D
## El tramo en curso. "" en la portada.
var etapa := ""
## El aspecto en curso (una clave de ASPECTOS).
var nombre := ""
var _clima
var _env: Environment
var _cielo: Sky
var _mat: ShaderMaterial
var _original := {}
var _faroles := {}
## Los de la calle (afueras): además de la energía, se ocultan cuando no hay alumbrado.
var _calle := {}
var _activa := false
var _lotes: Array[GeometryInstance3D] = []
var _ventanas: StandardMaterial3D
var _halos: Array[MeshInstance3D] = []
var _inicio: Array
var _actual: Array
var _tiempo := 0.0
var _fundido := 0.0
var _siguiente: Array
## La fila de ASPECTOS en curso.
var _valores: Array
## Cuánto alumbrado hay de verdad (0 de día y en el apagón) y cuánto pide la hora.
var _alumbrado := -1.
var _pedido := -1.
## El pueblo sin corriente: lo avisa la corriente (apagon()). Con el aspecto «apagon» vale lo mismo.
var _sin_red := false
var _oscuro := false
# x: mezcla de sodio y tubo verde. y: textura de cinta de video (hoy sin uso: ningún aspecto la pide).
var _aspecto := Vector2.ZERO
var _desde := Vector2.ZERO
var _destino := Vector2.ZERO
var _focos := {}
var _mezcla_focos := -1.
var _luna := 0.
var _luna_desde := 0.
var _rayo_pintado := -1.
var _destello_pintado := -1.
var _luna_pintada := -1.


func montar(juego):
	j = juego
	_clima = j.clima
	_env = _clima._env
	# El alumbrado del pueblo es de red: cuándo se apaga lo decide la corriente.
	j.corriente.registrar("pueblo", func(hay: bool): apagon(not hay))
	set_process(false)


func _armar():
	sol = DirectionalLight3D.new()
	sol.name = "Sol"
	# Compartir con la tormenta la variante de sombra que se prepara al iniciar.
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 32.
	sol.light_specular = .28
	sol.shadow_bias = .05
	sol.shadow_normal_bias = 1.3
	sol.set_meta("sombra", true)
	sol.shadow_enabled = _clima._rayo.shadow_enabled
	sol.visible = false
	j.mundo.add_child(sol)
	var ruido := FastNoiseLite.new()
	ruido.seed = 141106
	ruido.frequency = .017
	ruido.fractal_octaves = 5
	var imagen := ruido.get_seamless_image(256, 256)
	imagen.generate_mipmaps()
	var shader := Shader.new()
	shader.code = CIELO
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mat.set_shader_parameter("ruido", ImageTexture.create_from_image(imagen))
	_mat.set_shader_parameter("luna", 0.)
	_mat.set_shader_parameter("paisaje", 1.0 if Relieve.activo else 0.0)
	_mat.set_shader_parameter("destello", 0.)
	_cielo = Sky.new()
	_cielo.radiance_size = Sky.RADIANCE_SIZE_32
	_cielo.sky_material = _mat
	for nodo in j.playa.get_children():
		if nodo is OmniLight3D:
			_faroles[nodo] = nodo.light_energy
	if j.afueras:
		# Sólo el alumbrado fijo. Las luces del camión y el televisor son independientes.
		for nodo in j.afueras.get_children():
			if nodo is SpotLight3D or nodo is OmniLight3D:
				_faroles[nodo] = nodo.light_energy
				# Los faroles de la calle son luz de red: los apaga el apagón, y apagados se ocultan.
				_calle[nodo] = true
				nodo.add_to_group("red")
			elif nodo.name == &"lote_luz":
				_ventanas = nodo.material_override.duplicate()
				nodo.material_override = _ventanas
			elif (
				nodo is MeshInstance3D
				and nodo.material_override is StandardMaterial3D
				and nodo.material_override.blend_mode == BaseMaterial3D.BLEND_MODE_ADD
				and nodo.material_override.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED
			):
				_halos.append(nodo)
			elif nodo.name.begins_with("lote_k") and nodo is MeshInstance3D:
				_lotes.append(nodo)


func _activar():
	if not sol:
		_armar()
	_activa = true
	_focos.clear()
	for par in j.edificio.tubos_shop:
		var foco: OmniLight3D = par.foco
		_focos[foco] = [par.energia, foco.light_color]
	for foco in j.playa.luces_marquesina:
		if foco is OmniLight3D:
			_focos[foco] = [foco.light_energy, foco.light_color]
	_original = {
		"base": _clima._base.duplicate(),
		"color": _env.ambient_light_color,
		"cielo": _env.sky,
		"modo": _env.background_mode,
		"reflejo": _env.reflected_light_source,
		"exposicion": _env.tonemap_exposure,
		"bruma": _env.fog_light_energy,
		"lluvia": _clima.intensidad,
		"meta": _clima.meta,
		"forzado": _clima._forzado,
		"proximo": _clima._proximo
	}
	# Con los tubos encendidos, el tinte del vidrio tapa las caras en la ventanilla.
	_original.vidrio = j.edificio.vidrio.albedo_color
	j.edificio.vidrio.albedo_color = Color(.095, .145, .15, .08)
	if j.luces and j.luces.piso_mat:
		_original.espejo = j.luces.cam_espejo.environment
		_original.charco = j.luces.piso_mat.get_shader_parameter("cielo")
		j.luces.cam_espejo.environment = _original.espejo.duplicate()
	_env.sky = _cielo
	_env.background_mode = Environment.BG_SKY
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED


func _apagar():
	sol.hide()
	j.repartir_sombras()
	j.edificio.vidrio.albedo_color = _original.vidrio
	_env.sky = _original.cielo
	_env.background_mode = _original.modo
	_env.reflected_light_source = _original.reflejo
	_env.ambient_light_color = _original.color
	_env.tonemap_exposure = _original.exposicion
	_env.fog_light_energy = _original.bruma
	_clima._base = _original.base
	_clima.intensidad = _original.lluvia
	_clima.meta = _original.meta
	_clima._forzado = _original.forzado
	_clima._proximo = _original.proximo
	_clima._pendientes.clear()
	_clima._pulsos.clear()
	_clima.destello = 0.
	_clima._mudo = 0.
	_clima.rayos_automaticos = true
	_clima.humedad_piso = 1.
	_clima.destellos(false)
	_activa = false
	etapa = ""
	nombre = ""
	_luna = 0.
	_pintar_cielo_extra()
	_pueblo(1.0)
	_pedido = -1.
	for l in _faroles:
		if not _calle.has(l) and not _focos.has(l):
			l.light_energy = _faroles[l]
	for par in j.edificio.tubos_shop:
		par.energia = _focos[par.foco][0]
		par.foco.light_color = _focos[par.foco][1]
	# La energía de los tubos la pone la corriente, según lo que haya en el salón.
	j.corriente.nivelar()
	for foco in j.playa.luces_marquesina:
		if foco is OmniLight3D:
			foco.light_color = _focos[foco][1]
			foco.light_energy = _focos[foco][0]
	j.playa.corriente(true)
	_mezcla_focos = -1.
	set_process(false)
	if _original.has("espejo"):
		j.luces.cam_espejo.environment = _original.espejo
		j.luces.piso_mat.set_shader_parameter("cielo", _original.charco)
	if j.luces:
		j.luces.jornada(-1., 0.)
		j.luces.estetica(j.luces.estilo)
	_clima._pintar()


## Entra a un tramo: pide el aspecto de su fila y deja el cielo derivando hacia el del tramo que sigue.
func fase(id: String, instantaneo := false):
	if id == "":
		if etapa != "":
			_apagar()
		return
	if not Tramos.existe(id):
		push_error("Luz: no hay tramo " + id)
		return
	if id == etapa and not instantaneo:
		return
	var entra := etapa == ""
	etapa = id
	var proximo: String = Tramos.siguiente(id)
	aspecto(
		Tramos.rasgo(id, "luz"),
		0. if instantaneo or entra else FUNDIDO,
		Tramos.rasgo(proximo, "luz") if proximo != "" else ""
	)


## Lleva la luz a un aspecto en `segundos` (0: ya). `hacia` es el aspecto al que el cielo sigue derivando
## después, despacio; sin él se queda en éste. Reemplaza a las filas por fase: nadie nombra horas.
func aspecto(cual: String, segundos := FUNDIDO, hacia := ""):
	if not ASPECTOS.has(cual):
		push_error("Luz: no hay aspecto " + cual)
		return
	if etapa == "":
		# Pedido sin tramo (una prueba, el panel): vale igual, con el aspecto como etapa.
		etapa = cual
	if not _activa:
		_activar()
		segundos = 0.
	nombre = cual
	_valores = ASPECTOS[cual]
	_siguiente = ASPECTOS[hacia] if ASPECTOS.has(hacia) else _valores
	_desde = _aspecto
	_destino = Vector2(NOCHE[cual], 0.)
	_luna_desde = _luna
	_inicio = _actual.duplicate()
	if _inicio.size() != _valores.size():
		_inicio = _valores.duplicate()
	_fundido = maxf(segundos, 0.)
	_tiempo = 0.
	_clima.rayos_automaticos = _valores[9] >= .7
	if not _clima.rayos_automaticos:
		_clima._pendientes.clear()
		_clima._pulsos.clear()
		_clima.destello = 0.
		_clima._mudo = 0.
	# Los destellos de cielo son del apagón y de nadie más: el sábado no hay relámpagos.
	_clima.destellos(cual == "apagon")
	set_process(true)
	_process(0.)
	_clima._pintar()


## El apagón como estado propio: sin alumbrado en ningún lado. No es «de día»: no prende sombras de lotes
## ni la marquesina, y nada proyecta. Lo llama la corriente (corriente.gd) cuando el pueblo pierde la red.
func apagon(valor: bool):
	if _sin_red == valor:
		return
	_sin_red = valor
	if not sol:
		return
	if not _activa or _pedido < 0.:
		# En la portada no hay aspecto: sólo los faroles siguen a la corriente.
		_pueblo(1.0)
	else:
		_luces(_pedido)


func _process(dt: float):
	if etapa == "":
		return
	var antes := _tiempo
	_tiempo += dt
	var valores: Array = _valores
	var peso := 1. if _fundido <= 0. else smoothstep(0., _fundido, _tiempo)
	_aspecto = _desde.lerp(_destino, peso)
	_luna = lerpf(_luna_desde, LUNA.get(nombre, 0.), peso)
	if _tiempo < _fundido:
		_actual = _mezcla(_inicio, valores, peso)
	elif antes - _fundido < DERIVA:
		# El sol sigue viajando aunque Nico se quede tomando mate. Las luces y la lluvia
		# esperan a la etapa que corresponde para no adelantar el cambio de tiempo.
		var avance := smoothstep(0., DERIVA, _tiempo - _fundido) * .42
		_actual = _mezcla(valores, _siguiente, avance)
		for i in [8, 9, 10, 11, 12]:
			_actual[i] = valores[i]
	else:
		_bruma(_actual[1])
		_pintar_cielo_extra()
		return
	_pintar()


func _mezcla(a: Array, b: Array, peso: float) -> Array:
	var r := []
	for i in a.size():
		if i < 4:
			r.append(Color(a[i]).lerp(Color(b[i]), peso))
		else:
			r.append(lerpf(a[i], b[i], peso))
	return r


## La niebla y el agua comparten horizonte. Clima suma cada relámpago encima.
func _bruma(horizonte: Color):
	var noche := _aspecto.x
	var tinte := Color("355074").lerp(Color("285055"), noche)
	_clima._base.niebla = horizonte.lerp(tinte, lerpf(.23, .48, noche))
	var densidad: float = j.luces.ESTETICAS[j.luces.estilo].niebla if j.luces else _original.base.densidad
	# La niebla es del entorno: espesarla no cuesta nada ni compila nada.
	_clima._base.densidad = densidad * lerpf(.9, 1.45, noche) * float(_actual[12])


## Lo que el cielo pinta sin que sea luz: el fogonazo del rayo, la claridad de luna y el destello de
## cielo del apagón. Sólo toca el sombreador cuando algo cambió.
func _pintar_cielo_extra():
	var rayo: float = _clima.destello * _clima.tenue
	if not is_equal_approx(rayo, _rayo_pintado):
		_rayo_pintado = rayo
		_mat.set_shader_parameter("rayo", rayo)
	var destello: float = _clima.cielo * _clima.tenue
	if not is_equal_approx(destello, _destello_pintado):
		_destello_pintado = destello
		_mat.set_shader_parameter("destello", destello)
	if not is_equal_approx(_luna, _luna_pintada):
		_luna_pintada = _luna
		_mat.set_shader_parameter("luna", _luna)


func _pintar():
	var fondo: Color = _actual[0]
	var horizonte: Color = _actual[1]
	var noche := _aspecto.x
	var tarde := 1. - smoothstep(22., 47., _actual[6])
	var altura := -float(_actual[6]) * lerpf(.97, .83, tarde)
	var eje := Vector3(deg_to_rad(altura), deg_to_rad(180. - _actual[7]), 0.)
	if j.luces:
		j.luces.jornada(noche, _aspecto.y)
	sol.rotation = eje
	sol.light_color = Color(_actual[3]).lerp(Color("ffb577"), lerpf(.46, 1., tarde))
	# Mantener la exposición ligada a la hora. Si depende de la potencia
	# corregida, el tonemapper vuelve a aclarar el cielo y el interior.
	var dia := smoothstep(.0, 1.5, _actual[5])
	sol.light_energy = _actual[5] * lerpf(1., .57, dia) * lerpf(1.09, 1.3, tarde)
	sol.light_specular = lerpf(.28, .14, dia)
	var habia_sol := sol.visible
	sol.visible = sol.light_energy > .01
	# El sol apareció o se fue: quién proyecta sombra se reparte en este mismo cuadro (turno.repartir_sombras),
	# para que no se dibuje ni uno con una combinación de sombras que el perfil no usa.
	if sol.visible != habia_sol:
		j.repartir_sombras()
	_mat.set_shader_parameter("cenit", fondo)
	_mat.set_shader_parameter("horizonte", horizonte)
	_mat.set_shader_parameter("direccion", sol.basis.z)
	_mat.set_shader_parameter("tinte", sol.light_color)
	_mat.set_shader_parameter("claridad", minf(1., sol.light_energy))
	_mat.set_shader_parameter("nubes", _actual[8])
	_pintar_cielo_extra()
	_env.ambient_light_color = Color("8aa9ce").lerp(Color("86a4a5"), noche)
	_env.tonemap_exposure = _original.exposicion * lerpf(1., .59, dia) * lerpf(1.08, 1.05, noche)
	_env.fog_light_energy = _original.bruma * lerpf(1., .40, dia)
	_clima._base.fondo = fondo
	_bruma(horizonte)
	_clima._base.ambiente = _actual[4] * lerpf(.60, .56, noche)
	_clima.intensidad = _actual[9]
	_clima.meta = _actual[9]
	_clima._forzado = INF
	_clima.humedad_piso = _actual[10]
	_luces(_actual[11])
	if _original.has("espejo") and _clima.humedad_piso > .0:
		# El reflejo del piso usa su propia cámara. Se tiñe sin dibujar otro cielo.
		var reflejo: Environment = j.luces.cam_espejo.environment
		reflejo.background_color = _clima._base.niebla
		reflejo.ambient_light_color = _env.ambient_light_color
		reflejo.ambient_light_energy = _clima._base.ambiente
		reflejo.fog_light_color = _clima._base.niebla
		j.luces.piso_mat.set_shader_parameter("cielo", horizonte.lerp(fondo, .5))


## `factor` es cuánto alumbrado pide la hora (0 de día, 1 de noche). Que haya, además, depende de la
## corriente: en el apagón no hay nada prendido aunque sea de noche.
func _luces(factor: float):
	var noche := _aspecto.x
	var oscuro := _sin_red or nombre == "apagon"
	if is_equal_approx(_pedido, factor) and is_equal_approx(_mezcla_focos, noche) and oscuro == _oscuro:
		return
	_mezcla_focos = noche
	# La caja permanece cálida más tiempo que la góndola y los fluorescentes del frente. Acá se decide el
	# color y la energía que le toca a cada tubo por la hora; prenderlos es cosa de la corriente.
	for par in j.edificio.tubos_shop:
		var l: OmniLight3D = par.foco
		var caja := l.position.z > 2.
		l.light_color = (
			Color("ffdaab").lerp(Color("c0ffdf"), noche) if caja else Color("b5e3ed").lerp(Color("94dece"), noche)
		)
		var potencia := lerpf(1.26, 1.33, noche) if caja else lerpf(.80, .52, noche)
		par.energia = _focos[l][0] * potencia
	j.corriente.nivelar()
	# La marquesina va por la hora (de día no hace falta); que alumbre lo decide la corriente.
	var marquesina := factor >= .5
	if marquesina != (_pedido >= .5) or _pedido < 0.:
		j.playa.corriente(marquesina)
	# Las luces del playón: acá sólo el color y la energía de la hora. Ocultarlas es cosa de la playa, que
	# le pregunta a la corriente.
	for l in _faroles:
		if _calle.has(l):
			continue
		if _focos.has(l):
			l.light_color = Color("ffdea6").lerp(Color("97f1e3"), noche)
			l.light_energy = _faroles[l] * factor * lerpf(1.23, 1.08, noche)
		else:
			l.light_energy = _faroles[l] * factor
	_pedido = factor
	_pueblo(factor)


## El alumbrado del pueblo: faroles, halos, ventanas y la sombra de los lotes. Un farol apagado se oculta.
## Los lotes proyectan sólo con sol: ni de noche ni en el apagón.
func _pueblo(factor: float):
	var oscuro := _sin_red or nombre == "apagon"
	var hay := 0. if oscuro else factor
	_oscuro = oscuro
	var de_dia := factor < .5 and not oscuro
	for lote in _lotes:
		lote.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON if de_dia else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
	for halo in _halos:
		halo.visible = hay >= .5
	for l in _calle:
		l.light_energy = _faroles[l] * maxf(hay, .01)
		l.visible = hay > .01
	if _ventanas:
		_ventanas.albedo_color = Color("39434b").lerp(Color.WHITE, hay)
	_alumbrado = hay
