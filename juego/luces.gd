extends Node3D
const Copy = preload("res://copy.gd")
## Luz y reflejos con los trucos que admite Compatibility: glow y curva de tono en el Environment,
## carteles emisivos con halo, un neón en la vidriera, el pavimento mojado con gotas en los charcos,
## y un reflejo plano de baja resolución en los dos charcos grandes. Lo arma turno.gd después del
## mundo; con `-- --sin-luces` no se construye.
## Sin ReflectionProbe: Compatibility las admite (dos por malla), pero medidas en el shop sumaban
## 1 ms, un tirón de ~450 ms al cargar (cada material compila su variante con sonda) y 260 MB de
## atlas con el tamaño por defecto, para un brillo que casi no se ve en materiales tan rugosos.
##
## Calidad: el selector de Ajustes llama `j.luces.calidad("alto" | "medio" | "bajo")`.
##   alto  = todo.
##   medio = glow y charcos con gotas, sin reflejo plano (quedan los reflejos horneados).
##   bajo  = sin glow, sin reflejo plano, sin gotas y sin las luces de color que suma este archivo.

const NIVELES := ["alto", "medio", "bajo"]
## Línea de arte (estética PS2). Lo fijo de todas las variantes:
##   - la vista 3D se dibuja a RESOLUCION (turno.gd, por la escala de la calidad) y se agranda sin filtrar;
##   - toda textura del mundo va con FILTRO, bilineal con mipmaps como en la consola; la única excepción son
##     los carteles y etiquetas de taller.gd, anisotrópicos para que se lean de costado a esta resolución;
##   - temperaturas por ambiente (LUZ): tubo frío en el shop, el depósito y el baño, ámbar en los apliques de
##     afuera y el contenedor, sodio en la ruta y en las columnas del playón, neón rojo y azul en la vidriera.
## Lo que cambia por estética (`estetica(nivel)`, que Ajustes expone): niebla y paleta. La paleta es una
## curva por canal en el ajuste de color del Environment: cuantiza a `niveles` por canal (el banding suave de
## un framebuffer de 16 bits) y enfría las sombras. En la calidad Baja no hay ajuste de color: queda la niebla.
const RESOLUCION := Vector2i(576, 324)
const FILTRO := BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
const LUZ := {
	"tubo": "#bde3e2",
	"tubo_viejo": "#cfe0d4",
	"aplique": "#ffaf60",
	"contenedor": "#ffb873",
	"sodio": "#ffb766",
	"playon": "#c8f2ff",
	"gomeria": "#c4ded9",
}
const ESTETICAS := {
	"ps2":
	{"niebla": .017, "color_niebla": "#1c3140", "saturacion": 1.16, "contraste": 1.07, "niveles": 40, "frio": .07},
	"suave":
	{"niebla": .015, "color_niebla": "#1c3140", "saturacion": 1.14, "contraste": 1.05, "niveles": 0, "frio": .04},
	"limpia":
	{"niebla": .011, "color_niebla": "#1a2b38", "saturacion": 1.08, "contraste": 1.03, "niveles": 0, "frio": 0.0},
}
const ESTETICA_INICIAL := "ps2"
## Capa de render de lo que se ve en el reflejo plano. La cámara principal ve todas las capas.
const CAPA_ESPEJO := 1 << 10
## Luces de color que puede sumar este archivo, entre todas. Cada cartel lleva una como máximo.
const TOPE_LUCES := 3
## Omni en todo el mundo, contando las de los demás archivos: pasado esto no se suma ninguna.
const TOPE_GLOBAL := 32
## Metros desde la cámara a un charco grande para que valga la pena dibujar su reflejo.
const DIST_ESPEJO := 10.0
## Pavimento del playón: el mismo plano de playa.gd.
const PISO := -0.003
## Charcos: el rectángulo XZ que cubre la máscara y los dos grandes, que llevan reflejo plano.
const ZONA_CHARCOS := Rect2(-8, -14, 16, 10)
const CHARCOS_GRANDES := [Rect2(.1, -7.2, 3.0, 1.9), Rect2(-1.5, -12.7, 2.3, 3.3)]
## Dejar libres los parantes aun mirando de costado desde los surtidores.
const PAÑO := preload("res://edificio.gd").VIDRIO_NEON
const NEON := Vector3((PAÑO[0] + PAÑO[1]) * .5, 1.86, -3.93)
const ESCALA_NEON := (PAÑO[1] - PAÑO[0] - .24) / 1.5
const ROJO_NEON := Color(3.4, .42, .5)
const AZUL_NEON := Color(.42, 1.5, 3.4)
const APAGADO := Color(.2, .07, .08)

