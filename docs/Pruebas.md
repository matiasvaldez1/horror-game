# El Desvío · Pruebas con spoilers

Desde la raíz, `python3 herramientas/verificar_demo.py` corre la regresión completa con Godot en modo headless. Para repetir sólo las incorporaciones de esta versión usá

```sh
python3 herramientas/verificar_demo.py --solo prueba_desvio prueba_desvio_indicios prueba_desvio_lectura prueba_desvio_retiro prueba_desvio_alcance prueba_desvio_barrio prueba_desvio_casa prueba_celular prueba_libreta prueba_memoria_barrio prueba_feria prueba_perro_entorno prueba_paisaje prueba_tareas prueba_ventanilla prueba_interior prueba_desvio_luz
```

## La batería en paralelo

```sh
python3 herramientas/verificar_demo.py --paralelo 6
```

Corre seis pruebas a la vez, con el mismo código de salida y un `<nombre>.log` por prueba, igual que de a una. Sin la opción (`--paralelo 1`) nada cambia: de a una, en orden alfabético y sobre la carpeta de datos de siempre.

- **Datos de usuario aparte.** Cada proceso arranca con un `HOME` temporal propio (`XDG_DATA_HOME` en Linux, `APPDATA` en Windows), así que `user://` cae en `<temporal>/<prueba>/Library/Application Support/Godot/app_userdata/Turno Noche` y no en la carpeta real: no se pisan guardados, `ajustes.cfg` ni `ritmo.csv`, y cada prueba empieza como una instalación nueva. La carpeta se borra al terminar la prueba. En macOS Godot 4.6.3 no mira `XDG_DATA_HOME`; lo que vale es `HOME`. En Windows no se probó.
- **Importación.** El juego no importa al arrancar y dos Godot no pueden importar el mismo proyecto a la vez. Antes de repartir (también de a una) el script revisa que cada `.import` tenga su destino en `juego/.godot/imported` y que la fuente no haya cambiado desde que se importó; si falta algo corre una sola vez `--headless --import` (unos 6 s, registro en `importacion.log`). Una copia recién bajada ya no necesita abrir el editor. Las pruebas no escriben en `juego/.godot`: quedó idéntica después de todas las corridas de abajo.
- **Las largas primero.** El orden sale de lo que tardó cada una en la corrida en paralelo anterior de esa copia (`juego/.godot/verificar_demo.json`, se escribe solo) y, si no hay, de la tabla `SEGUNDOS` del script. El piso de la batería es su prueba más larga: partir una prueba larga rinde más que subir N.
- **Inestable bajo carga.** La que falla acompañada se repite una vez sola al final. Si pasa, no cuenta como fallo y queda listada aparte como «inestable bajo carga», con el registro del primer intento en `<nombre>.paralelo.log`. Si vuelve a fallar, falló. Las pruebas con sonido son las candidatas: sin ventana el juego corre más rápido que el reloj y el audio va en tiempo real.
- **Solas al final.** La que necesita ventana o queda inestable más de una vez se anota en `SOLAS` (nombre y motivo) al principio del script: no se reparte y corre de a una después de las demás. Hoy está vacía.

Medido en la Mac (M4 Pro, 12 núcleos: 8 rápidos y 4 lentos) a batería y en bajo consumo, con entre uno y cinco Godot de otros trabajos corriendo a la vez (carga media de la máquina entre 2,4 y 17, contando la batería de pruebas). Los segundos valen para comparar entre sí; enchufada todo tarda menos. Segundos de reloj de la batería entera, tres corridas de cada una:

| A la vez | 3.0 (78 pruebas) | 4.0 en curso (63 pruebas, `0708e07`) |
| ---: | --- | --- |
| 1 | 355 · 353 · 354 | 289 · 277 · 278 |
| 4 | 102 · 100 · 98 | 73 · 73 · 73 |
| 6 | 74 · 76 · 69 | 72 · 69 · 73 |
| 8 | 57 · 56 · 54 | 72 · 75 · 72 |
| 12 | 44 · 47 · 47 | — |

Ninguna prueba falló ni quedó inestable en ninguna de las 27 corridas en paralelo, tampoco con dos baterías de a seis a la vez, sobre la misma copia o sobre dos (85 a 92 s cada una). En la 4.0 el piso lo pone `prueba_despistado` (65 s sola): de cuatro en adelante la batería tarda lo que tarda ella. La primera corrida de a una de la 4.0 incluye la importación.

