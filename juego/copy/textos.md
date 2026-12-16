# MADRUGADA — textos del juego

Buscá por frase o por clave. El Desvío usa principalmente las claves ruta2. Al final están la cámara del playón, la libreta de Nico y las charlas de El Tala.

Cómo editar:

- Cada texto empieza con su clave entre comillas invertidas, sola en una línea. El texto sigue abajo, hasta la próxima clave o el próximo título.
- No cambies las claves: el código las busca por nombre. Para saber dónde se usa una, mirá `copy/INDICE.md`.
- Lo que va entre llaves, como `{hora}`, lo completa el juego. Mantené el nombre de la variable.
- Los saltos de línea se respetan. Una línea vacía dentro de un texto es un párrafo.
- Las líneas que empiezan con `>` son notas (quién habla, a qué responde) y no se muestran.
- Para validar: `python3 herramientas/copy.py` desde la raíz del repo.


## Portada

Título y menú de inicio.

`crt.episodio`
02  /  EL DESVÍO

`crt.empezar`
Empezar

`desvio.inicio`
El desvío

`desvio.original`
01  /  Turno Noche

`desvio.continuar`
Continuar El desvío

`crt.explorar`
Explorar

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

`portada.version`
DEMO  {version}

`portada.marca`
MADRUGADA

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
Barlow, Oswald, Caveat, Cousine y DSEG7   /   SIL OFL 1.1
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
Estos episodios incluyen amenazas, desapariciones, acoso y violencia de pareja.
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
MADRUGADA — Historias de ruta

## Créditos y opinión

`creditos.episodio`
EPISODIO 01   /   TURNO NOCHE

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
Esa noche me llevé dos pares de medias al trabajo. Llovía desde la tarde y en el playón, por más que te pararas abajo del techo, te entraba agua por todos lados.

Tenía diecinueve. Hacía tres semanas que había entrado en la YPN del kilómetro 412. Hasta ese martes había hecho el turno de día, con Sergio atrás mío mirando cuánto daba de vuelto.

Esa vez se iba a dormir a la casa de atrás. Me dijo que de madrugada, en una de esas, paraba un micro y se me llenaba el baño de gente. Fuera de eso, con la lista y unos mates se me iban a hacer las seis enseguida.

Me acuerdo de la hora porque la anotó en la planilla. Eran las doce y cuarenta y ocho.

Cuando me llamó a la caja ya tenía puesta la campera.

`intro.continuar`
[{tecla_usar}]  Continuar


## 00:48 · Relevo con Sergio

Sergio espera del otro lado del mostrador y se va.

`relevo.teclas`
{movimiento}   Caminar      Mouse   Mirar

`relevo.nico_veni_cachito`
—Nico, vení un segundo antes de que me vaya.

`relevo.rel_caja`
> Sergio
A ver, la caja ya la tenés. Si cae alguno del taller, va a cuenta. Le hacés el vale con la patente y le das la copia de la izquierda.

`relevo.rel_caja.r1`
> responde Nico
La de la izquierda. Sí.

`relevo.rel_lista`
> Sergio
Te pegué la lista ahí al lado. Sacame la basura, pasale un trapo al piso y reponé lo del shop antes de que caiga gente. Los tanques, después, antes de cerrar.

`relevo.rel_lista.r1`
> responde Nico
Dale, voy tachando.

`relevo.rel_chapa`
> Sergio
La de chapa del depósito da afuera. Si te golpean, fijate quién es antes de abrir. Rubén te hace dos así, cortitos.

`relevo.rel_chapa.r1`
> responde Nico
Ah, ¿el de los envases?

`relevo.rel_ventanilla`
> Sergio
Ese. A las dos cerrame el frente y la de chapa. De ahí en más, todo por la ventanilla. Aunque sea un conocido, ¿estamos?

`relevo.rel_ventanilla.r1`
> responde Nico
Sí, no dejo pasar a nadie.

`relevo.rel_mate`
> Sergio
La pava está en el anafe, atrás tuyo. Si no trajiste yerba, agarrá de la mía. A las seis firmame la planilla ahí abajo de mi firma.

`relevo.rel_mate.r1`
> responde Nico
Dale, andá a dormir.

`relevo.rel_mate.r2`
> responde Nico
Che, ¿y si pasa algo?

`relevo.rel_fijo`
> Sergio
Me llamás a casa. Ahí al lado del fijo te dejé mi número y el de la comisaría. ¿Qué va a pasar un martes, Nico?

`relevo.rel_fijo.r1`
> responde Nico
Qué sé yo. Por las dudas.

`relevo.sergio_iba`
Sergio ya se iba.

`relevo.cualquier_cosa_fijo`
—Cualquier cosa llamame del fijo, ¿eh? Nos vemos.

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
Me quedé solo. Ahí al lado de la caja estaba la lista.      [{tecla_ronda}]  Ronda

## La lista de Sergio

El papel pegado al lado de la caja y lo que muestra Tab durante las tareas. Cuatro renglones: los tres primeros antes de que llegue Mariana y los tanques antes del cierre.

`lista.orden`
Nico, antes de que caiga gente

`lista.basura`
Sacar la basura y cambiar las bolsas

`lista.trapear`
Trapear el shop

`lista.reponer`
Reponer las dos góndolas y la heladera

`lista.tanques`
Medir los tanques y anotar en la planilla

`lista.papel.nico`
Nico:

`lista.papel.despues`
Después:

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
Contenedor atrás del depósito. Pileta atrás del mostrador.

`lista.nota_cierre`
A las dos, atendé por ventanilla.  —S.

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

`tareas.ayuda.caja_en_deposito`
Buscá la caja de reposición en el depósito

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
Del otro lado golpearon dos veces. «¡Por la ventanita, querido!»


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
caja de reposición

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
Sergio la hizo con los cajones de la verdulería. Cuando llueve, el perro saca la manta y se acuesta afuera.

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
Por el ruido de las piedras me di cuenta de que había entrado un auto.

`mariana.mujer_bajo_renault`
Del Renault se bajó una mujer. Me tocaba salir a atenderla.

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
Buenas noches. ¿Me carga treinta de súper, por favor? ¿Le siguen anotando al del taller?

`mariana.pedido.r1`
> responde Nico
Sí. ¿Le hago el vale?

`mariana.taller`
> Mariana
Sí, a nombre de Taller El Vasco. ¿Me anota la patente en la copia también? Si no, me la devuelven.

`mariana.taller.r1`
> responde Nico
Cómo no. Treinta de súper.

`mariana.taller.despues`
Tenía que cargarle treinta de súper en el dos.

`mariana.necesitaba_patente_para`
Sin la patente no podía hacerle el vale.

`mariana.todavia_estaba_cargando`
Todavía estaba cargando.

`mariana.primero_tenia_hablar`
Primero tenía que hablar con la clienta.

`mariana.para_pidio_treinta`
Pará, me dijo treinta de súper. A ver de nuevo.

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
BXR 406. Me la anoté en la palma para no olvidármela de acá a la caja.

`mariana.bxr_406_renault`
BXR 406. Un Renault 9 blanco.

`mariana.tenia_pasar_detras`
Tenía que pasar detrás del mostrador.

`mariana.esa_no_era`
No, esa no. Me la había anotado en la mano. [{tecla_ronda}]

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
Disculpe, ahí donde dice descanso, ¿puedo dejar el auto y dormir un rato? Recién cabeceé en la ruta.

`mariana.favor.r1`
> responde Nico
Sí, arrime abajo del cartel. Ahí tiene luz.

`mariana.promesa`
> Mariana
Gracias. Che, ¿te puedo pedir un favor? Si a las tres y media sigo ahí, ¿me golpeás el vidrio?

`mariana.promesa.r1`
> responde Nico
Dale, pongo la alarma en el celular.

`mariana.promesa.r2`
> responde Nico
¿Te queda mucho viaje?

`mariana.viaje`
> Mariana
Hasta lo de mi vieja. Tiene una panadería, abre a las cinco. Si llego justo cuando saca los libritos me da la bolsita toda empañada.

`mariana.viaje.r1`
> responde Nico
¿Te está esperando?

`mariana.viaje.r2`
> responde Nico
¿Y no te conviene esperar a que aclare?

`mariana.madre`
> Mariana
No, no le dije nada. Si sabe que ando en la ruta, baja la radio y se queda en la cocina escuchando los autos que pasan.

`mariana.desvio`
> Mariana
Prefiero llegar antes de que abran el taller. Si me ven pasar, en cinco minutos se entera mi ex.

`mariana.descanso`
Ya estacionó. Tengo un rato antes de que venga Rubén.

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
Había tono. Sergio me había dejado los números pegados al lado del fijo.

`mariana.consulta.r1`
> responde Nico
Llamar a la casa de Sergio por el vale

`mariana.consulta.r2`
> responde Nico
Colgar

`mariana.ser_vale`
> Sergio  /  Por teléfono
¿Nico? Sí, guardalo con los del Vasco, en la carpeta azul. ¿Por? ¿La chica no te firmó?

`mariana.ser_vale.r1`
> responde Nico
Pará, ¿cómo sabés que era una chica?

`mariana.ser_vale.r2`
> responde Nico
¿Guardo las dos copias?

`mariana.ser_viaje`
> Sergio  /  Por teléfono
Me llamó un tipo a casa. Dice que la mujer se le quedó en la ruta con el Renault del Vasco. Le dije que hasta que me fui yo no había parado nadie.

`mariana.ser_vuelto`
> Sergio  /  Por teléfono
No, una se la das a ella. A ella en la mano, ¿eh? Ya me pasó que me vienen a pedir la copia para ver a qué hora cargó fulano.

`mariana.ser_vale_fin.r1`
> responde Nico
Ah, bueno. Gracias, Sergio.

`mariana.renault`
Estaba hecha un ovillo en el asiento de atrás. Si no era por la campera ni la veía.

`mariana.renault_madre`
Dormía hecha un ovillo atrás. Pensé en los libritos de las cinco.

`mariana.promesa.despues`
[{tecla_celular}]  Abrir el celular y programar las 03:30.

`mariana.despedida`
> Mariana
Gracias. Soy Mariana, a todo esto. ¿Vos cómo te llamás?

`mariana.despedida.r1`
> responde Nico
Nico. A las tres y media te golpeo.

`mariana.vida.golpea`
> Hora muerta: Mariana baja del Renault y golpea la ventanilla
[ Un golpecito tímido en la ventanilla ]

`mariana.vida.sola`
> Si Nico no la atiende y está cerca del frente
Se ve que se cansó de esperar. Se volvió al Renault con la campera apretada contra el pecho.

`mariana.vida.auto_vacio`
> Si Nico mira el Renault mientras ella anda afuera
El asiento de atrás estaba vacío. Había dejado el auto sin traba.

`mariana.noche`
> Mariana, por la ventanilla
¿Nico? Perdoná que te moleste otra vez. ¿Está abierto el baño de afuera? Me desperté del frío.

`mariana.noche.r1`
> responde Nico
Sí, acá a la vuelta. Tiene traba de adentro.

`mariana.senal`
> Mariana
Gracias. Che, ¿a vos te agarra el celular acá? Quiero avisarle a mi hermana que llego a la mañana y no me sale la llamada.

`mariana.senal.r1`
> responde Nico
Acá adentro, una rayita. ¿Te está esperando?

`mariana.senal.r2`
> responde Nico
Ni idea. Probá más cerca de la ruta.

`mariana.senal.chau`
—Dale. Gracias, Nico.

`mariana.hermana`
> Mariana
Sí, la Vero. Vive enfrente de mi vieja. Es la única que sabe. A las cinco le tengo que mandar un mensajito sí o sí, si no me sale a buscar.

`mariana.hermana.r1`
> responde Nico
¿Y mañana no tenés que ir al taller?

`mariana.hermana.r2`
> responde Nico
Si no te agarra, llamala de acá, del fijo.

`mariana.trabajo`
> Mariana
No, renuncié. Yo le hacía los papeles al Vasco, le atendía el teléfono. Me dejó cargar a cuenta hasta lo de mi vieja. Ya con esto estamos.

`mariana.trabajo.r1`
> responde Nico
Ah, con razón. Bueno, que te vaya bien.

`mariana.fijo_gracias`
> Mariana
¿Sí? Me hacés un favor. Me queda una rayita de batería y lo vengo prendiendo y apagando.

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
Buenas. Soy Rubén, el de los envases. Te los dejé ahí. Cuando escuches dos golpecitos, soy yo. A la del Renault dejale la luz del playón prendida, ¿eh?

`ruben.envases.r1`
> responde Nico
Gracias, Rubén. Buen viaje.


## Hora muerta · El fijo

Sergio llama si la lista no avanza y recuerda lo que falta para que siga la noche; un número equivocado si la lista está y ya pasó el camionero.

`telefono.ser_lista.trabado`
Y, estás solo por primera vez. Andá de a una.

`telefono.ser_lista.bien`
Bien, bien.

`telefono.ser_hola`
> Sergio  /  Por teléfono
¿Nico? Sergio habla. Estaba dando vueltas en la cama y digo, lo llamo a ver cómo anda. ¿Cómo venís con la lista?

`telefono.ser_hola.r1`
> responde Nico
Voy haciendo. Me falta un poco.

`telefono.ser_hola.r2`
> responde Nico
Y… medio trabado.

`telefono.ser_lista.r1`
> responde Nico
Dale. Ahora lo hago.

`telefono.ser_chau`
> Sergio  /  Por teléfono
Acordate, a las dos todo cerrado. Ni a los conocidos. Bueno, te dejo, se te va a lavar el mate.

`telefono.ser_chau.r1`
> responde Nico
Chau, Sergio.

`telefono.eq_chau`
> Un muchacho  /  Por teléfono
Uh, disculpe. Me anotaron mal el número. ¿No sabe de algún remís que ande a esta hora?

`telefono.eq_chau.r1`
> responde Nico
A esta hora no sabría decirle. Suerte.

`telefono.eq_hola`
> Un muchacho  /  Por teléfono
Buenas noches, ¿La Estrella? Necesito un remís para ir a Tres Arroyos. ¿Me puede mandar uno ahora?

`telefono.eq_hola.r1`
> responde Nico
No, acá es la YPN del kilómetro 412.

`telefono.suena`
[ Suena el teléfono de la caja ]

`telefono.dejo_de_sonar`
El teléfono dejó de sonar.

`telefono.recordatorio.donde.basura`
El contenedor está atrás del depósito. Dejá los tres tachos con bolsa nueva.

`telefono.recordatorio.donde.trapear`
En el depósito tenés balde y trapeador. Con el barro que hay, entrás dos veces y te queda todo marcado.

`telefono.recordatorio.donde.reponer`
Traete la caja del depósito. Ahí tenés todo para la góndola y la heladera.

`telefono.recordatorio.donde.tanques`
La varilla quedó al lado de las bocas, en el playón. Anotame en la planilla lo que te dé.

`telefono.recordatorio.nombre.basura`
la basura

`telefono.recordatorio.nombre.piso`
el piso

`telefono.recordatorio.nombre.reposicion`
la reposición

`telefono.recordatorio.nombre.tanques`
los tanques

`telefono.recordatorio.antes_gente`
Que no caiga nadie y te encuentre con el local a medio hacer.

`telefono.recordatorio.antes_gente.basura`
Que no caiga nadie y te encuentre con la basura todavía adentro.

`telefono.recordatorio.antes_gente.trapear`
Que no caiga nadie y te encuentre con el piso así.

`telefono.recordatorio.antes_cerrar`
Primero reponé lo del shop. No me cerrés sin medir los tanques.

`telefono.recordatorio.antes_cerrar.reponer`
Dejá el shop surtido antes de que caiga gente.

