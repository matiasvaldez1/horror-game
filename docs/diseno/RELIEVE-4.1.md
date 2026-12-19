# Relieve 4.1 · la estación al pie de la sierra

**(spoilers de «Ahora no»)** · Plano de paisaje para la 4.1. Esta etapa llega hasta la **maqueta en gris**: volúmenes sin detalle, con capturas, para aprobar el horizonte, la loma y el arroyo antes de plantar un solo árbol.

**Estado:** la maqueta está armada y medida. Qué se construyó, en qué se apartó de este plano y qué mostraron las capturas está en §11; donde difieren, manda §11.

Convención de todo el documento, la misma del código: **X crece al este, Z crece al sur; el norte es −Z**. Alturas en metros sobre el piso de hoy. Los números de partida salen de `python3 herramientas/relieve_croquis.py`, que imprime el croquis y las cuentas que se citan acá; se afinan mirando la maqueta.

## 0. En diez renglones

1. **La estación, el playón, la ruta, el campo de enfrente, el pueblo y todo el fondo de la persecución siguen exactamente planos.** El relieve nace afuera de lo que hoy se pisa o se recorre.
2. **El horizonte sube enfrente (norte) y al oeste**, que es donde ya está pintada la sierra. Atrás (sur) queda el monte como está.
3. **Tres cerros de fondo, con volumen y sin colisión:** la loma del Puesto al norte (10 m, es la que se ve desde la caja), el cerro de la Aguada al noroeste (11,5 m) y el morro del oeste (10 m). La ruta pasa por un abra entre los dos últimos.
4. **Un lomo caminable al oeste del playón** (5,5 m de alto, 45 m de largo), en el campo que hoy está cerrado y vacío. Arriba, el mirador.
5. **El arroyo baja de la sierra por una quebrada, cruza el campo de enfrente por el oeste, pasa la ruta por una alcantarilla en x = −84, corre por un bajo entre el lomo y el morro y entra al tajamar por su punta oeste.** Termina ahí: es el agua que le faltaba al dique.
6. **Un paseo nuevo, la vuelta del lomo:** 163 m, un minuto veinte caminando. Sale por un portillo en el alambrado oeste del playón, al lado de la gomería; sube al mirador, baja al arroyo y vuelve por el bajo.
7. **Desde el mirador se ven la estación de costado (65 m), el playón, la ruta hacia los dos lados, la casa de doña Irma, la alcantarilla y la banquina donde para el auto gris (63 m).** El pueblo no se ve: queda a más de 130 m y la niebla lo tapa.
8. **Frondoso donde se puede:** sauces y álamos en el bajo, eucaliptos contra la gomería, monte serrano en las faldas. **Enfrente, bajo:** nada de más de un metro entre la estación y los ranchos.
9. **Todo en archivos nuevos** (`juego/relieve.gd` y compañía) detrás de la bandera `--relieve`, con una sola función de altura y nueve ganchos de una o dos líneas en el código que ya existe.
10. **Lo nuevo cuesta menos de 15 llamadas de dibujo en cualquier vista medida** y ninguna luz.

## 1. Tres cosas de lo conversado que el terreno corrige

**«Una lomada que sube atrás, al norte» no existe como lugar.** En el juego el norte es enfrente: la ruta está al norte de la estación y la sierra pintada va del oeste al nor-noreste (`desvio_luz.gd`, el telón de Comechingones). Atrás es el sur, y ahí está el fondo de la persecución: monte plano, medido, con el cielo del apagón aclarando justo encima. Una loma atrás tendría que medir más de 22 m para asomar sobre el monte y desde ella no se vería la banquina (la tapan la marquesina y el tótem). **El relieve va enfrente como horizonte y al oeste como lugar para caminar.**

**El arroyo corre al revés de como se dijo.** «Baja de la sierra, alimenta el tajamar y sigue por la alcantarilla hacia enfrente» sería agua cuesta arriba: la sierra está enfrente. Lo coherente es **sierra → campo de enfrente → alcantarilla → bajo del oeste → tajamar**. El tajamar es el final: la compuerta del paredón da al terraplén seco y al sendero de la persecución, así que queda cerrada y sin cauce aguas abajo («en noviembre está bajo»).

**Ningún mirador ve todo lo pedido.** Con la niebla del juego, a 100 m de día queda el 22 % de lo que hay y de noche el 9 %. Un mirador sirve si está a menos de 70 m de lo que muestra. El del oeste cumple con la estación, la ruta y la banquina; el pueblo queda afuera. Y «las luces de un auto parado en la banquina» hoy no existen: el auto de Julián espera a oscuras (`acecho.gd`). Las dos cosas quedan como decisiones (§9).

## 2. El plano

### Croquis

Arriba es el norte. Cada carácter son 3 m de ancho y cada renglón 4 m; el dígito es la altura dividida 1,5 m (`6` son 9 a 10,5 m; `.` es menos de un metro). `~` el arroyo, `=` la ruta, `#` el playón, `:` los paseos. Lo que está en blanco vale cero.

```text
         la Aguada             quebrada        LOMA DEL PUESTO (cresta z −107, 10 m)
 -128          ..0123444432122222110........000111111111111111110.....
 -124         ..11234444432122~22210..0011111122222222222222222221110.....
 -120        .0123344544321121~221100111222222333333333444444433322211110.......
 -116      ..01234455544321121~221111222333334444444455555555554443332221111100......
 -112     ..12334555544321111~121112223344444445555555555566666555444433322222111110..............
 -108    ..123445555543211111~112222333444455555555566666666666665555544443333322221111111110000..............
 -104   ..123455665543210011~112223334444555555555555666666666666665555554444443333322222222211111111111111111
 -100  ..123455665543210.01~~122333334444444455555555555555566665555555555544444444333333333222222222222221111
  -96  .123456666543210.000~0122333333334444444444444444445555555555555554444444444443333333333332222222222222
  -92  123456666554210...0~~0112222233333333333333333333333344444444444444444443333333333333333332222222222222
  -88  13456676654320.....~.0011222222222222222222222222222222222222233333333322222222222222222222222222221111
  -84  2356677654321.. ..~....01111111111111111111111111111111111111111111111111111111111111111111111111111111
  -80  245677765321..    ~....................................................................................
  -76  34567776431.      ~   ═══════════ alambrado del perímetro (z −75), como hoy ═══════════════════════════
  -72  34677765431.    :~~
  -68  35677765421.   : ~          CAMPO DE ENFRENTE · llano · caminable como hoy
  -64  45677765421.   : ~          maíz bajo · ranchos del Puesto · caballos · potrero · molino
  -60  35667665320.   : ~
  -56  2455555421..   :~  vado
  -52  1234554421..   ::
  -48  0133444321..   ~ :          casa de Irma (−54, −40)        ranchos (−16, −44) (22, −44)
  -44  .112222210.     ~:
  -40  ...111111..     ~ :
  -36     .......      ~ :::::::::::::::::::: tranquera de la estancia (−22, −31,5)
  -32                  ~ alcantarilla            AUTO GRIS (−9, −26,8)
  -24  ════════════════╪══════════════ RN 8 · llana de punta a punta · abra entre los cerros al oeste ════════
  -20  ════════════════╪═══════════════════════════════════════════════════════════════════════════════════
  -16                  ~                     #############
  -12                 ~~:::::::::::::::::::  #############   CAMPO DEL SUDESTE Y PUEBLO · llano, como hoy
   -8   .011111111..  ~: ....00............: #############
   -4  .12222222221. ~~:.0112222221111100..:.#############
    0  013444444321. ~.::::::M::::::::::::::P#############   M mirador (−65, 0,6) a 5,5 m
    4  124566543221. ~.:.1122222222211110..eu#############   P portillo (−18,1, −0,5)
    8  124566532100. ~:.....00000000.......eu#############   eu eucaliptos · gomería (−12,5, 6,1)
   12  0134564320     ~   ─────────── alambrado sur y monte del fondo: llano, no se toca ───────────
   16  0134554320      ~
   20  .124444310      ~       MONTE DEL FONDO (sendero, huella vieja, claro)
   24  .12344321.      ~~
   28  .12343320.       ~
   32  .12333210.        ~
   36  .1233321..        ~     orilla norte ─────────┐
   40  .1233321.          ~                 TAJAMAR  │ paredón (x −45,4)
   44  .1233321.          ~→ entra por la punta oeste (−73, 48)
       morro del oeste
```

