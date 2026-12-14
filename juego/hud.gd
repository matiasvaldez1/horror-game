extends Control

var atajo:Label
var prompt:Label
var texto:Label
var tiempo := 0.0
var menu:ColorRect
var seguir:Button
var boton_ajustes:Button
var panel:ColorRect
var titulo:Label
var parrafo:Label
var video:TextureRect
var cruz:ColorRect
var reloj:Label
var centro:ColorRect
var crema := Color("#faecd2")
var naranja := Color("#ffad67")
var letra := SystemFont.new()

func rect(p, pos:Vector2, tam:Vector2, c:Color):
	var r := ColorRect.new()
	r.position = pos
	r.size = tam
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	return r

func rotulo(p,txt:String,pos:Vector2,tam:Vector2,px:int=20,centrar:bool=false):
	var l := Label.new()
	l.position = pos
	l.size = tam
	l.text = txt
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centrar: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font",letra)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",crema)
	l.add_theme_constant_override("outline_size",4)
	l.add_theme_color_override("font_outline_color",Color(0,0,0,.9))
	p.add_child(l)
	return l

func boton(p,txt:String,y:float,fn:Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = Vector2(380,y)
	b.size = Vector2(392,45)
	b.add_theme_font_override("font",letra)
	b.add_theme_font_size_override("font_size",20)
	b.pressed.connect(fn)
	p.add_child(b)
	return b

func montar(juego):
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	letra.font_names = PackedStringArray(["Menlo","Consolas","DejaVu Sans Mono","monospace"])
	reloj = rotulo(self,"03:17",Vector2(36,20),Vector2(148,35),21)
	atajo = rotulo(self,"[Tab]  Ronda",Vector2(826,20),Vector2(292,35),17)
	atajo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	centro = rect(self,Vector2(573,321),Vector2(6,6),Color("#1b1610aa"))
	cruz = rect(centro,Vector2.ONE,Vector2(4,4),crema)
	prompt = rotulo(self,"",Vector2(90,369),Vector2(972,36),20,true)
	texto = rotulo(self,"",Vector2(18,529),Vector2(1116,81),20,true)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel = rect(self,Vector2.ZERO,Vector2(1152,648),Color("#06080bd8"))
	titulo = rotulo(panel,"",Vector2(84,56),Vector2(984,50),28,true)
	titulo.modulate = naranja
	parrafo = rotulo(panel,"",Vector2(222,125),Vector2(719,380),20)
	parrafo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	video = TextureRect.new()
	video.position = Vector2(296,115)
	video.size = Vector2(560,420)
	video.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_child(video)
	rotulo(panel,"[E]   Volver",Vector2(0,557),Vector2(1152,37),18,true)
	cerrar()
	menu = rect(self,Vector2.ZERO,Vector2(1152,648),Color("#06090ceb"))
	menu.visible = false
	rotulo(menu,"TURNO NOCHE",Vector2(0,36),Vector2(1152,66),45,true)
	rotulo(menu,"Despertame a las tres y media    /    Prueba 0.4",Vector2(0,101),Vector2(1152,32),17,true).modulate = naranja
	seguir = boton(menu,"Volver al turno",158,func(): juego.poner_pausa(false))
	boton_ajustes = boton(menu,"Ajustes",214,juego.ajustes.abrir)
	boton(menu,"Volver a la caja",270,func(): juego.cerrar(); juego.nico.inicio(); juego.poner_pausa(false))
	boton(menu,"Volver al título",326,func(): juego.salir(true))
	boton(menu,"Salir",382,func(): juego.salir())
	boton(menu,"F1    Panel de desarrollo",579,func():
		if juego.dev: juego.dev.abrir())
	rotulo(menu,"WASD   Caminar     Shift   Apurar     Mouse   Mirar     E o clic   Usar o agarrar\nCon algo en la mano:   Clic   Tirar (sostenido con herramientas)     Clic der.   Mirar y girar     R   Usar     Q   Dejar\nC   Celular    Tab   Turno     F11   Pantalla completa     Esc   Pausa",Vector2(0,452),Vector2(1152,103),17,true)

func foco(a):
	prompt.text = "[E]  " + str(a.get_meta("prompt")) if is_instance_valid(a) else ""
	cruz.color = naranja if prompt.text else crema

func aviso(txt:String, segundos:float=3.0):
	tiempo = segundos
	texto.text = txt
	texto.modulate.a = 1.0

func _process(dt):
	if not menu.visible and not panel.visible:
		tiempo = maxf(0,tiempo-dt)
		texto.modulate.a = minf(1.0,tiempo*4)

func leer(t:String,txt:String,imagen=null):
	titulo.text = t
	parrafo.text = txt
	panel.visible = true
	centro.visible = false
	texto.visible = false
	prompt.visible = false
	video.visible = imagen!=null
	video.texture = imagen

func cerrar():
	panel.visible = false
	centro.visible = true
	texto.visible = true
	prompt.visible = true
