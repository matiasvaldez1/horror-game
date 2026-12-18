"""Sonidos de la 4.0 «Ahora no», la lista cerrada de docs/diseno/CINCO-DIAS-TECNICO.md §5.2: el generador y el pilar,
la linterna, la tele, la casilla de mensajes y el portero, los dos celulares de tono polifónico, el monte y el
tajamar, las trancas de la persecución, el sobre, las cubiertas, el flash, el sollozo y el viento norte. Más el pip
marcador de audio.gd (`marcador`), que no es de la lista.
Todo sintetizado. Cada sonido lleva su semilla: regenerar uno no mueve los demás.
Desde la raíz: python3 herramientas/sonidos40.py [id ...]"""
import sys
from math import cos, exp, sin, tanh, tau
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sonidos28  # noqa: E402
from sonidos28 import HZ, banda, grabar, pulso, voz  # noqa: E402

rng = sonidos28.rng
SONIDOS = {}
# Lo que grabar() le recorta a un lazo al coserlo: un lazo de L segundos se pide de L+COSTURA.
COSTURA = .14


def sonido(f):
    SONIDOS[f.__name__] = f
    return f


def ruido():
    return rng.uniform(-1, 1)


def nota(m):
    return 440*2**((m-69)/12)


def paso_bajo(corte):
    y = 0.
    k = 1-exp(-tau*corte/HZ)

    def filtro(x):
        nonlocal y
        y += (x-y)*k
        return y

    return filtro


def paso_alto(corte):
    bajo = paso_bajo(corte)
    return lambda x: x-bajo(x)


def resonador(hz, q):
    """Pasabanda de dos polos: la caja, el vidrio o el parlante por donde pasa lo que suena."""
    w = tau*hz/HZ
    alfa = sin(w)/(2*q)
    b = alfa/(1+alfa)
    a1 = -2*cos(w)/(1+alfa)
    a2 = (1-alfa)/(1+alfa)
    x1 = x2 = y1 = y2 = 0.

    def filtro(x):
        nonlocal x1, x2, y1, y2
        y = b*(x-x2)-a1*y1-a2*y2
        x2, x1, y2, y1 = x1, x, y1, y
        return y

    return filtro


def modos(parciales):
    """Algo duro que suena al golpearlo: parciales (hz, fuerza, caída) que se apagan solos."""
    return lambda u: sum(a*sin(tau*f*u)*exp(-d*u) for f, a, d in parciales)


def chasquido(hz, q, caida):
    """Un golpe de ruido por una caja: el roce, la astilla o el aire de un impacto."""
    caja = resonador(hz, q)
    return lambda u: caja(ruido())*exp(-caida*u)


def crujido(densidad, hz, q):
    """Chasquidos sueltos, `densidad` por segundo: papel que se arruga, tierra que cae, un contacto flojo."""
    caja = resonador(hz, q)
    return lambda: caja(rng.uniform(-6, 6) if rng.random() < densidad/HZ else 0.)


class Pista:
    """Una cinta donde cada cosa se pone en su momento, en vez de preguntarle la hora a todas en cada muestra."""

    def __init__(self, segundos):
        self.segundos = segundos
        self.m = [0.]*round(HZ*segundos)

    def poner(self, inicio, dura, onda, gana=1.):
        a = max(0, round(inicio*HZ))
        b = min(len(self.m), round((inicio+dura)*HZ))
        for i in range(a, b):
            self.m[i] += gana*onda((i-a)/HZ)

    def pasar(self, *filtros):
        for f in filtros:
            self.m = [f(x) for x in self.m]

    def apagar(self, cola):
        """Lo que queda sonando se va en `cola` segundos, para que al repetirse no se corte en seco."""
        n = round(cola*HZ)
        for i in range(n):
            self.m[-i-1] *= i/n

    def grabar(self, nombre, costura=False):
        m = self.m
        grabar(nombre, self.segundos, lambda t: m[min(len(m)-1, round(t*HZ))], costura)


# ── El generador de la casilla y el pilar de luz (generador.gd) ──


def _explosion():
    """Una vuelta del monocilíndrico, `u` segundos después de la chispa: el golpe, el escape y la chapa."""
    escape = resonador(310, 1.3)
    chapa = resonador(1250, 2.2)
    return lambda u, f=1.: f*(sin(tau*88*u)*exp(-70*u)+.9*escape(ruido()*exp(-110*u)))+.32*chapa(ruido()*exp(-160*u))


@sonido
def generador_tiron():
    # Un tirón de la piola que no arranca: el trinquete del carretel, las compresiones que se van quedando y la
    # manija que vuelve contra la carcasa.
    p = Pista(1.2)
    diente = resonador(2700, 1.4)
    fase = 0.

    def trinquete(u):
        nonlocal fase
        fase += (38+120*u)/HZ
        return diente(ruido())*exp(-9*(fase % 1))*pulso(u, .02, .46, .08)
    p.poner(0, .46, trinquete, .5)
    for t, a in ((.07, .6), (.19, 1.), (.3, .9), (.42, .7), (.57, .45), (.76, .25)):
        soplo = resonador(420, 1.1)
        p.poner(t, .22, lambda u, s=soplo: sin(tau*(74-30*u)*u)*exp(-30*u)+.8*s(ruido())*exp(-42*u), a)
    vuelta = banda(700, 2400)
    p.poner(.5, .3, lambda u: vuelta()*pulso(u, .04, .3, .12), .1)
    p.poner(.82, .2, modos([(310, 1., 45), (880, .5, 70), (2100, .3, 110)]), .5)
    p.grabar('generador_tiron')


