#!/usr/bin/env python3
"""Pinta las etiquetas de la góndola en un atlas y arma la tabla de marcas.

Uso:
  python3 herramientas/etiquetas.py

Salidas:
  juego/texturas/etiquetas.png  atlas de celdas de 256 px, 8 por fila
  juego/marcas.gd               celda, color de caja y nombre de cada producto

Las marcas son parodias de lo que había en un shop de ruta en 2006: mismos colores,
formas y disposición que el envase real, con el nombre cambiado. Ver
docs/diseno/REFERENCIAS-GONDOLA.md.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
FUENTE = RAIZ / "juego/fuentes/BarlowSemiCondensed-Medium.ttf"
MAQUINA = RAIZ / "juego/fuentes/SpecialElite-Regular.ttf"
CELDA, MARGEN, COLUMNAS = 256, 10, 8
SUPER = 2

# Ancho y alto en metros de la cara impresa de cada formato.
FORMATOS = {
    "exhibidor": (.2, .11),    # caja exhibidora de alfajores o golosinas
    "paquete": (.2, .068),     # paquete de galletitas acostado
    "bolsa": (.19, .25),       # bolsa de papas o snacks
    "yerba": (.095, .2),       # paquete de medio kilo parado, también aceite
    "botella": (.33, .111),    # etiqueta envolvente de botella (dos logos)
    "lata": (.207, .122),      # lata envolvente (dos logos)
    "atado": (.055, .088),     # atado de cigarrillos
    "tira": (.047, .2),        # golosina vista desde arriba en el mostrador
    "unidad": (.092, .072),    # alfajor suelto, cara de arriba
    "chicle": (.06, .11),      # caja de chicles, cara de arriba
    "arbolito": (.07, .12),    # aromatizante recortado
    "cartel": (.9, .3),        # cartel del freezer
    "caja": (.3, .12),         # caja de cartón del depósito
}


def fuente(tam, maquina=False):
    return ImageFont.truetype(str(MAQUINA if maquina else FUENTE), max(6, int(tam)))


def ajustar(d, texto, caja, color, borde=None, grosor=0, maquina=False, inclinar=0):
    """Escribe el texto lo más grande posible dentro de la caja (x0,y0,x1,y1), centrado."""
    x0, y0, x1, y1 = caja
    ancho, alto = x1 - x0, y1 - y0
    tam = alto * 1.3
    while tam > 6:
        f = fuente(tam, maquina)
        bb = d.multiline_textbbox((0, 0), texto, font=f, stroke_width=grosor, align="center", spacing=0)
        if bb[2] - bb[0] <= ancho and bb[3] - bb[1] <= alto:
            break
        tam *= .93
    f = fuente(tam, maquina)
    bb = d.multiline_textbbox((0, 0), texto, font=f, stroke_width=grosor, align="center", spacing=0)
    x = x0 + (ancho - (bb[2] - bb[0])) / 2 - bb[0]
    y = y0 + (alto - (bb[3] - bb[1])) / 2 - bb[1]
    if inclinar:
        # Letra inclinada: se pinta aparte y se corta en diagonal.
        capa = Image.new("RGBA", d._image.size, (0, 0, 0, 0))
        dc = ImageDraw.Draw(capa)
        dc.multiline_text((x, y), texto, font=f, fill=color, stroke_width=grosor, stroke_fill=borde, align="center", spacing=0)
        cy = (y0 + y1) / 2
        capa = capa.transform(capa.size, Image.AFFINE, (1, inclinar, -inclinar * cy, 0, 1, 0), Image.BICUBIC)
        d._image.alpha_composite(capa)
        return
    d.multiline_text((x, y), texto, font=f, fill=color, stroke_width=grosor, stroke_fill=borde, align="center", spacing=0)


class Lienzo:
    def __init__(self, formato, fondo):
        w, h = FORMATOS[formato]
        escala = 512 / max(w, h)
        self.w, self.h = int(w * escala) * SUPER, int(h * escala) * SUPER
        self.img = Image.new("RGBA", (self.w, self.h), fondo)
        self.d = ImageDraw.Draw(self.img)
        self.d._image = self.img

    def r(self, x0, y0, x1, y1):
        """Coordenadas relativas 0..1 a píxeles."""
        return (x0 * self.w, y0 * self.h, x1 * self.w, y1 * self.h)

    def rect(self, x0, y0, x1, y1, color):
        self.d.rectangle(self.r(x0, y0, x1, y1), fill=color)

    def elipse(self, x0, y0, x1, y1, color, borde=None, grosor=0):
        self.d.ellipse(self.r(x0, y0, x1, y1), fill=color, outline=borde, width=int(grosor * SUPER))

    def poli(self, puntos, color):
        self.d.polygon([(x * self.w, y * self.h) for x, y in puntos], fill=color)

    def texto(self, t, x0, y0, x1, y1, color, borde=None, grosor=0, maquina=False, inclinar=0):
        ajustar(self.d, t, self.r(x0, y0, x1, y1), color, borde, int(grosor * SUPER), maquina, inclinar)

    def onda(self, y, amp, color, alto=1.0, fases=1.5):
        pts = [(0, 1)] if alto >= 1 else []
        n = 40
        for i in range(n + 1):
            x = i / n
            pts.append((x, y + amp * math.sin(x * math.pi * 2 * fases)))
        pts += [(1, 1), (0, 1)]
        self.poli(pts, color)


# ---------------------------------------------------------------------------
# Productos. Cada función recibe el lienzo y el rango horizontal (x0,x1) donde
# va un logo; las etiquetas envolventes repiten el logo dos veces.

def jorgelin(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#3b1f12")
    c.rect(a, .78, b, .9, "#e8352a")
    c.elipse(a + .04 * (b - a), .12, a + .26 * (b - a), .74, "#f1c27d", "#f4d03f", 2)
    c.elipse(a + .09 * (b - a), .28, a + .21 * (b - a), .38, "#3b1f12")
    c.texto("Jorgelín", a + .28 * (b - a), .08, b - .03 * (b - a), .62, "#e8352a", "#f4d03f", 3, inclinar=-.18)
    c.texto("ALFAJOR DE CHOCOLATE", a + .28 * (b - a), .64, b - .05 * (b - a), .76, "#f4d03f")


def guaymayen(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f4f1e8")
    c.rect(a, 0, b, .14, "#c8202a")
    c.rect(a, .86, b, 1, "#c8202a")
    c.texto("Guaymayén", a + .04, .18, b - .04, .64, "#1f4aa8", grosor=1)
    c.texto("dulce de leche  •  MENDOZA", a + .08, .66, b - .08, .82, "#c8202a")


def habana(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#2a1a14")
    c.rect(a + .03, .06, b - .03, .94, "#2a1a14")
    c.d.rectangle(c.r(a + .03, .07, b - .03, .93), outline="#d4b35a", width=3 * SUPER)
    c.texto("Habana", a + .1, .14, b - .1, .62, "#d4b35a", maquina=True)
    c.texto("MdP  •  ALFAJOR", a + .18, .64, b - .18, .84, "#e9d9a0")


def fantochin(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1b1b1b")
    c.poli([(a, .55), (b, .25), (b, .75), (a, 1)], "#d62a1e")
    c.texto("FANTOCHÍN", a + .04, .08, b - .04, .5, "#ffd23a", "#1b1b1b", 2)
    c.texto("TRIPLE", a + .5, .6, b - .06, .86, "#ffffff")


def terrabuzzi(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#161616")
    c.rect(a, .68, b, .8, "#b0151c")
    c.texto("Terrabuzzi", a + .06, .12, b - .06, .6, "#f2e6c8")
    c.texto("chocolate negro", a + .2, .82, b - .2, .96, "#c9b37a")


def capitan(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1b2f7a")
    for i in range(14):
        x = a + ((i * 37) % 100) / 100 * (b - a)
        y = ((i * 53) % 100) / 100
        c.elipse(x, y, x + .012 * (b - a) + .006, y + .03, "#ffffff")
    c.elipse(b - .3 * (b - a), .3, b - .06 * (b - a), .95, "#d8d8e0")
    c.elipse(b - .25 * (b - a), .42, b - .11 * (b - a), .78, "#3a4a8a")
    c.texto("CAPITÁN\nDEL COSMOS", a + .04, .08, b - .33 * (b - a), .9, "#ffd84a", "#0e1a48", 2)


def oreco(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1c4fa0")
    for k in range(3):
        x = a + (.06 + k * .09) * (b - a)
        c.elipse(x, .2, x + .16 * (b - a), .8, "#231a16", "#3a2a22", 1)
    c.texto("ORECO", a + .38 * (b - a), .1, b - .04, .7, "#ffffff", grosor=1)
    c.texto("rellenas sabor vainilla", a + .4 * (b - a), .72, b - .06, .92, "#bcd3f2")


def pepitas(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#183c8c")
    c.rect(a, .7, b, 1, "#f0c419")
    for k in range(9):
        x = a + (.05 + (k * .11) % .9) * (b - a)
        c.elipse(x, .74 + (k % 2) * .08, x + .03 * (b - a), .84 + (k % 2) * .08, "#4a2a12")
    c.texto("Pepitas", a + .06, .04, b - .06, .66, "#ffffff", "#0b2766", 2)


def rumbita(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#7a1f2b")
    c.rect(a, .78, b, 1, "#3d1a10")
    c.texto("Rumbita", a + .06, .06, b - .06, .72, "#f4c542", inclinar=-.2)
    c.texto("con coco", a + .3, .8, b - .3, .98, "#f4e7c9")


def sonrisitas(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#e1306c")
    x = a + .05 * (b - a)
    c.elipse(x, .14, x + .2 * (b - a), .86, "#f2c27a")
    c.d.arc(c.r(x + .04 * (b - a), .3, x + .16 * (b - a), .72), 20, 160, fill="#8a3a1a", width=3 * SUPER)
    c.texto("Sonrisitas", a + .3 * (b - a), .1, b - .04, .66, "#ffffff", grosor=1)
    c.texto("frambuesa", a + .4 * (b - a), .7, b - .1, .92, "#ffe0ec")


def criolladas(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#d43a1f")
    c.rect(a, .7, b, 1, "#f2c230")
    c.texto("Criolladas", a + .05, .06, b - .05, .66, "#ffffff", "#7a1a0c", 2)
    c.texto("galletitas de agua  •  CLÁSICAS", a + .1, .74, b - .1, .96, "#7a1a0c")


def expres(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#e6f1f9")
    c.rect(a, 0, a + .16 * (b - a), 1, "#1e63b0")
    c.rect(b - .16 * (b - a), 0, b, 1, "#1e63b0")
    c.texto("Exprés", a + .2 * (b - a), .04, b - .2 * (b - a), .72, "#d22a24", inclinar=-.22)
    c.texto("crackers", a + .3 * (b - a), .72, b - .3 * (b - a), .94, "#1e63b0")


def traviatta(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f3efe2")
    c.rect(a, 0, b, .2, "#1b4c9b")
    c.rect(a, .8, b, 1, "#1b4c9b")
    c.texto("La Traviatta", a + .05, .22, b - .3 * (b - a), .78, "#d1262b")
    c.texto("24\nagujeritos", b - .28 * (b - a), .24, b - .03, .76, "#1b4c9b")


def don_saturno(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f2b02a")
    c.rect(a, .76, b, 1, "#1e2c6b")
    c.texto("Don Saturno", a + .05, .05, b - .05, .72, "#1e2c6b", grosor=1)
    c.texto("bizcochitos de grasa", a + .14, .78, b - .14, .98, "#f2b02a")


def leis(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f7c600")
    c.onda(.66, .04, "#f3a800")
    c.elipse(a + .14, .12, b - .14, .52, "#d71f26", "#ffffff", 3)
    c.rect(a + .04, .26, b - .04, .38, "#ffffff")
    c.rect(a + .05, .27, b - .05, .37, "#d71f26")
    c.texto("Leis", a + .2, .14, b - .2, .5, "#ffde00", "#a0101a", 2)
    for k in range(4):
        x = a + .12 + k * .2
        c.elipse(x, .7 + (k % 2) * .06, x + .18, .82 + (k % 2) * .06, "#f8dc7a", "#d9a830", 1)
    c.texto("CLÁSICAS", a + .2, .88, b - .2, .97, "#a0101a")


def pejuamar(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#c81e2a")
    c.onda(.62, .05, "#1f4fa0", fases=1)
    c.onda(.7, .04, "#ffffff", fases=1)
    c.onda(.76, .04, "#1f4fa0", fases=1)
    c.texto("Pejuamar", a + .06, .12, b - .06, .4, "#ffffff", "#7a0d14", 2)
    c.texto("papas fritas", a + .16, .42, b - .16, .54, "#ffe7a0")


def cuatro_d(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#4b1f8f")
    c.poli([(a, .3), (b, .12), (b, .7), (a, .86)], "#ff7f1f")
    c.texto("4D", a + .1, .14, b - .1, .7, "#ffffff", "#2a0f5a", 4, inclinar=-.2)
    c.texto("SNACKS 4 DIMENSIONES", a + .06, .88, b - .06, .97, "#ffcf6a")


def chitos(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f47a20")
    c.onda(.7, .05, "#e0531a")
    c.texto("Chitos", a + .05, .1, b - .05, .44, "#ffd400", "#5a1a06", 3, inclinar=-.15)
    for k in range(5):
        x = a + .1 + k * .16
        c.d.rounded_rectangle(c.r(x, .5 + (k % 2) * .07, x + .12, .66 + (k % 2) * .07), radius=6 * SUPER, fill="#ff9a3a", outline="#c45a10", width=SUPER)
    c.texto("sabor queso", a + .2, .82, b - .2, .94, "#ffffff")


def palitroques(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1f5fae")
    for k in range(7):
        x = a + .12 + k * .11
        c.poli([(x, .52), (x + .04, .5), (x + .1, .86), (x + .06, .88)], "#e9c27a")
    c.texto("Palitroques", a + .05, .1, b - .05, .4, "#ffffff", "#0b2f66", 2)
    c.texto("salados", a + .3, .9, b - .3, .98, "#ffe7a0")


def mani(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#2f7d3b")
    c.rect(a, 0, b, .14, "#c81e2a")
    for k in range(6):
        x = a + .1 + (k % 3) * .28
        y = .5 + (k // 3) * .18
        c.elipse(x, y, x + .2, y + .12, "#d9a35a", "#8a5a20", 1)
    c.texto("Pejuamar", a + .2, .01, b - .2, .13, "#ffffff")
    c.texto("MANÍ\nsalado", a + .1, .16, b - .1, .48, "#ffe7a0", "#123a18", 2)


def taragua(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#c8202a")
    c.rect(a, .3, b, .58, "#f4ede0")
    c.elipse(a + .25, .62, b - .25, .82, "#2f7d3b")
    c.texto("Taraguá", a + .06, .33, b - .06, .55, "#c8202a", grosor=1)
    c.texto("yerba mate\ncon palo", a + .1, .05, b - .1, .27, "#ffffff")
    c.texto("500 g", a + .25, .86, b - .25, .96, "#ffffff")


def playerito(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f6e27a")
    c.rect(a, .7, b, .78, "#2f7d3b")
    c.rect(a, .78, b, .86, "#1f4fa0")
    c.texto("Playerito", a + .05, .28, b - .05, .5, "#c51f24", grosor=1)
    c.texto("yerba mate\nsuave", a + .1, .52, b - .1, .68, "#2f5a2f")
    c.texto("500 g", a + .25, .88, b - .25, .97, "#1f4fa0")


def reunion(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f2c12e")
    c.rect(a, 0, b, .22, "#8b1e1a")
    c.texto("Reunión", a + .05, .3, b - .05, .52, "#8b1e1a", grosor=1)
    c.texto("SUAVE", a + .2, .03, b - .2, .19, "#f2c12e")
    c.texto("yerba mate\nelaborada", a + .1, .58, b - .1, .76, "#5a2a10")


def la_merce(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1f3a2a")
    c.d.rectangle(c.r(a + .06, .04, b - .06, .96), outline="#e0c068", width=2 * SUPER)
    c.texto("La\nMercé", a + .1, .14, b - .1, .5, "#e0c068", maquina=True)
    c.texto("de campo", a + .15, .56, b - .15, .66, "#f0e4c0")
    c.elipse(a + .3, .72, b - .3, .88, "#e0c068")


def mate_cocido(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#2e6b35")
    c.rect(a, .62, b, 1, "#c8202a")
    c.texto("MATE\nCOCIDO", a + .08, .06, b - .08, .4, "#f4e4b0", grosor=1)
    c.texto("Tranquerita", a + .06, .42, b - .06, .58, "#ffffff")
    c.texto("25 saquitos", a + .15, .7, b - .15, .82, "#ffffff")


def bueldent(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#e8f1f6")
    c.rect(a, .58, b, 1, "#0b5aa8")
    c.poli([(a, .58), (b, .42), (b, .58)], "#0b5aa8")
    c.texto("Bueldent", a + .05, .06, b - .05, .44, "#0b5aa8", grosor=1)
    c.texto("MENTA  •  sin azúcar", a + .08, .64, b - .08, .9, "#7fe0a8")


def toplain(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#102f6a")
    c.rect(a, .7, b, 1, "#c9ccd4")
    c.texto("Topláin", a + .06, .06, b - .06, .64, "#f1f1f1", "#e33", 1)
    c.texto("FRUTILLA", a + .2, .74, b - .2, .96, "#102f6a")


def mogol(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#e0312b")
    for k in range(8):
        x = a + (.04 + k * .12) * (b - a)
        c.elipse(x, .66, x + .09 * (b - a), .94, ["#ffd400", "#3fae3f", "#ff7f1f", "#ffffff"][k % 4])
    c.texto("Mogol", a + .08, .04, b - .08, .62, "#ffe14a", "#7a0d0a", 2)


def roquetas(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#ffd31a")
    for k in range(10):
        x = a + (.03 + k * .095) * (b - a)
        c.elipse(x, .68 + (k % 2) * .1, x + .08 * (b - a), .84 + (k % 2) * .1,
                 ["#d1222b", "#1f4fa0", "#3fae3f", "#ff7f1f", "#7a3a1a"][k % 5])
    c.texto("Roquetas", a + .06, .04, b - .06, .64, "#d1222b", "#ffffff", 2)


def sugus(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#ffffff")
    colores = ["#e2262b", "#f7c600", "#3fae3f", "#ff7f1f", "#1f4fa0", "#9a2a8a"]
    for k in range(6):
        x = a + k / 6 * (b - a)
        c.rect(x, .72, x + (b - a) / 6, 1, colores[k])
        c.rect(x, 0, x + (b - a) / 6, .1, colores[5 - k])
    c.texto("Sugús", a + .08, .12, b - .08, .7, "#1f4fa0", grosor=1)


def buter(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#b7832f")
    c.rect(a, .66, b, 1, "#6a3317")
    c.texto("Buter Tofis", a + .05, .06, b - .05, .6, "#fff5d6", "#6a3317", 1)
    c.texto("caramelos de leche", a + .1, .7, b - .1, .94, "#f2c46a")


def jols(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#0d1e44")
    c.rect(a, .64, b, 1, "#2fa86a")
    c.texto("JOLS", a + .1, .04, b - .1, .6, "#ffffff", grosor=1)
    c.texto("mentol • eucalipto", a + .08, .7, b - .08, .94, "#0d1e44")


def bazuca(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#e83a2f")
    c.rect(a, .3, b, .7, "#ffffff")
    c.texto("Bazuca", a + .06, .32, b - .06, .68, "#1f4fa0", inclinar=-.2)
    c.texto("chicle globo", a + .1, .74, b - .1, .94, "#ffffff")


def tota(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1f4fa7")
    c.rect(a, .74, b, .86, "#d8262b")
    c.texto("Tota", a + .1, .04, b - .1, .7, "#ffffff", grosor=2)
    c.texto("oblea bañada", a + .2, .87, b - .2, .99, "#cfe0ff")


def rodesio(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#d8262b")
    c.rect(a, .66, b, 1, "#f7c41b")
    c.texto("Rodesio", a + .06, .06, b - .06, .62, "#ffffff", "#7a0d0a", 1)
    c.texto("oblea con limón", a + .12, .7, b - .12, .94, "#b3161b")


def bon_y_bon(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f2c230")
    c.elipse(a + .04 * (b - a), .12, a + .26 * (b - a), .88, "#6a3a18", "#c8102e", 2)
    c.texto("Bon y Bon", a + .3 * (b - a), .08, b - .04, .66, "#c8102e", inclinar=-.18)
    c.texto("bombón relleno", a + .34 * (b - a), .7, b - .06, .92, "#6a3a18")


def mantequel(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1b3f93")
    c.rect(a, .7, b, .84, "#e2242c")
    c.texto("Mantequel", a + .05, .06, b - .05, .66, "#ffffff", grosor=1)
    c.texto("postre de maní", a + .2, .86, b - .2, .99, "#ffffff")


def cola_coca(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#d7141f")
    c.onda(.7, .07, "#ffffff", fases=1)
    c.onda(.78, .06, "#d7141f", fases=1)
    c.texto("Cola-Coca", a + .06, .08, b - .06, .64, "#ffffff", inclinar=-.25)


def esprait(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#0f8a46")
    c.poli([(a, 1), (a + .5 * (b - a), .62), (b, 1)], "#f6e24a")
    c.texto("Esprait", a + .08, .06, b - .08, .6, "#ffffff", "#0a4f8a", 2)


def fanti(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1e3f9b")
    c.elipse(a + .06 * (b - a), .14, a + .3 * (b - a), .86, "#ff8a1c")
    c.texto("Fanti", a + .32 * (b - a), .06, b - .06, .7, "#ff8a1c", "#ffffff", 2, inclinar=-.15)
    c.texto("NARANJA", a + .38 * (b - a), .72, b - .1, .94, "#ffffff")


def siete_op(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1b8a3c")
    c.elipse(b - .3 * (b - a), .2, b - .08 * (b - a), .86, "#e2262b")
    c.texto("Siete Op", a + .06, .1, b - .32 * (b - a), .72, "#ffffff", grosor=1)
    c.texto("lima-limón", a + .08, .74, b - .34 * (b - a), .94, "#d8f4c0")


def toritos(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f3d64a")
    c.rect(a, 0, b, .22, "#e86b8b")
    c.rect(a, .82, b, 1, "#e86b8b")
    c.texto("Paso de los\nToritos", a + .05, .2, b - .05, .82, "#1a3a7a", grosor=1)


def manaus(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#c4161c")
    c.rect(a, .72, b, .8, "#ffd200")
    c.texto("MANÁUS", a + .06, .08, b - .06, .66, "#ffd200", "#6a0a0c", 2)
    c.texto("COLA  •  3 LITROS", a + .1, .82, b - .1, .98, "#ffffff")


def livite(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f4f0f2")
    c.onda(.66, .06, "#e85a8a", fases=1)
    c.texto("Livité", a + .08, .04, b - .08, .58, "#7a2a6a", inclinar=-.15)
    c.texto("pomelo rosado", a + .14, .76, b - .14, .96, "#ffffff")


def cepita(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f57c00")
    c.elipse(a + .05 * (b - a), .14, a + .27 * (b - a), .86, "#ffb000", "#c45a00", 1)
    c.poli([(a + .14 * (b - a), .14), (a + .22 * (b - a), .02), (a + .24 * (b - a), .14)], "#3fae3f")
    c.texto("Cepíta", a + .3 * (b - a), .06, b - .05, .66, "#ffffff", inclinar=-.15)
    c.texto("jugo de naranja", a + .34 * (b - a), .7, b - .08, .94, "#fff2cc")


def villavicenzo(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f5f7fa")
    c.poli([(a, .9), (a + .2 * (b - a), .5), (a + .3 * (b - a), .64), (a + .45 * (b - a), .38),
            (a + .7 * (b - a), .9)], "#1e4f8f")
    c.poli([(a + .4 * (b - a), .45), (a + .45 * (b - a), .38), (a + .5 * (b - a), .47)], "#ffffff")
    c.texto("Villavicenzo", a + .05, .04, b - .05, .36, "#0f3c7a")
    c.texto("sin gas", a + .7 * (b - a), .6, b - .05, .86, "#3a7ac8")


def villa_norte(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#3aa0d8")
    c.onda(.7, .05, "#ffffff", fases=2)
    c.texto("Villa del\nNorte", a + .08, .04, b - .08, .66, "#ffffff", "#1a5a8a", 1)


def gatorrey(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#151515")
    c.poli([(a + .1 * (b - a), .1), (a + .26 * (b - a), .1), (a + .2 * (b - a), .45), (a + .3 * (b - a), .45),
            (a + .1 * (b - a), .92), (a + .16 * (b - a), .55), (a + .07 * (b - a), .55)], "#f47a20")
    c.texto("GATORREY", a + .32 * (b - a), .1, b - .04, .64, "#ffffff", grosor=1)
    c.texto("naranja", a + .4 * (b - a), .7, b - .1, .92, "#9be04a")


def spid(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1a3c8f")
    c.poli([(a, .7), (b, .3), (b, .5), (a, .9)], "#d0d4dc")
    c.poli([(a, .78), (b, .38), (b, .44), (a, .84)], "#e2262b")
    c.texto("SPID", a + .1, .04, b - .1, .5, "#f2f2f2", "#0a1a4a", 2, inclinar=-.25)
    c.texto("energizante", a + .1, .84, b - .1, .99, "#ffffff")


def kilmes(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f2f2ec")
    c.rect(a, .14, b, .3, "#7fb6e0")
    c.rect(a, .7, b, .86, "#7fb6e0")
    c.rect(a + .16 * (b - a), 0, b - .16 * (b - a), 1, "#1a3f8c")
    c.texto("Kilmes", a + .2 * (b - a), .12, b - .2 * (b - a), .62, "#ffffff", grosor=1)
    c.texto("CERVEZA", a + .28 * (b - a), .66, b - .28 * (b - a), .86, "#f2f2ec")


def brama(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#c4121a")
    c.rect(a, .76, b, .84, "#ffffff")
    c.texto("BRAMA", a + .1, .1, b - .1, .7, "#ffffff", grosor=1)
    c.texto("chopp", a + .3, .86, b - .3, .99, "#ffffff")


def fernet(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f1e6c4")
    c.rect(a, 0, b, .12, "#c4121a")
    c.d.rectangle(c.r(a + .04, .16, b - .04, .96), outline="#222", width=SUPER)
    c.texto("FERNET\nBRANCO", a + .08, .18, b - .08, .74, "#151515", grosor=1)
    c.texto("Milán  •  Bs. As.", a + .1, .78, b - .1, .92, "#c4121a")


def termidol(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#7b1f2a")
    c.rect(a, .3, b, .56, "#efe2c0")
    c.texto("Termidol", a + .06, .32, b - .06, .54, "#7b1f2a", grosor=1)
    c.texto("vino tinto\nde mesa", a + .1, .6, b - .1, .8, "#efe2c0")
    c.texto("1 L", a + .3, .06, b - .3, .24, "#efe2c0")


def marlbro(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f7f5ef")
    c.poli([(a, 0), (b, 0), (b, .5), (a + .5 * (b - a), .32), (a, .5)], "#d0141c")
    c.texto("Marlbro", a + .05, .56, b - .05, .76, "#151515")
    c.texto("20 cigarrillos", a + .15, .8, b - .15, .9, "#555")


def norris(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f3efe6")
    c.rect(a, .52, b, .78, "#1b2d5e")
    c.elipse(a + .32, .1, b - .32, .44, "#c9a24a")
    c.texto("Philip\nNorris", a + .08, .54, b - .08, .76, "#ffffff")


def locky(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f5f4ef")
    c.elipse(a + .12, .16, b - .12, .74, "#d0141c", "#151515", 2)
    c.elipse(a + .24, .26, b - .24, .64, "#f5f4ef")
    c.texto("LOCKY", a + .26, .34, b - .26, .56, "#151515")
    c.texto("Estraik", a + .2, .8, b - .2, .94, "#151515")


def yoqui(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f5f4ef")
    c.rect(a, .1, b, .2, "#1b3f93")
    c.rect(a, .22, b, .28, "#d0141c")
    c.texto("Yoqui\nClú", a + .1, .36, b - .1, .76, "#1b3f93")
    c.texto("suaves", a + .25, .82, b - .25, .92, "#d0141c")


def derbi(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#1d3f8a")
    c.rect(a, .6, b, 1, "#d0141c")
    c.texto("Derbi", a + .1, .16, b - .1, .5, "#ffffff")
    c.texto("box 20", a + .25, .7, b - .25, .86, "#ffffff")


def elaion(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#dfe3e6")
    c.rect(a, .18, b, .46, "#1d3f8a")
    c.rect(a, .46, b, .5, "#e2262b")
    c.texto("YPE", a + .3, .02, b - .3, .16, "#1d3f8a")
    c.texto("Elaión", a + .06, .2, b - .06, .44, "#ffffff")
    c.texto("SAE 15W-40\n1 litro", a + .12, .56, b - .12, .8, "#1d3f8a")


def arbolito(c, a=0, b=1):
    # Recortado: lo transparente no se dibuja.
    c.poli([(.5, .02), (.92, .34), (.74, .34), (.98, .62), (.72, .62), (.96, .86), (.04, .86),
            (.28, .62), (.02, .62), (.26, .34), (.08, .34)], "#1f7a3a")
    c.rect(.42, .86, .58, 1, "#1f7a3a")
    c.texto("Arbolito", .2, .52, .8, .64, "#ffffff")
    c.texto("PINO", .3, .68, .7, .8, "#c8f0a0")
    c.elipse(.46, .06, .54, .12, "#f0f0f0")


def frigorin(c, a=0, b=1):
    c.rect(a, 0, b, 1, "#f6f2e8")
    c.rect(a, .78, b, 1, "#1f4fa0")
    c.elipse(.03, .1, .2, .74, "#e2262b")
    c.texto("Frigorín", .22, .04, .74, .74, "#e2262b", grosor=2, inclinar=-.12)
    c.texto("Palito\nBombón", .76, .08, .98, .72, "#1f4fa0")
    c.texto("HELADOS  •  $ 1,50", .1, .8, .9, .98, "#ffffff")


def caja_carton(marca, texto, color):
    def dibujar(c, a=0, b=1):
        c.rect(0, 0, 1, 1, "#b48c5b")
        for k in range(30):
            c.rect(0, k / 30, 1, k / 30 + .006, "#a8804f")
        c.rect(.04, .14, .62, .86, "#c8a576")
        c.texto(marca, .06, .16, .6, .62, color)
        c.texto(texto, .66, .16, .97, .5, "#3a2a1a")
        c.texto("FRÁGIL  ↑↑", .66, .56, .97, .84, "#3a2a1a")
    return dibujar


def envolvente(dibujo):
    """La etiqueta de botella o lata repite el logo dos veces alrededor."""
    def dibujar(c, a=0, b=1):
        dibujo(c, 0, .5)
        dibujo(c, .5, 1)
    return dibujar


def tira(dibujo):
    """Golosina vista desde arriba: el logo va girado a lo largo."""
    return ("girar", dibujo)


# id, formato, dibujo, color de caja (lados), nombre para el que la agarra
PRODUCTOS = [
    ("jorgelin", "exhibidor", jorgelin, "#3b1f12", "alfajor Jorgelín"),
    ("guaymayen", "exhibidor", guaymayen, "#f4f1e8", "alfajor Guaymayén"),
    ("habana", "exhibidor", habana, "#2a1a14", "alfajor Habana MdP"),
    ("fantochin", "exhibidor", fantochin, "#1b1b1b", "alfajor Fantochín triple"),
    ("terrabuzzi", "exhibidor", terrabuzzi, "#161616", "alfajor Terrabuzzi"),
    ("capitan", "exhibidor", capitan, "#1b2f7a", "alfajor Capitán del Cosmos"),
    ("oreco", "paquete", oreco, "#1c4fa0", "galletitas Oreco"),
    ("pepitas", "paquete", pepitas, "#183c8c", "galletitas Pepitas"),
    ("rumbita", "paquete", rumbita, "#7a1f2b", "galletitas Rumbita"),
    ("sonrisitas", "paquete", sonrisitas, "#e1306c", "galletitas Sonrisitas"),
    ("criolladas", "paquete", criolladas, "#d43a1f", "galletitas Criolladas"),
    ("expres", "paquete", expres, "#1e63b0", "galletitas Exprés"),
    ("traviatta", "paquete", traviatta, "#1b4c9b", "galletitas La Traviatta"),
    ("don_saturno", "paquete", don_saturno, "#f2b02a", "bizcochitos Don Saturno"),
    ("leis", "bolsa", leis, "#f7c600", "papas Leis"),
    ("pejuamar", "bolsa", pejuamar, "#c81e2a", "papas Pejuamar"),
    ("cuatro_d", "bolsa", cuatro_d, "#4b1f8f", "snack 4D"),
    ("chitos", "bolsa", chitos, "#f47a20", "Chitos"),
    ("palitroques", "bolsa", palitroques, "#1f5fae", "Palitroques"),
    ("mani", "bolsa", mani, "#2f7d3b", "maní Pejuamar"),
    ("taragua", "yerba", taragua, "#c8202a", "yerba Taraguá"),
    ("playerito", "yerba", playerito, "#f6e27a", "yerba Playerito"),
    ("reunion", "yerba", reunion, "#f2c12e", "yerba Reunión"),
    ("la_merce", "yerba", la_merce, "#1f3a2a", "yerba La Mercé"),
    ("mate_cocido", "yerba", mate_cocido, "#2e6b35", "mate cocido Tranquerita"),
    ("elaion", "yerba", elaion, "#dfe3e6", "aceite Elaión"),
    ("termidol", "yerba", termidol, "#7b1f2a", "vino Termidol"),
    ("bueldent", "exhibidor", bueldent, "#0b5aa8", "chicles Bueldent"),
    ("toplain", "exhibidor", toplain, "#102f6a", "chicles Topláin"),
    ("mogol", "exhibidor", mogol, "#e0312b", "gomitas Mogol"),
    ("roquetas", "exhibidor", roquetas, "#ffd31a", "Roquetas"),
    ("sugus", "exhibidor", sugus, "#ffffff", "caramelos Sugús"),
    ("buter", "exhibidor", buter, "#b7832f", "Buter Tofis"),
    ("jols", "exhibidor", jols, "#0d1e44", "pastillas Jols"),
    ("bazuca", "exhibidor", bazuca, "#e83a2f", "chicle Bazuca"),
    ("tota", "exhibidor", tota, "#1f4fa7", "oblea Tota"),
    ("rodesio", "exhibidor", rodesio, "#d8262b", "oblea Rodesio"),
    ("bon_y_bon", "exhibidor", bon_y_bon, "#f2c230", "bombón Bon y Bon"),
    ("mantequel", "exhibidor", mantequel, "#1b3f93", "Mantequel"),
    ("arbolito", "arbolito", arbolito, "#1f7a3a", "aromatizante Arbolito"),
    ("cola_coca", "botella", envolvente(cola_coca), "#2a120a", "Cola-Coca"),
    ("esprait", "botella", envolvente(esprait), "#8ac79a", "Esprait"),
    ("fanti", "botella", envolvente(fanti), "#f07f15", "Fanti naranja"),
    ("siete_op", "botella", envolvente(siete_op), "#a6d8a0", "Siete Op"),
    ("toritos", "botella", envolvente(toritos), "#efe4b0", "Paso de los Toritos"),
    ("manaus", "botella", envolvente(manaus), "#3a160e", "Manáus cola"),
    ("livite", "botella", envolvente(livite), "#f3dde2", "Livité"),
    ("cepita", "botella", envolvente(cepita), "#f39a1c", "jugo Cepíta"),
    ("villavicenzo", "botella", envolvente(villavicenzo), "#cfe6f0", "agua Villavicenzo"),
    ("villa_norte", "botella", envolvente(villa_norte), "#cfe6f0", "agua Villa del Norte"),
    ("gatorrey", "botella", envolvente(gatorrey), "#f9a03a", "Gatorrey"),
    ("kilmes", "botella", envolvente(kilmes), "#4a2a10", "cerveza Kilmes"),
    ("brama", "botella", envolvente(brama), "#4a2a10", "cerveza Brama"),
    ("fernet", "botella", envolvente(fernet), "#151a14", "Fernet Branco"),
    ("lata_cola", "lata", envolvente(cola_coca), "#d7141f", "lata de Cola-Coca"),
    ("lata_spid", "lata", envolvente(spid), "#1a3c8f", "lata de Spid"),
    ("lata_fanti", "lata", envolvente(fanti), "#1e3f9b", "lata de Fanti"),
    ("lata_esprait", "lata", envolvente(esprait), "#0f8a46", "lata de Esprait"),
    ("lata_kilmes", "lata", envolvente(kilmes), "#1a3f8c", "lata de Kilmes"),
    ("marlbro", "atado", marlbro, "#f7f5ef", "atado de Marlbro"),
    ("norris", "atado", norris, "#f3efe6", "atado de Philip Norris"),
    ("locky", "atado", locky, "#f5f4ef", "atado de Locky Estraik"),
    ("yoqui", "atado", yoqui, "#f5f4ef", "atado de Yoqui Clú"),
    ("derbi", "atado", derbi, "#1d3f8a", "atado de Derbi"),
    ("tira_bueldent", "tira", tira(bueldent), "#0b5aa8", "Bueldent"),
    ("tira_toplain", "tira", tira(toplain), "#102f6a", "Topláin"),
    ("tira_jols", "tira", tira(jols), "#0d1e44", "Jols"),
    ("tira_sugus", "tira", tira(sugus), "#ffffff", "Sugús"),
    ("tira_buter", "tira", tira(buter), "#b7832f", "Buter Tofis"),
    ("tira_tota", "tira", tira(tota), "#1f4fa7", "Tota"),
    ("tira_rodesio", "tira", tira(rodesio), "#d8262b", "Rodesio"),
    ("tira_mogol", "tira", tira(mogol), "#e0312b", "Mogol"),
    ("unidad_jorgelin", "unidad", jorgelin, "#3b1f12", "alfajor Jorgelín"),
    ("unidad_guaymayen", "unidad", guaymayen, "#f4f1e8", "alfajor Guaymayén"),
    ("chicle_bueldent", "chicle", tira(bueldent), "#0b5aa8", "chicles Bueldent"),
    ("frigorin", "cartel", frigorin, "#f6f2e8", "Frigorín"),
    ("caja_jorgelin", "caja", caja_carton("Jorgelín", "12 x 50 g\nALFAJORES", "#7a1a0c"), "#b48c5b", "caja de alfajores"),
    ("caja_criolladas", "caja", caja_carton("Criolladas", "20 paq.\nGALLETITAS", "#a32a14"), "#b48c5b", "caja de galletitas"),
    ("caja_cola", "caja", caja_carton("Cola-Coca", "6 x 1,5 L\nGASEOSAS", "#b3121a"), "#b48c5b", "caja de gaseosas"),
]


def pintar(formato, dibujo):
    girar = isinstance(dibujo, tuple)
    if girar:
        dibujo = dibujo[1]
        w, h = FORMATOS[formato]
        FORMATOS["_girado"] = (h, w)
        c = Lienzo("_girado", (0, 0, 0, 0))
    else:
        c = Lienzo(formato, (0, 0, 0, 0))
    dibujo(c)
    img = c.img
    if girar:
        img = img.rotate(90, expand=True)
    return img


def pegar(atlas, img, n, recorte):
    lado = CELDA - 2 * MARGEN
    img = img.resize((lado, lado), Image.LANCZOS)
    x, y = (n % COLUMNAS) * CELDA, (n // COLUMNAS) * CELDA
    if not recorte:
        # El margen repite el borde para que el mipmap no mezcle celdas vecinas.
        borde = img.resize((CELDA, CELDA), Image.NEAREST)
        atlas.paste(borde, (x, y))
    atlas.paste(img, (x + MARGEN, y + MARGEN))


def main():
    filas = math.ceil(len(PRODUCTOS) / COLUMNAS)
    atlas = Image.new("RGBA", (CELDA * COLUMNAS, CELDA * filas), (0, 0, 0, 0))
    lineas = []
    for n, (id_, formato, dibujo, color, nombre) in enumerate(PRODUCTOS):
        pegar(atlas, pintar(formato, dibujo), n, formato == "arbolito")
        lineas.append('\t"%s":{"celda":%d,"color":"%s","nombre":"%s"},' % (id_, n, color, nombre))
    destino = RAIZ / "juego/texturas"
    destino.mkdir(exist_ok=True)
    atlas.save(destino / "etiquetas.png", optimize=True)
    texto = ["extends RefCounted",
             "## Generado por herramientas/etiquetas.py: no editar a mano.",
             "## Marcas de la góndola (parodias de 2006). Celda del atlas texturas/etiquetas.png,",
             "## color de los lados de la caja y nombre que ve el que lo agarra.",
             "const COLUMNAS := %d" % COLUMNAS,
             "const FILAS := %d" % filas,
             "const MARGEN := %f" % (MARGEN / CELDA),
             "const PRODUCTOS := {"] + lineas + ["}", ""]
    (RAIZ / "juego/marcas.gd").write_text("\n".join(texto), encoding="utf-8")
    print("%d etiquetas en %dx%d" % (len(PRODUCTOS), atlas.width, atlas.height))


if __name__ == "__main__":
    main()
