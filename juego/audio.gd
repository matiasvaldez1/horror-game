extends Node
## Generadores de WAV en herramientas/sonidos.mjs, herramientas/sonidos28.py y los sonidos_*.py.
## Keep this node in the same viewport as Nico's camera for positional audio.

var paisaje := preload("res://paisaje.gd").new()
## Pájaros, perros, lechuzas y silencios según la hora, el lugar y el tramo (API en campo_sonoro.gd).
var campo := preload("res://campo_sonoro.gd").new()

## `var` y no `const`, igual que RADIOS: marcador() les suma ids con el juego andando.
var GAIN := {
	"campo_vaca": -14.,
	"campo_oveja": -16.,
	"campo_chancho": -15.,
	"campo_chicharras": -22.,
	"campo_ventilador": -24.,
	"campo_partido": -22.,
	"campo_vajilla": -15.,
	"radio_pampa_parte": -12.,
	# Portada y menús de la 3.0 (herramientas/sonidos_menu.py).
	"portada_entrada": -15.,
	"menu_mover": -25.,
	"menu_elegir": -19.,
	"campo_llamado": -14.,
	"campo_trino": -13.,
	"vidrio": -10.0,
	"chapa": -9.0,
	"madera": -9.0,
	"caja": -7.0,
	"mate": -12.0,
	"fijo": -12.0,
	"cafe": -11.0,
	"surtidor": -9.0,
	"papel": -12.0,
	"alarma": -18.0,
	"clic": -10.0,
	"motor": -8.0,
	"portazo": -6.0,
	"guardar": -17.0,
	"tecla": -16.0,
	"sms": -16.0,
	# El Nokio de Nico (herramientas/sonidos_nokio.py): tonos, vibración y la viborita.
	"nokio_tono": -17.0,
	"nokio_tono2": -17.0,
	"nokio_vibra": -13.0,
	"nokio_tecla": -24.0,
	"nokio_come": -22.0,
	"nokio_choque": -20.0,
	"timbre": -12.0,
	"nudillos": -7.0,
	"aplausos": -4.0,
	"chiflado": -12.0,
	"golpes": -8.0,
	"llenar": -7.5,
	"rotura_vidrio": -6.0,
	"agarrar": -16.0,
	"soltar": -13.0,
	"tirar": -14.0,
	# El facón del padre (manos.gd, facon.gd): sale de la funda, corta y queda clavado en el marco.
	"facon_sacar": -15.0,
	"facon_corte": -12.0,
	"facon_clavar": -8.0,
	"cebar": -11.0,
	"sorbo": -12.0,
	"sorbo_fin": -11.0,
	"yerba": -12.0,
	"sacudir": -12.0,
	"bombilla": -13.0,
	"enjuagar": -10.0,
	"vaciar": -9.0,
	"golpe_tension": -9.0,
	"revelacion": -10.0,
	"latido_rapido": -10.0,
	"respiracion": -8.0,
	"silencio_corte": -11.0,
	"puerta_tension": -4.0,
	"pasos_afuera": -6.0,
	"bolsa": -11.0,
	"tapa": -6.0,
	"gato": -9.0,
	"trapear": -13.0,
	"barrer": -13.0,
	"estante": -10.0,
	"frotar": -15.0,
	"varilla": -11.0,
	"rafaga": -9.0,
	"perro": -10.0,
	"bocina": -9.0,
	"persiana": -8.0,
	"compresor": -13.0,
	# Clima (clima.gd): truenos, viento, silbidos y chapa floja.
	"clima_trueno_cerca0": -2.0,
	"clima_trueno_cerca1": -2.0,
	"clima_trueno_lejos0": -7.0,
	"clima_trueno_lejos1": -7.0,
	"clima_trueno_lejos2": -7.0,
	"clima_viento": -16.0,
	"clima_viento_adentro": -22.0,
	"clima_silbido": -15.0,
	"clima_chapa": -9.0,
	"perro_ladrido0": -5.0,
	"perro_ladrido1": -5.0,
	"perro_ladrido_corto": -9.0,
	"perro_lejos": -13.0,
	"perro_gemido": -13.0,
	"perro_grunido": -9.0,
	"perro_jadeo": -19.0,
	"perro_collar": -21.0,
	"perro_pata0": -22.0,
	"perro_pata1": -22.0,
	"perro_pata2": -22.0,
	"perro_pata3": -22.0,
	"perro_pique": -12.0,
	"perro_sacudida": -13.0,
	# Chiquito (0.7): variantes de ladrido, voces chicas y ruidos de cerca. Igualados por RMS con los de arriba.
	"perro_ladrido2": -5.0,
	"perro_ladrido3": -5.5,
	"perro_ladrido_grave0": -4.0,
	"perro_ladrido_grave1": -4.5,
	"perro_ladrido_juego0": -9.5,
	"perro_ladrido_juego1": -9.5,
	"perro_ladrido_juego2": -10.0,
	"perro_lejos1": -13.0,
	"perro_grunido1": -10.5,
	"perro_gemido1": -14.5,
	"perro_gemido2": -14.5,
	"perro_sacudida1": -13.0,
	"perro_contento0": -16.0,
	"perro_contento1": -16.0,
	"perro_cola0": -12.0,
	"perro_cola1": -12.0,
	"perro_olfateo0": -15.0,
	"perro_olfateo1": -15.0,
	"perro_lamida0": -17.0,
	"perro_lamida1": -17.0,
	"perro_agua": -14.0,
	"perro_suspiro": -15.0,
	"perro_ronquido": -18.0,
	# Pava: hervor a borbotones, chirrido en el anafe y pava seca.
	"pava_borbotones": -12.0,
	"pava_chirrido": -13.0,
	"pava_seca": -15.0,
	# Mostrador: puerta de la heladera y cajón de la caja.
	"mostrador_heladera_abre": -12.0,
	"mostrador_heladera_cierra": -10.0,
	"mostrador_cajon": -9.0,
	# Mate: sorbos por la bombilla y el chupido del mate vacío.
	"mate_sorbo0": -13.0,
	"mate_sorbo1": -13.0,
	"mate_sorbo2": -13.0,
	"mate_sorbo3": -13.0,
	"mate_vacio": -11.0,
	# Utilería (utileria.gd): la cadena del inodoro.
	"int_cadena": -11.0,
	# Inquietud (inquietud.gd): la F-100, la radio con otra voz, el fijo que corta, el ripio, el agua y la bisagra.
	"inq_f100": -9.0,
	"inq_radio_hora": -8.0,
	"inq_timbre_uno": -12.0,
	"inq_ripio": -4.0,
	"inq_agua": -13.0,
	"inq_bisagra": -12.0,
	# Neón de la vidriera (luces.gd): zumbido en bucle y el chisporroteo del tramo que falla.
	"luz_neon": -30.0,
	"luz_chispa": -21.0,
	# Pisadas por superficie (1.0.1), igualadas por RMS con baldosa y piedra (que pisan a -13).
	"paso_charco0": -12.0,
	"paso_charco1": -12.0,
	"paso_charco2": -12.5,
	"paso_charco3": -12.5,
	"paso_pasto0": -13.5,
	"paso_pasto1": -13.5,
	"paso_pasto2": -13.5,
	"paso_pasto3": -13.5,
	"paso_ripio0": -12.5,
	"paso_ripio1": -12.5,
	"paso_ripio2": -11.5,
	"paso_ripio3": -11.0,
	"paso_chapa0": -10.0,
	"paso_chapa1": -10.0,
	"paso_chapa2": -10.0,
	"paso_chapa3": -9.0,
	# Tráfico de la ruta, la heladera que corta y arranca, el Renault en ralentí, el aliento de Nico y los grillos.
	"auto": -15.0,
	"moto": -17.0,
	"freno": -9.0,
	"heladera_arranque": -21.0,
	"heladera_corte": -16.0,
	"sub_ralenti": -24.0,
	"aliento": -31.0,
	"aliento_agitado": -26.0,
	"grillos": -27.0,
	# Paisaje sonoro (campo_sonoro.gd, herramientas/sonidos30.py), igualados por RMS: los pájaros a la par del trino,
	# lo lejano más abajo y la respiración y el murmullo casi en el piso.
	"amb_pajaro0": -22.5,
	"amb_pajaro1": -18.0,
	"amb_pajaro2": -21.5,
	"amb_cotorras": -15.5,
	"amb_camion_lejos": -21.0,
	"amb_campana": -12.0,
	"amb_campana_suelta": -15.5,
	"amb_chicos": -18.5,
	"amb_radio_vecino": -20.0,
	"amb_hojas": -15.0,
	"amb_rama": -10.0,
	"amb_lechuza": -17.5,
	"amb_nacurutu": -22.5,
	"amb_zorro": -16.5,
	"amb_silbido": -28.5,
	"amb_aullido": -24.0,
	"amb_aullido1": -23.0,
	"amb_radio_vecino1": -16.0,
	"amb_cimarrones": -16.0,
	"amb_pasos_ripio": -12.0,
	# Animales del campo (animales.gd, herramientas/sonidos_animales.py).
	"animal_relincho": -15.0,
	"animal_resoplido": -13.0,
	"animal_cascos": -12.0,
	"animal_aleteo": -13.5,
	"animal_gallinas": -17.0,
	"amb_jadeo": -24.0,
	"amb_respiracion": -27.0,
	"amb_murmullo": -28.0,
	# La 4.0 «Ahora no» (herramientas/sonidos40.py), lista cerrada: generador y pilar, linterna, tele, teléfono,
	# los dos celulares polifónicos, el fondo y el tajamar, lo que deja Julián, las trancas y el paredón.
	# Nada pasa de -8 dB de pico: ni golpes de música ni sustos de volumen.
	"generador_tiron": -10.0,
	"generador_marcha": -12.0,
	"generador_ahogo": -11.0,
	"llave_cuchilla": -9.0,
	"linterna_clic": -14.0,
	"linterna_falla": -13.0,
	"linterna_rueda": -8.0,
	"tele_prende": -16.0,
	"tele_estatica": -20.0,
	"tele_cortina": -18.0,
	"casilla_beep": -22.0,
	"linea_muerta": -24.0,
	"portero": -14.0,
	"chicharra": -16.0,
	"respiracion_telefono": -18.0,
	"alarma_cami": -14.0,
	"tono_julian": -14.0,
	"chapoteo": -11.0,
	"pala_tierra": -8.0,
	"escarbar": -13.0,
	"sobre_papel": -10.0,
	"golpe_ventanilla": -7.0,
	"tranquera_pasador": -8.0,
	"alambre": -14.0,
	"candado": -7.0,
	"cadena": -7.0,
	"cerradura_dura": -8.0,
	"vidrio_bajo": -8.0,
	"puerta_cede": -8.0,
	"forcejeo": -12.0,
	"golpe_seco": -11.0,
	"cubiertas_siseo": -11.0,
	"flash_camara": -8.0,
	"sollozo": -18.0,
	"viento_norte": -18.0,
}
## Capas de tensión. Se cruzan entre sí según la etapa.
const TENSION := {"tension_drone": -20.0, "tension_pulso": -17.0, "tension_cuerdas": -18.0}
const MATERIALES := ["lata", "vidrio", "carton", "plastico", "madera"]
var RADIOS := {
	"campo_vaca": 10.,
	"campo_oveja": 7.,
	"campo_chancho": 6.,
	"campo_chicharras": 9.,
	"campo_llamado": 9.,
	"campo_trino": 7.,
	"motor": 11.0,
	"int_cadena": 3.0,
	"portazo": 9.0,
	"timbre": 6.5,
	"golpes": 7.5,
	"nudillos": 7.5,
	"aplausos": 10.0,
	"chiflado": 9.0,
	"llenar": 3.1,
	"pasos_afuera": 10.0,
	"puerta_tension": 10.0,
	"rotura_vidrio": 4.0,
	"tapa": 8.0,
	"facon_clavar": 6.0,
	"gato": 6.0,
	"rafaga": 14.0,
	"perro": 30.0,
	"bocina": 40.0,
	"persiana": 8.0,
	"compresor": 5.0,
	"clima_chapa": 7.0,
	"clima_silbido": 2.2,
	"perro_ladrido0": 14.0,
	"perro_ladrido1": 14.0,
	"perro_ladrido_corto": 8.0,
	"perro_lejos": 45.0,
	"perro_gemido": 4.5,
	"perro_grunido": 3.5,
	"perro_jadeo": 1.6,
	"perro_collar": 1.6,
	"perro_pata0": 1.4,
	"perro_pata1": 1.4,
	"perro_pata2": 1.4,
	"perro_pata3": 1.4,
	"perro_pique": 3.0,
	"perro_sacudida": 3.0,
	"perro_ladrido2": 14.0,
	"perro_ladrido3": 14.0,
	"perro_ladrido_grave0": 16.0,
	"perro_ladrido_grave1": 16.0,
	"perro_ladrido_juego0": 8.0,
	"perro_ladrido_juego1": 8.0,
	"perro_ladrido_juego2": 8.0,
	"perro_lejos1": 45.0,
	"perro_grunido1": 3.5,
	"perro_gemido1": 4.5,
	"perro_gemido2": 4.5,
	"perro_sacudida1": 3.0,
	"perro_contento0": 2.2,
	"perro_contento1": 2.2,
	"perro_cola0": 2.0,
	"perro_cola1": 2.0,
	"perro_olfateo0": 1.5,
	"perro_olfateo1": 1.5,
	"perro_lamida0": 1.2,
	"perro_lamida1": 1.2,
	"perro_agua": 1.6,
	"perro_suspiro": 1.8,
	"perro_ronquido": 1.6,
	# Pava.
	"pava_borbotones": 2.4,
	"pava_chirrido": 2.2,
	"pava_seca": 2.0,
	"mostrador_heladera_abre": 3.0,
	"mostrador_heladera_cierra": 3.5,
	"mostrador_cajon": 2.5,
	"mate_sorbo0": 1.2,
	"mate_sorbo1": 1.2,
	"mate_sorbo2": 1.2,
	"mate_sorbo3": 1.2,
	"mate_vacio": 1.4,
	"inq_f100": 14.0,
	"inq_radio_hora": 3.5,
	"inq_timbre_uno": 6.5,
	"inq_ripio": 6.0,
	"inq_agua": 3.0,
	"inq_bisagra": 4.0,
	# Neón de la vidriera (luces.gd).
	"luz_neon": 1.1,
	"luz_chispa": 2.5,
	"paso_charco0": 2.0,
	"paso_charco1": 2.0,
	"paso_charco2": 2.0,
	"paso_charco3": 2.0,
	"paso_pasto0": 2.0,
	"paso_pasto1": 2.0,
	"paso_pasto2": 2.0,
	"paso_pasto3": 2.0,
	"paso_ripio0": 2.4,
	"paso_ripio1": 2.4,
	"paso_ripio2": 2.4,
	"paso_ripio3": 2.4,
	"paso_chapa0": 2.6,
	"paso_chapa1": 2.6,
	"paso_chapa2": 2.6,
	"paso_chapa3": 2.6,
	"auto": 16.0,
	"moto": 14.0,
	"freno": 25.0,
	"heladera_arranque": 3.6,
	"heladera_corte": 3.6,
	"sub_ralenti": 9.0,
	"amb_pajaro0": 6.0,
	"amb_pajaro1": 6.0,
	"amb_pajaro2": 6.0,
	"amb_cotorras": 10.0,
	"amb_camion_lejos": 40.0,
	"amb_campana": 30.0,
	"amb_campana_suelta": 22.0,
	"amb_chicos": 12.0,
	"amb_radio_vecino": 8.0,
	"amb_hojas": 4.0,
	"amb_rama": 4.0,
	"amb_lechuza": 8.0,
	"amb_nacurutu": 12.0,
	"amb_zorro": 14.0,
	"amb_silbido": 18.0,
	"amb_aullido": 25.0,
	"amb_aullido1": 25.0,
	"amb_radio_vecino1": 8.0,
	"amb_cimarrones": 20.0,
	"amb_pasos_ripio": 5.0,
	"animal_relincho": 14.0,
	"animal_resoplido": 5.0,
	"animal_cascos": 8.0,
	"animal_aleteo": 7.0,
	"animal_gallinas": 5.0,
	"amb_jadeo": 2.0,
	"amb_respiracion": 1.5,
	"amb_murmullo": 2.5,
	# La 4.0 (herramientas/sonidos40.py). Lo que suena en la oreja o en la mano, 1.5; lo que tiene que llegar
	# de un lugar a otro (el vidrio, la puerta, el teléfono en lo oscuro, las cubiertas), de 8 para arriba.
	"generador_tiron": 6.0,
	"generador_marcha": 7.0,
	"generador_ahogo": 6.0,
	"llave_cuchilla": 4.0,
	"linterna_clic": 1.5,
	"linterna_falla": 1.5,
	"linterna_rueda": 4.0,
	"tele_prende": 3.5,
	"tele_estatica": 3.0,
	"tele_cortina": 3.5,
	"casilla_beep": 1.5,
	"linea_muerta": 1.5,
	"portero": 1.5,
	"chicharra": 1.5,
	"respiracion_telefono": 1.5,
	"alarma_cami": 5.0,
	"tono_julian": 9.0,
	"chapoteo": 6.0,
	"pala_tierra": 5.0,
	"escarbar": 5.0,
	"sobre_papel": 2.0,
	"golpe_ventanilla": 7.5,
	"tranquera_pasador": 4.0,
	"alambre": 4.0,
	"candado": 3.5,
	"cadena": 6.0,
	"cerradura_dura": 4.0,
	"vidrio_bajo": 9.0,
	"puerta_cede": 9.0,
	"forcejeo": 3.0,
	"golpe_seco": 4.0,
	"cubiertas_siseo": 8.0,
	"flash_camara": 8.0,
	"sollozo": 2.5,
	"viento_norte": 12.0,
}
## Ids que hoy suenan con el pip marcador (marcador.wav): los pidió un paquete y todavía no tienen sonido.
var marcadores: Array[String] = []


