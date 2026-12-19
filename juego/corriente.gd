extends Node
## El único dueño de la corriente de la estación y del pueblo. Quien tenga luces o aparatos de red se
## anota con registrar() y deja de decidir solo: fuera de su aviso, nadie cambia una luz de red.
## Cuatro estados (CINCO-DIAS-TECNICO.md §3.5):
##   red        hay en todos lados.
##   corte      la estación sin red y el pueblo con luz. En la caja queda la luz de emergencia.
##   generador  el salón a media máquina, depósito, baño y aparatos; el playón y el tótem, no.
##   apagon     nada en ningún lado: ni la emergencia, que ya gastó la batería.
## Una luz apagada se oculta, no se lleva a cero (docs/auditorias/4.0/BASE.md).
##
##   j.corriente.cortar("estacion")      # el jueves; "pueblo" es el apagón del sábado
##   j.corriente.cortar("pueblo", 1.5)   # titila un segundo y medio y se va
##   j.corriente.parpadear("shop", 2.0)  # un tubo viejo, la tormenta: queda anotado como susto del mundo
##   j.corriente.hay("playon")           # ¿hay corriente ahí ahora?
##
## La música del corte (musica.pieza("corte_luz")) la pide el día, como dice docs/diseno/MUSICA-4.0.md: si
## el corte va con parpadeo, que la pida al recibir `cambio`, que es cuando la luz se va de verdad.
signal cambio(estado: String)
## Cuánta corriente llega a cada lugar en cada estado: 1 entera, 0 nada, .6 los tubos con el generador.
const TABLA := {
	"red":
	{
		"shop": 1.0,
		"deposito": 1.0,
		"bano": 1.0,
		"playon": 1.0,
		"totem": 1.0,
		"gomeria": 1.0,
		"aparatos": 1.0,
		"pueblo": 1.0
	},
	"corte": {"pueblo": 1.0},
	"generador": {"shop": .6, "deposito": 1.0, "bano": 1.0, "aparatos": 1.0, "pueblo": 1.0},
	"apagon": {},
}
## La luz de emergencia del corte: el foco de la caja a esta fracción de su energía, y sin sombra (así no
## hay un sombreador más que compilar: alumbra como cualquier tubo y lo demás queda como en el apagón).
const EMERGENCIA := .3
## Cuál de edificio.tubos_shop es el de la caja.
const CAJA := 0
## Luces fijas de la estación que su dueño no anotó (el aplique de la puerta de servicio y el cartel de
## salida, las heladeras, el foco del contenedor, los apliques y el velador de la gomería): la corriente
## las toma a su cargo al empezar la partida. Dueño (variable de turno.gd) → lugar.
const HUERFANAS := {"edificio": "shop", "luces": "shop", "local": "aparatos", "tareas": "playon", "gomeria": "gomeria"}
## Guiños por parpadeo y fracción de cada uno que pasa a oscuras.
const GUINOS := 5.0
const OSCURO := .55
## "red" | "corte" | "generador" | "apagon"
var estado := "red"
var j
## [lugar, aviso]: el aviso recibe si hay corriente en su lugar.
var _fichas: Array = []
## Parpadeos en curso: [lugar, segundos totales, segundos corridos, apagado].
var _parpadeos: Array = []
## Un corte que primero titila: [estado al que va, segundos que faltan].
var _pendiente: Array = []
## Lo que la corriente le hizo a los tubos del salón por su cuenta, para deshacerlo antes de avisar.
var _escala := 1.0
var _emergencia := false
## [luz, lugar] de las luces huérfanas que tomó la corriente.
var _adoptadas: Array = []
var _adopto := false
## Las luces del grupo «red» con su lugar, para vigilar que sin corriente ninguna vuelva a verse: {luz: lugar}.
var _lugares := {}
## Cuántas veces hubo que volver a ocultar una luz que alguien prendió sin corriente (lo leen las pruebas).
var intrusas := 0


func montar(juego):
	j = juego


## Quien tenga luces de red se anota: al_cambiar(hay: bool) lo llama la corriente, y nadie más.
func registrar(lugar: String, al_cambiar: Callable):
	if not TABLA.red.has(lugar):
		push_error("Corriente: no hay lugar " + lugar)
		return
	_fichas.append([lugar, al_cambiar])


func registrados(lugar: String) -> int:
	var n := 0
	for f in _fichas:
		if f[0] == lugar:
			n += 1
	return n


## Cuánta corriente llega al lugar ahora, de 0 a 1. Durante el guiño apagado de un parpadeo, nada.
func nivel(lugar: String) -> float:
	var n: float = TABLA[estado].get(lugar, 0.0)
	if n > 0.0:
		for p in _parpadeos:
			if p[0] == lugar and p[3]:
				return 0.0
	return n


