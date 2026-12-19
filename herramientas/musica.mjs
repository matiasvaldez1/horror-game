// Música de «Ahora no» (4.0). Todo sintetizado acá, sin muestras ni paquetes: node herramientas/musica.mjs
// Con --analizar no escribe nada: mide lo que hay en juego/musica (duración, RMS, nivel con peso A, pico, bandas y
// el punto de bucle).
// PCM de 16 bits, mono, 22050 Hz, como el resto de los sonidos. La dirige juego/musica.gd.
//
// Capas verticales: las de un mismo grupo miden lo mismo en muestras, comparten tempo y son circulares (lo que
// sale por el final entra por el principio), así que se suman y se quitan sin que se corran ni hagan clic.
import { writeFileSync, mkdirSync, readFileSync, existsSync } from 'node:fs'

const dir = new URL('../juego/musica/', import.meta.url)
const HZ = 22050, TAU = Math.PI * 2

// Tensión: 72 por minuto, 32 pulsos. Persecución: 135 por minuto, 16 compases de cuatro.
// Los dos tempos dan un pulso entero en muestras: nada se redondea.
const T_PULSO = 18375, T_N = T_PULSO * 32
const P_PULSO = 9800, P_SEMI = P_PULSO / 4, P_COMPAS = P_PULSO * 4, P_N = P_PULSO * 64
export const GRUPOS = {
  tension: { muestras: T_N, pulso: T_PULSO, capas: ['tension_grave', 'tension_pulso', 'tension_aguda', 'tension_latido'] },
  persecucion: {
    muestras: P_N, pulso: P_PULSO,
    capas: ['persecucion_pulso', 'persecucion_aire', 'persecucion_tic', 'persecucion_percusion', 'persecucion_ostinato']
  }
}
export const PIEZAS = ['pieza_corte_luz', 'pieza_captura', 'pieza_final_entregarse', 'pieza_final_huir']

let semilla = 1
const azar = () => ((semilla = Math.imul(1664525, semilla) + 1013904223 >>> 0) / 4294967296)
const entre = (a, b) => a + (b - a) * azar()
const seg = t => Math.round(t * HZ)

function pista(muestras, circular) { return { x: new Float64Array(muestras), circular } }

// Suma fn(t) desde la muestra `en`. En una pista circular la cola da la vuelta.
function sumar(p, en, largo, fn) {
  const n = p.x.length
  for (let i = 0; i < largo; i++) {
    let k = en + i
    if (p.circular) k = ((k % n) + n) % n
    else if (k >= n) break
    else if (k < 0) continue
    p.x[k] += fn(i / HZ, i)
  }
}

function bicuad(tipo, f, q) {
  const w = TAU * f / HZ, c = Math.cos(w), a = Math.sin(w) / (2 * q)
  let b
  if (tipo === 'bajos') b = [(1 - c) / 2, 1 - c, (1 - c) / 2]
  else if (tipo === 'altos') b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]
  else b = [a, 0, -a]
  return [b[0] / (1 + a), b[1] / (1 + a), b[2] / (1 + a), -2 * c / (1 + a), (1 - a) / (1 + a)]
}

