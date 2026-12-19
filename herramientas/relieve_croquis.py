#!/usr/bin/env python3
"""Boceto numérico del plano de docs/diseno/RELIEVE-4.1.md.

Imprime el croquis en texto y las cuentas que cita el documento: largos y pendientes de los paseos,
despeje de las visuales que no se negocian, ángulos desde la caja y desde el playón, distancias al
plano lejano de la cámara y cuánto asoma cada cerro desde el tajamar.

Es un boceto: sirve para elegir los números de partida antes de armar la maqueta. Cuando exista
juego/relieve.gd, la fuente de verdad es `Relieve.altura(x, z)` y las mismas cuentas pasan a
juego/pruebas/prueba_relieve.gd.

    python3 herramientas/relieve_croquis.py            # croquis y cuentas
    python3 herramientas/relieve_croquis.py --croquis  # sólo el croquis

Convención del juego: X crece al este, Z crece al sur (el norte es -Z), alturas en metros.
"""
import math
import sys

# Lo llano (x, z, ancho, largo): ahí la altura es exactamente 0. Todo lo que hoy se pisa o se recorre.
LLANO = [
    (-320, -34, 700, 22),  # el corredor de la ruta, de punta a punta
    (-96, -76, 268, 42),  # el campo de enfrente, hasta el alambrado del perímetro
    (-19.5, -12, 340, 400),  # la estación, el campo del sudeste, el pueblo y la laguna
    (-102, 11.4, 84, 300),  # el fondo: todo el monte de la persecución y lo que sigue al sur
]
# Pendiente máxima con la que el relieve se despega de lo llano (0,75 son 37°) y metros de arranque suave.
TALUD = 0.75
ARRANQUE = 3.0
# Lomos: la cresta como polilínea de (x, z, alto, medio ancho).
LOMOS = {
    "puesto": [
        (-52, -98, 5, 24),
        (-30, -104, 7.5, 28),
        (0, -107, 9, 30),
        (30, -106, 10, 30),
        (62, -100, 8, 25),
        (100, -96, 6, 20),
        (140, -94, 4.5, 18),
        (172, -94, 3.5, 18),
    ],
    "aguada": [
        (-114, -44, 3, 14),
        (-118, -54, 8, 20),
        (-120, -64, 11.5, 23),
        (-117, -82, 11, 23),
        (-106, -100, 9.5, 22),
        (-92, -116, 8, 20),
        (-84, -128, 7, 20),
    ],
    "oeste": [
        (-110, -5, 3, 14),
        (-113, 0, 7.5, 20),
        (-115, 6, 11, 22),
        (-117, 14, 8.5, 19),
        (-119, 24, 6.5, 16),
        (-120, 36, 5.5, 15),
        (-120, 48, 5, 15),
        (-120, 62, 4.5, 15),
        (-120, 86, 3.5, 15),
    ],
    # El collado de la quebrada: une la Aguada con el Puesto y hace subir el cauce.
    "collado": [(-78, -82, 0, 12), (-72, -96, 1.8, 18), (-66, -110, 3.2, 22), (-62, -124, 4.2, 22)],
    "lomo": [
        (-22, 0, 0, 9),
        (-30, 0.2, 1.1, 10),
        (-40, 0.4, 2.6, 11),
        (-50, 0.6, 3.9, 11.5),
        (-60, 0.6, 5.2, 11.5),
        (-63, 0.6, 5.5, 11.5),
        (-67, 0.6, 5.5, 11.5),
        (-71.5, 0.7, 4.0, 10.5),
        (-76, 0.8, 2.5, 9.5),
        (-80.5, 0.9, 1.0, 8),
        (-83, 1.0, 0.2, 6),
    ],
}
# El arroyo, de la quebrada al tajamar.
CAUCE = [
    (-62, -124),
    (-66, -110),
    (-72, -96),
    (-77, -84),
    (-79, -75),
    (-80, -68),
    (-82, -58),
    (-86, -48),
    (-83, -38),
    (-84, -29.4),
    (-84, -17),
    (-86, -11),
    (-88.5, -4),
    (-89.5, 3),
    (-88.5, 8),
    (-86, 11.4),
    (-84, 20),
    (-80, 30),
    (-77, 38),
    (-74.5, 45),
    (-73, 48),
]
# Los paseos: (x, z, alto). La huella manda: el terreno se talla a su perfil.
PORTILLO = (-18.1, -0.5, 0.0)
MIRADOR = (-65.0, 0.6, 5.5)
SUBIDA = [
    PORTILLO,
    (-24, 0.2, 0.25),
    (-30, 0.2, 1.0),
    (-40, 0.4, 2.5),
    (-50, 0.6, 3.9),
    (-60, 0.6, 5.1),
    (-63, 0.6, 5.5),
    MIRADOR,
    (-67, 0.6, 5.5),
]
BAJADA = [(-67, 0.6, 5.5), (-71.5, 0.7, 4.1), (-76, 0.8, 2.7), (-80.5, 0.9, 1.3), (-84.5, 1.6, 0.0)]
ORILLA = [(-86, 7.5, 0), (-84.5, 1.6, 0), (-84, -4, 0), (-82.5, -10, 0), (-81, -13.8, 0)]
VUELTA = [(-81, -13.8, 0), (-60, -14, 0), (-40, -14, 0), (-28, -12.6, 0), (-24, -6, 0.1), (-24, 0.2, 0.25), PORTILLO]
ENFRENTE = [
    (-22, -33, 0),
    (-30, -35, 0),
    (-50, -33.5, 0),
    (-66, -33.5, 0),
    (-78, -36, 0),
    (-80, -45, 0),
    (-83.5, -52, 0),
    (-88, -52, 0),
    (-88, -66, 0),
    (-84, -73, 0),
]
HUELLAS = [SUBIDA, BAJADA]
# Fondo.ZONAS, la caja, el auto gris y el centro del shop (para las cuentas).
ZONAS = [(-4, 10.1, 14, 12), (-36, 18, 38, 30), (-70, 36, 40, 26)]
CAJA = (-0.16, 1.6, 3.72)
AUTO = (-9.0, 0.7, -26.78)
PLAYON = (-18, -18.1, 36, 28.2)


