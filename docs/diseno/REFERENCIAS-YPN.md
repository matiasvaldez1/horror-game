# Referencias YPN

Notas para remodelar la estación como una YPF de 2006 sin usar la marca real. La marca de la parodia es **YPN, Yacimientos Petrolíferos Nacionales**, y la tienda es **LLENO** (por *Full*).

## Qué dicen las fuentes

- **Logo e imagen por época.** En 1998, con Repsol como accionista mayoritario, el logo pasó a ser un híbrido de las dos marcas. Después volvió a usarse sola la sigla YPF en un azul más oscuro, de palo seco, con el ocre del accionista. Hacia 2007-2008 la letra ganó cuerpo y quedó sobre un rectángulo azul oscuro, sin el ocre. En 2012 se sumó la bandera en el ángulo superior izquierdo. Fuente: [Surtidores, historia de los cambios de imagen de YPF](https://surtidores.com.ar/la-historia-detras-de-los-cambios-de-imagen-de-ypf-a-lo-largo-de-los-anos/).
- **2006, época Repsol YPF.** En las estaciones se veía el logo YPF, mientras camiones y tanques llevaban el rojo y naranja de Repsol. En septiembre de 2008 la empresa dejó de usar la palabra Repsol y volvió al azul y blanco. Fuente: [Infobae, 6/9/2008](https://www.infobae.com/2008/09/06/401890-ypf-cambio-su-imagen-ser-mas-argentina/).
- **Logo de 1998 a 2008.** Tenía dos franjas: una fina amarilla y una gruesa azul oscuro, que muchas veces se omitían. Fuente: [1000logos, YPF](https://1000logos.net/ypf-logo). El logo de 1994-2007 está en [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:YPF_logo_a%C3%B1os_90.svg).
- **Tiendas Full.** Nacieron en 2002 dentro de las estaciones. Fuente: [BAE Negocios, nueva imagen 2021](https://www.baenegocios.com/economia/YPF-lanzo-su-nueva-imagen-para-las-estaciones-de-servicio-20210413-0117.html).
- **Hoy.** La "Estación del Futuro" (2021) tiene cartelería digital, más vidrio y el azul corporativo como protagonista. Fuente: [El Cronista](https://www.cronista.com/brand-strategy/estacion-del-futuro-el-nuevo-concepto-de-ypf-que-cambia-las-estaciones-de-servicio).
- **ServiCompras.** Aparecía en las pautas de calidad de la red junto con las de estaciones. Fuente: [IAPG, congreso de calidad](https://biblioteca.iapg.org.ar/ArchivosAdjuntos/CongresodeCalidad/070.pdf).

Las fuentes describen el logo y los cambios de marca, pero no las piezas físicas. Las proporciones de la marquesina, el tótem y los surtidores salen del recuerdo de estaciones de ruta de esos años y conviene contrastarlas con fotos de época.

## Qué define el aspecto (2006 contra hoy)

| Pieza | 2006 (lo que usamos) | Hoy |
|---|---|---|
| Marquesina | Frente alto (casi 1 m), blanco y retroiluminado, con filete amarillo fino y banda azul oscuro abajo. Isologo en caja azul en el centro de cada cara. Cielorraso de chapa blanca con plafones cuadrados embutidos. | Frente azul pleno, bandera arriba a la izquierda del logo, led lineal. |
| Columnas | Revestidas en blanco o gris claro, zócalo azul y caja con el número de isla. | Revestimiento azul y gráfica de producto. |
| Islas | Cordón alto pintado, narices a rayas negras y amarillas, defensas amarillas. | Similar, con más acero inoxidable. |
| Surtidores | Gabinete blanco (Wayne o Gilbarco de esos años), cabezal azul con el logo, visor de cristal líquido verdoso con siete segmentos (importe, litros, precio) y faja de color por producto. | Pantallas digitales y cabezal con el logo nuevo. |
| Tótem | Pilar alto, cabezal blanco con el isologo, paneles azules y precios en led rojo sobre negro, la tienda abajo. | Pantalla led completa. |
| Tienda | Cenefa blanca con el nombre en azul, zócalo azul bajo los vidrios. Full era la tienda de conveniencia. | Full con fachada de madera y vidrio, café. |
| Letras | Palo seco condensada y gruesa, en mayúsculas. | Tipografía corporativa propia. |

## Cómo quedó en el juego

- Azul `#17377f`, blanco `#e3e6e3` y amarillo `#f0b21e`, en `playa.gd` y en `edificio.gd` (`AZUL_YPN`, `BLANCO_YPN`, `AMARILLO_YPN`).
- Isologo: caja azul con borde blanco, sigla YPN en blanco y filete amarillo abajo (`_logo` en `playa.gd`).
- Letras: Oswald para los carteles, DSEG7 Classic para los visores y Caveat para lo escrito a mano.

## Carteles de afuera y de los locales chicos

Los pinta `herramientas/carteles.py` en un solo atlas (`juego/texturas/carteles.png`, VRAM comprimido con mipmaps) y escribe la tabla `juego/carteles.gd`. Cada cartel tiene su estilo, según quién lo hizo:

| Estilo | Para qué | Ejemplos |
|---|---|---|
| `chapa_pintada` | Letrista de ruta: fondo a pincel, letra con sombra, filete, óxido y chorreado de los bulones. | Gomería El Cruce |
| `pared_pintada` | Pintura directo sobre el revoque, recortada por alfa y descascarada. | Parches · Cámaras · Balanceo |
| `carton` | Cartón con fibrón colgado de alambre. | Cerrado, guardia en el shop |
| `esmaltada` | Chapa enlozada con saltaduras que dejan ver el hierro. | Balansur 86, riesgo eléctrico |
| `vinilo` / `caja_luz` | Vinilo de la red YPN sobre acrílico, retroiluminado o apagado y roto. | Baños, Depósito, Salida, Descanso |
| `estencil` | Aerosol con plantilla: puentes, rocío y gotas. | Servicio, Envases, Municipalidad, bocas de tanques |
| `vial` | Placa reflectiva verde de la vialidad (parodia), con perdigones. | RN 8 · km 662 |
| `pizarra`, `papel` | Tiza y papel impreso envejecido. | Precios de Tito, almanaque, fixture, planilla de tanques |

En el juego: `g.letrero(padre, "id", pos, yaw)` pone el plano (los textos salen del guion por la meta `leyenda`); `g.bastidor`, `g.poste` y `g.mensula` arman el marco, el poste o la ménsula. Para sumar uno, ver el encabezado de la herramienta.
