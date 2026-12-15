# Rendimiento 0.9 — calidad gráfica, precalentado, pool de audio y presupuesto vigilado

Aplica las prioridades de [RENDIMIENTO-0.7.md](RENDIMIENTO-0.7.md) con mediciones antes y después. Todo se midió en la Mac de desarrollo (Apple M4 Pro, GL sobre Metal) con ventana de 1152 × 648, sin vsync y con `--always-on-top`. **La PC Windows con video integrado todavía no se midió**: lo más cercano acá es la calidad Baja (sin multimuestreo, vista al 75 %, sin sombras), que es lo que va a elegir el juego en esa placa.

## 1. Qué cambió

| # | Cambio | Dónde |
|---|---|---|
| 1 | **Calidad gráfica Alta / Media / Baja** en Ajustes («Calidad gráfica»), guardada en `ajustes.cfg` (`calidad`). Por defecto Alta; en el primer arranque, o con un `ajustes.cfg` viejo sin la clave, elige Baja si `RenderingServer.get_video_adapter_name()`/`get_video_adapter_vendor()` parecen integrados (Intel que no es Arc, APU de AMD, render por software). «Restablecer» vuelve a la sugerida. | `ajustes.gd` (`CALIDADES`, `sugerida`, `calidad`), `turno.aplicar_calidad`, `clima.densidad`, `copy/textos.md` |
| 2 | **Precalentado de sombreadores** durante la carga: una copia diminuta de cada material del árbol (también lo oculto: la gente, los carteles lejanos, lo de las 03:12) se dibuja delante de la cámara en tres juegos (sin luces, con una omni, con una omni con sombra) y un cuadro más con el rayo. La vista queda tapada esos cuadros. Registro reutilizable `g.precalentar(material, malla)` para lo que se crea en pleno juego (inquietud.gd y lo que venga). | `taller.gd` (`precalentar`, `calentar`), `turno.precalentar`, `clima.calentar_rayo` |
| 3 | **Pool de audio**: golpes, efectos con posición, pisadas, truenos y sonidos del cuerpo reusan fuentes con tope por canal (`VOCES`, `VOCES_2D`; si se llena, se corta la más vieja). Las letras de los diálogos van en **un** reproductor con polifonía 3 y un `AudioStreamRandomizer` por voz. Las voces del perro siguen con fuente propia porque `perro.gd` las guarda, las cuenta y las libera. | `audio.gd` (`_uno`, `_uno_2d`, `voz`) |
| 4 | **`objetos._physics_process` recorre solo los despiertos** (más la mano), con `sleeping_state_changed` y un barrido liviano cada 4 ticks para lo que otro script despierta, descongela o muestra a mano. | `objetos.gd` |
| 5 | **Menos llamadas de dibujo**: capas de dibujo por habitación (gomería entera, interior del baño y del depósito) que la cámara activa apaga cuando las paredes las tapan (`turno.habitaciones`, sin tocar `visible`); rango de visibilidad de los `Label3D` según el alto de la letra (se cortan cuando ocupan menos de un píxel); `g.fundir` en `playa.gd`. | `turno.gd`, `playa.gd` |
| 6 | **Presupuesto vigilado**: `medir_rendimiento.gd --presupuesto` barre las 21 etapas desde una carga limpia (peor cuadro del segundo siguiente, tope `ETAPA_MAX` = 50 ms), mide las vistas (ahora también `campo` y `pueblo`, antes de las 03:12) sobre un turno recargado, separa las llamadas de dibujo de la vista de las de todo el cuadro, acepta `--calidad` y usa un `ajustes.cfg` propio. | `medicion/medir_rendimiento.gd`, CLAUDE.md (Pruebas) |

### Calidades

| | Alta | Media | Baja |
|---|---|---|---|
| Multimuestreo | 4x | 2x | no |
| Vista | 576 × 324 | 576 × 324 | 432 × 243 (75 %) |
| Sombras (foco de la caja y rayo) | sí | sí | no |
| Lluvia (gotas) | 100 % | 70 % | 45 % |
| Pasto de las afueras (matas) | 100 % | 60 % | 35 % |
| Distancia de lo lejano de las afueras | 100 % | 80 % | 60 % |

