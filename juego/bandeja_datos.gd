extends RefCounted
## Los datos del Nokio de Nico: la agenda, los mensajes, el hilo de Cami y las llamadas. Acá no hay lógica:
## son las tablas que cada día completa con sus filas (el modelo es bandeja.gd; el motor de las llamadas,
## llamadas.gd; el aparato, celular.gd).
## Toda clave de texto va ENTERA y literal, entre comillas: así la cuenta herramientas/copy.py. Nunca armada
## por concatenación. El texto se agrega en «El celular de Nico» de copy/textos.md junto con la fila.

## La agenda: [id, clave del nombre, número]. El número es el que escribe la red en sus avisos: el aparato lo
## resuelve con esta tabla («Usar número → Mamá»).
const AGENDA := [
	["mama", "movi.mama", "011 4555-0162"],
	["cami", "movi.cami", "011 15 5555-0117"],
	["julian", "movi.julian", "011 15 5555-0139"],
	["sergio", "movi.sergio", "0358 15 555-0148"],
]
## Los que están desde el principio. Sergio entra el martes, cuando pide el número (celular.agendar).
const AGENDA_INICIAL := ["mama", "cami", "julian"]
## Quien manda sin estar en la agenda: {id: clave del nombre}.
const REMITENTES := {"aviso": "movi.remitente_aviso", "casilla": "movi.remitente_casilla"}

## Los mensajes, uno por fila, con id estable: el estado de cada uno se guarda por id (datos.sms), así que
## insertar una fila en cualquier lugar no corre a las demás. Nunca se reusa ni se renombra un id publicado.
## [id, día, minutos, remitente, clave del texto, respuestas, carpeta, fecha a la vista]
##   día y minutos   Cuándo llegó: es lo que se lee en la bandeja y lo que la ordena. Con -1 y -1 el mensaje
##                   «ya estaba»: entró mientras el teléfono estuvo apagado y aparece al prenderlo, en el
##                   orden de esta tabla. Los demás NO entran solos por el reloj: los hace entrar el día con
##                   bandeja.llegar(id) (así un mensaje puede depender de lo que hizo quien juega).
##   remitente       Un id de AGENDA o de REMITENTES.
##   respuestas      [[clave, valor, tachada]]. El valor le llega al día (d.responder("sms:" + id, opción)).
##                   Una tachada se ve y no se puede elegir.
##   carpeta         "" es la bandeja de entrada. Con otro nombre el mensaje no se lista: lo abre quien lo
##                   necesita con celular.presentar(id, "leer").
##   fecha a la vista  Sólo para los que ya estaban: "12/11 18:15". Los demás la sacan del día y los minutos.
## Ejemplo: ["mama_martes", 0, 1324, "mama", "sms.mama_martes",
##           [["sms.mama_martes_r_medias", "medias", false], ["sms.mama_martes_r_mentira", "mentira", false]], ""]
const SMS := [
	# Sábado 18. El pasaje (19:45) y, si Nico le contesta, la terminal (19:52).
	["mama_sabado", 4, 1185, "mama", "sms.mama_sabado", [["sms.mama_sabado_r_no", "no", false]], ""],
	["mama_sabado_no", 4, 1192, "mama", "sms.mama_sabado_no", [], ""],
	# Finales. El domingo 19, en ENTREGARSE: el último de la madre según lo que Nico le contestó el viernes,
	# y el que le sigue. No entran a la bandeja: los abre finales.gd, con la tecla de responder vacía.
	["mama_final_mintio", -1, -1, "mama", "final.e_sms_mintio", [], "final", "19/11 07:52"],
	["mama_final_hijo", -1, -1, "mama", "final.e_sms_hijo", [], "final", "19/11 07:52"],
	["mama_final_callo", -1, -1, "mama", "final.e_sms_callo", [], "final", "19/11 07:52"],
	["mama_final_dos", -1, -1, "mama", "final.e_sms_dos", [], "final", "19/11 07:53"],
]

## El hilo de Cami no son filas: es un texto largo que se lee en la hoja de lectura (hud.leer), un mensaje
## de voz y un borrador. La fila «Cami (3)» de la bandeja los representa.
##   corte            El mensaje que hay que pasar para que la lectura cuente: "día/mes hora" del hilo.
##   casilla_sonidos  Lo que suena en cada acotación entre corchetes del mensaje de voz, en orden ("" nada).
##   voz              El timbre de los pips del mensaje de voz (sonido.voz).
const CAMI := {
	"recibidos": 10,
	"enviados": 17,
	"sin_abrir": 3,
	"corte": "6/11 23:48",
	"hilo": "hilo.cami",
	"fin": "hilo.fin",
	"casilla_prompt": "hilo.casilla_prompt",
	"casilla_cabeza": "hilo.casilla_cabeza",
	"casilla": "hilo.casilla",
	"casilla_fin": "hilo.casilla_fin",
	"casilla_sonidos": ["portero", "portero", "", "chicharra"],
	"voz": "mariana",
	"borrador_cabeza": "hilo.borrador_cabeza",
	"borrador": "hilo.borrador",
	"borrador_sigue": "hilo.borrador_sigue",
}

## Las llamadas: [id, tramo, segundos, quién, línea].
##   tramo y segundos  Cuándo suena sola: a los tantos segundos de ese tramo. Con "" y -1 no tiene hora: la
##                     pide el día con llamadas.llamar(id).
##   quién             Un id de AGENDA, o "" si el número no dice quién es.
##   línea             "nokio" (suena en el bolsillo, se atiende con la tecla del celular, necesita el
##                     teléfono prendido y con señal) o "fijo" (suena en la caja; el día lo atiende desde
##                     su zona con llamadas.atender("fijo")).
## Ejemplo: ["fijo_martes", "", -1.0, "", "fijo"]
const LLAMADAS := [
	# Sábado 18, 21:25. El fijo en el shop a oscuras: Julián, desde su celular. La pide el día.
	["fijo_sabado", "", -1.0, "julian", "fijo"],
]
