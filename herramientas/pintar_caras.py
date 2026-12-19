#!/usr/bin/env python3
"""Pinta las caras de los personajes por código, sin fotos de nadie.

Uso:
  python3 herramientas/pintar_caras.py            # todas
  python3 herramientas/pintar_caras.py hombre

Los ids son los de personas.gd: «mariana» es Camila (y «mariana_empapada», la misma cara mojada, para la
variante del viernes), «hombre» es Julián, «vec_peaton» es doña Irma.

Cada retrato sale a herramientas/caras-fuente/<id>.png ya alineado con la cabeza y después
pasa por caras.py, igual que una foto, para quedar en juego/caras/<id>.png.
"""
import math
import random
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

RAIZ = Path(__file__).resolve().parent.parent
# Mismo rectángulo que caras.py, a 512 px de ancho.
X0, X1 = -.085, .085
Y0, Y1 = -.005, .215
ANCHO = 512
ESCALA = ANCHO / (X1 - X0)
ALTO = round((Y1 - Y0) * ESCALA)
OJO_X, OJO_Y, BOCA_Y = .034, .111, .056

CARAS = {
	# Camila, 24. Es la cara de la clienta, de la figura y de la foto: no tiene nada raro.
	"mariana": dict(piel=(212, 170, 141), pelo=(56, 39, 29), labios=(174, 104, 98), iris=(82, 56, 36),
		cejas=.85, ceja_alto=.0024, entradas=.178, ojeras=.25, barba=0, bigote=0, arrugas=.05,
		ojo_alto=.0076, labio_ancho=.0162, mechones=True, semilla=91),
	# Julián, 28: el hermano. Una semana durmiendo en el auto, sin afeitarse, los ojos de haber llorado.
	"hombre": dict(piel=(200, 158, 128), pelo=(40, 30, 24), labios=(156, 104, 96), iris=(74, 52, 34),
		cejas=1.0, ceja_alto=.003, entradas=.187, ojeras=.75, barba=.38, bigote=0, arrugas=.2,
		ojo_alto=.0068, labio_ancho=.017, patillas=True, llorado=.8, semilla=61),
	# Doña Irma, setenta y pico: canosa, arrugas de mirar por la ventana, no duerme.
	"vec_peaton": dict(piel=(202, 162, 140), pelo=(180, 173, 163), labios=(160, 108, 104), iris=(86, 74, 60),
		cejas=.55, ceja_alto=.0021, entradas=.181, ojeras=.8, barba=0, bigote=0, arrugas=1.0,
		ojo_alto=.0056, labio_ancho=.0156, semilla=55),
	"sergio": dict(piel=(188, 140, 110), pelo=(118, 104, 92), labios=(150, 98, 88), iris=(62, 50, 38),
		cejas=1.0, ceja_alto=.003, entradas=.198, ojeras=.95, barba=.4, bigote=0, arrugas=.85,
		ojo_alto=.0058, labio_ancho=.0172, semilla=34),
}
# La misma Camila, empapada: mismos rasgos y misma semilla, el pelo pegado a la frente y la piel fría.
CARAS["mariana_empapada"] = dict(CARAS["mariana"], labios=(150, 104, 110), ojeras=.6, mojada=True)

# Lo que no cierra, de a poco: a primera vista son caras normales y al segundo algo molesta.
# separa: cada ojo se corre hacia afuera (m). desnivel: el ojo derecho de la imagen sube y el otro baja (m).
# pupila: escala de pupila e iris. esclera: blanco del ojo, menos es más gris. bizco: el iris derecho
# se va para afuera (m). brillo: reflejo del ojo. frio: piel desaturada, cerosa y fría. ojeras: se suman.
# colores y jpeg van a caras.py: foto de baja calidad. La boca torcida va en personas.gd (RAREZA),
# porque la boca 3D tapa la pintada.
# En «Ahora no» nadie es raro: Julián es un tipo desesperado y Camila, la de la foto. Lo frío queda para
# la variante empapada.
NORMAL = dict(separa=0, desnivel=0, pupila=1.0, esclera=1.0, bizco=0, brillo=1.0, frio=0, ojeras=0, colores=48, jpeg=0)
RAREZA = {
	"sergio": dict(separa=.0004, desnivel=.0004, pupila=.93, esclera=.95, bizco=.0002, brillo=.85, frio=.1,
		ojeras=.1, colores=44, jpeg=0),
	"mariana": NORMAL,
	"mariana_empapada": dict(NORMAL, esclera=.93, brillo=.7, frio=.55, ojeras=.2),
	"hombre": dict(NORMAL, separa=.0003, desnivel=.0003, esclera=.94, ojeras=.2),
	"vec_peaton": dict(NORMAL, pupila=.95, esclera=.93, brillo=.85, ojeras=.15, colores=44),
}


