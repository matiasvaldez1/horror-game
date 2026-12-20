# Relieve 4.1 · la estación al pie de la sierra

**(spoilers de «Ahora no»)** · El paisaje de la 4.1. Este documento describe la **forma** (el terreno, el telón, las huellas, el cauce y los límites, todo en `juego/relieve.gd`) y, en el §13, cómo quedó **integrado** lo que se construyó encima: la vegetación por especie ([PLANTAS-4.1.md](PLANTAS-4.1.md), `relieve_plantas.gd`), el arroyo (`arroyo.gd`), los paseos (`paseos.gd`) y la vida del playón (`estacion_vida.gd`).

El plano de la maqueta en gris que se le mostró al dueño (commit 21dd6ea) y las dos críticas que recibió están en [RELIEVE-4.1-CRITICAS.md](RELIEVE-4.1-CRITICAS.md) y en el historial de este archivo. Este documento describe lo que quedó después de aplicarlas.

Convención, la misma del código: **X crece al este, Z crece al sur; el norte es −Z**. Alturas en metros sobre el piso de hoy. Todo sale de `juego/relieve.gd`; los números de acá son los de sus tablas.

La lámina final, con la 4.0.3 al lado de la 4.1, es `capturas/4.1/lamina_final.jpg` (§13). Las de cada paquete están en `capturas/4.1/<paquete>/`. Las de la forma, en `capturas/4.1/relieve/`: `lamina_forma.jpg` (la vidriera ampliada; cada vista antes, en la maqueta y con la forma; y la forma con el look Retro), `plano_forma.jpg` (el plano con rótulos) y `lamina_forma_control.jpg` (lo que no tiene que cambiar).

## 0. En diez renglones

1. **La estación, el playón, la ruta, el pueblo y todo el fondo de la persecución siguen exactamente planos.** El campo de enfrente también, menos un lote arado (`CERRADO`, 46 × 27 m al noreste) donde ahora está el cerro.
2. **Enfrente hay tres planos de malla y dos pintados:** la lomada cercana, el portezuelo y la loma del medio (bajas, peladas, con el monte en manchones al pie); el **cerro del Puesto** (14,5 m, a 80 m de los surtidores, adentro del campo y cercado con pirca); y detrás, pintadas, las lomadas del pie y la sierra.
3. **La vidriera de la caja no perdió cielo**: 6.892 píxeles contra 6.820 de la 4.0.3 (de tarde), y se ve más sierra pintada (1.828 contra 1.712). La maqueta lo tapaba entero.
4. **La sierra pintada tiene tres planos y un macizo** al oeste-noroeste, a la derecha de la ruta: unos 10° sobre el horizonte. Es «la montaña que se ve» desde el playón. El sol del atardecer cae en un portezuelo de la sierra, sobre el eje de la ruta.
5. **El lomo ya no es un terraplén:** llegada llana bajo los árboles, hombro, silleta y cabezo, con la cresta que serpentea y una barranca de piedra al sur, sin pirca corrida. La huella rodea el hombro, pasa por la silleta y llega al mirador (5,95 m) desde el noreste.
6. **El arroyo tiene lecho:** en el campo del oeste el terreno sube a una terraza (la **vega**, +1 m) y el cauce queda abajo, con una olla contra la peña, un vado, una playita y un rincón del otro lado. Se baja al agua.
7. **El morro** (11,3 m) tiene la cabeza de piedra en la punta norte y se corta antes del tajamar. **La Aguada** queda pelada y baja (8 m).
8. **El arroyo de enfrente se anuncia** con una galería de álamos y sauces, las cabeceras blancas de la alcantarilla con su baranda y cuatro álamos altos donde cruza la ruta.
9. **Nada de lo no negociable cambió:** el auto gris se ve desde todos los puestos; el paseo arranca en el portillo, a 27,8 m de él (espanta a 25), y de ahí se aleja: la vuelta pasa a 31,3 m; el fondo de la persecución, de noche, con niebla y en el apagón, difiere menos de 0,5 % de píxeles; el destello del apagón recorta la sierra en negro, ahora más alta.
10. **Costo de la forma:** 23 mallas, ninguna luz, ninguna sombra, 23.000 triángulos de terreno. Las bochas van en la malla del terreno. El costo del paisaje entero, con lo plantado, el arroyo, los paseos y la estación, está en el §13.

## 1. Qué pidió el dueño, qué dijeron las críticas y qué se hizo

