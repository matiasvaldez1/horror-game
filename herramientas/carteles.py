#!/usr/bin/env python3
"""Carteles de afuera y de los locales chicos: los pinta en un atlas y arma la tabla para Godot.

Uso:
  python3 herramientas/carteles.py              atlas + tabla
  python3 herramientas/carteles.py --muestras   además cada cartel suelto en /tmp/carteles/<id>.png
  después: /Applications/Godot.app/Contents/MacOS/Godot --headless --import --path juego

Salidas:
  juego/texturas/carteles.png  atlas RGBA con mipmaps (el alfa recorta lo que es pintura sobre pared)
  juego/carteles.gd            celda UV, tamaño en metros, brillo, recorte, puntos y leyenda de cada cartel

Los textos grandes salen de juego/copy/textos.md (claves `cartel.*`): se corrige el texto ahí y se
vuelve a correr la herramienta. La letra chica que nadie lee de lejos (fixture, días del almanaque,
renglones de la planilla) vive acá. Nada de marcas reales: todo es parodia o inventado.

Agregar un cartel nuevo (por ejemplo para juego/afueras.gd):
  1. Sumar una línea a CARTELES con cartel(id, ancho_m, alto_m, estilo, textos=[...], ...).
     Estilos (ver ESTILOS): chapa_pintada, pared_pintada, carton, esmaltada, vinilo, caja_luz,
     estencil, vial, pizarra, papel. Opciones comunes:
       textos   claves de textos.md (o literales entre comillas, sin punto) en el orden del estilo
       color/fondo/tinta   colores del estilo      luz      brillo de la emisión (0 = apagado)
       desgaste 0..1 (óxido, saltado, sol, mugre)  semilla  para variar el azar
       dibujo   función(L, spec) para lo que el estilo no trae (íconos, grillas)
  2. Correr la herramienta y el import de Godot.
  3. En el script: g.letrero(padre, "id", pos, yaw) pone el plano; g.bastidor(), g.poste() y
     g.mensula() arman el marco, el poste o la ménsula de chapa con tornillos (taller.gd).
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
JUEGO = RAIZ / "juego"
FUENTES = JUEGO / "fuentes"
ATLAS = JUEGO / "texturas/carteles.png"
TABLA = JUEGO / "carteles.gd"
TEXTOS = JUEGO / "copy/textos.md"
ANCHO_ATLAS = 2048
PX_M = 260          # píxeles por metro de chapa, salvo que el cartel pida otra cosa
LADO_MAX = 1536     # ningún cartel pasa de esto de largo
LADO_MIN = 96
SUPER = 2           # se pinta al doble y se achica: bordes limpios
RELLENO = 8         # píxeles entre celdas (se estira el borde para que el mipmap no mezcle)

AZUL_YPN = "#17377f"
BLANCO_YPN = "#e3e6e3"
AMARILLO_YPN = "#f0b21e"
OXIDO = ("#5a2412", "#8a4320", "#b0632f")


# --- textos -------------------------------------------------------------------
def leer_textos():
    datos, clave, lineas = {}, "", []

    def guardar():
        if clave:
            while lineas and not lineas[0]:
                lineas.pop(0)
            while lineas and not lineas[-1]:
                lineas.pop()
            datos[clave] = "\n".join(lineas)

    for crudo in TEXTOS.read_text(encoding="utf-8").split("\n"):
        linea = crudo.rstrip("\r").rstrip(" \t")
        if (linea.startswith("`") and linea.endswith("`") and " " not in linea) or linea.startswith("#"):
            guardar()
            clave, lineas = (linea.strip("`"), []) if linea.startswith("`") else ("", [])
        elif clave and not linea.startswith(">"):
            lineas.append(linea)
    guardar()
    return datos


TEXTOS_JUEGO = leer_textos()


def texto(ref):
    """Clave de textos.md (lleva un punto) o literal."""
    if "." in ref and " " not in ref and ref in TEXTOS_JUEGO:
        return TEXTOS_JUEGO[ref]
    if "." in ref and " " not in ref and ref.split(".")[0] == "cartel":
        raise SystemExit(f"falta la clave {ref} en {TEXTOS}")
    return ref


def compacto(t):
    """Los Label3D separaban con varios espacios; pintado, uno alcanza."""
    return "\n".join(" ".join(l.split()) for l in t.split("\n"))


# --- fuentes ------------------------------------------------------------------
_FUENTES = {}
ARCHIVOS = {
    "cartel": ("Oswald-Variable.ttf", 700),
    "cartel_fino": ("Oswald-Variable.ttf", 500),
    "vial": ("BarlowSemiCondensed-Medium.ttf", 0),
    "mano": ("Caveat-Variable.ttf", 700),
    "mano_fina": ("Caveat-Variable.ttf", 500),
    "maquina": ("SpecialElite-Regular.ttf", 0),
}


def fuente(nombre, tam):
    tam = max(6, int(tam))
    clave = (nombre, tam)
    if clave not in _FUENTES:
        archivo, peso = ARCHIVOS[nombre]
        f = ImageFont.truetype(str(FUENTES / archivo), tam)
        if peso:
            f.set_variation_by_axes([peso])
        _FUENTES[clave] = f
    return _FUENTES[clave]


def alto_mayus(f):
    b = f.getbbox("H", anchor="ls")
    return -b[1]


# --- ruido --------------------------------------------------------------------
def ruido(w, h, grano, rng, octavas=3, estirar=(1.0, 1.0)):
    """Ruido suave en gris (0..255). `estirar` alarga la mancha en x o en y (pinceladas, chorreado)."""
    salida = None
    for o in range(octavas):
        g = max(1.0, grano / (2 ** o))
        gx, gy = g * estirar[0], g * estirar[1]
        sw, sh = max(2, int(w / gx) + 2), max(2, int(h / gy) + 2)
        chico = Image.new("L", (sw, sh))
        chico.putdata([rng.randrange(256) for _ in range(sw * sh)])
        grande = chico.resize((int(sw * gx) + 1, int(sh * gy) + 1), Image.BICUBIC).crop((0, 0, w, h))
        salida = grande if salida is None else Image.blend(salida, grande, 1.0 / (o + 1.6))
    lo, hi = salida.getextrema()
    if hi > lo:
        salida = salida.point(lambda v: int((v - lo) * 255 / (hi - lo)))
    return salida


def rampa(img, a, b):
    """0 por debajo de `a`, 255 por encima de `b`, lineal en el medio."""
    if b <= a:
        b = a + 1
    return img.point(lambda v: 0 if v <= a else (255 if v >= b else int((v - a) * 255 / (b - a))))


def escalar(img, k):
    return img.point(lambda v: int(min(255, v * k)))


def solido(tam, color, modo="RGB"):
    return Image.new(modo, tam, color)


def mezclar(a, b, t):
    ca, cb = Image.new("RGB", (1, 1), a).getpixel((0, 0)), Image.new("RGB", (1, 1), b).getpixel((0, 0))
    return "#%02x%02x%02x" % tuple(int(ca[i] + (cb[i] - ca[i]) * t) for i in range(3))


# --- lienzo -------------------------------------------------------------------
class Lienzo:
    """Un cartel en píxeles (al doble). RGB y alfa por separado para poder gastar cada uno."""

    def __init__(self, spec):
        self.spec = spec
        w, h = spec["tam"]
        px = spec.get("px", PX_M)
        lado = max(w, h) * px
        k = min(1.0, LADO_MAX / lado) if lado > LADO_MAX else max(1.0, LADO_MIN / min(w, h) / px)
        self.salida = (max(16, round(w * px * k)), max(16, round(h * px * k)))
        self.w, self.h = self.salida[0] * SUPER, self.salida[1] * SUPER
        self.rng = random.Random(spec["id"] + str(spec.get("semilla", 0)))
        self.rgb = Image.new("RGB", (self.w, self.h), spec.get("fondo", "#808080"))
        self.alfa = Image.new("L", (self.w, self.h), 255)
        self.d = ImageDraw.Draw(self.rgb)
        self.puntos = {}

    @property
    def tam(self):
        return (self.w, self.h)

    def p(self, x, y):
        return (x * self.w, y * self.h)

    def caja(self, x0, y0, x1, y1):
        return (x0 * self.w, y0 * self.h, x1 * self.w, y1 * self.h)

    def mascara(self):
        return Image.new("L", self.tam, 0)

    def pintar(self, color, mascara):
        """Color (o imagen RGB) donde la máscara lo deja."""
        capa = color if isinstance(color, Image.Image) else solido(self.tam, color)
        # Siempre sobre la misma imagen: los ImageDraw que tenga un dibujo a mano siguen sirviendo.
        self.rgb.paste(capa, (0, 0), mascara)

    def multiplicar(self, color, mascara):
        capa = Image.composite(solido(self.tam, color), solido(self.tam, "#ffffff"), mascara)
        self.rgb.paste(ImageChops.multiply(self.rgb, capa))

    def punto(self, nombre, x, y):
        """Un lugar del cartel (0..1) que el juego necesita: queda en metros desde el centro, +y arriba."""
        w, h = self.spec["tam"]
        self.puntos[nombre] = ((x - 0.5) * w, (0.5 - y) * h)

    # --- letras ---------------------------------------------------------------
    def letras(self, txt, caja, nombre="cartel", alinear="m", interlinea=0.32, espacio=0.0,
               temblor=0.0, estencil=False, tam=None, ancho=1.0):
        """Máscara con el texto lo más grande posible en `caja` (0..1). `temblor` mueve cada letra como
        pintada a mano; `estencil` corta los puentes de la plantilla; `ancho` angosta la letra."""
        x0, y0, x1, y1 = self.caja(*caja)
        lineas = txt.split("\n")
        n = len(lineas)
        cw, ch = x1 - x0, y1 - y0
        if tam is None:
            tam = ch * 1.6
            while tam > 8:
                f = fuente(nombre, tam)
                cap = alto_mayus(f)
                anchos = [self._ancho(f, l, tam * espacio) * ancho for l in lineas]
                if max(anchos) <= cw and cap * (n + (n - 1) * interlinea) <= ch:
                    break
                tam *= 0.95
        else:
            tam *= SUPER
        f = fuente(nombre, tam)
        cap = alto_mayus(f)
        total = cap * (n + (n - 1) * interlinea)
        m = self.mascara()
        y = y0 + (ch - total) / 2 + cap
        for linea in lineas:
            largo = self._ancho(f, linea, tam * espacio) * ancho
            x = x0 if alinear == "i" else (x1 - largo if alinear == "d" else x0 + (cw - largo) / 2)
            self._linea(m, f, linea, x, y, tam, espacio, temblor, estencil, ancho)
            y += cap * (1 + interlinea)
        return m

    def _ancho(self, f, linea, esp):
        return f.getlength(linea) + esp * max(0, len(linea) - 1)

    def _linea(self, m, f, linea, x, y, tam, espacio, temblor, estencil, ancho):
        r = self.rng
        for c in linea:
            av = f.getlength(c)
            if c != " ":
                lado = int(tam * 1.8)
                g = Image.new("L", (lado, lado), 0)
                gd = ImageDraw.Draw(g)
                ox, oy = lado * 0.2, lado * 0.72
                gd.text((ox, oy), c, font=f, fill=255, anchor="ls")
                if estencil:
                    _puentes(gd, f, c, ox, oy, tam)
                if ancho != 1.0:
                    g = g.resize((max(1, int(lado * ancho)), lado), Image.BICUBIC)
                    ox *= ancho
                if temblor:
                    giro = r.uniform(-1, 1) * temblor * 4.0
                    g = g.rotate(giro, Image.BICUBIC, center=(ox + av * ancho / 2, oy - tam * 0.35))
                    dy = r.uniform(-1, 1) * temblor * tam * 0.04
                    dx = r.uniform(-1, 1) * temblor * tam * 0.02
                else:
                    dx = dy = 0
                destino = (int(x - ox + dx), int(y - oy + dy))
                capa = Image.new("L", self.tam, 0)
                capa.paste(g, destino)
                m.paste(ImageChops.lighter(m, capa))
            x += (av + tam * espacio) * ancho

    # --- desgaste -------------------------------------------------------------
    def bordes(self, ancho):
        """Máscara clara cerca de los bordes: ahí empieza el óxido y se junta la mugre."""
        m = Image.new("L", self.tam, 255)
        a = max(1, int(ancho))
        ImageDraw.Draw(m).rectangle((a, a, self.w - a, self.h - a), fill=0)
        return m.filter(ImageFilter.GaussianBlur(a * 0.7))

    def oxido(self, cantidad, bordes=0.06, abajo=0.4, huecos=()):
        """Óxido que come la pintura desde los bordes, el canto de abajo y los agujeros."""
        if cantidad <= 0:
            return
        r = self.rng
        n = ruido(self.w, self.h, self.h * 0.18, r, 4)
        base = self.bordes(min(self.w, self.h) * bordes)
        grad = Image.linear_gradient("L").resize(self.tam)
        base = ImageChops.lighter(base, escalar(grad, abajo))
        for (x, y, rad) in huecos:
            hueco = Image.new("L", self.tam, 0)
            cx, cy = self.p(x, y)
            rr = rad * min(self.w, self.h)
            ImageDraw.Draw(hueco).ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=255)
            base = ImageChops.lighter(base, hueco.filter(ImageFilter.GaussianBlur(rr * 0.8)))
        mezcla = ImageChops.multiply(escalar(base, 1.4), escalar(n, 1.2))
        umbral = 150 - cantidad * 110
        m = rampa(mezcla, umbral, umbral + 30)
        tono = ruido(self.w, self.h, self.h * 0.05, r, 3)
        capa = Image.composite(solido(self.tam, OXIDO[2]), solido(self.tam, OXIDO[0]), tono)
        capa = Image.blend(capa, solido(self.tam, OXIDO[1]), 0.35)
        # Halo marrón alrededor de la zona oxidada: la pintura se tiñe antes de saltar.
        halo = rampa(mezcla, umbral - 45, umbral)
        self.multiplicar("#b98a6a", escalar(halo, 0.6))
        self.pintar(capa, m)
        return m

    def saltado(self, cantidad, debajo="#2b2b2b", tam=0.05, borde="#1a1512"):
        """Pintura saltada en escamas: deja ver la base (chapa, imprimación) con un filo oscuro."""
        if cantidad <= 0:
            return
        r = self.rng
        n = ruido(self.w, self.h, min(self.w, self.h) * tam, r, 3)
        n2 = ruido(self.w, self.h, min(self.w, self.h) * tam * 4, r, 2)
        mezcla = ImageChops.multiply(n, escalar(n2, 1.3))
        umbral = 235 - cantidad * 90
        m = rampa(mezcla, umbral, umbral + 6)
        filo = rampa(mezcla, umbral - 14, umbral).filter(ImageFilter.GaussianBlur(1.2))
        self.multiplicar(borde, escalar(filo, 0.55))
        self.pintar(debajo, m)
        return m

    def chorreado(self, desde, color, largo=0.5, ancho=0.006, fuerza=0.7):
        """Chorreaduras verticales que bajan desde cada punto (tornillos, el canto de arriba)."""
        r = self.rng
        m = self.mascara()
        d = ImageDraw.Draw(m)
        for (x, y) in desde:
            for _ in range(r.randint(1, 3)):
                cx, cy = self.p(x + r.uniform(-0.01, 0.01), y)
                l = largo * self.h * r.uniform(0.4, 1.0)
                a = max(1.5, ancho * self.w * r.uniform(0.6, 1.4))
                pasos = 24
                for i in range(pasos):
                    t = i / pasos
                    w = a * (1 - t * 0.7)
                    yy = cy + l * t
                    d.ellipse((cx - w, yy - w, cx + w, yy + w), fill=int(255 * fuerza * (1 - t) ** 0.6))
                    cx += r.uniform(-0.4, 0.4)
        m = m.filter(ImageFilter.GaussianBlur(ancho * self.w * 0.4))
        self.multiplicar(color, m)

    def mugre(self, cantidad, color="#3b3026", abajo=0.7):
        """Hollín y tierra: más en el canto de abajo y en los bordes."""
        r = self.rng
        n = ruido(self.w, self.h, self.h * 0.3, r, 4)
        grad = Image.linear_gradient("L").resize(self.tam)
        m = ImageChops.multiply(ImageChops.lighter(escalar(grad, abajo), self.bordes(min(self.w, self.h) * 0.08)), n)
        self.multiplicar(color, escalar(m, cantidad * 1.6))

    def sol(self, cantidad, color="#efe6d2"):
        """El sol se come los colores: todo tira a un gris lavado, más arriba que abajo."""
        grad = Image.linear_gradient("L").resize(self.tam).point(lambda v: 255 - v)
        n = ruido(self.w, self.h, self.h * 0.5, self.rng, 2)
        m = ImageChops.multiply(ImageChops.lighter(grad, solido(self.tam, 110, "L")), n)
        m = escalar(m, cantidad * 1.5)
        gris = self.rgb.convert("L").convert("RGB")
        lavado = Image.blend(gris, solido(self.tam, color), 0.45)
        self.rgb.paste(lavado, (0, 0), m)

    def rayones(self, n, color="#d8d4c8", fuerza=0.35):
        r = self.rng
        m = self.mascara()
        d = ImageDraw.Draw(m)
        for _ in range(n):
            x, y = r.uniform(0, self.w), r.uniform(0, self.h)
            ang = r.uniform(-0.6, 0.6) + (0 if r.random() < 0.7 else math.pi / 2)
            l = r.uniform(0.03, 0.2) * self.w
            d.line((x, y, x + math.cos(ang) * l, y + math.sin(ang) * l), fill=int(255 * fuerza * r.uniform(0.4, 1)), width=max(1, SUPER))
        self.pintar(color, m)

    def grano(self, cantidad=0.08):
        n = ruido(self.w, self.h, 2.5, self.rng, 1)
        oscuro = rampa(n, 128, 255)
        self.multiplicar("#000000", escalar(oscuro, cantidad))

    def comer_alfa(self, cantidad, tam=0.04, bordes=0.0):
        """La pintura sobre la pared se descascara: se pierde el alfa en escamas."""
        r = self.rng
        n = ruido(self.w, self.h, min(self.w, self.h) * tam, r, 3)
        if bordes:
            n = ImageChops.lighter(n, escalar(self.bordes(min(self.w, self.h) * bordes), 0.8))
        umbral = 255 - cantidad * 120
        hueco = rampa(n, umbral - 8, umbral)
        self.alfa = ImageChops.subtract(self.alfa, hueco)

    def tornillos(self, puntos, rad=0.02, color="#6d6a63", oxidado=True):
        for (x, y) in puntos:
            cx, cy = self.p(x, y)
            rr = rad * min(self.w, self.h)
            if oxidado:
                halo = self.mascara()
                ImageDraw.Draw(halo).ellipse((cx - rr * 2.4, cy - rr * 2.4, cx + rr * 2.4, cy + rr * 2.4), fill=200)
                self.multiplicar("#7a4a2a", halo.filter(ImageFilter.GaussianBlur(rr)))
            self.d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=color, outline="#2a2724", width=max(1, int(rr * 0.25)))
            self.d.line((cx - rr * 0.6, cy - rr * 0.2, cx + rr * 0.6, cy + rr * 0.2), fill="#2a2724", width=max(1, int(rr * 0.3)))

    def esquinas(self, radio):
        """Esquinas redondeadas (la chapa esmaltada, la placa de vialidad)."""
        m = Image.new("L", self.tam, 0)
        ImageDraw.Draw(m).rounded_rectangle((0, 0, self.w - 1, self.h - 1), radius=radio * min(self.w, self.h), fill=255)
        self.alfa = ImageChops.multiply(self.alfa, m)

    def final(self):
        img = self.rgb.convert("RGBA")
        img.putalpha(self.alfa)
        return img.resize(self.salida, Image.LANCZOS)


def _puentes(gd, f, c, ox, oy, tam):
    """Corta los puentes de una plantilla: arriba y abajo en las letras cerradas, junto al palo en las demás."""
    b = f.getbbox(c, anchor="ls")
    x0, x1 = ox + b[0], ox + b[2]
    y0, y1 = oy + b[1], oy + b[3]
    g = tam * 0.055
    w = x1 - x0
    cerradas = "OQCGDU0ÓÚ69860Ü"
    con_palo = "BPREFHKLNMÉÍIT"
    if c.upper() in cerradas:
        cx = (x0 + x1) / 2
        gd.rectangle((cx - g / 2, y0 - 2, cx + g / 2, y0 + (y1 - y0) * 0.28), fill=0)
        gd.rectangle((cx - g / 2, y1 - (y1 - y0) * 0.28, cx + g / 2, y1 + 2), fill=0)
    elif c.upper() in "BPRE" or c.upper() in "FHKN":
        cx = x0 + w * 0.3
        gd.rectangle((cx - g / 2, y0 - 2, cx + g / 2, y1 + 2), fill=0)
    elif c.upper() in "AÁ":
        cx = (x0 + x1) / 2
        gd.rectangle((cx - g / 2, y0 - 2, cx + g / 2, y0 + (y1 - y0) * 0.5), fill=0)
    elif c.upper() == "S":
        gd.rectangle((x0 + w * 0.15, (y0 + y1) / 2 - g / 2, x0 + w * 0.4, (y0 + y1) / 2 + g / 2), fill=0)


# --- íconos -------------------------------------------------------------------
def icono_cubierta(L, cx, cy, r, color, fondo):
    """Cubierta vista de costado: banda con tacos, llanta y bulones."""
    d = L.d
    X, Y = L.p(cx, cy)
    R = r * L.h
    d.ellipse((X - R, Y - R, X + R, Y + R), fill=color)
    for i in range(22):
        a = i / 22 * math.tau
        p = [(X + math.cos(a + s) * R * k, Y + math.sin(a + s) * R * k) for s, k in ((-0.05, 1.01), (0.05, 1.01), (0.04, 0.93), (-0.04, 0.93))]
        d.polygon(p, fill=fondo)
    d.ellipse((X - R * 0.62, Y - R * 0.62, X + R * 0.62, Y + R * 0.62), fill=fondo)
    d.ellipse((X - R * 0.5, Y - R * 0.5, X + R * 0.5, Y + R * 0.5), fill=color)
    d.ellipse((X - R * 0.16, Y - R * 0.16, X + R * 0.16, Y + R * 0.16), fill=fondo)
    for i in range(5):
        a = i / 5 * math.tau - math.pi / 2
        bx, by = X + math.cos(a) * R * 0.32, Y + math.sin(a) * R * 0.32
        d.ellipse((bx - R * 0.05, by - R * 0.05, bx + R * 0.05, by + R * 0.05), fill=fondo)


def filete(L, x0, y0, x1, y1, color, grosor=0.012):
    """Doble filete con rulos en las esquinas, como lo pinta un letrista de ruta."""
    d = L.d
    g = max(2, int(grosor * L.h))
    a, b, c, e = L.caja(x0, y0, x1, y1)
    d.rectangle((a, b, c, e), outline=color, width=g)
    k = g * 2.6
    d.rectangle((a + k, b + k, c - k, e - k), outline=color, width=max(1, g // 2))
    rr = (e - b) * 0.18
    for (px, py, sx, sy) in ((a, b, 1, 1), (c, b, -1, 1), (c, e, -1, -1), (a, e, 1, -1)):
        cx, cy = px + sx * (k + rr), py + sy * (k + rr)
        d.arc((cx - rr, cy - rr, cx + rr, cy + rr), 0, 360, fill=color, width=max(1, g // 2))
        d.ellipse((cx - rr * 0.25, cy - rr * 0.25, cx + rr * 0.25, cy + rr * 0.25), fill=color)


def flecha(L, x, y, largo, alto, color, hacia="i"):
    d = L.d
    X, Y = L.p(x, y)
    lw, la = largo * L.w, alto * L.h
    s = -1 if hacia == "i" else 1
    if hacia in "id":
        punta = X + s * lw / 2
        d.polygon([(punta, Y), (punta - s * la, Y - la * 0.75), (punta - s * la, Y + la * 0.75)], fill=color)
        d.rectangle((min(X - s * lw / 2, punta - s * la), Y - la * 0.28, max(X - s * lw / 2, punta - s * la), Y + la * 0.28), fill=color)
    else:
        d.polygon([(X, Y + la / 2), (X - lw * 0.5, Y - la * 0.05), (X + lw * 0.5, Y - la * 0.05)], fill=color)
        d.rectangle((X - lw * 0.18, Y - la / 2, X + lw * 0.18, Y), fill=color)


def pictograma_persona(L, cx, cy, alto, color, falda=False, corre=False):
    d = L.d
    X, Y = L.p(cx, cy)
    H = alto * L.h
    cab = H * 0.11
    d.ellipse((X - cab, Y - H / 2, X + cab, Y - H / 2 + cab * 2), fill=color)
    t0 = Y - H / 2 + cab * 2.4
    if corre:
        # Hombrecito que sale corriendo, inclinado hacia la flecha.
        d.line((X, t0, X - H * 0.08, t0 + H * 0.38), fill=color, width=int(H * 0.13))
        d.line((X - H * 0.08, t0 + H * 0.38, X + H * 0.14, t0 + H * 0.6), fill=color, width=int(H * 0.1))
        d.line((X - H * 0.08, t0 + H * 0.38, X - H * 0.3, t0 + H * 0.55), fill=color, width=int(H * 0.1))
        d.line((X - H * 0.02, t0 + H * 0.08, X + H * 0.22, t0 + H * 0.2), fill=color, width=int(H * 0.08))
        d.line((X - H * 0.02, t0 + H * 0.08, X - H * 0.24, t0 + H * 0.12), fill=color, width=int(H * 0.08))
        return
    if falda:
        d.polygon([(X - H * 0.1, t0), (X + H * 0.1, t0), (X + H * 0.2, t0 + H * 0.45), (X - H * 0.2, t0 + H * 0.45)], fill=color)
    else:
        d.rounded_rectangle((X - H * 0.12, t0, X + H * 0.12, t0 + H * 0.42), radius=H * 0.04, fill=color)
    for s in (-1, 1):
        d.rectangle((X + s * H * 0.06 - H * 0.04, t0 + H * 0.4, X + s * H * 0.06 + H * 0.04, Y + H / 2), fill=color)
        d.rectangle((X + s * H * 0.17 - H * 0.03, t0 + H * 0.02, X + s * H * 0.17 + H * 0.03, t0 + H * 0.36), fill=color)


def isologo_ypn(L, x0, y0, x1, y1):
    """El isologo de la parodia, igual que el de la marquesina: caja azul, sigla blanca, filete amarillo."""
    d = L.d
    a, b, c, e = L.caja(x0, y0, x1, y1)
    d.rectangle((a, b, c, e), fill=BLANCO_YPN)
    k = (e - b) * 0.08
    d.rectangle((a + k, b + k, c - k, e - k), fill=AZUL_YPN)
    d.rectangle((a + k, e - k - (e - b) * 0.14, c - k, e - k - (e - b) * 0.08), fill=AMARILLO_YPN)
    m = L.letras(texto("cartel.ypn"), (x0 + (x1 - x0) * 0.16, y0 + (y1 - y0) * 0.2, x1 - (x1 - x0) * 0.16, y1 - (y1 - y0) * 0.36))
    L.pintar("#ffffff", m)


# --- estilos ------------------------------------------------------------------
def chapa_pintada(L, s):
    """Chapa pintada a mano por un letrista: fondo a pincel, letras con sombra y filete, después la ruta."""
    color, tinta, sombra = s.get("fondo", "#9c3524"), s.get("tinta", "#ecdfb8"), s.get("sombra", "#2a1712")
    # Pinceladas: el fondo nunca queda parejo.
    vetas = ruido(L.w, L.h, L.h * 0.08, L.rng, 3, estirar=(8, 0.5))
    L.multiplicar(mezcla_oscura(color), escalar(vetas, 0.35))
    filete(L, 0.008, 0.06, 0.992, 0.94, tinta)
    if s.get("dibujo"):
        s["dibujo"](L, s)
    caja = s.get("caja", (0.06, 0.16, 0.94, 0.84))
    t = compacto(texto(s["textos"][0]))
    m = L.letras(t, caja, temblor=0.5, espacio=0.04)
    desplazada = ImageChops.offset(m, int(L.h * 0.025), int(L.h * 0.03))
    L.pintar(sombra, desplazada)
    borde = m.filter(ImageFilter.MaxFilter(_impar(L.h * 0.022)))
    L.pintar(sombra, borde)
    L.pintar(tinta, m)
    # Brillo del pincel dentro de la letra.
    L.multiplicar("#c9bb92", ImageChops.multiply(m, escalar(vetas, 0.6)))
    _gastar(L, s, debajo="#3c3a36")


def mezcla_oscura(color):
    return mezclar(color, "#000000", 0.45)


def _impar(v):
    v = max(3, int(v))
    return v if v % 2 else v + 1


def _gastar(L, s, debajo="#2d2c2a"):
    k = s.get("desgaste", 0.6)
    huecos = s.get("huecos", ())
    L.sol(k * 0.45)
    L.saltado(k * 0.8, debajo=debajo)
    L.oxido(k, huecos=huecos)
    if s.get("chorros"):
        L.chorreado(s["chorros"], "#6a3a1e", largo=s.get("largo_chorro", 0.6), fuerza=0.55 * k + 0.2)
    L.mugre(k * 0.7)
    L.rayones(int(10 * k))
    L.grano()
    if s.get("tornillos"):
        L.tornillos(s["tornillos"], rad=s.get("rad_tornillo", 0.035))


def pared_pintada(L, s):
    """Letras pintadas directo sobre el revoque: el fondo es transparente y la pintura se descascara."""
    L.rgb.paste(solido(L.tam, s.get("tinta", "#8a2e1f")))
    m = L.letras(compacto(texto(s["textos"][0])), s.get("caja", (0.02, 0.04, 0.98, 0.96)), temblor=0.35, espacio=0.03)
    sombra = ImageChops.offset(m, int(L.h * 0.02), int(L.h * 0.025))
    L.pintar(s.get("sombra", "#2d514d"), sombra)
    L.pintar(s.get("tinta", "#8a2e1f"), m)
    if s.get("dibujo"):
        s["dibujo"](L, s)
        m = ImageChops.lighter(m, s.get("_extra", L.mascara()))
    L.alfa = ImageChops.lighter(m, sombra)
    L.sol(s.get("desgaste", 0.6) * 0.3, color="#e6dcc0")
    L.mugre(s.get("desgaste", 0.6) * 0.5)
    L.comer_alfa(s.get("desgaste", 0.6) * 0.7, tam=0.05)
    L.chorreado([(x / 10 + 0.05, 0.85) for x in range(10)], "#4a3a2a", largo=0.2, fuerza=0.3)


def carton(L, s):
    """Cartón corrugado escrito con fibrón, colgado con alambre."""
    vetas = ruido(L.w, L.h, L.h * 0.05, L.rng, 2, estirar=(0.3, 6))
    L.multiplicar("#8a6a42", escalar(vetas, 0.3))
    # Canaletas del corrugado.
    for i in range(0, L.w, max(4, int(L.w / 90))):
        L.d.line((i, 0, i, L.h), fill="#b08d5f", width=max(1, SUPER))
    t0 = compacto(texto(s["textos"][0]))
    m = L.letras(t0, (0.08, 0.1, 0.92, 0.55), nombre="mano", temblor=0.3)
    L.pintar(s.get("tinta", "#b3241c"), m)
    m = L.letras(compacto(texto(s["textos"][1])), (0.1, 0.6, 0.8, 0.84), nombre="mano", temblor=0.3)
    L.pintar("#1d1c1f", m)
    flecha(L, 0.89, 0.72, 0.12, 0.09, "#1d1c1f", hacia=s.get("flecha", "i"))
    # Mancha de agua: la lluvia de anoche.
    agua = rampa(ruido(L.w, L.h, L.h * 0.4, L.rng, 3), 150, 210)
    agua = ImageChops.multiply(agua, Image.linear_gradient("L").resize(L.tam))
    L.multiplicar("#8f7a5e", agua)
    for (x, y) in ((0.04, 0.08), (0.96, 0.08)):
        L.d.ellipse(L.caja(x - 0.015, y - 0.03, x + 0.015, y + 0.03), fill="#1a1612")
    L.mugre(0.4, abajo=0.5)
    L.grano(0.1)
    # El borde del cartón no es recto: está cortado con trincheta.
    m = Image.new("L", L.tam, 0)
    r = L.rng
    pts = [(r.uniform(0, 4), r.uniform(0, 4)), (L.w - r.uniform(0, 6), r.uniform(0, 5)),
           (L.w - r.uniform(0, 3), L.h - r.uniform(0, 8)), (r.uniform(0, 6), L.h - r.uniform(0, 4))]
    ImageDraw.Draw(m).polygon(pts, fill=255)
    L.alfa = m


def esmaltada(L, s):
    """Chapa enlozada: esquinas redondas, filete, letra limpia y saltaduras que dejan ver el hierro."""
    tinta = s.get("tinta", "#1d2c55")
    d = L.d
    k = min(L.w, L.h) * 0.06
    d.rounded_rectangle((k, k, L.w - k, L.h - k), radius=k * 1.6, outline=tinta, width=max(2, int(k * 0.4)))
    if s.get("dibujo"):
        s["dibujo"](L, s)
    cajas = s.get("cajas", [(0.1, 0.18, 0.9, 0.62), (0.15, 0.7, 0.85, 0.84)])
    for i, ref in enumerate(s["textos"]):
        m = L.letras(compacto(texto(ref)), cajas[i], nombre="cartel" if i == 0 else "cartel_fino")
        L.pintar(s.get("tintas", [tinta] * 4)[i], m)
    # Brillo del esmalte: una veta clara en diagonal.
    brillo = Image.linear_gradient("L").rotate(35, expand=False).resize(L.tam)
    L.pintar("#ffffff", rampa(brillo, 120, 150).point(lambda v: v // 9))
    k = s.get("desgaste", 0.5)
    huecos = s.get("huecos", [(0.04, 0.12, 0.05), (0.96, 0.12, 0.05), (0.04, 0.88, 0.05), (0.96, 0.88, 0.05)])
    L.saltado(k * 0.7, debajo="#1b1a1a", tam=0.035)
    L.oxido(k * 0.7, bordes=0.03, abajo=0.2, huecos=huecos)
    L.mugre(k * 0.5)
    L.sol(k * 0.25)
    L.grano(0.05)
    L.tornillos([(h[0], h[1]) for h in huecos], rad=0.035)
    L.esquinas(0.12)


def vinilo(L, s):
    """Vinilo de corte de la red YPN sobre acrílico: limpio de fábrica, gastado por los años de sol."""
    d = L.d
    L.rgb.paste(solido(L.tam, s.get("fondo", AZUL_YPN)))
    fil = s.get("filete", AMARILLO_YPN)
    if fil:
        d.rectangle(L.caja(0, 0.84, 1, 0.9), fill=fil)
    if s.get("dibujo"):
        s["dibujo"](L, s)
    cajas = s.get("cajas", [(0.08, 0.16, 0.92, 0.74)])
    for i, ref in enumerate(s["textos"]):
        m = L.letras(compacto(texto(ref)), cajas[i], nombre="cartel" if i == 0 else "cartel_fino", espacio=0.05 if i == 0 else 0.02)
        L.pintar(s.get("tintas", ["#ffffff"] * 4)[i], m)
    k = s.get("desgaste", 0.35)
    if s.get("luz"):
        # Atrás hay tubos: el centro se ve más claro y abajo se juntan los bichos muertos.
        centro = Image.radial_gradient("L").resize(L.tam).point(lambda v: 255 - v)
        L.pintar("#ffffff", escalar(centro, 0.12))
        bichos = L.mascara()
        bd = ImageDraw.Draw(bichos)
        for _ in range(int(40 * k) + 6):
            x, y = L.rng.uniform(0.02, 0.98) * L.w, L.rng.uniform(0.86, 0.99) * L.h
            rr = L.rng.uniform(0.004, 0.012) * L.h
            bd.ellipse((x - rr, y - rr * 0.6, x + rr, y + rr * 0.6), fill=220)
        L.multiplicar("#1a1612", bichos)
    L.sol(k * 0.6, color="#cfd6e2")
    L.rayones(int(25 * k), "#ffffff", 0.18)
    L.mugre(k * 0.6, abajo=0.9)
    # El vinilo se levanta en una esquina y se ve el acrílico blanco.
    if s.get("levantado", True):
        m = L.mascara()
        a = L.rng.choice([(0, 0), (1, 0), (1, 1), (0, 1)])
        cx, cy = L.p(*a)
        rr = min(L.w, L.h) * 0.16
        ImageDraw.Draw(m).ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=255)
        n = rampa(ruido(L.w, L.h, rr * 0.4, L.rng, 2), 100, 140)
        L.pintar("#e8ebe8", ImageChops.multiply(m, n))
    L.grano(0.05)


def caja_luz(L, s):
    """Caja de luz con frente de acrílico impreso. Rota: rajada, con un pedazo que falta y adentro oscuro."""
    vinilo(L, dict(s, luz=s.get("luz", 0.0), levantado=False))
    if s.get("rota"):
        r = L.rng
        d = L.d
        # Pedazo arrancado: se ve el fondo de la caja y el tubo apagado.
        cx, cy = L.p(r.uniform(0.94, 0.97), r.uniform(0.12, 0.2))
        rr = L.h * 0.24
        pts = [(cx + math.cos(a) * rr * r.uniform(0.5, 1.1), cy + math.sin(a) * rr * r.uniform(0.5, 1.1)) for a in [i / 9 * math.tau for i in range(9)]]
        d.polygon(pts, fill="#141618")
        d.rectangle((cx - rr * 1.2, cy + rr * 0.05, cx + rr * 1.2, cy + rr * 0.2), fill="#7d827c")
        # Rajaduras que salen del agujero.
        for _ in range(7):
            x, y = cx, cy
            ang = r.uniform(0, math.tau)
            for _ in range(8):
                nx, ny = x + math.cos(ang) * L.h * 0.1, y + math.sin(ang) * L.h * 0.1
                d.line((x, y, nx, ny), fill="#e9ecef", width=max(1, SUPER))
                d.line((x + 1.5, y + 1.5, nx + 1.5, ny + 1.5), fill="#0d1a3a", width=max(1, SUPER // 2))
                x, y = nx, ny
                ang += r.uniform(-0.5, 0.5)
        L.mugre(0.5, abajo=0.9)


def estencil(L, s):
    """Pintura en aerosol con plantilla: puentes cortados, nube de rocío alrededor y alguna chorreadura."""
    tinta = s.get("tinta", "#e8e0c4")
    L.rgb.paste(solido(L.tam, tinta))
    cajas = s.get("cajas", [(0.04, 0.12, 0.96, 0.88)])
    m = L.mascara()
    for i, ref in enumerate(s["textos"]):
        m = ImageChops.lighter(m, L.letras(compacto(texto(ref)), cajas[i], estencil=True, espacio=0.08, ancho=s.get("ancho", 1.0)))
    if s.get("dibujo"):
        extra = L.mascara()
        s["_m"] = extra
        s["dibujo"](L, s)
        m = ImageChops.lighter(m, s["_m"])
    # Rocío: el aerosol se escapa por debajo de la plantilla.
    nube = m.filter(ImageFilter.GaussianBlur(L.h * 0.02))
    puntos = rampa(ruido(L.w, L.h, 2, L.rng, 1), 150, 200)
    rocio = ImageChops.multiply(nube, puntos)
    alfa = ImageChops.lighter(m, escalar(rocio, 0.9))
    # Chorreaduras desde el borde de abajo de algunas letras.
    gotas = L.mascara()
    gd = ImageDraw.Draw(gotas)
    caja = m.getbbox() or (0, 0, L.w, L.h)
    for _ in range(s.get("gotas", 4)):
        x = L.rng.uniform(caja[0], caja[2])
        col = [m.getpixel((int(x), y)) for y in range(caja[1], caja[3])]
        hondo = max((i for i, v in enumerate(col) if v > 200), default=None)
        if hondo is None:
            continue
        y0 = caja[1] + hondo
        largo = L.rng.uniform(0.05, 0.25) * L.h
        w = L.h * 0.008
        gd.rectangle((x - w, y0, x + w, y0 + largo), fill=255)
        gd.ellipse((x - w * 1.7, y0 + largo - w * 1.7, x + w * 1.7, y0 + largo + w * 1.7), fill=255)
    alfa = ImageChops.lighter(alfa, gotas)
    L.alfa = alfa
    k = s.get("desgaste", 0.5)
    L.sol(k * 0.4)
    L.mugre(k * 0.8, abajo=0.5)
    L.comer_alfa(k * 0.8, tam=0.02)


def vial(L, s):
    """Placa reflectiva de la vialidad (parodia): verde, borde blanco, escudo de ruta y kilómetro."""
    verde = s.get("fondo", "#0f5a3c")
    d = L.d
    k = min(L.w, L.h) * 0.045
    d.rounded_rectangle((k, k, L.w - k, L.h - k), radius=k * 2, outline="#eef1ea", width=int(k * 0.9))
    # Escudo de ruta nacional: blanco, borde negro, número negro.
    a, b, c, e = L.caja(0.25, 0.08, 0.75, 0.52)
    pts = [(a, b + (e - b) * 0.12), ((a + c) / 2, b), (c, b + (e - b) * 0.12), (c, b + (e - b) * 0.62), ((a + c) / 2, e), (a, b + (e - b) * 0.62)]
    d.polygon(pts, fill="#f3f3ee")
    d.line(pts + [pts[0]], fill="#151515", width=int(k * 0.5))
    m = L.letras(compacto(texto(s["textos"][0])), (0.31, 0.15, 0.69, 0.22), nombre="vial")
    L.pintar("#151515", m)
    numero = texto(s["textos"][1]).split()[-1]
    m = L.letras(numero, (0.33, 0.24, 0.67, 0.44), nombre="vial")
    L.pintar("#151515", m)
    m = L.letras(compacto(texto(s["textos"][2])), (0.12, 0.58, 0.88, 0.84), nombre="vial")
    L.pintar("#f3f3ee", m)
    m = L.letras(compacto(texto(s["textos"][3])), (0.2, 0.87, 0.8, 0.92), nombre="vial")
    L.pintar("#cfd8cf", m)
    # Lámina reflectiva: trama de prismas que apenas se ve.
    trama = L.mascara()
    td = ImageDraw.Draw(trama)
    paso = max(6, int(L.w / 40))
    for i in range(-L.h, L.w, paso):
        td.line((i, 0, i + L.h, L.h), fill=24, width=1)
        td.line((i + L.h, 0, i, L.h), fill=24, width=1)
    L.pintar("#ffffff", trama)
    k = s.get("desgaste", 0.6)
    L.sol(k * 0.5, color="#d8e2d6")
    # Perdigones: alguien la usó de blanco.
    for _ in range(5):
        x, y = L.rng.uniform(0.1, 0.9), L.rng.uniform(0.08, 0.95)
        cx, cy = L.p(x, y)
        rr = L.h * 0.008
        L.d.ellipse((cx - rr * 3, cy - rr * 3, cx + rr * 3, cy + rr * 3), fill="#7a5233")
        L.d.ellipse((cx - rr * 1.6, cy - rr * 1.6, cx + rr * 1.6, cy + rr * 1.6), fill="#c9c5b8")
        L.d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill="#141414")
    # Calco de un rally de pueblo, arrancada por la mitad.
    a, b, c, e = L.caja(0.08, 0.5, 0.26, 0.565)
    L.d.rectangle((a, b, c, e), fill="#e9d23a")
    L.d.polygon([(a + (c - a) * 0.55, b), (c, b), (c, e), (a + (c - a) * 0.3, e)], fill=verde)
    L.oxido(k * 0.5, bordes=0.02, abajo=0.25, huecos=[(0.5, 0.06, 0.03), (0.5, 0.94, 0.03)])
    L.mugre(k * 0.6)
    L.rayones(int(12 * k))
    L.grano(0.06)
    L.tornillos([(0.5, 0.055), (0.5, 0.945)], rad=0.022)
    L.esquinas(0.06)


def pizarra(L, s):
    """Pizarra con tiza: lo viejo borrado a trapo debajo y los precios de ahora encima."""
    borrado = ruido(L.w, L.h, L.h * 0.12, L.rng, 3, estirar=(3, 1))
    L.pintar("#9aa39c", escalar(borrado, 0.18))
    viejo = L.letras("CUBIERTA 13 .. $ 45\nALINEADO", (0.05, 0.1, 0.9, 0.7), nombre="mano_fina", temblor=0.6)
    L.pintar("#7c867f", escalar(viejo, 0.25))
    lineas = compacto(texto(s["textos"][0])).split("\n")
    for i, l in enumerate(lineas):
        y0 = 0.08 + i * 0.22
        m = L.letras(l, (0.06, y0, 0.94, y0 + 0.16), nombre="mano", alinear="i", temblor=0.6)
        tiza = rampa(ruido(L.w, L.h, 2, L.rng, 1), 60, 140)
        m = ImageChops.multiply(m, tiza)
        L.pintar("#e6e8dc" if i < len(lineas) - 1 else "#f0d36a", m)
    L.d.line(L.caja(0.08, 0.93, 0.55, 0.93)[:2] + L.caja(0.55, 0.92, 0.55, 0.92)[:2], fill="#f0d36a", width=int(L.h * 0.012))
    L.mugre(0.35, color="#d9dcd2", abajo=0.4)


def papel(L, s):
    """Papel impreso (almanaque, afiche, planilla): el dibujo lo pone el cartel y acá se envejece."""
    s["dibujo"](L, s)
    k = s.get("desgaste", 0.5)
    L.sol(k * 0.7, color="#f1e6c6")
    mancha = rampa(ruido(L.w, L.h, L.h * 0.25, L.rng, 3), 170, 230)
    L.multiplicar("#d7bd8a", escalar(mancha, k))
    L.mugre(k * 0.4)
    L.grano(0.07)
    if s.get("cinta"):
        for (x, y) in s["cinta"]:
            a, b, c, e = L.caja(x - 0.07, y - 0.02, x + 0.07, y + 0.02)
            cinta = L.mascara()
            ImageDraw.Draw(cinta).rectangle((a, b, c, e), fill=150)
            L.pintar("#e4d6a6", cinta.rotate(L.rng.uniform(-20, 20), center=((a + c) / 2, (b + e) / 2)))


ESTILOS = {
    "chapa_pintada": chapa_pintada,
    "pared_pintada": pared_pintada,
    "carton": carton,
    "esmaltada": esmaltada,
    "vinilo": vinilo,
    "caja_luz": caja_luz,
    "estencil": estencil,
    "vial": vial,
    "pizarra": pizarra,
    "papel": papel,
}


# --- dibujos de carteles puntuales ---------------------------------------------
def _gomeria_frente(L, s):
    for x in (0.045, 0.955):
        icono_cubierta(L, x, 0.5, 0.3, "#1c1a1a", s["fondo"])
    m = L.letras(compacto(texto(s["textos"][1])), (0.735, 0.22, 0.905, 0.8), nombre="mano", temblor=0.4, interlinea=0.15)
    L.pintar(s["tinta"], m)
    L.d.line(L.caja(0.72, 0.2, 0.72, 0.8)[:2] + L.caja(0.72, 0.8, 0.72, 0.8)[:2], fill=s["tinta"], width=int(L.h * 0.02))


def _descanso(L, s):
    # Camión con la letra P del estacionamiento, en un recuadro blanco.
    d = L.d
    a, b, c, e = L.caja(0.05, 0.14, 0.23, 0.76)
    d.rounded_rectangle((a, b, c, e), radius=(e - b) * 0.12, fill="#e8ebe8")
    m = L.letras("P", (0.07, 0.2, 0.21, 0.7))
    L.pintar(AZUL_YPN, m)
    # Camioncito.
    x0, y0 = L.p(0.27, 0.48)
    u = L.h * 0.12
    d.rectangle((x0, y0 - u * 1.6, x0 + u * 3.2, y0 + u * 0.4), fill="#e8ebe8")
    d.rectangle((x0 + u * 3.3, y0 - u * 1.0, x0 + u * 4.4, y0 + u * 0.4), fill="#e8ebe8")
    for x in (0.6, 2.6, 3.9):
        d.ellipse((x0 + u * x - u * 0.45, y0 + u * 0.1, x0 + u * x + u * 0.45, y0 + u * 1.0), fill="#e8ebe8")


def _banos(L, s):
    pictograma_persona(L, 0.07, 0.47, 0.62, "#ffffff")
    pictograma_persona(L, 0.15, 0.47, 0.62, "#ffffff", falda=True)
    L.d.line(L.caja(0.11, 0.18, 0.11, 0.76)[:2] + L.caja(0.11, 0.76, 0.11, 0.76)[:2], fill="#ffffff", width=int(L.h * 0.012))
    isologo_ypn(L, 0.83, 0.17, 0.96, 0.7)


def _salida(L, s):
    pictograma_persona(L, 0.13, 0.5, 0.6, "#ffffff", corre=True)
    flecha(L, 0.88, 0.5, 0.13, 0.32, "#ffffff", hacia="d")


def _deposito(L, s):
    isologo_ypn(L, 0.04, 0.16, 0.2, 0.74)


def _luz(L, s):
    d = L.d
    a, b, c, e = L.caja(0.08, 0.1, 0.46, 0.9)
    d.polygon([((a + c) / 2, b), (c, e), (a, e)], fill="#141414")
    k = (c - a) * 0.12
    d.polygon([((a + c) / 2, b + k * 2), (c - k, e - k * 0.8), (a + k, e - k * 0.8)], fill=s["fondo"])
    cx = (a + c) / 2
    h = e - b
    d.polygon([(cx + h * 0.06, b + h * 0.3), (cx - h * 0.1, b + h * 0.62), (cx, b + h * 0.6), (cx - h * 0.06, b + h * 0.86),
               (cx + h * 0.1, b + h * 0.52), (cx, b + h * 0.54)], fill="#141414")


def _papeles(L, s):
    d = L.d
    a, b, c, e = L.caja(0.2, 0.42, 0.8, 0.84)
    cx, cy = (a + c) / 2, (b + e) / 2
    rr = (c - a) * 0.46
    tinta = "#2a2a2a"
    # Inodoro de frente con la mochila, y un rollo que cae adentro: tachado.
    d.rounded_rectangle((cx - rr * 0.42, cy - rr * 0.62, cx + rr * 0.42, cy - rr * 0.22), radius=rr * 0.06, fill=tinta)
    d.pieslice((cx - rr * 0.5, cy - rr * 0.5, cx + rr * 0.5, cy + rr * 0.42), 0, 180, fill=tinta)
    d.rectangle((cx - rr * 0.55, cy - rr * 0.16, cx + rr * 0.55, cy - rr * 0.04), fill=tinta)
    d.rectangle((cx - rr * 0.18, cy + rr * 0.3, cx + rr * 0.18, cy + rr * 0.6), fill=tinta)
    d.rectangle((cx + rr * 0.08, cy - rr * 0.95, cx + rr * 0.42, cy - rr * 0.72), fill=tinta)
    d.rectangle((cx + rr * 0.12, cy - rr * 0.72, cx + rr * 0.22, cy - rr * 0.2), fill=tinta)
    d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline="#c8231b", width=int(rr * 0.14))
    d.line((cx - rr * 0.7, cy - rr * 0.7, cx + rr * 0.7, cy + rr * 0.7), fill="#c8231b", width=int(rr * 0.14))


def _envases(L, s):
    m = s["_m"]
    tmp, L.d = L.d, ImageDraw.Draw(m)
    L.d.polygon([L.p(0.47, 0.9), L.p(0.41, 0.74), L.p(0.53, 0.74)], fill=255)
    L.d = tmp


def _mundial(L, s):
    d = L.d
    w, h = L.w, L.h
    # Franjas celestes y blancas, un sol de Mayo fuera de foco y la pelota.
    for i in range(5):
        if i % 2 == 0:
            d.rectangle((i * w / 5, 0, (i + 1) * w / 5, h), fill="#7fb2dc")
    d.rectangle((0, 0, w, h * 0.27), fill="#1d2c55")
    m = L.letras(compacto(texto("cartel.alemania_2006")), (0.06, 0.04, 0.94, 0.16))
    L.pintar("#f3f1e6", m)
    m = L.letras(compacto(texto("cartel.fixture")), (0.25, 0.18, 0.75, 0.245), nombre="cartel_fino", espacio=0.3)
    L.pintar("#f0b21e", m)
    grupos = ["ALE CRC POL ECU", "ING PAR TRI SUE", "ARG CIV SCG HOL", "MEX IRN ANG POR",
              "ITA GHA USA RCH", "BRA CRO AUS JAP", "FRA SUI COR TOG", "ESP UCR TUN ARA"]
    for i, g in enumerate(grupos):
        col, fil = i % 2, i // 2
        x0, y0 = 0.06 + col * 0.46, 0.3 + fil * 0.155
        d.rectangle(L.caja(x0, y0, x0 + 0.42, y0 + 0.14), fill="#f4f2ea", outline="#1d2c55", width=SUPER)
        m = L.letras("GRUPO " + "ABCDEFGH"[i], (x0 + 0.02, y0 + 0.01, x0 + 0.4, y0 + 0.035), nombre="cartel_fino", alinear="i")
        L.pintar("#b3241c" if i == 2 else "#1d2c55", m)
        for k, eq in enumerate(g.split()):
            m = L.letras(eq, (x0 + 0.03, y0 + 0.045 + k * 0.023, x0 + 0.2, y0 + 0.062 + k * 0.023), nombre="vial", alinear="i")
            L.pintar("#2a2620", m)
            d.rectangle(L.caja(x0 + 0.3, y0 + 0.045 + k * 0.023, x0 + 0.38, y0 + 0.063 + k * 0.023), outline="#6d6a63", width=1)
    # Alguien anotó a birome los resultados de la Argentina.
    m = L.letras("6-0", (0.4, 0.62 - 0.155 + 0.07, 0.5, 0.62 - 0.155 + 0.087), nombre="mano")
    L.pintar("#2a3fa0", m)
    m = L.letras("GENTILEZA LUBRICENTRO RUTA 3", (0.1, 0.93, 0.9, 0.965), nombre="cartel_fino")
    L.pintar("#1d2c55", m)


DIA_MARCADO = 13


def _almanaque(L, s):
    d = L.d
    # Foto de campo arriba: cielo, lomas, un molino.
    a, b, c, e = L.caja(0.05, 0.04, 0.95, 0.38)
    for i in range(30):
        t = i / 29
        d.rectangle((a, b + (e - b) * t * 0.6, c, b + (e - b) * (t + 0.05) * 0.6), fill=mezclar("#7aa6c9", "#e5d9b0", t))
    d.polygon([(a, e - (e - b) * 0.42), (a + (c - a) * 0.4, e - (e - b) * 0.5), (c, e - (e - b) * 0.38), (c, e), (a, e)], fill="#6f8a3d")
    d.polygon([(a, e - (e - b) * 0.22), (c, e - (e - b) * 0.3), (c, e), (a, e)], fill="#a69a4c")
    mx = a + (c - a) * 0.7
    d.line((mx, e - (e - b) * 0.36, mx, b + (e - b) * 0.3), fill="#3a3530", width=SUPER * 2)
    for k in range(8):
        ang = k / 8 * math.tau
        d.line((mx, b + (e - b) * 0.3, mx + math.cos(ang) * (e - b) * 0.12, b + (e - b) * 0.3 + math.sin(ang) * (e - b) * 0.12), fill="#3a3530", width=SUPER)
    # Banda roja de la casa de repuestos.
    d.rectangle(L.caja(0, 0.39, 1, 0.5), fill="#993a26")
    m = L.letras(compacto(texto("cartel.repuestos_sur")), (0.06, 0.405, 0.94, 0.46))
    L.pintar("#dfd3a9", m)
    m = L.letras("frenos · tren delantero · lubricantes  ·  tel. 42-1873", (0.06, 0.468, 0.94, 0.49), nombre="cartel_fino")
    L.pintar("#dfd3a9", m)
    m = L.letras(compacto(texto("cartel.noviembre_2006")), (0.15, 0.52, 0.85, 0.575))
    L.pintar("#2b2620", m)
    dias = "LMMJVSD"
    x0, x1, y0 = 0.07, 0.93, 0.6
    paso = (x1 - x0) / 7
    for k in range(7):
        m = L.letras(dias[k], (x0 + k * paso, y0, x0 + (k + 1) * paso, y0 + 0.03), nombre="cartel")
        L.pintar("#993a26" if k == 6 else "#3a3530", m)
    for fila in range(5):
        for k in range(7):
            dia = fila * 7 + k - 1
            if not 1 <= dia <= 30:
                continue
            yy = y0 + 0.05 + fila * 0.068
            m = L.letras(str(dia), (x0 + k * paso + 0.01, yy, x0 + (k + 1) * paso - 0.01, yy + 0.04), nombre="vial")
            L.pintar("#993a26" if k == 6 else "#2b2620", m)
            if dia == DIA_MARCADO:
                L.punto("dia_marcado", x0 + (k + 0.5) * paso, yy + 0.02)
            if dia < DIA_MARCADO:
                # Tito tacha los días que pasaron.
                L.d.line(L.caja(x0 + k * paso + 0.02, yy + 0.04, x0 + (k + 1) * paso - 0.02, yy)[:4], fill="#2a3fa0", width=SUPER)


def _planilla(L, s):
    d = L.d
    m = L.letras(compacto(texto(s["textos"][0])), (0.08, 0.04, 0.6, 0.1))
    L.pintar("#2a2620", m)
    m = L.letras("CONTROL DE VARILLA", (0.08, 0.11, 0.7, 0.14), nombre="cartel_fino", alinear="i")
    L.pintar("#2a2620", m)
    cols = [0.06, 0.24, 0.4, 0.6, 0.8, 0.95]
    titulos = ["FECHA", "HORA", "SÚPER", "GASOIL", "FIRMA"]
    for i, t in enumerate(titulos):
        m = L.letras(t, (cols[i] + 0.01, 0.17, cols[i + 1] - 0.01, 0.2), nombre="cartel_fino")
        L.pintar("#2a2620", m)
    for k in range(13):
        y = 0.21 + k * 0.058
        d.line(L.caja(cols[0], y, cols[-1], y)[:4], fill="#6d6a63", width=SUPER)
    for x in cols:
        d.line(L.caja(x, 0.16, x, 0.21 + 12 * 0.058)[:4], fill="#6d6a63", width=SUPER)
    filas = [("11/11", "22:40", "1.38", "0.92", "S."), ("12/11", "22:35", "1.21", "0.85", "S."),
             ("13/11", "22:50", "1.05", "0.77", "S.")]
    for k, f in enumerate(filas):
        y = 0.215 + k * 0.058
        for i, v in enumerate(f):
            m = L.letras(v, (cols[i] + 0.01, y, cols[i + 1] - 0.01, y + 0.045), nombre="mano")
            L.pintar("#2a3fa0", m)


def _balansur(L, s):
    d = L.d
    a, b, c, e = L.caja(0.06, 0.14, 0.2, 0.86)
    cx, cy = (a + c) / 2, (b + e) / 2
    rr = (e - b) * 0.4
    # Mira de balanceo: el plato con la cruz y el punto del centro.
    d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline="#b3241c", width=int(rr * 0.16))
    d.ellipse((cx - rr * 0.5, cy - rr * 0.5, cx + rr * 0.5, cy + rr * 0.5), outline="#1d2c55", width=int(rr * 0.1))
    d.line((cx - rr * 1.15, cy, cx + rr * 1.15, cy), fill="#1d2c55", width=int(rr * 0.08))
    d.line((cx, cy - rr * 1.15, cx, cy + rr * 1.15), fill="#1d2c55", width=int(rr * 0.08))
    d.ellipse((cx - rr * 0.12, cy - rr * 0.12, cx + rr * 0.12, cy + rr * 0.12), fill="#b3241c")


def _contenedor(L, s):
    m = s["_m"]
    dd = ImageDraw.Draw(m)
    # Escudo municipal genérico: óvalo con un sol y dos ramas, todo de plantilla.
    a, b, c, e = L.caja(0.04, 0.08, 0.16, 0.92)
    dd.ellipse((a, b, c, e), outline=255, width=int((c - a) * 0.08))
    cx, cy = (a + c) / 2, (b + e) / 2
    rr = (c - a) * 0.16
    dd.ellipse((cx - rr, cy - rr - (e - b) * 0.12, cx + rr, cy + rr - (e - b) * 0.12), fill=255)
    for k in range(10):
        ang = k / 10 * math.tau
        dd.line((cx + math.cos(ang) * rr * 1.3, cy - (e - b) * 0.12 + math.sin(ang) * rr * 1.3,
                 cx + math.cos(ang) * rr * 2.0, cy - (e - b) * 0.12 + math.sin(ang) * rr * 2.0), fill=255, width=int(rr * 0.25))
    dd.rectangle((cx - rr * 1.6, cy + (e - b) * 0.12, cx + rr * 1.6, cy + (e - b) * 0.2), fill=255)


def _bocas(L, s):
    m = s["_m"]
    tmp, L.d = L.d, ImageDraw.Draw(m)
    flecha(L, 0.5, 0.1, 0.25, 0.14, 255, hacia="a")
    L.d = tmp


# --- registro -----------------------------------------------------------------
CARTELES = []


def cartel(id, ancho, alto, estilo, **opciones):
    """Registra un cartel de ancho x alto metros. Ver el encabezado para las opciones."""
    spec = dict(opciones, id=id, tam=(ancho, alto), estilo=estilo)
    CARTELES.append(spec)
    return spec


# Gomería El Cruce: chapa del frente a pincel, pintura sobre la pared del costado, el cartón de Tito.
cartel("gomeria_frente", 6.5, 0.62, "chapa_pintada", textos=["cartel.gomeria_cruce", "cartel.gomeria_cubiertas"],
       fondo="#9c3524", tinta="#ecdfb8", caja=(0.1, 0.17, 0.7, 0.83), dibujo=_gomeria_frente, desgaste=0.75, px=236,
       chorros=[(x, 0.08) for x in (0.02, 0.2, 0.4, 0.6, 0.8, 0.98)], largo_chorro=0.9,
       huecos=[(x, 0.08, 0.02) for x in (0.02, 0.2, 0.4, 0.6, 0.8, 0.98)],
       tornillos=[(x, 0.08) for x in (0.02, 0.2, 0.4, 0.6, 0.8, 0.98)], rad_tornillo=0.04)
cartel("gomeria_costado", 3.95, 0.62, "pared_pintada", textos=["cartel.parches_camaras_balanceo"],
       tinta="#9a2c1c", sombra="#1f3d3a", desgaste=0.55, px=300)
cartel("gomeria_cerrado", 1.12, 0.5, "carton", textos=["cartel.cerrado", "cartel.guardia_shop"], fondo="#b8946a", flecha="i", px=420)
cartel("gomeria_pizarra", 1.1, 0.7, "pizarra", textos=["cartel.parche_8_000"], fondo="#1f2a24", px=500)
cartel("gomeria_balansur", 0.72, 0.24, "esmaltada", textos=["cartel.balansur_86", "cartel.industria_argentina"],
       fondo="#e6dcc0", tinta="#1d2c55", tintas=["#1d2c55", "#b3241c"], cajas=[(0.24, 0.16, 0.92, 0.62), (0.26, 0.68, 0.9, 0.84)],
       dibujo=_balansur, desgaste=0.5, px=700)
cartel("gomeria_almanaque", 0.46, 0.66, "papel", textos=["cartel.repuestos_sur", "cartel.noviembre_2006"], fondo="#f2ead2", dibujo=_almanaque, desgaste=0.45, px=1100)
cartel("gomeria_mundial", 0.52, 0.72, "papel", textos=["cartel.alemania_2006", "cartel.fixture"], fondo="#eef0ef", dibujo=_mundial, desgaste=0.9, px=1000,
       cinta=[(0.06, 0.03), (0.94, 0.03), (0.06, 0.97), (0.94, 0.97)])
# Locales de servicio del shop.
cartel("banos", 2.2, 0.44, "vinilo", textos=["cartel.banos"], luz=0.35, cajas=[(0.22, 0.16, 0.76, 0.72)], dibujo=_banos, desgaste=0.2)
cartel("deposito", 1.12, 0.3, "vinilo", textos=["cartel.deposito", "cartel.solo_personal"], fondo="#eef0ee", filete=AMARILLO_YPN,
       tintas=[AZUL_YPN, AZUL_YPN], cajas=[(0.26, 0.1, 0.94, 0.56), (0.26, 0.6, 0.94, 0.78)], dibujo=_deposito, desgaste=0.3, px=420)
cartel("servicio", 1.0, 0.34, "estencil", textos=["cartel.servicio", "cartel.solo_personal"], tinta="#24211d",
       cajas=[(0.04, 0.08, 0.96, 0.62), (0.12, 0.7, 0.88, 0.92)], desgaste=0.6, gotas=5, px=400)
cartel("envases", 1.2, 0.4, "estencil", textos=["cartel.envases"], tinta="#1f1d1a", cajas=[(0.04, 0.06, 0.96, 0.68)],
       dibujo=_envases, desgaste=0.55, px=380)
cartel("salida", 0.84, 0.28, "vinilo", textos=["cartel.salida"], fondo="#127a43", filete=None, luz=0.45,
       cajas=[(0.26, 0.18, 0.76, 0.82)], dibujo=_salida, desgaste=0.25, px=500)
cartel("luz", 0.2, 0.12, "esmaltada", textos=["cartel.luz"], fondo="#efc12a", tinta="#141414", cajas=[(0.5, 0.22, 0.92, 0.78)],
       dibujo=_luz, desgaste=0.35, huecos=[], px=1200)
cartel("no_tirar_papeles", 0.36, 0.5, "vinilo", textos=["cartel.no_tirar_papeles"], fondo="#f1f0ea", filete=None,
       tintas=["#1f1d1a"], cajas=[(0.08, 0.06, 0.92, 0.36)], dibujo=_papeles, desgaste=0.5, px=900)
cartel("planilla_tanques", 0.21, 0.29, "papel", textos=["cartel.tanques"], fondo="#efe7cf", dibujo=_planilla, desgaste=0.3, px=1800)
# Playón, ruta y basura.
cartel("descanso", 2.06, 0.54, "caja_luz", textos=["cartel.descanso"], cajas=[(0.42, 0.16, 0.95, 0.72)], dibujo=_descanso,
       rota=True, desgaste=0.7)
cartel("ruta_km", 0.86, 0.96, "vial", textos=["cartel.ruta_nacional", "cartel.rn_3", "cartel.km_412", "cartel.vialidad"],
       fondo="#0f5a3c", desgaste=0.6, px=600)
cartel("contenedor", 1.5, 0.56, "estencil", textos=["cartel.municipalidad", "cartel.no_arrojar_escombros"], tinta="#ddd4ae",
       cajas=[(0.2, 0.1, 0.97, 0.56), (0.2, 0.66, 0.97, 0.88)], dibujo=_contenedor, desgaste=0.75, gotas=6, px=420)
cartel("boca_super", 0.62, 0.3, "estencil", textos=["cartel.super"], tinta="#e9c437", cajas=[(0.05, 0.3, 0.95, 0.95)],
       dibujo=_bocas, desgaste=0.85, gotas=0, px=500)
cartel("boca_gasoil", 0.62, 0.3, "estencil", textos=["cartel.gasoil"], tinta="#e9c437", cajas=[(0.05, 0.3, 0.95, 0.95)],
       dibujo=_bocas, desgaste=0.85, gotas=0, px=500, semilla=3)


# --- atlas --------------------------------------------------------------------
def estirar_borde(atlas, img, x, y):
    """Pega la celda y estira su borde RELLENO píxeles: el mipmap no trae color de la vecina."""
    w, h = img.size
    atlas.paste(img, (x, y))
    for k in range(1, RELLENO + 1):
        atlas.paste(img.crop((0, 0, w, 1)), (x, y - k))
        atlas.paste(img.crop((0, h - 1, w, h)), (x, y + h - 1 + k))
    franja = atlas.crop((x, y - RELLENO, x + 1, y + h + RELLENO))
    franja_d = atlas.crop((x + w - 1, y - RELLENO, x + w, y + h + RELLENO))
    for k in range(1, RELLENO + 1):
        atlas.paste(franja, (x - k, y - RELLENO))
        atlas.paste(franja_d, (x + w - 1 + k, y - RELLENO))


def acomodar(imagenes):
    """Estantes: de la más alta a la más baja, de izquierda a derecha."""
    orden = sorted(imagenes, key=lambda par: -par[1].size[1])
    x, y, alto_estante = RELLENO, RELLENO, 0
    lugares = {}
    for id, img in orden:
        w, h = img.size
        if x + w + RELLENO > ANCHO_ATLAS:
            x, y = RELLENO, y + alto_estante + RELLENO * 2
            alto_estante = 0
        lugares[id] = (x, y)
        x += w + RELLENO * 2
        alto_estante = max(alto_estante, h)
    alto = y + alto_estante + RELLENO
    alto_pot = 1
    while alto_pot < alto:
        alto_pot *= 2
    return lugares, alto_pot


def leyenda(spec):
    claves = [t for t in spec.get("textos", []) if "." in t and " " not in t]
    if not claves:
        return '""'
    return '+"\\n"+'.join(f'Copy.t("{c}")' for c in claves)


def main():
    muestras = "--muestras" in sys.argv
    imagenes = []
    puntos = {}
    for spec in CARTELES:
        L = Lienzo(spec)
        ESTILOS[spec["estilo"]](L, spec)
        img = L.final()
        imagenes.append((spec["id"], img))
        puntos[spec["id"]] = L.puntos
        if muestras:
            Path("/tmp/carteles").mkdir(exist_ok=True)
            img.save(f"/tmp/carteles/{spec['id']}.png")
    lugares, alto = acomodar(imagenes)
    atlas = Image.new("RGBA", (ANCHO_ATLAS, alto), (0, 0, 0, 0))
    for id, img in imagenes:
        estirar_borde(atlas, img, *lugares[id])
    ATLAS.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(ATLAS, optimize=True)
    tam = {id: img.size for id, img in imagenes}
    filas = []
    for spec in CARTELES:
        id = spec["id"]
        x, y = lugares[id]
        w, h = tam[id]
        recorte = spec["estilo"] in ("pared_pintada", "estencil", "carton", "esmaltada", "vial")
        pts = ",".join(f'"{k}":Vector2({v[0]:.4f},{v[1]:.4f})' for k, v in puntos[id].items())
        filas.append(f'\t"{id}":{{"uv":Rect2({x / ANCHO_ATLAS:.6f},{y / alto:.6f},{w / ANCHO_ATLAS:.6f},{h / alto:.6f}),'
                     f'"tam":Vector2({spec["tam"][0]},{spec["tam"][1]}),"luz":{float(spec.get("luz", 0.0))},'
                     f'"recorte":{"true" if recorte else "false"},"puntos":{{{pts}}}}},')
    casos = "\n".join(f'\t\t"{s["id"]}": return {leyenda(s)}' for s in CARTELES)
    TABLA.write_text(f'''extends RefCounted
## Generado por herramientas/carteles.py: no editar a mano.
## Carteles pintados en texturas/carteles.png: celda UV, tamaño en metros, brillo de la emisión (0 apagado),
## si recorta por alfa (pintura sobre pared, chapa con esquinas) y puntos en metros desde el centro (+y arriba).
const Copy = preload("res://copy.gd")
const CARTELES := {{
{chr(10).join(filas)}
}}

## Lo que dice cada cartel, desde el guion (para quien lo lea en voz alta o lo busque).
static func leyenda(id:String) -> String:
	match id:
{casos}
	return ""
''', encoding="utf-8")
    print(f"{len(CARTELES)} carteles en {ATLAS.relative_to(RAIZ)} ({ANCHO_ATLAS}x{alto}) y {TABLA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
