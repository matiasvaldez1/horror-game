extends Node3D
## El relieve de la 4.1 (docs/diseno/RELIEVE-4.1.md): la estación al pie de la sierra. Acá está la FORMA
## del paisaje, que es definitiva; lo plantado sigue en volúmenes y lo visten los paquetes que vienen.
## Todo lo que hoy se pisa o se recorre sigue exactamente llano (LLANO). El relieve nace afuera:
##   enfrente, detrás del alambrado del campo, una lomada cercana y baja, un portezuelo que deja ver la
##     sierra, el cerro del Puesto (el que sobresale) y la loma del este; ninguno tiene cuerpo;
##   al noroeste la Aguada, pelada y tendida, y la quebrada por donde baja el arroyo;
##   al oeste el morro, con la cabeza de piedra en la punta norte, y el abra por donde sale la ruta;
##   en el campo del oeste, lo único nuevo que se pisa: el lomo (hombro, silleta y cabezo, con la barranca
##     de piedra al sur) y la vega del arroyo, una terraza a un metro sobre el lecho.
##
## PARA CONSTRUIR ENCIMA
##   La altura      Relieve.altura(x, z): la única fuente. Cero exacto en LLANO y con el relieve apagado.
##                  Relieve.pie(x, z) es dónde se apoya algo (la malla va HUNDIDO más abajo) y
##                  Relieve.normal(x, z), hacia dónde se inclina. En lo que se pisa, `relieve.suelo(x, z)`
##                  (de instancia) da la altura de la malla, que es lo que toca Nico.
##   Las trazas     CAUCE (el eje del arroyo, de la quebrada al tajamar; a_cauce() da la distancia al eje
##                  suavizado, medio_cauce(z) el medio ancho del agua, medio_lecho(z) el del lecho y
##                  nivel_agua(z) la cota del agua), las huellas (SUBIDA, BAJADA, ORILLA, A_LA_PLAYITA,
##                  AL_RINCON, VUELTA y ENFRENTE; huella(nodos) las devuelve con su altura real) y los
##                  límites (CAMPO, CIERRE_SUR, CIERRE_OESTE).
##   Los sitios     SITIOS: llegada, mirador, hito, silleta, vega, playita, olla, vado, rincon,
##                  alcantarilla, vado_enfrente y playa_enfrente, como (x, z, alto).
##   Lo plantado    MANCHONES dice dónde sí (por especie, con su cantidad y su alto); vedado(p, alto, radio)
##                  y techo(x, z) dicen dónde no (las visuales, la cuña de la fuga, el pasillo del auto gris,
##                  el cruce de doña Irma, las huellas y el agua); pelado(x, z), dónde el monte viejo no sube.
##   La piedra      PIEDRAS: los afloramientos, que van en la misma malla del terreno.
## Con `-- --sin-relieve` vale cero en todos lados y el mundo queda como en la 4.0.3.
## Convención: X crece al este, Z crece al sur (el norte es -Z), alturas en metros sobre el piso de hoy.