def px(x, y):
	return ((x - X0) * ESCALA, (Y1 - y) * ESCALA)


def m(v):
	return v * ESCALA


def capa():
	return Image.new("RGBA", (ANCHO, ALTO), (0, 0, 0, 0))


def sumar(base, c, blur=0.0):
	if blur > 0:
		c = c.filter(ImageFilter.GaussianBlur(m(blur)))
	base.alpha_composite(c)


def elipse(d, cx, cy, rx, ry, color):
	a, b = px(cx - rx, cy + ry), px(cx + rx, cy - ry)
	d.ellipse([a, b], fill=color)


def trazo(d, puntos, color, grosor):
	d.line([px(*p) for p in puntos], fill=color, width=max(1, round(m(grosor))), joint="curve")


def tono(c, k, a=255):
	return (max(0, min(255, round(c[0] * k))), max(0, min(255, round(c[1] * k))), max(0, min(255, round(c[2] * k))), a)


def piel(c, rnd):
	"""Base de piel con volumen: frente clara, laterales y mandíbula en sombra, poro."""
	img = Image.new("RGBA", (ANCHO, ALTO))
	datos = []
	for j in range(ALTO):
		y = Y1 - (j + .5) / ESCALA
		for i in range(ANCHO):
			x = X0 + (i + .5) / ESCALA
			lado = abs(x) / .085
			luz = 1.0 - .38 * lado ** 2.4
			luz += .07 * math.exp(-((y - .165) / .03) ** 2 - (x / .045) ** 2)  # frente
			luz += .05 * math.exp(-((y - .09) / .012) ** 2 - (x / .008) ** 2)  # punta de la nariz
			luz += .04 * math.exp(-((y - .085) / .02) ** 2 - ((lado - .5) / .18) ** 2)  # pómulos
			luz -= .1 * math.exp(-((y - .025) / .02) ** 2) * min(1.0, lado * 2.5)  # mandíbula
			luz *= 1.0 + rnd.gauss(0, .025)
			r = c[0] * luz * (1.0 + .04 * math.exp(-((y - .08) / .02) ** 2 - ((lado - .5) / .2) ** 2))
			datos.append((max(0, min(255, round(r))), max(0, min(255, round(c[1] * luz))),
				max(0, min(255, round(c[2] * luz))), 255))
	img.putdata(datos)
	return img


