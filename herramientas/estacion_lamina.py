#!/usr/bin/env python3
"""Las láminas de la vida de la estación (juego/estacion_vida.gd), con Pillow.

Lee lo que dejó juego/medicion/capturas_estacion.gd en una carpeta:
    sin/ y con/                  las vistas con el playón de antes (--sin-vida) y con el de ahora
    control/sin/ y control/con/  lo que no tiene que cambiar o hay que mirar con cuidado
    con/planta.png y planta.json la vista cenital y lo que ocupa cada cosa
    con/llamadas_alta.json ...   las llamadas de dibujo de cada vista (y las de Baja, si se midió)
    sobrio/con/                  las mismas vistas con el look Sobrio (si están)

y arma, en la carpeta de salida (por defecto capturas/4.1/estacion):
    lamina.jpg          antes y después de cada vista, de tarde, al atardecer y de noche
    lamina_control.jpg  antes y después de la portada, los planos fijos, la caja, el auto gris y el fondo
    plano.jpg           la planta del playón con rótulos

    python3 herramientas/estacion_lamina.py <carpeta de capturas> [carpeta de salida]
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
ANCHO = 720
# Cómo se llama cada vista en la lámina, en el orden en que se muestran: [archivo, rótulo].
VISTAS = [
    ("tarde_llegando", "Llegando a la estación"),
    ("tarde_desde_enfrente", "Desde la banquina de enfrente"),
    ("tarde_vereda", "La vereda: la jardinera, la lata y, al fondo, la santa rita"),
    ("tarde_pared_oeste", "La pared del oeste: la santa rita y el bicicletero"),
    ("tarde_rincon", "El rincón de la parra: el sillón, el bebedero y la manguera"),
    ("tarde_desde_el_sillon", "Sentado en el sillón de la parra"),
    ("tarde_patio", "El patio del este, desde el playón"),
    ("tarde_patio_desde_el_auto", "El patio, desde el auto de Nico"),
    ("tarde_desde_el_banco", "Sentado en el banco del patio"),
    ("tarde_canteros", "La entrada del este: las cubiertas y el aguaribay"),
    ("tarde_desde_el_este", "Llegando desde el pueblo"),
    ("tarde_surtidores_al_shop", "De los surtidores al shop"),
    ("atardecer_llegando", "Al atardecer, llegando"),
    ("atardecer_patio", "Al atardecer, el patio"),
    ("noche_llegando", "De noche, llegando"),
    ("noche_surtidores_al_shop", "De noche, de los surtidores al shop"),
    ("noche_patio", "De noche, el patio"),
    ("noche_desde_el_banco", "De noche, sentado en el banco"),
    ("noche_rincon", "De noche, el rincón de la parra"),
    ("noche_canteros", "De noche, la entrada del este"),
]
CONTROLES = [
    ("tarde_caja", "Desde la caja, de tarde", ""),
    ("noche_caja", "Desde la caja, de noche", ""),
    ("tarde_playon_enfrente", "El playón, hacia el auto gris", ""),
    ("tarde_playon_al_auto", "Desde el descanso, hacia el auto gris", "control"),
    ("portada_1_exterior", "Portada · 1 exterior", "control"),
    ("portada_2_surtidores", "Portada · 2 surtidores", "control"),
    ("portada_3_nico", "Portada · 3 Nico", "control"),
    ("portada_4_auto", "Portada · 4 el auto", "control"),
    ("portada_6_retornables", "Portada · 6 retornables", "control"),
    ("plano_entrada", "La entrada del martes", "control"),
    ("plano_entrega", "El final «entrega» (encuadre, con la luz de la tarde)", "control"),
    ("tarde_tarde_llegada", "La vista «tarde_llegada» del presupuesto", "control"),
    ("tarde_tranquerita", "La tranquerita", "control"),
    ("tarde_sendero_a_estacion", "Del sendero a la estación, de tarde", "control"),
    ("noche_sendero_a_estacion", "Del sendero a la estación, de noche", "control"),
    ("tarde_claro_a_estacion", "Del claro a la estación, de tarde", "control"),
    ("noche_claro_a_estacion", "Del claro a la estación, de noche", "control"),
    ("tarde_mirador_a_estacion", "Del mirador a la estación", "control"),
]
SOBRIO = ["tarde_llegando", "tarde_patio", "tarde_rincon", "tarde_pared_oeste", "noche_patio", "noche_surtidores_al_shop"]
# Los rótulos del plano: cómo se nombra cada pieza anotada por estacion_vida.gd.
NOMBRES = {
    "paraiso_copa": "paraíso",
    "aguaribay_copa": "aguaribay",
    "mesa": "mesa de cemento",
    "banco": "banco",
    "tacho": "tacho",
    "chulengo": "chulengo",
    "cerco": "cerco verde (madreselva)",
    "parra": "parra",
    "sillon": "sillón",
    "bebedero": "bebedero",
    "canilla": "canilla y manguera",
    "jardinera": "jardinera",
    "santa_rita": "santa rita",
    "bicicletero": "bicicletero",
}


def letra(tam):
    for ruta in ["/System/Library/Fonts/Helvetica.ttc", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if Path(ruta).exists():
            return ImageFont.truetype(ruta, tam)
    return ImageFont.load_default()


def cambio(a, b):
    """Qué porcentaje de la imagen cambió de verdad (más que el grano de la cinta)."""
    d = ImageChops.difference(a, b).convert("L").histogram()
    return 100.0 * sum(d[24:]) / (a.width * a.height)


def par(base, carpeta, nombre, rotulo, llamadas):
    sub = Path(carpeta) if carpeta else Path()
    antes = base / sub / "sin" / (nombre + ".png")
    ahora = base / sub / "con" / (nombre + ".png")
    if not antes.exists() or not ahora.exists():
        return None
    a = Image.open(antes).convert("RGB")
    b = Image.open(ahora).convert("RGB")
    alto = round(a.height * ANCHO / a.width)
    fila = Image.new("RGB", (ANCHO * 2 + 12, alto + 30), (18, 18, 18))
    fila.paste(a.resize((ANCHO, alto), Image.LANCZOS), (0, 30))
    fila.paste(b.resize((ANCHO, alto), Image.LANCZOS), (ANCHO + 12, 30))
    d = ImageDraw.Draw(fila)
    datos = "cambió el %.1f %%" % cambio(a, b)
    for calidad, tabla in llamadas.items():
        sin, con = tabla
        if nombre in sin and nombre in con:
            datos += "  ·  llamadas %s: %d a %d (%+d)" % (calidad, sin[nombre][0], con[nombre][0], con[nombre][0] - sin[nombre][0])
    d.text((6, 6), rotulo + "  ·  antes", font=letra(15), fill=(235, 235, 220))
    d.text((ANCHO + 18, 6), "después  ·  " + datos, font=letra(15), fill=(235, 235, 220))
    return fila


def apilar(filas, titulo, pie=""):
    filas = [f for f in filas if f is not None]
    if not filas:
        return None
    ancho = max(f.width for f in filas)
    alto = sum(f.height for f in filas) + 54 + (26 if pie else 0)
    hoja = Image.new("RGB", (ancho, alto), (18, 18, 18))
    d = ImageDraw.Draw(hoja)
    d.text((8, 12), titulo, font=letra(22), fill=(255, 220, 120))
    y = 48
    for f in filas:
        hoja.paste(f, (0, y))
        y += f.height
    if pie:
        d.text((8, y + 4), pie, font=letra(14), fill=(190, 190, 180))
    return hoja


def leer_llamadas(base):
    tablas = {}
    for calidad in ["alta", "baja"]:
        sin = base / "sin" / ("llamadas_%s.json" % calidad)
        con = base / "con" / ("llamadas_%s.json" % calidad)
        if sin.exists() and con.exists():
            tablas[calidad.capitalize()] = (json.loads(sin.read_text()), json.loads(con.read_text()))
    return tablas


def plano(base, salida):
    foto = base / "con" / "planta.png"
    medidas = base / "con" / "planta.json"
    if not foto.exists() or not medidas.exists():
        return
    m = json.loads(medidas.read_text())
    img = Image.open(foto).convert("RGB")
    px = img.height / m["alto_m"]

    def a_px(x, z):
        return (img.width / 2 + (x - m["centro"][0]) * px, img.height / 2 + (z - m["centro"][1]) * px)

    d = ImageDraw.Draw(img, "RGBA")
    puestos = set()
    for nombre, x, z, ancho, largo, alto, solido in m.get("vida", []):
        a = a_px(x, z)
        b = a_px(x + ancho, z + largo)
        color = (255, 220, 90, 255) if solido else (120, 230, 140, 255)
        d.rectangle([a, b], outline=color, width=2)
        if nombre in NOMBRES and nombre not in puestos:
            puestos.add(nombre)
            d.rectangle([b[0] + 4, a[1] - 2, b[0] + 12 + letra(22).getlength(NOMBRES[nombre]), a[1] + 26], fill=(0, 0, 0, 170))
            d.text((b[0] + 8, a[1]), NOMBRES[nombre], font=letra(22), fill=color)
    d.rectangle([0, 0, img.width, 64], fill=(0, 0, 0, 190))
    d.text((16, 8), "LA VIDA DE LA ESTACIÓN · planta del playón (el norte y la ruta, arriba)", font=letra(26), fill=(255, 220, 120))
    d.text((16, 40), "amarillo: lo que frena (27 cuerpos)  ·  verde: lo que no (copas, cerco, parra, santa rita)", font=letra(18), fill=(230, 230, 220))
    img.resize((img.width * 2 // 3, img.height * 2 // 3), Image.LANCZOS).save(salida / "plano.jpg", quality=86)
    print("plano.jpg")


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    base = Path(sys.argv[1])
    salida = Path(sys.argv[2]) if len(sys.argv) > 2 else RAIZ / "capturas/4.1/estacion"
    salida.mkdir(parents=True, exist_ok=True)
    llamadas = leer_llamadas(base)
    filas = [par(base, "", n, r, llamadas) for n, r in VISTAS]
    sobrias = []
    for n in SOBRIO:
        f = base / "sobrio" / "con" / (n + ".png")
        if f.exists():
            sobrias.append(Image.open(f).convert("RGB"))
    hoja = apilar(filas, "LA VIDA DE LA ESTACIÓN · antes y después (look Retro, calidad Alta)")
    if hoja and sobrias:
        alto = round(sobrias[0].height * ANCHO / sobrias[0].width)
        franja = Image.new("RGB", (hoja.width, ((len(sobrias) + 1) // 2) * alto + 40), (18, 18, 18))
        ImageDraw.Draw(franja).text((8, 8), "Lo mismo, con el look Sobrio", font=letra(22), fill=(255, 220, 120))
        for k, s in enumerate(sobrias):
            franja.paste(s.resize((ANCHO, alto), Image.LANCZOS), ((k % 2) * (ANCHO + 12), 40 + (k // 2) * alto))
        junta = Image.new("RGB", (hoja.width, hoja.height + franja.height), (18, 18, 18))
        junta.paste(hoja, (0, 0))
        junta.paste(franja, (0, hoja.height))
        hoja = junta
    if hoja:
        hoja.save(salida / "lamina.jpg", quality=84)
        print("lamina.jpg", hoja.size)
    control = apilar(
        [par(base, c, n, r, llamadas) for n, r, c in CONTROLES],
        "LA VIDA DE LA ESTACIÓN · lo que no tenía que cambiar",
        "El porcentaje cuenta los píxeles que cambian más que el grano del look: la lluvia de la portada y las nubes mueven hasta medio punto solas.",
    )
    if control:
        control.save(salida / "lamina_control.jpg", quality=84)
        print("lamina_control.jpg", control.size)
    plano(base, salida)


if __name__ == "__main__":
    main()
