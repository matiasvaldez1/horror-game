# Sonido espacial y terror sonoro · 1.0.1

**Objetivo emocional.** Que el oído ubique a Nico en un edificio real (la chapa cerrada protege, la abierta no) y que la madrugada se vacíe de sonidos conocidos hasta que lo único que suene sea lo que no debería.

Todo vive en `juego/audio.gd` (más `radio.gd` y la tabla `CLIMA` de `episodio.gd`). Los sonidos nuevos se sintetizan al final de `herramientas/sonidos.mjs`, con semilla propia: ningún WAV anterior cambia. El guion de mezcla y la decisión sobre la heladera después de la espera están en `docs/diseno/RECURSOS.md`.

## Antes de tocar: el trabajo en curso de 969f381

| Pieza | Estado | Qué se hizo |
|---|---|---|
| `escucha()` antes de la alarma | Funcionaba: `prueba_registro` en 0 | Se mantiene el recorte (`_recorte`) de lluvia, tubos y camión. La heladera ahora **corta con su sonido** y queda quieta hasta la mañana (ver RECURSOS). |
| `_salida()` / `_abertura` | Funcionaba con umbrales fijos de x | Pasa a usar `habitacion()`, con los `Rect2` `BANO` y `DEPOSITO` de `turno.gd` (leídos con `get_script_constant_map()`, porque `turno.gd` precarga `audio.gd`). `SALIDAS` documenta que `bano` es la puerta del baño **al exterior**. |
| `_aislado` | Usaba `p.x >= 5 or p.x < -5` | Ahora es «Nico está en otra habitación que el shop». |
| Doppler del camión | Correcto (más agudo al acercarse) | Se generaliza a cualquier vehículo y sentido: `343 / (343 − v·dirección_al_oyente)`. |

## A. Espacial

1. **Oclusión.** `oclusion(fuente, oyente)` tira un rayo contra la capa 1 (hasta cuatro cruces) y suma lo que atraviesa: la chapa y las paredes tapan entero, la puerta de madera 0,8 y el vidrio 0,45. En la misma habitación tapa como mucho 0,3 (muebles). Entre habitaciones unidas, `UNIONES` mira `edificio.puertas`: el vano shop–depósito deja pasar siempre (tope 0,55) y una puerta abierta, casi todo (tope 0,3). Sin línea directa, la fuente baja hasta 12 dB y el filtro de atenuación (`attenuation_filter_cutoff_hz`, de 6100 a 650 Hz, con `attenuation_filter_db` hasta −40) le saca los agudos. Se aplica a todo `play_fx` (golpes, nudillos, portazos, el perro, los microeventos), a `golpe()`, al timbre, al motor del Renault, a la canilla, a la radio (que se tapa sola cada 0,12 s) y a la voz de los diálogos (bus `Voz` con un pasabajos que se prende si quien habla está detrás de algo; si no se lo ve en ningún lado, como en el fijo, suena entero y centrado). Los golpes en la chapa y en el vidrio nacen en esa superficie: lo que está a menos de un metro de la fuente no la tapa.
2. **Habitaciones.** `habitacion(p)` devuelve `shop`, `deposito`, `bano`, `gomeria` o `afuera`; ya no hay umbrales de x en `audio.gd`.
3. **Acústica por ambiente.** El bus `Sala` lleva cuatro `AudioEffectReverb` en serie, uno por ambiente (`SALAS`): shop (vidrio y baldosa), depósito (chapa: sala más grande, poca amortiguación y realimentación del predelay, un eco metálico), baño (azulejo corto) y afuera (casi seco, con un rebote tardío del edificio). Cada una tiene su paso en seco: la de la habitación de quien escucha sube y las otras bajan en menos de un segundo, y las que quedan en cero se apagan (no cuestan). Pasan por la sala Efectos, Pasos, Alertas y Radio; el ambiente va directo. Son dos buses más (`Sala` y `Voz`); `audio.buses()` dice cuántos arma `preparar_canales()`.
4. **Pisadas por superficie.** Cuatro familias nuevas (`paso_charco*`, `paso_pasto*`, `paso_ripio*`, `paso_chapa*`) en `GAIN` y `RADIOS`, elegidas por `superficie()`: baldosa adentro (piedra en la gomería), chapa en las bocas de los tanques, charco en los dos grandes de `luces.gd` y en la ruta mojada, piedra en el playón, ripio en las banquinas y pasto o barro en el resto. Ya no se usa `pitch_scale` para cambiar de piso.
5. **Pasos de la gente.** `_seguir_gente()` sondea a Mariana, el hombre, Rubén, Sergio y el camionero (sin tocar `personas.gd`): una pisada cada 0,72 m, con su superficie y su oclusión; los saltos de `ubicar` no cuentan. El hombre pisa 3 dB más fuerte: desde la caja se lo oye dar la vuelta hacia el baño, tapado por las paredes. Si `personas.gd` llega a emitir una señal `paso` (con la posición, y opcionalmente el id), `audio.gd` se conecta a ella y deja de sondear.
6. **Tráfico.** Pasan el camión de `afueras.gd` (por el carril de la estación; tres de cada diez frenan frente a la estación con el freno de aire y vuelven a acelerar), autos chicos y motos por cualquiera de las dos manos, con sus faros y luces traseras (solo emisivos, armados al cargar). La espera media entre uno y otro es de 45 s hasta las 02:00 y después crece hasta 200 s a las 03:00; de madrugada no pasan motos. Mientras la F-100 de `inquietud.gd` anda por la ruta no pasa nadie, y en la espera de las 03:29 tampoco.
7. **Auriculares o parlantes.** `audio.salida("auriculares" | "parlantes")`: con parlantes el paneo de todas las fuentes 3D baja a 0,5 y se prende un compresor en el Master (umbral −20 dB, 3,5:1, +5 dB) que levanta lo bajo (la respiración, las pisadas). El control lo agrega Ajustes.

