extends Node3D
## El aire de la capa de aspecto: lo que hay entre la cámara y las cosas.
##   - Velo: un cuadrilátero de pantalla completa que lee la profundidad. Oscurece los rincones y el
##     contacto de las cosas con el piso (oclusión contra la normal, con las muestras en espiral),
##     ensucia lo que tiene cerca (manchones, chorreaduras, la franja del zócalo y la de abajo del
##     cielorraso, por posición de mundo), tiende una bruma baja sobre el campo de noche y polvo dorado
##     con sol bajo, y baja el fondo cuando Nico mira de cerca lo que tiene en la mano. Una sola pasada
##     con alfa premultiplicado: no lee el color, así que la lluvia, los vidrios y los carteles se
##     dibujan como siempre.
##   - Conos: el aire iluminado debajo de cada farol de afuera, en una MultiMesh aditiva que sigue la
##     energía y el color de su luz. Con lluvia se cargan y se ve caer el agua adentro.
##   - Bichos: motas que giran alrededor de los faroles prendidos en las noches secas, y polvo lento bajo
##     los tubos del shop. Otra MultiMesh, animada en el sombreador.
##   - Recorte: lo que Nico tiene en la mano lleva encima una pasada aditiva (`material_overlay`) con una
##     luz principal de costado y un canto encendido del lado contrario. No es una luz: no alumbra el
##     brazo ni el mostrador y no le pide a ningún material una variante nueva.
##   - Contraluz: la persona que Nico tiene enfrente lleva la misma pasada de canto, del color contrario
##     al del lugar y de un solo lado: le roza el hombro, el pelo y el flanco. Tampoco es una luz (lo
##     fue: la primera vez que tocaba a alguien, cada material suyo compilaba una variante en pleno
##     juego) y no usa ninguna capa de dibujo. Solo donde hay una lámpara o sol que la explique, nunca
##     sobre la figura de la culpa ni sobre Julián en la persecución.
## Todo cuelga de este nodo. Qué se prende lo dice el perfil del equipo (aspecto.gd: `perfil`): sin
## velo no hay oclusión, mugre ni bruma; sin aire no hay conos ni bichos. El recorte y el contraluz
## quedan siempre, que no cuestan una pasada de pantalla.

