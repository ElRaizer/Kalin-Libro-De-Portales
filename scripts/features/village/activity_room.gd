extends Node2D

## Sala temporal sobre el suelo de la casa. Los muebles del jugador nunca se instancian aquí.
const PORTAL: Texture2D = preload("res://Arte/exploracion/portal_aldea.svg")
const COUNTER: Texture2D = preload("res://Arte/aldea/buildings/counter.svg")
const BOOK: Texture2D = preload("res://Arte/ilustraciones/ui_libro.svg")
const SEEDS: Texture2D = preload("res://Arte/numeros/tianguis_seed_tray.svg")
const FRUIT: Texture2D = preload("res://Arte/exploracion/prop_canasta_fruta.svg")
const CHAIR: Texture2D = preload("res://Arte/aldea/uso/silla_bonita.svg")
const PLATE: Texture2D = preload("res://Arte/aldea/uso/plato_bonito.svg")
const FOOD: Texture2D = preload("res://Arte/aldea/uso/comida.svg")
const CORN: Texture2D = preload("res://Arte/numeros/milpa_maiz.svg")
const HAMMOCK: Texture2D = preload("res://Arte/ilustraciones/objeto_hamaca.svg")
const TABLE: Texture2D = preload("res://Arte/aldea/uso/mesa_bonita.svg")
const WATER: Texture2D = preload("res://Arte/aldea/uso/agua.svg")
const PUMPKIN: Texture2D = preload("res://Arte/aldea/uso/calabaza.svg")
const BANANA: Texture2D = preload("res://Arte/aldea/uso/platano.svg")
const STOVE: Texture2D = preload("res://Arte/exploracion/prop_fogon_janal.svg")
const OBJECTS: Array = [["k'áan", "mayak"], ["ich", "janal"], ["lak", "ja'"], ["K'úum", "ja'as"]]
var words: Array[String] = []
var period: int = 0
var tick: float = 0.0
const FLOWERS: Texture2D = preload("res://Arte/aldea/flora/bloom_03.svg")
const HOSTS: Array[Texture2D] = [
	preload("res://Arte/sprites/animal_miis.svg"),
	preload("res://Arte/sprites/animal_kaax.svg"),
	preload("res://Arte/sprites/animal_aak.svg"),
	preload("res://Arte/sprites/animal_kay.svg")
]
const GUIDES: Array[Texture2D] = [
	preload("res://Arte/sprites/animal_peek.svg"),
	preload("res://Arte/sprites/animal_keej.svg"),
	preload("res://Arte/sprites/animal_baalam.svg"),
	preload("res://Arte/sprites/animal_chiich.svg")
]
const COLORS: Array[Color] = [
	Color("995781"), Color("bf542e"), Color("276878"), Color("548040"), Color("27596b")
]
var stations: Array[Vector2] = []
var titles: Array[String] = []
var highlights: Array[Sprite2D] = []
var seconds: float = 0.0
var kind: int


func setup(activity: int, paths: Array[String]) -> void:
	kind = activity
	if kind == 4:
		titles = paths.duplicate()
		for i: int in 4:
			var x: int = 470 + i * 220
			stations.append(Vector2(x, 420))
			_art(PORTAL, Vector2(x, 276), 166, 194)
			highlights.append(_art(GUIDES[i], Vector2(x, 296), 82, 86))
	else:
		var main: Array[Texture2D] = [CHAIR, STOVE, BOOK, SEEDS]
		var left: Array[Texture2D] = [HAMMOCK, FRUIT, PLATE, PUMPKIN]
		var right: Array[Texture2D] = [TABLE, FOOD, WATER, BANANA]
		words.assign(OBJECTS[kind])
		titles.append(["Amueblar la casa", "Cocinar", "Probar hechizos", "Repartir semillas"][kind])
		stations.append(Vector2(800, 422))
		_art(COUNTER, Vector2(800, 314), 340, 140)
		_art(HOSTS[kind], Vector2(705, 258), 100, 113)
		highlights.append(_art(main[kind], Vector2(850, 265), 116, 102))
		for i: int in 2:
			var x: int = 454 + 692 * i
			stations.append(Vector2(x, 422))
			titles.append("Mirar de cerca")
			highlights.append(
				_art(left[kind] if i == 0 else right[kind], Vector2(x, 302), 167, 130)
			)
			_art(CORN if kind == 3 else FLOWERS, Vector2(366 + 868 * i, 355), 82, 65)
	queue_redraw()


func _art(texture: Texture2D, at: Vector2, width: float, height: float) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.scale = Vector2.ONE * minf(width / texture.get_width(), height / texture.get_height())
	add_child(sprite)
	return sprite


func station_at(point: Vector2, click: bool) -> int:
	for i: int in stations.size():
		var offset: Vector2 = point - stations[i]
		if (
			click
			and absf(offset.x) < (98 if kind == 4 else 170)
			and offset.y >= -240
			and offset.y < 34
		):
			return i
		if not click and offset.length() < 98:
			return i
	return -1


func set_period(value: int) -> void:
	if period != value:
		period = value
		queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if AccessibilityManager.reduced_motion:
		if seconds != 0.0:
			seconds = 0.0
			for sprite: Sprite2D in highlights:
				sprite.offset = Vector2.ZERO
			queue_redraw()
		return
	seconds += delta
	tick += delta
	if tick >= 0.05:
		tick = 0.0
		queue_redraw()
	for i: int in highlights.size():
		highlights[i].offset.y = sin(seconds * 2.3 + i) * 3.5