var j
var g
var nivel := "alto"
## Estética vigente: una clave de ESTETICAS.
var estilo := ESTETICA_INICIAL
var _paletas := {}
var env: Environment
var neon := Node3D.new()
## Tramos del neón: [Label3D o MeshInstance3D, color encendido]. El último parpadea a veces.
var tramos := []
## Los carteles con luz de adentro: [lugar de la corriente, material, energía].
var _retroiluminados: Array = []
var luces_extra: Array[OmniLight3D] = []
var espejo := SubViewport.new()
var cam_espejo := Camera3D.new()
var reflejo_activo := false
var piso_mat: ShaderMaterial
var mascara: ImageTexture
var vidrio_mat: StandardMaterial3D
var azar := RandomNumberGenerator.new()
var _luz_neon: OmniLight3D
var _zumbido: AudioStreamPlayer3D
var _prox_parpadeo := 40.0
var _parpadeo := 0.0
var _t_tramo := 0.0
var _tramo_prendido := true
var _neon_prendido := true
## Hay corriente en el salón: lo avisa la corriente y el neón la sigue.
var red := true
var _env_base := {}
var _calentador: SubViewport
var _cinta
var _noche := -1.
var _tension := 0.
var _factor_neon := 1.


func build(juego) -> void:
	j = juego
	g = juego.g
	azar.seed = 241106
	name = "Luces"
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			env = n.environment
	_tono()
	estetica(estilo)
	_carteles()
	_neon()
	_charcos()
	_espejo()
	_vidrios()
	if DisplayServer.get_name() != "headless":
		_cinta = preload("res://cinta.gd").new()
		_cinta.montar(j.vista, false)
	calidad(nivel)


## Curva de tono y glow. Compatibility tiene glow de un solo modo (pantalla): niveles, mezcla y
## mapa no aplican; sí umbral, intensidad, bloom y escala HDR.
func _tono() -> void:
	# AgX y no ACES: el pie de ACES aplastaba la noche del campo y el neón viraba al rosa. AgX
	# lava un poco, así que va con algo más de exposición, saturación y contraste.
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.45
	env.glow_enabled = true
	env.glow_intensity = .55
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_hdr_scale = 2.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.16
	env.adjustment_contrast = 1.07
	_env_base = {"glow": env.glow_intensity}


## Cambia la estética en caliente (niebla y paleta) sin compilar nada nuevo: las dos variantes del ajuste
## de color (con curva y sin ella) se precalientan en la carga. Acepta «PS2», «Suave» y «Limpia».
func estetica(n: String) -> void:
	n = n.to_lower()
	if n == "nítida":
		n = "limpia"
	if not ESTETICAS.has(n):
		push_warning("luces.gd: estética desconocida " + n)
		return
	estilo = n
	var e: Dictionary = ESTETICAS[n]
	env.fog_density = e.niebla
	env.fog_light_color = Color(e.color_niebla)
	env.adjustment_saturation = e.saturacion
	env.adjustment_contrast = e.contraste
	env.adjustment_color_correction = _paleta(e) if e.niveles > 0 or e.frio > 0.0 else null
	# clima.gd recalcula la niebla en cada cuadro desde su base (lluvia y relámpagos): la base es la nueva.
	var base = j.clima.get("_base") if j and j.get("clima") else null
	if base is Dictionary and base.has("densidad"):
		base.densidad = e.niebla
		base.niebla = env.fog_light_color
	_aplicar_jornada()


## A (Ruta 8) y B (Tubo gastado) comparten la misma pasada de ajuste.
## Los extremos del color ocupan sólo 17 curvas RGB de 256 píxeles en memoria.
func jornada(noche: float, tension: float):
	if is_equal_approx(noche, _noche) and is_equal_approx(tension, _tension):
		return
	_noche = noche
	_tension = tension
	_aplicar_jornada()


func _aplicar_jornada():
	var completa := nivel != "bajo" and estilo != "limpia"
	if j.local.cinta_crt:
		j.local.cinta_crt.graduar(.8 if completa else 0.)
	if _cinta:
		_cinta.graduar(_tension * (.34 if estilo == "ps2" else .15) if completa else 0.)
	if _noche < 0.:
		env.glow_intensity = _env_base.glow
		env.glow_hdr_threshold = 1.
		_factor_neon = 1.
	else:
		var arte: Dictionary = ESTETICAS[estilo]
		# Con Nítida se conserva la luz física pero se retira la curva de color.
		var fuerza := 1. if estilo == "ps2" else (.66 if estilo == "suave" else .3)
		env.glow_intensity = lerpf(_env_base.glow, lerpf(.78, .68, _noche), fuerza)
		env.glow_hdr_threshold = lerpf(1., lerpf(.89, .8, _noche), fuerza)
		env.adjustment_contrast = lerpf(arte.contraste, lerpf(1.14, 1.135, _noche), fuerza)
		env.adjustment_saturation = lerpf(arte.saturacion, lerpf(1.22, .83, _noche), fuerza)
		if completa:
			env.adjustment_color_correction = _curva_jornada(roundi(_noche * 16.))
		elif estilo == "limpia":
			env.adjustment_color_correction = null
		_factor_neon = lerpf(1.9, 2.3, _noche)
	if _luz_neon:
		_energia_neon(_neon_prendido, _tramo_actual())


