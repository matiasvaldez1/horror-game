#!/usr/bin/env python3
"""Afiches, calcos y volantes del shop: escribe juego/afiches/<nombre>.svg.

El texto sale como trazos con las fuentes de juego/fuentes, así el SVG no depende de
las fuentes del sistema: Godot lo rasteriza con ThorVG tal cual (interior.gd).
Las fotos de banda, el perro y la chica son siluetas pintadas con PIL y pasadas a
trama de puntos. Nada identificable.

El arte fijo de «Ahora no» sale de acá también: las placas de la tele del shop (tele_*), la foto del
paredón, el volante, el sobre del laboratorio y las cinco copias del sobre (foto_1 a foto_5). Son
vector plano con grano encima, sin trama de puntos: pesan poco y se cargan sin tirón.

Uso:  python3 -m herramientas.afiches      (necesita fonttools y Pillow)
Las unidades del dibujo son milímetros del papel real. El lado largo sale a 512 px
salvo los carteles muy apaisados.
"""
import math
import os
import random

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFilter

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SALIDA = os.path.join(RAIZ, "juego", "afiches")


def _n(v):
	t = f"{v:.1f}"
	return t[:-2] if t.endswith(".0") else t


class Fuente:
	def __init__(self, archivo):
		f = TTFont(os.path.join(RAIZ, "juego", "fuentes", archivo))
		self.glifos = f.getGlyphSet()
		self.cmap = f.getBestCmap()
		self.upm = f["head"].unitsPerEm
		self.avances = f["hmtx"].metrics
		self.mayus = f["OS/2"].sCapHeight / self.upm

	def _glifo(self, ch):
		return self.cmap.get(ord(ch)) or self.cmap.get(ord("?"))

	def ancho(self, txt, tam, esp=0.0):
		k = tam / self.upm
		return sum(self.avances[self._glifo(c)][0] * k for c in txt) + esp * max(len(txt) - 1, 0)

	def trazo(self, txt, tam, esp=0.0):
		pluma = SVGPathPen(self.glifos, ntos=_n)
		k = tam / self.upm
		x = 0.0
		for c in txt:
			nombre = self._glifo(c)
			self.glifos[nombre].draw(TransformPen(pluma, (k, 0, 0, -k, x, 0)))
			x += self.avances[nombre][0] * k + esp
		return pluma.getCommands()


SANS = Fuente("BarlowSemiCondensed-Medium.ttf")
MAQUINA = Fuente("SpecialElite-Regular.ttf")


class Afiche:
	"""Un papel de w x h mm. `rotura` arranca una esquina (0 arriba izq, 1 arriba der, 2 abajo der, 3 abajo izq)."""

	def __init__(self, nombre, w, h, papel, rotura=-1, px=512, semilla=0, sol=0.16, recto=False):
		self.nombre, self.w, self.h = nombre, w, h
		self.rng = random.Random(f"{nombre}{semilla}")
		escala = px / max(w, h)
		self.px = (round(w * escala), round(h * escala))
		self.defs = []
		self.capas = []
		self.borde = self._contorno(rotura, recto)
		self.defs.append(f'<clipPath id="papel"><path d="{self.borde}"/></clipPath>')
		self.rect(0, 0, w, h, papel)
		self.sol = sol

	def _contorno(self, rotura, recto):
		w, h, r = self.w, self.h, self.rng
		esquinas = [(0, 0), (w, 0), (w, h), (0, h)]
		puntos = []
		for i, e in enumerate(esquinas):
			sig = esquinas[(i + 1) % 4]
			if i == rotura:
				# Esquina arrancada: corte en diagonal con dientes.
				antes = esquinas[(i + 3) % 4]
				a = _hacia(e, antes, min(w, h) * 0.16)
				b = _hacia(e, sig, min(w, h) * 0.13)
				puntos.append(a)
				for k in (0.2, 0.38, 0.55, 0.7, 0.86):
					m = (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
					d = r.uniform(-1, 1) * min(w, h) * 0.018
					puntos.append((m[0] + d, m[1] - d))
				puntos.append(b)
			else:
				puntos.append(e)
			# El borde no es una regla: tiembla un poco.
			if not recto:
				for k in (0.33, 0.66):
					m = (e[0] + (sig[0] - e[0]) * k, e[1] + (sig[1] - e[1]) * k)
					puntos.append((m[0] + r.uniform(-0.6, 0.6), m[1] + r.uniform(-0.6, 0.6)))
		return "M" + " L".join(f"{_n(x)} {_n(y)}" for x, y in puntos) + " Z"

	# --- primitivas -------------------------------------------------------
	def add(self, s):
		self.capas.append(s)

	def rect(self, x, y, w, h, color, op=1.0, rx=0):
		self.add(f'<rect x="{_n(x)}" y="{_n(y)}" width="{_n(w)}" height="{_n(h)}" rx="{_n(rx)}" fill="{color}"{_op(op)}/>')

	def circ(self, x, y, r, color, op=1.0):
		self.add(f'<circle cx="{_n(x)}" cy="{_n(y)}" r="{_n(r)}" fill="{color}"{_op(op)}/>')

	def path(self, d, color, op=1.0, extra=""):
		self.add(f'<path d="{d}" fill="{color}"{_op(op)}{extra}/>')

	def poli(self, puntos, color, op=1.0):
		self.path("M" + " L".join(f"{_n(x)} {_n(y)}" for x, y in puntos) + " Z", color, op)

	def linea(self, x1, y1, x2, y2, color, ancho, op=1.0):
		self.add(f'<path d="M{_n(x1)} {_n(y1)} L{_n(x2)} {_n(y2)}" stroke="{color}" stroke-width="{_n(ancho)}" stroke-linecap="round" fill="none"{_op(op)}/>')

	def texto(self, txt, x, y, tam, color, fuente=SANS, ancla="m", peso=0.0, esp=0.0, ancho_max=None, sesgo=0.0, interlinea=1.12, op=1.0):
		"""`y` es la línea de base de la primera línea. `peso` engorda la letra con un trazo del mismo color."""
		for i, linea in enumerate(txt.split("\n")):
			if not linea:
				continue
			ancho = fuente.ancho(linea, tam, esp)
			sx = min(1.0, ancho_max / ancho) if ancho_max else 1.0
			ancho *= sx
			x0 = x - ancho / 2 if ancla == "m" else (x - ancho if ancla == "d" else x)
			t = f"translate({_n(x0)} {_n(y + i * tam * interlinea)})"
			if sx < 1.0:
				t += f" scale({sx:.3f} 1)"
			if sesgo:
				t += f" skewX({sesgo})"
			trazo = f' stroke="{color}" stroke-width="{_n(peso)}" stroke-linejoin="round"' if peso else ""
			self.add(f'<path transform="{t}" d="{fuente.trazo(linea, tam, esp)}" fill="{color}"{trazo}{_op(op)}/>')

	def grupo(self, abre, cierra="</g>"):
		self.add(abre)
		return cierra

	# --- trama ------------------------------------------------------------
	def trama(self, x, y, w, h, dibujo, tinta, fondo, paso=2.4, angulo=45, contraste=1.0, ruido=0.0):
		"""Foto en semitono: `dibujo(draw, W, H)` pinta en gris (0 negro, 255 blanco) y se pasa a puntos."""
		escala = 6
		W, H = int(w * escala), int(h * escala)
		img = Image.new("L", (W, H), 255)
		dibujo(ImageDraw.Draw(img), W, H)
		img = img.filter(ImageFilter.GaussianBlur(escala * 0.9))
		self.rect(x, y, w, h, fondo)
		a = math.radians(angulo)
		ca, sa = math.cos(a), math.sin(a)
		cx, cy = w / 2, h / 2
		rad = math.hypot(w, h) / 2 + paso
		puntos = []
		pasos = int(rad / paso) + 1
		for i in range(-pasos, pasos + 1):
			for j in range(-pasos, pasos + 1):
				u, v = i * paso, j * paso
				px, py = cx + u * ca - v * sa, cy + u * sa + v * ca
				if not (0 <= px < w and 0 <= py < h):
					continue
				gris = img.getpixel((min(int(px * escala), W - 1), min(int(py * escala), H - 1))) / 255
				oscuro = max(0.0, min(1.0, (1 - gris) * contraste + self.rng.uniform(-ruido, ruido)))
				r = paso * 0.62 * math.sqrt(oscuro)
				if r > paso * 0.07:
					puntos.append(f'<circle cx="{_n(x + px)}" cy="{_n(y + py)}" r="{_n(r)}"/>')
		self.add(f'<g fill="{tinta}">{"".join(puntos)}</g>')

	# --- desgaste ---------------------------------------------------------
	def gastar(self, granos=260, pliegue=True, fotocopia=False):
		r = self.rng
		w, h = self.w, self.h
		# El sol se come los colores de arriba hacia abajo.
		self.defs.append(f'<linearGradient id="sol" x1="0" y1="0" x2="0.25" y2="1"><stop offset="0" stop-color="#fff8e6" stop-opacity="{self.sol:.2f}"/><stop offset="1" stop-color="#fff8e6" stop-opacity="{self.sol * 0.25:.2f}"/></linearGradient>')
		self.rect(0, 0, w, h, "url(#sol)")
		# Grano del papel y de la imprenta.
		d_os, d_cl = [], []
		for _ in range(granos):
			x, y = r.uniform(0, w), r.uniform(0, h)
			t = r.uniform(0.2, 0.9) * min(w, h) / 220
			(d_os if r.random() < 0.55 else d_cl).append(f"M{_n(x)} {_n(y)}h{_n(t * 2)}v{_n(t)}h{_n(-t * 2)}Z")
		self.path("".join(d_os), "#2a2018", 0.55 if fotocopia else 0.12)
		self.path("".join(d_cl), "#fffaf0", 0.22)
		if fotocopia:
			# Rayas de tóner del rodillo.
			for _ in range(3):
				x = r.uniform(w * 0.1, w * 0.9)
				self.linea(x, 0, x + r.uniform(-2, 2), h, "#1a1a1a", r.uniform(0.3, 0.9), 0.18)
		if pliegue:
			# Un doblez que el pegamento no terminó de aplastar.
			y = h * r.uniform(0.42, 0.58)
			self.linea(0, y, w, y + r.uniform(-3, 3), "#fffaf0", min(w, h) / 160, 0.35)
			self.linea(0, y + 1.2, w, y + 1.2, "#3a2d22", min(w, h) / 260, 0.12)
		# Bordes sucios.
		self.defs.append('<radialGradient id="mugre" cx="0.5" cy="0.5" r="0.75"><stop offset="0.6" stop-color="#3b2c1c" stop-opacity="0"/><stop offset="1" stop-color="#3b2c1c" stop-opacity="0.32"/></radialGradient>')
		self.rect(0, 0, w, h, "url(#mugre)")

	def guardar(self, canto=True):
		"""`canto` dibuja el filo claro del papel; una pantalla no lo lleva."""
		os.makedirs(SALIDA, exist_ok=True)
		cuerpo = "\n".join(self.capas)
		filo = f'<path d="{self.borde}" fill="none" stroke="#f4efe2" stroke-width="{_n(min(self.w, self.h) / 180)}" stroke-opacity="0.5"/>\n' if canto else ""
		svg = (
			f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.px[0]}" height="{self.px[1]}" viewBox="0 0 {_n(self.w)} {_n(self.h)}">\n'
			f'<defs>{"".join(self.defs)}</defs>\n'
			f'<g clip-path="url(#papel)">\n{cuerpo}\n</g>\n'
			f"{filo}"
			"</svg>\n"
		)
		ruta = os.path.join(SALIDA, self.nombre + ".svg")
		with open(ruta, "w", encoding="utf-8") as f:
			f.write(svg)
		print(f"{self.nombre:>18}  {self.px[0]}x{self.px[1]} px  {len(svg) // 1024} KB")


def _op(op):
	return f' opacity="{op:.2f}"' if op < 1.0 else ""