## Registra un id que todavía no existe para que suene el pip marcador, corto y agudo, en vez de callar:
## un sonido que falta se tiene que oír. Con `play_fx(id, pos)` y con `bucle(id, ...)` responde igual que
## cualquier otro. Un id que ya está en GAIN queda como está. `prueba_sonido` falla al cierre si queda alguno.
func marcador(id: String, db := -18.0, radio := 4.0) -> void:
	if GAIN.has(id):
		return
	GAIN[id] = db
	RADIOS[id] = radio
	_samples[id] = _clip("marcador")
	marcadores.append(id)


## Lo que suena según dónde está quien escucha. Las cuatro reverbs viven en serie en el bus Sala, cada una
## con su paso en seco: la de la habitación de Nico se abre y las demás se cierran (y se apagan) en un segundo.
## El shop es vidrio y baldosa; el depósito, chapa con eco metálico; el baño, azulejo corto; afuera, seco.
const SALAS := {
	"shop": {"room_size": .34, "damping": .35, "wet": .1, "predelay_msec": 12.0, "predelay_feedback": .1, "hipass": .2},
	"deposito":
	{"room_size": .55, "damping": .08, "wet": .17, "predelay_msec": 27.0, "predelay_feedback": .38, "hipass": .25},
	"bano":
	{"room_size": .16, "damping": .15, "wet": .15, "predelay_msec": 4.0, "predelay_feedback": .05, "hipass": .3},
	"afuera":
	{"room_size": .6, "damping": .75, "wet": .035, "predelay_msec": 70.0, "predelay_feedback": .0, "hipass": .45},
}
## Qué canales pasan por las salas. El ambiente ya es el espacio: va directo al Master.
const POR_SALA := ["Efectos", "Pasos", "Alertas", "Radio"]
## La gomería suena como el depósito: chapa y cemento.
const SALA_DE := {"gomeria": "deposito"}
## La puerta que da afuera desde cada habitación. El baño no tiene puerta al shop: la suya ('bano') es una salida
## al exterior, así que abrirla no deja entrar la lluvia al depósito.
const SALIDAS := {"shop": "frente", "deposito": "servicio", "bano": "bano"}
## Lo que une dos habitaciones: un vano que no cierra ("") o la puerta que hay que mirar en edificio.puertas.
const UNIONES := {
	"deposito|shop": "",
	"afuera|shop": "frente",
	"afuera|deposito": "servicio",
	"afuera|bano": "bano",
	"afuera|gomeria": ""
}
## Cuánto tapa cada cosa que cruza el rayo entre la fuente y quien escucha (capa 1). Las paredes, todo.
const TAPA := {"vidrio": .45, "madera": .8, "chapa": 1.0}
## Con la fuente tapada del todo: dB menos y corte de agudos del filtro de atenuación.
const TAPADO_DB := 12.0
const TAPADO_HZ := 650.0
## Golpes que nacen en una superficie (la chapa, el vidrio): lo que esté a menos de esto de la fuente es lo que suena.
const GOLPEADOS := ["golpes", "nudillos", "puerta_tension", "clima_chapa"]
## Los que caminan además de Nico. Si personas.gd emite `paso`, se usa esa señal.
const ANDAN := ["mariana", "hombre", "ruben", "sergio", "cliente"]
const ZANCADA := .72
## Tráfico: [peso antes de las 02:00, peso después, velocidad m/s, dB sobre la mezcla de la ruta].
const TRAFICO := {"camion": [3.0, 5.0, 20.0, 0.0], "auto": [5.0, 3.0, 26.0, -1.0], "moto": [2.0, 0.0, 23.0, -2.0]}
## Carriles de la ruta 8: hacia el este (+x) el de la estación, hacia el oeste el de enfrente.
const CARRIL_ESTE := -21.2
const CARRIL_OESTE := -24.8
## Superficies de afuera. Las bocas de los tanques son chapa; la ruta, asfalto con agua; las banquinas, ripio.
const BOCAS := Rect2(5.7, -7.0, 2.2, 1.1)
const PLAYON := Rect2(-18.0, -19.0, 36.0, 30.0)
const RUTA := Vector2(-27.4, -18.6)
const BANQUINAS := Vector2(-29.8, -16.4)
## Etapas en que Nico, quieto cerca de la chapa, contiene la respiración (y se le nota).
const CONTIENE := ["espera", "alarma", "golpes", "entrada", "refugio", "ayuda"]
## Las interrupciones de lo conocido: una vez cada una por partida, en los tiempos lentos.
const HUECOS := ["heladera", "tubos", "radio"]
const HUECO_ETAPAS := ["turno", "descanso", "tareas"]
const CANALES := ["Master", "Ambiente", "Radio", "Efectos", "Pasos", "Alertas"]
## Tope de voces de un solo disparo por canal (golpes, efectos con posición, pisadas, truenos, cuerpo).
## Las fuentes se reusan: antes cada sonido, y cada letra de un diálogo, creaba y liberaba un reproductor.
## Si el canal está lleno se corta la voz que empezó hace más tiempo.
const VOCES := {"Efectos": 14, "Pasos": 6, "Alertas": 4, "Ambiente": 5, "Radio": 2}
const VOCES_2D := {"Efectos": 4, "Ambiente": 3}


