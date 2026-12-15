# Turno Noche — textos del juego

Todo lo que ve el jugador sale de este archivo. Está ordenado como se juega: relevo, turno, Mariana, tareas, la hora muerta, el cierre, las 03:12 y los finales; al final van los carteles y la interfaz.

Cómo editar:

- Cada texto empieza con su clave entre comillas invertidas, sola en una línea. El texto sigue abajo, hasta la próxima clave o el próximo título.
- No cambies las claves: el código las busca por nombre. Para saber dónde se usa una, mirá `copy/INDICE.md`.
- Lo que va entre llaves, como `{hora}`, lo completa el juego. Mantené el nombre de la variable.
- Los saltos de línea se respetan. Una línea vacía dentro de un texto es un párrafo.
- Las líneas que empiezan con `>` son notas (quién habla, a qué responde) y no se muestran.
- Para validar: `python3 herramientas/copy.py` desde la raíz del repo.


## Portada

Título y menú de inicio.

`portada.ruta_3_km`
RUTA 3   /   KM 412

`portada.turno_noche`
TURNO
NOCHE

`portada.despertame_tres_media`
Despertame a las tres y media

`portada.empezar_historia`
Empezar la historia

`portada.retomar_03_12`
Retomar a las 03:12

`portada.retomar`
Retomar a las {hora}

`portada.retomado`
La noche seguía donde la había dejado.

`portada.guardado_descartado`
La partida guardada era de otra versión y no se pudo retomar.

`portada.explorar_estacion`
Explorar la estación

`portada.ajustes`
Ajustes

`portada.salir`
Salir

`portada.f1_panel_desarrollo`
F1   Panel de desarrollo

`portada.14_nov_2006`
14 NOV 2006

`portada.version`
DEMO  {version}

`portada.marca`
MADRUGADA

`portada.antologia`
Historias de terror argentinas

`portada.episodio`
EPISODIO 01

`portada.creditos`
Créditos

`portada.autoria`
Idea y dirección

`portada.autor`
matiasvaldez1

`portada.desarrollo`
Desarrollo asistido por Claude y Codex

`portada.motor`
Godot Engine  ·  godotengine.org/license

`portada.fuentes`
Tipografías

`portada.licencias`
Barlow, Oswald, Caveat y DSEG7   /   SIL Open Font License 1.1
Special Elite   /   Apache License 2.0

`portada.ver_licencias`
Licencias y atribuciones

`portada.volver_creditos`
Volver a créditos

`portada.desplazar`
Flechas o rueda para desplazarte

`portada.volver`
Volver al título

`portada.preparar`
Antes del turno

`portada.aviso`
Esta historia trata situaciones de acoso y violencia de pareja.
Hay destellos de luz y sonidos repentinos.

`portada.auriculares`
Te recomendamos jugar con auriculares.

`portada.calibrar`
Ajustá el brillo hasta que apenas puedas distinguir el primer rectángulo.

`portada.flechas`
Usá las flechas o arrastrá la barra. Podés cambiarlo después en Ajustes.

`portada.continuar`
Continuar

`portada.ventana`
MADRUGADA — Turno Noche

## Créditos y opinión

`creditos.episodio`
EPISODIO 01   /   TURNO NOCHE   /   DEMO

`creditos.sonido_titulo`
Sonido

`creditos.sonido`
La lluvia, los motores, la radio, las voces y cada golpe se sintetizaron para este episodio, sin grabaciones de nadie.

`creditos.imagen_titulo`
Retratos, afiches y carteles

`creditos.imagen`
Pintados por código. Las caras no son de nadie y las marcas son de mentira.

`creditos.gracias_titulo`
Gracias

`creditos.gracias`
A quienes juegan esta demo y nos cuentan qué sintieron. Este renglón es de ustedes.

`creditos.opinion_titulo`
Tu opinión

`creditos.opinion`
Contanos qué te dio miedo, qué te aburrió y dónde te trabaste.

`creditos.abrir_link`
Dejar mi opinión

`creditos.copiar`
Copiar

`creditos.copiado`
Copiado

`creditos.pausa`
Créditos y opinión

`creditos.volver_pausa`
Volver a la pausa

`creditos.hecho_aca`
MADRUGADA

Los sonidos, los retratos, los afiches, los carteles, las texturas y el logo se hicieron para este juego con herramientas propias, sin material de terceros. Las marcas que aparecen en la estación son parodias inventadas.


## Relato de entrada

Lo que Nico cuenta a máquina antes de empezar.

`intro.cabeza`
MARTES 14 DE NOVIEMBRE DE 2006   ·   RUTA 3, KM 412

`intro.relato`
Llovía desde la tarde. Esa lluvia finita del sur de la provincia, que nunca termina de caer y que el viento te mete adentro de la campera.

Yo tenía diecinueve años y hacía tres semanas que trabajaba en la YPN del kilómetro 412. Siempre de día, siempre con Sergio al lado, que me miraba cobrar como si le fuera a romper la caja.

Esa noche era distinta. Sergio se iba a dormir a la casa de atrás y la estación quedaba para mí. Me había dicho que a la madrugada no pasa nada: algún camión, un micro que para a mear, alguno que se perdió buscando Tres Arroyos. Que con la lista y el mate la noche se iba sola.

A las doce y cuarenta y ocho me llamó a la caja.

Ya tenía puesta la campera.

`intro.continuar`
[{tecla_usar}]  Continuar


## 00:48 · Relevo con Sergio

Sergio espera del otro lado del mostrador y se va.

`relevo.teclas`
{movimiento}   Caminar      Mouse   Mirar

`relevo.nico_veni_cachito`
—Nico. Vení un cachito, que me voy.

`relevo.rel_caja`
> Sergio
Bueno, pibe, me voy. La caja ya la sabés: vale, patente y la copia de la izquierda para el cliente. Lo del taller va a cuenta.

`relevo.rel_caja.r1`
> responde Nico
Vale, patente, copia.

`relevo.rel_lista`
> Sergio
Te dejé la lista ahí, pegada al lado de la caja. Primero la basura y el piso. Antes de cerrar, reponé y medí los tanques.

`relevo.rel_lista.r1`
> responde Nico
Dale. La voy tachando.

`relevo.rel_chapa`
> Sergio
El depósito da afuera por la puerta de chapa. Si golpean ahí, fijate bien quién es. Rubén golpea dos veces, cortito.

`relevo.rel_chapa.r1`
> responde Nico
Dos golpes, Rubén.

`relevo.rel_ventanilla`
> Sergio
A las dos cerrás el frente y la chapa, y atendés por la ventanilla. Después de las dos no entra nadie. Ni conocidos.

`relevo.rel_ventanilla.r1`
> responde Nico
Ni conocidos.

`relevo.rel_mate`
> Sergio
La pava está en el anafe, atrás tuyo. Yerba hay. Y a las seis firmás la planilla de relevo, abajo de la mía.

`relevo.rel_mate.r1`
> responde Nico
Gracias, Sergio.

`relevo.rel_mate.r2`
> responde Nico
¿Y si pasa algo?

`relevo.rel_fijo`
> Sergio
El fijo. Te pegué al lado el número de casa y el de la comisaría. Pero no va a pasar nada, pibe. Es martes.

`relevo.rel_fijo.r1`
> responde Nico
Es martes.

`relevo.sergio_iba`
Sergio ya se iba.

`relevo.cualquier_cosa_fijo`
—Cualquier cosa, el fijo. Chau, pibe.

`relevo.sergio_saliendo`
Sergio todavía estaba saliendo.

`relevo.reaccion.cerca`
> Sergio, si Nico se le viene encima
—Epa, pibe. Dame un poco de aire.

`relevo.reaccion.mirada`
> Sergio, si Nico se le queda mirando
—¿Qué pasa? ¿Me quedó yerba en los dientes?


## Solo en la estación

`turno.solo`
Me quedé solo. La lista estaba al lado de la caja.      [{tecla_ronda}]  Ronda


## La lista de Sergio

El papel pegado al lado de la caja y lo que muestra Tab durante las tareas. Cuatro renglones: los dos primeros antes de que llegue Mariana, los otros dos antes del cierre.

`lista.orden`
Antes de que venga gente: basura y trapear. Después: reponer y tanques.

`lista.basura`
Basura de shop, baño y playón al contenedor. Bolsa nueva.

`lista.trapear`
Trapear el shop. Balde y trapeador en el depósito.

`lista.reponer`
Reponer los dos estantes vacíos y la heladera. Cajas en el depósito.

`lista.tanques`
Medir los tanques con la varilla. Anotar en la planilla.

`lista.papel.nico`
Nico:

`lista.papel.despues`
después:

`lista.papel.firma`
—S.

`lista.corto.basura`
Basura

`lista.corto.trapear`
Trapear

`lista.corto.tanques`
Tanques

`lista.avance.basura`
bolsas {bolsas}/3, nuevas {nuevas}/3

`lista.avance.trapear`
{limpias}/{total} manchas

`lista.avance.tanques`
medidos {medidos}/2, anotados {anotados}/2

`lista.nota_ojo`
Ojo: el contenedor está atrás del depósito. La pileta, atrás del mostrador.

`lista.nota_cierre`
A las dos cerrá todo y atendé por ventanilla.  —S.

`lista.anotado_tanque`
{tanque} {nivel} m

`lista.anotado_mano`
Anotado en la mano:  {notas}

`lista.titulo`
Lista de Sergio   /   {hora}


## Tareas del turno

Avisos, prompts y ayudas de basura, piso, reposición y tanques.

`tareas.fin_era_tarde`
Por fin. Era tarde: Sergio había dicho que a las dos cerrara todo.

`tareas.eso_alcanzaba_sergio`
Con eso alcanzaba. Sergio había dicho que a las dos cerrara todo.

`tareas.atraso.0215.hora`
Dos y cuarto

`tareas.atraso.0215.aviso`
Las dos y cuarto. Sergio había dicho a las dos, y la lista seguía a medias.

`tareas.atraso.0230.hora`
Dos y media

`tareas.atraso.0230.aviso`
Dos y media. Si Sergio veía la lista así a las seis, me mataba.

`tareas.atraso.0245.hora`
Tres menos cuarto

`tareas.atraso.0245.aviso`
Tres menos cuarto. Sin reponer y sin los tanques no podía cerrar.

`tareas.atraso.0245.aviso.reponer`
Tres menos cuarto. Sin reponer no podía cerrar.

`tareas.atraso.0245.aviso.tanques`
Tres menos cuarto. Sin medir los tanques no podía cerrar.

`tareas.atraso.radio`
[ Radio Ruta ]  —{hora} de la madrugada en la ruta tres. Sigue lloviendo.

`tareas.tanque.super`
súper

`tareas.listo.basura`
Basura lista. Me quedó olor a contenedor en las manos.

`tareas.listo.trapear`
El piso quedó brillando. Por un rato, por lo menos.

`tareas.listo.reponer`
Góndola y heladera completas. Sergio iba a estar contento.

`tareas.listo.tanques`
Planilla de tanques completa.

`tareas.prompt.lista_sergio`
Lista de Sergio

`tareas.prompt.planilla_tanques`
Planilla de tanques

`tareas.prompt.tacho_basura`
Tacho de basura

`tareas.prompt.contenedor`
Contenedor

`tareas.prompt.mancha_barro`
Mancha de barro

`tareas.prompt.estante_vacio`
Estante vacío

`tareas.prompt.hueco_vacio`
Hueco vacío

`tareas.prompt.boca_tanque`
Boca del tanque de {tanque}

`tareas.prompt.reponer`
Reponer

`tareas.prompt.sacar_bolsa`
Sacar la bolsa

`tareas.prompt.poner_bolsa_nueva`
Poner una bolsa nueva

`tareas.prompt.leer_lista_sergio`
Leer la lista de Sergio

`tareas.prompt.cerrar_tapa`
Cerrar la tapa

`tareas.prompt.abrir_tapa`
Abrir la tapa

`tareas.prompt.anotar_planilla`
Anotar en la planilla

`tareas.prompt.tirar_bolsa`
Tirar la bolsa

`tareas.prompt.llenar_balde`
Llenar el balde

`tareas.prompt.mojar_trapeador`
Mojar el trapeador

`tareas.prompt.medir_tanque`
Medir el tanque

`tareas.ayuda.trapeador_deposito`
con el trapeador del depósito

`tareas.ayuda.aca_van_no`
Acá van {falta}, no {otra}

`tareas.ayuda.caja_en_deposito`
la caja de {falta} está en el depósito

`tareas.ayuda.midiendo`
Midiendo…

`tareas.ayuda.varilla_esta_playon`
la varilla está en el playón, junto a las bocas

`tareas.ayuda.tacho_basura_primero`
Tacho de basura  ·  primero tirá esta bolsa

`tareas.ayuda.tacho_sin_bolsa`
Tacho de basura  ·  primero poné una bolsa nueva

`tareas.prompt.trapear`
Trapear

`tareas.ayuda.piso_limpio`
Piso limpio

`tareas.ayuda.seco_mojalo_balde`
Seco: mojalo en el balde

`tareas.ayuda.balde_vacio_llenalo`
Balde vacío: llenalo en la pileta de atrás del mostrador

`tareas.ayuda.queda_1_mancha`
queda 1 mancha

`tareas.ayuda.quedan_manchas`
quedan {n} manchas

`tareas.ayuda.trapeando`
Trapeando

`tareas.ayuda.mantene_trapear`
Mantené clic para trapear

`tareas.ayuda.trapeador_mojado`
Trapeador mojado

`tareas.varilla_salio_mojada`
La varilla salió mojada hasta {nivel} m. Tanque de {tanque}.

`tareas.planilla_tanques.r1`
1,83 m

`tareas.planilla_tanques.r2`
1,38 m

`tareas.planilla_tanques.r3`
0,92 m

`tareas.planilla_tanques`
¿Cuánto marcaba la varilla en el tanque de {tanque}?

`tareas.tache_numero_no`
Taché el número. No era eso. Lo tenía anotado en la mano. [{tecla_ronda}]

`tareas.trapeador_estaba_seco`
El trapeador estaba seco. Tenía que mojarlo en el balde.

`tareas.primero_tenia_llenar`
Primero tenía que llenar el balde en la pileta de atrás del mostrador.

`tareas.prompt.espejo`
Espejo

`tareas.susto.gato`
Un gato. Casi me muero del susto.

`tareas.susto.tapa`
El viento me cerró la tapa en la cara.

`tareas.prompt.espejo_empanado`
Espejo empañado

`tareas.prompt.mirarse_espejo`
Mirarse al espejo

`tareas.prompt.mirar_espejo_empanado`
Mirar el espejo empañado

`tareas.espejo.limpio`
Ojeras de primera noche y el pelo aplastado. Iba a tener esta cara hasta las seis.