**Recomendado: `--paralelo 6`.** Deja libres dos núcleos rápidos para los otros trabajos, cada prueba tarda entre un 10 y un 25 % más que sola (con doce, cerca de un 50 %) y pasar a ocho gana menos de 20 s en la 3.0 y nada en la 4.0. Con la máquina para uno solo, `--paralelo 8` también pasó limpio. Si una prueba empieza a aparecer como inestable, bajar N o anotarla en `SOLAS`.

## Recorrido de la 2.9.0

Elegí **Empezar** para ver el episodio. La exploración libre deja afuera las visitas y los mensajes de la historia. Usá un perfil de prueba si querés conservar una partida previa.

- **10:37, antes de entrar al shop.** Agarrá la pelota de la cucha, mantené el clic y soltalo hacia el playón. Chiquito tiene que traerla. Repetí sentado y durante una visita para comprobar que deja libre el paso.
- **En la bici.** Alterná el faro con Espacio de día y de noche, dos veces en cada caso. Probá girar parado, soltar W y frenar con S. La bici debe rodar sin mover los pedales. Para retroceder hay que mantener S después de frenar.
- **Camino al kiosco.** Abrí el mapa con M. Antes del cruce, mirá los puestos a un lado del camino y el corral al otro. Buscá a Raúl junto al alambrado y a Marta frente a la FM durante el día. Hacé una pregunta, despedite y volvé a hablarles. De noche esos dos lugares quedan vacíos.
- **16:20.** Llevá las bolsas al contenedor municipal frente al baño. Por detrás de la estación quedan los retornables. La salida de servicio debe seguir libre.
- **19:46.** Mirá las tapas verde y amarilla junto al baño. Con las manos libres pulsá E en cada una. La tapa se abre, la aguja se estabiliza y la lectura queda en Pendientes. Anotá las dos juntas en la planilla azul del depósito.

### Continuidad de la 2.9

- **Con el sobre en la mano**, volvé al título antes de salir y elegí Continuar. Escuchá la bocina al salir y mirá el timbre de la bici al subir. Repetí la carga después de guardar para comprobar que las pistas no se repitan.
- **En el cruce**, leé el cartel de la feria escolar antes de las 20:15. Volvé a leerlo después de hablar con Rubén. Mirá las dos entradas en Cosas mías y compará el aviso con lo que se ve desde el colectivo en los tres finales.
- **Lista de Sergio.** Probá reponer primero. La ayuda de la libreta debe seguir la caja. Terminá con el trapeador en la mano y verificá que el objetivo pase a hablar con Sergio.
- **03:12.** Cerrá el frente y mirá hacia la ventanilla durante el corte. Los dos golpes vienen del paño de al lado. Repetí mirando al depósito y comprobá que también se pueda atender.
- **03:16.** Con la decisión pendiente, dejá abierta la libreta un minuto. Repetí con el mapa y con las respuestas del libro. El plazo de 45 segundos sólo corre al volver al control de Nico. Una vez iniciado el forcejeo, leer ya no detiene el asedio.

### Otros controles del episodio

- Abrí el celular con **C**, contestá el mensaje de mamá, salí y continuá. Entrá a Enviados. Después de las doce de la noche, el historial se puede consultar aun sin señal.
- En Los Talas, escuchá la chata y hablá con Aníbal al detenerse. Revisá el frasco de miel, probá la picada, dales maíz a las gallinas y volvé a hablar con el abuelo después de jugar con el nieto.
- Después de la cabina, entrá a la casa frente a la plaza antes de volver a la estación. Probá otra vuelta sin almorzar. Compará las anotaciones personales, el mensaje de las 21:35 y el epílogo.
- Probá las guías encendidas y apagadas. Mojá el trapeador, limpiá, medí ambos tanques en distinto orden y retomá a mitad del trabajo. Usá la planilla azul para pasar las medidas. Con un solo tanque medido, el objetivo tiene que nombrar el que falta; quieto un minuto y medio, Sergio dice dónde están las tapas.
- **00:13.** Enderezá la flecha sin mirar el barro: la noche sigue igual y las huellas quedan como opcionales en Pendientes. Volvé al playón con el auto parado en el dos, descolgá la planilla roja y salí: el auto ya no está y no se oyó el motor. Revisá la cámara, después tomá un mate, un café, una birra, agua o un pucho afuera. Repetí sin tocar nada: quedate mirando el auto (se va rodando sin luces) y, en otra vuelta, no vuelvas del cruce. En todos los casos el fijo suena antes de los siete minutos.
- Corré `python3 herramientas/verificar_demo.py --solo prueba_trabas`: recorre cada tramo con alguien que no hace nada, se va lejos o toca todo lo que tiene cerca, y falla si un objetivo queda vacío o pasan más de 100 segundos sin pista.
- Desde el mismo lugar compará la tarde, la tormenta y el asedio. El efecto de cinta debe dejar legibles los textos. Controlá que el perro no tape diálogos ni repita el quejido en cada relámpago.

