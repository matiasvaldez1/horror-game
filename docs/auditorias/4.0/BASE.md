# Línea de base de la 4.0 y costo de las linternas

Qué cuesta hoy el juego, qué cuesta una linterna con sombra que se mueve y qué combinaciones de luz compilan la primera vez. Se midió el código de `main` (0916e09; la rama de integración no había tocado `juego/` todavía) el 18 de diciembre de 2026, antes de construir nada de la campaña nueva. Los guiones son `juego/medicion/medir_rendimiento.gd`, `medir_tirones.gd` y `medir_focos.gd` (descartable, de este paquete).

## Lo que hay que saber

1. **La línea de base enchufada pasa el presupuesto**: cero excedidos en Alta y en Baja. Los dos topes que el cierre de la 3.0 dejó en duda (`regreso` y el salto a las 03:12) dan 42 y 50 ms enchufada, contra 50 y 60. A batería y en bajo consumo se pasan los mismos de siempre.
2. **Linterna de Julián con sombra adentro del salón: no.** Barriendo el salón a oscuras suma 51 llamadas de media y llega a **896** contra 800 (pico de 942 en la vista).
3. **El tope de 800 para `apagon_shop` no se cumple ni sin linterna**: el salón de las 03:12 a oscuras dibuja 845. Apagar luces no resta llamadas en este motor.
4. **«Alumbrado y foco» ya está compilado** (20 a 24 ms la primera vez). **Todo lo demás compila**: el apagón solo, el apagón con un foco, cualquier cosa con el foco con sombra y la emergencia del corte. Hacen falta **dos ánimos nuevos** si la linterna de Julián no proyecta en ningún lado y **cuatro** si proyecta afuera.
5. **Dos luces con sombra sobre el mismo objeto es lo único que duplica dibujo.** Una sola es gratis en pasadas; una luz sin sombra no cuesta ninguna.

## Condiciones

Mac M4 Pro, Godot 4.6.3, Compatibility (OpenGL 4.1 sobre Metal), ventana de 1152 × 648 a la vista, sin vsync, audio simulado, `caffeinate -d`.

| | Corriente | Otros Godot andando durante la corrida |
|---|---|---|
| `base_alta.csv` | enchufada | 2,9 de media, 5 de máximo |
| `base_baja.csv`, `tirones_baja.csv` | enchufada | 1 al empezar |
| `tirones_alta.csv` | enchufada | 7 al empezar |
| `focos_*.csv` | enchufada | 2,3 a 3,0 de media |
| `combos_*.csv` | enchufada | 1,7 a 4,6 de media |
| `*_bateria.csv` | batería y bajo consumo | 0 a 3 |

- **La máquina no estuvo sola.** Los otros paquetes de la 4.0 corrían sus pruebas al mismo tiempo. Las llamadas de dibujo no dependen de eso; los tiempos sí. Una primera corrida de `base_alta` enchufada dio `regreso` 148 ms, `ruben` 70 y `decision` 69 con la máquina cargada por pruebas ajenas (su Empezar tardó 8,4 s en vez de 4,6, con un cuadro de 723 ms): se repitió, y la que quedó guardada es la segunda. Son dos corridas y elegí la limpia; la otra no está en el repositorio.
- Media sesión se midió a batería y en bajo consumo, antes de que enchufaran la Mac. Esos CSV quedan con el sufijo `_bateria`: sirven para comparar con lo que se mida en esas condiciones, no con los enchufados. Ahí todo tarda alrededor de 1,4 veces más.
- Tres corridas se perdieron y se repitieron: una se colgó sin dibujar hasta el `alarm`, otra salió marcada inválida (la ventana dejó de dibujar a mitad) y a otra la cerraron desde afuera al arrancar. Para las dos primeras lo más probable es otra ventana encima: varios paquetes abren ventanas del mismo tamaño en el centro de la pantalla. Correr con `--position 60,120` ayuda, pero una de las dos pasó igual.
- Nada de esto se midió en Windows.

## 1. Línea de base

`medir_rendimiento.gd --presupuesto`. Alta y Baja terminan con «MEDICION OK · 0 excedidos».