func _curva_jornada(indice: int) -> ImageTexture:
	if _paletas.has(indice):
		return _paletas[indice]
	var t := indice / 16.
	var negro := Color("071429").lerp(Color("071b1c"), t)
	var blanco := Color("fff0d3").lerp(Color("eaffeb"), t)
	var img := Image.create(256, 1, false, Image.FORMAT_RGB8)
	for i in 256:
		var x := i / 255.
		var c := Color(x, x, x).lerp(negro, pow(1. - x, 3.) * lerpf(.58, .48, t))
		img.set_pixel(i, 0, c.lerp(blanco, x * x * x * .6))
	_paletas[indice] = ImageTexture.create_from_image(img)
	return _paletas[indice]


## Curva por canal de 256 x 1: cuantiza a `niveles` y corre las sombras al azul verdoso de la niebla.
func _paleta(e: Dictionary) -> ImageTexture:
	var clave := "%d/%.2f" % [e.niveles, e.frio]
	if _paletas.has(clave):
		return _paletas[clave]
	var img := Image.create(256, 1, false, Image.FORMAT_RGB8)
	var q := func(v: float) -> float:
		v = clampf(v, 0.0, 1.0)
		return v if e.niveles <= 0 else roundf(v * (e.niveles - 1)) / (e.niveles - 1)
	for x in 256:
		var c := x / 255.0
		var sombra: float = e.frio * c * (1.0 - c) * (1.0 - c) * 2.0
		img.set_pixel(x, 0, Color(q.call(c - sombra * .6), q.call(c + sombra * .2), q.call(c + sombra)))
	_paletas[clave] = ImageTexture.create_from_image(img)
	return _paletas[clave]


## Los carteles retroiluminados y los visores: más luz propia para que el glow les dé halo.
## Comparten material con g.material(color, brillo) y g.material_cartel, así que se ajustan acá.
func _carteles() -> void:
	# Cajas de luz de la marquesina, el tótem y el frente del shop: blanco, filete y banda azul.
	for fila in [
		["playon", "#e3e6e3", .42, .62],
		["playon", "#f0b21e", .55, .9],
		["playon", "#17377f", .32, .55],
		["playon", "#e3e6e3", .6, .85],
		["playon", "#17377f", .45, .7],
		["playon", "#f0b21e", .7, 1.0],
		["shop", "#e3e6e3", .38, .55],
		["shop", "#f0b21e", .5, .8],
		["shop", "#17377f", .25, .42],
		["playon", "#f0b21e", .6, .9],
		["playon", "#1e7a46", .25, .5],
		["playon", "#1d1f22", .25, .25],
		# Visor de cristal líquido de los surtidores.
		["playon", "#a7bf86", .55, 1.05],
	]:
		_brillo(fila[0], fila[1], fila[2], fila[3])
	for lugar in ["playon", "shop"]:
		j.corriente.registrar(lugar, _corriente_carteles.bind(lugar))
	# Caja de luz de los baños y cartel de salida.
	g.material_cartel(false, .35).emission_energy_multiplier = .5
	g.material_cartel(false, .45).emission_energy_multiplier = .62
	# El visor de la caja registradora es un Label3D: más que blanco para que irradie.
	if j.local.get("visor"):
		j.local.visor.modulate = Color("#adfc58") * Color(1.5, 1.5, 1.5)
	var salida := j.edificio.find_child("Cartel_salida", false, false) as Node3D
	if salida:
		_luz(salida.global_position + Vector3(-.25, -.15, 0), "#5cff8a", .5, 1.8)


func _brillo(lugar: String, color: String, antes: float, ahora: float) -> void:
	var clave := color + "/" + str(antes)
	if g._materials.has(clave):
		g._materials[clave].emission_energy_multiplier = ahora
		_retroiluminados.append([lugar, g._materials[clave], ahora])


## Sin corriente el acrílico queda, pero no alumbra. Es sólo energía: no cambia el sombreador.
func _corriente_carteles(hay: bool, lugar: String):
	for fila in _retroiluminados:
		if fila[0] == lugar:
			fila[1].emission_energy_multiplier = fila[2] if hay else 0.0


func _luz(pos: Vector3, color: String, energia: float, radio: float) -> OmniLight3D:
	if luces_extra.size() >= TOPE_LUCES or j.mundo.find_children("*", "OmniLight3D", true, false).size() >= TOPE_GLOBAL:
		push_warning("luces.gd: tope de luces alcanzado")
		return null
	var l: OmniLight3D = g.light(self, pos, color, energia, radio)
	l.set_meta("energia", energia)
	luces_extra.append(l)
	return l