@sonido
def generador_marcha():
    # Lazo. Un cuatro tiempos de un cilindro regulado a 3200 vueltas: 27 explosiones por segundo, ninguna igual,
    # las válvulas encima y la turbina de fondo. Tres segundos justos: 81 vueltas, la costura no se oye.
    largo, hz = 3., 27.
    vuelta = _explosion()
    valvulas = banda(1900, 4600)
    turbina = banda(450, 1100)
    fuerza = 1.
    ciclo = -1

    def motor(t):
        nonlocal fuerza, ciclo
        c = t*hz
        if int(c) != ciclo:
            ciclo = int(c)
            fuerza = rng.uniform(.8, 1.)
        x = vuelta((c % 1)/hz, fuerza)+.2*valvulas()*exp(-260*((2*c) % 1)/hz)+.16*turbina()
        # El regulador busca: sube y baja dos veces por lazo.
        return x*(1+.07*sin(tau*2*t/largo))
    grabar('generador_marcha', largo+COSTURA, motor, True)


@sonido
def generador_ahogo():
    # Sin nafta: agarra, tose, pierde vueltas y la última compresión no pasa. Queda el aire del escape.
    p = Pista(2.4)
    vuelta = _explosion()
    fase = 1.
    desde = 0.
    fuerza = 1.

    def motor(t):
        nonlocal fase, desde, fuerza
        hz = 27. if t < .35 else 4+23*exp(-2.1*(t-.35))
        fase += hz/HZ
        desde += 1/HZ
        if fase >= 1 and t < 1.75:
            fase -= 1
            desde = 0.
            falla = t > .35 and rng.random() < .4
            fuerza = rng.uniform(.15, .4) if falla else rng.uniform(.75, 1.)
        return vuelta(desde, fuerza)*(1-.25*min(1, t/1.75))
    p.poner(0, 2.1, motor)
    tos = resonador(520, .9)
    p.poner(1.88, .3, lambda u: tos(ruido())*pulso(u, .02, .24, .18), .5)
    p.poner(2.05, .3, modos([(190, 1., 30), (470, .5, 45)]), .3)
    p.grabar('generador_ahogo')


@sonido
def llave_cuchilla():
    # La llave del pilar: las cuchillas de cobre rozan al entrar en las mordazas, cierran de un golpe y el
    # contacto chisporrotea un instante.
    p = Pista(.6)
    roce = resonador(3100, 5.)
    p.poner(0, .13, lambda u: roce(ruido())*pulso(u, .02, .13, .03), .3)
    p.poner(.12, .4, modos([(410, 1., 38), (980, .6, 55), (2350, .4, 80), (3900, .25, 120)]))
    p.poner(.12, .1, chasquido(1800, .8, 220), .9)
    # La manija de baquelita contra la caja.
    p.poner(.125, .2, lambda u: sin(tau*150*u)*exp(-50*u), .6)
    chispa = crujido(900, 4200, 1.5)
    p.poner(.14, .14, lambda u: (chispa()+.5*sin(tau*100*u))*exp(-28*u), .12)
    p.grabar('llave_cuchilla')


# ── La linterna grande (linterna.gd) ──


@sonido
def linterna_clic():
    # El botón corredizo: dos topes de plástico y el resorte del fondo.
    p = Pista(.16)
    p.poner(0, .08, chasquido(3800, 3., 700))
    p.poner(0, .08, modos([(1900, .5, 400)]))
    p.poner(.045, .08, chasquido(2600, 3., 600), .55)
    p.poner(.05, .1, modos([(5200, .12, 200)]))
    p.grabar('linterna_clic')


@sonido
def linterna_falla():
    # Pilas gastadas: el contacto que raspa, las pilas que se corren adentro del tubo y el foco que no agarra.
    p = Pista(.8)
    for i in range(8):
        p.poner(rng.uniform(.02, .62), .03, chasquido(4500, 2.5, 900), rng.uniform(.25, .6))
    for t, a in ((.1, .8), (.33, .55)):
        p.poner(t, .12, modos([(700, 1., 110), (1500, .6, 150)]), a)
        p.poner(t, .04, chasquido(1100, 1., 500), a*.5)
    # El resorte de la tapa.
    p.poner(.36, .4, modos([(2900, .1, 14), (6200, .07, 22)]))
    p.grabar('linterna_falla')


@sonido
def linterna_rueda():
    # Se le cae: pega, rebota dos veces y rueda por el piso hasta que algo la frena. Se apaga sola.
    p = Pista(1.9)
    tubo = [(240, 1., 45), (620, .7, 60), (1450, .5, 90), (2900, .3, 140)]
    for t, a in ((0, 1.), (.16, .55), (.27, .3)):
        p.poner(t, .3, modos(tubo), a)
        p.poner(t, .06, chasquido(1300, .8, 260), a*.9)
    piso = banda(180, 900)
    estria = modos([(2100, 1., 300)])
    fase = 0.
    tic = 1.

    def rodar(u):
        nonlocal fase, tic
        fase += (9*exp(-1.3*u)+1.2)/HZ
        tic += 1/HZ
        if fase >= 1:
            fase -= 1
            tic = 0.
        return (piso()*(.55+.45*sin(tau*fase))**2+.35*estria(tic))*exp(-1.6*u)
    p.poner(.3, 1.3, lambda u: rodar(u)*pulso(u, .04, 1.3, .2), .55)
    p.poner(1.62, .2, modos([(520, 1., 70), (1700, .4, 120)]), .28)
    p.grabar('linterna_rueda')


