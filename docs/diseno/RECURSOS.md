# Inventario de arte y sonido · Turno noche

Cada fila representa un conjunto que se puede probar por separado. Las cantidades son objetivos iniciales. P0 permite probar las dos visitas, P1 completa la historia y P2 agrega vida al mundo. Hacer primero una versión simple de cada P0. El arte definitivo llega cuando se compruebe que se entiende su función.

## Modelos y animación

| ID | Prioridad | Piezas | Detalle que hay que cuidar |
|---|---|---|---|
| M01 | P0 | Kit de local, 1 mostrador, 1 depósito, 1 baño exterior | Tres recorridos despejados. Desde caja se ve el surtidor 2 y se pierde de vista el lateral |
| M02 | P0 | Frente de vidrio, ventanilla, puerta de chapa y puerta de baño | Pivotes, manijas, trabas e indicador de ocupado independientes. Vidrio y chapa reconocibles por forma y sonido |
| M03 | P0 | Marquesina, columna, 1 surtidor reutilizado dos veces, pico y manguera | Número 2 visible. Cable curvo de pocos segmentos. Rodillos legibles y lugar de devolución |
| M04 | P0 | Renault blanco noventoso, 4 ruedas compartidas, puerta, vidrio, asiento y matrícula | BXR 406, paragolpes partido y luz trasera más tenue de un lado. Reutilizar el mismo objeto al regreso |
| M05 | P0 | Campera de jean, parche de sol y repasador | Dos estados de la campera, puesta y doblada. Una manga debe verse desde un segundo ángulo |
| M06 | P0 | Mariana y el hombre, 1 esqueleto compartido, 2 siluetas | Mariana se acomoda el pelo antes de bajar el vidrio. Él apoya las dos manos en el marco para hablar. No caricaturizarlo |
| M07 | P0 | Caja, teclado, cajón, rollo, vale duplicado y pincho | La misma venta alimenta el display, el papel y la copia consultable |
| M08 | P0 | Celular de teclas y teléfono fijo con tubo separable | Pantalla verde, dos teclas de función, cable del fijo. Material distinto para pantalla encendida |
| M09 | P0 | CRT y cámara del playón | Dos caras útiles del monitor. Marco gastado y un canal de vídeo reconocible, sin nieve que tape la patente |
| M10 | P0 | Tubo doble, heladera, góndola, caja de envases y cajón retornable | El zumbido nace en un mueble real. Estantes duplicables con un atlas de envases |
| M11 | P0 | Rubén, camión de fondo y camioneta de paso | Para H2 bastan siluetas con recorrido corto. Reservar detalle para cabina y devolución de envases |
| M12 | P1 | Sergio, hermano, cliente y variantes de ropa | Reutilizar esqueleto. El hermano puede aparecer solo de perfil durante el viaje |
| M13 | P1 | Auto del hermano, cabina, rueda y tablero | Movimiento sobre recorrido prefijado. Reutilizar el interior en el cierre si corresponde |
| M14 | P1 | Cafetera, vaso, tapa, termo, mate, bombilla, dispensador de agua | Tres estados para el vaso. Sonido y vapor breve al completar |
| M15 | P1 | Billetes, monedas, planilla, birome, diario, mochila, bolsa, trapo | Una textura compartida para papeles. Primer plano separado para leer |
| M16 | P1 | Baldosas, banquina, postes, alambrado, árboles y charcos | Evitar bosques densos al borde de la ruta. Profundidad por capas, horizonte bajo y luces lejanas |
| M17 | P1 | 6 paquetes, 3 botellas, 2 latas y 1 exhibidor de golosinas | Variantes de color y etiquetas de marcas inventadas. Reservar un hueco para reponer |
| M18 | P2 | Calendario de gomería, lista de precios a fibrón, estampita y publicidad de helados | Incluir noviembre de 2006 y precios consistentes con la caja |
| M19 | P2 | Tele de tubo, antena, ventilador de pie, cenicero, sillas apilables | Animar aspas y oscilación. Son objetos optativos que anclan la época |

### Cómo tiene que verse en movimiento

- Conservar la lectura del mockup 3D. Render de prueba a 576 × 324. Textos y opciones a resolución de pantalla. Horizonte a la altura de los ojos, eje de prueba a 1,70 m y campo vertical de 65°. Comparar con la cámara web de 1,79 m.
- Objetivos de arte propios del proyecto, ajustables por silueta. Utilería chica de 24 a 200 triángulos, interactivos de 200 a 1.200, auto de 2.000 a 5.000 y personajes de 2.500 a 5.000 cada uno. Usar 64–128 px para objetos chicos, 256 px para utilería cercana y atlas de 512 px para personajes, auto y góndola.
- Luz tibia en caja, tubos fríos en playa. Sombras de contacto pintadas y luz fija precalculada donde se pueda. Probar un solo par de faros móviles. El Renault necesita ser identificable sin depender del rojo. Evitar que el ruido o el posprocesado oculten información.
- Crear piezas modulares a escala con origen en bisagras, ruedas, cajón y tubo del teléfono. Mantener superficies con texto reemplazables. Simplificar colisiones con cajas. Para la prueba usar geometría de Godot y materiales propios. Pasar a GLB cuando haga falta animación de esqueleto.
- Primer lote de animaciones compartidas. Esperar, caminar, sentarse al volante, mirar hacia la ruta, alcanzar un objeto, dar y recibir, golpear vidrio, golpear chapa, abrir, cerrar, apurarse y agacharse. Las manos en primera persona pueden esperar. Probar primero el movimiento del objeto en cuadro.

## Sonido

