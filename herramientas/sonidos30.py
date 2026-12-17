"""Paisaje sonoro de la 3.0 (campo_sonoro.gd): pájaros, cotorras, campana, chicos, radio del vecino,
camión lejano, hojas, ramas, lechuza, ñacurutú, zorro, silbido, aullido, respiración y murmullo.
Todo sintetizado. Desde la raíz: python3 herramientas/sonidos30.py"""
import random
import sys
from math import exp, sin, tau
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sonidos28 import HZ, banda, grabar, pulso, seno, voz  # noqa: E402

rng = random.Random(3006)


def ruido():
    return rng.uniform(-1, 1)


def paso_bajo(corte):
    """Un polo: lo que llega de lejos pierde los agudos."""
    y = 0.
    k = 1-exp(-tau*corte/HZ)

    def filtro(x):
        nonlocal y
        y += (x-y)*k
        return y

    return filtro


def silbo(f0, f1, inicio, dura, vibrato=0., armonico=0.):
    """Una nota de pájaro o de boca: barrido de f0 a f1 con fase continua."""
    fase = 0.
    ultimo = -1.

    def muestra(t):
        nonlocal fase, ultimo
        u = t-inicio
        if u < 0 or u > dura:
            return 0.
        if ultimo < 0:
            fase = 0.
        ultimo = u
        f = f0+(f1-f0)*u/dura+vibrato*f0*sin(tau*28*u)
        fase += tau*f/HZ
        return (sin(fase)+armonico*sin(2*fase))*pulso(u, min(.012, dura*.2), dura, min(.03, dura*.4))

    return muestra


def pajaros():
    # Chingolo: dos silbos largos y un trino que cae.
    notas = [silbo(4300, 4200, .05, .32), silbo(5200, 4700, .45, .26)]
    notas += [silbo(6100-90*i, 4900-90*i, .82+.045*i, .032) for i in range(14)]
    grabar('amb_pajaro0', 1.55, lambda t: sum(n(t) for n in notas)*(.8+.2*seno(13, t)))
    # Hornero: notas que se aceleran y bajan, a dúo.
    hornero = []
    t0 = .02
    for i in range(16):
        d = .1-.004*i
        hornero.append(silbo(3300-50*i, 2700-60*i, t0, d*.7, armonico=.3))
        t0 += d
    pareja = [silbo(2500-40*i, 2200-40*i, .07+.105*i, .05, armonico=.25) for i in range(12)]
    grabar('amb_pajaro1', 1.75, lambda t: sum(n(t) for n in hornero)+.6*sum(n(t) for n in pareja))
    # Benteveo: bien-te-veo, áspero.
    bente = [silbo(2400, 2900, .05, .17, armonico=.55), silbo(2100, 2050, .3, .1, armonico=.55),
             silbo(3100, 2300, .48, .34, .01, .6)]
    aspero = banda(1800, 4200)
    grabar('amb_pajaro2', 1.0, lambda t: sum(n(t) for n in bente)*(1+.35*aspero()))


def cotorras():
    # Bandada de cotorras: gritos cortos y ásperos que se pisan.
    gritos = []
    for _ in range(46):
        inicio = rng.uniform(0, 3.1)
        f = rng.uniform(1700, 2600)
        gritos.append(silbo(f, f*rng.uniform(.75, 1.1), inicio, rng.uniform(.06, .14), .03, .8))
    aspero = banda(1500, 5000)
    alas = banda(300, 1400)
    lejos = paso_bajo(4200)
    grabar('amb_cotorras', 3.4, lambda t: lejos(
        sum(g(t) for g in gritos)*(.7+.6*aspero()) + .5*alas()*pulso(t, .6, 3.3, 1.2)*(.6+.4*seno(11, t))))


def campana():
    parciales = [(.5, 1., 1.1), (1., .9, 1.6), (1.19, .5, 2.4), (1.5, .4, 2.6), (2.0, .35, 3.4), (2.61, .2, 4.8)]

    def golpe(t, f=612.):
        if t < 0:
            return 0.
        return sum(a*seno(f*r, t)*exp(-d*t) for r, a, d in parciales)+.3*ruido()*exp(-90*t)
    grabar('amb_campana', 7.6, lambda t: golpe(t)+golpe(t-2.3)+golpe(t-4.6))
    # La campana que se mueve sola con el viento: el badajo apenas la roza.
    grabar('amb_campana_suelta', 3.2, lambda t: .35*golpe(t)+.12*golpe((t-.41)*1.002))


def chicos():
    voces = []
    for i in range(5):
        base = rng.uniform(290, 420)
        inicio = rng.uniform(0, 3.4)
        voces.append((inicio, rng.uniform(.4, .9), voz(
            lambda t, b=base, s=rng.uniform(0, 6): b+90*sin(3.1*t+s)+40*sin(11*t),
            [(850, 220, 1.6), (1900, 300, 1.0), (3000, 400, .4)], .05)))
    risa = voz(lambda t: 380+60*sin(2*t), [(800, 250, 1.6), (1600, 300, 1.)], .12)
    pelota = paso_bajo(900)
    lejos = paso_bajo(2600)

    def plaza(t):
        x = sum(v(t)*pulso(t-i, .05, d, .12) for i, d, v in voces)
        x += .8*risa(t)*(.5+.5*seno(6.5, t))*pulso(t-2.1, .05, .9, .2)
        for golpe in (.6, 1.9, 3.7):
            if t > golpe:
                x += 1.6*pelota(ruido())*exp(-60*(t-golpe))
        return lejos(x)
    grabar('amb_chicos', 4.6, plaza)