def _hacia(a, b, d):
	dx, dy = b[0] - a[0], b[1] - a[1]
	l = math.hypot(dx, dy)
	return (a[0] + dx / l * d, a[1] + dy / l * d)


# ---------------------------------------------------------------------------
# Siluetas para las fotos. Coordenadas en fracción del cuadro, pintadas en gris.

def _escenario(d, W, H, luz=(0.5, 0.0), base=150):
	for i in range(18, 0, -1):
		k = i / 18
		g = int(base + (255 - base) * (1 - k) * 0.9)
		rx, ry = W * 0.9 * k, H * 1.1 * k
		d.ellipse([W * luz[0] - rx, H * luz[1] - ry, W * luz[0] + rx, H * luz[1] + ry], fill=g)


def _musico(d, W, H, x, alto, pelo="corto", inclina=0.0, gris=22, guitarra=None, ancho=1.0):
	"""Una figura de pie vista de frente, cortada a la cintura por el borde inferior."""
	cab = alto * 0.085 * H
	cy = H - alto * H + cab
	cx = W * x + inclina * cab
	hombro = cab * 2.6 * ancho
	# Torso y brazos.
	d.polygon([(cx - hombro, cy + cab * 2.0), (cx + hombro, cy + cab * 2.0), (cx + hombro * 1.12, H), (cx - hombro * 1.12, H)], fill=gris)
	d.ellipse([cx - hombro, cy + cab * 1.5, cx + hombro, cy + cab * 2.6], fill=gris)
	d.rectangle([cx - cab * 0.45, cy + cab * 0.6, cx + cab * 0.45, cy + cab * 1.9], fill=gris)
	d.ellipse([cx - cab * 0.82, cy - cab, cx + cab * 0.82, cy + cab], fill=gris)
	if pelo == "largo":
		d.polygon([(cx - cab * 1.05, cy - cab * 0.3), (cx + cab * 1.05, cy - cab * 0.3), (cx + cab * 1.35, cy + cab * 2.4), (cx - cab * 1.35, cy + cab * 2.4)], fill=gris)
		d.ellipse([cx - cab * 1.05, cy - cab * 1.15, cx + cab * 1.05, cy + cab * 0.6], fill=gris)
	elif pelo == "rulos":
		d.ellipse([cx - cab * 1.4, cy - cab * 1.35, cx + cab * 1.4, cy + cab * 0.9], fill=gris)
	elif pelo == "gorra":
		d.ellipse([cx - cab * 0.9, cy - cab * 1.1, cx + cab * 0.9, cy + cab * 0.2], fill=gris)
		d.polygon([(cx - cab * 0.3, cy - cab * 0.45), (cx + cab * 1.7, cy - cab * 0.3), (cx + cab * 1.6, cy - cab * 0.05), (cx - cab * 0.2, cy - cab * 0.15)], fill=gris)
	elif pelo == "pelado":
		pass
	else:
		d.ellipse([cx - cab * 0.92, cy - cab * 1.1, cx + cab * 0.92, cy + cab * 0.25], fill=gris)
	if guitarra:
		# Cuerpo a la altura de la cadera y el mástil en diagonal.
		gx, gy = cx + guitarra * cab * 0.6, H - cab * 1.2
		d.ellipse([gx - cab * 1.5, gy - cab * 1.0, gx + cab * 1.5, gy + cab * 1.3], fill=max(gris - 12, 0))
		mx, my = gx + guitarra * cab * 5.2, gy - cab * 3.6
		d.line([(gx, gy), (mx, my)], fill=max(gris - 12, 0), width=max(int(cab * 0.32), 2))
		d.rectangle([mx - cab * 0.25, my - cab * 0.4, mx + cab * 0.25, my + cab * 0.1], fill=max(gris - 12, 0))


def _microfono(d, W, H, x, y, gris=15):
	d.line([(W * x, H * y), (W * x, H)], fill=gris, width=max(int(W * 0.008), 2))
	d.line([(W * x, H * y), (W * x - W * 0.05, H * (y - 0.05))], fill=gris, width=max(int(W * 0.007), 2))
	d.ellipse([W * x - W * 0.065, H * (y - 0.07), W * x - W * 0.04, H * (y - 0.04)], fill=gris)


def foto_pulgas(d, W, H):
	_escenario(d, W, H, (0.55, 0.05), 120)
	_microfono(d, W, H, 0.5, 0.42)
	_musico(d, W, H, 0.17, 0.62, "rulos", guitarra=1, gris=30)
	_musico(d, W, H, 0.82, 0.6, "gorra", guitarra=-1, gris=34)
	_musico(d, W, H, 0.36, 0.7, "corto", gris=40, ancho=0.9)
	_musico(d, W, H, 0.64, 0.74, "largo", gris=28)
	_musico(d, W, H, 0.5, 0.88, "corto", gris=10, ancho=1.1)


def foto_patricios(d, W, H):
	# Escenario grande, contraluz y humo.
	_escenario(d, W, H, (0.5, 0.15), 70)
	for i in range(7):
		x = W * (0.1 + i * 0.13)
		d.polygon([(x - W * 0.01, 0), (x + W * 0.01, 0), (x + W * 0.09, H), (x - W * 0.09, H)], fill=200)
	img_h = H
	_microfono(d, W, H, 0.47, 0.38, 8)
	_musico(d, W, H, 0.22, 0.6, "largo", guitarra=1, gris=18)
	_musico(d, W, H, 0.76, 0.62, "pelado", guitarra=-1, gris=20)
	_musico(d, W, H, 0.5, 0.82, "corto", gris=6, ancho=1.15, inclina=0.3)
	# Cabezas del público, recortadas abajo.
	for i in range(14):
		x = W * (i / 13) + (i % 3) * 4
		r = W * 0.05
		d.ellipse([x - r, img_h - r * 0.9, x + r, img_h + r * 1.1], fill=0)


def foto_callejeritos(d, W, H):
	# Foto de ensayo contra una pared de chapa.
	for i in range(12):
		g = 205 if i % 2 else 185
		d.rectangle([W * i / 12, 0, W * (i + 1) / 12, H], fill=g)
	_musico(d, W, H, 0.2, 0.72, "gorra", gris=50)
	_musico(d, W, H, 0.42, 0.78, "corto", gris=35, guitarra=1)
	_musico(d, W, H, 0.63, 0.74, "rulos", gris=45)
	_musico(d, W, H, 0.84, 0.7, "largo", gris=30)


def foto_perro(d, W, H):
	d.rectangle([0, 0, W, H], fill=175)
	d.rectangle([0, H * 0.78, W, H], fill=125)
	# Perro grande parado, de costado: lomo, patas, cabeza con hocico, orejas caídas y cola.
	d.ellipse([W * 0.2, H * 0.32, W * 0.72, H * 0.66], fill=22)
	for x in (0.24, 0.34, 0.58, 0.66):
		d.rectangle([W * x, H * 0.5, W * (x + 0.07), H * 0.9], fill=22)
	d.polygon([(W * 0.62, H * 0.42), (W * 0.7, H * 0.18), (W * 0.8, H * 0.2), (W * 0.74, H * 0.5)], fill=22)
	d.ellipse([W * 0.66, H * 0.08, W * 0.84, H * 0.34], fill=20)
	d.polygon([(W * 0.8, H * 0.16), (W * 0.95, H * 0.22), (W * 0.94, H * 0.32), (W * 0.8, H * 0.32)], fill=20)
	d.ellipse([W * 0.68, H * 0.1, W * 0.75, H * 0.36], fill=8)
	d.line([(W * 0.22, H * 0.42), (W * 0.1, H * 0.24)], fill=22, width=max(int(W * 0.04), 2))
	d.ellipse([W * 0.79, H * 0.16, W * 0.82, H * 0.2], fill=200)
	d.rectangle([W * 0.68, H * 0.36, W * 0.76, H * 0.4], fill=150)


def foto_chica(d, W, H):
	# Foto carnet fotocopiada tres veces: queda la forma y poco más.
	d.rectangle([0, 0, W, H], fill=150)
	cx = W * 0.5
	d.polygon([(cx - W * 0.42, H), (cx - W * 0.36, H * 0.78), (cx + W * 0.36, H * 0.78), (cx + W * 0.42, H)], fill=30)
	d.rectangle([cx - W * 0.09, H * 0.55, cx + W * 0.09, H * 0.82], fill=60)
	d.ellipse([cx - W * 0.33, H * 0.12, cx + W * 0.33, H * 0.86], fill=15)
	d.ellipse([cx - W * 0.2, H * 0.2, cx + W * 0.2, H * 0.68], fill=75)
	d.ellipse([cx - W * 0.25, H * 0.12, cx + W * 0.25, H * 0.32], fill=15)
	d.rectangle([cx - W * 0.15, H * 0.36, cx - W * 0.05, H * 0.41], fill=25)
	d.rectangle([cx + W * 0.05, H * 0.36, cx + W * 0.15, H * 0.41], fill=25)


# ---------------------------------------------------------------------------
# Productos en vector plano.

def botella_cerveza(a, x, y, alto, vidrio="#6e3f1c", etiqueta="#e9dcb5", letra="#3f5a78"):
	w = alto * 0.28
	cuello = w * 0.36
	a.path(
		f"M{_n(x - cuello / 2)} {_n(y)} h{_n(cuello)} v{_n(alto * 0.26)} "
		f"C{_n(x + cuello / 2)} {_n(y + alto * 0.36)} {_n(x + w / 2)} {_n(y + alto * 0.36)} {_n(x + w / 2)} {_n(y + alto * 0.46)} "
		f"V{_n(y + alto - 4)} Q{_n(x + w / 2)} {_n(y + alto)} {_n(x + w / 2 - 4)} {_n(y + alto)} H{_n(x - w / 2 + 4)} "
		f"Q{_n(x - w / 2)} {_n(y + alto)} {_n(x - w / 2)} {_n(y + alto - 4)} V{_n(y + alto * 0.46)} "
		f"C{_n(x - w / 2)} {_n(y + alto * 0.36)} {_n(x - cuello / 2)} {_n(y + alto * 0.36)} {_n(x - cuello / 2)} {_n(y + alto * 0.26)} Z",
		vidrio,
	)
	a.rect(x - cuello / 2 - 1, y - 3, cuello + 2, 6, "#c9b26a", rx=1.5)
	a.rect(x - w / 2, y + alto * 0.55, w, alto * 0.25, etiqueta)
	a.rect(x - cuello / 2, y + alto * 0.18, cuello, alto * 0.07, etiqueta)
	a.texto("K", x, y + alto * 0.72, alto * 0.14, letra, peso=1.2)
	# Brillo del vidrio.
	a.rect(x - w * 0.36, y + alto * 0.44, w * 0.08, alto * 0.5, "#ffffff", 0.18, rx=w * 0.04)


def botella_fernet(a, x, y, alto):
	w = alto * 0.3
	cuello = w * 0.32
	a.path(
		f"M{_n(x - cuello / 2)} {_n(y)} h{_n(cuello)} v{_n(alto * 0.22)} "
		f"Q{_n(x + w / 2)} {_n(y + alto * 0.27)} {_n(x + w / 2)} {_n(y + alto * 0.36)} V{_n(y + alto)} H{_n(x - w / 2)} V{_n(y + alto * 0.36)} "
		f"Q{_n(x - w / 2)} {_n(y + alto * 0.27)} {_n(x - cuello / 2)} {_n(y + alto * 0.22)} Z",
		"#191612",
	)
	a.rect(x - cuello / 2 - 0.5, y - 2, cuello + 1, alto * 0.12, "#8a2a22")
	a.rect(x - w / 2 + 3, y + alto * 0.45, w - 6, alto * 0.38, "#e8dfc2")
	a.add(f'<rect x="{_n(x - w / 2 + 6)}" y="{_n(y + alto * 0.48)}" width="{_n(w - 12)}" height="{_n(alto * 0.32)}" fill="none" stroke="#8a2a22" stroke-width="0.8"/>')
	a.texto("FERNET", x, y + alto * 0.58, alto * 0.06, "#1c1a17", peso=0.4, esp=0.8)
	a.texto("BRANCO", x, y + alto * 0.68, alto * 0.075, "#8a2a22", peso=0.6)
	# Un águila? No: un gaucho a caballo, de lejos, una mancha.
	a.circ(x, y + alto * 0.75, alto * 0.025, "#1c1a17")
	a.rect(x - w * 0.42, y + alto * 0.38, w * 0.06, alto * 0.58, "#ffffff", 0.1)