## Libreta, barrio y cámara

- Abrí la libreta con **Tab**. Recorré las cuatro hojas con **←** y **→**: Pendientes, Personal, Mapa y Conversaciones. Abrí el mapa con **M**. Con letra muy grande, comprobá que la última línea siga dentro del papel.
- **Conversaciones.** Antes de hablar con nadie la hoja lo dice. Después de Sergio y Elvira tiene que haber una línea por charla (no cada frase), con la hora y el nombre, la más nueva arriba. Con **E** (o un clic en «Quién») se lee de a una persona; en las otras hojas E sigue cerrando la libreta.

## El Nokio

- Abrí el celular con **C**: sale **apagado**, con el cristal negro. **E** lo prende: la antena suma rayitas y queda en reposo, con el operador, la hora, la fecha, la señal a la izquierda y la carga a la derecha. Cada tecla que apretás se hunde en el aparato y prende la luz de fondo, que se apaga sola a los nueve segundos.
- **Teclas.** **E** es la tecla de función izquierda (lo que diga su etiqueta), **Retroceso** la derecha, las flechas son la tecla de navegar (arriba y abajo eligen, ← vuelve, → acepta) y los números hunden su tecla. Con el mouse, un clic sobre cualquier tecla del aparato hace lo mismo: la verde llama o atiende, la roja corta y vuelve al reposo. Clic derecho vuelve; un clic fuera del aparato lo guarda.
- **Reposo.** Sin mensajes nuevos la tecla izquierda dice «Menú» y la derecha «Contact.». Con mensajes sin leer aparece el sobrecito, la izquierda dice «Leer» y lleva a la bandeja sin abrir ninguno; de ahí, ← vuelve al menú.
- **Menú.** De a una opción por pantalla, con su dibujo y el numerito. Prendé la **linterna** (la tecla izquierda dice «Prender» y después «Apagar»), cerrá el teléfono y caminá de noche por el playón; volvé a abrirlo para apagarla. La batería baja con las horas y más rápido con la linterna, pero nunca se apaga: con una sola raya avisa una vez al sacarlo.
- **Mensajes.** Un SMS largo se lee por pantallas: arriba a la derecha dice «1/2» y la flecha de «sigue»; la fecha va al final. En el aviso de la red, debajo de cada número va en negativo de quién es. Al responder se ve una respuesta por pantalla; la tachada se lee, con su raya, y no ofrece «Enviar».
- **Señal.** En el pueblo hay cuatro rayitas; en la estación, dos; en el fondo (el sendero, el claro, el tajamar) ninguna: el reposo dice «Sin servicio» con la antena tachada, y contestar o llamar muestra el cartel «Sin señal».
- **Llamadas.** Con el teléfono guardado, **C** atiende. Si suena con el aparato en la mano, el cristal dice quién llama: **E** o la verde atienden, Retroceso, la roja o el clic derecho cortan y queda en Perdidas.
- **Tono.** Elegí «Sólo vibrar» en Tono: la tilde pasa a esa fila.
- **Viborita.** Jugá con flechas o con 2, 4, 6 y 8 (el número se hunde en el aparato). No puede darse vuelta sobre sí misma. Al chocar guarda el récord; **E** empieza otra, clic derecho vuelve al menú y **C** guarda el teléfono.
- **De noche.** Afuera o en el apagón el cuerpo se ve oscuro, las teclas se aclaran en verde con la luz de fondo y el cristal casi no se lee cuando se apaga.
- `python3 herramientas/verificar_demo.py --solo prueba_celular prueba_nokio prueba_bandeja prueba_nokio_aspecto` lo recorre con las teclas y con el mouse y compara cada pantalla con la del kit. Las capturas del teléfono en el juego salen con `medicion/capturas_telefono.gd` (quedan en `capturas/4.0/nokio/juego/`) y lo que cuesta, con `medicion/medir_telefono.gd`.
- Camino al kiosco, leé los pedidos de miel, el menú de picadas y los avisos de FM Pampa Adentro. El objetivo tiene que seguir siendo llevar las fotos. Volvé de noche a la puerta del club para hablar con Tito.
- Después de hablar con Rubén, consultá la planilla roja colgada detrás de la caja y el monitor de la pared. Repetí en orden inverso. Al abrir la cinta tiene que aparecer el surtidor a las 17:15. Cambiá de toma con las flechas o la rueda. Usá **R** para pasar al vivo y regresar a la misma toma. Cerrá y reabrí el monitor. La ventanilla debe habilitarse recién después de revisar la planilla y las dos imágenes de la mañana.
- Guardá después de la visita al surtidor 2 y retomá. La grabación debe conservar la camioneta y la patente VDL 731. Si el archivo es anterior a la 2.7 y no tiene imagen, la pista se puede leer igual.