def radio_vecino():
    # Una cumbia en una radio chica, del otro lado de una medianera.
    bombo = 60/96
    parlante = banda(320, 3200)
    caja = banda(900, 3600)
    guiro = banda(2500, 6500)
    acordes = [(220., 277.18, 329.63), (196., 246.94, 293.66), (174.61, 220., 261.63), (196., 246.94, 293.66)]
    lejos = paso_bajo(2300)

    def tema(t):
        tiempo = t/bombo
        compas = int(tiempo/4) % 4
        b = tiempo % 1
        x = .9*seno(55*(1+(compas % 2)*.12), t)*exp(-9*b*bombo)
        x += .5*caja()*exp(-28*((tiempo+.5) % 1)*bombo)
        x += .25*guiro()*exp(-40*((tiempo*2) % 1)*bombo)
        x += .22*sum(seno(f*(1+.004*sin(tau*5.5*t)), t)+.3*seno(2*f, t) for f in acordes[compas])
        return lejos(x*(1+.6*parlante()))
    grabar('amb_radio_vecino', 7.5, tema)


def camion_lejos():
    rodado = banda(40, 260)
    lejos = paso_bajo(520)

    def motor(t):
        f = 34+6*sin(t*.4)+5*t/9
        x = .7*seno(f, t)+.45*seno(2*f, t)+.3*seno(3.02*f, t)+1.1*rodado()
        return lejos(x)*pulso(t, 3.6, 9.4, 4.4)**1.3
    grabar('amb_camion_lejos', 9.6, motor)


def hojas():
    roce = banda(1600, 6200)
    grave = banda(300, 1400)

    def follaje(t):
        rafaga = pulso(t, .7, 2.9, 1.2)*(.6+.4*sin(tau*.7*t)**2)
        chasquido = roce()*(1.8 if rng.random() < .004 else .6)
        return (chasquido+.3*grave())*rafaga
    grabar('amb_hojas', 3.0, follaje)
    seco = banda(900, 5200)

    def quiebre(t):
        x = 0.
        for i, d in enumerate((0., .018, .05, .21)):
            if t > d:
                x += (1.2-.25*i)*seco()*exp(-140*(t-d))
        return x+.15*seco()*pulso(t-.25, .05, .3, .2)
    grabar('amb_rama', .65, quiebre)


def lechuzas():
    # Lechuza de campanario: un chistido ronco que se apaga hacia abajo.
    aire = banda(1900, 6400)
    ronco = banda(700, 2200)
    grabar('amb_lechuza', 1.5, lambda t: (aire()*(.75+.25*seno(41, t))+.4*ronco())*pulso(t, .12, 1.32, .6)*(1-.3*t))
    # Ñacurutú: tres ulular graves, el último más largo.
    garganta = voz(lambda t: 300-18*t, [(330, 70, 2.), (700, 160, .3)], .015)
    grabar('amb_nacurutu', 2.2, lambda t: garganta(t)*(pulso(t, .04, .22, .12)+pulso(t-.42, .04, .2, .1)+
                                                         1.2*pulso(t-.9, .07, .75, .45)))


def zorro():
    # Zorro gris: dos o tres gañidos agudos, roncos al final.
    garganta = voz(lambda t: 760+260*sin(tau*2.6*t)-150*((t*2.7) % 1), [(1200, 300, 1.8), (2600, 500, .8)], .09)
    lejos = paso_bajo(3200)
    grabar('amb_zorro', 1.7, lambda t: lejos(garganta(t)*(pulso(t, .02, .2, .08)+pulso(t-.37, .02, .18, .08)+
                                                         .8*pulso(t-.98, .03, .32, .14))))


def silbido():
    # Alguien silba una frase corta, sin apuro, lejos.
    frase = [(1320, 1320, 0., .28), (1480, 1480, .32, .2), (1320, 1180, .56, .3), (990, 990, .95, .5),
             (1180, 1320, 1.6, .22), (1320, 1320, 1.86, .55)]
    notas = [silbo(a, b, c, d, .006) for a, b, c, d in frase]
    soplo = banda(900, 2600)
    lejos = paso_bajo(3800)
    grabar('amb_silbido', 2.6, lambda t: lejos(sum(n(t) for n in notas)*(1+.25*soplo())))


def aullido():
    garganta = voz(lambda t: 440+170*pulso(t, 1.1, 3.1, 1.8)-90*max(0, t-2.6),
                   [(600, 160, 1.8), (1100, 220, .6)], .03)
    lejos = paso_bajo(1500)
    grabar('amb_aullido', 3.8, lambda t: lejos(garganta(t)*pulso(t, .5, 3.7, 1.1)))


def presencia():
    # Una respiración que no es la de Nico: lenta, por la nariz, dos veces.
    nariz = banda(250, 1300)
    grabar('amb_respiracion', 3.6, lambda t: nariz()*(pulso(t, .55, 1.25, .5)*.85+pulso(t-1.85, .8, 1.6, .7)))
    # Murmullo: sílabas graves que no llegan a palabras.
    boca = voz(lambda t: 118+14*sin(2.3*t)+8*sin(7*t), [(480, 120, 1.6), (1050, 170, 1.1)], .06)
    lejos = paso_bajo(900)
    grabar('amb_murmullo', 3.0, lambda t: lejos(boca(t)*(.45+.55*seno(4.2, t+.05*sin(9*t)))**2*
                                                 (pulso(t, .2, 1.3, .2)+pulso(t-1.6, .15, 1.3, .3))))


if __name__ == '__main__':
    pajaros()
    cotorras()
    campana()
    chicos()
    radio_vecino()
    camion_lejos()
    hojas()
    lechuzas()
    zorro()
    silbido()
    aullido()
    presencia()