| Vista | Tope (p95 · llamadas · peor) | Alta p95 | Alta llamadas | Alta peor | Baja p95 | Baja llamadas | Baja peor |
|---|---|---:|---:|---:|---:|---:|---:|
| `portada` | 12 · 1100 · 40 | 7,20 | 1059 | 13,9 | 5,25 | 1051 | 8,7 |
| `shop` | 10 · 900 · 40 | 5,78 | 691 | 19,7 | 5,12 | 674 | 15,1 |
| `gondolas` | 10 · 900 · 40 | 5,25 | 373 | 11,0 | 4,08 | 366 | 11,9 |
| `playon` | 10 · 600 · 40 | 4,93 | 210 | 17,7 | 3,18 | 137 | 8,4 |
| `deposito` | 10 · 600 · 40 | 4,92 | 266 | 9,5 | 3,15 | 154 | 9,7 |
| `bano` | 10 · 900 · 40 | 6,51 | 665 | 11,0 | 5,18 | 636 | 10,7 |
| `gomeria` | 10 · 600 · 40 | 4,37 | 158 | 8,3 | 3,30 | 149 | 11,9 |
| `campo` | 10 · 600 · 40 | 3,86 | 60 | 10,1 | 2,92 | 54 | 10,6 |
| `pueblo` | 10 · 600 · 40 | 4,52 | 206 | 9,9 | 3,26 | 113 | 9,8 |
| `climax_caja` | 10 · 900 · 40 | 7,30 | 854 | 15,3 | 5,48 | 833 | 9,5 |
| `climax_playon` | 10 · 600 · 40 | 5,27 | 230 | 13,3 | 3,71 | 163 | 11,3 |
| `monitor` | 10 · 900 · 40 | 7,04 | 717 | 17,3 | 5,40 | 699 | 7,8 |
| `climax_espera` | 10 · 900 · 40 | 7,46 | 853 | 11,4 | 5,83 | 832 | 11,2 |

| Momento (ms) | Tope | Alta | Baja | 3.0 enchufada | Alta a batería | Baja a batería |
|---|---:|---:|---:|---:|---:|---:|
| Peor cuadro al entrar a una etapa | 50 | 42,3 (`regreso`) | 23,1 (`amenaza`) | 35,6 | **61,4** (`regreso`) | 34,0 |
| Salto a las 03:12 (llamada más dos cuadros) | 60 | 49,9 | 55,9 | 43,3 | **68,9** | **76,7** |
| Relámpago cerca | 60 | 8,2 | 5,0 | 7,2 | 9,3 | 6,7 |
| Carga hasta el título | — | 6,27 s | 6,52 s | 5,47 s | 8,76 s | 9,94 s |
| Empezar (total · peor cuadro) | — | 4,60 s · 252 | 4,37 s · 198 | 4,22 s · 222 | 6,62 s · 387 | 6,21 s · 280 |

«3.0 enchufada» es `auditorias/3.0/integracion_c_alta.csv`. Lo que se hereda, para no confundirlo después con una regresión propia:

- **`regreso` y el salto a las 03:12 están al borde.** Enchufada entran por 8 y 10 ms; a batería se pasan, igual que en el cierre de la 3.0 (60,7 y 82 ms). En Baja el salto a las 03:12 queda a 4 ms del tope aun enchufada.
- El salón de las 03:12 está en 854 llamadas contra 900.
- A batería apareció una vez un cuadro de 182 ms en la vista `pueblo`, todo de proceso. Es el mismo que la 3.0 vio una vez (167 ms) y tampoco se repitió.
- `monitor` dio 865 llamadas en una de cuatro corridas de Alta y 715 a 719 en las otras. No busqué la causa; lo más probable es lo que la trama vieja tenga en el playón en ese momento.

`medir_tirones.gd`: el peor cuadro es 40,5 ms en Alta (`regreso/libro`, 36 de dibujo) y 35,2 ms en Baja (el tramo 7 de la bici). A batería, 59,6 y 51,9 en los mismos dos momentos.

## 2. La linterna con sombra que se mueve

Un `SpotLight3D` de 11 m y 16° con `shadow_enabled` y meta `sombra`, colgado de un nodo que da una vuelta al lugar a la altura de la mano mientras barre el haz a los costados. Nico mira desde la caja (la vista `climax_caja`), con la historia congelada a las 03:12, la tormenta entera y sin relámpagos. La variante con sombra se mide 20 segundos; las otras, 10 con la misma vuelta.

