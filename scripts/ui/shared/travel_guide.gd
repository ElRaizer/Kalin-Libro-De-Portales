extends "res://scripts/ui/shared/illustrated_guide.gd"

const KALIN = preload("res://Arte/sprites/kalin_normal.svg")
const SHELL = preload("res://Arte/exploracion/prop_concha.svg")
const DOG = preload("res://Arte/sprites/animal_peek.svg")
const HOUSE = preload("res://Arte/aldea/casa_peek.svg")
const ROCK = preload("res://Arte/tiles/tile_obstacle.svg")
const BRIDGE = preload("res://Arte/tiles/tile_bridge.svg")
const HAND = preload("res://Arte/ilustraciones/ui_mano.svg")


func explore(roam: bool, required: bool, nearby: bool, talking: bool, hint: Callable) -> void:
	pages.clear()
	add_page(
		"walk",
		"Sigue el sendero",
		"Haz clic en el suelo para caminar. También puedes usar las flechas.",
		"W A S D" if roam else "A   ·   D"
	)
	add_page(
		"inspect",
		"Mira de cerca",
		"Acércate a un objeto y pulsa E para descubrirlo.",
		"E   ·   Clic en el objeto"
	)
	add_page(
		"talk", "Escucha a tus amigos", "Lee el mensaje y pulsa para continuar.", "E   ·   Clic"
	)
	add_page(
		"leave",
		"Sigue tu viaje",
		(
			"Descubre todas las palabras y avanza hasta la salida."
			if required
			else "Cuando termines de explorar, avanza hacia la derecha."
		),
		"→"
	)
	var first: String = "talk" if talking else ("inspect" if nearby else "walk")
	present(first, Callable() if talking else hint, "Señalar destino")


func paths(
	level: int, rocks: bool, bridges: bool, naming: bool, talking: bool, hint: Callable
) -> void:
	pages.clear()
	add_page(
		"draw",
		"De vuelta a casa",
		"Arrastra desde el animal hasta su casa. Avanza de una casilla a otra sin diagonales.",
		"Enter y flechas   ·   Arrastrar"
	)
	if rocks:
		add_page(
			"rock",
			"Rodea las rocas",
			"Busca espacio libre para pasar. Evita las rocas y los otros caminos.",
			"Una casilla a la vez"
		)
	if level == 3:
		add_page(
			"memory",
			"Recuerda las rocas",
			"Mira dónde están las rocas antes de pulsar Listo. Seguirán ahí cuando se oculten.",
			"Ver rocas   ·   Listo"
		)
	if level == 4:
		add_page(
			"home",
			"¿Cuál es su casa?",
			"Recuerda dónde vive cada animal antes de pulsar Listo. Luego se ocultarán los nombres.",
			"Observa   ·   Listo"
		)
	if bridges:
		add_page(
			"bridge",
			"Cruza el puente",
			"Pasa en línea recta. Otro camino puede cruzar por el puente en la otra dirección.",
			"Sin girar sobre el puente"
		)
	add_page(
		"undo",
		"Cambia de rumbo",
		"Retrocede por tu línea para borrar un paso.",
		"Vuelve por tu trazo"
	)
	add_page(
		"restart",
		"Rehaz un camino",
		"¿Ya llegaste a la casa? Selecciona otra vez al animal para borrar su camino y traza uno nuevo.",
		"Clic en el animal   ·   Enter"
	)
	add_page(
		"name",
		"Al llegar",
		"Lee el diálogo. Si te piden el nombre, escríbelo en maya y confirma.",
		"Lee   ·   Escribe   ·   Confirma"
	)
	var first: String = "draw"
	if level == 2 and rocks:
		first = "rock"
	if level == 3:
		first = "memory"
	if level == 4:
		first = "home"
	if naming or talking:
		first = "name"
	present(
		first,
		hint,
		"Pista del nombre" if naming else ("Señalar botón" if talking else "Pista del camino")
	)


