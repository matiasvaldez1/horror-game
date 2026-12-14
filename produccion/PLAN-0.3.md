# Turno Noche 0.3: objetos, diálogos, personajes y mate

Este plan sale del primer walkthrough de la 0.2. Hay cuatro frentes y se hacen en este orden. El mate necesita poder agarrar objetos, y los diálogos necesitan que los personajes miren a Nico.

| # | Frente | Depende de | Esfuerzo |
|---|---|---|---:|
| 0 | Cerrar Ajustes (probar y empaquetar) | — | 1–2 h |
| 1 | Objetos físicos: agarrar, rotar, tirar | — | 10–16 h |
| 2 | Entrada y cámara de conversación | 3a (mirada) | 6–10 h |
| 3 | Movimiento de personajes | — | 14–26 h |
| 4 | Mate jugable de punta a punta | 1 | 12–20 h |
| | Pruebas, Dev UI y ajustes finales | todo | 5–8 h |
| | **Total** | | **48–82 h** |

---

## 0. Cerrar lo pendiente

Ajustes ya está escrito (`ajustes.gd`). La validación se cortó cuando se terminó la sesión anterior. Falta:

- Correr las pruebas `prueba_ajustes`, el recorrido, las dos ramas de la historia y `prueba_dev`.
- Volver a empaquetar.
- Arreglar el arranque desde Finder (`Turno Noche.app`), porque el link al `.command` no lo ejecuta.

---

## 1. Objetos físicos

**Hoy:** todo lo interactivo es un `Area3D` con una acción fija (`g.action`). Nada se mueve.

**Objetivo:** que la estación tenga cosas para toquetear mientras pasa el tiempo, como en Fears to Fathom, donde el jugador agarra, mira y revolea todo.

### Controles

| Entrada | Acción |
|---|---|
| **E** sobre un objeto suelto | Agarrar o soltar |
| **Clic derecho** (mantener) | Inspeccionar: el objeto se acerca a la cámara y el mouse lo rota |
| **Rueda** | Acercar o alejar mientras inspeccionás |
| **Clic izquierdo** (mantener y soltar) | Tirar. La fuerza crece mientras mantenés, hasta 0,8 s |
| **Q** | Dejar apoyado con cuidado |

### Implementación

- Un script nuevo, `objetos.gd`, con la clase `Objeto`: un `RigidBody3D` con malla, colisión simple (caja o cilindro), masa, material sonoro y "frágil" sí o no.
- La mano usa un punto de agarre adelante de la cámara. El cuerpo lo sigue con velocidad lineal y angular controladas, no con teletransporte, así choca con las góndolas y no las atraviesa. Si se traba a más de 0,6 m, se suelta solo.
- Una capa de colisión nueva para los objetos, para que el rayo de `nico.apuntar()` los distinga de las áreas narrativas.
- Los objetos de la historia (ticket, celular, llaves) siguen siendo `Area3D` fijas. No se pueden perder ni tirar.
- Los cuerpos se duermen cuando quedan quietos, y hay un máximo de unos 60 activos para cuidar los FPS.
- Las posiciones se reinician en cada salto de escena desde la Dev UI.

### Catálogo inicial (unos 45 objetos)

| Zona | Objetos |
|---|---|
| Góndolas | latas de gaseosa, alfajores, paquetes de galletitas, papas, chicles, puchos |
| Heladeras | botellas de vidrio de 1 L (frágiles), cajas de vino, sachets de leche |
| Caja | encendedores, birome, cuaderno de turnos, monedas, calculadora |
| Depósito | cajones de envases, bidón de aceite, rollo de papel, escoba, balde |
| Playón | conos, botella de agua, piedras, lata vacía junto al tacho |
| Baño | rollo de papel, jabón |

### Sonido

Cuatro familias de golpe: lata, vidrio, cartón y plástico. Cada una tiene tres variantes y el volumen depende de la velocidad del impacto. El vidrio frágil se rompe por encima de unos 4 m/s, deja restos y suena.

### Detalles con peso narrativo (opcionales)

- Si Rubén está en la estación y tirás algo, comenta ("¿Qué hacés, nene?").
- Con el hombre presente, un ruido fuerte lo hace girar hacia el sonido. Esto prepara la secuencia de supervivencia.

### Pruebas

Un `prueba_objetos.gd` que agarre, rote, tire y suelte, y que verifique que ningún objeto atraviese paredes ni caiga del mapa.

---

## 2. Conversaciones

**Hoy:** en `episodio.hablar()` la cámara salta de golpe hacia la cabeza del personaje y el panel aparece de un frame al otro. El personaje no se da vuelta.

### Secuencia de entrada (unos 0,6 s)

1. Se bloquea el movimiento. Si Nico tiene algo en la mano, lo sigue sosteniendo abajo, fuera de cuadro.
2. Un tween con curva suave lleva la cámara hacia los ojos del personaje. El FOV se cierra de 65° a unos 52°.
3. El personaje gira la cabeza primero y después el torso para mirar a Nico (ver 3a).
4. Entran barras de cine finas arriba y abajo, y se oscurecen un poco los bordes.
5. El panel sube 20 px con un fundido.
6. El texto se escribe letra por letra, con un pip de voz grave o agudo según el personaje. Con **E** se completa la línea.
7. Las respuestas aparecen recién cuando termina la línea.

### Durante la charla