`telefono.recordatorio.antes_cerrar.tanques`
No me cerrés sin medir los tanques, ¿eh?

`telefono.recordatorio.listo`
¿Ya hiciste todo? Mirá vos. Entonces cerrá tranquilo.

`telefono.recordatorio.falta`
{antes} {donde}

`telefono.recordatorio.despues`
Y después {tarea}.


## Hora muerta · El camionero

Pide por la ventanilla, paga y comenta la camioneta.

`camionero.hay_alguien_pibe`
—¿Hola? ¿Atienden?

`camionero.vuelto_pibe`
—¿Y el vuelto, pibe?

`camionero.pibe_veni_cachito`
—¡Flaco! Acá, en la ventanilla.

`camionero.deja_pibe_paro`
—Está bien, sigo hasta Tres Arroyos.

`camionero.deja_vuelto_pibe`
—Dejalo, no importa. Me tengo que ir.

`camionero.reaccion.cerca`
> el camionero, si Nico se le viene encima
—Pará, que no te corro.

`camionero.reaccion.mirada`
> el camionero, si Nico se le queda mirando
—¿Me conocés de algún lado?

`camionero.bueno_buen_turno`
—Bueno, que te sea leve.

`camionero.derbi_cola_coca`
—El Derbi y la Cola-Coca grande. Pasámelos por la bandeja.

`camionero.te_deje_diez`
—Ahí en la bandeja te dejé diez.

`camionero.son_tres_con_treinta`
—Me tenés que dar tres con treinta.

`camionero.golpean_ventanilla_izquierda`
[ Se oyen palmas en la ventanilla, a la izquierda de la entrada ]

`camionero.salude_mano`
Lo saludé con la mano.

`camionero.pedido_pensado`
Un Derbi y una Cola-Coca grande. Los puchos atrás de la caja, la gaseosa en la heladera.

`camionero.cli_pedido`
> El camionero
Buenas noches. ¿Me da un atado de Derbi y una Cola-Coca grande, por favor? Por la bandeja está bien.

`camionero.cli_pedido.r1`
> responde Nico
Sí, ya se lo alcanzo.

`camionero.cli_chau.ni_idea`
¿Durmiendo? Recién pasé despacito por al lado, para el lado de la gomería. No había nadie.

`camionero.cli_chau.que_camioneta`
Una clarita, allá por la gomería. Pasé despacito por al lado y no vi a nadie adentro.

`camionero.cli_paga`
> El camionero
Gracias, pibe. Che, esa camioneta que está ahí en la banquina, toda apagada, ¿es de ustedes?

`camionero.cli_paga.r1`
> responde Nico
No sé. Capaz que paró a dormir.

`camionero.cli_paga.r2`
> responde Nico
¿Qué camioneta?

`camionero.cli_chau`
> El camionero
Bueno, que te sea leve. Cerrá bien.

`camionero.cli_chau.r1`
> responde Nico
Buen viaje.

`camionero.sobre_entrada_escucho`
Sentí el portazo de un camión en la entrada.

`camionero.eso_cola_grande`
—Eso. Y la cola grande.

`camionero.esa_derbi`
—Esa. Y el Derbi.

`camionero.joya_toma_cobrate`
—Ahí está. Cobrate de diez.

`camionero.esa_no_grande`
—Esa no. Dame la grande, si tenés.

`camionero.alcanza_pibe`
—Una sola, gracias.

`camionero.atado_nomas_pibe`
—Un atado nomás.

`camionero.esos_no_pibe`
—No, de esos no. Derbi.

`camionero.esa_no_cola`
—Cola-Coca, la grande.

`camionero.eso_no_pibe`
—¿Eso? No, un Derbi y una cola grande.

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
¿Tres y doce? Miré la hora. Eran las {hora}.

`inquietud.radio_otra.nico`
Cuando volvió el sonido estaba en {estacion}. Yo ni había tocado el dial.

`inquietud.fijo`
Llegó a sonar una sola vez el fijo.

`inquietud.perro`
Chiquito tenía la vista clavada en el campo. Me quedé un rato mirando con él.

`inquietud.f100_vuelta`
Una camioneta gris, igual de despacio. Esta vez para el otro lado.

`inquietud.luz_bano`
¿La luz del baño no estaba prendida?

`inquietud.agua`
Se sentía correr el agua del baño.

`inquietud.agua.cerrada`
La canilla estaba cerrada. Goteaba, nada más.

`inquietud.agua.cerrada_bien`
> Si Nico ya había cerrado bien la gotera.
La canilla estaba cerrada. Ni una gota.

`inquietud.cuaderno`
¿Quién me había dejado el cuaderno ahí?

`inquietud.puerta`
¿No estaba cerrada la puerta del baño?

`inquietud.ripio`
Sentí que pisaban las piedras atrás del local. Chiquito ni ladró.

`inquietud.motor_ida`
> Solo si Nico estaba cerca de la ruta o mirando para ese lado y no llegó a verla.
Se sentía un motor regulando.

`inquietud.motor_vuelta`
Otra vez el motor. Ahora se escuchaba del otro lado.

`inquietud.motor_solo`
Al pasar por el frente bajó de vueltas.

`inquietud.apaga`
> Solo si el portazo se oyó desde donde estaba Nico o miraba para ese lado.
[ Se cerró una puerta del lado de la banquina ]

`inquietud.banquina.se_va`
Prendió las luces y se fue, despacio.

`inquietud.reflejo`
Me corrí un poco para ver si era yo en el vidrio.

`inquietud.eco.libro`
> Al cerrar el libro de la gomería, si vio pasar la F-100 las dos veces.
Una F-100 gris. Volví a leer el renglón.

`inquietud.eco.manos`
> Desde las 03:12, mirando las manos en el vidrio, si vio el reflejo. Si no lo vio, las manos quedan sin comentario.
Justo ahí había visto el reflejo. Donde estaban las manos.

`inquietud.eco.puerta`
> Desde las 03:12, mirando la puerta del baño, si antes la encontró entreabierta.
La misma puerta.


## 02:05 · Cierre

`cierre.antes_cafe_sergio`
Antes del café, Sergio me había pedido que cerrara las dos puertas.

`cierre.cafe_0312`
Me fui a tomar el café atrás del mostrador. No me acuerdo de haberlo terminado.

## 03:12 · La madrugada

El Renault vuelve, el hombre en la ventanilla, el fijo, los golpes y la ayuda.

`madrugada.protegida`
¿Me dejás hacer una llamada? Se me apagó el celular.

`madrugada.protegida.r1`
Sí. Está al lado de la caja.

`madrugada.protegida.conto`
¿Por qué le contaste que me ibas a despertar? Ahora entiendo cómo sabía que yo estaba acá.

`madrugada.protegida.conto.r1`
No sabía quién era. Perdoname.

`madrugada.protegida.fijo`
> Si a las dos Nico le ofreció el fijo
¿Te acordás que me ofreciste el fijo? Se me murió el celular.

`madrugada.protegida.pidio`
Gracias, Nico. ¿Ya llamaste a alguien?

`madrugada.protegida.pidio.r1`
Sí. Están viniendo.

`madrugada.ayuda.el_fijo`
—Nico, el teléfono. Llamá.

`madrugada.entrada.cerra`
—Cerrá, por favor.

`madrugada.entrada.cerro_ella`
Antes de que me diera vuelta, Mariana ya había cerrado la de chapa.

`madrugada.suena_despertador`
[ Suena el despertador ]

`madrugada.heladera_apagada`
Recién cuando cortó la heladera escuché los pasos al costado del local.

`madrugada.vidrio.espera`
Se empañaba un redondel en el vidrio cada vez que largaba el aire.

`madrugada.termo_lleno`
Llené el termo. El hombre seguía en la ventanilla.

`madrugada.renault_no_estaba`
El Renault no estaba. Pensé que se había ido sin avisar.

`madrugada.monitor_caja_imagen`
La imagen del playón pegó un salto en el monitor de la caja. Algo cruzó por delante de la cámara.

`camara.insiste_pasos`
Volví a sentir las piedritas, del lado de los surtidores.

`camara.playon_vacio`
Desde adentro veía todo el playón iluminado. No había nadie.

`camara.ripio`
[ Pasos rápidos en el ripio, alejándose del depósito ]

`camara.picaporte`
[ Baja despacio el picaporte de la puerta de chapa ]

`camara.barro`
Barro fresco en el umbral de la chapa. Dos pisadas para adentro y una para afuera.

`camara.hombre_chapa_abierta`
> El hombre
—Te quedó abierta la de chapa, maestro. Recién pasé por ahí. Con el viento que hay te va a entrar toda el agua.

`madrugada.otra_vez_mismo`
Conocía el ruido de ese motor.

`madrugada.alguien_golpea_ventanilla`
[ Alguien golpea la ventanilla a la izquierda de la entrada ]

`madrugada.golpes_ventanilla`
[ Golpes en la ventanilla ]

`madrugada.seguia_otro_lado`
Seguía del otro lado del vidrio, mirándome.

`madrugada.vidrio_devolvia_propio`
Tenía tanta luz atrás que en el vidrio veía mi reflejo y nada más.

`madrugada.agua_maestro`
—¿Y el agua, maestro?

`madrugada.buscar`
¿Mi señora? Se pasó atrás. Va durmiendo tapada con la campera.

`madrugada.buscar.conto`
¿A las tres y media te dijo? Bueno, ahora estoy yo. Está durmiendo atrás, dejala nomás.

`madrugada.buscar.callado`
Gracias, maestro. Bien caliente, que me falta un buen trecho.

`madrugada.agua.revela`
—Bajá un poco el ruido de esa cafetera, ¿querés? Mi señora va durmiendo atrás.

`madrugada.vidrio.agua`
No me sacaba la vista de encima. Esperaba el termo.

`madrugada.agua`
> El hombre
¿Qué hacés, maestro? ¿Me completás el termo? Vengo manejando desde anoche.

`madrugada.agua.r1`
> responde Nico
¿Y la chica que venía manejando el Renault?

`madrugada.agua.r2`
> responde Nico
¿Usted viene con la chica que me pidió que la despertara a las tres y media?

`madrugada.agua.r3`
> responde Nico
Sí, déjeme el termo ahí.

`madrugada.buscar.r1_callado`
> responde Nico
Ya vuelvo.

`madrugada.buscar.r1`
> responde Nico
Espere acá, ya se lo lleno.

`madrugada.buscar.despues`
El agua caliente estaba en la cafetera.

`madrugada.buscar.despues_campera`
> Si Nico se asomó al Renault a la una y media
Fui a la cafetera por el agua. Atrás del Renault se veía la campera con el sol, hecha un bollo igual que a la una y media. Ni se movía.

`madrugada.maestro_termo`
—Maestro. El termo.

`madrugada.termo`
Gracias. Escuchame, ¿tenés otra llave del baño? Hace rato que hay alguien adentro.

`madrugada.termo.callado`
Gracias. Mi señora va durmiendo atrás. Che, ¿tenés otra llave del baño? Hace rato que hay alguien adentro.

`madrugada.observar`
Mirar al hombre

`madrugada.preguntar`
Hablar con el hombre

`madrugada.ronda_pano`
[ Dos golpecitos, más a la derecha ]

`madrugada.vidrio.ronda`
Me hablaba a mí pero miraba para el depósito, por arriba de mi hombro.

`madrugada.ronda`
> El hombre
Che, ¿a esta hora te dejan solo siempre?

`madrugada.ronda.r1`
> responde Nico
¿Por qué? ¿Necesita algo más?

`madrugada.ronda.r2`
> responde Nico
No, anda el encargado por acá.

`madrugada.ronda_auto`
> El hombre
No, por nada. Recién pasé por atrás y me pareció que andaba alguien.

`madrugada.ronda_auto.r1`
> responde Nico
Debe haber sido el perro.

`madrugada.ronda_encargado`
> El hombre
¿Ah, sí? Mirá que de acá se ve bien la puerta. No lo vi entrar.

`madrugada.ronda_encargado.r1`
> responde Nico
Está atrás.

`madrugada.termo.r1`
> responde Nico
Tiene traba de adentro. No hay otra llave.

`madrugada.telefono_dejo_sonar`
Apenas cortó el teléfono escuché que me llamaban por la puerta de servicio.

`madrugada.vidrio.llamada`
No le saqué los ojos de encima mientras sonaba el teléfono.

`madrugada.fijo`
> Mariana  /  Por teléfono
Nico, soy la del Renault. Estoy en el baño de afuera. El tipo que tenés ahí en la ventanilla no vino conmigo.

`madrugada.fijo.bateria`
> Mariana  /  Por teléfono, si a las dos Nico le ofreció el fijo
Nico, Mariana, la del Renault. Escuchame que me queda una rayita. Estoy en el baño de afuera. El que tenés ahí no vino conmigo.

`madrugada.fijo.r1`
> responde Nico
Pará, ¿y cómo se llevó el auto?

`madrugada.habia_llamado_quedaba`
Ya había llamado. Quedaba esperar.

`madrugada.habia_tono`
Había tono.

`madrugada.llave`
> Mariana  /  Por teléfono
Es mi ex. Se quedó con una llave. Lo vi bajarse de una camioneta y me encerré acá. ¿Sigue ahí en la ventanilla?

`madrugada.llave.hermana`
> Mariana  /  Por teléfono, si a las dos le contó de la hermana
Es mi ex. Se quedó con una llave. Lo vi bajarse de una camioneta y me encerré acá. No la pude ubicar a la Vero. ¿Sigue en la ventanilla?

`madrugada.llave.r1`
> responde Nico
Sí. Pasando el baño hay una puerta de chapa.

`madrugada.vidrio.perdida`
Seguía ahí, con las manos en los bolsillos. Miraba para adentro.

`madrugada.pasos`
> Mariana  /  Por teléfono
Menos mal que en el ticket estaba el número. Hacelo mirar para adentro que salgo. Te golpeo dos veces, ¿sí?

`madrugada.pasos.r1`
> responde Nico
Dos veces. Te espero.

`madrugada.pasos.despues`
[ Golpes en el vidrio del frente ]

`madrugada.perdida`
> Una voz  /  Desde el costado
¡Nico, la del Renault! Estaba escondida en el baño. Tenémelo en la ventanilla. Cuando te golpee dos veces de vuelta, abrime.

`madrugada.perdida.r1`
> responde Nico
Voy a la ventanilla. Quedate ahí.

`madrugada.duda.r1`
Mi vieja. Llama para ver si estoy despierto.

`madrugada.duda.r2`
El encargado. Está por llegar.

`madrugada.duda.r3`
¿Esa F-100 gris es tuya?

`madrugada.duda`
> El hombre
¿Quién era? Me pareció que escuché a mi señora.

`madrugada.duda.insiste`
> El hombre, del otro lado del vidrio
—Maestro… ¿Quién era?

`madrugada.duda.se_cansa`
Cuando paró de golpear se quedó ahí nomás, pegado al vidrio.

`madrugada.f100`
> El hombre
No. ¿De dónde sacaste vos lo de la F-100?

`madrugada.f100.r1`
> responde Nico
Nadie. Pregunto.

`madrugada.rejilla`
Tenía la oreja pegada a la pared, justo abajo de la rejilla del baño.

`madrugada.chofer`
Del auto lo vi bajar a él solo. Atrás no se veía bien.

`madrugada.costado`
[ Golpes del lado del baño ]

`madrugada.duplicado`
> El hombre
Ah, maestro, antes que me olvide. Me debés la copia del vale del Renault. ¿Me la pasás por abajo?

`madrugada.duplicado_f100`
> El hombre
Qué preguntón que sos. Haceme una cosa, buscá el vale del Renault. En la copia tuya se lee bien la hora, ¿no?

