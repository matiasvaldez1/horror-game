# El aspecto del Nokio

Cómo se ve el teléfono de Nico y cómo se usa el kit que lo dibuja. El kit **está conectado**: `juego/celular.gd` lleva la lógica y las teclas y ya no dibuja nada. La sección [Cómo está conectado](#cómo-está-conectado-en-celulargd) dice qué pantalla del kit muestra cada modo, cómo se reparten las teclas y qué cuesta.

| Archivo | Qué es |
|---|---|
| `juego/nokio_fuente.gd` | La letra: una fuente de mapa de bits propia, dibujada punto por punto en el código. Fina y gruesa, con ñ, tildes, ü, ¿ y ¡. Mide textos y los parte en renglones. |
| `juego/nokio_lcd.gd` | El cristal: un lienzo de 96 × 65 puntos de dos tintas con primitivas (texto, título con numerito y flecha, lista con la fila elegida en negativo, etiquetas de las teclas de función, íconos, señal, batería, páginas). Lo muestra ampliado sin suavizar, con rendija, sombra del punto y luz de fondo. |
| `juego/nokio_pantallas.gd` | Las pantallas armadas: apagado, encendiendo, reposo, menú, lista, leer, escribir, borrador, aviso, llamada y viborita. Reciben los textos en un diccionario; no leen el guion. |
| `juego/nokio_carcasa.gd` | El cuerpo y el teclado. Lleva el cristal adentro (`lcd`). Hunde la tecla apretada, dice qué tecla hay bajo el puntero y encuadra el teléfono para que el borde del lienzo no parta una tecla. |
| `juego/medicion/capturas_nokio_aspecto.gd` | Muestrario con datos de ejemplo: saca las capturas y arma la lámina. No arranca el juego. |
| `juego/pruebas/prueba_nokio_aspecto.gd` | Prueba del kit, sin el juego. |
| `juego/celular.gd` | El aparato de la campaña: modo, selección, bandeja, llamadas y teclas. Pinta el cristal con las pantallas del kit. |
| `juego/medicion/capturas_telefono.gd` | El teléfono de verdad, en el juego y manejado con sus teclas: una captura por pantalla en `capturas/4.0/nokio/juego/`. |
| `juego/medicion/medir_telefono.gd` | Lo que cuesta: sacarlo, apretar teclas y tenerlo quieto. |
| `juego/pruebas/prueba_celular.gd`, `prueba_nokio.gd` | El aparato en el juego: compara lo que muestra el cristal con la pantalla del kit dibujada aparte. |

El muestrario no se llama `capturas_nokio.gd` porque ese archivo ya existe y es del paquete «nokio», que lo está rehaciendo: pisarlo era chocar con ese equipo.

## Referencias

Lo que se miró, y qué se tomó de cada cosa.

| Fuente | Qué dice | Qué tomamos |
|---|---|---|
| [Nokia 1100, Wikipedia](https://en.wikipedia.org/wiki/Nokia_1100) y [ficha de GSMArena](https://m.gsmarena.com/nokia_1100-512.php) | Barra de 106 × 46 × 20 mm, 86 g. Cristal monocromo de 96 × 65 puntos, cuatro renglones de texto, luz de fondo verde. Tapas intercambiables de varios colores. Costados antideslizantes, frente a prueba de polvo. Linterna. 50 mensajes. Una sola tecla de función. | La proporción del cuerpo (alto y angosto, cerca de 1 : 2,2), el cristal de 96 × 65, los cuatro renglones, el verde amarillento de la luz, la tapa de color cambiable sobre un cuerpo oscuro. |
| [Foto de frente del 1100](https://commons.wikimedia.org/wiki/File:Nokia1100_new.jpg) (Wikimedia Commons) | Tapa azul, frente plateado alrededor del parlante y del cristal, ranuras del parlante arriba, cristal chico y apaisado (alrededor de la mitad del ancho del cuerpo), números grandes y letras chicas en las teclas. | Que el cristal sea chico respecto del cuerpo, el frente plateado, las ranuras, la leyenda de las teclas. |
| [Nokia 1110, Wikipedia](https://en.wikipedia.org/wiki/Nokia_1110) y [foto](https://commons.wikimedia.org/wiki/File:Nokia_1110_DG_01.jpg) | 104 × 44 × 17 mm, 96 × 68 puntos. Dos teclas de función con una raya azul, tecla de navegar rectangular en el medio, llamar (verde) y cortar (rojo) debajo. | La disposición de las teclas de arriba: dos de función, navegar al medio, llamar y cortar. |
| [Foto del Nokia 1600](https://commons.wikimedia.org/wiki/File:Nokia1600.png) (Wikimedia Commons) | Pantalla en reposo: reloj grande de trazo grueso y la fecha debajo. | El reloj grande en reposo y la fecha en letra fina. |
| [Nokia 3310, Wikipedia](https://en.wikipedia.org/wiki/Nokia_3310) | 84 × 48 puntos y cinco renglones. Mensajes largos de hasta 459 caracteres. La viborita. | Que un mensaje largo se lee por partes, y la viborita en el cristal entero. |
| [Series 30, Wikipedia](https://en.wikipedia.org/wiki/Series_30) | La interfaz de los equipos más baratos: monocroma, una tecla de función hasta el 1110 (2005), que trae dos. | Dos teclas de función con su etiqueta en el renglón de abajo. |
| [Manual del 1100, «Display and standby mode»](https://www.manualsdir.com/manuals/489767/nokia-1100.html?page=12) | En reposo se ve: la red o el operador, la intensidad de la señal, la carga de la batería y la función actual de la tecla. | Reposo con operador arriba, señal a un costado, carga al otro y la etiqueta de la tecla abajo. |
| Guía del 1600 (resumen de búsqueda de `nokia-1600.helpdoc.net`, sin leer la página entera) | Al recibir mensajes, el reposo muestra la cantidad y un ícono. | El sobrecito en reposo. |

Convenciones de la época que no salen de una fuente puntual sino del encargo y de cómo eran esos equipos: el título arriba en gruesa con el numerito de posición a la derecha («1-1»), el menú principal de a una opción por pantalla con su dibujo, la fila elegida en negativo, la guía de desplazamiento contra el borde derecho, la flecha de «sigue» pegada al contador de páginas, la fecha al final del mensaje, las etiquetas de las teclas abreviadas con punto («Selec.», «Opcs.»), el lápiz con el modo («Abc») y la cuenta de caracteres que quedan en el editor, las marcas en hilera arriba a la izquierda, y las rayas de señal y de carga en escalera contra los bordes.

### Qué no copiamos

- **Ni el nombre ni el logo, ni dónde va.** La marca es «Nokio» (`movi.marca`). No va en versales espaciadas y centradas debajo del parlante: está impresa chica, en minúscula e inclinada, en la esquina de abajo a la izquierda del vidrio, con la Barlow del proyecto y no con la tipografía de ningún fabricante.
- **Ninguna letra propietaria.** La fuente del cristal está dibujada acá, punto por punto, en `nokio_fuente.gd`. Comparte con cualquier matriz de la época la caja de cinco por siete; las formas son propias.
- **La silueta exacta de ningún modelo.** El cuerpo sale de una fórmula (`_media()` en `nokio_carcasa.gd`): hombros redondos, cintura y base más angosta. Las teclas son doce óvalos sueltos y no la alfombra continua del 1100, la tecla de navegar es una almohadilla lisa de cuatro flechas sin botón en el medio, las ranuras del parlante son tres y el frente plateado termina en una curva propia.
- **La raya azul de las teclas de función**, que es seña de una casa más que de la época: acá llevan una rayita en relieve, gris, sin tinta.
- **Ningún dibujo ni animación de arranque** de un fabricante: el arranque es un dibujo propio, una antena que busca red y va sumando rayitas, con la marca chica debajo. No arranca con la marca sola en mayúsculas grandes.
- **Ningún operador real.** El muestrario usa «AUSTRAL» como ejemplo; el nombre definitivo lo decide el dueño.

## Medidas y decisiones

- **Todo se mide en puntos del cristal.** El cuerpo mide 160 × 344 (1 : 2,15) y el cristal 96 × 65, es decir el 60 % del ancho y el 11 % del frente. Antes la pantalla ocupaba el 41 % del frente.
- **Escala 3 por defecto.** Un punto del cristal mide 3 × 3 puntos del lienzo de 1152 × 648; en una ventana de 1920 × 1080 son 5. El teléfono mide 480 × 1032, así que no entra entero: se cuelga de arriba y se ven el parlante, el cristal, las teclas de función y la primera fila de números, como sostenido cerca de la cara. `encuadrar()` lo baja lo justo (queda a 25 puntos del borde de arriba del lienzo) para que el borde de abajo caiga en el hueco entre la primera y la segunda fila de números y no por el medio de una tecla; los huecos posibles los da `cortes()`. Con escala 1,8 entra entero.
- **Cuánto se lee.** En fina entran unas 16 letras por renglón y en gruesa unas 13. Con título son cuatro renglones (`RENGLONES`); sin título, cinco. Un SMS de 160 caracteres son tres pantallas.
- **Dos grosores.** La gruesa (trazo de dos puntos) va en títulos, listas, etiquetas de teclas, nombres y carteles. La fina va en el cuerpo de los mensajes, en la fecha y en el numerito, que es como se leían. La gruesa no se dibuja aparte: sale de la fina corriendo cada trazo un punto (`_engrosar`), salvo las de `HOJAS_GRUESAS`, que corridas quedaban anchas o con los palos pegados y están dibujadas a mano: M, N, W, Ñ, A, Á, G, K, Q, R, m, w, n, ñ, r, u, ú, ü y 4. Ninguna letra ni número grueso pasa de siete puntos.
- **Formas de la letra.** La A termina en punta (con techo plano se confundía con una R sin pata), la D tiene el lomo comido en dos filas y el cero es un punto más angosto que la O, para que «18:00» y «O» no sean el mismo dibujo. La m gruesa tiene tres palos separados por un punto, con la muesca entre los dos arcos.
- **El cristal.** Fondo gris verdoso sin luz y verde amarillento con luz. Los puntos son cuadraditos separados por una rendija; entre dos puntos prendidos la rendija casi se cierra, así una zona en negativo se ve llena. Cada punto tira una sombra corrida abajo y a la derecha. El punto apagado se adivina. La luz no llega pareja a los bordes.
- **La luz de fondo** se prende con cualquier tecla (`tocar()`), dura `LUZ_DURA` (9 s) y se va en `LUZ_APAGA` (0,8 s). De día casi no cambia la pantalla; de noche es lo único que se ve, y sin ella el cristal queda casi negro.
- **Las etiquetas de las teclas** van siempre en gruesa: el renglón de abajo no cambia de letra de una pantalla a otra. Entre las dos quedan por lo menos diez puntos (`AIRE_TECLAS`), para que «Atender» y «Cortar» no se lean como una frase. El tope es de 84 puntos entre las dos, unas once o doce letras. Si no entran, `teclas()` abrevia sola la más larga con un punto, como esos equipos: cinco letras o menos y sin vocal delante del punto («Responder» pasa a «Resp.», «Atender» a «Atend.», «Seleccionar» a «Selec.»). Si la abreviatura automática no gusta, conviene cargar la corta en `textos.md`.
- **La señal y la carga** son cuatro rayas chatas en escalera: cuatro puntos de alto, y de ancho 2, 4, 6 y 8 de abajo hacia arriba, con la antena o la pila al pie.
- **Las listas** muestran cuatro filas de once puntos: diez de negativo y uno de aire. Entre la última fila y las etiquetas quedan dos puntos libres. El dato de la derecha (una fecha corta, «13/11») sólo se escribe si el nombre entra entero a su lado: «Mamá», «Casilla», «Julián» y «Sergio» la llevan; «Número privado» no. La guía de desplazamiento mide dos puntos de ancho.
- **El cuerpo tiene materia.** No lleva contorno: la tapa de color llega casi al borde y en la cintura deja asomar la goma estriada del cuerpo, que es de donde se agarra. Tiene grano de plástico, el canto redondeado con sombra, un brillo largo en el hombro izquierdo, una junta oscura entre el frente plateado y la tapa y una sombra blanda corrida hacia abajo. Es el teléfono de Nico: el vidrio tiene cuatro rayas finas (fuera del cristal, para no molestar la lectura), las juntas de las teclas juntan mugre y la tecla izquierda y el 5 tienen el lomo lustroso (`GASTADAS`).
- **El teclado hace curva.** En cada fila la tecla del medio va tres puntos más abajo (`SONRISA`) y las de los costados giran unos cuatro grados (`GIRO`) y se afinan hacia afuera; la fila de abajo es más angosta, como la base. La crítica pedía los costados más abajo; quedó al revés, con el medio abajo, que es la sonrisa y acompaña la curva de la base.
- **Las luces no hacen aros.** La luz de fondo se derrama alrededor del cristal en un degradé que se pierde antes del borde del vidrio. De noche las teclas se aclaran enteras desde el centro, como plástico traslúcido, con la leyenda oscura, y por las juntas se cuela apenas un resplandor.

## Cómo está conectado en `celular.gd`

`celular.gd` conserva la lógica (modo, selección, bandeja, llamadas) y los textos (`Copy.t`). No tiene `_draw()`: cuando algo cambia llama a `_repintar()`, que pinta el cristal una vez al terminar el cuadro con `pintar()`. `pintar()` elige la pantalla del kit según el modo. Nada se pinta por cuadro: una tecla, un mensaje que entra, un paso de la viborita o el latido de dos veces por segundo (la hora del reposo, el cursor que parpadea, el tubo de una llamada).

### Qué pantalla muestra cada modo

Todas son funciones estáticas de `nokio_pantallas.gd`: limpian el cristal, dibujan y muestran. El primer argumento es siempre `nokio.lcd`.

| Modo de `celular.gd` | Pantalla | Qué lleva |
|---|---|---|
| `apagado` | `Pant.apagado` | El cristal sin corriente. Que está apagado y cómo se prende lo dice la ayuda de al lado (`movi.apagado`, `movi.prender`). |
| `encendiendo` | `Pant.encendiendo` | La antena que suma rayitas durante `ARRANQUE` (1,6 s); se pinta una vez por rayita y queda en reposo. Una tecla lo saltea. |
| `reposo` | `Pant.reposo` | `movi.operador` (o `movi.red` sin señal), la hora del HUD, «mar 14/11», la señal de `senal()`, la carga de `pilas()` y el sobrecito si `bandeja.sin_leer()`. Izquierda `movi.menu`; derecha `movi.agenda` (en el cristal, su forma corta). Con mensajes sin leer la izquierda dice `movi.leer` y lleva derecho a la bandeja, sin abrir ninguno; de la bandeja se vuelve al menú. |
| `menu` | `Pant.menu` | Una opción por pantalla, con su dibujo. La linterna cambia la tecla izquierda entre `movi.prender` y `movi.apagar`. La derecha dice `movi.cerrar` y vuelve al reposo. |
| `inicio`, `salida`, `agenda`, `historial`, `tono`, `numeros`, `opciones`, `carpeta` | `Pant.lista` | Las filas van en `_filas` como `[texto, ícono, dato]`: `sobre` o `sobre_abierto` y la fecha corta en la bandeja (la fila «Cami (3)» es `[movi.cami_fila, "sobre"]`), `sobre_enviado`, `persona`, `perdida` con la hora, y `tilde` o `hueco` en los tonos. El numerito es el lugar en el menú y la fila («1-3»). `carpeta` es la de Borradores: una fila con el lápiz. |
| `leer` | `Pant.leer` | El mensaje por pantallas (`pagina`, `paginas`; arriba y abajo pasan). Debajo de cada número del aviso de la red va, en `negativos`, de quién es (`movi.usar_numero`: «→ Mamá»). La tecla izquierda es `movi.responder`, `movi.numeros` o `movi.llamar_casilla`, cada una en su forma corta si no entra. |
| `responder` | `Pant.escribir` | Una respuesta por pantalla, con «1/3». La tachada **se ve**, con `tachada` (una raya por el medio de cada renglón, sin cursor) y sin «Enviar»: Nico no la puede mandar, pero el jugador la lee. |
| `borradores` | `Pant.borrador` | El borrador abierto: `hilo.borrador_cabeza` da el título («Para: Cami») y, de su segundo renglón, el rótulo y la fecha («Guardado», «09/11/06 21:52»), que van abajo a la derecha. `animar_borrador()` mueve el texto y deja el cursor fijo. |
| `aviso` | `Pant.aviso`, `Pant.leer` o `Pant.llamada` | Según `_como`: un cartel con dibujo (`listo`, `sin_red`, `pila_baja`); lo que se lee como un mensaje (un enviado, con «Enviado:» y la fecha; lo que contesta la operadora, en dos pantallas); o «Llamando a…» durante `MARCA` (1,5 s) antes de la respuesta, o hasta que se corta si es Julián el sábado. `aviso` guarda siempre el texto final: lo que comparan los días no cambió. |
| `confirmar` | `Pant.aviso` | «¿Borrar 10 recibidos y 17 enviados?», con `movi.borrar` y `movi.atras`. |
| `llamada` | `Pant.llamada` | Una llamada que entra con el aparato en la mano: quién (`llamadas.quien`), `movi.llama`, `movi.atender` y `movi.cortar`. Con el teléfono guardado nada cambió: la tecla del celular atiende. |
| `viborita` | `Pant.vibora` | El tablero es de `Pant.VIBORA_COLUMNAS` × `VIBORA_FILAS` (23 × 13) y la víbora arranca por el medio. Al perder, `movi.viborita_otra` y `movi.cerrar`. |

Si un modo nuevo no tiene pantalla, se agrega al kit con el mismo estilo (así entraron `borrador`, `cuantas`, los `negativos` de `leer`, la `tachada` de `escribir` y el ícono `hueco`) y se llama desde `pintar()`. Con las primitivas de `nokio_lcd.gd`: `limpiar()`, después `titulo`, `lista`, `texto`, `centrado`, `derecha`, `bloque`, `caja`, `marco`, `invertir`, `linea`, `icono`, `senal`, `bateria`, `teclas(izquierda, derecha)`, `guia`, y al final `mostrar()`.

### Etiquetas que no entran

En el renglón de las teclas caben 84 puntos entre las dos. `_etiquetas()` arma el par y, si no entra, cambia la más larga por su forma corta del guion: `movi.agenda` → `movi.agenda_corta` («Contact.», al lado de «Menú»), `movi.responder` → `movi.responder_corta` («Resp.»), `movi.numeros` → `movi.numeros_corta` («Usar nro.»), `movi.llamar_casilla` → `movi.llamar`. En las filas de Perdidas, `movi.numero_privado` → `movi.numero_privado_corta` («Privado»), para que entre la hora. El cristal sólo abrevia solo lo que no tiene forma corta; `prueba_celular` revisa que no le toque a ninguna.

### Teclas, puntero y luz

- **Las teclas del juego son las del aparato** (`entrada()` → `_pulsar(id)`): usar, Enter y Espacio son la tecla de función izquierda (`izq`); Retroceso, la derecha (`der`); las flechas, la de navegar (arriba y abajo eligen o pasan de pantalla, ← vuelve y → acepta); los números, `*` y `#` hunden su tecla. Cada una llama a `nokio.apretar(id)`: se hunde un instante y prende la luz de fondo. En la viborita mueven las flechas y 2, 4, 6 y 8.
- **El clic** sobre una tecla hace lo mismo que apretarla (`nokio.tecla_en(al_aparato(e.position))`), y alcanza a las dos que no tienen tecla en el juego: la verde llama al elegido, atiende y, en reposo, abre Perdidas; la roja corta, vuelve al reposo desde cualquier lado y, apagado, prende. Ya no se hace clic en una fila. El clic derecho vuelve, la rueda elige y un clic fuera del aparato lo guarda.
- **La tecla derecha hace lo que dice**: en reposo abre los contactos (también con ↓, como en esos equipos); en una llamada, corta; en lo demás, vuelve. ← en una llamada no hace nada: no se pierde por volver atrás.
- **La luz de fondo** dura `LUZ_DURA` (9 s) y se apaga sola. Al sacar el teléfono sale prendida; al guardarlo, `fijar_luz(0)`. No se apaga mientras el cursor escribe solo ni mientras se juega a la viborita.
- **La luz del lugar**: `luz_del_lugar()` da 1 de día, 0,85 de noche bajo los tubos y 0,12 a oscuras (afuera, el corte, el apagón) y va a `nokio.ambiente`. A oscuras la pantalla alumbra el mundo con la luz de siempre (`luz`), cuya fuerza sigue a `lcd.luz`: baja al 45 % cuando la luz de fondo se apaga sola y vuelve con cualquier tecla. `foco_prendido()` no cambió.
- **El tamaño** sigue la letra de Ajustes: escala 3, y 4 con «Muy grande». La ayuda de teclas (`movi.ayuda`, una por renglón) va a la derecha del aparato.
- **La hoja de lectura** del hilo de Cami (`lectura.gd`) no pasa por el cristal, como dice el guion: se lee con la letra de Ajustes. Su marco toma la tapa, el frente plateado y las ranuras del aparato.

### Lo que cuesta

- **El cuerpo no se dibuja en cada cuadro.** Son unas 420 llamadas de dibujo y unos 3 ms de armar formas. Vive en una lámina (`celular.lamina`, un SubViewport que se actualiza una sola vez cuando el cuerpo pide dibujo) y en pantalla va esa lámina, una llamada (`celular.foto`). La lámina mide lo que se ve del cuerpo, a la definición de la ventana (tope ×3). Encima van sueltos el cristal (una llamada; su luz es un número del sombreador) y el vidrio con sus rayas.
- **Cuándo se dibuja el cuerpo**: una vez al sacar el teléfono, dos por tecla (se hunde y se suelta), una cuando la luz de fondo termina de prenderse y cinco mientras se apaga (`ESCALON`, vía `nokio.paso_de_luz`). Quieto, nada.
- **El sombreador del cristal** es de lienzo y `g.precalentar` sólo calienta materiales del mundo: `celular._entibiar()` dibuja el cristal un par de cuadros debajo de la pantalla de carga y revela la lámina una vez, a su tamaño.
- **Medido** con `medicion/medir_telefono.gd` (Mac M4 Pro, ventana de 1152 × 648, sin vsync, base de 6,5 ms por cuadro): sacarlo por primera vez, un cuadro de 16 ms; la segunda, 13; cada tecla, dos cuadros de 12; abierto y quieto, lo mismo que guardado (cero dibujos). Sin precalentar, el primer cuadro sube a 23 ms. La medición sale con 1 si sacarlo o una tecla pasan de 16 ms sobre la base o si quieto se dibuja algo.

## Muestrario y prueba

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_nokio_aspecto.gd -- --lamina
```

Deja en `capturas/4.0/nokio/` una captura por pantalla (`aspecto_NN_nombre.png`) y `lamina.jpg`, que pone primero `antes.png` (el teléfono anterior, sacado del juego) y después las nuevas. Opciones: `--salida carpeta`, `--solo nombre`.

| Captura | Qué muestra |
|---|---|
| `aspecto_00_letra` | Toda la letra, fina arriba y gruesa abajo. |
| `aspecto_01_apagado`, `02_encendiendo`, `03_reposo` | Sin corriente; el arranque con la antena; operador, reloj, sobrecito arriba a la izquierda y las dos escaleras completas. |
| `04_menu`, `05_bandeja` | Menú principal; la bandeja con «Cami (3)» sin abrir y los de la madre. |
| `06_sms_1`, `06_sms_2` | Un SMS que se lee en dos pantallas: la flecha junto a «1/2», la fecha al final y «Responder» abreviada sola a «Resp.». |
| `07_responder`, `08_borradores`, `09_borrador` | Elegir una respuesta; la lista de borradores; el borrador sin terminar con el cursor. |
| `10_llamada`, `11_sin_senal`, `12_bateria_baja` | Número privado, con señal y carga a medias; reposo sin servicio y en silencio; cartel de batería. |
| `13_viborita`, `14_viborita_fin` | La viborita jugando (con el 2 hundido) y al perder. |
| `15_luces` | Cuatro teléfonos enteros: de día sin luz y con luz, de noche sin luz y con luz, cada uno con otra tapa y con otra cantidad de señal y de carga. |
| `16_entero`, `17_noche` | El teléfono entero a escala 1,8; un mensaje leído de noche. |

Prueba: `python3 herramientas/verificar_demo.py --solo prueba_nokio_aspecto`. Revisa que la letra tenga todo lo que usan las claves `movi.*`, `sms.*` e `hilo.*` del guion, que la m gruesa tenga tres palos y ninguna gruesa pase de siete puntos, que un texto largo se parta en pantallas sin cortar palabras, que la lista marque la fila elegida y deje aire antes de las etiquetas, que las etiquetas vayan siempre en gruesa, separadas y abreviadas si hace falta, que la señal haga escalera, que la fecha vaya al final del mensaje, que la luz se apague sola, que las veinte teclas se encuentren con el puntero, que el cuadro no parta una tecla y que el kit no deje nodos colgados.

## Lo que se corrigió mirando las capturas

1. **Primera vuelta.** El renglón en negativo no se leía: la rendija entre puntos dejaba pasar tanta luz que la zona oscura quedaba como una malla. Ahora la rendija se cierra entre dos puntos prendidos. La tilde de una fila tocaba el negativo de la de arriba: las filas pasaron de diez a once puntos. La M, la N y la W gruesas salían de nueve puntos de ancho: se dibujaron a mano. El frente plateado arrancaba con esquinas rectas: ahora sigue el contorno. La sombra del cuerpo se veía en escalones.
2. **Segunda vuelta.** La flecha de «sigue» no entraba entre «Responder» y «Atrás»: pasó a las filas libres de arriba de las etiquetas. El reloj en fina se veía flaco al lado de la referencia: va en gruesa. La luz del teclado se veía de día: ahora sólo aparece en lo oscuro. La fecha de la fila elegida, en fina y en negativo, no se leía: va en gruesa.
3. **Tercera vuelta, después de la crítica.**
   - *Letra*: la m gruesa se leía como dos n («Manná»): se dibujó a mano, y con ella la w, la n, la r, la u y otras que salían anchas. La A pasó a terminar en punta, el cero se angostó y la D redondeó el lomo.
   - *Etiquetas*: «Responder» y «Atrás» caían a fina y «Atender Cortar» se leía como una frase. Ahora van siempre en gruesa, con diez puntos de aire, y lo que no entra se abrevia con punto.
   - *Señal y carga*: eran bloques casi iguales; ahora son una escalera de rayas chatas.
   - *Leer*: la flecha de «sigue» tocaba las etiquetas y la fecha le sacaba un renglón a la primera pantalla. La flecha subió al lado del contador y la fecha bajó al final del mensaje.
   - *Lista*: el tramo de la guía pasó de tres puntos a dos, quedaron dos puntos libres antes de las etiquetas y la fecha de la fila cede ante un nombre largo.
   - *Reposo*: el sobrecito iba centrado debajo de la fecha, como adorno; ahora las marcas van en hilera arriba a la izquierda.
   - *Tecla de navegar*: dibujaba un botón en el medio que no era una tecla. Es una almohadilla lisa con un hoyuelo.
   - *Cuerpo*: tenía doble contorno y parecía un ícono. Se sacaron los contornos y se le dio materia (goma en la cintura, grano, brillo en el hombro, junta, rayas, mugre, teclas gastadas).
   - *Teclado*: doce pastillas iguales en grilla recta. Ahora las filas hacen curva y la de abajo es más angosta.
   - *Luces*: el resplandor del cristal y el de las teclas hacían aros de borde duro; son degradés.
   - *Encuadre*: el cuadro cortaba por el medio de la segunda fila de números; ahora cae en el hueco.
   - *Marca y arranque*: tres convenciones juntas apuntaban a un solo fabricante (el nombre espaciado bajo el parlante, el arranque con la marca sola y la raya azul). La marca se mudó a una esquina del vidrio, el arranque es la antena y la raya es un relieve gris.
4. **Lo que decidió el dueño.** La tapa es azul. La tecla derecha del reposo dice lo que diga `movi.agenda` («Contactos»), no «Nombres»: como no entra al lado de «Menú», el aparato muestra su forma corta del guion (`movi.agenda_corta`, «Contact.»). Una etiqueta que no entra lleva su forma corta en `textos.md`, no queda abreviada sola.
5. **Queda a criterio del dueño.** El nombre del operador (`movi.operador`, hoy «AUSTRAL», inventado) y si el cuerpo de los mensajes va en fina (16 letras por renglón) o en gruesa (13).