func _draw() -> void:
	var ink: Color = COLORS[kind]
	draw_rect(Rect2(332, 163, 936, 146), ink.lightened(0.1))
	_details(ink)
	for i: int in 18:
		var x: float = 350 + 52 * i
		draw_colored_polygon(
			PackedVector2Array([Vector2(x, 165), Vector2(x + 40, 165), Vector2(x + 20, 195)]),
			Color("ffd276") if i % 2 == 0 else Color("fff0b3")
		)
	for x: int in [378, 1222]:
		draw_line(Vector2(x, 164), Vector2(x, 218), Color("603e32"), 5)
		draw_circle(Vector2(x, 222), 25, Color("ffbd5944"))
		draw_circle(Vector2(x, 222), 15, Color("ffdf85"))
		draw_circle(Vector2(x, 222), 8, Color("fff8ba"))
	draw_rect(Rect2(634, 434, 332, 156), ink)
	for i: int in 7:
		var x: float = 662 + 46 * i
		for y: int in [453, 570]:
			draw_polyline(
				PackedVector2Array(
					[
						Vector2(x - 14, y),
						Vector2(x, y - 9),
						Vector2(x + 14, y),
						Vector2(x, y + 9),
						Vector2(x - 14, y)
					]
				),
				Color("ffd58a"),
				3,
				true
			)
	for point: Vector2 in stations:
		draw_polyline(
			PackedVector2Array(
				[point + Vector2(-13, -13), point + Vector2(0, -23), point + Vector2(13, -13)]
			),
			Color("fff4b0"),
			6,
			true
		)


func _details(ink: Color) -> void:
	var gold: Color = Color("ffdb8b")
	var wood: Color = Color("693a31")
	var sky: Color = [Color("91dbda"), Color("ffab72"), Color("243568"), Color("ffccb1")][period]
	if kind == 4:
		for i: int in 4:
			var x: int = 470 + i * 220
			var tint: Color = COLORS[i].lightened(0.34)
			var start: Vector2 = Vector2(x, 395)
			var end: Vector2 = Vector2(x, 605 + (i % 2) * 40)
			draw_line(start, end, wood, 13)
			draw_line(start, end, tint, 8)
			draw_line(end, Vector2(800, end.y), tint, 8)
			draw_circle(start.lerp(end, fposmod(seconds * 0.35 + i * 0.22, 1.0)), 7, gold)
			for j: int in i + 1:
				draw_circle(Vector2(x + 18 * j - 9 * i, 366), 6, gold)
		return
	for x: int in [490, 1110]:
		draw_rect(Rect2(x - 79, 201, 158, 100), wood)
		draw_rect(Rect2(x - 71, 209, 142, 84), sky)
		draw_circle(Vector2(x + 38, 230), 13, Color("fff4bb"))
		if period == 2:
			draw_circle(Vector2(x + 32, 226), 11, sky)
		for j: int in 5:
			draw_circle(Vector2(x - 52 + j * 26, 284), 18 + 5 * sin(j * 3.7), Color("276656"))
		draw_line(Vector2(x, 202), Vector2(x, 296), wood, 6)
		draw_rect(Rect2(x - 88, 289, 176, 12), wood)
		var side: int = 454 if x < 800 else 1146
		if kind != 0:
			draw_rect(Rect2(side - 94, 335, 188, 43), wood)
			draw_rect(Rect2(side - 101, 331, 202, 12), gold)
			draw_rect(Rect2(side - 88, 350, 176, 20), ink.lightened(0.22))
		match kind:
			0:
				for ring: int in 5:
					draw_arc(
						Vector2(side, 461),
						68 - ring * 9,
						0,
						TAU,
						48,
						gold if ring % 2 == 0 else ink,
						9
					)
			1:
				for j: int in 4:
					var at: Vector2 = Vector2(
						555 + j * 21 if x < 800 else 983 + j * 21, 250 + j % 2 * 20
					)
					draw_line(at - Vector2(0, 65), at, wood, 3)
					draw_circle(at, 9, Color("d54e2f") if j % 2 == 0 else gold)
					draw_line(at - Vector2(0, 8), at - Vector2(5, 17), Color("386c45"), 5)
			2:
				for j: int in 6:
					draw_rect(
						Rect2(side - 79 + 27 * j, 307 - 6 * (j % 3), 22, 26 + 6 * (j % 3)),
						COLORS[j % 5].lightened(0.32)
					)
			3:
				for j: int in 8:
					var stripe: Color = Color("ffd991") if j % 2 == 0 else Color("be5734")
					draw_rect(Rect2(side - 104 + j * 26, 187, 26, 31), stripe)
					draw_circle(Vector2(side - 91 + j * 26, 218), 13, stripe)
	if kind == 1 or kind == 2:
		for j: int in 5:
			var t: float = fposmod(seconds * 0.48 + j * 0.2, 1.0)
			var point: Vector2 = Vector2(850 + sin(t * 7 + j) * 25, 230 - 68 * t)
			if kind == 1:
				draw_circle(point, 4 + 11 * t, Color(1, 0.94, 0.81, 0.47 * (1 - t)))
			else:
				draw_line(point - Vector2(6, 0), point + Vector2(6, 0), gold, 2)
				draw_line(point - Vector2(0, 6), point + Vector2(0, 6), gold, 2)
