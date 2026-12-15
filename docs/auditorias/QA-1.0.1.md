# Turno Noche · QA de la 1.0.1: trabas, guardado y romper a propósito

**Contiene spoilers.** Rama `t3/1.0.1-qa`, desde `t3/1.0.1` (`969f381`).

El objetivo es que nadie quede trabado, que nadie pierda 20 minutos de miedo por cerrar el juego y que romper el mundo a propósito no rompa la ficción. Cada cambio de abajo tiene su repro, su arreglo y la prueba que lo verifica.

## Decisiones

- **Arqueo (03:33, «Seguí trabajando»).** El final llega solo. Mientras tanto, el hombre golpea el vidrio cada 45 s y aparece «Seguía parado contra el vidrio. No había parpadeado.». A los 150 s (`ARQUEO_SOLO`) Nico piensa «No me moví de la caja. Afuera empezaba a clarear.» y a los 6 s llega el final `seguir`. No hay objetivo en pantalla: quedarse quieto frente al hombre también es una forma de terminar el turno. «Todavía no» sigue funcionando, pero no reinicia la cuenta.
- **Retomar después de un final.** `terminar()` borra el punto de reanudación, así que la portada vuelve a ofrecer solo «Empezar la historia». Retomar a las 03:29 para ver otro final no tiene sentido narrativo, y el viejo «Retomar a las 03:12» después del amanecer confundía. Con el panel F1 (ensayo) no se borra nada.
- **Puntos automáticos.** Un solo archivo (`user://turno02.cfg`) guarda el último punto. El único enganche está en `cambio()`: `if activo and nueva in PUNTOS: guardar(nueva)`.

  | Punto | Etapa | Hora que muestra la portada | Qué se restaura |
  |---|---|---|---|
  | Después del relevo | `turno` | la del momento (≈ 00:49) | lista, mate, mostrador, afueras, inquietud, puertas y banderas |
  | Después del descanso (la alarma ya se decidió) | `tareas` | 01:52 | lo mismo, más el Renault en el descanso, la venta de Mariana cobrada y el cajón de envases |
  | Antes de las 03:12 | `salto` | 03:12 | el retomar de siempre (`tarde()`) |
  | Después de las 03:12, antes de los golpes | `espera` | 03:29 | el mundo de las 03:12, el hombre en el vidrio (o donde lo dejó el relevo anunciado), Mariana en la chapa, la tormenta y todas las decisiones del clímax |

  El café de las 02:05 ya no llama a `guardar()`: lo hace el enganche. La portada dice «Retomar a las {hora}» (`portada.retomar`). Al retomar aparece un cartel de 3 s con la hora y «La noche seguía donde la había dejado.» (`portada.retomado`), salvo en las 03:12, que conserva el portazo de siempre.
- **Banderas.** `BANDERAS` lista todo lo que cruza el guardado: `programada`, `sono`, `conto`, `callado`, `revelo_el`, `encaro`, `charla_viaje`, `mirado_renault`, `consulte_vale`, `le_pregunte`, `anuncie_relevo`, `protegi_vale`, `pidio`, `abrio` e `intentos`. Se guardan con `get()` y vuelven con su tipo. Los otros paquetes suman las suyas en el diccionario `marcas` (de `episodio.gd`), que se guarda entero, sin tocar `guardar()`. También se guardan `llamadas` y el estado de cada puerta.
- **Versión del archivo.** La sección `[partida]` lleva `version=2`, `juego` (la versión del juego que guardó), `punto` y `hora`. Un archivo sin versión es de la 0.9 o de la 1.0 (las dos guardaban solo antes de las 03:12) y se migra explícitamente en `migrar()`. La 1.0 se distingue porque tiene `charla_viaje`. Un archivo roto, de una versión desconocida o con un punto que no existe se borra, y la portada avisa una vez: «La partida guardada era de otra versión y no se pudo retomar.» (`portada.guardado_descartado`). Los archivos fijos de ejemplo están en `juego/pruebas/datos/turno02_0.9.cfg` y `turno02_1.0.cfg`.
- **Pruebas que recargan la escena.** `episodio.preparar()` toma `tn_partida` y `tn_ritmo` de los metadatos del árbol, igual que `ajustes.gd` toma `tn_archivo_ajustes`. Así una prueba puede salir a la portada de verdad (`j.salir(true)`, que recarga la escena) sin tocar la partida ni el CSV del jugador.

## Trabas y arreglos

