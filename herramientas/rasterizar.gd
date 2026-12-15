extends SceneTree
## Pasa un SVG a PNG con el mismo ThorVG que usa el juego (lo llama marca.py).
## Uso:  Godot --headless --script herramientas/rasterizar.gd -- entrada.svg salida.png escala [entrada salida escala…]


func _init():
	var a := OS.get_cmdline_user_args()
	var fallos := 0
	for i in range(0, a.size() - 2, 3):
		var img := Image.new()
		var err := img.load_svg_from_string(FileAccess.get_file_as_string(a[i]), float(a[i + 2]))
		if err != OK or img.save_png(a[i + 1]) != OK:
			printerr("No se pudo rasterizar ", a[i])
			fallos += 1
	quit(1 if fallos else 0)
