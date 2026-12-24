extends "res://scripts/features/village/activity_room.gd"

# Cada fila define color, ambiente, propuesta, resultado, tres objetos y recorrido.
const LAMP: Texture2D = preload("res://Arte/aldea/details/lantern.svg")
const REEDS: Texture2D = preload("res://Arte/aldea/details/reeds.svg")
const LOG: Texture2D = preload("res://Arte/aldea/details/log.svg")
const BOAT: Texture2D = preload("res://Arte/aldea/details/canoe.svg")
const POTS: Texture2D = preload("res://Arte/aldea/details/pots.svg")
const STONE: Texture2D = preload("res://Arte/aldea/details/ruin.svg")
const PINK: Texture2D = preload("res://Arte/aldea/flora/bloom_08.svg")
const BLUE: Texture2D = preload("res://Arte/aldea/flora/bloom_11.svg")
const MUSHROOM: Texture2D = preload("res://Arte/aldea/details/mushrooms.svg")
const HOMES: Dictionary = {
	3:
	[
		"a95535",
		"patio",
		"Prepara una merienda",
		"¡Una mesa para compartir!",
		[PLATE, TABLE, FRUIT],
		[0, 2, 1]
	],
	4:
	[
		"805780",
		"balcón",
		"Prepara la siesta",
		"La hamaca se mece suavemente",
		[LAMP, HAMMOCK, WATER],
		[2, 0, 1]
	],
	7:
	[
		"a84729",
		"comal",
		"Asa el maíz y sírvelo",
		"¡El maíz está listo!",
		[CORN, STOVE, PLATE],
		[0, 1, 2]
	],
	9:
	[
		"397357",
		"vivero",
		"Riega los brotes",
		"¡Floreció el vivero!",
		[PINK, WATER, BLUE],
		[1, 2, 0]
	],
	10:
	[
		"ae5267",
		"jardín",
		"Combina las flores",
		"¡Un ramo para las abejas!",
		[BLUE, POTS, PINK],
		[2, 0, 1]
	],
	11:
	[
		"40735b",
		"ramas",
		"Sigue los saltos de las frutas",
		"¡Una canasta llena!",
		[BANANA, FRUIT, PUMPKIN],
		[0, 2, 1, 0]
	],
	12:
	[
		"36426b",
		"monte",
		"Enciende las luces del monte",
		"¡Brilla el sendero!",
		[LAMP, STONE, LAMP],
		[2, 0, 1]
	],
	13:
	[
		"66487e",
		"mirador",
		"Busca las luces del horizonte",
		"¡Se iluminó el mirador!",
		[LAMP, LAMP, LAMP],
		[1, 0, 2, 1]
	],
	14:
	[
		"81833e",
		"huerto",
		"Recoge la cosecha",
		"¡El huerto está listo!",
		[PUMPKIN, CORN, MUSHROOM],
		[2, 1, 0]
	],
	15:
	[
		"206780",
		"laguna",
		"Sigue las burbujas",
		"¡Llegaron los peces!",
		[REEDS, BOAT, REEDS],
		[0, 1, 2, 0]
	],
	16:
	[
		"946039",
		"nido",
		"Reúne ramas y hojas",
		"¡Un nido entre flores!",
		[REEDS, LOG, PINK],
		[2, 0, 1]
	],
	17:
	[
		"276859",
		"ribera",
		"Guía la canoa entre los juncos",
		"¡Llegó a la orilla!",
		[REEDS, BOAT, LOG],
		[1, 0, 2]
	],
}
var owner_title: String
var theme_row: Array
var step: int = 0
var resident_id: int
var heading: Label
var completed: bool = false
var pieces: Array[Sprite2D] = []