def campana(u):
    u = abs(u)
    return (1 - u * u) ** 2 if u < 1 else 0.0


def escalon(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def minimo_suave(a, b, k=1.0):
    h = max(k - abs(a - b), 0.0) / k
    return min(a, b) - h * h * k / 4


def a_rect(r, x, z):
    dx = max(r[0] - x, 0, x - (r[0] + r[2]))
    dz = max(r[1] - z, 0, z - (r[1] + r[3]))
    return math.hypot(dx, dz)


def a_lo_llano(x, z):
    return min(a_rect(r, x, z) for r in LLANO)


def a_tramo(x, z, a, b):
    """Distancia al tramo a-b y por dónde cae (0 en a, 1 en b)."""
    vx, vz = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((x - a[0]) * vx + (z - a[1]) * vz) / (vx * vx + vz * vz)))
    return math.hypot(x - a[0] - vx * t, z - a[1] - vz * t), t


def a_linea(x, z, puntos):
    return min(a_tramo(x, z, puntos[i], puntos[i + 1])[0] for i in range(len(puntos) - 1))


def forma(x, z):
    h = 0.0
    for cresta in LOMOS.values():
        for i in range(len(cresta) - 1):
            a, b = cresta[i], cresta[i + 1]
            d, t = a_tramo(x, z, a, b)
            h = max(h, (a[2] + (b[2] - a[2]) * t) * campana(d / (a[3] + (b[3] - a[3]) * t)))
    return h


