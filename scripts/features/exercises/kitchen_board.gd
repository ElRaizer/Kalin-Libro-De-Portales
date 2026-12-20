extends Control

## Tabla de preparación local. Solo recibe la elección de tarjetas.
const VERBS: Dictionary = {
	"ich": "Cortar", "ja'as": "Rebanar", "K'úum": "Partir", "janal": "Mezclar"
}
var word: String
var quality: String
var prepared: bool = false
var portion: float = 1.0
var texture: Texture2D
var tool: Button
var dish: Control
var message: Label
var movement: Tween
var in_gesture: bool = false
var gesture_progress: float = 0.0:
	set(value):
		gesture_progress = value
		if is_instance_valid(dish):
			dish.queue_redraw()
var tool_tip: Vector2 = Vector2.ZERO:
	set(value):
		tool_tip = value
		if is_instance_valid(dish):
			dish.queue_redraw()
var progress: float = 0.0:
	set(value):
		progress = value
		if is_instance_valid(dish):
			dish.queue_redraw()


func setup(feedback: Label) -> void:
	message = feedback
	size = Vector2(422, 146)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	dish = Control.new()
	dish.size = Vector2(212, 140)
	dish.position = Vector2(10, 3)
	dish.pivot_offset = Vector2(106, 70)
	dish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dish)
	dish.draw.connect(_draw_dish.bind(dish))
	tool = Button.new()
	tool.position = Vector2(237, 41)
	tool.size = Vector2(164, 64)
	tool.theme_type_variation = &"KalinPrimaryButton"
	add_child(tool)
	tool.pressed.connect(_cook)
	hide()


func place(art: MeaningIllustration, keep_cut: bool = false) -> void:
	if movement:
		movement.kill()
	in_gesture = false
	gesture_progress = 0
	word = art.word
	quality = art.quality
	texture = art.picture.texture
	portion = 0.76 if quality == "mejen" else (1.2 if quality == "nojoch" else 1.0)
	prepared = keep_cut
	progress = 1.0 if prepared else 0.0
	_refresh_tool()
	show()


func _refresh_tool() -> void:
	tool.text = "Deshacer" if prepared else VERBS.get(word, "Preparar")
	message.text = "Prueba el utensilio"
	if prepared:
		message.text = (
			{
				"mejen": "Porción pequeña",
				"nojoch": "Porción grande",
				"ki'": "¡Qué rico!",
				"Jats'uts": "Plato adornado"
			}
			. get(quality, "¡Plato listo!")
		)


func _cook() -> void:
	if not is_visible_in_tree():
		return
	if movement:
		movement.kill()
	prepared = not prepared
	_refresh_tool()
	var target: float = 1.0 if prepared else 0.0
	if AccessibilityManager.reduced_motion:
		progress = target
	else:
		movement = create_tween()
		movement.tween_property(self, "progress", target, 0.54).set_trans(Tween.TRANS_SINE)


func serving_copy(with_plate: bool = true) -> Control:
	var copy: Control = Control.new()
	copy.size = dish.size
	copy.pivot_offset = dish.pivot_offset
	copy.position = dish.global_position
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.draw.connect(_draw_dish.bind(copy, with_plate))
	return copy


func reset() -> void:
	if movement:
		movement.kill()
	hide()
	prepared = false


