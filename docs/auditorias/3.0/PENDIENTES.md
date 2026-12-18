# Pendientes de la 3.0 «El pasado de Nico» para la 3.0.1

Lo que quedó sin hacer o sin comprobar al cerrar la integración de la 3.0. Nada de esto traba una partida: las 78 pruebas de `verificar_demo.py` pasan, incluida `prueba_trabas`. Contiene spoilers.

## Cierre: qué se arregló y qué no

- **Tope de llamadas de dibujo en el clímax (arreglado).** `medir_rendimiento.gd --presupuesto` salía con código 1: desde la caja a las 03:12 se dibujaban 901 llamadas (`climax_caja`) y 902 (`climax_espera`) contra un tope de 900. El salón venía creciendo desde la 2.9.0 (855) con las puntas de góndola, el café, el teléfono público y lo que se ve del pueblo por la vidriera, y un relámpago durante la medición alcanzaba para pasarse. La mercadería que repone Nico eran 75 cajitas sueltas: ahora cada lugar del estante va en una malla, como el resto de la góndola (`tareas._reponer`). Quedó en 855 y 858. `prueba_tareas` lo vigila.
- **`taller.fundir` más barato.** Recorría todos los materiales en cada llamada. Ahora los consulta por clave. El salto a las 03:12 con los estantes fundidos cuesta 2 ms más que antes, no 12.
- **`prueba_perro` falló una vez en seis corridas** («sentado, la caricia no mueve la cola contra el piso»). Sin ventana los tres segundos entre caricias pasan en décimas de reloj y el audio corre en tiempo real: las voces de la primera caricia seguían ocupando lugares. La prueba las corta antes de la segunda. Es la causa más probable, no una certeza: pasó seis de seis después del cambio.
- **Presupuesto de tiempo sin confirmar en este cierre.** La Mac estuvo a batería y en bajo consumo durante todo el cierre (todo tarda entre 1,3 y 1,7 veces más: la carga, 8,9 s contra 5,5 s). En esas condiciones dos topes de tiempo se pasan: el primer cuadro de la etapa `regreso` (60,7 ms contra 50) y el salto a las 03:12 (82 ms contra 60, medido antes de abaratar `fundir`). El mismo código, medido enchufado en [integracion_c_alta.csv](integracion_c_alta.csv), dio 35,6 y 43,3 ms. La corrida completa de este cierre está en [cierre_alta_bateria.csv](cierre_alta_bateria.csv). Después del último cambio hubo tres intentos más y en ninguno la ventana llegó a dibujar hasta el final: son inválidos. **Hay que repetir la medición con la Mac enchufada y la ventana a la vista antes de publicar.**

## Rendimiento

- **El cuadro largo al entrar a `regreso` (12:00, frente a la persiana de la gomería).** Viene de la 2.9.0 (41 ms). Pasa una sola vez, en Alta, y es todo tiempo de dibujo. En Baja no aparece. Lo que se descartó en este cierre: no es geometría de la cámara principal (sigue igual con `far` en 0,3 m), no es el HUD (oculto, sigue), no son las vistas secundarias (`CamaraPlaya`, `Espejo`), no es la luz de relleno de las caras ni el cuerpo de la madre a 90 m. Desaparece si Nico ya miró medio segundo hacia la persiana desde ese punto, y no desaparece si miró hacia el otro lado. El mirador `gomeria_adentro` del recorrido de Empezar pasa por el mismo punto con otra cámara y no lo evita. Queda por separar la pasada de sombra del sol de lo que cuelga del rayo de la vista sobre la persiana. En una placa lenta de Windows ese cuadro puede multiplicarse.
- **El salto a las 03:12** tiene el mismo perfil: dentro del tope enchufada, afuera en bajo consumo.
- **Windows nativo sin medir.** Es donde Sofía vio las trabas con la lluvia y al subir a la bici. Todo lo medido es en Mac M4 Pro. Falta `medir_rendimiento.gd --presupuesto` y `medir_tirones.gd` en Alta y en Baja en una PC real, y guardar los CSV.
- Sin medir con ventana: la linterna del Nokio prendida de noche en el playón y bajo lluvia, la primera aparición de las manos y del facón, el potrero de los caballos, la laguna y la etapa nueva de la siesta.
- Empezar y Continuar tardan unos 2 s más por el recorrido de miradores. Si el pueblo sigue creciendo conviene recorrer por sectores.
- `diferir()`, `actor()` y `niveles()` de `cercania.gd` tienen prueba pero ningún contenido los usa todavía: afueras, perro, vecinos, calle, chacra y picadito cortan su proceso por distancia cada uno a su manera.
- Tirones de 33 a 41 ms en la primera pasada de `buscar/salir` (Alta) y en el tramo 7 de la bici (Baja): dentro del presupuesto en la Mac.
- El cuerpo de la madre de Nico no tiene rango de visibilidad: se dibuja desde la gomería, a 90 m y detrás de las paredes. Revisar el resto de los actores de `personas.gd`.
- El cuadro de 167 ms que apareció una vez en la vista `pueblo` no se repitió.
- La guía del repositorio y `docs/Rendimiento.md` hablan de 21 etapas; con la siesta y las luces son 23.

