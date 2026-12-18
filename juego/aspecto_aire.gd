extends Node3D
## El aire de la capa de aspecto: lo que hay entre la cámara y las cosas.
##   - Velo: un cuadrilátero de pantalla completa que lee la profundidad. Oscurece los rincones y el
##     contacto de las cosas con el piso (oclusión de ocho muestras con giro en trama de 4x4), tiende una
##     bruma baja sobre el campo y la ruta de noche, y oscurece el fondo cuando Nico mira de cerca lo que
##     tiene en la mano. Una sola pasada con alfa premultiplicado: no lee el color, así que la lluvia, los
##     vidrios y los carteles se dibujan como siempre.
##   - Conos: el aire iluminado debajo de cada farol de afuera, en una MultiMesh aditiva que sigue la
##     energía y el color de su luz. Con lluvia se cargan y se ve caer el agua adentro.
##   - Bichos: motas que giran alrededor de los faroles prendidos en las noches secas, y polvo lento bajo
##     los tubos del shop. Otra MultiMesh, animada en el sombreador.
##   - Recorte: una luz corta detrás de lo que se mira de cerca.
## Todo cuelga de este nodo. Con la calidad Baja no se dibuja nada.

const VELO := """shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D hondura : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D manto : filter_linear, repeat_enable;
uniform vec2 vista_px = vec2(576.0, 324.0);
uniform float oclusion = 0.0;
uniform float radio = 0.5;
uniform int pares = 16;
uniform float bruma = 0.0;
uniform vec3 color_bruma : source_color = vec3(0.1, 0.14, 0.17);
uniform float espesor = 0.8;
uniform vec2 deriva = vec2(0.0);
uniform vec4 claro = vec4(0.0, -8.0, 16.0, 44.0);
uniform float foco = 0.0;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
	// Solo en la vista del juego: el monitor de la caja y los calentadores comparten el mundo.
	if (abs(VIEWPORT_SIZE.x - vista_px.x) > 0.5 || abs(VIEWPORT_SIZE.y - vista_px.y) > 0.5) {
		POSITION = vec4(4.0, 4.0, 4.0, 1.0);
	}
}

vec3 punto(vec2 uv, mat4 inversa) {
	vec4 v = inversa * vec4(vec3(uv, texture(hondura, uv).r) * 2.0 - 1.0, 1.0);
	return v.xyz / v.w;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 tx = 1.0 / VIEWPORT_SIZE;
	vec3 p = punto(uv, INV_PROJECTION_MATRIX);
	float lejos = -p.z;
	float sombra = 0.0;
	if (oclusion > 0.0 && lejos < 26.0) {
		// Pares de muestras opuestas. Sobre un plano, visto con el ángulo que sea, las dos mitades de
		// un par se cancelan: no hace falta la normal y una pared lisa nunca se ensucia sola. Lo que
		// queda es lo que se cierra sobre el punto: un rincón, un zócalo, el pie de una cosa.
		vec3 v = -normalize(p);
		float r = min(radio * PROJECTION_MATRIX[1][1] * 0.5 / lejos, 0.11);
		float tope = radio * radio;
		float suma = 0.0;
		for (int i = 0; i < pares; i++) {
			// Dos anillos de ocho rumbos, el segundo corrido medio paso y más corto.
			float a = (float(i) + 0.25 + 0.5 * float(i / 8)) * 0.3926991;
			vec2 o = vec2(cos(a) * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, sin(a)) * r * (i < 8 ? 1.0 : 0.45);
			vec3 qa = punto(uv + o, INV_PROJECTION_MATRIX) - p;
			vec3 qb = punto(uv - o, INV_PROJECTION_MATRIX) - p;
			float la = dot(qa, qa);
			float lb = dot(qb, qb);
			float ca = dot(qa, v) * inversesqrt(la + 0.000001);
			float cb = dot(qb, v) * inversesqrt(lb + 0.000001);
			// Una muestra que cae lejos (otro objeto, el fondo) anula el par.
			float va = 1.0 - smoothstep(tope * 0.7, tope * 2.4, la);
			float vb = 1.0 - smoothstep(tope * 0.7, tope * 2.4, lb);
			suma += max(ca + cb - 0.05, 0.0) * va * vb;
		}
		// De lejos el radio no llega a dos píxeles y las muestras caerían sobre el mismo: se apaga.
		float alcance = smoothstep(1.5, 4.0, r * VIEWPORT_SIZE.y) * (1.0 - smoothstep(12.0, 26.0, lejos));
		sombra = clamp(suma / float(pares) * 1.25 * oclusion, 0.0, 0.6) * alcance;
	}
	float velo = 0.0;
	if (bruma > 0.0) {
		// Niebla que se apoya en el suelo: la densidad cae con la altura y se integra a lo largo del rayo.
		vec3 ojo = INV_VIEW_MATRIX[3].xyz;
		vec3 mundo = (INV_VIEW_MATRIX * vec4(p, 1.0)).xyz;
		float tramo = min(length(p), 110.0);
		vec3 rumbo = normalize(mundo - ojo);
		float y0 = max(ojo.y, 0.0) / espesor;
		float y1 = max(ojo.y + rumbo.y * tramo, 0.0) / espesor;
		float dy = y1 - y0;
		float medio = abs(dy) > 0.02 ? (exp(-y0) - exp(-y1)) / dy : exp(-y0);
		vec2 donde = (ojo + rumbo * min(tramo, 45.0)).xz;
		float banco = texture(manto, donde * 0.011 + deriva).r;
		// Bajo las luces de la estación el piso está tibio y no junta niebla: empieza en la banquina.
		float campo = smoothstep(claro.z, claro.w, length(donde - claro.xy));
		velo = min(1.0 - exp(-bruma * campo * tramo * medio * (0.3 + 1.5 * banco * banco)), 0.7);
	}
	// Mirando lo que se tiene en la mano: lo que queda a más de un brazo se apaga.
	float fondo = foco * smoothstep(0.8, 1.7, lejos) * 0.46;
	float pasa = (1.0 - sombra) * (1.0 - velo) * (1.0 - fondo);
	ALBEDO = color_bruma * velo * (1.0 - fondo);
	ALPHA = 1.0 - pasa;
}"""