# ── La tele del salón (tele.gd) ──


@sonido
def tele_prende():
    # Un tubo de catorce pulgadas: la tecla, el zumbido del desmagnetizador que se apaga, el silbido del
    # barrido que sube y el parlante que despierta con un golpe sordo.
    p = Pista(1.7)
    p.poner(0, .15, modos([(300, 1., 60), (1200, .5, 110)]), .7)
    p.poner(0, .05, chasquido(2200, 1., 400), .6)
    p.poner(.02, 1., lambda u: (sin(tau*100*u)+.5*sin(tau*50*u)+.35*sin(tau*200*u)+.2*sin(tau*300*u)) *
            exp(-4.2*u)*(1+.2*sin(tau*7*u))*pulso(u, .015, 1., .1), .8)
    fase = 0.

    def barrido(u):
        nonlocal fase
        fase += tau*(9800-2900*exp(-9*u))/HZ
        return sin(fase)*pulso(u, .25, 1.64, .2)
    p.poner(.05, 1.64, barrido, .05)
    lluvia = banda(2200, 9000)
    p.poner(.28, .5, lambda u: lluvia()*pulso(u, .2, .5, .2), .16)
    p.poner(.52, .3, lambda u: sin(tau*62*u)*exp(-22*u), .5)
    soplo = banda(800, 5200)
    p.poner(.6, 1.1, lambda u: soplo()*pulso(u, .1, 1.1, .3), .05)
    p.grabar('tele_prende')


@sonido
def tele_estatica():
    # Lazo. Un canal sin señal: lluvia de punta a punta, la barra de cuadro a 50 Hz y el zumbido de la fuente.
    largo = 3.
    lluvia = banda(500, 9500)
    grano = banda(2600, 8000)

    def nieve(t):
        barra = .82+.18*(1 if sin(tau*50*t) > .3 else 0)
        vaiven = 1+.1*sin(tau*t/largo)+.06*sin(tau*4*t/largo+1.)
        return (lluvia()+.5*grano())*barra*vaiven+.07*sin(tau*100*t)+.04*sin(tau*50*t)
    grabar('tele_estatica', largo+COSTURA, nieve, True)


def _bronce(f, dura):
    """Bronce de sintetizador de canal chico: diente de sierra de pocos armónicos que se abre al atacar."""
    def onda(u):
        brillo = .35+.5*min(1, u/.05)
        fase = tau*f*(u+.0004*sin(tau*5.5*u))
        return sum(sin(k*fase)*brillo**(k-1)/k for k in range(1, 8))*pulso(u, .015, dura, .06)
    return onda


@sonido
def tele_cortina():
    # La cortina del noticiero de un canal del interior: el teletipo que no para, timbales y una fanfarria de
    # sintetizador en re menor que cierra en mayor. Inventada: no es la de ningún canal. Sale por el parlante
    # de la tele, sin graves.
    p = Pista(6.3)
    negra = .46
    for i in range(44):
        fuerte = (1., .5, .7, .5)[i % 4]
        p.poner(i*negra/4, .04, lambda u: (1 if sin(tau*1760*u) > 0 else -1)*pulso(u, .002, .035, .01), .1*fuerte)
    for i in range(11):
        f = nota(50 if i < 4 else 48 if i < 6 else 46 if i < 7 else 45 if i < 8 else 50)
        p.poner(i*negra, .4, lambda u, f=f: (sin(tau*f*u)+.5*sin(tau*2*f*u)+.3*sin(tau*3*f*u))*exp(-6*u), .3)
    # (negra, nota, duración en negras): la fanfarria y, una tercera o una quinta abajo, la segunda voz.
    frase = [(0, 62, .5), (.75, 62, .25), (1, 69, 1.), (2, 65, .5), (2.75, 67, .25), (3, 69, 1.),
             (4, 74, .5), (4.75, 72, .25), (5, 69, 1.), (6, 70, .5), (6.75, 72, .25), (7, 74, 1.)]
    for t, m, d in frase:
        p.poner(t*negra, d*negra+.1, _bronce(nota(m), d*negra), .3)
        p.poner(t*negra, d*negra+.1, _bronce(nota(m-(5 if m in (69, 74) else 3)), d*negra), .17)
    for m, a in ((62, .2), (66, .2), (69, .22), (74, .26)):
        p.poner(8*negra, 2.5, _bronce(nota(m), 2.2), a)
    parche = banda(90, 500)
    for t, a in ((0, .8), (4, .8), (7.5, .4), (7.75, .55), (8, 1.)):
        p.poner(t*negra, .7, lambda u: (sin(tau*(96-14*u)*u)+.5*parche())*exp(-5.5*u), .45*a)
    platillo = banda(3800, 9500)
    p.poner(7*negra, negra, lambda u: platillo()*(u/negra)**2, .12)
    p.poner(8*negra, 1.6, lambda u: platillo()*exp(-3*u), .16)
    p.pasar(paso_alto(260), paso_bajo(3600))
    zumbido = banda(900, 4200)
    p.poner(0, 6.3, lambda u: .012*sin(tau*50*u)+.012*zumbido())
    p.grabar('tele_cortina')


