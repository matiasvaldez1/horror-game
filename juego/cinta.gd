extends ColorRect
## Por debajo del HUD. Sólo se dibuja al final del turno y en el tubo de 160 × 120.
## El grano queda fijo al píxel para que no centellee al mirar la patente.
const VIDEO := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D imagen : hint_screen_texture, repeat_disable, filter_linear;
uniform float fuerza = 0.0;
uniform bool monitor = false;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centro = uv - .5;
	vec2 px = vec2(SCREEN_PIXEL_SIZE.x, 0.);
	float fila = floor(FRAGCOORD.y);
	float grano = fract(52.982 * fract(dot(floor(FRAGCOORD.xy), vec2(.06711056,.00583715)))) - .5;
	vec3 base = texture(imagen, uv).rgb;
	vec3 c = base;
	c.r = mix(c.r, texture(imagen, uv + px * 1.3).r, .32);
	c.b = mix(c.b, texture(imagen, uv - px * 1.4).b, .34);
	float borde = smoothstep(.07, .54, dot(centro, centro));
	float bandas = cos(fila * 3.141593) * .032;
	c *= 1.055 - borde * .31 + bandas;
	if (monitor) {
		// El fósforo persiste en las sombras. Reservar el centro para la evidencia.
		float y = dot(c, vec3(.299,.587,.114));
		c = mix(c, vec3(.86,1.,.94) * (y * 1.06 + .035), .54);
	}
	COLOR = vec4(mix(base, c + grano * .04, fuerza), 1.);
}
"""


func montar(vista: SubViewport, monitor: bool):
	var capa := CanvasLayer.new()
	capa.layer = 41
	vista.add_child(capa)
	capa.add_child(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = VIDEO
	mat.set_shader_parameter("monitor", monitor)
	material = mat
	graduar(.8 if monitor else 0.)


func graduar(fuerza: float):
	visible = fuerza > .001
	if visible:
		material.set_shader_parameter("fuerza", fuerza)
