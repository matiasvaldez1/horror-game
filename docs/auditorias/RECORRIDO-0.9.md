# Turno Noche · Recorrido de jugador de la 0.9

**Contiene spoilers.** La partida entera, desde la portada hasta la pantalla final, sobre `t3/090-integracion` (`071f77e`), jugada dos veces por `juego/medicion/recorrido.gd`. El script no usa saltos de escena, `resolver()` ni el panel. Camina con WASD físicas, mira con el mouse, usa E, clic, Q, R, Tab, C y los números, todo mandado a `turno._input`. Las tareas se hacen a mano (bolsas, balde, trapeador, cajas, varilla, planilla, mostrador). La inquietud queda prendida. Lee los diálogos a unas 16 letras por segundo y los papeles a 15. Anota en el registro cada cambio de ayuda, aviso, diálogo y microevento.

- **Jugador eficiente:** hace la lista en orden y espera en la caja. Termina en *Amanecer*.
- **Jugador que explora:** toma mate, sale al playón, juega con Chiquito, lee el cartel de la ruta y recorre la gomería, la utilería del shop y el depósito, el baño y las afueras (el cartel del campo y las colillas detrás del alambrado). Calla con el hombre, le pregunta por la F-100 y se queda quieto detrás de la chapa. Termina en *Seguí trabajando*.

Para correrlo: `"./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/recorrido.gd -- --perfil eficiente --escala 2`. Usa ajustes y partida propios (no muestra «Retomar»). El registro va a `/tmp/rec09/<perfil>.log`. Los de esta corrida están en [recorrido_eficiente.log](../../capturas/0.9/recorrido/recorrido_eficiente.log) y [recorrido_explorador.log](../../capturas/0.9/recorrido/recorrido_explorador.log).

## Release

Exportado con `--export-release "macOS"` a `/tmp/rec09/Turno Noche.app` y firmado con `codesign --force --deep -s -`. La portada del release muestra *Empezar la historia*, *Ajustes* y *Salir* (más *Retomar a las 03:12* si ya hay un guardado). No aparecen *Explorar la estación* ni la línea «F1 Panel de desarrollo», y la ventana no dice (DEBUG). Las dos cosas dependen de `OS.is_debug_build()` (`pantallas.gd:183`, `turno.gd:139`), que en una plantilla release es falso. La pulsación de F1 no se pudo mandar desde afuera: macOS no deja que `osascript` mande teclas ni que `CGEvent` llegue a la ventana. Por eso F1 se verificó por el código y no apretándola en el release. La versión que se ve es **«Prueba 0.8.4»** en la portada y en el cartel final (`project.godot` y el preset siguen en 0.8.4).

## Línea de tiempo

Los tiempos son de juego (reloj ×2 con `--fixed-fps 30`; los de la corrida sin ventana a ×4 coinciden ±5 %). El bot no busca nada: va directo, lee rápido y no se pierde. **Es una cota inferior.** Un jugador nuevo que lee con calma, busca la pileta, el contenedor y la varilla, y se equivoca de caja o de patente, probablemente tarde 1,5 a 2 veces más en el turno y las tareas. Sería un **estimado de 25 a 30 minutos**, no medido.

| Tramo | Hora en pantalla | Eficiente | Explorador | Nota |
|---|---|--:|--:|---|
| Portada + relato | 00:48 | 0:33 | 0:40 | El relato se lee en unos 25 s. |
| Relevo con Sergio | 00:48–00:49 | 1:21 | 1:30 | Cinco líneas, una sola pregunta real. |
| Turno: lista, basura, trapear | 00:49 → 01:17 | 2:27 | 2:47 | Tres viajes al contenedor. Mariana llega 40 a 60 s después de la última tarea. |
| Mariana: saludo → favor | 01:17 → 01:21 | 1:41 | 1:19 | Surtidor, patente, caja, ticket y celular. |
| Descanso y Rubén | 01:21 → 01:52 | 0:58 | 0:58 | La hora corre 29 min en 41 s. |
| Tareas, camionero y fijo | 01:52 → 02:05 | 5:33 | 6:08 | Reponer, tanques y camionero. El explorador además recorre la gomería, la utilería, el baño y las afueras. |
| Cierre | 02:05 | 0:33 | 1:17 | Puertas y café. |
| 03:12 → golpes | 03:12 → 03:30 | 2:00 | 2:42 | Monitor, ventanilla, termo, fijo, duda y alarma. |
| Golpes → final | 03:30 → 06:00 | 1:10 | 1:00 | Chapa, refugio, comisaría y planilla (o arqueo). |
| Carteles del final | 06:00 | 0:20 | 0:32 | |
| **Total** | | **16:37** | **18:56** | El objetivo es de 40 a 45 min. |

Detalle por etapa (las 35) al pie de cada registro.

## Hallazgos para la demo

### Ritmo (lo más importante)