def botella_gaseosa(a, x, y, alto, liquido="#3a1c12", tapa="#b2352a", etiqueta="#b2352a"):
	w = alto * 0.3
	cuello = w * 0.38
	a.path(
		f"M{_n(x - cuello / 2)} {_n(y + alto * 0.06)} h{_n(cuello)} v{_n(alto * 0.06)} "
		f"C{_n(x + w / 2)} {_n(y + alto * 0.2)} {_n(x + w / 2)} {_n(y + alto * 0.24)} {_n(x + w / 2)} {_n(y + alto * 0.32)} "
		f"V{_n(y + alto * 0.9)} Q{_n(x + w * 0.35)} {_n(y + alto)} {_n(x + w * 0.2)} {_n(y + alto * 0.96)} Q{_n(x)} {_n(y + alto * 1.02)} {_n(x - w * 0.2)} {_n(y + alto * 0.96)} "
		f"Q{_n(x - w * 0.35)} {_n(y + alto)} {_n(x - w / 2)} {_n(y + alto * 0.9)} V{_n(y + alto * 0.32)} "
		f"C{_n(x - w / 2)} {_n(y + alto * 0.24)} {_n(x - w / 2)} {_n(y + alto * 0.2)} {_n(x - cuello / 2)} {_n(y + alto * 0.12)} Z",
		liquido,
	)
	a.rect(x - cuello / 2 - 1, y, cuello + 2, alto * 0.07, tapa, rx=1)
	a.rect(x - w / 2, y + alto * 0.42, w, alto * 0.22, etiqueta)
	a.texto("M", x, y + alto * 0.585, alto * 0.13, "#f3e6c4", peso=0.8)
	a.rect(x - w * 0.38, y + alto * 0.2, w * 0.07, alto * 0.7, "#ffffff", 0.2, rx=w * 0.035)


def paquete_yerba(a, x, y, w, h):
	a.poli([(x - w / 2, y + h * 0.12), (x - w * 0.38, y), (x + w * 0.38, y), (x + w / 2, y + h * 0.12)], "#d8c98f")
	a.rect(x - w / 2, y + h * 0.12, w, h * 0.88, "#e8dba4")
	a.rect(x - w / 2, y + h * 0.3, w, h * 0.34, "#3d6b35")
	a.texto("PLAYADITA", x, y + h * 0.52, h * 0.15, "#f1e8bd", peso=0.6, ancho_max=w * 0.86)
	# Hojitas.
	for i, (dx, dy, g) in enumerate([(-0.18, 0.8, -30), (0.0, 0.76, 0), (0.18, 0.8, 30)]):
		a.add(f'<ellipse cx="{_n(x + w * dx)}" cy="{_n(y + h * dy)}" rx="{_n(w * 0.06)}" ry="{_n(h * 0.09)}" fill="#5f8a46" transform="rotate({g} {_n(x + w * dx)} {_n(y + h * dy)})"/>')
	a.texto("1 kg", x, y + h * 0.95, h * 0.07, "#3d6b35")


def mate(a, x, y, alto):
	r = alto * 0.36
	a.path(f"M{_n(x - r * 0.55)} {_n(y + alto * 0.2)} Q{_n(x - r * 1.15)} {_n(y + alto * 0.62)} {_n(x - r * 0.5)} {_n(y + alto)} H{_n(x + r * 0.5)} Q{_n(x + r * 1.15)} {_n(y + alto * 0.62)} {_n(x + r * 0.55)} {_n(y + alto * 0.2)} Z", "#7a4b2a")
	a.add(f'<ellipse cx="{_n(x)}" cy="{_n(y + alto * 0.2)}" rx="{_n(r * 0.58)}" ry="{_n(alto * 0.06)}" fill="#c7a25a"/>')
	a.add(f'<ellipse cx="{_n(x)}" cy="{_n(y + alto * 0.2)}" rx="{_n(r * 0.46)}" ry="{_n(alto * 0.04)}" fill="#6f8a3a"/>')
	a.linea(x + r * 0.1, y + alto * 0.2, x + r * 0.55, y - alto * 0.18, "#cfcab8", alto * 0.035)
	a.rect(x - r * 0.62, y + alto * 0.56, r * 1.24, alto * 0.06, "#5a341b")


def paquete_cigarrillos(a, x, y, w, h):
	a.rect(x - w / 2, y, w, h, "#f2ece0", rx=1.5)
	a.poli([(x - w / 2, y + h * 0.3), (x, y + h * 0.48), (x + w / 2, y + h * 0.3), (x + w / 2, y), (x - w / 2, y)], "#b4362c")
	a.texto("MARLBURRO", x, y + h * 0.66, h * 0.11, "#1f1b18", peso=0.5, ancho_max=w * 0.86)
	a.rect(x - w / 2, y + h * 0.78, w, h * 0.22, "#232020")
	a.texto("FUMAR MATA", x, y + h * 0.93, h * 0.07, "#f2ece0", ancho_max=w * 0.8)
	a.linea(x - w / 2, y + h * 0.18, x + w / 2, y + h * 0.18, "#7a1f18", 0.6, 0.6)


def taza(a, x, y, alto):
	w = alto * 1.0
	a.path(f"M{_n(x - w / 2)} {_n(y)} H{_n(x + w / 2)} Q{_n(x + w * 0.45)} {_n(y + alto)} {_n(x)} {_n(y + alto)} Q{_n(x - w * 0.45)} {_n(y + alto)} {_n(x - w / 2)} {_n(y)} Z", "#f4eee0")
	a.add(f'<path d="M{_n(x + w * 0.44)} {_n(y + alto * 0.2)} q{_n(w * 0.3)} {_n(alto * 0.05)} {_n(w * 0.05)} {_n(alto * 0.45)}" stroke="#f4eee0" stroke-width="{_n(alto * 0.09)}" fill="none"/>')
	a.add(f'<ellipse cx="{_n(x)}" cy="{_n(y)}" rx="{_n(w / 2)}" ry="{_n(alto * 0.1)}" fill="#5a2e16"/>')
	a.add(f'<ellipse cx="{_n(x)}" cy="{_n(y + alto + 2)}" rx="{_n(w * 0.8)}" ry="{_n(alto * 0.1)}" fill="#e4dccb"/>')
	for i, dx in enumerate((-0.18, 0.05, 0.25)):
		x0 = x + w * dx
		a.add(f'<path d="M{_n(x0)} {_n(y - alto * 0.12)} c{_n(-w * 0.12)} {_n(-alto * 0.15)} {_n(w * 0.12)} {_n(-alto * 0.25)} 0 {_n(-alto * 0.42)}" stroke="#fff3dc" stroke-width="{_n(alto * 0.04)}" stroke-linecap="round" fill="none" opacity="0.7"/>')


def medialuna(a, x, y, w):
	a.path(f"M{_n(x - w / 2)} {_n(y)} Q{_n(x)} {_n(y - w * 0.55)} {_n(x + w / 2)} {_n(y)} Q{_n(x)} {_n(y - w * 0.2)} {_n(x - w / 2)} {_n(y)} Z", "#c98a3c")
	for k in (-0.2, 0, 0.2):
		a.linea(x + w * k, y - w * 0.32, x + w * k * 1.2, y - w * 0.12, "#9c6224", w * 0.02, 0.8)


def cubierta(a, x, y, r):
	a.circ(x, y, r, "#1d1d1d")
	a.circ(x, y, r * 0.62, "#3a3a3a")
	a.circ(x, y, r * 0.5, "#b8b8b0")
	a.circ(x, y, r * 0.16, "#5a5a55")
	for i in range(18):
		t = i / 18 * math.tau
		a.linea(x + math.cos(t) * r * 0.72, y + math.sin(t) * r * 0.72, x + math.cos(t) * r * 0.95, y + math.sin(t) * r * 0.95, "#3b3b3b", r * 0.07)
	for i in range(5):
		t = i / 5 * math.tau
		a.circ(x + math.cos(t) * r * 0.32, y + math.sin(t) * r * 0.32, r * 0.05, "#5a5a55")


def camion(a, x, y, w, color="#2e4a5c"):
	h = w * 0.36
	a.rect(x, y, w * 0.68, h * 0.82, color, rx=1)
	a.path(f"M{_n(x + w * 0.7)} {_n(y + h * 0.82)} V{_n(y + h * 0.22)} H{_n(x + w * 0.88)} L{_n(x + w)} {_n(y + h * 0.5)} V{_n(y + h * 0.82)} Z", color)
	a.poli([(x + w * 0.74, y + h * 0.3), (x + w * 0.86, y + h * 0.3), (x + w * 0.94, y + h * 0.5), (x + w * 0.74, y + h * 0.5)], "#e3d6a8")
	for rx in (0.12, 0.26, 0.84):
		a.circ(x + w * rx, y + h * 0.86, h * 0.17, "#1d1d1d")
		a.circ(x + w * rx, y + h * 0.86, h * 0.07, "#bdb7a2")


def auto(a, x, y, w, color="#283b5a"):
	h = w * 0.3
	a.path(
		f"M{_n(x)} {_n(y + h * 0.75)} V{_n(y + h * 0.45)} L{_n(x + w * 0.22)} {_n(y + h * 0.4)} L{_n(x + w * 0.33)} {_n(y + h * 0.08)} "
		f"H{_n(x + w * 0.68)} L{_n(x + w * 0.79)} {_n(y + h * 0.4)} L{_n(x + w)} {_n(y + h * 0.46)} V{_n(y + h * 0.75)} Z",
		color,
	)
	a.poli([(x + w * 0.35, y + h * 0.15), (x + w * 0.49, y + h * 0.15), (x + w * 0.49, y + h * 0.4), (x + w * 0.27, y + h * 0.4)], "#ddd2ae")
	a.poli([(x + w * 0.52, y + h * 0.15), (x + w * 0.66, y + h * 0.15), (x + w * 0.74, y + h * 0.4), (x + w * 0.52, y + h * 0.4)], "#ddd2ae")
	for rx in (0.2, 0.8):
		a.circ(x + w * rx, y + h * 0.78, h * 0.2, "#1b1b1b")
		a.circ(x + w * rx, y + h * 0.78, h * 0.09, "#b8b3a2")


def tiras(a, txt, y, alto, tinta, n=8, sueltas=(2, 5)):
	"""Tiritas para arrancar con el teléfono, verticales. Faltan algunas."""
	w = a.w / n
	for i in range(n):
		x = i * w
		if i in sueltas:
			continue
		a.linea(x, y, x, y + alto, tinta, 0.35, 0.6)
		a.add(f'<g transform="translate({_n(x + w * 0.68)} {_n(y + alto - 2)}) rotate(-90)">')
		a.texto(txt, 0, 0, w * 0.5, tinta, fuente=MAQUINA, ancla="i", ancho_max=alto - 4)
		a.add("</g>")


def recortar_tiras(a, y, n=8, sueltas=(2, 5)):
	"""Las tiras arrancadas dejan un hueco en el papel."""
	w = a.w / n
	puntos = [(0, 0), (a.w, 0), (a.w, a.h)]
	for i in reversed(range(n)):
		x = i * w
		if i in sueltas:
			puntos += [(x + w, a.h), (x + w, y + 1.5), (x, y + 1.5), (x, a.h)]
		else:
			puntos += [(x + w, a.h), (x + 0.3, a.h)]
	puntos.append((0, a.h))
	a.borde = "M" + " L".join(f"{_n(px)} {_n(py)}" for px, py in puntos) + " Z"
	a.defs[0] = f'<clipPath id="papel"><path d="{a.borde}"/></clipPath>'