`madrugada.duplicado_relevo`
> El hombre
Ah, bueno, lo espero. Mientras tanto pasame un duplicado del vale del Renault. En el que le diste a ella no se lee la hora.

`madrugada.duplicado.r1`
> responde Nico
Lo guardé con los del taller. Dejame ver si lo encuentro.

`madrugada.duplicado.r2`
> responde Nico
Eso te lo tiene que dar el encargado.

`madrugada.insiste_encargado`
> El hombre
Pero si Sergio me dijo que te lo pida a vos. Llamalo a la casa. Decile que soy el que llamó antes por la chica.

`madrugada.insiste_carpeta`
> El hombre
En la carpeta azul, fijate. Yo cargaba acá cuando vos todavía ibas a la escuela.

`madrugada.insiste.r1`
> responde Nico
Me tiene que firmar ella. ¿La llamás?

`madrugada.insiste.r2`
> responde Nico
Esperá ahí. Ahora te averiguo.

`madrugada.firma`
> El hombre
¿Para qué la vas a despertar por una firma? Dame la birome que te hago yo la de ella.

`madrugada.espera_afuera`
> El hombre
Andá tranquilo. De acá veo las dos puertas.

`madrugada.soltar_vale.r1`
> responde Nico
Bueno, dame un minuto.

`madrugada.no_ibas_despertar`
—¿No la ibas a despertar a las tres y media?

`madrugada.vas_atender_eso`
—¿Vas a atender eso?

`madrugada.dos_golpes_puerta`
[ Dos golpes en la puerta de chapa ]

`madrugada.vidrio.alarma`
Le corría agua por la cara. Ni se la secaba.

`madrugada.dos_golpes_puerta_2`
[ Dos golpes en la puerta de servicio ]

`madrugada.vidrio.golpes`
Por cómo dio vuelta la cabeza me di cuenta de que los había escuchado él también.

`madrugada.soy_yo_nico`
—Soy yo, Nico. Por favor.

`madrugada.puerta`
> Una voz  /  Al otro lado de la chapa
Nico, soy Mariana. Ahora, abrime ahora que no mira.

`madrugada.puerta.r1`
> responde Nico
Abrirle y dejarla pasar

`madrugada.puerta.r2`
> responde Nico
Pedirle que espere

`madrugada.negativa`
> Nico
Apoyé la mano en el picaporte. A través de la chapa escuchaba cómo le castañeteaban los dientes.

`madrugada.negativa.r1`
> responde Nico
Abrirle

`madrugada.negativa.r2`
> responde Nico
Dejar la puerta cerrada

`madrugada.quede_quieto_escuche`
No abrí. La escuché alejarse. Por la ruta venía una luz.

`madrugada.quieto`
> Nico
No abrí. La escuché alejarse y al rato sentí dos golpes más. Los mismos, pero en el vidrio de adelante.

`madrugada.quieto.r1`
> responde Nico
Volver a la caja

`madrugada.mariana_quedo_lado`
Mariana se quedó al lado de los cajones.

`madrugada.nico`
—Nico…

`madrugada.dos_golpes`
> Mariana
Dos golpes en el vidrio. Y dos más. —No le abras, Nico. Así me tocaba el vidrio de casa cuando volvía del trabajo.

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
Me pasó rozando para llegar al teléfono.

`madrugada.mariana_colgo_vienen`
Mariana colgó. —Ya vienen.

`madrugada.marcar`
> Fijo
Sergio había pegado los dos números al lado del teléfono con un pedazo de cinta.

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
Soy el playero de la YPN, ruta 3, kilómetro 412. Necesito que manden a alguien. Hay un tipo afuera buscando a una chica que me pidió ayuda.

`madrugada.casa`
> Sergio  /  Por teléfono
¿Nico? ¿Qué pasó?

`madrugada.casa.r1`
> responde Nico
Sergio, vení. Hay un tipo acá afuera. Una chica me pidió ayuda.

`madrugada.ayuda_viene.comisaria`
> Comisaría  /  Por teléfono
Ya le mandamos un móvil. Quédese adentro y no le abra a nadie.

`madrugada.ayuda_viene.comisaria.r1`
> responde Nico
Gracias.

`madrugada.ayuda_viene.sergio`
> Sergio  /  Por teléfono
Ya voy. De la comisaría me encargo yo. No me abras el frente, Nico. ¿Me escuchaste?

`madrugada.ayuda_viene.sergio.r1`
> responde Nico
Sí.

`madrugada.colgue_ahora_habia`
Colgué y me quedé a esperar al lado del teléfono.

`madrugada.sobre_ruta_lejos`
Sobre la ruta, lejos, se prendió una luz.

`madrugada.casa_atras_prendio`
En la casa de atrás se prendió una luz.

`madrugada.retirada.encargado`
> Retirada: si Nico le dijo que los duplicados los da el encargado
—Decile al encargado que mañana paso por el vale. Él sabe quién soy.

`madrugada.retirada.carpeta`
> Retirada: si Nico le dijo que el vale estaba con los del taller
Dio un golpecito en el vidrio y señaló la carpeta azul, atrás mío.

`madrugada.retirada.relevo`
> Retirada: si Nico le dijo que el encargado estaba por llegar
Miró el reloj dos veces. Yo le había dicho que el encargado ya llegaba.

`madrugada.retirada.ronda`
> Retirada: si Nico le habló en la ronda
Miró otra vez por encima de mi hombro, como cuando me preguntó si estaba solo.

`madrugada.retirada.picaporte`
> Retirada con Mariana adentro: el hombre rodea el local hasta la chapa
[ Alguien prueba el picaporte de la chapa. Despacio. ]

`madrugada.retirada.golpes`
[ Dos golpes en la chapa. Los mismos dos golpes. ]

`madrugada.retirada.voz`
—Mariana. Ya sé que estás ahí adentro. Vamos, dale, que se hace tarde.

`madrugada.renault_doblo_hacia`
El Renault dobló hacia la ruta sin prender las luces.

`madrugada.vidrio.arqueo`
Todavía estaba ahí. De cerca no le había visto pestañear ni una vez.

`madrugada.escucho_portazo_lado`
Se escuchó un portazo del lado del estacionamiento.

`madrugada.habia_quedado_dormido`
Me había dormido con el anafe prendido. Lo apagué. A la pava le quedaba la mitad del agua, apenas tibia.

`madrugada.corri_para_dejarla`
Me corrí para dejarla pasar.


## Planilla, arqueo y finales

Carteles de cada final, el diario y la pantalla de cierre.

`final.radio_0341`
[ Radio Ruta ]  —…tres y cuarenta y uno de la mañana. Sigue la llovizna en la tres.

`final.planilla_relevo_seguia`
En la planilla del mostrador me quedaba un renglón en blanco para las novedades.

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
Entrega: Sergio, 00:48. Recibe: Nico. En «Novedades» empecé a escribir con letra chica. Igual tuve que dar vuelta la hoja.

`final.firma.r1`
> responde Nico
Anotar lo que pasó y firmar

`final.arqueo`
> Caja  /  Arqueo
Al taller le anoté treinta pesos de súper. Cuando levanté la vista, el tipo seguía contra el vidrio.

`final.arqueo.efectivo`
> Caja  /  Arqueo, si el camionero pagó
Treinta pesos de súper a la cuenta del taller. En el cajón, $ {efectivo}. Levanté la vista y el tipo seguía contra el vidrio.

`final.arqueo.r1`
> responde Nico
Cerrar la caja y terminar el turno

`final.arqueo.r2`
> responde Nico
Todavía no

`final.arqueo.solo`
Para cuando me animé a salir de atrás de la caja ya estaba aclarando.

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
Vi al Renault salir a la ruta sin luces. El patrullero tardó once minutos en llegar. Se quedó hasta que aclaró.

`final.amanecer.0341_sergio`
Vi a Sergio cruzar el playón con la linterna y el handy. Para entonces el Renault ya estaba doblando hacia la ruta.

`final.amanecer.0341_mariana`
Llamó ella. Yo seguía parado al lado de la caja. Para cuando llegó el patrullero, el Renault ya se había ido.

`final.amanecer.0352_no_abrio`
La encontraron sentada afuera, contra la puerta del baño. Cuando pasó por la ventanilla no me miró.

`final.amanecer.oficial.ronda`
> 04:10, primera mitad: si Nico le habló en la ronda
Lo primero que le conté al oficial fue que el tipo me había preguntado si yo estaba solo.

`final.amanecer.oficial.sin_ronda`
> 04:10, primera mitad: si Nico no le habló en la ronda
El oficial quiso saber qué me había dicho el tipo. «Poco, casi nada. Miraba mucho para el depósito».

`final.amanecer.oficial.carpeta`
> 04:10, segunda mitad: si Nico le dijo dónde estaba el vale
Saqué de la carpeta azul el duplicado del vale y se lo di al oficial. El tipo sabía hasta el color de la carpeta.

`final.amanecer.oficial.encargado`
> 04:10, segunda mitad: si Nico le dijo que los duplicados los da el encargado
Al oficial sí le di el duplicado del vale. Al tipo le había dicho que eso lo daba el encargado.

`final.amanecer.0430_encaro`
Le conté lo de la F-100 gris. Tito la tenía anotada en el libro de la gomería desde el lunes.

`final.amanecer.0430_revelo`
Recién ahí caí en que yo ni le había preguntado por ella. Fue él el que me dijo que la señora dormía atrás.

`final.amanecer.0430_conto`
Tuve un rato para explicarle a Mariana por qué le había contado lo de la alarma. No me salió.

`final.amanecer.0430_sergio`
> Si Nico llamó a Sergio por el vale
Sergio contó que antes de la una un tipo lo había llamado a la casa preguntando por una mujer en un Renault. Ahí entendí por qué ya sabía de ella cuando lo llamé por el vale.

`final.amanecer.hermana`
> Si a las dos Mariana le contó de la hermana y no del viaje
Mariana llamó a la Vero desde el fijo. «Llego para el almuerzo», le dijo. Se tapó la cara con una mano. De lo que había pasado no le dijo nada.

`final.amanecer.panaderia_hermana`
Desde el fijo llamó a la panadería. «Ma, soy yo. Avisale a la Vero». Escuchó un rato. «Sí, guardame dos. Ponémelos en la bolsita».

`final.amanecer.panaderia`
Desde el fijo llamó a la panadería. «Ma, soy yo». Se quedó escuchando un rato. «Sí, guardame dos. Ponémelos en la bolsita».

`final.amanecer.0600`
Sergio vino con el termo lleno. Leyó dos veces lo que había escrito, firmó abajo y me pasó el primer mate.

`final.amanecer.0600_relevo`
> Si Nico le dijo al hombre que el encargado estaba por llegar
«¿Así que me estabas esperando?», me dijo Sergio. Leyó dos veces lo que había escrito, firmó abajo y me pasó el primer mate.

`final.amanecer.nombre`
AMANECER

`final.amanecer.frase_abrio`
A las siete le pedimos un remís a Mariana. Antes de subir se guardó el ticket del taller en el bolsillo.

`final.amanecer.frase`
A Mariana se la llevaron en el patrullero. Nunca supe adónde.

`cierre.arqueo`
> 05:40: la venta en efectivo del camionero, $ 6,70
Treinta pesos de súper a la cuenta del taller. En efectivo, $ {efectivo} por el Derbi y la Cola-Coca del camionero. Me daba justo, al centavo.

`cierre.arqueo.vuelto`
> 05:40: si el camionero se fue sin esperar el vuelto
Treinta pesos de súper a la cuenta del taller y $ {efectivo} en el cajón. Me sobraban $ {sobra}. Era el vuelto que no esperó el camionero.

`cierre.arqueo.sin_efectivo`
> 05:40: si el camionero se fue sin llevar nada
Anoté los treinta pesos de súper del taller. Volví a contar por las dudas. En efectivo, la caja cerraba en cero.

`final.seguir.0546_carpeta`
> Si Nico le dijo dónde estaba el vale
Volví a guardar el duplicado en la carpeta azul. Me acordé de que el tipo sabía hasta el color de la carpeta.

`final.seguir.0546_encargado`
> Si Nico le dijo que los duplicados los da el encargado
Metí el duplicado del Renault abajo de la bandeja de la caja. Al tipo le había dicho que eso lo daba el encargado.

`final.seguir.0552_encaro`
Lo de la F-100 me lo guardé. Nunca más abrí el libro de la gomería.

`final.seguir.0552_conto`
Traté de acordarme de las palabras que había usado. De la hora estaba seguro. Le había dicho tres y media.

`final.seguir.0552_sergio`
> Si Nico llamó a Sergio por el vale
Cuando lo llamé a Sergio por el vale, me explicó dónde guardarlo. Nunca le conté que después me lo vinieron a pedir.

`final.seguir.0600_ronda`
> Si Nico le habló en la ronda
«¿Y, vino alguien?», me preguntó Sergio mientras cebaba. «Uno que quería saber si yo estaba solo». Se quedó mirando la ventanilla.

`final.seguir.0600_relevo`
> Si Nico le dijo al hombre que el encargado estaba por llegar
Le dije a Sergio que lo había estado esperando toda la noche. Se rió. Cuando me preguntó cómo me había ido le dije que lo más bien.

`final.seguir.0600`
Sergio llegó con el termo y me preguntó cómo había ido la primera noche. «Bien», le dije. «Tranquilo».

`final.seguir.nombre`
SEGUÍ TRABAJANDO

`final.seguir.frase`
Sigo haciendo noches. Cuando me golpean dos veces dejo pasar un rato antes de abrir.

`final.diario.cuerpo`
La familia de Mariana E., de 34 años, solicita la colaboración de la comunidad para dar con su paradero. Fue vista por última vez en la madrugada del martes 14, en una estación de servicio del kilómetro 412 de la ruta 3. Viajaba en un Renault 9 blanco, dominio BXR 406.

Su ex pareja declaró que la mujer continuó viaje sola. Se iniciaron actuaciones por averiguación de paradero.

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
¿Adónde voy a esta hora? Dejé la caja sola.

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
Hasta acá llegué. Tengo que volver a la estación.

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

`guia.ronda.cerraste`
Ya cerraste. Prepará un café en el extremo izquierdo del mostrador.

`guia.ronda.importe`
Surtidor 2   /   $30 de súper

`guia.ronda.patente`
Patente anotada en la mano     BXR 406

`guia.ronda.favor`
{tecla_celular}   Programar la alarma para las 03:30

`guia.ronda.alarma_activada`
Alarma puesta   /   03:30

`guia.ronda.titulo`
YPN   /   {hora}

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
Listo el shop. Hasta que cayera alguien, tenía un rato.

`objetivo.turno`
Faltaba terminar la lista de Sergio. La dejé al lado de la caja.

`objetivo.turno.basura`
Faltaba sacar la basura. Sergio la quería hecha antes de que cayera alguien.

`objetivo.turno.trapear`
Faltaba trapear. Sergio quería el piso limpio antes de que cayera alguien.

`objetivo.llega`
El Renault blanco acaba de entrar. Esperá a que pare.

`objetivo.saludo`
Salí por el frente. Hablá con la mujer junto al Renault, en el surtidor 2.

`objetivo.importe`
Elegí el importe en el surtidor 2.

`objetivo.cargando`
Esperá a que corte el surtidor.

`objetivo.pico`
Devolvé el pico al surtidor 2.

`objetivo.patente`
Mirá la patente del Renault. Necesitás anotarla para la cuenta del taller.

`objetivo.caja`
Volvé al shop. Pasá detrás del mostrador y registrá la venta en la caja.

`objetivo.ticket`
Sacá el vale de la caja y dáselo a la clienta.

`objetivo.favor`
Abrí tu celular con {tecla_celular} y programá la alarma para las 03:30.