- `salon`: iluminado. `salon_apagon`: todas las luces de red ocultas (`visible = false`).
- `salon_cero`: las luces de red en energía cero. `salon_planas`: iluminado, pero el foco de la caja sin su sombra.
- `playon_niebla` y `playon_apagon`: el playón con `fog_density` 0,08 (la de siempre es 0,011 a 0,017), con y sin luces.
- `deposito_apagon`: el depósito a oscuras, mirado desde su puerta.

Llamadas de dibujo del cuadro (media de la vuelta, lo mismo que compara `PRESUPUESTO`):

**Alta**

| Caso | Sin foco | Foco sin sombra | Foco con sombra | Dos focos (uno con sombra) | Pico de la vista con sombra | p95 sin foco → con sombra |
|---|---:|---:|---:|---:|---:|---:|
| `salon` | 848 | 850 | **1057** | 1057 | 1184 (sin foco 832) | 7,15 → 7,79 ms |
| `salon_apagon` | 845 | 850 | **896** | 895 | 942 (sin foco 835) | 6,27 → 7,00 ms |
| `salon_cero` | 847 | 848 | 1055 | 1054 | 1183 (sin foco 829) | 6,75 → 8,25 ms |
| `salon_planas` | 845 | 845 | 898 | 898 | 943 (sin foco 831) | 5,65 → 7,57 ms |
| `playon_niebla` | 219 | 219 | 226 | 226 | 211 (sin foco 172) | 5,02 → 4,76 ms |
| `playon_apagon` | 220 | 219 | 226 | 226 | 210 (sin foco 173) | 4,70 → 4,70 ms |
| `deposito_apagon` | 401 | 401 | 416 | 415 | 458 (sin foco 401) | 5,09 → 5,11 ms |

**Baja** (no hay sombras: `turno.aplicar_calidad` apaga la que pide la meta)

| Caso | Sin foco | Foco sin sombra | Foco con sombra | Dos focos | p95 sin foco → con foco |
|---|---:|---:|---:|---:|---:|
| `salon` | 827 | 837 | 828 | 827 | 5,31 → 5,40 ms |
| `salon_apagon` | 827 | 831 | 827 | 828 | 5,24 → 5,24 ms |
| `playon_niebla` | 164 | 164 | 163 | 164 | 3,29 → 3,33 ms |
| `playon_apagon` | 164 | 164 | 164 | 164 | 2,77 → 3,33 ms |
| `deposito_apagon` | 306 | 306 | 306 | 306 | 3,57 → 3,55 ms |

**El salón sin la trama vieja** (modo Explorar, Alta): lo más parecido a un salón pelado que hay hoy.

| Caso | Sin foco | Foco sin sombra | Foco con sombra | Dos focos (uno con sombra) | Pico de la vista con sombra |
|---|---:|---:|---:|---:|---:|
| `salon` | 696 | 707 | 842 | 861 | 952 |
| `salon_apagon` | 717 | 720 | **767** | 763 | 831 |
| `salon_planas` | 716 | 717 | 755 | 742 | 805 |

El máximo de un cuadro suelto llega a 1.365 sin foco y a 1.580 con la sombra en el apagón: unas 530 llamadas son de las otras vistas del juego cuando refrescan (la cámara de seguridad, el reflejo), no de la linterna.

### Qué dicen los números

- **La sombra que se mueve cuesta unas 50 llamadas de media en el salón** (845 → 896) y hasta 110 cuando el cono agarra las góndolas de lleno. Es el mapa de sombra redibujado en cada cuadro con lo que entra en el cono. En el playón son 6 de media y 38 de pico; en el depósito, 15 y 57.
- **En tiempo, en la Mac no pesa**: menos de 1 ms de p95 en el apagón, y nada medible afuera. El p95 más alto de todo el barrido es 8,3 ms, contra un tope de 10.
- **Dos luces con sombra sobre el mismo objeto es lo caro.** Con los tubos prendidos el mismo foco cuesta 209 llamadas, no 51: el foco de la caja también proyecta, y cada objeto que tocan los dos se dibuja dos veces. Sacándole la sombra al foco de la caja (`salon_planas`) vuelve a costar 53.
- **Apagar luces no resta llamadas.** El salón a oscuras dibuja 845; iluminado, 848. Ocultarlas o dejarlas en energía cero da lo mismo en llamadas (845 y 847).
- **Una luz en cero sigue contando como luz.** Con el foco de la caja en energía cero la sombra de Julián vuelve a costar 208 llamadas (`salon_cero`), porque el foco de la caja sigue siendo una segunda luz con sombra. Por eso una luz de red apagada se oculta: la regla 4 de §4.3 del plan técnico queda confirmada, aunque por la sombra y no por las pasadas.
- **La niebla es gratis**: el playón con densidad 0,08 dibuja lo mismo que sin ella y no compila nada al subirla.