`tareas.espejo.empanado`
En el vapor había una pasada de mano, a la altura de una cara.


## Mate

Pava, anafe, termo, yerba y bombilla.

`mate.rico.rico`
Rico.

`mate.rico.justo_como_gusta`
Justo como me gusta.

`mate.rico.mate_ruta_3`
Mate y ruta 3. No pedía mucho más.

`mate.rico.este_frio_era`
Con este frío era lo único que andaba bien.

`mate.rico.uno_mas_vuelvo`
Uno más y vuelvo a la caja.

`mate.prompt.abrir_canilla`
Abrir la canilla

`mate.prompt.prender_anafe`
Prender el anafe

`mate.prompt.tacho`
Tacho de basura

`mate.prompt.apagar_anafe`
Apagar el anafe

`mate.prompt.cebar_pava`
Cebar con la pava

`mate.prompt.llenar_pava`
Llenar la pava

`mate.prompt.poner_pava_anafe`
Poner la pava en el anafe

`mate.prompt.pasar_agua_termo`
Pasar el agua al termo

`mate.prompt.cebar`
Cebar

`mate.prompt.echar_yerba`
Echar yerba

`mate.prompt.poner_bombilla`
Poner la bombilla

`mate.prompt.vaciar_yerba`
Vaciar la yerba

`mate.prompt.enjuagar_mate`
Enjuagar el mate

`mate.prompt.convidar_mate`
Convidar un mate

`mate.prompt.acomodar_bombilla`
Acomodar la bombilla

`mate.prompt.tomar`
Tomar

`mate.prompt.tapar_sacudir`
Tapar y sacudir

`mate.prompt.sucio_enjuagalo_pileta`
Sucio  ·  enjuagalo en la pileta

`mate.prompt.vacio_echale_yerba`
Vacío  ·  echale yerba

`mate.prompt.lavado_tira_yerba`
Lavado  ·  tirá la yerba en el tacho

`mate.prompt.sin_bombilla`
Sin bombilla

`mate.prompt.sin_agua_cebalo`
Sin agua  ·  cebalo con el termo o la pava

`mate.agua_salia_helada`
El agua salía helada.

`mate.puchos_tickets_yerba`
Puchos, tickets y la yerba de Sergio.

`mate.estaba_llena`
Ya estaba llena.

`mate.llene_pava`
Llené la pava.

`mate.llene_pava_faltaba`
Llené la pava. Faltaba ponerla en el anafe.

`mate.pava_estaba_vacia`
La pava estaba vacía.

`mate.faltaba_anafe`
Faltaba prender el anafe.

`mate.llene_termo`
Llené el termo.

`mate.llene_termo_agua`
Llené el termo. El agua estaba tibia.

`mate.estaba_vacio`
Estaba vacío.

`mate.golpecito_contra_tacho`
Golpecito contra el tacho. Dejé la bombilla en la mesada.

`mate.golpecito_contra_tacho_2`
Golpecito contra el tacho. Yerba nueva.

`mate.primero_tiraba_yerba`
Primero tiraba la yerba en el tacho.

`mate.enjuague_quedo_listo`
Lo enjuagué. Quedó listo.

`mate.convidar.ruben`
—Gracias, pibe. Si golpean la chapa, preguntá quién es antes de abrir.

`mate.tenia_yerba_primero`
Ya tenía yerba. Primero la tiraba en el tacho.

`mate.estaba_sucio_enjuagaba`
Estaba sucio. Lo enjuagaba antes en la pileta.

`mate.hasta_tres_cuartas`
Hasta las tres cuartas partes. Ahora tapar y sacudir.  [{tecla_tomar}]

`mate.primero_yerba`
Primero la yerba.

`mate.tenia_bombilla`
Ya tenía bombilla.

`mate.bombilla_lugar_ahora`
La bombilla en su lugar. Ahora sí.  [{tecla_tomar}]  Tomar

`mate.clave_lado_bajo`
La clavé del lado bajo. Sin moverla más.

`mate.sin_sacudir_iba`
Sin sacudir. Se me iba a tapar.

`mate.destape_moviendola_poquito`
La destapé moviéndola un poquito. Mal hecho, pero salía.

`mate.sin_bombilla_no`
Sin bombilla no se podía tomar.

`mate.esta_lavado_habia`
Está lavado. Había que tirar la yerba en el tacho y armar otro.

`mate.estaba_vacio_cebaba`
Estaba vacío. Lo cebaba con el termo o con la pava.

`mate.tape_mano_sacudi`
Tapé con la mano, sacudí y lo incliné. La montañita.

`mate.faltaba_bombilla`
Le faltaba la bombilla.

`mate.faltaba_yerba`
Le faltaba yerba.

`mate.todavia_tenia_agua`
Todavía tenía agua.  [{tecla_tomar}]  Tomar

`mate.pava_estaba_vacia_2`
La pava estaba vacía. La llenaba en la pileta.

`mate.termo_estaba_vacio`
El termo estaba vacío. Lo llenaba con la pava.

`mate.uh_agua_estaba`
Uh. El agua estaba hirviendo. Quemé la yerba.

`mate.agua_estaba_tibia`
El agua estaba tibia.

`mate.no_salia_nada`
No salía nada. Se había tapado la bombilla.  [{tecla_tomar}]

`mate.amargo_yerba_quemada`
Amargo. La yerba quemada no se arregla.

`mate.tibio_asi_no`
Tibio. Así no se puede.

`mate.primero_amargo_como`
El primero, amargo. Como siempre.

`mate.esta_lavado`
Está lavado.

`mate.estaba_lavando`
Se estaba lavando.

`mate.sms_diego`
SMS  Diego:  q onda la primer noche solo? no te duermas jaja

`mate.convidar.hombre`
—Gracias, maestro.

`mate.convidar.devuelto`
Me lo devolvió lleno. No había tomado. ¿Y la bombilla?

`mate.movi_bombilla_iba`
Moví la bombilla. Se iba a tapar.

`mate.volco_yerba_todos`
Volcó la yerba por todos lados. Había que enjuagarlo.

`mate.volco_mate_yerba`
Se volcó el mate. Yerba por todos lados.

`mate.seco_pava_olia`
Se secó la pava. Olía a fierro quemado. Había que apagar el anafe.

`mate.pava_estaba_vacia_3`
La pava estaba vacía en el fuego. Había que llenarla en la pileta.


## Mostrador, caja y heladeras

`mostrador.prompt.cigarrera`
Cigarrera

`mostrador.prompt.bandeja_ventanilla`
Bandeja de la ventanilla

`mostrador.prompt.cajon_caja`
Cajón de la caja

`mostrador.prompt.heladera`
Heladera

`mostrador.marca_grande`
{marca} 1,5 l

`mostrador.prompt.devolver_cigarrera`
Devolver a la cigarrera

`mostrador.prompt.abrir_heladera`
Abrir la heladera

`mostrador.prompt.devolver_heladera`
Devolver a la heladera

`mostrador.prompt.cerrar_heladera`
Cerrar la heladera

`mostrador.prompt.dejar_bandeja`
Dejar en la bandeja

`mostrador.prompt.guardar_plata_cajon`
Guardar la plata en el cajón

`mostrador.prompt.sacar_vuelto`
Sacar el vuelto  ·  $ {pesos}

`mostrador.prompt.cerrar_cajon`
Cerrar el cajón

`mostrador.prompt.abrir_cajon`
Abrir el cajón

`mostrador.prompt.marcar`
Marcar $ {pesos} y abrir el cajón

`mostrador.ayuda.cajon`
Cajón de la caja  ·  se abre al marcar una venta


## La estación

Puertas, cosas para mirar y lo que Nico piensa al usarlas.

`mundo.puerta.entrada`
Entrada

`mundo.puerta.servicio`
Servicio

`mundo.puerta.bano`
Baño

`mundo.prompt.mirar_ventanilla`
Mirar por la ventanilla

`mundo.puerta.abrir`
Abrir · {puerta}

`mundo.puerta.paso_atras`
Da un paso atrás para cerrar.

`mundo.puerta.cerrar`
Cerrar · {puerta}

`mundo.prompt.revisar_tablero`
Revisar el tablero

`mundo.prompt.cerrar_canilla`
Cerrar la canilla

`mundo.prompt.escuchar_rejilla`
Escuchar por la rejilla

`mundo.prompt.revisar_caja`
Revisar la caja

`mundo.prompt.leer_ticket`
Leer el ticket

`mundo.prompt.mirar_monitor`
Mirar el monitor

`mundo.prompt.levantar_tubo`
Levantar el tubo

`mundo.prompt.preparar_cafe`
Preparar café

`mundo.prompt.revisar_surtidor`
Revisar surtidor {n}

`mundo.prompt.mirar_renault`
Mirar el Renault

`mundo.prompt.leer_cartel_ruta`
Leer cartel de la ruta

`mundo.caja.treinta_super`
Treinta pesos de súper. Quedó anotado en la cuenta del taller.

`mundo.caja.caja_estaba_cero`
La caja estaba en cero. Todavía no había vendido nada.

`mundo.ticket.todavia_no_habia`
Todavía no había impreso ningún vale.

`mundo.ticket.pie_alarma`
Tel. del shop   42-1148   /   «03:30»

`mundo.ticket.pie`
Tel. del shop   42-1148

`mundo.ticket.titulo`
YPN    /    Duplicado  000842

`mundo.ticket.cuerpo`
RUTA NACIONAL 3     ·     KM 412
14 NOV 2006                       {hora}

Surtidor 2    /    Súper          15,88 L
Patente                           BXR 406

Cuenta corriente            $ 30,00

{pie}

`mundo.monitor.camara_01_playon`
Cámara 02    /    Playón

`mundo.monitor.desde_aca_veia`
Desde acá se veía el surtidor dos.

`mundo.auto.bxr_406_era`
Un Renault 9 blanco. BXR 406. El capó todavía estaba caliente.

`mundo.auto.recien_entraba_espere`
Recién entraba. Esperé a que frenara.

`mundo.auto.renault_9_blanco`
Un Renault 9 blanco. BXR 406.

`mundo.radio.apague_radio`
Apagué la radio.

`mundo.cafe.numeros`
una,dos,tres,cuatro,cinco,seis

`mundo.cafe.casi_horas`
casi {n} horas

`mundo.cafe.mas_horas`
más de {n} horas

`mundo.cafe.mas_hora`
más de {n} hora

`mundo.cafe.doble`
Me hice un café doble. Faltaban {resto} para el relevo.

`mundo.lavabo.cerre_bien_fin`
La cerré bien. Por fin dejó de gotear.

`mundo.rejilla.desde_bano_escuchaba`
Desde el baño se escuchaba hasta la radio del shop.

`mundo.tablero.sergio_habia_marcado`
Sergio había marcado la llave del playón con cinta roja.

`mundo.ventana.despues_dos_atendiamos`
Después de las dos atendíamos por la ventanilla.

`mundo.ruta.ruta_3_kilometro`
Ruta 3, kilómetro 412. A esta hora pasaban más camiones que autos.

`mundo.surtidor1.este_no_habia`
Este no se había usado en toda la noche.

`mundo.surtidor1.carga_super`
Súper  ·  15,88 litros  ·  $ 30,00

`mundo.surtidor1.visor_dos_estaba`
El visor del dos estaba en cero. Todavía no había cargado a nadie.

`mundo.termine_ronda_tocaba`
Terminé la ronda. Me tocaba volver a la caja.


## Utilería

Lo que parece que se usa y no es de la lista, del mate ni de la historia (utileria.gd). Cada cosa tiene su prompt (verbo + objeto) y lo que dice Nico al usarla; las teclas, la canilla, la cadena y la máquina de café hacen algo de verdad.

`utileria.gondola.prompt`
Mirar la góndola

`utileria.gondola`
Papas, galletitas y puré en caja, todo con la etiqueta para adelante. Sergio es un obsesivo.

`utileria.freezer.prompt`
Abrir el freezer

`utileria.freezer`
Palitos de agua y dos potes con escarcha de otra temporada. Lo cerré antes de que se escapara el frío.

`utileria.arbolitos.prompt`
Oler los arbolitos

`utileria.arbolitos`
Pino, vainilla y uno que dice «auto nuevo». Los tres olían igual.

`utileria.golosinas.prompt`
Mirar las golosinas

`utileria.golosinas`
Pastillas, obleas y chicles sueltos. Sergio cuenta las tiras al final del turno: mejor no tocar.

`utileria.vidriera.prompt`
Mirar por la vidriera

> Desde adentro.
`utileria.vidriera.adentro`
Del otro lado del vidrio, la lluvia y el playón vacío. Y mi reflejo, encima de todo.

> Desde la vereda.
`utileria.vidriera.afuera`
Adentro, las góndolas y la caja, todo prendido para nadie.

`utileria.cajas.prompt`
Revisar las cajas

`utileria.cajas`
Aceite YPN, de a doce. Sergio dijo que no se tocan hasta que venga el pedido del jueves.

`utileria.extintor.prompt`
Revisar el matafuego

`utileria.extintor`
Cargado hasta marzo de 2007, con la aguja en verde. Ojalá nunca tuviera que leer las instrucciones.

`utileria.botiquin.prompt`
Abrir el botiquín

`utileria.botiquin`
Curitas, gasa, una venda y una tira de aspirinas vencida en el 2004.

`utileria.luz.prender`
Prender la luz

`utileria.luz.apagar`
Apagar la luz

> La primera vez que apaga la luz del baño.
`utileria.luz_bano.apagada`
A oscuras, el baño se oía más grande. Me quedé con la mano en la tecla.

> La primera vez que apaga la luz del depósito.
`utileria.luz_deposito.apagada`
Quedó la luz del shop entrando por el vano. Las cajas parecían más altas.

`utileria.lavabo.prompt.abrir`
Abrir la canilla

> La primera vez que abre la canilla del baño.
`utileria.lavabo.agua`
Agua helada, de pozo. Me mojé la cara y me despabilé un poco.

`utileria.inodoro.prompt`
Tirar la cadena

`utileria.inodoro`
Funcionaba. Tardaba en cargar, como todo acá.

`utileria.inodoro.cargando`
La mochila todavía se estaba llenando.

`utileria.portarrollo.prompt`
Sacar papel

`utileria.portarrollo`
Quedaba medio rollo. Hasta el cambio de turno alcanzaba, si nadie se ponía creativo.

`utileria.cartel_bano.prompt`
Leer el cartel

`utileria.cartel_bano`
«No tirar papeles en el inodoro». Alguien había tirado igual.

`utileria.cajon.prompt`
Abrir el cajón

`utileria.cajon.vales`
Bolsitas de nailon, un talonario de vales y gomitas para los billetes.