`objetivo.descanso`
Mariana se va a estacionar a un costado. Dejá libre la entrada.

`objetivo.ruben`
Dos golpes en la chapa. Abrile a Rubén por la puerta de servicio, en el depósito.

`objetivo.envases`
Hablá con Rubén en la entrada del depósito.

`objetivo.tareas`
Me faltaba terminar la ronda antes de cerrar.

`objetivo.tareas.reponer`
La caja para reponer estaba en el depósito.

`objetivo.tareas.tanques`
Faltaba medir los tanques. Sin eso, Sergio no quería que cerrara.

`objetivo.tareas.listo`
A las dos, cerrar el shop.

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

`ayuda.dejar`
[{tecla_dejar}]  Dejar

`ayuda.inspeccionar`
[{tecla_inspeccionar}]  Acercar / alejar

`ayuda.tirar`
[Clic sostenido]  Tirar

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

`pausa.titulo`
PAUSA

`ruta2.pausa`
EL DESVÍO · {hora}

`pausa.turno_hora`
TURNO NOCHE · {hora}

`pausa.ayuda`
Controles

`pausa.opciones`
Más opciones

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
[{agacharse}]  Agacharse (mantener)
[Mouse]  Mirar
[{tecla_usar} o Clic]  Usar o agarrar
[{tecla_inspeccionar}]  Mirar de cerca

`pausa.controles.mano`
CON ALGO EN LA MANO
[Clic sostenido]  Tirar
[{tecla_inspeccionar}]  Acercar / alejar
[Mouse o {tecla_girar}]  Girar
[Rueda]  Acercar
[{tecla_enderezar}]  Enderezar
[{tecla_tomar}]  Tomar o usar
[{tecla_dejar}]  Dejar

`pausa.controles.herramientas`
TRAPEADOR, ESCOBA Y REJILLA
Mantené el clic para usarlos: no se tiran.
[Clic o {tecla_usar}]  Reponer un estante

`pausa.controles.atajos`
ATAJOS
[{tecla_celular}]  Celular
[{tecla_ronda}]  Ronda
[I / 0]  Bolsillos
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


## El Tala · kiosco

`pueblo.timbre`
Tocar el timbre

`pueblo.timbre_aviso`
Se oyó hasta el fondo de la casa.

`pueblo.timbre_otra`
Ya me había escuchado. Mejor no insistir.

`pueblo.cartel`
TOQUE TIMBRE


## Vecinos de El Tala

`vecinos.elvira`
Elvira

`vecinos.remisero`
Remisero

`vecinos.pasajero`
Pasajero

`vecinos.elvira_turno`
Buenas noches. ¿Viene de la estación? A Sergio le había dicho que me tocara el timbre. Mire la hora que es y yo con la persiana a medio subir.

`vecinos.elvira_turno.r1`
Sí, señora. Hoy me toca a mí.

`vecinos.elvira_gato`
Al colorado no le des más mortadela, ¿eh? Te hace ese verso a vos y en diez minutos se lo hace al del remís.

`vecinos.elvira_gato.r1`
Mirá vos. Y yo que le creí.

`vecinos.elvira_foto`
¿Sabés qué me llama la atención? La cámara esa no salió del patio. Si hasta le saqué yo el rollo.

`vecinos.elvira_foto.r1`
¿Y la de la estación, entonces?

`vecinos.remisero_motor`
Buenas. Disculpá, ¿me dejás pasar un poquito de luz? Ahí está. Mirá dónde se me vino a cortar el cable.

`vecinos.remisero_motor.r1`
Uh, perdón.

`vecinos.remisero_viaje`
Si volvés a la estación, andá por la banquina. Me crucé una camioneta de frente, sin una luz. De pedo la vi.

`vecinos.remisero_viaje.r1`
Gracias por avisar.

`vecinos.remisero_gato`
El gato es de la señora del almacén. Se viene a dormir acá arriba cuando paro el motor. Por eso le pego dos golpes antes de arrancar.

`vecinos.remisero_gato.r1`
Ah, con razón.

`vecinos.pasajero_micro`
Disculpá, ¿ya pasó el de la una? En la garita dice menos cuarto. La del almacén me dijo que a veces ni para.

`vecinos.pasajero_micro.r1`
Desde que estoy yo no pasó ninguno.

`vecinos.pasajero_susto`
Ah, ¿estás solo? Recién te iba a pedir que le avisaras al otro que ya me voy.

`vecinos.pasajero_susto.r1`
¿A qué otro?

`vecinos.pasajero_vidrio`
Al que estaba ahí, atrás tuyo. Bah, debe ser el reflejo mío. Disculpá.

`vecinos.pasajero_vidrio.r1`
Que te vaya bien.

`vecinos.gato_prompt`
Acariciar al gato

`vecinos.gato_llegada`
Con esa cara de hambre me había convencido hasta a mí.

`vecinos.gato_mimos`
Me dejó todos los pelos en el pantalón.


## Un rato en la silla

`descanso.adentro`
Sentarme atrás del mostrador

`descanso.afuera`
Sentarme a mirar la lluvia

`descanso.levantar`
[Espacio]  Levantarme

`descanso.fumar`
[{tecla_tomar}]  Prender un pucho

`descanso.pitada`
[{tecla_tomar}]  Dar una pitada

`descanso.apagar`
[{tecla_dejar}]  Apagarlo

`descanso.apagado`
Lo apagué en el cenicero.

`descanso.acercate`
Me tenía que arrimar un poco más.

`descanso.manos`
Primero tenía que dejar lo que llevaba.

`descanso.ahora_no`
No me iba a sentar justo ahora.

## El sobre de las fotos

`paseo.subir`
Subirme a la bici de Sergio

`paseo.bajar`
[{tecla_usar}]  Bajar   ·   [Espacio]  Luz   ·   [{tecla_tomar}]  Timbre   ·   [{bolso}]  Bolsillos

`paseo.bici`
La luz andaba. Había que darle un poco al pedal.

`paseo.manos`
Para subir tenía que dejar eso primero.

`paseo.cerca`
Me tenía que arrimar a la bici.

`paseo.ahora_no`
Justo ahora no podía dejar la estación.

`paseo.llama`
Sonaba el fijo. Sergio recién se había ido.

`paseo.atender`
Atender a la mujer que llamó

`paseo.laura`
Laura

`paseo.telefono`
Buenas noches. ¿Está Sergio? Habla Laura, de El Tala. Le dejé un sobre para mi mamá. ¿Se fijaría si quedó al lado del teléfono? Uno amarillo.

`paseo.si`
Recién se fue. Acá está el sobre. ¿Se lo alcanzo?

`paseo.no`
Sergio ya salió y estoy solo. ¿Podrá esperar hasta mañana?

`paseo.direccion`
Si le queda de paso, se lo agradezco. Son las fotos del cumple. Mi mamá es Elvira, la del kiosco. Doble en el cartel de El Tala. Es la primera ventanita con luz, a mano derecha.

`paseo.voy`
Bueno, en un rato me doy una vuelta.

`paseo.sobre`
Guardar el sobre de Elvira

`paseo.rotulo`
ELVIRA

`paseo.agenda`
Guardé el sobre. La bici de Sergio estaba afuera, contra el vidrio.  [{bolso}]  Bolsillos

`paseo.entregar`
Darle las fotos a Elvira

`paseo.entrega`
¿De parte de Laura? Ay, gracias, con esta lluvia… A ver… Mire qué grande está mi nieto. Un momento. ¿Y ésta?

`paseo.ver`
¿Me deja ver?

`paseo.revelado`
Quedátela. Es la de ustedes, ¿no? Mirá, se ve hasta el cartel de la nafta. ¿Quién se habrá parado ahí enfrente a sacarles una foto?

`paseo.volver`
No sé. Gracias, Elvira. Me vuelvo.

`paseo.guardada`
Me guardé la foto en el bolsillo.  [{bolso}]  Ver la foto

`paseo.regreso`
De vuelta miré para la otra banquina. Desde ahí se veía clarito quién estaba en la caja.

`paseo.titulo`
BOLSILLOS

`paseo.disponible`
Sobre amarillo al lado del fijo, para Elvira. Es de la hija.

`paseo.encargo`
Llevarle el sobre a Elvira · Kiosco Los Primos
A la derecha por la banquina. Doblar en el cartel de El Tala.

`paseo.foto`
Mirar la foto de la estación
Tiene el mismo número de revelado que las del cumpleaños.

`paseo.dorso`
EL TALA    /    13 NOV 06    ·    24 DE 24

`paseo.vacio`
Vacío

`paseo.usar`
Agarrá algo chico y elegí dónde guardarlo.

`paseo.grande`
Eso no entra. Probá con una lata, golosinas o un encendedor.

`bolso.bici`
Bajate de la bici para sacar algo.

`bolso.pucho`
Apagá el pucho antes de sacar algo.

`bolso.rojo`
Encendedor rojo

`bolso.azul`
Encendedor azul

`bolso.mano`
En la mano · {objeto}

`bolso.libre`
Manos libres

`bolso.vacio`
Está vacío. Agarrá algo chico para guardarlo.

`bolso.guardar`
GUARDAR ACÁ

`bolso.sacar`
SACAR

`bolso.cambiar`
INTERCAMBIAR

`bolso.atajos`
Elegí con un clic o usá las flechas y Enter.

`bolso.cerrar`
[Esc] Cerrar

`paseo.sitio`
Necesitaba un poco de lugar adelante.

`paseo.atajo`
[{bolso}]  Bolsillos

`tareas.ayuda.reposicion`
Un clic por estante  ·  {hechos}/3

`tareas.ayuda.heladera`
Falta la heladera, junto a la entrada.

`tareas.ayuda.gondolas`
Fijate entre las dos góndolas.

`tareas.ayuda.ultimo`
Falta un estante en el pasillo del medio.

`ronda.descanso`
Tengo un rato libre hasta que llegue Rubén.

`ronda.espera`
El shop está listo. Puedo tomarme un rato.

`ronda.ventanilla`
Atender por la ventanilla.

`ronda.reponer`
Reposición

`ronda.entrega`
Sobre para Elvira · El Tala   /   [{bolso}] Ver camino

`ronda.entrega_espera`
Sobre para Elvira   /   Retomar cuando se desocupe la estación.

`ronda.lista_hecha`
Lista de Sergio completa.

`ronda.salir`
Ya estacionó. Puedo llevarle el sobre a Elvira en la bici.

`ayuda.sonido.aplausos`
Palmas

`ayuda.sonido.chiflado`
Silbido

`quien.clienta`
Clienta

## El desvío · La bifurcación y la tranquera

`huella.vial`
DESVÍO

`huella.privado`
CAMINO PARTICULAR

`huella.paso`
PROHIBIDO EL PASO

`huella.mdp`
MAR DEL PLATA

`huella.instalar`
Acomodar la flecha hacia El Tala

`huella.senal`
Ver la flecha del desvío

`huella.torcida`
Revisar la flecha

`huella.rastro`
Mirar las marcas en el barro

`huella.auto`
Asomarse al Clio

`huella.llavero`
Levantar el llavero

`huella.tranquera`
Probar la tranquera

`huella.cerrada`
Cadena y candado. Hasta acá llegaba el camino.

`huella.familia`
Mirar el auto verde

`huella.matrimonio`
Mirar la patente

`huella.verde`
CTP 219. El de la familia. Los asientos estaban vacíos.

`huella.pareja`
RNV 058. El matrimonio que había parado en la estación. No se veía a nadie.

`huella.mano`
Un delfín de Mar del Plata. El aro estaba abierto.

## El desvío · Croquis de bolsillo
> Rótulos impresos y anotaciones a mano sobre el plano. Conviene mantenerlos cortos.

`mapa.titulo`
EL TALA

`mapa.ruta`
RUTA NACIONAL

`mapa.estacion`
Estación YPN

`mapa.km`
km 412

`mapa.acceso`
Acceso

`mapa.cruce`
Cruce

`mapa.kiosco`
Kiosco de Elvira

`mapa.taller`
Remisero

`mapa.escuela`
A la escuela

`mapa.tranquera`
Tranquera

`mapa.huella`
huella

`mapa.nico`
Estás acá

## El desvío · Cabina de auxilio

`auxilio.rotulo`
CANTERA LA UNIÓN

`auxilio.acceso`
ACCESO 2

`auxilio.cabina`
AUXILIO

`auxilio.cartel`
LÍNEA EXTERNA · 0

`auxilio.probar`
Probar el teléfono

`auxilio.tubo`
Levantar el tubo

`auxilio.grabacion`
[Grabación] Cantera La Unión. Para llamar afuera, marque cero.

## El desvío · Servicio de parabrisas

`lavado.sacar`
Sacar el secador del balde

`lavado.buscar`
Buscar el secador al lado del surtidor

`lavado.agarre`
El balde está en la punta del auto, del lado del surtidor.

`lavado.uso`
Apuntá a los bichos del parabrisas y mantené el clic o apretá {tecla_usar}.

`lavado.vidrio`
Limpiar · {cuantos}/3   [Clic sostenido]

`lavado.siguiente`
Pasar el secador · {cuantos}/3

`lavado.mano`
Me faltaba una mano libre.

`lavado.fin`
Listo. Dejé el secador en el balde.

`lavado.delfin`
Del espejo colgaba un delfín azul. Tenía uno igual mi hermana.

## El desvío · episodio 02

`pausa.volver_cabina`
Volver a la cabina

`ruta2.union`
LA UNIÓN

`ruta2.birome`
Anotá la camioneta en la planilla junto al fijo, detrás de la caja.

`ruta2.escribir`
Anotar VDL 731

`ruta2.tinta`
17:15   ·   VDL 731   ·   Sin carga.

`ruta2.rub_temprano`
La puse yo, Rubén. Después me la cambiaron de lado.

`ruta2.pensar`
Dejar la planilla por ahora.

`ruta2.pasar_avisado`
Ya avisaste al destacamento. Pasale el original por la ventanilla.

`ruta2.pasar`
Pasale el original por la ventanilla. Todavía podés llamar.

`ruta2.pasar_prompt`
Pasar el original

`ruta2.dar_original`
Doblala al medio que pasa. Eso. ¿Y el papel azul que estaba abajo?

`ruta2.mentir`
Es papel carbónico. Si lo quiere, venga mañana y se lo pide a Sergio.

`ruta2.papeles`
Mirá vos. Sergio les hace firmar hasta los tachones. Bueno, a vos no te vi y vos a mí tampoco.

`ruta2.fin_papeles`
Cierro la ventanilla.

`ruta2.volver_dentro`
Volvé al shop. Cerrá el frente desde adentro.

`ruta2.presion`
Se apartó del vidrio. ¿Dónde se metió?

`ruta2.puerta`
Escuché la chapa del depósito. El pasador está del lado de adentro.

`ruta2.puerta_avisado`
Se fue para el depósito. Todavía tengo tiempo de trabar la puerta.

`ruta2.cerrado`
La llave estaba puesta de mi lado. La dejé ahí.

`ruta2.cristal`
Probó el picaporte. Una vez. Después, despacito, otra vez.

`ruta2.testigo_regresa`
Dos bocinazos desde la ruta. Era el del auto azul, que había pegado la vuelta.

`ruta2.ayuda_cerca`
Una bocina en el playón. Por fin llegaba el móvil.

`ruta2.aviso_cabina`
El móvil ya salió para la cantera. ¿El de la camioneta está ahí con usted?

`ruta2.conoce`
¿Por qué le dijo a Mariana que yo le había avisado?

`ruta2.miente`
¿Eso te dijo? Escuchame. Poné que la estación pidió los auxilios en la hoja donde anotaste los autos. Firmala y dámela.