## Lo llano: ahí la altura es exactamente cero. La ruta de punta a punta, el campo de enfrente (en tres
## pedazos: todo menos el potrero del cerro, CERRADO), la estación con el pueblo y la laguna, y el fondo
## de la persecución con todo su monte.
const LLANO: Array[Rect2] = [
	Rect2(-320, -34, 700, 22),
	Rect2(-96, -76, 138, 42),
	Rect2(-19.5, -12, 340, 400),
	Rect2(-102, 11.4, 84, 300),
	Rect2(42, -49, 130, 15),
	Rect2(88, -76, 84, 27),
]
## El potrero del cerro: el único pedazo del campo de enfrente que deja de ser llano. Era un lote arado
## (arado_42_-73) entre el corral de los caballos y el potrero del molino; ahora baja hasta ahí el hombro
## del cerro del Puesto. Lo cierra una pirca: no se entra.
const CERRADO := Rect2(42, -76, 46, 27)
## Pendiente máxima con la que el relieve se despega de lo llano (0,75 son 37°) y metros de arranque suave.
## En el filo sur del lomo es una barranca de piedra, más parada.
const TALUD := .75
const TALUD_BARRANCA := 1.15
const TALUD_CERRO := 1.05
const ARRANQUE := 3.0
## Los lomos: la cresta como polilínea de (x, z, alto, medio ancho). El perfil a cada lado es una campana.
const LOMOS := {
	# Enfrente, de oeste a este. La lomada cercana: baja, pelada, a ochenta metros de la caja.
	"loma_cerca":
	[
		Vector4(-68, -93, 1.6, 11),
		Vector4(-58, -88.5, 4.0, 13),
		Vector4(-46, -86.5, 4.8, 13),
		Vector4(-35, -88, 3.9, 12),
		Vector4(-25, -92, 2.0, 11),
		Vector4(-17, -97, 1.0, 10),
	],
	# Detrás del portezuelo, más lejos y más pálida: el segundo plano.
	"loma_atras":
	# La loma del medio: baja y pelada, frente al paño grande de la vidriera. Más baja que la línea de monte
	[Vector4(-34, -114, 3.2, 13), Vector4(-14, -112, 4.0, 13), Vector4(2, -113, 3.4, 12), Vector4(14, -110, 2.4, 10)],
	# que había: ahí la vidriera gana cielo.
	"loma_medio":
	[
		Vector4(8, -99, 1.4, 10),
		Vector4(17, -95, 3.0, 12),
		Vector4(27, -92.5, 3.6, 12),
		Vector4(37, -94, 3.0, 12),
		Vector4(46, -98, 3.2, 12),
	],
	# El cerro del Puesto: el que sobresale, al noreste del playón y adentro del campo (CERRADO): a ochenta
	# metros de los surtidores. Desde la caja queda afuera de la vidriera, a la derecha. La cresta va de
	# oeste a este, atravesada a la mirada de la estación: el hombro, la cumbre y la caída al este.
	"cerro_puesto":
	[
		Vector4(48, -64, 3.0, 9),
		Vector4(54, -66, 8.5, 13),
		Vector4(59, -67.5, 10.0, 14),
		Vector4(63, -68.5, 13.8, 17),
		Vector4(67, -69, 15.0, 19),
		Vector4(72, -70, 12.2, 17),
		Vector4(77, -71.5, 7.5, 14),
		Vector4(82.5, -72.5, 3.0, 10),
	],
	# La cola del cerro: la cresta que se va al norte y se pierde detrás, en otro plano.
	"cerro_cola": [Vector4(68, -78, 10.5, 17), Vector4(72, -90, 7.0, 16), Vector4(79, -103, 4.5, 15)],
	"loma_este":
	[
		Vector4(98, -104, 2.6, 13),
		Vector4(110, -99, 4.4, 15),
		Vector4(124, -97, 5.0, 15),
		Vector4(138, -96, 5.4, 15),
		Vector4(152, -98, 3.8, 14),
		Vector4(166, -95.5, 4.4, 14),
		Vector4(180, -96, 2.4, 13),
	],
	# La Aguada, de sur a norte: la nariz del sur retirada de la ruta, baja; el cuerpo, pelado y tendido.
	"aguada":
	[
		Vector4(-105, -42, 2.0, 9),
		Vector4(-110, -50, 3.0, 13),
		Vector4(-116, -60, 4.6, 17),
		Vector4(-120, -72, 6.8, 20),
		Vector4(-116, -86, 7.8, 20),
		Vector4(-106, -100, 6.0, 18),
		Vector4(-96, -112, 4.4, 16),
		Vector4(-88, -124, 3.4, 14),
	],
	# El collado de la quebrada: une la Aguada con la lomada y hace subir el cauce.
	"collado":
	# El morro, de norte a sur: el espolón del abra, la cabeza de piedra y la cola, que muere antes del
	[Vector4(-78, -83, 0, 14), Vector4(-73, -96, 2.0, 20), Vector4(-67, -110, 3.2, 24), Vector4(-62, -124, 4.0, 24)],
	# tajamar (desde el paredón no tiene que asomar).
	"morro":
	[
		Vector4(-125, -9, 2.2, 11),
		Vector4(-120, -3, 5.5, 15),
		Vector4(-115, 6, 12.0, 19),
		Vector4(-116, 14, 9.0, 17),
		Vector4(-118, 22, 4.0, 13),
		Vector4(-119, 29, 1.2, 9),
	],
	# La peña del bajo: la barranca de piedra de la orilla oeste del arroyo.
	"peña":
	[
		Vector4(-93.6, -12.5, 1.2, 3),
		Vector4(-95.6, -8, 3.2, 4.2),
		Vector4(-96.6, -2, 3.6, 4.5),
		Vector4(-96.6, 4, 3.6, 4.5),
		Vector4(-95.2, 8.5, 3.0, 4.2),
	],
	# El lomo, de este a oeste: la llegada, el hombro, la silleta, el cabezo (el mirador) y la nariz que
	# baja a la vega. La cresta serpentea; al sur cae en barranca.
	"lomo":
	[
		Vector4(-25, 4.6, 0, 7),
		Vector4(-30, 5.0, 1.6, 8),
		Vector4(-36, 5.0, 4.0, 9),
		Vector4(-42, 3.8, 3.9, 9),
		Vector4(-48, 2.0, 3.5, 9),
		Vector4(-54, 2.2, 4.3, 10),
		Vector4(-60, 3.2, 5.5, 11),
		Vector4(-64.5, 3.8, 6.0, 11.5),
		Vector4(-69, 2.8, 5.3, 11),
		Vector4(-73, 1.2, 3.5, 9.5),
		Vector4(-76.5, 0, 1.8, 8),
		Vector4(-79.5, -.8, 1.0, 6),
	],
}
## Cuánto más ancha es cada falda: (a la izquierda, a la derecha) de quien recorre la cresta en el orden
## de la tabla. Lo que no figura es parejo. Así un lado queda tendido y el otro corto.
const LADOS := {
	"loma_cerca": Vector2(2.0, 1.0),
	"loma_atras": Vector2(1.6, 1.0),
	"loma_medio": Vector2(2.0, 1.0),
	"cerro_puesto": Vector2(1.0, 1.0),
	"cerro_cola": Vector2(1.0, 1.2),
	"loma_este": Vector2(2.0, 1.0),
	"aguada": Vector2(1.7, 1.0),
	"morro": Vector2(1.0, 1.7),
	"lomo": Vector2(.8, 1.0),
}
## Cuánto se ondula la altura de cada lomo (fracción del alto): la cresta no es una regla.
const RUGOSO := {
	"loma_cerca": .1,
	"loma_atras": .1,
	"loma_medio": .1,
	"cerro_puesto": .07,
	"cerro_cola": .1,
	"loma_este": .12,
	"aguada": .1,
	"morro": .06
}
## La vega: la terraza del bajo, a esta altura sobre el lecho del arroyo, al oeste de x -79.
const VEGA := 1.0
## El arroyo, de la quebrada al tajamar. Es el eje; el agua y el lecho se abren a los lados.
const CAUCE: Array[Vector2] = [
	# la quebrada
	Vector2(-60, -126),
	Vector2(-64, -112),
	Vector2(-70, -98),
	Vector2(-75, -86),
	Vector2(-78, -77),
	# enfrente: dos meandros sobre el campo llano
	Vector2(-79, -72),
	Vector2(-76, -65),
	Vector2(-70.5, -59),
	Vector2(-69.5, -54),
	Vector2(-74, -48.5),
	Vector2(-81, -44),
	Vector2(-85, -38.5),
	Vector2(-84.5, -33),
	Vector2(-84, -29.4),
	# debajo de la ruta
	Vector2(-84, -17),
	# el bajo: la olla contra la peña, el vado y la barranca de la terraza
	Vector2(-84.2, -12.5),
	Vector2(-86, -9.5),
	Vector2(-88.8, -7),
	Vector2(-90.2, -4.2),
	Vector2(-89.4, -1.2),
	Vector2(-87.6, .6),
	Vector2(-85.6, 2.6),
	Vector2(-84.4, 5.2),
	Vector2(-84.8, 8),
	Vector2(-86, 11.4),
	# el monte del fondo, entre los troncos, hasta la punta oeste del tajamar
	Vector2(-84, 20),
	Vector2(-80, 30),
	Vector2(-77, 38),
	Vector2(-74.5, 45),
	Vector2(-73, 48),
]
## Entre estas dos Z el arroyo pasa por la alcantarilla, debajo de la ruta: ahí no hay agua a la vista.
const ALCANTARILLA := Vector2(-29.4, -17.0)
const ALCANTARILLA_X := -84.0
## El lecho seco (canto rodado) queda a esta altura sobre el fondo; la barranca sube en RAMPA metros y,
## en las playas, en RAMPA_PLAYA.
const LECHO_SECO := .2
const RAMPA := 1.7
const RAMPA_PLAYA := 5.0
## Donde la orilla es tendida y se baja al agua: (x, z, radio).
const PLAYAS: Array[Vector3] = [Vector3(-85.0, -4.0, 5.0), Vector3(-89.6, 3.0, 3.6), Vector3(-87.0, .2, 2.8)]
## El portillo en el alambrado oeste del playón y el mirador: (x, z, alto).
const PORTILLO := Vector3(-18.1, -.5, 0)
const MIRADOR := Vector3(-64.5, 3.8, 5.95)
## El hueco del portillo sobre el alambrado (de qué Z a qué Z).
const PORTILLO_Z := Vector2(-2.0, 1.0)
## Los sitios: (x, z, alto del terreno). Lo que se arma en cada uno es de quien viste los paseos y el arroyo.
const SITIOS := {
	# Diez metros llanos bajo los árboles, pasando el portillo: donde se llega y se deja la bici.
	"llegada": Vector3(-24.5, 1.4, .15),
	# El paso bajo entre el hombro y el cabezo: desde ahí se ve por primera vez el norte entero.
	"silleta": Vector3(-48.5, -.6, 2.95),
	# El cabezo: una repisa de cuatro metros. Se llega desde el noreste y lo último que se abre es el oeste.
	"mirador": MIRADOR,
	# La bocha y el árbol solo que se ven desde los surtidores: marcan que arriba hay un lugar.
	"hito": Vector3(-67.4, 5.2, 5.9),
	# La terraza del arroyo, a un metro sobre el lecho: el lugar para estar.
	"vega": Vector3(-81.5, -.5, 1.0),
	# La playita de rodados de la orilla este, frente a la olla y a la peña.
	"playita": Vector3(-85.2, -4.4, .3),
	# Lo hondo, contra la piedra.
	"olla": Vector3(-90.2, -4.2, 0),
	# El paso de piedras a la orilla oeste.
	"vado": Vector3(-87.6, .6, .05),
	# El rincón de la orilla oeste, entre el agua y la peña.
	"rincon": Vector3(-89.4, 2.8, .3),
	# Las dos cabeceras blancas sobre la ruta: lo que anuncia el arroyo desde el playón.
	"alcantarilla": Vector3(-84, -23.2, 0),
	# Enfrente, sobre el campo llano: el vado y la playa de adentro del meandro.
	"vado_enfrente": Vector3(-76, -65, 0),
	"playa_enfrente": Vector3(-68.2, -56, 0),
}
## Los paseos: (x, z, alto). La huella manda: el terreno se talla al perfil de cada una (TALLADAS).
## La subida rodea el hombro por el norte, pasa por la silleta y llega al cabezo desde el noreste.
const SUBIDA: Array[Vector3] = [
	PORTILLO,
	Vector3(-19.8, -.45, 0),
	Vector3(-23, .8, .1),
	Vector3(-27.5, 2.0, .3),
	Vector3(-31, 2.0, 1.0),
	Vector3(-35, 1.2, 1.9),
	Vector3(-39.5, .4, 2.5),
	Vector3(-44, -.4, 2.8),
	Vector3(-48.5, -.6, 2.95),
	Vector3(-53, -.4, 3.4),
	Vector3(-57, .2, 4.1),
	Vector3(-60.5, 1.4, 4.9),
	Vector3(-63, 2.8, 5.6),
	MIRADOR,
	Vector3(-66.4, 4.2, 5.95),
]
## La bajada da la vuelta a la nariz del lomo, de cara al abra y al morro, y cae en la vega.
const BAJADA: Array[Vector3] = [
	Vector3(-66.4, 4.2, 5.95),
	Vector3(-68.8, 2.4, 5.35),
	Vector3(-71.2, .2, 4.5),
	Vector3(-73.4, -2.0, 3.6),
	Vector3(-75.6, -4.0, 2.8),
	Vector3(-78.2, -4.2, 2.0),
	Vector3(-80.4, -2.8, 1.35),
	Vector3(-81.5, -.5, 1.0),
]
## La vega, de sur a norte, por el borde de la terraza.
const ORILLA: Array[Vector3] = [
	Vector3(-80.6, 7.4, .95),
	Vector3(-81.2, 3.4, 1.0),
	Vector3(-81.5, -.5, 1.0),
	Vector3(-81.2, -5.0, .95),
	Vector3(-80.6, -9.2, .5),
]
## De la vega se baja a la playita, y de la playita, por el vado, al rincón de la otra orilla.
const A_LA_PLAYITA: Array[Vector3] = [
	Vector3(-81.5, -.5, 1.0), Vector3(-82.6, -1.9, .85), Vector3(-83.8, -3.2, .6), Vector3(-85.2, -4.4, .3)
]
const AL_RINCON: Array[Vector3] = [
	Vector3(-85.2, -4.4, .3), Vector3(-86.4, -1.6, .15), Vector3(-87.6, .6, .05), Vector3(-89.4, 2.8, .3)
]
## La vuelta, por el pie de la cara norte, serpenteando a seis u ocho metros del alambrado de la ruta. No
## talla: va sobre el terreno (el alto de estos nodos es nominal; huella() da el real). Nunca a menos de
## veintisiete metros del auto gris.
const VUELTA: Array[Vector3] = [
	Vector3(-80.6, -9.2, .5),
	Vector3(-74, -10.8, .1),
	Vector3(-66, -9.6, .2),
	Vector3(-58, -10.6, .1),
	Vector3(-50, -9.2, .1),
	Vector3(-42, -9.8, 0),
	Vector3(-36, -8, 0),
	Vector3(-31.5, -5, .1),
	Vector3(-28.8, -1.6, .2),
	Vector3(-27.5, 2.0, .3),
]
## El arroyo de enfrente: llano, sobre el piso que ya existe. De la tranquera de la estancia a lo de Irma,
## de ahí a la orilla, por adentro del meandro hasta el vado, y a la boca de la quebrada.
const ENFRENTE: Array[Vector3] = [
	Vector3(-22, -33, 0),
	Vector3(-30, -35, 0),
	Vector3(-50, -33.5, 0),
	Vector3(-64, -34.2, 0),
	Vector3(-72, -38.5, 0),
	Vector3(-74.5, -43.5, 0),
	Vector3(-69.5, -49, 0),
	Vector3(-66.8, -55, 0),
	Vector3(-68.6, -61, 0),
	Vector3(-73.2, -66.4, 0),
	Vector3(-76, -65, 0),
	Vector3(-80.4, -66.5, 0),
	Vector3(-83, -72.6, 0),
]
## Las huellas que tallan el terreno: [nodos, metros a cada lado donde vale su perfil, metros hasta donde
## se funde con la ladera].
const TALLADAS := [
	[SUBIDA, 1.3, 4.2], [BAJADA, 1.3, 4.2], [ORILLA, .9, 2.4], [A_LA_PLAYITA, .9, 2.4], [AL_RINCON, .8, 2.0]
]
const CAJA_HUELLAS := Rect2(-92, -12, 73.5, 21.5)
## El campo del oeste: lo único nuevo que se pisa. Lo cierran el alambrado de la banquina, el del playón
## (con el portillo), la barranca del filo sur, el alambrado del sur y la peña.
const CAMPO := Rect2(-93.5, -16.6, 75.4, 27.6)
## El cierre del sur, de este a oeste: [desde, hasta, qué se ve]. El filo de la barranca no lleva parapeto:
## piedras sueltas y el vacío. La pirca queda sólo en media luna, en el mirador.
const CIERRE_SUR := [
	[Vector2(-18.1, 7.0), Vector2(-30, 7.0), "alambrado"],
	[Vector2(-30, 7.0), Vector2(-33, 7.8), "barranca"],
	[Vector2(-33, 7.8), Vector2(-38, 7.8), "barranca"],
	[Vector2(-38, 7.8), Vector2(-43, 6.6), "barranca"],
	[Vector2(-43, 6.6), Vector2(-48, 5.0), "barranca"],
	[Vector2(-48, 5.0), Vector2(-54, 5.0), "barranca"],
	[Vector2(-54, 5.0), Vector2(-59.5, 6.0), "barranca"],
	[Vector2(-59.5, 6.0), Vector2(-62.5, 6.7), "pirca"],
	[Vector2(-62.5, 6.7), Vector2(-66, 6.8), "pirca"],
	[Vector2(-66, 6.8), Vector2(-69, 6.0), "pirca"],
	[Vector2(-69, 6.0), Vector2(-71.2, 4.6), "pirca"],
	[Vector2(-71.2, 4.6), Vector2(-74.5, 3.6), "barranca"],
	[Vector2(-74.5, 3.6), Vector2(-77, 5.2), "barranca"],
	[Vector2(-77, 5.2), Vector2(-77.5, 8.5), "barranca"],
	[Vector2(-77.5, 8.5), Vector2(-77.5, 10.8), "alambrado"],
	[Vector2(-77.5, 10.8), Vector2(-89.5, 10.8), "alambrado"],
]
## El cierre del oeste: la peña, del otro lado del arroyo.
const CIERRE_OESTE: Array[Vector2] = [
	Vector2(-89.5, 10.8),
	Vector2(-91.6, 8),
	Vector2(-92.8, 4),
	Vector2(-93.3, -1),
	Vector2(-93.3, -5),
	Vector2(-91.8, -9),
	Vector2(-89.2, -12.5),
	Vector2(-87.3, -16.6),
]
## Las visuales que no se negocian: [nombre, desde, hasta]. Nada de lo plantado las corta y el terreno las
## deja pasar (prueba_relieve). La caja y el playón miran al auto gris (acecho.ENFRENTE) y a su fuga.
const AUTO_GRIS := Vector3(-9.0, .7, -26.78)
const OJO_MIRADOR := Vector3(-64.5, 7.55, 3.8)
const VISUALES := [
	["caja → auto gris", Vector3(-.16, 1.6, 3.72), AUTO_GRIS],
	["playón (-9, 2,5) → auto gris", Vector3(-9, 1.6, 2.5), AUTO_GRIS],
	["surtidores → auto gris", Vector3(2, 1.6, -14), AUTO_GRIS],
	["playón → la fuga hasta x -114", Vector3(-9, 1.6, -2), Vector3(-114, .7, -24.8)],
	["playón (-10, -1,8) → la fuga hasta x -159", Vector3(-10, 1.6, -1.8), Vector3(-159, .7, -24.8)],
	["playón (-18, -3,4) → la fuga hasta x -159", Vector3(-18, 1.6, -3.4), Vector3(-159, .7, -24.8)],
	["plano «entrega» → puerta de Irma", Vector3(-8.5, 1.2, -7.5), Vector3(-55.2, 1.0, -35.2)],
	["galería de Irma → playón", Vector3(-56, 1.6, -36), Vector3(-14.5, 1.0, -15.4)],
	["mirador → auto gris", OJO_MIRADOR, AUTO_GRIS],
	["mirador → vidriera del shop", OJO_MIRADOR, Vector3(0, 2.0, -4)],
	["mirador → surtidores", OJO_MIRADOR, Vector3(0, 1.0, -10)],
	["mirador → ruta al oeste", OJO_MIRADOR, Vector3(-114, .7, -24.8)],
	["mirador → ruta al este", OJO_MIRADOR, Vector3(60, .5, -23)],
	["mirador → alcantarilla", OJO_MIRADOR, Vector3(-84, .9, -17.6)],
	["mirador → casa de Irma", OJO_MIRADOR, Vector3(-54, 1.5, -40)],
]
## La cuña de la fuga: desde donde se puede espantar al auto gris (el playón, a menos de 25 m de él) hasta
## la mano por la que se va (z -24,8, hasta x -159). Por debajo de esa mirada no hay terreno ni plantas.
const FUGA_OJO := Vector3(-10, 1.6, -1.8)
const FUGA_FIN := Vector3(-159, .7, -24.8)
## El pasillo del auto gris: de la caja y del playón hacia la banquina de enfrente. Nada nuevo ahí.
const PASILLO_AUTO := Rect2(-17, -33, 14, 15)
## El cruce de doña Irma (rutinas.IRMA_CRUCE) y la boca de la tranquera de la estancia: ni una mata.
const CRUCE_IRMA := Rect2(-25.5, -36, 7, 9)
## Lo plantado, por manchones: monte ralo con claros, no lunares. Cada fila:
##   id, silueta (alamo, sauce, chato, paraiso o mata), zona (norte, oeste, bajo, enfrente, enfrente_o),
##   dónde (una elipse Vector4(x, z, radio x, radio z), una lista de puntos, o "cauce" con `tramo` (de qué Z
##   a qué Z) y `orilla` (a cuántos metros del eje, de tanto a tanto)), cuántos, alto (de, a), ancho por
##   alto (de, a), metros entre uno y otro, y si el tronco frena.
## Las especies que representa cada silueta: alamo (álamo); sauce (sauce criollo); paraiso (paraíso);
## chato (espinillo, tala, molle, chañar, algarrobo, coco) y mata (cortadera, chilca, cardo, pajonal).
const MANCHONES := [
	# Enfrente, al pie de las lomadas, detrás del alambrado: manchones bajos con claros entre uno y otro.
	{
		"id": "pie_oeste",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(-59, -79.4, 4, 2.2),
		"n": 5,
		"alto": Vector2(2.8, 3.8)
	},
	{
		"id": "pie_lomada",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(-31, -79.6, 5, 2.4),
		"n": 5,
		"alto": Vector2(2.8, 3.6)
	},
	{
		"id": "pie_medio",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(25, -79.4, 6, 2.2),
		"n": 5,
		"alto": Vector2(2.6, 3.4)
	},
	{
		"id": "pie_abra",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(49, -79.4, 5, 2.2),
		"n": 5,
		"alto": Vector2(2.6, 3.4)
	},
	# El cerro: monte en la falda del hombro y en la cañada de atrás, del lado que no da a la vidriera.
	{
		"id": "falda_cerro",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(52, -52.6, 5, 2.2),
		"n": 6,
		"alto": Vector2(3, 4.4)
	},
	{
		"id": "cañada_cerro",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(82, -84, 4.5, 7),
		"n": 8,
		"alto": Vector2(3, 4.4)
	},
	{
		"id": "abra_este",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(93, -86, 4.5, 8),
		"n": 9,
		"alto": Vector2(3.2, 4.8)
	},
	{
		"id": "pie_este_a",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(128, -80, 8, 2.8),
		"n": 7,
		"alto": Vector2(3, 4.2)
	},
	{
		"id": "pie_este_b",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(160, -80, 8, 2.8),
		"n": 6,
		"alto": Vector2(3, 4.2)
	},
	# La quebrada: en los flancos, no en el eje. Y el pie de la Aguada, detrás del alambrado del oeste.
	{
		"id": "quebrada_o",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(-89, -85, 5, 7),
		"n": 8,
		"alto": Vector2(3.2, 4.8)
	},
	{
		"id": "quebrada_e",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(-66.5, -84, 3.6, 5.5),
		"n": 5,
		"alto": Vector2(3, 4.2)
	},
	{
		"id": "pie_aguada",
		"silueta": "chato",
		"zona": "norte",
		"donde": Vector4(-99.5, -66, 2.6, 9),
		"n": 8,
		"alto": Vector2(3, 4.4)
	},
	# La galería del arroyo de enfrente: la línea que lo anuncia desde el playón. Los álamos, al norte
	# (lejos de la puerta de Irma en el plano «entrega»); los sauces, hasta la alcantarilla.
	{
		"id": "galeria_alamos",
		"silueta": "alamo",
		"zona": "norte",
		"donde": "cauce",
		"tramo": Vector2(-74, -59),
		"orilla": Vector2(-5.5, -3.2),
		"n": 7,
		"alto": Vector2(7.5, 10),
		"aparte": 2.2,
		"solido": true
	},
	{
		"id": "galeria_sauces",
		"silueta": "sauce",
		"zona": "norte",
		"donde": "cauce",
		"tramo": Vector2(-58, -34),
		"orilla": Vector2(2.6, 4.4),
		"n": 6,
		"alto": Vector2(5, 6.8),
		"aparte": 4.0,
		"solido": true
	},
	{
		"id": "galeria_sauces_o",
		"silueta": "sauce",
		"zona": "norte",
		"donde": "cauce",
		"tramo": Vector2(-52, -34),
		"orilla": Vector2(-4.4, -2.6),
		"n": 4,
		"alto": Vector2(5, 6.5),
		"aparte": 4.0,
		"solido": true
	},
	# Los álamos de la alcantarilla, del lado de enfrente: con los de la peña, del otro lado de la ruta, son
	# las dos puntas altas que marcan desde el playón por dónde cruza el arroyo.
	{
		"id": "alamos_alcantarilla",
		"silueta": "alamo",
		"zona": "norte",
		"donde": [Vector2(-88.6, -33.2), Vector2(-87.4, -36.6), Vector2(-80.6, -33.4), Vector2(-79.8, -37.2)],
		"n": 4,
		"alto": Vector2(8.5, 10.5),
		"solido": true
	},
	{
		"id": "matas_arroyo",
		"silueta": "mata",
		"zona": "enfrente_o",
		"donde": "cauce",
		"tramo": Vector2(-74, -31),
		"orilla": Vector2(-3.4, 3.4),
		"n": 30,
		"alto": Vector2(.6, 1.3),
		"aparte": .9
	},
	# Enfrente, sobre el campo llano y a los costados del pasillo del auto: el montecito detrás de lo de
	# Irma, las talas del rancho, y monte ralo contra el alambrado del fondo.
	{
		"id": "monte_irma",
		"silueta": "chato",
		"zona": "enfrente",
		"donde": Vector4(-56, -63, 5, 10),
		"n": 10,
		"alto": Vector2(3.8, 5.2),
		"solido": true
	},
	# Las talas de la cabecera, al pie del cerro: fuera de la vidriera de la caja (ahí taparían el cielo).
	{
		"id": "talas_cabecera",
		"silueta": "chato",
		"zona": "enfrente",
		"donde": [Vector2(45.2, -48.1), Vector2(50.6, -48.3), Vector2(57.4, -48)],
		"n": 3,
		"alto": Vector2(4.6, 6),
		"solido": true
	},
	{
		"id": "ralo_fondo_b",
		"silueta": "chato",
		"zona": "enfrente",
		"donde": Vector4(126, -74.1, 13, .9),
		"n": 6,
		"alto": Vector2(2.6, 4),
		"solido": true
	},
	# La banquina de enfrente: matas en grupos desiguales, del alambrado para adentro, con huecos.
	{
		"id": "matas_banquina_a",
		"silueta": "mata",
		"zona": "enfrente",
		"donde": Vector4(-43, -33.4, 4.5, 1.1),
		"n": 7,
		"alto": Vector2(.45, .9),
		"aparte": .9
	},
	{
		"id": "matas_banquina_b",
		"silueta": "mata",
		"zona": "enfrente",
		"donde": Vector4(-30.5, -33.6, 2.6, 1.2),
		"n": 4,
		"alto": Vector2(.45, .9),
		"aparte": .9
	},
	{
		"id": "matas_banquina_c",
		"silueta": "mata",
		"zona": "enfrente",
		"donde": Vector4(6.5, -33.5, 3.4, 1.2),
		"n": 6,
		"alto": Vector2(.45, .9),
		"aparte": .9
	},
	{
		"id": "matas_banquina_d",
		"silueta": "mata",
		"zona": "enfrente",
		"donde": Vector4(15, -37, 1.6, 2.4),
		"n": 4,
		"alto": Vector2(.45, .85),
		"aparte": .9
	},
	# El campo del oeste. La llegada: paraísos de seis a siete metros (más altos se ven desde el claro del
	# fondo los días de niebla). Dos junto a la huella; los demás, del otro lado del alambrado, sin cuerpo.
	{
		"id": "llegada",
		"silueta": "paraiso",
		"zona": "oeste",
		"donde": [Vector2(-22.6, 4.9), Vector2(-27.2, 5.6)],
		"n": 2,
		"alto": Vector2(6.2, 7.2),
		"solido": true
	},
	{
		"id": "llegada_sur",
		"silueta": "paraiso",
		"zona": "oeste",
		"donde": [Vector2(-21, 9), Vector2(-25.2, 9.6), Vector2(-29.6, 9.2)],
		"n": 3,
		"alto": Vector2(6, 7.4)
	},
	# El árbol solo del cabezo y dos talas en la falda del hombro, que tapan el final de la huella.
	{
		"id": "hito",
		"silueta": "chato",
		"zona": "oeste",
		"donde": [Vector2(-67.4, 5.2)],
		"n": 1,
		"alto": Vector2(5.2, 5.4),
		"solido": true
	},
	{
		"id": "talas_hombro",
		"silueta": "chato",
		"zona": "oeste",
		"donde": [Vector2(-37.4, 6.6), Vector2(-41.2, 5.2)],
		"n": 2,
		"alto": Vector2(3.8, 4.4),
		"solido": true
	},
	# La cara norte del lomo: tres manchones de espinillos bajos, por debajo de las visuales.
	{
		"id": "cara_norte_a",
		"silueta": "chato",
		"zona": "oeste",
		"donde": Vector4(-43.5, -3.6, 3, 1.6),
		"n": 3,
		"alto": Vector2(1.6, 2.4),
		"aparte": 2.2,
		"solido": true
	},
	{
		"id": "cara_norte_b",
		"silueta": "chato",
		"zona": "oeste",
		"donde": Vector4(-56.5, -5.6, 3, 1.8),
		"n": 3,
		"alto": Vector2(1.6, 2.4),
		"aparte": 2.2,
		"solido": true
	},
	{
		"id": "cara_norte_c",
		"silueta": "chato",
		"zona": "oeste",
		"donde": Vector4(-68.5, -6.8, 2.8, 1.6),
		"n": 3,
		"alto": Vector2(1.6, 2.4),
		"aparte": 2.2,
		"solido": true
	},
	{
		"id": "matas_lomo",
		"silueta": "mata",
		"zona": "bajo",
		"donde": Vector4(-50, -5, 26, 6),
		"n": 26,
		"alto": Vector2(.5, 1.0),
		"aparte": 1.6
	},
	# La vega y el arroyo: el sauce grande de la terraza, los del rincón y los de la barranca; álamos
	# arriba de la peña sólo en las dos puntas, para que en el medio se vea la piedra y la cabeza del morro.
	{
		"id": "sauce_vega",
		"silueta": "sauce",
		"zona": "oeste",
		"donde": [Vector2(-79.4, 5.6)],
		"n": 1,
		"alto": Vector2(7.4, 7.6),
		"solido": true
	},
	{
		"id": "sauces_rincon",
		"silueta": "sauce",
		"zona": "oeste",
		"donde": [Vector2(-91.2, 5.6), Vector2(-90.9, .4)],
		"n": 2,
		"alto": Vector2(5, 6.2),
		"solido": true
	},
	{
		"id": "sauces_barranca",
		"silueta": "sauce",
		"zona": "oeste",
		"donde": [Vector2(-81.9, 9.2), Vector2(-83.4, -10.6)],
		"n": 2,
		"alto": Vector2(5.4, 6.4),
		"solido": true
	},
	{
		"id": "alamos_peña_n",
		"silueta": "alamo",
		"zona": "oeste",
		"donde": [Vector2(-93.4, -12.6), Vector2(-95.6, -10.2), Vector2(-97.2, -7.4)],
		"n": 3,
		"alto": Vector2(8, 10)
	},
	{
		"id": "alamos_peña_s",
		"silueta": "alamo",
		"zona": "oeste",
		"donde": [Vector2(-95.4, 8.2), Vector2(-93.4, 10.2)],
		"n": 2,
		"alto": Vector2(6.6, 7.6)
	},
	{
		"id": "monte_peña",
		"silueta": "chato",
		"zona": "oeste",
		"donde": Vector4(-100.5, 1, 3.2, 8),
		"n": 7,
		"alto": Vector2(3, 4.6)
	},
	{
		"id": "matas_bajo",
		"silueta": "mata",
		"zona": "bajo",
		"donde": "cauce",
		"tramo": Vector2(-11, 10.5),
		"orilla": Vector2(-4.2, 4.6),
		"n": 22,
		"alto": Vector2(.6, 1.2),
		"aparte": .9
	},
]
## Los afloramientos de granito: [x, z, radio del grupo, cuántas bochas, tamaño (de, a)]. Van en la malla
## del terreno (ni una llamada de dibujo más) y, en lo que se pisa, tienen cuerpo.
const PIEDRAS := [
	# el cerro del Puesto: la cabeza, la cara oeste y el hombro
	[66.5, -68, 4.5, 6, Vector2(1.6, 3.0)],
	[59, -65.5, 3.4, 5, Vector2(1.4, 2.6)],
	[55, -61, 2.5, 3, Vector2(1.2, 2.2)],
	[74, -67, 3.0, 3, Vector2(1.4, 2.4)],
	[71, -82, 3, 2, Vector2(1.4, 2.6)],
	[27, -92.5, 2, 2, Vector2(1, 1.8)],
	# las lomadas
	[-46, -86.5, 2.5, 2, Vector2(1.2, 2.2)],
	[-57, -86, 2, 2, Vector2(1, 1.8)],
	[138, -96, 3, 3, Vector2(1.4, 2.8)],
	[166, -95.5, 2.5, 2, Vector2(1.2, 2.2)],
	# la Aguada
	[-117, -84, 4, 4, Vector2(1.6, 3.4)],
	[-118, -70, 3, 2, Vector2(1.4, 2.6)],
	# el morro: la cabeza, la cara que da al bajo y el espolón del abra
	[-115, 6, 4, 6, Vector2(2.4, 5)],
	[-107, 3, 4.5, 5, Vector2(1.8, 3.6)],
	[-120, -3, 3, 2, Vector2(1.4, 2.6)],
	# el lomo: la bocha del hito, el hombro y la cara norte
	[-62.4, 5.6, .1, 1, Vector2(1.9, 2.0)],
	[-36.5, 3.6, 1.2, 2, Vector2(.9, 1.4)],
	[-52, -3.6, 1.6, 2, Vector2(.7, 1.2)],
	[-71.5, -5.6, 1.4, 2, Vector2(.7, 1.2)],
	# la vega
	[-79.2, 8.6, .8, 2, Vector2(.7, 1.1)],
	[-83.6, -6.6, .6, 2, Vector2(.5, .8)],
]
## Los paños de malla: [nombre, zona, metros de grilla en x, en z, si se pisa]. Los que se pisan salen
## enteros y dan la colisión; a los demás no se les emiten los triángulos que caen en lo llano.
const PANOS := [
	["relieve_norte_c", Rect2(-52, -136, 130, 87), 3.0, 3.0, false],
	["relieve_norte_e", Rect2(78, -124, 114, 75), 4.0, 3.0, false],
	["relieve_noroeste", Rect2(-146, -139, 94, 105), 4.0, 3.0, false],
	["relieve_morro", Rect2(-146, -12, 44, 50), 3.0, 3.0, false],
	["relieve_vega", Rect2(-102, -16.6, 25, 28), .5, .5, true],
	["relieve_lomo", Rect2(-77, -16.6, 33, 28), .5, .5, true],
	["relieve_bajo_e", Rect2(-44, -16.6, 26, 28), 1.0, .5, true],
]
## Con la cámara al sur de esta Z lo del norte deja de dibujarse; vuelve al norte de SUR_MUESTRA (los
## mismos números que usa cercania.gd con el interior de la estación).
const SUR_OCULTA := 24.0
const SUR_MUESTRA := 20.0
## La malla va cinco centímetros debajo de la altura: al ras del piso físico de afueras.
const HUNDIDO := .05
## Los tonos de la maqueta: pasto de la falda (más claro y más dorado que el pastizal), piedra, tierra
## pisada, lecho, canto rodado. Lo plantado va en un verde gris, para que se lea como monte y no como arena.
const PASTO := Color(.36, .39, .22)
const PASTO_SECO := Color(.46, .43, .26)
const PIEDRA := Color(.52, .5, .46)
const HUELLA := Color(.56, .48, .36)
const LECHO := Color(.27, .31, .3)
const RODADOS := Color(.6, .58, .51)
const MURO := "#7a776f"
const HORMIGON := "#c9c6ba"
const PALO := "#4f4c47"
const HILO := "#6f7070"
const AGUA := Color("#4c7486")
const CIELO_AGUA := Color("#a9c0cf")
const COPA := Color(.3, .36, .27)
const TRONCO := Color(.24, .22, .2)
## Siluetas de lo plantado: cada especie es un volumen con su alto y su ancho.
const SILUETAS := ["paraiso", "alamo", "sauce", "chato", "mata"]
## Ancho de cada silueta por metro de alto: (de, a).
const ANCHOS := {
	"paraiso": Vector2(.78, .92),
	"alamo": Vector2(.26, .32),
	"sauce": Vector2(.85, 1.0),
	"chato": Vector2(1.0, 1.25),
	"mata": Vector2(1.2, 1.6),
}

