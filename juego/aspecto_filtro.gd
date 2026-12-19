extends ColorRect
const Aire = preload("res://aspecto_aire.gd")
## El revelado de la capa de aspecto: la última pasada, a la resolución de la ventana y por debajo del HUD.
## Cuelga de `pantalla` (el TextureRect que agranda la vista 3D) y la tapa entera: vuelve a leer la vista
## con el agrandado, el grano y la curva del look elegido. El brillo y las líneas de TV de Ajustes siguen
## valiendo: se copian del material que Ajustes le pone a `pantalla`. La interfaz no pasa por acá.
##
## Un solo sombreador con cuatro caminos (`modo`), para que cambiar de look no compile nada:
##   0 Sobrio  — la vista agrandada con el canto de cada píxel firme (sin los anchos desparejos del
##               agrandado sin filtrar), grano fino que respira y viñeta leve.
##   1 Cinta   — cámara de mano digital de 2006 (cinta MiniDV): un color cada cuatro píxeles, realce de
##               bordes, blancos recortados, la estela vertical del sensor bajo los tubos, ruido de
##               ganancia en lo oscuro y el peine del entrelazado cuando la cámara gira.
##   2 Consola — píxel entero, tramado de 4x4 con la matriz de la consola de 32 bits y cinco bits por canal.
##   3 Corto   — Sobrio en la calidad Baja: una sola lectura, la curva, el pie de negros y la viñeta.
## Común a los cuatro: la curva de la noche, la separación de las fuentes (el tubo verdoso del shop, el
## azul de afuera y el sodio se alejan entre sí) y, mirando algo de cerca, el desenfoque del fondo
## alrededor de lo que se tiene en la mano. Una sola textura con un solo muestreador (lineal): en
## Compatibility el filtro es de la textura, y dos muestreadores sobre la misma leen igual.

