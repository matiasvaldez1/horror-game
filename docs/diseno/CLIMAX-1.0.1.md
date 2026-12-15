# Mariana y el clímax · 1.0.1

Objetivo emocional: que Mariana sea una persona antes de ser víctima, para que a las 03:12 su ausencia duela, y que lo que Nico hizo o dijo vuelva en el final.

Todo vive en `juego/episodio.gd` (constantes al principio, `vida_mariana`, `retirada`, `ronda_hombre`, `armar_cartas`, `texto_arqueo`) y los textos en `juego/copy/textos.md`, secciones *01:17 · Mariana y el Renault*, *03:12 · La madrugada* y *Planilla, arqueo y finales*.

## Mariana en la hora muerta (`vida_mariana`)

Entra con una sola llamada desde `hora_muerta()`. Arranca cuando la noche está quieta: la lista hecha, el camionero ido, el fijo ya sonado y sin un microevento de inquietud en curso. Los saltos del panel (`ensayo`) no la disparan, así las pruebas del director miden el tramo solo.

| Paso | Tiempo | Qué se ve | Por qué |
|---|---|---|---|
| Despierta | 5 s | Nada. Después se oye la puerta del Renault y el asiento de atrás queda vacío. | Una pausa antes de moverse, para que el jugador no la asocie con lo que acaba de hacer. |
| Camina a la ventanilla | unos 10 s | Cruza el frente de la vidriera abrazada a la campera. | Que el jugador la vea despierta, chiquita contra el playón. |
| Ventanilla | hasta 25 s | Un golpecito tímido. Prompt «Atender por ventanilla». | Es opcional. Si nadie la atiende, no insiste y se va sola. |
| Charla | lo que lea el jugador | El baño de afuera («Se traba de adentro»), la señal del celular, la Vero, el trabajo en el taller del Vasco o el ofrecimiento del fijo. | Prepara las 03:10 sin anticiparlas: el baño del costado con pasador, la batería que se le acaba, a quién quiere avisar. |
| Baño | unos 20 s de camino, 12 s adentro | Rodea el local por el lado este y entra al baño. | El jugador ve el camino que va a volver a hacer a las 03:10. |
| Vuelve | unos 27 s | Cruza otra vez el frente y se mete en el Renault. El bulto de atrás vuelve. | Que el asiento de atrás sea ella, para que a las 03:17 la campera engañe. |

Mientras anda afuera la calma queda por encima de 32: no cierra la noche, no suena el fijo y la inquietud no dispara (`estimulo()`). Al volver la calma baja a 8 s. Si el director corre sin cuadros, cada camino tiene un tope (`demora`: largo del camino / velocidad × 1,4 + 2 s).

**Banderas nuevas** (hasta que el paquete qa las sume al diccionario de marcas del guardado, viven sueltas en el episodio): `charla_hermana`, `ofreci_fijo` y `vida` (estado del paseo). No sobreviven a *Retomar a las 03:12*.

## La consulta del vale

Ya no hay aviso que la anuncie. Al lado del fijo hay un papelito pegado con cinta (`numeros`) con los dos números de Sergio y «Vales del Vasco: carpeta azul». Levantar el tubo con Mariana dormida, en la hora muerta o antes del café da tono y ofrece llamar a la casa de Sergio o colgar (`consulta_libre`).

## Lo que vuelve