## Con --sin-relieve queda apagado: altura() devuelve cero y nadie arma nada.
static var activo := true
static var _tramos: Array = []
static var _huellas: Array = []
static var _eje := PackedVector2Array()
static var _eje_por_z := {}

var j
var af
var azar := RandomNumberGenerator.new()
## Lo que se plantó: [pie, alto, radio, silueta, zona, id del manchón]. Lo leen la prueba y el plano.
var plantados: Array = []
## Las bochas: [centro, tamaño].
var bochas: Array = []
## Metros de pirca, de alambrado nuevo y de agua a la vista.
var metros := {"pirca": 0.0, "alambrado": 0.0, "agua": 0.0}
var paños := {}
var triangulos := 0
var _grillas := {}
var _plantas := {}
var _troncos: Array = []
var _mallas_plantas: Array[MultiMeshInstance3D] = []
var _sector_bajo: Node3D
var _sector_enfrente: Node3D
var _cuerpo: StaticBody3D
## Las paredes invisibles de los límites, en un cuerpo aparte: frenan pero no tapan (inquietud.a_la_vista).
var paredes: StaticBody3D
var _mat_plantas: StandardMaterial3D
## Lo del norte (las lomadas, el cerro, la Aguada, lo de enfrente): desde el fondo queda a más de cien
## metros y detrás del monte y de la estación. Con la cámara al sur de SUR_OCULTA no se dibuja.
var _norte := Node3D.new()
var _t := 0.0
var _mat_agua: ShaderMaterial