| # | Repro | Esperado / obtenido | Arreglo | Verificación |
|--:|---|---|---|---|
| 1 | F1 → «Respuesta» (duda, 03:27). No volver a la ventanilla por 300 s. | E: el mundo insiste y la noche sigue. O: el hombre se pega al vidrio a los 10 s, golpea una vez a los 18 s y la etapa queda clavada para siempre: `insistir()` no tenía caso para `duda`. | `insistir()` suma `duda`: golpe en el paño, voz del hombre y «—Maestro… ¿Quién era?». Red en `avanzar`: a los `DUDA_RED` (120 s), o a los `DUDA_ESCONDIDO` (30 s) fuera del salón del shop, «Dejó de golpear…» y `seguir_duda(false)`. Se anota `red:duda` en el CSV. | `prueba_romper` (trabas): sigue sola en ≤ 125 s y llega a la alarma a las 03:29. Escondido en el depósito, sigue en ≈ 31 s. |
| 2 | F1 → «Seguí trabajando» (arqueo). 300 s sin tocar nada. | O: 300 s quieto, sin nada. | Ver Decisiones. | `prueba_romper`: llega a `fin` y a la pantalla de cierre. `--historia --quedarse` termina en el diario. |
| 3 | F1 → «Ventanilla» (visita) y esconderse en el depósito. | O: los golpes en la ventanilla se repiten para siempre. También en `agua` y en `termo` antes de la ronda. | A la tercera insistencia (`INSISTE_HASTA`), `red_llamada()`: el hombre queda mirando y a las 03:23 suena el fijo. | `prueba_romper` y `--historia --quedarse`. |
| 4 | F1 → «Sin atender» (perdida) y no ir a la chapa. | O: Mariana llama para siempre (QA-0.8.3, bug 3). | A la tercera insistencia el hombre vuelve a golpear el vidrio y pasa a `duda` (03:27). | Ídem. |
| 5 | F1 → «Dos golpes» (golpes), sin pedir ayuda y sin ir a la chapa. | O: dos golpes cada 45 s para siempre (QA-0.8.3, bug 3). | A la tercera insistencia pasa lo mismo que con «Dejar la puerta cerrada»: Mariana se aleja, él vuelve al vidrio y la etapa pasa a `arqueo` con el texto de `madrugada.quieto`. Si ya pidió ayuda, sigue la red de antes (retirada a los 40 s). | Ídem. |
| 6 | Golpes → «Abrirle» y no cerrar la chapa. | O: Mariana espera `—Cerrá, por favor.` para siempre. | A la tercera insistencia la cierra ella («Mariana cerró la chapa ella misma.»), nunca sobre Nico ni sobre lo que tiene en la mano (`edificio.mover`). | `prueba_romper`: llega al refugio con la chapa cerrada. |
| 7 | Refugio sin hablarle a Mariana. | O: «—Nico…» para siempre. | A la tercera insistencia, si Nico está adentro, le habla ella (`accion("mariana")`). | `prueba_romper`: se abre la charla `protegida` y sigue a `ayuda`. |
| 8 | Revolear un balde para que quede justo detrás de un alambrado o de un borde de las afueras, en el metro de piso que sobra después de la pared invisible. | E: vuelve. O: queda dormido en (0, 0.08, -75.8), sin forma de alcanzarlo. Lo mismo en los bordes de la ruta, del pueblo y del oeste. Con una herramienta, la lista se traba. | `objetos.gd`: lo que se duerme fuera de `afueras.dentro()` vuelve a su lugar, como lo que cae del mapa o queda sobre el techo. Lo del mate vuelve a la mesada (`mate.volver`). | `prueba_romper` (revolear): cuatro bordes y un control de que ningún objeto arranca fuera de lo caminable. |
| 9 | `--historia --desorden`: tanques y góndola antes que la basura y el piso. | E: el CSV anota `lista:tareas`. O: nunca se anotaba, porque la lista ya estaba completa al entrar al tramo. | `cambio()`: si el tramo `turno` o `tareas` llega con todo hecho, se anota `lista:<tramo>` al entrar. **Tocado por qa** (telemetría, paquete directores). | `--historia --desorden`: 0 errores. |
| 10 | Cargar un `turno02.cfg` de la 0.9 o de la 1.0. | Antes se aceptaba sin saber de qué versión era. | `migrar()` explícito y aviso para los que no se entienden. | `prueba_guardado`: 0.9 y 1.0 retoman con alarma, charla, gomería, lista, ventas, inquietud y tiempo jugado. La 1.0 se juega hasta el amanecer. La versión 99 y un archivo roto se descartan. |
| 11 | Terminar la historia y volver al título. | O: seguía «Retomar a las 03:12». | `terminar()` borra el punto. | `prueba_guardado`: después del final no se ofrece retomar. |

## Pruebas nuevas

