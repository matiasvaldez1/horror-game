# MADRUGADA · Turno Noche 1.0.1

Las diez ramas de implementación se integraron sobre el arreglo del lavatorio. La revisión cruzada posterior encontró dos problemas en los puntos de reanudación y el circuito de cámaras. Las pruebas específicas cubren esos casos.

## Qué se midió

[Resultados de regresión](pruebas.txt). Se consolidó el último resultado de cada caso tras las correcciones. Para repetir la batería desde la raíz, usar `python3 herramientas/verificar_demo.py` con el proyecto ya importado en Godot 4.6.3. La prueba de planos usa tiempo simulado. La de caras coplanares requiere cajas individuales y el ejecutor le pasa `--sin-fundir`.

| Frente | Evidencia y límites |
|---|---|
| 01 · Ritmo | El director ajusta el margen de la lista. Los recorridos por teclado y mouse duraron 28:59 directo, 28:56 explorando y 29:08 lento. Los tres saben las soluciones. Falta medir los 30–40 minutos propuestos para una primera partida humana. |
| 02 · Inquietud | [20 simulaciones](inquietud.txt) hasta el cierre, con la radio alternada. Mediana de cinco señales al alcance de Nico. En las tres partidas completas hubo tres, cuatro y cinco. El perfil lento agotó la espera antes del evento de mayor intensidad. El reflejo no apareció en la muestra aleatoria y tiene prueba dirigida. |
| 03 · Monitor | Dos posiciones de la chapa. Se comparó la señal con la imagen directa por contenido de los cuadros. Hubo 26 y 27 imágenes distintas en las dos pasadas y entre 3,17 y 3,50 s de atraso. |
| 04 · Mariana | Conversación opcional sobre la hermana y el teléfono, visita durante las tareas y consecuencias al retomar a las 03:12 y 03:29. |
| 05 · Clímax | De las 03:12 al arqueo o planilla, 6:05 en la alternativa, 6:33 en la principal, 7:31 en la intermedia y 7:52 sin mirar el monitor. |
| 06 · Cámara | Pruebas de fundidos, diálogos, saltos y duración de los planos finales. |
| 07 · Audio espacial | [Mezcla por ambiente y superficie](../SONIDO-1.0.1.md). La prueba usa la animación del hombre para disparar sus pisadas. Falta escucha en otros equipos. |
| 08 · Tensión sonora | El compresor se detiene, baja la lluvia y se retira la música antes de los golpes. Las señales de historia conservan su nivel. |
| 09 · Actuación | Pruebas de personas, pasos, miradas, expresiones y conversaciones. No se revisó cada cuadro de todas las combinaciones de gestos. |
| 10 · Arte | [Lavatorio después de la integración](../../../capturas/1.0.1/lavabo.png) y [vistas de la rama de arte](../../../capturas/1.0.1/zonas/Alta/). |
| 11 · HUD | Ayudas por uso, mensajes en cola, prueba de texto y de interfaz. |
| 12 · Identidad | Marca, ícono, arranque y créditos. El [comparador de menús](../../menus/index.html) está separado del juego a la espera de elegir estilo. |
| 13 · Accesibilidad | Asignación de movimiento y acciones, tamaños de texto, rótulos de sonido, velocidad y salida de audio. |
| 14 · Editorial y moneda | [Guion](../EDITORIAL-1.0.1.md), [pesos de 2006](../../diseno/PRECIOS-2006.md) y 1.247 claves verificadas. Algunos precios comerciales son estimaciones. |
| 15 · Físicas | [Casos de estrés](../QA-1.0.1.md), objetos, mate, perro y tareas. El bot vuelve a apuntar si el perro mueve la pelota. |
| 16 · Historia | Tres finales, sin monitor, sin llamadas, escondido y lista desordenada. Cuatro puntos de guardado y migración desde 0.9 y 1.0. |
| 17 · Rendimiento | Apple M4 Pro, Compatibility, sin presentación. Mayor p95 por vista en [Alta](Alta.csv) 8,18 ms, [Media](Media.csv) 9,35 ms y [Baja](Baja.csv) 8,44 ms. Hubo carga concurrente distinta. El saludo marcó 51,6 y 50,6 ms antes de preparar la vista del surtidor durante la carga y 47,7 ms después. Falta hardware Windows. |
| 18 · QA visual | 1.084 mallas examinadas, 23 coincidencias coplanares conocidas y ninguna nueva. Faltan pantallas físicas de otras relaciones de aspecto. |
| 19 · Distribución | [Paquetes](paquetes.md) y [pendientes de publicación](../DISTRIBUCION-1.0.1.md). El enlace de opiniones queda vacío. |
| 20 · Telemetría | Registro local y resumen con `python3 herramientas/ritmo.py`. Lee tanto las muestras anteriores como los latidos nuevos. Las pausas narrativas cuentan en los intervalos sin avance. |

**Antes de publicar** queda probar con 5 a 10 personas sin instrucciones y revisar derechos de distribución y marcas. La [guía de playtest](../DEMO-1.0.md) explica cómo pedir comentarios. No se enviaron datos ni builds a participantes.