# ── El teléfono: la casilla de mensajes, la línea y el PH de Sarandí (celular.gd, llamadas.gd) ──


@sonido
def casilla_beep():
    # El pitido de la casilla antes del mensaje: un tono solo, por el auricular.
    linea = banda(300, 3400)
    grabar('casilla_beep', .5, lambda t: (sin(tau*1000*t)+.04*sin(tau*2000*t))*pulso(t-.03, .004, .42, .012) +
           .02*linea())


@sonido
def linea_muerta():
    # Cortaron: el tono de ocupado de la red, 425 Hz, tres décimas sí y dos no. Seis vueltas: se puede repetir.
    linea = banda(300, 3400)

    def tono(t):
        u = t % .5
        return (sin(tau*425*t)+.06*sin(tau*850*t))*pulso(u, .006, .3, .008)+.015*linea()
    grabar('linea_muerta', 3., tono)


@sonido
def portero():
    # El portero eléctrico: el parlantito de la calle abre con un chasquido, alguien habla desde arriba y no se
    # entiende nada, y corta. Dos frases cortas, de hombre.
    p = Pista(2.7)
    abierta = voz(lambda t: 118+16*sin(2.1*t)+9*sin(6.3*t)-6*t, [(620, 110, 1.6), (1250, 150, 1.)], .07)
    cerrada = voz(lambda t: 112+14*sin(1.7*t+1)+8*sin(5.1*t), [(420, 100, 1.6), (900, 140, .9), (2300, 200, .4)], .07)
    corneta = resonador(1500, 1.1)
    lata = resonador(2500, 2.4)
    sin_cuerpo = paso_alto(700)
    sin_pecho = paso_alto(700)
    linea = banda(500, 3200)
    silabas = [(.22, .16), (.4, .12), (.55, .2), (.8, .14), (1.3, .13), (1.46, .18), (1.68, .12), (1.83, .26)]

    def habla(t):
        boca = sum(pulso(t-i, .03, d, .05) for i, d in silabas)
        mezcla = .5+.5*sin(tau*2.3*t)
        # El micrófono de arriba satura.
        x = tanh(1.1*(abierta(t)*mezcla+cerrada(t)*(1-mezcla))*boca)
        # Por la corneta no pasa el cuerpo de la voz: queda la nariz.
        x = sin_pecho(sin_cuerpo(x))
        return corneta(x)+.6*lata(x)+.03*linea()*pulso(t, .01, 2.5, .02)
    p.poner(.06, 2.5, habla)
    for t in (.04, 2.56):
        p.poner(t, .06, chasquido(2000, 1.2, 380), .22)
        p.poner(t, .06, modos([(900, .14, 160)]))
    p.grabar('portero')


@sonido
def chicharra():
    # La chicharra de la puerta del pasillo: la armadura que vibra a 100 Hz contra el marco de chapa mientras
    # arriba aprietan el botón, y el pestillo que suelta.
    p = Pista(1.7)
    marco = resonador(900, .8)
    chapa = resonador(2400, 1.5)
    sin_zumbido = paso_alto(260)

    def vibra(u):
        x = sum(sin(tau*100*k*u)/k**.6 for k in range(1, 16, 2))*(1+.2*ruido())
        return sin_zumbido(marco(x)+.7*chapa(x))*pulso(u, .008, 1.25, .012)
    p.poner(.03, 1.25, vibra)
    p.poner(1.29, .35, modos([(180, 1., 30), (520, .6, 50), (1700, .3, 90)]), .8)
    p.poner(1.29, .06, chasquido(1500, 1., 300), .6)
    p.grabar('chicharra')


@sonido
def respiracion_telefono():
    # Alguien del otro lado que no habla: dos veces el aire contra el micrófono, por la banda angosta del
    # teléfono, sobre el soplido de la línea.
    p = Pista(4.2)
    boca = resonador(900, .9)
    nariz = resonador(1900, 1.2)
    golpe = banda(90, 320)
    linea = banda(300, 3400)

    def aire(t):
        toma = pulso(t-.25, .35, .95, .4)
        larga = pulso(t-1.75, .3, 1.7, .9)
        x = ruido()
        return boca(x)*(.55*toma+larga)+.5*nariz(x)*toma+1.4*golpe()*larga**3
    p.poner(0, 4.2, aire)
    p.pasar(paso_alto(320), paso_bajo(3300))
    p.poner(0, 4.2, lambda u: .012*linea())
    p.grabar('respiracion_telefono')


# ── Los dos celulares de tono polifónico: el de ella (cosas_nico.gd) y el de Julián (persecucion.gd) ──


def _parlantito(p):
    """El parlante de un celular con tapa: nada abajo de los 600 Hz y apenas roto cuando se juntan las voces."""
    p.pasar(paso_alto(600))
    tope = max(map(abs, p.m))
    p.m = [tanh(1.3*x/tope) for x in p.m]