Alta es el juego tal como estaba: no cambia nada del look.

## 2. Cómo se midió

```
perl -e 'alarm shift; exec @ARGV' 500 "./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
    --script res://medicion/medir_rendimiento.gd -- --presupuesto [--calidad Alta|Media|Baja] [--csv capturas/rendimiento-0.9/alta.csv]
```

El «antes» es la 0.8.4 (commit `6fc5bcb`) en un worktree aparte con **el mismo script de medición** de esta versión. ¹ La «Baja simulada» del antes es `--msaa 0 --escala .75` (lo único que se podía bajar entonces). Los CSV están en `capturas/rendimiento-0.9/`.

## 3. Mediciones

### Vistas: ms medio / p95 / peor cuadro / llamadas de dibujo de la vista

| Vista | Antes · Alta | Antes · Baja simulada¹ | 0.9 · Alta | 0.9 · Media | 0.9 · Baja |
|---|---:|---:|---:|---:|---:|
| portada | 5,68 / 6,49 / 11,93 / 868 | 5,53 / 7,08 / 14,89 / 868 | 5,46 / 7,22 / 13,82 / 807 | 5,54 / 6,50 / 12,37 / 803 | 4,58 / 6,60 / 11,21 / 800 |
| shop | 4,20 / 5,06 / 7,99 / 549 | 4,00 / 5,84 / 7,79 / 549 | 4,18 / 4,75 / 7,61 / 542 | 4,14 / 5,24 / 7,93 / 538 | 3,46 / 4,35 / 8,70 / 532 |
| gondolas | 3,30 / 4,89 / 9,96 / 300 | 2,86 / 4,38 / 11,81 / 299 | 3,33 / 5,05 / 7,03 / 293 | 3,07 / 4,78 / 12,63 / 291 | 2,56 / 3,97 / 12,40 / 287 |
| playon | 2,26 / 3,81 / 6,03 / 114 | 1,97 / 3,47 / 10,44 / 114 | 2,33 / 3,99 / 9,83 / 113 | 2,07 / 3,38 / 9,80 / 107 | 1,90 / 3,33 / 7,31 / 103 |
| deposito | 2,38 / 3,76 / 10,03 / 97 | 2,16 / 4,09 / 5,90 / 97 | 2,38 / 3,85 / 14,88 / 97 | 2,15 / 3,06 / 5,84 / 89 | 1,86 / 3,53 / 12,23 / 83 |
| bano | 4,84 / 7,04 / 14,38 / 673 | 4,51 / 6,24 / 12,60 / 674 | 4,30 / 5,41 / 8,89 / 559 | 4,07 / 5,17 / 10,55 / 557 | 3,69 / 5,33 / 10,49 / 554 |
| gomeria | 2,11 / 3,75 / 37,78 / 81 | 1,92 / 3,98 / 6,41 / 122 | 2,14 / 3,50 / 9,32 / 122 | 1,94 / 3,12 / 6,93 / 118 | 1,82 / 3,45 / 9,27 / 117 |
| campo | 1,86 / 3,55 / 12,88 / 44 | 1,53 / 3,32 / 9,33 / 30 | 1,85 / 3,50 / 8,27 / 33 | 1,62 / 3,18 / 9,26 / 29 | 1,41 / 3,15 / 6,90 / 23 |
| pueblo | 1,62 / 3,25 / 10,22 / 30 | 1,42 / 3,16 / 9,10 / 30 | 1,55 / 3,26 / 5,63 / 30 | 1,42 / 3,15 / 9,35 / 25 | 1,33 / 2,90 / 30,52 / 14 |
| climax_caja | 5,56 / 9,64 / 14,96 / 868 | 4,53 / 6,37 / 9,81 / 667 | 4,68 / 6,56 / 12,50 / 661 | 4,72 / 6,50 / 8,20 / 693 | 4,53 / 6,71 / 12,43 / 676 |
| climax_playon | 2,44 / 4,11 / 10,42 / 107 | 2,30 / 3,90 / 6,06 / 114 | 2,44 / 3,79 / 9,49 / 107 | 2,25 / 3,50 / 9,42 / 100 | 2,38 / 4,95 / 9,12 / 89 |

