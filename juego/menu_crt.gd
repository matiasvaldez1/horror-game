extends RefCounted
## Capa de circuito cerrado en coordenadas del HUD. No captura clics ni afecta al mundo.
const TINTA := Color("#dcf2e3")
const MONO := preload("res://fuentes/Cousine-Bold.ttf")


static func fuente() -> Font:
	return MONO


static func texto(padre: Control, valor: String, x: int, y: int, px: int) -> Label:
	var l := Label.new()
	l.position = Vector2(x, y)
	l.text = valor
	l.add_theme_font_override("font", fuente())
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", TINTA)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(l)
	return l


static func fondo(padre: Control, canal: int, hora: String, oscuro: bool = false, madrugada := false):
	var velo := ColorRect.new()
	velo.name = "CircuitoCerrado"
	velo.size = Vector2(1152, 648)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """
shader_type canvas_item;
uniform float sombra;
void fragment(){
	float a = mix(0.93,0.84,min(UV.x/0.24,1.0))*(1.0-smoothstep(0.24,0.77,UV.x));
	float linea = step(2.0,mod(UV.y*648.0,3.0))*0.115;
	COLOR = vec4(0.012,0.031,0.024,1.0-(1.0-a)*(1.0-sombra)*(1.0-linea));
}
"""
	m.set_shader_parameter("sombra", 0.72 if oscuro else 0.0)
	velo.material = m
	padre.add_child(velo)
	# Dibujar el piloto en una capa aparte para no heredar el shader.
	var piloto := Control.new()
	piloto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piloto.position = Vector2(85, 48)
	piloto.draw.connect(func(): piloto.draw_circle(Vector2.ZERO, 5, Color("#eb594f"), true, -1, true))
	padre.add_child(piloto)
	texto(padre, "CAM %02d    PLAY" % canal, 101, 39, 16)
	var fecha := "15/11/06" if madrugada else "14/11/06"
	var sello := texto(padre, fecha + "   " + hora + (":00" if hora.length() == 5 else ""), 0, 590, 16)
	sello.position.x = 1072 - sello.get_minimum_size().x
	sello.add_theme_constant_override("outline_size", 3)
	sello.add_theme_color_override("font_outline_color", Color("#03080699"))


static func cursor(b: Button):
	b.draw.connect(
		func():
			if b.get_meta(&"seleccionado", b.has_focus()):
				var y := b.size.y * 0.5
				b.draw_colored_polygon(
					PackedVector2Array([Vector2(-20, y - 7), Vector2(-9, y), Vector2(-20, y + 7)]), TINTA
				)
	)