// Filtros en cascada. Circular: dos pasadas y queda la segunda, con el estado que ya dio la vuelta entera.
function filtrar(x, filtros, circular = false) {
  let y = x
  for (const [b0, b1, b2, a1, a2] of filtros) {
    const z = new Float64Array(y.length)
    let x1 = 0, x2 = 0, y1 = 0, y2 = 0
    for (let pasada = circular ? 0 : 1; pasada < 2; pasada++)
      for (let i = 0; i < y.length; i++) {
        const v = b0 * y[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2 = x1; x1 = y[i]; y2 = y1; y1 = v; z[i] = v
      }
    y = z
  }
  return y
}

function blanco(n) {
  const x = new Float64Array(n)
  for (let i = 0; i < n; i++) x[i] = azar() * 2 - 1
  return x
}

// Ruido filtrado de `dur` segundos, para los golpes: se genera una vez y se reparte.
function rafaga(dur, filtros) { return filtrar(blanco(seg(dur)), filtros) }

// Vueltas enteras que caben en el bucle para una frecuencia: lo que cierra sin salto.
const vueltas = (f, n) => Math.round(f * n / HZ)

// Onda de pulso de banda limitada: armónicos hasta `tope` Hz, con el ancho `ancho` del ciclo. Arranca en cero.
function onda_pulso(f, t, tope, ancho = .25) {
  let s = 0
  for (let k = 1; k * f <= tope; k++) s += Math.sin(k * Math.PI * ancho) / k * Math.sin(TAU * k * f * t)
  return s * 2 / Math.PI
}

// ---------------------------------------------------------------- Tensión

// Un grave que casi no se oye: dos senos que baten despacio, su quinta, y aire muy bajo. Por debajo de 60 Hz el
// oído casi no escucha y un parlante chico no suena: lo que lo deja existir son los armónicos de 110 a 220 Hz,
// que se hinchan y se van cada uno por su cuenta (un zumbido de transformador, lejos).
function tension_grave() {
  semilla = 4001
  const p = pista(T_N, true), v = f => vueltas(f, T_N)
  const parciales = [[36.7, .16, 0], [37.0, .14, 1.1], [55.1, .22, 2.3], [55.4, .18, .4], [73.4, .22, .9],
    [110.3, .3, 1.7], [147.1, .22, 2.9], [183.8, .14, .6], [220.4, .09, 2.1]]
  const fondo = filtrar(blanco(T_N), [bicuad('bajos', 70, .8), bicuad('bajos', 95, .7)], true)
  for (let i = 0; i < T_N; i++) {
    const u = i / T_N
    let s = 0
    for (const [f, a, fase] of parciales) {
      const hincha = f > 100 ? .5 + .5 * Math.sin(TAU * 3 * u + fase) : f > 50 ? 1 + .3 * Math.sin(TAU * 2 * u + fase) : 1
      s += a * hincha * Math.sin(TAU * v(f) * u + fase)
    }
    p.x[i] = s + .9 * fondo[i] * (1 + .4 * Math.sin(TAU * 5 * u + 1))
  }
  return p
}

// Un pulso lento, cada dos tiempos: un zumbido sordo que se hincha y se va. Máquina, no corazón.
function tension_pulso() {
  semilla = 4002
  const p = pista(T_N, true)
  const soplo = rafaga(.7, [bicuad('banda', 180, 1.5), bicuad('bajos', 420, .7)])
  for (let k = 0; k < 16; k++) {
    const amp = [1, .78, .9, .7][k % 4] * entre(.92, 1.06)
    sumar(p, k * 2 * T_PULSO, seg(2.6), (t, i) => {
      const env = (1 - Math.exp(-t / .05)) * Math.exp(-t / .5)
      // Baja un pelo mientras suena: 49 → 47 Hz.
      const fase = TAU * (47 * t + 2 * .35 * (1 - Math.exp(-t / .35)))
      // Los armónicos de 140 a 380 Hz son el zumbido: sin ellos el pulso queda debajo de lo que se oye.
      let s = .4 * Math.sin(fase) + .5 * Math.sin(2 * fase + .5 * Math.sin(fase))
      for (let h = 3; h <= 8; h++) s += 1.1 / h * Math.exp(-h / 4.5) * Math.sin(h * fase)
      return amp * (env * s + (i < soplo.length ? .5 * soplo[i] * Math.exp(-t / .12) : 0))
    })
  }
  return p
}

// Una textura aguda inestable: senos finos sin relación armónica que parpadean como un tubo que falla.
// Dos de ellos están pegados y raspan. Sin vibrato ni armónicos apilados: no tiene que parecer una cuerda.
function tension_aguda() {
  semilla = 4003
  const p = pista(T_N, true)
  const CELDAS = 768
  const siseo = filtrar(blanco(T_N), [bicuad('banda', 6600, 3), bicuad('altos', 4200, .7)], true)
  const puertas = []
  for (const f of [4310, 4873, 5527, 5563, 6143, 6890, 7411]) {
    // Telégrafo al azar: prendido casi siempre, con apagones de dos o tres celdas (unos 35 ms cada una).
    const puerta = new Float64Array(T_N)
    let prendido = true
    const celdas = []
    for (let c = 0; c < CELDAS; c++) {
      if (azar() < (prendido ? .16 : .55)) prendido = !prendido
      celdas.push(prendido ? 1 : .08)
    }
    for (let i = 0; i < T_N; i++) puerta[i] = celdas[Math.floor(i / T_N * CELDAS)]
    const suave = filtrar(puerta, [bicuad('bajos', 60, .6)], true)
    puertas.push(suave)
    const lento = Math.round(entre(3, 9)), tiembla = Math.round(entre(130, 190)), hincha = Math.round(entre(2, 6))
    const fase0 = entre(0, TAU), fase1 = entre(0, TAU), prof = entre(2, 6), fino = entre(.15, .5)
    const amp = entre(.5, 1) * 5000 / f
    for (let i = 0; i < T_N; i++) {
      const u = i / T_N
      const env = ((1 + Math.sin(TAU * hincha * u + fase1)) / 2) ** 2
      const fase = TAU * vueltas(f, T_N) * u + prof * Math.sin(TAU * lento * u + fase0) + fino * Math.sin(TAU * tiembla * u + fase1)
      p.x[i] += amp * env * suave[i] * Math.sin(fase)
    }
  }
  for (let i = 0; i < T_N; i++) p.x[i] += .5 * siseo[i] * puertas[0][i] * (.5 + .5 * Math.sin(TAU * 4 * i / T_N + 2))
  return p
}

function golpe_pecho(p, en, amp, f0, f1, sordo) {
  sumar(p, en, seg(.42), (t, i) => {
    const env = (1 - Math.exp(-t / .006)) * Math.exp(-t / .085)
    const fase = TAU * (f1 * t + (f0 - f1) * .04 * (1 - Math.exp(-t / .04)))
    // El segundo armónico y un nudillo a 150 Hz, para que exista en parlantes chicos.
    return amp * (env * (.5 * Math.sin(fase) + .6 * Math.sin(2 * fase + .6) + .5 * Math.sin(TAU * 150 * t) * Math.exp(-t / .04))
      + (i < sordo.length ? .6 * sordo[i] * Math.exp(-t / .05) : 0))
  })
}

// Un latido: dos golpes sordos por pulso. Es la última capa que entra.
function tension_latido() {
  semilla = 4004
  const p = pista(T_N, true)
  const sordo = rafaga(.3, [bicuad('bajos', 95, .8), bicuad('bajos', 140, .7)])
  for (let k = 0; k < 32; k++) {
    const amp = entre(.9, 1.05)
    golpe_pecho(p, k * T_PULSO, amp, 62, 40, sordo)
    golpe_pecho(p, k * T_PULSO + seg(.3), .58 * amp, 54, 36, sordo)
  }
  return p
}

// ---------------------------------------------------------------- Persecución

// Recorre: un golpe grave por compás, casi nada.
function persecucion_pulso() {
  semilla = 5001
  const p = pista(P_N, true)
  const golpe = (en, amp) => sumar(p, en, seg(1.9), t => {
    const env = (1 - Math.exp(-t / .012)) * Math.exp(-t / .42)
    const fase = TAU * (41 * t + 7 * .09 * (1 - Math.exp(-t / .09)))
    return amp * env * (.5 * Math.sin(fase) + .5 * Math.sin(2 * fase) + .3 * Math.sin(3 * fase) + .14 * Math.sin(4 * fase) + .07 * Math.sin(5 * fase))
  })
  for (let c = 0; c < 16; c++) {
    golpe(c * P_COMPAS, entre(.92, 1.04))
    // Un eco flojo antes del compás siguiente, cada cuatro.
    if (c % 4 === 2) golpe(c * P_COMPAS + 10 * P_SEMI, .42)
    if (c % 8 === 7) golpe(c * P_COMPAS + 14 * P_SEMI, .5)
  }
  return p
}

// Recorre: aire. Un caño hueco abajo y un siseo arriba; entre 500 Hz y 4 kHz queda vacío para la respiración.
function persecucion_aire() {
  semilla = 5002
  const p = pista(P_N, true)
  const bajo = filtrar(blanco(P_N), [bicuad('banda', 170, 2.5), bicuad('bajos', 330, .7), bicuad('bajos', 420, .7)], true)
  const medio = filtrar(blanco(P_N), [bicuad('banda', 262, 4), bicuad('bajos', 400, .7), bicuad('bajos', 450, .7)], true)
  const siseo = filtrar(blanco(P_N), [bicuad('banda', 8200, 1.4), bicuad('altos', 6000, .7), bicuad('altos', 5600, .7)], true)
  for (let i = 0; i < P_N; i++) {
    const u = i / P_N
    p.x[i] = bajo[i] * (.55 + .45 * Math.sin(TAU * 3 * u + .7))
      + .5 * medio[i] * (.5 + .5 * Math.sin(TAU * 5 * u + 2.1))
      + .05 * siseo[i] * (.5 + .5 * Math.sin(TAU * 7 * u + 4))
  }
  return p
}

// Sospecha: un tic seco que no se deja contar. Cae en la grilla de semicorcheas, pero a distancias que no se repiten.
// Una sola altura, que se corre un pelo de un tic a otro: con dos notas a un intervalo limpio se armaba una melodía.
function persecucion_tic() {
  semilla = 5003
  const p = pista(P_N, true)
  const chasquido = rafaga(.004, [bicuad('altos', 3000, .7)])
  const tic = (en, amp, f) => sumar(p, en, seg(.09), (t, i) => amp * (
    Math.sin(TAU * f * t) * Math.exp(-t / .011) + .5 * Math.sin(TAU * f * 1.51 * t) * Math.exp(-t / .006)
    + .3 * Math.sin(TAU * 310 * t) * Math.exp(-t / .02) + (i < chasquido.length ? .8 * chasquido[i] : 0)))
  const DISTANCIAS = [5, 7, 9, 6, 11, 4, 8, 13]
  let paso = 0, anterior = -1
  while (paso < 252) {
    tic(paso * P_SEMI, entre(.75, 1), azar() < .6 ? 2132 : 1988)
    // A veces tartamudea: un segundo tic, más flojo, media semicorchea después.
    if (azar() < .22) tic(paso * P_SEMI + P_SEMI / 2, .45, 1988)
    let d
    do d = DISTANCIAS[Math.floor(azar() * DISTANCIAS.length)]; while (d === anterior)
    anterior = d
    paso += d
  }
  return p
}

// Persigue: percusión seca. Bombo corto, tom, un chasquido de ruido y una lata. En 3+3+2, sin redobles de orquesta.
// El chasquido va muy bajo: arriba de 5 kHz están los pasos en el ripio.
function persecucion_percusion() {
  semilla = 5004
  const p = pista(P_N, true)
  const clic = rafaga(.02, [bicuad('bajos', 900, .7)])
  const cuerpo = rafaga(.12, [bicuad('banda', 240, 2), bicuad('bajos', 500, .7)])
  const aire = rafaga(.06, [bicuad('altos', 6000, .7), bicuad('altos', 5200, .7)])
  const chapa = rafaga(.05, [bicuad('banda', 620, 1.5)])
  const bombo = (en, amp) => sumar(p, en, seg(.3), (t, i) => {
    const fase = TAU * (46 * t + 54 * .03 * (1 - Math.exp(-t / .03)))
    return amp * ((1 - Math.exp(-t / .002)) * Math.exp(-t / .07) * (.7 * Math.sin(fase) + .6 * Math.sin(2 * fase))
      + (i < clic.length ? .35 * clic[i] * Math.exp(-t / .004) : 0))
  })
  const tom = (en, amp, f = 118) => sumar(p, en, seg(.26), (t, i) => .8 * amp * (
    Math.exp(-t / .06) * Math.sin(TAU * (f * t + .25 * f * .02 * (1 - Math.exp(-t / .02))))
    + (i < cuerpo.length ? .3 * cuerpo[i] * Math.exp(-t / .03) : 0)))
  const chk = (en, amp) => sumar(p, en, aire.length, (t, i) => .17 * amp * aire[i] * Math.exp(-t / .012))
  const lata = (en, amp) => sumar(p, en, seg(.2), (t, i) => .35 * amp * (
    [397, 583, 847, 1130].reduce((s, f, k) => s + Math.sin(TAU * f * t) * Math.exp(-t / (.04 - .007 * k)) / (k + 1), 0)
    + (i < chapa.length ? .5 * chapa[i] * Math.exp(-t / .01) : 0)))
  const COMPASES = {
    a: { bombo: [0, 3, 6, 10], tom: [[12, .7], [14, .5]], chk: [2, 5, 8, 11, 13], lata: [] },
    b: { bombo: [0, 3, 6, 9], tom: [[11, .6], [12, .8], [14, .6]], chk: [2, 5, 8, 15], lata: [4] },
    c: { bombo: [0, 3, 6], tom: [[8, .5], [9, .6], [10, .7], [11, .8], [12, .9], [13, .7], [14, 1], [15, .8]], chk: [2, 5], lata: [12] }
  }
  const ORDEN = 'aaba' + 'abac' + 'aaba' + 'babc'
  for (let c = 0; c < 16; c++) {
    const compas = COMPASES[ORDEN[c]], en = c * P_COMPAS
    for (const s of compas.bombo) bombo(en + s * P_SEMI, (s === 0 ? 1 : .8) * entre(.9, 1.05))
    for (const [s, a] of compas.tom) tom(en + s * P_SEMI, a * entre(.9, 1.05), s % 2 ? 104 : 126)
    for (const s of compas.chk) chk(en + s * P_SEMI, entre(.6, 1))
    for (const s of compas.lata) lata(en + s * P_SEMI, entre(.85, 1))
  }
  return p
}

// Persigue: un ostinato apurado en semicorcheas. Una nota pedal y un color por grupo (3+3+2), siempre a un
// semitono o a un tritono: empuja y no canta. Cada cuatro compases se queda sin aire medio compás.
// Los armónicos se cortan en 520 Hz: de ahí para arriba es de la respiración de Nico y de los pasos.
function persecucion_ostinato() {
  semilla = 5005
  const p = pista(P_N, true)
  const MI = 82.41, FA = 87.31, SIB = 58.27, SOL = 98.0
  const nota = (en, f, acento) => sumar(p, en, seg(.1), t => (acento ? 1 : .55)
    * (1 - Math.exp(-t / .003)) * Math.exp(-t / (acento ? .06 : .035)) * onda_pulso(f, t, acento ? 520 : 420))
  const GRUPOS_DE = [0, 3, 6, 8, 11, 14]
  const COLORES = { a: [MI, FA, SIB, MI, FA, SOL], b: [MI, FA, MI, SIB, FA, MI], c: [MI, FA, SIB, MI, 0, 0] }
  const ORDEN = 'aaba' + 'abac' + 'aaba' + 'babc'
  for (let c = 0; c < 16; c++) {
    const colores = COLORES[ORDEN[c]]
    for (let s = 0; s < 16; s++) {
      let g = 0
      while (g < 5 && GRUPOS_DE[g + 1] <= s) g++
      if (!colores[g]) continue
      const acento = GRUPOS_DE[g] === s
      nota(c * P_COMPAS + s * P_SEMI, acento ? colores[g] : MI, acento)
    }
  }
  return p
}

// ---------------------------------------------------------------- Piezas de una vez

const sube = (t, dur) => t >= dur ? 1 : .5 - .5 * Math.cos(Math.PI * t / dur)
const baja = (t, desde, hasta) => t <= desde ? 1 : t >= hasta ? 0 : .5 + .5 * Math.cos(Math.PI * (t - desde) / (hasta - desde))

// El corte de luz: algo que se descarga hacia abajo y, cuando ya no queda nada, un pitido fino que tarda en irse.
// Empieza con el corte, no antes, y no tiene golpe.
function pieza_corte_luz() {
  semilla = 6001
  const d = 12, p = pista(seg(d), false)
  const fondo = filtrar(blanco(seg(d)), [bicuad('bajos', 120, .8), bicuad('bajos', 160, .7)])
  let prendido = true, puerta = 1
  sumar(p, 0, seg(d), (t, i) => {
    // 78 → 34 Hz: la fase es la integral de la frecuencia.
    const fase = TAU * (34 * t + 44 * .9 * (1 - Math.exp(-t / .9)))
    const grave = sube(t, .12) * Math.exp(-t / 2.2)
      * (.6 * Math.sin(fase) + .6 * Math.sin(2 * fase) + .35 * Math.sin(3 * fase) + .18 * Math.sin(4 * fase))
    // El pitido parpadea el primer segundo y medio y después queda fijo, apagándose.
    if (i % 620 === 0 && azar() < (t < 1.6 ? .3 : 0)) prendido = !prendido
    if (t >= 1.6) prendido = true
    puerta += ((prendido ? 1 : .1) - puerta) * .01
    const fino = sube(Math.max(0, t - .35), 1.4) * Math.exp(-Math.max(0, t - 1.5) / 3.2) * puerta
      * (Math.sin(TAU * 6272 * t) + .8 * Math.sin(TAU * 6290 * t + 1) + .3 * Math.sin(TAU * 4705 * t))
    return (grave + .028 * fino + .5 * fondo[i] * sube(t, 1) * Math.exp(-t / 4)) * baja(t, d - 2.5, d)
  })
  return p
}

// La captura: llegó al lugar. Dos graves a un semitono que baten, quietos, y arriba un hilo que parpadea.
// Entra despacio (no es un golpe) y se va sin cerrar.
function pieza_captura() {
  semilla = 6002
  const d = 21, p = pista(seg(d), false)
  const aire = filtrar(blanco(seg(d)), [bicuad('banda', 210, 1.2), bicuad('bajos', 380, .7), bicuad('bajos', 420, .7)])
  sumar(p, 0, seg(d), (t, i) => {
    const env = sube(t, 3.5) * baja(t, 11, d) * (1 + .18 * Math.sin(TAU * .31 * t))
    // Las octavas y las quintas de los dos también baten (a 6,5, 10 y 13 por segundo): es lo que se oye de la pieza.
    const graves = .6 * Math.sin(TAU * 55 * t) + .55 * Math.sin(TAU * 58.27 * t + .8)
      + .5 * Math.sin(TAU * 110 * t + 2) + .45 * Math.sin(TAU * 116.54 * t)
      + .22 * Math.sin(TAU * 165 * t + .4) + .2 * Math.sin(TAU * 174.81 * t + 1)
      + .1 * Math.sin(TAU * 220 * t + 2.6) + .09 * Math.sin(TAU * 233.08 * t + 1.3)
    const hilo = sube(Math.max(0, t - 6), 4) * baja(t, 12, 18) * (.5 + .5 * Math.sin(TAU * 7.3 * t) * Math.sin(TAU * .9 * t))
      * (Math.sin(TAU * 5527 * t) + .7 * Math.sin(TAU * 6143 * t + 2))
    return env * (graves + .35 * aire[i]) + .012 * hilo
  })
  return p
}

// Final de entregarse: casi nada. El pulso de la tensión, cada vez más espaciado y más bajo, y un zumbido de tubo
// que se va apagando por debajo. No resuelve porque no hay nada que resolver: se apaga.
function pieza_final_entregarse() {
  semilla = 6003
  const d = 17, p = pista(seg(d), false)
  sumar(p, 0, seg(d), t => .08 * sube(t, 2) * baja(t, 3, 14)
    * (Math.sin(TAU * 196 * t) + .3 * Math.sin(TAU * 392.4 * t + 1) + .5 * Math.sin(TAU * 98 * t)))
  const CUANDO = [.3, 2.5, 5.1, 8.2, 12.0], CUANTO = [1, .7, .48, .31, .18]
  for (let k = 0; k < CUANDO.length; k++)
    sumar(p, seg(CUANDO[k]), seg(4.5), t => {
      const env = (1 - Math.exp(-t / .06)) * Math.exp(-t / .8)
      const fase = TAU * (47 * t + 2 * .35 * (1 - Math.exp(-t / .35)))
      let s = .6 * Math.sin(fase) + .5 * Math.sin(2 * fase) + .3 * Math.sin(3 * fase) + .15 * Math.sin(4 * fase) + .08 * Math.sin(5 * fase)
      return CUANTO[k] * env * s
    })
  for (let i = 0; i < p.x.length; i++) p.x[i] *= baja(i / HZ, d - 2, d)
  return p
}

// Final de huir: algo que no resuelve. La célula del ostinato a un tercio del tempo, que pierde notas, y al final
// se queda colgada del semitono con el tritono encima. Se va sin volver a la nota de la que salió.
function pieza_final_huir() {
  semilla = 6004
  const d = 23, p = pista(seg(d), false)
  const MI = 82.41, FA = 87.31, SIB = 116.54, PASO = .37
  const nota = (cuando, f, amp) => sumar(p, seg(cuando), seg(1.2), t =>
    amp * (1 - Math.exp(-t / .012)) * Math.exp(-t / .16) * onda_pulso(f, t, 620))
  const CELULA = [MI, MI, FA, MI, MI, 0, FA, MI, MI, FA, 0, MI, FA, 0, 0, MI, FA, 0, 0, 0, FA, 0, 0, 0, MI, FA]
  CELULA.forEach((f, k) => { if (f) nota(.2 + k * PASO, f, .9 * (1 - .022 * k)) })
  // Lo que queda: mi y fa juntos (baten a cinco por segundo) y el si bemol que entra tarde. Nunca vuelve al mi solo.
  const cola = .2 + CELULA.length * PASO
  sumar(p, seg(cola), seg(d - cola), t => {
    const env = sube(t, 2.2) * baja(t, 6.5, d - cola - .2) * (1 + .12 * Math.sin(TAU * .43 * t))
    return .34 * env * (onda_pulso(MI, t, 420) + onda_pulso(FA, t, 420)
      + sube(Math.max(0, t - 2.5), 3) * .8 * onda_pulso(SIB, t, 480))
  })
  return p
}

// ---------------------------------------------------------------- Escribir y medir

function escribir(id, p, pico = .7) {
  let max = 0
  for (const s of p.x) max = Math.max(max, Math.abs(s))
  if (!max || !isFinite(max)) throw Error(id)
  const n = p.x.length, archivo = Buffer.alloc(44 + n * 2)
  archivo.write('RIFF'); archivo.writeUInt32LE(36 + n * 2, 4); archivo.write('WAVEfmt ', 8)
  archivo.writeUInt32LE(16, 16); archivo.writeUInt16LE(1, 20); archivo.writeUInt16LE(1, 22)
  archivo.writeUInt32LE(HZ, 24); archivo.writeUInt32LE(HZ * 2, 28); archivo.writeUInt16LE(2, 32)
  archivo.writeUInt16LE(16, 34); archivo.write('data', 36); archivo.writeUInt32LE(n * 2, 40)
  for (let i = 0; i < n; i++) archivo.writeInt16LE(Math.round(32767 * pico * p.x[i] / max), 44 + i * 2)
  const destino = new URL(id + '.wav', dir)
  if (!existsSync(destino) || !readFileSync(destino).equals(archivo)) writeFileSync(destino, archivo)
}

function leer(id) {
  const b = readFileSync(new URL(id + '.wav', dir))
  let o = 12, hz = 0, canales = 1, datos = null
  while (o < b.length - 8) {
    const nombre = b.toString('ascii', o, o + 4), n = b.readUInt32LE(o + 4)
    if (nombre === 'fmt ') { canales = b.readUInt16LE(o + 10); hz = b.readUInt32LE(o + 12) }
    if (nombre === 'data') datos = b.subarray(o + 8, o + 8 + n)
    o += 8 + n + (n & 1)
  }
  const x = new Float64Array(datos.length / 2)
  for (let i = 0; i < x.length; i++) x[i] = datos.readInt16LE(i * 2) / 32768
  return { x, hz, canales }
}

function fft(re, im) {
  const n = re.length
  for (let i = 1, j = 0; i < n; i++) {
    let bit = n >> 1
    for (; j & bit; bit >>= 1) j ^= bit
    j ^= bit
    if (i < j) { [re[i], re[j]] = [re[j], re[i]];[im[i], im[j]] = [im[j], im[i]] }
  }
  for (let largo = 2; largo <= n; largo <<= 1) {
    const ang = -TAU / largo, wr = Math.cos(ang), wi = Math.sin(ang)
    for (let i = 0; i < n; i += largo) {
      let cr = 1, ci = 0
      for (let k = 0; k < largo / 2; k++) {
        const a = i + k, b = a + largo / 2
        const tr = re[b] * cr - im[b] * ci, ti = re[b] * ci + im[b] * cr
        re[b] = re[a] - tr; im[b] = im[a] - ti; re[a] += tr; im[a] += ti
        const nr = cr * wr - ci * wi; ci = cr * wi + ci * wr; cr = nr
      }
    }
  }
}

export const BANDAS = [[20, 60], [60, 120], [120, 250], [250, 500], [500, 1000], [1000, 2000], [2000, 4000], [4000, 8000], [8000, 11025]]

// Energía por banda en dBFS (promedio de ventanas de Hann de 4096 con medio solape).
function bandas(x, hz) {
  const N = 4096, e = new Float64Array(BANDAS.length), w = new Float64Array(N)
  let peso = 0, cuadros = 0
  for (let i = 0; i < N; i++) { w[i] = .5 - .5 * Math.cos(TAU * i / N); peso += w[i] * w[i] }
  for (let s = 0; s + N <= x.length; s += N / 2) {
    const re = new Float64Array(N), im = new Float64Array(N)
    for (let i = 0; i < N; i++) re[i] = x[s + i] * w[i]
    fft(re, im)
    for (let k = 1; k < N / 2; k++) {
      const f = k * hz / N, pot = 2 * (re[k] * re[k] + im[k] * im[k]) / (N * peso)
      for (let b = 0; b < BANDAS.length; b++) if (f >= BANDAS[b][0] && f < BANDAS[b][1]) e[b] += pot
    }
    cuadros++
  }
  return Array.from(e, v => 10 * Math.log10(v / cuadros + 1e-12))
}

// Nivel con peso A en dB: lo que pesa cada banda para el oído a volumen bajo (a 40 Hz, 35 dB menos que a 1 kHz).
// Un grave puede medir mucho en dBFS y no oírse; con esto se compara la música con los pasos, la voz y el aliento.
// Son los cuatro pasa altos de la curva (dos en 20,6 Hz, uno en 107,7 y uno en 737,9), de un polo cada uno y
// normalizados a 1 kHz; los dos polos de 12,2 kHz quedan arriba de la mitad de la tasa y no entran (de 5 kHz para
// arriba mide hasta 2 dB de más). prueba_musica.gd hace la misma cuenta.
const POLOS_A = [20.6, 20.6, 107.7, 737.9]
export function dba(x, hz = HZ) {
  let y = x, norma = 1
  for (const f of POLOS_A) {
    const a = 1 / (1 + TAU * f / hz), z = new Float64Array(y.length), w = TAU * 1000 / hz
    let x1 = 0, y1 = 0
    for (let i = 0; i < y.length; i++) { y1 = a * (y1 + y[i] - x1); x1 = y[i]; z[i] = y1 }
    // |a (1 - e^-jw) / (1 - a e^-jw)| en 1 kHz
    norma *= a * Math.hypot(1 - Math.cos(w), Math.sin(w)) / Math.hypot(1 - a * Math.cos(w), a * Math.sin(w))
    y = z
  }
  let suma = 0
  for (const v of y) suma += v * v
  return 10 * Math.log10(suma / y.length / (norma * norma) + 1e-15)
}

// El punto de bucle. El salto de valor entre la última muestra y la primera, contra el percentil 99,9 de los
// saltos de adentro; y el quiebre de pendiente, contra el peor de adentro (un ataque que cae justo en el cero
// del bucle es un quiebre a propósito). Menos de 1 es que la costura no se distingue del resto.
function costura(x) {
  const n = x.length, d1 = new Float64Array(n - 1), d2 = new Float64Array(n - 2)
  for (let i = 0; i < n - 1; i++) d1[i] = Math.abs(x[i + 1] - x[i])
  for (let i = 0; i < n - 2; i++) d2[i] = Math.abs(x[i + 2] - 2 * x[i + 1] + x[i])
  const p999 = a => Float64Array.from(a).sort()[Math.floor(a.length * .999)] || 1e-9
  const salto = Math.abs(x[0] - x[n - 1])
  const quiebre = Math.max(Math.abs(x[0] - 2 * x[n - 1] + x[n - 2]), Math.abs(x[1] - 2 * x[0] + x[n - 1]))
  let peor = 1 / 32768
  for (const v of d2) peor = Math.max(peor, v)
  return [salto / Math.max(p999(d1), 1 / 32768), quiebre / peor]
}

// Cuánto más suena lo que viene justo después de cada punto de la grilla que lo que viene justo antes.
function contraste(x, paso, total) {
  let antes = 0, despues = 0
  const v = Math.round(.02 * HZ)
  for (let g = 0; g < total; g += paso)
    for (let i = 0; i < v; i++) {
      despues += Math.abs(x[(g + i) % total])
      antes += Math.abs(x[(g - v - 110 + i + total) % total])
    }
  return despues / Math.max(antes, 1e-9)
}

function medir(id, bucle) {
  const { x, hz, canales } = leer(id)
  let suma = 0, pico = 0
  for (const v of x) { suma += v * v; pico = Math.max(pico, Math.abs(v)) }
  const fila = {
    id, muestras: x.length, hz, canales, segundos: x.length / hz,
    rms: 10 * Math.log10(suma / x.length), dba: dba(x, hz), pico: 20 * Math.log10(pico), bandas: bandas(x, hz)
  }
  if (bucle) fila.costura = costura(x)
  return { fila, x }
}

// Los dB de cada capa y lo que suena en cada estado, leídos de juego/musica.gd: una sola tabla de niveles.
function mezcla() {
  const gd = readFileSync(new URL('../juego/musica.gd', import.meta.url), 'utf8')
  const tabla = nombre => gd.slice(gd.indexOf('const ' + nombre + ' := {'), gd.indexOf('\n}', gd.indexOf('const ' + nombre + ' := {')))
  const gain = {}, estados = {}
  for (const [, id, db] of tabla('GAIN').matchAll(/"(\w+)": (-?[\d.]+)/g)) gain[id] = +db
  for (const [, id, lista] of tabla('ESTADOS').matchAll(/"(\w+)": \[([^\]]+)\]/g)) estados[id] = lista.split(',').map(Number)
  return { gain, estados }
}

