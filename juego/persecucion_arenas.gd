extends RefCounted
## Las cuatro arenas de la persecución del sábado, como datos: un grafo chico por arena (Julián nunca sale
## de él), el cerco de Nico, los escondites, la tranca de salida, los tiempos y la línea de tiempo de Julián.
## El comportamiento está en persecucion.gd; acá no hay código que decida nada.
##
## Qué quedó del prototipo en gris (docs/auditorias/4.0/GRIS.md): el veredicto fue «plan B por tramos
## guionados». Por eso CADA arena trae su `guion`: lo que hace Julián segundo a segundo. Lo que cambia
## según quien juega es lo que le pasa a Nico (lo ven, lo agarran, pierde la linterna, el tobillo), no
## cuánto dura la noche:
##   · `estacion` sigue siendo sistémica adentro (recorre, sospecha, persigue), pero cuándo entra, cuándo
##     se planta en la caja y cuándo revisa pasillo por pasillo lo dice el guion.
##   · `deposito` es una escena con un solo verbo (el pasador), como ya era.
##   · `sendero` y `tajamar` son «tramos»: Julián sigue su línea de tiempo, con ventanas para esconderse.
## `minimo` es el segundo del guion en que la salida queda libre (el beat "abre") y `maximo`, el beat
## "desaloja": Julián va a buscarlo. Lo que Nico se adelanta en el sendero se lo descuenta Julián en el
## tajamar: llega más tarde (persecucion.gd, `_demora`).
##
## Verbos del guion, [segundo, verbo, …]:
##   aparece nodo · oculta · va nodo velocidad · mira punto · dice línea · dice! línea (no se pierde)
##   suena sonido · recorre (suelta el recorrido sistémico) · ronda clave (otra vuelta: la lista que la
##   arena guarda con esa clave) · musica estado (lo que suena mientras sigue el guion: "recorre",
##   "sospecha" o "persigue"; siempre después de lo que pasó) · planta nodo · revisa (la vuelta de pasillos; los escondites ya no tapan) · rompe (el vidrio bajo) · rendija valor · cede (golpe y medio segundo
##   de negro) · abre · revela · escucha (el sollozo) · desaloja
##
## Las coordenadas son las del mundo de verdad (fondo.gd, tajamar.gd): el sendero, las matas que se
## corrieron, la tranquerita y el tajamar con el paredón de norte a sur por x = -45,4 y el agua al oeste.
## Julián no pasa el tala caído (su grafo termina cuatro metros adentro de la huella vieja): el claro queda
## fuera de su camino y de su haz. Lo prueba pruebas/prueba_persecucion.gd sobre el fondo real.
const Copy = preload("res://copy.gd")
const Local = preload("res://interior.gd")
## Pasar por fuera de las dos cabeceras. El escondite termina antes de que asome Nico.
const FIN_ESTANTE := Local.GONDOLA_X + Local.GONDOLA_LARGO * .5
const PASO_ESTANTE := Local.FRENTE_GONDOLA + .46
## El pie del paredón: donde termina todo. Es Tajamar.CAPTURA (captura() la lee de tajamar.gd si ya existe).
const CAPTURA := Rect2(-52, 46, 8, 10)
## Dónde quedan Nico y Julián en la captura, y el nodo de Julián.
## Nico queda de espaldas a las piedras, en el barro entre el paredón y el agua; Julián, a un brazo.
const PIE_NICO := Vector3(-46.75, .08, 49.6)
const PIE_JULIAN := "pie"
const ARENAS := [
	{
		"id": "estacion",
		"tramo": "sab_estacion",
		"tipo": "sistemica",
		"zonas": [Rect2(-5.0, -4.0, 10.0, 9.0)],
		"nodos":
		{
			"afuera_v": Vector3(1.46, 0, -4.95),
			"afuera_p": Vector3(0, 0, -4.95),
			"puerta": Vector3(0, 0, -3.3),
			"frente_o": Vector3(PASO_ESTANTE, 0, -2.42),
			"frente_e": Vector3(2.4, 0, -2.0),
			"norte_o": Vector3(-4.0, 0, -2.42),
			"medio_e": Vector3(PASO_ESTANTE, 0, -.5),
			"medio_o": Vector3(-4.0, 0, -.5),
			"sur_e": Vector3(PASO_ESTANTE, 0, 1.32),
			"sur_o": Vector3(-4.0, 0, 1.32),
			"este_m": Vector3(2.72, 0, -.5),
			"este_s": Vector3(2.72, 0, 1.12),
			"esquina": Vector3(2.72, 0, 2.55),
			"caja_e": Vector3(2.6, 0, 3.3),
			"caja": Vector3(1.0, 0, 3.7),
			"caja_o": Vector3(-3.9, 0, 3.5),
			"deposito": Vector3(4.3, 0, 2.56),
		},
		# El tercer dato es la abertura que esa arista cruza: sólo se pisa con ella abierta.
		"aristas":
		[
			["afuera_v", "afuera_p"],
			["afuera_p", "puerta", "vidrio_bajo"],
			["puerta", "frente_o"],
			["puerta", "frente_e"],
			["frente_o", "frente_e"],
			["frente_o", "norte_o"],
			["frente_o", "medio_e"],
			["medio_e", "medio_o"],
			["medio_e", "sur_e"],
			["sur_e", "sur_o"],
			["medio_e", "este_m"],
			["sur_e", "este_s"],
			["frente_e", "este_m"],
			["este_m", "este_s"],
			["este_s", "esquina"],
			["esquina", "caja_e"],
			["caja_e", "caja"],
			["caja", "caja_o"],
			["caja_o", "sur_o"],
			["esquina", "deposito"],
		],
		# Pasillo 1 y caja: mientras anda por el lado del depósito, la cerradura no responde.
		"recorrido":
		[
			"frente_e",
			"este_m",
			"este_s",
			"esquina",
			"deposito",
			"esquina",
			"caja_e",
			"caja",
			"caja_e",
			"esquina",
			"este_s",
			"este_m"
		],
		# Pasillo 2 y heladeras: la ventana. No entra al pasillo del medio hasta que revisa: agachado ahí,
		# la góndola de 1,25 m lo tapa de los otros dos pasillos.
		"oeste": ["sur_e", "sur_o", "sur_e", "medio_e", "frente_o", "norte_o", "frente_o", "medio_e"],
		"revisa":
		[
			"medio_e",
			"medio_o",
			"medio_e",
			"sur_e",
			"sur_o",
			"sur_e",
			"este_s",
			"este_m",
			"frente_e",
			"frente_o",
			"norte_o"
		],
		# En la punta de cada pasillo de afuera se queda mirando las heladeras: es la ventana de la cerradura.
		"pausas": {"deposito": 4.0, "caja": 5.0, "norte_o": 8.0, "sur_o": 8.0},
		"escondites": [[Rect2(FIN_ESTANTE - Local.GONDOLA_LARGO, -1.1, Local.GONDOLA_LARGO - .24, 1.2), "agachado"]],
		"tranca":
		{
			"accion": "deposito_cerradura",
			"segundos": 6.0,
			"punto": Vector3(4.86, 1.1, 2.6),
			"sonido": "cerradura_dura",
			# La oye si anda cerca: del otro lado del salón, no.
			"oido": 7.0,
		},
		"entrada": [Vector3(-.17, .04, 4.27), Vector3(0, 0, -1)],
		"minimo": 120.0,
		"maximo": 210.0,
		"paso": 1.3,
		"corrida": 3.2,
		# Adentro del salón, sin sombra: BASE.md (896 llamadas contra 800 con el foco barriendo).
		"sombra": false,
		"lineas": ["a_vieja", "a_conmigo", "a_luz", "a_solo"],
		"cada": 24.0,
		"guion":
		[
			[0.0, "aparece", "afuera_p"],
			[0.2, "mira", Vector3(0, 1.3, 2.0)],
			[1.0, "suena", "golpe_ventanilla"],
			[2.0, "dice", "a_abrime"],
			[9.0, "suena", "golpe_ventanilla"],
			[13.0, "dice", "a_hablar"],
			[25.0, "va", "afuera_v", 1.1],
			[27.5, "mira", Vector3(1.0, 1.1, 3.6)],
			[36.0, "dice", "a_kilometros"],
			[50.0, "rompe"],
			[50.4, "va", "puerta", 1.3],
			[53.5, "recorre"],
			[120.0, "abre"],
			[120.0, "ronda", "oeste"],
			[150.0, "planta", "caja"],
			[180.0, "revisa"],
			[210.0, "desaloja"],
		],
	},
	{
		"id": "deposito",
		"tramo": "sab_deposito",
		"tipo": "guionada",
		"zonas": [Rect2(5.0, .78, 3.5, 4.12)],
		# Lo que se suma al cerco cuando corre el pasador: el patio de atrás hasta la tranquerita.
		"patio": [Rect2(8.4, -.8, 4.0, 6.3), Rect2(5.0, 5.3, 7.4, 4.8)],
		"nodos":
		{
			"salon": Vector3(4.3, 0, 2.56),
			"vano": Vector3(5.5, 0, 2.6),
			"medio": Vector3(6.6, 0, 2.9),
			"armarios": Vector3(7.5, 0, 3.55),
		},
		"aristas": [["salon", "vano", "deposito"], ["vano", "medio"], ["medio", "armarios"]],
		"recorrido": ["armarios"],
		"escondites": [],
		"tranca":
		{
			"accion": "servicio_pasador",
			"segundos": 8.0,
			"punto": Vector3(8.36, 1.1, 2.0),
			"sonido": "tranquera_pasador",
			"oido": 0.0,
		},
		# La segunda, afuera: el alambre de la tranquerita. Al tocarla, el grito.
		"tranca2":
		{
			"accion": "tranquerita_alambre",
			"segundos": 3.0,
			"punto": Vector3(6.0, .95, 9.82),
			"sonido": "alambre",
			"oido": 0.0,
		},
		"entrada": [Vector3(6.4, .05, 1.9), Vector3(1, 0, .15)],
		"duracion": 90.0,
		"minimo": 58.0,
		"maximo": 90.0,
		"paso": 1.2,
		"corrida": 1.2,
		"sombra": true,
		"lineas": [],
		"cada": 0.0,
		"guion":
		[
			[0.0, "aparece", "salon"],
			[0.2, "mira", Vector3(5.0, 1.2, 2.6)],
			[1.0, "suena", "golpe_seco"],
			[1.6, "dice", "b_abri"],
			[2.6, "musica", "sospecha"],
			[6.0, "suena", "golpe_seco"],
			[12.0, "oculta"],
			[22.0, "rendija", true],
			[38.0, "rendija", false],
			[44.0, "aparece", "salon"],
			[45.0, "suena", "golpe_seco"],
			[49.5, "cede"],
			[50.0, "va", "armarios", 1.2],
			[54.0, "mira", Vector3(8.2, 1.2, 3.05)],
			[58.0, "abre"],
			[58.0, "mira", Vector3(8.2, 1.2, 3.55)],
			[61.5, "mira", Vector3(8.2, 1.0, 4.05)],
			[62.0, "revela"],
			[64.5, "dice!", "b_mochila_dos"],
			[67.0, "dice!", "b_billetera"],
			[69.0, "dice!", "b_telefono"],
			[71.0, "dice!", "b_mochila_tres"],
			[90.0, "desaloja"],
		],
	},
	{
		"id": "sendero",
		"tramo": "sab_sendero",
		"tipo": "tramos",
		"zonas": [Rect2(-4.0, 10.1, 14.0, 12.0), Rect2(-36.0, 18.0, 38.0, 30.0), Rect2(-39.0, 44.0, 3.4, 9.0)],
		# Entrar acá es bajar al tajamar.
		"salida": Rect2(-39.0, 44.0, 2.4, 9.0),
		"nodos":
		{
			"boca": Vector3(6, 0, 10.9),
			"s7": Vector3(4, 0, 14.45),
			"s9": Vector3(2, 0, 18),
			"s15": Vector3(-3, 0, 22),
			"bif": Vector3(-8, 0, 26),
			"h4": Vector3(-7.5, 0, 30),
			"s28": Vector3(-13, 0, 30),
			"troncos": Vector3(-18, 0, 34),
			"s42": Vector3(-24, 0, 39),
			"bajo": Vector3(-30, 0, 44),
			"alambre": Vector3(-36.2, 0, 48.15),
		},
		"aristas":
		[
			["boca", "s7"],
			["s7", "s9"],
			["s9", "s15"],
			["s15", "bif"],
			["bif", "h4"],
			["bif", "s28"],
			["s28", "troncos"],
			["troncos", "s42"],
			["s42", "bajo"],
			["bajo", "alambre"],
		],
		"recorrido": ["bif"],
		"escondites":
		[
			[Rect2(-1.9, 15.8, 2.0, 1.4), "agachado"],
			[Rect2(-10.6, 33.4, 2.4, 2.2), "agachado"],
			[Rect2(-11.5, 40.0, 11.0, 8.0), "agachado"],
			[Rect2(-7.0, 21.1, 2.0, 1.4), "agachado"],
			[Rect2(-13.4, 26.4, 2.0, 1.4), "agachado"],
			[Rect2(-29.2, 45.9, 2.0, 1.4), "agachado"],
			[Rect2(-33.2, 41.3, 2.0, 1.4), "agachado"],
		],
		"entrada": [Vector3(4.6, .08, 13.3), Vector3(-.45, 0, .89)],
		"minimo": 160.0,
		"maximo": 210.0,
		"paso": 1.3,
		"corrida": 3.2,
		"sombra": true,
		"lineas":
		["c_monte", "c_aviso", "c_acompanar", "c_minuto", "c_comisaria", "c_gomas", "c_pala", "c_juro", "c_anios"],
		"cada": 18.0,
		"guion":
		[
			# La bajada corriendo: se frena, barre, escucha.
			[6.0, "aparece", "boca"],
			[6.0, "suena", "alambre"],
			[6.5, "va", "s9", 2.6],
			[7.2, "musica", "persigue"],
			[11.0, "mira", Vector3(-6, .8, 24)],
			[15.0, "va", "bif", 2.6],
			# La duda en la bifurcación: la huella vieja o el bajo. Elige el tajamar.
			[21.5, "mira", Vector3(-7.2, .7, 33)],
			[22.0, "musica", "sospecha"],
			[28.0, "mira", Vector3(-17, .8, 33)],
			[34.0, "va", "troncos", 1.6],
			[34.5, "musica", "recorre"],
			[44.0, "mira", Vector3(-23, .8, 38)],
			[50.0, "va", "bajo", 1.6],
			[61.0, "mira", Vector3(-35, .7, 47.5)],
			[66.0, "va", "alambre", 1.3],
			[73.0, "mira", Vector3(-44, .8, 51)],
			# La vuelta desde el bajo.
			[82.0, "va", "bajo", 1.3],
			[89.0, "mira", Vector3(-31.5, .6, 41.5)],
			[94.0, "va", "troncos", 1.3],
			[107.0, "mira", Vector3(-20, .9, 31)],
			[113.0, "va", "bif", 1.3],
			[124.0, "mira", Vector3(-4, .7, 21)],
			[130.0, "va", "s9", 1.3],
			[141.0, "mira", Vector3(5, .8, 12)],
			[146.0, "va", "bif", 1.3],
			# Se mete por la huella vieja: el sendero al bajo queda libre a su espalda.
			[157.0, "mira", Vector3(-7.2, .7, 33)],
			[160.0, "abre"],
			[160.0, "va", "h4", 1.3],
			[165.0, "mira", Vector3(-7, .6, 35)],
			[176.0, "va", "bif", 1.3],
			[181.0, "mira", Vector3(-12, .8, 29.5)],
			[188.0, "va", "s28", 1.3],
			[194.0, "mira", Vector3(-19, .8, 35)],
			[203.0, "escucha"],
			[203.8, "musica", "persigue"],
			[210.0, "desaloja"],
		],
	},
	{
		"id": "tajamar",
		"tramo": "sab_tajamar",
		"tipo": "tramos",
		"final": true,
		"zonas": [Rect2(-52.0, 44.0, 15.4, 15.4)],
		"nodos":
		{
			"alto": Vector3(-34.4, 0, 46.9),
			"entrada": Vector3(-38.4, 0, 49.6),
			"d1": Vector3(-42, 0, 52),
			"playa": Vector3(-45.6, 0, 53.0),
			# Al pie del paredón, del lado del agua: donde termina todo.
			"pie": Vector3(-47.55, 0, 50.3),
			"pie_n": Vector3(-46.9, 0, 48.4),
			"orilla_s": Vector3(-47.6, 0, 56.4),
			"pajonal": Vector3(-45.0, 0, 56.2),
			"orilla_e": Vector3(-42.6, 0, 54.8),
			# El terraplén seco, del otro lado del paredón.
			"terraplen": Vector3(-43.6, 0, 47.0),
		},
		"aristas":
		[
			["alto", "entrada"],
			["entrada", "d1"],
			["d1", "playa"],
			["playa", "pie"],
			["pie", "pie_n"],
			["playa", "orilla_s"],
			["playa", "pajonal"],
			["orilla_s", "pajonal"],
			["pajonal", "orilla_e"],
			["orilla_e", "d1"],
			["d1", "terraplen"],
		],
		"recorrido": ["pie"],
		"escondites": [[Rect2(-45.8, 56.9, 3.2, 1.4), "agachado"], [Rect2(-41.6, 55.4, 2.4, 1.2), "agachado"]],
		"entrada": [Vector3(-39.6, .08, 50.4), Vector3(-.83, 0, .55)],
		# Lo que tarda en bajar detrás de Nico cuando éste ya cumplió el sendero.
		"entra": 15.0,
		"minimo": 80.0,
		"maximo": 120.0,
		# Baja despacio: sabe que no hay salida.
		"paso": 1.0,
		"corrida": 1.3,
		"sombra": true,
		"lineas": [],
		"cada": 0.0,
		"guion":
		[
			[0.0, "aparece", "alto"],
			[0.5, "va", "entrada", 1.0],
			[6.0, "dice", "d_no_hay"],
			# Alumbra el pie del paredón, el agua, la pasarela.
			[6.0, "mira", Vector3(-47.0, .9, 49.5)],
			[14.0, "mira", Vector3(-52.0, .2, 53.0)],
			[22.0, "mira", Vector3(-45.4, 1.9, 45.5)],
			[30.0, "va", "d1", 1.0],
			[36.0, "mira", Vector3(-47.0, .9, 50.0)],
			[44.0, "va", "playa", 1.0],
			[49.0, "mira", Vector3(-52.0, .3, 55.0)],
			# Da la vuelta al paredón por el lado seco.
			[56.0, "va", "terraplen", 1.0],
			# Lo vuelve a decir, más para él: en el tajamar no queda otra cosa que decir hasta la captura, y
			# el que está quieto en un rincón no pasa cien segundos sin oír nada.
			[62.0, "dice", "d_no_hay"],
			[66.0, "mira", Vector3(-43.7, .6, 40.0)],
			[72.0, "va", "d1", 1.0],
			[78.0, "mira", Vector3(-47.0, 1.0, 51.0)],
			[80.0, "abre"],
			[82.0, "va", "pie", 1.0],
			[90.0, "mira", Vector3(-46.6, .4, 46.5)],
			[100.0, "va", "orilla_s", 1.0],
			[108.0, "mira", Vector3(-44.2, .5, 57.6)],
			# Va derecho al pajonal.
			[120.0, "desaloja"],
		],
	},
]