func preparar_canales():
	# Las salas van antes que los canales: un bus solo puede mandar a uno de índice menor.
	if AudioServer.get_bus_index("Sala") == -1:
		AudioServer.add_bus(1)
		AudioServer.set_bus_name(1, "Sala")
		AudioServer.set_bus_send(1, "Master")
		for sala in SALAS:
			var r := AudioEffectReverb.new()
			r.dry = 1.0
			r.wet = 0.0
			r.spread = .6
			for k in SALAS[sala]:
				if k != "wet":
					r.set(k, SALAS[sala][k])
			AudioServer.add_bus_effect(1, r)
			AudioServer.set_bus_effect_enabled(1, AudioServer.get_bus_effect_count(1) - 1, false)
	for canal in CANALES:
		if AudioServer.get_bus_index(canal) == -1:
			AudioServer.add_bus()
			var indice := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, canal)
		if canal != "Master":
			AudioServer.set_bus_send(AudioServer.get_bus_index(canal), "Sala" if canal in POR_SALA else "Master")
	# Las voces de los diálogos: pasan por los efectos y se tapan si quien habla está detrás de algo.
	if AudioServer.get_bus_index("Voz") == -1:
		AudioServer.add_bus()
		var voz := AudioServer.bus_count - 1
		AudioServer.set_bus_name(voz, "Voz")
		AudioServer.set_bus_send(voz, "Efectos")
		AudioServer.add_bus_effect(voz, AudioEffectLowPassFilter.new())
		AudioServer.set_bus_effect_enabled(voz, 0, false)
	# Parlantes: un compresor en el Master achica el rango (ver salida()).
	var master := AudioServer.get_bus_index("Master")
	var tiene := false
	for i in AudioServer.get_bus_effect_count(master):
		tiene = tiene or AudioServer.get_bus_effect(master, i) is AudioEffectCompressor
	if not tiene:
		var c := AudioEffectCompressor.new()
		c.threshold = -20.0
		c.ratio = 3.5
		c.gain = 5.0
		c.attack_us = 2000.0
		c.release_ms = 350.0
		AudioServer.add_bus_effect(master, c)
		AudioServer.set_bus_effect_enabled(master, AudioServer.get_bus_effect_count(master) - 1, false)


## Cuántos buses arma preparar_canales(): los canales, la sala y la voz.
func buses() -> int:
	return CANALES.size() + 2


func canal_de(id: String) -> String:
	if id.begins_with("baldosa") or id.begins_with("piedra") or id.begins_with("paso_"):
		return "Pasos"
	# La entrada de la portada baja con la barra de Ambiente, como la lluvia que tiene debajo.
	if id.begins_with("clima_") or id.begins_with("campo_") or id.begins_with("amb_") or id == "portada_entrada":
		return "Ambiente"
	if id.begins_with("radio"):
		return "Radio"
	# Los sorbos van con los efectos: son de Nico, no del ambiente.
	if id.begins_with("mate_"):
		return "Efectos"
	match id:
		"ventana", "lluvia", "heladera", "tubos", "gotera", "camion", "luz_neon":
			return "Ambiente"
		"auto", "moto", "freno", "heladera_arranque", "heladera_corte", "sub_ralenti", "grillos":
			return "Ambiente"
		"pava_hervor", "tension_drone", "tension_pulso", "tension_cuerdas", "zumbido_tenso":
			return "Ambiente"
		"pava_silbido":
			return "Alertas"
		"fijo", "alarma", "sms", "timbre", "aplausos", "chiflado", "nokio_tono", "nokio_tono2", "nokio_vibra":
			return "Alertas"
		_:
			return "Efectos"


var _player: Node3D
var _motor: AudioStreamPlayer3D
var _alarma: AudioStreamPlayer3D
var _timbre: AudioStreamPlayer3D
var _bolsillo := Vector3.ZERO
var _samples: Dictionary = {}
var _inside := true
var puertas: Dictionary = {}
var _abertura := 0.0
var _aislado := 0.0
var _espera := false
var _recorte := 0.0
var compresor: AudioStreamPlayer3D
var canilla: AudioStreamPlayer3D
var _rain: AudioStreamPlayer
var _window: AudioStreamPlayer
## La radio del mostrador (radio.gd): estaciones, volumen y dial.
var radio: Node3D
var _truck: AudioStreamPlayer3D
## El camión de la ruta: arranca y termina más allá de la niebla y del lejano de la cámara
## (lo caminable va de x=-95 a x=150 y afuera se ve hasta 190 m).
const CAMION_DESDE := -300.0
const CAMION_HASTA := 360.0
const CAMION_VEL := 20.0
var _wet_mix := 0.0
var _last_step := -1
var _fin_pisada := {}
var _traffic_wait := 14.0
var _rng := RandomNumberGenerator.new()
var _capas := {}
var _capa_meta := {}
var _tubos: AudioStreamPlayer3D
var _zumbido: AudioStreamPlayer3D
var _tubo_tenso := false
## Lo maneja clima.gd: dB sobre la lluvia de siempre, viento y silbido entre 0 y 1.
var lluvia_db := 0.0
var viento := 0.0
var silbido := 0.0
var _viento: AudioStreamPlayer
var _viento_adentro: AudioStreamPlayer
var _silbidos: Array[AudioStreamPlayer3D] = []
## Canal → fuentes de un solo disparo, de la que sonó hace más tiempo a la última.
var _pool := {}
var _pool_2d := {}
## Las letras de los diálogos: un solo reproductor con polifonía y un azar de tres clips por voz.
var _letra: AudioStreamPlayer
var _letras := {}
## El turno (turno.gd): historia, gente, playa e inquietud. Se busca hacia arriba la primera vez.
var _j
## Habitaciones de turno.gd y la gomería, en XZ. Se leen al armar: turno.gd precarga este script.
var _bano := Rect2()
var _deposito := Rect2()
var _gomeria := Rect2()
var _charcos: Array = []
## La sala que suena ahora y la mezcla (de 0 a 1) de cada reverb.
var sala := "shop"
var _salas := {}
## Fuentes con bucle que se tapan solas mientras suenan: [fuente, dB sin tapar].
var _seguidas: Array = []
var _tapar_t := 0.0
## Lo tapado de la radio y de la voz de cada uno, para no tirar un rayo por letra.
var tapado_radio := 0.0
var _voz_tapada := {}
## 'auriculares' o 'parlantes' (salida()).
var modo_salida := "auriculares"
var _paneo := 1.0
## Pasos de la gente: id → [última posición, metros desde la última pisada].
var _huellas := {}
var _con_senal := false
var pisadas_ajenas := 0
## Tráfico: la clase del que pasa ahora (el camión es el de afueras.gd), su sentido y si frena.
var _auto: AudioStreamPlayer3D
var _auto_tipo := ""
var _auto_sentido := 1.0
var _auto_vel := 0.0
var _luces_auto: Node3D
var _juegos_luces: Array[Node3D] = []
var _frena := false
var _frenando := false
var ultimo_vehiculo := ""
## La heladera: anda y corta en ciclos que se alargan con la madrugada.
var _heladera_t := 30.0
var _heladera_quieta := false
var _heladera_vuelve := -1.0
## El Renault en ralentí mientras Mariana descansa: grave, del otro lado de los vidrios.
var _sub: AudioStreamPlayer3D
var _sub_nivel := 0.0
var _grillos: AudioStreamPlayer
## Nico respira: 0 tranquilo, 1 sin aire. Sube al correr, en el refugio o quieto detrás de la chapa.
var agitacion := 0.0
var _aliento: AudioStreamPlayer
var _jadeo: AudioStreamPlayer
## Huecos de lo conocido: segundos hasta el próximo, los que ya pasaron y lo que dura el de los tubos.
var _hueco_t := 75.0
var huecos: Array[String] = []
var _tubos_mudos := 0.0
var sin_corriente := false
var _tubos_corte := 0.0
## Los sonidos del cuerpo y golpes sin posición que sonaron, en orden (para las pruebas de la música).
var cuerpos: Array[String] = []
var _lotes := {}


