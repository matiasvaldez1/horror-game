# Música de «Ahora no» (4.0)

Música para los momentos tensos de los días y para la persecución del sábado. Todo sintetizado por código, sin muestras ni nada descargado. **Tiene spoilers del guion** ([CINCO-DIAS.md](CINCO-DIAS.md)).

| Qué | Dónde |
|---|---|
| Sintetizador y análisis | `herramientas/musica.mjs` |
| Los WAV (9 bucles y 4 piezas) | `juego/musica/` |
| Director | `juego/musica.gd` (nodo `j.musica`) |
| Pruebas | `juego/pruebas/prueba_musica.gd` (el director y los niveles), `prueba_musica_persecucion.gd` (la persecución, tramo por tramo) y `prueba_musica_dias.gd` (los cinco días y los dos finales) |
| Botonera del panel F1 | `juego/medicion/musica_dev.gd` |

```
node herramientas/musica.mjs              # rehace los 13 WAV (determinista: mismas semillas, mismos bytes)
node herramientas/musica.mjs --analizar   # no escribe: mide duración, RMS, nivel con peso A, pico, bandas, costura y grilla
python3 herramientas/verificar_demo.py --solo prueba_musica
```

Después de regenerar hay que volver a importar el proyecto (`Godot --headless --path juego --import`): si no, la prueba falla en «da la vuelta por su primera muestra», porque compara el archivo con lo importado. Si cambia el nivel de una capa, se corrige su renglón en `GAIN` de `musica.gd`: la prueba avisa si una capa se sale de su rango.

## Cómo está pensada

Fría, áspera y sin melodía. Sintetizadores simples (senos, una onda de pulso con pocos armónicos), ruido filtrado y percusión seca, a 22050 Hz y en mono como el resto del juego: el timbre de una consola de 2006 con poco presupuesto. No hay cuerdas, no hay golpes de orquesta y nada termina en un acorde.

Toda la música sale de tres materiales, para que se reconozca sin que se pueda tararear:

- **Un pulso sordo** alrededor de 47 Hz, con el zumbido de sus armónicos hasta 380 Hz (la capa `tension_pulso`, el golpe por compás de la persecución, el final de entregarse).
- **Una célula de dos notas a un semitono**, mi y fa, con un si bemol que la tuerce (el ostinato, el final de huir, los dos graves de la captura).
- **Un hilo agudo que parpadea** como un tubo que falla, entre 4 y 7 kHz (`tension_aguda`, el pitido del corte de luz, el hilo de la captura).

Son **capas verticales**: las de un mismo grupo miden lo mismo en muestras, comparten tempo y son circulares (lo que sale por el final entra por el principio), así que se suman y se quitan sin correrse y sin clic. El director las reproduce con un `AudioStreamSynchronized` por grupo: las mezcla el motor en un solo flujo y no pueden desfasarse.

| Grupo | Tempo | Largo | Muestras |
|---|---|---|---|
| Tensión | 72 por minuto (pulso de 18375 muestras) | 32 pulsos, 26,67 s | 588000 |
| Persecución | 135 por minuto (pulso de 9800 muestras) | 16 compases de cuatro, 28,44 s | 627200 |

Los dos tempos dan un pulso entero en muestras: no hay nada redondeado.

### Tensión (los días)

Entran de a una con `tension(nivel)`. Lo que sigue es lo que hace la síntesis y lo que muestran el espectro y los niveles; **nadie lo escuchó todavía** (ver «Lo que no se pudo comprobar»).

| Nivel | Capa | Qué es | Cómo debería sonar |
|---|---|---|---|
| hasta .25 | `tension_grave` | Dos senos a 36,7 y 37,0 Hz que baten ocho veces por vuelta, su quinta (55 Hz) y los armónicos de 73 a 220 Hz, que son los que llevan la capa: se hinchan y se van cada uno por su cuenta. Abajo, ruido por debajo de 95 Hz. | Un zumbido de transformador, lejos, que casi no se oye: se nota más cuando se va. Queda apenas debajo del aliento de Nico. En parlantes de notebook quedan los armónicos de 110 a 220 Hz. |
| hasta .5 | `tension_pulso` | Cada dos pulsos (1,67 s), un zumbido de 49 Hz que baja a 47, con el segundo armónico por encima de la fundamental, los demás hasta 380 Hz, y un soplo de ruido en 180 Hz. Dieciséis por vuelta, con el acento que cambia. | Una máquina lejos que respira despacio. No es un corazón: es más lento y no tiene doble golpe. |
| hasta .75 | `tension_aguda` | Siete senos finos sin relación armónica entre 4,3 y 7,4 kHz. Cada uno se hincha y se va por su cuenta, tiembla un poco de afinación y se corta de a ratos (apagones de unos 35 ms). Dos están pegados (5527 y 5563 Hz) y raspan. Arriba, un siseo. | Un zumbido de tubo fluorescente o de televisor viejo que no termina de quedarse quieto. Es la capa que más se nota aunque sea la más baja. No tiene vibrato ni armónicos apilados: no debería parecer una cuerda. |
| hasta 1 | `tension_latido` | Dos golpes sordos por pulso (62→40 Hz y, a 0,3 s, 54→36 Hz), con su segundo armónico y un nudillo en 150 Hz, que son lo que se oye. | Un latido a 72 por minuto. Es la última capa: cuando entra, Nico tiene miedo. |

El nivel es continuo: `tension(.6)` deja el grave y el pulso enteros y la aguda al 40 %.

### Persecución (el sábado)

Por lo que hace Julián. Está pensada para **empujar desde abajo**: casi todo vive por debajo de 500 Hz, porque de ahí para arriba están la respiración de Nico (500 Hz a 4 kHz), sus pasos (1 a 8 kHz) y lo que se oye de Julián.