| Pedido o crítica | Qué se hizo |
|---|---|
| «Enfrente quiere MÁS (monte ralo, el arroyo más visible, una lomada cercana), sin tapar el auto» | El cerro del Puesto entra al campo (a 80 m, no a 106); lomadas con abras detrás del alambrado; el monte de Irma, las talas de la cabecera, la galería del arroyo y los álamos de la alcantarilla. El pasillo del auto (`PASILLO_AUTO`, y la franja x −34 a 16) queda como estaba. |
| «Los cerros, más altos y más cerca, que se sientan sierra» | El cerro pasó de 10 a 14,5 m y de 106 a 84 m. La sierra pintada sube de 7° a 10° en el macizo y gana dos planos. El morro, de 10,3 a 11,3 m, con cabeza. Ver §9: con la niebla del juego un cerro de malla a más de 90 m es una silueta pálida; lo que hace sierra es el telón. |
| La vidriera quedó peor: una cortina pareja tapa el cielo | Nada de malla ni plantado pasa de 2,6° por la vidriera (rumbo −16° a 34° desde la caja): es donde llegaba la línea de monte vieja. La cumbre del cerro queda a la derecha del vidrio (rumbo 41°). Lo vigila `prueba_relieve`. |
| No hay plano medio; el relieve es un marco en U | Las crestas están a distancias distintas (z −86, −93, −113 y el cerro en z −69) y se pintó una fila de lomadas en el telón. |
| Árboles como lunares | `MANCHONES`: grupos con claros, al pie y en las cañadas. Las crestas y las faldas van peladas: `pelado()` le saca al monte viejo los árboles que quedaban arriba. Afloramientos de granito (`PIEDRAS`). |
| El lomo parece un terraplén; la huella, una rampa | §4. |
| El arroyo es un canal sin lecho | §5. |
| Los cerros tapan la silueta del destello y el fondo de «entrega» | La lomada cercana mide 5 m y está pelada; la Aguada, 8 m y retirada; el macizo pintado quedó a la derecha de la ruta y no detrás de la puerta de Irma. Los dos son controles de `capturas_relieve.gd` (`--bloques destello,finales`). |
| Morro al sur de z 20 asoma desde el tajamar | Cortado en z 29 (1,2 m). De noche y en el apagón, 0,00 a 0,04 % de diferencia desde la orilla sur. |
| Eucaliptos de 11 a 13 m se ven desde el claro con niebla | Paraísos de 6 a 7,4 m. `jue_mochila/paredon`, claro → estación: 0,03 %. |
| La vuelta pasa a 23,7 m del auto | Pasa a 31,3 m. La prueba exige más de 27 m a todo el paseo (el portillo está a 27,8). |
| Matas junto al cruce de Irma | `CRUCE_IRMA` y `PASILLO_AUTO` vedados; las matas de la banquina, en cuatro grupos con huecos, del alambrado para adentro. |
| La alcantarilla no tiene cuerpo | Cabeceras y barandas con `af._muro`. La prueba corre contra las dos. |
| Bolsillo sin salida entre los eucaliptos | El alambrado del sur va por z 7 y sólo dos árboles de la llegada tienen cuerpo. La prueba entra y sale en bici. |
| La fuga del auto: cinco rectas no cubren la zona | `techo_fuga()`: una cuña desde el playón hasta x −159. El terreno la deja con 1 m; nada plantado ni pasto por encima. El portillo perdió el travesaño y los postes altos. |
| El gris se lee médano | Dos tonos de pasto, piedra, tierra de huella, canto rodado y lecho; lo plantado, en verde gris. |

## 2. Las piezas

`LLANO` son ahora seis rectángulos: la ruta, la estación con el pueblo, el monte del fondo, y el campo de enfrente partido en tres para dejar afuera `CERRADO`.

| Pieza | Dónde (x; z) | Alto | Cuerpo | Qué es |
|---|---|---|---|---|
| **Lomada cercana** (`loma_cerca`) | −68 a −17; cresta en z −86,5 a −97 | 5,1 m | no | Baja, pelada, con la falda sur corta y la norte tendida. Muere antes del portezuelo. |
| **Portezuelo** | −17 a 8 | 0 a 1 m | no | El abra de enfrente: queda el monte viejo (plano, como hoy) y por arriba se ven las lomadas pintadas, la sierra y el cielo. Es el paño de la puerta. |
| **Loma de atrás** (`loma_atras`) | −34 a 14; z −112 | 4,2 m | no | El segundo plano, más pálido, detrás del portezuelo. |
| **Loma del medio** (`loma_medio`) | 8 a 46; z −93 a −99 | 3,7 m | no | Frente al paño grande de la vidriera. Más baja que la línea de monte que había: ahí el vidrio gana cielo. |
| **Cerro del Puesto** (`cerro_puesto`, `cerro_cola`) | cumbre en (67, −69); cresta de oeste a este de x 48 a 82; la cola se va al norte hasta z −104 | 14,5 m | no (cercado) | El que sobresale. Hombro a 10 m al oeste, cumbre, caída al este; cara sur de piedra (talud 1,05). Adentro de `CERRADO`. |
| **Loma del este** (`loma_este`) | 98 a 180; z −96 a −104 | 5,6 m | no | Cierra el noreste, ondulada. |
| **La Aguada** (`aguada`) | cresta de (−105, −42) a (−88, −124) | 8 m | no | Pelada y tendida. La nariz sur, retirada de la ruta y a 2 m. |
| **La quebrada** (`collado`) | entre la lomada y la Aguada | el cauce sube a 3 m | no | Una V de 30 m; el monte, en los flancos. |
| **El morro** (`morro`) | cabeza en (−115, 6); espolón al norte hasta (−125, −9); cola hasta z 29 | 11,3 m | no | La cabeza de piedra se ve desde la vega (a 34 m) y por encima del lomo. |
| **La peña** (`peña`) | −97 a −93; −12 a 9 | 3,6 m | pared | La orilla oeste del arroyo: bochas de 1,2 a 3 m. |
| **El lomo** (`lomo`) | −79 a −25; −8 a 8 | 5,95 m | **sí** | §4. |
| **La vega** (`VEGA`) | −93 a −79; −9 a 9 | 1 m | **sí** | §5. |

El abra de la ruta quedó en 22 m llanos (z −34 a −12) más dos espolones de 2 m desfasados; lo que cierra el fondo es el telón.

## 3. La vidriera de la caja

Lo que el jugador mira los cinco días. Desde el mostrador (−0,16, 1,6, 3,72) el vidrio va del rumbo −15° al 33° y del horizonte a 6° de altura: una ranura. Composición: surtidores y auto gris cerca; maíz, ranchos y álamos al medio; lomadas peladas con manchones al pie; las lomadas pintadas; la sierra; el cielo.

Medido contando píxeles (`capturas_relieve.gd --bloques cielo` pinta el cielo de magenta y la sierra pintada de verde; la lámina cuenta sólo lo que cambió contra la captura normal):

| Hora | Cielo 4.0.3 | Cielo forma | Sierra 4.0.3 | Sierra forma |
|---|---:|---:|---:|---:|
| tarde | 6.820 | 6.892 | 1.712 | 1.828 |
| atardecer | 6.768 | 6.843 | 1.556 | 1.658 |
| noche | 6.352 | 6.460 | 1.812 | 1.950 |