### Render CPU de la vista (ms)

| Vista | Antes · Alta | Antes · Baja simulada¹ | 0.9 · Alta | 0.9 · Media | 0.9 · Baja |
|---|---:|---:|---:|---:|---:|
| portada | 3,49 | 3,23 | 2,99 | 3,25 | 2,69 |
| shop | 2,29 | 2,12 | 2,34 | 2,23 | 1,85 |
| gondolas | 1,47 | 1,28 | 1,46 | 1,38 | 1,16 |
| playon | 0,79 | 0,69 | 0,81 | 0,73 | 0,67 |
| deposito | 0,76 | 0,66 | 0,76 | 0,67 | 0,56 |
| bano | 2,76 | 2,68 | 2,48 | 2,29 | 1,99 |
| gomeria | 0,71 | 0,64 | 0,76 | 0,70 | 0,64 |
| campo | 0,60 | 0,40 | 0,54 | 0,47 | 0,38 |
| pueblo | 0,43 | 0,33 | 0,40 | 0,38 | 0,28 |
| climax_caja | 3,02 | 2,48 | 2,44 | 2,58 | 2,42 |
| climax_playon | 0,74 | 0,70 | 0,72 | 0,70 | 0,72 |

### Peor cuadro del segundo que sigue a cada cambio de etapa (ms)

| Etapa | Antes · Alta | Antes · Baja simulada¹ | 0.9 · Alta | 0.9 · Media | 0.9 · Baja |
|---|---:|---:|---:|---:|---:|
| intro | 7,9 | 46,7 | 7,9 | 7,7 | 6,7 |
| relevo | 119,0 | 124,1 | 37,4 | 36,1 | 12,8 |
| saludo | 33,7 | 33,7 | 9,6 | 10,2 | 12,4 |
| importe | 8,2 | 10,7 | 5,7 | 6,5 | 5,7 |
| caja | 12,0 | 12,3 | 12,2 | 12,1 | 11,0 |
| favor | 9,8 | 10,6 | 10,0 | 9,0 | 7,0 |
| ruben | 125,6 | 131,7 | 7,4 | 9,7 | 8,3 |
| tareas | 10,9 | 11,0 | 10,6 | 9,5 | 7,9 |
| cierre | 9,1 | 7,9 | 8,2 | 7,6 | 6,2 |
| partida | 14,9 | 14,5 | 14,1 | 13,1 | 12,8 |
| monitor | 38,6 | 39,1 | 14,5 | 13,7 | 9,5 |
| visita | 41,7 | 42,8 | 43,1 | 42,3 | 33,4 |
| llamada | 13,1 | 14,9 | 14,4 | 13,4 | 11,4 |
| perdida | 12,9 | 9,5 | 10,0 | 10,2 | 16,6 |
| duda | 10,2 | 12,4 | 11,4 | 12,5 | 9,4 |
| espera | 11,2 | 12,8 | 11,3 | 13,7 | 10,5 |
| golpes | 9,6 | 9,9 | 11,7 | 10,2 | 9,9 |
| refugio | 14,3 | 13,7 | 14,8 | 15,1 | 12,8 |
| ayuda | 10,2 | 10,6 | 10,4 | 9,5 | 9,3 |
| planilla | 13,5 | 13,2 | 14,0 | 13,4 | 12,5 |
| arqueo | 13,2 | 11,7 | 13,0 | 14,7 | 11,2 |
| **peor de todas** | **125,6** | **131,7** | **43,1** | **42,3** | **33,4** |

### Carga y tirones (ms)