## B. Terror sonoro

8. **La música no anticipa.** `partida` (03:12) ya no dispara `golpe_tension` ni `tension_drone` ni los tubos tensos: suenan el portazo, los pasos y el Renault que se va. La capa entra con `monitor`, cuando Nico ya sabe que el Renault no está. `alarma` ya no suma `tension_pulso` ni `latido_rapido` de entrada: el latido llega 1,6 s **después** del despertador, y solo si sonó. `golpes` y `espera` siguen sin música.
9. **La hora.** Desde las 00:48 el ambiente se va vaciando según `episodio.minutos`: los grillos del pastizal (nuevos, fuertes afuera y apenas adentro, y menos con la lluvia fuerte) se callan entre la 01:10 y las 02:30; Radio Ruta pasa a la trasnoche (`radio_trasnoche`, locutor lento y piano solo) entre la 01:50 y las 02:05; el viento baja hasta un 40 % hacia las 03:10; la heladera anda y corta en ciclos que se alargan (de 40/25 s a 90/55 s).
10. **Sub-grave.** El Renault queda en marcha mientras Mariana duerme adentro (`sub_ralenti`, casi solo 27–80 Hz, junto al auto): 0,7 en el descanso, 0,6 con Rubén y de 0,6 a 1 en la hora muerta. Cuando arranca para irse, el temblor se va con él. En parlantes de notebook no se oye; en auriculares, apenas.
11. **Huecos de lo conocido.** En el turno, el descanso y la hora muerta, una vez cada uno: la heladera corta antes de tiempo, los tubos dejan de zumbar dos o tres segundos, la radio pierde la estación un segundo (`radio.perder()`). Esperan 70–120 s entre uno y otro, y no compiten con `inquietud.gd`: no pasan si hay un microevento en curso (`en_curso()`), si el próximo está a menos de 20 s (`espera`), si la historia ocupa a Nico (`estimulo()`), ni (la radio) si su microevento de la radio ya pasó.
12. **Respiración.** Dos bucles (`aliento`, casi inaudible, y `aliento_agitado`) siguen `agitacion`: sube al correr con Shift (velocidad > 3 m/s, unos ocho segundos hasta quedarse sin aire), en el refugio y quieto del lado de adentro de la chapa en el clímax; baja sola, más rápido quieto que caminando. Lee la velocidad de `nico.gd` sin tocarlo.
13. **La heladera después de la espera.** Decidido y anotado en `RECURSOS.md`: vuelve en el amanecer y, en el arqueo de *Seguí trabajando*, vuelve sola a los 25 s.

