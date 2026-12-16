"""Generar únicamente el paisaje rural, la cortina de la FM y los controles del título."""
import array
import random
import sys
import wave
from math import sin, exp, tau
from pathlib import Path

DESTINO = Path(__file__).resolve().parents[1] / 'juego' / 'sonidos'
HZ = 22050
rng = random.Random(973)


def grabar(nombre, segundos, onda, costura=False):
    n = round(HZ * segundos)
    muestras = [onda(i / HZ) for i in range(n)]
    # En los ambientes continuos cruzamos los extremos sin un pozo de volumen.
    if costura:
        k = int(.14 * HZ)
        for i in range(k):
            u = i / k
            muestras[i] = muestras[i] * u + muestras[n-k+i] * (1-u)
        muestras = muestras[:-k]
    else:
        for i in range(76):
            muestras[i] *= i / 76
            muestras[-i-1] *= i / 76
    escala = 26500 / max(map(abs, muestras))
    datos = array.array('h', (round(s * escala) for s in muestras))
    if sys.byteorder != 'little':
        datos.byteswap()
    with wave.open(str(DESTINO / (nombre + '.wav')), 'wb') as salida:
        salida.setparams((1, 2, HZ, len(datos), 'NONE', ''))
        salida.writeframes(datos.tobytes())


def seno(f, t):
    return sin(tau * f * t)


def ruido():
    return rng.uniform(-1, 1)


def banda(baja, alta):
    a = b = 0.

    def muestra():
        nonlocal a, b
        x = ruido()
        a += (x - a) * (1-exp(-tau*baja/HZ))
        b += (x - b) * (1-exp(-tau*alta/HZ))
        return b-a

    return muestra


def pulso(t, ataque, dura, cola):
    return max(0, min(1, t/ataque, (dura-t)/cola))


def voz(frecuencia, formantes, aspereza):
    # Fuente periódica de presión y resonancias de la boca o el hocico.
    fase = 0.
    soplo = banda(380, 2600)

    def muestra(t):
        nonlocal fase
        f = frecuencia(t)
        fase += tau*f/HZ * (1+aspereza*ruido())
        v = .2*sin(fase)
        for i in range(2, 15):
            peso = sum(a/(1+((f*i-centro)/ancho)**2) for centro, ancho, a in formantes)
            v += peso*sin(i*fase)/i
        return v + aspereza*soplo()

    return muestra


def corral():
    vaca = voz(lambda t: 89+34*sin(t*1.83)+1.1*seno(4.5,t),
               [(246,95,1.4), (556,150,1.), (870,150,.35)], .022)
    grabar('campo_vaca', 2.2, lambda t: vaca(t)*pulso(t,.36,2.14,.65)**1.5)
    oveja = voz(lambda t: 226+23*sin(3*t)+14*seno(9,t)-56*t,
                [(540,180,1.2), (1240,180,2.1), (2300,320,.8)], .05)
    grabar('campo_oveja', 1.1, lambda t: oveja(t)*pulso(t,.09,1.03,.38)*(.76+.24*seno(9,t)))
    chancho = voz(lambda t: 86+26*seno(1.92,t), [(420,130,2.), (920,290,1.6)], .26)
    nariz = banda(590,1800)
    grabar('campo_chancho', 1.15, lambda t:
           (chancho(t)+.52*nariz())*(pulso(t,.05,.29,.19)+.73*pulso(t-.51,.13,.59,.31)))
    hojas = banda(2200,5100)
    grabar('campo_chicharras', 3.95, lambda t:
           (.12*seno(3670,t)+hojas())*(.6+.4*seno(58,t))*
           (.76+.24*seno(2,t))*pulso(t,1.2,3.91,1.1))


def placa():
    def toque(t):
        return (.9*seno(1530,t)+.43*seno(2710,t)+.28*seno(3294,t)+.65*ruido()*exp(-270*t))*exp(-18*t) if t>=0 else 0.
    grabar('campo_vajilla', .9, lambda t: toque(t)+.36*toque(t-.096)+.58*toque((t-.424)*.87))
    giro = banda(90,570)
    grabar('campo_ventilador', 2.14, lambda t:
           (.17*seno(100,t)+.08*seno(150,t)+giro())*(.87+.06*seno(21,t)+.07*seno(1,t)), True)
    tribuna = banda(520,2200)
    relato = voz(lambda t: 157+20*sin(5*t)+37*sin(t*1.5), [(500,190,2.), (1220,180,1.2)], .05)
    grabar('campo_partido', 7.14, lambda t:
           tribuna()*(.36+.41*pulso(t-2.7,1.35,3.7,1.86))+
           relato(t)*(.6+.4*seno(5,t))*(.46+.45*sin(3*t))+
           .055*seno(2812,t)*pulso(t-4.3,.08,.37,.14), True)


def emisora():
    locutor = voz(lambda t: 119+12*sin(4.3*t)+7*sin(13*t), [(510,130,1.7), (1260,210,1.4)], .04)
    aire = banda(1100,3600)

    def cortina(t):
        # Tres notas de identificación y locución ininteligible, como en las otras emisoras.
        nota = sum((seno(f,t)+.22*seno(2*f,t))*pulso(t-inicio,.013,.4,.32)
                   for f,inicio in [(392.,0.),(493.88,.13),(587.33,.3)])
        silaba = (.51+.49*seno(5.2,t+.029*sin(10*t)))*(.68+.32*sin(5*t))
        frases = pulso(t-.63,.06,1.4,.13)+pulso(t-2.24,.09,1.65,.2)+pulso(t-4.,.08,1.1,.3)
        return .26*nota+(1.48*locutor(t)*silaba+.035*aire())*frases
    grabar('radio_pampa_parte', 5.2, cortina)


def mando():
    def tecla(t):
        return (ruido()*.54+seno(804,t)+.6*seno(1810,t))*exp(-120*t) if t>=0 else 0.
    grabar('inicio_perilla', .065, lambda t: tecla(t)+.26*tecla(t-.014))
    grabar('inicio_aceptar', .165, lambda t: tecla(t*.65)+.63*tecla((t-.054)*.86))
    nieve = banda(700,4200)
    grabar('inicio_tubo', .88, lambda t:
           .8*tecla(t*.4)+.35*tecla(t-.032)+.32*seno(100,t)*exp(-6*t)+
           .26*nieve()*pulso(t-.036,.04,.8,.53)+.014*seno(5010,t)*pulso(t,.23,.8,.34))


if __name__ == '__main__':
    corral()
    placa()
    emisora()
    mando()