`ruta2.ya_recta`
La flecha seguía como la había dejado la segunda vez. El alambre aguantó.

`ruta2.error`
No pude guardar el turno. Revisá el espacio disponible.

`ruta2.titulo`
EL DESVÍO     /     Martes 14 de noviembre de 2006

`ruta2.llamado`
¡Nico! ¿Venís un segundo?

`ruta2.intro`
Mi vieja todavía tiene el diario. En la foto de tapa estoy de espaldas, con la chomba de la estación.

Abajo dice que yo les indiqué el camino.

Cuando fui a declarar me hicieron repetir las palabras que usé. A cada uno qué le dije.

Del primero me acordaba hasta cuánto había cargado.

`ruta2.siesta`
Mi vieja me dejó la chomba en el respaldo de la silla. Todavía estaba húmeda. Me la puse igual, que ya eran las cuatro.

`ruta2.solo`
Sergio se fue a buscar al nene. Me dejó la llave de la caja en el platito del vuelto.

`ruta2.luz`
A eso de las seis aflojó la lluvia. Salió el primer micro de El Tala.

`ruta2.libre`
Hasta que pare otro, tengo un rato.

`ruta2.s1`
Entrá al shop y hablá con Sergio en la caja.

`ruta2.s2`
Agarrá el sobre amarillo junto al fijo. Hay una bici afuera.

`ruta2.s3`
Llevá las fotos a Elvira. Seguí la banquina a la derecha y doblá en El Tala. [M] Mapa

`ruta2.s4`
Buscá al remisero junto al auto pasando el kiosco. [M] Mapa

`ruta2.s5`
Probá el teléfono amarillo al fondo de la huella de la cantera. [M] Mapa

`ruta2.s6`
Volvé a la estación. Buscá el libro sobre el escritorio de la gomería, a la izquierda del shop.

`ruta2.s7`
Contale a Sergio lo que anotó el gomero.

`ruta2.s8`
Dejá listo el shop. En {tecla_ronda} tenés la lista de Sergio.

`ruta2.s9`
Avisale a Sergio que terminaste. Está en el mostrador.

`ruta2.s10`
Hay un hombre de chaleco en el surtidor 2. Salí a atenderlo.

`ruta2.s11`
En el cruce de El Tala, apuntá la flecha hacia la escuela. [M] Mapa

`ruta2.s12`
Volvé al surtidor 2 y avisale al hombre del chaleco.

`ruta2.s13`
Medí los dos tanques del playón. Anotá los niveles en el depósito. {tecla_ronda} Detalles

`ruta2.s14`
Volvé al mostrador para el cambio de turno.

`ruta2.s15`
Salí al playón. Te esperan junto al surtidor 2.

`ruta2.cerrar_shop`
Cerrá la puerta de vidrio desde adentro antes de atender por la ventanilla.

`ruta2.s16`
El del chaleco está en la ventanilla. Dejá la puerta cerrada.

`ruta2.s17`
Atendé por la ventanilla del shop.

`ruta2.s18`
En el surtidor 2, usá el pico para cargar $30 de súper.

`ruta2.s19`
Cargando súper…

`ruta2.s20`
Volvé a colgar el pico en el surtidor 2.

`ruta2.s21`
Cobrá los $30 en la caja del shop.

`ruta2.s22`
Retirá el ticket de la impresora junto a la caja.

`ruta2.s23`
Llevale el ticket a quien espera en el surtidor 2.

`ruta2.s24`
Buscá el parte de tránsito en la radio del mostrador.

`ruta2.s25`
Contale a Oscar qué dijeron en la radio. Volvé a la ventanilla.

`ruta2.s26`
Buscá la hora de la camioneta en la planilla junto al fijo.

`ruta2.s27`
Abrí el monitor junto a la caja. Buscá la patente de las 17:15.

`ruta2.s28`
VDL 731. Volvé a la ventanilla y contáselo a Rubén.

`ruta2.s29`
Volvé al cruce. Fijate si la flecha sigue como la dejaste. [M] Mapa

`ruta2.s30`
Revisá las marcas en el barro a la entrada de la huella.

`ruta2.s31`
Está sonando el fijo de la estación. Volvé al mostrador.

`ruta2.s32`
Andá a la cantera por la huella. Buscá las balizas del Clio. [M] Mapa

`ruta2.s33`
Usá el teléfono amarillo junto al Clio para pedir ayuda.

`ruta2.s34`
Volvé al shop. Necesitás avisar al próximo que pare.

`ruta2.parada`
Volvé al shop. Si pasás por el kiosco, fijate si llegó Mariana.

`ruta2.patio`
Está acá al costado. Me tiró piedritas a la persiana hasta que le abrí. Yo le gritaba que ya no vendía más. Mirá qué tarada.

`ruta2.espera`
Me saqué las zapatillas para cruzar el zanjón. Las dejé ahí nomás. ¿Podés creer que lo único que pienso es cómo voy a manejar descalza?

`ruta2.ofrecer_llavero`
¿Es tuyo este delfín? Lo encontré al lado del auto.

`ruta2.irme`
Dejá el auto. Quedate con Elvira, yo vuelvo a la estación.

`ruta2.hermana`
Me lo trajo mi hermana de Mar del Plata. Si te llama al negocio, decile que estoy en lo de Elvira. Que no venga sola.

`ruta2.s35`
La planilla estaba junto al fijo. Todavía podía llamar o darle todo por la ventanilla.

`ruta2.s36`
Ya venían. Tenía que decidir qué hacer con la planilla.

`ruta2.s37`
Todavía se oía el motor de la camioneta.

`ruta2.s38`
Firmá el parte de la mañana en la planilla junto al fijo.

`ruta2.varilla`
La varilla está en el piso junto a las dos tapas de color, a la derecha del shop. La planilla cuelga de la pared del depósito, entrando a la izquierda.

`ruta2.delfin`
En el bolsillo · delfín de Mar del Plata

`ruta2.pista`
Gomería · VDL 731. Dos cubiertas usadas, a cuenta de la cantera.

`ruta2.anotaciones`
Nico   /   Pendientes

`ruta2.patente`
17:15   VDL 731   Sin carga

`ruta2.por_ahi`
Seguir la flecha

`ruta2.por_aca`
Avisado

`ruta2.movil`
Se iba la señal apenas marcaba. Tenía el fijo y el puesto amarillo.

`ruta2.sms`
1 mensaje  /  Mamá

`ruta2.madre`
Pasá por lo de Elvira. Preguntale si me guardó la revista.

Y llamame cuando salgas. No vuelvas en la bici si llueve.

Mamá

`ruta2.chapa`
Anotar la patente de la camioneta

`ruta2.hablar`
Hablar

`ruta2.firmar`
Firmar el parte

`ruta2.parte`
Revisar la planilla del turno

`ruta2.gomero`
Leer las últimas reparaciones

`ruta2.cinta`
Revisar la cámara del playón

`ruta2.atender`
Atender el teléfono

`ruta2.marcar`
Usar el fijo

`ruta2.cargar`
Cargar $30 de súper

`ruta2.colgar`
Colgar el pico

`ruta2.cobrar`
Cobrar $30 e imprimir ticket

`ruta2.papel`
Retirar ticket

`ruta2.parte_radio`
Escuchar el parte de tránsito

`ruta2.adios`
Ver cómo se aleja

`ruta2.dar`
Entregar ticket y dar indicaciones

`ruta2.ceder`
Responder al hombre

`ruta2.atender_persona`
Atender

`ruta2.remisero`
El remisero

`ruta2.chaleco`
El del chaleco

`ruta2.flia`
El papá

`ruta2.viajero`
El viajero

`ruta2.voz`
Una mujer

`ruta2.puesto`
Destacamento

`ruta2.chica`
La del Clio

`ruta2.still`
17:15   /   Surtidor 2   ·   VDL 731

`ruta2.cinta_h`
Cámara 02    /    Registro de las 17:15

`ruta2.cinta_vial`
17:15   Surtidor 2. La camioneta entró marcha atrás.

Patente: VDL 731. La anoté en el margen, por las dudas.

`ruta2.monitor`
Desde ahí se veía el playón.

`ruta2.anotar`
VDL 731. Abajo de la pintura nueva todavía se leía «La Unión».

`ruta2.cumple`
¡Al fin las fotos! Mirá cómo salió mi nieto. ¿Le ves la boca toda roja? Cuando trajeron la torta ya se había comido las cerezas.

`ruta2.revista`
Dice mamá si le guardó la Para Ti.

`ruta2.encargo`
¿Y esa chata naranja? ¿Es de acá?

`ruta2.remis`
La de Beto. A mí me sacó del barro en agosto y no me quiso cobrar. Me tuvo que aguantar a mi suegra todo el viaje, encima.

`ruta2.remis1`
¿Se podrá pasar por ahí con la bici?

`ruta2.sos`
Destacamento de El Tala. Le escucho muy bajo. ¿Desde dónde llama?

`ruta2.ubicacion`
Cantera La Unión, acceso dos. Hay un Clio vacío.

`ruta2.nada`
Cortar. Volver a llamar desde la estación.

`ruta2.libro`
Gomería   /   Trabajos a cuenta

`ruta2.goma`
Gomería   /   Lunes 13

La Unión   ·   VDL 731
Dos usadas atrás. Una pierde por la válvula.

Beto dejó la llave del dos en el cajón de las mechas.
Acordate de darle el vuelto.

                   — Cacho

`ruta2.barro`
Dos marcas finitas doblaban hacia la cantera. Una huella ancha les pasaba por encima. De vuelta, nada más que la ancha.

`ruta2.encontre`
El delfincito del espejo. Todavía tenía un pedazo de elástico.

`ruta2.clio`
BXR 406   /   Luces de emergencia

`ruta2.asiento`
El asiento del acompañante estaba corrido del todo para adelante. En el piso, entre el riel y la alfombra, estaba el ticket doblado en cuatro.

Lo abrí. La tinta se había corrido. Apenas se leía el teléfono que le anoté.

`ruta2.uno`
El uno estaba fuera de servicio.

`ruta2.contrastar`
La camioneta no había cargado. Igual anoté la hora.

`ruta2.copia`
«Auxilios solicitados por la estación». Si escribía eso, quedaba en las dos hojas. El carbónico marcaba hasta los tachones.

`ruta2.debajo`
Esconder la copia. Darle el original sin firmar.

`ruta2.ambas`
Quedarme con las dos. Que espere.

`ruta2.lt`
AM 740   /   Boletín de las nueve y media

`ruta2.parte_fm`
Lluvias aisladas al sur de la provincia. Demoras por obras en la ruta 51.

«En la tres, entre Azul y Bahía Blanca, se circula con normalidad…»

La última palabra se perdió con la estática.

`ruta2.bici_prestada`
Llevátela. Está contra el vidrio. A la vuelta, ¿me levantás el tubo de la cantera a ver si da tono? A Cacho le siguen cobrando la línea.

`ruta2.elvira_chata`
¿La de atrás del nene? Nos trajo las mesas del club. Se quedó a comer una porción de torta ahí en la vereda, con el motor andando.

`ruta2.beto_sergio`
Dejalo, después paso. Se hundió una alcantarilla en la curva. Tengo a un pibe solo ahí. ¿Me ponés la flecha que dejé en el cruce para el lado de la escuela?

`ruta2.chau_bici`
Sí, dejámela bajo techo. La última vez me tuve que volver parado de lo mojado que estaba el asiento. Si llueve, cerrá el frente y atendé por la ventanilla.

`ruta2.detalle_sola`
Ahora sí. Pará, ahí vuelve la camioneta. Cuando me bajé el tipo me dijo «Nico me avisó que venías sola». ¿Vos hablaste con él?

`ruta2.cuelga_puesto`
No cortes. Pará, se bajó. Voy a dejar el tubo acá.

`ruta2.exige_hoja`
En la hoja donde anotás los autos poné que el auxilio lo pidió la estación. Firmá abajo. Sergio me dijo que con vos estaba todo bien.

`ruta2.inicio1`
Nico, antes de que te vayas a comer. ¿Le arrimás esto a la mamá de Laura? Se lo prometí para ayer. Ahí, al lado del teléfono.

`ruta2.ser1`
¿A Elvira, la del kiosco?

`ruta2.ser2`
¿Me prestás la bici? A pie no llego a comer.

`ruta2.cubiertas`
Ah, mirá dónde la puso. Con Cacho dimos vuelta la oficina buscando esa llave. ¿Te guardo la milanesa o te vas a comer a tu casa?

`ruta2.venis`
Me voy a casa. A las cuatro estoy de vuelta.

`ruta2.llega`
¡Beto! Mirá quién se acordó de nosotros. Nico, andá vos, que tengo las manos llenas de grasa. Si pregunta por el vuelto, se lo dejé a Cacho.

`ruta2.voy`
Voy.

`ruta2.relevo`
¿Anotaste la chata? Hacé lo mismo con todos, aunque no carguen. Si después me vienen a reclamar algo, por lo menos sé a qué hora fue.

`ruta2.relevo1`
¿Hasta qué hora está cortada la ruta?

`ruta2.relevo2`
¿Me dejás la bici?

`ruta2.cruce`
La flecha estaba boca abajo. De frente tenía el kiosco. A la izquierda, la cantera.

`ruta2.enderezar`
Ajustarla derecho, hacia la escuela.

`ruta2.mirar`
Mirar los tornillos antes de tocarla.

`ruta2.giro`
La había apretado con las dos manos. Ahora apuntaba a la cantera. Encontré la mariposa en el pasto.

`ruta2.recta`
Enderezarla y trabarla con alambre.

`ruta2.dejar`
Dejarla así para que la vea la policía.

`ruta2.derecho`
Derecho al kiosco. La escuela queda pasando las casas.

`ruta2.vial1`
¿Vos sos Nico? Te acomodé la cadena de la bici. Estaba flojita, ojo si te parás en los pedales. ¿Está Sergio por ahí?

`ruta2.v1`
Sí, ahí lo llamo.

`ruta2.v2`
Disculpe, ¿usted trabaja en la cantera?

`ruta2.conf`
¿Agarró bien la rosca? Te debo una. A la vuelta paso a buscar el cartel. ¿Hasta qué hora lo encuentro al gordo?

`ruta2.conf1`
Hasta las ocho. Después quedo yo.

`ruta2.conf2`
Hoy hacemos la noche los dos.

`ruta2.familia`
Buenas. Treinta de súper, por favor. ¿Te puedo pedir que le pases el secador al vidrio? El de atrás viene contando los bichos y ya me tiene loco.

`ruta2.familia1`
Dale. ¿Hasta dónde van?

`ruta2.oscar`
Buenas noches. ¿Usted tiene radio ahí? Mi señora dice que habilitaron la ruta. Yo escuché «habilitada», pero no alcancé a oír cuál.

`ruta2.oscar1`
Un segundito que la pongo.

`ruta2.clio1`
Hola. ¿Me ponés treinta de súper? Perdón, te vi venir y justo me apareció una rayita en el teléfono. Ahí se fue.

`ruta2.clio2`
Si querés llamar, te presto el de acá.

`ruta2.clio3`
¿Ese golpecito es el delfín del espejo?

`ruta2.ruben1`
Nico, ¿quién puso la flecha a la entrada de El Tala? Casi me llevo puesto al tipo que estaba ahí agachado.

`ruta2.rub1`
Yo la puse. ¿Cómo que había alguien?

`ruta2.ultimo`
El de la camioneta me hizo bajar el vidrio en la curva. Me dijo que si no le creía a él le preguntara al chico de la estación. ¿Está cortado o no?

`ruta2.ultimo1`
Está abierta. Si pasa por el destacamento, avise que hay gente en la cantera.

`ruta2.ultimo2`
Yo no vi nada. Fíjese en el cartel.