@sonido
def alarma_cami():
    # La alarma del teléfono de ella, los jueves a las 22:50: un valsecito de campanitas en la mayor, a dos
    # voces, de los que traía de fábrica un celular con tapa. Cuatro segundos; se repite hasta que abren la tapa.
    # Nada que ver con el Nokio, que es una sola voz cuadrada.
    p = Pista(4.)
    paso = .2

    def campanita(f, dura):
        return lambda u: sin(tau*f*u+1.6*exp(-7*u)*sin(tau*2*f*u))*exp(-2.6*u)*pulso(u, .004, dura, .04)
    canto = [(0, 76, 1), (1, 81, 1), (2, 85, 1), (3, 83, 1), (4, 81, 2), (6, 78, 1), (7, 81, 1), (8, 86, 1),
             (9, 85, 1), (10, 83, 2), (12, 76, 1), (13, 80, 1), (14, 83, 1), (15, 88, 1), (16, 85, 1), (17, 81, 3)]
    bajo = [(0, 57, 2), (2, 64, 2), (4, 69, 2), (6, 62, 2), (8, 66, 2), (10, 69, 2), (12, 64, 2), (14, 68, 2),
            (16, 57, 2), (18, 64, 2)]
    for t, m, d in canto:
        p.poner(t*paso, d*paso+.25, campanita(nota(m), d*paso+.22))
    for t, m, d in bajo:
        p.poner(t*paso, d*paso+.1, campanita(nota(m), d*paso+.08), .5)
    _parlantito(p)
    p.apagar(.3)
    p.grabar('alarma_cami')


@sonido
def tono_julian():
    # El teléfono de Julián, que suena en lo oscuro: un arpegio de marimba en mi menor, apurado, dos llamadas
    # con el corte entre una y otra. Otro aparato, otro chip: no se confunde con la alarma de ella.
    p = Pista(3.5)
    paso = .12

    def marimba(f, dura):
        return lambda u: sin(tau*f*u+2.2*exp(-18*u)*sin(tau*3.5*f*u))*exp(-9*u)*pulso(u, .003, dura, .03)
    vuelta = [76, 79, 83, 88, 83, 79, 74, 78, 81, 86, 81, 78]
    for llamada in (0., 1.75):
        for i, m in enumerate(vuelta):
            p.poner(llamada+i*paso, .3, marimba(nota(m), .28))
        for i, m in enumerate((52, 52, 50, 50)):
            p.poner(llamada+i*3*paso, 3*paso, lambda u, f=nota(m): (1 if sin(tau*f*u) > 0 else -1) *
                    pulso(u, .004, 3*paso*.8, .03), .28)
    _parlantito(p)
    p.grabar('tono_julian')


# ── El monte, el claro y el tajamar (fondo.gd, tajamar.gd, perro.gd) ──


@sonido
def chapoteo():
    # Una pierna que entra al agua del tajamar y al barro de abajo: el golpe sordo, el agua que salta, las
    # burbujas y el barro que chupa al sacarla.
    p = Pista(1.1)
    p.poner(0, .3, lambda u: sin(tau*(95-60*u)*u)*exp(-18*u), .9)
    agua = resonador(1200, .7)
    p.poner(0, .5, lambda u: agua(ruido())*pulso(u, .012, .5, .42)**2)
    salpica = banda(2500, 7000)
    p.poner(.05, .45, lambda u: salpica()*pulso(u, .03, .45, .35)**2, .4)
    for _ in range(9):
        f = rng.uniform(380, 900)
        p.poner(rng.uniform(.1, .8), .08, lambda u, f=f: sin(tau*f*(1+3*u)*u)*exp(-45*u), rng.uniform(.12, .3))
    barro = resonador(340, 2.)
    p.poner(.5, .5, lambda u: barro(ruido())*pulso(u, .2, .5, .2), .8)
    p.grabar('chapoteo')


@sonido
def pala_tierra():
    # Una palada en tierra removida: la hoja entra raspando, suena apenas el acero y la tierra cae a un costado.
    p = Pista(1.4)
    hoja = resonador(2400, 1.1)
    piedritas = crujido(260, 3400, 1.4)
    p.poner(0, .3, lambda u: (hoja(ruido())+.5*piedritas())*pulso(u, .03, .3, .1))
    p.poner(.02, .4, modos([(1850, 1., 12), (3100, .6, 18)]), .1)
    p.poner(.05, .2, lambda u: sin(tau*110*u)*exp(-30*u), .7)
    terron = banda(300, 2500)
    grano = crujido(420, 1300, .8)
    p.poner(.55, .75, lambda u: (terron()*.5+grano())*pulso(u, .05, .75, .55)**1.5, .5)
    p.grabar('pala_tierra')


@sonido
def escarbar():
    # Un perro que escarba tierra blanda y no para: tres tandas de zarpazos con las dos manos, la tierra que
    # tira para atrás y el aire por la nariz entre una y otra.
    p = Pista(2.4)
    for tanda, cuantos in ((.05, 5), (.9, 4), (1.6, 5)):
        for i in range(cuantos):
            t = tanda+i*.135+rng.uniform(-.012, .012)
            una = resonador(rng.uniform(1300, 1800), .8)
            p.poner(t, .12, lambda u, f=una: f(ruido())*pulso(u, .012, .11, .06), rng.uniform(.7, 1.))
            tierra = crujido(500, 2100, .9)
            p.poner(t+.06, .2, lambda u, f=tierra: f()*exp(-14*u), .3)
    hocico = banda(600, 2600)
    for t in (.74, 1.45):
        p.poner(t, .14, lambda u: hocico()*pulso(u, .03, .14, .05), .22)
    p.grabar('escarbar')