# ---------------------------------------------------------------------------
# Los afiches.

def kilmes():
	a = Afiche("kilmes", 740, 1000, "#e3d8b6", rotura=3)
	azul = "#3f5a78"
	# Rayos de sol detrás de la botella.
	for i in range(9):
		t = math.radians(-80 + i * 20)
		a.poli([(250, 820), (250 + math.cos(t - 0.06) * 600, 820 - abs(math.sin(t - 0.06)) * 600), (250 + math.cos(t + 0.06) * 600, 820 - abs(math.sin(t + 0.06)) * 600)], "#efe5c6")
	a.rect(0, 0, 740, 300, azul)
	a.rect(0, 300, 740, 14, "#c9a54e")
	a.texto("KILMES", 370, 215, 190, "#f1e6c4", peso=6, sesgo=-8, esp=6)
	a.texto("CERVEZA  ·  DESDE 1890", 370, 270, 30, "#c9a54e", esp=4)
	botella_cerveza(a, 230, 360, 560, etiqueta="#efe5c6", letra=azul)
	a.texto("La cerveza\ndel amigo", 560, 470, 62, azul, peso=1.5, interlinea=1.05)
	a.rect(430, 600, 260, 4, azul)
	a.texto("Retornable 1 L", 560, 660, 40, "#5a4a32")
	a.circ(560, 770, 92, "#a2463a")
	a.texto("$ 2,80", 560, 790, 50, "#f6ead0", peso=1.6)
	a.rect(0, 930, 740, 70, "#2c2620")
	a.texto("BEBER CON MODERACIÓN. PROHIBIDA SU VENTA A MENORES DE 18 AÑOS.", 420, 975, 22, "#e3d8b6", ancho_max=560)
	a.gastar()
	a.guardar()


def fernet():
	a = Afiche("fernet", 560, 780, "#2b2a25", sol=0.1)
	a.add('<rect x="22" y="22" width="516" height="736" fill="none" stroke="#9c8b55" stroke-width="3"/>')
	a.texto("FERNET", 280, 120, 88, "#d8cda2", peso=2, esp=10)
	a.texto("BRANCO", 280, 205, 88, "#c94a3a", peso=2.5, esp=10)
	a.rect(150, 232, 260, 3, "#9c8b55")
	# Vaso con hielo y espuma, al lado de la botella.
	a.path("M330 470 L460 470 L448 690 L342 690 Z", "#3b1f16")
	a.path("M330 470 L460 470 L457 515 L333 515 Z", "#c9a88a")
	a.rect(355, 540, 40, 36, "#d7e2e2", 0.35, rx=4)
	a.rect(398, 590, 40, 36, "#d7e2e2", 0.3, rx=4)
	a.add('<path d="M330 470 L460 470 L448 690 L342 690 Z" fill="none" stroke="#e6e0cc" stroke-width="3" opacity="0.6"/>')
	botella_fernet(a, 200, 290, 420)
	a.texto("con Cola Pampa, como manda Córdoba", 280, 268, 30, "#c3b88f", ancho_max=440)
	a.rect(60, 715, 440, 3, "#9c8b55", 0.6)
	a.texto("750 cc", 150, 750, 30, "#9c8b55")
	a.texto("$ 14,50", 400, 752, 42, "#e9dfb8", peso=1.2)
	a.gastar(granos=160)
	a.guardar()


def manaus():
	a = Afiche("manaus", 840, 580, "#ddcfa5", rotura=3)
	rojo = "#a8473a"
	a.rect(0, 0, 840, 170, rojo)
	a.texto("MANÁUS", 270, 135, 130, "#f3e2bc", peso=5, sesgo=-10, esp=4, ancho_max=440)
	a.texto("la gaseosa de la mesa larga", 270, 230, 40, "#5c3a30", ancho_max=440)
	# Cuatro sabores en fila.
	for i, (liq, tap, et) in enumerate([("#3a1c12", rojo, rojo), ("#d77a1e", "#d77a1e", "#e19a3a"), ("#b9c95a", "#4f8a3a", "#4f8a3a"), ("#e8a08a", "#c9574a", "#d98a6a")]):
		botella_gaseosa(a, 700 + (i - 1.5) * 56, 110 + (i % 2) * 18, 390, liq, tap, et)
	a.texto("Cola  ·  Naranja  ·  Lima-limón  ·  Pomelo", 270, 300, 30, "#4e3e2c", ancho_max=440)
	a.rect(50, 350, 440, 3, "#5c3a30", 0.5)
	a.texto("Retornable 2,25 L", 270, 420, 44, "#4e3e2c")
	a.rect(120, 450, 300, 92, rojo, rx=6)
	a.texto("$ 1,90", 270, 517, 66, "#f3e2bc", peso=2)
	a.gastar()
	a.guardar()


def playadita():
	a = Afiche("playadita", 520, 720, "#cfd2a8", sol=0.2)
	verde = "#36622f"
	a.texto("Yerba mate", 260, 78, 38, "#4b5a2d")
	a.texto("PLAYADITA", 260, 160, 92, verde, peso=3, ancho_max=470)
	a.add('<ellipse cx="260" cy="440" rx="210" ry="40" fill="#b9bd8e"/>')
	paquete_yerba(a, 175, 230, 170, 230)
	mate(a, 370, 300, 150)
	a.texto("Suave desde el primer mate", 260, 525, 34, "#4b5a2d", ancho_max=460)
	a.texto("Ahora con menos palo*", 260, 580, 38, "#7a3a2a", peso=1)
	a.rect(120, 610, 280, 70, verde, rx=6)
	a.texto("1 kg  $ 5,20", 260, 658, 40, "#eef0d0", peso=1.2)
	a.texto("*que el año pasado", 500, 706, 18, "#3e3e26", ancla="d")
	a.gastar()
	a.guardar()


def marlburro():
	a = Afiche("marlburro", 580, 820, "#e3ddcb")
	rojo = "#b4463a"
	a.poli([(0, 0), (580, 0), (580, 200), (290, 300), (0, 200)], rojo)
	a.texto("MARLBURRO", 290, 150, 92, "#efe6cf", peso=3, ancho_max=520)
	# Campo abierto: horizonte, alambrado, sol bajo.
	a.circ(440, 470, 60, "#e5b35a", 0.8)
	a.rect(0, 470, 580, 120, "#c9b88a")
	a.rect(0, 470, 580, 6, "#8f7a4a")
	for i in range(9):
		a.rect(20 + i * 66, 440, 5, 60, "#5a4a32")
	a.linea(0, 455, 580, 455, "#5a4a32", 1.5)
	a.linea(0, 475, 580, 475, "#5a4a32", 1.5)
	paquete_cigarrillos(a, 170, 370, 150, 210)
	a.texto("El sabor del\ncampo abierto", 410, 380, 40, "#86281e", peso=1, interlinea=1.05)
	a.rect(0, 690, 580, 130, "#2a2724")
	a.texto("EL FUMAR ES PERJUDICIAL\nPARA LA SALUD", 290, 742, 36, "#e1dccb", peso=0.6, ancho_max=520)
	a.texto("Ley 23.344", 290, 800, 20, "#9c958a")
	a.gastar()
	a.guardar()


def no_se_fia():
	a = Afiche("no_se_fia", 500, 300, "#ece6d2", px=384, sol=0.06)
	a.add('<rect x="14" y="14" width="472" height="272" fill="none" stroke="#a2281e" stroke-width="5"/>')
	a.texto("HOY NO SE FÍA", 250, 120, 82, "#a2281e", peso=3, ancho_max=440)
	a.texto("MAÑANA SÍ", 250, 205, 82, "#a2281e", peso=3)
	a.texto("La Gerencia", 470, 262, 30, "#3c3a52", fuente=MAQUINA, ancla="d")
	a.gastar(granos=120, pliegue=False)
	a.guardar()


def bustamante():
	a = Afiche("bustamante", 300, 130, "#87a6b7", px=256, recto=True, sol=0.2)
	a.rect(0, 0, 90, 130, "#2e4a5c")
	a.texto("B", 45, 98, 92, "#f2eee0", peso=3)
	a.texto("BUSTAMANTE", 195, 62, 44, "#f2eee0", peso=1.5, ancho_max=196)
	a.texto("2007", 195, 96, 30, "#2e4a5c", peso=1)
	a.texto("Intendente · Orden y trabajo", 195, 120, 15, "#2e4a5c", ancho_max=196)
	a.gastar(granos=60, pliegue=False)
	a.guardar()


def camionero():
	a = Afiche("camionero", 2600, 340, "#e3d6a8", rotura=1, px=1024, sol=0.2)
	azul = "#4d7a8a"
	for y in (12, 288):
		a.rect(0, y, 2600, 40, azul)
	for i in range(26):
		a.poli([(i * 100 + 10, 12), (i * 100 + 50, 12), (i * 100 + 30, 52)], "#e3d6a8", 0.35)
	camion(a, 80, 110, 300, azul)
	camion(a, 2220, 110, 300, "#a2463a")
	a.texto("¡ FELIZ DÍA DEL CAMIONERO !", 1300, 190, 120, "#a2463a", peso=4, ancho_max=1600)
	a.texto("15 de diciembre  ·  YPN saluda a los muchachos de la ruta", 1300, 262, 52, "#4a4536", ancho_max=1500)
	a.gastar(granos=500)
	a.guardar()


def pampa():
	# Cartel institucional de la estación: el isologo YPN de la época, azul con filete amarillo.
	a = Afiche("pampa", 1661, 483, "#123f7a", px=768, recto=True, sol=0.12)
	a.rect(0, 0, 1661, 34, "#f2c230")
	a.rect(0, 449, 1661, 34, "#f2c230")
	a.rect(90, 90, 420, 300, "#f5f3ea")
	a.rect(110, 110, 380, 260, "#123f7a")
	a.rect(110, 300, 380, 22, "#f2c230")
	a.texto("YPN", 300, 255, 170, "#f5f3ea", peso=6, esp=10)
	a.texto("LLENO", 1060, 240, 200, "#f5f3ea", peso=6, esp=24)
	a.texto("YACIMIENTOS PETROLÍFEROS NACIONALES  ·  RUTA 8  ·  KM 662", 1060, 360, 44, "#f2c230", esp=3, ancho_max=1000)
	a.gastar(granos=300, pliegue=False)
	a.guardar()


def promo_cafe():
	a = Afiche("promo_cafe", 978, 1383, "#e8d6a0", recto=True, sol=0.14)
	rojo = "#a23725"
	a.rect(0, 0, 978, 360, rojo)
	a.texto("PROMO", 489, 250, 230, "#fff0ce", peso=7, esp=10)
	a.texto("café + 2 medialunas", 489, 325, 48, "#f1c98a", ancho_max=800)
	a.circ(489, 690, 270, "#d9b77a")
	taza(a, 470, 590, 220)
	medialuna(a, 250, 900, 200)
	medialuna(a, 720, 905, 190)
	a.texto("CAFÉ", 489, 1080, 160, "#4b2312", peso=5, esp=8)
	a.rect(200, 1130, 578, 190, rojo, rx=12)
	a.texto("$ 2,50", 489, 1265, 140, "#fff0ce", peso=4)
	a.texto("Todos los días  ·  las 24 hs", 489, 1365, 34, "#6c311d")
	a.gastar(granos=400, pliegue=False)
	a.guardar()