| ID | Prioridad | Familia y variantes propuestas | Ubicación y comportamiento |
|---|---|---|---|
| S01 | P0 | 3 capas de lluvia, sobre chapa, sobre piso y amortiguada | Fundir capas en puertas. El techo domina en playa, el cristal atenúa el exterior |
| S02 | P0 | Compresor, arranque, bucle, corte y vibración de chapa | Heladera izquierda. Al cortar queda más expuesto el ruido del fondo |
| S03 | P0 | Motor del Renault, arranque, marcha, reposo, apagado | Mismo arranque irregular en ambas apariciones. En la segunda visita se oye antes de ver faros |
| S04 | P0 | Ruedas sobre piedra, freno, dos portazos | Fuente que acompaña al vehículo. Distinguir llegada y partida por distancia y tono |
| S05 | P0 | 3 golpes en vidrio, 3 en chapa, manija y pasador | Vidrio corto y agudo, chapa con cola metálica. Dos golpes laterales aprendidos con Rubén |
| S06 | P0 | Guardar alarma, repetición, silenciar y SMS | Las dos notas de guardar forman la alarma. Si se canceló, no reproducir ni subtitular |
| S07 | P0 | Timbre doble de fijo, tubo, ambiente de línea y colgar | Derecha de la caja. Al levantar el tubo desaparece el timbre y entra la voz centrada |
| S08 | P0 | Surtidor, enganche, bombeo, corte y devolución | Inicio y fin de carga precisos. Impedir que se dupliquen al pausar |
| S09 | P0 | Teclas, cajón, impresión, corte de papel, pincho | Caja y teléfono son máquinas distintas. La impresión se escucha incluso mirando hacia el cliente |
| S10 | P0 | Pasos en baldosa, cemento mojado y piedra, 4 por piso | Posicionados para otros personajes. Alternar muestras y cadencia según movimiento |
| S11 | P0 | Voz provisional de Mariana, hombre, Rubén y narración | Ensayar con subtítulos y pausas reales. La voz del fijo se filtra, la del vidrio se amortigua |
| S12 | P1 | Tránsito lejano, camión pesado, camioneta, perro y viento | El camión hace vibrar los vidrios. La camioneta de las 03:10 tiene distancia y salida concretas |
| S13 | P1 | Café, agua caliente, cucharita, paquete, monedas, botellas y escoba | Ligar al momento de contacto. Si el jugador suelta el objeto, interrumpir el bucle |
| S14 | P1 | Campanilla, corredera de ventanilla, persiana y puerta de baño | La puerta de calle cerrada nunca dispara campanilla por un simple golpe |
| S15 | P1 | Radio AM ficticia, identificación, resultado deportivo, interferencia y aviso comercial | Locutor local, nombres inventados y música original. Que pueda apagarse. No tapar la llamada |
| S16 | P2 | Ventilador, tele de madrugada y bolsas movidas por el viento | Movimiento localizado. Silenciar cada aparato desde el mundo |

### Guion de mezcla para el clímax

| Momento relativo | En el espacio | Información jugable |
|---|---|---|
| −5 s | La voz de Mariana termina. Afuera sigue lloviendo | «Voy al costado. Te golpeo dos veces» |
| −2 s | Se detiene el compresor a la izquierda | El silencio parcial deja oír el lateral |
| 0 s | Celular de Nico, dos notas en repetición si está activo | La pantalla también se enciende. Silenciar es inmediato |
| +3 s | Dos golpes metálicos desde servicio | Con subtítulos, «Dos golpes en la puerta de chapa, a tu derecha» si mirás al frente |
| +6 s | Manija de la puerta principal o pasos alejándose | Cambia según la posición real del hombre |
| Al abrir | Entra la lluvia sin filtrar y se oye la respiración de Mariana | El jugador elige cuándo volver a cerrar |

Tiempos de ensayo. Los golpes ocurren cuando Mariana llega físicamente al lateral. Si Nico ya está ahí, se cambia la frase por contacto directo. Repetir una señal perdida sin reproducir toda la llamada.

### La heladera después de la espera (1.0.1)

A las 03:29 el compresor corta (se oye el golpe del corte) y no vuelve mientras dura el clímax: el hueco que deja es lo que permite oír el lateral. Lo que pasa después depende del final:

- **Amanecer** (`planilla`): la heladera arranca con la luz. Es el sonido de que la noche terminó.
- **Seguí trabajando** (`arqueo`, la ruta alternativa): la heladera **vuelve sola** unos 25 segundos después de entrar al arqueo, con su arranque, como si nada. Nico no hizo nada y el local retoma su rutina sin preguntarle: la normalidad que vuelve es la parte cruel de ese final. La capa de tensión sigue debajo; el compresor no la tapa, la acompaña.

El detalle de la mezcla 1.0.1 (oclusión, salas, pisadas, tráfico, respiración y niveles medidos) está en `docs/auditorias/SONIDO-1.0.1.md`.

### Entrega de audio

- El plano contiene bocetos sintetizados de 10 s para comparar ritmo y posición. Las voces son texto. La producción final necesita grabaciones o síntesis definitiva y mezcla dentro del nivel.
- Organizar originales por ID, variante y estado. Editar másteres WAV a 48 kHz. Fuentes puntuales en mono, fondos amplios en estéreo. Mantener registro de autoría y permiso de uso. Probar uniones de bucle y fundidos.
- Mezcla por buses de voz, ambiente, objetos, interfaz y radio. Reducir radio y ambiente durante una llamada, recuperar niveles al colgar. Evitar sobresaltos de volumen. Comprobar en auriculares, parlantes de notebook y mono.
- Escuchar desde caja, depósito, baño y playón. Al girar 180° debe cambiar la dirección de los golpes. La interfaz de subtítulos calcula la dirección con respecto a la cámara actual.
