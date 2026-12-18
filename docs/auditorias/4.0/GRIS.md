# Persecución en gris · qué dio el prototipo

Prototipo descartable del sigilo del sábado (`juego/medicion/persecucion_gris.gd`, brief en `docs/diseno/paquetes-4.0/gris.md`): el salón real a oscuras, el depósito, un sendero de cajas grises con las cotas del croquis y el paredón. Julián es el actor `hombre` sobre un grafo por arena, con el foco de 11 m y 16° en la muñeca.

**No lo jugó ninguna persona.** Las tres partidas las jugaron tres autómatas del mismo guion (`--bot corredor | escondido | quieto`), a paso fijo y con ventana; los cuadros son de la ventana del juego. Todo lo que es «se entiende» o «se siente» queda sin verificar y está marcado abajo. Lo medido no depende de eso.

```
"./Jugar El Desvío.command" --windowed --script res://medicion/persecucion_gris.gd        (jugarlo; F2 muestra el medidor)
… --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/persecucion_gris.gd -- --bot escondido
… -- --banco            (coberturas, oscuridad y aristas; con --cenital, la planta de cada arena)
```

## Las tres partidas (capturas en `capturas/4.0/gris/<perfil>/`, con `resumen.txt`)

| Partida | Total | Estación | Depósito | Patio | Sendero | Tajamar | Agarres |
|---|---|---|---|---|---|---|---|
| El que corre (linterna prendida, derecho a cada tranca) | **1:49** | 0:10 | 0:58 | 0:06 | 0:21 | 0:12 | 2 |
| El que se esconde (sin luz, agachado, tranca sólo con Julián lejos y de espaldas) | **6:11** | 1:59 | 1:01 | 0:06 | 1:08 | 1:54 | 3 |
| El que se queda quieto (no toca nada) | **3:06** | 0:46 | 1:30 | 0:19 | 0:20 | 0:09 | 7 |

De punta a punta se juega y termina siempre en la captura. Los tiempos son de juego, a paso fijo; el renglón de arriba de cada cuadro es de depuración. **Sólo el que se esconde entra en los 6 a 9 minutos**, y entra porque Julián lo va a buscar (en la estación acorta el recorrido a los 110 s y lo encuentra; en el tajamar lo saca el máximo), no porque esconderse le haya abierto una salida.

## Qué se entendió y qué no

- **¿Se lee cuándo te ve?** A medias, y sin persona que lo confirme. Con el haz encima la malla del cono, vista de adentro, aclara toda la pantalla: eso se lee. De costado el volumen casi no se ve; lo que se ve es la mancha donde pega (`banco/salon_cono_de_costado_julian.png`). El medidor en sí no tiene ninguna señal: entre el primer roce (0,4, se frena y clava el haz) y el agarre no hay nada que mirar. Falta sonido para todo esto.
- **¿Sirve agacharse detrás de la góndola?** Sí, y es lo más sólido del prototipo. Con el haz centrado en Nico desde cada nodo del salón (210 pares a menos de 11 m): de pie lo ve en 115, agachado en 56. El que se esconde aguantó 67 s con Julián adentro pasando por todos los pasillos, y en esa arena el haz le pasó 13 s por encima sin verlo sólo porque estaba agachado. En el fondo, agachado adentro de una mata o del pajonal no lo ve nunca (0 de 35) y de pie siempre.
- **¿Las trancas se sienten justas?** No se puede decir sin una persona. Medido: con Julián a más de 14 m no la oye y se trabaja gratis (sendero); en el salón (10 × 9 m) la oye siempre, así que el que se esconde no llegó a tocar la de la estación (0 s) y el que corre la termina igual porque del primer agarre zafa y tiene diez segundos.
- **¿Se ve algo en el sendero sin linterna?** Depende entero de un número. Con el ambiente en 0,35 se distingue el 39 % de la imagen (la huella clara y las siluetas); en 0,20, el 2 %; en 0,10, nada. La pantalla del Nokio no cambia ese porcentaje: alumbra el piso sólo mirando para abajo. Adentro, con 0,20, se ven los muebles. Sin una calibración de brillo esto no se puede jugar.

## Lo que encontró

