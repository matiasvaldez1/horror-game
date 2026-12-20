# Lo plantado 4.1 · la vegetación del pie de la sierra

**(spoilers de «Ahora no»)** · Lo que viste la forma del relieve ([RELIEVE-4.1.md](RELIEVE-4.1.md)): los volúmenes de la maqueta pasan a ser vegetación por especie. Dónde va cada cosa lo sigue diciendo `juego/relieve.gd` (`MANCHONES`, `vedado()`, `techo()`); qué es cada una y cómo se dibuja está en `juego/relieve_plantas.gd`.

Láminas en `capturas/4.1/plantas/`: `lamina.jpg` (cada vista antes y después, con el look Retro y una tira con Sobrio), `lamina_especies.jpg` (cada especie de cerca), `lamina_baja.jpg` (Alta y Baja) y `lamina_control.jpg` (lo que no tiene que cambiar, contra la forma).

## 0. En diez renglones

1. **Nueve árboles y siete cosas bajas**, cada uno con su silueta: espinillo (copa chata, en flor), tala, molle, algarrobo, chañar, sauce criollo, álamo, paraíso (en flor) y eucalipto; pajonal dorado, pasto alto, cortadera, cardo en flor, junco, chilca y yuyos en flor, más piedras sueltas.
2. **Ningún árbol es igual al de al lado:** se arman por código, uno por uno, con su tamaño, su giro, su tono y su forma.
3. **Seis mallas sólidas** (troncos, ramas y el bulto de las copas, una por zona) son la silueta de lejos. **Las hojas, las flores y las matas son cartas** de un atlas pintado por código (doce dibujos), en un MultiMesh por celda de 28 m que se corta a 62 m.
4. **Un solo sombreador para todo**, con el viento del clima en el vértice: nada se mueve por código.
5. **A contraluz una copa queda verde, no negra:** luz envolvente, sin sombras recibidas. De noche, con niebla y en el apagón se ve como el resto del mundo.
6. **Sombra sólo cerca de donde se camina:** cinco mallas que no se ven.
7. **Costo, en Alta:** entre 3 y 17 llamadas de dibujo por vista con lo plantado (los volúmenes de la maqueta costaban unas 9) y entre 9.000 y 58.000 triángulos. Las cuatro vistas vigiladas quedan como con la forma: `tarde_shop` 1.298, `tarde_llegada` 1.631, `loma_mirador` 790, `arroyo` 36.
8. **Con el perfil bajo** queda la mitad de las cartas, a 37 m, sin sombras: entre 2 y 13 llamadas.
9. **El plano pedía un árbol solo en el cabezo y nunca se plantó** (el filtro lo rechazaba por ancho): ahora está, es un tala. También faltaba media galería del arroyo.
10. **Lo que ya estaba plantado enfrente reverdece** (el pasto y el monte de afueras, los álamos de siempre): al lado de lo nuevo quedaba negro. Lo que rodea el fondo de la persecución no se toca.

## 1. Las especies

Las cuentas son las de `prueba_relieve_plantas` (`relieve.plantas.cuenta()`).

| Especie | Cómo se reconoce | Dónde | Cuántos |
|---|---|---|---:|
| **Espinillo** | Dos o tres tallos oscuros desde el pie y la copa chata, más ancha que alta, llena de pompones amarillos | Al pie de las lomadas, la cara norte del lomo, el potrero de Irma | 47 |
| **Tala** | Tronco gris quebrado, ramas en zigzag, copa redonda y despareja | El hito del cabezo, el hombro, el montecito de Irma, la cabecera, las cañadas | 27 |
| **Molle** | Una bola apretada y oscura que arranca casi desde el suelo | Las cañadas del cerro, la quebrada, sobre la peña | 20 |
| **Algarrobo** | Tronco grueso y corto, ramas casi horizontales, copa en capas, abierta, con la flor crema | El montecito de Irma, la cabecera, el abra del este | 8 |
| **Chañar** | El tronco verde amarillento a la vista, ramas que suben, poca hoja gris: un vaso | En isleta, en el potrero de Irma; sueltos al pie de las lomadas | 17 |
| **Sauce criollo** | Tronco ladeado, copa alta y clara y todo lo que cuelga | La vega, el rincón, la galería del arroyo de enfrente | 10 |
| **Álamo** | Una columna: tronco claro y un huso de hoja que tiembla | La galería, la alcantarilla, las dos puntas de la peña | 13 |
| **Paraíso** | Tronco derecho, ramas en abanico, paraguas redondo con la flor lila de noviembre | La llegada, junto a la huella | 2 |
| **Eucalipto** (joven) | Tronco blanco y largo, penachos de hoja gris azulada que cuelga | La llegada, del otro lado del alambrado | 3 |
| Pajonal | Matas doradas, más altas donde está tupido | Las faldas: el lomo, el pie de las lomadas, el cerro | 1.634 |
| Pasto alto | Matas verdes | La llegada, la vega, las riberas | 915 |
| Yuyos en flor | Hojas bajas con flores amarillas, violetas, blancas o rosadas | Lo llano y las riberas | 239 |
| Cardo | Hojas con espinas y cabezas violetas | El alambrado de la llegada, el potrero de Irma, sueltos en las faldas | 89 |
| Junco | Varas derechas, algunas con la punta parda | El canto rodado, contra el agua | 66 |
| Cortadera | La fuente de hojas largas y los penachos crema | Las dos orillas del arroyo, en el bajo y enfrente | 43 |
| Chilca | Una mata redonda y tupida | La cara norte del lomo, el bajo | 16 |
| Piedra suelta | Un bulto gris, medio enterrado | Las faldas | 75 |