## Cada lote escribe en un diccionario privado. El hilo del juego solo lo lee
## cuando el trabajo ya terminó y se ocupa de conectar las fuentes a la escena.
static func _leer_lote(rutas: Array[String], clips: Dictionary):
	for ruta in rutas:
		var clip := ResourceLoader.load(ruta, "AudioStreamWAV") as AudioStreamWAV
		if clip:
			clips[ruta.get_file().get_basename()] = clip


func precargar(carga):
	var pendientes: Array[String] = []
	for archivo in ResourceLoader.list_directory("res://sonidos"):
		if archivo.ends_with(".wav") and not _samples.has(archivo.get_basename()):
			pendientes.append("res://sonidos/" + archivo)
	var total := pendientes.size()
	var cargados := 0
	# Lotes en vez de un trabajo por WAV. Limitar el paralelismo también evita
	# saturar la cola del disco en equipos lentos.
	while not pendientes.is_empty() or not _lotes.is_empty():
		while _lotes.size() < 3 and not pendientes.is_empty():
			var lote := pendientes.slice(0, 24)
			pendientes = pendientes.slice(lote.size())
			var clips := {}
			var tarea := WorkerThreadPool.add_task(_leer_lote.bind(lote, clips))
			_lotes[tarea] = clips
		var antes := cargados
		for tarea in _lotes.keys():
			if WorkerThreadPool.is_task_completed(tarea):
				WorkerThreadPool.wait_for_task_completion(tarea)
				var clips: Dictionary = _lotes[tarea]
				_samples.merge(clips)
				cargados += clips.size()
				_lotes.erase(tarea)
		if not _lotes.is_empty() and antes == cargados:
			await get_tree().process_frame
		else:
			await carga.paso(lerpf(.18, .29, float(cargados) / total))


func _exit_tree():
	# Si se cierra la ventana durante la carga, recoger también los trabajos
	# pendientes antes de descargar los recursos del motor.
	for tarea in _lotes:
		WorkerThreadPool.wait_for_task_completion(tarea)
		_lotes[tarea].clear()
	_lotes.clear()


func _clip(id: String, repeat := false) -> AudioStreamWAV:
	var key := id + "_loop" if repeat else id
	if _samples.has(key):
		return _samples[key]
	var path := "res://sonidos/" + id + ".wav"
	var clip: AudioStreamWAV
	if repeat and _samples.has(id):
		clip = _samples[id]
	elif ResourceLoader.exists(path):
		clip = load(path) as AudioStreamWAV
	else:
		clip = AudioStreamWAV.load_from_file(path)
	if clip == null:
		push_warning("Falta sonido " + path)
		return null
	if repeat:
		# A single notification and a ringing alarm share the same WAV, not the loop flags.
		clip = clip.duplicate()
		clip.loop_begin = 0
		clip.loop_end = roundi(clip.get_length() * clip.mix_rate)
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_samples[key] = clip
	return clip


func _bed(id: String, db: float) -> AudioStreamPlayer:
	var speaker := AudioStreamPlayer.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, true)
	speaker.volume_db = db
	add_child(speaker)
	speaker.play()
	return speaker


func _place(
	id: String, pos: Vector3, db: float, radius: float, repeat := false, autoplay := true
) -> AudioStreamPlayer3D:
	var speaker := AudioStreamPlayer3D.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, repeat)
	speaker.volume_db = db
	speaker.unit_size = radius
	speaker.max_db = db
	speaker.max_distance = maxf(12.0, radius * 6.0)
	speaker.attenuation_filter_cutoff_hz = 6100.0
	speaker.attenuation_filter_db = -12.0
	speaker.panning_strength = _paneo
	add_child(speaker)
	speaker.global_position = pos
	if repeat and autoplay:
		speaker.play()
	return speaker


## Una fuente 3D libre del canal de `id`, ya ubicada y con el clip puesto (sin bucle). La que devuelve
## puede volver a usarse para otro sonido apenas termine: no guardarla para cortarla mucho después.
func _uno(id: String, pos: Vector3, db: float, radius: float) -> AudioStreamPlayer3D:
	var canal := canal_de(id)
	var lista: Array = _pool.get(canal, []).filter(
		func(f): return is_instance_valid(f) and not f.is_queued_for_deletion()
	)
	var speaker: AudioStreamPlayer3D = null
	for f in lista:
		if not f.playing:
			speaker = f
			break
	if speaker == null:
		if lista.size() < VOCES.get(canal, 6):
			speaker = AudioStreamPlayer3D.new()
			speaker.attenuation_filter_cutoff_hz = 6100.0
			speaker.attenuation_filter_db = -12.0
			add_child(speaker)
		else:
			# Lleno: se corta la que sonó hace más tiempo, salvo los microeventos de la hora muerta
			# (pasan una sola vez por partida) si hay otra que cortar.
			speaker = lista[0]
			for f in lista:
				if not f.get_meta("fijo", false):
					speaker = f
					break
			speaker.stop()
	lista.erase(speaker)
	lista.append(speaker)
	_pool[canal] = lista
	speaker.set_meta("fijo", id.begins_with("inq_"))
	speaker.bus = canal
	speaker.stream = _clip(id)
	speaker.volume_db = db
	speaker.unit_size = radius
	speaker.max_db = db
	speaker.max_distance = maxf(12.0, radius * 6.0)
	speaker.pitch_scale = 1.0
	speaker.attenuation_filter_cutoff_hz = 6100.0
	speaker.attenuation_filter_db = -12.0
	speaker.panning_strength = _paneo
	speaker.remove_meta("prioridad")
	speaker.global_position = pos
	return speaker


## Lo mismo sin posición: truenos y sonidos del cuerpo.
func _uno_2d(id: String, canal: String) -> AudioStreamPlayer:
	var lista: Array = _pool_2d.get(canal, []).filter(is_instance_valid)
	var voice: AudioStreamPlayer = null
	for f in lista:
		if not f.playing:
			voice = f
			break
	if voice == null:
		if lista.size() < VOCES_2D.get(canal, 3):
			voice = AudioStreamPlayer.new()
			add_child(voice)
		else:
			voice = lista[0]
			voice.stop()
	lista.erase(voice)
	lista.append(voice)
	_pool_2d[canal] = lista
	voice.bus = canal
	voice.stream = _clip(id)
	voice.pitch_scale = 1.0
	return voice


func build(player: Node3D) -> void:
	_player = player
	player.get_viewport().audio_listener_enable_3d = true
	_window = _bed("ventana", -18.0)
	_rain = _bed("lluvia", -75.0)
	_viento = _bed("clima_viento", -80.0)
	_viento_adentro = _bed("clima_viento_adentro", -80.0)
	# Silbidos en la rejilla del baño y en la puerta de atrás del depósito.
	for punto in [Vector3(11.13, 2.23, -3.75), Vector3(8.3, 2.2, 4.6)]:
		var s := _place("clima_silbido", punto, -80.0, RADIOS.clima_silbido, true)
		s.play(_rng.randf_range(0.0, 10.0))
		_silbidos.append(s)
	compresor = _place("heladera", Vector3(-3.4, 0.7, -3.0), -18.0, 3.6, true)
	_tubos = _place("tubos", Vector3(0, 3.12, 1.8), -26.0, 2.5, true)
	_zumbido = _place("zumbido_tenso", Vector3(0, 3.12, 1.8), -60.0, 2.5, true, false)
	for id in TENSION:
		var capa := _bed(id, -80.0)
		capa.stop()
		_capas[id] = capa
		_capa_meta[id] = 0.0
	canilla = _place("gotera", Vector3(9.54, 0.94, -1.37), -12.0, 1.6, true)
	radio = get_tree().get_first_node_in_group("radio")
	if radio:
		radio.conectar(self)
	# Motor en bucle: la distancia la pone el 3D, que se apaga de a poco lejos de la ruta.
	_truck = _place("camion", Vector3(CAMION_DESDE, 1.3, -23), -14.0, 20.0, true, false)
	_truck.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_truck.max_distance = 0.0
	for quien in ["mariana", "hombre", "ruben", "nico", "diego"]:
		var azar := AudioStreamRandomizer.new()
		azar.random_pitch = 1.05
		azar.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		for i in 3:
			var clip := _clip("voz_" + quien + str(i))
			if clip:
				azar.add_stream(-1, clip)
		if azar.streams_count > 0:
			_letras[quien] = azar
	_letra = AudioStreamPlayer.new()
	_letra.bus = "Efectos"
	_letra.volume_db = -19.0
	_letra.max_polyphony = 3
	add_child(_letra)
	for id in GAIN:
		_clip(id)
	for m in MATERIALES:
		for i in 3:
			_clip("golpe_" + m + str(i))
	for i in range(4):
		_clip("baldosa" + str(i))
		_clip("piedra" + str(i))
	_motor = _place("motor", Vector3.ZERO, GAIN.motor, RADIOS.motor)
	_timbre = _place("timbre", Vector3.ZERO, GAIN.timbre, RADIOS.timbre, true, false)
	_alarma = _place("alarma", Vector3.ZERO, GAIN.alarma, 2.5, true, false)
	# Las habitaciones salen de turno.gd y de gomeria.gd; los charcos grandes, de luces.gd.
	var mapa: Dictionary = load("res://turno.gd").get_script_constant_map()
	_bano = mapa.BANO
	_deposito = mapa.DEPOSITO
	var centro: Vector3 = load("res://gomeria.gd").get_script_constant_map().CENTRO
	_gomeria = Rect2(centro.x - 3.3, centro.z - 2.5, 6.6, 5.0)
	_charcos = load("res://luces.gd").get_script_constant_map().CHARCOS_GRANDES
	for s in [_timbre, _motor, canilla]:
		_seguidas.append([s, s.volume_db])
	for nombre in SALAS:
		_salas[nombre] = 0.0
	_sub = _place("sub_ralenti", Vector3(0, .5, -9), -80.0, RADIOS.sub_ralenti, true, false)
	_sub.attenuation_filter_cutoff_hz = 400.0
	_grillos = _bed("grillos", -80.0)
	_aliento = _bed("aliento", -80.0)
	_jadeo = _bed("aliento_agitado", -80.0)
	_auto = _place("auto", Vector3(CAMION_DESDE, .8, CARRIL_ESTE), -80.0, RADIOS.auto, true, false)
	_auto.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_auto.max_distance = 0.0
	_armar_luces_auto()
	_letra.bus = "Voz"
	_heladera_t = _rng.randf_range(25.0, 45.0)
	# Los primeros golpes de la tormenta, pisadas y objetos no necesitan crear
	# nodos durante la interacción. Las voces extra crecen con el uso hasta su tope.
	for canal in ["Pasos", "Efectos"]:
		_pool[canal] = []
		for i in 2:
			var fuente := AudioStreamPlayer3D.new()
			_pool[canal].append(fuente)
			add_child(fuente)
	campo.montar(self)
	var trueno_inicial := AudioStreamPlayer.new()
	_pool_2d["Ambiente"] = [trueno_inicial]
	add_child(trueno_inicial)