### Qué queda llano

La altura vale **exactamente cero** en cuatro rectángulos que cubren todo lo que hoy tiene piso, recorrido o medición. Son los que usa la función de altura (`LLANO`):

| Rectángulo (x, z, ancho, largo) | Qué protege |
|---|---|
| `(-320, -34, 700, 22)` | La ruta y las dos banquinas de punta a punta, con la calle de postes (z −30). Por ahí pasan el camión, los autos, la F-100, los clientes y el auto de Julián cuando huye. Es la misma boca que `caserio.BOCAS` deja sin monte. |
| `(-96, -76, 268, 42)` | El campo de enfrente hasta el alambrado del perímetro: el recorrido de doña Irma, su casa, el atadero de Chiquito, los ranchos, los caballos, las vacas, el maíz y el fondo del plano final del auto gris. |
| `(-19.5, -12, 340, 400)` | La estación y el playón, el campo del sudeste, la calle Los Talas, el pueblo, la laguna. |
| `(-102, 11.4, 84, 300)` | Todo `Fondo.MONTE` (el monte de la persecución completo, no sólo lo caminable), el tajamar, y lo que sigue al sur. |

El relieve arranca en el borde de esos rectángulos con pendiente cero y nunca supera los 37° al despegarse (`TALUD`), así que no hay escalón ni pared en ningún empalme.

### Las piezas

| Pieza | Dónde | Alto | Pendiente | Se camina | Para qué |
|---|---|---|---|---|---|
| **Loma del Puesto** | Detrás del alambrado del norte. Cresta de (−52, −98) a (172, −94), más alta en (30, −106). Falda de z −77 a −106. | 10 m (5 a 9 en las puntas) | falda 27° | No | El horizonte de la ventana de la caja: desde el mostrador la cresta queda entre 3° y 4,2°; con monte encima llega al dintel (≈ 5,2°). El monte viejo del perímetro (z −98 a −82), hoy una tira plana, pasa a estar parado en la falda. |
| **Cerro de la Aguada** | Al noroeste, detrás del alambrado oeste del campo de enfrente. Cresta de (−114, −44) a (−84, −128), más alta en (−120, −64). | 11,5 m | cara este 37° | No | Cierra el oeste del campo de enfrente y es el fondo de la casa de Irma. Con la loma del Puesto forma la quebrada del arroyo. |
| **Morro del oeste** | Al oeste del bajo, al sur de la ruta. Cresta de (−110, −5) a (−120, 86), más alta en (−116, 5). Baja a 5,5 m frente al tajamar y a 3,5 m al sur. | 10 m | cara este 37° | No | El cerro «cerca que se ve» desde el playón (a 105–115 m, 4° a 5° sobre el horizonte) y la pared del bajo. Lleva encima el monte viejo del oeste. |
| **El abra** | x < −96, z −34 a −12 | 0 | — | Es la ruta | La RN 8 sale hacia Achiras entre la Aguada y el morro. Llegando desde el oeste, la estación aparece al pasar el abra. |
| **La quebrada** | Entre la Aguada y la loma del Puesto, de (−79, −75) a (−62, −124). Un collado bajo une los dos cerros. | el cauce sube de 0 a 3 m | laderas 34° | No | De ahí baja el arroyo. Se ve desde el campo de enfrente y desde la ruta. |
| **El lomo** | Campo del oeste: de (−22, 0) a (−83, 1). Cresta por z ≈ 0,6. | 5,5 m en x −63 a −67 | por la cresta 8,5°; cara norte hasta 40°; barranca sur 45–49° | **Sí** | La loma para pasear y el mirador. |
| **El bajo** | Entre el lomo y el morro: x −91 a −83, z −16,6 a 11,4 | 0 | — | **Sí** | El valle del arroyo: lo único frondoso de verdad. |

Distancias que mandan: la cresta del Puesto queda a 106 m del centro del playón; la del morro, a 115; la de la Aguada, a 134 (en el borde del plano lejano de la cámara, ver §8).

### El arroyo

Sin cavar: el agua es un plano a −0,04 m, como el tajamar y la laguna, y el «bajo» lo hacen las laderas que suben a los costados. Cavar obligaría a partir la losa única del pastizal y a bajar a Nico de −1,5 m, donde el juego lo devuelve al inicio.

| Tramo | Recorrido (x, z) | Ancho | Qué es |
|---|---|---|---|
| **Quebrada** | (−62, −124) → (−66, −110) → (−72, −96) → (−77, −84) → (−79, −75) | 1,5 m | Baja 3 m en saltitos sobre piedra. Detrás del alambrado: se ve y se oye, no se llega. |
| **Enfrente** | (−79, −75) → (−80, −68) → (−82, −58) → (−86, −48) → (−83, −38) → (−84, −29,4) | 2,5 m | Cruza el arado del oeste con dos meandros. Vadeable entero (frena como el agua del tajamar); un **vado de piedras** en (−84, −52). |
| **Alcantarilla** | (−84, −29,4) a (−84, −17) | — | Dos cabeceras de hormigón de 0,9 m con la boca oscura, una en cada banquina, y dos guardarraíles bajos. El agua no se dibuja debajo de la ruta. Queda entre los postes de luz de x −80 y −96. |
| **El bajo** | (−84, −17) → (−86, −11) → (−88,5, −4) → (−89,5, 3) → (−88,5, 8) → (−86, 11,4) | 3 m, con una **olla** de 5 m en (−89, 3) | Pegado al pie del morro. La orilla este es una playita de canto rodado. |
| **Monte** | (−86, 11,4) → (−84, 20) → (−80, 30) → (−77, 38) | 2 m | Un corredor de 5 m sin árboles por el borde oeste del monte del fondo, a más de 40 m del sendero. |
| **Boca** | (−77, 38) → (−74,5, 45) → (−73, 48) | 2 m | Entra al tajamar por la punta oeste del agua, adentro del abra que ya está sin árboles, sobre lo hondo donde nadie llega. A 27 m del paredón y 21 m de la zona de la captura. |

