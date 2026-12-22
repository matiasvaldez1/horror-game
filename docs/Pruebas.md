# Ahora no · Pruebas con spoilers

«Ahora no» es la campaña de la 4.0: cinco días en la estación, del martes 14 al sábado 18 de noviembre de 2006. Reemplaza a El Desvío. El guion está en [CINCO-DIAS.md](diseno/CINCO-DIAS.md) y cuenta toda la historia: este documento también.

Desde la raíz, `python3 herramientas/verificar_demo.py` corre la regresión completa con Godot sin ventana. Lo que es de la campaña:

```sh
python3 herramientas/verificar_demo.py --paralelo 6 --solo prueba_martes prueba_miercoles prueba_jueves prueba_viernes prueba_sabado prueba_finales prueba_persecucion prueba_despistado prueba_dias_recorrido prueba_dias_guardado prueba_sustos prueba_copy
```

| Prueba | Qué mira |
|---|---|
| `prueba_martes` … `prueba_sabado` | Cada día de punta a punta, con sus ramas y sus omisiones. |
| `prueba_desvio_entrada` | Comprueba los planos de la casa, los textos, la luz al volver al playón y el salto desde el primer cuadro o a mitad de la secuencia. |
| `prueba_circulacion` | Barre el paso por el depósito, la parra y el baño con tres trayectorias paralelas. Recorre con el cuerpo de Nico los pasillos del local, la entrada de Irma, el depósito, el baño, la tranquera y el paso junto al generador. |
| `prueba_transito` | Revisa los giros de cinco vehículos y del Renault, la separación del pilar y la isla, el paso del pasajero, la bajada del chofer y el alcance de la manguera. |
| `prueba_finales` | Las 64 combinaciones de decisiones con los dos finales, las respuestas tachadas, los tres golpes, los planos de cierre y la consulta opcional del diario. |
| `prueba_persecucion`, `prueba_persecucion_azar` | Las cuatro arenas del sábado con cinco jugadores y veinte semillas por arena. |
| `prueba_despistado` | Los 24 tramos con el que no hace nada, el que se va lejos y el que toca todo. Cuenta como orientación el objetivo visible que coincide con el paso en curso. El martes debe esperar al jugador en la charla inicial, el despacho, el cobro y el cierre. |
| `prueba_dias_recorrido` | La campaña hasta la elección, con las acciones obligatorias del martes simuladas en sus zonas. |
| `prueba_dias_guardado` | Guardar, retomar y saltar al mismo punto dan lo mismo, en cada día. |
| `prueba_sustos` | Las dos capas (lo real y la culpa) nunca caen en el mismo minuto, sobre un recorrido de los cinco días. |
| `prueba_dias_dev_<día>` | Cada fila del panel F1 abre con objetivo y con Nico sobre piso. |
| `prueba_musica`, `prueba_musica_persecucion`, `prueba_musica_dias` | El director de la música y sus niveles; la persecución escuchada paso por paso (lo pedido es lo que hace Julián, nada entra antes, la revelación corta en seco, la captura trae su pieza); y los cinco días y los dos finales con lo que el guion dispara solo. |
| `prueba_aspecto`, `prueba_equipo` | La capa de aspecto (looks, perfil del equipo, capas de dibujo propias, la figura de la culpa sin tocar) y los ajustes según el hardware. |
| `prueba_rendimiento` | Lo que la optimización no puede romper: qué piezas se funden y cuáles no (lo guardado, lo nombrado, lo oculto), que la malla fundida trae todos los triángulos con la cara para afuera, la regla de «a la vista», la ayuda de pantalla y lo que apaga cada perfil (una sombra a la vez en Media, lo chico de adentro a lo lejos en Baja). |
| `prueba_relieve_plantas` | Lo plantado del relieve de la 4.1: cada especie está, el costo (seis mallas, un material, sombra sólo de las que no se ven), las cartas ralean con el perfil, nada crece en el fondo, en el pasillo del auto gris, en el cruce de Irma ni en la cuña de la fuga, el viento llega al sombreador y lo que reverdece no toca lo que rodea al fondo. |
| `prueba_relieve` | El relieve de la 4.1: todo lo que se pisaba sigue en cero; el paseo a pie y en bici (portillo, mirador, vega, playita, rincón y vuelta) sin trabarse; los límites no dejan salir; el auto gris se ve desde la caja, la ventanilla, el playón y el mirador y ningún paseo lo espanta; nada corta una visual ni la cuña de la fuga; el arroyo no toca el fondo; el relleno del sol bajo (cero de tarde y de noche, sólo en el terreno del relieve); lo plantado y el agua en las muestras de carga. Con `TN_SIN_RELIEVE=1`, que el mundo es el de la 4.0.3: sin relieve, sin paseos, sin la vida del playón y con la sierra de antes. |
| `prueba_arroyo` | El agua por su traza y sin una luz nueva; pisarla frena y suena a charco, y sobre las piedras de un vado no; la barranca se baja y no se sube; se oye antes de verla y más cerca más fuerte, y en la estación y en el fondo de la persecución no se oye; el coro de la noche calla donde está Nico; todo calla con el silencio del campo y con la veda; con lluvia crece. |
| `prueba_paseos` | Comprueba que las flechas apunten al siguiente tramo de la senda. Nada de lo puesto corta una visual; el portillo arranca cerrado, se abre con la tecla y cede al que lo empuja; se llega al mirador y se vuelve con el motor de Nico; los dos asientos sientan y desde el banco se ve el auto gris sin espantarlo; los seis hallazgos dicen su línea, cuentan una vez, quedan en «Cosas mías» y en la partida; los límites dicen la suya; con Nico sentado en el mirador cinco tramos terminan solos. |
| `prueba_estacion_vida` | La vida del playón no estorba: 259 lugares y 79 recorridos de los guiones libres de todo lo sólido, las curvas de cada visita, el perro llega a sus rincones, el auto gris visible desde trece puestos, el primer plano de cada plano de la portada y de «entrega», nada en el fondo, lo que se usa responde, las torcazas, el costo y los perfiles bajos. Con `TN_SIN_VIDA=1` (o sin relieve), que no queda nada armado. |