- Podés mover un poco la mirada (±12°), con el mouse frenado, como en F2F. Así podés espiar el asiento trasero mientras el hombre te habla.
- Si te alejás del encuadre, la cámara vuelve sola despacio.

### Salida

Todo se hace al revés en unos 0,4 s y recuperás el control.

### Implementación

- `dialogo_camara.gd` maneja el tween de cámara, el FOV y las barras.
- `pantallas.dialogo()` suma la animación del panel y el escrito letra por letra.
- `hablar()` deja de tocar la rotación directamente y llama a la cámara.

---

## 3. Movimiento de personajes

**Hoy:** el esqueleto es procedural (`personas.gd`), con piezas rígidas. Los caminos son líneas rectas con giros secos, el arranque y el frenado son instantáneos y la mirada no apunta a nada.

### 3a. Pulido procedural (primero: es lo más barato y lo que más cambia)

- **Caminos suaves:** curvas Catmull-Rom entre los puntos y radio de giro, sin esquinas.
- **Aceleración:** arranque y frenado en unos 0,4 s. El paso se acorta al frenar y el pie que queda atrás se junta con el otro.
- **Giro en el lugar:** para más de 60°, primero gira la cabeza, después el torso y al final dan un par de pasitos.
- **Mirada:** cabeza y ojos siguen a Nico, o a lo que importe en la escena, con límites y retraso. Los ojos se mueven primero y la cabeza después.
- **Movimiento secundario:** resortes en cabeza, hombros y manos, para que nada pare en seco.
- **Reposo con variaciones:** pasar el peso de una pierna a otra, cruzar los brazos, mirar el reloj o el celular, rascarse. Cada personaje tiene su repertorio:
  - Mariana: inquieta, se toca la campera, mira hacia la ruta.
  - El hombre: quieto, demasiado quieto. Parpadea poco. Esta es la "rareza" del personaje.
  - Rubén: se apoya en el mostrador y hace girar las llaves.
- **Gestos atados al diálogo:** cada línea puede pedir un gesto (encogerse de hombros, señalar el baño, negar con la cabeza).

### 3b. Mallas con piel (después, si 3a no alcanza)

Las piezas rígidas dejan cortes en codos y rodillas. La mejora es generar desde código una malla única con `Skeleton3D` y pesos por hueso, así el cuerpo se dobla sin costuras. Se puede reutilizar toda la animación de 3a.

**Alternativa:** modelar en Blender y usar animaciones de Mixamo. Queda mucho más natural, pero necesitás una cuenta de Adobe y, por ahora, se rompe la idea de que todo sale de código.

### Esfuerzo

| Parte | Horas |
|---|---:|
| 3a | 8–14 h |
| 3b | 6–12 h |

---

## 4. Mate

Es un sistema independiente de la historia. Se puede usar en cualquier momento del turno y nunca bloquea un objetivo. Se arma con los objetos físicos del frente 1.

### Elementos

- Mate (calabaza)
- Bombilla
- Paquete de yerba
- Pava
- Anafe eléctrico en el depósito
- Termo
- Canilla del depósito
- Tacho de basura

### Ciclo

```
pava vacía → llenar en la canilla → poner en el anafe → calentar
          → pasar al termo (o cebar directo de la pava)

mate limpio → echar yerba → tapar y sacudir (mover el mouse con el mate
            en la mano) → inclinar → poner la bombilla → cebar → tomar
            → cebar … (unas 12–15 cebadas) → yerba lavada
            → vaciar en el tacho → enjuagar en la canilla → otra vez
```

### Detalle argentino

- **Temperatura:** la ves y la escuchás, sin números. Primero hay burbujitas, después el silbido y después hierve. Si cebás con agua hervida, Nico dice "se quemó" y las cebadas siguientes son amargas.
- **Lavado:** cada cebada sabe un poco menos. A partir de la 10 Nico lo comenta ("está lavado").
- **Bombilla:** si la movés después de ponerla, el mate se tapa y no sale.
- **Sonido:** chorrito de agua, sorbido y el ruido del final cuando se termina el agua.
- **Animación:** el mate sube hasta la cámara para cada sorbo.

### Ganchos narrativos (opcionales, cuestan poco)

- Ofrecerle mate a Rubén. Acepta y charla un poco más, y aparece una pista extra.
- Ofrecerle mate al hombre. Lo agarra y lo deja intacto en el mostrador. Al rato desaparece la bombilla.
- Diego te escribe "¿estás tomando mate solo a las 3 de la mañana? jaja".

### Implementación

- `mate.gd` con una máquina de estados:
  - Mate: vacío, con yerba, montañita, con bombilla, cebado y lavado. Lleva cuenta de las cebadas y si se quemó.
  - Pava: llena o vacía, y su temperatura.
  - Termo: cuánta agua tiene y a qué temperatura.
- Las interacciones contextuales salen de lo que tenés en la mano. Por ejemplo, con la pava en la mano y apuntando al mate aparece **E: Cebar**.

### Dev UI

Una pestaña "Mate" con el estado, un botón para calentar el agua al instante y otro para reiniciar.

---

## Orden de trabajo

1. Cerrar Ajustes y el arranque.
2. Objetos físicos: base de agarre y catálogo.
3. Movimiento 3a, porque la mirada hace falta para el diálogo.
4. Cámara de conversación.
5. Mate.
6. Movimiento 3b, si hace falta.
7. Pruebas automáticas nuevas y una pasada completa por las dos ramas.