## Luces, carrocerías y motor de cada vehículo comparten posición y visibilidad.
func _armar_luces_auto():
	var g = _juego().get("g") if _juego() else null
	_luces_auto = Node3D.new()
	add_child(_luces_auto)
	_luces_auto.visible = false
	for tipo in ["auto", "moto"]:
		var juego_luces := Node3D.new()
		juego_luces.name = tipo
		_luces_auto.add_child(juego_luces)
		_juegos_luces.append(juego_luces)
	if g == null:
		return
	preload("res://transito.gd").montar(g, _juegos_luces[0], _juegos_luces[1])
	for lado in [-1, 1]:
		g.box(_juegos_luces[0], Vector3(1.9, .68, lado * .58), Vector3(.05, .13, .24), "#fff2c8", false, 3.0)
		g.box(_juegos_luces[0], Vector3(-1.95, .78, lado * .6), Vector3(.05, .1, .2), "#ff2a1a", false, 2.0)
	# La moto: un faro y una luz atrás.
	g.box(_juegos_luces[1], Vector3(1.0, .95, 0), Vector3(.05, .14, .14), "#fff2c8", false, 3.0)
	g.box(_juegos_luces[1], Vector3(-1.0, .8, 0), Vector3(.05, .1, .12), "#ff2a1a", false, 2.0)


func _process(delta: float) -> void:
	if not _rain:
		return
	_revisar_pisadas(delta)
	if _alarma.playing:
		_alarma.global_position = _player.global_position + _bolsillo
	for id in _capas:
		var capa: AudioStreamPlayer = _capas[id]
		var meta: float = _capa_meta[id]
		var actual := db_to_linear(capa.volume_db) if capa.playing else 0.0
		var nuevo := move_toward(actual, meta, delta * 0.35)
		if nuevo <= 0.001:
			if capa.playing:
				capa.stop()
		else:
			if not capa.playing:
				capa.play()
			capa.volume_db = linear_to_db(nuevo)
	var p := _player.global_position
	var minutos := _minutos()
	if _j:
		paisaje.avanzar(self, _j, p, delta)
		campo.avanzar(self, _j, delta)
	_huecos(delta)
	if _zumbido:
		var z := move_toward(db_to_linear(_zumbido.volume_db), db_to_linear(-16.0) if _tubo_tenso else 0.0, delta * 0.2)
		_zumbido.volume_db = linear_to_db(maxf(z, 0.00001))
		if z > 0.001 and not _zumbido.playing:
			_zumbido.play()
		elif z <= 0.001 and _zumbido.playing:
			_zumbido.stop()
		_tubos.volume_db = -26.0 - 30.0 * z / db_to_linear(-16.0) - 60.0 * _tubos_mudos
	# La lluvia entra por los vanos con una transición breve al abrir o cerrar.
	var paso := 0.0
	var donde := habitacion(p)
	if _inside:
		for id in puertas:
			var d: Dictionary = puertas[id]
			# Solo la puerta que da afuera desde donde está Nico: la del baño no abre el depósito a la lluvia.
			if d.abierta and id == _salida(p):
				var distancia := p.distance_to((d.area as Node3D).global_position)
				paso = maxf(paso, 1.0 - smoothstep(1.0, 5.0, distancia))
	var al_fondo := _inside and donde != "shop"
	_abertura = move_toward(_abertura, paso, delta * 1.9)
	_aislado = move_toward(_aislado, 1.0 if al_fondo else 0.0, delta * 1.4)
	var target := .42 * _abertura if _inside else 1.0
	var pared := _aislado * (1.0 - _abertura)
	_recorte = move_toward(_recorte, 1.0 if _espera else 0.0, delta * (.32 if _espera else .8))
	_tubos.volume_db -= 12.0 * _recorte
	compresor.volume_db = -18.0 - 9.0 * _aislado
	_truck.attenuation_filter_cutoff_hz = lerpf(6100, 1200, pared)
	_auto.attenuation_filter_cutoff_hz = _truck.attenuation_filter_cutoff_hz
	_wet_mix = move_toward(_wet_mix, target, delta * 1.45)
	# Medido en la caja: con -14/-18 la lluvia tapaba la radio (8 dB arriba) y las voces (6 dB); con 4 dB menos queda a la par.
	_rain.volume_db = -18.0 - 6.0 * _recorte + lluvia_db + linear_to_db(maxf(0.001, _wet_mix))
	_window.volume_db = (
		-22.0 - 9.0 * _recorte - 5.0 * pared + lluvia_db * 0.8 + linear_to_db(maxf(0.001, 1.0 - _wet_mix))
	)
	# Afuera el viento suena entero; adentro llega grave y tapado por los vidrios. Pasadas las dos amaina.
	var amaina := lerpf(1.0, .6, _madrugada(minutos, 110., 190.))
	_viento.volume_db = GAIN.clima_viento + linear_to_db(maxf(0.0005, viento * amaina * _wet_mix))
	_viento_adentro.volume_db = (
		GAIN.clima_viento_adentro + linear_to_db(maxf(0.0005, viento * amaina * (1.0 - _wet_mix)))
	)
	_viento.pitch_scale = 0.88 + 0.3 * viento
	for s in _silbidos:
		s.volume_db = GAIN.clima_silbido + linear_to_db(maxf(0.0005, silbido))
		s.max_db = s.volume_db
	_noche(delta, minutos)
	_heladera(delta, minutos)
	_salar(delta, donde)
	_respirar(delta)
	_tapar_t -= delta
	if _tapar_t <= 0.0:
		_tapar_t = .12
		var oyente := _oyente()
		for par in _seguidas:
			var f: AudioStreamPlayer3D = par[0]
			if f.playing:
				_tapar(f, par[1], oclusion(f.global_position, oyente))
		if radio:
			tapado_radio = oclusion(radio.global_position + Vector3.UP * .2, oyente)
	_seguir_gente()


# El vehículo y su colisión avanzan al mismo ritmo aunque baje la tasa de dibujo.
func _physics_process(delta: float):
	if not _truck:
		return
	var pared := _aislado * (1.0 - _abertura)
	if _truck.playing:
		var vel := CAMION_VEL
		# El camión que frena: baja de cambio frente a la estación, suelta el aire y vuelve a acelerar.
		if _frena:
			var x := _truck.global_position.x
			vel = lerpf(CAMION_VEL, 8.0, smoothstep(-70.0, -10.0, x) * (1.0 - smoothstep(20.0, 90.0, x)))
			if not _frenando and x > -70.0:
				_frenando = true
				play_fx("freno", _truck.global_position + Vector3(4, 0, 0))
		_truck.global_position.x += vel * delta
		_truck.volume_db = lerpf(-17.0, -11.0, _wet_mix) - 4.0 * pared - 9.0 * _recorte
		_truck.pitch_scale = (
			_doppler(_truck.global_position, Vector3.RIGHT * vel) * lerpf(1.0, .8, (CAMION_VEL - vel) / 12.0)
		)
		if _truck.global_position.x >= CAMION_HASTA:
			_truck.stop()
	else:
		_frena = false
		_frenando = false
	if _auto.playing:
		var dx := _auto_sentido * _auto_vel * delta
		var distancia := (_player.global_position.x - _auto.global_position.x) * _auto_sentido
		var cruce := absf(_player.global_position.z - _auto.global_position.z) < 1.35
		if cruce and distancia > 0.0:
			dx = _auto_sentido * minf(absf(dx), maxf(0.0, distancia - 3.5))
		_auto.global_position.x += dx
		var tipo: Array = TRAFICO[_auto_tipo]
		_auto.volume_db = GAIN[_auto_tipo] + tipo[3] + lerpf(-2.0, 4.0, _wet_mix) - 4.0 * pared - 9.0 * _recorte
		_auto.pitch_scale = _doppler(_auto.global_position, Vector3.RIGHT * _auto_sentido * _auto_vel)
		_luces_auto.global_position = _auto.global_position - Vector3.UP * .8
		var x := _auto.global_position.x
		if (_auto_sentido > 0 and x >= CAMION_HASTA) or (_auto_sentido < 0 and x <= CAMION_DESDE):
			_auto.stop()
			_luces_auto.visible = false
	if _truck.playing or _auto.playing or _espera or campo.callado():
		return
	_traffic_wait -= delta
	if _traffic_wait <= 0.0:
		pasar(_elegir_vehiculo())
		_traffic_wait = espera_trafico(_minutos()) * _rng.randf_range(.6, 1.4)