## "shop" "deposito" "bano" "playon" "totem" "gomeria" "aparatos" "pueblo"
func hay(lugar: String) -> bool:
	return nivel(lugar) > 0.0


## La luz de emergencia de la caja está prendida (sólo en el corte).
func emergencia() -> bool:
	return _emergencia


## "estacion" deja la estación sin red (corte); "pueblo", todo (apagón). Con `parpadeo`, el salón y el
## playón titilan esos segundos antes de irse.
func cortar(alcance := "estacion", parpadeo := 0.0):
	var nuevo := "apagon" if alcance == "pueblo" else "corte"
	if nuevo == estado:
		return
	if parpadeo > 0.0 and estado == "red":
		for lugar in ["shop", "playon"]:
			_parpadeos.append([lugar, parpadeo, 0.0, false])
		_pendiente = [nuevo, parpadeo]
		return
	_pasar(nuevo)


func volver():
	_pendiente.clear()
	_pasar("red")


## Lo llama el generador: del corte al generador y de vuelta. No saca de un apagón ni toca la red.
func generar(valor: bool):
	if valor and estado == "corte":
		_pasar("generador")
	elif not valor and estado == "generador":
		_pasar("corte")


## Un tubo viejo, la tormenta: el lugar se apaga y vuelve unas veces durante esos segundos. Tiene dueño
## mundano y queda en el registro de la partida (datos.sustos, capa «mundo») con `id` o, sin él, con el
## lugar: el mismo hecho se anota una sola vez.
func parpadear(lugar: String, segundos: float, id := ""):
	if segundos <= 0.0 or not TABLA[estado].has(lugar):
		return
	_parpadeos.append([lugar, segundos, 0.0, false])
	var d = j.desvio
	if d.activo and d.get("sustos"):
		d.sustos.anotar(id if id != "" else "parpadeo_" + lugar, "mundo")


## Toma a su cargo las luces fijas de la estación que nadie anotó: entran al grupo «red» y desde acá se
## ocultan y vuelven con su lugar. Sólo las que están prendidas al empezar; las que su dueño tiene ocultas
## son de él. Una vez por sesión, detrás de la carga.
func adoptar():
	if _adopto:
		return
	_adopto = true
	for nombre in HUERFANAS:
		var dueno = j.get(nombre)
		if not dueno is Node:
			continue
		for l: Light3D in dueno.find_children("*", "Light3D", true, false):
			if l.is_in_group("red") or l is DirectionalLight3D or not l.visible:
				continue
			l.add_to_group("red")
			_adoptadas.append([l, HUERFANAS[nombre]])


## Deja la corriente como dicen los datos, sin transición.
func reponer(datos: Dictionary):
	adoptar()
	var nuevo: String = datos.get("corriente", "red")
	if not TABLA.has(nuevo):
		nuevo = "red"
	var titilaba := not _parpadeos.is_empty()
	_parpadeos.clear()
	_pendiente.clear()
	if nuevo == estado:
		if titilaba:
			_avisar()
		return
	estado = nuevo
	_avisar()
	cambio.emit(estado)


## Para el recorrido del precalentado (cercania.gd): deja las luces como en ese estado sin que sea verdad.
## No toca los datos de la partida ni avisa `cambio`; se deshace vistiendo el estado de antes.
func vestir(como: String):
	if como == estado or not TABLA.has(como):
		return
	estado = como
	_avisar()


func avanzar(dt: float):
	if estado != "red":
		_vigilar()
	if _parpadeos.is_empty() and _pendiente.is_empty():
		return
	for p in _parpadeos.duplicate():
		p[2] += dt
		var termino: bool = p[2] >= p[1]
		# Cinco guiños: apagado algo más largo que prendido, desparejo.
		var apagado: bool = not termino and fmod(p[2] / p[1] * GUINOS, 1.0) < OSCURO
		if termino:
			_parpadeos.erase(p)
		if apagado != p[3] or termino:
			p[3] = apagado
			# El que titila antes de un corte no vuelve a prenderse al terminar: lo apaga el corte.
			if not (termino and not _pendiente.is_empty()):
				_avisar(p[0])
	if not _pendiente.is_empty():
		_pendiente[1] -= dt
		if _pendiente[1] <= 0.0:
			var nuevo: String = _pendiente[0]
			_pendiente.clear()
			_parpadeos.clear()
			_pasar(nuevo)