`ruta2.solo1`
¿Cómo andás, Nico? Al final te dejaron solo a las ocho en punto. Ni un minuto más se quedó Sergio.

`ruta2.solo2`
¿Me lo llamás a Sergio? Me dijiste que hacían la noche los dos. Le traje los guantes que se olvidó cuando se fue.

`ruta2.amenaza1`
¿Dónde está la chica del Clio?

`ruta2.amenaza2`
¿Qué quiere a esta hora?

`ruta2.gente`
Antes de salir, una más. El del chaleco me mandó a preguntar acá. ¿En el cruce hay que doblar o sigo derecho?

`ruta2.flecha`
Sigan la flecha naranja en el cruce.

`ruta2.kiosco`
Todo derecho por el kiosco. No doblen a la cantera.

`ruta2.turno_noche`
¿Escuchaste esos dos bocinazos? Mi hermana me hace así. Quedamos en la escuela de El Tala. ¿Por dónde voy?

`ruta2.dar_clio`
Sí, en el cruce seguí la flecha naranja.

`ruta2.dar_clio2`
Derecho al kiosco. Si te paran en la curva no los sigas.

`ruta2.oscar2`
¿Qué dijeron al final? Tengo a mi señora recién operada. Si me meto en el ripio me va a hacer bajar a mí.

`ruta2.por51`
Las demoras son en la 51. Por la tres puede ir tranquilo.

`ruta2.por3`
Acá me avisaron otra cosa. Siga la flecha de El Tala.

`ruta2.duda`
¿Siete tres uno, me dijiste? Es Beto. En julio me cobró ochenta mangos por sacarme de ese barro. El que me hizo entrar por ahí también fue él.

`ruta2.duda1`
Andá avisando en el pueblo. Yo me voy hasta el cruce.

`ruta2.hoja`
No hace falta que abras. Doblala al medio que pasa.

`ruta2.hoja1`
Pasarle la planilla completa.

`ruta2.hoja2`
Un segundo. La tengo que buscar.

`ruta2.clio_vuelve`
¿Nico? Mariana, la del Clio. Me mandaste por la flecha y terminé en un portón con cadena. Estoy en un teléfono amarillo. ¿Me escuchás?

`ruta2.clio_vuelve2`
Nico, soy Mariana. Iba bien, por el kiosco. Me paró uno de chaleco. Me dijo que mi hermana había chocado y que lo siguiera. Acá no hay ningún accidente.

`ruta2.kilometro`
¿El portón tiene un dos pintado?

`ruta2.compania`
¿Estás sola ahí?

`ruta2.socorro`
Destacamento. Sí, lo escucho. ¿Usted puede hablar?

`ruta2.911`
YPN, kilómetro 412. VDL 731. Está en la ventana.

`ruta2.cortar`
Colgar sin decir nada.

`ruta2.aux`
Destacamento de El Tala. ¿Hola? Lo escucho lejos.

`ruta2.temprano`
Nicolás, de la estación. Manden un móvil al portón dos.

`ruta2.mejor`
Colgar.

`ruta2.kiosco_2`
¿Nico? Elvira. Pasó el último micro. El chofer me dijo que vino por la tres, que de corte nada. ¿Quién te dijo a vos que estaba cortada?

`ruta2.ella`
Un hombre de chaleco. ¿Me avisa si lo ve?

`ruta2.ocupado`
Me daba ocupado.

`ruta2.bici`
Sí, a Elvira. Andá en la bici mía. Y a la vuelta probame el teléfono de la cantera, a ver si da tono. Cacho dice que lo dieron de baja y le sigue viniendo la boleta.

`ruta2.bici1`
Bueno. Te la dejo acá antes de irme.

`ruta2.elvira`
Se la guardé abajo de la caja. Mirá el vestido que le hizo mi hermana a la nena. Le duró limpio lo que tardaron en abrir la Coca.

`ruta2.elvira1`
¿No es la de la cantera?

`ruta2.remisero1`
Preguntale a mi cuñado. Ahí lo tenés, con el capot levantado. Desde las nueve dice que en diez minutos lo tiene andando.

`ruta2.gracias`
Gracias, Elvira.

`ruta2.remis2`
Por la escuela, sí. Si vas al teléfono agarrá el camino de tierra, pero después te toca pegar la vuelta. El portón está con cadena.

`ruta2.remis3`
Bueno, gracias. Suerte con eso.

`ruta2.beto`
Sí, hago los auxilios. Se vino abajo una alcantarilla en la curva. ¿Me das una mano? En el cruce dejé una flecha. Hay que ponerla para el lado de la escuela.

`ruta2.beto1`
¿Y los autos por dónde salen después?

`ruta2.atajo`
Por los silos salen a la tres.

`ruta2.favor`
Gracias. Voy hasta el cruce y le aviso.

`ruta2.tuerca`
Tenía una sola mariposa. Abajo de la pintura naranja se leía «Acceso 2». La ajusté todo lo que pude.

`ruta2.ajustar`
Apuntar hacia la escuela.

`ruta2.chau`
¿El de la curva? Me dijo Beto que iban a estar un rato. Si llueve cerrá el frente y atendé por la ventanilla. A las seis te relevo.

`ruta2.chau1`
Hasta mañana, Sergio.

`ruta2.vacaciones`
Monte Hermoso. Le dije que cuando llegara a cien íbamos a ver el mar. Ya va por doscientos.

`ruta2.cargo`
Le dejo dos o tres, así sigue contando.

`ruta2.mariana1`
Gracias, era para avisarle a mi hermana que ya llego. Si llama acá y pregunta por Mariana, soy yo. Quedé en llamarla desde Azul y me colgué.

`ruta2.mariana2`
Sí. Me lo trajo mi hermana de Mar del Plata. Cada vez que la veo lo cuelgo y a las dos cuadras lo saco. Soy Mariana, por si llama preguntando por mí.

`ruta2.mariana3`
Nico. Te anoto el fijo atrás del ticket, por las dudas.

`ruta2.curva`
Uno de chaleco. Le hice altas y se tapó la cara con el brazo. La chata la tenía de culata, sin luces. ¿No habrá parado acá?

`ruta2.pat`
Pará, tengo anotada la patente. Ahí te digo.

`ruta2.detalle`
Sí, un dos blanco. Pará, está volviendo la camioneta. El tipo me dijo «Nico me avisó que venías sola». ¿Vos hablaste con él?

`ruta2.refugio`
No, Mariana. Cruzá el alambrado. Andá hacia las luces de las casas.

`ruta2.guardia`
No. Quedate cerca del teléfono. Voy a pedir un patrullero.

`ruta2.cuelga`
Me engancho toda con esto. Pará, voy a dejar el tubo acá. Si escuchás que atienden, no digas dónde estoy.

`ruta2.hola`
¿Mariana? ¿Hola?

`ruta2.exige`
¿La del Clio? Ya la vinieron a buscar. En la hoja donde anotás los autos poné que el auxilio lo pidió la estación. Firmá abajo y pasámela.

`ruta2.exige1`
¿Y usted cómo sabe que anoto los autos?

`ruta2.prueba`
Te vas a tragar la tapita de la birome, Nico. Hoy, cuando anotaste a la del Clio, casi te la tragás.

`ruta2.prueba1`
Espere acá.

`ruta2.fin1`
La copia

`ruta2.ultima1`
La segunda hoja seguía marcada aunque la de arriba ya no estuviera.

`ruta2.dos_hojas`
En la comisaría me pidieron el original. El duplicado todavía lo tengo yo.

`ruta2.fin2`
Un auto más

`ruta2.ultima2`
Del primero me acordaba hasta cuánto había cargado. Del último no me acordaba ni la cara.

`ruta2.fin3`
Por donde dice el cartel

`ruta2.ultima3`
Al pibe que entró por mí le dieron mi camisa. Hasta le quedó la mancha de birome en el bolsillo.

`ruta2.ausente`
Del otro lado de la tranquera encontraron la cartera de Mariana. El auto seguía en marcha.

`ruta2.testigo`
El del auto azul se quedó hasta las seis y media. Antes de irse me dio su teléfono, por si había que declarar.

`ruta2.faltan2`
En la cantera había otros dos autos vacíos. En el verde encontraron el ticket con mi letra.

`ruta2.faltan1`
Uno de los autos que mandé por la flecha apareció sin las cuatro ruedas. A los pasajeros los encontraron en los silos.

`ruta2.siguieron`
Llamaron de la caminera. La familia y el matrimonio habían seguido viaje sin problemas.

`ruta2.queda`
Con la patente y las horas de mi planilla encontraron la camioneta en un galpón. Adentro había otros cinco carteles.

`ruta2.archivo`
Al mediodía volví a buscar la hoja. Sergio la había guardado abajo de las monedas de diez.

`ruta2.sin`
Me leyeron la declaración antes de firmar. Habían puesto «doble a la izquierda». Les hice tachar esa parte.

`ruta2.firma`
Donde decía «Responsable del turno» firmé yo. Sergio me había dejado el lugar en blanco.

`ruta2.lavar`
Sacá el secador del balde junto al auto. Pasalo por el vidrio o usá {tecla_usar} en el balde tres veces.

## El desvío · Playón

`visita.correrse`
Me tuve que correr para dejarlo pasar.

## El desvío · Partes y avisos

`ruta2.ruben_sale`
En cuanto se fuera Rubén, me iba al cruce.

`ruta2.ruben_planilla`
Rubén · avisar

`ruta2.ruta_tres`
Seguir por la 3

`ruta2.por_kiosco`
Derecho al kiosco

`ruta2.ver_playon`
Consultar tarea del playón

`ruta2.ya_viene`
Ya les di el número del portón. ¿Cuánto pueden tardar desde El Tala?

`ruta2.trabar`
Trabar la puerta de servicio

`ruta2.asegurada`
Pasador puesto

`ruta2.trabada`
El pasador entró hasta el fondo. Me quedé escuchando.

`ruta2.linea`
Llamar al destacamento

`ruta2.escucha`
Dejé el tubo sobre la caja. Del otro lado se oía la radio del móvil.

`ruta2.rellamada`
¿Nicolás? No cortes. ¿Sigue ahí?

`ruta2.desde_donde`
Destacamento. ¿Hola? Lo escucho muy bajito.

`ruta2.dejar_linea`
YPN, kilómetro 412. Es el de la chata. Me quiere entrar. Le dejo el tubo acá.

`ruta2.anotar_familia`
Anotá la patente en la planilla junto al fijo.

`ruta2.anotar_clio`
En la planilla junto al fijo, anotá el Clio y escribí el teléfono en el ticket.

`ruta2.escribir_venta`
Anotar la venta

`ruta2.tinta_clio`
BXR 406   ·   $30. Al dorso del ticket, el teléfono de acá.

`ruta2.tinta_familia`
CTP 219   ·   $30. Le llevo el ticket al padre.

`ruta2.reverso`
En el asiento estaba el ticket. Abajo de mi número, con otra letra, decía «VDL 731». Mariana le había tomado la patente antes de seguirlo.

`ruta2.ubicacion_pista`
Cantera La Unión, acceso dos. Encontré el Clio. Anote una patente, VDL 731. Es el que la trajo hasta acá.

`ruta2.queda_pista`
En el ticket de Mariana y en mi planilla figuraba la misma patente. Beto había declarado que no salía del galpón desde el mediodía.

`ruta2.abierta`
Línea abierta

`ruta2.escuchar`
Escuchar

`ruta2.con_llave`
Cerrada con llave

## El desvío · A puertas cerradas

`r23.consultar`
Antes de ir al cruce podía preguntarle a Sergio.

`r23.sergio`
Por la escuela salís bien. A mi viejo lo sacó Beto el día de la inundación. Si te dice que pases por ahí, hacele caso.

`r23.sergio_otra`
Sí, Nico, por la escuela. Ojo al cruzar la tres.

`r23.bueno`
Bueno, ya voy.

`r23.comparar`
¿A qué hora había parado la chata?

`r23.hora`
17:15. En el monitor de la caja tendría que verse el surtidor dos.

`r23.falta_parte`
VDL 731. Me faltaba ver si la había anotado.

`r23.comprobar`
Quería ver con mis propios ojos para dónde apuntaba.

`r23.duda_alambre`
¿VDL 731? La de Beto. ¿Viste si el cartel ese decía «Acceso 2»? En julio me hizo doblar ahí. Después vino él mismo a cobrarme el auxilio.

`r23.destacamento`
Destacamento de El Tala. Buenas noches.

`r23.preventivo`
En el cruce del kiosco están desviando autos hacia la cantera. Manden a alguien, por favor.

`r23.sin_marcas`
Una sola huella ancha. Venía de la cantera, frenaba junto al cartel y volvía por el mismo lugar.

`r23.a_salvo`
¿Nico? Soy Mariana. Estoy en el kiosco. Hice lo que me dijiste. El de la chata me tocó dos veces bocina y me hizo señas para que lo siguiera. Seguí de largo.

`r23.llama`
Pedile a Elvira que llame al destacamento. Que vaya un móvil a la cantera.

`r23.avisada`
Ya llamé al destacamento. ¿Qué viste?

`r23.prueba`
¿Pudiste ver adónde fue?

`r23.padre`
Elvira me pasó un papel para anotar la patente. Pará… acaba de entrar un nene con el papá. El tipo está descalzo. Dice que le dejaron el auto en el barro.

`r23.oscar`
Acá hay un señor pidiendo que le consigan un remís. La mujer está recién operada y la hicieron bajar del auto igual. ¿Vos los atendiste?

`r23.sola`
Se metió en el camino de tierra. Elvira dice que por ahí no se va a ningún lado. Después lo escuchamos por la radio del remís.

`r23.donde`
¿Por la radio? ¿Qué dijo?

`r23.casilla`
«De los vales me ocupo yo. Al de la estación dejámelo a mí». Elvira dice que guardan los duplicados en la casilla del sereno, antes del portón.

`r23.escucho`
Quedate con Elvira. Voy a mirar esos vales.

`r23.cabina`
Avisá al destacamento desde el teléfono amarillo, junto al portón.

`r23.denunciar`
Cantera La Unión, acceso dos. Encontré los vales del auxilio y tienen mis horarios. Soy el playero de la YPN.

`r23.volver`
Volvé a la estación. Podés pasar por el kiosco o salir por detrás de la casilla.

`r23.kiosco`
Anoté la hora y la patente en el dorso del ticket. Elvira me hizo hacer otra copia. ¿Siempre es así de mandona?

`r23.quedate`
Desde que la conozco. Guardalo vos, por las dudas.

`r23.elvira`
Le di un té a la chica. A vos te vendría bien uno también.

`r23.reclamo`
¿Por qué le hizo señas a la chica del Clio?

`r23.amenaza`
¿La del kiosco te dijo eso? Anotá en la hoja de las patentes que el auxilio lo pidieron ustedes. Con tu firma me alcanza.

`r23.dentro`
Entró. Desde acá le oigo hasta las llaves.

`r23.dentro_linea`
Entró. Del otro lado del tubo me pidieron que no hiciera ruido.

`r23.ocupada`
Hay alguien del otro lado.

`r23.robo`
Se llevó las dos hojas.

`r23.robo_final`
Sergio encontró la punta del carbónico enganchada en el broche. De la planilla no quedó nada más.

`r23.nueva`
Sergio arrancó una hoja del cuaderno de fiados. Ahí hicimos el parte.

`r23.prueba_final`
En el cajón de Beto encontraron las copias de los vales. En todos, al lado de «Autorizó», estaba mi apellido.

`r23.mapa`
Casilla

`r23.dos_autos`
El papá del nene volvió con la grúa. En el camino encontraron a los del otro auto. Venían a pie, del lado de los silos.

