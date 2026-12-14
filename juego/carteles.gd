extends RefCounted
## Generado por herramientas/carteles.py: no editar a mano.
## Carteles pintados en texturas/carteles.png: celda UV, tamaño en metros, brillo de la emisión (0 apagado),
## si recorta por alfa (pintura sobre pared, chapa con esquinas) y puntos en metros desde el centro (+y arriba).
const Copy = preload("res://copy.gd")
const CARTELES := {
	"gomeria_frente":{"uv":Rect2(0.003906,0.774414,0.749023,0.071289),"tam":Vector2(6.5,0.62),"luz":0.0,"recorte":false,"puntos":{}},
	"gomeria_costado":{"uv":Rect2(0.003906,0.593750,0.578613,0.090820),"tam":Vector2(3.95,0.62),"luz":0.0,"recorte":true,"puntos":{}},
	"gomeria_cerrado":{"uv":Rect2(0.761719,0.366211,0.229492,0.102539),"tam":Vector2(1.12,0.5),"luz":0.0,"recorte":true,"puntos":{}},
	"gomeria_pizarra":{"uv":Rect2(0.169922,0.366211,0.268555,0.170898),"tam":Vector2(1.1,0.7),"luz":0.0,"recorte":false,"puntos":{}},
	"gomeria_balansur":{"uv":Rect2(0.590332,0.593750,0.246094,0.082031),"tam":Vector2(0.72,0.24),"luz":0.0,"recorte":true,"puntos":{}},
	"gomeria_almanaque":{"uv":Rect2(0.003906,0.003906,0.247070,0.354492),"tam":Vector2(0.46,0.66),"luz":0.0,"recorte":false,"puntos":{"dia_marcado":Vector2(-0.1695,-0.2020)}},
	"gomeria_mundial":{"uv":Rect2(0.258789,0.003906,0.253906,0.351562),"tam":Vector2(0.52,0.72),"luz":0.0,"recorte":false,"puntos":{}},
	"banos":{"uv":Rect2(0.003906,0.929688,0.279297,0.055664),"tam":Vector2(2.2,0.44),"luz":0.35,"recorte":false,"puntos":{}},
	"deposito":{"uv":Rect2(0.689453,0.853516,0.229492,0.061523),"tam":Vector2(1.12,0.3),"luz":0.0,"recorte":false,"puntos":{}},
	"servicio":{"uv":Rect2(0.486328,0.853516,0.195312,0.066406),"tam":Vector2(1.0,0.34),"luz":0.0,"recorte":true,"puntos":{}},
	"envases":{"uv":Rect2(0.003906,0.692383,0.222656,0.074219),"tam":Vector2(1.2,0.4),"luz":0.0,"recorte":true,"puntos":{}},
	"salida":{"uv":Rect2(0.003906,0.853516,0.205078,0.068359),"tam":Vector2(0.84,0.28),"luz":0.45,"recorte":false,"puntos":{}},
	"luz":{"uv":Rect2(0.760742,0.774414,0.117188,0.070312),"tam":Vector2(0.2,0.12),"luz":0.0,"recorte":true,"puntos":{}},
	"no_tirar_papeles":{"uv":Rect2(0.003906,0.366211,0.158203,0.219727),"tam":Vector2(0.36,0.5),"luz":0.0,"recorte":false,"puntos":{}},
	"planilla_tanques":{"uv":Rect2(0.780273,0.003906,0.184570,0.254883),"tam":Vector2(0.21,0.29),"luz":0.0,"recorte":false,"puntos":{}},
	"descanso":{"uv":Rect2(0.216797,0.853516,0.261719,0.068359),"tam":Vector2(2.06,0.54),"luz":0.0,"recorte":false,"puntos":{}},
	"ruta_km":{"uv":Rect2(0.520508,0.003906,0.251953,0.281250),"tam":Vector2(0.86,0.96),"luz":0.0,"recorte":true,"puntos":{}},
	"contenedor":{"uv":Rect2(0.446289,0.366211,0.307617,0.114746),"tam":Vector2(1.5,0.56),"luz":0.0,"recorte":true,"puntos":{}},
	"boca_super":{"uv":Rect2(0.234375,0.692383,0.151367,0.073242),"tam":Vector2(0.62,0.3),"luz":0.0,"recorte":true,"puntos":{}},
	"boca_gasoil":{"uv":Rect2(0.393555,0.692383,0.151367,0.073242),"tam":Vector2(0.62,0.3),"luz":0.0,"recorte":true,"puntos":{}},
}

## Lo que dice cada cartel, desde el guion (para quien lo lea en voz alta o lo busque).
static func leyenda(id:String) -> String:
	match id:
		"gomeria_frente": return Copy.t("cartel.gomeria_cruce")+"\n"+Copy.t("cartel.gomeria_cubiertas")
		"gomeria_costado": return Copy.t("cartel.parches_camaras_balanceo")
		"gomeria_cerrado": return Copy.t("cartel.cerrado")+"\n"+Copy.t("cartel.guardia_shop")
		"gomeria_pizarra": return Copy.t("cartel.parche_8_000")
		"gomeria_balansur": return Copy.t("cartel.balansur_86")+"\n"+Copy.t("cartel.industria_argentina")
		"gomeria_almanaque": return Copy.t("cartel.repuestos_sur")+"\n"+Copy.t("cartel.noviembre_2006")
		"gomeria_mundial": return Copy.t("cartel.alemania_2006")+"\n"+Copy.t("cartel.fixture")
		"banos": return Copy.t("cartel.banos")
		"deposito": return Copy.t("cartel.deposito")+"\n"+Copy.t("cartel.solo_personal")
		"servicio": return Copy.t("cartel.servicio")+"\n"+Copy.t("cartel.solo_personal")
		"envases": return Copy.t("cartel.envases")
		"salida": return Copy.t("cartel.salida")
		"luz": return Copy.t("cartel.luz")
		"no_tirar_papeles": return Copy.t("cartel.no_tirar_papeles")
		"planilla_tanques": return Copy.t("cartel.tanques")
		"descanso": return Copy.t("cartel.descanso")
		"ruta_km": return Copy.t("cartel.ruta_nacional")+"\n"+Copy.t("cartel.rn_3")+"\n"+Copy.t("cartel.km_412")+"\n"+Copy.t("cartel.vialidad")
		"contenedor": return Copy.t("cartel.municipalidad")+"\n"+Copy.t("cartel.no_arrojar_escombros")
		"boca_super": return Copy.t("cartel.super")
		"boca_gasoil": return Copy.t("cartel.gasoil")
	return ""