Por qué pasa: en Compatibility las luces sin sombra van todas en la pasada base de cada objeto (hasta ocho) y no suman dibujo. Cada luz con sombra es una pasada aparte, salvo la primera, que se funde con la base. Se ve en `drivers/gles3/rasterizer_scene_gles3.cpp` de Godot 4.6 (el bucle de pasadas va de 0 a `light_passes.size()` y la pasada 0 lleva `BASE_PASS`) y coincide con todas las filas de arriba. La regla 6 de `docs/Rendimiento.md` («cada luz que toca una malla es otra pasada de esa malla») vale sólo para las luces con sombra a partir de la segunda.

## 3. Qué combinaciones de luz compilan

Los dos focos existen ocultos desde antes y se hacen visibles de golpe: el de Nico en la cámara (14 m, 20°, sin sombra) y el de Julián a un costado, cruzando lo que mira Nico. Cada combinación se muestra dos veces; la segunda nunca pasó de 19 ms, así que lo que sobra en la primera es compilación. Se entra como el jugador, con el recorrido de miradores de Empezar ya hecho. Dos órdenes en procesos separados: «noche primero» recorre con alumbrado, después la emergencia y después el apagón; «apagón primero», al revés. El orden importa porque lo que ya compiló una combinación le sirve a la siguiente.

**Alta, enchufada** (ms del peor cuadro la primera vez; en negrita, más de 50)

| Red | Focos | Playón · noche primero | Playón · apagón primero | Salón · noche primero | Salón · apagón primero | Depósito · noche primero | Depósito · apagón primero |
|---|---|---:|---:|---:|---:|---:|---:|
| con alumbrado | ninguno (al cambiar la red) | 6 | 16 | 8 | 9 | 6 | 7 |
| con alumbrado | un foco | 20 | 20 | 23 | 24 | 6 | 6 |
| con alumbrado | rayo | 8 | 8 | 40 | 40 | 11 | 6 |
| con alumbrado | un foco y rayo | 7 | 8 | 25 | 26 | 7 | 9 |
| con alumbrado | foco con sombra | **131** | **109** | **302** | **131** | **72** | **58** |
| con alumbrado | dos focos | **126** | **105** | **135** | **141** | **72** | **60** |
| emergencia | ninguno (al cambiar la red) | — | — | **250** | **127** | — | — |
| emergencia | un foco | — | — | **284** | **136** | — | — |
| emergencia | foco con sombra | — | — | **178** | **184** | — | — |
| emergencia | dos focos | — | — | **165** | 17 | — | — |
| apagón | ninguno (al cambiar la red) | 5 | 27 | 32 | **123** | 6 | 11 |
| apagón | un foco | 5 | 32 | **50** | **158** | 19 | 19 |
| apagón | foco con sombra | 21 | **98** | **86** | **187** | 35 | 34 |
| apagón | dos focos | 22 | **96** | **85** | **186** | 34 | 34 |

**Baja, enchufada**

| Red | Focos | Playón · noche primero | Playón · apagón primero | Salón · noche primero | Salón · apagón primero | Depósito · noche primero | Depósito · apagón primero |
|---|---|---:|---:|---:|---:|---:|---:|
| con alumbrado | un foco | 18 | 19 | 22 | 22 | 5 | 9 |
| con alumbrado | un foco y rayo | 20 | 19 | 22 | 23 | 6 | 10 |
| con alumbrado | foco con sombra o dos focos | 7 | 7 | 10 | 6 | 5 | 7 |
| emergencia | ninguno (al cambiar la red) | — | — | **145** | 6 | — | — |
| emergencia | un foco | — | — | **165** | 7 | — | — |
| apagón | ninguno (al cambiar la red) | 5 | 30 | 33 | **142** | 10 | 7 |
| apagón | un foco | 4 | 36 | **54** | **176** | 19 | 20 |
| apagón | foco con sombra o dos focos | 10 | 7 | 11 | 14 | 7 | 5 |

