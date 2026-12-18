"""El Nokio de Nico (celular.gd): dos tonos monofónicos propios, la vibración y los pitidos de la viborita.
Todo sintetizado, con un parlantito que no da graves. Desde la raíz: python3 herramientas/sonidos_nokio.py"""
import sys
from math import sin, tau
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sonidos28 import grabar, pulso  # noqa: E402

DO = 1046.5


def chicharra(f, t):
    """Onda cuadrada con pocos armónicos: el parlante de un teléfono de prepago."""
    return sum(sin(tau * f * k * t) / k for k in (1, 3, 5, 7)) * .8


def melodia(notas, paso):
    """Notas de igual duración, separadas por un corte seco, como un tono de 2006. 0 es silencio."""
    def onda(t):
        i = int(t / paso)
        if i >= len(notas) or notas[i] == 0:
            return 0.
        u = t - i * paso
        return chicharra(notas[i], t) * pulso(u, .004, paso * .86, .01)
    return onda


def tonos():
    # «Clásico»: una frase que sube, duda y vuelve. Propia, sin parecerse a ningún tono de fábrica.
    m = DO * 2 ** (4 / 12)
    s = DO * 2 ** (7 / 12)
    la = DO * 2 ** (9 / 12)
    re = DO * 2 ** (2 / 12)
    clasico = [s, m, s, la, 0, s, re, m, 0, 0]
    grabar('nokio_tono', 1.5, melodia(clasico, .15))
    # «Campanita»: dos pitos que se alternan rápido, dos veces. El teléfono de la casa de una abuela.
    grabar('nokio_tono2', 1.5, lambda t: chicharra(1420 if int(t * 24) % 2 else 1780, t) *
           (pulso(t, .005, .42, .02) + pulso(t - .58, .005, .42, .02)))


def vibra():
    # Motorcito con contrapeso contra la madera del mostrador: dos zumbidos.
    def onda(t):
        motor = sin(tau * 148 * t) + .35 * sin(tau * 296 * t + 1.1) + .2 * sin(tau * 61 * t)
        return motor * (pulso(t, .03, .45, .05) + pulso(t - .7, .03, .45, .05))
    grabar('nokio_vibra', 1.5, onda)


def pitidos():
    grabar('nokio_tecla', .05, lambda t: chicharra(1660, t) * pulso(t, .002, .05, .015))
    grabar('nokio_come', .09, lambda t: chicharra(1900 if t < .04 else 2400, t) * pulso(t, .002, .09, .02))
    grabar('nokio_choque', .42, lambda t: chicharra(520 - 260 * t, t) * pulso(t, .003, .42, .1))


if __name__ == '__main__':
    tonos()
    vibra()
    pitidos()