El corredor del monte es **lo único que toca el fondo**: unos 25 árboles y matas menos, todos al oeste de x −74, sacados *después* de sembrar para no mover ningún otro (§6). Pasa a 5 m del rincón noroeste de la orilla norte del tajamar (−70, 38), donde la historia no pone nada. La boca llega en diagonal desde el noroeste: desde el paredón no hay línea recta por el hueco. De día, desde la orilla norte del tajamar, se ve entrar el agua (está bien: es la respuesta a «de dónde le llega»). De noche, sin luz propia, no se ve.

## 3. Los paseos

### La vuelta del lomo (nueva, 163 m)

| Tramo | De → a | Largo | Caminando | Pendiente máx. | Qué pasa |
|---|---|---|---|---|---|
| **Subida** | portillo (−18,1, −0,5) → (−24, 0,2) → (−30, 0,2) → (−40, 0,4) → (−50, 0,6) → (−60, 0,6) → mirador (−65, 0,6) | 49 m | 24 s | 8,5° | Por la cresta. A la izquierda quedan primero los eucaliptos y después los álamos que ya existen. |
| **Bajada** | (−67, 0,6) → (−71,5, 0,7) → (−76, 0,8) → (−80,5, 0,9) → (−84,5, 1,6) | 18 m | 9 s | 17,8° | Por la nariz del lomo, de frente al morro. |
| **Orilla** | playita (−86, 7,5) ↔ (−84,5, 1,6) → (−84, −4) → (−82,5, −10) → (−81, −13,8) | 22 m | 11 s | llano | Entre los sauces, con la olla y las piedras. |
| **Vuelta** | (−81, −13,8) → (−40, −14) → (−28, −12,6) → (−24, −6) → portillo | 73 m | 36 s | llano | Por el pie del lomo, junto al alambrado de la banquina. |

- **Dónde arranca, para que se encuentre solo.** Un **portillo** en el alambrado oeste del playón, en z −0,5, entre los postes de z −2 y z 1: a 5 m de la puerta de la gomería y a la vista desde los surtidores. Del otro lado, una huella de tierra pisada que sube, y el grupo de eucaliptos, que es lo más alto que hay cerca de la estación: marca el lugar desde cualquier punto del playón. No hace falta cartel.
- **No espanta al auto gris.** El portillo queda a 27,8 m de `acecho.ENFRENTE` (huye a menos de 25) y todo el paseo se aleja. Mirarlo desde el mirador cuenta como «mirado»: el rayo sale limpio, con 0,7 m de despeje.
- **Qué se ve desde arriba** (ojo a 7,1 m sobre el playón, a 65,2 m del centro del shop): la estación de costado con la marquesina y los surtidores; el playón entero; la ruta hasta x 60 al este y hasta el abra al oeste; la casa de Irma a 42 m; la alcantarilla a 27 m y el arroyo al pie; el auto gris a 63 m con línea limpia; los tres cerros alrededor y la sierra pintada detrás. De tarde, a esa distancia, la niebla deja el 37 %; de noche, el 20 %: se ven la marquesina y el neón, y del pueblo apenas un resplandor.
- **Por qué a 65 m y no más cerca.** A menos de 58–62 m del shop el juego dibuja todo el interior (`afueras._ocultar_interior`). El mirador queda del lado de afuera de ese umbral, sin parpadeo: el interior aparece bajando, a mitad de la cresta.
- **El mirador en sí:** una repisa llana de 4 × 5 m con una pirca baja en media luna del lado de la barranca y una piedra grande para apoyarse. Ningún árbol en la cuña que mira a la estación y al auto (§4).

### El arroyo de enfrente (100 m, llano, sin colisión nueva)

De la tranquera de la estancia (−22, −33) por la huella que ya va a lo de Irma, y de ahí al oeste: (−50, −33,5) → (−66, −33,5) → (−78, −36) → (−80, −45) → vado (−83,5, −52) → orilla oeste (−88, −52) → (−88, −66) → (−84, −73), al pie de la quebrada, contra el alambrado. 49 s caminando. Todo sobre el piso que ya existe: el arroyo se dibuja encima y frena el paso. La tranquera de la estancia queda a 14 m del auto gris, como hoy: quien va al arroyo mientras el auto está, lo espanta, igual que quien va a lo de Irma.

No hay un tercer paseo: el campo del oeste queda entero ocupado por el lomo y el bajo, y abrir otra salida es darle al jugador otra forma de perderse.

## 4. Vegetación

Sierra chica cordobesa, no selva. Regla general: **alto sólo donde no hay una visual; frondoso sólo junto al agua; enfrente, bajo.** Todo sin sombra propia y sin cuerpo salvo indicación. En la maqueta cada especie es un volumen gris con su alto y su ancho.

| Zona | Rectángulo (x; z) | Qué | Alto | Cuánto | Cuidado |
|---|---|---|---|---|---|
| **Eucaliptos de la gomería** | −31 a −20,5; 3 a 10,5 | Eucaliptos en dos filas | 14–17 m | 8 | Sólo al sur de z 3: al norte taparían la estación vista desde el mirador y entrarían en el plano final «entrega». Fuera del cuadro de la portada, de la cámara 1 y del corredor claro → estación. Sin sombra: de tarde oscurecerían el playón. |
| **Cresta del lomo** | −60 a −30; lado sur de la huella | Los 7 álamos que ya están en (−46, 6), subidos al terreno; molles y talas | 4–6 m (álamos 5–10) | 12 nuevos | Nada del lado norte de la huella entre x −67 y −30: es la cuña del mirador y la visual de la ruta al oeste. |
| **Cara norte del lomo** | −60 a −26; −10 a −2 | Espinillos sueltos y pajonal | 1,5–2,5 m | 10 | Por debajo de la línea mirador → banquina. Ninguno a menos de 4 m del alambrado de la ruta. |
| **El bajo** | −91 a −80; −9 a 11 | **Sauces criollos** sobre las dos orillas, **álamos** en fila al pie del morro, cortaderas y totoras | sauces 7–9 m, álamos 10–13 m | 12 sauces, 6 álamos, 30 matas | Lo frondoso. Nada de más de 1 m al norte de z −9: es la franja por donde se ve huir al auto. Los sauces altos, al sur de z −2, para no tapar la ruta desde el mirador. |
| **Falda del morro** | −104 a −91; −10 a 11 | Monte serrano cerrado: molles, cocos, talas, piedra a la vista | 4–7 m | 35 | Más el monte viejo del oeste, que sube con el terreno. |
| **Falda del Puesto** | −60 a 110; −114 a −98 | Monte serrano en la parte alta y la cresta; pajonal en la baja | 4–6 m | 110 | Completa hacia arriba la tira de monte viejo (z −98 a −82), que queda parada en la falda. Es lo que se ve por la vidriera. |
| **La Aguada** | −125 a −98; −95 a −40 | El monte viejo, subido; talas y piedra | 4–6 m | 40 nuevos | — |
| **Quebrada y arroyo de enfrente** | −93 a −70; −74 a −37 | Sauces en dos grupos, cortaderas, chilcas, totoras, piedras del vado | sauces 6–8 m | 8 sauces, 25 matas | Sauces sólo en x ≤ −70 y z ≤ −37: fuera del recorrido de Irma y del plano «entrega». Tronco con cuerpo si cae donde se camina. |
| **Enfrente, franja de la banquina** | −34 a 16; −45 a −27,4 | Pajonal corto, chilcas, cardos al pie del alambrado | **≤ 1 m** | 40 matas | Es el fondo del auto gris y el primer plano de la portada: nada alto, ningún cuerpo, nada nuevo en x −17 a −3, z −33 a −18. |
| **Enfrente, monte ralo del este** | 44 a 148; −74 a −40 | Espinillos y algún tala en las cabeceras de los lotes y contra el alambrado del fondo | 2,5–4 m | 18 | Fuera del potrero de las vacas, del corral de los caballos y del arado. A más de 50 m del auto, al costado de la visual. |
| **Pircas** | Detrás de los ranchos (z ≤ −47), en el mirador, en la cresta del lomo, sueltas en las faldas | Piedra seca | 0,6–0,8 m | ≈ 120 m | Las del Puesto, con cuerpo; ninguna en la franja de la banquina. |
| **El fondo, el playón, el pueblo** | — | **Nada** | — | — | No se tocan en la 4.1. |

