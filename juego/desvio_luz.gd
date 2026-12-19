extends Node
## Luz de ruta y nubarrones sobre la pampa, por aspecto. Las horas son de ficción.
## El director llama fase() al cambiar de tramo y fase("") al devolver el mundo a la portada.
## El cielo toma la posición real del sol y el fogonazo del clima. No usa otra cámara.

const Tramos = preload("res://tramos.gd")
## Los ocho aspectos. Nadie nombra horas: cada tramo pide su aspecto por la tabla (Tramos, columna «luz»).
## Columnas: cénit, horizonte, ambiente, sol, energía ambiente, energía solar, altura, azimut, nubosidad,
## lluvia, suelo mojado y luces del pueblo. El sol cruza por el norte (-Z).
## Son valores de partida: los ajusta el paquete de la luz.
const ASPECTOS := {
	"tarde": ["577ca9", "dfa98f", "bcc9e0", "ffa37c", .72, 1.36, 45, -58, .36, 0., 0., 0.],
	"atardecer": ["48446b", "f47d4e", "aba8c7", "ff8c45", .54, .97, 7, -83, .63, 0., 0., .64],
	"tormenta": ["111d33", "324357", "90a0c8", "bbcbff", .35, 0., -8, -94, .9, .8, 1., 1.],
	"noche": ["0d162b", "22354b", "8799bd", "ccddff", .32, 0., -14, -95, .6, 0., .3, 1.],
	"noche_cerrada": ["0c1424", "20354a", "90a6c8", "ccddff", .32, 0., -24, -100, .7, 0., .3, 1.],
	"niebla": ["0a1325", "24394e", "96abd4", "ccddff", .34, 0., -26, -180, .96, 0., .5, 1.],
	"corte": ["0d162b", "22354b", "8799bd", "ccddff", .32, 0., -14, -95, .6, 0., .3, 1.],
	"apagon": ["091123", "1c2d42", "889abf", "ccddff", .29, 0., -20, -215, .98, 0., .3, 0.],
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
const FUNDIDO := 12.0
const CIELO := """shader_type sky;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 cenit : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 direccion;
uniform vec3 tinte : source_color;
uniform float nubes;
uniform float claridad;
uniform float rayo;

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
	vec3 cielo = mix(fondo, nube, cubierto);
	// Debajo del horizonte, donde ya no llega el suelo: campo lejano y no cielo (de lejos parecía mar).
	cielo = mix(cielo, horizonte * vec3(.5, .56, .46), smoothstep(.0, -.012, EYEDIR.y));
	// Las sierras de Comechingones: telón al norte y al noroeste, más altas del lado de Achiras (oeste).
	// Van en el cielo para no gastar geometría ni pelearse con la niebla y el plano lejano de la cámara.
	float rumbo = atan(EYEDIR.x, -EYEDIR.z);
	float tramo = smoothstep(-1.85, -1.45, rumbo) * (1.0 - smoothstep(.1, .55, rumbo));
	float alto_oeste = mix(1.35, .75, smoothstep(-1.5, .3, rumbo));
	float cresta = tramo * alto_oeste * (.03 + .05 * smoothstep(.3, .78, texture(ruido, vec2(rumbo * .42, .31)).r)
		+ .012 * texture(ruido, vec2(rumbo * 3.1, .67)).r);
	float lejana = tramo * (.042 + .04 * smoothstep(.35, .8, texture(ruido, vec2(rumbo * .7 + .43, .83)).r));
	vec3 roca = mix(horizonte, cenit, .55) * vec3(.6, .68, .84) * (1.0 - .5 * pow(cerca, 3.0));
	float atras = 1.0 - smoothstep(lejana - .002, lejana + .0006, EYEDIR.y);
	float frente = 1.0 - smoothstep(cresta - .0016, cresta + .0006, EYEDIR.y);
	float arriba = step(-.004, EYEDIR.y);
	cielo = mix(cielo, mix(roca, horizonte, .45), atras * arriba);
	cielo = mix(cielo, roca, frente * arriba);
	COLOR = cielo + vec3(.38,.49,.74)*rayo*(1.0 - ruido_nube*.4)*(1.0 - .75*max(atras, frente)*arriba);
}"""

var j
var sol: DirectionalLight3D
var etapa := ""
var _clima
var _env: Environment
var _cielo: Sky
var _mat: ShaderMaterial
var _original := {}
var _faroles := {}
var _lotes: Array[GeometryInstance3D] = []
var _ventanas: StandardMaterial3D
var _halos: Array[MeshInstance3D] = []
var _inicio: Array
var _actual: Array
var _tiempo := 0.0
var _siguiente: Array
## La fila de ASPECTOS en curso.
var _valores: Array
var _alumbrado := -1.
# x: mezcla de sodio y tubo verde. y: textura de cinta de video (hoy sin uso: ningún aspecto la pide).
var _aspecto := Vector2.ZERO
var _desde := Vector2.ZERO
var _destino := Vector2.ZERO
var _focos := {}
var _mezcla_focos := -1.


func montar(juego):
	j = juego
	_clima = j.clima
	_env = _clima._env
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
	_focos.clear()
	for par in j.edificio.tubos_shop:
		var foco: OmniLight3D = par.foco
		_focos[foco] = [par.energia if j.edificio.sin_luz else foco.light_energy, foco.light_color]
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
	_luces(1.0)
	for par in j.edificio.tubos_shop:
		par.energia = _focos[par.foco][0]
		if not j.edificio.sin_luz:
			par.foco.light_energy = par.energia
		par.foco.light_color = _focos[par.foco][1]
	for foco in j.playa.luces_marquesina:
		if foco is OmniLight3D:
			foco.light_color = _focos[foco][1]
			foco.light_energy = _focos[foco][0]
	_mezcla_focos = -1.
	etapa = ""
	set_process(false)
	if _original.has("espejo"):
		j.luces.cam_espejo.environment = _original.espejo
		j.luces.piso_mat.set_shader_parameter("cielo", _original.charco)
	if j.luces:
		j.luces.jornada(-1., 0.)
		j.luces.estetica(j.luces.estilo)
	_clima._pintar()


func fase(id: String, instantaneo := false):
	if id == "":
		if etapa != "":
			_apagar()
		return
	if not Tramos.existe(id):
		push_error("Luz: no hay tramo " + id)
		return
	if etapa == "":
		_activar()
		instantaneo = true
	if id == etapa and not instantaneo:
		return
	etapa = id
	_desde = _aspecto
	# El aspecto del tramo. El cielo deriva hacia el del tramo que sigue en el día.
	var aspecto: String = Tramos.rasgo(id, "luz")
	_valores = ASPECTOS[aspecto]
	var proximo: String = Tramos.siguiente(id)
	_siguiente = ASPECTOS[Tramos.rasgo(proximo, "luz")] if proximo != "" else _valores
	_destino = Vector2(NOCHE[aspecto], 0.)
	_inicio = _actual.duplicate()
	_tiempo = FUNDIDO if instantaneo else 0.
	_clima.rayos_automaticos = _valores[9] >= .7
	if not _clima.rayos_automaticos:
		_clima._pendientes.clear()
		_clima._pulsos.clear()
		_clima.destello = 0.
		_clima._mudo = 0.
	set_process(true)
	_process(0.)
	_clima._pintar()


func _process(dt: float):
	if etapa == "":
		return
	var antes := _tiempo
	_tiempo += dt
	var valores: Array = _valores
	_aspecto = _desde.lerp(_destino, smoothstep(0., FUNDIDO, _tiempo))
	if _tiempo < FUNDIDO:
		_actual = _mezcla(_inicio, valores, smoothstep(0., FUNDIDO, _tiempo))
	elif antes < 240.:
		# El sol sigue viajando aunque Nico se quede tomando mate. Las luces y la lluvia
		# esperan a la etapa que corresponde para no adelantar el cambio de tiempo.
		var avance := smoothstep(FUNDIDO, 240., _tiempo) * .42
		_actual = _mezcla(valores, _siguiente, avance)
		for i in [8, 9, 10, 11]:
			_actual[i] = valores[i]
	else:
		_bruma(_actual[1])
		_mat.set_shader_parameter("rayo", _clima.destello * _clima.tenue)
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
	_clima._base.densidad = densidad * lerpf(.9, 1.45, noche)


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
	sol.visible = sol.light_energy > .01
	_mat.set_shader_parameter("cenit", fondo)
	_mat.set_shader_parameter("horizonte", horizonte)
	_mat.set_shader_parameter("direccion", sol.basis.z)
	_mat.set_shader_parameter("tinte", sol.light_color)
	_mat.set_shader_parameter("claridad", minf(1., sol.light_energy))
	_mat.set_shader_parameter("nubes", _actual[8])
	_mat.set_shader_parameter("rayo", _clima.destello * _clima.tenue)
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


func _luces(factor: float):
	var noche := _aspecto.x
	if is_equal_approx(_alumbrado, factor) and is_equal_approx(_mezcla_focos, noche):
		return
	_mezcla_focos = noche
	# No reencender los tubos a mitad de un corte. La caja permanece cálida
	# más tiempo que la góndola y los fluorescentes del frente.
	for par in j.edificio.tubos_shop:
		var l: OmniLight3D = par.foco
		var caja := l.position.z > 2.
		l.light_color = (
			Color("ffdaab").lerp(Color("c0ffdf"), noche) if caja else Color("b5e3ed").lerp(Color("94dece"), noche)
		)
		var potencia := lerpf(1.26, 1.33, noche) if caja else lerpf(.80, .52, noche)
		par.energia = _focos[l][0] * potencia
		if not j.edificio.sin_luz and l.light_energy > .06:
			l.light_energy = par.energia
	var de_dia := factor < .5
	if de_dia != (_alumbrado < .5) or _alumbrado < 0.:
		for lote in _lotes:
			lote.cast_shadow = (
				GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				if de_dia
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			)
		for halo in _halos:
			halo.visible = not de_dia
		j.playa.corriente(not de_dia)
	for l in _faroles:
		if _focos.has(l):
			l.light_color = Color("ffdea6").lerp(Color("97f1e3"), noche)
			l.light_energy = _faroles[l] * factor * lerpf(1.23, 1.08, noche)
		else:
			l.light_energy = _faroles[l] * factor
	if _ventanas:
		_ventanas.albedo_color = Color("39434b").lerp(Color.WHITE, factor)
	_alumbrado = factor
