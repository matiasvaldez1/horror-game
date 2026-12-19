# Optimización de la 4.0: dónde se va el cuadro y qué se hizo

Auditoría de rendimiento de «Ahora no» sobre la rama de integración `t3/4.0` (`c2ad36a`, el «antes») y lo que cambió en `t3/4.0-perf-optimizar` (el «después»). Se perfiló la campaña entera en Alta, Media y Baja: los 24 tramos (las 81 filas del panel), la persecución, el apagón con linternas, la niebla, la lluvia, la bici de noche, el pueblo con animales y vecinos y la capa de aspecto prendida. Todo está medido antes y después con los mismos guiones; los CSV están en [rendimiento/](rendimiento/).

## Lo que hay que saber

1. **Lo que más pesaba era dibujar, y dentro de dibujar, la tarde.** Todos los días empiezan con el sol y sus sombras: el salón desde la caja costaba 1.700 llamadas de dibujo y la llegada 2.126, contra 721 del mismo salón de noche. Casi mil llamadas eran de las sombras: el mapa del sol, el mapa del foco de la caja redibujado en cada cuadro (Sergio se mueve adentro de su alcance) y la segunda pasada de cada objeto al que le llegan las dos luces con sombra.
2. **Se fundieron las piezas quietas** ([taller.gd](../../../juego/taller.gd), `fundir_todo`): 454 piezas lisas que habían quedado sueltas después del fundido por sistema pasaron a 113 mallas. Cada pieza era una llamada en la pasada visible, otra en cada mapa de sombras y otra por la segunda luz con sombra. Resultado en Alta, **sin cambiar la imagen** (comparación píxel a píxel más abajo): `portada` 1.101 → 788, `shop` 721 → 592, `tarde_shop` 1.700 → 1.307, `tarde_llegada` 2.126 → 1.594. Al entrar a una fila del panel, 723 → 578 llamadas de media (−20 %).
3. **Media proyecta una sola sombra a la vez.** Mientras el sol proyecta, el foco de la caja no (de noche sí, como siempre). La tarde en Media: `tarde_shop` 1.695 → 922 llamadas y 6,31 → 4,16 ms de cuadro medio; `tarde_llegada` 2.121 → 1.195 y 8,29 → 4,98 ms. Alta sigue con las dos sombras: así se diseñó.
4. **Baja y Mínima cortan lo chico de adentro a lo lejos** (15 y 13,5 m; adentro del salón nada queda a más de 13). Mirando la estación desde afuera, Baja ahora sí alivia: `portada` 1.090 → 617 llamadas y 3,59 → 2,59 ms. Antes, pasar de Alta a Baja en la portada ahorraba 11 llamadas de 1.101.
5. **Los scripts no eran el problema y casi no cambiaron**: 563 → 548 µs por cuadro a 60 cuadros por segundo, de media sobre 30 situaciones (−3 %), contra entre 1.000 y 5.200 µs de dibujo en CPU. Son 65 funciones por cuadro; once concentran dos tercios y las dos primeras (la animación de la gente y la del perro) no se pueden bajar sin cambiar cómo se ven. Se sacó lo que era desperdicio puro y se dejó escrito qué podría ir por evento.
6. **No hay sombreador nuevo que compile en pleno juego.** La peor entrada a un tramo sigue siendo `sab_apagon/cruza`: 40,7 → 40,1 ms en Alta y 42,9 → 44,3 en Baja (tope 50). Midiendo apareció un tirón que ya existía y estaba tapado: si la carga agarraba a Nico lejos de la estación, el precalentado recorría el salón con todo lo de adentro oculto. Arreglado.
7. **Sin fugas.** 45 minutos de juego simulados: la memoria estática crece 0,1 % (igual que antes), ningún nodo huérfano. Ningún cuerpo rígido queda despierto en ninguna de las 30 situaciones.
8. **La carga no cambió**: 6,5 s hasta el título en Alta antes y después (tres corridas de cada lado, entre 6,50 y 6,57 s las seis). De esos, 1,6 s son armar el mundo y 5 s compilar sombreadores detrás de la barra. El fundido cuesta 52 ms.

Nada de esto se midió en Windows ni en un equipo modesto: la única máquina es la Mac de desarrollo, donde el cuadro más caro de toda la campaña dura 7,0 ms. Las llamadas de dibujo no dependen de la máquina; los milisegundos sí. Lo que la Mac no puede decir está en «Lo que queda».

## Condiciones

Mac M4 Pro (12 núcleos, 24 GB), Godot 4.6.3, Compatibility (OpenGL 4.1 sobre Metal), ventana de 1152 × 648 a la vista y al frente, sin vsync, audio simulado, `caffeinate -d`. **Enchufada y sin bajo consumo** (`pmset`: «AC Power», `powermode 0`) durante toda la sesión, el 19 de diciembre de 2026.

- Hay otros paquetes de la 4.0 trabajando en la misma máquina. Al empezar cada corrida no había otro Godot abierto y la carga estaba entre 1,4 y 3; no se controló durante. La corrida de «antes» en Media salió contaminada en sus cargas (Empezar tardó 9,9 s en vez de 5 y cuatro entradas de tramo pasaron los 50 ms): sus llamadas de dibujo valen y sus tiempos de vista también (se midieron después, con la máquina ya libre), pero sus tirones no se comparan.
- El «después» de las tres calidades se midió tres veces, con el código de tres commits seguidos; las tablas llevan la última, que es la del código final. Las llamadas de dibujo se repiten (lo que se mueve es lo que pase por la ruta o por el monitor: hasta 12 en Alta y 34 en Media). Los tiempos de vista se repiten dentro de 0,3 ms en Media y de 0,1 ms en Baja; en Alta, `tarde_shop` dio 5,47, 5,08 y 5,97 ms de cuadro medio (6,35 antes), así que ahí una sola corrida vale ±0,5 ms.
- El «antes» es una corrida por calidad. Las diferencias de menos de 0,3 ms entre antes y después son ruido (ver `campo`, `pueblo` y `tajamar`, donde no cambió nada).

## 1. Llamadas de dibujo por vista

`medir_rendimiento.gd --presupuesto [--calidad …]`. Las diez de arriba son de Explorar, de noche; las de abajo, de la campaña, cada una sobre su tramo y con las linternas que le tocan.

| Vista | Alta antes | Alta después | | Media antes | Media después | | Baja antes | Baja después | |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `portada` | 1.101 | 788 | −28 % | 1.095 | 782 | −29 % | 1.090 | 617 | −43 % |
| `shop` | 721 | 592 | −18 % | 714 | 586 | −18 % | 697 | 567 | −19 % |
| `gondolas` | 387 | 344 | −11 % | 385 | 342 | −11 % | 376 | 332 | −12 % |
| `playon` | 228 | 216 | −5 % | 152 | 146 | −4 % | 145 | 138 | −5 % |
| `deposito` | 297 | 272 | −8 % | 236 | 211 | −11 % | 183 | 157 | −14 % |
| `bano` | 703 | 531 | −25 % | 703 | 550 | −22 % | 715 | 512 | −28 % |
| `gomeria` | 182 | 135 | −26 % | 176 | 130 | −27 % | 169 | 121 | −28 % |
| `campo` | 76 | 64 | −16 % | 61 | 61 | +0 % | 55 | 62 | +13 % |
| `pueblo` | 150 | 150 | +0 % | 130 | 130 | +0 % | 113 | 113 | +0 % |
| `monitor` | 663 | 518 | −22 % | 632 | 508 | −20 % | 547 | 477 | −13 % |
| `tarde_shop` | 1.700 | 1.307 | −23 % | 1.695 | 922 | −46 % | 724 | 602 | −17 % |
| `tarde_llegada` | 2.126 | 1.594 | −25 % | 2.121 | 1.195 | −44 % | 989 | 770 | −22 % |
| `niebla_playon` | 231 | 219 | −5 % | 166 | 159 | −4 % | 159 | 152 | −5 % |
| `corte_shop` | 640 | 518 | −19 % | 635 | 513 | −19 % | 621 | 498 | −20 % |
| `generador` | 81 | 62 | −23 % | 81 | 62 | −23 % | 77 | 58 | −25 % |
| `sendero` | 108 | 106 | −2 % | 106 | 104 | −2 % | 99 | 97 | −2 % |
| `claro` | 572 | 512 | −10 % | 565 | 505 | −11 % | 452 | 393 | −13 % |
| `apagon_shop` | 677 | 555 | −18 % | 672 | 550 | −18 % | 660 | 536 | −19 % |
| `apagon_playon` | 411 | 389 | −5 % | 408 | 387 | −5 % | 401 | 379 | −5 % |
| `apagon_deposito` | 365 | 336 | −8 % | 309 | 282 | −9 % | 246 | 218 | −11 % |
| `tajamar` | 74 | 73 | −1 % | 72 | 69 | −4 % | 61 | 59 | −4 % |

