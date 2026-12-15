# Turno Noche · Auditoría jugable de la 0.4

**Contiene spoilers de las dos rutas.** Evalué el proyecto de Godot, sin regenerar los ejecutables de Descargas.

## Veredicto

La estación ya tiene identidad. El mejor momento es cuando vuelve el Renault y un desconocido pide agua para el mate. Para entonces ya sabemos reconocer el auto, hacer un café y atender por ventanilla. Esas acciones sencillas le dan al jugador tiempo para mirar al tipo y preguntarse dónde está Mariana.

La mayor debilidad es que a veces la estación contradice lo que acaba de vivir el jugador. Hay una venta registrada antes de que suceda, un piso que vuelve a ensuciarse al cargar y dos respuestas que revelan información incluso si querés ser prudente. Primero corregiría esas tres cosas. Después cerraría el episodio.

## Qué comprobé

- Ejecuté las nueve pruebas de Godot. Pasaron recorrido, historia, alternativa, tareas, objetos y mate, personajes, caras, ajustes y panel de desarrollo con 17 tramos.
- La historia principal también llegó a «fin» con ventana. Abrí y cerré la puerta de servicio en la ruta de refugio. La alternativa probó retomar, cancelar la alarma, perder la llamada y dejar la puerta cerrada. Las pruebas asocian varias decisiones en cada ruta. Faltan combinaciones cruzadas.
- Revisé los seis planos, la vuelta a primera persona, el HUD, la lista, las conversaciones y el teléfono con capturas del juego. Probé por separado la pausa, Tab durante la limpieza, el uso de la caja antes de la llegada y una carga en una escena nueva.
- Los recorridos fueron automatizados. La prueba de historia mueve a Nico entre interacciones, adelanta el reloj, muestra los diálogos de inmediato y resuelve tareas por código. La de tareas prueba las seis por separado y combina controles con llamadas directas. No miden el tiempo de una primera partida ni demuestran que alguien encuentre todo sin ayuda.
- Usé salida de audio simulada. Revisé eventos, canales y lógica de mezcla. Quedan pendientes la escucha con auriculares y parlantes, el rendimiento en Windows y partidas con gente que no conozca el mapa.

## Recorrido y prioridades

### 1 · Antes de la próxima prueba con jugadores

**La caja anticipa la visita.** A las 00:48 apunté a la caja, al ticket y al surtidor 2. La caja decía que los treinta pesos ya estaban anotados en la cuenta del taller. Se abrió el duplicado de la 01:17 con BXR 406 y «03:30». El surtidor informó 15,79 litros. El visor de la [caja](../../capturas/auditoria-0.4/arranque.png) seguía en cero. Esto es particularmente grave porque mirar con atención debería servir para descubrir pistas genuinas.

- Causa en [episodio.gd](../../juego/episodio.gd) y [turno.gd](../../juego/turno.gd). La etapa inicial deja pasar las acciones a las respuestas de la ronda libre. En [interior.gd](../../juego/interior.gd), ocultar el papel mantiene activa el área de uso.
- Recomendación. Separar la venta pendiente, la cobrada y la ronda libre. Ocultar también la interacción del ticket hasta imprimir. Verificar los tres objetos al empezar, después de cobrar y después de retomar. Revisar el celular en la misma pasada. Una hora incorrecta ya sugiere 03:30 antes del pedido.

**La reanudación borra el trabajo.** Completé basura, piso, reposición y baño. Siguiendo de corrido a las 03:12 quedaron cuatro tareas hechas y cero manchas. Cerrando la escena y retomando el mismo guardado quedaron cero tareas y seis manchas. La alarma sí se recuperó. La historia siguió, pero el jugador pierde el punto de comparación para descubrir lo que cambió.

- [guardar y retomar](../../juego/episodio.gd) conserva la alarma. La prueba alternativa anterior cargaba en la misma instancia y conservaba objetos en memoria.
- Guardar las tareas hechas y el avance parcial que importa al escenario. Al cargar, reconstruir primero el cierre y después aplicar las huellas y el espejo empañado. Evitar que restaurar una tarea dispare sobresaltos o sume tiempo. Verificar con una instancia nueva y con un guardado viejo.