Por paño (tarde, cielo): izquierdo 1.608 → 1.604; puerta 1.232 → 1.232; grande 1.568 → 1.636; derecho 2.412 → 2.420. El derecho no tenía ni tiene sierra pintada (el telón termina antes): ahí cualquier cosa de más de 5 m se come el cielo. Por eso el cerro quedó a la derecha del vidrio y las talas del rancho se fueron a la cabecera.

**Regla para lo que venga:** por la vidriera (rumbo −16° a 34° desde la caja) nada pasa de 2,6° el terreno y de 2,9° la punta de una planta. A 50 m son 4 m; a 90 m, 6 m.

## 4. El lomo y el paseo

El campo del oeste (`CAMPO`: x −93,5 a −18,1; z −16,6 a 11) es lo único nuevo que se pisa.

- **La llegada** (−24,5, 1,4): diez metros llanos pasando el portillo, bajo cinco paraísos (dos con cuerpo junto a la huella; tres del otro lado del alambrado). Ahí se deja la bici.
- **El hombro** (−36, 5): 4 m. La huella lo rodea por el norte; con sus dos talas tapa el final de la subida desde el portillo.
- **La silleta** (−48,5, −0,6), 2,95 m: el paso bajo. Desde ahí se ve por primera vez el norte entero.
- **El cabezo y el mirador** (−64,5, 3,8), 5,95 m: una repisa de cuatro metros con pirca en media luna. Se llega desde el noreste; lo último que se abre es el oeste (la vega, la peña, el morro, el macizo). El **hito** (−67,4, 5,2): la bocha grande y un árbol solo, que se ven desde los surtidores.
- **La barranca del sur**: piedra, 45° a 60° (talud 1,15). Sin parapeto: piedras sueltas y la pared invisible sobre el filo.
- La cara norte queda por debajo de la cuña de la fuga: tres manchones de espinillos bajos y matas.

| Huella (`relieve.gd`) | Largo | Caminando | Pendiente pisada | Qué es |
|---|---:|---:|---:|---|
| `SUBIDA` | 50 m | 27 s | 13,7° | Portillo → llegada → hombro → silleta → mirador. |
| `BAJADA` | 21 m | 9 s | 17,8° | Da la vuelta a la nariz, de cara al abra, y cae en la vega. |
| `ORILLA` | 17 m | — | 3° | La vega, de sur a norte, por el borde de la terraza. |
| `A_LA_PLAYITA` | 5,5 m | 2,5 s | 21° | Baja la barranca a la playita. |
| `AL_RINCON` | 8,4 m | 5 s | 11° | Por el vado a la otra orilla (en el agua se camina despacio). |
| `VUELTA` | 59 m | 29 s | 15° | Por el pie de la cara norte, serpenteando; no talla. |
| `ENFRENTE` | 99 m | 49 s | llano | Tranquera → lo de Irma → la orilla → el vado de enfrente → la quebrada. |

El paseo entero con sus ramales: 192 m, 97 s. En bici (subida, bajada, vega y vuelta): 25 s, sin bajarse. Distancia al auto gris: 27,8 m en el portillo (como en el borde del playón) y más de 31 m en todo lo demás.

**La huella manda:** a menos de 1,3 m de `SUBIDA` y `BAJADA` (0,9 de las de la vega) el terreno vale el perfil de sus nodos y se funde con la ladera hasta los 4,2 m (`TALLADAS`). Mover un nodo mueve el terreno.

## 5. El arroyo

`CAUCE` es el eje, de la quebrada al tajamar; el agua va por el eje suavizado (`a_cauce`). Acá está la traza y las cotas; el agua, el lecho con su canto rodado, las piedras de los vados, la barranca, la alcantarilla y lo que suena son de `juego/arroyo.gd` (§13).

| Tramo | z | Agua (medio ancho) | Qué hay |
|---|---|---|---|
| Quebrada | −126 a −77 | 0,6 m | Sube 3 m en una muesca. Detrás del alambrado. |
| Enfrente | −77 a −29,4 | 1,0 m | Dos meandros sobre el campo llano (no se cava: es `LLANO`). Una ribera sin arar de 8 m con canto rodado; galería de álamos (z −74 a −59) y sauces; `vado_enfrente` (−76, −65) y `playa_enfrente` (−68,2, −56). |
| Alcantarilla | −29,4 a −17 | — | Cabeceras blancas de 1,1 m, alas, baranda de caños. Con cuerpo. Cuatro álamos de 8,5 a 10,5 m del lado de enfrente y tres sobre la peña. |
| **El bajo** | −17 a 11,4 | 0,8 m; 2,3 en la olla; 1,5 en el vado | El lecho, al fondo (cota 0); el agua, a +0,05; el canto rodado a la vista, a +0,2 (`LECHO_SECO`); la barranca sube a la vega (+1 m) en 1,7 m (`RAMPA`), y en las playas (`PLAYAS`) en 5 m. |
| Monte | 11,4 a 48 | 1,0 m | Entre los troncos, sin sacar un árbol, hasta la punta oeste del tajamar. Igual que en la maqueta. |

Los sitios del bajo (`SITIOS`): **vega** (−81,5, −0,5) a 1 m, el lugar para estar, con su sauce grande; **playita** (−85,2, −4,4), de rodados, frente a la olla y a la peña; **olla** (−90,2, −4,2), lo hondo contra la piedra; **vado** (−87,6, 0,6); **rincón** (−89,4, 2,8), entre el agua y la peña, con dos sauces.

No se cava por debajo de cero (la losa del pastizal es una sola y Nico vuelve al inicio a −1,5 m): el lecho se logra subiendo lo de alrededor. Entre z −17 y −12, y al sur de 11,4, el arroyo corre al ras, como antes.

## 6. El telón

`desvio_luz.gd`, el sombreador del cielo. Tres planos, de adelante hacia atrás:

