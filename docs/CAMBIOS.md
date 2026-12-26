# Cambios por versión

La versión del código sale de `config/version` en [project.godot](../juego/project.godot). [Volver al README](../README.md)

## 4.3.1 · Los textos y lo que se ve (spoilers)

Es la primera descarga para Windows desde la 4.1.4: trae también todo lo de la 4.1.5 a la 4.3.0.

- Se revisaron los textos de todo el juego, con diálogos más cortos y cotidianos.
- Lo que dice Nico coincide con lo que hay en pantalla. Las líneas sobre las cubiertas tajeadas, la puerta del baño, las huellas y la luz bajo la puerta esperan a que las mires.
- Las pisadas mojadas del miércoles tienen forma de suela. Con el corte del sábado se apagan también los carteles de la ruta y del shop.
- El sobre del viernes trae sólo las fotos de lo que Nico hizo en esa partida. Si evitó todos esos momentos, queda únicamente la de la casa.
- El diario distingue empezar los mensajes de Cami de leerlos hasta el final. También cambian según lo que pasó algunas frases de Julián, en la persecución y al entregarse. Si Nico huye, a Julián lo encuentran el domingo 19.
- Al terminar el mensaje de voz ya no aparece «Todo cerrado» ni suena un papel.
- Los carteles, el neón, el rótulo del monitor y la charla del café coinciden con el horario de la estación.
- Las ayudas del mapa y de los bolsillos muestran la tecla que corresponde a los controles elegidos.
- El [editor de guion](Editor-de-guion.md) se abre con un comando y tiene un paquete para Windows que no necesita instalar nada.

Conviene empezar una partida nueva: las anteriores no tienen guardados algunos de estos datos.

## 4.3.0 · El ritmo del turno

- El martes podés salir a explorar antes de hablar con Sergio, cargar combustible, cobrar y cerrar. Las cuatro acciones quedan a tu cargo. Las llamadas sí se pueden perder.
- La indicación de la ventanilla aparece con el cliente. En el tajamar se muestran juntas las dos opciones del celular rojo. Irma se corre si el marco de la entrada le tapa la cara.
- Las fotos del viernes se tomaron en el escenario del juego. La última noche, la distancia y el recorrido de Nico cambian cuándo habla Julián.
- En la pantalla de cierre, **Leer el diario** permite consultar las consecuencias de tus decisiones.

## 4.2.3 · Objetivo del turno

- Durante la historia, el paso actual queda arriba a la derecha. **Tab** abre los pendientes con más detalle y **M** abre el mapa.
- Los subtítulos se pueden apagar sin perder el objetivo. La esquina se despeja para las conversaciones, las secuencias y la persecución.

## 4.2.2 · MADRUGADA

- El título comparte el mismo dibujo en el arranque, el menú, las cargas, los créditos y el final. La última A forma la ruta del ícono.
- Para regenerar la marca, ejecutá `python3 -m herramientas.marca` desde la raíz con la variable `GODOT` apuntando al ejecutable del motor. Después importá el proyecto antes de exportar.

## 4.2.1 · La estación

- Las góndolas son más cortas. El pasillo junto a la pared oeste tiene 1,42 m de ancho.
- Desde la caja se puede cruzar el depósito en línea recta. Los útiles de limpieza quedan en una mesada baja. El baño tiene el centro libre y más espacio para entrar desde la parra.
- Junto al arroyo, el cartel de la estación señala la senda que vuelve al playón.
- El martes abre con tres planos de la casa de Nico. Se puede saltear la secuencia desde el primer cuadro.

## 4.2.0 · Más lugar para circular

- Hay más lugar para circular entre las góndolas y la caja. Cuando Aníbal entra a pagar, Sergio se corre al lado de la radio y deja libre el mostrador.
- Las puertas de las heladeras se deslizan y hay dos banquetas junto al vidrio del frente. La entrada del local y la del baño son más anchas.
- La gomería tiene el acceso despejado. El pilar de la luz queda fuera del giro de los vehículos y las tapas de los tanques están junto al surtidor 1.
- Una vereda conecta el playón con el baño y el patio. El farol del costado prende de noche cuando hay corriente.
- La cucha de Chiquito está detrás del local. Los cajones de retornables dejaron libre el camino al generador.

## 4.1.5 · Primer turno

- Sergio explica el trabajo. Aníbal pide $20 de súper, entra al local y paga en el mostrador. Una acción en el surtidor carga el monto exacto y otra en la caja cobra y da el vuelto.
- El primer cierre solo pide contar la caja y volver al auto. En los turnos siguientes, la libreta indica qué falta y reconoce si el baño ya está cerrado con llave.

