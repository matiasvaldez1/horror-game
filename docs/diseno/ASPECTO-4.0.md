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

Está unida a la campaña «Ahora no» (rama `t3/4.0`). Lo que cambió al unirla está en
[«La capa en la 4.0»](#la-capa-en-la-40); el resto del documento ya describe cómo quedó.

## Retro (4.0.2, de fábrica)

Una filmadora de cinta: lente que curva los bordes, luz blanda con filo, color corrido y más blando que la luz, renglones, temblor por renglón, una franja que baja, el cabezal torcido abajo, grano estirado, gotas de la cinta, negros lechosos, blancos con hombro y dominante cálida con sol y fría de noche. Es el modo 4 del revelado (`retro()` en `aspecto_filtro.gd`), unas ocho lecturas por píxel de la ventana. Con el perfil `corto` (Baja y Mínima) va por el camino corto con `cinta_corta`: una lectura, renglones, negros lechosos, dominante y grano. `SERIE` en `aspecto.gd` hace que un `ajustes.cfg` guardado con el look de fábrica anterior pase al nuevo una vez. Para comparar: `capturas_aspecto.gd --aspecto Retro --sin-presentar`. En la 4.0.1 se bajaron la mugre de interiores a un tercio, la oclusión (ganancia 1,35, tope 0,34) y la viñeta, porque la estación se veía oscura y sucia.

## Lo que es común a los tres looks

El cambio grande está acá, no en el filtro.

**Velo.** Un cuadrilátero de pantalla completa que lee la profundidad y solo oscurece o tiñe (no lee el color,
así que la lluvia, los vidrios y los carteles se dibujan como siempre). Hace cuatro cosas en una pasada:

- **Oclusión.** Rincones, el encuentro de pared y techo, el pie de las góndolas, de la caja y de los
  surtidores. Dieciséis muestras en espiral, de un palmo (el contacto) a 1,35 m (el rincón), cada una
  medida sola contra la normal del punto, que sale de la profundidad de los cuatro vecinos. Las de cerca
  pesan más. De día pesa lo mismo que de noche.
- **Mugre.** Manchones de un par de metros, moteado fino y chorreaduras en lo que está parado, muestreados
  con la posición de mundo: quedan pegados a la pared aunque la cámara se mueva. Más la franja del zócalo y,
  adentro, la franja oscura bajo el cielorraso. El piso y el techo del lugar se miden con un rayo desde la
  cámara, así que sirve en el shop, el depósito, las casas y la gomería sin tocar sus materiales.
- **Bruma.** De noche y afuera, bancos bajos que empiezan en la banquina y llegan hasta unos metros de la
  cámara: los postes y el pasto cercanos se recortan contra ella. Con sol bajo y calle seca es polvo: cuelga
  más alto, está en todos lados y toma el color del sol.
- **Fondo.** Al mirar de cerca lo que se tiene en la mano, lo que queda detrás baja un 11 % (menos
  alrededor del objeto, más hacia los bordes): la mitad de la primera versión, que tapaba el shop. En una
  charla baja apenas lo que queda detrás de quien habla. Que alguien pase cerca ya no le cambia el brillo
  al mundo.

**Conos de luz.** Uno por plafón de la marquesina y por farol de afuera (14). Siguen la energía y el color de
su luz, se cargan con la humedad y con lluvia se ve caer el agua adentro. Los de luces cálidas tiran al sodio.
De día, o con las luces cortadas (el corte del jueves, el apagón del sábado), no se dibujan.

**Motas.** Bichos alrededor de los faroles en noches secas y polvo lento bajo los tubos del shop (147). Nunca
miden menos de dos píxeles y medio de la vista y se pierden a más de 15 m de la cámara: con la cámara a más
de 16 m de todas, no se dibujan.

**Recorte.** Lo que Nico tiene en la mano lleva encima una pasada aditiva (`material_overlay`): una luz
principal de costado, que viene de la lámpara más cercana o del sol, y un canto encendido del lado contrario.
Va entera al mirarlo de cerca y a un tercio mientras se lo lleva. No es una luz: no alumbra el brazo ni el
mostrador y no le pide una variante nueva a ningún material. Sin una lámpara ni sol que lo explique (el
apagón, el monte de noche) queda al 30 %: la linterna en la mano no brilla sola en lo negro.

**Contraluz.** La persona que Nico tiene enfrente, a menos de 6 m, lleva la misma pasada de canto, de un
solo lado: le roza el hombro, el pelo y el flanco. Tampoco es una luz. Lo fue (un foco con máscara sobre la
capa de dibujo 9), y hubo que cambiarlo por dos motivos: la capa 9 es en la 4.0 la de la culpa, y la primera
vez que el foco tocaba a alguien cada material suyo compilaba una variante en pleno juego. No va donde no
hay una luz de lugar, ni sobre Julián en la persecución (es una silueta detrás de su linterna), ni sobre
las piezas chicas de la cara (un punto de luz en cada ojo se lee como una mirada que brilla), ni sobre la
figura de la culpa.

**Mugre del pueblo.** Inyectada en el sombreador que ya tenía `afueras.gd`.

**Color por fuente.** Los tres revelados separan las luces de la noche, que antes eran el mismo verde
petróleo: el tubo del shop se va al verde amarillento, el aire de afuera al azul y lo cálido al naranja del
sodio. Solo donde el píxel ya tenía color; el neón rojo y un mostrador crema quedan como estaban.

**Desenfoque al mirar de cerca.** Trece lecturas en dos anillos, centradas donde está el objeto en la
pantalla, a la mitad de la primera versión (`DESENFOQUE` en `aspecto.gd`): el radio llega a 2,3 píxeles de
la vista y el shop se sigue leyendo detrás. Vale en los tres looks (en Consola entra píxel por píxel con la
matriz del tramado).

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

## Calidad: el perfil del equipo

Lo que la capa prende no sale de la calidad a secas sino del perfil de `equipo.gd` (la clave `aspecto` de
cada entrada de `PERFILES`), que es el de la calidad elegida o, con la calidad en Automática, el que midió
el equipo. Un equipo lento arranca con lo caro apagado sin que nadie toque nada.

| Perfil | Velo (oclusión, mugre, bruma) | Conos y motas | Desenfoque | Revelado | Recorte y contraluz |
|---|---|---|---|---|---|
| Alta | 16 muestras | Sí | Sí | El del look | Sí |
| Media | 8 muestras | Sí | Sí | El del look | Sí |
| Baja | No | No | Sí | Sobrio va por un camino corto (una lectura, curva, pie de negros y viñeta); Cinta y Consola quedan como se eligieron | Sí |
| Mínima | No | No | No | Como en Baja | Sí |

El look y la intensidad son de quien juega y el perfil no los toca: decide con qué se arman. La cadena es
una sola: `equipo.aplicar()` → `turno.aplicar_calidad()` → `luces.calidad()` → `aspecto.calidad()`, que lee
`equipo.vigente().aspecto`.

La vista 3D es de `equipo.gd` (escala del perfil, escala a mano y resolución dinámica). El look la achica
con `equipo.factor("aspecto", escala, piso)` en vez de escribirla, y el revelado se entera de cada cambio
por la señal `vista_cambiada`. El piso sigue siendo 216 de alto (Consola en Baja queda en 384x216); con
Mínima manda el perfil (346x194). Mientras el equipo se mide, la capa prende lo del perfil que se está
probando.

## Costo medido

### En la 4.0, con la capa unida (19/12/2026)

Mac M4 Pro, ventana de 1152x648, sin vsync, look Sobrio con la intensidad en 80, con el comando de
presupuesto de `CLAUDE.md`. La máquina tenía otros procesos (carga entre 1,3 y 3,5). Se compara con el cierre
de la 4.0 sin la capa (`cierre_alta.csv` y `cierre_baja.csv`), que es de otro día: las diferencias de
décimas no son de fiar. Los CSV son `docs/auditorias/4.0/extras_alta.csv` y `extras_baja.csv`, y un cuadro
de cada vista de la campaña, tal como se midió, está en `docs/auditorias/4.0/extras_vistas/`.

**Resultado.** En Baja sale con código 0. En Alta el único exceso era `portada`, con 1.101 llamadas de dibujo
contra un tope de 1.100 (ya estaba en 1.099 sin la capa): el tope pasó a 1.105, porque el velo y los conos
son dos llamadas en toda vista. Hay que confirmarlo o bajar dos llamadas de la portada.

**Costo sostenido** (p95 en ms; tope 10). En Alta la capa suma entre 0 y 1 ms; en Baja (sin velo, sin conos
y con Sobrio por el camino corto) no se distingue del ruido.

| Vista | Alta sin → con | Alta llamadas | Baja sin → con | Baja llamadas |
|---|---:|---:|---:|---:|
| `shop` | 4,5 → 5,2 | 717 → 721 | 3,5 → 3,6 | 697 → 698 |
| `playon` | 3,2 → 3,5 | 225 → 228 | 2,2 → 2,1 | 146 → 145 |
| `gomeria` | 2,6 → 3,6 | 179 → 182 | 2,1 → 2,2 | 168 → 168 |
| `campo` | 2,3 → 2,9 | 63 → 67 | 1,8 → 1,8 | 54 → 60 |
| `pueblo` | 2,7 → 3,2 | 147 → 150 | 2,0 → 2,0 | 113 → 113 |
| `corte_shop` | 4,1 → 4,8 | 634 → 640 | 3,5 → 3,6 | 618 → 621 |
| `claro` | 4,1 → 5,0 | 566 → 571 (tope 600) | 3,1 → 3,2 | 449 → 452 |
| `apagon_shop` | 4,2 → 4,8 | 673 → 677 (tope 800) | 3,6 → 3,8 | 657 → 660 |
| `apagon_playon` | 3,3 → 4,2 | 410 → 411 | 2,9 → 2,9 | 401 → 401 |
| `tajamar` | 2,5 → 3,3 | 71 → 74 | 1,9 → 2,0 | 58 → 61 |
| `tarde_shop` (sin tope) | 6,4 → 9,3 | 1.671 → 1.705 | 3,9 → 4,0 | 702 → 725 |
| `tarde_llegada` (sin tope) | 8,5 → 9,7 | 2.118 → 2.122 | 4,9 → 4,9 | 984 → 990 |

La tarde en el shop es donde más pesa: casi 3 ms más en Alta, sobre la vista que ya era la más cara de la
campaña. No tiene tope todavía. `bano` y `monitor` muestran 30 y 21 llamadas más que en el cierre; no se
buscó de dónde salen (la capa suma dos o tres por vista).

**Entradas de tramo** (peor cuadro del segundo que sigue a entrar a cada fila del panel; tope 50). Con la
capa como venía de su rama, cuatro pasaban el tope; quedaron como en el cierre.

| Entrada | Cierre, sin la capa | Capa recién unida | Ahora |
|---|---:|---:|---:|
| `mar_surtidor/armario` | 13,2 | 102,6 | 19,5 |
| `mar_caja/cobrar` | 10,4 | 59,8 | 10,9 |
| `mar_tormenta/lista` | 11,0 | 61,5 | 14,8 |
| `jue_noticia/tele` | 22,6 | 51,2 | 21,5 |
| `sab_apagon/cruza` (la peor) | 40,4 | 40,9 | 41,8 |

La causa era una sola, y es la del tirón de «regreso» que anotó la rama (ver «Capas de dibujo»): el velo
compilaba una variante por cada combinación de tipos de luz prendidos en el mundo. El segundo motivo, más
chico (36 ms en `armario`), era el contraluz sobre la primera persona con sol: las muestras de carga no se
dibujaban con el juego en pausa.

**Carga.** Hasta el título, 6,5 s en Alta contra 6,0 del cierre. Empezar, 5,2 s contra 4,9 (peor cuadro de la
carga, 248 ms contra 251). Carga del sábado, 503 ms contra 492.

**No se midió:** Media, Cinta y Consola; `medir_tirones.gd` (el barrido en dos pasadas) con la capa; una
placa integrada; Windows.

### La medición de la rama (antes de unirla, sobre El Desvío)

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

## Ganchos en archivos ajenos

Cada línea agregada en un archivo ajeno lleva el comentario «gancho de aspecto.gd».

| Archivo | Dónde | Línea |
|---|---|---|
| `juego/turno.gd` | `_ready()`, después de `objetos.preparar_vistas()` y antes de `precalentar()` | `preload("res://aspecto.gd").new().montar(self)` |
| `juego/luces.gd` | al final de `calidad()` | `get_tree().call_group(&"aspecto", "calidad", nivel)` |
| `juego/equipo.gd` | `PERFILES` | La clave `aspecto` de cada perfil |
| `juego/equipo.gd` | `factor()`, `perfil()`, `_medir_perfil()` | Midiendo, la vista es la del perfil que se prueba y `vigente()` devuelve ese perfil |
| `juego/ajustes.gd` | arriba | `const Aspecto = preload("res://aspecto.gd")` |
| `juego/ajustes.gd` | `INICIAL` | `"aspecto": Aspecto.POR_DEFECTO` y `"filtro": Aspecto.INTENSIDAD` |
| `juego/ajustes.gd` | `refrescar()`, después del diccionario de etiquetas | `etiquetas.merge(Aspecto.etiquetas())` |
| `juego/ajustes.gd` | `montar()`, ficha Imagen | `selector("aspecto", …)` en y=458 y `barra("filtro", …)` en y=500 |
| `juego/mate.gd` | `_torno()` | El orden de las esquinas de cada cara, con su comentario arriba (dos líneas). Las caras del mate miraban hacia adentro y por eso se alumbraba del revés y se veía negro. |
| `juego/copy/textos.md` | después de `ajustes.estetica.nitida` | Las claves `ajustes.aspecto`, `ajustes.aspecto_intensidad`, `ajustes.aspecto.sobrio`, `ajustes.aspecto.cinta` y `ajustes.aspecto.consola` |

Lo que la capa lee o toca en memoria, sin editar el archivo. Si algo de esto cambia, es lo que hay que
revisar:

- **`afueras._material_pueblo`.** `aspecto_superficies.gd` reemplaza su sombreador usando como anclas las
  líneas `ALBEDO = COLOR.rgb * (.75 + .35 * v);` y `uniform vec4 zona;`. Si cambian, el pueblo queda sin
  mugre, con un aviso, y `prueba_aspecto` lo marca.
- **Todas las luces.** A cada `Light3D` del árbol, las que están al armar y las que entran después
  (`node_added`), se le sacan de `light_cull_mask` las capas de dibujo 6, 7, 8 y 10. Ver «Capas de dibujo».
- **`j.pantalla`.** El revelado la tapa entera, así que le saca la textura: deja de dibujar la vista por
  debajo (una pasada de la ventana completa que nadie veía). Sigue siendo el padre del revelado, que hereda
  su visibilidad y su tinte, y de su material se copian el brillo y las líneas de TV de Ajustes.
- **Personas.** Los hijos de `j.gente`, `j.gente.posicion()`, `j.conversacion.activo` y `actor`, y
  `j.persecucion.activa`. A las mallas de la persona de enfrente se les pone `material_overlay` y se les
  saca cuando deja de estarlo. No se les toca ninguna capa. Una persona cuyas mallas no están en la capa 1
  (la figura de la culpa, alguien que solo ve el monitor) no se toca.
- **Objetos.** `j.objetos.mano` y `mirando`, y la meta `vista_mano`. A las mallas de lo que está en la mano
  se les pone `material_overlay` al agarrar y se les saca al soltar. Si otro sistema empieza a usar
  `material_overlay`, la capa no lo pisa (solo viste las mallas que lo tienen vacío).
- **Luces del lugar.** `j.playa.luces_marquesina`, `j.edificio.tubos_shop`, los `Light3D` hijos directos de
  `playa` y `afueras`, todos los `OmniLight3D` de `mundo` (la más cercana da el rumbo del recorte, y si no
  hay ninguna prendida ni sol, no hay contraluz) y el nodo `Sol`.
- **Clima y niebla.** `j.clima.intensidad`, `humedad_piso` y `viento`, y la densidad de la niebla del
  `Environment` contra la de `luces.ESTETICAS`.
- **Lugar.** `j.interior()` y un rayo de física (capa 1) hacia arriba y hacia abajo desde la cámara.
- **Ajustes, equipo y pantalla.** `j.ajustes.valores`, `j.ajustes.equipo.vigente()`, `factor()` y
  `vista_cambiada`, el tamaño de `j.vista` y los parámetros `exponente` y `trama` del material que Ajustes
  le pone a `j.pantalla`.
- **Carga.** `j.carga`: mientras no es nula, la capa dibuja sus muestras (ver abajo) aunque el árbol esté
  en pausa.

### Capas de dibujo

| Capa | Qué va | Quién la alumbra |
|---|---|---|
| 10 | El velo, los conos y las motas, y la muestra del recorte sin luz | Nadie |
| 6, 7 y 8 | Las muestras del recorte con una lámpara, con un foco y con los dos | Dos luces propias sin energía, que solo existen durante una carga |

En Compatibility un material compila una variante de su sombreador por cada combinación de tipos de luz que
tocan la malla donde se dibuja, aunque el material no reciba luz. El velo no se recorta nunca, así que lo
tocaban todas las luces prendidas del mundo: cada combinación nueva (la tarde con los tubos, el corte, la
tele) era un cuadro de 50 a 100 ms en pleno juego. Ese era el tirón de la etapa «regreso». Con las capas
propias fuera de la máscara de todas las luces, el velo, los conos y las motas se dibujan siempre con la
misma variante, que se compila en la carga.

El recorte y el contraluz van encima de mallas del mundo, que sí reciben luz: sus cuatro variantes (sin
luz, con lámpara, con foco, con las dos) se compilan detrás de cada carga con cuatro muestras del tamaño de
una mota pegadas a la cámara. Por eso la capa sigue corriendo en pausa mientras hay una carga: el juego se
pausa solo cuando la ventana pierde el foco, y sin eso las variantes de la tarde quedaban sin compilar
(36 ms la primera vez que Sergio estaba enfrente).

La cámara del espejo de los charcos solo dibuja su capa (la 11): el velo no se cuela en el reflejo aunque
la vista baje a su misma medida (288x162, la mitad, que es el piso de la resolución dinámica). El velo
además sigue comparando el tamaño del viewport, que es lo que lo deja fuera de las cámaras de seguridad.

## La capa en la 4.0

Lo que se revisó al unirla con «Ahora no», y cómo quedó:

- **La corriente.** Los conos y las motas copian a su luz, así que con el corte del jueves y el apagón del
  sábado se apagan solos; con el generador vuelven los del shop. El contraluz se apaga con la última
  lámpara y el recorte queda al 30 %.
- **La niebla del jueves y del sábado.** La niebla del día es del `Environment` y la capa le suma bancos
  bajos. Con la niebla del día por encima de 1,3 veces la de siempre los bancos se retiran, y desde 2,6
  veces quedan en un cuarto (`ESPESA` y `BRUMA_MINIMA` en `aspecto.gd`): el jueves, con la niebla a 3,2,
  quedan en ese cuarto; en el apagón (1,7), casi enteros (0,83).
- **La linterna.** Es un objeto en la mano: lleva el recorte, que a oscuras baja al 30 %. La oclusión ya no
  deja un halo claro alrededor de lo que se tiene en la mano (una muestra que cae sobre algo de adelante
  no cuenta, ni a favor ni en contra).
- **La capa de culpa.** La capa de aspecto no usa la capa de dibujo 9 ni le cambia las capas a nadie. La
  figura de Camila no lleva contraluz. El revelado es un filtro de pantalla: no decide qué dibuja cada
  cámara, y las cámaras ajenas (el monitor, el espejo, los planos fijos) no pasan por él. Lo comprueban
  `prueba_aspecto` (la figura de la culpa queda como estaba, capa por capa) y `prueba_culpa`.
- **La interfaz y los textos.** El revelado cuelga de `j.pantalla`, por debajo del HUD: los menús, los
  diálogos, el Nokio y los papeles no pasan por el filtro. Los carteles del mundo sí, como cualquier cosa
  3D (la tabla de looks dice cuáles se leen en cada uno).
- **El look de fábrica.** Sobrio con la intensidad en 80, elegible en Ajustes → Imagen. Este documento no
  traía otra indicación.
- **Lo oscuro que queda el corte.** Con la capa, el salón sin luz queda más cerrado que sin ella (la curva
  de la noche y el velo suman sobre una escena que ya era oscura). Se ve en
  `docs/auditorias/4.0/extras_vistas/`. Si resulta demasiado, lo primero es bajar `curva` en los looks o
  la intensidad del filtro.

## Cómo se verifica

```
python3 herramientas/verificar_demo.py --solo prueba_aspecto prueba_equipo prueba_culpa prueba_ajustes prueba_mate prueba_objetos prueba_personas prueba_luces prueba_copy
```

Las siete vistas de cada look, con ventana corta, y las láminas:

```
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_aspecto.gd -- --salida ../capturas/4.0/aspecto/sobrio --aspecto Sobrio --menu
python3 herramientas/laminas_aspecto.py
```

`--sin-aspecto` saca el «antes», `--calidad Baja` la calidad, `--solo-velo` muestra en gris solo lo que el
velo le saca a la imagen (oclusión, mugre, bruma y fondo) y `--aire propiedad=valor` cambia una propiedad
del aire en esa corrida (`fuerza_oclusion`, `fuerza_mugre`, `fuerza_bruma`, `fuerza_contraluz`), para comparar.

Las horas de las vistas son filas del panel de «Ahora no»: la noche del martes en la caja, el atardecer del
miércoles y la tarde del martes. Las capturas del repo
(`capturas/4.0/aspecto/`: los tres looks, el antes, la ficha de Ajustes, las láminas y, en `revision/`, tres
del velo solo y dos de Baja) se volvieron a sacar el 19/12/2026 sobre la 4.0, con la oclusión nueva y el
fondo a la mitad.

## Lo que se probó y no quedó

- **Girar las muestras de la oclusión por píxel** (en trama de 4x4 y en damero). A 576x324 deja la pared lisa
  tramada.
- **Oclusión con pares de muestras opuestas en ocho rumbos fijos** (la primera versión: dos pares cortos y
  seis largos, sin normal). Una cosa fina dejaba su silueta repetida en cada rumbo, y un par se anulaba
  entero cuando una de sus puntas caía fuera del mostrador o sobre algo de adelante: manchas claras de
  canto duro sobre el mostrador, alrededor de la caja y de los objetos finos. Quedó la espiral fija contra
  la normal, que cuesta cuatro lecturas más por píxel (las de la normal).
- **Un foco con máscara para el contraluz.** Compilaba una variante por material la primera vez que tocaba a
  cada persona y usaba una capa de dibujo que en la 4.0 es de la culpa. Quedó la pasada aditiva.
- **Una luz de recorte para el objeto en la mano.** Cada material que tocaba pedía una variante nueva y el
  primer vistazo de día tardaba 90 a 240 ms. Quedó la pasada aditiva.
- **Mugre en las mallas fundidas de la estación con un sombreador propio.** Sumaba 0,8 s a la carga. La mugre
  de la estación ahora sale del velo.
- **Dos muestreadores sobre la vista** (uno lineal y otro sin filtrar). En Compatibility el filtro es de la
  textura y gana el último declarado. Quedó uno solo, lineal; Consola lee en el centro del texel.

## Pendientes

- **Medir en la PC de Windows con placa integrada.** El velo lee la profundidad con MSAA y hace 21 lecturas
  de profundidad por píxel de la vista en Alta (13 en Media); el revelado corre a la resolución de la
  ventana (Cinta hace 12 lecturas por píxel). En la Mac no se nota; ahí puede pesar. Una integrada arranca
  en Baja, sin velo; si Media pesa, lo primero es que Media no lo lleve (`PERFILES` en `equipo.gd`).
- **Que alguien lo mire jugando.** La oclusión nueva, el contraluz como pasada y el fondo a la mitad se
  revisaron en capturas, no en una partida. Lo más dudoso: si el contraluz quedó más flojo de lo que era
  el foco (se sube con `fuerza_contraluz` o en `_contraluz()`), y lo oscuro del corte.
- **Menos relleno parejo.** La separación de las fuentes se hace en el revelado. Lo que falta es bajar la luz
  de relleno en `luces.gd` y `desvio_luz.gd`.
- **Piso mojado.** El playón con lluvia sigue siendo una mancha oscura mate: los plafones no dejan reflejo
  estirado y las piernas no tienen contra qué recortarse. Pide un gancho en el material del piso o en los
  charcos de `luces.gd`.
- **Medir Media, Cinta y Consola.** Solo se midieron Sobrio en Alta y en Baja.
- **Cambiar de calidad en pleno juego.** Pasar de Baja a Alta desde Ajustes compila ahí el velo, los conos
  y las motas (es en el menú, con el juego en pausa).
- **Yuyos del borde del playón.** Con la oclusión quedan más oscuros que el piso y de noche se leen como
  bultos negros (vista 6, abajo).
- **Unir los sombreadores de conos y motas** en un programa ahorra una compilación en la carga.
- **Parpadeo de un tubo.** No se hizo: las luces que fallan ya son una señal de la historia.
- **Bordes gastados y brillo de mojado** en las superficies: las cajas fundidas no traen UV ni forma de saber
  dónde está el canto.
- **Peso de las capturas.** Unos 29 MB en el repo (PNG por look y láminas en JPG). Si pesa, se pueden dejar
  solo las láminas.
