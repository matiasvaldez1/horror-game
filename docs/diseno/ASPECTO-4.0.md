# Capa de aspecto (4.0)

El pedido fue que el juego dejara de verse plano: que al mirar algo no fuera «una caja pegada» y que hubiera
aire, luz y mugre entre la cámara y las cosas, con intención y no con un filtro genérico encima.

La capa vive en archivos propios y no cambia cómo se arma el mundo:

| Archivo | Qué hace |
|---|---|
| `juego/aspecto.gd` | Raíz. Lee la hora, el clima y el lugar, elige el look y reparte la calidad. |
| `juego/aspecto_aire.gd` | Lo que hay entre la cámara y las cosas: velo, conos, motas, recorte y contraluz. |
| `juego/aspecto_filtro.gd` | El revelado final, uno por look, a la resolución de la ventana y debajo del HUD. |
| `juego/aspecto_superficies.gd` | Mugre, chorreaduras y zócalo en el revoque del pueblo. |
| `juego/medicion/capturas_aspecto.gd` | Las siete vistas fijas de revisión. |
| `juego/pruebas/prueba_aspecto.gd` | Prueba de la capa. |
| `herramientas/laminas_aspecto.py` | Arma las láminas de antes y después. |

Con `-- --sin-aspecto` la capa queda inerte y el juego se ve como antes.

## Lo que es común a los tres looks

El cambio grande está acá, no en el filtro.

**Velo.** Un cuadrilátero de pantalla completa que lee la profundidad y solo oscurece o tiñe (no lee el color,
así que la lluvia, los vidrios y los carteles se dibujan como siempre). Hace cuatro cosas en una pasada:

- **Oclusión.** Rincones, el encuentro de pared y techo, el pie de las góndolas, de la caja y de los
  surtidores. Dos escalas: dos pares de muestras cortos (medio metro) para el contacto y seis largos (1,35 m)
  para el rincón. De día pesa lo mismo que de noche.
- **Mugre.** Manchones de un par de metros, moteado fino y chorreaduras en lo que está parado, muestreados
  con la posición de mundo: quedan pegados a la pared aunque la cámara se mueva. Más la franja del zócalo y,
  adentro, la franja oscura bajo el cielorraso. El piso y el techo del lugar se miden con un rayo desde la
  cámara, así que sirve en el shop, el depósito, las casas y la gomería sin tocar sus materiales.
- **Bruma.** De noche y afuera, bancos bajos que empiezan en la banquina y llegan hasta unos metros de la
  cámara: los postes y el pasto cercanos se recortan contra ella. Con sol bajo y calle seca es polvo: cuelga
  más alto, está en todos lados y toma el color del sol.
- **Fondo.** Al mirar de cerca lo que se tiene en la mano, lo que queda detrás baja (menos alrededor del
  objeto, más hacia los bordes). En una charla baja apenas lo que queda detrás de quien habla. Que alguien
  pase cerca ya no le cambia el brillo al mundo.

**Conos de luz.** Uno por plafón de la marquesina y por farol de afuera (14). Siguen la energía y el color de
su luz, se cargan con la humedad y con lluvia se ve caer el agua adentro. Los de luces cálidas tiran al sodio.
De día, o con las luces cortadas, no se dibujan.

**Motas.** Bichos alrededor de los faroles en noches secas y polvo lento bajo los tubos del shop (147). Nunca
miden menos de dos píxeles y medio de la vista y se pierden a más de 15 m de la cámara.

**Recorte.** Lo que Nico tiene en la mano lleva encima una pasada aditiva (`material_overlay`): una luz
principal de costado, que viene de la lámpara más cercana o del sol, y un canto encendido del lado contrario.
Va entera al mirarlo de cerca y a un tercio mientras se lo lleva. No es una luz: no alumbra el brazo ni el
mostrador y no le pide una variante nueva a ningún material.

**Contraluz.** Con una persona enfrente y a menos de 6 m, un foco detrás y al costado que solo la alumbra a
ella (capa de render 9): le roza el hombro, el pelo y el flanco.