# --- La altura ---


static func _preparar() -> void:
	for nombre in LOMOS:
		var cresta: Array = LOMOS[nombre]
		var lados: Vector2 = LADOS.get(nombre, Vector2.ONE)
		for i in cresta.size() - 1:
			var a: Vector4 = cresta[i]
			var b: Vector4 = cresta[i + 1]
			var medio := maxf(a.w, b.w) * maxf(lados.x, lados.y)
			var caja := Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(a.x - b.x), absf(a.y - b.y)).grow(medio)
			_tramos.append([a, b, caja, lados, RUGOSO.get(nombre, 0.0)])
	for tallada in TALLADAS:
		var nodos: Array = tallada[0]
		for i in nodos.size() - 1:
			_huellas.append([nodos[i], nodos[i + 1], tallada[1], tallada[2]])
	# El eje del arroyo, suavizado: de ahí salen el agua, el lecho y la barranca. Por cada metro de Z, los
	# tramos que pueden quedar a menos de diez metros.
	_eje = _suave(CAUCE, 1.0)
	for i in _eje.size() - 1:
		var desde := floori(minf(_eje[i].y, _eje[i + 1].y) - 10.0)
		var hasta := floori(maxf(_eje[i].y, _eje[i + 1].y) + 10.0)
		for z in range(desde, hasta + 1):
			if not _eje_por_z.has(z):
				_eje_por_z[z] = PackedInt32Array()
			_eje_por_z[z].append(i)


## Distancia del punto al tramo a-b (en el plano) y por dónde cae (0 en a, 1 en b).
static func _a_tramo(x: float, z: float, ax: float, az: float, bx: float, bz: float) -> Vector2:
	var vx := bx - ax
	var vz := bz - az
	var t := clampf(((x - ax) * vx + (z - az) * vz) / (vx * vx + vz * vz), 0.0, 1.0)
	return Vector2(Vector2(x - ax - vx * t, z - az - vz * t).length(), t)


## Distancia a una polilínea de Vector2 o de Vector3 (x, z, alto).
static func a_linea(x: float, z: float, puntos: Array) -> float:
	var d := INF
	for i in puntos.size() - 1:
		d = minf(d, _a_tramo(x, z, puntos[i].x, puntos[i].y, puntos[i + 1].x, puntos[i + 1].y).x)
	return d


## Metros hasta el eje del arroyo (el suavizado, que es por donde va el agua). Más de diez metros, INF.
static func a_cauce(x: float, z: float) -> float:
	if x > -50.0 or x < -102.0:
		return INF
	if _tramos.is_empty():
		_preparar()
	var d := INF
	for i in _eje_por_z.get(floori(z), PackedInt32Array()):
		d = minf(d, _a_tramo(x, z, _eje[i].x, _eje[i].y, _eje[i + 1].x, _eje[i + 1].y).x)
	return d


## Metros hasta lo llano (cero adentro).
static func a_lo_llano(x: float, z: float) -> float:
	var d := INF
	for r in LLANO:
		var dx := maxf(maxf(r.position.x - x, x - r.end.x), 0.0)
		var dz := maxf(maxf(r.position.y - z, z - r.end.y), 0.0)
		if dx == 0.0 and dz == 0.0:
			return 0.0
		d = minf(d, sqrt(dx * dx + dz * dz))
	return d


static func _campana(u: float) -> float:
	u = absf(u)
	return (1.0 - u * u) * (1.0 - u * u) if u < 1.0 else 0.0


static func _minimo_suave(a: float, b: float, k := 1.0) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k / 4.0


## Una ondulación suave y fija, de -1 a 1: la que saca la regla de las crestas y varía el pasto.
static func ondas(x: float, z: float) -> float:
	return sin(x * .19 + .7) * cos(z * .23 - 1.1) * .6 + sin(x * .41 - z * .37 + 2.0) * .4


static func _forma(x: float, z: float) -> float:
	var h := 0.0
	var q := Vector2(x, z)
	for tramo in _tramos:
		if not (tramo[2] as Rect2).has_point(q):
			continue
		var a: Vector4 = tramo[0]
		var b: Vector4 = tramo[1]
		var dt := _a_tramo(x, z, a.x, a.y, b.x, b.y)
		var lados: Vector2 = tramo[3]
		var ancho := lerpf(a.w, b.w, dt.y)
		if lados.x != lados.y and dt.x > .001:
			# De qué lado de la cresta cae: -1 a la izquierda, 1 a la derecha, y de a poco en las puntas.
			var vx := b.x - a.x
			var vz := b.y - a.y
			var wx := x - (a.x + vx * dt.y)
			var wz := z - (a.y + vz * dt.y)
			var seno := (vx * wz - vz * wx) / (sqrt(vx * vx + vz * vz) * dt.x)
			ancho *= lerpf(lados.x, lados.y, .5 + .5 * seno)
		var alto := lerpf(a.z, b.z, dt.y)
		if tramo[4] > 0.0:
			alto *= 1.0 + tramo[4] * ondas(x, z)
		h = maxf(h, alto * _campana(dt.x / ancho))
	# La vega: la terraza del bajo, a un metro sobre el lecho.
	if x < -73.0 and x > -100.0 and z > -13.0 and z < 12.5:
		h = maxf(h, VEGA * (1.0 - smoothstep(-79.0, -74.5, x)))
	return h


## El talud con que el terreno puede despegarse de lo llano en el punto.
static func _talud(x: float, z: float) -> float:
	if x > CERRADO.position.x and x < CERRADO.end.x and z < CERRADO.end.y:
		return lerpf(TALUD, TALUD_CERRO, smoothstep(-84.0, -77.0, z))
	if z < 0.0 or x > -22.0 or x < -82.0:
		return TALUD
	return lerpf(
		TALUD, TALUD_BARRANCA, smoothstep(0.0, 3.0, z) * smoothstep(-22.0, -26.0, x) * smoothstep(-82.0, -78.0, x)
	)


## La altura sin tallar: los lomos y la vega, recortados contra lo llano. Sin huellas y sin arroyo.
static func _en_bruto(x: float, z: float, llano: float) -> float:
	return maxf(0.0, _minimo_suave(_forma(x, z), _talud(x, z) * llano * llano / (llano + ARRANQUE)))