# ── Lo que deja Julián: el sobre, el golpe en la ventanilla, las cubiertas y el flash ──


@sonido
def sobre_papel():
    # El sobre del laboratorio: se levanta la solapa, cruje el papel y las copias salen una contra otra.
    p = Pista(1.2)
    papel = crujido(340, 3600, .9)
    fino = crujido(220, 6500, 1.2)
    p.poner(0, .45, lambda u: (papel()+.6*fino())*pulso(u, .03, .45, .15))
    brillo = banda(2500, 8000)
    p.poner(.52, .55, lambda u: (brillo()*.35+.3*papel())*pulso(u, .08, .55, .2)**1.4, .9)
    p.poner(1.02, .1, chasquido(1700, 1., 160), .35)
    p.grabar('sobre_papel')


@sonido
def golpe_ventanilla():
    # Un nudillo en el vidrio de la ventanilla. Uno solo.
    p = Pista(.4)
    p.poner(.01, .35, modos([(430, .9, 45), (1650, .8, 70), (2380, .5, 90), (3900, .3, 130)]))
    p.poner(.01, .2, lambda u: sin(tau*140*u)*exp(-60*u), .8)
    p.poner(.01, .03, chasquido(2500, 2., 800), .8)
    p.grabar('golpe_ventanilla')


@sonido
def cubiertas_siseo():
    # Un tajo en el costado de una cubierta: la hoja entra y el aire sale largo, cada vez más grave, hasta que
    # la goma aletea y queda en la llanta.
    p = Pista(5.6)
    p.poner(0, .08, chasquido(900, 1.5, 150), .8)
    fino = resonador(5200, 1.1)
    grueso = resonador(2500, 1.)

    def aire(u):
        x = ruido()
        baja = min(1, u/4.2)
        aleteo = 1-.6*pulso(u-4.3, .3, 1.2, .1)*(.5+.5*sin(tau*13*u))
        return (fino(x)*(1-baja)+1.3*grueso(x)*baja)*exp(-.5*u)*(1+.12*sin(tau*31*u)*baja)*aleteo
    p.poner(.03, 5.57, lambda u: aire(u)*pulso(u, .02, 5.57, .7))
    p.grabar('cubiertas_siseo')


@sonido
def flash_camara():
    # La réflex del padre, con flash: el espejo que salta, el fogonazo, la cortina que cierra y el capacitor
    # que vuelve a cargar con un silbido que sube.
    p = Pista(1.5)
    cuerpo = [(650, 1., 60), (1500, .7, 80), (3200, .4, 120)]
    p.poner(0, .15, modos(cuerpo))
    p.poner(0, .05, chasquido(2400, 1., 350), .9)
    p.poner(.012, .02, lambda u: ruido()*exp(-500*u), .7)
    p.poner(.05, .15, modos(cuerpo), .5)
    p.poner(.05, .05, chasquido(3000, 1.2, 420), .5)
    fase = 0.

    def capacitor(u):
        nonlocal fase
        fase += tau*(7800-5300*exp(-3.2*u))/HZ
        return sin(fase)*pulso(u, .08, 1.3, .5)
    p.poner(.12, 1.3, capacitor, .07)
    p.grabar('flash_camara')


# ── Las trancas de la persecución: tranquera, alambre, candado, cadena, cerradura, vidrio y puerta ──


@sonido
def tranquera_pasador():
    # El pasador de la tranquerita: se levanta la manija, el hierro corre a los tirones por las grampas y pega
    # en el tope. La madera tiembla.
    p = Pista(1.1)
    p.poner(0, .08, modos([(900, 1., 120), (2100, .6, 180)]), .4)
    hierro = resonador(1700, 3.)
    agudo = resonador(3300, 4.)

    def corre(u):
        x = ruido()
        return (hierro(x)+.6*agudo(x))*(.35+.65*((38*u) % 1))*pulso(u, .03, .44, .03)
    p.poner(.08, .44, corre, .7)
    p.poner(.52, .4, modos([(320, 1., 30), (760, .7, 40), (1900, .5, 60), (3100, .3, 90)]))
    p.poner(.52, .06, chasquido(1400, 1., 300), .8)
    p.poner(.56, .5, modos([(140, 1., 18), (260, .6, 22)]), .45)
    p.grabar('tranquera_pasador')


@sonido
def alambre():
    # La vuelta de alambre que ata la tranquerita al poste: chilla al desenroscarla, se suelta con un latigazo
    # y queda vibrando.
    p = Pista(1.7)
    for t, f0, f1, d in ((.08, 1900, 2300, .2), (.42, 2500, 2100, .16), (.74, 1700, 2600, .26), (1.08, 2800, 2400, .1)):
        fase = [0.]
        aspero = banda(1500, 5000)

        def chillido(u, f0=f0, f1=f1, d=d, fase=fase, aspero=aspero):
            fase[0] += tau*(f0+(f1-f0)*u/d)/HZ
            return (sin(fase[0])+.4*sin(2*fase[0]))*(.8+.3*aspero())*pulso(u, .015, d, .03)
        p.poner(t, d, chillido, .35)
    fase_cuerda = [0.]

    def latigazo(u):
        fase_cuerda[0] += tau*(196+40*exp(-18*u))/HZ
        f = fase_cuerda[0]
        return sin(f)*exp(-6*u)+.6*sin(2*f)*exp(-8*u)+.4*sin(3.01*f)*exp(-10*u)+.2*sin(6.02*f)*exp(-14*u)
    p.poner(1.22, .48, latigazo, .8)
    p.poner(1.22, .04, chasquido(2600, 1.5, 500), .6)
    p.grabar('alambre')