func _pasar(nuevo: String):
	if nuevo == estado:
		return
	estado = nuevo
	if j.desvio.activo:
		j.desvio.datos.corriente = estado
	_avisar()
	cambio.emit(estado)


func _avisar(lugar := ""):
	if lugar == "" or lugar == "shop":
		_soltar()
	for f in _fichas:
		if (lugar == "" or f[0] == lugar) and f[1].is_valid():
			f[1].call(hay(f[0]))
	for a in _adoptadas:
		if (lugar == "" or a[1] == lugar) and is_instance_valid(a[0]):
			a[0].visible = hay(a[1])
	if lugar == "":
		_censar()
	if lugar == "" or lugar == "shop":
		nivelar()


## El lugar de cada luz del grupo «red»: las adoptadas lo traen; las demás, por quién las tiene.
func _censar():
	_lugares.clear()
	for a in _adoptadas:
		if is_instance_valid(a[0]):
			_lugares[a[0]] = a[1]
	var cuartos: Dictionary = j.edificio.luces_cuarto
	for cuarto in cuartos:
		_lugares[cuartos[cuarto].foco] = cuarto
		if cuartos[cuarto].has("afuera"):
			_lugares[cuartos[cuarto].afuera.foco] = cuarto
	var duenos := [[j.edificio, "shop"], [j.playa, "playon"], [j.gomeria, "gomeria"], [j.get("luces"), "shop"]]
	for l in get_tree().get_nodes_in_group("red"):
		if _lugares.has(l):
			continue
		var lugar := "pueblo"
		for par in duenos:
			if par[0] is Node and par[0].is_ancestor_of(l):
				lugar = par[1]
				break
		_lugares[l] = lugar


## Sin corriente en su lugar, una luz de red no se ve: si alguien la prendió por su cuenta (un cambio de
## calidad, una tecla), se vuelve a ocultar. Son dos docenas de luces y sólo corre con la red caída.
func _vigilar():
	var caja: Light3D = j.edificio.tubos_shop[CAJA].foco if _emergencia else null
	for l in _lugares:
		if is_instance_valid(l) and l.visible and l != caja and not hay(_lugares[l]):
			l.visible = false
			intrusas += 1


## Antes de avisar: los tubos del salón vuelven a su energía de siempre y la emergencia se guarda, así
## cada dueño encuentra sus luces como las dejó.
func _soltar():
	var tubos: Array = j.edificio.tubos_shop
	if tubos.is_empty():
		return
	if _escala != 1.0:
		for par in tubos:
			par.foco.light_energy = par.energia
		_escala = 1.0
	if _emergencia:
		var caja: Dictionary = tubos[CAJA]
		caja.foco.visible = false
		caja.foco.light_energy = caja.energia
		_sombra(caja.foco, true)
		_emergencia = false


## Lo que la tabla pide de más en el salón: los tubos al 60 % con el generador y, en el corte, la luz de
## emergencia, que es el foco de la caja a menor energía. Lo llama también la luz por aspecto cuando
## cambia la energía de los tubos con la hora (desvio_luz.gd), en vez de tocarlos ella.
func nivelar():
	var tubos: Array = j.edificio.tubos_shop
	if tubos.is_empty():
		return
	var n := nivel("shop")
	if n > 0.0:
		for par in tubos:
			par.foco.light_energy = par.energia * n
		_escala = n
	var caja: Dictionary = tubos[CAJA]
	var pide := estado == "corte"
	if pide:
		caja.foco.light_energy = caja.energia * EMERGENCIA
	if pide == _emergencia:
		return
	_emergencia = pide
	caja.foco.visible = pide
	_sombra(caja.foco, not pide)


## La emergencia no proyecta: se le saca la sombra al foco de la caja y se le devuelve al volver. La meta
## «sombra» es la que lee turno.aplicar_calidad(): así un cambio de calidad en pleno corte no la repone.
func _sombra(foco: Light3D, valor: bool):
	if valor:
		if not foco.has_meta("sombra_red"):
			return
		foco.set_meta("sombra", foco.get_meta("sombra_red"))
		foco.remove_meta("sombra_red")
		# Si la calidad no tiene sombras, el rayo tampoco: se sigue lo que diga ella.
		foco.shadow_enabled = foco.get_meta("sombra") and (j.clima._rayo == null or j.clima._rayo.shadow_enabled)
	else:
		if not foco.has_meta("sombra_red"):
			foco.set_meta("sombra_red", foco.get_meta("sombra", foco.shadow_enabled))
		foco.set_meta("sombra", false)
		foco.shadow_enabled = false


func texto(_id: String) -> String:
	return ""


func accion(_id: String) -> bool:
	return false