def ojo(base, cx, f, rnd):
	r = f["raro"]
	lado = 1 if cx > 0 else -1
	cx += lado * r["separa"]
	oy = OJO_Y + lado * r["desnivel"] * .5
	alto = f["ojo_alto"]
	ancho = .0165
	# Cuenca y párpado superior en sombra.
	c = capa()
	d = ImageDraw.Draw(c)
	elipse(d, cx, oy + .003, .019, .011, tono(f["piel"], .55, 120))
	sumar(base, c, .004)
	llorado = f.get("llorado", 0)
	if llorado > 0:
		# Los párpados hinchados y colorados de haber llorado.
		c = capa()
		d = ImageDraw.Draw(c)
		elipse(d, cx, oy + .001, .02, .0105, (176, 84, 80, round(95 * llorado)))
		sumar(base, c, .0035)
	ojeras = f["ojeras"] + r["ojeras"]
	if ojeras > 0:
		c = capa()
		d = ImageDraw.Draw(c)
		elipse(d, cx + (.002 if cx > 0 else -.002), oy - .0085, .013, .004, (80, 55, 68, round(110 * min(1.2, ojeras))))
		sumar(base, c, .0025)
	# Almendra del ojo.
	almendra = []
	for k in range(25):
		t = k / 24
		x = cx - ancho + 2 * ancho * t
		almendra.append((x, oy + alto * math.sin(math.pi * t) ** .8 * (1.0 + .25 * (t - .5) * (1 if cx > 0 else -1))))
	for k in range(25):
		t = 1 - k / 24
		x = cx - ancho + 2 * ancho * t
		almendra.append((x, oy - alto * .7 * math.sin(math.pi * t) ** .9))
	mascara = Image.new("L", (ANCHO, ALTO), 0)
	ImageDraw.Draw(mascara).polygon([px(*p) for p in almendra], fill=255)
	interior = capa()
	d = ImageDraw.Draw(interior)
	e = r["esclera"]
	blanco = (176, 160 - 26 * llorado, 148 - 20 * llorado)
	d.rectangle([(0, 0), (ANCHO, ALTO)], fill=tuple(round(v * e + 150 * (1 - e)) for v in blanco) + (255,))
	ix = cx + rnd.uniform(-.0006, .0006) + (r["bizco"] if cx > 0 else 0)
	iris = 1 - (1 - r["pupila"]) * .45
	elipse(d, ix, oy + .0004, .0066 * iris, .0066 * iris, tono(f["iris"], 1.0))
	elipse(d, ix, oy + .0004, .0048 * iris, .0048 * iris, tono(f["iris"], .75))
	elipse(d, ix, oy + .0004, .0025 * r["pupila"], .0025 * r["pupila"], (12, 9, 8, 255))
	elipse(d, ix - .0017 * iris, oy + .0022 * iris, .0009, .0009, (235, 230, 225, round(255 * r["brillo"])))
	# Sombra del párpado sobre el blanco.
	for k in range(6):
		elipse(d, cx, oy + alto * 1.35 - k * .0004, ancho * 1.1, alto * .55, (60, 40, 35, 26))
	interior.putalpha(mascara.filter(ImageFilter.GaussianBlur(m(.0004))))
	sumar(base, interior)
	# Línea de pestañas arriba, más fina abajo, y pliegue del párpado.
	c = capa()
	d = ImageDraw.Draw(c)
	trazo(d, almendra[:25], (25, 17, 14, 255), .0016)
	trazo(d, almendra[25:], (70, 45, 40, 150), .0007)
	pliegue = [(x, y + alto * .75 + .0012) for x, y in almendra[3:22]]
	trazo(d, pliegue, tono(f["piel"], .62, 70), .0012)
	sumar(base, c, .0005)


def ceja(base, cx, f):
	lado = 1 if cx > 0 else -1
	r = f["raro"]
	cx += lado * r["separa"] * .5
	oy = OJO_Y + lado * r["desnivel"] * .3
	pts = []
	for k in range(16):
		t = k / 15
		x = cx - lado * .015 + lado * .033 * t
		pts.append((x, oy + .015 + .0045 * math.sin(math.pi * min(1.0, t * 1.25)) - .002 * t))
	c = capa()
	d = ImageDraw.Draw(c)
	for k, (x, y) in enumerate(pts[:-1]):
		g = f["ceja_alto"] * (1.0 - .55 * k / 15)
		d.line([px(x, y), px(*pts[k + 1])], fill=tono(f["pelo"], .8, round(225 * min(1.0, f["cejas"]))),
			width=max(1, round(m(g))))
	sumar(base, c, .0007)


