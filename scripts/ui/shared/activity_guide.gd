extends "res://scripts/ui/shared/illustrated_guide.gd"

const PLATE = preload("res://Arte/aldea/uso/plato.svg")
const PRETTY = preload("res://Arte/aldea/uso/plato_bonito.svg")
const TABLE = preload("res://Arte/aldea/uso/mesa.svg")
const FRIEND = preload("res://Arte/sprites/animal_peek.svg")
const HERO = preload("res://Arte/sprites/kalin_normal.svg")
const FRUIT = preload("res://Arte/aldea/uso/fruta.svg")
const PORTAL = preload("res://Arte/ilustraciones/ui_portal.svg")
const BOOK = preload("res://Arte/ilustraciones/ui_libro.svg")
const HAND = preload("res://Arte/ilustraciones/ui_mano.svg")

var alternate: bool = false


func house(first: String, hint: Callable) -> void:
	pages.clear()
	add_page(
		"choose",
		"Amuebla la casa",
		"Mira el dibujo y elige su nombre en maya. El objeto aparecerá dentro de la casa.",
		"Observa   ·   Elige"
	)
	_writing()
	add_page(
		"room",
		"Tu rincón",
		"Al recuperar un objeto, acomódalo en la casa. Durante la visita, tócalo para recordar su nombre.",
		"Selecciona   ·   Mueve"
	)
	present(first, hint, "Pista del ejercicio")


func _writing() -> void:
	add_page(
		"write",
		"Escribe en maya",
		"Recuerda la palabra y escríbela. Usa las teclas especiales si necesitas un acento o un apóstrofo.",
		"Escribe   ·   Confirma"
	)


func errands(first: String, search: bool, hint: Callable) -> void:
	pages.clear()
	add_page(
		"meet",
		"Escucha el encargo",
		"Acércate a un amigo. Si te cuenta un problema, piensa qué objeto le serviría.",
		"Camina   ·   E"
	)
	if search:
		add_page(
			"search",
			"Busca en casa",
			"Reconoce el objeto por su nombre en maya. Usa Cambiar para recorrer los muebles.",
			"Selecciona   ·   Recoger"
		)
	add_page(
		"bench",
		"En el taller",
		"Si el encargo pide un hechizo, ve al taller y escribe en maya lo que necesita tu amigo.",
		"Recuerda   ·   Escribe"
	)
	add_page(
		"give",
		"Lleva el encargo",
		"Vuelve con el amigo que te lo pidió y entrégale el objeto.",
		"Acércate   ·   E"
	)
	present(first, hint, "Pista del encargo")


func spells(first: String, food: bool, hint: Callable) -> void:
	pages.clear()
	add_page(
		"food" if food else "choose",
		"¿Qué te piden?",
		(
			"Identifica el alimento y elige su palabra en maya."
			if food
			else "Mira el objeto del pedido y elige su palabra en maya."
		),
		"Primero el objeto"
	)
	add_page(
		"quality",
		"¿Cómo debe ser?",
		(
			"Elige la cualidad que completa el pedido. Revisa las dos palabras antes de servir."
			if food
			else "Añade la cualidad que pide tu amigo. Pulsa Crear para ver la transformación."
		),
		"Alimento + cualidad" if food else "Objeto + cualidad"
	)
	_writing()
	present(first, hint, "Pista del ejercicio")


func sanctuary(first: String, hint: Callable) -> void:
	pages.clear()
	add_page(
		"meet",
		"Sigue el libro",
		"Acércate al lugar que señala el libro. Pulsa E para interactuar.",
		"Camina   ·   E"
	)
	add_page(
		"read",
		"Abre una página",
		"Lee la petición y mira el dibujo. Si aparecen opciones, elige la que corresponde.",
		"Observa   ·   Elige"
	)
	_writing()
	add_page(
		"portal",
		"Ilumina el portal",
		"Si llevas un objeto, sigue la señal y entrégalo. Cada reto enciende una luz del portal.",
		"Acércate   ·   E"
	)
	present(first, hint, "Pista del reto")


func draw_example(id: String, t: float) -> void:
	var center: Vector2 = Vector2(373, 315)
	var lift: float = sin(PI * t)
	var hand: Vector2 = Vector2(450, 416).lerp(Vector2(402, 369), t)
	match id:
		"choose", "food", "write", "bench":
			var food: bool = id == "food"
			var word: String = "ich" if food else "lak"
			var art: Texture2D = FRUIT if food else PLATE
			if alternate:
				word = "janal" if food else "mayak"
				art = preload("res://Arte/aldea/uso/comida.svg") if food else TABLE
			_picture(art, Vector2(373, 267), 167)
			if id in ["write", "bench"]:
				var count: int = int(t * word.length())
				word = word.left(count) + " _".repeat(word.length() - count)
			_panel(Rect2(274, 351, 198, 62), INK, 16)
			draw_string(
				get_theme_default_font(),
				Vector2(274, 392),
				word,
				HORIZONTAL_ALIGNMENT_CENTER,
				198,
				30,
				Color.WHITE
			)
			if id in ["food", "choose"]:
				_picture(HAND, hand + Vector2(0, 24), 58)
		"room", "search":
			_picture(TABLE, Vector2(373, 358), 231)
			var pos: Vector2 = Vector2(373, 289)
			if id == "room":
				pos += Vector2(-124, 98) * (1.0 - t) - Vector2(0, 78 * lift)
			_picture(PLATE, pos, 109)
			_picture(HAND, pos + Vector2(43, 33 + 40 * (1.0 - t)), 53)
		"quality":
			_picture(PLATE, Vector2(247, 322), 132)
			draw_line(Vector2(323, 322), Vector2(390, 322), INK, 5, true)
			draw_polyline(
				PackedVector2Array([Vector2(375, 307), Vector2(390, 322), Vector2(375, 337)]),
				INK,
				5,
				true
			)
			_picture(PRETTY, Vector2(483, 322), 137 + 23 * lift)
		"read":
			_picture(BOOK, center, 227)
			_picture(HAND, hand, 71)
		"meet", "give", "portal":
			var hero: Vector2 = Vector2(225 + 110 * t, 340 - 6 * absf(sin(t * TAU * 2)))
			_picture(HERO, hero, 162)
			_picture(PORTAL if id == "portal" else FRIEND, Vector2(479, 337), 158)
			if id == "meet":
				_picture(BOOK, Vector2(475, 225 - 12 * lift), 68)
			else:
				_picture(PLATE, hero + Vector2(43 + 54 * t, -14 - 54 * lift), 88)
				if id == "portal":
					draw_circle(Vector2(479, 269), 13 * t, GOLD)