`utileria.cajon.facturas`
Facturas de la distribuidora atadas con un elástico. Nada que me tocara a mí.

`utileria.cajon.pilas`
Pilas de dudosa carga, un destornillador y una linterna sin foco.

`utileria.cajon.biromes`
Un paraguas roto y tres biromes. Ninguna escribía.

`utileria.cajon.vacio`
Vacío. Olía a nafta y a cigarrillo.

`utileria.cajon.llave`
Cerrado con llave. La llave la tiene Sergio.

> El café de la máquina: sale en un vasito que se agarra y se toma con R.
`utileria.cafe.ya_servido`
Ya tenía un café servido. Primero ese.

`utileria.cafe.prompt.tomar`
Tomar el café

`utileria.cafe.sorbo`
Quemaba. Café de máquina, del que deja gusto a vaso.

`utileria.cafe.vacio`
Se terminó. Quedó el vasito vacío.

`utileria.cafe.prompt.tirar`
Tirar el vasito

`utileria.gom_radio.prompt`
Prender la radio de Tito

`utileria.gom_radio`
Ni un ruido. Tito le saca las pilas para que no se las lleven.

`utileria.gom_mate.prompt`
Mirar el mate de Tito

`utileria.gom_mate`
La yerba lavada desde la tarde y la bombilla torcida. El mate de otro no se toca.

`utileria.gom_velador.prompt`
Apagar el velador

`utileria.gom_velador`
Lo apagué y lo volví a prender. Tito lo deja así para que se vea que hay alguien.

`utileria.gom_batea.prompt`
Mirar la batea

`utileria.gom_batea`
Agua negra de buscar pinchaduras. No pensaba meter la mano.

`utileria.gom_herramientas.prompt`
Mirar las herramientas

`utileria.gom_herramientas`
Cada llave colgada en su silueta pintada. Si faltaba una, Tito se iba a dar cuenta.

`utileria.gom_pizarra.prompt`
Leer la pizarra

`utileria.gom_pizarra`
Precios escritos con tiza, tachados y vueltos a escribir. El último cambio era de esa semana.

`utileria.camioneta.prompt`
Mirar la F-100

`utileria.camioneta`
Una F-100 gris, barrosa hasta las manijas. No era mía y no pensaba tocarla.

> Las puertas del Paraje El Tala: se golpean, nadie abre.
`utileria.casa.prompt`
Golpear la puerta

`utileria.casa.primera`
Golpeé dos veces. Nadie. A esa hora en El Tala dormían todos.

`utileria.casa.segunda`
Golpeé otra vez. Un perro ladró del fondo y nada más.

`utileria.casa.otra`
No iba a insistir. No a esa hora.

`utileria.capilla.prompt`
Golpear la puerta de la capilla

`utileria.capilla`
Cerrada con candado. Del otro lado, ni un ruido.

`utileria.almacen.prompt`
Golpear la persiana

`utileria.almacen`
La chapa retumbó en toda la cuadra. Cerrado hasta la mañana, si abre.


## Objetos que se agarran

Nombres que aparecen en "Agarrar …".

`objeto.paquete_yerba`
paquete de yerba

`objeto.billete`
billete de $ {pesos}

`objeto.vuelto`
vuelto de $ {pesos}

`objeto.agarrar`
Agarrar  {cosa}

`objeto.cuaderno_turnos`
cuaderno de turnos

`objeto.vino_termidol_caja`
vino Termidol en caja

`objeto.botella_de`
botella de {marca}

`objeto.bidon_aceite_elaion`
bidón de aceite Elaión

`objeto.cajon_envases`
cajón de envases

`objeto.rollo_papel`
rollo de papel

`objeto.envase_vidrio`
envase de vidrio

`objeto.lata_vacia`
lata vacía

`objeto.botella_agua_villa`
botella de agua Villa del Norte

`objeto.jabon`
jabón

`objeto.romper.sergio_1`
—¿Qué hacés, nene? Eso lo pago yo.

`objeto.romper.sergio_2`
—Pibe, dejá de romper las cosas.

`objeto.romper.sergio_3`
—Tranqui con la mercadería.

`objeto.pelota_tenis`
pelota de tenis

`objeto.bolsa_basura`
bolsa de basura

`objeto.caja`
caja de {cosa}

`objeto.rollo_toallas`
rollo de toallas

`objeto.vaso_cafe`
vasito de café

`objeto.jabon_liquido`
jabón líquido

`objeto.varilla_medicion`
varilla de medición

`objeto.caja_vacia`
caja vacía


## Chiquito

`perro.prompt.acariciar_perro`
Acariciar al perro

`perro.di_pelota_echo`
Le di la pelota. Se echó a morderla.

`perro.temblaba_no_quiso`
Temblaba. No quiso salir de ahí.

`perro.ni_miro_tenia`
Ni me miró. Tenía los ojos clavados afuera.

`perro.prompt.acariciar_chiquito`
Acariciar a Chiquito

`perro.collar`
Estaba empapado. Tenía un collar de cuero gastado con una chapita: CHIQUITO.

`perro.caricia.olio_mano_movio`
Me olió la mano y movió la cola.

`perro.caricia.apoyo_contra_pierna`
Se apoyó contra mi pierna. Pesaba como una bolsa de arena.

`perro.caricia.oreja`
Le rasqué atrás de la oreja. Cerró los ojos.

`perro.caricia.olor`
Olía a perro mojado y a gasoil.

`perro.caricia.lamio`
Me lamió los dedos. Tenía la lengua tibia.

`perro.prompt.cucha_perro`
Cucha del perro

`perro.prompt.cucha_chiquito`
Cucha de Chiquito

`perro.prompt.manta_perro`
Manta del perro

`perro.prompt.manta_chiquito`
Manta de Chiquito

`perro.prompt.plato_perro`
Plato del perro

`perro.prompt.plato_chiquito`
Plato de Chiquito

`perro.mirar.cucha`
Un cartón con una manta encima, contra la pared seca. Alguien le había armado un lugar.

`perro.mirar.manta`
Una manta de cuadros llena de pelos negros. Estaba tibia todavía.

`perro.mirar.plato`
Un plato abollado con agua de lluvia y dos o tres bolitas de alimento.

`perro.prompt.darle_pelota`
Darle la pelota

`perro.acariciar_chiquito`
Acariciar a Chiquito

`perro.acariciar_perro`
Acariciar al perro


## Radio

`radio.prompt.prender_radio`
Prender la radio

`radio.sin_estacion`
Nada, puro ruido entre dos estaciones.

`radio.estacion.ruta`
> AM 740
Radio Ruta

`radio.estacion.movida`
> FM 89.5
La Movida

`radio.estacion.sin_frenos`
> FM 94.1
Sin Frenos

`radio.estacion.pampa`
> FM 97.3
Pampa Adentro

`radio.estacion.arrabal`
> FM 102.7
Arrabal

`radio.prompt.apagar_radio`
Apagar la radio

`radio.prender_radio`
Prender la radio

`radio.prompt.volumen`
{accion}    [Rueda o {tecla_girar}]  Volumen {volumen} %

`radio.prompt.dial`
Cambiar de estación    [Rueda o {tecla_girar}]  Sintonizar    {estacion}


## Gomería El Cruce

`gomeria.prompt.levantar_persiana`
Levantar la persiana

`gomeria.prompt.bajar_persiana`
Bajar la persiana

`gomeria.prompt.leer_libro_trabajos`
Leer el libro de trabajos

`gomeria.prompt.mirar_almanaque`
Mirar el almanaque

`gomeria.prompt.hacer_girar_rueda`
Hacer girar la rueda

`gomeria.prompt.probar_compresor`
Probar el compresor

`gomeria.prompt.prender_tubo`
Prender el tubo

`gomeria.prompt.apagar_tubo`
Apagar el tubo

`gomeria.prompt.volver_leer_libro`
Volver a leer el libro de trabajos

`gomeria.persiana_abajo`
Mejor me corro antes de bajarla.

`gomeria.persiana_algo_abajo`
Había algo abajo de la persiana. Así no bajaba.

`gomeria.libro.titulo`
Gomería El Cruce    /    Libro de trabajos

`gomeria.sabado_11_mendez`
Sábado 11  —  Méndez, acoplado. Dos recapadas. Debe $ 40.

Domingo 12  —  Cerrado.

Lunes 13  —  Camioneta F-100 gris, parche goma trasera. $ 8.
Pagó un tipo de campera de cuero. Preguntó si por acá paraba un Renault 9 blanco. Dijo que era de la señora.
No le dije nada. Se quedó un rato mirando la ruta.

Martes 14  —

`gomeria.arranco_golpe_corto`
Arrancó con un golpe y cortó solo. Tenía presión de sobra.

`gomeria.13_estaba_marcado`
El 13 estaba marcado en birome. Al lado decía «F-100».

`gomeria.giro_rato_largo`
Giró un rato largo. Tito la tenía bien aceitada.


## 01:17 · Mariana y el Renault

Carga, patente, vale, ticket y el favor de la alarma.

`mariana.llega`
Se escucharon ruedas en la piedra. Alguien entraba a la estación.

`mariana.mujer_bajo_renault`
Una mujer bajó del Renault. Salí a atenderla.

`mariana.no_interrumpir`
No quise interrumpirla.

`mariana.reaccion.cerca`
> Mariana, si Nico se le viene encima
—¡Ay! Me asustaste.

`mariana.reaccion.mirada`
> Mariana, si Nico se le queda mirando
—¿Qué? ¿Pasa algo?

`mariana.pedido`
> Mariana
Buenas. ¿Me ponés treinta de súper? Disculpá, ¿siguen tomando la cuenta del taller?

`mariana.pedido.r1`
> responde Nico
Sí. ¿Te hago un vale?

`mariana.taller`
> Mariana
Sí, a nombre de Taller El Vasco. Si podés, dame una copia con la patente. Después se me arma un lío.

`mariana.taller.r1`
> responde Nico
Dale. Son treinta de súper.

`mariana.taller.despues`
Tenía que cargarle treinta de súper en el dos.

`mariana.necesitaba_patente_para`
Necesitaba la patente para la cuenta del taller.

`mariana.todavia_estaba_cargando`
Todavía estaba cargando.

`mariana.primero_tenia_hablar`
Primero tenía que hablar con la clienta.

`mariana.para_pidio_treinta`
Pará. Me pidió treinta de súper. Mejor reviso el importe.

`mariana.importe`
> Surtidor 2   /   Súper
Levanté el pico. ¿Cuánto me había pedido?

`mariana.importe.r1`
> responde Nico
$ 20

`mariana.importe.r2`
> responde Nico
$ 30

`mariana.importe.r3`
> responde Nico
Lleno

`mariana.corta_surtidor_para`
[ Corta el surtidor ]   [{tecla_usar}]  Devolver el pico

`mariana.bxr_406_anote`
BXR 406. Me anoté la patente en la mano y volví a la caja.

`mariana.bxr_406_renault`
BXR 406. Un Renault 9 blanco.

`mariana.tenia_pasar_detras`
Tenía que pasar detrás del mostrador.

`mariana.esa_no_era`
Esa no era. Me la había anotado en la mano. [{tecla_ronda}]

`mariana.imprimi_vale_faltaba`
Imprimí el vale. Faltaba darle la copia de la izquierda.

`mariana.chapa`
> Caja  /  Cuenta del taller
Súper · 15,88 litros · $ 30,00. ¿Qué patente va en el vale?

`mariana.chapa.r1`
> responde Nico
BRX 406

`mariana.chapa.r2`
> responde Nico
BXR 460

`mariana.chapa.r3`
> responde Nico
BXR 406

`mariana.espere_acercara_mostrador`
Esperé a que se acercara al mostrador.

`mariana.todavia_no_habia`
Todavía no había impreso el vale.

`mariana.favor`
> Mariana
¿Te molesta si paro un rato acá al costado, donde dice descanso? Hace un rato cabeceé al volante.

`mariana.favor.r1`
> responde Nico
Para nada. Abajo del cartel hay lugar.

`mariana.promesa`
> Mariana
¿Si a las tres y media sigo ahí me despertás? Me da miedo quedarme dormida hasta que aclare.

`mariana.promesa.r1`
> responde Nico
Te pongo una alarma en mi celular.

`mariana.promesa.r2`
> responde Nico
¿Tenés que llegar a algún lado temprano?

`mariana.viaje`
> Mariana
Mi vieja abre la panadería a las cinco. Quiero estar cuando saque los primeros libritos. Los de las seis ya son de ayer, dice ella.

`mariana.viaje.r1`
> responde Nico
¿Te está esperando?

`mariana.viaje.r2`
> responde Nico
¿Y por qué no viajaste de día?

`mariana.madre`
> Mariana
No sabe que voy. Si le aviso, se queda toda la noche en la cocina con la radio bajita, a ver si escucha el auto.

`mariana.desvio`
> Mariana
De día me ve salir todo el taller, y alguno le va con el cuento a mi ex antes del mediodía. De noche no pregunta nadie. Mejor así.

`mariana.descanso`
Estacionó al costado, abajo del cartel de descanso, y apagó las luces.

`mariana.numeros.prompt`
Leer el papelito

`mariana.numeros.titulo`
Papelito pegado al lado del fijo

`mariana.numeros.cuerpo`
Sergio (casa) ........ 42-0731
Comisaría ............. 42-1010

Vales del Vasco: carpeta azul.
Cualquier duda, llamame. A la hora que sea.     S.

`mariana.consulta`
> Fijo, si Nico levanta el tubo mientras Mariana duerme, en la hora muerta o antes del café
Había tono. Pegado al lado del teléfono, el papelito de Sergio con los números de siempre.

`mariana.consulta.r1`
> responde Nico
Llamar a la casa de Sergio por el vale

`mariana.consulta.r2`
> responde Nico
Colgar

`mariana.ser_vale`
> Sergio  /  Por teléfono
¿Nico? Sí, el del Vasco va a la carpeta azul. ¿Qué pasó? ¿No te firmó la chica?

`mariana.ser_vale.r1`
> responde Nico
¿Cómo sabés que era una chica?

`mariana.ser_vale.r2`
> responde Nico
¿Guardo las dos copias?

`mariana.ser_viaje`
> Sergio  /  Por teléfono
Llamó un tipo a casa preguntando. Que se le había quedado la mujer en la ruta, con el Renault del Vasco. Le dije que hasta que me fui no había parado nadie.

`mariana.ser_vuelto`
> Sergio  /  Por teléfono
Una para ella y una para nosotros. Dásela en mano. Ya me vinieron a pedir duplicados y después andan revisando quién cargó y a qué hora.

`mariana.ser_vale_fin.r1`
> responde Nico
Ah, bueno. Gracias, Sergio.