function analizar() {
  const col = (v, n = 7, d = 1) => (typeof v === 'number' ? v.toFixed(d) : String(v)).padStart(n)
  const cabecera = 'capa'.padEnd(26) + ' muestras   seg    RMS   pico  juego    dBA |' + BANDAS.map(b => col(b[0], 6, 0)).join('') + ' | costura'
  const { gain, estados } = mezcla()
  const filas = {}
  let mal = 0
  for (const [grupo, g] of Object.entries(GRUPOS)) {
    console.log('\n' + grupo.toUpperCase() + '  ·  ' + g.muestras + ' muestras, pulso de ' + g.pulso)
    console.log(cabecera)
    for (const id of g.capas) {
      const { fila, x } = medir(id, true)
      const ok = fila.muestras === g.muestras && fila.hz === HZ && fila.canales === 1 && fila.costura[0] <= 1 && fila.costura[1] <= 1
      mal += ok ? 0 : 1
      filas[id] = fila
      console.log(id.padEnd(26) + col(fila.muestras, 9, 0) + col(fila.segundos, 6, 2) + col(fila.rms) + col(fila.pico)
        + col(fila.rms + gain[id]) + col(fila.dba + gain[id]) + ' |' + fila.bandas.map(v => col(v, 6, 0)).join('') + ' | '
        + fila.costura.map(v => v.toFixed(2)).join(' ') + (ok ? '' : '  MAL'))
    }
  }
  // Cada estado entero, en juego y antes del bus: el total en dBFS, con peso A, y por banda (la respiración vive
  // de 500 Hz a 4 kHz).
  console.log('\nESTADOS  ·  en juego, antes del bus')
  console.log('estado'.padEnd(26) + '   dBFS    dBA |' + BANDAS.map(b => col(b[0], 6, 0)).join(''))
  const todos = {}
  for (let k = 1; k <= 4; k++) todos['tensión ' + k / 4] = [GRUPOS.tension.capas, [1, 1, 1, 1].map((v, i) => i < k ? 1 : 0)]
  for (const e in estados) todos[e] = [GRUPOS.persecucion.capas, estados[e]]
  for (const [nombre, [capas, niveles]] of Object.entries(todos)) {
    let total = 0, pesado = 0
    const porBanda = new Float64Array(BANDAS.length)
    capas.forEach((id, i) => {
      if (!niveles[i]) return
      const db = gain[id] + 20 * Math.log10(niveles[i])
      total += 10 ** ((filas[id].rms + db) / 10)
      pesado += 10 ** ((filas[id].dba + db) / 10)
      filas[id].bandas.forEach((v, b) => { porBanda[b] += 10 ** ((v + db) / 10) })
    })
    console.log(nombre.padEnd(26) + col(10 * Math.log10(total)) + col(10 * Math.log10(pesado)) + ' |' + Array.from(porBanda, v => col(10 * Math.log10(v), 6, 0)).join(''))
  }
  const P = GRUPOS.persecucion, T = GRUPOS.tension
  console.log('\nGRILLA  ·  lo que suena después de cada punto contra lo de antes (más de 2 es que cae en el pulso)')
  for (const [id, paso, total] of [['tension_pulso', T.pulso * 2, T.muestras], ['tension_latido', T.pulso, T.muestras],
    ['persecucion_pulso', P.pulso * 4, P.muestras], ['persecucion_percusion', P.pulso * 4, P.muestras],
    ['persecucion_ostinato', P.pulso / 4, P.muestras]]) {
    const c = contraste(leer(id).x, paso, total)
    mal += c > 2 ? 0 : 1
    console.log(id.padEnd(26) + col(Math.min(c, 999), 8, 1) + (c > 2 ? '' : '  MAL'))
  }
  console.log('\nPIEZAS')
  console.log(cabecera.replace(' | costura', ' | arranque y cola'))
  for (const id of PIEZAS) {
    const { fila, x } = medir(id, false)
    // Sin golpe al entrar y sin corte al salir: los primeros y los últimos 20 ms contra el pico.
    const v = Math.round(.02 * HZ)
    let entra = 0, sale = 0
    for (let i = 0; i < v; i++) { entra = Math.max(entra, Math.abs(x[i])); sale = Math.max(sale, Math.abs(x[x.length - 1 - i])) }
    const ok = sale < .01
    mal += ok ? 0 : 1
    console.log(id.padEnd(26) + col(fila.muestras, 9, 0) + col(fila.segundos, 6, 2) + col(fila.rms) + col(fila.pico)
      + col(fila.rms + gain[id]) + col(fila.dba + gain[id]) + ' |' + fila.bandas.map(v => col(v, 6, 0)).join('') + ' | ' + (20 * Math.log10(entra + 1e-9)).toFixed(0) + ' dB, '
      + (20 * Math.log10(sale + 1e-9)).toFixed(0) + ' dB' + (ok ? '' : '  MAL'))
  }
  console.log(mal ? '\n' + mal + ' fuera de lo esperado' : '\nTodo en regla')
  process.exitCode = mal ? 1 : 0
}

const CAPAS = {
  tension_grave, tension_pulso, tension_aguda, tension_latido,
  persecucion_pulso, persecucion_aire, persecucion_tic, persecucion_percusion, persecucion_ostinato,
  pieza_corte_luz, pieza_captura, pieza_final_entregarse, pieza_final_huir
}

if (process.argv.includes('--analizar')) analizar()
else {
  mkdirSync(dir, { recursive: true })
  for (const [id, hacer] of Object.entries(CAPAS)) {
    const p = hacer()
    escribir(id, p)
    console.log(id.padEnd(26), p.x.length, 'muestras', (p.x.length / HZ).toFixed(2) + ' s')
  }
}