| Estado | Suma | Qué es | Cómo debería sonar |
|---|---|---|---|
| `recorre` | `persecucion_pulso` | Un golpe grave por compás (48→41 Hz y sus armónicos hasta 205 Hz, cada 1,78 s), con un eco flojo cada cuatro compases. | Casi nada: un golpe lejano y lento que marca que la noche cambió. |
| | `persecucion_aire` | Ruido en dos bandas: un caño hueco (170 y 262 Hz) y un siseo por encima de 6 kHz, que van y vienen despacio. Entre 500 Hz y 4 kHz no hay nada. | Aire. Un lugar grande y vacío. |
| `sospecha` | `persecucion_tic` | Un tic seco (un chasquido y una nota de 11 ms alrededor de 2 kHz, que se corre un pelo de un tic a otro) que cae en la grilla de semicorcheas pero a distancias que no se repiten (4 a 13 semicorcheas). A veces tartamudea. Tiene una sola altura: con dos notas a una cuarta se armaba una melodía. | Un reloj que no se deja contar. Es lo único de la persecución que entra en la banda de la respiración, y suena menos del 5 % del tiempo. |
| `persigue` | `persecucion_percusion` | Bombo corto (100→46 Hz, con su octava), tom, un chasquido de ruido arriba de 5 kHz (muy bajo: ahí están los pasos en el ripio) y una lata. En 3+3+2, tres compases distintos; el octavo y el decimosexto son un redoble de tom seco. | Percusión de caja de ritmos barata, sin cola. Empuja. |
| | `persecucion_ostinato` | Semicorcheas (nueve por segundo) de una onda de pulso cortada en 520 Hz. Una nota pedal (mi, 82 Hz) y un color al empezar cada grupo: fa, si bemol o sol. Cada cuatro compases se queda sin aire medio compás. | Un bajo apurado y oscuro que no canta. El medio compás vacío es el momento de oír los pasos. |
| `agarra` | todo, 3 dB arriba | A los 2,2 s se corta en seco, sobre el final de una semicorchea: la rampa del corte sale en la cola de esa nota y no parte el ataque de la siguiente. | El forcejeo. Después, silencio: no vuelve hasta que Julián cambie de estado. |

En `persigue` el aire y el tic bajan 3 dB para dejarle lugar a lo demás.

### Piezas de una vez

| Id | Dura | Qué es | Cómo debería sonar |
|---|---|---|---|
| `corte_luz` | 12 s | Un grave con cuatro armónicos que se descarga de 78 a 34 Hz en un segundo y se apaga en seis; cuando ya casi no queda, un pitido doble en 6,3 kHz que parpadea y tarda en irse. Entra en 0,12 s: no tiene golpe. | Algo que se queda sin corriente, y el oído que tarda en acostumbrarse. |
| `captura` | 21 s | Dos graves a un semitono (55 y 58,3 Hz) que baten tres veces por segundo, con sus octavas y sus quintas, que baten más rápido y son lo que se oye. Entran en tres segundos y medio, se quedan quietos y se van sin cerrar. Arriba, tarde, el hilo agudo. | Llegó al lugar. No es un golpe ni un castigo: es un peso. |
| `final_entregarse` | 17 s | El pulso de la tensión cinco veces, cada vez más espaciado (a 0,3, 2,5, 5,1, 8,2 y 12 s) y más bajo, sobre un zumbido de tubo en 196 Hz que se apaga. | Casi nada. Se apaga. |
| `final_huir` | 23 s | La célula del ostinato a un tercio del tempo, que va perdiendo notas, y al final el mi y el fa juntos (baten a cinco por segundo) con el si bemol que entra tarde. Se funde colgada de eso. | Algo que no resuelve: nunca vuelve a la nota de la que salió. |

Ninguna tiene fanfarria. Esta historia no premia.

## Niveles

**Se miden con peso A, no en dBFS.** El peso A es lo que pesa cada banda para el oído a volumen bajo: a 40 Hz, 35 dB menos que a 1 kHz. Un grave puede medir mucho en dBFS y no oírse. La primera mezcla estaba puesta en dBFS y quedaba «debajo de los pasos» en los números, pero con el grave y el pulso de la tensión 15 dB(A) por debajo del aliento de Nico, que es lo más bajo que se oye del juego: los dos primeros escalones de la tensión no se oían, y el tercero y el cuarto sonaban igual (sólo la capa aguda). Se corrigió de dos maneras: las capas graves llevan ahora su energía en los armónicos de 80 a 400 Hz (lo que reproduce cualquier parlante) en vez de en la fundamental, y `GAIN` se puso por nivel con peso A.

`node herramientas/musica.mjs --analizar` da las dos medidas. «En juego» es el archivo más su renglón de `GAIN`, antes del canal.

| Capa | RMS | `GAIN` | En juego, dBFS | En juego, dB(A) | Dónde está la energía |
|---|---|---|---|---|---|
| `tension_grave` | −14,0 | −26,0 | −40,0 | −59,5 | 20 a 250 Hz |
| `tension_pulso` | −18,0 | −22,0 | −40,0 | −56,4 | 20 a 500 Hz |
| `tension_aguda` | −15,3 | −43,0 | −58,3 | −56,8 | 4 a 8 kHz |
| `tension_latido` | −19,1 | −16,5 | −35,6 | −55,2 | 20 a 250 Hz |
| `persecucion_pulso` | −18,0 | −24,5 | −42,5 | −62,2 | 20 a 250 Hz |
| `persecucion_aire` | −19,8 | −31,5 | −51,3 | −59,7 | 120 a 500 Hz y más de 4 kHz |
| `persecucion_tic` | −32,9 | −21,5 | −54,4 | −53,5 | 1 a 4 kHz (ráfagas de 20 ms) |
| `persecucion_percusion` | −19,2 | −18,0 | −37,2 | −52,5 | 20 a 250 Hz |
| `persecucion_ostinato` | −18,3 | −20,0 | −38,3 | −51,6 | 60 a 500 Hz |
| `pieza_corte_luz` | −19,6 | −17,5 | −37,1 | −53,4 | 20 a 500 Hz y un hilo en 6,3 kHz |
| `pieza_captura` | −14,8 | −20,5 | −35,3 | −53,6 | 20 a 250 Hz |
| `pieza_final_entregarse` | −20,9 | −19,0 | −39,9 | −56,6 | 20 a 500 Hz |
| `pieza_final_huir` | −18,4 | −20,0 | −38,4 | −51,5 | 60 a 1000 Hz |

