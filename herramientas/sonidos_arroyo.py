"""Sonidos del arroyo de la 4.1 (juego/arroyo.gd): el agua que corre entre las piedras, el salto del vado y de
la boca de la alcantarilla, y lo que canta de noche en la orilla (la rana criolla, la ranita del zarzal, el
sapo y el grillo del pajonal). Los pasos en el agua no están acá: son los del charco (paso_charco*).
Todo sintetizado, con las piezas de sonidos40.py. Cada sonido lleva su semilla: regenerar uno no mueve los demás.
Desde la raíz: python3 herramientas/sonidos_arroyo.py [id ...]"""
import sys
from math import exp, sin, tau
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sonidos40  # noqa: E402
from sonidos40 import COSTURA, HZ, Pista, banda, paso_alto, paso_bajo, pulso, resonador, ruido  # noqa: E402

rng = sonidos40.rng
SONIDOS = {}


def sonido(f):
    SONIDOS[f.__name__] = f
    return f


def _burbuja(f, sube, caida):
    """Una burbuja de aire que revienta bajo el agua: un tono corto que sube y se apaga."""
    return lambda u: sin(tau*f*(1+sube*u)*u)*exp(-caida*u)


def _gorgoteo(p, largo, por_segundo, grave, aguda, fuerza):
    """Burbujas sueltas a lo largo de la pista. Las que caerían sobre la costura se dejan afuera."""
    for _ in range(round(largo*por_segundo)):
        f = grave*(aguda/grave)**rng.random()
        dura = rng.uniform(.018, .06)
        t = rng.uniform(.02, largo-dura-.02)
        p.poner(t, dura, _burbuja(f, rng.uniform(1.5, 5.), rng.uniform(40, 95)), fuerza*rng.uniform(.3, 1.))


@sonido
def amb_arroyo_corre():
    # Lazo. Un arroyo de sierra con poca agua: el siseo parejo de la corriente sobre el canto rodado, el
    # borboteo entre las piedras y, cada tanto, un chorrito que se corta. Sin graves: no es un río.
    largo = 6.
    p = Pista(largo+COSTURA)
    siseo = banda(700, 3200)
    fino = banda(2600, 6500)
    hondo = resonador(420, .9)

    def corre(u):
        a = tau*u/largo
        vaiven = .8+.12*sin(a+1.)+.08*sin(3*a+.4)
        return (siseo()*vaiven+.35*fino()*(.75+.25*sin(2*a+2.))+.5*hondo(ruido()))*.42
    p.poner(0, largo+COSTURA, corre)
    _gorgoteo(p, largo, 46, 380, 2400, .34)
    # Tres chorritos que se arman y se cortan: varias burbujas seguidas, de grave a agudo.
    for t0 in (.9, 2.8, 4.6):
        base = rng.uniform(500, 800)
        for k in range(rng.randint(5, 8)):
            p.poner(t0+k*rng.uniform(.035, .06), .05, _burbuja(base*(1+.12*k), 3., 60), .3)
    p.pasar(paso_alto(180), paso_bajo(7000))
    p.grabar('amb_arroyo_corre', True)


@sonido
def amb_arroyo_salto():
    # Lazo. El agua que cae un palmo: el vado, donde corre sobre las piedras, y la boca del caño de la
    # alcantarilla. Más parejo y más claro que la corriente, con el golpe sordo de la caída debajo.
    largo = 4.
    p = Pista(largo+COSTURA)
    caida = banda(1100, 5200)
    espuma = banda(3800, 8500)
    golpe = resonador(260, 1.1)
    cuenco = resonador(900, 1.6)

    def cae(u):
        a = tau*u/largo
        x = ruido()
        return (caida()*(.86+.14*sin(2*a+.7))+.3*espuma()+.55*golpe(x)*(.8+.2*sin(a+2.))+.4*cuenco(x))*.5
    p.poner(0, largo+COSTURA, cae)
    _gorgoteo(p, largo, 70, 600, 3200, .26)
    p.pasar(paso_alto(140))
    p.grabar('amb_arroyo_salto', True)


@sonido
def amb_rana0():
    # La rana criolla: tres o cuatro notas graves y huecas que suben, como un «uup» dicho con la boca cerrada.
    p = Pista(1.5)
    t = .05
    for k in range(4):
        f = rng.uniform(330, 380)
        dura = rng.uniform(.11, .15)

        def nota(u, f=f, dura=dura):
            sube = f*(1+.75*u/dura)
            return (sin(tau*sube*u)+.3*sin(tau*2*sube*u)+.12*sin(tau*3*sube*u))*pulso(u, .02, dura, .05)
        p.poner(t, dura, nota, .9 if k else .7)
        t += dura+rng.uniform(.16, .24)
    p.pasar(paso_bajo(2600))
    p.grabar('amb_rana0')


@sonido
def amb_rana1():
    # La ranita del zarzal: «tic, tic… tic-tic-tic», notas cortas y metálicas, de a tandas.
    p = Pista(1.7)
    for t in (.04, .3, .62, .78, .94, 1.1, 1.38):
        f = rng.uniform(2250, 2450)
        p.poner(t, .07, lambda u, f=f: (sin(tau*f*u)+.5*sin(tau*f*1.5*u))*sin(tau*115*u)**2*pulso(u, .004, .07, .04),
                rng.uniform(.6, 1.))
    p.grabar('amb_rana1')


@sonido
def amb_rana2():
    # El sapo: un trino largo y parejo, de pulsos apretados, que arranca bajito y se corta de golpe.
    dura = 2.4
    p = Pista(dura+.1)

    def trino(u):
        pulsos = max(0., sin(tau*27*u))**3
        return (sin(tau*1180*u)+.4*sin(tau*2360*u))*pulsos*pulso(u, .5, dura, .03)*(.85+.15*sin(tau*.8*u))
    p.poner(.03, dura, trino)
    p.grabar('amb_rana2')


@sonido
def amb_grillo_arroyo():
    # El grillo del pajonal: frases de tres chirridos, cinco o seis seguidas, y se calla.
    p = Pista(2.6)
    t = .05
    for _ in range(6):
        f = rng.uniform(4300, 4600)
        for k in range(3):
            p.poner(t+k*.055, .04, lambda u, f=f: sin(tau*f*u)*sin(tau*12.5*u)**2*pulso(u, .006, .04, .014), .9)
        t += rng.uniform(.36, .44)
    p.grabar('amb_grillo_arroyo')


if __name__ == '__main__':
    pedidos = sys.argv[1:] or list(SONIDOS)
    for nombre in pedidos:
        rng.seed('4.1 arroyo '+nombre)
        SONIDOS[nombre]()
        print(nombre)