## Neón del shop colgado detrás del vidrio: tubos rojos, la marca en azul y un
## marco de tubo. Mira al playón; desde la caja se lee al revés, como en cualquier vidriera.
func _neon() -> void:
	neon.name = "Neon"
	add_child(neon)
	neon.position = NEON
	neon.rotation.y = PI
	neon.scale = Vector3.ONE * ESCALA_NEON
	var abierto := _tubo_texto(Copy.t("cartel.neon_abierto"), Vector3(0, .1, 0), 1.18, ROJO_NEON)
	var marca := _tubo_texto(Copy.t("cartel.neon_marca"), Vector3(0, -.2, 0), .5, AZUL_NEON)
	tramos.append([abierto, ROJO_NEON])
	# Marco: cuatro tubos finos, en el mismo azul.
	var marco := Node3D.new()
	neon.add_child(marco)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = AZUL_NEON * .55
	# El cubo no trae colores (queda blanco): así usa el programa de las luces sin sombra y no compila otro.
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	for lado in [
		[Vector3(0, .34, 0), Vector3(1.5, .016, .016)],
		[Vector3(0, -.38, 0), Vector3(1.5, .016, .016)],
		[Vector3(-.75, -.02, 0), Vector3(.016, .736, .016)],
		[Vector3(.75, -.02, 0), Vector3(.016, .736, .016)],
	]:
		var t := MeshInstance3D.new()
		t.mesh = g._cube
		t.material_override = mat
		t.position = lado[0]
		t.scale = lado[1]
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marco.add_child(t)
	tramos.append([marco, AZUL_NEON * .55])
	tramos.append([marca, AZUL_NEON])
	# Los tensores llegan al travesaño aunque cambie el tamaño del letrero.
	var alto := (2.40 - NEON.y) / ESCALA_NEON - .34
	for x in [-.6, .6]:
		var cable: MeshInstance3D = g.box(neon, Vector3(x, .34 + alto * .5, 0), Vector3(.008, alto, .008), "#1a1c1d")
		cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_luz_neon = _luz(NEON + Vector3(0, -.15, -.2), "#ff4a5e", .85, 3.4)
	if _luz_neon:
		_luz_neon.add_to_group("red")
	j.corriente.registrar("shop", _corriente)
	# El chisporroteo se carga ahora: la primera vez que sonaba frenaba un cuadro.
	j.sonido._clip("luz_chispa")
	# El zumbido cuelga de audio.gd: así apagar() lo corta con todo lo demás.
	_zumbido = j.sonido._place("luz_neon", NEON, j.sonido.GAIN.luz_neon, j.sonido.RADIOS.luz_neon, true)
	_prox_parpadeo = azar.randf_range(25, 60)


func _tubo_texto(txt: String, pos: Vector3, ancho: float, color: Color) -> Label3D:
	var l: Label3D = g.label(neon, txt, pos, ancho, "#ffffff")
	l.font = g.mano
	g.ancho(l, ancho)
	l.modulate = color
	l.shaded = false
	l.double_sided = true
	# El vidrio del tubo: un contorno tenue del mismo color, que con el glow hace el halo.
	l.outline_size = 10
	l.outline_modulate = Color(color.r, color.g, color.b, .16) * Color(.35, .35, .35, 1)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l


## Pavimento mojado del playón: el sombreador del piso (taller.gd) con agua encima. Se le agregan
## máscara de charcos, rugosidad que baja con la lluvia, anillos de gotas y el reflejo plano.
func _charcos() -> void:
	var nodos := get_tree().get_nodes_in_group("charcos")
	if nodos.is_empty():
		return
	piso_mat = nodos[0].material_override
	var sh := Shader.new()
	sh.code = _codigo_mojado(piso_mat.shader.code)
	piso_mat.shader = sh
	mascara = ImageTexture.create_from_image(_mascara())
	piso_mat.set_shader_parameter("charcos_mascara", mascara)
	piso_mat.set_shader_parameter(
		"zona_charcos",
		Vector4(ZONA_CHARCOS.position.x, ZONA_CHARCOS.position.y, 1.0 / ZONA_CHARCOS.size.x, 1.0 / ZONA_CHARCOS.size.y)
	)
	piso_mat.set_shader_parameter("lluvia", .5)
	piso_mat.set_shader_parameter("cielo", env.fog_light_color.lerp(env.background_color, .5))


