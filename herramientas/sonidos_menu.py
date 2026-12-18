"""Sonidos de la portada y de los menús de la 3.0, sintetizados. Desde la raíz: python3 herramientas/sonidos_menu.py

portada_entrada: el tubo del techo que prende con su zumbido, un bajo que crece y tres cuerdas de guitarra
criolla, pulsadas lejos y despacio, que quedan sonando sobre la lluvia de la portada.
menu_mover: un toque de tecla de madera, corto y apagado, al pasar de una opción a otra.
menu_elegir: la llave de un interruptor viejo y un golpe grave, al elegir.
"""
import random
from math import exp, sin, tau

from sonidos28 import banda, grabar, pulso, seno

HZ = 22050
rng = random.Random(3006)


def cuerda(frecuencia, segundos, brillo=.5, golpe=.7):
    """Una cuerda pulsada (Karplus-Strong): ruido que se filtra en un lazo del largo del período."""
    largo = max(2, round(HZ / frecuencia))
    lazo = [golpe * rng.uniform(-1, 1) for _ in range(largo)]
    # Pulsada con la yema: se le saca el brillo antes de empezar.
    for _ in range(3):
        lazo = [(lazo[i] + lazo[i - 1]) * .5 for i in range(largo)]
    salida = []
    i = 0
    perdida = .4985 + .0012 * brillo
    for _ in range(round(HZ * segundos)):
        a = lazo[i]
        b = lazo[(i + 1) % largo]
        lazo[i] = (a + b) * perdida
        salida.append(a)
        i = (i + 1) % largo
    return salida


def portada_entrada():
    segundos = 9.0
    n = round(HZ * segundos)
    notas = [(82.41, .9, .55), (123.47, 2.35, .42), (164.81, 3.9, .3)]
    pulsos = [(round(HZ * t), cuerda(f, segundos - t, .3, g)) for f, t, g in notas]
    aire = banda(180, 900)
    chispa = banda(1800, 5200)

    def muestra(t, k):
        # El tubo arranca con dos parpadeos y se queda zumbando bajito.
        parpadeo = pulso(t - .05, .01, .09, .03) + pulso(t - .22, .01, .07, .03) + pulso(t - .34, .05, 8.6, 2.4)
        tubo = (.5 * seno(100, t) + .22 * seno(200, t) + .12 * seno(300, t) + .05 * chispa()) * parpadeo
        bajo = (seno(41.2, t) + .35 * seno(82.4, t)) * pulso(t - .6, 3.2, 8.4, 3.6)
        cuerdas = 0.
        for desde, onda in pulsos:
            if desde <= k < desde + len(onda):
                cuerdas += onda[k - desde]
        return .12 * tubo + .2 * bajo + 1.4 * cuerdas + .04 * aire() * pulso(t, 2., 9., 4.)

    grabar('portada_entrada', segundos, lambda t: muestra(t, round(t * HZ)) if t * HZ < n else 0.)


def menu_mover():
    madera = banda(500, 2100)

    def toque(t):
        return (madera() * exp(-170 * t) + .55 * seno(212, t) * exp(-70 * t)) if t >= 0 else 0.

    grabar('menu_mover', .075, toque)


def menu_elegir():
    resorte = banda(900, 3800)

    def llave(t):
        clic = resorte() * (exp(-140 * t) + .6 * exp(-160 * max(0., t - .028)) * (t > .028))
        golpe = (seno(98, t) + .45 * seno(147, t) + .2 * seno(196, t)) * exp(-9 * t) * min(1., t / .004)
        return .55 * clic + .7 * golpe

    grabar('menu_elegir', .42, llave)


if __name__ == '__main__':
    portada_entrada()
    menu_mover()
    menu_elegir()