`mariana.renault`
Se había hecho un ovillo en el asiento de atrás. Apenas se le veía el borde de la campera.

`mariana.renault_madre`
Dormía hecha un ovillo en el asiento de atrás. A las cinco salían los libritos.

`mariana.promesa.despues`
[{tecla_celular}]  Abrir el celular y programar las 03:30.

`mariana.despedida`
> Mariana
Gracias, Nico. Si me ves dormida, golpeá fuerte. Tengo el sueño pesadísimo.

`mariana.despedida.r1`
> responde Nico
Quedate tranquila. A las tres y media.

`mariana.vida.golpea`
> Hora muerta: Mariana baja del Renault y golpea la ventanilla
[ Un golpecito tímido en la ventanilla ]

`mariana.vida.sola`
> Si Nico no la atiende y está cerca del frente
La chica del Renault se cansó de esperar y se fue para el costado, abrazada a la campera.

`mariana.vida.auto_vacio`
> Si Nico mira el Renault mientras ella anda afuera
Atrás no había nadie. Había dejado el Renault sin traba.

`mariana.noche`
> Mariana, por la ventanilla
Perdoná, Nico. ¿El baño de afuera está abierto? Me desperté muerta de frío y ya no me duermo más.

`mariana.noche.r1`
> responde Nico
Sí, por el costado. Se traba de adentro.

`mariana.senal`
> Mariana
Gracias. ¿Y acá agarra el celular? Le quiero avisar a mi hermana que llego a la mañana y me salta el contestador.

`mariana.senal.r1`
> responde Nico
Adentro agarra una rayita. ¿Tu hermana te espera?

`mariana.senal.r2`
> responde Nico
Ni idea. Probá más cerca de la ruta.

`mariana.senal.chau`
—Dale. Gracias, Nico.

`mariana.hermana`
> Mariana
La Vero. Vive enfrente de lo de mi vieja. Es la única que sabe que voy. Si a las cinco no le mando un mensajito, es capaz de salir a buscarme por la ruta.

`mariana.hermana.r1`
> responde Nico
¿Y el trabajo? ¿Te dieron franco?

`mariana.hermana.r2`
> responde Nico
Si querés, después la llamás del fijo.

`mariana.trabajo`
> Mariana
Renuncié. Llevaba los papeles del taller del Vasco: vales, facturas, el teléfono. El Vasco me dejó cargar a cuenta hasta allá. Es lo último que me firma.

`mariana.trabajo.r1`
> responde Nico
Bien por vos.

`mariana.fijo_gracias`
> Mariana
¿En serio? Gracias. Me queda una rayita de batería y la estoy cuidando como oro.

`mariana.fijo_gracias.r1`
> responde Nico
Cuando quieras.


## 01:45 · Rubén y los envases

`ruben.golpes_abierta`
[ Dos golpes cortitos contra la chapa corrida. Rubén esperaba en el umbral. ]

`ruben.dos_golpes_puerta`
[ Dos golpes en la puerta de chapa del depósito ]

`ruben.salude_mano`
Lo saludé con la mano.

`ruben.ruben_fue_sergio`
Rubén se fue. Quedaba lo de la lista.

`ruben.reaccion.cerca`
> Rubén, si Nico se le viene encima
—Eh, eh. Tranqui, flaco.

`ruben.reaccion.mirada`
> Rubén, si Nico se le queda mirando
—¿Qué mirás? ¿Te debo algo?

`ruben.envases`
> Rubén
Te traje los envases, pibe. Dos golpes cortitos y sabés que soy yo. Ah, y dejale prendida la luz del playón a la chica del Renault.

`ruben.envases.r1`
> responde Nico
Dale, Rubén. Buen viaje.


## Hora muerta · El fijo

Sergio llama si la lista no avanza y recuerda lo que falta para que siga la noche; un número equivocado si la lista está y ya pasó el camionero.

`telefono.ser_lista.trabado`
No pasa nada, pibe. La primera noche es así.

`telefono.ser_lista.bien`
Bien, bien.

`telefono.ser_hola`
> Sergio  /  Por teléfono
¿Nico? Soy Sergio. No me puedo dormir, che. ¿Cómo viene la lista?

`telefono.ser_hola.r1`
> responde Nico
Bien. Voy de a poco.

`telefono.ser_hola.r2`
> responde Nico
Medio trabado.

`telefono.ser_lista.r1`
> responde Nico
Dale. Ahora lo hago.

`telefono.ser_chau`
> Sergio  /  Por teléfono
Y a las dos cerrás todo, ¿eh? Ni conocidos. Andá, que se te lava el mate.

`telefono.ser_chau.r1`
> responde Nico
Chau, Sergio.

`telefono.eq_chau`
> Un muchacho  /  Por teléfono
Uh, perdoná, flaco. Me pasaron cualquier número. ¿No sabés de alguno que ande a esta hora?

`telefono.eq_chau.r1`
> responde Nico
A esta hora, ninguno. Suerte.

`telefono.eq_hola`
> Un muchacho  /  Por teléfono
¿Remises La Estrella? Necesito un auto para Tres Arroyos. Ahora, si puede ser.

`telefono.eq_hola.r1`
> responde Nico
No, acá es la YPN del 412.

`telefono.suena`
[ Suena el teléfono de la caja ]

`telefono.dejo_de_sonar`
El teléfono dejó de sonar.

`telefono.recordatorio.donde.basura`
La basura va al contenedor, atrás del depósito. Y bolsa nueva en los tres tachos.

`telefono.recordatorio.donde.trapear`
El balde y el trapeador están en el depósito. Con este barro, el shop se marca enseguida.

`telefono.recordatorio.donde.reponer`
Las cajas para la góndola y la heladera están en el depósito, rotuladas.

`telefono.recordatorio.donde.tanques`
La varilla está en el playón, junto a las bocas. Lo que marca, anotalo en la planilla.

`telefono.recordatorio.nombre.basura`
la basura

`telefono.recordatorio.nombre.piso`
el piso

`telefono.recordatorio.nombre.reposicion`
la reposición

`telefono.recordatorio.nombre.tanques`
los tanques

`telefono.recordatorio.antes_gente`
Que no caiga nadie sin la basura y el piso hechos, ¿eh?

`telefono.recordatorio.antes_gente.basura`
Que no caiga nadie sin la basura sacada, ¿eh?

`telefono.recordatorio.antes_gente.trapear`
Que no caiga nadie con el piso sucio, ¿eh?

`telefono.recordatorio.antes_cerrar`
No me cerrés sin reponer y sin los tanques, ¿eh?

`telefono.recordatorio.antes_cerrar.reponer`
No me cerrés sin reponer, ¿eh?

`telefono.recordatorio.antes_cerrar.tanques`
No me cerrés sin medir los tanques, ¿eh?

`telefono.recordatorio.listo`
Ya está todo, ¿no? Bien, pibe. Entonces cerrá tranquilo.

`telefono.recordatorio.falta`
{antes} {donde}

`telefono.recordatorio.despues`
Y después {tarea}.


## Hora muerta · El camionero

Pide por la ventanilla, paga y comenta la camioneta.

`camionero.hay_alguien_pibe`
—¿Hay alguien? Pibe…

`camionero.vuelto_pibe`
—¿Y el vuelto, pibe?

`camionero.pibe_veni_cachito`
—¡Pibe! Vení un cachito.

`camionero.deja_pibe_paro`
—Dejá, pibe. Paro en Tres Arroyos.

`camionero.deja_vuelto_pibe`
—Dejá el vuelto, pibe. Me voy.

`camionero.reaccion.cerca`
> el camionero, si Nico se le viene encima
—Despacio, pibe. Hay lugar.

`camionero.reaccion.mirada`
> el camionero, si Nico se le queda mirando
—¿Me conocés de algún lado?

`camionero.bueno_buen_turno`
—Bueno, buen turno, pibe.

`camionero.derbi_cola_coca`
—Un Derbi y una Cola-Coca grande, pibe. En la bandeja.

`camionero.te_deje_diez`
—Te dejé diez pesos en la bandeja, pibe.

`camionero.son_tres_con_treinta`
—Son tres con treinta de vuelto, pibe.

`camionero.golpean_ventanilla_izquierda`
[ Golpean la ventanilla, a la izquierda de la entrada ]

`camionero.salude_mano`
Lo saludé con la mano.

`camionero.pedido_pensado`
Un Derbi y una Cola-Coca grande. Los cigarrillos, atrás de la caja; la cola, en la heladera.

`camionero.cli_pedido`
> El camionero
Buenas, pibe. ¿Atendés? Dame un atado de Derbi y una cola, de la grande. Ponelo en la bandeja, que dejé el camión en la entrada.

`camionero.cli_pedido.r1`
> responde Nico
Ya te lo alcanzo.

`camionero.cli_chau.ni_idea`
Hace un rato largo que está ahí, para el lado de la gomería. Cuando pasé no había nadie adentro.

`camionero.cli_chau.que_camioneta`
Una camioneta clarita, para el lado de la gomería. Cuando pasé no había nadie adentro.

`camionero.cli_paga`
> El camionero
Gracias, pibe. —Se guardó el vuelto sin contarlo—. Che, ¿esa camioneta parada en la banquina, sin luces, es de alguien de acá?

`camionero.cli_paga.r1`
> responde Nico
Ni idea. Capaz que es alguno durmiendo.

`camionero.cli_paga.r2`
> responde Nico
¿Qué camioneta?

`camionero.cli_chau`
> El camionero
—Se encogió de hombros—. Bueno, buen turno, pibe. Cerrá bien.

`camionero.cli_chau.r1`
> responde Nico
Buen viaje.

`camionero.sobre_entrada_escucho`
Sobre la entrada se escuchó la puerta de un camión.

`camionero.eso_cola_grande`
—Eso. Y la cola grande.

`camionero.esa_derbi`
—Esa. Y el Derbi.

`camionero.joya_toma_cobrate`
—Joya. Tomá, cobrate de diez.

`camionero.esa_no_grande`
—Esa no, la grande, pibe.

`camionero.alcanza_pibe`
—Con una alcanza, pibe.

`camionero.atado_nomas_pibe`
—Un atado nomás, pibe.

`camionero.esos_no_pibe`
—Esos no, pibe. Derbi.

`camionero.esa_no_cola`
—Esa no. Cola-Coca, la grande, pibe.

`camionero.eso_no_pibe`
—¿Y eso? No, pibe. Un Derbi y una cola grande.


## Hora muerta · Inquietud

Microeventos de `inquietud.gd` entre el relevo y el cierre: cosas chicas, sin nada sobrenatural, que
pasan cuando Nico está solo. Nico comenta poco y duda de sí mismo.

`inquietud.patente`
> Patente de la F-100 gris (cartel 3D, adelante y atrás).
UGR 471

`inquietud.radio_hora`
> La radio vuelve después de un corte con otra voz, que dice mal la hora.
«…y en Radio Ruta son las tres y doce minutos.»

`inquietud.radio_hora.nico`
¿Las tres y doce? El reloj decía {hora}.

`inquietud.radio_otra.nico`
La radio cortó y volvió en {estacion}. No la toqué. ¿La toqué?

`inquietud.fijo`
El fijo sonó una vez y cortó.

`inquietud.perro`
Chiquito se quedó mirando el campo. Yo no veía nada.

`inquietud.f100_vuelta`
Una camioneta gris, para el otro lado. Igual de despacio.

`inquietud.luz_bano`
¿La luz del baño no estaba prendida?

`inquietud.agua`
Se oía correr agua en el baño.

`inquietud.agua.cerrada`
La canilla estaba cerrada. Goteaba, nada más.

`inquietud.agua.cerrada_bien`
> Si Nico ya había cerrado bien la gotera.
La canilla estaba cerrada. Ni una gota.

`inquietud.cuaderno`
El cuaderno no estaba ahí. ¿O sí?

`inquietud.puerta`
¿No estaba cerrada la puerta del baño?

`inquietud.ripio`
Pasos en el ripio, atrás del local. Chiquito no ladró.

`inquietud.motor_ida`
> Solo si Nico estaba cerca de la ruta o mirando para ese lado y no llegó a verla.
Un motor regulando despacito.

`inquietud.motor_vuelta`
Ese motor otra vez. Del otro lado.

`inquietud.motor_solo`
El motor bajó de vueltas en el frente.

`inquietud.apaga`
> Solo si el portazo se oyó desde donde estaba Nico o miraba para ese lado.
[ Se cerró una puerta del lado de la banquina ]

`inquietud.banquina.se_va`
Prendió las luces y se fue, despacio.

`inquietud.reflejo`
Era mi reflejo. Tenía que ser mi reflejo.

`inquietud.eco.libro`
> Al cerrar el libro de la gomería, si vio pasar la F-100 las dos veces.
Una F-100 gris. Me quedé mirando el renglón.

`inquietud.eco.manos`
> Desde las 03:12, mirando las manos en el vidrio, si vio el reflejo. Si no lo vio, las manos quedan sin comentario.
Ahí. Ahí era donde vi mi reflejo.

`inquietud.eco.puerta`
> Desde las 03:12, mirando la puerta del baño, si antes la encontró entreabierta.
La misma puerta.


## 02:05 · Cierre

`cierre.antes_cafe_sergio`
Antes del café, Sergio me había pedido que cerrara las dos puertas.

`cierre.cafe_0312`
El tiempo pasó despacio. Me quedé tomando café atrás del mostrador.


## 03:12 · La madrugada

El Renault vuelve, el hombre en la ventanilla, el fijo, los golpes y la ayuda.

`madrugada.protegida`
Gracias. ¿Puedo usar el teléfono? No me queda batería.

`madrugada.protegida.r1`
Sí. Está al lado de la caja.

`madrugada.protegida.conto`
¿Por qué le dijiste que me ibas a despertar? Por eso sabía dónde estaba.

`madrugada.protegida.conto.r1`
No sabía quién era. Perdoname.

`madrugada.protegida.fijo`
> Si a las dos Nico le ofreció el fijo
Gracias. ¿Me prestás el fijo, como me dijiste? No me queda nada de batería.

`madrugada.protegida.pidio`
Gracias. ¿Llamaste a alguien?

`madrugada.protegida.pidio.r1`
Sí. Están viniendo.

`madrugada.ayuda.el_fijo`
—El fijo, Nico.

`madrugada.entrada.cerra`
—Cerrá, por favor.

`madrugada.entrada.cerro_ella`
Mariana cerró la chapa ella misma.

`madrugada.suena_despertador`
[ Suena el despertador ]

`madrugada.heladera_apagada`
Se había apagado el motor de la heladera. Escuché pasos al costado.

`madrugada.vidrio.espera`
Tenía la cara casi pegada al vidrio. El aliento lo empañaba y se borraba.

`madrugada.termo_lleno`
Llené el termo. El hombre seguía en la ventanilla.