«Emergencia» es lo que el plan técnico propone para el corte del jueves: de las luces de red queda sólo la que proyecta sombra, el foco de la caja. Se miró nada más que en el salón.

Lo que se confirma y lo que no:

- **Hipótesis confirmada: «alumbrado y foco» ya está compilado.** 20 a 24 ms en el playón y el salón, 6 en el depósito. Lo cubre el ánimo del faro de la bici. Queda un resto de unos 15 ms en el salón y el playón porque ningún mirador mira el salón desde adentro; en una placa lenta de Windows ese resto puede pasar de 50.
- **«Alumbrado, foco y rayo»** (el martes, con la linterna del Nokio en la tormenta) también está: 25 ms.
- **El apagón solo compila.** Ocultar las luces de red del salón cuesta 123 ms la primera vez (142 en Baja), sin ninguna linterna. El plan técnico no lo contaba como ánimo.
- **«Apagón y un foco» compila**: 158 ms en el salón (176 en Baja), 32 en el playón.
- **Cualquier combinación con el foco con sombra compila**, con alumbrado o sin él, y «dos focos» compila otra vez aunque ya se haya visto el foco con sombra solo: son programas distintos. En Baja no existen, porque no hay sombras.
- **La emergencia del corte compila** (127 a 284 ms) si es el foco de la caja con su sombra y nada más.
- El primer relámpago visto desde la caja ya cuesta 40 ms hoy, sin linterna. Es heredado.

A batería las mismas filas dan entre 1,4 y 1,5 veces más, con dos excepciones que no se explican por esa proporción y que se repitieron en dos corridas: «alumbrado, un foco y rayo» en el salón (565 ms a batería, 25 enchufada) y «emergencia, un foco» (885 contra 284). No sé por qué. Están en `combos_alta_bateria.csv`.

En el barrido, la primera vuelta de cada variante tiró como mucho 29 ms en el salón y el playón, enchufada, y 71 en el depósito con el foco con sombra. Dos corridas a batería dieron 200 a 300 ms en el salón en esa misma vuelta y otras tres dieron 30. Lo más probable es que dependa de lo que la trama vieja tenga dentro del cono en ese momento (un personaje entrando al shop trae materiales que nunca vieron un foco), pero no lo verifiqué.

## 4. Cuántos ánimos nuevos hacen falta

En el formato de seis columnas que propone el plan técnico, `[sol, alumbrado, faro, rayo, foco, foco con sombra]`:

| Ánimo nuevo | Fila | Dónde hace falta |
|---|---|---|
| Apagón | `[no, no, no, no, no, no]` | La estación y el fondo: el corte del jueves y todo el sábado. |
| Apagón y un foco | `[no, no, no, no, sí, no]` | Lo mismo, más el fondo de noche del miércoles. Cubre la linterna de Nico, la del Nokio y la de Julián donde no proyecte. |
| Apagón y foco con sombra | `[no, no, no, no, no, sí]` | Sólo los miradores de afuera, si Julián proyecta afuera. |
| Apagón y dos focos | `[no, no, no, no, sí, sí]` | Sólo los miradores de afuera, si Julián proyecta afuera. |

- **Dos** si la linterna de Julián no proyecta en ningún lado, que es además todo lo que necesita la calidad Baja. **Cuatro** con la sombra afuera. La hipótesis del plan («alcanzan dos») acertó el número por otro camino: no contaba el apagón solo y contaba el foco con sombra como uno.
- **Ninguno para la noche normal.** «Alumbrado y foco» y «alumbrado, foco y rayo» ya están. Lo que falta ahí es un mirador desde la caja hacia el salón, que hoy no existe: cuesta ocho cuadros de carga y debería llevarse el resto de 15 ms y los 40 del primer relámpago (no lo probé).
- **Ninguno para el corte si la luz de emergencia no proyecta sombra.** Sin sombra, lo que alumbra es «alumbrado», que ya está, y lo que queda a oscuras es «apagón». Con sombra son dos ánimos más (emergencia, y emergencia con un foco).
- **Ninguno con alumbrado y el foco con sombra, si se evita por diseño**: la sombra de la linterna de Julián se prende sólo con la red caída. Si alguna vez convive con los tubos son dos ánimos más y, encima, 209 llamadas.
- **El elenco tiene que estar en el dibujo de cada ánimo.** Julián, Camila y el perro son materiales que el recorrido de hoy no ve con un foco encima.