`r23.verde`
Elvira me pidió que le alcanzara un par de alpargatas al papá del nene. Las que tenía se le habían quedado en el barro.

`r23.pareja`
El del remís llevó al matrimonio al hospital. Después pasó a cargar y me devolvió la frazada del kiosco.

## El desvío · Casilla del sereno

`casilla.chapa`
LA UNIÓN

`casilla.sereno`
SERENO   /   02

`casilla.salida`
←  A LA RUTA

`casilla.dial`
CANAL  3

`casilla.libro`
Leer el talonario

`casilla.radio`
Subir el volumen

`casilla.releer`
Recordar la transmisión

`casilla.busca`
Entrá a la casilla del sereno. Queda a la izquierda de la huella, antes de la tranquera. [M] Mapa

`casilla.falta_radio`
La base de radio está sobre la mesa, al lado de la ventana.

`casilla.falta_libro`
Revisá el talonario abierto sobre el escritorio, debajo del tubo.

`casilla.escucha`
Canal 3   /   La Unión

`casilla.vacia`
Le di toda la vuelta a la perilla. Nada. La batería estaba desconectada.

`casilla.diurno`
NO DEJAR VALES EN BLANCO
Los de auxilio van con firma y patente. Sin eso no se paga.

`casilla.orden`
Auxilios   /   Duplicado

`casilla.voz`
—¿Me copiás, Beto? Ya pasé por la estación.

Un soplido largo. Después, la voz del hombre del chaleco.

—¿Y quién te pensás que dejó la luz prendida en la casilla?

`casilla.recibo`
La Unión       Móvil VDL 731       Beto
Concepto     Sacar del barro y arrimar hasta los silos

`casilla.familia`
14/11   20:40      CTP 219      $ 80
El nene había dibujado un sol con anteojos en el margen.

`casilla.pareja`
14/11   21:55      RNV 058      $ 80
Al pie, con otra letra, «Mi señora no puede caminar».

`casilla.anterior`
En el de ayer, la misma firma donde decía chofer y donde decía cliente.

`casilla.aviso`
Los recibos estaban hechos. Faltaba la firma de conformidad.

`casilla.ojos`
Entre los vales encontré el papelito de los turnos de la estación. Mi apellido estaba subrayado.

`casilla.familia_auto`
CTP 219. Atrás quedó un cuaderno abierto. Había contado los bichos con palitos, de a cinco.

`casilla.pareja_auto`
RNV 058. La ventanilla del acompañante había quedado baja. El asiento estaba empapado.

`casilla.atajo`
Detrás de la casilla hay una senda al camino de la ruta. Se ven los reflectores blancos.

## El Tala después de la siesta

`pueblo23.elvira`
Agachate un poco, Nico. Si levanto un poquito más la persiana se me sale de la guía.

`pueblo23.elvira.r1`
Te doy una mano, si querés.

`pueblo23.radio`
Mi viejo tenía una igual. Para que agarre la AM había que apoyarle la mano arriba.

`pueblo23.remis`
Con el capot levantado de vuelta. Ayer me llevó hasta casa en ese auto.

`pueblo23.viaje`
Se ve que lo pudo arrancar. Quedó la mancha de aceite en la tierra.

`pueblo23.rodado.prompt`
Mirar la bici

`pueblo23.rodado`
Una bici rodado doce. Todavía le quedaba una ruedita de cada lado.

`pueblo23.capilla`
Tenía el pasador puesto de adentro.

`pueblo23.capilla_apagada`
Me quedé con la mano en la puerta, esperando que abrieran.

## A puertas cerradas · Adentro del shop

`asedio24.llama`
—¿Nico? Soy yo, Beto.

`asedio24.visto`
—Quedate ahí. Las busco yo.

`asedio24.ruido`
—¿Se te cayó algo?

## El desvío · Línea cruzada

`terror24.descolgar`
Atender el fijo

`terror24.eco`
Era la misma radio que tenía al lado. Salía por el tubo, un poquito después.

`terror24.aire`
¿Hola? ... Se quedó ahí, respirando.

`terror24.timbre`
[Campanita de la bici]


## El desvío · El pasajero y el sereno

`vida24.ventana`
Atender al muchacho del bolso

`vida24.ida`
¿Trabajás ahí? Bárbaro, ahora te pido un favorcito. Andá, que yo voy despacio.

`vida24.ida_r`
Dale, te veo en la ventanilla.

`vida24.cambio`
¿Me cambiás dos pesos por monedas? El de las cinco me hizo bajar la otra vez. Un peso ochenta hasta el cruce y no te agarra un billete.

`vida24.si`
A ver… tomá. Contalas que hay un par de diez.

`vida24.no`
Me mataste. ¿Probaste en lo de Elvira?

`vida24.gracias`
Están bien, están bien. Las voy a dejar acá en el bolsillo de adelante, si no después me vuelvo loco.

`vida24.sin`
Recién vengo de ahí. Me quiso encajar veinte centavos de caramelos. Bueno, gracias igual.

`vida24.chau`
Suerte, che.

`vida24.vuelta`
Ahí viene el micro, ¿no? Ah, no, es un camión.

`vida24.vuelta_r`
Se lo escucha de lejos, quedate tranquilo.

`vida24.mes`
NOVIEMBRE   2006

`vida24.diario`
EL REGIONAL

## Hay alguien afuera · La tarde y el vidrio

`turno24.foto`
¿Ése de la foto es el salón del club?

`turno24.club`
El del club, sí. Si vas para la cantera, preguntale a mi cuñado. Ahí está, con el capot levantado.

`turno24.piso`
¿El del remís? Gracias, doña.

`turno24.auto`
¿Al teléfono vas? Justo venía de allá cuando me empezó a levantar temperatura. Con la bici vas a llegar antes que yo.

`turno24.repuesto`
Tomá, llevate otra mariposa. Ponela del lado de atrás, que con el viento se afloja.

`turno24.tuerca`
Puse la de Beto del otro lado. Abajo de la pintura naranja se leía «Acceso 2».

`turno24.giro`
La de adelante seguía puesta. La otra estaba en el pasto, a dos metros del poste. Y la flecha apuntaba a la cantera.

`turno24.ruta`
Seguí la flecha, la acabo de enderezar. Te deja en la escuela.

`turno24.flecha`
¿Nico? Mariana. Seguí la flecha hasta la escuela. Uno de la chata me hizo señas para que frenara. Me volví al kiosco. ¿Lo conocés?

`turno24.nene`
¿Están bien? Alcanzale el tubo al papá.

`turno24.oscar`
Sí, pararon acá. ¿Me lo pasás?

`turno24.radio`
Pará, Nico. Elvira subió el volumen de la radio del remís. Es el de la chata otra vez.

`turno24.golpe`
—Nico. ¿Me oís?

`turno24.vidrio`
—Dejá, voy yo.

`turno24.salida`
La puerta de la camioneta. Me quedé quieto hasta que arrancó.

`turno24.papel`
Me quedó la copia doblada en el bolsillo.

## Hay alguien afuera · El relevo

`alba.policia`
POLICÍA

`alba.umbral`
Sonó el fijo. Antes de abrir podía revisar la puerta del depósito.

`alba.mirar`
Revisar el marco

`alba.quieta`
La telaraña entre el marco y la chapa seguía entera. Por acá no entró.

`alba.carbon`
En la punta de la chapa quedó prendido un pedacito azul. Me manché los dedos al sacarlo.

`alba.rayada`
El pasador había aguantado. Lo que se movía ahora era el marco entero.

`alba.barro`
Había pisado donde trapeé ayer. Se leía hasta el número de la suela.

`alba.volver`
Me limpié las manos en el pantalón.

`alba.noticias`
Suena el fijo. Atendé en el mostrador.

`alba.delfin`
Nico, soy Mariana. Mi hermana ya me pasó a buscar. Te quería decir que el delfín… lo voy a dejar colgado, al final.

`alba.hermana`
Nico, soy Mariana. Estoy con mi hermana. Me trajo medias secas. No sé cómo se le ocurrió traerme medias.

`alba.contesta`
Me alegro, che. Avisame cuando lleguen.

`alba.hallada`
Habla Gómez, del destacamento. La chica ya está con los muchachos. Se golpeó la frente. ¿Tenés a quién avisarle?

`alba.datos`
La hermana la esperaba en la escuela. Pregunte en el kiosco de Elvira.

`alba.nombre`
Una mujer

`alba.busca`
¿La estación? Me dieron este número en la escuela. Estoy buscando a mi hermana. Salió anoche en un Clio blanco.

`alba.clio`
Sí, la atendí yo. Anote, por favor. Cantera La Unión, entrada dos.

`alba.reencuentro`
Es Sergio. Atendelo por la ventanilla del shop.

`alba.llega`
Ya viene Sergio. Lo espero en la ventanilla.

`alba.hablar`
Hablar con Sergio

`alba.duplicado`
Nico, abrime cuando puedas. ¿Eso es lo de anoche? Dejame ver… Che, acá dice a qué hora pasaron. ¿Y lo que les dijiste?

`alba.falta`
No encuentro la planilla por ningún lado. Bueno, sacá una hoja del fiado y lo hacemos de vuelta. ¿Quién puso ese cartel, Nico?

`alba.admitir`
Lo puse yo, Sergio. Me lo pidió Beto. Lo voy a anotar.

`alba.callar`
Voy a poner las patentes y las horas. El resto te lo cuento después.

`alba.juntos`
Poné también que me preguntaste. Y que yo te dije que sí. Prestame la birome cuando termines.

`alba.firma`
Bueno. Escribí eso mismo, como me lo estás contando a mí. Yo me encargo de abrir.

`alba.omitir`
Es tu turno, Nico. Yo a las ocho me fui. Acordate de eso cuando firmes.

`alba.dale`
Dame un minuto.

`alba.dos`
Abajo de mi firma, Sergio puso la suya.

`alba.solo`
Anoté la hora a la que puse la flecha. Tuve que escribir en el margen.

`alba.vacio`
Dejé en blanco el renglón de las observaciones.

`asedio24.cubrirse`
Mantené {tecla} para agacharte detrás de la góndola.

## El desvío · Buscar entre las góndolas

`sigilo25.quieto`
—Pará ahí, Nico. Dejame verte las manos.

`sigilo25.oculto`
—No te voy a hacer nada. Salí de ahí, dale.

`sigilo25.pasos`
—Te oigo, che.
## El desvío · En la vereda y al abrir

`alba25.vecino`
Don Luis

`alba25.hojas`
Me levanto a las seis, barro y a las siete pasa el micro y me las trae todas de vuelta.

`alba25.escoba`
Del otro lado de la ruta le deben estar dando las gracias.

`alba25.bondi`
¿Viste? Ahí tenés. Recién barrí.

`alba25.paso`
Permiso, don.

`alba25.firmado`
Pará, Nico. Despacio. ¿Qué te hicieron firmar?

`alba25.rectifico`
Un auxilio que no hubo. Me apuraron. Y la flecha se la puse yo.

`alba25.escondo`
Después te cuento. Dejame cerrar la caja primero.

`alba25.aclarar`
No escribas arriba de la firma. Agarrá otra hoja. Yo te acompaño al destacamento.

`alba25.robo`
¿Estás bien vos? La plata que la arreglen con el seguro. Me preguntaron quién puso la flecha.

`alba25.denuncia`
Me llamó Gómez a casa. Dice que lo llamaste vos primero. ¿Qué le dijiste del cartel?

`alba25.consulta`
Ayer, cuando me preguntaste por la escuela… ¿vos ya sabías para qué era la flecha?

`alba25.admito`
No, Sergio. Pero la puse yo. Eso lo voy a dejar por escrito.

`alba25.calla`
¿Y cuando me pregunten a mí qué les digo, Nico?

`alba25.robo_cierre`
Anotalo. Yo voy a buscar el candado de la gomería. No toques nada de atrás.

`alba25.aviso`
Poné la hora de la llamada también. Aunque sea más o menos. Después la buscan ellos.

`ep25.firmar`
Firmar lo que pide. Guardarme la copia.

`ep25.recibo`
Acá está. Nicolás… ¿Ves? Era eso nomás. Si te llaman, vos pediste la grúa.

`ep25.salga`
Ya firmé. Váyase.

`ep25.voz`
Alguien en la línea

`ep25.aviso`
¿Estás solo ahí? De la camioneta se bajaron dos. Al otro lo vi irse por atrás de la gomería.

`ep25.quien`
¿Hola? ¿Quién habla?

`ep25.espera`
Cortaron. Me quedé escuchando del lado del depósito.

`ep25.fijo`
Sonaba el fijo de la caja.

`ep25.puerta`
Venía del depósito. La puerta seguía sin traba.

`ep25.corrige`
En el destacamento me hicieron escribir otra vez lo que había pasado. Esta vez, con la puerta abierta y Sergio al lado.

`ep25.sostiene`
Cuando me preguntaron quién había pedido la grúa, dije que yo. Y cuando me preguntaron a qué número había llamado, me quedé en blanco.

`ep25.archivo`
Al dueño le llegó la factura por los auxilios. Abajo de todo estaba mi firma.

`ep25.marca`
Cuando sacaron el pasador para cambiarlo, la chapa del otro lado estaba doblada. Desde adentro no se veía.

## El Tala · La parada y la casa de la radio

`lito.nombre`
Lito

`lito.leer`
Leer el cuaderno de viajes

`lito.titulo`
Remís Lito · Noviembre

`lito.pagina`
12/11   21.40   Estela al club. Debe la vuelta.
13/11   02.10   Llaman de la YPN. Buscar una pareja en la cantera.
          02.35   No hay nadie.
          03.05   Pasé por la YPN. El de la noche dice que él no llamó.

`lito.probar`
Levantar el tubo

`lito.sin`
Ni tono. El cable terminaba atrás de la mesa.

`lito.micro`
Disculpá, ¿lo viste pasar al de las once?

`lito.otra`
Todavía nada. Me tendría que haber quedado tomando mate.

`lito.espera`
No lo vi. ¿Hace mucho que espera?

`lito.espera_r`
Desde las diez. Me paró uno de la cantera, me dijo «subí que te dejo en lo de tu hija». Yo a ese tipo no lo vi en mi vida.

`lito.remis`
¿Y un remís?

`lito.remis_r`
Lito me dejó acá. Le pedí que me busque a la vuelta y me dijo que de noche no sale más. Antes dormía en el auto, ése.

`lito.chau`
Bueno, lo dejo.

`lito.monedas`
Al final me quedé a comer acá. ¿Me cambiás dos pesos por monedas para el de las cinco?

`lito.casa`
Pasá, está abierto. Si es por un viaje, hasta las seis te llevo.

`lito.otra_casa`
¿Te acordaste de algo?

`lito.noche`
¿Y de noche ya no sale?

`lito.noche_r`
Anteanoche me hicieron ir a la cantera a las dos. De parte de ustedes, dijeron. ¿Sabés lo que es dar la vuelta ahí arriba en plena oscuridad?

`lito.fijo`
¿Le anda el teléfono?

`lito.fijo_r`
Lo desenchufé yo. Anoche otra vez, a las dos y diez. Hasta la misma tos antes de pedirme el coche.

`lito.preguntar`
¿Por acá vive Lito?

`lito.donde`
Ahí, donde se escucha la radio, entrá por el costado. Si vas a la cantera seguí por la de tierra. Ojo que está el portón con cadena.

`lito.ser`
¿Y si no la encuentro?

`lito.ser_r`
A esta hora está en el kiosco. Llevate la bici. A la vuelta fijate si da tono el teléfono de la cantera, que le siguen cobrando a Cacho.

`lito.elv`
¿Quién es el que quedó cortado en la foto?