**Claro, no oscuro.** Los cerros lejanos se leen por la bruma como siluetas claras, no negras. El pasto de las faldas va un punto más claro y más dorado que el pastizal de hoy; la piedra, gris clara. Ninguna sombra nueva cae sobre el playón. Hay que mirar el atardecer (sol al oeste a 7°): el morro y el lomo quedan a contraluz y es la primera hora de cada día.

## 5. Los límites

Ninguna pared invisible queda a la vista sin algo que la explique. Las salidas siguen siendo las de hoy más **una**: el portillo.

| Rumbo | Qué lo cierra (a la vista) | Qué hay detrás | Estado |
|---|---|---|---|
| **Norte** (campo de enfrente) | Alambrado del perímetro, z −75 | La falda del Puesto con monte | Como hoy; ahora se ve por qué no se pasa. |
| **Noroeste** | Alambrado oeste, x −95; el arroyo sale por debajo, con palos colgados del último hilo | La Aguada y la quebrada | Como hoy. |
| **Puntas de la ruta** | El frenado de siempre y lo que dice Nico | El abra al oeste, el llano al este | Como hoy. |
| **Lomo, lado norte** | Alambrado de la banquina, z −16,6 | La ruta | El alambrado y su pared ya existen. |
| **Lomo, lado sur** | Pirca sobre el filo de la barranca (x −70 a −34) y alambrado nuevo que continúa hacia el oeste el del playón (x −34 a −18, z 10,6) | La barranca (45°) y el monte del fondo | Nuevo. |
| **Bajo, lado oeste** | El arroyo y, detrás, la barranca de piedra del morro: 2,5 m casi a pique entre las raíces de los álamos | El morro | Nuevo. El agua es vadeable; la piedra no. |
| **Bajo, lado sur** | Alambrado en z 10,8, de x −91 a −70, que cruza el arroyo con palos colgando sobre el agua | El monte del fondo y el cauce hacia el tajamar | Nuevo. |
| **Lomo, lado este** | El alambrado oeste del playón | El playón | El portillo es el único paso. |
| **Tajamar** | Lo hondo y sus paredes | La boca del arroyo | Como hoy. |
| **Sur, este** | — | — | Sin cambios. |

Cada límite nuevo lleva su pared (`af._muro`, levantada a la altura del terreno) justo detrás de lo visible y su línea en la voz de Nico, que se escribe en la etapa de arte con las reglas de `JUEGO-LIMPIO.md`. No se llaman `borde_monte`: ese nombre le hace a `fondo.gd` plantar matas y abrir pasillos en el monte de la persecución.

## 6. Cómo se implementa

### Una sola fuente de altura

`juego/relieve.gd`, clase sin dependencias (no precarga a nadie; la precargan `playa.gd`, `caserio.gd` y `afueras.gd`):

```gdscript
static var activo := false  # lo prende turno.gd con --relieve; apagado, altura() devuelve 0
static func altura(x: float, z: float) -> float
static func pie(x: float, z: float) -> Vector3     # (x, altura - 0,05, z): donde se apoya algo
static func normal(x: float, z: float) -> Vector3
static func en_cauce(p: Vector3, medio_ancho := 2.5) -> bool
```

La receta de `altura`, que es la de `herramientas/relieve_croquis.py` (se porta tal cual, con las mismas tablas):

1. Si el punto está en `LLANO` (cuatro rectángulos, §2), **devuelve 0 antes de calcular nada**. Es la garantía y además el atajo: casi todas las consultas caen ahí.
2. `forma`: el máximo de los lomos (el Puesto, la Aguada, el morro, el collado de la quebrada y el lomo). Cada uno es una polilínea de cresta `(x, z, alto, medio_ancho)`; su aporte es `alto × (1 − u²)²` con `u = distancia / medio_ancho`.
3. Se recorta con el **talud**: `min` suave contra `TALUD × d² / (d + ARRANQUE)`, con `d` la distancia a lo llano. Arranca con pendiente cero y nunca pasa de 37°.
4. Se aparta del arroyo: se multiplica por un escalón de la distancia al cauce (0 a 2 m, 1 a 6,5 m). En la quebrada no se anula: el cauce sube con el collado y sólo se le marca una muesca del 25 %.
5. **La huella manda:** a menos de 1,5 m de un paseo la altura es la del perfil del paseo (sus nodos traen el alto) y se funde con el terreno hasta los 4,5 m. Así la pendiente de lo que se camina se elige, no se mide después.

Las tablas (`LLANO`, `LOMOS`, `CAUCE`, `SUBIDA`, `BAJADA`…) son literales en `relieve.gd`. `prueba_relieve.gd` las coteja con las constantes de los dueños (`Afueras.CAMINABLE`, `PLAYON`, `Fondo.ZONAS`, `Fondo.MONTE`, `Tajamar.SECTOR`, `Caserio.BOCAS`): si alguien mueve un borde, la prueba avisa.

### La malla, por paños

`relieve.montar(af)` arma el terreno como `ArrayMesh` (posición, normal, color) con el **mismo material de los lotes de afueras** (`_material_pueblo`: mismo programa, nada que compilar). Sin sombra, sin `visibility_range`, hijos directos de afueras con nombre propio (`relieve_*`, nunca `lote_k*`: `desvio_luz` les prendería la sombra).

| Paño | Cubre (x; z) | Grilla | Triángulos |
|---|---|---|---|
| `relieve_norte_c` | −50 a 75; −131 a −76 | 4 m | ≈ 880 |
| `relieve_norte_e` | 75 a 175; −120 a −76 | 4 m | ≈ 550 |
| `relieve_noroeste` | −135 a −50; −131 a −76 y −135 a −96; −76 a −34 | 4 m | ≈ 800 |
| `relieve_morro` | −135 a −102; −12 a 90 | 3 m | ≈ 750 |
| `relieve_bajo_o` | −102 a −44; −17 a 11,4 | 2 m | ≈ 820 |
| `relieve_bajo_e` | −44 a −19,5; −17 a 11,4 | 2 m | ≈ 350 |