def nariz(base, f):
	c = capa()
	d = ImageDraw.Draw(c)
	# Sombra a los costados del tabique y abajo de la punta.
	trazo(d, [(-.0085, OJO_Y - .002), (-.0095, .095), (-.0125, .082)], tono(f["piel"], .6, 120), .004)
	trazo(d, [(.0085, OJO_Y - .002), (.0095, .095), (.0125, .082)], tono(f["piel"], .66, 90), .004)
	elipse(d, 0, .0765, .0125, .0035, tono(f["piel"], .55, 150))
	sumar(base, c, .0028)
	c = capa()
	d = ImageDraw.Draw(c)
	elipse(d, -.0062, .0785, .0033, .0017, (45, 25, 22, 220))
	elipse(d, .0062, .0785, .0033, .0017, (45, 25, 22, 220))
	trazo(d, [(-.0013, OJO_Y + .002), (-.0013, .09)], tono(f["piel"], 1.12, 60), .005)
	sumar(base, c, .0009)


def boca(base, f):
	ancho = f["labio_ancho"]
	c = capa()
	d = ImageDraw.Draw(c)
	arriba = [(x, BOCA_Y + .0042 * math.sin(math.pi * (x + ancho) / (2 * ancho)) ** .6 - .0013 * math.exp(-(x / .003) ** 2))
		for x in [-ancho + 2 * ancho * k / 20 for k in range(21)]]
	abajo = [(x, BOCA_Y - .0058 * math.sin(math.pi * (x + ancho) / (2 * ancho)) ** .7)
		for x in [ancho - 2 * ancho * k / 20 for k in range(21)]]
	d.polygon([px(*p) for p in arriba + abajo], fill=tono(f["labios"], 1.0, 235))
	sumar(base, c, .0011)
	c = capa()
	d = ImageDraw.Draw(c)
	trazo(d, [(x, BOCA_Y + .0004 - .0008 * (abs(x) / ancho) ** 2) for x in [-ancho * 1.05 + 2.1 * ancho * k / 20 for k in range(21)]],
		(48, 24, 22, 235), .0011)
	elipse(d, 0, BOCA_Y - .0105, .011, .0035, tono(f["piel"], .7, 80))  # sombra del labio
	elipse(d, 0, BOCA_Y - .0028, .007, .0011, tono(f["labios"], 1.25, 110))  # brillo del labio de abajo
	elipse(d, 0, .07, .0028, .0045, tono(f["piel"], .78, 80))  # surco nasolabial del medio
	sumar(base, c, .0012)


def pelo(base, f, rnd):
	c = capa()
	d = ImageDraw.Draw(c)
	linea = []
	for k in range(41):
		x = -.09 + .18 * k / 40
		lado = abs(x) / .085
		curva = f["entradas"] - .008 * lado ** 2 - .016 * max(0.0, lado - .75) / .25
		if "patillas" not in f:
			curva += .006 * math.exp(-((abs(x) - .045) / .015) ** 2) * (f["entradas"] > .185)
		linea.append((x, curva + rnd.gauss(0, .0007)))
	poligono = linea + [(.09, .22), (-.09, .22)]
	d.polygon([px(*p) for p in poligono], fill=tono(f["pelo"], 1.0))
	if f.get("patillas"):
		for s in (-1, 1):
			d.polygon([px(s * .0905, .17), px(s * .07, .17), px(s * .074, .115), px(s * .081, .1), px(s * .0905, .1)],
				fill=tono(f["pelo"], 1.0, 230))
	sumar(base, c, .0018)
	# Hebras y brillo.
	c = capa()
	d = ImageDraw.Draw(c)
	for _ in range(220):
		x = rnd.uniform(-.085, .085)
		y0 = f["entradas"] - .01 * (abs(x) / .085) ** 2 + rnd.uniform(.001, .03)
		tirada = .3 if x > 0 else -.3
		d.line([px(x, y0), px(x + tirada * .02 + rnd.gauss(0, .003), y0 + .02)],
			fill=tono(f["pelo"], rnd.uniform(.6, 1.45), 120), width=1)
	if f.get("mechones"):
		for s, x0, largo in ((-1, -.062, .05), (1, .066, .042), (-1, -.052, .03)):
			for h in range(5):
				dx = rnd.uniform(-.002, .002)
				pts = [(x0 + dx + s * .006 * math.sin(t * 2.2), f["entradas"] - .01 - largo * t) for t in [k / 12 for k in range(13)]]
				trazo(d, pts, tono(f["pelo"], rnd.uniform(.8, 1.3), 90), .0005)
	sumar(base, c, .0004)
	# Sombra del pelo sobre la frente.
	c = capa()
	d = ImageDraw.Draw(c)
	trazo(d, [(x, y - .004) for x, y in linea], tono(f["piel"], .7, 90), .006)
	sumar(base, c, .004)