1. **La partida dura menos de la mitad del objetivo.** Incluso explorando dura 19 min de juego (unos 30 estimados para un jugador nuevo), contra los 40 a 45 buscados. Ninguna etapa se traba: todo lo que la historia espera se puede hacer apenas aparece.
2. **De las 03:12 al final hay tres minutos.** Monitor, Renault, ventanilla, termo, fijo, duda, alarma, golpes, chapa, refugio y comisaría pasan seguidos. Entre un diálogo y el siguiente hay de 7 a 30 s. La tensión que arma el turno no tiene dónde quedarse. *monitor* dura 1 s: el Renault vuelve en cuanto se mira la pantalla.
3. **La inquietud casi no se ve.** En las partidas completas pasaron uno o dos microeventos (el fijo que corta, la F-100 de ida, la radio). El jugador eficiente no vio ninguno y el explorador vio uno (la F-100). La hora muerta efectiva dura 2,5 min en el turno y 5 a 6 en las tareas, y la distancia entre eventos es de 60 a 90 s. En una corrida de depuración en la que el bot se trabó 45 min en el turno pasaron 11 eventos. El sistema funciona, pero el ritmo actual no le da lugar.
4. **El descanso de Mariana pasa volando.** De las 01:21 a las 01:50 en 41 s, sin nada que hacer. Es un buen lugar para la hora muerta y está vacío.

### Claridad (dónde un jugador nuevo duda)

5. **Rubén con la chapa abierta.** El eficiente dejó el depósito abierto después de la basura. Rubén llega, salen «Dos golpes en la puerta de chapa» y la etapa pasa directo a *envases* con Rubén a la vista. Se pierde el «fijate bien quién es» que plantea Sergio y que paga el clímax (los dos golpes). Convendría que Rubén cierre o golpee igual.
6. **La ayuda con algo en la mano es larga.** Con cualquier objeto, la línea es «[E] … Clic Tirar · Clic der. Mirar · Z X Girar · T Enderezar · Q Dejar». La acción útil queda perdida al principio de una línea de seis comandos (ver [trapear](../../capturas/0.9/recorrido/efi_07_trapear.png) y [tanques](../../capturas/0.9/recorrido/efi_15_tanques.png)). Sugerencia: mostrar los comandos de manipulación solo las primeras veces o con el clic derecho.
7. **Las cajas se caen en el camino.** Dos veces, en corridas a ×4, la caja de galletitas se soltó sola al pasar por el vano del depósito (el rescate de `objetos.gd` la suelta si queda trabada 0,25 s). No apareció a ×2 con ventana. Un jugador lo vería como «se me cayó», sin aviso.
8. **La heladera del camionero.** En la corrida eficiente con ventana el bot no pudo sacar la Cola-Coca: abrió y cerró la heladera dos veces. El camionero esperó 100 s, dijo «—Dejá, pibe. Paro en Tres Arroyos.» y la noche siguió. Está bien que no trabe. Falta averiguar si a un jugador también le cuesta apuntar a la botella con la puerta a medio abrir.
9. **Lo que funciona.** El orden de la lista («Antes de que venga gente… Después…»), el aviso «[C] Abrir el celular y programar las 03:30.» y las indicaciones del camionero («Los cigarrillos, atrás de la caja; la cola, en la heladera.»). También los avisos que repiten lo que falta cada 90 s y la ayuda del trapeador con barra.

### Miedo: lo que funciona y lo que no

10. **Funciona:** el hombre pegado al vidrio detrás del neón «Abierto 24 hs» ([captura](../../capturas/0.9/recorrido/exp_27_vidrio.png)) y la voz sin nombre detrás de la chapa ([captura](../../capturas/0.9/recorrido/efi_24_dialogo_puerta.png)). También «¿A las tres y media te dijo? Mirá vos.», que da vuelta la alarma. El reproche de Mariana en el depósito y el diario de *Seguí trabajando* ([captura](../../capturas/0.9/recorrido/exp_32_final_cartel3.png)) cierran bien.
11. **No llega a funcionar:** el silencio de las 03:29 (9 s) y la alarma (3 s) quedan apretados entre un diálogo y los golpes. El jugador no llega a registrar que se cortó la radio y que el perro se calló. El susto de la basura («El viento me cerró la tapa en la cara») sale en el primer viaje, a pleno ruido de la tarea.
12. **El final se entiende.** *Amanecer* (comisaría, planilla, «Mariana se fue a las siete, en un remís…») es claro. *Seguí trabajando* deja lo justo: el diario dice que el ex declaró que ella siguió viaje sola.

### Cosas feas y de pantalla

13. **Versión:** la portada y el cierre dicen «Prueba 0.8.4» en una build de la 0.9 (decisión de versión, no se tocó).
14. La captura del contenedor ([captura](../../capturas/0.9/recorrido/efi_06_contenedor.png)) es casi negra salvo la tapa. El foco del contenedor alcanza poco. Encaja con la historia, pero cuesta encontrar el contenedor la primera vez.
15. En el relevo ya se ve «C Celular · Tab Turno» arriba a la derecha, antes de que el celular sirva para algo.
16. «Agarrar  {cosa}» lleva dos espacios (`objeto.agarrar`). Parece a propósito, porque todos los prompts de objetos lo comparten. No se tocó.

