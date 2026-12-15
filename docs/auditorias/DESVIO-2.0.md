# MADRUGADA · El desvío · Guía de prueba con spoilers

El director de la historia vive en [desvio.gd](../../juego/desvio.gd). Las horas son de ficción y hay elipsis. Los recorridos acelerados sirven para verificar decisiones y objetivos. La duración real se mide desde **Empezar** hasta la firma del parte, descontando las pausas.

## Recorrido

| Tramo | Qué hacer | Qué observar |
|---|---|---|
| 10:37–12:00 | Hablar con Sergio, llevar el sobre al kiosco, buscar al remisero, probar el teléfono de la cantera y leer el libro de la gomería. | Se llega siguiendo el mapa. De noche, la cabina y el kiosco deberían ser reconocibles sin leer instrucciones. |
| 16:20–19:46 | Hacer las tareas, mirar la patente, ayudar al hombre del chaleco, poner la flecha y registrar las mediciones. Anotar la patente en la planilla junto al fijo. | El pedido debería parecer razonable. Anotar en qué momento aparece la primera duda. |
| 20:15–22:13 | Atender a la familia, al matrimonio y a Mariana. Limpiar el parabrisas de la familia. Durante la carga del Clio escuchar los dos bocinazos. En cada venta cobrar, retirar el ticket y anotar en la planilla antes de volver al surtidor. | Probar corregir la flecha desde las 20:15 y comparar con dejarla como está. El registro debe corresponderse con lo dicho en la ventanilla y en la playa. |
| 23:35–00:30 | Contrastar lo que cuenta Rubén sobre la flecha con la planilla y el monitor. Volver al cruce, examinar el barro y atender el fijo. | ¿Se entiende qué cambió y qué responsabilidad tiene Nico? |
| 01:00–02:00 | Buscar las balizas, revisar el auto y volver a la estación. Si ya se pidió el móvil desde el shop, se puede omitir la cabina. | Si Mariana fue hacia las casas, pasar por el kiosco. El delfín permite otra conversación. Comprobar qué vehículos hay según las indicaciones previas. |
| 03:12–06:14 | Cerrar el frente desde adentro, atender la ventana, decidir qué hacer con la planilla y firmar al amanecer. | Guardar las dos hojas y seguir al hombre hasta la puerta. Esperar a que rodee el local. Probar el pasador del depósito y, en otra partida, dejar la línea abierta con el destacamento. Comparar el regreso del último viajero con y sin aviso. Abrir Tab o M y comprobar que la amenaza siga avanzando. |

## Pruebas de puesta en escena

- Al cobrar una de las dos ventas, mirar desde la caja hacia la ventanilla. El hombre se asoma sin chaleco, se retira si nota la mirada y sale por el costado. La elección de la venta se conserva al guardar. No interrumpe la interacción ni reaparece en la otra venta.
- Indicar a Mariana el camino del kiosco. En la cantera revisar el reverso del ticket y comparar con la ruta donde siguió la flecha torcida. La patente cambia la denuncia y la reconstrucción del caso.
- Antes de la última visita, esperar en la gomería o el baño. Volver al salón y salir de nuevo al oír la camioneta. La visita puede estacionar, pero la tormenta espera para cortar la luz.
- El forcejeo se reanuda con la llegada a la puerta. La traba y la llamada se conservan. Si se cuelga sin pedir ayuda, la escena sigue activa.

## Tres finales

- **La copia** requiere ayuda policial y conservar al menos una hoja. La última frase distingue si Nico se quedó con las dos.
- **Un auto más** aparece si falta alguna de esas condiciones pero Mariana quedó a salvo o se alertó al último viajero.
- **Por donde dice el cartel** cierra la ruta sin ayuda, refugio ni aviso al testigo.

## Cómo reproducir

Desde la raíz, ejecutar `python3 herramientas/verificar_demo.py`. Para aislar la historia, usar `--solo prueba_desvio prueba_desvio_alcance prueba_desvio_dev`. F1 permite saltar entre escenas en el editor. F3 muestra el objetivo y las condiciones de la ruta.

- [Historia](../../juego/pruebas/prueba_desvio.gd) simula las tres ramas, la salida de los vehículos y la reanudación con Rubén y en la cantera. Acorta los traslados y resuelve las tareas de limpieza por código.
- [Continuidad](../../juego/pruebas/prueba_desvio_continuidad.gd) comprueba la reanudación durante la carga, al colgar el pico, al lavar el parabrisas, con el ticket en mano y durante el forcejeo.
- [Inquietud](../../juego/pruebas/prueba_desvio_inquietud.gd) verifica el movimiento del observador, la señal de la curva y la retirada de la camioneta.
- [Alcance](../../juego/pruebas/prueba_desvio_alcance.gd) usa el rayo de la cámara, el HUD y la tecla de uso desde posiciones concretas. No valida toda la navegación a pie.
- [Capturas](../../capturas/2.0/recorrido.jpg) tomadas en saltos de escena. Para evaluar ritmo, orientación, mezcla de sonido y rendimiento hay que jugar sin saltos y en hardware real.

Los guardados de ambos episodios son independientes. El desvío guarda objetivos y decisiones. Al retomar en el pueblo se puede reaparecer junto al kiosco o el remisero. En la vuelta desde la cantera reaparecen juntos cerca de la cabina. El registro del monitor tiene una transcripción si ya no está el fotograma de esa sesión.