- **Las lomadas del pie** (0,6° a 1,8°), del sudoeste al noreste: el plano intermedio entre la malla y la sierra. Es lo que ahora se ve en el paño derecho de la vidriera.
- **La sierra** (como en la 4.0.3 al norte: 1,4° a 4°), con vetas que bajan de la cresta y la bruma del llano aclarándole el pie.
- **La cresta lejana**, más pálida.
- **El macizo:** una campana centrada en el rumbo −75° (15° al norte del oeste) que lleva la sierra a unos 10° (entre 7° y 12°, según la cresta). Está a la derecha de la ruta y a la izquierda de la puerta de Irma: no cae detrás de las cabezas del plano «entrega». En el rumbo −83°, donde cae el sol del atardecer, la sierra baja en un portezuelo: el disco se ve entero.

El lado sudoeste del telón no se extendió (desde el fondo se vería). El plano lejano de la cámara (135 m en el playón, 190 afuera) no se tocó: con la niebla del juego queda el 28 % a 85 m y el 13 % a 135; más lejos no rinde.

## 7. Lo plantado

`relieve.gd` dice **dónde** va cada cosa y con qué silueta (`alamo`, `sauce`, `paraiso`, `chato`, `mata`); **qué especie es y cómo se dibuja** lo dice `relieve_plantas.gd` ([PLANTAS-4.1.md](PLANTAS-4.1.md)): nueve árboles armados uno por uno, pajonal, pasto alto, cardos, juncos y cortaderas en cartas con viento. Los volúmenes grises de la maqueta ya no existen.

**Dónde sí:** `MANCHONES`, una fila por grupo con su silueta, zona, lugar (elipse, puntos, o a lo largo del cauce), cantidad y alto; `relieve_plantas.MAS` suma los que el filtro de la forma dejaba afuera (el tala del hito, media galería, el potrero de Irma). Hoy: 119 chatos, 13 álamos, 10 sauces, 5 paraísos y 97 matas.

- Al pie de las lomadas (z −77 a −83), manchones de 2,6 a 4,2 m con claros entre uno y otro; en las cañadas del cerro y en los flancos de la quebrada.
- En el campo, fuera del pasillo del auto: el monte de Irma (detrás de la casa, x −61 a −51), las talas de la cabecera (z −48, al pie del cerro), las matas de la banquina.
- La galería del arroyo y los álamos de la alcantarilla.
- En el campo del oeste: la llegada, el hito, las talas del hombro, tres manchones bajos en la cara norte, el sauce de la vega, los del rincón y de la barranca, álamos sólo en las dos puntas de la peña.

**Dónde no** (`vedado(p, alto, radio)` devuelve el motivo; `techo(x, z)` la altura absoluta que no se pasa):

- el pasillo del auto gris (`PASILLO_AUTO`) y, por criterio, toda la franja x −34 a 16 hasta z −76: baja y clara detrás del coche;
- el cruce de doña Irma y la boca de la tranquera (`CRUCE_IRMA`);
- las quince `VISUALES` (con 40 cm de luz) y la cuña de la fuga (`techo_fuga`);
- las huellas (1,1 m más la copa) y el agua;
- por la vidriera de la caja, nada de más de 2,9° (§3);
- al sur de la ruta, nada de más de 13,8 m de punta, y nada adentro del monte del fondo (z > 11,2);
- arriba de las crestas: `pelado(x, z)` es verdadero donde el terreno pasa de 0,7 m y no hay manchón. `caserio.gd` lo usa para no plantar ahí el monte viejo (tira los mismos dados: el resto del monte queda igual);
- adentro de lo que pusieron los otros: una mata no brota sobre un asiento, un hallazgo o la pirca vieja de los paseos, ni sobre una piedra del arroyo (`relieve_plantas._claros`; hoy son 71 matas menos).

## 8. Los límites

| Rumbo | Qué lo cierra, a la vista | Cuerpo |
|---|---|---|
| Lomo, sur | El filo de la barranca con sus piedras; pirca en media luna en el mirador; alambrado en la llegada (z 7) y en la vega (z 10,8) | `paredes` (`CIERRE_SUR`) |
| Vega, oeste | El arroyo y la peña | `paredes` (`CIERRE_OESTE`) |
| Lomo, norte y este | Los alambrados de la banquina y del playón (ya estaban); el portillo es el único paso | los de afueras y playa |
| Cerro del Puesto | Pirca en tres lados de `CERRADO` (el cuarto es el alambrado del perímetro) | `af._muro` |
| Alcantarilla | Cabeceras y barandas | `af._muro` |
| Todo lo demás | Como en la 4.0.3 | — |

`paredes` es un cuerpo aparte, transparente para `inquietud.a_la_vista`: frena y no tapa. `afueras.dentro()` cuenta el campo del oeste como lugar y `CERRADO` no (lo que cae del otro lado de la pirca vuelve).

## 9. Para los que construyen encima

Esto se escribió antes de que existieran los paquetes y sigue valiendo como contrato; lo que cada uno terminó haciendo está en el §13.

**La altura.** `Relieve.altura(x, z)` es la única fuente (estática; cero exacto en `LLANO` y con el relieve apagado). `Relieve.pie(x, z)` es dónde apoyar algo (la malla va 5 cm más abajo: `HUNDIDO`); `Relieve.normal(x, z)`, hacia dónde inclinarlo; `Relieve.pendiente(x, z)`, los grados. En lo que se pisa, `j.afueras.relieve.suelo(x, z)` da la altura de la malla, que es lo que toca Nico (difiere menos de 15 cm sobre las huellas). `Relieve.huella(nodos)` devuelve una huella con su altura real.