Todos los archivos tienen el pico en −3,1 dBFS.

Cada estado entero contra lo que no tiene que tapar, en dB(A) y **con los volúmenes de fábrica de cada canal** (Música 70 %, Pasos 65 %, Efectos 80 %). Es lo que imprime `prueba_musica`:

| Qué | dB(A) |
|---|---|
| Tensión .25 (el grave) | −62,6 |
| Tensión .5 (más el pulso) | −57,8 |
| Tensión .75 (más la aguda) | −55,7 |
| Tensión 1 (más el latido) | −53,8 |
| `recorre` | −60,9 |
| `sospecha` | −55,2 |
| `persigue` | −51,1 |
| `agarra` | −48,1 |
| *El aliento de Nico de siempre* (`aliento`, «casi sin oírse») | *−58,1* |
| *El jadeo de Nico corriendo* (`aliento_agitado`) | *−50,0* |
| *Una letra de diálogo* (`voz_*`, promedio; la más floja, −49,6) | *−44,3* |
| *Una pisada* (baldosa, ripio y pasto, promedio; la más floja, −45,5) | *−39,7* |

De referencia, las capas viejas de `audio.gd` medidas igual: `tension_drone` −59, `tension_pulso` −61, `tension_cuerdas` −44, y la parte que suena de `latido_rapido` −53 y de `golpe_tension` −48. La música nueva queda en esa zona, menos las cuerdas, que eran bastante más fuertes.

Por banda, `persigue` contra el jadeo (dBFS, con los canales de fábrica): de 500 Hz a 1 kHz, −63 contra −60; de 1 a 2 kHz, −67 contra −56; de 2 a 4 kHz, −63 (es el tic) contra −55; de 4 a 8 kHz, −68 contra −60. Las pisadas en ripio y en pasto están entre −39 y −44 de 1 a 8 kHz. Donde `persigue` sí pisa es abajo: de 60 a 250 Hz está en −40, lo mismo que el golpe grave de una pisada en baldosa (−40 a −43), que se sigue distinguiendo por lo que tiene de 250 Hz para arriba (10 dB o más sobre la música).

Lo que comprueba `prueba_musica` sobre esto:

- **Cada capa se oye**: no queda más de 9 dB(A) debajo del aliento de Nico.
- Cada capa queda 3 dB(A) debajo de la voz más floja y 8 debajo de la pisada más floja; no pasa de −34 dBFS antes del canal y deja 18 dB de margen de pico.
- Cada estado entero queda 10 dB(A) debajo de una pisada y 5 debajo de la más floja (el agarre, la mitad: dura dos segundos y no se camina) y, con alguien hablando, 10 debajo de la voz más floja.
- **Cada escalón de la tensión se nota**: suma por lo menos 1 dB(A) sobre el anterior. La tensión entera no pasa del jadeo.
- `recorre` es casi nada (8 dB(A) debajo del jadeo), el tic de `sospecha` suma 3, `persigue` suma otros 3 y queda a la par del jadeo (a menos de 4 dB), y el agarre va 3 arriba.
- De 1,2 kHz para arriba, lo continuo de la persecución (todo menos el tic) queda 10 dB debajo del jadeo de Nico.
- Las piezas quedan entre el aliento de Nico (4 dB(A) menos) y 6 debajo de la voz.

La cuenta del peso A está en `dba()` de `herramientas/musica.mjs` y, igual, en la prueba: los cuatro pasa altos de la curva (dos en 20,6 Hz, uno en 107,7 y uno en 737,9); los dos polos de 12,2 kHz no entran a 22050 Hz, así que de 5 kHz para arriba mide hasta 2 dB de más. Los archivos de referencia se miden enteros, con su cola: la parte que suena de una pisada está unos 4 dB más arriba.

El bus se llama **Musica**, va derecho al general (sin la reverberación de las salas) y arranca en 70 % en Ajustes.

## Lo que llaman los demás

El nodo es `j.musica`. Si no existe, no se llama.

```gdscript
j.musica.tension(nivel: float, segundos := 2.0)  # 0 apaga; de 0 a 1 entran las capas de a una
j.musica.persecucion(estado: String)             # "" apaga; "recorre", "sospecha", "persigue", "agarra"
j.musica.pieza(id: String)                       # "corte_luz", "captura", "final_entregarse", "final_huir"
j.musica.callar(segundos := 0.0)                 # corta (0) o funde, y olvida lo pedido; el corte aguanta mientras se hable
j.musica.vedar(valor := true)                    # la capa de culpa: con veda no suena nada
j.musica.sonando() -> Dictionary                 # para las pruebas y el panel F1
```

`sonando()` devuelve `grupo` (`""`, `"tension"`, `"persecucion"` o `"pieza"`), `capas` (id → nivel de las que suenan; 1 es su nivel de mezcla y el agarre llega a 1,41), `pieza`, `pieza_pedida`, `tension` y `estado` (lo pedido), `vedada`, `silencio`, `habla` (de 0 a 1), `espera`, `respiro` y `linea` (segundos que faltan de la espera, del respiro y del silencio de un corte en seco) y `cortada` (después de un agarre).