### Sonido

El recorrido corre con `--audio-driver Dummy`, así que no se escuchó nada. El registro muestra los avisos sonoros en pantalla («[ Suena el teléfono de la caja ]», «[ Dos golpes en la puerta de chapa del depósito ]», «Me tocaron bocina») en el momento correcto. La mezcla queda para una pasada con audio.

### Bugs

No apareció ningún error ni advertencia de Godot en las cuatro corridas completas (dos con ventana, dos sin). Tampoco apareció ningún bug chico y seguro para arreglar en esta rama. Lo de arriba es de ritmo, diseño o pantalla. El único detalle técnico visto es que el prompt del perro dice «Darle la pelota» un cuadro de más después de dársela (se recalcula en el `_physics_process` siguiente). No se ve en pantalla.

## Capturas

Las del jugador eficiente empiezan con `efi_` y las del que explora, con `exp_`.

| Momento | Captura |
|---|---|
| Portada (debug) y relato | [efi_01](../../capturas/0.9/recorrido/efi_01_portada.png) · [efi_02](../../capturas/0.9/recorrido/efi_02_relato.png) |
| Relevo y Sergio | [efi_03](../../capturas/0.9/recorrido/efi_03_relevo.png) · [efi_04](../../capturas/0.9/recorrido/efi_04_dialogo_rel_caja.png) |
| Solo, contenedor y trapeado | [efi_05](../../capturas/0.9/recorrido/efi_05_solo.png) · [efi_06](../../capturas/0.9/recorrido/efi_06_contenedor.png) · [efi_07](../../capturas/0.9/recorrido/efi_07_trapear.png) |
| Mate y Chiquito | [exp_06](../../capturas/0.9/recorrido/exp_06_mate.png) · [exp_09](../../capturas/0.9/recorrido/exp_09_perro.png) |
| Mariana, favor y celular | [efi_09](../../capturas/0.9/recorrido/efi_09_dialogo_pedido.png) · [efi_11](../../capturas/0.9/recorrido/efi_11_favor.png) · [efi_12](../../capturas/0.9/recorrido/efi_12_celular.png) |
| Rubén | [efi_13](../../capturas/0.9/recorrido/efi_13_dialogo_envases.png) |
| Reponer y tanques | [efi_14](../../capturas/0.9/recorrido/efi_14_reponer.png) · [efi_15](../../capturas/0.9/recorrido/efi_15_tanques.png) |
| Gomería, utilería y afueras | [exp_18](../../capturas/0.9/recorrido/exp_18_gomeria.png) · [exp_19](../../capturas/0.9/recorrido/exp_19_utileria.png) · [exp_22](../../capturas/0.9/recorrido/exp_22_afueras.png) |
| Camionero | [efi_17](../../capturas/0.9/recorrido/efi_17_dialogo_cli_pedido.png) |
| 03:12 y visita | [efi_18](../../capturas/0.9/recorrido/efi_18_0312.png) · [efi_20](../../capturas/0.9/recorrido/efi_20_visita.png) · [efi_21](../../capturas/0.9/recorrido/efi_21_dialogo_agua.png) |
| Duda y vidrio | [exp_27](../../capturas/0.9/recorrido/exp_27_vidrio.png) · [exp_28](../../capturas/0.9/recorrido/exp_28_dialogo_duda.png) · [efi_23](../../capturas/0.9/recorrido/efi_23_espera.png) |
| Chapa, entrada y refugio | [efi_24](../../capturas/0.9/recorrido/efi_24_dialogo_puerta.png) · [efi_25](../../capturas/0.9/recorrido/efi_25_entrada.png) · [efi_26](../../capturas/0.9/recorrido/efi_26_dialogo_protegida.png) |
| Comisaría y planilla | [efi_27](../../capturas/0.9/recorrido/efi_27_dialogo_marcar.png) · [efi_28](../../capturas/0.9/recorrido/efi_28_planilla.png) |
| Final *Amanecer* | [efi_29](../../capturas/0.9/recorrido/efi_29_final_cartel2.png) · [efi_30](../../capturas/0.9/recorrido/efi_30_final.png) |
| Final *Seguí trabajando* | [exp_31](../../capturas/0.9/recorrido/exp_31_final_cartel2.png) · [exp_32](../../capturas/0.9/recorrido/exp_32_final_cartel3.png) · [exp_33](../../capturas/0.9/recorrido/exp_33_final.png) |

## Pruebas

Toda la batería de CLAUDE.md da 0 fallos y 0 errores: las 7 pruebas sueltas, `--prueba`, las tres rutas de `--historia` y los 12 casos del `for`. El único mensaje es el de siempre de `prueba_tareas.gd`, «1 resources still in use at exit», que aparece al salir y no cuenta como fallo. `gdformat --check juego/` y `python3 herramientas/copy.py` quedan limpios. Esta rama no toca código del juego: agrega `medicion/recorrido.gd`, este informe y las capturas.