## Exportar y Windows

- Falta un export real de la 3.0 para Windows y macOS, y comprobar ahí la foto de la billetera (`afiches/billetera.svg`, se lee como texto), las licencias de las fuentes en Créditos (EB Garamond incluida) y los sonidos nuevos. Los filtros de `export_presets.cfg` ya los cubren.
- `config/version` sigue en 2.9.0. Hay que subirla junto con el preset de macOS al publicar.
- Falta la escucha real de todo lo sintetizado en esta versión: cuarteto, aullido, jadeo, relincho, resoplido, cascos, aleteo, cacareo y los tres sonidos del menú. Las pruebas miden el nivel de los WAV, no el timbre. Ajustar `GAIN` de oído.

## Historia y guion

- **Investigación nocturna de Mariana** sin empezar: último ticket, llamada interrumpida, grabaciones, testimonios contradictorios, auto abandonado y pertenencias en el camino. Hoy está lo que traía El Desvío.
- A las 22:13 la línea del delfín de Mariana termina con «Soy Mariana, por si llama preguntando por mí». Revisar cómo se lee cuando ya se conocieron al mediodía.
- La charla de Mariana de día es texto y el sonido del compresor: falta inflar la rueda y colgar el delfín del espejo. El guion pide que Sergio llame a lo de la madre o al Nokio para lo de Chiquito: hoy lo cuenta la placa de las 14:30. La pintada «CHIQUITO VOLVÉ» no se usa como pista.
- La llave de la laguna no abre nada ni la nombra nadie. Tampoco están el pedazo de tela, la billetera y la foto deteriorada.
- El facón como defensa: el agarre de las 03:25 pasa sólo si Beto encara a Nico a menos de 1,5 m adentro del shop. No hay agarre por la ventanilla. Trabar con el facón existe en la puerta del depósito, no en el baño. Clavado en el marco se ve chico.
- Mariana y Chiquito no participan de la defensa (sólo el ladrido en el agarre).
- La FM Pampa Adentro sigue sonando a chamamé. El cuarteto y la chacarera están en las radios de los vecinos.
- RN8 km 662 es ficción plausible, sin contrastar con el kilometraje de Vialidad.
- La exploración libre usa un Renault 9 con la patente BXR 406, la del Clio de Mariana.
- La tonada cordobesa quedó corta a propósito. Las claves nuevas de vecinos, Chiquito, laguna, Nokio, libreta y los acontecimientos de la noche no pasaron por la revisión editorial.
- Las pausas de los diálogos están verificadas por peso, no por cómo se leen: conviene que Sofía las juegue.
- La curva de los acontecimientos espontáneos (`ENTRE`, `TOPE`, `TRAS_BETO`, `OPCIONALES`) está puesta a ojo. Afinarla con `ritmo.csv` de partidas reales. Sólo hay de noche; el grito del conocido es texto y dos bocinazos, y el silbido usa el clip genérico.
- La llamada de las 00:30 suena hasta que se atiende, con la pista cada 75 s. Es a propósito.

