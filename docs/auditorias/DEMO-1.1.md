# MADRUGADA · Turno Noche 1.1.0

## Un rato en la estación

| En la caja | Bajo el alero | Inspección |
|---|---|---|
| ![Mate a la derecha](../../capturas/1.1.0/mate_caja.png) | ![Sentado frente a la lluvia](../../capturas/1.1.0/mate_lluvia.png) | ![Mate de cerca](../../capturas/1.1.0/inspeccion.png) |

Probá agarrar el mate con un clic, mirar alrededor, acercarlo con el botón derecho y volver a alejarlo. Tomá con R. Podés sentarte detrás de la caja o bajo el alero. Con las manos vacías, R prende un pucho y cada pulsación suma una pitada. Q lo apaga y Espacio te levanta.

## El encargo opcional

1. Después del relevo, quedate cerca del fijo. Al atender, elegí si querés llevarle el [sobre amarillo](../../capturas/1.1.0/paseo_sobre.png) a Elvira. También se puede recoger sin contestar.
2. Subite a la [bici](../../capturas/1.1.0/paseo_faro.png). Salí hacia la ruta y doblá a la derecha por la banquina. En el cartel de El Tala tomá el [camino de tierra](../../capturas/1.1.0/camino.png). Probá apagar el faro con Espacio.
3. Buscá [el kiosco](../../capturas/1.1.0/vecinos_almacen.png) a mano derecha, bajate con E y hablá con Elvira. Abrí los bolsillos con I o 0. Las teclas 1 y 2 sirven para guardar y recuperar objetos chicos. La foto se consulta con 3.
4. Antes de volver, buscá al [gato](../../capturas/1.1.0/vecinos_gato.png) y al [remisero](../../capturas/1.1.0/vecinos_motor.png). En la estación puede aparecer un [pasajero](../../capturas/1.1.0/vecinos_pasajero.png). Su visita ocurre una vez por partida.

Los puntos de guardado conservan el encargo y los bolsillos. Al retomar, la bicicleta vuelve a la estación. Durante el turno y las tareas, salir del playón detiene el avance de la historia y la selección de nuevos sustos. El clima y el tránsito siguen.

## Pruebas

Pasaron los 40 casos tras corregir y repetir la prueba de radio. En las 20 partidas aceleradas de inquietud se disparó al menos un evento de nivel 3 por partida. El registro confirma el disparo del evento. La percepción de cada sonido bajo la lluvia queda para la prueba con jugadores.

- Godot 4.6.3 en macOS, Apple M4 Pro, Compatibility. Para repetir la batería desde la raíz, ejecutá `python3 herramientas/verificar_demo.py`. Para revisar el guion, `python3 herramientas/copy.py`.
- El recorrido de bici usa desplazamiento físico desde el frente hasta el kiosco. Comprueba que se pueda doblar en la banquina sin invadir el carril. La prueba prepara la posición para las conversaciones y simula el regreso.
- Se probaron las dos sillas, el sorbo, las pitadas, la pausa, el sobre desde tres ángulos, los bolsillos, el faro y la entrega. Con render se verificó que la foto tuviera contenido y se conservara al abrirla otra vez.
- En el [km 412](../../capturas/1.1.0/km_25.png) se revisaron 51 ángulos con lluvia. No aparecieron píxeles de luminancia superior a 149/255 en la mitad inferior. Se compararon además 12 cuadros por vista en el acceso, el pueblo, el playón y la ruta. Se verificó que el [auto](../../capturas/1.1.0/auto.png) y la [moto](../../capturas/1.1.0/moto.png) tuvieran carrocería visible. Quedan los relámpagos y la luz variable del televisor del pueblo.
- Los dos paquetes llegaron a la introducción con Godot en macOS. La prueba de Windows lee los recursos incrustados en el ejecutable. Falta una partida nativa en Windows.

## Voces

Para la reescritura del [guion](../../juego/copy/textos.md) usamos como referencias de tono las historias de [un turno noche en un kiosco](https://www.reddit.com/r/BuenosAires/comments/1jb34sz) y [anécdotas de situaciones inexplicables](https://www.reddit.com/r/AskArgentina/comments/1lbpr9q). Los diálogos son originales.
