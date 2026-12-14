#!/usr/bin/env python3
"""Convierte una foto de frente en la textura de cara de un personaje.

Uso:
  python3 herramientas/caras.py mariana foto.png 412,540 610,538 511,742 [--colores 48] [--jpeg 0]

Los tres pares son, en píxeles de la foto: centro del ojo izquierdo de la imagen,
centro del ojo derecho y centro de la boca. La salida es juego/caras/<id>.png,
alineada con la cabeza de personas.gd y con los bordes desvanecidos.
--colores baja la paleta y --jpeg (calidad, 0 = sin) le pasa una compresión de foto vieja.
"""
import io
import sys
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter, ImageOps

# Rectángulo de la máscara en metros, en el espacio de la cabeza (ver personas.gd).
X0, X1 = -.085, .085
Y0, Y1 = -.005, .215
ANCHO, ALTO = 128, 166
OJO_X, OJO_Y, BOCA_Y = .034, .111, .056
SUPER = 4


def a_pixel(x, y, escala=1):
    return ((x - X0) / (X1 - X0) * ANCHO * escala, (Y1 - y) / (Y1 - Y0) * ALTO * escala)


def resolver(m, v):
    """Resuelve un sistema de 3x3 por Cramer."""
    def det(a):
        return (a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1])
                - a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0])
                + a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0]))
    d = det(m)
    if abs(d) < 1e-9:
        raise SystemExit("Los tres puntos están alineados. Revisá ojos y boca.")
    salida = []
    for c in range(3):
        copia = [fila[:] for fila in m]
        for f in range(3):
            copia[f][c] = v[f]
        salida.append(det(copia) / d)
    return salida


def main():
    args = sys.argv[1:]
    opciones = {"--colores": 48, "--jpeg": 0}
    for clave in opciones:
        if clave in args:
            i = args.index(clave)
            opciones[clave] = int(args[i + 1])
            del args[i:i + 2]
    if len(args) != 5:
        raise SystemExit(__doc__)
    nombre, foto = args[0], args[1]
    origen = [tuple(float(n) for n in p.split(",")) for p in args[2:5]]
    destino = [a_pixel(-OJO_X, OJO_Y, SUPER), a_pixel(OJO_X, OJO_Y, SUPER), a_pixel(0, BOCA_Y, SUPER)]
    imagen = ImageOps.exif_transpose(Image.open(foto)).convert("RGB")
    # PIL pide la transformación inversa: de cada píxel de salida al de la foto.
    m = [[d[0], d[1], 1] for d in destino]
    a = resolver(m, [o[0] for o in origen])
    b = resolver(m, [o[1] for o in origen])
    grande = imagen.transform((ANCHO * SUPER, ALTO * SUPER), Image.AFFINE, a + b, Image.BICUBIC)
    cara = grande.resize((ANCHO, ALTO), Image.LANCZOS)
    if opciones["--jpeg"] > 0:
        # Bloques y bordes sucios de una cámara digital barata, sin llegar a romper la cara.
        buf = io.BytesIO()
        cara.save(buf, "JPEG", quality=opciones["--jpeg"], subsampling=2)
        cara = Image.open(io.BytesIO(buf.getvalue())).convert("RGB")
    # Algo de dureza de época: menos colores y un leve contraste, sin correr el tono de la piel.
    cara = ImageEnhance.Contrast(cara).enhance(1.12).quantize(colors=opciones["--colores"], dither=Image.Dither.NONE).convert("RGB")
    # La foto solo cubre el óvalo de la cabeza: ancho por altura según personas.gd.
    filas = [(.012, .042), (.036, .074), (.085, .086), (.127, .09), (.175, .086), (.2, .07)]
    alfa = Image.new("L", (ANCHO, ALTO), 0)
    px = alfa.load()
    for y in range(ALTO):
        my = Y1 - (y + .5) / ALTO * (Y1 - Y0)
        if my < filas[0][0] or my > filas[-1][0]:
            continue
        for i in range(len(filas) - 1):
            if filas[i][0] <= my <= filas[i + 1][0]:
                k = (my - filas[i][0]) / (filas[i + 1][0] - filas[i][0])
                lado = filas[i][1] + (filas[i + 1][1] - filas[i][1]) * k
                break
        borde = min(my - filas[0][0], filas[-1][0] - my) / .018
        for x in range(ANCHO):
            mx = X0 + (x + .5) / ANCHO * (X1 - X0)
            lateral = (lado - abs(mx)) / .014
            px[x, y] = int(255 * max(0.0, min(1.0, lateral, borde)))
    alfa = alfa.filter(ImageFilter.GaussianBlur(1.2))
    cara.putalpha(alfa)
    salida = Path(__file__).resolve().parent.parent / "juego" / "caras" / (nombre + ".png")
    salida.parent.mkdir(parents=True, exist_ok=True)
    cara.save(salida)
    print(salida)


if __name__ == "__main__":
    main()