def calendario():
	a = Afiche("calendario", 821, 1132, "#e2d8b2", recto=True, sol=0.12)
	azul = "#32566b"
	a.rect(0, 0, 821, 330, azul)
	cubierta(a, 150, 165, 120)
	a.texto("GOMERÍA", 520, 135, 96, "#fff1bd", peso=3, esp=4)
	a.texto("EL CRUCE", 520, 230, 96, "#fff1bd", peso=3, esp=4)
	a.texto("Ruta 8 km 661  ·  Tito", 520, 290, 32, "#c7d3d6")
	a.texto("NOVIEMBRE  2006", 410, 410, 64, "#7b231b", peso=2, esp=4)
	cols = 7
	cw, x0, y0, rh = 104, 46, 470, 108
	for i, d in enumerate("LMMJVSD"):
		a.texto(d, x0 + cw * (i + 0.5), y0, 34, "#7b231b" if i == 6 else "#493a2e", peso=0.8)
	a.rect(30, y0 + 16, 761, 3, "#493a2e", 0.5)
	for dia in range(1, 31):
		k = dia + 1  # el 1 cae miércoles
		fila, col = divmod(k, cols)
		x, y = x0 + cw * (col + 0.5), y0 + 90 + fila * rh
		color = "#7b231b" if col == 6 else "#493a2e"
		if dia == 14:
			a.add(f'<circle cx="{_n(x)}" cy="{_n(y - 22)}" r="44" fill="none" stroke="#2a4b8a" stroke-width="3" opacity="0.8"/>')
		a.texto(str(dia), x, y, 56, color)
	a.texto("Cubiertas · Llantas · Alineación · Balanceo", 410, 1110, 32, azul, ancho_max=760)
	a.gastar(granos=300, pliegue=False)
	a.guardar()


def pulgas():
	a = Afiche("pulgas", 520, 740, "#2e3944", rotura=2, sol=0.08)
	amarillo = "#e6c650"
	a.texto("LAS PULGAS", 260, 104, 92, amarillo, peso=3, ancho_max=470)
	a.texto("en vivo", 260, 150, 36, "#d9d2b8", fuente=MAQUINA)
	a.trama(30, 175, 460, 320, foto_pulgas, "#1c232a", "#c9b46a", paso=6.0, contraste=1.05)
	a.add('<rect x="30" y="175" width="460" height="320" fill="none" stroke="#e6c650" stroke-width="4"/>')
	a.texto("Polideportivo Municipal", 260, 555, 38, "#d9d2b8", ancho_max=460)
	a.texto("sábado 2 de diciembre  ·  22 hs", 260, 600, 32, amarillo, ancho_max=460)
	a.rect(30, 625, 460, 2, "#d9d2b8", 0.4)
	a.texto("Anticipadas $ 12 en Disquería El Surco", 260, 668, 26, "#d9d2b8", ancho_max=460)
	a.texto("En puerta $ 15", 260, 708, 26, amarillo)
	a.gastar(granos=220)
	a.guardar()


def patricios():
	a = Afiche("patricios", 640, 900, "#7a4038", rotura=1, sol=0.1)
	crema = "#ead9b4"
	a.trama(0, 0, 640, 520, foto_patricios, "#2a1512", "#d58a5a", paso=8.0, angulo=15, contraste=1.0)
	a.rect(0, 500, 640, 400, "#7a4038")
	a.texto("LOS PATRICIOS", 320, 590, 82, crema, peso=3, ancho_max=590)
	a.texto("REDONDITOS DE RICOTA", 320, 650, 50, crema, peso=1.5, ancho_max=590)
	a.texto("en Córdoba", 320, 700, 38, "#e6b65a", fuente=MAQUINA)
	a.rect(40, 725, 560, 64, "#5b302a")
	a.texto("Estadio Único  ·  sábado 25/11", 320, 770, 36, crema, ancho_max=540)
	a.texto("Campo $ 58  ·  Platea $ 85", 320, 830, 28, crema, ancho_max=540)
	a.texto("PROHIBIDO INGRESAR CON PIROTECNIA", 320, 875, 26, "#e6b65a", ancho_max=560)
	a.gastar(granos=300)
	a.guardar()


def callejeritos():
	a = Afiche("callejeritos", 460, 640, "#c9c3ae", sol=0.18)
	a.texto("CALLEJERITOS", 230, 92, 78, "#2d2d33", peso=3, ancho_max=420)
	a.texto("Club Social y Deportivo Km 662", 230, 140, 28, "#202026", ancho_max=420)
	a.texto("viernes 10  ·  23 hs", 230, 180, 30, "#a2281e", peso=0.8)
	a.trama(30, 205, 400, 280, foto_callejeritos, "#26262c", "#c9c3ae", paso=5.6, angulo=45, contraste=1.1)
	a.texto("Entrada $ 8  ·  menores con DNI", 230, 535, 26, "#202026", ancho_max=420)
	a.texto("Teloneros: Los del Fondo", 230, 580, 26, "#202026", fuente=MAQUINA, ancho_max=400)
	a.gastar(granos=200, fotocopia=True)
	a.guardar()


def suspendido():
	a = Afiche("suspendido", 480, 90, "#ece7d6", px=256, recto=True, sol=0.05)
	a.texto("SUSPENDIDO", 240, 68, 64, "#b0281e", peso=2.5, esp=4, ancho_max=440)
	a.gastar(granos=40, pliegue=False)
	a.guardar()


def changas():
	a = Afiche("changas", 320, 420, "#e7e3d5", px=384, sol=0.06)
	a.texto("SE HACEN", 160, 52, 44, "#1f1f1f", fuente=MAQUINA, peso=0.8)
	a.texto("CHANGAS", 160, 95, 44, "#1f1f1f", fuente=MAQUINA, peso=0.8)
	a.texto(
		"Albañilería, pintura,\nalambrados y cercos.\nTrabajos en el campo.\nPrecios para jubilados.",
		160, 160, 19, "#2f2f2f", fuente=MAQUINA, interlinea=1.3)
	a.texto("Preguntar por Ramón", 160, 292, 17, "#2f2f2f", fuente=MAQUINA)
	a.rect(0, 322, 320, 1.2, "#2f2f2f", 0.5)
	tiras(a, "15-418-2207", 324, 96, "#2f2f2f", n=7, sueltas=(1, 4))
	recortar_tiras(a, 324, n=7, sueltas=(1, 4))
	a.gastar(granos=180, pliegue=False, fotocopia=True)
	a.guardar()


def se_busca():
	a = Afiche("se_busca", 360, 480, "#d9d5c7", px=384, sol=0.04)
	a.texto("SE BUSCA", 180, 66, 60, "#151515", fuente=MAQUINA, peso=1.5)
	a.trama(110, 88, 140, 170, foto_chica, "#141414", "#a9a69c", paso=3.6, angulo=30, contraste=1.2, ruido=0.3)
	a.texto(
		"Romina Soledad A., 19 años.\nVista por última vez el 3/8\nen la parada de la Ruta 8,\nkm 655. Pelo largo oscuro,\ncampera de jean.",
		24, 290, 19, "#262626", fuente=MAQUINA, ancla="i", interlinea=1.28)
	a.texto("Cualquier dato: 15-405-1188", 180, 440, 20, "#151515", fuente=MAQUINA, peso=0.5)
	a.texto("o en la Comisaría", 180, 465, 17, "#262626", fuente=MAQUINA)
	a.gastar(granos=420, pliegue=True, fotocopia=True)
	a.guardar()


def falcon():
	a = Afiche("falcon", 340, 420, "#e2d7b3", rotura=2, px=384, sol=0.1)
	azul = "#283b5a"
	a.texto("VENDO", 170, 62, 58, azul, peso=2)
	a.texto("FALCON 81", 170, 118, 54, azul, peso=2)
	auto(a, 40, 136, 260, "#3a4f6e")
	a.texto("Motor 3.0 nafta / GNC\nPapeles al día · 2 dueños", 170, 248, 22, "#3b3a33", fuente=MAQUINA, interlinea=1.3)
	a.texto("$ 4.500", 170, 316, 44, "#a2281e", peso=1.5)
	a.texto("o permuto", 170, 345, 24, "#3b3a33", fuente=MAQUINA)
	a.texto("15-473-2210", 170, 394, 34, azul, peso=1)
	a.gastar(granos=180)
	a.guardar()


def damas():
	a = Afiche("damas", 500, 700, "#d79aa8", rotura=3, sol=0.22)
	violeta = "#4e2a5c"
	# Bola de espejos.
	a.circ(250, 210, 80, "#e9c8d0")
	for i in range(-4, 5):
		a.linea(170, 210 + i * 17, 330, 210 + i * 17, violeta, 1.4, 0.35)
		a.linea(250 + i * 17, 130, 250 + i * 17, 290, violeta, 1.4, 0.35)
	a.linea(250, 92, 250, 130, violeta, 3)
	for i in range(10):
		t = i / 10 * math.tau
		a.linea(250 + math.cos(t) * 100, 210 + math.sin(t) * 100, 250 + math.cos(t) * 140, 210 + math.sin(t) * 140, "#f6e9a0", 4, 0.8)
	a.texto("GRAN BAILE", 250, 70, 56, violeta, peso=2, esp=4)
	a.texto("DAMAS", 250, 395, 92, "#f6e9a0", peso=3, sesgo=-8)
	a.texto("GRATAROLA", 250, 470, 80, "#f6e9a0", peso=3, sesgo=-8, ancho_max=460)
	a.texto("Club Social y Deportivo Km 662", 250, 525, 28, violeta, ancho_max=440)
	a.texto("sábado 18  ·  23 hs", 250, 565, 30, violeta, peso=0.8)
	a.rect(40, 590, 420, 80, violeta, rx=8)
	a.texto("Damas gratis hasta la 1", 250, 625, 28, "#f6e9a0", ancho_max=400)
	a.texto("Caballeros $ 6", 250, 658, 24, "#f6e9a0")
	a.gastar(granos=260)
	a.guardar()


# ---------------------------------------------------------------------------
# «Ahora no»: placas de la tele, la foto del paredón, el volante, el sobre y las cinco copias.
# Todo en vector plano. Las fotos son de una réflex vieja con rollo de 800: grano, poco foco y, de noche,
# movidas. Ninguna cara es de nadie: son manchas.

def _gris(color):
	"""El mismo color pasado por la fotocopiadora."""
	r, g, b = (int(color[i:i + 2], 16) for i in (1, 3, 5))
	v = int(0.3 * r + 0.59 * g + 0.11 * b)
	v = max(0, min(255, int((v - 128) * 1.35 + 128)))
	return f"#{v:02x}{v:02x}{v:02x}"


def _elipse(a, x, y, rx, ry, color, op=1.0):
	a.add(f'<ellipse cx="{_n(x)}" cy="{_n(y)}" rx="{_n(rx)}" ry="{_n(ry)}" fill="{color}"{_op(op)}/>')


def _degrade(a, x, y, w, h, arriba, abajo, op=1.0):
	"""Rectángulo con degradé de arriba abajo."""
	clave = f"d{len(a.defs)}"
	a.defs.append(f'<linearGradient id="{clave}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{arriba}"/><stop offset="1" stop-color="{abajo}"/></linearGradient>')
	a.rect(x, y, w, h, f"url(#{clave})", op)


def _halo(a, x, y, r, color, fuerza=0.8):
	"""Mancha de luz que se pierde hacia afuera."""
	clave = f"h{len(a.defs)}"
	a.defs.append(f'<radialGradient id="{clave}" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="{color}" stop-opacity="{fuerza:.2f}"/><stop offset="1" stop-color="{color}" stop-opacity="0"/></radialGradient>')
	a.add(f'<circle cx="{_n(x)}" cy="{_n(y)}" r="{_n(r)}" fill="url(#{clave})"/>')


def _grano(a, n, oscuro=0.16, claro=0.12, tam=0.5):
	"""Grano del rollo de 800."""
	r = a.rng
	d_os, d_cl = [], []
	for _ in range(n):
		x, y = r.uniform(0, a.w), r.uniform(0, a.h)
		t = r.uniform(0.5, 1.4) * tam
		(d_os if r.random() < 0.5 else d_cl).append(f"M{_n(x)} {_n(y)}h{_n(t)}v{_n(t)}h{_n(-t)}Z")
	a.path("".join(d_os), "#0c0c0e", oscuro)
	a.path("".join(d_cl), "#f6efe0", claro)


