# Auditoría editorial · 3.0 «El pasado de Nico»

Pasada integral sobre `juego/copy/textos.md` con la biografía de [NICO.md](../../diseno/NICO.md) y el [guion de la 3.0](../../diseno/GUION-3.0.md). Contiene spoilers.

## Qué se buscó

1. **Geografía.** Que no quede nada bonaerense en el presente de la historia: Ruta 3, km 412, Azul, Tres Arroyos, Bahía Blanca, característica 02983, carteles de destino de la provincia de Buenos Aires.
2. **Época.** Nada que no existiera en noviembre de 2006 en un pueblo del sur de Córdoba.
3. **Voz de Nico.** Treinta años, separado, con deudas: más seco y más cansado, con ironía de costado, sin explicar lo que el jugador ya ve.
4. **Tonada.** Una o dos marcas cordobesas por charla en la gente del pueblo. Nico y Rocío, porteños.
5. **Tratamientos y continuidad.** Vos o usted según quién habla con quién, y los datos que se repiten entre escenas.
6. **Pausas (punto j de la devolución).** Que las charlas no se lean como bloques.

## Lo que se cambió

285 claves reescritas, sin renombrar ninguna: el código sigue pidiendo las mismas. Las notas `>` de cada bloque quedaron donde estaban.

### Guía de estilo

Al principio de `textos.md`, como notas `>`: dónde y cuándo, Nico, la gente del pueblo, tratamientos, pausas, signos, ambigüedad y libreta. Es la referencia para las claves nuevas que agreguen los demás agentes.

### Pausas de los diálogos

Sofía decía que las charlas se leían sin respirar. Había dos causas.

- **El texto.** Las líneas largas venían de corrido, con tres o cuatro oraciones y un cambio de tema adentro. Se partieron con un salto de línea simple en cada cambio de tema o de tono. Ejemplos: el encargo de Sergio, las charlas de Beto en el surtidor, la llamada de Mariana desde la cantera, la declaración de la mañana y los vecinos. Los «...» pasaron a «…» y los cortes de Mariana en el teléfono («Pará…») quedaron marcados.
- **La máquina de escribir.** `pantallas.gd` cobraba la misma pausa para todos los signos: 2,6 letras, unos 50 ms. Tampoco frenaba en el salto de línea y sí frenaba en los dos puntos de «17:15» o en la coma de «$ 1,89». Ahora `Pantallas._pausa(texto, i)` gradúa la pausa: coma 4 letras, punto y pregunta 9, «…» y raya 12, salto de línea 14. Un párrafo cobra una sola vez y un signo frena sólo si lo sigue un espacio, un salto o el final. Las comillas de cierre pasan la pausa del signo que cierran. «Al instante» sigue mostrando el texto entero.

### Geografía y época

| Clave | Antes | Ahora |
|---|---|---|
| `denuncia.nico_da_patente`, `asedio.nico_pide_ayuda` | «YPN, kilómetro 412» | «La YPN del 662, sobre la ocho» |
| `afueras.cartel.destinos` | Cnel. Ávalos, Las Mostazas, Tres Lagunas | Achiras 21, V. Mercedes 118, San Luis 213 |
| `afueras.cartel.molino_pie` | Molinos · Tres Lagunas | Molinos · Sampacho |
| `afueras.cartel.se_vende` | 02983 (Tres Arroyos) | 0358 (Río Cuarto) |
| `afueras.cartel.pueblo_pie`, `afueras.pueblo` | 312 habitantes | 614 (NICO.md: «unos 600») |
| `final.diario.cualquier_dato_comisaria` | «al 911» | «al 101», el número de policía de entonces |
| `epilogo.viajeros_a_salvo` | «Llamaron de la caminera» (la Caminera de Córdoba es posterior) | «de la comisaría de Sampacho» |
| `movi.copia`, `final_copia.conserva_duplicado` | «la comisaría» | «la comisaría de Sampacho»: en El Tala hay destacamento |
| `radio.pampa.mediodia` | chamamé | chacarera |
| `radio.pampa.avisos`, `campo.avisos` | destapador de Quilmes | de Kilmes (la marca de mentira del juego) |
| `kiosco.nico_pide_revista` | «la Para Ti» | «la revista» (nombre real) |
| `kiosco.elvira_guarda_revista` | «la Coca» | «la gaseosa» |

Los carteles pintados se regeneraron con `python3 herramientas/carteles.py` (`juego/texturas/carteles_2.png`). La característica 15-412-0631 del perro perdido se dejó porque es un celular local y coincide con el afiche de `herramientas/afiches.py`.

### Tratamientos y continuidad