Lo que cuestan detrás de la placa, sumando los cuadros de más de 50 ms del orden «apagón primero» en Alta: unos 280 ms con los dos ánimos (el salón solo) y unos 850 ms con los cuatro y la sombra adentro. Entra en el segundo y medio de `CARGA_DIA_MAX` en la Mac. En Windows, donde compilar cuesta varias veces más, no hay que darlo por hecho: conviene abrir cada ánimo por distancias, como hace `cercania.ESCALONES` con el primer mirador.

## 5. La decisión

**Linterna de Julián con sombra adentro del salón: no.**

La regla estaba escrita: si el salón pasa de 800 llamadas con el foco barriendo, adentro va sin sombra.

| El salón a oscuras, en Alta | Sin foco | Foco sin sombra | Foco con sombra |
|---|---:|---:|---:|
| A las 03:12, con la trama de hoy | 845 | 850 | **896** |
| Pelado (modo Explorar) | 717 | 720 | 767 |

- **896 contra 800**, con picos de 942 en la vista. Queda a 4 del tope de 900 que tienen hoy las vistas del shop, y a batería lo pasó (903).
- El salón pelado daría 767 y entraría por 33. No alcanza para decidir que sí: el sábado el salón no va a estar pelado (Julián, la tele, las cosas de Nico, la utilería del acecho), y el pico de la vista ya toca 831.
- La sombra adentro obliga a compilar dos combinaciones más en todos los materiales del salón (187 ms cada una la primera vez) y en Baja no existe: el sigilo tiene que leerse sin ella de todos modos.
- No se pierde nada de juego: la góndola de 1,25 m tapa por geometría con el foco a la altura de la mano, y la detección va por rayo.

**Afuera, sí.** En el playón cuesta 6 llamadas de media y 38 de pico sobre 220, con tope de 600, y nada de tiempo. **En el depósito también entra**: 416 con pico de 458 contra 600. No se midió el fondo, porque no existe: ahí las coberturas proyectan y hay que medirlo cuando esté (`fondo`, `sigilo`).

Lo que la decisión no arregla: el tope de 800 de `apagon_shop`. Sin sombra el salón de las 03:12 a oscuras queda en 850. O el salón del sábado baja unas 50 llamadas respecto del de hoy, o el tope pasa a 900 como el resto del shop. La premisa de §4.1 («el apagón tiene que restar llamadas») no vale en este motor.

Si el cierre mide el salón del sábado, a oscuras y sin linterna, en 740 llamadas o menos, la sombra adentro se puede volver a mirar: cuesta 51 de media.

## 6. La carga de día en las mediciones

`medir_rendimiento.gd` ya separa la carga de día de la entrada de etapa.

- El director la marca en el árbol: `get_tree().set_meta(&"carga_dia", true)` al empezar a rearmar, con la placa puesta, y `false` cuando la placa se va. `dias._abrir_dia()` de la rama de integración ya lo hace.
- Los cuadros que pasan con la marca puesta no se comparan con `ETAPA_MAX`. El segundo de la etapa se cuenta desde que la marca se apaga.
- Se anota una fila `carga_dia <etapa>` con lo que el juego estuvo **congelado**: la llamada que arrancó la carga más cada cuadro de más de 50 ms. El tope es `CARGA_DIA_MAX`, 1,5 s. El rato que la placa queda quieta para leerla (4,5 s hoy) no cuenta: si contara, toda entrada de día saldría excedida.
- Una marca que sigue puesta a los 8 s (`PLACA_MAX`) se informa como excedida, para que la medición no se cuelgue.
- `medir_tirones.gd` usa la misma marca: esos cuadros no entran en el peor cuadro del momento y los de más de 50 ms se suman en una columna nueva, `carga`.