`madrugada.renault_no_estaba`
El Renault ya no estaba. Capaz que había decidido seguir viaje.

`madrugada.monitor_caja_imagen`
En el monitor de la caja, la imagen del playón saltó. Algo había cruzado.

`camara.insiste_pasos`
Afuera, del lado de los surtidores, alguien pisó el ripio. Después, nada.

`camara.playon_vacio`
Miré el playón por el vidrio. No había nadie. Solo la lluvia y la luz de la marquesina.

`camara.ripio`
[ Piedras, del lado del depósito. Alguien que se va rápido ]

`camara.picaporte`
[ El picaporte de la chapa. Una vez, despacio ]

`camara.barro`
Barro fresco en el umbral de la chapa. Dos pisadas para adentro y una para afuera.

`camara.hombre_chapa_abierta`
> El hombre
—Tenés la de chapa abierta, maestro. Pasé por el costado. Se te va a llenar de agua.

`madrugada.otra_vez_mismo`
Otra vez el mismo ruido de motor.

`madrugada.alguien_golpea_ventanilla`
[ Alguien golpea la ventanilla a la izquierda de la entrada ]

`madrugada.golpes_ventanilla`
[ Golpes en la ventanilla ]

`madrugada.seguia_otro_lado`
Seguía del otro lado del vidrio, mirándome.

`madrugada.vidrio_devolvia_propio`
El vidrio me devolvía mi propio reflejo.

`madrugada.agua_maestro`
—¿Y el agua, maestro?

`madrugada.buscar`
Mi señora. Viene atrás, tapada con la campera. La pobre no da más.

`madrugada.buscar.conto`
¿A las tres y media te dijo? Mirá vos. Ahora duerme atrás. No hace falta que la llames.

`madrugada.buscar.callado`
Gracias, maestro. Bien caliente, ¿eh? Que el viaje es largo.

`madrugada.agua.revela`
—La señora duerme atrás, ¿viste? No le hagas ruido con la cafetera.

`madrugada.vidrio.agua`
Me miraba sin parpadear. Esperaba el termo.

`madrugada.agua`
> El hombre
Buenas, maestro. ¿Me llenás el termo? Estoy haciendo ruta desde anoche.

`madrugada.agua.r1`
> responde Nico
¿Y la mujer que manejaba el Renault?

`madrugada.agua.r2`
> responde Nico
¿Viene con la chica que me pidió que la despertara a las tres y media?

`madrugada.agua.r3`
> responde Nico
Dale, dejame el termo ahí.

`madrugada.buscar.r1_callado`
> responde Nico
Ya vuelvo.

`madrugada.buscar.r1`
> responde Nico
Te lleno el termo. Esperame acá.

`madrugada.buscar.despues`
El agua caliente estaba en la cafetera.

`madrugada.buscar.despues_campera`
> Si Nico se asomó al Renault a la una y media
El agua caliente estaba en la cafetera. Atrás del Renault se veía la campera con el sol, hecha un ovillo, igual que a la una y media. No se movía.

`madrugada.maestro_termo`
—Maestro. El termo.

`madrugada.termo`
Gracias. Che… ¿No tendrás otra llave del baño? Está ocupado hace rato.

`madrugada.termo.callado`
Gracias. La señora duerme atrás, ¿viste? Che… ¿No tendrás otra llave del baño? Está ocupado hace rato.

`madrugada.observar`
Mirar al hombre

`madrugada.preguntar`
Hablar con el hombre

`madrugada.ronda_pano`
[ Dos golpecitos, más a la derecha ]

`madrugada.vidrio.ronda`
Miraba por encima de mi hombro, para el lado del depósito.

`madrugada.ronda`
> El hombre
¿Siempre estás vos solo a esta hora?

`madrugada.ronda.r1`
> responde Nico
¿Por qué? ¿Necesitás algo más?

`madrugada.ronda.r2`
> responde Nico
El encargado anda por ahí.

`madrugada.ronda_auto`
> El hombre
No, nada. Me pareció que había alguien más. Recién, cuando pasé por atrás.

`madrugada.ronda_auto.r1`
> responde Nico
Debe haber sido el perro.

`madrugada.ronda_encargado`
> El hombre
¿Ah, sí? —Miró por encima de mi hombro, para el lado del depósito—. No lo vi entrar.

`madrugada.ronda_encargado.r1`
> responde Nico
Está atrás.

`madrugada.termo.r1`
> responde Nico
Se traba de adentro. No tengo otra.

`madrugada.telefono_dejo_sonar`
El teléfono dejó de sonar. Escuché una voz en la puerta de servicio.

`madrugada.vidrio.llamada`
No le saqué los ojos de encima mientras sonaba el teléfono.

`madrugada.fijo`
> Mariana  /  Por teléfono
Soy la chica del Renault. Estoy en el baño del costado. El hombre que está ahí no vino conmigo.

`madrugada.fijo.bateria`
> Mariana  /  Por teléfono, si a las dos Nico le ofreció el fijo
Soy Mariana, la del Renault. Me queda una rayita, escuchame. Estoy en el baño del costado. El hombre que está ahí no vino conmigo.

`madrugada.fijo.r1`
> responde Nico
¿Cómo hizo para llevarse el auto?

`madrugada.habia_llamado_quedaba`
Ya había llamado. Quedaba esperar.

`madrugada.habia_tono`
Había tono.

`madrugada.llave`
> Mariana  /  Por teléfono
Es mi ex. Todavía tiene una copia de la llave. Me encerré cuando lo vi bajar de una camioneta. ¿Sigue en la ventanilla?

`madrugada.llave.hermana`
> Mariana  /  Por teléfono, si a las dos le contó de la hermana
Es mi ex. Todavía tiene una copia de la llave. Me encerré cuando lo vi bajar de una camioneta. A la Vero no la pude ubicar. ¿Sigue en la ventana?

`madrugada.llave.r1`
> responde Nico
Sí. Del otro lado del baño hay una puerta de chapa.

`madrugada.vidrio.perdida`
Seguía ahí, con las manos en los bolsillos. Miraba para adentro.

`madrugada.pasos`
> Mariana  /  Por teléfono
Saqué el número del ticket. Voy a salir cuando él mire para adentro. Te golpeo dos veces, ¿sí?

`madrugada.pasos.r1`
> responde Nico
Dos veces. Te espero.

`madrugada.pasos.despues`
[ Golpes en el vidrio del frente ]

`madrugada.perdida`
> Una voz  /  Desde el costado
¡Nico! Soy la del Renault. Me escondí en el baño. Distraelo. Cuando vuelva a golpear dos veces, abrime.

`madrugada.perdida.r1`
> responde Nico
Voy a la ventanilla. Quedate ahí.

`madrugada.duda.r1`
Mi vieja. Siempre llama a esta hora.

`madrugada.duda.r2`
El encargado. Está por llegar.

`madrugada.duda.r3`
¿Esa F-100 gris es tuya?

`madrugada.duda`
> El hombre
¿Quién era? Me pareció escuchar la voz de mi mujer.

`madrugada.duda.insiste`
> El hombre, del otro lado del vidrio
—Maestro… ¿Quién era?

`madrugada.duda.se_cansa`
Dejó de golpear. Se quedó parado contra el vidrio, mirando para adentro.

`madrugada.f100`
> El hombre
No. —Se quedó mirándome sin parpadear—. ¿Quién te habló de una F-100?

`madrugada.f100.r1`
> responde Nico
Nadie. Pregunto.

`madrugada.rejilla`
Estaba parado abajo de la rejilla del baño, con el oído contra la pared.

`madrugada.chofer`
Del auto se había bajado un tipo solo. No llegaba a ver quién iba atrás.

`madrugada.costado`
[ Golpes del lado del baño ]

`madrugada.duplicado`
> El hombre
Bueno, maestro. Antes de que me olvide, me falta la copia del vale. El del Renault. ¿Me lo pasás por abajo?

`madrugada.duplicado_f100`
> El hombre
Preguntás mucho vos. Buscame el vale del Renault, dale. En la copia que te quedaste figura la hora, ¿no?

`madrugada.duplicado_relevo`
> El hombre
Mejor, así lo espero. Mientras tanto pasame un duplicado del vale del Renault, que en la copia de ella no se lee la hora.

`madrugada.duplicado.r1`
> responde Nico
Lo guardé con los del taller. Tendría que buscarlo.

`madrugada.duplicado.r2`
> responde Nico
Los duplicados los da el encargado.

`madrugada.insiste_encargado`
> El hombre
Sergio me dijo que te lo pidiera a vos. Llamalo a la casa si querés. Decile que soy el que lo llamó por la chica.

`madrugada.insiste_carpeta`
> El hombre
En la carpeta azul. Ahí los guardan ustedes. Mirá que yo cargaba acá cuando vos todavía ibas a la escuela.

`madrugada.insiste.r1`
> responde Nico
Primero necesito la firma de ella. ¿La llamás?

`madrugada.insiste.r2`
> responde Nico
Esperá ahí. Ahora te averiguo.

`madrugada.firma`
> El hombre
Te dije que está durmiendo. ¿Para qué la vamos a despertar? Si querés te firmo yo, que tengo la misma letra.

`madrugada.espera_afuera`
> El hombre
Acá te espero. No voy a ir a ningún lado. Total, desde acá veo las dos puertas.

`madrugada.soltar_vale.r1`
> responde Nico
Dame un minuto, entonces.

`madrugada.no_ibas_despertar`
—¿No la ibas a despertar a las tres y media?

`madrugada.vas_atender_eso`
—¿Vas a atender eso?

`madrugada.dos_golpes_puerta`
[ Dos golpes en la puerta de chapa ]

`madrugada.vidrio.alarma`
No se movía. La lluvia le chorreaba por la cara y no se la secaba.

`madrugada.dos_golpes_puerta_2`
[ Dos golpes en la puerta de servicio ]

`madrugada.vidrio.golpes`
Él también había escuchado los golpes. Giró la cabeza hacia el costado.

`madrugada.soy_yo_nico`
—Soy yo, Nico. Por favor.

`madrugada.puerta`
> Una voz  /  Al otro lado de la chapa
Nico, soy Mariana. Abrime. Está mirando para el otro lado.

`madrugada.puerta.r1`
> responde Nico
Abrirle y dejarla pasar

`madrugada.puerta.r2`
> responde Nico
Pedirle que espere

`madrugada.negativa`
> Nico
La mano me temblaba. Del otro lado de la chapa se escuchaba cómo le castañeteaban los dientes.

`madrugada.negativa.r1`
> responde Nico
Abrirle

`madrugada.negativa.r2`
> responde Nico
Dejar la puerta cerrada

`madrugada.quede_quieto_escuche`
Me quedé quieto. Escuché cómo se alejaba. Del lado de la ruta venía una luz.

`madrugada.quieto`
> Nico
Me quedé quieto. Escuché cómo se alejaba y después, otra vez, los dos golpes. Esta vez en el vidrio de adelante.

`madrugada.quieto.r1`
> responde Nico
Volver a la caja

`madrugada.mariana_quedo_lado`
Mariana se quedó al lado de los cajones.

`madrugada.nico`
—Nico…

`madrugada.dos_golpes`
> Mariana
Dos golpes en el vidrio. Otros dos. —No le abras. Así golpeaba él cuando volvía de trabajar.

`madrugada.dos_golpes.r1_pidio`
> responde Nico
Ya llamé. Están viniendo.

`madrugada.dos_golpes.r1`
> responde Nico
Voy a pedir ayuda.

`madrugada.mariana_miraba_telefono`
Mariana miraba el teléfono de la caja.

`madrugada.nico_prestas_telefono`
—Nico, ¿me prestás el teléfono?

`madrugada.nico_fijo_favor`
—Nico. El fijo. Por favor.

`madrugada.mariana_paso_lado`
Mariana pasó al lado mío y fue hasta el fijo.

`madrugada.mariana_colgo_vienen`
Mariana colgó. —Ya vienen.

`madrugada.marcar`
> Fijo
Al lado del teléfono estaban los dos números que había pegado Sergio con cinta.

`madrugada.marcar.r1`
> responde Nico
Comisaría

`madrugada.marcar.r2`
> responde Nico
La casa de Sergio

`madrugada.marcar.r3`
> responde Nico
Colgar

`madrugada.comisaria`
> Comisaría  /  Por teléfono
Comisaría, buenas noches.

`madrugada.comisaria.r1`
> responde Nico
Llamo de la YPN de la ruta, kilómetro 412. Hay un hombre afuera y una chica que necesita ayuda.

`madrugada.casa`
> Sergio  /  Por teléfono
¿Nico? ¿Qué pasó?

`madrugada.casa.r1`
> responde Nico
Hay un tipo afuera. Hay una chica que necesita ayuda.

`madrugada.ayuda_viene.comisaria`
> Comisaría  /  Por teléfono
Ya sale un móvil. No le abra a nadie y quédese adentro.

`madrugada.ayuda_viene.comisaria.r1`
> responde Nico
Gracias.

`madrugada.ayuda_viene.sergio`
> Sergio  /  Por teléfono
Voy para allá. Llamo yo a la comisaría. No abras el frente, ¿me escuchaste?

`madrugada.ayuda_viene.sergio.r1`
> responde Nico
Sí.

`madrugada.colgue_ahora_habia`
Colgué. Ahora había que esperar.

`madrugada.sobre_ruta_lejos`
Sobre la ruta, lejos, se prendió una luz.

`madrugada.casa_atras_prendio`
En la casa de atrás se prendió una luz.

`madrugada.retirada.encargado`
> Retirada: si Nico le dijo que los duplicados los da el encargado
—Decile al encargado que mañana paso por el vale. Él sabe quién soy.

`madrugada.retirada.carpeta`
> Retirada: si Nico le dijo que el vale estaba con los del taller
Golpeó el vidrio con un dedo y señaló atrás mío, para el lado de la carpeta azul.

`madrugada.retirada.relevo`
> Retirada: si Nico le dijo que el encargado estaba por llegar
Miró el reloj dos veces. Le había dicho que el encargado estaba por llegar.

`madrugada.retirada.ronda`
> Retirada: si Nico le habló en la ronda
Miró otra vez por encima de mi hombro, como cuando me preguntó si estaba solo.

`madrugada.retirada.picaporte`
> Retirada con Mariana adentro: el hombre rodea el local hasta la chapa
[ Alguien prueba el picaporte de la chapa. Despacio. ]

`madrugada.retirada.golpes`
[ Dos golpes en la chapa. Los mismos dos golpes. ]

`madrugada.retirada.voz`
—Mariana. Ya sé que estás ahí adentro. Dale, que se hace tarde.

`madrugada.renault_doblo_hacia`
El Renault dobló hacia la ruta sin prender las luces.