const VELO := """shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D hondura : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D manto : filter_linear_mipmap, repeat_enable;
uniform vec2 vista_px = vec2(576.0, 324.0);
uniform float oclusion = 0.0;
uniform float radio = 0.5;
uniform int muestras = 16;
uniform float mugre = 0.0;
// Altura del piso y del cielorraso donde está la cámara, y cuánto de adentro tiene el lugar.
uniform vec3 cuarto = vec3(0.0, 1000.0, 0.0);
uniform float bruma = 0.0;
uniform vec3 color_bruma : source_color = vec3(0.1, 0.14, 0.17);
uniform float espesor = 0.5;
uniform vec2 deriva = vec2(0.0);
uniform vec4 claro = vec4(0.0, -8.0, 16.0, 44.0);
uniform float foco = 0.0;
uniform vec2 foco_desde = vec2(0.8, 1.7);
// Dónde está, en el espacio de la cámara, lo que se mira de cerca (w: cuánto pesa la caída radial).
uniform vec4 foco_en = vec4(0.0, 0.0, -0.6, 0.0);
uniform float ver = 0.0;
// Cuánto oscurece la oclusión media de las muestras (un rincón cerrado da alrededor de 0,3).
const float GANANCIA = 1.35;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
	// Solo en la vista del juego: el monitor de la caja y los calentadores comparten el mundo.
	if (abs(VIEWPORT_SIZE.x - vista_px.x) > 0.5 || abs(VIEWPORT_SIZE.y - vista_px.y) > 0.5) {
		POSITION = vec4(4.0, 4.0, 4.0, 1.0);
	}
}

// Posición en el espacio de la cámara: la profundidad hecha distancia y el rayo del píxel, sin
// multiplicar una matriz por muestra. k = (1/P00, 1/P11, P22, P32).
vec3 punto(vec2 uv, vec4 k) {
	float z = k.w / (textureLod(hondura, uv, 0.0).r * 2.0 - 1.0 + k.z);
	return vec3((uv * 2.0 - 1.0) * k.xy * z, -z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 k = vec4(1.0 / PROJECTION_MATRIX[0][0], 1.0 / PROJECTION_MATRIX[1][1], PROJECTION_MATRIX[2][2], PROJECTION_MATRIX[3][2]);
	vec3 p = punto(uv, k);
	float lejos = -p.z;
	float sombra = 0.0;
	if (oclusion > 0.0 && lejos < 30.0) {
		// La normal sale de la profundidad de los cuatro vecinos, tomando de cada eje el lado que menos
		// salta: en el canto de una cosa no se mezcla con lo que hay detrás.
		vec2 paso = 1.0 / VIEWPORT_SIZE;
		vec3 iz = punto(uv - vec2(paso.x, 0.0), k);
		vec3 de = punto(uv + vec2(paso.x, 0.0), k);
		vec3 ab = punto(uv - vec2(0.0, paso.y), k);
		vec3 ar = punto(uv + vec2(0.0, paso.y), k);
		vec3 dx = abs(iz.z - p.z) < abs(de.z - p.z) ? p - iz : de - p;
		vec3 dy = abs(ab.z - p.z) < abs(ar.z - p.z) ? p - ab : ar - p;
		vec3 n = normalize(cross(dx, dy));
		n = dot(n, p) > 0.0 ? -n : n;
		// Cada muestra se mide sola contra el plano del punto: lo que asoma por encima cierra (un rincón,
		// un zócalo, el pie de una cosa) y una pared lisa, vista con el ángulo que sea, da cero. Van en
		// espiral, cada una con su rumbo y su distancia, de un palmo (el contacto) a `radio * 2.7` (el
		// rincón del cuarto, el alero, lo que queda debajo de un mueble), y las de cerca pesan más. Con
		// pares opuestos en ocho rumbos fijos, una cosa fina dejaba su silueta repetida en cada rumbo y
		// un par se anulaba entero cuando una de sus puntas caía fuera del mostrador: manchas claras de
		// canto duro. Girar las muestras por píxel (en trama de 4x4 o en damero) se probó y a 576x324
		// deja la pared lisa tramada: la espiral es fija.
		float escala = abs(PROJECTION_MATRIX[1][1]) * 0.5 / lejos;
		float cierra = 0.0;
		float sabido = 0.0;
		float todo = 0.0;
		for (int i = 0; i < 16; i++) {
			if (i >= muestras) {
				break;
			}
			float t = (float(i) + 0.5) / float(muestras);
			float metros = radio * mix(0.45, 2.7, t);
			float r = min(metros * escala, mix(0.11, 0.2, t));
			float a = float(i) * 2.3999632;
			vec3 q = punto(uv + vec2(cos(a) * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, sin(a)) * r, k) - p;
			float l = dot(q, q);
			float tope = metros * metros;
			float cerca = 1.0 - smoothstep(tope * 0.7, tope * 2.4, l);
			float peso = mix(1.6, 0.55, t);
			// De lejos el radio no llega a dos píxeles y las muestras caerían sobre el mismo.
			float vale = smoothstep(1.5, 4.0, r * VIEWPORT_SIZE.y);
			cierra += max(dot(q, n) * inversesqrt(l + 0.000001) - 0.06, 0.0) * cerca * vale * peso;
			// Una muestra que cae lejos y detrás (el piso más allá del mostrador, el fondo) es aire
			// abierto y cuenta como tal. Una que cae lejos y delante (lo que se tiene en la mano, una
			// columna) tapa lo que había que medir: no se sabe, y no cuenta ni a favor ni en contra.
			sabido += peso * (q.z > 0.0 ? cerca : 1.0);
			todo += peso;
		}
		sombra = clamp(cierra / max(sabido, todo * 0.4) * GANANCIA * oclusion, 0.0, 0.34) * (1.0 - smoothstep(14.0, 30.0, lejos));
	}
	vec3 ojo = INV_VIEW_MATRIX[3].xyz;
	vec3 mundo = (INV_VIEW_MATRIX * vec4(p, 1.0)).xyz;
	float sucio = 0.0;
	if (mugre > 0.0 && lejos < 34.0) {
		// Mugre sin tocar los materiales: se muestrea el manto con la posición de mundo, así queda
		// pegada a las paredes y al piso aunque la cámara se mueva.
		vec2 donde = mundo.xz * 0.11 + mundo.y * vec2(0.37, 0.23);
		float mancha = smoothstep(0.35, 0.8, texture(manto, donde).r);
		float fina = smoothstep(0.4, 0.9, texture(manto, donde * 5.3 + 0.31).r) * (1.0 - smoothstep(7.0, 15.0, lejos));
		sucio = mancha * 0.05 + fina * 0.03;
		if (lejos < 13.0) {
			// Chorreaduras, solo en lo que está parado. La normal sale de la profundidad y de lejos
			// no es de fiar: por eso van solo cerca.
			vec3 n = normalize(cross(dFdx(p), dFdy(p)));
			float pared = 1.0 - smoothstep(0.3, 0.6, abs((INV_VIEW_MATRIX * vec4(n, 0.0)).y));
			float chorreo = smoothstep(0.58, 0.9, texture(manto, vec2((mundo.x + mundo.z) * 0.9, mundo.y * 0.045)).r);
			sucio += pared * chorreo * 0.05 * (1.0 - smoothstep(9.0, 13.0, lejos));
		}
		// El zócalo: lo que salpica el trapo y la lluvia contra la base de cualquier cosa parada. El
		// piso mismo queda afuera por su altura, sin preguntarle la normal. Afuera va apenas: el pasto
		// y los yuyos del borde del playón quedarían hechos bultos negros.
		float alto = mundo.y - cuarto.x;
		sucio += smoothstep(0.012, 0.05, alto) * exp(-max(alto, 0.0) / mix(0.1, 0.2, mancha)) * mix(0.13, 0.1, cuarto.z);
		// Bajo el cielorraso la luz de los tubos no llega: la pared se cierra hacia arriba.
		float arriba = smoothstep(cuarto.y - 0.75, cuarto.y - 0.06, mundo.y) * (1.0 - smoothstep(cuarto.y - 0.05, cuarto.y - 0.015, mundo.y));
		sucio += cuarto.z * arriba * 0.07;
		// Adentro de la estación Sergio limpia: la mugre va a un tercio. Lo que se tiene en la mano no se ensucia.
		sucio *= mugre * mix(1.0, 0.33, cuarto.z) * smoothstep(0.85, 1.25, lejos) * (1.0 - smoothstep(22.0, 34.0, lejos));
	}
	float velo = 0.0;
	if (bruma > 0.0) {
		// Niebla que se apoya en el suelo: la densidad cae con la altura y se integra a lo largo del
		// rayo. Queda en bancos bajos: de pie se mira por encima y se la ve juntarse contra el pie de
		// los postes, de los árboles y de las casas.
		float tramo = min(length(p), 120.0);
		vec3 rumbo = normalize(mundo - ojo);
		float y0 = max(ojo.y, 0.0) / espesor;
		float y1 = max(ojo.y + rumbo.y * tramo, 0.0) / espesor;
		float dy = y1 - y0;
		float medio = abs(dy) > 0.02 ? (exp(-y0) - exp(-y1)) / dy : exp(-y0);
		vec2 lugar = (ojo + rumbo * min(tramo, 60.0)).xz;
		// Dos tamaños de banco: lenguas de decenas de metros y jirones de unos pocos.
		float banco = smoothstep(0.3, 0.75, texture(manto, lugar * 0.009 + deriva).r);
		banco *= 0.55 + 0.9 * texture(manto, lugar * 0.041 - deriva * 2.3).r;
		// Bajo las luces de la estación el piso está tibio y no junta niebla: empieza en la banquina.
		float campo = smoothstep(claro.z, claro.w, length(lugar - claro.xy));
		velo = min(1.0 - exp(-bruma * campo * tramo * medio * (0.14 + 1.9 * banco)), 0.56);
	}
	// Mirando lo que se tiene en la mano, o en una charla: lo que queda detrás se apaga. Con un objeto
	// la baja es menor alrededor de él y mayor hacia los bordes del cuadro.
	float fondo = foco * smoothstep(foco_desde.x, foco_desde.y, lejos);
	if (foco_en.w > 0.0) {
		vec4 c = PROJECTION_MATRIX * vec4(foco_en.xyz, 1.0);
		vec2 d = (uv - (c.xy / c.w * 0.5 + 0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
		fondo *= mix(1.0, mix(0.5, 1.2, smoothstep(0.08, 0.72, length(d))), foco_en.w);
	}
	float pasa = (1.0 - sombra) * (1.0 - sucio) * (1.0 - velo) * (1.0 - fondo);
	ALBEDO = color_bruma * velo * (1.0 - fondo);
	ALPHA = 1.0 - pasa;
	if (ver > 0.5) {
		// Para revisar: solo lo que el velo le saca a la imagen, en gris.
		ALBEDO = vec3(pasa);
		ALPHA = 1.0;
	}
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
	float caida = pow(1.0 - baja, 1.6);
	// Solo se dibuja la cara de atrás: un borde de canto atraviesa poco aire.
	float espesor = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 2.6);
	float cerca = smoothstep(0.5, 3.0, length(VERTEX));
	float lejos = exp(-length(VERTEX) * 0.022);
	// El agua que cae cruza la luz: vetas que bajan rápido, sobre un vaho que apenas se mueve.
	float veta = texture(manto, vec2(mundo.x * 0.83 + mundo.z * 0.61, mundo.y * 0.07 + TIME * 0.9)).r;
	float vaho = texture(manto, mundo.xz * 0.09 + vec2(TIME * 0.011, mundo.y * 0.05)).r;
	float aire = carga * (0.7 + 0.6 * vaho) + lluvia * smoothstep(0.45, 0.85, veta) * 0.45;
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
	float lejos = max(-en_vista.z, 0.05);
	// Nunca menos de dos píxeles y medio de la vista: una mota de un píxel se lee como un píxel
	// muerto. Lo que crece de más lo paga en brillo.
	float px = lado * abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5 / lejos;
	float crece = max(2.5 / max(px, 0.001), 1.0);
	en_vista.xy += VERTEX.xy * lado * crece;
	POSITION = PROJECTION_MATRIX * en_vista;
	// Titila con el aleteo y se pierde al alejarse de la lámpara y de la cámara.
	brillo = (1.15 - 0.5 * length(orbita) / max(r, 0.001)) * (0.6 + 0.4 * sin(t * 23.0));
	brillo *= smoothstep(15.0, 7.0, lejos) * vuelo / crece;
}
void fragment() {
	float d = 1.0 - smoothstep(0.0, 0.5, length(UV - 0.5));
	ALBEDO = COLOR.rgb * brillo * d * d;
}"""