**Mugre del pueblo.** Inyectada en el sombreador que ya tenía `afueras.gd`.

**Color por fuente.** Los tres revelados separan las luces de la noche, que antes eran el mismo verde
petróleo: el tubo del shop se va al verde amarillento, el aire de afuera al azul y lo cálido al naranja del
sodio. Solo donde el píxel ya tenía color; el neón rojo y un mostrador crema quedan como estaban.

**Desenfoque al mirar de cerca.** Trece lecturas en dos anillos, centradas donde está el objeto en la
pantalla. Vale en los tres looks (en Consola entra píxel por píxel con la matriz del tramado).

## Los tres looks

Se diferencian en el revelado final y en la resolución de la vista 3D.

| Look | Vista 3D | Qué hace | Lo escrito en el mundo |
|---|---|---|---|
| **Sobrio** (de fábrica) | 576x324 | Píxel con el canto firme, grano fino que respira, viñeta leve, negros con color. | Se lee todo lo que se leía. |
| **Cinta** | 576x324 | Cámara de mano digital de 2006 (MiniDV): un color cada bloque de 2x2, realce de bordes, exposición alta con los blancos recortados, estela vertical del sensor junto a los tubos, ruido de ganancia en lo oscuro y el peine del entrelazado cuando la cámara gira. | Se leen los carteles medianos («BIEN FRÍA», «OFERTA», el visor de la caja). Los chicos pierden color. |
| **Consola** | 480x270 | Píxel entero, tramado de 4x4 y cinco bits por canal. | Se leen «OFERTA» y el visor de la caja; los carteles chicos y el visor del surtidor no. No va de fábrica. |

Cinta dejó de ser la cinta de video hogareña de los 90 (sangrado a la derecha, nieve, cabezal, renglones): no
correspondía a 2006 y era el filtro de plantilla del género. Sigue llamándose Cinta porque MiniDV es cinta.

## Cómo se elige

**Ajustes → Imagen → Aspecto** (Sobrio, Cinta, Consola) y, debajo, la barra **Intensidad del filtro** (0 a
100, de fábrica 80). La barra escala a la vez grano, viñeta, color, curva de la noche y lo propio de cada
look; en 0 queda la vista agrandada con el velo, los conos y el recorte, que no dependen de ella. Se guardan
en `ajustes.cfg` como `aspecto` y `filtro`. La captura de la ficha está en
`capturas/4.0/aspecto/sobrio/ajustes_imagen.png`.

«Efectos retro» (PS2, Suave, Nítida) sigue existiendo debajo de la capa. Con dos selectores de estética en la
misma ficha conviene decidir si se unifican.

## Calidad

| Calidad | Velo | Conos y motas | Recorte, contraluz y desenfoque | Revelado |
|---|---|---|---|---|
| Alta | 8 pares de muestras | Sí | Sí | El del look |
| Media | 4 pares | Sí | Sí | El del look |
| Baja | No | No | Sí | Sobrio va por un camino corto (una lectura, curva, pie de negros y viñeta); Cinta y Consola quedan como se eligieron |

La escala del look no se multiplica sin fin con la de la calidad: la vista nunca baja de 216 de alto (Consola
en Baja queda en 384x216).

## Costo medido

Medido el 18/12/2026 en la Mac M4 Pro, ventana de 1152x648, sin vsync, look Sobrio, con el comando de
presupuesto de `CLAUDE.md`. **La máquina estaba cargada con otros procesos** (promedio de carga entre 3 y 6): la
corrida de control, sin la capa, tardó 8,6 a 9,4 s en cargar contra los 6,1 s de la medición anterior, y falla
sola el presupuesto. Por eso cada número va al lado de su control del mismo rato. El presupuesto absoluto hay
que repetirlo con la máquina sola, y no hay medición en Windows.