`madrugada.vidrio.arqueo`
Seguía parado contra el vidrio. No había parpadeado.

`madrugada.escucho_portazo_lado`
Se escuchó un portazo del lado del estacionamiento.

`madrugada.habia_quedado_dormido`
Me había quedado dormido con el anafe prendido. Lo apagué; la pava estaba tibia, por la mitad.

`madrugada.corri_para_dejarla`
Me corrí para dejarla pasar.


## Planilla, arqueo y finales

Carteles de cada final, el diario y la pantalla de cierre.

`final.radio_0341`
[ Radio Ruta ]  —…tres y cuarenta y uno en la ruta tres. Sigue la llovizna.

`final.planilla_relevo_seguia`
La planilla de relevo seguía en el mostrador, con el renglón de novedades en blanco.

`final.planilla.titulo`
YPN    /    Planilla de relevo

`final.martes_14_noviembre`
Martes 14 de noviembre de 2006

Entrega     Sergio  ·  00:48
Recibe       ____________

Novedades   Sin novedad. Envases para Rubén.

Firma de quien recibe   ____________

`final.firma`
> Planilla de relevo
Entrega: Sergio, 00:48. Recibe: Nico. Novedades del turno: dejé un renglón para cada cosa y no me alcanzó.

`final.firma.r1`
> responde Nico
Anotar lo que pasó y firmar

`final.arqueo`
> Caja  /  Arqueo
Treinta pesos de súper en la cuenta del taller. Afuera, alguien seguía parado contra el vidrio.

`final.arqueo.efectivo`
> Caja  /  Arqueo, si el camionero pagó
Treinta pesos de súper en la cuenta del taller y $ {efectivo} en el cajón. Afuera, alguien seguía parado contra el vidrio.

`final.arqueo.r1`
> responde Nico
Cerrar la caja y terminar el turno

`final.arqueo.r2`
> responde Nico
Todavía no

`final.arqueo.solo`
No me moví de la caja. Afuera empezaba a clarear.

`final.diario.fecha_texto`
VIERNES 17 DE NOVIEMBRE DE 2006

`final.diario.titular`
Buscan a una mujer que viajaba por la ruta 3

`final.volver_titulo`
Volver al título

`final.salir`
Salir

`final.prompt.planilla`
Leer la planilla de relevo

`final.amanecer.0341`
El Renault salió sin prender las luces. El móvil llegó once minutos después y se quedó hasta que aclaró.

`final.amanecer.0341_sergio`
Sergio cruzó el playón con una linterna y el handy. El Renault ya doblaba hacia la ruta.

`final.amanecer.0341_mariana`
Llamó ella. Yo no me había movido de al lado de la caja. El Renault se fue antes de que llegara el móvil.

`final.amanecer.0352_no_abrio`
La encontraron sentada contra la chapa del baño, del lado de afuera. No me miró cuando pasó por la ventanilla.

`final.amanecer.oficial.ronda`
> 04:10, primera mitad: si Nico le habló en la ronda
Al oficial le conté que él había querido saber si yo estaba solo a esa hora.

`final.amanecer.oficial.sin_ronda`
> 04:10, primera mitad: si Nico no le habló en la ronda
El oficial me preguntó si él había dicho algo raro. Le dije que casi nada, que miraba para el depósito.

`final.amanecer.oficial.carpeta`
> 04:10, segunda mitad: si Nico le dijo dónde estaba el vale
Le di el duplicado del vale. Estaba en la carpeta azul, donde le había dicho a él que estaba.

`final.amanecer.oficial.encargado`
> 04:10, segunda mitad: si Nico le dijo que los duplicados los da el encargado
Le di el duplicado del vale. A él le había dicho que eso lo daba el encargado, y nunca lo tuvo en la mano.

`final.amanecer.0430_encaro`
Al oficial le conté lo de la F-100 gris. Tito la tenía anotada en el libro de la gomería, con fecha del lunes.

`final.amanecer.0430_revelo`
Nadie le había hablado de ninguna señora esa noche. La nombró él solo, del otro lado del vidrio.

`final.amanecer.0430_conto`
Mariana no volvió a preguntarme por la alarma. Yo tampoco supe qué decirle.

`final.amanecer.0430_sergio`
> Si Nico llamó a Sergio por el vale
Sergio le contó al oficial que antes de la una lo había llamado un tipo a la casa, preguntando por una mujer en un Renault. Yo lo había llamado por el vale.

`final.amanecer.hermana`
> Si a las dos Mariana le contó de la hermana y no del viaje
Mariana llamó a la Vero desde el fijo. No le contó nada de la noche. «Llego para el almuerzo», le dijo, y se tapó la cara con la mano.

`final.amanecer.panaderia_hermana`
Mariana llamó a la panadería desde el fijo. «Má, soy yo. Avisale a la Vero». Se quedó escuchando un rato. «Sí, ya sé que siguen calientes».

`final.amanecer.panaderia`
Mariana llamó a la panadería desde el fijo. «Má, soy yo». Se quedó escuchando un rato. «Sí, ya sé que siguen calientes».

`final.amanecer.0600`
Sergio llegó con el termo lleno. Leyó la planilla dos veces, firmó abajo de la mía y me cebó un mate.

`final.amanecer.0600_relevo`
> Si Nico le dijo al hombre que el encargado estaba por llegar
Sergio llegó con el termo lleno. «¿Así que me estabas esperando?», dijo. Leyó la planilla dos veces, firmó abajo de la mía y me cebó un mate.

`final.amanecer.nombre`
AMANECER

`final.amanecer.frase_abrio`
Mariana se fue a las siete, en un remís, con el ticket del taller en el bolsillo.

`final.amanecer.frase`
A Mariana se la llevó el móvil. Nunca supe a dónde.

`cierre.arqueo`
> 05:40: la venta en efectivo del camionero, $ 6,70
Terminé el arqueo. Treinta pesos de súper en la cuenta del taller y $ {efectivo} en efectivo: el Derbi y la Cola-Coca del camionero. Cerraba justo, al centavo.

`cierre.arqueo.vuelto`
> 05:40: si el camionero se fue sin esperar el vuelto
Terminé el arqueo. Treinta pesos de súper en la cuenta del taller y $ {efectivo} en el cajón. Sobraban $ {sobra}: el vuelto que el camionero no esperó.

`cierre.arqueo.sin_efectivo`
> 05:40: si el camionero se fue sin llevar nada
Terminé el arqueo. Treinta pesos de súper en la cuenta del taller. En efectivo, nada: el cajón cerraba en cero.

`final.seguir.0546_carpeta`
> Si Nico le dijo dónde estaba el vale
Volví a pinchar el duplicado del Renault en la carpeta azul. Él sabía que estaba ahí. Se lo había dicho yo.

`final.seguir.0546_encargado`
> Si Nico le dijo que los duplicados los da el encargado
Guardé el duplicado del Renault abajo de la bandeja de la caja. A él le había dicho que eso lo daba el encargado.

`final.seguir.0552_encaro`
No le conté a nadie lo de la F-100. Al libro de la gomería no lo volví a abrir.

`final.seguir.0552_conto`
Por la ventanilla le había contado lo de las tres y media. Traté de no pensarlo más.

`final.seguir.0552_sergio`
> Si Nico llamó a Sergio por el vale
A las dos lo había llamado a Sergio por el vale. No le conté que esa noche me lo habían venido a pedir.

`final.seguir.0600_ronda`
> Si Nico le habló en la ronda
Sergio llegó con el termo. Me preguntó si había venido alguien. «Uno, que quería saber si yo estaba solo», le dije. Sergio se quedó mirando la ventanilla.

`final.seguir.0600_relevo`
> Si Nico le dijo al hombre que el encargado estaba por llegar
Sergio llegó con el termo. Le dije que lo había estado esperando toda la noche. Se rió. Le dije que había sido una noche tranquila.

`final.seguir.0600`
Sergio llegó con el termo. Me preguntó cómo había ido. Le dije que había sido una noche tranquila.

`final.seguir.nombre`
SEGUÍ TRABAJANDO

`final.seguir.frase`
Todavía cobro de noche. Cuando golpean dos veces, tardo en abrir.

`final.diario.cuerpo`
Su familia pidió colaboración para dar con el paradero de Mariana E., de 34 años. Fue vista por última vez en la madrugada del martes 14 en una estación de servicio del kilómetro 412. Viajaba en un Renault 9 blanco, patente BXR 406.

Su expareja declaró que esa noche ella siguió viaje sola. La causa fue caratulada como averiguación de paradero.

`final.diario.regional`
EL REGIONAL

`final.diario.fecha`
{fecha}   ·   Edición del sur

`final.diario.policiales_ruta_3`
POLICIALES   /   RUTA 3

`final.diario.cualquier_dato_comisaria`
Cualquier dato, a la comisaría más cercana o al 911.

`final.diario.seguir`
[{tecla_usar}]  Seguir

`final.turno_noche`
TURNO NOCHE

`final.gracias`
Gracias por jugar el primer episodio.

`final.pie`
MADRUGADA   /   FIN DE LA DEMO   ·   {version}

`final.antologia`
Turno Noche es el primer episodio de MADRUGADA, historias de terror argentinas. El segundo ya se está escribiendo.

`final.opinion_titulo`
¿Cómo te fue en el turno?

`final.opinion`
Contanos qué sentiste. Son un par de minutos y nos ayudan a terminar el episodio.

`final.carpeta`
Abrir carpeta de datos

`final.carpeta_texto`
Ahí quedan tu guardado y ritmo.csv, con los tiempos de cada tramo, lo que viste y dónde te trabaste. No tiene datos personales ni se envía solo. Si querés, mandalo con tu opinión.


## Nombres en los diálogos

Lo que aparece arriba de cada línea de diálogo.

`quien.sergio`
Sergio

`quien.mariana`
Mariana

`quien.surtidor_2_super`
Surtidor 2   /   Súper

`quien.caja_cuenta_taller`
Caja  /  Cuenta del taller

`quien.ruben`
Rubén

`quien.camionero`
El camionero

`quien.sergio_telefono`
Sergio  /  Por teléfono

`quien.muchacho_telefono`
Un muchacho  /  Por teléfono

`quien.hombre`
El hombre

`quien.mariana_telefono`
Mariana  /  Por teléfono

`quien.voz_desde_costado`
Una voz  /  Desde el costado

`quien.voz_otro_lado_chapa`
Una voz  /  Al otro lado de la chapa

`quien.nico`
Nico

`quien.fijo`
Fijo

`quien.comisaria_telefono`
Comisaría  /  Por teléfono

`quien.planilla_relevo`
Planilla de relevo

`quien.caja_arqueo`
Caja  /  Arqueo

`quien.planilla_tanques`
Planilla de tanques  /  {tanque}


## Nombres en las ayudas

Se usan en "Hablar con {nombre}".

`personas.nombre.mariana`
Mariana

`personas.nombre.hombre`
el hombre

`personas.nombre.ruben`
Rubén

`personas.nombre.sergio`
Sergio

`personas.nombre.camionero`
el camionero

`personas.nombre.nico`
Nico

`personas.prompt.hablar`
Hablar con {nombre}


## Afueras

El campo de enfrente, la ruta caminable y el Paraje El Tala (`afueras.gd`), en el orden en que se
recorren: la ruta, el campo, el paraje y los diez hallazgos. Los carteles se pintan en el atlas con
`python3 herramientas/carteles.py`: después de cambiar uno de esos textos hay que volver a correrla.

### La ruta

> Lo que dice Nico al llegar a las puntas de la ruta.
`afueras.borde_ruta`
La ruta seguía derecho hasta perderse en la niebla. Caminando no llegaba a ningún lado.

> Cuando un auto o el camión lo encuentran parado en el asfalto.
`afueras.bocina`
Me tocaron bocina. Estaba parado en el medio de la ruta.

> Si Nico se tira contra el camión más cerca de lo que alcanza a esquivar.
`afueras.roce`
El aire del acoplado me empujó a la banquina. Lo tuve a un palmo.

> Desde las 03:12, si intenta alejarse del playón.
`afueras.climax`
No podía dejar la estación sola. No esa noche.

> Placa amarilla de Vialidad junto a los caballetes de las dos puntas.
`afueras.cartel.obras`
OBRAS EN LA
BANQUINA

`afueras.cartel.obras_pie`
DESVÍO A 300 m

> Discos de velocidad máxima, uno en cada mano.
`afueras.cartel.velocidad_80`
80

`afueras.cartel.velocidad_60`
60

> Placa de destinos sobre la banquina norte, hacia el oeste.
`afueras.cartel.destinos`
CNEL. ÁVALOS 64
LAS MOSTAZAS 38
TRES LAGUNAS 121

> Los dos cartelones del campo, de cara a la ruta. Están apagados hace años.
`afueras.cartel.cola_coca`
Cola-Coca

`afueras.cartel.cola_coca_bajada`
Destapá la noche

`afueras.cartel.semillas`
SEMILLAS EL CARANCHO

`afueras.cartel.semillas_bajada`
Rinde más, aunque no llueva

> Garita del colectivo: pintadas en la pared del fondo y el horario pegado con cinta.
`afueras.cartel.aguante`
AGUANTE EL TALA

`afueras.cartel.sergio_89`
SERGIO 89

`afueras.cartel.vero_lucas`
Vero y Lucas
2004

`afueras.cartel.chiquito_volve`
CHIQUITO VOLVÉ

`afueras.cartel.veloz`
EL VELOZ DEL SUD

`afueras.cartel.veloz_horario`
Línea 412
Último 23:40

### El campo

`afueras.borde_campo`
El alambrado del fondo. Del otro lado, campo y más campo.

`afueras.borde`
Más allá no había nada. Mejor no alejarme de la estación.

> Chapa del fabricante en la cola del molino.
`afueras.cartel.molino`
R. SOSA

`afueras.cartel.molino_pie`
MOLINOS · TRES LAGUNAS

> Chapa pintada sobre el alambrado, al lado del playón.
`afueras.cartel.se_vende`
SE VENDE CAMPO
50 HAS · DUEÑO DIRECTO
02983-15-5

`afueras.campo.prompt`
Leer el cartel

`afueras.campo`
«Se vende campo. 50 hectáreas. Dueño directo». El teléfono estaba borrado por el sol.

### Paraje El Tala

> Placa verde de la entrada, sobre la ruta.
`afueras.cartel.pueblo`
PARAJE EL TALA

`afueras.cartel.pueblo_pie`
Pob. 312 hab.

`afueras.pueblo.prompt`
Leer el cartel

`afueras.pueblo`
Paraje El Tala, trescientos doce habitantes. A esa hora parecían menos.

`afueras.cartel.loteo`
LOTEO EL TALA
Lotes de 10 x 30
Financiación en 36 cuotas

