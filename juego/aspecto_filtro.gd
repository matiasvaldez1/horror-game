extends ColorRect
## El revelado de la capa de aspecto: la última pasada, a la resolución de la ventana y por debajo del HUD.
## Cuelga de `pantalla` (el TextureRect que agranda la vista 3D) y la tapa entera: vuelve a leer la vista
## con el agrandado, el grano y la curva del look elegido. El brillo y las líneas de TV de Ajustes siguen
## valiendo: se copian del material que Ajustes le pone a `pantalla`. La interfaz no pasa por acá.
##
## Un solo sombreador con tres caminos (`modo`), para que cambiar de look no compile nada:
##   0 Sobrio  — la vista agrandada con el canto de cada píxel firme (sin los anchos desparejos del
##               agrandado sin filtrar), negros con color, grano fino que respira y viñeta leve.
##   1 Cinta   — cámara de mano de 2006: la luz se guarda con más detalle que el color, que se corre y
##               sangra hacia la derecha; realce de bordes, estela de las luces fuertes, renglones,
##               nieve y manchas de color en lo oscuro, y el borde de abajo torcido por el cabezal.
##   2 Consola — píxel entero, tramado de 4x4 con la matriz de la consola de 32 bits y cinco bits por canal.

const REVELADO := """shader_type canvas_item;
uniform sampler2D imagen : filter_linear, repeat_disable;
uniform sampler2D dura : filter_nearest, repeat_disable;
uniform vec2 interna = vec2(576.0, 324.0);
uniform int modo = 0;
uniform float exponente = 1.0;
uniform float trama = 0.0;
uniform float noche = 1.0;
uniform float tarde = 0.0;
uniform float grano = 0.03;
uniform float vineta = 0.2;
uniform float foco = 0.0;
// Intensidades del look, ya multiplicadas por la barra de Ajustes (aspecto.gd: LOOKS e INTENSIDAD).
uniform float fuerza = 1.0;
uniform float contraste = 0.0;
uniform float sangrado = 1.0;
uniform float renglones = 0.13;
uniform float tramado = 1.5;

// La matriz de tramado de la consola de 32 bits, en unidades de un canal de ocho bits.
const float MATRIZ[16] = float[16](-4.0, 0.0, -3.0, 1.0, 2.0, -2.0, 3.0, -1.0, -3.0, 1.0, -4.0, 0.0, 3.0, -1.0, 2.0, -2.0);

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
	return c * mix(1.0, mix(0.76, 1.0, smoothstep(0.0, 0.4, y)), contraste);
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

vec3 sobrio(vec2 uv, vec2 centro) {
	vec3 c = firme(uv);
	// El lente: en las esquinas el rojo y el azul se abren menos de un píxel de la vista.
	float abre = dot(centro, centro) * 1.5 * fuerza;
	if (abre > 0.08) {
		vec2 corre = centro * abre / interna;
		c.r = mix(c.r, texture(imagen, uv + corre).r, 0.7);
		c.b = mix(c.b, texture(imagen, uv - corre).b, 0.7);
	}
	if (foco > 0.001) {
		// Mirando algo de cerca: los bordes del cuadro pierden foco, el centro no.
		float r = foco * smoothstep(0.16, 0.62, length(centro)) * 2.6 / interna.y;
		vec3 b = texture(imagen, uv + vec2(r, r * 0.6)).rgb + texture(imagen, uv + vec2(-r, r * 0.8)).rgb;
		b += texture(imagen, uv + vec2(r * 0.7, -r)).rgb + texture(imagen, uv + vec2(-r * 0.9, -r * 0.7)).rgb;
		c = mix(c, b * 0.25, clamp(r * interna.y, 0.0, 1.0));
	}
	c = curva(c);
	float y = luz(c);
	// Lo que ya tiene color (el sodio, el neón, el tubo verdoso) se separa del gris azulado del aire.
	float viva = abs(c.r - c.b) + abs(c.r - c.g) * 0.5;
	c = mix(vec3(y), c, 1.0 + 0.12 * noche * fuerza * smoothstep(0.03, 0.3, viva));
	// Negros con color: petróleo de noche, violeta polvoriento con sol.
	vec3 pie = mix(vec3(0.020, 0.015, 0.024), vec3(0.006, 0.015, 0.019), noche) * fuerza;
	c = pie + c * (1.0 - pie);
	// Las altas luces toman la temperatura del momento.
	vec3 alta = mix(vec3(1.0), vec3(1.04, 1.0, 0.95), tarde) * mix(vec3(1.0), vec3(0.985, 1.0, 1.005), noche);
	c *= mix(vec3(1.0), alta, y * y * fuerza);
	return c;
}

vec3 cinta(vec2 uv) {
	float fila = floor(uv.y * interna.y);
	float cuadro = floor(TIME * 30.0);
	vec2 dx = vec2(1.0 / interna.x, 0.0);
	// Cada renglón llega un pelo corrido; los últimos, donde conmuta el cabezal, bastante más.
	uv.x += (azar(vec2(fila, cuadro)) - 0.5) * 0.3 * sangrado * dx.x;
	float cola = smoothstep(interna.y - 5.0, interna.y - 0.5, fila) * sangrado;
	uv.x += cola * (2.0 + 4.0 * azar(vec2(fila * 3.1, cuadro))) * dx.x;
	vec3 a = texture(imagen, uv).rgb;
	vec3 i1 = texture(imagen, uv - dx * 1.4).rgb;
	vec3 d1 = texture(imagen, uv + dx * 1.4).rgb;
	vec3 i3 = texture(imagen, uv - dx * 3.6).rgb;
	vec3 d3 = texture(imagen, uv + dx * 3.6).rgb;
	vec3 i7 = texture(imagen, uv - dx * 7.5).rgb;
	float ya = luz(a);
	float y1 = (luz(i1) + luz(d1)) * 0.5;
	float y3 = (luz(i3) + luz(d3)) * 0.5;
	// La luz: algo blanda y con el realce de bordes de la cámara, que deja un filo oscuro al lado del claro.
	float y = mix(ya, y1, 0.22 * sangrado);
	y += (y - y3) * 0.3 * sangrado;
	// Las luces fuertes arrastran una estela hacia la derecha.
	y += (max(luz(i3) - 0.72, 0.0) * 0.5 + max(luz(i7) - 0.72, 0.0) * 0.3) * 0.5 * sangrado;
	// El color: mucho menos ancho de banda, y llega tarde (corrido a la derecha).
	vec3 corrido = ((i7 - luz(i7)) * 0.7 + (i3 - luz(i3)) * 1.2 + (i1 - luz(i1)) + (a - ya) * 0.8 + (d1 - luz(d1)) * 0.3) / 4.0;
	// Con el sangrado en cero queda el color de la vista, en su lugar.
	vec3 tinte = mix(a - ya, corrido * vec3(1.22, 1.05, 1.1), sangrado);
	// Manchas de color que se mueven en lo oscuro.
	vec2 celda = vec2(floor(uv.x * interna.x / 7.0), floor(fila / 2.0));
	vec3 mancha = vec3(azar(celda + cuadro * 1.7), azar(celda.yx + cuadro * 2.3), azar(celda + 71.0 + cuadro)) - 0.5;
	tinte += mancha * 0.03 * sangrado * (1.0 - smoothstep(0.0, 0.5, y));
	vec3 c = curva(vec3(y) + tinte);
	// Nieve: granos estirados a lo ancho.
	float nieve = azar(vec2(floor(uv.x * interna.x / 1.7), fila) + cuadro * 3.1) - 0.5;
	c += nieve * grano * (1.3 - y);
	// Renglones: entre línea y línea queda una sombra, que las luces fuertes tapan.
	float renglon = 0.5 - 0.5 * cos(uv.y * interna.y * 6.2831853);
	c *= 1.0 - renglones * (1.0 - renglon) * (1.0 - smoothstep(0.5, 1.0, y));
	// Un salto de la cinta de vez en cuando: un guion claro que dura un cuadro.
	float salto = azar(vec2(fila * 0.37, cuadro * 0.11));
	if (salto > 0.99994) {
		float desde = azar(vec2(fila, cuadro + 5.0));
		c += 0.55 * sangrado * smoothstep(0.0, 0.01, uv.x - desde) * exp(-(uv.x - desde) * 22.0) * step(desde, uv.x);
	}
	c += cola * (azar(vec2(uv.x * 91.0, fila + cuadro)) - 0.3) * 0.12;
	// La cámara no llega al negro ni al blanco: pedestal, hombro y el verde que le deja el tubo.
	vec3 camara = c * vec3(0.95, 0.96, 0.94) + vec3(0.022, 0.027, 0.029);
	camara = mix(camara, 1.0 - exp(-camara * 1.7), 0.35);
	camara *= mix(vec3(1.04, 1.0, 0.93), vec3(0.97, 1.02, 0.99), noche);
	return mix(c, camara, fuerza);
}

// Un píxel de la consola: tramado con su matriz y recorte a cinco bits por canal.
vec3 celda(vec2 px, float borde) {
	vec3 c = texture(dura, (px + 0.5) / interna).rgb;
	c = curva(c);
	c = mix(vec3(luz(c)), c, 1.0 + 0.1 * fuerza) * borde;
	ivec2 q = ivec2(px) & ivec2(3);
	vec3 ocho = c * 255.0 + MATRIZ[q.y * 4 + q.x] * tramado;
	// Sin tramado tampoco se recorta la paleta: quedaría en franjas.
	return mix(c, floor(clamp(ocho, 0.0, 255.0) / 8.0) * 8.0 / 248.0, clamp(tramado * 3.0, 0.0, 1.0));
}

// Píxel entero con el canto firme: cada uno se recorta por separado y recién después se juntan, así
// el tramado no se ablanda cuando la ventana no es un múltiplo entero de la vista.
vec3 consola(vec2 uv, float borde) {
	vec2 t = uv * interna - 0.5;
	vec2 escala = 1.0 / max(fwidth(t), vec2(0.0001));
	vec2 f = clamp((fract(t) - 0.5) * escala + 0.5, 0.0, 1.0);
	vec2 b = floor(t);
	vec3 arriba = mix(celda(b, borde), celda(b + vec2(1.0, 0.0), borde), f.x);
	vec3 abajo = mix(celda(b + vec2(0.0, 1.0), borde), celda(b + vec2(1.0), borde), f.x);
	return mix(arriba, abajo, f.y);
}

void fragment() {
	vec2 centro = UV - 0.5;
	float r = length(centro * vec2(1.0, 0.86));
	float borde = 1.0 - vineta * mix(0.55, 1.0, noche) * smoothstep(0.22, 0.78, r);
	vec3 c;
	if (modo == 1) {
		c = cinta(UV) * borde;
	} else if (modo == 2) {
		c = consola(UV, borde);
	} else {
		c = sobrio(UV, centro) * borde;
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
	mat.shader = Shader.new()
	mat.shader.code = REVELADO
	mat.set_shader_parameter("imagen", vista.get_texture())
	mat.set_shader_parameter("dura", vista.get_texture())
	material = mat
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pantalla.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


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