## Lo que lleva encima lo que Nico tiene en la mano: una luz principal de costado y un canto encendido
## del lado contrario, sumados sobre su material. `llave` es de dónde viene la luz, en el espacio de la cámara.
const BORDE := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 color_canto : source_color = vec3(1.0, 0.82, 0.63);
uniform vec3 color_llave : source_color = vec3(0.9, 1.0, 0.95);
uniform float fuerza = 0.0;
uniform vec3 llave = vec3(-0.55, 0.6, 0.55);
void fragment() {
	// La normal que mira a la cámara, esté como esté armada la malla (hay piezas torneadas al revés).
	vec3 v = normalize(VIEW);
	vec3 n = normalize(NORMAL);
	n = dot(n, v) < 0.0 ? -n : n;
	float rasante = 1.0 - dot(n, v);
	// El canto: lo que mira de costado, arriba y del lado contrario a la luz principal.
	vec3 atras = normalize(vec3(-llave.x, 0.45, -0.3));
	float canto = pow(rasante, 2.2) * smoothstep(-0.2, 0.6, dot(n, atras));
	float lleno = pow(max(dot(n, normalize(llave)), 0.0), 1.5);
	ALBEDO = (color_canto * canto * 0.62 + color_llave * lleno * 0.14) * fuerza;
}"""

## Faroles de afuera con cono: más altos que esto.
const ALTO_FAROL := 1.9
## Cada cuánto se copian la energía y el color de las luces a los conos, y se mide el cuarto.
const SEGUIR := .2
const BICHOS_POR_FAROL := 9
## Capa de dibujo del velo, los conos y las motas, y solo de ellos (la 9 es de la culpa, la 11 del espejo
## de los charcos y de la 13 a la 20 son de las caras y de los cuartos). Las cámaras la traen de fábrica;
## la del espejo, que solo dibuja su capa, no: el velo no se cuela en el reflejo aunque la vista baje a su
## misma medida. Ninguna luz la alumbra (_sin_capas_propias): en Compatibility un material, aunque no
## reciba luz, compila una variante por cada combinación de tipos de luz que tocan su malla, y el velo,
## que no se recorta nunca, las tocaba todas. Cada combinación nueva (la tarde con los tubos prendidos,
## el corte, la tele) era un cuadro de 50 a 100 ms en pleno juego.
const CAPA_VELO := 10
## Capas de las muestras del recorte durante una carga: la que toca una lámpara, la que toca un foco y la
## que tocan los dos (la que no toca ninguna va en CAPA_VELO). El recorte y el contraluz van encima de
## mallas del mundo, que sí reciben luz: sus cuatro variantes se compilan detrás de la carga.
const CAPAS_MUESTRA := [6, 7, 8]
## Hasta qué distancia de la cámara una persona recibe contraluz, y desde dónde empieza a perderlo.
const CONTRALUZ := Vector2(3.5, 6.)
## Las piezas de una persona más chicas que esto (en metros, la diagonal) no llevan contraluz.
const PIEZA_MENUDA := .09
## De dónde viene el contraluz, en el espacio de la cámara: el canto queda del lado contrario y arriba.
const LLAVE_GENTE := Vector3(.8, .3, .5)
## Cuánto baja el fondo al mirar de cerca lo que se tiene en la mano, y detrás de quien habla.
const FONDO := .11
const FONDO_CHARLA := .12
## Lo que queda del recorte donde no hay una lámpara ni sol que lo explique (el apagón, el monte).
const RECORTE_A_OSCURAS := .3
const POLVO_POR_TUBO := 7
## El alumbrado de la calle es de sodio: los conos de las luces cálidas tiran a este color.
const SODIO := Color(1., .6, .22)
## Cuánto del recorte queda con algo en la mano sin mirarlo de cerca.
const RECORTE_EN_MANO := .34
## De dónde viene la luz principal del recorte si no hay una lámpara cerca (espacio de la cámara).
const LLAVE := Vector3(-.55, .6, .55)

var j
var velo := MeshInstance3D.new()
var mat_velo := ShaderMaterial.new()
var conos := MultiMeshInstance3D.new()
var mat_cono := ShaderMaterial.new()
var bichos := MultiMeshInstance3D.new()
var mat_bicho := ShaderMaterial.new()
var mat_borde := ShaderMaterial.new()
## El canto de la persona de enfrente: el mismo sombreador del recorte, con sus propios valores.
var mat_contra := ShaderMaterial.new()
## Cada fuente de aire iluminado: su nodo, su luz, su cono y sus motas.
var _faroles: Array[Dictionary] = []
## Las lámparas fijas del mundo: la más cercana a la cámara da el rumbo de la luz principal del recorte.
var _lamparas: Array[Light3D] = []
var _t := 0.
var _deriva := Vector2.ZERO
var _foco := 0.
## Dónde está en la pantalla (0 a 1) lo que se mira de cerca: ahí centra el revelado su desenfoque.
var foco_uv := Vector2(.5, .5)
var _recorte := 0.
var _marcado: Node3D
var _t_vestir := 0.
var _llave_mundo := Vector3.ZERO
var _color_llave := Color(.92, 1., .96)
var _charla := 0.
var _persona: Node3D
var _fuerza_persona := 0.
var _t_marca := 0.
## La persona que lleva puesta la pasada de contraluz.
var _vestida: Node3D
## Lo último que encontró _buscar_persona: quién, con cuánto peso, y si la vestida dejó de ser del mundo.
var _t_gente := 0.
var _mejor: Node3D
var _peso_mejor := 0.
var _ajena := false
## Cuánta luz de lugar hay donde está la cámara (una lámpara cerca o el sol), de 0 a 1.
var _luz_lugar := 1.
var _hay_luz := true
## Lo que el perfil del equipo deja prendido de los conos y las motas.
var con_aire := true
var _piso := 0.
var _techo := 1000.
var _techo_visto := 1000.
var activo := true
## Mientras dura una carga, los conos, las motas y una muestra del recorte se dibujan siempre delante de
## la cámara que esté puesta: el precalentado del turno y el recorrido de Empezar compilan así sus
## variantes con las luces de verdad (de día, de noche, con relámpago) y no en pleno juego.
var _cargando := false
var _muestras := Node3D.new()
## Dónde entra la cámara para que valga la pena dibujar las motas (se pierden a 15 m).
var _cerca_motas := AABB()
## Los conos y las motas que no suman nada no se dibujan.
var ocultar := true
## Fuerzas de la calidad vigente (0 las apaga).
var fuerza_oclusion := 1.
var fuerza_mugre := 1.
var fuerza_bruma := 1.
var fuerza_contraluz := 1.


func montar(juego) -> void:
	j = juego
	name = "Aire"
	var manto := _manto()
	_armar_velo(manto)
	_armar_faroles(manto)
	mat_borde.shader = sombreador(BORDE)
	mat_contra.shader = sombreador(BORDE)
	mat_contra.set_shader_parameter("llave", LLAVE_GENTE.normalized())
	mat_contra.set_shader_parameter("color_llave", Color.BLACK)
	for l in j.mundo.find_children("*", "OmniLight3D", true, false):
		_lamparas.append(l)
	_armar_muestras()
	j.g.precalentar(mat_borde)
	# Las luces que ya están y las que vengan (linternas, el rayo, el foco de una visita).
	for l in j.get_tree().root.find_children("*", "Light3D", true, false):
		_sin_capas_propias(l)
	j.get_tree().node_added.connect(_sin_capas_propias)


## Las capas propias de la capa de aspecto, como bits.
static func capas_propias() -> int:
	var bits := 1 << (CAPA_VELO - 1)
	for capa in CAPAS_MUESTRA:
		bits |= 1 << (capa - 1)
	return bits


## Ninguna luz del mundo alumbra las capas propias: lo que hay en ellas se dibuja siempre con la misma
## variante de su sombreador, la que se compila durante la carga.
func _sin_capas_propias(n: Node) -> void:
	if n is Light3D and not n.has_meta(&"aspecto"):
		n.light_cull_mask &= ~capas_propias()


## Cuatro muestras del recorte, del tamaño de una mota, y dos luces sin energía que solo las tocan a
## ellas: una muestra sin luz, una con lámpara, una con foco y una con las dos. Se dibujan pegadas a la
## cámara mientras dura una carga (_calentar) y dejan compiladas las variantes que después piden el
## objeto en la mano y la persona de enfrente, estén bajo la luz que estén.
func _armar_muestras() -> void:
	_muestras.name = "MuestrasRecorte"
	_muestras.visible = false
	add_child(_muestras)
	var cuadrado := QuadMesh.new()
	var capas: Array = [CAPA_VELO] + CAPAS_MUESTRA
	for i in capas.size():
		var m := MeshInstance3D.new()
		m.mesh = cuadrado
		m.material_override = mat_borde
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers = 1 << (capas[i] - 1)
		m.position = Vector3((i - 1.5) * .001, 0, 0)
		m.scale = Vector3.ONE * .0004
		_muestras.add_child(m)
	var lampara := OmniLight3D.new()
	lampara.omni_range = .05
	lampara.light_cull_mask = (1 << (CAPAS_MUESTRA[0] - 1)) | (1 << (CAPAS_MUESTRA[2] - 1))
	var foco := SpotLight3D.new()
	foco.spot_range = .05
	foco.position = Vector3(0, 0, .02)
	foco.light_cull_mask = (1 << (CAPAS_MUESTRA[1] - 1)) | (1 << (CAPAS_MUESTRA[2] - 1))
	for l: Light3D in [lampara, foco]:
		l.light_energy = 0.
		l.shadow_enabled = false
		l.set_meta(&"aspecto", true)
		l.set_meta("sombra", false)
		_muestras.add_child(l)


## El turno se rearma al empezar una partida: los sombreadores se guardan para no compilarlos otra vez.
static var _sombreadores := {}


static func sombreador(codigo: String) -> Shader:
	if not _sombreadores.has(codigo):
		var nuevo := Shader.new()
		nuevo.code = codigo
		_sombreadores[codigo] = nuevo
	return _sombreadores[codigo]


func _armar_velo(manto: Texture2D) -> void:
	mat_velo.shader = sombreador(VELO)
	mat_velo.render_priority = 127
	mat_velo.set_shader_parameter("manto", manto)
	velo.name = "Velo"
	velo.mesh = QuadMesh.new()
	velo.material_override = mat_velo
	velo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	velo.extra_cull_margin = 16384.
	velo.ignore_occlusion_culling = true
	velo.layers = 1 << (CAPA_VELO - 1)
	# Dibujándose desde la carga, compila ahí su única variante: no hace falta anotarlo con precalentar.
	add_child(velo)


## Un cono por cada luz fija de afuera (y por cada plafón de la marquesina, que toma la luz de los dos
## focos que la alumbran) y motas alrededor. Los tubos del shop llevan polvo.
func _armar_faroles(manto: Texture2D) -> void:
	# Cada fuente: [nodo que se apaga, luz que da color y energía, boca, alto, ancho, eje, fuerza].
	var afuera: Array = []
	var focos: Array = j.playa.luces_marquesina.filter(func(n): return n is OmniLight3D)
	for n in j.playa.luces_marquesina:
		if n is MeshInstance3D and not focos.is_empty():
			var boca: Vector3 = n.global_position
			var foco: OmniLight3D = focos[0]
			for f in focos:
				if f.global_position.distance_to(boca) < foco.global_position.distance_to(boca):
					foco = f
			afuera.append([n, foco, boca, boca.y, boca.y * .6, Vector3.DOWN, .9])
	for raiz in [j.playa, j.afueras]:
		if raiz == null:
			continue
		for n in raiz.get_children():
			if not (n is OmniLight3D or n is SpotLight3D) or n.shadow_enabled or n in focos:
				continue
			var p: Vector3 = n.global_position
			if p.y < ALTO_FAROL or j.interior(p):
				continue
			var alto := p.y + .02
			var ancho := alto * .6
			var eje := Vector3.DOWN
			if n is SpotLight3D:
				# El cono sigue al haz: su eje es hacia donde apunta el foco.
				eje = -n.global_basis.z
				alto = minf(n.spot_range, alto / maxf(-eje.y, .25))
				ancho = alto * tan(deg_to_rad(minf(n.spot_angle, 50.))) * .8
			afuera.append([n, n, p, alto, ancho, eje, 1. if p.y > 3.5 else .7])
	var adentro: Array = []
	for par in j.edificio.tubos_shop:
		adentro.append(par.foco)
	var azar := RandomNumberGenerator.new()
	azar.seed = 61106
	var cono := CylinderMesh.new()
	cono.top_radius = .09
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
	mat_cono.shader = sombreador(CONO)
	mat_cono.set_shader_parameter("manto", manto)
	var mb := MultiMesh.new()
	mb.transform_format = MultiMesh.TRANSFORM_3D
	mb.use_colors = true
	mb.use_custom_data = true
	mb.mesh = QuadMesh.new()
	mb.instance_count = afuera.size() * BICHOS_POR_FAROL + adentro.size() * POLVO_POR_TUBO
	mat_bicho.shader = sombreador(BICHO)
	# Las cajas que encierran todo lo que se dibuja: fuera del cuadro, la MultiMesh entera se saltea.
	var caja_conos := AABB()
	var caja_bichos := AABB()
	var k := 0
	for i in afuera.size():
		var f: Array = afuera[i]
		var p: Vector3 = f[2]
		var base := Basis.IDENTITY if f[5].is_equal_approx(Vector3.DOWN) else Basis(Quaternion(Vector3.DOWN, f[5]))
		var t := Transform3D(base * Basis.from_scale(Vector3(f[4], f[3], f[4])), p + base * Vector3.DOWN * f[3] * .5)
		mm.set_instance_transform(i, t)
		mm.set_instance_color(i, Color.BLACK)
		var c: AABB = t * AABB(Vector3(-1, -.5, -1), Vector3(2, 1, 2))
		caja_conos = c if i == 0 else caja_conos.merge(c)
		_faroles.append({"nodo": f[0], "luz": f[1], "cono": i, "mota": k, "motas": BICHOS_POR_FAROL, "fuerza": f[6]})
		for b in BICHOS_POR_FAROL:
			mb.set_instance_transform(k, Transform3D(Basis.IDENTITY, p + Vector3.DOWN * .2))
			# Fase, radio de la vuelta, rapidez y tamaño.
			mb.set_instance_custom_data(
				k,
				Color(azar.randf(), azar.randf_range(.18, .7), azar.randf_range(1.1, 2.6), azar.randf_range(.02, .034))
			)
			mb.set_instance_color(k, Color.BLACK)
			k += 1
		caja_bichos = _con_mota(caja_bichos, p + Vector3.DOWN * .2, i == 0)
	for l in adentro:
		_faroles.append({"nodo": l, "luz": l, "cono": -1, "mota": k, "motas": POLVO_POR_TUBO, "fuerza": 0.})
		for b in POLVO_POR_TUBO:
			var p: Vector3 = l.global_position + Vector3(azar.randf_range(-.5, .5), -.4, azar.randf_range(-.3, .3))
			mb.set_instance_transform(k, Transform3D(Basis.IDENTITY, p))
			mb.set_instance_custom_data(
				k,
				Color(
					azar.randf(), azar.randf_range(.35, .8), azar.randf_range(.035, .09), azar.randf_range(.012, .018)
				)
			)
			mb.set_instance_color(k, Color.BLACK)
			caja_bichos = _con_mota(caja_bichos, p, k == 0)
			k += 1
	conos.name = "Conos"
	conos.multimesh = mm
	conos.material_override = mat_cono
	conos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	conos.custom_aabb = caja_conos
	conos.layers = 1 << (CAPA_VELO - 1)
	add_child(conos)
	bichos.name = "Bichos"
	bichos.multimesh = mb
	bichos.material_override = mat_bicho
	bichos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bichos.custom_aabb = caja_bichos
	bichos.layers = 1 << (CAPA_VELO - 1)
	_cerca_motas = caja_bichos.grow(16.)
	add_child(bichos)


## Suma a `caja` el lugar de una mota con el radio de su vuelta.
func _con_mota(caja: AABB, p: Vector3, primera: bool) -> AABB:
	var c := AABB(p - Vector3.ONE * .9, Vector3.ONE * 1.8)
	return c if primera else caja.merge(c)


## Lo que el perfil del equipo deja prendido: `puntos` son las muestras de la oclusión (0 saca el velo
## entero: oclusión, mugre y bruma) y `aire`, los conos y las motas. El recorte y el contraluz quedan siempre.
func calidad(puntos: int, aire: bool) -> void:
	activo = puntos > 0
	con_aire = aire
	velo.visible = activo
	mat_velo.set_shader_parameter("muestras", clampi(puntos, 1, 16))
	if not con_aire:
		conos.visible = false
		bichos.visible = false
	_t = 0.


## `m`: el momento que calcula aspecto.gd (noche, lluvia, adentro, lo que hay en la mano y los colores).
func paso(dt: float, m: Dictionary) -> void:
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null:
		return
	_calentar(cam)
	_foco = move_toward(_foco, 1. if m.mirando else 0., dt * 3.5)
	_charla = move_toward(_charla, 1. if m.charla else 0., dt * 1.6)
	_recortar(dt, m, cam)
	_contraluz(dt, m, cam)
	_t -= dt
	if _t <= 0.:
		_t = SEGUIR
		_medir_cuarto(m, cam)
		if con_aire:
			_seguir(m, cam)
	_luz_lugar = move_toward(_luz_lugar, 1. if _hay_luz else 0., dt * 2.)
	if not activo:
		return
	mat_velo.set_shader_parameter("vista_px", Vector2(j.vista.size))
	mat_velo.set_shader_parameter("oclusion", fuerza_oclusion)
	mat_velo.set_shader_parameter("mugre", fuerza_mugre)
	mat_velo.set_shader_parameter("cuarto", Vector3(_piso, _techo, m.adentro))
	# La bruma es de la noche, de afuera, y se carga con la humedad. Con sol bajo y calle seca es polvo:
	# cuelga más alto y está en todos lados, no solo fuera de las luces de la estación.
	var afuera: float = 1. - m.adentro
	var niebla: float = m.noche * lerpf(.06, .11, m.humedad)
	var polvo: float = m.tarde * (1. - m.noche) * (1. - m.humedad) * .034
	var seco: float = polvo / maxf(niebla + polvo, .0001)
	# Con la niebla del día ya espesa (el jueves, el apagón), los bancos de la capa se retiran.
	mat_velo.set_shader_parameter("bruma", afuera * (niebla * m.bruma + polvo) * fuerza_bruma)
	mat_velo.set_shader_parameter("color_bruma", m.color_bruma)
	mat_velo.set_shader_parameter("espesor", lerpf(.7, 2.6, seco))
	mat_velo.set_shader_parameter("claro", Vector4(0., -8., lerpf(13., -2., seco), lerpf(34., -1., seco)))
	_deriva += Vector2(j.clima.viento.x, j.clima.viento.z) * dt * .0006
	mat_velo.set_shader_parameter("deriva", _deriva)
	mat_cono.set_shader_parameter("carga", lerpf(.34, 1., m.humedad))
	mat_cono.set_shader_parameter("lluvia", m.lluvia)
	# El fondo baja detrás de lo que se mira en la mano y apenas, mientras dura la charla, detrás de
	# quien habla. Que alguien pase cerca no le cambia el brillo al mundo.
	if _foco > .01:
		var en: Vector3 = cam.global_transform.affine_inverse() * _donde_mano(cam)
		mat_velo.set_shader_parameter("foco", _foco * FONDO)
		mat_velo.set_shader_parameter("foco_desde", Vector2(.8, 1.7))
		mat_velo.set_shader_parameter("foco_en", Vector4(en.x, en.y, minf(en.z, -.2), 1.))
	else:
		var lejos := 2.
		var charla = j.get("conversacion")
		if charla and charla.actor != "" and j.gente.has_method("posicion"):
			lejos = cam.global_position.distance_to(j.gente.posicion(charla.actor) + Vector3.UP * 1.35)
		mat_velo.set_shader_parameter("foco", _charla * FONDO_CHARLA * m.noche)
		mat_velo.set_shader_parameter("foco_desde", Vector2(lejos + .7, lejos + 3.5))
		mat_velo.set_shader_parameter("foco_en", Vector4(0., 0., -1., 0.))


## Durante la carga: la muestra del recorte va pegada a la cámara y los conos y las motas no se recortan.
func _calentar(cam: Camera3D) -> void:
	var cargando: bool = j.get("carga") != null
	if cargando:
		_muestras.global_position = cam.global_position - cam.global_basis.z * maxf(cam.near * 4., .2)
	if cargando == _cargando:
		return
	_cargando = cargando
	_muestras.visible = cargando
	var margen := 16384. if cargando and con_aire else 0.
	conos.extra_cull_margin = margen
	bichos.extra_cull_margin = margen
	if con_aire:
		_t = 0.


## Los conos y las motas copian a su luz: apagada, de día o cortada, no hay aire que alumbrar.
func _seguir(m: Dictionary, cam: Camera3D) -> void:
	var mm := conos.multimesh
	var mb := bichos.multimesh
	# De día el cono no se ve; con lluvia fuerte los bichos se guardan.
	var cono: float = m.noche * .15
	var bicho: float = m.noche * (1. - smoothstep(.25, .7, m.lluvia)) * .42
	var polvo: float = lerpf(.1, .2, m.noche)
	var hay_cono := false
	var hay_mota := false
	for f in _faroles:
		var l: Light3D = f.luz
		var e := 0.
		if (
			is_instance_valid(l)
			and is_instance_valid(f.nodo)
			and f.nodo.is_visible_in_tree()
			and l.is_visible_in_tree()
		):
			e = minf(l.light_energy, 3.)
		var c: Color = l.light_color if e > 0. else Color.BLACK
		if f.cono >= 0:
			# El sodio de la calle se despega del tubo frío de la marquesina.
			var calida: Color = c.lerp(SODIO, .6) if c.r > c.b * 1.15 else c
			var k: float = e * cono * f.fuerza
			var tinte := Color(calida.r * k, calida.g * k, calida.b * k)
			hay_cono = hay_cono or k > .002
			if not mm.get_instance_color(f.cono).is_equal_approx(tinte):
				mm.set_instance_color(f.cono, tinte)
		var b: float = e * (bicho if f.cono >= 0 else polvo)
		var mota := Color(c.r * b, c.g * b, c.b * b)
		hay_mota = hay_mota or b > .002
		if not mb.get_instance_color(f.mota).is_equal_approx(mota):
			for i in f.motas:
				mb.set_instance_color(f.mota + i, mota)
	# Sin nada que sumar no se dibujan: son dos llamadas menos de día y con las luces cortadas.
	# Las motas, además, solo con la cámara a menos de 16 m de alguna: más lejos ya se perdieron.
	conos.visible = hay_cono or not ocultar or _cargando
	bichos.visible = (hay_mota and _cerca_motas.has_point(cam.global_position)) or not ocultar or _cargando


## El piso y el cielorraso donde está parado Nico (para el zócalo y la franja de arriba) y la lámpara
## más cercana (de ahí viene la luz principal del recorte).
func _medir_cuarto(m: Dictionary, cam: Camera3D) -> void:
	var ojo := cam.global_position
	var espacio := cam.get_world_3d().direct_space_state
	if espacio:
		var abajo := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ojo, ojo + Vector3.DOWN * 4., 1))
		_piso = abajo.position.y if abajo else ojo.y - 1.65
		var arriba := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ojo, ojo + Vector3.UP * 7., 1))
		var alto: float = arriba.position.y if arriba else 1000.
		# Dos medidas iguales seguidas: el dintel de una puerta, al pasar, no cuenta.
		if absf(alto - _techo_visto) < .05:
			_techo = alto
		_techo_visto = alto
	var mejor: Light3D = null
	var cerca := 9.
	for l in _lamparas:
		if not is_instance_valid(l) or l.light_energy < .3 or not l.is_visible_in_tree():
			continue
		var d := l.global_position.distance_to(ojo)
		if d < cerca and d < l.omni_range:
			cerca = d
			mejor = l
	_hay_luz = mejor != null or m.sol != Vector3.ZERO
	if mejor:
		_llave_mundo = (mejor.global_position - (ojo - cam.global_basis.z * .6)).normalized()
		_color_llave = mejor.light_color.lerp(Color.WHITE, .35)
	elif m.sol != Vector3.ZERO:
		_llave_mundo = m.sol
		_color_llave = Color(1., .93, .8)
	else:
		_llave_mundo = Vector3.ZERO
		_color_llave = Color(.8, .9, 1.)


## Dónde se dibuja lo que Nico tiene en la mano.
func _donde_mano(cam: Camera3D) -> Vector3:
	if not is_instance_valid(_marcado):
		return cam.global_position - cam.global_basis.z * .6
	var vista = _marcado.get_meta(&"vista_mano", null)
	return vista.global_position if vista is Node3D and is_instance_valid(vista) else _marcado.global_position


## Recorte: lo que está en la mano lleva la pasada de borde, entera al mirarlo de cerca y a un tercio
## mientras se lo lleva. Se pone al agarrar y se saca al soltar.
func _recortar(dt: float, m: Dictionary, cam: Camera3D) -> void:
	var mano: Node3D = m.mano
	if mano != _marcado:
		_desvestir()
		_marcado = mano
		_recorte = 0.
		_t_vestir = 0.
	if _marcado == null:
		return
	_recorte = move_toward(_recorte, 1. if m.mirando else RECORTE_EN_MANO, dt * 3.)
	# Un objeto puede armar piezas después de agarrado (la yerba, el agua): se vuelve a vestir.
	_t_vestir -= dt
	if _t_vestir <= 0.:
		_t_vestir = .5
		for n in _marcado.find_children("*", "MeshInstance3D", true, false):
			if n.material_overlay == null and not _traslucida(n):
				n.material_overlay = mat_borde
	var llave: Vector3 = LLAVE
	if _llave_mundo != Vector3.ZERO:
		llave = cam.global_basis.inverse() * _llave_mundo
		# Una lámpara justo encima o de frente aplana: se la corre a un costado.
		if absf(llave.x) < .4:
			llave.x = -.4 if llave.x <= 0. else .4
		llave.z = maxf(llave.z, .15)
	mat_borde.set_shader_parameter("llave", llave.normalized())
	# A oscuras el canto no tiene de dónde salir: queda apenas, para que la mano no se pierda.
	mat_borde.set_shader_parameter("fuerza", _recorte * lerpf(RECORTE_A_OSCURAS, 1., _luz_lugar))
	mat_borde.set_shader_parameter("color_canto", m.color_recorte)
	mat_borde.set_shader_parameter("color_llave", _color_llave)
	var en := cam.unproject_position(_donde_mano(cam)) / Vector2(j.vista.size)
	foco_uv = en.clamp(Vector2(.15, .15), Vector2(.85, .85))


func _desvestir() -> void:
	if is_instance_valid(_marcado):
		for n in _marcado.find_children("*", "MeshInstance3D", true, false):
			if n.material_overlay == mat_borde:
				n.material_overlay = null
	_marcado = null


func _traslucida(n: MeshInstance3D) -> bool:
	if n.mesh == null or n.mesh.get_surface_count() == 0:
		return true
	var mat := n.get_active_material(0)
	return mat is BaseMaterial3D and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED


## Contraluz: busca a quien Nico tiene enfrente y cerca y le pone la pasada de canto, de un solo lado.
func _contraluz(dt: float, m: Dictionary, cam: Camera3D) -> void:
	# A quién tiene enfrente se mira cada SEGUIR, no en cada cuadro.
	_t_gente -= dt
	if _t_gente <= 0.:
		_t_gente = SEGUIR
		_buscar_persona(cam)
	var mejor: Node3D = _mejor if is_instance_valid(_mejor) else null
	var peso := _peso_mejor if mejor else 0.
	if mejor != _persona and _fuerza_persona > .01 and mejor != null:
		# Cambió de persona: primero se apaga, después aparece en la otra.
		peso = 0.
	elif mejor != null:
		_persona = mejor
	_fuerza_persona = move_toward(_fuerza_persona, peso, dt * 2.5)
	if _fuerza_persona <= .01 or not is_instance_valid(_persona) or _ajena:
		_desvestir_persona()
		if _fuerza_persona <= .01:
			_persona = mejor
		else:
			_fuerza_persona = 0.
		return
	# Una persona arma y cambia piezas (lo que lleva en la mano, la variante mojada): se vuelve a vestir.
	_t_marca -= dt
	if _vestida != _persona or _t_marca <= 0.:
		if _vestida != _persona:
			_desvestir_persona()
		_vestida = _persona
		_t_marca = .5
		for n in _persona.find_children("*", "MeshInstance3D", true, false):
			if n.material_overlay == null and not _traslucida(n) and not _menuda(n):
				n.material_overlay = mat_contra
	mat_contra.set_shader_parameter("color_canto", m.color_recorte)
	var canto: float = _fuerza_persona * _luz_lugar * lerpf(.5, .9, m.noche) * fuerza_contraluz
	mat_contra.set_shader_parameter("fuerza", canto)


## La persona que Nico tiene enfrente y cerca, y cuánto contraluz le toca por la distancia. Sin una luz de
## lugar que lo explique no hay contraluz (el apagón, el monte de noche), y en la persecución Julián es
## una silueta detrás de su linterna.
func _buscar_persona(cam: Camera3D) -> void:
	_mejor = null
	_peso_mejor = 0.
	# La que lo lleva puesto dejó de ser del mundo (pasó a ser la figura de la culpa): se le saca.
	_ajena = is_instance_valid(_persona) and not _del_mundo(_persona)
	var sigilo = j.get("persecucion")
	if j.gente == null or not _hay_luz or (sigilo and sigilo.get("activa")):
		return
	var ojo := cam.global_position
	var frente := -cam.global_basis.z
	for n in j.gente.get_children():
		if not (n is Node3D and n.visible):
			continue
		var hacia: Vector3 = n.global_position + Vector3.UP * 1.3 - ojo
		var lejos := hacia.length()
		if lejos > CONTRALUZ.y or lejos < .4 or frente.dot(hacia / lejos) < .55:
			continue
		var p := 1. - smoothstep(CONTRALUZ.x, CONTRALUZ.y, lejos)
		if p > _peso_mejor and n.is_visible_in_tree() and _del_mundo(n):
			_peso_mejor = p
			_mejor = n


func _desvestir_persona() -> void:
	if is_instance_valid(_vestida):
		for n in _vestida.find_children("*", "MeshInstance3D", true, false):
			if n.material_overlay == mat_contra:
				n.material_overlay = null
	_vestida = null


## Las piezas chicas de una persona (los ojos, las pupilas, un botón) no llevan canto: un punto de luz
## en cada ojo se lee como una mirada que brilla.
func _menuda(n: MeshInstance3D) -> bool:
	return (n.global_basis * n.mesh.get_aabb().size).length() < PIEZA_MENUDA


## Verdadero si a esta persona la dibuja cualquier cámara. La figura de la culpa vive en una capa que
## solo tienen las cámaras de Nico (culpa.gd): la capa de aspecto no la toca.
func _del_mundo(persona: Node3D) -> bool:
	for n in persona.find_children("*", "GeometryInstance3D", true, false):
		return n.layers & 1 != 0
	return false


func _manto() -> ImageTexture:
	var r := FastNoiseLite.new()
	r.seed = 2006
	r.frequency = .035
	r.fractal_octaves = 3
	var img := r.get_seamless_image(128, 128)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
