"""Animales del campo (animales.gd): relincho y resoplido del caballo, cascos al trote, aleteo de una bandada y
el cacareo de las gallinas que se espantan.
Todo sintetizado. Desde la raíz: python3 herramientas/sonidos_animales.py"""
import random
import sys
from math import exp, sin, tau
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sonidos28 import HZ, banda, grabar, pulso, seno, voz  # noqa: E402

rng = random.Random(1106)


def ruido():
    return rng.uniform(-1, 1)


def caballo():
    # Relincho: sube de golpe, tiembla en lo alto y cae en un relincho entrecortado que se apaga por la nariz.
    def altura(t):
        if t < .35:
            return 420 + 780 * t / .35
        if t < .9:
            return 1180 - 120 * (t - .35) + 90 * sin(tau * 19 * t)
        return 1050 - 620 * (t - .9) + 140 * sin(tau * 13 * t) * exp(-(t - .9) * 2.2)

    boca = voz(altura, [(900, 260, 1.4), (1900, 380, 1.1), (3100, 500, .5)], .09)
    nariz = banda(240, 1400)

    def relincho(t):
        temblor = .55 + .45 * max(0., sin(tau * (11 + 4 * t) * t)) if t > .9 else 1.
        cuerpo = boca(t) * pulso(t, .06, 1.6, .5) * temblor
        return cuerpo + .5 * nariz() * pulso(t - 1.45, .08, .55, .4)

    grabar('animal_relincho', 2.1, relincho)
    # Resoplido: dos golpes de aire por los ollares, el segundo con el labio que vibra.
    aire = banda(180, 1900)
    labio = banda(60, 300)

    def resoplido(t):
        primero = pulso(t, .02, .26, .2)
        segundo = pulso(t - .42, .03, .5, .35)
        return aire() * (primero + segundo) + 1.6 * labio() * segundo * (.6 + .4 * seno(31, t))

    grabar('animal_resoplido', 1.05, resoplido)
    # Cascos al trote en la tierra: golpes sordos de a dos, cada vez más lejos.
    golpes = []
    t0 = .03
    for i in range(10):
        golpes.append((t0, rng.uniform(.75, 1.0) * (1 - .06 * i)))
        golpes.append((t0 + .11, rng.uniform(.5, .7) * (1 - .06 * i)))
        t0 += rng.uniform(.33, .37)
    tierra = banda(50, 420)

    def cascos(t):
        v = 0.
        for inicio, fuerza in golpes:
            u = t - inicio
            if 0 <= u < .12:
                v += fuerza * (seno(72, u) * .8 + .6 * ruido()) * exp(-u * 48)
        return v + .08 * tierra() * pulso(t, .2, 3.6, .8)

    grabar('animal_cascos', 3.7, cascos)


def aleteo():
    # Una bandada que levanta de golpe: muchas alas desparejas que se juntan y se alejan.
    alas = []
    for _ in range(14):
        alas.append((rng.uniform(0, .35), rng.uniform(9, 14), rng.uniform(.5, 1.)))
    plumas = banda(350, 3200)

    def muestra(t):
        v = 0.
        x = plumas()
        for inicio, f, fuerza in alas:
            u = t - inicio
            if u < 0:
                continue
            batido = max(0., sin(tau * f * u)) ** 3
            v += fuerza * batido * exp(-u * 1.1)
        return x * v * pulso(t, .015, 2.3, 1.4) * .35

    grabar('animal_aleteo', 2.4, muestra)


def gallinas():
    # Cacareo de espanto: cloqueos cortos que se aceleran y un grito largo al final.
    notas = []
    t0 = .02
    for i in range(9):
        d = .11 - .006 * i
        notas.append((t0, d, rng.uniform(520, 640)))
        t0 += d + rng.uniform(.03, .07)
    notas.append((t0 + .05, .42, 760))
    garganta = banda(700, 3600)

    def muestra(t):
        v = 0.
        for inicio, dura, f in notas:
            u = t - inicio
            if 0 <= u < dura:
                envolvente = pulso(u, .01, dura, dura * .5)
                subida = 1 + .35 * u / dura if dura > .3 else 1 - .2 * u / dura
                fase = tau * f * subida * u
                v += envolvente * (sin(fase) + .6 * sin(2 * fase) + .35 * sin(3 * fase)) * (.75 + .5 * garganta())
        return v

    grabar('animal_gallinas', 1.75, muestra)


if __name__ == '__main__':
    caballo()
    aleteo()
    gallinas()
