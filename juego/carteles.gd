extends RefCounted
## Generado por herramientas/carteles.py: no editar a mano.
## Carteles pintados en texturas/carteles.png: celda UV, tamaño en metros, brillo de la emisión (0 apagado),
## si recorta por alfa (pintura sobre pared, chapa con esquinas) y puntos en metros desde el centro (+y arriba).
const Copy = preload("res://copy.gd")
const CARTELES := {
	"gomeria_frente":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.366211, 0.749023, 0.071289),
		"tam": Vector2(6.5, 0.62),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"gomeria_costado":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.445312, 0.578613, 0.090820),
		"tam": Vector2(3.95, 0.62),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"gomeria_cerrado":
	{
		"pagina": 0,
		"uv": Rect2(0.485352, 0.624023, 0.229492, 0.102539),
		"tam": Vector2(1.12, 0.5),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"gomeria_pizarra":
	{
		"pagina": 0,
		"uv": Rect2(0.590332, 0.445312, 0.268555, 0.170898),
		"tam": Vector2(1.1, 0.7),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"gomeria_balansur":
	{
		"pagina": 0,
		"uv": Rect2(0.722656, 0.624023, 0.246094, 0.082031),
		"tam": Vector2(0.72, 0.24),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"gomeria_almanaque":
	{
		"pagina": 0,
		"uv": Rect2(0.265625, 0.003906, 0.247070, 0.354492),
		"tam": Vector2(0.46, 0.66),
		"luz": 0.0,
		"recorte": false,
		"puntos": {"dia_marcado": Vector2(-0.1695, -0.2020)}
	},
	"gomeria_mundial":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.003906, 0.253906, 0.351562),
		"tam": Vector2(0.52, 0.72),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"banos":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.742676, 0.279297, 0.055664),
		"tam": Vector2(2.2, 0.44),
		"luz": 0.35,
		"recorte": false,
		"puntos": {}
	},
	"deposito":
	{
		"pagina": 0,
		"uv": Rect2(0.485352, 0.734375, 0.229492, 0.061523),
		"tam": Vector2(1.12, 0.3),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"servicio":
	{
		"pagina": 0,
		"uv": Rect2(0.291016, 0.803711, 0.195312, 0.066406),
		"tam": Vector2(1.0, 0.34),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"envases":
	{
		"pagina": 0,
		"uv": Rect2(0.722656, 0.713867, 0.222656, 0.074219),
		"tam": Vector2(1.2, 0.4),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"salida":
	{
		"pagina": 0,
		"uv": Rect2(0.722656, 0.795898, 0.205078, 0.068359),
		"tam": Vector2(0.84, 0.28),
		"luz": 0.45,
		"recorte": false,
		"puntos": {}
	},
	"luz":
	{
		"pagina": 0,
		"uv": Rect2(0.845703, 0.872070, 0.117188, 0.070312),
		"tam": Vector2(0.2, 0.12),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"no_tirar_papeles":
	{
		"pagina": 0,
		"uv": Rect2(0.319336, 0.543945, 0.158203, 0.219727),
		"tam": Vector2(0.36, 0.5),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"planilla_tanques":
	{
		"pagina": 0,
		"uv": Rect2(0.780273, 0.003906, 0.184570, 0.254883),
		"tam": Vector2(0.21, 0.29),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"descanso":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.666504, 0.261719, 0.068359),
		"tam": Vector2(2.06, 0.54),
		"luz": 0.0,
		"recorte": false,
		"puntos": {}
	},
	"ruta_km":
	{
		"pagina": 0,
		"uv": Rect2(0.520508, 0.003906, 0.251953, 0.281250),
		"tam": Vector2(0.86, 0.96),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"contenedor":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.543945, 0.307617, 0.114746),
		"tam": Vector2(1.5, 0.56),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"boca_super":
	{
		"pagina": 0,
		"uv": Rect2(0.686523, 0.872070, 0.151367, 0.073242),
		"tam": Vector2(0.62, 0.3),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"boca_gasoil":
	{
		"pagina": 0,
		"uv": Rect2(0.494141, 0.874512, 0.151367, 0.073242),
		"tam": Vector2(0.62, 0.3),
		"luz": 0.0,
		"recorte": true,
		"puntos": {}
	},
	"obras_banquina":
	{
		"pagina": 1,
		"uv": Rect2(0.552734, 0.585938, 0.234375, 0.131836),
		"tam": Vector2(1.6, 0.9),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"velocidad_80":
	{
		"pagina": 1,
		"uv": Rect2(0.121094, 0.814941, 0.120117, 0.120117),
		"tam": Vector2(0.82, 0.82),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"velocidad_60":
	{
		"pagina": 1,
		"uv": Rect2(0.738770, 0.815430, 0.120117, 0.120117),
		"tam": Vector2(0.82, 0.82),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"destinos":
	{
		"pagina": 1,
		"uv": Rect2(0.341797, 0.187500, 0.304688, 0.165039),
		"tam": Vector2(2.4, 1.3),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"cola_coca_ruta":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.003906, 0.375000, 0.175781),
		"tam": Vector2(6.4, 3.0),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"semillas_ruta":
	{
		"pagina": 1,
		"uv": Rect2(0.386719, 0.003906, 0.375000, 0.175781),
		"tam": Vector2(6.4, 3.0),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"pintada_aguante":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.744629, 0.273438, 0.062500),
		"tam": Vector2(1.4, 0.32),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"pintada_sergio":
	{
		"pagina": 1,
		"uv": Rect2(0.249023, 0.937988, 0.164062, 0.053223),
		"tam": Vector2(0.8, 0.26),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"pintada_pareja":
	{
		"pagina": 1,
		"uv": Rect2(0.866699, 0.815430, 0.123047, 0.069824),
		"tam": Vector2(0.6, 0.34),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"pintada_chiquito":
	{
		"pagina": 1,
		"uv": Rect2(0.432617, 0.928711, 0.212891, 0.046875),
		"tam": Vector2(1.0, 0.22),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"horario_veloz":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.814941, 0.109375, 0.143555),
		"tam": Vector2(0.32, 0.42),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"molino_sosa":
	{
		"pagina": 1,
		"uv": Rect2(0.249023, 0.859863, 0.175781, 0.070312),
		"tam": Vector2(1.0, 0.4),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"se_vende_campo":
	{
		"pagina": 1,
		"uv": Rect2(0.291016, 0.476562, 0.253906, 0.139648),
		"tam": Vector2(2.0, 1.1),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"paraje_tala":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.476562, 0.279297, 0.126953),
		"tam": Vector2(2.2, 1.0),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"loteo_tala":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.187500, 0.330078, 0.165039),
		"tam": Vector2(2.6, 1.3),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"prohibido_basura":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.611328, 0.241211, 0.114258),
		"tam": Vector2(1.9, 0.9),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"bienvenidos_tala":
	{
		"pagina": 1,
		"uv": Rect2(0.552734, 0.476562, 0.304688, 0.101562),
		"tam": Vector2(2.4, 0.8),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"almacen_primos":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.415039, 0.742188, 0.053711),
		"tam": Vector2(7.6, 0.55),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"chapa_cola_coca":
	{
		"pagina": 1,
		"uv": Rect2(0.285156, 0.744629, 0.156250, 0.107422),
		"tam": Vector2(0.8, 0.55),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"afiche_ramirez":
	{
		"pagina": 1,
		"uv": Rect2(0.769531, 0.003906, 0.193359, 0.257812),
		"tam": Vector2(0.9, 1.2),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"remis_techo":
	{
		"pagina": 1,
		"uv": Rect2(0.653320, 0.943359, 0.164062, 0.046875),
		"tam": Vector2(0.7, 0.2),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"remises_tala":
	{
		"pagina": 1,
		"uv": Rect2(0.496582, 0.725586, 0.234375, 0.093750),
		"tam": Vector2(1.5, 0.6),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"club_km412":
	{
		"pagina": 1,
		"uv": Rect2(0.003906, 0.360352, 0.937500, 0.046875),
		"tam": Vector2(10.0, 0.5),
		"luz": 0.22,
		"recorte": false,
		"puntos": {}
	},
	"capilla_misa":
	{
		"pagina": 1,
		"uv": Rect2(0.252930, 0.624023, 0.235840, 0.112793),
		"tam": Vector2(1.15, 0.55),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"fin_asfalto":
	{
		"pagina": 1,
		"uv": Rect2(0.738770, 0.725586, 0.218750, 0.082031),
		"tam": Vector2(1.6, 0.6),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"propiedad_privada":
	{
		"pagina": 1,
		"uv": Rect2(0.449219, 0.827148, 0.146484, 0.093750),
		"tam": Vector2(0.5, 0.32),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"frente_tala":
	{
		"pagina": 0,
		"uv": Rect2(0.494141, 0.803711, 0.184570, 0.062988),
		"tam": Vector2(2.7, 0.92),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"frente_kiosco":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.860840, 0.245117, 0.046875),
		"tam": Vector2(2.3, 0.44),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"frente_miel":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.915527, 0.234375, 0.046875),
		"tam": Vector2(2.1, 0.42),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"frente_picadas":
	{
		"pagina": 0,
		"uv": Rect2(0.003906, 0.806152, 0.255859, 0.046875),
		"tam": Vector2(2.4, 0.44),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"granja_tala":
	{
		"pagina": 0,
		"uv": Rect2(0.256836, 0.877930, 0.124512, 0.054199),
		"tam": Vector2(1.7, 0.74),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
	"tablas_precio":
	{
		"pagina": 0,
		"uv": Rect2(0.389160, 0.877930, 0.090820, 0.052734),
		"tam": Vector2(0.62, 0.36),
		"luz": 0.22,
		"recorte": true,
		"puntos": {}
	},
}


## Lo que dice cada cartel, desde el guion (para quien lo lea en voz alta o lo busque).
static func leyenda(id: String) -> String:
	match id:
		"gomeria_frente":
			return Copy.t("cartel.gomeria_cruce") + "\n" + Copy.t("cartel.gomeria_cubiertas")
		"gomeria_costado":
			return Copy.t("cartel.parches_camaras_balanceo")
		"gomeria_cerrado":
			return Copy.t("cartel.cerrado") + "\n" + Copy.t("cartel.guardia_shop")
		"gomeria_pizarra":
			return Copy.t("cartel.pizarra_gomeria")
		"gomeria_balansur":
			return Copy.t("cartel.balansur_86") + "\n" + Copy.t("cartel.industria_argentina")
		"gomeria_almanaque":
			return Copy.t("cartel.repuestos_sur") + "\n" + Copy.t("cartel.noviembre_2006")
		"gomeria_mundial":
			return Copy.t("cartel.alemania_2006") + "\n" + Copy.t("cartel.fixture")
		"banos":
			return Copy.t("cartel.banos")
		"deposito":
			return Copy.t("cartel.deposito") + "\n" + Copy.t("cartel.solo_personal")
		"servicio":
			return Copy.t("cartel.servicio") + "\n" + Copy.t("cartel.solo_personal")
		"envases":
			return Copy.t("cartel.envases")
		"salida":
			return Copy.t("cartel.salida")
		"luz":
			return Copy.t("cartel.luz")
		"no_tirar_papeles":
			return Copy.t("cartel.no_tirar_papeles")
		"planilla_tanques":
			return Copy.t("cartel.tanques")
		"descanso":
			return Copy.t("cartel.descanso")
		"ruta_km":
			return (
				Copy.t("cartel.ruta_nacional")
				+ "\n"
				+ Copy.t("cartel.rn")
				+ "\n"
				+ Copy.t("cartel.km")
				+ "\n"
				+ Copy.t("cartel.vialidad")
			)
		"contenedor":
			return Copy.t("cartel.municipalidad") + "\n" + Copy.t("cartel.no_arrojar_escombros")
		"boca_super":
			return Copy.t("cartel.super")
		"boca_gasoil":
			return Copy.t("cartel.gasoil")
		"obras_banquina":
			return Copy.t("afueras.cartel.obras") + "\n" + Copy.t("afueras.cartel.obras_pie")
		"velocidad_80":
			return Copy.t("afueras.cartel.velocidad_80")
		"velocidad_60":
			return Copy.t("afueras.cartel.velocidad_60")
		"destinos":
			return Copy.t("afueras.cartel.destinos")
		"cola_coca_ruta":
			return Copy.t("afueras.cartel.cola_coca") + "\n" + Copy.t("afueras.cartel.cola_coca_bajada")
		"semillas_ruta":
			return Copy.t("afueras.cartel.semillas") + "\n" + Copy.t("afueras.cartel.semillas_bajada")
		"pintada_aguante":
			return Copy.t("afueras.cartel.aguante")
		"pintada_sergio":
			return Copy.t("afueras.cartel.sergio_89")
		"pintada_pareja":
			return Copy.t("afueras.cartel.pareja_2004")
		"pintada_chiquito":
			return Copy.t("afueras.cartel.chiquito_volve")
		"horario_veloz":
			return Copy.t("afueras.cartel.veloz") + "\n" + Copy.t("afueras.cartel.veloz_horario")
		"molino_sosa":
			return Copy.t("afueras.cartel.molino") + "\n" + Copy.t("afueras.cartel.molino_pie")
		"se_vende_campo":
			return Copy.t("afueras.cartel.se_vende")
		"paraje_tala":
			return Copy.t("afueras.cartel.pueblo") + "\n" + Copy.t("afueras.cartel.pueblo_pie")
		"loteo_tala":
			return Copy.t("afueras.cartel.loteo")
		"prohibido_basura":
			return Copy.t("afueras.cartel.basura") + "\n" + Copy.t("afueras.cartel.basura_pie")
		"bienvenidos_tala":
			return Copy.t("afueras.cartel.bienvenidos") + "\n" + Copy.t("afueras.cartel.fiesta")
		"almacen_primos":
			return Copy.t("afueras.cartel.almacen")
		"chapa_cola_coca":
			return Copy.t("afueras.cartel.cola_coca")
		"afiche_ramirez":
			return (
				Copy.t("afueras.cartel.afiche_anio")
				+ "\n"
				+ Copy.t("afueras.cartel.afiche")
				+ "\n"
				+ Copy.t("afueras.cartel.afiche_lista")
			)
		"remis_techo":
			return Copy.t("afueras.cartel.remis")
		"remises_tala":
			return Copy.t("afueras.cartel.remises")
		"club_km412":
			return Copy.t("afueras.cartel.club")
		"capilla_misa":
			return Copy.t("afueras.cartel.capilla") + "\n" + Copy.t("afueras.cartel.misa")
		"fin_asfalto":
			return Copy.t("afueras.cartel.fin_asfalto")
		"propiedad_privada":
			return Copy.t("afueras.cartel.propiedad_privada")
		"frente_tala":
			return Copy.t("afueras.cartel.frente_tala") + "\n" + Copy.t("afueras.cartel.frente_tala_pie")
		"frente_kiosco":
			return Copy.t("afueras.cartel.frente_kiosco") + "\n" + Copy.t("afueras.cartel.frente_kiosco_pie")
		"frente_miel":
			return Copy.t("afueras.cartel.frente_miel") + "\n" + Copy.t("afueras.cartel.frente_miel_pie")
		"frente_picadas":
			return Copy.t("afueras.cartel.frente_picadas") + "\n" + Copy.t("afueras.cartel.frente_picadas_pie")
		"granja_tala":
			return Copy.t("afueras.cartel.granja") + "\n" + Copy.t("afueras.cartel.granja_pie")
		"tablas_precio":
			return Copy.t("afueras.cartel.tablas") + "\n" + Copy.t("afueras.cartel.tablas_precio")
	return ""