## Inyecta el agua en el sombreador del piso. Si cambian las anclas de taller.gd, la prueba lo marca.
func _codigo_mojado(base: String) -> String:
	var uniformes := """uniform float brillo_reflejos = 1.0;
uniform sampler2D charcos_mascara : filter_linear, repeat_disable;
uniform vec4 zona_charcos;
uniform float lluvia = 0.5;
uniform float humedad_piso = 1.0;
uniform float ondas = 1.0;
uniform sampler2D espejo : source_color, filter_linear, repeat_disable, hint_default_black;
uniform float espejo_activo = 0.0;
uniform vec3 cielo : source_color = vec3(0.1, 0.16, 0.22);
// Anillos de gotas en celdas: cada una tiene su centro y su fase. Devuelve la pendiente en XZ.
vec2 onda(vec2 p, float t) {
	vec2 celda = floor(p);
	float h = fract(sin(dot(celda, vec2(127.1, 311.7))) * 43758.5453);
	vec2 d = fract(p) - 0.5 - (vec2(fract(h * 7.13), fract(h * 3.71)) - 0.5) * 0.5;
	float fase = fract(t + h);
	float r = length(d);
	float frente = fase * 0.42;
	float anillo = sin((r - frente) * 46.0) * (1.0 - fase) * smoothstep(0.07, 0.0, abs(r - frente));
	return d / max(r, 0.001) * anillo;
}"""
	var agua := """EMISSION = r.rgb * r.a * brillo_reflejos;
		// Agua: con lluvia el pavimento brilla más; en los charcos queda oscuro y casi espejo.
		vec2 cq = (pos_mundo.xz - zona_charcos.xy) * zona_charcos.zw;
		vec4 mc = texture(charcos_mascara, cq) * dentro(cq);
		// El cordón corta luz ambiente y deja una junta oscura hasta en seco.
		color *= 1.0 - mc.b * 0.42;
		// Borde ancho: el agua se come el pavimento de a poco, sin la línea de un recorte.
		float charco = smoothstep(0.3, 0.7, mc.r + lluvia * 0.12) * (1.0 - s.a) * humedad_piso;
		rug = mix(rug, rug * mix(0.85, 0.55, lluvia), (1.0 - s.a) * humedad_piso);
		rug = mix(rug, 0.1, charco);
		// El asfalto empapado oscurece: así el charco se lee también sin reflejo plano (Media y Baja).
		color *= mix(1.0, 0.62, charco);
		vec2 pendiente = vec2(0.0);
		if (ondas > 0.0 && charco > 0.01) {
			float ritmo = TIME * mix(0.6, 1.4, lluvia);
			pendiente = onda(pos_mundo.xz * 2.3, ritmo) + onda(pos_mundo.xz * 3.1 + 17.0, ritmo * 1.27) * 0.7;
			pendiente *= charco * ondas * smoothstep(0.05, 0.35, lluvia);
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(pendiente.x, 0.0, pendiente.y, 0.0)).xyz * 0.35);
		}
		// El agua siempre devuelve algo del cielo nublado, más cuanto más rasante se la mira.
		float rasante = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		EMISSION += cielo * charco * mix(0.25, 1.0, rasante);
		// Reflejo plano: la vista espejada se lee en coordenadas de pantalla, corrida por las ondas.
		float k = charco * mc.g * espejo_activo;
		if (k > 0.001) {
			vec3 refl = texture(espejo, vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + pendiente * 0.025).rgb;
			// El agua devuelve menos de lo que recibe: el reflejo nunca queda más claro que el cielo de
			// verdad. El cielo ya viene en la vista espejada (su fondo), no se suma otra vez.
			float fres = mix(0.6, 0.95, pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0));
			EMISSION = mix(EMISSION, refl * fres, k);
			color *= 1.0 - 0.6 * k;
		}"""
	var anclas := ["uniform float brillo_reflejos = 1.0;", "EMISSION = r.rgb * r.a * brillo_reflejos;"]
	for a in anclas:
		if base.count(a) != 1:
			push_error("luces.gd: el sombreador del piso cambió, falta el ancla " + a)
			return base
	return base.replace(anclas[0], uniformes).replace(anclas[1], agua)