const CONO := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front, shadows_disabled, fog_disabled;
uniform sampler2D manto : filter_linear, repeat_enable;
uniform float carga = 0.5;
uniform float lluvia = 0.0;
varying vec3 mundo;
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	// De la boca del farol al piso: la luz se abre y se pierde.
	float baja = clamp(UV.y * 2.0, 0.0, 1.0);
	float caida = pow(1.0 - baja, 1.7) * 0.92 + 0.08;
	// Solo se dibuja la cara de atrás: un borde de canto atraviesa poco aire.
	float espesor = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.5);
	float cerca = smoothstep(0.5, 3.0, length(VERTEX));
	float lejos = exp(-length(VERTEX) * 0.022);
	// El agua que cae cruza la luz: vetas finas que bajan rápido.
	float veta = texture(manto, vec2(mundo.x * 0.83 + mundo.z * 0.61, mundo.y * 0.07 + TIME * 0.9)).r;
	float vaho = texture(manto, mundo.xz * 0.09 + vec2(TIME * 0.011, mundo.y * 0.05)).r;
	float aire = carga * (0.55 + 0.9 * vaho) + lluvia * smoothstep(0.52, 0.8, veta) * 0.9;
	ALBEDO = COLOR.rgb * caida * espesor * cerca * lejos * aire;
}"""

const BICHO := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float vuelo = 1.0;
varying float brillo;
void vertex() {
	// Cada mota guarda en INSTANCE_CUSTOM su fase, su radio, su rapidez y su tamaño.
	float t = TIME * INSTANCE_CUSTOM.b + INSTANCE_CUSTOM.r * 61.0;
	float r = INSTANCE_CUSTOM.g;
	vec3 orbita = vec3(sin(t * 1.7 + INSTANCE_CUSTOM.r * 9.0), sin(t * 2.3) * 0.5 - 0.35, cos(t * 1.3 + sin(t * 0.7) * 2.0)) * r;
	vec3 centro = MODEL_MATRIX[3].xyz + orbita;
	float lado = INSTANCE_CUSTOM.a;
	vec4 en_vista = VIEW_MATRIX * vec4(centro, 1.0);
	en_vista.xy += VERTEX.xy * lado;
	POSITION = PROJECTION_MATRIX * en_vista;
	// Más cerca de la lámpara, más luz; titila con el aleteo.
	brillo = (1.0 - 0.6 * length(orbita) / max(r, 0.001) * 0.5) * (0.6 + 0.4 * sin(t * 23.0));
	brillo *= smoothstep(34.0, 20.0, -en_vista.z) * vuelo;
}
void fragment() {
	vec2 d = UV - 0.5;
	ALBEDO = COLOR.rgb * brillo * smoothstep(0.5, 0.15, length(d));
}"""

## Faroles de afuera con cono: más altos que esto.
const ALTO_FAROL := 2.8
## Cada cuánto se copian la energía y el color de las luces a los conos.
const SEGUIR := .2
const BICHOS_POR_FAROL := 9
const POLVO_POR_TUBO := 7