`afueras.lotes.prompt`
Leer el cartel

`afueras.lotes`
«Loteo El Tala. Lotes de 10 x 30, en 36 cuotas». Nunca vi a nadie construir nada.

`afueras.cartel.basura`
PROHIBIDO ARROJAR
BASURA · MULTA

`afueras.cartel.basura_pie`
Municipalidad

`afueras.basura.prompt`
Leer el cartel

`afueras.basura`
«Prohibido arrojar basura. Multa». Al pie del cartel había bolsas, un televisor y dos cubiertas.

> Pintado a mano a la entrada del camino de tierra.
`afueras.cartel.bienvenidos`
BIENVENIDOS A EL TALA

`afueras.cartel.fiesta`
Fiesta del Tala · Enero

`afueras.cartel.almacen`
ALMACÉN Y DESPENSA LOS PRIMOS

`afueras.cartel.afiche_anio`
2007

`afueras.cartel.afiche`
¡RAMÍREZ
VUELVE!

`afueras.cartel.afiche_lista`
Frente Vecinal del Tala · Lista 503

`afueras.cartel.remis`
REMÍS

`afueras.cartel.remises`
REMISES EL TALA
24 HS · 42-0570

`afueras.cartel.club`
CLUB SOCIAL Y DEPORTIVO KM 412

> Cartón en la puerta de la capilla, escrito con fibrón.
`afueras.cartel.capilla`
Capilla Ntra. Sra.
del Camino

`afueras.cartel.misa`
Misa: domingos 10 hs
(cuando viene el padre)

`afueras.cartel.fin_asfalto`
FIN DEL ASFALTO

`afueras.asfalto.prompt`
Leer el cartel

`afueras.asfalto`
Fin del asfalto. Lo habían prometido hasta la plaza; llegó hasta el cartel.

`afueras.cartel.propiedad_privada`
PROPIEDAD PRIVADA

`afueras.borde_pueblo`
La calle seguía de tierra, a oscuras, hacia el campo. Ahí se terminaba el pueblo.

### Hallazgos

Los diez que cuentan, en el orden en que se suelen encontrar.

`afueras.colillas.prompt`
Mirar el pasto aplastado

`afueras.colillas`
Abajo de la chapa, el pasto aplastado en redondo. Colillas de Derbi, secas, una al lado de la otra. Desde ahí se veía el mostrador entero.

`afueras.walkman.prompt`
Mirar el walkman

`afueras.walkman`
Un walkman con auriculares de vincha, olvidado en el banco de la garita. Le quedaba pila: un enganchado de cuarteto del lado B, rebobinado con birome.

`afueras.diario.prompt`
Leer el diario

`afueras.diario.titulo`
EL REGIONAL    /    Lunes 13 de noviembre de 2006

`afueras.diario`
ANUNCIAN CALOR PARA EL FIN DE SEMANA
Después de las lluvias, el Servicio Meteorológico prevé 34 grados.

RUTA 3: PIDEN BANQUINAS EN EL KM 412
Los vecinos del Paraje El Tala juntan firmas desde marzo.

CLASIFICADOS
Vendo Falcon 81, papeles al día. O permuto.
Se perdió perro negro, grande. Responde a Chiquito. 15-412-0631.
Remises El Tala, 24 hs. Viajes a la terminal.

Alguien había arrancado la página del horóscopo.

`afueras.pintadas.prompt`
Mirar las pintadas

`afueras.pintadas`
«SERGIO 89», con aerosol, abajo de veinte capas de otros nombres. Sergio decía que se había criado por acá.

`afueras.huellas.prompt`
Mirar las huellas

`afueras.huellas`
Huellas de camioneta en el barro, frescas. Una cubierta de atrás marcaba distinto, como un parche. Doblaban hacia el pueblo y volvían.

`afueras.afiche.prompt`
Mirar el afiche

`afueras.afiche`
«2007: ¡RAMÍREZ VUELVE! · Frente Vecinal del Tala · Lista 503». Faltaba un año para votar y ya empapelaban el pueblo. Alguien le había dibujado anteojos.

`afueras.radio.prompt`
Escuchar la radio

`afueras.radio`
Una radio a pilas en el alféizar, clavada en AM 1580. Entre la estática hablaba un camionero, como contestándole a alguien que nadie más oía. Adentro no había luz.

`afueras.remis.prompt`
Leer el cartel del remís

`afueras.remis`
«REMISES EL TALA · 24 HS». El auto tenía el cartel en el techo y el capó todavía tibio. En la casa no había ninguna luz.

`afueras.lechuza.prompt`
Mirar adentro del auto

`afueras.lechuza`
Un auto viejo sin ruedas, sobre ladrillos. En el asiento de atrás una lechuza me miraba sin moverse. No hice ruido.

`afueras.pelota.prompt`
Mirar el tanque

`afueras.pelota`
En el tanque flotaba una pelota de tenis pelada, igual a la de Chiquito. Seguro la había traído él, de alguna escapada.

> Después del décimo, unos segundos más tarde.
`afueras.todos`
Ya había visto todo lo que había para ver. La estación seguía ahí, encendida, esperándome.


## Carteles del mundo

Letreros 3D: marquesinas, surtidores, góndolas, gomería. Los de afuera y de los locales chicos se pintan en
un atlas con `python3 herramientas/carteles.py`: después de cambiar uno de esos textos hay que volver a correrla.

`cartel.deposito`
DEPÓSITO

`cartel.banos`
BAÑOS

`cartel.servicio`
SERVICIO

`cartel.solo_personal`
SOLO PERSONAL

`cartel.ypn`
YPN

`cartel.lleno`
LLENO

`cartel.tienda_cafe_24`
TIENDA  ·  CAFÉ  ·  24 HS

`cartel.ventanilla`
VENTANILLA

`cartel.corrediza`
CORREDIZA

`cartel.correr`
CORRER

`cartel.luz`
LUZ

`cartel.envases`
ENVASES

`cartel.salida`
SALIDA

`cartel.no_tirar_papeles`
NO TIRAR
PAPELES

`cartel.gomeria_cruce`
GOMERÍA   EL CRUCE

`cartel.gomeria_cubiertas`
se arreglan
cubiertas

`cartel.parches_camaras_balanceo`
PARCHES   •   CÁMARAS   •   BALANCEO

`cartel.cerrado`
CERRADO

`cartel.guardia_shop`
GUARDIA EN EL SHOP

`cartel.parches`
PARCHES

`cartel.repuestos_sur`
REPUESTOS  DEL  SUR

`cartel.noviembre_2006`
NOVIEMBRE  2006

`cartel.alemania_2006`
ALEMANIA 2006

`cartel.fixture`
FIXTURE

`cartel.balansur_86`
BALANSUR   86

`cartel.industria_argentina`
INDUSTRIA ARGENTINA

`cartel.pizarra_gomeria`
PARCHE ....... $ 8
CÁMARA ...... $ 25
BALANCEO .... $ 6
NO FIAMOS

`cartel.caja_efectivo`
CAJA   •   EFECTIVO

`cartel.texvision`
TEXVISIÓN

`cartel.cafe_paso`
CAFÉ AL PASO

`cartel.bien_fria`
BIEN FRÍA

`cartel.papas_2_x`
PAPAS
2 x 1

`cartel.galletitas_3_x`
GALLETITAS
3 x 2

`cartel.alfajores_2_x`
ALFAJORES   2 x 1

`cartel.cigarrillos`
CIGARRILLOS

`cartel.fumar_perjudicial_para`
FUMAR ES PERJUDICIAL PARA LA SALUD

`cartel.cam_02`
CAM 02

`cartel.oferta`
OFERTA

`cartel.yacimientos_petroliferos_nacionales`
YACIMIENTOS PETROLÍFEROS NACIONALES

`cartel.ruta_3_km`
RUTA 3   ·   KM 412

`cartel.importe`
IMPORTE  $

`cartel.litros`
LITROS

`cartel.surtidor_precio`
PRECIO POR LITRO   $ {precio}

`cartel.super`
SÚPER

`cartel.gasoil`
GASOIL

`cartel.patente`
BXR 406

`cartel.r_9`
R 9

`cartel.descanso`
DESCANSO

`cartel.precio_litro`
PRECIO POR LITRO  ·  $

`cartel.abierto_24_hs`
ABIERTO 24 HS

> Neón de la vidriera del shop (luces.gd), en dos tramos.
`cartel.neon_abierto`
Abierto

`cartel.neon_24_hs`
24 hs

`cartel.rn_3`
RN 3

`cartel.km_412`
km 412

`cartel.ruta_nacional`
RUTA NACIONAL

`cartel.vialidad`
DIRECCIÓN NACIONAL DE CAMINOS

`cartel.fm_88_92`
FM  88    92    96   100   104   108
AM  530       740      1000     1300    1600

`cartel.volumen`
VOLUMEN

`cartel.dial`
DIAL

`cartel.tanques`
TANQUES

`cartel.municipalidad`
MUNICIPALIDAD

`cartel.no_arrojar_escombros`
NO ARROJAR ESCOMBROS

`cartel.falta`
FALTA


## Ronda (Tab), avisos y acciones de la historia

Lo que muestra Tab antes de las 02:05 y los textos de [E] que pone la historia.

`guia.explorar.teclas`
[{movimiento}]  Caminar      [{tecla_usar}]  Usar      [{tecla_ronda}]  Ronda      [Esc]  Pausa

`guia.ronda.sin_objetivo`
Esperá un momento.

`guia.ronda.cerraste`
Ya cerraste. Prepará un café en el extremo izquierdo del mostrador.

`guia.ronda.importe`
Mariana pidió treinta pesos de súper.

`guia.ronda.patente`
Patente anotada en la mano     BXR 406

`guia.ronda.favor`
Escribí los cuatro números 0330 y confirmá.

`guia.ronda.alarma_activada`
Activada para las 03:30

`guia.ronda.alarma_sin_programar`
Sin programar

`guia.ronda.alarma_sonando`
Sonando

`guia.ronda.alarma_silenciada`
Silenciada

`guia.ronda.titulo`
YPN   /   {hora}

`guia.ronda.cuerpo`
{objetivo}

Despertador    {despertador}

[{tecla_celular}]  Celular      [{tecla_usar}]  Usar o hablar      [Esc]  Pausa

`guia.accion.importe.surtidor2`
Elegir importe

`guia.accion.pico.surtidor2`
Devolver el pico

`guia.accion.patente.auto`
Anotar la patente

`guia.accion.caja.caja`
Registrar la venta

`guia.accion.ticket.ticket`
Entregar el ticket

`guia.accion.agua.cafe`
Llenar el termo

`guia.accion.termo.ventana`
Pasar el termo

`guia.accion.visita.ventana`
Atender por ventanilla

`guia.accion.llamada.fijo`
Atender el teléfono

`guia.accion.duda.ventana`
Responderle

`guia.accion.golpes.servicio`
Escuchar detrás de la chapa

`guia.accion.perdida.servicio`
Escuchar detrás de la puerta

`guia.accion.ruben.servicio`
Abrirle a Rubén

`guia.accion.relevo.sergio`
Hablar con Sergio

`guia.accion.ayuda.fijo`
Llamar desde el fijo

`guia.accion.planilla.planilla_relevo`
Anotar la novedad y firmar

`guia.accion.arqueo.caja`
Terminar el arqueo

`guia.accion.pedir_ayuda`
Pedir ayuda por el fijo

`guia.accion.hablarle_ventanilla`
Hablarle por la ventanilla

`guia.sergio_dijo_atendiera`
Sergio me dijo que atendiera por el frente.

`guia.deje_abierta_para`
La dejé abierta para que Mariana pudiera pasar.

`guia.mejor_cerraba_desde`
Mejor la cerraba desde adentro.

`guia.ruben_queria_decirme`
Rubén quería decirme algo.

`guia.tenia_dejarla_pasar`
Tenía que dejarla pasar primero.

`guia.despues_dos_atendia`
Después de las dos atendía por ventanilla.


## Objetivos de cada etapa

Se repiten como aviso si el jugador se traba (antes de las 03:12).

`objetivo.relevo`
Sergio me esperaba del otro lado del mostrador para hacer el relevo.

`turno.respiro`
Basura y piso, listo. Podía cebarme unos mates hasta que cayera alguien.

`objetivo.turno`
Sergio quería la basura y el piso hechos antes de que cayera alguien. La lista estaba al lado de la caja.

`objetivo.turno.basura`
Faltaba sacar la basura. Sergio la quería hecha antes de que cayera alguien.

`objetivo.turno.trapear`
Faltaba trapear. Sergio quería el piso limpio antes de que cayera alguien.

`objetivo.llega`
El Renault blanco acaba de entrar. Esperá a que pare.

`objetivo.saludo`
Salí por el frente. Hablá con la mujer junto al Renault, en el surtidor 2.

`objetivo.importe`
En el surtidor 2, elegí el importe que pidió Mariana.

`objetivo.cargando`
Esperá a que corte el surtidor.

`objetivo.pico`
Devolvé el pico al surtidor 2.

`objetivo.patente`
Mirá la patente del Renault. Necesitás anotarla para la cuenta del taller.

`objetivo.caja`
Volvé al shop. Pasá detrás del mostrador y registrá la venta en la caja.

`objetivo.ticket`
Sacá el ticket de la izquierda del teclado de la caja para dárselo a Mariana.

`objetivo.favor`
Abrí tu celular con {tecla_celular} y programá la alarma para las 03:30.

`objetivo.descanso`
Mariana se va a estacionar a un costado. Dejá libre la entrada.

`objetivo.ruben`
Dos golpes en la chapa. Abrile a Rubén por la puerta de servicio, en el depósito.

`objetivo.envases`
Hablá con Rubén en la entrada del depósito.

`objetivo.tareas`
Faltaba reponer y medir los tanques. Sin eso, Sergio no quería que cerrara.

`objetivo.tareas.reponer`
Faltaba reponer la góndola y la heladera. Sin eso, Sergio no quería que cerrara.

`objetivo.tareas.tanques`
Faltaba medir los tanques. Sin eso, Sergio no quería que cerrara.

`objetivo.tareas.listo`
La lista de Sergio estaba hecha. Quedaba aguantar hasta las dos para cerrar.

`objetivo.espera`
Mariana va a salir del baño. Escuchá.

`objetivo.cierre`
Cerrá servicio y la entrada de vidrio desde adentro. Después prepará un café en el extremo izquierdo del mostrador.

`objetivo.partida`
Algo se mueve en el estacionamiento. Acercate al monitor de la caja.

`objetivo.monitor`
Revisá el monitor junto a la caja.

`objetivo.regresa`
Se oyen ruedas en la piedra. Mirá afuera.

`objetivo.visita`
Un hombre te espera en la ventanilla, a la izquierda de la entrada.

