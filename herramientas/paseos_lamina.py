#!/usr/bin/env python3
"""Las láminas de los paseos de la 4.1 (juego/paseos.gd), con Pillow.

Lee lo que dejó juego/medicion/capturas_paseos.gd en una carpeta:
    sin/ y con/                  cada vista sin vestir (--sin-paseos) y con los paseos, con el look Retro
    sin_sobrio/ y con_sobrio/    lo mismo con el look Sobrio (--aspecto Sobrio)

y arma en capturas/4.1/paseos/:
    lamina.jpg            antes y después de cada vista, con el look de fábrica (Retro)
    lamina_sobrio.jpg     las mismas, con el look Sobrio
    lamina_hallazgos.jpg  los seis hallazgos y la tranquera, de cerca, con la línea que dice Nico

    python3 herramientas/paseos_lamina.py <carpeta de capturas>
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
SALIDA = RAIZ / "capturas/4.1/paseos"
TEXTOS = RAIZ / "juego/copy/textos.md"
# Cada vista de la lámina de antes y después: (hora, id, título).
PARES = [
    ("tarde", "portillo", "El portillo, desde el playón"),
    ("tarde", "playon_oeste", "El playón, mirando al oeste"),
    ("tarde", "bifurcacion", "La bifurcación: el mirador o el arroyo"),
    ("tarde", "subida", "La subida"),
    ("tarde", "silleta", "La silleta: la pirca vieja y la huella por su paso"),
    ("tarde", "llegada_al_mirador", "La llegada al mirador"),
    ("tarde", "banco", "Sentado en el banco del mirador"),
    ("atardecer", "banco", "Sentado en el banco, al atardecer"),
    ("noche", "banco", "Sentado en el banco, de noche"),
    ("atardecer", "banco_al_oeste", "Desde el banco, hacia la vega y el abra"),
    ("tarde", "bajada", "La bajada a la vega"),
    ("tarde", "vega", "La vega: el bebedero bajo el sauce"),
    ("tarde", "piedra", "Sentado en la piedra de la playita"),
    ("tarde", "vuelta", "La vuelta, por el pie de la cara norte"),
    ("tarde", "pirca", "La pirca vieja, desde la vuelta"),
    ("tarde", "ruta_lomo", "El lomo desde la ruta"),
    ("tarde", "arado", "Enfrente: la huella junto al arroyo"),
    ("tarde", "tranquera", "Enfrente: donde termina la huella"),
    ("noche", "portillo", "El portillo, de noche"),
    ("noche", "bifurcacion", "La bifurcación, de noche"),
]
# Los hallazgos de cerca: (id de la vista, título, clave de lo que dice Nico).
HALLAZGOS = [
    ("h_herradura", "La herradura del portillo", "paseos.herradura"),
    ("h_nido", "El nido del poste de los carteles", "paseos.nido"),
    ("h_mojon", "El mojón del mirador", "paseos.mojon"),
    ("h_bebedero", "El bebedero de la vega", "paseos.bebedero"),
    ("h_marca", "La marca del esquinero", "paseos.marca"),
    ("h_arado", "El arado, enfrente", "paseos.arado"),
    ("h_tranquera", "La tranquera de alambre (no cuenta: es el límite)", "paseos.tranquera"),
]
FUENTES = [
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    "/System/Library/Fonts/Supplemental/Arial.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
]
TINTA = (236, 232, 222)
FONDO = (24, 25, 27)
ANTES = (150, 152, 150)
DESPUES = (240, 190, 90)


def letra(cuerpo):
    for ruta in FUENTES:
        if Path(ruta).exists():
            return ImageFont.truetype(ruta, cuerpo)
    return ImageFont.load_default()


def texto_de(clave):
    """El texto de una clave del guion (sin las notas)."""
    lineas = TEXTOS.read_text(encoding="utf-8").split("\n")
    for i, linea in enumerate(lineas):
        if linea.strip() == "`%s`" % clave:
            cuerpo = []
            for siguiente in lineas[i + 1:]:
                if re.match(r"^`[a-z0-9_.]+`$", siguiente.strip()) or siguiente.startswith("#"):
                    break
                if not siguiente.startswith(">"):
                    cuerpo.append(siguiente)
            return " ".join(cuerpo).strip()
    return ""


def antes_y_despues(carpeta, a, b, salida, titulo, bajada):
    lista = [p for p in PARES if all((carpeta / d / ("%s_%s.png" % (p[0], p[1]))).exists() for d in (a, b))]
    if not lista:
        return False
    ancho, alto, margen, cabeza = 576, 324, 16, 26
    bloque = ancho * 2 + margen
    por_fila = 2
    filas = (len(lista) + por_fila - 1) // por_fila
    hoja = Image.new("RGB", (margen + por_fila * (bloque + margen), 96 + filas * (alto + cabeza + margen)), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 14), titulo, font=letra(30), fill=TINTA)
    d.text((margen, 56), bajada, font=letra(16), fill=ANTES)
    for i, (hora, vista, nombre) in enumerate(lista):
        x = margen + (i % por_fila) * (bloque + margen)
        y = 96 + (i // por_fila) * (alto + cabeza + margen)
        d.text((x, y + 4), nombre, font=letra(16), fill=TINTA)
        for k, (sub, rotulo, color) in enumerate(((a, "antes", ANTES), (b, "con los paseos", DESPUES))):
            img = Image.open(carpeta / sub / ("%s_%s.png" % (hora, vista))).convert("RGB")
            hoja.paste(img.resize((ancho, alto), Image.LANCZOS), (x + k * ancho, y + cabeza))
            d.rectangle([x + k * ancho, y + cabeza, x + k * ancho + 9 * len(rotulo) + 14, y + cabeza + 20], fill=FONDO)
            d.text((x + k * ancho + 6, y + cabeza + 3), rotulo, font=letra(13), fill=color)
    salida.parent.mkdir(parents=True, exist_ok=True)
    hoja.save(salida, quality=88)
    print("  lámina", salida, "·", len(lista), "vistas")
    return True


def hallazgos(carpeta, sub, salida):
    lista = [h for h in HALLAZGOS if (carpeta / sub / ("tarde_%s.png" % h[0])).exists()]
    if not lista:
        return False
    ancho, alto, margen, pie = 576, 324, 16, 62
    por_fila = 3
    filas = (len(lista) + por_fila - 1) // por_fila
    hoja = Image.new("RGB", (margen + por_fila * (ancho + margen), 96 + filas * (alto + pie + margen)), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 14), "Paseos 4.1 · los hallazgos", font=letra(30), fill=TINTA)
    d.text(
        (margen, 56),
        "Cosas del campo: Nico las mira, dice una línea y las anota en «Cosas mías». Ninguna es un rastro.",
        font=letra(16),
        fill=ANTES,
    )
    for i, (vista, nombre, clave) in enumerate(lista):
        x = margen + (i % por_fila) * (ancho + margen)
        y = 96 + (i // por_fila) * (alto + pie + margen)
        img = Image.open(carpeta / sub / ("tarde_%s.png" % vista)).convert("RGB")
        hoja.paste(img.resize((ancho, alto), Image.LANCZOS), (x, y))
        d.text((x, y + alto + 6), nombre, font=letra(16), fill=DESPUES)
        dicho = "«%s»" % texto_de(clave)
        # La línea de Nico, partida en dos renglones si no entra.
        renglones, actual = [], ""
        for palabra in dicho.split(" "):
            if d.textlength(actual + " " + palabra, font=letra(13)) > ancho - 8 and actual:
                renglones.append(actual)
                actual = palabra
            else:
                actual = (actual + " " + palabra).strip()
        renglones.append(actual)
        for k, renglon in enumerate(renglones[:2]):
            d.text((x, y + alto + 28 + k * 16), renglon, font=letra(13), fill=TINTA)
    hoja.save(salida, quality=88)
    print("  lámina", salida, "·", len(lista), "hallazgos")
    return True


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 1
    carpeta = Path(sys.argv[1])
    hecho = antes_y_despues(
        carpeta,
        "sin",
        "con",
        SALIDA / "lamina.jpg",
        "Paseos 4.1 · antes y después (look Retro, el de fábrica)",
        "A la izquierda, el relieve como lo dejó la forma (--sin-paseos); a la derecha, con los paseos.",
    )
    antes_y_despues(
        carpeta,
        "sin_sobrio",
        "con_sobrio",
        SALIDA / "lamina_sobrio.jpg",
        "Paseos 4.1 · antes y después (look Sobrio)",
        "A la izquierda, el relieve como lo dejó la forma (--sin-paseos); a la derecha, con los paseos.",
    )
    hallazgos(carpeta, "con_sobrio" if (carpeta / "con_sobrio").exists() else "con", SALIDA / "lamina_hallazgos.jpg")
    return 0 if hecho else 1


if __name__ == "__main__":
    sys.exit(main())