`lito.elv_r`
¿El de la campera? Vino en la chata a traer los tablones. Fijate, ahí atrás del nene se ve la trompa.

`lito.beto`
¿Vos le pediste un coche a Lito de parte nuestra?

`lito.beto_r`
¿Otra vez con eso Lito? Después te cuento. Se cayó la alcantarilla de la curva. ¿Me girás la flecha del cruce para la escuela?

`lito.pibe`
Pibe

## Carga

`carga.estacion`
CARGANDO ESTACIÓN

`carga.pueblo`
CARGANDO EL TALA

`carga.luces`
PREPARANDO LUCES

`carga.titulo`
VOLVIENDO AL TÍTULO

`carga.turno`
CARGANDO PARTIDA

`carga.lista`
SEÑAL LISTA

## El Tala · Cruces en la calle

`calle.chau`
Te dejo, nos vemos.

`calle.seguir`
Dale, nos vemos.

`plaza.nombre`
Hombre del banco

`plaza.hola`
¡Otra vez al banco! Pibe, corréte un poquito. Después te ensucia la ropa y el que escucha a la madre soy yo.

`plaza.otra`
¿Viste? Ahora dice que la que pegó en el banco vale doble.

`plaza.a`
¿Es su nieto?

`plaza.ra`
Sí. Le dije «cinco más y nos vamos». Ya van dos veces que pasan a buscarme a mí.

`plaza.b`
¿Hasta qué hora se quedan?

`plaza.rb`
Hasta que prendan las luces. Antes miraba el farol de esa esquina, pero hace como un mes que no anda.

`pedal.nombre`
Ciclista

`pedal.hola`
¿Qué hacés? Pará que si freno del todo se me sale la cadena.

`pedal.otra`
Ahí va de nuevo. ¿Escuchás cómo raspa?

`pedal.a`
¿Querés que te preste una llave?

`pedal.ra`
Gracias, tengo. Me falta la tuerca. La perdí por el puente y volví tres veces a buscarla.

`pedal.b`
¿Cómo está para ir por la cantera?

`pedal.rb`
Hoy a la mañana pasé bien. A la vuelta había una camioneta cruzada. Tuve que bajar con la bici al hombro.

`vereda.nombre`
Vecina

`vereda.hola`
Vos sos el chico de la estación, ¿no? ¿Hoy cierran temprano?

`vereda.otra`
Decile a Sergio que mañana le llevo el frasco. Él sabe.

`vereda.a`
Quedo yo a la noche. ¿Necesitaba algo?

`vereda.ra`
No, era por mi marido. Sale tarde del club y si los ve abiertos se te instala a escuchar el partido.

`vereda.b`
¿Quién le dijo que cerrábamos?

`vereda.rb`
El que vino a preguntar a qué hora salía el último micro. Me dijo que después de las diez no iba a quedar nadie en la estación.

`gol.hola`
¡No vale mano, eh! De acá hasta el árbol es el arco.

`gol.otra`
Ahora voy nueve a ocho.

`gol.a`
¿Y contra quién jugás?

`gol.ra`
Contra mí. Cuando pateo para allá soy Boca. Para acá soy el Rojo, por mi abuelo.

`gol.b`
¿Siempre venís acá?

`gol.rb`
Antes jugábamos en la esquina. Pero el otro día uno dobló por la vereda y me hizo pelota la otra. Mirá, ésta es nueva.

## El desvío · Caja

`caja26.cincuenta`
Me había dado cincuenta por los treinta de súper. En el cajón no quedaban billetes de veinte.

`caja26.dos`
Separar dos de diez.

`caja26.diez`
Sacar uno de diez.

`caja26.falta`
Treinta y diez, cuarenta. Me faltaban diez.

`caja26.otro`
Agregar otro de diez.

`caja26.papel`
La impresora hizo un ruido seco. Por la ranura asomaba una punta del papel, toda arrugada.

`caja26.tapa`
Abrir la tapa y enderezar el rollo.

`caja26.boton`
Apretar de nuevo «Avance».

`caja26.traba`
Peor. Ahora ni se veía la punta.

`retiro26.auxilio`
AUXILIO

## El Tala · Las segundas preguntas

`banco26.otra_a`
Cinco más, me dijo. Llevo la cuenta desde que te fuiste.

`banco26.otra_b`
¿Ubicás el farol que te decía? Justo al lado del cartel.

`banco26.a`
¿Y si le cobra el alquiler de la cancha?

`banco26.ra`
Me funde. Con la jubilación le compré la pelota y todavía me debe el vuelto.

`banco26.b`
¿Hicieron el reclamo por la luz?

`banco26.rb`
Vinieron dos de la cooperativa. Le pusieron un foco nuevo. Al otro día miré para arriba y no estaba más.

`pedal26.otra_a`
Lo que daría por una ferretería abierta.

`pedal26.otra_b`
Si vas por la huella, agarrá por donde está seco. Me enterré hasta las medias.

`pedal26.a`
¿Le va la del eje de mi bici?

`pedal26.ra`
Si te saco la tuya, ¿después cómo volvés vos? Dejá, en casa tengo una lata llena.

`pedal26.b`
¿Te dieron una mano los de la camioneta?

`pedal26.rb`
El que manejaba se quedó adentro. Me dio una bronca. La tenía arrancada y no me la corrió ni medio metro.

`vereda26.otra_a`
Si cae mi marido, decile que venga a comer, ¿querés?

`vereda26.otra_b`
Me quedé pensando en lo que me preguntaste. Al tipo ése ya lo había visto.

`vereda26.a`
¿Y cómo lo reconozco?

`vereda26.ra`
Tiene una campera del club con el ocho atrás. No se la saca ni en enero.

`vereda26.b`
¿Se acuerda de dónde venía?

`vereda26.rb`
Del lado de la escuela. Llevaba uno de esos chalecos que brillan. Yo pensé que estaba esperando el colectivo.

`gol26.otra_a`
Che, mi abuelo me anotó dos goles de más para el Rojo.

`gol26.otra_b`
Mirá, ni la saqué del pasto y ya le hice un raspón.

`gol26.a`
¿Y ahora cómo van?

`gol26.ra`
Empatados. Si vamos a penales mi abuelo tiene que atajar.

`gol26.b`
¿La otra la pudiste arreglar?

`gol26.rb`
Mi papá le puso un parche de bici. Pica toda torcida, mirá si la voy a usar.

`pedal26.kiosco`
Paré a comprar una soda. Si salgo de vuelta sin tomar nada me va a dar algo.

## El desvío · La vuelta por la cantera

`terror26.levantar`
Enderezar la bici y subir

`terror26.esconder`
Meter la planilla abajo de la caja

`terror26.guardada`
La planilla está abajo de la caja.

`terror26.aviso`
Se fue para el costado. Si entra, lo primero que va a ver es la planilla.

`terror26.mirar`
Ver la puerta de servicio

`terror26.camara`
CAM 03   ·   LATERAL

`terror26.busca`
Lo oí manotear los papeles. Paró un segundo y empezó de vuelta.

## El desvío · La foto del cumpleaños y lo que sabe Nico

`foto26.mirar`
[F] Acercar   [X] Dar vuelta

`foto26.alejar`
[F] Alejar   [X] Dar vuelta

`foto26.frente`
[X] Ver la foto

`foto26.dorso`
Los seis de Julián. Club El Tala.

`foto26.pregunta`
¿La 731 es suya? Está en las fotos del cumple.

`foto26.respuesta`
Mirá vos. Le dije que me avisara y corría la chata. Escuchame, cedió una alcantarilla en la curva. ¿Me ponés la flecha del cruce para la escuela?

`foto26.ciclista`
¿Es la suya la que estaba cruzada en la huella?

`foto26.bici`
Sí, le hice señas al de la bici y se mandó igual. Se hundió la alcantarilla de la curva. ¿Me acomodás la flecha del cruce para la escuela?

`foto26.vecina`
¿Usted anduvo diciendo que cerrábamos a las diez?

`foto26.hora`
¿Yo? Si a las once vengo a cargar acá. Se cayó una alcantarilla en la curva. ¿Me apuntás la flecha del cruce para la escuela?

`foto26.radio`
¿De quién es la casa esa con la radio a todo lo que da?

`foto26.remisero`
De Lito, el del remís. Del costado tiene la puerta abierta. Para la cantera seguí por la de tierra, hasta el portón.

`foto26.comprobar`
Llamar a Elvira por el corte

`foto26.pista`
Podés llamar al kiosco desde el fijo y preguntar por el corte.

`foto26.elvira`
¿La curva? Recién me trajeron las sodas por ahí. Esperá, le pregunto al muchacho… Dice que pasó lo más bien, Nico.

`foto26.gracias`
Gracias, Elvira. Si llega a saber algo, ¿me avisa?

`foto26.reproche`
¿Y qué te dijo el sodero, Nico? ¿Que se podía pasar?

`foto26.firma`
Poné que llamaste al kiosco. El de la soda viene a las seis, lo espero yo.

`foto26.familia`
Yo seguiría derecho hasta el kiosco. Es todo asfalto.

`foto26.clio`
Seguí derecho hasta el kiosco. Ahí preguntale a Elvira.

`foto26.sodas`
Derecho por el kiosco. Recién me confirmaron que se puede pasar.

`foto26.sodas_tarde`
A la tarde el de la soda pasó por el kiosco. Yo iría por ahí.

`foto26.pasajero`
¿Y si lo llama a Lito de nuevo?

`foto26.pasajero_r`
Me dejó el número de la casa, pero no atiende. Me gasté las últimas monedas probando.

`foto26.oferta`
¿Y al que le ofreció llevarlo lo volvió a ver?

`foto26.oferta_r`
Pasó para allá. Ahora venía con uno más. Me hice el que estaba buscando algo en el bolso.

`foto26.viaje`
¿A quién tenía que buscar en la cantera?

`foto26.viaje_r`
A una mujer con dos chicos. Me quedé tocando bocina hasta que se prendió una luz en la casilla. Ahí pegué la vuelta.

`foto26.tos`
¿Le reconoció la voz al que llamó?

`foto26.tos_r`
La voz no. De fondo se escuchaba el partido. Acá en la radio ya había terminado hacía rato.

## El desvío · Pistas graduales

`guia26.sobre`
Buscar el sobre de Elvira.

`guia26.sobre2`
Sergio lo dejó junto al teléfono del shop.

`guia26.elvira`
Llevar las fotos al kiosco de Elvira. [M] Mapa

`guia26.elvira2`
El kiosco está en El Tala. Salí a la ruta y seguí a la derecha. [M] Mapa

`guia26.mecanico`
Hablar con el cuñado de Elvira.

`guia26.mecanico2`
Buscá el auto con el capot levantado cerca del kiosco.

`guia26.cantera`
Probar el teléfono de la cantera. [M] Mapa

`guia26.cantera2`
Seguí el camino de tierra hasta el portón. [M] Mapa

`guia26.libro`
Volver a la estación y revisar el libro de la gomería.

`guia26.libro2`
La gomería queda a la izquierda del shop.

`guia26.tanques`
Medir los dos tanques y anotar los niveles. {tecla_ronda} Detalles

`guia26.tanques2`
Buscá la varilla junto a las tapas de color del playón. {tecla_ronda} Detalles

`guia26.lavar`
Limpiar el parabrisas.

`guia26.lavar2`
El secador está en el balde junto al auto.

`guia26.anotar`
Anotá los niveles en la planilla del depósito, entrando a la izquierda.

## El Desvío · Monitor del playón

`ruta2.vivo`
CÁMARA 02    /    PLAYÓN    ·    EN VIVO

`ruta2.grabada`
Ver la grabación del surtidor 2 · 17:15

`ruta2.directo`
[{tecla_tomar}]  Volver al vivo      [{tecla_usar}]  Cerrar

`ruta2.rebobinar`
[{tecla_tomar}]  Rebobinar a las 17:15      [{tecla_usar}]  Cerrar

`ruta2.consultar`
[{tecla_usar}]  Cerrar y hablar con Rubén en la ventanilla

## Libreta de Nico

`libreta.casa`
Marzo. Me traje la cama de Azul en la chata de Sergio. Mamá me había dejado el cuarto igual, hasta la calcomanía de Racing en la ventana.

`libreta.familia`
Llamar a mi hermana a la tarde. Si viene de Azul el domingo, que traiga el ventilador. Acá en lo de mamá, con la chapa, a las ocho ya te cocinás.

`libreta.libro`
El gomero anota hasta los parches de bici. A mí me tiene todavía por dos cámaras del invierno pasado.

`libreta.turno`
Cuando cerró el taller de Azul, hice la cuenta de lo que me quedaba después del alquiler y los dos micros. Once pesos. Esa tarde lo llamé a Sergio por el aviso de la estación.

`libreta.cinta`
Las cinco y cuarto. Tenía al tipo a medio metro. Me acuerdo de la mugre que tenía abajo de las uñas y no me acuerdo de la cara.

`libreta.titulo`
Nico   /   Cosas mías

`libreta.ir_diario`
[← →]  Cosas mías       [M]  Mapa       [{tecla_usar}]  Cerrar

`libreta.ir_tareas`
[← →]  Pendientes       [M]  Mapa       [{tecla_usar}]  Cerrar

`libreta.limpieza`
Balde y trapeador en el depósito. Llenar el balde en la pileta de la caja, mojar el trapo y mantener el clic sobre cada mancha.

## Camino a El Tala

`campo.miel`
MIEL   ·   LOS TALAS

`campo.picada`
PICADAS DON ROQUE

`campo.fm`
97.3   FM   PAMPA ADENTRO

`campo.leer_miel`
Leer la hoja de pedidos

`campo.leer_picada`
Mirar los precios

`campo.leer_fm`
Leer los avisos de la radio

`campo.pedidos`
Elvira — dos de medio. Pagó.
Sergio, YPN — uno grande. Debe el frasco.

Al que pasa con la camioneta de la cantera no le den más a cuenta. Me dejó un teléfono que es de una escuela.

`campo.menu`
Salame de la colonia, queso, aceitunas y pan casero.
Para dos, $ 8. Para cuatro, $ 14.

Las tablas se devuelven. Me faltan tres del baile del sábado.

`campo.avisos`
Pampa Adentro · FM 97.3

El domingo se juega en cancha del club. Llevar documento.
Se perdió un manojo de llaves con un destapador de Quilmes.

Para salir en los avisos de las seis, dejar nombre y teléfono. No se leen más mensajes sin firma.

## A la salida del club

`club.nombre`
Tito

`club.hola`
¿Para qué lado queda mi casa, maestro? No, pará. Ya sé. Me doy vuelta y te digo.

`club.otra`
No me mires así. La primera fue con la cena.

`club.a`
¿Quiere que llame a alguien?

`club.b`
¿Hace mucho que está acá afuera?

`club.ra`
A mi señora no. A mi cuñado. Bah, viven al lado. Dejame que se me pase un poco.

`club.rb`
Desde el entretiempo. Pasó uno dos veces, despacito. Me preguntó si en la estación quedaba alguien.

`club.otra_a`
La llave la tenía acá. Mirá dónde la vine a guardar.

`club.otra_b`
¿Qué te decía? Ah, el de la chata.

`club.a2`
¿Y el auto?

`club.b2`
¿Qué le contestó?

`club.ra2`
Se lo llevó mi cuñado. Le di la del auto y me quedé con la del candado del club.

`club.rb2`
Que sí. Yo pensé que quería cargar. ¿Qué sé yo? Acá a esta hora ni el kiosco te abre.

`libreta.bolsas`
Llevar las bolsas al contenedor de atrás. Volver a cada tacho vacío y ponerle una nueva.

`libreta.reponer`
Traer la caja del depósito. Un clic en cada góndola y otro en la heladera.
