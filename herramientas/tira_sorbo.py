#!/usr/bin/env python3
"""Lámina del sorbo de mate: arma capturas/0.8/mate_sorbo/tira.png con las capturas de
juego/capturas_sorbo.gd (un sorbo del medio arriba, el último en el medio y uno soltado a
mitad de la subida abajo, seis cuadros por fila).

    python3 herramientas/tira_sorbo.py /tmp/tn_sorbo
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parent.parent
ANCHO, ALTO = 384, 216
MARGEN = 6


def main():
    origen = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/tn_sorbo")
    filas = []
    for prefijo in ("sorbo", "ultimo", "suelta"):
        cuadros = sorted(origen.glob(prefijo + "_*.png"))
        filas.append(cuadros[:6])
        filas.append(cuadros[6:12])
    alto_titulo = 22
    lamina = Image.new("RGB", (6 * (ANCHO + MARGEN) + MARGEN, len(filas) * (ALTO + MARGEN + alto_titulo) + MARGEN), "#111214")
    dibujo = ImageDraw.Draw(lamina)
    for f, cuadros in enumerate(filas):
        y = MARGEN + f * (ALTO + MARGEN + alto_titulo)
        for c, ruta in enumerate(cuadros):
            x = MARGEN + c * (ANCHO + MARGEN)
            img = Image.open(ruta).convert("RGB").resize((ANCHO, ALTO), Image.LANCZOS)
            lamina.paste(img, (x, y + alto_titulo))
            dibujo.text((x + 4, y + 5), ruta.stem, fill="#d8d2c2")
    destino = RAIZ / "capturas/0.8/mate_sorbo"
    destino.mkdir(parents=True, exist_ok=True)
    lamina.save(destino / "tira.png", optimize=True)
    print(destino / "tira.png")


if __name__ == "__main__":
    main()