def _eslabon(grave=1.):
    """Un hierro chico contra otro: tres parciales al azar, secos."""
    return modos([(rng.uniform(1700, 2600)*grave, 1., rng.uniform(45, 80)),
                  (rng.uniform(3000, 4200)*grave, .6, rng.uniform(60, 110)),
                  (rng.uniform(4600, 6200)*grave, .35, rng.uniform(90, 150))])


@sonido
def candado():
    # Un candado que cuelga: golpea dos veces contra la aldaba al agarrarlo, el arco salta con el resorte y el
    # cuerpo cae contra el hierro.
    p = Pista(.9)
    for t, a in ((0, .5), (.12, .35)):
        p.poner(t, .12, _eslabon(), a)
        p.poner(t, .12, modos([(800, .5, 50)]), a)
    p.poner(.4, .2, modos([(1200, 1., 90), (2700, .7, 110), (4300, .3, 160)]))
    p.poner(.4, .04, chasquido(2200, 1., 420), .9)
    p.poner(.47, .12, modos([(1900, .5, 140), (3600, .3, 180)]), .6)
    p.poner(.7, .2, modos([(520, 1., 40), (1400, .6, 60), (2900, .3, 90)]), .55)
    p.grabar('candado')


@sonido
def cadena():
    # La cadena de la pasarela: los eslabones corren por el caño, golpean el hierro grueso y quedan tirantes.
    # No abre.
    p = Pista(1.9)
    t = .02
    while t < 1.4:
        p.poner(t, .1, _eslabon(), rng.uniform(.25, .7))
        t += rng.uniform(.025, .11)
    caño = [(420, 1., 16), (950, .6, 24), (2150, .3, 40)]
    for t, a in ((.18, .5), (.71, .6)):
        p.poner(t, .4, modos(caño), a)
    p.poner(1.45, .45, modos(caño))
    p.poner(1.45, .1, _eslabon(.8), .9)
    p.poner(1.45, .05, chasquido(1200, 1., 300), .7)
    p.grabar('cadena')


@sonido
def cerradura_dura():
    # La cerradura del depósito, que no quiere: la llave entra, gira raspando y se traba, y a la segunda el
    # pestillo corre de golpe. Dos segundos: la acción sostenida lo repite mientras dure.
    p = Pista(2.1)
    for t, a in ((0, .5), (.07, .35)):
        p.poner(t, .05, chasquido(3200, 2.5, 500), a)
        p.poner(t, .06, modos([(2400, .4, 200)]), a)

    def gira(dura, fuerza):
        tambor = resonador(900, 2.5)
        diente = resonador(2600, 3.)

        def onda(u):
            x = ruido()
            salto = .3+.7*((22*u*(1+.4*u/dura)) % 1)
            queja = sin(tau*(600-80*u/dura)*u)*(.5+.5*ruido())
            return (tambor(x)+.4*diente(x)+.18*queja)*salto*pulso(u, .04, dura, .03)
        return lambda u: fuerza*onda(u)
    p.poner(.25, .65, gira(.65, .6))
    p.poner(.92, .3, modos([(260, 1., 35), (700, .5, 55)]), .5)
    p.poner(1.15, .48, gira(.48, .85))
    p.poner(1.65, .4, modos([(210, 1., 25), (540, .7, 35), (1300, .4, 60)]))
    p.poner(1.65, .06, chasquido(1100, 1., 260), .8)
    p.grabar('cerradura_dura')


@sonido
def vidrio_bajo():
    # El paño de abajo de la puerta del frente, chico: se parte de un golpe y los pedazos caen en la baldosa.
    p = Pista(1.4)
    quiebre = banda(2000, 9000)
    p.poner(0, .1, lambda u: quiebre()*exp(-110*u))
    p.poner(0, .3, modos([(2300, .7, 50), (3700, .5, 60), (5200, .4, 80)]), .7)
    p.poner(0, .15, lambda u: sin(tau*170*u)*exp(-55*u), .5)
    t = .07
    while t < 1.2:
        chico = rng.random() < .7
        f = rng.uniform(2800, 7500) if chico else rng.uniform(1200, 2000)
        caida = rng.uniform(60, 150)
        a = rng.uniform(.15, .5)*exp(-1.6*t)*(1. if chico else 1.5)
        p.poner(t, .12, modos([(f, 1., caida), (f*1.47, .5, caida*1.3)]), a)
        p.poner(t, .015, chasquido(4200, 1., 900), a*.8)
        t += rng.uniform(.01, .05)*exp(2.4*t)
    p.grabar('vidrio_bajo')