def mojado(base, f, rnd):
	"""El pelo pesado de agua, pegado a la frente y a las sienes, y la piel con brillo de mojada."""
	if not f.get("mojada"):
		return
	c = capa()
	d = ImageDraw.Draw(c)
	for x0, largo, tira in ((-.058, .062, -1), (-.04, .05, -1), (-.022, .036, 1), (-.004, .044, -1), (.017, .03, 1),
			(.036, .052, 1), (.055, .07, 1), (-.071, .085, -1), (.07, .09, 1)):
		grosor = rnd.uniform(.0022, .0042)
		pts = [(x0 + tira * .005 * math.sin(t * 2.6) + rnd.gauss(0, .0003), f["entradas"] + .004 - largo * t)
			for t in [k / 14 for k in range(15)]]
		trazo(d, pts, tono(f["pelo"], .62, 245), grosor)
		trazo(d, [(x + .0009, y) for x, y in pts], tono(f["pelo"], 1.5, 90), .0006)
	sumar(base, c, .0005)
	# Gotas que bajan por los pómulos y el brillo del agua en la nariz.
	c = capa()
	d = ImageDraw.Draw(c)
	for _ in range(16):
		x = rnd.uniform(-.06, .06)
		y = rnd.uniform(.03, .13)
		trazo(d, [(x, y), (x + rnd.gauss(0, .0006), y - rnd.uniform(.004, .012))], (232, 238, 244, 70), .0009)
	elipse(d, .001, .094, .0022, .005, (236, 240, 246, 44))
	sumar(base, c, .0006)


def zona_barba(x, y):
	ax = abs(x)
	if ax > .082 or y > .105:
		return False
	if ax < .02 and .044 < y < .061:  # labios
		return False
	if .061 <= y < .073 and ax < .021:  # bozo
		return True
	if y < .046:
		return True
	return ax > .022 and y < .052 + (ax - .022) / .058 * .05


def barba(base, f, rnd):
	if f["barba"] <= 0:
		return
	mascara = Image.new("L", (ANCHO, ALTO), 0)
	mp = mascara.load()
	for j in range(0, ALTO):
		y = Y1 - (j + .5) / ESCALA
		for i in range(0, ANCHO):
			if zona_barba(X0 + (i + .5) / ESCALA, y):
				mp[i, j] = round(130 * f["barba"])
	mascara = mascara.filter(ImageFilter.GaussianBlur(m(.004)))
	c = Image.new("RGBA", (ANCHO, ALTO), (52, 50, 56, 255))
	c.putalpha(mascara)
	sumar(base, c)
	c = capa()
	d = ImageDraw.Draw(c)
	for _ in range(round(9000 * f["barba"])):
		x, y = rnd.uniform(-.08, .08), rnd.uniform(.0, .1)
		if zona_barba(x, y) and rnd.random() < .8:
			d.point(px(x, y), fill=(24, 20, 20, 150))
	sumar(base, c)


def bigote(base, f, rnd):
	if f["bigote"] <= 0:
		return
	c = capa()
	d = ImageDraw.Draw(c)
	contorno = []
	for k in range(21):
		x = -.023 + .046 * k / 20
		contorno.append((x, .0705 - .003 * (abs(x) / .023) ** 2 - .001 * math.exp(-(x / .004) ** 2)))
	for k in range(21):
		x = .023 - .046 * k / 20
		contorno.append((x, BOCA_Y + .0035 - .007 * (abs(x) / .023) ** 3))
	d.polygon([px(*p) for p in contorno], fill=tono(f["pelo"], .95, 245))
	sumar(base, c, .0012)
	c = capa()
	d = ImageDraw.Draw(c)
	for _ in range(160):
		x = rnd.uniform(-.021, .021)
		y = rnd.uniform(BOCA_Y + .002, .069)
		d.line([px(x, y), px(x * 1.12, y - .005)], fill=tono(f["pelo"], rnd.uniform(.55, 1.5), 170), width=1)
	sumar(base, c)


