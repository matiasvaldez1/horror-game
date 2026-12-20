#!/usr/bin/env python3
"""La lámina final del paisaje de la 4.1, con Pillow: la 4.0.3 al lado de la 4.1, vista por vista.

Lee lo que dejó juego/medicion/capturas_relieve.gd con `--bloques final` en una carpeta por look:
    <carpeta>/retro/sin/ y <carpeta>/retro/con/      la 4.0.3 (--sin-relieve) y la 4.1, con el look Retro
    <carpeta>/sobrio/sin/ y <carpeta>/sobrio/con/    lo mismo con el look Sobrio

y arma en capturas/4.1/:
    lamina_final.jpg          cada vista de tarde, antes y después, y la 4.1 al atardecer y de noche (Retro)
    lamina_final_sobrio.jpg   lo mismo con el look Sobrio
    lamina_final_horas.jpg    el atardecer y la noche, antes y después (Retro)

    python3 herramientas/paisaje_lamina.py [carpeta]      (por defecto, capturas/4.1/final)
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
SALIDA = RAIZ / "capturas/4.1"
# Las vistas del bloque «final» de capturas_relieve.gd: (id, título).
VISTAS = [
    ("caja", "Desde la caja: la vidriera"),
    ("playon_enfrente", "El playón hacia enfrente: el auto gris en la banquina"),
    ("playon_oeste", "El playón hacia el oeste: el portillo y el lomo"),
    ("ruta_oeste", "Llegando por la ruta desde el oeste"),
    ("ruta_este", "Llegando por la ruta desde el este"),
    ("mirador", "El mirador del lomo, hacia la estación"),
    ("arroyo", "El arroyo, desde la vega"),
    ("estacion", "La estación, desde la banquina"),
    ("patio", "El patio del este, desde el playón"),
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


def lamina(carpeta, columnas, salida, titulo, bajada):
    """columnas: (subcarpeta, hora, rótulo, color). Una fila por vista."""
    lista = [v for v in VISTAS if all((carpeta / c[0] / ("%s_%s.png" % (c[1], v[0]))).exists() for c in columnas)]
    if not lista:
        print("  sin capturas para", salida.name, "en", carpeta)
        return False
    ancho, alto, margen, cabeza = 576, 324, 14, 26
    hoja = Image.new(
        "RGB", (margen * 2 + len(columnas) * ancho, 96 + len(lista) * (alto + cabeza + margen)), FONDO
    )
    d = ImageDraw.Draw(hoja)
    d.text((margen, 14), titulo, font=letra(30), fill=TINTA)
    d.text((margen, 56), bajada, font=letra(16), fill=ANTES)
    for i, (vista, nombre) in enumerate(lista):
        y = 96 + i * (alto + cabeza + margen)
        d.text((margen, y + 4), nombre, font=letra(16), fill=TINTA)
        for k, (sub, hora, rotulo, color) in enumerate(columnas):
            img = Image.open(carpeta / sub / ("%s_%s.png" % (hora, vista))).convert("RGB")
            x = margen + k * ancho
            hoja.paste(img.resize((ancho, alto), Image.LANCZOS), (x, y + cabeza))
            d.rectangle([x, y + cabeza, x + d.textlength(rotulo, font=letra(13)) + 12, y + cabeza + 20], fill=FONDO)
            d.text((x + 6, y + cabeza + 3), rotulo, font=letra(13), fill=color)
    salida.parent.mkdir(parents=True, exist_ok=True)
    hoja.save(salida, quality=88)
    print("  lámina", salida, "·", len(lista), "vistas")
    return True


def main():
    carpeta = Path(sys.argv[1]) if len(sys.argv) > 1 else SALIDA / "final"
    bajada = "La misma cámara y la misma hora de la campaña. «4.0.3» es el juego con --sin-relieve."
    hecho = False
    for look, nombre, archivo in (("retro", "Retro, el de fábrica", "lamina_final.jpg"), ("sobrio", "Sobrio", "lamina_final_sobrio.jpg")):
        hecho = lamina(
            carpeta / look,
            [
                ("sin", "tarde", "4.0.3 · tarde", ANTES),
                ("con", "tarde", "4.1 · tarde", DESPUES),
                ("con", "atardecer", "4.1 · atardecer", DESPUES),
                ("con", "noche", "4.1 · noche", DESPUES),
            ],
            SALIDA / archivo,
            "MADRUGADA 4.1 · el paisaje, antes y después (look %s)" % nombre,
            bajada,
        ) or hecho
    lamina(
        carpeta / "retro",
        [
            ("sin", "atardecer", "4.0.3 · atardecer", ANTES),
            ("con", "atardecer", "4.1 · atardecer", DESPUES),
            ("sin", "noche", "4.0.3 · noche", ANTES),
            ("con", "noche", "4.1 · noche", DESPUES),
        ],
        SALIDA / "lamina_final_horas.jpg",
        "MADRUGADA 4.1 · el atardecer y la noche, antes y después (look Retro)",
        bajada,
    )
    return 0 if hecho else 1


if __name__ == "__main__":
    sys.exit(main())