@sonido
def puerta_cede():
    # La puerta de adentro del depósito: el marco se astilla alrededor de la cerradura, la hoja pega contra la
    # pared y el pestillo cae al piso. Se oye en negro: no se ve.
    p = Pista(1.3)
    p.poner(0, .5, lambda u: (sin(tau*70*u)+.6*sin(tau*118*u))*exp(-14*u))
    for t, a in ((0, 1.), (.03, .7), (.07, .5)):
        p.poner(t, .06, chasquido(1400, 1.2, 150), a)
    rajadura = resonador(700, 2.)
    p.poner(.02, .2, lambda u: rajadura(ruido())*(.5+.5*((60*u) % 1))*pulso(u, .01, .2, .12), .8)
    p.poner(.12, .2, modos([(2600, 1., 40), (4100, .6, 60)]), .2)
    hoja = banda(120, 600)
    p.poner(.55, .5, lambda u: (sin(tau*90*u)+.5*hoja())*exp(-20*u), .7)
    p.poner(.57, .2, modos([(330, 1., 40), (1250, .4, 80)]), .3)
    for t, a in ((.45, .3), (.62, .2), (.7, .1)):
        p.poner(t, .1, modos([(2900, 1., 90), (4700, .6, 130)]), a)
    p.grabar('puerta_cede')


# ── El paredón: el forcejeo, el golpe que no se ve y lo que se le escapa a Julián (persecucion.gd, finales.gd) ──


@sonido
def forcejeo():
    # Dos hombres agarrados de la ropa: la campera que tira, los pies que buscan el piso y el aire corto por la
    # boca. Sin golpes.
    p = Pista(2.8)
    tela = banda(900, 5200)
    lona = banda(350, 1600)
    for t, d, a in ((.05, .32, .8), (.5, .2, .6), (.92, .42, 1.), (1.52, .25, .7), (1.98, .36, .9), (2.45, .22, .5)):
        p.poner(t, d, lambda u, d=d: (tela()+.6*lona())*pulso(u, d*.3, d, d*.5)*(.7+.3*sin(tau*17*u)), a*.6)
    suelo = banda(150, 700)
    for t in (.3, 1.2, 2.2):
        p.poner(t, .25, lambda u: suelo()*pulso(u, .03, .25, .15), .5)
    boca = resonador(1000, .9)
    pecho = resonador(480, 1.2)
    for t, d in ((.62, .28), (1.7, .34), (2.5, .22)):
        p.poner(t, d, lambda u, d=d: (boca(ruido())+.6*pecho(ruido()))*pulso(u, .04, d, d*.6), .45)
    p.grabar('forcejeo')


@sonido
def golpe_seco():
    # Un golpe con la linterna. Se oye, no se ve: sordo, corto, con las pilas que se corren adentro del tubo.
    # Nada más.
    p = Pista(.55)
    p.poner(.01, .4, lambda u: sin(tau*(85-25*u)*u)*exp(-28*u))
    sordo = banda(150, 650)
    p.poner(.01, .2, lambda u: sordo()*exp(-70*u), .6)
    p.poner(.01, .15, modos([(380, .35, 70), (910, .2, 100)]))
    p.poner(.07, .06, modos([(2400, .12, 200)]))
    p.grabar('golpe_seco')


@sonido
def sollozo():
    # Un aire que se le escapa a un hombre sin querer: se le corta dos veces en la garganta y sale largo,
    # temblando. No llega a ser llanto.
    p = Pista(1.4)
    garganta = voz(lambda t: 150-28*t, [(550, 120, 1.4), (1100, 160, .6)], .2)
    boca = resonador(700, 1.)
    paladar = resonador(1500, 1.5)

    def aire(t):
        corte = pulso(t-.05, .03, .17, .06)+.8*pulso(t-.3, .03, .2, .08)
        largo = pulso(t-.6, .1, .72, .5)*(.75+.25*sin(tau*9*t))
        x = ruido()
        return (boca(x)+.5*paladar(x))*(.6*corte+largo)+.1*garganta(t)*corte
    p.poner(0, 1.4, aire)
    p.grabar('sollozo')


# ── El sábado ──


@sonido
def viento_norte():
    # Lazo. Viento norte de noviembre, seco y parejo, con tierra en el aire: un fondo grave que empuja, las
    # rachas en los álamos y el polvo fino arriba. Sin silbidos: los de la tormenta son de clima.gd.
    largo = 6.
    fondo = banda(60, 260)
    medio = resonador(520, .6)
    hojas = resonador(1500, .8)
    polvo = banda(2600, 7000)

    def sopla(t):
        a = tau*t/largo
        racha = (.6+.25*sin(a+.6)+.15*sin(3*a+2.1))**2
        fina = (.5+.3*sin(2*a+4.)+.2*sin(5*a+1.))**2
        x = ruido()
        return 1.6*fondo()*(.75+.25*sin(a+3.))+medio(x)*racha+.3*hojas(x)*racha*fina+.09*polvo()*fina
    grabar('viento_norte', largo+COSTURA, sopla, True)


# ── El pip marcador de audio.gd: lo que suena en lugar de un sonido que todavía no existe ──


@sonido
def marcador():
    # Un pip corto y agudo, limpio, que no se parece a nada del juego. Si se oye, falta un sonido.
    grabar('marcador', .1, lambda t: sin(tau*3520*t)*pulso(t, .002, .09, .02))


if __name__ == '__main__':
    pedidos = sys.argv[1:] or list(SONIDOS)
    for nombre in pedidos:
        rng.seed('4.0 '+nombre)
        SONIDOS[nombre]()