func furnish(id: int, title: String, portrait: Texture2D) -> void:
	kind = 5
	resident_id = id
	theme_row = HOMES[id]
	heading = Label.new()
	heading.position = Vector2(460, 132)
	heading.size = Vector2(680, 48)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 25)
	heading.add_theme_constant_override("outline_size", 7)
	heading.add_theme_color_override("font_outline_color", Color("253d3e"))
	add_child(heading)
	_art(portrait, Vector2(800, 221), 67, 65)
	owner_title = title
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in 3:
		var x: int = 490 + 310 * i
		stations.append(Vector2(x, 426))
		titles.append("")
		highlights.append(_art(theme_row[4][i], Vector2(x, 307), 168, 119))
		var token: Sprite2D = _art(theme_row[4][i], Vector2(720 + i * 80, 526), 68, 65)
		token.visible = false
		pieces.append(token)
	_update_task()


func restore_result() -> void:
	step = theme_row[5].size()
	completed = true
	for piece: Sprite2D in pieces:
		piece.show()
	_update_task()


func accepts(slot: int) -> bool:
	if completed:
		return false
	if resident_id in [10, 12, 14]:
		return not pieces[slot].visible
	if resident_id == 9 and step > 0:
		return not pieces[slot].visible
	return theme_row[5][step] == slot


func _update_task() -> void:
	heading.text = owner_title + "   ·   " + (theme_row[3] if completed else theme_row[2])
	for i: int in 3:
		titles[i] = (
			"Volver a jugar" if completed else ("Usar" if accepts(i) else "Buscar el destello")
		)
	queue_redraw()


func activate(slot: int) -> void:
	if completed:
		completed = false
		step = 0
		for item: Sprite2D in pieces:
			item.hide()
	elif accepts(slot):
		pieces[slot].show()
		step += 1
		completed = step == theme_row[5].size()
		if not AccessibilityManager.reduced_motion:
			var object_art: Sprite2D = highlights[slot]
			var jump: Tween = object_art.create_tween()
			jump.tween_property(object_art, "position:y", 282.0, 0.13)
			jump.tween_property(object_art, "position:y", 307.0, 0.22).set_trans(Tween.TRANS_BOUNCE)
	_update_task()


func _draw() -> void:
	if theme_row.is_empty():
		return
	var ink: Color = Color(theme_row[0])
	var gold: Color = Color("ffdf92")
	var wood: Color = Color("58382f")
	var wet: bool = resident_id in [15, 17]
	var sky: Color = [Color("98deda"), Color("f9a468"), Color("253662"), Color("f9c299")][period]
	draw_rect(Rect2(332, 163, 936, 166), ink)
	for x: int in [495, 1105]:
		draw_rect(Rect2(x - 118, 177, 236, 124), wood)
		draw_rect(Rect2(x - 110, 185, 220, 108), sky)
		draw_circle(Vector2(x + 65, 213), 17, gold)
		for j: int in 6:
			draw_circle(
				Vector2(x - 87 + j * 34, 279),
				29 + sin(j + resident_id) * 9,
				Color("34755e") if not wet else Color("408eae")
			)
		draw_line(Vector2(x, 179), Vector2(x, 291), wood, 6)
		draw_rect(Rect2(x - 126, 290, 252, 12), wood)
	draw_circle(Vector2(800, 221), 39, gold)
	draw_circle(Vector2(800, 221), 35, Color("fff4d1"))
	draw_rect(Rect2(625, 478, 350, 105), ink)
	draw_rect(Rect2(633, 486, 334, 89), gold, 3)
	_landscape(ink, gold)
	if wet:
		for j: int in 8:
			var ripple: Vector2 = Vector2(397 + j * 114, 607 + 11 * sin(seconds + j))
			draw_arc(ripple, 40, 0.35, 2.79, 20, Color("2b8789"), 6)
	for i: int in 3:
		var center: Vector2 = stations[i]
		var active: bool = accepts(i)
		draw_rect(Rect2(center.x - 105, 340, 210, 43), wood)
		draw_rect(Rect2(center.x - 111, 334, 222, 13), gold)
		for j: int in 6:
			draw_circle(Vector2(center.x - 80 + j * 32, 364), 7, ink.lightened(0.34))
		if active:
			draw_circle(Vector2(center.x, 306), 76 + sin(seconds * 3) * 5, Color("ffdf924d"))
			var at: Vector2 = center - Vector2(0, 23 + 5 * sin(seconds * 3))
			draw_polyline(
				PackedVector2Array([at + Vector2(-13, 9), at, at + Vector2(13, 9)]), gold, 6, true
			)
		if wet or resident_id in [11, 16]:
			for j: int in 4:
				var fraction: float = fposmod(seconds * 0.32 + j * 0.25, 1.0)
				var spot: Vector2 = Vector2(
					center.x + 109 + sin(fraction * TAU) * 9, 339 - fraction * 134
				)
				if wet:
					draw_arc(spot, 5 + 6 * fraction, 0, TAU, 16, Color("b3f5ff"), 2)
				else:
					draw_circle(spot, 7, Color("88b955"))
	for j: int in theme_row[5].size():
		draw_circle(
			Vector2(800 + (j - (theme_row[5].size() - 1) * 0.5) * 30, 607),
			9,
			gold if j < step else wood
		)
	if completed:
		for j: int in 16:
			var ray: Vector2 = Vector2.from_angle(TAU * j / 16.0)
			var point: Vector2 = (
				Vector2(800, 530) + ray * Vector2(213, 96) * (0.88 + sin(seconds * 3 + j) * 0.11)
			)
			draw_circle(point, 5, gold)


