# El Desvío · Pruebas con spoilers

Desde la raíz, `python3 herramientas/verificar_demo.py` corre la regresión completa con Godot en modo headless. Para repetir sólo las incorporaciones de esta versión usá

```sh
python3 herramientas/verificar_demo.py --solo prueba_desvio prueba_desvio_alcance prueba_desvio_barrio prueba_desvio_casa prueba_celular prueba_libreta prueba_memoria_barrio prueba_feria prueba_perro_entorno prueba_paisaje prueba_tareas prueba_ventanilla prueba_desvio_luz
```

## Recorrido de la 2.8.2

Elegí **Empezar** para ver el episodio. La exploración libre deja afuera las visitas y los mensajes de la historia. Usá un perfil de prueba si querés conservar una partida previa.

- **10:37, antes de entrar al shop.** Agarrá la pelota de la cucha, mantené el clic y soltalo hacia el playón. Chiquito tiene que traerla. Repetí sentado y durante una visita para comprobar que deja libre el paso.
- **En la bici.** Alterná el faro con Espacio de día y de noche, dos veces en cada caso. Probá girar parado, soltar W y frenar con S. La bici debe rodar sin mover los pedales. Para retroceder hay que mantener S después de frenar.
- **Camino al kiosco.** Abrí el mapa con M. Antes del cruce, mirá los puestos a un lado del camino y el corral al otro. Buscá a Raúl junto al alambrado y a Marta frente a la FM durante el día. Hacé una pregunta, despedite y volvé a hablarles. De noche esos dos lugares quedan vacíos.
- **16:20.** Llevá las bolsas al contenedor municipal frente al baño. Por detrás de la estación quedan los retornables. La salida de servicio debe seguir libre.
- **19:46.** Mirá las tapas verde y amarilla entre la bici y el baño. Con las manos libres pulsá E en cada una. La tapa se abre, la aguja se estabiliza y la lectura queda en Pendientes. Anotá las dos juntas en la planilla azul del depósito.

### Otros controles del episodio

- Abrí el celular con **C**, contestá el mensaje de mamá, salí y continuá. Entrá a Enviados. Después de las doce de la noche, el historial se puede consultar aun sin señal.
- En Los Talas, escuchá la chata y hablá con Aníbal al detenerse. Revisá el frasco de miel, probá la picada, dales maíz a las gallinas y volvé a hablar con el abuelo después de jugar con el nieto.
- Después de la cabina, entrá a la casa frente a la plaza antes de volver a la estación. Probá otra vuelta sin almorzar. Compará las anotaciones personales, el mensaje de las 21:35 y el epílogo.
- Probá las guías encendidas y apagadas. Mojá el trapeador, limpiá, medí ambos tanques en distinto orden y retomá a mitad del trabajo. Usá la planilla azul para pasar las medidas.
- Desde el mismo lugar compará la tarde, la tormenta y el asedio. El efecto de cinta debe dejar legibles los textos. Controlá que el perro no tape diálogos ni repita el quejido en cada relámpago.

## Libreta, barrio y cámara

- Abrí la libreta con **Tab**. Cambiá entre pendientes y notas personales con **←** y **→**. Abrí el mapa con **M**. Con letra muy grande, comprobá que la última línea siga dentro del papel.
- Camino al kiosco, leé los pedidos de miel, el menú de picadas y los avisos de FM Pampa Adentro. El objetivo tiene que seguir siendo llevar las fotos. Volvé de noche a la puerta del club para hablar con Tito.
- Después de hablar con Rubén, abrí la planilla y el monitor junto a la caja. Repetí en orden inverso. Usá **R** para alternar entre el vivo y el cuadro de las 17:15. Cerrá el monitor y volvé a abrirlo. El siguiente paso es volver a la ventanilla una vez revisadas las dos pistas.
- Guardá después de la visita al surtidor 2 y retomá. La grabación debe conservar la camioneta y la patente VDL 731. Si el archivo es anterior a la 2.7 y no tiene imagen, la pista se puede leer igual.

## Dos vueltas para contrastar decisiones

| Momento | Primera vuelta | Segunda vuelta |
| --- | --- | --- |
| Kiosco | Acercar la foto con F hasta leer VDL 731. Darla vuelta con X y volver a verla. | Seguir la charla sin tocar la foto. |
| El Tala | Preguntar por la cantera a Lito. Volver a hablar con los vecinos y probar otro tema. | Ir directo al mecánico. Nico todavía desconoce quién vive en la casa de la radio. |
| Beto | Preguntar por la patente y comprobar el corte llamando a Elvira desde el fijo. | Nico no debería preguntar por una patente que nunca leyó. |
| Caja | Elegir mal a propósito. Salir y volver a la partida antes de resolver. Se conserva la complicación. | Resolver a la primera. Entre la familia y el Clio sólo debe haber una incidencia por turno. |
| Cantera | Dejar la bici cerca de la cabina, con espacio a los costados. Si cae, levantarla y subir. | Llegar a pie. La bici que quedó en la estación debe seguir en su lugar. |
| Asedio | Mirar la cámara lateral. Esconder la planilla antes de que entre Beto y dejarlo pasar. Busca el papel y se va sin él. | Dejar la planilla a la vista y la puerta sin trabar. Comprobar el robo. |
| Amanecer | Desviar un solo auto de los dos primeros y no advertirle a Mariana. El auto de la grúa debe coincidir con el parte y estar sin ruedas. | Encaminarlos a ambos por la ruta. En el primer plano queda Sergio junto a la ventanilla. |

## Antes de distribuir

- Revisar la foto en una exportación. El archivo `afiches/cumple.svg` se lee como texto y requiere que el importador quede en `keep`.
- Probar el salto durante la grúa y durante el colectivo. Revisar que se apague el motor y que aparezcan las tarjetas del final.
- Guardar en la 2.5.4 durante la carga del Clio. Retomar en la versión actual, terminar la carga, cobrar y comprobar que el registro siga teniendo las dos indicaciones anteriores.
- Jugar en Windows real para evaluar audio, movimiento y rendimiento. Leer el paquete incrustado desde macOS sólo verifica su contenido y la lógica.