## Vecinos de la 3.0

- A la mañana, entrá al pueblo por la calle del kiosco y quedate en la vereda de enfrente: cuando la chata de Aníbal para en el kiosco, Elvira le discute el precio. En la segunda vuelta acercate a la ventanilla en medio de la discusión: tienen que cambiar de tema y saludarte.
- Hablá con Cacho en la plaza, a la tarde en la garita y a la noche en el club. Preguntale por el lobo y después hablá con el pibe y con Elvira: los dos tienen algo que decir de Cacho.
- Después de la cantera, hablale dos veces al cuñado de Elvira. Recién ahí habla de la chata de Beto, y poco.

## La siesta, la laguna y la noche de la 3.0

- **12:00, Mariana en la gomería.** Al volver del pueblo con lo del libro, Mariana está frente a la gomería con la rueda de auxilio. Hablale: tiene que quedar una línea en Conversaciones y, a la noche, saludar a Nico por el nombre. En la segunda vuelta no le hables: a la noche es una clienta más.
- **14:30, Chiquito.** Después de contarle a Sergio lo de la gomería sale la placa de la siesta. Seguí las pistas (la pelota en el atajo, Raúl, el nieto, el abuelo y Elvira) hasta el alambrado del fondo, pasando el club: los ladridos se callan de golpe al acercarse. Cortá la tanza con el facón, mirando al perro o al poste. Chiquito sale disparando y el turno empieza recién cuando Nico pisa el playón.
- **El que no sabe.** Repetí sin salir de la estación: a los seis minutos el objetivo se precisa, a los diez Chiquito vuelve solo. Repetí encontrándolo y sin cortar: a los dos minutos la tanza cede. En ningún caso queda trabado.
- **La laguna.** Por la huella del sur, pasando la tranquera de Los Talas. La caña está en la casilla; la carnada se corta con el facón, en el tarro de al lado. Sentate en el cajón de la punta del muelle, tirá, esperá a que la boya se hunda y recogé. A los pocos lances la línea se engancha en una llave con llavero verde: se lee de cerca y queda en la hoja Personal.
- **Chiquito desde la laguna.** En la siesta, caminá la orilla norte hasta ver a Chiquito del otro lado del alambrado. Desde ahí no se corta: Nico dice que hay que dar la vuelta por la tranquera. Quedate pescando con Chiquito ya suelto: el turno no empieza hasta que vuelvas.
- **De noche en el muelle.** Agua quieta, neblina, luz química en la boya y un farol enfrente que se apaga si te acercás. Si suena el Nokio con un privado, atendé sentado: Nico no se levanta ni pierde la línea.
- **De noche, sin dueño.** Entre el relevo y las 02:00 pasa uno por tramo, distinto en cada partida: el aullido (siempre), una pisada de más en el playón, la llamada muda, el camionero que saluda a «Nicolás», las vacas mirando a espaldas de Nico, el silbido atrás del local, el silencio fumando afuera. Ninguno pisa un diálogo ni llega en el minuto después de ver a Beto. A las 03:12 el campo se calla antes del golpe en el vidrio. En la hoja Personal queda sólo lo que pasó en esa partida.
- **Menús.** Portada, pausa, Ajustes, créditos y carga: texto sobre el fondo, sin cajas, y la opción elegida con una raya a la izquierda. Dejá la portada quieta 24 segundos: el texto se apaga y queda la estación. Pausá en la siesta: el subtítulo dice las 14:30.
- `python3 herramientas/verificar_demo.py --solo prueba_siesta prueba_laguna prueba_espontaneos prueba_menu prueba_convivencia` recorre todo esto, con los jugadores que no saben qué hacer incluidos.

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