**Paseos.** Las huellas y los sitios de §4 y §5. El mirador, la llegada, la silleta, el hito, la vega, la playita, el vado y el rincón están en `SITIOS` como (x, z, alto) y la prueba vigila que el alto sea el del terreno. Para un banco, un cartel o una tranquera: `pie()` y, si tiene que frenar, una forma en `relieve._cuerpo` (campo del oeste) o `af._solido` (enfrente). Un objeto que se agarra apoyado en el lomo queda en el sector `bajo`, que sale de la física con Nico a más de 55 m (ver pendientes). El portillo no tiene travesaño ni postes altos: si se viste, que nada pase de 1,6 m en la mirada desde el rincón del playón hacia la ruta. Falta el texto de Nico contra los límites nuevos (leer `docs/auditorias/4.0/JUEGO-LIMPIO.md`).

**Arroyo.** El eje es `Relieve._eje` (suavizado de `CAUCE`); `a_cauce(x, z)` la distancia; `medio_cauce(z)`, `medio_lecho(z)` y `nivel_agua(z)` el agua, el lecho y la cota. Lo que frena al vadear es `Arroyo.frenar` (sobre las piedras de un vado no frena); `Relieve.en_agua(p)` y `Relieve.frenar` quedan para la prueba: si cambia el ancho del agua, cambiarlo en `medio_cauce` y no en la malla. El agua son cuatro cintas (`agua_quebrada`, `agua_enfrente`, `agua_bajo`, `agua_monte`) con el sombreador de `arroyo.gd`, más `ribera_enfrente` y `arroyo_lecho`. El sonido, con fuentes sólo al norte de z 11 y radio corto: en el sendero, el claro y el tajamar no se tiene que oír. La cinta del monte no se toca sin repetir los controles del fondo.

**Vegetación.** `MANCHONES` es la distribución (se le suman filas, acá o en `relieve_plantas.MAS`) y todo lo nuevo pasa por `vedado()`. `_planta()` sigue tirando los tres dados del volumen de la maqueta para que lo que viene después caiga donde caía. `densidad(f)` ralea las cartas con el pasto del perfil (Baja 0,35). Lo del norte cuelga de `_norte`, que no se dibuja con la cámara al sur de z 24. Un material con sombreador propio se anota con `g.precalentar` **y** se suma a `relieve.muestras()` (§13). El monte viejo (`caserio.gd`) y los álamos de `playa.gd` siguen siendo de sus dueños.

**Lo que no se toca sin repetir los controles:** `LLANO`, `CERRADO`, la cuña de la fuga, la altura de la lomada cercana y de la Aguada (destello y «entrega»), el macizo del telón, la cola del morro y la altura de lo plantado al sur de la ruta (el fondo).

## 10. Cómo está armado

- `juego/relieve.gd`: las tablas, la altura, los paños, la colisión, los límites y dónde va lo plantado. Crea `arroyo.gd` (antes de armar los paños, que le piden el tono del lecho) y `relieve_plantas.gd` (con `load`, sin `preload`, para no cerrar un ciclo). `-- --sin-relieve` (o `TN_SIN_RELIEVE=1` para la batería) deja el mundo entero de la 4.0.3: §13.
- **La receta de `altura`:** cero en `LLANO` → el máximo de los lomos (cada cresta es una polilínea de (x, z, alto, medio ancho); `LADOS` hace una falda más ancha que la otra y `RUGOSO` ondula la cresta) y de la vega → recorte contra lo llano con el talud (0,75; 1,15 en la barranca del lomo; 1,05 en el cerro) → la huella manda → el arroyo talla.
- **Los paños** (`PANOS`): tres del norte y uno del morro, sin cuerpo y sin los triángulos de lo llano; tres del campo del oeste (`relieve_vega`, `relieve_lomo`, `relieve_bajo_e`), con grilla de medio metro, que son también la colisión. Las bochas de `PIEDRAS` van en la misma malla (y en la colisión donde se pisa).
- **Ganchos en código ajeno:** `turno.gd` (la bandera; `relieve.densidad()` junto a la del pasto), `afueras.gd` (armar, portillo, `dentro()` con `cerrado()`, altura y filtro del pasto, el agua que frena), `caserio.gd` (el monte viejo sube con la falda y no se planta donde `pelado()`), `playa.gd` (hilos del portillo y altura de los álamos viejos), `animales.gd` (conejos), `inquietud.gd` (las paredes no tapan), `desvio_luz.gd` (el telón), `medir_rendimiento.gd` (dos vistas). `fondo.gd`, `tajamar.gd` y `persecucion*.gd` no se tocan. `edificio.gd`, `interior.gd` y `playa.gd` no cambiaron en esta etapa.
- El lote `arado_42_-73` queda como nodo vacío (ahí está el cerro); los dos lotes del campo del oeste, recortados en z 11,4.

Capturas y láminas:

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 \
  --script res://medicion/capturas_relieve.gd -- --sin-presentar --salida ../capturas/4.1/relieve/forma \
  --aspecto Sobrio --bloques vistas,controles,cielo,planta,destello,finales