- La malla va a `altura − 0,05`: al ras del piso físico de afueras y 4 cm por encima de la losa del pastizal, que queda debajo. Los triángulos con los tres vértices en lo llano no se emiten: **el relieve no tapa ni reemplaza ninguna losa**.
- `relieve_bajo_e` es chico a propósito: es el único paño que entra en `PLAYON.grow(10)` y al que le llegan las lámparas de las columnas.
- El color por vértice pinta la huella (más clara), el lecho y la playita. En la maqueta, gris.
- Al norte de z −87,5 hoy no hay suelo (el cielo pinta campo lejano): ahí el paño es el único piso que se ve, y por eso pasa 20 m de la cresta.

### La colisión

Sólo donde se camina: el campo del oeste. Un `StaticBody3D` en la capa 1 con un `ConcavePolygonShape3D` hecho con **los mismos triángulos** de `relieve_bajo_o` y `relieve_bajo_e` (lo que se pisa es lo que se ve), colgado del sector `j.cercania.sector("bajo", Rect2(-96, -17, 77, 29), 50)`, así sale de la física cuando Nico está lejos. Lo de enfrente que no hace horizonte va en un segundo sector, `j.cercania.sector("arroyo_enfrente", Rect2(-94, -76, 26, 48), 60)`. En el mismo sector: las paredes de los límites, los troncos sólidos (una caja fina por tronco en un solo cuerpo, como `fondo.gd`), y un piso de seguridad llano a −0,25 m para que nada caiga al vacío.

Los cerros, las faldas y la quebrada **no tienen cuerpo**. El arroyo de enfrente tampoco: va sobre el piso de caja que ya existe.

Con esto no cambia nada para quien no es Nico: la gente, el perro (que no sale de la grilla del playón), los animales, los autos y el camión siguen moviéndose con Y fija sobre lo llano.

### Cómo se apoya lo nuevo

Todo lo que se planta o se construye fuera de lo llano pide su Y a `Relieve.altura`: árboles y matas (pie en `altura − 0,1`), pircas y piedras (`af._p` con la normal del terreno), postes de alambrado (un constructor propio en `relieve.gd` que baja cada poste a su altura). `relieve.gd` usa **su propio** `RandomNumberGenerator`: ni `afueras.azar` ni `caserio.azar`, que son secuenciales y un dado de más corre todo lo que viene después.

- Lo quieto y chico (pircas, cabeceras, guardarraíles, piedras, postes) va a los lotes de afueras con `af._p` y `af._t3`: cero llamadas nuevas. Por eso `relieve.montar(af)` corre **entre `_fondo()` y `_pasto_armar()`**, antes de `_cerrar_lotes()`.
- Árboles: una malla por silueta (**alto** para eucalipto y álamo, **llorón** para sauce, **chato** para espinillo, molle, tala y coco) con tronco y copa en la misma malla y color por vértice; un MultiMesh por silueta y por zona, con las banderas del material `hojas` de `caserio.gd` (comparte programa). Los que hacen horizonte, hijos de afueras, siempre prendidos; lo de cerca del bajo, en el sector.
- Agua: una cinta a −0,04 por tramo (enfrente, bajo, monte), con `Laguna.sombreador_agua()`; la de la quebrada sigue al terreno. La del bajo y la del monte van en el sector `bajo`; la de enfrente, en `arroyo_enfrente`: desde la caja no se dibuja ninguna.
- Pajonal: MultiMesh propios por zona con el sombreador del pasto de afueras; no se agregan filas a `_pasto_armar` (cambiarían la siembra de todo el campo y el conteo que vigila `prueba_afueras`).

### Ganchos en el código que ya existe

Con `Relieve.activo` apagado ninguno cambia nada: `altura` da 0 y las pruebas de hoy corren sobre el mundo de hoy.

| Dónde | Qué | Por qué |
|---|---|---|
| `turno.gd`, junto a `--sin-afueras` | `Relieve.activo = depurar("--relieve")` | La bandera de la maqueta. Al aprobarse, pasa a prendido de fábrica. |
| `afueras.build()`, entre `_fondo()` y `_pasto_armar()` | `relieve = Relieve.new(); add_child(relieve); relieve.montar(self)` | Paños, sectores, arroyo, límites; registra en `_evitar` lo que el pasto no pisa. |
| `afueras.build()`, después de `_abrir_playon()` | `relieve.abrir_portillo()` | Parte el tope lateral oeste del playón en dos, como hizo la tranquerita con el tope sur. |
| `afueras.dentro()` | `or (relieve and relieve.dentro(q))` | Lo que Nico suelta en el lomo se queda ahí. No se suma a `CAMINABLE`: `prueba_afueras` recorre esos rectángulos suponiendo piso a nivel. |
| `afueras.gd`, el bucle de «lo que dice Nico contra el perímetro» | recorrer también `relieve.BORDES` | Los límites nuevos hablan. `afueras.BORDES` no se toca. |
| `caserio.gd:531` y `afueras.gd:2267` | `-.1` → `Relieve.altura(p.x, p.y) - .1`; `-.08` → `Relieve.altura(...) - .08` | El monte viejo y el pasto del perímetro suben con la falda. No cambia ningún dado. |
| `playa.gd`, alambrado de x −18 y álamos | abrir los hilos en el portillo (como `BOCA_X` en el del sur) y subir el grupo de (−46, 6) a su altura | El portillo se ve; los álamos no quedan enterrados. |
| `fondo.gd`, antes de `_multimalla` | sacar de `copas` y `troncos` los que caen en `Relieve.en_cauce` | El corredor del arroyo. **Después** de sembrar: `_despejado()` no se toca, porque saltearía un dado y movería todo el monte. `arboles` se cuenta antes. |
| `animales._conejo_posible` | `and Relieve.altura(p.x, p.z) < .2` | Los conejos corren con Y fija: no nacen en la loma. |

Además, sin tocar código ajeno: `relieve.montar` libera los nodos `arado_-93_-13` y `maiz_-56_-12` de `sembrados.gd` (los dos lotes del campo del oeste), registra sus miradores de precalentado (`lomo_pie`, `lomo_mirador`, `bajo_arroyo`, `arroyo_enfrente`, con el ojo a 1,6 m sobre `altura`) y cuelga las dos vistas nuevas del presupuesto. Las herramientas que paran a Nico en Y 0 (`medir_rendimiento.gd`, `perfil_dibujo.gd`, el paseo de `prueba_cercania.gd`) pasan a usar `Relieve.altura`.

### Costo previsto

Sin luces nuevas. Unos 4.100 triángulos de terreno y menos de 30.000 de vegetación en total (el presupuesto no tiene tope de triángulos; lo escaso son las llamadas).

| Vista medida | Margen hoy (llamadas) | Lo nuevo que entra en cuadro | Estimado |
|---|---|---|---|
| `tarde_shop` (la más pesada, mira al norte) | 193 | 3 paños del norte, monte de la falda (2), enfrente (4) | +9 |
| `tarde_llegada` | 194 | paños del norte y del oeste, monte, eucaliptos | +12 |
| `playon` | 184 | según hacia dónde mire | +8 a +12 |
| `campo` | 236 | paños del norte, monte, enfrente | +7 |
| `portada` | 112 | nada: mira al sur | 0 |
| `claro` (la más justa) | 87 | paños del bajo y del morro, sus árboles, agua | +8 |
| `sendero`, `tajamar` | 194, 227 | ídem | +8 |
| `loma_mirador` (nueva) | tope propuesto 900 de tarde, 600 de noche | — | medir |
| `arroyo` (nueva) | tope propuesto 400 | — | medir |

