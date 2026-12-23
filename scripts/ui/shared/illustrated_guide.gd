class_name IllustratedGuide
extends Control

const INK = Color("#164e4a")
const GOLD = Color("#dc9b3b")

var _leaf: Polygon2D
var _flip: Tween
var pages: Array[Dictionary] = []
var page: int = 0
var elapsed: float = 0.0
var _previous: Button
var _next: Button
var _hint: Button
var _action: Callable
var _focus: Control
var _title: Label
var _body: Label
var _keys: Label


func install(host: Node) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "ManualLayer"
	layer.layer = 80
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(layer)
	name = "Manual"
	layer.add_child(self)
	size = Vector2(1280, 720)
	theme = preload("res://themes/kalin_theme.tres")
	hide()
	set_process(false)
	set_process_input(false)
	_title = _label(190, 72, 32)
	_body = _label(270, 124, 24)
	_keys = _label(407, 58, 20)
	_previous = _button("Anterior", 690, 503, 160, turn.bind(-1))
	_next = _button("Siguiente", 875, 503, 190, turn.bind(1))
	_next.theme_type_variation = &"KalinPrimaryButton"
	_button("Cerrar", 970, 122, 118, close)
	_hint = _button("Pista", 240, 504, 245, _request_hint)
	_leaf = Polygon2D.new()
	_leaf.z_index = 2
	_leaf.hide()
	add_child(_leaf)


func _label(y: int, h: int, font_size: int) -> Label:
	var label: Label = Label.new()
	label.position = Vector2(677, y)
	label.size = Vector2(406, h)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	add_child(label)
	return label


func _button(caption: String, x: int, y: int, w: int, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = caption
	button.theme_type_variation = &"KalinSecondaryButton"
	button.position = Vector2(x, y)
	button.size = Vector2(w, 48)
	button.pressed.connect(callback)
	add_child(button)
	return button


func add_page(id: String, title: String, body: String, keys: String) -> void:
	pages.append({"id": id, "title": title, "body": body, "keys": keys})


func present(first: String, action: Callable, hint_text: String) -> void:
	if visible or get_tree().paused or pages.is_empty():
		return
	_focus = get_viewport().gui_get_focus_owner()
	_action = action
	_hint.visible = action.is_valid()
	_hint.text = hint_text
	page = 0
	for i: int in pages.size():
		if pages[i].id == first:
			page = i
	get_tree().paused = true
	show()
	set_process_input(true)
	turn(0)
	_next.grab_focus()


func turn(step: int) -> void:
	if page + step >= pages.size():
		close()
		return
	if page + step < 0:
		return
	if _flip:
		_flip.kill()
	_leaf.hide()
	if step != 0 and not AccessibilityManager.reduced_motion:
		_leaf.show()
		_flip = create_tween()
		_flip.tween_method(_fold.bind(signi(step)), 0.0, 1.0, 0.36)
		_flip.tween_callback(_leaf.hide)
	page += step
	elapsed = 0.0
	_title.text = pages[page].title
	_body.text = pages[page].body
	_keys.text = pages[page].keys
	if page == 0 and _previous.has_focus():
		_next.grab_focus()
	_previous.disabled = page == 0
	_next.text = "Listo" if page == pages.size() - 1 else "Siguiente"
	set_process(not AccessibilityManager.reduced_motion)
	queue_redraw()


func _fold(t: float, direction: int) -> void:
	var bend: float = sin(PI * t)
	var edge: float = 636.0 + 508.0 * direction * cos(PI * t)
	var lift: float = 32.0 * bend
	_leaf.color = Color("#fff3cc").lerp(Color("#dbb477"), 0.45 * bend)
	_leaf.color.a = bend * 0.92
	_leaf.polygon = PackedVector2Array(
		[Vector2(636, 99), Vector2(edge, 101 - lift), Vector2(edge, 600 - lift), Vector2(636, 603)]
	)


func _request_hint() -> void:
	close()
	_action.call()


func close() -> void:
	if not visible:
		return
	hide()
	set_process(false)
	set_process_input(false)
	get_tree().paused = false
	if is_instance_valid(_focus) and _focus.is_visible_in_tree():
		_focus.grab_focus()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				close()
			KEY_LEFT:
				turn(-1)
			KEY_RIGHT:
				turn(1)
			_:
				return
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, 4.0)
	queue_redraw()


func _panel(rect: Rect2, color: Color, radius: int) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)


func _draw() -> void:
	if pages.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.12, 0.16, 0.75))
	_panel(Rect2(91, 86, 1098, 560), Color("#103c40"), 38)
	_panel(Rect2(99, 77, 1082, 556), Color("#21716b"), 34)
	_panel(Rect2(112, 88, 1056, 530), GOLD, 28)
	_panel(Rect2(118, 93, 514, 516), Color("#ffedbf"), 25)
	_panel(Rect2(639, 93, 523, 516), Color("#fff9e6"), 25)
	for i: int in 5:
		_panel(Rect2(610, 161 + i * 92, 52, 12), Color("#975626"), 6)
		_panel(Rect2(610, 159 + i * 92, 52, 8), GOLD, 4)
	_panel(Rect2(677, 407, 406, 58), Color("#d6eee0"), 19)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(686, 153),
		"•   %d / %d" % [page + 1, pages.size()],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		21,
		INK
	)
	for i: int in pages.size():
		draw_circle(
			Vector2(880 + (i - (pages.size() - 1) * 0.5) * 23, 581),
			7 if i == page else 4,
			INK if i == page else GOLD
		)
	_panel(Rect2(154, 169, 438, 307), Color("#b4dfd1"), 26)
	draw_example(
		pages[page].id,
		1.0 if AccessibilityManager.reduced_motion else smoothstep(0.25, 3.2, elapsed)
	)


func draw_example(_id: String, _progress: float) -> void:
	pass


func _picture(texture: Texture2D, center: Vector2, extent: float, alpha: float = 1.0) -> void:
	var bounds: Vector2 = texture.get_size()
	bounds *= extent / maxf(bounds.x, bounds.y)
	draw_texture_rect(texture, Rect2(center - bounds * 0.5, bounds), false, Color(1, 1, 1, alpha))