python3 herramientas/relieve_lamina.py
```

Cuando se sacaron esas capturas, `forma/sin` necesitaba además el `desvio_luz.gd` de antes del telón (el del commit 5f2fefb). Ya no: `--sin-relieve` pinta la sierra de la 4.0.3 (§13). `forma/retro`, las mismas vistas con `--aspecto Retro`.

## 11. Lo medido

| Qué | Resultado |
|---|---|
| Lo llano | 162.134 puntos de una grilla de un metro, todos en cero; las zonas de los dueños y sus recorridos, adentro; el campo de enfrente llano fuera de `CERRADO`; sin escalón en ningún empalme. |
| El paseo, con el motor de Nico | §4. Nunca por debajo de −0,06 m ni despegado más de 4 cm. En bici da la vuelta sin trabarse y entra y sale de entre los árboles de la llegada. |
| Los límites | Quince corridas de diez segundos contra los del campo del oeste, tres contra la pirca del cerro y dos contra la alcantarilla: ninguna pasa. |
| El auto gris | Con la regla del juego: se ve desde la caja, la ventanilla, el playón, los surtidores, el borde del playón, el portillo, la subida, la silleta, el mirador y la vuelta. Desde el punto exacto de la caja el rayo da en el parante, igual que sin relieve. |
| Despeje del terreno | Caja, playón y surtidores → auto: 0,70 m. Fuga hasta x −114 y hasta x −159: 0,70. Toda la cuña de la fuga: 1,02. Mirador → auto: 0,72. «Entrega» → puerta de Irma: 1,00. |
| El agua en el fondo | A 6,1 m de lo que se camina, 32,5 m del sendero, 27,6 m del paredón y 21 m de la captura. |
| El fondo, de día | Tajamar 0,07 %, orilla sur → morro 0,13 %, sendero → oeste 0,49 % (el lomo entre los troncos), claro → estación 0,14 %. |
| El fondo, de noche | Niebla del jueves: claro → estación 0,02 %, claro → oeste 0,02 %; desde la entrada del sendero hacia el oeste, 0,33 % (entre los troncos asoma, pálido, el hombro del lomo, que está a 40 m). Apagón: 0,00 a 0,21 % (la niebla se mueve entre corridas; a la vista son iguales). |
| El destello del apagón | La sierra queda recortada en negro en los cuatro puestos, más alta en el oeste. Al noreste, donde el telón no tiene sierra, el cerro del Puesto se ve como un bulto pálido detrás de los carteles (ver §12). |
| Los planos finales | «Entrega»: las dos siluetas recortan contra la sierra y el cielo, como en la 4.0.3 (3 % de píxeles: el telón). «Auto gris»: 1,4 %. |
| La portada | De noche, menos de 0,1 %. De tarde el plano 1 gana la copa de los paraísos (0,92 %). |
| La batería | `--paralelo 6`: 90 de 90 con el relieve y 90 de 90 con `TN_SIN_RELIEVE=1`. |

### Costo (Alta, Mac M4 Pro enchufada, sin presentar)

`docs/auditorias/4.1/relieve_forma_alta.csv`. Las columnas «sin» y «maqueta» son las de la maqueta (a batería: de ésas sólo valen las llamadas).

| Vista | Llamadas sin relieve | Maqueta | Forma | Tope | p95 forma (tope) |
|---|---:|---:|---:|---:|---|
| `tarde_shop` | 1.288 | 1.301 | 1.302 | 1.500 | 9,8 ms (12) |
| `tarde_llegada` | 1.618 | 1.628 | 1.632 | 1.800 | 11,3 ms (12) |
| `shop` / `bano` | 583 / 530 | 596 / 550 | 596 / 549 | 700 / 650 | 5,9 / 5,9 ms |
| `monitor` | 495 | 533 | 526 | 800 | 7,1 ms |
| `playon` / `campo` | 216 / 64 | 226 / 75 | 225 / 81 | 400 / 300 | 4,8 / 4,1 ms |
| `claro` | 513 | 525 | 526 | 600 | 5,9 ms |
| `sendero` / `tajamar` | 106 / 73 | 118 / 83 | 119 / 85 | 300 / 300 | 4,0 / 4,1 ms |
| `loma_mirador` | — | 793 | 787 | 900 | 9,0 ms (12) |
| `arroyo` (ahora desde la vega) | — | 50 | 32 | 400 | 4,7 ms (10) |

Ninguna vista pasa sus topes. La forma cuesta lo mismo que la maqueta: entre 0 y 17 llamadas más que la 4.0.3 por vista, 31 en `monitor`. Peor cuadro al entrar a una etapa: 40,8 ms (tope 50). Empezar: 6,4 s.

## 12. Lo que queda y lo que puede salir mal

- **Los cerros de malla son siluetas pálidas a más de 90 m.** Es la niebla del juego, no la forma. El cerro del Puesto a 84 m se lee de tarde y al atardecer; de noche es un triángulo más claro que el cielo, como todo el horizonte. Si se quiere un cerro que pese de noche hay que tocar la niebla o el material, y eso es otra decisión.
- **Desde la caja el cerro no se ve por el vidrio** (queda a la derecha). Es el precio de no perder cielo. Se ve desde la puerta, la ventanilla y todo el playón.
- **Mirando al auto gris desde los surtidores, enfrente cambió poco:** el pasillo del coche se dejó como estaba. Lo nuevo está a los costados (el cerro a la derecha, el macizo y lo de Irma a la izquierda).
- **El cerro puede cortarse en el plano lejano** desde el rincón sudoeste del playón (136 m): ahí lo tapan el shop y la gomería.
- **Un objeto dejado en el lomo** queda en un sector que sale de la física con Nico lejos. No se probó qué pasa si despierta sin piso.
- **El viernes**, salir por el portillo con la mochila cuenta como irse (`dia_viernes.gd`, |x| > 17,5). No se probó.
- **El cerco** de la historia que agarra a Nico en el mirador lo deja en el playón (probado); con la persecución en curso, no.
- **Lo que era de los paquetes que seguían** (especies, el sonido del arroyo, los palos donde el alambrado cruza el agua, los textos de Nico contra los límites, `afueras.borde_campo`) está hecho: §13. Sigue sin hacer el croquis de papel (`desvio_mapa.gd`).
- **Rendimiento:** la pasada de etapas de `medir_rendimiento.gd --presupuesto` no vale con `--sin-presentar` (cuenta los cuadros presentados y da «la ventana no dibujó»; por eso la corrida sale con código 1). Falta repetirla con la ventana a la vista. No se midió en Windows ni en un equipo modesto.

## 13. La integración: el paisaje entero

Sobre la forma se construyeron cuatro paquetes, cada uno en su rama, y se unieron acá (`t3/4.1-relieve`). Ninguno cambió una altura.

| Paquete | Archivo | Qué pone | Su documento o su prueba |
|---|---|---|---|
| Lo plantado | `relieve_plantas.gd` | Nueve árboles por especie, pajonal, pasto alto, cardos, juncos y cortaderas, con viento. Reverdece el pasto, el monte y los álamos viejos de enfrente. | [PLANTAS-4.1.md](PLANTAS-4.1.md), `prueba_relieve_plantas` |
| El arroyo | `arroyo.gd` | El agua con su sombreador, el lecho con canto rodado, las piedras de los vados, la barranca, la ribera de enfrente, la alcantarilla con sus caños, el sonido por distancia, el coro de la noche y la crecida con la lluvia. | `prueba_arroyo`, `medicion/medir_arroyo.gd` |
| Los paseos | `paseos.gd` | El portillo que se abre, los carteles, el piso de las huellas, el banco del mirador y la piedra de la playita, la pirca vieja, la tranquera de alambre y seis hallazgos que Nico anota en «Cosas mías». | `prueba_paseos` |
| La vida del playón | `estacion_vida.gd` | El patio del este con el paraíso, el rincón de la parra, la santa rita, malvones, cubiertas encaladas, torcazas. Cuatro cosas usables sin historia. | `prueba_estacion_vida` |

### Lo que hubo que ajustar para que convivan

- **`--sin-relieve` es el mundo entero de la 4.0.3.** Antes apagaba el relieve y lo que cuelga de él, pero dejaba la vida del playón y el telón nuevo de la sierra. Ahora `estacion_vida.gd` tampoco se arma (su `--sin-vida` sigue sirviendo para apagarla sola) y el cielo tiene un uniforme, `paisaje`, que con cero pinta la sierra de antes. Comparado con las capturas de la 4.0.3 que guardó la forma: de tarde difieren entre 0,00 y 0,19 % de píxeles; al atardecer y de noche, entre 1 y 3 %, todo en la franja del horizonte (un camión que pasa, el banco de niebla que se mueve). `prueba_relieve` vigila el interruptor.
- **Lo plantado deja libre lo de los otros.** Las cartas se sembraban sin saber dónde iban el banco, el mojón, el bebedero, el arado, la pirca vieja ni las piedras del arroyo. `relieve_plantas._claros` las saca de ahí (71 matas) tirando los mismos dados, así que el resto queda donde estaba. `prueba_relieve_plantas` lo vigila.
- **La ladera en sombra al atardecer.** El sol del atardecer queda a seis grados; con la luz ambiente del juego, lo que no lo recibe sale casi negro (22 de 255). En un mundo llano eso eran sombras finas; con relieve eran laderas enteras y la sombra larga de cada sauce, negras, justo sobre la huella del mirador y la vega. El material del terreno (el del pueblo, compartido) tiene ahora un uniforme `relleno` que sólo toman los vértices de alfa cero: el terreno del relieve, el lecho del arroyo y la cinta de las huellas. `relieve._rellenar()` lo prende con el sol por debajo de 25° y lo apaga de tarde y de noche: ahí no cambia nada. Los lotes de siempre llevan alfa uno y no lo reciben.
- **Ningún faro hace compilar lo plantado ni el agua.** Lo plantado y el agua tienen sombreador propio, y Compatibility compila una variante por cada combinación de luces que los toca. Con todo unido, la primera noche que un auto pasaba con los faros prendidos o Nico alumbraba el arroyo con la linterna, el cuadro se iba a 70 ms (`jue_noticia/tele`) y 42 ms (`vie_fotos/volante`), según por dónde viniera el tránsito. La estación ya tenía la solución para lo suyo: muestras diminutas de cada material, pegadas a la cámara detrás de cada carga, una por combinación de luces. `relieve.muestras()` le pasa lo plantado (en malla y en MultiMesh) y el agua. Medido prendiendo una luz nueva sobre la vega: 279, 105 y 70 ms antes; 60, 46 y 15 después, que es lo que cuesta con lo plantado y el agua ocultos (lo que queda es de materiales que ya estaban). Empezar tarda entre 0,3 y 0,8 s más.
- **`relieve.gd` sin restos de la maqueta:** fuera las constantes del agua y del hormigón que pasaron a `arroyo.gd` y la tabla de transformaciones de los volúmenes. `_planta()` sigue tirando sus tres dados.

### Lo que se miró junto

- La batería: `--paralelo 6` da 94 de 94 con el paisaje, 94 de 94 con `TN_SIN_RELIEVE=1` (el mundo de la 4.0.3), 94 de 94 con `TN_SIN_VIDA=1` y 94 de 94 con `TN_FUNDIR_ESTRICTO=1`, sin inestables y sin errores de Godot en los registros.
- El auto gris, con la regla del juego: desde la caja, la ventanilla, el playón, el portillo, la subida, la silleta, el mirador, la vuelta, el banco del mirador y trece puestos de la estación (`prueba_relieve`, `prueba_paseos`, `prueba_estacion_vida`). Desde el sillón de la parra se ve la banquina a 30 m; el portillo queda a 27,8 m; espanta a 25.
- El fondo de la persecución: cada paquete repitió los controles contra la forma (0,00 a 0,25 % de día y en el apagón). De noche el tajamar dio entre 0,2 y 2,3 % según la corrida; dos corridas iguales difieren hasta 3,9 % por la niebla, así que eso no quedó separado del ruido.
- Las láminas: `capturas/4.1/lamina_final.jpg` (Retro, el look de fábrica: la 4.0.3 y la 4.1 de tarde, y la 4.1 al atardecer y de noche), `lamina_final_sobrio.jpg` (lo mismo con Sobrio) y `lamina_final_horas.jpg` (el atardecer y la noche, antes y después). Nueve vistas: la caja, el playón hacia enfrente, el playón al oeste, llegando por la ruta de cada lado, el mirador, el arroyo, la estación desde la banquina y el patio.

```
for look in Retro Sobrio; do for modo in "" "--sin-relieve"; do
  "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 \
    --script res://medicion/capturas_relieve.gd -- --sin-presentar --bloques final --horas tarde,atardecer,noche \
    --aspecto $look --salida ../capturas/4.1/final/$(echo $look | tr A-Z a-z) $modo
