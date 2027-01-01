extends Node3D

# V294: Isla del Archimago compacta y guardia del jefe contra bordes.
# Conserva V231: horno medieval fabricable, colocable, guardable e interactivo para cocinar carne con madera como combustible.
# V203: armaduras de hierro, oro y obsidiana con ranuras y protección contra daño.
# Conserva V202: respawn de castillo/islas, semilla de fuego y domesticación exclusiva de dragones de fuego.\n# V200: fabricación dividida por estaciones y categorías; mochila ordenada por materiales, minerales, comida y equipo.
# Conserva V199: Man-at-arms GLB, antorcha con luz, retiro del pack Yeti/Dino y 10% de báculo arcano.

const CAPACIDAD_AGUA_V186: int = 10
const RESERVA_POZO_AGUA_V186: int = 12
const MODO_PRUEBA_ISLA_FUEGO_V171: bool = false
const MODO_GUARDADO_DESACTIVADO_V185: bool = false

# V68: feedback de daño, IA agresiva de dragones, fauna y audio espacial.
var mezcla_movimiento_v47: float = 0.0
var mezcla_carrera_v47: float = 0.0

# ECLIPSE FRONTIER - VERSION 44 | BIOMAS Y PAISAJES DE MUNDO ABIERTO

var jugador: CharacterBody3D
var colision_jugador_v206: CollisionShape3D = null
var forma_jugador_v206: CapsuleShape3D = null
var jugador_agachado_v206: bool = false
var tecla_ctrl_agacharse_v207: bool = false
const ALTURA_JUGADOR_NORMAL_V206: float = 1.8
const ALTURA_JUGADOR_AGACHADO_V206: float = 1.12
var camara: Camera3D
var luz: DirectionalLight3D
var interfaz: CanvasLayer
var estado: Label
var barra_objetivo: Label
var barra_recurso: ProgressBar
var aviso: Label
var panel: Panel
var mano: Node3D
var brazo_izq_ref: Node3D
var brazo_der_ref: Node3D
var mano_izq_ref: Node3D
var mano_der_ref: Node3D
var dedos_izq_ref: Array[Node3D] = []
var dedos_der_ref: Array[Node3D] = []
var pulgar_izq_ref: Node3D
var pulgar_der_ref: Node3D
var cuerpo_ref: Node3D
var modelo_jugador_v199: Node3D = null
var animador_jugador_v199: AnimationPlayer = null
# V220: referencias y pose base del brazo derecho del esqueleto real de Villager.
var skeleton_brazo_jugador_v220: Skeleton3D = null
var hueso_brazo_superior_v220: int = -1
var hueso_antebrazo_v220: int = -1
var hueso_mano_v220: int = -1
var pose_base_brazo_superior_v220: Quaternion = Quaternion.IDENTITY
var pose_base_antebrazo_v220: Quaternion = Quaternion.IDENTITY
var pose_base_mano_v220: Quaternion = Quaternion.IDENTITY
var brazo_esqueleto_animado_v220: bool = false
var golpe_objetivo_pendiente_v221: Node3D = null
var golpe_tipo_pendiente_v221: String = ""
var golpe_dano_pendiente_v221: int = 0
var golpe_resuelto_v221: bool = false
const PROGRESO_IMPACTO_GOLPE_V221: float = 0.43
var animacion_idle_jugador_v199: String = ""
var animacion_caminar_jugador_v199: String = ""
var animacion_correr_jugador_v199: String = ""
var animacion_interaccion_jugador_v217: String = ""
var gesto_recoleccion_activo_v217: bool = false
var filtro_inventario_categoria_v223: String = "TODO"
var pierna_izq_ref: Node3D
var pierna_der_ref: Node3D
var reloj_animacion = 0.0
var balanceo_golpe = 0.0
var tiempo_golpe = -1.0
var duracion_golpe = 0.62
var impulso_camara = 0.0
var reloj_reposo = 0.0
var impacto_visual_pendiente = false
var posicion_impacto_pendiente = Vector3.ZERO
var tipo_impacto_pendiente = ""
var barra_vida: ProgressBar
var barra_energia: ProgressBar
var barra_hambre: ProgressBar
var barra_sed: ProgressBar
var barra_cansancio: ProgressBar
var flash_danio: ColorRect
var reloj_flash_danio = 0.0
var intensidad_flash_danio = 0.0
var mapa_hud
var barra_rapida: HBoxContainer
var ranuras_rapidas: Array[PanelContainer] = []
var etiquetas_rapidas: Array[Label] = []
# V134: reserva de energía ampliada para recorrer el mapa grande.
var energia = 250.0
var energia_max = 250.0
var objetos_mapa: Array[Vector3] = []
var centros_islas: Array[Vector3] = []
var mapa_abierto = false

# V169: punto persistente de reaparición, actualizado al activar un Altar de Vínculo.
var punto_reaparicion_v169: Vector3 = Vector3(0, 2, 0)
var hay_altar_vinculo_activo_v169: bool = false
var posicion_altar_vinculo_activo_v169: Vector3 = Vector3.ZERO

class MiniMapa extends Control:
	var jugador_ref: Node3D
	var puntos: Array[Vector3] = []
	var islas: Array[Vector3] = []
	var grande = false

	func _draw():
		var area = size
		var fondo = Rect2(Vector2.ZERO, area)
		var color_fondo = Color("#17485b") if grande else Color("#17251f")
		var color_tierra = Color("#6b9657") if grande else Color("#345b3c")
		draw_rect(fondo, color_fondo, true)
		draw_rect(Rect2(Vector2(5, 5), area - Vector2(10, 10)), color_tierra, true)

		var centro = area * 0.5
		var escala = 0.29 if grande else 2.0

		if grande:
			var tam_continente = Vector2(960.0, 960.0) * escala
			draw_rect(Rect2(centro - tam_continente * 0.5, tam_continente), Color("#6b9657"), true)
			for isla_pos in islas:
				var punto_isla = centro + Vector2(isla_pos.x, isla_pos.z) * escala
				draw_circle(punto_isla, 27.0, Color("#927f63"))
				draw_circle(punto_isla, 23.0, Color("#719957"))

		for i in range(1, 5):
			var x = area.x * i / 5.0
			var y = area.y * i / 5.0
			draw_line(Vector2(x, 7), Vector2(x, area.y - 7), Color(0.72, 0.82, 0.66, 0.13), 1.0)
			draw_line(Vector2(7, y), Vector2(area.x - 7, y), Color(0.72, 0.82, 0.66, 0.13), 1.0)

		var posicion_flecha = centro
		if jugador_ref != null and is_instance_valid(jugador_ref):
			var pos_j = jugador_ref.global_position
			var referencia = Vector2.ZERO if grande else Vector2(pos_j.x, pos_j.z)
			for punto in puntos:
				var delta = Vector2(punto.x, punto.z) - referencia
				var dibujar = centro + delta * escala
				if fondo.has_point(dibujar):
					draw_circle(dibujar, 4.0 if grande else 2.5, Color("#8fc46b"))
					draw_circle(dibujar, 1.5, Color("#d7edb5"))
			if grande:
				posicion_flecha = centro + Vector2(pos_j.x, pos_j.z) * escala

		var flecha = PackedVector2Array([
			posicion_flecha + Vector2(0, -9),
			posicion_flecha + Vector2(6, 7),
			posicion_flecha + Vector2(0, 4),
			posicion_flecha + Vector2(-6, 7)
		])
		draw_colored_polygon(flecha, Color("#ffd34e"))
		draw_circle(posicion_flecha, 3.0, Color.WHITE)
		draw_rect(fondo, Color("#b8c9a8"), false, 2.0)


var velocidad = 5.0
var sensibilidad = 0.002
var vida = 100.0
var vida_max = 100.0
var hambre = 100.0
var sed = 100.0
var cansancio = 100.0
var cansancio_max = 100.0
var fuerza = 1
var resistencia = 1
var nivel = 1
var xp = 0
var monedas = 0
var noches = 0
var tiempo = 0.0
var duracion = 720.0
var noche = false
var terminado = false
var muriendo = false
var reapareciendo = false
var reloj_muerte = 0.0
var reloj_reaparicion = 0.0
var duracion_animacion_muerte = 1.65
var duracion_animacion_reaparicion = 1.10
var tiempo_proteccion_reaparicion = 0.0
var camara_posicion_muerte = Vector3(0, 0.65, 0)
var camara_rotacion_muerte = Vector3.ZERO
var camara_posicion_reaparicion = Vector3(0, 0.42, 0)
var camara_rotacion_reaparicion = Vector3(-0.24, 0, 0.42)
var pantalla_muerte: Control
var fondo_muerte: ColorRect
var panel_muerte: PanelContainer
var titulo_muerte: Label
var detalle_muerte: Label
var boton_reaparecer: Button
var menu = ""
var equipado = "Manos"
var aviso_reloj = 0.0
var hud_reloj = 0.0
var accion_pendiente = ""
var objetivo_venta: Node3D
var objetivo_fogata: Node3D
var objetivo_horno_v231: Node3D = null
var cofre_actual: Node3D
var dragones: Array[Node3D] = []
var dragon_companero: Node3D = null
var dragon_montado = false
var reloj_ataque_dragones = 0.0
var nubes: Array[Node3D] = []
var sol_visual: Node3D
var luna_visual_v153: Node3D
var aldeas_v153: Array[Node3D] = []
var aldeanos_v153: Array[CharacterBody3D] = []
var cache_glb_aldea_v153: Dictionary = {}
var indice_glb_decoracion_aldea_v154: Array = []
var indice_glb_decoracion_aldea_v154_listo: bool = false
var indice_glb_modelos_v155: Array = []
var indice_glb_modelos_v155_listo: bool = false
var barco_montado = false
var barco_actual: StaticBody3D = null
var en_cueva = false
var posicion_exterior_cueva = Vector3.ZERO
var mina_interior_creada = false
var nivel_mina_actual = 0
var estacion_fabricacion = ""
var en_escalera_v103 = false
var nadando = false
var profundidad_nado_oceano_v185: float = 0.0
var salto_agua_activo_v119 = false
var tiempo_ahogo = 0.0
var aviso_ahogo_mostrado = false
var chaleco_salvavidas = false
var aletas_nado = false
var zonas_lago: Array[Dictionary] = []
var segmentos_rio: Array[Dictionary] = []
var zonas_tierra_segura: Array[Dictionary] = []
var reloj_rescate_void_v244: float = 0.0
var audio_ambiente: AudioStreamPlayer
var audio_musica_ambiente: AudioStreamPlayer
var musica_ambiente_habilitada = true
var sonidos_cache: Dictionary = {}
var tipo_ambiente_actual = ""
var sonido_habilitado = true
var reloj_sonido_animales = 0.0
var reloj_sonido_pasos = 0.0
var reloj_sonido_enemigo = 0.0
var reloj_sonido_fuego = 0.0
var tiburones: Array[Node3D] = []
var barcos_oceano_v185: Array[Node3D] = []
var aviso_modelo_tiburon_v185: bool = false
var aviso_modelo_barco_v185: bool = false
var magos: Array[Node3D] = []
# V202: tiempos de reaparición persistentes; avanzan durante juego activo.
var respawn_castillos_v202: Dictionary = {}
var respawn_magos_v202: Dictionary = {}
var fuentes_danio_fuego: Array[Node3D] = []
var fuentes_danio_contacto: Array[Node3D] = []
var zonas_lava: Array[Dictionary] = []
var siguiendo_caida = false
var altura_maxima_caida = 0.0
var colision_nado_desactivada = false
var reloj_danio_ahogo = 0.0
var reloj_aviso_peligro = 0.0
var amuleto_proteccion = false
# Excavación libre del terreno con pala. Cada celda se puede excavar una sola vez.
var ultimo_punto_objetivo = Vector3.ZERO
var ultimo_normal_objetivo = Vector3.UP
var celdas_suelo_excavadas: Dictionary = {}

# OPTIMIZACIÓN: calidad, culling de objetos lejanos y reutilización de mallas.
# Por defecto arranca en BAJO para equipos modestos.
var calidad_grafica = 0 # 0 = Bajo, 1 = Medio, 2 = Alto
var selector_calidad_menu: OptionButton
var nodos_culling: Array[Node3D] = []
var reloj_culling = 0.0
var reloj_peligros_opt = 0.0
var reloj_audio_opt = 0.0
var reloj_ia_opt = 0.0
var nodos_visibles_activos = 0
var indice_culling_v125 = 0
var visibles_ciclo_culling_v125 = 0
var etiqueta_rendimiento: Label
var mostrar_rendimiento = false
var reloj_rendimiento = 0.0
var malla_esfera_compartida: SphereMesh
var mallas_caja_compartidas: Dictionary = {}
var mallas_cilindro_compartidas: Dictionary = {}
var malla_cobertura_bioma: ArrayMesh
var material_suelo_continente_v113: ShaderMaterial = null

# Recursos visuales compartidos para reducir draw calls y memoria.
var materiales_compartidos: Dictionary = {}
# V128: rutas GLB de castillos encontradas en assets/models (incluye subcarpetas).
var cache_rutas_modelos_castillo_v128: Dictionary = {}
var material_agua_oceano: ShaderMaterial
var material_agua_lagos: ShaderMaterial
var material_cielo_visual: ProceduralSkyMaterial
var entorno_visual: Environment

# Menú principal y opciones persistentes.
var juego_iniciado = false
var juego_pausado = false
var capa_menu_principal: CanvasLayer
var raiz_menu_principal: Control
var tarjeta_menu_principal: PanelContainer
var contenido_menu_principal: VBoxContainer
var estado_menu_principal = "inicio"
var regreso_opciones = "inicio"
var volumen_general = 0.80
var resolucion_seleccionada = Vector2i(1280, 720)
var pantalla_completa = false
var resoluciones_disponibles: Array[Vector2i] = [
	Vector2i(1024, 576),
	Vector2i(1152, 648),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]
var etiqueta_volumen_menu: Label
var selector_resolucion_menu: OptionButton
var check_pantalla_completa_menu: CheckButton
const MAX_JUGADORES_ONLINE_V139 = 4
var semilla_mundo_v139: int = 0
var datos_carga_pendiente_v139: Dictionary = {}
var slot_carga_pendiente_v139: int = 0
var nueva_partida_pendiente_v139: bool = false

var inventario = {
	"Madera": 0,
	"Piedra": 0,
	"Fibra": 0,
	"Carne": 0,
	"Carne cocida": 0,
	"Bayas": 0,
	"Agua": 0,
	"Hierro": 0,
	"Cobre": 0,
	"Oro": 0,
	"Cuero": 0,
	"Plumas": 0,
	"Flechas": 0,
	"Pescado": 0,
	"Cristal dracónico": 0,
	"Perlas": 0,
	"Esencia arcana": 0,
	"Cristal lunar": 0,
	"Obsidiana": 0,
	"Hongos": 0,
	"Hierbas medicinales": 0,
	"Flores lunares": 0,
	"Resina": 0,
	"Cuerda": 0,
	"Mesa de carpintería": 0,
	"Yunque": 0,
	"Mesa de construcción": 0,
	"Horno": 0,
	"Escalera de madera": 0,
	"Escalera de cuerda": 0,
	"Puente de madera": 0,
	"Puente colgante": 0,
	"Altar de Vínculo": 0,
	"Semilla de dragón de fuego": 0
}

var herramientas = ["Manos"]
var armadura_equipo_v203: Dictionary = {"Casco": "", "Pechera": "", "Pantalones": "", "Botas": ""}
var defensa_armadura_v203: int = 0
var datos_armadura_v203: Dictionary = {
	# Progresión de defensa: cobre < hierro < oro < dracónico < lunar < arcano < obsidiana.
	"Casco de cobre": {"slot": "Casco", "defensa": 1},
	"Pechera de cobre": {"slot": "Pechera", "defensa": 2},
	"Pantalones de cobre": {"slot": "Pantalones", "defensa": 2},
	"Botas de cobre": {"slot": "Botas", "defensa": 1},
	"Casco de hierro": {"slot": "Casco", "defensa": 2},
	"Pechera de hierro": {"slot": "Pechera", "defensa": 4},
	"Pantalones de hierro": {"slot": "Pantalones", "defensa": 3},
	"Botas de hierro": {"slot": "Botas", "defensa": 1},
	"Casco de oro": {"slot": "Casco", "defensa": 3},
	"Pechera de oro": {"slot": "Pechera", "defensa": 5},
	"Pantalones de oro": {"slot": "Pantalones", "defensa": 3},
	"Botas de oro": {"slot": "Botas", "defensa": 2},
	"Casco de cristal dracónico": {"slot": "Casco", "defensa": 3},
	"Pechera de cristal dracónico": {"slot": "Pechera", "defensa": 6},
	"Pantalones de cristal dracónico": {"slot": "Pantalones", "defensa": 5},
	"Botas de cristal dracónico": {"slot": "Botas", "defensa": 2},
	"Casco de cristal lunar": {"slot": "Casco", "defensa": 4},
	"Pechera de cristal lunar": {"slot": "Pechera", "defensa": 7},
	"Pantalones de cristal lunar": {"slot": "Pantalones", "defensa": 5},
	"Botas de cristal lunar": {"slot": "Botas", "defensa": 3},
	"Casco arcano": {"slot": "Casco", "defensa": 5},
	"Pechera arcana": {"slot": "Pechera", "defensa": 8},
	"Pantalones arcanos": {"slot": "Pantalones", "defensa": 6},
	"Botas arcanas": {"slot": "Botas", "defensa": 3},
	"Casco de obsidiana": {"slot": "Casco", "defensa": 5},
	"Pechera de obsidiana": {"slot": "Pechera", "defensa": 9},
	"Pantalones de obsidiana": {"slot": "Pantalones", "defensa": 7},
	"Botas de obsidiana": {"slot": "Botas", "defensa": 4}
}
var ultimo_golpe = -1000

var recetas = {
	"Hacha madera": {"Madera": 5, "Fibra": 2},
	"Hacha piedra": {"Madera": 3, "Piedra": 4},
	"Hacha hierro": {"Madera": 3, "Hierro": 4},
	"Pico madera": {"Madera": 6, "Fibra": 2},
	"Pico piedra": {"Madera": 3, "Piedra": 5},
	"Pico hierro": {"Madera": 3, "Hierro": 4},
	"Puerta": {"Madera": 6},
	"Pared": {"Madera": 5},
	"Suelo": {"Madera": 4},
	"Fogata": {"Madera": 4, "Piedra": 4},
	"Horno": {"Madera": 10, "Piedra": 18, "Hierro": 3},
	"Arco": {"Madera": 8, "Fibra": 6},
	"Flechas x5": {"Madera": 2, "Piedra": 2, "Plumas": 3},
	"Espada de madera": {"Madera": 7, "Fibra": 2},
	"Espada de piedra": {"Madera": 3, "Piedra": 8},
	"Espada de cobre": {"Madera": 2, "Cobre": 8},
	"Espada de hierro": {"Madera": 2, "Hierro": 7},
	"Espada de oro": {"Madera": 2, "Oro": 8},
	"Espada de cristal dracónico": {"Madera": 2, "Cristal dracónico": 6, "Hierro": 2},
	"Espada de cristal lunar": {"Madera": 2, "Cristal lunar": 6, "Cristal dracónico": 2},
	"Espada arcana": {"Madera": 2, "Esencia arcana": 8, "Cristal lunar": 2},
	"Espada de obsidiana": {"Madera": 2, "Obsidiana": 8, "Esencia arcana": 1},
	"Pala": {"Madera": 5, "Fibra": 4},
	"Antorcha": {"Madera": 4, "Fibra": 2},
	"Barco": {"Madera": 28, "Fibra": 12, "Hierro": 2},
	"Chaleco salvavidas": {"Fibra": 12, "Cuero": 4},
	"Aletas": {"Fibra": 8, "Cuero": 3},
	"Báculo arcano": {"Madera": 12, "Cristal dracónico": 2, "Esencia arcana": 4},
	"Amuleto de protección": {"Cuero": 5, "Cristal lunar": 2, "Esencia arcana": 3},
	"Casco de cobre": {"Cobre": 5, "Cuero": 2},
	"Pechera de cobre": {"Cobre": 9, "Cuero": 4},
	"Pantalones de cobre": {"Cobre": 6, "Cuero": 3},
	"Botas de cobre": {"Cobre": 3, "Cuero": 2},
	"Casco de hierro": {"Hierro": 5, "Cuero": 2},
	"Pechera de hierro": {"Hierro": 10, "Cuero": 4},
	"Pantalones de hierro": {"Hierro": 7, "Cuero": 3},
	"Botas de hierro": {"Hierro": 4, "Cuero": 2},
	"Casco de oro": {"Oro": 5, "Cuero": 2},
	"Pechera de oro": {"Oro": 10, "Cuero": 4},
	"Pantalones de oro": {"Oro": 7, "Cuero": 3},
	"Botas de oro": {"Oro": 4, "Cuero": 2},
	"Casco de cristal dracónico": {"Cristal dracónico": 5, "Cuero": 3},
	"Pechera de cristal dracónico": {"Cristal dracónico": 10, "Cuero": 5},
	"Pantalones de cristal dracónico": {"Cristal dracónico": 7, "Cuero": 4},
	"Botas de cristal dracónico": {"Cristal dracónico": 4, "Cuero": 3},
	"Casco de cristal lunar": {"Cristal lunar": 5, "Cuero": 3},
	"Pechera de cristal lunar": {"Cristal lunar": 10, "Cuero": 5},
	"Pantalones de cristal lunar": {"Cristal lunar": 7, "Cuero": 4},
	"Botas de cristal lunar": {"Cristal lunar": 4, "Cuero": 3},
	"Casco arcano": {"Esencia arcana": 5, "Cristal lunar": 2, "Cuero": 3},
	"Pechera arcana": {"Esencia arcana": 10, "Cristal lunar": 4, "Cuero": 5},
	"Pantalones arcanos": {"Esencia arcana": 7, "Cristal lunar": 3, "Cuero": 4},
	"Botas arcanas": {"Esencia arcana": 4, "Cristal lunar": 2, "Cuero": 3},
	"Casco de obsidiana": {"Obsidiana": 5, "Cuero": 3},
	"Pechera de obsidiana": {"Obsidiana": 10, "Cuero": 5},
	"Pantalones de obsidiana": {"Obsidiana": 7, "Cuero": 4},
	"Botas de obsidiana": {"Obsidiana": 4, "Cuero": 3},
	"Poción curativa": {"Hierbas medicinales": 3, "Hongos": 2, "Agua": 1},
	"Mesa de carpintería": {"Madera": 16, "Fibra": 4, "Piedra": 6},
	"Yunque": {"Madera": 8, "Piedra": 18, "Hierro": 8},
	"Mesa de construcción": {"Madera": 18, "Piedra": 10, "Fibra": 8},
	"Cuerda x2": {"Fibra": 3},
	"Escalera de madera": {"Madera": 8},
	"Escalera de cuerda": {"Madera": 6, "Cuerda": 4},
	"Puente de madera": {"Madera": 14, "Cuerda": 2},
	"Puente colgante": {"Madera": 18, "Cuerda": 8},
	"Altar de Vínculo": {"Madera": 10, "Piedra": 18, "Esencia arcana": 4, "Cristal lunar": 2}
}

var desbloqueados = {}
var mejoras = {}
var contador_enemigos_noche_v187: int = 0
var enemigos = []
var animales = []
var vendedores = []

var danos = {
	"Manos": 2,
	"Piedra": 5,
	"Hacha madera": 6,
	"Hacha piedra": 10,
	"Hacha hierro": 16,
	"Pico madera": 4,
	"Pico piedra": 8,
	"Pico hierro": 14,
	"Espada de madera": 8,
	"Espada de piedra": 13,
	"Espada de cobre": 18,
	"Espada de hierro": 24,
	"Espada de oro": 27,
	"Espada de cristal dracónico": 31,
	"Espada de cristal lunar": 34,
	"Espada arcana": 38,
	"Espada de obsidiana": 42,
	"Espada del guardián": 38,
	"Arco": 18,
	"Pala": 7,
	"Báculo arcano": 28
}


func _posicion_spawn_isla_sombra_v242() -> Vector3:
	# Punto fijo sobre la plataforma de llegada de la Isla de las Sombras.
	return Vector3(-916.0, 1.84, -918.0)


func _posicion_spawn_isla_archimago_v286() -> Vector3:
	var centro_spawn_archimago_v288: Vector3 = get_meta("archimago_centro_superficie_v288", Vector3(900.0, 0.0, 900.0))
	var altura_spawn_archimago_v291 = float(get_meta("archimago_superficie_minima_v288", 150.0))
	return Vector3(centro_spawn_archimago_v288.x, altura_spawn_archimago_v291 + 60.0, centro_spawn_archimago_v288.z)

func _ajustar_jugador_inicio_isla_archimago_v286(nodo: Node3D) -> void:
	# V288: el punto de aparición se resuelve únicamente contra el trimesh del GLB.
	if nodo == null or not is_instance_valid(nodo):
		return
	await _ajustar_nodo_sobre_isla_archimago_v288(nodo, _desplazamiento_spawn_jugador_archimago_v288())

func _posicion_spawn_prueba_isla_fuego_v171() -> Vector3:
	# V185: punto de prueba sobre la isla costera nueva, lejos de las escaleras y del volcán.
	return Vector3(900.0, 2.8, -930.0)

func _configurar_agacharse_v209() -> void:
	var accion = "agacharse_v209"
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)
	var evento_ctrl_logico = InputEventKey.new()
	evento_ctrl_logico.keycode = KEY_CTRL
	if not InputMap.action_has_event(accion, evento_ctrl_logico):
		InputMap.action_add_event(accion, evento_ctrl_logico)
	var evento_ctrl_fisico = InputEventKey.new()
	evento_ctrl_fisico.physical_keycode = KEY_CTRL
	if not InputMap.action_has_event(accion, evento_ctrl_fisico):
		InputMap.action_add_event(accion, evento_ctrl_fisico)
	print("ECLIPSE V209: acción agacharse configurada con Ctrl izquierdo.")


func _ready():
	_configurar_agacharse_v209()
	cargar_opciones()
	for receta_armadura_v203 in datos_armadura_v203.keys():
		desbloqueados[str(receta_armadura_v203)] = true
	if not MODO_GUARDADO_DESACTIVADO_V185:
		_preparar_carga_inicio_v139()
		nueva_partida_pendiente_v139 = FileAccess.file_exists("user://pending_new_game_v139.txt")
	else:
		# No leemos ni sobrescribimos los archivos de guardado durante esta prueba.
		datos_carga_pendiente_v139 = {}
		slot_carga_pendiente_v139 = 0
		nueva_partida_pendiente_v139 = false
		_borrar_carga_pendiente_v139()
		_borrar_nueva_partida_pendiente_v139()
	if semilla_mundo_v139 <= 0:
		semilla_mundo_v139 = int(Time.get_ticks_usec() % 2000000000)
		if semilla_mundo_v139 <= 0:
			semilla_mundo_v139 = 1
	seed(semilla_mundo_v139)
	crear_mundo()
	crear_colision_terreno_sin_lagos_v117()
	aplicar_calidad_grafica()
	crear_jugador()
	crear_interfaz()
	crear_audio_juego()
	desbloquear()
	crear_menu_principal()
	get_viewport().size_changed.connect(actualizar_layout_resolucion)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mostrar_aviso("E: interactuar/barco | WASD: mover/nadar | ESPACIO: subir | CTRL: agacharse / bucear en agua | SHIFT: acelerar | ESC: pausa | F3: FPS")
	if MODO_PRUEBA_ISLA_FUEGO_V171:
		iniciar_juego()
		mostrar_aviso("MODO DE PRUEBA: apareciste en la Isla de Fuego.")
	elif not datos_carga_pendiente_v139.is_empty():
		var posicion_guardada_v198 = _vector3_guardado_v139(datos_carga_pendiente_v139.get("posicion_jugador", []), Vector3(0, 2, 0))
		var rotacion_guardada_v198 = _vector3_guardado_v139(datos_carga_pendiente_v139.get("rotacion_jugador", []), Vector3.ZERO)
		_aplicar_guardado_v139(datos_carga_pendiente_v139)
		_borrar_carga_pendiente_v139()
		iniciar_juego()
		call_deferred("_restaurar_transform_jugador_cargado_v198", posicion_guardada_v198, rotacion_guardada_v198)
		print("ECLIPSE V198: slot=%d | posición guardada=%s" % [slot_carga_pendiente_v139, str(posicion_guardada_v198)])
		mostrar_aviso("Partida cargada. Restaurando tu ubicación guardada.")
	elif nueva_partida_pendiente_v139:
		_borrar_nueva_partida_pendiente_v139()
		iniciar_juego()
		mostrar_aviso("¡Bienvenido! Apareciste en la Isla del Archimago.")

func crear_menu_principal():
	capa_menu_principal = CanvasLayer.new()
	capa_menu_principal.name = "MenuPrincipal"
	capa_menu_principal.layer = 30
	add_child(capa_menu_principal)

	raiz_menu_principal = Control.new()
	raiz_menu_principal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz_menu_principal.mouse_filter = Control.MOUSE_FILTER_STOP
	capa_menu_principal.add_child(raiz_menu_principal)

	var fondo = ColorRect.new()
	fondo.color = Color(0.012, 0.018, 0.025, 0.62)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz_menu_principal.add_child(fondo)

	# Bandas decorativas sobrias para que el menú tenga identidad propia.
	var franja_superior = ColorRect.new()
	franja_superior.color = Color("#526f54")
	franja_superior.anchor_right = 1.0
	franja_superior.offset_bottom = 5
	raiz_menu_principal.add_child(franja_superior)
	var franja_inferior = ColorRect.new()
	franja_inferior.color = Color("#526f54")
	franja_inferior.anchor_top = 1.0
	franja_inferior.anchor_right = 1.0
	franja_inferior.anchor_bottom = 1.0
	franja_inferior.offset_top = -5
	raiz_menu_principal.add_child(franja_inferior)

	var centro = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz_menu_principal.add_child(centro)

	tarjeta_menu_principal = PanelContainer.new()
	tarjeta_menu_principal.custom_minimum_size = Vector2(470, 0)
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.055, 0.075, 0.085, 0.98)
	estilo.set_border_width_all(2)
	estilo.border_color = Color("#718a73")
	estilo.set_corner_radius_all(14)
	estilo.content_margin_left = 34
	estilo.content_margin_right = 34
	estilo.content_margin_top = 30
	estilo.content_margin_bottom = 30
	tarjeta_menu_principal.add_theme_stylebox_override("panel", estilo)
	centro.add_child(tarjeta_menu_principal)

	contenido_menu_principal = VBoxContainer.new()
	contenido_menu_principal.add_theme_constant_override("separation", 12)
	tarjeta_menu_principal.add_child(contenido_menu_principal)
	mostrar_pagina_menu("inicio")
	_preparar_visual_menu_v139(false)


func _preparar_visual_menu_v139(visible_en_juego: bool):
	if interfaz != null:
		interfaz.visible = visible_en_juego
	for visual in [mano, brazo_izq_ref, brazo_der_ref, cuerpo_ref]:
		if visual != null and is_instance_valid(visual):
			visual.visible = visible_en_juego


func limpiar_contenido_menu():
	if contenido_menu_principal == null:
		return
	for hijo in contenido_menu_principal.get_children():
		contenido_menu_principal.remove_child(hijo)
		hijo.queue_free()


func agregar_titulo_menu(texto: String, tamano: int = 30):
	var titulo = Label.new()
	titulo.text = texto
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", tamano)
	titulo.add_theme_color_override("font_color", Color("#f0e8d4"))
	contenido_menu_principal.add_child(titulo)
	return titulo


func agregar_boton_menu(texto: String, accion: Callable):
	var boton = Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(330, 46)
	boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boton.add_theme_font_size_override("font_size", 16)
	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#252f36")
	normal.border_color = Color("#816b45")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	var hover = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#39443f")
	hover.border_color = Color("#d0ad69")
	var pressed = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#171f24")
	boton.add_theme_stylebox_override("normal", normal)
	boton.add_theme_stylebox_override("hover", hover)
	boton.add_theme_stylebox_override("pressed", pressed)
	boton.add_theme_stylebox_override("disabled", normal)
	boton.add_theme_color_override("font_color", Color("#f1e5c9"))
	boton.add_theme_color_override("font_hover_color", Color("#fff5d9"))
	contenido_menu_principal.add_child(boton)
	boton.pressed.connect(accion)
	return boton


func mostrar_pagina_menu(pagina: String):
	estado_menu_principal = pagina
	if raiz_menu_principal == null:
		return
	raiz_menu_principal.show()
	limpiar_contenido_menu()
	etiqueta_volumen_menu = null
	selector_resolucion_menu = null
	selector_calidad_menu = null
	check_pantalla_completa_menu = null

	match pagina:
		"inicio":
			agregar_titulo_menu("ECLIPSE FRONTIER", 36)
			var subtitulo = Label.new()
			subtitulo.text = "SUPERVIVENCIA  •  EXPLORACIÓN  •  FANTASÍA OSCURA"
			subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			subtitulo.add_theme_font_size_override("font_size", 11)
			subtitulo.add_theme_color_override("font_color", Color("#c0b18e"))
			contenido_menu_principal.add_child(subtitulo)
			var separador = Control.new()
			separador.custom_minimum_size.y = 10
			contenido_menu_principal.add_child(separador)
			agregar_boton_menu("NUEVA PARTIDA", Callable(self, "nueva_partida_v139"))
			if not MODO_GUARDADO_DESACTIVADO_V185:
				if hay_guardado_slot_v139(1):
					agregar_boton_menu("CONTINUAR", Callable(self, "cargar_partida_v139").bind(1))
				agregar_boton_menu("CARGAR PARTIDA", Callable(self, "abrir_cargar_partida_v139"))
			agregar_boton_menu("MULTIJUGADOR  ·  HASTA 4 JUGADORES", Callable(self, "abrir_multijugador_v139"))
			agregar_boton_menu("OPCIONES", Callable(self, "abrir_opciones_inicio"))
			agregar_boton_menu("SALIR", Callable(self, "salir_del_juego"))
			var version = Label.new()
			version.text = "VERSIÓN 203  ·  ARMADURAS Y RESPAWNS"
			version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			version.add_theme_font_size_override("font_size", 10)
			version.add_theme_color_override("font_color", Color("#9b927f"))
			contenido_menu_principal.add_child(version)
			var nota = Label.new()
			nota.text = "Mundo de supervivencia • Día y noche • Exploración"
			nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nota.add_theme_font_size_override("font_size", 10)
			nota.add_theme_color_override("font_color", Color("#89938f"))
			contenido_menu_principal.add_child(nota)

		"cargar", "guardar":
			if MODO_GUARDADO_DESACTIVADO_V185:
				agregar_titulo_menu("GUARDADO DESACTIVADO DURANTE LA PRUEBA", 22)
				agregar_boton_menu("VOLVER", Callable(self, "volver_menu_v139"))
				return
			agregar_titulo_menu("CARGAR PARTIDA" if pagina == "cargar" else "GUARDAR PARTIDA", 28)
			var nota_slots = Label.new()
			nota_slots.text = "Elegí uno de los tres espacios de partida."
			nota_slots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nota_slots.add_theme_font_size_override("font_size", 11)
			nota_slots.add_theme_color_override("font_color", Color("#b6b19e"))
			contenido_menu_principal.add_child(nota_slots)
			for slot in range(1, 4):
				var existe = hay_guardado_slot_v139(slot)
				var texto_slot = "PARTIDA %d  ·  %s" % [slot, "GUARDADA" if existe else "VACÍA"]
				var accion_slot = Callable(self, "cargar_partida_v139").bind(slot) if pagina == "cargar" else Callable(self, "guardar_partida_slot_desde_menu_v139").bind(slot)
				var boton_slot = agregar_boton_menu(texto_slot, accion_slot)
				boton_slot.disabled = pagina == "cargar" and not existe
			agregar_boton_menu("VOLVER", Callable(self, "volver_menu_v139"))

		"multijugador":
			agregar_titulo_menu("MODO COOPERATIVO", 28)
			var estado_online = Label.new()
			estado_online.text = "LÍMITE PLANEADO: %d JUGADORES\n\nEl modo online todavía no está implementado.\nPrimero terminaremos el guardado local;\ndespués sincronizaremos jugadores, mundo e inventarios." % MAX_JUGADORES_ONLINE_V139
			estado_online.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			estado_online.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			estado_online.add_theme_font_size_override("font_size", 13)
			estado_online.add_theme_color_override("font_color", Color("#ded3b7"))
			contenido_menu_principal.add_child(estado_online)
			agregar_boton_menu("VOLVER", Callable(self, "volver_menu_v139"))

		"opciones_inicio", "opciones_pausa":
			agregar_titulo_menu("OPCIONES", 28)
			var texto_audio = Label.new()
			texto_audio.text = "VOLUMEN GENERAL: %d%%" % int(round(volumen_general * 100.0))
			texto_audio.add_theme_font_size_override("font_size", 14)
			texto_audio.add_theme_color_override("font_color", Color("#e0e6dc"))
			contenido_menu_principal.add_child(texto_audio)
			etiqueta_volumen_menu = texto_audio
			var slider = HSlider.new()
			slider.min_value = 0.0
			slider.max_value = 100.0
			slider.step = 1.0
			slider.value = volumen_general * 100.0
			slider.custom_minimum_size = Vector2(340, 28)
			contenido_menu_principal.add_child(slider)
			slider.value_changed.connect(cambiar_volumen_general)

			var check_musica = CheckButton.new()
			check_musica.text = "Música ambiental suave"
			check_musica.button_pressed = musica_ambiente_habilitada
			check_musica.add_theme_font_size_override("font_size", 14)
			contenido_menu_principal.add_child(check_musica)
			check_musica.toggled.connect(cambiar_musica_ambiente)

			var etiqueta_calidad = Label.new()
			etiqueta_calidad.text = "CALIDAD GRÁFICA"
			etiqueta_calidad.add_theme_font_size_override("font_size", 14)
			etiqueta_calidad.add_theme_color_override("font_color", Color("#e0e6dc"))
			contenido_menu_principal.add_child(etiqueta_calidad)
			selector_calidad_menu = OptionButton.new()
			selector_calidad_menu.custom_minimum_size = Vector2(340, 40)
			selector_calidad_menu.add_item("BAJO - MEJOR RENDIMIENTO")
			selector_calidad_menu.add_item("MEDIO - EQUILIBRADO")
			selector_calidad_menu.add_item("ALTO - MÁS EXIGENTE")
			selector_calidad_menu.select(clampi(calidad_grafica, 0, 2))
			contenido_menu_principal.add_child(selector_calidad_menu)
			selector_calidad_menu.item_selected.connect(cambiar_calidad_grafica)

			var etiqueta_video = Label.new()
			etiqueta_video.text = "RESOLUCIÓN DE VENTANA"
			etiqueta_video.add_theme_font_size_override("font_size", 14)
			etiqueta_video.add_theme_color_override("font_color", Color("#e0e6dc"))
			contenido_menu_principal.add_child(etiqueta_video)
			selector_resolucion_menu = OptionButton.new()
			selector_resolucion_menu.custom_minimum_size = Vector2(340, 40)
			for resolucion in resoluciones_disponibles:
				selector_resolucion_menu.add_item("%d x %d" % [resolucion.x, resolucion.y])
			var indice_resolucion = resoluciones_disponibles.find(resolucion_seleccionada)
			selector_resolucion_menu.select(maxi(0, indice_resolucion))
			selector_resolucion_menu.disabled = pantalla_completa
			contenido_menu_principal.add_child(selector_resolucion_menu)
			selector_resolucion_menu.item_selected.connect(cambiar_resolucion)

			check_pantalla_completa_menu = CheckButton.new()
			check_pantalla_completa_menu.text = "Pantalla completa"
			check_pantalla_completa_menu.button_pressed = pantalla_completa
			check_pantalla_completa_menu.add_theme_font_size_override("font_size", 14)
			contenido_menu_principal.add_child(check_pantalla_completa_menu)
			check_pantalla_completa_menu.toggled.connect(cambiar_pantalla_completa)

			var nota = Label.new()
			nota.text = "Los cambios se guardan automáticamente.\nEn pantalla completa se usa la resolución del monitor."
			nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nota.add_theme_font_size_override("font_size", 11)
			nota.add_theme_color_override("font_color", Color("#9eaaa2"))
			contenido_menu_principal.add_child(nota)
			var pagina_volver = "inicio" if pagina == "opciones_inicio" else "pausa"
			agregar_boton_menu("VOLVER", Callable(self, "volver_desde_opciones").bind(pagina_volver))

		"pausa":
			agregar_titulo_menu("JUEGO EN PAUSA", 28)
			agregar_boton_menu("CONTINUAR", Callable(self, "reanudar_juego"))
			if not MODO_GUARDADO_DESACTIVADO_V185:
				agregar_boton_menu("GUARDAR PARTIDA", Callable(self, "abrir_guardar_partida_v139"))
				agregar_boton_menu("GUARDAR Y SALIR AL MENÚ", Callable(self, "guardar_y_salir_v139"))
			else:
				var nota_guardado_v185 = Label.new()
				nota_guardado_v185.text = "GUARDADO TEMPORALMENTE DESACTIVADO"
				nota_guardado_v185.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				nota_guardado_v185.add_theme_font_size_override("font_size", 10)
				nota_guardado_v185.add_theme_color_override("font_color", Color("#c8a978"))
				contenido_menu_principal.add_child(nota_guardado_v185)
			agregar_boton_menu("OPCIONES", Callable(self, "abrir_opciones_pausa"))
			agregar_boton_menu("SALIR AL ESCRITORIO", Callable(self, "salir_del_juego"))
			var nota_pausa = Label.new()
			nota_pausa.text = "ESC para volver al juego"
			nota_pausa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nota_pausa.add_theme_font_size_override("font_size", 11)
			nota_pausa.add_theme_color_override("font_color", Color("#9eaaa2"))
			contenido_menu_principal.add_child(nota_pausa)


func iniciar_juego():
	juego_iniciado = true
	juego_pausado = false
	_preparar_visual_menu_v139(true)
	if raiz_menu_principal != null:
		raiz_menu_principal.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if audio_ambiente != null:
		audio_ambiente.stream_paused = false
	if audio_musica_ambiente != null:
		audio_musica_ambiente.stream_paused = false
	mostrar_aviso("¡Bienvenido a Eclipse Frontier! Explorá, construí y sobreviví.")


func reanudar_juego():
	juego_pausado = false
	if raiz_menu_principal != null:
		raiz_menu_principal.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if audio_ambiente != null:
		audio_ambiente.stream_paused = false
	if audio_musica_ambiente != null:
		audio_musica_ambiente.stream_paused = false


func abrir_opciones_inicio():
	regreso_opciones = "inicio"
	mostrar_pagina_menu("opciones_inicio")


func abrir_opciones_pausa():
	regreso_opciones = "pausa"
	mostrar_pagina_menu("opciones_pausa")


func volver_desde_opciones(pagina: String):
	mostrar_pagina_menu(pagina)


func salir_del_juego():
	if juego_iniciado and not MODO_GUARDADO_DESACTIVADO_V185:
		guardar_partida_v139(1)
	guardar_opciones()
	get_tree().quit()

func nueva_partida_v139():
	_borrar_carga_pendiente_v139()
	var archivo_nueva = FileAccess.open("user://pending_new_game_v139.txt", FileAccess.WRITE)
	if archivo_nueva == null:
		mostrar_aviso("No se pudo iniciar una partida nueva.")
		return
	archivo_nueva.store_string("1")
	archivo_nueva.close()
	get_tree().reload_current_scene()


func _borrar_nueva_partida_pendiente_v139():
	var ruta = "user://pending_new_game_v139.txt"
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))


func abrir_cargar_partida_v139():
	mostrar_pagina_menu("cargar")


func abrir_guardar_partida_v139():
	mostrar_pagina_menu("guardar")


func abrir_multijugador_v139():
	mostrar_pagina_menu("multijugador")


func volver_menu_v139():
	mostrar_pagina_menu("pausa" if juego_iniciado else "inicio")


func guardar_partida_slot_desde_menu_v139(slot: int):
	if guardar_partida_v139(slot):
		mostrar_aviso("Partida %d guardada correctamente." % slot)
		mostrar_pagina_menu("pausa")


func guardar_y_salir_v139():
	if guardar_partida_v139(1):
		juego_iniciado = false
		juego_pausado = false
		if audio_ambiente != null:
			audio_ambiente.stream_paused = true
		if audio_musica_ambiente != null:
			audio_musica_ambiente.stream_paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_preparar_visual_menu_v139(false)
		mostrar_pagina_menu("inicio")


func _ruta_guardado_v139(slot: int) -> String:
	return "user://saves/partida_%d.json" % clampi(slot, 1, 3)


func hay_guardado_slot_v139(slot: int) -> bool:
	return FileAccess.file_exists(_ruta_guardado_v139(slot))


func _leer_guardado_v139(slot: int) -> Dictionary:
	var ruta = _ruta_guardado_v139(slot)
	if not FileAccess.file_exists(ruta):
		return {}
	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		push_warning("V139: no se pudo abrir la partida guardada: " + ruta)
		return {}
	var contenido = archivo.get_as_text()
	archivo.close()
	var resultado = JSON.parse_string(contenido)
	if resultado is Dictionary:
		return resultado
	push_warning("V139: el archivo de guardado no contiene datos válidos.")
	return {}


func _leer_slot_pendiente_v139() -> int:
	var ruta = "user://pending_load_v139.txt"
	if not FileAccess.file_exists(ruta):
		return 0
	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		return 0
	var valor = int(archivo.get_as_text().strip_edges())
	archivo.close()
	return clampi(valor, 0, 3)


func _borrar_carga_pendiente_v139():
	var ruta = "user://pending_load_v139.txt"
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))


func _preparar_carga_inicio_v139():
	slot_carga_pendiente_v139 = _leer_slot_pendiente_v139()
	if slot_carga_pendiente_v139 > 0:
		datos_carga_pendiente_v139 = _leer_guardado_v139(slot_carga_pendiente_v139)
		if not datos_carga_pendiente_v139.is_empty():
			semilla_mundo_v139 = int(datos_carga_pendiente_v139.get("semilla_mundo", 0))


func cargar_partida_v139(slot: int):
	if MODO_GUARDADO_DESACTIVADO_V185:
		mostrar_aviso("La carga de partidas está pausada durante la prueba de Isla de Fuego.")
		return
	var datos = _leer_guardado_v139(slot)
	if datos.is_empty():
		mostrar_aviso("No hay datos válidos en esa partida.")
		return
	var archivo = FileAccess.open("user://pending_load_v139.txt", FileAccess.WRITE)
	if archivo == null:
		mostrar_aviso("No se pudo preparar la carga de la partida.")
		return
	archivo.store_string(str(slot))
	archivo.close()
	_borrar_nueva_partida_pendiente_v139()
	var posicion_a_cargar_v194 = _vector3_guardado_v139(datos.get("posicion_jugador", []), Vector3.ZERO)
	print("ECLIPSE V194: solicitado cargar slot %d | posición guardada=%s" % [slot, str(posicion_a_cargar_v194)])
	get_tree().reload_current_scene()


func guardar_partida_v139(slot: int) -> bool:
	if MODO_GUARDADO_DESACTIVADO_V185:
		return false
	if jugador == null or not is_instance_valid(jugador):
		push_warning("V139: no se puede guardar porque el jugador todavía no está listo.")
		return false
	var carpeta = ProjectSettings.globalize_path("user://saves")
	var error_carpeta = DirAccess.make_dir_recursive_absolute(carpeta)
	if error_carpeta != OK and error_carpeta != ERR_ALREADY_EXISTS:
		push_warning("V139: no se pudo crear la carpeta de partidas.")
		return false

	var datos = {
		"version_guardado": 231,
		"fecha": Time.get_datetime_string_from_system(),
		"semilla_mundo": semilla_mundo_v139,
		"posicion_jugador": [jugador.global_position.x, jugador.global_position.y, jugador.global_position.z],
		"rotacion_jugador": [jugador.rotation.x, jugador.rotation.y, jugador.rotation.z],
		"rotacion_camara": [camara.rotation.x, camara.rotation.y, camara.rotation.z] if camara != null else [0.0, 0.0, 0.0],
		"vida": vida, "vida_max": vida_max,
		"energia": energia, "energia_max": energia_max,
		"hambre": hambre, "sed": sed,
		"cansancio": cansancio, "cansancio_max": cansancio_max,
		"fuerza": fuerza, "resistencia": resistencia,
		"nivel": nivel, "xp": xp, "monedas": monedas,
		"noches": noches, "tiempo": tiempo, "duracion": duracion, "noche": noche,
		"inventario": inventario.duplicate(true),
		"herramientas": herramientas.duplicate(),
		"equipado": equipado,
		"desbloqueados": desbloqueados.duplicate(true),
		"mejoras": mejoras.duplicate(true),
		"chaleco_salvavidas": chaleco_salvavidas,
		"aletas_nado": aletas_nado,
		"amuleto_proteccion": amuleto_proteccion,
		"hay_altar_vinculo_activo_v169": hay_altar_vinculo_activo_v169,
		"posicion_altar_vinculo_activo_v169": [posicion_altar_vinculo_activo_v169.x, posicion_altar_vinculo_activo_v169.y, posicion_altar_vinculo_activo_v169.z],
		"punto_reaparicion_v169": [punto_reaparicion_v169.x, punto_reaparicion_v169.y, punto_reaparicion_v169.z],
		"celdas_suelo_excavadas": celdas_suelo_excavadas.duplicate(true),
		"recursos_vivos": _capturar_recursos_vivos_v139(),
		"jefes_vivos": _capturar_jefes_vivos_v139(),
		"cofres": _capturar_cofres_v139(),
		"estructuras": _capturar_estructuras_v139(),
		"dragones_domesticados": _capturar_dragones_domesticados_v139(),
		"respawn_castillos_v202": respawn_castillos_v202.duplicate(true),
		"respawn_magos_v202": respawn_magos_v202.duplicate(true),
		"armadura_equipo_v203": armadura_equipo_v203.duplicate(true)
	}
	var archivo = FileAccess.open(_ruta_guardado_v139(slot), FileAccess.WRITE)
	if archivo == null:
		push_warning("V139: no se pudo crear el archivo de guardado.")
		return false
	archivo.store_string(JSON.stringify(datos, "\t"))
	archivo.close()
	return true


func _aplicar_guardado_v139(datos: Dictionary):
	if jugador == null or not is_instance_valid(jugador):
		return
	# V182: siempre se respeta la ubicación exacta registrada en el guardado.
	var posicion_guardada_v194 = _vector3_guardado_v139(datos.get("posicion_jugador", []), jugador.global_position)
	jugador.global_position = posicion_guardada_v194
	jugador.rotation = _vector3_guardado_v139(datos.get("rotacion_jugador", []), jugador.rotation)
	print("ECLIPSE V194: aplicando posición del guardado = ", posicion_guardada_v194)
	if camara != null:
		camara.rotation = _vector3_guardado_v139(datos.get("rotacion_camara", []), camara.rotation)
	jugador.velocity = Vector3.ZERO

	vida_max = float(datos.get("vida_max", vida_max))
	vida = clampf(float(datos.get("vida", vida)), 0.0, vida_max)
	energia_max = float(datos.get("energia_max", energia_max))
	energia = clampf(float(datos.get("energia", energia)), 0.0, energia_max)
	hambre = clampf(float(datos.get("hambre", hambre)), 0.0, 100.0)
	sed = clampf(float(datos.get("sed", sed)), 0.0, 100.0)
	cansancio_max = float(datos.get("cansancio_max", cansancio_max))
	cansancio = clampf(float(datos.get("cansancio", cansancio)), 0.0, cansancio_max)
	fuerza = int(datos.get("fuerza", fuerza))
	resistencia = int(datos.get("resistencia", resistencia))
	nivel = int(datos.get("nivel", nivel))
	xp = int(datos.get("xp", xp))
	monedas = int(datos.get("monedas", monedas))
	var castillos_guardados_v202 = datos.get("respawn_castillos_v202", {})
	respawn_castillos_v202 = castillos_guardados_v202.duplicate(true) if castillos_guardados_v202 is Dictionary else {}
	var magos_guardados_v202 = datos.get("respawn_magos_v202", {})
	respawn_magos_v202 = magos_guardados_v202.duplicate(true) if magos_guardados_v202 is Dictionary else {}
	var armadura_guardada_v203 = datos.get("armadura_equipo_v203", {})
	if armadura_guardada_v203 is Dictionary:
		armadura_equipo_v203 = armadura_guardada_v203.duplicate(true)
	_actualizar_defensa_armadura_v203()
	noches = int(datos.get("noches", noches))
	tiempo = float(datos.get("tiempo", tiempo))
	duracion = 720.0 # V160: día de 6 min + noche de 6 min, también para partidas antiguas.
	noche = bool(datos.get("noche", noche))

	var inventario_guardado = datos.get("inventario", {})
	if inventario_guardado is Dictionary:
		inventario = inventario_guardado.duplicate(true)
	var herramientas_guardadas = datos.get("herramientas", [])
	if herramientas_guardadas is Array and not herramientas_guardadas.is_empty():
		herramientas = herramientas_guardadas.duplicate()
	desbloqueados = datos.get("desbloqueados", desbloqueados).duplicate(true)
	mejoras = datos.get("mejoras", mejoras).duplicate(true)
	for receta_armadura_v203 in datos_armadura_v203.keys():
		desbloqueados[str(receta_armadura_v203)] = true
	equipado = str(datos.get("equipado", "Manos"))
	chaleco_salvavidas = bool(datos.get("chaleco_salvavidas", false))
	aletas_nado = bool(datos.get("aletas_nado", false))
	amuleto_proteccion = bool(datos.get("amuleto_proteccion", false))
	hay_altar_vinculo_activo_v169 = bool(datos.get("hay_altar_vinculo_activo_v169", false))
	posicion_altar_vinculo_activo_v169 = _vector3_guardado_v139(datos.get("posicion_altar_vinculo_activo_v169", []), Vector3.ZERO)
	punto_reaparicion_v169 = _vector3_guardado_v139(datos.get("punto_reaparicion_v169", []), Vector3(0, 2, 0))
	if not hay_altar_vinculo_activo_v169:
		punto_reaparicion_v169 = Vector3(0, 2, 0)
	# Las partidas anteriores a V169 reciben la nueva receta e inventario vacíos.
	inventario["Altar de Vínculo"] = int(inventario.get("Altar de Vínculo", 0))
	desbloqueados["Altar de Vínculo"] = true
	celdas_suelo_excavadas = datos.get("celdas_suelo_excavadas", {}).duplicate(true)

	_restaurar_recursos_vivos_v139(datos.get("recursos_vivos", []))
	_restaurar_jefes_vivos_v139(datos.get("jefes_vivos", []))
	_restaurar_cofres_v139(datos.get("cofres", []))
	_restaurar_estructuras_v139(datos.get("estructuras", []))
	_actualizar_estados_altares_v169()
	_restaurar_dragones_domesticados_v139(datos.get("dragones_domesticados", []))
	if equipado == "Manos" or danos.has(equipado) or herramientas.has(equipado):
		equipar(equipado)
	actualizar_barra_rapida()
	actualizar_hud()
	mostrar_aviso("Partida cargada. ¡Continuá tu aventura!")


func _restaurar_transform_jugador_cargado_v198(posicion: Vector3, rotacion: Vector3) -> void:
	# Esperar a que terminen de entrar al árbol la geometría, colisiones y el jugador.
	for ciclo_v198 in range(3):
		await get_tree().process_frame
		await get_tree().physics_frame
	if jugador == null or not is_instance_valid(jugador):
		push_error("V198: no se encontró el jugador para restaurar el guardado.")
		return
	# V289: algunos guardados de pruebas conservan el spawn antiguo del mapa central (0, 2, 0).
	# Solo esos guardados se trasladan a la Isla del Archimago; los demás conservan su ubicación.
	if not MODO_PRUEBA_ISLA_FUEGO_V171 and Vector2(posicion.x, posicion.z).length() < 250.0:
		await _ajustar_jugador_inicio_isla_archimago_v286(jugador)
		print("ECLIPSE V289: guardado antiguo migrado al spawn de la Isla del Archimago.")
		return
	jugador.global_position = posicion
	jugador.rotation = rotacion
	jugador.velocity = Vector3.ZERO
	jugador.force_update_transform()
	print("ECLIPSE V198: transform final restaurado | posición=", jugador.global_position, " | rotación=", jugador.rotation)


func _vector3_guardado_v139(valor: Variant, defecto: Vector3) -> Vector3:
	if valor is Array and valor.size() >= 3:
		return Vector3(float(valor[0]), float(valor[1]), float(valor[2]))
	return defecto


func _clave_recurso_v139(nodo: Node3D) -> String:
	var pos = nodo.global_position
	var tipo = str(nodo.get_meta("tipo", ""))
	var recurso = str(nodo.get_meta("recurso", ""))
	return "%s|%s|%.2f|%.2f|%.2f" % [tipo, recurso, pos.x, pos.y, pos.z]


func _capturar_recursos_vivos_v139() -> Array:
	var salida: Array = []
	_recorrer_captura_recursos_v139(self, salida)
	return salida


func _recorrer_captura_recursos_v139(nodo: Node, salida: Array):
	for hijo in nodo.get_children():
		if hijo is Node3D and hijo.has_meta("vida") and hijo.has_meta("recurso"):
			var recurso = hijo as Node3D
			var es_mineral_mina_v238 = str(recurso.get_meta("tipo", "")) == "mina" or bool(recurso.get_meta("mineral_hud_v235", false))
			# V238: el daño de las vetas no se guarda; al cargar una partida se regeneran completas.
			if not es_mineral_mina_v238:
				salida.append({"clave": _clave_recurso_v139(recurso), "vida": float(recurso.get_meta("vida"))})
		_recorrer_captura_recursos_v139(hijo, salida)


func _restaurar_recursos_vivos_v139(registros: Array):
	var estados: Dictionary = {}
	for registro in registros:
		if registro is Dictionary:
			estados[str(registro.get("clave", ""))] = float(registro.get("vida", 0.0))
	_recorrer_restauracion_recursos_v139(self, estados)


func _recorrer_restauracion_recursos_v139(nodo: Node, estados: Dictionary):
	for hijo in nodo.get_children():
		if hijo is Node3D and hijo.has_meta("vida") and hijo.has_meta("recurso"):
			var recurso = hijo as Node3D
			var es_mineral_mina_v238 = str(recurso.get_meta("tipo", "")) == "mina" or bool(recurso.get_meta("mineral_hud_v235", false))
			if es_mineral_mina_v238:
				# V238: una veta nunca carga HP viejo; siempre comienza al 100% de su resistencia.
				recurso.set_meta("vida", float(recurso.get_meta("vida_max", recurso.get_meta("vida", 1.0))))
			else:
				var clave = _clave_recurso_v139(recurso)
				if estados.has(clave):
					recurso.set_meta("vida", float(estados[clave]))
				else:
					recurso.queue_free()
		else:
			_recorrer_restauracion_recursos_v139(hijo, estados)


func _capturar_jefes_vivos_v139() -> Array:
	var salida: Array = []
	_recorrer_captura_jefes_v139(self, salida)
	return salida


func _recorrer_captura_jefes_v139(nodo: Node, salida: Array):
	for hijo in nodo.get_children():
		if hijo is Node3D and bool(hijo.get_meta("jefe", false)):
			salida.append({"indice": int(hijo.get_meta("indice_castillo_v139", -1)), "vida": float(hijo.get_meta("vida", 0.0))})
		_recorrer_captura_jefes_v139(hijo, salida)


func _restaurar_jefes_vivos_v139(registros: Array):
	var jefes: Dictionary = {}
	for registro in registros:
		if registro is Dictionary:
			jefes[int(registro.get("indice", -1))] = float(registro.get("vida", 0.0))
	_recorrer_restauracion_jefes_v139(self, jefes)


func _recorrer_restauracion_jefes_v139(nodo: Node, jefes: Dictionary):
	for hijo in nodo.get_children():
		if hijo is Node3D and bool(hijo.get_meta("jefe", false)):
			var indice = int(hijo.get_meta("indice_castillo_v139", -1))
			if jefes.has(indice):
				hijo.set_meta("vida", float(jefes[indice]))
			else:
				hijo.queue_free()
		else:
			_recorrer_restauracion_jefes_v139(hijo, jefes)


func _capturar_cofres_v139() -> Array:
	var salida: Array = []
	_recorrer_captura_cofres_v139(self, salida)
	return salida


func _recorrer_captura_cofres_v139(nodo: Node, salida: Array):
	for hijo in nodo.get_children():
		if hijo is Node3D and hijo.has_meta("cofre_castillo_indice_v139"):
			salida.append({
				"tipo": "castillo",
				"indice": int(hijo.get_meta("cofre_castillo_indice_v139", -1)),
				"abierto": bool(hijo.get_meta("abierto", false)),
				"botin": hijo.get_meta("botin", {}).duplicate(true)
			})
		elif hijo is Node3D and hijo.has_meta("cofre_aldea_indice_v190"):
			salida.append({
				"tipo": "aldea",
				"indice": int(hijo.get_meta("cofre_aldea_indice_v190", -1)),
				"abierto": bool(hijo.get_meta("abierto", false)),
				"botin": hijo.get_meta("botin", {}).duplicate(true)
			})
		elif hijo is Node3D and hijo.has_meta("cofre_cabana_indice_v195"):
			salida.append({
				"tipo": "cabana",
				"indice": int(hijo.get_meta("cofre_cabana_indice_v195", -1)),
				"abierto": bool(hijo.get_meta("abierto", false)),
				"botin": hijo.get_meta("botin", {}).duplicate(true)
			})
		_recorrer_captura_cofres_v139(hijo, salida)


func _restaurar_cofres_v139(registros: Array):
	var cofres_castillo: Dictionary = {}
	var cofres_aldea: Dictionary = {}
	var cofres_cabanas_v195: Dictionary = {}
	for registro in registros:
		if registro is Dictionary:
			var indice = int(registro.get("indice", -1))
			var tipo = str(registro.get("tipo", "castillo"))
			if tipo == "aldea":
				cofres_aldea[indice] = registro
			elif tipo == "cabana":
				cofres_cabanas_v195[indice] = registro
			else:
				cofres_castillo[indice] = registro
	_recorrer_restauracion_cofres_v139(self, cofres_castillo, cofres_aldea, cofres_cabanas_v195)


func _recorrer_restauracion_cofres_v139(nodo: Node, cofres_castillo: Dictionary, cofres_aldea: Dictionary, cofres_cabanas_v195: Dictionary):
	for hijo in nodo.get_children():
		if hijo is Node3D and hijo.has_meta("cofre_castillo_indice_v139"):
			var indice_castillo = int(hijo.get_meta("cofre_castillo_indice_v139", -1))
			if cofres_castillo.has(indice_castillo):
				var registro_castillo: Dictionary = cofres_castillo[indice_castillo]
				hijo.set_meta("abierto", bool(registro_castillo.get("abierto", false)))
				hijo.set_meta("botin", registro_castillo.get("botin", {}).duplicate(true))
		elif hijo is Node3D and hijo.has_meta("cofre_aldea_indice_v190"):
			var indice_aldea = int(hijo.get_meta("cofre_aldea_indice_v190", -1))
			if cofres_aldea.has(indice_aldea):
				var registro_aldea: Dictionary = cofres_aldea[indice_aldea]
				hijo.set_meta("abierto", bool(registro_aldea.get("abierto", false)))
				hijo.set_meta("botin", registro_aldea.get("botin", {}).duplicate(true))
		elif hijo is Node3D and hijo.has_meta("cofre_cabana_indice_v195"):
			var indice_cabana = int(hijo.get_meta("cofre_cabana_indice_v195", -1))
			if cofres_cabanas_v195.has(indice_cabana):
				var registro_cabana: Dictionary = cofres_cabanas_v195[indice_cabana]
				hijo.set_meta("abierto", bool(registro_cabana.get("abierto", false)))
				hijo.set_meta("botin", registro_cabana.get("botin", {}).duplicate(true))
		_recorrer_restauracion_cofres_v139(hijo, cofres_castillo, cofres_aldea, cofres_cabanas_v195)



func _capturar_dragones_domesticados_v139() -> Array:
	var salida: Array = []
	for dragon in dragones:
		if is_instance_valid(dragon) and str(dragon.get_meta("nombre_dragon", "")) == "Dragon de fuego" and bool(dragon.get_meta("domesticado", false)):
			var registro: Dictionary = {}
			registro["indice"] = int(dragon.get_meta("indice_dragon_v139", -1))
			registro["nombre"] = str(dragon.get_meta("nombre_dragon", "Dragón"))
			registro["companero"] = dragon == dragon_companero
			salida.append(registro)
	return salida


func _restaurar_dragones_domesticados_v139(registros: Array):
	dragon_companero = null
	dragon_montado = false
	var domesticados: Dictionary = {}
	for registro in registros:
		if registro is Dictionary:
			domesticados[int(registro.get("indice", -1))] = registro
	for dragon in dragones:
		if not is_instance_valid(dragon):
			continue
		var indice = int(dragon.get_meta("indice_dragon_v139", -1))
		var es_dragon_fuego_v202 = str(dragon.get_meta("nombre_dragon", "")) == "Dragon de fuego"
		if es_dragon_fuego_v202 and domesticados.has(indice):
			var registro: Dictionary = domesticados[indice]
			dragon.set_meta("domesticado", true)
			if bool(registro.get("companero", false)):
				dragon_companero = dragon
		else:
			dragon.set_meta("domesticado", false)


func _capturar_estructuras_v139() -> Array:
	var salida: Array = []
	_recorrer_captura_estructuras_v139(self, salida)
	return salida


func _recorrer_captura_estructuras_v139(nodo: Node, salida: Array):
	for hijo in nodo.get_children():
		if hijo is Node3D and hijo.has_meta("estructura_persistente_v139"):
			var estructura = hijo as Node3D
			salida.append({
				"tipo": str(estructura.get_meta("estructura_persistente_v139", "")),
				"posicion": [estructura.global_position.x, estructura.global_position.y, estructura.global_position.z],
				"rotacion": [estructura.rotation.x, estructura.rotation.y, estructura.rotation.z]
			})
		_recorrer_captura_estructuras_v139(hijo, salida)


func _restaurar_estructuras_v139(registros: Array):
	for registro in registros:
		if registro is Dictionary:
			_crear_estructura_guardada_v139(
				str(registro.get("tipo", "")),
				_vector3_guardado_v139(registro.get("posicion", []), Vector3.ZERO),
				_vector3_guardado_v139(registro.get("rotacion", []), Vector3.ZERO)
			)


func _crear_estructura_guardada_v139(nombre: String, pos: Vector3, giro: Vector3):
	if nombre == "Barco":
		var barco = crear_barco(pos)
		barco.rotation = giro
		return
	var pieza = StaticBody3D.new()
	pieza.name = "Estructura_Guardada_" + nombre.replace(" ", "_")
	pieza.position = pos
	pieza.rotation = giro
	pieza.set_meta("estructura_persistente_v139", nombre)
	add_child(pieza)
	match nombre:
		"Mesa de carpintería":
			crear_modelo_mesa_carpinteria(pieza)
		"Mesa de construcción":
			crear_modelo_mesa_construccion_v103(pieza)
		"Yunque":
			crear_modelo_yunque(pieza)
		"Horno":
			crear_modelo_horno_v231(pieza)
		"Altar de Vínculo":
			crear_visual_altar_vinculo_v169(pieza)
		"Puerta":
			pieza.set_meta("puerta", true)
			pieza.set_meta("abierta", false)
			caja(pieza, Vector3(1.5, 2.2, 0.15), Vector3(0.75, 1.1, 0), Color("#94603b"), true)
		"Pared":
			caja(pieza, Vector3(3, 2.5, 0.2), Vector3(0, 1.25, 0), Color("#94603b"), true)
		"Suelo":
			caja(pieza, Vector3(3, 0.15, 3), Vector3(0, 0.1, 0), Color("#94603b"), true)
		"Fogata":
			pieza.set_meta("fogata", true)
			_crear_visual_fogata_glb_v144(pieza, 2.0, 6.0)
			registrar_peligro_fuego(pieza, 2.1, 10.0)
		"Escalera de madera":
			crear_escalera_colocable_v103(pieza, false)
		"Escalera de cuerda":
			crear_escalera_colocable_v103(pieza, true)
		"Puente de madera":
			crear_puente_colocable_v103(pieza, false)
		"Puente colgante":
			crear_puente_colocable_v103(pieza, true)




func cambiar_volumen_general(valor: float):
	volumen_general = clampf(valor / 100.0, 0.0, 1.0)
	aplicar_volumen_general()
	if etiqueta_volumen_menu != null:
		etiqueta_volumen_menu.text = "VOLUMEN GENERAL: %d%%" % int(round(volumen_general * 100.0))
	guardar_opciones()


func aplicar_volumen_general():
	var bus_master = AudioServer.get_bus_index("Master")
	if bus_master >= 0:
		AudioServer.set_bus_mute(bus_master, volumen_general <= 0.001)
		AudioServer.set_bus_volume_db(bus_master, linear_to_db(maxf(volumen_general, 0.001)))


func cambiar_resolucion(indice: int):
	if indice < 0 or indice >= resoluciones_disponibles.size():
		return
	resolucion_seleccionada = resoluciones_disponibles[indice]
	if not pantalla_completa:
		DisplayServer.window_set_size(resolucion_seleccionada)
		centrar_ventana()
	actualizar_layout_resolucion()
	guardar_opciones()


func cambiar_pantalla_completa(activada: bool):
	pantalla_completa = activada
	if selector_resolucion_menu != null:
		selector_resolucion_menu.disabled = pantalla_completa
	aplicar_modo_pantalla()
	guardar_opciones()


func aplicar_modo_pantalla():
	if pantalla_completa:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(resolucion_seleccionada)
		centrar_ventana()


func centrar_ventana():
	var pantalla = DisplayServer.screen_get_size()
	var posicion = Vector2i(
		maxi(0, int((pantalla.x - resolucion_seleccionada.x) / 2)),
		maxi(0, int((pantalla.y - resolucion_seleccionada.y) / 2))
	)
	DisplayServer.window_set_position(posicion)


func actualizar_layout_resolucion():
	if aviso != null:
		var vista = get_viewport().get_visible_rect().size
		aviso.position = Vector2(vista.x / 2.0 - 300.0, vista.y - 85.0)
	if panel != null:
		panel.position = get_viewport().get_visible_rect().size / 2.0 - panel.size / 2.0


func guardar_opciones():
	var config = ConfigFile.new()
	config.set_value("audio", "volumen_general", volumen_general)
	config.set_value("audio", "musica_ambiente", musica_ambiente_habilitada)
	config.set_value("video", "resolucion", resolucion_seleccionada)
	config.set_value("video", "calidad_grafica", calidad_grafica)
	config.set_value("video", "pantalla_completa", pantalla_completa)
	var error_guardado = config.save("user://eclipse_frontier_opciones.cfg")
	if error_guardado != OK:
		push_warning("No se pudieron guardar las opciones: %s" % error_string(error_guardado))


func cambiar_calidad_grafica(indice: int):
	calidad_grafica = clampi(indice, 0, 2)
	aplicar_calidad_grafica()
	guardar_opciones()


func aplicar_calidad_grafica():
	# Baja la resolución interna 3D sin cambiar el tamaño de la ventana.
	var viewport = get_viewport()
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	Engine.max_fps = 60

	if calidad_grafica == 0:
		viewport.scaling_3d_scale = 0.70
	elif calidad_grafica == 1:
		viewport.scaling_3d_scale = 0.82
	else:
		viewport.scaling_3d_scale = 1.0
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA

	if entorno_visual != null:
		entorno_visual.glow_enabled = calidad_grafica >= 2
		entorno_visual.fog_enabled = calidad_grafica >= 2
		if calidad_grafica == 0:
			entorno_visual.ambient_light_energy = 0.82
			entorno_visual.fog_density = 0.00020
		elif calidad_grafica == 1:
			entorno_visual.ambient_light_energy = 0.76
			entorno_visual.fog_density = 0.00028
		else:
			entorno_visual.ambient_light_energy = 0.72
			entorno_visual.fog_density = 0.00038

	if luz != null:
		luz.shadow_enabled = calidad_grafica >= 2
		luz.directional_shadow_max_distance = 110.0 if calidad_grafica == 0 else (170.0 if calidad_grafica == 1 else 280.0)
		if calidad_grafica == 0:
			luz.light_energy = 1.0 if not noche else 0.16
	
	# Los nodos visuales creados más tarde leen calidad_grafica al construirse.
	_aplicar_sombras_recursivo(self)
	actualizar_detalle_materiales_terreno_v125()


func actualizar_detalle_materiales_terreno_v125():
	# En calidad baja se mantiene el color del pasto, pero se omiten mapas
	# normales, AO y rugosidad para aliviar la GPU.
	for clave_material in materiales_terreno_cache_v106.keys():
		var material_terreno = materiales_terreno_cache_v106[clave_material]
		if not (material_terreno is ShaderMaterial):
			continue
		var shader_terreno = (material_terreno as ShaderMaterial).shader
		if shader_terreno == null or shader_terreno.code.find("tiene_cesped_normal") < 0:
			continue
		var material_shader = material_terreno as ShaderMaterial
		var permitir_normales = calidad_grafica >= 1
		var permitir_mapas_secundarios = calidad_grafica >= 2
		material_shader.set_shader_parameter("tiene_cesped_normal", permitir_normales and material_shader.get_shader_parameter("cesped_normal") != null)
		material_shader.set_shader_parameter("tiene_tierra_normal", permitir_normales and material_shader.get_shader_parameter("tierra_normal") != null)
		material_shader.set_shader_parameter("tiene_cesped_roughness", permitir_mapas_secundarios and material_shader.get_shader_parameter("cesped_roughness") != null)
		material_shader.set_shader_parameter("tiene_tierra_roughness", permitir_mapas_secundarios and material_shader.get_shader_parameter("tierra_roughness") != null)
		material_shader.set_shader_parameter("tiene_cesped_ao", permitir_mapas_secundarios and material_shader.get_shader_parameter("cesped_ao") != null)
		material_shader.set_shader_parameter("tiene_tierra_ao", permitir_mapas_secundarios and material_shader.get_shader_parameter("tierra_ao") != null)


func _aplicar_sombras_recursivo(nodo: Node):
	if nodo is GeometryInstance3D:
		var visual = nodo as GeometryInstance3D
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for hijo in nodo.get_children():
		_aplicar_sombras_recursivo(hijo)


func registrar_culling_visual(nodo: Node3D, distancia: float = 180.0):
	if nodo == null:
		return
	nodo.set_meta("ef_distancia_culling", distancia)
	if nodo is CollisionObject3D:
		nodo.set_meta("ef_capa_original", nodo.collision_layer)
		nodo.set_meta("ef_mascara_original", nodo.collision_mask)
	nodos_culling.append(nodo)


func actualizar_culling_mundo():
	if jugador == null:
		return
	if nodos_culling.is_empty():
		indice_culling_v125 = 0
		visibles_ciclo_culling_v125 = 0
		nodos_visibles_activos = 0
		return
	# V125: repartir el trabajo entre varios frames para evitar un pico al
	# recalcular de golpe la visibilidad de toda la vegetación y estructuras.
	var posicion_jugador = Vector2(jugador.global_position.x, jugador.global_position.z)
	var procesados_v125 = 0
	while procesados_v125 < 48 and not nodos_culling.is_empty():
		if indice_culling_v125 >= nodos_culling.size():
			nodos_visibles_activos = visibles_ciclo_culling_v125
			indice_culling_v125 = 0
			visibles_ciclo_culling_v125 = 0
			break
		var nodo = nodos_culling[indice_culling_v125]
		if not is_instance_valid(nodo):
			nodos_culling.remove_at(indice_culling_v125)
			procesados_v125 += 1
			if indice_culling_v125 >= nodos_culling.size():
				nodos_visibles_activos = visibles_ciclo_culling_v125
				indice_culling_v125 = 0
				visibles_ciclo_culling_v125 = 0
			continue
		var distancia_maxima = float(nodo.get_meta("ef_distancia_culling", 180.0))
		var posicion_nodo = Vector2(nodo.global_position.x, nodo.global_position.z)
		var visible_cerca = posicion_jugador.distance_squared_to(posicion_nodo) <= distancia_maxima * distancia_maxima
		if nodo.visible != visible_cerca:
			nodo.visible = visible_cerca
			if nodo is CollisionObject3D and not bool(nodo.get_meta("ef_no_desactivar_colision", false)):
				if visible_cerca:
					nodo.collision_layer = int(nodo.get_meta("ef_capa_original", 1))
					nodo.collision_mask = int(nodo.get_meta("ef_mascara_original", 1))
				else:
					nodo.collision_layer = 0
					nodo.collision_mask = 0
		if visible_cerca:
			visibles_ciclo_culling_v125 += 1
		indice_culling_v125 += 1
		procesados_v125 += 1
		if indice_culling_v125 >= nodos_culling.size():
			nodos_visibles_activos = visibles_ciclo_culling_v125
			indice_culling_v125 = 0
			visibles_ciclo_culling_v125 = 0


func cargar_opciones():
	var config = ConfigFile.new()
	if config.load("user://eclipse_frontier_opciones.cfg") == OK:
		volumen_general = clampf(float(config.get_value("audio", "volumen_general", 0.80)), 0.0, 1.0)
		musica_ambiente_habilitada = bool(config.get_value("audio", "musica_ambiente", true))
		var resolucion_guardada = config.get_value("video", "resolucion", Vector2i(1280, 720))
		if typeof(resolucion_guardada) == TYPE_VECTOR2I and resoluciones_disponibles.has(resolucion_guardada):
			resolucion_seleccionada = resolucion_guardada
		pantalla_completa = bool(config.get_value("video", "pantalla_completa", false))
		calidad_grafica = clampi(int(config.get_value("video", "calidad_grafica", 0)), 0, 2)
	aplicar_volumen_general()
	aplicar_modo_pantalla()


func crear_audio_juego():
	audio_ambiente = AudioStreamPlayer.new()
	audio_ambiente.name = "AmbienteProcedural"
	audio_ambiente.volume_db = -25.0
	add_child(audio_ambiente)

	audio_musica_ambiente = AudioStreamPlayer.new()
	audio_musica_ambiente.name = "MusicaAmbienteOriginal"
	audio_musica_ambiente.stream = generar_musica_ambiente_v53()
	audio_musica_ambiente.volume_db = -20.0
	add_child(audio_musica_ambiente)
	aplicar_volumen_general()
	tipo_ambiente_actual = ""
	reloj_sonido_animales = randf_range(9.0, 16.0)
	reloj_sonido_pasos = 0.0
	actualizar_audio_ambiente(0.0)


func generar_stream_sonido(tipo: String, duracion_s: float, en_bucle: bool = false) -> AudioStreamWAV:
	# Pequeños efectos sintetizados por código: no requieren archivos externos.
	var frecuencia_muestreo = 22050
	var cantidad_muestras = maxi(1, int(frecuencia_muestreo * duracion_s))
	var datos = PackedByteArray()
	datos.resize(cantidad_muestras * 2)
	var rng = RandomNumberGenerator.new()
	rng.seed = abs(hash(tipo)) + 91827
	for i in range(cantidad_muestras):
		var t = float(i) / float(frecuencia_muestreo)
		var ruido = rng.randf_range(-1.0, 1.0)
		var muestra = 0.0
		var envolvente = 1.0
		match tipo:
			"ambiente_mar":
				var ola = 0.5 + 0.5 * sin(TAU * 0.19 * t)
				muestra = ruido * (0.055 + ola * 0.11) + sin(TAU * 58.0 * t) * 0.025 + sin(TAU * 91.0 * t) * 0.018
			"ambiente_agua":
				muestra = ruido * 0.035 + sin(TAU * 145.0 * t) * 0.025 + sin(TAU * 210.0 * t) * 0.012
			"ambiente_bosque":
				var brisa = 0.5 + 0.5 * sin(TAU * 0.11 * t)
				var canto = pow(maxf(0.0, sin(TAU * 0.42 * t)), 18.0)
				muestra = ruido * (0.018 + brisa * 0.025) + sin(TAU * 82.0 * t) * 0.012 + canto * sin(TAU * (1050.0 + 180.0 * sin(t * 2.0)) * t) * 0.035
			"sonido_madera":
				envolvente = exp(-t * 17.0)
				muestra = (sin(TAU * 112.0 * t) * 0.55 + sin(TAU * 238.0 * t) * 0.22 + ruido * 0.45) * envolvente * 0.55
			"sonido_piedra":
				envolvente = exp(-t * 22.0)
				muestra = (sin(TAU * 185.0 * t) * 0.28 + ruido * 0.72) * envolvente * 0.62
			"sonido_excavar":
				envolvente = exp(-t * 13.0)
				muestra = (ruido * 0.48 + sin(TAU * 78.0 * t) * 0.32 + sin(TAU * 164.0 * t) * 0.14) * envolvente * 0.42
			"sonido_arbusto":
				envolvente = exp(-t * 11.0)
				muestra = ruido * envolvente * 0.24 + sin(TAU * 310.0 * t) * envolvente * 0.08
			"sonido_arbol_caida":
				var golpe_inicio = exp(-t * 5.5)
				var golpe_final = exp(-maxf(0.0, t - 0.32) * 8.0)
				muestra = (sin(TAU * (58.0 - 20.0 * t) * t) * 0.5 + ruido * 0.35) * golpe_inicio * 0.42 + ruido * golpe_final * 0.10
			"sonido_ave":
				envolvente = maxf(0.0, sin(PI * t / maxf(0.05, duracion_s)))
				var f = 850.0 + 600.0 * sin(TAU * 2.8 * t)
				muestra = sin(TAU * f * t) * envolvente * 0.28
			"sonido_animal":
				envolvente = exp(-t * 7.0)
				muestra = (sin(TAU * 92.0 * t) * 0.48 + sin(TAU * 147.0 * t) * 0.20 + ruido * 0.24) * envolvente * 0.42
			"sonido_fuego":
				envolvente = exp(-t * 9.0)
				muestra = (ruido * 0.62 + sin(TAU * 520.0 * t) * 0.16 + sin(TAU * 170.0 * t) * 0.12) * envolvente * 0.22
			"sonido_magia":
				envolvente = maxf(0.0, 1.0 - t / duracion_s)
				muestra = (sin(TAU * (260.0 + 900.0 * t) * t) * 0.5 + sin(TAU * 720.0 * t) * 0.2) * envolvente * 0.45
			"sonido_danio":
				envolvente = exp(-t * 12.0)
				muestra = (sin(TAU * 72.0 * t) * 0.45 + ruido * 0.35) * envolvente * 0.5
			"sonido_dragon_vuelo":
				var batido = pow(maxf(0.0, sin(TAU * 1.55 * t)), 2.0)
				var viento = sin(TAU * (54.0 + 10.0 * sin(TAU * 0.7 * t)) * t)
				muestra = (viento * 0.20 + sin(TAU * 92.0 * t) * 0.07 + ruido * 0.11) * (0.48 + batido * 0.52)
			"sonido_dragon_ataque":
				envolvente = pow(maxf(0.0, 1.0 - t / maxf(0.05, duracion_s)), 1.35)
				var rugido = sin(TAU * (74.0 - 24.0 * t) * t) * 0.52
				rugido += sin(TAU * (118.0 - 32.0 * t) * t) * 0.24
				muestra = (rugido + ruido * 0.34) * envolvente * 0.58
			"sonido_agua":
				envolvente = maxf(0.0, 1.0 - t / duracion_s)
				muestra = (ruido * 0.45 + sin(TAU * (330.0 + 90.0 * t) * t) * 0.25) * envolvente * 0.45
			"sonido_paso":
				envolvente = exp(-t * 24.0)
				muestra = (ruido * 0.45 + sin(TAU * 95.0 * t) * 0.35) * envolvente * 0.25
			_:
				envolvente = exp(-t * 14.0)
				muestra = (ruido * 0.5 + sin(TAU * 130.0 * t) * 0.4) * envolvente * 0.35
		var valor = clampi(int(round(muestra * 32767.0)), -32768, 32767)
		var sin_signo = valor & 0xffff
		datos[i * 2] = sin_signo & 0xff
		datos[i * 2 + 1] = (sin_signo >> 8) & 0xff
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = frecuencia_muestreo
	stream.stereo = false
	stream.data = datos
	if en_bucle:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = cantidad_muestras
	return stream


func generar_musica_ambiente_v53() -> AudioStreamWAV:
	# Melodía ambiental original, lenta y suave; no requiere archivos externos.
	var frecuencia = 22050
	var duracion = 12.0
	var muestras = int(frecuencia * duracion)
	var datos = PackedByteArray()
	datos.resize(muestras * 2)
	var notas = [261.63, 329.63, 392.00, 329.63, 293.66, 349.23, 440.00, 392.00,
		261.63, 329.63, 392.00, 523.25, 293.66, 349.23, 440.00, 349.23]
	var bajos = [130.81, 110.00, 87.31, 98.00]
	for i in range(muestras):
		var t = float(i) / float(frecuencia)
		var acorde = int(floor(t / 3.0)) % bajos.size()
		var local = fposmod(t, 0.75)
		var indice_nota = int(floor(t / 0.75)) % notas.size()
		var envolvente = exp(-local * 2.0)
		var pad = sin(TAU * bajos[acorde] * t) * 0.070
		pad += sin(TAU * bajos[acorde] * 1.5 * t) * 0.028
		pad += sin(TAU * bajos[acorde] * 2.0 * t) * 0.018
		var campana = sin(TAU * notas[indice_nota] * t) * envolvente * 0.075
		campana += sin(TAU * notas[indice_nota] * 2.0 * t) * envolvente * 0.016
		var fade = minf(1.0, minf(t / 0.5, (duracion - t) / 0.5))
		var valor = clampi(int(round((pad + campana) * maxf(0.0, fade) * 32767.0)), -32768, 32767)
		var entero = valor & 0xffff
		datos[i * 2] = entero & 0xff
		datos[i * 2 + 1] = (entero >> 8) & 0xff
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = frecuencia
	stream.stereo = false
	stream.data = datos
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = muestras
	return stream


func cambiar_musica_ambiente(activada: bool):
	musica_ambiente_habilitada = activada
	if audio_musica_ambiente != null:
		if activada and sonido_habilitado:
			if not audio_musica_ambiente.is_playing():
				audio_musica_ambiente.play()
		else:
			audio_musica_ambiente.stop()
	guardar_opciones()


func obtener_sonido(tipo: String) -> AudioStreamWAV:
	if not sonidos_cache.has(tipo):
		var duracion_s = 1.8 if tipo == "sonido_dragon_vuelo" else (0.86 if tipo == "sonido_dragon_ataque" else (3.2 if tipo.begins_with("ambiente_") else (0.62 if tipo == "sonido_arbol_caida" else 0.30)))
		var en_bucle = tipo.begins_with("ambiente_") or tipo == "sonido_dragon_vuelo"
		sonidos_cache[tipo] = generar_stream_sonido(tipo, duracion_s, en_bucle)
	return sonidos_cache[tipo] as AudioStreamWAV


func reproducir_sonido(tipo: String, volumen_db: float = -8.0):
	if not sonido_habilitado:
		return
	var reproductor = AudioStreamPlayer.new()
	reproductor.stream = obtener_sonido(tipo)
	reproductor.volume_db = volumen_db
	add_child(reproductor)
	reproductor.finished.connect(reproductor.queue_free)
	reproductor.play()



func reproducir_sonido_3d(padre: Node3D, tipo: String, volumen_db: float = -8.0):
	if not sonido_habilitado or padre == null or not is_instance_valid(padre):
		return
	var reproductor = AudioStreamPlayer3D.new()
	reproductor.stream = obtener_sonido(tipo)
	reproductor.volume_db = volumen_db
	reproductor.unit_size = 7.0
	reproductor.max_distance = 58.0
	padre.add_child(reproductor)
	reproductor.finished.connect(reproductor.queue_free)
	reproductor.play()


func actualizar_audio_ambiente(delta: float):
	if audio_ambiente == null:
		return
	if not sonido_habilitado:
		if audio_ambiente.is_playing():
			audio_ambiente.stop()
		if audio_musica_ambiente != null and audio_musica_ambiente.is_playing():
			audio_musica_ambiente.stop()
		return
	if audio_musica_ambiente != null and musica_ambiente_habilitada and not audio_musica_ambiente.is_playing():
		audio_musica_ambiente.play()
	elif audio_musica_ambiente != null and not musica_ambiente_habilitada and audio_musica_ambiente.is_playing():
		audio_musica_ambiente.stop()
	var nuevo_ambiente = "ambiente_bosque"
	if jugador != null:
		if esta_en_mar(jugador.global_position):
			nuevo_ambiente = "ambiente_mar"
		elif esta_en_lago_o_rio(jugador.global_position):
			nuevo_ambiente = "ambiente_agua"
	if nuevo_ambiente != tipo_ambiente_actual or not audio_ambiente.is_playing():
		audio_ambiente.stream = obtener_sonido(nuevo_ambiente)
		audio_ambiente.play()
		tipo_ambiente_actual = nuevo_ambiente
	audio_ambiente.volume_db = -25.0 if nuevo_ambiente == "ambiente_bosque" else (-20.0 if nuevo_ambiente == "ambiente_mar" else -27.0)
	reloj_sonido_animales -= delta
	if nuevo_ambiente == "ambiente_bosque" and reloj_sonido_animales <= 0.0:
		if randf() < 0.72:
			reproducir_sonido("sonido_ave", -20.0)
		else:
			reproducir_sonido("sonido_animal", -24.0)
		reloj_sonido_animales = randf_range(12.0, 22.0)


func obtener_material_visual(color: Color, rugosidad: float = 0.84, metalico: float = 0.0) -> StandardMaterial3D:
	var clave = color.to_html(true) + "_" + str(int(rugosidad * 100.0)) + "_" + str(int(metalico * 100.0))
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as StandardMaterial3D
	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rugosidad
	material.metallic = metalico
	material.metallic_specular = 0.38
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	materiales_compartidos[clave] = material
	return material


func crear_material_corteza(color: Color) -> ShaderMaterial:
	var clave = "corteza_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 tono_base : source_color = vec4(0.42, 0.25, 0.13, 1.0);
varying vec3 posicion_corteza;
void vertex() {
    posicion_corteza = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    float veta_a = sin(posicion_corteza.y * 10.0 + sin(posicion_corteza.x * 4.1 + posicion_corteza.z * 3.2) * 1.8);
    float veta_b = sin(posicion_corteza.y * 23.0 + posicion_corteza.x * 5.0);
    float nudos = sin(length(posicion_corteza.xz) * 18.0 + posicion_corteza.y * 2.5);
    float textura = veta_a * 0.55 + veta_b * 0.20 + nudos * 0.12;
    float grietas = smoothstep(0.78, 0.96, abs(veta_b + veta_a * 0.35));
    vec3 color_madera = tono_base.rgb * (0.88 + textura * 0.18 - grietas * 0.13);
    ALBEDO = color_madera;
    ROUGHNESS = 0.94;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material



func crear_material_hojas(color: Color) -> ShaderMaterial:
	var clave = "hojas_textura_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 tono_base : source_color = vec4(0.18, 0.38, 0.16, 1.0);
varying vec3 posicion_hoja;
float ruido_hoja(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}
void vertex() {
	posicion_hoja = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float manchas = ruido_hoja(floor(posicion_hoja * 3.2));
	float detalle = ruido_hoja(floor(posicion_hoja * 13.0));
	vec3 oscuro = tono_base.rgb * 0.72;
	vec3 claro = tono_base.rgb * 1.24;
	vec3 color = mix(oscuro, claro, manchas);
	color *= 0.94 + detalle * 0.12;
	ALBEDO = color;
	ROUGHNESS = 0.91;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material


func crear_material_roca(color: Color) -> ShaderMaterial:
	var clave = "roca_textura_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 tono_base : source_color = vec4(0.40, 0.45, 0.47, 1.0);
varying vec3 posicion_roca;
float ruido_roca(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n = dot(i, vec3(1.0, 57.0, 113.0));
	float a = fract(sin(n) * 43758.5453);
	float b = fract(sin(n + 1.0) * 43758.5453);
	float c = fract(sin(n + 57.0) * 43758.5453);
	float d = fract(sin(n + 58.0) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	posicion_roca = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float manchas = ruido_roca(posicion_roca * 1.7);
	float grano = ruido_roca(posicion_roca * 8.0);
	float vetas = smoothstep(0.70, 0.88, ruido_roca(posicion_roca * vec3(2.0, 9.0, 2.0)));
	float musgo_patron = ruido_roca(posicion_roca * 0.48 + vec3(8.0, 2.0, 5.0));
	float orientacion_superficie = smoothstep(0.22, 0.92, NORMAL.y);
	float musgo = smoothstep(0.58, 0.78, musgo_patron) * orientacion_superficie;
	vec3 color = tono_base.rgb * (0.76 + manchas * 0.34 + grano * 0.10);
	color = mix(color, color * 0.62, vetas * 0.28);
	color = mix(color, vec3(0.12, 0.22, 0.105) * (0.85 + grano * 0.22), musgo * 0.62);
	ALBEDO = color;
	ROUGHNESS = 0.97;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material


# V106: carga automáticamente mapas PBR PNG/JPG guardados en assets/textures/terreno.
var texturas_terreno_cache_v106: Dictionary = {}
var materiales_terreno_cache_v106: Dictionary = {}


# V125: texturas de respaldo ya incluidas en el paquete de naturaleza.
# Se usan solo cuando faltan los mapas Grass/Dirt configurados por el usuario.
func ruta_textura_respaldo_terreno_v125(tipo: String, mapa: String) -> String:
	var ruta = ""
	if tipo == "grass":
		if mapa == "albedo":
			ruta = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/granite-cliff-end-slope_grass.jpg"
		elif mapa == "normal":
			ruta = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/granite-cliff-end-slope_grass_normal.jpg"
	elif tipo == "dirt":
		if mapa == "albedo":
			ruta = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/sea-cliff_sand.jpg"
		elif mapa == "normal":
			ruta = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/sea-cliff_sand_normal.jpg"
	if ruta != "" and ResourceLoader.exists(ruta):
		return ruta
	return ""


func buscar_archivo_textura_terreno_v106(tipo: String, mapa: String) -> String:
	var nombre_tipo_mayus_v106 = tipo.to_upper()
	var candidatas_carpeta_v106 = [
		# Estructura que aparece en el proyecto del usuario: textures/terrenos/GRASS, DIRT y ROCK.
		"res://assets/textures/terrenos/" + tipo,
		"res://assets/textures/terrenos/" + nombre_tipo_mayus_v106,
		"res://assets/textures/terreno/" + tipo,
		"res://assets/textures/terreno/" + nombre_tipo_mayus_v106,
		"res://assets/texture/terrenos/" + tipo,
		"res://assets/texture/terrenos/" + nombre_tipo_mayus_v106,
		"res://assets/texture/terreno/" + tipo,
		"res://assets/texture/terreno/" + nombre_tipo_mayus_v106,
		"res://assets/textures/terrain/" + tipo,
		"res://assets/textures/terrain/" + nombre_tipo_mayus_v106,
		"res://assets/texture/terrain/" + tipo,
		"res://assets/texture/terrain/" + nombre_tipo_mayus_v106
	]
	var carpeta_raiz_v106 = ""
	for candidata_v106 in candidatas_carpeta_v106:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(candidata_v106)):
			carpeta_raiz_v106 = candidata_v106
			break
	if carpeta_raiz_v106 == "":
		var respaldo_sin_carpeta_v125 = ruta_textura_respaldo_terreno_v125(tipo, mapa)
		if respaldo_sin_carpeta_v125 != "":
			print("V125 TEXTURA DE RESPALDO: ", tipo, " ", mapa, " -> ", respaldo_sin_carpeta_v125)
			return respaldo_sin_carpeta_v125
		push_warning("V106: no existe carpeta para " + tipo + ". Revisá assets/textures/terreno/" + tipo)
		return ""
	print("V106 BUSCANDO: ", tipo, " en ", carpeta_raiz_v106)

	var pendientes_v106: Array[String] = [carpeta_raiz_v106]
	var archivos_v106: Array[String] = []
	while not pendientes_v106.is_empty():
		var carpeta_actual_v106 = pendientes_v106.pop_back()
		var directorio_v106 = DirAccess.open(carpeta_actual_v106)
		if directorio_v106 == null:
			continue
		directorio_v106.list_dir_begin()
		var nombre_archivo_v106 = directorio_v106.get_next()
		while nombre_archivo_v106 != "":
			if nombre_archivo_v106 != "." and nombre_archivo_v106 != "..":
				var ruta_archivo_v106 = carpeta_actual_v106.path_join(nombre_archivo_v106)
				if directorio_v106.current_is_dir():
					pendientes_v106.append(ruta_archivo_v106)
				else:
					var extension_v106 = nombre_archivo_v106.get_extension().to_lower()
					if extension_v106 in ["png", "jpg", "jpeg", "webp"]:
						archivos_v106.append(ruta_archivo_v106)
			nombre_archivo_v106 = directorio_v106.get_next()
		directorio_v106.list_dir_end()

	var prioridades_v106: Array[String] = []
	match mapa:
		"albedo":
			prioridades_v106 = ["_color", "albedo", "basecolor", "diffuse"]
		"normal":
			prioridades_v106 = ["normalgl", "normal"]
		"roughness":
			prioridades_v106 = ["roughness", "rough"]
		"ao":
			prioridades_v106 = ["ambientocclusion", "occlusion", "_ao"]
		_:
			return ""

	for prioridad_v106 in prioridades_v106:
		for archivo_v106 in archivos_v106:
			var nombre_lower_v106 = archivo_v106.get_file().to_lower()
			if prioridad_v106 in nombre_lower_v106:
				if mapa == "normal" and "normaldx" in nombre_lower_v106:
					continue
				print("V106 MAPA ENCONTRADO: ", archivo_v106)
				return archivo_v106

	# Si no existe NormalGL pero sí NormalDX, lo usamos como último recurso.
	if mapa == "normal":
		for archivo_v106 in archivos_v106:
			var nombre_lower_v106 = archivo_v106.get_file().to_lower()
			if "normal" in nombre_lower_v106:
				print("V106 MAPA NORMAL ALTERNATIVO: ", archivo_v106)
				return archivo_v106
	var respaldo_mapa_v125 = ruta_textura_respaldo_terreno_v125(tipo, mapa)
	if respaldo_mapa_v125 != "":
		print("V125 TEXTURA DE RESPALDO: ", tipo, " ", mapa, " -> ", respaldo_mapa_v125)
		return respaldo_mapa_v125
	push_warning("V106: no encontré " + mapa + " en " + carpeta_raiz_v106 + ". Archivos detectados: " + str(archivos_v106))
	return ""


func cargar_textura_terreno_v106(tipo: String, mapa: String) -> Texture2D:
	var clave_v106 = tipo + "_" + mapa
	if texturas_terreno_cache_v106.has(clave_v106):
		return texturas_terreno_cache_v106[clave_v106] as Texture2D
	var ruta_v106 = buscar_archivo_textura_terreno_v106(tipo, mapa)
	if ruta_v106 == "":
		push_warning("V106: no encontré el mapa " + mapa + " de " + tipo + ".")
		texturas_terreno_cache_v106[clave_v106] = null
		return null
	var textura_v106 = ResourceLoader.load(ruta_v106) as Texture2D
	if textura_v106 == null:
		push_warning("V106: no se pudo cargar " + ruta_v106)
		texturas_terreno_cache_v106[clave_v106] = null
		return null
	texturas_terreno_cache_v106[clave_v106] = textura_v106
	print("V106 TEXTURA OK: ", clave_v106, " -> ", ruta_v106)
	return textura_v106


func crear_material_suelo_texturizado_v106(doble_cara: bool = false) -> ShaderMaterial:
	var clave_material_v106 = "suelo_texturizado_v106_doble" if doble_cara else "suelo_texturizado_v106"
	if materiales_terreno_cache_v106.has(clave_material_v106):
		return materiales_terreno_cache_v106[clave_material_v106] as ShaderMaterial

	var shader_v106 = Shader.new()
	shader_v106.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D cesped_color : source_color, repeat_enable;
uniform sampler2D tierra_color : source_color, repeat_enable;
uniform sampler2D cesped_normal : hint_normal, repeat_enable;
uniform sampler2D tierra_normal : hint_normal, repeat_enable;
uniform sampler2D cesped_roughness : repeat_enable;
uniform sampler2D tierra_roughness : repeat_enable;
uniform sampler2D cesped_ao : repeat_enable;
uniform sampler2D tierra_ao : repeat_enable;
uniform int cantidad_lagos_mascara_v113 = 0;
uniform vec4 lagos_mascara_v113[16];
uniform bool tiene_cesped_normal = false;
uniform bool tiene_tierra_normal = false;
uniform bool tiene_cesped_roughness = false;
uniform bool tiene_tierra_roughness = false;
uniform bool tiene_cesped_ao = false;
uniform bool tiene_tierra_ao = false;
varying vec3 posicion_mundo_v106;
float hash_v106(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float ruido_v106(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash_v106(i);
	float b = hash_v106(i + vec2(1.0, 0.0));
	float c = hash_v106(i + vec2(0.0, 1.0));
	float d = hash_v106(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	posicion_mundo_v106 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	// Ocultar el suelo base dentro de cada cuenca para mostrar su fondo sumergido.
	for (int i = 0; i < 16; i++) {
		if (i < cantidad_lagos_mascara_v113) {
			vec4 area_lago = lagos_mascara_v113[i];
			vec2 relativo = (posicion_mundo_v106.xz - area_lago.xy) / max(area_lago.zw, vec2(0.001));
			float angulo_lago = atan(relativo.y, relativo.x);
			float fase_lago = mod(abs(area_lago.x * 0.17 + area_lago.y * 0.11) + 12.0, 6.2831853);
			float borde_lago = 1.0 + 0.155 * sin(angulo_lago * 2.0 + fase_lago) + 0.095 * cos(angulo_lago * 3.0 - fase_lago * 0.8) + 0.060 * sin(angulo_lago * 5.0 + fase_lago * 1.4) + 0.032 * cos(angulo_lago * 8.0 - fase_lago * 0.6) + 0.018 * sin(angulo_lago * 13.0 + fase_lago * 0.35);
			if (length(relativo) < borde_lago) {
				discard;
			}
		}
	}
	vec2 uv = posicion_mundo_v106.xz * 0.16;
	vec3 cesped = texture(cesped_color, uv).rgb;
	vec3 tierra = texture(tierra_color, uv * 0.92).rgb;
	float manchas = ruido_v106(posicion_mundo_v106.xz * 0.021 + vec2(18.4, 72.1));
	float parches_tierra = smoothstep(0.56, 0.80, manchas) * 0.38;
	float grano = ruido_v106(posicion_mundo_v106.xz * 0.44);
	vec3 color = mix(cesped, tierra, parches_tierra);
	color *= 0.94 + grano * 0.12;
	ALBEDO = color;
	ROUGHNESS = 0.94;
	if (tiene_cesped_roughness) {
		float rugosidad_cesped = texture(cesped_roughness, uv).r;
		float rugosidad_tierra = tiene_tierra_roughness ? texture(tierra_roughness, uv * 0.92).r : rugosidad_cesped;
		ROUGHNESS = mix(rugosidad_cesped, rugosidad_tierra, parches_tierra);
	}
	if (tiene_cesped_normal) {
		vec3 normal_cesped = texture(cesped_normal, uv).rgb;
		vec3 normal_tierra = tiene_tierra_normal ? texture(tierra_normal, uv * 0.92).rgb : normal_cesped;
		NORMAL_MAP = mix(normal_cesped, normal_tierra, parches_tierra);
		NORMAL_MAP_DEPTH = 0.48;
	}
	if (tiene_cesped_ao) {
		float ao_cesped = texture(cesped_ao, uv).r;
		float ao_tierra = tiene_tierra_ao ? texture(tierra_ao, uv * 0.92).r : ao_cesped;
		AO = mix(ao_cesped, ao_tierra, parches_tierra);
	}
	METALLIC = 0.0;
	SPECULAR = 0.24;
}
"""
	if doble_cara:
		shader_v106.code = shader_v106.code.replace(
			"specular_schlick_ggx;",
			"specular_schlick_ggx, cull_disabled;"
		)

	var material_v106 = ShaderMaterial.new()
	material_v106.shader = shader_v106
	print("ECLIPSE V106: iniciando carga de materiales PBR para el terreno.")
	var cesped_color_v106 = cargar_textura_terreno_v106("grass", "albedo")
	var tierra_color_v106 = cargar_textura_terreno_v106("dirt", "albedo")
	if cesped_color_v106 == null and tierra_color_v106 == null:
		push_warning("V106: no hay mapas de color válidos. Se conserva el suelo procedural anterior para evitar el blanco.")
		var material_respaldo_v106 = crear_material_suelo()
		if doble_cara:
			var shader_respaldo_v106 = Shader.new()
			shader_respaldo_v106.code = material_respaldo_v106.shader.code.replace(
				"render_mode diffuse_burley, specular_schlick_ggx;",
				"render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;"
			)
			material_respaldo_v106.shader = shader_respaldo_v106
		materiales_terreno_cache_v106[clave_material_v106] = material_respaldo_v106
		return material_respaldo_v106
	if cesped_color_v106 == null:
		cesped_color_v106 = tierra_color_v106
		print("V106: grass albedo faltante; usando Dirt como respaldo.")
	if tierra_color_v106 == null:
		tierra_color_v106 = cesped_color_v106
		print("V106: dirt albedo faltante; usando Grass como respaldo.")
	var cesped_normal_v106 = cargar_textura_terreno_v106("grass", "normal")
	var tierra_normal_v106 = cargar_textura_terreno_v106("dirt", "normal")
	var cesped_rough_v106 = cargar_textura_terreno_v106("grass", "roughness")
	var tierra_rough_v106 = cargar_textura_terreno_v106("dirt", "roughness")
	var cesped_ao_v106 = cargar_textura_terreno_v106("grass", "ao")
	var tierra_ao_v106 = cargar_textura_terreno_v106("dirt", "ao")

	if cesped_color_v106 != null:
		material_v106.set_shader_parameter("cesped_color", cesped_color_v106)
	if tierra_color_v106 != null:
		material_v106.set_shader_parameter("tierra_color", tierra_color_v106)
	if cesped_normal_v106 != null:
		material_v106.set_shader_parameter("cesped_normal", cesped_normal_v106)
	if tierra_normal_v106 != null:
		material_v106.set_shader_parameter("tierra_normal", tierra_normal_v106)
	if cesped_rough_v106 != null:
		material_v106.set_shader_parameter("cesped_roughness", cesped_rough_v106)
	if tierra_rough_v106 != null:
		material_v106.set_shader_parameter("tierra_roughness", tierra_rough_v106)
	if cesped_ao_v106 != null:
		material_v106.set_shader_parameter("cesped_ao", cesped_ao_v106)
	if tierra_ao_v106 != null:
		material_v106.set_shader_parameter("tierra_ao", tierra_ao_v106)

	material_v106.set_shader_parameter("tiene_cesped_normal", cesped_normal_v106 != null)
	material_v106.set_shader_parameter("tiene_tierra_normal", tierra_normal_v106 != null)
	material_v106.set_shader_parameter("tiene_cesped_roughness", cesped_rough_v106 != null)
	material_v106.set_shader_parameter("tiene_tierra_roughness", tierra_rough_v106 != null)
	material_v106.set_shader_parameter("tiene_cesped_ao", cesped_ao_v106 != null)
	material_v106.set_shader_parameter("tiene_tierra_ao", tierra_ao_v106 != null)
	materiales_terreno_cache_v106[clave_material_v106] = material_v106
	return material_v106


func crear_material_roca_texturizado_v106(doble_cara: bool = true) -> StandardMaterial3D:
	var clave_material_v106 = "roca_texturizada_v106"
	if materiales_terreno_cache_v106.has(clave_material_v106):
		return materiales_terreno_cache_v106[clave_material_v106] as StandardMaterial3D

	var material_v106 = StandardMaterial3D.new()
	var color_roca_v106 = cargar_textura_terreno_v106("rock", "albedo")
	material_v106.albedo_color = Color.WHITE if color_roca_v106 != null else Color("#77766f")
	material_v106.albedo_texture = color_roca_v106
	if color_roca_v106 == null:
		push_warning("V106: no se encontró color de Rock; se usa un gris piedra de respaldo.")
	material_v106.normal_texture = cargar_textura_terreno_v106("rock", "normal")
	material_v106.normal_enabled = material_v106.normal_texture != null
	material_v106.normal_scale = 0.58
	material_v106.roughness_texture = cargar_textura_terreno_v106("rock", "roughness")
	material_v106.roughness = 0.96
	material_v106.ao_texture = cargar_textura_terreno_v106("rock", "ao")
	material_v106.ao_enabled = material_v106.ao_texture != null
	material_v106.uv1_triplanar = true
	material_v106.uv1_world_triplanar = true
	material_v106.uv1_scale = Vector3.ONE * 0.13
	material_v106.cull_mode = BaseMaterial3D.CULL_DISABLED if doble_cara else BaseMaterial3D.CULL_BACK
	materiales_terreno_cache_v106[clave_material_v106] = material_v106
	return material_v106


var material_suelo_montana_v105: ShaderMaterial = null

func crear_material_suelo_montana_doble_v105() -> ShaderMaterial:
	return crear_material_suelo_texturizado_v106(true)


func crear_material_roca_doble_v105(color: Color) -> Material:
	return crear_material_roca_texturizado_v106(true)


func crear_material_suelo() -> ShaderMaterial:
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
varying vec3 posicion_mundo;
float hash_suelo(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float ruido_suelo(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash_suelo(i);
    float b = hash_suelo(i + vec2(1.0, 0.0));
    float c = hash_suelo(i + vec2(0.0, 1.0));
    float d = hash_suelo(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
    posicion_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    // Capas de variación para evitar que el suelo parezca una única superficie plana.
    float manchas = ruido_suelo(posicion_mundo.xz * 0.018);
    float parches = ruido_suelo(posicion_mundo.xz * 0.075);
    float detalle = ruido_suelo(posicion_mundo.xz * 0.24);
    vec3 hierba_sombra = vec3(0.105, 0.185, 0.075);
    vec3 hierba_media = vec3(0.205, 0.315, 0.115);
    vec3 hierba_sol = vec3(0.34, 0.405, 0.17);
    vec3 color = mix(hierba_sombra, hierba_media, smoothstep(0.18, 0.78, manchas));
    color = mix(color, hierba_sol, smoothstep(0.48, 0.88, parches) * 0.48);
    // Pequeñas zonas de tierra y vegetación seca mezcladas con la hierba.
    float tierra = smoothstep(0.70, 0.91, detalle) * (0.35 + manchas * 0.65);
    color = mix(color, vec3(0.30, 0.255, 0.145), tierra * 0.34);
    float grano = ruido_suelo(posicion_mundo.xz * 2.8);
    float distancia = distance(CAMERA_POSITION_WORLD, posicion_mundo);
    float detalle_cerca = 1.0 - smoothstep(14.0, 58.0, distancia);
    color *= 1.0 + (grano - 0.5) * 0.30 * detalle_cerca;
    ALBEDO = color;
    ROUGHNESS = 0.98;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	return material



func crear_material_arena() -> ShaderMaterial:
	var clave = "arena_procedural_v1"
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
varying vec3 posicion_arena;
float hash_arena(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float ruido_arena(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash_arena(i), hash_arena(i + vec2(1.0, 0.0)), f.x),
		mix(hash_arena(i + vec2(0.0, 1.0)), hash_arena(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	posicion_arena = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float manchas = ruido_arena(posicion_arena.xz * 0.42);
	float grano = ruido_arena(posicion_arena.xz * 5.5);
	float piedritas = smoothstep(0.78, 0.94, ruido_arena(posicion_arena.xz * 12.0));
	vec3 arena_seca = vec3(0.48, 0.39, 0.24);
	vec3 arena_clara = vec3(0.72, 0.62, 0.42);
	vec3 color = mix(arena_seca, arena_clara, manchas * 0.78);
	color *= 0.91 + grano * 0.16;
	color = mix(color, vec3(0.34, 0.32, 0.25), piedritas * 0.20);
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	materiales_compartidos[clave] = material
	return material


func crear_material_agua(color_profundo: Color, color_superficie: Color, fuerza_ola: float) -> ShaderMaterial:
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 agua_profunda : source_color = vec4(0.04, 0.19, 0.29, 1.0);
uniform vec4 agua_superficie : source_color = vec4(0.22, 0.52, 0.65, 1.0);
uniform float fuerza_ola = 0.12;
uniform float velocidad_ola = 1.0;
void vertex() {
    vec3 posicion_mundo_agua = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float ola_a = sin(posicion_mundo_agua.x * 0.026 + TIME * velocidad_ola);
    float ola_b = cos(posicion_mundo_agua.z * 0.021 - TIME * velocidad_ola * 0.83);
    VERTEX.y += (ola_a * 0.65 + ola_b * 0.35) * fuerza_ola;
}
void fragment() {
    float ondas = sin(UV.x * 42.0 + TIME * 1.05) * cos(UV.y * 31.0 - TIME * 0.82);
    float reflejo = smoothstep(0.70, 0.98, ondas);
    vec3 color = mix(agua_profunda.rgb, agua_superficie.rgb, 0.48 + ondas * 0.12);
    color += vec3(0.28, 0.38, 0.42) * reflejo * 0.16;
    ALBEDO = color;
    METALLIC = 0.025;
    ROUGHNESS = 0.28;
    SPECULAR = 0.62;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("agua_profunda", color_profundo)
	material.set_shader_parameter("agua_superficie", color_superficie)
	material.set_shader_parameter("fuerza_ola", fuerza_ola)
	material.set_shader_parameter("velocidad_ola", 1.0)
	return material


func obtener_malla_caja(tam: Vector3) -> BoxMesh:
	var clave = "%.3f|%.3f|%.3f" % [tam.x, tam.y, tam.z]
	if mallas_caja_compartidas.has(clave):
		return mallas_caja_compartidas[clave] as BoxMesh
	var forma = BoxMesh.new()
	forma.size = tam
	mallas_caja_compartidas[clave] = forma
	return forma


func obtener_malla_cilindro(radio_superior: float, radio_inferior: float, alto: float, segmentos: int) -> CylinderMesh:
	var clave = "%.3f|%.3f|%.3f|%d" % [radio_superior, radio_inferior, alto, segmentos]
	if mallas_cilindro_compartidas.has(clave):
		return mallas_cilindro_compartidas[clave] as CylinderMesh
	var forma = CylinderMesh.new()
	forma.top_radius = radio_superior
	forma.bottom_radius = radio_inferior
	forma.height = alto
	forma.radial_segments = segmentos
	mallas_cilindro_compartidas[clave] = forma
	return forma


func caja(padre: Node3D, tam: Vector3, pos: Vector3,
		color: Color, colision: bool = false):
	var mesh = MeshInstance3D.new()
	mesh.mesh = obtener_malla_caja(tam)
	mesh.material_override = obtener_material_visual(color)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mesh)
	mesh.position = pos
	if colision:
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = tam
		col.shape = shape
		padre.add_child(col)
		col.position = pos
	return mesh


func esfera(padre: Node3D, pos: Vector3,
		tam: Vector3, color: Color):
	var mesh = MeshInstance3D.new()
	if malla_esfera_compartida == null:
		malla_esfera_compartida = SphereMesh.new()
		malla_esfera_compartida.radius = 0.5
		malla_esfera_compartida.height = 1.0
		malla_esfera_compartida.radial_segments = 16
		malla_esfera_compartida.rings = 10
	mesh.mesh = malla_esfera_compartida
	mesh.material_override = obtener_material_visual(color)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mesh)
	mesh.position = pos
	mesh.scale = tam
	return mesh


func crear_cilindro_visual(padre: Node3D, pos: Vector3, radio_superior: float, radio_inferior: float, alto: float, color: Color, segmentos: int = 8):
	var visual = MeshInstance3D.new()
	visual.mesh = obtener_malla_cilindro(radio_superior, radio_inferior, alto, segmentos)
	visual.material_override = obtener_material_visual(color, 0.92)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.position = pos
	padre.add_child(visual)
	return visual


func crear_rama_visual(padre: Node3D, inicio: Vector3, fin: Vector3, radio: float, color: Color):
	var direccion = fin - inicio
	var largo = maxf(0.1, direccion.length())
	var rama = crear_cilindro_visual(padre, (inicio + fin) * 0.5, radio * 0.70, radio, largo, color, 8)
	rama.quaternion = Quaternion(Vector3.UP, direccion.normalized())
	return rama


func crear_mundo():
	var ambiente = WorldEnvironment.new()
	var env = Environment.new()
	# Cielo procedural con horizonte suave, en vez de un color plano.
	var cielo = Sky.new()
	material_cielo_visual = ProceduralSkyMaterial.new()
	var material_cielo = material_cielo_visual
	material_cielo.sky_top_color = Color("#3976a4")
	material_cielo.sky_horizon_color = Color("#b9d9e8")
	material_cielo.ground_bottom_color = Color("#293b35")
	material_cielo.ground_horizon_color = Color("#91a88c")
	cielo.sky_material = material_cielo
	env.background_mode = Environment.BG_SKY
	env.sky = cielo
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c7d8e2")
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color("#a9c9d7")
	env.fog_density = 0.00038
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_strength = 0.55
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.08
	entorno_visual = env
	ambiente.environment = env
	add_child(ambiente)

	luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48, -32, 0)
	luz.light_color = Color("#fff0d8")
	luz.light_energy = 1.18
	luz.shadow_enabled = true
	luz.shadow_bias = 0.045
	luz.directional_shadow_max_distance = 420.0
	add_child(luz)
	crear_cielo_detallado()
	crear_oceano()

	var suelo = StaticBody3D.new()
	suelo.name = "Terreno_Continente_Excavable"
	suelo.set_meta("suelo_excavable", true)
	add_child(suelo)
	var malla_suelo = caja(suelo, Vector3(960, 0.2, 960),
		Vector3(0, -0.1, 0), Color("#527b40"), false)
	# V114: la superficie visible pasa a ser un plano sin caras laterales ni parte inferior.
	# Se conserva la colisión en caja para el terreno fuera de los lagos.
	var plano_terreno_v114 = PlaneMesh.new()
	plano_terreno_v114.size = Vector2(960.0, 960.0)
	malla_suelo.mesh = plano_terreno_v114
	malla_suelo.position = Vector3.ZERO
	print("ECLIPSE V114: suelo visual plano; sin caras inferiores visibles bajo los lagos.")
	material_suelo_continente_v113 = crear_material_suelo_texturizado_v106(false)
	malla_suelo.material_override = material_suelo_continente_v113

	var rng = RandomNumberGenerator.new()
	rng.seed = 12345

	for i in range(145):
		var p = Vector3(rng.randf_range(-150, 150), 0,
			rng.randf_range(-150, 150))
		if p.length() > 5:
			crear_arbol(p)

	for i in range(58):
		crear_roca(Vector3(rng.randf_range(-135, 135), 0,
			rng.randf_range(-135, 135)))

	for i in range(55):
		crear_arbusto(Vector3(rng.randf_range(-120, 120), 0,
			rng.randf_range(-120, 120)))

	# Nuevos recursos comestibles repartidos por el bosque.
	for i in range(22):
		crear_planta_bayas(Vector3(rng.randf_range(-130, 130), 0,
			rng.randf_range(-130, 130)))

	# Dos puntos de agua fáciles de encontrar durante la exploración.
	crear_fuente_agua(Vector3(-8, 0, -10))
	crear_fuente_agua(Vector3(32, 0, 24))

	crear_arbol(Vector3(3, 0, -5))
	crear_roca(Vector3(-3, 0, -5))
	crear_piedrita(Vector3(-1, 0, -2))
	for i in range(18):
		crear_piedrita(Vector3(rng.randf_range(-35, 35), 0, rng.randf_range(-35, 35)))
	crear_arbusto(Vector3(0, 0, -7))

	for i in range(40):
		crear_animal(Vector3(rng.randf_range(-245, 245), 0,
			rng.randf_range(-245, 245)))

	# Manadas de vacas en la pradera central: fauna tranquila y reconocible.
	for i in range(8):
		crear_animal(Vector3(rng.randf_range(-92, 88), 0, rng.randf_range(-82, 86)), "Vaca")

	# Nuevos animales GLB en zonas apropiadas del mapa.
	for i in range(3):
		crear_animal(Vector3(rng.randf_range(-80, 80), 0, rng.randf_range(105, 175)), "Caballo")
	for i in range(3):
		crear_animal(Vector3(rng.randf_range(-155, -75), 0, rng.randf_range(-80, 10)), "Alpaca")
	for i in range(4):
		crear_animal(Vector3(rng.randf_range(15, 75), 0, rng.randf_range(-55, 5)), "Gallina")
	for i in range(2):
		crear_animal(Vector3(rng.randf_range(85, 145), 0, rng.randf_range(115, 175)), "Burro")
	for i in range(2):
		crear_animal(Vector3(rng.randf_range(-65, 15), 0, rng.randf_range(70, 135)), "Perro")

	# Dragones raros: se encuentran explorando, no aparecen cerca del refugio inicial.
	crear_dragon(Vector3(-88, 0, -118), "Dragon de bosque", Color("#4d9b68"), 1.0)
	crear_dragon(Vector3(-235, 0, 175), "Dragon de bosque", Color("#4d9b68"), 1.0)
	crear_dragon(Vector3(245, 0, -205), "Dragon de bosque", Color("#4d9b68"), 1.0)
	crear_dragon(Vector3(138, 0, 78), "Dragon de fuego", Color("#c85b37"), 1.15)
	crear_dragon(Vector3(-225, 0, -210), "Dragon de fuego", Color("#c85b37"), 1.15)
	crear_dragon(Vector3(250, 0, 215), "Dragon de fuego", Color("#c85b37"), 1.15)
	crear_dragon(Vector3(82, 0, -132), "Dragon de hielo", Color("#75b9d1"), 1.05)
	crear_dragon(Vector3(245, 0, -25), "Dragon de hielo", Color("#75b9d1"), 1.05)
	crear_dragon(Vector3(-245, 0, 225), "Dragon de hielo", Color("#75b9d1"), 1.05)
	crear_dragon(Vector3(-145, 0, 22), "Dragon ancestral", Color("#9875bd"), 1.3)
	crear_dragon(Vector3(210, 0, -235), "Dragon ancestral", Color("#9875bd"), 1.3)
	crear_dragon(Vector3(-205, 0, 245), "Dragon ancestral", Color("#9875bd"), 1.3)

	# V157: el maestro de mejoras ya no aparece junto al punto inicial.
	# Se coloca dentro del salón comunal de la primera aldea.

	# Refugios separados para premiar la exploración.
	crear_cabana(Vector3(-72, 0, -58), 0.35, 0)
	crear_cabana(Vector3(78, 0, -105), -0.55, 1)
	crear_cabana(Vector3(-118, 0, 82), 0.8, 2)
	crear_cabana(Vector3(122, 0, 48), -0.25, 3)
	crear_cabana(Vector3(18, 0, 132), 0.1, 4)

	# Relieve y zonas naturales para que el mapa tenga más variedad.
	crear_montana(Vector3(-125, 0, -105), 19.0, 13.0)
	crear_montana(Vector3(132, 0, -118), 21.0, 15.0)
	crear_montana(Vector3(145, 0, 118), 18.0, 12.0)
	crear_montana(Vector3(-142, 0, 132), 17.0, 12.0)
	# V102: cordilleras nuevas en distintas regiones del continente.
	crear_montanas_extra_v102()

	# Lagos en zonas separadas del punto inicial y de las cabañas.
	crear_lago(Vector3(-92, 0, 18), Vector2(13, 9), 0.9)
	crear_lago(Vector3(62, 0, 72), Vector2(16, 11), 2.6)
	crear_lago(Vector3(5, 0, -125), Vector2(12, 8), 1.1)

	# Solo una fortaleza principal en el continente, lejos de lagos y ríos.
	# La segunda fortaleza queda en la isla arcana, a una gran distancia.
	crear_castillo(Vector3(-365, 0, -115), 0.25, 0)

	# Río serpenteante en el sector este del mapa.
	crear_rio([Vector3(118, 0, -65), Vector3(105, 0, -35), Vector3(119, 0, -5), Vector3(104, 0, 25), Vector3(116, 0, 55), Vector3(96, 0, 85)])

	# BIOMAS DEL CONTINENTE PRINCIPAL: el terreno ahora mide 960 x 960.
	# Los parches ovalados y la vegetación propia rompen la apariencia de llanura uniforme.
	crear_zona_bioma_organica(Vector3(-305, 0.012, -275), Vector2(205, 185), Color("#426746"), "Bosque ancestral", 11)
	crear_zona_bioma_organica(Vector3(-300, 0.013, 55), Vector2(190, 225), Color("#365e43"), "Bosque de secuoyas", 12)
	crear_zona_bioma_organica(Vector3(-295, 0.014, 295), Vector2(205, 165), Color("#52684f"), "Pantano", 13)
	crear_zona_bioma_organica(Vector3(300, 0.015, 65), Vector2(215, 205), Color("#8b7447"), "Bosque otoñal", 14)
	crear_zona_bioma_organica(Vector3(305, 0.016, -305), Vector2(195, 180), Color("#91a6a5"), "Tundra", 15)
	crear_zona_bioma_organica(Vector3(305, 0.017, 305), Vector2(205, 180), Color("#c1a16b"), "Desierto", 16)
	crear_zona_bioma_organica(Vector3(5, 0.018, -35), Vector2(190, 165), Color("#829b57"), "Pradera dorada", 17)

	crear_lago(Vector3(-340, 0, 265), Vector2(18, 12), 4.1)
	crear_lago(Vector3(360, 0, 210), Vector2(17, 12), 2.8)
	crear_lago(Vector3(270, 0, -390), Vector2(15, 10), 3.6)
	crear_rio([Vector3(-430, 0, 120), Vector3(-390, 0, 150), Vector3(-350, 0, 175), Vector3(-315, 0, 210)])

	# Bosques con árboles de siluetas distintas: secuoyas, sauces, pinos y copas otoñales.
	poblar_bioma(Vector3(-305, 0, -275), Vector2(190, 170), 2, 70, 24, "Hongos", Color("#aa78c7"), "hongo", 11)
	poblar_bioma(Vector3(-300, 0, 55), Vector2(175, 205), 2, 80, 22, "Hierbas medicinales", Color("#83b86c"), "helecho", 12)
	poblar_bioma(Vector3(-295, 0, 295), Vector2(185, 145), 4, 24, 22, "Hongos", Color("#a879c5"), "hongo", 13)
	poblar_bioma(Vector3(300, 0, 65), Vector2(190, 180), 3, 45, 24, "Flores lunares", Color("#e2bd68"), "flor", 14)
	poblar_bioma(Vector3(305, 0, -305), Vector2(175, 160), 1, 28, 18, "Hierbas medicinales", Color("#a8c7b7"), "helecho", 15)
	poblar_bioma(Vector3(5, 0, -35), Vector2(165, 140), 0, 6, 18, "Flores lunares", Color("#e6c65e"), "flor", 17)

	# Vegetación de borde y rocas en las regiones que antes estaban casi vacías.
	for i in range(38):
		var borde_pos = Vector3(rng.randf_range(-445, 445), 0, rng.randf_range(-445, 445))
		if borde_pos.length() > 260.0 and not esta_en_lago_o_rio(borde_pos) and not esta_cerca_de_montana_v102(borde_pos, 6.0):
			crear_arbol(borde_pos)
	for i in range(28):
		var roca_pos_v101 = Vector3(rng.randf_range(-440, 440), 0, rng.randf_range(-440, 440))
		if not esta_cerca_de_montana_v102(roca_pos_v101, 4.0):
			crear_roca(roca_pos_v101)

	# Nuevos relieves y lagunas secundarias para que cada zona tenga puntos de referencia.
	crear_montana(Vector3(440, 0, -435), 26.0, 18.0)
	crear_montana(Vector3(-410, 0, -385), 23.0, 16.0)
	# V104: reemplazamos la escena 200 x 200 con borde rectangular por relieve natural modular.
	# El puente ahora se construye con la mesa nueva y no arrastra el bloque de terreno antiguo.
	crear_montana(Vector3(-62, 0, 390), 25.0, 22.0)
	crear_montana(Vector3(0, 0, 430), 29.0, 25.0)
	crear_montana(Vector3(62, 0, 390), 24.0, 21.0)

	# Fauna por hábitat: nuevos osos, alces, cabras, búhos, cocodrilos y nutrias.
	for i in range(4):
		crear_animal(Vector3(rng.randf_range(-385, -235), 0, rng.randf_range(-355, -190)), "Oso")
	for i in range(7):
		crear_animal(Vector3(rng.randf_range(-390, -215), 0, rng.randf_range(-170, 5)), "Alce")
	for i in range(6):
		crear_animal(Vector3(rng.randf_range(235, 420), 0, rng.randf_range(-385, -220)), "Cabra montes")
	for i in range(6):
		crear_animal(Vector3(rng.randf_range(220, 400), 0, rng.randf_range(-15, 165)), "Buho")
	for i in range(7):
		crear_animal(Vector3(rng.randf_range(-380, -215), 0, rng.randf_range(235, 390)), "Cocodrilo")
	for i in range(4):
		crear_animal(Vector3(rng.randf_range(-360, -210), 0, rng.randf_range(180, 340)), "Nutria")

	# Recursos especiales: peces, cristales y cactus en las zonas correspondientes.
	for i in range(12):
		crear_recurso_especial(Vector3(randf_range(45, 82), 0, randf_range(60, 88)), "Pescado", Color("#6bbbd0"))
	for i in range(14):
		crear_recurso_especial(Vector3(randf_range(300, 420), 0, randf_range(280, 405)), "Cristal dracónico", Color("#a77be8"))
	for i in range(28):
		crear_cactus(Vector3(randf_range(230, 430), 0, randf_range(220, 430)))

	# Ruinas antiguas del continente: pequeños objetivos de exploración con cofres.
	crear_ruina_antigua(Vector3(-420, 0, 35), 0)
	crear_ruina_antigua(Vector3(420, 0, 35), 1)
	crear_ruina_antigua(Vector3(235, 0, 425), 2)

	# Más lagos distribuidos por el continente.
	crear_lago(Vector3(-48, 0, 104), Vector2(10, 7), 0.85)
	crear_lago(Vector3(128, 0, -28), Vector2(12, 8), 1.8)
	crear_lago(Vector3(-148, 0, -18), Vector2(9, 7), 3.0)
	crear_lago(Vector3(22, 0, 154), Vector2(11, 7), 1.2)
	crear_lago(Vector3(154, 0, 112), Vector2(10, 7), 2.3)
	crear_lago(Vector3(-18, 0, -168), Vector2(11, 8), 1.0)
	crear_lago(Vector3(-118, 0, 130), Vector2(9, 6), 3.4)

	# Cuatro islas grandes con biomas, recursos y una entrada de mina cada una.
	crear_isla(Vector3(-640, 0, 0), "Isla del Bosque", Color("#668c50"), 0)
	crear_isla(Vector3(640, 0, 0), "Isla Rocosa", Color("#8a806c"), 1)
	crear_isla(Vector3(0, 0, -640), "Isla Boreal", Color("#78949a"), 2)
	crear_isla(Vector3(0, 0, 640), "Isla Tropical", Color("#6c9a58"), 3)

	# Cuatro islas lejanas activas; la Isla del Archimago vuelve a su posición elevada reservada.
	crear_isla(Vector3(-900, 0, -900), "Isla de las Sombras", Color("#655b78"), 4)
	crear_isla(Vector3(900, 0, -900), "Isla Volcánica", Color("#a36a4b"), 5)
	crear_isla(Vector3(-900, 0, 900), "Isla de Cristal", Color("#7891b7"), 6)
	crear_isla(Vector3(900, 0, 900), "Isla del Archimago", Color("#587e9b"), 7)

	# Cada isla tiene un comerciante especializado; sus objetos se pagan con oro minado.
	crear_vendedor_isla(Vector3(-640, 0, 0) + Vector3(48, 0, -6), "Herbolario del Bosque", "boticario", Color("#668c50"))
	crear_vendedor_isla(Vector3(640, 0, 0) + Vector3(48, 0, -6), "Herrero de la Isla Rocosa", "herrero", Color("#8a806c"))
	crear_vendedor_isla(Vector3(0, 0, -640) + Vector3(48, 0, -6), "Cazador Boreal", "cazador", Color("#78949a"))
	crear_vendedor_isla(Vector3(0, 0, 640) + Vector3(48, 0, -6), "Marinero Tropical", "marinero", Color("#6c9a58"))
	crear_vendedor_isla(Vector3(-900, 0, -900) + Vector3(48, 0, -6), "Mercader de las Sombras", "ocultista", Color("#655b78"))
	crear_vendedor_isla(Vector3(900, 0, -900) + Vector3(28, 0, -10), "Forjador Volcánico", "forjador", Color("#a36a4b"))
	crear_vendedor_isla(Vector3(-900, 0, 900) + Vector3(48, 0, -6), "Cristalero", "cristalero", Color("#7891b7"))

	# Torres antiguas, magos guardianes y una zona volcánica peligrosa.
	crear_torre_arcana(Vector3(-900, 0, -900) + Vector3(8, 0, -8), Color("#8066a8"))
	crear_torre_arcana(Vector3(-900, 0, 900) + Vector3(8, 0, -8), Color("#7bb7db"))
	crear_mago(Vector3(-900, 0, -900) + Vector3(70, 0.55, 0), "Mago de sombras", Color("#79589f"), 0)
	crear_mago(Vector3(900, 0, -900) + Vector3(-22, 0, 22), "Mago de fuego", Color("#c66b45"), 1)
	crear_mago(Vector3(-900, 0, 900) + Vector3(-22, 0, 22), "Mago de hielo", Color("#71b6d3"), 2)
	crear_mago(Vector3(900.0, float(get_meta("archimago_superficie_minima_v288", 150.0)) + 60.0, 900.0), "Archimago", Color("#a78be8"), 3)
	if _resolver_isla_fuego_flotante_v178().is_empty():
		crear_zona_lava(Vector3(900, 0.06, -900) + Vector3(25, 0, 20), Vector2(18, 13))

	# V210: cuatro copias EXACTAS de Castle with keep en los cuatro puntos cardinales.
	# Se llama a la misma función para conservar idénticos GLB, escala, colisiones, trono y jefe.
	crear_castillo(Vector3(-640, 0, 0) + Vector3(-28, 0, -24), -0.45, 1) # Isla del Bosque
	crear_castillo(Vector3(640, 0, 0) + Vector3(-28, 0, -24), -0.45, 2) # Isla Rocosa
	crear_castillo(Vector3(0, 0, -640) + Vector3(-28, 0, -24), -0.45, 4) # Isla Boreal
	crear_castillo(Vector3(0, 0, 640) + Vector3(-28, 0, -24), -0.45, 5) # Isla Tropical

	# Entradas de mina grandes y visibles en el continente.
	crear_cueva(Vector3(-158, 0, -82), "MINA DEL BOSQUE")
	crear_cueva(Vector3(176, 0, -72), "MINA DE LA TUNDRA")

	# Se eliminó la fortaleza del desierto para evitar castillos demasiado juntos.
	# El botín de exploración del desierto queda en ruinas y campamentos menores.

	# Naufragios explorables en las rutas marítimas entre el continente y las islas.
	crear_naufragio(Vector3(535, -0.22, 155), 0.35, 0)
	crear_naufragio(Vector3(-535, -0.22, -155), -0.6, 1)
	crear_naufragio(Vector3(155, -0.22, -535), 0.95, 2)
	# V185: tráfico marítimo decorativo en mar abierto, separado de costas y naufragios.
	crear_barco_oceano_v185(Vector3(690, -0.24, 235), "carguero", 0, -0.48)
	crear_barco_oceano_v185(Vector3(-690, -0.24, -245), "velero", 1, 0.72)
	crear_barco_oceano_v185(Vector3(250, -0.24, -690), "pesca", 2, 1.15)
	crear_barco_oceano_v185(Vector3(-275, -0.24, 690), "pesca", 3, -1.0)

	# Relieves nuevos, colocados solo en zonas libres del continente.
	crear_paisajes_v39()
	crear_pastizal_v67()
	crear_flores_v68()
	crear_vegetacion_extendida_v99()

	# V154: cinco aldeas pequeñas, separadas por regiones del continente.
	crear_aldea_v153(Vector3(-330, 0, -255), "Aldea del Bosque Antiguo", Color("#72965c"), 0)
	crear_aldea_v153(Vector3(-330, 0, 85), "Aldea de las Secuoyas", Color("#557b4a"), 1)
	crear_aldea_v153(Vector3(-305, 0, 305), "Aldea del Pantano", Color("#73805a"), 2)
	crear_aldea_v153(Vector3(315, 0, -315), "Aldea de la Tundra", Color("#7795a8"), 3)
	crear_aldea_v153(Vector3(320, 0, 305), "Aldea del Desierto", Color("#b48b56"), 4)

	# Tiburones patrullan el océano; solo persiguen al jugador que está nadando.
	crear_tiburon(Vector3(535, -0.10, 35), 0)
	crear_tiburon(Vector3(-535, -0.10, 110), 1)
	crear_tiburon(Vector3(75, -0.10, 535), 2)
	crear_tiburon(Vector3(-90, -0.10, -535), 3)
	crear_tiburon(Vector3(535, -0.10, -260), 4)
	crear_tiburon(Vector3(-535, -0.10, 260), 5)
	crear_tiburon(Vector3(620, -0.10, 135), 6)
	crear_tiburon(Vector3(-615, -0.10, -125), 7)
	crear_tiburon(Vector3(760, -0.10, 820), 8)
	crear_tiburon(Vector3(-780, -0.10, -820), 9)
	# V182: densifica el bosque central sin tapar pueblos, lagos ni castillos.
	crear_bosque_central_v182()


# V182: refuerza el bosque del continente con grupos adicionales, respetando lagos,
# montañas, edificios y recursos existentes. La cantidad está moderada para PC modestos.
func crear_bosque_central_v182() -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 182026
	var arboles_creados = 0
	var intentos = 0
	while arboles_creados < 105 and intentos < 1800:
		intentos += 1
		var angulo = rng.randf_range(0.0, TAU)
		var radio = sqrt(rng.randf_range(58.0 * 58.0, 248.0 * 248.0))
		var punto = Vector3(cos(angulo) * radio, 0.0, sin(angulo) * radio)
		if esta_en_lago_o_rio(punto) or esta_cerca_de_montana_v102(punto, 11.0):
			continue
		var libre = true
		for existente in objetos_mapa:
			if Vector2(punto.x - existente.x, punto.z - existente.z).length() < 9.0:
				libre = false
				break
		if not libre:
			continue
		for zona in zonas_tierra_segura:
			var centro_zona: Vector3 = zona.get("centro", Vector3.ZERO)
			var radio_zona: Vector2 = zona.get("radio", Vector2.ZERO)
			if Vector2(punto.x - centro_zona.x, punto.z - centro_zona.z).length() < maxf(radio_zona.x, radio_zona.y) + 7.0:
				libre = false
				break
		if not libre:
			continue
		crear_arbol(punto, rng.randi_range(0, 5))
		arboles_creados += 1

	var arbustos_creados = 0
	intentos = 0
	while arbustos_creados < 78 and intentos < 1400:
		intentos += 1
		var angulo_arbusto = rng.randf_range(0.0, TAU)
		var radio_arbusto = sqrt(rng.randf_range(45.0 * 45.0, 255.0 * 255.0))
		var punto_arbusto = Vector3(cos(angulo_arbusto) * radio_arbusto, 0.0, sin(angulo_arbusto) * radio_arbusto)
		if esta_en_lago_o_rio(punto_arbusto) or esta_cerca_de_montana_v102(punto_arbusto, 7.0):
			continue
		var libre_arbusto = true
		for existente in objetos_mapa:
			if Vector2(punto_arbusto.x - existente.x, punto_arbusto.z - existente.z).length() < 4.0:
				libre_arbusto = false
				break
		if not libre_arbusto:
			continue
		crear_arbusto(punto_arbusto)
		arbustos_creados += 1
	print("ECLIPSE V182: bosque central reforzado | árboles=", arboles_creados, " | arbustos=", arbustos_creados)


# V182: añade árboles sobre las zonas planas de la isla volcánica usando la colisión real del GLB.
func crear_vegetacion_isla_fuego_v182(pos: Vector3) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var rng = RandomNumberGenerator.new()
	rng.seed = 182905
	var creados = 0
	var intentos = 0
	while creados < 14 and intentos < 240:
		intentos += 1
		var angulo = rng.randf_range(0.0, TAU)
		var radio = sqrt(rng.randf_range(20.0 * 20.0, 72.0 * 72.0))
		var xz = Vector3(pos.x + cos(angulo) * radio, 0.0, pos.z + sin(angulo) * radio)
		var ocupado = false
		for existente in objetos_mapa:
			if Vector2(xz.x - existente.x, xz.z - existente.z).length() < 10.0:
				ocupado = true
				break
		if ocupado:
			continue
		var consulta = PhysicsRayQueryParameters3D.create(xz + Vector3(0, 500, 0), xz + Vector3(0, -500, 0))
		consulta.collision_mask = 1
		var resultado = get_world_3d().direct_space_state.intersect_ray(consulta)
		if resultado.is_empty() or not resultado.has("position"):
			continue
		var normal: Vector3 = resultado.get("normal", Vector3.UP)
		if normal.y < 0.76:
			continue
		var punto = resultado["position"] + Vector3(0, 0.04, 0)
		crear_arbol(punto, [0, 1, 5][rng.randi_range(0, 2)])
		creados += 1
	print("ECLIPSE V182: vegetación volcánica colocada sobre la isla | árboles=", creados)


func crear_cielo_detallado():
	# Sol visible, además de la luz direccional que ilumina el terreno.
	sol_visual = Node3D.new()
	sol_visual.name = "Sol"
	add_child(sol_visual)
	var disco_solar = esfera(sol_visual, Vector3.ZERO, Vector3(10, 10, 10), Color("#ffe7a1"))
	var material_sol = StandardMaterial3D.new()
	material_sol.albedo_color = Color("#ffe7a1")
	material_sol.emission_enabled = true
	material_sol.emission = Color("#ffd16a")
	material_sol.emission_energy_multiplier = 1.25
	disco_solar.material_override = material_sol
	var halo_solar = esfera(sol_visual, Vector3.ZERO, Vector3(13, 13, 13), Color(1.0, 0.78, 0.38, 0.16))
	var material_halo = StandardMaterial3D.new()
	material_halo.albedo_color = Color(1.0, 0.78, 0.38, 0.13)
	material_halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_halo.emission_enabled = true
	material_halo.emission = Color("#ffbe58")
	material_halo.emission_energy_multiplier = 0.42
	halo_solar.material_override = material_halo
	sol_visual.position = Vector3(-65, 72, -105)

	# V153: luna low-poly ligera, creada con malla sencilla para no cargar la GPU.
	luna_visual_v153 = Node3D.new()
	luna_visual_v153.name = "Luna_V153"
	luna_visual_v153.visible = false
	add_child(luna_visual_v153)
	var disco_lunar_v153 = esfera(luna_visual_v153, Vector3.ZERO, Vector3(8.5, 8.5, 8.5), Color("#dce5f4"))
	var material_lunar_v153 = StandardMaterial3D.new()
	material_lunar_v153.albedo_color = Color("#dce5f4")
	material_lunar_v153.emission_enabled = true
	material_lunar_v153.emission = Color("#9eafd2")
	material_lunar_v153.emission_energy_multiplier = 0.32
	material_lunar_v153.roughness = 1.0
	disco_lunar_v153.material_override = material_lunar_v153
	for crater_v153 in [
		Vector3(-1.55, 1.15, -3.48),
		Vector3(1.35, -0.65, -3.62),
		Vector3(0.15, 2.05, -3.15)
	]:
		var marca_lunar_v153 = esfera(luna_visual_v153, crater_v153, Vector3(0.72, 0.55, 0.20), Color("#aebbd1"))
		marca_lunar_v153.material_override = material_lunar_v153

	for i in range(10):
		var nube = Node3D.new()
		add_child(nube)
		var x = randf_range(-1200, 1200)
		var z = randf_range(-1200, 1200)
		nube.position = Vector3(x, randf_range(34, 49), z)
		nube.set_meta("origen_nube_v62", nube.position)
		nube.set_meta("fase_nube_v62", float(i) * 1.7)
		nube.scale = Vector3(randf_range(1.3, 2.4), randf_range(0.7, 1.1), randf_range(1.1, 1.8))
		var tono = Color("#ffffff") if randf() > 0.25 else Color("#dce8f1")
		for j in range(5):
			var escala = randf_range(3.0, 5.5)
			esfera(nube, Vector3(randf_range(-5, 5), randf_range(-0.5, 1.2), randf_range(-2, 2)), Vector3(escala, escala * 0.42, escala * 0.68), tono)
		nubes.append(nube)

	# V154.1: paquete opcional de tres nubes low-poly en GLB (si se importó al proyecto).
	var ruta_nubes_glb_v153 = _resolver_glb_aldea_v153([
		"low-poly-faceted-clouds-set-of-3.glb",
		"low-poly-faceted-clouds.glb"
	])
	if not ruta_nubes_glb_v153.is_empty():
		for indice_nube_glb_v153 in range(3):
			var nube_glb_v153 = _poner_glb_visual_v144(
				self, ruta_nubes_glb_v153, "Nubes_Faceted_GLb_V153_%d" % indice_nube_glb_v153,
				Vector3(randf_range(-900, 900), randf_range(52, 76), randf_range(-900, 900)),
				Vector3(22, 6, 13), 0.0
			)
			if nube_glb_v153 != null:
				nube_glb_v153.set_meta("origen_nube_v62", nube_glb_v153.position)
				nube_glb_v153.set_meta("fase_nube_v62", float(indice_nube_glb_v153) * 1.9)
				nubes.append(nube_glb_v153)



func actualizar_cuerpos_celestes_v153() -> void:
	var centro_cielo_v153 = jugador.global_position if is_instance_valid(jugador) else Vector3.ZERO
	var mitad_ciclo_v153 = maxf(1.0, duracion * 0.5)
	var progreso_dia_v153 = clampf(tiempo / mitad_ciclo_v153, 0.0, 1.0)
	var progreso_noche_v153 = clampf((tiempo - mitad_ciclo_v153) / mitad_ciclo_v153, 0.0, 1.0)
	var angulo_dia_v153 = lerpf(0.0, PI, progreso_dia_v153)
	var angulo_noche_v153 = lerpf(0.0, PI, progreso_noche_v153)

	if is_instance_valid(sol_visual):
		var altura_sol_v153 = 58.0 + sin(angulo_dia_v153) * 92.0
		sol_visual.global_position = centro_cielo_v153 + Vector3(sin(angulo_dia_v153) * 190.0, altura_sol_v153, -210.0)
		sol_visual.visible = not noche
		sol_visual.rotation.z = sin(angulo_dia_v153) * 0.10

	if is_instance_valid(luna_visual_v153):
		var altura_luna_v153 = 58.0 + sin(angulo_noche_v153) * 92.0
		luna_visual_v153.global_position = centro_cielo_v153 + Vector3(sin(angulo_noche_v153) * 190.0, altura_luna_v153, -210.0)
		luna_visual_v153.visible = noche
		luna_visual_v153.rotation.y += 0.0008

	if is_instance_valid(luz):
		var angulo_luz_v153 = angulo_noche_v153 if noche else angulo_dia_v153
		luz.rotation_degrees = Vector3(-38.0 - sin(angulo_luz_v153) * 18.0, -25.0 + sin(angulo_luz_v153) * 24.0, 0.0)


func crear_zona_bioma(pos: Vector3, tam: Vector2, color: Color, nombre: String):
	var zona = MeshInstance3D.new()
	var malla = PlaneMesh.new()
	malla.size = tam
	zona.mesh = malla
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	zona.material_override = mat
	zona.position = pos
	zona.name = "Bioma_" + nombre
	add_child(zona)


func crear_zona_bioma_organica(pos: Vector3, tam: Vector2, color: Color, nombre: String, semilla: int):
	# Un único parche irregular con transición suave sustituye a los discos superpuestos.
	var rng = RandomNumberGenerator.new()
	rng.seed = semilla * 7919
	var segmentos = 56
	var puntos_interior: Array[Vector3] = []
	var puntos_medio: Array[Vector3] = []
	var puntos_borde: Array[Vector3] = []
	for i in range(segmentos):
		var angulo = TAU * float(i) / float(segmentos)
		var irregularidad = 1.0 + sin(angulo * 3.0 + float(semilla)) * 0.065
		irregularidad += sin(angulo * 7.0 + float(semilla) * 0.7) * 0.032
		irregularidad += rng.randf_range(-0.018, 0.018)
		var radio_x = tam.x * 0.5 * irregularidad
		var radio_z = tam.y * 0.5 * irregularidad
		var borde = Vector3(cos(angulo) * radio_x, 0.0, sin(angulo) * radio_z)
		puntos_interior.append(borde * 0.70)
		puntos_medio.append(borde * 0.87)
		puntos_borde.append(borde)

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro = Vector3.ZERO
	for i in range(segmentos):
		var siguiente = (i + 1) % segmentos
		# Centro e interior.
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(centro)
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(puntos_interior[siguiente])
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(puntos_interior[i])
		# Transición interior-media.
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(puntos_interior[i])
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(puntos_interior[siguiente])
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[siguiente])
		st.set_color(Color(1, 1, 1, 1))
		st.add_vertex(puntos_interior[i])
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[siguiente])
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[i])
		# Borde mezclado con el color natural del suelo.
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[i])
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[siguiente])
		st.set_color(Color(0, 0, 0, 1))
		st.add_vertex(puntos_borde[siguiente])
		st.set_color(Color(0.82, 0.82, 0.82, 1))
		st.add_vertex(puntos_medio[i])
		st.set_color(Color(0, 0, 0, 1))
		st.add_vertex(puntos_borde[siguiente])
		st.set_color(Color(0, 0, 0, 1))
		st.add_vertex(puntos_borde[i])
	st.generate_normals()
	var parche = MeshInstance3D.new()
	parche.name = "Bioma_%s_Terreno" % nombre.replace(" ", "_")
	parche.mesh = st.commit()
	parche.material_override = crear_material_transicion_bioma(color)
	parche.position = pos + Vector3(0, 0.018, 0)
	add_child(parche)
	objetos_mapa.append(pos)

	# Vegetación de suelo en una sola llamada de dibujo por bioma (MultiMesh).
	var cantidad_cobertura = 165
	if nombre == "Desierto":
		cantidad_cobertura = 72
	elif nombre == "Tundra":
		cantidad_cobertura = 118
	elif nombre == "Pantano":
		cantidad_cobertura = 185
	crear_cobertura_bioma(pos, tam, color, semilla, cantidad_cobertura)


func aplicar_mascara_lagos_material_v115(material: ShaderMaterial):
	if material == null:
		return
	var datos_mascara_v115 = PackedVector4Array()
	var cantidad_v115 = mini(zonas_lago.size(), 16)
	for i in range(cantidad_v115):
		var zona_v115: Dictionary = zonas_lago[i]
		var centro_v115: Vector3 = zona_v115["centro"]
		var radio_v115: Vector2 = zona_v115["radio"]
		datos_mascara_v115.append(Vector4(centro_v115.x, centro_v115.z, radio_v115.x + 3.2, radio_v115.y + 3.2))
	while datos_mascara_v115.size() < 16:
		datos_mascara_v115.append(Vector4.ZERO)
	material.set_shader_parameter("cantidad_lagos_mascara_v115", cantidad_v115)
	material.set_shader_parameter("lagos_mascara_v115", datos_mascara_v115)


func crear_material_transicion_bioma(color: Color) -> ShaderMaterial:
	var clave = "transicion_bioma_v1_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		var material_existente = materiales_compartidos[clave] as ShaderMaterial
		aplicar_mascara_lagos_material_v115(material_existente)
		return material_existente
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 tono_bioma : source_color = vec4(0.26, 0.39, 0.22, 1.0);
uniform sampler2D textura_pasto_bioma : source_color, repeat_enable;
uniform sampler2D textura_tierra_bioma : source_color, repeat_enable;
uniform int cantidad_lagos_mascara_v115 = 0;
uniform vec4 lagos_mascara_v115[16];
varying vec3 posicion_bioma;
void vertex() {
	posicion_bioma = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	for (int i = 0; i < 16; i++) {
		if (i < cantidad_lagos_mascara_v115) {
			vec4 area_lago = lagos_mascara_v115[i];
			vec2 relativo = (posicion_bioma.xz - area_lago.xy) / max(area_lago.zw, vec2(0.001));
			float angulo_lago = atan(relativo.y, relativo.x);
			float fase_lago = mod(abs(area_lago.x * 0.17 + area_lago.y * 0.11) + 12.0, 6.2831853);
			float borde_lago = 1.0 + 0.155 * sin(angulo_lago * 2.0 + fase_lago) + 0.095 * cos(angulo_lago * 3.0 - fase_lago * 0.8) + 0.060 * sin(angulo_lago * 5.0 + fase_lago * 1.4) + 0.032 * cos(angulo_lago * 8.0 - fase_lago * 0.6) + 0.018 * sin(angulo_lago * 13.0 + fase_lago * 0.35);
			if (length(relativo) < borde_lago) {
				discard;
			}
		}
	}
	// V126: cada parche de bioma conserva el detalle de las texturas del suelo,
	// en lugar de taparlas con una capa de color casi uniforme.
	vec2 uv_suelo = posicion_bioma.xz * 0.16;
	vec3 textura_pasto = texture(textura_pasto_bioma, uv_suelo).rgb;
	vec3 textura_tierra = texture(textura_tierra_bioma, uv_suelo * 0.92).rgb;
	float manchas = fract(sin(dot(floor(posicion_bioma.xz * 0.038), vec2(127.1, 311.7))) * 43758.5453);
	float grano = fract(sin(dot(floor(posicion_bioma.xz * 0.72), vec2(269.5, 183.3))) * 24634.6345);
	float mezcla_tierra = 0.08 + smoothstep(0.72, 0.94, manchas) * 0.18;
	vec3 textura_suelo = mix(textura_pasto, textura_tierra, mezcla_tierra);
	vec3 tono = tono_bioma.rgb * (0.92 + manchas * 0.10 + grano * 0.035);
	vec3 color_teñido = textura_suelo * (vec3(0.86) + tono * 0.44);
	ALBEDO = mix(textura_suelo, color_teñido, clamp(COLOR.r, 0.0, 1.0));
	ROUGHNESS = 0.98;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_bioma", color)
	var textura_pasto_bioma_v126 = cargar_textura_terreno_v106("grass", "albedo")
	var textura_tierra_bioma_v126 = cargar_textura_terreno_v106("dirt", "albedo")
	if textura_pasto_bioma_v126 != null:
		material.set_shader_parameter("textura_pasto_bioma", textura_pasto_bioma_v126)
	if textura_tierra_bioma_v126 != null:
		material.set_shader_parameter("textura_tierra_bioma", textura_tierra_bioma_v126)
	aplicar_mascara_lagos_material_v115(material)
	materiales_compartidos[clave] = material
	return material


func obtener_malla_cobertura_bioma() -> ArrayMesh:
	if malla_cobertura_bioma != null:
		return malla_cobertura_bioma
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(4):
		var angulo = TAU * float(i) / 4.0 + 0.28
		var direccion = Vector3(cos(angulo), 0, sin(angulo))
		var lateral = Vector3(-direccion.z, 0, direccion.x) * 0.075
		var altura = 0.30 + float(i % 2) * 0.11
		var base_izq = -lateral
		var base_der = lateral
		var punta = direccion * 0.10 + Vector3(0, altura, 0)
		st.add_vertex(base_izq)
		st.add_vertex(punta)
		st.add_vertex(base_der)
		st.add_vertex(base_der)
		st.add_vertex(punta)
		st.add_vertex(base_izq)
	st.generate_normals()
	malla_cobertura_bioma = st.commit()
	return malla_cobertura_bioma


func crear_material_cobertura_bioma(color: Color) -> ShaderMaterial:
	var clave = "cobertura_bioma_v1_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 tono_base : source_color = vec4(0.28, 0.43, 0.18, 1.0);
varying vec3 posicion_hierba;
varying float altura_hierba;
void vertex() {
	posicion_hierba = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	altura_hierba = VERTEX.y;
}
void fragment() {
	float variacion = fract(sin(dot(floor(posicion_hierba.xz * 4.0), vec2(127.1, 311.7))) * 43758.5453);
	float punta = smoothstep(0.04, 0.42, altura_hierba);
	vec3 tono = tono_base.rgb * (0.78 + variacion * 0.30 + punta * 0.10);
	ALBEDO = tono;
	ROUGHNESS = 0.94;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material


func crear_cobertura_bioma(centro: Vector3, tam: Vector2, color: Color, semilla: int, cantidad: int):
	var rng = RandomNumberGenerator.new()
	rng.seed = semilla * 65537
	var multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = obtener_malla_cobertura_bioma()
	multimesh.instance_count = cantidad
	for i in range(cantidad):
		var angulo = rng.randf_range(0.0, TAU)
		var radio = sqrt(rng.randf()) * 0.47
		var local_x = cos(angulo) * tam.x * radio
		var local_z = sin(angulo) * tam.y * radio
		var mundo = Vector3(centro.x + local_x, 0.0, centro.z + local_z)
		if Vector2(mundo.x, mundo.z).length() < 16.0 or esta_en_lago_o_rio(mundo):
			# Se conserva la instancia, pero se escala a cero para no compactar el MultiMesh.
			multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0, -1000, 0)))
			continue
		var escala = rng.randf_range(0.72, 1.32)
		var base = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * escala)
		multimesh.set_instance_transform(i, Transform3D(base, Vector3(local_x, 0.025, local_z)))
	var cobertura = MultiMeshInstance3D.new()
	cobertura.name = "Vegetacion_Suelo_%d" % semilla
	cobertura.multimesh = multimesh
	cobertura.material_override = crear_material_cobertura_bioma(color.lerp(Color("#a8b77a"), 0.12))
	cobertura.position = centro
	add_child(cobertura)
	registrar_culling_visual(cobertura, 240.0)

func poblar_bioma(centro: Vector3, tam: Vector2, variedad_arbol: int, cantidad_arboles: int, cantidad_plantas: int, recurso: String, color: Color, forma_planta: String, semilla: int):
	var rng = RandomNumberGenerator.new()
	rng.seed = semilla * 104729
	# V60: grupos de bosque intercalados con claros; misma cantidad de arboles.
	var grupos: Array[Vector2] = []
	for g in range(6):
		grupos.append(Vector2(centro.x + rng.randf_range(-tam.x * 0.35, tam.x * 0.35), centro.z + rng.randf_range(-tam.y * 0.35, tam.y * 0.35)))
	for i in range(maxi(1, int(round(cantidad_arboles * 0.65)))):
		var punto = Vector3(centro.x + rng.randf_range(-tam.x * 0.5, tam.x * 0.5), 0.0, centro.z + rng.randf_range(-tam.y * 0.5, tam.y * 0.5))
		if i % 3 != 0 and cantidad_arboles > 20:
			var grupo = grupos[i % grupos.size()]
			punto.x = clampf(grupo.x + rng.randf_range(-14.0, 14.0), centro.x - tam.x * 0.5, centro.x + tam.x * 0.5)
			punto.z = clampf(grupo.y + rng.randf_range(-14.0, 14.0), centro.z - tam.y * 0.5, centro.z + tam.y * 0.5)
		if Vector2(punto.x, punto.z).length() > 18.0 and not esta_en_lago_o_rio(punto):
			# Especies secundarias dentro de cada bioma, sin aumentar el numero de nodos.
			var especie = variedad_arbol
			if i % 5 == 0:
				especie = (variedad_arbol + 1 + int(rng.randi_range(0, 3))) % 6
			crear_arbol(punto, especie)
	for i in range(maxi(1, int(round(cantidad_plantas * 0.62)))):
		var punto_planta = Vector3(centro.x + rng.randf_range(-tam.x * 0.5, tam.x * 0.5), 0.0, centro.z + rng.randf_range(-tam.y * 0.5, tam.y * 0.5))
		if not esta_en_lago_o_rio(punto_planta):
			crear_planta_bioma(punto_planta, recurso, color, forma_planta)


func crear_planta_bioma(pos: Vector3, recurso: String, color: Color, forma_planta: String):
	var planta = StaticBody3D.new()
	planta.position = pos
	# Variacion de orientacion de la vegetacion para evitar copias identicas.
	planta.rotation.y = fposmod(pos.x * 1.73 + pos.z * 0.91, TAU)
	planta.set_meta("vida", 7)
	planta.set_meta("vida_max", 7)
	planta.set_meta("tipo", "arbusto")
	planta.set_meta("recurso", recurso)
	planta.set_meta("cantidad", 1)
	add_child(planta)
	# V58: usar el modelo externo de hierba alta en plantas de tipo helecho/juncos.
	# Si el archivo no existe o no carga, se conserva la vegetacion procedural de abajo.
	if forma_planta == "helecho" or forma_planta == "juncos":
		if poner_modelo_v55(planta, "Grass_Common_Tall.gltf", Vector3(0.9, 1.2, 0.9)):
			var col_hierba = CollisionShape3D.new()
			var forma_hierba = SphereShape3D.new()
			forma_hierba.radius = 0.28
			col_hierba.shape = forma_hierba
			col_hierba.position.y = 0.30
			planta.add_child(col_hierba)
			registrar_culling_visual(planta, 135.0)
			return
	match forma_planta:
		"hongo":
			caja(planta, Vector3(0.10, 0.28, 0.10), Vector3(0, 0.14, 0), Color("#e8d7bd"))
			esfera(planta, Vector3(0, 0.31, 0), Vector3(0.44, 0.22, 0.44), color)
			esfera(planta, Vector3(0.12, 0.39, -0.08), Vector3(0.08, 0.06, 0.08), Color.WHITE)
		"flor":
			caja(planta, Vector3(0.045, 0.48, 0.045), Vector3(0, 0.24, 0), Color("#56874a"))
			esfera(planta, Vector3(0, 0.50, 0), Vector3(0.13, 0.13, 0.13), Color("#e7c84e"))
			for angulo in range(5):
				var a = TAU * float(angulo) / 5.0
				esfera(planta, Vector3(cos(a) * 0.12, 0.51, sin(a) * 0.12), Vector3(0.12, 0.08, 0.12), color)
		"helecho":
			caja(planta, Vector3(0.05, 0.44, 0.05), Vector3(0, 0.22, 0), Color("#477c43"))
			for lado in [-1.0, 1.0]:
				for i in range(3):
					var hoja = caja(planta, Vector3(0.09, 0.035, 0.52), Vector3(lado * (0.12 + i * 0.06), 0.12 + i * 0.11, -0.05), color)
					hoja.rotation.z = lado * 0.48
		"juncos":
			for i in range(4):
				var tallo = caja(planta, Vector3(0.045, 0.72 + randf_range(0.0, 0.25), 0.045), Vector3(randf_range(-0.15, 0.15), 0.38, randf_range(-0.15, 0.15)), color)
				tallo.rotation.z = randf_range(-0.12, 0.12)
	var col = CollisionShape3D.new()
	var forma = SphereShape3D.new()
	forma.radius = 0.30
	col.shape = forma
	col.position.y = 0.30
	planta.add_child(col)
	registrar_culling_visual(planta, 135.0)


func crear_ruina_antigua(pos: Vector3, indice: int):
	var ruina = Node3D.new()
	ruina.name = "Ruina_Antigua_%d" % indice
	ruina.position = pos
	add_child(ruina)
	var piedra = Color("#777b7b") if indice != 2 else Color("#8d806b")
	var piso = MeshInstance3D.new()
	var disco = CylinderMesh.new()
	disco.top_radius = 7.0
	disco.bottom_radius = 7.0
	disco.height = 0.18
	disco.radial_segments = 24
	piso.mesh = disco
	var mat_piso = StandardMaterial3D.new()
	mat_piso.albedo_color = Color("#625f59")
	mat_piso.roughness = 1.0
	piso.material_override = mat_piso
	piso.position.y = 0.10
	ruina.add_child(piso)

	# Las columnas y el obelisco comparten un StaticBody3D para que sus colisiones sean válidas.
	var estructura = StaticBody3D.new()
	estructura.name = "Estructura_Ruina"
	ruina.add_child(estructura)
	for i in range(7):
		var angulo = TAU * float(i) / 7.0
		var alto = 3.2 + float((i + indice) % 3) * 0.8
		var columna = caja(estructura, Vector3(0.8, alto, 0.8), Vector3(cos(angulo) * 5.2, alto * 0.5, sin(angulo) * 5.2), piedra, true)
		columna.rotation.y = angulo
	caja(estructura, Vector3(1.0, 7.0, 1.0), Vector3(0, 3.5, 0), piedra.darkened(0.12), true)
	esfera(estructura, Vector3(0, 7.5, 0), Vector3(1.0, 1.4, 1.0), Color("#a78be8" if indice == 2 else "#83a9a0"))

	var cofre_ruina = StaticBody3D.new()
	cofre_ruina.position = Vector3(2.5, 0, 2.0)
	cofre_ruina.set_meta("cofre", true)
	cofre_ruina.set_meta("abierto", false)
	cofre_ruina.set_meta("botin", {"Esencia arcana": 2 + indice, "Hierbas medicinales": 2, "Hierro": 3 + indice})
	ruina.add_child(cofre_ruina)
	if not _crear_visual_cofre_glb_v144(cofre_ruina):
		caja(cofre_ruina, Vector3(1.2, 0.7, 0.9), Vector3(0, 0.4, 0), Color("#80542f"), true)
		caja(cofre_ruina, Vector3(1.28, 0.15, 0.96), Vector3(0, 0.83, 0), Color("#b88948"))
	var cartel = Label3D.new()
	cartel.text = "RUINAS ANTIGUAS"
	cartel.position = Vector3(0, 9.5, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.modulate = Color("#e4d8b8")
	ruina.add_child(cartel)
	objetos_mapa.append(pos)

func crear_recurso_especial(pos: Vector3, recurso: String, color: Color):
	var nodo = StaticBody3D.new()
	nodo.position = pos
	nodo.set_meta("vida", 8)
	nodo.set_meta("vida_max", 8)
	nodo.set_meta("tipo", "arbusto")
	nodo.set_meta("recurso", recurso)
	nodo.set_meta("cantidad", 1)
	add_child(nodo)
	esfera(nodo, Vector3(0, 0.45, 0), Vector3(0.48, 0.75, 0.48), color)
	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.55
	col.shape = shape
	col.position.y = 0.45
	nodo.add_child(col)
	registrar_culling_visual(nodo, 150.0)


func crear_cactus(pos: Vector3):
	var cactus = StaticBody3D.new()
	cactus.position = pos
	cactus.set_meta("vida", 10)
	cactus.set_meta("vida_max", 10)
	cactus.set_meta("tipo", "arbusto")
	cactus.set_meta("recurso", "Fibra")
	cactus.set_meta("cantidad", 2)
	add_child(cactus)
	caja(cactus, Vector3(0.38, 2.0, 0.38), Vector3(0, 1.0, 0), Color("#4c8b4b"), true)
	caja(cactus, Vector3(1.0, 0.28, 0.28), Vector3(0.48, 1.15, 0), Color("#4c8b4b"), false)
	registrar_peligro_contacto(cactus, 1.25, 7.0)
	registrar_culling_visual(cactus, 150.0)


func crear_dragon(pos: Vector3, nombre: String, color: Color, escala: float):
	var dragon = StaticBody3D.new()
	dragon.collision_layer = 1
	dragon.collision_mask = 1
	dragon.name = nombre.replace(" ", "_")
	dragon.position = pos
	dragon.scale = Vector3.ONE * escala
	dragon.set_meta("dragon", true)
	dragon.set_meta("nombre_dragon", nombre)
	dragon.set_meta("domesticado", false)
	# Los dragones son amenazas de alto nivel, pero quedan por debajo de los magos guardianes.
	var vida_dragon_v160 = 600 if nombre != "Dragon ancestral" else 850
	dragon.set_meta("vida", vida_dragon_v160)
	dragon.set_meta("vida_max", vida_dragon_v160)
	dragon.set_meta("tipo", "dragon")
	dragon.set_meta("ataque", 12 if nombre != "Dragon ancestral" else 20)
	dragon.set_meta("altura_vuelo", 3.0 if nombre == "Dragon de bosque" else (9.0 if nombre == "Dragon de fuego" else (6.0 if nombre == "Dragon de hielo" else 13.0)))
	dragon.set_meta("velocidad_vuelo", 1.0 if nombre == "Dragon de bosque" else (1.45 if nombre == "Dragon de fuego" else 1.15))
	dragon.set_meta("reloj_ataque", randf_range(0.0, 1.5))
	dragon.set_meta("rumbo", Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized())
	dragon.set_meta("fase", randf_range(0.0, TAU))
	add_child(dragon)
	var audio_vuelo_dragon = AudioStreamPlayer3D.new()
	audio_vuelo_dragon.name = "AudioVueloDragon"
	audio_vuelo_dragon.stream = obtener_sonido("sonido_dragon_vuelo")
	audio_vuelo_dragon.volume_db = -19.0
	audio_vuelo_dragon.unit_size = 8.0
	audio_vuelo_dragon.max_distance = 72.0
	dragon.add_child(audio_vuelo_dragon)
	dragon.set_meta("audio_vuelo_dragon_v68", audio_vuelo_dragon)

	# V67: modelos animados del pack de Vinish.dev. Cada especie busca su GLB;
	# si todavía no está instalado, conserva el modelo anterior como respaldo.
	var candidatos_dragon: Array[String] = []
	match nombre:
		"Dragon de fuego":
			candidatos_dragon = ["fire-dragon.glb", "FireDragon.glb", "Fire Dragon.glb", "Fire_Dragon.glb"]
		"Dragon de hielo":
			candidatos_dragon = ["ice-dragon.glb", "IceDragon.glb", "Ice Dragon.glb", "Ice_Dragon.glb"]
		"Dragon de bosque":
			candidatos_dragon = ["wyvern.glb", "Wyvern.glb"]
		"Dragon ancestral":
			candidatos_dragon = ["eastern-dragon.glb", "EasternDragon.glb", "Eastern Dragon.glb", "Eastern_Dragon.glb"]
	var modelo_dragon_cargado = false
	for archivo_dragon in candidatos_dragon:
		if ResourceLoader.exists("res://assets/models/" + archivo_dragon):
			if poner_modelo_v55(dragon, archivo_dragon, Vector3(6.5, 3.6, 6.5)):
				modelo_dragon_cargado = true
				dragon.set_meta("archivo_modelo_dragon_v67", archivo_dragon)
				var pivote_dragon = dragon.get_node_or_null("ModeloExternoV55") as Node3D
				if pivote_dragon != null:
					# Los GLB del pack miran hacia +Z; el movimiento de Eclipse Frontier usa -Z.
					pivote_dragon.rotation.y = PI
				break
	if not modelo_dragon_cargado:
		modelo_dragon_cargado = poner_modelo_v55(dragon, "DragonRealista.glb", Vector3(5.5, 3.4, 5.8))
	if not modelo_dragon_cargado:
		modelo_dragon_cargado = poner_modelo_v55(dragon, "Dragon.glb", Vector3(5.5, 3.4, 5.8))
	if modelo_dragon_cargado:
		var col_modelo = CollisionShape3D.new()
		var forma_modelo = SphereShape3D.new()
		forma_modelo.radius = 1.30
		col_modelo.shape = forma_modelo
		col_modelo.position.y = 1.0
		dragon.add_child(col_modelo)
		dragon.set_meta("indice_dragon_v139", dragones.size())
		dragones.append(dragon)
		return

	var piel = crear_material_escamas_dragon(color)
	var tono_vientre = color.lerp(Color("#d8c7a1"), 0.48)
	var material_vientre = crear_material_escamas_dragon(tono_vientre)
	var acento = Color("#e5a94c")
	if nombre == "Dragon de fuego":
		acento = Color("#ff9b3d")
	elif nombre == "Dragon de hielo":
		acento = Color("#b9f2ff")
	elif nombre == "Dragon ancestral":
		acento = Color("#f3d58a")
	elif nombre == "Dragon de bosque":
		acento = Color("#b9d77b")

	# Torso y pecho: varias masas conectadas para dar una silueta más animal.
	var torso = esfera(dragon, Vector3(0, 1.08, 0.08), Vector3(0.92, 0.82, 1.48), color)
	torso.material_override = piel
	var pecho = esfera(dragon, Vector3(0, 0.94, -0.52), Vector3(0.72, 0.62, 0.78), tono_vientre)
	pecho.material_override = material_vientre
	var cuello = esfera(dragon, Vector3(0, 1.42, -0.83), Vector3(0.55, 0.55, 0.90), color.lightened(0.06))
	cuello.material_override = piel
	var cabeza = esfera(dragon, Vector3(0, 1.58, -1.43), Vector3(0.61, 0.52, 0.67), color.lightened(0.10))
	cabeza.material_override = piel
	var hocico = esfera(dragon, Vector3(0, 1.39, -1.91), Vector3(0.42, 0.27, 0.60), color.darkened(0.04))
	hocico.material_override = piel
	var mandibula = esfera(dragon, Vector3(0, 1.20, -1.83), Vector3(0.37, 0.14, 0.47), tono_vientre)
	mandibula.material_override = material_vientre

	# Ojos luminosos, pupilas y fosas nasales.
	var material_ojos = StandardMaterial3D.new()
	material_ojos.albedo_color = acento.lightened(0.18)
	material_ojos.emission_enabled = true
	material_ojos.emission = acento
	material_ojos.emission_energy_multiplier = 0.55
	material_ojos.roughness = 0.28
	var material_pupila = StandardMaterial3D.new()
	material_pupila.albedo_color = Color("#17191d")
	for lado in [-1.0, 1.0]:
		var ojo = esfera(dragon, Vector3(lado * 0.43, 1.68, -1.70), Vector3(0.16, 0.17, 0.105), acento)
		ojo.material_override = material_ojos
		var pupila = esfera(dragon, Vector3(lado * 0.45, 1.68, -1.785), Vector3(0.055, 0.115, 0.035), Color("#17191d"))
		pupila.material_override = material_pupila
		esfera(dragon, Vector3(lado * 0.19, 1.48, -2.34), Vector3(0.055, 0.045, 0.045), Color("#25262a"))
		crear_rama_visual(dragon, Vector3(lado * 0.30, 1.88, -1.25), Vector3(lado * 0.48, 2.48, -1.02), 0.105, color.darkened(0.18))
		crear_rama_visual(dragon, Vector3(lado * 0.49, 1.67, -1.08), Vector3(lado * 0.72, 2.02, -0.94), 0.075, acento.darkened(0.12))

	# Cuatro patas con articulación visual, pies y garras.
	for lado in [-1.0, 1.0]:
		for atras in [false, true]:
			var z_pata = 0.72 if atras else -0.63
			var hombro = Vector3(lado * 0.57, 0.92, z_pata)
			var rodilla = Vector3(lado * 0.67, 0.48, z_pata + (0.12 if atras else -0.08))
			var pie = Vector3(lado * 0.70, 0.20, z_pata + (0.25 if atras else -0.16))
			crear_rama_visual(dragon, hombro, rodilla, 0.22, color.darkened(0.10))
			crear_rama_visual(dragon, rodilla, pie, 0.15, color)
			var pie_visual = esfera(dragon, pie + Vector3(0, -0.035, -0.08), Vector3(0.34, 0.18, 0.38), color.darkened(0.12))
			pie_visual.material_override = piel
			for garra in range(3):
				var x_garra = lado * (0.60 + float(garra - 1) * 0.13)
				crear_rama_visual(dragon, Vector3(x_garra, 0.18, pie.z - 0.20), Vector3(x_garra, 0.10, pie.z - 0.38), 0.045, acento)

	# Alas membranosas con nervaduras; cada ala tiene su propio pivote para aletear.
	for lado in [-1.0, 1.0]:
		var ala = Node3D.new()
		ala.name = "Ala_Izquierda" if lado < 0.0 else "Ala_Derecha"
		ala.position = Vector3(lado * 0.58, 1.48, 0.02)
		dragon.add_child(ala)
		var punta = Vector3(lado * 2.65, 0.10, 0.18)
		var codo = Vector3(lado * 1.12, 0.50, 0.02)
		var borde_atras = Vector3(lado * 2.12, -0.22, 1.30)
		var union_atras = Vector3(lado * 0.50, -0.12, 0.66)
		var st_ala = SurfaceTool.new()
		st_ala.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [Vector3.ZERO, codo, punta, Vector3.ZERO, punta, borde_atras, Vector3.ZERO, borde_atras, union_atras]:
			st_ala.add_vertex(v)
		st_ala.generate_normals()
		var malla_ala = MeshInstance3D.new()
		malla_ala.mesh = st_ala.commit()
		var membrana = StandardMaterial3D.new()
		membrana.albedo_color = Color(color.r * 0.66, color.g * 0.66, color.b * 0.66, 1.0)
		membrana.cull_mode = BaseMaterial3D.CULL_DISABLED
		membrana.roughness = 0.78
		membrana.metallic = 0.03
		malla_ala.material_override = membrana
		malla_ala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ala.add_child(malla_ala)
		crear_rama_visual(ala, Vector3.ZERO, codo, 0.085, color.darkened(0.22))
		crear_rama_visual(ala, codo, punta, 0.065, acento.darkened(0.10))
		crear_rama_visual(ala, Vector3.ZERO, borde_atras, 0.055, color.darkened(0.18))
		crear_rama_visual(ala, union_atras, borde_atras, 0.045, color.darkened(0.18))
		for i in range(3):
			var t = 0.35 + float(i) * 0.19
			var inicio_membrana = Vector3(lado * 0.10 * t, -0.01, 0.18 + t * 0.12)
			var final_membrana = Vector3(lado * (1.42 + float(i) * 0.30), -0.12, 0.42 + float(i) * 0.27)
			crear_rama_visual(ala, inicio_membrana, final_membrana, 0.025, color.lightened(0.18))
		if lado < 0.0:
			dragon.set_meta("ala_izq", ala)
		else:
			dragon.set_meta("ala_der", ala)

	# Cola segmentada y móvil, rematada con una punta en forma de hoja.
	var raiz_cola = Node3D.new()
	raiz_cola.name = "Cola_Animada"
	raiz_cola.position = Vector3(0, 0.98, 1.10)
	dragon.add_child(raiz_cola)
	for i in range(5):
		var t = float(i)
		var escala_cola = 1.0 - t * 0.15
		var segmento = esfera(raiz_cola, Vector3(0, -t * 0.025, t * 0.34), Vector3(0.31 * escala_cola, 0.30 * escala_cola, 0.48), color.darkened(0.04 + t * 0.035))
		segmento.material_override = piel
	var punta_cola = esfera(raiz_cola, Vector3(0, 0.04, 1.88), Vector3(0.42, 0.20, 0.48), acento)
	punta_cola.material_override = material_vientre
	dragon.set_meta("cola_animada", raiz_cola)

	# Crestas, placas dorsales y escamas laterales.
	for i in range(7):
		var z = -0.62 + float(i) * 0.36
		var alto_placa = 0.34 - float(i) * 0.025
		crear_cono_visual(dragon, Vector3(0, 1.78 - float(i) * 0.035, z), 0.15 - float(i) * 0.012, alto_placa, acento.darkened(0.12))
	for lado in [-1.0, 1.0]:
		for i in range(5):
			var z = -0.52 + float(i) * 0.42
			var escama = esfera(dragon, Vector3(lado * 0.78, 1.12, z), Vector3(0.12, 0.14, 0.21), color.lightened(0.16))
			escama.material_override = piel

	# V51: placas ventrales, cejas, colmillos y espinas de la cola.
	for lado in [-1.0, 1.0]:
		var ceja = esfera(dragon, Vector3(lado * 0.39, 1.81, -1.66), Vector3(0.22, 0.10, 0.35), color.darkened(0.20))
		ceja.rotation.z = lado * 0.15
		for j in range(2):
			var z = -1.96 - float(j) * 0.20
			crear_rama_visual(dragon, Vector3(lado * 0.20, 1.29, z), Vector3(lado * 0.20, 1.12, z - 0.025), 0.035, Color("#e8d9b5"))
	for j in range(4):
		var z = -0.72 + float(j) * 0.22
		var placa = esfera(dragon, Vector3(0, 0.66, z), Vector3(0.48, 0.12, 0.23), tono_vientre.darkened(0.08))
		placa.material_override = material_vientre
		crear_cono_visual(raiz_cola, Vector3(0, 0.18 - float(j) * 0.025, 0.35 + float(j) * 0.34), 0.10, 0.24 - float(j) * 0.025, acento.darkened(0.15))

	# Placas laterales y crestas de cuello, para reforzar la silueta dracónica.
	for lado in [-1.0, 1.0]:
		for j in range(6):
			var z_escama = -0.55 + float(j) * 0.34
			var escama_lateral = esfera(dragon, Vector3(lado * 0.79, 1.12, z_escama), Vector3(0.095, 0.12, 0.17), color.lightened(0.12))
			escama_lateral.material_override = piel
		for j in range(3):
			var z_cuello = -1.05 + float(j) * 0.25
			crear_rama_visual(dragon, Vector3(lado * 0.37, 1.46, z_cuello), Vector3(lado * 0.48, 1.62, z_cuello - 0.06), 0.045, acento)
	var col = CollisionShape3D.new()
	col.name = "Colision_Dragon"
	var shape = SphereShape3D.new()
	shape.radius = 1.30
	col.shape = shape
	col.position.y = 1.0
	dragon.add_child(col)
	dragon.set_meta("indice_dragon_v139", dragones.size())
	dragones.append(dragon)


func crear_material_escamas_dragon(color: Color) -> ShaderMaterial:
	var clave = "escamas_dragon_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 tono_base : source_color = vec4(0.20, 0.42, 0.25, 1.0);
varying vec3 posicion_escamas;
float hash_escama(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
void vertex() {
	posicion_escamas = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = posicion_escamas.xz * 18.0;
	vec2 celda = fract(uv) - 0.5;
	float patron = hash_escama(floor(uv) + floor(posicion_escamas.y * 13.0));
	float escama = 1.0 - smoothstep(0.12, 0.48, length(celda + vec2(0.0, mod(floor(posicion_escamas.y * 13.0), 2.0) * 0.16)));
	float relieve = 0.88 + patron * 0.20 + escama * 0.10;
	vec3 color = tono_base.rgb * relieve;
	color *= 0.94 + 0.06 * sin(posicion_escamas.y * 34.0 + patron * 4.0);
	ALBEDO = color;
	ROUGHNESS = 0.72;
	METALLIC = 0.035;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material


func domesticar_o_montar_dragon(dragon: Node3D):
	if not is_instance_valid(dragon):
		return
	var especie = str(dragon.get_meta("nombre_dragon", "Dragon"))
	if especie != "Dragon de fuego":
		mostrar_aviso("Solo los dragones de fuego se pueden domesticar.")
		return
	if not bool(dragon.get_meta("domesticado", false)):
		var semillas_v202 = int(inventario.get("Semilla de dragón de fuego", 0))
		if semillas_v202 < 1:
			mostrar_aviso("Necesitás una Semilla de dragón de fuego. La sueltan algunos guardianes del castillo.")
			return
		inventario["Semilla de dragón de fuego"] = semillas_v202 - 1
		dragon.set_meta("domesticado", true)
		dragon_companero = dragon
		mostrar_aviso("¡Domesticaste al Dragón de fuego! Volvé a interactuar para montarlo.")
		actualizar_hud()
		return
	if dragon_companero == dragon and not dragon_montado:
		dragon_montado = true
		dragon.get_parent().remove_child(dragon)
		jugador.add_child(dragon)
		dragon.position = Vector3(0, -1.25, -0.65)
		dragon.rotation = Vector3.ZERO
		mostrar_aviso("¡Montura activada! SHIFT para acelerar y ESPACIO para volar.")
	else:
		desmontar_dragon()

func desmontar_dragon():
	if not dragon_montado or not is_instance_valid(dragon_companero):
		dragon_montado = false
		return
	var pos = jugador.global_position + jugador.global_transform.basis.x * 1.8
	jugador.remove_child(dragon_companero)
	add_child(dragon_companero)
	dragon_companero.global_position = pos
	dragon_montado = false
	mostrar_aviso("Te bajaste del dragon")


# V73: montana continua, con pendiente y colision en los 360 grados.
func altura_montana_v73(x: float, z: float, ancho: float, alto: float, fase: float) -> float:
	var nx = x / (ancho * 1.45)
	var nz = z / (ancho * 1.35)
	var ang = atan2(nz, nx)
	var radio = sqrt(nx * nx + nz * nz)
	var borde = 1.0 + 0.09 * sin(ang * 3.0 + fase) + 0.045 * cos(ang * 5.0 - fase)
	var d = clampf(radio / borde, 0.0, 1.0)
	var perfil = 1.0 - d
	# Pendiente suave al pie y cresta irregular, sin paredes rectangulares.
	var base = perfil * perfil * (3.0 - 2.0 * perfil)
	var detalle = 0.92 + 0.06 * sin(x * 0.23 + fase) * cos(z * 0.19) + 0.04 * sin(z * 0.31 + x * 0.13)
	return alto * 1.35 * base * detalle - 0.10

# V78: buscar modelos de roca recursivamente porque el pack puede venir dentro de subcarpetas.
func _recopilar_modelos_montana_v78(ruta: String, archivos: Array[String]) -> void:
	var carpeta = DirAccess.open(ruta)
	if carpeta == null:
		return
	carpeta.list_dir_begin()
	var nombre = carpeta.get_next()
	while nombre != "":
		if nombre != "." and nombre != "..":
			if carpeta.current_is_dir():
				_recopilar_modelos_montana_v78(ruta.path_join(nombre), archivos)
			else:
				var minus = nombre.to_lower()
				if (minus.ends_with(".glb") or minus.ends_with(".gltf")) and not ("ledge" in minus) and ("rock" in minus or "cliff" in minus or "mountain" in minus or "stone" in minus or "roca" in minus or "montana" in minus or "trail" in minus or "scree" in minus or "pass" in minus or "hill" in minus):
					archivos.append(ruta.path_join(nombre))
		nombre = carpeta.get_next()
	carpeta.list_dir_end()

# V96: encontrar modelos aunque el paquete tenga carpetas anidadas de forma distinta.
var cache_modelos_montana_v96: Array[String] = []
var modelos_montana_v96_busqueda_hecha: bool = false
# V97/V98: índice y registro para repartir modelos diferentes por el mapa.
var contador_montanas_v97: int = 0
var modelos_montana_usados_v98: Array[String] = []
# V102: zonas reservadas para que la vegetación no atraviese las montañas.
var zonas_montana_v102: Array[Dictionary] = []
# V104: piezas independientes de Hills.glb (cada una conserva sus materiales y colisión).
var cache_piezas_hills_v104: Array[Dictionary] = []
var cache_piezas_hills_v104_cargada: bool = false

func modelos_montana_v75() -> Array[String]:
	if not modelos_montana_v96_busqueda_hecha:
		_recopilar_modelos_montana_v78("res://assets", cache_modelos_montana_v96)
		cache_modelos_montana_v96.sort()
		modelos_montana_v96_busqueda_hecha = true
	return cache_modelos_montana_v96

func buscar_modelo_montana_v97(nombre: String) -> String:
	for candidato in modelos_montana_v75():
		if candidato.get_file().to_lower() == nombre.to_lower():
			return candidato
	return ""


# V102: evita que árboles, arbustos y hierba atraviesen las laderas importadas.
func esta_cerca_de_montana_v102(pos: Vector3, margen: float = 5.0) -> bool:
	for zona in zonas_montana_v102:
		var centro: Vector3 = zona["centro"]
		var radio = float(zona["radio"]) + margen
		if Vector2(pos.x - centro.x, pos.z - centro.z).length() <= radio:
			return true
	return false


# V76: usar la textura del propio pack sobre el relieve, no solo como adornos.
var material_montana_cache_v76: Material = null

func material_montana_v76() -> Material:
	if material_montana_cache_v76 != null:
		return material_montana_cache_v76
	for archivo in modelos_montana_v75():
		var escena = load(archivo) as PackedScene
		if escena == null:
			continue
		var modelo = escena.instantiate()
		var mallas = modelo.find_children("*", "MeshInstance3D", true, false)
		if modelo is MeshInstance3D:
			mallas.append(modelo)
		for nodo in mallas:
			var malla = nodo as MeshInstance3D
			if malla == null or malla.mesh == null:
				continue
			for superficie in range(malla.mesh.get_surface_count()):
				var original = malla.get_active_material(superficie)
				if original is StandardMaterial3D:
					var base = original as StandardMaterial3D
					if base.albedo_texture != null:
						var roca = base.duplicate() as StandardMaterial3D
						roca.uv1_triplanar = true
						roca.uv1_world_triplanar = true
						roca.uv1_scale = Vector3.ONE * 0.12
						material_montana_cache_v76 = roca
						modelo.free()
						return roca
		modelo.free()
	material_montana_cache_v76 = crear_material_roca(Color("#777e73"))
	return material_montana_cache_v76

# V91: terreno de montaña continuo, con textura de granito del paquete.
var material_montana_cache_v91: Material = null

func material_montana_v91() -> Material:
	if material_montana_cache_v91 != null:
		return material_montana_cache_v91

	var ruta_textura = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/granite-cliff-end-slope.glb"
	if ResourceLoader.exists(ruta_textura):
		var escena = load(ruta_textura) as PackedScene
		if escena != null:
			var modelo = escena.instantiate() as Node3D
			if modelo != null:
				var mallas = modelo.find_children("*", "MeshInstance3D", true, false)
				if modelo is MeshInstance3D:
					mallas.append(modelo)
				for nodo in mallas:
					var malla = nodo as MeshInstance3D
					if malla == null or malla.mesh == null:
						continue
					for superficie in range(malla.mesh.get_surface_count()):
						var original = malla.get_active_material(superficie)
						if original is StandardMaterial3D:
							var base = original as StandardMaterial3D
							if base.albedo_texture != null:
								var roca = base.duplicate() as StandardMaterial3D
								roca.uv1_triplanar = true
								roca.uv1_world_triplanar = true
								roca.uv1_scale = Vector3.ONE * 0.12
								material_montana_cache_v91 = roca
								modelo.free()
								return roca
				modelo.free()

	# Respaldo con el material del pack ya utilizado en versiones anteriores.
	material_montana_cache_v91 = material_montana_v76()
	return material_montana_cache_v91


# V101: los GLB nuevos son bloques completos de terreno; solo Ground recibe colisión.
func esta_dentro_paso_montanoso_v101(pos: Vector3) -> bool:
	# El paso completo ocupa 200 x 200 m. Dejamos un pequeño margen libre
	# para que la vegetación procedural no aparezca atravesando sus mallas.
	return absf(pos.x) <= 112.0 and absf(pos.z - 390.0) <= 112.0


# V104: Hills.glb es una colección; extraemos cada pieza en lugar de instanciar el conjunto completo.
func preparar_piezas_hills_v104() -> bool:
	if cache_piezas_hills_v104_cargada:
		return not cache_piezas_hills_v104.is_empty()
	cache_piezas_hills_v104_cargada = true

	var ruta_hills_v104 = "res://assets/models/Naturaleza/hills.glb"
	if not ResourceLoader.exists(ruta_hills_v104):
		# Compatibilidad con el nombre original del paquete en sistemas sensibles a mayúsculas.
		ruta_hills_v104 = "res://assets/models/Naturaleza/Hills.glb"
	if not ResourceLoader.exists(ruta_hills_v104):
		push_warning("V104: no se encontró hills.glb en assets/models/Naturaleza.")
		return false

	var escena_hills_v104 = load(ruta_hills_v104) as PackedScene
	if escena_hills_v104 == null:
		push_warning("V104: hills.glb no se pudo cargar como PackedScene.")
		return false

	var temporal_hills_v104 = escena_hills_v104.instantiate() as Node3D
	if temporal_hills_v104 == null:
		push_warning("V104: la raíz de hills.glb no es Node3D.")
		return false
	add_child(temporal_hills_v104)
	temporal_hills_v104.force_update_transform()

	var mallas_hills_v104: Array[MeshInstance3D] = []
	if temporal_hills_v104 is MeshInstance3D:
		mallas_hills_v104.append(temporal_hills_v104 as MeshInstance3D)
	for nodo_hills_v104 in temporal_hills_v104.find_children("*", "MeshInstance3D", true, false):
		var malla_hills_v104 = nodo_hills_v104 as MeshInstance3D
		if malla_hills_v104 != null and malla_hills_v104.mesh != null:
			mallas_hills_v104.append(malla_hills_v104)

	# Agrupar submallas que pertenecen al mismo objeto superior del GLB.
	var grupos_hills_v104: Dictionary = {}
	for malla_hills_v104 in mallas_hills_v104:
		if malla_hills_v104.mesh == null:
			continue
		var superior_hills_v104: Node = malla_hills_v104
		while superior_hills_v104.get_parent() != null and superior_hills_v104.get_parent() != temporal_hills_v104:
			superior_hills_v104 = superior_hills_v104.get_parent()
		var clave_hills_v104 = str(superior_hills_v104.get_instance_id())
		if not grupos_hills_v104.has(clave_hills_v104):
			grupos_hills_v104[clave_hills_v104] = {
				"nombre": str(superior_hills_v104.name),
				"mallas": [],
				"caja": AABB(),
				"tiene_caja": false
			}

		var relativo_hills_v104: Transform3D = temporal_hills_v104.global_transform.affine_inverse() * malla_hills_v104.global_transform
		var caja_malla_hills_v104: AABB = relativo_hills_v104 * malla_hills_v104.get_aabb()
		var grupo_hills_v104: Dictionary = grupos_hills_v104[clave_hills_v104]
		if bool(grupo_hills_v104["tiene_caja"]):
			var caja_acumulada_hills_v104: AABB = grupo_hills_v104["caja"]
			grupo_hills_v104["caja"] = caja_acumulada_hills_v104.merge(caja_malla_hills_v104)
		else:
			grupo_hills_v104["caja"] = caja_malla_hills_v104
			grupo_hills_v104["tiene_caja"] = true

		var materiales_hills_v104: Array[Material] = []
		for superficie_hills_v104 in range(malla_hills_v104.mesh.get_surface_count()):
			materiales_hills_v104.append(malla_hills_v104.get_active_material(superficie_hills_v104))
		var lista_mallas_hills_v104: Array = grupo_hills_v104["mallas"]
		lista_mallas_hills_v104.append({
			"mesh": malla_hills_v104.mesh,
			"transform": relativo_hills_v104,
			"material_override": malla_hills_v104.material_override,
			"materials": materiales_hills_v104
		})
		grupo_hills_v104["mallas"] = lista_mallas_hills_v104
		grupos_hills_v104[clave_hills_v104] = grupo_hills_v104

	# Some GLBs flatten every object under one root. In that case each mesh is one terrain piece.
	if grupos_hills_v104.size() == 1 and mallas_hills_v104.size() > 1:
		grupos_hills_v104.clear()
		for indice_hills_v104 in range(mallas_hills_v104.size()):
			var malla_hills_v104 = mallas_hills_v104[indice_hills_v104]
			if malla_hills_v104.mesh == null:
				continue
			var relativo_hills_v104: Transform3D = temporal_hills_v104.global_transform.affine_inverse() * malla_hills_v104.global_transform
			var caja_hills_v104: AABB = relativo_hills_v104 * malla_hills_v104.get_aabb()
			var materiales_hills_v104: Array[Material] = []
			for superficie_hills_v104 in range(malla_hills_v104.mesh.get_surface_count()):
				materiales_hills_v104.append(malla_hills_v104.get_active_material(superficie_hills_v104))
			var clave_hills_v104 = "mesh_" + str(indice_hills_v104)
			grupos_hills_v104[clave_hills_v104] = {
				"nombre": str(malla_hills_v104.name),
				"mallas": [{
					"mesh": malla_hills_v104.mesh,
					"transform": relativo_hills_v104,
					"material_override": malla_hills_v104.material_override,
					"materials": materiales_hills_v104
				}],
				"caja": caja_hills_v104,
				"tiene_caja": true
			}

	for clave_hills_v104 in grupos_hills_v104.keys():
		var grupo_hills_v104: Dictionary = grupos_hills_v104[clave_hills_v104]
		var caja_grupo_hills_v104: AABB = grupo_hills_v104["caja"]
		if not bool(grupo_hills_v104["tiene_caja"]) or caja_grupo_hills_v104.size.x < 1.0 or caja_grupo_hills_v104.size.y < 0.20 or caja_grupo_hills_v104.size.z < 1.0:
			continue
		cache_piezas_hills_v104.append({
			"nombre": str(grupo_hills_v104["nombre"]),
			"mallas": grupo_hills_v104["mallas"],
			"caja": caja_grupo_hills_v104
		})

	temporal_hills_v104.queue_free()
	print("ECLIPSE HILLS V104: archivo=", ruta_hills_v104, " | mallas=", mallas_hills_v104.size(), " | piezas detectadas=", cache_piezas_hills_v104.size())
	for indice_dato_hills_v104 in range(cache_piezas_hills_v104.size()):
		var dato_hills_v104: Dictionary = cache_piezas_hills_v104[indice_dato_hills_v104]
		var caja_dato_hills_v104: AABB = dato_hills_v104["caja"]
		print("HILLS V104 PIEZA ", indice_dato_hills_v104, ": ", dato_hills_v104["nombre"], " | medidas=", caja_dato_hills_v104.size)
	return not cache_piezas_hills_v104.is_empty()


func crear_montana_hills_v104(pos: Vector3, ancho: float, alto: float, indice: int) -> bool:
	if not preparar_piezas_hills_v104():
		return false

	var indice_pieza_hills_v104 = posmod(indice, cache_piezas_hills_v104.size())
	var dato_hills_v104: Dictionary = cache_piezas_hills_v104[indice_pieza_hills_v104]
	var caja_hills_v104: AABB = dato_hills_v104["caja"]
	var variacion_hills_v104 = 1.0 + float(indice % 3) * 0.08
	var tamano_objetivo_hills_v104 = Vector3(ancho * 2.55, alto * 2.55, ancho * 2.55) * variacion_hills_v104
	var escala_x_hills_v104 = tamano_objetivo_hills_v104.x / maxf(0.001, caja_hills_v104.size.x)
	var escala_y_hills_v104 = tamano_objetivo_hills_v104.y / maxf(0.001, caja_hills_v104.size.y)
	var escala_z_hills_v104 = tamano_objetivo_hills_v104.z / maxf(0.001, caja_hills_v104.size.z)
	var escala_hills_v104 = minf(escala_x_hills_v104, minf(escala_y_hills_v104, escala_z_hills_v104))

	var raiz_hills_v104 = StaticBody3D.new()
	raiz_hills_v104.name = "Montana_Hills_V104_" + str(indice_pieza_hills_v104)
	raiz_hills_v104.position = pos
	raiz_hills_v104.rotation.y = fposmod(absf(pos.x * 0.013 + pos.z * 0.009) + float(indice) * 0.71, TAU)
	raiz_hills_v104.collision_layer = 1
	raiz_hills_v104.collision_mask = 1
	raiz_hills_v104.set_meta("ef_no_desactivar_colision", true)
	add_child(raiz_hills_v104)

	var pivote_hills_v104 = Node3D.new()
	raiz_hills_v104.add_child(pivote_hills_v104)
	pivote_hills_v104.scale = Vector3.ONE * escala_hills_v104
	pivote_hills_v104.position = Vector3(
		-caja_hills_v104.get_center().x * escala_hills_v104,
		-caja_hills_v104.position.y * escala_hills_v104,
		-caja_hills_v104.get_center().z * escala_hills_v104
	)

	var vertices_colision_hills_v104 = PackedVector3Array()
	var piezas_malla_hills_v104: Array = dato_hills_v104["mallas"]
	for entrada_malla_hills_v104 in piezas_malla_hills_v104:
		var mesh_hills_v104 = entrada_malla_hills_v104["mesh"] as Mesh
		var transform_mesh_hills_v104: Transform3D = entrada_malla_hills_v104["transform"]
		var visual_hills_v104 = MeshInstance3D.new()
		visual_hills_v104.mesh = mesh_hills_v104
		visual_hills_v104.transform = transform_mesh_hills_v104
		visual_hills_v104.material_override = entrada_malla_hills_v104["material_override"]
		visual_hills_v104.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivote_hills_v104.add_child(visual_hills_v104)

		var materiales_hills_v104: Array = entrada_malla_hills_v104["materials"]
		for superficie_hills_v104 in range(mini(mesh_hills_v104.get_surface_count(), materiales_hills_v104.size())):
			var original_hills_v104 = materiales_hills_v104[superficie_hills_v104] as Material
			if original_hills_v104 is BaseMaterial3D:
				var doble_hills_v104 = original_hills_v104.duplicate() as BaseMaterial3D
				# Evita que una cara desaparezca según el lado desde el que se mire.
				doble_hills_v104.cull_mode = BaseMaterial3D.CULL_DISABLED
				visual_hills_v104.set_surface_override_material(superficie_hills_v104, doble_hills_v104)

		var caras_hills_v104 = mesh_hills_v104.get_faces()
		var transform_colision_hills_v104: Transform3D = pivote_hills_v104.transform * transform_mesh_hills_v104
		for vertice_hills_v104 in caras_hills_v104:
			vertices_colision_hills_v104.append(transform_colision_hills_v104 * vertice_hills_v104)

	if vertices_colision_hills_v104.size() >= 3:
		var forma_hills_v104 = ConcavePolygonShape3D.new()
		forma_hills_v104.set_faces(vertices_colision_hills_v104)
		forma_hills_v104.backface_collision = true
		var colision_hills_v104 = CollisionShape3D.new()
		colision_hills_v104.name = "Colision_Montana_Hills_V104"
		colision_hills_v104.shape = forma_hills_v104
		raiz_hills_v104.add_child(colision_hills_v104)
	else:
		raiz_hills_v104.queue_free()
		push_warning("V104: la pieza " + str(dato_hills_v104["nombre"]) + " no generó geometría de colisión.")
		return false

	objetos_mapa.append(pos)
	zonas_montana_v102.append({"centro": pos, "radio": maxf(ancho * 1.55, caja_hills_v104.size.x * escala_hills_v104 * 0.60) + 5.0})
	registrar_culling_visual(raiz_hills_v104, 380.0)
	print("ECLIPSE HILLS V104: pieza=", dato_hills_v104["nombre"], " | índice=", indice_pieza_hills_v104, " | escala=", escala_hills_v104, " | colisión completa")
	return true


func esta_en_reserva_aldea_v155(pos: Vector3, radio_montana: float = 0.0) -> bool:
	var centros_aldeas_v155 = [
		Vector3(-330, 0, -255),
		Vector3(-330, 0, 85),
		Vector3(-305, 0, 305),
		Vector3(315, 0, -315),
		Vector3(320, 0, 305)
	]
	for centro_aldea_v155 in centros_aldeas_v155:
		var distancia_v155 = Vector2(pos.x - centro_aldea_v155.x, pos.z - centro_aldea_v155.z).length()
		if distancia_v155 < radio_montana + 75.0:
			return true
	return false


func crear_montana(pos: Vector3, ancho: float, alto: float):
	var indice_montana_v105 = contador_montanas_v97
	contador_montanas_v97 += 1

	# Reservar una explanada alrededor de ambas fortalezas.
	for centro_castillo_v141 in [Vector3(-365, 0, -115), Vector3(872, 0, 876)]:
		var distancia_castillo_v141 = Vector2(pos.x - centro_castillo_v141.x, pos.z - centro_castillo_v141.z).length()
		if distancia_castillo_v141 < ancho * 1.42 + 44.0:
			print("ECLIPSE V141: montaña omitida para despejar la fortaleza | ", pos)
			return

	# Montañas procedurales cerradas: no se separan arbitrariamente las mallas de Hills.glb.
	var variacion_radio_v105 = 1.0 + float(indice_montana_v105 % 4) * 0.08
	var variacion_alto_v105 = 1.0 + float((indice_montana_v105 + 1) % 3) * 0.12
	var radio_v105 = ancho * 1.42 * variacion_radio_v105
	var altura_v105 = alto * 1.55 * variacion_alto_v105
	if esta_en_reserva_aldea_v155(pos, radio_v105):
		print("ECLIPSE V155: montaña omitida para mantener despejada una aldea | posición=", pos)
		return
	crear_colina_v39(pos, radio_v105, altura_v105, false, false, indice_montana_v105)
	print("ECLIPSE MONTAÑAS V155: montaña separada de las aldeas | radio=", radio_v105, " | altura=", altura_v105, " | posición=", pos)

func crear_montanas_extra_v102():
	var posiciones_v102 = [
		{"x": -300.0, "z": -385.0, "ancho": 28.0, "alto": 24.0},
		{"x": -190.0, "z": -405.0, "ancho": 22.0, "alto": 20.0},
		{"x": 190.0, "z": -395.0, "ancho": 30.0, "alto": 25.0},
		{"x": 440.0, "z": -420.0, "ancho": 23.0, "alto": 19.0},
		{"x": -430.0, "z": -160.0, "ancho": 27.0, "alto": 23.0},
		{"x": -330.0, "z": -65.0, "ancho": 22.0, "alto": 18.0},
		{"x": 430.0, "z": -160.0, "ancho": 29.0, "alto": 24.0},
		{"x": 330.0, "z": -65.0, "ancho": 23.0, "alto": 19.0},
		{"x": -440.0, "z": 0.0, "ancho": 28.0, "alto": 24.0},
		{"x": -440.0, "z": 420.0, "ancho": 22.0, "alto": 19.0},
		{"x": 440.0, "z": 130.0, "ancho": 30.0, "alto": 25.0},
		{"x": 440.0, "z": 420.0, "ancho": 23.0, "alto": 19.0},
		{"x": -175.0, "z": 455.0, "ancho": 24.0, "alto": 20.0},
		{"x": 175.0, "z": 455.0, "ancho": 26.0, "alto": 22.0},
		{"x": -75.0, "z": -270.0, "ancho": 24.0, "alto": 21.0},
		{"x": 70.0, "z": -260.0, "ancho": 26.0, "alto": 22.0},
		{"x": -70.0, "z": 250.0, "ancho": 24.0, "alto": 21.0},
		{"x": 80.0, "z": 260.0, "ancho": 27.0, "alto": 23.0}
	]
	for dato_v102 in posiciones_v102:
		var punto_v102 = Vector3(float(dato_v102["x"]), 0.0, float(dato_v102["z"]))
		crear_montana(punto_v102, float(dato_v102["ancho"]), float(dato_v102["alto"]))
	print("ECLIPSE MONTAÑAS V155: 18 montañas extra distribuidas sin invadir las cinco aldeas")


func crear_paso_montanoso_v101(pos: Vector3):
	var archivo_v101 = "mountain-pass-trail.glb"
	var ruta_v101 = buscar_modelo_montana_v97(archivo_v101)
	if ruta_v101 == "":
		push_error("V101: no se encontró " + archivo_v101 + " dentro de res://assets.")
		return

	var raiz_v101 = StaticBody3D.new()
	raiz_v101.name = "Paso_Montanoso_Completo_V101"
	raiz_v101.position = pos
	raiz_v101.collision_layer = 1
	raiz_v101.collision_mask = 1
	raiz_v101.set_meta("ef_no_desactivar_colision", true)
	add_child(raiz_v101)

	var cargado_v101 = colocar_modelo_natural_v69(
		raiz_v101,
		ruta_v101,
		Vector3.ZERO,
		Vector3(200.0, 93.98, 200.0),
		true,
		true,
		true,
		true,
		true
	)
	if not cargado_v101:
		raiz_v101.queue_free()
		push_error("V101: no se pudo instanciar Mountain Pass Trail.")
		return

	objetos_mapa.append(pos)
	zonas_montana_v102.append({"centro": pos, "radio": 112.0})
	registrar_culling_visual(raiz_v101, 420.0)
	print("ECLIPSE PASO MONTAÑOSO V102: Mountain Pass Trail | 200 x 200 m | colisión solo Ground | posición=", pos)


func crear_pico_montana_v53(padre: Node3D, centro: Vector3, radio: float, alto: float, color: Color):
	var visual = MeshInstance3D.new()
	var pico = CylinderMesh.new()
	pico.top_radius = 0.015
	pico.bottom_radius = radio
	pico.height = alto
	pico.radial_segments = 9
	pico.rings = 3
	visual.mesh = pico
	visual.material_override = crear_material_roca(color)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(visual)
	visual.position = centro + Vector3(0, alto * 0.5, 0)
	visual.rotation.y = randf_range(-0.22, 0.22)
	return visual


func crear_junco_orilla_v53(base: Vector3, color: Color):
	var grupo = Node3D.new()
	grupo.name = "Juncos_Orilla"
	grupo.position = base
	add_child(grupo)
	for i in range(4):
		var angulo = TAU * float(i) / 4.0
		var lateral = Vector3(cos(angulo) * 0.13, 0, sin(angulo) * 0.13)
		var alto = 0.62 + float(i % 2) * 0.22
		crear_rama_visual(grupo, lateral, lateral + Vector3(0.02, alto, 0), 0.025, color)
		crear_rama_visual(grupo, lateral + Vector3(0.02, alto * 0.55, 0), lateral + Vector3(0.20 * cos(angulo + 0.6), alto * 0.78, 0.20 * sin(angulo + 0.6)), 0.018, color.lightened(0.12))
		crear_cilindro_visual(grupo, lateral + Vector3(0.02, alto + 0.06, 0), 0.045, 0.045, 0.16, Color("#886b42"), 8)
	return grupo


func irregularidad_lago_v116(angulo: float, fase: float) -> float:
	# V117: bahías y salientes más amplias; evita el contorno de óvalo perfecto.
	return 1.0 + 0.155 * sin(angulo * 2.0 + fase) + 0.095 * cos(angulo * 3.0 - fase * 0.8) + 0.060 * sin(angulo * 5.0 + fase * 1.4) + 0.032 * cos(angulo * 8.0 - fase * 0.6) + 0.018 * sin(angulo * 13.0 + fase * 0.35)


func crear_material_agua_lago_v113(profundidad: float) -> ShaderMaterial:
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform float profundidad_visual_v113 = 2.0;
varying vec3 posicion_mundo_agua_v113;
void vertex() {
	posicion_mundo_agua_v113 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float ola_larga = sin(posicion_mundo_agua_v113.x * 0.18 + TIME * 0.22) * cos(posicion_mundo_agua_v113.z * 0.16 - TIME * 0.19);
	float ola_corta = sin((posicion_mundo_agua_v113.x + posicion_mundo_agua_v113.z) * 0.30 + TIME * 0.28);
	VERTEX.y += ola_larga * 0.004 + ola_corta * 0.0015;
}
void fragment() {
	float onda_larga_a = sin(posicion_mundo_agua_v113.x * 0.18 + TIME * 0.20);
	float onda_larga_b = cos(posicion_mundo_agua_v113.z * 0.16 - TIME * 0.17);
	float onda_cruzada = sin((posicion_mundo_agua_v113.x + posicion_mundo_agua_v113.z) * 0.25 + TIME * 0.24);
	float micro_ondas = sin(posicion_mundo_agua_v113.x * 0.75 + TIME * 0.34) * cos(posicion_mundo_agua_v113.z * 0.68 - TIME * 0.30);
	float patron_ondas = onda_larga_a * onda_larga_b * 0.5 + onda_cruzada * 0.20 + micro_ondas * 0.08;
	float brillo = smoothstep(0.48, 0.90, patron_ondas);
	float profundidad_t = smoothstep(0.65, 4.2, profundidad_visual_v113);
	vec3 agua_playa = vec3(0.12, 0.46, 0.42);
	vec3 agua_profunda = vec3(0.012, 0.105, 0.17);
	vec3 color = mix(agua_playa, agua_profunda, profundidad_t);
	float fresnel = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.2);
	color = mix(color, vec3(0.27, 0.62, 0.58), fresnel * 0.30);
	color += vec3(0.30, 0.43, 0.40) * brillo * 0.055;
	ALBEDO = color;
	ROUGHNESS = 0.16;
	METALLIC = 0.018;
	SPECULAR = 0.92;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("profundidad_visual_v113", profundidad)
	return material


func crear_material_fondo_lago_v113() -> ShaderMaterial:
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 posicion_mundo_fondo_v113;
varying vec2 uv_fondo_v113;
float hash_fondo_v113(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float ruido_fondo_v113(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash_fondo_v113(i), hash_fondo_v113(i + vec2(1.0, 0.0)), f.x),
		mix(hash_fondo_v113(i + vec2(0.0, 1.0)), hash_fondo_v113(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	posicion_mundo_fondo_v113 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	uv_fondo_v113 = UV;
}
void fragment() {
	float manchas = ruido_fondo_v113(posicion_mundo_fondo_v113.xz * 0.48);
	float grano = ruido_fondo_v113(posicion_mundo_fondo_v113.xz * 5.8);
	float piedras = smoothstep(0.75, 0.94, ruido_fondo_v113(posicion_mundo_fondo_v113.xz * 2.7));
	vec3 limo = mix(vec3(0.105, 0.145, 0.125), vec3(0.19, 0.22, 0.17), manchas);
	vec3 arena_mojada = mix(vec3(0.27, 0.235, 0.16), vec3(0.43, 0.36, 0.235), grano);
	float franja_orilla = smoothstep(0.76, 0.97, uv_fondo_v113.x);
	vec3 color = mix(limo, arena_mojada, franja_orilla);
	color = mix(color, vec3(0.23, 0.225, 0.18), piedras * 0.28);
	color *= 0.92 + grano * 0.13;
	ALBEDO = color;
	ROUGHNESS = 0.96;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	return material


func crear_lago(pos: Vector3, tamano: Vector2, profundidad: float = 2.0):
	# V113: profundidad real distinta en cada lago y una cuenca visible bajo el agua.
	var profundidad_lago_v113 = clampf(profundidad, 0.75, 4.8)
	var segmentos_v113 = 64
	var anillos_agua_v113 = 14
	var fase_v113 = fposmod(absf(pos.x * 0.17 + pos.z * 0.11) + 12.0, TAU)
	var contorno_agua_v113 = PackedVector2Array()
	var puntos_agua_v113: Array[PackedVector3Array] = []

	for anillo_v113 in range(anillos_agua_v113 + 1):
		var proporcion_v113 = float(anillo_v113) / float(anillos_agua_v113)
		var puntos_anillo_v113 = PackedVector3Array()
		for segmento_v113 in range(segmentos_v113):
			var angulo_v113 = TAU * float(segmento_v113) / float(segmentos_v113)
			var irregularidad_v113 = irregularidad_lago_v116(angulo_v113, fase_v113)
			var punto_v113 = Vector3(
				cos(angulo_v113) * (tamano.x + 0.25) * proporcion_v113 * irregularidad_v113,
				0.0,
				sin(angulo_v113) * (tamano.y + 0.25) * proporcion_v113 * irregularidad_v113
			)
			puntos_anillo_v113.append(punto_v113)
			if anillo_v113 == anillos_agua_v113:
				contorno_agua_v113.append(Vector2(pos.x + punto_v113.x, pos.z + punto_v113.z))
		puntos_agua_v113.append(puntos_anillo_v113)

	# V116: anillos de geometría en toda la superficie para deformar las ondas, no solo el borde.
	var st_agua_v116 = SurfaceTool.new()
	st_agua_v116.begin(Mesh.PRIMITIVE_TRIANGLES)
	for segmento_v116 in range(segmentos_v113):
		var siguiente_v116 = (segmento_v116 + 1) % segmentos_v113
		var centro_v116 = Vector3.ZERO
		var a_centro_v116 = puntos_agua_v113[1][segmento_v116]
		var b_centro_v116 = puntos_agua_v113[1][siguiente_v116]
		for punto_v116 in [centro_v116, b_centro_v116, a_centro_v116]:
			st_agua_v116.set_uv(Vector2(0.5 + punto_v116.x / ((tamano.x + 0.5) * 2.0), 0.5 + punto_v116.z / ((tamano.y + 0.5) * 2.0)))
			st_agua_v116.add_vertex(punto_v116)
	for anillo_v116 in range(1, anillos_agua_v113):
		for segmento_v116 in range(segmentos_v113):
			var siguiente_v116 = (segmento_v116 + 1) % segmentos_v113
			var a_v116 = puntos_agua_v113[anillo_v116][segmento_v116]
			var b_v116 = puntos_agua_v113[anillo_v116][siguiente_v116]
			var c_v116 = puntos_agua_v113[anillo_v116 + 1][segmento_v116]
			var d_v116 = puntos_agua_v113[anillo_v116 + 1][siguiente_v116]
			for punto_v116 in [a_v116, b_v116, c_v116, c_v116, b_v116, d_v116]:
				st_agua_v116.set_uv(Vector2(0.5 + punto_v116.x / ((tamano.x + 0.5) * 2.0), 0.5 + punto_v116.z / ((tamano.y + 0.5) * 2.0)))
				st_agua_v116.add_vertex(punto_v116)
	st_agua_v116.generate_normals()
	var agua = MeshInstance3D.new()
	agua.name = "Agua_Lago_Con_Ondas_V116"
	agua.mesh = st_agua_v116.commit()
	agua.material_override = crear_material_agua_lago_v113(profundidad_lago_v113)
	agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	agua.position = Vector3(pos.x, 0.069, pos.z)
	add_child(agua)

	# Guardar el contorno exacto: el personaje solo nada dentro del agua visible.
	zonas_lago.append({
		"centro": pos,
		"radio": tamano,
		"contorno": contorno_agua_v113,
		"profundidad": profundidad_lago_v113
	})
	actualizar_mascara_lagos_suelo_v113()

	# Cuenca completa bajo el lago: limo oscuro al centro y arena húmeda en las orillas.
	var anillos_fondo_v113 = 12
	var radio_fondo_x_v113 = tamano.x + 3.2
	var radio_fondo_z_v113 = tamano.y + 3.2
	var puntos_fondo_v113: Array[PackedVector3Array] = []
	for anillo_fondo_v113 in range(anillos_fondo_v113 + 1):
		var proporcion_fondo_v113 = float(anillo_fondo_v113) / float(anillos_fondo_v113)
		var puntos_anillo_fondo_v113 = PackedVector3Array()
		for segmento_fondo_v113 in range(segmentos_v113):
			var angulo_fondo_v113 = TAU * float(segmento_fondo_v113) / float(segmentos_v113)
			var irregularidad_fondo_v113 = irregularidad_lago_v116(angulo_fondo_v113, fase_v113)
			var altura_fondo_v113 = 0.018 - profundidad_lago_v113 * pow(maxf(0.0, 1.0 - proporcion_fondo_v113), 1.35)
			var punto_fondo_v113 = Vector3(
				cos(angulo_fondo_v113) * radio_fondo_x_v113 * proporcion_fondo_v113 * irregularidad_fondo_v113,
				altura_fondo_v113,
				sin(angulo_fondo_v113) * radio_fondo_z_v113 * proporcion_fondo_v113 * irregularidad_fondo_v113
			)
			puntos_anillo_fondo_v113.append(punto_fondo_v113)
		puntos_fondo_v113.append(puntos_anillo_fondo_v113)

	var st_fondo_v113 = SurfaceTool.new()
	st_fondo_v113.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro_fondo_v113 = Vector3(0.0, 0.018 - profundidad_lago_v113, 0.0)
	for segmento_fondo_v113 in range(segmentos_v113):
		var siguiente_fondo_v113 = (segmento_fondo_v113 + 1) % segmentos_v113
		var a_fondo_v113 = puntos_fondo_v113[1][segmento_fondo_v113]
		var b_fondo_v113 = puntos_fondo_v113[1][siguiente_fondo_v113]
		for punto_fondo_v113 in [centro_fondo_v113, b_fondo_v113, a_fondo_v113]:
			st_fondo_v113.set_uv(Vector2(0.0, 0.0) if punto_fondo_v113 == centro_fondo_v113 else Vector2(0.08, 0.5))
			st_fondo_v113.add_vertex(punto_fondo_v113)
	for anillo_fondo_v113 in range(1, anillos_fondo_v113):
		for segmento_fondo_v113 in range(segmentos_v113):
			var siguiente_fondo_v113 = (segmento_fondo_v113 + 1) % segmentos_v113
			var a_fondo_v113 = puntos_fondo_v113[anillo_fondo_v113][segmento_fondo_v113]
			var b_fondo_v113 = puntos_fondo_v113[anillo_fondo_v113][siguiente_fondo_v113]
			var c_fondo_v113 = puntos_fondo_v113[anillo_fondo_v113 + 1][segmento_fondo_v113]
			var d_fondo_v113 = puntos_fondo_v113[anillo_fondo_v113 + 1][siguiente_fondo_v113]
			for punto_fondo_v113 in [a_fondo_v113, b_fondo_v113, c_fondo_v113, c_fondo_v113, b_fondo_v113, d_fondo_v113]:
				var radio_uv_fondo_v113 = Vector2(punto_fondo_v113.x / radio_fondo_x_v113, punto_fondo_v113.z / radio_fondo_z_v113).length()
				st_fondo_v113.set_uv(Vector2(radio_uv_fondo_v113, 0.5))
				st_fondo_v113.add_vertex(punto_fondo_v113)
	st_fondo_v113.generate_normals()
	var malla_fondo_fisica_v118 = st_fondo_v113.commit()
	var fondo_lago_v113 = MeshInstance3D.new()
	fondo_lago_v113.name = "Fondo_Arena_Mojada_V113"
	fondo_lago_v113.mesh = malla_fondo_fisica_v118
	fondo_lago_v113.material_override = crear_material_fondo_lago_v113()
	fondo_lago_v113.position = Vector3(pos.x, 0.0, pos.z)
	fondo_lago_v113.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fondo_lago_v113)

	# V118: el fondo que se ve también tiene colisión; nadie puede caer por debajo del lago.
	var cuerpo_fondo_lago_v118 = StaticBody3D.new()
	cuerpo_fondo_lago_v118.name = "Colision_Fondo_Lago_V118"
	cuerpo_fondo_lago_v118.position = Vector3(pos.x, 0.0, pos.z)
	cuerpo_fondo_lago_v118.collision_layer = 1
	cuerpo_fondo_lago_v118.collision_mask = 1
	add_child(cuerpo_fondo_lago_v118)
	var forma_fondo_lago_v118 = malla_fondo_fisica_v118.create_trimesh_shape() as ConcavePolygonShape3D
	if forma_fondo_lago_v118 != null:
		forma_fondo_lago_v118.backface_collision = true
	var colision_fondo_lago_v118 = CollisionShape3D.new()
	colision_fondo_lago_v118.name = "Superficie_Caminable_Fondo_Lago_V118"
	colision_fondo_lago_v118.shape = forma_fondo_lago_v118
	cuerpo_fondo_lago_v118.add_child(colision_fondo_lago_v118)

	# Franja de arena húmeda con contorno irregular para unir el agua con la tierra.
	var st_orilla_v116 = SurfaceTool.new()
	st_orilla_v116.begin(Mesh.PRIMITIVE_TRIANGLES)
	for segmento_orilla_v116 in range(segmentos_v113):
		var siguiente_orilla_v116 = (segmento_orilla_v116 + 1) % segmentos_v113
		var angulo_a_v116 = TAU * float(segmento_orilla_v116) / float(segmentos_v113)
		var angulo_b_v116 = TAU * float(siguiente_orilla_v116) / float(segmentos_v113)
		var forma_a_v116 = irregularidad_lago_v116(angulo_a_v116, fase_v113)
		var forma_b_v116 = irregularidad_lago_v116(angulo_b_v116, fase_v113)
		var interior_a_v116 = Vector3(cos(angulo_a_v116) * (tamano.x + 0.65) * forma_a_v116, 0.0, sin(angulo_a_v116) * (tamano.y + 0.65) * forma_a_v116)
		var interior_b_v116 = Vector3(cos(angulo_b_v116) * (tamano.x + 0.65) * forma_b_v116, 0.0, sin(angulo_b_v116) * (tamano.y + 0.65) * forma_b_v116)
		var exterior_a_v116 = Vector3(cos(angulo_a_v116) * (tamano.x + 3.15) * forma_a_v116, 0.0, sin(angulo_a_v116) * (tamano.y + 3.15) * forma_a_v116)
		var exterior_b_v116 = Vector3(cos(angulo_b_v116) * (tamano.x + 3.15) * forma_b_v116, 0.0, sin(angulo_b_v116) * (tamano.y + 3.15) * forma_b_v116)
		for punto_orilla_v116 in [interior_a_v116, interior_b_v116, exterior_a_v116, exterior_a_v116, interior_b_v116, exterior_b_v116]:
			st_orilla_v116.set_uv(Vector2(punto_orilla_v116.x * 0.05, punto_orilla_v116.z * 0.05))
			st_orilla_v116.add_vertex(punto_orilla_v116)
	st_orilla_v116.generate_normals()
	var malla_orilla_v116 = st_orilla_v116.commit()
	var playa_v116 = MeshInstance3D.new()
	playa_v116.name = "Orilla_Arena_Mojada_V116"
	playa_v116.mesh = malla_orilla_v116
	playa_v116.material_override = crear_material_arena()
	playa_v116.position = Vector3(pos.x, 0.025, pos.z)
	playa_v116.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(playa_v116)

	# V136: la arena húmeda también tiene una colisión física continua.
	# Evita hundimientos y pequeños huecos en el borde entre tierra y agua.
	var cuerpo_orilla_v136 = StaticBody3D.new()
	cuerpo_orilla_v136.name = "Colision_Orilla_Lago_V136"
	cuerpo_orilla_v136.position = Vector3(pos.x, 0.025, pos.z)
	cuerpo_orilla_v136.collision_layer = 1
	cuerpo_orilla_v136.collision_mask = 1
	add_child(cuerpo_orilla_v136)
	var forma_orilla_v136 = malla_orilla_v116.create_trimesh_shape() as ConcavePolygonShape3D
	if forma_orilla_v136 != null:
		forma_orilla_v136.backface_collision = true
		var colision_orilla_v136 = CollisionShape3D.new()
		colision_orilla_v136.name = "Suelo_Arena_Mojada_V136"
		colision_orilla_v136.shape = forma_orilla_v136
		cuerpo_orilla_v136.add_child(colision_orilla_v136)
	else:
		push_warning("V136: no se pudo crear la colisión de la arena húmeda para un lago.")

	# Hojas y juncos ayudan a leer la escala de la orilla.
	for i in range(2):
		var angulo = TAU * float(i) / 2.0 + 0.35
		var hoja_pos = Vector3(pos.x + cos(angulo) * tamano.x * 0.52, 0.092, pos.z + sin(angulo) * tamano.y * 0.52)
		var hoja_agua = esfera(self, hoja_pos, Vector3(0.42, 0.025, 0.24), Color("#477b4d"))
		hoja_agua.rotation.y = -angulo
		if i == 1:
			esfera(self, hoja_pos + Vector3(0, 0.035, 0), Vector3(0.10, 0.08, 0.10), Color("#e7d6a0"))
	for i in range(3):
		var angulo_junco = TAU * float(i) / 3.0
		var base_junco = Vector3(pos.x + cos(angulo_junco) * tamano.x * 0.94, 0, pos.z + sin(angulo_junco) * tamano.y * 0.94)
		crear_junco_orilla_v53(base_junco, Color("#63834b"))
	objetos_mapa.append(pos)


func actualizar_mascara_lagos_suelo_v113():
	if material_suelo_continente_v113 == null:
		return
	var datos_mascara_v113 = PackedVector4Array()
	var cantidad_v113 = mini(zonas_lago.size(), 16)
	for i in range(cantidad_v113):
		var zona_v113: Dictionary = zonas_lago[i]
		var centro_v113: Vector3 = zona_v113["centro"]
		var radio_v113: Vector2 = zona_v113["radio"]
		datos_mascara_v113.append(Vector4(centro_v113.x, centro_v113.z, radio_v113.x + 3.2, radio_v113.y + 3.2))
	while datos_mascara_v113.size() < 16:
		datos_mascara_v113.append(Vector4.ZERO)
	material_suelo_continente_v113.set_shader_parameter("cantidad_lagos_mascara_v113", cantidad_v113)
	material_suelo_continente_v113.set_shader_parameter("lagos_mascara_v113", datos_mascara_v113)
	# Los parches de bioma pueden crearse después de los lagos: se les aplica la misma máscara.
	for clave_material_v115 in materiales_compartidos.keys():
		if str(clave_material_v115).begins_with("transicion_bioma_v1_"):
			var material_bioma_v115 = materiales_compartidos[clave_material_v115] as ShaderMaterial
			aplicar_mascara_lagos_material_v115(material_bioma_v115)


func esta_en_mar(pos: Vector3) -> bool:
	if en_cueva:
		return false
	var dentro_continente = absf(pos.x) <= 480.0 and absf(pos.z) <= 480.0
	if dentro_continente:
		return false
	if has_meta("archimago_escalera_inicio_v282") and has_meta("archimago_escalera_fin_v282"):
		var inicio_archimago_agua_v282: Vector3 = get_meta("archimago_escalera_inicio_v282")
		var fin_archimago_agua_v282: Vector3 = get_meta("archimago_escalera_fin_v282")
		var distancia_escalera_archimago_agua_v282 = distancia_a_segmento_2d(Vector2(pos.x, pos.z), Vector2(inicio_archimago_agua_v282.x, inicio_archimago_agua_v282.z), Vector2(fin_archimago_agua_v282.x, fin_archimago_agua_v282.z))
		if distancia_escalera_archimago_agua_v282 <= float(get_meta("archimago_escalera_ancho_v282", 6.5)):
			return false
	for centro_isla in centros_islas:
		var distancia_isla = Vector2(pos.x - centro_isla.x, pos.z - centro_isla.z).length()
		# La isla del Archimago está elevada: debajo de su plataforma sigue estando el océano.
		if absf(centro_isla.x - 900.0) < 0.1 and absf(centro_isla.z - 900.0) < 0.1:
			if distancia_isla <= 74.0 and pos.y >= 28.0:
				return false
			continue
		if absf(centro_isla.x + 900.0) < 0.1 and absf(centro_isla.z + 900.0) < 0.1:
			# Sobre la corona de roca es tierra; por debajo de su superficie se conserva el agua.
			if distancia_isla <= 38.0 and pos.y >= 0.60:
				return false
			continue
		var radio_costa_v187 = 82.0
		if absf(centro_isla.x - 900.0) < 0.1 and absf(centro_isla.z - 900.0) < 0.1:
			radio_costa_v187 = 74.0
		# Isla de Fuego: el agua empieza justo al salir de la roca de 54m de radio.
		if absf(centro_isla.x - 900.0) < 0.1 and absf(centro_isla.z + 900.0) < 0.1:
			radio_costa_v187 = 54.0
		if distancia_isla <= radio_costa_v187:
			return false
	return true

func punto_en_agua_con_margen_colision_v117(pos: Vector3, margen: float = -1.5) -> bool:
	# V117: se quita la colisión solo en el interior claro del agua; la orilla conserva apoyo.
	if esta_en_zona_tierra_segura(pos):
		return false
	for zona_v117 in zonas_lago:
		var centro_v117: Vector3 = zona_v117["centro"]
		var radio_v117: Vector2 = zona_v117["radio"]
		var radio_x_v117 = maxf(0.1, radio_v117.x + 0.25)
		var radio_z_v117 = maxf(0.1, radio_v117.y + 0.25)
		if absf(pos.x - centro_v117.x) > radio_x_v117 * 1.4 + margen or absf(pos.z - centro_v117.z) > radio_z_v117 * 1.4 + margen:
			continue
		var relativo_v117 = Vector2((pos.x - centro_v117.x) / radio_x_v117, (pos.z - centro_v117.z) / radio_z_v117)
		var angulo_v117 = atan2(relativo_v117.y, relativo_v117.x)
		var fase_v117 = fposmod(absf(centro_v117.x * 0.17 + centro_v117.z * 0.11) + 12.0, TAU)
		var borde_v117 = irregularidad_lago_v116(angulo_v117, fase_v117)
		var margen_normalizado_v117 = margen / maxf(1.0, minf(radio_x_v117, radio_z_v117))
		if relativo_v117.length() <= borde_v117 + margen_normalizado_v117:
			return true
	for tramo_v117 in segmentos_rio:
		var inicio_v117: Vector3 = tramo_v117["inicio"]
		var fin_v117: Vector3 = tramo_v117["fin"]
		var distancia_v117 = distancia_a_segmento_2d(Vector2(pos.x, pos.z), Vector2(inicio_v117.x, inicio_v117.z), Vector2(fin_v117.x, fin_v117.z))
		if distancia_v117 <= float(tramo_v117["ancho"]) + margen:
			return true
	return false


func crear_colision_terreno_sin_lagos_v117():
	# El suelo visual sigue siendo continuo, pero la colisión se construye por tramos.
	# Así no queda una plataforma invisible debajo de los lagos ni de los ríos.
	var suelo_fisico_v117 = StaticBody3D.new()
	suelo_fisico_v117.name = "Colision_Terreno_Sin_Agua_V117"
	suelo_fisico_v117.set_meta("suelo_excavable", true)
	suelo_fisico_v117.collision_layer = 1
	suelo_fisico_v117.collision_mask = 1
	add_child(suelo_fisico_v117)

	var paso_v117 = 2.0
	var celdas_v117 = 480
	var cantidad_tramos_v117 = 0
	for fila_v117 in range(celdas_v117):
		var z_v117 = -480.0 + (float(fila_v117) + 0.5) * paso_v117
		var dentro_tramo_v117 = false
		var inicio_tramo_v117 = -480.0
		for columna_v117 in range(celdas_v117 + 1):
			var borde_x_v117 = -480.0 + float(columna_v117) * paso_v117
			var es_tierra_v117 = false
			if columna_v117 < celdas_v117:
				var x_centro_v117 = borde_x_v117 + paso_v117 * 0.5
				es_tierra_v117 = not punto_en_agua_con_margen_colision_v117(Vector3(x_centro_v117, 0.0, z_v117), -1.5)
			if es_tierra_v117 and not dentro_tramo_v117:
				inicio_tramo_v117 = borde_x_v117
				dentro_tramo_v117 = true
			elif not es_tierra_v117 and dentro_tramo_v117:
				var ancho_tramo_v117 = borde_x_v117 - inicio_tramo_v117
				if ancho_tramo_v117 >= 0.8:
					var forma_suelo_v117 = BoxShape3D.new()
					forma_suelo_v117.size = Vector3(ancho_tramo_v117, 0.2, paso_v117 + 0.08)
					var col_suelo_v117 = CollisionShape3D.new()
					col_suelo_v117.name = "Tramo_Suelo_V117_" + str(cantidad_tramos_v117)
					col_suelo_v117.shape = forma_suelo_v117
					col_suelo_v117.position = Vector3(inicio_tramo_v117 + ancho_tramo_v117 * 0.5, -0.1, z_v117)
					suelo_fisico_v117.add_child(col_suelo_v117)
					cantidad_tramos_v117 += 1
				dentro_tramo_v117 = false
	print("ECLIPSE V117: colisión terrestre dividida; lagos y ríos quedan sin piso invisible. Tramos: ", cantidad_tramos_v117)


func distancia_a_segmento_2d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab = b - a
	var largo_cuadrado = ab.length_squared()
	if largo_cuadrado <= 0.001:
		return p.distance_to(a)
	var t = clampf((p - a).dot(ab) / largo_cuadrado, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func profundidad_lago_v114_en(pos: Vector3) -> float:
	# Detección analítica del lago; no depende de que el jugador caiga dentro de un polígono.
	for zona_v114 in zonas_lago:
		var centro_v114: Vector3 = zona_v114["centro"]
		var radio_v114: Vector2 = zona_v114["radio"]
		if absf(pos.x - centro_v114.x) > (radio_v114.x + 0.25) * 1.4 or absf(pos.z - centro_v114.z) > (radio_v114.y + 0.25) * 1.4:
			continue
		var relativo_v114 = Vector2(
			(pos.x - centro_v114.x) / maxf(0.001, radio_v114.x + 0.25),
			(pos.z - centro_v114.z) / maxf(0.001, radio_v114.y + 0.25)
		)
		var angulo_v114 = atan2(relativo_v114.y, relativo_v114.x)
		var fase_v114 = fposmod(absf(centro_v114.x * 0.17 + centro_v114.z * 0.11) + 12.0, TAU)
		var borde_v114 = irregularidad_lago_v116(angulo_v114, fase_v114)
		if relativo_v114.length() <= borde_v114 + 0.045:
			return float(zona_v114.get("profundidad", 1.5))
	return 0.0

func esta_en_lago_o_rio(pos: Vector3) -> bool:
	if profundidad_lago_v114_en(pos) > 0.0:
		return true
	for tramo in segmentos_rio:
		var inicio: Vector3 = tramo["inicio"]
		var fin: Vector3 = tramo["fin"]
		var distancia = distancia_a_segmento_2d(Vector2(pos.x, pos.z), Vector2(inicio.x, inicio.z), Vector2(fin.x, fin.z))
		if distancia <= float(tramo["ancho"]):
			return true
	return false


func esta_en_zona_tierra_segura(pos: Vector3) -> bool:
	# Escalera de la Isla de Sombras.
	if has_meta("sombra_escalera_inicio_v259") and has_meta("sombra_escalera_fin_v259"):
		var inicio_escalera_v259: Vector3 = get_meta("sombra_escalera_inicio_v259")
		var fin_escalera_v259: Vector3 = get_meta("sombra_escalera_fin_v259")
		var distancia_escalera_v259 = distancia_a_segmento_2d(Vector2(pos.x, pos.z), Vector2(inicio_escalera_v259.x, inicio_escalera_v259.z), Vector2(fin_escalera_v259.x, fin_escalera_v259.z))
		if distancia_escalera_v259 <= float(get_meta("sombra_escalera_ancho_v259", 6.5)):
			return true
	if has_meta("archimago_escalera_inicio_v282") and has_meta("archimago_escalera_fin_v282"):
		var inicio_archimago_tierra_v282: Vector3 = get_meta("archimago_escalera_inicio_v282")
		var fin_archimago_tierra_v282: Vector3 = get_meta("archimago_escalera_fin_v282")
		var distancia_escalera_archimago_tierra_v282 = distancia_a_segmento_2d(Vector2(pos.x, pos.z), Vector2(inicio_archimago_tierra_v282.x, inicio_archimago_tierra_v282.z), Vector2(fin_archimago_tierra_v282.x, fin_archimago_tierra_v282.z))
		if distancia_escalera_archimago_tierra_v282 <= float(get_meta("archimago_escalera_ancho_v282", 6.5)):
			return true
	for zona in zonas_tierra_segura:
		var centro: Vector3 = zona["centro"]
		var radio: Vector2 = zona["radio"]
		if bool(zona.get("circular", false)):
			# Bajo el agua, la huella de la Isla de Sombras no se considera suelo seco.
			if absf(centro.x + 900.0) < 0.1 and absf(centro.z + 900.0) < 0.1 and pos.y < 0.60:
				continue
			# La Isla del Archimago solo es suelo a la altura real de su plataforma flotante.
			var centro_archimago_zona_v288: Vector3 = get_meta("archimago_centro_superficie_v288", Vector3(900.0, 0.0, 900.0))
			if Vector2(centro.x - centro_archimago_zona_v288.x, centro.z - centro_archimago_zona_v288.z).length() < 1.0 and pos.y < float(get_meta("archimago_superficie_minima_v288", 150.0)) - 2.0:
				continue
			var radio_circular_v246 = float(zona.get("radio_circular", minf(radio.x, radio.y)))
			if Vector2(pos.x - centro.x, pos.z - centro.z).length() <= radio_circular_v246:
				return true
		else:
			if absf(pos.x - centro.x) <= radio.x and absf(pos.z - centro.z) <= radio.y:
				return true
	return false


func esta_en_agua(pos: Vector3) -> bool:
	# V259: primero se respetan las zonas secas, incluida la escalera; después se calcula el océano.
	if esta_en_zona_tierra_segura(pos):
		return false
	# V189: el borde circular de la isla de fuego no debe extenderse como un cuadrado.
	var distancia_fuego_v189 = Vector2(pos.x - 900.0, pos.z + 900.0).length()
	if not en_cueva and distancia_fuego_v189 > 54.0 and distancia_fuego_v189 < 180.0:
		return true
	# V254: el agua empieza justo fuera del perímetro físico de la Isla de Sombras.
	var distancia_sombra_v254 = Vector2(pos.x + 900.0, pos.z + 900.0).length()
	if not en_cueva and distancia_sombra_v254 > 38.0 and distancia_sombra_v254 < 180.0:
		return true
	return esta_en_mar(pos) or esta_en_lago_o_rio(pos)


func rumbo_fauna_evitar_agua_v117(origen: Vector3, rumbo_deseado: Vector3) -> Vector3:
	if rumbo_deseado.length_squared() < 0.001:
		return Vector3.ZERO
	var base_v117 = rumbo_deseado.normalized()
	var giros_v117: Array[float] = [0.0, 0.58, -0.58, 1.08, -1.08, 1.62, -1.62, 2.25, -2.25, PI]
	for giro_v117 in giros_v117:
		var candidato_v117 = base_v117.rotated(Vector3.UP, giro_v117).normalized()
		var camino_libre_v117 = true
		for muestra_v117 in range(1, 9):
			var punto_v117 = origen + candidato_v117 * (float(muestra_v117) * 0.85)
			if esta_en_agua(punto_v117):
				camino_libre_v117 = false
				break
		if camino_libre_v117:
			return candidato_v117
	return Vector3.ZERO


func nivel_agua_en(pos: Vector3) -> float:
	return 0.072 if esta_en_lago_o_rio(pos) else -0.34


func restaurar_colision_terreno():
	if jugador != null:
		jugador.set_collision_mask_value(1, true)
		colision_nado_desactivada = false


func actualizar_estado_nado() -> bool:
	if jugador == null:
		return false
	if salto_agua_activo_v119:
		var superficie_salto_v119 = nivel_agua_en(jugador.global_position)
		if jugador.global_position.y > superficie_salto_v119 - 0.24:
			return false
		salto_agua_activo_v119 = false
	if barco_montado or dragon_montado or en_cueva:
		if nadando:
			nadando = false
			tiempo_ahogo = 0.0
			reloj_danio_ahogo = 0.0
			profundidad_nado_oceano_v185 = 0.0
		restaurar_colision_terreno()
		return false
	var pos = jugador.global_position
	var profundidad_lago_v116 = profundidad_lago_v114_en(pos)
	var dentro_lago_v116 = profundidad_lago_v116 > 0.0
	var agua = esta_en_agua(pos)
	var superficie = nivel_agua_en(pos)
	if dentro_lago_v116:
		if not nadando:
			nadando = true
			tiempo_ahogo = 0.0
			reloj_danio_ahogo = 0.0
			aviso_ahogo_mostrado = false
			profundidad_nado_oceano_v185 = 0.0
			mostrar_aviso("Entraste al lago: ESPACIO para subir y CTRL para bucear.")
			reproducir_sonido("sonido_agua", -10.0)
		if not Input.is_physical_key_pressed(KEY_CTRL):
			jugador.global_position.y = superficie - 0.06
			jugador.velocity.y = 0.0
	elif agua and (nadando or pos.y <= superficie + 1.55):
		if not nadando:
			nadando = true
			tiempo_ahogo = 0.0
			reloj_danio_ahogo = 0.0
			aviso_ahogo_mostrado = false
			profundidad_nado_oceano_v185 = 0.0
			jugador.global_position.y = superficie - 0.06
			jugador.velocity.y = 0.0
			mostrar_aviso("Entraste al océano: te hundís lentamente. ESPACIO sube · CTRL bucea.")
			reproducir_sonido("sonido_agua", -10.0)
	elif nadando and not agua:
		nadando = false
		tiempo_ahogo = 0.0
		reloj_danio_ahogo = 0.0
		aviso_ahogo_mostrado = false
		profundidad_nado_oceano_v185 = 0.0
		restaurar_colision_terreno()
		jugador.global_position.y = maxf(jugador.global_position.y, 0.95)
		cansancio = minf(cansancio_max, cansancio + 8.0)
		mostrar_aviso("Llegaste a tierra firme. Recuperás el aliento.")
		reproducir_sonido("sonido_agua", -12.0)
	return nadando

func actualizar_superficie_nado(delta: float, moviendo: bool):
	if not nadando or jugador == null:
		return
	var superficie = nivel_agua_en(jugador.global_position)
	var profundidad_lago_v116 = profundidad_lago_v114_en(jugador.global_position)
	var esta_en_lago_v116 = profundidad_lago_v116 > 0.0
	var quiere_subir = Input.is_key_pressed(KEY_SPACE)
	var quiere_bucear_v116 = Input.is_physical_key_pressed(KEY_CTRL)
	var corre = Input.is_key_pressed(KEY_SHIFT) and moviendo
	var gasto = 0.35 + (0.55 if moviendo else 0.10) + (0.9 if quiere_subir else 0.0) + (0.7 if corre else 0.0) + (0.5 if quiere_bucear_v116 else 0.0)
	if chaleco_salvavidas:
		gasto *= 0.78
	if aletas_nado:
		gasto *= 0.90
	cansancio = maxf(0.0, cansancio - delta * gasto)

	if esta_en_lago_v116:
		if quiere_bucear_v116 and not quiere_subir and cansancio > 0.0:
			# Los lagos conservan su buceo limitado por el fondo físico.
			var fondo_y_v118 = superficie - profundidad_lago_v116
			var limite_fondo_v118 = fondo_y_v118 + 0.78
			jugador.global_position.y = maxf(limite_fondo_v118, jugador.global_position.y - delta * 0.85)
			jugador.velocity.y = -0.85 if jugador.global_position.y > limite_fondo_v118 + 0.02 else 0.0
		else:
			jugador.global_position.y = superficie - 0.06
			jugador.velocity.y = 0.0
		profundidad_nado_oceano_v185 = 0.0
	else:
		# V185: en el océano el cuerpo pierde flotación poco a poco (0,10 m/s).
		# ESPACIO permite recuperar la superficie; CTRL permite bucear a voluntad.
		if quiere_subir:
			profundidad_nado_oceano_v185 = move_toward(profundidad_nado_oceano_v185, 0.0, delta * 1.45)
		elif quiere_bucear_v116 and cansancio > 0.0:
			profundidad_nado_oceano_v185 = minf(3.2, profundidad_nado_oceano_v185 + delta * 0.78)
		else:
			var velocidad_hundimiento_v185 = 0.10 if cansancio > 0.0 else 0.19
			profundidad_nado_oceano_v185 = minf(2.6, profundidad_nado_oceano_v185 + delta * velocidad_hundimiento_v185)
		jugador.global_position.y = superficie - 0.06 - profundidad_nado_oceano_v185
		jugador.velocity.y = 0.0

	var cabeza_y = jugador.global_position.y + camara.position.y
	if cabeza_y < superficie - 0.08:
		tiempo_ahogo += delta
		var espera_ahogo_v116 = 12.0 if esta_en_lago_v116 else 1.5
		if tiempo_ahogo >= espera_ahogo_v116:
			reloj_danio_ahogo += delta
			if reloj_danio_ahogo >= 0.75:
				reloj_danio_ahogo = 0.0
				vida = maxf(0.0, vida - 6.0)
				mostrar_flash_danio(6.0)
				if vida <= 0.0:
					iniciar_muerte()
		if not aviso_ahogo_mostrado:
			if esta_en_lago_v116:
				mostrar_aviso("Estás buceando. Soltá CTRL para volver a la superficie.")
			else:
				mostrar_aviso("Te estás hundiendo. Mantené ESPACIO para subir; CTRL para bajar.")
			aviso_ahogo_mostrado = true
	else:
		tiempo_ahogo = maxf(0.0, tiempo_ahogo - delta * 2.0)
		reloj_danio_ahogo = 0.0
		aviso_ahogo_mostrado = false

func registrar_peligro_fuego(nodo: Node3D, radio: float, danio_por_segundo: float):
	nodo.set_meta("radio_danio", radio)
	nodo.set_meta("danio_segundo", danio_por_segundo)
	fuentes_danio_fuego.append(nodo)


func registrar_peligro_contacto(nodo: Node3D, radio: float, danio_por_segundo: float):
	nodo.set_meta("radio_contacto", radio)
	nodo.set_meta("danio_contacto", danio_por_segundo)
	fuentes_danio_contacto.append(nodo)


func crear_zona_lava(pos: Vector3, tamano: Vector2):
	var lava = MeshInstance3D.new()
	var plano = PlaneMesh.new()
	plano.size = tamano
	lava.mesh = plano
	var material = StandardMaterial3D.new()
	material.albedo_color = Color("#d94b24")
	material.emission_enabled = true
	material.emission = Color("#ff4c16")
	material.emission_energy_multiplier = 0.8
	material.roughness = 0.4
	lava.material_override = material
	lava.position = pos
	add_child(lava)
	var borde = MeshInstance3D.new()
	var borde_malla = PlaneMesh.new()
	borde_malla.size = tamano + Vector2(2.5, 2.5)
	borde.mesh = borde_malla
	var borde_mat = StandardMaterial3D.new()
	borde_mat.albedo_color = Color("#4b3734")
	borde_mat.roughness = 1.0
	borde.material_override = borde_mat
	borde.position = pos + Vector3(0, -0.035, 0)
	add_child(borde)
	zonas_lava.append({"centro": pos, "radio": tamano * 0.5})
	objetos_mapa.append(pos)


func actualizar_danio_caida():
	if jugador == null or nadando or barco_montado or dragon_montado or en_cueva:
		siguiendo_caida = false
		return
	if not jugador.is_on_floor():
		if jugador.velocity.y < -0.3:
			if not siguiendo_caida:
				altura_maxima_caida = jugador.global_position.y
				siguiendo_caida = true
			else:
				altura_maxima_caida = maxf(altura_maxima_caida, jugador.global_position.y)
	elif siguiendo_caida:
		var distancia_caida = altura_maxima_caida - jugador.global_position.y
		siguiendo_caida = false
		if distancia_caida > 6.0:
			var danio_caida = (distancia_caida - 6.0) * 4.0
			vida = maxf(0.0, vida - danio_caida)
			mostrar_flash_danio(danio_caida)
			mostrar_aviso("¡Caída fuerte! -%d de vida" % int(ceil(danio_caida)))
			if vida <= 0.0:
				iniciar_muerte()


func actualizar_peligros(delta: float):
	if jugador == null or tiempo_proteccion_reaparicion > 0.0:
		return
	var posicion = jugador.global_position
	var danio_total = 0.0
	var cerca_fuego = false
	for i in range(fuentes_danio_fuego.size() - 1, -1, -1):
		var fuente = fuentes_danio_fuego[i]
		if not is_instance_valid(fuente):
			fuentes_danio_fuego.remove_at(i)
			continue
		var distancia_horizontal = Vector2(posicion.x - fuente.global_position.x, posicion.z - fuente.global_position.z).length()
		var distancia_vertical = absf(posicion.y - fuente.global_position.y)
		if distancia_horizontal <= float(fuente.get_meta("radio_danio", 2.0)) and distancia_vertical < 3.0:
			cerca_fuego = true
			danio_total += float(fuente.get_meta("danio_segundo", 8.0))
	for i in range(fuentes_danio_contacto.size() - 1, -1, -1):
		var peligro = fuentes_danio_contacto[i]
		if not is_instance_valid(peligro):
			fuentes_danio_contacto.remove_at(i)
			continue
		var distancia_contacto = Vector2(posicion.x - peligro.global_position.x, posicion.z - peligro.global_position.z).length()
		if distancia_contacto <= float(peligro.get_meta("radio_contacto", 1.0)) and absf(posicion.y - peligro.global_position.y) < 3.0:
			danio_total += float(peligro.get_meta("danio_contacto", 5.0))
	for zona in zonas_lava:
		var centro: Vector3 = zona["centro"]
		var radio: Vector2 = zona["radio"]
		var dx = absf(posicion.x - centro.x) / maxf(1.0, radio.x)
		var dz = absf(posicion.z - centro.z) / maxf(1.0, radio.y)
		if dx <= 1.0 and dz <= 1.0 and posicion.y < centro.y + 2.0:
			danio_total += 18.0
	if cerca_fuego:
		reloj_sonido_fuego -= delta
		if reloj_sonido_fuego <= 0.0:
			reproducir_sonido("sonido_fuego", -22.0)
			reloj_sonido_fuego = 2.8
	else:
		reloj_sonido_fuego = 0.0
	if danio_total > 0.0:
		vida = maxf(0.0, vida - danio_total * delta)
		mostrar_flash_danio(danio_total * delta)
		reloj_aviso_peligro += delta
		if reloj_aviso_peligro >= 1.0:
			reloj_aviso_peligro = 0.0
			mostrar_aviso("¡Cuidado! Un peligro del entorno te está lastimando.")
		if vida <= 0.0:
			iniciar_muerte()


func crear_torre_arcana(pos: Vector3, color: Color):
	var torre = Node3D.new()
	torre.position = pos
	torre.name = "Torre_Arcana"
	add_child(torre)
	var piedra = StaticBody3D.new()
	torre.add_child(piedra)
	caja(piedra, Vector3(12, 0.65, 12), Vector3(0, 0.33, 0), Color("#454b5c"), true)
	caja(piedra, Vector3(14, 1.2, 14), Vector3(0, 10.2, 0), Color("#777b8e"))
	for x in [-4.5, 4.5]:
		for z in [-4.5, 4.5]:
			caja(piedra, Vector3(1.2, 13, 1.2), Vector3(x, 6.5, z), Color("#34394a"), true)
			esfera(torre, Vector3(x, 13.5, z), Vector3(0.8, 0.8, 0.8), color)
	esfera(torre, Vector3(0, 11.5, 0), Vector3(1.7, 2.3, 1.7), color)
	var luz_torre = OmniLight3D.new()
	luz_torre.light_color = color
	luz_torre.light_energy = 1.5
	luz_torre.omni_range = 15.0
	luz_torre.position.y = 11.0
	torre.add_child(luz_torre)
	var cartel = Label3D.new()
	cartel.text = "TORRE ARCANA"
	cartel.position = Vector3(0, 14.5, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.modulate = Color("#e8ddff")
	torre.add_child(cartel)
	objetos_mapa.append(pos)


func _aplicar_tinte_modelo_v223(raiz: Node3D, tinte: Color) -> int:
	if raiz == null or not is_instance_valid(raiz):
		return 0
	var mallas_v223: Array[MeshInstance3D] = []
	if raiz is MeshInstance3D:
		mallas_v223.append(raiz as MeshInstance3D)
	for nodo_v223 in raiz.find_children("*", "MeshInstance3D", true, false):
		var malla_v223 = nodo_v223 as MeshInstance3D
		if malla_v223 != null and not mallas_v223.has(malla_v223):
			mallas_v223.append(malla_v223)
	var superficies_tenidas_v223 = 0
	for malla_v223 in mallas_v223:
		if malla_v223.mesh == null:
			continue
		for superficie_v223 in range(malla_v223.mesh.get_surface_count()):
			var material_v223 = malla_v223.get_active_material(superficie_v223)
			if material_v223 is StandardMaterial3D:
				var copia_material_v223 = (material_v223 as StandardMaterial3D).duplicate() as StandardMaterial3D
				var base_color_v223 = copia_material_v223.albedo_color
				copia_material_v223.albedo_color = Color(
					base_color_v223.r * tinte.r,
					base_color_v223.g * tinte.g,
					base_color_v223.b * tinte.b,
					base_color_v223.a
				)
				malla_v223.set_surface_override_material(superficie_v223, copia_material_v223)
				superficies_tenidas_v223 += 1
	return superficies_tenidas_v223


func _aplicar_morado_sombra_v279(raiz: Node3D) -> int:
	# V279: el color final es morado ciruela oscuro y se aplica a la superficie de ropa,
	# sin depender de que el GLB use exactamente el nombre "tunic" o "robe".
	if raiz == null or not is_instance_valid(raiz):
		return 0
	var cantidad_tunicas_v279 = 0
	var mallas_v279: Array[MeshInstance3D] = []
	if raiz is MeshInstance3D:
		mallas_v279.append(raiz as MeshInstance3D)
	for nodo_v279 in raiz.find_children("*", "MeshInstance3D", true, false):
		var malla_v279 = nodo_v279 as MeshInstance3D
		if malla_v279 != null and not mallas_v279.has(malla_v279):
			mallas_v279.append(malla_v279)
	for malla_v279 in mallas_v279:
		if malla_v279 == null or malla_v279.mesh == null:
			continue
		var nombre_malla_v279 = malla_v279.name.to_lower()
		var limites_malla_v279 = malla_v279.get_aabb()
		for superficie_v279 in range(malla_v279.mesh.get_surface_count()):
			var limites_superficie_v279: AABB = limites_malla_v279
			var arrays_superficie_v279 = malla_v279.mesh.surface_get_arrays(superficie_v279)
			if arrays_superficie_v279.size() > Mesh.ARRAY_VERTEX:
				var vertices_superficie_v279: PackedVector3Array = arrays_superficie_v279[Mesh.ARRAY_VERTEX]
				if vertices_superficie_v279.size() > 0:
					limites_superficie_v279 = AABB(vertices_superficie_v279[0], Vector3.ZERO)
					for vertice_superficie_v279 in vertices_superficie_v279:
						limites_superficie_v279 = limites_superficie_v279.expand(vertice_superficie_v279)
			var original_v279 = malla_v279.get_active_material(superficie_v279)
			var nombre_material_v279 = ""
			var material_original_v279: StandardMaterial3D = null
			if original_v279 is StandardMaterial3D:
				material_original_v279 = original_v279 as StandardMaterial3D
				nombre_material_v279 = (material_original_v279.resource_name + " " + material_original_v279.resource_path).to_lower()
			var nombre_superficie_v279 = malla_v279.mesh.surface_get_name(superficie_v279).to_lower()
			var descriptor_v279 = nombre_malla_v279 + " " + nombre_material_v279 + " " + nombre_superficie_v279
			var es_tunica_por_nombre_v279 = false
			for palabra_tela_v279 in ["robe", "tunic", "tunica", "cloak", "mantle", "coat", "garment", "outfit", "dress", "jacket", "vest", "manto", "ropa", "fabric", "cloth", "textile", "wizard_clothes"]:
				if palabra_tela_v279 in descriptor_v279:
					es_tunica_por_nombre_v279 = true
					break
			var es_parte_prohibida_v279 = false
			for palabra_cuerpo_v279 in ["body", "cuerpo", "skin", "face", "head", "hair", "hand", "arm", "leg", "boot", "shoe", "staff", "hood", "hat", "helmet", "eye", "beard", "buckle", "metal", "wood", "piel", "cara", "cabeza", "mano", "brazo", "pierna", "bota", "capucha", "gorro", "casco", "ojo", "barba", "baston"]:
				if palabra_cuerpo_v279 in descriptor_v279:
					es_parte_prohibida_v279 = true
					break
			if es_parte_prohibida_v279 and not es_tunica_por_nombre_v279:
				continue
			var color_original_v279 = Color.WHITE
			if material_original_v279 != null:
				color_original_v279 = material_original_v279.albedo_color
			var azul_o_celeste_v279 = (
				color_original_v279.b > 0.14
				and color_original_v279.b > color_original_v279.r * 1.10
				and color_original_v279.b >= color_original_v279.g * 0.88
			)
			var tamano_v279 = limites_superficie_v279.size
			var centro_y_v279 = limites_superficie_v279.position.y + tamano_v279.y * 0.5
			var forma_prenda_v279 = (
				tamano_v279.y >= 0.20
				and tamano_v279.y <= 4.0
				and tamano_v279.x >= 0.10
				and tamano_v279.x <= 3.2
				and tamano_v279.z >= 0.10
				and tamano_v279.z <= 2.8
				and centro_y_v279 >= -0.45
				and centro_y_v279 <= 3.2
				and tamano_v279.y >= minf(tamano_v279.x, tamano_v279.z) * 0.42
			)
			var es_superficie_ropa_azul_v279 = azul_o_celeste_v279 and forma_prenda_v279
			if not es_tunica_por_nombre_v279 and not es_superficie_ropa_azul_v279:
				continue
			var material_tunica_v279: StandardMaterial3D
			if material_original_v279 != null:
				material_tunica_v279 = material_original_v279.duplicate() as StandardMaterial3D
			else:
				material_tunica_v279 = StandardMaterial3D.new()
			# Se elimina la textura de albedo azul de ESTA superficie para garantizar
			# que el resultado sea morado y no vuelva a verse azul por multiplicación.
			material_tunica_v279.albedo_texture = null
			material_tunica_v279.albedo_color = Color("#4B145B")
			material_tunica_v279.emission_enabled = false
			material_tunica_v279.metallic = 0.0
			material_tunica_v279.roughness = 0.90
			malla_v279.set_surface_override_material(superficie_v279, material_tunica_v279)
			cantidad_tunicas_v279 += 1
			print("ECLIPSE V279: túnica morado oscuro aplicada a ", descriptor_v279)
	return cantidad_tunicas_v279


func _reparar_piso_visual_isla_sombra_v279(raiz_glb: Node3D) -> int:
	# Quita sombras duras del suelo del GLB para evitar rayas de sombreado sobre
	# la superficie transitable. No cambia los materiales ni las sombras del palacio.
	if raiz_glb == null or not is_instance_valid(raiz_glb):
		return 0
	var mallas_piso_v279: Array[MeshInstance3D] = []
	if raiz_glb is MeshInstance3D:
		mallas_piso_v279.append(raiz_glb as MeshInstance3D)
	for nodo_piso_v279 in raiz_glb.find_children("*", "MeshInstance3D", true, false):
		var malla_piso_v279 = nodo_piso_v279 as MeshInstance3D
		if malla_piso_v279 != null and not mallas_piso_v279.has(malla_piso_v279):
			mallas_piso_v279.append(malla_piso_v279)
	var cantidad_pisos_v279 = 0
	for malla_piso_v279 in mallas_piso_v279:
		if malla_piso_v279.mesh == null:
			continue
		var nombre_piso_v279 = malla_piso_v279.name.to_lower()
		malla_piso_v279.force_update_transform()
		var limites_piso_v279: AABB = malla_piso_v279.global_transform * malla_piso_v279.get_aabb()
		var es_piso_por_nombre_v279 = false
		for palabra_piso_v279 in ["floor", "ground", "terrain", "platform", "walkway", "path", "shore", "coast", "piso", "suelo", "plataforma", "camino"]:
			if palabra_piso_v279 in nombre_piso_v279:
				es_piso_por_nombre_v279 = true
				break
		var es_lamina_horizontal_v279 = (
			limites_piso_v279.size.x >= 4.0
			and limites_piso_v279.size.z >= 4.0
			and limites_piso_v279.size.y <= 0.45
		)
		if not es_piso_por_nombre_v279 and not es_lamina_horizontal_v279:
			continue
		malla_piso_v279.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for superficie_piso_v279 in range(malla_piso_v279.mesh.get_surface_count()):
			var material_piso_original_v279 = malla_piso_v279.get_active_material(superficie_piso_v279)
			if material_piso_original_v279 is StandardMaterial3D:
				var material_piso_v279 = (material_piso_original_v279 as StandardMaterial3D).duplicate() as StandardMaterial3D
				material_piso_v279.disable_receive_shadows = true
				material_piso_v279.roughness = maxf(material_piso_v279.roughness, 0.90)
				malla_piso_v279.set_surface_override_material(superficie_piso_v279, material_piso_v279)
		cantidad_pisos_v279 += 1
	print("ECLIPSE V279: mallas de piso sin sombras que producen rayas=", cantidad_pisos_v279)
	return cantidad_pisos_v279

func _resolver_modelo_mago_hielo_v259() -> String:
	var rutas_directas_v259: Array[String] = [
		"res://assets/models/magos/mago-hielo.glb",
		"res://assets/models/magos/mago de hielo.glb",
		"res://assets/models/mago-hielo.glb",
		"res://assets/models/Ice Wizard.glb",
		"res://assets/models/ice-wizard.glb"
	]
	for ruta_v259 in rutas_directas_v259:
		if ResourceLoader.exists(ruta_v259):
			return ruta_v259
	var ruta_indice_v259 = _buscar_glb_por_alias_v196(
		["mago-hielo", "mago de hielo", "mago hielo", "ice-wizard", "ice-wizard-character", "ice-mage", "frost-wizard"],
		"magos"
	)
	if ruta_indice_v259.is_empty():
		ruta_indice_v259 = _buscar_glb_por_alias_v196(
			["mago-hielo", "mago de hielo", "mago hielo", "ice-wizard", "ice-mage", "frost-wizard"],
			""
		)
	return ruta_indice_v259


func crear_mago(pos: Vector3, nombre: String, color: Color, indice: int):
	# V168: el guardián debe ser un cuerpo móvil para que la persecución se aplique físicamente.
	var mago = CharacterBody3D.new()
	mago.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	mago.floor_max_angle = deg_to_rad(65.0)
	mago.floor_snap_length = 0.45
	mago.floor_stop_on_slope = true
	mago.floor_constant_speed = true
	mago.safe_margin = 0.035
	mago.name = nombre.replace(" ", "_")
	mago.position = pos
	mago.set_meta("mago", true)
	mago.set_meta("enemigo", true)
	mago.set_meta("indice_mago_v202", indice)
	var es_mago_hielo_v163 = nombre == "Mago de hielo"
	var es_mago_fuego_v170 = nombre == "Mago de fuego"
	var es_mago_sombra_v223 = nombre == "Mago de sombras"
	var es_archimago_v223 = nombre == "Archimago"
	if es_mago_sombra_v223:
		mago.rotation.y = PI / 2.0
	if es_mago_sombra_v223 or es_archimago_v223:
		# Sombras y Archimago conservan colisión física con el terreno de sus islas.
		mago.collision_mask = 5
		mago.set_meta("ef_no_desactivar_colision", true)
	# V170: fuego comparte el controlador, el rig y el movimiento del guardián de hielo.
	# V163: guardianes resistentes; el Mago de Hielo gana más vida para el combate de prueba.
	var vidas_magicas_v163: Array[int] = [900, 1050, 1650, 3200]
	var vida_guardian_v163 = vidas_magicas_v163[clampi(indice, 0, vidas_magicas_v163.size() - 1)]
	mago.set_meta("vida", vida_guardian_v163)
	mago.set_meta("vida_max", vida_guardian_v163)
	mago.set_meta("recompensa", 55 + indice * 20)
	mago.set_meta("reloj_lanzamiento", randf_range(0.75, 1.05) if es_archimago_v223 else (randf_range(0.35, 0.8) if es_mago_hielo_v163 else (randf_range(0.55, 1.15) if es_mago_fuego_v170 else randf_range(1.0, 2.5))))
	mago.set_meta("danio_magico", 32 if es_archimago_v223 else (18 if es_mago_hielo_v163 else (15 if es_mago_fuego_v170 else 9 + indice * 2)))
	mago.set_meta("probabilidad_baculo_v284", 0.10)
	mago.set_meta("elemento_magico_v159", "hielo" if es_mago_hielo_v163 else ("fuego" if nombre == "Mago de fuego" else ("sombras" if nombre == "Mago de sombras" else "arcano")))
	mago.set_meta("rango_mago_v223", "archimago" if es_archimago_v223 else ("sombras" if es_mago_sombra_v223 else "elemental"))
	if es_archimago_v223:
		mago.set_meta("centro_isla_mago_v283", get_meta("archimago_centro_superficie_v288", Vector3(900.0, 0.0, 900.0)))
	mago.set_meta("lado_orbita_mago_hielo_v163", -1.0 if randf() < 0.5 else 1.0)
	mago.set_meta("estado_movimiento_mago_hielo_v163", false)
	add_child(mago)

	var col = CollisionShape3D.new()
	var forma = CapsuleShape3D.new()
	forma.radius = 0.62 if (es_mago_hielo_v163 or es_mago_fuego_v170) else 0.55
	forma.height = 3.5 if (es_mago_hielo_v163 or es_mago_fuego_v170) else 2.8
	col.shape = forma
	# Los magos de hielo y fuego comparten la cápsula y altura de combate.
	col.position.y = 2.0 if (es_mago_hielo_v163 or es_mago_fuego_v170) else 1.35
	mago.add_child(col)

	var modelo_glb_mago: Node3D = null
	if es_mago_hielo_v163 or es_mago_sombra_v223:
		var ruta_mago_hielo = _resolver_modelo_mago_hielo_v259()
		if not ruta_mago_hielo.is_empty() and ResourceLoader.exists(ruta_mago_hielo):
			modelo_glb_mago = _poner_glb_visual_v144(
				mago,
				ruta_mago_hielo,
				"Modelo_Mago_Hielo_GLb_V159",
				Vector3(0, 0, 0),
				Vector3(1.65, 2.75, 1.65),
				0.0
			)
			if modelo_glb_mago != null:
				# Aumentamos solo la altura para que conserve su anchura y proporciones.
				var escala_mago_hielo_v163 = modelo_glb_mago.scale
				escala_mago_hielo_v163.y *= 1.22
				modelo_glb_mago.scale = escala_mago_hielo_v163
				mago.set_meta("modelo_visual_mago_hielo_v163", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_hielo_v163", modelo_glb_mago.position)
				mago.set_meta("modelo_visual_mago_elemental_v170", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_elemental_v170", modelo_glb_mago.position)
				if es_mago_sombra_v223:
					var superficies_mago_sombra_v279 = _aplicar_morado_sombra_v279(modelo_glb_mago)
					print("ECLIPSE V279: Mago de Sombras | superficies moradas=", superficies_mago_sombra_v279)
				var animacion_reposo_v163 = _cambiar_animacion_mago_hielo_v163(mago, false)
				if es_mago_sombra_v223:
					call_deferred("_activar_animaciones_mago_sombra_v275", mago)
				print("ECLIPSE V275: GLB cargado para ", nombre, " | escala vertical +22% | animación reposo=", animacion_reposo_v163)
		else:
			push_warning("ECLIPSE V261: no se encontró el GLB del Mago de Hielo por ruta o alias. Se mostrará el mago morado de respaldo.")

	# V170: Fire Mage GLB de Vinish.dev. Comparte el rig de 17 huesos y clips Idle/Walk/Run.
	if es_mago_fuego_v170:
		var ruta_mago_fuego_v170 = _resolver_modelo_mago_fuego_v172()
		if not ruta_mago_fuego_v170.is_empty() and ResourceLoader.exists(ruta_mago_fuego_v170):
			modelo_glb_mago = _poner_glb_visual_v144(
				mago,
				ruta_mago_fuego_v170,
				"Modelo_Mago_Fuego_GLB_V170",
				Vector3(0, 0, 0),
				Vector3(1.65, 2.75, 1.65),
				0.0
			)
			if modelo_glb_mago != null:
				var escala_mago_fuego_v170 = modelo_glb_mago.scale
				escala_mago_fuego_v170.y *= 1.22
				modelo_glb_mago.scale = escala_mago_fuego_v170
				mago.set_meta("modelo_visual_mago_elemental_v170", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_elemental_v170", modelo_glb_mago.position)
				# También conserva las claves del controlador de hielo para reutilizarlo sin duplicar IA.
				mago.set_meta("modelo_visual_mago_hielo_v163", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_hielo_v163", modelo_glb_mago.position)
				var animacion_reposo_fuego_v170 = _cambiar_animacion_mago_hielo_v163(mago, false)
				print("ECLIPSE V170: Fire Mage GLB cargado | animación reposo=", animacion_reposo_fuego_v170)
		else:
			push_warning("ECLIPSE V172: no se pudo cargar el GLB del Mago de Fuego desde: " + ruta_mago_fuego_v170)

	if modelo_glb_mago == null and es_mago_fuego_v170:
		push_warning("ECLIPSE V172: el Mago de Fuego quedaría sin GLB. Revisá que el archivo esté en assets/models/magos y tenga un nombre con fuego o fire.")

	# V223: Mago de Sombras y Archimago usan un GLB humanoide real en vez de solo cajas.
	# Se prioriza un modelo específico si se incorpora después; Wizard.glb ya existe en el proyecto como respaldo.
	if modelo_glb_mago == null and es_archimago_v223:
		var alias_mago_v223: Array = ["archmage", "arch-mage", "grand-wizard", "high-wizard", "realistic-wizard", "wizard-realistic", "wizard-lord", "arcane-wizard", "wizard", "mage"] if es_archimago_v223 else ["shadow-mage", "shadow-wizard", "dark-wizard", "necromancer", "mage-19", "mage"]
		var ruta_mago_especial_v223 = ""
		# El Archimago prioriza el modelo nuevo guardado en assets/models/magos.
		if es_archimago_v223:
			ruta_mago_especial_v223 = _resolver_modelo_archimago_v284()
		elif es_mago_sombra_v223 and ResourceLoader.exists("res://assets/models/Wizard.glb"):
			ruta_mago_especial_v223 = "res://assets/models/Wizard.glb"
		else:
			ruta_mago_especial_v223 = _buscar_glb_por_alias_v196(alias_mago_v223, "magos")
		if ruta_mago_especial_v223.is_empty() and ResourceLoader.exists("res://assets/models/Wizard.glb"):
			ruta_mago_especial_v223 = "res://assets/models/Wizard.glb"
		if not ruta_mago_especial_v223.is_empty():
			var escala_mago_especial_v223 = Vector3(1.78, 3.10, 1.78) if es_archimago_v223 else Vector3(1.62, 2.80, 1.62)
			modelo_glb_mago = _poner_glb_visual_v144(
				mago, ruta_mago_especial_v223,
				"Modelo_Archimago_GLb_V223" if es_archimago_v223 else "Modelo_Mago_Sombras_GLb_V223",
				Vector3.ZERO, escala_mago_especial_v223, 0.0
			)
			if modelo_glb_mago != null:
				# El GLB del Archimago conserva sus materiales originales (túnica, piel, dorados y báculo).
				var superficies_tenidas_v223 = 0
				if es_mago_sombra_v223:
					superficies_tenidas_v223 = _aplicar_tinte_modelo_v223(modelo_glb_mago, Color(0.70, 0.48, 0.90, 1.0))
				mago.set_meta("modelo_visual_mago_elemental_v170", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_elemental_v170", modelo_glb_mago.position)
				mago.set_meta("modelo_visual_mago_hielo_v163", modelo_glb_mago)
				mago.set_meta("posicion_base_modelo_hielo_v163", modelo_glb_mago.position)
				var animacion_mago_especial_v223 = _cambiar_animacion_mago_hielo_v163(mago, false)
				if es_archimago_v223:
					call_deferred("_activar_animaciones_mago_sombra_v275", mago)
				print("ECLIPSE V223: GLB de ", nombre, " | ", ruta_mago_especial_v223, " | superficies teñidas=", superficies_tenidas_v223, " | animación idle=", animacion_mago_especial_v223)
		else:
			push_warning("ECLIPSE V223: no se encontró GLB compatible para " + nombre + ".")

	if modelo_glb_mago == null:
		if es_mago_sombra_v223:
			# V259: figura completa y luminosa si el GLB del Mago de Hielo no está disponible.
			_crear_visual_mago_sombra_v246(mago)
		else:
			# Respaldo procedural para los otros guardianes y si sus GLB no cargan.
			caja(mago, Vector3(0.9, 1.55, 0.65), Vector3(0, 0.95, 0), color, true)
			esfera(mago, Vector3(0, 1.95, -0.05), Vector3(0.62, 0.62, 0.62), Color("#c8a88e"))
			esfera(mago, Vector3(0, 2.02, -0.33), Vector3(0.48, 0.20, 0.16), Color("#241f33"))
			caja(mago, Vector3(0.12, 2.1, 0.12), Vector3(0.72, 1.0, 0), Color("#59452f"))
			esfera(mago, Vector3(0.72, 2.2, 0), Vector3(0.42, 0.42, 0.42), color)

	if es_mago_sombra_v223:
		# V253: el guardián usa el mismo GLB del Mago de Hielo, teñido de morado; sin segunda figura superpuesta.
		if modelo_glb_mago != null:
			for nodo_malla_mago_v246 in modelo_glb_mago.find_children("*", "MeshInstance3D", true, false):
				var malla_mago_v246 = nodo_malla_mago_v246 as MeshInstance3D
				if malla_mago_v246 != null:
					malla_mago_v246.visible = true
		# Marcador permanente para encontrar al guardián aunque el GLB sea oscuro.
		var nombre_mago_sombra_v245 = Label3D.new()
		nombre_mago_sombra_v245.name = "Nombre_Mago_Sombras_V245"
		nombre_mago_sombra_v245.text = "MAGO DE LAS SOMBRAS"
		nombre_mago_sombra_v245.position = Vector3(0, 4.65, 0)
		nombre_mago_sombra_v245.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		nombre_mago_sombra_v245.font_size = 22
		nombre_mago_sombra_v245.modulate = Color("#d7a8ff")
		mago.add_child(nombre_mago_sombra_v245)
		var luz_mago_sombra_v245 = OmniLight3D.new()
		luz_mago_sombra_v245.name = "Luz_Mago_Sombras_V245"
		luz_mago_sombra_v245.position = Vector3(0, 2.8, 0)
		luz_mago_sombra_v245.light_color = Color("#9d55df")
		luz_mago_sombra_v245.light_energy = 1.8
		luz_mago_sombra_v245.omni_range = 13.0
		mago.add_child(luz_mago_sombra_v245)

	if es_archimago_v223:
		var nombre_archimago_v282 = Label3D.new()
		nombre_archimago_v282.name = "Nombre_Archimago_V282"
		nombre_archimago_v282.text = "ARCHIMAGO ARCANO"
		nombre_archimago_v282.position = Vector3(0.0, 5.0, 0.0)
		nombre_archimago_v282.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		nombre_archimago_v282.font_size = 26
		nombre_archimago_v282.modulate = Color("#e0c5ff")
		mago.add_child(nombre_archimago_v282)
		var luz_archimago_v282 = OmniLight3D.new()
		luz_archimago_v282.name = "Aura_Archimago_V282"
		luz_archimago_v282.position = Vector3(0.0, 2.8, 0.0)
		luz_archimago_v282.light_color = Color("#9754df")
		luz_archimago_v282.light_energy = 2.1
		luz_archimago_v282.omni_range = 16.0
		mago.add_child(luz_archimago_v282)

	magos.append(mago)
	objetos_mapa.append(pos)
	if es_archimago_v223:
		call_deferred("_ajustar_nodo_sobre_isla_archimago_v288", mago, _desplazamiento_spawn_mago_archimago_v288())
	if es_mago_sombra_v223:
		mago.global_position.y = 0.55
		mago.velocity = Vector3.ZERO
		_forzar_visibilidad_mago_sombra_v250(mago)
		call_deferred("_ubicar_mago_sombra_entrada_v259", mago)
		print("ECLIPSE V275: Mago de Sombras con túnica morada y animaciones activadas | GLB cargado=", modelo_glb_mago != null)
	if es_mago_fuego_v170 and not _resolver_isla_fuego_flotante_v178().is_empty():
		call_deferred("_ajustar_nodo_a_isla_fuego_v178", mago, 0.05)


func _crear_mago_por_indice_v202(indice: int) -> void:
	match indice:
		0:
			crear_mago(Vector3(-830, 0.55, -900), "Mago de sombras", Color("#79589f"), 0)
		1:
			crear_mago(Vector3(878, 0, -878), "Mago de fuego", Color("#c66b45"), 1)
		2:
			crear_mago(Vector3(-922, 0, 922), "Mago de hielo", Color("#71b6d3"), 2)
		3:
			crear_mago(Vector3(900.0, float(get_meta("archimago_superficie_minima_v288", 150.0)) + 60.0, 900.0), "Archimago", Color("#a78be8"), 3)


func _cambiar_animacion_mago_hielo_v163(mago: Node3D, en_movimiento: bool) -> bool:
	if mago == null or not is_instance_valid(mago):
		return false
	var modelo = mago.get_meta("modelo_visual_mago_elemental_v170", mago.get_meta("modelo_visual_mago_hielo_v163", null)) as Node3D
	if modelo == null or not is_instance_valid(modelo):
		return false
	var patrones = ["run", "running", "walk", "walking", "locomotion", "move"] if en_movimiento else ["idle", "stand", "breath", "rest", "reposo"]
	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(modelo, reproductores)
	var encontro_clip = false
	for reproductor in reproductores:
		var clip_elegido = ""
		for patron in patrones:
			for clip in reproductor.get_animation_list():
				var nombre_clip = str(clip).to_lower()
				if patron in nombre_clip and not ("hit" in nombre_clip or "death" in nombre_clip):
					clip_elegido = str(clip)
					break
			if not clip_elegido.is_empty():
				break
		if not clip_elegido.is_empty():
			var animacion = reproductor.get_animation(clip_elegido)
			if animacion != null:
				animacion.loop_mode = Animation.LOOP_LINEAR
				if reproductor.current_animation != clip_elegido or not reproductor.is_playing():
					reproductor.play(clip_elegido, 0.14)
				encontro_clip = true
		else:
			# No deja un Run/Walk anterior reproduciéndose cuando el personaje se detiene.
			reproductor.stop()
	if encontro_clip:
		mago.set_meta("clip_animacion_mago_hielo_v163", "movimiento" if en_movimiento else "reposo")
	return encontro_clip

func _activar_animaciones_mago_sombra_v275(mago: Node3D) -> void:
	# Espera a que el GLB y sus AnimationPlayer estén completamente dentro del árbol.
	await get_tree().process_frame
	if mago == null or not is_instance_valid(mago):
		return
	var modelo = mago.get_meta("modelo_visual_mago_elemental_v170", mago.get_meta("modelo_visual_mago_hielo_v163", null)) as Node3D
	if modelo == null or not is_instance_valid(modelo):
		return
	var reproductores_v275: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(modelo, reproductores_v275)
	var clips_iniciados_v275 = 0
	for reproductor_v275 in reproductores_v275:
		var clip_idle_v275 = ""
		for clip_v275 in reproductor_v275.get_animation_list():
			var nombre_clip_v275 = str(clip_v275).to_lower()
			if ("idle" in nombre_clip_v275 or "stand" in nombre_clip_v275 or "breath" in nombre_clip_v275 or "rest" in nombre_clip_v275 or "reposo" in nombre_clip_v275) and not ("hit" in nombre_clip_v275 or "death" in nombre_clip_v275):
				clip_idle_v275 = str(clip_v275)
				if nombre_clip_v275 == "idle" or nombre_clip_v275.ends_with("|idle"):
					break
		if not clip_idle_v275.is_empty():
			var animacion_v275 = reproductor_v275.get_animation(clip_idle_v275)
			if animacion_v275 != null:
				animacion_v275.loop_mode = Animation.LOOP_LINEAR
				reproductor_v275.play(clip_idle_v275, 0.18)
				clips_iniciados_v275 += 1
		else:
			reproductor_v275.stop()
	# El controlador cambia clips directamente en AnimationPlayer; un AnimationTree activo
	# podría mantener un estado Run aunque el cuerpo ya se haya detenido.
	for nodo_tree_v275 in modelo.find_children("*", "AnimationTree", true, false):
		var arbol_v275 = nodo_tree_v275 as AnimationTree
		if arbol_v275 != null:
			arbol_v275.active = false
	mago.set_meta("tiene_animacion_movimiento_mago_hielo_v163", false)
	mago.set_meta("estado_movimiento_mago_hielo_v163", false)
	print("ECLIPSE V275: animación de reposo iniciada para ", mago.name, " | reproductores=", reproductores_v275.size(), " | clips=", clips_iniciados_v275)
	if clips_iniciados_v275 == 0:
		push_warning("V275: el GLB de " + mago.name + " no expone clips AnimationPlayer; se mantiene la respiración visual de respaldo.")


func _actualizar_movimiento_mago_hielo_v163(mago: Node3D, delta: float, distancia: float) -> void:
	if mago == null or not is_instance_valid(mago) or jugador == null:
		return
	var hacia_jugador = jugador.global_position - mago.global_position
	hacia_jugador.y = 0.0
	var distancia_horizontal = hacia_jugador.length()
	var direccion_hacia = hacia_jugador.normalized() if distancia_horizontal > 0.001 else Vector3.FORWARD.rotated(Vector3.UP, mago.global_rotation.y)
	var direccion_lateral = Vector3(-direccion_hacia.z, 0.0, direccion_hacia.x)
	var lado = float(mago.get_meta("lado_orbita_mago_hielo_v163", 1.0))
	var direccion_movimiento = Vector3.ZERO
	var velocidad = 0.0
	var es_archimago_v284 = str(mago.get_meta("rango_mago_v223", "")) == "archimago"

	# El Archimago usa exactamente los mismos rangos, retroceso, órbita y persecución
	# que los magos elementales. Solo se añade un límite para que no salga de su isla.
	if distancia_horizontal < 2.3:
		direccion_movimiento = (-direccion_hacia * 0.88 + direccion_lateral * lado * 0.48).normalized()
		velocidad = 6.2
	elif distancia_horizontal < 6.2:
		direccion_movimiento = (-direccion_hacia * 0.78 + direccion_lateral * lado * 0.62).normalized()
		velocidad = 4.8
	elif distancia_horizontal < 10.5:
		direccion_movimiento = (-direccion_hacia * 0.12 + direccion_lateral * lado * 0.99).normalized()
		velocidad = 2.8
	else:
		direccion_movimiento = direccion_hacia
		velocidad = 4.1

	if es_archimago_v284:
		var centro_isla_archimago_v288: Vector3 = mago.get_meta("centro_isla_mago_v283", Vector3(900.0, 0.0, 900.0))
		var radio_caminable_archimago_v288 = float(get_meta("archimago_radio_caminable_v288", 190.0))
		var radial_archimago_v288 = mago.global_position - centro_isla_archimago_v288
		radial_archimago_v288.y = 0.0
		var distancia_borde_archimago_v288 = radial_archimago_v288.length()
		var limite_movimiento_archimago_v288 = radio_caminable_archimago_v288 * 0.78
		if distancia_borde_archimago_v288 > limite_movimiento_archimago_v288:
			var direccion_regreso_archimago_v288 = -radial_archimago_v288.normalized()
			var peso_regreso_archimago_v288 = clampf((distancia_borde_archimago_v288 - limite_movimiento_archimago_v288) / 24.0, 0.0, 1.0)
			direccion_movimiento = direccion_movimiento.lerp(direccion_regreso_archimago_v288, peso_regreso_archimago_v288).normalized()
			if distancia_borde_archimago_v288 > limite_movimiento_archimago_v288 + 24.0:
				direccion_movimiento = direccion_regreso_archimago_v288
				velocidad = maxf(velocidad, 4.5)

	# V294: el Archimago comprueba el suelo antes de avanzar.
	# No basta con limitar el radio: el borde del GLB puede ser irregular.
	if es_archimago_v284 and velocidad > 0.0 and direccion_movimiento.length_squared() > 0.001:
		var paso_seguro_v294: Vector3 = direccion_movimiento * (velocidad * delta + 1.6)
		var punto_actual_v294: Vector3 = mago.global_position
		var punto_siguiente_v294: Vector3 = punto_actual_v294 + paso_seguro_v294
		var lateral_v294: Vector3 = Vector3(-direccion_movimiento.z, 0.0, direccion_movimiento.x) * 0.8
		var suelo_actual_v294 = _buscar_superficie_glb_archimago_v288(punto_actual_v294, 0.0)
		var suelo_siguiente_v294 = _buscar_superficie_glb_archimago_v288(punto_siguiente_v294, 0.0)
		var suelo_izq_v294 = _buscar_superficie_glb_archimago_v288(punto_siguiente_v294 + lateral_v294, 0.0)
		var suelo_der_v294 = _buscar_superficie_glb_archimago_v288(punto_siguiente_v294 - lateral_v294, 0.0)
		var seguro_v294 = not suelo_actual_v294.is_empty() and not suelo_siguiente_v294.is_empty() and not suelo_izq_v294.is_empty() and not suelo_der_v294.is_empty()
		if seguro_v294:
			var piso_actual_v294: Vector3 = suelo_actual_v294["position"]
			var piso_siguiente_v294: Vector3 = suelo_siguiente_v294["position"]
			seguro_v294 = absf(piso_siguiente_v294.y - piso_actual_v294.y) < 1.0
		if not seguro_v294:
			direccion_movimiento = Vector3.ZERO
			velocidad = 0.0
			mago.set_meta("lado_orbita_mago_hielo_v163", -lado)

	var cuerpo_mago_v281 = mago as CharacterBody3D
	var velocidad_real_v281 = Vector3.ZERO
	if cuerpo_mago_v281 != null:
		cuerpo_mago_v281.velocity.x = direccion_movimiento.x * velocidad
		cuerpo_mago_v281.velocity.z = direccion_movimiento.z * velocidad
		if not cuerpo_mago_v281.is_on_floor():
			cuerpo_mago_v281.velocity.y -= 9.8 * delta
		else:
			cuerpo_mago_v281.velocity.y = 0.0
		cuerpo_mago_v281.move_and_slide()
		velocidad_real_v281 = cuerpo_mago_v281.get_real_velocity()
		velocidad_real_v281.y = 0.0
		mago.rotation.y = 0.0

		# Si una pared o el jugador lo bloquean, invierte el sentido de órbita para destrabarse.
		var posicion_anterior_v281: Vector3 = mago.get_meta("ultima_posicion_movimiento_mago_v281", mago.global_position)
		var avance_real_v281 = mago.global_position.distance_to(posicion_anterior_v281)
		var reloj_atrapado_v281 = float(mago.get_meta("reloj_atrapado_mago_v281", 0.0))
		if velocidad > 0.0 and avance_real_v281 < 0.012:
			reloj_atrapado_v281 += delta
			if reloj_atrapado_v281 >= 0.48:
				lado *= -1.0
				mago.set_meta("lado_orbita_mago_hielo_v163", lado)
				reloj_atrapado_v281 = 0.0
		else:
			reloj_atrapado_v281 = 0.0
		mago.set_meta("reloj_atrapado_mago_v281", reloj_atrapado_v281)
		mago.set_meta("ultima_posicion_movimiento_mago_v281", mago.global_position)

	var modelo = mago.get_meta("modelo_visual_mago_elemental_v170", mago.get_meta("modelo_visual_mago_hielo_v163", null)) as Node3D
	if modelo != null and is_instance_valid(modelo) and direccion_hacia.length_squared() > 0.001:
		var yaw_visual_objetivo = atan2(-direccion_hacia.x, -direccion_hacia.z) + PI
		modelo.global_rotation.y = lerp_angle(modelo.global_rotation.y, yaw_visual_objetivo, clampf(delta * 7.0, 0.0, 1.0))

	# Los AnimationPlayer y el estado Idle/Run son los mismos para los cuatro guardianes.
	var reloj_lanzamiento_animacion_v281 = maxf(0.0, float(mago.get_meta("reloj_animacion_lanzamiento_v281", 0.0)) - delta)
	mago.set_meta("reloj_animacion_lanzamiento_v281", reloj_lanzamiento_animacion_v281)
	var estado_movimiento = velocidad_real_v281.length() > 0.35
	var estado_anterior = bool(mago.get_meta("estado_movimiento_mago_hielo_v163", false))
	if reloj_lanzamiento_animacion_v281 <= 0.0 and estado_movimiento != estado_anterior:
		var tiene_clip = _cambiar_animacion_mago_hielo_v163(mago, estado_movimiento)
		mago.set_meta("tiene_animacion_movimiento_mago_hielo_v163", tiene_clip)
		mago.set_meta("estado_movimiento_mago_hielo_v163", estado_movimiento)

	if modelo != null and is_instance_valid(modelo) and not bool(mago.get_meta("tiene_animacion_movimiento_mago_hielo_v163", false)) and reloj_lanzamiento_animacion_v281 <= 0.0:
		var base: Vector3 = mago.get_meta("posicion_base_modelo_elemental_v170", mago.get_meta("posicion_base_modelo_hielo_v163", modelo.position))
		var fase = float(Time.get_ticks_msec()) * 0.012
		if estado_movimiento:
			modelo.position = base + Vector3(0.0, absf(sin(fase)) * 0.065, 0.0)
			modelo.rotation.z = sin(fase * 0.5) * 0.025
		else:
			modelo.position = base + Vector3(0.0, sin(fase * 0.42) * 0.025, 0.0)
			modelo.rotation.z = sin(fase * 0.32) * 0.012


func _restaurar_animacion_mago_lanzamiento_v281(mago: Node3D) -> void:
	if mago == null or not is_instance_valid(mago):
		return
	mago.set_meta("reloj_animacion_lanzamiento_v281", 0.0)
	var cuerpo_v281 = mago as CharacterBody3D
	var moviendose_v281 = cuerpo_v281 != null and Vector2(cuerpo_v281.get_real_velocity().x, cuerpo_v281.get_real_velocity().z).length() > 0.35
	var tiene_clip_v281 = _cambiar_animacion_mago_hielo_v163(mago, moviendose_v281)
	mago.set_meta("tiene_animacion_movimiento_mago_hielo_v163", tiene_clip_v281)
	mago.set_meta("estado_movimiento_mago_hielo_v163", moviendose_v281)


func _animar_lanzamiento_mago_v281(mago: Node3D) -> void:
	if mago == null or not is_instance_valid(mago):
		return
	var modelo_v281 = mago.get_meta("modelo_visual_mago_elemental_v170", mago.get_meta("modelo_visual_mago_hielo_v163", null)) as Node3D
	if modelo_v281 == null or not is_instance_valid(modelo_v281):
		return
	var reproductores_v281: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(modelo_v281, reproductores_v281)
	for reproductor_v281 in reproductores_v281:
		for clip_v281 in reproductor_v281.get_animation_list():
			var nombre_clip_v281 = str(clip_v281).to_lower()
			if ("cast" in nombre_clip_v281 or "spell" in nombre_clip_v281 or "magic" in nombre_clip_v281 or "attack" in nombre_clip_v281 or "shoot" in nombre_clip_v281 or "throw" in nombre_clip_v281) and not ("death" in nombre_clip_v281 or "hit" in nombre_clip_v281):
				var animacion_v281 = reproductor_v281.get_animation(clip_v281)
				if animacion_v281 == null:
					continue
				animacion_v281.loop_mode = Animation.LOOP_NONE
				reproductor_v281.play(clip_v281, 0.10)
				var duracion_v281 = clampf(animacion_v281.length, 0.35, 1.35)
				mago.set_meta("reloj_animacion_lanzamiento_v281", duracion_v281)
				var restaurar_v281 = create_tween()
				restaurar_v281.tween_interval(duracion_v281)
				restaurar_v281.tween_callback(_restaurar_animacion_mago_lanzamiento_v281.bind(mago))
				return

func crear_proyectil_magico(mago: Node3D):
	reproducir_sonido("sonido_magia", -9.0)
	_animar_lanzamiento_mago_v281(mago)
	var elemento_magico_v170 = str(mago.get_meta("elemento_magico_v159", ""))
	var es_hielo_v163 = elemento_magico_v170 == "hielo"
	var es_fuego_v170 = elemento_magico_v170 == "fuego"
	var es_sombra_v281 = elemento_magico_v170 == "sombras"
	var es_archimago_v282 = str(mago.get_meta("rango_mago_v223", "")) == "archimago"
	var proyectil = Node3D.new()
	proyectil.name = "Proyectil_Hielo_V163" if es_hielo_v163 else ("Proyectil_Fuego_V170" if es_fuego_v170 else ("Proyectil_Sombras_V281" if es_sombra_v281 else ("Proyectil_Archimago_V282" if es_archimago_v282 else "ProyectilArcano")))
	add_child(proyectil)
	proyectil.global_position = mago.global_position + Vector3(0, 2.35 if (es_hielo_v163 or es_fuego_v170) else 2.0, 0)
	var color = Color("#74d9ff") if es_hielo_v163 else (Color("#ff6424") if es_fuego_v170 else (Color("#b45cff") if es_sombra_v281 else (Color("#9d64ed") if es_archimago_v282 else Color("#a78be8"))))
	var tamano_orbe = Vector3(0.58, 0.58, 0.58) if es_fuego_v170 else (Vector3(0.54, 0.54, 0.54) if es_hielo_v163 else (Vector3(0.56, 0.56, 0.56) if es_sombra_v281 else (Vector3(0.78, 0.78, 0.78) if es_archimago_v282 else Vector3(0.48, 0.48, 0.48))))
	esfera(proyectil, Vector3.ZERO, tamano_orbe, color)
	if es_archimago_v282:
		var nucleo_orbe_archimago_v282: MeshInstance3D = esfera(proyectil, Vector3.ZERO, Vector3(0.38, 0.38, 0.38), Color("#edddff")) as MeshInstance3D
		var material_nucleo_archimago_v282 = StandardMaterial3D.new()
		material_nucleo_archimago_v282.albedo_color = Color("#edddff")
		material_nucleo_archimago_v282.emission_enabled = true
		material_nucleo_archimago_v282.emission = Color("#bd86ff")
		material_nucleo_archimago_v282.emission_energy_multiplier = 2.8
		material_nucleo_archimago_v282.roughness = 0.28
		nucleo_orbe_archimago_v282.material_override = material_nucleo_archimago_v282
	if es_fuego_v170:
		# Bola de fuego con exterior rojizo y núcleo amarillo incandescente.
		esfera(proyectil, Vector3.ZERO, Vector3(0.43, 0.43, 0.43), Color("#ff9a28"))
		var nucleo_orbe_fuego_v170: MeshInstance3D = esfera(proyectil, Vector3.ZERO, Vector3(0.23, 0.23, 0.23), Color("#fff0a5")) as MeshInstance3D
		var material_nucleo_fuego_v170 = StandardMaterial3D.new()
		material_nucleo_fuego_v170.albedo_color = Color("#fff0a5")
		material_nucleo_fuego_v170.emission_enabled = true
		material_nucleo_fuego_v170.emission = Color("#ffb23c")
		material_nucleo_fuego_v170.emission_energy_multiplier = 2.2
		material_nucleo_fuego_v170.roughness = 0.3
		nucleo_orbe_fuego_v170.material_override = material_nucleo_fuego_v170
	var luz_orbe = OmniLight3D.new()
	luz_orbe.light_color = color
	luz_orbe.light_energy = 2.8 if es_archimago_v282 else (2.5 if es_fuego_v170 else (1.8 if es_hielo_v163 else 1.5))
	luz_orbe.omni_range = 7.0 if es_archimago_v282 else (5.0 if es_fuego_v170 else (4.5 if es_hielo_v163 else 4.0))
	proyectil.add_child(luz_orbe)
	var destino = jugador.global_position + Vector3(0, 0.35, 0)
	var danio = float(mago.get_meta("danio_magico", 10))
	var tween = create_tween()
	tween.tween_property(proyectil, "global_position", destino, 0.66 if es_archimago_v282 else (0.68 if es_fuego_v170 else (0.52 if es_hielo_v163 else (0.62 if es_sombra_v281 else 0.9))))
	tween.tween_callback(resolver_proyectil_magico.bind(proyectil, destino, danio))


func resolver_proyectil_magico(proyectil: Node3D, destino: Vector3, danio: float):
	if is_instance_valid(proyectil):
		proyectil.queue_free()
	if jugador == null or muriendo or reapareciendo or tiempo_proteccion_reaparicion > 0.0:
		return
	if jugador.global_position.distance_to(destino) <= 3.0:
		if amuleto_proteccion:
			danio *= 0.65
		vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio))
		mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio))
		reproducir_sonido("sonido_danio", -7.0)
		mostrar_aviso("¡Un mago te alcanzó con magia! -%d vida" % int(_reducir_danio_por_armadura_v203(danio)))
		if vida <= 0.0:
			iniciar_muerte()


func actualizar_magia(delta: float):
	if jugador == null or barco_montado or dragon_montado or en_cueva or nadando:
		return
	for mago in magos:
		if not is_instance_valid(mago):
			continue
		var elemento_magico_v281 = str(mago.get_meta("elemento_magico_v159", ""))
		var es_hielo_v281 = elemento_magico_v281 == "hielo"
		var es_fuego_v281 = elemento_magico_v281 == "fuego"
		var es_sombra_v281 = elemento_magico_v281 == "sombras"
		var es_archimago_v282 = str(mago.get_meta("rango_mago_v223", "")) == "archimago"
		var vector_jugador_v281 = jugador.global_position - mago.global_position
		vector_jugador_v281.y = 0.0
		var distancia_horizontal_v281 = vector_jugador_v281.length()
		# La IA se actualiza también a distancia corta: retrocede, orbita y persigue.
		if es_hielo_v281 or es_fuego_v281 or es_sombra_v281 or es_archimago_v282:
			if distancia_horizontal_v281 < 90.0:
				_actualizar_movimiento_mago_hielo_v163(mago, delta, distancia_horizontal_v281)
		var reloj_v281 = maxf(0.0, float(mago.get_meta("reloj_lanzamiento", 0.0)) - delta)
		var alcance_v281 = 50.0 if es_archimago_v282 else (48.0 if (es_hielo_v281 or es_fuego_v281) else 36.0)
		# Los orbes del Archimago también pueden impactar a quemarropa.
		if distancia_horizontal_v281 < alcance_v281 and reloj_v281 <= 0.0:
			crear_proyectil_magico(mago)
			reloj_v281 = 2.25 if es_archimago_v282 else (1.75 if es_hielo_v281 else (2.15 if es_fuego_v281 else 2.0))
		mago.set_meta("reloj_lanzamiento", reloj_v281)


# V185: busca GLB marinos descargados y guardados en assets/models/animals o assets/models/barcos.
func _resolver_modelo_marino_v185(tipo: String) -> String:
	var preferidos: Array[String] = []
	match tipo:
		"tiburon":
			preferidos = [
				"res://assets/models/animals/shark.glb",
				"res://assets/models/animals/tiburon.glb",
				"res://assets/models/shark.glb"
			]
		"pesca":
			preferidos = [
				"res://assets/models/barcos/low-poly-fishing-boat.glb",
				"res://assets/models/barcos/watercraft-boat-fishing-small.glb",
				"res://assets/models/barcos/watercraft-speedboat.glb"
			]
		"velero":
			preferidos = [
				"res://assets/models/barcos/low-poly-sailboat.glb",
				"res://assets/models/barcos/watercraft-sailboat.glb",
				"res://assets/models/barcos/watercraft-ship-small.glb"
			]
		"carguero":
			preferidos = [
				"res://assets/models/barcos/low-poly-cargo-ship.glb",
				"res://assets/models/barcos/watercraft-cargo-ship.glb",
				"res://assets/models/barcos/watercraft-ship-large.glb",
				"res://assets/models/barcos/watercraft-ocean-liner.glb"
			]
	for ruta_preferida in preferidos:
		if ResourceLoader.exists(ruta_preferida):
			return ruta_preferida

	var archivos_marinos: Array[String] = []
	_listar_glb_recursivos_v172("res://assets/models", archivos_marinos)
	_listar_glb_recursivos_v172("res://mods", archivos_marinos)
	archivos_marinos.sort()
	for ruta in archivos_marinos:
		var nombre = ruta.get_file().to_lower().replace("_", "-")
		if tipo == "tiburon" and ("shark" in nombre or "tiburon" in nombre):
			return ruta
		if tipo == "pesca" and ("low-poly-fishing-boat" in nombre or "fishing-boat" in nombre or "boat-fishing" in nombre or "fishing-small" in nombre or "speedboat" in nombre):
			return ruta
		if tipo == "velero" and ("low-poly-sailboat" in nombre or "sailboat" in nombre or "ship-small" in nombre):
			return ruta
		if tipo == "carguero" and ("low-poly-cargo-ship" in nombre or "cargo-ship" in nombre or "ship-large" in nombre or "ocean-liner" in nombre):
			return ruta
	return ""

func crear_barco_oceano_v185(pos: Vector3, tipo: String, indice: int, giro: float) -> void:
	var barco_marino = Node3D.new()
	barco_marino.name = "Barco_Oceano_V185_%02d" % indice
	barco_marino.position = pos
	barco_marino.rotation.y = giro
	barco_marino.set_meta("fase_barco_v185", float(indice) * 1.73)
	barco_marino.set_meta("altura_base_barco_v185", pos.y)
	add_child(barco_marino)

	var ruta_modelo_barco = _resolver_modelo_marino_v185(tipo)
	var modelo_cargado = false
	if not ruta_modelo_barco.is_empty():
		var tamano_objetivo = Vector3(12.0, 7.0, 25.0)
		if tipo == "pesca":
			tamano_objetivo = Vector3(6.0, 4.0, 10.0)
		elif tipo == "velero":
			tamano_objetivo = Vector3(8.0, 10.0, 14.0)
		var visual_barco = _poner_glb_visual_v144(
			barco_marino, ruta_modelo_barco, "Modelo_GLb_Barco_Oceano_V185",
			Vector3.ZERO, tamano_objetivo, 0.0
		)
		modelo_cargado = visual_barco != null
		if modelo_cargado:
			print("ECLIPSE V185: barco GLB cargado: ", ruta_modelo_barco)
	if not modelo_cargado:
		# Respaldo low-poly mientras se descargan los GLB del pack Kenney.
		var es_grande = tipo == "carguero"
		var largo = 19.0 if es_grande else (9.0 if tipo == "pesca" else 13.0)
		var ancho = 5.5 if es_grande else (2.7 if tipo == "pesca" else 3.8)
		caja(barco_marino, Vector3(ancho, 0.9, largo), Vector3(0, 0.05, 0), Color("#69482f"))
		caja(barco_marino, Vector3(ancho * 0.86, 0.18, largo * 0.82), Vector3(0, 0.58, 0), Color("#a77b4b"))
		if tipo == "velero":
			caja(barco_marino, Vector3(0.20, 9.0, 0.20), Vector3(0, 5.0, -1.0), Color("#60432e"))
			caja(barco_marino, Vector3(5.0, 3.6, 0.15), Vector3(0, 5.1, -0.9), Color("#e6dfc6"))
		else:
			caja(barco_marino, Vector3(ancho * 0.38, 2.6, largo * 0.30), Vector3(0, 1.8, -largo * 0.12), Color("#ddd4bd"))
	barcos_oceano_v185.append(barco_marino)
	objetos_mapa.append(pos)
	registrar_culling_visual(barco_marino, 1000.0)


func actualizar_barcos_oceano_v185() -> void:
	for barco in barcos_oceano_v185:
		if not is_instance_valid(barco):
			continue
		var fase = float(barco.get_meta("fase_barco_v185", 0.0)) + float(Time.get_ticks_msec()) * 0.00012
		var altura_base = float(barco.get_meta("altura_base_barco_v185", -0.24))
		barco.position.y = altura_base + sin(fase) * 0.055
		barco.rotation.z = sin(fase * 0.7) * 0.009


func crear_tiburon(pos: Vector3, indice: int):
	var tiburon = Node3D.new()
	tiburon.name = "Tiburon_%d" % indice
	tiburon.position = pos
	tiburon.set_meta("origen", pos)
	tiburon.set_meta("fase", randf_range(0.0, TAU))
	tiburon.set_meta("reloj_ataque", randf_range(0.2, 2.0))
	tiburon.set_meta("rumbo", Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized())
	add_child(tiburon)

	var ruta_tiburon_v185 = _resolver_modelo_marino_v185("tiburon")
	var modelo_tiburon_v185: Node3D = null
	if not ruta_tiburon_v185.is_empty():
		modelo_tiburon_v185 = _poner_glb_visual_v144(
			tiburon, ruta_tiburon_v185, "Modelo_Tiburon_GLb_V185",
			Vector3.ZERO, Vector3(2.8, 1.2, 5.2), 0.0
		)
	if modelo_tiburon_v185 != null:
		tiburon.set_meta("modelo_glb_tiburon_v185", modelo_tiburon_v185)
		print("ECLIPSE V185: tiburón GLB cargado: ", ruta_tiburon_v185)
	else:
		if not aviso_modelo_tiburon_v185:
			print("ECLIPSE V185: no se encontró shark.glb; se conserva el tiburón procedural hasta instalarlo.")
			aviso_modelo_tiburon_v185 = true
		var gris = Color("#697b84")
		esfera(tiburon, Vector3(0, 0, 0), Vector3(1.0, 0.48, 2.5), gris)
		esfera(tiburon, Vector3(0, -0.02, -1.0), Vector3(0.72, 0.36, 1.0), gris.lightened(0.12))
		var dorsal = caja(tiburon, Vector3(0.14, 0.72, 0.62), Vector3(0, 0.48, 0.1), gris.darkened(0.12))
		dorsal.rotation.z = -0.18
		var cola_izq = caja(tiburon, Vector3(0.12, 0.55, 0.95), Vector3(0, 0.0, 1.55), gris)
		cola_izq.rotation.x = -0.32
		var aleta_izq = caja(tiburon, Vector3(1.0, 0.10, 0.72), Vector3(-0.72, -0.12, 0.1), gris)
		var aleta_der = caja(tiburon, Vector3(1.0, 0.10, 0.72), Vector3(0.72, -0.12, 0.1), gris)
		aleta_izq.rotation.y = -0.20
		aleta_der.rotation.y = 0.20
		esfera(tiburon, Vector3(0, -0.08, -1.18), Vector3(0.13, 0.10, 0.12), Color("#20252a"))
	tiburones.append(tiburon)

func actualizar_tiburones(delta: float):
	var jugador_en_mar = nadando and esta_en_mar(jugador.global_position) and not barco_montado and not dragon_montado
	for tiburon in tiburones:
		if not is_instance_valid(tiburon):
			continue
		if tiburon.global_position.distance_squared_to(jugador.global_position) > 260.0 * 260.0 and not jugador_en_mar:
			continue
		var origen: Vector3 = tiburon.get_meta("origen", tiburon.global_position)
		var fase = float(tiburon.get_meta("fase", 0.0)) + delta * 0.8
		tiburon.set_meta("fase", fase)
		var distancia = Vector2(tiburon.global_position.x - jugador.global_position.x, tiburon.global_position.z - jugador.global_position.z).length()
		if jugador_en_mar and distancia < 48.0:
			var reloj = maxf(0.0, float(tiburon.get_meta("reloj_ataque", 0.0)) - delta)
			var direccion = jugador.global_position - tiburon.global_position
			direccion.y = 0.0
			if direccion.length() > 0.1:
				direccion = direccion.normalized()
				tiburon.global_position += direccion * 3.6 * delta
				tiburon.rotation.y = atan2(-direccion.x, -direccion.z)
			if distancia < 2.6:
				if reloj <= 0.0 and tiempo_proteccion_reaparicion <= 0.0:
					vida = maxf(0.0, vida - 11.0)
					mostrar_flash_danio(11.0)
					reproducir_sonido("sonido_danio", -6.0)
					reloj = 2.0
					mostrar_aviso("¡Un tiburón se acercó demasiado! -11 de vida. Volvé a la costa.")
					if vida <= 0.0:
						iniciar_muerte()
			tiburon.set_meta("reloj_ataque", reloj)
		else:
			var rumbo: Vector3 = tiburon.get_meta("rumbo", Vector3.FORWARD)
			if randf() < delta * 0.16:
				rumbo = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
			tiburon.set_meta("rumbo", rumbo)
			var patrulla = origen + Vector3(cos(fase) * 5.0, 0.0, sin(fase * 0.7) * 5.0)
			tiburon.global_position = tiburon.global_position.lerp(patrulla, delta * 0.45)
			if rumbo.length() > 0.1:
				tiburon.rotation.y = atan2(-rumbo.x, -rumbo.z)
		tiburon.global_position.y = -0.08 + sin(fase * 2.0) * 0.07
		# Movimiento leve de cola/cuerpo según el modelo disponible.
		var modelo_glb_tiburon_v185 = tiburon.get_meta("modelo_glb_tiburon_v185", null) as Node3D
		if modelo_glb_tiburon_v185 != null and is_instance_valid(modelo_glb_tiburon_v185):
			modelo_glb_tiburon_v185.rotation.y = sin(fase * 4.0) * 0.035
		else:
			var cola = tiburon.get_child(3) if tiburon.get_child_count() > 3 else null
			if cola is Node3D:
				cola.rotation.y = sin(fase * 4.0) * 0.16


func crear_naufragio(pos: Vector3, giro: float, indice: int):
	var naufragio = Node3D.new()
	naufragio.name = "Naufragio_%d" % indice
	naufragio.position = pos
	naufragio.rotation.y = giro
	add_child(naufragio)
	# Restos de un barco antiguo medio hundido, usados como punto de exploración.
	caja(naufragio, Vector3(3.8, 0.35, 8.0), Vector3(0, -0.12, 0), Color("#533c2d"))
	caja(naufragio, Vector3(0.35, 1.5, 5.5), Vector3(-1.65, 0.35, 0.2), Color("#765238"))
	caja(naufragio, Vector3(0.35, 1.2, 4.8), Vector3(1.55, 0.28, -0.5), Color("#765238"))
	var mastil = caja(naufragio, Vector3(0.18, 4.2, 0.18), Vector3(0, 1.8, -0.4), Color("#61442d"))
	mastil.rotation.z = 0.25
	caja(naufragio, Vector3(2.2, 1.1, 0.18), Vector3(0.6, 2.2, -0.4), Color("#6c5140"))
	var cofre_marino = StaticBody3D.new()
	cofre_marino.name = "Cofre_Naufragio"
	cofre_marino.position = Vector3(0.0, -0.18, 2.25)
	cofre_marino.set_meta("cofre", true)
	cofre_marino.set_meta("abierto", false)
	var botin = {"Perlas": 2 + indice, "Hierro": 3 + indice, "Monedas": 25 + indice * 15, "Pescado": 2}
	if indice == 2:
		botin["Cristal dracónico"] = 1
	cofre_marino.set_meta("botin", botin)
	naufragio.add_child(cofre_marino)
	if not _crear_visual_cofre_glb_v144(cofre_marino):
		caja(cofre_marino, Vector3(1.25, 0.75, 0.95), Vector3(0, 0.38, 0), Color("#80542f"), true)
		caja(cofre_marino, Vector3(1.3, 0.16, 1.0), Vector3(0, 0.84, 0), Color("#b88948"))
	var cartel = Label3D.new()
	cartel.text = "NAUFRAGIO"
	cartel.font_size = 26
	cartel.modulate = Color("#c8e3e7")
	cartel.position = Vector3(0, 1.5, 2.2)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	naufragio.add_child(cartel)
	objetos_mapa.append(pos)


func crear_rio(puntos: Array):
	# V110: la zona que activa natación coincide con el ancho del agua visible.
	var material_rio = crear_material_agua(Color("#10394d"), Color("#3f91a9"), 0.008)
	for i in range(puntos.size() - 1):
		var inicio = puntos[i]
		var fin = puntos[i + 1]
		var tramo = fin - inicio
		segmentos_rio.append({"inicio": inicio, "fin": fin, "ancho": 3.45})
		var agua = MeshInstance3D.new()
		var plano = PlaneMesh.new()
		plano.size = Vector2(1, 1)
		agua.mesh = plano
		agua.material_override = material_rio
		agua.position = (inicio + fin) * 0.5 + Vector3(0, 0.072, 0)
		agua.rotation.y = atan2(tramo.x, tramo.z)
		agua.scale = Vector3(7.0, 1.0, tramo.length() * 1.02)
		add_child(agua)
		objetos_mapa.append(agua.position)
	print("ECLIPSE V111: relieve de montaña con crestas múltiples; colisión generada desde la misma geometría.")


func crear_barco(pos: Vector3) -> StaticBody3D:
	var barco = StaticBody3D.new()
	barco.name = "Barco_Fabricado"
	barco.position = pos
	barco.set_meta("barco", true)
	barco.set_meta("estructura_persistente_v139", "Barco")
	add_child(barco)

	# V185: usa el GLB de barco pesquero si está instalado; si no, mantiene el barco original.
	var ruta_barco_fabricado_v185 = _resolver_modelo_marino_v185("pesca")
	var modelo_barco_fabricado_v185: Node3D = null
	if not ruta_barco_fabricado_v185.is_empty():
		modelo_barco_fabricado_v185 = _poner_glb_visual_v144(
			barco, ruta_barco_fabricado_v185, "Modelo_Barco_Fabricado_GLb_V185",
			Vector3.ZERO, Vector3(3.8, 2.6, 6.0), 0.0
		)
	if modelo_barco_fabricado_v185 == null:
		caja(barco, Vector3(2.3, 0.48, 4.8), Vector3(0, 0.0, 0), Color("#805633"))
		caja(barco, Vector3(1.85, 0.18, 3.9), Vector3(0, 0.30, 0), Color("#b58a55"))
		caja(barco, Vector3(2.0, 0.18, 0.18), Vector3(0, 0.28, -1.95), Color("#694629"))
		caja(barco, Vector3(1.8, 0.18, 0.18), Vector3(0, 0.28, 1.85), Color("#694629"))
		caja(barco, Vector3(0.16, 0.55, 0.16), Vector3(0, 0.62, 0.2), Color("#6d482b"))
		caja(barco, Vector3(0.9, 0.12, 0.75), Vector3(0, 0.62, 0.2), Color("#9a7247"))
		for lado in [-1.0, 1.0]:
			var remo = caja(barco, Vector3(0.10, 0.10, 2.4), Vector3(lado * 1.35, 0.18, 0.0), Color("#a77b4b"))
			remo.rotation.y = lado * -0.22

	var colision = CollisionShape3D.new()
	colision.name = "ColisionBarco"
	var forma = BoxShape3D.new()
	forma.size = Vector3(2.4, 0.8, 4.9)
	colision.shape = forma
	colision.position.y = 0.05
	barco.add_child(colision)
	return barco


func montar_barco(barco: StaticBody3D):
	if not is_instance_valid(barco) or barco_montado:
		return
	barco_actual = barco
	barco_montado = true
	var colision = barco.get_node_or_null("ColisionBarco") as CollisionShape3D
	if colision != null:
		colision.disabled = true
	barco.collision_layer = 0
	barco.collision_mask = 0
	jugador.global_position.y = 0.95
	jugador.velocity = Vector3.ZERO
	barco.global_position = jugador.global_position - Vector3(0, 1.10, 0)
	barco.rotation.y = jugador.rotation.y
	mostrar_aviso("A bordo | E para bajar | WASD para navegar")


func cerca_de_tierra(posicion: Vector3) -> bool:
	if absf(posicion.x) <= 478.0 and absf(posicion.z) <= 478.0:
		return true
	if has_meta("sombra_escalera_inicio_v259") and has_meta("sombra_escalera_fin_v259"):
		var inicio_escalera_v259: Vector3 = get_meta("sombra_escalera_inicio_v259")
		var fin_escalera_v259: Vector3 = get_meta("sombra_escalera_fin_v259")
		var distancia_escalera_v259 = distancia_a_segmento_2d(Vector2(posicion.x, posicion.z), Vector2(inicio_escalera_v259.x, inicio_escalera_v259.z), Vector2(fin_escalera_v259.x, fin_escalera_v259.z))
		if distancia_escalera_v259 <= float(get_meta("sombra_escalera_ancho_v259", 6.5)):
			return true
	for centro_isla in centros_islas:
		var distancia = Vector2(posicion.x - centro_isla.x, posicion.z - centro_isla.z).length()
		# Bajo la isla del Archimago hay agua; solo se considera tierra a la altura del suelo superior.
		if absf(centro_isla.x - 900.0) < 0.1 and absf(centro_isla.z - 900.0) < 0.1:
			var radio_archimago_desembarco_v291 = float(get_meta("archimago_radio_caminable_v288", 190.0)) * 0.72
			var altura_archimago_desembarco_v291 = float(get_meta("archimago_superficie_minima_v288", 150.0))
			if distancia <= radio_archimago_desembarco_v291 and posicion.y >= altura_archimago_desembarco_v291 - 3.0:
				return true
			continue
		var radio_desembarco_v253 = 38.0 if absf(centro_isla.x + 900.0) < 0.1 and absf(centro_isla.z + 900.0) < 0.1 else 73.0
		if distancia <= radio_desembarco_v253:
			return true
	return false


func desmontar_barco(forzado: bool = false):
	if not barco_montado:
		return
	var desembarco_en_agua = not cerca_de_tierra(jugador.global_position)
	if is_instance_valid(barco_actual):
		barco_actual.global_position = jugador.global_position - Vector3(0, 1.10, 0) + jugador.global_transform.basis.x * 2.0
		barco_actual.rotation.y = jugador.rotation.y
		barco_actual.global_position.y = -0.15
		barco_actual.collision_layer = 1
		barco_actual.collision_mask = 1
		var colision = barco_actual.get_node_or_null("ColisionBarco") as CollisionShape3D
		if colision != null:
			colision.disabled = false
	barco_montado = false
	barco_actual = null
	jugador.global_position.y = 0.95
	jugador.velocity = Vector3.ZERO
	nadando = false
	tiempo_ahogo = 0.0
	restaurar_colision_terreno()
	if desembarco_en_agua:
		mostrar_aviso("Saltaste al agua. WASD para nadar y SHIFT para acelerar.")
	else:
		mostrar_aviso("Desembarcaste")


func crear_oceano():
	var oceano = MeshInstance3D.new()
	var plano = PlaneMesh.new()
	plano.size = Vector2(3000, 3000)
	plano.subdivide_width = 72
	plano.subdivide_depth = 72
	oceano.mesh = plano
	if material_agua_oceano == null:
		material_agua_oceano = crear_material_agua(Color("#10465c"), Color("#3b91aa"), 0.30)
	oceano.material_override = material_agua_oceano
	oceano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	oceano.position = Vector3(0, -0.34, 0)
	add_child(oceano)


func crear_vegetacion_extendida_v99():
	# Hierba agrupada en 8 x 8 sectores: cubre el continente sin crear un nodo por brizna.
	var rng_hierba = RandomNumberGenerator.new()
	rng_hierba.seed = 990126
	var malla_hierba = obtener_malla_cobertura_bioma()

	for sx in range(8):
		for sz in range(8):
			var centro_x = -420.0 + float(sx) * 120.0
			var centro_z = -420.0 + float(sz) * 120.0
			var posiciones: Array[Vector3] = []
			var intentos = 0
			while posiciones.size() < 145 and intentos < 230:
				intentos += 1
				var local_x = rng_hierba.randf_range(-56.0, 56.0)
				var local_z = rng_hierba.randf_range(-56.0, 56.0)
				var mundo = Vector3(centro_x + local_x, 0.0, centro_z + local_z)
				if Vector2(mundo.x, mundo.z).length() < 15.0 or esta_en_lago_o_rio(mundo) or esta_cerca_de_montana_v102(mundo, 5.0):
					continue
				posiciones.append(Vector3(local_x, 0.025, local_z))

			var lote = MultiMesh.new()
			lote.transform_format = MultiMesh.TRANSFORM_3D
			lote.mesh = malla_hierba
			lote.instance_count = posiciones.size()
			for i in range(posiciones.size()):
				var escala = rng_hierba.randf_range(0.72, 1.42)
				var base = Basis(Vector3.UP, rng_hierba.randf_range(0.0, TAU)).scaled(Vector3.ONE * escala)
				lote.set_instance_transform(i, Transform3D(base, posiciones[i]))

			var tono = Color("#638644")
			if centro_x > 150.0 and centro_z > 150.0:
				tono = Color("#ad945d")
			elif centro_x > 150.0 and centro_z < -150.0:
				tono = Color("#91a9a2")
			elif centro_x < -150.0 and centro_z > 150.0:
				tono = Color("#4b6845")
			elif centro_x > 150.0 and absf(centro_z) <= 150.0:
				tono = Color("#a17a45")

			var cobertura = MultiMeshInstance3D.new()
			cobertura.name = "Hierba_Extendida_V100_%d_%d" % [sx, sz]
			cobertura.multimesh = lote
			cobertura.material_override = crear_material_cobertura_bioma(tono)
			cobertura.position = Vector3(centro_x, 0.0, centro_z)
			cobertura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cobertura.visibility_range_end = 205.0
			cobertura.visibility_range_end_margin = 24.0
			add_child(cobertura)
			registrar_culling_visual(cobertura, 230.0)

	# Árboles y arbustos en una cuadrícula amplia, con separación para evitar amontonamientos.
	var rng_arboles = RandomNumberGenerator.new()
	rng_arboles.seed = 990127
	for gx in range(5):
		for gz in range(5):
			var centro_x = -370.0 + float(gx) * 185.0
			var centro_z = -370.0 + float(gz) * 185.0
			var cerca_del_inicio = Vector2(centro_x, centro_z).length() < 125.0
			var arboles_objetivo = 4 if cerca_del_inicio else 8
			var arboles_creados = 0
			var intentos_arbol = 0
			while arboles_creados < arboles_objetivo and intentos_arbol < arboles_objetivo * 12:
				intentos_arbol += 1
				var punto = Vector3(centro_x + rng_arboles.randf_range(-68.0, 68.0), 0.0, centro_z + rng_arboles.randf_range(-68.0, 68.0))
				if Vector2(punto.x, punto.z).length() < 62.0 or esta_en_lago_o_rio(punto) or esta_cerca_de_montana_v102(punto, 9.0):
					continue
				var libre = true
				for existente in objetos_mapa:
					if Vector2(punto.x - existente.x, punto.z - existente.z).length() < 7.5:
						libre = false
						break
				if not libre:
					continue
				crear_arbol(punto, rng_arboles.randi_range(0, 5))
				arboles_creados += 1

			var arbustos_creados = 0
			var intentos_arbusto = 0
			while arbustos_creados < 6 and intentos_arbusto < 80:
				intentos_arbusto += 1
				var punto_arbusto = Vector3(centro_x + rng_arboles.randf_range(-72.0, 72.0), 0.0, centro_z + rng_arboles.randf_range(-72.0, 72.0))
				if Vector2(punto_arbusto.x, punto_arbusto.z).length() < 42.0 or esta_en_lago_o_rio(punto_arbusto) or esta_cerca_de_montana_v102(punto_arbusto, 5.0):
					continue
				var libre_arbusto = true
				for existente in objetos_mapa:
					if Vector2(punto_arbusto.x - existente.x, punto_arbusto.z - existente.z).length() < 3.2:
						libre_arbusto = false
						break
				if not libre_arbusto:
					continue
				crear_arbusto(punto_arbusto)
				arbustos_creados += 1

	print("ECLIPSE VEGETACION V100: cobertura amplia, árboles y arbustos repartidos")


# V178: detecta la isla completa descargada de MrEliptik dentro de mods/isla_fuego.
# Fuente del modelo: Floating Volcano Island, MrEliptik, Sketchfab.
# Licencia: Creative Commons Attribution 4.0 (CC BY 4.0).
func _es_isla_fuego_flotante_v178(ruta: String) -> bool:
	var archivo = ruta.get_file().get_basename().to_lower()
	var nombre = archivo.replace("_", " ").replace("-", " ")
	var compacto = nombre.replace(" ", "")
	# V180: el archivo que descargaste se llama exactamente floating_volcano.glb.
	# También se aceptan variantes con "island" o el identificador de Sketchfab.
	return (compacto == "floatingvolcano" or ("floating" in nombre and "volcano" in nombre and ("island" in nombre or "isla" in nombre)) or "b2aa6c4676ab4808856ef28aa6ed8933" in nombre)

func _resolver_isla_fuego_flotante_v178() -> String:
	# V180: prioriza la ruta y el nombre exactos del archivo descargado.
	var preferidos = [
		"res://mods/isla_fuego/floating_volcano.glb",
		"res://mods/isla_fuego/floating_volcano_island_main.glb",
		"res://assets/models/isla_fuego/floating_volcano.glb",
		"res://assets/models/isla_fuego/floating_volcano_island_main.glb"
	]
	for ruta_preferida in preferidos:
		if ResourceLoader.exists(ruta_preferida):
			return ruta_preferida
	var archivos: Array[String] = []
	var raices = [
		"res://mods/isla_fuego",
		"res://assets/models/isla_fuego",
		"res://mods/Isla de Fuego",
		"res://mods/Isla_de_Fuego",
		"res://mods/isla-de-fuego"
	]
	for raiz in raices:
		_listar_glb_recursivos_v172(raiz, archivos)
	archivos.sort()
	for ruta in archivos:
		if _es_isla_fuego_flotante_v178(ruta) and ResourceLoader.exists(ruta):
			return ruta
	return ""

func _crear_colisiones_isla_fuego_v178(raiz: Node3D) -> int:
	if raiz == null or not is_instance_valid(raiz):
		return 0
	var mallas: Array[MeshInstance3D] = []
	if raiz is MeshInstance3D:
		mallas.append(raiz as MeshInstance3D)
	for nodo in raiz.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla != null and not mallas.has(malla):
			mallas.append(malla)
	var creadas = 0
	for malla in mallas:
		# V181: Godot agrega sufijos únicos a los nodos GLB:
		# Base.001_bb6fe2, Base.001_83fe88, Base.001_927070.
		# Se reconoce el prefijo, no un nombre exacto.
		var nombre_malla = malla.name.to_lower().replace(" ", "")
		if not nombre_malla.begins_with("base.001"):
			continue
		if malla.mesh == null or malla.mesh.get_surface_count() <= 0:
			continue
		var hijos_antes = malla.get_child_count()
		malla.create_trimesh_collision()
		if malla.get_child_count() > hijos_antes:
			creadas += 1
			for hijo in malla.get_children():
				if hijo is StaticBody3D:
					hijo.name = "Colision_Terreno_Isla_Fuego_V181"
					hijo.set_meta("suelo_excavable", true)
					hijo.collision_layer = 1
					hijo.collision_mask = 1
			print("ECLIPSE V181: colisión creada para ", malla.name)
	if creadas == 0:
		push_warning("V181: no se pudieron crear colisiones en las mallas Base.001_* del GLB.")
	return creadas

func _ajustar_nodo_a_isla_fuego_v178(nodo: Node3D, altura_extra: float = 0.0) -> void:
	if nodo == null or not is_instance_valid(nodo):
		return
	# Espera a que Godot registre las colisiones del GLB en el mundo físico.
	await get_tree().physics_frame
	await get_tree().physics_frame
	if nodo == null or not is_instance_valid(nodo):
		return
	# V179: alcance ampliado para cubrir la isla flotante a su nueva escala.
	var origen = nodo.global_position + Vector3(0, 500, 0)
	var destino = nodo.global_position + Vector3(0, -600, 0)
	var consulta = PhysicsRayQueryParameters3D.create(origen, destino)
	consulta.collision_mask = 1
	if nodo is CollisionObject3D:
		consulta.exclude = [(nodo as CollisionObject3D).get_rid()]
	var resultado = get_world_3d().direct_space_state.intersect_ray(consulta)
	if resultado.is_empty() or not resultado.has("position"):
		push_warning("V178: no se pudo encontrar la superficie de la nueva Isla de Fuego para ubicar: " + nodo.name)
		return
	var punto_superficie: Vector3 = resultado["position"]
	nodo.global_position.y = punto_superficie.y + altura_extra
	if nodo is CharacterBody3D:
		(nodo as CharacterBody3D).velocity = Vector3.ZERO
	print("ECLIPSE V178: ", nodo.name, " colocado sobre la Isla de Fuego en Y=", nodo.global_position.y)


# V183: isla volcánica costera, asentada en el agua y accesible por una escalera.
# Del GLB se conserva el volcán; se ocultan el cono flotante Base.001 y las nubes inferiores.
func crear_isla_volcanica_costera_v183(pos: Vector3) -> void:
	# V187: la tapa visual queda separada de la roca para evitar z-fighting.
	# La roca baja hasta -17m, bajo la superficie del océano (-0.34m).
	var altura_superficie_v187 = 0.84
	var radio_superficie_v187 = 86.0
	var altura_roca_v187 = 18.0

	var cuerpo_isla_v187 = MeshInstance3D.new()
	cuerpo_isla_v187.name = "Roca_Submarina_Isla_Fuego_V187"
	var forma_cuerpo_v187 = CylinderMesh.new()
	forma_cuerpo_v187.top_radius = radio_superficie_v187
	forma_cuerpo_v187.bottom_radius = 99.0
	forma_cuerpo_v187.height = altura_roca_v187
	forma_cuerpo_v187.radial_segments = 48
	cuerpo_isla_v187.mesh = forma_cuerpo_v187
	var material_roca_v187 = StandardMaterial3D.new()
	material_roca_v187.albedo_color = Color("#383337")
	material_roca_v187.roughness = 1.0
	cuerpo_isla_v187.material_override = material_roca_v187
	# La tapa de la roca queda 6cm debajo del suelo visible: nunca coplanares.
	cuerpo_isla_v187.position = pos + Vector3(0, altura_superficie_v187 - 9.06, 0)
	cuerpo_isla_v187.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cuerpo_isla_v187)

	# Única superficie visual superior, sin una segunda tapa coplanar.
	var suelo_isla_v187 = MeshInstance3D.new()
	suelo_isla_v187.name = "Suelo_Isla_Fuego_V187"
	var forma_suelo_v187 = CylinderMesh.new()
	forma_suelo_v187.top_radius = radio_superficie_v187
	forma_suelo_v187.bottom_radius = radio_superficie_v187
	forma_suelo_v187.height = 0.16
	forma_suelo_v187.radial_segments = 64
	suelo_isla_v187.mesh = forma_suelo_v187
	var material_suelo_v187 = StandardMaterial3D.new()
	material_suelo_v187.albedo_color = Color("#665044")
	material_suelo_v187.roughness = 1.0
	suelo_isla_v187.material_override = material_suelo_v187
	# La tapa visible va de y=0.68 a y=0.84; la tapa rocosa inferior está en y=0.78.
	suelo_isla_v187.position = pos + Vector3(0, altura_superficie_v187 - 0.08, 0)
	add_child(suelo_isla_v187)

	# Un solo cilindro físico ocupa toda la roca, de la superficie hasta debajo del mar.
	var terreno_isla_v187 = StaticBody3D.new()
	terreno_isla_v187.name = "Colision_Roca_Completa_Isla_Fuego_V187"
	terreno_isla_v187.position = pos
	terreno_isla_v187.set_meta("suelo_excavable", true)
	terreno_isla_v187.collision_layer = 1
	terreno_isla_v187.collision_mask = 1
	terreno_isla_v187.set_meta("ef_no_desactivar_colision", true)
	add_child(terreno_isla_v187)
	var colision_roca_v187 = CollisionShape3D.new()
	colision_roca_v187.name = "Colision_Roca_Hasta_Fondo_V187"
	var forma_colision_roca_v187 = CylinderShape3D.new()
	forma_colision_roca_v187.radius = radio_superficie_v187
	forma_colision_roca_v187.height = altura_roca_v187
	colision_roca_v187.shape = forma_colision_roca_v187
	colision_roca_v187.position.y = altura_superficie_v187 - altura_roca_v187 * 0.5
	terreno_isla_v187.add_child(colision_roca_v187)

	# Escalera desde la superficie del mar hasta el borde de la isla.
	for i in range(8):
		var escalon_v187 = StaticBody3D.new()
		escalon_v187.name = "Escalon_Isla_Fuego_V187_%02d" % i
		escalon_v187.position = pos + Vector3(0, -0.22 + float(i) * 0.15, 101.0 - float(i) * 1.85)
		escalon_v187.collision_layer = 1
		escalon_v187.collision_mask = 1
		add_child(escalon_v187)
		var tono_escalon_v187 = Color("#62564e") if i % 2 == 0 else Color("#716056")
		caja(escalon_v187, Vector3(11.0, 0.30, 2.35), Vector3.ZERO, tono_escalon_v187, false)
		var colision_escalon_v187 = CollisionShape3D.new()
		var forma_escalon_v187 = BoxShape3D.new()
		forma_escalon_v187.size = Vector3(8.0, 0.30, 2.35)
		colision_escalon_v187.shape = forma_escalon_v187
		escalon_v187.add_child(colision_escalon_v187)

	# El volcán original se conserva; solamente se ocultan su cono flotante y nubes inferiores.
	var ruta_volcan_v187 = _resolver_isla_fuego_flotante_v178()
	var volcan_cargado_v187 = false
	if not ruta_volcan_v187.is_empty():
		var visual_volcan_v187 = _poner_glb_visual_v144(
			self, ruta_volcan_v187, "Volcan_Principal_Costero_V187",
			pos, Vector3(132, 105, 132), 0.0
		)
		if visual_volcan_v187 != null:
			var escala_volcan_v187 = visual_volcan_v187.scale.x
			visual_volcan_v187.position.y += altura_superficie_v187 - (2.54157 * escala_volcan_v187)
			var bases_ocultas_v187 = 0
			var nubes_ocultas_v187 = 0
			for nodo_volcan_v187 in visual_volcan_v187.find_children("*", "MeshInstance3D", true, false):
				var nombre_volcan_v187 = nodo_volcan_v187.name.to_lower().replace(" ", "")
				if nombre_volcan_v187.begins_with("base.001"):
					nodo_volcan_v187.visible = false
					bases_ocultas_v187 += 1
				elif nombre_volcan_v187.begins_with("clouds"):
					nodo_volcan_v187.visible = false
					nubes_ocultas_v187 += 1
			volcan_cargado_v187 = true
			print("ECLIPSE V187: volcán GLB costero | bases flotantes ocultas=", bases_ocultas_v187, " | nubes ocultas=", nubes_ocultas_v187)
	if not volcan_cargado_v187:
		var cono_respaldo_v187 = MeshInstance3D.new()
		cono_respaldo_v187.name = "Volcan_Respaldo_V187"
		var forma_cono_v187 = CylinderMesh.new()
		forma_cono_v187.top_radius = 2.5
		forma_cono_v187.bottom_radius = 20.0
		forma_cono_v187.height = 24.0
		forma_cono_v187.radial_segments = 16
		cono_respaldo_v187.mesh = forma_cono_v187
		var mat_cono_v187 = StandardMaterial3D.new()
		mat_cono_v187.albedo_color = Color("#302c2d")
		cono_respaldo_v187.material_override = mat_cono_v187
		cono_respaldo_v187.position = pos + Vector3(0, altura_superficie_v187 + 12.0, 0)
		add_child(cono_respaldo_v187)
		crear_zona_lava(pos + Vector3(0, altura_superficie_v187 + 24.05, 0), Vector2(5.0, 5.0))
		push_warning("V187: no se pudo cargar el GLB; se generó un volcán de respaldo.")

	centros_islas.append(pos)
	objetos_mapa.append(pos)
	# V187: el borde seguro termina exactamente en el borde físico de la isla.
	# Al salir de la roca, el jugador ya está sobre el océano y entra al nado.
	zonas_tierra_segura.append({"centro": pos, "radio": Vector2(86.0, 86.0), "radio_circular": 86.0, "circular": true})
	var cartel_v187 = Label3D.new()
	cartel_v187.text = "ISLA VOLCÁNICA\nVolcano Island · MrEliptik · CC BY 4.0"
	cartel_v187.position = pos + Vector3(0, 5.0, -43.0)
	cartel_v187.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_v187.font_size = 26
	cartel_v187.pixel_size = 0.009
	cartel_v187.modulate = Color("#fff0d5")
	add_child(cartel_v187)
	print("ECLIPSE V187: isla costera | roca bajo el océano hasta -17m | colisión completa | suelo separado sin z-fighting")

func crear_plataforma_inicio_isla_sombra_v242(pos_isla: Vector3) -> StaticBody3D:
	var punto_inicio_v242 = pos_isla + Vector3(-16.0, 0.34, -18.0)
	var altar_inicio_v242 = StaticBody3D.new()
	altar_inicio_v242.name = "Plataforma_Inicio_Isla_Sombras_V242"
	altar_inicio_v242.position = punto_inicio_v242
	altar_inicio_v242.collision_layer = 1
	altar_inicio_v242.collision_mask = 1
	add_child(altar_inicio_v242)

	var disco_inicio_v242 = MeshInstance3D.new()
	disco_inicio_v242.name = "Disco_Piedra_Inicio_V242"
	var forma_disco_inicio_v242 = CylinderMesh.new()
	forma_disco_inicio_v242.top_radius = 7.5
	forma_disco_inicio_v242.bottom_radius = 8.0
	forma_disco_inicio_v242.height = 0.50
	forma_disco_inicio_v242.radial_segments = 32
	disco_inicio_v242.mesh = forma_disco_inicio_v242
	var material_disco_inicio_v242 = StandardMaterial3D.new()
	material_disco_inicio_v242.albedo_color = Color("#393444")
	material_disco_inicio_v242.roughness = 0.96
	disco_inicio_v242.material_override = material_disco_inicio_v242
	disco_inicio_v242.position.y = 0.25
	altar_inicio_v242.add_child(disco_inicio_v242)

	var colision_inicio_v242 = CollisionShape3D.new()
	var forma_colision_inicio_v242 = CylinderShape3D.new()
	forma_colision_inicio_v242.radius = 7.5
	forma_colision_inicio_v242.height = 0.50
	colision_inicio_v242.shape = forma_colision_inicio_v242
	colision_inicio_v242.position.y = 0.25
	altar_inicio_v242.add_child(colision_inicio_v242)

	# Cuatro pequeñas piedras violeta hacen visible el lugar de llegada sin tapar el paso.
	for indice_piedra_inicio_v242 in range(4):
		var angulo_inicio_v242 = TAU * float(indice_piedra_inicio_v242) / 4.0
		esfera(
			altar_inicio_v242,
			Vector3(cos(angulo_inicio_v242) * 6.2, 0.55, sin(angulo_inicio_v242) * 6.2),
			Vector3(0.55, 0.62, 0.55),
			Color("#766091")
		)

	var cartel_inicio_v242 = Label3D.new()
	cartel_inicio_v242.text = "LLEGADA · ISLA DE LAS SOMBRAS"
	cartel_inicio_v242.position = Vector3(0.0, 2.0, -8.4)
	cartel_inicio_v242.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_inicio_v242.font_size = 22
	cartel_inicio_v242.modulate = Color("#d7c5ec")
	altar_inicio_v242.add_child(cartel_inicio_v242)
	return altar_inicio_v242


# V243: usa la isla completa del Crystal Palace; el cilindro provisional solo queda como respaldo.
func _crear_isla_sombra_glb_v243(pos: Vector3, nombre: String) -> bool:
	var ruta_isla_sombra_v243 = "res://assets/models/isla_sombra/crystal-palace-island.glb"
	if not ResourceLoader.exists(ruta_isla_sombra_v243):
		var glb_sombra_encontrados_v243: Array[String] = []
		_listar_glb_recursivos_v172("res://assets/models/isla_sombra", glb_sombra_encontrados_v243)
		for ruta_encontrada_v243 in glb_sombra_encontrados_v243:
			if ruta_encontrada_v243.get_file().to_lower() == "crystal-palace-island.glb":
				ruta_isla_sombra_v243 = ruta_encontrada_v243
				break
	if not ResourceLoader.exists(ruta_isla_sombra_v243):
		push_warning("V253: no se encontró crystal-palace-island.glb en res://assets/models/isla_sombra/. Se usará la isla costera de respaldo.")
		return false

	var visual_isla_sombra_v253 = _poner_glb_visual_v144(
		self,
		ruta_isla_sombra_v243,
		"Isla_Crystal_Palace_Sombras_V253",
		pos,
		Vector3(76.0, 116.0, 76.0),
		0.0
	)
	if visual_isla_sombra_v253 == null:
		push_warning("V253: se encontró crystal-palace-island.glb, pero no se pudo instanciar.")
		return false

	# V275: hunde 44m la parte inferior del GLB para bajar aún más la masa de la isla hacia el nivel del mar.
	# El modelo queda introducido en la base rocosa en lugar de apoyarse por encima de la islita.
	var altura_costa_sombra_v266 = 0.84
	# V288: ensancha Crystal Palace en X/Z, manteniendo su altura y su cota de costa.
	var escala_horizontal_sombra_v288 = visual_isla_sombra_v253.scale
	escala_horizontal_sombra_v288.x *= 1.65
	escala_horizontal_sombra_v288.z *= 1.65
	visual_isla_sombra_v253.scale = escala_horizontal_sombra_v288
	visual_isla_sombra_v253.position.y += altura_costa_sombra_v266 - 44.0
	var superficies_tenidas_sombra_v253 = _aplicar_tinte_isla_sombra_v245(visual_isla_sombra_v253)
	var mallas_piso_sombra_v279 = _reparar_piso_visual_isla_sombra_v279(visual_isla_sombra_v253)
	var colisiones_terreno_sombra_v253 = _crear_colisiones_terreno_isla_sombra_v253(visual_isla_sombra_v253)
	var cantidad_colisiones = colisiones_terreno_sombra_v253
	if cantidad_colisiones == 0:
		visual_isla_sombra_v253.queue_free()
		return false
	centros_islas.append(pos)
	objetos_mapa.append(pos)
	zonas_tierra_segura.append({"centro": pos, "radio": Vector2(64.0, 64.0), "radio_circular": 64.0, "circular": true})
	# Base rocosa submarina: la parte superior queda a nivel de costa y el anclaje desciende hasta unos 63m bajo el mar.
	var cuerpo_sombra_v266 = StaticBody3D.new()
	cuerpo_sombra_v266.name = "Roca_Costera_Completa_Isla_Sombras_V266"
	cuerpo_sombra_v266.position = pos
	cuerpo_sombra_v266.collision_layer = 5
	cuerpo_sombra_v266.collision_mask = 1
	cuerpo_sombra_v266.set_meta("suelo_excavable", true)
	cuerpo_sombra_v266.set_meta("ef_no_desactivar_colision", true)
	add_child(cuerpo_sombra_v266)
	var roca_sombra_v266 = MeshInstance3D.new()
	roca_sombra_v266.name = "Roca_Submarina_Sombras_V266"
	var forma_roca_sombra_v266 = CylinderMesh.new()
	forma_roca_sombra_v266.top_radius = 64.0
	forma_roca_sombra_v266.bottom_radius = 52.0
	forma_roca_sombra_v266.height = 64.0
	forma_roca_sombra_v266.radial_segments = 64
	roca_sombra_v266.mesh = forma_roca_sombra_v266
	var material_roca_sombra_v266 = StandardMaterial3D.new()
	material_roca_sombra_v266.albedo_color = Color("#302737")
	material_roca_sombra_v266.roughness = 1.0
	roca_sombra_v266.material_override = material_roca_sombra_v266
	# V279: el soporte termina 6cm por debajo del piso del GLB; evita dos tapas coplanares (z-fighting).
	roca_sombra_v266.position.y = altura_costa_sombra_v266 - 32.06
	# La roca queda enterrada bajo el piso y no debe proyectar facetas o rayas sobre él.
	roca_sombra_v266.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuerpo_sombra_v266.add_child(roca_sombra_v266)
	var colision_roca_sombra_v266 = CollisionShape3D.new()
	colision_roca_sombra_v266.name = "Colision_Roca_Hasta_Fondo_Sombras_V266"
	var forma_colision_roca_sombra_v266 = CylinderShape3D.new()
	forma_colision_roca_sombra_v266.radius = 64.0
	forma_colision_roca_sombra_v266.height = 64.0
	colision_roca_sombra_v266.shape = forma_colision_roca_sombra_v266
	colision_roca_sombra_v266.position.y = altura_costa_sombra_v266 - 32.0
	cuerpo_sombra_v266.add_child(colision_roca_sombra_v266)
	# Superficie plana de costa, pegada al GLB y con colisión para caminar sin caer entre triángulos.
	var colision_cima_sombra_v266 = CollisionShape3D.new()
	colision_cima_sombra_v266.name = "Colision_Superficie_Isla_Sombras_V266"
	var forma_cima_sombra_v266 = CylinderShape3D.new()
	forma_cima_sombra_v266.radius = 63.7
	forma_cima_sombra_v266.height = 0.18
	colision_cima_sombra_v266.shape = forma_cima_sombra_v266
	colision_cima_sombra_v266.position.y = altura_costa_sombra_v266 - 0.09
	cuerpo_sombra_v266.add_child(colision_cima_sombra_v266)
	# La plataforma inicial se asienta al mismo nivel que la costa del modelo.
	if get_node_or_null("Plataforma_Inicio_Isla_Sombras_V242") == null:
		crear_plataforma_inicio_isla_sombra_v242(pos)

	var cartel_sombra_v253 = Label3D.new()
	cartel_sombra_v253.name = "Cartel_Isla_Sombras_V253"
	cartel_sombra_v253.text = "ISLA DE LAS SOMBRAS"
	cartel_sombra_v253.position = pos + Vector3(0.0, 8.0, -48.0)
	cartel_sombra_v253.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_sombra_v253.font_size = 30
	cartel_sombra_v253.modulate = Color("#c9a4e8")
	add_child(cartel_sombra_v253)

	call_deferred("_crear_escalera_costa_sombra_v270", pos)
	print("ECLIPSE V279: Crystal Palace | colisiones GLB=", colisiones_terreno_sombra_v253, " | superficies violetas=", superficies_tenidas_sombra_v253, " | mallas de piso sin rayas de sombra=", mallas_piso_sombra_v279)
	return true


func _crear_colisiones_terreno_isla_sombra_v253(raiz_glb: Node3D) -> int:
	if raiz_glb == null or not is_instance_valid(raiz_glb):
		return 0
	var cuerpo_terreno_sombra_v253 = StaticBody3D.new()
	cuerpo_terreno_sombra_v253.name = "Colisiones_Terreno_Crystal_Palace_V253"
	cuerpo_terreno_sombra_v253.collision_layer = 4
	cuerpo_terreno_sombra_v253.collision_mask = 1
	cuerpo_terreno_sombra_v253.set_meta("terreno_glb_sombras_v270", true)
	cuerpo_terreno_sombra_v253.set_meta("ef_no_desactivar_colision", true)
	raiz_glb.add_child(cuerpo_terreno_sombra_v253)

	var mallas_sombra_v253: Array[MeshInstance3D] = []
	if raiz_glb is MeshInstance3D:
		mallas_sombra_v253.append(raiz_glb as MeshInstance3D)
	for nodo_sombra_v253 in raiz_glb.find_children("*", "MeshInstance3D", true, false):
		var malla_sombra_v253 = nodo_sombra_v253 as MeshInstance3D
		if malla_sombra_v253 != null and malla_sombra_v253.mesh != null and not mallas_sombra_v253.has(malla_sombra_v253):
			mallas_sombra_v253.append(malla_sombra_v253)

	var inversa_raiz_sombra_v253: Transform3D = raiz_glb.global_transform.affine_inverse()
	var creadas_sombra_v253 = 0
	var parches_piso_incluidos_v277 = 0
	for malla_sombra_v253 in mallas_sombra_v253:
		if malla_sombra_v253.mesh == null:
			continue
		malla_sombra_v253.force_update_transform()
		var transformacion_sombra_v253: Transform3D = inversa_raiz_sombra_v253 * malla_sombra_v253.global_transform
		var caja_sombra_v253: AABB = transformacion_sombra_v253 * malla_sombra_v253.get_aabb()
		var nombre_malla_suelo_v277 = malla_sombra_v253.name.to_lower()
		var es_nombre_suelo_v277 = false
		for palabra_suelo_v277 in ["floor", "ground", "terrain", "island", "platform", "bridge", "road", "path", "walkway", "tile", "shore", "coast", "base", "piso", "suelo", "camino"]:
			if palabra_suelo_v277 in nombre_malla_suelo_v277:
				es_nombre_suelo_v277 = true
				break
		var area_horizontal_v277 = caja_sombra_v253.size.x * caja_sombra_v253.size.z
		var malla_grande_v277 = caja_sombra_v253.size.x >= 1.5 and caja_sombra_v253.size.z >= 1.5 and area_horizontal_v277 >= 8.0
		# Incluye paneles de piso y piezas finas que antes se descartaban por medir menos de 1.5m.
		var parche_piso_fino_v279 = es_nombre_suelo_v277 and (
			caja_sombra_v253.size.x >= 0.28
			and caja_sombra_v253.size.z >= 0.28
			and area_horizontal_v277 >= 0.18
			and caja_sombra_v253.size.y <= 1.45
		)
		var suelo_nominal_v279 = es_nombre_suelo_v277 and caja_sombra_v253.size.x >= 0.15 and caja_sombra_v253.size.z >= 0.15
		if not malla_grande_v277 and not parche_piso_fino_v279 and not suelo_nominal_v279:
			continue
		var caras_sombra_v253 = malla_sombra_v253.mesh.get_faces()
		if caras_sombra_v253.size() < 3:
			continue
		var vertices_sombra_v253 = PackedVector3Array()
		for vertice_sombra_v253 in caras_sombra_v253:
			vertices_sombra_v253.append(transformacion_sombra_v253 * vertice_sombra_v253)
		var forma_sombra_v253 = ConcavePolygonShape3D.new()
		forma_sombra_v253.set_faces(vertices_sombra_v253)
		forma_sombra_v253.backface_collision = true
		var colision_sombra_v253 = CollisionShape3D.new()
		colision_sombra_v253.name = "Colision_Malla_Terreno_V253_%03d" % creadas_sombra_v253
		colision_sombra_v253.shape = forma_sombra_v253
		cuerpo_terreno_sombra_v253.add_child(colision_sombra_v253)
		creadas_sombra_v253 += 1
		if parche_piso_fino_v279 or suelo_nominal_v279:
			parches_piso_incluidos_v277 += 1

	if creadas_sombra_v253 == 0:
		cuerpo_terreno_sombra_v253.queue_free()
		push_warning("V277: el GLB no ofreció caras trianguladas; queda activo el soporte físico inferior.")
	else:
		print("ECLIPSE V279: colisiones de terreno generadas=", creadas_sombra_v253, " | piezas finas de piso incluidas=", parches_piso_incluidos_v277)
	return creadas_sombra_v253

func _alinear_isla_sombra_al_mar_v253(isla_glb: Node3D, pos_isla: Vector3) -> void:
	if not is_instance_valid(isla_glb):
		return
	await get_tree().physics_frame
	if is_instance_valid(isla_glb):
		_crear_escalera_costa_sombra_v270(pos_isla)


func _aplicar_tinte_isla_sombra_v245(raiz_isla: Node3D) -> int:
	if raiz_isla == null or not is_instance_valid(raiz_isla):
		return 0
	var mallas_isla_v245: Array[MeshInstance3D] = []
	if raiz_isla is MeshInstance3D:
		mallas_isla_v245.append(raiz_isla as MeshInstance3D)
	for nodo_isla_v245 in raiz_isla.find_children("*", "MeshInstance3D", true, false):
		var malla_isla_v245 = nodo_isla_v245 as MeshInstance3D
		if malla_isla_v245 != null and not mallas_isla_v245.has(malla_isla_v245):
			mallas_isla_v245.append(malla_isla_v245)
	var cantidad_tenida_v245 = 0
	for malla_isla_v245 in mallas_isla_v245:
		if malla_isla_v245.mesh == null:
			continue
		for superficie_isla_v245 in range(malla_isla_v245.mesh.get_surface_count()):
			var material_original_isla_v245 = malla_isla_v245.get_active_material(superficie_isla_v245)
			if material_original_isla_v245 is StandardMaterial3D:
				var material_sombra_isla_v245 = (material_original_isla_v245 as StandardMaterial3D).duplicate() as StandardMaterial3D
				var tono_original_isla_v245 = material_sombra_isla_v245.albedo_color
				# Desatura los azules claros y lleva también los brillos helados al violeta oscuro.
				material_sombra_isla_v245.albedo_color = Color(
					tono_original_isla_v245.r * 0.40,
					tono_original_isla_v245.g * 0.23,
					tono_original_isla_v245.b * 0.56,
					tono_original_isla_v245.a
				)
				material_sombra_isla_v245.roughness = maxf(material_sombra_isla_v245.roughness, 0.88)
				material_sombra_isla_v245.metallic = minf(material_sombra_isla_v245.metallic, 0.12)
				if material_sombra_isla_v245.emission_enabled:
					material_sombra_isla_v245.emission = Color("#53276f")
					material_sombra_isla_v245.emission_energy_multiplier = minf(material_sombra_isla_v245.emission_energy_multiplier, 0.65)
				malla_isla_v245.set_surface_override_material(superficie_isla_v245, material_sombra_isla_v245)
				cantidad_tenida_v245 += 1
	return cantidad_tenida_v245


func _crear_decoracion_isla_sombra_v245(pos_isla: Vector3) -> void:
	# Obeliscos de roca oscura, fragmentos de obsidiana y luz violeta: identidad visual de Sombras.
	var angulos_obeliscos_v245: Array[float] = [0.78, 2.35, 3.92, 5.48]
	for indice_obelisco_v245 in range(angulos_obeliscos_v245.size()):
		var angulo_obelisco_v245 = angulos_obeliscos_v245[indice_obelisco_v245]
		var altura_obelisco_v245 = 7.0 + float(indice_obelisco_v245 % 2) * 2.0
		var obelisco_v245 = MeshInstance3D.new()
		obelisco_v245.name = "Obelisco_Sombra_V245_%02d" % indice_obelisco_v245
		var malla_obelisco_v245 = CylinderMesh.new()
		malla_obelisco_v245.top_radius = 0.08
		malla_obelisco_v245.bottom_radius = 1.05
		malla_obelisco_v245.height = altura_obelisco_v245
		malla_obelisco_v245.radial_segments = 6
		obelisco_v245.mesh = malla_obelisco_v245
		var material_obelisco_v245 = StandardMaterial3D.new()
		material_obelisco_v245.albedo_color = Color("#21182b")
		material_obelisco_v245.roughness = 0.96
		obelisco_v245.material_override = material_obelisco_v245
		obelisco_v245.position = pos_isla + Vector3(cos(angulo_obelisco_v245) * 52.0, altura_obelisco_v245 * 0.5, sin(angulo_obelisco_v245) * 52.0)
		add_child(obelisco_v245)

		var cristal_obelisco_v245 = MeshInstance3D.new()
		cristal_obelisco_v245.name = "Cristal_Obelisco_Sombra_V245_%02d" % indice_obelisco_v245
		var malla_cristal_obelisco_v245 = SphereMesh.new()
		malla_cristal_obelisco_v245.radius = 0.52
		malla_cristal_obelisco_v245.height = 1.15
		cristal_obelisco_v245.mesh = malla_cristal_obelisco_v245
		var material_cristal_obelisco_v245 = StandardMaterial3D.new()
		material_cristal_obelisco_v245.albedo_color = Color("#67358d")
		material_cristal_obelisco_v245.emission_enabled = true
		material_cristal_obelisco_v245.emission = Color("#8d42c5")
		material_cristal_obelisco_v245.emission_energy_multiplier = 1.25
		cristal_obelisco_v245.material_override = material_cristal_obelisco_v245
		cristal_obelisco_v245.position = obelisco_v245.position + Vector3(0.0, altura_obelisco_v245 * 0.5 + 0.45, 0.0)
		add_child(cristal_obelisco_v245)
		var luz_obelisco_v245 = OmniLight3D.new()
		luz_obelisco_v245.position = cristal_obelisco_v245.position
		luz_obelisco_v245.light_color = Color("#8d42c5")
		luz_obelisco_v245.light_energy = 1.15
		luz_obelisco_v245.omni_range = 12.0
		add_child(luz_obelisco_v245)

	# Cristales bajos color púrpura, diferentes a los cristales helados originales.
	for indice_cristal_v245 in range(7):
		var angulo_cristal_v245 = TAU * float(indice_cristal_v245) / 7.0
		var cristal_bajo_v245 = MeshInstance3D.new()
		cristal_bajo_v245.name = "Fragmento_Obsidiana_Sombra_V245_%02d" % indice_cristal_v245
		var malla_baja_v245 = CylinderMesh.new()
		malla_baja_v245.top_radius = 0.03
		malla_baja_v245.bottom_radius = 0.55
		malla_baja_v245.height = 2.3
		malla_baja_v245.radial_segments = 5
		cristal_bajo_v245.mesh = malla_baja_v245
		var material_bajo_v245 = StandardMaterial3D.new()
		material_bajo_v245.albedo_color = Color("#382044")
		material_bajo_v245.emission_enabled = true
		material_bajo_v245.emission = Color("#51276e")
		material_bajo_v245.emission_energy_multiplier = 0.55
		cristal_bajo_v245.material_override = material_bajo_v245
		cristal_bajo_v245.position = pos_isla + Vector3(cos(angulo_cristal_v245) * 31.0, 1.15, sin(angulo_cristal_v245) * 31.0)
		add_child(cristal_bajo_v245)


func _alinear_respaldo_sombra_v262(pos: Vector3) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	_crear_escalera_costa_sombra_v270(pos)


func _suelo_sombra_v262(p: Vector3) -> Dictionary:
	var q = PhysicsRayQueryParameters3D.create(Vector3(p.x, 300.0, p.z), Vector3(p.x, -15.0, p.z))
	q.collision_mask = 4
	return get_world_3d().direct_space_state.intersect_ray(q)


func _buscar_superficie_caminable_glb_sombras_v270(pos_isla: Vector3) -> Dictionary:
	# Busca la primera zona alta y caminable del GLB. Ignora la roca cilíndrica que está debajo.
	var espacio_v270 = get_world_3d().direct_space_state
	var mejor_resultado_v270: Dictionary = {}
	var mejor_puntaje_v270 = INF
	var radios_v270: Array[float] = [36.0, 33.0, 30.0, 27.0, 24.0, 21.0, 18.0, 15.0, 12.0, 9.0, 6.0]
	for indice_angulo_v270 in range(32):
		var angulo_v270 = TAU * float(indice_angulo_v270) / 32.0
		var direccion_v270 = Vector3(cos(angulo_v270), 0.0, sin(angulo_v270))
		for radio_v270 in radios_v270:
			var punto_v270 = pos_isla + direccion_v270 * radio_v270
			var consulta_v270 = PhysicsRayQueryParameters3D.create(
				Vector3(punto_v270.x, 220.0, punto_v270.z),
				Vector3(punto_v270.x, -50.0, punto_v270.z)
			)
			consulta_v270.collision_mask = 4
			var impacto_v270 = espacio_v270.intersect_ray(consulta_v270)
			if impacto_v270.is_empty():
				continue
			var cuerpo_impacto_v270 = impacto_v270.get("collider") as Node
			if cuerpo_impacto_v270 == null or not bool(cuerpo_impacto_v270.get_meta("terreno_glb_sombras_v270", false)):
				continue
			var normal_v270: Vector3 = impacto_v270.get("normal")
			var superficie_v270: Vector3 = impacto_v270.get("position")
			if normal_v270.y < 0.58 or superficie_v270.y < 0.20 or superficie_v270.y > 80.0:
				continue
			# Prioriza la superficie más baja, favoreciendo ligeramente una entrada cerca del borde.
			var puntaje_v270 = superficie_v270.y + absf(radio_v270 - 28.0) * 0.055
			if puntaje_v270 < mejor_puntaje_v270:
				mejor_puntaje_v270 = puntaje_v270
				mejor_resultado_v270 = {
					"position": superficie_v270,
					"normal": normal_v270,
					"direction": direccion_v270,
					"radius": radio_v270
				}
	return mejor_resultado_v270


func _crear_escalera_costa_sombra_v270(pos_isla: Vector3) -> void:
	# La escalera nace en un muelle al nivel del mar y termina sobre una cara real del GLB.
	await get_tree().physics_frame
	await get_tree().physics_frame
	var anterior_v270 = get_node_or_null("Escalera_Costa_Isla_Sombras_V270")
	if anterior_v270 != null:
		anterior_v270.queue_free()
	var superficie_glb_v270 = _buscar_superficie_caminable_glb_sombras_v270(pos_isla)
	var punto_final_v270: Vector3
	var direccion_exterior_v270: Vector3
	var radio_final_v270: float
	if superficie_glb_v270.is_empty():
		# Respaldo solo si el GLB no aporta una cara transitable en el espacio físico.
		push_warning("V270: no se encontró suelo caminable en el GLB de Sombras; se conectará provisionalmente a la roca de soporte.")
		direccion_exterior_v270 = Vector3(0.0, 0.0, 1.0)
		punto_final_v270 = pos_isla + Vector3(0.0, 0.84, 37.0)
		radio_final_v270 = 37.0
	else:
		punto_final_v270 = superficie_glb_v270["position"]
		direccion_exterior_v270 = superficie_glb_v270["direction"]
		radio_final_v270 = float(superficie_glb_v270["radius"])
		print("ECLIPSE V270: superficie real del GLB encontrada | altura=", punto_final_v270.y, " | radio=", radio_final_v270)
	punto_final_v270.y += 0.08
	var altura_subida_v270 = maxf(0.0, punto_final_v270.y - 0.16)
	# Aleja más el muelle para dar recorrido a la subida y una escalera claramente más larga.
	var radio_inicio_v270 = maxf(90.0, radio_final_v270 + maxf(58.0, altura_subida_v270 * 1.55))
	var punto_inicio_v270 = pos_isla + direccion_exterior_v270 * radio_inicio_v270 + Vector3.UP * 0.16
	var delta_horizontal_v270 = Vector2(
		punto_final_v270.x - punto_inicio_v270.x,
		punto_final_v270.z - punto_inicio_v270.z
	)
	var distancia_horizontal_v270 = maxf(1.0, delta_horizontal_v270.length())
	var cantidad_peldanos_v270 = clampi(
		maxi(int(ceil(altura_subida_v270 / 0.28)), int(ceil(distancia_horizontal_v270 / 1.20))),
		24,
		420
	)
	var profundidad_peldano_v270 = maxf(1.0, distancia_horizontal_v270 / float(cantidad_peldanos_v270) * 1.48)
	var direccion_camino_v270 = Vector3(delta_horizontal_v270.x, 0.0, delta_horizontal_v270.y).normalized()
	var giro_peldanos_v270 = atan2(direccion_camino_v270.x, direccion_camino_v270.z)
	var raiz_v270 = Node3D.new()
	raiz_v270.name = "Escalera_Costa_Isla_Sombras_V270"
	raiz_v270.position = pos_isla
	add_child(raiz_v270)
	# Rampa continua invisible bajo los peldaños: permite subir aunque el controlador no pueda trepar escalones altos.
	var cuerpo_rampa_v270 = StaticBody3D.new()
	cuerpo_rampa_v270.name = "Rampa_Continua_Colision_Sombras_V270"
	cuerpo_rampa_v270.collision_layer = 1
	cuerpo_rampa_v270.collision_mask = 1
	cuerpo_rampa_v270.set_meta("ef_no_desactivar_colision", true)
	raiz_v270.add_child(cuerpo_rampa_v270)
	var lateral_rampa_v270 = Vector3(-direccion_camino_v270.z, 0.0, direccion_camino_v270.x) * 4.55
	var inicio_local_rampa_v270 = punto_inicio_v270 - pos_isla
	var fin_local_rampa_v270 = punto_final_v270 - pos_isla
	var grosor_rampa_v270 = Vector3.UP * -0.48
	var forma_rampa_v270 = ConvexPolygonShape3D.new()
	forma_rampa_v270.points = PackedVector3Array([
		inicio_local_rampa_v270 - lateral_rampa_v270,
		inicio_local_rampa_v270 + lateral_rampa_v270,
		fin_local_rampa_v270 - lateral_rampa_v270,
		fin_local_rampa_v270 + lateral_rampa_v270,
		inicio_local_rampa_v270 - lateral_rampa_v270 + grosor_rampa_v270,
		inicio_local_rampa_v270 + lateral_rampa_v270 + grosor_rampa_v270,
		fin_local_rampa_v270 - lateral_rampa_v270 + grosor_rampa_v270,
		fin_local_rampa_v270 + lateral_rampa_v270 + grosor_rampa_v270
	])
	var colision_rampa_v270 = CollisionShape3D.new()
	colision_rampa_v270.name = "Colision_Rampa_Continua_Sombras_V270"
	colision_rampa_v270.shape = forma_rampa_v270
	cuerpo_rampa_v270.add_child(colision_rampa_v270)
	for indice_peldano_v270 in range(cantidad_peldanos_v270):
		var t_v270 = float(indice_peldano_v270 + 1) / float(cantidad_peldanos_v270)
		var punto_peldano_v270 = punto_inicio_v270.lerp(punto_final_v270, t_v270)
		var peldaño_v270 = StaticBody3D.new()
		peldaño_v270.name = "Peldaño_GLb_Sombras_V270_%03d" % indice_peldano_v270
		peldaño_v270.position = (punto_peldano_v270 - pos_isla) + Vector3.UP * -0.19
		peldaño_v270.rotation.y = giro_peldanos_v270
		peldaño_v270.collision_layer = 1
		peldaño_v270.collision_mask = 1
		peldaño_v270.set_meta("ef_no_desactivar_colision", true)
		raiz_v270.add_child(peldaño_v270)
		caja(
			peldaño_v270,
			Vector3(9.0, 0.38, profundidad_peldano_v270),
			Vector3.ZERO,
			Color("#49394f") if indice_peldano_v270 % 2 == 0 else Color("#382b40"),
			false
		)
		var colision_peldano_v270 = CollisionShape3D.new()
		var forma_peldano_v270 = BoxShape3D.new()
		forma_peldano_v270.size = Vector3(9.0, 0.38, profundidad_peldano_v270)
		colision_peldano_v270.shape = forma_peldano_v270
		peldaño_v270.add_child(colision_peldano_v270)
	# Muelle de desembarco al nivel del mar, conectado con el primer peldaño.
	var muelle_v270 = StaticBody3D.new()
	muelle_v270.name = "Muelle_Desembarco_Sombras_V270"
	muelle_v270.position = punto_inicio_v270 - pos_isla + Vector3(0.0, -0.19, 0.0)
	muelle_v270.rotation.y = giro_peldanos_v270
	muelle_v270.collision_layer = 1
	muelle_v270.collision_mask = 1
	muelle_v270.set_meta("ef_no_desactivar_colision", true)
	raiz_v270.add_child(muelle_v270)
	caja(muelle_v270, Vector3(12.0, 0.38, 7.0), Vector3.ZERO, Color("#393444"), true)
	# La ruta completa queda marcada como suelo seco, incluso sobre el agua.
	set_meta("sombra_escalera_inicio_v259", punto_inicio_v270)
	set_meta("sombra_escalera_fin_v259", punto_final_v270)
	set_meta("sombra_escalera_ancho_v259", 6.5)
	set_meta("sombra_costa_punto_v259", punto_final_v270)
	set_meta("sombra_costa_direccion_v259", direccion_exterior_v270)
	set_meta("sombra_costa_altura_v259", punto_final_v270.y)
	call_deferred("_ubicar_mago_sombra_entrada_v259")
	print("ECLIPSE V270: escalera desde el mar hasta el GLB de Sombras | escalones=", cantidad_peldanos_v270, " | altura destino=", punto_final_v270.y, " | distancia=", distancia_horizontal_v270)


func _crear_visual_mago_sombra_v246(mago: CharacterBody3D) -> void:
	if mago == null or not is_instance_valid(mago):
		return
	var figura_sombra_v246 = Node3D.new()
	figura_sombra_v246.name = "Figura_Visible_Mago_Sombras_V246"
	mago.add_child(figura_sombra_v246)

	var tunica_v246 = MeshInstance3D.new()
	tunica_v246.name = "Tunica_Oscura_V246"
	var malla_tunica_v246 = CylinderMesh.new()
	malla_tunica_v246.top_radius = 0.32
	malla_tunica_v246.bottom_radius = 0.78
	malla_tunica_v246.height = 1.95
	malla_tunica_v246.radial_segments = 16
	tunica_v246.mesh = malla_tunica_v246
	var material_tunica_v246 = StandardMaterial3D.new()
	material_tunica_v246.albedo_color = Color("#482052")
	material_tunica_v246.roughness = 0.92
	material_tunica_v246.emission_enabled = true
	material_tunica_v246.emission = Color("#4c2367")
	material_tunica_v246.emission_energy_multiplier = 0.12
	tunica_v246.material_override = material_tunica_v246
	tunica_v246.position = Vector3(0.0, 1.05, 0.0)
	figura_sombra_v246.add_child(tunica_v246)

	var cabeza_v246 = MeshInstance3D.new()
	cabeza_v246.name = "Cabeza_Encapuchada_V246"
	var malla_cabeza_v246 = SphereMesh.new()
	malla_cabeza_v246.radius = 0.38
	malla_cabeza_v246.height = 0.72
	cabeza_v246.mesh = malla_cabeza_v246
	var material_cabeza_v246 = StandardMaterial3D.new()
	material_cabeza_v246.albedo_color = Color("#20172a")
	material_cabeza_v246.roughness = 0.9
	cabeza_v246.material_override = material_cabeza_v246
	cabeza_v246.position = Vector3(0.0, 2.12, 0.0)
	figura_sombra_v246.add_child(cabeza_v246)

	var capucha_v246 = MeshInstance3D.new()
	capucha_v246.name = "Capucha_V246"
	var malla_capucha_v246 = CylinderMesh.new()
	malla_capucha_v246.top_radius = 0.02
	malla_capucha_v246.bottom_radius = 0.53
	malla_capucha_v246.height = 0.72
	malla_capucha_v246.radial_segments = 12
	capucha_v246.mesh = malla_capucha_v246
	var material_capucha_v246 = StandardMaterial3D.new()
	material_capucha_v246.albedo_color = Color("#130f1b")
	material_capucha_v246.roughness = 0.95
	capucha_v246.material_override = material_capucha_v246
	capucha_v246.position = Vector3(0.0, 2.48, 0.0)
	figura_sombra_v246.add_child(capucha_v246)

	for lado_ojos_v246 in [-1.0, 1.0]:
		var ojo_v246 = MeshInstance3D.new()
		var forma_ojo_v246 = SphereMesh.new()
		forma_ojo_v246.radius = 0.075
		forma_ojo_v246.height = 0.10
		ojo_v246.mesh = forma_ojo_v246
		var material_ojo_v246 = StandardMaterial3D.new()
		material_ojo_v246.albedo_color = Color("#d69bff")
		material_ojo_v246.emission_enabled = true
		material_ojo_v246.emission = Color("#b45bea")
		material_ojo_v246.emission_energy_multiplier = 2.0
		ojo_v246.material_override = material_ojo_v246
		ojo_v246.position = Vector3(lado_ojos_v246 * 0.15, 2.15, -0.34)
		figura_sombra_v246.add_child(ojo_v246)

	var baston_v246 = MeshInstance3D.new()
	baston_v246.name = "Baston_Hechicero_V246"
	var malla_baston_v246 = CylinderMesh.new()
	malla_baston_v246.top_radius = 0.055
	malla_baston_v246.bottom_radius = 0.085
	malla_baston_v246.height = 2.5
	malla_baston_v246.radial_segments = 8
	baston_v246.mesh = malla_baston_v246
	var material_baston_v246 = StandardMaterial3D.new()
	material_baston_v246.albedo_color = Color("#241a2e")
	material_baston_v246.roughness = 0.9
	baston_v246.material_override = material_baston_v246
	baston_v246.position = Vector3(0.92, 1.2, 0.05)
	figura_sombra_v246.add_child(baston_v246)

	var orbe_baston_v246 = MeshInstance3D.new()
	orbe_baston_v246.name = "Orbe_Violeta_V246"
	var malla_orbe_v246 = SphereMesh.new()
	malla_orbe_v246.radius = 0.25
	malla_orbe_v246.height = 0.50
	orbe_baston_v246.mesh = malla_orbe_v246
	var material_orbe_v246 = StandardMaterial3D.new()
	material_orbe_v246.albedo_color = Color("#bf75f1")
	material_orbe_v246.emission_enabled = true
	material_orbe_v246.emission = Color("#9b45da")
	material_orbe_v246.emission_energy_multiplier = 3.2
	orbe_baston_v246.material_override = material_orbe_v246
	orbe_baston_v246.position = Vector3(0.92, 2.55, 0.05)
	figura_sombra_v246.add_child(orbe_baston_v246)

	var luz_sombra_v246 = OmniLight3D.new()
	luz_sombra_v246.name = "Luz_Propia_Mago_Sombras_V246"
	luz_sombra_v246.position = Vector3(0.0, 2.3, 0.0)
	luz_sombra_v246.light_color = Color("#a855e8")
	luz_sombra_v246.light_energy = 3.0
	luz_sombra_v246.omni_range = 18.0
	figura_sombra_v246.add_child(luz_sombra_v246)

	var aro_mago_v246 = MeshInstance3D.new()
	aro_mago_v246.name = "Aro_Sombra_V246"
	var malla_aro_mago_v246 = TorusMesh.new()
	malla_aro_mago_v246.inner_radius = 1.05
	malla_aro_mago_v246.outer_radius = 1.25
	aro_mago_v246.mesh = malla_aro_mago_v246
	var material_aro_mago_v246 = StandardMaterial3D.new()
	material_aro_mago_v246.albedo_color = Color("#7b3ea5")
	material_aro_mago_v246.emission_enabled = true
	material_aro_mago_v246.emission = Color("#7b3ea5")
	material_aro_mago_v246.emission_energy_multiplier = 0.8
	aro_mago_v246.material_override = material_aro_mago_v246
	aro_mago_v246.rotation.x = deg_to_rad(90.0)
	aro_mago_v246.position.y = 0.16
	figura_sombra_v246.add_child(aro_mago_v246)


func _forzar_visibilidad_mago_sombra_v250(mago: CharacterBody3D) -> void:
	if mago == null or not is_instance_valid(mago):
		return
	# CharacterBody3D no tiene propiedades visuales: la visibilidad se aplica a cada VisualInstance3D.
	for nodo_visual_v259 in mago.find_children("*", "VisualInstance3D", true, false):
		var visual_v259 = nodo_visual_v259 as VisualInstance3D
		if visual_v259 != null:
			visual_v259.visible = true
			if visual_v259 is GeometryInstance3D:
				var geometria_v259 = visual_v259 as GeometryInstance3D
				geometria_v259.visibility_range_begin = 0.0
				geometria_v259.visibility_range_end = 0.0
	for nodo_etiqueta_v259 in mago.find_children("*", "Label3D", true, false):
		var etiqueta_v259 = nodo_etiqueta_v259 as Label3D
		if etiqueta_v259 != null:
			etiqueta_v259.visible = true
			etiqueta_v259.modulate = Color("#ead5ff")


func _ubicar_mago_sombra_entrada_v259(mago_objetivo: CharacterBody3D = null) -> void:
	var mago = mago_objetivo
	if mago == null or not is_instance_valid(mago):
		for candidato in magos:
			if is_instance_valid(candidato) and int(candidato.get_meta("indice_mago_v202", -1)) == 0:
				mago = candidato as CharacterBody3D
				break
	if mago == null or not is_instance_valid(mago):
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(mago) or not has_meta("sombra_costa_punto_v259"):
		return
	var costa: Vector3 = get_meta("sombra_costa_punto_v259")
	var dir: Vector3 = get_meta("sombra_costa_direccion_v259")
	# 14 metros hacia el centro, fuera de la escalera. Solo acepta suelo del terreno (capa 3).
	for distancia in [14.0, 11.0, 8.0, 6.0]:
		var p = costa - dir * distancia
		var hit = _suelo_sombra_v262(p)
		if hit.is_empty():
			continue
		var n: Vector3 = hit["normal"]
		var suelo: Vector3 = hit["position"]
		if n.y < 0.6:
			continue
		mago.global_position = suelo + Vector3.UP * 0.18
		mago.look_at(mago.global_position + dir, Vector3.UP)
		mago.velocity = Vector3.ZERO
		mago.set_meta("posicion_sombra_tierra_v262", mago.global_position)
		_forzar_visibilidad_mago_sombra_v250(mago)
		return
	push_warning("V262: no se encontró suelo interior para el mago de sombras.")

func _ajustar_mago_sombra_v245(mago: CharacterBody3D) -> void:
	if mago == null or not is_instance_valid(mago):
		return
	# V251: espera a que las colisiones del GLB estén registradas en el espacio físico.
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(mago):
		return

	# Busca suelo caminable en el punto y alrededor del mago. El rayo alto cubre
	# toda la altura del GLB, incluso si el terreno está bastante por encima del mar.
	var radios_busqueda_v251: Array[float] = [0.0, 4.0, 8.0, 12.0]
	var mejor_punto_suelo_v251 = Vector3.ZERO
	var mejor_distancia_suelo_v251 = INF
	var encontro_suelo_v251 = false
	for radio_busqueda_v251 in radios_busqueda_v251:
		for paso_busqueda_v251 in range(8 if radio_busqueda_v251 > 0.0 else 1):
			var angulo_busqueda_v251 = TAU * float(paso_busqueda_v251) / 8.0
			var desplazamiento_busqueda_v251 = Vector2(cos(angulo_busqueda_v251), sin(angulo_busqueda_v251)) * radio_busqueda_v251
			var punto_rayo_v251 = mago.global_position + Vector3(desplazamiento_busqueda_v251.x, 0.0, desplazamiento_busqueda_v251.y)
			var origen_rayo_v251 = Vector3(punto_rayo_v251.x, 700.0, punto_rayo_v251.z)
			var destino_rayo_v251 = Vector3(punto_rayo_v251.x, -30.0, punto_rayo_v251.z)
			var consulta_rayo_v251 = PhysicsRayQueryParameters3D.create(origen_rayo_v251, destino_rayo_v251)
			consulta_rayo_v251.collision_mask = 5
			consulta_rayo_v251.exclude = [mago.get_rid()]
			var resultado_rayo_v251 = get_world_3d().direct_space_state.intersect_ray(consulta_rayo_v251)
			if resultado_rayo_v251.is_empty() or not resultado_rayo_v251.has("position") or not resultado_rayo_v251.has("normal"):
				continue
			var punto_suelo_v251: Vector3 = resultado_rayo_v251["position"]
			var normal_suelo_v251: Vector3 = resultado_rayo_v251["normal"]
			if normal_suelo_v251.y <= 0.45 or punto_suelo_v251.y < -0.60:
				continue
			var distancia_horizontal_v251 = Vector2(punto_suelo_v251.x - mago.global_position.x, punto_suelo_v251.z - mago.global_position.z).length()
			if distancia_horizontal_v251 < mejor_distancia_suelo_v251:
				mejor_distancia_suelo_v251 = distancia_horizontal_v251
				mejor_punto_suelo_v251 = punto_suelo_v251
				encontro_suelo_v251 = true
		if encontro_suelo_v251 and radio_busqueda_v251 >= mejor_distancia_suelo_v251:
			break

	if encontro_suelo_v251:
		mago.global_position = mejor_punto_suelo_v251 + Vector3(0.0, 0.12, 0.0)
		mago.velocity = Vector3.ZERO
		_forzar_visibilidad_mago_sombra_v250(mago)
		print("ECLIPSE V251: Mago de Sombras colocado sobre suelo real de la isla | posición=", mago.global_position)
		return

	# Último respaldo: a la altura del agua más unos metros, no debajo del mapa.
	mago.global_position.y = 2.8
	mago.velocity = Vector3.ZERO
	_forzar_visibilidad_mago_sombra_v250(mago)
	push_warning("V251: no se detectó una cara superior del GLB cerca del Mago de Sombras; se dejó visible sobre el nivel del océano.")
	print("ECLIPSE V251: respaldo visible para el Mago de Sombras | posición=", mago.global_position)



func _crear_colisiones_terreno_isla_sombra_v244(raiz_glb: Node3D) -> int:
	if raiz_glb == null or not is_instance_valid(raiz_glb):
		return 0
	var mallas_sombra_v244: Array[MeshInstance3D] = []
	if raiz_glb is MeshInstance3D:
		mallas_sombra_v244.append(raiz_glb as MeshInstance3D)
	for nodo_sombra_v244 in raiz_glb.find_children("*", "MeshInstance3D", true, false):
		var malla_sombra_v244 = nodo_sombra_v244 as MeshInstance3D
		if malla_sombra_v244 != null and malla_sombra_v244.mesh != null and not mallas_sombra_v244.has(malla_sombra_v244):
			mallas_sombra_v244.append(malla_sombra_v244)
	var cuerpo_terreno_sombra_v244 = StaticBody3D.new()
	cuerpo_terreno_sombra_v244.name = "Colisiones_Terreno_Crystal_Palace_V244"
	cuerpo_terreno_sombra_v244.collision_layer = 1
	cuerpo_terreno_sombra_v244.collision_mask = 1
	cuerpo_terreno_sombra_v244.set_meta("ef_no_desactivar_colision", true)
	add_child(cuerpo_terreno_sombra_v244)
	var inversa_escena_sombra_v244: Transform3D = global_transform.affine_inverse()
	var creadas_sombra_v244 = 0
	for malla_sombra_v244 in mallas_sombra_v244:
		if malla_sombra_v244.mesh == null:
			continue
		malla_sombra_v244.force_update_transform()
		var transformacion_sombra_v244: Transform3D = inversa_escena_sombra_v244 * malla_sombra_v244.global_transform
		var caja_sombra_v244: AABB = transformacion_sombra_v244 * malla_sombra_v244.get_aabb()
		# Filtra adornos pequeños; conserva terreno, plataformas, caminos, edificios y rocas grandes.
		if caja_sombra_v244.size.x < 3.0 or caja_sombra_v244.size.z < 3.0 or caja_sombra_v244.size.x * caja_sombra_v244.size.z < 18.0:
			continue
		var caras_sombra_v244 = malla_sombra_v244.mesh.get_faces()
		if caras_sombra_v244.size() < 3:
			continue
		var vertices_sombra_v244 = PackedVector3Array()
		for vertice_sombra_v244 in caras_sombra_v244:
			vertices_sombra_v244.append(transformacion_sombra_v244 * vertice_sombra_v244)
		var forma_sombra_v244 = ConcavePolygonShape3D.new()
		forma_sombra_v244.set_faces(vertices_sombra_v244)
		forma_sombra_v244.backface_collision = true
		var colision_sombra_v244 = CollisionShape3D.new()
		colision_sombra_v244.name = "Colision_Malla_Terreno_V244_%03d" % creadas_sombra_v244
		colision_sombra_v244.shape = forma_sombra_v244
		cuerpo_terreno_sombra_v244.add_child(colision_sombra_v244)
		creadas_sombra_v244 += 1
	if creadas_sombra_v244 == 0:
		cuerpo_terreno_sombra_v244.queue_free()
		push_warning("V244: el GLB no entregó mallas grandes colisionables; queda activo el soporte físico inferior.")
	return creadas_sombra_v244


func _ajustar_plataforma_inicio_isla_sombra_v243(plataforma: StaticBody3D) -> void:
	if plataforma == null or not is_instance_valid(plataforma):
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(plataforma):
		return
	var origen_v243 = plataforma.global_position + Vector3(0.0, 450.0, 0.0)
	var destino_v243 = plataforma.global_position + Vector3(0.0, -550.0, 0.0)
	var consulta_v243 = PhysicsRayQueryParameters3D.create(origen_v243, destino_v243)
	consulta_v243.collision_mask = 1
	consulta_v243.exclude = [plataforma.get_rid()]
	var resultado_v243 = get_world_3d().direct_space_state.intersect_ray(consulta_v243)
	if not resultado_v243.is_empty() and resultado_v243.has("position") and resultado_v243.has("normal"):
		var superficie_plataforma_v243: Vector3 = resultado_v243["position"]
		var normal_plataforma_v247: Vector3 = resultado_v243["normal"]
		# Solo acepta suelo/roca con cara superior; ignora paredes y caras inferiores.
		if superficie_plataforma_v243.y > -2.0 and normal_plataforma_v247.y > 0.45:
			plataforma.global_position.y = superficie_plataforma_v243.y
			print("ECLIPSE V247: plataforma de llegada apoyada en suelo | y=", superficie_plataforma_v243.y)


func _ajustar_jugador_inicio_isla_sombra_v243(nodo: Node3D) -> void:
	if nodo == null or not is_instance_valid(nodo):
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(nodo):
		return
	var origen_v243 = nodo.global_position + Vector3(0.0, 450.0, 0.0)
	var destino_v243 = nodo.global_position + Vector3(0.0, -550.0, 0.0)
	var consulta_v243 = PhysicsRayQueryParameters3D.create(origen_v243, destino_v243)
	# El nacimiento se apoya en la plataforma y la roca costera, nunca en adornos del GLB.
	consulta_v243.collision_mask = 1
	var exclusiones_v243: Array[RID] = []
	if nodo is CollisionObject3D:
		exclusiones_v243.append((nodo as CollisionObject3D).get_rid())
	# No excluimos la plataforma de llegada: también sirve como suelo de respaldo real.
	consulta_v243.exclude = exclusiones_v243
	var resultado_v243 = get_world_3d().direct_space_state.intersect_ray(consulta_v243)
	if resultado_v243.is_empty() or not resultado_v243.has("position") or not resultado_v243.has("normal"):
		push_warning("V247: no se encontró una cara superior bajo el punto de inicio de Sombras; se conserva la plataforma fija.")
		return
	var superficie_v243: Vector3 = resultado_v243["position"]
	var normal_spawn_v247: Vector3 = resultado_v243["normal"]
	# Elige el suelo o el soporte horizontal, nunca un muro ni la parte inferior del modelo.
	if superficie_v243.y > -2.0 and normal_spawn_v247.y > 0.45:
		nodo.global_position.y = superficie_v243.y + ALTURA_JUGADOR_NORMAL_V206 * 0.5 + 0.10
	else:
		# Centro de cápsula sobre la plataforma fija de llegada (superficie y=0.50).
		nodo.global_position.y = 1.50
	if nodo is CharacterBody3D:
		(nodo as CharacterBody3D).velocity = Vector3.ZERO
	print("ECLIPSE V243: jugador ubicado sobre la superficie de la Isla de las Sombras: ", nodo.global_position)


func _resolver_modelo_isla_archimago_v284() -> String:
	# V290: prioriza model.glb en las carpetas dedicadas de la isla.
	var carpetas_isla_archimago_v290: Array[String] = [
		"res://assets/models/isla_archimago",
		"res://assets/models/isla-archimago",
		"res://assets/models/isla del archimago",
		"res://assets/models/islas/isla_archimago",
		"res://assets/models/islas/archimago",
		"res://mods/isla_archimago"
	]
	for carpeta_isla_archimago_v290 in carpetas_isla_archimago_v290:
		var glb_en_carpeta_archimago_v290: Array[String] = []
		_listar_glb_recursivos_v172(carpeta_isla_archimago_v290, glb_en_carpeta_archimago_v290)
		glb_en_carpeta_archimago_v290.sort()
		for ruta_isla_archimago_v290 in glb_en_carpeta_archimago_v290:
			var nombre_archivo_v290 = _normalizar_alias_modelo_v196(ruta_isla_archimago_v290.get_file())
			if nombre_archivo_v290 == "modelglb":
				print("ECLIPSE V290: Isla del Archimago detectada por nombre model.glb | ", ruta_isla_archimago_v290)
				return ruta_isla_archimago_v290
		for ruta_isla_archimago_v290 in glb_en_carpeta_archimago_v290:
			var nombre_ruta_archimago_v290 = _normalizar_alias_modelo_v196(ruta_isla_archimago_v290)
			if "lod1" in nombre_ruta_archimago_v290 or "allassets" in nombre_ruta_archimago_v290:
				continue
			if "floatingsanctuary" in nombre_ruta_archimago_v290 or "archmageisland" in nombre_ruta_archimago_v290 or "islaarchimago" in nombre_ruta_archimago_v290:
				return ruta_isla_archimago_v290
		if not glb_en_carpeta_archimago_v290.is_empty():
			return glb_en_carpeta_archimago_v290[0]

	# V290: busca exactamente model.glb en cualquier subcarpeta de assets/models.
	# Si hay varios, elige el que está dentro de una carpeta identificada como isla/archimago.
	var todos_los_glb_archimago_v290: Array[String] = []
	_listar_glb_recursivos_v172("res://assets/models", todos_los_glb_archimago_v290)
	var modelos_model_glb_v290: Array[String] = []
	for ruta_model_glb_v290 in todos_los_glb_archimago_v290:
		if _normalizar_alias_modelo_v196(ruta_model_glb_v290.get_file()) == "modelglb":
			modelos_model_glb_v290.append(ruta_model_glb_v290)
	if modelos_model_glb_v290.size() == 1:
		print("ECLIPSE V290: se encontró el único model.glb del proyecto | ", modelos_model_glb_v290[0])
		return modelos_model_glb_v290[0]
	if modelos_model_glb_v290.size() > 1:
		var mejor_modelo_archimago_v290 = ""
		var mejor_puntaje_archimago_v290 = 0
		var empate_modelo_archimago_v290 = false
		for ruta_model_glb_v290 in modelos_model_glb_v290:
			var carpeta_model_glb_v290 = _normalizar_alias_modelo_v196(ruta_model_glb_v290.get_base_dir())
			var puntaje_model_glb_v290 = 0
			if "archimago" in carpeta_model_glb_v290 or "archmage" in carpeta_model_glb_v290:
				puntaje_model_glb_v290 = 1000
			elif "floatingsanctuary" in carpeta_model_glb_v290 or "floatingisland" in carpeta_model_glb_v290:
				puntaje_model_glb_v290 = 900
			elif "isla" in carpeta_model_glb_v290 or "island" in carpeta_model_glb_v290:
				puntaje_model_glb_v290 = 500
			if puntaje_model_glb_v290 > mejor_puntaje_archimago_v290:
				mejor_puntaje_archimago_v290 = puntaje_model_glb_v290
				mejor_modelo_archimago_v290 = ruta_model_glb_v290
				empate_modelo_archimago_v290 = false
			elif puntaje_model_glb_v290 == mejor_puntaje_archimago_v290 and puntaje_model_glb_v290 > 0:
				empate_modelo_archimago_v290 = true
		if mejor_puntaje_archimago_v290 > 0 and not empate_modelo_archimago_v290:
			print("ECLIPSE V290: model.glb elegido por carpeta de Isla del Archimago | ", mejor_modelo_archimago_v290)
			return mejor_modelo_archimago_v290
		push_warning("V290: hay varios archivos model.glb y no se puede identificar cuál es la Isla del Archimago. Se evita cargar uno incorrecto.")

	# Último intento: nombres descriptivos, aunque el GLB tenga otro nombre.
	var ruta_por_alias_archimago_v290 = _buscar_glb_por_alias_v196(
		["floating-sanctuary", "archmage-island", "isla-archimago", "arcane-floating-island", "floating-island-sanctuary"],
		"isla_archimago"
	)
	if not ruta_por_alias_archimago_v290.is_empty():
		return ruta_por_alias_archimago_v290
	push_warning("V290: no se encontró model.glb ni un nombre reconocible de Isla del Archimago dentro de assets/models.")
	return ""


func _resolver_modelo_archimago_v284() -> String:
	var rutas_directas_archimago_v284: Array[String] = [
		"res://assets/models/magos/Archmage.glb",
		"res://assets/models/magos/archmage.glb",
		"res://assets/models/magos/Realistic Wizard.glb",
		"res://assets/models/magos/realistic-wizard.glb",
		"res://assets/models/magos/Wizard.glb",
		"res://assets/models/magos/wizard.glb"
	]
	for ruta_archimago_directa_v284 in rutas_directas_archimago_v284:
		if ResourceLoader.exists(ruta_archimago_directa_v284):
			return ruta_archimago_directa_v284
	var alias_archimago_v284: Array = [
		"archmage", "arch-mage", "realistic-wizard", "wizard-realistic",
		"grand-wizard", "high-wizard", "wizard-lord", "arcane-wizard", "wizard"
	]
	var ruta_archimago_v284 = _buscar_glb_por_alias_v196(alias_archimago_v284, "magos")
	if not ruta_archimago_v284.is_empty():
		return ruta_archimago_v284
	return _buscar_glb_por_alias_v196(alias_archimago_v284, "")


func _buscar_superficie_glb_archimago_v288(punto: Vector3, radio_busqueda: float = 0.0) -> Dictionary:
	# Consulta solo la colisión triangulada del GLB de la isla (capa 3).
	var cantidad_anillos_archimago_v288 = maxi(1, int(ceil(radio_busqueda / 6.0)))
	for anillo_archimago_v288 in range(cantidad_anillos_archimago_v288 + 1):
		var radio_anillo_archimago_v288 = float(anillo_archimago_v288) * radio_busqueda / float(cantidad_anillos_archimago_v288)
		var sectores_archimago_v288 = 1 if anillo_archimago_v288 == 0 else 16
		for sector_archimago_v288 in range(sectores_archimago_v288):
			var angulo_archimago_v288 = TAU * float(sector_archimago_v288) / float(sectores_archimago_v288)
			var punto_rayo_archimago_v288 = punto + Vector3(cos(angulo_archimago_v288) * radio_anillo_archimago_v288, 0.0, sin(angulo_archimago_v288) * radio_anillo_archimago_v288)
			var origen_rayo_archimago_v288 = Vector3(punto_rayo_archimago_v288.x, 900.0, punto_rayo_archimago_v288.z)
			var destino_rayo_archimago_v288 = Vector3(punto_rayo_archimago_v288.x, -260.0, punto_rayo_archimago_v288.z)
			var consulta_archimago_v288 = PhysicsRayQueryParameters3D.create(origen_rayo_archimago_v288, destino_rayo_archimago_v288)
			consulta_archimago_v288.collision_mask = 4
			var resultado_archimago_v288 = get_world_3d().direct_space_state.intersect_ray(consulta_archimago_v288)
			if resultado_archimago_v288.is_empty() or not resultado_archimago_v288.has("position") or not resultado_archimago_v288.has("normal"):
				continue
			var cuerpo_resultado_archimago_v288 = resultado_archimago_v288.get("collider") as CollisionObject3D
			if cuerpo_resultado_archimago_v288 == null or not bool(cuerpo_resultado_archimago_v288.get_meta("archimago_terreno_glb_v288", false)):
				continue
			var normal_resultado_archimago_v288: Vector3 = resultado_archimago_v288["normal"]
			if normal_resultado_archimago_v288.y < 0.48:
				continue
			return resultado_archimago_v288
	return {}


func _desplazamiento_spawn_jugador_archimago_v288() -> Vector2:
	# V289: empezar en el centro útil de la isla y buscar desde ahí una cara real del GLB.
	return Vector2.ZERO


func _desplazamiento_spawn_mago_archimago_v288() -> Vector2:
	# El jefe espera cerca de la llegada superior de la escalera, sobre el terreno real.
	var radio_spawn_mago_archimago_v288 = float(get_meta("archimago_radio_caminable_v288", 190.0))
	return Vector2(-radio_spawn_mago_archimago_v288 * 0.55, radio_spawn_mago_archimago_v288 * 0.55)


func _ajustar_nodo_sobre_isla_archimago_v288(nodo: Node3D, desplazamiento: Vector2) -> void:
	if nodo == null or not is_instance_valid(nodo):
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(nodo):
		return
	var centro_archimago_v288: Vector3 = get_meta("archimago_centro_superficie_v288", Vector3(900.0, 0.0, 900.0))
	var radio_archimago_v288 = float(get_meta("archimago_radio_caminable_v288", 190.0))
	var punto_objetivo_archimago_v288 = centro_archimago_v288 + Vector3(desplazamiento.x, 0.0, desplazamiento.y)
	var superficie_archimago_v288 = _buscar_superficie_glb_archimago_v288(punto_objetivo_archimago_v288, minf(125.0, radio_archimago_v288 * 0.42))
	if superficie_archimago_v288.is_empty():
		superficie_archimago_v288 = _buscar_superficie_glb_archimago_v288(centro_archimago_v288, radio_archimago_v288 * 0.78)
	if superficie_archimago_v288.is_empty():
		push_error("V288: no se encontró una cara superior colisionable del GLB para ubicar a " + nodo.name)
		# No deja al personaje suspendido si el modelo no ofrece caras transitables.
		nodo.global_position = Vector3(punto_objetivo_archimago_v288.x, -0.25, punto_objetivo_archimago_v288.z)
		if nodo is CharacterBody3D:
			(nodo as CharacterBody3D).velocity = Vector3.ZERO
		return
	var punto_suelo_archimago_v288: Vector3 = superficie_archimago_v288["position"]
	var elevacion_personaje_archimago_v288 = ALTURA_JUGADOR_NORMAL_V206 * 0.5 + 0.08 if nodo == jugador else 0.08
	nodo.global_position = punto_suelo_archimago_v288 + Vector3.UP * elevacion_personaje_archimago_v288
	if nodo is CharacterBody3D:
		(nodo as CharacterBody3D).velocity = Vector3.ZERO
	print("ECLIPSE V288: ", nodo.name, " apoyado sobre el GLB real | suelo=", punto_suelo_archimago_v288)


func _crear_colisiones_isla_archimago_glb_v288(raiz_glb: Node3D) -> Dictionary:
	if raiz_glb == null or not is_instance_valid(raiz_glb):
		return {}
	var mallas_archimago_v288: Array[MeshInstance3D] = []
	if raiz_glb is MeshInstance3D:
		mallas_archimago_v288.append(raiz_glb as MeshInstance3D)
	for nodo_malla_archimago_v288 in raiz_glb.find_children("*", "MeshInstance3D", true, false):
		var malla_archimago_v288 = nodo_malla_archimago_v288 as MeshInstance3D
		if malla_archimago_v288 != null and malla_archimago_v288.mesh != null and not mallas_archimago_v288.has(malla_archimago_v288):
			mallas_archimago_v288.append(malla_archimago_v288)
	if mallas_archimago_v288.is_empty():
		return {}

	# Calcula la caja de TODO el modelo para elevar incluso la parte inferior de la roca sobre el mar.
	# Luego identifica la malla con mayor huella horizontal como referencia del terreno caminable.
	var mayor_area_archimago_v288 = 0.0
	var malla_principal_archimago_v288: MeshInstance3D = null
	var caja_principal_archimago_v288 = AABB()
	var limites_completos_archimago_v291 = AABB()
	var primera_malla_completa_archimago_v291 = true
	for malla_archimago_v288 in mallas_archimago_v288:
		if malla_archimago_v288.mesh == null:
			continue
		malla_archimago_v288.force_update_transform()
		var transform_local_archimago_v288: Transform3D = global_transform.affine_inverse() * malla_archimago_v288.global_transform
		var caja_local_archimago_v288: AABB = transform_local_archimago_v288 * malla_archimago_v288.get_aabb()
		if primera_malla_completa_archimago_v291:
			limites_completos_archimago_v291 = caja_local_archimago_v288
			primera_malla_completa_archimago_v291 = false
		else:
			limites_completos_archimago_v291 = limites_completos_archimago_v291.merge(caja_local_archimago_v288)
		var area_archimago_v288 = caja_local_archimago_v288.size.x * caja_local_archimago_v288.size.z
		var nombre_archimago_v288 = malla_archimago_v288.name.to_lower()
		var es_decoracion_archimago_v288 = false
		for palabra_decoracion_archimago_v288 in ["tree", "leaf", "foliage", "bush", "flower", "crystal", "particle", "cloud", "light", "smoke", "torch", "orb", "banner", "flag"]:
			if palabra_decoracion_archimago_v288 in nombre_archimago_v288:
				es_decoracion_archimago_v288 = true
				break
		if es_decoracion_archimago_v288 or caja_local_archimago_v288.size.x < 4.0 or caja_local_archimago_v288.size.z < 4.0:
			continue
		if area_archimago_v288 > mayor_area_archimago_v288:
			mayor_area_archimago_v288 = area_archimago_v288
			malla_principal_archimago_v288 = malla_archimago_v288
			caja_principal_archimago_v288 = caja_local_archimago_v288
	if malla_principal_archimago_v288 == null:
		return {}

	if primera_malla_completa_archimago_v291:
		return {}
	var esquina_inferior_modelo_archimago_v291 = Vector3(
		limites_completos_archimago_v291.position.x,
		limites_completos_archimago_v291.position.y,
		limites_completos_archimago_v291.position.z
	)
	var base_global_modelo_archimago_v291 = global_transform * esquina_inferior_modelo_archimago_v291
	var desplazamiento_vertical_modelo_archimago_v291 = 8.0 - base_global_modelo_archimago_v291.y
	# La base completa queda a 8 m sobre el mar: isla pequeña, claramente flotante y cerca del agua.
	raiz_glb.global_position.y += desplazamiento_vertical_modelo_archimago_v291
	var centro_local_principal_archimago_v288 = caja_principal_archimago_v288.position + caja_principal_archimago_v288.size * 0.5
	var cima_local_principal_archimago_v288 = Vector3(
		centro_local_principal_archimago_v288.x,
		caja_principal_archimago_v288.position.y + caja_principal_archimago_v288.size.y + desplazamiento_vertical_modelo_archimago_v291,
		centro_local_principal_archimago_v288.z
	)
	var altura_superficie_real_archimago_v291 = (global_transform * cima_local_principal_archimago_v288).y

	var cuerpo_terreno_archimago_v288 = StaticBody3D.new()
	cuerpo_terreno_archimago_v288.name = "Colisiones_Terreno_GLb_Archimago_V288"
	cuerpo_terreno_archimago_v288.position = Vector3.ZERO
	cuerpo_terreno_archimago_v288.collision_layer = 4
	cuerpo_terreno_archimago_v288.collision_mask = 1
	cuerpo_terreno_archimago_v288.set_meta("archimago_terreno_glb_v288", true)
	cuerpo_terreno_archimago_v288.set_meta("ef_no_desactivar_colision", true)
	add_child(cuerpo_terreno_archimago_v288)

	var inversa_raiz_escena_archimago_v288: Transform3D = global_transform.affine_inverse()
	var mallas_colisionadas_archimago_v288 = 0
	var limites_terreno_archimago_v288 = AABB()
	var primera_malla_terreno_archimago_v288 = true
	for malla_colision_archimago_v288 in mallas_archimago_v288:
		if malla_colision_archimago_v288.mesh == null:
			continue
		malla_colision_archimago_v288.force_update_transform()
		var transform_colision_archimago_v288: Transform3D = inversa_raiz_escena_archimago_v288 * malla_colision_archimago_v288.global_transform
		var caja_colision_archimago_v288: AABB = transform_colision_archimago_v288 * malla_colision_archimago_v288.get_aabb()
		var area_colision_archimago_v288 = caja_colision_archimago_v288.size.x * caja_colision_archimago_v288.size.z
		var nombre_colision_archimago_v288 = malla_colision_archimago_v288.name.to_lower()
		var terreno_nombrado_archimago_v288 = false
		for palabra_terreno_archimago_v288 in ["ground", "terrain", "island", "land", "surface", "floor", "base", "rock", "cliff", "shore", "coast", "tierra", "suelo"]:
			if palabra_terreno_archimago_v288 in nombre_colision_archimago_v288:
				terreno_nombrado_archimago_v288 = true
				break
		var decoracion_colision_archimago_v288 = false
		for palabra_decoracion_archimago_v288 in ["tree", "leaf", "foliage", "bush", "flower", "crystal", "particle", "cloud", "light", "smoke", "torch", "orb", "banner", "flag", "tower", "building", "roof", "house"]:
			if palabra_decoracion_archimago_v288 in nombre_colision_archimago_v288:
				decoracion_colision_archimago_v288 = true
				break
		var tamano_valido_archimago_v288 = caja_colision_archimago_v288.size.x >= 4.0 and caja_colision_archimago_v288.size.z >= 4.0 and area_colision_archimago_v288 >= maxf(24.0, mayor_area_archimago_v288 * 0.012)
		if decoracion_colision_archimago_v288 or (not tamano_valido_archimago_v288 and not terreno_nombrado_archimago_v288):
			continue
		var caras_archimago_v288 = malla_colision_archimago_v288.mesh.get_faces()
		if caras_archimago_v288.size() < 3:
			continue
		var vertices_archimago_v288 = PackedVector3Array()
		for vertice_archimago_v288 in caras_archimago_v288:
			vertices_archimago_v288.append(transform_colision_archimago_v288 * vertice_archimago_v288)
		var forma_archimago_v288 = ConcavePolygonShape3D.new()
		forma_archimago_v288.set_faces(vertices_archimago_v288)
		forma_archimago_v288.backface_collision = true
		var colision_archimago_v288 = CollisionShape3D.new()
		colision_archimago_v288.name = "Colision_Malla_Isla_Archimago_V288_%03d" % mallas_colisionadas_archimago_v288
		colision_archimago_v288.shape = forma_archimago_v288
		cuerpo_terreno_archimago_v288.add_child(colision_archimago_v288)
		if primera_malla_terreno_archimago_v288:
			limites_terreno_archimago_v288 = caja_colision_archimago_v288
			primera_malla_terreno_archimago_v288 = false
		else:
			limites_terreno_archimago_v288 = limites_terreno_archimago_v288.merge(caja_colision_archimago_v288)
		mallas_colisionadas_archimago_v288 += 1

	if mallas_colisionadas_archimago_v288 == 0:
		cuerpo_terreno_archimago_v288.queue_free()
		return {}
	var radio_isla_archimago_v288 = clampf(minf(limites_terreno_archimago_v288.size.x, limites_terreno_archimago_v288.size.z) * 0.44, 25.0, 55.0)
	var centro_local_isla_archimago_v288 = limites_terreno_archimago_v288.position + limites_terreno_archimago_v288.size * 0.5
	var centro_global_isla_archimago_v288 = global_transform * centro_local_isla_archimago_v288
	return {
		"cantidad": mallas_colisionadas_archimago_v288,
		"centro": Vector3(centro_global_isla_archimago_v288.x, 0.0, centro_global_isla_archimago_v288.z),
		"radio": radio_isla_archimago_v288,
		"altura_superficie": altura_superficie_real_archimago_v291
	}


func _crear_isla_archimago_glb_v284(pos: Vector3) -> void:
	# La isla descargada se amplía mucho y su propio terreno proporciona la colisión.
	var ruta_isla_archimago_v284 = _resolver_modelo_isla_archimago_v284()
	var visual_isla_archimago_v288: Node3D = null
	var datos_terreno_archimago_v288: Dictionary = {}
	if not ruta_isla_archimago_v284.is_empty():
		visual_isla_archimago_v288 = _poner_glb_visual_v144(
			self,
			ruta_isla_archimago_v284,
			"Modelo_Isla_Archimago_GLB_V288",
			pos,
			Vector3(90.0, 45.0, 90.0),
			0.0
		)
		if visual_isla_archimago_v288 != null:
			datos_terreno_archimago_v288 = _crear_colisiones_isla_archimago_glb_v288(visual_isla_archimago_v288)
			if datos_terreno_archimago_v288.is_empty():
				push_warning("V288: el GLB se cargó, pero no ofreció superficies trianguladas grandes. Se usará un respaldo visible y colisionable.")
				visual_isla_archimago_v288.queue_free()
				visual_isla_archimago_v288 = null
	else:
		push_warning("V288: no se encontró el GLB de la Isla del Archimago en assets/models/isla_archimago.")

	var centro_isla_archimago_v288: Vector3 = pos
	var radio_isla_archimago_v288 = 40.0
	var altura_superficie_archimago_v291 = 26.0
	if visual_isla_archimago_v288 != null:
		centro_isla_archimago_v288 = datos_terreno_archimago_v288["centro"]
		radio_isla_archimago_v288 = float(datos_terreno_archimago_v288["radio"])
		altura_superficie_archimago_v291 = float(datos_terreno_archimago_v288.get("altura_superficie", 150.0))
		print("ECLIPSE V293: modelo pequeño flotando | base=8m sobre el mar | superficie=", altura_superficie_archimago_v291, " | colisiones=", datos_terreno_archimago_v288["cantidad"], " | ", ruta_isla_archimago_v284)
	else:
		# Respaldo visible: superficie y colisión usan el mismo volumen, no una plataforma invisible.
		var cuerpo_respaldo_archimago_v288 = StaticBody3D.new()
		cuerpo_respaldo_archimago_v288.name = "Isla_Respaldo_Archimago_Visible_V288"
		cuerpo_respaldo_archimago_v288.position = pos + Vector3(0.0, 17.0, 0.0)
		cuerpo_respaldo_archimago_v288.collision_layer = 4
		cuerpo_respaldo_archimago_v288.collision_mask = 1
		cuerpo_respaldo_archimago_v288.set_meta("archimago_terreno_glb_v288", true)
		cuerpo_respaldo_archimago_v288.set_meta("ef_no_desactivar_colision", true)
		add_child(cuerpo_respaldo_archimago_v288)
		var roca_respaldo_archimago_v288 = MeshInstance3D.new()
		var malla_respaldo_archimago_v288 = CylinderMesh.new()
		malla_respaldo_archimago_v288.top_radius = radio_isla_archimago_v288
		malla_respaldo_archimago_v288.bottom_radius = radio_isla_archimago_v288 + 18.0
		malla_respaldo_archimago_v288.height = 18.0
		malla_respaldo_archimago_v288.radial_segments = 64
		roca_respaldo_archimago_v288.mesh = malla_respaldo_archimago_v288
		var material_roca_respaldo_archimago_v288 = StandardMaterial3D.new()
		material_roca_respaldo_archimago_v288.albedo_color = Color("#303847")
		material_roca_respaldo_archimago_v288.roughness = 0.96
		roca_respaldo_archimago_v288.material_override = material_roca_respaldo_archimago_v288
		cuerpo_respaldo_archimago_v288.add_child(roca_respaldo_archimago_v288)
		var colision_respaldo_archimago_v288 = CollisionShape3D.new()
		var forma_respaldo_archimago_v288 = CylinderShape3D.new()
		forma_respaldo_archimago_v288.radius = radio_isla_archimago_v288
		forma_respaldo_archimago_v288.height = 18.0
		colision_respaldo_archimago_v288.shape = forma_respaldo_archimago_v288
		cuerpo_respaldo_archimago_v288.add_child(colision_respaldo_archimago_v288)
		push_warning("V288: la isla de respaldo es visible; revisá la carpeta del GLB para activar el escenario descargado.")

	set_meta("archimago_centro_superficie_v288", centro_isla_archimago_v288)
	set_meta("archimago_radio_caminable_v288", radio_isla_archimago_v288)
	set_meta("archimago_superficie_minima_v288", altura_superficie_archimago_v291)
	centros_islas.append(centro_isla_archimago_v288)
	objetos_mapa.append(centro_isla_archimago_v288)
	zonas_tierra_segura.append({
		"centro": centro_isla_archimago_v288,
		"radio": Vector2(radio_isla_archimago_v288, radio_isla_archimago_v288),
		"radio_circular": radio_isla_archimago_v288,
		"circular": true
	})
	var cartel_archimago_v288 = Label3D.new()
	cartel_archimago_v288.name = "Cartel_Isla_Archimago_V288"
	cartel_archimago_v288.text = "ISLA DEL ARCHIMAGO"
	cartel_archimago_v288.position = centro_isla_archimago_v288 + Vector3(0.0, altura_superficie_archimago_v291 + 3.5, -radio_isla_archimago_v288 * 0.58)
	cartel_archimago_v288.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_archimago_v288.font_size = 28
	cartel_archimago_v288.modulate = Color("#d7c5ff")
	add_child(cartel_archimago_v288)
	print("ECLIPSE V288: Isla del Archimago | centro=", centro_isla_archimago_v288, " | radio=", radio_isla_archimago_v288, " | suelo GLB=", visual_isla_archimago_v288 != null)

func _crear_acceso_isla_archimago_v284(pos_isla: Vector3) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	var anterior_escalera_archimago_v288 = get_node_or_null("Escalera_Arcana_Isla_Archimago_V282")
	if anterior_escalera_archimago_v288 != null:
		anterior_escalera_archimago_v288.queue_free()

	var centro_archimago_v288: Vector3 = get_meta("archimago_centro_superficie_v288", pos_isla)
	var radio_archimago_v288 = float(get_meta("archimago_radio_caminable_v288", 150.0))
	var direccion_exterior_archimago_v288 = Vector3(-0.7071, 0.0, 0.7071).normalized()
	var objetivo_final_archimago_v288 = centro_archimago_v288 + direccion_exterior_archimago_v288 * radio_archimago_v288 * 0.72
	var superficie_final_archimago_v288 = _buscar_superficie_glb_archimago_v288(objetivo_final_archimago_v288, radio_archimago_v288 * 0.34)
	if superficie_final_archimago_v288.is_empty():
		objetivo_final_archimago_v288 = centro_archimago_v288
		superficie_final_archimago_v288 = _buscar_superficie_glb_archimago_v288(objetivo_final_archimago_v288, radio_archimago_v288 * 0.78)
	if superficie_final_archimago_v288.is_empty():
		push_error("V288: no se encontró una superficie real del GLB para conectar la escalera de la Isla del Archimago.")
		return

	var punto_final_archimago_v288: Vector3 = superficie_final_archimago_v288["position"] + Vector3.UP * 0.10
	var punto_inicio_archimago_v288 = centro_archimago_v288 + direccion_exterior_archimago_v288 * (radio_archimago_v288 + 45.0)
	punto_inicio_archimago_v288.y = -0.13
	var delta_horizontal_archimago_v288 = Vector2(
		punto_final_archimago_v288.x - punto_inicio_archimago_v288.x,
		punto_final_archimago_v288.z - punto_inicio_archimago_v288.z
	)
	var distancia_horizontal_archimago_v288 = maxf(1.0, delta_horizontal_archimago_v288.length())
	var desnivel_escalera_archimago_v291 = absf(punto_final_archimago_v288.y - punto_inicio_archimago_v288.y)
	var cantidad_escalones_archimago_v288 = clampi(
		int(ceil(maxf(distancia_horizontal_archimago_v288 / 1.55, desnivel_escalera_archimago_v291 / 0.40))),
		120,
		720
	)
	var profundidad_escalon_archimago_v288 = maxf(1.45, distancia_horizontal_archimago_v288 / float(cantidad_escalones_archimago_v288) * 1.62)
	var direccion_camino_archimago_v288 = Vector3(delta_horizontal_archimago_v288.x, 0.0, delta_horizontal_archimago_v288.y).normalized()
	var giro_escalones_archimago_v288 = atan2(direccion_camino_archimago_v288.x, direccion_camino_archimago_v288.z)

	var raiz_escalera_archimago_v288 = Node3D.new()
	raiz_escalera_archimago_v288.name = "Escalera_Arcana_Isla_Archimago_V282"
	raiz_escalera_archimago_v288.position = pos_isla
	add_child(raiz_escalera_archimago_v288)

	# Rampa continua inclinada que termina justo sobre el triángulo real del GLB.
	var cuerpo_rampa_archimago_v288 = StaticBody3D.new()
	cuerpo_rampa_archimago_v288.name = "Rampa_Continua_Archimago_V288"
	cuerpo_rampa_archimago_v288.collision_layer = 1
	cuerpo_rampa_archimago_v288.collision_mask = 1
	cuerpo_rampa_archimago_v288.set_meta("ef_no_desactivar_colision", true)
	raiz_escalera_archimago_v288.add_child(cuerpo_rampa_archimago_v288)
	var lateral_rampa_archimago_v288 = Vector3(-direccion_camino_archimago_v288.z, 0.0, direccion_camino_archimago_v288.x) * 2.8
	var inicio_local_rampa_archimago_v288 = punto_inicio_archimago_v288 - pos_isla
	var fin_local_rampa_archimago_v288 = punto_final_archimago_v288 - pos_isla
	var grosor_rampa_archimago_v288 = Vector3.UP * -0.62
	var forma_rampa_archimago_v288 = ConvexPolygonShape3D.new()
	forma_rampa_archimago_v288.points = PackedVector3Array([
		inicio_local_rampa_archimago_v288 - lateral_rampa_archimago_v288,
		inicio_local_rampa_archimago_v288 + lateral_rampa_archimago_v288,
		fin_local_rampa_archimago_v288 - lateral_rampa_archimago_v288,
		fin_local_rampa_archimago_v288 + lateral_rampa_archimago_v288,
		inicio_local_rampa_archimago_v288 - lateral_rampa_archimago_v288 + grosor_rampa_archimago_v288,
		inicio_local_rampa_archimago_v288 + lateral_rampa_archimago_v288 + grosor_rampa_archimago_v288,
		fin_local_rampa_archimago_v288 - lateral_rampa_archimago_v288 + grosor_rampa_archimago_v288,
		fin_local_rampa_archimago_v288 + lateral_rampa_archimago_v288 + grosor_rampa_archimago_v288
	])
	var colision_rampa_archimago_v288 = CollisionShape3D.new()
	colision_rampa_archimago_v288.name = "Colision_Rampa_Continua_Archimago_V288"
	colision_rampa_archimago_v288.shape = forma_rampa_archimago_v288
	cuerpo_rampa_archimago_v288.add_child(colision_rampa_archimago_v288)

	# Los peldaños se dibujan en un solo MultiMesh para no crear cientos de nodos físicos.
	# La rampa continua de arriba conserva toda la colisión caminable.
	var malla_escalones_archimago_v291 = BoxMesh.new()
	malla_escalones_archimago_v291.size = Vector3(5.6, 0.34, profundidad_escalon_archimago_v288)
	var multimesh_escalones_archimago_v291 = MultiMesh.new()
	multimesh_escalones_archimago_v291.transform_format = MultiMesh.TRANSFORM_3D
	multimesh_escalones_archimago_v291.use_colors = true
	multimesh_escalones_archimago_v291.mesh = malla_escalones_archimago_v291
	multimesh_escalones_archimago_v291.instance_count = cantidad_escalones_archimago_v288
	for indice_escalon_archimago_v288 in range(cantidad_escalones_archimago_v288):
		var t_escalon_archimago_v288 = float(indice_escalon_archimago_v288 + 1) / float(cantidad_escalones_archimago_v288)
		var punto_escalon_archimago_v288 = punto_inicio_archimago_v288.lerp(punto_final_archimago_v288, t_escalon_archimago_v288)
		var transform_escalon_archimago_v291 = Transform3D(
			Basis(Vector3.UP, giro_escalones_archimago_v288),
			(punto_escalon_archimago_v288 - pos_isla) + Vector3.UP * -0.21
		)
		multimesh_escalones_archimago_v291.set_instance_transform(indice_escalon_archimago_v288, transform_escalon_archimago_v291)
		var color_escalon_archimago_v291 = Color("#51465f") if indice_escalon_archimago_v288 % 2 == 0 else Color("#3d344d")
		multimesh_escalones_archimago_v291.set_instance_color(indice_escalon_archimago_v288, color_escalon_archimago_v291)
	var material_escalones_archimago_v291 = StandardMaterial3D.new()
	material_escalones_archimago_v291.vertex_color_use_as_albedo = true
	material_escalones_archimago_v291.roughness = 0.92
	var visual_escalones_archimago_v291 = MultiMeshInstance3D.new()
	visual_escalones_archimago_v291.name = "Peldaños_Arcanos_Archimago_V291"
	visual_escalones_archimago_v291.multimesh = multimesh_escalones_archimago_v291
	visual_escalones_archimago_v291.material_override = material_escalones_archimago_v291
	raiz_escalera_archimago_v288.add_child(visual_escalones_archimago_v291)

	# Muelle de desembarco al nivel del mar.
	var muelle_archimago_v288 = StaticBody3D.new()
	muelle_archimago_v288.name = "Muelle_Desembarco_Archimago_V288"
	muelle_archimago_v288.position = punto_inicio_archimago_v288 - pos_isla + Vector3(0.0, -0.20, 0.0)
	muelle_archimago_v288.rotation.y = giro_escalones_archimago_v288
	muelle_archimago_v288.collision_layer = 1
	muelle_archimago_v288.collision_mask = 1
	muelle_archimago_v288.set_meta("ef_no_desactivar_colision", true)
	raiz_escalera_archimago_v288.add_child(muelle_archimago_v288)
	caja(muelle_archimago_v288, Vector3(8.0, 0.34, 5.0), Vector3.ZERO, Color("#393346"), true)

	set_meta("archimago_escalera_inicio_v282", punto_inicio_archimago_v288)
	set_meta("archimago_escalera_fin_v282", punto_final_archimago_v288)
	set_meta("archimago_escalera_ancho_v282", 4.5)
	set_meta("archimago_llegada_superficie_v288", punto_final_archimago_v288)
	print("ECLIPSE V288: escalera conectada al GLB | escalones=", cantidad_escalones_archimago_v288, " | altura real destino=", punto_final_archimago_v288.y, " | radio isla=", radio_archimago_v288)

func _crear_isla_arcana_flotante_v246(pos: Vector3) -> void:
	# La isla del Archimago se eleva 36m sobre el océano; es la única isla flotante.
	var cuerpo_flotante_v246 = StaticBody3D.new()
	cuerpo_flotante_v246.name = "Isla_Flotante_Archimago_V246"
	cuerpo_flotante_v246.position = pos + Vector3(0.0, -8.0, 0.0)
	cuerpo_flotante_v246.collision_layer = 1
	cuerpo_flotante_v246.collision_mask = 1
	cuerpo_flotante_v246.set_meta("ef_no_desactivar_colision", true)
	add_child(cuerpo_flotante_v246)

	var roca_flotante_v246 = MeshInstance3D.new()
	roca_flotante_v246.name = "Roca_Inferior_Isla_Archimago_V246"
	var malla_roca_flotante_v246 = CylinderMesh.new()
	malla_roca_flotante_v246.top_radius = 74.0
	malla_roca_flotante_v246.bottom_radius = 92.0
	malla_roca_flotante_v246.height = 16.0
	malla_roca_flotante_v246.radial_segments = 48
	roca_flotante_v246.mesh = malla_roca_flotante_v246
	var material_roca_flotante_v246 = StandardMaterial3D.new()
	material_roca_flotante_v246.albedo_color = Color("#253044")
	material_roca_flotante_v246.roughness = 0.95
	roca_flotante_v246.material_override = material_roca_flotante_v246
	cuerpo_flotante_v246.add_child(roca_flotante_v246)

	var colision_roca_flotante_v246 = CollisionShape3D.new()
	colision_roca_flotante_v246.name = "Colision_Isla_Flotante_Archimago_V246"
	var forma_colision_roca_flotante_v246 = CylinderShape3D.new()
	forma_colision_roca_flotante_v246.radius = 74.0
	forma_colision_roca_flotante_v246.height = 16.0
	colision_roca_flotante_v246.shape = forma_colision_roca_flotante_v246
	cuerpo_flotante_v246.add_child(colision_roca_flotante_v246)

	var suelo_flotante_v246 = MeshInstance3D.new()
	suelo_flotante_v246.name = "Suelo_Arcano_Isla_Flotante_V246"
	var malla_suelo_flotante_v246 = CylinderMesh.new()
	malla_suelo_flotante_v246.top_radius = 72.0
	malla_suelo_flotante_v246.bottom_radius = 72.0
	malla_suelo_flotante_v246.height = 0.16
	malla_suelo_flotante_v246.radial_segments = 64
	suelo_flotante_v246.mesh = malla_suelo_flotante_v246
	var material_suelo_flotante_v246 = StandardMaterial3D.new()
	material_suelo_flotante_v246.albedo_color = Color("#344050")
	material_suelo_flotante_v246.roughness = 0.85
	suelo_flotante_v246.material_override = material_suelo_flotante_v246
	suelo_flotante_v246.position.y = 8.08
	cuerpo_flotante_v246.add_child(suelo_flotante_v246)
	var col_suelo_flotante_v246 = CollisionShape3D.new()
	var forma_suelo_flotante_v246 = CylinderShape3D.new()
	forma_suelo_flotante_v246.radius = 72.0
	forma_suelo_flotante_v246.height = 0.16
	col_suelo_flotante_v246.shape = forma_suelo_flotante_v246
	col_suelo_flotante_v246.position.y = 8.08
	cuerpo_flotante_v246.add_child(col_suelo_flotante_v246)

	# Gran estalactita de roca que se afina hacia el océano.
	var punta_flotante_v246 = MeshInstance3D.new()
	punta_flotante_v246.name = "Espina_Rocosa_Inferior_Archimago_V246"
	var malla_punta_flotante_v246 = CylinderMesh.new()
	malla_punta_flotante_v246.top_radius = 40.0
	malla_punta_flotante_v246.bottom_radius = 2.0
	malla_punta_flotante_v246.height = 24.0
	malla_punta_flotante_v246.radial_segments = 10
	punta_flotante_v246.mesh = malla_punta_flotante_v246
	var material_punta_flotante_v246 = StandardMaterial3D.new()
	material_punta_flotante_v246.albedo_color = Color("#171d2b")
	material_punta_flotante_v246.roughness = 0.97
	punta_flotante_v246.material_override = material_punta_flotante_v246
	punta_flotante_v246.position = pos + Vector3(0.0, -28.0, 0.0)
	add_child(punta_flotante_v246)

	# Cristales flotantes azul-violeta alrededor de la isla.
	for i in range(6):
		var angulo_v246 = TAU * float(i) / 6.0
		var cristal_flotante_v246 = MeshInstance3D.new()
		cristal_flotante_v246.name = "Cristal_Flotante_Archimago_V246_%02d" % i
		var forma_cristal_flotante_v246 = SphereMesh.new()
		forma_cristal_flotante_v246.radius = 1.25
		forma_cristal_flotante_v246.height = 3.4
		cristal_flotante_v246.mesh = forma_cristal_flotante_v246
		var material_cristal_flotante_v246 = StandardMaterial3D.new()
		material_cristal_flotante_v246.albedo_color = Color("#8f7ce1")
		material_cristal_flotante_v246.emission_enabled = true
		material_cristal_flotante_v246.emission = Color("#6151bf")
		material_cristal_flotante_v246.emission_energy_multiplier = 1.35
		cristal_flotante_v246.material_override = material_cristal_flotante_v246
		cristal_flotante_v246.position = pos + Vector3(cos(angulo_v246) * 62.0, 2.5 + sin(angulo_v246 * 2.0) * 1.2, sin(angulo_v246) * 62.0)
		cristal_flotante_v246.rotation.z = 0.25 * sin(angulo_v246)
		add_child(cristal_flotante_v246)
		var luz_cristal_flotante_v246 = OmniLight3D.new()
		luz_cristal_flotante_v246.position = cristal_flotante_v246.position
		luz_cristal_flotante_v246.light_color = Color("#8272e8")
		luz_cristal_flotante_v246.light_energy = 1.0
		luz_cristal_flotante_v246.omni_range = 10.0
		add_child(luz_cristal_flotante_v246)

	centros_islas.append(pos)
	objetos_mapa.append(pos)
	zonas_tierra_segura.append({"centro": pos, "radio": Vector2(74.0, 74.0), "circular": true})
	var cartel_arcano_v246 = Label3D.new()
	cartel_arcano_v246.name = "Cartel_Isla_Archimago_V246"
	cartel_arcano_v246.text = "ISLA FLOTANTE DEL ARCHIMAGO"
	cartel_arcano_v246.position = pos + Vector3(0.0, 4.0, -50.0)
	cartel_arcano_v246.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_arcano_v246.font_size = 26
	cartel_arcano_v246.modulate = Color("#c8c1ff")
	add_child(cartel_arcano_v246)
	print("ECLIPSE V282: isla flotante del Archimago creada | altura=", pos.y, " | suelo=", pos.y + 0.16)


func _crear_acceso_isla_archimago_v282(pos_isla: Vector3) -> void:
	# Escalera arcana larga, con rampa continua inferior para que el jugador pueda subir sin trabarse.
	await get_tree().physics_frame
	await get_tree().physics_frame
	var anterior_v282 = get_node_or_null("Escalera_Arcana_Isla_Archimago_V282")
	if anterior_v282 != null:
		anterior_v282.queue_free()

	var punto_inicio_v282 = pos_isla + Vector3(-210.0, 0.16, 170.0)
	var punto_final_v282 = pos_isla + Vector3(-52.0, 36.16, 40.0)
	var subida_v282 = maxf(0.0, punto_final_v282.y - punto_inicio_v282.y)
	var delta_horizontal_v282 = Vector2(
		punto_final_v282.x - punto_inicio_v282.x,
		punto_final_v282.z - punto_inicio_v282.z
	)
	var distancia_horizontal_v282 = maxf(1.0, delta_horizontal_v282.length())
	var cantidad_escalones_v282 = clampi(
		maxi(int(ceil(subida_v282 / 0.28)), int(ceil(distancia_horizontal_v282 / 1.20))),
		24,
		420
	)
	var profundidad_escalon_v282 = maxf(1.0, distancia_horizontal_v282 / float(cantidad_escalones_v282) * 1.48)
	var direccion_camino_v282 = Vector3(delta_horizontal_v282.x, 0.0, delta_horizontal_v282.y).normalized()
	var giro_escalones_v282 = atan2(direccion_camino_v282.x, direccion_camino_v282.z)

	var raiz_v282 = Node3D.new()
	raiz_v282.name = "Escalera_Arcana_Isla_Archimago_V282"
	raiz_v282.position = pos_isla
	add_child(raiz_v282)

	# Rampa continua invisible: garantiza recorrido físico aunque el personaje no pueda trepar escalones.
	var cuerpo_rampa_v282 = StaticBody3D.new()
	cuerpo_rampa_v282.name = "Rampa_Continua_Archimago_V282"
	cuerpo_rampa_v282.collision_layer = 1
	cuerpo_rampa_v282.collision_mask = 1
	cuerpo_rampa_v282.set_meta("ef_no_desactivar_colision", true)
	raiz_v282.add_child(cuerpo_rampa_v282)
	var lateral_rampa_v282 = Vector3(-direccion_camino_v282.z, 0.0, direccion_camino_v282.x) * 4.55
	var inicio_local_rampa_v282 = punto_inicio_v282 - pos_isla
	var fin_local_rampa_v282 = punto_final_v282 - pos_isla
	var grosor_rampa_v282 = Vector3.UP * -0.52
	var forma_rampa_v282 = ConvexPolygonShape3D.new()
	forma_rampa_v282.points = PackedVector3Array([
		inicio_local_rampa_v282 - lateral_rampa_v282,
		inicio_local_rampa_v282 + lateral_rampa_v282,
		fin_local_rampa_v282 - lateral_rampa_v282,
		fin_local_rampa_v282 + lateral_rampa_v282,
		inicio_local_rampa_v282 - lateral_rampa_v282 + grosor_rampa_v282,
		inicio_local_rampa_v282 + lateral_rampa_v282 + grosor_rampa_v282,
		fin_local_rampa_v282 - lateral_rampa_v282 + grosor_rampa_v282,
		fin_local_rampa_v282 + lateral_rampa_v282 + grosor_rampa_v282
	])
	var colision_rampa_v282 = CollisionShape3D.new()
	colision_rampa_v282.name = "Colision_Rampa_Continua_Archimago_V282"
	colision_rampa_v282.shape = forma_rampa_v282
	cuerpo_rampa_v282.add_child(colision_rampa_v282)

	for indice_escalon_v282 in range(cantidad_escalones_v282):
		var t_v282 = float(indice_escalon_v282 + 1) / float(cantidad_escalones_v282)
		var punto_escalon_v282 = punto_inicio_v282.lerp(punto_final_v282, t_v282)
		var escalon_v282 = StaticBody3D.new()
		escalon_v282.name = "Peldaño_Arcano_Archimago_V282_%03d" % indice_escalon_v282
		escalon_v282.position = (punto_escalon_v282 - pos_isla) + Vector3.UP * -0.19
		escalon_v282.rotation.y = giro_escalones_v282
		escalon_v282.collision_layer = 1
		escalon_v282.collision_mask = 1
		escalon_v282.set_meta("ef_no_desactivar_colision", true)
		raiz_v282.add_child(escalon_v282)
		var color_escalon_v282 = Color("#51465f") if indice_escalon_v282 % 2 == 0 else Color("#3d344d")
		caja(
			escalon_v282,
			Vector3(9.0, 0.38, profundidad_escalon_v282),
			Vector3.ZERO,
			color_escalon_v282,
			false
		)
		var colision_escalon_v282 = CollisionShape3D.new()
		var forma_escalon_v282 = BoxShape3D.new()
		forma_escalon_v282.size = Vector3(9.0, 0.38, profundidad_escalon_v282)
		colision_escalon_v282.shape = forma_escalon_v282
		escalon_v282.add_child(colision_escalon_v282)

	# Muelle pequeño al nivel del mar para entrar a la escalera desde el agua.
	var muelle_v282 = StaticBody3D.new()
	muelle_v282.name = "Muelle_Desembarco_Archimago_V282"
	muelle_v282.position = punto_inicio_v282 - pos_isla + Vector3(0.0, -0.19, 0.0)
	muelle_v282.rotation.y = giro_escalones_v282
	muelle_v282.collision_layer = 1
	muelle_v282.collision_mask = 1
	muelle_v282.set_meta("ef_no_desactivar_colision", true)
	raiz_v282.add_child(muelle_v282)
	caja(muelle_v282, Vector3(12.0, 0.38, 7.0), Vector3.ZERO, Color("#393346"), true)

	# El trayecto se marca como suelo firme para que el juego no active nado en mitad de la escalera.
	set_meta("archimago_escalera_inicio_v282", punto_inicio_v282)
	set_meta("archimago_escalera_fin_v282", punto_final_v282)
	set_meta("archimago_escalera_ancho_v282", 6.5)
	print("ECLIPSE V282: acceso a Isla del Archimago creado | escalones=", cantidad_escalones_v282, " | altura=", punto_final_v282.y, " | distancia=", distancia_horizontal_v282)


func crear_isla(pos: Vector3, nombre: String, color: Color, indice: int):
	# V282: vuelve la isla flotante del Archimago y se crea su acceso desde el océano.
	if indice == 7:
		_crear_isla_archimago_glb_v284(pos)
		call_deferred("_crear_acceso_isla_archimago_v284", pos)
		return null
	# V253: la Isla de Sombras usa el GLB descargado, asentado a nivel de costa.
	if indice == 4:
		if _crear_isla_sombra_glb_v243(pos, nombre):
			return
		# Respaldo compacto con la misma costa y capa física que el GLB.
		var cuerpo = StaticBody3D.new()
		cuerpo.position = pos
		cuerpo.collision_layer = 4
		cuerpo.set_meta("ef_no_desactivar_colision", true)
		add_child(cuerpo)
		var forma = CylinderShape3D.new()
		forma.radius = 37.7
		forma.height = 18.0
		var col = CollisionShape3D.new()
		col.shape = forma
		col.position.y = -8.16
		cuerpo.add_child(col)
		var visual = MeshInstance3D.new()
		var malla = CylinderMesh.new()
		malla.top_radius = 37.8
		malla.bottom_radius = 31.0
		malla.height = 18.0
		malla.radial_segments = 48
		visual.mesh = malla
		var material = StandardMaterial3D.new()
		material.albedo_color = Color("#35273e")
		visual.material_override = material
		visual.position.y = -8.16
		cuerpo.add_child(visual)
		# Base cónica sumergida: la isla de respaldo también queda anclada hasta el fondo.
		var roca_sumergida = MeshInstance3D.new()
		roca_sumergida.name = "Roca_Anclaje_Sumergida_Sombras_V263"
		var malla_roca_sumergida = CylinderMesh.new()
		malla_roca_sumergida.top_radius = 38.0
		malla_roca_sumergida.bottom_radius = 22.0
		malla_roca_sumergida.height = 38.0
		malla_roca_sumergida.radial_segments = 48
		roca_sumergida.mesh = malla_roca_sumergida
		roca_sumergida.material_override = material
		roca_sumergida.position.y = -19.2
		roca_sumergida.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cuerpo.add_child(roca_sumergida)
		var colision_roca_sumergida = CollisionShape3D.new()
		var forma_roca_sumergida = CylinderShape3D.new()
		forma_roca_sumergida.radius = 37.8
		forma_roca_sumergida.height = 38.0
		colision_roca_sumergida.shape = forma_roca_sumergida
		colision_roca_sumergida.position.y = -19.2
		cuerpo.add_child(colision_roca_sumergida)
		centros_islas.append(pos)
		objetos_mapa.append(pos)
		zonas_tierra_segura.append({"centro": pos, "radio": Vector2(38, 38), "circular": true})
		# Suelo de llegada fijo: evita que el spawn dependa de los triángulos del modelo descargado.
		if get_node_or_null("Plataforma_Inicio_Isla_Sombras_V242") == null:
			crear_plataforma_inicio_isla_sombra_v242(pos)
		call_deferred("_alinear_respaldo_sombra_v262", pos)
		return
	# V183: Isla de Fuego asentada en el agua; se usa el volcán del GLB, no su cono flotante.
	if indice == 5:
		crear_isla_volcanica_costera_v183(pos)
		return
	# V178: si está descargado Floating Volcano Island, se utiliza como escenario completo.
	var ruta_isla_fuego_v178 = _resolver_isla_fuego_flotante_v178() if indice == 5 else ""
	var usar_isla_fuego_nueva_v178 = false
	if not ruta_isla_fuego_v178.is_empty():
		var visual_isla_fuego_v178 = _poner_glb_visual_v144(
			self,
			ruta_isla_fuego_v178,
			"Isla_Flotante_Fuego_MrEliptik_V178",
			pos,
			Vector3(230, 230, 230),
			0.0
		)
		if visual_isla_fuego_v178 != null:
			var colisiones_isla_v178 = _crear_colisiones_isla_fuego_v178(visual_isla_fuego_v178)
			if colisiones_isla_v178 > 0:
				usar_isla_fuego_nueva_v178 = true
				print("ECLIPSE V181: floating_volcano.glb como isla principal (230 unidades): ", ruta_isla_fuego_v178, " | mallas de terreno con colisión=", colisiones_isla_v178)
			else:
				visual_isla_fuego_v178.queue_free()
				push_warning("V180: el GLB se cargó, pero no apareció la colisión de Base.001. Se utilizará la isla de respaldo.")
		else:
			push_warning("V180: no se pudo instanciar floating_volcano.glb. Se utilizará la isla de respaldo.")

	# La plataforma cilíndrica solo se crea para las islas que no tienen un GLB completo.
	if not usar_isla_fuego_nueva_v178:
		var escala_isla_v173 = 0.52 if indice == 5 else 1.0
		var acantilado = MeshInstance3D.new()
		var forma_acantilado = CylinderMesh.new()
		forma_acantilado.top_radius = 126.0 * escala_isla_v173
		forma_acantilado.bottom_radius = 146.0 * escala_isla_v173
		forma_acantilado.height = 9.0
		forma_acantilado.radial_segments = 48
		acantilado.mesh = forma_acantilado
		var material_acantilado = StandardMaterial3D.new()
		material_acantilado.albedo_color = Color("#30282a") if indice == 5 else Color("#746b5d")
		material_acantilado.roughness = 1.0
		acantilado.material_override = material_acantilado
		acantilado.position = pos + Vector3(0, -4.5, 0)
		add_child(acantilado)

		var playa = MeshInstance3D.new()
		var forma_playa = CylinderMesh.new()
		forma_playa.top_radius = 130.0 * escala_isla_v173
		forma_playa.bottom_radius = 130.0 * escala_isla_v173
		forma_playa.height = 0.08
		forma_playa.radial_segments = 64
		playa.mesh = forma_playa
		var material_playa = StandardMaterial3D.new()
		material_playa.albedo_color = Color("#493632") if indice == 5 else Color("#b6a477")
		material_playa.roughness = 1.0
		playa.material_override = material_playa
		playa.position = pos + Vector3(0, 0.04, 0)
		add_child(playa)

		var terreno = StaticBody3D.new()
		terreno.position = pos
		terreno.set_meta("suelo_excavable", true)
		add_child(terreno)
		var colision_terreno = CollisionShape3D.new()
		var forma_colision = CylinderShape3D.new()
		forma_colision.radius = 126.0 * escala_isla_v173
		forma_colision.height = 0.20
		colision_terreno.shape = forma_colision
		colision_terreno.position.y = 0.10
		terreno.add_child(colision_terreno)

		var superficie = MeshInstance3D.new()
		var forma_superficie = CylinderMesh.new()
		forma_superficie.top_radius = 123.0 * escala_isla_v173
		forma_superficie.bottom_radius = 123.0 * escala_isla_v173
		forma_superficie.height = 0.12
		forma_superficie.radial_segments = 64
		superficie.mesh = forma_superficie
		var material_superficie = StandardMaterial3D.new()
		material_superficie.albedo_color = Color("#603d36") if indice == 5 else color
		material_superficie.roughness = 1.0
		superficie.material_override = material_superficie
		superficie.position.y = 0.14
		terreno.add_child(superficie)

	centros_islas.append(pos)
	objetos_mapa.append(pos)
	var cartel = Label3D.new()
	cartel.text = nombre
	if usar_isla_fuego_nueva_v178:
		# Crédito visible del modelo con licencia CC BY 4.0.
		cartel.text = "Isla Volcánica\nFloating Volcano Island · MrEliptik\nCC BY 4.0"
		cartel.font_size = 26
	else:
		cartel.font_size = 42
	cartel.position = pos + Vector3(0, 2.8 if not usar_isla_fuego_nueva_v178 else 140.0, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.pixel_size = 0.009
	cartel.modulate = Color("#fff2d2")
	add_child(cartel)

	# V252: sin plataforma de llegada especial; se desembarca directamente en la playa.
	# V161: Isla de Cristal con modelos propios del pack Winter Wonderland.
	if indice == 6:
		crear_decoracion_isla_hielo_v161(pos)
		return

	# V178: la isla flotante ya trae volcán, lava y decoración; no se mezclan los packs viejos.
	if indice == 5:
		if usar_isla_fuego_nueva_v178:
			# La isla volcánica recibe vegetación adaptada, colocada sobre superficies caminables.
			call_deferred("crear_vegetacion_isla_fuego_v182", pos)
			return
		crear_decoracion_isla_fuego_v172(pos)
		return

	var rng = RandomNumberGenerator.new()
	rng.seed = 8100 + indice * 73
	for i in range(25):
		var angulo = rng.randf_range(0.0, TAU)
		var distancia = rng.randf_range(24.0, 108.0)
		var punto = Vector3(pos.x + cos(angulo) * distancia, 0.20, pos.z + sin(angulo) * distancia)
		if indice == 4 and Vector2(punto.x - (pos.x - 50.0), punto.z - (pos.z - 30.0)).length() < 12.0:
			continue
		if indice == 1 and i % 3 == 0:
			crear_roca(punto)
		else:
			crear_arbol(punto)
	for i in range(17):
		var angulo_arbusto = rng.randf_range(0.0, TAU)
		var distancia_arbusto = rng.randf_range(28.0, 102.0)
		var punto_arbusto_v242 = Vector3(pos.x + cos(angulo_arbusto) * distancia_arbusto, 0.20, pos.z + sin(angulo_arbusto) * distancia_arbusto)
		if indice == 4 and Vector2(punto_arbusto_v242.x - (pos.x - 50.0), punto_arbusto_v242.z - (pos.z - 30.0)).length() < 12.0:
			continue
		crear_arbusto(punto_arbusto_v242)
	for i in range(7):
		var angulo_roca = rng.randf_range(0.0, TAU)
		var distancia_roca = rng.randf_range(30.0, 105.0)
		var punto_roca_v242 = Vector3(pos.x + cos(angulo_roca) * distancia_roca, 0.20, pos.z + sin(angulo_roca) * distancia_roca)
		if indice == 4 and Vector2(punto_roca_v242.x - (pos.x - 50.0), punto_roca_v242.z - (pos.z - 30.0)).length() < 12.0:
			continue
		crear_roca(punto_roca_v242)
	crear_lago(pos + Vector3(18, 0.20, -18), Vector2(10, 7), 1.6)
	crear_cueva(pos + Vector3(-30, 0.20, 28), nombre + " - Cueva")
	# Cobertura vegetal adicional sobre la superficie seca de esta isla.
	crear_cobertura_bioma(pos, Vector2(228.0, 228.0), color, 990 + indice, 330)
	if indice == 1 or indice == 3:
		crear_recurso_especial(pos + Vector3(35, 0.20, 30), "Cristal dracónico", Color("#a77be8"))
	# V263: la versión de respaldo también garantiza un suelo sólido bajo el spawn.
	if indice == 4:
		if get_node_or_null("Plataforma_Inicio_Isla_Sombras_V242") == null:
			crear_plataforma_inicio_isla_sombra_v242(pos)
		call_deferred("_crear_escalera_costa_sombra_v270", pos)


# V196: buscador GLB flexible. Reconoce el nombre del archivo o una carpeta que contenga LOD0.glb.
func _normalizar_alias_modelo_v196(nombre: String) -> String:
	return nombre.to_lower().replace(" ", "").replace("_", "").replace("-", "").replace(".", "").replace("&", "and")


func _buscar_glb_por_alias_v196(candidatos: Array, carpeta_preferida: String = "") -> String:
	_preparar_indice_modelos_aldea_v190()
	var mejor_ruta = ""
	var mejor_puntuacion = -1
	for elemento in indice_glb_modelos_v155:
		var ruta = str(elemento)
		if ruta.get_extension().to_lower() != "glb" or not ResourceLoader.exists(ruta):
			continue
		var ruta_min = ruta.to_lower()
		if "lod1" in _normalizar_alias_modelo_v196(ruta_min) or "allassets" in _normalizar_alias_modelo_v196(ruta_min):
			continue
		var base = _normalizar_alias_modelo_v196(ruta.get_file().get_basename())
		var segmentos = ruta.get_base_dir().split("/")
		var puntuacion = -1
		for indice_alias in range(candidatos.size()):
			var clave = _normalizar_alias_modelo_v196(str(candidatos[indice_alias]))
			if clave.length() < 3:
				continue
			# Los alias más específicos aparecen primero y tienen prioridad sobre nombres genéricos (Wizard, Pickaxe, Gold).
			var prioridad_alias = (candidatos.size() - indice_alias) * 220
			if base == clave:
				puntuacion = maxi(puntuacion, 1200 + clave.length() + prioridad_alias)
			elif base.contains(clave):
				puntuacion = maxi(puntuacion, 900 + clave.length() + prioridad_alias)
			for segmento in segmentos:
				var carpeta = _normalizar_alias_modelo_v196(str(segmento))
				if carpeta == clave:
					puntuacion = maxi(puntuacion, 700 + clave.length() + prioridad_alias)
				elif carpeta.contains(clave):
					puntuacion = maxi(puntuacion, 500 + clave.length() + prioridad_alias)
		if puntuacion >= 0 and not carpeta_preferida.is_empty() and ruta_min.contains(carpeta_preferida.to_lower()):
			puntuacion += 40
		if puntuacion > mejor_puntuacion:
			mejor_puntuacion = puntuacion
			mejor_ruta = ruta
	if not mejor_ruta.is_empty():
		print("ECLIPSE V196: GLB seleccionado | categoría=", carpeta_preferida, " | ", mejor_ruta)
	return mejor_ruta


func _buscar_modelo_mineral_v196(recurso: String) -> String:
	var alias: Array = []
	match recurso:
		"Hierro":
			alias = ["iron-ore-rock", "iron-ore", "ore-iron", "iron-vein", "iron"]
		"Oro":
			alias = ["gold-ore-rock", "gold-ore", "ore-gold", "gold-vein", "gold"]
		"Cobre":
			alias = ["copper-ore-rock", "copper-ore", "ore-copper", "copper-vein", "copper"]
		"Carbón", "Carbon":
			alias = ["coal-seam-rock", "coal-ore", "ore-coal", "coal-vein", "coal"]
		"Obsidiana":
			alias = ["obsidian-ore", "obsidian-fang-rock", "obsidian-vein", "obsidian-rock", "obsidian", "black-crystal"]
		"Cristal dracónico":
			alias = ["dragon-crystal-ore", "dragon-crystal", "draconic-crystal", "amethyst-cluster", "amethyst", "crystal-cluster", "crystal-ore"]
		"Cristal lunar":
			alias = ["moon-crystal-ore", "moon-crystal", "lunar-crystal", "amethyst-cluster", "crystal-cluster", "crystal-ore"]
		"Esencia arcana":
			alias = ["arcane-crystal-ore", "arcane-crystal", "arcane-ore", "amethyst-cluster", "crystal-cluster", "crystal-ore"]
	return _buscar_glb_por_alias_v196(alias, "minerales")


func _poner_herramienta_glb_en_mano_v198(tipo: String) -> bool:
	# Un único GLB para todos los picos fabricables y otro único GLB para todas las palas.
	var alias: Array = []
	match tipo:
		"pico":
			alias = ["mining-pickaxe", "mining-pick", "pickaxe"]
		"pala":
			alias = ["mining-shovel", "shovel", "spade"]
		_:
			return false
	var ruta = _buscar_glb_por_alias_v196(alias, "minas")
	if ruta.is_empty():
		push_error("V198: no se encontró el modelo único de %s en el GLB del pack de minería." % tipo)
		return false
	var visual = _poner_glb_visual_v144(
		mano, ruta, "Herramienta_Mineria_GLb_V198",
		Vector3(0.0, 0.0, -0.30),
		Vector3(0.88, 0.88, 0.88),
		0.0
	)
	if visual == null:
		push_error("V198: el GLB de %s existe pero no se pudo instanciar: %s" % [tipo, ruta])
		return false
	print("ECLIPSE V198: modelo único compartido | tipo=", tipo, " | ", ruta)
	return true


# V198: colisión sólida para postes GLB, vagonetas y rocas decorativas de la mina.
func _agregar_colision_caja_mina_v198(padre: StaticBody3D, nombre: String, tamano: Vector3, posicion: Vector3) -> void:
	var col = CollisionShape3D.new()
	col.name = nombre
	var forma = BoxShape3D.new()
	forma.size = tamano
	col.shape = forma
	col.position = posicion
	padre.add_child(col)


# V199: la antorcha fabricable usa el mismo GLB en la mano y un foco cálido.
func _poner_antorcha_en_mano_v199() -> bool:
	var ruta = _buscar_glb_por_alias_v196(["low-poly-medieval-torch", "medieval-torch"], "antorchas")
	if ruta.is_empty():
		push_error("V199: falta low-poly-medieval-torch.glb en assets/models/antorchas/.")
		return false
	var visual = _poner_glb_visual_v144(
		mano, ruta, "Antorcha_Mano_GLb_V199",
		Vector3(0.02, -0.04, -0.34), Vector3(0.38, 1.20, 0.38), 0.0
	)
	if visual == null:
		push_error("V199: no se pudo instanciar el GLB de antorcha: " + ruta)
		return false
	var luz = OmniLight3D.new()
	luz.name = "Luz_Antorcha_Mano_V199"
	luz.position = Vector3(0.02, 0.12, -0.78)
	luz.light_color = Color("#ffad65")
	luz.light_energy = 1.35
	luz.omni_range = 11.0
	luz.shadow_enabled = false
	mano.add_child(luz)
	print("ECLIPSE V199: antorcha GLB en la mano con iluminación | ", ruta)
	return true


# V197: antorchas GLB y accesorios del pack de minería.
func _colocar_antorcha_mina_v197(padre: Node3D, posicion: Vector3, giro: float = 0.0) -> Node3D:
	# V232: antorcha exclusiva de pared. No instancia el GLB completo y evita
	# superponer una llama, un palo y otro modelo importado en el mismo sitio.
	var soporte = Node3D.new()
	soporte.name = "Antorcha_Pared_Mina_V232"
	soporte.position = posicion
	soporte.rotation.y = giro
	padre.add_child(soporte)

	var madera = Color("#593a27")
	var madera_clara = Color("#765034")
	var hierro = Color("#393b3d")

	# Placa de anclaje contra la roca y brazo corto que sostiene el mango.
	caja(soporte, Vector3(0.34, 0.48, 0.12), Vector3(0.0, 0.43, 0.40), hierro)
	crear_rama_visual(
		soporte, Vector3(0.0, 0.42, 0.05), Vector3(0.0, 0.42, 0.38),
		0.075, madera_clara
	)

	# Un solo mango vertical, con abrazadera metálica y una única llama.
	crear_cilindro_visual(soporte, Vector3(0.0, 0.52, 0.0), 0.075, 0.075, 1.02, madera, 8)
	crear_cilindro_visual(soporte, Vector3(0.0, 0.91, 0.0), 0.092, 0.092, 0.10, hierro, 8)
	var llama = crear_cono_visual(
		soporte, Vector3(0.0, 1.18, 0.0), 0.16, 0.42, Color("#ff8738")
	)
	llama.name = "Llama_Antorcha_Mina_V232"
	esfera(soporte, Vector3(0.0, 1.22, 0.0), Vector3(0.075, 0.15, 0.075), Color("#ffd56a"))

	var luz = OmniLight3D.new()
	luz.name = "Luz_Antorcha_Mina_V232"
	luz.position = Vector3(0.0, 1.12, 0.0)
	luz.light_color = Color("#ffad65")
	luz.light_energy = 0.85
	luz.omni_range = 8.0
	luz.shadow_enabled = false
	soporte.add_child(luz)
	return soporte

func _colocar_prop_mina_v197(padre: Node3D, alias: Array, nombre: String, posicion: Vector3, tamano: Vector3, giro: float = 0.0) -> Node3D:
	var ruta = _buscar_glb_por_alias_v196(alias, "minas")
	if ruta.is_empty():
		push_warning("V197: falta GLB del pack de minería para " + nombre + " | alias=" + str(alias))
		return null
	return _poner_glb_visual_v144(padre, ruta, nombre, posicion, tamano, giro)


# V129: escalera abierta de mina, sin puerta ni plataforma de ascensor.
func crear_escalera_abierta_mina_v129(padre: Node3D, ancho: float = 2.8, cantidad_pasos: int = 9, altura_inicio: float = 0.9, desnivel: float = 0.19, sentido_z: float = -1.0, ascendente: bool = false):
	var madera = Color("#69472f")
	var madera_clara = Color("#946b43")
	var paso_z = 0.56
	var ultima_y = altura_inicio
	var ultima_z = 0.35

	for i in range(cantidad_pasos):
		var avance = float(i)
		var y = altura_inicio + avance * desnivel if ascendente else altura_inicio - avance * desnivel
		var z = sentido_z * (0.35 + avance * paso_z)
		ultima_y = y
		ultima_z = z
		var escalon = caja(padre, Vector3(ancho, 0.22, 0.72), Vector3(0, y, z), madera, true) as MeshInstance3D
		escalon.name = "Escalon_Mina_V129_%02d" % i
		var borde = caja(padre, Vector3(ancho * 0.94, 0.07, 0.12), Vector3(0, y + 0.13, z - sentido_z * 0.27), madera_clara) as MeshInstance3D
		borde.name = "Borde_Escalon_Mina_V129_%02d" % i

		# Postes de apoyo y barandas laterales cada dos escalones.
		if i % 2 == 0:
			for lado in [-1.0, 1.0]:
				caja(padre, Vector3(0.14, 1.05, 0.14), Vector3(lado * (ancho * 0.5 + 0.12), y + 0.57, z), madera)
	
	var y_final_baranda = ultima_y + (0.30 if ascendente else 0.30)
	for lado in [-1.0, 1.0]:
		var lateral = lado * (ancho * 0.5 + 0.12)
		crear_rama_visual(
			padre,
			Vector3(lateral, altura_inicio + 1.02, sentido_z * 0.35),
			Vector3(lateral, y_final_baranda + 1.02, ultima_z),
			0.11,
			madera_clara
		)

	# La oscuridad al final marca el hueco al que descienden los escalones.
	var hueco = MeshInstance3D.new()
	var forma_hueco = CylinderMesh.new()
	forma_hueco.top_radius = ancho * 0.72
	forma_hueco.bottom_radius = ancho * 0.72
	forma_hueco.height = 0.045
	forma_hueco.radial_segments = 24
	hueco.mesh = forma_hueco
	var material_hueco = StandardMaterial3D.new()
	material_hueco.albedo_color = Color("#090b0d")
	material_hueco.roughness = 1.0
	hueco.material_override = material_hueco
	hueco.position = Vector3(0, ultima_y - 0.34, ultima_z - sentido_z * 0.65)
	padre.add_child(hueco)


# V129: entrada irregular de mina. La boca está abierta y la escalera se pierde bajo tierra.
func crear_boca_mina_abierta_v129(entrada: StaticBody3D):
	var ruta_portal_v153 = _buscar_glb_por_alias_v196([
		"mine-entrance-wooden-portal", "wooden-mine-entrance",
		"mine-entrance", "mine-portal", "mine-entrance-frame"
	], "minas")
	var portal_glb_v153: Node3D = null
	if not ruta_portal_v153.is_empty():
		portal_glb_v153 = _poner_glb_visual_v144(
			entrada, ruta_portal_v153, "Portal_Mina_GLb_V153",
			Vector3(0, 0, -0.25), Vector3(5.0, 4.2, 2.4), 0.0
		)

	if portal_glb_v153 == null:
		push_warning("V197: no se pudo instanciar Mine Entrance Wooden Portal.glb; revisar que el archivo GLB fuente exista.")
		var roca_oscura = Color("#474540")
		var roca_clara = Color("#686259")
		# Respaldo de rocas naturales si todavía no se instaló el GLB.
		for lado in [-1.0, 1.0]:
			esfera(entrada, Vector3(lado * 1.82, 0.62, 0.10), Vector3(1.35, 1.35, 1.15), roca_oscura)
			esfera(entrada, Vector3(lado * 2.15, 1.48, -0.40), Vector3(0.85, 0.92, 1.0), roca_clara)
			esfera(entrada, Vector3(lado * 1.10, 2.52, -0.18), Vector3(1.05, 0.62, 0.95), roca_oscura)
		esfera(entrada, Vector3(0, 3.02, -0.30), Vector3(1.65, 0.60, 1.05), roca_clara)
		# Refuerzo de madera como respaldo visual.
		for lado in [-1.0, 1.0]:
			caja(entrada, Vector3(0.18, 2.75, 0.18), Vector3(lado * 1.48, 1.42, 0.32), Color("#5b3d29"))
		crear_rama_visual(entrada, Vector3(-1.58, 2.72, 0.32), Vector3(1.58, 2.72, 0.32), 0.12, Color("#815b38"))

	# V197: entrada de mina con cartel y antorcha GLB del mismo pack/estética.
	crear_escalera_abierta_mina_v129(entrada, 2.35, 9, 0.78, 0.18, -1.0, false)
	_colocar_antorcha_mina_v197(entrada, Vector3(1.85, 1.15, 0.32), -PI * 0.5)
	_colocar_prop_mina_v197(
		entrada,
		["mine-warning-sign", "mine-warning", "warning-sign", "mine-sign"],
		"Cartel_Advertencia_Mina_GLb_V197",
		Vector3(-2.9, 0.0, 0.1),
		Vector3(1.3, 1.8, 0.28),
		0.0
	)


func crear_cueva(pos: Vector3, nombre: String):
	var entrada = StaticBody3D.new()
	entrada.name = nombre.replace(" ", "_")
	entrada.position = pos
	# Sensor de interacción, no pared física invisible.
	entrada.collision_layer = 2
	entrada.collision_mask = 0
	entrada.set_meta("cueva_entrada", true)
	add_child(entrada)
	registrar_culling_visual(entrada, 185.0)

	# V129: hueco abierto de roca con escalera descendente; no hay puerta ni ascensor.
	crear_boca_mina_abierta_v129(entrada)
	var objetivo_entrada = CollisionShape3D.new()
	var forma_entrada = BoxShape3D.new()
	forma_entrada.size = Vector3(2.0, 2.2, 1.2)
	objetivo_entrada.shape = forma_entrada
	objetivo_entrada.position = Vector3(0, 1.15, 1.35)
	entrada.add_child(objetivo_entrada)
	var cartel = Label3D.new()
	cartel.text = nombre + "\nE PARA DESCENDER"
	cartel.font_size = 30
	cartel.modulate = Color("#f3d69a")
	cartel.position = Vector3(0, 3.85, 1.0)
	entrada.add_child(cartel)
	objetos_mapa.append(pos)

	if not mina_interior_creada:
		crear_interior_mina()
		mina_interior_creada = true


func crear_interior_mina():
	var centro = Vector3(700, -25, 700)
	var sala = StaticBody3D.new()
	sala.name = "Interior_Mina"
	sala.position = centro
	add_child(sala)
	# V232: la sala principal y las galerías comparten exactamente la misma cota de piso.
	# La losa sobresale un poco bajo las uniones para que no queden rendijas en las juntas.
	caja_cueva(sala, Vector3(43.4, 1.15, 43.4), Vector3(0, 0.08, 0), Color("#383b3d"), true)
	# Muros perimetrales con juntas solapadas: no quedan rendijas entre esquinas, techo y suelo.
	caja_cueva(sala, Vector3(42.6, 12.4, 1.45), Vector3(0, 6.0, -20.8), Color("#484744"), true)
	caja_cueva(sala, Vector3(42.6, 12.4, 1.45), Vector3(0, 6.0, 20.8), Color("#484744"), true)
	# V198: las dos aberturas laterales miden lo mismo que el túnel (7.6 m).
	# Los dinteles cierran la franja superior; paredes y techo tienen colisión.
	for lado_mina in [-1.0, 1.0]:
		for lado_z in [-1.0, 1.0]:
			caja_cueva(sala, Vector3(1.55, 12.8, 17.5), Vector3(lado_mina * 21.0, 6.0, lado_z * 12.4), Color("#484744"), true)
		# Dintel solapado con la cubierta del túnel para que no se vea el exterior por arriba.
		caja_cueva(sala, Vector3(1.55, 4.55, 8.1), Vector3(lado_mina * 21.0, 10.02, 0.0), Color("#484744"), true)
		# V232: marco de piedra solapado en el encuentro de cada boca lateral.
		# Refuerza dintel y jambas sin cerrar el paso del túnel.
		caja_cueva(sala, Vector3(1.85, 0.95, 8.35), Vector3(lado_mina * 21.0, 7.35, 0.0), Color("#514d48"), true)
		for z_marco_v232 in [-3.85, 3.85]:
			caja_cueva(sala, Vector3(1.85, 7.5, 0.72), Vector3(lado_mina * 21.0, 3.45, z_marco_v232), Color("#514d48"), true)
	# V233: cuatro machones de roca maciza cubren las juntas de esquina de la cámara.
	for x_esquina_v233 in [-20.5, 20.5]:
		for z_esquina_v233 in [-20.5, 20.5]:
			caja_cueva(sala, Vector3(2.2, 12.8, 2.2), Vector3(x_esquina_v233, 6.0, z_esquina_v233), Color("#514d48"), true)
	crear_galerias_ramificadas_mina(centro, 1)
	caja_cueva(sala, Vector3(43.0, 1.0, 43.0), Vector3(0, 12.0, 0), Color("#292d31"), true)
	_decorar_camara_mina_v226(sala, 42.0, 12.0, 42.0, 1)
	# V232: cuatro antorchas individuales, sujetas a las paredes y sin duplicar el GLB.
	for x_antorcha_v232 in [-13.0, 13.0]:
		_colocar_antorcha_mina_v197(sala, Vector3(x_antorcha_v232, 2.45, -19.78), PI)
		_colocar_antorcha_mina_v197(sala, Vector3(x_antorcha_v232, 2.45, 19.78), 0.0)

	var luz_mina = OmniLight3D.new()
	luz_mina.light_color = Color("#e6a96b")
	luz_mina.light_energy = 1.5
	luz_mina.omni_range = 26
	luz_mina.position = Vector3(0, 8, 0)
	sala.add_child(luz_mina)
	var cristal_luz = OmniLight3D.new()
	cristal_luz.light_color = Color("#6ab8df")
	cristal_luz.light_energy = 1.0
	cristal_luz.omni_range = 11
	cristal_luz.position = Vector3(-11, 1.8, -8)
	sala.add_child(cristal_luz)

	# V129: salida por un hueco con escalones ascendentes. Corregida la posición local del nodo.
	var salida = StaticBody3D.new()
	salida.name = "Salida_Mina"
	salida.position = Vector3(0, 0.0, 15)
	# Sensor solo para el raycast: la capa 2 es detectable por objetivo() (máscara 3)
	# pero no bloquea al jugador (máscara 5).
	salida.collision_layer = 2
	salida.collision_mask = 0
	salida.set_meta("salida_cueva", true)
	sala.add_child(salida)
	crear_escalera_abierta_mina_v129(salida, 2.5, 8, 0.08, 0.22, 1.0, true)
	var salida_col = CollisionShape3D.new()
	var salida_forma = SphereShape3D.new()
	salida_forma.radius = 1.45
	salida_col.shape = salida_forma
	salida_col.position = Vector3(0, 1.0, 0.7)
	salida.add_child(salida_col)
	var texto_salida = Label3D.new()
	texto_salida.text = "ESCALERA A SUPERFICIE\nE"
	texto_salida.font_size = 30
	texto_salida.modulate = Color("#a4edc4")
	texto_salida.position = Vector3(0, 3.0, 1.2)
	salida.add_child(texto_salida)

	# V238: primera capa: solo los cuatro minerales básicos.
	crear_mina(centro + Vector3(-12, 1.0, -8), "Carbón", Color("#454a50"))
	crear_mina(centro + Vector3(12, 1.0, -10), "Carbón", Color("#454a50"))
	crear_mina(centro + Vector3(9, 1.0, 6), "Cobre", Color("#c77c48"))
	crear_mina(centro + Vector3(-14, 1.0, 7), "Cobre", Color("#c77c48"))
	crear_mina(centro + Vector3(-4, 1.0, 2), "Hierro", Color("#9aa4ad"))
	crear_mina(centro + Vector3(15, 1.0, -2), "Hierro", Color("#9aa4ad"))
	crear_mina(centro + Vector3(-16, 1.0, -15), "Oro", Color("#e8bd4b"))
	crear_mina(centro + Vector3(-2, 1.0, 17), "Oro", Color("#e8bd4b"))

	# Montículos enterrados del nivel 1: tampoco esconden minerales de niveles profundos.
	crear_excavacion(centro + Vector3(-5, 0.6, -13), "Hierro", 3)
	crear_excavacion(centro + Vector3(5, 0.6, 11), "Cobre", 2)
	crear_excavacion(centro + Vector3(14, 0.6, 2), "Hierro", 2)
	crear_excavacion(centro + Vector3(16, 0.6, -14), "Oro", 1)
	crear_excavacion(centro + Vector3(-17, 0.6, 16), "Oro", 1)
	crear_escalera_mina(centro + Vector3(15, 0, -14), 2, "BAJAR AL NIVEL 2")

	# Segundo y tercer nivel: cámaras separadas con mejores minerales y más riesgo.
	crear_nivel_mina_extra(2, Vector3(760, -45, 700))
	crear_nivel_mina_extra(3, Vector3(820, -65, 700))


func crear_nivel_mina_extra(nivel: int, centro: Vector3):
	var sala = StaticBody3D.new()
	sala.name = "Interior_Mina_Nivel_%d" % nivel
	sala.position = centro
	add_child(sala)
	# V232: piso más ancho y con la misma altura que el piso de los túneles laterales.
	caja_cueva(sala, Vector3(39.2, 1.15, 39.2), Vector3(0, 0.08, 0), Color("#303438") if nivel == 2 else Color("#262a30"), true)
	# Paredes y techo con solape para cerrar pequeñas fisuras entre piezas.
	caja_cueva(sala, Vector3(38.5, 10.4, 1.45), Vector3(0, 5.0, -18.85), Color("#45413d"), true)
	caja_cueva(sala, Vector3(38.5, 10.4, 1.45), Vector3(0, 5.0, 18.85), Color("#45413d"), true)
	# V198: huecos laterales del tamaño exacto de los túneles; dintel superior y techo sólidos.
	for lado_mina in [-1.0, 1.0]:
		for lado_z in [-1.0, 1.0]:
			caja_cueva(sala, Vector3(1.55, 10.8, 15.5), Vector3(lado_mina * 19.0, 5.0, lado_z * 11.4), Color("#45413d"), true)
		caja_cueva(sala, Vector3(1.55, 3.15, 8.1), Vector3(lado_mina * 19.0, 9.02, 0.0), Color("#45413d"), true)
		# V232: refuerzo de roca alrededor de cada boca, manteniendo el hueco central.
		caja_cueva(sala, Vector3(1.85, 0.85, 8.35), Vector3(lado_mina * 19.0, 7.18, 0.0), Color("#4c4845"), true)
		for z_marco_v232 in [-3.85, 3.85]:
			caja_cueva(sala, Vector3(1.85, 7.0, 0.72), Vector3(lado_mina * 19.0, 3.35, z_marco_v232), Color("#4c4845"), true)
	# V233: machones en las cuatro esquinas para tapar juntas visibles entre paños.
	for x_esquina_v233 in [-18.4, 18.4]:
		for z_esquina_v233 in [-18.4, 18.4]:
			caja_cueva(sala, Vector3(2.1, 10.8, 2.1), Vector3(x_esquina_v233, 5.0, z_esquina_v233), Color("#4c4845"), true)
	crear_galerias_ramificadas_mina(centro, nivel)
	caja_cueva(sala, Vector3(39.0, 1.0, 39.0), Vector3(0, 10.0, 0), Color("#202328"), true)
	_decorar_camara_mina_v226(sala, 38.0, 10.0, 38.0, nivel)
	# V232: antorchas alineadas a las paredes de la cámara; ningún modelo queda en medio del paso.
	for x_antorcha_v232 in [-11.5, 11.5]:
		_colocar_antorcha_mina_v197(sala, Vector3(x_antorcha_v232, 2.25, -17.82), PI)
		_colocar_antorcha_mina_v197(sala, Vector3(x_antorcha_v232, 2.25, 17.82), 0.0)

	var luz = OmniLight3D.new()
	luz.position = Vector3(0, 7, 0)
	luz.omni_range = 23
	luz.light_energy = 1.2 if nivel == 2 else 0.9
	luz.light_color = Color("#d28b5c") if nivel == 2 else Color("#8d79c2")
	sala.add_child(luz)

	var titulo = Label3D.new()
	titulo.text = "NIVEL 2 - GALERÍA DE HIERRO" if nivel == 2 else "NIVEL 3 - ABISMO CRISTALINO"
	titulo.position = Vector3(0, 4.0, -17.5)
	titulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	titulo.font_size = 34
	titulo.modulate = Color("#e5bc86") if nivel == 2 else Color("#c6a9f0")
	sala.add_child(titulo)

	if nivel == 2:
		# V238: nivel 2: solo cristal dracónico y cristal lunar.
		crear_mina(centro + Vector3(-11, 1.0, -7), "Cristal dracónico", Color("#c78ff5"))
		crear_mina(centro + Vector3(10, 1.0, -8), "Cristal lunar", Color("#83c0ef"))
		crear_mina(centro + Vector3(8, 1.0, 8), "Cristal dracónico", Color("#c78ff5"))
		crear_mina(centro + Vector3(-12, 1.0, 9), "Cristal lunar", Color("#83c0ef"))
		crear_excavacion(centro + Vector3(13, 0.6, -1), "Cristal lunar", 2)
		crear_excavacion(centro + Vector3(-4, 0.6, 13), "Cristal dracónico", 2)
		crear_escalera_mina(centro + Vector3(14, 0, 13), 1, "SUBIR AL NIVEL 1")
		crear_escalera_mina(centro + Vector3(-14, 0, -13), 3, "BAJAR AL NIVEL 3")
	else:
		# V238: nivel 3: solo esencia arcana y obsidiana.
		crear_mina(centro + Vector3(-12, 1.0, -8), "Esencia arcana", Color("#6eb9c9"))
		crear_mina(centro + Vector3(12, 1.0, -9), "Obsidiana", Color("#51436f"))
		crear_mina(centro + Vector3(10, 1.0, 9), "Obsidiana", Color("#51436f"))
		crear_mina(centro + Vector3(-12, 1.0, 10), "Esencia arcana", Color("#6eb9c9"))
		crear_excavacion(centro + Vector3(14, 0.6, -13), "Obsidiana", 1)
		crear_excavacion(centro + Vector3(-14, 0.6, 13), "Esencia arcana", 2)
		crear_escalera_mina(centro + Vector3(14, 0, 13), 2, "SUBIR AL NIVEL 2")
		# V197: el tercer nivel queda sin guardián/enemigo de mina, tal como pidió el usuario.


func caja_cueva(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, colision: bool = false):
	var pieza = caja(padre, tam, pos, color, colision)
	pieza.material_override = crear_material_piedra_cueva(color)
	return pieza


func crear_material_piedra_cueva(color: Color) -> ShaderMaterial:
	var clave = "piedra_cueva_v1_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 tono_base : source_color = vec4(0.28, 0.27, 0.25, 1.0);
varying vec3 posicion_mundo_cueva;
float hash_cueva(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}
float ruido_cueva(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash_cueva(i);
	float b = hash_cueva(i + vec3(1.0, 0.0, 0.0));
	float c = hash_cueva(i + vec3(0.0, 1.0, 0.0));
	float d = hash_cueva(i + vec3(1.0, 1.0, 0.0));
	float e = hash_cueva(i + vec3(0.0, 0.0, 1.0));
	float f1 = hash_cueva(i + vec3(1.0, 0.0, 1.0));
	float g = hash_cueva(i + vec3(0.0, 1.0, 1.0));
	float h = hash_cueva(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(a, b, f.x), mix(c, d, f.x), f.y),
		mix(mix(e, f1, f.x), mix(g, h, f.x), f.y), f.z);
}
void vertex() {
	posicion_mundo_cueva = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float manchas = ruido_cueva(posicion_mundo_cueva * 0.72);
	float grano = ruido_cueva(posicion_mundo_cueva * 4.8);
	float estratos = sin(posicion_mundo_cueva.y * 8.0 + ruido_cueva(posicion_mundo_cueva * 1.4) * 3.0);
	float humedad = smoothstep(0.62, 0.88, ruido_cueva(posicion_mundo_cueva * vec3(1.1, 0.45, 1.1)));
	vec3 piedra_oscura = tono_base.rgb * 0.54;
	vec3 piedra_clara = tono_base.rgb * 1.34;
	vec3 base = mix(piedra_oscura, piedra_clara, manchas);
	base *= 0.80 + grano * 0.36;
	base *= 0.91 + estratos * 0.09;
	base -= vec3(0.035) * smoothstep(0.72, 0.92, grano);
	base = mix(base, vec3(0.12, 0.18, 0.19), humedad * 0.22);
	ALBEDO = base;
	ROUGHNESS = 0.98;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tono_base", color)
	materiales_compartidos[clave] = material
	return material


# V226: rompe las superficies lisas de las cámaras con roca irregular, salientes y estalactitas.
func _decorar_camara_mina_v226(padre: Node3D, ancho: float, alto: float, profundidad: float, nivel: int) -> void:
	var rng_v226 = RandomNumberGenerator.new()
	rng_v226.seed = 226000 + nivel * 7919
	var roca_base_v226 = Color("#514b45") if nivel == 1 else (Color("#48434b") if nivel == 2 else Color("#40394f"))

	# Salientes de roca incrustados en las dos paredes del fondo.
	for lado_z_v226 in [-1.0, 1.0]:
		for indice_roca_v226 in range(8):
			var x_roca_v226 = -ancho * 0.40 + float(indice_roca_v226) * ancho * 0.114
			var y_roca_v226 = rng_v226.randf_range(1.0, alto - 1.1)
			var tono_roca_v226 = roca_base_v226.lerp(Color("#81796c"), rng_v226.randf_range(0.04, 0.22))
			var roca_pared_v226 = esfera(
				padre,
				Vector3(x_roca_v226, y_roca_v226, lado_z_v226 * (profundidad * 0.5 - 0.62)),
				Vector3(rng_v226.randf_range(1.0, 2.0), rng_v226.randf_range(0.65, 1.35), rng_v226.randf_range(0.42, 0.78)),
				tono_roca_v226
			)
			roca_pared_v226.rotation = Vector3(
				rng_v226.randf_range(-0.18, 0.18),
				rng_v226.randf_range(-0.45, 0.45),
				rng_v226.randf_range(-0.18, 0.18)
			)

	# Estalactitas de distintos tamaños para que el techo no parezca una placa plana.
	for indice_estalactita_v226 in range(7):
		var x_estalactita_v226 = rng_v226.randf_range(-ancho * 0.38, ancho * 0.38)
		var z_estalactita_v226 = rng_v226.randf_range(-profundidad * 0.38, profundidad * 0.38)
		var largo_estalactita_v226 = rng_v226.randf_range(0.65, 1.45)
		var estalactita_v226 = crear_cilindro_visual(
			padre,
			Vector3(x_estalactita_v226, alto - 0.45, z_estalactita_v226),
			0.025,
			rng_v226.randf_range(0.20, 0.34),
			largo_estalactita_v226,
			roca_base_v226.lightened(0.12),
			7
		)
		estalactita_v226.rotation.x = PI

	# Piedras sueltas junto a las paredes, sin bloquear el camino central.
	for indice_piedra_v226 in range(8):
		var lado_piedra_v226 = -1.0 if indice_piedra_v226 % 2 == 0 else 1.0
		var x_piedra_v226 = lado_piedra_v226 * rng_v226.randf_range(ancho * 0.30, ancho * 0.43)
		var z_piedra_v226 = rng_v226.randf_range(-profundidad * 0.34, profundidad * 0.34)
		# V232: elevadas sobre la cara superior de la losa; antes quedaban enterradas bajo el piso.
		var piedra_suelo_v226 = esfera(
			padre,
			Vector3(x_piedra_v226, 0.82, z_piedra_v226),
			Vector3(rng_v226.randf_range(0.75, 1.35), rng_v226.randf_range(0.35, 0.62), rng_v226.randf_range(0.65, 1.15)),
			roca_base_v226.darkened(rng_v226.randf_range(0.05, 0.20))
		)
		piedra_suelo_v226.rotation.y = rng_v226.randf_range(-PI, PI)


func crear_galerias_ramificadas_mina(centro: Vector3, nivel: int):
	# Dos túneles laterales conectan la cámara principal con pequeñas salas de extracción.
	var estructura = StaticBody3D.new()
	estructura.name = "Galerias_Mina_Nivel_%d" % nivel
	estructura.position = centro
	add_child(estructura)
	var piedra_pared = Color("#514b45") if nivel == 1 else (Color("#46434a") if nivel == 2 else Color("#40394f"))
	var piedra_suelo = Color("#343638") if nivel == 1 else (Color("#2f3036") if nivel == 2 else Color("#282735"))
	var madera_soporte = Color("#62452f")

	for lado in [-1.0, 1.0]:
		var x_tunel = lado * 32.5
		# V198: corredor de 7.6 m de ancho y 7.2 m de alto, con suelo, paredes y techo sólidos.
		# V232: losa inferior y cubierta con solape reforzado en todas las uniones.
		caja_cueva(estructura, Vector3(31.2, 1.15, 8.5), Vector3(x_tunel, 0.08, 0), piedra_suelo, true)
		caja_cueva(estructura, Vector3(31.2, 1.2, 8.5), Vector3(x_tunel, 7.50, 0), piedra_pared, true)
		caja_cueva(estructura, Vector3(30.4, 8.2, 1.25), Vector3(x_tunel, 3.8, -3.8), piedra_pared, true)
		caja_cueva(estructura, Vector3(30.4, 8.2, 1.25), Vector3(x_tunel, 3.8, 3.8), piedra_pared, true)

		# Cámara lateral cerrada, con un extremo de unión abierto hacia el corredor.
		var x_sala = lado * 54.5
		caja_cueva(estructura, Vector3(26.0, 0.95, 24.0), Vector3(x_sala, 0.18, 0), piedra_suelo, true)
		# V235: TECHO REAL de la cámara lateral. Faltaba por completo en versiones anteriores.
		# Se solapa con paredes y tapa el hueco abierto que se veía desde el interior.
		caja_cueva(estructura, Vector3(26.0, 1.25, 24.0), Vector3(x_sala, 7.48, 0), piedra_pared, true)
		caja_cueva(estructura, Vector3(26.0, 8.2, 1.55), Vector3(x_sala, 3.8, -11.4), piedra_pared, true)
		caja_cueva(estructura, Vector3(26.0, 8.2, 1.55), Vector3(x_sala, 3.8, 11.4), piedra_pared, true)
		# V233: esquineros macizos que cubren las juntas entre pared lateral y pared de cierre.
		for x_esquinero_v233 in [-11.5, 11.5]:
			for z_esquinero_v233 in [-10.7, 10.7]:
				caja_cueva(estructura, Vector3(1.9, 8.4, 1.9), Vector3(x_sala + x_esquinero_v233, 3.8, z_esquinero_v233), piedra_pared.lightened(0.05), true)

		# V237: pared que faltaba en el extremo INTERIOR de la cámara lateral.
		# Solo deja una puerta central alineada con el túnel; ambos laterales quedan cerrados.
		var x_pared_interior_v237 = x_sala - lado * 12.5
		for z_pared_v237 in [-7.85, 7.85]:
			caja_cueva(
				estructura,
				Vector3(1.75, 8.0, 7.4),
				Vector3(x_pared_interior_v237, 3.7, z_pared_v237),
				piedra_pared,
				true
			)
		# Tapa exterior más ancha para que el final de la galería nunca quede abierto al cielo.
		caja_cueva(estructura, Vector3(2.8, 8.5, 24.0), Vector3(lado * 66.0, 3.8, 0), piedra_pared, true)

		# V196: si el pack trae un marco de soporte GLB, se usa en lugar de los postes básicos.
		var ruta_soporte_mina_v196 = _buscar_glb_por_alias_v196(
			["timber-support-frame", "timber-mine-support", "wooden-mine-support", "mine-support-frame", "mine-frame", "support-frame"],
			"minas"
		)
		for avance in [23.0, 31.0, 39.0]:
			var posicion_soporte_v198 = Vector3(lado * avance, 0.655, 0.0)
			var soporte_glb_v198: Node3D = null
			if not ruta_soporte_mina_v196.is_empty():
				soporte_glb_v198 = _poner_glb_visual_v144(
					estructura, ruta_soporte_mina_v196, "Soporte_Mina_GLb_V198",
					posicion_soporte_v198, Vector3(6.0, 7.0, 6.1), 0.0
				)
			if soporte_glb_v198 == null:
				push_warning("V228: falta Timber Support Frame.glb; se crea un soporte de madera visible de respaldo.")
				# Respaldo visual: los postes y el dintel se ven y coinciden con sus colisiones.
				for z_poste_v228 in [-3.0, 3.0]:
					caja(estructura, Vector3(0.48, 6.5, 0.48), Vector3(lado * avance, 3.905, z_poste_v228), madera_soporte, false)
					_agregar_colision_caja_mina_v198(
						estructura, "Colision_Poste_Soporte_V228",
						Vector3(0.48, 6.5, 0.48),
						Vector3(lado * avance, 3.905, z_poste_v228)
					)
				caja(estructura, Vector3(0.52, 0.48, 6.45), Vector3(lado * avance, 6.90, 0.0), madera_soporte, false)
			else:
				# Si el GLB existe, las colisiones solo ocupan los postes visibles; queda libre el centro.
				for z_poste_v198 in [-3.0, 3.0]:
					_agregar_colision_caja_mina_v198(
						estructura, "Colision_Poste_Soporte_V198",
						Vector3(0.44, 6.6, 0.44),
						Vector3(lado * avance, 3.905, z_poste_v198)
					)
		# Rieles rectos GLB, 6 módulos por galería, alineados con el eje X del túnel.
		var ruta_riel_v197 = _buscar_glb_por_alias_v196(["straight-mine-rail", "mine-rail-straight", "straight-rail"], "minas")
		if not ruta_riel_v197.is_empty():
			for indice_riel_v197 in range(6):
				var x_riel_v197 = lado * (21.0 + float(indice_riel_v197) * 4.8)
				_poner_glb_visual_v144(
					estructura, ruta_riel_v197, "Riel_Mina_GLb_V197",
					Vector3(x_riel_v197, 0.68, 0.0), Vector3(4.8, 0.24, 1.6), 0.0
				)
		else:
			push_warning("ECLIPSE V224: falta Straight Mine Rail.glb; instalá el pack de minas en assets/models/minas/.")

		# Estalactitas y estalagmitas para evitar que las salas parezcan cajas vacías.
		for punto_roca in [Vector2(-7.0, -7.0), Vector2(6.0, -6.0), Vector2(-6.0, 7.0), Vector2(7.0, 6.0)]:
			var estalactita = crear_cono_visual(estructura, Vector3(x_sala + punto_roca.x, 7.1, punto_roca.y), 0.52, 1.15, piedra_pared.lightened(0.12))
			estalactita.rotation.x = PI
			crear_cono_visual(estructura, Vector3(x_sala + punto_roca.x + 1.4, 0.98, punto_roca.y + 1.1), 0.42, 0.85, piedra_pared.darkened(0.08))

		# V224: detalles GLB del pack de minas para dar variedad real a cada cámara.
		var ruta_roca_grande_v224 = _buscar_glb_por_alias_v196(["large-cave-boulder", "large-boulder", "cave-boulder-large"], "minas")
		if not ruta_roca_grande_v224.is_empty():
			_poner_glb_visual_v144(estructura, ruta_roca_grande_v224, "Roca_Cueva_Grande_GLb_V224",
				Vector3(x_sala - 7.2, 0.655, -7.5), Vector3(2.5, 1.8, 2.3), 0.25)
		var ruta_roca_pequena_v224 = _buscar_glb_por_alias_v196(["small-cave-boulder", "small-boulder", "cave-boulder-small"], "minas")
		if not ruta_roca_pequena_v224.is_empty():
			_poner_glb_visual_v144(estructura, ruta_roca_pequena_v224, "Roca_Cueva_Pequena_GLb_V224",
				Vector3(x_sala + 7.4, 0.655, -7.0), Vector3(1.7, 1.2, 1.5), -0.35)
		var ruta_estalagmitas_v224 = _buscar_glb_por_alias_v196(["stalagmite-cluster", "stalagmite", "stalagmites"], "minas")
		if not ruta_estalagmitas_v224.is_empty():
			_poner_glb_visual_v144(estructura, ruta_estalagmitas_v224, "Estalagmitas_GLb_V224",
				Vector3(x_sala - 7.0, 0.655, 7.0), Vector3(2.0, 2.4, 2.0), 0.15)
		var ruta_columna_roca_v224 = _buscar_glb_por_alias_v196(["natural-rock-column", "rock-column", "cave-column"], "minas")
		if not ruta_columna_roca_v224.is_empty():
			_poner_glb_visual_v144(estructura, ruta_columna_roca_v224, "Columna_Roca_GLb_V224",
				Vector3(x_sala + 7.8, 0.655, 7.2), Vector3(1.6, 3.6, 1.6), 0.0)

		var luz_galeria = OmniLight3D.new()
		luz_galeria.position = Vector3(lado * 46.0, 5.8, 0)
		luz_galeria.omni_range = 13.0
		luz_galeria.light_energy = 0.7 if nivel == 1 else 0.55
		luz_galeria.light_color = Color("#e2a76a") if nivel < 3 else Color("#9e83dc")
		estructura.add_child(luz_galeria)

		# V196: carro GLB del pack de minería; respaldo procedural si el pack no incluye uno.
		var ruta_carro_mina_v196 = _buscar_glb_por_alias_v196(
			["mine-cart", "minecart", "mining-cart", "ore-cart", "ore-wagon"],
			"minas"
		)
		var carro_glb_v196: Node3D = null
		if not ruta_carro_mina_v196.is_empty():
			carro_glb_v196 = _poner_glb_visual_v144(
				estructura, ruta_carro_mina_v196, "Carro_Mina_GLb_V196",
				Vector3(x_sala, 0.655, 7.6), Vector3(1.9, 1.55, 1.65), 0.0
			)
		if carro_glb_v196 == null:
			push_warning("ECLIPSE V224: falta Minecart.glb; instalá el pack de minas en assets/models/minas/.")
		else:
			_agregar_colision_caja_mina_v198(
				estructura, "Colision_Vagoneta_V198",
				Vector3(1.65, 1.05, 1.35), Vector3(x_sala, 1.18, 7.6)
			)
		# Boulder GLB del pack: rocas grandes colocadas al borde de cada cámara.
		var ruta_roca_mina_v197 = _buscar_glb_por_alias_v196(["large-cave-boulder", "large-boulder", "cave-boulder"], "minas")
		if not ruta_roca_mina_v197.is_empty():
			for punto_roca_v198 in [Vector3(-9.2, 0.0, -7.8), Vector3(8.8, 0.0, -7.0), Vector3(-8.5, 0.0, 7.7), Vector3(8.2, 0.0, 7.9)]:
				var posicion_roca_v198 = Vector3(x_sala + punto_roca_v198.x, 0.655, punto_roca_v198.z)
				var roca_glb_v198 = _poner_glb_visual_v144(
					estructura, ruta_roca_mina_v197, "Roca_Cueva_GLb_V198",
					posicion_roca_v198, Vector3(2.8, 2.5, 2.8), 0.0
				)
				if roca_glb_v198 != null:
					_agregar_colision_caja_mina_v198(
						estructura, "Colision_Roca_Cueva_V198",
						Vector3(2.5, 2.3, 2.5), posicion_roca_v198 + Vector3(0.0, 1.15, 0.0)
					)
		else:
			push_warning("V198: no se encontró Large Cave Boulder.glb.")
		# V232: se retira el farol suelto que se mezclaba con las antorchas.
		# Dos antorchas de pared por cámara, orientadas hacia dentro y fuera del túnel.
		_colocar_antorcha_mina_v197(estructura, Vector3(x_sala + 8.0, 2.25, -10.48), PI)
		_colocar_antorcha_mina_v197(estructura, Vector3(x_sala - 8.0, 2.25, 10.48), 0.0)

		# V238: las cámaras laterales respetan exactamente el grupo mineral de cada piso.
		if nivel == 1:
			if lado < 0.0:
				crear_mina(centro + Vector3(lado * 55.0, 1.0, -7.0), "Carbón", Color("#454a50"))
				crear_excavacion(centro + Vector3(lado * 57.0, 0.55, 6.2), "Cobre", 2)
			else:
				crear_mina(centro + Vector3(lado * 55.0, 1.0, -7.0), "Cobre", Color("#c77c48"))
				crear_excavacion(centro + Vector3(lado * 57.0, 0.55, 6.2), "Carbón", 2)
		elif nivel == 2:
			crear_mina(centro + Vector3(lado * 55.0, 1.0, -7.0), "Cristal dracónico", Color("#c78ff5"))
			crear_mina(centro + Vector3(lado * 58.0, 1.0, 6.5), "Cristal lunar", Color("#83c0ef"))
		else:
			crear_mina(centro + Vector3(lado * 55.0, 1.0, -7.0), "Esencia arcana", Color("#6eb9c9"))
			crear_mina(centro + Vector3(lado * 58.0, 1.0, 6.5), "Obsidiana", Color("#51436f"))


	# V234: solo el nivel 2 tiene pared secreta. El nivel 3 queda despejado.
	if nivel == 2:
		crear_pared_secreta_mina(centro + Vector3(-60.0, 1.6, 0.0), -1, 2)


func crear_pared_secreta_mina(pos: Vector3, lado: int, profundidad: int):
	var pared = StaticBody3D.new()
	pared.name = "Pared_Secreta_Mina"
	pared.position = pos
	pared.set_meta("puerta_secreta_mina", true)
	pared.set_meta("lado_secreto", lado)
	pared.set_meta("profundidad_secreta", profundidad)
	add_child(pared)
	caja_cueva(pared, Vector3(0.9, 3.25, 21.4), Vector3.ZERO, Color("#49434e"), true)
	caja_cueva(pared, Vector3(1.0, 0.30, 18.8), Vector3(0, 1.25, 0), Color("#625365"))
	for z_local in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		crear_cono_visual(pared, Vector3(-0.52, 0.35, z_local), 0.35, 0.7, Color("#78717b"))
	var cartel = Label3D.new()
	cartel.text = "ROCA FRACTURADA\nPICO DE HIERRO + E"
	cartel.position = Vector3(0, 2.4, -10.2)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 22
	cartel.modulate = Color("#d5c4e8")
	pared.add_child(cartel)


func abrir_secreto_mina(pared: Node3D):
	if not is_instance_valid(pared):
		return
	if equipado != "Pico hierro":
		mostrar_aviso("La roca está muy dura. Necesitás un Pico de hierro.")
		return
	var punto = pared.global_position
	var lado = float(pared.get_meta("lado_secreto", 1))
	var profundidad = int(pared.get_meta("profundidad_secreta", 3))
	pared.queue_free()
	if profundidad == 2:
		# V238: la cámara secreta del nivel 2 entrega solo minerales medianos.
		crear_cofre_mina(punto + Vector3(lado * 2.8, -1.15, 0), {
			"Cristal dracónico": 3,
			"Cristal lunar": 2
		})
		crear_mina(punto + Vector3(lado * 2.7, -0.60, -6.0), "Cristal lunar", Color("#83c0ef"))
		ganar_xp(22)
		mostrar_aviso("¡Encontraste una cámara oculta de la Galería de Hierro!")
	else:
		# V238: la cámara secreta del nivel 3 entrega solo esencia arcana y obsidiana.
		crear_cofre_mina(punto + Vector3(lado * 2.8, -1.15, 0), {
			"Esencia arcana": 3,
			"Obsidiana": 3
		})
		crear_mina(punto + Vector3(lado * 2.7, -0.60, -6.0), "Obsidiana", Color("#51436f"))
		crear_mina(punto + Vector3(lado * 2.7, -0.60, 6.0), "Esencia arcana", Color("#6eb9c9"))
		ganar_xp(35)
		mostrar_aviso("¡Descubriste la cámara secreta del Abismo Cristalino!")


func crear_cofre_mina(pos: Vector3, botin: Dictionary):
	var cofre = StaticBody3D.new()
	cofre.name = "Cofre_Secreto_Mina"
	cofre.position = pos
	cofre.set_meta("cofre", true)
	cofre.set_meta("abierto", false)
	cofre.set_meta("botin", botin)
	add_child(cofre)
	if not _crear_visual_cofre_glb_v144(cofre):
		caja(cofre, Vector3(1.25, 0.72, 0.92), Vector3(0, 0.38, 0), Color("#60412f"), true)
		var tapa = Node3D.new()
		tapa.position = Vector3(0, 0.76, -0.42)
		cofre.add_child(tapa)
		cofre.set_meta("tapa_cofre", tapa.get_instance_id())
		caja(tapa, Vector3(1.30, 0.16, 0.98), Vector3(0, 0.02, 0.42), Color("#a77a43"))
		for x_local in [-0.43, 0.43]:
			caja(cofre, Vector3(0.09, 0.72, 0.08), Vector3(x_local, 0.38, -0.46), Color("#d2a94e"))
		for i in range(5):
			var z = -0.30 + float(i) * 0.18
			var y = 0.12 + 0.12 * sin(float(i) * PI / 4.0)
			caja(tapa, Vector3(1.22, 0.12, 0.20), Vector3(0, y, 0.42 + z), Color("#875537"))
			for x in [-0.43, 0.43]:
				caja(tapa, Vector3(0.10, 0.14, 0.20), Vector3(x, y + 0.035, 0.42 + z), Color("#cba354"))
		caja(cofre, Vector3(0.24, 0.28, 0.10), Vector3(0, 0.60, -0.49), Color("#d6af58"))
		caja(cofre, Vector3(0.07, 0.10, 0.02), Vector3(0, 0.58, -0.55), Color("#44362c"))
	var cartel = Label3D.new()
	cartel.text = "TESORO OCULTO"
	cartel.position = Vector3(0, 1.45, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 22
	cartel.modulate = Color("#e8cf8f")
	cofre.add_child(cartel)


func crear_escalera_mina(pos: Vector3, destino: int, texto: String):
	var escalera = StaticBody3D.new()
	escalera.name = "Hueco_Escalera_Mina_Nivel_%d" % destino
	escalera.position = pos
	escalera.set_meta("escalera_mina", true)
	escalera.set_meta("destino_mina", destino)
	add_child(escalera)
	# Escalera amplia con barandas que desciende a un pozo oscuro.
	crear_escalera_abierta_mina_v129(escalera, 2.8, 8, 0.95, 0.19, -1.0, false)
	var cartel = Label3D.new()
	cartel.text = texto + "\n[E]"
	cartel.position = Vector3(0, 2.7, 1.1)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 27
	cartel.modulate = Color("#edcf98")
	escalera.add_child(cartel)
	var col = CollisionShape3D.new()
	var forma = SphereShape3D.new()
	forma.radius = 1.5
	col.shape = forma
	col.position = Vector3(0, 1.0, 0.8)
	escalera.add_child(col)


func crear_guardian_mina(pos: Vector3):
	var guardian = CharacterBody3D.new()
	guardian.position = pos
	guardian.set_meta("enemigo", true)
	guardian.set_meta("jefe", false)
	guardian.set_meta("vida", 95)
	guardian.set_meta("vida_max", 95)
	guardian.set_meta("recompensa", 45)
	guardian.set_meta("guardian_mina", true)
	add_child(guardian)
	esfera(guardian, Vector3(0, 1.0, 0), Vector3(0.8, 1.5, 0.75), Color("#4d4759"))
	esfera(guardian, Vector3(0, 1.9, -0.05), Vector3(0.65, 0.65, 0.62), Color("#77678d"))
	for x in [-0.18, 0.18]:
		esfera(guardian, Vector3(x, 1.95, -0.34), Vector3(0.10, 0.10, 0.08), Color("#d7a4ed"))
	var col = CollisionShape3D.new()
	var forma = CapsuleShape3D.new()
	forma.radius = 0.42
	forma.height = 2.1
	col.shape = forma
	col.position.y = 1.0
	guardian.add_child(col)
	detallar_enemigo_v49(guardian, false, true)
	enemigos.append(guardian)


func crear_mina(pos: Vector3, recurso: String, color: Color):
	var nodo = StaticBody3D.new()
	nodo.name = "Veta_" + recurso.replace(" ", "_")
	# V233: el cuerpo conserva su altura original para que el raycast/collider no se hunda.
	# La parte visual usa un pivote separado que baja su origen hasta la cara del piso.
	nodo.position = pos
	# La resistencia sigue la rareza y dureza del mineral; obsidiana es el nivel máximo.
	var vida_mineral_v233 = 24
	match recurso:
		"Carbón", "Carbon":
			vida_mineral_v233 = 12
		"Cobre":
			vida_mineral_v233 = 18
		"Hierro":
			vida_mineral_v233 = 24
		"Oro":
			vida_mineral_v233 = 32
		"Cristal dracónico":
			vida_mineral_v233 = 40
		"Cristal lunar":
			vida_mineral_v233 = 46
		"Esencia arcana":
			vida_mineral_v233 = 52
		"Obsidiana":
			vida_mineral_v233 = 60
	nodo.set_meta("vida", vida_mineral_v233)
	nodo.set_meta("vida_max", vida_mineral_v233)
	nodo.set_meta("tipo", "mina")
	nodo.set_meta("recurso", recurso)
	var cantidad_mineral = 3 if recurso == "Hierro" else (2 if recurso in ["Oro", "Obsidiana"] else 1)
	nodo.set_meta("cantidad", cantidad_mineral)
	add_child(nodo)

	# V233: el origen visual está exactamente en el suelo, separado del origen de colisión.
	var visual_mineral_v233 = Node3D.new()
	visual_mineral_v233.name = "Visual_Mineral_Apoyado_V233"
	visual_mineral_v233.position = Vector3(0.0, -0.345, 0.0)
	nodo.add_child(visual_mineral_v233)
	# Base baja y visible: nunca desaparece aunque falte el GLB o el importador no lo renderice.
	esfera(visual_mineral_v233, Vector3(0.0, 0.20, 0.0), Vector3(1.95, 0.40, 1.70), Color("#55585a"))
	# V235: veta de color grande y visible, siempre presente incluso cuando carga un GLB.
	esfera(visual_mineral_v233, Vector3(-0.22, 0.43, -0.08), Vector3(0.74, 0.78, 0.68), color.darkened(0.10))
	esfera(visual_mineral_v233, Vector3(0.38, 0.34, 0.20), Vector3(0.60, 0.64, 0.58), color.lightened(0.08))
	crear_cono_visual(visual_mineral_v233, Vector3(-0.28, 0.72, -0.06), 0.23, 0.82, color.lightened(0.22))
	crear_cono_visual(visual_mineral_v233, Vector3(0.42, 0.60, 0.18), 0.18, 0.62, color.lightened(0.30))

	# V154: modelos de menas GLB opcionales. Si faltan, queda el mineral procedural original.
	var candidatos_mena_v153: Array[String] = []
	match recurso:
		"Hierro":
			candidatos_mena_v153 = ["iron-ore-rock.glb", "iron-ore.glb", "ore-iron.glb", "iron.glb"]
		"Oro":
			candidatos_mena_v153 = ["gold-ore-rock.glb", "gold-ore.glb", "ore-gold.glb", "gold.glb"]
		"Cobre":
			candidatos_mena_v153 = ["copper-ore-rock.glb", "copper-ore.glb", "ore-copper.glb", "copper.glb"]
		"Carbón", "Carbon":
			candidatos_mena_v153 = ["coal-seam-rock.glb", "coal-ore.glb", "ore-coal.glb", "coal.glb"]
		"Obsidiana":
			candidatos_mena_v153 = ["obsidian-ore.glb", "obsidian-fang-rock.glb", "obsidian-rock.glb", "obsidian.glb"]
		"Cristal dracónico":
			candidatos_mena_v153 = ["dragon-crystal-ore.glb", "dragon-crystal.glb", "amethyst-cluster.glb", "crystal-cluster.glb", "crystal-ore.glb"]
		"Cristal lunar":
			candidatos_mena_v153 = ["moon-crystal-ore.glb", "moon-crystal.glb", "amethyst-cluster.glb", "crystal-cluster.glb", "crystal-ore.glb"]
		"Esencia arcana":
			candidatos_mena_v153 = ["arcane-crystal-ore.glb", "arcane-crystal.glb", "amethyst-cluster.glb", "crystal-cluster.glb", "crystal-ore.glb"]

	var ruta_mena_v153 = _buscar_modelo_mineral_v196(recurso)
	if ruta_mena_v153.is_empty():
		ruta_mena_v153 = _resolver_glb_aldea_v153(candidatos_mena_v153)
	var visual_mena_v153: Node3D = null
	if not ruta_mena_v153.is_empty():
		visual_mena_v153 = _poner_glb_visual_v144(visual_mineral_v233, ruta_mena_v153, "Mena_GLb_V233_" + recurso.replace(" ", "_"), Vector3(0.0, 0.12, 0.0), Vector3(2.3, 2.0, 2.1), 0.0)
		if visual_mena_v153 != null:
			nodo.set_meta("modelo_mineral_glb_v223", ruta_mena_v153)
			var tinte_mineral_v226 = Color.WHITE
			match recurso:
				"Hierro":
					tinte_mineral_v226 = Color("#c2cbd3")
				"Oro":
					tinte_mineral_v226 = Color("#e8bd4b")
				"Cobre":
					tinte_mineral_v226 = Color("#c77c48")
				"Carbón", "Carbon":
					tinte_mineral_v226 = Color("#454a50")
				"Obsidiana":
					tinte_mineral_v226 = Color("#66518e")
				"Cristal dracónico":
					tinte_mineral_v226 = Color("#c78ff5")
				"Cristal lunar":
					tinte_mineral_v226 = Color("#83c0ef")
				"Esencia arcana":
					tinte_mineral_v226 = Color("#6ed4bd")
			if recurso in ["Hierro", "Oro", "Cobre", "Carbón", "Carbon", "Obsidiana", "Cristal dracónico", "Cristal lunar", "Esencia arcana"]:
				_aplicar_tinte_modelo_v223(visual_mena_v153, tinte_mineral_v226)
			print("ECLIPSE V230: veta | mineral=", recurso, " | resistencia=", vida_mineral_v233, " | modelo=", ruta_mena_v153)

	if visual_mena_v153 == null:
		push_warning("ECLIPSE V233: no se pudo cargar GLB de " + recurso + "; se muestran vetas procedurales sobre la base.")
		esfera(visual_mineral_v233, Vector3(-0.38, 0.37, -0.12), Vector3(0.45, 0.55, 0.42), color)
		esfera(visual_mineral_v233, Vector3(0.32, 0.34, 0.18), Vector3(0.4, 0.48, 0.4), color.lightened(0.15))
		crear_cono_visual(visual_mineral_v233, Vector3(-0.48, 0.57, -0.10), 0.20, 0.62, color.lightened(0.22))
		crear_cono_visual(visual_mineral_v233, Vector3(0.30, 0.54, 0.20), 0.17, 0.48, color.lightened(0.30))


	if recurso in ["Cristal dracónico", "Cristal lunar", "Esencia arcana"]:
		var brillo_mineral = OmniLight3D.new()
		brillo_mineral.position = Vector3(0, 1.2, 0)
		brillo_mineral.omni_range = 3.8
		brillo_mineral.light_energy = 0.38
		brillo_mineral.light_color = color
		nodo.add_child(brillo_mineral)
	# V235: caja amplia y alta para que el rayo de cámara detecte la veta y muestre su vida.
	# La base inferior coincide con el suelo y el borde superior alcanza la altura de la mira.
	nodo.set_meta("mineral_hud_v235", true)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(2.25, 2.25, 2.25)
	col.shape = shape
	col.position = Vector3(0.0, 1.10, 0.0)
	nodo.add_child(col)

	# V224: etiqueta visible con el nombre exacto del mineral que representa esta veta.
	var etiqueta_mineral_v224 = Label3D.new()
	etiqueta_mineral_v224.name = "Etiqueta_Mineral_V224"
	etiqueta_mineral_v224.text = recurso.to_upper()
	etiqueta_mineral_v224.position = Vector3(0.0, 2.55, 0.0)
	etiqueta_mineral_v224.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta_mineral_v224.font_size = 26
	etiqueta_mineral_v224.modulate = color.lightened(0.28)
	etiqueta_mineral_v224.outline_size = 5
	nodo.add_child(etiqueta_mineral_v224)
	nodo.set_meta("nombre_mineral_visible_v224", recurso)


func crear_excavacion(pos: Vector3, recurso: String, cantidad: int):
	var monticulo = StaticBody3D.new()
	monticulo.position = pos
	monticulo.set_meta("vida", 12)
	monticulo.set_meta("vida_max", 12)
	monticulo.set_meta("tipo", "tierra")
	monticulo.set_meta("recurso", recurso)
	monticulo.set_meta("cantidad", cantidad)
	add_child(monticulo)
	esfera(monticulo, Vector3(0, 0.32, 0), Vector3(1.5, 0.75, 1.3), Color("#826344"))
	esfera(monticulo, Vector3(0.2, 0.48, -0.12), Vector3(0.75, 0.42, 0.65), Color("#9b7952"))
	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.85
	col.shape = shape
	col.position.y = 0.35
	monticulo.add_child(col)


func entrar_cueva():
	if barco_montado:
		desmontar_barco()
	posicion_exterior_cueva = jugador.global_position
	# V198: nunca quedan enemigos nocturnos activos en las minas.
	for enemigo_mina_v198 in enemigos.duplicate():
		if is_instance_valid(enemigo_mina_v198) and enemigo_mina_v198.has_meta("enemigo_noche_v187"):
			enemigos.erase(enemigo_mina_v198)
			enemigo_mina_v198.queue_free()
	en_cueva = true
	nivel_mina_actual = 1
	jugador.global_position = Vector3(700, -23.35, 711)
	jugador.rotation.y = PI
	jugador.velocity = Vector3.ZERO
	mostrar_aviso("Entraste a la mina. Explorá los túneles laterales y buscá las escaleras.")


func ir_nivel_mina(nivel: int):
	if not en_cueva:
		return
	var centros = {
		1: Vector3(700, -25, 700),
		2: Vector3(760, -45, 700),
		3: Vector3(820, -65, 700)
	}
	if not centros.has(nivel):
		return
	nivel_mina_actual = nivel
	var centro: Vector3 = centros[nivel]
	jugador.global_position = centro + Vector3(0, 1.65, 11)
	jugador.velocity = Vector3.ZERO
	mostrar_aviso("Nivel %d: buscá las galerías laterales y sus cámaras ocultas." % nivel)


func salir_cueva():
	en_cueva = false
	nivel_mina_actual = 0
	jugador.global_position = posicion_exterior_cueva + Vector3(0, 0.1, 1.5)
	jugador.velocity = Vector3.ZERO
	mostrar_aviso("Saliste de la mina")


func crear_cabana(pos: Vector3, giro: float, indice: int) -> void:
	# V195: Mountain Refuge Hut es SOLO para los cinco refugios dispersos del mapa.
	# Las viviendas de las aldeas mantienen el antiguo timber-house.
	var ruta_refugio_v195 = _buscar_modelo_refugio_v190()
	if not ruta_refugio_v195.is_empty():
		var refugio_glb_v195 = _poner_glb_visual_v144(
			self,
			ruta_refugio_v195,
			"Refugio_Disperso_GLb_V195_%d" % indice,
			pos,
			Vector3(8.3, 5.35, 8.2),
			giro
		)
		if refugio_glb_v195 != null:
			objetos_mapa.append(pos)
			refugio_glb_v195.set_meta("cabana", true)
			refugio_glb_v195.set_meta("cabana_indice_v195", indice)
			refugio_glb_v195.set_meta("es_refugio_montana_v190", true)
			_asegurar_colision_glb_edificio_v156(refugio_glb_v195)
			_configurar_puerta_refugio_v190(refugio_glb_v195)
			_crear_interior_casa_refugio_v190(refugio_glb_v195, indice, true)
			registrar_culling_visual(refugio_glb_v195, 220.0)
			print("ECLIPSE V195: REFUGIO DISPERSO GLB INSTANCIADO | índice=", indice, " | ", ruta_refugio_v195)
			return
		push_warning("ECLIPSE V195: se encontró Mountain Refuge Hut pero falló la instancia; se usa el respaldo.")
	else:
		push_error("ECLIPSE V197: no se mostró cabaña procedural. Falta importar el GLB Mountain Refuge Hut original.")
	return


func _crear_cabana_procedural_respaldo_v195(pos: Vector3, giro: float, indice: int):
	objetos_mapa.append(pos)
	var cabana = Node3D.new()
	cabana.position = pos
	cabana.rotation.y = giro
	cabana.set_meta("cabana", true)
	add_child(cabana)

	# Piso, paredes de madera y techo sencillo de refugio abandonado.
	var piso = StaticBody3D.new()
	cabana.add_child(piso)
	caja(piso, Vector3(7.0, 0.25, 6.0), Vector3(0, 0.12, 0), Color("#72543b"), true)
	var paredes = StaticBody3D.new()
	cabana.add_child(paredes)
	caja(paredes, Vector3(7.0, 2.5, 0.22), Vector3(0, 1.35, -3.0), Color("#79583d"), true)
	caja(paredes, Vector3(0.22, 2.5, 6.0), Vector3(-3.5, 1.35, 0), Color("#79583d"), true)
	caja(paredes, Vector3(0.22, 2.5, 6.0), Vector3(3.5, 1.35, 0), Color("#79583d"), true)
	# Pared frontal dividida para dejar una entrada abierta.
	caja(paredes, Vector3(2.1, 2.5, 0.22), Vector3(-2.45, 1.35, 3.0), Color("#79583d"), true)
	caja(paredes, Vector3(2.1, 2.5, 0.22), Vector3(2.45, 1.35, 3.0), Color("#79583d"), true)
	# Techo a dos aguas con vigas, tablones y tejas de madera.
	caja(paredes, Vector3(7.5, 0.18, 6.5), Vector3(0, 2.70, 0), Color("#493a30"), true)
	var faldon_izq = caja(cabana, Vector3(4.45, 0.22, 6.7), Vector3(-1.72, 3.48, 0), Color("#493a30"))
	faldon_izq.rotation.z = 0.36
	var faldon_der = caja(cabana, Vector3(4.45, 0.22, 6.7), Vector3(1.72, 3.48, 0), Color("#594231"))
	faldon_der.rotation.z = -0.36
	caja(cabana, Vector3(0.28, 0.30, 6.9), Vector3(0, 4.17, 0), Color("#765239"))
	for z in [-2.65, -1.35, 0.0, 1.35, 2.65]:
		crear_rama_visual(cabana, Vector3(-3.55, 2.83, z), Vector3(0, 4.08, z), 0.075, Color("#795638"))
		crear_rama_visual(cabana, Vector3(0, 4.08, z), Vector3(3.55, 2.83, z), 0.075, Color("#795638"))
	for lado in [-1.0, 1.0]:
		for z in [-2.5, -1.25, 0.0, 1.25, 2.5]:
			var teja = caja(cabana, Vector3(4.15, 0.045, 0.13), Vector3(lado * 1.72, 3.55, z), Color("#76523a"))
			teja.rotation.z = -lado * 0.36
	for lado in [-1.0, 1.0]:
		for z in [-2.45, -1.20, 0.05, 1.30, 2.55]:
			var liston = caja(cabana, Vector3(0.08, 0.08, 5.9), Vector3(lado * 2.7, 3.22, z), Color("#9a7049"))
			liston.rotation.z = -lado * 0.36
	# Vigas verticales y marcos que dan profundidad a las paredes.
	for x in [-3.35, 3.35]:
		crear_rama_visual(cabana, Vector3(x, 0.18, -2.88), Vector3(x, 2.55, -2.88), 0.10, Color("#5c3e2b"))
		crear_rama_visual(cabana, Vector3(x, 0.18, 2.88), Vector3(x, 2.55, 2.88), 0.10, Color("#5c3e2b"))
	for z in [-2.75, 2.75]:
		crear_rama_visual(cabana, Vector3(-3.3, 2.45, z), Vector3(3.3, 2.45, z), 0.08, Color("#5c3e2b"))
	# Ventanas con vidrio oscuro y marcos gruesos.
	for lado in [-1.0, 1.0]:
		caja(cabana, Vector3(0.055, 0.90, 0.92), Vector3(lado * 3.39, 1.63, -0.75), Color("#293f46"))
		for z in [-1.25, -0.25]:
			caja(cabana, Vector3(0.12, 1.05, 0.10), Vector3(lado * 3.44, 1.63, z), Color("#b28a5a"))
		caja(cabana, Vector3(0.12, 0.10, 1.08), Vector3(lado * 3.44, 1.63, -0.75), Color("#b28a5a"))
	# Puerta entornada, bisagras y chimenea de piedra.
	var puerta = caja(cabana, Vector3(1.05, 2.05, 0.12), Vector3(-1.82, 1.15, 3.10), Color("#543925"))
	puerta.rotation.y = -0.42
	esfera(cabana, Vector3(-2.28, 1.20, 3.02), Vector3(0.055, 0.055, 0.055), Color("#c5a05a"))
	caja(cabana, Vector3(0.70, 1.70, 0.72), Vector3(2.55, 3.10, -2.30), Color("#5e5d59"))
	caja(cabana, Vector3(0.88, 0.16, 0.88), Vector3(2.55, 4.00, -2.30), Color("#3d3d3b"))
	# Leña apilada y un barril junto a la entrada.
	for j in range(5):
		crear_rama_visual(cabana, Vector3(-4.15, 0.16 + float(j % 2) * 0.16, 2.30 + float(j) * 0.12), Vector3(-3.60, 0.16 + float(j % 2) * 0.16, 2.30 + float(j) * 0.12), 0.075, Color("#8b5e3c"))
	crear_cilindro_visual(cabana, Vector3(4.15, 0.43, 2.3), 0.28, 0.32, 0.82, Color("#795338"), 12)

	# Cama interactiva: E permite dormir y adelantar hasta la mañana.
	var cama = StaticBody3D.new()
	cama.position = Vector3(-1.8, 0, -1.3)
	cama.set_meta("cama", true)
	cabana.add_child(cama)
	caja(cama, Vector3(1.8, 0.35, 2.4), Vector3.ZERO, Color("#654b39"), true)
	caja(cama, Vector3(1.65, 0.18, 2.1), Vector3(0, 0.25, 0), Color("#b8b2a0"))
	caja(cama, Vector3(0.65, 0.22, 0.45), Vector3(0, 0.43, -0.72), Color("#e0d5bd"))

	# Cofre persistente: cuerpo, tapa articulada y contenido visible en su menú.
	var cofre = StaticBody3D.new()
	cofre.position = Vector3(1.9, 0, -1.6)
	cofre.set_meta("cofre", true)
	cofre.set_meta("cofre_cabana_indice_v195", indice)
	cofre.set_meta("abierto", false)
	var rng = RandomNumberGenerator.new()
	rng.seed = 7300 + indice * 197
	var botin = {"Madera": rng.randi_range(2, 7), "Piedra": rng.randi_range(1, 5), "Bayas": rng.randi_range(1, 3), "Agua": rng.randi_range(0, 2)}
	if rng.randf() > 0.55:
		botin["Carne cocida"] = 1
	if rng.randf() > 0.72:
		botin["Hierro"] = rng.randi_range(1, 3)
	if rng.randf() > 0.78:
		botin["Cuero"] = 1
	cofre.set_meta("botin", botin)
	cabana.add_child(cofre)
	if not _crear_visual_cofre_glb_v144(cofre):
		caja(cofre, Vector3(1.0, 0.65, 0.75), Vector3(0, 0.38, 0), Color("#80542f"), true)
		var tapa = Node3D.new()
		tapa.position = Vector3(0, 0.72, -0.34)
		cofre.add_child(tapa)
		cofre.set_meta("tapa_cofre", tapa.get_instance_id())
		caja(tapa, Vector3(1.04, 0.16, 0.79), Vector3(0, 0.04, 0.34), Color("#a8753d"))
		for x in [-0.32, 0.32]:
			caja(cofre, Vector3(0.08, 0.68, 0.08), Vector3(x, 0.38, -0.39), Color("#c69a55"))
		caja(cofre, Vector3(0.18, 0.22, 0.045), Vector3(0, 0.58, -0.405), Color("#d5b36c"))
		caja(cofre, Vector3(0.07, 0.09, 0.025), Vector3(0, 0.56, -0.435), Color("#39342f"))
		for x_remache in [-0.40, 0.40]:
			esfera(cofre, Vector3(x_remache, 0.72, -0.405), Vector3(0.035, 0.035, 0.025), Color("#e0bd72"))
	var cartel = Label3D.new()
	cartel.text = "REFUGIO" if indice == 0 else "CABAÑA"
	cartel.position = Vector3(0, 2.15, 3.18)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.modulate = Color("#e5c99b")
	cabana.add_child(cartel)


# V127: materiales PBR de granito y arenisca para la mampostería de las fortalezas.
func material_piedra_castillo_v127(color: Color, indice: int) -> StandardMaterial3D:
	var clave = "piedra_castillo_v127_" + str(indice) + "_" + color.to_html(true)
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as StandardMaterial3D

	var carpeta = "res://assets/models/Naturaleza/Naturaleza/Naturaleza/"
	var archivo_color = "sandstone-cliff-wall_sandstone.jpg" if indice == 2 else "granite-cliff-end-slope_granite.jpg"
	var archivo_normal = "sandstone-cliff-wall_sandstone_normal.jpg" if indice == 2 else "granite-cliff-end-slope_granite_normal.jpg"
	var ruta_color = carpeta + archivo_color
	var ruta_normal = carpeta + archivo_normal
	if not ResourceLoader.exists(ruta_color):
		push_warning("V127: falta la textura de piedra del castillo: " + ruta_color)
		return null

	var material = StandardMaterial3D.new()
	material.albedo_texture = load(ruta_color) as Texture2D
	# El tinte conserva la paleta de cada fortaleza sin ocultar el dibujo de la roca.
	material.albedo_color = color.lightened(0.62)
	material.roughness = 0.96
	material.metallic = 0.0
	material.metallic_specular = 0.22
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.15
	if ResourceLoader.exists(ruta_normal):
		material.normal_texture = load(ruta_normal) as Texture2D
		material.normal_enabled = material.normal_texture != null
		material.normal_scale = 0.42
	materiales_compartidos[clave] = material
	return material


# Reemplaza solo los tonos identificados como piedra. La madera, el hierro,
# las ventanas, los cofres y las luces conservan sus materiales originales.
func aplicar_texturas_piedra_castillo_v127(castillo: Node3D, piedra: Color, piedra_clara: Color, indice: int):
	var tonos_piedra: Array[Color] = [
		piedra,
		piedra.darkened(0.08),
		piedra.darkened(0.12),
		piedra.darkened(0.20),
		piedra_clara,
		piedra_clara.darkened(0.05),
		piedra_clara.darkened(0.06),
		Color("#77736b") if indice != 2 else Color("#b19a72"),
		Color("#45454b"),
		Color("#3d4650"),
		Color("#46505a")
	]
	var cambiadas = 0
	for nodo in castillo.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla == null:
			continue
		var material_original = malla.material_override as StandardMaterial3D
		if material_original == null:
			continue
		for tono in tonos_piedra:
			if material_original.albedo_color == tono:
				var material_texturizado = material_piedra_castillo_v127(tono, indice)
				if material_texturizado != null:
					malla.material_override = material_texturizado
					cambiadas += 1
				break
	print("ECLIPSE V127: piezas de piedra texturizadas = ", cambiadas, " | fortaleza = ", indice)


# V137: acepta las rutas exactas res:// proporcionadas en Godot.
# También conserva compatibilidad con búsquedas por nombre de archivo.
func buscar_modelo_castillo_v128(nombre_archivo: String) -> String:
	print("ECLIPSE V137: BUSCANDO MODELO: ", nombre_archivo)
	var clave = nombre_archivo.get_file().to_lower()
	if cache_rutas_modelos_castillo_v128.has(clave):
		var ruta_guardada = str(cache_rutas_modelos_castillo_v128[clave])
		print("ECLIPSE V137: RUTA EN CACHÉ: ", ruta_guardada)
		return ruta_guardada

	var ruta_directa = nombre_archivo if nombre_archivo.begins_with("res://") else "res://assets/models/" + nombre_archivo
	if ResourceLoader.exists(ruta_directa):
		cache_rutas_modelos_castillo_v128[clave] = ruta_directa
		print("ECLIPSE V137: RUTA EXACTA CONFIRMADA: ", ruta_directa)
		return ruta_directa

	print("ECLIPSE V137: la ruta exacta no respondió; se intenta búsqueda por nombre: ", clave)
	var encontrada = buscar_modelo_castillo_en_carpeta_v128(clave, "res://assets/models")
	if encontrada.is_empty():
		encontrada = buscar_modelo_castillo_en_carpeta_v128(clave, "res://")
	cache_rutas_modelos_castillo_v128[clave] = encontrada
	if encontrada.is_empty():
		push_error("ECLIPSE V137: NO SE ENCONTRÓ EL ARCHIVO: " + nombre_archivo)
	else:
		print("ECLIPSE V137: ARCHIVO ENCONTRADO: ", encontrada)
	return encontrada

func buscar_modelo_castillo_en_carpeta_v128(clave: String, carpeta: String) -> String:
	var directorio = DirAccess.open(carpeta)
	if directorio == null:
		return ""

	directorio.list_dir_begin()
	while true:
		var nombre = directorio.get_next()
		if nombre.is_empty():
			break
		if nombre == "." or nombre == "..":
			continue
		if directorio.current_is_dir():
			if nombre.begins_with("."):
				continue
			var encontrada = buscar_modelo_castillo_en_carpeta_v128(clave, carpeta.path_join(nombre))
			if not encontrada.is_empty():
				directorio.list_dir_end()
				return encontrada
		elif nombre.to_lower() == clave:
			var encontrada = carpeta.path_join(nombre)
			directorio.list_dir_end()
			return encontrada

	directorio.list_dir_end()
	return ""


# Carga un GLB, calcula sus dimensiones reales y lo ajusta a un volumen objetivo.
# No crea colisiones: las colisiones de la fortaleza anterior se conservan.
func poner_modelo_castillo_v128(padre: Node3D, archivo: String, nombre_nodo: String, posicion: Vector3, tamano: Vector3, giro_y: float = 0.0) -> Node3D:
	print("ECLIPSE V137: INICIO DE CARGA: ", archivo)
	var ruta = buscar_modelo_castillo_v128(archivo)
	print("ECLIPSE V137: RUTA RESUELTA PARA ", archivo, " = ", ruta)
	if ruta.is_empty():
		print("ECLIPSE V137: ERROR: no se encontró el archivo ", archivo)
		push_error("ECLIPSE V137: FALLÓ LA BÚSQUEDA de " + archivo)
		return null

	if not ResourceLoader.exists(ruta):
		print("ECLIPSE V137: ERROR: ResourceLoader.exists devolvió false para ", ruta)
		push_error("ECLIPSE V137: ResourceLoader.exists = false: " + ruta)
		return null

	print("ECLIPSE V137: ResourceLoader.exists = true para ", ruta)
	var recurso = ResourceLoader.load(ruta)
	if recurso == null:
		print("ECLIPSE V137: ERROR: ResourceLoader.load devolvió null para ", ruta)
		push_error("ECLIPSE V137: ResourceLoader.load devolvió null: " + ruta)
		return null
	print("ECLIPSE V137: RECURSO CARGADO: ", archivo, " | tipo = ", recurso.get_class())
	var escena = recurso as PackedScene
	if escena == null:
		print("ECLIPSE V137: ERROR: el recurso no es PackedScene: ", archivo)
		push_error("ECLIPSE V137: el archivo no se importó como PackedScene: " + ruta + " | tipo = " + str(recurso.get_class()))
		return null

	var instancia = escena.instantiate()
	if not (instancia is Node3D):
		instancia.free()
		push_warning("V128: el modelo no tiene una raíz 3D válida: " + ruta)
		return null

	var modelo = instancia as Node3D
	var pivote = Node3D.new()
	pivote.name = nombre_nodo
	pivote.position = posicion
	pivote.rotation.y = giro_y
	padre.add_child(pivote)
	pivote.add_child(modelo)
	pivote.force_update_transform()
	modelo.force_update_transform()

	var mallas: Array[MeshInstance3D] = []
	if modelo is MeshInstance3D:
		mallas.append(modelo as MeshInstance3D)
	for nodo in modelo.find_children("*", "MeshInstance3D", true, false):
		var malla_hija = nodo as MeshInstance3D
		if malla_hija != null and not mallas.has(malla_hija):
			mallas.append(malla_hija)

	var limites = AABB()
	var primera_malla = true
	for malla in mallas:
		if malla.mesh == null:
			continue
		malla.force_update_transform()
		var caja_relativa: AABB = pivote.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		if primera_malla:
			limites = caja_relativa
			primera_malla = false
		else:
			limites = limites.merge(caja_relativa)

	print("ECLIPSE V137: instancia creada: ", archivo, " | mallas MeshInstance3D = ", mallas.size())
	if primera_malla or limites.size.x < 0.001 or limites.size.y < 0.001 or limites.size.z < 0.001:
		pivote.queue_free()
		push_error("ECLIPSE V137: el modelo se abrió, pero no tiene mallas 3D con dimensiones válidas: " + ruta)
		return null

	var factor = minf(tamano.x / limites.size.x, minf(tamano.y / limites.size.y, tamano.z / limites.size.z))
	pivote.scale = Vector3.ONE * factor
	var ajuste_local = Vector3(
		-limites.get_center().x * factor,
		-limites.position.y * factor,
		-limites.get_center().z * factor
	)
	pivote.position += Basis(Vector3.UP, giro_y) * ajuste_local

	for malla in mallas:
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	print("ECLIPSE V137: MODELO CARGADO Y COLOCADO = ", archivo, " | ruta = ", ruta, " | dimensiones = ", limites.size, " | escala = ", factor)
	return pivote


# V128: modelos GLB en la fortaleza principal. Si falta un archivo se conserva
# la construcción procedural de V127 como respaldo.
func desactivar_colisiones_castillo_procedural_v133(cuerpo: StaticBody3D):
	# Desactiva solo las colisiones de la arquitectura vieja que ahora es invisible.
	# No toca el suelo, el cofre ni el guardián del castillo.
	cuerpo.collision_layer = 0
	cuerpo.collision_mask = 0
	for nodo_forma in cuerpo.find_children("*", "CollisionShape3D", true, false):
		var forma_colision = nodo_forma as CollisionShape3D
		if forma_colision != null:
			forma_colision.set_deferred("disabled", true)
	print("ECLIPSE V136: colisiones antiguas desactivadas en ", cuerpo.name)


func desactivar_visual_directo_castillo_v133(castillo: Node3D):
	# Banderas y soportes procedurales sueltos de la fachada antigua.
	for hijo in castillo.get_children():
		if hijo is MeshInstance3D:
			hijo.visible = false


# V140: arquitectura modular de Fab. Se priorizan pocas piezas grandes y reutilizables.
# V141: piezas Fab a escala real (1 unidad = 1 metro).
func _poner_modelo_castillo_real_v141(padre: Node3D, archivo: String, nombre_nodo: String, posicion: Vector3, giro_y: float = 0.0) -> Node3D:
	var ruta = buscar_modelo_castillo_v128(archivo)
	if ruta.is_empty() or not ResourceLoader.exists(ruta):
		push_warning("V141: no se encontró el modelo: " + archivo)
		return null
	var recurso = ResourceLoader.load(ruta) as PackedScene
	if recurso == null:
		push_warning("V141: no se pudo importar como PackedScene: " + ruta)
		return null
	var instancia = recurso.instantiate()
	if not (instancia is Node3D):
		instancia.queue_free()
		return null

	var pivote = Node3D.new()
	pivote.name = nombre_nodo
	pivote.position = posicion
	pivote.rotation.y = giro_y
	padre.add_child(pivote)
	pivote.add_child(instancia)
	pivote.force_update_transform()
	instancia.force_update_transform()

	var mallas: Array[MeshInstance3D] = []
	if instancia is MeshInstance3D:
		mallas.append(instancia as MeshInstance3D)
	for nodo in instancia.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla != null and not mallas.has(malla):
			mallas.append(malla)
	var limites = AABB()
	var primera = true
	for malla in mallas:
		if malla.mesh == null:
			continue
		malla.force_update_transform()
		var caja_local: AABB = pivote.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		if primera:
			limites = caja_local
			primera = false
		else:
			limites = limites.merge(caja_local)
	if primera:
		pivote.queue_free()
		push_warning("V141: el modelo no contiene mallas: " + ruta)
		return null

	var ajuste = Vector3(-limites.get_center().x, -limites.position.y, -limites.get_center().z)
	pivote.position += Basis(Vector3.UP, giro_y) * ajuste
	# V192: piedra menos lavada y sombras activas en la arquitectura principal.
	for malla in mallas:
		if malla.mesh == null:
			continue
		for superficie in range(malla.mesh.get_surface_count()):
			var material_original = malla.get_active_material(superficie)
			if material_original is StandardMaterial3D:
				var material_piedra_v192 = (material_original as StandardMaterial3D).duplicate() as StandardMaterial3D
				material_piedra_v192.albedo_color = material_piedra_v192.albedo_color * Color(0.60, 0.62, 0.66, 1.0)
				material_piedra_v192.roughness = maxf(material_piedra_v192.roughness, 0.90)
				material_piedra_v192.metallic_specular = minf(material_piedra_v192.metallic_specular, 0.22)
				if material_piedra_v192.emission_enabled:
					material_piedra_v192.emission_energy_multiplier = minf(material_piedra_v192.emission_energy_multiplier, 0.30)
				malla.set_surface_override_material(superficie, material_piedra_v192)
			# El adoquinado no necesita proyectar sombras; muros y torres sí, incluso en calidad baja.
		if not "adoquin" in nombre_nodo.to_lower() and not "camino" in nombre_nodo.to_lower():
			malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pivote


func _poner_muralla_lateral_glb_v198(padre: Node3D, archivo: String, nombre: String, posicion: Vector3) -> Node3D:
	var ruta = buscar_modelo_castillo_v128(archivo)
	if ruta.is_empty() or not ResourceLoader.exists(ruta):
		push_error("V198: no se encontró el GLB de muralla lateral: " + archivo)
		return null
	var recurso = ResourceLoader.load(ruta) as PackedScene
	if recurso == null:
		push_error("V198: no se pudo cargar la muralla GLB: " + ruta)
		return null
	var pivote = Node3D.new()
	pivote.name = nombre
	padre.add_child(pivote)
	var instancia = recurso.instantiate() as Node3D
	if instancia == null:
		pivote.queue_free()
		return null
	pivote.add_child(instancia)
	pivote.force_update_transform()
	instancia.force_update_transform()

	var mallas: Array[MeshInstance3D] = []
	if instancia is MeshInstance3D:
		mallas.append(instancia as MeshInstance3D)
	for nodo in instancia.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla != null and malla.mesh != null and not mallas.has(malla):
			mallas.append(malla)

	var limites = AABB()
	var primera = true
	for malla in mallas:
		if malla.mesh == null:
			continue
		malla.force_update_transform()
		var caja_local: AABB = pivote.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		if primera:
			limites = caja_local
			primera = false
		else:
			limites = limites.merge(caja_local)
	if primera or limites.size.x < 0.01 or limites.size.y < 0.01 or limites.size.z < 0.01:
		pivote.queue_free()
		push_error("V198: la muralla GLB no tiene dimensiones válidas: " + ruta)
		return null

	# Los tramos laterales deben medir 10.6 m de largo, 8.6 m de alto y 1.45 m de espesor.
	# El eje más largo (X o Z) se alinea con el largo del patio sin asumir cómo exportó el creador el GLB.
	var eje_largo_x = limites.size.x >= limites.size.z
	var giro = PI * 0.5 if eje_largo_x else 0.0
	var escala: Vector3
	if eje_largo_x:
		escala = Vector3(10.6 / limites.size.x, 8.6 / limites.size.y, 1.45 / limites.size.z)
	else:
		escala = Vector3(1.45 / limites.size.x, 8.6 / limites.size.y, 10.6 / limites.size.z)
	pivote.rotation.y = giro
	pivote.scale = escala
	var ajuste = Vector3(
		-limites.get_center().x * escala.x,
		-limites.position.y * escala.y,
		-limites.get_center().z * escala.z
	)
	pivote.position = posicion + Basis(Vector3.UP, giro) * ajuste

	for malla in mallas:
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for superficie in range(malla.mesh.get_surface_count()):
			var material_original = malla.get_active_material(superficie)
			if material_original is StandardMaterial3D:
				var material_piedra = (material_original as StandardMaterial3D).duplicate() as StandardMaterial3D
				material_piedra.albedo_color = material_piedra.albedo_color * Color(0.78, 0.79, 0.82, 1.0)
				material_piedra.roughness = maxf(material_piedra.roughness, 0.9)
				malla.set_surface_override_material(superficie, material_piedra)

	# Núcleo opaco: evita ver el cielo a través de caras abiertas del GLB lateral.
	# Queda dentro del espesor del muro y no bloquea la entrada al castillo.
	var nucleo_muro = caja(padre, Vector3(0.40, 8.15, 10.55), posicion + Vector3(0, 4.08, 0), Color("#77766f"), false)
	if nucleo_muro != null:
		nucleo_muro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# Collider independiente, ligeramente solapado con portón y muro trasero.
	_crear_colision_caja_castillo_v141(
		padre,
		"Colision_" + nombre,
		Vector3(1.62, 8.6, 10.8),
		posicion + Vector3(0.0, 4.3, 0.0)
	)
	print("ECLIPSE V198: lateral GLB visible y sólido | eje largo=", "X" if eje_largo_x else "Z", " | ruta=", ruta)
	return pivote


func _crear_colision_caja_castillo_v141(padre: Node3D, nombre: String, tamano: Vector3, posicion: Vector3) -> StaticBody3D:
	var cuerpo = StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = posicion
	cuerpo.collision_layer = 1
	cuerpo.collision_mask = 1
	padre.add_child(cuerpo)
	var forma = CollisionShape3D.new()
	var caja_colision = BoxShape3D.new()
	caja_colision.size = tamano
	forma.shape = caja_colision
	cuerpo.add_child(forma)
	return cuerpo


func _crear_colision_torre_castillo_v141(padre: Node3D, posicion: Vector3, radio: float = 3.1, alto: float = 10.0) -> StaticBody3D:
	var cuerpo = StaticBody3D.new()
	cuerpo.name = "Colision_Torre_Fab_V141"
	cuerpo.position = posicion
	cuerpo.collision_layer = 1
	cuerpo.collision_mask = 1
	padre.add_child(cuerpo)
	var forma = CollisionShape3D.new()
	var cilindro = CylinderShape3D.new()
	cilindro.radius = radio
	cilindro.height = alto
	forma.shape = cilindro
	forma.position.y = alto * 0.5
	cuerpo.add_child(forma)
	return cuerpo


func _crear_colisiones_malla_castillo_v141(raiz: Node3D) -> void:
	var mallas: Array[MeshInstance3D] = []
	if raiz is MeshInstance3D:
		mallas.append(raiz as MeshInstance3D)
	for nodo in raiz.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla != null and not mallas.has(malla):
			mallas.append(malla)
	for malla in mallas:
		if malla.mesh != null:
			malla.create_trimesh_collision()


func _crear_puerta_glb_castillo_v141(padre: Node3D, archivo: String, nombre: String, posicion: Vector3, ancho: float, alto: float, offset_colision: Vector3, angulo_abierto: float, grupo: String, indice_castillo: int = -1) -> AnimatableBody3D:
	var ruta = buscar_modelo_castillo_v128(archivo)
	if ruta.is_empty() or not ResourceLoader.exists(ruta):
		push_warning("V141: falta la puerta: " + archivo)
		return null
	var recurso = ResourceLoader.load(ruta) as PackedScene
	if recurso == null:
		return null
	var modelo = recurso.instantiate()
	if not (modelo is Node3D):
		modelo.queue_free()
		return null

	var puerta = AnimatableBody3D.new()
	puerta.sync_to_physics = true
	puerta.name = nombre
	puerta.position = posicion
	puerta.collision_layer = 1
	puerta.collision_mask = 1
	puerta.set_meta("puerta", true)
	puerta.set_meta("abierta", false)
	puerta.set_meta("rotacion_cerrada_v141", 0.0)
	puerta.set_meta("rotacion_abierta_v141", angulo_abierto)
	puerta.set_meta("grupo_puerta_v141", grupo)
	puerta.set_meta("indice_castillo_v142", indice_castillo)
	if grupo != "":
		puerta.add_to_group(grupo)
	padre.add_child(puerta)
	puerta.add_child(modelo)

	var colision = CollisionShape3D.new()
	var caja_colision = BoxShape3D.new()
	caja_colision.size = Vector3(ancho, alto, 0.34)
	colision.shape = caja_colision
	colision.position = offset_colision
	puerta.add_child(colision)
	return puerta


func _crear_porton_vertical_castillo_v141(padre: Node3D, archivo: String, posicion: Vector3) -> AnimatableBody3D:
	var ruta = buscar_modelo_castillo_v128(archivo)
	if ruta.is_empty() or not ResourceLoader.exists(ruta):
		push_warning("V141: falta el rastrillo del portón: " + archivo)
		return null
	var recurso = ResourceLoader.load(ruta) as PackedScene
	if recurso == null:
		return null
	var modelo = recurso.instantiate()
	if not (modelo is Node3D):
		modelo.queue_free()
		return null

	var porton = AnimatableBody3D.new()
	porton.sync_to_physics = true
	porton.name = "Rastrillo_Entrada_Fab"
	porton.position = posicion
	porton.collision_layer = 1
	porton.collision_mask = 1
	porton.set_meta("puerta_porton_v141", true)
	porton.set_meta("abierta", false)
	porton.set_meta("posicion_cerrada_v141", posicion)
	porton.set_meta("posicion_abierta_v141", posicion + Vector3(0, 4.8, 0))
	padre.add_child(porton)
	porton.add_child(modelo)
	var colision = CollisionShape3D.new()
	var caja_colision = BoxShape3D.new()
	caja_colision.size = Vector3(4.4, 4.2, 0.38)
	colision.shape = caja_colision
	colision.position.y = 2.1
	porton.add_child(colision)
	return porton


func _crear_tramo_muralla_v143(padre: Node3D, nombre: String, tamano: Vector3, posicion: Vector3, piedra: Color, piedra_clara: Color) -> void:
	var muro_visual = caja(padre, tamano, posicion, piedra)
	var material_muro_v145 = obtener_material_visual(piedra, 0.96, 0.0)
	material_muro_v145.metallic_specular = 0.12
	muro_visual.material_override = material_muro_v145
	_crear_colision_caja_castillo_v141(padre, "Colision_" + nombre, tamano, posicion)

	# Juntas de sillería discretas para que las paredes no parezcan bloques lisos.
	var largo_horizontal = tamano.x >= tamano.z
	var largo = tamano.x if largo_horizontal else tamano.z
	var profundo = tamano.z if largo_horizontal else tamano.x
	var cursos = int(floor(tamano.y / 1.7))
	for fila in range(1, cursos):
		var y = posicion.y - tamano.y * 0.5 + float(fila) * 1.7
		var junta = caja(padre, Vector3(tamano.x + 0.025, 0.035, tamano.z + 0.025), Vector3(posicion.x, y, posicion.z), piedra.darkened(0.20))
		junta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var cantidad_juntas = int(floor(largo / 5.0))
	for fila in range(cursos):
		var y_centro = posicion.y - tamano.y * 0.5 + (float(fila) + 0.5) * 1.7
		var alternar = 1.4 if fila % 2 == 1 else 0.0
		for i in range(1, cantidad_juntas):
			var d = -largo * 0.5 + float(i) * 5.0 + alternar
			if absf(d) >= largo * 0.5 - 0.7:
				continue
			var pos_junta = posicion + (Vector3(d, 0, 0) if largo_horizontal else Vector3(0, 0, d))
			pos_junta.y = y_centro
			var tam_junta = Vector3(0.035, 1.55, profundo + 0.03) if largo_horizontal else Vector3(profundo + 0.03, 1.55, 0.035)
			var junta_vertical = caja(padre, tam_junta, pos_junta, piedra.darkened(0.16))
			junta_vertical.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var cantidad_almenas = int(floor(largo / 3.2))
	var borde_y = posicion.y + tamano.y * 0.5
	var cornisa = caja(padre, Vector3(tamano.x + 0.45, 0.42, tamano.z + 0.45), Vector3(posicion.x, borde_y + 0.18, posicion.z), piedra_clara.darkened(0.08))
	var material_cornisa_v145 = obtener_material_visual(piedra_clara.darkened(0.08), 0.92, 0.0)
	material_cornisa_v145.metallic_specular = 0.12
	cornisa.material_override = material_cornisa_v145
	for i in range(cantidad_almenas):
		var desplazamiento = -largo * 0.5 + 1.6 + float(i) * (largo - 3.2) / maxf(1.0, float(cantidad_almenas - 1))
		var tamano_almena = Vector3(1.15, 1.0, 1.35) if largo_horizontal else Vector3(1.35, 1.0, 1.15)
		var pos_almena = posicion + Vector3(desplazamiento, tamano.y * 0.5 + 0.78, 0) if largo_horizontal else posicion + Vector3(0, tamano.y * 0.5 + 0.78, desplazamiento)
		caja(padre, tamano_almena, pos_almena, piedra_clara)


func _crear_torre_piedra_v143(padre: Node3D, x: float, z: float, piedra: Color, piedra_clara: Color) -> void:
	var cuerpo = MeshInstance3D.new()
	var cilindro = CylinderMesh.new()
	cilindro.top_radius = 2.45
	cilindro.bottom_radius = 2.9
	cilindro.height = 13.2
	cilindro.radial_segments = 16
	cuerpo.mesh = cilindro
	cuerpo.material_override = obtener_material_visual(piedra, 0.9)
	cuerpo.position = Vector3(x, 6.6, z)
	cuerpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(cuerpo)

	var remate = MeshInstance3D.new()
	var cilindro_remate = CylinderMesh.new()
	cilindro_remate.top_radius = 3.05
	cilindro_remate.bottom_radius = 3.05
	cilindro_remate.height = 0.62
	cilindro_remate.radial_segments = 16
	remate.mesh = cilindro_remate
	remate.material_override = obtener_material_visual(piedra_clara.darkened(0.04))
	remate.position = Vector3(x, 13.25, z)
	padre.add_child(remate)

	for i in range(10):
		var angulo = TAU * float(i) / 10.0
		var almena = Vector3(x + cos(angulo) * 2.48, 14.0, z + sin(angulo) * 2.48)
		caja(padre, Vector3(0.9, 1.05, 1.05), almena, piedra_clara)

	_crear_colision_torre_castillo_v141(padre, Vector3(x, 0, z), 2.85, 13.4)



func _resolver_modelo_glb_v145(nombres: Array) -> String:
	for nombre in nombres:
		var ruta = buscar_modelo_castillo_v128(str(nombre))
		if not ruta.is_empty() and ResourceLoader.exists(ruta):
			print("ECLIPSE V145: GLB resuelto: ", ruta)
			return ruta
	push_warning("V145: no se encontró ninguno de estos GLB: " + str(nombres))
	return ""


func _poner_glb_visual_v144(padre: Node3D, ruta: String, nombre: String, posicion: Vector3, tamano_objetivo: Vector3, giro_y: float = 0.0) -> Node3D:
	var ruta_resuelta = ruta if ruta.begins_with("res://") else buscar_modelo_castillo_v128(ruta)
	if ruta_resuelta.is_empty() or not ResourceLoader.exists(ruta_resuelta):
		push_warning("V145: no se encontró el modelo pedido: " + ruta)
		return null
	var recurso = ResourceLoader.load(ruta_resuelta) as PackedScene
	if recurso == null:
		push_warning("V145: no se pudo cargar el GLB: " + ruta_resuelta)
		return null
	var instancia = recurso.instantiate()
	if not (instancia is Node3D):
		instancia.free()
		return null

	var pivote = Node3D.new()
	pivote.name = nombre
	pivote.position = posicion
	pivote.rotation.y = giro_y
	padre.add_child(pivote)
	pivote.add_child(instancia)
	pivote.force_update_transform()
	instancia.force_update_transform()

	var mallas: Array[MeshInstance3D] = []
	if instancia is MeshInstance3D:
		mallas.append(instancia as MeshInstance3D)
	for nodo in instancia.find_children("*", "MeshInstance3D", true, false):
		var malla = nodo as MeshInstance3D
		if malla != null and not mallas.has(malla):
			mallas.append(malla)

	var limites = AABB()
	var primera = true
	for malla in mallas:
		if malla.mesh == null:
			continue
		malla.force_update_transform()
		var caja_local: AABB = pivote.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		if primera:
			limites = caja_local
			primera = false
		else:
			limites = limites.merge(caja_local)
	if primera or limites.size.x < 0.001 or limites.size.y < 0.001 or limites.size.z < 0.001:
		pivote.queue_free()
		push_warning("V145: el GLB no contiene mallas con dimensiones válidas: " + ruta_resuelta)
		return null

	var factor = minf(tamano_objetivo.x / limites.size.x, minf(tamano_objetivo.y / limites.size.y, tamano_objetivo.z / limites.size.z))
	pivote.scale = Vector3.ONE * factor
	var ajuste = Vector3(-limites.get_center().x * factor, -limites.position.y * factor, -limites.get_center().z * factor)
	pivote.position += Basis(Vector3.UP, giro_y) * ajuste

	for malla in mallas:
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var animadores_glb_v145: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(instancia, animadores_glb_v145)
	if animadores_glb_v145.size() > 0:
		activar_animacion_inicial_fauna_v123(instancia)
	else:
		print("ECLIPSE V145: el GLB no trae AnimationPlayer: ", ruta_resuelta)
	return pivote


func _crear_cofre_respaldo_realista_v145(padre: StaticBody3D) -> void:
	var madera = Color("#4b3023")
	var madera_clara = Color("#765039")
	var hierro = Color("#9a835b")
	caja(padre, Vector3(1.18, 0.68, 0.88), Vector3(0, 0.38, 0), madera, true)
	var tapa = Node3D.new()
	tapa.name = "Tapa_Cofre_V145"
	tapa.position = Vector3(0, 0.70, -0.40)
	padre.add_child(tapa)
	padre.set_meta("tapa_cofre", tapa.get_instance_id())
	for i in range(5):
		var z = -0.34 + float(i) * 0.17
		var y = 0.05 + 0.10 * sin(float(i) * PI / 4.0)
		caja(tapa, Vector3(1.16, 0.13, 0.18), Vector3(0, y, z + 0.40), madera_clara)
	for x in [-0.43, 0.43]:
		caja(padre, Vector3(0.10, 0.70, 0.10), Vector3(x, 0.39, -0.43), hierro)
		caja(tapa, Vector3(0.10, 0.78, 0.10), Vector3(x, 0.0, 0.37), hierro)
	caja(padre, Vector3(0.18, 0.24, 0.08), Vector3(0, 0.58, 0.48), hierro)
	esfera(padre, Vector3(0, 0.58, 0.54), Vector3(0.07, 0.07, 0.05), Color("#d7bd7e"))


func _crear_visual_cofre_glb_v144(padre: StaticBody3D) -> bool:
	var ruta_cofre_v145 = _resolver_modelo_glb_v145([
		"treasure-chest.glb",
		"royal-treasure-chest.glb",
		"Treasure Chest.glb"
	])
	if ruta_cofre_v145.is_empty():
		return false
	var visual = _poner_glb_visual_v144(
		padre,
		ruta_cofre_v145,
		"Modelo_Cofre_GLb_V145",
		Vector3.ZERO,
		Vector3(1.65, 1.35, 1.35),
		0.0
	)
	if visual == null:
		return false
	var colision = CollisionShape3D.new()
	var caja_colision = BoxShape3D.new()
	caja_colision.size = Vector3(1.35, 0.92, 1.12)
	colision.shape = caja_colision
	colision.position.y = 0.46
	padre.add_child(colision)
	padre.set_meta("tapa_cofre", 0)
	for nodo in visual.find_children("*", "Node3D", true, false):
		var nombre_nodo = nodo.name.to_lower()
		if "lid" in nombre_nodo or "tapa" in nombre_nodo or "cover" in nombre_nodo:
			padre.set_meta("tapa_cofre", nodo.get_instance_id())
			break
	return true


func _crear_visual_fogata_glb_v144(padre: StaticBody3D, energia: float = 2.0, alcance: float = 6.0) -> void:
	var ruta_fogata_v145 = _resolver_modelo_glb_v145([
		"campfire.glb",
		"burning-campfire.glb",
		"Burning Campfire.glb"
	])
	var visual: Node3D = null
	if not ruta_fogata_v145.is_empty():
		visual = _poner_glb_visual_v144(
			padre,
			ruta_fogata_v145,
			"Modelo_Fogata_GLb_V145",
			Vector3.ZERO,
			Vector3(1.75, 1.20, 1.75),
			0.0
		)

	if visual == null:
		# Respaldo con leños, anillo de piedras y llamas alargadas; evita la esfera naranja antigua.
		for i in range(8):
			var angulo = TAU * float(i) / 8.0
			var roca = esfera(
				padre,
				Vector3(cos(angulo) * 0.48, 0.13, sin(angulo) * 0.48),
				Vector3(0.22, 0.17, 0.20),
				Color("#5f5a52")
			)
			roca.material_override = obtener_material_visual(Color("#5f5a52"), 0.96)
		crear_rama_visual(padre, Vector3(-0.48, 0.22, -0.22), Vector3(0.48, 0.22, 0.22), 0.10, Color("#3c2920"))
		crear_rama_visual(padre, Vector3(-0.42, 0.30, 0.22), Vector3(0.42, 0.30, -0.22), 0.09, Color("#513326"))
		for i in range(3):
			var llama = MeshInstance3D.new()
			var cono_llama = CylinderMesh.new()
			cono_llama.top_radius = 0.015
			cono_llama.bottom_radius = 0.15 - float(i) * 0.025
			cono_llama.height = 0.55 + float(i) * 0.12
			cono_llama.radial_segments = 7
			llama.mesh = cono_llama
			var material_llama = StandardMaterial3D.new()
			material_llama.albedo_color = Color("#e65a1d") if i < 2 else Color("#ffb13b")
			material_llama.emission_enabled = true
			material_llama.emission = material_llama.albedo_color
			material_llama.emission_energy_multiplier = 1.2
			material_llama.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			llama.material_override = material_llama
			llama.position = Vector3((float(i) - 1.0) * 0.10, 0.52, 0)
			padre.add_child(llama)

	var colision = CollisionShape3D.new()
	var forma = CylinderShape3D.new()
	forma.radius = 0.75
	forma.height = 0.30
	colision.shape = forma
	colision.position.y = 0.15
	padre.add_child(colision)
	var fuego = OmniLight3D.new()
	fuego.light_color = Color("#ff963d")
	fuego.light_energy = energia
	fuego.omni_range = alcance
	fuego.position.y = 0.76
	padre.add_child(fuego)


func _crear_puerta_procedural_v144(padre: Node3D, nombre: String, posicion: Vector3, desplazamiento_centro: float, angulo_abierto: float, grupo: String, indice: int) -> AnimatableBody3D:
	var puerta = AnimatableBody3D.new()
	puerta.sync_to_physics = true
	puerta.name = nombre
	puerta.position = posicion
	puerta.collision_layer = 1
	puerta.collision_mask = 1
	puerta.set_meta("puerta", true)
	puerta.set_meta("abierta", false)
	puerta.set_meta("rotacion_cerrada_v141", 0.0)
	puerta.set_meta("rotacion_abierta_v141", angulo_abierto)
	puerta.set_meta("grupo_puerta_v141", grupo)
	puerta.set_meta("indice_castillo_v142", indice)
	puerta.add_to_group(grupo)
	padre.add_child(puerta)

	var madera = Color("#563724")
	var hierro = Color("#b18a4e")
	caja(puerta, Vector3(2.15, 4.2, 0.28), Vector3(desplazamiento_centro, 2.1, 0), madera)
	for i in range(6):
		var x = desplazamiento_centro - 0.88 + float(i) * 0.35
		caja(puerta, Vector3(0.07, 4.05, 0.32), Vector3(x, 2.1, -0.015), hierro.darkened(0.30))
	for y in [0.25, 1.35, 2.85, 3.95]:
		caja(puerta, Vector3(2.22, 0.12, 0.35), Vector3(desplazamiento_centro, y, -0.02), hierro)
	var colision = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = Vector3(2.2, 4.2, 0.34)
	colision.shape = forma
	colision.position = Vector3(desplazamiento_centro, 2.1, 0)
	puerta.add_child(colision)
	return puerta


func _crear_rastrillo_procedural_v144(padre: Node3D, posicion: Vector3) -> AnimatableBody3D:
	var porton = AnimatableBody3D.new()
	porton.sync_to_physics = true
	porton.name = "Rastrillo_Entrada_V144"
	porton.position = posicion
	porton.collision_layer = 1
	porton.collision_mask = 1
	porton.set_meta("puerta_porton_v141", true)
	porton.set_meta("abierta", false)
	porton.set_meta("posicion_cerrada_v141", posicion)
	porton.set_meta("posicion_abierta_v141", posicion + Vector3(0, 4.8, 0))
	padre.add_child(porton)
	for x in range(-5, 6):
		caja(porton, Vector3(0.12, 4.0, 0.12), Vector3(float(x) * 0.72, 2.0, 0), Color("#514b43"))
	for y in [0.35, 1.9, 3.65]:
		caja(porton, Vector3(7.5, 0.15, 0.16), Vector3(0, y, 0), Color("#806542"))
	var colision = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = Vector3(7.5, 4.2, 0.24)
	colision.shape = forma
	colision.position.y = 2.1
	porton.add_child(colision)
	return porton


# V192: torres redondas de esquina, con saeteras, anillos y almenas.
func _crear_torre_esquina_castillo_v192(arquitectura: Node3D, x: float, z: float) -> void:
	var torre = StaticBody3D.new()
	torre.name = "Torre_Esquina_Entrada_V192_%s" % ("Izq" if x < 0.0 else "Der")
	torre.position = Vector3(x, 0.0, z)
	torre.collision_layer = 1
	torre.collision_mask = 1
	torre.set_meta("ef_no_desactivar_colision", true)
	arquitectura.add_child(torre)

	var colision_torre = CollisionShape3D.new()
	var forma_torre = CylinderShape3D.new()
	forma_torre.radius = 2.42
	forma_torre.height = 13.6
	colision_torre.shape = forma_torre
	colision_torre.position.y = 6.8
	torre.add_child(colision_torre)

	var cuerpo_visual = MeshInstance3D.new()
	var malla_cuerpo = CylinderMesh.new()
	malla_cuerpo.top_radius = 2.15
	malla_cuerpo.bottom_radius = 2.55
	malla_cuerpo.height = 13.0
	malla_cuerpo.radial_segments = 16
	cuerpo_visual.mesh = malla_cuerpo
	cuerpo_visual.material_override = obtener_material_visual(Color("#77736b"), 0.94)
	cuerpo_visual.position.y = 6.5
	cuerpo_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	torre.add_child(cuerpo_visual)

	# Zócalo y anillos de piedra más oscura para dar profundidad.
	var zocalo = MeshInstance3D.new()
	var malla_zocalo = CylinderMesh.new()
	malla_zocalo.top_radius = 2.66
	malla_zocalo.bottom_radius = 2.66
	malla_zocalo.height = 0.58
	malla_zocalo.radial_segments = 16
	zocalo.mesh = malla_zocalo
	zocalo.material_override = obtener_material_visual(Color("#4e5157"), 0.96)
	zocalo.position.y = 0.42
	torre.add_child(zocalo)

	for y_anillo_v192 in [4.1, 8.2, 12.55]:
		var anillo = MeshInstance3D.new()
		var malla_anillo = CylinderMesh.new()
		malla_anillo.top_radius = 2.34
		malla_anillo.bottom_radius = 2.34
		malla_anillo.height = 0.24
		malla_anillo.radial_segments = 16
		anillo.mesh = malla_anillo
		anillo.material_override = obtener_material_visual(Color("#aaa18e"), 0.92)
		anillo.position.y = y_anillo_v192
		torre.add_child(anillo)

	# Saeteras orientadas a los cuatro puntos cardinales, dos alturas.
	for altura_saetera in [4.9, 8.6]:
		for direccion_saetera in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var ranura = caja(
				torre,
				Vector3(0.075, 1.18, 0.25) if absf(direccion_saetera.x) > 0.5 else Vector3(0.25, 1.18, 0.075),
				Vector3(direccion_saetera.x * 2.20, altura_saetera, direccion_saetera.y * 2.20),
				Color("#282d33"),
				false
			)
			ranura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Coronamiento defensivo con almenas gruesas.
	var corona = MeshInstance3D.new()
	var malla_corona = CylinderMesh.new()
	malla_corona.top_radius = 2.72
	malla_corona.bottom_radius = 2.72
	malla_corona.height = 0.48
	malla_corona.radial_segments = 16
	corona.mesh = malla_corona
	corona.material_override = obtener_material_visual(Color("#969082"), 0.93)
	corona.position.y = 13.12
	torre.add_child(corona)

	for i_almena in range(12):
		var angulo_almena = TAU * float(i_almena) / 12.0
		var almena = caja(
			torre,
			Vector3(0.82, 1.05, 0.78),
			Vector3(cos(angulo_almena) * 2.25, 13.85, sin(angulo_almena) * 2.25),
			Color("#aaa18f"),
			false
		)
		almena.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


# V184: muralla lateral continua, alineada con el patio y las torres del Gatehouse.
func _crear_muralla_lateral_castillo_v186(arquitectura: Node3D, lado: float) -> void:
	var nombre_lado = "Izquierda" if lado < 0.0 else "Derecha"
	var muro = StaticBody3D.new()
	muro.name = "Muralla_Lateral_" + nombre_lado + "_V186"
	muro.position = Vector3(lado * 10.9, 0.0, -0.25)
	muro.collision_layer = 1
	muro.collision_mask = 1
	# V186: el culling no debe desactivar nunca la colisión de estas murallas.
	muro.set_meta("ef_no_desactivar_colision", true)
	arquitectura.add_child(muro)

	# Un único collider largo, ancho y alto: el jugador no atraviesa las juntas visuales.
	var colision_muro = CollisionShape3D.new()
	colision_muro.name = "Colision_Continua_Muralla_V186"
	var forma_muro = BoxShape3D.new()
	forma_muro.size = Vector3(1.55, 9.0, 22.6)
	colision_muro.shape = forma_muro
	colision_muro.position = Vector3(0, 4.5, 0)
	muro.add_child(colision_muro)

	# V192: mampostería gris cálida, con base oscura y coronamiento de piedra.
	var pared_piedra_v192 = Color("#77766f")
	var piedra_base_v192 = Color("#50535a")
	var piedra_borde_v192 = Color("#969184")
	var piedra_contrafuerte_v192 = Color("#858176")
	caja(muro, Vector3(1.30, 8.25, 22.35), Vector3(0, 4.18, 0), pared_piedra_v192, false)
	var paño_principal_v192 = muro.get_child(muro.get_child_count() - 1) as MeshInstance3D
	if paño_principal_v192 != null:
		paño_principal_v192.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	caja(muro, Vector3(1.52, 0.62, 22.55), Vector3(0, 0.31, 0), piedra_base_v192, false)
	caja(muro, Vector3(1.50, 0.42, 22.55), Vector3(0, 8.30, 0), piedra_borde_v192, false)

	# Contrafuertes marcados que conectan el muro con las torres.
	for z_pilastra in [-10.6, -7.0, -3.5, 0.0, 3.5, 7.0, 10.6]:
		caja(muro, Vector3(1.62, 8.65, 0.92), Vector3(0, 4.33, z_pilastra), piedra_contrafuerte_v192, false)
		caja(muro, Vector3(1.75, 0.34, 1.08), Vector3(0, 8.72, z_pilastra), Color("#a29b8c"), false)

	# Juntas de sillares más oscuras para romper el aspecto de bloque liso.
	for y_banda in [1.55, 3.25, 4.95, 6.65]:
		caja(muro, Vector3(1.34, 0.10, 22.4), Vector3(0, y_banda, 0), Color("#5e5e59"), false)

	# Almenas con piedra contrastada en toda la muralla.
	for i in range(12):
		var z_almena = -10.4 + float(i) * 1.9
		caja(muro, Vector3(1.42, 0.92, 1.08), Vector3(0, 8.95, z_almena), Color("#a19a8c"), false)

	# Ventanas de saetera en ambas caras: oscuras, estrechas y sin huecos de colisión.
	for cara_muro_v192 in [-1.0, 1.0]:
		for z_saetera_v192 in [-7.6, -3.8, 0.0, 3.8, 7.6]:
			caja(muro, Vector3(0.055, 1.22, 0.24), Vector3(cara_muro_v192 * 0.665, 4.85, z_saetera_v192), Color("#292e34"), false)
			caja(muro, Vector3(0.075, 1.38, 0.055), Vector3(cara_muro_v192 * 0.68, 4.85, z_saetera_v192 - 0.17), piedra_borde_v192, false)
			caja(muro, Vector3(0.075, 1.38, 0.055), Vector3(cara_muro_v192 * 0.68, 4.85, z_saetera_v192 + 0.17), piedra_borde_v192, false)

	# Bloques terminales solapados con la muralla trasera y el Gatehouse.
	for z_terminal in [-11.15, 10.65]:
		caja(muro, Vector3(1.72, 9.15, 1.15), Vector3(0, 4.55, z_terminal), Color("#817d73"), false)

	# Las murallas siguen siendo sólidas incluso a distancia.
	print("ECLIPSE V192: muralla reforzada y texturizada: ", muro.name, " | collider=1.55 x 9 x 22.6")

func agregar_modelos_castillo_v128(castillo: Node3D, torre: StaticBody3D, visuales_porton: Array[MeshInstance3D], indice: int) -> bool:
	var carpeta = "res://assets/models/castillo_fab/"
	var archivo_porton = carpeta + "SM_F16_Gatehouse_Block.glb"
	var archivo_muralla = carpeta + "SM_F16_Curtain_Wall_10m.glb"
	var archivo_muralla_corta = carpeta + "SM_F16_Curtain_Wall_5m.glb"
	var archivo_torre = carpeta + "SM_F16_Tower_Round_r400.glb"
	var archivo_trono = "res://assets/models/trono/oak-throne.glb"
	var archivo_piso = carpeta + "SM_F16_Ground_Cobbles_4m.glb"
	var archivo_puerta_izq = carpeta + "SM_F16_Gate_Leaf_Oak_Left.glb"
	var archivo_puerta_der = carpeta + "SM_F16_Gate_Leaf_Oak_Right.glb"
	var archivo_rastrillo = carpeta + "SM_F16_Portcullis_Oak_Iron.glb"

	for archivo in [archivo_porton, archivo_muralla, archivo_muralla_corta, archivo_torre, archivo_piso, archivo_puerta_izq, archivo_puerta_der, archivo_rastrillo]:
		var ruta_comprobada = buscar_modelo_castillo_v128(archivo)
		if ruta_comprobada.is_empty() or not ResourceLoader.exists(ruta_comprobada):
			push_warning("V141: falta un modelo esencial; se conserva la fortaleza anterior: " + archivo)
			return false

	var arquitectura = Node3D.new()
	arquitectura.name = "Arquitectura_Fab_V141"
	castillo.add_child(arquitectura)

	# Patio a escala real: 24 x 20 m.
	for fila in range(5):
		for columna in range(6):
			var x_piso = -10.0 + float(columna) * 4.0
			var z_piso = -8.0 + float(fila) * 4.0
			var baldosa = _poner_modelo_castillo_real_v141(arquitectura, archivo_piso, "Adoquin_Fab_V141", Vector3(x_piso, 0, z_piso))
			if baldosa == null:
				arquitectura.queue_free()
				return false
	_crear_colision_caja_castillo_v141(arquitectura, "Colision_Patio_Fab_V141", Vector3(24.0, 0.35, 20.0), Vector3(0, -0.18, 0))

	# Gatehouse al frente, sin reajustar su escala original.
	var entrada = _poner_modelo_castillo_real_v141(arquitectura, archivo_porton, "Gatehouse_Fab_V141", Vector3(0, 0, 9.5))
	if entrada == null:
		arquitectura.queue_free()
		return false
	# V149: no generar colisión trimesh en todo el Gatehouse; producía paredes invisibles dentro del arco.

	# Muralla trasera: dos tramos de 10 m y uno de 5 m. El pequeño solape evita rendijas.
	var muro_trasero_a = _poner_modelo_castillo_real_v141(arquitectura, archivo_muralla, "Muro_Trasero_10m_A", Vector3(-7.45, 0, -10))
	var muro_trasero_b = _poner_modelo_castillo_real_v141(arquitectura, archivo_muralla_corta, "Muro_Trasero_5m", Vector3(0, 0, -10))
	var muro_trasero_c = _poner_modelo_castillo_real_v141(arquitectura, archivo_muralla, "Muro_Trasero_10m_B", Vector3(7.45, 0, -10))
	if muro_trasero_a == null or muro_trasero_b == null or muro_trasero_c == null:
		arquitectura.queue_free()
		return false

	# V198: los cuatro laterales son GLB medidos y ajustados al hueco entre Gatehouse y muro trasero.
	# Cada tramo mide 10.6 m y se solapa con el tramo vecino para que no quede cielo visible.
	for lado_lateral_v198 in [-1.0, 1.0]:
		for z_lateral_v198 in [4.35, -5.55]:
			var nombre_muro_v198 = "Muro_Lateral_GLB_V198_%s_%s" % ["I" if lado_lateral_v198 < 0.0 else "D", str(z_lateral_v198)]
			var segmento_lateral_v198 = _poner_muralla_lateral_glb_v198(
				arquitectura,
				archivo_muralla,
				nombre_muro_v198,
				Vector3(lado_lateral_v198 * 10.9, 0.0, z_lateral_v198)
			)
			if segmento_lateral_v198 == null:
				arquitectura.queue_free()
				push_error("V198: no se pudo montar uno de los cuatro laterales GLB del castillo.")
				return false
	print("ECLIPSE V198: castillo con Gatehouse GLB, muro trasero GLB y cuatro laterales GLB sólidos.")

	# V149: prolongar el camino de adoquines hasta el exterior de la entrada.
	for z_camino_v149 in [12.0, 16.0, 20.0]:
		for x_camino_v149 in [-4.0, 0.0, 4.0]:
			var losa_entrada_v149 = _poner_modelo_castillo_real_v141(
				arquitectura, archivo_piso, "Adoquin_Entrada_V149",
				Vector3(x_camino_v149, 0, z_camino_v149)
			)
			if losa_entrada_v149 == null:
				arquitectura.queue_free()
				return false
	_crear_colision_caja_castillo_v141(
		arquitectura, "Colision_Camino_Entrada_V149",
		Vector3(12.0, 0.35, 12.0), Vector3(0, -0.18, 16.0)
	)

	# V150: se elimina el tramo GLB mal ubicado; los laterales visibles se reconstruyen en su posición de colisión.

	# El Gatehouse incluye sus dos torres delanteras. Solo añadimos las dos torres traseras.
	for lado in [-1.0, 1.0]:
		var pos_torre_trasera_v142 = Vector3(lado * 10.0, 0, -9.0)
		var torre_trasera_v142 = _poner_modelo_castillo_real_v141(arquitectura, archivo_torre, "Torre_Trasera_Fab_V142", pos_torre_trasera_v142)
		if torre_trasera_v142 == null:
			arquitectura.queue_free()
			return false
		_crear_colision_torre_castillo_v141(arquitectura, pos_torre_trasera_v142, 3.1, 11.0)

	# Colisión continua y cerrada: los cuerpos no pasan entre las piezas.
	_crear_colision_caja_castillo_v141(arquitectura, "Colision_Muralla_Trasera_V141", Vector3(25.0, 8.5, 1.1), Vector3(0, 4.25, -10.0))

	# Puertas dobles de madera y rastrillo elevable.
	var grupo_puertas_castillo_v142 = "puertas_castillo_principal_v142_%d" % indice
	var puerta_izquierda = _crear_puerta_glb_castillo_v141(arquitectura, archivo_puerta_izq, "Puerta_Castillo_Izquierda", Vector3(-2.1, 0, 11.0), 2.2, 4.0, Vector3(1.05, 2.0, 0), -1.28, grupo_puertas_castillo_v142, indice)
	var puerta_derecha = _crear_puerta_glb_castillo_v141(arquitectura, archivo_puerta_der, "Puerta_Castillo_Derecha", Vector3(2.1, 0, 11.0), 2.2, 4.0, Vector3(-1.05, 2.0, 0), 1.28, grupo_puertas_castillo_v142, indice)
	var rastrillo = _crear_porton_vertical_castillo_v141(arquitectura, archivo_rastrillo, Vector3(0, 0, 11.25))
	if puerta_izquierda == null or puerta_derecha == null or rastrillo == null:
		arquitectura.queue_free()
		return false

	# No hay casita ni sala cerrada: el trono queda visible al fondo del patio abierto.
	var trono_jefe_v142 = _poner_modelo_castillo_real_v141(arquitectura, archivo_trono, "Trono_Jefe_Fab_V142", Vector3(0, 0, -7.1), 0.0)
	if trono_jefe_v142 != null:
		_restaurar_color_trono_v149(trono_jefe_v142)
		castillo.set_meta("trono_instalado_v142", true)
		castillo.set_meta("trono_jefe_id_v142", trono_jefe_v142.get_instance_id())
	else:
		castillo.set_meta("trono_instalado_v142", false)
		push_warning("V142: falta res://assets/models/trono/oak-throne.glb; descargá Oak Throne para ver el asiento del jefe.")

	# Fogatas GLB y cofre único integrados en el patio Fab.
	for punto_fuego in [Vector3(-7.0, 0, -3.5), Vector3(7.0, 0, -3.5)]:
		var fogata = StaticBody3D.new()
		fogata.name = "Fogata_Castillo_Fab_V146"
		fogata.position = punto_fuego
		arquitectura.add_child(fogata)
		_crear_visual_fogata_glb_v144(fogata, 0.9, 7.0)
		registrar_peligro_fuego(fogata, 2.8, 9.0)

	var cofre_castillo = StaticBody3D.new()
	cofre_castillo.name = "Cofre_Tesoro_Castillo_Fab_V146"
	cofre_castillo.position = Vector3(8.0, 0, -1.5)
	cofre_castillo.set_meta("cofre", true)
	cofre_castillo.set_meta("cofre_castillo_indice_v139", indice)
	cofre_castillo.set_meta("abierto", false)
	var botin_castillo = {"Hierro": randi_range(1, 3), "Madera": randi_range(1, 3), "Monedas": 8 + indice * 4}
	if indice >= 3:
		botin_castillo["Cristal lunar"] = 1
	cofre_castillo.set_meta("botin", botin_castillo)
	arquitectura.add_child(cofre_castillo)
	if not _crear_visual_cofre_glb_v144(cofre_castillo):
		_crear_cofre_respaldo_realista_v145(cofre_castillo)
	var cartel_cofre = Label3D.new()
	cartel_cofre.text = "TESORO"
	cartel_cofre.position = Vector3(0, 1.75, 0)
	cartel_cofre.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_cofre.font_size = 24
	cartel_cofre.modulate = Color("#e8cf8f")
	cofre_castillo.add_child(cartel_cofre)

	# Reemplazar la arquitectura vieja solo después de confirmar las piezas principales.
	var muro_anterior = castillo.get_node_or_null("Murallas") as StaticBody3D
	if muro_anterior != null:
		desactivar_colisiones_castillo_procedural_v133(muro_anterior)
		muro_anterior.queue_free()
	if torre != null:
		desactivar_colisiones_castillo_procedural_v133(torre)
		torre.queue_free()
	var suelo_anterior = castillo.get_node_or_null("Suelo_Procedural")
	if suelo_anterior != null:
		suelo_anterior.queue_free()
	desactivar_visual_directo_castillo_v133(castillo)

	print("ECLIPSE V151: CASTILLO ACTUALIZADO | muros laterales visibles de piedra y almenas | camino conservado")
	return true

func _actualizar_agachado_v206() -> void:
	if forma_jugador_v206 == null or colision_jugador_v206 == null or camara == null:
		return
	var pedido_agacharse = (
		Input.is_action_pressed("agacharse_v209")
		or Input.is_key_pressed(KEY_CTRL)
		or Input.is_physical_key_pressed(KEY_CTRL)
		or tecla_ctrl_agacharse_v207
	) and not nadando and not barco_montado and not dragon_montado
	if pedido_agacharse == jugador_agachado_v206:
		return

	jugador_agachado_v206 = pedido_agacharse
	if jugador_agachado_v206:
		var diferencia_altura = ALTURA_JUGADOR_NORMAL_V206 - ALTURA_JUGADOR_AGACHADO_V206
		forma_jugador_v206.height = ALTURA_JUGADOR_AGACHADO_V206
		colision_jugador_v206.position.y = -diferencia_altura * 0.5
		camara.position.y = 0.22
		if is_instance_valid(cuerpo_ref):
			cuerpo_ref.scale.y = 0.78
			cuerpo_ref.position.y = -0.12
		print("ECLIPSE V209: jugador agachado con CTRL.")
		mostrar_aviso("Agachado. Soltá CTRL para levantarte.")
	else:
		forma_jugador_v206.height = ALTURA_JUGADOR_NORMAL_V206
		colision_jugador_v206.position.y = 0.0
		camara.position.y = 0.65
		if is_instance_valid(cuerpo_ref):
			cuerpo_ref.scale.y = 1.0
			cuerpo_ref.position.y = -0.02
		print("ECLIPSE V209: jugador de pie.")
		mostrar_aviso("Te pusiste de pie.")


func _crear_colisiones_perimetro_castle_keep_v206(padre: Node3D) -> void:
	# El GLB completo no recibe colisión trimesh: eso tapaba también el arco de entrada.
	# Se bloquean únicamente los cuatro lados del recinto, dejando el acceso central libre.
	var altura_muralla = 8.2
	var centro_altura = altura_muralla * 0.5
	# Castle with keep tiene una muralla exterior de 44 m: su frente/entrada queda en +Z al importarlo en Godot.
	var semiancho = 22.0
	var semilargo = 22.0
	var grosor = 2.0
	var ancho_paso = 5.6
	var ancho_tramo_frontal = semiancho - ancho_paso * 0.5

	_crear_colision_caja_castillo_v141(
		padre, "Colision_Muralla_Izquierda_CastleKeep_V207",
		Vector3(grosor, altura_muralla, semilargo * 2.0),
		Vector3(-semiancho, centro_altura, 0.0)
	)
	_crear_colision_caja_castillo_v141(
		padre, "Colision_Muralla_Derecha_CastleKeep_V207",
		Vector3(grosor, altura_muralla, semilargo * 2.0),
		Vector3(semiancho, centro_altura, 0.0)
	)
	_crear_colision_caja_castillo_v141(
		padre, "Colision_Muralla_Trasera_CastleKeep_V207",
		Vector3(semiancho * 2.0, altura_muralla, grosor),
		Vector3(0.0, centro_altura, -semilargo)
	)
	for lado in [-1.0, 1.0]:
		_crear_colision_caja_castillo_v141(
			padre, "Colision_Fachada_CastleKeep_V207_%s" % str(lado),
			Vector3(ancho_tramo_frontal, altura_muralla, grosor),
			Vector3(lado * (ancho_paso * 0.5 + ancho_tramo_frontal * 0.5), centro_altura, semilargo)
		)


func _crear_reja_interactiva_castle_keep_v206(padre: Node3D) -> void:
	# El StaticBody usa la capa 2: el jugador no choca con este sensor,
	# pero el raycast de interacción sí puede seleccionarlo.
	var objetivo_reja = StaticBody3D.new()
	objetivo_reja.name = "Objetivo_Reja_CastleKeep_V206"
	objetivo_reja.position = Vector3(0.0, 0.0, 22.2)
	objetivo_reja.collision_layer = 2
	objetivo_reja.collision_mask = 0
	objetivo_reja.set_meta("castle_keep_gate_v206", true)
	objetivo_reja.set_meta("abierta", false)
	padre.add_child(objetivo_reja)

	var sensor = CollisionShape3D.new()
	var forma_sensor = BoxShape3D.new()
	forma_sensor.size = Vector3(5.0, 4.8, 1.8)
	sensor.shape = forma_sensor
	sensor.position.y = 2.4
	objetivo_reja.add_child(sensor)

	# Bloqueador físico separado: el jugador choca con él mientras la reja está baja.
	# Usa la capa 3 para que el raycast seleccione el sensor de interacción y no este bloqueador.
	var bloqueador_reja = StaticBody3D.new()
	bloqueador_reja.name = "Bloqueador_Fisico_Reja_CastleKeep_V206"
	bloqueador_reja.position = objetivo_reja.position
	bloqueador_reja.collision_layer = 4
	bloqueador_reja.collision_mask = 0
	padre.add_child(bloqueador_reja)
	var forma_bloqueador = CollisionShape3D.new()
	var caja_bloqueador = BoxShape3D.new()
	caja_bloqueador.size = Vector3(4.9, 4.7, 0.9)
	forma_bloqueador.shape = caja_bloqueador
	forma_bloqueador.position.y = 2.35
	bloqueador_reja.add_child(forma_bloqueador)
	objetivo_reja.set_meta("bloqueador_reja_shape_id_v206", forma_bloqueador.get_instance_id())

	# Rastrillo propio para garantizar que se pueda levantar aun si el GLB
	# exportó la reja unida a una malla grande.
	var visual_reja = Node3D.new()
	visual_reja.name = "Reja_Visual_CastleKeep_V206"
	visual_reja.position = Vector3(0.0, 0.0, 22.2)
	padre.add_child(visual_reja)

	var material_reja = StandardMaterial3D.new()
	material_reja.albedo_color = Color("#424b55")
	material_reja.metallic = 0.72
	material_reja.roughness = 0.34
	for barra in range(9):
		var x_barra = -2.0 + float(barra) * 0.5
		var pieza_vertical = caja(visual_reja, Vector3(0.095, 4.1, 0.12), Vector3(x_barra, 2.05, 0.0), Color("#424b55"))
		pieza_vertical.material_override = material_reja
	for altura in [0.32, 1.42, 2.56, 3.72]:
		var pieza_horizontal = caja(visual_reja, Vector3(4.35, 0.12, 0.16), Vector3(0.0, altura, 0.0), Color("#424b55"))
		pieza_horizontal.material_override = material_reja

	objetivo_reja.set_meta("visual_reja_id_v206", visual_reja.get_instance_id())
	objetivo_reja.set_meta("posicion_reja_cerrada_v206", visual_reja.position)
	print("ECLIPSE V206: helper antiguo de reja no utilizado en Castle with keep.")


func _crear_puerta_respaldo_castle_keep_v207(padre: Node3D, nombre: String, posicion: Vector3, lado: float, grupo: String, indice: int) -> AnimatableBody3D:
	var puerta = AnimatableBody3D.new()
	puerta.sync_to_physics = true
	puerta.name = nombre
	puerta.position = posicion
	puerta.collision_layer = 1
	puerta.collision_mask = 1
	puerta.set_meta("puerta", true)
	puerta.set_meta("abierta", false)
	puerta.set_meta("rotacion_cerrada_v141", 0.0)
	puerta.set_meta("rotacion_abierta_v141", -1.28 * lado)
	puerta.set_meta("grupo_puerta_v141", grupo)
	puerta.set_meta("indice_castillo_v142", indice)
	puerta.add_to_group(grupo)
	padre.add_child(puerta)

	var centro_x = 1.08 * lado
	var madera = caja(puerta, Vector3(2.16, 3.85, 0.24), Vector3(centro_x, 1.93, 0.0), Color("#68452e"))
	var borde = Color("#9a7043")
	for y in [0.18, 1.05, 2.80, 3.66]:
		caja(puerta, Vector3(2.12, 0.10, 0.30), Vector3(centro_x, y, 0.0), borde)
	for x_local in [-0.82, 0.82]:
		caja(puerta, Vector3(0.10, 3.75, 0.30), Vector3(centro_x + x_local, 1.93, 0.0), borde)
	var refuerzo = Color("#424b55")
	for y in [0.75, 1.95, 3.15]:
		var banda = caja(puerta, Vector3(2.08, 0.10, 0.34), Vector3(centro_x, y, 0.02), refuerzo)
		var material_banda = StandardMaterial3D.new()
		material_banda.albedo_color = refuerzo
		material_banda.metallic = 0.62
		material_banda.roughness = 0.42
		banda.material_override = material_banda

	var colision = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = Vector3(2.16, 3.85, 0.38)
	colision.shape = forma
	colision.position = Vector3(centro_x, 1.93, 0.0)
	puerta.add_child(colision)
	return puerta


func _crear_puertas_dobles_castle_keep_v207(padre: Node3D, indice: int) -> void:
	var grupo = "castle_keep_puertas_v207_%d" % indice
	var archivo_izq = "SM_F16_Gate_Leaf_Oak_Left.glb"
	var archivo_der = "SM_F16_Gate_Leaf_Oak_Right.glb"
	var ruta_izquierda = "res://assets/models/castillo_fab/" + archivo_izq
	var ruta_derecha = "res://assets/models/castillo_fab/" + archivo_der
	var puerta_izquierda: AnimatableBody3D = null
	var puerta_derecha: AnimatableBody3D = null
	if ResourceLoader.exists(ruta_izquierda):
		puerta_izquierda = _crear_puerta_glb_castillo_v141(
			padre, ruta_izquierda, "Puerta_Interior_Izquierda_CastleKeep_V207",
			Vector3(-2.2, 0.0, 19.45), 2.2, 4.0, Vector3(1.05, 2.0, 0.0),
			-1.28, grupo, indice
		)
	if ResourceLoader.exists(ruta_derecha):
		puerta_derecha = _crear_puerta_glb_castillo_v141(
			padre, ruta_derecha, "Puerta_Interior_Derecha_CastleKeep_V207",
			Vector3(2.2, 0.0, 19.45), 2.2, 4.0, Vector3(-1.05, 2.0, 0.0),
			1.28, grupo, indice
		)
	if puerta_izquierda == null:
		puerta_izquierda = _crear_puerta_respaldo_castle_keep_v207(
			padre, "Puerta_Interior_Izquierda_Respaldo_V207",
			Vector3(-2.2, 0.0, 19.45), 1.0, grupo, indice
		)
	if puerta_derecha == null:
		puerta_derecha = _crear_puerta_respaldo_castle_keep_v207(
			padre, "Puerta_Interior_Derecha_Respaldo_V207",
			Vector3(2.2, 0.0, 19.45), -1.0, grupo, indice
		)
	var objetivo_reja = padre.get_node_or_null("Objetivo_Reja_CastleKeep_V206") as Node3D
	if is_instance_valid(objetivo_reja):
		var ids: Array = []
		if is_instance_valid(puerta_izquierda):
			ids.append(puerta_izquierda.get_instance_id())
		if is_instance_valid(puerta_derecha):
			ids.append(puerta_derecha.get_instance_id())
		objetivo_reja.set_meta("puertas_dobles_ids_v207", ids)
	print("ECLIPSE V207: helper de portones dobles conservado como respaldo, no instanciado.")


func _retirar_portones_del_glb_castle_keep_v209(raiz: Node) -> void:
	# La entrada queda libre por ahora: no añadimos hojas de puerta desalineadas.
	for hijo in raiz.get_children():
		var nombre = hijo.name.to_lower().replace("-", "_").replace(" ", "_")
		var es_hoja_o_rastrillo = (
			"portcullis" in nombre
			or "rastrillo" in nombre
			or "gate_leaf" in nombre
			or "gateleaf" in nombre
			or "door_leaf" in nombre
			or "oak_gate" in nombre
			or "oak_door" in nombre
			or "gate_door" in nombre
		)
		if es_hoja_o_rastrillo and hijo is Node3D:
			print("ECLIPSE V209: se retira puerta/rastrillo del modelo para liberar el arco: ", hijo.name)
			hijo.free()
		else:
			_retirar_portones_del_glb_castle_keep_v209(hijo)


func _actualizar_bloqueo_reja_castle_keep_v206(shape_id: int, bloqueada: bool) -> void:
	var forma = instance_from_id(shape_id) as CollisionShape3D if shape_id != 0 else null
	if is_instance_valid(forma):
		forma.set_deferred("disabled", not bloqueada)


func _interactuar_reja_castle_keep_v206(obj: Node3D) -> void:
	var abierta = bool(obj.get_meta("abierta", false))
	var abrir = not abierta
	obj.set_meta("abierta", abrir)
	var visual_id = int(obj.get_meta("visual_reja_id_v206", 0))
	var visual = instance_from_id(visual_id) as Node3D if visual_id != 0 else null
	var bloqueador_id = int(obj.get_meta("bloqueador_reja_shape_id_v206", 0))
	var ids_puertas_dobles: Array = obj.get_meta("puertas_dobles_ids_v207", [])

	# Al cerrar, el paso se bloquea enseguida. Al abrir, se libera cuando la reja termina de subir.
	if not abrir:
		_actualizar_bloqueo_reja_castle_keep_v206(bloqueador_id, true)
	if is_instance_valid(visual):
		var posicion_cerrada: Vector3 = obj.get_meta("posicion_reja_cerrada_v206", Vector3(0.0, 0.0, 22.2))
		var posicion_abierta = posicion_cerrada + Vector3(0.0, 4.9, 0.0)
		var tween_reja = create_tween()
		tween_reja.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween_reja.tween_property(visual, "position", posicion_abierta if abrir else posicion_cerrada, 1.0)
		if abrir:
			tween_reja.tween_callback(Callable(self, "_actualizar_bloqueo_reja_castle_keep_v206").bind(bloqueador_id, false))
	elif abrir:
		_actualizar_bloqueo_reja_castle_keep_v206(bloqueador_id, false)

	for id_puerta in ids_puertas_dobles:
		var puerta_doble = instance_from_id(int(id_puerta)) as Node3D
		if not is_instance_valid(puerta_doble):
			continue
		puerta_doble.set_meta("abierta", abrir)
		var angulo_puerta = float(puerta_doble.get_meta("rotacion_abierta_v141", 1.28))
		var tween_doble = create_tween()
		tween_doble.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween_doble.tween_property(
			puerta_doble, "rotation:y",
			angulo_puerta if abrir else 0.0, 0.9
		)
	mostrar_aviso("Portones abiertos. Entrá al castillo." if abrir else "Portones cerrados.")


func _crear_trono_respaldo_v205(padre: Node3D, posicion: Vector3, giro: float) -> Node3D:
	var trono = Node3D.new()
	trono.name = "Trono_Respaldo_CastleWithKeep_V205"
	trono.position = posicion
	trono.rotation.y = giro
	padre.add_child(trono)
	var madera = Color("#68452d")
	var madera_clara = Color("#94683e")
	var metal = Color("#b18b4f")
	caja(trono, Vector3(1.45, 0.22, 1.05), Vector3(0, 0.78, 0), madera)
	caja(trono, Vector3(1.32, 1.55, 0.22), Vector3(0, 1.62, -0.43), madera_clara)
	caja(trono, Vector3(0.20, 1.05, 0.95), Vector3(-0.62, 1.12, 0), madera)
	caja(trono, Vector3(0.20, 1.05, 0.95), Vector3(0.62, 1.12, 0), madera)
	for lado in [-1.0, 1.0]:
		caja(trono, Vector3(0.18, 0.95, 0.18), Vector3(lado * 0.56, 0.48, -0.32), madera)
		caja(trono, Vector3(0.18, 0.95, 0.18), Vector3(lado * 0.56, 0.48, 0.34), madera)
		caja(trono, Vector3(0.28, 0.12, 0.28), Vector3(lado * 0.62, 1.62, 0.02), metal)
	caja(trono, Vector3(1.42, 0.13, 0.12), Vector3(0, 2.42, -0.40), metal)
	return trono


func _montar_castle_with_keep_v205(castillo: Node3D, indice: int) -> bool:
	var ruta_castillo = buscar_modelo_castillo_v128("castle-with-keep.glb")
	if ruta_castillo.is_empty() or not ResourceLoader.exists(ruta_castillo):
		push_warning("V205: no se encontró castle-with-keep.glb en assets/models. Se conserva el castillo anterior.")
		return false

	var arquitectura = Node3D.new()
	arquitectura.name = "Arquitectura_CastleWithKeep_V205"
	castillo.add_child(arquitectura)

	var modelo = _poner_modelo_castillo_real_v141(
		arquitectura,
		ruta_castillo,
		"Castle_With_Keep_GLB_V205",
		Vector3.ZERO,
		0.0
	)
	if modelo == null:
		arquitectura.queue_free()
		push_warning("V205: no se pudo montar Castle with keep. Se conserva el castillo anterior.")
		return false

	# El modelo mide cerca de 49 x 50 m; 0.60 conserva su aspecto grande y lo adapta a la isla.
	# También se escala el desplazamiento usado para centrarlo y apoyarlo en el suelo.
	modelo.scale = Vector3.ONE * 0.60
	modelo.position *= 0.60
	_retirar_portones_del_glb_castle_keep_v209(modelo)
	# V209: colisión trimesh de las mallas reales. Las murallas y torres son sólidas;
	# el hueco del arco se conserva porque no se agrega una caja que lo tape.
	_crear_colisiones_malla_castillo_v141(modelo)
	print("ECLIPSE V209: colisiones reales de malla generadas. No se agregan portones separados.")

	# Trono al costado del torreón, en el patio interior y orientado hacia la entrada.
	var posicion_jefe_local = Vector3(-8.5, 0.0, 0.0)
	var giro_jefe_local = PI * 0.5
	var ruta_trono = buscar_modelo_castillo_v128("res://assets/models/trono/oak-throne.glb")
	var trono: Node3D = null
	if not ruta_trono.is_empty() and ResourceLoader.exists(ruta_trono):
		trono = _poner_modelo_castillo_real_v141(
			arquitectura,
			ruta_trono,
			"Trono_CastleWithKeep_V205",
			posicion_jefe_local,
			giro_jefe_local
		)
		if trono != null:
			_restaurar_color_trono_v149(trono)
	if trono == null:
		trono = _crear_trono_respaldo_v205(arquitectura, posicion_jefe_local, giro_jefe_local)

	castillo.set_meta("trono_instalado_v142", true)
	castillo.set_meta("trono_jefe_id_v142", trono.get_instance_id())
	castillo.set_meta("posicion_jefe_local_v205", posicion_jefe_local)
	castillo.set_meta("rotacion_jefe_local_v205", giro_jefe_local)
	print("ECLIPSE V209: Castle with keep cargado: ", ruta_castillo, " | escala=0.60 | colisiones de malla reales | entrada libre | jefe en patio interior.")
	return true


func crear_castillo(pos: Vector3, giro: float, indice: int):
	objetos_mapa.append(pos)
	zonas_tierra_segura.append({"centro": pos, "radio": Vector2(34.0, 28.0)})

	var castillo = Node3D.new()
	castillo.position = pos
	castillo.rotation.y = giro
	castillo.name = "Fortaleza_%d" % indice
	add_child(castillo)
	registrar_culling_visual(castillo, 420.0)

	# V205: primero intenta la fortaleza completa Castle with keep.
	# Si el GLB no está importado, conserva el castillo anterior como respaldo.
	var castle_keep_cargado_v205 = _montar_castle_with_keep_v205(castillo, indice)
	var posicion_jefe_local_v205 = Vector3(0, 0.0, -7.1)
	if castle_keep_cargado_v205:
		posicion_jefe_local_v205 = castillo.get_meta("posicion_jefe_local_v205", Vector3(-8.5, 0.0, 0.0))
	else:
		var torre_antigua: StaticBody3D = null
		var visuales_porton_v145: Array[MeshInstance3D] = []
		var castillo_fab_cargado_v146 = agregar_modelos_castillo_v128(castillo, torre_antigua, visuales_porton_v145, indice)
		if not castillo_fab_cargado_v146:
			push_error("V146: tampoco se pudo montar el castillo de respaldo.")

	var posicion_jefe_v205 = castillo.to_global(posicion_jefe_local_v205)
	crear_jefe(posicion_jefe_v205, indice, castillo)


func agregar_detalles_torre_homenaje_v126(torre: StaticBody3D, piedra: Color, piedra_clara: Color, indice: int):
	var material_techo = obtener_material_visual(Color("#3d4650") if indice != 3 else Color("#46505a"), 0.9)
	var alero = caja(torre, Vector3(21.0, 0.55, 19.0), Vector3(0, 10.72, -4.0), piedra_clara)
	alero.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Tejado piramidal de cuatro caras, con un pequeño alero alrededor del torreón.
	var malla_techo = CylinderMesh.new()
	malla_techo.top_radius = 0.04
	malla_techo.bottom_radius = 13.0
	malla_techo.height = 5.6
	malla_techo.radial_segments = 4
	var techo = MeshInstance3D.new()
	techo.name = "Tejado_Piramidal_Torre_Homenaje_V126"
	techo.mesh = malla_techo
	techo.material_override = material_techo
	techo.rotation.y = PI * 0.25
	techo.position = Vector3(0, 13.55, -4.0)
	techo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	torre.add_child(techo)

	# Pináculo metálico en la punta del tejado.
	var mastil = MeshInstance3D.new()
	var malla_mastil = CylinderMesh.new()
	malla_mastil.top_radius = 0.035
	malla_mastil.bottom_radius = 0.075
	malla_mastil.height = 1.55
	malla_mastil.radial_segments = 6
	mastil.mesh = malla_mastil
	mastil.material_override = obtener_material_visual(Color("#8b7959"), 0.58, 0.35)
	mastil.position = Vector3(0, 17.05, -4.0)
	mastil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	torre.add_child(mastil)
	esfera(torre, Vector3(0, 17.92, -4.0), Vector3(0.22, 0.28, 0.22), Color("#c4a15d"))

	# Pilastras que marcan las esquinas y dan profundidad a la fachada.
	for x in [-8.35, 8.35]:
		for z in [-11.35, 3.35]:
			caja(torre, Vector3(0.78, 9.75, 0.78), Vector3(x, 5.05, z), piedra_clara.darkened(0.05))
			caja(torre, Vector3(1.05, 0.45, 1.05), Vector3(x, 9.95, z), piedra_clara)

	# Marcos de piedra y alféizares para las dos ventanas frontales.
	for x in [-5.5, 5.5]:
		for lado in [-1.0, 1.0]:
			caja(torre, Vector3(0.18, 2.35, 0.24), Vector3(x + lado * 0.62, 5.2, 3.83), piedra_clara)
		caja(torre, Vector3(1.42, 0.22, 0.34), Vector3(x, 4.03, 3.83), piedra_clara)
		caja(torre, Vector3(1.42, 0.22, 0.34), Vector3(x, 6.37, 3.83), piedra_clara)

	# Portón de roble decorativo sobre la entrada de la torre.
	var madera_puerta = Color("#563a2b")
	caja(torre, Vector3(3.4, 5.55, 0.18), Vector3(0, 3.05, 4.83), madera_puerta)
	caja(torre, Vector3(0.16, 5.6, 0.24), Vector3(-1.05, 3.05, 4.96), Color("#a17a49"))
	caja(torre, Vector3(0.16, 5.6, 0.24), Vector3(1.05, 3.05, 4.96), Color("#a17a49"))
	for y in [1.15, 3.0, 4.85]:
		caja(torre, Vector3(3.35, 0.16, 0.25), Vector3(0, y, 4.97), Color("#777b80"))
	caja(torre, Vector3(0.18, 5.6, 0.25), Vector3(0, 3.05, 5.0), Color("#a17a49"))

	# Escudo heráldico sobre el acceso, cambia de color según la fortaleza.
	var color_escudo = Color("#8e3544") if indice == 0 else (Color("#315b83") if indice == 1 else Color("#b58a36"))
	var placa = esfera(torre, Vector3(0, 7.65, 4.35), Vector3(0.82, 0.92, 0.16), Color("#c1a36b"))
	placa.rotation.z = PI * 0.25
	esfera(torre, Vector3(0, 7.65, 4.51), Vector3(0.43, 0.52, 0.08), color_escudo)

	# Dos pequeñas torrecillas de cubierta con remates cónicos.
	for x in [-6.7, 6.7]:
		var base_torre = MeshInstance3D.new()
		var cilindro_base = CylinderMesh.new()
		cilindro_base.top_radius = 1.05
		cilindro_base.bottom_radius = 1.25
		cilindro_base.height = 2.2
		cilindro_base.radial_segments = 8
		base_torre.mesh = cilindro_base
		base_torre.material_override = obtener_material_visual(piedra.darkened(0.08))
		base_torre.position = Vector3(x, 11.75, -4.0)
		base_torre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		torre.add_child(base_torre)

		var techo_torre = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = 0.03
		cono.bottom_radius = 1.65
		cono.height = 2.6
		cono.radial_segments = 8
		techo_torre.mesh = cono
		techo_torre.material_override = material_techo
		techo_torre.position = Vector3(x, 14.1, -4.0)
		techo_torre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		torre.add_child(techo_torre)


func crear_jefe_sentado_v142(padre: Node3D, posicion: Vector3, indice: int) -> Node3D:
	var sentado = Node3D.new()
	sentado.name = "Jefe_Sentado_Trono_V145_%d" % indice
	sentado.position = posicion
	sentado.rotation.y = 0.0
	padre.add_child(sentado)

	var armadura = Color("#343747")
	var borde = Color("#a68b58") if indice == 0 else (Color("#315b83") if indice == 1 else Color("#b58a58"))
	var brillo = Color("#e6ac53")

	# Capa y espalda apoyadas en el respaldo.
	caja(sentado, Vector3(0.78, 1.0, 0.16), Vector3(0, 1.42, -0.40), Color("#402d39"))
	# Cadera, torso y cabeza; ojos orientados hacia la puerta.
	esfera(sentado, Vector3(0, 1.02, -0.02), Vector3(0.58, 0.38, 0.48), armadura)
	esfera(sentado, Vector3(0, 1.55, -0.13), Vector3(0.62, 0.68, 0.42), armadura)
	esfera(sentado, Vector3(0, 2.22, -0.03), Vector3(0.42, 0.44, 0.39), Color("#55576a"))
	esfera(sentado, Vector3(-0.16, 2.25, 0.32), Vector3(0.09, 0.09, 0.07), brillo)
	esfera(sentado, Vector3(0.16, 2.25, 0.32), Vector3(0.09, 0.09, 0.07), brillo)
	caja(sentado, Vector3(0.50, 0.14, 0.10), Vector3(0, 1.47, 0.26), borde)

	# Muslos adelantados, rodillas dobladas y botas hacia el frente.
	for lado in [-1.0, 1.0]:
		esfera(sentado, Vector3(lado * 0.25, 0.92, 0.42), Vector3(0.28, 0.24, 0.60), armadura)
		crear_rama_visual(sentado, Vector3(lado * 0.25, 0.84, 0.62), Vector3(lado * 0.25, 0.36, 0.72), 0.15, armadura)
		esfera(sentado, Vector3(lado * 0.25, 0.16, 0.88), Vector3(0.23, 0.15, 0.34), Color("#252a35"))
		# Brazos relajados, apoyados en los brazos del trono.
		esfera(sentado, Vector3(lado * 0.52, 1.62, -0.02), Vector3(0.25, 0.25, 0.28), borde)
		crear_rama_visual(sentado, Vector3(lado * 0.52, 1.58, 0.02), Vector3(lado * 0.66, 1.27, 0.30), 0.15, armadura)
		esfera(sentado, Vector3(lado * 0.66, 1.23, 0.34), Vector3(0.15, 0.11, 0.18), Color("#b48660"))
		caja(sentado, Vector3(0.12, 0.12, 0.95), Vector3(lado * 0.65, 1.20, 0.0), borde)
	# Corona baja para evitar silueta de alas o brazos levantados.
	crear_rama_visual(sentado, Vector3(-0.22, 2.56, -0.02), Vector3(-0.34, 2.76, -0.02), 0.06, borde)
	crear_rama_visual(sentado, Vector3(0.22, 2.56, -0.02), Vector3(0.34, 2.76, -0.02), 0.06, borde)
	return sentado


func _despertar_jefe_castillo_v142(indice: int) -> void:
	for enemigo in enemigos:
		if not is_instance_valid(enemigo) or not enemigo.has_meta("jefe"):
			continue
		if int(enemigo.get_meta("indice_castillo_v139", -1)) != indice:
			continue
		if not bool(enemigo.get_meta("dormido_castillo_v142", false)):
			continue

		enemigo.set_meta("dormido_castillo_v142", false)
		enemigo.collision_layer = 1
		enemigo.collision_mask = 1
		var objetivo_posicion: Vector3 = enemigo.get_meta("posicion_despertar_v142", enemigo.global_position)
		enemigo.visible = true
		enemigo.scale = Vector3(1.0, 0.58, 1.0)
		enemigo.global_position.y = objetivo_posicion.y - 0.38

		var tween_jefe = create_tween()
		tween_jefe.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween_jefe.tween_property(enemigo, "scale", Vector3.ONE, 0.85)
		tween_jefe.parallel().tween_property(enemigo, "global_position:y", objetivo_posicion.y, 0.85)

		var sentado_id = int(enemigo.get_meta("sentado_visual_id_v142", 0))
		var sentado = instance_from_id(sentado_id) as Node3D if sentado_id != 0 else null
		if is_instance_valid(sentado):
			var tween_sentado = create_tween()
			tween_sentado.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tween_sentado.tween_property(sentado, "scale", Vector3(0.32, 0.08, 0.32), 0.65)
			tween_sentado.parallel().tween_property(sentado, "position:y", sentado.position.y - 0.25, 0.65)
			tween_sentado.tween_callback(Callable(sentado, "queue_free"))
		mostrar_aviso("¡El guardián despertó! Preparáte para luchar.")
		print("ECLIPSE V142: el guardián del castillo ", indice, " se levantó del trono.")
		return


func _buscar_man_at_arms_glb_v146(carpeta: String) -> String:
	var directorio = DirAccess.open(carpeta)
	if directorio == null:
		return ""
	directorio.list_dir_begin()
	while true:
		var nombre = directorio.get_next()
		if nombre.is_empty():
			break
		if nombre == "." or nombre == "..":
			continue
		var ruta = carpeta.path_join(nombre)
		if directorio.current_is_dir():
			var encontrada = _buscar_man_at_arms_glb_v146(ruta)
			if not encontrada.is_empty():
				directorio.list_dir_end()
				return encontrada
		elif nombre.get_extension().to_lower() == "glb":
			var clave = nombre.to_lower().replace("_", "-").replace(" ", "-")
			if "man-at-arms" in clave or "manatarms" in clave:
				directorio.list_dir_end()
				return ruta
	directorio.list_dir_end()
	return ""


func _resolver_man_at_arms_v146() -> String:
	var carpeta = "res://assets/models/enemies"
	var ruta = _buscar_man_at_arms_glb_v146(carpeta)
	if ruta.is_empty():
		push_warning("V146.3: no se encontró Man-at-Arms dentro de assets/models/enemies.")
	else:
		print("ECLIPSE V146.3: guardián Man-at-Arms encontrado: ", ruta)
	return ruta


func _reproducir_clip_glb_v146(raiz: Node, patron: String, repetir: bool = true) -> bool:
	if raiz == null:
		return false
	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(raiz, reproductores)
	for reproductor in reproductores:
		for clip in reproductor.get_animation_list():
			if patron in str(clip).to_lower():
				var animacion = reproductor.get_animation(clip)
				if animacion == null:
					continue
				animacion.loop_mode = Animation.LOOP_LINEAR if repetir else Animation.LOOP_NONE
				reproductor.play(str(clip), 0.12)
				print("ECLIPSE V146.3: animación iniciada: ", clip)
				return true
	return false


func _restaurar_color_trono_v149(raiz: Node3D) -> void:
	# Recupera el tono cálido de roble sin reemplazar las texturas que sí estén importadas.
	var mallas_trono: Array[MeshInstance3D] = []
	if raiz is MeshInstance3D:
		mallas_trono.append(raiz as MeshInstance3D)
	for nodo_trono in raiz.find_children("*", "MeshInstance3D", true, false):
		var malla_trono = nodo_trono as MeshInstance3D
		if malla_trono != null and not mallas_trono.has(malla_trono):
			mallas_trono.append(malla_trono)
	print("ECLIPSE V149.1: restaurando materiales del trono; mallas = ", mallas_trono.size())
	for malla_trono in mallas_trono:
		if malla_trono.mesh == null:
			continue
		for superficie_trono in range(malla_trono.mesh.get_surface_count()):
			var material_original = malla_trono.get_active_material(superficie_trono)
			var material_trono: StandardMaterial3D
			if material_original is StandardMaterial3D:
				material_trono = (material_original as StandardMaterial3D).duplicate() as StandardMaterial3D
			else:
				material_trono = StandardMaterial3D.new()
			var clave_trono = (malla_trono.name + " " + str(material_trono.resource_name)).to_lower()
			if "metal" in clave_trono or "iron" in clave_trono or "gold" in clave_trono:
				material_trono.albedo_color = Color("#a98750")
				material_trono.metallic = 0.55
			else:
				if material_trono.albedo_texture == null:
					material_trono.albedo_color = Color("#98643b")
				else:
					material_trono.albedo_color = material_trono.albedo_color * Color("#d9bd91")
				material_trono.roughness = 0.78
			malla_trono.set_surface_override_material(superficie_trono, material_trono)


func _equipar_espada_guardian_v149(raiz_modelo: Node3D) -> void:
	if raiz_modelo == null:
		return
	if raiz_modelo.find_child("Accesorio_Espada_Guardian_V149", true, false) != null:
		return

	var esqueleto_espada = _buscar_esqueleto_guardian_v147(raiz_modelo)
	var indice_mano_espada = -1
	var indice_antebrazo_espada = -1
	if esqueleto_espada != null:
		for i_espada in range(esqueleto_espada.get_bone_count()):
			var nombre_espada = esqueleto_espada.get_bone_name(i_espada).to_lower()
			var nombre_normalizado = nombre_espada.replace("_", "").replace("-", "").replace(":", "").replace(" ", "").replace(".", "")
			if not _es_hueso_derecho_guardian_v150(nombre_espada):
				continue
			if "hand" in nombre_normalizado and indice_mano_espada < 0:
				indice_mano_espada = i_espada
			elif ("forearm" in nombre_normalizado or "lowerarm" in nombre_normalizado) and indice_antebrazo_espada < 0:
				indice_antebrazo_espada = i_espada

	var accesorio_espada = Node3D.new()
	accesorio_espada.name = "Accesorio_Espada_Guardian_V149"
	var padre_espada: Node3D = raiz_modelo
	if esqueleto_espada != null and indice_mano_espada >= 0:
		var anclaje = BoneAttachment3D.new()
		anclaje.bone_name = esqueleto_espada.get_bone_name(indice_mano_espada)
		esqueleto_espada.add_child(anclaje)
		padre_espada = anclaje
		accesorio_espada.position = Vector3(0, -0.04, 0)
		print("ECLIPSE V150: espada unida a la mano derecha: ", anclaje.bone_name)
	elif esqueleto_espada != null and indice_antebrazo_espada >= 0:
		var anclaje = BoneAttachment3D.new()
		anclaje.bone_name = esqueleto_espada.get_bone_name(indice_antebrazo_espada)
		esqueleto_espada.add_child(anclaje)
		padre_espada = anclaje
		accesorio_espada.position = Vector3(0, -0.28, 0)
		print("ECLIPSE V150: espada unida al antebrazo derecho: ", anclaje.bone_name)
	else:
		# Respaldo estático alejado del centro; el ataque no animará un brazo ambiguo.
		accesorio_espada.position = Vector3(0.52, 1.02, -0.12)
		accesorio_espada.rotation.z = -0.18
		print("ECLIPSE V150: no se reconoció la mano derecha; espada en respaldo seguro.")
	padre_espada.add_child(accesorio_espada)

	var espada = Node3D.new()
	espada.name = "Espada_Medieval_Guardian_V149"
	espada.set_meta("giro_base_v152", espada.rotation)
	accesorio_espada.add_child(espada)

	var material_hoja = StandardMaterial3D.new()
	material_hoja.albedo_color = Color("#b8c2cc")
	material_hoja.metallic = 0.78
	material_hoja.roughness = 0.28
	var hoja = MeshInstance3D.new()
	var malla_hoja = BoxMesh.new()
	malla_hoja.size = Vector3(0.085, 0.78, 0.035)
	hoja.mesh = malla_hoja
	hoja.material_override = material_hoja
	hoja.position = Vector3(0, -0.48, 0)
	espada.add_child(hoja)

	var punta = MeshInstance3D.new()
	var malla_punta = CylinderMesh.new()
	malla_punta.top_radius = 0.0
	malla_punta.bottom_radius = 0.043
	malla_punta.height = 0.18
	malla_punta.radial_segments = 4
	punta.mesh = malla_punta
	punta.material_override = material_hoja
	punta.position = Vector3(0, -0.96, 0)
	punta.rotation.z = PI
	espada.add_child(punta)

	var material_guardia = StandardMaterial3D.new()
	material_guardia.albedo_color = Color("#9d7540")
	material_guardia.metallic = 0.62
	var guarda = MeshInstance3D.new()
	var malla_guarda = BoxMesh.new()
	malla_guarda.size = Vector3(0.34, 0.065, 0.09)
	guarda.mesh = malla_guarda
	guarda.material_override = material_guardia
	guarda.position = Vector3(0, -0.045, 0)
	espada.add_child(guarda)

	var empunadura = MeshInstance3D.new()
	var malla_empunadura = CylinderMesh.new()
	malla_empunadura.top_radius = 0.045
	malla_empunadura.bottom_radius = 0.045
	malla_empunadura.height = 0.24
	empunadura.mesh = malla_empunadura
	var material_mango = StandardMaterial3D.new()
	material_mango.albedo_color = Color("#513522")
	material_mango.roughness = 0.82
	empunadura.material_override = material_mango
	empunadura.position = Vector3(0, 0.105, 0)
	espada.add_child(empunadura)

	var pomo = MeshInstance3D.new()
	var malla_pomo = SphereMesh.new()
	malla_pomo.radius = 0.07
	malla_pomo.height = 0.14
	pomo.mesh = malla_pomo
	pomo.material_override = material_guardia
	pomo.position = Vector3(0, 0.25, 0)
	espada.add_child(pomo)


func _es_hueso_derecho_guardian_v150(nombre_original: String) -> bool:
	var nombre = nombre_original.to_lower()
	nombre = nombre.replace("_", "").replace("-", "").replace(":", "").replace(" ", "").replace(".", "")
	if "left" in nombre or nombre.begins_with("l") or nombre.ends_with("l"):
		return false
	return ("right" in nombre) or nombre.begins_with("r") or nombre.ends_with("r") or ("armr" in nombre) or ("handr" in nombre)


func _buscar_esqueleto_guardian_v147(raiz: Node) -> Skeleton3D:
	if raiz is Skeleton3D:
		return raiz as Skeleton3D
	for hijo in raiz.get_children():
		var encontrado = _buscar_esqueleto_guardian_v147(hijo)
		if encontrado != null:
			return encontrado
	return null


func _preparar_huesos_ataque_guardian_v147(enemigo: Node3D) -> bool:
	var modelo = enemigo.get_node_or_null("Modelo_Guardian_GLb_V144") as Node3D
	if modelo == null:
		return false
	enemigo.set_meta("ataque_modelo_base_pos_v147", modelo.position)
	enemigo.set_meta("ataque_modelo_base_rot_v147", modelo.rotation)
	var esqueleto = _buscar_esqueleto_guardian_v147(modelo)
	if esqueleto == null:
		push_warning("V150: Man-at-Arms no contiene un Skeleton3D para animar el brazo de la espada.")
		return false

	var brazo_superior = -1
	var antebrazo = -1
	var torso = -1
	var mano = -1
	for i in range(esqueleto.get_bone_count()):
		var nombre_original = esqueleto.get_bone_name(i)
		var nombre = nombre_original.to_lower().replace("_", "").replace("-", "").replace(":", "").replace(" ", "").replace(".", "")
		if not _es_hueso_derecho_guardian_v150(nombre_original):
			continue
		if ("upperarm" in nombre or ("arm" in nombre and not ("fore" in nombre or "lower" in nombre or "hand" in nombre))) and brazo_superior < 0:
			brazo_superior = i
		elif ("forearm" in nombre or "lowerarm" in nombre) and antebrazo < 0:
			antebrazo = i
		elif "hand" in nombre and mano < 0:
			mano = i
		if ("spine" in nombre or "chest" in nombre or "upperbody" in nombre) and torso < 0:
			torso = i

	# Nunca elegir el primer brazo disponible: podía ser el izquierdo y cruzar la espada por el pecho.
	var poses_base: Dictionary = {}
	if brazo_superior >= 0:
		poses_base["brazo"] = {"indice": brazo_superior, "rotacion": esqueleto.get_bone_pose_rotation(brazo_superior)}
	if antebrazo >= 0:
		poses_base["antebrazo"] = {"indice": antebrazo, "rotacion": esqueleto.get_bone_pose_rotation(antebrazo)}
	if mano >= 0:
		poses_base["mano"] = {"indice": mano, "rotacion": esqueleto.get_bone_pose_rotation(mano)}
	if poses_base.is_empty():
		push_warning("V150: no se identificó con seguridad el brazo derecho; se evita una animación que cruce el cuerpo.")
		return false

	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(modelo, reproductores)
	for reproductor in reproductores:
		reproductor.stop()

	enemigo.set_meta("ataque_esqueleto_v147", esqueleto)
	enemigo.set_meta("ataque_huesos_base_v147", poses_base)
	enemigo.set_meta("ataque_modelo_base_pos_v147", modelo.position)
	enemigo.set_meta("ataque_modelo_base_rot_v147", modelo.rotation)
	print("ECLIPSE V150: ataque ligado solo a huesos derechos | brazo=", brazo_superior, " antebrazo=", antebrazo, " mano=", mano)
	return true


func _crear_destello_ataque_guardian_v147(enemigo: Node3D) -> void:
	var modelo = enemigo.get_node_or_null("Modelo_Guardian_GLb_V144") as Node3D
	if modelo == null:
		return
	var destello = MeshInstance3D.new()
	destello.name = "Destello_Ataque_Guardian_V147"
	var malla = SphereMesh.new()
	malla.radius = 0.18
	malla.height = 0.36
	malla.radial_segments = 12
	malla.rings = 6
	destello.mesh = malla
	var material = StandardMaterial3D.new()
	material.albedo_color = Color("#f6c76b")
	material.emission_enabled = true
	material.emission = Color("#ffb347")
	material.emission_energy_multiplier = 2.8
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	destello.material_override = material
	destello.position = Vector3(0.42, 1.25, -0.38)
	modelo.add_child(destello)

	var luz_destello = OmniLight3D.new()
	luz_destello.light_color = Color("#ffbf66")
	luz_destello.light_energy = 1.8
	luz_destello.omni_range = 2.8
	destello.add_child(luz_destello)

	var direccion_local = Vector3(0, 0, -1)
	if is_instance_valid(jugador):
		var direccion_mundo = enemigo.global_position.direction_to(jugador.global_position)
		direccion_local = enemigo.global_transform.basis.inverse() * direccion_mundo
		direccion_local.y = 0.0
		if direccion_local.length_squared() > 0.001:
			direccion_local = direccion_local.normalized()
	var inicio = destello.position
	var final = inicio + direccion_local * 1.05
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(destello, "position", final, 0.26)
	tween.parallel().tween_property(destello, "scale", Vector3(1.7, 1.7, 1.7), 0.26)
	tween.tween_property(destello, "scale", Vector3(0.05, 0.05, 0.05), 0.18)
	tween.tween_callback(Callable(destello, "queue_free"))


func reproducir_animacion_enemigo_v146(enemigo: Node3D, patrones: Array, repetir: bool = false) -> float:
	if not is_instance_valid(enemigo):
		return 0.0

	# V151: durante el ataque se usa un destello mágico visual, sin animar golpes con armas.
	var duracion = 0.92
	enemigo.set_meta("ataque_propio_activo_v147", true)
	enemigo.set_meta("ataque_propio_reloj_v147", 0.0)
	enemigo.set_meta("ataque_propio_duracion_v147", duracion)
	_crear_destello_ataque_guardian_v147(enemigo)
	return duracion


func _actualizar_ataque_propio_guardian_v147(enemigo: Node3D, delta: float) -> bool:
	if not is_instance_valid(enemigo) or not bool(enemigo.get_meta("ataque_propio_activo_v147", false)):
		return false

	var reloj = float(enemigo.get_meta("ataque_propio_reloj_v147", 0.0)) + delta
	var duracion = maxf(0.1, float(enemigo.get_meta("ataque_propio_duracion_v147", 0.92)))
	var progreso = clampf(reloj / duracion, 0.0, 1.0)
	enemigo.set_meta("ataque_propio_reloj_v147", reloj)

	# V152: animar solamente el arma alrededor del agarre. No se rotan brazos ni torso.
	var anticipacion = smoothstep(0.0, 0.22, progreso) * (1.0 - smoothstep(0.30, 0.46, progreso))
	var golpe = smoothstep(0.36, 0.54, progreso) * (1.0 - smoothstep(0.60, 0.84, progreso))
	var arma = enemigo.find_child("Espada_Medieval_Guardian_V149", true, false) as Node3D
	if arma != null:
		var giro_base: Vector3 = arma.get_meta("giro_base_v152", arma.rotation)
		arma.rotation = giro_base + Vector3(0.0, 0.0, -anticipacion * 0.12 + golpe * 0.32)

	if reloj >= duracion:
		if arma != null:
			arma.rotation = arma.get_meta("giro_base_v152", arma.rotation)
		enemigo.set_meta("ataque_propio_activo_v147", false)
		return false
	return true


func _crear_jefe_sentado_glb_v146(padre: Node3D, ruta: String, posicion: Vector3) -> Node3D:
	var sentado = _poner_glb_visual_v144(
		padre,
		ruta,
		"Guardian_Man_At_Arms_Sentado_V146",
		posicion,
		Vector3(1.55, 1.95, 0.95),
		0.0
	)
	if sentado == null:
		return null
	if not _reproducir_clip_glb_v146(sentado, "sit", true):
		push_warning("V146.3: Man-at-Arms cargó, pero no encontré el clip Sit.")
	_equipar_espada_guardian_v149(sentado)
	return sentado



func crear_jefe(pos: Vector3, indice: int, castillo: Node3D = null) -> CharacterBody3D:
	var ruta_jefe_v146 = _resolver_man_at_arms_v146()

	var jefe = CharacterBody3D.new()
	jefe.collision_layer = 1
	jefe.collision_mask = 1
	jefe.rotation.y = 0.0
	jefe.set_meta("enemigo", true)
	jefe.set_meta("jefe", true)
	jefe.set_meta("indice_castillo_v139", indice)
	# V184: cada jefe de castillo tiene 600 puntos de vida.
	var vida_jefe_v184 = 600
	jefe.set_meta("vida", vida_jefe_v184)
	jefe.set_meta("vida_max", vida_jefe_v184)
	var monedas_jefe_v210: Dictionary = {
		0: 120,
		1: 200,
		2: 280,
		3: 360,
		4: 440,
		5: 520
	}
	jefe.set_meta("recompensa", int(monedas_jefe_v210.get(indice, 120 + indice * 80)))
	jefe.set_meta("offset_giro_modelo_v145", PI)
	jefe.set_meta("radio_activacion_jefe_v205", 13.5)

	var arquitectura_jefe_v146: Node3D = null
	if is_instance_valid(castillo):
		arquitectura_jefe_v146 = castillo.get_node_or_null("Arquitectura_Fab_V141") as Node3D
		if arquitectura_jefe_v146 == null:
			arquitectura_jefe_v146 = castillo.get_node_or_null("Arquitectura_CastleWithKeep_V205") as Node3D
		if arquitectura_jefe_v146 == null:
			arquitectura_jefe_v146 = castillo.get_node_or_null("Arquitectura_Limpia_V143") as Node3D
		if arquitectura_jefe_v146 == null:
			arquitectura_jefe_v146 = castillo.get_node_or_null("Arquitectura_Limpia_V145") as Node3D

	var trono_instalado = is_instance_valid(castillo) and bool(castillo.get_meta("trono_instalado_v142", false))
	var posicion_sentado_v205 = Vector3(0, 0, -7.1)
	var rotacion_sentado_v205 = 0.0
	if is_instance_valid(castillo):
		posicion_sentado_v205 = castillo.get_meta("posicion_jefe_local_v205", posicion_sentado_v205)
		rotacion_sentado_v205 = float(castillo.get_meta("rotacion_jefe_local_v205", 0.0))
	var visual_sentado: Node3D = null
	var jefe_dormido_v146 = false
	if trono_instalado and is_instance_valid(arquitectura_jefe_v146) and not ruta_jefe_v146.is_empty():
		visual_sentado = _crear_jefe_sentado_glb_v146(
			arquitectura_jefe_v146,
			ruta_jefe_v146,
			posicion_sentado_v205
		)
		if visual_sentado != null:
			visual_sentado.rotation.y = rotacion_sentado_v205
			jefe_dormido_v146 = true
			jefe.set_meta("dormido_castillo_v142", true)
			jefe.set_meta("posicion_despertar_v142", pos)
			jefe.set_meta("sentado_visual_id_v142", visual_sentado.get_instance_id())

	if not jefe_dormido_v146:
		jefe.set_meta("dormido_castillo_v142", false)
		if trono_instalado and is_instance_valid(arquitectura_jefe_v146):
			# Respaldo visual si el GLB no se encontró o no tiene el clip Sit.
			var sentado_respaldo_v146 = crear_jefe_sentado_v142(arquitectura_jefe_v146, posicion_sentado_v205, indice)
			sentado_respaldo_v146.rotation.y = rotacion_sentado_v205
			jefe.set_meta("sentado_visual_id_v142", sentado_respaldo_v146.get_instance_id())
			jefe.set_meta("dormido_castillo_v142", true)
			jefe.set_meta("posicion_despertar_v142", pos)
			jefe_dormido_v146 = true

	add_child(jefe)
	jefe.global_position = pos

	var modelo_jefe_v146: Node3D = null
	if not ruta_jefe_v146.is_empty():
		modelo_jefe_v146 = _poner_glb_visual_v144(
			jefe,
			ruta_jefe_v146,
			"Modelo_Guardian_GLb_V144",
			Vector3.ZERO,
			Vector3(1.55, 1.95, 0.95),
			0.0
		)
	if modelo_jefe_v146 != null:
		_equipar_espada_guardian_v149(modelo_jefe_v146)

	if modelo_jefe_v146 == null:
		esfera(jefe, Vector3(0, 1.05, 0), Vector3(1.0, 2.0, 0.85), Color("#343747"))
		esfera(jefe, Vector3(0, 2.15, 0), Vector3(0.78, 0.78, 0.72), Color("#55576a"))
		for x in [-0.22, 0.22]:
			esfera(jefe, Vector3(x, 2.2, -0.34), Vector3(0.14, 0.14, 0.1), Color("#ffbd55"))
		esfera(jefe, Vector3(0, 1.55, -0.52), Vector3(0.3, 0.8, 0.12), Color("#8b303d"))
		detallar_enemigo_v49(jefe, true, false)

	var col = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.38 if modelo_jefe_v146 != null else 0.48
	shape.height = 2.15 if modelo_jefe_v146 != null else 2.4
	col.shape = shape
	col.position.y = shape.height * 0.5
	jefe.add_child(col)

	if jefe_dormido_v146:
		jefe.visible = false
		jefe.collision_layer = 0
		jefe.collision_mask = 0

	enemigos.append(jefe)
	return jefe

func crear_cono_visual(padre: Node3D, pos: Vector3, radio: float, alto: float, color: Color):
	var visual = MeshInstance3D.new()
	visual.mesh = obtener_malla_cilindro(0.02, radio, alto, 8)
	visual.material_override = crear_material_hojas(color)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.position = pos
	padre.add_child(visual)
	return visual


func crear_copa_arbol(padre: Node3D, centro: Vector3, radio: float, alto: float, color: Color, semilla: int, cantidad: int = 4):
	var rng = RandomNumberGenerator.new()
	rng.seed = semilla + 481
	for i in range(cantidad):
		var angulo = TAU * float(i) / float(cantidad) + rng.randf_range(-0.25, 0.25)
		var distancia = radio * rng.randf_range(0.18, 0.72)
		var altura = rng.randf_range(-alto * 0.12, alto * 0.18)
		var escala = rng.randf_range(0.72, 1.08)
		var tono = color.lerp(Color("#a1b66a"), rng.randf_range(0.0, 0.16))
		var hoja = esfera(padre, centro + Vector3(cos(angulo) * distancia, altura, sin(angulo) * distancia), Vector3(radio * 0.78, alto * 0.72, radio * 0.78) * escala, tono)
		hoja.material_override = crear_material_hojas(tono)


# Vegetacion decorativa agrupada: una sola malla instanciada, sin colisiones.
# Flores de pradera en grupos, con geometria compartida.
func crear_flores_v68():
	var rng = RandomNumberGenerator.new()
	rng.seed = 68021
	var tallo = CylinderMesh.new()
	tallo.top_radius = 0.018
	tallo.bottom_radius = 0.022
	tallo.height = 0.32
	tallo.radial_segments = 5
	var petalo = SphereMesh.new()
	petalo.radius = 0.09
	petalo.height = 0.12
	petalo.radial_segments = 6
	petalo.rings = 3
	var verde = StandardMaterial3D.new()
	verde.albedo_color = Color("#557b38")
	tallo.material = verde
	var colores = [Color("#e9c65b"), Color("#e8d9bb"), Color("#ad81cf")]
	for tipo in range(3):
		var flor = SphereMesh.new()
		flor.radius = 0.09
		flor.height = 0.12
		flor.radial_segments = 6
		flor.rings = 3
		var mat = StandardMaterial3D.new()
		mat.albedo_color = colores[tipo]
		flor.material = mat
		var puntos: Array[Vector3] = []
		for grupo in range(22):
			var centro = Vector3(rng.randf_range(-45, 45), 0, rng.randf_range(-45, 45))
			for j in range(7):
				var p = centro + Vector3(rng.randf_range(-2, 2), 0, rng.randf_range(-2, 2))
				if not esta_en_agua(p) and p.length() > 3:
					puntos.append(p)
		var mt = MultiMesh.new()
		mt.transform_format = MultiMesh.TRANSFORM_3D
		mt.mesh = tallo
		mt.instance_count = puntos.size()
		var mf = MultiMesh.new()
		mf.transform_format = MultiMesh.TRANSFORM_3D
		mf.mesh = flor
		mf.instance_count = puntos.size()
		for i in range(puntos.size()):
			var escala = rng.randf_range(0.75, 1.3)
			var b = Basis.IDENTITY.scaled(Vector3.ONE * escala)
			mt.set_instance_transform(i, Transform3D(b, puntos[i] + Vector3(0, 0.16 * escala, 0)))
			mf.set_instance_transform(i, Transform3D(b, puntos[i] + Vector3(0, 0.32 * escala, 0)))
		for lote in [mt, mf]:
			var visual = MultiMeshInstance3D.new()
			visual.multimesh = lote
			visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(visual)


func crear_pastizal_v67():
	var rng = RandomNumberGenerator.new()
	rng.seed = 67123
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(9):
		var ang = TAU * float(i) / 9.0
		var base = Vector3(cos(ang), 0, sin(ang)) * 0.09
		var lateral = Vector3(-sin(ang), 0, cos(ang)) * 0.035
		var punta = base + Vector3(cos(ang) * 0.13, 0.32 + 0.09 * sin(ang * 3.0), sin(ang) * 0.13)
		st.add_vertex(base - lateral)
		st.add_vertex(base + lateral)
		st.add_vertex(punta)
	st.generate_normals()
	var malla = st.commit()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("#668b42")
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	malla.surface_set_material(0, mat)
	# Sectores independientes para poder descartar los que quedan fuera de vista.
	for sx in range(-3, 3):
		for sz in range(-3, 3):
			var posiciones: Array[Vector3] = []
			for i in range(65):
				var p = Vector3(sx * 20 + rng.randf_range(0, 20), 0.025, sz * 20 + rng.randf_range(0, 20))
				if not esta_en_agua(p):
					posiciones.append(p)
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = malla
			mm.instance_count = posiciones.size()
			for i in range(posiciones.size()):
				var escala = rng.randf_range(0.65, 1.35)
				var base = Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(escala, escala, escala))
				mm.set_instance_transform(i, Transform3D(base, posiciones[i]))
				mm.set_instance_color(i, Color(0.72 + rng.randf() * 0.28, 0.78 + rng.randf() * 0.22, 0.65 + rng.randf() * 0.35))
			var nodo = MultiMeshInstance3D.new()
			nodo.multimesh = mm
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			nodo.visibility_range_end = 85.0
			nodo.visibility_range_end_margin = 10.0
			add_child(nodo)


func crear_arbol(pos: Vector3, variedad: int = -1):
	var arbol = StaticBody3D.new()
	arbol.position = pos
	objetos_mapa.append(pos)
	arbol.set_meta("recurso", "Madera")
	arbol.set_meta("cantidad", 4)
	arbol.set_meta("vida", 38)
	arbol.set_meta("vida_max", 38)
	arbol.set_meta("tipo", "arbol")
	if variedad < 0:
		var semilla = int(absf(pos.x * 31.7 + pos.z * 17.3))
		variedad = semilla % 6
	arbol.set_meta("variedad_arbol", variedad)
	add_child(arbol)

	# V57: modelos de vegetación opcionales; conservar el árbol procedural si faltan.
	var arboles_glb = ["alder-tree.glb", "autumn-larch-tree.glb", "ash-tree.glb", "autumn-beech-tree.glb", "autumn-aspen-tree.glb", "alder-tree.glb"]
	var altos_glb = [4.3, 5.8, 10.2, 4.8, 5.1, 5.2]
	if poner_modelo_v55(arbol, arboles_glb[variedad], Vector3(5.5, altos_glb[variedad], 5.5)):
		# V60: variacion estable de orientacion y copa sin alterar el recurso.
		var copa_externa = arbol.get_node_or_null("ModeloExternoV55") as Node3D
		if copa_externa != null:
			var azar_arbol = RandomNumberGenerator.new()
			azar_arbol.seed = int(absf(pos.x * 731.0 + pos.z * 193.0)) + variedad * 31
			copa_externa.rotation.y = azar_arbol.randf_range(0.0, TAU)
			var ancho_copa = azar_arbol.randf_range(0.85, 1.13)
			copa_externa.scale.x *= ancho_copa
			copa_externa.scale.z *= ancho_copa
		var col_arbol = CollisionShape3D.new()
		var forma_arbol = CylinderShape3D.new()
		forma_arbol.radius = 0.35
		forma_arbol.height = altos_glb[variedad] * 0.7
		col_arbol.shape = forma_arbol
		col_arbol.position.y = forma_arbol.height * 0.5
		arbol.add_child(col_arbol)
		registrar_culling_visual(arbol, 180.0)
		return

	var alturas = [4.3, 5.8, 10.2, 4.8, 5.1, 5.2]
	var radios = [0.27, 0.22, 0.58, 0.30, 0.31, 0.22]
	var altura_tronco = float(alturas[variedad])
	var radio_tronco = float(radios[variedad])
	var color_tronco = Color("#765039")
	if variedad == 4:
		color_tronco = Color("#68513a")
	elif variedad == 5:
		color_tronco = Color("#d4cdb6")
	elif variedad == 3:
		color_tronco = Color("#795034")

	var tronco_visual = crear_cilindro_visual(arbol, Vector3(0, altura_tronco * 0.5, 0), radio_tronco * 0.78, radio_tronco, altura_tronco, color_tronco, 12)
	tronco_visual.material_override = crear_material_corteza(color_tronco)
	# V47: nudos de corteza y pequeños brotes, solo en calidad media/alta.
	if calidad_grafica >= 1:
		for j in range(3):
			var angulo_nudo = float(j) * 2.094 + pos.x * 0.13
			var radial_nudo = Vector3(cos(angulo_nudo), 0, sin(angulo_nudo))
			var centro_nudo = radial_nudo * radio_tronco * 0.90 + Vector3(0, altura_tronco * (0.22 + float(j) * 0.19), 0)
			var nudo = esfera(arbol, centro_nudo, Vector3(0.13, 0.20, 0.13), color_tronco.darkened(0.18))
			nudo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Raíces visibles alrededor del tronco.
	for angulo_raiz in [0.0, 2.1, 4.2]:
		var inicio_raiz = Vector3(0, 0.20, 0)
		var fin_raiz = Vector3(cos(angulo_raiz) * (0.65 if variedad == 2 else 0.42), 0.035, sin(angulo_raiz) * (0.65 if variedad == 2 else 0.42))
		crear_rama_visual(arbol, inicio_raiz, fin_raiz, 0.13 if variedad == 2 else 0.085, color_tronco.darkened(0.08))

	var rng = RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x * 991.0 + pos.z * 71.0)) + variedad * 997
	match variedad:
		1: # Pino: ramas en pisos y copa cónica escalonada.
			for nivel in range(3):
				var y = 2.5 + float(nivel) * 1.05
				var radio = 1.9 - float(nivel) * 0.42
				crear_cono_visual(arbol, Vector3(0, y, 0), radio, 2.8 - float(nivel) * 0.28, [Color("#285743"), Color("#326a4b"), Color("#477c57")][nivel])
			for lado in [-1.0, 1.0]:
				crear_rama_visual(arbol, Vector3(0, 2.7, 0), Vector3(lado * 1.35, 3.35, 0.1), 0.085, color_tronco)
		2: # Secuoya ancestral: tronco ancho, ramas altas y copa elevada.
			for lado in [-1.0, 1.0]:
				crear_rama_visual(arbol, Vector3(0, 6.5, 0), Vector3(lado * 2.0, 7.4, 0.15), 0.20, color_tronco)
			crear_copa_arbol(arbol, Vector3(0, 8.0, 0), 2.25, 3.7, Color("#285b3d"), int(pos.x * 8 + pos.z), 5)
			crear_copa_arbol(arbol, Vector3(0, 9.25, 0), 1.85, 3.0, Color("#356f47"), int(pos.z * 9 + pos.x), 4)
		3: # Árbol otoñal con hojas doradas, naranjas y rojizas.
			for lado in [-1.0, 1.0]:
				crear_rama_visual(arbol, Vector3(0, 2.7, 0), Vector3(lado * 1.3, 3.9, 0.2), 0.10, color_tronco)
			crear_copa_arbol(arbol, Vector3(0, 4.0, 0), 1.85, 2.0, Color("#bd7137"), int(pos.x * 9 + pos.z), 5)
			esfera(arbol, Vector3(-0.8, 4.25, 0.1), Vector3(1.25, 1.25, 1.25), Color("#d79a42"))
			esfera(arbol, Vector3(0.85, 4.1, -0.15), Vector3(1.2, 1.3, 1.2), Color("#a64d34"))
		4: # Sauce: ramas largas y follaje colgante.
			for lado in [-1.0, 1.0]:
				for frente in [-1.0, 1.0]:
					crear_rama_visual(arbol, Vector3(0, 3.5, 0), Vector3(lado * 1.45, 3.1, frente * 0.95), 0.09, color_tronco)
					esfera(arbol, Vector3(lado * 1.45, 2.15, frente * 0.95), Vector3(0.46, 1.95, 0.48), Color("#66844c"))
			crear_copa_arbol(arbol, Vector3(0, 4.2, 0), 1.65, 1.45, Color("#55794a"), int(pos.x * 6 + pos.z), 4)
		5: # Abedul: tronco claro marcado y copa verde pálida.
			for y in [0.8, 1.55, 2.35, 3.1, 3.9]:
				var marca = caja(arbol, Vector3(0.40, 0.055, 0.018), Vector3(0.0, y, -radio_tronco * 0.96), Color("#6a6757"))
				marca.rotation.z = rng.randf_range(-0.12, 0.12)
			for lado in [-1.0, 1.0]:
				crear_rama_visual(arbol, Vector3(0, 3.4, 0), Vector3(lado * 0.95, 4.3, 0.05), 0.07, color_tronco)
			crear_copa_arbol(arbol, Vector3(0, 4.35, 0), 1.55, 1.6, Color("#789b5c"), int(pos.x * 3 + pos.z), 4)
		_:
			# Roble: copa asimétrica, varias ramas visibles y hojas en capas.
			for lado in [-1.0, 1.0]:
				crear_rama_visual(arbol, Vector3(0, 2.3, 0), Vector3(lado * 1.15, 3.2 + rng.randf_range(-0.2, 0.35), rng.randf_range(-0.25, 0.25)), 0.095, color_tronco)
			crear_copa_arbol(arbol, Vector3(0, 3.75, 0), 1.75, 2.15, Color("#356d39"), int(pos.x * 7 + pos.z), 5)
			crear_copa_arbol(arbol, Vector3(0.55, 4.0, -0.2), 1.1, 1.35, Color("#4b8743"), int(pos.z * 8 + pos.x), 3)

	var col = CollisionShape3D.new()
	var forma_col = CapsuleShape3D.new()
	forma_col.radius = maxf(0.38, radio_tronco + 0.12)
	forma_col.height = altura_tronco + 0.7
	col.shape = forma_col
	col.position.y = altura_tronco * 0.5
	arbol.add_child(col)
	registrar_culling_visual(arbol, 190.0)


func crear_roca(pos: Vector3):
	var roca = StaticBody3D.new()
	roca.position = pos
	objetos_mapa.append(pos)
	roca.set_meta("recurso", "Piedra")
	roca.set_meta("cantidad", 3)
	roca.set_meta("vida", 24)
	roca.set_meta("vida_max", 24)
	roca.set_meta("tipo", "roca")
	var mineral_hierro = int(abs(pos.x * 13 + pos.z * 7)) % 4 == 0
	if mineral_hierro:
		roca.set_meta("recurso", "Hierro")
	add_child(roca)
	var rng = RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x * 151.0 + pos.z * 89.0))
	var piedra = Color("#69737a")
	var fragmento_principal = esfera(roca, Vector3(0, 0.43, 0), Vector3(1.30, 0.92, 1.24), piedra)
	fragmento_principal.material_override = crear_material_roca(piedra)
	fragmento_principal.rotation = Vector3(0.12, rng.randf_range(0.0, TAU), 0.08)
	for i in range(2):
		var lado = -1.0 if i == 0 else 1.0
		var fragmento = esfera(roca, Vector3(lado * 0.47, 0.35, 0.18 * lado), Vector3(0.78, 0.72, 0.82), piedra.lightened(0.07 * float(i + 1)))
		fragmento.material_override = crear_material_roca(piedra.lightened(0.07 * float(i + 1)))
		fragmento.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))
	if mineral_hierro:
		for i in range(3):
			var veta = caja(roca, Vector3(0.10, 0.018, 0.34), Vector3(rng.randf_range(-0.42, 0.42), rng.randf_range(0.32, 0.76), rng.randf_range(-0.35, 0.35)), Color("#b38a61"))
			veta.rotation.y = rng.randf_range(-0.8, 0.8)
	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.72
	col.shape = shape
	col.position.y = 0.43
	roca.add_child(col)
	registrar_culling_visual(roca, 165.0)


func crear_piedrita(pos: Vector3):
	var piedra = StaticBody3D.new()
	piedra.position = pos
	piedra.set_meta("piedrita", true)
	add_child(piedra)
	esfera(piedra, Vector3(0, 0.13, 0), Vector3(0.4, 0.26, 0.35), Color("#85898b"))
	var col = CollisionShape3D.new()
	var forma = SphereShape3D.new()
	forma.radius = 0.2
	col.shape = forma
	col.position.y = 0.13
	piedra.add_child(col)
	registrar_culling_visual(piedra, 125.0)


func crear_arbusto(pos: Vector3):
	var arbusto = StaticBody3D.new()
	arbusto.position = pos
	objetos_mapa.append(pos)
	arbusto.set_meta("recurso", "Fibra")
	arbusto.set_meta("cantidad", 3)
	arbusto.set_meta("vida", 9)
	arbusto.set_meta("vida_max", 9)
	arbusto.set_meta("tipo", "arbusto")
	add_child(arbusto)
	if poner_modelo_v55(arbusto, "Bush_Common.gltf", Vector3(1.3, 0.9, 1.3)):
		var col_glb = CollisionShape3D.new()
		var forma_glb = SphereShape3D.new()
		forma_glb.radius = 0.52
		col_glb.shape = forma_glb
		col_glb.position.y = 0.38
		arbusto.add_child(col_glb)
		registrar_culling_visual(arbusto, 145.0)
		return
	var rng = RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x * 79.0 + pos.z * 113.0))
	for i in range(3):
		var angulo = TAU * float(i) / 3.0
		crear_rama_visual(arbusto, Vector3(0, 0.12, 0), Vector3(cos(angulo) * 0.42, rng.randf_range(0.34, 0.60), sin(angulo) * 0.42), 0.045, Color("#557342"))
	for i in range(4):
		var angulo = TAU * float(i) / 4.0 + 0.3
		var offset = Vector3(cos(angulo) * rng.randf_range(0.12, 0.40), rng.randf_range(0.25, 0.62), sin(angulo) * rng.randf_range(0.12, 0.40))
		var tono_hojas = Color("#4e813d").lightened(rng.randf_range(0.0, 0.13))
		var follaje = esfera(arbusto, offset, Vector3(0.60, 0.48, 0.60) * rng.randf_range(0.78, 1.12), tono_hojas)
		follaje.material_override = crear_material_hojas(tono_hojas)
	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.52
	col.shape = shape
	col.position.y = 0.38
	arbusto.add_child(col)
	registrar_culling_visual(arbusto, 145.0)


func crear_planta_bayas(pos: Vector3):
	var planta = StaticBody3D.new()
	planta.position = pos
	objetos_mapa.append(pos)
	planta.set_meta("recurso", "Bayas")
	planta.set_meta("cantidad", 3)
	planta.set_meta("vida", 8)
	planta.set_meta("vida_max", 8)
	planta.set_meta("tipo", "bayas")
	add_child(planta)

	esfera(planta, Vector3(0, 0.28, 0), Vector3(0.72, 0.42, 0.72), Color("#568d36"))
	for p in [Vector3(-0.18, 0.39, -0.16), Vector3(0.17, 0.36, -0.12), Vector3(0.02, 0.43, 0.17)]:
		esfera(planta, p, Vector3(0.13, 0.13, 0.13), Color("#c94d55"))

	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.38
	col.shape = shape
	col.position.y = 0.28
	planta.add_child(col)
	registrar_culling_visual(planta, 145.0)


func crear_fuente_agua(pos: Vector3):
	var fuente = StaticBody3D.new()
	fuente.name = "Pozo_Agua_Finito_V186"
	fuente.position = pos
	objetos_mapa.append(pos)
	fuente.set_meta("fuente_agua", true)
	fuente.set_meta("agua_restante_v186", RESERVA_POZO_AGUA_V186)
	fuente.set_meta("agua_total_v186", RESERVA_POZO_AGUA_V186)
	add_child(fuente)

	# Pozo bajo de piedra con una reserva física de agua.
	caja(fuente, Vector3(1.55, 0.24, 1.55), Vector3(0, 0.12, 0), Color("#777e83"), true)
	var visual_agua_v186 = caja(fuente, Vector3(1.22, 0.08, 1.22), Vector3(0, 0.285, 0), Color("#4d9db7"))
	fuente.set_meta("visual_agua_v186", visual_agua_v186)
	caja(fuente, Vector3(1.7, 0.18, 0.22), Vector3(0, 0.36, -0.72), Color("#858b8e"))
	caja(fuente, Vector3(1.7, 0.18, 0.22), Vector3(0, 0.36, 0.72), Color("#858b8e"))
	caja(fuente, Vector3(0.22, 0.18, 1.25), Vector3(-0.72, 0.36, 0), Color("#858b8e"))
	caja(fuente, Vector3(0.22, 0.18, 1.25), Vector3(0.72, 0.36, 0), Color("#858b8e"))

	var cartel = Label3D.new()
	cartel.text = "AGUA 12/12"
	cartel.position = Vector3(0, 0.85, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.modulate = Color("#a9e7ff")
	fuente.add_child(cartel)
	fuente.set_meta("cartel_agua_v186", cartel)
	print("ECLIPSE V186: pozo finito creado con ", RESERVA_POZO_AGUA_V186, " cargas.")

func tramo_brazo_v48(padre: Node3D, centro: Vector3, largo: float, radio_frente: float, radio_atras: float, color: Color):
	var malla = CylinderMesh.new()
	malla.top_radius = radio_frente
	malla.bottom_radius = radio_atras
	malla.height = largo
	malla.radial_segments = 24
	malla.rings = 3
	var visual = MeshInstance3D.new()
	visual.mesh = malla
	visual.material_override = obtener_material_visual(color, 0.9)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(visual)
	visual.position = centro
	visual.rotation.x = -PI / 2.0

# V60: manga continua con perfil variable; conserva manos y articulacion existentes.
func crear_brazo_v48(padre: Node3D, palma: Node3D, derecha: bool):
	var tela = Color("#40566c")
	var borde = Color("#293b50")
	var costura = Color("#71899a")
	var perfiles = [
		Vector4(0.19, 0.19, 0.145, 0.005),
		Vector4(0.13, 0.205, 0.16, 0.002),
		Vector4(0.065, 0.18, 0.145, -0.008),
		Vector4(0.005, 0.15, 0.13, -0.02),
		Vector4(-0.055, 0.155, 0.13, -0.025),
		Vector4(-0.12, 0.14, 0.12, -0.025),
		Vector4(-0.19, 0.115, 0.10, -0.025)
	]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lados = 16
	for i in range(perfiles.size() - 1):
		var p: Vector4 = perfiles[i]
		var q: Vector4 = perfiles[i + 1]
		for j in range(lados):
			var a = TAU * float(j) / lados
			var b = TAU * float(j + 1) / lados
			for v in [[p,a],[q,a],[p,b],[p,b],[q,a],[q,b]]:
				var k: Vector4 = v[0]
				var ang: float = v[1]
				var normal = Vector3(cos(ang), sin(ang), 0).normalized()
				st.set_normal(normal)
				st.set_uv(Vector2(ang / TAU, (0.19 - k.x) / 0.38))
				st.add_vertex(Vector3(cos(ang) * k.y, k.w + sin(ang) * k.z, k.x))
	var manga = MeshInstance3D.new()
	manga.mesh = st.commit()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = tela
	mat.roughness = 0.92
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	manga.material_override = mat
	manga.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(manga)
	# Puño, costuras y pliegues pequeños.
	esfera(padre, Vector3(0, -0.025, -0.19), Vector3(0.25, 0.21, 0.065), borde)
	var lado = 1.0 if derecha else -1.0
	esfera(padre, Vector3(lado * 0.145, 0.015, 0.055), Vector3(0.018, 0.045, 0.17), Color("#506b81"))
	esfera(padre, Vector3(0, 0.071, -0.19), Vector3(0.16, 0.012, 0.035), costura)
	crear_mano_detallada(palma, derecha)

func crear_dedo_articulado(padre: Node3D, posicion: Vector3,
		largo: float, ancho: float, piel: Color) -> Node3D:
	var dedo = Node3D.new()
	padre.add_child(dedo)
	dedo.position = posicion
	# Posicion y escala: esfera(padre, posicion, tamano, color).
	esfera(dedo, Vector3(0, 0, -largo * 0.28), Vector3(ancho, 0.043, largo * 0.58), piel)
	esfera(dedo, Vector3(0, 0.002, -largo * 0.77), Vector3(ancho * 0.91, 0.039, largo * 0.40), piel)
	esfera(dedo, Vector3(0, 0, -largo * 0.58), Vector3(ancho * 1.08, 0.044, ancho * 1.08), piel)
	esfera(dedo, Vector3(0, 0.021, -largo * 0.88), Vector3(ancho * 0.56, 0.006, largo * 0.19), Color("#e4c3ad"))
	return dedo


func crear_mano_detallada(pivote: Node3D, derecha: bool):
	var piel = Color("#c99b78")
	var piel_clara = Color("#d6a487")
	esfera(pivote, Vector3(0, -0.005, -0.055), Vector3(0.17, 0.075, 0.19), piel)
	esfera(pivote, Vector3(0, 0.032, -0.065), Vector3(0.125, 0.018, 0.085), piel_clara)
	var dedos = dedos_der_ref if derecha else dedos_izq_ref
	dedos.clear()
	var posiciones = [-0.057, -0.019, 0.019, 0.057]
	var largos = [0.105, 0.128, 0.117, 0.098]
	for i in range(4):
		var dedo = crear_dedo_articulado(pivote, Vector3(posiciones[i], -0.005, -0.145), largos[i], 0.031 if i < 3 else 0.028, piel)
		dedos.append(dedo)
	var pulgar = Node3D.new()
	pivote.add_child(pulgar)
	var lado_interior = 1.0 if not derecha else -1.0
	pulgar.position = Vector3(lado_interior * 0.078, -0.002, -0.055)
	pulgar.rotation.y = -lado_interior * 0.48
	pulgar.rotation.z = -lado_interior * 0.18
	esfera(pulgar, Vector3(0, 0, -0.035), Vector3(0.047, 0.045, 0.075), piel)
	esfera(pulgar, Vector3(0, 0.002, -0.090), Vector3(0.041, 0.041, 0.060), piel_clara)
	if derecha:
		pulgar_der_ref = pulgar
	else:
		pulgar_izq_ref = pulgar


func crear_efecto_impacto(posicion: Vector3, tipo: String):
	# Partículas pequeñas y económicas: dan respuesta visual sin cargar demasiado la PC.
	var color_particula = Color("#a6b982")
	if tipo == "roca":
		color_particula = Color("#b8bec4")
	elif tipo == "arbol":
		color_particula = Color("#79a94f")
	elif tipo == "arbusto":
		color_particula = Color("#8ebf62")

	for i in range(5):
		var particula = MeshInstance3D.new()
		var forma = SphereMesh.new()
		forma.radius = 0.045
		forma.height = 0.09
		particula.mesh = forma
		var material = StandardMaterial3D.new()
		material.albedo_color = color_particula
		material.roughness = 1.0
		particula.material_override = material
		add_child(particula)
		particula.global_position = posicion + Vector3(
			randf_range(-0.10, 0.10), randf_range(-0.04, 0.12),
			randf_range(-0.10, 0.10))
		particula.scale = Vector3.ONE * randf_range(0.7, 1.15)

		var destino = particula.global_position + Vector3(
			randf_range(-0.28, 0.28), randf_range(0.12, 0.38),
			randf_range(-0.28, 0.28))
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(particula, "global_position", destino, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(particula, "scale", Vector3.ZERO, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.chain().tween_callback(particula.queue_free)


func crear_drops(recurso: String, cantidad: int, posicion: Vector3):
	# Cada unidad queda representada por un objeto físico que se recoge al pasar cerca.
	for i in range(cantidad):
		var separacion = Vector3(randf_range(-0.55, 0.55), 0.08, randf_range(-0.55, 0.55))
		crear_drop(recurso, posicion + separacion)


func crear_drop(recurso: String, posicion: Vector3):
	var drop = Area3D.new()
	drop.name = "Drop_" + recurso
	drop.set_meta("drop_recurso", recurso)
	drop.set_meta("drop_cantidad", 1)
	drop.collision_layer = 0
	drop.collision_mask = 1
	drop.monitoring = true
	drop.monitorable = false
	add_child(drop)
	drop.global_position = posicion

	var visual = MeshInstance3D.new()
	var material = StandardMaterial3D.new()
	material.roughness = 0.95
	var forma: Mesh
	match recurso:
		"Madera":
			var tronquito = BoxMesh.new()
			tronquito.size = Vector3(0.38, 0.12, 0.13)
			forma = tronquito
			material.albedo_color = Color("#9a7048")
			visual.rotation.y = randf_range(0.0, TAU)
		"Fibra":
			var tallo = CylinderMesh.new()
			tallo.top_radius = 0.055
			tallo.bottom_radius = 0.075
			tallo.height = 0.28
			forma = tallo
			material.albedo_color = Color("#78a94b")
			visual.rotation.z = deg_to_rad(70)
		"Bayas":
			var baya = SphereMesh.new()
			baya.radius = 0.105
			baya.height = 0.19
			forma = baya
			material.albedo_color = Color("#c94d55")
		"Carne":
			var pieza_carne = CapsuleMesh.new()
			pieza_carne.radius = 0.13
			pieza_carne.height = 0.24
			forma = pieza_carne
			material.albedo_color = Color("#a94742")
		"Pescado", "Cristal dracónico", "Cristal lunar", "Obsidiana", "Esencia arcana":
			var especial = SphereMesh.new()
			especial.radius = 0.16
			especial.height = 0.32
			forma = especial
			if recurso == "Pescado":
				material.albedo_color = Color("#69c5db")
			elif recurso == "Cristal lunar":
				material.albedo_color = Color("#9e83dc")
			elif recurso == "Obsidiana":
				material.albedo_color = Color("#51436f")
			elif recurso == "Esencia arcana":
				material.albedo_color = Color("#6eb9c9")
			else:
				material.albedo_color = Color("#a77be8")
		"Hongos", "Flores lunares":
			var planta_bola = SphereMesh.new()
			planta_bola.radius = 0.14
			planta_bola.height = 0.24
			forma = planta_bola
			material.albedo_color = Color("#a879c5") if recurso == "Hongos" else Color("#e4c65e")
		"Hierbas medicinales", "Resina":
			var gota = SphereMesh.new()
			gota.radius = 0.12
			gota.height = 0.26
			forma = gota
			material.albedo_color = Color("#83b86c") if recurso == "Hierbas medicinales" else Color("#c78a42")
		"Oro":
			var pepita = SphereMesh.new()
			pepita.radius = 0.13
			pepita.height = 0.20
			forma = pepita
			material.albedo_color = Color("#f1c84e")
		"Báculo arcano":
			var cristal_baculo = SphereMesh.new()
			cristal_baculo.radius = 0.20
			cristal_baculo.height = 0.34
			forma = cristal_baculo
			material.albedo_color = Color("#a987e8")
			material.emission_enabled = true
			material.emission = Color("#8e5bd6")
			material.emission_energy_multiplier = 0.65
		"Semilla de dragón de fuego":
			var semilla_malla_v202 = SphereMesh.new()
			semilla_malla_v202.radius = 0.19
			semilla_malla_v202.height = 0.32
			forma = semilla_malla_v202
			material.albedo_color = Color("#d84b25")
			material.emission_enabled = true
			material.emission = Color("#ff6b26")
			material.emission_energy_multiplier = 0.9
		_: # Piedra y hierro usan fragmentos de roca.
			var fragmento = SphereMesh.new()
			fragmento.radius = 0.13
			fragmento.height = 0.23
			forma = fragmento
			if recurso == "Piedra":
				material.albedo_color = Color("#9aa1a8")
			elif recurso == "Oro":
				material.albedo_color = Color("#e8bd4b")
			else:
				material.albedo_color = Color("#9b8063")
	visual.scale = Vector3(1.0, 0.8, 1.15)
	visual.mesh = forma
	visual.material_override = material
	drop.add_child(visual)
	visual.position.y = 0.15

	var colision = CollisionShape3D.new()
	var esfera_colision = SphereShape3D.new()
	esfera_colision.radius = 0.30
	colision.shape = esfera_colision
	colision.position.y = 0.16
	drop.add_child(colision)
	drop.body_entered.connect(_on_drop_body_entered.bind(drop))

	# Pequeño salto al caer, sin físicas pesadas.
	var destino = drop.global_position + Vector3(randf_range(-0.18, 0.18), 0.03, randf_range(-0.18, 0.18))
	var tween = create_tween()
	tween.tween_property(drop, "global_position", destino, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_drop_body_entered(cuerpo: Node3D, drop: Area3D):
	if cuerpo != jugador or not is_instance_valid(drop):
		return
	var recurso = str(drop.get_meta("drop_recurso", ""))
	var cantidad = int(drop.get_meta("drop_cantidad", 1))
	if danos.has(recurso):
		if not herramientas.has(recurso):
			herramientas.append(recurso)
		equipar(recurso)
		drop.queue_free()
		mostrar_aviso("¡Recogiste " + recurso + "! Ya está en tu barra rápida.")
	else:
		inventario[recurso] = int(inventario.get(recurso, 0)) + cantidad
		drop.queue_free()
		mostrar_aviso("Recogiste " + recurso + " x" + str(cantidad))
	actualizar_hud()


func actualizar_objetivo_hud():
	if barra_objetivo == null or barra_recurso == null:
		return
	if menu != "":
		barra_objetivo.hide()
		barra_recurso.hide()
		return
	var obj = objetivo()
	if obj != null and obj.has_meta("barco"):
		barra_objetivo.text = "BARCO  |  E PARA SUBIR"
		barra_objetivo.show()
		barra_recurso.hide()
		return
	if obj != null and obj.has_meta("cueva_entrada"):
		barra_objetivo.text = "MINA  |  E PARA ENTRAR"
		barra_objetivo.show()
		barra_recurso.hide()
		return
	if obj != null and obj.has_meta("salida_cueva"):
		barra_objetivo.text = "SALIDA  |  E PARA SALIR"
		barra_objetivo.show()
		barra_recurso.hide()
		return
	if obj != null and obj.has_meta("suelo_excavable"):
		barra_objetivo.text = "TIERRA  |  EQUIPÁ LA PALA" if equipado != "Pala" else "TIERRA  |  CLIC PARA REMOVER"
		barra_objetivo.show()
		barra_recurso.hide()
		return
	if obj != null and obj.has_meta("vida") and obj.has_meta("recurso"):
		var hp = float(obj.get_meta("vida"))
		var hp_max = maxf(1.0, float(obj.get_meta("vida_max", 1)))
		var tipo = str(obj.get_meta("tipo", "Recurso")).capitalize()
		if tipo == "Mina" or bool(obj.get_meta("mineral_hud_v235", false)):
			var nombre_mineral_v235 = str(obj.get_meta("recurso", "MINERAL")).to_upper()
			barra_objetivo.text = nombre_mineral_v235 + "  |  VIDA " + str(int(hp)) + " / " + str(int(hp_max))
		else:
			barra_objetivo.text = tipo + "  " + str(int(hp)) + " / " + str(int(hp_max))
		# V238: escala fija de 0 a 100 para todos los recursos; el ancho expresa el porcentaje real.
		var porcentaje_vida_v238 = clampf((hp / hp_max) * 100.0, 0.0, 100.0)
		barra_recurso.min_value = 0.0
		barra_recurso.max_value = 100.0
		barra_recurso.step = 0.1
		barra_recurso.value = porcentaje_vida_v238
		barra_objetivo.show()
		barra_recurso.show()
	else:
		barra_objetivo.hide()
		barra_recurso.hide()


func crear_jugador():
	jugador = CharacterBody3D.new()
	# V206: el jugador colisiona también con la capa 3 usada por el bloqueador físico de la reja.
	jugador.collision_mask = 5
	# V102: facilitar la escalada de laderas rocosas pronunciadas.
	jugador.floor_max_angle = deg_to_rad(78.0)
	jugador.floor_snap_length = 1.35
	jugador.floor_block_on_wall = false
	jugador.floor_constant_speed = true
	jugador.floor_stop_on_slope = true
	jugador.safe_margin = 0.035
	# V287: las partidas nuevas comienzan en la Isla del Archimago; las guardadas restauran su posición.
	jugador.position = _posicion_spawn_prueba_isla_fuego_v171() if MODO_PRUEBA_ISLA_FUEGO_V171 else _posicion_spawn_isla_archimago_v286()
	add_child(jugador)
	if MODO_PRUEBA_ISLA_FUEGO_V171:
		call_deferred("_ajustar_nodo_a_isla_fuego_v178", jugador, 1.0)
	else:
		# No modifica posiciones restauradas de partidas guardadas.
		if datos_carga_pendiente_v139.is_empty():
			jugador.global_position = _posicion_spawn_isla_archimago_v286()
			call_deferred("_ajustar_jugador_inicio_isla_archimago_v286", jugador)
			print("ECLIPSE V287: punto de inicio en Isla del Archimago: ", jugador.position)

	colision_jugador_v206 = CollisionShape3D.new()
	forma_jugador_v206 = CapsuleShape3D.new()
	forma_jugador_v206.radius = 0.35
	forma_jugador_v206.height = ALTURA_JUGADOR_NORMAL_V206
	colision_jugador_v206.shape = forma_jugador_v206
	jugador.add_child(colision_jugador_v206)

	camara = Camera3D.new()
	camara.position = Vector3(0, 0.65, 0)
	camara.current = true
	camara.fov = 78
	jugador.add_child(camara)

	mano = Node3D.new()
	camara.add_child(mano)
	mano.position = Vector3(0.40, -0.45, -0.85)
	equipar("Manos")
	# V48: brazos de vista independientes, con volumen continuo y puños.
	brazo_izq_ref = Node3D.new()
	camara.add_child(brazo_izq_ref)
	brazo_izq_ref.position = Vector3(-0.28, -0.27, -0.58)
	mano_izq_ref = Node3D.new()
	brazo_izq_ref.add_child(mano_izq_ref)
	mano_izq_ref.position = Vector3(0, -0.015, -0.18)
	crear_brazo_v48(brazo_izq_ref, mano_izq_ref, false)
	# V61: brazos y manos mas pequenos en primera persona, sin alterar la animacion.
	brazo_izq_ref.scale = Vector3(0.46, 0.46, 0.58)
	mano_izq_ref.scale = Vector3.ONE * 0.90

	brazo_der_ref = Node3D.new()
	camara.add_child(brazo_der_ref)
	brazo_der_ref.position = Vector3(0.28, -0.27, -0.58)
	mano_der_ref = Node3D.new()
	brazo_der_ref.add_child(mano_der_ref)
	mano_der_ref.position = Vector3(0, -0.015, -0.18)
	crear_brazo_v48(brazo_der_ref, mano_der_ref, true)
	# V61: brazos y manos mas pequenos en primera persona, sin alterar la animacion.
	brazo_der_ref.scale = Vector3(0.46, 0.46, 0.58)
	mano_der_ref.scale = Vector3.ONE * 0.90

	# Cuerpo unido al jugador, NO a la cámara. En primera persona nunca
	# dibujamos la cabeza: solo se ven torso y piernas al mirar hacia abajo.
	cuerpo_ref = Node3D.new()
	jugador.add_child(cuerpo_ref)
	cuerpo_ref.position = Vector3(0, -0.02, 0.10)

	# Torso: queda justo debajo de la cámara y ligeramente detrás de ella.
	esfera(cuerpo_ref, Vector3(0, -0.01, 0.10), Vector3(0.60, 0.52, 0.31), Color("#40566c"))
	esfera(cuerpo_ref, Vector3(0, -0.23, 0.10), Vector3(0.46, 0.31, 0.27), Color("#40566c"))
	# Cintura y dos piernas. No se crea cabeza ni cuello.
	esfera(cuerpo_ref, Vector3(0, -0.34, 0.10), Vector3(0.51, 0.22, 0.30), Color("#35465b"))
	pierna_izq_ref = Node3D.new()
	cuerpo_ref.add_child(pierna_izq_ref)
	pierna_izq_ref.position = Vector3(-0.16, -0.42, 0.10)
	esfera(pierna_izq_ref, Vector3(0, -0.17, 0), Vector3(0.23, 0.40, 0.26), Color("#303d50"))
	esfera(pierna_izq_ref, Vector3(0, -0.43, 0), Vector3(0.18, 0.32, 0.21), Color("#303d50"))
	esfera(pierna_izq_ref, Vector3(0, -0.60, -0.11), Vector3(0.23, 0.16, 0.36), Color("#252a32"))
	pierna_der_ref = Node3D.new()
	cuerpo_ref.add_child(pierna_der_ref)
	pierna_der_ref.position = Vector3(0.16, -0.42, 0.10)
	esfera(pierna_der_ref, Vector3(0, -0.17, 0), Vector3(0.23, 0.40, 0.26), Color("#303d50"))
	esfera(pierna_der_ref, Vector3(0, -0.43, 0), Vector3(0.18, 0.32, 0.21), Color("#303d50"))
	esfera(pierna_der_ref, Vector3(0, -0.60, -0.11), Vector3(0.23, 0.16, 0.36), Color("#252a32"))
	_instalar_modelo_personaje_principal_v199()


func _instalar_modelo_personaje_principal_v199() -> void:
	if cuerpo_ref == null:
		return

	# V211: prioriza el humano normal Villager para que las armaduras se vean
	# como piezas equipadas encima de su cuerpo, no como una skin ya acorazada.
	var ruta_villager_v211 = "res://assets/models/player/villager.glb"
	var ruta = ""
	if ResourceLoader.exists(ruta_villager_v211):
		ruta = ruta_villager_v211
	else:
		# Busca Villager por nombre en cualquier subcarpeta de assets/models,
		# por si el pack quedó dentro de una carpeta propia al descomprimirlo.
		ruta = _buscar_glb_por_alias_v196(
			["villager-male", "human-villager", "villager"],
			"player"
		)

	# Respaldo por si el GLB Villager todavía no se importó en este proyecto.
	if ruta.is_empty():
		ruta = _buscar_glb_por_alias_v196(
			["plate-king-s", "platekings", "plate-king"],
			"player"
		)
		if not ruta.is_empty():
			push_warning("ECLIPSE V211: Villager no encontrado; se usa Plate King S como respaldo.")

	if ruta.is_empty():
		push_warning("ECLIPSE V211: no se encontró Villager en assets/models/player/.")
		return

	for hijo in cuerpo_ref.get_children():
		if hijo is Node3D:
			(hijo as Node3D).visible = false

	modelo_jugador_v199 = _poner_glb_visual_v144(
		cuerpo_ref, ruta, "Personaje_Principal_Villager_V217",
		# Escala intermedia; el cuerpo queda cerca de su posición original.
		Vector3(0.0, -0.12, 0.12), Vector3(0.86, 1.66, 0.86), PI
	)

	if modelo_jugador_v199 == null:
		modelo_jugador_v199 = null
		for hijo in cuerpo_ref.get_children():
			if hijo is Node3D:
				(hijo as Node3D).visible = true
		push_error("ECLIPSE V211: no se pudo instanciar el GLB de Villager.")
		return

	# V212: al usar el cuerpo humano completo, ocultamos los brazos falsos
	# que se dibujaban pegados a la cámara y se veían al mirar hacia abajo.
	if is_instance_valid(brazo_izq_ref):
		brazo_izq_ref.visible = false
	if is_instance_valid(brazo_der_ref):
		brazo_der_ref.visible = false
	cuerpo_ref.visible = true
	modelo_jugador_v199.visible = true

	_preparar_animaciones_personaje_principal_v199(modelo_jugador_v199)
	print("ECLIPSE V213: protagonista GLB cargado | ", ruta, " | brazos procedurales ocultos")


func _preparar_animaciones_personaje_principal_v199(raiz: Node) -> void:
	animador_jugador_v199 = null
	animacion_idle_jugador_v199 = ""
	animacion_caminar_jugador_v199 = ""
	animacion_correr_jugador_v199 = ""
	animacion_interaccion_jugador_v217 = ""
	gesto_recoleccion_activo_v217 = false
	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(raiz, reproductores)
	if reproductores.is_empty():
		push_warning("ECLIPSE V217: el GLB del protagonista no contiene AnimationPlayer.")
		return

	# Elegimos el reproductor que realmente contiene Wave, y usamos ese mismo
	# reproductor para Idle/Walk/Run para evitar que dos animadores se pisen.
	var reproductor_elegido_v217: AnimationPlayer = reproductores[0]
	for reproductor_v217 in reproductores:
		for clip_v217 in reproductor_v217.get_animation_list():
			var nombre_v217 = str(clip_v217).to_lower().replace("_", " ").replace("-", " ")
			if "wave" in nombre_v217:
				reproductor_elegido_v217 = reproductor_v217
				animacion_interaccion_jugador_v217 = str(clip_v217)
				break
		if not animacion_interaccion_jugador_v217.is_empty():
			break

	animador_jugador_v199 = reproductor_elegido_v217
	# Procesa las animaciones del GLB en física antes de aplicar la pose adicional del brazo.
	animador_jugador_v199.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	animador_jugador_v199.process_priority = -10
	_preparar_huesos_brazo_derecho_v220(raiz)
	var clips_disponibles_v217 = animador_jugador_v199.get_animation_list()
	for clip_v217 in clips_disponibles_v217:
		var nombre_clip_v217 = str(clip_v217).to_lower()
		if animacion_idle_jugador_v199.is_empty() and ("idle" in nombre_clip_v217 or "rest" in nombre_clip_v217):
			animacion_idle_jugador_v199 = str(clip_v217)
		elif animacion_correr_jugador_v199.is_empty() and ("run" in nombre_clip_v217 or "sprint" in nombre_clip_v217):
			animacion_correr_jugador_v199 = str(clip_v217)
		elif animacion_caminar_jugador_v199.is_empty() and ("walk" in nombre_clip_v217 or "move" in nombre_clip_v217):
			animacion_caminar_jugador_v199 = str(clip_v217)

	if animacion_interaccion_jugador_v217.is_empty():
		push_warning("ECLIPSE V217: no se encontró Wave. Clips disponibles: " + str(clips_disponibles_v217))
	else:
		var gesto_v217 = animador_jugador_v199.get_animation(animacion_interaccion_jugador_v217)
		if gesto_v217 != null:
			gesto_v217.loop_mode = Animation.LOOP_NONE
		print("ECLIPSE V217: gesto Wave disponible (no controla el tiempo del golpe).")

	if not animacion_idle_jugador_v199.is_empty():
		animador_jugador_v199.play(animacion_idle_jugador_v199)


func _iniciar_gesto_recoleccion_v217() -> void:
	if animador_jugador_v199 == null or not is_instance_valid(animador_jugador_v199):
		push_warning("ECLIPSE V217: no hay AnimationPlayer válido para el gesto.")
		return
	if animacion_interaccion_jugador_v217.is_empty():
		push_warning("ECLIPSE V217: falta Wave; revisá los clips importados del GLB.")
		return
	var gesto_v217 = animador_jugador_v199.get_animation(animacion_interaccion_jugador_v217)
	if gesto_v217 == null:
		return
	gesto_v217.loop_mode = Animation.LOOP_NONE
	animador_jugador_v199.stop()
	animador_jugador_v199.speed_scale = 1.0
	animador_jugador_v199.play(animacion_interaccion_jugador_v217, 0.04)
	print("ECLIPSE V217: ejecutando gesto de recolección | ", animacion_interaccion_jugador_v217)


func _preparar_huesos_brazo_derecho_v220(raiz: Node) -> void:
	skeleton_brazo_jugador_v220 = null
	hueso_brazo_superior_v220 = -1
	hueso_antebrazo_v220 = -1
	hueso_mano_v220 = -1
	var esqueletos_v221: Array[Node] = []
	if raiz is Skeleton3D:
		esqueletos_v221.append(raiz)
	for nodo_v221 in raiz.find_children("*", "Skeleton3D", true, false):
		esqueletos_v221.append(nodo_v221)

	var mejor_puntuacion_v221 = 0
	for candidato_v221 in esqueletos_v221:
		var esqueleto_v221 = candidato_v221 as Skeleton3D
		if esqueleto_v221 == null:
			continue
		var superior_v221 = -1
		var antebrazo_v221 = -1
		var mano_v221 = -1
		for indice_v221 in range(esqueleto_v221.get_bone_count()):
			var nombre_original_v221 = esqueleto_v221.get_bone_name(indice_v221).to_lower()
			var nombre_v221 = nombre_original_v221
			for prefijo_v221 in ["mixamorig:", "mixamorig", "armature|", "bip001 "]:
				nombre_v221 = nombre_v221.replace(prefijo_v221, "")
			var normal_v221 = nombre_v221.replace("_", "").replace("-", "").replace(".", "").replace(" ", "").replace(":", "")
			var lado_derecho_v221 = "right" in normal_v221 or normal_v221.begins_with("r") or normal_v221.ends_with("r")
			if not lado_derecho_v221:
				continue
			if "forearm" in normal_v221 or "lowerarm" in normal_v221:
				antebrazo_v221 = indice_v221
			elif "hand" in normal_v221 and not "finger" in normal_v221:
				mano_v221 = indice_v221
			elif ("upperarm" in normal_v221) or ("arm" in normal_v221 and not "fore" in normal_v221 and not "lower" in normal_v221):
				superior_v221 = indice_v221

		var puntuacion_v221 = (2 if superior_v221 >= 0 else 0) + (2 if antebrazo_v221 >= 0 else 0) + (1 if mano_v221 >= 0 else 0)
		if puntuacion_v221 > mejor_puntuacion_v221:
			mejor_puntuacion_v221 = puntuacion_v221
			skeleton_brazo_jugador_v220 = esqueleto_v221
			hueso_brazo_superior_v220 = superior_v221
			hueso_antebrazo_v220 = antebrazo_v221
			hueso_mano_v220 = mano_v221

	if skeleton_brazo_jugador_v220 == null or mejor_puntuacion_v221 < 2:
		var diagnostico_esqueletos_v221: Array[String] = []
		for candidato_v221 in esqueletos_v221:
			var esqueleto_v221 = candidato_v221 as Skeleton3D
			if esqueleto_v221 == null:
				continue
			var nombres_v221: Array[String] = []
			for indice_v221 in range(esqueleto_v221.get_bone_count()):
				nombres_v221.append(esqueleto_v221.get_bone_name(indice_v221))
			diagnostico_esqueletos_v221.append(str(esqueleto_v221.name) + "=" + str(nombres_v221))
		push_warning("ECLIPSE V221: no se pudo identificar el brazo derecho. Esqueletos/huesos: " + str(diagnostico_esqueletos_v221))
		return

	print("ECLIPSE V221: esqueleto=", skeleton_brazo_jugador_v220.name,
		" | brazo=", skeleton_brazo_jugador_v220.get_bone_name(hueso_brazo_superior_v220) if hueso_brazo_superior_v220 >= 0 else "sin brazo",
		" | antebrazo=", skeleton_brazo_jugador_v220.get_bone_name(hueso_antebrazo_v220) if hueso_antebrazo_v220 >= 0 else "sin antebrazo",
		" | mano=", skeleton_brazo_jugador_v220.get_bone_name(hueso_mano_v220) if hueso_mano_v220 >= 0 else "sin mano")


func _golpe_capturar_pose_base_v221() -> void:
	if skeleton_brazo_jugador_v220 == null or not is_instance_valid(skeleton_brazo_jugador_v220):
		return
	if hueso_brazo_superior_v220 >= 0:
		pose_base_brazo_superior_v220 = skeleton_brazo_jugador_v220.get_bone_pose_rotation(hueso_brazo_superior_v220)
	if hueso_antebrazo_v220 >= 0:
		pose_base_antebrazo_v220 = skeleton_brazo_jugador_v220.get_bone_pose_rotation(hueso_antebrazo_v220)
	if hueso_mano_v220 >= 0:
		pose_base_mano_v220 = skeleton_brazo_jugador_v220.get_bone_pose_rotation(hueso_mano_v220)
	brazo_esqueleto_animado_v220 = false
	print("ECLIPSE V222: pose del brazo capturada antes del golpe | indices=",
		hueso_brazo_superior_v220, "/", hueso_antebrazo_v220, "/", hueso_mano_v220)


func _actualizar_gesto_brazo_esqueleto_v220() -> void:
	if skeleton_brazo_jugador_v220 == null or not is_instance_valid(skeleton_brazo_jugador_v220):
		return

	if tiempo_golpe < 0.0:
		if brazo_esqueleto_animado_v220:
			if hueso_brazo_superior_v220 >= 0:
				skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_brazo_superior_v220, pose_base_brazo_superior_v220)
			if hueso_antebrazo_v220 >= 0:
				skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_antebrazo_v220, pose_base_antebrazo_v220)
			if hueso_mano_v220 >= 0:
				skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_mano_v220, pose_base_mano_v220)
			brazo_esqueleto_animado_v220 = false
		return

	# Arranque, extensión de la mano y regreso. La fase de máxima extensión
	# coincide con PROGRESO_IMPACTO_GOLPE_V221.
	var p_v221 = clampf(tiempo_golpe / duracion_golpe, 0.0, 1.0)
	var preparar_v221 = smoothstep(0.0, 0.25, p_v221) * (1.0 - smoothstep(0.25, 0.43, p_v221))
	var extender_v221 = smoothstep(0.25, 0.43, p_v221) * (1.0 - smoothstep(0.43, 0.74, p_v221))
	var regresar_v221 = smoothstep(0.62, 1.0, p_v221)
	var hombro_x_v221 = deg_to_rad(-32.0) * preparar_v221 + deg_to_rad(72.0) * extender_v221
	var hombro_z_v221 = deg_to_rad(-18.0) * preparar_v221 + deg_to_rad(22.0) * extender_v221
	var codo_x_v221 = deg_to_rad(24.0) * preparar_v221 + deg_to_rad(78.0) * extender_v221
	var muneca_x_v221 = deg_to_rad(-18.0) * extender_v221

	if hueso_brazo_superior_v220 >= 0:
		var giro_hombro_v221 = Quaternion(Vector3.RIGHT, hombro_x_v221 * (1.0 - regresar_v221)) * Quaternion(Vector3.FORWARD, hombro_z_v221 * (1.0 - regresar_v221))
		skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_brazo_superior_v220, pose_base_brazo_superior_v220 * giro_hombro_v221)
	if hueso_antebrazo_v220 >= 0:
		var giro_codo_v221 = Quaternion(Vector3.RIGHT, codo_x_v221 * (1.0 - regresar_v221))
		skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_antebrazo_v220, pose_base_antebrazo_v220 * giro_codo_v221)
	if hueso_mano_v220 >= 0:
		var giro_muneca_v221 = Quaternion(Vector3.RIGHT, muneca_x_v221 * (1.0 - regresar_v221))
		skeleton_brazo_jugador_v220.set_bone_pose_rotation(hueso_mano_v220, pose_base_mano_v220 * giro_muneca_v221)

	if hueso_brazo_superior_v220 >= 0:
		skeleton_brazo_jugador_v220.force_update_bone_child_transform(hueso_brazo_superior_v220)
	elif hueso_antebrazo_v220 >= 0:
		skeleton_brazo_jugador_v220.force_update_bone_child_transform(hueso_antebrazo_v220)
	if not brazo_esqueleto_animado_v220:
		print("ECLIPSE V222: movimiento del brazo aplicado al Skeleton3D | progreso=", snappedf(p_v221, 0.01))
	brazo_esqueleto_animado_v220 = true


func _actualizar_animacion_personaje_principal_v199(moviendo: bool, corriendo: bool) -> void:
	if animador_jugador_v199 == null or not is_instance_valid(animador_jugador_v199):
		return

	# V218: la acción de recolección se representa con el brazo de primera persona;
	# el esqueleto Villager mantiene únicamente sus animaciones de locomoción.
	var elegido = animacion_idle_jugador_v199
	if moviendo and corriendo and not animacion_correr_jugador_v199.is_empty():
		elegido = animacion_correr_jugador_v199
	elif moviendo and not animacion_caminar_jugador_v199.is_empty():
		elegido = animacion_caminar_jugador_v199
	elif moviendo and not animacion_correr_jugador_v199.is_empty():
		elegido = animacion_correr_jugador_v199
	if elegido != "" and (animador_jugador_v199.current_animation != elegido or not animador_jugador_v199.is_playing()):
		var animacion = animador_jugador_v199.get_animation(elegido)
		if animacion != null:
			animacion.loop_mode = Animation.LOOP_LINEAR
		animador_jugador_v199.speed_scale = 1.0
		animador_jugador_v199.play(elegido, 0.18)


func crear_interfaz():
	interfaz = CanvasLayer.new()
	add_child(interfaz)

	# Información pequeña y ordenada arriba a la izquierda.
	estado = Label.new()
	estado.position = Vector2(18, 14)
	estado.add_theme_font_size_override("font_size", 15)
	interfaz.add_child(estado)

	etiqueta_rendimiento = Label.new()
	etiqueta_rendimiento.position = Vector2(18, 42)
	etiqueta_rendimiento.size = Vector2(360, 22)
	etiqueta_rendimiento.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta_rendimiento.add_theme_font_size_override("font_size", 12)
	etiqueta_rendimiento.add_theme_color_override("font_color", Color("#d9e8d5"))
	etiqueta_rendimiento.text = "F3: FPS"
	etiqueta_rendimiento.hide()
	interfaz.add_child(etiqueta_rendimiento)

	var mira = Label.new()
	mira.text = "+"
	mira.add_theme_font_size_override("font_size", 26)
	interfaz.add_child(mira)
	mira.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mira.position -= Vector2(8, 17)

	barra_objetivo = Label.new()
	interfaz.add_child(barra_objetivo)
	barra_objetivo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	barra_objetivo.position += Vector2(-160, 30)
	barra_objetivo.size = Vector2(320, 28)
	barra_objetivo.add_theme_color_override("font_color", Color("#fff1c9"))
	barra_objetivo.add_theme_color_override("font_shadow_color", Color("#111820"))
	barra_objetivo.add_theme_constant_override("shadow_offset_x", 1)
	barra_objetivo.add_theme_constant_override("shadow_offset_y", 1)
	barra_objetivo.z_index = 8
	barra_objetivo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	barra_objetivo.add_theme_font_size_override("font_size", 15)
	barra_objetivo.hide()

	barra_recurso = ProgressBar.new()
	interfaz.add_child(barra_recurso)
	barra_recurso.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	barra_recurso.position += Vector2(-125, 60)
	barra_recurso.custom_minimum_size = Vector2(250, 13)
	barra_recurso.size = Vector2(250, 13)
	barra_recurso.z_index = 8
	barra_recurso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra_recurso.min_value = 0
	barra_recurso.max_value = 100
	barra_recurso.step = 1.0
	barra_recurso.show_percentage = false
	var fondo_recurso = StyleBoxFlat.new()
	fondo_recurso.bg_color = Color("#202a30", 0.92)
	fondo_recurso.set_border_width_all(0)
	fondo_recurso.set_corner_radius_all(3)
	var relleno_recurso = StyleBoxFlat.new()
	relleno_recurso.bg_color = Color("#83bd65")
	relleno_recurso.set_border_width_all(0)
	relleno_recurso.set_corner_radius_all(3)
	barra_recurso.add_theme_stylebox_override("background", fondo_recurso)
	barra_recurso.add_theme_stylebox_override("fill", relleno_recurso)
	barra_recurso.hide()

	aviso = Label.new()
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 18)
	interfaz.add_child(aviso)
	aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	aviso.position = Vector2(get_viewport().size.x / 2 - 300, get_viewport().size.y - 85)
	aviso.size = Vector2(600, 36)

	panel = Panel.new()
	var estilo_menu = StyleBoxFlat.new()
	estilo_menu.bg_color = Color("#17232b", 0.97)
	estilo_menu.border_color = Color("#718b83")
	estilo_menu.set_border_width_all(1)
	estilo_menu.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", estilo_menu)
	interfaz.add_child(panel)
	panel.size = Vector2(650, 520)
	panel.position = get_viewport().get_visible_rect().size / 2 - panel.size / 2
	panel.hide()

	# Panel de supervivencia fijo en la esquina inferior derecha.
	var panel_hud = PanelContainer.new()
	interfaz.add_child(panel_hud)
	panel_hud.anchor_left = 1.0
	panel_hud.anchor_top = 1.0
	panel_hud.anchor_right = 1.0
	panel_hud.anchor_bottom = 1.0
	var vista = get_viewport().get_visible_rect().size
	var compacto = vista.y < 500
	panel_hud.offset_left = -190 if compacto else -205
	panel_hud.offset_top = -142 if compacto else -150
	panel_hud.offset_right = -8
	panel_hud.offset_bottom = -8
	# Fondo casi transparente y SIN marco exterior.
	var estilo_hud = StyleBoxFlat.new()
	estilo_hud.bg_color = Color(0.025, 0.035, 0.045, 0.30)
	estilo_hud.set_border_width_all(0)
	estilo_hud.set_corner_radius_all(5)
	estilo_hud.content_margin_left = 5
	estilo_hud.content_margin_right = 5
	estilo_hud.content_margin_top = 4
	estilo_hud.content_margin_bottom = 4
	panel_hud.add_theme_stylebox_override("panel", estilo_hud)

	var hud = VBoxContainer.new()
	panel_hud.add_child(hud)
	hud.add_theme_constant_override("separation", 2)
	barra_vida = crear_barra(hud, "♥  VIDA", Color("#e34b59"))
	barra_energia = crear_barra(hud, "⚡  ENERGÍA", Color("#e8c84a"))
	barra_hambre = crear_barra(hud, "🍖  HAMBRE", Color("#dc9148"))
	barra_sed = crear_barra(hud, "💧  SED", Color("#4a9ee8"))
	barra_cansancio = crear_barra(hud, "☾  DESCANSO", Color("#9b83d5"))

	# Minimapa más grande y con un estilo de mapa de supervivencia.
	mapa_hud = MiniMapa.new()
	interfaz.add_child(mapa_hud)
	mapa_hud.anchor_left = 1.0
	mapa_hud.anchor_top = 0.0
	mapa_hud.anchor_right = 1.0
	mapa_hud.anchor_bottom = 0.0
	mapa_hud.offset_left = -122 if compacto else -205
	mapa_hud.offset_top = 10 if compacto else 16
	mapa_hud.offset_right = -10 if compacto else -16
	mapa_hud.offset_bottom = 122 if compacto else 205
	mapa_hud.jugador_ref = jugador
	mapa_hud.puntos = objetos_mapa
	mapa_hud.islas = centros_islas
	crear_barra_rapida()
	actualizar_barra_rapida()
	actualizar_hud()
	crear_flash_danio()
	crear_pantalla_muerte()



func crear_flash_danio():
	flash_danio = ColorRect.new()
	flash_danio.name = "FlashRojoDanio"
	flash_danio.color = Color(0.82, 0.015, 0.025, 0.0)
	flash_danio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_danio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_danio.z_index = 20
	interfaz.add_child(flash_danio)


func mostrar_flash_danio(cantidad: float):
	if flash_danio == null or not is_instance_valid(flash_danio):
		return
	if cantidad < 1.0 and reloj_flash_danio > 0.02:
		return
	var fuerza_flash = clampf(0.045 + cantidad * 0.0035, 0.045, 0.12)
	intensidad_flash_danio = maxf(intensidad_flash_danio, fuerza_flash)
	reloj_flash_danio = 0.16


func actualizar_flash_danio(delta: float):
	if flash_danio == null or not is_instance_valid(flash_danio):
		return
	if reloj_flash_danio > 0.0:
		reloj_flash_danio = maxf(0.0, reloj_flash_danio - delta)
	else:
		intensidad_flash_danio = move_toward(intensidad_flash_danio, 0.0, delta * 1.45)
	var color_actual = flash_danio.color
	color_actual.a = intensidad_flash_danio
	flash_danio.color = color_actual

func crear_pantalla_muerte():
	# Pantalla de muerte superpuesta al HUD, con fondo gradual y botón de reaparición.
	pantalla_muerte = Control.new()
	pantalla_muerte.name = "PantallaMuerte"
	pantalla_muerte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pantalla_muerte.mouse_filter = Control.MOUSE_FILTER_STOP
	interfaz.add_child(pantalla_muerte)

	fondo_muerte = ColorRect.new()
	fondo_muerte.color = Color(0.015, 0.02, 0.03, 0.0)
	fondo_muerte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pantalla_muerte.add_child(fondo_muerte)

	var centro = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pantalla_muerte.add_child(centro)

	panel_muerte = PanelContainer.new()
	panel_muerte.custom_minimum_size = Vector2(430, 245)
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.035, 0.045, 0.055, 0.97)
	estilo.set_border_width_all(2)
	estilo.border_color = Color("#71808b")
	estilo.set_corner_radius_all(12)
	estilo.content_margin_left = 28
	estilo.content_margin_right = 28
	estilo.content_margin_top = 24
	estilo.content_margin_bottom = 24
	panel_muerte.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel_muerte)

	var contenido = VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 14)
	panel_muerte.add_child(contenido)

	titulo_muerte = Label.new()
	titulo_muerte.text = "HAS MUERTO"
	titulo_muerte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_muerte.add_theme_font_size_override("font_size", 34)
	titulo_muerte.add_theme_color_override("font_color", Color("#e76a65"))
	contenido.add_child(titulo_muerte)

	detalle_muerte = Label.new()
	detalle_muerte.text = "Perdiste los materiales y las herramientas que llevabas."
	detalle_muerte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detalle_muerte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalle_muerte.add_theme_font_size_override("font_size", 16)
	contenido.add_child(detalle_muerte)

	boton_reaparecer = Button.new()
	boton_reaparecer.text = "REAPARECER"
	boton_reaparecer.custom_minimum_size = Vector2(220, 48)
	boton_reaparecer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton_reaparecer.add_theme_font_size_override("font_size", 19)
	contenido.add_child(boton_reaparecer)
	boton_reaparecer.pressed.connect(reaparecer)

	panel_muerte.hide()
	pantalla_muerte.hide()


func crear_barra_rapida():
	# Acceso rápido a las herramientas con las teclas 1 a 5.
	barra_rapida = HBoxContainer.new()
	interfaz.add_child(barra_rapida)
	barra_rapida.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	barra_rapida.offset_left = -155
	barra_rapida.offset_top = -54
	barra_rapida.offset_right = 155
	barra_rapida.offset_bottom = -8
	barra_rapida.add_theme_constant_override("separation", 5)
	for i in range(5):
		var ranura = PanelContainer.new()
		ranura.custom_minimum_size = Vector2(56, 42)
		var estilo = StyleBoxFlat.new()
		estilo.bg_color = Color(0.035, 0.05, 0.065, 0.82)
		estilo.set_border_width_all(1)
		estilo.border_color = Color(0.55, 0.62, 0.68, 0.75)
		estilo.set_corner_radius_all(5)
		ranura.add_theme_stylebox_override("panel", estilo)
		barra_rapida.add_child(ranura)
		var etiqueta = Label.new()
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiqueta.add_theme_font_size_override("font_size", 10)
		etiqueta.add_theme_color_override("font_color", Color.WHITE)
		ranura.add_child(etiqueta)
		ranuras_rapidas.append(ranura)
		etiquetas_rapidas.append(etiqueta)


func actualizar_barra_rapida():
	if etiquetas_rapidas.is_empty():
		return
	for i in range(etiquetas_rapidas.size()):
		var nombre = str(herramientas[i]) if i < herramientas.size() else ""
		var texto = str(i + 1) + "\n" + (nombre if nombre != "" else "—")
		etiquetas_rapidas[i].text = texto
		var estilo = StyleBoxFlat.new()
		estilo.bg_color = Color(0.16, 0.22, 0.27, 0.96) if nombre == equipado and nombre != "" else Color(0.035, 0.05, 0.065, 0.82)
		estilo.set_border_width_all(2 if nombre == equipado and nombre != "" else 1)
		estilo.border_color = Color("#f2c94c") if nombre == equipado and nombre != "" else Color(0.55, 0.62, 0.68, 0.75)
		estilo.set_corner_radius_all(5)
		ranuras_rapidas[i].add_theme_stylebox_override("panel", estilo)


func crear_barra(padre: VBoxContainer, nombre: String, color: Color) -> ProgressBar:
	var columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation", 1)
	padre.add_child(columna)
	var titulo = Label.new()
	titulo.text = nombre
	titulo.add_theme_font_size_override("font_size", 10)
	titulo.add_theme_color_override("font_color", Color("#f1f3f5"))
	columna.add_child(titulo)
	var barra = ProgressBar.new()
	barra.custom_minimum_size = Vector2(165, 10)
	barra.min_value = 0
	barra.max_value = 100
	barra.show_percentage = false
	var fondo = StyleBoxFlat.new()
	fondo.bg_color = Color("#27313a", 0.82)
	fondo.set_border_width_all(0)
	fondo.set_corner_radius_all(3)
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = color
	relleno.set_border_width_all(0)
	relleno.set_corner_radius_all(3)
	barra.add_theme_stylebox_override("background", fondo)
	barra.add_theme_stylebox_override("fill", relleno)
	columna.add_child(barra)
	return barra


func mostrar_aviso(texto: String):
	aviso.text = texto
	aviso_reloj = 3.0


func _limitar_agua_inventario_v186() -> void:
	var agua_actual_v186 = int(inventario.get("Agua", 0))
	inventario["Agua"] = clampi(agua_actual_v186, 0, CAPACIDAD_AGUA_V186)


func actualizar_hud():
	_limitar_agua_inventario_v186()
	var fase = "NOCHE" if noche else "DÍA"
	estado.text = "ECLIPSE FRONTIER  |  %s  |  Noche %d  |  Nivel %d  |  %d monedas  |  %d oro" % [fase, noches, nivel, monedas, int(inventario.get("Oro", 0))]
	if barra_vida != null:
		barra_vida.value = vida / vida_max * 100.0
		barra_energia.value = energia / energia_max * 100.0
		barra_hambre.value = hambre
		barra_sed.value = sed
		barra_cansancio.value = cansancio
	if mapa_hud != null:
		mapa_hud.queue_redraw()


func ganar_xp(cantidad: int):
	xp += cantidad
	while xp >= nivel * 50:
		xp -= nivel * 50
		nivel += 1
		fuerza += 1
		resistencia += 1
		vida_max += 5
		vida = vida_max
		mostrar_aviso("¡SUBISTE AL NIVEL " + str(nivel) + "!")
	actualizar_hud()


func desbloquear():
	for receta in recetas:
		desbloqueados[receta] = true


func _actualizar_defensa_armadura_v203() -> void:
	defensa_armadura_v203 = 0
	for slot_armadura_v203 in armadura_equipo_v203.keys():
		var pieza_equipo_v203 = str(armadura_equipo_v203.get(slot_armadura_v203, ""))
		if datos_armadura_v203.has(pieza_equipo_v203):
			defensa_armadura_v203 += int(datos_armadura_v203[pieza_equipo_v203].get("defensa", 0))


func equipar_armadura_v203(nombre: String) -> void:
	if not datos_armadura_v203.has(nombre) or int(inventario.get(nombre, 0)) <= 0:
		return
	var slot_armadura_v203 = str(datos_armadura_v203[nombre].get("slot", ""))
	if slot_armadura_v203.is_empty():
		return
	var anterior_armadura_v203 = str(armadura_equipo_v203.get(slot_armadura_v203, ""))
	if anterior_armadura_v203 == nombre:
		mostrar_aviso("Esa pieza ya está equipada.")
		return
	if not anterior_armadura_v203.is_empty():
		inventario[anterior_armadura_v203] = int(inventario.get(anterior_armadura_v203, 0)) + 1
	inventario[nombre] = int(inventario.get(nombre, 0)) - 1
	armadura_equipo_v203[slot_armadura_v203] = nombre
	_actualizar_defensa_armadura_v203()
	mostrar_aviso("Equipaste %s. Defensa total: %d." % [nombre, defensa_armadura_v203])
	actualizar_hud()
	cerrar_menu()
	abrir_menu("Inventario")


func _reducir_danio_por_armadura_v203(danio_entrada: float) -> float:
	var reduccion_v203 = clampf(float(defensa_armadura_v203) * 0.025, 0.0, 0.55)
	return danio_entrada * (1.0 - reduccion_v203)


func estacion_requerida(nombre: String) -> String:
	# V199: cada receta pertenece a una estación concreta.
	if nombre in ["Barco", "Hacha madera", "Pico madera", "Pala", "Antorcha", "Espada de madera", "Arco", "Flechas x5", "Chaleco salvavidas", "Aletas", "Poción curativa"]:
		return "Carpintería"
	if nombre in ["Puerta", "Pared", "Suelo", "Fogata", "Horno", "Cuerda x2", "Escalera de madera", "Escalera de cuerda", "Puente de madera", "Puente colgante"]:
		return "Construcción"
	if nombre in ["Hacha piedra", "Hacha hierro", "Pico piedra", "Pico hierro", "Espada de piedra", "Espada de cobre", "Espada de hierro", "Espada de oro", "Espada de cristal dracónico", "Espada de cristal lunar", "Espada arcana", "Espada de obsidiana", "Báculo arcano", "Amuleto de protección"] or datos_armadura_v203.has(nombre):
		return "Yunque"
	return ""


func puede_fabricar(nombre: String) -> bool:
	if not recetas.has(nombre) or not desbloqueados.has(nombre):
		return false
	var estacion_necesaria = estacion_requerida(nombre)
	if estacion_necesaria != "" and estacion_fabricacion != estacion_necesaria:
		return false
	if nombre == "Chaleco salvavidas" and chaleco_salvavidas:
		return false
	if nombre == "Aletas" and aletas_nado:
		return false
	if nombre == "Amuleto de protección" and amuleto_proteccion:
		return false
	for material in recetas[nombre]:
		if inventario.get(material, 0) < recetas[nombre][material]:
			return false
	return true


func fabricar(nombre: String):
	if not puede_fabricar(nombre):
		return

	var posicion_barco = Vector3.ZERO
	if nombre == "Barco":
		var direccion = -camara.global_transform.basis.z
		direccion.y = 0
		if direccion.length() < 0.1:
			direccion = Vector3.FORWARD
		direccion = direccion.normalized()
		posicion_barco = jugador.global_position + direccion * 5.0
		posicion_barco.y = 0.0
		if not esta_en_mar(posicion_barco):
			var alternativas = [jugador.global_position + jugador.global_transform.basis.x * 5.0, jugador.global_position - jugador.global_transform.basis.x * 5.0, jugador.global_position + direccion * 8.0]
			var encontrada = false
			for alternativa in alternativas:
				if esta_en_mar(alternativa):
					posicion_barco = alternativa
					encontrada = true
					break
			if not encontrada:
				mostrar_aviso("Mirás hacia tierra. Acercate al agua y apuntá al mar para colocar el barco.")
				return

	for material in recetas[nombre]:
		inventario[material] -= recetas[nombre][material]

	if nombre == "Barco":
		posicion_barco.y = -0.15
		crear_barco(posicion_barco)
		cerrar_menu()
		ganar_xp(20)
		mostrar_aviso("¡Barco fabricado en el agua! Presioná E para subir")
		return

	if nombre == "Flechas x5":
		inventario["Flechas"] = int(inventario.get("Flechas", 0)) + 5
	elif nombre == "Antorcha":
		inventario["Antorcha"] = int(inventario.get("Antorcha", 0)) + 1
		if not herramientas.has("Antorcha"):
			herramientas.append("Antorcha")
		equipar("Antorcha")
	elif nombre == "Cuerda x2":
		inventario["Cuerda"] = int(inventario.get("Cuerda", 0)) + 2
	elif nombre == "Chaleco salvavidas":
		chaleco_salvavidas = true
	elif nombre == "Aletas":
		aletas_nado = true
	elif nombre == "Amuleto de protección":
		amuleto_proteccion = true
	elif danos.has(nombre):
		if not herramientas.has(nombre):
			herramientas.append(nombre)
		equipar(nombre)
	else:
		inventario[nombre] = inventario.get(nombre, 0) + 1

	cerrar_menu()
	ganar_xp(10)
	mostrar_aviso("Fabricaste: " + nombre)


func equipar(nombre: String):
	equipado = nombre
	for hijo in mano.get_children():
		hijo.queue_free()
	if nombre == "Manos":
		# Las manos reales ya están modeladas en los brazos; no duplicarlas.
		pass
	elif nombre == "Antorcha":
		_poner_antorcha_en_mano_v199()
	elif nombre == "Piedra":
		esfera(mano, Vector3.ZERO, Vector3(0.32, 0.25, 0.3), Color("#777e83"))
	elif nombre == "Pala":
		# La misma pala GLB del pack se usa al fabricarla y al excavar en cualquier zona.
		_poner_herramienta_glb_en_mano_v198("pala")
	elif nombre.begins_with("Pico"):
		# Pico de madera, piedra o hierro comparten un solo modelo GLB; solo cambia su eficacia.
		_poner_herramienta_glb_en_mano_v198("pico")
	else:
		caja(mano, Vector3(0.07, 0.07, 0.65), Vector3.ZERO, Color("#805332"))
		var metal = Color("#929ba5") if nombre.contains("hierro") else Color("#777f88")
		if nombre.contains("madera"):
			metal = Color("#996d42")
		if nombre.begins_with("Espada"):
			# V241: cada espada fabricada muestra el color propio de su mineral.
			var color_filo_v241 = Color("#b9c3ce")
			match nombre:
				"Espada de madera":
					color_filo_v241 = Color("#986b3f")
				"Espada de cobre":
					color_filo_v241 = Color("#c77c48")
				"Espada de hierro":
					color_filo_v241 = Color("#b9c3ce")
				"Espada de oro":
					color_filo_v241 = Color("#e8bd4b")
				"Espada de cristal dracónico":
					color_filo_v241 = Color("#c78ff5")
				"Espada de cristal lunar":
					color_filo_v241 = Color("#83c0ef")
				"Espada arcana":
					color_filo_v241 = Color("#6ed4bd")
				"Espada de obsidiana":
					color_filo_v241 = Color("#66518e")
			caja(mano, Vector3(0.12, 0.10, 0.78), Vector3(0, 0.03, -0.48), color_filo_v241)
			caja(mano, Vector3(0.38, 0.10, 0.12), Vector3(0, 0.02, -0.12), Color("#785638"))
		elif nombre == "Arco":
			esfera(mano, Vector3(0, 0, -0.38), Vector3(0.12, 0.62, 0.12), Color("#a87843"))
		elif nombre == "Báculo arcano":
			caja(mano, Vector3(0.09, 0.09, 1.05), Vector3(0, 0, -0.25), Color("#66442f"))
			esfera(mano, Vector3(0, 0.05, -0.82), Vector3(0.28, 0.32, 0.28), Color("#a78be8"))
		elif nombre.begins_with("Hacha"):
			# Cabeza ancha y desplazada a un costado para que se lea como hacha.
			caja(mano, Vector3(0.12, 0.30, 0.16), Vector3(-0.13, 0.02, -0.27), metal)
			caja(mano, Vector3(0.20, 0.22, 0.13), Vector3(-0.24, 0.02, -0.27), metal)
		else:
			caja(mano, Vector3(0.30, 0.17, 0.20), Vector3(0, 0, -0.28), metal)
	actualizar_barra_rapida()
	if is_instance_valid(estado):
		actualizar_hud()


func objetivo():
	var inicio = camara.global_position
	# V236: el pico alcanza las vetas sin exigir apuntar a la parte más alta del modelo.
	var alcance = 28.0 if equipado == "Arco" else (6.0 if equipado == "Pala" or equipado.begins_with("Pico") else 4.5)
	var fin = inicio - camara.global_transform.basis.z * alcance
	var consulta = PhysicsRayQueryParameters3D.create(inicio, fin)
	consulta.collision_mask = 3
	consulta.exclude = [jugador.get_rid()]
	var resultado = get_world_3d().direct_space_state.intersect_ray(consulta)
	if resultado.is_empty():
		return null
	ultimo_punto_objetivo = resultado["position"]
	ultimo_normal_objetivo = resultado["normal"]
	return resultado["collider"]


func agregar_vertice_excavacion(st: SurfaceTool, vertice: Vector3, color: Color):
	st.set_color(color)
	st.add_vertex(vertice)


func crear_hoyo_tierra(posicion: Vector3) -> Node3D:
	# La malla representa una pequeña depresión en la tierra. No modifica la
	# colisión global del terreno, pero deja una marca clara de suelo removido.
	var excavacion = Node3D.new()
	excavacion.name = "Tierra_Excavada"
	add_child(excavacion)
	excavacion.global_position = Vector3(posicion.x, posicion.y + 0.012, posicion.z)

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segmentos = 28
	var color_borde = Color("#8a6845")
	var color_pared = Color("#68492f")
	var color_fondo = Color("#382719")
	var centro = Vector3(0.0, -0.125, 0.0)
	for i in range(segmentos):
		var a0 = TAU * float(i) / float(segmentos)
		var a1 = TAU * float(i + 1) / float(segmentos)
		var exterior_a = Vector3(cos(a0) * 0.72, 0.0, sin(a0) * 0.55)
		var exterior_b = Vector3(cos(a1) * 0.72, 0.0, sin(a1) * 0.55)
		var medio_a = Vector3(cos(a0) * 0.49, -0.045, sin(a0) * 0.37)
		var medio_b = Vector3(cos(a1) * 0.49, -0.045, sin(a1) * 0.37)
		var interior_a = Vector3(cos(a0) * 0.22, -0.105, sin(a0) * 0.17)
		var interior_b = Vector3(cos(a1) * 0.22, -0.105, sin(a1) * 0.17)

		# Borde exterior y paredes inclinadas del pequeño hoyo.
		agregar_vertice_excavacion(st, exterior_a, color_borde)
		agregar_vertice_excavacion(st, medio_a, color_pared)
		agregar_vertice_excavacion(st, exterior_b, color_borde)
		agregar_vertice_excavacion(st, exterior_b, color_borde)
		agregar_vertice_excavacion(st, medio_a, color_pared)
		agregar_vertice_excavacion(st, medio_b, color_pared)

		# Fondo oscuro de tierra húmeda.
		agregar_vertice_excavacion(st, medio_a, color_pared)
		agregar_vertice_excavacion(st, interior_a, color_fondo)
		agregar_vertice_excavacion(st, medio_b, color_pared)
		agregar_vertice_excavacion(st, medio_b, color_pared)
		agregar_vertice_excavacion(st, interior_a, color_fondo)
		agregar_vertice_excavacion(st, interior_b, color_fondo)
		agregar_vertice_excavacion(st, interior_a, color_fondo)
		agregar_vertice_excavacion(st, centro, color_fondo)
		agregar_vertice_excavacion(st, interior_b, color_fondo)

	st.generate_normals()
	var malla = MeshInstance3D.new()
	malla.name = "Depresion_de_tierra"
	malla.mesh = st.commit()
	var material = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	malla.material_override = material
	excavacion.add_child(malla)

	# Tierra suelta alrededor del borde, evitando tapar el hueco central.
	for i in range(5):
		var angulo = TAU * float(i) / 5.0 + 0.18
		var terron = esfera(
			excavacion,
			Vector3(cos(angulo) * 0.72, 0.018, sin(angulo) * 0.54),
			Vector3(0.16, 0.075, 0.13),
			Color("#765538") if i % 2 == 0 else Color("#8a6845")
		)
		terron.rotation.y = angulo
	return excavacion


func excavar_suelo(posicion: Vector3, terreno: Node3D):
	if equipado != "Pala":
		mostrar_aviso("Equipá la Pala para remover la tierra.")
		return
	if terreno == null or not is_instance_valid(terreno):
		mostrar_aviso("No encontré tierra para excavar. Apuntá al suelo frente a vos.")
		return
	if ultimo_normal_objetivo.y < 0.55:
		mostrar_aviso("Apuntá a la superficie del suelo, no a una pared o roca.")
		return
	if esta_en_mar(posicion) or esta_en_lago_o_rio(posicion):
		mostrar_aviso("No podés excavar bajo el agua.")
		return
	if en_cueva:
		mostrar_aviso("En las minas usá el pico sobre las vetas de minerales.")
		return

	# Cada hoyo ocupa una celda pequeña: permite cavar varias veces cerca,
	# pero evita excavar repetidamente exactamente en el mismo sitio.
	var celda_x = floori(posicion.x / 1.55)
	var celda_z = floori(posicion.z / 1.55)
	var clave_celda = str(celda_x) + ":" + str(celda_z)
	if celdas_suelo_excavadas.has(clave_celda):
		mostrar_aviso("Acá ya removiste la tierra. Probá unos pasos más allá.")
		return

	celdas_suelo_excavadas[clave_celda] = true
	crear_hoyo_tierra(posicion)
	reproducir_sonido("sonido_excavar", -7.0)
	mostrar_aviso("Removiste la tierra. Para conseguir minerales, buscá vetas y depósitos en las minas.")
	actualizar_hud()


func recolectar():
	var ahora = Time.get_ticks_msec()
	if tiempo_golpe >= 0.0 or ahora - ultimo_golpe < 350:
		return

	# Primero validamos el objetivo y la herramienta. Todavía no empieza el golpe.
	var obj = objetivo()
	if obj == null:
		return
	if obj.has_meta("suelo_excavable"):
		excavar_suelo(ultimo_punto_objetivo, obj as Node3D)
		return
	if obj.has_meta("vendedor"):
		objetivo_venta = obj
		abrir_menu("Vendedor")
		return
	if not obj.has_meta("vida"):
		return

	if equipado == "Arco":
		if int(inventario.get("Flechas", 0)) <= 0:
			mostrar_aviso("No tenés flechas. Fabricá más en el menú H.")
			return
		inventario["Flechas"] -= 1
		actualizar_hud()

	var tipo = str(obj.get_meta("tipo", ""))
	var dano = int(danos.get(equipado, 2)) + fuerza
	if obj.has_meta("jefe"):
		dano = maxi(1, dano)

	# Validación de herramientas: un intento inválido no consume animación.
	if tipo == "arbol" and equipado.begins_with("Hacha"):
		dano += 8
	elif tipo == "tierra":
		if equipado != "Pala":
			mostrar_aviso("Necesitás fabricar y equipar una Pala para excavar")
			return
		dano += 12
	elif tipo == "mina":
		var mineral_objetivo = str(obj.get_meta("recurso", "Hierro"))
		if not equipado.begins_with("Pico"):
			mostrar_aviso("Necesitás un Pico para extraer minerales")
			return
		if mineral_objetivo == "Oro" and equipado == "Pico madera":
			mostrar_aviso("El oro es duro: necesitás un Pico de piedra o de hierro")
			return
		if mineral_objetivo in ["Obsidiana", "Cristal lunar", "Esencia arcana"] and equipado != "Pico hierro":
			mostrar_aviso("Este mineral profundo solo se extrae con un Pico de hierro")
			return
		dano += 12
	elif tipo == "roca":
		if not equipado.begins_with("Pico") and equipado != "Piedra":
			mostrar_aviso("Para romper rocas necesitás una piedra o un pico")
			return
		if equipado.begins_with("Pico"):
			dano += 8
	elif tipo == "arbusto":
		dano += 1

	if not (obj is Node3D):
		return

	# V221: guarda el objetivo y el daño; ambos se aplican exactamente en el
	# fotograma de contacto de la animación, no al empezar el clic.
	_golpe_capturar_pose_base_v221()
	golpe_objetivo_pendiente_v221 = obj as Node3D
	golpe_tipo_pendiente_v221 = tipo
	golpe_dano_pendiente_v221 = dano
	golpe_resuelto_v221 = false
	ultimo_golpe = ahora
	tiempo_golpe = 0.0
	balanceo_golpe = 0.0
	posicion_impacto_pendiente = (obj as Node3D).global_position + Vector3(0.0, 0.65, 0.0)
	tipo_impacto_pendiente = tipo
	impacto_visual_pendiente = true
	print("ECLIPSE V221: golpe iniciado | objetivo=", obj.name, " | daño pendiente=", dano)


func _resolver_golpe_pendiente_v221() -> void:
	if golpe_resuelto_v221:
		return
	golpe_resuelto_v221 = true
	var obj = golpe_objetivo_pendiente_v221
	var tipo = golpe_tipo_pendiente_v221
	var dano = golpe_dano_pendiente_v221
	golpe_objetivo_pendiente_v221 = null
	if obj == null or not is_instance_valid(obj):
		impacto_visual_pendiente = false
		print("ECLIPSE V221: el objetivo ya no existe al llegar el impacto.")
		return

	# Sonido, daño, reacción y efecto se resuelven juntos en el fotograma de contacto.
	if tipo == "arbol":
		reproducir_sonido("sonido_madera", -8.0)
	elif tipo in ["roca", "mina"]:
		reproducir_sonido("sonido_piedra", -9.0)
	elif tipo == "arbusto":
		reproducir_sonido("sonido_arbusto", -13.0)
	else:
		reproducir_sonido("sonido_golpe", -12.0)

	print("ECLIPSE V222: IMPACTO aplicado | objetivo=", obj.name, " | daño=", dano)
	var hp = maxi(0, int(obj.get_meta("vida")) - dano)
	obj.set_meta("vida", hp)
	# Los animales tranquilos solo huyen cuando reciben un golpe, no cuando el jugador se acerca.
	if obj.has_meta("animal") and hp > 0:
		var direccion_escape: Vector3 = obj.global_position - jugador.global_position
		direccion_escape.y = 0.0
		if direccion_escape.length_squared() < 0.01:
			direccion_escape = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		obj.set_meta("rumbo", direccion_escape.normalized())
		# La vaca empieza a mirar hacia la salida desde el mismo instante del golpe.
		if str(obj.get_meta("tipo_animal", "")) == "Vaca":
			obj.set_meta("direccion_suave_v56", direccion_escape.normalized())
		obj.set_meta("huir_restante", 3.5)
		if obj is CharacterBody3D:
			var cuerpo_fauna_v117 = obj as CharacterBody3D
			cuerpo_fauna_v117.set_meta("impulso_empuje_v117", direccion_escape.normalized() * 4.2 + Vector3.UP * 1.25)
	# Reacción corta del recurso al impacto para que el golpe tenga respuesta inmediata.
	if hp > 0:
		var giro_original = obj.rotation.y
		var sacudida = create_tween()
		sacudida.tween_property(obj, "rotation:y", giro_original + 0.055, 0.055)
		sacudida.tween_property(obj, "rotation:y", giro_original - 0.035, 0.07)
		sacudida.tween_property(obj, "rotation:y", giro_original, 0.06)
		mostrar_aviso("Le queda " + str(hp) + " / " + str(obj.get_meta("vida_max")) + " de resistencia")
		return

	# Los materiales se entregan una sola vez, cuando el objeto se destruye.
	if obj.has_meta("dragon"):
		var nombre_dragon = str(obj.get_meta("nombre_dragon", "Dragon"))
		dragones.erase(obj)
		obj.queue_free()
		inventario["Carne"] = int(inventario.get("Carne", 0)) + 4
		inventario["Cuero"] = int(inventario.get("Cuero", 0)) + 3
		if nombre_dragon == "Dragon ancestral":
			inventario["Cristal dracónico"] = int(inventario.get("Cristal dracónico", 0)) + 2
		monedas += 35 if nombre_dragon != "Dragon ancestral" else 100
		ganar_xp(45)
		mostrar_aviso("%s derrotado: obtuviste materiales y monedas" % nombre_dragon)
		actualizar_hud()
		return
	if obj.has_meta("animal"):
		var especie = str(obj.get_meta("tipo_animal", "Ciervo"))
		var carne_obtenida = 5 if especie == "Vaca" else (4 if especie in ["Oso", "Alce", "Cocodrilo", "Yeti", "Dinosaurio", "Toro", "Caballo", "Burro"] else (2 if especie in ["Ciervo", "Conejo", "Buho", "Ave", "Gallina", "Rana", "Gato"] else 3))
		# V134: la carne cae físicamente en el suelo y se recoge al acercarse.
		crear_drops("Carne", carne_obtenida, obj.global_position + Vector3(0, 0.18, 0))
		inventario["Cuero"] = int(inventario.get("Cuero", 0)) + (2 if especie in ["Oso", "Vaca", "Alce", "Toro", "Yeti", "Dinosaurio", "Caballo", "Burro"] else (1 if especie not in ["Conejo", "Buho", "Ave", "Gallina", "Rana", "Gato"] else 0))
		if especie in ["Ave", "Buho", "Gallina"]:
			inventario["Plumas"] = int(inventario.get("Plumas", 0)) + 3
		animales.erase(obj)
		obj.queue_free()
		ganar_xp(10)
		mostrar_aviso("Caza: %s | soltó %d trozos de carne. Acercate para recogerlos." % [especie, carne_obtenida])
		actualizar_hud()
		return
	if obj.has_meta("enemigo"):
		if obj.has_meta("mago"):
			var posicion_drop_mago_v199 = obj.global_position
			var indice_mago_derrotado_v202 = int(obj.get_meta("indice_mago_v202", -1))
			if indice_mago_derrotado_v202 >= 0:
				respawn_magos_v202[str(indice_mago_derrotado_v202)] = 5400.0
			inventario["Esencia arcana"] = int(inventario.get("Esencia arcana", 0)) + 3
			inventario["Cristal lunar"] = int(inventario.get("Cristal lunar", 0)) + 1
			monedas += int(obj.get_meta("recompensa", 55))
			magos.erase(obj)
			enemigos.erase(obj)
			obj.queue_free()
			ganar_xp(40)
			var solto_baculo_v199 = _intentar_soltar_baculo_arcano_v199(posicion_drop_mago_v199, float(obj.get_meta("probabilidad_baculo_v284", 0.10)))
			mostrar_aviso("¡Guardián arcano derrotado! +3 esencia, +1 cristal lunar" + (" | ¡Báculo arcano soltado!" if solto_baculo_v199 else ""))
			actualizar_hud()
			return
		var es_jefe = bool(obj.get_meta("jefe", false))
		var es_guardian_mina = bool(obj.get_meta("guardian_mina", false))
		var es_hechicero_nocturno_v199 = str(obj.get_meta("enemigo_noche_tipo_v187", "")) == "volador_magico"
		var posicion_drop_enemigo_v199 = obj.global_position
		var indice_castillo_caido_v202 = int(obj.get_meta("indice_castillo_v139", -1))
		var solto_semilla_fuego_v202 = false
		if es_jefe and indice_castillo_caido_v202 >= 0:
			respawn_castillos_v202[str(indice_castillo_caido_v202)] = 1800.0
			if randf() < 0.20:
				crear_drop("Semilla de dragón de fuego", posicion_drop_enemigo_v199 + Vector3(0.0, 0.35, 0.0))
				solto_semilla_fuego_v202 = true
		var premio = int(obj.get_meta("recompensa", 10 + noches * 2))
		monedas += premio
		if es_guardian_mina:
			inventario["Obsidiana"] = int(inventario.get("Obsidiana", 0)) + 4
			inventario["Cristal lunar"] = int(inventario.get("Cristal lunar", 0)) + 1
		enemigos.erase(obj)
		obj.queue_free()
		ganar_xp(60 if es_jefe else 10)
		if es_jefe:
			inventario["Hierro"] = int(inventario.get("Hierro", 0)) + 8
			if not herramientas.has("Espada del guardián"):
				herramientas.append("Espada del guardián")

			# Botín especial distinto para cada una de las cuatro fortalezas nuevas.
			var botin_especial_jefe_v210 = ""
			match indice_castillo_caido_v202:
				1: # Isla del Bosque
					inventario["Oro"] = int(inventario.get("Oro", 0)) + 6
					inventario["Obsidiana"] = int(inventario.get("Obsidiana", 0)) + 2
					botin_especial_jefe_v210 = " +6 oro y +2 obsidiana"
				2: # Isla Rocosa
					inventario["Obsidiana"] = int(inventario.get("Obsidiana", 0)) + 5
					inventario["Cristal lunar"] = int(inventario.get("Cristal lunar", 0)) + 2
					botin_especial_jefe_v210 = " +5 obsidiana y +2 cristal lunar"
				4: # Isla Boreal
					inventario["Cristal dracónico"] = int(inventario.get("Cristal dracónico", 0)) + 2
					inventario["Esencia arcana"] = int(inventario.get("Esencia arcana", 0)) + 3
					botin_especial_jefe_v210 = " +2 cristal dracónico y +3 esencia arcana"
				5: # Isla Tropical
					inventario["Cristal lunar"] = int(inventario.get("Cristal lunar", 0)) + 4
					inventario["Oro"] = int(inventario.get("Oro", 0)) + 4
					botin_especial_jefe_v210 = " +4 cristal lunar y +4 oro"

			var aviso_semilla_v202 = " | ¡Soltó la semilla del dragón de fuego!" if solto_semilla_fuego_v202 else ""
			mostrar_aviso("¡JEFE DERROTADO! +%d monedas.%s%s. Reaparece en 30 minutos." % [premio, botin_especial_jefe_v210, aviso_semilla_v202])
		elif es_guardian_mina:
			ganar_xp(35)
			mostrar_aviso("Guardián de la mina derrotado: +4 obsidiana y +1 cristal lunar")
		elif es_hechicero_nocturno_v199:
			var solto_baculo_nocturno_v199 = _intentar_soltar_baculo_arcano_v199(posicion_drop_enemigo_v199)
			mostrar_aviso("Hechicero derrotado: ganaste monedas" + (" | ¡Soltó su Báculo arcano!" if solto_baculo_nocturno_v199 else ""))
		else:
			mostrar_aviso("Enemigo derrotado: ganaste monedas")
		actualizar_hud()
		return

	var recurso_texto = str(obj.get_meta("recurso", "recurso"))
	var cantidad_drop = int(obj.get_meta("cantidad", 1))
	crear_drops(recurso_texto, cantidad_drop, obj.global_position + Vector3(0, 0.12, 0))

	if tipo == "arbol":
		reproducir_sonido("sonido_arbol_caida", -5.0)
		var caida = obj.create_tween()
		caida.tween_property(obj, "rotation:z", 1.3, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		caida.tween_callback(obj.queue_free)
		ganar_xp(5)
		mostrar_aviso("¡Árbol derribado! Acercate para recoger la madera")
	else:
		obj.queue_free()
		ganar_xp(5)
		mostrar_aviso(recurso_texto + " soltado. Acercate para recogerlo")


func usar_consumible(nombre: String):
	if int(inventario.get(nombre, 0)) <= 0:
		return

	match nombre:
		"Carne":
			hambre = minf(100.0, hambre + 15.0)
		"Carne cocida":
			hambre = minf(100.0, hambre + 40.0)
		"Bayas":
			hambre = minf(100.0, hambre + 15.0)
		"Pescado":
			hambre = minf(100.0, hambre + 25.0)
		"Agua":
			sed = minf(100.0, sed + 45.0)
		"Poción curativa":
			if vida >= vida_max - 0.5:
				mostrar_aviso("Ya tenés la vida completa.")
				return
			vida = minf(vida_max, vida + 35.0)
		_:
			return

	inventario[nombre] -= 1
	cerrar_menu()
	actualizar_hud()
	mostrar_aviso("Usaste " + nombre)


func cocinar_carne():
	if not is_instance_valid(objetivo_fogata):
		cerrar_menu()
		mostrar_aviso("Acercate a una fogata")
		return
	if int(inventario.get("Carne", 0)) <= 0:
		mostrar_aviso("No tenés carne cruda")
		return

	inventario["Carne"] -= 1
	inventario["Carne cocida"] = int(inventario.get("Carne cocida", 0)) + 1
	ganar_xp(2)
	cerrar_menu()
	mostrar_aviso("Cocinaste 1 carne")


func cocinar_carne_en_horno_v231() -> void:
	if not is_instance_valid(objetivo_horno_v231):
		cerrar_menu()
		mostrar_aviso("Acercate a un horno para cocinar.")
		return
	if int(inventario.get("Carne", 0)) <= 0:
		mostrar_aviso("No tenés carne cruda.")
		return
	if int(inventario.get("Madera", 0)) <= 0:
		mostrar_aviso("Necesitás 1 madera para usar como combustible.")
		return

	inventario["Carne"] = int(inventario.get("Carne", 0)) - 1
	inventario["Madera"] = int(inventario.get("Madera", 0)) - 1
	inventario["Carne cocida"] = int(inventario.get("Carne cocida", 0)) + 1
	ganar_xp(2)
	actualizar_hud()
	mostrar_aviso("Cocinaste 1 carne. Se consumió 1 madera como combustible.")
	# Reconstruir el panel para actualizar las cantidades y el estado del botón sin cerrarlo.
	menu = "__refrescando_horno_v231"
	abrir_menu("Horno")


func _animar_horno_v231(raiz_horno: Node3D, abrir: bool) -> void:
	if raiz_horno == null or not is_instance_valid(raiz_horno):
		return
	var animadores_horno_v231 = raiz_horno.find_children("*", "AnimationPlayer", true, false)
	for animador_variant_v231 in animadores_horno_v231:
		var animador_horno_v231 = animador_variant_v231 as AnimationPlayer
		if animador_horno_v231 == null:
			continue
		for nombre_clip_variant_v231 in animador_horno_v231.get_animation_list():
			var nombre_clip_v231 = str(nombre_clip_variant_v231).to_lower()
			if abrir and "open" in nombre_clip_v231:
				animador_horno_v231.play(str(nombre_clip_variant_v231))
				return
			if not abrir and "close" in nombre_clip_v231:
				animador_horno_v231.play(str(nombre_clip_variant_v231))
				return


func interactuar():
	if barco_montado:
		desmontar_barco()
		return

	var obj = objetivo()
	if obj == null:
		return

	if obj.has_meta("barco"):
		montar_barco(obj as StaticBody3D)
	elif obj.has_meta("cueva_entrada"):
		entrar_cueva()
	elif obj.has_meta("salida_cueva"):
		salir_cueva()
	elif obj.has_meta("escalera_mina"):
		ir_nivel_mina(int(obj.get_meta("destino_mina", 1)))
	elif obj.has_meta("puerta_secreta_mina"):
		abrir_secreto_mina(obj)
	elif obj.has_meta("mesa_carpinteria"):
		abrir_menu("Carpintería")
	elif obj.has_meta("mesa_construccion"):
		abrir_menu("Construcción")
	elif obj.has_meta("yunque"):
		abrir_menu("Yunque")
	elif obj.has_meta("piedrita"):
		inventario["Piedra"] += 1
		if not herramientas.has("Piedra"):
			herramientas.append("Piedra")
		equipar("Piedra")
		obj.queue_free()
		mostrar_aviso("Recogiste una piedra")
	elif obj.has_meta("vendedor"):
		objetivo_venta = obj
		abrir_menu("Vendedor")
	elif obj.has_meta("fuente_agua"):
		var agua_actual_v186 = int(inventario.get("Agua", 0))
		var agua_restante_v186 = int(obj.get_meta("agua_restante_v186", 0))
		if agua_actual_v186 >= CAPACIDAD_AGUA_V186:
			mostrar_aviso("La cantimplora está llena (%d/%d)." % [agua_actual_v186, CAPACIDAD_AGUA_V186])
		elif agua_restante_v186 <= 0:
			mostrar_aviso("Este pozo se quedó sin agua. Buscá otra fuente.")
		else:
			inventario["Agua"] = agua_actual_v186 + 1
			agua_restante_v186 -= 1
			obj.set_meta("agua_restante_v186", agua_restante_v186)
			var agua_visual_v186 = obj.get_meta("visual_agua_v186", null) as Node3D
			if agua_visual_v186 != null and is_instance_valid(agua_visual_v186):
				var proporcion_agua_v186 = float(agua_restante_v186) / float(RESERVA_POZO_AGUA_V186)
				agua_visual_v186.position.y = lerpf(0.13, 0.285, proporcion_agua_v186)
				agua_visual_v186.scale.y = lerpf(0.22, 1.0, proporcion_agua_v186)
				agua_visual_v186.visible = agua_restante_v186 > 0
			var cartel_agua_v186 = obj.get_meta("cartel_agua_v186", null) as Label3D
			if cartel_agua_v186 != null and is_instance_valid(cartel_agua_v186):
				cartel_agua_v186.text = "AGUA %d/%d" % [agua_restante_v186, RESERVA_POZO_AGUA_V186] if agua_restante_v186 > 0 else "POZO SECO"
			mostrar_aviso("Recogiste 1 de agua | Pozo: %d/%d | Cantimplora: %d/%d" % [agua_restante_v186, RESERVA_POZO_AGUA_V186, inventario["Agua"], CAPACIDAD_AGUA_V186])
			actualizar_hud()
	elif obj.has_meta("fogata"):
		objetivo_fogata = obj
		abrir_menu("Fogata")
	elif obj.has_meta("horno_cocina_v231"):
		objetivo_horno_v231 = obj
		_animar_horno_v231(obj, true)
		abrir_menu("Horno")
	elif obj.has_meta("altar_vinculo_v169"):
		activar_altar_vinculo_v169(obj as Node3D)
	elif obj.has_meta("cama"):
		dormir()
	elif obj.has_meta("cofre"):
		abrir_cofre(obj)
	elif obj.has_meta("dragon"):
		domesticar_o_montar_dragon(obj)

	elif obj.has_meta("puerta_porton_v141"):
		var porton_abierto = bool(obj.get_meta("abierta", false))
		obj.set_meta("abierta", not porton_abierto)
		var destino_porton: Vector3 = obj.get_meta("posicion_cerrada_v141") if porton_abierto else obj.get_meta("posicion_abierta_v141")
		var tween_porton = create_tween()
		tween_porton.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween_porton.tween_property(obj, "position", destino_porton, 0.9)
		mostrar_aviso("Rastrillo bajado" if porton_abierto else "Rastrillo levantado")
	elif obj.has_meta("puerta"):
		var grupo_puertas = str(obj.get_meta("grupo_puerta_v141", ""))
		var abrir_puertas = not bool(obj.get_meta("abierta", false))
		if obj.has_meta("puerta_visual_id_v190"):
			obj.set_meta("abierta", abrir_puertas)
			var puerta_visual_v190 = instance_from_id(int(obj.get_meta("puerta_visual_id_v190", 0))) as Node3D
			if is_instance_valid(puerta_visual_v190):
				var angulo_cerrado_v190 = float(obj.get_meta("rotacion_cerrada_v141", 0.0))
				var angulo_abierto_v190 = float(obj.get_meta("rotacion_abierta_v141", PI * 0.5))
				var tween_puerta_v190 = create_tween()
				tween_puerta_v190.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tween_puerta_v190.tween_property(puerta_visual_v190, "rotation:y", angulo_abierto_v190 if abrir_puertas else angulo_cerrado_v190, 0.75)
			else:
				push_warning("ECLIPSE V190: no se encontró el pivote visual de la puerta.")
		else:
			var puertas_a_mover: Array = [obj]
			if grupo_puertas != "":
				puertas_a_mover = get_tree().get_nodes_in_group(grupo_puertas)
			for puerta_actual in puertas_a_mover:
				if not (puerta_actual is Node3D):
					continue
				puerta_actual.set_meta("abierta", abrir_puertas)
				var angulo_cerrado = float(puerta_actual.get_meta("rotacion_cerrada_v141", 0.0))
				var angulo_abierto = float(puerta_actual.get_meta("rotacion_abierta_v141", 1.57))
				var tween_puerta = create_tween()
				tween_puerta.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tween_puerta.tween_property(puerta_actual, "rotation:y", angulo_abierto if abrir_puertas else angulo_cerrado, 0.75)
		if abrir_puertas and grupo_puertas.begins_with("puertas_castillo_principal_v142_"):
			_despertar_jefe_castillo_v142(int(obj.get_meta("indice_castillo_v142", -1)))
		mostrar_aviso("Puertas abiertas" if abrir_puertas else "Puertas cerradas")


func abrir_cofre(cofre: Node3D):
	if not is_instance_valid(cofre):
		return
	cofre_actual = cofre
	if not bool(cofre.get_meta("abierto", false)):
		cofre.set_meta("abierto", true)
		var tapa_id = int(cofre.get_meta("tapa_cofre", 0))
		var tapa = instance_from_id(tapa_id) as Node3D if tapa_id != 0 else null
		if is_instance_valid(tapa):
			var tween = create_tween()
			tween.tween_property(tapa, "rotation:x", -1.35, 0.35).set_trans(Tween.TRANS_BACK)
		else:
			var animadores_cofre_v145: Array[AnimationPlayer] = []
			recopilar_animadores_fauna_v123(cofre, animadores_cofre_v145)
			for animador_cofre_v145 in animadores_cofre_v145:
				for clip_cofre_v145 in animador_cofre_v145.get_animation_list():
					var nombre_clip_cofre_v145 = str(clip_cofre_v145).to_lower()
					if "open" in nombre_clip_cofre_v145 or "chest" in nombre_clip_cofre_v145:
						animador_cofre_v145.play(str(clip_cofre_v145))
						break
	abrir_menu("Cofre")


func retirar_botin(recurso: String):
	if not is_instance_valid(cofre_actual):
		cerrar_menu()
		return
	var botin: Dictionary = cofre_actual.get_meta("botin", {})
	var cantidad = int(botin.get(recurso, 0))
	if cantidad <= 0:
		return
	if recurso == "Monedas":
		monedas += cantidad
	else:
		inventario[recurso] = int(inventario.get(recurso, 0)) + cantidad
	botin.erase(recurso)
	cofre_actual.set_meta("botin", botin)
	ganar_xp(2)
	mostrar_aviso("Retiraste %s x%d" % [recurso, cantidad])
	cerrar_menu()
	abrir_menu("Cofre")
	actualizar_hud()


func dormir():
	if cansancio > 85.0 and not noche:
		mostrar_aviso("Todavía no necesitás dormir")
		return
	cansancio = 100.0
	vida = minf(vida_max, vida + 20.0)
	hambre = maxf(0.0, hambre - 8.0)
	sed = maxf(0.0, sed - 10.0)
	tiempo = 0.0
	noche = false
	for enemigo in enemigos:
		if is_instance_valid(enemigo):
			enemigo.queue_free()
	enemigos.clear()
	mostrar_aviso("Descansaste. Amaneció y recuperaste energía.")
	actualizar_hud()


func crear_personaje_vendedor_v53(padre: Node3D, ropa: Color, posicion: Vector3 = Vector3.ZERO):
	# V154: priorizar un GLB medieval de mercader; conservar los modelos previos como respaldo.
	var contenedor = Node3D.new()
	contenedor.position = posicion
	padre.add_child(contenedor)
	var ruta_mercader_v153 = _resolver_glb_aldea_v153(["merchant.glb", "merchant-f.glb", "merchant-female.glb"])
	if not ruta_mercader_v153.is_empty():
		if _poner_glb_visual_v144(contenedor, ruta_mercader_v153, "Mercader_GLb_V153", Vector3.ZERO, Vector3(1.1, 1.9, 1.1), 0.0) != null:
			return
	if poner_modelo_v55(contenedor, "Adventurer.glb", Vector3(1.1, 1.9, 1.1)):
		return
	contenedor.queue_free()
	# Comerciante humano completo: ropa por capas, rostro, manos, botas y accesorios.
	var persona = Node3D.new()
	persona.name = "NPC_Mercader"
	persona.position = posicion
	padre.add_child(persona)
	var piel = Color("#c99772")
	var sombra_piel = Color("#9c6e55")
	var pantalon = Color("#3d4650")
	var cuero = Color("#68442f")
	var metal = Color("#c39b56")
	# Piernas separadas y botas.
	for lado in [-1.0, 1.0]:
		crear_rama_visual(persona, Vector3(lado * 0.17, 0.82, 0.01), Vector3(lado * 0.18, 0.27, 0.02), 0.105, pantalon)
		esfera(persona, Vector3(lado * 0.18, 0.14, -0.07), Vector3(0.17, 0.13, 0.29), cuero)
	# Túnica, cuello y chaleco/apron frontal.
	crear_cilindro_visual(persona, Vector3(0, 1.08, 0.015), 0.28, 0.39, 0.82, ropa, 16)
	esfera(persona, Vector3(0, 1.39, 0.015), Vector3(0.43, 0.22, 0.38), ropa)
	caja(persona, Vector3(0.43, 0.52, 0.055), Vector3(0, 1.04, -0.205), cuero)
	caja(persona, Vector3(0.48, 0.075, 0.075), Vector3(0, 0.77, -0.22), metal)
	caja(persona, Vector3(0.09, 0.09, 0.025), Vector3(0, 0.77, -0.265), Color("#60452f"))
	# Brazos doblados hacia el mostrador y manos visibles.
	for lado in [-1.0, 1.0]:
		crear_rama_visual(persona, Vector3(lado * 0.31, 1.34, 0.0), Vector3(lado * 0.43, 1.05, -0.13), 0.105, ropa.darkened(0.06))
		crear_rama_visual(persona, Vector3(lado * 0.43, 1.05, -0.13), Vector3(lado * 0.34, 0.91, -0.28), 0.075, piel)
		esfera(persona, Vector3(lado * 0.34, 0.90, -0.29), Vector3(0.105, 0.09, 0.105), piel)
	# Cuello y cabeza proporcionada.
	crear_cilindro_visual(persona, Vector3(0, 1.48, 0), 0.10, 0.12, 0.20, piel, 12)
	esfera(persona, Vector3(0, 1.75, -0.015), Vector3(0.30, 0.36, 0.29), piel)
	# Orejas, nariz, ojos y cejas mirando hacia el frente (-Z).
	for lado in [-1.0, 1.0]:
		esfera(persona, Vector3(lado * 0.29, 1.75, -0.025), Vector3(0.075, 0.11, 0.075), piel)
		esfera(persona, Vector3(lado * 0.105, 1.79, -0.265), Vector3(0.035, 0.045, 0.025), Color("#f0e7d2"))
		esfera(persona, Vector3(lado * 0.105, 1.79, -0.286), Vector3(0.018, 0.025, 0.014), Color("#292321"))
		crear_rama_visual(persona, Vector3(lado * 0.06, 1.86, -0.27), Vector3(lado * 0.16, 1.87, -0.25), 0.025, cuero)
	esfera(persona, Vector3(0, 1.71, -0.30), Vector3(0.055, 0.065, 0.06), piel)
	esfera(persona, Vector3(0, 1.55, -0.255), Vector3(0.20, 0.12, 0.09), sombra_piel)
	# Pelo, barba corta y gorro de viajero.
	esfera(persona, Vector3(0, 1.96, 0.015), Vector3(0.31, 0.14, 0.30), cuero.darkened(0.18))
	crear_cilindro_visual(persona, Vector3(0, 2.00, 0), 0.16, 0.30, 0.13, metal, 14)
	caja(persona, Vector3(0.48, 0.045, 0.34), Vector3(0, 1.93, -0.01), cuero)
	# Costuras y bolsillos para que la ropa se lea como tela y cuero.
	crear_rama_visual(persona, Vector3(-0.15, 1.25, -0.22), Vector3(0.15, 1.25, -0.22), 0.018, metal)
	caja(persona, Vector3(0.15, 0.16, 0.04), Vector3(0.19, 1.03, -0.25), cuero.darkened(0.10))
	return persona


func crear_puesto_comerciante_v53(padre: Node3D, color_toldo: Color, texto: String):
	# Puesto con mostrador, estructura de madera, toldo y mercadería visible.
	var madera = Color("#68472f")
	var tabla = Color("#91643c")
	caja(padre, Vector3(3.25, 0.18, 1.18), Vector3(0, 0.92, -0.25), tabla, true)
	for x in [-1.42, 1.42]:
		for z in [-0.68, 0.18]:
			caja(padre, Vector3(0.13, 0.95, 0.13), Vector3(x, 0.47, z), madera)
		crear_rama_visual(padre, Vector3(x, 1.82, 0.15), Vector3(x, 2.65, -0.28), 0.075, madera)
	caja(padre, Vector3(3.35, 0.16, 2.05), Vector3(0, 2.67, -0.08), color_toldo, false)
	# Caseta trasera: pared, estantes laterales y tejado pequeño a dos aguas.
	caja(padre, Vector3(3.25, 2.1, 0.16), Vector3(0, 1.10, 1.30), Color("#62452f"))
	for x in [-1.58, 1.58]:
		caja(padre, Vector3(0.16, 2.45, 1.55), Vector3(x, 1.23, 0.73), Color("#76543a"))
		caja(padre, Vector3(0.18, 2.8, 0.18), Vector3(x, 1.4, 1.35), Color("#4c3527"))
	var techo_caseta_izq = caja(padre, Vector3(2.15, 0.16, 2.6), Vector3(-0.83, 2.95, 0.73), Color("#59402e"))
	techo_caseta_izq.rotation.z = 0.42
	var techo_caseta_der = caja(padre, Vector3(2.15, 0.16, 2.6), Vector3(0.83, 2.95, 0.73), Color("#59402e"))
	techo_caseta_der.rotation.z = -0.42
	caja(padre, Vector3(0.18, 0.18, 2.75), Vector3(0, 3.38, 0.73), Color("#8e6743"))
	caja(padre, Vector3(2.75, 0.12, 0.10), Vector3(0, 1.55, 1.19), Color("#a57a4c"))
	caja(padre, Vector3(2.60, 0.10, 0.10), Vector3(0, 1.98, 1.19), Color("#a57a4c"))
	caja(padre, Vector3(3.35, 0.16, 0.15), Vector3(0, 2.55, -1.03), color_toldo.darkened(0.16))
	for i in range(5):
		var x = -1.25 + float(i) * 0.625
		caja(padre, Vector3(0.54, 0.17, 0.045), Vector3(x, 2.50, -1.12), Color("#e6d6b2") if i % 2 == 0 else color_toldo)
	# Cartel de madera legible, sin depender solo del texto flotante.
	caja(padre, Vector3(1.85, 0.48, 0.12), Vector3(0, 3.04, -1.10), madera)
	var letrero = Label3D.new()
	letrero.text = texto
	letrero.font_size = 30
	letrero.position = Vector3(0, 3.04, -1.18)
	letrero.modulate = Color("#f0d9a8")
	letrero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	padre.add_child(letrero)
	# Cajones, frascos, frutas y una balanza sobre el mostrador.
	caja(padre, Vector3(0.50, 0.42, 0.40), Vector3(-0.98, 1.20, -0.31), Color("#765033"))
	caja(padre, Vector3(0.45, 0.36, 0.36), Vector3(0.95, 1.17, -0.34), Color("#a47747"))
	for i in range(3):
		var frasco = MeshInstance3D.new()
		var vidrio = CylinderMesh.new()
		vidrio.top_radius = 0.07
		vidrio.bottom_radius = 0.09
		vidrio.height = 0.25
		vidrio.radial_segments = 12
		frasco.mesh = vidrio
		var mat_frasco = StandardMaterial3D.new()
		mat_frasco.albedo_color = [Color("#7ba6a1"), Color("#bd8e58"), Color("#8296bd")][i]
		mat_frasco.roughness = 0.28
		mat_frasco.metallic = 0.05
		frasco.material_override = mat_frasco
		padre.add_child(frasco)
		frasco.position = Vector3(-0.30 + float(i) * 0.28, 1.17, -0.37)
		crear_cilindro_visual(padre, Vector3(-0.30 + float(i) * 0.28, 1.32, -0.37), 0.035, 0.035, 0.07, Color("#bda16e"), 10)
	# Barril y saco lateral.
	crear_cilindro_visual(padre, Vector3(1.95, 0.48, 0.25), 0.30, 0.34, 0.90, madera, 14)
	for y in [0.22, 0.48, 0.74]:
		crear_rama_visual(padre, Vector3(1.95, y, -0.06), Vector3(1.95, y, 0.56), 0.018, Color("#c49a62"))
	esfera(padre, Vector3(-1.95, 0.38, 0.23), Vector3(0.39, 0.48, 0.38), Color("#a88b64"))
	return null


func crear_vendedor(pos: Vector3, padre: Node3D = null):
	# V158: puesto abierto e independiente; no queda oculto dentro de un edificio.
	var vendedor = StaticBody3D.new()
	vendedor.name = "Maestro_Mejoras_Aldea_V158"
	vendedor.position = pos
	vendedor.set_meta("vendedor", true)
	vendedor.set_meta("vendedor_mejoras_v155", true)
	vendedor.set_meta("vendedor_mejoras_v158", true)
	vendedor.collision_layer = 1
	vendedor.collision_mask = 1
	if padre == null:
		add_child(vendedor)
	else:
		padre.add_child(vendedor)

	# Única colisión del puesto: apunta al comerciante para que el raycast
	# devuelva este StaticBody3D y abra el menú correcto.
	var col_interaccion = CollisionShape3D.new()
	col_interaccion.name = "Interaccion_Maestro_Mejoras_V158"
	var forma_interaccion = CapsuleShape3D.new()
	forma_interaccion.radius = 0.62
	forma_interaccion.height = 2.15
	col_interaccion.shape = forma_interaccion
	col_interaccion.position = Vector3(0, 1.08, -0.72)
	vendedor.add_child(col_interaccion)

	# Mostrador abierto, postes y techo de madera. Las piezas visuales
	# no llevan colisión para no bloquear el rayo de interacción.
	var madera_oscura = Color("#50382b")
	var madera_clara = Color("#93683f")
	var tela = Color("#873b32")
	caja(vendedor, Vector3(3.9, 0.20, 1.05), Vector3(0, 0.98, 0.88), madera_clara, false)
	caja(vendedor, Vector3(3.58, 0.58, 0.14), Vector3(0, 0.62, 1.37), madera_oscura, false)
	caja(vendedor, Vector3(3.72, 0.12, 0.12), Vector3(0, 1.12, 1.45), Color("#c7a06a"), false)
	for x in [-1.72, 1.72]:
		for z in [-0.18, 1.03]:
			caja(vendedor, Vector3(0.14, 2.35, 0.14), Vector3(x, 1.18, z), madera_oscura, false)
	caja(vendedor, Vector3(4.12, 0.18, 2.30), Vector3(0, 2.42, 0.43), madera_oscura, false)
	caja(vendedor, Vector3(4.02, 0.12, 1.92), Vector3(0, 2.55, 0.43), tela, false)
	for franja in range(8):
		var x_franja = -1.72 + float(franja) * 0.49
		var color_franja = Color("#ead8b8") if franja % 2 == 0 else Color("#873b32")
		caja(vendedor, Vector3(0.24, 0.045, 1.84), Vector3(x_franja, 2.625, 0.43), color_franja, false)
	caja(vendedor, Vector3(3.95, 0.32, 0.14), Vector3(0, 2.34, 1.49), madera_clara, false)
	caja(vendedor, Vector3(0.52, 0.42, 0.08), Vector3(-1.42, 2.34, 1.58), Color("#c59b58"), false)
	caja(vendedor, Vector3(0.52, 0.42, 0.08), Vector3(1.42, 2.34, 1.58), Color("#c59b58"), false)

	# El personaje auxiliar ya incluye respaldo procedural si falta el GLB.
	crear_personaje_vendedor_v53(vendedor, Color("#70483a"), Vector3(0, 0, -0.96))

	var cartel = Label3D.new()
	cartel.name = "Cartel_Mejoras_Armas_V158"
	cartel.text = "MEJORAS DE ARMAS"
	cartel.font_size = 28
	cartel.position = Vector3(0, 2.95, 1.58)
	cartel.modulate = Color("#f4d7a0")
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	vendedor.add_child(cartel)

	vendedores.append(vendedor)
	objetos_mapa.append(vendedor.global_position)
	print("ECLIPSE V158: maestro de mejoras visible e interactuable | posición=", vendedor.global_position)





# V154.5: índice recursivo de decoración GLB. Tolera nombres distintos del pack.
func _indexar_glb_decoracion_aldea_v154(ruta: String, salida: Array) -> void:
	var directorio = DirAccess.open(ruta)
	if directorio == null:
		return
	directorio.list_dir_begin()
	var nombre = directorio.get_next()
	while nombre != "":
		if nombre != "." and nombre != ".." and not nombre.begins_with("."):
			if directorio.current_is_dir():
				_indexar_glb_decoracion_aldea_v154(ruta.path_join(nombre), salida)
			elif nombre.get_extension().to_lower() in ["glb", "gltf"]:
				salida.append(ruta.path_join(nombre))
		nombre = directorio.get_next()
	directorio.list_dir_end()


func _buscar_glb_decoracion_aldea_v154(alias: Array) -> String:
	if not indice_glb_decoracion_aldea_v154_listo:
		_indexar_glb_decoracion_aldea_v154("res://assets/models/aldeas", indice_glb_decoracion_aldea_v154)
		indice_glb_decoracion_aldea_v154.sort()
		indice_glb_decoracion_aldea_v154_listo = true
		print("ECLIPSE V154.5: GLB de decoración de aldeas encontrados: ", indice_glb_decoracion_aldea_v154.size())

	# Primero se buscan coincidencias exactas para evitar elegir un modelo parecido.
	for termino in alias:
		var clave = str(termino).to_lower().replace("_", "-").replace(" ", "-")
		for ruta in indice_glb_decoracion_aldea_v154:
			var base = str(ruta).get_file().get_basename().to_lower().replace("_", "-").replace(" ", "-")
			if base == clave:
				return str(ruta)

	# Si el pack agrega prefijos o sufijos al nombre, se acepta una coincidencia parcial.
	for termino in alias:
		var clave = str(termino).to_lower().replace("_", "-").replace(" ", "-")
		for ruta in indice_glb_decoracion_aldea_v154:
			var base = str(ruta).get_file().get_basename().to_lower().replace("_", "-").replace(" ", "-")
			if clave.length() >= 4 and base.contains(clave):
				return str(ruta)
	return ""


func _colocar_prop_aldea_v154(padre: Node3D, alias: Array, nombre: String, posicion: Vector3, tamano: Vector3, giro_y: float = 0.0) -> Node3D:
	var ruta = _buscar_glb_decoracion_aldea_v154(alias)
	if ruta.is_empty():
		return null
	var modelo = _poner_glb_visual_v144(padre, ruta, nombre, posicion, tamano, giro_y)
	if modelo != null:
		print("ECLIPSE V154.5: decoración GLB colocada: ", nombre, " <- ", ruta)
	return modelo


func _resolver_glb_aldea_v153(candidatos: Array) -> String:
	if not indice_glb_modelos_v155_listo:
		_indexar_glb_decoracion_aldea_v154("res://assets/models", indice_glb_modelos_v155)
		indice_glb_modelos_v155.sort()
		indice_glb_modelos_v155_listo = true
		print("ECLIPSE V155: modelos GLB indexados en assets/models: ", indice_glb_modelos_v155.size())

	for candidato in candidatos:
		var archivo = str(candidato).get_file()
		var clave = archivo.get_basename().to_lower().replace("_", "-").replace(" ", "-")
		var clave_cache = archivo.to_lower()
		if cache_glb_aldea_v153.has(clave_cache):
			var ruta_cacheada = str(cache_glb_aldea_v153[clave_cache])
			if not ruta_cacheada.is_empty() and ResourceLoader.exists(ruta_cacheada):
				return ruta_cacheada

		var ruta_directa = "res://assets/models/" + archivo
		if ResourceLoader.exists(ruta_directa):
			cache_glb_aldea_v153[clave_cache] = ruta_directa
			print("ECLIPSE V155: GLB encontrado por ruta directa: ", ruta_directa)
			return ruta_directa

		for ruta_indice in indice_glb_modelos_v155:
			var base = str(ruta_indice).get_file().get_basename().to_lower().replace("_", "-").replace(" ", "-")
			if base == clave and ResourceLoader.exists(str(ruta_indice)):
				cache_glb_aldea_v153[clave_cache] = str(ruta_indice)
				print("ECLIPSE V155: GLB encontrado: ", ruta_indice)
				return str(ruta_indice)

		# Alias flexibles: admiten pequeñas variaciones del nombre del pack.
		if clave.length() >= 5:
			for ruta_indice in indice_glb_modelos_v155:
				var base = str(ruta_indice).get_file().get_basename().to_lower().replace("_", "-").replace(" ", "-")
				if base.contains(clave) and ResourceLoader.exists(str(ruta_indice)):
					cache_glb_aldea_v153[clave_cache] = str(ruta_indice)
					print("ECLIPSE V155: GLB encontrado por alias: ", ruta_indice)
					return str(ruta_indice)

	push_warning("ECLIPSE V155: no se encontró ninguno de los GLB solicitados: " + str(candidatos))
	return ""


func _poner_personaje_glb_v155(padre: Node3D, candidatos: Array, nombre: String, posicion: Vector3, tamano: Vector3, giro_y: float = 0.0) -> Node3D:
	var ruta = _resolver_glb_aldea_v153(candidatos)
	if ruta.is_empty():
		return null
	var modelo = _poner_glb_visual_v144(padre, ruta, nombre, posicion, tamano, giro_y)
	if modelo == null:
		push_warning("ECLIPSE V155: el GLB se encontró pero no se pudo instanciar: " + ruta)
	return modelo



# V156: conserva las colisiones incluidas en el GLB; si faltan, crea colisión desde sus mallas.
func _asegurar_colision_glb_edificio_v156(raiz_modelo: Node3D) -> void:
	if raiz_modelo == null:
		return
	var colisiones_importadas = raiz_modelo.find_children("*", "CollisionShape3D", true, false)
	if colisiones_importadas.size() > 0:
		print("ECLIPSE V156: edificio GLB conserva sus colisiones importadas: ", colisiones_importadas.size())
		return

	var mallas_edificio: Array[MeshInstance3D] = []
	if raiz_modelo is MeshInstance3D:
		mallas_edificio.append(raiz_modelo as MeshInstance3D)
	for nodo_edificio in raiz_modelo.find_children("*", "MeshInstance3D", true, false):
		var malla_edificio = nodo_edificio as MeshInstance3D
		if malla_edificio == null or malla_edificio.mesh == null or mallas_edificio.has(malla_edificio):
			continue
		if raiz_modelo.has_meta("es_refugio_montana_v190") and _es_malla_puerta_refugio_v190(malla_edificio, raiz_modelo):
			continue
		mallas_edificio.append(malla_edificio)

	var cuerpo_colision = StaticBody3D.new()
	cuerpo_colision.name = "Colision_Geometria_GLB_V156"
	cuerpo_colision.collision_layer = 1
	cuerpo_colision.collision_mask = 1
	var cantidad_colisiones = 0
	for malla_edificio in mallas_edificio:
		if malla_edificio.mesh == null:
			continue
		var caras_edificio = malla_edificio.mesh.get_faces()
		if caras_edificio.size() < 3:
			continue
		var transformacion_local: Transform3D = raiz_modelo.global_transform.affine_inverse() * malla_edificio.global_transform
		var vertices_colision := PackedVector3Array()
		for vertice_edificio in caras_edificio:
			vertices_colision.append(transformacion_local * vertice_edificio)
		if vertices_colision.size() < 3:
			continue
		var forma_edificio = ConcavePolygonShape3D.new()
		forma_edificio.set_faces(vertices_colision)
		forma_edificio.backface_collision = true
		var colision_edificio = CollisionShape3D.new()
		colision_edificio.name = "Colision_Malla_%02d_V156" % cantidad_colisiones
		colision_edificio.shape = forma_edificio
		cuerpo_colision.add_child(colision_edificio)
		cantidad_colisiones += 1

	if cantidad_colisiones > 0:
		raiz_modelo.add_child(cuerpo_colision)
		print("ECLIPSE V156: colisión por geometría GLB creada: ", cantidad_colisiones, " mallas")
	else:
		cuerpo_colision.free()
		push_warning("ECLIPSE V156: el edificio GLB no permitió generar colisiones.")


func _preparar_indice_modelos_aldea_v190() -> void:
	if not indice_glb_modelos_v155_listo:
		_indexar_glb_decoracion_aldea_v154("res://assets/models", indice_glb_modelos_v155)
		indice_glb_modelos_v155.sort()
		indice_glb_modelos_v155_listo = true
		print("ECLIPSE V190: GLB indexados en assets/models: ", indice_glb_modelos_v155.size())


func _normalizar_ruta_modelo_v194(ruta: String) -> String:
	return ruta.to_lower().replace(" ", "").replace("_", "").replace("-", "").replace(".", "")


func _buscar_modelo_refugio_v190() -> String:
	_preparar_indice_modelos_aldea_v190()
	var mejor_ruta = ""
	var mejor_puntuacion = -999
	for elemento in indice_glb_modelos_v155:
		var ruta = str(elemento)
		var normalizada = _normalizar_ruta_modelo_v194(ruta)
		if not ("mountainrefugehut" in normalizada or "mountainrefuge" in normalizada):
			continue
		var nombre_archivo = ruta.get_file().to_lower()
		var archivo_normalizado = _normalizar_ruta_modelo_v194(nombre_archivo)
		if "lod1" in archivo_normalizado or ruta.get_extension().to_lower() != "glb":
			continue
		if not ResourceLoader.exists(ruta):
			continue
		var puntuacion = 100
		if "mountainrefugehut" in normalizada:
			puntuacion += 20
		if "lod0" in archivo_normalizado:
			puntuacion += 30
		if "high" in archivo_normalizado or "hd" in archivo_normalizado:
			puntuacion -= 5
		if "allassets" in archivo_normalizado:
			puntuacion -= 80
		if puntuacion > mejor_puntuacion:
			mejor_puntuacion = puntuacion
			mejor_ruta = ruta
	if mejor_ruta.is_empty():
		push_warning("ECLIPSE V194: no se encontró GLB Mountain Refuge Hut. Se indexaron %d archivos GLB/Gltf." % indice_glb_modelos_v155.size())
	else:
		print("ECLIPSE V194: CASA GLB REAL seleccionada: ", mejor_ruta)
	return mejor_ruta

func _buscar_modelo_cama_v190() -> String:
	_preparar_indice_modelos_aldea_v190()
	var mejor_ruta = ""
	var mejor_puntuacion = -999
	for elemento in indice_glb_modelos_v155:
		var ruta = str(elemento)
		var contexto = _normalizar_ruta_modelo_v194(ruta)
		var base = ruta.get_file().get_basename().to_lower()
		var base_normalizada = _normalizar_ruta_modelo_v194(base)
		if not ("bed" in contexto or "cama" in contexto):
			continue
		if "bedrock" in contexto or "bedroll" in contexto or "bedroom" in contexto or "lod1" in base_normalizada:
			continue
		if ruta.get_extension().to_lower() != "glb" or not ResourceLoader.exists(ruta):
			continue
		var puntuacion = 10
		if "woodenbed" in contexto or "woodbed" in contexto:
			puntuacion += 25
		if "singlebed" in contexto or "simplebed" in contexto:
			puntuacion += 15
		if "lod0" in base_normalizada:
			puntuacion += 10
		if "furniture" in contexto or "mueble" in contexto:
			puntuacion += 5
		if "bed" in base_normalizada or "cama" in base_normalizada:
			puntuacion += 15
		if puntuacion > mejor_puntuacion:
			mejor_puntuacion = puntuacion
			mejor_ruta = ruta
	if mejor_ruta.is_empty():
		push_warning("ECLIPSE V194: no se encontró GLB de cama. Revisar nombres/rutas dentro de assets/models.")
	else:
		print("ECLIPSE V194: CAMA GLB REAL seleccionada: ", mejor_ruta)
	return mejor_ruta

func _es_malla_puerta_refugio_v190(nodo: Node, raiz: Node) -> bool:
	var actual: Node = nodo
	while actual != null and actual != raiz:
		if "door" in str(actual.name).to_lower():
			return true
		actual = actual.get_parent()
	return false


func _configurar_puerta_refugio_v190(modelo: Node3D) -> void:
	if modelo == null:
		return
	var puerta_visual: Node3D = null
	for nodo in modelo.find_children("*", "Node3D", true, false):
		var nombre_puerta_v195 = str(nodo.name).to_lower()
		if "door" in nombre_puerta_v195 or "puerta" in nombre_puerta_v195:
			puerta_visual = nodo as Node3D
			break
	if puerta_visual == null:
		push_warning("ECLIPSE V190: el GLB Mountain Refuge Hut no contiene un nodo llamado 'door'.")
		return

	var cuerpo_puerta = AnimatableBody3D.new()
	cuerpo_puerta.name = "Colision_Puerta_Refugio_V190"
	cuerpo_puerta.sync_to_physics = true
	cuerpo_puerta.collision_layer = 1
	cuerpo_puerta.collision_mask = 1
	cuerpo_puerta.set_meta("puerta", true)
	cuerpo_puerta.set_meta("abierta", false)
	cuerpo_puerta.set_meta("puerta_visual_id_v190", puerta_visual.get_instance_id())
	cuerpo_puerta.set_meta("rotacion_cerrada_v141", puerta_visual.rotation.y)
	cuerpo_puerta.set_meta("rotacion_abierta_v141", puerta_visual.rotation.y + PI * 0.5)
	puerta_visual.add_child(cuerpo_puerta)

	var colision = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = Vector3(1.35, 2.4, 0.20)
	colision.shape = forma
	colision.position = Vector3(0.675, 1.2, 0.0)
	cuerpo_puerta.add_child(colision)
	print("ECLIPSE V190: puerta animable y collider enlazados al pivote door.")


func _crear_interior_casa_refugio_v190(padre: Node3D, indice: int, es_cabana: bool = false) -> void:
	# Cama interactiva. Se prioriza el GLB de cama instalado en el proyecto.
	var cama = StaticBody3D.new()
	cama.name = "Cama_Refugio_Aldea_V190_%d" % indice
	cama.position = Vector3(-1.05, 0.0, -0.52)
	cama.collision_layer = 1
	cama.collision_mask = 1
	cama.set_meta("cama", true)
	padre.add_child(cama)
	var ruta_cama = _buscar_modelo_cama_v190()
	var visual_cama: Node3D = null
	if not ruta_cama.is_empty():
		visual_cama = _poner_glb_visual_v144(cama, ruta_cama, "Modelo_Cama_GLb_V190", Vector3.ZERO, Vector3(1.55, 0.90, 2.0), 0.0)
	if visual_cama == null:
		if not ruta_cama.is_empty():
			push_error("ECLIPSE V197: se encontró el GLB de cama pero Godot no pudo instanciarlo: " + ruta_cama)
		else:
			push_error("ECLIPSE V197: no se encontró el GLB de cama. No se crea una cama procedural de reemplazo.")
	var colision_cama = CollisionShape3D.new()
	var forma_cama = BoxShape3D.new()
	forma_cama.size = Vector3(1.48, 0.72, 2.02)
	colision_cama.shape = forma_cama
	colision_cama.position = Vector3(0, 0.35, 0)
	cama.add_child(colision_cama)

	# Cofre con el mismo sistema de interacción del resto del juego.
	var cofre = StaticBody3D.new()
	cofre.name = "Cofre_Refugio_Aldea_V190_%d" % indice
	cofre.position = Vector3(1.02, 0.0, -0.62)
	cofre.collision_layer = 1
	cofre.collision_mask = 1
	cofre.set_meta("cofre", true)
	if es_cabana:
		cofre.set_meta("cofre_cabana_indice_v195", indice)
	else:
		cofre.set_meta("cofre_aldea_indice_v190", indice)
	cofre.set_meta("abierto", false)
	var rng = RandomNumberGenerator.new()
	rng.seed = 190700 + indice * 37
	var botin = {"Madera": rng.randi_range(1, 3), "Bayas": rng.randi_range(1, 2)}
	if rng.randf() > 0.55:
		botin["Agua"] = 1
	cofre.set_meta("botin", botin)
	padre.add_child(cofre)
	if not _crear_visual_cofre_glb_v144(cofre):
		_crear_cofre_respaldo_realista_v145(cofre)
		var colision_cofre = CollisionShape3D.new()
		var forma_cofre = BoxShape3D.new()
		forma_cofre.size = Vector3(1.28, 0.95, 1.15)
		colision_cofre.shape = forma_cofre
		colision_cofre.position = Vector3(0, 0.46, 0)
		cofre.add_child(colision_cofre)


func _crear_casa_aldea_v153(padre: Node3D, posicion: Vector3, giro: float, indice: int, mercado: bool = false) -> void:
	var candidatos: Array = ["timber-house.glb", "timber_house.glb"]
	if mercado:
		candidatos = ["market-hall.glb", "market_hall.glb"]
	var ruta = _resolver_glb_aldea_v153(candidatos)
	var tamano_objetivo = Vector3(10.5, 8.0, 10.5) if mercado else Vector3(8.5, 7.5, 8.5)
	var nombre_nodo = "Edificio_Aldea_GLb_V156_%d" % indice
	var modelo: Node3D = null
	if not ruta.is_empty():
		modelo = _poner_glb_visual_v144(padre, ruta, nombre_nodo, posicion, tamano_objetivo, giro)

	if modelo != null:
		_asegurar_colision_glb_edificio_v156(modelo)
		modelo.set_meta("edificio_aldea_v156", true)
		modelo.set_meta("edificio_transitable_v156", mercado)
		print("ECLIPSE V156: edificio colocado | mercado=", mercado, " | ruta=", ruta)
		return

	# Respaldo solo si falta el GLB: vivienda con entrada libre y paredes físicas.
	var casa = Node3D.new()
	casa.name = "Casa_Aldea_Respaldo_V156_%d" % indice
	casa.position = posicion
	casa.rotation.y = giro
	padre.add_child(casa)
	var madera = Color("#79583d") if indice % 2 == 0 else Color("#846044")
	var techo = Color("#4b3930") if indice % 2 == 0 else Color("#5c4434")
	caja(casa, Vector3(6.4, 0.22, 5.8), Vector3(0, 0.12, 0), madera)
	caja(casa, Vector3(0.18, 3.2, 5.8), Vector3(-3.2, 1.65, 0), madera)
	caja(casa, Vector3(0.18, 3.2, 5.8), Vector3(3.2, 1.65, 0), madera)
	caja(casa, Vector3(6.4, 3.2, 0.18), Vector3(0, 1.65, -2.9), madera)
	caja(casa, Vector3(2.15, 2.9, 0.18), Vector3(-2.1, 1.5, 2.9), madera)
	caja(casa, Vector3(2.15, 2.9, 0.18), Vector3(2.1, 1.5, 2.9), madera)
	var techo_izq = caja(casa, Vector3(3.65, 0.22, 6.5), Vector3(-1.55, 4.05, 0), techo)
	techo_izq.rotation.z = 0.42
	var techo_der = caja(casa, Vector3(3.65, 0.22, 6.5), Vector3(1.55, 4.05, 0), techo)
	techo_der.rotation.z = -0.42
	var cuerpo_respaldo = StaticBody3D.new()
	cuerpo_respaldo.name = "Colision_Casa_Respaldo_V156"
	casa.add_child(cuerpo_respaldo)
	for dato_pared in [
		[Vector3(0.18, 3.2, 5.8), Vector3(-3.2, 1.65, 0)],
		[Vector3(0.18, 3.2, 5.8), Vector3(3.2, 1.65, 0)],
		[Vector3(6.4, 3.2, 0.18), Vector3(0, 1.65, -2.9)],
		[Vector3(2.15, 2.9, 0.18), Vector3(-2.1, 1.5, 2.9)],
		[Vector3(2.15, 2.9, 0.18), Vector3(2.1, 1.5, 2.9)]
	]:
		var forma_respaldo = BoxShape3D.new()
		forma_respaldo.size = dato_pared[0]
		var col_respaldo = CollisionShape3D.new()
		col_respaldo.shape = forma_respaldo
		col_respaldo.position = dato_pared[1]
		cuerpo_respaldo.add_child(col_respaldo)


func crear_aldeano_v153(padre: Node3D, posicion: Vector3, color_ropa: Color, indice: int, femenino: bool = false) -> CharacterBody3D:
	var aldeano = CharacterBody3D.new()
	aldeano.name = "Aldeano_GLb_V155_%d" % indice
	aldeano.position = posicion
	aldeano.collision_layer = 0
	aldeano.collision_mask = 0
	padre.add_child(aldeano)

	var candidatos: Array = ["villager-f.glb", "villager-female.glb", "villager.glb"] if femenino else ["villager.glb", "villager-m.glb"]
	if not femenino:
		candidatos.append("merchant.glb")
	var modelo = _poner_personaje_glb_v155(aldeano, candidatos, "Modelo_Aldeano_GLb_V155", Vector3.ZERO, Vector3(0.95, 1.95, 0.95), PI)
	if modelo == null:
		aldeano.visible = false
		push_warning("ECLIPSE V155: aldeano oculto porque no se encontró/cargó su GLB. Revisar nombres en assets/models/aldeanos.")

	var tiene_animacion_caminar = false
	if modelo != null:
		tiene_animacion_caminar = _reproducir_clip_aldeano_v153(modelo, "walk")
		if not tiene_animacion_caminar:
			tiene_animacion_caminar = _reproducir_clip_aldeano_v153(modelo, "walking")

	aldeano.set_meta("pierna_izq_v153", 0)
	aldeano.set_meta("pierna_der_v153", 0)
	aldeano.set_meta("reloj_pasos_v153", randf() * TAU)
	aldeano.set_meta("ruta_v153", [
		posicion + Vector3(4.5, 0, 0),
		posicion + Vector3(4.5, 0, 4.5),
		posicion + Vector3(0, 0, 4.5),
		posicion
	])
	aldeano.set_meta("indice_ruta_v153", 0)
	aldeano.set_meta("modelo_animado_v153", tiene_animacion_caminar)
	aldeanos_v153.append(aldeano)
	print("ECLIPSE V156: aldeano GLB creado | índice=", indice, " | femenino=", femenino, " | animación caminar=", tiene_animacion_caminar)
	return aldeano


func _reproducir_clip_aldeano_v153(raiz: Node, patron: String) -> bool:
	if raiz == null:
		return false
	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(raiz, reproductores)
	for reproductor in reproductores:
		for clip in reproductor.get_animation_list():
			if patron in str(clip).to_lower():
				var animacion = reproductor.get_animation(clip)
				if animacion == null:
					continue
				animacion.loop_mode = Animation.LOOP_LINEAR
				reproductor.play(str(clip), 0.12)
				return true
	return false


func _actualizar_aldeanos_v153(delta: float) -> void:
	for aldeano in aldeanos_v153:
		if not is_instance_valid(aldeano):
			continue
		var ruta: Array = aldeano.get_meta("ruta_v153", [])
		if ruta.is_empty():
			continue
		var indice = int(aldeano.get_meta("indice_ruta_v153", 0)) % ruta.size()
		var destino: Vector3 = ruta[indice]
		var direccion = destino - aldeano.position
		direccion.y = 0.0
		if direccion.length() < 0.55:
			indice = (indice + 1) % ruta.size()
			aldeano.set_meta("indice_ruta_v153", indice)
			destino = ruta[indice]
			direccion = destino - aldeano.position
			direccion.y = 0.0
		if direccion.length_squared() > 0.001:
			direccion = direccion.normalized()
			aldeano.position += direccion * 1.05 * delta
			aldeano.rotation.y = lerp_angle(aldeano.rotation.y, atan2(-direccion.x, -direccion.z), clampf(delta * 4.0, 0.0, 1.0))
		var reloj = float(aldeano.get_meta("reloj_pasos_v153", 0.0)) + delta * 5.8
		aldeano.set_meta("reloj_pasos_v153", reloj)
		if not bool(aldeano.get_meta("modelo_animado_v153", false)):
			var id_izq = int(aldeano.get_meta("pierna_izq_v153", 0))
			var id_der = int(aldeano.get_meta("pierna_der_v153", 0))
			var pierna_izq = instance_from_id(id_izq) as Node3D if id_izq != 0 else null
			var pierna_der = instance_from_id(id_der) as Node3D if id_der != 0 else null
			if is_instance_valid(pierna_izq):
				pierna_izq.rotation.x = sin(reloj) * 0.34
			if is_instance_valid(pierna_der):
				pierna_der.rotation.x = -sin(reloj) * 0.34


func _limpiar_claro_aldea_v153(centro: Vector3, radio: float = 17.0) -> void:
	for hijo in get_children():
		if not (hijo is Node3D):
			continue
		if not (hijo.has_meta("tipo") and str(hijo.get_meta("tipo")) == "arbol"):
			continue
		var punto = hijo as Node3D
		var diferencia = Vector2(punto.global_position.x - centro.x, punto.global_position.z - centro.z)
		if diferencia.length() < radio:
			punto.queue_free()


func _retirar_montanas_superpuestas_aldea_v156(centro: Vector3) -> void:
	var centros_eliminados: Array[Vector3] = []
	for hijo_montana in get_children():
		if not (hijo_montana is StaticBody3D):
			continue
		if str(hijo_montana.name) != "Montana_Redondeada_Cerrada_V105":
			continue
		var posicion_montana: Vector3 = hijo_montana.global_position
		var radio_montana = 24.0
		for zona_montana in zonas_montana_v102:
			var centro_zona: Vector3 = zona_montana.get("centro", Vector3.ZERO)
			if Vector2(posicion_montana.x - centro_zona.x, posicion_montana.z - centro_zona.z).length() < 0.75:
				radio_montana = float(zona_montana.get("radio", 24.0))
				break
		var distancia_aldea = Vector2(posicion_montana.x - centro.x, posicion_montana.z - centro.z).length()
		if distancia_aldea < radio_montana + 34.0:
			centros_eliminados.append(posicion_montana)
			hijo_montana.queue_free()
			print("ECLIPSE V156: relieve superpuesto retirado junto a aldea | montaña=", posicion_montana)

	if not centros_eliminados.is_empty():
		for indice_zona in range(zonas_montana_v102.size() - 1, -1, -1):
			var centro_zona: Vector3 = zonas_montana_v102[indice_zona].get("centro", Vector3.ZERO)
			for centro_eliminado in centros_eliminados:
				if Vector2(centro_zona.x - centro_eliminado.x, centro_zona.z - centro_eliminado.z).length() < 0.75:
					zonas_montana_v102.remove_at(indice_zona)
					break


func crear_vendedor_aldea_v155(padre: Node3D, posicion: Vector3, nombre: String, color: Color, femenino: bool = false) -> StaticBody3D:
	var vendedor = StaticBody3D.new()
	vendedor.name = nombre.replace(" ", "_")
	vendedor.position = posicion
	vendedor.set_meta("vendedor", true)
	vendedor.set_meta("vendedor_isla", true)
	vendedor.set_meta("nombre_comercio", nombre)
	vendedor.set_meta("tipo_comercio", "comida")
	vendedor.set_meta("aldea_v155", true)
	padre.add_child(vendedor)

	var forma_interaccion = CollisionShape3D.new()
	var capsula_interaccion = CapsuleShape3D.new()
	capsula_interaccion.radius = 0.52
	capsula_interaccion.height = 2.0
	forma_interaccion.shape = capsula_interaccion
	forma_interaccion.position = Vector3(0, 1.0, -0.62)
	vendedor.add_child(forma_interaccion)

	# Puesto de mercado independiente: mostrador, techo de madera y toldo rayado.
	var madera_puesto = Color("#65452f")
	var madera_clara_puesto = Color("#946b43")
	caja(vendedor, Vector3(3.8, 0.20, 1.05), Vector3(0, 0.98, 0.88), madera_clara_puesto, true)
	caja(vendedor, Vector3(3.48, 0.58, 0.14), Vector3(0, 0.62, 1.36), madera_puesto, true)
	caja(vendedor, Vector3(3.72, 0.12, 0.12), Vector3(0, 1.12, 1.43), Color("#c7a06a"))
	for x in [-1.72, 1.72]:
		for z in [-0.18, 1.03]:
			caja(vendedor, Vector3(0.14, 2.35, 0.14), Vector3(x, 1.18, z), madera_puesto, true)
	# Techo rígido con tela de colores; se evita que el puesto parezca una casita cerrada.
	caja(vendedor, Vector3(4.05, 0.18, 2.28), Vector3(0, 2.42, 0.43), madera_puesto, false)
	caja(vendedor, Vector3(3.98, 0.12, 1.90), Vector3(0, 2.55, 0.43), color, false)
	for franja in range(8):
		var x_franja = -1.72 + float(franja) * 0.49
		caja(vendedor, Vector3(0.24, 0.045, 1.82), Vector3(x_franja, 2.625, 0.43), Color("#f0dfbd") if franja % 2 == 0 else color.lightened(0.10), false)
	caja(vendedor, Vector3(3.95, 0.32, 0.14), Vector3(0, 2.34, 1.48), madera_clara_puesto)
	for x in [-1.45, 1.45]:
		caja(vendedor, Vector3(0.42, 0.48, 0.06), Vector3(x, 2.34, 1.57), color.darkened(0.20))

	# Mercadería original del paquete GLB sobre el mostrador.
	var mercancia_glb = _colocar_prop_aldea_v154(vendedor, ["market-goods", "marketgoods", "market-goods-pack"], "Mercancia_Puesto_V156", Vector3(0, 1.10, 0.82), Vector3(2.65, 1.05, 1.05), 0.0)
	if mercancia_glb == null:
		for i in range(5):
			var fruta = esfera(vendedor, Vector3(-1.15 + float(i) * 0.52, 1.27, 0.79), Vector3(0.23, 0.24, 0.23), [Color("#b84d3d"), Color("#c99542"), Color("#88a34e"), Color("#b84d3d"), Color("#d4b15d")][i])
			fruta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		caja(vendedor, Vector3(0.72, 0.22, 0.48), Vector3(1.12, 1.22, 0.78), Color("#d2ae75"))

	var candidatos_mercader: Array = ["merchant.glb", "merchant-f.glb", "villager.glb"]
	if femenino:
		candidatos_mercader = ["merchant-f.glb", "merchant-female.glb", "merchant.glb", "villager-f.glb"]
	_poner_personaje_glb_v155(vendedor, candidatos_mercader, "Mercader_Aldea_GLb_V156", Vector3(0, 0, -0.92), Vector3(1.10, 1.95, 1.10), 0.0)

	var cartel = Label3D.new()
	cartel.text = "PROVISIONES"
	cartel.font_size = 24
	cartel.position = Vector3(0, 3.03, 1.47)
	cartel.modulate = Color("#f0d7a9")
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	vendedor.add_child(cartel)

	vendedores.append(vendedor)
	objetos_mapa.append(vendedor.global_position)
	return vendedor


func crear_aldea_v153(centro: Vector3, nombre: String, color: Color, indice: int) -> void:
	_limpiar_claro_aldea_v153(centro, 24.0)
	_retirar_montanas_superpuestas_aldea_v156(centro)
	var aldea = Node3D.new()
	aldea.name = "Aldea_V156_%d" % indice
	print("ECLIPSE V156: preparando aldea ", nombre, " en ", centro)
	aldea.position = centro
	add_child(aldea)
	aldeas_v153.append(aldea)
	objetos_mapa.append(centro)

	# Plaza de tierra, pozo y faroles: baja cantidad de mallas y sin luces dinámicas.
	var plaza = MeshInstance3D.new()
	var malla_plaza = CylinderMesh.new()
	malla_plaza.top_radius = 12.0
	malla_plaza.bottom_radius = 12.0
	malla_plaza.height = 0.08
	malla_plaza.radial_segments = 20
	plaza.mesh = malla_plaza
	var material_plaza = StandardMaterial3D.new()
	material_plaza.albedo_color = Color("#87785a") if indice != 2 else Color("#6d705a")
	material_plaza.roughness = 1.0
	plaza.material_override = material_plaza
	plaza.position.y = 0.035
	aldea.add_child(plaza)

	# Cinco viviendas alrededor de la plaza; son decoración habitable con colisión real.
	_crear_casa_aldea_v153(aldea, Vector3(-20.0, 0, -16.0), 0.18, indice * 10, false)
	_crear_casa_aldea_v153(aldea, Vector3(20.0, 0, -16.0), -0.22, indice * 10 + 1, false)
	_crear_casa_aldea_v153(aldea, Vector3(-22.0, 0, 7.0), 0.55, indice * 10 + 2, false)
	_crear_casa_aldea_v153(aldea, Vector3(22.0, 0, 7.0), -0.55, indice * 10 + 3, false)
	_crear_casa_aldea_v153(aldea, Vector3(0.0, 0, 26.0), PI, indice * 10 + 4, false)

	# V158: el Market Hall se conserva en todas las aldeas como edificio comunal.
	_crear_casa_aldea_v153(aldea, Vector3(0.0, 0, -27.0), 0.0, indice * 10 + 5, true)

	# V154.5: usar el pozo GLB si está en el paquete; mantener respaldo si no aparece.
	var pozo_glb_v154 = _colocar_prop_aldea_v154(
		aldea, ["water-well", "village-well", "well"], "Pozo_GLb_V154_%d" % indice,
		Vector3(0, 0, -1.0), Vector3(2.4, 2.8, 2.4), 0.0
	)
	if pozo_glb_v154 == null:
		crear_cilindro_visual(aldea, Vector3(0, 0.42, -1.0), 0.65, 0.78, 0.82, Color("#737b80"), 12)
		crear_cilindro_visual(aldea, Vector3(0, 0.88, -1.0), 0.72, 0.82, 0.12, Color("#8f8b80"), 12)
		for lado in [-1.0, 1.0]:
			caja(aldea, Vector3(0.15, 1.45, 0.15), Vector3(lado * 0.68, 1.58, -1.0), Color("#65472f"))
		caja(aldea, Vector3(1.72, 0.14, 0.16), Vector3(0, 2.32, -1.0), Color("#65472f"))

	# Cartel con el nombre de la aldea.
	var cartel = Label3D.new()
	cartel.text = nombre.to_upper()
	cartel.font_size = 28
	cartel.position = Vector3(0, 2.8, 8.3)
	cartel.modulate = Color("#f1d8aa")
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	aldea.add_child(cartel)

	# V158: cada aldea tiene puestos separados de provisiones y mejoras.
	crear_vendedor_aldea_v155(aldea, Vector3(8.0, 0, 6.0), "Mercader de " + nombre, color, indice % 2 == 1)
	crear_vendedor(Vector3(-9.0, 0, -7.0), aldea)

	# V154.5: decoración del pack low-poly, repartida sin saturar la plaza.
	_colocar_prop_aldea_v154(aldea, ["barrel", "wooden-barrel", "barrel-oak"], "Barril_Aldea_V156_%d" % indice, Vector3(-14.0, 0, 9.0), Vector3(1.0, 1.35, 1.0), 0.0)
	_colocar_prop_aldea_v154(aldea, ["crate", "wooden-crate", "crates"], "Cajon_Aldea_V156_%d" % indice, Vector3(14.0, 0, 12.0), Vector3(1.15, 0.85, 1.0), 0.0)
	_colocar_prop_aldea_v154(aldea, ["bench", "wooden-bench"], "Banco_Aldea_V156_%d" % indice, Vector3(-11.5, 0, 1.5), Vector3(2.0, 0.9, 0.75), 0.35)
	_colocar_prop_aldea_v154(aldea, ["lantern", "street-lantern", "medieval-lantern"], "Farol_Aldea_Izq_V156_%d" % indice, Vector3(-13.0, 0, 4.0), Vector3(0.65, 2.25, 0.65), 0.0)
	_colocar_prop_aldea_v154(aldea, ["lantern", "street-lantern", "medieval-lantern"], "Farol_Aldea_Der_V156_%d" % indice, Vector3(13.0, 0, 4.0), Vector3(0.65, 2.25, 0.65), 0.0)
	_colocar_prop_aldea_v154(aldea, ["fence", "wooden-fence", "fence-section"], "Cerca_Aldea_Izq_V156_%d" % indice, Vector3(-25.0, 0, 22.0), Vector3(5.0, 1.3, 0.55), 0.0)
	_colocar_prop_aldea_v154(aldea, ["fence", "wooden-fence", "fence-section"], "Cerca_Aldea_Der_V156_%d" % indice, Vector3(25.0, 0, 22.0), Vector3(5.0, 1.3, 0.55), 0.0)
	if indice == 0 or indice == 3:
		_colocar_prop_aldea_v154(aldea, ["cart", "wooden-cart", "medieval-cart"], "Carreta_Aldea_V156_%d" % indice, Vector3(-13.0, 0, -26.0), Vector3(3.0, 1.8, 2.0), 0.0)
	if indice == 1 or indice == 4:
		_colocar_prop_aldea_v154(aldea, ["hay-bale", "hay"], "Heno_Aldea_V156_%d" % indice, Vector3(14.0, 0, 15.0), Vector3(1.35, 1.0, 1.1), 0.0)

	# V157: seis vecinos por aldea para que la población acompañe la cantidad de viviendas.
	# Cada uno tiene un pequeño recorrido local y conserva el modelo/animación GLB.
	var posiciones_vecinos_v157: Array[Vector3] = [
		Vector3(-6.5, 0, 6.5),
		Vector3(6.5, 0, 12.0),
		Vector3(-12.0, 0, -5.0),
		Vector3(12.0, 0, -8.0),
		Vector3(-5.0, 0, -14.0),
		Vector3(5.0, 0, 17.0)
	]
	for i in range(posiciones_vecinos_v157.size()):
		var ropa_vecino_v157 = color.lightened(0.08) if i % 2 == 0 else color.darkened(0.12)
		crear_aldeano_v153(aldea, posiciones_vecinos_v157[i], ropa_vecino_v157, indice * 10 + i, i % 2 == 1)



func crear_vendedor_isla(pos: Vector3, nombre: String, tipo: String, color: Color):
	var vendedor = StaticBody3D.new()
	vendedor.name = nombre.replace(" ", "_")
	vendedor.position = pos
	vendedor.set_meta("vendedor", true)
	vendedor.set_meta("vendedor_isla", true)
	vendedor.set_meta("nombre_comercio", nombre)
	vendedor.set_meta("tipo_comercio", tipo)
	add_child(vendedor)

	# Puesto sencillo y visible desde la playa, con una mesa y toldo de color propio.
	caja(vendedor, Vector3(2.4, 0.18, 1.3), Vector3(0, 0.95, 0), Color("#78543a"), true)
	caja(vendedor, Vector3(2.8, 0.16, 1.7), Vector3(0, 2.35, 0), color, false)
	for x in [-1.15, 1.15]:
		caja(vendedor, Vector3(0.12, 2.3, 0.12), Vector3(x, 1.15, 0), Color("#62452f"), true)
	crear_personaje_vendedor_v53(vendedor, color.darkened(0.12), Vector3(0, 0, 0.62))
	caja(vendedor, Vector3(0.65, 0.40, 0.40), Vector3(-0.72, 1.08, -0.18), Color("#8d6740"))
	for i in range(3):
		crear_cilindro_visual(vendedor, Vector3(0.45 + float(i) * 0.22, 1.12, -0.23), 0.07, 0.08, 0.24, [Color("#8fb6a6"), Color("#c49a54"), Color("#879cc0")][i], 10)
	var cartel = Label3D.new()
	cartel.text = nombre + "\nORO PARA COMPRAR"
	cartel.font_size = 26
	cartel.position = Vector3(0, 3.15, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.modulate = Color("#ffe2a0")
	vendedor.add_child(cartel)
	vendedores.append(vendedor)
	objetos_mapa.append(pos)
	if nombre == "Forjador Volcánico" and not _resolver_isla_fuego_flotante_v178().is_empty():
		call_deferred("_ajustar_nodo_a_isla_fuego_v178", vendedor, 0.0)


func catalogo_vendedor(tipo: String) -> Array:
	match tipo:
		"campesino":
			return [
				{"nombre": "Poción curativa", "cantidad": 1, "oro": 3},
				{"nombre": "Hierbas medicinales", "cantidad": 3, "oro": 2},
				{"nombre": "Hongos", "cantidad": 3, "oro": 2}
			]
		"comida":
			return [
				{"nombre": "Bayas", "cantidad": 5, "oro": 2},
				{"nombre": "Hongos", "cantidad": 4, "oro": 2},
				{"nombre": "Carne cocida", "cantidad": 2, "oro": 4},
				{"nombre": "Pescado", "cantidad": 2, "oro": 5},
				{"nombre": "Agua", "cantidad": 2, "oro": 2}
			]
		"boticario":
			return [
				{"nombre": "Poción curativa", "cantidad": 1, "oro": 3},
				{"nombre": "Hierbas medicinales", "cantidad": 5, "oro": 3},
				{"nombre": "Hongos", "cantidad": 4, "oro": 2}
			]
		"herrero":
			return [
				{"nombre": "Hierro", "cantidad": 5, "oro": 4},
				{"nombre": "Pico hierro", "cantidad": 1, "oro": 9},
				{"nombre": "Espada de hierro", "cantidad": 1, "oro": 12}
			]
		"cazador":
			return [
				{"nombre": "Cuero", "cantidad": 4, "oro": 3},
				{"nombre": "Carne cocida", "cantidad": 3, "oro": 2},
				{"nombre": "Arco", "cantidad": 1, "oro": 8}
			]
		"marinero":
			return [
				{"nombre": "Pescado", "cantidad": 5, "oro": 3},
				{"nombre": "Perlas", "cantidad": 2, "oro": 5},
				{"nombre": "Aletas", "cantidad": 1, "oro": 7},
				{"nombre": "Chaleco salvavidas", "cantidad": 1, "oro": 9}
			]
		"ocultista":
			return [
				{"nombre": "Esencia arcana", "cantidad": 2, "oro": 6},
				{"nombre": "Cristal lunar", "cantidad": 1, "oro": 10},
				{"nombre": "Amuleto de protección", "cantidad": 1, "oro": 14}
			]
		"forjador":
			return [
				{"nombre": "Obsidiana", "cantidad": 4, "oro": 4},
				{"nombre": "Hierro", "cantidad": 6, "oro": 5},
				{"nombre": "Espada de hierro", "cantidad": 1, "oro": 13}
			]
		"cristalero":
			return [
				{"nombre": "Cristal dracónico", "cantidad": 2, "oro": 9},
				{"nombre": "Flores lunares", "cantidad": 4, "oro": 4},
				{"nombre": "Perlas", "cantidad": 3, "oro": 6}
			]
		"arcano":
			return [
				{"nombre": "Báculo arcano", "cantidad": 1, "oro": 18},
				{"nombre": "Amuleto de protección", "cantidad": 1, "oro": 15},
				{"nombre": "Cristal lunar", "cantidad": 2, "oro": 16}
			]
	return []


func recompensa_ya_obtenida(nombre: String) -> bool:
	if nombre == "Aletas":
		return aletas_nado
	if nombre == "Chaleco salvavidas":
		return chaleco_salvavidas
	if nombre == "Amuleto de protección":
		return amuleto_proteccion
	if danos.has(nombre):
		return herramientas.has(nombre)
	return false


func comprar_articulo_isla(nombre: String, cantidad: int, coste_oro: int):
	if int(inventario.get("Oro", 0)) < coste_oro:
		mostrar_aviso("Te falta oro. Conseguí más en las vetas de las minas.")
		return
	if recompensa_ya_obtenida(nombre):
		mostrar_aviso("Ya tenés este objeto especial.")
		return
	inventario["Oro"] = int(inventario.get("Oro", 0)) - coste_oro
	if nombre == "Aletas":
		aletas_nado = true
	elif nombre == "Chaleco salvavidas":
		chaleco_salvavidas = true
	elif nombre == "Amuleto de protección":
		amuleto_proteccion = true
	elif danos.has(nombre):
		if not herramientas.has(nombre):
			herramientas.append(nombre)
		equipar(nombre)
	else:
		inventario[nombre] = int(inventario.get(nombre, 0)) + cantidad
	ganar_xp(5)
	mostrar_aviso("Intercambio realizado: %s x%d" % [nombre, cantidad])
	actualizar_hud()
	if is_instance_valid(objetivo_venta):
		menu = ""
		abrir_menu("Vendedor")



func comprar_mejora(tipo: String):
	var precio = 25

	if tipo == "Fuerza":
		precio = 25 + fuerza * 10
	elif tipo == "Vida":
		precio = 40
	else:
		precio = 30 + int(mejoras.get(tipo, 0)) * 15

	if monedas < precio:
		mostrar_aviso("No tenés suficientes monedas")
		return

	monedas -= precio

	match tipo:
		"Fuerza":
			fuerza += 1
		"Vida":
			vida_max += 10
			vida = vida_max
		_:
			mejoras[tipo] = int(mejoras.get(tipo, 0)) + 1

	cerrar_menu()
	mostrar_aviso("¡Mejora comprada: " + tipo + "!")
	actualizar_hud()


func _cambiar_filtro_inventario_v223(indice: int) -> void:
	var categorias_v223: Array[String] = ["TODO", "MATERIALES", "MINERALES", "COMIDA Y BEBIDA", "CONSUMIBLES Y OBJETOS ESPECIALES", "ARMADURAS"]
	if indice < 0 or indice >= categorias_v223.size():
		return
	filtro_inventario_categoria_v223 = categorias_v223[indice]
	if menu == "Inventario":
		menu = "__refrescando_inventario_v223"
		abrir_menu("Inventario")


func abrir_menu(nombre: String):
	if menu == nombre:
		cerrar_menu()
		return

	estacion_fabricacion = "Carpintería" if nombre == "Carpintería" else ("Yunque" if nombre == "Yunque" else ("Construcción" if nombre == "Construcción" else ""))
	menu = nombre
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel.show()

	for hijo in panel.get_children():
		panel.remove_child(hijo)
		hijo.queue_free()

	var margen = MarginContainer.new()
	panel.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margen.add_theme_constant_override("margin_left", 20)
	margen.add_theme_constant_override("margin_right", 20)
	margen.add_theme_constant_override("margin_top", 15)
	margen.add_theme_constant_override("margin_bottom", 15)

	var scroll = ScrollContainer.new()
	margen.add_child(scroll)
	var lista = VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lista)

	var titulo = Label.new()
	titulo.text = nombre.to_upper()
	titulo.add_theme_font_size_override("font_size", 25)
	lista.add_child(titulo)

	if nombre == "Inventario":
		var encabezado = Label.new()
		encabezado.text = "EQUIPAMIENTO DEL PERSONAJE"
		encabezado.add_theme_font_size_override("font_size", 15)
		encabezado.add_theme_color_override("font_color", Color("#d8c39a"))
		lista.add_child(encabezado)

		var equipo_grilla = GridContainer.new()
		equipo_grilla.columns = 3
		equipo_grilla.add_theme_constant_override("h_separation", 7)
		equipo_grilla.add_theme_constant_override("v_separation", 7)
		lista.add_child(equipo_grilla)
		var slots_equipo = [
			["MANO PRINCIPAL", equipado],
			["CASCO", str(armadura_equipo_v203.get("Casco", "")) if str(armadura_equipo_v203.get("Casco", "")) != "" else "Sin equipar"],
			["PECHERA", str(armadura_equipo_v203.get("Pechera", "")) if str(armadura_equipo_v203.get("Pechera", "")) != "" else "Sin equipar"],
			["PANTALONES", str(armadura_equipo_v203.get("Pantalones", "")) if str(armadura_equipo_v203.get("Pantalones", "")) != "" else "Sin equipar"],
			["BOTAS", str(armadura_equipo_v203.get("Botas", "")) if str(armadura_equipo_v203.get("Botas", "")) != "" else "Sin equipar"],
			["ESCUDO", "Sin equipar"],
			["EQUIPO DE AGUA", ("Chaleco y aletas" if chaleco_salvavidas and aletas_nado else ("Chaleco" if chaleco_salvavidas else ("Aletas" if aletas_nado else "Vacío")))]
		]
		for slot_equipo in slots_equipo:
			var tarjeta_equipo = PanelContainer.new()
			tarjeta_equipo.custom_minimum_size = Vector2(165, 52)
			var estilo_equipo = StyleBoxFlat.new()
			estilo_equipo.bg_color = Color("#202d34")
			estilo_equipo.border_color = Color("#8d7548")
			estilo_equipo.set_border_width_all(1)
			estilo_equipo.set_corner_radius_all(6)
			estilo_equipo.content_margin_left = 8
			estilo_equipo.content_margin_right = 8
			estilo_equipo.content_margin_top = 5
			estilo_equipo.content_margin_bottom = 5
			tarjeta_equipo.add_theme_stylebox_override("panel", estilo_equipo)
			equipo_grilla.add_child(tarjeta_equipo)
			var columna_equipo = VBoxContainer.new()
			columna_equipo.add_theme_constant_override("separation", 1)
			tarjeta_equipo.add_child(columna_equipo)
			var etiqueta_slot = Label.new()
			etiqueta_slot.text = str(slot_equipo[0])
			etiqueta_slot.add_theme_font_size_override("font_size", 9)
			etiqueta_slot.add_theme_color_override("font_color", Color("#b9a77f"))
			columna_equipo.add_child(etiqueta_slot)
			var valor_slot = Label.new()
			valor_slot.text = str(slot_equipo[1])
			valor_slot.add_theme_font_size_override("font_size", 12)
			valor_slot.add_theme_color_override("font_color", Color("#f0eadc"))
			columna_equipo.add_child(valor_slot)

		var nota_equipo = Label.new()
		nota_equipo.text = "Defensa total: %d. La obsidiana ofrece la mayor protección. Las mallas visuales aún deben adaptarse al esqueleto de Villager." % defensa_armadura_v203
		nota_equipo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nota_equipo.add_theme_font_size_override("font_size", 10)
		nota_equipo.add_theme_color_override("font_color", Color("#9da69f"))
		lista.add_child(nota_equipo)

		lista.add_child(HSeparator.new())
		var titulo_mochila = Label.new()
		titulo_mochila.text = "MOCHILA  ·  RECURSOS Y OBJETOS"
		titulo_mochila.add_theme_font_size_override("font_size", 15)
		titulo_mochila.add_theme_color_override("font_color", Color("#d8c39a"))
		lista.add_child(titulo_mochila)

		# V223: resumen y filtro para encontrar recursos sin recorrer toda la mochila.
		var total_unidades_mochila_v223 = 0
		var tipos_con_stock_mochila_v223 = 0
		for clave_mochila_v223 in inventario.keys():
			var cantidad_mochila_v223 = int(inventario.get(clave_mochila_v223, 0))
			if cantidad_mochila_v223 > 0:
				tipos_con_stock_mochila_v223 += 1
				total_unidades_mochila_v223 += cantidad_mochila_v223
		var resumen_mochila_v223 = Label.new()
		resumen_mochila_v223.text = "%d tipos de objeto  ·  %d unidades" % [tipos_con_stock_mochila_v223, total_unidades_mochila_v223]
		resumen_mochila_v223.add_theme_font_size_override("font_size", 11)
		resumen_mochila_v223.add_theme_color_override("font_color", Color("#b9c8bd"))
		lista.add_child(resumen_mochila_v223)

		var selector_categoria_mochila_v223 = OptionButton.new()
		selector_categoria_mochila_v223.custom_minimum_size = Vector2(240, 34)
		var categorias_mochila_v223: Array[String] = ["TODO", "MATERIALES", "MINERALES", "COMIDA Y BEBIDA", "CONSUMIBLES Y OBJETOS ESPECIALES", "ARMADURAS"]
		for categoria_mochila_v223 in categorias_mochila_v223:
			selector_categoria_mochila_v223.add_item(categoria_mochila_v223)
		selector_categoria_mochila_v223.select(maxi(0, categorias_mochila_v223.find(filtro_inventario_categoria_v223)))
		selector_categoria_mochila_v223.item_selected.connect(_cambiar_filtro_inventario_v223)
		lista.add_child(selector_categoria_mochila_v223)

		var detalle_objeto = Label.new()
		detalle_objeto.text = "Seleccioná un objeto para ver sus detalles."
		detalle_objeto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detalle_objeto.add_theme_font_size_override("font_size", 11)
		detalle_objeto.add_theme_color_override("font_color", Color("#d2d6ca"))
		lista.add_child(detalle_objeto)

		var grupos_mochila_v200: Array = [
			["MATERIALES", ["Madera", "Piedra", "Fibra", "Cuerda", "Cuero", "Plumas"]],
			["MINERALES", ["Hierro", "Oro", "Cobre", "Carbón", "Obsidiana", "Cristal dracónico", "Cristal lunar", "Esencia arcana", "Perlas"]],
			["COMIDA Y BEBIDA", ["Carne", "Carne cocida", "Pescado", "Bayas", "Hongos", "Agua"]],
			["CONSUMIBLES Y OBJETOS ESPECIALES", ["Poción curativa", "Hierbas medicinales", "Flores lunares", "Resina", "Antorcha"]],
			["ARMADURAS", ["Casco de cobre", "Pechera de cobre", "Pantalones de cobre", "Botas de cobre", "Casco de hierro", "Pechera de hierro", "Pantalones de hierro", "Botas de hierro", "Casco de oro", "Pechera de oro", "Pantalones de oro", "Botas de oro", "Casco de cristal dracónico", "Pechera de cristal dracónico", "Pantalones de cristal dracónico", "Botas de cristal dracónico", "Casco de cristal lunar", "Pechera de cristal lunar", "Pantalones de cristal lunar", "Botas de cristal lunar", "Casco arcano", "Pechera arcana", "Pantalones arcanos", "Botas arcanas", "Casco de obsidiana", "Pechera de obsidiana", "Pantalones de obsidiana", "Botas de obsidiana"]]
		]
		var materiales_ya_mostrados_v200: Dictionary = {}
		var hay_objetos_v200 = false
		for grupo_mochila_v200 in grupos_mochila_v200:
			for material_listado_v223 in grupo_mochila_v200[1]:
				materiales_ya_mostrados_v200[str(material_listado_v223)] = true
			if filtro_inventario_categoria_v223 != "TODO" and filtro_inventario_categoria_v223 != str(grupo_mochila_v200[0]):
				continue
			var grilla_grupo_v200 = GridContainer.new()
			grilla_grupo_v200.columns = 4
			grilla_grupo_v200.add_theme_constant_override("h_separation", 7)
			grilla_grupo_v200.add_theme_constant_override("v_separation", 7)
			var titulo_grupo_v200 = Label.new()
			titulo_grupo_v200.text = str(grupo_mochila_v200[0])
			titulo_grupo_v200.add_theme_font_size_override("font_size", 13)
			titulo_grupo_v200.add_theme_color_override("font_color", Color("#d8c39a"))
			lista.add_child(titulo_grupo_v200)
			var cantidad_grupo_v200 = 0
			for material in grupo_mochila_v200[1]:
				materiales_ya_mostrados_v200[str(material)] = true
				var cantidad = int(inventario.get(material, 0))
				if cantidad <= 0:
					continue
				cantidad_grupo_v200 += 1
				hay_objetos_v200 = true
				var tarjeta_objeto_v200 = Button.new()
				tarjeta_objeto_v200.custom_minimum_size = Vector2(135, 66)
				tarjeta_objeto_v200.text = "%s\n%s\n× %d" % [_icono_inventario_v139(str(material)), ("Carne cruda" if material == "Carne" else str(material)), cantidad]
				tarjeta_objeto_v200.add_theme_font_size_override("font_size", 11)
				var estilo_objeto_v200 = StyleBoxFlat.new()
				estilo_objeto_v200.bg_color = Color("#26363e")
				estilo_objeto_v200.border_color = Color("#6e816d")
				estilo_objeto_v200.set_border_width_all(1)
				estilo_objeto_v200.set_corner_radius_all(6)
				tarjeta_objeto_v200.add_theme_stylebox_override("normal", estilo_objeto_v200)
				var estilo_hover_v200 = estilo_objeto_v200.duplicate() as StyleBoxFlat
				estilo_hover_v200.bg_color = Color("#344943")
				estilo_hover_v200.border_color = Color("#d2ad65")
				tarjeta_objeto_v200.add_theme_stylebox_override("hover", estilo_hover_v200)
				grilla_grupo_v200.add_child(tarjeta_objeto_v200)
				tarjeta_objeto_v200.pressed.connect(mostrar_detalle_inventario_v139.bind(str(material), detalle_objeto))
			if cantidad_grupo_v200 > 0:
				lista.add_child(grilla_grupo_v200)
		var extras_v200: Array[String] = []
		for material in inventario.keys():
			if int(inventario.get(material, 0)) > 0 and not materiales_ya_mostrados_v200.has(str(material)):
				extras_v200.append(str(material))
		if not extras_v200.is_empty():
			var titulo_extras_v200 = Label.new()
			titulo_extras_v200.text = "OTROS OBJETOS"
			titulo_extras_v200.add_theme_font_size_override("font_size", 13)
			titulo_extras_v200.add_theme_color_override("font_color", Color("#d8c39a"))
			lista.add_child(titulo_extras_v200)
			var grilla_extras_v200 = GridContainer.new()
			grilla_extras_v200.columns = 4
			grilla_extras_v200.add_theme_constant_override("h_separation", 7)
			grilla_extras_v200.add_theme_constant_override("v_separation", 7)
			lista.add_child(grilla_extras_v200)
			for material in extras_v200:
				var tarjeta_extra_v200 = Button.new()
				tarjeta_extra_v200.custom_minimum_size = Vector2(135, 66)
				tarjeta_extra_v200.text = "%s\n%s\n× %d" % [_icono_inventario_v139(material), material, int(inventario.get(material, 0))]
				grilla_extras_v200.add_child(tarjeta_extra_v200)
				tarjeta_extra_v200.pressed.connect(mostrar_detalle_inventario_v139.bind(material, detalle_objeto))
		if not hay_objetos_v200:
			var vacio_mochila_v200 = Label.new()
			vacio_mochila_v200.text = "No hay objetos en esta categoría." if filtro_inventario_categoria_v223 != "TODO" else "Tu mochila está vacía. Explorá y recolectá recursos."
			lista.add_child(vacio_mochila_v200)
		var titulo_herramientas_v200 = Label.new()
		titulo_herramientas_v200.text = "ARMAS Y HERRAMIENTAS EQUIPABLES"
		titulo_herramientas_v200.add_theme_font_size_override("font_size", 14)
		titulo_herramientas_v200.add_theme_color_override("font_color", Color("#d8c39a"))
		lista.add_child(titulo_herramientas_v200)
		var grilla_herramientas_v200 = GridContainer.new()
		grilla_herramientas_v200.columns = 3
		grilla_herramientas_v200.add_theme_constant_override("h_separation", 7)
		grilla_herramientas_v200.add_theme_constant_override("v_separation", 7)
		lista.add_child(grilla_herramientas_v200)
		for herramienta_v200 in herramientas:
			var boton_herramienta_v200 = Button.new()
			boton_herramienta_v200.text = ("✓ " if str(herramienta_v200) == equipado else "") + str(herramienta_v200)
			boton_herramienta_v200.custom_minimum_size = Vector2(135, 42)
			grilla_herramientas_v200.add_child(boton_herramienta_v200)
			boton_herramienta_v200.pressed.connect(seleccionar.bind(str(herramienta_v200)))

		var titulo_armaduras_v203 = Label.new()
		titulo_armaduras_v203.text = "EQUIPAR ARMADURAS"
		titulo_armaduras_v203.add_theme_font_size_override("font_size", 14)
		titulo_armaduras_v203.add_theme_color_override("font_color", Color("#d8c39a"))
		lista.add_child(titulo_armaduras_v203)
		var grilla_armaduras_v203 = GridContainer.new()
		grilla_armaduras_v203.columns = 3
		grilla_armaduras_v203.add_theme_constant_override("h_separation", 7)
		grilla_armaduras_v203.add_theme_constant_override("v_separation", 7)
		lista.add_child(grilla_armaduras_v203)
		for pieza_armadura_v203 in datos_armadura_v203.keys():
			var cantidad_armadura_v203 = int(inventario.get(pieza_armadura_v203, 0))
			if cantidad_armadura_v203 <= 0:
				continue
			var boton_armadura_v203 = Button.new()
			boton_armadura_v203.text = "Equipar " + str(pieza_armadura_v203) + " ×" + str(cantidad_armadura_v203)
			boton_armadura_v203.custom_minimum_size = Vector2(155, 42)
			grilla_armaduras_v203.add_child(boton_armadura_v203)
			boton_armadura_v203.pressed.connect(equipar_armadura_v203.bind(str(pieza_armadura_v203)))

		var titulo_consumibles = Label.new()
		titulo_consumibles.text = "CONSUMIBLES"
		titulo_consumibles.add_theme_font_size_override("font_size", 14)
		titulo_consumibles.add_theme_color_override("font_color", Color("#d8c39a"))
		lista.add_child(titulo_consumibles)

		var consumibles = HBoxContainer.new()
		consumibles.add_theme_constant_override("separation", 6)
		lista.add_child(consumibles)
		var acciones_consumibles = [
			["Comer carne cruda", "Carne"],
			["Comer cocida", "Carne cocida"],
			["Comer bayas", "Bayas"],
			["Beber agua", "Agua"],
			["Poción curativa", "Poción curativa"]
		]
		for accion in acciones_consumibles:
			var boton_consumible = Button.new()
			boton_consumible.text = str(accion[0])
			boton_consumible.custom_minimum_size = Vector2(108, 42)
			boton_consumible.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			boton_consumible.add_theme_font_size_override("font_size", 10)
			var recurso_consumible = str(accion[1])
			boton_consumible.disabled = int(inventario.get(recurso_consumible, 0)) <= 0
			if recurso_consumible in ["Carne", "Carne cocida", "Bayas"]:
				boton_consumible.disabled = boton_consumible.disabled or hambre >= 99.0
			elif recurso_consumible == "Agua":
				boton_consumible.disabled = boton_consumible.disabled or sed >= 99.0
			else:
				boton_consumible.disabled = boton_consumible.disabled or vida >= vida_max - 0.5
			consumibles.add_child(boton_consumible)
			boton_consumible.pressed.connect(usar_consumible.bind(recurso_consumible))

		for objeto in ["Mesa de carpintería", "Mesa de construcción", "Yunque", "Puerta", "Pared", "Suelo", "Fogata", "Horno", "Escalera de madera", "Escalera de cuerda", "Puente de madera", "Puente colgante", "Altar de Vínculo"]:
			if int(inventario.get(objeto, 0)) > 0:
				var boton_colocar = Button.new()
				boton_colocar.text = "Colocar " + objeto
				lista.add_child(boton_colocar)
				boton_colocar.pressed.connect(colocar.bind(objeto))
	elif nombre == "Fabricación" or nombre == "Carpintería" or nombre == "Yunque" or nombre == "Construcción":
		var explicacion_v200 = Label.new()
		explicacion_v200.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if nombre == "Fabricación":
			explicacion_v200.text = "ESTACIONES DE TRABAJO\nFabricá una estación. Después acercate a ella para ver sus recetas específicas."
		elif nombre == "Carpintería":
			explicacion_v200.text = "MESA DE CARPINTERÍA\nHerramientas de madera, antorchas, espadas sencillas y equipo de supervivencia."
		elif nombre == "Yunque":
			explicacion_v200.text = "YUNQUE\nHerramientas metálicas, espadas de minerales y cristales, armaduras completas y objetos arcanos."
		else:
			explicacion_v200.text = "MESA DE CONSTRUCCIÓN\nPiezas para levantar y ampliar tu refugio."
		lista.add_child(explicacion_v200)
		var grupos_recetas_v200: Array = []
		if nombre == "Fabricación":
			grupos_recetas_v200 = [
				["ESTACIONES", ["Mesa de carpintería", "Yunque", "Mesa de construcción"]],
				["PUNTO DE RESTAURACIÓN", ["Altar de Vínculo"]]
			]
		elif nombre == "Carpintería":
			grupos_recetas_v200 = [
				["HERRAMIENTAS", ["Pico madera", "Hacha madera", "Pala", "Antorcha"]],
				["ESPADAS Y ARMAS A DISTANCIA", ["Espada de madera", "Arco", "Flechas x5"]],
				["SUPERVIVENCIA Y NAVEGACIÓN", ["Barco", "Chaleco salvavidas", "Aletas", "Poción curativa"]]
			]
		elif nombre == "Yunque":
			grupos_recetas_v200 = [
				["HERRAMIENTAS DE PIEDRA Y HIERRO", ["Pico piedra", "Pico hierro", "Hacha piedra", "Hacha hierro"]],
				["ESPADAS", ["Espada de piedra", "Espada de cobre", "Espada de hierro", "Espada de oro", "Espada de cristal dracónico", "Espada de cristal lunar", "Espada arcana", "Espada de obsidiana"]],
				["OBJETOS ARCANOS", ["Báculo arcano", "Amuleto de protección"]],
				["ARMADURAS DE COBRE Y HIERRO", ["Casco de cobre", "Pechera de cobre", "Pantalones de cobre", "Botas de cobre", "Casco de hierro", "Pechera de hierro", "Pantalones de hierro", "Botas de hierro"]],
				["ARMADURAS AVANZADAS", ["Casco de oro", "Pechera de oro", "Pantalones de oro", "Botas de oro", "Casco de cristal dracónico", "Pechera de cristal dracónico", "Pantalones de cristal dracónico", "Botas de cristal dracónico", "Casco de cristal lunar", "Pechera de cristal lunar", "Pantalones de cristal lunar", "Botas de cristal lunar", "Casco arcano", "Pechera arcana", "Pantalones arcanos", "Botas arcanas", "Casco de obsidiana", "Pechera de obsidiana", "Pantalones de obsidiana", "Botas de obsidiana"]]
			]
		else:
			grupos_recetas_v200 = [
				["PIEZAS DEL REFUGIO", ["Puerta", "Pared", "Suelo", "Fogata", "Horno"]],
				["ESCALERAS Y CONEXIONES", ["Cuerda x2", "Escalera de madera", "Escalera de cuerda", "Puente de madera", "Puente colgante"]]
			]
		for grupo_v200 in grupos_recetas_v200:
			var titulo_grupo_v200 = Label.new()
			titulo_grupo_v200.text = str(grupo_v200[0])
			titulo_grupo_v200.add_theme_font_size_override("font_size", 15)
			titulo_grupo_v200.add_theme_color_override("font_color", Color("#d8c39a"))
			lista.add_child(titulo_grupo_v200)
			var recetas_grupo_v200: Array = grupo_v200[1]
			for receta_v200 in recetas_grupo_v200:
				var receta = str(receta_v200)
				if not recetas.has(receta) or not desbloqueados.has(receta):
					continue
				var partes_v200: Array[String] = []
				for material in recetas[receta]:
					partes_v200.append(str(recetas[receta][material]) + " " + str(material))
				var nombre_boton_v200 = "Altar de Vínculo — Punto de restauración" if receta == "Altar de Vínculo" else receta
				var boton_v200 = Button.new()
				boton_v200.text = nombre_boton_v200 + "\n" + ", ".join(partes_v200)
				boton_v200.custom_minimum_size = Vector2(0, 48)
				boton_v200.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				boton_v200.add_theme_font_size_override("font_size", 12)
				boton_v200.disabled = not puede_fabricar(receta)
				lista.add_child(boton_v200)
				boton_v200.pressed.connect(fabricar.bind(receta))

	elif nombre == "Cofre":
		var descripcion_cofre = Label.new()
		descripcion_cofre.text = "CONTENIDO DEL COFRE\nElegí qué objetos guardar en tu inventario."
		descripcion_cofre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista.add_child(descripcion_cofre)
		var botin: Dictionary = cofre_actual.get_meta("botin", {}) if is_instance_valid(cofre_actual) else {}
		if botin.is_empty():
			var vacio = Label.new()
			vacio.text = "El cofre está vacío."
			lista.add_child(vacio)
		else:
			for recurso in botin.keys():
				var boton_botin = Button.new()
				boton_botin.text = "Guardar %s x%d" % [recurso, int(botin[recurso])]
				lista.add_child(boton_botin)
				boton_botin.pressed.connect(retirar_botin.bind(str(recurso)))
		var cerrar_cofre = Button.new()
		cerrar_cofre.text = "Cerrar cofre"
		lista.add_child(cerrar_cofre)
		cerrar_cofre.pressed.connect(cerrar_menu)

	elif nombre == "Fogata":
		var descripcion = Label.new()
		descripcion.text = "Podés comer la carne cruda (+15 hambre) o cocinarla para recuperar más hambre (+40)."
		descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista.add_child(descripcion)
		var cocinar = Button.new()
		cocinar.text = "Cocinar 1 carne"
		cocinar.disabled = int(inventario.get("Carne", 0)) <= 0
		lista.add_child(cocinar)
		cocinar.pressed.connect(cocinar_carne)

	elif nombre == "Horno":
		var descripcion_horno_v231 = Label.new()
		descripcion_horno_v231.text = "HORNO DE COCINA\nConvertí carne cruda en carne cocida. Cada porción consume 1 carne cruda y 1 madera como combustible. La carne cocida recupera +40 de hambre."
		descripcion_horno_v231.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista.add_child(descripcion_horno_v231)
		var stock_horno_v231 = Label.new()
		stock_horno_v231.text = "Carne cruda: %d     Madera: %d     Carne cocida: %d" % [
			int(inventario.get("Carne", 0)),
			int(inventario.get("Madera", 0)),
			int(inventario.get("Carne cocida", 0))
		]
		lista.add_child(stock_horno_v231)
		var cocinar_horno_v231 = Button.new()
		cocinar_horno_v231.text = "Cocinar 1 carne"
		cocinar_horno_v231.disabled = int(inventario.get("Carne", 0)) <= 0 or int(inventario.get("Madera", 0)) <= 0
		lista.add_child(cocinar_horno_v231)
		cocinar_horno_v231.pressed.connect(cocinar_carne_en_horno_v231)

	elif nombre == "Herramientas":
		for herramienta in herramientas:
			var boton = Button.new()
			boton.text = herramienta
			lista.add_child(boton)
			boton.pressed.connect(seleccionar.bind(herramienta))

	elif nombre == "Vendedor":
		if is_instance_valid(objetivo_venta) and bool(objetivo_venta.get_meta("vendedor_isla", false)):
			var nombre_comercio = str(objetivo_venta.get_meta("nombre_comercio", "Mercader"))
			var tipo_comercio = str(objetivo_venta.get_meta("tipo_comercio", "campesino"))
			var presentacion = Label.new()
			presentacion.text = nombre_comercio + "\nIntercambiá oro minado por productos especiales."
			presentacion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lista.add_child(presentacion)
			var saldo_oro = Label.new()
			saldo_oro.text = "Oro disponible: " + str(int(inventario.get("Oro", 0)))
			lista.add_child(saldo_oro)
			for oferta in catalogo_vendedor(tipo_comercio):
				var nombre_item = str(oferta["nombre"])
				var cantidad_item = int(oferta["cantidad"])
				var coste_item = int(oferta["oro"])
				var boton_oferta = Button.new()
				boton_oferta.text = "%s x%d — %d oro" % [nombre_item, cantidad_item, coste_item]
				boton_oferta.disabled = int(inventario.get("Oro", 0)) < coste_item or recompensa_ya_obtenida(nombre_item)
				lista.add_child(boton_oferta)
				boton_oferta.pressed.connect(comprar_articulo_isla.bind(nombre_item, cantidad_item, coste_item))
		else:
			var saldo = Label.new()
			saldo.text = "Monedas disponibles: " + str(monedas)
			lista.add_child(saldo)
			for tipo in ["Fuerza", "Vida", "Espada", "Lanza", "Arco"]:
				var precio = 30 + int(mejoras.get(tipo, 0)) * 15
				if tipo == "Fuerza":
					precio = 25 + fuerza * 10
				elif tipo == "Vida":
					precio = 40
				var boton = Button.new()
				boton.text = "Mejorar " + tipo + " - " + str(precio) + " monedas"
				boton.disabled = monedas < precio
				lista.add_child(boton)
				boton.pressed.connect(comprar_mejora.bind(tipo))

	var cerrar = Button.new()
	cerrar.text = "Cerrar"
	lista.add_child(cerrar)
	cerrar.pressed.connect(cerrar_menu)


func _icono_inventario_v139(nombre: String) -> String:
	match nombre:
		"Madera": return "MADERA"
		"Piedra", "Hierro", "Oro", "Obsidiana": return "MINERAL"
		"Fibra", "Cuerda", "Cuero", "Plumas": return "MATERIAL"
		"Carne", "Carne cocida", "Pescado", "Bayas", "Hongos": return "COMIDA"
		"Agua", "Poción curativa", "Hierbas medicinales": return "POCIÓN"
		"Flechas": return "MUNICIÓN"
		"Cristal dracónico", "Cristal lunar", "Esencia arcana", "Perlas", "Flores lunares": return "RARO"
		_: return "OBJETO"


func mostrar_detalle_inventario_v139(nombre: String, etiqueta: Label):
	if etiqueta == null or not is_instance_valid(etiqueta):
		return
	etiqueta.text = "%s  ·  CANTIDAD: %d\n%s" % [
		nombre.to_upper(),
		int(inventario.get(nombre, 0)),
		_descripcion_inventario_v139(nombre)
	]


func _descripcion_inventario_v139(nombre: String) -> String:
	match nombre:
		"Madera": return "Material básico para herramientas, refugios y estaciones."
		"Piedra": return "Mineral básico para herramientas y construcciones."
		"Hierro": return "Metal para fabricar herramientas y armas resistentes."
		"Oro": return "Recurso valioso para intercambios."
		"Cuero": return "Material obtenido de animales; útil para equipo."
		"Carne", "Carne cocida", "Pescado", "Bayas": return "Alimento para recuperar hambre."
		"Agua": return "Bebida para recuperar sed."
		"Cristal dracónico", "Cristal lunar", "Esencia arcana": return "Recurso raro para fabricación avanzada."
		_: return "Recurso de supervivencia y fabricación."


func seleccionar(nombre: String):
	equipar(nombre)
	cerrar_menu()


func cerrar_menu():
	if menu == "Horno" and is_instance_valid(objetivo_horno_v231):
		_animar_horno_v231(objetivo_horno_v231, false)
	menu = ""
	estacion_fabricacion = ""
	panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func crear_modelo_mesa_carpinteria(pieza: Node3D):
	pieza.set_meta("mesa_carpinteria", true)
	# Encimera gruesa con cuatro patas reforzadas y travesaños inferiores.
	caja(pieza, Vector3(2.45, 0.22, 1.55), Vector3(0, 1.12, 0), Color("#8e6039"), true)
	caja(pieza, Vector3(2.30, 0.10, 1.40), Vector3(0, 1.27, 0), Color("#b17a47"))
	for x_local in [-1.02, 1.02]:
		for z_local in [-0.58, 0.58]:
			caja(pieza, Vector3(0.18, 1.08, 0.18), Vector3(x_local, 0.55, z_local), Color("#63442d"), true)
		caja(pieza, Vector3(0.12, 0.22, 1.14), Vector3(x_local, 0.44, 0), Color("#765037"))
	caja(pieza, Vector3(2.12, 0.16, 0.13), Vector3(0, 0.43, 0.58), Color("#6d4a31"))
	# Estante inferior con tablones de reserva.
	caja(pieza, Vector3(1.85, 0.12, 0.82), Vector3(0, 0.34, 0), Color("#795438"))
	for i in range(3):
		caja(pieza, Vector3(0.58, 0.13, 0.18), Vector3(-0.55 + i * 0.55, 0.47, 0.05), Color("#a8794a"))
	# Tornillo de banco, tablón, serrucho y martillo como piezas diferenciadas.
	caja(pieza, Vector3(0.44, 0.18, 0.26), Vector3(-0.82, 1.43, -0.42), Color("#4c5961"))
	caja(pieza, Vector3(0.12, 0.11, 0.62), Vector3(-0.82, 1.55, -0.42), Color("#9ba5aa"))
	caja(pieza, Vector3(0.20, 0.10, 0.92), Vector3(0.42, 1.43, 0.16), Color("#c39661"))
	var serrucho = caja(pieza, Vector3(0.12, 0.035, 0.72), Vector3(0.72, 1.43, -0.35), Color("#aeb9c0"))
	serrucho.rotation.y = -0.35
	caja(pieza, Vector3(0.13, 0.10, 0.38), Vector3(0.88, 1.49, 0.36), Color("#755035"))
	caja(pieza, Vector3(0.40, 0.12, 0.18), Vector3(0.88, 1.59, 0.36), Color("#929ba3"))
	var cartel = Label3D.new()
	cartel.text = "CARPINTERÍA  [E]"
	cartel.position = Vector3(0, 2.05, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 24
	cartel.modulate = Color("#f0d2a0")
	pieza.add_child(cartel)


func crear_modelo_mesa_construccion_v103(pieza: Node3D):
	pieza.set_meta("mesa_construccion", true)
	# Mesa robusta de armado, con travesaños, soga enrollada y tablones.
	caja(pieza, Vector3(2.65, 0.24, 1.72), Vector3(0, 1.12, 0), Color("#795033"), true)
	caja(pieza, Vector3(2.48, 0.10, 1.55), Vector3(0, 1.29, 0), Color("#a87545"))
	for x_local in [-1.10, 1.10]:
		for z_local in [-0.62, 0.62]:
			caja(pieza, Vector3(0.18, 1.06, 0.18), Vector3(x_local, 0.55, z_local), Color("#573b2a"), true)
		caja(pieza, Vector3(0.12, 0.18, 1.18), Vector3(x_local, 0.42, 0), Color("#67452e"))
	# Tablones y una escuadra de medición.
	for i in range(3):
		caja(pieza, Vector3(0.68, 0.12, 0.22), Vector3(-0.55 + float(i) * 0.56, 1.43, -0.23), Color("#c18b53"))
	caja(pieza, Vector3(0.12, 0.08, 0.92), Vector3(0.88, 1.42, 0.28), Color("#b8bfc0"))
	# Bobina visual de cuerda.
	for i in range(5):
		var aro = crear_cilindro_visual(pieza, Vector3(-0.78, 1.48 + float(i) * 0.055, -0.45), 0.25, 0.25, 0.045, Color("#c2a16b"), 12)
		aro.rotation.x = PI * 0.5
	var cartel = Label3D.new()
	cartel.text = "CONSTRUCCIÓN  [E]"
	cartel.position = Vector3(0, 2.05, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 22
	cartel.modulate = Color("#e9d2a8")
	pieza.add_child(cartel)


func crear_modelo_yunque(pieza: Node3D):
	pieza.set_meta("yunque", true)
	# Pedestal pesado, bloque de hierro, mesa superior y cuerno de forja.
	caja(pieza, Vector3(1.62, 0.40, 1.18), Vector3(0, 0.30, 0), Color("#514b48"), true)
	caja(pieza, Vector3(1.12, 0.90, 0.82), Vector3(0, 0.90, 0), Color("#555d65"), true)
	caja(pieza, Vector3(1.72, 0.28, 1.02), Vector3(0, 1.42, 0), Color("#78838b"), true)
	caja(pieza, Vector3(0.90, 0.22, 0.78), Vector3(0, 1.65, 0), Color("#a6b0b7"))
	caja(pieza, Vector3(0.50, 0.20, 0.62), Vector3(0, 1.82, 0), Color("#c3cbd0"))
	var cuerno = caja(pieza, Vector3(0.46, 0.17, 0.56), Vector3(0.46, 1.72, -0.02), Color("#b7c0c6"))
	cuerno.rotation.y = -0.16
	# Martillo y tenazas descansan a un lado del yunque.
	caja(pieza, Vector3(0.10, 0.58, 0.10), Vector3(-0.60, 1.72, 0.30), Color("#805637"))
	caja(pieza, Vector3(0.42, 0.17, 0.22), Vector3(-0.60, 2.02, 0.30), Color("#aeb6bc"))
	caja(pieza, Vector3(0.08, 0.48, 0.08), Vector3(0.63, 1.73, 0.40), Color("#765136"))
	# Brasero lateral apagado; se enciende visualmente para dar identidad a la forja.
	caja(pieza, Vector3(0.62, 0.44, 0.62), Vector3(-1.22, 0.42, -0.10), Color("#46494c"), true)
	caja(pieza, Vector3(0.48, 0.12, 0.48), Vector3(-1.22, 0.70, -0.10), Color("#292b2e"))
	esfera(pieza, Vector3(-1.22, 0.82, -0.10), Vector3(0.35, 0.22, 0.35), Color("#d65e2f"))
	var luz_forja = OmniLight3D.new()
	luz_forja.position = Vector3(-1.22, 1.15, -0.10)
	luz_forja.light_color = Color("#ff8a42")
	luz_forja.light_energy = 1.0
	luz_forja.omni_range = 5.5
	pieza.add_child(luz_forja)
	var cartel = Label3D.new()
	cartel.text = "YUNQUE  [E]"
	cartel.position = Vector3(0, 2.45, 0)
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.font_size = 24
	cartel.modulate = Color("#d6e0e7")
	pieza.add_child(cartel)



# V231: horno medieval GLB de cocina; respaldo visual y colision si el archivo todavía no está instalado.
func crear_modelo_horno_v231(pieza: StaticBody3D) -> void:
	pieza.name = "Horno_Cocina_V231"
	pieza.set_meta("horno_cocina_v231", true)

	var ruta_horno_v231 = _buscar_glb_por_alias_v196([
		"range-and-oven", "medieval-range-and-oven", "stone-cooking-range",
		"cooking-range", "range-oven", "horno"
	], "horno")
	var modelo_horno_v231: Node3D = null
	if not ruta_horno_v231.is_empty():
		modelo_horno_v231 = _poner_glb_visual_v144(
			pieza, ruta_horno_v231, "Modelo_Horno_GLb_V231",
			Vector3.ZERO, Vector3(2.05, 2.76, 1.07), 0.0
		)
	if modelo_horno_v231 == null:
		push_warning("V231: no se encontró Range And Oven.glb. Se usa un horno medieval provisional.")
		var piedra_horno_v231 = Color("#82796d")
		var piedra_borde_v231 = Color("#b1a18a")
		caja(pieza, Vector3(1.95, 0.28, 1.25), Vector3(0, 0.14, 0), Color("#4d4944"))
		caja(pieza, Vector3(1.72, 1.48, 1.08), Vector3(0, 1.02, 0), piedra_horno_v231)
		caja(pieza, Vector3(1.84, 0.18, 1.16), Vector3(0, 1.84, 0), piedra_borde_v231)
		# Chimenea de mampostería y remate de piedra.
		caja(pieza, Vector3(0.62, 0.82, 0.62), Vector3(0, 2.33, -0.18), Color("#655e56"))
		caja(pieza, Vector3(0.82, 0.16, 0.82), Vector3(0, 2.82, -0.18), piedra_borde_v231)
		# Boca del horno, borde de piedra y brasas emisivas.
		caja(pieza, Vector3(0.86, 0.72, 0.08), Vector3(0, 0.93, 0.57), Color("#332923"))
		for x_borde_horno_v231 in [-0.50, 0.50]:
			caja(pieza, Vector3(0.16, 0.88, 0.16), Vector3(x_borde_horno_v231, 0.98, 0.60), piedra_borde_v231)
		caja(pieza, Vector3(1.12, 0.16, 0.16), Vector3(0, 1.40, 0.60), piedra_borde_v231)
		var brasas_horno_v231 = esfera(
			pieza, Vector3(0, 0.80, 0.64),
			Vector3(0.50, 0.20, 0.06), Color("#f07832")
		)
		var material_brasas_v231 = StandardMaterial3D.new()
		material_brasas_v231.albedo_color = Color("#f07832")
		material_brasas_v231.emission_enabled = true
		material_brasas_v231.emission = Color("#ff6b2e")
		material_brasas_v231.emission_energy_multiplier = 1.2
		brasas_horno_v231.material_override = material_brasas_v231
		# Olla sencilla sobre la encimera.
		crear_cilindro_visual(pieza, Vector3(0.42, 2.02, 0.12), 0.24, 0.30, 0.30, Color("#41484c"), 10)
		var tapa_olla_v231 = esfera(pieza, Vector3(0.42, 2.19, 0.12), Vector3(0.26, 0.08, 0.26), Color("#858d91"))
		tapa_olla_v231.material_override = obtener_material_visual(Color("#858d91"))

	var colision_horno_v231 = CollisionShape3D.new()
	colision_horno_v231.name = "Colision_Horno_V231"
	var forma_horno_v231 = BoxShape3D.new()
	forma_horno_v231.size = Vector3(1.90, 2.55, 1.12)
	colision_horno_v231.shape = forma_horno_v231
	colision_horno_v231.position.y = 1.275
	pieza.add_child(colision_horno_v231)

	var luz_horno_v231 = OmniLight3D.new()
	luz_horno_v231.name = "Luz_Boca_Horno_V231"
	luz_horno_v231.position = Vector3(0.0, 0.95, 0.78)
	luz_horno_v231.light_color = Color("#ff8b4b")
	luz_horno_v231.light_energy = 0.62
	luz_horno_v231.omni_range = 4.5
	luz_horno_v231.shadow_enabled = false
	pieza.add_child(luz_horno_v231)

	var cartel_horno_v231 = Label3D.new()
	cartel_horno_v231.text = "HORNO DE COCINA\nE"
	cartel_horno_v231.position = Vector3(0.0, 2.98, 0.0)
	cartel_horno_v231.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_horno_v231.font_size = 22
	cartel_horno_v231.modulate = Color("#f0d2a0")
	pieza.add_child(cartel_horno_v231)
	print("ECLIPSE V231: horno creado | GLB=", ruta_horno_v231 if not ruta_horno_v231.is_empty() and modelo_horno_v231 != null else "respaldo procedural")


func _on_escalera_body_entered_v103(cuerpo: Node3D):
	if cuerpo == jugador:
		en_escalera_v103 = true


func _on_escalera_body_exited_v103(cuerpo: Node3D):
	if cuerpo == jugador:
		en_escalera_v103 = false


func crear_escalera_colocable_v103(pieza: StaticBody3D, de_cuerda: bool):
	var madera = Color("#84552f")
	var cuerda = Color("#c4a06a") if de_cuerda else madera
	var radio = 0.055 if de_cuerda else 0.075
	var alto = 4.2
	# Dos largueros inclinados ligeramente hacia la pared.
	crear_rama_visual(pieza, Vector3(-0.52, 0.0, 0.18), Vector3(-0.52, alto, -0.18), radio, cuerda)
	crear_rama_visual(pieza, Vector3(0.52, 0.0, 0.18), Vector3(0.52, alto, -0.18), radio, cuerda)
	for i in range(13):
		var y = 0.25 + float(i) * 0.31
		if de_cuerda:
			crear_rama_visual(pieza, Vector3(-0.50, y, 0.0), Vector3(0.50, y, 0.0), 0.045, Color("#b99560"))
		else:
			caja(pieza, Vector3(1.02, 0.09, 0.12), Vector3(0, y, 0), Color("#a57443"))
	# Trigger de escalada: no es un bloque sólido, el personaje sube con W y baja con S.
	var zona = Area3D.new()
	zona.name = "ZonaEscalada_V103"
	zona.collision_layer = 0
	zona.collision_mask = 1
	zona.monitoring = true
	zona.monitorable = false
	var forma_zona = CollisionShape3D.new()
	var caja_zona = BoxShape3D.new()
	caja_zona.size = Vector3(1.55, 4.35, 1.55)
	forma_zona.shape = caja_zona
	zona.add_child(forma_zona)
	zona.position = Vector3(0, 2.1, 0.25)
	pieza.add_child(zona)
	zona.body_entered.connect(_on_escalera_body_entered_v103)
	zona.body_exited.connect(_on_escalera_body_exited_v103)


func crear_puente_colocable_v103(pieza: StaticBody3D, colgante: bool):
	var ancho = 3.2
	var largo = 5.2
	# La losa de tablones tiene colisión continua: no se cae entre las tablas.
	caja(pieza, Vector3(ancho, 0.22, largo), Vector3(0, 0.17, 0), Color("#765033"), true)
	for i in range(15):
		var z = -2.42 + float(i) * 0.345
		var tono = Color("#a87849") if i % 2 == 0 else Color("#8c603b")
		caja(pieza, Vector3(ancho - 0.12, 0.075, 0.29), Vector3(0, 0.315, z), tono)
	if colgante:
		# Postes y cuerdas laterales, con ligera caída entre apoyos.
		for x in [-1.42, 1.42]:
			for z in [-2.42, 2.42]:
				crear_rama_visual(pieza, Vector3(x, 0.28, z), Vector3(x, 1.38, z), 0.11, Color("#795237"))
			for i in range(10):
				var t0 = float(i) / 10.0
				var t1 = float(i + 1) / 10.0
				var z0 = lerpf(-2.42, 2.42, t0)
				var z1 = lerpf(-2.42, 2.42, t1)
				var y0 = 1.18 - 0.38 * sin(PI * t0)
				var y1 = 1.18 - 0.38 * sin(PI * t1)
				crear_rama_visual(pieza, Vector3(x, y0, z0), Vector3(x, y1, z1), 0.045, Color("#c7a574"))
	else:
		for x in [-1.42, 1.42]:
			for z in [-2.35, 2.35]:
				crear_rama_visual(pieza, Vector3(x, 0.26, z), Vector3(x, 0.92, z), 0.085, Color("#805535"))
			crear_rama_visual(pieza, Vector3(x, 0.90, -2.35), Vector3(x, 0.90, 2.35), 0.065, Color("#94643e"))


func colocar(nombre: String):
	if inventario.get(nombre, 0) <= 0:
		return

	var direccion = -camara.global_transform.basis.z
	direccion.y = 0
	direccion = direccion.normalized()
	var pos = jugador.global_position + direccion * 3
	pos.y = 0

	var pieza = StaticBody3D.new()
	pieza.position = pos
	pieza.rotation.y = atan2(-direccion.x, -direccion.z)
	if nombre in ["Escalera de madera", "Escalera de cuerda", "Puente de madera", "Puente colgante"]:
		pieza.position.y = jugador.global_position.y - 0.9
	pieza.set_meta("estructura_persistente_v139", nombre)
	add_child(pieza)

	if nombre == "Altar de Vínculo":
		if en_cueva or esta_en_agua(pos):
			pieza.queue_free()
			mostrar_aviso("El Altar de Vínculo necesita suelo firme y seco.")
			return
		crear_visual_altar_vinculo_v169(pieza)
		inventario[nombre] -= 1
		cerrar_menu()
		mostrar_aviso("Altar colocado. Apuntá al cristal y presioná E para vincular tu reaparición.")
		return

	if nombre in ["Mesa de carpintería", "Mesa de construcción", "Yunque", "Horno"]:
		if en_cueva or esta_en_agua(pos):
			pieza.queue_free()
			mostrar_aviso("Las estaciones necesitan suelo firme y seco.")
			return
		if nombre == "Mesa de carpintería":
			crear_modelo_mesa_carpinteria(pieza)
		elif nombre == "Mesa de construcción":
			crear_modelo_mesa_construccion_v103(pieza)
		elif nombre == "Yunque":
			crear_modelo_yunque(pieza)
		elif nombre == "Horno":
			crear_modelo_horno_v231(pieza)
		inventario[nombre] -= 1
		cerrar_menu()
		mostrar_aviso(nombre + " colocado. Acercate y presioná E para usarlo.")
		return

	match nombre:
		"Puerta":
			pieza.set_meta("puerta", true)
			pieza.set_meta("abierta", false)
			caja(pieza, Vector3(1.5, 2.2, 0.15),
				Vector3(0.75, 1.1, 0), Color("#94603b"), true)
		"Pared":
			caja(pieza, Vector3(3, 2.5, 0.2),
				Vector3(0, 1.25, 0), Color("#94603b"), true)
		"Suelo":
			caja(pieza, Vector3(3, 0.15, 3),
				Vector3(0, 0.1, 0), Color("#94603b"), true)
		"Escalera de madera":
			crear_escalera_colocable_v103(pieza, false)
		"Escalera de cuerda":
			crear_escalera_colocable_v103(pieza, true)
		"Puente de madera":
			crear_puente_colocable_v103(pieza, false)
		"Puente colgante":
			crear_puente_colocable_v103(pieza, true)
		"Fogata":
			pieza.set_meta("fogata", true)
			_crear_visual_fogata_glb_v144(pieza, 2.0, 6.0)
			registrar_peligro_fuego(pieza, 2.1, 10.0)

	inventario[nombre] -= 1
	cerrar_menu()
	if nombre in ["Escalera de madera", "Escalera de cuerda"]:
		mostrar_aviso(nombre + " colocada. W para subir, S para bajar y A/D para salir lateralmente.")
	elif nombre in ["Puente de madera", "Puente colgante"]:
		mostrar_aviso(nombre + " colocado. Cada tramo cubre unos 5 metros; podés unir varios.")
	else:
		mostrar_aviso(nombre + " colocado")




# V169: altar fabricable que establece un único punto de reaparición activo.
func crear_visual_altar_vinculo_v169(pieza: StaticBody3D) -> void:
	pieza.name = "Altar_De_Vinculo_V169"
	pieza.set_meta("altar_vinculo_v169", true)
	pieza.set_meta("altar_activo_v169", false)
	if not pieza.is_in_group("altares_vinculo_v169"):
		pieza.add_to_group("altares_vinculo_v169")

	# Volumen físico para poder apuntar al altar con el raycast de interacción.
	var colision_altar = CollisionShape3D.new()
	var forma_altar = BoxShape3D.new()
	forma_altar.size = Vector3(1.9, 2.6, 1.9)
	colision_altar.shape = forma_altar
	colision_altar.position = Vector3(0, 1.3, 0)
	pieza.add_child(colision_altar)

	var base = MeshInstance3D.new()
	base.name = "Base_Altar_V169"
	var forma_base = CylinderMesh.new()
	forma_base.top_radius = 1.05
	forma_base.bottom_radius = 1.28
	forma_base.height = 0.42
	forma_base.radial_segments = 10
	base.mesh = forma_base
	var material_piedra = StandardMaterial3D.new()
	material_piedra.albedo_color = Color("#343f4b")
	material_piedra.roughness = 0.92
	base.material_override = material_piedra
	base.position.y = 0.21
	pieza.add_child(base)

	var aro = MeshInstance3D.new()
	aro.name = "Plataforma_Altar_V169"
	var forma_aro = CylinderMesh.new()
	forma_aro.top_radius = 0.92
	forma_aro.bottom_radius = 1.02
	forma_aro.height = 0.14
	forma_aro.radial_segments = 10
	aro.mesh = forma_aro
	var material_aro = StandardMaterial3D.new()
	material_aro.albedo_color = Color("#66717c")
	material_aro.roughness = 0.78
	aro.material_override = material_aro
	aro.position.y = 0.49
	pieza.add_child(aro)

	var cristal = MeshInstance3D.new()
	cristal.name = "Cristal_Vinculo_V169"
	var forma_cristal = CylinderMesh.new()
	forma_cristal.top_radius = 0.015
	forma_cristal.bottom_radius = 0.38
	forma_cristal.height = 1.38
	forma_cristal.radial_segments = 6
	cristal.mesh = forma_cristal
	var material_cristal = StandardMaterial3D.new()
	material_cristal.albedo_color = Color("#8fc8d6")
	material_cristal.roughness = 0.22
	material_cristal.metallic = 0.18
	material_cristal.emission_enabled = true
	material_cristal.emission = Color("#315b70")
	material_cristal.emission_energy_multiplier = 0.65
	cristal.material_override = material_cristal
	cristal.position = Vector3(0, 1.24, 0)
	pieza.add_child(cristal)

	var luz_altar = OmniLight3D.new()
	luz_altar.name = "Luz_Altar_V169"
	luz_altar.position = Vector3(0, 1.3, 0)
	luz_altar.light_color = Color("#70dfff")
	luz_altar.light_energy = 0.65
	luz_altar.omni_range = 6.0
	pieza.add_child(luz_altar)

	var cartel_altar = Label3D.new()
	cartel_altar.name = "Nombre_Altar_V169"
	cartel_altar.text = "ALTAR DE VÍNCULO"
	cartel_altar.position = Vector3(0, 2.35, 0)
	cartel_altar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel_altar.font_size = 26
	cartel_altar.pixel_size = 0.006
	cartel_altar.modulate = Color("#bfefff")
	pieza.add_child(cartel_altar)


func activar_altar_vinculo_v169(altar: Node3D) -> void:
	if altar == null or not is_instance_valid(altar) or not bool(altar.get_meta("altar_vinculo_v169", false)):
		return
	hay_altar_vinculo_activo_v169 = true
	posicion_altar_vinculo_activo_v169 = altar.global_position
	# Aparecemos a un costado del pedestal para no quedar dentro de su colisión.
	punto_reaparicion_v169 = altar.global_position + Vector3(2.6, 2.0, 0.0)
	_actualizar_estados_altares_v169()
	mostrar_aviso("¡Vínculo establecido! Si morís, reaparecerás junto a este altar.")
	actualizar_hud()


func _actualizar_estados_altares_v169() -> void:
	for altar in get_tree().get_nodes_in_group("altares_vinculo_v169"):
		if not (altar is Node3D) or not is_instance_valid(altar):
			continue
		var activo = hay_altar_vinculo_activo_v169 and altar.global_position.distance_to(posicion_altar_vinculo_activo_v169) < 0.35
		altar.set_meta("altar_activo_v169", activo)
		var cristal = altar.get_node_or_null("Cristal_Vinculo_V169") as MeshInstance3D
		if cristal != null and cristal.material_override is StandardMaterial3D:
			var material = cristal.material_override as StandardMaterial3D
			material.albedo_color = Color("#baf4ff") if activo else Color("#829aa6")
			material.emission = Color("#5bdcff") if activo else Color("#263b49")
			material.emission_energy_multiplier = 2.0 if activo else 0.45
		var luz_altar = altar.get_node_or_null("Luz_Altar_V169") as OmniLight3D
		if luz_altar != null:
			luz_altar.light_energy = 2.0 if activo else 0.45



# V124: búsqueda recursiva que también contempla un AnimationPlayer en la raíz del GLB.
func recopilar_animadores_fauna_v123(raiz: Node, salida: Array[AnimationPlayer]) -> void:
	if raiz is AnimationPlayer:
		var reproductor_raiz = raiz as AnimationPlayer
		if not salida.has(reproductor_raiz):
			salida.append(reproductor_raiz)
	for hijo in raiz.get_children():
		recopilar_animadores_fauna_v123(hijo, salida)


func activar_animacion_inicial_fauna_v123(raiz: Node) -> void:
	var reproductores: Array[AnimationPlayer] = []
	recopilar_animadores_fauna_v123(raiz, reproductores)
	for reproductor in reproductores:
		var reposo = ""
		for clip in reproductor.get_animation_list():
			var nombre = str(clip).to_lower()
			if ("idle" in nombre or "rest" in nombre or "reposo" in nombre) and not ("hitreact" in nombre or "headlow" in nombre):
				if reposo == "" or nombre == "idle" or nombre.ends_with("|idle"):
					reposo = str(clip)
		if reposo != "":
			var animacion = reproductor.get_animation(reposo)
			if animacion != null:
				animacion.loop_mode = Animation.LOOP_LINEAR
			reproductor.play(reposo)


# V55: modelos externos. Si falta un archivo o no es válido, se conserva el modelo anterior.
func poner_modelo_v55(padre: Node3D, archivo: String, tamano: Vector3) -> bool:
	var ruta = "res://assets/models/" + archivo
	if not ResourceLoader.exists(ruta):
		return false
	var escena = load(ruta) as PackedScene
	if escena == null:
		return false
	var instancia = escena.instantiate()
	if not (instancia is Node3D):
		instancia.free()
		return false
	var modelo = instancia as Node3D
	var pivote = Node3D.new()
	pivote.name = "ModeloExternoV55"
	padre.add_child(pivote)
	pivote.add_child(modelo)
	# Godot find_children() no incluye el nodo raíz. Algunos GLB, como
	# ciertos modelos de un solo objeto, tienen la malla directamente en la raíz.
	var mallas: Array[MeshInstance3D] = []
	if modelo is MeshInstance3D:
		mallas.append(modelo as MeshInstance3D)
	for nodo in modelo.find_children("*", "MeshInstance3D", true, false):
		mallas.append(nodo as MeshInstance3D)
	var limites = AABB()
	var primero = true
	for m in mallas:
		if m.mesh == null:
			continue
		var caja_local: AABB = pivote.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		if primero:
			limites = caja_local
			primero = false
		else:
			limites = limites.merge(caja_local)
	if primero or limites.size.y < 0.001 or limites.size.z < 0.001:
		pivote.queue_free()
		return false
	# Escala uniforme: mantiene las proporciones y apoya el modelo en el suelo.
	var factor = minf(tamano.y / limites.size.y, minf(tamano.x / maxf(limites.size.x, 0.001), tamano.z / limites.size.z))
	pivote.scale = Vector3.ONE * factor
	pivote.position = Vector3(-limites.get_center().x * factor, -limites.position.y * factor, -limites.get_center().z * factor)
	# V124: todos los modelos de fauna arrancan con reposo; el controlador
	# cambia luego a caminar o correr según la velocidad de cada animal.
	activar_animacion_inicial_fauna_v123(modelo)
	return true


func crear_animal(pos: Vector3, tipo_forzado: String = ""):
	var animal = CharacterBody3D.new()
	animal.collision_layer = 1
	animal.collision_mask = 1
	animal.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	animal.floor_snap_length = 0.18
	animal.safe_margin = 0.02
	animal.position = pos
	animal.set_meta("animal", true)
	animal.set_meta("vida", 28)
	animal.set_meta("vida_max", 28)
	var tipo = tipo_forzado
	if tipo in ["Yeti", "Dinosaurio"]:
		tipo = "Ciervo"
	if tipo == "":
		var roll = randf()
		if roll < 0.09:
			tipo = "Vaca"
		elif roll < 0.20:
			tipo = "Ciervo"
		elif roll < 0.30:
			tipo = "Conejo"
		elif roll < 0.39:
			tipo = "Jabali"
		elif roll < 0.48:
			tipo = "Lobo"
		elif roll < 0.57:
			tipo = "Zorro"
		elif roll < 0.64:
			tipo = "Ave"
		elif roll < 0.69:
			tipo = "Alpaca"
		elif roll < 0.74:
			tipo = "Caballo"
		elif roll < 0.78:
			tipo = "Burro"
		elif roll < 0.82:
			tipo = "Gallina"
		elif roll < 0.86:
			tipo = "Gato"
		elif roll < 0.90:
			tipo = "Perro"
		elif roll < 0.94:
			tipo = "Toro"
		elif roll < 0.97:
			tipo = "Rana"
		else:
			tipo = "Ciervo"
	animal.name = "Fauna_" + tipo
	animal.set_meta("tipo_animal", tipo)
	var vida_especie = 58 if tipo == "Toro" else (48 if tipo in ["Vaca", "Caballo", "Burro"] else 28)
	animal.set_meta("vida", vida_especie)
	animal.set_meta("vida_max", vida_especie)
	animal.set_meta("rumbo", Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized())
	animal.set_meta("cambio_rumbo", randf_range(1.0, 3.0))
	animal.set_meta("fase_movimiento", randf_range(0.0, TAU))
	animal.set_meta("reloj_ataque", randf_range(0.0, 1.0))
	animal.set_meta("altura_base", 0.0)
	animal.set_meta("hundiendo_v117", false)
	animal.set_meta("tiempo_hundiendo_v117", 0.0)
	animal.set_meta("impulso_empuje_v117", Vector3.ZERO)
	animal.set_meta("reloj_empuje_jugador_v125", 0.0)
	animal.set_meta("reloj_rumbo_seguro_fauna_v125", randf_range(0.0, 0.12))
	animal.set_meta("rumbo_seguro_fauna_v125", Vector3.ZERO)
	animal.set_meta("rumbo_deseado_agua_v125", Vector3.ZERO)
	add_child(animal)

	# V55: fauna externa; las colisiones y la IA siguen siendo las originales.
	var modelos = {
		"Vaca":"Cow.glb", "Ciervo":"Stag.glb", "Zorro":"Fox.glb", "Conejo":"Bunny.glb",
		"Alce":"Stag.glb", "Ave":"Pigeon.glb", "Alpaca":"Alpaca.glb",
		"Caballo":"Horse.glb", "Burro":"Donkey.glb", "Gallina":"Chicken.glb",
		"Gato":"Cat.glb", "Perro":"Husky.glb", "Toro":"Bull.glb",
		"Rana":"Frog.glb",
		"Jabali":"wild_boar.glb", "Lobo":"Wolf.glb"
	}
	var medidas = {
		"Vaca":Vector3(1.3,1.6,2.4), "Ciervo":Vector3(1.65,2.35,2.5),
		"Zorro":Vector3(0.8,1.0,1.8), "Conejo":Vector3(0.65,0.75,0.9),
		"Alce":Vector3(1.8,2.6,2.7), "Ave":Vector3(0.65,0.7,0.9),
		"Alpaca":Vector3(1.15,1.55,1.75), "Caballo":Vector3(1.55,2.1,2.7),
		"Burro":Vector3(1.25,1.75,2.3), "Gallina":Vector3(0.60,0.72,0.82),
		"Gato":Vector3(0.70,0.78,1.15), "Perro":Vector3(0.90,1.10,1.70),
		"Toro":Vector3(1.8,2.0,2.8), "Rana":Vector3(1.0,0.8,1.0),
		
		# Caja visual objetivo: ancho, alto y largo aproximados del jabalí.
		"Jabali":Vector3(1.4,1.15,1.8), "Lobo":Vector3(1.45,1.20,1.9)
	}
	if modelos.has(tipo) and poner_modelo_v55(animal, modelos[tipo], medidas[tipo]):
		# Los GLB de fauna de este paquete usan +Z como frente; el controlador
		# orienta el cuerpo hacia -Z. El pivote visual corrige ese eje sin tocar la IA.
		var pivote_visual_animal = animal.get_node_or_null("ModeloExternoV55") as Node3D
		if pivote_visual_animal != null:
			pivote_visual_animal.rotation.y = PI
		var col_externa = CollisionShape3D.new()
		var forma_externa = BoxShape3D.new()
		forma_externa.size = Vector3(medidas[tipo].x * 0.75, medidas[tipo].y * 0.8, medidas[tipo].z * 0.8)
		col_externa.shape = forma_externa
		col_externa.position.y = forma_externa.size.y * 0.5
		animal.add_child(col_externa)
		animales.append(animal)
		registrar_culling_visual(animal, 210.0)
		return

	# V54: si el GLB del lobo está instalado, usamos el modelo externo.
	# Si falta o no se puede cargar, continúa el modelo procedural anterior.
	if tipo == "Lobo" and crear_lobo_modelo_externo_v54(animal):
		return

	var color_cuerpo = Color("#9b7655")
	match tipo:
		"Ciervo": color_cuerpo = Color("#9b7655")
		"Conejo": color_cuerpo = Color("#b9b0a0")
		"Jabali": color_cuerpo = Color("#51413a")
		"Lobo": color_cuerpo = Color("#77716a")
		"Zorro": color_cuerpo = Color("#b66d35")
		"Ave", "Buho": color_cuerpo = Color("#454b50") if tipo == "Ave" else Color("#80664f")
		"Oso": color_cuerpo = Color("#49372d")
		"Alce": color_cuerpo = Color("#79583e")
		"Cabra montes": color_cuerpo = Color("#a49d8c")
		"Cocodrilo": color_cuerpo = Color("#4c6b4b")
		"Nutria": color_cuerpo = Color("#76513a")
		"Vaca": color_cuerpo = Color("#e4dfd2")

	if tipo == "Ciervo" or tipo == "Alce":
		var grande = tipo == "Alce"
		var escala = 1.35 if grande else 1.0
		esfera(animal, Vector3(0, 0.78 * escala, 0), Vector3(0.62, 0.78, 1.05) * escala, color_cuerpo)
		esfera(animal, Vector3(0, 1.18 * escala, -0.48 * escala), Vector3(0.38, 0.42, 0.42) * escala, color_cuerpo)
		esfera(animal, Vector3(0, 1.08 * escala, -0.78 * escala), Vector3(0.24, 0.22, 0.28) * escala, Color("#6e5140"))
		for x in [-0.16, 0.16]:
			esfera(animal, Vector3(x * escala, 0.42 * escala, -0.28 * escala), Vector3(0.13, 0.72, 0.14) * escala, Color("#594331"))
			esfera(animal, Vector3(x * escala, 1.55 * escala, -0.47 * escala), Vector3(0.09, 0.42, 0.09) * escala, Color("#765b3d"))
			esfera(animal, Vector3(x * 1.8 * escala, 1.85 * escala, -0.47 * escala), Vector3(0.28, 0.09, 0.09) * escala, Color("#765b3d"))
		if grande:
			for x in [-0.42, 0.42]:
				caja(animal, Vector3(0.10, 0.85, 0.10), Vector3(x, 2.05, -0.48), Color("#765b3d"))
				caja(animal, Vector3(0.62, 0.10, 0.10), Vector3(x * 1.5, 2.42, -0.48), Color("#765b3d"))
		esfera(animal, Vector3(0, 0.88 * escala, 0.58 * escala), Vector3(0.18, 0.24, 0.2) * escala, Color("#eee1c9"))
	elif tipo == "Vaca":
		# Silueta de vaca lechera: cuerpo robusto, pecho, cuello y cabeza separados.
		esfera(animal, Vector3(0, 0.94, 0.05), Vector3(0.82, 0.82, 1.36), Color("#eee9df"))
		esfera(animal, Vector3(0, 0.93, -0.54), Vector3(0.73, 0.77, 0.76), Color("#f0ebe0"))
		esfera(animal, Vector3(0, 1.23, -0.72), Vector3(0.46, 0.69, 0.48), Color("#e8e4db"))
		esfera(animal, Vector3(0, 1.62, -0.98), Vector3(0.43, 0.46, 0.48), Color("#eee9df"))
		esfera(animal, Vector3(0, 1.43, -1.24), Vector3(0.34, 0.23, 0.22), Color("#d7a99a"))
		esfera(animal, Vector3(0, 1.48, -1.36), Vector3(0.18, 0.075, 0.055), Color("#59413d"))
		# Manchas oscuras grandes, colocadas sobre ambos flancos.
		esfera(animal, Vector3(0.39, 1.08, -0.18), Vector3(0.11, 0.38, 0.40), Color("#302e2c"))
		esfera(animal, Vector3(-0.39, 1.12, 0.28), Vector3(0.11, 0.33, 0.43), Color("#302e2c"))
		esfera(animal, Vector3(0.18, 1.47, 0.45), Vector3(0.23, 0.11, 0.30), Color("#302e2c"))
		# Orejas abiertas y cuernos cortos.
		for lado in [-1.0, 1.0]:
			esfera(animal, Vector3(lado * 0.40, 1.70, -0.88), Vector3(0.30, 0.10, 0.18), Color("#e1d7c7"))
			crear_rama_visual(animal, Vector3(lado * 0.23, 1.91, -0.87), Vector3(lado * 0.31, 2.12, -0.84), 0.055, Color("#c9b995"))
			esfera(animal, Vector3(lado * 0.20, 1.69, -1.31), Vector3(0.06, 0.07, 0.035), Color("#efe1c9"))
			esfera(animal, Vector3(lado * 0.20, 1.69, -1.35), Vector3(0.027, 0.038, 0.022), Color("#201c1b"))
		# Patas fuertes con pezuñas oscuras.
		var patas_v53: Array[Node3D] = []
		for x_pata in [-0.32, 0.32]:
			for z_pata in [-0.47, 0.48]:
				var pata = Node3D.new()
				pata.position = Vector3(x_pata, 0.70, z_pata)
				animal.add_child(pata)
				crear_cilindro_visual(pata, Vector3(0, -0.31, 0), 0.095, 0.125, 0.62, Color("#e0d9ce"), 12)
				caja(pata, Vector3(0.22, 0.18, 0.25), Vector3(0, -0.62, -0.025), Color("#38322e"))
				patas_v53.append(pata)
		animal.set_meta("patas_v53", patas_v53)
		var cola_v53 = Node3D.new()
		cola_v53.position = Vector3(0, 1.02, 0.78)
		animal.add_child(cola_v53)
		crear_rama_visual(cola_v53, Vector3.ZERO, Vector3(0.03, -0.40, 0.36), 0.05, Color("#e0d9ce"))
		esfera(cola_v53, Vector3(0.03, -0.44, 0.39), Vector3(0.09, 0.14, 0.13), Color("#302e2c"))
		animal.set_meta("cola_v53", cola_v53)
		# Ubre y cola larga con mechón.
		esfera(animal, Vector3(0, 0.50, 0.49), Vector3(0.30, 0.25, 0.34), Color("#d39c91"))
		for x_teta in [-0.13, 0.13]:
			crear_rama_visual(animal, Vector3(x_teta, 0.43, 0.54), Vector3(x_teta, 0.30, 0.58), 0.035, Color("#bd8279"))
	elif tipo == "Oso":
		esfera(animal, Vector3(0, 0.95, 0), Vector3(1.05, 1.05, 1.35), color_cuerpo)
		esfera(animal, Vector3(0, 1.55, -0.62), Vector3(0.78, 0.72, 0.78), color_cuerpo.lightened(0.08))
		for x in [-0.36, 0.36]:
			esfera(animal, Vector3(x, 1.98, -0.65), Vector3(0.24, 0.28, 0.24), color_cuerpo)
			esfera(animal, Vector3(x, 0.48, -0.25), Vector3(0.34, 0.72, 0.35), color_cuerpo.darkened(0.08))
		esfera(animal, Vector3(0, 1.42, -1.03), Vector3(0.35, 0.28, 0.28), Color("#b39a82"))
	elif tipo == "Cabra montes":
		esfera(animal, Vector3(0, 0.62, 0), Vector3(0.66, 0.62, 0.98), color_cuerpo)
		esfera(animal, Vector3(0, 0.93, -0.44), Vector3(0.42, 0.45, 0.42), color_cuerpo)
		for x in [-0.20, 0.20]:
			caja(animal, Vector3(0.08, 0.62, 0.08), Vector3(x, 0.30, -0.12), Color("#6d6255"))
			var cuerno = caja(animal, Vector3(0.09, 0.46, 0.09), Vector3(x * 1.55, 1.34, -0.35), Color("#d6c7a6"))
			cuerno.rotation.z = -0.28 if x < 0 else 0.28
	elif tipo == "Cocodrilo":
		esfera(animal, Vector3(0, 0.34, 0), Vector3(0.72, 0.40, 1.75), color_cuerpo)
		esfera(animal, Vector3(0, 0.32, -1.05), Vector3(0.62, 0.32, 0.82), color_cuerpo.lightened(0.10))
		esfera(animal, Vector3(0, 0.26, -1.62), Vector3(0.52, 0.20, 0.55), Color("#667d4f"))
		esfera(animal, Vector3(0, 0.30, 1.23), Vector3(0.34, 0.27, 1.05), color_cuerpo.darkened(0.12))
		for x in [-0.28, 0.28]:
			esfera(animal, Vector3(x, 0.53, -1.18), Vector3(0.10, 0.10, 0.10), Color("#e4c85a"))
			caja(animal, Vector3(0.14, 0.28, 0.48), Vector3(x * 1.8, 0.20, 0.45), color_cuerpo.darkened(0.12))
	elif tipo == "Nutria":
		esfera(animal, Vector3(0, 0.48, 0), Vector3(0.58, 0.42, 1.42), color_cuerpo)
		esfera(animal, Vector3(0, 0.62, -0.64), Vector3(0.42, 0.36, 0.48), color_cuerpo.lightened(0.14))
		esfera(animal, Vector3(0, 0.54, 0.88), Vector3(0.20, 0.18, 0.72), color_cuerpo.darkened(0.08))
	elif tipo == "Buho":
		esfera(animal, Vector3(0, 0.76, 0), Vector3(0.58, 0.78, 0.62), color_cuerpo)
		esfera(animal, Vector3(0, 1.20, -0.12), Vector3(0.62, 0.60, 0.58), color_cuerpo.lightened(0.12))
		for x in [-0.22, 0.22]:
			esfera(animal, Vector3(x, 1.22, -0.40), Vector3(0.22, 0.22, 0.14), Color("#e2c891"))
			esfera(animal, Vector3(x, 1.22, -0.51), Vector3(0.09, 0.09, 0.07), Color("#171717"))
			caja(animal, Vector3(0.10, 0.65, 0.10), Vector3(x, 1.78, 0.0), color_cuerpo)
	elif tipo == "Conejo":
		esfera(animal, Vector3(0, 0.52, 0), Vector3(0.58, 0.52, 0.72), color_cuerpo)
		esfera(animal, Vector3(0, 0.72, -0.38), Vector3(0.38, 0.38, 0.40), color_cuerpo)
		for x in [-0.14, 0.14]:
			esfera(animal, Vector3(x, 1.0, -0.42), Vector3(0.12, 0.48, 0.12), Color("#b88e8b"))
	elif tipo == "Jabali":
		# V122: jabalí reconocible, robusto y bajo, con hocico ancho, colmillos curvos y crin.
		esfera(animal, Vector3(0, 0.76, 0.12), Vector3(0.82, 0.68, 1.22), Color("#51413a"))
		esfera(animal, Vector3(0, 0.86, -0.62), Vector3(0.62, 0.58, 0.72), Color("#5b463b"))
		esfera(animal, Vector3(0, 0.70, -1.08), Vector3(0.48, 0.34, 0.42), Color("#72503e"))
		# Morro ancho y oscuro, con dos fosas nasales visibles.
		esfera(animal, Vector3(0, 0.68, -1.39), Vector3(0.38, 0.24, 0.16), Color("#332923"))
		for lado in [-1.0, 1.0]:
			esfera(animal, Vector3(lado * 0.19, 0.72, -1.515), Vector3(0.055, 0.045, 0.025), Color("#171311"))
			# Orejas triangulares y ojos laterales.
			crear_cono_visual(animal, Vector3(lado * 0.43, 1.28, -0.68), 0.17, 0.34, Color("#49372f"))
			esfera(animal, Vector3(lado * 0.48, 0.99, -0.91), Vector3(0.075, 0.075, 0.06), Color("#171311"))
			# Colmillos curvos que salen de ambos lados del hocico.
			crear_rama_visual(animal, Vector3(lado * 0.34, 0.59, -1.17), Vector3(lado * 0.43, 0.83, -1.24), 0.065, Color("#e5d8bd"))
			crear_rama_visual(animal, Vector3(lado * 0.43, 0.83, -1.24), Vector3(lado * 0.39, 0.91, -1.30), 0.045, Color("#e5d8bd"))
		# Crin oscura corta a lo largo del lomo.
		for i in range(7):
			var z_crin_v122 = -0.48 + float(i) * 0.23
			crear_cono_visual(animal, Vector3(0, 1.39, z_crin_v122), 0.075, 0.18, Color("#302521"))
		# Cuatro patas articuladas: el controlador existente las anima al caminar.
		var patas_jabali_v122: Array[Node3D] = []
		for x_jabali in [-0.43, 0.43]:
			for z_jabali in [-0.55, 0.58]:
				var pata_jabali = Node3D.new()
				pata_jabali.position = Vector3(x_jabali, 0.58, z_jabali)
				animal.add_child(pata_jabali)
				crear_cilindro_visual(pata_jabali, Vector3(0, -0.24, 0), 0.12, 0.14, 0.48, Color("#49372f"), 10)
				esfera(pata_jabali, Vector3(0, -0.47, -0.025), Vector3(0.15, 0.11, 0.17), Color("#29221e"))
				patas_jabali_v122.append(pata_jabali)
		animal.set_meta("patas_v53", patas_jabali_v122)
		var cola_jabali_v122 = Node3D.new()
		cola_jabali_v122.position = Vector3(0, 0.93, 1.20)
		animal.add_child(cola_jabali_v122)
		crear_rama_visual(cola_jabali_v122, Vector3.ZERO, Vector3(0.02, 0.02, 0.30), 0.045, Color("#302521"))
		animal.set_meta("cola_v53", cola_jabali_v122)
	else:
		var altura = 0.62
		var largo = 0.95
		esfera(animal, Vector3(0, altura, 0), Vector3(0.58, 0.52, largo), color_cuerpo)
		esfera(animal, Vector3(0, altura + 0.18, -0.38), Vector3(0.38, 0.38, 0.4), color_cuerpo)
		if tipo == "Ave":
			esfera(animal, Vector3(0, 0.92, -0.62), Vector3(0.13, 0.13, 0.2), Color("#d5b15e"))
			esfera(animal, Vector3(-0.32, 0.62, 0), Vector3(0.42, 0.12, 0.42), Color("#747d84"))
			esfera(animal, Vector3(0.32, 0.62, 0), Vector3(0.42, 0.12, 0.42), Color("#747d84"))
		elif tipo == "Zorro":
			for x in [-0.14, 0.14]:
				esfera(animal, Vector3(x, 1.0, -0.42), Vector3(0.12, 0.48, 0.12), Color("#b88e8b"))
		else:
			esfera(animal, Vector3(0, 0.35, 0.48), Vector3(0.22, 0.2, 0.25), Color("#eee8dc"))

	var altura_ojos = 1.58 if tipo == "Vaca" else (1.2 if tipo in ["Ciervo", "Alce", "Oso"] else (0.95 if tipo in ["Cocodrilo", "Nutria"] else (0.98 if tipo == "Jabali" else 0.75)))
	if tipo not in ["Vaca", "Jabali"]:
		var separacion_ojos_v108 = 0.25 if tipo == "Jabali" else 0.13
		var profundidad_ojos_v108 = -0.76 if tipo == "Jabali" else (-1.38 if tipo == "Cocodrilo" else -0.62)
		for x in [-separacion_ojos_v108, separacion_ojos_v108]:
			esfera(animal, Vector3(x, altura_ojos, profundidad_ojos_v108), Vector3(0.065, 0.065, 0.06), Color("#171717"))

	# Patas y cola con silueta más definida para las especies terrestres.
	if tipo not in ["Cocodrilo", "Nutria", "Ave", "Buho", "Vaca", "Jabali"]:
		var color_patas = color_cuerpo.darkened(0.22)
		var altura_pata = 0.40 if tipo != "Oso" else 0.48
		for x_pata in [-0.22, 0.22]:
			for z_pata in [-0.34, 0.36]:
				crear_cilindro_visual(animal, Vector3(x_pata, altura_pata, z_pata), 0.075, 0.11, altura_pata * 1.65, color_patas, 8)
		if tipo != "Vaca":
			esfera(animal, Vector3(0, 0.72, 0.72), Vector3(0.18, 0.18, 0.42), color_patas)
	if tipo in ["Ciervo", "Alce", "Zorro", "Lobo"]:
		for x_oreja in [-0.18, 0.18]:
			esfera(animal, Vector3(x_oreja, 1.36 if tipo in ["Ciervo", "Alce"] else 1.0, -0.43), Vector3(0.13, 0.25, 0.12), color_cuerpo.darkened(0.08))
	# V53: mundo renovado con mercader humano, cabañas, fauna, agua y ambiente.
	detallar_animal_v49(animal, tipo, color_cuerpo)
	detallar_animal_v53(animal, tipo, color_cuerpo)
	var col = CollisionShape3D.new()
	if tipo == "Vaca":
		var forma_vaca = BoxShape3D.new()
		forma_vaca.size = Vector3(0.98, 1.48, 2.25)
		col.shape = forma_vaca
		col.position.y = 0.74
	else:
		var shape = SphereShape3D.new()
		shape.radius = 0.68 if tipo in ["Oso", "Alce"] else (0.62 if tipo == "Cocodrilo" else (0.48 if tipo in ["Jabali", "Lobo", "Zorro", "Cabra montes"] else 0.36))
		col.shape = shape
		col.position.y = shape.radius + 0.025
	animal.add_child(col)
	animales.append(animal)
	registrar_culling_visual(animal, 210.0)


# Modelo elegido: Low-Poly Gray Wolf de Quaternius, licencia CC0.
# Archivo esperado: res://assets/models/animals/wolf.glb
# Fuente: https://mint.gg/free-3d-models/low-poly-gray-wolf
func crear_lobo_modelo_externo_v54(animal: CharacterBody3D) -> bool:
	const RUTA_MODELO = "res://assets/models/Wolf.glb"
	if not ResourceLoader.exists(RUTA_MODELO):
		return false

	var recurso_modelo = load(RUTA_MODELO) as PackedScene
	if recurso_modelo == null:
		push_warning("No se pudo cargar wolf.glb; se usará el lobo procedural.")
		return false

	var instancia_modelo = recurso_modelo.instantiate()
	if not (instancia_modelo is Node3D):
		instancia_modelo.queue_free()
		push_warning("wolf.glb no tiene una raíz 3D válida; se usará el lobo procedural.")
		return false

	var pivote_modelo = Node3D.new()
	pivote_modelo.name = "Lobo_GLb_Externo"
	# Ajuste no uniforme: el modelo original es muy angosto y su malla empieza en Y=0.358.
	pivote_modelo.scale = Vector3(1.45, 1.05, 0.88)
	pivote_modelo.position.y = -0.376
	# El hocico apunta a +Z en el GLB; el juego orienta los animales hacia -Z.
	pivote_modelo.rotation.y = PI
	animal.add_child(pivote_modelo)
	pivote_modelo.add_child(instancia_modelo)
	# V124: el lobo usa la misma activación inicial que el resto de la fauna GLB.
	activar_animacion_inicial_fauna_v123(pivote_modelo)

	# El lobo conserva su IA y una colisión aproximada que cubre el cuerpo.
	animal.set_meta("modelo_externo_v54", pivote_modelo)
	animal.set_meta("tipo_animal", "Lobo")
	var colision = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = Vector3(0.68, 0.96, 1.62)
	colision.shape = forma
	colision.position.y = 0.49
	animal.add_child(colision)

	animales.append(animal)
	registrar_culling_visual(animal, 210.0)
	return true


func detallar_animal_v49(a: Node3D, tipo: String, c: Color):
	var oscuro = Color("#302a28")
	if tipo in ["Ciervo", "Alce"]:
		var k = 1.35 if tipo == "Alce" else 1.0
		for lado in [-1.0, 1.0]:
			var base = Vector3(lado * 0.18, 1.55, -0.48) * k
			var punta = Vector3(lado * 0.43, 2.15, -0.35) * k
			crear_rama_visual(a, base, punta, 0.055 * k, Color("#b69a70"))
			for j in range(3):
				var p = base.lerp(punta, 0.45 + j * 0.18)
				crear_rama_visual(a, p, p + Vector3(lado * 0.17, 0.20, -0.10) * k, 0.032 * k, Color("#b69a70"))
	elif tipo in ["Zorro", "Lobo"]:
		var blanco = Color("#e0d2b9")
		esfera(a, Vector3(0, 0.69, -0.68), Vector3(0.32, 0.25, 0.43), blanco)
		esfera(a, Vector3(0, 0.72, -0.89), Vector3(0.17, 0.14, 0.13), oscuro)
		var cola = esfera(a, Vector3(0, 0.60, 0.82), Vector3(0.28, 0.31, 0.70), c)
		cola.rotation.x = -0.25
		esfera(a, Vector3(0, 0.48, 1.10), Vector3(0.22, 0.23, 0.25), blanco)
	elif tipo == "Jabali":
		pass
	elif tipo == "Conejo":
		esfera(a, Vector3(0, 0.48, 0.40), Vector3(0.22, 0.22, 0.22), Color("#e8dfce"))
		for lado in [-1.0, 1.0]:
			esfera(a, Vector3(lado * 0.19, 0.18, -0.18), Vector3(0.19, 0.15, 0.35), c)
	elif tipo == "Cocodrilo":
		for j in range(7):
			crear_cono_visual(a, Vector3(0, 0.57, -0.48 + j * 0.22), 0.10, 0.18, c.darkened(0.22))
	elif tipo == "Oso":
		esfera(a, Vector3(0, 1.50, -1.16), Vector3(0.20, 0.15, 0.13), oscuro)
	elif tipo in ["Ave", "Buho"]:
		for lado in [-1.0, 1.0]:
			esfera(a, Vector3(lado * 0.30, 0.68, 0.10), Vector3(0.24, 0.50, 0.48), c.darkened(0.20))
		crear_cono_visual(a, Vector3(0, 0.96, -0.53), 0.10, 0.19, Color("#d3a24c"))
	elif tipo == "Cabra montes":
		esfera(a, Vector3(0, 0.74, -0.65), Vector3(0.18, 0.28, 0.18), c.darkened(0.18))
	elif tipo == "Nutria":
		esfera(a, Vector3(0, 0.58, -0.88), Vector3(0.30, 0.19, 0.25), Color("#c4a88b"))


func detallar_animal_v53(a: Node3D, tipo: String, c: Color):
	# Rasgos de cara, pelaje y extremidades que separan visualmente las especies.
	match tipo:
		"Lobo":
			esfera(a, Vector3(0, 0.78, -0.76), Vector3(0.30, 0.20, 0.42), c.lightened(0.28))
			esfera(a, Vector3(0, 0.82, -1.00), Vector3(0.16, 0.12, 0.14), Color("#252321"))
			esfera(a, Vector3(0, 0.52, 0.10), Vector3(0.48, 0.38, 0.68), c.lightened(0.16))
			for lado in [-1.0, 1.0]:
				esfera(a, Vector3(lado * 0.19, 1.20, -0.43), Vector3(0.15, 0.25, 0.12), c.darkened(0.15))
				esfera(a, Vector3(lado * 0.14, 0.91, -0.69), Vector3(0.045, 0.06, 0.035), Color("#d2b56b"))
			crear_rama_visual(a, Vector3(0, 0.68, 0.70), Vector3(0, 0.48, 1.20), 0.13, c.darkened(0.06))
			esfera(a, Vector3(0, 0.45, 1.28), Vector3(0.16, 0.14, 0.22), Color("#d8d2c5"))
		"Zorro":
			esfera(a, Vector3(0, 0.78, -0.76), Vector3(0.23, 0.18, 0.40), Color("#d8c5a7"))
			esfera(a, Vector3(0, 0.82, -1.00), Vector3(0.11, 0.09, 0.10), Color("#292321"))
			esfera(a, Vector3(0, 0.51, 0.88), Vector3(0.27, 0.31, 0.76), c.lightened(0.06))
			esfera(a, Vector3(0, 0.51, 1.39), Vector3(0.20, 0.22, 0.27), Color("#ece2d3"))
			for lado in [-1.0, 1.0]:
				esfera(a, Vector3(lado * 0.18, 1.22, -0.40), Vector3(0.13, 0.30, 0.11), c.darkened(0.12))
				esfera(a, Vector3(lado * 0.13, 0.85, -0.66), Vector3(0.035, 0.045, 0.025), Color("#d7bd73"))
		"Conejo":
			esfera(a, Vector3(0, 0.70, -0.60), Vector3(0.17, 0.15, 0.17), Color("#e4d9c9"))
			esfera(a, Vector3(0, 0.73, -0.75), Vector3(0.055, 0.045, 0.04), Color("#bd7779"))
			esfera(a, Vector3(0, 0.38, 0.38), Vector3(0.20, 0.19, 0.20), Color("#eee7dc"))
			for lado in [-1.0, 1.0]:
				esfera(a, Vector3(lado * 0.13, 1.02, -0.40), Vector3(0.10, 0.36, 0.085), c.lightened(0.08))
				esfera(a, Vector3(lado * 0.13, 1.02, -0.485), Vector3(0.045, 0.27, 0.025), Color("#c68c8b"))
				esfera(a, Vector3(lado * 0.19, 0.23, -0.26), Vector3(0.16, 0.10, 0.23), c.lightened(0.12))
				crear_rama_visual(a, Vector3(lado * 0.07, 0.72, -0.73), Vector3(lado * 0.26, 0.75, -0.76), 0.009, Color("#d8cfc0"))
		"Jabali":
			pass
		"Ciervo", "Alce":
			esfera(a, Vector3(0, 0.98, -0.94), Vector3(0.16, 0.12, 0.16), Color("#33251d"))
			esfera(a, Vector3(0, 0.62, -0.26), Vector3(0.30, 0.30, 0.38), Color("#d7c5a5"))
		"Vaca":
			pass
		"Ave", "Buho":
			for lado in [-1.0, 1.0]:
				esfera(a, Vector3(lado * 0.25, 0.64, 0.10), Vector3(0.24, 0.11, 0.36), c.lightened(0.14))
		"Oso":
			esfera(a, Vector3(0, 1.42, -1.18), Vector3(0.15, 0.12, 0.12), Color("#26201d"))


func detallar_enemigo_v49(a: Node3D, jefe: bool, guardian: bool):
	var metal = Color("#50576a")
	var borde = Color("#a68b58") if jefe else Color("#68647b")
	var brillo = Color("#e6ac53") if jefe else Color("#bd73dd") if guardian else Color("#e84b50")
	# Silueta humanoide: hombros, brazos, botas, casco y placas.
	for lado in [-1.0, 1.0]:
		esfera(a, Vector3(lado * 0.43, 1.40, 0), Vector3(0.43, 0.34, 0.48), borde)
		crear_rama_visual(a, Vector3(lado * 0.46, 1.30, 0), Vector3(lado * 0.55, 0.78, -0.08), 0.16, metal)
		esfera(a, Vector3(lado * 0.55, 0.70, -0.10), Vector3(0.24, 0.25, 0.24), metal)
		crear_rama_visual(a, Vector3(lado * 0.22, 0.80, 0), Vector3(lado * 0.23, 0.20, 0), 0.16, metal)
		esfera(a, Vector3(lado * 0.23, 0.14, -0.12), Vector3(0.30, 0.24, 0.48), metal)
		crear_rama_visual(a, Vector3(lado * 0.22, 1.95, 0), Vector3(lado * 0.39, 2.32, 0.06), 0.075, borde)
	esfera(a, Vector3(0, 1.18, -0.34), Vector3(0.40, 0.43, 0.12), borde)
	esfera(a, Vector3(0, 1.22, -0.42), Vector3(0.15, 0.19, 0.08), brillo)
	# Armadura en capas y arma reconocible: hombros, brazales, escudo y hoja.
	for lado in [-1.0, 1.0]:
		esfera(a, Vector3(lado * 0.43, 1.46, -0.02), Vector3(0.34, 0.25, 0.34), borde)
		caja(a, Vector3(0.18, 0.44, 0.12), Vector3(lado * 0.54, 0.98, -0.13), metal)
		caja(a, Vector3(0.16, 0.18, 0.12), Vector3(lado * 0.23, 0.48, -0.20), borde)
	# Capa corta sobre la espalda y una faja marcada.
	caja(a, Vector3(0.68, 0.88, 0.10), Vector3(0, 1.22, 0.42), Color("#4a3446") if jefe else Color("#34313f"))
	caja(a, Vector3(0.70, 0.13, 0.12), Vector3(0, 0.92, -0.10), brillo.darkened(0.10))
	# Escudo en el lado izquierdo y espada en el derecho.
	var escudo = esfera(a, Vector3(-0.72, 1.02, -0.19), Vector3(0.42, 0.58, 0.13), borde)
	escudo.rotation.z = -0.12
	crear_rama_visual(a, Vector3(0.59, 0.83, -0.14), Vector3(0.83, 1.75, -0.30), 0.055, metal)
	crear_rama_visual(a, Vector3(0.83, 1.75, -0.30), Vector3(0.95, 2.02, -0.32), 0.105, Color("#d3d9de"))
	if jefe:
		for lado in [-1.0, 1.0]:
			crear_rama_visual(a, Vector3(lado * 0.24, 2.45, -0.04), Vector3(lado * 0.47, 2.88, 0.08), 0.09, borde)
			crear_rama_visual(a, Vector3(lado * 0.47, 2.88, 0.08), Vector3(lado * 0.56, 3.05, 0.10), 0.045, borde)


# V187: animación para los cuatro enemigos nocturnos con sus clips GLB (idle/run/fly/attack).
func _animar_enemigo_noche_glb_v187(enemigo: CharacterBody3D, rapidez: float) -> void:
	var tipo = str(enemigo.get_meta("enemigo_noche_tipo_v187", "espada"))
	if not enemigo.has_meta("clips_enemigo_noche_v187"):
		var datos_clips: Array = []
		var pivote = enemigo.get_node_or_null("Modelo_Guardian_GLb_V145")
		if pivote != null:
			var reproductores: Array[AnimationPlayer] = []
			recopilar_animadores_fauna_v123(pivote, reproductores)
			for reproductor in reproductores:
				var idle = ""
				var caminar = ""
				var correr = ""
				var volar = ""
				for clip in reproductor.get_animation_list():
					var nombre = str(clip).to_lower()
					if ("idle" in nombre or "rest" in nombre) and idle == "":
						idle = str(clip)
					if ("walk" in nombre or "run" in nombre or "move" in nombre) and caminar == "":
						caminar = str(clip)
					if ("run" in nombre or "sprint" in nombre) and correr == "":
						correr = str(clip)
					if ("fly" in nombre or "flight" in nombre or "hover" in nombre) and volar == "":
						volar = str(clip)
				datos_clips.append([reproductor, idle, caminar, correr, volar])
		enemigo.set_meta("clips_enemigo_noche_v187", datos_clips)

	for dato in enemigo.get_meta("clips_enemigo_noche_v187", []):
		var reproductor = dato[0] as AnimationPlayer
		if not is_instance_valid(reproductor):
			continue
		var idle = str(dato[1])
		var caminar = str(dato[2])
		var correr = str(dato[3])
		var volar = str(dato[4])
		var elegido = idle
		if tipo == "volador_magico" and volar != "":
			elegido = volar
		elif rapidez > 2.4 and correr != "":
			elegido = correr
		elif rapidez > 0.15:
			elegido = caminar if caminar != "" else correr
		if elegido != "" and (reproductor.current_animation != elegido or not reproductor.is_playing()):
			var animacion = reproductor.get_animation(elegido)
			if animacion != null:
				animacion.loop_mode = Animation.LOOP_LINEAR
			reproductor.play(elegido, 0.18)

func _crear_proyectil_enemigo_noche_v187(enemigo: Node3D, danio: float, color: Color, tipo: String) -> void:
	var proyectil = Node3D.new()
	proyectil.name = "Proyectil_Enemigo_Noche_V187"
	add_child(proyectil)
	proyectil.global_position = enemigo.global_position + Vector3(0, 1.65, 0)
	var orbe = esfera(proyectil, Vector3.ZERO, Vector3(0.36, 0.36, 0.36), color)
	var material_orbe = StandardMaterial3D.new()
	material_orbe.albedo_color = color
	material_orbe.emission_enabled = true
	material_orbe.emission = color
	material_orbe.emission_energy_multiplier = 1.45
	material_orbe.roughness = 0.3
	orbe.material_override = material_orbe
	var destino = jugador.global_position + Vector3(0, 0.35, 0)
	var tween = create_tween()
	tween.tween_property(proyectil, "global_position", destino, 0.82)
	tween.tween_callback(_resolver_proyectil_enemigo_noche_v187.bind(proyectil, destino, danio, tipo))


func _resolver_proyectil_enemigo_noche_v187(proyectil: Node3D, destino: Vector3, danio: float, tipo: String) -> void:
	if is_instance_valid(proyectil):
		proyectil.queue_free()
	if jugador == null or muriendo or reapareciendo or tiempo_proteccion_reaparicion > 0.0:
		return
	if jugador.global_position.distance_to(destino) <= 3.2:
		if amuleto_proteccion:
			danio *= 0.65
		vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio))
		mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio))
		mostrar_aviso("¡%s te alcanzó! -%d vida" % [tipo, int(_reducir_danio_por_armadura_v203(danio))])
		if vida <= 0.0:
			iniciar_muerte()


# V191: búsqueda recursiva de los GLB definitivos de los tres enemigos nocturnos.
# Revisa assets/models y sus subcarpetas para no depender de una carpeta con nombre exacto.
func _normalizar_nombre_modelo_noche_v191(nombre: String) -> String:
	return nombre.to_lower().replace(" ", "").replace("_", "").replace("-", "").replace(".glb", "").replace(".gltf", "")


func _buscar_modelo_enemigo_noche_v199(candidatos: Array[String]) -> String:
	_preparar_indice_modelos_aldea_v190()
	var mejor_ruta = ""
	var mejor_puntuacion = -1
	for elemento in indice_glb_modelos_v155:
		var ruta = str(elemento)
		var ruta_min = ruta.to_lower()
		if not ruta_min.contains("/assets/models/enemies/"):
			continue
		if ruta.get_extension().to_lower() != "glb" or not ResourceLoader.exists(ruta):
			continue
		var base = _normalizar_alias_modelo_v196(ruta.get_file().get_basename())
		var segmentos = ruta.get_base_dir().split("/")
		for indice_alias in range(candidatos.size()):
			var clave = _normalizar_alias_modelo_v196(str(candidatos[indice_alias]))
			var coincide = base == clave or base.contains(clave)
			if not coincide:
				for segmento in segmentos:
					if _normalizar_alias_modelo_v196(str(segmento)).contains(clave):
						coincide = true
						break
			if coincide:
				var puntuacion = 1000 + clave.length() + (candidatos.size() - indice_alias) * 180
				if puntuacion > mejor_puntuacion:
					mejor_puntuacion = puntuacion
					mejor_ruta = ruta
	if not mejor_ruta.is_empty():
		print("ECLIPSE V199: GLB propio seleccionado: ", mejor_ruta)
	return mejor_ruta


# IA para enemigos terrestres y hechicero volador: solo tres arquetipos nocturnos.
func _actualizar_enemigo_noche_v187(enemigo: CharacterBody3D, delta: float, direccion: Vector3, distancia: float) -> void:
	var tipo = str(enemigo.get_meta("enemigo_noche_tipo_v187", "espada"))
	var cooldown = maxf(0.0, float(enemigo.get_meta("reloj_ataque_noche_v187", 0.0)) - delta)
	var noches_superadas_v188 = maxf(0.0, float(noches - 1))
	var multiplicador_danio_v188 = 1.0 + minf(noches_superadas_v188 * 0.075, 1.25)
	var aumento_velocidad_v188 = minf(noches_superadas_v188 * 0.055, 1.05)
	var direccion_plana = Vector3(direccion.x, 0.0, direccion.z)
	if direccion_plana.length_squared() > 0.001:
		direccion_plana = direccion_plana.normalized()
	var rapidez_horizontal = 0.0
	var danio_cuerpo = 12.0

	match tipo:
		"espada":
			danio_cuerpo = (13.0 + noches_superadas_v188 * 1.4) * multiplicador_danio_v188
			var rapidez_guerrero_v188 = 2.65 + aumento_velocidad_v188
			if distancia > 1.75:
				enemigo.velocity.x = direccion_plana.x * rapidez_guerrero_v188
				enemigo.velocity.z = direccion_plana.z * rapidez_guerrero_v188
			else:
				enemigo.velocity.x = 0.0
				enemigo.velocity.z = 0.0
				if cooldown <= 0.0 and tiempo_proteccion_reaparicion <= 0.0:
					vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio_cuerpo))
					mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio_cuerpo))
					mostrar_aviso("¡El guerrero nocturno te alcanzó!")
					cooldown = maxf(0.7, 1.25 - noches_superadas_v188 * 0.025)
		"garras":
			danio_cuerpo = (17.0 + noches_superadas_v188 * 1.7) * multiplicador_danio_v188
			var rapidez_bestia_v188 = 3.25 + aumento_velocidad_v188 * 1.2
			if distancia > 1.55:
				enemigo.velocity.x = direccion_plana.x * rapidez_bestia_v188
				enemigo.velocity.z = direccion_plana.z * rapidez_bestia_v188
			else:
				enemigo.velocity.x = 0.0
				enemigo.velocity.z = 0.0
				if cooldown <= 0.0 and tiempo_proteccion_reaparicion <= 0.0:
					vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio_cuerpo))
					mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio_cuerpo))
					mostrar_aviso("¡La bestia de garras te alcanzó!")
					cooldown = maxf(0.62, 0.95 - noches_superadas_v188 * 0.02)
		"volador_magico":
			var objetivo_y = jugador.global_position.y + 4.0
			enemigo.velocity.y = clampf((objetivo_y - enemigo.global_position.y) * 1.8, -3.2, 3.2)
			var movimiento = Vector3.ZERO
			var rapidez_hechicero_v188 = 2.0 + aumento_velocidad_v188 * 0.7
			if distancia > 18.0:
				movimiento = direccion_plana * rapidez_hechicero_v188
			elif distancia < 11.0:
				movimiento = -direccion_plana * (1.8 + aumento_velocidad_v188 * 0.45)
			else:
				movimiento = Vector3(-direccion_plana.z, 0.0, direccion_plana.x) * (1.25 + aumento_velocidad_v188 * 0.35)
			enemigo.velocity.x = movimiento.x
			enemigo.velocity.z = movimiento.z
			danio_cuerpo = 9.0 * multiplicador_danio_v188
			var reloj_proyectil = maxf(0.0, float(enemigo.get_meta("reloj_proyectil_noche_v187", 1.0)) - delta)
			if distancia < 38.0 and reloj_proyectil <= 0.0:
				_crear_proyectil_enemigo_noche_v187(enemigo, (12.0 + noches * 1.2) * multiplicador_danio_v188, Color("#a66cff"), "Hechicero volador")
				reloj_proyectil = maxf(1.25, 2.8 - noches_superadas_v188 * 0.035)
			enemigo.set_meta("reloj_proyectil_noche_v187", reloj_proyectil)

	if tipo in ["espada", "garras"]:
		if not enemigo.is_on_floor():
			enemigo.velocity.y -= 9.8 * delta
		else:
			enemigo.velocity.y = 0.0
	enemigo.move_and_slide()
	enemigo.set_meta("reloj_ataque_noche_v187", cooldown)
	if Vector2(enemigo.velocity.x, enemigo.velocity.z).length() > 0.08:
		var rumbo = atan2(-enemigo.velocity.x, -enemigo.velocity.z)
		enemigo.rotation.y = lerp_angle(enemigo.rotation.y, rumbo, clampf(delta * 7.0, 0.0, 1.0))
	rapidez_horizontal = Vector2(enemigo.velocity.x, enemigo.velocity.z).length()
	_animar_enemigo_noche_glb_v187(enemigo, rapidez_horizontal)
	if vida <= 0.0:
		iniciar_muerte()

func crear_monstruo():
	if en_cueva:
		return
	var indice_tipo_v199 = contador_enemigos_noche_v187 % 3
	contador_enemigos_noche_v187 += 1
	var tipo_noche_v199 = "espada"
	var nombre_noche_v199 = "Guerrero nocturno"
	var candidatos_v199: Array[String] = ["guardian_nocturno", "night-warrior", "night-knight"]
	var tamano_v199 = Vector3(2.0, 2.8, 2.0)
	var vida_base_v199 = 125
	match indice_tipo_v199:
		0:
			tipo_noche_v199 = "espada"
			nombre_noche_v199 = "Guerrero nocturno"
			candidatos_v199 = ["guardian_nocturno", "night-warrior", "night-knight"]
			tamano_v199 = Vector3(2.0, 2.8, 2.0)
			vida_base_v199 = 125
		1:
			tipo_noche_v199 = "garras"
			nombre_noche_v199 = "Bestia de garras"
			candidatos_v199 = ["bestia_garras", "bestia-de-garras", "claw-beast"]
			tamano_v199 = Vector3(2.3, 2.8, 2.2)
			vida_base_v199 = 145
		2:
			tipo_noche_v199 = "volador_magico"
			nombre_noche_v199 = "Hechicero volador"
			candidatos_v199 = ["hechicero_volador", "hechicero-volador", "old-wizard", "flying-wizard"]
			tamano_v199 = Vector3(2.1, 2.8, 2.1)
			vida_base_v199 = 110
	var ruta_modelo_v199 = _buscar_modelo_enemigo_noche_v199(candidatos_v199)
	if ruta_modelo_v199.is_empty():
		push_warning("ECLIPSE V199: no se genera %s: falta su GLB propio en assets/models/enemies/." % nombre_noche_v199)
		return
	var enemigo = CharacterBody3D.new()
	var angulo = randf_range(0.0, TAU)
	enemigo.position = jugador.position + Vector3(cos(angulo) * 18.0, 1.0, sin(angulo) * 18.0)
	enemigo.set_meta("enemigo", true)
	enemigo.set_meta("enemigo_noche_v187", true)
	enemigo.name = nombre_noche_v199.replace(" ", "_") + "_Noche_%d" % contador_enemigos_noche_v187
	enemigo.set_meta("enemigo_noche_tipo_v187", tipo_noche_v199)
	enemigo.set_meta("nombre_enemigo_noche_v187", nombre_noche_v199)
	enemigo.set_meta("recompensa", 12 + noches * 3)
	var vida_enemigo_v199 = minf(float(vida_base_v199) + maxf(0.0, float(noches - 1)) * 24.0, 600.0)
	enemigo.set_meta("vida", vida_enemigo_v199)
	enemigo.set_meta("vida_max", vida_enemigo_v199)
	enemigo.set_meta("reloj_ataque_noche_v187", randf_range(0.25, 0.85))
	enemigo.set_meta("reloj_proyectil_noche_v187", randf_range(0.8, 2.2))
	add_child(enemigo)
	var modelo_enemigo_v199 = _poner_glb_visual_v144(
		enemigo, ruta_modelo_v199, "Modelo_Guardian_GLb_V145",
		Vector3.ZERO, tamano_v199, 0.0
	)
	if modelo_enemigo_v199 == null:
		enemigo.queue_free()
		push_error("ECLIPSE V199: no se pudo instanciar el GLB nocturno propio: " + ruta_modelo_v199)
		return
	var col = CollisionShape3D.new()
	col.name = "Colision_Enemigo_Noche_V199"
	var forma = CapsuleShape3D.new()
	forma.radius = 0.48 if tipo_noche_v199 == "garras" else 0.40
	forma.height = 1.9
	col.shape = forma
	col.position.y = forma.height * 0.5
	enemigo.add_child(col)
	if tipo_noche_v199 == "volador_magico":
		enemigo.global_position.y = jugador.global_position.y + 4.0
	print("ECLIPSE V199: enemigo nocturno propio | ", nombre_noche_v199, " | GLB=", ruta_modelo_v199)
	enemigos.append(enemigo)

func _intentar_soltar_baculo_arcano_v199(posicion: Vector3, probabilidad: float = 0.10) -> bool:
	if randf() >= clampf(probabilidad, 0.0, 1.0):
		return false
	crear_drop("Báculo arcano", posicion + Vector3(0.0, 0.25, 0.0))
	return true


func actualizar_respawns_v202(delta: float) -> void:
	# Los relojes avanzan únicamente mientras la partida está activa.
	for clave_castillo_v202 in respawn_castillos_v202.keys():
		var indice_castillo_v202 = int(str(clave_castillo_v202))
		# Descarta relojes viejos del castillo del Archimago, que aún no existe.
		if indice_castillo_v202 == 3:
			respawn_castillos_v202.erase(clave_castillo_v202)
			continue
		var jefe_inicial_v202: Node3D = null
		for enemigo_v202 in enemigos:
			if is_instance_valid(enemigo_v202) and bool(enemigo_v202.get_meta("jefe", false)) and int(enemigo_v202.get_meta("indice_castillo_v139", -1)) == indice_castillo_v202:
				jefe_inicial_v202 = enemigo_v202
				break
		# Al cargar una partida el mapa crea primero los jefes por defecto.
		# Si hay un reloj guardado, quitamos esa copia inicial y respetamos el tiempo restante.
		if is_instance_valid(jefe_inicial_v202):
			var id_visual_sentado_v202 = int(jefe_inicial_v202.get_meta("sentado_visual_id_v142", 0))
			var visual_sentado_v202 = instance_from_id(id_visual_sentado_v202) as Node3D if id_visual_sentado_v202 != 0 else null
			if is_instance_valid(visual_sentado_v202):
				visual_sentado_v202.queue_free()
			enemigos.erase(jefe_inicial_v202)
			jefe_inicial_v202.queue_free()
		var restante_castillo_v202 = float(respawn_castillos_v202.get(clave_castillo_v202, 1800.0)) - delta
		if restante_castillo_v202 <= 0.0:
			var castillo_v202 = get_node_or_null("Fortaleza_%d" % indice_castillo_v202) as Node3D
			if castillo_v202 != null:
				var pos_jefe_local_v210: Vector3 = castillo_v202.get_meta(
					"posicion_jefe_local_v205", Vector3(0, 0, -7.1)
				)
				var pos_jefe_v202 = castillo_v202.to_global(pos_jefe_local_v210)
				crear_jefe(pos_jefe_v202, indice_castillo_v202, castillo_v202)
				mostrar_aviso("¡El guardián del castillo volvió a aparecer!")
				respawn_castillos_v202.erase(clave_castillo_v202)
			else:
				respawn_castillos_v202[clave_castillo_v202] = 10.0
		else:
			respawn_castillos_v202[clave_castillo_v202] = restante_castillo_v202

	for clave_mago_v202 in respawn_magos_v202.keys():
		var indice_mago_v202 = int(str(clave_mago_v202))
		# V282: el Archimago ya está activo y conserva su temporizador de reaparición.
		var mago_inicial_v202: Node3D = null
		for mago_v202 in magos:
			if is_instance_valid(mago_v202) and int(mago_v202.get_meta("indice_mago_v202", -1)) == indice_mago_v202:
				mago_inicial_v202 = mago_v202
				break
		# Al cargar la escena también se crean los guardianes iniciales.
		# Si el guardado dice que uno está esperando su respawn, se elimina esa copia.
		if is_instance_valid(mago_inicial_v202):
			magos.erase(mago_inicial_v202)
			enemigos.erase(mago_inicial_v202)
			mago_inicial_v202.queue_free()
		var restante_mago_v202 = float(respawn_magos_v202.get(clave_mago_v202, 5400.0)) - delta
		if restante_mago_v202 <= 0.0:
			_crear_mago_por_indice_v202(indice_mago_v202)
			mostrar_aviso("¡El guardián mágico volvió a su isla!")
			respawn_magos_v202.erase(clave_mago_v202)
		else:
			respawn_magos_v202[clave_mago_v202] = restante_mago_v202


func iniciar_muerte():
	if muriendo or reapareciendo:
		return

	if barco_montado:
		desmontar_barco(true)
	nadando = false
	tiempo_ahogo = 0.0
	reloj_danio_ahogo = 0.0
	restaurar_colision_terreno()
	if en_cueva:
		en_cueva = false
	vida = 0.0
	muriendo = true
	reloj_muerte = 0.0
	accion_pendiente = ""
	menu = ""
	if panel != null:
		panel.hide()
	if jugador != null:
		jugador.velocity = Vector3.ZERO
	if camara != null:
		camara_posicion_muerte = camara.position
		camara_rotacion_muerte = camara.rotation
	if fondo_muerte != null:
		fondo_muerte.color = Color(0.015, 0.02, 0.03, 0.0)
	if detalle_muerte != null:
		detalle_muerte.text = "Perdiste los materiales, alimentos y herramientas que llevabas.\nTu nivel, experiencia y monedas se conservan.\nEsperá la animación y pulsá R o el botón para volver."
	if panel_muerte != null:
		panel_muerte.hide()
	if pantalla_muerte != null:
		pantalla_muerte.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mostrar_aviso("")


func procesar_animacion_muerte(delta: float):
	reloj_muerte += delta
	var progreso = clamp(reloj_muerte / duracion_animacion_muerte, 0.0, 1.0)
	var caida = smoothstep(0.0, 0.82, progreso)

	# La cámara cae y se inclina como si el personaje perdiera las fuerzas.
	if camara != null:
		var destino = camara_posicion_muerte + Vector3(0.0, -0.38, 0.10)
		camara.position = camara_posicion_muerte.lerp(destino, caida)
		camara.rotation = camara_rotacion_muerte + Vector3(0.16 * caida, 0.0, -0.62 * caida)
	if brazo_izq_ref != null:
		brazo_izq_ref.rotation.z = lerp(brazo_izq_ref.rotation.z, -0.42, delta * 3.0)
	if brazo_der_ref != null:
		brazo_der_ref.rotation.z = lerp(brazo_der_ref.rotation.z, 0.48, delta * 3.0)
	if fondo_muerte != null:
		fondo_muerte.color = Color(0.015, 0.02, 0.03, 0.88 * smoothstep(0.0, 1.0, progreso))

	if reloj_muerte >= duracion_animacion_muerte and panel_muerte != null and not panel_muerte.visible:
		panel_muerte.show()
		if boton_reaparecer != null:
			boton_reaparecer.grab_focus()


func reaparecer():
	if not muriendo:
		return
	barco_montado = false
	barco_actual = null
	en_cueva = false
	siguiendo_caida = false
	altura_maxima_caida = 0.0

	# La muerte elimina el equipo y lo que se llevaba encima, pero conserva el progreso.
	for objeto in inventario.keys():
		inventario[objeto] = 0
	amuleto_proteccion = false
	chaleco_salvavidas = false
	aletas_nado = false
	herramientas.clear()
	herramientas.append("Manos")
	equipado = "Manos"
	if mano != null:
		equipar("Manos")

	vida = vida_max
	energia = energia_max
	hambre = 70.0
	sed = 70.0
	cansancio = 70.0
	accion_pendiente = ""
	tiempo_golpe = -1.0
	balanceo_golpe = 0.0
	impulso_camara = 0.0
	impacto_visual_pendiente = false
	mapa_abierto = false
	nadando = false
	tiempo_ahogo = 0.0
	reloj_danio_ahogo = 0.0
	aviso_ahogo_mostrado = false
	restaurar_colision_terreno()
	cansancio = cansancio_max
	menu = ""
	if panel != null:
		panel.hide()
	if mapa_hud != null:
		mapa_hud.grande = false
		var vista_reaparicion = get_viewport().get_visible_rect().size
		var mapa_compacto = vista_reaparicion.y < 500
		mapa_hud.offset_left = -122 if mapa_compacto else -205
		mapa_hud.offset_top = 10 if mapa_compacto else 16
		mapa_hud.offset_right = -10 if mapa_compacto else -16
		mapa_hud.offset_bottom = 122 if mapa_compacto else 205
		mapa_hud.show()
		mapa_hud.queue_redraw()

	if jugador != null:
		# V289: sin altar de vínculo, la reaparición vuelve a la superficie real de la Isla del Archimago.
		# Con altar activo se conserva el punto vinculado; el modo de prueba de fuego no cambia.
		jugador.global_position = _posicion_spawn_prueba_isla_fuego_v171() if MODO_PRUEBA_ISLA_FUEGO_V171 else (punto_reaparicion_v169 if hay_altar_vinculo_activo_v169 else _posicion_spawn_isla_archimago_v286())
		jugador.velocity = Vector3.ZERO
		jugador.rotation = Vector3.ZERO
		if not MODO_PRUEBA_ISLA_FUEGO_V171 and not hay_altar_vinculo_activo_v169:
			call_deferred("_ajustar_jugador_inicio_isla_archimago_v286", jugador)
	if camara != null:
		camara.position = camara_posicion_reaparicion
		camara.rotation = camara_rotacion_reaparicion
	if brazo_izq_ref != null:
		brazo_izq_ref.position = Vector3(-0.32, -0.32, -0.62)
		brazo_izq_ref.rotation = Vector3.ZERO
	if brazo_der_ref != null:
		brazo_der_ref.position = Vector3(0.32, -0.32, -0.62)
		brazo_der_ref.rotation = Vector3.ZERO
	if mano_izq_ref != null:
		mano_izq_ref.rotation = Vector3.ZERO
	if mano_der_ref != null:
		mano_der_ref.rotation = Vector3.ZERO
	if pierna_izq_ref != null:
		pierna_izq_ref.rotation = Vector3.ZERO
	if pierna_der_ref != null:
		pierna_der_ref.rotation = Vector3.ZERO

	actualizar_barra_rapida()
	actualizar_hud()
	muriendo = false
	reapareciendo = true
	reloj_reaparicion = 0.0
	tiempo_proteccion_reaparicion = 6.0
	if panel_muerte != null:
		panel_muerte.hide()
	if fondo_muerte != null:
		fondo_muerte.color = Color(0.015, 0.02, 0.03, 0.88)
	if pantalla_muerte != null:
		pantalla_muerte.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func procesar_animacion_reaparicion(delta: float):
	reloj_reaparicion += delta
	var progreso = clamp(reloj_reaparicion / duracion_animacion_reaparicion, 0.0, 1.0)
	var suave = smoothstep(0.0, 1.0, progreso)
	if camara != null:
		camara.position = camara_posicion_reaparicion.lerp(Vector3(0, 0.65, 0), suave)
		camara.rotation = camara_rotacion_reaparicion.lerp(Vector3.ZERO, suave)
	if fondo_muerte != null:
		fondo_muerte.color = Color(0.015, 0.02, 0.03, 0.88 * (1.0 - suave))
	if reloj_reaparicion >= duracion_animacion_reaparicion:
		reapareciendo = false
		if pantalla_muerte != null:
			pantalla_muerte.hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mostrar_aviso("Reapareciste sin tu equipo. Tenés 6 segundos de protección.")
		actualizar_hud()


func _input(event):
	if event is InputEventKey:
		var es_control_v207 = (
			event.keycode == KEY_CTRL
			or event.physical_keycode == KEY_CTRL
			or event.key_label == KEY_CTRL
		)
		if es_control_v207:
			tecla_ctrl_agacharse_v207 = event.pressed and juego_iniciado and not juego_pausado
			if event.pressed and not event.echo:
				print("ECLIPSE V209: evento Ctrl detectado | físico=", event.physical_keycode, " | lógico=", event.keycode)
	if not juego_iniciado or juego_pausado:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			if juego_pausado:
				if estado_menu_principal in ["opciones_pausa", "guardar", "cargar", "multijugador"]:
					mostrar_pagina_menu("pausa")
				else:
					reanudar_juego()
			elif estado_menu_principal in ["opciones_inicio", "cargar", "multijugador"]:
				mostrar_pagina_menu("inicio")
		return
	if muriendo:
		if event is InputEventKey and event.pressed and not event.echo:
			if reloj_muerte >= duracion_animacion_muerte and (event.keycode == KEY_R or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
				reaparecer()
		return
	if reapareciendo or terminado:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				if dragon_montado:
					desmontar_dragon()
			KEY_ESCAPE:
				if menu != "":
					cerrar_menu()
				else:
					juego_pausado = true
					if audio_ambiente != null:
						audio_ambiente.stream_paused = true
					if audio_musica_ambiente != null:
						audio_musica_ambiente.stream_paused = true
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
					mostrar_pagina_menu("pausa")
			KEY_TAB:
				abrir_menu("Inventario")
			KEY_H:
				abrir_menu("Fabricación")
			KEY_Q:
				abrir_menu("Herramientas")
			KEY_V:
				sonido_habilitado = not sonido_habilitado
				if not sonido_habilitado and audio_ambiente != null:
					audio_ambiente.stop()
				if not sonido_habilitado and audio_musica_ambiente != null:
					audio_musica_ambiente.stop()
				mostrar_aviso("Sonido activado" if sonido_habilitado else "Sonido desactivado")
			KEY_B:
				cambiar_musica_ambiente(not musica_ambiente_habilitada)
				mostrar_aviso("Música ambiental activada" if musica_ambiente_habilitada else "Música ambiental desactivada")
			KEY_F3:
				mostrar_rendimiento = not mostrar_rendimiento
				if etiqueta_rendimiento != null:
					etiqueta_rendimiento.visible = mostrar_rendimiento
			KEY_M:
				mapa_abierto = not mapa_abierto
				if mapa_hud != null:
					mapa_hud.grande = mapa_abierto
					var vista_mapa = get_viewport().get_visible_rect().size
					var compacto_mapa = vista_mapa.y < 500
					mapa_hud.offset_left = -min(680, vista_mapa.x - 24) if mapa_abierto else (-122 if compacto_mapa else -205)
					mapa_hud.offset_top = 10 if compacto_mapa else 18
					mapa_hud.offset_right = -10 if compacto_mapa else -18
					mapa_hud.offset_bottom = min(680, vista_mapa.y - 20) if mapa_abierto else (122 if compacto_mapa else 205)
					mapa_hud.queue_redraw()
			KEY_E:
				if menu == "":
					accion_pendiente = "interactuar"
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				if menu == "":
					var indice = event.keycode - KEY_1
					if indice < herramientas.size():
						equipar(herramientas[indice])

	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and menu == "":
			jugador.rotate_y(-event.relative.x * sensibilidad)
			camara.rotation.x = clamp(
				camara.rotation.x - event.relative.y * sensibilidad,
				-1.5, 1.5)

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and menu == "":
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				accion_pendiente = "recolectar"


func actualizar_dragones(delta: float):
	for dragon in dragones:
		if not is_instance_valid(dragon):
			continue
		var distancia_jugador = dragon.global_position.distance_to(jugador.global_position)
		if distancia_jugador > 250.0 and not dragon_montado:
			continue
		var fase = float(dragon.get_meta("fase", 0.0)) + delta
		dragon.set_meta("fase", fase)
		var audio_vuelo = dragon.get_meta("audio_vuelo_dragon_v68", null) as AudioStreamPlayer3D
		if is_instance_valid(audio_vuelo):
			var debe_sonar = sonido_habilitado and distancia_jugador < 72.0 and (not bool(dragon.get_meta("domesticado", false)) or dragon_montado)
			if debe_sonar and not audio_vuelo.is_playing():
				audio_vuelo.play()
			elif not debe_sonar and audio_vuelo.is_playing():
				audio_vuelo.stop()

		# V67: detectar los clips reales del GLB y alternar vuelo/ataque/reposo.
		if not dragon.has_meta("clips_dragon_v67"):
			var pivote_clips = dragon.get_node_or_null("ModeloExternoV55")
			var datos_clips: Array = []
			if pivote_clips != null:
				var reproductores: Array[AnimationPlayer] = []
				if pivote_clips is AnimationPlayer:
					reproductores.append(pivote_clips as AnimationPlayer)
				for nodo_anim in pivote_clips.find_children("*", "AnimationPlayer", true, false):
					reproductores.append(nodo_anim as AnimationPlayer)
				for reproductor in reproductores:
					var clip_idle = ""
					var clip_fly = ""
					var clip_attack = ""
					for nombre_clip in reproductor.get_animation_list():
						var nombre_bajo = str(nombre_clip).to_lower()
						if "idle" in nombre_bajo or "rest" in nombre_bajo:
							clip_idle = str(nombre_clip)
						elif "fly" in nombre_bajo or "flight" in nombre_bajo:
							clip_fly = str(nombre_clip)
						elif "attack" in nombre_bajo:
							clip_attack = str(nombre_clip)
					datos_clips.append([reproductor, clip_idle, clip_fly, clip_attack])
			dragon.set_meta("clips_dragon_v67", datos_clips)
		var estado_dragon = "Fly"
		if bool(dragon.get_meta("domesticado", false)) and not (dragon_montado and dragon_companero == dragon):
			estado_dragon = "Idle"
		if fase < float(dragon.get_meta("ataque_anim_hasta_v67", 0.0)):
			estado_dragon = "Attack"
		for dato_clip in dragon.get_meta("clips_dragon_v67", []):
			var reproductor_dragon = dato_clip[0] as AnimationPlayer
			if not is_instance_valid(reproductor_dragon):
				continue
			var clip_elegido = str(dato_clip[2]) if estado_dragon == "Fly" else (str(dato_clip[3]) if estado_dragon == "Attack" else str(dato_clip[1]))
			if clip_elegido == "" and estado_dragon == "Attack":
				clip_elegido = str(dato_clip[2])
			if clip_elegido == "":
				clip_elegido = str(dato_clip[1]) if str(dato_clip[1]) != "" else str(dato_clip[2])
			if clip_elegido != "" and reproductor_dragon.current_animation != clip_elegido:
				var animacion_dragon = reproductor_dragon.get_animation(clip_elegido)
				if animacion_dragon != null:
					animacion_dragon.loop_mode = Animation.LOOP_NONE if estado_dragon == "Attack" else Animation.LOOP_LINEAR
				reproductor_dragon.play(clip_elegido, 0.22)
		# Balanceo visual en los giros sin rotar la colisión ni el rumbo.
		var visual = dragon.get_node_or_null("ModeloExternoV55") as Node3D
		if visual != null:
			var rumbo_actual: Vector3 = dragon.get_meta("rumbo", Vector3.FORWARD)
			var rumbo_previo: Vector3 = dragon.get_meta("rumbo_previo_v64", rumbo_actual)
			var giro_visual = clampf(rumbo_previo.cross(rumbo_actual).y * 14.0, -0.28, 0.28)
			var inclinacion = float(dragon.get_meta("inclinacion_v64", 0.0))
			inclinacion = lerpf(inclinacion, giro_visual, clampf(delta * 3.0, 0.0, 1.0))
			dragon.set_meta("inclinacion_v64", inclinacion)
			dragon.set_meta("rumbo_previo_v64", rumbo_actual)
			visual.rotation.z = inclinacion
			visual.rotation.x = sin(fase * 2.1) * 0.035
		# Aleteo y movimiento suave de la cola, también en dragones domesticados.
		var aleteo = sin(fase * 5.2) * 0.52
		var ala_izq = dragon.get_meta("ala_izq", null) as Node3D
		var ala_der = dragon.get_meta("ala_der", null) as Node3D
		if is_instance_valid(ala_izq):
			ala_izq.rotation.z = -0.10 - aleteo
			ala_izq.rotation.x = 0.08 + cos(fase * 5.2) * 0.07
		if is_instance_valid(ala_der):
			ala_der.rotation.z = 0.10 + aleteo
			ala_der.rotation.x = 0.08 + cos(fase * 5.2) * 0.07
		var cola_animada = dragon.get_meta("cola_animada", null) as Node3D
		if is_instance_valid(cola_animada):
			cola_animada.rotation.y = sin(fase * 1.7) * 0.18
			cola_animada.rotation.x = cos(fase * 1.25) * 0.045

		if bool(dragon.get_meta("domesticado", false)):
			continue
		var altura = float(dragon.get_meta("altura_vuelo", 3.0))
		var velocidad_vuelo = float(dragon.get_meta("velocidad_vuelo", 1.0))
		var rumbo: Vector3 = dragon.get_meta("rumbo", Vector3.FORWARD)
		# V60: giro progresivo y patrullas sin cambios bruscos de rumbo.
		var objetivo_rumbo: Vector3 = dragon.get_meta("rumbo_objetivo_v60", rumbo)
		var espera = float(dragon.get_meta("espera_rumbo_v60", 0.0)) - delta
		var dragon_evitar_pared_v141 = fase < float(dragon.get_meta("evitar_pared_hasta_v141", 0.0))
		var dragon_persigue_jugador = distancia_jugador < 38.0 and not bool(dragon.get_meta("domesticado", false))
		if dragon_persigue_jugador and not dragon_evitar_pared_v141:
			var direccion_jugador = jugador.global_position - dragon.global_position
			direccion_jugador.y = 0.0
			if direccion_jugador.length_squared() > 0.01:
				objetivo_rumbo = direccion_jugador.normalized()
			espera = 0.35
		elif espera <= 0.0:
			var giro = randf_range(-0.85, 0.85)
			objetivo_rumbo = rumbo.rotated(Vector3.UP, giro).normalized()
			espera = randf_range(3.0, 7.0)
		# Evitar que quede pegado al borde del mundo.
		if absf(dragon.global_position.x) > 425.0 or absf(dragon.global_position.z) > 425.0:
			objetivo_rumbo = Vector3(-dragon.global_position.x, 0, -dragon.global_position.z).normalized()
		if objetivo_rumbo.length_squared() > 0.01:
			rumbo = rumbo.slerp(objetivo_rumbo.normalized(), clampf(delta * 1.6, 0.0, 1.0)).normalized()
		dragon.set_meta("rumbo_objetivo_v60", objetivo_rumbo)
		dragon.set_meta("espera_rumbo_v60", espera)
		dragon.set_meta("rumbo", rumbo)
		var factor_velocidad_ataque = 1.55 if dragon_persigue_jugador else 1.0
		var avance_dragon_v141 = rumbo * velocidad_vuelo * delta * 2.2 * factor_velocidad_ataque
		var bloqueado_dragon_v141 = false
		var lateral_dragon_v141 = dragon.global_transform.basis.x.normalized()
		var radio_dragon_v141 = 1.15 * maxf(1.0, absf(dragon.scale.x))
		for desplazamiento_lateral_v141 in [-1.0, 0.0, 1.0]:
			var origen_rayo_v141 = dragon.global_position + Vector3(0, 0.45, 0) + lateral_dragon_v141 * desplazamiento_lateral_v141 * radio_dragon_v141
			var consulta_rayo_v141 = PhysicsRayQueryParameters3D.create(origen_rayo_v141, origen_rayo_v141 + avance_dragon_v141, 1, [dragon.get_rid()])
			var impacto_rayo_v141 = get_world_3d().direct_space_state.intersect_ray(consulta_rayo_v141)
			if not impacto_rayo_v141.is_empty():
				var normal_pared_v141: Vector3 = impacto_rayo_v141["normal"]
				normal_pared_v141.y = 0.0
				if normal_pared_v141.length_squared() > 0.05:
					objetivo_rumbo = rumbo.bounce(normal_pared_v141.normalized()).normalized()
					if objetivo_rumbo.dot(normal_pared_v141) < 0.05:
						objetivo_rumbo = (normal_pared_v141.normalized() + Vector3(-rumbo.z, 0, rumbo.x) * 0.65).normalized()
					dragon.set_meta("rumbo_objetivo_v60", objetivo_rumbo)
					dragon.set_meta("espera_rumbo_v60", 1.25)
					dragon.set_meta("evitar_pared_hasta_v141", fase + 1.6)
					bloqueado_dragon_v141 = true
					break
		if not bloqueado_dragon_v141:
			dragon.global_position += avance_dragon_v141
		dragon.global_position.x = clampf(dragon.global_position.x, -440.0, 440.0)
		dragon.global_position.z = clampf(dragon.global_position.z, -440.0, 440.0)
		var distancia_horizontal = Vector2(dragon.global_position.x - jugador.global_position.x, dragon.global_position.z - jugador.global_position.z).length()
		var altura_objetivo = jugador.global_position.y + 1.8 if distancia_horizontal < 14.0 and dragon_persigue_jugador else altura
		dragon.global_position.y = lerpf(dragon.global_position.y, altura_objetivo + sin(fase * 1.7) * 0.65, delta * 1.8)
		dragon.rotation.y = lerp_angle(dragon.rotation.y, atan2(-rumbo.x, -rumbo.z), clampf(delta * 3.0, 0.0, 1.0))
		var reloj = float(dragon.get_meta("reloj_ataque", 0.0)) - delta
		var diferencia_altura_jugador = absf(dragon.global_position.y - (jugador.global_position.y + 1.0))
		var origen_vista_dragon_v141 = dragon.global_position + Vector3(0, 1.0, 0)
		var destino_vista_jugador_v141 = jugador.global_position + Vector3(0, 0.8, 0)
		var consulta_vista_dragon_v141 = PhysicsRayQueryParameters3D.create(origen_vista_dragon_v141, destino_vista_jugador_v141, 1, [dragon.get_rid()])
		var impacto_vista_dragon_v141 = get_world_3d().direct_space_state.intersect_ray(consulta_vista_dragon_v141)
		var tiene_linea_ataque_dragon_v141 = impacto_vista_dragon_v141.is_empty() or impacto_vista_dragon_v141.get("collider") == jugador
		if distancia_horizontal < 4.2 and diferencia_altura_jugador < 4.5 and reloj <= 0.0 and tiempo_proteccion_reaparicion <= 0.0 and tiene_linea_ataque_dragon_v141:
			# Antes del impacto, orientar el cuerpo hacia la posición actual del jugador.
			var objetivo_ataque = jugador.global_position - dragon.global_position
			objetivo_ataque.y = 0.0
			if objetivo_ataque.length_squared() > 0.01:
				dragon.rotation.y = atan2(-objetivo_ataque.normalized().x, -objetivo_ataque.normalized().z)
			dragon.set_meta("ataque_anim_hasta_v67", fase + 1.2)
			var danio_dragon = float(dragon.get_meta("ataque", 12))
			vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio_dragon))
			mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio_dragon))
			reproducir_sonido_3d(dragon, "sonido_dragon_ataque", -4.0)
			reproducir_sonido("sonido_danio", -7.0)
			impulso_camara = maxf(impulso_camara, 0.16)
			reloj = 2.2
			mostrar_aviso("¡Un dragón salvaje te atacó! -%d vida" % int(dragon.get_meta("ataque", 12)))
			if vida <= 0.0:
				iniciar_muerte()
		dragon.set_meta("reloj_ataque", reloj)


func _physics_process(delta):
	if not juego_iniciado or juego_pausado:
		return
	if muriendo:
		procesar_animacion_muerte(delta)
		return
	if reapareciendo:
		procesar_animacion_reaparicion(delta)
		return
	if terminado:
		return

	# V62: deriva lenta de las nubes, sin crear nodos adicionales.
	for nube in nubes:
		if is_instance_valid(nube) and nube.has_meta("origen_nube_v62"):
			var origen: Vector3 = nube.get_meta("origen_nube_v62")
			var fase_nube = float(nube.get_meta("fase_nube_v62"))
			nube.position.x = origen.x + sin(Time.get_ticks_msec() * 0.000025 + fase_nube) * 35.0
	reloj_rescate_void_v244 = maxf(0.0, reloj_rescate_void_v244 - delta)
	actualizar_flash_danio(delta)
	actualizar_dragones(delta)
	actualizar_respawns_v202(delta)
	actualizar_tiburones(delta)
	actualizar_barcos_oceano_v185()
	actualizar_magia(delta)
	reloj_culling += delta
	if reloj_culling >= 0.05:
		reloj_culling = fposmod(reloj_culling, 0.05)
		actualizar_culling_mundo()
	reloj_peligros_opt += delta
	if reloj_peligros_opt >= 0.10:
		actualizar_peligros(reloj_peligros_opt)
		reloj_peligros_opt = 0.0
	# V244: rescate anti-vacío global. Si el personaje cae fuera del mundo sin estar nadando,
	# en una mina o montado, vuelve al punto seguro de la Isla de las Sombras.
	if jugador != null and not en_cueva and not barco_montado and not dragon_montado and not nadando:
		if jugador.global_position.y < -60.0 and reloj_rescate_void_v244 <= 0.0:
			jugador.global_position = _posicion_spawn_isla_sombra_v242() + Vector3(0.0, 1.0, 0.0)
			jugador.velocity = Vector3.ZERO
			siguiendo_caida = false
			reloj_rescate_void_v244 = 3.0
			call_deferred("_ajustar_jugador_inicio_isla_sombra_v243", jugador)
			mostrar_aviso("Caída fuera del mapa detectada. Te devolvimos a la Isla de las Sombras.")
	# V189: red de seguridad al caer de la isla al mar. Evita la caida infinita
	# si el jugador cruza el borde entre dos pasos de fisica.
	if jugador != null and not en_cueva and not barco_montado and not dragon_montado:
		var pos_fuego_v189 = jugador.global_position
		var distancia_fuego_v189 = Vector2(pos_fuego_v189.x - 900.0, pos_fuego_v189.z + 900.0).length()
		if distancia_fuego_v189 > 51.0 and distancia_fuego_v189 < 180.0 and pos_fuego_v189.y < -1.5:
			nadando = true
			profundidad_nado_oceano_v185 = 0.1
			jugador.global_position.y = -0.50
			jugador.velocity.y = 0.0
			siguiendo_caida = false
			tiempo_ahogo = 0.0
			reloj_danio_ahogo = 0.0
			mostrar_aviso("Entraste al océano. ESPACIO para subir · CTRL para bucear.")
	actualizar_danio_caida()
	reloj_audio_opt += delta
	if reloj_audio_opt >= 0.35:
		actualizar_audio_ambiente(reloj_audio_opt)
		reloj_audio_opt = 0.0
	reloj_sonido_enemigo = maxf(0.0, reloj_sonido_enemigo - delta)
	if muriendo:
		return
	# Las nubes avanzan lentamente y el sol acompaña el ciclo del dia.
	for nube in nubes:
		if is_instance_valid(nube):
			nube.position.x += delta * 0.32
			if nube.position.x > 1250.0:
				nube.position.x = -1250.0
	actualizar_cuerpos_celestes_v153()
	_actualizar_aldeanos_v153(delta)

	if tiempo_proteccion_reaparicion > 0.0:
		tiempo_proteccion_reaparicion = max(0.0, tiempo_proteccion_reaparicion - delta)

	if accion_pendiente != "":
		var accion = accion_pendiente
		accion_pendiente = ""
		if accion == "recolectar":
			recolectar()
		elif accion == "interactuar":
			interactuar()

	if menu == "":
		var entrada = Vector2.ZERO
		if Input.is_key_pressed(KEY_W):
			entrada.y -= 1
		if Input.is_key_pressed(KEY_S):
			entrada.y += 1
		if Input.is_key_pressed(KEY_A):
			entrada.x -= 1
		if Input.is_key_pressed(KEY_D):
			entrada.x += 1

		entrada = entrada.normalized()
		var mov = jugador.global_transform.basis * Vector3(
			entrada.x, 0, entrada.y)
		actualizar_estado_nado()
		_actualizar_agachado_v206()

		var rapidez = velocidad * (1.75 if dragon_montado else (1.35 if barco_montado else 1.0))
		if nadando:
			rapidez = 2.65 + (1.15 if aletas_nado else 0.0)
			if Input.is_key_pressed(KEY_SHIFT) and energia > 0.5 and cansancio > 0.0:
				rapidez += 1.25
				# En el agua el esfuerzo sigue siendo mayor, pero la reserva ampliada dura bastante más.
				energia = maxf(0.0, energia - delta * 8.0)
			else:
				energia = minf(energia_max, energia + delta * 4.0)
		elif Input.is_key_pressed(KEY_SHIFT) and energia > 0.5:
			rapidez = (12.0 if dragon_montado else (9.5 if barco_montado else 8.0))
			# Correr por tierra consume menos energía para facilitar la exploración.
			energia = maxf(0.0, energia - delta * 4.0)
		else:
			energia = minf(energia_max, energia + delta * 20.0)

		if jugador_agachado_v206:
			rapidez *= 0.55
		jugador.velocity.x = mov.x * rapidez
		jugador.velocity.z = mov.z * rapidez

		if barco_montado:
			jugador.global_position.y = 0.95
			jugador.velocity.y = 0.0
		elif en_escalera_v103:
			jugador.velocity.x = 0.0
			jugador.velocity.z = 0.0
			if Input.is_key_pressed(KEY_W):
				jugador.velocity.y = 3.4
			elif Input.is_key_pressed(KEY_S):
				jugador.velocity.y = -3.4
			elif Input.is_key_pressed(KEY_SPACE):
				en_escalera_v103 = false
				jugador.velocity.y = 4.5
			else:
				jugador.velocity.y = 0.0
			# A/D permite salir lateralmente de la escalera al llegar a una cornisa.
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D):
				jugador.velocity.x = mov.x * 1.8
				jugador.velocity.z = mov.z * 1.8
		elif nadando:
			var salto_agua_pedido_v121 = Input.is_action_just_pressed("ui_accept")
			if salto_agua_pedido_v121:
				nadando = false
				salto_agua_activo_v119 = true
				tiempo_ahogo = 0.0
				reloj_danio_ahogo = 0.0
				jugador.velocity.y = 5.2
				restaurar_colision_terreno()
				mostrar_aviso("¡Saltaste fuera del agua! Movete hacia la orilla.")
			else:
				jugador.velocity.y = 0.0
			if cansancio <= 0.0 and nadando and not aviso_ahogo_mostrado:
				mostrar_aviso("¡Te quedaste sin fuerzas! Te estás hundiendo; necesitás llegar a la orilla.")
				aviso_ahogo_mostrado = true
		elif dragon_montado and Input.is_key_pressed(KEY_SPACE) and energia > 0.0:
			jugador.velocity.y = minf(jugador.velocity.y + 12.0 * delta, 5.5)
			energia = maxf(0.0, energia - delta * 5.0)
		elif not jugador.is_on_floor():
			jugador.velocity.y -= (4.2 if dragon_montado else 9.8) * delta
		elif Input.is_key_pressed(KEY_SPACE):
			jugador.velocity.y = 4.5

		jugador.move_and_slide()
		for choque_i_v117 in range(jugador.get_slide_collision_count()):
			var choque_v117 = jugador.get_slide_collision(choque_i_v117)
			var cuerpo_empujado_v117 = choque_v117.get_collider()
			if cuerpo_empujado_v117 is CharacterBody3D and cuerpo_empujado_v117.has_meta("animal"):
				var bloqueo_empuje_v125 = float(cuerpo_empujado_v117.get_meta("reloj_empuje_jugador_v125", 0.0))
				if bloqueo_empuje_v125 <= 0.0:
					var direccion_empuje_v117 = Vector3(mov.x, 0.0, mov.z)
					if direccion_empuje_v117.length_squared() < 0.001:
						direccion_empuje_v117 = -choque_v117.get_normal()
					direccion_empuje_v117.y = 0.0
					if direccion_empuje_v117.length_squared() > 0.001:
						var tipo_empujado_v125 = str(cuerpo_empujado_v117.get_meta("tipo_animal", ""))
						var fuerza_empuje_v125 = 1.45 if tipo_empujado_v125 == "Vaca" else 1.70
						cuerpo_empujado_v117.set_meta("impulso_empuje_v117", direccion_empuje_v117.normalized() * fuerza_empuje_v125 + Vector3.UP * 0.06)
						cuerpo_empujado_v117.set_meta("reloj_empuje_jugador_v125", 0.55)
		if barco_montado and is_instance_valid(barco_actual):
			jugador.global_position.y = 0.95
			jugador.velocity.y = 0.0
			barco_actual.global_position = jugador.global_position - Vector3(0, 1.10, 0)
			barco_actual.rotation.y = jugador.rotation.y
		elif nadando:
			actualizar_superficie_nado(delta, entrada.length() > 0.05)
			if muriendo:
				return

		# Movimiento de primera persona: pasos, respiración y golpe en varias etapas.
		var moviendo = entrada.length() > 0.05 and (jugador.is_on_floor() or nadando or barco_montado)
		var corriendo = Input.is_key_pressed(KEY_SHIFT) and energia > 0.0 and moviendo
		_actualizar_animacion_personaje_principal_v199(moviendo, corriendo)
		if moviendo and not nadando and not barco_montado:
			reloj_sonido_pasos -= delta
			if reloj_sonido_pasos <= 0.0:
				reproducir_sonido("sonido_paso", -24.0)
				reloj_sonido_pasos = 0.34 if corriendo else 0.52
		else:
			reloj_sonido_pasos = 0.0
		if moviendo:
			reloj_animacion += delta * (12.0 if corriendo else 8.0)
		else:
			reloj_animacion = lerp(reloj_animacion, 0.0, delta * 5.0)
		reloj_reposo += delta

		# Mezcla progresiva para evitar saltos al empezar o dejar de caminar.
		var suavizado_v47 = 1.0 - exp(-delta * 9.0)
		mezcla_movimiento_v47 = lerpf(mezcla_movimiento_v47, 1.0 if moviendo else 0.0, suavizado_v47)
		mezcla_carrera_v47 = lerpf(mezcla_carrera_v47, 1.0 if corriendo else 0.0, suavizado_v47)
		var amplitud = lerpf(0.032, 0.055, mezcla_carrera_v47)
		var paso = sin(reloj_animacion)
		var respiracion = sin(reloj_reposo * 1.35)
		var balanceo_lateral = cos(reloj_reposo * 0.75)
		var movimiento_y = lerpf(respiracion * 0.006, paso * amplitud, mezcla_movimiento_v47)

		# La animación del golpe usa poses distintas: prepara, impacta y recupera.
		var preparacion = Vector3.ZERO
		var rotacion_golpe = Vector3.ZERO
		var rotacion_muneca = Vector3.ZERO
		var avance_golpe = 0.0
		if tiempo_golpe >= 0.0:
			tiempo_golpe += delta
			var p = clamp(tiempo_golpe / duracion_golpe, 0.0, 1.0)
			# Preparacion corta, extension rapida y regreso progresivo.
			var carga = smoothstep(0.0, 0.22, p) * (1.0 - smoothstep(0.22, 0.43, p))
			var extension = smoothstep(0.18, 0.43, p) * (1.0 - smoothstep(0.48, 1.0, p))
			preparacion = Vector3(0.035, 0.025, 0.075) * carga + Vector3(-0.045, 0.025, -0.24) * extension
			rotacion_golpe = Vector3(0.16, -0.10, 0.12) * carga + Vector3(-0.38, 0.06, -0.16) * extension
			rotacion_muneca = Vector3(0.08, 0.0, 0.04) * carga + Vector3(-0.12, 0.0, -0.08) * extension
			avance_golpe = extension
			balanceo_golpe = max(0.0, sin(p * PI))
			if p >= PROGRESO_IMPACTO_GOLPE_V221 and not golpe_resuelto_v221:
				if golpe_objetivo_pendiente_v221 != null and is_instance_valid(golpe_objetivo_pendiente_v221):
					posicion_impacto_pendiente = golpe_objetivo_pendiente_v221.global_position + Vector3(0.0, 0.65, 0.0)
				_resolver_golpe_pendiente_v221()
			if p >= PROGRESO_IMPACTO_GOLPE_V221 and impacto_visual_pendiente:
				crear_efecto_impacto(posicion_impacto_pendiente, tipo_impacto_pendiente)
				impulso_camara = 1.0
				impacto_visual_pendiente = false
			if tiempo_golpe >= duracion_golpe:
				# Seguridad: nunca deja daño pendiente sin resolver al terminar el movimiento.
				if not golpe_resuelto_v221:
					_resolver_golpe_pendiente_v221()
				tiempo_golpe = -1.0
				balanceo_golpe = 0.0
				golpe_objetivo_pendiente_v221 = null
				if animador_jugador_v199 != null and is_instance_valid(animador_jugador_v199):
					animador_jugador_v199.speed_scale = 1.0
		else:
			balanceo_golpe = 0.0

		# La pose del esqueleto se escribe después de avanzar el temporizador,
		# usando el mismo progreso que disparó el daño y el efecto.
		_actualizar_gesto_brazo_esqueleto_v220()

		if brazo_izq_ref != null and brazo_der_ref != null:
			brazo_izq_ref.position = Vector3(-0.28, -0.27 + movimiento_y, -0.58)
			brazo_der_ref.position = Vector3(0.28, -0.27 - movimiento_y, -0.58) + preparacion
			var giro_izq = Vector3(lerpf(respiracion * 0.008, 0.08 * paso, mezcla_movimiento_v47), 0.015 * balanceo_lateral, 0.025 * paso * mezcla_movimiento_v47)
			var giro_der = Vector3(lerpf(respiracion * 0.01, -0.08 * paso, mezcla_movimiento_v47), -0.025 * balanceo_lateral, -0.02 * paso * mezcla_movimiento_v47) + rotacion_golpe
			brazo_izq_ref.rotation = brazo_izq_ref.rotation.lerp(giro_izq, suavizado_v47)
			brazo_der_ref.rotation = brazo_der_ref.rotation.lerp(giro_der, suavizado_v47)

		# V65: manos fuera de pantalla en reposo; el puño sube al golpear.
		if brazo_izq_ref != null and brazo_der_ref != null:
			var solo_manos = equipado == "Manos"
			var cuerpo_glb_activo_v218 = is_instance_valid(modelo_jugador_v199)
			if cuerpo_glb_activo_v218:
				# El cuerpo Villager queda limpio en reposo. Al hacer clic aparece
				# solo la mano/brazo derecho animado, como en la versión anterior.
				brazo_izq_ref.visible = false
				brazo_der_ref.visible = false
			else:
				brazo_izq_ref.visible = not solo_manos
				brazo_der_ref.visible = not solo_manos or tiempo_golpe >= 0.0
			if solo_manos:
				brazo_der_ref.position.y -= 0.95 * (1.0 - balanceo_golpe)
				brazo_der_ref.position.x += 0.12 * (1.0 - balanceo_golpe)

		if mano_izq_ref != null and mano_der_ref != null:
			var muneca_izq = Vector3(lerpf(respiracion * 0.015, 0.10 * paso, mezcla_movimiento_v47), 0.035 * cos(reloj_animacion) * mezcla_movimiento_v47, 0.075 * paso * mezcla_movimiento_v47)
			var muneca_der = Vector3(lerpf(respiracion * 0.018, -0.12 * paso, mezcla_movimiento_v47), -0.04 * cos(reloj_animacion) * mezcla_movimiento_v47, -0.07 * paso * mezcla_movimiento_v47) + rotacion_muneca
			mano_izq_ref.rotation = mano_izq_ref.rotation.lerp(muneca_izq, suavizado_v47)
			mano_der_ref.rotation = mano_der_ref.rotation.lerp(muneca_der, suavizado_v47)

		# Cada dedo acompaña el agarre: se cierran al impactar y aflojan al volver.
		var cierre_dedos = 0.035 + (0.035 * abs(paso) if moviendo else 0.0) + balanceo_golpe * 0.30 + avance_golpe * 0.10
		for i in range(dedos_izq_ref.size()):
			dedos_izq_ref[i].rotation.x = lerp(
				dedos_izq_ref[i].rotation.x, 0.035 + (0.02 * abs(paso) if moviendo else 0.0), 1.0 - exp(-delta * 10.0))
		for i in range(dedos_der_ref.size()):
			dedos_der_ref[i].rotation.x = lerp(
				dedos_der_ref[i].rotation.x, cierre_dedos + i * 0.014, 1.0 - exp(-delta * 15.0))
		if pulgar_izq_ref != null:
			pulgar_izq_ref.rotation.x = lerp(pulgar_izq_ref.rotation.x, 0.025, delta * 9.0)
		if pulgar_der_ref != null:
			pulgar_der_ref.rotation.x = lerp(
				pulgar_der_ref.rotation.x, 0.035 + balanceo_golpe * 0.18 + avance_golpe * 0.12, 1.0 - exp(-delta * 14.0))

		# La herramienta sigue la mano y también acompaña el recorrido del golpe.
		if mano != null and brazo_der_ref != null and mano_der_ref != null:
			mano.position = brazo_der_ref.position + Vector3(0, -0.02, -0.13)
			mano.rotation = brazo_der_ref.rotation + mano_der_ref.rotation
		if pierna_izq_ref != null and pierna_der_ref != null:
			pierna_izq_ref.rotation.x = 0.30 * paso if moviendo else 0.0
			pierna_der_ref.rotation.x = -0.30 * paso if moviendo else 0.0
		impulso_camara = max(0.0, impulso_camara - delta * 5.5)

		if camara != null:
			var balanceo_camara = sin(reloj_animacion * 2.0) * (0.012 if corriendo else 0.006) if moviendo else sin(reloj_reposo) * 0.003
			camara.position.y = 0.65 + balanceo_camara - impulso_camara * 0.012
			camara.position.z = impulso_camara * 0.035

		tiempo += delta
		var era_noche = noche
		noche = tiempo >= duracion * 0.5

		if noche and not era_noche:
			noches += 1
			mostrar_aviso("¡Llegó la noche " + str(noches) + "!")
			if not en_cueva:
				# V198: las oleadas nocturnas aparecen solo en la superficie.
				var cantidad_enemigos_noche_v160 = mini(2 + noches * 2, 18)
				for i in range(cantidad_enemigos_noche_v160):
					crear_monstruo()
				print("ECLIPSE V198: noche ", noches, " | enemigos de superficie=", cantidad_enemigos_noche_v160)
			else:
				print("ECLIPSE V198: sin enemigos nocturnos dentro de la mina.")

		if tiempo >= duracion:
			tiempo = 0
			noche = false
			var enemigos_persistentes: Array = []
			for enemigo in enemigos:
				if not is_instance_valid(enemigo):
					continue
				if enemigo.has_meta("guardian_mina"):
					enemigos_persistentes.append(enemigo)
				else:
					enemigo.queue_free()
			enemigos = enemigos_persistentes
			ganar_xp(30)
			mostrar_aviso("¡Sobreviviste a la noche!")

		# Transición gradual de iluminación para evitar el salto brusco día/noche.
		var transicion_luz_v47 = 1.0 - exp(-delta * 1.8)
		luz.light_energy = lerpf(luz.light_energy, 0.12 if noche else 1.18, transicion_luz_v47)
		luz.light_color = luz.light_color.lerp(Color("#8097dc") if noche else Color("#fff0d8"), transicion_luz_v47)
		if material_cielo_visual != null:
			material_cielo_visual.sky_top_color = Color("#080f25") if noche else Color("#3976a4")
			material_cielo_visual.sky_horizon_color = Color("#27334f") if noche else Color("#b9d9e8")
			material_cielo_visual.ground_bottom_color = Color("#101827") if noche else Color("#293b35")
			material_cielo_visual.ground_horizon_color = Color("#303b52") if noche else Color("#91a88c")
		if entorno_visual != null:
			entorno_visual.ambient_light_color = Color("#7486b5") if noche else Color("#c7d8e2")
			entorno_visual.fog_light_color = Color("#343f5c") if noche else Color("#a9c9d7")

		for enemigo in enemigos:
			if not is_instance_valid(enemigo):
				continue
			if bool(enemigo.get_meta("dormido_castillo_v142", false)):
				var distancia_despertar_v205 = Vector2(
					enemigo.global_position.x - jugador.global_position.x,
					enemigo.global_position.z - jugador.global_position.z
				).length()
				var radio_despertar_v205 = float(enemigo.get_meta("radio_activacion_jefe_v205", 13.5))
				if distancia_despertar_v205 <= radio_despertar_v205:
					_despertar_jefe_castillo_v142(int(enemigo.get_meta("indice_castillo_v139", -1)))
				enemigo.velocity = Vector3.ZERO
				continue
			if enemigo.has_meta("guardian_mina"):
				if not en_cueva or absf(enemigo.global_position.y - jugador.global_position.y) > 12.0:
					enemigo.velocity = Vector3.ZERO
					continue
			var direccion = jugador.global_position - enemigo.global_position
			direccion.y = 0
			var distancia = direccion.length()
			if enemigo.has_meta("enemigo_noche_tipo_v187"):
				_actualizar_enemigo_noche_v187(enemigo, delta, direccion, distancia)
				if muriendo:
					return
				continue

			var bloqueo_ataque_v146 = maxf(0.0, float(enemigo.get_meta("bloqueo_ataque_v146", 0.0)) - delta)
			var animacion_ataque_v146 = maxf(0.0, float(enemigo.get_meta("animacion_ataque_v146", 0.0)) - delta)
			if distancia < 1.3:
				enemigo.velocity.x = 0
				enemigo.velocity.z = 0
				if enemigo.has_meta("jefe"):
					if bloqueo_ataque_v146 <= 0.0:
						if tiempo_proteccion_reaparicion <= 0.0:
							vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(13.0))
							mostrar_flash_danio(_reducir_danio_por_armadura_v203(13.0))
							if vida <= 0.0:
								iniciar_muerte()
								return
						var duracion_ataque_v146 = reproducir_animacion_enemigo_v146(enemigo, ["fight", "attack", "punch", "strike"], false)
						animacion_ataque_v146 = maxf(0.45, duracion_ataque_v146)
						bloqueo_ataque_v146 = maxf(1.15, duracion_ataque_v146)
						mostrar_aviso("¡El guardián te golpeó!")
				else:
					if tiempo_proteccion_reaparicion <= 0.0:
						vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(delta * 7.0))
						mostrar_flash_danio(_reducir_danio_por_armadura_v203(delta * 7.0))
						if reloj_sonido_enemigo <= 0.0:
							reproducir_sonido("sonido_danio", -9.0)
							reloj_sonido_enemigo = 1.0
			else:
				direccion = direccion.normalized()
				var rapidez_enemigo = min(1.6 + noches * 0.12, 3.0)
				enemigo.velocity.x = direccion.x * rapidez_enemigo
				enemigo.velocity.z = direccion.z * rapidez_enemigo
				enemigo.set_meta("bloqueo_ataque_v146", bloqueo_ataque_v146)
				enemigo.set_meta("animacion_ataque_v146", animacion_ataque_v146)

			if not enemigo.is_on_floor():
				enemigo.velocity.y -= 9.8 * delta
			enemigo.move_and_slide()

			var rapidez_jefe_v145 = Vector2(enemigo.velocity.x, enemigo.velocity.z).length()
			if enemigo.has_meta("jefe") and rapidez_jefe_v145 > 0.08:
				var offset_giro_v145 = float(enemigo.get_meta("offset_giro_modelo_v145", 0.0))
				var rumbo_jefe_v145 = atan2(-enemigo.velocity.x, -enemigo.velocity.z) + offset_giro_v145
				enemigo.rotation.y = lerp_angle(enemigo.rotation.y, rumbo_jefe_v145, clampf(delta * 7.0, 0.0, 1.0))
			enemigo.set_meta("bloqueo_ataque_v146", bloqueo_ataque_v146)
			enemigo.set_meta("animacion_ataque_v146", animacion_ataque_v146)
			var ataque_propio_activo_v147 = _actualizar_ataque_propio_guardian_v147(enemigo, delta)
			if animacion_ataque_v146 <= 0.0 and not ataque_propio_activo_v147:
				animar_fauna_glb_v57(enemigo, rapidez_jefe_v145)

		for animal in animales:
			var delta_ia = delta
			if not is_instance_valid(animal):
				continue
			var bloqueo_empuje_restante_v125 = maxf(0.0, float(animal.get_meta("reloj_empuje_jugador_v125", 0.0)) - delta_ia)
			animal.set_meta("reloj_empuje_jugador_v125", bloqueo_empuje_restante_v125)
			if bool(animal.get_meta("hundiendo_v117", false)):
				# El animal se hunde hasta tocar el fondo físico y queda allí; no desaparece bajo el mapa.
				animal.velocity.x = move_toward(animal.velocity.x, 0.0, delta_ia * 7.0)
				animal.velocity.z = move_toward(animal.velocity.z, 0.0, delta_ia * 7.0)
				if animal.is_on_floor():
					animal.velocity = Vector3.ZERO
					animal.set_meta("hundido_en_fondo_v118", true)
				else:
					animal.velocity.y -= 9.8 * delta_ia
				animal.move_and_slide()
				continue
			if esta_en_agua(animal.global_position):
				animal.set_meta("hundiendo_v117", true)
				animal.set_meta("tiempo_hundiendo_v117", 0.0)
				animal.velocity.x *= 0.35
				animal.velocity.z *= 0.35
				animal.velocity.y = minf(animal.velocity.y, -0.6)
				continue
			var distancia = animal.global_position.distance_to(jugador.global_position)
			if distancia > 210.0:
				continue
			var tipo_animal = str(animal.get_meta("tipo_animal", "Ciervo"))
			var rumbo: Vector3 = animal.get_meta("rumbo", Vector3.FORWARD)
			var cambio = float(animal.get_meta("cambio_rumbo", 1.0)) - delta_ia
			var velocidad_animal = 2.5
			match tipo_animal:
				"Vaca":
					velocidad_animal = 1.35
				"Ciervo", "Alce":
					velocidad_animal = 2.8
				"Jabali":
					velocidad_animal = 2.1
				"Zorro", "Nutria":
					velocidad_animal = 3.4
				"Ave", "Buho":
					velocidad_animal = 4.8
				"Caballo":
					velocidad_animal = 4.1
				"Burro":
					velocidad_animal = 3.0
				"Alpaca":
					velocidad_animal = 2.4
				"Gallina":
					velocidad_animal = 2.0
				"Gato", "Rana":
					velocidad_animal = 3.1
				"Perro":
					velocidad_animal = 3.8
				"Toro":
					velocidad_animal = 2.8
				"Yeti":
					velocidad_animal = 3.4
				"Dinosaurio":
					velocidad_animal = 4.0
			var depredador = tipo_animal in ["Lobo", "Jabali", "Oso", "Cocodrilo", "Yeti", "Dinosaurio"]
			var puede_perseguir = (not nadando or tipo_animal == "Cocodrilo") and distancia < (15.0 if tipo_animal in ["Oso", "Yeti", "Dinosaurio"] else 12.0)
			if tipo_animal == "Alce" and distancia < 4.0:
				puede_perseguir = true
			var huir_restante = maxf(0.0, float(animal.get_meta("huir_restante", 0.0)) - delta_ia)
			animal.set_meta("huir_restante", huir_restante)
			if (depredador and puede_perseguir) or (tipo_animal == "Alce" and distancia < 4.0):
				# Los depredadores del bosque y del pantano atacan; el alce embiste si lo acorralás.
				rumbo = jugador.global_position - animal.global_position
				rumbo.y = 0.0
				if rumbo.length() > 0.01:
					rumbo = rumbo.normalized()
				velocidad_animal = 4.8 if tipo_animal in ["Lobo", "Cocodrilo", "Dinosaurio"] else (4.1 if tipo_animal in ["Oso", "Yeti"] else (4.4 if tipo_animal in ["Alce", "Toro"] else 3.6))
				cambio = 0.5
				var reloj_ataque_animal = maxf(0.0, float(animal.get_meta("reloj_ataque", 0.0)) - delta_ia)
				var alcance_ataque = 2.2 if tipo_animal == "Cocodrilo" else 1.9
				if distancia < alcance_ataque and reloj_ataque_animal <= 0.0 and tiempo_proteccion_reaparicion <= 0.0:
					var danio_animal = 11.0 if tipo_animal in ["Oso", "Cocodrilo", "Dinosaurio"] else (10.0 if tipo_animal in ["Alce", "Yeti", "Toro"] else (8.0 if tipo_animal == "Lobo" else 7.0))
					vida = maxf(0.0, vida - _reducir_danio_por_armadura_v203(danio_animal))
					mostrar_flash_danio(_reducir_danio_por_armadura_v203(danio_animal))
					reproducir_sonido("sonido_animal", -8.0)
					reproducir_sonido("sonido_danio", -10.0)
					reloj_ataque_animal = 1.35
					mostrar_aviso("¡Un %s te atacó! -%d de vida" % [tipo_animal.to_lower(), int(danio_animal)])
					if vida <= 0.0:
						iniciar_muerte()
						return
				animal.set_meta("reloj_ataque", reloj_ataque_animal)
			elif huir_restante > 0.0:
				# Durante la huida recalculamos el vector desde el jugador hacia el animal.
				# Así la vaca no puede conservar un rumbo que la haga correr de frente hacia él.
				rumbo = animal.global_position - jugador.global_position
				rumbo.y = 0.0
				if rumbo.length_squared() > 0.001:
					rumbo = rumbo.normalized()
				velocidad_animal = 3.2 if tipo_animal == "Vaca" else (3.8 if tipo_animal in ["Ciervo", "Alce"] else 3.4)
				cambio = 0.35
			elif cambio <= 0.0:
				# Fauna tranquila: pasea sin asustarse por la cercanía del jugador.
				rumbo = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
				cambio = randf_range(1.8, 4.5)
			else:
				velocidad_animal *= 0.28
			# La vaca no se aleja al notar al jugador: se queda tranquila cerca.
			# Si recibió un golpe, huir_restante mantiene activa la huida temporal.
			if tipo_animal == "Vaca" and distancia < 5.5 and huir_restante <= 0.0:
				velocidad_animal = 0.0
			animal.set_meta("rumbo", rumbo)
			animal.set_meta("cambio_rumbo", cambio)
			# V56: acelerar y girar gradualmente para evitar cambios bruscos.
			var velocidad_actual = float(animal.get_meta("velocidad_suave_v56", 0.0))
			velocidad_actual = move_toward(velocidad_actual, velocidad_animal, delta_ia * 2.8)
			# V125: evitar recalcular muchas muestras de agua en cada frame por animal.
			var reloj_rumbo_agua_v125 = maxf(0.0, float(animal.get_meta("reloj_rumbo_seguro_fauna_v125", 0.0)) - delta_ia)
			var rumbo_deseado_agua_v125 = rumbo.normalized() if rumbo.length_squared() > 0.001 else Vector3.ZERO
			var rumbo_anterior_agua_v125: Vector3 = animal.get_meta("rumbo_deseado_agua_v125", Vector3.ZERO)
			var rumbo_seguro_v117: Vector3 = animal.get_meta("rumbo_seguro_fauna_v125", Vector3.ZERO)
			var cambio_rumbo_agua_v125 = rumbo_deseado_agua_v125.length_squared() > 0.001 and (rumbo_anterior_agua_v125.length_squared() < 0.001 or rumbo_anterior_agua_v125.dot(rumbo_deseado_agua_v125) < 0.90)
			if reloj_rumbo_agua_v125 <= 0.0 or cambio_rumbo_agua_v125:
				rumbo_seguro_v117 = rumbo_fauna_evitar_agua_v117(animal.global_position, rumbo)
				animal.set_meta("rumbo_seguro_fauna_v125", rumbo_seguro_v117)
				animal.set_meta("rumbo_deseado_agua_v125", rumbo_deseado_agua_v125)
				reloj_rumbo_agua_v125 = 0.22 + randf_range(0.0, 0.06)
			animal.set_meta("reloj_rumbo_seguro_fauna_v125", reloj_rumbo_agua_v125)
			if rumbo_seguro_v117.length_squared() > 0.001:
				rumbo = rumbo_seguro_v117
			else:
				velocidad_actual = 0.0
				velocidad_animal = 0.0
			animal.set_meta("velocidad_suave_v56", velocidad_actual)
			# V57: reproducir clips de marcha si el GLB incluye un esqueleto animado.
			animar_fauna_glb_v57(animal, velocidad_actual)

			var direccion_actual: Vector3 = animal.get_meta("direccion_suave_v56", rumbo)
			# V65: conservar un rumbo estable para que la vaca no gire en el lugar.
			if tipo_animal == "Vaca" and huir_restante <= 0.0:
				if velocidad_animal <= 0.01:
					rumbo = direccion_actual
				elif rumbo.length_squared() > 0.01:
					var rumbo_vaca_v65 = rumbo.normalized()
					var frente_vaca_v65 = direccion_actual.normalized()
					if frente_vaca_v65.length_squared() > 0.01 and frente_vaca_v65.dot(rumbo_vaca_v65) < 0.0:
						rumbo = frente_vaca_v65
						animal.set_meta("rumbo", rumbo)
			if rumbo.length_squared() > 0.01:
				if tipo_animal == "Vaca" and huir_restante > 0.0:
					# Durante la huida, orientación y desplazamiento usan exactamente el mismo vector.
					direccion_actual = rumbo.normalized()
				else:
					# Girar el cuerpo hacia el rumbo antes de avanzar: evita invertir el modelo.
					var deseada = rumbo.normalized()
					if direccion_actual.length_squared() < 0.001:
						direccion_actual = deseada
					var angulo = direccion_actual.signed_angle_to(deseada, Vector3.UP)
					var giro_fauna_v64 = clampf(angulo, -delta_ia * (1.8 if tipo_animal == "Vaca" else 5.0), delta_ia * (1.8 if tipo_animal == "Vaca" else 5.0))
					direccion_actual = direccion_actual.rotated(Vector3.UP, giro_fauna_v64).normalized()
					# Mientras gira, reduce el avance para no patinar de costado.
					velocidad_actual *= clampf(1.0 - abs(angulo) / PI, 0.0, 1.0)
				var destino_animal = animal.global_position + direccion_actual
				animal.look_at(Vector3(destino_animal.x, animal.global_position.y, destino_animal.z), Vector3.UP)
			animal.set_meta("direccion_suave_v56", direccion_actual)
			var empuje_fauna_v117: Vector3 = animal.get_meta("impulso_empuje_v117", Vector3.ZERO)
			if empuje_fauna_v117.length_squared() > 0.05:
				animal.velocity.x = empuje_fauna_v117.x
				animal.velocity.z = empuje_fauna_v117.z
				animal.velocity.y = maxf(animal.velocity.y, empuje_fauna_v117.y)
				empuje_fauna_v117.x = move_toward(empuje_fauna_v117.x, 0.0, delta_ia * 7.0)
				empuje_fauna_v117.z = move_toward(empuje_fauna_v117.z, 0.0, delta_ia * 7.0)
				empuje_fauna_v117.y = move_toward(empuje_fauna_v117.y, 0.0, delta_ia * 4.0)
				animal.set_meta("impulso_empuje_v117", empuje_fauna_v117)
				velocidad_actual = 0.0
			else:
				animal.velocity.x = direccion_actual.x * velocidad_actual
				animal.velocity.z = direccion_actual.z * velocidad_actual
			if not animal.is_on_floor():
				animal.velocity.y -= 9.8 * delta_ia
			elif animal.velocity.y < 0.0:
				animal.velocity.y = 0.0
			animal.move_and_slide()
			var fase = float(animal.get_meta("fase_movimiento", 0.0)) + delta_ia * clampf(velocidad_actual * 2.6, 0.4, 12.0)
			animal.set_meta("fase_movimiento", fase)
			var patas_moviles: Array = animal.get_meta("patas_v53", [])
			for pata_i in range(patas_moviles.size()):
				var pata_movible = patas_moviles[pata_i] as Node3D
				if is_instance_valid(pata_movible):
					var fase_pata = fase + (PI if pata_i == 1 or pata_i == 2 else 0.0)
					pata_movible.rotation.x = sin(fase_pata) * (0.18 if distancia > 8.0 else 0.34)
			var cola_vaca = animal.get_meta("cola_v53", null) as Node3D
			if cola_vaca != null and is_instance_valid(cola_vaca):
				cola_vaca.rotation.x = sin(fase * 0.55) * 0.13
				cola_vaca.rotation.z = sin(fase * 0.8) * 0.10
			# V117: la altura del animal ahora la resuelven la gravedad y el suelo.
			var lobo_glb = animal.get_meta("modelo_externo_v54", null) as Node3D
			if lobo_glb != null and is_instance_valid(lobo_glb):
				# Movimiento sutil mientras llega el modelo con esqueleto y clips reales.
				lobo_glb.position.y = abs(sin(fase * 1.4)) * (0.008 if distancia > 8.0 else 0.025)
				lobo_glb.rotation.z = sin(fase * 0.7) * (0.018 if distancia > 8.0 else 0.035)


		# Necesidades de supervivencia: el cansancio aumenta durante la exploración.
		hambre = maxf(0.0, hambre - delta * 0.025)
		sed = maxf(0.0, sed - delta * 0.04)
		if not nadando:
			cansancio = minf(cansancio_max, cansancio + delta * 1.15)

		if hambre <= 0.0:
			vida -= delta * 1.5
			mostrar_flash_danio(delta * 1.5)
		if sed <= 0.0:
			vida -= delta * 2.5
			mostrar_flash_danio(delta * 2.5)
		if cansancio <= 0.0 and not nadando:
			vida -= delta * 0.8
			mostrar_flash_danio(delta * 0.8)

		if vida <= 0:
			iniciar_muerte()
			return

	else:
		if nadando:
			actualizar_superficie_nado(delta, false)
			if muriendo:
				return

	if mostrar_rendimiento and etiqueta_rendimiento != null:
		reloj_rendimiento += delta
		if reloj_rendimiento >= 0.50:
			reloj_rendimiento = 0.0
			var nombre_calidad = "BAJA" if calidad_grafica == 0 else ("MEDIA" if calidad_grafica == 1 else "ALTA")
			etiqueta_rendimiento.text = "FPS: %d  |  CALIDAD: %s  |  OBJETOS CERCANOS: %d" % [Engine.get_frames_per_second(), nombre_calidad, nodos_visibles_activos]

	if aviso_reloj > 0:
		aviso_reloj -= delta
		if aviso_reloj <= 0:
			aviso.text = ""

	hud_reloj += delta
	if hud_reloj >= 0.25:
		hud_reloj = 0
		if not terminado and not muriendo and not reapareciendo:
			actualizar_hud()
			actualizar_objetivo_hud()


# V39: colinas transitables y cascadas decorativas de bajo coste.
func altura_colina_v39(x: float, z: float, radio: float, alto: float) -> float:
	var d = Vector2(x, z).length() / radio
	var borde = maxf(0.0, 1.0 - d * d)
	return alto * borde * borde

func crear_paisajes_v39():
	var candidatos = [
		Vector3(-205, 0, 205), Vector3(205, 0, 205), Vector3(205, 0, -205), Vector3(-205, 0, -205),
		Vector3(0, 0, 230), Vector3(0, 0, -245), Vector3(230, 0, 0), Vector3(-230, 0, 0),
		Vector3(350, 0, -180), Vector3(-350, 0, 180), Vector3(350, 0, 380), Vector3(-350, 0, -180),
		Vector3(-280, 0, -215), Vector3(280, 0, 215), Vector3(-280, 0, 215), Vector3(280, 0, -215),
		Vector3(-390, 0, 35), Vector3(390, 0, 35)
	]
	var creadas = 0
	for p in candidatos:
		var libre = true
		for punto in objetos_mapa:
			if Vector2(p.x - punto.x, p.z - punto.z).length() < 20.0:
				libre = false
				break
		# Evitar que la colina tape un lago o un rio.
		for zona in zonas_lago:
			var centro_lago_v66: Vector3 = zona["centro"]
			var radio_lago_v66: Vector2 = zona["radio"]
			if Vector2(p.x - centro_lago_v66.x, p.z - centro_lago_v66.z).length() < 25.0 + maxf(radio_lago_v66.x, radio_lago_v66.y) + 2.0:
				libre = false
		for tramo in segmentos_rio:
			var inicio_v66: Vector3 = tramo["inicio"]
			var fin_v66: Vector3 = tramo["fin"]
			if distancia_a_segmento_2d(Vector2(p.x, p.z), Vector2(inicio_v66.x, inicio_v66.z), Vector2(fin_v66.x, fin_v66.z)) < 25.0 + float(tramo["ancho"]) + 2.0:
				libre = false
		var cerca_castillo_v141 = false
		for centro_castillo_v141 in [Vector3(-365, 0, -115), Vector3(872, 0, 876)]:
			if Vector2(p.x - centro_castillo_v141.x, p.z - centro_castillo_v141.z).length() < 58.0:
				cerca_castillo_v141 = true
				break
		if not libre or esta_en_lago_o_rio(p) or esta_cerca_de_montana_v102(p, 18.0) or cerca_castillo_v141 or esta_en_reserva_aldea_v155(p, 30.0):
			continue
		var radio_colina_v102 = 20.0 + float(creadas % 4) * 3.0
		var alto_colina_v102 = 8.0 + float(creadas % 4) * 2.0
		crear_colina_v39(p, radio_colina_v102, alto_colina_v102, creadas % 4 == 0)
		creadas += 1
		if creadas >= 10:
			break

func umbral_roca_montana_v109(punto: Vector3, alto: float, fase: float) -> float:
	# Ondulación determinista: rompe el borde circular sin alterar la geometría ni la colisión.
	var onda_larga = sin(punto.x * 0.075 + fase) * 0.48 + cos(punto.z * 0.092 - fase * 0.7) * 0.34
	var onda_corta = sin((punto.x + punto.z) * 0.14 + fase * 1.7) * 0.18
	return alto * (0.54 + (onda_larga + onda_corta) * 0.055)


func crear_colina_v39(pos: Vector3, radio: float, alto: float, con_cascada: bool, con_vegetacion: bool = true, variante_v105: int = 0):
	var raiz = StaticBody3D.new()
	raiz.name = "Montana_Redondeada_Cerrada_V105"
	raiz.position = pos
	raiz.collision_layer = 1
	raiz.collision_mask = 1
	raiz.set_meta("ef_no_desactivar_colision", true)
	add_child(raiz)

	# Tapa superior, laterales y base: la malla visual tendrá volumen completo.
	var superficie = SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	superficie.set_smooth_group(0)
	var superficie_lateral_v105 = SurfaceTool.new()
	superficie_lateral_v105.begin(Mesh.PRIMITIVE_TRIANGLES)
	var superficie_roca_v108 = SurfaceTool.new()
	superficie_roca_v108.begin(Mesh.PRIMITIVE_TRIANGLES)
	var usar_cumbre_roca_v108 = not con_vegetacion
	var colision_st = SurfaceTool.new()
	colision_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var segmentos = 48
	var anillos = 20
	var fase = fposmod(absf(pos.x * 0.17 + pos.z * 0.11) + float(variante_v105) * 1.37, TAU)
	var puntos_anillos: Array[PackedVector3Array] = []

	for anillo in range(1, anillos + 1):
		var puntos = PackedVector3Array()
		var proporcion = float(anillo) / float(anillos)
		for segmento in range(segmentos):
			var angulo = TAU * float(segmento) / float(segmentos)
			var irregularidad = 1.0 + 0.095 * sin(angulo * 3.0 + fase) + 0.052 * cos(angulo * 5.0 - fase) + 0.025 * sin(angulo * 7.0 + fase * 0.6) + 0.018 * sin(angulo * 11.0 + fase * 1.4)
			var distancia = radio * proporcion * irregularidad
			var normalizado = clampf(distancia / radio, 0.0, 1.0)
			var perfil = pow(maxf(0.0, 1.0 - normalizado), 1.38)
			var crestas = 0.82 + 0.12 * sin(angulo * 3.0 + fase) + 0.075 * cos(angulo * 5.0 - fase) + 0.035 * sin(angulo * 8.0 + fase * 0.4) + 0.045 * cos(angulo * 7.0 + fase * 1.2) + 0.022 * sin(angulo * 11.0 - fase)
			var angulo_pico = fase + float(variante_v105 % 4) * 1.08
			var diferencia_pico = absf(wrapf(angulo - angulo_pico, -PI, PI))
			var pico_secundario = exp(-pow(diferencia_pico / 0.38, 2.0)) * exp(-pow((normalizado - 0.28) / 0.19, 2.0)) * 0.24
			var angulo_pico_terciario = angulo_pico + PI * 0.78
			var diferencia_pico_terciario = absf(wrapf(angulo - angulo_pico_terciario, -PI, PI))
			var pico_terciario = exp(-pow(diferencia_pico_terciario / 0.31, 2.0)) * exp(-pow((normalizado - 0.54) / 0.17, 2.0)) * 0.20
			var rugosidad_angular = (0.022 * sin(angulo * 11.0 + fase * 1.6) + 0.014 * cos(angulo * 13.0 - fase * 0.8)) * proporcion
			var detalle = 0.97 + 0.035 * sin(angulo * 4.0 + fase) * proporcion
			var altura_local = alto * (perfil * crestas * detalle + pico_secundario * perfil + pico_terciario * perfil + rugosidad_angular * perfil)
			puntos.append(Vector3(cos(angulo) * distancia, altura_local + 0.035, sin(angulo) * distancia))
		puntos_anillos.append(puntos)

	var centro_superficie = Vector3(0.0, alto * 0.82 + 0.035, 0.0)
	for segmento in range(segmentos):
		var siguiente = (segmento + 1) % segmentos
		var triangulo_centro_v108: Array[Vector3] = [
			centro_superficie,
			puntos_anillos[0][siguiente],
			puntos_anillos[0][segmento]
		]
		var altura_media_centro_v108 = (triangulo_centro_v108[0].y + triangulo_centro_v108[1].y + triangulo_centro_v108[2].y) / 3.0
		var centro_tri_centro_v109 = (triangulo_centro_v108[0] + triangulo_centro_v108[1] + triangulo_centro_v108[2]) / 3.0
		var limite_roca_centro_v109 = umbral_roca_montana_v109(centro_tri_centro_v109, alto, fase)
		var destino_centro_v108 = superficie_roca_v108 if usar_cumbre_roca_v108 and altura_media_centro_v108 > limite_roca_centro_v109 else superficie
		for vertice in triangulo_centro_v108:
			destino_centro_v108.add_vertex(vertice)
			colision_st.add_vertex(vertice)

	for anillo in range(anillos - 1):
		for segmento in range(segmentos):
			var siguiente = (segmento + 1) % segmentos
			var a = puntos_anillos[anillo][segmento]
			var b = puntos_anillos[anillo][siguiente]
			var c = puntos_anillos[anillo + 1][segmento]
			var d = puntos_anillos[anillo + 1][siguiente]
			var triangulos_v108: Array = [[a, b, c], [c, b, d]]
			for triangulo_v108 in triangulos_v108:
				var altura_media_v108 = (triangulo_v108[0].y + triangulo_v108[1].y + triangulo_v108[2].y) / 3.0
				var centro_tri_v109 = (triangulo_v108[0] + triangulo_v108[1] + triangulo_v108[2]) / 3.0
				var limite_roca_v109 = umbral_roca_montana_v109(centro_tri_v109, alto, fase)
				var destino_v108 = superficie_roca_v108 if usar_cumbre_roca_v108 and altura_media_v108 > limite_roca_v109 else superficie
				for vertice in triangulo_v108:
					destino_v108.add_vertex(vertice)
					colision_st.add_vertex(vertice)

	# Cerramos los laterales en la parte inferior del terreno.
	var base_y = -3.0
	for segmento in range(segmentos):
		var siguiente = (segmento + 1) % segmentos
		var cima_a = puntos_anillos[anillos - 1][segmento]
		var cima_b = puntos_anillos[anillos - 1][siguiente]
		var base_a = Vector3(cima_a.x, base_y, cima_a.z)
		var base_b = Vector3(cima_b.x, base_y, cima_b.z)
		for vertice in [cima_a, base_a, cima_b, cima_b, base_a, base_b]:
			superficie_lateral_v105.add_vertex(vertice)
			colision_st.add_vertex(vertice)
		for vertice in [Vector3(0.0, base_y, 0.0), base_b, base_a]:
			superficie_lateral_v105.add_vertex(vertice)
			colision_st.add_vertex(vertice)

	superficie.generate_normals()
	var malla = superficie.commit()
	var visual = MeshInstance3D.new()
	visual.name = "Superficie_Montana_V105"
	visual.mesh = malla
	visual.material_override = crear_material_suelo_montana_doble_v105()
	print("ECLIPSE V109: límite de roca orgánico; forma y colisión de montañas conservadas.")
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(visual)

	# Cumbre rocosa separada por altura, con el material Rock PBR; las laderas inferiores mantienen Grass.
	if usar_cumbre_roca_v108:
		superficie_roca_v108.generate_normals()
		var malla_cumbre_v108 = superficie_roca_v108.commit()
		if malla_cumbre_v108 != null and malla_cumbre_v108.get_surface_count() > 0:
			var visual_cumbre_v108 = MeshInstance3D.new()
			visual_cumbre_v108.name = "Cumbre_Rocosa_V108"
			visual_cumbre_v108.mesh = malla_cumbre_v108
			visual_cumbre_v108.material_override = crear_material_roca_texturizado_v106(true)
			visual_cumbre_v108.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			raiz.add_child(visual_cumbre_v108)

	superficie_lateral_v105.generate_normals()
	var malla_lateral_v105 = superficie_lateral_v105.commit()
	var visual_lateral_v105 = MeshInstance3D.new()
	visual_lateral_v105.name = "Laterales_Rocosos_V105"
	visual_lateral_v105.mesh = malla_lateral_v105
	visual_lateral_v105.material_override = crear_material_roca_doble_v105(Color("#77766f"))
	visual_lateral_v105.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if calidad_grafica >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(visual_lateral_v105)

	var malla_cerrada = colision_st.commit()
	var forma_colision = malla_cerrada.create_trimesh_shape()
	if forma_colision is ConcavePolygonShape3D:
		forma_colision.backface_collision = true
	var col = CollisionShape3D.new()
	col.name = "Colision_Montana_Cerrada_V105"
	col.shape = forma_colision
	col.disabled = false
	raiz.add_child(col)

	if con_vegetacion:
		# Vegetación ligera sobre colinas menores; las montañas principales quedan despejadas.
		var rng = RandomNumberGenerator.new()
		rng.seed = int(absf(pos.x * 13.0 + pos.z * 31.0))
		var tronco = CylinderMesh.new()
		tronco.top_radius = 0.15
		tronco.bottom_radius = 0.22
		tronco.height = 2.6
		var copa = SphereMesh.new()
		copa.radius = 1.35
		copa.height = 2.5
		copa.radial_segments = 8
		copa.rings = 4
		var arboles = 12
		var troncos = MultiMesh.new()
		troncos.transform_format = MultiMesh.TRANSFORM_3D
		troncos.mesh = tronco
		troncos.instance_count = arboles
		var copas = MultiMesh.new()
		copas.transform_format = MultiMesh.TRANSFORM_3D
		copas.mesh = copa
		copas.instance_count = arboles
		for i in range(arboles):
			var angulo = TAU * float(i) / float(arboles)
			var r = rng.randf_range(7.0, radio * 0.68)
			var x = cos(angulo) * r
			var z = sin(angulo) * r
			if con_cascada and z > 0.0 and absf(x) < 5.0:
				x += 7.0
			var distancia_relativa = Vector2(x, z).length() / radio
			var y = alto * pow(maxf(0.0, 1.0 - distancia_relativa), 1.38) + 0.04
			troncos.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, y + 1.3, z)))
			copas.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, y + 3.1, z)))
		var vt = MultiMeshInstance3D.new()
		vt.multimesh = troncos
		vt.material_override = obtener_material_visual(Color("#72513b"))
		raiz.add_child(vt)
		var vc = MultiMeshInstance3D.new()
		vc.multimesh = copas
		vc.material_override = crear_material_hojas(Color("#477d45"))
		raiz.add_child(vc)
		if con_cascada:
			crear_cascada_v39(raiz, radio, alto)

	objetos_mapa.append(pos)
	zonas_montana_v102.append({"centro": pos, "radio": radio + 4.0})
	registrar_culling_visual(raiz, 360.0)



func crear_material_cascada() -> ShaderMaterial:
	var clave = "cascada_fluida_v1"
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec2 uv_cascada;
void vertex() {
	uv_cascada = UV;
}
void fragment() {
	float flujo = sin(uv_cascada.y * 48.0 - TIME * 3.2 + sin(uv_cascada.x * 22.0) * 1.8);
	float velo = sin(uv_cascada.y * 17.0 - TIME * 2.1 + uv_cascada.x * 9.0);
	float espuma_linea = smoothstep(0.76, 0.96, flujo * 0.5 + 0.5);
	float brillo = smoothstep(0.45, 0.95, velo * 0.5 + 0.5);
	vec3 agua_profunda = vec3(0.10, 0.39, 0.49);
	vec3 agua_clara = vec3(0.48, 0.79, 0.83);
	vec3 color = mix(agua_profunda, agua_clara, 0.38 + brillo * 0.34);
	color = mix(color, vec3(0.86, 0.96, 0.94), espuma_linea * 0.58);
	ALBEDO = color;
	ROUGHNESS = 0.20;
	METALLIC = 0.04;
	SPECULAR = 0.85;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	materiales_compartidos[clave] = material
	return material


func crear_material_espuma_cascada() -> ShaderMaterial:
	var clave = "espuma_cascada_v1"
	if materiales_compartidos.has(clave):
		return materiales_compartidos[clave] as ShaderMaterial
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec2 uv_espuma;
void vertex() {
	uv_espuma = UV;
}
void fragment() {
	float onda = sin(uv_espuma.x * 34.0 + TIME * 1.8) * cos(uv_espuma.y * 27.0 - TIME * 1.5);
	float centro = 1.0 - smoothstep(0.12, 0.50, length((uv_espuma - vec2(0.5)) * vec2(1.0, 1.8)));
	float burbujas = smoothstep(0.56, 0.88, fract(sin(dot(floor(uv_espuma * 22.0), vec2(12.9, 78.2))) * 43758.5));
	float alpha = clamp(0.12 + centro * 0.25 + burbujas * 0.10 + max(onda, 0.0) * 0.10, 0.0, 0.62);
	ALBEDO = vec3(0.72, 0.90, 0.91);
	ROUGHNESS = 0.28;
	ALPHA = alpha;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	materiales_compartidos[clave] = material
	return material


func crear_cascada_v39(padre: Node3D, radio: float, alto: float):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(14):
		var v1 = float(i) / 14.0
		var v2 = float(i + 1) / 14.0
		var z1 = 2.0 + float(i) * 1.55
		var z2 = 2.0 + float(i + 1) * 1.55
		var ancho = 1.35 + float(i) * 0.035
		var y1 = altura_colina_v39(0, z1, radio, alto) + 0.14
		var y2 = altura_colina_v39(0, z2, radio, alto) + 0.14
		var a = Vector3(-ancho, y1, z1)
		var b = Vector3(ancho, y1, z1)
		var c = Vector3(-ancho, y2, z2)
		var d = Vector3(ancho, y2, z2)
		st.set_uv(Vector2(0.0, v1))
		st.add_vertex(a)
		st.set_uv(Vector2(1.0, v1))
		st.add_vertex(b)
		st.set_uv(Vector2(0.0, v2))
		st.add_vertex(c)
		st.set_uv(Vector2(1.0, v1))
		st.add_vertex(b)
		st.set_uv(Vector2(1.0, v2))
		st.add_vertex(d)
		st.set_uv(Vector2(0.0, v2))
		st.add_vertex(c)
	st.generate_normals()
	var agua = MeshInstance3D.new()
	agua.name = "Cortina_Agua_Animada"
	agua.mesh = st.commit()
	agua.material_override = crear_material_cascada()
	agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(agua)

	# Espuma clara y movimiento al pie de la cascada.
	var espuma = MeshInstance3D.new()
	var plano_espuma = PlaneMesh.new()
	plano_espuma.size = Vector2(5.4, 2.5)
	espuma.mesh = plano_espuma
	espuma.position = Vector3(0, 0.10, 24.5)
	espuma.material_override = crear_material_espuma_cascada()
	espuma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(espuma)

# V124: controlador común de animaciones reales para toda la fauna GLB.
func animar_fauna_glb_v57(animal: Node3D, velocidad: float):
	if not animal.has_meta("clips_fauna_v124"):
		var datos: Array = []
		var pivote = animal.get_node_or_null("ModeloExternoV55")
		if pivote == null:
			pivote = animal.get_node_or_null("Lobo_GLb_Externo")
		if pivote == null:
			pivote = animal.get_node_or_null("Modelo_Guardian_GLb_V144")
		if pivote == null:
			pivote = animal.get_node_or_null("Modelo_Guardian_GLb_V145")
		if pivote != null:
			var reproductores: Array[AnimationPlayer] = []
			recopilar_animadores_fauna_v123(pivote, reproductores)
			for reproductor in reproductores:
				var reposo = ""
				var caminar = ""
				var correr = ""
				for clip in reproductor.get_animation_list():
					var nombre = str(clip).to_lower()
					if ("idle" in nombre or "rest" in nombre or "reposo" in nombre) and not ("hitreact" in nombre or "headlow" in nombre):
						if nombre == "idle" or nombre == "rest" or nombre == "reposo":
							reposo = str(clip)
						elif reposo == "":
							reposo = str(clip)
					if "gallop" in nombre or "run" in nombre or "sprint" in nombre or "jog" in nombre:
						if nombre == "gallop" or nombre == "run" or nombre == "sprint" or nombre == "jog":
							correr = str(clip)
						elif correr == "":
							correr = str(clip)
					if "walk" in nombre or "trot" in nombre:
						if nombre == "walk" or nombre == "trot":
							caminar = str(clip)
						elif caminar == "":
							caminar = str(clip)
				datos.append([reproductor, reposo, caminar, correr])
		animal.set_meta("clips_fauna_v124", datos)

	for dato in animal.get_meta("clips_fauna_v124", []):
		var reproductor = dato[0] as AnimationPlayer
		if not is_instance_valid(reproductor):
			continue
		var reposo = str(dato[1])
		var caminar = str(dato[2])
		var correr = str(dato[3])
		var elegido = reposo
		if velocidad > 2.5 and correr != "":
			elegido = correr
		elif velocidad > 0.18:
			elegido = caminar if caminar != "" else correr
		if elegido != "" and (reproductor.current_animation != elegido or not reproductor.is_playing()):
			var clip_anim = reproductor.get_animation(elegido)
			if clip_anim != null:
				clip_anim.loop_mode = Animation.LOOP_LINEAR
			reproductor.play(elegido, 0.18)


# V63: detalles de piedra agrupados en una sola MultiMesh por fortaleza.
func agregar_mamposteria_v63(padre: Node3D, piedra: Color, ancho: float, fondo: float):
	var piezas: Array[Transform3D] = []
	var rng = RandomNumberGenerator.new()
	rng.seed = 6301
	# Juntas escalonadas de las caras exteriores; no tapan la entrada.
	for fila in range(1, 10):
		var y = float(fila) + 0.03
		for j in range(25):
			var x = -30.0 + float(j) * 2.5 + (1.25 if fila % 2 == 1 else 0.0)
			if x < 31.0:
				piezas.append(Transform3D(Basis.IDENTITY.scaled(Vector3(2.35, 0.07, 0.07)), Vector3(x, y, -fondo * 0.5 - 0.78)))
				if abs(x) > 6.0:
					piezas.append(Transform3D(Basis.IDENTITY.scaled(Vector3(2.35, 0.07, 0.07)), Vector3(x, y, fondo * 0.5 + 0.78)))
		for j in range(21):
			var z = -25.0 + float(j) * 2.5 + (1.25 if fila % 2 == 1 else 0.0)
			if z < 27.0:
				for lado in [-1.0, 1.0]:
					piezas.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.07, 0.07, 2.35)), Vector3(lado * (ancho * 0.5 + 0.78), y, z)))
	var bloque = BoxMesh.new()
	bloque.size = Vector3.ONE
	var lote = MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	lote.mesh = bloque
	lote.instance_count = piezas.size()
	for i in range(piezas.size()):
		lote.set_instance_transform(i, piezas[i])
		lote.set_instance_color(i, piedra.darkened(rng.randf_range(0.12, 0.22)))
	var visual = MultiMeshInstance3D.new()
	visual.name = "JuntasPiedraV63"
	visual.multimesh = lote
	var material = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.95
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(visual)


# V69: modelos de naturaleza importados. Si faltan, se conserva la montana anterior.
func colocar_modelo_natural_v69(padre: Node3D, archivo: String, centro: Vector3, tamano: Vector3, colision_real: bool = false, mantener_proporcion: bool = false, mostrar_dos_caras: bool = false, solo_colision_suelo_v101: bool = false, incluir_puentes_v103: bool = false) -> bool:
	var ruta = archivo
	if not ruta.begins_with("res://"):
		ruta = "res://assets/models/Naturaleza/" + ruta
	var diagnosticar_granito_v95 = ruta.ends_with("granite-cliff-end-slope.glb")
	if not ResourceLoader.exists(ruta):
		if diagnosticar_granito_v95:
			push_error("V95 HELPER: ResourceLoader.exists = false para " + ruta)
		return false
	var escena = load(ruta) as PackedScene
	if escena == null:
		if diagnosticar_granito_v95:
			push_error("V95 HELPER: load() no devolvió PackedScene para " + ruta)
		return false
	var instancia = escena.instantiate()
	var modelo = instancia as Node3D
	if modelo == null:
		if diagnosticar_granito_v95:
			push_error("V95 HELPER: la escena no tiene raíz Node3D para " + ruta)
		if instancia != null:
			instancia.free()
		return false
	var pivote = Node3D.new()
	padre.add_child(pivote)
	pivote.add_child(modelo)
	# Actualizar las transformaciones antes de medir el modelo importado.
	pivote.force_update_transform()
	modelo.force_update_transform()
	var mallas = modelo.find_children("*", "MeshInstance3D", true, false)
	if modelo is MeshInstance3D:
		mallas.append(modelo)
	var caja = AABB()
	var tiene_caja = false
	for nodo in mallas:
		var malla = nodo as MeshInstance3D
		if malla == null or malla.mesh == null:
			continue
		malla.visible = true
		var caja_local: AABB = (pivote.global_transform.affine_inverse() * malla.global_transform) * malla.get_aabb()
		if tiene_caja:
			caja = caja.merge(caja_local)
		else:
			caja = caja_local
			tiene_caja = true
	if not tiene_caja or caja.size.x < 0.001 or caja.size.y < 0.001 or caja.size.z < 0.001:
		if diagnosticar_granito_v95:
			push_error("V95 HELPER: no encontró mallas con dimensiones válidas. MeshInstance3D detectadas: " + str(mallas.size()))
		pivote.queue_free()
		return false
	if diagnosticar_granito_v95:
		print("V95 HELPER: GLB válido; mallas=", mallas.size(), " dimensiones=", caja.size)

	var escala: Vector3
	if mantener_proporcion:
		# Una sola escala en los tres ejes: conserva la forma original del GLB.
		var escala_x = tamano.x / caja.size.x
		var escala_y = tamano.y / caja.size.y
		var escala_z = tamano.z / caja.size.z
		var escala_uniforme = minf(escala_x, minf(escala_y, escala_z))
		escala = Vector3.ONE * escala_uniforme
	else:
		escala = Vector3(tamano.x / caja.size.x, tamano.y / caja.size.y, tamano.z / caja.size.z)

	pivote.scale = escala
	pivote.position = centro - Vector3(caja.get_center().x * escala.x, caja.position.y * escala.y, caja.get_center().z * escala.z)
	pivote.force_update_transform()
	modelo.force_update_transform()

	# Algunas rocas tienen caras de una sola orientacion; duplicar material sin perder texturas.
	if mostrar_dos_caras:
		for nodo in mallas:
			var malla = nodo as MeshInstance3D
			if malla == null or malla.mesh == null:
				continue
			for superficie in range(malla.mesh.get_surface_count()):
				var original = malla.get_active_material(superficie)
				if original is BaseMaterial3D:
					var doble = original.duplicate() as BaseMaterial3D
					doble.cull_mode = BaseMaterial3D.CULL_DISABLED
					malla.set_surface_override_material(superficie, doble)

	# Colisión de terreno. En V101 puede limitarse al nodo Ground para no
	# bloquear el paso con árboles, rocas, hierba u otros adornos del GLB.
	if colision_real:
		var inversa: Transform3D = padre.global_transform.affine_inverse()
		var colisiones_creadas_v101 = 0
		var colisiones_suelo_v103 = 0
		var colisiones_puente_v103 = 0
		for nodo in mallas:
			var malla = nodo as MeshInstance3D
			if malla == null or malla.mesh == null:
				continue
			var es_suelo_v101 = false
			var es_puente_v103 = false
			if solo_colision_suelo_v101:
				var actual_suelo_v101: Node = malla
				while actual_suelo_v101 != null and actual_suelo_v101 != pivote:
					var nombre_suelo_v101 = actual_suelo_v101.name.to_lower()
					if "ground" in nombre_suelo_v101 or "terrain" in nombre_suelo_v101 or "suelo" in nombre_suelo_v101:
						es_suelo_v101 = true
					if incluir_puentes_v103 and ("rope_bridge" in nombre_suelo_v101 or "bridge" in nombre_suelo_v101 or "walkway" in nombre_suelo_v101 or "deck" in nombre_suelo_v101):
						es_puente_v103 = true
					actual_suelo_v101 = actual_suelo_v101.get_parent()
				if not es_suelo_v101 and not es_puente_v103:
					continue
			var caras = malla.mesh.get_faces()
			if caras.size() < 3:
				continue
			var transformacion: Transform3D = inversa * malla.global_transform
			var vertices = PackedVector3Array()
			for vertice in caras:
				vertices.append(transformacion * vertice)
			var forma = ConcavePolygonShape3D.new()
			forma.set_faces(vertices)
			forma.backface_collision = true
			var col = CollisionShape3D.new()
			col.shape = forma
			padre.add_child(col)
			colisiones_creadas_v101 += 1
			if es_puente_v103:
				colisiones_puente_v103 += 1
			elif es_suelo_v101:
				colisiones_suelo_v103 += 1
		if incluir_puentes_v103:
			print("V103 COLISIONES PASO: Ground=", colisiones_suelo_v103, " | Rope_Bridge=", colisiones_puente_v103, " | archivo=", ruta)
			if colisiones_puente_v103 == 0:
				push_warning("V103: no se detectó Rope_Bridge. Revisar nombres de nodos importados en " + ruta)
		if solo_colision_suelo_v101 and colisiones_creadas_v101 == 0:
			push_warning("V101: no se encontró una malla Ground para la colisión en " + ruta)
	return true

func crear_montana_natural_v69(pos: Vector3, ancho: float, alto: float) -> bool:
	var raiz = StaticBody3D.new()
	raiz.position = pos
	raiz.set_meta("ef_no_desactivar_colision", true)
	add_child(raiz)
	var archivo = "Rock_Cliff_Chunk_01.glb"
	if pos.x < 0:
		archivo = "Rock_Formation_Balanced_01.glb"
	if not colocar_modelo_natural_v69(raiz, archivo, Vector3(0, -0.8, 0), Vector3(ancho * 2.0, alto * 1.95, ancho * 1.8)):
		raiz.queue_free()
		return false
	# Volumen aproximado para que el jugador no atraviese el centro.
	var col = CollisionShape3D.new()
	var forma = SphereShape3D.new()
	forma.radius = 1.0
	col.shape = forma
	col.position = Vector3(0, alto * 0.68, 0)
	col.scale = Vector3(ancho * 0.82, alto * 1.15, ancho * 0.72)
	raiz.add_child(col)
	# Piezas de acantilado alrededor de la base.
	for i in range(3):
		var angulo = TAU * float(i) / 3.0 + 0.4
		var base = Vector3(cos(angulo) * ancho * 0.62, -0.7, sin(angulo) * ancho * 0.62)
		colocar_modelo_natural_v69(raiz, "granite-cliff-ledge.glb", base, Vector3(ancho * 0.72, alto * 0.65, ancho * 0.62))
	objetos_mapa.append(pos)
	registrar_culling_visual(raiz, 300.0)
	return true


# V161: modelos decorativos de la Isla de Cristal.
# Las rutas coinciden con la carpeta isla_hielo del proyecto.
func crear_decoracion_isla_hielo_v161(pos: Vector3) -> void:
	var base = "res://assets/models/isla_hielo/"
	_poner_glb_visual_v144(self, base + "frozen-ice-tower.glb", "Torre_Hielo_V161", pos + Vector3(-24, 0.22, -18), Vector3(20, 24, 20))
	_poner_glb_visual_v144(self, base + "ice-cave-entrance.glb", "Cueva_Hielo_V161", pos + Vector3(25, 0.22, 28), Vector3(15, 10, 12))
	_poner_glb_visual_v144(self, base + "frozen-cliff-waterfall.glb", "Cascada_Hielo_V161", pos + Vector3(0, 0.22, -56), Vector3(22, 16, 15))
	_poner_glb_visual_v144(self, base + "frozen-winter-lake.glb", "Lago_Hielo_V161", pos + Vector3(24, 0.23, -22), Vector3(20, 1.5, 16))
	_poner_glb_visual_v144(self, base + "frozen-stone-ruins.glb", "Ruinas_Hielo_V161", pos + Vector3(-42, 0.22, -37), Vector3(15, 9, 15))
	var rng = RandomNumberGenerator.new()
	rng.seed = 8100 + 6 * 73
	for i in range(20):
		var angulo = TAU * float(i) / 12.0
		var punto = pos + Vector3(cos(angulo) * (43.0 if i % 2 == 0 else 62.0), 0.22, sin(angulo) * (43.0 if i % 2 == 0 else 62.0))
		_poner_glb_visual_v144(self, base + "snowy-pine-tree-set.glb", "Pinos_Hielo_V161_%02d" % i, punto, Vector3(8, 8, 8), rng.randf_range(0, TAU))
	for i in range(8):
		var angulo = TAU * float(i) / 8.0 + 0.2
		var punto = pos + Vector3(cos(angulo) * 39.0, 0.22, sin(angulo) * 39.0)
		_poner_glb_visual_v144(self, base + "ice-crystal-set.glb", "Cristales_Hielo_V161_%02d" % i, punto, Vector3(4, 3, 4), rng.randf_range(0, TAU))
	_poner_glb_visual_v144(self, base + "low-poly-ice-throne.glb", "Trono_Hielo_V161", pos + Vector3(-24, 0.22, -7), Vector3(3, 3, 3))


# V172: búsqueda recursiva de modelos GLB para packs con subcarpetas.
func _listar_glb_recursivos_v172(carpeta: String, salida: Array[String]) -> void:
	var directorio = DirAccess.open(carpeta)
	if directorio == null:
		return
	directorio.list_dir_begin()
	var entrada = directorio.get_next()
	while entrada != "":
		if directorio.current_is_dir():
			if not entrada.begins_with("."):
				_listar_glb_recursivos_v172(carpeta.path_join(entrada), salida)
		elif entrada.get_extension().to_lower() == "glb":
			var ruta = carpeta.path_join(entrada)
			if not salida.has(ruta):
				salida.append(ruta)
		entrada = directorio.get_next()
	directorio.list_dir_end()


func _resolver_modelo_mago_fuego_v172() -> String:
	var candidatos = [
		"res://assets/models/magos/mago_fuego.glb",
		"res://assets/models/magos/mago-fuego.glb",
		"res://assets/models/magos/fire-mage.glb",
		"res://assets/models/magos/fire_mage.glb",
		"res://assets/models/magos/Fire Mage.glb"
	]
	for ruta in candidatos:
		if ResourceLoader.exists(ruta):
			return ruta
	var encontrados: Array[String] = []
	_listar_glb_recursivos_v172("res://assets/models/magos", encontrados)
	for ruta in encontrados:
		var nombre = ruta.get_file().to_lower()
		if "fuego" in nombre or "fire" in nombre:
			return ruta
	push_warning("V172: no se encontró el GLB del Mago de Fuego dentro de res://assets/models/magos/. Revisá el nombre y la ubicación del archivo.")
	return ""


func _buscar_modelo_isla_fuego_v172(archivos: Array[String], palabras: Array[String]) -> String:
	for palabra in palabras:
		for ruta in archivos:
			if palabra in ruta.get_file().to_lower():
				return ruta
	return ""


func _es_nombre_cofre_isla_fuego_v177(nombre: String) -> bool:
	var texto = nombre.to_lower()
	return ("chest" in texto or "cofre" in texto or "treasure" in texto or "loot-box" in texto or "loot_box" in texto or "wooden-box" in texto or "wooden_box" in texto or "container" in texto or "crate" in texto or "box" in texto)


func _reducir_cofres_internos_glb_v177(raiz: Node3D) -> int:
	if raiz == null or not is_instance_valid(raiz):
		return 0
	var reducidos = 0
	var nodos: Array[Node3D] = []
	for nodo in raiz.find_children("*", "Node3D", true, false):
		if nodo is Node3D and nodo != raiz:
			nodos.append(nodo as Node3D)
	for nodo in nodos:
		if not is_instance_valid(nodo) or not _es_nombre_cofre_isla_fuego_v177(nodo.name):
			continue
		# Si un padre ya identifica el cofre completo, no se vuelve a reducir el hijo.
		var ancestro = nodo.get_parent()
		var dentro_de_cofre = false
		while ancestro != null and ancestro != raiz:
			if _es_nombre_cofre_isla_fuego_v177(ancestro.name):
				dentro_de_cofre = true
				break
			ancestro = ancestro.get_parent()
		if dentro_de_cofre:
			continue
		nodo.scale *= Vector3(0.32, 0.32, 0.32)
		reducidos += 1
	return reducidos


func _colocar_modelo_isla_fuego_v172(ruta: String, nombre: String, pos: Vector3, tamano: Vector3, giro: float = 0.0) -> bool:
	if ruta.is_empty() or not ResourceLoader.exists(ruta):
		return false
	var es_cofre_v177 = _es_nombre_cofre_isla_fuego_v177(ruta.get_file())
	var tamano_final_v177 = tamano
	if es_cofre_v177:
		# Cofre independiente: tamaño máximo de utilería normal, nunca de estructura.
		tamano_final_v177 = Vector3(1.15, 0.90, 1.00)
	var visual = _poner_glb_visual_v144(self, ruta, nombre, pos, tamano_final_v177, giro)
	if visual == null:
		return false
	var cofres_internos_v177 = _reducir_cofres_internos_glb_v177(visual)
	if es_cofre_v177:
		print("ECLIPSE V177: cofre independiente ajustado: ", ruta, " | tamaño objetivo=", tamano_final_v177)
	elif cofres_internos_v177 > 0:
		print("ECLIPSE V177: cofres dentro de otro GLB reducidos: ", cofres_internos_v177, " | modelo=", ruta)
	return true


# V172: incorpora todos los GLB de los dos packs de la Isla de Fuego.
# Busca tanto la carpeta ordenada en assets/models como la ubicación alternativa en mods.
func crear_decoracion_isla_fuego_v172(pos: Vector3) -> void:
	var archivos: Array[String] = []
	var raices = [
		"res://assets/models/isla_fuego",
		"res://mods/Isla de Fuego",
		"res://mods/Isla_de_Fuego",
		"res://mods/isla_fuego",
		"res://mods/isla-de-fuego"
	]
	for raiz in raices:
		_listar_glb_recursivos_v172(raiz, archivos)
	archivos.sort()
	for ruta_completa_v178 in archivos.duplicate():
		if _es_isla_fuego_flotante_v178(ruta_completa_v178):
			archivos.erase(ruta_completa_v178)

	if archivos.is_empty():
		push_warning("V178: no se encontraron GLB de Isla de Fuego. Revisá que Floating Volcano Island esté dentro de mods/isla_fuego/ (o assets/models/isla_fuego/).")
		print("ECLIPSE V172: 0 GLB de fuego encontrados. Raíces revisadas: ", raices)
		return

	# V175: distribución y escala de decoraciones ajustadas al tamaño reducido de la isla.
	var factor_distribucion_v173 = 0.56
	var factor_modelo_v173 = 0.75
	var usados: Array[String] = []
	var cargados = 0
	var ruta_volcan = _buscar_modelo_isla_fuego_v172(archivos, ["volcano", "volcan", "magma", "lava-mountain"])
	if not ruta_volcan.is_empty():
		if _colocar_modelo_isla_fuego_v172(ruta_volcan, "Volcan_Principal_V173", pos + Vector3(0, 0.22, -21 * factor_distribucion_v173), Vector3(34, 29, 34) * factor_modelo_v173, 0.18):
			usados.append(ruta_volcan)
			cargados += 1

	var ruta_templo = _buscar_modelo_isla_fuego_v172(archivos, ["fire-temple", "flame-temple", "temple", "fortress", "keep", "tower"])
	if not ruta_templo.is_empty() and not usados.has(ruta_templo):
		if _colocar_modelo_isla_fuego_v172(ruta_templo, "Templo_Fuego_V173", pos + Vector3(-29, 0.22, -12) * factor_distribucion_v173, Vector3(19, 22, 19) * factor_modelo_v173, -0.35):
			usados.append(ruta_templo)
			cargados += 1

	var ruta_forja = _buscar_modelo_isla_fuego_v172(archivos, ["forge", "foundry", "blacksmith"])
	if not ruta_forja.is_empty() and not usados.has(ruta_forja):
		if _colocar_modelo_isla_fuego_v172(ruta_forja, "Forja_Volcanica_V173", pos + Vector3(29, 0.22, -7) * factor_distribucion_v173, Vector3(17, 15, 17) * factor_modelo_v173, 0.55):
			usados.append(ruta_forja)
			cargados += 1

	var ruta_arena = _buscar_modelo_isla_fuego_v172(archivos, ["fire-arena", "arena", "colosseum"])
	if not ruta_arena.is_empty() and not usados.has(ruta_arena):
		if _colocar_modelo_isla_fuego_v172(ruta_arena, "Arena_Fuego_V173", pos + Vector3(0, 0.22, 28) * factor_distribucion_v173, Vector3(21, 11, 21) * factor_modelo_v173, 0.0):
			usados.append(ruta_arena)
			cargados += 1

	# Si los nombres del pack son genéricos, al menos uno se usa como punto visual dominante.
	if cargados == 0 and not archivos.is_empty():
		var ruta_centro = archivos[0]
		if _colocar_modelo_isla_fuego_v172(ruta_centro, "Estructura_Central_Fuego_V173", pos + Vector3(0, 0.22, -18) * factor_distribucion_v173, Vector3(27, 22, 27) * factor_modelo_v173, 0.0):
			usados.append(ruta_centro)
			cargados += 1

	var restantes: Array[String] = []
	for ruta in archivos:
		if not usados.has(ruta):
			restantes.append(ruta)

	# Reparte el resto de rocas, islas flotantes, pinchos, cristales y piezas de lava
	# alrededor del volcán, manteniendo despejada la zona de aparición al sur.
	var total_restantes = maxi(1, restantes.size())
	for i in range(restantes.size()):
		var ruta = restantes[i]
		var nombre = ruta.get_file().get_basename().to_lower()
		var angulo = TAU * float(i) / float(total_restantes) + 0.23
		if sin(angulo) > 0.56:
			angulo = wrapf(angulo + PI, 0.0, TAU)
		var radio = 34.0 + float(i % 4) * 7.0
		var altura = 0.22
		var tamano = Vector3(6.0, 7.0, 6.0)

		# V177: cofres, cajas y contenedores siempre son utilería pequeña.
		if _es_nombre_cofre_isla_fuego_v177(nombre):
			radio = 25.0 + float(i % 3) * 3.0
			tamano = Vector3(1.15, 0.90, 1.00)
		elif "island" in nombre or "islet" in nombre or "floating" in nombre or "sky" in nombre:
			radio = 49.0 + float(i % 3) * 5.0
			altura = 3.5 if ("floating" in nombre or "sky" in nombre) else 0.22
			tamano = Vector3(15.0, 8.0, 15.0)
		elif "lava" in nombre or "pool" in nombre or "river" in nombre:
			tamano = Vector3(12.0, 2.0, 10.0)
		elif "spike" in nombre or "pillar" in nombre or "crystal" in nombre:
			tamano = Vector3(5.5, 10.0, 5.5)
		elif "rock" in nombre or "obsidian" in nombre or "boulder" in nombre:
			tamano = Vector3(7.0, 6.0, 7.0)
		elif "volcano" in nombre or "volcan" in nombre or "magma" in nombre:
			tamano = Vector3(17.0, 15.0, 17.0)

		radio *= factor_distribucion_v173
		tamano *= factor_modelo_v173
		var punto = pos + Vector3(cos(angulo) * radio, altura, sin(angulo) * radio)
		var punto_spawn_v173 = Vector2(0.0, 30.0)
		if Vector2(punto.x - pos.x, punto.z - pos.z).distance_to(punto_spawn_v173) < 15.0:
			angulo = wrapf(angulo + PI, 0.0, TAU)
			punto = pos + Vector3(cos(angulo) * radio, altura, sin(angulo) * radio)
		if _colocar_modelo_isla_fuego_v172(ruta, "Decoracion_Fuego_V173_%02d" % i, punto, tamano, angulo + 0.4):
			cargados += 1

	# V174: segunda capa de decoración GLB para llenar los espacios grandes de la isla.
	# Reutiliza piezas distintas del pack a escala menor, distribuidas por sectores.
	var posiciones_extra_v174: Array[Vector3] = [
		Vector3(-52, 0, -34), Vector3(-59, 0, -3), Vector3(-49, 0, 31),
		Vector3(-29, 0, 52), Vector3(29, 0, 52), Vector3(50, 0, 34),
		Vector3(59, 0, 2), Vector3(43, 0, -40), Vector3(-34, 0, -45),
		Vector3(-39, 0, 18), Vector3(39, 0, 19), Vector3(32, 0, -32)
	]
	var decoraciones_extra_cargadas_v174 = 0
	var cantidad_extra_v174 = mini(posiciones_extra_v174.size(), restantes.size())
	for i in range(cantidad_extra_v174):
		# Muestrea el pack completo, no solo sus primeros archivos alfabéticos.
		var indice_extra_v174 = int(round(float(i) * float(restantes.size() - 1) / float(maxi(1, cantidad_extra_v174 - 1))))
		var ruta_extra_v174 = restantes[indice_extra_v174]
		var nombre_extra_v174 = ruta_extra_v174.get_file().get_basename().to_lower()
		var relativo_extra_v174: Vector3 = posiciones_extra_v174[i] * factor_distribucion_v173
		# V177: cofres/cajas/contendores nunca se duplican en las ubicaciones adicionales.
		if _es_nombre_cofre_isla_fuego_v177(nombre_extra_v174):
			continue
		# Deja libre el área de aparición al sur de la isla compactada.
		if Vector2(relativo_extra_v174.x, relativo_extra_v174.z).distance_to(Vector2(0.0, 30.0)) < 13.0:
			continue
		var tamano_extra_v174 = Vector3(5.5, 6.5, 5.5)
		var altura_extra_v174 = 0.22
		if "island" in nombre_extra_v174 or "islet" in nombre_extra_v174 or "floating" in nombre_extra_v174 or "sky" in nombre_extra_v174:
			tamano_extra_v174 = Vector3(11.0, 7.0, 11.0)
			altura_extra_v174 = 3.2
		elif "lava" in nombre_extra_v174 or "pool" in nombre_extra_v174 or "river" in nombre_extra_v174:
			tamano_extra_v174 = Vector3(9.0, 1.8, 8.0)
		elif "spike" in nombre_extra_v174 or "pillar" in nombre_extra_v174 or "crystal" in nombre_extra_v174 or "shard" in nombre_extra_v174:
			tamano_extra_v174 = Vector3(4.5, 8.5, 4.5)
		elif "rock" in nombre_extra_v174 or "obsidian" in nombre_extra_v174 or "boulder" in nombre_extra_v174:
			tamano_extra_v174 = Vector3(6.5, 5.5, 6.5)
		tamano_extra_v174 *= factor_modelo_v173 * 0.88
		var punto_extra_v174 = pos + Vector3(relativo_extra_v174.x, altura_extra_v174, relativo_extra_v174.z)
		if _colocar_modelo_isla_fuego_v172(ruta_extra_v174, "Detalle_Extra_Fuego_V174_%02d" % i, punto_extra_v174, tamano_extra_v174, float(i) * 0.71):
			decoraciones_extra_cargadas_v174 += 1
			cargados += 1

	# Pequeñas vetas de lava en varios sectores para conectar visualmente las decoraciones.
	crear_zona_lava(pos + Vector3(-45, 0.06, -12) * factor_distribucion_v173, Vector2(11, 8) * factor_modelo_v173)
	crear_zona_lava(pos + Vector3(44, 0.06, 10) * factor_distribucion_v173, Vector2(11, 8) * factor_modelo_v173)
	crear_zona_lava(pos + Vector3(-35, 0.06, 34) * factor_distribucion_v173, Vector2(7.5, 5.5) * factor_modelo_v173)
	crear_zona_lava(pos + Vector3(35, 0.06, -39) * factor_distribucion_v173, Vector2(7.5, 5.5) * factor_modelo_v173)
	print("ECLIPSE V191: Isla de Fuego | modelos colocados: %d | decoraciones extra: %d | GLB encontrados: %d" % [cargados, decoraciones_extra_cargadas_v174, archivos.size()])
