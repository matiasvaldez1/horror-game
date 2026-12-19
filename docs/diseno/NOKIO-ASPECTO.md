# El aspecto del Nokio

Cómo se ve el teléfono de Nico y cómo se usa el kit que lo dibuja. El kit está en archivos nuevos y **todavía no está conectado**: `juego/celular.gd` sigue dibujando el aparato anterior en `_draw()`. La sección [Cómo se conecta](#cómo-se-conecta-desde-celulargd) dice qué llamar para cada pantalla.

| Archivo | Qué es |
|---|---|
| `juego/nokio_fuente.gd` | La letra: una fuente de mapa de bits propia, dibujada punto por punto en el código. Fina y gruesa, con ñ, tildes, ü, ¿ y ¡. Mide textos y los parte en renglones. |
| `juego/nokio_lcd.gd` | El cristal: un lienzo de 96 × 65 puntos de dos tintas con primitivas (texto, título con numerito y flecha, lista con la fila elegida en negativo, etiquetas de las teclas de función, íconos, señal, batería, páginas). Lo muestra ampliado sin suavizar, con rendija, sombra del punto y luz de fondo. |
| `juego/nokio_pantallas.gd` | Las pantallas armadas: apagado, encendiendo, reposo, menú, lista, leer, escribir, aviso, llamada y viborita. Reciben los textos en un diccionario; no leen el guion. |
| `juego/nokio_carcasa.gd` | El cuerpo y el teclado. Lleva el cristal adentro (`lcd`). Hunde la tecla apretada, dice qué tecla hay bajo el puntero y encuadra el teléfono para que el borde del lienzo no parta una tecla. |
| `juego/medicion/capturas_nokio_aspecto.gd` | Muestrario con datos de ejemplo: saca las capturas y arma la lámina. No arranca el juego. |
| `juego/pruebas/prueba_nokio_aspecto.gd` | Prueba del kit, sin el juego. |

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

## Cómo se conecta desde `celular.gd`

`celular.gd` conserva toda la lógica (modo, selección, bandeja, llamadas) y los textos (`Copy.t`). Lo que cambia es que deja de dibujar: `_draw()`, `_pieza`, `_texto`, `_bloque`, `_estado`, `_pantalla_vibora`, `zonas`, `LETRA`, `TINTA`, `LCD`, `APAGADO`, `GRILLA`, `CELDA`, `LISTA_Y` y `LISTA_ALTO` se van, y cada `queue_redraw()` pasa a ser una llamada a una función que pinta según el modo.

```gdscript
const Carcasa = preload("res://nokio_carcasa.gd")
const Pant = preload("res://nokio_pantallas.gd")
var nokio: Control
var pagina := 0


func montar(juego):
	# … lo de siempre …
	nokio = Carcasa.new()
	nokio.marca = Copy.t("movi.marca")
	add_child(nokio)
	nokio.encuadrar(size)


func _pintar():
	var lcd = nokio.lcd
	match modo:
		"menu":
			Pant.menu(lcd, {"titulo": lineas[seleccion][0], "icono": lineas[seleccion][1], "posicion": seleccion,
				"total": lineas.size(), "izquierda": tecla, "derecha": Copy.t("movi.cerrar")})
		"inicio":
			primera = Pant.lista(lcd, {"titulo": Copy.t("movi.inicio"), "filas": filas, "elegida": seleccion,
				"primera": primera, "vacio": Copy.t("movi.vacio"), "izquierda": tecla, "derecha": Copy.t("movi.atras")})
```

### Qué llamar para cada pantalla

Todas son funciones estáticas de `nokio_pantallas.gd`: limpian el cristal, dibujan y muestran. El primer argumento es siempre `nokio.lcd`.

| Pantalla | Llamada | Datos |
|---|---|---|
| Apagado (`nokio_prendido` en falso) | `Pant.apagado(lcd)` | El prompt `movi.prender` sigue siendo del HUD. |
| Al prender | `Pant.encendiendo(lcd, Copy.t("movi.marca"), avance)` | `avance` de 0 a 1, llamándola en cada paso. |
| Reposo | `Pant.reposo(lcd, d)` | `operador` (o `movi.red` sin señal), `hora`, `fecha`, `senal` 0-4, `bateria` 0-4 (`ceili(bateria() * 4.)`), `marcas` (`["sobre"]` si hay sin leer; también `"silencio"`, `"candado"`, `"alarma"`), `izquierda`, `derecha`. Las marcas van en hilera arriba a la izquierda y el operador a su lado; el medio queda para el reloj y la fecha. |
| Menú principal | `Pant.menu(lcd, d)` | `titulo`, `icono` (`"mensajes"`, `"enviados"`, `"borradores"`, `"contactos"`, `"perdidas"`, `"linterna"`, `"tono"`, `"viborita"`; también valen los ids del menú de hoy: `"inicio"`, `"salida"`, `"agenda"`, `"historial"`), `posicion`, `total`, `izquierda`, `derecha`. Una opción por pantalla; arriba y abajo cambian `posicion`. |
| Bandeja, Enviados, Borradores, agenda, perdidas, tonos, opciones de Cami | `primera = Pant.lista(lcd, d)` | `titulo`, `indice` («1-1»), `filas`, `elegida`, `primera`, `vacio`, `izquierda`, `derecha`. Cada fila es un texto o `[texto, ícono, dato a la derecha]`. Íconos de fila: `"sobre"` (sin abrir), `"sobre_abierto"`, `"sobre_enviado"`, `"lapiz"`, `"persona"`, `"perdida"`, `"tilde"` (el tono elegido). La fila «Cami (3)» es `[Copy.t("movi.cami_fila"), "sobre"]`. |
| Leer un SMS | `paginas = Pant.leer(lcd, d)` | `de`, `texto`, `fecha` («12/11 18:15»), `enviado` (rótulo opcional para la fecha, «Enviado:»), `pagina`, `izquierda`, `derecha`. Devuelve cuántas pantallas tiene: abajo suma una página mientras `pagina < paginas - 1` y arriba resta. Arriba a la derecha pone sola «1/2» y la flecha (abajo en la primera, arriba en la última, las dos en las del medio). La fecha va al final, en la última pantalla y contra la derecha: no le saca un renglón a la primera. El rótulo sólo se escribe si no suma una pantalla. |
| Responder (elegir entre opciones) | `Pant.escribir(lcd, d)` | `texto` (la opción apuntada), `opcion`, `opciones`, `modo` («Abc»), `izquierda` (`movi.enviar`), `derecha`. Arriba y abajo cambian `opcion`. Una opción tachada no se ofrece: se saltea. |
| Borrador abierto | `Pant.escribir(lcd, d)` | `texto`, `letras` (cuántas se ven: para el cursor que escribe solo el jueves, subir y bajar este número), `cursor` (alternar para el parpadeo). |
| Carteles: enviado, sin señal, batería baja, «¿Borrar…?» | `Pant.aviso(lcd, d)` | `texto`, `icono` (`"listo"`, `"sin_red"`, `"pila_baja"`, `"mensajes"` o ninguno), `izquierda`, `derecha`. Con dibujo entran dos renglones; sin dibujo, cinco. |
| Llamada entrante o saliente | `Pant.llamada(lcd, d)` | `quien` (`movi.numero_privado`, un contacto), `estado`, `cuadro` (un entero que avanza un par de veces por segundo: mueve el tubo), `senal`, `bateria`, `izquierda`, `derecha`. |
| Viborita | `Pant.vibora(lcd, d)` | `cuerpo` (la cabeza primero), `comida`, `puntos`, `record`, y al perder `fin`, `fin_puntos`, `izquierda`, `derecha`. **El tablero cambia de tamaño**: `COLUMNAS` y `FILAS` de `celular.gd` pasan a `Pant.VIBORA_COLUMNAS` (23) y `Pant.VIBORA_FILAS` (13), y la víbora arranca en la fila 6. |

Si una pantalla no está en la tabla se arma con las primitivas de `nokio_lcd.gd`: `limpiar()`, después `titulo(nombre, indice, flecha)`, `lista`, `texto`, `centrado`, `derecha`, `bloque`, `caja`, `marco`, `invertir`, `linea`, `icono`, `senal`, `bateria`, `teclas(izquierda, derecha)`, `guia`, y al final `mostrar()`. Sin `mostrar()` el cristal no cambia. `teclas()` devuelve las dos etiquetas como quedaron escritas, por si hubo que abreviar.

### Teclas, puntero y luz

- **Cada tecla que el jugador aprieta** llama a `nokio.apretar(id)`: hunde esa tecla un instante y prende la luz de fondo. Ids: `"izq"` y `"der"` (aceptar y atrás), `"arriba"`, `"abajo"`, `"izquierda"`, `"derecha"`, `"llamar"`, `"cortar"` y `"1"` a `"9"`, `"*"`, `"0"`, `"#"`. En la viborita, 2, 4, 6 y 8 hunden su número. La tecla de navegar no tiene centro: se acepta con `"izq"`, como en los baratos de esa familia.
- **El clic**: `nokio.tecla_en(nokio.get_local_mouse_position())` devuelve el id de la tecla o `""`. Reemplaza a `zonas` y a las cuentas con 576 y 335 de `entrada()`. Ya no se hace clic en una fila: se elige con las teclas, como en el aparato.
- **La luz de fondo** se apaga sola. Al guardar el teléfono, `lcd.oscurecer()`. `lcd.luz` (de 0 a 1) sirve para `luz_propia()`: la pantalla prendida es la luz mínima de Nico en el apagón.
- **La luz del lugar**: `nokio.ambiente` de 0 a 1. Con los tubos del shop, alrededor de 0,85; en el apagón o en el monte, 0,12. Oscurece el cuerpo y el cristal sin luz, y en lo oscuro deja ver la luz verde del teclado.
- **La pausa**: el cristal mueve su luz en `_process`. Si el teléfono tiene que quedar quieto en pausa, `lcd.set_process(false)` y llamar a `lcd.avanzar(dt)` desde el `_process` de `celular.gd`, que ya sale si `j.pausa`.
- **La tapa**: `nokio.tapa` es `"azul"`, `"bordo"`, `"grafito"` o `"verde"` (`TAPAS`).
- **El tamaño**: `nokio.escala` y después `nokio.encuadrar(size)`. Puede seguir el ajuste de letra: 3 para Chico, Normal y Grande y 4 para Muy grande (con 4 el cristal mide 384 × 260 y el cuadro corta por la tecla de navegar: a esa escala no hay hueco que quede a mano y el teléfono se cuelga del margen de arriba).
- **La ayuda al pie** (`movi.ayuda`) hoy va centrada en y = 619, donde ahora está el cuerpo del teléfono. Hay que correrla a un costado o darle una banda.
- **Textos largos en las filas**: una fila tiene lugar para unas 13 letras en gruesa (11 con ícono) y lo que sobra se corta con «…». «Usar número → Mamá» no entra: conviene que el título diga `movi.numeros` y la fila sólo el nombre.
- **El sombreador del cristal** es de lienzo y `g.precalentar` sólo calienta materiales del mundo. Si el nodo se crea en `montar()` queda en el árbol desde la carga, pero oculto no se dibuja: para que no se compile al abrir el teléfono por primera vez, dejarlo visible un cuadro detrás de la portada. Queda por medir con `medir_rendimiento.gd` una vez conectado.
- **La hoja de lectura** del hilo de Cami (`hud.leer`) no pasa por el cristal, como dice el guion. Si quiere el marco del Nokio arriba, sirve una `Carcasa` a escala chica.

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
4. **Queda a criterio del dueño.** El color de la tapa por defecto (azul), el nombre del operador, si el cuerpo de los mensajes va en fina (16 letras por renglón) o en gruesa (13), y cómo se llama la tecla derecha en reposo: el muestrario dice «Nombres», que propuso la crítica de memoria y sin fuente; el guion hoy tiene «Contactos» (`movi.agenda`).