**Trapear todavía da señales contradictorias.** En la [captura del trapeador](../../capturas/auditoria-0.4/trapear.png) se ve «[E] Mancha de barro» mientras el clic sostenido ya está limpiando. El palo pasa por la mira. La pausa dice que el clic tira el objeto. El usuario tiene tres pistas para una sola acción.

- Con herramienta válida, dejar una sola instrucción, por ejemplo «Mantené clic para trapear · 2 manchas más». Correr el mango ligeramente a la derecha. Si está seco, mostrar el siguiente paso y distinguir balde vacío de lleno.
- **Corregido en esta revisión.** Al abrir Tab y soltar el clic, una mancha pasó del 18,75 % al 59,38 % sin volver a apretar. Tras el arreglo quedó en 18,75 %. Añadí cobertura para lectura y pausa en [prueba_tareas.gd](../../juego/pruebas/prueba_tareas.gd).

### 2 · Ritmo y trabajo de estación

**Portada e introducción.** El [exterior](../../capturas/auditoria-0.4/exterior.png) ubica la estación y [Nico visto desde afuera](../../capturas/auditoria-0.4/nico.png) anticipa la sensación de que lo están mirando. Dejé los planos en 15–17 segundos, con fundidos de 1,25 segundos y un ciclo de 94 segundos. El [auto](../../capturas/auditoria-0.4/auto.png) cruza por la mitad derecha, libre del menú. El cierre con el contenedor tiene menos detalle que el resto. Le sumaría una bolsa enganchada o la tapa apenas suelta.

La introducción dura 24 segundos. Son cuatro carteles de seis segundos, adelantables. La frase sobre la chapa sirve para el desenlace. Probaría sostener el último texto sobre la primera vista de la caja, con un manojo de llaves y el ruido de una puerta que se cierra. Así el jugador presencia el instante en que se queda solo.

**El tiempo avanza por dos mecanismos distintos.** Cada tarea del arranque añade 60 segundos al contador que decide cuándo llega Mariana. La segunda puede habilitar la visita aunque hayan pasado pocos segundos reales. Los 40 segundos de calma sí frenan esa llegada y el cierre. Una prueba acelerada pasó de 00:58 a 01:17 en un cambio de etapa. Con una tarea, el umbral de cinco minutos se cuenta desde el inicio del turno e incluye ese minuto añadido. Los 25 segundos previos a Rubén empiezan cuando termina de estacionar el Renault.

Separaría tiempo jugado y hora de ficción. Respetaría un mínimo de tiempo libre y buscaría una transición natural para la llegada, por ejemplo cuando Nico deja una caja o termina de cebar. Si hay que saltar minutos, usar el momento en que baja la vista a la lista. En el clímax dejaría que los hechos se encadenen más rápido.

**Las seis tareas tienen distinto valor.** La basura obliga a dejar la luz y aprender dónde está la chapa. Trapear permite reconocer barro nuevo. La varilla exige observar y recordar. Reponer pide nueve pulsaciones, tres por hueco. Haría que el primer producto se coloque a mano y permitiría mantener E para el resto. Conservaría el mate opcional y el baño como fuente de pistas. La [lista](../../capturas/auditoria-0.4/lista.png) entra completa, pero falta ubicar el contenedor y la pileta. Bastarían dos anotaciones de Sergio.

### 3 · Terror, decisiones y cierre