## Niveles medidos (audio real, CoreAudio)

`medicion/medir_mezcla.gd`, con el `ajustes.cfg` de la medición (todos los canales a 0 dB), la historia quieta en cada etapa, lluvia de la escena, auriculares. RMS del bus Master durante 2,5 s después de 1,6 s en el lugar (y 4 s para que el recorte de la espera llegue al fondo).

| Zona | duda (03:27) | espera (03:29) | espera − duda |
|---|---|---|---|
| Caja (shop) | −31,2 dB | −41,5 dB | −10,4 dB |
| Depósito | −33,2 dB | −46,6 dB | −13,4 dB |
| Baño | −33,6 dB | −47,1 dB | −13,5 dB |
| Playón (surtidor 2) | −27,4 dB | −34,5 dB | −7,1 dB |

La espera queda entre 10 y 13 dB por debajo de la duda bajo techo: el pozo se nota sin ser silencio digital, y lo que entra en ese pozo (el corte de la heladera, los pasos en el ripio, los golpes) se oye solo. Afuera la caída es menor porque la lluvia sigue: la tormenta no se apaga para el jugador, se apaga lo humano.

## Costo

- `prueba_sonido.gd` (headless, M4 Pro): una consulta de oclusión (hasta cuatro rayos) 5,2 µs; un cuadro entero de `audio.gd` (oclusión de las fuentes seguidas cada 0,12 s, salas, pisadas de la gente, respiración, heladera, noche) 17,7 µs.
- Las reverbs corren en el hilo de audio: hay una prendida (dos durante el cruce). No aparecen en el tiempo de cuadro.
- `medir_rendimiento --presupuesto --calidad Alta` en 0 excedidos. Contra la misma medición con el audio de 969f381, las vistas quedan dentro del ruido (shop 4,57 → 4,93 ms, depósito 2,85 → 3,01, baño 4,83 → 4,80, clímax en la caja 6,06 → 5,74 ms de media); 48 reproductores de audio en total y ~2 MB más de VRAM por los WAV nuevos.

## Para los otros paquetes

- **interfaz (Ajustes):** el selector de salida llama `j.sonido.salida("auriculares")` o `salida("parlantes")`; el valor actual está en `j.sonido.modo_salida`. `prueba_ajustes.gd` ahora compara la cantidad de buses con `j.sonido.buses()` (8: los seis canales, `Sala` y `Voz`).
- **cctv (personas):** si agregan `signal paso(...)` con un `Vector3` (y si quieren, el id como `String`), `audio.gd` la usa en lugar de sondear.
- **directores (inquietud):** `audio.gd` solo lee `en_curso()`, `espera`, `estimulo()`, `hechos` y `f100_estado`. `_traffic_wait` y `_truck` siguen como estaban.

## Pruebas

- `prueba_sonido.gd`: 0 fallos.
- `prueba_registro`, `prueba_radio`, `prueba_clima`, `prueba_perro`, `prueba_ajustes`, `prueba_inquietud`, `prueba_afueras`, `prueba_mostrador`: 0 fallos.
- `--historia`, `--historia --alternativa`, `--historia --intermedia`: 0 errores.