`campo` se mueve sola entre corridas (lo que pase por la ruta). `pueblo`, `sendero` y `tajamar` no tienen nada que fundir: ya eran MultiMesh y mallas por sector.

### Tiempo de cuadro

**Alta**

| Vista | Cuadro medio antes (ms) | después | | p95 antes | después | Dibujo en CPU antes | después | |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `portada` | 4,34 | 3,85 | −11 % | 4,99 | 4,48 | 3,02 | 2,56 | −16 % |
| `shop` | 3,80 | 3,57 | −6 % | 5,11 | 4,86 | 2,33 | 2,16 | −7 % |
| `gondolas` | 2,75 | 2,69 | −2 % | 3,56 | 3,61 | 1,70 | 1,64 | −4 % |
| `playon` | 2,48 | 2,43 | −2 % | 3,05 | 2,98 | 1,22 | 1,21 | −1 % |
| `deposito` | 2,55 | 2,53 | −1 % | 3,17 | 3,14 | 1,38 | 1,38 | +0 % |
| `bano` | 3,91 | 3,58 | −9 % | 5,20 | 4,80 | 2,49 | 2,21 | −11 % |
| `gomeria` | 2,38 | 2,22 | −7 % | 3,46 | 3,24 | 1,23 | 1,17 | −4 % |
| `campo` | 1,98 | 1,99 | +1 % | 2,78 | 2,83 | 1,05 | 1,04 | −2 % |
| `pueblo` | 2,27 | 2,36 | +4 % | 3,21 | 3,25 | 1,14 | 1,17 | +3 % |
| `monitor` | 3,50 | 3,24 | −7 % | 4,78 | 4,54 | 2,26 | 2,09 | −7 % |
| `tarde_shop` | 6,35 | 5,97 | −6 % | 8,94 | 8,31 | 4,02 | 3,58 | −11 % |
| `tarde_llegada` | 8,09 | 7,02 | −13 % | 9,73 | 9,22 | 5,18 | 4,45 | −14 % |
| `niebla_playon` | 2,53 | 2,51 | −1 % | 3,12 | 3,05 | 1,23 | 1,25 | +1 % |
| `corte_shop` | 3,58 | 3,56 | −1 % | 4,71 | 4,73 | 2,18 | 2,08 | −5 % |
| `generador` | 1,95 | 1,86 | −4 % | 2,87 | 2,68 | 1,05 | 0,99 | −5 % |
| `sendero` | 2,02 | 1,94 | −4 % | 2,52 | 2,40 | 1,09 | 1,06 | −3 % |
| `claro` | 3,77 | 3,60 | −5 % | 4,99 | 4,86 | 2,19 | 2,09 | −5 % |
| `apagon_shop` | 3,70 | 3,58 | −3 % | 4,89 | 4,69 | 2,24 | 2,12 | −5 % |
| `apagon_playon` | 3,06 | 3,22 | +5 % | 4,08 | 4,09 | 1,68 | 1,69 | +0 % |
| `apagon_deposito` | 2,84 | 2,76 | −3 % | 3,45 | 3,50 | 1,52 | 1,54 | +1 % |
| `tajamar` | 2,11 | 2,16 | +3 % | 3,26 | 3,28 | 1,00 | 1,04 | +4 % |

**Media**

| Vista | Cuadro medio antes (ms) | después | | p95 antes | después | Dibujo en CPU antes | después | |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `portada` | 4,41 | 4,07 | −8 % | 5,35 | 5,15 | 3,04 | 2,63 | −14 % |
| `shop` | 3,75 | 3,60 | −4 % | 4,89 | 4,65 | 2,32 | 2,11 | −9 % |
| `gondolas` | 2,72 | 2,59 | −5 % | 3,69 | 3,25 | 1,68 | 1,61 | −4 % |
| `playon` | 2,34 | 2,26 | −3 % | 3,42 | 3,18 | 1,20 | 1,15 | −5 % |
| `deposito` | 2,35 | 2,26 | −4 % | 3,15 | 2,81 | 1,30 | 1,24 | −5 % |
| `bano` | 3,79 | 3,65 | −4 % | 4,91 | 4,65 | 2,46 | 2,18 | −11 % |
| `gomeria` | 2,29 | 2,16 | −6 % | 3,18 | 3,00 | 1,19 | 1,14 | −4 % |
| `campo` | 2,01 | 2,04 | +1 % | 2,77 | 2,85 | 0,99 | 0,99 | +0 % |
| `pueblo` | 2,30 | 2,36 | +3 % | 3,19 | 3,30 | 1,08 | 1,10 | +2 % |
| `monitor` | 3,39 | 3,11 | −8 % | 4,53 | 4,07 | 2,27 | 2,06 | −9 % |
| `tarde_shop` | 6,31 | 4,16 | −34 % | 8,68 | 5,22 | 4,00 | 2,69 | −33 % |
| `tarde_llegada` | 8,29 | 4,98 | −40 % | 9,55 | 6,02 | 5,13 | 3,35 | −35 % |
| `niebla_playon` | 2,40 | 2,36 | −2 % | 3,41 | 3,36 | 1,18 | 1,17 | −1 % |
| `corte_shop` | 3,62 | 3,52 | −3 % | 4,52 | 4,31 | 2,15 | 1,96 | −9 % |
| `generador` | 2,03 | 1,98 | −2 % | 2,90 | 2,78 | 1,01 | 0,98 | −4 % |
| `sendero` | 2,16 | 2,07 | −4 % | 3,03 | 2,88 | 1,06 | 1,05 | −1 % |
| `claro` | 3,69 | 3,65 | −1 % | 4,75 | 4,61 | 2,09 | 2,04 | −2 % |
| `apagon_shop` | 3,69 | 3,55 | −4 % | 4,56 | 4,45 | 2,19 | 2,07 | −6 % |
| `apagon_playon` | 2,96 | 2,95 | +0 % | 3,82 | 3,73 | 1,67 | 1,61 | −4 % |
| `apagon_deposito` | 2,88 | 2,89 | +0 % | 3,96 | 4,01 | 1,50 | 1,47 | −2 % |
| `tajamar` | 2,18 | 2,16 | −1 % | 3,17 | 3,14 | 1,01 | 1,02 | +1 % |

**Baja**

| Vista | Cuadro medio antes (ms) | después | | p95 antes | después | Dibujo en CPU antes | después | |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `portada` | 3,59 | 2,59 | −28 % | 4,39 | 3,39 | 2,09 | 1,42 | −32 % |
| `shop` | 2,73 | 2,56 | −6 % | 3,58 | 3,41 | 1,55 | 1,41 | −9 % |
| `gondolas` | 2,10 | 2,02 | −4 % | 2,92 | 2,85 | 1,03 | 0,99 | −4 % |
| `playon` | 1,47 | 1,44 | −2 % | 2,14 | 2,07 | 0,58 | 0,56 | −2 % |
| `deposito` | 1,56 | 1,54 | −1 % | 2,35 | 2,34 | 0,65 | 0,62 | −4 % |
| `bano` | 2,84 | 2,49 | −12 % | 3,65 | 3,31 | 1,63 | 1,37 | −16 % |
| `gomeria` | 1,51 | 1,43 | −6 % | 2,15 | 2,08 | 0,59 | 0,52 | −12 % |
| `campo` | 1,25 | 1,27 | +2 % | 1,82 | 1,87 | 0,38 | 0,40 | +4 % |
| `pueblo` | 1,49 | 1,48 | −1 % | 2,04 | 2,04 | 0,48 | 0,47 | −1 % |
| `monitor` | 2,58 | 2,46 | −4 % | 3,40 | 3,31 | 1,41 | 1,33 | −6 % |
| `tarde_shop` | 3,15 | 2,87 | −9 % | 4,06 | 3,72 | 1,69 | 1,54 | −9 % |
| `tarde_llegada` | 3,96 | 3,46 | −13 % | 5,01 | 4,48 | 2,25 | 1,92 | −14 % |
| `niebla_playon` | 1,61 | 1,57 | −2 % | 2,36 | 2,35 | 0,61 | 0,60 | −2 % |
| `corte_shop` | 2,73 | 2,63 | −4 % | 3,47 | 3,31 | 1,55 | 1,39 | −10 % |
| `generador` | 1,33 | 1,26 | −5 % | 1,92 | 1,86 | 0,42 | 0,39 | −6 % |
| `sendero` | 1,42 | 1,36 | −5 % | 2,03 | 1,96 | 0,45 | 0,46 | +2 % |
| `claro` | 2,55 | 2,36 | −7 % | 3,28 | 3,08 | 1,17 | 1,07 | −9 % |
| `apagon_shop` | 2,89 | 2,71 | −6 % | 3,55 | 3,44 | 1,59 | 1,46 | −8 % |
| `apagon_playon` | 2,15 | 2,11 | −2 % | 2,90 | 2,87 | 1,09 | 1,07 | −2 % |
| `apagon_deposito` | 1,87 | 1,81 | −3 % | 2,56 | 2,51 | 0,78 | 0,74 | −5 % |
| `tajamar` | 1,35 | 1,35 | +0 % | 1,97 | 2,06 | 0,39 | 0,39 | −1 % |