def _vineta(a, fuerza=0.5, color="#050507"):
	clave = f"v{len(a.defs)}"
	a.defs.append(f'<radialGradient id="{clave}" cx="0.5" cy="0.5" r="0.75"><stop offset="0.55" stop-color="{color}" stop-opacity="0"/><stop offset="1" stop-color="{color}" stop-opacity="{fuerza:.2f}"/></radialGradient>')
	a.rect(0, 0, a.w, a.h, f"url(#{clave})")


def _persona(a, x, pie, alto, ropa, pantalon, pelo, piel="#b58a68", op=1.0, espaldas=True, inclina=0.0, brazos="caidos"):
	"""Una figura de pie. `x` es el eje, `pie` el piso. De espaldas no tiene cara; `inclina` la vuelca."""
	c = alto * 0.07
	hombro = alto * 0.13
	cuello = pie - alto + c * 2.1
	cadera = pie - alto * 0.47
	dx = inclina * alto * 0.12
	# Piernas.
	a.poli([(x - hombro * 0.8, cadera), (x - hombro * 0.05, cadera), (x - hombro * 0.25, pie), (x - hombro * 0.85, pie)], pantalon, op)
	a.poli([(x + hombro * 0.05, cadera), (x + hombro * 0.8, cadera), (x + hombro * 0.9, pie), (x + hombro * 0.3, pie)], pantalon, op)
	# Torso.
	a.poli([(x + dx - hombro, cuello + c * 0.5), (x + dx + hombro, cuello + c * 0.5), (x + hombro * 0.85, cadera + c * 0.3), (x - hombro * 0.85, cadera + c * 0.3)], ropa, op)
	# Brazos.
	if brazos == "caidos":
		for s in (-1, 1):
			a.poli([(x + dx + s * hombro, cuello + c * 0.6), (x + dx + s * hombro * 1.35, cuello + c), (x + s * hombro * 1.3, cadera + c * 0.6), (x + s * hombro * 0.95, cadera + c * 0.4)], ropa, op)
	elif brazos == "adelante":
		a.poli([(x + dx + hombro, cuello + c * 0.6), (x + dx + hombro * 2.6, cuello + c * 2.6), (x + dx + hombro * 2.5, cuello + c * 3.3), (x + dx + hombro * 0.8, cuello + c * 1.8)], ropa, op)
		a.poli([(x + dx - hombro, cuello + c * 0.6), (x + dx - hombro * 1.3, cuello + c), (x - hombro * 1.2, cadera + c * 0.4), (x - hombro * 0.9, cadera + c * 0.3)], ropa, op)
	# Cuello y cabeza.
	a.rect(x + dx - c * 0.35, cuello - c * 0.5, c * 0.7, c * 1.1, piel, op)
	_elipse(a, x + dx, cuello - c * 1.1, c * 0.82, c, pelo if espaldas else piel, op)
	if not espaldas:
		_elipse(a, x + dx, cuello - c * 1.55, c * 0.86, c * 0.6, pelo, op)


def _perro_grande(a, x, pie, largo, color="#0e0e10", op=1.0):
	"""Chiquito: grande y negro, de costado, al trote."""
	alto = largo * 0.62
	_elipse(a, x, pie - alto * 0.62, largo * 0.42, alto * 0.24, color, op)
	_elipse(a, x + largo * 0.42, pie - alto * 0.84, largo * 0.14, alto * 0.16, color, op)
	a.poli([(x + largo * 0.5, pie - alto * 0.82), (x + largo * 0.66, pie - alto * 0.76), (x + largo * 0.5, pie - alto * 0.68)], color, op)
	a.poli([(x + largo * 0.36, pie - alto), (x + largo * 0.42, pie - alto * 1.12), (x + largo * 0.46, pie - alto * 0.96)], color, op)
	for px, corr in ((-0.3, -0.08), (-0.2, 0.1), (0.22, -0.1), (0.32, 0.08)):
		a.linea(x + largo * px, pie - alto * 0.5, x + largo * (px + corr), pie, color, largo * 0.07, op)
	a.linea(x - largo * 0.4, pie - alto * 0.7, x - largo * 0.6, pie - alto * 0.95, color, largo * 0.05, op)


def _paredon(a, x0, y0, w, h, gris=False):
	"""La foto del paredón dentro de la caja (x0, y0, w, h): enero, sol de frente, el tajamar atrás.
	Una chica sentada en el paredón de piedra, las piernas colgando, la mochila bordó al lado."""
	c = _gris if gris else (lambda v: v)
	r = random.Random("paredon")
	recorte = f"r{len(a.defs)}"
	a.defs.append(f'<clipPath id="{recorte}"><rect x="{_n(x0)}" y="{_n(y0)}" width="{_n(w)}" height="{_n(h)}"/></clipPath>')
	cierre = a.grupo(f'<g clip-path="url(#{recorte})">')
	X = lambda u: x0 + u * w / 150.0
	Y = lambda v: y0 + v * h / 100.0
	k = w / 150.0
	# Cielo, la otra orilla con sus talas y el agua baja.
	_degrade(a, x0, y0, w, h * 0.36, c("#a9cde6"), c("#dbe6dc"))
	for i in range(11):
		u = -4 + i * 15 + r.uniform(-3, 3)
		_elipse(a, X(u), Y(33 + r.uniform(-1, 1)), 9 * k, r.uniform(3.5, 6) * h / 100, c("#4f6b3c" if i % 2 else "#5c7a45"))
	a.rect(x0, Y(34), w, h * 0.05, c("#6f7f4a"))
	_degrade(a, x0, Y(38), w, h * 0.26, c("#8fb1b0"), c("#5f8a8c"))
	for i in range(9):
		u = r.uniform(4, 140)
		v = r.uniform(41, 60)
		a.linea(X(u), Y(v), X(u + r.uniform(6, 16)), Y(v), c("#e3efe6"), 0.5 * k, 0.6)
	# El paredón: piedra bola tomada con cal, visto un poco de arriba.
	a.poli([(x0, Y(61)), (x0 + w, Y(57)), (x0 + w, y0 + h), (x0, y0 + h)], c("#8d8676"))
	a.poli([(x0, Y(61)), (x0 + w, Y(57)), (x0 + w, Y(63)), (x0, Y(67))], c("#b3ab97"))
	for fila in range(5):
		u = -6 + (fila % 2) * 7
		while u < 150:
			ancho = r.uniform(10, 17)
			v = 69 + fila * 7 + r.uniform(-1, 1) - u * 0.027
			_elipse(a, X(u + ancho / 2), Y(v), ancho * 0.46 * k, 3.1 * h / 100, c(r.choice(["#77705f", "#847b68", "#6c6658", "#928a76"])))
			u += ancho
	# La mochila bordó, apoyada a su derecha.
	a.rect(X(98), Y(41), 13 * k, 19 * h / 100, c("#6e1f2b"), rx=2.4 * k)
	a.rect(X(100.5), Y(49), 8 * k, 8 * h / 100, c("#5a1822"), rx=1.5 * k)
	# Ella: piernas colgando hacia la cámara, campera de jean, el pañuelo, el pelo suelto.
	jean, campera, piel, pelo = c("#3f5878"), c("#5f7fa6"), c("#d7a987"), c("#2a1d18")
	for s in (-1, 1):
		a.poli([(X(76 + s * 5.2), Y(66)), (X(76 + s * 9.8), Y(66)), (X(76 + s * 9.2), Y(80)), (X(76 + s * 5.6), Y(80))], c("#34496a"))
		a.rect(X(76 + s * 7.4 - 2.6), Y(79), 5.2 * k, 4.2 * h / 100, c("#e8e3d6"), rx=1 * k)
		a.poli([(X(76 + s * 2.5), Y(57)), (X(76 + s * 11.5), Y(57)), (X(76 + s * 11), Y(67.5)), (X(76 + s * 4), Y(67.5))], jean)
		_elipse(a, X(76 + s * 7.5), Y(67), 3.6 * k, 2.4 * h / 100, c("#4a668c"))
	a.poli([(X(64), Y(34)), (X(88), Y(34)), (X(90), Y(61)), (X(62), Y(61))], campera)
	a.poli([(X(71), Y(34)), (X(81), Y(34)), (X(79), Y(52)), (X(73), Y(52))], c("#efe9dc"))
	for s in (-1, 1):
		a.poli([(X(76 + s * 12), Y(35)), (X(76 + s * 17), Y(38)), (X(76 + s * 19.5), Y(59)), (X(76 + s * 14), Y(60))], campera)
		_elipse(a, X(76 + s * 17), Y(61), 2.8 * k, 2.1 * h / 100, piel)
	_elipse(a, X(76), Y(21), 9.5 * k, 13 * h / 100, pelo)
	a.poli([(X(67), Y(22)), (X(85), Y(22)), (X(88), Y(44)), (X(64), Y(44))], pelo)
	a.rect(X(73.2), Y(28), 5.6 * k, 7 * h / 100, piel)
	_elipse(a, X(76), Y(22.5), 6.2 * k, 8.6 * h / 100, piel)
	_elipse(a, X(76), Y(15.5), 6.6 * k, 4.6 * h / 100, pelo)
	# Entrecierra los ojos por el sol: dos rayas y la sombra de la frente.
	for s in (-1, 1):
		a.linea(X(76 + s * 2.8 - 1.3), Y(22.3), X(76 + s * 2.8 + 1.3), Y(22), c("#3a2a22"), 0.6 * k)
	a.linea(X(74.4), Y(27.6), X(77.8), Y(27.3), c("#8a4a3e"), 0.6 * k)
	a.poli([(X(70), Y(32.5)), (X(82), Y(32.5)), (X(80), Y(37.5)), (X(72), Y(37.5))], c("#b8443a"))
	a.poli([(X(74), Y(37)), (X(78), Y(37)), (X(76.5), Y(42))], c("#a23a32"))
	# El sol de frente lava todo un poco.
	a.rect(x0, y0, w, h, c("#fff3cf"), 0.1)
	a.add(cierre)


def foto_paredon():
	"""La foto que pasa el noticiero y que va en el volante: se la sacó Nico, en enero."""
	a = Afiche("foto_paredon", 150, 100, "#d8d6c8", px=384, sol=0.0, recto=True)
	_paredon(a, 0, 0, 150, 100)
	a.texto("14  1  '06", 138, 94, 5, "#f08a2a", ancla="d", peso=0.25, op=0.85)
	_grano(a, 520, 0.1, 0.1)
	_vineta(a, 0.22)
	a.guardar()


def _pantalla(nombre):
	return Afiche(nombre, 320, 240, "#0d1420", px=256, sol=0.0, recto=True)


def _zocalo(a, arriba, titulo, color="#b3161c"):
	"""El zócalo del noticiero: una línea chica y el título en una o dos líneas."""
	a.rect(0, 168, 320, 60, color)
	a.rect(0, 168, 320, 3, "#f1ede2")
	a.rect(0, 228, 320, 12, "#101823")
	a.texto(arriba, 14, 185, 13, "#ffd9a8", ancla="i", peso=0.3, esp=1.2)
	lineas = titulo.split("\n")
	tam = 22 if len(lineas) == 1 else 17
	a.texto(titulo, 14, 207 if len(lineas) == 1 else 202, tam, "#ffffff", ancla="i", peso=0.9, ancho_max=294, interlinea=1.05)
	a.texto("CANAL 4 DEL SUR", 306, 237, 8, "#9fb4c8", ancla="d", esp=0.8)


def _mosca(a):
	"""El logo del canal en la esquina."""
	a.circ(292, 24, 13, "#17377f")
	a.circ(292, 24, 13, "#f1ede2", 0.14)
	a.texto("4", 292, 31, 20, "#f1ede2", peso=1.2)