## Interior y objetos

- Desde el lado del cliente, justo frente al mostrador, el sobre de las fotos queda en parte detrás del exhibidor de golosinas. Desde la caja y desde la puerta se ve bien.
- Rayas finas de luz por debajo de la puerta de servicio y en la unión del cielorraso con la pared del fondo.
- La heladera, la cigarrera y la caja reciben el gesto genérico de estirar la mano, sin animación propia de abrir.
- Faltan manos en la bici, el Nokio, la libreta y el mate (cebar y calentar la pava). Las manos son de color plano, sin variar con la hora.
- La foto de la billetera se mira sólo sentado.

## Pueblo, vecinos y animales

- Sin ver con ventana: Cacho (de pie, cambia de lugar con el tramo, sin caminata), el poste y la tanza de Chiquito, el acoplado, Mariana frente a la gomería, la silueta en el monitor y el auto en el surtidor a las 00:13.
- La discusión de Elvira con Aníbal dura lo que la chata para en el kiosco (32 s). Los corrillos esperan a que el HUD esté libre.
- El cuñado de Elvira se sigue llamando «Remisero». Los vecinos de las casas de enfrente no tienen nombre en ningún texto.
- Las sierras están exageradas (2 a 5 grados sobre el horizonte) y de noche casi no se ven: falta validar altura y tono. La baliza de la FM queda tapada por los álamos desde parte del playón.
- Animales: el relincho es lo que más riesgo tiene de sonar artificial. Las cotorras se ven chicas a más de 15 m y los gritos no salen de la bandada. Gatos, gallinas y conejos no tienen colisión y caminan rectas entre puntos fijos.
- Las charlas de la calle, la feria y los diálogos nuevos dejan nota en Conversaciones sólo si su código llama a `Charlas.agregar`: revisar cuáles faltan.

## Nokio y libreta

- El tono elegido y el récord de la viborita se guardan en la partida, no en `ajustes.cfg`.
- La agenda tiene cuatro contactos y Perdidas muestra sólo las no atendidas.
- El mapa de la libreta no muestra la laguna.
- `mariana_dia.nota` se consulta con un `if` sólo para que `copy.py` la cuente como usada: `copy.py` debería reconocer las claves que se pasan a `Charlas.agregar`.

## Laguna

- La caña y la carnada no se guardan: al retomar, la caña vuelve a la casilla. La llave sí.
- Sin sonidos propios (reel, chapoteo, ranas). La mojarra y la llave se ven muy chicas.
- El mate durante la espera no está probado. Tampoco llegar en bici hasta el muelle.

## Menús e interfaz

- Revisar las capturas en 21:9 y 16:10 (el cuadro 16:9 queda centrado con bandas).
- Las mayúsculas sostenidas se quitaron en menús, carga, pausa y Ajustes; el HUD de juego no se revisó con esa regla.
- Quedan 27 teclas escritas a mano en el guion ([M], [F], [X], [Espacio], [Esc]): no son reasignables.
- No se consiguieron capturas de referencia de Signalis ni de Chilla's Art.

## Herramientas, pruebas y documentación

- Panel F1: faltan botones para forzar cada acontecimiento (`espontaneos.forzar(id)` ya existe) y un silencio, y saltos a la laguna, al Nokio y a las manos.
- `docs/diseno/NICO.md` y `GUION-3.0.md` no describen los acontecimientos de la noche ni las posiciones finales de la siesta.
- `capturas_afueras.gd` no tiene una vista del caserío nuevo.
- Otras pruebas que cuentan voces o sonidos sin ventana pueden tener la misma carrera con el reloj que tenía `prueba_perro`.
- `prueba_caserio` deja a veces un `AudioStreamPlaybackWAV` vivo al salir (aviso «ObjectDB instances leaked» en el registro, cinco de seis corridas antes de este cierre): algún sonido del bus Efectos sigue sonando pasados los 230 ms de `apagar_audio_de_prueba`. No cambia el resultado de la prueba y `verificar_demo.py` no lo cuenta como error.