Los eucaliptos de la cortina de la estación son jóvenes: de 6 a 7,4 m. Con más altura se ven desde el claro del fondo los días de niebla (la crítica de historia de la maqueta), y por eso la forma ya había bajado esa cortina a paraísos. Un eucalipto de 12 m no entra en ningún lugar cercano sin tocar el fondo o la vidriera de la caja.

Noviembre: el espinillo y el paraíso van en flor, el cardo también, el pasto está verde y el pajonal de las faldas, dorado.

## 2. Cómo se dibuja

- **Lo sólido** (`plantas_llegada`, `plantas_lomo`, `plantas_vega`, `plantas_norte_o`, `plantas_norte_c`, `plantas_norte_e`): troncos, ramas, el bulto de cada copa, las chilcas y las piedras, fundidos en una malla por zona con el color por vértice. Es lo que se ve de lejos: la «malla simplísima» de cada árbol, sin un nodo por árbol. Las tres del norte cuelgan de `relieve._norte` (no se dibujan con la cámara en el fondo).
- **Las cartas**: un cuadrado por hoja, flor o brizna, con un dibujo del atlas (4 × 3 dibujos de 64 × 64, en gris: el rojo es la claridad, el verde cuánto es flor). El color, el dibujo, el color de la flor, la fase y cuánto la mueve el viento van en los datos de cada instancia: la especie no es una malla aparte. Un MultiMesh por celda de 28 m (42 en total), con `visibility_range_end` de 62 m: más lejos queda sólo lo sólido.
- **Un sombreador** para lo sólido y para las cartas (lo sólido usa el dibujo liso). En el vértice, el viento de `j.clima.viento` (el mismo número que usa el pasto de afueras): las matas se doblan desde el pie, las hojas tiemblan y las copas se hamacan con el peso que cada vértice lleva en su UV2. `relieve_plantas._process` sólo le pasa el viento al material.
- **La luz**: la del mundo (sol, ambiente, niebla, lámparas, el mapa de alumbrado de afueras), con una función de luz envolvente (la hoja deja pasar el sol) y sin recibir sombras. Al pie, la mata plantada sobre el relieve toma el color de la tierra: no queda recortada como un objeto apoyado.
- **Los colores** se escriben en sRGB y pasan al sombreador por una curva corta (potencia 1,35), como hacen las cartas de la estación: con la curva entera lo verde queda negro al lado del terreno, que lleva sus colores tal cual.
- **La sombra**: `sombra_llegada`, `sombra_lomo`, `sombra_vega`, `sombra_arroyo` y `sombra_galeria` son mallas que no se ven (`SHADOWS_ONLY`), con el bulto de cada copa achicado, y se cortan a 48 m. Sólo las del campo del oeste y las de la galería del arroyo de enfrente: donde se camina cerca.
- **El perfil**: `relieve.densidad(f)` (lo llama `turno.aplicar_calidad` con la densidad de pasto) deja las cartas de «resto» menor o igual a `f`. Cada copa conserva dos tercios de sus hojas; el pasto ralea parejo. El alcance lo acorta `aplicar_calidad` con todo lo de afueras (0,8 en Media, 0,6 en Baja).
- **Los troncos que frenan** son los de siempre: una caja por árbol marcado `solido` en su manchón (los del campo del oeste, en el cuerpo de su sector; los de enfrente, en el de afueras, que no tapa la mirada).