def altura(x, z):
    llano = a_lo_llano(x, z)
    if llano <= 0:
        return 0.0
    h = max(0.0, minimo_suave(forma(x, z), TALUD * llano * llano / (llano + ARRANQUE)))
    # El arroyo no se cava: el relieve se aparta de él. En la quebrada sube con el collado, en una muesca.
    cauce = a_linea(x, z, CAUCE)
    h *= 0.75 + 0.25 * escalon(1.5, 6.0, cauce) if z < -76 else escalon(2.0, 6.5, cauce)
    # La huella manda: a menos de 1,5 m vale su perfil; se funde con el terreno hasta los 4,5 m.
    cerca = 4.5
    perfil = h
    for huella in HUELLAS:
        for i in range(len(huella) - 1):
            d, t = a_tramo(x, z, huella[i], huella[i + 1])
            if d < cerca:
                cerca = d
                perfil = huella[i][2] + (huella[i + 1][2] - huella[i][2]) * t
    return h + (perfil - h) * (1 - escalon(1.5, 4.5, cerca))


def pendiente(x, z, e=0.5):
    gx = (altura(x + e, z) - altura(x - e, z)) / (2 * e)
    gz = (altura(x, z + e) - altura(x, z - e)) / (2 * e)
    return math.degrees(math.atan(math.hypot(gx, gz)))


def croquis():
    print("       x: -132 … 174, un carácter cada 3 m · un renglón cada 4 m · dígito = altura / 1,5 m")
    for z in range(-128, 92, 4):
        fila = ""
        for x in range(-132, 176, 3):
            h = altura(x, z)
            c = " " if h <= 0 else "." if h < 1 else str(min(9, int(h / 1.5)))
            if a_linea(x, z, CAUCE) < 1.6:
                c = "~"
            if a_rect(PLAYON, x, z) == 0:
                c = "#"
            if -27.4 <= z <= -18.6:
                c = "="
            if any(a_linea(x, z, p) < 1.5 for p in (SUBIDA, BAJADA, ORILLA, VUELTA, ENFRENTE)):
                c = ":"
            fila += c
        print("%5d  %s" % (z, fila))


def paseo(nombre, puntos, paso=0.5):
    largo = 0.0
    peor = 0.0
    antes = None
    for i in range(len(puntos) - 1):
        a, b = puntos[i], puntos[i + 1]
        n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / paso))
        for k in range(n + 1):
            x = a[0] + (b[0] - a[0]) * k / n
            z = a[1] + (b[1] - a[1]) * k / n
            h = altura(x, z)
            if antes:
                plano = math.hypot(x - antes[0], z - antes[1])
                if plano > 1e-6:
                    largo += math.hypot(plano, h - antes[2])
                    peor = max(peor, math.degrees(math.atan(abs(h - antes[2]) / plano)))
            antes = (x, z, h)
    print(
        "  %-10s %4.0f m · %3.0f s caminando · %3.0f s corriendo · pendiente máxima %4.1f°"
        % (nombre, largo, largo / 2.04, largo / 3.65, peor)
    )
    return largo


def visual(nombre, a, b, n=400):
    peor = 1e9
    for k in range(1, n):
        t = k / n
        x, y, z = (a[i] + (b[i] - a[i]) * t for i in range(3))
        peor = min(peor, y - altura(x, z))
    print("  %-38s %4.0f m · despeje mínimo sobre el terreno %5.2f m" % (nombre, math.dist(a, b), peor))