## Lo que el arroyo le hace al terreno de altura `h` en el punto: en la quebrada, una muesca; en el bajo,
## el lecho al fondo, el canto rodado apenas arriba y la barranca (o la playa) hasta la terraza.
static func _con_arroyo(x: float, z: float, h: float) -> float:
	var d := a_cauce(x, z)
	if d > 12.0:
		return h
	if z < -76.0:
		return h * (.72 + .28 * smoothstep(1.5, 9.0, d))
	var agua := medio_cauce(z)
	var lecho := medio_lecho(z)
	var rampa := RAMPA
	for playa in PLAYAS:
		var lejos := Vector2(x - playa.x, z - playa.y).length()
		rampa = lerpf(rampa, RAMPA_PLAYA, 1.0 - smoothstep(playa.z * .55, playa.z, lejos))
	var seco := minf(h, LECHO_SECO * smoothstep(agua, agua + .7, d))
	return seco + (h - seco) * smoothstep(lecho, lecho + rampa, d)


## La altura del terreno en metros. Cero exacto en LLANO y con el relieve apagado.
static func altura(x: float, z: float) -> float:
	if not activo:
		return 0.0
	var llano := a_lo_llano(x, z)
	if llano <= 0.0:
		return 0.0
	if _tramos.is_empty():
		_preparar()
	var h := _en_bruto(x, z, llano)
	# La huella manda: cerca de su eje vale su perfil, y se funde con la ladera a los costados.
	if CAJA_HUELLAS.has_point(Vector2(x, z)):
		var peso := 0.0
		var perfil := h
		var cerca := INF
		for tramo in _huellas:
			var a: Vector3 = tramo[0]
			var b: Vector3 = tramo[1]
			var dt := _a_tramo(x, z, a.x, a.y, b.x, b.y)
			# Manda el tramo más cercano: así el perfil no pega saltos al pasar de un tramo al otro.
			if dt.x < tramo[3] and dt.x < cerca:
				cerca = dt.x
				peso = 1.0 - smoothstep(tramo[2], tramo[3], dt.x)
				perfil = lerpf(a.z, b.z, dt.y)
		h += (perfil - h) * peso
	if h > 0.0 and x < -55.0 and x > -100.0:
		h = _con_arroyo(x, z, h)
	return h


## Dónde se apoya algo: la altura menos lo que se hunde la malla.
static func pie(x: float, z: float) -> Vector3:
	return Vector3(x, altura(x, z) - HUNDIDO, z)


static func normal(x: float, z: float, e := .5) -> Vector3:
	var gx := (altura(x + e, z) - altura(x - e, z)) / (2.0 * e)
	var gz := (altura(x, z + e) - altura(x, z - e)) / (2.0 * e)
	return Vector3(-gx, 1.0, -gz).normalized()


## Grados de pendiente del terreno en el punto.
static func pendiente(x: float, z: float) -> float:
	return rad_to_deg(acos(clampf(normal(x, z).y, -1.0, 1.0)))


## Una huella con la altura real del terreno en cada nodo: (x, alto, z), lista para usar en el mundo.
static func huella(nodos: Array) -> PackedVector3Array:
	var salida := PackedVector3Array()
	for n: Vector3 in nodos:
		salida.append(Vector3(n.x, altura(n.x, n.y), n.y))
	return salida


## Medio ancho del agua en cada punto del cauce: la quebrada, enfrente, el bajo (angosta, ancha en la
## olla y playa en el vado) y el monte.
static func medio_cauce(z: float) -> float:
	if z < -75.0:
		return .6
	if z < ALCANTARILLA.x:
		return 1.0
	if z < 11.4:
		var olla := 1.0 - smoothstep(1.2, 3.6, absf(z + 4.4))
		var vado := 1.0 - smoothstep(.6, 2.0, absf(z - .6))
		return .8 + 1.5 * olla + .7 * vado
	return 1.0


## Medio ancho del lecho (el agua más el canto rodado que queda a la vista).
static func medio_lecho(z: float) -> float:
	if z < ALCANTARILLA.y or z > 11.4:
		return medio_cauce(z) + .4
	return medio_cauce(z) + 1.3


## La cota del agua: en el bajo, cinco centímetros sobre el fondo del lecho; en el monte, la del tajamar.
static func nivel_agua(z: float) -> float:
	if z < ALCANTARILLA.x:
		return .03
	return lerpf(.05, -.03, smoothstep(8.5, 11.4, z))


## El punto cae en el cauce del arroyo, con `medio_ancho` metros a cada lado del eje.
static func en_cauce(p: Vector3, medio_ancho := 2.5) -> bool:
	if not activo:
		return false
	return a_cauce(p.x, p.z) < medio_ancho


## El punto está en el agua del arroyo (en el plano): no debajo de la ruta.
static func en_agua(p: Vector3) -> bool:
	if p.z > ALCANTARILLA.x and p.z < ALCANTARILLA.y:
		return false
	return en_cauce(p, medio_cauce(p.z))


## Lo que queda de la velocidad de Nico con el agua a los tobillos: el arroyo se vadea, despacio.
static func frenar(pos: Vector3, v: Vector3) -> Vector3:
	if not en_agua(pos):
		return v
	var plano := Vector2(v.x, v.z).limit_length(1.2)
	return Vector3(plano.x, v.y, plano.y)


## La altura de la mirada de la fuga sobre el punto (INF fuera de la cuña): desde el playón, a menos de
## 25 m del auto gris, hasta la mano por la que se va.
static func techo_fuga(x: float, z: float) -> float:
	if x > -18.1 or x < FUGA_FIN.x or z < FUGA_FIN.z or z > FUGA_OJO.z:
		return INF
	# El borde sur de la cuña es la recta del ojo más al sur al final de la fuga.
	var borde := lerpf(FUGA_OJO.z, FUGA_FIN.z, (FUGA_OJO.x - x) / (FUGA_OJO.x - FUGA_FIN.x))
	if z > borde:
		return INF
	return lerpf(FUGA_OJO.y, FUGA_FIN.y, (FUGA_OJO.z - z) / (FUGA_OJO.z - FUGA_FIN.z))


## Hasta qué altura (absoluta) puede llegar algo de `radio` metros plantado en el punto sin cortar una
## visual ni asomar en la cuña de la fuga. INF donde nada lo limita.
static func techo(x: float, z: float, radio := .6) -> float:
	var tope := techo_fuga(x, z)
	for visual in VISUALES:
		var a: Vector3 = visual[1]
		var b: Vector3 = visual[2]
		var dt := _a_tramo(x, z, a.x, a.z, b.x, b.z)
		if dt.x < radio + .6:
			tope = minf(tope, lerpf(a.y, b.y, dt.y))
	return tope


## Dónde no se planta nada de `alto` metros y `radio` de copa: corta una visual o la fuga, cae en el
## pasillo del auto gris o en el cruce de doña Irma, pisa una huella o queda en el agua.
static func vedado(p: Vector2, alto: float, radio := .6) -> String:
	if PASILLO_AUTO.has_point(p):
		return "el pasillo del auto gris"
	if CRUCE_IRMA.has_point(p):
		return "el cruce de doña Irma"
	if altura(p.x, p.y) + alto > techo(p.x, p.y, radio) - .4:
		return "una visual"
	if a_cauce(p.x, p.y) < medio_cauce(p.y) + .15 and not (p.y > ALCANTARILLA.x and p.y < ALCANTARILLA.y):
		return "el agua"
	for paseo in [SUBIDA, BAJADA, ORILLA, A_LA_PLAYITA, AL_RINCON, VUELTA, ENFRENTE]:
		if a_linea(p.x, p.y, paseo) < 1.1 + minf(radio, .6):
			return "una huella"
	return ""


## Cuánto monte hay en el punto, de 0 a 1: adentro de un manchón de árboles vale uno.
static func monte(x: float, z: float) -> float:
	var m := 0.0
	for fila in MANCHONES:
		if fila.silueta == "mata" or not fila.donde is Vector4:
			continue
		var e: Vector4 = fila.donde
		var u := Vector2((x - e.x) / (e.z + 2.0), (z - e.y) / (e.w + 2.0)).length()
		m = maxf(m, 1.0 - smoothstep(.8, 1.0, u))
	return m


## Ahí el monte viejo no sube: las crestas y las faldas van peladas (pajonal y piedra) y los árboles se
## juntan al pie, en las cañadas y en los manchones.
static func pelado(x: float, z: float) -> bool:
	return activo and altura(x, z) > .7 and monte(x, z) < .5


## Ahí no crece el pasto de afueras: el agua, el lecho, las huellas de los paseos nuevos, y donde una
## mata de un metro cortaría una de las visuales que no se negocian.
static func sin_pasto(q: Vector2) -> bool:
	if not activo or q.x > -17.0 or q.x < -102.0:
		return false
	if a_cauce(q.x, q.y) < medio_lecho(q.y) + .2:
		return true
	if not CAMPO.has_point(q):
		return false
	for paseo in [SUBIDA, BAJADA, ORILLA, A_LA_PLAYITA, AL_RINCON, VUELTA]:
		if a_linea(q.x, q.y, paseo) < 1.0:
			return true
	var punta := altura(q.x, q.y) + 1.1
	if punta < 1.2:
		return false
	return punta > techo(q.x, q.y, .2) - .15


## Los hilos del alambrado del playón en `x`, de qué Z a qué Z: el del oeste se abre en el portillo.
static func hilos(x: float) -> Array:
	if not activo or x > 0.0:
		return [Vector2(-17, 10)]
	return [Vector2(-17, PORTILLO_Z.x), Vector2(PORTILLO_Z.y, 10)]


## Qué corta la visual de `a` a `b`: el terreno, con `despeje` metros de luz. Devuelve el despeje mínimo.
static func despeje(a: Vector3, b: Vector3, pasos := 400) -> float:
	var peor := INF
	for k in range(1, pasos):
		var p := a.lerp(b, float(k) / pasos)
		peor = minf(peor, p.y - altura(p.x, p.z))
	return peor


# --- El armado ---


func montar(afueras) -> void:
	af = afueras
	j = af.j
	name = "relieve"
	if not activo:
		return
	azar.seed = 4101
	_norte.name = "relieve_norte"
	add_child(_norte)
	_sector_bajo = j.cercania.sector("bajo", Rect2(-96, -17, 78, 29), 55.0)
	_sector_enfrente = j.cercania.sector("arroyo_enfrente", Rect2(-94, -76, 30, 48), 60.0)
	_cuerpo = StaticBody3D.new()
	_cuerpo.name = "relieve_piso"
	_sector_bajo.add_child(_cuerpo)
	paredes = StaticBody3D.new()
	paredes.name = "relieve_paredes"
	_sector_bajo.add_child(paredes)
	_recortar_lote("arado_-93_-13")
	_recortar_lote("maiz_-56_-12")
	# El lote arado del potrero del cerro: ahí ahora está el cerro. El nodo queda, vacío (afueras sigue
	# sin sembrar pasto en su rectángulo, y quien lo busca por nombre lo encuentra).
	var lote: MeshInstance3D = af.get_node_or_null("arado_42_-73")
	if lote:
		lote.mesh = ArrayMesh.new()
	_armar_paños()
	_armar_arroyo()
	_alcantarilla()
	_cierres()
	_portillo()
	_trazo_enfrente()
	_plantar_todo()
	_pircas_sueltas()
	_miradores()


## Los dos lotes del campo del oeste quedan debajo del lomo: se les saca lo que cae al norte del monte del
## fondo (z 11,4). Lo que tienen debajo de los talas queda como estaba.
func _recortar_lote(nombre: String) -> void:
	var lote: MeshInstance3D = af.get_node_or_null(nombre)
	if lote == null:
		return
	var corte := LLANO[3].position.y
	var arr := lote.mesh.surface_get_arrays(0)
	var material := lote.mesh.surface_get_material(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nuevo := []
	nuevo.resize(Mesh.ARRAY_MAX)
	var quedan := PackedInt32Array()
	for i in range(0, v.size(), 3):
		var centro: Vector3 = lote.transform * ((v[i] + v[i + 1] + v[i + 2]) / 3.0)
		if centro.z >= corte:
			quedan.append_array([i, i + 1, i + 2])
	for tipo in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
		if arr[tipo] == null:
			continue
		var fuente = arr[tipo]
		var destino = fuente.duplicate()
		destino.resize(quedan.size())
		for k in quedan.size():
			destino[k] = fuente[quedan[k]]
		nuevo[tipo] = destino
	var malla := ArrayMesh.new()
	if not quedan.is_empty():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, nuevo)
		malla.surface_set_material(0, material)
	lote.mesh = malla
	for hijo in lote.get_children():
		if not hijo is MultiMeshInstance3D:
			continue
		var viejo: MultiMesh = hijo.multimesh
		var lugares: Array[Transform3D] = []
		for i in viejo.instance_count:
			var t := viejo.get_instance_transform(i)
			if (lote.transform * t.origin).z >= corte:
				lugares.append(t)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = viejo.mesh
		mm.instance_count = lugares.size()
		for i in lugares.size():
			mm.set_instance_transform(i, lugares[i])
		hijo.multimesh = mm