El paisaje de la 4.1 tiene dos interruptores para comparar: `TN_SIN_RELIEVE=1 python3 herramientas/verificar_demo.py --paralelo 6` corre la batería sobre el mundo de la 4.0.3 (sin relieve, plantas, arroyo, paseos ni vida del playón) y `TN_SIN_VIDA=1` deja sólo el playón de antes. Las dos tienen que dar verde.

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

## Recorridos con ventana

Cada día tiene un jugador automático que camina, apunta y aprieta las teclas de verdad, y guarda cuadros de la ventana del juego. No reemplazan a una persona: van derecho y no dudan.

```sh
J="./Jugar El Desvío.command" ; V="--windowed --always-on-top --resolution 1152x648 --audio-driver Dummy"
"$J" $V --fixed-fps 30 --script res://pruebas/prueba_luces.gd
"$J" $V --script res://medicion/recorrido_martes.gd    -- --velocidad 6 --calidad Alta --salida /tmp/martes
"$J" $V --script res://medicion/recorrido_miercoles.gd -- --ritmo 4 --calidad Alta --salida /tmp/miercoles
"$J" $V --script res://medicion/recorrido_jueves.gd    -- --escala 4 --calidad Alta --salida /tmp/jueves
"$J" $V --script res://medicion/recorrido_viernes.gd   -- --ritmo 4 --calidad Alta --salida /tmp/viernes
"$J" $V --fixed-fps 30 --script res://medicion/recorrido_sabado.gd -- --final entrega --calidad Alta --salida /tmp/sabado
"$J" $V --fixed-fps 30 --script res://medicion/recorrido_sabado.gd -- --final huida --desde sab_deposito --perfil evade --negar --salida /tmp/sabado
```

Corré la prueba de luces también con ventana. Así se arman el auto de portada y el monitor de seguridad, y se comprueba que el neón tenga luz propia y que el monitor deje de dibujar cuando Nico está de espaldas. El aviso de calidad desconocida «ultra» es intencional.

El recorrido del sábado necesita `--fixed-fps 30`. Sin eso el reloj del guion corre más rápido que la letra y que los planos del final, y falla en la elección. Los recorridos aceptan `--calidad Baja`. Salen con 1 si el día no cierra o si Godot dejó un error.

## Qué mirar a mano, día por día

Elegí **Empezar**. Con **F1** (sólo en el proyecto, no en el EXE) la pestaña **Escenas** salta a cualquier paso de cualquier día con un perfil de decisiones ya tomadas (enfrenta, evade o mixto), y la pestaña **Trama** muestra las seis decisiones, lo que quedaría tachado en la confesión y deja forzar un susto, cortar la luz o mover la persecución.

**Martes 14 · primer turno**