| | Antes · Alta | Antes · Baja simulada¹ | 0.9 · Alta | 0.9 · Media | 0.9 · Baja |
|---|---:|---:|---:|---:|---:|
| Escena armada | 1157 | 1046 | 1085 | 1096 | 1061 |
| Primer cuadro dibujado | 4989 | 4800 | 5382 | 5389 | 5516 |
| Peor de los primeros 90 cuadros² | 45,1 | 58,9 | 1127,2 | 1118,2 | 1019,1 |
| Tirón de_madrugada (llamada + dos cuadros) | 7,0 + 8,4 | 7,1 + 4,5 | 7,0 + 4,3 | 7,1 + 4,3 | 6,9 + 7,4 |
| Tirón salto 03:12 (tarde) (llamada + dos cuadros) | 26,8 + 22,2 | 26,6 + 19,3 | 27,3 + 19,7 | 26,6 + 19,6 | 26,8 + 20,9 |
| Tirón relámpago cerca (llamada + dos cuadros) | 0,0 + 7,0 | 0,0 + 8,6 | 0,0 + 6,8 | 0,0 + 6,6 | 0,0 + 4,3 |


² En la 0.9 ese número incluye los cuadros del precalentado, que pasan **con la vista tapada**, como parte de la carga (ver 4.1).

## 4. Lectura

1. **Tirones de etapa: de 120–130 ms a menos de 45 ms.** El relevo (aparece Sergio) y Rubén (aparece en el depósito) compilaban sombreadores en pleno juego: 119 y 126 ms en Alta. El monitor y el saludo, 39 y 34 ms. Con el precalentado quedan en 37, 7, 15 y 10 ms. El peor de las 21 etapas baja de 126 a 43 ms en Alta y a 33 ms en Baja.
   - **Costo**: la carga dura ~1,1 s más en la Mac (el primer cuadro sale a ~5,4 s en vez de ~5,0 s y después hay ~1,1 s de vista tapada mientras compila). En una iGPU va a ser más la primera vez; Godot guarda los sombreadores compilados en `user://shader_cache` y los drivers de Windows los cachean, así que los arranques siguientes deberían ser más cortos. **Hay que confirmarlo en la PC con video integrado.**
   - **Queda**: la visita (hombre en la ventanilla) sigue en ~43 ms la primera vez. No cambia con el precalentado. En una sonda no apareció cuando antes pasaron seguidos la ventanilla, dos relámpagos y el ladrido del perro, pero sí con cualquiera de ellos solo. No se aisló. En una corrida en Media (de tres en total entre Media y Alta) Rubén y el monitor dieron 61 y 64 ms; la repetición dio 10 y 14 ms. Puede ser un relámpago al azar que cae en esa etapa con una combinación de luces que el precalentado no cubre (el rayo se calienta solo con el juego de copias sin luces, para no duplicar la carga). Queda anotado para medir en la PC objetivo.
   - El salto a las 03:12 del panel F1 (`tarde()`) cuesta ~30 ms de GDScript: es una llamada de desarrollo, se anota aparte y no entra en el tope de etapas.
2. **Llamadas de dibujo.** Baño visto desde el pasillo: 673 → 559 (la gomería entera y el interior del depósito ya no se dibujan desde ahí). Portada: 868 → 807 (uno de los seis planos está adentro del shop). Clímax en la caja: 868/667 → 661 (el «antes» varió entre corridas). El shop, las góndolas y el playón casi no cambian: lo que dibujan se ve de verdad (playa, objetos, el perro con 49 mallas, góndolas). La gomería tiene 122 en las dos versiones salvo en una corrida del antes (81).
3. **Calidad Baja en la Mac**: el cuadro medio baja ~15 % (shop 4,18 → 3,46 ms, baño 4,30 → 3,69, portada 5,46 → 4,58). En la Mac el cuello es la CPU, así que el multimuestreo y la escala casi no se notan; en una iGPU, donde el límite es el ancho de banda y las pasadas de sombra, se espera bastante más. Media queda entre las dos.
4. **Audio**: ya no se crea ni se libera un reproductor por golpe, efecto, pisada o letra. Antes cada diálogo agregaba y sacaba un nodo por letra (34–48 por segundo). Ahora hay como máximo 14 fuentes 3D de efectos, 3 de pisadas, 4 de alertas, 5 de ambiente y 4 + 3 sin posición, creadas a demanda, más el reproductor de letras.
5. **Objetos**: el bucle de física ya no lee ni escribe metas de los ~50 cuerpos en cada tick; solo de los despiertos. En la Mac la diferencia no se ve en el cuadro medio (el desglose de la 0.7 daba 0,81 ms para todo `objetos`, física incluida).

