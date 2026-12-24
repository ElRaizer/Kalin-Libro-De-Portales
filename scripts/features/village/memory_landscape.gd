extends Node2D

const BLOOM = preload("res://Arte/aldea/flora/bloom_05.svg")
const PALM = preload("res://Arte/aldea/flora/palm.svg")
const BUSH = preload("res://Arte/aldea/flora/shrub_03.svg")
var animal: String
var actor: Sprite2D
var time: float = 0


func _ready() -> void:
	hide()
	set_process(false)


func present(word: String, sprite: Sprite2D) -> void:
	animal = word
	actor = sprite
	time = 0
	visible = not word.is_empty()
	set_process(visible)
	if visible:
		_pose()
		queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if AccessibilityManager.reduced_motion and time == 0:
		return
	time = 0.0 if AccessibilityManager.reduced_motion else time + delta
	_pose()
	queue_redraw()


func _pose() -> void:
	# Con un encargo, VillageUseMotion controla la pose sobre el mismo paisaje.
	if actor == null:
		return
	var wave: float = sin(time * 1.8)
	var shift: Vector2 = Vector2.ZERO
	match animal:
		"Kay":
			shift = Vector2(52 * sin(time), 6 * wave)
		"Ch'íich'":
			shift = Vector2(32 * sin(time), -14 + 8 * wave)
		"T'u'ul":
			shift = Vector2(9 * wave, -26 * pow(maxf(0, wave), 2))
		"Ma'ax":
			shift = Vector2(24 * wave, -12 + 7 * wave * wave)
		"Áak":
			shift.x = 14 * sin(time * 0.65)
		_:
			shift.y = 2 * wave
	actor.position = Vector2(0, -76) + shift
	actor.scale = Vector2.ONE * 0.84


func _draw() -> void:
	var water: bool = animal in ["Kay", "Áak"]
	var night: bool = animal == "Báalam"
	var dawn: bool = animal == "Ch'íich'"
	var sky: Color = Color("333564") if night else Color("ffbb8e") if dawn else Color("a6e0db")
	var field: Color = Color("367985") if night else Color("56bdbd") if water else Color("aacc73")
	for i: int in 14:
		draw_rect(Rect2(-180, -162 + i * 10, 360, 10), sky.lerp(Color("ffe9af"), i / 17.0))
	draw_circle(Vector2(105, -124 if not dawn else -96), 23, Color("fff1ae"))
	if night:
		for i: int in 19:
			draw_circle(
				Vector2(-168 + i * 18, -150 + (37 * i) % 64),
				1.8 + 0.7 * sin(time + i),
				Color("fff7cf")
			)
	for i: int in 9:
		draw_circle(Vector2(-146 + i * 36, -52), 31 + 3 * sin(i * 4), field.darkened(0.2))
	draw_rect(Rect2(-180, -64, 360, 56), field)
	for side: int in [-1, 1]:
		var x: int = side * 137
		if water:
			draw_texture_rect(PALM, Rect2(x - 34, -149, 68, 97), false)
			for i: int in 5:
				var start: Vector2 = Vector2(side * (35 + i * 27) + sin(time + i) * 5, -54 + i * 9)
				draw_line(start, start + Vector2(19, 0), Color("bff9e4"), 3, true)
		elif animal == "Miis":
			draw_rect(Rect2(x - 31, -101, 62, 78), Color("ffe2a7"))
			draw_colored_polygon(
				PackedVector2Array([Vector2(x - 43, -98), Vector2(x, -141), Vector2(x + 43, -98)]),
				Color("bd6644")
			)
			draw_rect(Rect2(x - 10, -63, 20, 40), Color("378183"))
		else:
			var plant: Texture2D = BLOOM if animal in ["T'u'ul", "Kuuts", "Kaax"] else BUSH
			draw_texture_rect(plant, Rect2(x - 40, -91, 80, 69), false)
		if animal in ["Ma'ax", "Kéej", "K'éek'en"]:
			draw_line(Vector2(x, -155), Vector2(x * 0.55, -126), Color("885031"), 8, true)
			draw_texture_rect(BUSH, Rect2(x - 38, -161, 78, 49), false)
	if animal == "Kay":
		for i: int in 6:
			var phase: float = fposmod(time * 0.36 + i * 0.19, 1.0)
			draw_circle(
				Vector2(72 + sin(i * 3 + time) * 14, -32 - phase * 100),
				3 + i % 3,
				Color("edfffc"),
				false,
				1.6,
				true
			)
	if animal == "Peek'":
		draw_colored_polygon(
			PackedVector2Array(
				[Vector2(-80, -8), Vector2(-14, -73), Vector2(18, -73), Vector2(86, -8)]
			),
			Color("efd599")
		)
	if animal == "Kaax":
		for i: int in 6:
			draw_circle(Vector2(60 + i * 9, -26 - absf(sin(i)) * 12), 6, Color("ffdd60"))
	if animal == "Kéej":
		for i: int in 4:
			draw_circle(Vector2(-107 + 16 * i, -21 - 9 * i), 5, Color("796039"))
	if animal == "Kuuts":
		for i: int in 5:
			draw_circle(
				Vector2(-156 + i * 18, -110 + 8 * sin(time + i)),
				4,
				Color.from_hsv(i * 0.18, 0.7, 1)
			)