Se llama **cuando pasa algo**, no en cada cuadro. Pedir otra vez el mismo estado de persecución no reinicia nada; subir la tensión de a poquito en cada cuadro sí la demora (cada subida vuelve a esperar).

## Reglas del director

No dependen de quien llame. Los números son constantes de `musica.gd`.

1. **La veda gana sobre todo.** `vedar(true)` corta en seco y mata lo que se había pedido antes. Con veda no suena nada, pida quien pida. Lo que se pida durante la veda espera a que termine.
2. **Respeta el silencio del campo.** Cuando empieza un `campo_sonoro.silencio()`, la música hace lo mismo que con una veda, sin que nadie se lo pida. Así no puede sonar en una aparición de Camila ni en el silencio que la rodea, aunque la capa de culpa se olvide de vedar.
3. **Respiro.** Cuando terminan la veda y el silencio, pasan 4 s (`RESPIRO`) antes de que pueda entrar algo. También después de una veda que entra y sale entre dos cuadros.
4. **No vuelve sola.** Lo pedido antes de una veda, de un silencio o de un `callar()` se olvida. Después de Camila la música no reaparece por su cuenta: vuelve cuando pasa otra cosa y alguien la pide.
5. **No anticipa.** Todo lo que sube espera 0,7 s (`RETARDO`) desde que se lo piden: primero se oye lo que pasó y después llega la música. El agarre espera 0,15 s (es el golpe mismo) y una pieza, 0,35 s. Lo que baja, baja en el acto. Un cambio de estado de la persecución antes de cumplir la espera la reinicia: si Julián duda entre dos estados, la música no parpadea.
6. **Corte en seco para la revelación, y aguanta mientras se hable.** `callar()` olvida todo y corta: baja la fuente a nada, el servidor de audio hace la rampa en el próximo bloque que mezcla (unos 12 ms; sin esa rampa, cortar un grave en la cresta hace clic) y la fuente se para un cuarto de segundo después (`CORTE`), nunca antes de tres pasos. Después del corte no entra nada mientras alguien habla ni hasta 1,5 s después de la última letra (`LINEA`): el sigilo puede seguir pidiendo estados en cada cambio de Julián y la línea se oye sola igual; lo que pidió entra cuando la línea termina. Sin nadie hablando, esos 1,5 s son el silencio mínimo que deja un corte. Un fundido (`callar(segundos)`) no aguanta nada. La revelación del depósito además llama al silencio del campo, así que se corta igual por la regla 2.
7. **Baja sola bajo los diálogos.** Con `ui.modo == "dialogo"`, o con cualquier voz que suene letra por letra fuera de un diálogo, todo baja 12 dB en 0,15 s y vuelve 0,6 s después de la última letra, en 1,2 s. Baja la fuente entera (el servidor de audio hace la rampa muestra por muestra), no cada capa. Leer un papel o mirar el celular no la baja. **Depende de que la voz salga por `sonido.voz(quien)`**: lo que grita Julián en la persecución tiene que sonar por ahí (o dentro de un diálogo); una voz que salga por otro reproductor no la baja, y `persigue` sin bajar está al nivel de una voz grave de 60 a 250 Hz.
8. **Un grupo por vez.** Tensión, persecución y pieza no se pisan: lo que suena de otro grupo se va (0,6 s) antes de que entre nada. La persecución manda sobre la tensión; empezar una persecución olvida la tensión de antes, y la que se pida mientras tanto espera a que termine. Pedir una pieza corta lo que suene.
9. **El agarre se corta solo** a los 2,2 s (`AGARRE`), o hasta 0,25 s después si con eso alcanza el final de una semicorchea (corta cuando faltan menos de 45 ms, `HUECO`, para la siguiente), y deja `cortada` en `sonando()`: no vuelve hasta el próximo `persecucion()`. Mientras tanto la persecución sigue pedida: una `tension()` espera hasta que alguien llame a `persecucion("")`.
10. **Una pieza que llega tarde no suena.** Si la veda o el silencio la demoran más de 12 s (`PIEZA_VENCE`), se pierde.
11. **Con el mundo en pausa** (el menú, el panel F1) la música queda donde estaba y sigue al volver. La botonera del F1 la deja sonar en pausa mientras se la prueba.

Consecuencia de la regla 2 que conviene saber: si el corte de luz se dispara junto con un silencio del campo, la pieza `corte_luz` espera a que el silencio termine. Para que suene pegada al corte, no se llaman los dos a la vez.

## Qué pide cada momento del guion

Propuesta para los paquetes de cada día. La columna «Quién» dice qué sistema hace la llamada. Donde dice «nada», es a propósito: el martes casi no hay música y el descanso entre sustos es silencio de música.

### Martes 14 · nada raro

| Tramo · paso | Momento | Llamada | Quién |
|---|---|---|---|
| `mar_surtidor` a `mar_ventanilla` | Todo el día | nada | — |
| `mar_fijo` · `suena` | Suena el fijo y Nico atiende | nada (la llamada baja el ambiente sola) | — |
| | Después de «(cortaron)» | `tension(.25, 4)` | martes |
| `mar_fijo` · `cerrar` | Sube al auto | `tension(0, 6)` | martes |

### Miércoles 15 · algo no cierra