«Dibujo en CPU» es lo que el hilo principal tarda en preparar y mandar el cuadro (`viewport_get_measured_render_time_cpu` más `get_frame_setup_time_cpu`): es la parte del cuadro que escala con las llamadas de dibujo y la que más crece en una placa integrada con un controlador lento. En esta Mac el resto del cuadro es casi todo espera de la placa.

## 2. Por tramo

El barrido de `medir_rendimiento.gd` entra a cada una de las 81 filas del panel con la historia corriendo y cada día abierto por el director. Por tramo: la fila que más dibuja y el peor cuadro del segundo que sigue a entrar (ahí se ve lo que compila). Fila por fila, en [rendimiento/tramos.csv](rendimiento/tramos.csv). Las llamadas de cada fila son las de un solo cuadro, el último del segundo: si ese cuadro coincide con un refresco del monitor de la caja (seis por segundo cuando Nico está cerca), trae unas 500 de más. Pasa en `sab_turno` en Alta y en `vie_turno` en Media, que por eso parecen no bajar; sus otras filas sí (ver el CSV).

| Tramo | Filas | Alta: llamadas antes | después | Media: antes | después | Baja: antes | después | Peor cuadro de entrada, Alta: antes | después | Baja: antes | después |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `mar_surtidor` | 3 | 1.992 | 1.476 | 1.986 | 1.082 | 922 | 684 | 18,1 | 16,3 | 15,7 | 16,4 |
| `mar_caja` | 4 | 1.505 | 1.164 | 1.502 | 826 | 692 | 584 | 10,9 | 11,0 | 9,2 | 7,9 |
| `mar_tormenta` | 3 | 2.014 | 1.417 | 2.091 | 1.373 | 891 | 652 | 11,7 | 11,8 | 7,2 | 6,6 |
| `mar_ventanilla` | 3 | 603 | 530 | 634 | 493 | 623 | 515 | 19,4 | 19,4 | 19,5 | 21,2 |
| `mar_fijo` | 2 | 609 | 488 | 613 | 485 | 627 | 505 | 7,8 | 6,6 | 5,1 | 5,0 |
| `mie_turno` | 3 | 2.036 | 1.457 | 1.965 | 1.104 | 919 | 700 | 10,1 | 9,2 | 5,9 | 5,4 |
| `mie_perro` | 10 | 930 | 732 | 927 | 729 | 633 | 526 | 25,6 | 26,4 | 5,0 | 5,3 |
| `mie_vuelta` | 3 | 858 | 688 | 674 | 524 | 668 | 517 | 8,2 | 9,5 | 7,1 | 6,6 |
| `mie_noche` | 5 | 885 | 656 | 878 | 649 | 869 | 631 | 32,2 | 35,1 | 32,5 | 33,0 |
| `jue_turno` | 3 | 1.958 | 1.424 | 1.952 | 1.029 | 902 | 682 | 9,9 | 9,8 | 5,3 | 5,2 |
| `jue_corte` | 5 | 856 | 627 | 849 | 620 | 840 | 602 | 7,1 | 6,7 | 6,3 | 6,2 |
| `jue_noticia` | 2 | 586 | 479 | 583 | 476 | 572 | 464 | 21,7 | 24,0 | 5,8 | 5,3 |
| `jue_mochila` | 4 | 897 | 668 | 888 | 658 | 880 | 641 | 14,9 | 14,1 | 14,4 | 13,7 |
| `vie_turno` | 3 | 2.047 | 1.513 | 2.041 | 1.540 | 946 | 724 | 11,9 | 9,5 | 5,6 | 5,3 |
| `vie_sola` | 2 | 656 | 551 | 653 | 546 | 643 | 533 | 6,2 | 7,8 | 4,8 | 5,1 |
| `vie_fotos` | 4 | 674 | 567 | 671 | 564 | 659 | 551 | 7,2 | 7,4 | 6,4 | 7,2 |
| `vie_mensajes` | 3 | 677 | 568 | 672 | 565 | 660 | 851 | 7,5 | 7,2 | 5,1 | 5,1 |
| `sab_turno` | 5 | 2.037 | 1.689 | 2.028 | 1.151 | 1.096 | 850 | 20,9 | 16,7 | 16,1 | 16,5 |
| `sab_apagon` | 5 | 926 | 695 | 915 | 686 | 908 | 670 | 40,7 | 40,1 | 42,9 | 44,3 |
| `sab_estacion` | 1 | 669 | 560 | 664 | 557 | 654 | 546 | 5,6 | 5,2 | 5,8 | 6,3 |
| `sab_deposito` | 1 | 331 | 306 | 271 | 246 | 199 | 174 | 14,2 | 13,1 | 4,3 | 3,5 |
| `sab_sendero` | 1 | 59 | 59 | 55 | 55 | 49 | 49 | 3,6 | 4,1 | 4,6 | 2,6 |
| `sab_tajamar` | 2 | 54 | 54 | 51 | 51 | 44 | 44 | 17,3 | 18,2 | 4,2 | 4,2 |
| `sab_final` | 4 | 56 | 56 | 55 | 55 | 54 | 54 | 29,5 | 28,5 | 6,6 | 6,5 |

- Llamadas medias al entrar a una fila: Alta 723 → 578 (−20 %), Media 709 → 496 (−30 %), Baja 486 → 401 (−18 %).
- La llegada de cada día, de tarde y con la estación entera a la vista (`mar_surtidor/llegada`, `mie_turno/sms`, `jue_turno/sms`, `vie_turno/sergio`, `sab_turno/tito`), era lo único por encima de 1.900 llamadas: en Alta quedó entre 1.380 y 1.513, en Media entre 1.029 y 1.151 y en Baja entre 637 y 724 (antes, entre 902 y 1.096).
- Peor entrada: `sab_apagon/cruza` 40,7 ms → `sab_apagon/cruza` 40,1 ms en Alta; `sab_apagon/cruza` 42,9 → `sab_apagon/cruza` 44,3 en Baja; `sab_apagon/cruza` 41,9 en Media. Es la linterna de Julián cruzando la ruta: dibujo, la primera vez. No se tocó.
- Los tramos del fondo (`sab_sendero`, `sab_tajamar`, `sab_final`) dibujan menos de 60 llamadas: ahí no había nada que ganar.

## 3. Qué se cambió en el dibujo

### De qué estaban hechas las llamadas

`perfil_dibujo.gd` cuenta, por vista, las superficies cuya caja toca el cono de la cámara y las clasifica. El salón de noche desde la caja (633 llamadas) eran: 110 de lo que se agarra (56 cuerpos, casi tres mallas cada uno), 96 cajas lisas adentro de armados (estantes, heladeras, el mostrador), 75 letras, 54 cajas que emiten luz, 50 caños lisos sueltos, 32 caños en armados, 31 mallas ya fundidas por armado, 24 MultiMesh, 22 de actores. `g.fundir()` ya juntaba las cajas lisas que colgaban directo de cada sistema; quedaban afuera los cilindros, todo lo que estaba un nivel más abajo y cada objeto suelto.