const REVELADO := """shader_type canvas_item;
uniform sampler2D imagen : filter_linear, repeat_disable;
uniform vec2 interna = vec2(576.0, 324.0);
uniform int modo = 0;
uniform float exponente = 1.0;
uniform float trama = 0.0;
uniform float noche = 1.0;
uniform float tarde = 0.0;
uniform float grano = 0.03;
uniform float vineta = 0.2;
// Mirar de cerca: cuánto (0 a 1) y dónde está en la pantalla lo que se mira.
uniform float foco = 0.0;
uniform vec2 foco_en = vec2(0.5);
// Cuánto gira la cámara, en píxeles de la vista por campo (el peine de la cinta).
uniform float giro = 0.0;
// Intensidades del look, ya multiplicadas por la barra de Ajustes (aspecto.gd: LOOKS e INTENSIDAD).
uniform float fuerza = 1.0;
uniform float contraste = 0.0;
uniform float sangrado = 1.0;
uniform float tramado = 1.5;
// El revelado de película de Sobrio: contraste en S, sombras limpias y profundas, menos color y dos tintas.
uniform float revelado = 0.0;
// La cámara retro en un equipo lento: renglones, negros lechosos y dominante, con una sola lectura.
uniform float cinta_corta = 0.0;

// La matriz de tramado de la consola de 32 bits, en unidades de un canal de ocho bits.
const float MATRIZ[16] = float[16](-4.0, 0.0, -3.0, 1.0, 2.0, -2.0, 3.0, -1.0, -3.0, 1.0, -4.0, 0.0, 3.0, -1.0, 2.0, -2.0);
// Dos anillos para el desenfoque: ocho muestras afuera y cuatro a media distancia.
const vec2 ANILLO[12] = vec2[12](
	vec2(1.0, 0.0), vec2(0.707, 0.707), vec2(0.0, 1.0), vec2(-0.707, 0.707), vec2(-1.0, 0.0), vec2(-0.707, -0.707),
	vec2(0.0, -1.0), vec2(0.707, -0.707), vec2(0.46, 0.19), vec2(-0.19, 0.46), vec2(-0.46, -0.19), vec2(0.19, -0.46));

float azar(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float luz(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

// La noche pide contraste: lo que no alumbra ninguna luz baja, y el charco de luz queda donde estaba.
vec3 curva(vec3 c) {
	float y = luz(c);
	return c * mix(1.0, mix(0.95, 1.0, smoothstep(0.0, 0.4, y)), contraste);
}

// Cada fuente con su color. De noche todo tiende al mismo verde petróleo: acá el tubo del shop (más
// verde que azul) se va al amarillo enfermo, el aire de afuera (más azul que verde) al azul, y lo
// cálido que no es rojo puro se arrima al naranja del sodio. Solo donde el píxel ya tiene color, y
// sin cambiarle la luz.
vec3 fuentes(vec3 c) {
	float k = noche * fuerza;
	float y = luz(c);
	float viva = smoothstep(0.03, 0.3, abs(c.r - c.b) + abs(c.r - c.g) * 0.5);
	c = mix(vec3(y), c, 1.0 + 0.3 * k * viva);
	// Solo lo frío (el rojo por debajo de los otros dos): un mostrador crema no se pone amarillo.
	float verde = (c.g - c.b) * 0.7 * k * smoothstep(0.0, 0.06, min(c.g, c.b) - c.r);
	c.g += verde * 0.16;
	c.b -= verde * 0.84;
	// Solo lo cálido de verdad (el rojo arriba), y no el rojo puro del neón.
	float calido = smoothstep(0.03, 0.22, c.r - c.b) * smoothstep(0.0, 0.05, c.r - c.g);
	calido *= smoothstep(0.35, 0.6, c.g / max(c.r, 0.001));
	vec3 sodio = vec3(1.0, 0.6, 0.2);
	c = mix(c, sodio * (luz(c) / luz(sodio)), 0.24 * k * calido);
	return max(c, vec3(0.0));
}

// El revelado: una curva en S (lo oscuro baja sin ensuciarse, lo claro queda), un punto menos de exposición
// y de color, y dos tintas: sombras frías, luces cálidas con sol y verdosas con tubo.
vec3 revelar(vec3 c) {
	if (revelado <= 0.001) {
		return c;
	}
	vec3 s = c * c * (3.0 - 2.0 * c);
	c = mix(c, s, 0.55 * revelado) * mix(1.0, 0.9, revelado);
	float y = luz(c);
	c = mix(vec3(y), c, mix(1.0, 0.86, revelado));
	vec3 sombra = mix(vec3(0.93, 0.99, 1.08), vec3(0.9, 1.02, 1.08), noche);
	vec3 alta = mix(mix(vec3(1.0), vec3(1.06, 1.0, 0.92), tarde), vec3(0.98, 1.03, 0.97), noche);
	c *= mix(vec3(1.0), mix(sombra, alta, smoothstep(0.12, 0.7, y)), revelado);
	return c;
}

// El pie de los negros: petróleo de noche, violeta polvoriento con sol.
vec3 pie(vec3 c) {
	vec3 p = mix(vec3(0.020, 0.015, 0.024), vec3(0.012, 0.028, 0.036), noche) * fuerza;
	return p + c * (1.0 - p);
}

// Cuánto queda fuera de foco este punto: nada sobre lo que se mira, todo hacia los bordes del cuadro.
float fuera(vec2 uv) {
	vec2 d = (uv - foco_en) * vec2(interna.x / interna.y, 1.0);
	return foco * smoothstep(0.17, 0.66, length(d));
}

// El fondo fuera de foco: trece lecturas en dos anillos de `r` píxeles de la vista.
vec3 desenfoque(vec2 uv, float r) {
	vec3 s = texture(imagen, uv).rgb;
	for (int i = 0; i < 12; i++) {
		s += texture(imagen, uv + ANILLO[i] * r / interna).rgb;
	}
	return s / 13.0;
}

// Lo que el desenfoque le hace a un color ya leído: lo mezcla con el fondo borroso, lo apaga un poco
// y le saca color. `w` sale de fuera().
vec3 lejano(vec3 c, vec2 uv, float w) {
	c = mix(c, desenfoque(uv, 4.6 * w), clamp(w * 3.0, 0.0, 1.0));
	c = mix(c, vec3(luz(c)), 0.4 * w);
	return c * (1.0 - 0.08 * w);
}

// Agrandado con el canto firme: cada píxel de la vista queda del mismo ancho aunque la ventana no sea
// un múltiplo entero, y el borde entre dos se resuelve en un píxel de pantalla.
vec3 firme(vec2 uv) {
	vec2 t = uv * interna;
	vec2 escala = 1.0 / max(fwidth(t), vec2(0.0001));
	vec2 centro = fract(t) - 0.5;
	vec2 quieto = 0.5 - 0.5 / max(escala, vec2(1.0));
	vec2 f = (centro - clamp(centro, -quieto, quieto)) * escala + 0.5;
	return texture(imagen, (floor(t) + f) / interna).rgb;
}

vec3 sobrio(vec2 uv, vec2 centro, float w) {
	vec3 c = firme(uv);
	// El lente: en las esquinas el rojo y el azul se abren menos de un píxel de la vista.
	float abre = dot(centro, centro) * 1.5 * fuerza;
	if (abre > 0.08) {
		vec2 corre = centro * abre / interna;
		c.r = mix(c.r, texture(imagen, uv + corre).r, 0.7);
		c.b = mix(c.b, texture(imagen, uv - corre).b, 0.7);
	}
	if (w > 0.001) {
		c = lejano(c, uv, w);
	}
	c = pie(revelar(fuentes(curva(c))));
	// Las altas luces toman la temperatura del momento.
	float y = luz(c);
	vec3 alta = mix(vec3(1.0), vec3(1.04, 1.0, 0.95), tarde) * mix(vec3(1.0), vec3(0.985, 1.0, 1.005), noche);
	return c * mix(vec3(1.0), alta, y * y * fuerza);
}

// Cinta MiniDV: lo que hace una cámara de mano digital de 2006 con una estación de servicio de noche.
vec3 cinta(vec2 uv, float w) {
	vec2 px = 1.0 / interna;
	float fila = floor(uv.y * interna.y);
	float cuadro = floor(TIME * 25.0);
	// Entrelazado: los renglones impares se tomaron un campo después. Si la cámara gira, se abre el peine.
	uv.x += (mod(fila, 2.0) - 0.5) * giro * px.x * sangrado;
	vec3 a = texture(imagen, uv).rgb;
	vec3 i1 = texture(imagen, uv - vec2(px.x * 1.25, 0.0)).rgb;
	vec3 d1 = texture(imagen, uv + vec2(px.x * 1.25, 0.0)).rgb;
	if (w > 0.001) {
		a = lejano(a, uv, w);
	}
	float ya = luz(a);
	float y1 = (luz(i1) + luz(d1)) * 0.5;
	// La luz: apenas blanda, y con el realce de bordes de la cámara (un filo oscuro al lado del claro).
	float y = mix(ya, y1, 0.1 * sangrado);
	y += (ya - y1) * 0.4 * sangrado * (1.0 - w);
	// El color se guarda a la mitad de resolución a lo ancho y a lo alto: un color cada bloque de 2x2,
	// y llega un píxel tarde.
	vec2 bloque = floor(uv * interna * 0.5);
	vec3 cb = texture(imagen, (bloque + 0.5) * 2.0 * px - vec2(px.x, 0.0)).rgb;
	vec3 tinte = mix(a - ya, (cb - luz(cb)) * 1.1, sangrado * (1.0 - 0.6 * w));
	vec3 c = vec3(y) + tinte;
	// La estela del sensor: una luz fuerte se corre por su columna, hacia arriba y hacia abajo. Ocho
	// lecturas juntas y corridas distinto en cada columna: de cerca queda una franja, no copias.
	float corrida = azar(vec2(floor(uv.x * interna.x), cuadro));
	float estela = 0.0;
	for (int i = 0; i < 4; i++) {
		float d = (float(i) + corrida) * 0.021;
		float peso = 1.0 - d / 0.084;
		estela += max(luz(texture(imagen, uv + vec2(0.0, d)).rgb) - 0.84, 0.0) * peso;
		estela += max(luz(texture(imagen, uv - vec2(0.0, d)).rgb) - 0.84, 0.0) * peso;
	}
	c += vec3(0.9, 1.0, 0.95) * estela * 0.9 * sangrado;
	c = fuentes(curva(c));
	// Ruido de ganancia: la cámara levanta lo oscuro y con eso levanta su propio ruido, de luz en cada
	// píxel y de color en cada bloque.
	float oscuro = 1.0 - smoothstep(0.02, 0.5, y);
	float fino = azar(floor(uv * interna) + cuadro * vec2(3.1, 1.7)) - 0.5;
	vec3 gordo = vec3(azar(bloque + cuadro * 1.7), azar(bloque.yx + cuadro * 2.3), azar(bloque + 71.0 + cuadro)) - 0.5;
	c += (fino * 1.2 + gordo * 0.9) * grano * (0.3 + oscuro);
	// La exposición automática: sube todo, no llega al negro y recorta los blancos sin hombro. El
	// balance queda donde lo dejó el tubo.
	vec3 camara = c * 1.14 + vec3(0.014, 0.019, 0.02);
	camara = min(camara, vec3(1.0)) * mix(vec3(1.03, 1.0, 0.95), vec3(0.97, 1.02, 1.0), noche);
	return mix(pie(c), camara, fuerza);
}

// La videocasetera: una cámara de cinta de los noventa que en 2006 seguía en uso. Lente que curva los
// bordes, luz blanda con un filo al lado de lo claro, color corrido y mucho más blando que la luz,
// renglones, temblor de cada renglón, una franja que baja, el cabezal torcido abajo, grano estirado,
// negros lechosos, blancos con hombro y una dominante.
vec3 retro(vec2 uv, float w) {
	vec2 px = 1.0 / interna;
	float cuadro = floor(TIME * 25.0);
	vec2 c0 = (uv - 0.5) * 0.972;
	uv = 0.5 + c0 * (1.0 + 0.1 * sangrado * dot(c0, c0));
	float fila = floor(uv.y * interna.y);
	float corre = (azar(vec2(fila, cuadro)) - 0.5) * 0.7;
	float banda = fract(uv.y - TIME * 0.09);
	corre += smoothstep(0.0, 0.015, banda) * (1.0 - smoothstep(0.015, 0.05, banda)) * 3.5 * azar(vec2(cuadro, 7.0));
	float abajo = smoothstep(0.972, 1.0, uv.y);
	corre += abajo * (azar(vec2(fila, cuadro * 1.3)) - 0.3) * 16.0;
	uv.x += corre * px.x * sangrado;
	vec3 a = texture(imagen, uv).rgb;
	if (w > 0.001) {
		a = lejano(a, uv, w);
	}
	vec3 i1 = texture(imagen, uv - vec2(px.x * 1.5, 0.0)).rgb;
	vec3 d1 = texture(imagen, uv + vec2(px.x * 1.5, 0.0)).rgb;
	float ya = luz(a);
	float y = mix(ya, ya * 0.5 + (luz(i1) + luz(d1)) * 0.25, sangrado);
	y += (ya - luz(i1)) * 0.22 * sangrado;
	vec3 cr = texture(imagen, uv - vec2(px.x * 5.0, 0.0)).rgb + texture(imagen, uv - vec2(px.x * 2.5, 0.0)).rgb;
	cr = (cr + a + texture(imagen, uv + vec2(px.x * 2.0, 0.0)).rgb) * 0.25;
	vec3 c = vec3(y) + mix(a - ya, (cr - luz(cr)) * 0.85, sangrado);
	c = fuentes(curva(c));
	float fino = azar(floor(uv * interna * vec2(0.5, 1.0)) + cuadro * vec2(3.1, 1.7)) - 0.5;
	c += fino * grano * (0.5 + (1.0 - smoothstep(0.0, 0.6, y)));
	float gota = step(0.9994, azar(vec2(floor(uv.x * interna.x * 0.07), fila + cuadro * 13.0)));
	c += gota * 0.3 * sangrado;
	c *= 1.0 - 0.11 * sangrado * (0.5 + 0.5 * sin(uv.y * interna.y * 6.2831853));
	float yy = luz(c);
	vec3 cinta_c = mix(vec3(yy), c, 0.8) * 0.9 + vec3(0.03, 0.032, 0.04);
	cinta_c = cinta_c / (1.0 + 0.2 * cinta_c) * 1.14;
	cinta_c *= mix(vec3(1.04, 1.0, 0.92), vec3(0.94, 1.02, 1.02), noche);
	cinta_c = mix(cinta_c, vec3(azar(vec2(uv.x * interna.x * 0.3, fila + cuadro))), abajo * 0.45 * sangrado);
	c = mix(pie(c), cinta_c, fuerza);
	return c * step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
}

// Un color de la consola: la curva, las fuentes, el tramado con su matriz y el recorte a cinco bits.
vec3 paleta(vec3 c, vec2 px, float borde) {
	c = fuentes(curva(c)) * borde;
	ivec2 q = ivec2(px) & ivec2(3);
	vec3 ocho = c * 255.0 + MATRIZ[q.y * 4 + q.x] * tramado;
	// Sin tramado tampoco se recorta la paleta: quedaría en franjas.
	return mix(c, floor(clamp(ocho, 0.0, 255.0) / 8.0) * 8.0 / 248.0, clamp(tramado * 3.0, 0.0, 1.0));
}

// Un píxel de la consola, leído en el centro de su texel (ahí el filtro lineal no mezcla nada).
vec3 celda(vec2 px, float borde) {
	return paleta(texture(imagen, (px + 0.5) / interna).rgb, px, borde);
}

// Píxel entero con el canto firme: cada uno se recorta por separado y recién después se juntan, así
// el tramado no se ablanda cuando la ventana no es un múltiplo entero de la vista.
vec3 consola(vec2 uv, float borde, float w) {
	vec2 t = uv * interna - 0.5;
	vec2 escala = 1.0 / max(fwidth(t), vec2(0.0001));
	vec2 f = clamp((fract(t) - 0.5) * escala + 0.5, 0.0, 1.0);
	vec2 b = floor(t);
	vec3 arriba = mix(celda(b, borde), celda(b + vec2(1.0, 0.0), borde), f.x);
	vec3 abajo = mix(celda(b + vec2(0.0, 1.0), borde), celda(b + vec2(1.0), borde), f.x);
	vec3 c = mix(arriba, abajo, f.y);
	if (w > 0.001) {
		// Fuera de foco también es de la consola: el fondo borroso pasa por la misma paleta, y entra
		// píxel por píxel con la matriz en vez de fundirse.
		vec2 px = floor(uv * interna);
		ivec2 q = ivec2(px) & ivec2(3);
		vec3 lejos = lejano(texture(imagen, (px + 0.5) / interna).rgb, (px + 0.5) / interna, w);
		float umbral = (MATRIZ[q.y * 4 + q.x] + 4.5) / 8.0;
		c = w * 2.6 > umbral ? paleta(lejos, px, borde) : c;
	}
	return c;
}

void fragment() {
	vec2 centro = UV - 0.5;
	float r = length(centro * vec2(1.0, 0.86));
	float borde = 1.0 - vineta * mix(0.55, 1.0, noche) * smoothstep(0.22, 0.78, r);
	float w = foco > 0.001 ? fuera(UV) : 0.0;
	vec3 c;
	if (modo == 3 && foco <= 0.001) {
		// Calidad Baja: una lectura y lo que no cuesta nada.
		c = pie(revelar(curva(texture(imagen, UV).rgb)));
		if (cinta_corta > 0.5) {
			float yc = luz(c);
			c = mix(vec3(yc), c, 0.8) * 0.9 + vec3(0.03, 0.032, 0.04);
			c = c / (1.0 + 0.2 * c) * 1.14 * mix(vec3(1.04, 1.0, 0.92), vec3(0.94, 1.02, 1.02), noche);
			c *= 1.0 - 0.11 * (0.5 + 0.5 * sin(UV.y * interna.y * 6.2831853));
			c += (azar(floor(UV * interna) + floor(TIME * 25.0) * vec2(3.1, 1.7)) - 0.5) * grano;
		}
		c *= borde;
	} else if (modo == 1) {
		c = cinta(UV, w) * borde;
	} else if (modo == 2) {
		c = consola(UV, borde, w);
	} else if (modo == 4) {
		c = retro(UV, w) * borde;
	} else {
		c = sobrio(UV, centro, w) * borde;
		// Grano fino: una celda por medio píxel de la vista, más presente en lo oscuro, a 24 por segundo.
		float g = azar(floor(UV * interna * 2.0) + floor(TIME * 24.0) * vec2(37.0, 17.0)) - 0.5;
		c += g * grano * mix(1.0, 0.35, smoothstep(0.1, 0.8, luz(c)));
	}
	// Brillo y líneas de TV de Ajustes, como en el filtro de pantalla.
	float bandas = 1.0 - trama * (0.5 + 0.5 * sin(UV.y * 324.0 * 6.2831853));
	COLOR = vec4(pow(max(c, vec3(0.0)), vec3(exponente)) * bandas, 1.0) * COLOR;
}"""