## Las líneas de una grilla de `desde` a `hasta`: pasan por las forzadas y entre una y otra no hay más
## de `paso` metros. Así los bordes de lo llano y los de los paños vecinos caen siempre en un vértice.
static func _lineas(desde: float, hasta: float, paso: float, forzadas: Array) -> PackedFloat32Array:
	var cortes: Array = [desde, hasta]
	for f in forzadas:
		if f > desde + .01 and f < hasta - .01:
			cortes.append(f)
	cortes.sort()
	var lineas := PackedFloat32Array([desde])
	for i in cortes.size() - 1:
		var a: float = cortes[i]
		var b: float = cortes[i + 1]
		if b - a < .01:
			continue
		var n := ceili((b - a) / paso - .001)
		for k in range(1, n + 1):
			lineas.append(lerpf(a, b, float(k) / n))
	return lineas


func _armar_paños() -> void:
	var material: ShaderMaterial = af._material_pueblo()
	var bordes_x := []
	var bordes_z := []
	for r in LLANO:
		bordes_x.append_array([r.position.x, r.end.x])
		bordes_z.append_array([r.position.y, r.end.y])
	# Las bochas de cada paño, antes de armar ninguno.
	var piedras := _sembrar_piedras()
	# Los paños que se pisan van primero: el del morro copia sus líneas para no dejar rendijas en la junta.
	var orden := PANOS.duplicate()
	orden.sort_custom(func(a, b): return a[4] and not b[4])
	var finas_z := []
	var caras := PackedVector3Array()
	for fila in orden:
		var nombre: String = fila[0]
		var zona: Rect2 = fila[1]
		var pisable: bool = fila[4]
		var xs := _lineas(zona.position.x, zona.end.x, fila[2], bordes_x)
		var zs := _lineas(zona.position.y, zona.end.y, fila[3], bordes_z + finas_z)
		if pisable and finas_z.is_empty():
			finas_z = Array(zs)
		var nx := xs.size()
		var nz := zs.size()
		var alturas := PackedFloat32Array()
		alturas.resize(nx * nz)
		var llanos := PackedByteArray()
		llanos.resize(nx * nz)
		for k in nz:
			for i in nx:
				alturas[k * nx + i] = altura(xs[i], zs[k])
				llanos[k * nx + i] = 1 if a_lo_llano(xs[i], zs[k]) <= 0.0 else 0
		_grillas[nombre] = {"zona": zona, "xs": xs, "zs": zs, "alturas": alturas}
		var v := PackedVector3Array()
		var nr := PackedVector3Array()
		var co := PackedColorArray()
		v.resize(nx * nz)
		nr.resize(nx * nz)
		co.resize(nx * nz)
		for k in nz:
			for i in nx:
				var c := k * nx + i
				v[c] = Vector3(xs[i], alturas[c] - HUNDIDO, zs[k])
				var i0 := maxi(i - 1, 0)
				var i1 := mini(i + 1, nx - 1)
				var k0 := maxi(k - 1, 0)
				var k1 := mini(k + 1, nz - 1)
				var gx := (alturas[k * nx + i1] - alturas[k * nx + i0]) / (xs[i1] - xs[i0])
				var gz := (alturas[k1 * nx + i] - alturas[k0 * nx + i]) / (zs[k1] - zs[k0])
				nr[c] = Vector3(-gx, 1.0, -gz).normalized()
				co[c] = _tinte(xs[i], zs[k], nr[c].y, pisable)
		var indices := PackedInt32Array()
		for k in nz - 1:
			for i in nx - 1:
				var a := k * nx + i
				var b := a + 1
				var d := a + nx
				var c := d + 1
				for tri in [[a, b, c], [a, c, d]]:
					if not pisable and llanos[tri[0]] and llanos[tri[1]] and llanos[tri[2]]:
						continue
					indices.append_array(tri)
					if pisable:
						caras.append_array([v[tri[0]], v[tri[1]], v[tri[2]]])
		if indices.is_empty():
			continue
		# Los afloramientos del paño, en la misma malla: ni una llamada de dibujo más.
		for bocha in piedras.get(nombre, []):
			_bocha(bocha, v, nr, co, indices, caras if pisable else null)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nr
		arr[Mesh.ARRAY_COLOR] = co
		arr[Mesh.ARRAY_INDEX] = indices
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := MeshInstance3D.new()
		m.name = nombre
		m.mesh = malla
		m.material_override = material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(_norte if nombre.begins_with("relieve_nor") else self).add_child(m)
		paños[nombre] = m
		triangulos += indices.size() / 3
	# Lo que se pisa es lo que se ve: la colisión son los mismos triángulos de los paños del campo del oeste.
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true
	forma.set_faces(caras)
	var col := CollisionShape3D.new()
	col.name = "suelo"
	col.shape = forma
	_cuerpo.add_child(col)
	# Y un piso de seguridad llano, más abajo: nada cae al vacío.
	var red := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(86, .2, 30)
	red.shape = caja
	red.position = Vector3(-60, -.45, -2.6)
	_cuerpo.add_child(red)


## El tono de cada vértice: pasto (más seco donde le toca), piedra donde el terreno se empina y, en lo que
## se pisa, la tierra de las huellas, el lecho del arroyo y el canto rodado de la orilla.
func _tinte(x: float, z: float, plano: float, pisable: bool) -> Color:
	var tono := PASTO.lerp(PASTO_SECO, .5 + .5 * ondas(x * 1.7, z * 1.7))
	tono = tono.lerp(PIEDRA, smoothstep(.2, .34, 1.0 - plano))
	if not pisable:
		return tono
	var cauce := a_cauce(x, z)
	if cauce < 8.0 and z > -16.0:
		var lecho := medio_lecho(z)
		tono = tono.lerp(RODADOS, 1.0 - smoothstep(lecho, lecho + 1.4, cauce))
		tono = tono.lerp(LECHO, 1.0 - smoothstep(medio_cauce(z) - .2, medio_cauce(z) + .4, cauce))
	var huella := INF
	for paseo in [SUBIDA, BAJADA, ORILLA, A_LA_PLAYITA, AL_RINCON, VUELTA]:
		huella = minf(huella, a_linea(x, z, paseo))
	return tono.lerp(HUELLA, 1.0 - smoothstep(.35, .8, huella))


## Reparte las bochas de PIEDRAS entre los paños: {paño: [[centro, tamaño, base]]}.
func _sembrar_piedras() -> Dictionary:
	var por_paño := {}
	for grupo in PIEDRAS:
		for k in int(grupo[3]):
			var giro := azar.randf() * TAU
			var lejos: float = grupo[2] * sqrt(azar.randf())
			var p := Vector2(grupo[0] + cos(giro) * lejos, grupo[1] + sin(giro) * lejos)
			var medida: Vector2 = grupo[4]
			var ancho := azar.randf_range(medida.x, medida.y)
			var tam := Vector3(ancho, ancho * azar.randf_range(.55, .8), ancho * azar.randf_range(.7, 1.0))
			var base := (
				Basis(Vector3.UP, azar.randf() * TAU)
				* Basis(Vector3(1, 0, 0), azar.randf_range(-.2, .2))
				* Basis(Vector3(0, 0, 1), azar.randf_range(-.2, .2))
			)
			var centro := Vector3(p.x, altura(p.x, p.y) + tam.y * .22, p.y)
			for fila in PANOS:
				if (fila[1] as Rect2).has_point(p):
					if not por_paño.has(fila[0]):
						por_paño[fila[0]] = []
					por_paño[fila[0]].append([centro, tam, base])
					bochas.append([centro, tam])
					break
	return por_paño


## Una bocha: una caja de aristas matadas (ocho vértices arriba más chicos que abajo), en la malla del paño.
func _bocha(
	bocha: Array, v: PackedVector3Array, nr: PackedVector3Array, co: PackedColorArray, indices: PackedInt32Array, caras
) -> void:
	var centro: Vector3 = bocha[0]
	var tam: Vector3 = bocha[1]
	var base: Basis = bocha[2]
	var gris := PIEDRA * azar.randf_range(.86, 1.08)
	var esquinas := []
	for y in [-.5, .5]:
		var achica := .72 if y > 0 else 1.0
		for par in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			esquinas.append(centro + base * (Vector3(par[0] * .5 * achica, y, par[1] * .5 * achica) * tam))
	# Cuatro costados y la tapa: cada cara con sus vértices, para que la luz la corte en planos.
	for cara in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7]]:
		var a: Vector3 = esquinas[cara[0]]
		var b: Vector3 = esquinas[cara[1]]
		var c: Vector3 = esquinas[cara[2]]
		var d: Vector3 = esquinas[cara[3]]
		var n := (c - a).cross(b - a).normalized()
		var desde := v.size()
		var tono := gris * (1.03 if cara[0] == 4 else 1.0)
		for p in [a, b, c, d]:
			v.append(p)
			nr.append(n)
			co.append(tono)
		indices.append_array([desde, desde + 1, desde + 2, desde, desde + 2, desde + 3])
		if caras != null:
			caras.append_array([a, b, c, a, c, d])


## La altura de la malla en el punto (lo que se ve y se pisa), interpolada en su triángulo. Fuera de los
## paños vale la altura de la función.
func suelo(x: float, z: float) -> float:
	var q := Vector2(x, z)
	for nombre in _grillas:
		var g: Dictionary = _grillas[nombre]
		if not (g.zona as Rect2).has_point(q):
			continue
		var xs: PackedFloat32Array = g.xs
		var zs: PackedFloat32Array = g.zs
		var i := clampi(xs.bsearch(x, false) - 1, 0, xs.size() - 2)
		var k := clampi(zs.bsearch(z, false) - 1, 0, zs.size() - 2)
		var u := clampf((x - xs[i]) / (xs[i + 1] - xs[i]), 0.0, 1.0)
		var w := clampf((z - zs[k]) / (zs[k + 1] - zs[k]), 0.0, 1.0)
		var al: PackedFloat32Array = g.alturas
		var nx := xs.size()
		var ha := al[k * nx + i]
		var hb := al[k * nx + i + 1]
		var hd := al[(k + 1) * nx + i]
		var hc := al[(k + 1) * nx + i + 1]
		if u >= w:
			return ha + u * (hb - ha) + w * (hc - hb)
		return ha + u * (hc - hd) + w * (hd - ha)
	return altura(x, z)


## Una polilínea suavizada: puntos cada `paso` metros, como mucho.
static func _suave(puntos: Array, paso: float) -> PackedVector2Array:
	var salida := PackedVector2Array()
	for i in puntos.size() - 1:
		var a: Vector2 = puntos[i]
		var b: Vector2 = puntos[i + 1]
		var antes: Vector2 = puntos[maxi(i - 1, 0)]
		var despues: Vector2 = puntos[mini(i + 2, puntos.size() - 1)]
		var n := maxi(1, ceili(a.distance_to(b) / paso))
		for k in n:
			salida.append(a.cubic_interpolate(b, antes, despues, float(k) / n))
	salida.append(puntos[-1])
	return salida


# --- El arroyo ---


