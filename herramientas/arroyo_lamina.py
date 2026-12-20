#!/usr/bin/env python3
"""La lámina del arroyo de la 4.1 (juego/arroyo.gd), con Pillow.

Lee lo que dejó juego/medicion/capturas_arroyo.gd en capturas/4.1/arroyo:
    antes/Sobrio, antes/Retro       el agua provisoria de la maqueta (la rama t3/4.1-relieve)
    despues/Sobrio, despues/Retro   el arroyo
    despues2/Sobrio                 (optativa) los controles otra vez, para saber cuánto difieren dos corridas iguales
y arma capturas/4.1/arroyo/lamina.jpg: cada vista antes y después, de tarde; el arroyo al atardecer, de
noche y con la lluvia del martes; las mismas vistas con el look Retro (el de fábrica); y lo que no tenía que
cambiar (el tajamar, de tarde, de noche y en el apagón), con el porcentaje de píxeles que difieren.

    python3 herramientas/arroyo_lamina.py [carpeta]
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
# Cada vista con su título, en el orden en que se muestra.
PARES = [
    ("tarde_vega", "La vega, hacia la olla y la peña"),
    ("tarde_vado", "El vado, hacia el rincón"),
    ("tarde_aguas_abajo", "Aguas abajo, desde la terraza"),
    ("tarde_alcantarilla_sur", "La salida de la alcantarilla"),
    ("tarde_playita", "La playita, frente a la olla"),
    ("tarde_mirador", "Desde el mirador"),
    ("tarde_enfrente_meandro", "Enfrente: el meandro"),
    ("tarde_enfrente", "Enfrente, hacia la quebrada"),
    ("tarde_enfrente_puente", "Enfrente: el vado"),
    ("tarde_ruta_alcantarilla", "La alcantarilla, desde la ruta"),
]
HORAS = [
    ("atardecer_vega", "Al atardecer"),
    ("atardecer_olla", "Al atardecer, la olla"),
    ("noche_vega", "De noche"),
    ("noche_agua_cerca", "De noche, el vado"),
    ("lluvia_vega", "Con la tormenta del martes, crecido"),
    ("lluvia_vado", "Crecido: el vado"),
    ("tarde_barranca_sur", "La barranca de la orilla este"),
    ("tarde_rincon", "Desde el rincón"),
]
RETRO = [
    ("tarde_vega", "La vega"),
    ("tarde_vado", "El vado"),
    ("tarde_enfrente_meandro", "Enfrente"),
    ("noche_vega", "De noche"),
]
CONTROLES = [
    ("tarde_paredon_al_oeste", "El paredón, hacia el oeste (tarde)"),
    ("noche_paredon_al_oeste", "El paredón, hacia el oeste (noche)"),
    ("apagon_paredon_al_oeste", "El paredón, hacia el oeste (apagón)"),
    ("apagon_orilla_sur", "La orilla sur, hacia la boca (apagón)"),
    ("tarde_boca_tajamar", "La orilla norte, hacia la boca (tarde)"),
    ("apagon_boca_tajamar", "La orilla norte, hacia la boca (apagón)"),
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
ANCHO, ALTO = 576, 324
MARGEN, CABEZA = 18, 26


def letra(cuerpo):
    for ruta in FUENTES:
        if Path(ruta).exists():
            return ImageFont.truetype(ruta, cuerpo)
    return ImageFont.load_default()


def abrir(ruta):
    return Image.open(ruta).convert("RGB").resize((ANCHO, ALTO), Image.LANCZOS) if ruta.exists() else None


def difieren(a, b):
    """Porcentaje de píxeles que cambian más de lo que cambia el ruido entre dos corridas."""
    resta = ImageChops.difference(a, b).convert("L")
    return 100.0 * sum(1 for v in resta.getdata() if v > 24) / (resta.width * resta.height)


def bloque(hoja, dibujo, y, titulo, celdas, por_fila):
    """Un título y sus celdas [(imagen, rótulo, color)], `por_fila` por renglón. Devuelve la Y que sigue."""
    dibujo.text((MARGEN, y), titulo, fill=TINTA, font=letra(22))
    y += 36
    for i, (imagen, rotulo, color) in enumerate(celdas):
        x = MARGEN + (i % por_fila) * (ANCHO + MARGEN // 2)
        fila_y = y + (i // por_fila) * (ALTO + CABEZA + 8)
        dibujo.text((x, fila_y), rotulo, fill=color, font=letra(14))
        if imagen:
            hoja.paste(imagen, (x, fila_y + CABEZA - 6))
    filas = (len(celdas) + por_fila - 1) // por_fila
    return y + filas * (ALTO + CABEZA + 8) + 14


def main():
    carpeta = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "capturas/4.1/arroyo"
    por_fila = 4
    ancho = MARGEN * 2 + por_fila * ANCHO + (por_fila - 1) * (MARGEN // 2)
    renglones = (len(PARES) * 2 + 3) // 4 + (len(HORAS) + 3) // 4 + (len(RETRO) * 2 + 3) // 4
    renglones += (len(CONTROLES) * 2 + 3) // 4
    alto = 90 + renglones * (ALTO + CABEZA + 8) + 4 * 60
    hoja = Image.new("RGB", (ancho, alto), FONDO)
    dibujo = ImageDraw.Draw(hoja)
    dibujo.text((MARGEN, 14), "MADRUGADA 4.1 · El arroyo", fill=TINTA, font=letra(30))
    dibujo.text(
        (MARGEN, 52),
        "Antes: el agua provisoria de la maqueta. Después: el agua con su sombreador, el lecho, las piedras,"
        " la barranca y la alcantarilla. Capturas del juego, 1152 × 648.",
        fill=ANTES,
        font=letra(14),
    )
    y = 86
    celdas = []
    for vista, titulo in PARES:
        celdas.append((abrir(carpeta / "antes/Sobrio" / (vista + ".png")), titulo + " · antes", ANTES))
        celdas.append((abrir(carpeta / "despues/Sobrio" / (vista + ".png")), titulo + " · después", DESPUES))
    y = bloque(hoja, dibujo, y, "De tarde, antes y después (look Sobrio)", celdas, por_fila)
    celdas = [(abrir(carpeta / "despues/Sobrio" / (v + ".png")), t, DESPUES) for v, t in HORAS]
    y = bloque(hoja, dibujo, y, "Las otras horas, la lluvia y la barranca", celdas, por_fila)
    celdas = []
    for vista, titulo in RETRO:
        celdas.append((abrir(carpeta / "antes/Retro" / (vista + ".png")), titulo + " · antes", ANTES))
        celdas.append((abrir(carpeta / "despues/Retro" / (vista + ".png")), titulo + " · después", DESPUES))
    y = bloque(hoja, dibujo, y, "Con el look Retro, el de fábrica", celdas, por_fila)
    celdas = []
    for vista, titulo in CONTROLES:
        a = abrir(carpeta / "antes/Sobrio" / (vista + ".png"))
        b = abrir(carpeta / "despues/Sobrio" / (vista + ".png"))
        cuanto = " · %.2f %% de píxeles" % difieren(a, b) if a and b else ""
        # La niebla y las nubes se mueven: lo que difieren dos corridas iguales (despues y despues2) es el piso.
        c = abrir(carpeta / "despues2/Sobrio" / (vista + ".png"))
        if b and c:
            cuanto += " (dos corridas iguales: %.2f %%)" % difieren(b, c)
        celdas.append((a, titulo + " · antes", ANTES))
        celdas.append((b, titulo + " · después" + cuanto, DESPUES))
        if a and b:
            print("%-28s %s" % (vista, cuanto))
    y = bloque(hoja, dibujo, y, "Lo que no tenía que cambiar: el tajamar", celdas, por_fila)
    hoja = hoja.crop((0, 0, ancho, y))
    salida = carpeta / "lamina.jpg"
    hoja.save(salida, quality=86)
    print(salida, hoja.size)


if __name__ == "__main__":
    main()