func _oval(canvas: Control, center: Vector2, extent: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 64:
		points.append(center + extent * Vector2.from_angle(i * TAU / 64))
	canvas.draw_colored_polygon(points, color)


func _draw_dish(canvas: Control, with_plate: bool = true) -> void:
	var center: Vector2 = Vector2(106, 87)
	if with_plate:
		_oval(canvas, center + Vector2(0, 8), Vector2(98, 40), Color("85442e"))
		_oval(canvas, center, Vector2(98, 40), Color("dc7741"))
		_oval(canvas, center, Vector2(89, 34), Color("ffe1a4"))
		_oval(canvas, center, Vector2(77, 28), Color("f2b968"))
	if canvas == dish and in_gesture and word == "janal":
		_draw_portion(canvas, center, gesture_progress * TAU)
	elif canvas == dish and in_gesture and gesture_progress > 0:
		_draw_halves(canvas)
	elif progress < 0.5:
		var extent: Vector2 = Vector2(121, 91) * portion
		canvas.draw_texture_rect(
			texture, Rect2(Vector2(106, 98) - extent * Vector2(0.5, 0.84), extent), false
		)
	else:
		_draw_portion(canvas, center)
	if quality == "Jats'uts":
		for i: int in 12:
			canvas.draw_circle(
				center + Vector2(93, 37) * Vector2.from_angle(i * TAU / 12), 3, Color("156353")
			)
	if quality == "ki'":
		for i: int in 3:
			canvas.draw_arc(Vector2(80 + i * 24, 22), 10, -1.3, 1.4, 12, Color("a35529"), 3, true)
	if canvas == dish and progress < 0.98:
		_draw_tool(canvas)


func _draw_halves(canvas: Control) -> void:
	var extent: Vector2 = Vector2(121, 91) * portion
	var origin: Vector2 = Vector2(106, 98) - extent * Vector2(0.5, 0.84)
	var split: float = clampf((90 - origin.x) / extent.x, 0.24, 0.48)
	for i: int in 2:
		var start: float = 0.0 if i == 0 else split
		var scale_part: Vector2 = Vector2(split if i == 0 else 1.0 - split, 1)
		var direction: float = -1 if i == 0 else 1
		var offset: Vector2 = Vector2(
			direction * gesture_progress * 8, -sin(PI * gesture_progress) * 5
		)
		var region: Rect2 = Rect2(
			Vector2(start * texture.get_width(), 0), texture.get_size() * scale_part
		)
		canvas.draw_texture_rect_region(
			texture,
			Rect2(origin + Vector2(start * extent.x, 0) + offset, extent * scale_part),
			region
		)


func _draw_portion(canvas: Control, center: Vector2, spin: float = 0.0) -> void:
	var count: int = 3 if quality == "mejen" else (7 if quality == "nojoch" else 5)
	for i: int in count:
		var angle: float = TAU * i / count + spin + (progress * TAU if word == "janal" else 0.0)
		var at: Vector2 = center + Vector2(42, 15) * Vector2.from_angle(angle) * portion
		if word == "ja'as":
			canvas.draw_circle(at, 14, Color("d79332"))
			canvas.draw_circle(at, 11, Color("ffefa6"))
			canvas.draw_circle(at, 3, Color("b37938"))
		elif word == "K'úum":
			canvas.draw_rect(Rect2(at - Vector2(13, 11), Vector2(26, 22)), Color("a84e24"))
			canvas.draw_rect(Rect2(at - Vector2(13, 14), Vector2(26, 20)), Color("ff9826"))
		else:
			canvas.draw_circle(at, 14, Color("d95f24") if i % 2 == 0 else Color("739734"))
			canvas.draw_circle(
				at - Vector2(0, 3), 11, Color("ffad37") if i % 2 == 0 else Color("c1d958")
			)
			canvas.draw_circle(at - Vector2(3, 6), 3, Color("fff0bf"))


func _draw_tool(canvas: Control) -> void:
	var tip: Vector2 = Vector2(158, 48) + Vector2(-44, 36) * sin(progress * PI)
	if not tool_tip.is_zero_approx():
		tip = tool_tip
	elif in_gesture and word == "janal":
		tip = (
			Vector2(106, 81) + Vector2(39, 34) * Vector2.from_angle(gesture_progress * TAU - PI / 2)
		)
	elif in_gesture:
		tip = Vector2(102 + gesture_progress * 44, 43 + sin(gesture_progress * PI) * 55)
	var handle: Vector2 = tip + Vector2(37, -33)
	canvas.draw_line(tip, handle, Color("834829"), 10, true)
	canvas.draw_line(tip, handle, Color("eeb369"), 5, true)
	if word == "janal":
		_oval(canvas, tip, Vector2(13, 16), Color("99582c"))
		_oval(canvas, tip, Vector2(10, 12), Color("d99045"))
	else:
		canvas.draw_colored_polygon(
			PackedVector2Array(
				[
					tip + Vector2(5, 6),
					tip + Vector2(-24, 25),
					tip + Vector2(-37, 24),
					tip - Vector2(6, 7)
				]
			),
			Color("789596")
		)
		canvas.draw_line(tip + Vector2(4, 6), tip + Vector2(-25, 26), Color("ecffff"), 3, true)