`objetivo.agua`
Llená el termo en la cafetera y volvé a la ventanilla.

`objetivo.termo`
Devolvé el termo por la ventanilla.

`objetivo.llamada`
El fijo está sonando a la derecha de la caja.

`objetivo.perdida`
Alguien te llama detrás de la puerta de chapa. Acercate por el depósito.

`objetivo.duda`
Respondé al hombre por la ventanilla.

`objetivo.alarma`
Escuchá la puerta de servicio.

`objetivo.golpes`
Escuchaste dos golpes en el depósito. Decidí si abrir la puerta de chapa.

`objetivo.entrada`
Dejá espacio para que entre Mariana y cerrá la puerta de servicio.

`objetivo.refugio`
Hablá con Mariana en el depósito.

`objetivo.ayuda`
Mariana miraba el fijo, a la derecha de la caja.

`objetivo.retirada`
Mirá afuera por el vidrio.

`objetivo.planilla`
Anotá la novedad en la planilla de relevo, sobre el mostrador.

`objetivo.arqueo`
Terminá el arqueo en la caja.

`objetivo.fin`
La noche terminó.


## Ayuda de pantalla

Línea de teclas al pie. Un gesto, un verbo y un formato: «[tecla]  Verbo». Las teclas salen de Ajustes ({tecla_usar}, {tecla_dejar}…). Lo que es siempre igual (dejar, tirar, inspeccionar, girar) se deja de nombrar después de tres usos; queda lo de ese momento.

`ayuda.atajo.ronda`
[{tecla_ronda}]  Ronda

`ayuda.atajo.celular`
[{tecla_celular}]  Celular

`ayuda.volver`
[{tecla_usar}]  Volver

`ayuda.mantene_para_seguir`
mantené {tecla_usar} para seguir

`ayuda.dejar`
[{tecla_dejar}]  Dejar

`ayuda.inspeccionar`
[{tecla_inspeccionar}]  Inspeccionar

`ayuda.tirar`
[Clic]  Tirar

`ayuda.fuerza`
Fuerza  {barra}

`ayuda.girar`
[Mouse o {tecla_girar}]  Girar

`ayuda.acercar`
[Rueda]  Acercar

`ayuda.enderezar`
[{tecla_enderezar}]  Enderezar

> Rótulos de sonido (Ajustes → Texto): lo que suena y pesa en la historia, entre corchetes.

`ayuda.sonido.trueno_cerca`
[ Un trueno, cerca ]

`ayuda.sonido.trueno_lejos`
[ Truena lejos ]

`ayuda.sonido.chapa`
[ Golpea una chapa suelta ]

`ayuda.sonido.ladrido`
[ Ladra Chiquito ]

`ayuda.sonido.perro_lejos`
[ Un perro ladra lejos ]

`ayuda.sonido.grunido`
[ Chiquito gruñe ]

`ayuda.sonido.gemido`
[ Chiquito gime ]

`ayuda.sonido.f100`
[ Motor de una camioneta vieja ]

`ayuda.sonido.radio_voz`
[ La radio cambia de voz ]

`ayuda.sonido.radio_corta`
[ La radio se corta ]

`ayuda.sonido.agua`
[ Corre agua en el baño ]

`ayuda.sonido.timbre_uno`
[ El teléfono suena una vez ]

`ayuda.sonido.ripio`
[ Pasos en el ripio ]

`ayuda.sonido.bisagra`
[ Cruje una bisagra ]

`ayuda.sonido.pasos`
[ Pasos afuera ]

`ayuda.sonido.nudillos`
[ Golpean el vidrio ]

`ayuda.sonido.golpes`
[ Golpes en la chapa ]

`ayuda.sonido.golpe`
[ Un golpe seco ]

`ayuda.sonido.puerta`
[ Empujan una puerta ]

`ayuda.sonido.portazo`
[ Un portazo ]

`ayuda.sonido.vidrio`
[ Se rompe un vidrio ]

`ayuda.sonido.motor`
[ Arranca un motor ]

`ayuda.sonido.bocina`
[ Una bocina en la ruta ]

`ayuda.sonido.alarma`
[ Suena el despertador ]

`ayuda.sonido.telefono`
[ Suena el teléfono ]

`ayuda.sonido.sms`
[ Vibra el celular ]

`ayuda.sonido.persiana`
[ Baja una persiana ]

`ayuda.sonido.gato`
[ Un gato ]


## Celular

`celular.ok_desactivar`
OK   Desactivar

`celular.ingresa_hora`
Ingresá la hora

`celular.cancele_despertador`
Cancelé el despertador.

`celular.proba_03_30`
Probá con 03:30

`celular.paso_hora`
Ya pasó la hora

`celular.todavia_temprano`
Todavía es temprano

`celular.alarma_guardada_para`
Alarma guardada para las 03:30.

`celular.ok_guardar`
OK   Guardar

`celular.hora_minutos`
Hora y minutos

`celular.silencie_alarma`
Silencié la alarma.

`celular.marca`
T E L S U R

`celular.pantalla`
▮▮▮   SUR     {hora}  ▰

`celular.despertador`
Despertador

`celular.volver`
Volver

`celular.c_guardar_celular`
[{tecla_celular}]  Guardar el celular

`celular.borrar`
Borrar

`celular.ok`
OK


## Modo "Explorar la estación"

`exploracion.suena_fijo`
[ Suena el teléfono de la caja ]

`exploracion.sergio_dejo_anotado`
Sergio me dejó anotado lo que faltaba para cerrar la caja.

`exploracion.leer_duplicado_caja`
Leer el duplicado de la caja

`exploracion.comparar_patente_renault`
Comparar la patente del Renault en el surtidor 2

`exploracion.cerrar_canilla_bano`
Cerrar la canilla en el baño del costado

`exploracion.atender_fijo_mostrador`
Atender el fijo en el mostrador

`exploracion.fin_ronda_podes`
Fin de la ronda. Podés seguir recorriendo la estación.

`exploracion.bano_llega_deposito`
Al baño se llega por el depósito o por el playón.

`exploracion.ypn_ronda_madrugada`
YPN    /    Ronda de madrugada

`exploracion.llamada_entrante`
Llamada entrante

`exploracion.hola_estacion_soy`
—¿Hola? ¿La estación? Soy la chica del Renault.

—Me habías pedido que te despertara a las tres y media.

—Sí. Escuchame… El que volvió con mi auto no vino conmigo.

[ Fin de la prueba 0.1 · Podés seguir explorando ]

`exploracion.habia_tono_deje`
Había tono. Dejé el tubo en su lugar.


## Pausa

`pausa.subtitulo`
Episodio 01   /   Turno Noche   ·   Demo {version}

`pausa.volver_turno`
Volver al turno

`pausa.ajustes`
Ajustes

`pausa.volver_caja`
Volver a la caja

`pausa.volver_titulo`
Volver al título

`pausa.salir`
Salir

`pausa.seguro`
¿Seguro? Se pierde lo que no se guardó

`pausa.si`
Sí

`pausa.no`
No

`pausa.f1_panel_desarrollo`
F1    Panel de desarrollo

`pausa.controles.caminar`
CAMINAR
[{movimiento}]  Caminar
[{tecla_correr}]  Apurar
[Mouse]  Mirar
[{tecla_usar} o Clic]  Usar o agarrar
[{tecla_inspeccionar}]  Mirar de cerca

`pausa.controles.mano`
CON ALGO EN LA MANO
[Clic]  Tirar (sostenido, más fuerte)
[{tecla_inspeccionar}]  Inspeccionar
[Mouse o {tecla_girar}]  Girar
[Rueda]  Acercar
[{tecla_enderezar}]  Enderezar
[{tecla_tomar}]  Tomar o usar
[{tecla_dejar}]  Dejar

`pausa.controles.herramientas`
TRAPEADOR, ESCOBA Y REJILLA
Mantené el clic para usarlos: no se tiran.
[{tecla_usar} sostenida]  Reponer de a uno

`pausa.controles.atajos`
ATAJOS
[{tecla_celular}]  Celular
[{tecla_ronda}]  Ronda
[F11]  Pantalla completa
[Esc]  Pausa


## Ajustes

`ajustes.brillo`
Brillo

`ajustes.teclas_titulo`
Teclas

`ajustes.caminar`
CAMINAR

`ajustes.acciones`
ACCIONES

`ajustes.editar_teclas`
Cambiar teclas

`ajustes.teclas_resumen`
Caminar: {movimiento}
Usar {tecla_usar}  ·  Tomar {tecla_tomar}  ·  Dejar {tecla_dejar}  ·  Inspeccionar {tecla_inspeccionar}
Apurar {tecla_correr}  ·  Celular {tecla_celular}  ·  Ronda {tecla_ronda}

`ajustes.accion.usar`
Usar o agarrar

`ajustes.accion.tomar`
Tomar o usar lo que tenés

`ajustes.accion.dejar`
Dejar

`ajustes.accion.inspeccionar`
Inspeccionar o mirar de cerca

`ajustes.accion.girar`
Girar el objeto (un lado)

`ajustes.accion.girar_otro`
Girar el objeto (el otro)

`ajustes.accion.enderezar`
Enderezar

`ajustes.accion.correr`
Apurar el paso

`ajustes.accion.celular`
Celular

`ajustes.accion.ronda`
Ronda

`ajustes.acciones_pedir`
Pulsá la tecla o el botón del mouse que querés usar. Esc cancela el cambio.

`ajustes.acciones_no`
Esa no se puede asignar. Probá con una letra, Tab, Shift, Ctrl, Alt o un botón del mouse que no sea el izquierdo.

`ajustes.acciones_camina`
Esa tecla es para caminar. Elegí otra o cambiá primero las de caminar.

`ajustes.teclas_de_accion`
Esa tecla ya es de «{accion}». Cambiala ahí primero o elegí otra.

`ajustes.tecla.shift`
Shift

`ajustes.tecla.ctrl`
Ctrl

`ajustes.tecla.mayusculas`
Bloq Mayús

`ajustes.boton.der`
Clic der.

`ajustes.boton.medio`
Clic medio

`ajustes.boton.4`
Botón 4

`ajustes.boton.5`
Botón 5

`ajustes.avanzar`
Avanzar

`ajustes.izquierda`
Ir a la izquierda

`ajustes.retroceder`
Retroceder

`ajustes.derecha`
Ir a la derecha

`ajustes.teclas_ayuda`
Elegí una dirección o una acción para cambiarle la tecla. Las acciones aceptan también botones del mouse.

`ajustes.teclas_pedir`
Pulsá la tecla que querés usar. Esc cancela el cambio.

`ajustes.teclas_reservada`
Tecla no disponible. Probá con otra letra o flecha, o cancelá con Esc.

`ajustes.teclas_repetida`
Otra dirección usa esa tecla. Probá con una distinta o cancelá con Esc.

`ajustes.teclas_esquemas`
ESQUEMAS RÁPIDOS

`ajustes.retro`
Efectos retro

`ajustes.lineas`
Líneas de TV

`ajustes.estetica.ps2`
PS2

`ajustes.estetica.suave`
Suave

`ajustes.estetica.nitida`
Nítida

`ajustes.pasos_camara`
Intensidad del balanceo

`ajustes.general`
General

`ajustes.ambiente`
Ambiente

`ajustes.radio`
Radio

`ajustes.efectos`
Efectos

`ajustes.pasos`
Pasos

`ajustes.alertas`
Alertas

`ajustes.cambios_guardados`
Cambios guardados

`ajustes.no_pudo_guardar`
No se pudo guardar

`ajustes.guardando`
Guardando…

`ajustes.si`
Sí

`ajustes.no`
No

`ajustes.chico`
Chico

`ajustes.normal`
Normal

`ajustes.grande`
Grande

`ajustes.muy_grande`
Muy grande

`ajustes.probar`
Probar · {canal}

`ajustes.ajustes`
Ajustes

`ajustes.guardado_automatico`
Guardado automático

`ajustes.sonido`
SONIDO

`ajustes.silenciar_todo`
Silenciar todo

`ajustes.ficha.sonido`
Sonido

`ajustes.ficha.imagen`
Imagen

`ajustes.ficha.controles`
Controles

`ajustes.ficha.texto`
Texto

`ajustes.escucha`
CÓMO ESCUCHÁS

`ajustes.salida`
Salida de audio

`ajustes.salida.parlantes`
Parlantes

`ajustes.salida.auriculares`
Auriculares

`ajustes.salida_ayuda`
Con auriculares los lados se separan más y lo lejano se oye más lejos.

`ajustes.pantalla`
PANTALLA

`ajustes.movimiento_camara`
MOVIMIENTO

`ajustes.menos_destellos`
Menos destellos

`ajustes.menos_destellos_ayuda`
Relámpagos más suaves, sin picos fuertes en las alarmas y menos cabeceo al tomar mate.

`ajustes.mouse`
MOUSE

`ajustes.invertir_y`
Invertir el eje vertical

`ajustes.suavizado`
Suavizado

`ajustes.teclado`
TECLADO

`ajustes.lectura`
LECTURA

`ajustes.velocidad`
Velocidad del texto

`ajustes.velocidad.lenta`
Lenta

`ajustes.velocidad.normal`
Normal

`ajustes.velocidad.rapida`
Rápida

`ajustes.velocidad.instante`
Al instante

`ajustes.subtitulos`
Subtítulos

`ajustes.fondo`
Fondo

`ajustes.subtitulos_ayuda`
Lo que piensa Nico y lo que se oye, abajo. Las charlas se leen siempre.

`ajustes.oido`
LO QUE SE OYE

`ajustes.rotulos`
Rótulos de sonido

`ajustes.rotulos_ayuda`
Arriba a la izquierda, entre corchetes: truenos, golpes, el perro, la radio, motores. La flecha dice de qué lado.

`ajustes.sensibilidad`
Sensibilidad

`ajustes.campo_vision`
Campo de visión

`ajustes.balanceo_caminar`
Balanceo al caminar

`ajustes.pantalla_completa`
Pantalla completa

`ajustes.tamano_texto`
Tamaño de texto

`ajustes.calidad`
Calidad

`ajustes.calidad_ayuda`
Baja: sin suavizado ni sombras, vista al 75 % y menos lluvia y pasto. Para computadoras con video integrado.

`ajustes.alta`
Alta

`ajustes.media`
Media

`ajustes.baja`
Baja

`ajustes.ajusta_volumen_probalo`
Ajustá un volumen y probalo con el sonido de la caja.

`ajustes.restablecer`
Restablecer

`ajustes.volver_esc`
Volver  [Esc]


## Interfaz

`ui.dialogo.teclas`
↑ ↓  ·  {tecla_usar}

`ui.dialogo.seguir`
{tecla_usar}