var j
var velo := MeshInstance3D.new()
var mat_velo := ShaderMaterial.new()
var conos := MultiMeshInstance3D.new()
var mat_cono := ShaderMaterial.new()
var bichos := MultiMeshInstance3D.new()
var mat_bicho := ShaderMaterial.new()
var recorte := OmniLight3D.new()
## [luz, índice del cono, primer bicho, cuántos bichos, es de adentro].
var _faroles: Array = []
var _t := 0.
var _deriva := Vector2.ZERO
var _foco := 0.
var activo := true
## Fuerzas de la calidad vigente (0 las apaga).
var fuerza_oclusion := 1.
var fuerza_bruma := 1.


func montar(juego) -> void:
	j = juego
	name = "Aire"
	var manto := _manto()
	_armar_velo(manto)
	_armar_faroles(manto)
	recorte.name = "Recorte"
	recorte.omni_range = .85
	recorte.omni_attenuation = 1.1
	recorte.light_energy = 0.
	recorte.light_specular = .2
	recorte.shadow_enabled = false
	recorte.visible = false
	recorte.set_meta("sombra", false)
	add_child(recorte)
	for m in [mat_velo, mat_cono, mat_bicho]:
		j.g.precalentar(m)


func _armar_velo(manto: Texture2D) -> void:
	mat_velo.shader = Shader.new()
	mat_velo.shader.code = VELO
	mat_velo.render_priority = 127
	mat_velo.set_shader_parameter("manto", manto)
	velo.name = "Velo"
	velo.mesh = QuadMesh.new()
	velo.material_override = mat_velo
	velo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	velo.extra_cull_margin = 16384.
	velo.ignore_occlusion_culling = true
	add_child(velo)


## Un cono por cada luz fija de afuera que cuelga alta, y motas alrededor. Los tubos del shop llevan polvo.
func _armar_faroles(manto: Texture2D) -> void:
	var afuera: Array = []
	for raiz in [j.playa, j.afueras]:
		if raiz == null:
			continue
		for n in raiz.get_children():
			if (n is OmniLight3D or n is SpotLight3D) and not n.shadow_enabled:
				var p: Vector3 = n.global_position
				if p.y >= ALTO_FAROL and not j.interior(p):
					afuera.append(n)
	var adentro: Array = []
	for par in j.edificio.tubos_shop:
		adentro.append(par.foco)
	var azar := RandomNumberGenerator.new()
	azar.seed = 61106
	# Conos.
	var cono := CylinderMesh.new()
	cono.top_radius = .07
	cono.bottom_radius = 1.
	cono.height = 1.
	cono.radial_segments = 14
	cono.rings = 3
	cono.cap_top = false
	cono.cap_bottom = false
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = cono
	mm.instance_count = afuera.size()
	mat_cono.shader = Shader.new()
	mat_cono.shader.code = CONO
	mat_cono.set_shader_parameter("manto", manto)
	# Motas.
	var total: int = afuera.size() * BICHOS_POR_FAROL + adentro.size() * POLVO_POR_TUBO
	var mb := MultiMesh.new()
	mb.transform_format = MultiMesh.TRANSFORM_3D
	mb.use_colors = true
	mb.use_custom_data = true
	mb.mesh = QuadMesh.new()
	mb.instance_count = total
	mat_bicho.shader = Shader.new()
	mat_bicho.shader.code = BICHO
	var k := 0
	for i in afuera.size():
		var l: Light3D = afuera[i]
		var p: Vector3 = l.global_position
		var alto := p.y + .02
		var ancho := alto * .62
		var base := Basis.IDENTITY
		if l is SpotLight3D:
			# El cono sigue al haz: su eje es hacia donde apunta el foco.
			var eje: Vector3 = -l.global_basis.z
			alto = minf(l.spot_range, alto / maxf(-eje.y, .25))
			ancho = alto * tan(deg_to_rad(minf(l.spot_angle, 50.))) * .8
			base = Basis(Quaternion(Vector3.DOWN, eje))
		mm.set_instance_transform(i, Transform3D(base * Basis.from_scale(Vector3(ancho, alto, ancho)), p + base * Vector3.DOWN * alto * .5))
		mm.set_instance_color(i, Color.BLACK)
		_faroles.append([l, i, k, BICHOS_POR_FAROL, false])
		for b in BICHOS_POR_FAROL:
			mb.set_instance_transform(k, Transform3D(Basis.IDENTITY, p + Vector3.DOWN * .15))
			mb.set_instance_custom_data(
				k, Color(azar.randf(), azar.randf_range(.18, .75), azar.randf_range(1.1, 2.6), azar.randf_range(.022, .04))
			)
			mb.set_instance_color(k, Color.BLACK)
			k += 1
	for l in adentro:
		_faroles.append([l, -1, k, POLVO_POR_TUBO, true])
		for b in POLVO_POR_TUBO:
			var p: Vector3 = l.global_position + Vector3(azar.randf_range(-.5, .5), -.35, azar.randf_range(-.3, .3))
			mb.set_instance_transform(k, Transform3D(Basis.IDENTITY, p))
			mb.set_instance_custom_data(
				k, Color(azar.randf(), azar.randf_range(.35, .8), azar.randf_range(.035, .09), azar.randf_range(.012, .018))
			)
			mb.set_instance_color(k, Color.BLACK)
			k += 1
	conos.name = "Conos"
	conos.multimesh = mm
	conos.material_override = mat_cono
	conos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	conos.extra_cull_margin = 16384.
	add_child(conos)
	bichos.name = "Bichos"
	bichos.multimesh = mb
	bichos.material_override = mat_bicho
	bichos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bichos.extra_cull_margin = 16384.
	add_child(bichos)
	j.g.precalentar(mat_cono, cono)
	j.g.precalentar(mat_bicho, mb.mesh)