Nada aparece en pleno juego: todas las mallas están en el árbol desde la carga, así que el precalentado de `turno.gd` y el recorrido de miradores de `cercania.gd` las dibujan con cada ánimo de luz.

## 3. Dónde

- **Los manchones de la forma** (`relieve.MANCHONES`): `relieve_plantas.MANCHON` dice qué especies crecen en cada uno y se reparten por turno.
- **Lo que suma este paquete** (`relieve_plantas.MAS`, con el mismo formato y por el mismo filtro `relieve._planta`):
  - `hito_tala`: el árbol solo del cabezo. El plano lo pedía y el filtro lo rechazaba, porque con el ancho de la silueta «chato» cortaba una visual del mirador. Va medio metro más allá y más angosto.
  - `galeria_alamos_mas`: la galería del arroyo tenía tres álamos de siete (los demás pisaban la huella de enfrente).
  - `cortaderas_bajo`, `cortaderas_arroyo`, `cardos_lomo`, `cardos_irma`.
  - `chanares_irma` y `ralo_irma`: una isleta de chañares y espinillos sueltos en el potrero de lo de Irma, entre la casa y su montecito. Es el único lugar libre de enfrente que no es lote, corral ni pasillo del auto.
- **Lo bajo** (`SIEMBRA` y `_brota()`): puntos al azar en cinco zonas; qué crece en cada uno lo deciden el arroyo, la pendiente, la altura y un ruido que lo junta en manchones tupidos con claros.
- **Dónde no** (lo vigila `prueba_relieve_plantas` carta por carta): el monte del fondo, el pasillo del auto gris, el cruce de doña Irma, la cuña de la fuga, las huellas, el agua y, por la vidriera de la caja, nada de más de 2,9°. Los árboles y las matas grandes pasan además por `vedado()` y `tapa()` y quedan en `relieve.plantados`, que es lo que revisa `prueba_relieve`.

No se plantó: las matas de la banquina de enfrente de los manchones `matas_banquina_a`, `_b` y `_d` (caen sobre la huella del paseo de enfrente, igual que en la forma) y monte ralo en la franja de atrás del auto gris.

## 4. Lo que reverdece de lo que ya estaba

Al lado de la vegetación nueva, lo viejo quedaba negro. Tres ganchos, todos apagados con `--sin-relieve`:

- **El pasto de afueras** no crece en el campo del oeste ni sobre las faldas (`relieve.sin_pasto`): ahí siembra `relieve_plantas`. Sobre la tierra clara del relieve se veía como matas negras.
- **El pasto y el monte de enfrente** (al norte de la ruta) multiplican su color por `relieve.VERDOR` (`relieve.verdor(q)`): una línea en `afueras.gd` y otra en `caserio.gd`, después de tirar los dados.
- **Los álamos de siempre** (`playa.gd`, grupo «copas»): los dos grupos de enfrente y el del lomo cambian el cono oscuro por un verde y llevan veinte cartas de hoja cada uno (`_vestir_alamos`). Son 21 árboles.

Queda como estaba: el monte que rodea el fondo de la persecución, el monte del oeste detrás de la peña, los álamos del este del playón y los del fondo, y todo el pasto al sur de la ruta fuera del campo del oeste.

## 5. Costo

Mac M4 Pro enchufada, sin presentar. `docs/auditorias/4.1/plantas_llamadas.csv` trae las 54 vistas (con lo plantado y ocultando sus mallas, en Alta y en Baja) y `docs/auditorias/4.1/plantas_alta.csv`, la corrida del presupuesto.