| Vista (`perfil_dibujo.gd`) | Alta antes | Alta después | Media después | Baja después | Superficies en cuadro, antes → después | Proyectan sombra a menos de 32 m, antes → después |
|---|---:|---:|---:|---:|---:|---:|
| `portada` | 1.100 | 787 | 779 | 612 | 1.119 → 806 | 173 → 136 |
| `tarde_shop` | 1.682 | 1.303 | 934 | 628 | 776 → 653 | 596 → 409 |
| `tarde_llegada` | 2.155 | 1.615 | 1.216 | 790 | 1.039 → 843 | 677 → 439 |
| `tarde_playon` | 260 | 244 | 236 | 152 | 190 → 183 | 638 → 400 |
| `tarde_surtidor` | 1.945 | 1.319 | 885 | 593 | 867 → 635 | 666 → 428 |
| `tarde_pueblo` | 253 | 255 | 236 | 131 | 170 → 170 | 130 → 130 |
| `atardecer_shop` | 1.583 | 1.206 | 838 | 581 | 728 → 606 | 554 → 369 |
| `noche_shop` | 633 | 512 | 507 | 491 | 659 → 537 | 486 → 301 |
| `noche_gondolas` | 400 | 357 | 355 | 345 | 427 → 384 | 481 → 296 |
| `noche_bano` | 688 | 519 | 517 | 503 | 726 → 556 | 483 → 297 |
| `noche_playon` | 138 | 131 | 126 | 119 | 158 → 151 | 551 → 313 |
| `noche_desde_ruta` | 1.018 | 743 | 739 | 631 | 1.054 → 781 | 557 → 319 |
| `apagon_shop` | 664 | 541 | 536 | 523 | 688 → 564 | 500 → 315 |
| `claro` | 577 | 519 | 510 | 406 | 515 → 469 | 64 → 64 |

### El fundido de piezas quietas

`turno._fundir_quietos()` corre una vez, con el mundo armado y antes del precalentado, sobre el edificio, el playón, el interior, las tareas, el mostrador, la gomería, el mate, la utilería, el descanso, lo que se agarra, el perro y los sectores del generador y el pilar. `taller.fundir_todo()`:

- junta en una malla, **contenedor por contenedor**, las piezas con material de `g.material()` (color liso, sin textura ni transparencia) de cualquier forma: cajas, caños, esferas, tornos. El color va a los vértices y todas comparten un material por sistema. Las que emiten luz se juntan sólo con las de su mismo material, que conservan;
- deja la malla **en el mismo contenedor**: mover una puerta, ocultar un armado o liberar los hijos de un estante sigue haciendo lo mismo;
- trata un `Node3D` pelado y sin nombre (un armado suelto) como transparente: sus piezas suben al contenedor de arriba;
- **no toca** lo que algún script del árbol guarda en una variable (sola, en un Array, en un Dictionary o en un objeto propio), en un meta o atado a una señal; ni lo que tiene nombre propio, hijos, grupos o metas; ni lo oculto; ni los rigs de la gente, los animales, las manos y los vehículos (no se le pasan);
- respeta sombra, capa de dibujo y rango de visibilidad de cada pieza (son parte de la clave del grupo) y agrupa por celdas de 4 m, como `fundir()`, para que cada malla siga alcanzada por las mismas pocas luces;
- **no libera** las piezas: las pasa a un nodo oculto (`Retirados`). Una lambda que capturó una pieza y más tarde le cambia algo no rompe nada (tampoco hace nada: es el único caso que el barrido no ve). Con `TN_FUNDIR_ESTRICTO=1` las libera, para que una prueba delate al que las siga usando: las 89 pruebas de la batería pasan así, sin un solo acceso a una instancia liberada.

Lo único que hubo que cambiar afuera: `objetos.romper()` leía el color del cuerpo de la primera malla del objeto; ahora lo guarda `_vista_para()` en un meta antes de fundir.

**No cambia la imagen.** Catorce vistas, cada una fotografiada tres veces con el mismo código (`perfil_dibujo.gd --fotos`, sin la capa de aspecto para no comparar su grano): dos sin la pasada (`-- --sin-fundir-quietos`), para saber cuánto se mueve la imagen sola, y una con ella. Diferencia media por canal, de 0 a 255:

| Vista | Dos corridas sin fundir | Sin fundir contra fundido | Píxeles que difieren en más de 24: sin/sin | sin/con |
|---|---:|---:|---:|---:|
| `noche_shop` | 0,006 | 0,005 | 0,01 % | 0,01 % |
| `noche_bano` | 0,000 | 0,000 | 0,00 % | 0,00 % |
| `noche_gondolas` | 0,014 | 0,013 | 0,03 % | 0,02 % |
| `noche_desde_ruta` | 0,008 | 0,011 | 0,01 % | 0,01 % |
| `noche_playon` | 0,077 | 0,058 | 0,09 % | 0,06 % |
| `apagon_shop` | 0,005 | 0,004 | 0,00 % | 0,00 % |
| `claro` | 0,008 | 0,017 | 0,00 % | 0,00 % |
| `tarde_shop` | 0,013 | 0,047 | 0,01 % | 0,05 % |
| `tarde_llegada` | 0,019 | 0,019 | 0,02 % | 0,00 % |
| `tarde_surtidor` | 0,080 | 0,086 | 0,11 % | 0,11 % |
| `tarde_playon` | 0,100 | 0,104 | 0,15 % | 0,16 % |
| `tarde_pueblo` | 0,074 | 0,126 | 0,01 % | 0,00 % |
| `atardecer_shop` | 0,385 | 0,418 | 0,58 % | 0,59 % |
| `portada` | 0,324 | 0,987 | 0,00 % | 0,08 % |

La diferencia con el fundido es la misma que entre dos corridas iguales. En `tarde_shop` lo que difiere es Sergio, que respira; en la portada, la cámara del título, que deriva (la imagen entera corre una fracción de píxel). Seis pares quedaron en [rendimiento/comparacion/](rendimiento/comparacion/). Son capturas de la vista del juego, comparadas por un guion y miradas por quien hizo el cambio: **ninguna persona jugó con el fundido puesto**.

### Las dos sombras de la tarde

`perfil_dibujo.gd --sombras` apaga de a una cada luz con sombra y cuenta. Con el fundido ya puesto, en Alta:

| Vista | Llamadas | Sin la sombra del foco de la caja | Sin la sombra del sol |
|---|---:|---:|---:|
| `tarde_shop` | 1.310 | 939 (−371) | 840 (−470) |
| `tarde_llegada` | 1.620 | 1.224 (−396) | 987 (−633) |
| `tarde_surtidor` | 1.319 | 888 (−431) | 793 (−526) |
| `noche_shop` | 512 | 512 (0) | — |

De noche la sombra del foco de la caja no cuesta nada mientras nada se mueva adentro de su alcance (el mapa de una lámpara se guarda). De tarde cuesta unas 400 llamadas: las segundas pasadas y su mapa, que se redibuja porque Sergio está ahí. Por eso `una_sombra`: de Media para abajo, mientras el sol proyecta la lámpara no (`turno.repartir_sombras()`, que mira una o dos luces por cuadro). En Alta quedan las dos.

Para que eso no compile nada nuevo en pleno juego, el precalentado de `cercania.gd` ahora dibuja cada ánimo de luz con las sombras que el perfil va a usar, y la luz del día reparte las sombras en el mismo cuadro en que el sol aparece o se va.

## 4. CPU por sistema

`perfil_cpu.gd` les saca al motor, durante dos segundos por situación, los `_process` y los `_physics_process` de todos los nodos con script y los llama él con el reloj puesto; lo mismo con cada `avanzar()` del reloj único y con lo que `turno.tick()` hace después. Treinta situaciones: la portada, el primer paso de cada uno de los 24 tramos (ahí están la persecución en sus cuatro arenas, el apagón con las dos linternas y la niebla del jueves), el pueblo de tarde y de noche, la lluvia fuerte, la bici de noche con el faro y el Nokio abierto.

### Qué corre en cada cuadro

Son 65 funciones: 33 `_process` (uno por sistema; ningún sistema tiene un nodo por cosa), 11 `_physics_process` y 21 pasos del reloj único. No hay ningún `AnimationPlayer`, ningún esqueleto y ningún `Area3D` vigilando: toda la animación es de script. Microsegundos por llamada, media y máximo sobre las 30 situaciones, en Alta:

| Sistema | Reloj | En cuántas de 30 situaciones | Media antes (µs) | Máximo antes | Media después | Máximo después |
|---|---|---:|---:|---:|---:|---:|
| `personas` | cuadro (`_process`) | 30 | 81,3 | 269,2 | 82,0 | 242,4 |
| `perro` | física (`_physics_process`) | 30 | 59,0 | 157,8 | 55,4 | 162,7 |
| `clima` | cuadro (`_process`) | 30 | 32,4 | 46,4 | 21,8 | 40,9 |
| `nico.caminar` | reloj único (`turno.tick`) | 24 | 30,7 | 43,7 | 30,8 | 48,2 |
| `caserio` | cuadro (`_process`) | 30 | 28,9 | 41,7 | 27,4 | 39,1 |
| `pista` | reloj único (`turno.tick`) | 24 | 28,4 | 61,4 | 28,8 | 59,6 |
| `animales` | cuadro (`_process`) | 30 | 27,7 | 41,7 | 27,3 | 41,4 |
| `apuntar` | reloj único (`turno.tick`) | 24 | 27,2 | 76,7 | 22,3 | 79,7 |
| `audio` | cuadro (`_process`) | 30 | 22,0 | 32,2 | 21,6 | 32,3 |
| `musica` | reloj único (`turno.tick`) | 30 | 21,8 | 25,3 | 22,5 | 27,3 |
| `aspecto` | cuadro (`_process`) | 30 | 19,8 | 26,9 | 19,5 | 28,5 |
| `episodio` | reloj único (`turno.tick`) | 30 | 12,6 | 27,0 | 12,7 | 25,5 |
| `desvio_luz` | cuadro (`_process`) | 29 | 12,5 | 15,9 | 12,9 | 17,6 |
| `afueras` | física (`_physics_process`) | 30 | 12,0 | 13,7 | 14,5 | 17,1 |
| `manos` | cuadro (`_process`) | 30 | 11,3 | 15,4 | 11,5 | 16,6 |
| `tareas` | física (`_physics_process`) | 30 | 10,5 | 12,6 | 10,0 | 11,9 |
| `mostrador` | física (`_physics_process`) | 30 | 8,5 | 10,9 | 7,9 | 10,4 |
| `corriente` | reloj único (`turno.tick`) | 30 | 7,6 | 21,1 | 7,3 | 20,4 |
| `mate` | física (`_physics_process`) | 30 | 7,4 | 9,1 | 7,6 | 9,6 |
| `direccion` | física (`_physics_process`) | 30 | 6,4 | 8,0 | 6,9 | 9,3 |
| `luces` | cuadro (`_process`) | 30 | 6,0 | 9,5 | 6,1 | 8,8 |
| `audio` | física (`_physics_process`) | 30 | 5,5 | 9,4 | 2,9 | 5,4 |
| `turno` | cuadro (`_process`) | 30 | 5,4 | 8,7 | 5,5 | 9,9 |
| `persecucion` | reloj único (`turno.tick`) | 30 | 4,7 | 49,2 | 4,6 | 51,2 |
| `objetos` | física (`_physics_process`) | 30 | 4,5 | 5,5 | 5,0 | 6,2 |
| `afueras` | cuadro (`_process`) | 30 | 4,4 | 5,9 | 4,7 | 7,2 |
| `vecinos` | cuadro (`_process`) | 30 | 4,3 | 6,2 | 4,4 | 6,7 |
| `laguna` | cuadro (`_process`) | 30 | 3,5 | 5,2 | 3,7 | 5,4 |
| `desvio_actores` | cuadro (`_process`) | 28 | 3,3 | 5,8 | 3,5 | 5,9 |
| `fondo` | reloj único (`turno.tick`) | 30 | 3,3 | 5,1 | 3,4 | 5,4 |
| `hud` | cuadro (`_process`) | 30 | 2,9 | 4,4 | 3,1 | 5,0 |
| `culpa` | reloj único (`turno.tick`) | 30 | 2,7 | 21,0 | 2,9 | 18,7 |
| `llamadas` | reloj único (`turno.tick`) | 30 | 2,6 | 3,4 | 3,0 | 3,8 |
| `objetos` | cuadro (`_process`) | 30 | 2,5 | 3,6 | 3,0 | 5,0 |
| `paseo.paso` | reloj único (`turno.tick`) | 24 | 2,4 | 12,6 | 2,7 | 12,8 |
| `desvio_vida` | cuadro (`_process`) | 29 | 2,3 | 3,8 | 2,5 | 4,3 |
| `celular` | cuadro (`_process`) | 30 | 2,3 | 7,8 | 2,3 | 7,9 |
| `calle` | cuadro (`_process`) | 7 | 2,2 | 24,4 | 2,3 | 25,0 |
| `conversacion` | cuadro (`_process`) | 30 | 2,2 | 21,9 | 2,3 | 21,8 |
| los otros 26 (menos de 2 µs cada uno) | | | 28,0 | | 29,0 | |

Las de física y las del reloj corren 60 veces por segundo; las de cuadro, una vez por cuadro dibujado (sin tope de cuadros en Alta: a 250 cuadros por segundo cuestan cuatro veces más por segundo, no por cuadro).

### Qué se hizo

- **La ayuda de pantalla se medía dos veces por paso.** `turno.tick()` llamaba a `hud.foco()` y enseguida a `pista()`, y las dos terminaban en `hud.ayuda()`, que mide el texto con la fuente y reacomoda el rótulo. Ahora `tick()` va directo a `pista()` y `ayuda()` no hace nada si el texto, la mano y la letra son los de antes. `apuntar`: 27 → 22 µs de media.
- **El clima reescribía 27 capas de gotas por cuadro sin que lloviera.** Ahora sólo cuando llueve o cambia la intensidad, y los dos colores del relámpago dejaron de salir de un texto en cada cuadro. `clima`: 32 → 22 µs.
- **Lo que nadie ve se anima menos.** `turno.a_la_vista(p)`: a menos de 12 m de la cámara, adentro de su cono con 15° de margen, o con el monitor de la caja en pantalla. Fuera de eso, la gente se anima a 10 Hz (como ya hacía a más de 45 m) y al perro no se le resuelven las patas, las orejas ni la cola. Camina, suena y decide igual. Sin ventana todo cuenta como visto: las pruebas miden la animación entera (la del perro mide cuánto se corre un pie apoyado y no lo perdonaría).
- **El perro armaba su rótulo en cada paso** (una búsqueda en el guion y un `set_meta`); ahora sólo cuando cambia lo que ofrece.
- **Las ventanas del pueblo** escribían dos materiales por cuadro con colores salidos de texto; ahora cuando cambia el alumbrado.

### Antes y después

**Alta**

| Situación | Scripts por cuadro a 60 c/s, antes (µs) | después | | Lo que más pesa después (µs) |
|---|---:|---:|---:|---|
| `portada` | 376 | 379 | +1 % | perro 78, clima 40, musica 25 |
| `mar_surtidor` | 764 | 747 | −2 % | personas 167, perro 81, nico.caminar 45 |
| `mar_caja` | 610 | 601 | −1 % | personas 159, perro 69, animales 35 |
| `mar_tormenta` | 671 | 669 | +0 % | personas 99, perro 76, pista 48 |
| `mar_ventanilla` | 443 | 434 | −2 % | personas 88, perro 68, animales 26 |
| `mar_fijo` | 533 | 503 | −6 % | perro 71, pista 48, nico.caminar 39 |
| `mie_turno` | 720 | 714 | −1 % | personas 121, perro 84, nico.caminar 44 |
| `mie_perro` | 704 | 669 | −5 % | personas 154, perro 48, pista 45 |
| `mie_vuelta` | 576 | 574 | +0 % | personas 153, perro 84, animales 31 |
| `mie_noche` | 482 | 468 | −3 % | perro 60, pista 41, nico.caminar 36 |
| `jue_turno` | 786 | 768 | −2 % | perro 142, personas 123, nico.caminar 44 |
| `jue_corte` | 602 | 599 | +0 % | perro 148, pista 45, nico.caminar 39 |
| `jue_noticia` | 574 | 579 | +1 % | perro 163, pista 43, nico.caminar 37 |
| `jue_mochila` | 563 | 527 | −6 % | perro 115, pista 42, nico.caminar 37 |
| `vie_turno` | 628 | 656 | +4 % | personas 119, nico.caminar 48, animales 41 |
| `vie_sola` | 462 | 447 | −3 % | pista 43, nico.caminar 39, caserio 29 |
| `vie_fotos` | 421 | 422 | +0 % | pista 42, nico.caminar 38, caserio 30 |
| `vie_mensajes` | 510 | 520 | +2 % | apuntar 80, pista 42, nico.caminar 41 |
| `sab_turno` | 665 | 632 | −5 % | personas 101, perro 51, nico.caminar 44 |
| `sab_apagon` | 487 | 494 | +1 % | apuntar 74, pista 40, nico.caminar 39 |
| `sab_estacion` | 653 | 625 | −4 % | personas 84, apuntar 73, persecucion 51 |
| `sab_deposito` | 608 | 532 | −13 % | personas 79, pista 39, nico.caminar 39 |
| `sab_sendero` | 430 | 389 | −10 % | perro 34, nico.caminar 31, caserio 27 |
| `sab_tajamar` | 558 | 522 | −6 % | personas 132, perro 33, persecucion 30 |
| `sab_final` | 422 | 418 | −1 % | personas 136, caserio 26, musica 19 |
| `pueblo_tarde` | 706 | 657 | −7 % | personas 242, perro 55, nico.caminar 35 |
| `pueblo_noche` | 407 | 394 | −3 % | personas 71, nico.caminar 32, caserio 26 |
| `lluvia` | 524 | 520 | −1 % | personas 88, perro 58, nico.caminar 37 |
| `bici_noche` | 649 | 626 | −4 % | personas 141, pista 60, apuntar 50 |
| `nokio` | 353 | 344 | −2 % | animales 29, caserio 29, personas 24 |
| **media** | **563** | **548** | **−3 %** | |

