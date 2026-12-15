#!/usr/bin/env python3
"""Marca MADRUGADA: pantalla de arranque e ícono de Windows a partir de juego/madrugada.svg.

Escribe:
  juego/arranque.png    logotipo para boot_splash (ícono, MADRUGADA y la línea de la antología)
  juego/madrugada.ico   ícono de Windows con 16, 24, 32, 48, 64, 128 y 256 px

El texto sale como trazos de las fuentes de juego/fuentes (igual que afiches.py) y lo rasteriza el
mismo ThorVG de Godot con herramientas/rasterizar.gd, así el logo del arranque coincide con el que
arma pantallas.gd. Las palabras salen de juego/copy/textos.md (portada.marca y portada.antologia).

Uso:  python3 -m herramientas.marca      (necesita fonttools, Pillow y Godot 4.6)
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
MARFIL = "#f0e6d1"
COBRE = "#f2ac6c"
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


def icono(x, y, lado):
	"""El ícono tal cual, metido como grupo: ThorVG no siempre resuelve un <svg> anidado."""
	with open(os.path.join(JUEGO, "madrugada.svg"), encoding="utf-8") as f:
		cuerpo = re.search(r"<svg[^>]*>(.*)</svg>", f.read(), re.S).group(1)
	return f'<g transform="translate({_n(x)} {_n(y)}) scale({lado / 512:.4f})">{cuerpo}</g>'


def arranque():
	w, h = 640, 400
	oswald = Fuente("Oswald-Variable.ttf", 600)
	barlow = Fuente("BarlowSemiCondensed-Medium.ttf")
	partes = [
		icono(w / 2 - 86, 34, 172),
		renglon(oswald, texto("portada.marca").upper(), w / 2, 286, 60, MARFIL, 11),
		f'<rect x="{_n(w / 2 - 30)}" y="306" width="60" height="1.6" fill="{COBRE}"/>',
		renglon(barlow, texto("portada.antologia").upper(), w / 2, 342, 17, COBRE, 4.2),
	]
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