- **Beto.** Nico le decía usted en todas las preguntas menos en una (`visita_beto.nico_pregunta_por_remis`: «¿Vos le pediste un coche a Lito…?»). Ahora es usted en toda la escena.
- **Destacamento.** «¿Nicolás? No cortes. ¿Sigue ahí?» mezclaba vos y usted. Ahora dice «No corte».
- **Elvira.** En la exploración libre le hablaba de usted a Nico como a un desconocido y en la misma escena pasaba al vos. En El Desvío lo conoce de chico y lo tutea. Ahora lo tutea siempre y Nico le contesta «doña».
- **Vero y el micro.** La madre decía que Vero venía «en el de las diez y cuarto». El SMS de Vero y NICO.md dicen el de las nueve. Ahora es el de las nueve.
- **El buzo de Racing.** NICO.md dice que la entrada del bolsillo la cosió Delia. Nico decía «La cosí yo». Ahora dice «Me la cosiste vos. Papá la quería tirar».
- **La chomba.** Nico usa chomba en todo el juego. El final «Por donde dice el cartel» le daba una camisa al reemplazo. Ahora es la chomba.
- **El SMS de las 16:20.** Va sin tildes, como escribe la madre cuando está apurada (NICO.md).
- **La llamada del 011.** «La característica era de Sarandí» pasó a «011, cuarenta y dos cero cuatro. Sarandí»: Nico reconoce la característica sin explicarla.
- **El número privado de las 12:00.** Ahora suena el camión del otro lado de la línea, como pide la tabla de NICO.md.
- **Rubén.** «Así que ya había venido a la mañana» venía de la cinta de las 10:32. Ahora dice qué falta sin repetir el objetivo.

### Voz de Nico

Retoques chicos y concretos. La regla fue no sumar explicaciones.

- Espejo del baño: «Treinta años y cara de cuarenta».
- Reponer: «Sergio igual iba a contar los paquetes». La desconfianza de Sergio aparece sin decirla.
- La birra de las 00:13: «me echaba con razón. Un trago y la guardé».
- La billetera: «La mano me quedó en el hombro igual».
- El bolso: «No sé para qué me quedé con la otra» (la segunda llave del departamento).
- La foto de Necochea: «Yo tenía veinte años y cara de saberlo todo».
- La grasa del timbre: suma «Alguien le había estado metiendo mano». Rima con Beto a las 10:32 sin afirmar nada.
- La libreta (`libreta.casa`, `libreta.familia`, `libreta.turno`): más corta y con menos conectores. Se ve como una lista.

### Tonada

Una o dos marcas por charla, nunca una línea entera fonética.

| Quién | Marca |
|---|---|
| Sergio | «¿vistes?» en el encargo y en la tercera pista del sobre |
| Elvira | «¿Vistes la boca toda roja?» |
| Remisero | «Un santo, el culiado» (de Beto, con cariño) |
| Rubén | «Casi me llevo puesto a un culiado que estaba ahí agachado» |
| Lito | «Al pedo, ¿eh?» |
| Tito | «A mi señora ni en pedo» |
| Aníbal, ciclista | «¿Qué hacé'?» |
| Raúl, abuelo | «ni en pedo» |
| Norma (vecina), Marta (FM) | «vistes»; «el de la Delia», «el hijo de la Delia» (el único lugar donde se dice el nombre de la madre, como permite NICO.md) |
| Mariana | «me colgué, ¿vistes?» |

Nico, Rocío y la madre no tienen marcas. `prueba_estilo` lo vigila en las claves `*.nico_*` y `pasado.rocio_*`.

## Prueba nueva

`juego/pruebas/prueba_estilo.gd` revisa:

- **Pausas.** La coma pesa menos que el punto, el punto menos que «…» y «…» menos que el salto de línea. «17:15» y «$ 1,89» no frenan, la raya inicial tampoco y una cita cierra como un punto.
- **Texto vedado.** Busca Ruta 3, km 412, Azul, Tres Arroyos, Bahía Blanca, 911, Caminera, WhatsApp, wifi, mail, Quilmes y Para Ti en todo el texto visible.
- **Tres puntos.** No acepta «...» en lugar de «…».
- **Bloques.** Ninguna línea de charla pasa de 150 caracteres con tres oraciones o más. Quedan afuera los papeles, los relatos, la libreta y los carteles.
- **Tonada.** Las marcas de tonada no aparecen en las líneas de Nico ni de Rocío.

## Pendiente (honesto)

- **Lo que no se tocó a fondo.** Las ayudas de pantalla, los ajustes, la pausa, los créditos y los rótulos de sonido son interfaz. Se revisaron por época y geografía, no por voz. El mate, la utilería y los objetos tienen voz correcta y no se cambiaron salvo casos puntuales.
- **Teclas fijas en el texto.** Quedan 27 teclas escritas a mano en el guion: `[M] Mapa`, `[F]`, `[X]`, `[Espacio]` y `[Esc]`. Son teclas que hoy no se pueden reasignar (`nico.gd` sólo publica las de `{tecla_*}`). Si Ajustes las vuelve reasignables, hay que pasarlas a variables.
- **«La caja de diálogo» y el Agente 4.** La graduación de pausas vive en `pantallas.gd` (`_pausa`), un cambio chico y localizado. Si el Agente 4 rehace la caja, tiene que conservar `Pantallas._pausa` o adaptar `prueba_estilo`.
- **Claves nuevas de otros agentes.** Las de la tanda B y C (vecinos nuevos, Chiquito, laguna, Nokio, libreta) no pasaron por esta revisión. `prueba_estilo` va a marcar lo vedado y los bloques. La tonada y los tratamientos hay que revisarlos a mano contra la guía.
- **Tonada fina.** Quedó deliberadamente corta. Si en la prueba con Sofía se siente poca, hay margen para una marca más en Elvira y en Beto (Beto tiene la frase «Mirá vos. El porteño.» del clímax, que escribe el Agente 13).