**Resultado del presupuesto.** Con la capa sale con código 1, igual que el control, y por los mismos dos
motivos: `etapa regreso` (62,9 ms con la capa; 59,3 a 64,0 sin ella; tope 50) y el salto a las 03:12 (73,4 ms
con la capa; 69,2 a 85,3 sin ella; tope 60). En Baja, solo el salto (74,9 contra 72,5). La capa no agrega
ningún exceso propio.

**Costo sostenido en Alta** (p95 en ms; tope 10):

| Vista | Sin capa | Con capa | Llamadas sin → con |
|---|---|---|---|
| shop | 6,35 | 6,57 | 693 → 698 |
| góndolas | 4,72 | 5,44 | 374 → 377 |
| playón | 4,34 | 5,04 | 209 → 214 |
| depósito | 4,46 | 5,40 | 266 → 270 |
| baño | 5,98 | 6,56 | 643 → 661 |
| gomería | 3,34 | 4,38 | 158 → 161 |
| campo | 3,41 | 4,01 | 63 → 66 |
| pueblo | 4,18 | 5,05 | 206 → 210 |
| climax_caja | 7,70 | 8,16 | 855 → 861 (tope 900) |
| monitor | 7,06 | 7,83 | 718 → 727 |
| climax_espera | 7,74 | 7,95 | 855 → 862 |

En promedio la capa suma entre 0,4 y 0,9 ms por cuadro en Alta. Casi todo es el velo.

**Costo sostenido en Baja** (p95 en ms):

| Vista | Sin capa | Con capa |
|---|---|---|
| shop | 5,07 | 5,24 |
| playón | 2,93 | 3,51 |
| campo | 2,46 | 2,97 |
| pueblo | 2,80 | 3,26 |
| climax_caja | 6,03 | 6,28 |

En Baja suma entre 0 y 0,35 ms. No se pudo separar del ruido cuánto de eso ahorra el camino corto de Sobrio.

**Carga.** Hasta el título, 9,0 a 9,2 s con la capa contra 8,6 a 9,4 s sin ella. Empezar, 6,9 s contra 6,5 a
6,8 s. En tres pares de corridas seguidas la capa sumó unos 0,5 s a la carga y 0,4 s a Empezar: son las
variantes de sus cuatro programas 3D, que se compilan detrás de la barra.

**Tirones propios de la capa:**

- **Primer agarre de un objeto bajo una combinación de luces nueva:** 21 a 30 ms en Alta, una vez (tope 60). Con la
  luz de recorte de la versión anterior, el primer vistazo de día era de 90 a 118 ms, y de 242 ms después de
  pasar de Baja a Alta.
- **Primera vez del contraluz con una persona nueva:** un cuadro de unos 30 ms (en la etapa `decision`, 30,5
  ms contra 12,5 sin la capa).
- **Cambiar de look o mover la barra:** no compila nada; los cuatro caminos están en un solo sombreador.
- **Primer relámpago:** en una corrida intermedia dio un cuadro de 58 ms en el campo, porque los conos y las
  motas habían dejado de dibujarse durante la carga. Ahora se dibujan siempre mientras dura una carga, junto
  con una muestra del recorte pegada a la cámara, y en la corrida siguiente no apareció. Es una sola corrida.

Los CSV están en `docs/auditorias/4.0/`: `aspecto_alta.csv` y `aspecto_baja.csv` (con la capa),
`aspecto_control_alta.csv` y `aspecto_control_baja.csv` (sin la capa, el mismo rato) y `aspecto_antes_alta.csv`
y `aspecto_antes_baja.csv` (sin la capa, de la medición anterior, con la máquina más libre).

Solo se midió Sobrio. Faltan Media, y Cinta y Consola con esta versión.

## Ganchos para el merge con t3/4.0

Cada línea agregada en un archivo ajeno lleva el comentario «gancho de aspecto.gd».

