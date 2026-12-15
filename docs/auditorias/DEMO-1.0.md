# MADRUGADA · Episodio 01 — Turno Noche

## Candidata para playtest

La demo contiene el turno completo. El objetivo de 30 a 40 minutos para una primera partida necesita validación con gente que no conozca la historia.

| Recorrido automático | Total | Desde las 03:12 hasta el cierre de la demo | Eventos activados | Con señal perceptible |
|---|---:|---:|---:|---:|
| Directo, llamada a la comisaría | 25:12 | 5:52 | 7 | 4 |
| Exploración, final alternativo | 26:13 | 5:57 | 6 | 4 |

El script de recorrido entra por portada, usa movimiento y acciones del jugador y registra conflictos al buscar objetos. Ambos perfiles llegaron al final sin incidencias en la última pasada. Se ejecutaron sin ventana y con tiempo simulado. El jugador automatizado ya conoce las soluciones. El reloj del recorrido incluye la portada. El CSV de la historia empieza al elegir la partida.

Se corrigieron un área de interacción tapada por la loza del inodoro, una colisión del camión dependiente del ritmo de dibujo y dos errores del recorrido automático al cruzar la puerta y al verificar la heladera antes de recorrer el camino hasta ella. La prueba gráfica de la cámara permite comparar la señal demorada y la vista directa al mismo tiempo.

Los eventos varían por partida y dependen de dónde está Nico. Una marca de percepción indica que hubo una señal cercana, visible o con texto. No confirma que alguien la haya advertido. El objetivo de 5 a 8 señales perceptibles quedó por debajo en estos dos recorridos. Conviene observar especialmente el descanso de Mariana y la espera entre la lista completa y el cierre.

## Verificación técnica

- [Resultados de las 21 pruebas específicas y los cuatro recorridos de regresión](1.0/pruebas.txt). Se probaron también los dos perfiles anteriores. Los avisos de granizo y calidad ultra son casos deliberados de valores inválidos.
- Godot 4.6.3, Compatibility, Apple M4 Pro. Mediciones de 1,5 segundos por vista con dibujo forzado sin presentar en el escritorio. Se evitaron los falsos resultados de ventanas tapadas. El percentil 95 más alto entre las vistas fue de 5,01 ms en [Alta](1.0/Alta.csv), 4,90 ms en [Media](1.0/Media.csv) y 3,88 ms en [Baja](1.0/Baja.csv). Las 21 transiciones se midieron en Alta. La carga inicial y compilación previa quedan fuera del presupuesto de juego.
- El modo de medición se activa con `--sin-presentar` tras el separador de argumentos de Godot. Estas cifras describen el tiempo entre cuadros de la prueba en esta Mac. La presentación a pantalla, equipos con GPU integrada y Windows nativo requieren medición propia.
- Las exportaciones incluyen los textos, imágenes, sonidos y archivos de licencia de las cinco tipografías. Los créditos permiten leer los avisos de Godot y sus componentes. Las herramientas del repositorio generan los retratos, afiches y audio. Falta la revisión previa a una publicación comercial de nombres, marcas parodiadas y derechos de distribución.
- macOS universal con firma local ad hoc, sin notarización. Windows x86-64 con paquete embebido y sin firma de editor.

## Playtest de 5 a 10 personas

Dar una copia a cada participante sin adelantar la trama. Dejarlo jugar sin asistencia. Anotar la primera duda, dónde pidió ayuda y cuánto tiempo pasó en cada lugar. Preguntar al terminar qué pasó con Mariana, qué momento le quedó grabado, cuándo empezó a sentirse incómodo, si hubo alguna espera aburrida y si jugaría otro episodio.

El juego conserva el archivo local `user://ritmo.csv`. Pedir permiso antes de recibirlo. No hay envío automático. Para resumir la última partida usar `python3 herramientas/ritmo.py`. Con una copia de otra persona usar `python3 herramientas/ritmo.py ruta/al/ritmo.csv --todas`.

Cada muestra acumula segundos de juego, FPS aproximados, cuadros de más de 50 ms e intentos de uso sin nada en la mano y sin blanco. Un intento sin blanco puede ser accidental. La salida registra el regreso a portada o el cierre normal cuando la historia sigue activa. Un cierre forzado solo deja el último evento registrado.