var mat := ShaderMaterial.new()
var _pantalla: TextureRect


## Tapa `pantalla` con el revelado de `vista`. Hereda su visibilidad y su tinte (los cortes de episodio.gd).
func montar(pantalla: TextureRect, vista: SubViewport) -> void:
	_pantalla = pantalla
	name = "Revelado"
	mat.shader = Aire.sombreador(REVELADO)
	mat.set_shader_parameter("imagen", vista.get_texture())
	material = mat
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pantalla.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# El revelado la tapa entera: sin textura, `pantalla` deja de dibujar la vista por debajo (una pasada
	# de la ventana completa que nadie veía). Sigue siendo el padre: su visibilidad y su tinte se heredan.
	pantalla.texture = null


## Un punto con el mismo material, a la vista durante la carga: compila el sombreador detrás de la barra.
func muestra() -> ColorRect:
	var m := ColorRect.new()
	m.size = Vector2(2, 2)
	m.material = mat
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m


func poner(parametros: Dictionary) -> void:
	for k in parametros:
		mat.set_shader_parameter(k, parametros[k])


## Copia el brillo y las líneas de TV del filtro de Ajustes (o los deja neutros si no hay).
func seguir_ajustes() -> void:
	var m := _pantalla.material as ShaderMaterial
	var exponente = m.get_shader_parameter("exponente") if m else null
	var trama = m.get_shader_parameter("trama") if m else null
	mat.set_shader_parameter("exponente", exponente if exponente != null else 1.)
	mat.set_shader_parameter("trama", trama if trama != null else 0.)