func draw_example(id: String, t: float) -> void:
	if id in ["walk", "inspect", "talk", "leave", "name"]:
		_draw_walk(id, t)
		return
	var origin: Vector2 = Vector2(225, 247)
	for x: int in 5:
		for y: int in 3:
			_panel(
				Rect2(origin + Vector2(x, y) * 74 - Vector2.ONE * 35, Vector2(70, 70)),
				Color("#fff1c9"),
				10
			)
	var middle: Vector2 = Vector2(373, 321)
	var start: Vector2 = middle - Vector2(148, 0)
	var end: Vector2 = middle + Vector2(148, 0)
	var route: PackedVector2Array = PackedVector2Array([start, end])
	if id == "restart":
		if t < 0.36 or AccessibilityManager.reduced_motion:
			draw_line(start, end, INK, 14, true)
			draw_arc(start, 36, 0, TAU, 48, GOLD, 6, true)
			t = 0.0
		else:
			t = smoothstep(0.46, 1.0, t)
			route = PackedVector2Array([start, start + Vector2(0, -74), end + Vector2(0, -74), end])
	if id in ["rock", "memory", "undo"]:
		var opacity: float = 1.0
		if id == "memory" and not AccessibilityManager.reduced_motion:
			opacity = 1.0 - smoothstep(0.25, 0.45, t)
			t = smoothstep(0.4, 1.0, t)
		_picture(ROCK, middle, 68, opacity)
		route = PackedVector2Array(
			[
				start,
				start + Vector2(74, 0),
				Vector2(299, 247),
				Vector2(447, 247),
				Vector2(447, 321),
				end
			]
		)
		if id == "undo":
			t = pingpong(t * 2, 1.0) * 0.6 if not AccessibilityManager.reduced_motion else 0.6
	if id == "bridge":
		draw_line(middle - Vector2(0, 74), middle + Vector2(0, 74), Color("#aa5961"), 16, true)
		_picture(BRIDGE, middle, 70)
	var cursor: Vector2 = start
	for i: int in range(1, route.size()):
		var fraction: float = clampf(t * (route.size() - 1) - (i - 1), 0, 1)
		if fraction <= 0:
			break
		cursor = route[i - 1].lerp(route[i], fraction)
		draw_line(route[i - 1], cursor, INK, 14, true)
		draw_circle(cursor, 7, INK)
	_picture(DOG, start, 67)
	_picture(HOUSE, end, 68)
	if id == "home":
		_panel(Rect2(470, 225, 100, 44), INK, 13)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(470, 256),
			"Perro" if t < 0.45 else "?",
			HORIZONTAL_ALIGNMENT_CENTER,
			100,
			23,
			Color.WHITE
		)
	_picture(HAND, cursor + Vector2(12, 29), 52)


func _draw_walk(id: String, t: float) -> void:
	draw_circle(Vector2(232, 241), 35, Color("#ffdc87"))
	_panel(Rect2(162, 351, 422, 110), Color("#87bc82"), 23)
	_panel(Rect2(163, 383, 420, 47), Color("#f8d597"), 22)
	var moving: bool = id in ["walk", "leave"]
	var x: float = lerpf(232, 455, t) if moving else 298.0
	if moving:
		draw_line(Vector2(228, 406), Vector2(524, 406), INK, 5, true)
		draw_polyline(
			PackedVector2Array([Vector2(501, 388), Vector2(525, 406), Vector2(501, 424)]),
			INK,
			6,
			true
		)
	_picture(KALIN, Vector2(x, 330 - absf(sin(t * PI * 5)) * 7), 166)
	if id == "inspect":
		_picture(SHELL, Vector2(449, 380), 100 + 15 * t)
		draw_circle(Vector2(449, 278), 27, INK)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(422, 288),
			"E",
			HORIZONTAL_ALIGNMENT_CENTER,
			54,
			28,
			Color.WHITE
		)
		_picture(HAND, Vector2(477, 428 - 38 * t), 61)
	elif not moving:
		_picture(DOG, Vector2(465, 352), 115)
		_panel(Rect2(386, 215, 155, 64), Color("#fff9e6"), 22)
		for i: int in 3:
			draw_circle(Vector2(430 + i * 33, 248), 7, INK if t * 3 >= i else GOLD)