| Tramo · paso | Momento | Llamada | Quién |
|---|---|---|---|
| `mie_turno` | Todo el tramo | nada | — |
| `mie_perro` · `tranquera` a `paredon` | El monte de día, las huellas, el tajamar | nada | — |
| `mie_perro` · `huella_vieja` | Cuando Nico por fin entra por la huella vieja | `tension(.25, 4)` | miércoles |
| `mie_perro` · `claro` | Ve a Chiquito escarbando la tierra removida | `tension(.5, 3)` | miércoles |
| `mie_perro` · `figura` (culpa) | La figura entre los talas | `vedar(true)` al aparecer, `vedar(false)` cuando se fue | capa de culpa |
| `mie_perro` · `pasos` (real) | Los dos pasos en la hojarasca (con `campo_sonoro.silencio`) | nada: el silencio la tiene callada | — |
| | Chiquito gruñe hacia el sendero | `tension(.75, 1.5)` (entra cuando termina el silencio) | miércoles |
| `mie_perro` · `luces` | Aparece «Volver a las luces» y corre | `tension(1, 1)` | miércoles |
| | Llega a la marquesina | `tension(0, 5)` | miércoles |
| `mie_vuelta` | Todo el tramo | nada | — |
| `mie_noche` · `auto` (real) | Nico nota el auto gris (`miercoles.nico_auto`) o se lo dice Cacho | `tension(.5, 3)` | miércoles |
| | El auto se va sin luces | `tension(.25, 4)` | miércoles |
| | Encuentra la colilla | `tension(.5, 2)`; al minuto, `tension(0, 8)` | miércoles |
| `mie_noche` · `clienta` (culpa) | Desde que ella llega hasta `miercoles.nico_no_entro` | `vedar(true)` … `vedar(false)` | capa de culpa |
| `mie_noche` · `tapar` | Entra al sendero de noche con la pala | `tension(.5, 4)` | miércoles |
| | Después del flash en la tranquerita («Me sacaron una foto.») | `tension(1, 1)`; cuando el motor se aleja, `tension(0, 8)` | miércoles |

### Jueves 16 · siluetas

| Tramo · paso | Momento | Llamada | Quién |
|---|---|---|---|
| `jue_turno` · `irma` (real) | Termina la charla: alguien preguntó por él | `tension(.25, 4)` | jueves |
| `jue_turno` · `sergio_se_va` | Sergio se va | `tension(0, 6)` | jueves |
| `jue_corte` · `corte` | Se apaga todo | `pieza("corte_luz")` | jueves |
| `jue_corte` · `borrador` (culpa) | El borrador que se escribe solo | `vedar(true)` … `vedar(false)` (corta lo que quede de la pieza) | capa de culpa |
| `jue_corte` · `pilas` | Sale a la niebla | `tension(.5, 4)` | jueves |
| `jue_corte` · `casilla` | El candado está abierto | `tension(.75, 2)` | jueves |
| `jue_corte` · `arrancar` | Primer tirón de la piola (el guion pide que no se oiga nada más que el motor) | `callar(1.0)` | jueves |
| `jue_noticia` | La tele, la placa roja, la decisión | nada: suena la tele | — |
| `jue_mochila` · `alarma`, `mochila` | La alarma del celular de Camila | nada: suena la alarma | — |
| `jue_mochila` · `paredon` | Las pisadas que no son suyas en el sendero | `tension(.5, 4)` | jueves |
| | En el borde del paredón, con el teléfono en la mano | `tension(.75, 3)` | jueves |
| | Eligió (tirarlo o guardarlo) | `tension(.25, 6)`; en el playón, `tension(0, 6)` | jueves |
| `jue_mochila` · `cerrar` (real) | Descubre la llave del pilar bajada | `tension(1, 1.5)` | jueves |
| | Se va | `tension(0, 10)` | jueves |

### Viernes 17 · escalada

| Tramo · paso | Momento | Llamada | Quién |
|---|---|---|---|
| `vie_turno` | Sergio, los mensajes, doña Irma | nada | — |
| `vie_sola` | El último rato normal (sin viento ni grillos) | nada: ese vacío es el recurso | — |
| `vie_fotos` · `sobre` (real) | Cierra el visor de las fotos | `tension(.5, 2)` | viernes |
| `vie_fotos` · `cubiertas` (real) | Ve al hombre en la Cámara 2 o las gomas tajeadas | `tension(.75, 1.5)` | viernes |
| `vie_fotos` · `volante` (real) | Lee el volante pegado en el surtidor | `tension(1, 2)` | viernes |
| `vie_fotos` · `surtidor` (culpa) | Ella junto al surtidor | `vedar(true)` … `vedar(false)` | capa de culpa |
| `vie_mensajes` | La lista, el hilo, la casilla de voz | nada: se lee y se escucha el mensaje | — |
| `vie_mensajes` · `cerrar` | Sale caminando | nada | — |

### Sábado 18 · el clímax

| Tramo · paso | Momento | Llamada | Quién |
|---|---|---|---|
| `sab_turno` | Tito, la nota, la familia; Chiquito se calla | nada | — |
| `sab_apagon` · `apagon` | Se va la luz de todo el pueblo | `pieza("corte_luz")` | sábado |
| `sab_apagon` · `generador` | «Lo arrancaron.» | `tension(.5, 2)` | sábado |
| `sab_apagon` · `fijo` | Suena el fijo: la primera vez que habla Julián | `callar(1.5)` | sábado |
| `sab_apagon` · `cruza` | Después de las dos guiñadas, la linterna empieza a cruzar | `persecucion("recorre")` | sábado |

La persecución, por tramo. Dentro de cada arena, quien llama es el sigilo, **en cada cambio de estado de Julián**:

| Lo que hace Julián | Llamada |
|---|---|
| Camina su recorrido, alumbra, habla bajo | `persecucion("recorre")` |
| El medidor pasó de la mitad: se frena, barre, escucha, va a mirar un ruido | `persecucion("sospecha")` |
| Medidor lleno («¡Pará! ¡Pará, por favor!»), corre hacia Nico | `persecucion("persigue")` |
| La embestida guionada | `persecucion("agarra")` |
| Perdió a Nico de vista | `persecucion("sospecha")` y después `"recorre"` (baja en 4 s) |

