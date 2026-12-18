extends RefCounted
## Superficies de la capa de aspecto: mugre sobre los colores planos, sin texturas pintadas.
## Las mallas fundidas (taller.fundir y los lotes sueltos de afueras.gd) llevan un material liso con el
## color por vértice. Acá cambian a un sombreador que conserva ese color y le suma, con un solo ruido de
## 128 px que se repite: manchones de varios metros, grano fino, chorreaduras en las paredes y la franja
## sucia del zócalo (lo que salpica la lluvia contra la base de cualquier pared). El ruido se lee en
## coordenadas de la malla, así que un auto o una hoja de puerta fundidos no «nadan» al moverse; el
## zócalo usa la altura del mundo. Al material del pueblo (afueras._material_pueblo) se le inyecta lo
## mismo, con las anclas de su código, como hace luces.gd con el piso mojado.

const SUPERFICIE := """shader_type spatial;
render_mode cull_back;
uniform sampler2D mugre : filter_linear_mipmap, repeat_enable;
uniform float fuerza = 1.0;
uniform float rugosidad = 0.92;
varying vec3 lugar;
varying vec3 cara;
varying float altura;
varying float abajo;
void vertex() {
	lugar = VERTEX;
	cara = abs(NORMAL);
	abajo = step(NORMAL.y, -0.7);
	altura = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	// El color por vértice viene en sRGB, igual que con vertex_color_is_srgb.
	COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
}
void fragment() {
	float pared = step(cara.y, 0.7);
	vec2 p = cara.y > 0.7 ? lugar.xz : (cara.x > cara.z ? lugar.zy : lugar.xy);
	// R: manchones. G: grano. B: chorreaduras, estiradas a lo alto de la pared.
	float mancha = smoothstep(0.28, 0.72, texture(mugre, p * 0.115 + 0.31).r);
	float grano = texture(mugre, p * 0.83).g;
	float chorreo = texture(mugre, vec2(p.x * 0.9, p.y * 0.045 + 0.5)).b;
	float sucio = (0.5 - mancha) * 0.32 + (0.5 - grano) * 0.16;
	sucio += pared * smoothstep(0.5, 0.82, chorreo) * 0.3;
	// Zócalo: la base de las paredes junta tierra; más alto donde el manchón es oscuro.
	float zocalo = pared * exp(-max(altura, 0.0) / mix(0.5, 0.18, mancha)) * step(altura, 2.5);
	sucio += zocalo * 0.6;
	// Lo que mira hacia abajo (cielorrasos, aleros) recibe menos luz de rebote.
	sucio += abajo * 0.1;
	sucio = clamp(sucio * fuerza, -0.25, 0.7);
	// La mugre no es gris: oscurece hacia un pardo, y lo limpio aclara parejo.
	vec3 tono = sucio > 0.0 ? mix(vec3(1.0), vec3(0.52, 0.48, 0.42), sucio) : vec3(1.0 - sucio * 0.8);
	ALBEDO = COLOR.rgb * tono;
	ROUGHNESS = clamp(rugosidad - (0.5 - grano) * 0.12 * fuerza, 0.5, 1.0);
}"""

## Lo que se agrega al sombreador del pueblo, después de su línea de color. Usa sus variables `pos`,
## `pared` y `v`, y su textura `grano`.
const ANCLA_PUEBLO := "ALBEDO = COLOR.rgb * (.75 + .35 * v);"
const MUGRE_PUEBLO := """ALBEDO = COLOR.rgb * (.75 + .35 * v);
	{
		// Capa de aspecto: manchones grandes, chorreaduras y zócalo sobre el revoque del pueblo.
		vec3 cara_a = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		float pared_a = step(cara_a.y, 0.7);
		float mancha_a = smoothstep(0.45, 0.95, texture(grano, pared * 0.019 + 0.37).r);
		float chorreo_a = texture(grano, vec2(pared.x * 0.23, pared.y * 0.012 + 0.5)).r;
		float sucio_a = (0.5 - mancha_a) * mix(0.42, 0.5, pared_a);
		sucio_a += pared_a * smoothstep(0.7, 0.95, chorreo_a) * 0.3;
		sucio_a += pared_a * exp(-max(pos.y, 0.0) / mix(0.55, 0.2, mancha_a)) * 0.6;
		sucio_a = clamp(sucio_a * aspecto_fuerza, -0.25, 0.7);
		ALBEDO *= sucio_a > 0.0 ? mix(vec3(1.0), vec3(0.52, 0.45, 0.37), sucio_a) : vec3(1.0 - sucio_a * 0.8);
	}"""

var material: ShaderMaterial
var pueblo: ShaderMaterial
var cambiadas := 0


## Cambia el material de las mallas fundidas de `raiz`. Devuelve cuántas tocó.
func montar(raiz: Node, g) -> int:
	material = ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = SUPERFICIE
	material.set_shader_parameter("mugre", _ruido())
	for n in raiz.find_children("*", "MeshInstance3D", true, false):
		var m = n.material_override
		if m is ShaderMaterial and pueblo == null and m.shader and m.shader.code.count(ANCLA_PUEBLO) == 1:
			_inyectar(m)
		if not _lisa(n):
			continue
		n.material_override = material
		cambiadas += 1
	# Lo que se funde más tarde (la mercadería repuesta) sigue liso: son piezas chicas.
	g.precalentar(material)
	return cambiadas


## Malla fundida de escenario (las «Fundidas» del taller y los «lote_» de afueras): un ArrayMesh con el
## color por vértice y el material liso de fábrica. La gente y los animales usan un material parecido y
## no se tocan.
func _lisa(n: MeshInstance3D) -> bool:
	var m := n.material_override as StandardMaterial3D
	var nombre := String(n.name)
	if m == null or not n.mesh is ArrayMesh or not ("Fundidas" in nombre or nombre.begins_with("lote_")):
		return false
	return (
		m.vertex_color_use_as_albedo
		and m.vertex_color_is_srgb
		and m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL
		and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED
		and m.albedo_texture == null
		and not m.emission_enabled
		and m.cull_mode == BaseMaterial3D.CULL_BACK
		and m.albedo_color == Color.WHITE
	)


func _inyectar(m: ShaderMaterial) -> void:
	var codigo: String = m.shader.code
	var uniforme := "uniform vec4 zona;"
	if codigo.count(uniforme) != 1:
		push_warning("aspecto: el sombreador del pueblo cambió, queda sin mugre")
		return
	var nuevo := Shader.new()
	nuevo.code = (codigo.replace(uniforme, uniforme + "\nuniform float aspecto_fuerza = 1.0;").replace(
		ANCLA_PUEBLO, MUGRE_PUEBLO
	))
	m.shader = nuevo
	pueblo = m


func fuerza(valor: float) -> void:
	if material:
		material.set_shader_parameter("fuerza", valor)
	if pueblo:
		pueblo.set_shader_parameter("aspecto_fuerza", valor)


## Tres ruidos que se repiten sin costura en una sola textura.
func _ruido() -> ImageTexture:
	var lado := 128
	var canales: Array[Image] = []
	for c in [[41106, .022, 4], [41107, .09, 2], [41108, .05, 3]]:
		var r := FastNoiseLite.new()
		r.seed = c[0]
		r.frequency = c[1]
		r.fractal_octaves = c[2]
		canales.append(r.get_seamless_image(lado, lado))
	var img := Image.create(lado, lado, true, Image.FORMAT_RGB8)
	for y in lado:
		for x in lado:
			img.set_pixel(
				x, y, Color(canales[0].get_pixel(x, y).r, canales[1].get_pixel(x, y).r, canales[2].get_pixel(x, y).r)
			)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