| Archivo | Dónde | Línea |
|---|---|---|
| `juego/turno.gd` | `_ready()`, después de `objetos.preparar_vistas()` y antes de `precalentar()` | `preload("res://aspecto.gd").new().montar(self)` |
| `juego/luces.gd` | al final de `calidad()` | `get_tree().call_group(&"aspecto", "calidad", nivel)` |
| `juego/ajustes.gd` | arriba | `const Aspecto = preload("res://aspecto.gd")` |
| `juego/ajustes.gd` | `INICIAL` | `"aspecto": Aspecto.POR_DEFECTO` y `"filtro": Aspecto.INTENSIDAD` |
| `juego/ajustes.gd` | `refrescar()`, después del diccionario de etiquetas | `etiquetas.merge(Aspecto.etiquetas())` |
| `juego/ajustes.gd` | `montar()`, ficha Imagen | `selector("aspecto", …)` en y=458 y `barra("filtro", …)` en y=500 |
| `juego/mate.gd` | `_torno()` | El orden de las esquinas de cada cara, con su comentario arriba (dos líneas). Las caras del mate miraban hacia adentro y por eso se alumbraba del revés y se veía negro. |
| `juego/copy/textos.md` | después de `ajustes.estetica.nitida` | Las claves `ajustes.aspecto`, `ajustes.aspecto_intensidad`, `ajustes.aspecto.sobrio`, `ajustes.aspecto.cinta` y `ajustes.aspecto.consola` |
| `juego/copy/INDICE.md` | — | Se regenera con `python3 herramientas/copy.py` después del merge |
| `docs/README.md` | «Código y pruebas» | Un renglón que enlaza a este documento |

Lo que la capa lee o toca en memoria, sin editar el archivo. Si la 4.0 cambia algo de esto, es lo que hay que
revisar:

- **`afueras._material_pueblo`.** `aspecto_superficies.gd` reemplaza su sombreador usando como anclas las
  líneas `ALBEDO = COLOR.rgb * (.75 + .35 * v);` y `uniform vec4 zona;`. Si cambian, el pueblo queda sin
  mugre, con un aviso, y `prueba_aspecto` lo marca.
- **Personas.** A las mallas de la persona con contraluz se les suma la capa de render 9. `personas.gd`
  reasigna las capas al cambiar de habitación, así que se vuelve a marcar cada medio segundo. También usa
  los hijos de `j.gente`, `j.gente.posicion()` y `j.conversacion.activo` y `actor`.
- **Objetos.** `j.objetos.mano` y `mirando`, y la meta `vista_mano`. A las mallas de lo que está en la mano
  se les pone `material_overlay` al agarrar y se les saca al soltar. Si otro sistema empieza a usar
  `material_overlay` en objetos, la capa no lo pisa (solo viste las mallas que lo tienen vacío).
- **Luces.** `j.playa.luces_marquesina`, `j.edificio.tubos_shop`, los `Light3D` hijos directos de `playa` y
  `afueras`, todos los `OmniLight3D` de `mundo` (la más cercana da el rumbo del recorte) y el nodo `Sol`.
- **Clima.** `j.clima.intensidad`, `humedad_piso` y `viento`.
- **Lugar.** `j.interior()` y un rayo de física (capa 1) hacia arriba y hacia abajo desde la cámara.
- **Ajustes y pantalla.** `j.ajustes.CALIDADES` y `valores`, el tamaño de `j.vista` y los parámetros
  `exponente` y `trama` del material que Ajustes le pone a `j.pantalla`.
- **Precalentado.** `j.g.precalentar()` para los cuatro materiales 3D de la capa (velo, conos, motas y recorte).

Para sumar al merge, fuera de los archivos de la capa:

- Una fila en el mapa del código de `CLAUDE.md` (no se tocó).
- En `juego/medicion/medir_rendimiento.gd`, apagar `j.clima.rayos_automaticos` mientras se miden
  `climax_caja`, `monitor`, `climax_espera` y `climax_playon`. Un relámpago dentro de la ventana de medición
  lleva las llamadas de unas 850 a más de 1.500, con o sin la capa, y hace fallar el presupuesto al azar.