def arrugas(base, f):
	k = f["arrugas"]
	c = capa()
	d = ImageDraw.Draw(c)
	oscuro = tono(f["piel"], .68, round(105 * k))
	claro = tono(f["piel"], 1.15, round(110 * k))
	if k > .5:
		for n, y in enumerate((.148, .158, .168)):
			pts = [(x, y + .002 * math.sin(x * 70 + n)) for x in [-.045 + .09 * i / 20 for i in range(21)]]
			trazo(d, pts, oscuro, .0011)
			trazo(d, [(x, y - .0012) for x, y in pts], claro, .0009)
		for s in (-1, 1):
			for a in (-.35, 0, .35):
				trazo(d, [(s * .05, OJO_Y + .001 + a * .004), (s * .058, OJO_Y + .001 + a * .011)], oscuro, .0008)
		trazo(d, [(-.004, .128), (-.003, .136)], oscuro, .0009)
		trazo(d, [(.004, .128), (.003, .136)], oscuro, .0009)
	for s in (-1, 1):
		surco = [(s * (.014 + .002 * t + .008 * t * t), .084 - .032 * t) for t in [i / 10 for i in range(11)]]
		trazo(d, surco, tono(f["piel"], .68, round(60 + 120 * k)), .0018)
		trazo(d, [(x + s * .002, y) for x, y in surco], tono(f["piel"], 1.1, round(60 * k)), .0016)
	sumar(base, c, .0009)


def pintar(nombre):
	f = dict(CARAS[nombre], raro=RAREZA[nombre])
	rnd = random.Random(f["semilla"])
	base = piel(f["piel"], rnd)
	# Mentón y cuello en sombra debajo del óvalo.
	c = capa()
	d = ImageDraw.Draw(c)
	elipse(d, 0, .02, .03, .007, tono(f["piel"], 1.12, 80))
	elipse(d, 0, .0, .05, .01, tono(f["piel"], .55, 140))
	sumar(base, c, .005)
	for cx in (-OJO_X, OJO_X):
		ojo(base, cx, f, rnd)
		ceja(base, cx, f)
	nariz(base, f)
	arrugas(base, f)
	boca(base, f)
	barba(base, f, rnd)
	bigote(base, f, rnd)
	pelo(base, f, rnd)
	mojado(base, f, rnd)
	# Piel cerosa y fría: menos color y un velo azulado.
	k = f["raro"]["frio"]
	if k > 0:
		gris = base.convert("L").convert("RGBA")
		base = Image.blend(base, gris, k * .55)
		base = Image.merge("RGBA", [b.point(lambda v, m=m: min(255, round(v * m)))
			for b, m in zip(base.split(), (1 - .05 * k, 1 - .01 * k, 1 + .05 * k, 1))])
	# Grano de cámara barata.
	ruido = Image.effect_noise((ANCHO, ALTO), 10).convert("RGBA")
	ruido.putalpha(22)
	base.alpha_composite(ruido)
	salida = RAIZ / "herramientas" / "caras-fuente" / (nombre + ".png")
	salida.parent.mkdir(exist_ok=True)
	base.convert("RGB").save(salida)
	ojos = [px(-OJO_X, OJO_Y), px(OJO_X, OJO_Y), px(0, BOCA_Y)]
	puntos = ["%.1f,%.1f" % p for p in ojos]
	calidad = ["--colores", str(f["raro"]["colores"]), "--jpeg", str(f["raro"]["jpeg"])]
	subprocess.run([sys.executable, str(RAIZ / "herramientas" / "caras.py"), nombre, str(salida)] + puntos + calidad, check=True)


if __name__ == "__main__":
	for nombre in sys.argv[1:] or list(CARAS):
		pintar(nombre)