## Un Doppler simple: más agudo mientras se acerca, más grave cuando se aleja.
func _doppler(pos: Vector3, vel: Vector3) -> float:
	var hacia := (_player.global_position - pos).normalized()
	return 343.0 / (343.0 - vel.dot(hacia))


## Segundos promedio entre un vehículo y el siguiente. A la medianoche la ruta todavía tiene gente; pasadas
## las dos se vacía, y a las tres casi no pasa nadie: un motor a lo lejos se vuelve un acontecimiento.
## La hora muerta termina al amanecer. A las 10:37 ya pasó, aunque 637 > 190.
func _madrugada(minutos: float, inicio: float, fin: float) -> float:
	return smoothstep(inicio, fin, minutos) * (1. - smoothstep(310., 373., minutos))


func espera_trafico(minutos: float) -> float:
	if minutos < 120.0 or minutos >= 373.:
		return 45.0
	return lerpf(110.0, 200.0, smoothstep(120.0, 180.0, minutos))


func _elegir_vehiculo() -> String:
	var tarde := _madrugada(_minutos(), 119., 120.) > .5
	var total := 0.0
	for tipo in TRAFICO:
		total += TRAFICO[tipo][1 if tarde else 0]
	var r := _rng.randf() * total
	for tipo in TRAFICO:
		r -= TRAFICO[tipo][1 if tarde else 0]
		if r <= 0.0:
			return tipo
	return "camion"


## Hace pasar un vehículo. El camión es el de afueras.gd (va por el carril de la estación, hacia el este, y a
## veces frena); el auto y la moto van por cualquiera de las dos manos, con sus luces. Mientras la F-100 de
## inquietud.gd anda por la ruta no pasa nadie; con Nico parado en el asfalto pasa el camión, que lo esquiva.
func pasar(tipo: String):
	ultimo_vehiculo = tipo
	var f100 = _juego().get("inquietud") if _juego() else null
	var ocupada: bool = f100 != null and f100.get("f100_estado") in ["ida", "vuelta", "se_va"]
	var en_ruta := _player.global_position.z < -16.0
	if ocupada:
		return
	if tipo == "camion" or en_ruta or _luces_auto.get_child_count() == 0:
		_frena = _rng.randf() < .3
		_frenando = false
		_truck.global_position.x = CAMION_DESDE
		_truck.play()
		return
	_auto_tipo = tipo
	_auto_sentido = 1.0 if _rng.randf() < .5 else -1.0
	_auto_vel = TRAFICO[tipo][2] * _rng.randf_range(.9, 1.1)
	_auto.stream = _clip(tipo, true)
	_auto.unit_size = RADIOS[tipo]
	_auto.global_position = Vector3(
		CAMION_DESDE if _auto_sentido > 0 else CAMION_HASTA, .8, CARRIL_ESTE if _auto_sentido > 0 else CARRIL_OESTE
	)
	_luces_auto.rotation.y = 0.0 if _auto_sentido > 0 else PI
	_luces_auto.global_position = _auto.global_position - Vector3.UP * .8
	_juegos_luces[0].visible = tipo == "auto"
	_juegos_luces[1].visible = tipo == "moto"
	_luces_auto.visible = true
	_auto.play()


## Trueno sin posición: rodea todo. Adentro llega más bajo.
func trueno(id: String, cerca: bool) -> void:
	if not GAIN.has(id):
		return
	var voice := _uno_2d(id, "Ambiente")
	voice.volume_db = GAIN[id] - 6.0 * (1.0 - _wet_mix) - (0.0 if cerca else 2.0)
	voice.pitch_scale = _rng.randf_range(0.9, 1.05) * (1.0 if _wet_mix > 0.5 else 0.94)
	voice.play()


## Devuelve la fuente, por si hay que cortarla antes de tiempo (el perro que se calla de golpe). Salvo las
## del perro, sale del pool: sirve para retocarla enseguida, no para guardarla. Lo que suena detrás de una
## pared o de una puerta cerrada llega más bajo y sin agudos (oclusion()).
func play_fx(id: String, pos: Vector3, desde := 0.) -> AudioStreamPlayer3D:
	if not GAIN.has(id):
		return null
	if id == "motor":
		seguir_motor(pos)
		_motor.play(desde)
		_tapar(_motor, GAIN.motor, oclusion(pos, _oyente()))
		return null
	# El perro guarda sus voces para contarlas, cortarlas y liberarlas (perro.gd): las suyas no se reusan.
	if id.begins_with("perro_"):
		var propia := _place(id, pos, GAIN[id], RADIOS.get(id, 2.0))
		propia.finished.connect(propia.queue_free)
		_tapar(propia, GAIN[id], oclusion(pos, _oyente()))
		propia.play(desde)
		return propia
	var voice := _uno(id, pos, GAIN[id], RADIOS.get(id, 2.0))
	_tapar(voice, GAIN[id], oclusion(pos, _oyente(), id in GOLPEADOS))
	voice.play(desde)
	return voice


# Golpes de objetos sueltos. La fuerza es el cambio de velocidad en m/s.
func golpe(material: String, pos: Vector3, fuerza: float) -> void:
	# La pelota del perro pica con su propio sonido.
	var id := "perro_pique" if material == "pelota" else "golpe_" + material + str(_rng.randi_range(0, 2))
	var voice := _uno(id, pos, -9.0, 1.6)
	_tapar(voice, -9.0 + linear_to_db(clampf(fuerza / 5.0, 0.06, 1.0)), oclusion(pos, _oyente()))
	voice.pitch_scale = _rng.randf_range(0.9, 1.1)
	voice.play()


# Bucle que acompaña a un objeto que se mueve, como la pava o la canilla.
func bucle(id: String, nodo: Node3D, db: float, radio := 2.0) -> AudioStreamPlayer3D:
	var speaker := AudioStreamPlayer3D.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, true)
	speaker.volume_db = db
	speaker.unit_size = radio
	speaker.max_distance = maxf(12.0, radio * 6.0)
	speaker.panning_strength = _paneo
	nodo.add_child(speaker)
	return speaker


## Quién pone el cuerpo a cada voz de los diálogos (la de Rubén también es la del camionero).
const CUERPOS := {
	"mariana": ["mariana", "vec_peaton", "vec_kiosquera"],
	"hombre": ["hombre"],
	"ruben": ["ruben", "cliente", "vec_barrendero", "vec_lito", "vec_cliente", "vec_banco", "vec_tito", "vec_borracho"],
	"diego": ["sergio", "vec_ciclista", "vec_mecanico"],
	"nico": ["vec_pibe"]
}


# Pip de voz para el texto letra por letra. Si quien habla está detrás de un vidrio o de una pared, llega
# más bajo y tapado; si no se lo ve en ningún lado (el fijo, el celular), suena entero y centrado.
func voz(quien: String) -> void:
	if not _player or not _letras.has(quien):
		return
	# Con polifonía, play() suma una voz sin cortar la anterior; cambiar de quien habla las corta.
	if _letra.stream != _letras[quien]:
		_letra.stream = _letras[quien]
	var oc := voz_tapada(quien)
	_letra.volume_db = -19.0 - 9.0 * oc
	var bus := AudioServer.get_bus_index("Voz")
	if bus >= 0:
		(AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter).cutoff_hz = lerpf(9000.0, 900.0, oc)
		AudioServer.set_bus_effect_enabled(bus, 0, oc > .05)
	_letra.play()


## Lo tapada que llega la voz de `quien` (de 0 a 1). Se recalcula cada cuarto de segundo, no por letra.
func voz_tapada(quien: String) -> float:
	var ahora := Time.get_ticks_msec()
	var guardada: Array = _voz_tapada.get(quien, [-1000, 0.0])
	if ahora - guardada[0] < 250:
		return guardada[1]
	var oc := 0.0
	var j = _juego()
	if j:
		var actores: Dictionary = j.gente.get("_actores")
		# Hay varias personas a la vista con el mismo timbre de voz.
		var cuerpos: Array = CUERPOS.get(quien, [])
		if j.historia.quien in cuerpos:
			cuerpos = [j.historia.quien]
		for id in cuerpos:
			if actores.has(id) and actores[id].raiz.visible:
				oc = oclusion(j.gente.cabeza_global(id), _oyente())
				break
	_voz_tapada[quien] = [ahora, oc]
	return oc


## --- Dónde suena: habitaciones, paredes y puertas ---


func _juego():
	if _j == null:
		var n := get_parent()
		while n and n.get("historia") == null:
			n = n.get_parent()
		_j = n
	return _j


func _minutos() -> float:
	var j = _juego()
	return j.historia.minutos if j else 48.0


func _etapa() -> String:
	var j = _juego()
	return j.historia.etapa if j and j.historia.activo else ""


## Donde está quien escucha: la cámara que dibuja (la de Nico, la de una charla o la de la portada).
func _oyente() -> Vector3:
	var cam := _player.get_viewport().get_camera_3d() if _player else null
	return cam.global_position if cam else _player.global_position + Vector3.UP * 1.6


## shop, deposito, bano, gomeria o afuera. Los rectángulos son los de turno.gd (BANO y DEPOSITO); el pasillo
## que va del shop al depósito cuenta como depósito.
func habitacion(p: Vector3) -> String:
	var q := Vector2(p.x, p.z)
	if _bano.has_point(q):
		return "bano"
	if _deposito.has_point(q) or (p.x >= 5.0 and p.x < 8.55 and p.z > 0.0 and p.z < 5.0):
		return "deposito"
	if absf(p.x) < 5.0 and p.z > -4.0 and p.z < 5.0:
		return "shop"
	if (
		_gomeria.has_point(q)
		or preload("res://casa_nico.gd").PLANTA.has_point(q)
		or preload("res://casa_lito.gd").PLANTA.has_point(q)
	):
		return "gomeria"
	return "afuera"