Desde el fondo no hay oclusión: lo del oeste se dibuja aunque lo tape el monte. Si `claro` pasa de +15, lo del norte se oculta con la cámara al sur de z 24, con la misma regla que ya usa el interior de la estación (`cercania.SUR_OCULTA`).

Carga: la malla y las consultas de altura son GDScript por vértice; se arman en bloques con `j.carga.paso` y deberían sumar menos de medio segundo, más unos 120 ms por cada mirador de precalentado.

## 7. La maqueta en gris

### Qué muestra

Con `--relieve`: los seis paños en gris claro con la huella marcada, el arroyo como cinta azul gris, la alcantarilla, el portillo abierto, los límites (pircas y alambrados como cajas), y la vegetación como **volúmenes grises por silueta** (alto, llorón, chato) en sus zonas y con sus alturas. El mundo de hoy queda con sus colores, para que se lea qué es nuevo. El campo del oeste **se camina**: la colisión ya está, así el mirador se prueba parado ahí y los tiempos se miden con un caminante automático. El monte viejo ya sube con las faldas.

Sin `--relieve`, el juego y todas las pruebas son los de la 4.0.3.

### Capturas

`juego/medicion/capturas_relieve.gd`, calcado de `capturas_fondo.gd`, con el `--sin-presentar` de `capturas_aspecto.gd` porque la ventana suele quedar tapada. Las imágenes salen del viewport del juego, sin HUD.

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 \
  --script res://medicion/capturas_relieve.gd -- --relieve --sin-presentar --salida ../capturas/4.1/relieve