1. **Los mínimos no existen.** Las cuatro trancas suman 21 s y más de la mitad del tiempo del que corre es la línea de tiempo del depósito. Para llevarlo a 6 minutos harían falta trancas de un minuto.
2. **El técnico (§3.11) tiene un hueco:** «antes del mínimo zafa» más «como mucho dos agarres» no dice qué pasa cuando Julián alcanza a Nico otra vez. A la letra (`--regla-tecnico`), el quieto dura 5:17 con **131 s de Julián parado encima sin poder hacer nada**. El prototipo usa «el segundo agarre lo saca de la arena»: no hay tiempo muerto, pero entonces **dejarse agarrar es el camino más corto** y esconderse bien no gana nada.
3. **En el sendero correr gana siempre:** Nico corre a 3,65 y Julián a 3,2, el pasillo es de una mano y él entra detrás. El que corre lo cruzó en 21 s con el medidor en cero. Esconderse ahí es una decisión de quien no sabe eso.
4. **Caminar de pie ya es «correr»:** el umbral es 1,8 m/s y Nico camina a 2,04. Lo único silencioso es ir agachado (0,95).
5. **La luz propia y la oscuridad se pisan:** con línea de vista hasta 25 m la linterna lo delata en 4 s, y el salón entero es línea de vista. El quieto de la tabla del guion (el que llega a los máximos) no existe: detrás de la caja con la linterna prendida lo ve a los 3 s por el vidrio.
6. **El tala caído no tapa** (agachado debajo lo ve 5 de 5: el haz pasa por abajo del tronco) y **un tronco tapa de un solo lado** (7 de 11). Las matas y el pajonal sí.
7. **Sin sombra un foco atraviesa las góndolas** y alumbra a Nico donde la detección dice que no lo ve. El prototipo la prende también adentro; lo que cuesta lo tiene que medir `base`. Y la mano le hace sombra a su propio haz: el foco va 28 cm adelante de la muñeca.
8. El grafo necesitó la vuelta por atrás del mostrador (`caja_o`): sin ella detrás de la caja es un callejón. Las 51 aristas son pisables; Julián nunca se trabó ni salió del grafo.

## PERCEPCION (quedó la del técnico; se agregó lo que no estaba)

| Cono (dos rayos, cabeza y pecho) | A menos de 1,6 m | Luz propia (hasta 25 m) | Corriendo (> 1,8 m/s) | Sin estímulo | Sospecha | En escondite |
|---|---|---|---|---|---|---|
| +0,55/s | +1,2/s | +0,25/s | × 1,6 y ruido a menos de 8 m | −0,2/s | 0,4 | 0, salvo 1,5 s de haz |

Foco 11 m y 16°. Paso 1,3 m/s (1,0 en el tajamar; 2,6 la primera bajada del sendero), corrida 3,2. Agarre: alerta 1 y menos de 3 m por el grafo; 2 s de cámara anclada; después lo pierde 10 s. La tranca se oye a 14 m. Mínimo y máximo: estación 80 y 150, sendero 110 y 180, tajamar 70 y 110; depósito 90 fijos. Julián entra al salón a los 50 s (a los 25 si lo vio, enseguida si oyó la cerradura).

## VEREDICTO: plan B por tramos guionados, en el sendero y en el tajamar

El depósito ya lo era. **La estación puede quedar sistémica**: es la única arena donde esconderse cambia algo, la geometría alcanza y el grafo anda. Con dos condiciones: que su duración la dé el guion (cuándo entra, cuándo se planta en la caja) y no la tranca, y que se cierre el hueco de los agarres antes de escribir `persecucion.gd`.

Motivo, que no depende de cómo se sienta: como sistema el sigilo no tiene nada en juego. No se puede perder, que te vean adelanta, y la única forma de que dure lo que el guion pide es no hacer nada. En el sendero además no hay geometría que obligue a esconderse. Por tramos, cada arena es una línea de tiempo como la del depósito, con dos o tres ventanas para elegir escondite (la bajada corriendo, la duda en la bifurcación, la vuelta desde el bajo) y la salida atada a un momento de Julián: dura lo mismo para los tres jugadores y esconderse es el verbo, no una opción peor. Se reusan tal cual el grafo, las doce coberturas, `_alumbra` con sus dos rayos, el cono y las trancas.

Lo que tiene que mirar una persona antes de dar esto por cerrado: si el cono alcanza para saber que te vio, si la cámara anclada marea, y si en la estación alguien que no conoce el diseño se esconde o corre.

Para el que arme los tramos: en el depósito, hasta que Julián entra (50 s) el jugador no tiene nada que hacer y nada se lo dice; una línea de tiempo necesita un verbo en cada ventana. El prototipo se armó sobre `2b0159b` (antes del corte) y entra por «Explorar la estación»: es descartable y no se mantiene.

No entró: la llave del gancho, el objeto que distrae, el tobillo, Camila, los gritos de Julián y todo el sonido.
