extends RefCounted
const Aire = preload("res://aspecto_aire.gd")
## Superficies de la capa de aspecto: mugre sobre el revoque del pueblo, sin texturas pintadas.
## Al material de las casas y del suelo de afuera (afueras._material_pueblo) se le inyectan, con las anclas
## de su código y como hace luces.gd con el piso mojado, manchones de varios metros, chorreaduras en las
## paredes y la franja sucia del zócalo (lo que salpica la lluvia contra la base de cualquier pared).
## Usa su misma textura de grano: no suma texturas ni un programa nuevo.
##
## Las mallas fundidas de la estación (taller.fundir) quedan con su material liso. Se probó cambiarlas a
## un sombreador propio con la misma mugre: era un programa aparte, que Compatibility compila por cada
## combinación de luces la primera vez que la dibuja, y medido sumaba 0,8 s a la carga de Empezar y un
## cuadro de 90 ms al entrar a la gomería de día. Lo que se ganaba (las paredes de la estación ya traen su
## textura) no lo valía.

## Lo que se agrega al sombreador del pueblo, después de su línea de color. Usa sus variables `pos`,
## `pared` y `v`, y su textura `grano`.
const ANCLA_PUEBLO := "ALBEDO = COLOR.rgb * (.75 + .35 * v);"
const UNIFORME_PUEBLO := "uniform vec4 zona;"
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
		// La mugre no es gris: oscurece hacia un pardo, y lo limpio aclara parejo.
		ALBEDO *= sucio_a > 0.0 ? mix(vec3(1.0), vec3(0.52, 0.45, 0.37), sucio_a) : vec3(1.0 - sucio_a * 0.8);
	}"""

## El material del pueblo, ya con la mugre. Null si afueras.gd cambió su sombreador (o no hay afueras).
var pueblo: ShaderMaterial


## Busca el material del pueblo entre las mallas de `raiz` y le inyecta la mugre. Hay que llamarlo antes
## del precalentado: el programa se compila una sola vez, ya con el agregado.
func montar(raiz: Node) -> void:
	if raiz == null:
		return
	for n in raiz.find_children("lote_*", "MeshInstance3D", true, false):
		var m := n.material_override as ShaderMaterial
		if m and m.shader and m.shader.code.count(ANCLA_PUEBLO) == 1:
			_inyectar(m)
			return
	push_warning("aspecto: no encontré el sombreador del pueblo, queda sin mugre")


func _inyectar(m: ShaderMaterial) -> void:
	var codigo: String = m.shader.code
	if codigo.count(UNIFORME_PUEBLO) != 1:
		push_warning("aspecto: el sombreador del pueblo cambió, queda sin mugre")
		return
	m.shader = Aire.sombreador(
		codigo.replace(UNIFORME_PUEBLO, UNIFORME_PUEBLO + "\nuniform float aspecto_fuerza = 1.0;").replace(
			ANCLA_PUEBLO, MUGRE_PUEBLO
		)
	)
	pueblo = m


func fuerza(valor: float) -> void:
	if pueblo:
		pueblo.set_shader_parameter("aspecto_fuerza", valor)