done; done
python3 herramientas/paisaje_lamina.py
```

### Costo del paisaje entero

Mac M4 Pro, enchufada, sin otro Godot corriendo, `medir_rendimiento.gd --presupuesto --sin-presentar`. CSV en `docs/auditorias/4.1/final_alta.csv`, `final_baja.csv` y `final_sin_relieve_baja.csv` (la 4.0.3 en Baja, con `--sin-relieve`).

| Vista | Llamadas 4.0.3 (Alta) | 4.1 Alta | p95 · peor (ms) | Tope | 4.0.3 Baja | 4.1 Baja | p95 · peor (ms) |
|---|---:|---:|---|---|---:|---:|---|
| `portada` | 777 | 791 | 5,8 · 6,8 | 12 · 900 · 40 | 605 | 616 | 3,7 · 4,5 |
| `shop` | 582 | 603 | 5,2 · 6,0 | 10 · 700 · 40 | 561 | 579 | 3,6 · 4,6 |
| `bano` | 529 | 571 | 5,3 · 6,0 | 10 · 650 · 40 | 525 | 549 | 3,7 · 4,4 |
| `playon` | 149 | 163 | 4,2 · 4,8 | 10 · 400 · 40 | 137 | 146 | 2,2 · 2,8 |
| `campo` | 63 | 80 | 4,1 · 5,6 | 10 · 300 · 40 | 55 | 64 | 1,8 · 2,9 |
| `monitor` | 493 | 524 | 5,4 · 20,2 | 10 · 800 · 40 | 471 | 482 | 3,3 · 18,2 |
| `tarde_shop` | 1.278 | 1.302 | 8,7 · 9,5 | 12 · 1.500 · 40 | 586 | 604 | 4,0 · 4,7 |
| `tarde_llegada` | 1.612 | 1.648 | 9,9 · 10,4 | 12 · 1.800 · 40 | 765 | 791 | 4,8 · 5,8 |
| `loma_mirador` | — | 798 | 7,8 · 19,3 | 12 · 900 · 40 | — | 549 | 3,8 · 4,8 |
| `arroyo` | — | 33 | 5,0 · 5,8 | 10 · 400 · 40 | — | 28 | 1,6 · 3,0 |
| `claro` | 511 | 527 | 5,4 · 6,1 | 10 · 600 · 40 | 392 | 406 | 3,1 · 3,7 |
| `tajamar` | 72 | 85 | 3,6 · 4,3 | 10 · 300 · 40 | 57 | 67 | 1,9 · 2,4 |

- La columna «4.0.3 (Alta)» es la de la maqueta (`relieve_sin_alta_bateria.csv`, a batería: valen las llamadas).
- **Alta:** ninguna vista pasa sus topes. Peor entrada a una etapa, 37,7 ms (`mie_perro/tranquera`; tope 50). Empezar, 6,9 s la primera vez. La carga del sábado, con sus ánimos de luz, 425 ms congelada detrás de la placa.
- **Baja:** peor entrada a una etapa, 32,6 ms. Dos de tres corridas completas dieron **un cuadro de 49 ms al empezar a medir `apagon_shop`** (tope 40); no apareció en la tercera, ni en dos corridas con `--sin-etapas`, ni en una con `--sin-relieve`, ni en una con `--sin-vida`. No quedó atribuido. Lo que se sospecha, sin probarlo: la linterna de Julián, que en la medición barre con el reloj, toca según dónde caiga una malla de la vereda bajo una combinación de luces que en esa parte de la medición nadie precalentó (ahí se entra al sábado con el salto del panel, que no pasa por la carga del día, y las muestras sólo se dibujan detrás de una carga). En una partida al sábado se entra siempre por la carga. `final_baja.csv` es la primera corrida, con el pico.
- La corrida sale con código 1 en los dos perfiles porque la pasada de etapas se declara inválida sin presentar la ventana («la ventana no dibujó», 81 etapas): los tiempos de las etapas son los que midió, pero la herramienta no los da por buenos. Falta repetirla con la ventana a la vista.

### Lo que queda del paisaje entero

- **Nadie lo caminó.** Todo se miró en cuadros quietos y con jugadores automáticos. El viento en el pasto, el corte de las cartas a 62 m, la corriente y la espuma, la hoja del portillo, sentarse en el banco en pendiente, el vuelo de las torcazas: los tiene que ver una persona. Los seis sonidos del arroyo se sintetizaron sin escucharlos.
- **Desde la caja, enfrente cambió poco.** La vidriera es una ranura de seis grados y el pasillo del auto gris se dejó como estaba: lo nuevo que entra por el vidrio son los álamos verdes, las lomadas y la sierra más alta. El cambio grande está en el playón, al oeste y llegando por la ruta.
- **La noche del campo es la noche del juego:** en el mirador y en el arroyo casi no se ve. No se le puso luz para no romper el apagón.
- **El relleno del atardecer** es parejo: aclara la ladera en sombra y también, un poco, la que está al sol. Es un número (`relieve.RELLENO`); si el dueño prefiere las sombras más duras, baja.
- **La portada cambia de fondo** (el plano 6 gana el paraíso del patio) y la hoja «Cosas mías» suma seis renglones de hallazgos: son decisiones del dueño que cada paquete dejó anotadas.
- Sin hacer: el croquis de papel de la libreta (`desvio_mapa.gd`), una fila del panel F1 para saltar al mirador, el cartel con el nombre del arroyo, impostores a lo lejos (lo sólido de las copas hace de silueta), y medir en Windows o en un equipo modesto.