- **La escena más fuerte** es la [ventanilla](../../capturas/auditoria-0.4/hombre.png). El hombre queda del lado frío del vidrio y el jugador ya conoce la patente. Las dos respuestas actuales mencionan a la mujer. Agregaría «Dale, dejame el termo ahí». Si Nico elige callar, el hombre podría nombrarla sin que nadie haya hablado de ella. Esa contradicción se descubre jugando.
- **La alarma funciona** porque el jugador [tipea 0330](../../capturas/auditoria-0.4/celu.png) para hacerle un favor a alguien. Más tarde, ese mismo gesto puede delatarlo. La llamada ofrece 24 segundos y una vía alternativa. Mantendría ambas. Probaría con personas que cancelen el despertador y atiendan el fijo, y con otras que hagan lo contrario.
- **Los dos golpes** son el mejor motivo del guion. Sergio advierte, Rubén enseña, Mariana acuerda y el último golpe cambia de significado. Al llegar a la chapa el texto «Escuchar a Mariana» y la cabecera ya identifican a quien está afuera. Usaría «Escuchar detrás de la chapa» hasta que la voz o un dato del encuentro confirme quién es. Mantendría subtítulos para toda señal importante.
- **Las pistas necesitan un lugar desde donde verlas.** Las [huellas](../../capturas/auditoria-0.4/huellas.png) se distinguen de cerca en el pasillo exterior. A las 03:12 Nico vuelve a la caja con las puertas cerradas y atiende desde adentro. Antes de sumar pistas, probaría si se ven desde la ventanilla o el circuito cerrado. Un reflejo parcial de barro en el borde del monitor puede justificar una segunda mirada.
- **El episodio todavía corta en la decisión.** Las dos rutas llegan a «Fin de la prueba 0.4». Falta que el jugador haga algo con esa decisión. Implementaría primero una llamada de ayuda y una última acción cotidiana en ambas rutas, como anotar una novedad en la planilla del relevo. Los finales y el objetivo de 45 minutos de [PLAN.md](../diseno/PLAN.md) siguen siendo metas de diseño.

### 4 · Presentación, sonido y rendimiento

El contraste entre el shop cálido y la playa fría, los afiches y la caja construyen una estación reconocible. Mantendría el tamaño actual de los diálogos y la máquina de escribir en papeles. El HUD de 11–14 px ya es pequeño a 1152 × 648. Probaría el ajuste Grande en una notebook antes de reducirlo más. En la [charla bajo la marquesina](../../capturas/auditoria-0.4/charla.png) se pierden los ojos de Mariana. Una luz lateral tenue ayudaría a leer su cansancio. La radio tiene AM 790 impreso y el aviso dice AM 740.

El compresor que se corta y los golpes desde distintas paredes tienen funciones claras. Desde el portazo hasta el desenlace prácticamente todas las etapas activan una capa de tensión. Probaría unos segundos sin música antes del fijo, conservando la lluvia y el sonido de la heladera. Los sonidos de voz comparten volumen con los golpes y las capas de tensión con el ambiente. Separarlos facilitaría ajustar la mezcla.

**Medición local.** Godot 4.6.3, Apple M4 Pro, motor Compatibility, ventana 1152 × 648 y vista 3D 576 × 324. Cuatro segundos por vista tras 1,2 segundos de estabilización, sin pausa ni reloj acelerado. El 95 % de los cuadros tardó como máximo el tiempo indicado en la última columna.

| Vista | FPS medios | Tiempo de cuadro, percentil 95 |
|---|---:|---:|
| Portada | 60,9 | 18,5 ms |
| Caja | 60,0 | 18,0 ms |
| Playón | 60,0 | 17,9 ms |

Es una muestra corta con cámara quieta durante el juego. Queda medir caídas durante los cruces de vehículos y con muchos objetos en movimiento. La prueba acelerada de recorrido informó ocho recursos aún en uso al salir. Unifiqué su espera de apagado de audio con la de historia y las tres ejecuciones siguientes cerraron sin ese error. Godot sigue advirtiendo sobre la lectura directa de los PNG de las caras. Existe una ruta alternativa para texturas importadas. En esta revisión no se exportó.

## Próxima prueba a ciegas

Tres personas que no conozcan la estación, sin panel de desarrollo y sin explicaciones previas. Anotar cuándo encuentran la lista, qué intentan con el trapeador, cuándo llega Mariana, qué detalle les hace desconfiar y si reconocen la puerta correcta. Después preguntar qué creen que cambió por haber contado o callado lo de la alarma. Si dos personas se traban en el mismo paso, cambiar esa señal antes de sumar otra tarea.
