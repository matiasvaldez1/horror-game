"""Láminas de la revisión de aspecto: por cada vista, el antes y los tres looks en una grilla con rótulo.

    python3 herramientas/laminas_aspecto.py [capturas/4.0/aspecto]

Lee <carpeta>/antes, sobrio, cinta y consola (las saca juego/medicion/capturas_aspecto.gd) y guarda
<carpeta>/laminas/<vista>.jpg (las capturas sueltas quedan en PNG, sin pérdida). Necesita Pillow.
"""
from pathlib import Path
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
COLUMNAS = [("antes", "ANTES"), ("sobrio", "SOBRIO"), ("cinta", "CINTA"), ("consola", "CONSOLA")]
FRANJA = 44
MARGEN = 8
FONDO = (14, 16, 18)
LETRA = (232, 226, 210)


def fuente(tam):
    ruta = RAIZ / "juego/fuentes/Oswald-Variable.ttf"
    try:
        return ImageFont.truetype(str(ruta), tam)
    except OSError:
        return ImageFont.load_default()


def lamina(carpeta, vista):
    cuadros = []
    for sub, rotulo in COLUMNAS:
        ruta = carpeta / sub / vista
        if ruta.exists():
            cuadros.append((rotulo, Image.open(ruta).convert("RGB")))
    if len(cuadros) < 2:
        return None
    ancho, alto = cuadros[0][1].size
    filas = (len(cuadros) + 1) // 2
    hoja = Image.new("RGB", (ancho * 2 + MARGEN * 3, (alto + FRANJA) * filas + MARGEN * (filas + 1)), FONDO)
    pincel = ImageDraw.Draw(hoja)
    letra = fuente(26)
    for i, (rotulo, img) in enumerate(cuadros):
        x = MARGEN + (i % 2) * (ancho + MARGEN)
        y = MARGEN + (i // 2) * (alto + FRANJA + MARGEN)
        pincel.text((x + 6, y + 4), rotulo + "  ·  " + vista.removesuffix(".png"), font=letra, fill=LETRA)
        hoja.paste(img.resize((ancho, alto)), (x, y + FRANJA))
    return hoja


def main():
    carpeta = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "capturas/4.0/aspecto"
    if not carpeta.is_absolute():
        carpeta = RAIZ / carpeta
    salida = carpeta / "laminas"
    salida.mkdir(parents=True, exist_ok=True)
    vistas = sorted(p.name for p in (carpeta / "antes").glob("*.png"))
    for vista in vistas:
        hoja = lamina(carpeta, vista)
        if hoja is None:
            continue
        destino = salida / (vista.removesuffix(".png") + ".jpg")
        hoja.save(destino, quality=92)
        print("lámina", destino)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