def tele_canal():
	a = _pantalla("tele_canal")
	_degrade(a, 0, 0, 320, 240, "#1d3f7a", "#0d1a33")
	for i in range(7):
		a.linea(-20 + i * 60, 240, 60 + i * 60, 0, "#2d5aa5", 14, 0.25)
	a.circ(160, 96, 50, "#f1ede2")
	a.circ(160, 96, 44, "#17377f")
	a.texto("4", 160, 120, 70, "#f1ede2", peso=3)
	a.texto("CANAL 4 DEL SUR", 160, 178, 26, "#f1ede2", peso=1, esp=1.5)
	a.texto("RÍO CUARTO", 160, 200, 16, "#f0b21e", peso=0.5, esp=3)
	a.rect(0, 216, 320, 24, "#0a1220")
	a.texto("NOTICIERO · EDICIÓN CENTRAL", 160, 233, 12, "#c9d4e2", esp=1.5)
	a.guardar(canto=False)


def tele_pronostico():
	a = _pantalla("tele_pronostico")
	_degrade(a, 0, 0, 320, 240, "#27496e", "#101c2e")
	# La provincia, a mano alzada, con el sur marcado.
	prov = [(120, 22), (176, 18), (196, 44), (190, 78), (204, 110), (186, 150), (150, 160), (122, 138), (112, 96), (104, 56)]
	a.poli(prov, "#3d6a52")
	a.poli([(116, 112), (203, 112), (186, 150), (150, 160), (122, 138)], "#d9772a")
	a.circ(150, 132, 3.2, "#fff4d6")
	a.texto("Río Cuarto", 158, 128, 9, "#fff4d6", ancla="i")
	a.circ(152, 60, 2.6, "#fff4d6")
	a.texto("Córdoba", 158, 63, 9, "#fff4d6", ancla="i")
	# Nube y rayo.
	for x, y, rr in ((236, 62, 17), (256, 54, 21), (276, 64, 16), (254, 70, 22)):
		a.circ(x, y, rr, "#c9d2dc")
	a.rect(226, 66, 62, 16, "#c9d2dc", rx=7)
	a.poli([(258, 84), (244, 112), (256, 112), (248, 138), (272, 104), (260, 104), (268, 84)], "#f0c21e")
	for i in range(5):
		a.linea(230 + i * 12, 92, 224 + i * 12, 106, "#9fc2e0", 1.6, 0.8)
	_zocalo(a, "SERVICIO METEOROLÓGICO", "ALERTA POR TORMENTAS FUERTES\nPARA EL SUR DE CÓRDOBA", "#c2861a")
	_mosca(a)
	a.guardar(canto=False)


def tele_buscan():
	a = _pantalla("tele_buscan")
	_degrade(a, 0, 0, 320, 240, "#2a1418", "#0f0a0e")
	a.rect(52, 14, 216, 146, "#f1ede2")
	_paredon(a, 56, 18, 208, 138)
	a.rect(0, 0, 124, 16, "#b3161c")
	a.texto("ÚLTIMO MOMENTO", 8, 12, 11, "#ffffff", ancla="i", peso=0.5, esp=1)
	_zocalo(a, "AVELLANEDA", "BUSCAN A UNA JOVEN DE 24 AÑOS")
	_mosca(a)
	a.guardar(canto=False)


def tele_portarretrato():
	"""La madre en la puerta de su casa; atrás, en el pasillo, el portarretrato de los dos hermanos."""
	a = _pantalla("tele_portarretrato")
	_degrade(a, 0, 0, 320, 240, "#b9a98a", "#8f8169")
	# El marco de la puerta y el pasillo en penumbra.
	a.rect(150, 0, 170, 240, "#4d4234")
	a.rect(158, 0, 162, 240, "#6b5d49")
	a.rect(0, 0, 150, 240, "#c9bda2")
	a.rect(144, 0, 8, 240, "#8a7250")
	# La repisa y el portarretrato: ella y un muchacho de campera azul.
	a.rect(196, 118, 110, 6, "#3d2f22")
	a.rect(214, 44, 74, 74, "#5a3d26")
	a.rect(220, 50, 62, 62, "#d9d2bf")
	_degrade(a, 222, 52, 58, 58, "#a9c4d6", "#c9d6c4")
	# Ella, a la izquierda del retrato.
	_elipse(a, 240, 78, 9.5, 12, "#2a1d18")
	a.poli([(231, 78), (249, 78), (251, 98), (229, 98)], "#2a1d18")
	_elipse(a, 240, 79, 6.2, 8, "#d7a987")
	_elipse(a, 240, 72.5, 6.6, 4, "#2a1d18")
	a.poli([(226, 110), (229, 91), (251, 91), (254, 110)], "#5f7fa6")
	# Él: más alto, pelo corto, la campera azul.
	_elipse(a, 263, 71, 6.6, 8.4, "#c99b78")
	_elipse(a, 263, 64.5, 7, 4, "#1f1a16")
	a.poli([(247, 110), (250, 83), (276, 83), (279, 110)], "#1f4f9a")
	a.poli([(259, 83), (267, 83), (263, 92)], "#e6e1d2")
	# La madre, de frente, en primer plano.
	a.poli([(22, 240), (34, 150), (126, 150), (140, 240)], "#6a5a6b")
	a.poli([(66, 150), (94, 150), (84, 188), (76, 188)], "#d9cfc0")
	a.rect(70, 126, 20, 28, "#c79f80")
	_elipse(a, 80, 104, 27, 33, "#8a8580")
	_elipse(a, 80, 110, 20.5, 26, "#cfa585")
	_elipse(a, 80, 86, 23, 14, "#8a8580")
	for s in (-1, 1):
		a.linea(80 + s * 8 - 3.5, 106, 80 + s * 8 + 3.5, 106, "#3a2a22", 1.6)
		a.linea(80 + s * 8 - 4.5, 100, 80 + s * 8 + 4.5, 99, "#6d6660", 1.4)
	a.linea(73, 124, 87, 124, "#7a3f36", 1.6)
	# El micrófono del canal.
	a.linea(118, 236, 96, 150, "#1b1b1d", 5)
	a.rect(86, 138, 20, 14, "#17377f", rx=3)
	_zocalo(a, "WILDE · HABLA LA MADRE", "«MI HIJA NO SE VA SIN AVISAR»")
	_mosca(a)
	a.guardar(canto=False)


def tele_viernes():
	a = _pantalla("tele_viernes")
	_degrade(a, 0, 0, 320, 240, "#1a2233", "#0a0d14")
	# Un edificio de departamentos de noche, la entrada con la cinta y los destellos de un patrullero.
	a.rect(64, 6, 196, 170, "#2c3038")
	for fila in range(4):
		for col in range(5):
			prendida = (fila * 5 + col) in (3, 7, 11, 16)
			a.rect(78 + col * 36, 16 + fila * 30, 22, 18, "#e6c77a" if prendida else "#161a21")
	a.rect(140, 128, 44, 48, "#12151b")
	a.rect(144, 132, 36, 44, "#3a3326")
	a.poli([(96, 150), (228, 138), (228, 146), (96, 158)], "#e8c21a")
	for i in range(9):
		a.poli([(100 + i * 14, 150), (106 + i * 14, 149.5), (104 + i * 14, 157), (98 + i * 14, 157.5)], "#16181c")
	_halo(a, 36, 150, 70, "#2a5fe0", 0.75)
	_halo(a, 292, 146, 62, "#d0202a", 0.7)
	a.rect(0, 0, 124, 16, "#b3161c")
	a.texto("ÚLTIMO MOMENTO", 8, 12, 11, "#ffffff", ancla="i", peso=0.5, esp=1)
	_zocalo(a, "CASO CAMILA", "ALLANARON EL DEPARTAMENTO\nDE LA EX PAREJA")
	_mosca(a)
	a.guardar(canto=False)


def volante():
	"""La fotocopia que alguien pega en la columna del surtidor 2."""
	a = Afiche("volante", 210, 297, "#e3dfd2", px=512, sol=0.03)
	negro = "#161616"
	a.texto("BUSCAMOS", 105, 34, 34, negro, peso=1.6, esp=1)
	a.texto("A CAMILA", 105, 68, 34, negro, peso=1.6, esp=1)
	a.rect(30, 80, 150, 104, "#151515")
	_paredon(a, 32, 82, 146, 100, gris=True)
	a.texto("Camila Iriarte, 24 años.", 105, 202, 14, negro, peso=0.5)
	a.texto(
		"Falta de su casa de Wilde, Buenos Aires,\ndesde el jueves 9 de noviembre.\nCampera de jean, pañuelo, mochila bordó.",
		105, 219, 10.5, "#222222", interlinea=1.3)
	a.rect(18, 256, 174, 0.8, negro, 0.7)
	a.texto("Cualquier dato: (011) 4555-0147", 105, 268, 11.5, negro, peso=0.4)
	a.texto("Comisaría de Wilde", 105, 280, 10, "#222222")
	a.texto("SU FAMILIA LA ESPERA", 105, 293, 12, negro, peso=0.7, esp=0.8)
	a.gastar(granos=300, pliegue=True, fotocopia=True)
	a.guardar()


def sobre_laboratorio():
	a = Afiche("sobre_laboratorio", 180, 120, "#f2c014", px=384, sol=0.05)
	a.rect(0, 0, 180, 26, "#c8321e")
	a.texto("FOTO COLOR", 12, 19, 17, "#fff4d6", ancla="i", peso=0.9, esp=0.8)
	a.texto("Río Cuarto", 168, 18, 11, "#fff4d6", ancla="d", fuente=MAQUINA)
	a.rect(12, 36, 156, 58, "#f7f0dc")
	for i, rotulo in enumerate(("Nombre", "Copias", "Tamaño", "Retira")):
		y = 48 + i * 12.5
		a.texto(rotulo, 17, y, 7, "#26324c", ancla="i")
		a.linea(44, y + 1, 162, y + 1, "#26324c", 0.4, 0.6)
	a.texto("5", 52, 59.5, 9, "#1d3b9a", ancla="i", fuente=MAQUINA)
	a.texto("10 x 15", 52, 72, 9, "#1d3b9a", ancla="i", fuente=MAQUINA)
	a.texto("Revelado en 1 hora", 90, 110, 13, "#26324c", peso=0.6)
	a.gastar(granos=140, pliegue=False)
	a.guardar()


def _copia(n, fondo):
	return Afiche(f"foto_{n}", 150, 100, fondo, px=384, semilla=n, sol=0.0, recto=True)


def _estacion_lejos(a, x, y, w, noche=True):
	"""La estación vista de lejos: la marquesina, la cenefa del shop y la vidriera con sus tubos."""
	h = w * 0.34
	a.rect(x, y - h, w, h, "#161a1f" if noche else "#b9b2a0")
	a.rect(x - w * 0.04, y - h * 1.18, w * 1.08, h * 0.2, "#dfe6e3" if noche else "#e8e6de")
	a.rect(x - w * 0.04, y - h * 1.0, w * 1.08, h * 0.05, "#17377f")
	a.rect(x + w * 0.24, y - h * 0.72, w * 0.72, h * 0.6, "#cfeee0" if noche else "#5f7a80")
	a.rect(x + w * 0.4, y - h * 0.72, w * 0.012, h * 0.6, "#2a3133")
	a.rect(x + w * 0.66, y - h * 0.72, w * 0.012, h * 0.6, "#2a3133")
	if noche:
		_halo(a, x + w * 0.6, y - h * 0.4, w * 0.62, "#bfe8da", 0.42)
		_halo(a, x + w * 0.5, y - h * 1.1, w * 0.5, "#e6efe9", 0.3)


