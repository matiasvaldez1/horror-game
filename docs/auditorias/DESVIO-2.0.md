# MADRUGADA · El desvío · Guía de prueba con spoilers

El director de la historia vive en [desvio.gd](../../juego/desvio.gd). Las horas son de ficción y hay elipsis. Los recorridos acelerados sirven para verificar decisiones y objetivos. La duración real se mide desde **Empezar** hasta la firma del parte, descontando las pausas.

## Recorrido

| Tramo | Qué hacer | Qué observar |
|---|---|---|
| 10:37–12:00 | Hablar con Sergio, llevar el sobre al kiosco, buscar al remisero, probar el teléfono de la cantera y leer el libro de la gomería. | Se llega siguiendo el mapa. De noche, la cabina y el kiosco deberían ser reconocibles sin leer instrucciones. |
| 16:20–19:46 | Hacer las tareas, mirar la patente, ayudar al hombre del chaleco, poner la flecha y registrar las mediciones. Anotar la patente en la planilla junto al fijo. | El pedido debería parecer razonable. Anotar en qué momento aparece la primera duda. |
| 20:15–22:13 | Atender a la familia, al matrimonio y a Mariana. Cargar, limpiar el parabrisas, cobrar y dar indicaciones. | Probar corregir la flecha desde las 20:15 y comparar con dejarla como está. El registro debe corresponderse con lo dicho en la ventanilla y en la playa. |
| 23:35–00:30 | Contrastar lo que cuenta Rubén sobre la flecha con la planilla y el monitor. Volver al cruce, examinar el barro y atender el fijo. | ¿Se entiende qué cambió y qué responsabilidad tiene Nico? |
| 01:00–02:00 | Buscar las balizas, revisar el auto, usar la cabina y volver a la estación. | Si Mariana fue hacia las casas, pasar por el kiosco. El delfín permite otra conversación. Comprobar qué vehículos hay según las indicaciones previas. |
| 03:12–06:14 | Cerrar el frente desde adentro, atender la ventana, decidir qué hacer con la planilla y firmar al amanecer. | Probar guardar las dos hojas y seguir al hombre con la vista hasta la puerta. Comparar el regreso del último viajero con y sin aviso. Abrir Tab o M y comprobar que la amenaza siga avanzando. |

## Tres finales

- **La copia** requiere ayuda policial y conservar al menos una hoja. La última frase distingue si Nico se quedó con las dos.
- **Un auto más** aparece si falta alguna de esas condiciones pero Mariana quedó a salvo o se alertó al último viajero.
- **Por donde dice el cartel** cierra la ruta sin ayuda, refugio ni aviso al testigo.

## Cómo reproducir

Desde la raíz, ejecutar `python3 herramientas/verificar_demo.py`. Para aislar la historia, usar `--solo prueba_desvio prueba_desvio_alcance prueba_desvio_dev`. F1 permite saltar entre escenas en el editor. F3 muestra el objetivo y las condiciones de la ruta.

- [Historia](../../juego/pruebas/prueba_desvio.gd) simula las tres ramas, la salida de los vehículos y la reanudación con Rubén y en la cantera. Acorta los traslados y resuelve las tareas de limpieza por código.
- [Continuidad](../../juego/pruebas/prueba_desvio_continuidad.gd) comprueba la reanudación durante la carga, al colgar el pico y al lavar el parabrisas.
- [Inquietud](../../juego/pruebas/prueba_desvio_inquietud.gd) verifica los sucesos opcionales entre tareas.
- [Alcance](../../juego/pruebas/prueba_desvio_alcance.gd) usa el rayo de la cámara, el HUD y la tecla de uso desde posiciones concretas. No valida toda la navegación a pie.
- [Capturas](../../capturas/2.0/recorrido.jpg) tomadas en saltos de escena. Para evaluar ritmo, orientación, mezcla de sonido y rendimiento hay que jugar sin saltos y en hardware real.

Los guardados de ambos episodios son independientes. El desvío guarda objetivos y decisiones. Al retomar, Nico y la bici suelen volver a la estación. En la vuelta desde la cantera reaparecen juntos cerca de la cabina. El registro del monitor tiene una transcripción si ya no está el fotograma de esa sesión.