| Vista (tarde) | Llamadas con / sin, Alta | Triángulos de más, Alta | Llamadas con / sin, Baja | Triángulos de más, Baja |
|---|---:|---:|---:|---:|
| La caja | 947 / 942 | 32.054 | 544 / 541 | 31.584 |
| Los surtidores, enfrente | 167 / 164 | 32.250 | 101 / 99 | 31.792 |
| El playón, hacia el lomo | 249 / 238 | 32.094 | 147 / 139 | 27.802 |
| El portillo | 83 / 70 | 33.484 | 55 / 47 | 25.382 |
| El mirador, hacia la estación | 892 / 879 | 32.666 | 538 / 531 | 25.110 |
| El mirador, hacia el norte | 80 / 65 | 49.642 | 57 / 48 | 40.918 |
| La vega | 44 / 33 | 26.530 | 30 / 23 | 20.304 |
| El arroyo de enfrente | 43 / 30 | 30.520 | 26 / 20 | 20.694 |
| La ruta, de la alcantarilla hacia la estación | 707 / 690 | 58.510 | 550 / 540 | 43.394 |
| El montecito de Irma | 45 / 33 | 43.240 | 26 / 19 | 34.508 |

(Estas cuentas suman lo que se ve y los mapas de sombra; las del presupuesto cuentan sólo lo que se ve.)

En total: 6 mallas sólidas, 42 MultiMesh de cartas, 5 de sombra; unos 40.700 triángulos de sólidos y 12.510 cartas (otros 25.000). Con lo plantado entero, entre 3 y 17 llamadas por vista en Alta (media 9,7) y entre 2 y 13 en Baja (media 6,1).

El presupuesto (`medir_rendimiento.gd --presupuesto`, Alta):

| Vista | Con la forma | Con lo plantado | Tope | p95 (tope) |
|---|---:|---:|---:|---|
| `tarde_shop` | 1.302 | 1.298 | 1.500 | 8,6 ms (12) |
| `tarde_llegada` | 1.632 | 1.631 | 1.800 | 9,7 ms (12) |
| `loma_mirador` | 787 | 790 | 900 | 7,3 ms (12) |
| `arroyo` | 32 | 36 | 400 | 3,1 ms (10) |
| `monitor` | 526 | 537 | 800 | 6,6 ms |
| `claro` / `sendero` / `tajamar` | 526 / 119 / 85 | 526 / 117 / 86 | 600 / 300 / 300 | 5,4 / 3,4 / 3,8 ms |

Ninguna vista pasa sus topes. Peor cuadro al entrar a una etapa: 43,8 ms (`mie_noche/tapar`; tope 50; con la forma, 40,8). Empezar: 6,5 s (con la forma, 6,4). La corrida sale con código 1 por lo mismo que la de la forma: la pasada de etapas no vale sin presentar («la ventana no dibujó»).

El viento, medido sobre el pajonal del lomo (`capturas_plantas.gd --medir`): del aire quieto al viento del clima cambia el 9 % de los píxeles de la mitad de abajo de la imagen; en medio segundo de viento se mueve el 4 %.

## 6. Los controles

Las mismas capturas de `capturas_relieve.gd --bloques controles,destello,finales,cielo`, contra las de la forma (porcentaje de píxeles distintos, la cuenta de `relieve_lamina.py`). El cielo y la niebla se mueven entre corridas: lo que varía de una corrida a otra de la misma rama está anotado.

| Qué | Resultado |
|---|---|
| El fondo con la niebla del jueves | Claro → estación 0,01 %; claro → oeste 0,01 %; entrada del sendero → oeste 0,05 %. |
| El fondo en el apagón | 0,00 a 0,16 %. |
| El fondo, de noche | Tajamar 0,61 %, paredón 0,50 %, orilla sur 0,21 %: es el banco de niebla sobre el agua, que cambia de forma entre corridas (en otra corrida dieron 1,17, 1,03 y 0,44). No hay nada plantado en esos cuadros. |
| El fondo, de tarde | 0,00 a 0,15 %; el sendero mirando al oeste, 0,49 %: entre los troncos se ve el lomo, ahora con pajonal y con los álamos verdes. |
| El destello del apagón | 0,06 a 0,53 %. La sierra sigue recortada en negro; cambian las siluetas de los árboles (los álamos vestidos tienen el borde desparejo). |
| Los planos finales | «Entrega» 1,16 % a los 3 s y 0,57 % a los 8 s; «auto gris» 0,60 %. En «entrega» los álamos de enfrente quedan detrás y a la izquierda de las dos siluetas, más claros que antes con la luz del alba. Las siluetas se leen. |
| La portada | De noche 0,08 a 0,36 %; de tarde el plano 1, 0,76 %. |
| La vidriera de la caja | Cielo: 6.726 píxeles de tarde (6.892 con la forma, 6.820 en la 4.0.3), 6.674 al atardecer (6.843; 6.768) y 6.346 de noche (6.460; 6.352). Sierra pintada: 1.869 (1.828). La regla de los 2,9° se cumple; lo que come cielo son las copas reales y las hojas de los álamos de enfrente. |
| La fuga y el fondo del playón, de tarde | 8,8 % y 38 %: son las vistas del lomo, que es lo que cambió. La cuña de la fuga la vigilan las dos pruebas (ninguna planta ni ninguna carta por encima). |