## Aplica la calidad: «bajo» apaga todo, «medio» deja la oclusión más corta.
func calidad(nivel: String) -> void:
	activo = nivel != "bajo"
	visible = activo
	fuerza_oclusion = 1.
	# Dieciséis pares de muestras en Alta y un solo anillo de ocho en Media.
	mat_velo.set_shader_parameter("pares", 16 if nivel == "alto" else 8)
	fuerza_bruma = 1.
	if not activo:
		recorte.visible = false


## `m`: el momento que calcula aspecto.gd (noche, lluvia, adentro, mirando y los colores del aire).
func paso(dt: float, m: Dictionary) -> void:
	if not activo:
		return
	var tam: Vector2i = j.vista.size
	mat_velo.set_shader_parameter("vista_px", Vector2(tam))
	mat_velo.set_shader_parameter("oclusion", fuerza_oclusion * lerpf(.8, 1., m.noche))
	mat_velo.set_shader_parameter("radio", .55)
	# La bruma es de la noche y del alba, de afuera, y se carga con la humedad.
	var bruma: float = m.noche * (1. - m.adentro) * lerpf(.012, .03, m.humedad) * fuerza_bruma
	mat_velo.set_shader_parameter("bruma", bruma)
	mat_velo.set_shader_parameter("color_bruma", m.color_bruma)
	_deriva += Vector2(j.clima.viento.x, j.clima.viento.z) * dt * .0006
	mat_velo.set_shader_parameter("deriva", _deriva)
	_foco = move_toward(_foco, 1. if m.mirando else 0., dt * 3.5)
	mat_velo.set_shader_parameter("foco", _foco)
	mat_cono.set_shader_parameter("carga", lerpf(.34, 1., m.humedad))
	mat_cono.set_shader_parameter("lluvia", m.lluvia)
	mat_bicho.set_shader_parameter("vuelo", 1.)
	_recortar(m)
	_t -= dt
	if _t <= 0.:
		_t = SEGUIR
		_seguir(m)


## Los conos y las motas copian a su luz: apagada, de día o cortada, no hay aire que alumbrar.
func _seguir(m: Dictionary) -> void:
	var mm := conos.multimesh
	var mb := bichos.multimesh
	# De día el cono no se ve; con lluvia fuerte los bichos se guardan.
	var cono: float = m.noche * .11
	var bicho: float = m.noche * (1. - smoothstep(.25, .7, m.lluvia)) * .9
	for f in _faroles:
		var l: Light3D = f[0]
		var e := 0.
		if is_instance_valid(l) and l.is_visible_in_tree():
			e = minf(l.light_energy, 3.)
		var c: Color = l.light_color if e > 0. else Color.BLACK
		if f[1] >= 0:
			var tinte := Color(c.r * e * cono, c.g * e * cono, c.b * e * cono)
			if not mm.get_instance_color(f[1]).is_equal_approx(tinte):
				mm.set_instance_color(f[1], tinte)
		var k: float = e * (.5 if f[4] else bicho)
		var mota := Color(c.r * k, c.g * k, c.b * k)
		if not mb.get_instance_color(f[2]).is_equal_approx(mota):
			for b in f[3]:
				mb.set_instance_color(f[2] + b, mota)


## Luz de recorte: detrás y arriba de lo que se mira, del color contrario al del lugar.
func _recortar(m: Dictionary) -> void:
	recorte.visible = _foco > .01
	if not recorte.visible:
		return
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null:
		return
	var lejos := .62
	if j.objetos.mano:
		lejos = cam.global_position.distance_to(j.objetos.mano.global_position) + .3
	recorte.global_position = cam.global_position + cam.global_basis * Vector3(-.26, .24, -lejos)
	recorte.light_color = m.color_recorte
	recorte.light_energy = _foco * .55


func _manto() -> ImageTexture:
	var r := FastNoiseLite.new()
	r.seed = 2006
	r.frequency = .035
	r.fractal_octaves = 3
	var img := r.get_seamless_image(128, 128)
	return ImageTexture.create_from_image(img)