## 4.1.4 · carga más corta

- La carga inicial compila una docena de sombreadores menos: los carteles, las luces sin sombra, el mate, la tele y el monitor, el maíz y los halos comparten programa con lo que ya se ve igual. Se ve todo como antes.
- Mientras carga no espera al refresco de la pantalla y empieza a leer la estación desde el primer cuadro. En una Mac con M4 Pro pasa de unos 17 s a unos 14,7 s.

## 4.1.3 · el monte cierra el cielo

- Sobre el sendero del fondo las ramas largas se arquean y se cruzan: un túnel de hojas que tapa casi todo el cielo, con huecos chicos. Sobre el claro y el tajamar el cielo sigue abierto.
- Los talas y algarrobos abren la copa en paraguas, con ramas largas que se tocan con las del vecino, y hay una segunda y tercera fila de árboles detrás del borde.
- Barba de viejo colgando de las ramas, enredaderas que trepan los troncos y cierran huecos, ramas secas hacia el camino y troncos caídos a los costados.

## 4.1.2 · el monte del fondo

- El monte detrás de la estación es cerrado: talas, molles, algarrobos, espinillos y chañares de distintas alturas, sotobosque de piquillín, chilca y renovales, y pasto, cardos, hojarasca y ramas en el piso.
- El sendero es tierra gastada: bordes rotos que se meten en el pasto, ancho que cambia, huellas de pisada, pasto en el medio, hojas, ramitas, raíces y piedras. La huella vieja está medio tapada y el claro ya no tiene placas.

## 4.1.1 · cámara más suave y portada sin tirones

- La cámara retro baja otro punto: menos grano, menos viñeta, menos color corrido y bordes menos curvos.
- La portada ya no se congela cuando pasa el auto, cae un relámpago o titila la luz del patio: todo eso se prepara detrás de la pantalla de carga.
- Planos de portada nuevos: los surtidores sin la cucha tapando medio cuadro, el auto pasando entero con sus faros desde la banquina y Nico sin la bici cortando el plano. Los cortes a negro son más cortos.

## 4.1.0 · el paisaje

- La estación sigue llana y el campo alrededor tiene relieve: un lomo al oeste con una huella que sube a un mirador, cerros más cerca, lomadas con monte enfrente y un arroyo con vado, playita y una vega para sentarse.
- Vegetación por especie en verde de noviembre (sauces y álamos en el arroyo, espinillos, molles, talas y algarrobos en las lomas), con pajonal y piedra.
- Paseos nuevos: se sale por un portillo en el alambrado del playón. Hay seis hallazgos de campo para el que explora; ninguno es de la historia.
- La estación tiene más vida: un árbol con banco y mesa, canteros, una Santa Rita en el patio, bebedero, refugio del colectivo y pájaros en el cable.
- `-- --sin-relieve` deja el mundo de la 4.0.3.

## 4.0.3 · cámara retro, un punto más suave

- La cámara retro curva menos los bordes, tiembla menos, tiene menos grano y renglones más finos. Se fueron las rayitas blancas que flotaban sobre la imagen.

## 4.0.2 · cámara retro

- Look nuevo y de fábrica: **Cámara retro**, una filmadora de cinta (lente que curva los bordes, color corrido, renglones, temblor, grano y negros lechosos). Se cambia en Ajustes → Imagen → Aspecto; Sobrio, Cinta y Consola siguen ahí. Quien ya tenía ajustes guardados pasa a este look una vez.
- En un equipo lento va por un camino barato, con una sola lectura por píxel.

## 4.0.1 · menos oscuro y menos sucio

- La capa de aspecto ensucia mucho menos adentro de la estación, oscurece menos los rincones y casi no cierra los bordes del cuadro. La noche ya no baja tanto lo que no tiene luz.
- El velo detrás del texto de los diálogos es más liviano: la escena se sigue viendo.

## 4.0.0 · «Ahora no»

Una campaña nueva que reemplaza a El Desvío. Cinco días en la estación de El Tala, del martes 14 al sábado 18 de noviembre de 2006. Nico tiene treinta años, llegó al pueblo un viernes y el martes empieza a trabajar.

- Cada día tiene su tarde, su noche y su cierre. Lo que Nico hace, contesta o deja pasar cambia lo que viene. Hay dos finales.
- El juego guarda al entrar a cada tramo. Una partida de El Desvío no se puede continuar en esta versión.
- La historia tiene violencia contra una mujer, acoso, amenazas y una muerte violenta. El aviso completo aparece al empezar.

Lo que quedó pendiente al cerrar la 4.0 está en [PENDIENTES.md](auditorias/4.0/PENDIENTES.md) **(spoilers)**.