## Cómo se verifica

```
python3 herramientas/verificar_demo.py --solo prueba_aspecto prueba_ajustes prueba_mate prueba_objetos prueba_personas prueba_luces prueba_copy
```

Las siete vistas de cada look, con ventana corta, y las láminas:

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_aspecto.gd -- --salida ../capturas/4.0/aspecto/sobrio --aspecto Sobrio --menu
python3 herramientas/laminas_aspecto.py
```

`--sin-aspecto` saca el «antes», `--calidad Baja` la calidad y `--solo-velo` muestra en gris solo lo que el
velo le saca a la imagen (oclusión, mugre, bruma y fondo). Hay tres de esas y dos de Baja en
`capturas/4.0/aspecto/revision/`.

Las láminas están en `capturas/4.0/aspecto/laminas/`, una por vista, con el antes y los tres looks. El «antes»
es el de la 3.0, con el mate todavía negro.

## Lo que se probó y no quedó

- **Girar las muestras de la oclusión por píxel** (en trama de 4x4 y en damero). A 576x324 deja la pared lisa
  tramada. Quedaron ocho direcciones fijas.
- **Una luz de recorte para el objeto en la mano.** Cada material que tocaba pedía una variante nueva y el
  primer vistazo de día tardaba 90 a 240 ms. Quedó la pasada aditiva.
- **Mugre en las mallas fundidas de la estación con un sombreador propio.** Sumaba 0,8 s a la carga. La mugre
  de la estación ahora sale del velo.
- **Dos muestreadores sobre la vista** (uno lineal y otro sin filtrar). En Compatibility el filtro es de la
  textura y gana el último declarado. Quedó uno solo, lineal; Consola lee en el centro del texel.

## Pendientes

- **Medir en la PC de Windows con placa integrada.** El velo lee la profundidad con MSAA y hace 17 lecturas
  de profundidad por píxel de la vista en Alta; el revelado corre a la resolución de la ventana (Cinta hace 12 lecturas por
  píxel). En la Mac no se nota; ahí puede pesar. Si pesa, lo primero es que Media no lleve velo.
- **Menos relleno parejo.** La separación de las fuentes se hace en el revelado. Lo que falta es bajar la luz
  de relleno en `luces.gd` y `desvio_luz.gd`, que son de la 4.0.
- **Piso mojado.** El playón con lluvia sigue siendo una mancha oscura mate: los plafones no dejan reflejo
  estirado y las piernas no tienen contra qué recortarse. Pide un gancho en el material del piso o en los
  charcos de `luces.gd`.
- **Repetir el presupuesto con la máquina sola**, y medir Media, Cinta y Consola.
- **Contraluz.** La primera vez que toca a una persona bajo una combinación de luces nueva puede costar un
  cuadro de unos 30 ms (se vio con el hombre en la caja). Falta revisarlo en una charla real y con el hombre
  de la amenaza, para que no revele una figura que tiene que quedar en sombra.
- **Yuyos del borde del playón.** Con la oclusión quedan más oscuros que el piso y de noche se leen como
  bultos negros (vista 6, abajo).
- **Oclusión con ocho direcciones fijas.** En cosas finas y cercanas (la columna de un surtidor a dos metros)
  entra en manchas de canto duro.
- **Unir los sombreadores de conos y motas** en un programa ahorra una compilación en la carga.
- **Cómo distingue el velo la vista del juego.** Compara el tamaño del viewport. Con el piso de 216 de alto
  ya no coincide con el espejo de `luces.gd` (288x162), pero es frágil si otra cámara usa el tamaño de la
  vista.
- **Parpadeo de un tubo.** No se hizo: las luces que fallan ya son una señal de la historia.
- **Bordes gastados y brillo de mojado** en las superficies: las cajas fundidas no traen UV ni forma de saber
  dónde está el canto.
- **Peso de las capturas.** Unos 29 MB en el repo (PNG por look y láminas en JPG). Si pesa, se pueden dejar
  solo las láminas.
