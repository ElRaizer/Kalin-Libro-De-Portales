class_name IllustratedGuide
extends Control

const INK = Color("#164e4a")
const GOLD = Color("#dc9b3b")

const PaperTurn = preload("res://scripts/ui/shared/paper_turn.gd")
@onready var _leaf: PaperTurn = PaperTurn.new()
var _next_icon: NavigationIcon = NavigationIcon.new()
var pages: Array[Dictionary] = []
var page: int = 0
var _shown: int = 0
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
	var back: NavigationIcon = NavigationIcon.new()
	back.attach(_previous, NavigationIcon.Action.BACK)
	back.set_action(_previous, NavigationIcon.Action.BACK, "Página anterior")
	_next_icon.attach(_next, NavigationIcon.Action.NEXT)
	NavigationIcon.new().attach(
		_button("Cerrar", 1008, 118, 74, close), NavigationIcon.Action.CLOSE
	)
	_hint = _button("Pista", 240, 504, 245, _request_hint)
	add_child(_leaf)
	_leaf.finished.connect(_reveal)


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
	page += step
	set_process(false)
	_leaf.play(Rect2(128, 99, 1016, 504), signi(step), 0.36)
	if not _leaf.visible:
		_reveal()
	if page == 0 and _previous.has_focus():
		_next.grab_focus()
	_previous.disabled = page == 0
	var last: bool = page == pages.size() - 1
	_next_icon.set_action(
		_next,
		NavigationIcon.Action.CHECK if last else NavigationIcon.Action.NEXT,
		"Terminar y volver" if last else "Página siguiente"
	)


func _reveal() -> void:
	_shown = page
	elapsed = 0.0
	_title.text = pages[_shown].title
	_body.text = pages[_shown].body
	_keys.text = pages[_shown].keys
	set_process(not AccessibilityManager.reduced_motion)
	queue_redraw()


func _request_hint() -> void:
	close()
	_action.call()


func close() -> void:
	if not visible:
		return
	_leaf.cancel()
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
		"•   %d / %d" % [_shown + 1, pages.size()],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		21,
		INK
	)
	for i: int in pages.size():
		draw_circle(
			Vector2(880 + (i - (pages.size() - 1) * 0.5) * 23, 581),
			7 if i == _shown else 4,
			INK if i == _shown else GOLD
		)
	_panel(Rect2(154, 169, 438, 307), Color("#b4dfd1"), 26)
	draw_example(
		pages[_shown].id,
		1.0 if AccessibilityManager.reduced_motion else smoothstep(0.25, 3.2, elapsed)
	)


func draw_example(_id: String, _progress: float) -> void:
	pass


func _picture(texture: Texture2D, center: Vector2, extent: float, alpha: float = 1.0) -> void:
	var bounds: Vector2 = texture.get_size()
	bounds *= extent / maxf(bounds.x, bounds.y)
	draw_texture_rect(texture, Rect2(center - bounds * 0.5, bounds), false, Color(1, 1, 1, alpha))
