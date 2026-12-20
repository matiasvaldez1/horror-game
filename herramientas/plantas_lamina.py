"""Las láminas de lo plantado (docs/diseno/PLANTAS-4.1.md), a partir de las capturas sueltas de
juego/medicion/capturas_plantas.gd y de los controles de juego/medicion/capturas_relieve.gd.

    python3 herramientas/plantas_lamina.py [carpeta]      (por defecto capturas/4.1/plantas)

Espera en la carpeta:
    antes/<look>/con/<hora>_<vista>.png      la forma del relieve con lo plantado en volúmenes (rama t3/4.1-relieve)
    despues/<look>/con/<hora>_<vista>.png    lo mismo con la vegetación por especie
    baja/con/<hora>_<vista>.png              algunas vistas con la calidad Baja (opcional)
    control/antes/control/con/*.png y control/despues/control/con/*.png   lo que no tiene que cambiar
Escribe lamina.jpg (antes y después, con el look Retro de fábrica y una tira con Sobrio), lamina_especies.jpg
(cada especie de cerca) y lamina_control.jpg (los controles con su porcentaje de píxeles distintos).
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
FONDO = (22, 22, 24)
TINTA = (236, 232, 220)
ANTES = (240, 170, 90)
DESPUES = (140, 220, 130)
GRIS = (150, 150, 150)

# (hora, vista, título)
PAISAJE = [
    ("tarde", "caja", "Desde la caja"),
    ("tarde", "playon_enfrente", "Los surtidores, mirando enfrente"),
    ("tarde", "playon_cerro", "El playón, hacia el cerro del Puesto"),
    ("tarde", "playon_noroeste", "El playón, hacia la alcantarilla"),
    ("tarde", "playon_oeste", "El playón, hacia el lomo"),
    ("tarde", "surtidores_lomo", "Los surtidores, hacia el lomo"),
    ("tarde", "portillo", "El portillo"),
    ("tarde", "subida", "La subida"),
    ("tarde", "mirador", "El mirador, hacia la estación"),
    ("tarde", "mirador_oeste", "El mirador, hacia el oeste"),
    ("tarde", "mirador_norte", "El mirador, hacia el norte"),
    ("tarde", "bajada", "La bajada a la vega"),
    ("tarde", "vega", "La vega"),
    ("tarde", "playita", "La playita y la peña"),
    ("tarde", "bajo_sur", "El bajo, hacia el sur"),
    ("tarde", "ruta_abra", "La ruta, hacia el abra"),
    ("tarde", "arroyo_enfrente", "El arroyo de enfrente"),
    ("tarde", "campo_enfrente", "La tranquera de la estancia"),
    ("atardecer", "caja", "Desde la caja · atardecer"),
    ("atardecer", "playon_enfrente", "Los surtidores, mirando enfrente · atardecer"),
    ("atardecer", "playon_oeste", "El playón, hacia el lomo · atardecer"),
    ("atardecer", "mirador", "El mirador · atardecer"),
    ("atardecer", "mirador_oeste", "El mirador, hacia el oeste · atardecer"),
    ("atardecer", "vega", "La vega · atardecer"),
    ("noche", "caja", "Desde la caja · noche"),
    ("noche", "playon_enfrente", "Los surtidores, mirando enfrente · noche"),
    ("noche", "playon_oeste", "El playón, hacia el lomo · noche"),
    ("noche", "mirador", "El mirador · noche"),
    ("niebla", "playon_al_lomo", "El playón, hacia el lomo · la niebla del jueves"),
    ("apagon", "playon_al_lomo", "El playón, hacia el lomo · el apagón del sábado"),
]
SOBRIO = [
    ("tarde", "playon_enfrente", "Los surtidores, mirando enfrente"),
    ("tarde", "portillo", "El portillo"),
    ("tarde", "mirador_oeste", "El mirador, hacia el oeste"),
    ("tarde", "vega", "La vega"),
    ("atardecer", "playon_oeste", "El playón, hacia el lomo · atardecer"),
    ("noche", "playon_oeste", "El playón, hacia el lomo · noche"),
]
ESPECIES = [
    ("tarde", "espinillos_en_flor", "Espinillos en flor, al pie de la lomada"),
    ("tarde", "espinillos_cara_norte", "Espinillos y chañares bajos, en la cara norte del lomo"),
    ("tarde", "paraisos_llegada", "Paraísos en flor y eucaliptos jóvenes, en la llegada"),
    ("tarde", "bajo_los_paraisos", "Bajo los paraísos"),
    ("tarde", "tala_del_hito", "El tala del hito"),
    ("tarde", "pajonal_del_lomo", "El pajonal del lomo"),
    ("tarde", "sauce_de_la_vega", "El sauce de la vega"),
    ("tarde", "juncos_de_la_playita", "Juncos y cortaderas, en la playita"),
    ("tarde", "cortaderas_del_bajo", "Cortaderas del bajo"),
    ("tarde", "alamos_de_la_pena", "Los álamos de la peña"),
    ("tarde", "galeria_del_arroyo", "La galería del arroyo de enfrente: sauces y álamos"),
    ("tarde", "sauces_del_arroyo", "Los sauces del arroyo"),
    ("tarde", "monte_de_irma", "El montecito de Irma: talas, algarrobos, molles"),
    ("tarde", "pie_de_la_lomada", "El pie de la lomada"),
    ("tarde", "talas_de_la_cabecera", "Las talas de la cabecera"),
    ("tarde", "cerro_desde_la_pirca", "El cerro del Puesto, desde la pirca"),
    ("tarde", "alamos_de_enfrente", "Los álamos de siempre, vestidos"),
    ("tarde", "cardos_de_la_banquina", "La banquina de enfrente"),
    ("noche", "paraisos_llegada", "La llegada · noche"),
    ("noche", "espinillos_en_flor", "Espinillos · noche"),
    ("noche", "sauce_de_la_vega", "El sauce de la vega · noche"),
    ("atardecer", "galeria_del_arroyo", "La galería del arroyo · atardecer"),
]
CONTROLES = [
    ("niebla_claro_a_estacion", "El claro → la estación · niebla del jueves"),
    ("niebla_claro_al_oeste", "El claro → el oeste · niebla del jueves"),
    ("niebla_entrada_al_oeste", "La entrada del sendero → el oeste · niebla"),
    ("apagon_paredon_al_oeste", "El paredón → el oeste · apagón"),
    ("apagon_orilla_sur_al_morro", "La orilla sur → el morro · apagón"),
    ("apagon_orilla_norte_al_oeste", "La orilla norte → el oeste · apagón"),
    ("apagon_sendero_al_noroeste", "El sendero → el noroeste · apagón"),
    ("noche_tajamar", "El tajamar · noche"),
    ("noche_paredon_al_oeste", "El paredón → el oeste · noche"),
    ("noche_orilla_sur_al_morro", "La orilla sur → el morro · noche"),
    ("tarde_tajamar", "El tajamar · tarde"),
    ("tarde_claro_a_estacion", "El claro → la estación · tarde"),
    ("tarde_claro_al_oeste", "El claro → el oeste · tarde"),
    ("tarde_sendero_al_oeste", "El sendero → el oeste · tarde"),
    ("tarde_orilla_sur_al_morro", "La orilla sur → el morro · tarde"),
    ("tarde_desde_el_playon", "El playón → el fondo · tarde"),
    ("destello_playon_norte", "El destello del apagón · playón al norte"),
    ("destello_playon_noroeste", "El destello del apagón · playón al noroeste"),
    ("destello_playon_oeste", "El destello del apagón · playón al oeste"),
    ("destello_ventanilla", "El destello del apagón · la ventanilla"),
    ("final_entrega_3", "El plano «entrega» · 3 s"),
    ("final_entrega_8", "El plano «entrega» · 8 s"),
    ("final_auto_gris_3", "El plano «auto gris»"),
    ("noche_portada_1", "La portada, plano 1 · noche"),
    ("noche_portada_2", "La portada, plano 2 · noche"),
    ("noche_portada_4", "La portada, plano 4 · noche"),
    ("noche_portada_llegada", "La portada, la llegada · noche"),
    ("tarde_portada_1", "La portada, plano 1 · tarde"),
    ("tarde_fuga", "La fuga del auto gris · tarde"),
    ("noche_fuga", "La fuga del auto gris · noche"),
    ("tarde_entrega", "Hacia la puerta de Irma · tarde"),
    ("tarde_fondo_del_playon", "El fondo del playón → la ruta · tarde"),
]


def letra(cuerpo):
    for ruta in ["/System/Library/Fonts/Helvetica.ttc", "/System/Library/Fonts/Supplemental/Arial.ttf"]:
        if Path(ruta).exists():
            return ImageFont.truetype(ruta, cuerpo)
    return ImageFont.load_default()


def distintos(a, b):
    """Porcentaje de píxeles que cambian entre dos capturas (la misma cuenta que relieve_lamina.py)."""
    d = ImageChops.difference(Image.open(a).convert("RGB"), Image.open(b).convert("RGB")).convert("L")
    return sum(1 for v in d.getdata() if v > 24) * 100.0 / (d.size[0] * d.size[1])


def rotulo(d, x, y, texto, color):
    caja = d.textbbox((0, 0), texto, font=letra(12))
    d.rectangle([x, y, x + caja[2] + 12, y + 18], fill=(0, 0, 0))
    d.text((x + 6, y + 3), texto, font=letra(12), fill=color)


def pares(salida, titulo, bajada, bloques, ancho=448):
    """bloques: [(subtítulo, [(título, antes, después, nota)])]. Dos pares por fila."""
    alto = ancho * 9 // 16
    margen, cabeza = 16, 24
    bloque = ancho * 2 + margen
    filas = sum(math.ceil(len(lista) / 2) for _, lista in bloques)
    hoja = Image.new("RGB", (margen + bloque * 2, 92 + len(bloques) * 40 + filas * (alto + cabeza + 8) + margen), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 14), titulo, font=letra(28), fill=TINTA)
    d.text((margen, 54), bajada, font=letra(14), fill=GRIS)
    y = 92
    for subtitulo, lista in bloques:
        d.text((margen, y + 8), subtitulo, font=letra(18), fill=TINTA)
        y += 40
        for i, (nombre, antes, despues, nota) in enumerate(lista):
            x0 = margen + (i % 2) * bloque
            y0 = y + (i // 2) * (alto + cabeza + 8)
            d.text((x0, y0 + 4), nombre + (("  ·  " + nota) if nota else ""), font=letra(13), fill=TINTA)
            for k, (ruta, marca, color) in enumerate([(antes, "ANTES · la forma, en volúmenes", ANTES), (despues, "DESPUÉS · por especie", DESPUES)]):
                x = x0 + k * ancho
                if ruta is not None and Path(ruta).exists():
                    hoja.paste(Image.open(ruta).convert("RGB").resize((ancho, alto), Image.LANCZOS), (x, y0 + cabeza))
                    rotulo(d, x, y0 + cabeza, marca, color)
                else:
                    d.rectangle([x, y0 + cabeza, x + ancho - 1, y0 + cabeza + alto - 1], outline=(60, 60, 60))
                    d.text((x + 12, y0 + cabeza + 12), "sin captura", font=letra(12), fill=GRIS)
        y += math.ceil(len(lista) / 2) * (alto + cabeza + 8)
    hoja.save(salida, quality=86)
    print("  lámina", salida, hoja.size)


def armar(carpeta, look, lista):
    filas = []
    for hora, vista, nombre in lista:
        archivo = "%s_%s.png" % (hora, vista)
        despues = carpeta / "despues" / look / "con" / archivo
        if despues.exists():
            filas.append((nombre, carpeta / "antes" / look / "con" / archivo, despues, ""))
    return filas


def lamina_control(carpeta, salida, medidas):
    antes = carpeta / "control" / "antes" / "control" / "con"
    despues = carpeta / "control" / "despues" / "control" / "con"
    lista = []
    for vista, nombre in CONTROLES:
        a, b = antes / (vista + ".png"), despues / (vista + ".png")
        if a.exists() and b.exists():
            cambio = distintos(a, b)
            medidas.append((vista, cambio))
            lista.append((nombre, a, b, "%.2f %% de píxeles distintos" % cambio))
    if lista:
        pares(
            salida, "Lo plantado 4.1 · controles: lo que no tiene que cambiar",
            "El fondo de la persecución (niebla, apagón, noche y tarde), el destello, los planos finales, la portada y la fuga. El cielo y la niebla se mueven entre corridas.",
            [("Contra la forma del relieve (rama t3/4.1-relieve), con el look Sobrio", lista)], 416,
        )


def main():
    carpeta = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "capturas/4.1/plantas"
    bloques = [("Con el look Retro, el de fábrica", armar(carpeta, "retro", PAISAJE))]
    sobrio = armar(carpeta, "sobrio", SOBRIO)
    if sobrio:
        bloques.append(("Con el look Sobrio", sobrio))
    baja = []
    for hora, vista, nombre in [("tarde", "portillo", "El portillo"), ("tarde", "vega", "La vega"), ("tarde", "playon_oeste", "El playón, hacia el lomo"), ("tarde", "espinillos_en_flor", "Espinillos en flor")]:
        archivo = "%s_%s.png" % (hora, vista)
        if (carpeta / "baja" / "con" / archivo).exists():
            baja.append((nombre + " · Alta | Baja", carpeta / "despues" / "retro" / "con" / archivo, carpeta / "baja" / "con" / archivo, ""))
    pares(
        carpeta / "lamina.jpg", "MADRUGADA 4.1 · lo plantado · antes y después",
        "La misma cámara y la misma hora. Antes: la forma del relieve con lo plantado en volúmenes. Después: la vegetación del pie de la sierra, por especie.",
        bloques,
    )
    if baja:
        # En la tira de Baja las dos columnas son la misma vegetación con dos calidades.
        pares(
            carpeta / "lamina_baja.jpg", "Lo plantado 4.1 · calidad Alta y calidad Baja",
            "A la izquierda, Alta; a la derecha, Baja (menos cartas, menos alcance, sin sombras). Los rótulos de las columnas son los de la lámina de antes y después.",
            [("Con el look Retro", baja)],
        )
    pares(
        carpeta / "lamina_especies.jpg", "MADRUGADA 4.1 · lo plantado · cada especie de cerca",
        "Espinillo, tala, molle, algarrobo, chañar, sauce criollo, álamo, paraíso, eucalipto; pajonal, cortadera, cardo, junco, chilca y yuyos en flor.",
        [("Con el look Retro", armar(carpeta, "retro", ESPECIES))],
    )
    medidas = []
    lamina_control(carpeta, carpeta / "lamina_control.jpg", medidas)
    for vista, cambio in medidas:
        print("  control %-32s %.2f %%" % (vista, cambio))


if __name__ == "__main__":
    main()