## La puerta que da afuera desde donde está Nico (SALIDAS), o "" si no hay una.
func _salida(p: Vector3) -> String:
	return SALIDAS.get(habitacion(p), "")


## Cuánto se tapa lo que suena en `fuente` para quien escucha en `oyente`, de 0 (línea directa) a 1. Tira un
## rayo contra la capa 1 y suma lo que cruza (TAPA). En la misma habitación los muebles tapan poco; entre dos
## que se tocan, el vano y la puerta abierta dejan pasar el sonido aunque el rayo dé contra una pared.
## `golpeado`: la fuente es la superficie que suena (la chapa que golpean), no algo detrás de ella.
func oclusion(fuente: Vector3, oyente: Vector3, golpeado := false) -> float:
	var a := habitacion(fuente)
	var b := habitacion(oyente)
	var rayo := _rayo(fuente, oyente, 1.0 if golpeado else .3)
	if a == b:
		return minf(rayo, .3)
	var par := [a, b]
	par.sort()
	var clave := "|".join(PackedStringArray(par))
	if UNIONES.has(clave):
		var puerta: String = UNIONES[clave]
		if puerta == "":
			return minf(rayo, .55)
		if puertas.has(puerta) and puertas[puerta].abierta:
			return minf(rayo, .3)
	return rayo


func _rayo(desde: Vector3, hasta: Vector3, propio: float) -> float:
	if not _player or not _player.is_inside_tree():
		return 0.0
	var espacio := _player.get_world_3d().direct_space_state
	var total := 0.0
	var fuera: Array[RID] = []
	for i in 4:
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1, fuera))
		if r.is_empty():
			break
		fuera.append(r.rid)
		if (r.position as Vector3).distance_to(desde) < propio:
			continue
		total += _cuanto_tapa(r.collider, r.position)
		if total >= 1.0:
			break
	return minf(total, 1.0)


func _cuanto_tapa(cosa: Object, donde: Vector3) -> float:
	var padre = cosa.get_parent() if cosa is Node else null
	for id in puertas:
		if padre == puertas[id].hoja:
			return TAPA.get(puertas[id].tipo, 1.0)
	# La vidriera del frente.
	if absf(donde.z + 4.0) < .35 and absf(donde.x) < 5.0 and donde.y > .7:
		return TAPA.vidrio
	return 1.0


## Baja y oscurece una fuente según lo tapada que está.
func _tapar(f: AudioStreamPlayer3D, db: float, oc: float):
	f.volume_db = db - TAPADO_DB * oc
	f.max_db = f.volume_db
	f.attenuation_filter_cutoff_hz = lerpf(6100.0, TAPADO_HZ, oc)
	f.attenuation_filter_db = lerpf(-12.0, -40.0, oc)


## Cruza las reverbs del bus Sala hacia la habitación de quien escucha.
func _salar(delta: float, _donde: String):
	var aqui := habitacion(_oyente())
	sala = SALA_DE.get(aqui, aqui)
	var bus := AudioServer.get_bus_index("Sala")
	if bus < 0:
		return
	var i := 0
	for nombre in SALAS:
		var antes: float = _salas[nombre]
		var ahora := move_toward(antes, 1.0 if nombre == sala else 0.0, delta * 1.2)
		if ahora != antes or (ahora > 0.0) != AudioServer.is_bus_effect_enabled(bus, i):
			_salas[nombre] = ahora
			(AudioServer.get_bus_effect(bus, i) as AudioEffectReverb).wet = SALAS[nombre].wet * ahora
			AudioServer.set_bus_effect_enabled(bus, i, ahora > 0.0)
		i += 1


## La reverb que suena ahora con más peso, para las pruebas y el panel.
func reverb_de(nombre: String) -> float:
	var bus := AudioServer.get_bus_index("Sala")
	var i: int = SALAS.keys().find(nombre)
	if bus < 0 or i < 0 or not AudioServer.is_bus_effect_enabled(bus, i):
		return 0.0
	return (AudioServer.get_bus_effect(bus, i) as AudioEffectReverb).wet


## --- Pisadas ---


## Lo que hay bajo los pies: baldosa adentro (piedra en la gomería) y, afuera, chapa en las bocas de los
## tanques, charco en los dos grandes y en la ruta mojada, piedra en el playón, ripio en las banquinas y pasto
## o barro en el resto.
func superficie(p: Vector3, adentro: bool) -> String:
	if adentro:
		return "piedra" if habitacion(p) == "gomeria" else "baldosa"
	var q := Vector2(p.x, p.z)
	if BOCAS.has_point(q):
		return "chapa"
	for c in _charcos:
		if (c as Rect2).has_point(q):
			return "charco"
	if p.z > RUTA.x and p.z < RUTA.y:
		return "charco"
	if PLAYON.has_point(q):
		return "piedra"
	if (
		(absf(p.x - 50.) < 3. and p.z > -16.)
		or (p.x > 22. and p.x < 118. and (absf(p.z - 55.) < 3. or absf(p.z - 100.) < 3.))
		or (absf(p.x - 95.) < 3. and p.z > 52. and p.z < 125.)
	):
		return "ripio"
	if p.z > BANQUINAS.x and p.z < BANQUINAS.y:
		return "ripio"
	return "pasto"


func _clip_paso(familia: String, n: int) -> String:
	return familia + str(n) if familia in ["baldosa", "piedra"] else "paso_" + familia + str(n)


# Cada voz se reutiliza. Al reasignarla se reemplaza también su vencimiento,
# así una pisada vieja nunca corta la de otro personaje.
func _sonar_pisada(voz: AudioStreamPlayer3D):
	_fin_pisada[voz] = voz.stream.get_length() / voz.pitch_scale + .12
	voz.play()


func _revisar_pisadas(dt: float):
	if _fin_pisada.is_empty():
		return
	for voz in _fin_pisada.keys():
		if not is_instance_valid(voz) or not voz.playing:
			_fin_pisada.erase(voz)
			continue
		_fin_pisada[voz] -= dt
		if _fin_pisada[voz] <= 0.:
			voz.stop()
			_fin_pisada.erase(voz)


func step(pos: Vector3, inside: bool) -> void:
	_last_step = (_last_step + _rng.randi_range(1, 3)) % 4
	var id := _clip_paso(superficie(pos, inside), _last_step)
	var voice := _uno(id, pos, GAIN.get(id, -13.0), 2.0)
	voice.pitch_scale = _rng.randf_range(0.94, 1.06)
	_sonar_pisada(voice)


## Una pisada de alguien que no es Nico, con su superficie y tapada por lo que haya en el medio. El hombre
## pisa más fuerte: de adentro se lo oye dar la vuelta al edificio.
func pisada(quien: String, pos: Vector3):
	var j = _juego()
	var adentro: bool = j.interior(pos) if j else false
	var id := _clip_paso(superficie(pos, adentro), _rng.randi_range(0, 3))
	var db: float = GAIN.get(id, -13.0) + (3.0 if quien == "hombre" else 0.0)
	pisadas_ajenas += 1
	var voice := _uno(id, pos + Vector3.UP * .05, db, 3.0)
	_tapar(voice, db, oclusion(pos + Vector3.UP * .3, _oyente()))
	voice.pitch_scale = _rng.randf_range(0.92, 1.04)
	_sonar_pisada(voice)


## Sigue a la gente: una pisada cada ZANCADA metros. Si personas.gd emite `paso`, se usa esa señal.
func _seguir_gente():
	var j = _juego()
	if not j or _con_senal or not j.get("gente"):
		return
	var gente = j.gente
	if gente.has_signal("paso"):
		_con_senal = true
		var n := 0
		for sen in gente.get_signal_list():
			if sen.name == "paso":
				n = sen.args.size()
		match n:
			1:
				gente.paso.connect(func(a): _paso_senal([a]))
			2:
				gente.paso.connect(func(a, b): _paso_senal([a, b]))
			_:
				_con_senal = false
		if _con_senal:
			return
	var actores = gente.get("_actores")
	if actores == null:
		return
	for id in ANDAN:
		if not actores.has(id):
			continue
		var raiz: Node3D = actores[id].raiz
		if not raiz.visible:
			_huellas.erase(id)
			continue
		var pos := raiz.global_position
		if not _huellas.has(id):
			_huellas[id] = [pos, 0.0]
			continue
		var h: Array = _huellas[id]
		var d := Vector2(pos.x - h[0].x, pos.z - h[0].z).length()
		h[0] = pos
		# Un salto de lugar (ubicar) no es caminar.
		if d > 1.5:
			h[1] = 0.0
			continue
		h[1] += d
		if h[1] >= ZANCADA:
			h[1] = 0.0
			pisada(id, pos)


func _paso_senal(args: Array):
	var quien := ""
	var pos = null
	for a in args:
		if a is Vector3:
			pos = a
		elif a is String or a is StringName:
			quien = str(a)
	if pos != null:
		pisada(quien, pos)


## --- La madrugada ---


## Lo que cambia con la hora: los grillos se callan (y con la lluvia fuerte casi no se oyen), la radio pasa
## a la trasnoche y el Renault en ralentí crece mientras Mariana descansa y en la hora muerta.
func _noche(delta: float, minutos: float):
	var grillos := 1. - smoothstep(70., 150., minutos) + smoothstep(1130., 1220., minutos)
	grillos *= clampf(1.0 - (lluvia_db + 2.0) / 7.0, .15, 1.0)
	grillos *= (1.0 - _recorte) * lerpf(.18, 1.0, _wet_mix) * campo.calma
	_grillos.volume_db = GAIN.grillos + linear_to_db(maxf(.0005, grillos))
	if radio:
		radio.trasnoche = _madrugada(minutos, 110., 125.)
	_sub_nivel = move_toward(_sub_nivel, _sub_meta(minutos), delta * .06)
	if _sub_nivel > .001:
		var coche: Node3D = _juego().playa.coche
		_sub.global_position = coche.global_position + Vector3.UP * .4
		_sub.volume_db = GAIN.sub_ralenti + linear_to_db(_sub_nivel)
		_sub.max_db = _sub.volume_db
		if not _sub.playing:
			_sub.play(_rng.randf_range(0.0, 6.0))
	elif _sub.playing:
		_sub.stop()


