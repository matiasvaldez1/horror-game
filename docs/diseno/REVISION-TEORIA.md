# Revisión de teoría de diseño — diciembre 2026

Se compararon 12 principios de diseño de terror y narrativa con el estado del juego en la versión 0.3. Cada uno lleva su fuente.

| # | Principio | Estado en 0.3 | Fuente |
|---|---|---|---|
| 1 | Ciclos de carga y alivio de tensión | A medias: no hay tensión antes de las 03:12 y después sube sin pausas | https://www.gamedeveloper.com/design/the-balancing-act-of-tension-in-horror-game-design |
| 2 | Lo cotidiano baja la guardia | Bien la idea, a medias la ejecución: la hora muerta se salteaba con un corte | https://dreadcentral.com/editorials/501408/workplace-horror-an-intimate-look-into-the-horror-of-the-mundane |
| 3 | Lo cotidiano y reconocible asusta | Bien | https://www.inverse.com/input/gaming/mukul-negi-rayll-fears-to-fathom-home-alone-norwood-hitchhike |
| 4 | Los sustos son condimento: cuenta lo previo | A medias: no hay sustos falsos ni alivio | https://www.gamedeveloper.com/design/the-time-and-place-for-jump-scares-according-to-horror-devs |
| 5 | Silencio relativo | A medias: la capa de tensión suena sin parar | https://www.gamedeveloper.com/audio/composing-video-game-music-to-build-suspense-part-5-semi-silence |
| 6 | Narrativa ambiental que se puede perder | A medias: los objetos no cuentan nada | https://niemanstoryboard.org/2011/01/14/harvey-smith-on-environmental-storytelling-and-embedding-narrative/ |
| 7 | Interfaz dentro del mundo | No: había avisos de objetivo fijos, incluso en el clímax | https://www.thegamer.com/dead-space-horror-ui/ |
| 8 | Enseñar jugando y ayudar solo al que se traba | A medias | https://www.gamedeveloper.com/design/methods-of-creating-invisible-tutorials |
| 9 | Agencia por tono y por memoria | Bien | https://www.gamedeveloper.com/design/how-to-build-branching-narrative-when-you-don-t-have-a-big-budget- |
| 10 | Escalar con cosas nuevas en la segunda mitad | A medias: faltan los finales | https://www.gamedeveloper.com/design/the-back-half-problems-of-horror-design |
| 11 | El low-poly deja que la imaginación complete | A medias: el hombre se ve demasiado normal | https://gamerant.com/playstation-era-graphics-indie-horror-games-limitations-uncanny-unsettling-quality/ |
| 12 | Probar con gente real | A medias: no hay datos de partidas humanas | https://www.gamedeveloper.com/design/scary-game-findings-a-study-of-horror-games-and-their-players |

## Qué se hizo en 0.4

- La hora muerta se juega con las tareas de la lista de Sergio (2, 3, 6).
- La lista es un papel que está en el mundo, y Tab abre ese mismo papel (7).
- Un sobresalto chico por tarea, elegido al azar entre dos variantes (4).
- Pistas que se pueden perder: la camioneta, las huellas y el espejo (6).
- Los avisos aparecen recién a los 40 segundos y nunca en el clímax (7, 8).

## Pendiente, por prioridad

1. Telemetría de prueba: tiempo por etapa, avisos vistos y pistas miradas, en un CSV que se arme desde el panel. Después, la prueba con tres personas que pide PLAN.md.
2. Alivio después de cada sobresalto: vuelve la radio o arranca el compresor.
3. Mezcla dinámica: cortar el compresor a los −2 segundos, bajar la lluvia al atender el fijo y apagar la capa de tensión antes de cada pico (RECURSOS.md).
4. Los dos finales («Amanecer» y «Seguí trabajando»).
5. Que el hombre se vea apenas mal: otra textura de cara en la segunda visita y una mirada que no termina de seguir la cabeza.
6. Subtítulos de sonido que indiquen de dónde viene el ruido.
7. Que los avisos se disparen cuando el jugador está trabado, no por tiempo.