def foto_1():
	"""Miércoles, casi de noche, desde adentro del monte: Nico de espaldas corre hacia la marquesina con
	Chiquito al lado. Movida."""
	a = _copia(1, "#0b1018")
	_degrade(a, 0, 0, 150, 52, "#1c2a44", "#3b3f52")
	a.rect(0, 50, 150, 50, "#12140f")
	_degrade(a, 0, 50, 150, 22, "#2a2c24", "#14160f")
	_estacion_lejos(a, 70, 52, 62)
	_halo(a, 84, 70, 44, "#9fc4b8", 0.3)
	# El que corre y el perro: cuatro pasadas corridas, que es como sale con 1/15.
	for i, op in enumerate((0.22, 0.3, 0.42, 0.7)):
		dx = (i - 3) * 2.6
		_persona(a, 62 + dx, 78, 30, "#4f6178", "#2a2f3a", "#17130f", op=op, inclina=0.5)
		_perro_grande(a, 82 + dx * 1.2, 80, 17, color="#060607", op=op)
	# El monte en primer plano: troncos y ramas fuera de foco, casi negros.
	for x, ancho, giro in ((6, 13, 3), (31, 5, -2), (128, 16, -5), (146, 8, 2)):
		a.poli([(x - ancho / 2, 100), (x - ancho / 2 + giro, 0), (x + ancho / 2 + giro, 0), (x + ancho / 2, 100)], "#050607", 0.93)
	for x1, y1, x2, y2, g in ((8, 30, 50, 12, 2.4), (130, 44, 96, 18, 2), (122, 22, 150, 6, 3), (0, 60, 26, 52, 1.6), (150, 70, 118, 60, 1.4)):
		a.linea(x1, y1, x2, y2, "#050607", g, 0.9)
	for _ in range(26):
		_elipse(a, a.rng.uniform(0, 150), a.rng.uniform(0, 34), a.rng.uniform(2, 6), a.rng.uniform(1, 3), "#060807", 0.8)
	_grano(a, 1500, 0.22, 0.14, 0.6)
	_vineta(a, 0.6)
	a.guardar()


def foto_2():
	"""De noche, desde la ruta: Nico en la ventanilla, con los tubos atrás. Afuera, del otro lado del
	vidrio, no hay nadie."""
	a = _copia(2, "#07090c")
	_degrade(a, 0, 0, 150, 60, "#06080c", "#0c1014")
	a.rect(0, 60, 150, 40, "#0a0c0d")
	# El frente del shop: la cenefa, la vidriera encendida y el paño de la ventanilla.
	a.rect(8, 14, 134, 9, "#cfd8d4")
	a.rect(8, 23, 134, 2, "#17377f")
	a.rect(8, 25, 134, 39, "#12161a")
	a.rect(20, 29, 112, 31, "#bfe6d6")
	for x in (20, 57, 94, 131):
		a.rect(x - 0.8, 29, 1.6, 31, "#20272a")
	a.rect(20, 43, 112, 1.3, "#d7a52a")
	# Adentro: las góndolas, la heladera y Nico inclinado hacia la bandeja, la mano levantada.
	a.rect(24, 46, 28, 14, "#55705f", 0.8)
	a.rect(100, 34, 14, 26, "#39525a", 0.85)
	for i, op in enumerate((0.35, 0.8)):
		dx = (i - 1) * 1.6
		_persona(a, 76 + dx, 66, 27, "#1d2a44", "#161a22", "#17130f", op=op, espaldas=False, inclina=0.35, brazos="adelante")
	a.rect(70, 49, 18, 1.4, "#2a3133")
	# Del lado de afuera: el playón mojado, vacío. La luz de la vidriera en el piso y nadie parado ahí.
	_halo(a, 76, 44, 66, "#bfe8da", 0.3)
	a.poli([(20, 64), (132, 64), (150, 100), (0, 100)], "#1b2a28", 0.7)
	for i in range(6):
		a.linea(30 + i * 17, 68 + (i % 2) * 3, 44 + i * 17, 68 + (i % 2) * 3, "#9fd0c2", 0.7, 0.35)
	# La banquina, fuera de foco, abajo.
	a.poli([(0, 88), (150, 84), (150, 100), (0, 100)], "#030404", 0.9)
	_grano(a, 1700, 0.25, 0.16, 0.6)
	_vineta(a, 0.7)
	a.guardar()


def foto_3():
	"""Miércoles, casi las doce: Nico en la tranquerita con la pala, quemado por el flash."""
	a = _copia(3, "#020203")
	a.rect(0, 0, 150, 100, "#020203")
	_halo(a, 78, 52, 78, "#f4efe2", 0.5)
	# El alambrado y la tranquerita, blancos de flash.
	for x in (14, 52, 118):
		a.rect(x, 34, 3.4, 60, "#cfc8b4")
	for y in (44, 58, 72):
		a.linea(0, y, 54, y + 1, "#d9d4c4", 0.5, 0.9)
		a.linea(120, y + 1, 150, y, "#d9d4c4", 0.5, 0.9)
	a.poli([(54, 40), (58, 40), (58, 92), (54, 92)], "#b9b09a")
	a.linea(56, 44, 76, 90, "#b9b09a", 2)
	# Él, de frente, sorprendido: la cara y las manos quemadas, los ojos rojos.
	_persona(a, 88, 96, 62, "#aab6c6", "#6c7280", "#3a302a", piel="#fbf3e6", espaldas=False)
	for s in (-1, 1):
		a.circ(88 + s * 1.7, 42.4, 0.85, "#e0261c")
		a.circ(88 + s * 1.7, 42.4, 0.3, "#fff2d0")
	# La pala, agarrada con las dos manos, cruzada.
	a.linea(70, 88, 104, 50, "#d9c9a2", 2)
	a.poli([(63, 86), (72, 82), (75, 93), (66, 97)], "#c9ccd0")
	a.poli([(64.5, 89), (71, 86), (72.5, 91.5), (66.5, 94.5)], "#6a5238")
	for x, y in ((80, 77), (97, 58)):
		_elipse(a, x, y, 2.6, 2.2, "#fbf3e6")
	# El pasto de adelante, blanco, y atrás nada.
	for _ in range(60):
		x = a.rng.uniform(0, 150)
		a.linea(x, 100, x + a.rng.uniform(-2, 2), a.rng.uniform(88, 97), "#e6e2cf", 0.5, 0.7)
	_grano(a, 1100, 0.2, 0.2, 0.6)
	_vineta(a, 0.85, "#000000")
	a.guardar()


def foto_4():
	"""Jueves a la tarde, desde adentro del auto gris: Nico cargándole a un auto en el surtidor."""
	a = _copia(4, "#b9b2a0")
	_degrade(a, 0, 0, 150, 46, "#c9d2d6", "#e6dcc4")
	a.rect(0, 46, 150, 54, "#8f8a7e")
	# La marquesina, la isla, el surtidor y el shop al fondo.
	a.rect(18, 8, 132, 8, "#e6e8e4")
	a.rect(18, 16, 132, 2, "#17377f")
	for x in (44, 122):
		a.rect(x, 18, 3.4, 46, "#dfe2de")
	a.rect(120, 24, 30, 26, "#b9b2a0")
	a.rect(124, 30, 26, 14, "#55707a")
	a.rect(50, 60, 70, 4, "#c9c5b8")
	a.rect(70, 34, 13, 27, "#eceee9")
	a.rect(70, 34, 13, 6, "#17377f")
	a.rect(72.5, 42, 8, 5, "#1d2a22")
	# El auto que carga, de costado, y Nico con el pico en la mano.
	a.poli([(84, 60), (87, 50), (98, 46), (124, 46), (132, 52), (140, 54), (140, 64), (84, 64)], "#7a2f3a")
	a.poli([(99, 47.5), (122, 47.5), (128, 52.5), (96, 52.5)], "#2a3a44")
	for x in (95, 129):
		a.circ(x, 64, 5, "#17181a")
		a.circ(x, 64, 2.2, "#8d8b82")
	_persona(a, 90, 66, 31, "#2f4f86", "#2a2e38", "#17130f", espaldas=False, inclina=0.25, brazos="adelante")
	a.linea(80, 44, 96, 52, "#1b1b1d", 1.1)
	# Desde adentro: el borde del parabrisas, el parante, el espejo y el tablero, oscuros y fuera de foco.
	a.poli([(0, 0), (150, 0), (150, 6), (26, 9), (0, 14)], "#101113")
	a.poli([(0, 0), (20, 0), (9, 100), (0, 100)], "#0d0e10")
	a.poli([(0, 84), (150, 78), (150, 100), (0, 100)], "#131416")
	a.rect(60, 7, 26, 8, "#0d0e10", rx=2)
	a.poli([(98, 80), (132, 78.5), (134, 84), (98, 85)], "#1d1f22")
	# Reflejos del vidrio sucio.
	a.linea(30, 20, 120, 70, "#f6efe0", 9, 0.07)
	a.linea(50, 12, 140, 60, "#f6efe0", 5, 0.06)
	a.rect(0, 0, 150, 100, "#e8b96a", 0.1)
	_grano(a, 900, 0.14, 0.12, 0.55)
	_vineta(a, 0.4)
	a.guardar()


def foto_5():
	"""La casa de los abuelos, de día. El auto blanco en la puerta, con el baúl hacia la cámara."""
	a = _copia(5, "#b9c4c9")
	_degrade(a, 0, 0, 150, 44, "#a9c2d2", "#dfe4dc")
	a.rect(0, 62, 150, 38, "#9a927f")
	a.rect(0, 58, 150, 6, "#7d8a5a")
	# La casa: frente bajo, revoque descascarado, puerta y dos ventanas con las persianas bajas.
	a.rect(20, 22, 110, 38, "#d2c8ae")
	a.poli([(16, 23), (134, 23), (128, 15), (22, 15)], "#8a4f3a")
	a.rect(68, 34, 15, 26, "#5a4632")
	a.rect(69.5, 36, 12, 10, "#46372a")
	for x in (32, 100):
		a.rect(x, 32, 20, 16, "#6f7a6a")
		for i in range(5):
			a.linea(x, 34.5 + i * 3, x + 20, 34.5 + i * 3, "#56604f", 0.6)
	for _ in range(14):
		_elipse(a, a.rng.uniform(22, 128), a.rng.uniform(24, 58), a.rng.uniform(2, 6), a.rng.uniform(1, 3), "#b9ae93", 0.7)
	# El paraíso de la vereda.
	a.rect(8, 30, 3.4, 32, "#4a3a2a")
	for x, y, rr in ((6, 24, 11), (14, 18, 12), (2, 14, 9)):
		a.circ(x, y, rr, "#4f6b3c", 0.95)
	# El auto blanco, de cola: el baúl, la luneta, las ópticas y la chapa.
	a.poli([(54, 78), (56, 62), (62, 58), (98, 58), (104, 62), (106, 78)], "#dcdacb")
	a.poli([(63, 59), (97, 59), (93, 49), (67, 49)], "#c9c8bb")
	a.poli([(66.5, 58), (93.5, 58), (90.5, 51), (69.5, 51)], "#3a4a54")
	a.rect(54, 76, 52, 5, "#27292c")
	for x in (56.5, 96.5):
		a.rect(x, 66, 7, 4.4, "#c2301f")
	a.rect(73, 70, 14, 4.4, "#12161d")
	a.linea(57, 64.5, 103, 64.5, "#a9a798", 0.6)
	for x in (58, 102):
		a.rect(x - 3.5, 79, 7, 6, "#17181a")
	a.rect(50, 84, 60, 2.2, "#6c6658", 0.5)
	a.rect(0, 0, 150, 100, "#f6f0dc", 0.08)
	_grano(a, 800, 0.12, 0.12, 0.55)
	_vineta(a, 0.3)
	a.guardar()


TODOS = [kilmes, fernet, manaus, playadita, marlburro, no_se_fia, bustamante, camionero, pampa, promo_cafe,
	calendario, pulgas, patricios, callejeritos, suspendido, changas, se_busca, falcon, damas,
	tele_canal, tele_pronostico, tele_buscan, foto_paredon, tele_portarretrato, tele_viernes, volante,
	sobre_laboratorio, foto_1, foto_2, foto_3, foto_4, foto_5]

if __name__ == "__main__":
	for f in TODOS:
		f()
