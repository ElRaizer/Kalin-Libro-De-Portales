extends Control

signal finished
signal cancelled
const BOARD = preload("res://scripts/features/exercises/kitchen_board.gd")
var board: BOARD
var mixing: bool
var step: int
var dragging: bool
var prompt: Label
const CENTER = Vector2(640, 315)
const TURNS: int = 2
const RING = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]


func _ready() -> void:
	size = Vector2(1280, 644)
	prompt = Label.new()
	prompt.position = Vector2(290, 92)
	prompt.size = Vector2(700, 64)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 30)
	prompt.add_theme_color_override("font_color", Color("573322"))
	add_child(prompt)
	board = BOARD.new()
	add_child(board)
	board.setup(prompt)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.position = Vector2(375, 121)
	board.scale = Vector2.ONE * 2.3
	var guides: Control = Control.new()
	guides.name = "Guides"
	guides.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(guides)
	guides.draw.connect(draw_guides.bind(guides))
	var back: Button = Button.new()
	back.theme_type_variation = &"KalinPrimaryButton"
	NavigationIcon.new().attach(back, NavigationIcon.Action.BACK)
	back.position = Vector2(560, 510)
	back.size = Vector2(160, 62)
	back.pressed.connect(func(): cancelled.emit())
	add_child(back)
	hide()


func begin(art: MeaningIllustration) -> void:
	step = 0
	dragging = false
	board.tool_tip = Vector2.ZERO
	mixing = art.word == "janal"
	board.place(art)
	board.tool.hide()
	board.in_gesture = true
	prompt.text = "Mezcla siguiendo el círculo" if mixing else "Desliza hacia abajo dos veces"
	show()
	refresh()


func target(index: int) -> Vector2:
	if mixing:
		return CENTER + RING[index % 4] * 101
	return CENTER + Vector2(-57 if index < 2 else 57, -83 if index % 2 == 0 else 83)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.15, 0.13, 0.78))
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = Color("fff0cd")
	card.set_corner_radius_all(32)
	draw_style_box(card, Rect2(285, 78, 710, 418))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if not dragging and step % 2 == 1 and not mixing:
			step -= 1
			refresh()
	if dragging and (event is InputEventMouseMotion or event is InputEventMouseButton):
		trace(get_local_mouse_position())


func trace(point: Vector2) -> void:
	if not visible:
		return
	if dragging and not AccessibilityManager.reduced_motion:
		var local: Vector2 = (point - board.position) / board.scale - board.dish.position
		if not mixing:
			local += Vector2(18, -9)
		board.tool_tip = local.clamp(Vector2(55, 30), Vector2(161, 120))
	if point.distance_to(target(step)) > 53:
		return
	step += 1
	if step >= (TURNS * 4 + 1 if mixing else 4):
		hide()
		finished.emit()
		return
	refresh()


func refresh() -> void:
	if mixing:
		prompt.text = "Mezcla · Vuelta %d de %d" % [1 + floori(maxi(step - 1, 0) / 4.0), TURNS]
	var goal: float = float(maxi(step - 1, 0)) / 4.0 if mixing else (1.0 if step >= 2 else 0.0)

	if board.movement:
		board.movement.kill()
	if AccessibilityManager.reduced_motion or step == 0:
		board.gesture_progress = goal
	else:
		board.movement = board.create_tween()
		(
			board
			. movement
			. tween_property(board, "gesture_progress", goal, 0.24)
			. set_trans(Tween.TRANS_SINE)
			. set_ease(Tween.EASE_OUT)
		)
	queue_redraw()
	get_node("Guides").queue_redraw()


func draw_guides(layer: Control) -> void:
	var teal: Color = Color("146859")
	if mixing:
		layer.draw_arc(CENTER, 101, 0, TAU, 64, teal, 5, true)
		if step > 1 and (step - 1) % 4 != 0:
			layer.draw_arc(
				CENTER,
				101,
				-PI / 2,
				-PI / 2 + TAU * ((step - 1) % 4) / 4.0,
				48,
				Color("ef9f36"),
				9,
				true
			)
	else:
		for i: int in [0, 2]:
			layer.draw_line(target(i), target(i + 1), teal, 4, true)
	for i: int in 4:
		if i == step % 4:
			continue
		layer.draw_circle(target(i), 12, teal)
	layer.draw_circle(target(step), 29, teal)
	layer.draw_circle(target(step), 23, Color("ffd869"))
	layer.draw_string(
		ThemeDB.fallback_font,
		target(step) + Vector2(-13, 10),
		["↑", "→", "↓", "←"][step % 4] if mixing else "↓",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		31,
		teal
	)
	layer.draw_string(
		ThemeDB.fallback_font,
		Vector2(350, 472),
		"Arrastra o usa las flechas",
		HORIZONTAL_ALIGNMENT_CENTER,
		580,
		24,
		teal
	)