| Arena | Momento | Llamada | Quién |
|---|---|---|---|
| **A** `sab_estacion` | Entra a la arena (golpea el vidrio) | `persecucion("recorre")` | sábado |
| | Todo lo demás | por estado de Julián | sigilo |
| **B** `sab_deposito` · `puerta` | Golpea la puerta de adentro («¡Abrí!») | `persecucion("sospecha")` | sábado |
| `revelacion` | `julian.b_mochila_uno` («…No.») | `callar()` (y el guion llama al silencio del campo). Aguanta sola mientras Julián habla, aunque el sigilo siga pidiendo estados | sábado |
| | Hasta «¡DECIME DÓNDE LA DEJASTE!» | nada: la línea del dueño se oye sola | — |
| **C** `sab_sendero` | Entra a la arena, con Julián corriendo atrás | `persecucion("persigue")` (entra cuando termina el silencio) | sábado |
| | Todo lo demás | por estado de Julián | sigilo |
| | Camila en el claro | `vedar(true)` … `vedar(false)`; después vuelve con el próximo cambio de Julián | capa de culpa |
| | El sollozo de los 3:30 | `persecucion("persigue")` | sigilo |
| **D** `sab_tajamar` | Julián baja despacio | `persecucion("recorre")` | sábado |
| | Camila en la pasarela | `vedar(true)` … `vedar(false)` | capa de culpa |
| `captura` | La embestida final | `persecucion("agarra")` (se corta sola a los 2,2 s) | sábado |
| | La linterna queda en el piso y se le ve la cara | `pieza("captura")` (baja sola bajo lo que dice) | sábado |
| `sab_final` · `eleccion` | La espera sin tope | nada | — |
| `entrega` | Camila en el claro | `vedar(true)` … `vedar(false)` | capa de culpa |
| | Funde a negro, antes de las tarjetas | `pieza("final_entregarse")` | sábado |
| `huida` | Después del tercer golpe: diez segundos de silencio completo | `callar()` | sábado |
| | Aprieta «Arrancar» | `pieza("final_huir")` | sábado |
| `epilogo` | Tarjetas, pantalla final, créditos | nada | — |

Un agarre a mitad de la persecución deja la música cortada: vuelve sola con el próximo cambio de estado de Julián, que es lo que pide la regla 4.

### Cómo quedó conectada

Los días, el sigilo, la capa de culpa y los finales ya hacen estas llamadas (cada una protegida con `if j.get("musica")`). Lo que cambió respecto de la propuesta de arriba:

- **La persecución sigue a Julián en un solo lugar**: `persecucion._musicar()`, que se llama en cada cambio de estado. `sospecha`, `persigue` y `agarra` piden lo suyo; con su recorrido (`recorre`, `vuelve`) pide `recorre`; y mientras sigue su línea de tiempo (`guion`) pide lo que el guion de la arena dejó dicho con el verbo **`musica`** (`persecucion_arenas.gd`), siempre un rato después de lo que pasó:
  - depósito: `sospecha` a los 2,6 s, después del golpe en la puerta y de «¡Abrí!»;
  - sendero: `persigue` a los 7,2 s (Julián ya baja corriendo), `sospecha` a los 22 s (la duda en la bifurcación), `recorre` a los 34,5 s (camina) y `persigue` a los 203,8 s, después del sollozo;
  - estación y tajamar: nada propio, entran con `recorre`.
- **El tajamar es de ella.** Camila está en la pasarela desde que Nico entra a la arena y se queda hasta la captura, así que la música está vedada toda la arena: el `recorre` de Julián bajando no suena y la embestida final no pide `agarra` (no se oiría). La pieza `captura` se pide en la captura, espera a que el final levante la veda y entra unos cuatro segundos después (el respiro).
- **Al que no corrió, la captura le llega sin pieza.** Si Nico se queda quieto después de la revelación, Julián lo baja desde el sendero y ella aparece en la pasarela en ese mismo momento: su veda y su silencio matan la pieza recién pedida. Queda el silencio. Es lo que pide la regla 1; si se prefiere la pieza también en ese camino, hay que pedirla en `finales.capturar()` cuando termine el silencio del campo.
- **ENTREGARSE**: la pieza se pide cuando termina el plano del claro y ella queda atrás, y espera el silencio de la aparición (unos diez segundos desde que ella aparece) y el respiro. Para no vencer (regla 10) el plano tiene que durar más de unos dos segundos. Hoy dura quince, y con «Ayudar» apretado apenas aparece (al segundo y medio, más el cierre) queda en unos dos y medio: entra, con poco margen. Si se tocan `PIEZA_VENCE`, `RESPIRO` o el silencio de `culpa.aparecer()`, hay que volver a mirarlo.
- **Con un solo `callar()` al salir de la campaña** (`dias.gd`): era el `sonido.tension("")` de la campaña anterior.

Lo comprueban: `prueba_musica_persecucion` (una partida entera del corredor escuchada paso por paso: lo pedido es lo que hace Julián y se pide en el paso en que cambia, ninguna capa entra antes de su espera, con veda o silencio no suena nada, cada agarre se corta solo, la revelación corta en seco, el depósito suena a sospecha, el sendero entra persiguiendo, el tajamar calla y la captura trae su pieza; más Camila en el claro en plena bajada) y `prueba_musica_dias` (una campaña entera sin tocar nada, con lo que el guion dispara solo, y los dos finales con sus planos rodados). Lo que depende de lo que haga quien juega lo comprueba la prueba de cada día: `prueba_martes` (el hilo después del fijo), `prueba_miercoles` (las luces, la marquesina, el flash), `prueba_jueves` (el candado), `prueba_viernes` (las fotos, la Cámara 2), `prueba_sabado` (el apagón, el generador, la llamada, la revelación) y `prueba_culpa`, `prueba_nokio` y `prueba_finales` (las vedas).