## 5. Presupuesto vigilado

`--presupuesto` sale con código 1 si:

- una vista pasa su tope de p95, llamadas de dibujo o peor cuadro (`PRESUPUESTO`, ahora también `campo` y `pueblo`);
- un tirón (llamada más dos cuadros) pasa `TIRON_MAX` = 60 ms;
- el peor cuadro del segundo que sigue a una etapa pasa `ETAPA_MAX` = 50 ms;
- o la ventana no dibujó (la medición no vale).

Correrlo en cada versión, junto con la batería de CLAUDE.md, y guardar el CSV en `capturas/<versión>/`. Cuando haya números de Windows, sumar una tabla de topes por plataforma.

## 6. Pendiente

- **Medir en la PC Windows con video integrado** (exportar con el preset «Windows» y correr el script con `--csv`). Confirmar que Baja queda en 60 FPS y cuánto tarda la carga con el precalentado la primera vez y las siguientes.
- La visita bajó a 20–33 ms en Alta y ~23 ms en Media (ver 7); el relevo sigue en ~36 ms en Alta y Media (sombras: en Baja da ~10 ms). Los dos quedan bajo `ETAPA_MAX`.
- Más llamadas de dibujo: el perro (49 mallas), los `Label3D` de la playa (55 desde la caja, la mayoría legibles) y las góndolas. Culling por oclusión (`OccluderInstance3D`) quedó sin probar: necesita separar paredes de vidrios.
- Lluvia en `GPUParticles3D` o MultiMesh (prioridad 9 del plan 0.7) y apagar lo que no se ve detrás de pantallas opacas (prioridad 10).

## 7. Integración con luces.gd

Medido con la rama integrada (rendimiento + luces), ventana de 1152 × 648, sin vsync, sin otro Godot abierto. Cada calidad llega a `luces.gd` por `turno.aplicar_calidad` (glow, ajustes de color, reflejo plano, gotas, luces de color y brillo de vidrios).

**La visita**: el relámpago cercano de las 03:17 es fijo (`episodio.cambio`) y cae sobre el shop con la omni con sombra de la caja prendida. Esa variante (sombra direccional más omni con sombra) no se precalentaba: el rayo se calentaba solo con el juego de copias sin luces. En Baja (sin sombras) la visita daba 9 ms; sin `luces.gd`, 107 ms en Alta. Ahora el rayo se calienta con los tres juegos. A cambio, el cuadro tapado de la carga pasa de ~1,2 s a ~1,6–2,1 s.

| Peor cuadro (ms) | Alta antes | Alta | Media antes | Media | Baja antes | Baja |
|---|---:|---:|---:|---:|---:|---:|
| relevo | 34,4 | 36,0 | 34,2–77,7³ | 36,0 | 14,4 | 10,1 |
| visita | 45,0 | 19,9–32,5 | 41,5–93,0³ | 22,8 | 8,6 | 10,2 |
| peor de las 21 etapas | 45,0 | 36,0 | 44,8–93,0³ | 36,0 | 15,6 | 17,7 |
| salto 03:12 (llamada + dos cuadros) | 27,7 + 23,9 | 29,3 + 24,8 | 26,8 + 22,4 | 28,3 + 26,1 | 26,9 + 17,8 | 31,3 + 22,3 |
| playón (ms medio / peor) | 2,94 / 7,6 (espejo) | 3,39 / 7,8 (espejo) | 2,46 / 12,4 | 2,85 / 11,1 | 1,88 / 8,1 | 1,74 / 5,6 |
| shop (ms medio / peor) | 4,92 / 20,5 | 4,98 / 25,4 | 4,24 / 15,0 | 5,00 / 9,2 | 3,38 / 6,5 | 3,72 / 18,0 |

³ Tres corridas en Media antes del arreglo: una con 77,7 / 93,0 y un peor cuadro de 82,9 ms en `campo` (ruido de la Mac, no se repitió), dos con 34–35 / 41–45.