## 7. Ganchos en código ajeno

- `relieve.gd`: `_cerrar_plantas()` crea `relieve_plantas.gd` y deja los troncos; `densidad()` delega; `sin_pasto()` suma el campo del oeste y las faldas; `verdor()` y `VERDOR`. Se fueron `_silueta()`, sus ayudas y los colores de la maqueta. `_planta()`, `_lugares()` y los dados quedaron iguales: lo plantado por la forma está donde estaba.
- `afueras.gd`: una línea (el pasto multiplica su color por `Relieve.verdor(p)`).
- `caserio.gd`: una línea (lo mismo con el monte).
- `playa.gd`: sin tocar. Los álamos se visten leyéndolos del grupo «copas».
- `prueba_relieve.gd`: la cuenta de mallas del relieve deja afuera lo plantado, que tiene la suya.

## 8. Cómo se rehace

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 \
  --script res://medicion/capturas_plantas.gd -- --sin-presentar --salida ../capturas/4.1/plantas/despues/retro \
  --aspecto Retro --horas tarde,atardecer,noche,niebla,apagon      (y lo mismo con Sobrio, a despues/sobrio)
python3 herramientas/plantas_lamina.py
```

El «antes» (`antes/retro`, `antes/sobrio`) es el mismo guion corrido sobre la rama `t3/4.1-relieve`, pasándolo por su ruta completa. Los controles van a `control/despues` con `capturas_relieve.gd`, y `control/antes` son los de la forma. Con `--medir` el guion no guarda nada: imprime las llamadas y los triángulos de cada vista con lo plantado y sin él, y la medida del viento.

## 9. Lo que queda y lo que puede salir mal

- **Nadie lo vio en movimiento.** Todo se revisó en cuadros quietos, dibujando sin presentar. El vaivén, el temblor de las hojas y el corte de las cartas a 62 m (es un corte seco: Compatibility no funde) los tiene que mirar una persona caminando.
- **Las etapas y los tirones no se midieron con la ventana a la vista.** La pasada de etapas de `medir_rendimiento.gd` no vale sin presentar y `medir_tirones.gd` no se corrió. El sombreador de lo plantado es propio: compila una variante por cada combinación de luces que toque sus mallas. Está en el árbol desde la carga y los miradores lo recorren, y en dos corridas la peor entrada a una etapa fue de 43,8 ms; una corrida anterior, con la máquina ocupada, dio 97 ms en `jue_noticia/tele`, que a solas dio 39,7 y 34,7. Falta confirmarlo con ventana, en Baja y en Windows.
- **De noche lo plantado es tan oscuro como el resto.** No queda negro (se distinguen las copas contra el cielo), pero tampoco se ve verde: lo alumbra sólo el ambiente. Las lámparas del playón casi no llegan.
- **Al atardecer lo verde queda más claro que la tierra.** Es la luz envolvente con el sol rasante. Si molesta, se baja el piso de `envuelve` en el sombreador (hoy 0,3).
- **Los sauces tienen la falda facetada** de cerca. Las hebras que cuelgan son cartas; el bulto de adentro es de once gajos.
- **Los álamos de siempre siguen siendo conos**, ahora verdes y con hojas. Los del este del playón y los del fondo quedaron oscuros. El monte de afueras que rodea el fondo y el que está detrás de la peña, también: son lo más oscuro que se ve desde el lomo y desde la vega.
- **La vidriera de la caja perdió un 2,4 % de cielo contra la forma** (1,4 % contra la 4.0.3).
- **El plano «entrega»** tiene los álamos de enfrente más claros detrás de las siluetas. No se probó con la puesta completa en movimiento.
- **El terreno sigue con los colores de la maqueta** (`PASTO`, `PASTO_SECO`): de tarde tira a ocre. Es de la forma.
- **Sin hacer:** hojas que caen, pájaros, sonido de hojas, mariposas; un mapa de qué especie hay en cada lugar para los textos de los paseos.
