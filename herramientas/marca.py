#!/usr/bin/env python3
"""Marca MADRUGADA: pantalla de arranque e ícono de Windows con el rótulo de circuito cerrado.

Escribe:
  juego/arranque.png    logotipo para boot_splash (cámara, MADRUGADA y episodio)
  juego/madrugada.ico   ícono de Windows con 16, 24, 32, 48, 64, 128 y 256 px

El texto sale como trazos de las fuentes de juego/fuentes (igual que afiches.py) y lo rasteriza el
mismo ThorVG de Godot con herramientas/rasterizar.gd, así el logo del arranque coincide con el que
arma pantallas.gd. Las palabras salen de juego/copy/textos.md (portada.marca y menu.episodio).

Uso:  python3 -m herramientas.marca      (necesita fonttools y Godot 4.6)
"""
import os
import re
import shutil
import struct
import subprocess
import tempfile

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JUEGO = os.path.join(RAIZ, "juego")
GODOT = os.environ.get("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot")
TINTA = "#dcf2e3"
TAMANOS = (16, 24, 32, 48, 64, 128, 256)


def _n(v):
	t = f"{v:.1f}"
	return t[:-2] if t.endswith(".0") else t


class Fuente:
	def __init__(self, archivo, peso=None):
		f = TTFont(os.path.join(JUEGO, "fuentes", archivo))
		self.glifos = f.getGlyphSet(location={"wght": peso} if peso else None)
		self.cmap = f.getBestCmap()
		self.upm = f["head"].unitsPerEm
		self.avances = f["hmtx"].metrics

	def ancho(self, txt, tam, esp=0.0):
		k = tam / self.upm
		return sum(self.avances[self.cmap[ord(c)]][0] * k for c in txt) + esp * max(len(txt) - 1, 0)

	def trazo(self, txt, tam, esp=0.0):
		pluma = SVGPathPen(self.glifos, ntos=_n)
		k = tam / self.upm
		x = 0.0
		for c in txt:
			nombre = self.cmap[ord(c)]
			self.glifos[nombre].draw(TransformPen(pluma, (k, 0, 0, -k, x, 0)))
			x += self.avances[nombre][0] * k + esp
		return pluma.getCommands()


def texto(clave):
	"""El renglón que sigue a `clave` en textos.md: el logo dice lo mismo que la portada."""
	with open(os.path.join(JUEGO, "copy", "textos.md"), encoding="utf-8") as f:
		m = re.search(r"^`" + re.escape(clave) + r"`\n(?:>.*\n)*(.+)$", f.read(), re.M)
	return m.group(1).strip()


def renglon(fuente, txt, centro, base, tam, color, esp):
	x = centro - fuente.ancho(txt, tam, esp) / 2
	return f'<path transform="translate({_n(x)} {_n(base)})" d="{fuente.trazo(txt, tam, esp)}" fill="{color}"/>'


def arranque():
	w, h = 640, 400
	mono = Fuente("Cousine-Bold.ttf")
	titulo = texto("portada.marca").upper()
	ancho = mono.ancho(titulo, 72, -3.75)
	x = (w - ancho) / 2
	def linea(txt, y, tam, margen=0):
		return renglon(mono, txt, x + margen + mono.ancho(txt, tam) / 2, y, tam, TINTA, 0)
	partes = [
		f'<circle cx="{_n(x + 7)}" cy="119" r="6" fill="#eb594f"/>',
		linea("CAM 01    PLAY", 126, 20, 26),
		renglon(mono, titulo, w / 2, 215, 72, TINTA, -3.75),
		linea(texto("menu.episodio"), 268, 23, 2),
	]
	partes.extend(f'<rect x="0" y="{y}" width="{w}" height="1" fill="#030806" opacity=".12"/>' for y in range(100, 275, 3))
	return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{"".join(partes)}</svg>'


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
	print("juego/arranque.png y juego/madrugada.ico listos")


if __name__ == "__main__":
	main()