## El agua provisoria: una cinta por tramo, con el sombreador de la laguna (el mismo programa). No se dibuja
## debajo de la ruta. La de la quebrada sigue al terreno; la de enfrente va sobre el piso de siempre, con
## su ribera sin arar; la del bajo corre por el fondo del lecho, y la del monte llega a la punta oeste del
## tajamar entre los troncos: no se saca ni se corre un solo árbol.
func _armar_arroyo() -> void:
	_mat_agua = ShaderMaterial.new()
	_mat_agua.shader = load("res://laguna.gd").sombreador_agua()
	_mat_agua.set_shader_parameter("color", AGUA)
	_mat_agua.set_shader_parameter("cielo", CIELO_AGUA)
	# [nombre, desde qué Z, hasta qué Z, padre, si sigue al terreno]
	for tramo in [
		["agua_quebrada", -INF, -75.0, _norte, true],
		["agua_enfrente", -75.0, ALCANTARILLA.x, _sector_enfrente, false],
		["agua_bajo", ALCANTARILLA.y, 11.4, _sector_bajo, false],
		["agua_monte", 11.4, INF, _sector_bajo, false],
	]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var antes := []
		for i in _eje.size():
			var p := _eje[i]
			if p.y < tramo[1] - .01 or p.y > tramo[2] + .01:
				antes = []
				continue
			var rumbo := (_eje[mini(i + 1, _eje.size() - 1)] - _eje[maxi(i - 1, 0)]).normalized()
			var lado := rumbo.orthogonal() * medio_cauce(p.y)
			var orillas := []
			for q in [p - lado, p + lado]:
				var y := nivel_agua(p.y)
				if tramo[4]:
					y = maxf(suelo(q.x, q.y), suelo(p.x, p.y)) + .08
				orillas.append(Vector3(q.x, y, q.y))
			if not antes.is_empty():
				for v in [antes[0], orillas[0], orillas[1], antes[0], orillas[1], antes[1]]:
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
				metros.agua += (orillas[0] + orillas[1]).distance_to(antes[0] + antes[1]) * .5
			antes = orillas
		var m := MeshInstance3D.new()
		m.name = tramo[0]
		m.mesh = st.commit()
		m.material_override = _mat_agua
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tramo[3].add_child(m)
	_ribera_enfrente()
	# Las piedras de los dos vados: chatas, para cruzar sin mojarse.
	for vado in [SITIOS.vado, SITIOS.vado_enfrente]:
		var rumbo := Vector2(-.82, .57) if vado == SITIOS.vado else Vector2(-.95, -.3)
		for k in range(-2, 3):
			var p := Vector2(vado.x, vado.y) + rumbo * (k * .85) + rumbo.orthogonal() * sin(k * 1.7) * .25
			af._p(Vector3(p.x, nivel_agua(p.y) + .04, p.y), Vector3(.7, .16, .6), MURO, Basis(Vector3.UP, k * 1.3))


## La ribera del arroyo de enfrente: una franja sin arar a los dos lados del agua, sobre los surcos, con el
## canto rodado claro contra la orilla. Es lo que hace leer el arroyo cruzando el campo.
func _ribera_enfrente() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var antes := []
	for i in _eje.size():
		var p := _eje[i]
		if p.y < -75.0 or p.y > ALCANTARILLA.x:
			continue
		var rumbo := (_eje[mini(i + 1, _eje.size() - 1)] - _eje[maxi(i - 1, 0)]).normalized()
		var lado := rumbo.orthogonal()
		var ancho := 4.2 + .9 * ondas(p.x * 2.3, p.y * 2.3)
		var fila := []
		for paso in [-1.0, -.36, .36, 1.0]:
			var q: Vector2 = p + lado * ancho * paso
			var tono := RODADOS if absf(paso) < .5 else PASTO.lerp(PASTO_SECO, .25)
			fila.append([Vector3(q.x, .012, q.y), tono])
		if not antes.is_empty():
			for k in 3:
				for par in [[antes[k], fila[k + 1], fila[k]], [antes[k], antes[k + 1], fila[k + 1]]]:
					for punto in par:
						st.set_normal(Vector3.UP)
						st.set_color(punto[1])
						st.add_vertex(punto[0])
		antes = fila
	var m := MeshInstance3D.new()
	m.name = "ribera_enfrente"
	m.mesh = st.commit()
	m.material_override = af._material_pueblo()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_norte.add_child(m)


## La alcantarilla: dos cabeceras de hormigón blanqueado con la boca oscura, una en cada banquina, con sus
## alas y su baranda. Es lo que anuncia el arroyo desde el playón y desde la ruta. Tienen cuerpo.
func _alcantarilla() -> void:
	var x := ALCANTARILLA_X
	for lado in [-1.0, 1.0]:
		var z := ALCANTARILLA.x + .5 if lado < 0 else ALCANTARILLA.y - .5
		af._p(Vector3(x, .5, z), Vector3(4.6, 1.1, .4), HORMIGON)
		af._p(Vector3(x, .24, z - lado * .22), Vector3(2.0, .66, .1), "#22262a")
		af._muro(Vector2(x - 2.3, z), Vector2(x + 2.3, z))
		for ala in [-1.0, 1.0]:
			af._p(
				Vector3(x + ala * 2.8, .3, z - lado * .75),
				Vector3(1.8, .7, .3),
				HORMIGON,
				Basis(Vector3.UP, ala * lado * .9)
			)
		# La baranda, contra el asfalto: postes blancos y dos caños.
		var borde := -27.9 if lado < 0 else -18.1
		for poste in [-3.4, -1.7, 0.0, 1.7, 3.4]:
			af._p(Vector3(x + poste, .45, borde), Vector3(.14, 1.0, .14), "#d8d5c8")
		for alto in [.55, .9]:
			af._p(Vector3(x, alto, borde), Vector3(7.0, .07, .07), "#d8d5c8")
		af._muro(Vector2(x - 3.5, borde), Vector2(x + 3.5, borde))


# --- Los límites ---


## Pared invisible de A a B a la altura del terreno, en pedazos cortos, en el cuerpo del sector.
func _pared(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 2.5))
	var d := b - a
	for k in n:
		var p := a.lerp(b, (k + .5) / n)
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(.4, 5.0, d.length() / n + .5)
		col.shape = forma
		col.position = Vector3(p.x, suelo(p.x, p.y) + 1.6, p.y)
		col.rotation.y = atan2(d.x, d.y)
		paredes.add_child(col)


## Una pirca de piedra seca de A a B: cajas de sesenta a ochenta centímetros apoyadas en el terreno.
func _pirca(a: Vector2, b: Vector2) -> void:
	var largo := a.distance_to(b)
	var n := maxi(1, roundi(largo / 1.1))
	var yaw := atan2((b - a).x, (b - a).y)
	for k in n:
		var p := a.lerp(b, (k + .5) / n) + Vector2(azar.randf_range(-.08, .08), azar.randf_range(-.08, .08))
		var alto := azar.randf_range(.6, .8)
		var gris := Color(MURO) * azar.randf_range(.88, 1.08)
		af._p(
			Vector3(p.x, suelo(p.x, p.y) - HUNDIDO + alto * .5 - .08, p.y),
			Vector3(azar.randf_range(.5, .62), alto, largo / n + .12),
			"#" + gris.to_html(false),
			Basis(Vector3.UP, yaw + azar.randf_range(-.09, .09))
		)
	metros.pirca += largo


## El filo de la barranca de A a B: sin parapeto. Piedras sueltas, cada tanto, donde el terreno se corta.
func _filo(a: Vector2, b: Vector2) -> void:
	var largo := a.distance_to(b)
	for k in maxi(1, roundi(largo / 2.6)):
		var p := a.lerp(b, azar.randf()) + Vector2(azar.randf_range(-.3, .3), azar.randf_range(.1, .7))
		var ancho := azar.randf_range(.5, 1.0)
		var gris := PIEDRA * azar.randf_range(.84, 1.04)
		af._p(
			Vector3(p.x, suelo(p.x, p.y) - HUNDIDO + ancho * .2, p.y),
			Vector3(ancho, ancho * .6, ancho * azar.randf_range(.7, 1.0)),
			"#" + gris.to_html(false),
			Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3(1, 0, 0), azar.randf_range(-.2, .2))
		)


## Un alambrado de A a B con cada poste bajado a su altura y cuatro hilos que siguen al terreno.
func _alambrado(a: Vector2, b: Vector2) -> void:
	var largo := a.distance_to(b)
	var n := maxi(1, roundi(largo / 3.0))
	var puntas: Array[Vector3] = []
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		var base := Vector3(p.x, suelo(p.x, p.y) - HUNDIDO, p.y)
		var torcido := (
			Basis(Vector3(1, 0, 0), azar.randf_range(-.1, .1)) * Basis(Vector3(0, 0, 1), azar.randf_range(-.1, .1))
		)
		af._p(base + torcido * Vector3(0, .65, 0), Vector3(.13, 1.45, .13), PALO, torcido)
		puntas.append(base)
	for k in n:
		for alto in [.32, .62, .92, 1.22]:
			af._t3(puntas[k] + Vector3.UP * alto, puntas[k + 1] + Vector3.UP * alto, .014, HILO)
	metros.alambrado += largo


func _cierres() -> void:
	for tramo in CIERRE_SUR:
		match tramo[2]:
			"pirca":
				_pirca(tramo[0], tramo[1])
			"alambrado":
				_alambrado(tramo[0], tramo[1])
			_:
				_filo(tramo[0], tramo[1])
		_pared(tramo[0], tramo[1])
	# La peña: bochas de uno a dos metros y medio contra la orilla oeste del arroyo.
	var orilla := _suave(CIERRE_OESTE, 1.4)
	for i in orilla.size() - 1:
		_pared(orilla[i], orilla[i + 1])
		for fila in 2:
			var p := orilla[i] + Vector2(-.9 - fila * 1.3 + azar.randf_range(-.3, .3), azar.randf_range(-.4, .4))
			var alto := azar.randf_range(1.2, 2.4) + fila * .5
			var gris := PIEDRA * azar.randf_range(1.0, 1.2)
			af._p(
				Vector3(p.x, suelo(p.x, p.y) + alto * .5 - .4, p.y),
				Vector3(azar.randf_range(1.5, 2.4), alto, azar.randf_range(1.5, 2.3)),
				"#" + gris.to_html(false),
				Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3(1, 0, 0), azar.randf_range(-.14, .14))
			)


## El portillo: dos postes como los del alambrado, la hoja abierta hacia el campo y la huella pisada de
## los dos lados. Sin travesaño: nada que corte la mirada desde el rincón del playón.
func _portillo() -> void:
	# Con los paseos armados, el portillo lo visten ellos (paseos.gd): la hoja se abre y se cierra.
	if af.get("paseos"):
		return
	for z in [PORTILLO_Z.x, PORTILLO_Z.y]:
		af._p(Vector3(-18, .78, z), Vector3(.17, 1.62, .17), PALO)
	var hoja := Basis(Vector3.UP, -1.15)
	for alto in [.35, .75, 1.15]:
		af._p(Vector3(-18.9, alto, PORTILLO_Z.x - 1.1), Vector3(.06, .09, 2.5), "#77756f", hoja)
	af._p(Vector3(-17.2, -.03, PORTILLO.y), Vector3(1.8, .05, 1.6), "#" + HUELLA.to_html(false))


## Saca la pared invisible del lado oeste del playón en el hueco del portillo: queda en dos pedazos.
func abrir_portillo() -> void:
	if not activo:
		return
	for t in j.playa.get("topes"):
		if absf(t.position.x + 18.1) > .05:
			continue
		var lateral: CollisionShape3D = t.get_child(0)
		var desde: float = t.position.z + lateral.position.z - lateral.shape.size.z * .5
		var hasta: float = t.position.z + lateral.position.z + lateral.shape.size.z * .5
		var norte := PORTILLO_Z.x + .15
		var sur := PORTILLO_Z.y - .15
		lateral.shape.size.z = norte - desde
		lateral.position.z = (desde + norte) * .5 - t.position.z
		var otro := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(lateral.shape.size.x, lateral.shape.size.y, hasta - sur)
		otro.shape = forma
		otro.position = Vector3(0, lateral.position.y, (sur + hasta) * .5 - t.position.z)
		t.add_child(otro)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or j == null:
		return
	_t = .2
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null or not cam.is_inside_tree():
		return
	var z := cam.global_position.z
	if _norte.visible and z > SUR_OCULTA:
		_norte.hide()
	elif not _norte.visible and z < SUR_MUESTRA:
		_norte.show()


## Lo que Nico suelta en el campo del oeste se queda ahí.
func dentro(q: Vector2) -> bool:
	return activo and CAMPO.has_point(q)


## El potrero del cerro no es lugar: lo que cae del otro lado de la pirca vuelve.
func cerrado(q: Vector2) -> bool:
	return activo and CERRADO.has_point(q)


