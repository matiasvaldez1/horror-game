# Paquetes de trabajo de la 4.0 «Ahora no»


## Tanda 0 · cimientos (base, gris y sonido en paralelo desde el primer día; corte1 → corte2 → corte3 en serie)

- [base](base.md) — Línea de base de rendimiento y medición de los focos
- [gris](gris.md) — Persecución en gris: probar el sigilo antes de construir nada
- [sonido](sonido.md) — Sonidos de la 4.0: lista cerrada, con dueño único
- [corte1](corte1.md) — El corte, paso 1: red de pruebas, tabla de tramos, reloj único y biblia
- [corte2](corte2.md) — El corte, paso 2: director nuevo conviviendo, migración y ganchos
- [corte3](corte3.md) — El corte, paso 3: borrar la trama vieja

## Tanda 1 · sistemas (seis en paralelo, después de corte3; ninguno toca un archivo de otro)

- [luz](luz.md) — Corriente, apagón, generador, pilar y luz por aspecto
- [estacion](estacion.md) — La estación: lista de cierre, utilería de misión, tele, cosas de Nico y arte fijo
- [nokio](nokio.md) — El Nokio, las llamadas y la interfaz (tachadas, hoja de lectura, cierres, aviso)
- [fondo](fondo.md) — El fondo, el tajamar, el cerco y el perro
- [elenco](elenco.md) — Julián, Camila, doña Irma, la capa de culpa y la utilería del acecho
- [sigilo](sigilo.md) — Linterna y persecución sobre grafo (las cuatro arenas)

## Tanda 2 · los cinco días en paralelo y, al final, el cierre en serie

- [martes](martes.md) — Martes 14 · nada raro
- [miercoles](miercoles.md) — Miércoles 15 · algo no cierra (la misión del perro)
- [jueves](jueves.md) — Jueves 16 · siluetas (corte de luz, noticia y el teléfono de ella)
- [viernes](viernes.md) — Viernes 17 · escalada (las fotos, el surtidor y los mensajes de Cami)
- [sabado](sabado.md) — Sábado 18 · el clímax y los dos finales
- [cierre](cierre.md) — Integración, juego limpio, rendimiento, documentos y export

## Recorte mínimo y reemplazos permitidos

Lo que NO se puede sacar sin romper la historia que pidió el dueño: los cinco días con su cierre; el Nokio apagado al empezar, la bandeja con ids y los mensajes de Cami (cerrados, abiertos, borrados) leídos en hoja completa; las seis decisiones con omisión y las opciones tachadas; el fijo que corta el martes; la misión del perro con el paredón y el claro; el corte del jueves con generador; el celular de ella y el tajamar; desde el miércoles, un susto real con rastro y uno de culpa por día, con la capa de culpa probada (ninguna cámara ajena la dibuja, no toca el mundo); la persecución con revelación en el depósito y captura fija en el paredón; los dos finales ejecutados por el jugador. Y de la obra: la conciliación del guion (§0), el corte en tres pasos con `turno.tick` y los ganchos, el dueño único de la corriente, `prueba_despistado` sin excepciones y la persecución en gris jugada antes de construir.

Lo que ya quedó afuera (lo sumaba el guion sin que el dueño lo pidiera): casa jugable, ramas en el claro, góndolas volteadas y puerta rota, barranca y zanja, epílogos caminables, interior del auto con seis objetos, tablero y bidón, Sergio en la chata, fotos sacadas de la partida, nieve, planificador de sustos sueltos, casa nueva para la vecina, modos de hilo y buzón dentro del aparato.

Lo que todavía se puede postergar, con su reemplazo: (1) la tele → el boletín por la radio que ya existe (`radio._programa`), con la misma decisión; cuesta que la cara de Camila recién se vea en el volante del viernes; (2) la linterna-objeto con pilas → la linterna del Nokio para Nico y `Linterna.colgar()` sólo para Julián; desaparece el paso de las pilas; (3) el generador de tres pasos → una sola acción con sonido, más el pilar; (4) el cursor que escribe solo → el borrador abierto y quieto; (5) Camila empapada de cerca → la misma figura a doce metros; (6) rutinas de vecinos por día → la agenda actual igual los cinco días; (7) la distracción con un objeto → Julián sólo gira y alumbra hacia el ruido; (8) diez minutos de persecución → siete u ocho, con tres arenas sistémicas de mínimos 80, 110 y 70 s; (9) la foto 3 y el flash → el sobre con cuatro fotos. Con todo eso, la tanda 1 sigue siendo de seis paquetes pero `estacion`, `sigilo` y `luz` bajan a la mitad.

Plan B si la persecución en gris no convence: persecución por tramos guionados con esconderse en puntos fijos, sobre el mismo grafo y las mismas líneas (cada arena pasa a ser una línea de tiempo como la del depósito). Respeta «esconderse mientras el hermano patrulla» e «igual te atrapan».


## Decisiones del dueño (2026-12-18)

Confirmadas: título «Ahora no»; El Tala sin mudanza, noviembre sin nieve; navaja sólo herramienta y la linterna de Julián como arma de HUIR; sin aullido ni pesca; nombres Camila y Julián Iriarte, doña Irma (verificar antes de publicar que no coincidan con una víctima real). Se siguen las recomendaciones del director en lo demás: HUIR y ENTREGARSE siempre disponibles y los puntos gradúan la confesión; aviso de contenido en dos niveles; el mensaje de voz como texto letra por letra con pips.