func _landscape(ink: Color, gold: Color) -> void:
	for side: int in [-1, 1]:
		var x: int = 800 + side * 360
		match resident_id:
			3, 4, 7:
				for i: int in 4:
					draw_arc(
						Vector2(x, 540), 76 - i * 14, 0, TAU, 48, gold if i % 2 == 0 else ink, 13
					)
				if completed and resident_id == 7:
					for i: int in 3:
						var steam: float = fposmod(seconds * 0.5 + i * 0.33, 1.0)
						draw_circle(
							Vector2(800 + sin(i + steam * 6) * 22, 486 - steam * 74),
							7 + steam * 9,
							Color(1, 1, 1, 0.6 * (1 - steam))
						)
			9, 10, 14:
				draw_rect(Rect2(x - 69, 542, 138, 47), Color("824633"))
				draw_rect(Rect2(x - 79, 534, 158, 15), Color("c36c41"))
				for i: int in 3:
					var stem: Vector2 = Vector2(x - 43 + 43 * i, 533)
					var tip: Vector2 = stem + Vector2(5 * sin(seconds + i), -26 - 12 * i)
					draw_line(stem, tip, Color("487644"), 6)
					draw_circle(tip, 13, Color("6a9e49"))
					if i < step:
						for j: int in 5:
							draw_circle(
								tip + Vector2.from_angle(j * TAU / 5) * 11,
								9,
								Color("ed8198") if side == 1 else gold
							)
						draw_circle(tip, 7, Color("fff4ba"))
			12, 13:
				for i: int in 3:
					var star: Vector2 = Vector2(x + i * 42 * side, 500 + (i % 2) * 53)
					draw_circle(star, 26, ink)
					if i < step:
						draw_circle(star, 33 + sin(seconds * 3 + i) * 4, Color("ffd67168"))
						draw_line(star - Vector2(0, 18), star + Vector2(0, 18), gold, 6)
						draw_line(star - Vector2(18, 0), star + Vector2(18, 0), gold, 6)
			11, 16:
				for i: int in 5:
					draw_arc(Vector2(x, 478 + i * 9), 72, 0.08, PI - 0.08, 30, Color("874c28"), 9)
				for i: int in mini(3, step):
					draw_circle(
						Vector2(x - 38 + 38 * i, 532),
						18,
						gold if resident_id == 11 else Color("d3efef")
					)
			15, 17:
				for i: int in 3:
					draw_arc(Vector2(x, 525), 64 - 17 * i, 0, TAU, 40, ink.lightened(i * 0.12), 18)
				if completed:
					var fish: Vector2 = Vector2(
						x + 28 * sin(seconds * 1.4), 525 + 12 * cos(seconds)
					)
					draw_colored_polygon(
						PackedVector2Array(
							[fish, fish + Vector2(-28, -13), fish + Vector2(-28, 13)]
						),
						gold
					)
					draw_circle(fish, 15, gold)
					draw_circle(fish + Vector2(7, -3), 3, Color("342934"))