Sin marca los dos guiones miden como antes: mismas filas, mismas columnas en `medir_rendimiento.gd` y cero excedidos sobre `main`. Se probó con una marca de mentira durante el barrido: una carga de 5 cuadros de 70 ms se anota (404 ms) y no ensucia la etapa; una de 17 cuadros de 100 ms sale excedida (1.962 ms contra 1.500); un cuadro de 100 ms sin marca sigue saliendo como etapa excedida.

Los saltos del panel (`dias_dev.iniciar`) no pasan por `_abrir_dia()`, así que el barrido de etapas no va a ver ninguna carga de día hasta que alguien mida un cierre de día de verdad.

## 7. Para los paquetes que siguen

- **`luz`**: una luz de red apagada se oculta, no se pone en cero. La emergencia del corte, sin sombra. `ANIMOS` suma las cuatro filas de §4 y un mirador desde la caja. En el apagón simulado los tubos, el neón y los plafones de la marquesina siguen brillando: son materiales emisivos, no luces. La única luz que se volvió a prender sola fue la baliza de la chata (`desvio_ruta.gd`, que se borra en el corte); con la historia congelada no se ejercitan `inquietud` ni `tareas._parpadeo`, así que eso no prueba que nadie más lo haga.
- **`sigilo`**: la de Julián sin sombra adentro del salón, con sombra en el playón y el depósito. Nunca dos luces con sombra sobre lo mismo. El foco medido tiene energía 4,2; el de Nico, 3,4.
- **`estacion` y `elenco`**: cada objeto nuevo a la vista desde la caja suma al salón, que ya está en 845 a oscuras.
- **`fondo`**: medir `sendero`, `claro` y `tajamar` con la sombra de Julián y las coberturas; acá no hay ningún número de eso.
- **`cierre`**: decidir el tope de `apagon_shop` (800 no sale) y repetir todo en Windows.
- Quien abra ventanas en paralelo: `--position` distinto del centro.

## 8. Lo que no se midió

- Windows. Todo es Mac M4 Pro.
- La máquina sola: siempre hubo otros Godot andando.
- El fondo, el sendero y el tajamar.
- El salón del sábado: el de acá es el de las 03:12 de El Desvío y el del modo Explorar.
- El cono visible de la linterna y los planos de neblina del tajamar.
- Si la primera vuelta del barrido tira por el elenco, como sospecho.
- Por qué dos combinaciones cuestan a batería veinte veces y tres veces más que enchufada.

## Archivos

| Archivo | Qué es |
|---|---|
| `base_alta.csv`, `base_baja.csv` | `medir_rendimiento.gd --presupuesto`, enchufada. |
| `tirones_alta.csv`, `tirones_baja.csv` | `medir_tirones.gd`, enchufada. |
| `focos_alta.csv`, `focos_baja.csv` | `medir_focos.gd`, el barrido a las 03:12. |
| `focos_explorar_alta.csv` | El barrido del salón en modo Explorar (`--explorar --casos salon,salon_apagon,salon_planas`). |
| `combos_alta.csv`, `combos_baja.csv` | `medir_focos.gd --parte combos`, noche primero. |
| `combos_alta_apagon.csv`, `combos_baja_apagon.csv` | Lo mismo con `--orden apagon`. |
| `*_bateria.csv` | Las mismas mediciones a batería y en bajo consumo (línea de base, tirones y combos de Alta). |

Para repetir, desde la raíz, con la Mac enchufada y la ventana a la vista:

```
perl -e 'alarm shift; exec @ARGV' 400 "./Jugar El Desvío.command" --windowed --always-on-top --position 60,120 --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_focos.gd -- --csv /tmp/focos.csv
perl -e 'alarm shift; exec @ARGV' 200 "./Jugar El Desvío.command" --windowed --always-on-top --position 60,120 --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_focos.gd -- --parte combos --orden apagon --csv /tmp/combos.csv
```

`medir_focos.gd` salta a las 03:12 de El Desvío con `desvio_dev.gd`: deja de andar cuando el corte borre la trama vieja. Es descartable; lo que sirva de él pasa a las vistas nuevas de `PRESUPUESTO`.
