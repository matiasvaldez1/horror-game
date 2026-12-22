#!/usr/bin/env python3
"""Dibujo original de MADRUGADA. Godot rasteriza el arranque y los siete tamaños de Windows.
Regenerar con python3 -m herramientas.marca. No requiere fuentes instaladas.
"""
import os
import shutil
import struct
import subprocess
import tempfile

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JUEGO = os.path.join(RAIZ, "juego")
GODOT = os.environ.get("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot")
TAMANOS = (16, 24, 32, 48, 64, 128, 256)

# Las curvas están dibujadas sobre un cuerpo de 100 unidades. Se repiten las matrices
# de la A y la D con el espacio óptico ajustado de a pares. La R cae bajo el renglón.
LETRAS = {
	"M": "M0 100V97L7 94 9 6 1 3V0H29L45 66 60 0H86V3L79 6 81 94 88 97V100H54V97L61 94 60 20 40 102H36L16 22 15 92 23 97V100Z",
	"A": "M0 100V97L6 93 30 0 39 -2 63 94 69 97V100H35V97L42 94 37 73H18L13 93 21 97V100ZM20 66H35L28 32Z",
	"D": "M0 0H30C53 0 65 16 65 49Q65 100 29 100H0V97L7 94V6L0 3ZM27 5V95H30C40 95 44 83 44 49S39 5 30 5Z",
	"R": "M0 0H33Q60 0 60 24C60 39 53 46 40 49Q51 51 55 67L61 91Q65 105 79 110Q54 111 47 99C38 85 40 54 30 53H27V94L34 97V100H0V97L7 94V6L0 3ZM27 5V48H30C38 48 40 39 40 25Q40 5 30 5Z",
	"U": "M0 0H34V3L27 6V74Q27 94 40 94Q54 94 54 73L53 8 44 3V0H69V3L61 8 60 72Q60 102 36 102Q7 102 7 73V6L0 3Z",
	"G": "M58 30H54C51 15 46 4 37 4Q23 4 23 51C23 84 27 97 36 97Q41 97 43 93V57L34 54V51H67V54L62 57V95L57 94Q48 102 34 102C13 102 2 84 2 51Q2 -2 36 -2Q47 -2 53 3L58 -1Z",
}
# La A final es el acceso a la ruta. La raya se pierde en el punto de fuga.
RUTA = '''<path fill="#eee3ca" d="M0 100V97L7 94 33 0 43 -2 70 94 77 97V100H45L31 35 16 100Z"/>
<circle cx="30.6" cy="72" r="6.8" fill="#e64b32"/>
<path fill="#ebc79a" d="M30 82h1l.3 4h-1.6zm-.6 8h2.1l.9 10h-4z"/>'''


def rotulo():
	trazos = []
	for x, letra in zip((0, 92, 165, 235, 304, 375, 445, 518), "MADRUGAD"):
		trazos.append(f'<path transform="translate({x} 0)" d="{LETRAS[letra]}"/>')
	trazos.append(f'<g transform="translate(590 0)">{RUTA}</g>')
	return '<g fill="#eee3ca" fill-rule="evenodd">\n' + "\n".join(trazos) + '\n</g>'


def svg(ancho, alto, dibujo):
	return f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}" viewBox="0 0 {ancho} {alto}">\n{dibujo}\n</svg>\n'


def icono():
	return svg(512, 512, f'''<rect x="16" y="16" width="480" height="480" rx="94" fill="#100f10"/>
<g transform="translate(120 67) scale(3.86)">{RUTA}</g>''')


def logotipo():
	return svg(1350, 240, f'<g transform="translate(8 12) scale(2)">{rotulo()}</g>')


def arranque():
	# Igual ancho y centro óptico que el rótulo de carga (240 px en la base de 1152).
	return svg(640, 400, f'<g transform="translate(200 152) scale(.36)">{rotulo()}</g>')


def ico(pngs, salida):
	"""ICO con imágenes PNG adentro (Windows Vista en adelante), de menor a mayor."""
	datos = [open(p, "rb").read() for _, p in pngs]
	cabecera = struct.pack("<HHH", 0, 1, len(pngs))
	desplazamiento = 6 + 16 * len(pngs)
	entradas = b""
	for (lado, _), d in zip(pngs, datos):
		b = 0 if lado >= 256 else lado
		entradas += struct.pack("<BBBBHHII", b, b, 0, 0, 1, 32, len(d), desplazamiento)
		desplazamiento += len(d)
	with open(salida, "wb") as f:
		f.write(cabecera + entradas + b"".join(datos))


def main():
	if not os.path.exists(GODOT):
		raise SystemExit(f"No encuentro Godot en {GODOT}. Pasalo con GODOT=/ruta/al/binario.")
	for nombre, dibujo in (("logotipo", logotipo()), ("madrugada", icono())):
		with open(os.path.join(JUEGO, nombre + ".svg"), "w", encoding="utf-8") as f:
			f.write(dibujo)
	tmp = tempfile.mkdtemp(prefix="madrugada_marca_")
	try:
		svg_arranque = os.path.join(tmp, "arranque.svg")
		with open(svg_arranque, "w", encoding="utf-8") as f:
			f.write(arranque())
		args = [svg_arranque, os.path.join(JUEGO, "arranque.png"), "1"]
		pngs = []
		for lado in TAMANOS:
			p = os.path.join(tmp, f"icono_{lado}.png")
			pngs.append((lado, p))
			args += [os.path.join(JUEGO, "madrugada.svg"), p, f"{lado / 512:.5f}"]
		script = os.path.join(RAIZ, "herramientas", "rasterizar.gd")
		subprocess.run([GODOT, "--headless", "--script", script, "--"] + args, check=True, cwd=tmp)
		ico(pngs, os.path.join(JUEGO, "madrugada.ico"))
	finally:
		shutil.rmtree(tmp, ignore_errors=True)
	print("Logotipo, arranque e íconos de MADRUGADA listos")


if __name__ == "__main__":
	main()