- Empezá frente al auto con Chiquito. Esperá cinco minutos al lado del auto. El objetivo de hablar con Sergio debe seguir activo. Acercate, usá la tecla de interacción y comprobá que la hoja del mostrador coincida con lo que te pide.
- Probá usar el surtidor antes de que estacione la camioneta. Cuando Aníbal pida $20 de súper, usá el surtidor 2 una vez. El importe debe parar en $20 aunque vuelvas a tocar la tecla.
- Volvé al local antes que Aníbal. Tiene que entrar por la puerta, dejar $50 en el mostrador y esperar. Probá guardar y retomar ahí.
- Apuntá a la registradora, el cajón, el billete o el cliente. Un toque cobra y devuelve $30. Aníbal vuelve a la camioneta y Sergio se despide.
- El celular queda prendido. Comprobá los cinco mensajes y la fila de Cami. Probá las tres respuestas a mamá, el SMS de las 22:04 si no atendés y la omisión.
- A las 22:50 suena el fijo. Si no atendés, vuelve a sonar 25 segundos después. Si lo dejás pasar las dos veces, Sergio lo comenta el miércoles.
- Contá la caja y volvé al auto. El cierre cambia con lo hecho. Al empezar el miércoles vuelve la lista habitual.

**Miércoles 15 · algo no cierra**

- El mensaje de las 18:12 y, al cerrar el teléfono, «Julián no es amigo mío.».
- La misión del perro: la tranquerita, las huellas con la linterna, el paredón, la bifurcación, el tala caído (hay que agacharse) y el claro, donde Chiquito escarba.
- **Las dos capas tienen que leerse como dos cosas.** Al agarrar el collar, la figura quieta entre los árboles: sin sonido, y el perro no la mira. Un minuto después, pasos atrás: se oyen, y el perro es el primero en notarlos. Si la alumbrás, queda una rama con una bolsa.
- Quedate quieto: a los 100 segundos hay pista, a los 6 minutos Chiquito viene a buscarte y a los 10 vuelve solo. La línea de doña Irma («nunca se mete ahí») no se pierde.
- De noche: el auto gris enfrente (mirarlo, cruzar y encontrar la colilla, o esperar a Cacho) y la clienta del baño: «Es un minuto.», las pisadas mojadas que no se pueden trapear, el baño que estaba con llave.
- Al ver y agarrar la pala no tiene que reaparecer el pensamiento anterior sobre Chiquito. El baúl entreabierto y la pala: volver a tapar (hay un flash en la tranquerita), mirar y cerrar, o no mirar.

**Jueves 16 · siluetas**

- Andá directo a la caja sin leer el SMS. Sergio no ofrece una charla vacía. Cuando llegue el mensaje, comprobá que tanto el HUD como Tab te remitan al celular.
- Doña Irma cuenta que preguntaron «si andabas solo o con una chica», con Sergio oyendo.
- El corte: sacá el Nokio a oscuras. Sale en Borradores, el cursor escribe «Yo no quise» y lo borra, una sola vez. Las pilas, la casilla con el candado abierto y el generador (canilla, cebador, tirar).
- La noticia: subí el volumen, cambiá de canal o no toques nada. La foto es la clienta del baño y el paredón es el de ayer.
- 22:50: la alarma en el armario. El teléfono rojo en la mochila. En el paredón, tirarlo o guardárselo; darse vuelta sin elegir también es guardárselo.
- El cierre: no deja irse con la llave del pilar baja.

- En la orilla, probá llegar con la linterna y sin ella. Al elegir qué hacer con el celular rojo no hace falta apuntar al agua. Comprobá que la linterna quede en la mano y que vuelvan sus controles al terminar.

**Viernes 17 · escalada**

- Acercate a Irma desde el centro y los lados de la entrada con la puerta abierta y cerrada. Se tiene que ver la cara. Revisá las copias del sobre, el dorso y el zoom con ambos antecedentes del miércoles.

- Sergio no mira a Nico en todo el tramo. Los tres mensajes de la madre: «Fui yo.» se ve tachada y no se puede mandar.
- El sobre con las copias (cuatro, o cinco si el miércoles volvió con la pala), las cubiertas con Julián en la Cámara 2, el volante en la columna del surtidor.
- **En el monitor nunca sale Camila.** Con ella junto al surtidor, el monitor muestra el playón vacío. Si te acercás, parpadea la marquesina y no hay nadie.
- La lista de cierre termina en «Los mensajes.»: el Nokio sube solo. Abrir (el hilo entero y, una sola vez, la casilla), borrar todo o guardar el teléfono.
- No hay auto: se va a pie, con la mochila.

**Sábado 18 · el clímax**