```

Ocho vistas para aprobar. Todas de tarde (18:00); las marcadas, también al atardecer (A) y de noche (N). En todas está puesto el auto gris en la banquina (`j.acecho.banquina(true)`).

| # | Vista | Desde (x, y, z) | Hacia | Qué se aprueba |
|---|---|---|---|---|
| 1 | `caja` (A, N) | (−0,16, 1,6, 3,72) | (2, 1,6, −40) | El horizonte de la ventana: la loma del Puesto bajo el dintel, y el auto gris entero contra el campo. |
| 2 | `playon_enfrente` (N) | (2, 1,6, −14) | (−6, 1,4, −45) | Enfrente desde los surtidores: el auto, lo bajo, la falda. |
| 3 | `playon_oeste` (A) | (−6, 1,6, −6) | (−66, 5, 0,6) | El portillo, los eucaliptos, el lomo, el morro y el abra. Si el paseo «se encuentra solo» se ve acá. |
| 4 | `ruta_oeste` | (−90, 1,6, −21,2) | (0, 2,5, −8) | Llegando desde Achiras: se sale del abra, la alcantarilla adelante, el lomo a la derecha y la estación al fondo. |
| 5 | `ruta_este` | (95, 1,6, −24,8) | (−10, 2,5, −12) | Llegando desde Sampacho: la loma del Puesto a la derecha y la estación contra la sierra pintada. El morro y la Aguada quedan a más de 190 m: de este lado no se dibujan, y hay que ver si se extraña. |
| 6 | `calle_pueblo` | (50, 1,6, 30) | (0, 4, −10) | Desde la calle Los Talas, saliendo del pueblo: cuánto del relieve llega a verse desde ahí (poco, y hay que verlo). |
| 7 | `mirador` (A, N) | (−65, altura + 1,6, 0,6) | (0, 2, −6); segunda toma hacia (−9, 0,7, −26,8) | Lo que se gana subiendo: estación, ruta, banquina. |
| 8 | `planta` | cenital ortogonal, x −135 a 175, z −131 a 92 | — | El plano con rótulos: cerros con su altura, arroyo, alcantarilla, paseos con sus metros, portillo, mirador, límites, y en rojo las zonas que no se tocan. |

Y dos más, sólo de tarde, que conviene mostrar: `bajo` (playita (−85, 1,6, 6) mirando al norte por el arroyo) y `arroyo_enfrente` (vado (−82, 1,6, −50) mirando a la quebrada).

### Controles (no son para aprobar: son para no romper)

Se guardan en `capturas/4.1/relieve/control/`, **con y sin `--relieve`**, y se comparan de a pares.

| Control | Cómo | Pasa si |
|---|---|---|
| Caja → auto gris | vista 1 y rayo en la capa 1 | El auto se ve igual que hoy; `prueba_acecho` verde. |
| Playón → auto gris y la fuga | desde (−9, 1,6, 2,5) y desde (−9, 1,6, −2) hacia x −114 | Despeje ≥ 0,7 m: el auto se ve prender las luces desde donde se lo puede espantar. |
| Plano final «entrega» | cámara de `plano_final.gd` | La puerta de Irma limpia; la Aguada entra como fondo claro, sin tapar. |
| Portada | los seis planos de `titulo.gd` | Idénticos. |
| El fondo | `capturas_fondo.gd` completo (27 vistas), `mie_turno` y el apagón del sábado | Idénticas salvo `tajamar`, `desde_el_agua` y `pajonal`, donde de día puede verse la boca del arroyo. El morro **no asoma** sobre el monte. |
| Persecución | `prueba_persecucion`, `prueba_persecucion_azar`, `prueba_fondo`, `prueba_tajamar`, `medir_fondo.gd` | Verdes y con los mismos tiempos. |
| El plano lejano | caminar el playón de este a oeste mirando al noroeste, un cuadro por metro | La Aguada no aparece ni desaparece a la vista. |
| Lo llano | `prueba_relieve`: grilla de 1 m sobre `LLANO`, todos los recorridos de `personas`, `rutinas`, `acecho`, las cámaras de título y finales | `altura == 0` en todos. |
| Los paseos | `prueba_relieve`: caminante automático | Pendiente ≤ 20° en la huella, tiempos de §3 ± 10 %, nunca por debajo de −0,3 m, no se sale por ningún límite. |
| Todo lo demás | `python3 herramientas/verificar_demo.py --paralelo 6`, sin y con la bandera | Sin fallos. Ninguna prueba queda pendiente. |
| Rendimiento | `perfil_dibujo.gd --solo tarde_shop,tarde_llegada,claro,noche_desde_ruta` y `medir_rendimiento.gd --presupuesto`, en Alta y en Baja, antes y después | Dentro de los topes; se guardan los CSV. |

## 8. Lo que puede salir mal y ya se sabe

- **Desde el fondo del playón el lomo tapa la ruta al oeste.** Parado al sur de z ≈ 2 (detrás de la gomería), el lomo queda entre Nico y la ruta entre x −45 y −110. No afecta a la historia: el auto sólo huye con Nico a menos de 25 m, o sea al norte de z −1,8, y desde ahí la visual pasa limpia (0,7 m de despeje). Es un cambio de paisaje y hay que mirarlo en la vista 3.
- **El morro puede asomar desde el tajamar.** Desde la orilla sur queda a 6° sobre el horizonte y el monte de la orilla norte tapa entre 4° y 8°: de día puede verse una línea entre copas. Si el control lo muestra, se baja la cumbre de 10 a 8 m; la tabla de lomos lo resuelve en una fila.
- **La Aguada está en el borde del plano lejano.** En el playón la cámara corta a 135 m (190 afuera) y la cumbre queda a 134 del centro: desde la mitad este del playón, parte del cerro cae del otro lado. A esa distancia la niebla de la tarde deja el 13 %, y el monte viejo ya vive con ese corte, pero un cerro es más grande. Si se nota: se adelanta la cumbre 10 m o se baja. **No se toca `cam.far`.**
- **La niebla aplana lo lejano.** A 100 m de tarde queda el 22 %; la sierra pintada casi no se vela y los cerros de malla sí: pueden verse más lavados que lo que tienen detrás. La maqueta lo muestra tal cual; la respuesta es una decisión (§9).
- **El lomo es bajo.** 5,5 m es lo que entra entre la ruta y el monte del fondo sin tocar ninguno de los dos. Para 8 o 9 m habría que meterlo en el monte de la persecución: no.
- **El material del suelo lee el alumbrado del pueblo de una textura** que termina en x −32. Más al oeste repite el borde: si alguna mancha de luz toca ese borde, se estira sobre el lomo. Se mira en la vista 3 de noche.
- **Un cerco agarra a Nico arriba del lomo.** `afueras.cerco()` y la persecución lo reubican conservando la Y: cae 5 m sobre lo llano. Hay que probar el sábado arrancando desde el mirador.
- **El viernes**, salir por el portillo con la mochila al hombro cuenta como irse (`dia_viernes.gd`, `|x| > 17,5`). Es coherente; hay que saberlo.
- **El auto gris aparece de golpe** cuando Nico no mira, o igual a los 120 s. Un mirador invita a quedarse mirando la banquina: el que lo haga lo ve materializarse. Hoy pasa lo mismo desde el playón.
- **El arroyo suena.** El murmullo va con fuentes sólo al norte de z 11 y radio corto: en el sendero, el claro y el tajamar no se oye, para no tapar los pasos de la persecución.
- **Lo que este plano no hace:** la estación en sí (canteros, yuyos, algo vivo en el playón) queda para el arte, sin tocar la grilla del perro; la portada no muestra nada de lo nuevo (sus seis planos miran al sur y al este); el croquis de papel (`desvio_mapa.gd`) y los textos que describen el paisaje (`afueras.borde_campo`, «el mundo es plano» en el guion) se actualizan cuando el relieve esté aprobado.

## 9. Decisiones del dueño

Pocas, y todas se contestan mirando las capturas.

1. **Dónde va el relieve.** Enfrente y al oeste, no atrás. *Recomendación: sí.* Es donde ya está la sierra, es lo que se ve desde la caja, y atrás está lo único del mapa que no se puede mover.
2. **El mirador.** Al oeste, bajo y cerca (5,5 m, 65 m del shop): ve la estación, la ruta y la banquina; no ve el pueblo. La alternativa era una loma al norte a 104 m: de frente, pero detrás de la niebla, y para llegar había que pasar a 14 m del auto gris. *Recomendación: el del oeste, y renunciar al pueblo.*
3. **El arroyo termina en el tajamar** y para eso se sacan unos 25 árboles del borde oeste del monte del fondo, lejos del sendero y del paredón. Es lo único que toca el fondo. *Recomendación: sí, con los controles de §7.* Si no convence, el arroyo se pierde en un bañado antes del alambrado sur y el tajamar sigue sin entrada.
4. **La niebla de la tarde.** Con la de hoy los cerros son siluetas claras. La maqueta trae la vista 1 y la 3 repetidas con la niebla de la tarde a poco más de la mitad (a 100 m quedaría el 43 %). *Recomendación: elegir mirando; si se aclara, sólo de tarde y atardecer, y revisando que no se vean los cortes del pasto y de los lotes.* La noche, la niebla del jueves y el apagón no se tocan.
5. **Las luces del auto desde el mirador.** Hoy el auto espera a oscuras. Verlo de noche desde arriba pide un momento nuevo de guion y tocar `acecho.gd`. *Recomendación: fuera de la 4.1; primero ver qué da el mirador de día y con la brasa.*

## 10. Después del «dale»

1. Afinar alturas y cuñas con lo que diga el dueño (la tabla de lomos y los nodos de los paseos).
2. Arte por zonas, de más visto a menos: falda del Puesto y enfrente (la ventana de la caja) → eucaliptos, portillo y lomo → el bajo y el arroyo → morro y Aguada → el arroyo de enfrente.
3. Sonido del arroyo, textos de los límites y del mirador, croquis de papel, una línea en el guion.
4. Medir contra el presupuesto en cada paso y dejar `--relieve` prendido de fábrica recién con todo verde.

## 11. La maqueta: qué se armó y qué mostró

Rama `t3/4.1-relieve`. Láminas en `capturas/4.1/relieve/`: `lamina.jpg` (antes y después de cada vista, de tarde, al atardecer y de noche, con el look Sobrio), `plano.jpg` (el mapa con rótulos y, debajo, el campo del oeste de cerca), `lamina_control.jpg` (lo que no tiene que cambiar) y `lamina_variantes.jpg` (la niebla de la tarde a 0,55 y los cerros de fondo una vez y media más altos).

### Cómo se prende y dónde está

- **Prendido de fábrica en la rama.** `-- --sin-relieve` deja el mundo de la 4.0.3 (para la batería, `TN_SIN_RELIEVE=1`). El plano decía `--relieve`: se invirtió para que toda la batería corra sobre el mundo nuevo.
- `juego/relieve.gd` (la altura, los paños, la colisión, el arroyo, los límites, lo plantado), `juego/pruebas/prueba_relieve.gd`, `juego/medicion/capturas_relieve.gd` y `herramientas/relieve_lamina.py`.
- Ganchos: `turno.gd` (la bandera), `playa.gd` (los hilos del portillo y la altura de los álamos viejos), `afueras.gd` (armar, abrir el portillo, `dentro()`, la altura y el filtro del pasto, el agua que frena y un solo material para lotes y terreno), `caserio.gd` (el monte viejo sube con la falda), `animales.gd` (los conejos), `inquietud.gd` (las paredes nuevas no tapan la mirada) y `medir_rendimiento.gd` (dos vistas nuevas). **`fondo.gd`, `tajamar.gd` y `persecucion*.gd` no se tocan.**
- `prueba_coplanares.gd` mide la separación donde las caras se pisan: un triángulo apenas inclinado del terreno coincidía en la cuenta del plano con una losa que tiene diez centímetros más abajo. Con y sin relieve da los mismos 33 pares conocidos.

### En qué se apartó del plano

1. **El arroyo llega al tajamar sin sacar un árbol** (decisión 3 de §9). Con el corredor de 5 m, el control mostró que desde el paredón, de noche, cambiaban las masas de árboles del otro lado del agua. Ahora el agua pasa entre los troncos y el monte del fondo queda idéntico; sólo deja de crecer el pasto adentro del cauce.
2. **Lo alto bajó.** Eucaliptos de 11 a 13,5 m (no 14 a 17) y álamos del bajo de 8,5 a 11 m (no 10 a 13): asomaban sobre el monte desde el claro y desde la orilla sur del tajamar.
3. **El lomo es más angosto del lado de la ruta** entre x −30 y −50 (medio ancho 9, 8,6 y 10,2): la fuga del auto hasta x −159 vista desde (−16, −1,8) pasaba con 17 cm; ahora, con 69.
4. **El terreno que se pisa tiene grilla de un metro** (9.366 triángulos en total, no 4.100), y las grillas pasan por los bordes de lo llano: no queda escalón ni rendija.
5. **El morro mide 10,3 m** en su punto más alto (8,7 en el nodo de la cresta, que es lo que imprime el croquis).
6. **Las paredes invisibles de los límites van en un cuerpo aparte**, transparente para `inquietud.a_la_vista`: frenan pero no tapan.
7. **El pasto de afueras no crece** en el agua, en las huellas ni donde una mata de un metro cortaría una de las visuales de `Relieve.VISUALES`.
8. **Lo del norte no se dibuja desde el fondo** (cámara al sur de z 24, como el interior de la estación).
9. Los dos lotes sembrados del campo del oeste se recortan en z 11,4 en vez de liberarse: lo que tienen debajo del monte del fondo queda.
10. Sin hacer: las líneas de Nico contra los límites nuevos (son textos), el sonido, los palos colgados donde el alambrado cruza el agua.

### Lo medido

| Qué | Resultado |
|---|---|
| Lo llano | 163.248 puntos de una grilla de un metro sobre los cuatro rectángulos: todos en cero. Las zonas de los dueños (`CAMINABLE`, `PLAYON`, `Fondo.ZONAS`, `Fondo.MONTE`, `Tajamar.SECTOR`, la boca de la ruta) y sus recorridos, enteros adentro. Sin escalón en ningún empalme. |
| La vuelta del lomo, con el motor de Nico | Subida 26,4 s (8,5°), bajada 7,8 s (18,3°), orilla con ida y vuelta a la playita 13,7 s, vuelta 35,6 s. **83,5 s** en total, nunca por debajo de −0,06 m ni despegado del piso más de 1 cm. Del playón al portillo y de vuelta sin trabarse. |
| Los límites | Trece corridas de diez segundos contra cada uno: ninguna sale del campo ni entra al monte del fondo. |
| El auto gris | Con la regla del juego (`inquietud.a_la_vista`): se ve desde la caja (0,8, 3,6), el playón, los surtidores, el borde del playón, la subida y el mirador (a 63 m). Desde el punto exacto de la caja el rayo da en el parante de la puerta, igual que sin relieve. Ninguna de las 333 plantas corta una visual. |
| Despeje del terreno | Caja, playón y surtidores → auto: 0,70 m. Fuga hasta x −114: 0,70; hasta x −159: 0,69. Mirador → auto: 0,72. Entrega → puerta de Irma: 1,00. |
| El agua en el fondo | A 6,1 m de lo que se camina, 32 m del sendero, 27,6 m del paredón y 21 m de la captura. |
| La batería | `--paralelo 6`: 90 de 90 con el relieve (150 s). Con `TN_SIN_RELIEVE=1`, 89 de 90: la que faltaba era `prueba_relieve`, que todavía no sabía correr apagada; arreglada, pasa sola. |

### Lo que mostraron las capturas

- **El lomo se nota y se encuentra solo.** Desde el playón se ve la huella que sube, el portillo y los eucaliptos. El mirador funciona de tarde y de noche: la marquesina, la ruta y la banquina del auto.
- **El arroyo se lee** en el bajo, desde el mirador, en la bajada y desde la ruta (la alcantarilla). Enfrente sólo se lee de cerca.
- **Los cerros de fondo se leen como lomas con monte, no como cerros.** Diez metros a 106 m son 4°, y el monte viejo, que ahora sube con la falda, es la línea del horizonte. De tarde la niebla deja el 20 % a esa distancia.
- **Tapan lo que no debían: la sierra pintada y el cielo de la ventana de la caja.** La sierra del cielo llega a 4,2° al norte y a 7° al oeste; la loma del Puesto con su monte la cubre entera y llena la vidriera hasta el dintel. Desde el playón, hacia el oeste, el lomo con sus árboles deja ver la sierra sólo por el abra. El paisaje pasa de «llanura con la sierra azul al fondo» a «hondonada entre lomas con monte».
- **Enfrente sigue abierto.** Es lo que pide el auto gris: cambia el fondo (la loma con monte), no el primer plano. Las matas bajas de la banquina apenas se notan desde los surtidores.
- **Al atardecer la cara este del lomo queda en sombra azul** (el sol está a 7° al oeste) contra todo lo demás naranja.
- **Desde el fondo**, de día, asoman copas nuevas sobre el monte: los eucaliptos desde el claro y los álamos y el morro por un hueco desde la orilla sur. No tapan nada del fondo. De noche los controles del tajamar y del paredón quedan iguales.
- **El plano «entrega»** gana el lomo en el tercio izquierdo; la puerta de Irma queda limpia. **El plano 1 de la portada** gana la copa de los eucaliptos a la derecha.

### Costo (Alta, Mac M4 Pro, **a batería y en bajo consumo**, sin presentar)

Las llamadas de dibujo valen; los tiempos no sirven para comparar con las tablas de `docs/Rendimiento.md` (a batería salen 1,3 a 1,7 veces más largos), sólo entre las dos corridas del mismo día.

| Vista | Sin relieve | Con relieve | Tope |
|---|---:|---:|---|
| `tarde_shop` | 1.288 | 1.301 | 1.500 |
| `tarde_llegada` | 1.618 | 1.628 | 1.800 |
| `shop` / `bano` | 583 / 530 | 596 / 550 | 700 / 650 |
| `monitor` | 495 | 533 | 800 |
| `playon` / `campo` | 216 / 64 | 226 / 75 | 400 / 300 |
| `claro` | 513 | 525 | 600 |
| `sendero` / `tajamar` | 106 / 73 | 118 / 83 | 300 / 300 |
| `loma_mirador` (nueva) | — | 793 | 900 |
| `arroyo` (nueva) | — | 50 | 400 |

Entre 0 y 20 llamadas más por vista y 38 en `monitor` (las cámaras de seguridad también lo dibujan); el plano estimaba menos de 15. Ningún tope de llamadas se pasa. Empezar tarda unos 0,4 s más (cuatro miradores de precalentado). Las dos corridas salieron con código 1 por tiempo: `tarde_llegada` pasa el p95 de 12 ms con y sin relieve (13,1 y 13,5 ms), y la entrada a `mie_noche/tapar` dio 50,1 ms con relieve contra 49,2 sin él (tope 50). Hay que repetirlo con la Mac enchufada. Los CSV están en `docs/auditorias/4.1/`.

### Decisiones que se suman a las de §9

6. **La sierra pintada.** Elegir entre aceptar que las lomas la tapen, bajar la loma del Puesto (a 6 m deja una franja de cielo y de sierra en la vidriera) o subir la sierra en el cielo para que asome por encima. `lamina_variantes.jpg` muestra además los cerros una vez y media más altos.
7. **Los árboles altos junto a la estación y en el bajo.** Con 11 a 13 m marcan el portillo y hacen frondoso el bajo, y se ven de día desde el claro y el tajamar. Con 6 m no se verían.
8. **El arroyo en el monte del fondo:** entre los troncos (como quedó) o terminar en un bañado antes del alambrado sur.

