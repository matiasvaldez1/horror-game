#!/usr/bin/env python3
"""Las láminas del relieve (docs/diseno/RELIEVE-4.1.md), con Pillow.

Con la forma definitiva (capturas/4.1/relieve/forma, la carpeta que deja capturas_relieve.gd con
--salida ../capturas/4.1/relieve/forma) arma además:
    lamina_forma.jpg          la vidriera de la caja ampliada, con lo que se midió de cielo; cada vista antes
                              (4.0.3), en la maqueta vieja y con la forma nueva; y las vistas con el look Retro
    lamina_forma_control.jpg  lo que no tiene que cambiar, antes y con la forma, con el porcentaje de píxeles
    plano_forma.jpg           el plano con rótulos
En forma/ van: sin/ (la 4.0.3, con el telón viejo), con/ (look Sobrio, con las máscaras cielo_*.png y las
plantas), retro/ (look Retro) y control/sin, control/con.

Lo de la maqueta en gris:

Lee lo que dejó juego/medicion/capturas_relieve.gd en una carpeta (por defecto capturas/4.1/relieve):
    sin/ y con/                  las vistas con el mundo de hoy y con la maqueta
    control/sin/ y control/con/  lo que no tiene que cambiar
    con_niebla/, con_cerros/     las variantes para decidir (si están)
    con/planta.png y planta.json la vista cenital y sus medidas (y planta_oeste: el campo del oeste de cerca)

y arma:
    lamina.jpg            antes y después de cada vista, por hora
    lamina_control.jpg    antes y después de cada control
    lamina_variantes.jpg  la maqueta, con la niebla más liviana y con los cerros más altos (si están)
    plano.jpg             la vista de plano con rótulos: el mapa entero y, debajo, el campo del oeste de cerca

    python3 herramientas/relieve_lamina.py [carpeta]
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFont

RAIZ = Path(__file__).resolve().parents[1]
HORAS = ["tarde", "atardecer", "noche"]
# Cómo se llama cada vista en la lámina, en el orden en que se muestran.
VISTAS = {
    "caja": "Desde la caja",
    "playon_enfrente": "El playón, mirando enfrente (el auto gris)",
    "playon_cerro": "El playón, hacia el cerro del Puesto",
    "playon_oeste": "El playón, mirando al oeste",
    "surtidores_lomo": "Los surtidores, hacia el lomo",
    "playon_morro": "El borde del playón, hacia el lomo y el abra",
    "playon_noroeste": "El playón, hacia lo de Irma y el arroyo de enfrente",
    "portillo": "El portillo",
    "subida": "La subida",
    "silleta": "La silleta, hacia el cabezo",
    "mirador": "El mirador, hacia la estación",
    "mirador_auto": "El mirador, hacia el auto gris",
    "mirador_oeste": "El mirador, hacia la vega y el abra",
    "mirador_norte": "El mirador, hacia lo de Irma y la quebrada",
    "bajada": "La bajada a la vega",
    "vega": "La vega, hacia la olla y la peña",
    "playita": "La playita",
    "bajo": "El bajo, desde la playita",
    "bajo_sur": "El bajo, mirando al sur",
    "ruta_oeste": "Llegando desde Achiras",
    "ruta_abra": "La ruta hacia el abra",
    "ruta_este": "Llegando desde Sampacho",
    "calle_pueblo": "Saliendo del pueblo",
    "arroyo_enfrente": "El arroyo de enfrente, hacia la quebrada",
    "campo_enfrente": "La tranquera, hacia la Aguada",
    "enfrente_este": "Enfrente, hacia el este",
}
CONTROLES = {
    "tajamar": "El tajamar",
    "desde_el_agua": "El paredón, desde el agua",
    "pajonal": "El pajonal",
    "orilla_sur_al_morro": "La orilla sur, hacia el morro",
    "paredon_al_oeste": "El paredón, hacia el oeste",
    "orilla_norte_a_la_boca": "La orilla norte, hacia la boca del arroyo",
    "claro": "El claro",
    "claro_a_estacion": "El claro, hacia la estación",
    "claro_al_oeste": "El claro, hacia el oeste",
    "bifurcacion": "La bifurcación",
    "sendero_al_oeste": "El sendero, hacia el oeste",
    "llegada": "La llegada al tajamar",
    "entrega": "El plano «entrega»",
    "fuga": "La fuga del auto, desde el playón",
    "fondo_del_playon": "El fondo del playón, hacia la ruta",
    "portada_1": "Portada, plano 1",
    "portada_2": "Portada, plano 2",
    "portada_4": "Portada, plano 4",
    "portada_llegada": "Portada, la llegada",
    "entrada_al_oeste": "La entrada del sendero, hacia el oeste",
    "orilla_norte_al_oeste": "La orilla norte, hacia el oeste",
    "sendero_al_noroeste": "El sendero, hacia el noroeste",
}
# Los controles que no llevan hora: el destello del apagón y los planos finales con su cámara.
SUELTOS = {
    "destello_playon_norte": "El destello del apagón, desde el playón al norte",
    "destello_playon_noroeste": "El destello, al noroeste",
    "destello_playon_oeste": "El destello, al oeste",
    "destello_ventanilla": "El destello, desde la ventanilla",
    "final_entrega_3": "El plano final «entrega», a los 3 s",
    "final_entrega_8": "El plano final «entrega», a los 8 s",
    "final_auto_gris_3": "El plano final del auto gris",
}
HORAS_CONTROL = ["tarde", "noche", "niebla", "apagon"]
# El vidrio de la caja en la captura de 1152 x 648, y sus cuatro paños.
VIDRIO = (400, 250, 900, 360)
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


def pares(carpeta, a, b, nombres):
    """Las vistas que están en las dos carpetas: [(hora, id, título)]."""
    lista = []
    for hora in HORAS:
        for vista, titulo in nombres.items():
            archivo = "%s_%s.png" % (hora, vista)
            if (carpeta / a / archivo).exists() and (carpeta / b / archivo).exists():
                lista.append((hora, vista, titulo))
    return lista


def lamina(carpeta, salida, titulo, columnas, lista, bajada=""):
    """Una fila por vista o dos vistas por fila; `columnas` es [(subcarpeta, rótulo, color)]."""
    if not lista:
        return False
    ancho, alto = 480, 270
    por_fila = 2 if len(columnas) == 2 else 1
    margen, cabeza, pie = 18, 26, 10
    bloque = ancho * len(columnas) + margen
    filas = math.ceil(len(lista) / por_fila)
    arriba = 96 if bajada else 70
    hoja = Image.new("RGB", (margen + bloque * por_fila, arriba + filas * (alto + cabeza + pie) + margen), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 16), titulo, font=letra(30), fill=TINTA)
    if bajada:
        d.text((margen, 58), bajada, font=letra(16), fill=ANTES)
    for i, (hora, vista, nombre) in enumerate(lista):
        x0 = margen + (i % por_fila) * bloque
        y0 = arriba + (i // por_fila) * (alto + cabeza + pie)
        d.text((x0, y0 + 3), "%s · %s" % (nombre, hora), font=letra(16), fill=TINTA)
        for k, (sub, rotulo, color) in enumerate(columnas):
            ruta = carpeta / sub / ("%s_%s.png" % (hora, vista))
            x = x0 + k * ancho
            if ruta.exists():
                hoja.paste(Image.open(ruta).convert("RGB").resize((ancho, alto), Image.LANCZOS), (x, y0 + cabeza))
            caja = d.textbbox((0, 0), rotulo, font=letra(13))
            d.rectangle([x, y0 + cabeza, x + caja[2] + 12, y0 + cabeza + 20], fill=(0, 0, 0))
            d.text((x + 6, y0 + cabeza + 3), rotulo, font=letra(13), fill=color)
    hoja.save(salida, quality=90)
    print("  lámina", salida, hoja.size)
    return True


class Plano:
    """La vista cenital con sus medidas: pasa de metros del mundo a píxeles."""

    def __init__(self, imagen, medidas):
        self.medidas = medidas
        base = ImageEnhance.Brightness(imagen.convert("RGB")).enhance(1.5)
        self.img = ImageEnhance.Color(base).enhance(.55).convert("RGBA")
        self.capa = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.capa)
        self.w, self.h = self.img.size

    def px(self, x, z):
        m = self.medidas
        return (
            (x - m["centro"][0]) / m["ancho_m"] * self.w + self.w / 2,
            (z - m["centro"][1]) / m["alto_m"] * self.h + self.h / 2,
        )

    def linea(self, puntos, color, ancho=3, raya=0):
        pts = [self.px(p[0], p[1]) for p in puntos]
        if not raya:
            self.d.line(pts, fill=color, width=ancho, joint="curve")
            return
        for a, b in zip(pts, pts[1:]):
            largo = math.dist(a, b)
            n = max(1, int(largo / raya))
            for k in range(0, n, 2):
                p = [a[i] + (b[i] - a[i]) * k / n for i in (0, 1)]
                q = [a[i] + (b[i] - a[i]) * min(k + 1, n) / n for i in (0, 1)]
                self.d.line([tuple(p), tuple(q)], fill=color, width=ancho)

    def rect(self, r, borde, relleno=None, ancho=3, raya=0):
        x0, y0 = self.px(r[0], r[1])
        x1, y1 = self.px(r[0] + r[2], r[1] + r[3])
        if relleno:
            self.d.rectangle([x0, y0, x1, y1], fill=relleno)
        self.linea([(r[0], r[1]), (r[0] + r[2], r[1]), (r[0] + r[2], r[1] + r[3]), (r[0], r[1] + r[3]), (r[0], r[1])],
                   borde, ancho, raya)

    def punto(self, x, z, color, radio=7):
        cx, cy = self.px(x, z)
        self.d.ellipse([cx - radio, cy - radio, cx + radio, cy + radio], fill=color, outline=(0, 0, 0, 255), width=2)

    def texto(self, x, z, texto, cuerpo=18, color=TINTA, dx=10, dy=-10, ancla="la"):
        cx, cy = self.px(x, z)
        f = letra(cuerpo)
        caja = self.d.textbbox((cx + dx, cy + dy), texto, font=f, anchor=ancla)
        self.d.rectangle([caja[0] - 4, caja[1] - 3, caja[2] + 4, caja[3] + 3], fill=(0, 0, 0, 170))
        self.d.text((cx + dx, cy + dy), texto, font=f, fill=color, anchor=ancla)

    def cerrar(self):
        return Image.alpha_composite(self.img, self.capa).convert("RGB")


def numero(v, decimales=1):
    return ("%.*f" % (decimales, v)).replace(".", ",")


def rotular(p, detalle):
    """Los rótulos sobre una vista cenital. Con `detalle` es el campo del oeste de cerca."""
    medidas = p.medidas
    g = medidas["geometria"]
    k = 1.25 if detalle else 1.0
    rojo = (235, 70, 60, 255)
    blanco = (255, 255, 255, 255)
    ocre = (250, 170, 70, 255)
    azul = (90, 190, 255, 255)
    amarillo = (255, 225, 70, 255)
    celeste = (140, 240, 235, 255)
    verde = (150, 230, 130, 255)
    # Lo que no se toca: el fondo de la persecución (su monte entero y lo que se camina).
    for monte in g["fondo_monte"]:
        p.rect(monte, rojo, (235, 70, 60, 34), 3, raya=12)
    for zona in g["fondo_zonas"]:
        p.rect(zona, rojo, (235, 70, 60, 60), 3)
    p.rect(g["tajamar"], (120, 170, 220, 255), None, 2)
    # Lo llano: todo lo que hoy se pisa o se recorre.
    for llano in g["llano"]:
        p.rect(llano, (255, 255, 255, 120), None, 1, raya=8)
    p.rect(g["playon"], (255, 255, 255, 230), None, 2)
    if "cerrado" in g and not detalle:
        p.rect(g["cerrado"], blanco, None, 3)
        p.texto(g["cerrado"][0] + g["cerrado"][2] / 2, g["cerrado"][1] + g["cerrado"][3], "potrero del cerro · cerrado con pirca", 14, blanco, dx=0, dy=6, ancla="ma")
    if detalle:
        p.texto(-60, 13.5, "EL FONDO DE LA PERSECUCIÓN · no se toca (empieza en z 11,4)", 20, (255, 150, 140), dx=0, dy=0, ancla="ma")
        p.texto(-9, -8, "ESTACIÓN · playón", 20, dx=0, dy=0, ancla="mm")
        p.texto(-50, -23, "RN 8 · llana de punta a punta", 18, dx=0, dy=0, ancla="mm")
        p.texto(-40, -33.5, "campo de enfrente · llano", 16, dx=0, dy=-36, ancla="mm")
    else:
        p.texto(-36, 60, "EL FONDO DE LA PERSECUCIÓN · no se toca", 20, (255, 150, 140), dx=0, dy=40, ancla="ma")
        p.texto(-58, 50, "tajamar", 15, (170, 205, 240), dx=0, dy=0, ancla="mm")
        p.texto(0, -4, "ESTACIÓN · playón", 17, dx=0, dy=-70, ancla="mm")
        p.texto(-2, -56, "CAMPO DE ENFRENTE · llano, como hoy", 17, dx=0, dy=0, ancla="mm")
        p.texto(80, 62, "EL TALA · llano, como hoy", 17, dx=0, dy=0, ancla="mm")
        p.texto(130, -23, "RN 8 → Sampacho", 16, dx=0, dy=-16, ancla="mm")
        p.texto(-128, -23, "RN 8 → Achiras · el abra", 16, dx=0, dy=-16, ancla="mm")
    # Lo plantado: los manchones, por donde sí.
    for manchon in g.get("manchones", []):
        x0, y0 = p.px(manchon[2] - manchon[4], manchon[3] - manchon[5])
        x1, y1 = p.px(manchon[2] + manchon[4], manchon[3] + manchon[5])
        p.d.ellipse([x0, y0, x1, y1], outline=verde, width=2)
    # Los cerros: la cresta y la cumbre con su altura.
    nombres = {
        "cerro_puesto": "CERRO DEL PUESTO", "aguada": "LA AGUADA", "morro": "MORRO DEL OESTE",
        "loma_cerca": "LOMADA CERCANA", "loma_medio": "LOMA DEL MEDIO", "loma_este": "LOMA DEL ESTE",
    }
    for nombre, cresta in g["lomos"].items():
        if nombre in ("collado", "peña"):
            continue
        p.linea(cresta, ocre, 3, raya=10)
        cumbre = g["cumbres"][nombre]
        if nombre not in nombres or (detalle and nombre != "morro"):
            continue
        cx, cy = p.px(cumbre[0], cumbre[1])
        p.d.polygon([(cx, cy - 11), (cx - 10, cy + 8), (cx + 10, cy + 8)], fill=ocre, outline=(0, 0, 0, 255))
        rotulo = "%s · %s m" % (nombres[nombre], numero(cumbre[2]))
        if nombre == "morro" and detalle:
            p.texto(-111.5, 9.5, rotulo, 18, ocre, 0, 0)
        elif nombre in ("morro", "aguada"):
            p.texto(cumbre[0], cumbre[1], rotulo, 17, ocre, -16, -14, "ra")
        else:
            p.texto(cumbre[0], cumbre[1], rotulo, 17, ocre, 14, -26)
    if not detalle:
        p.texto(-70, -100, "la quebrada", 15, ocre, dx=18, dy=-4)
        p.texto(-4, -92, "el portezuelo", 15, ocre, dx=0, dy=-8, ancla="mm")
    # El arroyo y la alcantarilla.
    cauce = g["cauce"]
    p.linea([c for c in cauce if c[1] <= g["alcantarilla"][0] + .01], azul, 5)
    p.linea([c for c in cauce if c[1] >= g["alcantarilla"][1] - .01], azul, 5)
    p.linea([c for c in cauce if g["alcantarilla"][0] - .01 <= c[1] <= g["alcantarilla"][1] + .01], azul, 3, raya=6)
    p.texto(-84, -23, "alcantarilla", 15 * k, azul, dx=-12, dy=8 if detalle else 22, ancla="ra")
    if detalle:
        p.texto(-84, -31, "EL ARROYO · viene de la quebrada", 16, azul, dx=14, dy=-10)
    else:
        p.texto(-76, -62, "EL ARROYO", 18, azul, dx=-22, dy=-8, ancla="ra")
        p.texto(-80, 30, "entra al tajamar entre los troncos,\nsin sacar un árbol", 14, azul, dx=-12, dy=-14, ancla="ra")
    # Los límites del campo del oeste.
    for tramo in g["cierre_sur"]:
        color = blanco if tramo[4] != "barranca" else (255, 200, 170, 255)
        p.linea([(tramo[0], tramo[1]), (tramo[2], tramo[3])], color, 3 if not detalle else 5)
    p.linea(g["cierre_oeste"], blanco, 3 if not detalle else 5)
    if detalle:
        p.texto(-46, 6.4, "el filo de la barranca (sin parapeto)", 15, (255, 200, 170), dx=0, dy=10, ancla="ma")
        p.texto(-65, 6.8, "pirca en media luna", 15, blanco, dx=0, dy=10, ancla="ma")
        p.texto(-24, 7.0, "alambrado", 15, blanco, dx=0, dy=8, ancla="ma")
        p.texto(-83, 10.8, "alambrado", 15, blanco, dx=0, dy=-26, ancla="ma")
        p.texto(-93.3, -1, "la peña", 15, blanco, dx=-12, dy=0, ancla="ra")
        p.texto(-56, -16.6, "alambrado de la banquina (ya está)", 15, blanco, dx=0, dy=-24, ancla="ma")
        p.texto(-18, -9, "alambrado del playón (ya está)", 15, blanco, dx=-10, dy=0, ancla="rm")
    # Los paseos.
    vuelta = 0.0
    for nombre in ("subida", "bajada", "orilla", "playita", "rincon", "vuelta"):
        if nombre not in g["paseos"]:
            continue
        p.linea(g["paseos"][nombre], amarillo, 4 if not detalle else 6)
        vuelta += g["largos"][nombre]
    p.linea(g["paseos"]["enfrente"], amarillo, 3, raya=9)
    rotulo = "EL PASEO DEL LOMO · %.0f m con sus ramales · %.0f s caminando" % (vuelta, vuelta / 2.04)
    if detalle:
        p.texto(-52, -11, rotulo, 20, amarillo, dx=0, dy=-44, ancla="ma")
        p.texto(-44, -.4, "subida · %.0f m" % g["largos"]["subida"], 15, amarillo, dx=0, dy=-28, ancla="ma")
        p.texto(-74, -2.2, "bajada · %.0f m" % g["largos"]["bajada"], 15, amarillo, dx=0, dy=-30, ancla="ma")
        p.texto(-50, -9.2, "vuelta · %.0f m" % g["largos"]["vuelta"], 15, amarillo, dx=0, dy=8, ancla="ma")
        for sitio in g.get("sitios", []):
            if sitio[0] in ("mirador", "alcantarilla", "vado_enfrente", "playa_enfrente"):
                continue
            p.punto(sitio[1], sitio[2], amarillo, 6)
            p.texto(sitio[1], sitio[2], "%s · %s m" % (sitio[0], numero(sitio[3])), 14, amarillo, dx=10, dy=4)
    else:
        p.texto(-52, -14, "EL PASEO DEL LOMO · %.0f m" % vuelta, 16, amarillo, dx=0, dy=-34, ancla="ma")
        p.texto(-52, -33.5, "el arroyo de enfrente · %.0f m · llano" % g["largos"]["enfrente"], 15, amarillo, dx=0, dy=-28, ancla="ma")
    p.punto(g["portillo"][0], g["portillo"][1], amarillo, 7 * k)
    p.texto(g["portillo"][0], g["portillo"][1], "portillo", 15 * k, amarillo, dx=-10 if not detalle else 14, dy=10 if not detalle else 12, ancla="ra" if not detalle else "la")
    p.punto(g["mirador"][0], g["mirador"][1], amarillo, 9 * k)
    p.texto(g["mirador"][0], g["mirador"][1], "MIRADOR · %s m" % numero(g["mirador"][2]), 17 * k, amarillo, dx=0, dy=-36 * k, ancla="ma")
    # El auto gris, las visuales que no se negocian y el borde de la cuña de la fuga.
    for desde in ((-.16, 3.72), (-9, 2.5), tuple(g["mirador"][:2])):
        p.linea([desde, g["auto"]], celeste, 2, raya=7)
    if "fuga" in g:
        p.linea(g["fuga"], celeste, 2, raya=4)
        p.texto(-60, -9.5, "la cuña de la fuga: de acá a la ruta, nada", 14 * k, celeste, dx=0, dy=-22, ancla="ma")
    p.punto(g["auto"][0], g["auto"][1], celeste, 8)
    p.texto(g["auto"][0], g["auto"][1], "auto gris", 15 * k, celeste, dx=12, dy=-24)
    # Norte y escala.
    x0, y0 = p.w - 150, 60
    p.d.polygon([(x0, y0 - 34), (x0 - 14, y0 + 16), (x0, y0 + 6), (x0 + 14, y0 + 16)], fill=blanco, outline=(0, 0, 0, 255))
    p.d.text((x0, y0 + 24), "N", font=letra(22), fill=blanco, anchor="ma")
    metros = 10 if detalle else 50
    derecha = medidas["centro"][0] + medidas["ancho_m"] / 2 - 12
    abajo = medidas["centro"][1] + medidas["alto_m"] / 2 - 6
    ex0, ey = p.px(derecha - metros, abajo)
    ex1, _ = p.px(derecha, abajo)
    p.d.rectangle([ex0, ey - 4, ex1, ey + 4], fill=blanco, outline=(0, 0, 0, 255))
    p.d.text(((ex0 + ex1) / 2, ey - 28), "%d m" % metros, font=letra(16), fill=blanco, anchor="ma")


def plano(carpeta, salida):
    hojas = []
    for nombre, detalle in (("planta", False), ("planta_oeste", True)):
        ruta = carpeta / "con" / (nombre + ".png")
        datos = carpeta / "con" / (nombre + ".json")
        if not ruta.exists() or not datos.exists():
            continue
        medidas = json.loads(datos.read_text(encoding="utf-8"))
        p = Plano(Image.open(ruta), medidas)
        rotular(p, detalle)
        if not detalle:
            cuenta = medidas.get("cuenta", {})
            plantas = cuenta.get("plantados", {})
            leyenda = [
                "RELIEVE 4.1 · LA FORMA · plano",
                "ocre: las crestas (ningún cerro tiene cuerpo; el campo del oeste se camina) · verde: los manchones de monte",
                "amarillo: los paseos · azul: el arroyo · blanco: los límites · celeste: las visuales al auto gris y la fuga",
                "rojo: el fondo de la persecución, sin cambios · línea de puntos: lo que sigue exactamente llano",
                "plantado en volúmenes: %s" % " · ".join("%d %s" % (plantas[k], k) for k in plantas),
                "terreno: %d triángulos · pirca %.0f m · alambrado nuevo %.0f m · agua a la vista %.0f m"
                % (cuenta.get("triangulos", 0), cuenta["metros"]["pirca"], cuenta["metros"]["alambrado"], cuenta["metros"]["agua"]),
            ]
        else:
            leyenda = ["EL CAMPO DEL OESTE, DE CERCA · lo único nuevo que se pisa", "el lomo (llegada, hombro, silleta y cabezo), la vega con el arroyo, sus sitios con la cota y sus límites"]
        alto = 34 + 24 * (len(leyenda) - 1) + 14
        p.d.rectangle([20, 20, 1010, 20 + alto], fill=(0, 0, 0, 190))
        p.d.text((34, 28), leyenda[0], font=letra(24), fill=TINTA)
        for i, renglon in enumerate(leyenda[1:]):
            p.d.text((34, 62 + i * 24), renglon, font=letra(15), fill=TINTA)
        hojas.append(p.cerrar())
    if not hojas:
        return False
    final = Image.new("RGB", (hojas[0].width, sum(h.height for h in hojas) + 8 * (len(hojas) - 1)), FONDO)
    y = 0
    for hoja in hojas:
        final.paste(hoja, (0, y))
        y += hoja.height + 8
    final.save(salida, quality=92)
    print("  plano", salida, final.size)
    return True


def cielo(mascara, normal):
    """Píxeles de cielo (magenta) y de sierra pintada (verde) de una máscara, contra la captura normal."""
    m = Image.open(mascara).convert("RGB")
    n = Image.open(normal).convert("RGB")
    cuenta = [0, 0]
    for (r, g, b), (r0, g0, b0) in zip(m.getdata(), n.getdata()):
        if abs(r - r0) + abs(g - g0) + abs(b - b0) < 50:
            continue
        if r - g > 40 and b - g > 40:
            cuenta[0] += 1
        elif g - r > 40 and g - b > 40:
            cuenta[1] += 1
    return cuenta


def distintos(a, b):
    """Porcentaje de píxeles que cambian entre dos capturas."""
    d = ImageChops.difference(Image.open(a).convert("RGB"), Image.open(b).convert("RGB")).convert("L")
    return sum(1 for v in d.getdata() if v > 24) * 100.0 / (d.size[0] * d.size[1])


def lamina_forma(carpeta, salida):
    """La vidriera ampliada, las vistas en tres columnas y la tira con el look Retro."""
    forma = carpeta / "forma"
    columnas = [(forma / "sin", "ANTES (4.0.3)", ANTES), (carpeta / "con", "MAQUETA", (190, 190, 200)), (forma / "con", "FORMA", DESPUES)]
    lista = []
    for hora in HORAS:
        for vista, titulo in VISTAS.items():
            if (forma / "con" / ("%s_%s.png" % (hora, vista))).exists():
                lista.append((hora, vista, titulo))
    ancho, alto = 448, 252
    margen, cabeza, pie = 18, 26, 10
    # La vidriera: el recorte del vidrio de las tres columnas, a las tres horas, al doble.
    vw, vh = (VIDRIO[2] - VIDRIO[0]) * 2, (VIDRIO[3] - VIDRIO[1]) * 2
    escala = (ancho * 3) / float(vw)
    vw, vh = int(vw * escala), int(vh * escala)
    filas_v = [h for h in HORAS if (forma / "con" / ("%s_caja.png" % h)).exists()]
    retro = sorted((forma / "retro").glob("*.png")) if (forma / "retro").exists() else []
    por_fila_retro = 3
    alto_vidriera = 70 + len(filas_v) * 3 * (vh + 24) + 20
    alto_vistas = len(lista) * (alto + cabeza + pie)
    alto_retro = (60 + math.ceil(len(retro) / por_fila_retro) * (alto + cabeza + pie)) if retro else 0
    hoja = Image.new("RGB", (margen * 2 + ancho * 3, 110 + alto_vidriera + alto_vistas + alto_retro + margen), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 16), "MADRUGADA 4.1 · el relieve · la forma", font=letra(30), fill=TINTA)
    d.text(
        (margen, 58),
        "Antes (4.0.3), la maqueta en gris que se vio y la forma nueva. Lo plantado sigue en volúmenes; la forma del terreno es la definitiva.",
        font=letra(15), fill=ANTES,
    )
    y = 96
    d.text((margen, y), "La vidriera de la caja, ampliada: lo que se mira los cinco días", font=letra(20), fill=TINTA)
    y += 34
    for hora in filas_v:
        for origen, rotulo, color in columnas:
            ruta = origen / ("%s_caja.png" % hora)
            if not ruta.exists():
                continue
            recorte = Image.open(ruta).convert("RGB").crop(VIDRIO).resize((vw, vh), Image.LANCZOS)
            hoja.paste(recorte, (margen, y + 22))
            texto = "%s · %s" % (rotulo, hora)
            mascara = origen / ("cielo_%s_caja.png" % hora)
            if mascara.exists():
                c = cielo(mascara, ruta)
                texto += "  ·  cielo en el vidrio: %d px  ·  sierra pintada: %d px" % (c[0], c[1])
            d.text((margen, y + 2), texto, font=letra(15), fill=color)
            y += vh + 24
    y += 20
    for hora, vista, nombre in lista:
        d.text((margen, y + 3), "%s · %s" % (nombre, hora), font=letra(16), fill=TINTA)
        for k, (origen, rotulo, color) in enumerate(columnas):
            ruta = origen / ("%s_%s.png" % (hora, vista))
            x = margen + k * ancho
            if ruta.exists():
                hoja.paste(Image.open(ruta).convert("RGB").resize((ancho, alto), Image.LANCZOS), (x, y + cabeza))
            else:
                d.rectangle([x, y + cabeza, x + ancho - 2, y + cabeza + alto - 1], fill=(34, 35, 38))
                d.text((x + ancho / 2, y + cabeza + alto / 2), "sin captura", font=letra(13), fill=ANTES, anchor="mm")
            caja = d.textbbox((0, 0), rotulo, font=letra(13))
            d.rectangle([x, y + cabeza, x + caja[2] + 12, y + cabeza + 20], fill=(0, 0, 0))
            d.text((x + 6, y + cabeza + 3), rotulo, font=letra(13), fill=color)
        y += alto + cabeza + pie
    if retro:
        d.text((margen, y + 14), "La forma con el look de fábrica (Retro, la cámara de cinta)", font=letra(20), fill=TINTA)
        y += 60
        for i, ruta in enumerate(retro):
            x = margen + (i % por_fila_retro) * ancho
            yy = y + (i // por_fila_retro) * (alto + cabeza + pie)
            hora, _, vista = ruta.stem.partition("_")
            d.text((x, yy + 3), "%s · %s" % (VISTAS.get(vista, vista), hora), font=letra(14), fill=TINTA)
            hoja.paste(Image.open(ruta).convert("RGB").resize((ancho, alto), Image.LANCZOS), (x, yy + cabeza))
    hoja.save(salida, quality=88)
    print("  lámina", salida, hoja.size)


def lamina_forma_control(carpeta, salida):
    """Lo que no tiene que cambiar: antes y con la forma, con el porcentaje de píxeles distintos."""
    control = carpeta / "forma" / "control"
    lista = []
    for hora in HORAS_CONTROL:
        for vista, titulo in CONTROLES.items():
            archivo = "%s_%s.png" % (hora, vista)
            if (control / "sin" / archivo).exists() and (control / "con" / archivo).exists():
                lista.append((archivo, "%s · %s" % (titulo, hora)))
    for vista, titulo in SUELTOS.items():
        if (control / "sin" / (vista + ".png")).exists() and (control / "con" / (vista + ".png")).exists():
            lista.append((vista + ".png", titulo))
    if not lista:
        return
    ancho, alto = 416, 234
    margen, cabeza, pie = 18, 26, 10
    bloque = ancho * 2 + margen
    filas = math.ceil(len(lista) / 2)
    hoja = Image.new("RGB", (margen + bloque * 2, 96 + filas * (alto + cabeza + pie) + margen), FONDO)
    d = ImageDraw.Draw(hoja)
    d.text((margen, 16), "Relieve 4.1 · la forma · controles: lo que no tiene que cambiar", font=letra(28), fill=TINTA)
    d.text(
        (margen, 56),
        "El fondo de la persecución (de día, con la niebla del jueves y en el apagón), el destello, los planos finales y la portada. El cielo y la niebla se mueven entre corridas.",
        font=letra(14), fill=ANTES,
    )
    for i, (archivo, titulo) in enumerate(lista):
        x0 = margen + (i % 2) * bloque
        y0 = 96 + (i // 2) * (alto + cabeza + pie)
        cambio = distintos(control / "sin" / archivo, control / "con" / archivo)
        d.text((x0, y0 + 3), "%s  ·  %.2f %% de píxeles distintos" % (titulo, cambio), font=letra(14), fill=TINTA)
        for k, (sub, rotulo, color) in enumerate([("sin", "ANTES (4.0.3)", ANTES), ("con", "FORMA", DESPUES)]):
            x = x0 + k * ancho
            hoja.paste(Image.open(control / sub / archivo).convert("RGB").resize((ancho, alto), Image.LANCZOS), (x, y0 + cabeza))
            caja = d.textbbox((0, 0), rotulo, font=letra(12))
            d.rectangle([x, y0 + cabeza, x + caja[2] + 12, y0 + cabeza + 18], fill=(0, 0, 0))
            d.text((x + 6, y0 + cabeza + 3), rotulo, font=letra(12), fill=color)
    hoja.save(salida, quality=86)
    print("  lámina", salida, hoja.size)


def main():
    carpeta = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "capturas/4.1/relieve"
    if (carpeta / "forma" / "con").exists():
        lamina_forma(carpeta, carpeta / "lamina_forma.jpg")
        lamina_forma_control(carpeta, carpeta / "lamina_forma_control.jpg")
        plano(carpeta / "forma", carpeta / "plano_forma.jpg")
        return
    lamina(
        carpeta, carpeta / "lamina.jpg", "MADRUGADA 4.1 · el relieve · maqueta en gris",
        [("sin", "ANTES (4.0.3)", ANTES), ("con", "MAQUETA", DESPUES)], pares(carpeta, "sin", "con", VISTAS),
        "Volúmenes sin detalle, para aprobar el horizonte, el lomo y el arroyo. Lo gris es lo nuevo; el mundo de hoy queda con sus colores.",
    )
    lamina(
        carpeta, carpeta / "lamina_control.jpg", "Relieve 4.1 · controles: lo que no tiene que cambiar",
        [("control/sin", "ANTES (4.0.3)", ANTES), ("control/con", "MAQUETA", DESPUES)],
        pares(carpeta, "control/sin", "control/con", CONTROLES),
        "El fondo de la persecución, el plano de la entrega y la fuga del auto. El cielo se mueve entre una corrida y la otra.",
    )
    columnas = [("con", "MAQUETA", DESPUES)]
    if (carpeta / "con_niebla").exists():
        columnas.append(("con_niebla", "NIEBLA DE LA TARDE A LA MITAD", (150, 210, 240)))
    if (carpeta / "con_cerros").exists():
        columnas.append(("con_cerros", "CERROS UNA VEZ Y MEDIA MÁS ALTOS", (240, 150, 120)))
    if len(columnas) > 1:
        comunes = [par for par in pares(carpeta, "con", "con", VISTAS)
                   if any((carpeta / sub / ("%s_%s.png" % par[:2])).exists() for sub, _, _ in columnas[1:])]
        lamina(carpeta, carpeta / "lamina_variantes.jpg", "Relieve 4.1 · variantes para decidir", columnas, comunes)
    plano(carpeta, carpeta / "plano.jpg")


if __name__ == "__main__":
    main()