Ojo con las pruebas que corren con el reloj del juego (`j.tick`): el silencio del campo y los planos fijos de los finales corren con los cuadros de verdad. Una prueba que quiera oír la música después de un silencio tiene que mover también el campo (`j.sonido.campo.avanzar(j.sonido, j, dt)`) y, en los finales, los planos (`j.plano_final._process(dt)`, sin `ui.instantaneo`, que los saltea).

## Las capas viejas de `audio.gd`

Ya no están. Salieron `TENSION` (`tension_drone`, `tension_pulso`, `tension_cuerdas`), `audio.tension()`, `capa_activa()`, sus reproductores y los golpes `golpe_tension` y `latido_rapido`, con sus WAV de `juego/sonidos/`. Nada de la campaña nueva las usaba: quedaban dos `sonido.tension("")` en `dias.gd` (uno pasó a `musica.callar()` al salir de la campaña; el otro, al terminar un final, se fue: ahí suena la pieza del final) y tres golpes en el prototipo en gris, que ahora usa `golpe_seco`. `zumbido_tenso` y `tubos_tensos()` se quedan: son el tubo, no música.

En `herramientas/sonidos.mjs` los pasos que sintetizaban esos cinco sonidos siguen donde estaban y lo único que cambia es que `save()` no los escribe (`RETIRADOS`): borrarlos movía la semilla de todo lo que se sintetiza después. Regenerar con `node herramientas/sonidos.mjs` deja los demás WAV byte por byte como estaban, menos los tres del facón, que ya venían corridos desde antes (se agregaron sonidos arriba de ellos sin regenerarlos) y no se tocaron.

Equivalencias, por si algo viejo vuelve a necesitarlas:

| Antes | Ahora |
|---|---|
| `sonido.tension("tension_drone", x)` | `musica.tension(.25)` a `musica.tension(.5)` |
| `sonido.tension("tension_pulso", x)` | `musica.tension(.5)` a `musica.tension(1)` |
| `sonido.tension("tension_cuerdas", x)` | `musica.tension(.75)`: la textura aguda ocupa ese lugar, sin cuerdas |
| `sonido.tension("")` | `musica.tension(0, segundos)` o `musica.callar(segundos)` |
| `sonido.cuerpo("golpe_tension")` | nada: en la 4.0 no hay golpes de música |
| `sonido.cuerpo("latido_rapido")` | `musica.tension(1)` (el latido es su última capa) |

## Ganchos en archivos que ya existían

Todo lo demás son archivos nuevos. Contra `t3/4.0` el único conflicto es `juego/copy/INDICE.md`, que es generado: se resuelve corriendo `python3 herramientas/copy.py`.

| Archivo | Gancho |
|---|---|
| `juego/audio.gd` | `"Musica"` al final de `CANALES` (un renglón). El bus, su envío y la cuenta de `buses()` salen solos de esa lista. |
| `juego/ajustes.gd` | `"Musica": 70` en `INICIAL`, `Copy.t("ajustes.musica")` en `NOMBRES`, y las filas de volumen pasan de 42 a 36 px de paso para que entren siete (cuatro renglones tocados). Un `ajustes.cfg` viejo no trae la clave y queda en 70. |
| `juego/copy/textos.md` | La clave `ajustes.musica` («Música»). |
| `juego/turno.gd` | `var musica = preload("res://musica.gd").new()` y `mundo.add_child(musica)` (dos renglones). El nodo se arma solo en `_ready()`. |
| `juego/dev.gd` | `preload("res://medicion/musica_dev.gd").montar(self)` al final de `construir()` (un renglón). |

La botonera está en `medicion/`, que el export ya deja afuera.

**El reloj único de la 4.0.** En `main` el director avanza con su propio `_process`. Si el turno tiene `registrar()` (el reloj único de `t3/4.0`), el nodo se anota solo al armarse (`j.registrar(self, 20)`) y apaga su `_process`: corre con los demás sistemas que tienen `avanzar(dt)`, y los arneses que mueven el juego con `j.tick()` también mueven la música. No hace falta ningún gancho más en `turno.gd`. En pausa no avanza aunque el reloj siga, y mientras el panel F1 la prueba (el árbol en pausa, el reloj detenido) vuelve a moverla su `_process`.

## Un defecto del motor que hubo que rodear

En Godot 4.6.3, un `AudioStreamWAV` con bucle hacia adelante, al dar la vuelta, toca la muestra de `loop_end` y sigue por `loop_begin + 1`. Medido mezclando el bucle con el motor (`AudioStreamPlayback.mix_audio`):

- Con `loop_end` igual al largo del archivo sale una muestra de relleno (cero) en lugar de la primera. En un grave sostenido es un clic por vuelta.
- Con `loop_end` igual al largo menos uno no hay relleno, pero se saltea la primera muestra.

`musica.gd` lo resuelve en `bucle()`: arma el bucle con una copia de su última muestra adelante y lo termina en la última de verdad, así la vuelta cae justo en la primera. Para eso los nueve bucles se importan **sin compresión** (`compress/mode=0` en sus `.import`); las cuatro piezas quedan con la compresión de siempre. `prueba_musica` mezcla la costura con el motor y la compara con el archivo: si una versión del motor cambia esto, la prueba avisa.

La compresión QOA además falla en dos cosas que acá importan: las primeras muestras de un archivo que no arranca en cero (error de −23 dB en `tension_grave`, otra vez un clic por vuelta) y los transitorios (el tic quedaba con −19 dB de error).

**Para quien es dueño del sonido:** los fondos de `audio.gd` (`_clip(id, true)` pone `loop_end` en el largo del archivo) tienen el primer caso. En los de ruido no se nota; en la heladera o en los tubos puede ser un clic chico cada vuelta. No se tocó.

## Lo que se comprobó y lo que no

Comprobado con números (el análisis de `musica.mjs` y `prueba_musica`):