def cuentas():
    print("\nPaseos")
    total = sum(paseo(n, p) for n, p in [("subida", SUBIDA), ("bajada", BAJADA), ("orilla", ORILLA), ("vuelta", VUELTA)])
    print("  la vuelta entera: %.0f m, %.0f s caminando" % (total, total / 2.04))
    paseo("enfrente", ENFRENTE)

    ojo = (MIRADOR[0], altura(MIRADOR[0], MIRADOR[1]) + 1.6, MIRADOR[1])
    print("\nVisuales (ojo a 1,6 m; negativo = el terreno la corta)")
    print("  el mirador queda a %.1f m del centro del shop (0, -4)" % math.hypot(ojo[0], ojo[2] + 4))
    visual("caja → auto gris", CAJA, AUTO)
    visual("playón (-9, 2.5) → auto gris", (-9, 1.6, 2.5), AUTO)
    visual("fuga: (-9, -2) → luces en x -114", (-9, 1.6, -2), (-114, 0.7, -24.8))
    visual("fuga: (-16, -1.8) → x -159", (-16, 1.6, -1.8), (-159, 0.7, -24.8))
    visual("fondo del playón (-17, 9) → x -114", (-17, 1.6, 9), (-114, 0.7, -24.8))
    visual("plano «entrega» → puerta de Irma", (-8.5, 1.2, -7.5), (-55.2, 1.0, -35.2))
    visual("galería de Irma → playón", (-56, 1.6, -36), (-14.5, 1.0, -15.4))
    visual("mirador → auto gris", ojo, AUTO)
    visual("mirador → vidriera del shop", ojo, (0, 2.0, -4))
    visual("mirador → surtidores", ojo, (0, 1.0, -10))
    visual("mirador → ruta al oeste (x -114)", ojo, (-114, 0.7, -24.8))
    visual("mirador → ruta al este (x 60)", ojo, (60, 0.5, -23))
    visual("mirador → alcantarilla", ojo, (-84, 0.4, -17.2))
    visual("mirador → casa de Irma", ojo, (-54, 1.5, -40))

    print("\nCuánto sube la cresta del norte vista desde la caja (el dintel corta cerca de 5,2°)")
    for x in range(-30, 80, 20):
        mejor = max(
            math.degrees(math.atan((altura(x, z) - 1.6) / math.hypot(x - CAJA[0], z - CAJA[2]))) for z in range(-130, -76)
        )
        print("  hacia x %4d: %.1f°" % (x, mejor))

    print("\nPunto más alto de cada lomo: altura, y distancia al centro del playón y a su esquina más lejana")
    esquinas = [(-24, -24.1), (24, -24.1), (-24, 16.1), (24, 16.1)]
    for nombre, cresta in LOMOS.items():
        x, z = max(cresta, key=lambda p: p[2])[:2]
        print(
            "  %-7s (%4d, %4d) %4.1f m · %3.0f m · %3.0f m"
            % (nombre, x, z, altura(x, z), math.hypot(x, z + 4), max(math.hypot(x - e[0], z - e[1]) for e in esquinas))
        )

    print("\nPendiente máxima por cara")
    for nombre, (x0, x1, z0, z1) in {
        "lomo, cara norte": (-70, -25, -11, 0),
        "lomo, barranca sur": (-70, -25, 2, 11),
        "cerro del oeste, cara este": (-112, -90, -11, 11),
        "la aguada, cara este": (-118, -96, -76, -36),
        "falda del puesto": (-50, 170, -105, -76),
        "quebrada": (-95, -50, -125, -77),
    }.items():
        print("  %-28s %4.1f°" % (nombre, max(pendiente(x, z) for x in range(x0, x1) for z in range(z0, z1))))

    print("\nDesde el tajamar: ángulo del cerro del oeste sobre el horizonte (el monte de la orilla tapa 4° a 8°)")
    for o in [(-60, 60.5), (-50, 59), (-45.4, 43), (-68, 37)]:
        mejor = max(
            math.degrees(math.atan((altura(x, z) - 1.6) / math.hypot(x - o[0], z - o[1])))
            for x in range(-130, -95)
            for z in range(-12, 40)
        )
        print("  desde (%5.1f, %4.1f): %.1f°" % (o[0], o[1], mejor))

    peor = 0.0
    for x in range(-135, -19):
        for z in range(-12, 92):
            h = altura(x, z)
            if h > 0:
                peor = max(peor, h / min(a_rect(r, x, z) for r in ZONAS))
    print("  peor altura / distancia a una zona del fondo: %.2f" % peor)

    malos = 0
    for x in range(-320, 380, 2):
        for z in range(-140, 300, 2):
            if a_lo_llano(x, z) == 0 and altura(x, z) != 0:
                malos += 1
    print("\nPuntos de lo llano con altura distinta de cero: %d" % malos)
    return malos


if __name__ == "__main__":
    croquis()
    if "--croquis" not in sys.argv:
        sys.exit(1 if cuentas() else 0)
