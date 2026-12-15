extends RefCounted
## Contadores locales. Una muestra por medio minuto, sin grabar teclas, coordenadas ni texto libre.
var zonas := {}
var segundos := 0.0
var cuadros := 0
var lentos := 0
var intentos := 0
var vacios := 0
var sesion := ""


func zona(j) -> String:
	var p: Vector3 = j.nico.position
	if j.gomeria.interior(p):
		return "gomeria"
	if j.interior(p):
		return "bano" if p.x > 9 else ("deposito" if p.x >= 5 else "shop")
	if j.afueras and j.afueras.afuera_del_playon(p) > 0:
		return "afueras"
	return "playon"


func cuadro(j, dt: float):
	var h = j.historia
	if not h.activo or h.ensayo or h.sesion == "" or j.pausa:
		return
	if sesion != h.sesion:
		sesion = h.sesion
		zonas.clear()
		_limpiar()
	segundos += dt
	cuadros += 1
	if dt > .05:
		lentos += 1
	if cuadros % 15 == 1:
		var lugar := zona(j)
		if not zonas.has(lugar):
			zonas[lugar] = true
			h.medir("zona:" + lugar)
	if segundos >= 30.0:
		resumir(h)


func resumir(h):
	if segundos >= 1.0:
		h.medir("muestra:%d:%d:%d:%d" % [roundi(cuadros / segundos), lentos, intentos, vacios])
	_limpiar()


func _limpiar():
	cuadros = 0
	segundos = 0.0
	lentos = 0
	intentos = 0
	vacios = 0