## Máscara de charcos en ZONA_CHARCOS, a 8 píxeles por metro. R: agua (ruido con las juntas más
## bajas y los dos charcos grandes). G: reflejo plano. B: sombra de contacto de las islas.
func _mascara() -> Image:
	var px := 8.0
	var tam := Vector2i(int(ZONA_CHARCOS.size.x * px), int(ZONA_CHARCOS.size.y * px))
	var img := Image.create(tam.x, tam.y, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 3112006
	ruido.frequency = .09
	for y in tam.y:
		for x in tam.x:
			var p := ZONA_CHARCOS.position + Vector2(x + .5, y + .5) / px
			var agua := .22 + ruido.get_noise_2d(x, y) * .5
			var grande := 0.0
			for c in CHARCOS_GRANDES:
				var r: Rect2 = c
				var d := (p - r.get_center()) / (r.size * .5)
				grande = maxf(
					grande, clampf((1.0 - d.length()) * 3.0 + ruido.get_noise_2d(x * 2.0, y * 2.0) * .6, 0, 1)
				)
			# Las islas de los surtidores están más altas: ahí no se junta agua.
			if absf(absf(p.x) - 3.0) < 1.0 and p.y > -11.9 and p.y < -8.4:
				agua = 0.0
			# Mismo cordón que playa._surtidor, de 1,47 × 2,54 metros.
			var borde := Vector2(absf(p.x) - 3., p.y + 10.28).abs() - Vector2(.735, 1.27)
			var contacto := 1. - smoothstep(0., .38, borde.max(Vector2.ZERO).length())
			img.set_pixel(x, y, Color(maxf(agua, grande), grande, contacto, 1))
	return img


## Reflejo plano: una cámara espejada por el plano del piso que dibuja, a baja resolución, solo lo
## que vale reflejar (capa CAPA_ESPEJO: marquesina, surtidores, el frente del shop y el neón).
func _espejo() -> void:
	espejo.name = "Espejo"
	espejo.size = Vector2i(288, 162)
	espejo.world_3d = j.vista.find_world_3d()
	espejo.msaa_3d = Viewport.MSAA_DISABLED
	espejo.positional_shadow_atlas_size = 0
	espejo.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(espejo)
	cam_espejo.cull_mask = CAPA_ESPEJO
	cam_espejo.far = 60.0
	# Sin curva ni glow: el reflejo entra como emisión del piso y el tono se aplica una sola vez.
	var e := env.duplicate() as Environment
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = 1.0
	e.glow_enabled = false
	e.adjustment_enabled = false
	cam_espejo.environment = e
	espejo.add_child(cam_espejo)
	cam_espejo.current = true
	if piso_mat:
		piso_mat.set_shader_parameter("espejo", espejo.get_texture())
	_marcar_reflejables()


func _marcar_reflejables() -> void:
	var zona := AABB(Vector3(-11, .02, -18), Vector3(22, 9, 17))
	var tienda := AABB(Vector3(-5.2, .02, -4.6), Vector3(10.4, 3.4, 9))
	var piso_charcos := get_tree().get_nodes_in_group("charcos")
	for n in j.mundo.find_children("*", "GeometryInstance3D", true, false):
		if n is CPUParticles3D or n in piso_charcos or not n.is_inside_tree():
			continue
		# El sedán de la portada se arma en el origen, pero sólo se ve en la ruta.
		if j.titulo.is_ancestor_of(n):
			continue
		var gi := n as GeometryInstance3D
		var caja := gi.global_transform * gi.get_aabb()
		# Lo grande (el terreno) y lo que queda a ras del piso taparía la cámara de abajo.
		if caja.size.length() > 20.0 or caja.end.y < .08:
			continue
		var emite := false
		var m = gi.material_override
		if m is BaseMaterial3D:
			emite = m.emission_enabled or m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
		# Los detalles opacos diminutos no se distinguen en el espejo de baja resolución.
		if not emite and caja.size.length_squared() < .15 * .15:
			continue
		if zona.intersects(caja) or (emite and tienda.intersects(caja)) or neon.is_ancestor_of(gi):
			gi.layers |= CAPA_ESPEJO


## Vidrios del shop: dejan de ser planos sin luz y toman el brillo especular de los tubos,
## con alfa premultiplicado para que el reflejo no se apague con la transparencia.
func _vidrios() -> void:
	vidrio_mat = j.edificio.vidrio
	vidrio_mat.set_meta("original", [vidrio_mat.shading_mode, vidrio_mat.roughness, vidrio_mat.blend_mode])
	# Las dos variantes (brillante en Alta y Media, plana en Baja) se precalientan y quedan vivas: así
	# cambiar la calidad desde Ajustes no compila nada, se arranque con la que se arranque.
	var brillante := vidrio_mat.duplicate() as StandardMaterial3D
	brillante.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	brillante.blend_mode = BaseMaterial3D.BLEND_MODE_PREMULT_ALPHA
	g.precalentar(brillante)
	g.precalentar(vidrio_mat.duplicate())


func _vidrio_brillante(si: bool) -> void:
	if not vidrio_mat:
		return
	if si:
		vidrio_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		vidrio_mat.blend_mode = BaseMaterial3D.BLEND_MODE_PREMULT_ALPHA
		vidrio_mat.roughness = .06
		vidrio_mat.metallic_specular = .9
	else:
		var o: Array = vidrio_mat.get_meta("original")
		vidrio_mat.shading_mode = o[0]
		vidrio_mat.roughness = o[1]
		vidrio_mat.blend_mode = o[2]


## Precalentar: Compatibility compila cada variante la primera vez que la dibuja. Una vista oculta
## mira el playón, el frente y el shop un par de cuadros al cargar, con el reflejo puesto.
func preparar_vistas(carga) -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Compilar la pasada de cinta detrás de la carga y apagarla hasta el clímax.
	_cinta.graduar(.01)
	_calentador = SubViewport.new()
	_calentador.size = Vector2i(160, 90)
	_calentador.world_3d = j.vista.find_world_3d()
	_calentador.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var c := Camera3D.new()
	# Con su propio Environment, glow y ajustes de color compilan aunque se arranque en Baja: cambiar a
	# Alta desde Ajustes no congela. La vista principal no se entera.
	var e := env.duplicate() as Environment
	e.glow_enabled = true
	e.adjustment_enabled = true
	c.environment = e
	_calentador.add_child(c)
	add_child(_calentador)
	c.current = true
	# Un segundo calentador con la otra variante del ajuste de color (con curva o sin ella): cambiar la
	# estética desde Ajustes tampoco compila.
	var otra := SubViewport.new()
	otra.size = Vector2i(32, 18)
	otra.world_3d = _calentador.world_3d
	otra.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var c2 := Camera3D.new()
	var e2 := e.duplicate() as Environment
	e2.adjustment_color_correction = null if env.adjustment_color_correction else _paleta(ESTETICAS.ps2)
	c2.environment = e2
	otra.add_child(c2)
	_calentador.add_child(otra)
	c2.current = true
	var vistas := [
		[Vector3(1.0, 1.6, -7.5), Vector3(1.8, 1.4, -4)],
		[Vector3(.3, 1.7, -5.6), Vector3(0, .2, -11)],
		[Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
		[Vector3(1.5, 1.6, -16.5), Vector3(0, 1.0, -8)],
	]
	# La segunda vista sólo se necesita para la curva de color. Separarla
	# del espejo evita compilar las tres variantes en el mismo cuadro.
	for i in vistas.size():
		var v: Array = vistas[i]
		c.look_at_from_position(v[0], v[1])
		if i == 0:
			carga.avance(.92)
			var lejos := c.far
			for alcance in [1., 3., 4.5, 7., 12., lejos]:
				c.far = alcance
				await RenderingServer.frame_post_draw
			_cinta.graduar(0.)
			c2.far = 1.
			c2.look_at_from_position(v[0], v[1])
			otra.render_target_update_mode = SubViewport.UPDATE_ONCE
			carga.avance(.93)
			await RenderingServer.frame_post_draw
		_reflejar(c)
		espejo.render_target_update_mode = SubViewport.UPDATE_ONCE
		carga.avance(.94 + .01 * i)
		await RenderingServer.frame_post_draw
		# Las cámaras de seguridad con el reflejo puesto: la primera vez que el monitor pedía un cuadro del
		# playón con el piso espejado congelaba 58 ms (el viernes, al volver de la Cámara 2). Sin espejo, 9.
		if i == 1 and piso_mat and j.local and j.local.has_method("vista_camara"):
			piso_mat.set_shader_parameter("espejo_activo", 1.0)
			espejo.render_target_update_mode = SubViewport.UPDATE_ONCE
			for camara_seguridad in j.local.CAMARAS:
				j.local.vista_camara(camara_seguridad)
			await RenderingServer.frame_post_draw
			piso_mat.set_shader_parameter("espejo_activo", 0.0)
		# El espejo y el mostrador reciben el destello a la vez en la partida.
		if i in [1, 2]:
			j.clima.calentar_rayo(true)
			espejo.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			j.clima.calentar_rayo(false)
	_calentador.queue_free()
	_calentador = null
	calidad(nivel)
	_activar_espejo(reflejo_activo)


## Aplica un nivel de calidad. Acepta también «alta», «media» y «baja».
func calidad(n: String) -> void:
	n = {"alta": "alto", "media": "medio", "baja": "bajo"}.get(n.to_lower(), n.to_lower())
	if not n in NIVELES:
		push_warning("luces.gd: calidad desconocida " + n)
		return
	nivel = n
	env.glow_enabled = nivel != "bajo"
	# Los ajustes de color piden una pasada más de posproceso: en bajo queda solo la curva.
	env.adjustment_enabled = nivel != "bajo"
	_aplicar_jornada()
	# El neón y el cartel de salida son de red: sin corriente en el salón no vuelven con un cambio de calidad.
	var con_red: bool = j.get("corriente") == null or j.corriente.hay("shop")
	for l in luces_extra:
		l.visible = nivel != "bajo" and con_red
	_vidrio_brillante(nivel != "bajo")
	if piso_mat:
		piso_mat.set_shader_parameter("ondas", 0.0 if nivel == "bajo" else 1.0)
	if not espejo_permitido():
		_activar_espejo(false)
	get_tree().call_group(&"aspecto", "calidad", nivel)  # gancho de aspecto.gd: la capa sigue la calidad


func espejo_permitido() -> bool:
	return nivel == "alto" and piso_mat != null and j.clima.humedad_piso > .01


func _activar_espejo(si: bool) -> void:
	reflejo_activo = si
	if _calentador == null:
		espejo.render_target_update_mode = (SubViewport.UPDATE_ALWAYS if si else SubViewport.UPDATE_DISABLED)
	if piso_mat:
		piso_mat.set_shader_parameter("espejo_activo", 1.0 if si else 0.0)


## Un charco grande está en pantalla y cerca de la cámara.
func charco_a_la_vista(cam: Camera3D) -> bool:
	# Desde adentro el charco se ve chico a través del vidrio: no paga una vista entera.
	if cam == null or j.interior(cam.global_position):
		return false
	for c in CHARCOS_GRANDES:
		var r: Rect2 = c
		var centro := Vector3(r.get_center().x, PISO, r.get_center().y)
		if cam.global_position.distance_to(centro) > DIST_ESPEJO:
			continue
		for p in [
			centro,
			Vector3(r.position.x, PISO, r.position.y),
			Vector3(r.end.x, PISO, r.end.y),
			Vector3(r.position.x, PISO, r.end.y),
			Vector3(r.end.x, PISO, r.position.y)
		]:
			if cam.is_position_in_frustum(p):
				return true
	return false


## Copia la cámara reflejada por el plano del piso. La base se invierte en Y del mundo y en Y local:
## así es una rotación válida y la imagen sale dada vuelta en vertical (el sombreador la lee al revés).
func _reflejar(cam: Camera3D) -> void:
	var t := cam.global_transform
	var b := t.basis
	var x := Vector3(b.x.x, -b.x.y, b.x.z)
	var y := Vector3(-b.y.x, b.y.y, -b.y.z)
	var z := Vector3(b.z.x, -b.z.y, b.z.z)
	cam_espejo.global_transform = Transform3D(Basis(x, y, z), Vector3(t.origin.x, 2.0 * PISO - t.origin.y, t.origin.z))
	cam_espejo.fov = cam.fov
	cam_espejo.near = cam.near


func _process(dt: float) -> void:
	if not j:
		return
	if piso_mat:
		piso_mat.set_shader_parameter("lluvia", j.clima.intensidad)
		piso_mat.set_shader_parameter("humedad_piso", j.clima.humedad_piso)
	var cam: Camera3D = j.vista.get_camera_3d()
	var ver := espejo_permitido() and charco_a_la_vista(cam)
	if ver != reflejo_activo:
		_activar_espejo(ver)
	if reflejo_activo and _calentador == null:
		_reflejar(cam)
	_neon_paso(dt)


## La corriente avisa (corriente.gd): el neón se apaga o vuelve en el acto, no en el cuadro que sigue.
func _corriente(hay: bool):
	red = hay
	if tramos.size() > 0:
		_neon_paso(0.0)


## Las cámaras propias de las luces: el espejo de los charcos y las que precalientan sombreadores. Ninguna
## es de Nico (turno.camaras_ajenas()).
func camaras() -> Array:
	var lista: Array = [cam_espejo]
	if _calentador:
		lista.append_array(_calentador.find_children("*", "Camera3D", true, false))
	return lista


## El neón sigue a los tubos del shop (si parpadean o se cortan, él también) y cada tanto el
## tramo del horario chisporrotea solo.
func _neon_paso(dt: float) -> void:
	var prendido := true
	var focos: Array = j.edificio.luces_shop
	if focos.size() > 0:
		prendido = red and focos[0].visible and focos[0].light_energy > .2
	_prox_parpadeo -= dt
	if _prox_parpadeo <= 0.0 and prendido:
		_parpadeo = azar.randf_range(.5, 1.4)
		_prox_parpadeo = azar.randf_range(30, 80)
		j.sonido.play_fx("luz_chispa", neon.global_position)
	var tramo := true
	if _parpadeo > 0.0:
		_parpadeo -= dt
		_t_tramo -= dt
		if _t_tramo <= 0.0:
			_tramo_prendido = azar.randf() < .45
			_t_tramo = azar.randf_range(.03, .14)
		tramo = _tramo_prendido or _parpadeo <= 0.0
	if prendido == _neon_prendido and tramo == _tramo_actual():
		return
	_neon_prendido = prendido
	_pintar_neon(prendido, tramo)


func _tramo_actual() -> bool:
	var ultimo: Array = tramos[-1]
	return ultimo[0].get_meta("prendido", true)


func _pintar_neon(prendido: bool, tramo: bool) -> void:
	for i in tramos.size():
		var t: Array = tramos[i]
		var on := prendido and (tramo or i < tramos.size() - 1)
		t[0].set_meta("prendido", on)
		var color: Color = t[1] if on else APAGADO
		if t[0] is Label3D:
			t[0].modulate = color
		else:
			for m in t[0].get_children():
				m.material_override.albedo_color = color
	_energia_neon(prendido, tramo)
	if _zumbido:
		_zumbido.volume_db = j.sonido.GAIN.luz_neon if prendido else -80.0


func _energia_neon(prendido: bool, tramo: bool):
	# La luz de red se oculta, no se lleva a cero.
	if _luz_neon:
		_luz_neon.light_energy = _luz_neon.get_meta("energia") * _factor_neon * (1. if tramo else .8)
		_luz_neon.visible = prendido