| Qué hizo Nico | Dónde vuelve |
|---|---|
| Miró el Renault con ella dormida (`mirado_renault`) | 03:17, al ir por el agua: «Atrás del Renault se veía la campera con el sol, hecha un ovillo, igual que a la una y media. No se movía.» |
| Consultó a Sergio por el vale (`consulte_vale`) | Carta 04:30 de *Amanecer* (Sergio le cuenta al oficial que un tipo lo llamó) o 05:52 de *Seguí trabajando*, si no hay otra carta de esa hora. |
| Le contó de la hermana (`charla_hermana`) | 03:23, por el fijo: «A la Vero no la pude ubicar». Carta 05:00 con la Vero, o la panadería con «Avisale a la Vero». |
| Le ofreció el fijo (`ofreci_fijo`) | 03:23: «Me queda una rayita, escuchame». En el refugio: «¿Me prestás el fijo, como me dijiste?». |
| Duplicado: carpeta o encargado (`protegi_vale`) | Retirada: señala la carpeta azul o «Decile al encargado que mañana paso por el vale». Carta 04:10 (*Amanecer*) o 05:46 (*Seguí trabajando*). |
| Anunció el relevo (`anuncie_relevo`) | Retirada: «Miró el reloj dos veces». Carta 06:00 de los dos finales. |
| Le habló en la ronda (`le_pregunte`) | Retirada: mira para el depósito «como cuando me preguntó si estaba solo». Carta 04:10 o 06:00 de *Seguí trabajando*. Sin pregunta, el oficial anota que «casi no habló». |
| Cobró al camionero | Arqueo: $ 6,70 en efectivo («cerraba justo, al centavo») o $ 10,00 con $ 3,30 de vuelto que no esperó. Sin venta, el cajón cierra en cero. Sale de lo vendido, que sobrevive al guardado. |

## Tiempos del clímax

| Tramo | Duración | Por qué |
|---|---|---|
| 03:12 · partida | 8 s pasos, 16 s una camioneta en el acceso, 23 s una puerta, 32 s arranca el Renault | Las 03:10 se escuchan y no se ven. La camioneta que la deja a él llega antes que el auto se vaya: el jugador puede atar cabos después. |
| Ronda (`RONDA` = 52 s) | 6 s va al paño, ~13 s dos golpecitos, 22 s mira al depósito, 34 s vuelve, 44 s se frota las manos y vuelve a mirar a Nico, 52 s suena el fijo | Algo legible cada 10 a 12 s. Nunca más de 12 s sin un gesto. La pregunta opcional se habilita en el paño. |
| Silencio (`SILENCIO_0329` = 30 s) | 03:29 a 03:30 | Sin avisos, sin inquietud, sin objetivos. Lo único que puede romperlo es la alarma. Antes eran 25 s; 30 dejan que el jugador escuche la heladera. |
| Golpes (`DEMORA_GOLPES` = 13 s) | después de la alarma | El tiempo de apagar el celular y oír que algo cambió. |
| Retirada con Mariana adentro | 8 s el vale, 16 s el relevo o la ronda, 26 s rodea el local (~22 s), picaporte, 8 s dos golpes, 17 s la nombra, 24 s se va (~25 s de camino) y el Renault sale | El baño quedó vacío y el único lugar que le queda es el depósito. Los dos golpes son los de Mariana: ahora los usa él. Unos 100 s de espera con la ayuda en camino. |
| Retirada sin ella | 8 s, 16 s, 21 s la camioneta, 39 s se va | Él sigue en el vidrio; nadie lo nombra. |

`prueba_historia.gd` mide 03:12 → planilla con lectura (1,5 s + 0,05 s por carácter) y caminata simulada (2,04 m/s). Exige entre 6 y 8 minutos.

| Ruta | 03:12 → fin del clímax |
|---|---|
| Principal (comisaría) | 393 s (6,5 min) |
| Alternativa (arqueo, *Seguí trabajando*) | 365 s (6,1 min) |
| Intermedia (llama Mariana) | 451 s (7,5 min) |

## Textos de Mariana corregidos

- `mariana.favor`: ella para en el descanso, abajo del cartel (`POS_DESCANSO`), no «donde están los camiones».
- `mariana.desvio`: «alguno le va con el cuento a mi ex antes del mediodía». Antes no quedaba claro quién se iba a enterar.
- `mariana.descanso`: sin la instrucción de llamar a Sergio.