- Tito y las gomas, la nota de Sergio (con un renglón más si el volante quedó pegado), el pasaje de la madre.
- 21:15, el apagón. El generador sin capuchón. El fijo: es la primera vez que Julián habla.
- La persecución, en cuatro arenas: la estación, el depósito (la revelación: «Esta es la mochila de Cami»), el sendero y el tajamar. **«¡DECIME DÓNDE LA DEJASTE!» tiene que oírse de cerca**, en la tranquerita. Ella aparece de espaldas, con Julián ahí: él no la ve. **El sendero tiene que poder caminarse con la sola pantalla del Nokio.**
- Corré y repetí escondiéndote. Al llegar al tajamar, Julián debe alcanzarte sin sumarte al final el tiempo que ganaste en el sendero. La captura es siempre en el paredón. La elección no tiene reloj: sin entrada no hay final, y Julián insiste cada 40 segundos.

## Los dos finales

| | ENTREGARSE | HUIR |
|---|---|---|
| Cómo se elige | «En el monte. Yo te llevo.» | «Estirar la mano hasta la linterna.» y tres veces «Pegar», una por pulsación. |
| Qué probar | La confesión con sus tachadas según cuánto enfrentó (con 0 o 1, sólo «…»). «Perdoname.» está siempre tachada. El teléfono como prueba, si lo guardó o si lo tiró. «Ayudar» no ayuda: «No la toques.» | Negar una vez antes. Entre golpe y golpe no pasa nada solo. «Arrancar» y las tres llamadas de «Mamá». |
| Cómo termina | Dos placas, el amanecer y los SMS de la madre. El primero depende de la respuesta del viernes. | Tres llamadas en la ruta y la vibración sobre negro. |

En ambos finales, abrí **Leer el diario**, verificá los hechos correspondientes a esa partida y volvé con Esc o con el botón. No hay un límite de tiempo para leer. En los dos el guardado se borra y la pantalla de cierre lleva la línea de ayuda (144).

## Dos vueltas para contrastar decisiones

| Decisión | Enfrenta | Evade |
|---|---|---|
| Mar · la madre | «Por lo de Cami. No quiero hablar.» | «Por la plata» o no atender. |
| Mié · Sergio | «De una mujer.» | «Debo plata», el chiste o callar. |
| Mié · la pala | Mirar el baúl y cerrarlo. | Volver a tapar, o no mirar. |
| Jue · la noticia | Subir el volumen. | Cambiar de canal o no tocar. |
| Jue · el teléfono de ella | Guardárselo. | Tirarlo al tajamar, o no abrir el armario. |
| Vie · los mensajes | Abrir el hilo. | Borrarlos o dejarlos cerrados. |

No hay puntaje a la vista. Lo que cambia es lo que Nico puede decir en ENTREGARSE, una línea de cada cierre de día, las tarjetas del final y el último SMS.

## Juego limpio

Nico no le miente a quien juega: omite, corta o tacha. La revisión clave por clave está en [JUEGO-LIMPIO.md](auditorias/4.0/JUEGO-LIMPIO.md). Si cambiás un texto en su voz, releé las reglas del principio de ese archivo.

## La libreta

- Abrí la libreta con **Tab**. Recorré las cuatro hojas con **←** y **→**: Pendientes, Personal, Mapa y Conversaciones. Abrí el mapa con **M**. Con letra muy grande, comprobá que la última línea siga dentro del papel.
- **Conversaciones.** Antes de hablar con nadie la hoja lo dice. Después de Sergio y doña Irma tiene que haber una línea por charla (no cada frase), con la hora y el nombre, la más nueva arriba. Con **E** (o un clic en «Quién») se lee de a una persona; en las otras hojas E sigue cerrando la libreta.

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

## Rendimiento

Con ventana, sin vsync, la Mac enchufada y la ventana a la vista:

```sh
caffeinate -d "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd -- --presupuesto --calidad Alta --csv /tmp/alta.csv
caffeinate -d "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_tirones.gd -- --calidad Alta --csv /tmp/tirones_alta.csv
```

Y lo mismo con `--calidad Baja`. Las dos salen con 1 si algo pasa su tope. Qué mide cada una y los números del cierre de la 4.0 están en [Rendimiento.md](Rendimiento.md).

## Antes de distribuir

- Nadie jugó la campaña entera a mano todavía: los recorridos son automáticos. Jugar una partida por cada final, en Alta y en Baja, en Windows real.
- Verificar que los nombres (Camila y Julián Iriarte) no coincidan con una víctima real y revisar con alguien de derecho penal las tarjetas de ENTREGARSE (homicidio simple, 2008, la ley de 2012).
- Comprobar que el EXE no trae el panel F1 y que la versión de la pantalla de cierre coincide con la del preset.

## Editor local de guion

Desde la raíz, ejecutá `python3 herramientas/editor/test_guion.py` o `py -3 herramientas/editor/test_guion.py` en Windows. Compara la lectura con el validador, comprueba los recursos de la vista previa y ensaya notas, guardado, restauración, variables y conflictos en archivos temporales.