**Baja**

| Situación | Scripts por cuadro a 60 c/s, antes (µs) | después | | Lo que más pesa después (µs) |
|---|---:|---:|---:|---|
| `portada` | 312 | 281 | −10 % | perro 65, clima 29, musica 21 |
| `mar_surtidor` | 589 | 531 | −10 % | personas 132, perro 68, nico.caminar 35 |
| `mar_caja` | 488 | 467 | −4 % | personas 139, perro 56, animales 27 |
| `mar_tormenta` | 572 | 540 | −5 % | personas 83, perro 67, pista 42 |
| `mar_ventanilla` | 410 | 388 | −5 % | personas 83, perro 61, animales 25 |
| `mar_fijo` | 459 | 425 | −7 % | perro 62, pista 41, nico.caminar 31 |
| `mie_turno` | 540 | 495 | −8 % | personas 89, perro 71, nico.caminar 34 |
| `mie_perro` | 584 | 537 | −8 % | personas 138, perro 40, pista 37 |
| `mie_vuelta` | 517 | 464 | −10 % | personas 137, perro 71, animales 25 |
| `mie_noche` | 481 | 451 | −6 % | perro 109, pista 33, nico.caminar 27 |
| `jue_turno` | 622 | 555 | −11 % | perro 128, personas 87, nico.caminar 34 |
| `jue_corte` | 572 | 516 | −10 % | perro 138, pista 38, nico.caminar 31 |
| `jue_noticia` | 547 | 516 | −6 % | perro 154, pista 37, nico.caminar 30 |
| `jue_mochila` | 518 | 458 | −12 % | perro 107, pista 36, nico.caminar 29 |
| `vie_turno` | 458 | 423 | −8 % | personas 83, nico.caminar 34, animales 27 |
| `vie_sola` | 398 | 387 | −3 % | pista 37, nico.caminar 33, caserio 28 |
| `vie_fotos` | 376 | 355 | −6 % | pista 34, nico.caminar 29, caserio 27 |
| `vie_mensajes` | 448 | 418 | −7 % | apuntar 64, pista 35, nico.caminar 32 |
| `sab_turno` | 533 | 448 | −16 % | personas 77, perro 41, nico.caminar 33 |
| `sab_apagon` | 421 | 409 | −3 % | apuntar 61, pista 34, nico.caminar 30 |
| `sab_estacion` | 550 | 523 | −5 % | personas 77, apuntar 62, persecucion 40 |
| `sab_deposito` | 500 | 469 | −6 % | personas 74, pista 34, nico.caminar 32 |
| `sab_sendero` | 371 | 331 | −11 % | perro 29, caserio 26, animales 25 |
| `sab_tajamar` | 496 | 468 | −6 % | personas 128, perro 29, persecucion 25 |
| `sab_final` | 386 | 378 | −2 % | personas 132, caserio 26, musica 17 |
| `pueblo_tarde` | 664 | 642 | −3 % | personas 244, perro 55, nico.caminar 31 |
| `pueblo_noche` | 377 | 352 | −7 % | personas 69, nico.caminar 25, caserio 24 |
| `lluvia` | 477 | 437 | −8 % | personas 79, perro 50, nico.caminar 29 |
| `bici_noche` | 589 | 552 | −6 % | personas 134, pista 51, perro 42 |
| `nokio` | 300 | 281 | −6 % | caserio 26, animales 26, personas 20 |
| **media** | **485** | **450** | **−7 %** | |

Las situaciones donde más baja son las que tienen gente o al perro fuera del cuadro (`sab_deposito`, `sab_sendero`, `pueblo_tarde`). Donde la cámara los tiene adelante no cambia nada, y diferencias de ±3 % entre dos corridas son ruido.

### Qué podría ir por evento o por cercanía, y por qué no se hizo

| Sistema | Qué hace en cada cuadro | Qué se podría | Por qué quedó |
|---|---|---|---|
| `personas` (81 µs de media, 269 de máximo) | Animación procedural de cada actor visible: unos 50 µs por actor en cuadro | Bajar el ritmo de todos a 30 Hz, o pasar los rigs a esqueleto con animaciones del motor | Lo primero se ve (es la decisión de arte del juego); lo segundo es rehacer la gente |
| `perro` (59 de media, 163 de máximo) | Cinemática inversa de las cuatro patas en cada paso de física, aun sentado (unos 100 µs) | Saltearla cuando la pose está quieta | El cuerpo respira y las patas se resuelven contra él: salteando, los pies se corren. `prueba_perro` lo mide |
| `pista`, `apuntar`, `nico.caminar` (unos 90 entre los tres) | Dos a cinco rayos, el cuerpo de Nico y el texto de ayuda, 60 veces por segundo | Armar la ayuda sólo cuando cambia lo que se mira | El texto depende del estado de seis sistemas; habría que avisarle a cada uno. Es el próximo candidato |
| `animales` (28), `caserio` (29) | Ya van por cercanía (12 Hz a más de 20 m; ventanas sólo del sector activo) | Dormirlos del todo de noche adentro del shop | Se oyen y se ven por la vidriera |
| `musica` (22), `audio` (22) | El director de la música y la mezcla (volúmenes que siguen a Nico) | Pasarlos a 30 Hz | Tres pruebas los escuchan paso por paso; el ahorro son 20 µs |
| `aspecto` (20), `desvio_luz` (13), `manos` (11) | Uniformes del filtro, deriva del cielo, manos en primera persona | — | Se ven en cada cuadro |

En esta Mac los scripts son el 3 % de un cuadro de 16,7 ms. En un procesador cinco veces más lento serían el 16 %, contra un dibujo que ahí pesa bastante más: por eso el esfuerzo fue al dibujo.

## 5. Luces y sombras

- Proyectan sombra el sol (un mapa ortogonal de 32 m), el rayo (26 m), el foco de la caja y, el sábado, la linterna de Julián en tres de las cuatro arenas. Nada más. En las 30 situaciones hay como mucho **dos a la vez** en Alta (el sol y el foco de la caja, de tarde) y una en Media; en `jue_corte` y en el apagón, ninguna de red.
- Luces a la vista: entre 4 (el apagón del sábado) y 32; las que no proyectan van en la pasada base y no suman dibujo (ver [BASE.md](BASE.md)).
- Conteo por situación, después:

| Situación | Nodos | Con `_process` | Con `_physics_process` | Emisores de partículas vivos (gotas) | Reproductores (sonando) | Cuerpos rígidos (despiertos) | Luces a la vista (con sombra) | Memoria estática (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `portada` | 5.051 | 26 | 12 | 19 (1.626) | 59 (15) | 56 (0) | 30 (1) | 193,4 |
| `mar_surtidor` | 5.896 | 32 | 12 | 0 (0) | 65 (15) | 56 (0) | 23 (2) | 201,3 |
| `mar_caja` | 5.910 | 32 | 12 | 0 (0) | 65 (16) | 57 (0) | 31 (2) | 202,8 |
| `mar_tormenta` | 5.919 | 30 | 12 | 27 (2.354) | 65 (18) | 57 (0) | 30 (1) | 203,1 |
| `mar_ventanilla` | 5.927 | 30 | 12 | 0 (0) | 65 (16) | 57 (0) | 31 (1) | 203,3 |
| `mar_fijo` | 5.919 | 30 | 12 | 0 (0) | 65 (16) | 57 (0) | 29 (1) | 203,2 |
| `mie_turno` | 5.920 | 32 | 12 | 0 (0) | 66 (17) | 57 (0) | 23 (2) | 203,3 |
| `mie_perro` | 5.922 | 30 | 12 | 0 (0) | 68 (22) | 57 (0) | 31 (1) | 203,4 |
| `mie_vuelta` | 5.930 | 30 | 12 | 0 (0) | 68 (17) | 57 (0) | 31 (1) | 203,5 |
| `mie_noche` | 5.922 | 30 | 12 | 0 (0) | 68 (17) | 57 (0) | 29 (1) | 203,4 |
| `jue_turno` | 5.922 | 32 | 12 | 0 (0) | 68 (18) | 57 (0) | 31 (2) | 203,5 |
| `jue_corte` | 5.922 | 30 | 12 | 0 (0) | 68 (16) | 57 (0) | 11 (0) | 203,5 |
| `jue_noticia` | 5.923 | 30 | 12 | 0 (0) | 69 (18) | 57 (0) | 21 (1) | 203,6 |
| `jue_mochila` | 5.923 | 30 | 12 | 0 (0) | 69 (18) | 57 (0) | 21 (1) | 203,7 |
| `vie_turno` | 5.921 | 31 | 12 | 0 (0) | 66 (16) | 57 (0) | 31 (2) | 203,7 |
| `vie_sola` | 5.921 | 30 | 12 | 0 (0) | 66 (15) | 57 (0) | 30 (1) | 203,7 |
| `vie_fotos` | 5.921 | 30 | 12 | 0 (0) | 66 (15) | 57 (0) | 30 (1) | 203,7 |
| `vie_mensajes` | 5.921 | 30 | 12 | 0 (0) | 66 (16) | 57 (0) | 30 (1) | 204,1 |
| `sab_turno` | 5.923 | 32 | 12 | 0 (0) | 68 (17) | 57 (0) | 30 (2) | 204,2 |
| `sab_apagon` | 5.921 | 30 | 12 | 0 (0) | 66 (15) | 57 (0) | 5 (0) | 204,2 |
| `sab_estacion` | 5.922 | 30 | 12 | 0 (0) | 67 (15) | 57 (0) | 6 (0) | 204,3 |
| `sab_deposito` | 5.924 | 30 | 12 | 0 (0) | 69 (17) | 57 (0) | 6 (1) | 204,3 |
| `sab_sendero` | 5.924 | 30 | 12 | 0 (0) | 69 (17) | 57 (0) | 4 (0) | 204,4 |
| `sab_tajamar` | 5.924 | 30 | 12 | 0 (0) | 69 (16) | 57 (0) | 6 (1) | 204,5 |
| `sab_final` | 5.935 | 30 | 12 | 0 (0) | 68 (14) | 57 (0) | 6 (1) | 205,4 |
| `pueblo_tarde` | 5.923 | 32 | 12 | 0 (0) | 68 (15) | 57 (0) | 28 (2) | 205,3 |
| `pueblo_noche` | 5.923 | 30 | 12 | 0 (0) | 68 (15) | 57 (0) | 27 (1) | 205,3 |
| `lluvia` | 5.923 | 30 | 12 | 27 (2.354) | 68 (16) | 57 (0) | 30 (1) | 205,3 |
| `bici_noche` | 5.924 | 30 | 12 | 0 (0) | 69 (19) | 57 (0) | 32 (1) | 205,5 |
| `nokio` | 5.921 | 30 | 12 | 0 (0) | 66 (15) | 57 (0) | 30 (1) | 205,6 |

## 6. Sombreadores que compilan en pleno juego

- **Entradas de tramo** (peor cuadro del segundo que sigue, tope 50 ms): 40,7 → 40,1 ms en Alta, 42,9 → 44,3 en Baja, 41,9 en Media. Las cinco peores son las mismas del cierre (`sab_apagon/cruza`, `mie_noche/tapar`, `sab_final/huida`, `mie_perro/tranquera`, `jue_noticia/tele`): dibujo en el primer cuadro en que aparece algo. Siguen pendientes.
- **`medir_tirones.gd`** (dos pasadas): peor momento 39,9 ms en Alta (`sab_apagon/cruza`), contra 40,3 del cierre. Código 0.
- **El fundido no compila nada**: el material de las mallas fundidas (color por vértice) ya existía desde `g.fundir()` y entra al precalentado como cualquier otro.
- **Un tirón que ya estaba.** `afueras._ocultar_interior()` oculta lo de adentro del shop cuando Nico (no la cámara) está a más de 62 m. Si la carga lo agarraba así, el recorrido del precalentado dibujaba el salón vacío y sus sombreadores compilaban al volver: 30 ms al cambiar una sombra de noche, y 62 ms al caer el sol con la regla de una sombra (medido entrando a Empezar desde Explorar con Nico en el pueblo, que es como mide `medir_rendimiento.gd`; en una partida pasa al Continuar desde el tajamar). `cercania.forzar(true)` ahora lo destapa antes de recorrer: 6 ms.
- Salto de un tramo de tarde a uno de noche (llamada más dos cuadros, tope 60): Alta 9,3 → 9,0 ms, Media 9,9 → 8,6, Baja 36,4 → 8,7.

## 7. Físicas

56 o 57 cuerpos rígidos (lo que se agarra) y ninguno despierto en ninguna de las 30 situaciones: se duermen solos a los 0,8 s y nada queda con `can_sleep` apagado fuera de la mano. Cero cuerpos activos y cero pares de colisión en reposo. El único cuerpo que se mueve siempre es Nico. Las colisiones fijas de cada lugar ya salen del espacio con su sector. No había nada que hacer.

## 8. Audio

Entre 59 reproductores (portada) y 69 (jueves en adelante), con 14 a 22 sonando: la lluvia, el viento adentro y afuera, los tubos, las heladeras, el compresor, la radio y las capas de la música, que quedan sonando en silencio para entrar a tiempo. Los reproductores de pasos, efectos y truenos están reservados desde la carga y no se crean en pleno juego. No se tocó.

## 9. Memoria y sesión larga

`medir_rendimiento.gd --larga --minutos 45 --velocidad 4`, sin ventana:

| | Antes | Después |
|---|---:|---:|
| Memoria estática, minuto 3 → minuto 45 | 260,0 → 260,2 MB | 261,5 → 261,8 MB |
| Crecimiento | 0,1 % | 0,1 % |
| Nodos | +12 | +14 |
| Nodos huérfanos | 0 | 0 |
| Reproductores de audio, minuto 0 → 45 | 60 → 88 | 60 → 85 |

Los reproductores crecen porque a cuatro veces la velocidad los sonidos se piden cuatro veces más seguido y el hilo de audio no se acelera; llegan a un techo (85 a 89) y no pasan de ahí.

Con ventana, por vista: memoria estática 200,0 → 201,3 MB en `shop` y 205,5 → 206,6 al final de la corrida (las piezas fundidas siguen vivas en `Retirados`, y están las mallas nuevas); memoria de video en la portada 118,1 → 118,6 MB (las mallas fundidas llevan índices; sin ellos eran 125,6). Nodos: 4.926 → 5.040.

## 10. Carga inicial y paso de día

| | Alta antes | Alta después | Baja antes | Baja después |
|---|---:|---:|---:|---:|
| Hasta el título (una corrida de `medir_rendimiento.gd`) | 6,29 s | 6,74 s | 7,01 s | 7,33 s |
| Hasta el título, tres corridas de cada lado con el mismo guion | 6,52 · 6,55 · 6,57 s | 6,50 · 6,51 · 6,57 s | | |
| Empezar (total · peor cuadro de la carga) | 3,89 s · 151 ms | 4,21 s · 183 ms | 3,46 s · 175 ms | 3,66 s · 218 ms |
| Paso de día, miércoles a viernes | 4 ms | 4 ms | 4 ms | 4 ms |
| Paso al sábado (con sus ánimos del apagón · peor cuadro) | 496 ms · 138 | 500 ms · 138 | 4 ms · 46 | 4 ms · 48 |

El CSV anota «empezar» dos veces; la tabla lleva la segunda. La primera, desde la portada, tarda alrededor de 5,1 s antes y después. El «después» recorre además el salón aunque Nico esté lejos (ver §6), que es trabajo que antes esa segunda carga se salteaba. La corrida de una sola vez hasta el título se mueve ±0,3 s entre repeticiones; las tres seguidas de cada lado dicen que no cambió.

Dónde se van los seis segundos y medio hasta el título, mirando la barra cuadro a cuadro (Alta, sin vsync):

| Tramo de la barra | Tiempo |
|---|---:|
| Arranque del motor hasta el primer cuadro | 0,9 s |
| «Cargando la estación», el sonido y «El Tala» (armar el mundo, 8 % a 81 %) | 0,7 s |
| «Preparando las luces»: una muestra de cada material, dos pasadas (81 % a 88 %) | 3,3 s |
| Las vistas reales, el faro, el espejo y las cámaras (88 % a 100 %) | 1,8 s |

Sin ventana el mundo se arma en 1,46 s: cinco de los seis segundos y medio son compilar sombreadores, que es el precio de que después no haya tirones. En esta Mac cada arranque tarda lo mismo, así que nada indica que el controlador reutilice los programas compilados; si en Windows el segundo arranque es más corto, no se midió. El fundido cuesta 52 ms (35 de barrer las referencias de los scripts, 17 de armar las mallas) y la carga con y sin él da lo mismo (6,43 a 6,49 s sin, 6,50 a 6,57 con).

## 11. Los perfiles del equipo

Qué lleva cada uno después de esta auditoría (`equipo.PERFILES`; lo nuevo en negrita):

| | Alta | Media | Baja | Mínima |
|---|---|---|---|---|
| Suavizado | 4x | 2x | no | no |
| Vista | 576 × 324 | 576 × 324 | 432 × 243 | 346 × 194 |
| Sombras | sol, rayo, foco de la caja, linterna de Julián | **una a la vez**: de día sólo el sol | no | no |
| Espejo de los charcos | sí | no | no | no |
| Lluvia · pasto · distancia de las afueras | 100 % | 70 % · 60 % · 80 % | 45 % · 35 % · 60 % | 30 % · 20 % · 45 % |
| **Lo chico de adentro** (lo que se agarra, utilería del mostrador, el mate y las tareas) | siempre | siempre | **hasta 15 m** | **hasta 13,5 m** |
| Capa de aspecto | velo de 16 muestras, conos, desenfoque | velo de 8 | sin velo ni conos | además sin desenfoque |
| Tope de cuadros · resolución dinámica | sin tope · no | 60 · no | 60 · sí | 60 · sí |

**¿El perfil lento alivia?** Antes, de noche y adentro, casi nada: sacar las sombras no resta llamadas cuando hay una sola luz con sombra, y el salón costaba lo mismo en Baja que en Alta. Lo que Baja aliviaba era la placa (menos píxeles, sin suavizado), no el procesador.

| Vista | Alta antes → Baja antes (llamadas) | Alta después → Baja después | Cuadro medio, Alta → Baja antes (ms) | después |
|---|---:|---:|---:|---:|
| `portada` | 1.101 → 1.090 | 788 → 617 | 4,34 → 3,59 | 3,85 → 2,59 |
| `shop` | 721 → 697 | 592 → 567 | 3,80 → 2,73 | 3,57 → 2,56 |
| `tarde_shop` | 1.700 → 724 | 1.307 → 602 | 6,35 → 3,15 | 5,97 → 2,87 |
| `tarde_llegada` | 2.126 → 989 | 1.594 → 770 | 8,09 → 3,96 | 7,02 → 3,46 |
| El frente de la estación desde la ruta (`noche_desde_ruta`, `perfil_dibujo.gd`) | 1.018 → sin medir | 743 → 631 | | |

Y la vista con la que `equipo.gd` elige el perfil (el frente de la estación desde la banquina), midiendo como en un equipo lento (`medir_equipo.gd --holgura 2.5`, tres corridas de cada lado, mediana de la vista en milisegundos):

| | Alta | Baja | Mínima |
|---|---:|---:|---:|
| Antes, detrás de la carga | 3,72 · 3,75 · 4,47 | 2,85 · 2,85 · 2,87 | 2,85 · 2,95 · 2,96 |
| Después, detrás de la carga | 3,11 · 3,19 · 4,15 | 2,25 · 2,26 · 3,08 | 2,95 (una) |
| Antes, con «Detectar» | 4,24 · 4,30 · 5,03 | 3,95 · 4,09 · 4,13 | 3,37 · 3,47 · 3,88 |
| Después, con «Detectar» | 3,76 · 4,58 · 4,61 | 2,52 · 2,94 · 3,29 | 2,33 · 2,68 · 3,18 |

Son 24 cuadros por perfil y se mueven mucho de una corrida a otra; la mediana de Baja pasa de 2,85 a 2,26 ms detrás de la carga y de 4,09 a 2,94 con «Detectar». Las seis corridas eligieron Baja o Mínima, como tenían que elegir. Mínima sigue sin separarse de Baja en esta máquina (lo que agrega es menos píxeles, y acá los píxeles sobran): que alivie en una placa integrada de verdad **no está verificado**.

Lo que se ve distinto en Baja y Mínima: desde más de 15 m (la banquina, la ruta, la portada) no se dibujan las cosas chicas de las góndolas ni del mostrador; los muebles, las heladeras, los carteles, las luces y todo lo que emite siguen ahí. Se miró un cuadro de cada vista; **ninguna persona lo jugó**.

## 12. Lo que queda

Sin hacer, con lo que se sabe de cada cosa:

1. **Medir en Windows y en una placa integrada.** Todo este informe es de una Mac donde el cuadro más caro dura 7,0 ms. Las llamadas de dibujo bajaron entre un 18 y un 46 % en las vistas pesadas; cuánto es eso en milisegundos en una Intel UHD no se sabe.
2. **La tarde en Alta sigue siendo lo más caro**: 1.307 y 1.594 llamadas. Lo que queda son las dos sombras. Opciones: que el foco de la caja no proyecte de día tampoco en Alta (se ve: es una decisión de arte), o darle `shadow_caster_mask` para que sólo proyecte lo grande.
3. **Lo que se agarra**: 75 a 100 llamadas por vista del salón. Cada objeto quedó en una malla lisa más sus etiquetas (un material por marca). Con las etiquetas en el atlas común y las lisas en MultiMesh por forma bajaría a un tercio; es tocar `objetos.gd` y `mostrador.gd` a fondo.
4. **Las letras**: 47 a 81 `Label3D` por vista, una llamada cada una (40 son del playón: precios, surtidores, carteles). Se podrían hornear a una textura por cartel.
5. **Las cajas que emiten luz** (49 a 80 por vista): casi todas están guardadas en variables porque la corriente las prende y las apaga, así que el fundido no las toca. Juntarlas por circuito pide tocar `corriente.gd`.
6. **Las cinco entradas de tramo de 23 a 40 ms** que el recorrido de Empezar no alcanza a ver. No empeoraron; siguen ahí.
7. **La ayuda de pantalla por evento** (`pista()`, unos 40 µs por paso) y la cinemática del perro cuando está quieto.
8. **El segundo arranque en Windows**, con los programas ya compilados en la caché del controlador.

## 13. Archivos y cómo repetir

En [rendimiento/](rendimiento/):

| Archivo | Qué es |
|---|---|
| `antes_alta.csv`, `antes_media.csv`, `antes_baja.csv` | `medir_rendimiento.gd --presupuesto` sobre `c2ad36a`. El de Media tiene las cargas contaminadas (ver Condiciones) |
| `despues_alta.csv`, `despues_media.csv`, `despues_baja.csv` | Lo mismo con el código final. Las tres salieron con código 0 contra los topes nuevos |
| `tramos.csv` | Las 81 filas en las tres calidades: llamadas y peor cuadro de entrada, antes y después |
| `perfil_cpu_antes_*.csv`, `perfil_cpu_despues_*.csv` | `perfil_cpu.gd` en Alta y Baja: microsegundos por sistema y situación, y los conteos |
| `perfil_dibujo_antes_alta.csv`, `perfil_dibujo_despues_*.csv` | `perfil_dibujo.gd`: superficies por sistema y por clase en 14 vistas |
| `tirones_despues_alta.csv`, `tirones_despues_media.csv` | `medir_tirones.gd --pasadas 2` |
| `larga_antes.csv`, `larga_despues.csv` | La sesión larga, minuto a minuto |
| `comparacion/` | Seis vistas sin fundir y fundidas, del mismo código (Alta), y la portada y el frente desde la ruta en Baja |

```sh
caffeinate -d perl -e 'alarm shift; exec @ARGV' 900 "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd -- --presupuesto --calidad Media --csv /tmp/rendimiento.csv
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/perfil_cpu.gd -- --csv /tmp/perfil_cpu.csv
"./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/perfil_dibujo.gd -- --csv /tmp/perfil_dibujo.csv --sombras
/Applications/Godot.app/Contents/MacOS/Godot --path juego --headless --fixed-fps 30 --script res://medicion/medir_rendimiento.gd -- --larga --minutos 45 --velocidad 4
TN_FUNDIR_ESTRICTO=1 python3 herramientas/verificar_demo.py --paralelo 6
python3 herramientas/verificar_demo.py --solo prueba_rendimiento
```

Los topes de `PRESUPUESTO` en `medir_rendimiento.gd` bajaron a lo medido más un 12 a 20 % y la tarde tiene los suyos (`tarde_shop` 1.500, `tarde_llegada` 1.800, con 12 ms de p95). Si otro paquete suma dibujo a una vista y pasa un tope, primero hay que mirar con `perfil_dibujo.gd --detalle` si lo nuevo quedó fundido.
