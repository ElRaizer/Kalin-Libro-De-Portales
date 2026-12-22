extends Control

const HOME = preload("res://scripts/ui/shared/home_symbol.gd")

signal finished
const START = Vector2(186, 161)
const END = Vector2(490, 161)
var fraction: float = 0
var drawing: bool = false
var friend: Texture2D
var animation: Tween


func _ready() -> void:
	position = Vector2(307, 122)
	size = Vector2(666, 296)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hide()


func begin(memory: Dictionary) -> void:
	friend = GameManager.get_visual_texture(memory.get("animal", "Peek'"))
	show()
	queue_redraw()


func _point(f: float) -> Vector2:
	return START.lerp(END, f) + Vector2(0, sin(TAU * f) * 19)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drawing = event.pressed and event.position.distance_to(_point(fraction)) < 64
		accept_event()
	elif event is InputEventMouseMotion and drawing:
		var f: float = clampf(inverse_lerp(START.x, END.x, event.position.x), fraction, 1.0)
		if absf(event.position.y - _point(f).y) < 63:
			fraction = f
			queue_redraw()
			if fraction >= 0.95:
				complete()
		accept_event()


func complete() -> void:
	if animation or not visible:
		return
	drawing = false
	mouse_filter = MOUSE_FILTER_STOP
	animation = create_tween()
	if not AccessibilityManager.reduced_motion:
		animation.tween_method(_set_fraction, fraction, 1.0, (1.0 - fraction) * 0.62)
	else:
		_set_fraction(1)
	animation.tween_interval(0.47)
	animation.tween_callback(_finish)


func _finish() -> void:
	hide()
	finished.emit()


func _set_fraction(value: float) -> void:
	fraction = value
	queue_redraw()


func _draw() -> void:
	var sheet: StyleBoxFlat = StyleBoxFlat.new()
	sheet.bg_color = Color("fff1c9")
	sheet.border_color = Color("88603b")
	sheet.set_border_width_all(5)
	sheet.set_corner_radius_all(26)
	draw_style_box(sheet, Rect2(Vector2.ZERO, size))
	var ink: Color = Color("1c5956")
	draw_string(
		get_theme_default_font(),
		Vector2(16, 49),
		"El último trazo",
		HORIZONTAL_ALIGNMENT_CENTER,
		634,
		29,
		ink
	)
	HOME.paint(self, Vector2(116, 141), 1.0)
	if friend:
		draw_texture_rect(friend, Rect2(503, 78, 134, 137), false)
	for i: int in 26:
		draw_circle(_point(i / 25.0), 4, Color("c5a87a"))
	for i: int in 60:
		var a: float = i / 60.0
		if a >= fraction:
			break
		draw_line(_point(a), _point(minf(fraction, a + 1.0 / 60)), ink, 7, true)
	var tip: Vector2 = _point(fraction)
	draw_circle(tip, 15, Color("f0ad3b"))
	draw_circle(tip, 8, ink)
	draw_line(tip + Vector2(5, -6), tip + Vector2(45, -54), Color("b97a2e"), 15, true)
	draw_line(tip + Vector2(5, -6), tip + Vector2(45, -54), Color("ffd35d"), 9, true)
	draw_string(
		get_theme_default_font(),
		Vector2(12, 264),
		"Arrastra el lápiz hacia tu amigo   ·   Enter",
		HORIZONTAL_ALIGNMENT_CENTER,
		642,
		21,
		ink
	)