## El Renault queda en marcha mientras ella duerme adentro: apenas un temblor grave que sube en la hora
## muerta. Cuando arranca para irse, el temblor se va con él.
func sub_meta() -> float:
	return _sub_meta(_minutos())


func _sub_meta(minutos: float) -> float:
	var j = _juego()
	if not j or not j.historia.activo:
		return 0.0
	var playa = j.playa
	if playa.moviendo or not playa.coche.visible or playa.get("_estado") != "descanso":
		return 0.0
	match j.historia.etapa:
		"descanso":
			return .7
		"ruben", "envases":
			return .6
		"tareas":
			return lerpf(.6, 1.0, smoothstep(112.0, 124.0, minutos))
		"cierre", "salto", "partida":
			return 1.0
	return 0.0


## La heladera anda y corta. Con la madrugada cada ciclo dura más: los silencios entre uno y otro, también.
func _heladera(delta: float, minutos: float):
	if _heladera_vuelve > 0.0:
		_heladera_vuelve -= delta
		if _heladera_vuelve <= 0.0:
			_heladera_quieta = false
			_arrancar_heladera()
	if _heladera_quieta:
		return
	_heladera_t -= delta
	if _heladera_t > 0.0:
		return
	if compresor.playing:
		_cortar_heladera()
	else:
		_arrancar_heladera()


func _arrancar_heladera():
	var noche := _madrugada(_minutos(), 48., 190.)
	_heladera_t = lerpf(40.0, 90.0, noche) * _rng.randf_range(.8, 1.2)
	if compresor.playing:
		return
	compresor.play()
	play_fx("heladera_arranque", compresor.global_position)


func _cortar_heladera():
	var noche := _madrugada(_minutos(), 48., 190.)
	_heladera_t = lerpf(25.0, 55.0, noche) * _rng.randf_range(.8, 1.2)
	if not compresor.playing:
		return
	compresor.stop()
	play_fx("heladera_corte", compresor.global_position)


## Nico respira siempre, casi sin oírse. Correr lo deja sin aire; en el refugio, o quieto del lado de adentro
## de la chapa en el clímax, contiene el aliento y se le nota. Después se calma solo.
func _respirar(delta: float):
	var j = _juego()
	var activo: bool = j != null and j.historia.activo
	var v := Vector2(_player.velocity.x, _player.velocity.z).length()
	# El diálogo y la lectura suspenden caminar(), pero velocity conserva la última carrera.
	if j and (j.ui.modo != "" or j.lectura != "" or _player.velocidad_bici > 0.):
		v = 0.
	var etapa := _etapa()
	var meta := 0.0
	if etapa == "refugio":
		meta = .5
	elif etapa in CONTIENE and v < .25 and habitacion(_player.global_position) == "deposito":
		var chapa: Vector3 = j.historia.CHAPA
		if Vector2(_player.global_position.x - chapa.x, _player.global_position.z - chapa.z).length() < 3.2:
			meta = .45
	if v > 3.0:
		agitacion = minf(1.0, agitacion + delta * .12)
	elif agitacion < meta:
		agitacion = move_toward(agitacion, meta, delta * .1)
	else:
		agitacion = move_toward(agitacion, meta, delta * (.26 if v < .25 else .16))
	var calma := (1.0 - .75 * smoothstep(.3, .8, agitacion)) if activo else 0.0
	_aliento.volume_db = GAIN.aliento + linear_to_db(maxf(.0005, calma))
	_jadeo.volume_db = (
		GAIN.aliento_agitado + linear_to_db(maxf(.0005, smoothstep(.15, 1.0, agitacion) if activo else 0.0))
	)
	_jadeo.pitch_scale = lerpf(.92, 1.08, agitacion)


## --- Huecos de lo conocido ---


## Temprano, en los tiempos lentos, un sonido de siempre se interrumpe un momento: la heladera corta antes de
## tiempo, los tubos dejan de zumbar, la radio pierde la estación un segundo. Se pueden perder. No compiten con
## inquietud.gd: esperan a que no pase nada, a que el próximo microevento esté lejos y a que nadie hable.
func _huecos(delta: float):
	_tubos_corte = maxf(0.0, _tubos_corte - delta)
	_tubos_mudos = move_toward(_tubos_mudos, 1.0 if sin_corriente or _tubos_corte > 0.0 else 0.0, delta * 6.0)
	if huecos.size() >= HUECOS.size() or _etapa() not in HUECO_ETAPAS:
		return
	_hueco_t -= delta
	if _hueco_t > 0.0:
		return
	var q = _juego().get("inquietud")
	if q and (q.en_curso() or q.espera < 20.0 or q.estimulo()):
		_hueco_t = 6.0
		return
	var quedan: Array = HUECOS.filter(func(x): return x not in huecos)
	quedan.shuffle()
	for tipo in quedan:
		if hueco(tipo):
			break
	_hueco_t = _rng.randf_range(70.0, 120.0)


## Interrumpe `tipo` (heladera, tubos o radio) si se puede. Devuelve si pasó.
func hueco(tipo: String) -> bool:
	match tipo:
		"heladera":
			if not compresor.playing or _heladera_quieta:
				return false
			_cortar_heladera()
			_heladera_t = _rng.randf_range(7.0, 12.0)
		"tubos":
			_tubos_corte = _rng.randf_range(2.2, 3.2)
		"radio":
			var q = _juego().get("inquietud") if _juego() else null
			if not radio or not radio.encendida or (q and q.hechos.has("radio")):
				return false
			radio.perder(1.0)
		_:
			return false
	huecos.append(tipo)
	return true


## --- Salida ---


## 'auriculares': paneo entero y todo el rango. 'parlantes': el paneo se cierra (los parlantes de una notebook
## están a un palmo) y un compresor en el Master levanta lo bajo, para que la respiración y los pasos no se
## pierdan. Lo llama Ajustes.
func salida(modo: String):
	modo_salida = "parlantes" if modo == "parlantes" else "auriculares"
	_paneo = .5 if modo_salida == "parlantes" else 1.0
	for f in get_children():
		if f is AudioStreamPlayer3D:
			f.panning_strength = _paneo
	var master := AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectCompressor:
			AudioServer.set_bus_effect_enabled(master, i, modo_salida == "parlantes")


## Antes de la alarma se alejan los fondos y la heladera corta (se oye el corte: el silencio que deja permite
## oír el lateral). Ni el teléfono ni los pasos pasan por este recorte. En la mañana, y al volver al turno,
## la heladera arranca; en el arqueo (Seguí trabajando) vuelve sola al rato, como si nada.
func escucha(etapa: String):
	_espera = etapa == "espera"
	if _espera:
		_heladera_quieta = true
		_heladera_vuelve = -1.0
		_cortar_heladera()
	elif etapa in ["turno", "planilla"]:
		_heladera_quieta = false
		_heladera_vuelve = -1.0
		_arrancar_heladera()
	elif etapa == "arqueo" and _heladera_quieta:
		_heladera_vuelve = 25.0


## Deja sonando una sola capa de tensión (o ninguna con ""). El cruce dura unos segundos.
func tension(id: String, cuanto := 1.0) -> void:
	for capa in _capa_meta:
		_capa_meta[capa] = db_to_linear(TENSION[capa]) * cuanto if capa == id else 0.0


## La capa de tensión que está sonando o subiendo, o "".
func capa_activa() -> String:
	for capa in _capa_meta:
		if _capa_meta[capa] > 0.0 or (_capas[capa] as AudioStreamPlayer).playing:
			return capa
	return ""


func tubos_tensos(valor: bool) -> void:
	_tubo_tenso = valor


## Sonidos del cuerpo de Nico o golpes de música, sin posición.
func cuerpo(id: String) -> void:
	if not GAIN.has(id):
		return
	var voice := _uno_2d(id, "Efectos")
	voice.volume_db = GAIN[id]
	voice.play()
	cuerpos.append(id)


## La visita lleva el bucle del tránsito bajo el capot hasta frenar, incluso si espera a Nico.
func motor_visita(coche: Node3D, pesado: bool) -> AudioStreamPlayer3D:
	var motor := bucle("camion" if pesado else "auto", coche, -13., RADIOS.motor)
	motor.bus = canal_de("motor")
	motor.position = Vector3(0, .73, -1.24)
	motor.max_db = -11.
	return motor


func acelerar_visita(motor: AudioStreamPlayer3D, velocidad: float, grave: bool):
	var carga := smoothstep(0., 14., velocidad)
	motor.pitch_scale = lerpf(.72, 1.23, carga) * (.86 if grave else 1.0)
	_tapar(motor, lerpf(-16., -11., carga), oclusion(motor.global_position, _oyente()))


func seguir_motor(pos: Vector3) -> void:
	_motor.global_position = pos


func sonar_alarma(pos: Vector3) -> void:
	_bolsillo = pos - _player.global_position
	_alarma.global_position = pos
	if not _alarma.playing:
		_alarma.play()


func silenciar_alarma() -> void:
	_alarma.stop()


func llamada(pos: Vector3) -> void:
	_timbre.global_position = pos
	if not _timbre.playing:
		_timbre.play()
		_tapar(_timbre, GAIN.timbre, oclusion(pos, _oyente()))


func descolgar() -> void:
	_timbre.stop()


func set_inside(inside: bool) -> void:
	_inside = inside


func apagar() -> void:
	for fuente in get_children():
		if fuente is AudioStreamPlayer3D or fuente is AudioStreamPlayer:
			fuente.stop()
	if _luces_auto:
		_luces_auto.visible = false
	set_process(false)
	set_physics_process(false)