## El paseo del arroyo de enfrente: el trazo, sobre el piso de siempre.
func _trazo_enfrente() -> void:
	var puntos := []
	for p in ENFRENTE:
		puntos.append(Vector2(p.x, p.y))
	var linea := _suave(puntos, 1.6)
	for i in linea.size() - 1:
		var a := linea[i]
		var b := linea[i + 1]
		var c := (a + b) * .5
		if a_cauce(c.x, c.y) < medio_cauce(c.y):
			continue
		af._p(
			Vector3(c.x, .004, c.y),
			Vector3(1.1, .03, a.distance_to(b) + .1),
			"#" + HUELLA.to_html(false),
			Basis(Vector3.UP, atan2((b - a).x, (b - a).y))
		)


# --- Lo plantado ---


## La malla de una silueta, de un metro de alto y un metro de ancho: el tronco y la copa.
func _silueta(tipo: String) -> ArrayMesh:
	var tronco := TRONCO
	var copa := COPA
	# [malla, dónde, color]: cilindros para los troncos, elipsoides y conos para las copas.
	var piezas := []
	match tipo:
		"paraiso":
			piezas = [
				[_cilindro(.035, .055, 6), _en(Vector3(0, .22, 0), Vector3(1, .44, 1)), tronco],
				[_esfera(), _en(Vector3(0, .66, 0), Vector3(.5, .3, .5)), copa * 1.04],
				[_esfera(), _en(Vector3(.16, .8, .06), Vector3(.34, .2, .34)), copa * 1.12],
				[_esfera(), _en(Vector3(-.2, .6, -.1), Vector3(.3, .2, .3)), copa * .94],
			]
		"alamo":
			piezas = [
				[_cilindro(.05, .07, 5), _en(Vector3(0, .1, 0), Vector3(1, .2, 1)), tronco],
				[_cilindro(.1, .5, 7), _en(Vector3(0, .57, 0), Vector3(1, .86, 1)), copa * 1.05],
			]
		"sauce":
			piezas = [
				[_cilindro(.045, .07, 6), _en(Vector3(0, .2, 0), Vector3(1, .4, 1)), tronco],
				[_esfera(), _en(Vector3(0, .64, 0), Vector3(.47, .32, .47)), copa * 1.02],
				[_esfera(), _en(Vector3(.06, .48, 0), Vector3(.5, .19, .5)), copa * .92],
			]
		"chato":
			piezas = [
				[_cilindro(.035, .055, 5), _en(Vector3(0, .26, 0), Vector3(1, .52, 1)), tronco],
				[_esfera(), _en(Vector3(0, .72, 0), Vector3(.5, .2, .5)), copa],
				[_esfera(), _en(Vector3(.2, .84, .08), Vector3(.33, .15, .33)), copa * 1.08],
				[_esfera(), _en(Vector3(-.22, .66, -.1), Vector3(.3, .15, .3)), copa * .92],
			]
		"mata":
			piezas = [
				[_esfera(), _en(Vector3(0, .46, 0), Vector3(.46, .52, .46)), copa * 1.1],
				[_esfera(), _en(Vector3(.26, .3, .1), Vector3(.28, .32, .28)), copa * .96],
			]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pieza in piezas:
		var arr: Array = pieza[0]
		var t: Transform3D = pieza[1]
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var normales := t.basis.inverse().transposed()
		for i in arr[Mesh.ARRAY_INDEX]:
			st.set_color(pieza[2])
			st.set_normal((normales * nr[i]).normalized())
			st.add_vertex(t * v[i])
	return st.commit()


static func _en(centro: Vector3, escala: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(escala), centro)


func _cilindro(arriba: float, abajo: float, lados: int) -> Array:
	var c := CylinderMesh.new()
	c.top_radius = arriba
	c.bottom_radius = abajo
	c.height = 1.0
	c.radial_segments = lados
	c.rings = 0
	return c.get_mesh_arrays()


func _esfera() -> Array:
	var e := SphereMesh.new()
	e.radius = 1.0
	e.height = 2.0
	e.radial_segments = 8
	e.rings = 4
	return e.get_mesh_arrays()


## Lo plantado corta alguna de las visuales que no se negocian (con la altura de la malla).
func tapa(p: Vector2, alto: float, radio: float) -> String:
	var punta := suelo(p.x, p.y) + alto
	if punta > techo_fuga(p.x, p.y) - .4:
		return "la fuga del auto gris"
	for visual in VISUALES:
		var a: Vector3 = visual[1]
		var b: Vector3 = visual[2]
		var dt := _a_tramo(p.x, p.y, a.x, a.z, b.x, b.z)
		if dt.x < radio + .6 and punta > lerpf(a.y, b.y, dt.y) - .4:
			return visual[0]
	return ""


## Planta uno: lo anota para su MultiMesh. Devuelve falso si cae donde no debe.
func _planta(fila: Dictionary, p: Vector2, alto: float, ancho: float) -> bool:
	if vedado(p, alto, ancho * .5) != "" or tapa(p, alto, ancho * .5) != "":
		return false
	for e: Rect2 in af._evitar:
		if e.grow(.5).has_point(p) and fila.zona == "enfrente":
			return false
	var clave: String = fila.zona + "/" + fila.silueta
	if not _plantas.has(clave):
		_plantas[clave] = []
	var y := suelo(p.x, p.y) - .1
	var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(ancho, alto, ancho))
	var tono := azar.randf_range(.88, 1.1)
	_plantas[clave].append(
		[Transform3D(base, Vector3(p.x, y, p.y)), Color(tono, tono, tono * azar.randf_range(.9, 1.0))]
	)
	plantados.append([Vector3(p.x, y, p.y), alto, ancho * .5, fila.silueta, fila.zona, fila.id])
	if fila.get("solido", false):
		_troncos.append([Vector3(p.x, y, p.y), ancho * .08])
	return true


## Los lugares de un manchón: adentro de su elipse, en sus puntos o a lo largo del cauce.
func _lugares(fila: Dictionary) -> Array[Vector2]:
	var lista: Array[Vector2] = []
	var donde = fila.donde
	if donde is Array:
		lista.assign(donde)
		return lista
	var aparte: float = fila.get("aparte", 2.6)
	for intento in int(fila.n) * 80:
		if lista.size() >= int(fila.n):
			break
		var p := Vector2.ZERO
		if donde is Vector4:
			var giro := azar.randf() * TAU
			var lejos := sqrt(azar.randf())
			p = Vector2(donde.x + cos(giro) * lejos * donde.z, donde.y + sin(giro) * lejos * donde.w)
		else:
			# A lo largo del cauce: un punto del eje en su tramo, corrido hacia una orilla.
			var tramo: Vector2 = fila.tramo
			var orilla: Vector2 = fila.orilla
			var i := azar.randi_range(1, _eje.size() - 2)
			if _eje[i].y < tramo.x or _eje[i].y > tramo.y:
				continue
			var lado := (_eje[i + 1] - _eje[i - 1]).normalized().orthogonal()
			var corrido := azar.randf_range(orilla.x, orilla.y)
			if absf(corrido) < medio_cauce(_eje[i].y) + .3:
				continue
			p = _eje[i] + lado * corrido
		var libre := true
		for q in lista:
			if q.distance_to(p) < aparte:
				libre = false
				break
		if libre:
			lista.append(p)
	return lista


func _plantar_todo() -> void:
	for fila: Dictionary in MANCHONES:
		var alto: Vector2 = fila.alto
		var ancho: Vector2 = ANCHOS[fila.silueta]
		for p in _lugares(fila):
			var h := azar.randf_range(alto.x, alto.y)
			_planta(fila, p, h, h * azar.randf_range(ancho.x, ancho.y))
	_cerrar_plantas()


## Un MultiMesh por silueta y por zona, con un material común. Los que hacen horizonte quedan siempre
## prendidos; las matas, en su sector o con un corte por distancia.
func _cerrar_plantas() -> void:
	_mat_plantas = StandardMaterial3D.new()
	_mat_plantas.vertex_color_use_as_albedo = true
	_mat_plantas.roughness = 1.0
	_mat_plantas.metallic_specular = 0.0
	var mallas := {}
	for tipo in SILUETAS:
		mallas[tipo] = _silueta(tipo)
		mallas[tipo].surface_set_material(0, _mat_plantas)
	for clave in _plantas:
		var lista: Array = _plantas[clave]
		var zona: String = clave.get_slice("/", 0)
		var tipo: String = clave.get_slice("/", 1)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mallas[tipo]
		mm.instance_count = lista.size()
		# En desorden: con menos densidad (los perfiles modestos) ralea parejo, sin borrar un manchón entero.
		var orden := range(lista.size())
		if tipo == "mata":
			var dado := RandomNumberGenerator.new()
			dado.seed = hash(clave)
			for i in range(orden.size() - 1, 0, -1):
				var k := dado.randi_range(0, i)
				var cambio: int = orden[i]
				orden[i] = orden[k]
				orden[k] = cambio
		for i in lista.size():
			mm.set_instance_transform(i, lista[orden[i]][0])
			mm.set_instance_color(i, lista[orden[i]][1])
		var n := MultiMeshInstance3D.new()
		n.name = "plantas_%s_%s" % [zona, tipo]
		n.multimesh = mm
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		match zona:
			"bajo":
				_sector_bajo.add_child(n)
			"enfrente_o":
				_sector_enfrente.add_child(n)
			_:
				if tipo == "mata":
					n.visibility_range_end = 70.0
				(self if zona == "oeste" else _norte).add_child(n)
		if tipo == "mata":
			_mallas_plantas.append(n)
	# Los troncos que caen donde se camina frenan: una caja fina cada uno. Los del campo del oeste, en el
	# cuerpo de su sector; los de enfrente, en el de afueras, que no tapa la mirada.
	for t in _troncos:
		var pie: Vector3 = t[0]
		var grueso: float = maxf(t[1] * 1.6, .3)
		if CAMPO.has_point(Vector2(pie.x, pie.z)):
			var col := CollisionShape3D.new()
			var forma := BoxShape3D.new()
			forma.size = Vector3(grueso, 3.0, grueso)
			col.shape = forma
			col.position = pie + Vector3.UP * 1.4
			_cuerpo.add_child(col)
		else:
			af._solido(pie + Vector3.UP * 1.4, Vector3(grueso, 3.0, grueso))


## La densidad de lo chico, de 0 a 1 (la del pasto del perfil de equipo.gd): las matas ralean parejo.
func densidad(f: float) -> void:
	for n in _mallas_plantas:
		var mm := n.multimesh
		mm.visible_instance_count = -1 if f >= 1.0 else int(mm.instance_count * f)


## Pircas detrás de los ranchos del Puesto y alrededor del potrero del cerro (con cuerpo), y a pedazos en
## las faldas de enfrente.
func _pircas_sueltas() -> void:
	var c := CERRADO.grow(-.35)
	for tramo in [
		[Vector2(-27, -49.6), Vector2(-11, -49.6)],
		[Vector2(16, -49.6), Vector2(31, -49.6)],
		[Vector2(c.position.x, c.end.y), c.end],
		[c.position, Vector2(c.position.x, c.end.y)],
		[Vector2(c.end.x, c.position.y), c.end],
	]:
		_pirca(tramo[0], tramo[1])
		af._muro(tramo[0], tramo[1])
	for tramo in [
		[Vector2(-41, -80.5), Vector2(-33, -82)],
		[Vector2(-28, -83), Vector2(-22, -84.5)],
		[Vector2(14, -81.5), Vector2(22, -80)],
		[Vector2(100, -80.5), Vector2(108, -82)],
		[Vector2(-104, -50), Vector2(-100, -57)],
	]:
		_pirca(tramo[0], tramo[1])


## Los miradores del precalentado: lo nuevo se dibuja con cada ánimo de luz detrás de la carga.
func _miradores() -> void:
	for fila in [
		["lomo_pie", Vector2(-21, -.4), Vector3(-45, 4.5, .5)],
		["lomo_mirador", Vector2(MIRADOR.x, MIRADOR.y), Vector3(0, 2, -6)],
		["bajo_arroyo", Vector2(-81.5, -.5), Vector3(-90, .5, -4)],
		["arroyo_enfrente", Vector2(-72, -42), Vector3(-72, 3, -96)],
	]:
		var p: Vector2 = fila[1]
		j.cercania.mirador(fila[0], Vector3(p.x, suelo(p.x, p.y) + 1.6, p.y), fila[2])


## Para la prueba y el plano: cuánto hay de cada cosa.
func cuenta() -> Dictionary:
	var por_tipo := {}
	for p in plantados:
		por_tipo[p[3]] = por_tipo.get(p[3], 0) + 1
	return {"triangulos": triangulos, "plantados": por_tipo, "bochas": bochas.size(), "metros": metros}