- `pruebas/prueba_guardado.gd`: carga los archivos fijos de la 0.9 y la 1.0 y descarta uno de versión futura y uno roto. Juega la noche de corrido desde la portada, sale a la portada y retoma en la duda, los golpes, el refugio, en pleno diálogo y en los carteles del final. Carga cada punto automático en una escena recién abierta y termina la historia desde ahí, con los dos finales. Al retomar comprueba que no se dupliquen ventas, tareas, eventos de inquietud ni personajes a la vista, y que vuelvan las banderas.
- `pruebas/prueba_romper.gd`: incluye las sondas de trabas (duda, arqueo, visita, perdida, golpes, entrada y refugio) y la pila de balde, escoba y conos contra la marquesina y la pared del shop (Nico no se apoya en lo suelto: su máscara no incluye la capa 4). Revolea desde el alambrado del campo, el borde de la ruta, la banquina, el borde del pueblo, el oeste y el costado del playón, y prueba el camión en tres carriles y el Renault estacionando sobre Nico. Pausa, Esc, celular y F11 en un gesto, una puerta, la escucha de las 03:29, la charla con Mariana y la transición del título. También cubre la herramienta en la mano al llegar Mariana, el balde en la mano con Rubén, el trapeador en el vano de la chapa con viento, algo en la mano al café de las 02:05, el duplicado del vale y la ronda del hombre con pausa, y los controles cambiados a IJKL en pleno juego.
- `pruebas/piloto.gd`: juega la historia solo desde cualquier etapa (lo usan las dos pruebas). El camionero tiene su propia prueba y el piloto lo saltea.
- Rutas nuevas de `prueba_historia.gd`:
  - `--sin_atender`: no atiende a Sergio (dos llamadas), al número equivocado ni a Mariana a las 03:23, y silencia la alarma apenas suena, saliendo de la escucha de las 03:29.
  - `--desorden`: hace la lista al revés del papel.
  - `--quedarse`: se esconde en el depósito desde que el hombre golpea la ventanilla, no atiende nada y la noche termina sola en «Seguí trabajando».

  La ruta «no ir al monitor» es del paquete cctv.

```
perl -e 'alarm shift; exec @ARGV' 590 "./Jugar Turno Noche.command" --headless --fixed-fps 30 --script res://pruebas/prueba_guardado.gd
perl -e 'alarm shift; exec @ARGV' 590 "./Jugar Turno Noche.command" --headless --fixed-fps 30 --script res://pruebas/prueba_romper.gd
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --sin_atender
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --desorden
"./Jugar Turno Noche.command" --headless --fixed-fps 30 -- --historia --quedarse
```

Cada prueba tarda menos de un minuto en esta Mac. `prueba_guardado` juega unos 65 minutos de ficción.

## Resultado

Con 0 fallos o 0 errores y sin mensajes de error de Godot en el registro: `prueba_guardado`, `prueba_romper`, `prueba_objetos`, `prueba_interacciones`, `prueba_salto`, `prueba_copy`, `prueba_tareas`, `prueba_inquietud`, `prueba_mostrador`, `prueba_dev`, `prueba_mate`, `prueba_afueras`, `--prueba`, `--historia` (las tres rutas de siempre) y las tres rutas nuevas.

## Tocado por qa en archivos de otros paquetes

- `pantallas.gd` (marca, cámara, interfaz): agrega `var retomar` con el texto de la opción. La portada la usa cuando existe y la calibración del brillo la reconoce. Son tres líneas aditivas.
- `episodio.gd` `cambio()`: `lista:<tramo>` al entrar con la lista hecha (telemetría, directores).
- `audio.gd` y `inquietud.gd`: solo `gdformat` (commit aparte, `formato de audio e inquietud con gdformat`), porque el trabajo en curso de la 1.0.1 no pasaba `--check`. Si choca con los paquetes sonido o directores, se puede descartar ese commit y volver a formatear después de integrar.
- `copy/textos.md`: claves nuevas `portada.retomar`, `portada.retomado`, `portada.guardado_descartado`, `madrugada.duda.insiste`, `madrugada.duda.se_cansa`, `madrugada.entrada.cerro_ella` y `final.arqueo.solo`. `portada.retomar_03_12` queda como respaldo.

## Para integrar

- El paquete climax suma sus banderas en `marcas` (por ejemplo `h.marcas["algo"] = true`) o, si son variables de `episodio.gd`, las agrega a `BANDERAS`. `guardar()` no hace falta tocarlo.
- `escenas_dev.iniciar` no limpia `sono` ni `tocando`. Después de una sonda que dejó sonar la alarma, el celular dice «Ya pasó la hora» en un salto a «Despertador». Solo afecta al panel F1, y la prueba lo limpia a mano.

## Qué no se cubrió

- La bolsa de basura misma en la mano al llegar Mariana: se probó con la primera herramienta con pose, porque las bolsas las maneja `tareas.gd` fuera de la lista de objetos.
- F11 con ventana real (todo corrió sin ventana), gamepad, Windows y el export.
- El camionero en el piloto: lo cubre `prueba_mostrador`.