- Las capas de cada grupo miden exactamente lo mismo (588000 y 627200 muestras), a 22050 Hz y en mono.
- La costura de cada bucle: el salto entre la última muestra y la primera es menor que el percentil 99,9 de los saltos de adentro, y el quiebre de pendiente es menor que el peor de adentro.
- Los golpes caen en la grilla (lo que suena después de cada punto contra lo de antes: 5,9 veces en la capa que menos).
- **Con el motor**: cada bucle da la vuelta por su primera muestra, y el grupo entero mezclado por el `AudioStreamSynchronized` es igual a la suma de sus capas también después de la vuelta (resto de 0,00000 sobre una señal de 1,3 a 1,7).
- Los niveles de la tabla de arriba, con peso A, y las comparaciones con la voz, los pasos, el aliento y el jadeo.
- **Capturando el bus con el servidor de audio andando** (un `AudioEffectCapture` en el bus, a 60 y a 30 cuadros por segundo; la sonda no quedó en el repo): la vuelta del bucle, la bajada bajo la voz y la vuelta no dejan nada por encima de 2,5 kHz que no estuviera antes (−94 dB contra −95); el corte en seco y el corte del agarre, tampoco (−96 dB). Antes de esta corrección el corte en seco **sí hacía clic**: la fuente se paraba 30 ms de juego después de bajarla, que a 60 cuadros por segundo es un cuadro, antes de que el servidor mezclara la rampa, y la onda saltaba a cero de una muestra a la otra (−65 dB por encima de 2,5 kHz, treinta más que el fondo). A 30 cuadros se paraba en el mismo cuadro.
- Dos vueltas y media de cada grupo mezcladas por el motor contra el archivo repetido: la diferencia máxima es de 0,00005 sobre una señal de 1,5, también en las dos costuras.
- Las reglas del director, una por una, y que la prueba las detecta si se rompen (se probó sacando la muestra de guarda, el olvido de la veda, el aguante del corte, la espera de la rampa, el corte en pausa, el respiro de una veda corta y la bajada bajo la voz: falla en todos los casos).
- El volumen de Ajustes se aplica al bus, se guarda, se vuelve a leer, y un `ajustes.cfg` de la 1.0 deja la música de fábrica.
- La pantalla de Ajustes y la botonera del F1 se miraron en capturas.
- La batería entera (`python3 herramientas/verificar_demo.py`, 79 pruebas) pasa con los ganchos puestos, y una fusión de ensayo con `t3/4.0` pasa `prueba_musica`, `prueba_ajustes`, `prueba_sonido`, `prueba_dev`, `prueba_tick` y `prueba_tramos`.
- Los espectrogramas de las trece capas muestran lo que dice este documento (se generaron y se miraron; no quedaron en el repo).

**No se pudo comprobar, y hay que hacerlo con auriculares antes de darla por buena:**

- **Cómo suena.** Nadie la escuchó. Las descripciones de arriba son lo que la síntesis debería dar, no una opinión de oído. Lo más dudoso es el timbre de `tension_aguda` (puede resultar más molesto que inquietante) y el del ostinato y el redoble de tom del octavo compás (pueden sonar a videojuego más viejo de lo que se busca).
- **Si los niveles están bien.** Están puestos por medición con peso A contra los sonidos del juego, no por escucha. El peso A es la curva del oído a volumen bajo; con el volumen alto los graves pesan más de lo que dice, así que en auriculares con mucho grave la tensión y `persigue` pueden resultar más presentes que en la tabla. Si sobra o falta, se corrige `GAIN` o la barra de Música.
- **Parlantes de notebook.** Las capas graves ya no dependen de lo que pasa debajo de 80 Hz, pero la mitad de su energía sigue entre 80 y 250 Hz, donde un parlante chico rinde poco. Hay que escucharlo ahí.
- **Si el tic se confunde con un ruido del mundo.** Está centrado, sin posición, y es tonal; un paso de Julián tiene posición. Pero es justo lo que el jugador está escuchando en ese momento.
- **Si `persigue` deja oír las pisadas adentro.** De 60 a 250 Hz está al nivel del golpe grave de una pisada en baldosa. La pisada se distingue por lo que tiene más arriba, en los números; en el oído hay que probarlo en la arena A.
- **El corte en seco.** Se midió que no deja clic (ver arriba), con el controlador de audio de las pruebas, que mezcla de a 23 ms. Con el de verdad los bloques son más cortos y la rampa llega antes; no se oyó.
- **El corte del agarre.** Capturando el bus, calla entre 2,15 y 2,25 s de audio después del pedido y sin clic, y las dos ramas (llega al final de una nota, no llega) tienen prueba con un reloj puesto a mano. Lo que no se midió con el controlador de audio de verdad es cuántos milisegundos antes de la semicorchea siguiente termina la rampa: la cuenta da entre 5 y 33 a 60 cuadros por segundo.
- **Los fundidos rápidos.** El volumen de cada capa se actualiza una vez por cuadro, sin rampa. En los fundidos de segundos el escalón es de menos del 1 % y en la captura no aparece; en la subida del agarre (0,08 s) son escalones del 20 %, sobre percusión. La bajada bajo la voz ya no pasa por ahí: baja la fuente, con rampa.
- **La persecución entera, al oído.** Ya existe y está conectada (ver «Cómo quedó conectada»), y las pruebas comprueban qué se pide y cuándo entra cada capa. Nadie la jugó escuchando: los tiempos (0,7 s de retardo, 4 s de bajada) y los cuatro momentos que pide el guion de las arenas hay que ajustarlos jugando.
- **El presupuesto de rendimiento** con ventana no se corrió para esta rama. El nodo no dibuja nada y carga 11 MB de bucles al armar el mundo.

## Tamaño

Los trece WAV pesan 14 MB en el repo. En el export, los nueve bucles van sin comprimir (11 MB) y las piezas con QOA (menos de 1 MB).