## Lo que dice Julián (guion §10, «Lo que dice Julián»): id corto → texto. Las claves van escritas enteras
## para que el índice del guion sepa dónde se usa cada una.
static func lineas() -> Dictionary:
	return {
		"a_abrime": Copy.t("julian.a_abrime"),
		"a_hablar": Copy.t("julian.a_hablar"),
		"a_kilometros": Copy.t("julian.a_kilometros"),
		"a_vieja": Copy.t("julian.a_vieja"),
		"a_conmigo": Copy.t("julian.a_conmigo"),
		"a_luz": Copy.t("julian.a_luz"),
		"a_solo": Copy.t("julian.a_solo"),
		"visto": Copy.t("julian.visto"),
		"b_abri": Copy.t("julian.b_abri"),
		"b_mochila_uno": Copy.t("julian.b_mochila_uno"),
		"b_mochila_dos": Copy.t("julian.b_mochila_dos"),
		"b_billetera": Copy.t("julian.b_billetera"),
		"b_telefono": Copy.t("julian.b_telefono"),
		"b_mochila_tres": Copy.t("julian.b_mochila_tres"),
		"b_donde": Copy.t("julian.b_donde"),
		"c_monte": Copy.t("julian.c_monte"),
		"c_aviso": Copy.t("julian.c_aviso"),
		"c_acompanar": Copy.t("julian.c_acompanar"),
		"c_minuto": Copy.t("julian.c_minuto"),
		"c_comisaria": Copy.t("julian.c_comisaria"),
		"c_gomas": Copy.t("julian.c_gomas"),
		"c_pala": Copy.t("julian.c_pala"),
		"c_juro": Copy.t("julian.c_juro"),
		"c_anios": Copy.t("julian.c_anios"),
		"d_no_hay": Copy.t("julian.d_no_hay"),
		"d_quieto": Copy.t("julian.d_quieto"),
	}


## El índice de una arena por su id. -1 si no existe.
static func indice(id: String) -> int:
	for i in ARENAS.size():
		if ARENAS[i].id == id:
			return i
	return -1


## Los tramos de las cuatro arenas, en orden.
static func tramos() -> Array:
	var lista := []
	for a in ARENAS:
		lista.append(a.tramo)
	return lista


## La zona de la captura: la de tajamar.gd si ya la declara (Tajamar.CAPTURA), si no la de acá.
static func captura(tajamar: Object = null) -> Rect2:
	if tajamar != null and tajamar.get_script() != null:
		var suya = tajamar.get_script().get_script_constant_map().get("CAPTURA")
		if suya is Rect2:
			return suya
	return CAPTURA


## El segundo del guion de una arena en que cae un verbo. -1 si no lo tiene.
static func momento(a: Dictionary, verbo: String) -> float:
	for beat in a.guion:
		if beat[1] == verbo:
			return beat[0]
	return -1.0
