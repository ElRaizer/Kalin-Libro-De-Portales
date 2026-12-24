extends Control

signal chosen(plot: int)
const PLACES = ["La milpa", "El jardín", "La plaza"]
const SCENERY = [
	preload("res://Arte/numeros/milpa_maiz.svg"),
	preload("res://Arte/aldea/flora/bloom_05.svg"),
	preload("res://Arte/aldea/flora/palm.svg")
]
const SEED = preload("res://Arte/numeros/pieza_cacao.svg")
const BAR = preload("res://Arte/numeros/pieza_barra.svg")
const ZERO = preload("res://Arte/numeros/pieza_concha.svg")
const MIN_FEET = Vector2(99, 398)
const MAX_FEET = Vector2(1181, 525)
var areas: Array[Control] = []
var hint: Label
var nearby: int = -1
var dwell: float = 0.0
var walker: KalinWalker
var signs: Array[Button] = []
var beds: Array[Control] = []
var heading: Label
var instruction: Label
var demo: Control
var value: int = 19
var pending: int = -1
var destination: Vector2
var blocked: Callable
var finished: bool = false
var introduced: bool = false
var intro: Tween
var neighbors: Array[TextureRect] = []
var crops: Array[TextureRect] = []
var plants: Array[TextureRect] = []
var air: Control
var clock: float = 0
var sowing: float = 1.0
var plot_id: int = -1
var sow: Tween
var exit_demo: Button
var close: Button
var tween: Tween


func _ready() -> void:
	position = Vector2(0, 76)
	size = Vector2(1280, 644)
	theme = preload("res://themes/kalin_theme.tres")
	picture(self, preload("res://Arte/backgrounds/bg_milpa.svg"), Rect2(0, 0, 1280, 644))
	var path: Panel = panel_at(Rect2(34, 351, 1212, 188), Color("edc27f"))
	path.mouse_filter = Control.MOUSE_FILTER_IGNORE
	path.draw.connect(_path_detail.bind(path))
	for i: int in 2:
		picture(
			self,
			preload("res://Arte/aldea/flora/shrub_03.svg"),
			Rect2(-45 + i * 1210, 425, 164, 108)
		)
		picture(
			self, preload("res://Arte/aldea/flora/bloom_01.svg"), Rect2(29 + i * 1145, 458, 76, 95)
		)
	for i: int in 3:
		var x: int = 73 + i * 396
		var bed: Panel = panel_at(Rect2(x, 246, 342, 97), Color("91512f"))
		beds.append(bed)
		var portrait: TextureRect = picture(self, SEED, Rect2(x - 20, 137, 149, 152))
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		neighbors.append(portrait)
		var preview: TextureRect = picture(self, SCENERY[i], Rect2(x + 64, 91, 64, 72))
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crops.append(preview)
		var sign_button: Button = button_at(PLACES[i], Rect2(x + 19, 287, 304, 63))
		sign_button.pressed.connect(approach.bind(i))
		signs.append(sign_button)
		var area: Control = Control.new()
		area.position = Vector2(x - 20, 132)
		area.size = Vector2(362, 155)
		area.gui_input.connect(_plot_click.bind(i))
		add_child(area)
		areas.append(area)
	walker = KalinWalker.new()
	walker.grounded = true
	add_child(walker)
	walker.position = Vector2(640, 495)
	destination = walker.position
	heading = caption(Rect2(187, 12, 906, 66))
	instruction = caption(Rect2(24, 556, 1232, 66))
	close = button_at("Continuar", Rect2(983, 554, 273, 69))
	close.pressed.connect(func(): chosen.emit(-1))
	air = Control.new()
	air.mouse_filter = Control.MOUSE_FILTER_IGNORE
	air.size = size
	add_child(air)
	air.draw.connect(_ambience)
	hint = caption(Rect2(0, 0, 48, 46))
	hint.text = "E"
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.hide()
	demo = panel_at(Rect2(0, 0, 1280, 644), Color("fff3d9"))
	demo.draw.connect(_draw_demo)
	exit_demo = button_at("Al patio", Rect2(516, 496, 248, 70), demo)
	exit_demo.pressed.connect(_back)
	demo.hide()
	hide()


func panel_at(rect: Rect2, color: Color) -> Panel:
	var panel: Panel = Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(28)
	panel.add_theme_stylebox_override("panel", box)
	add_child(panel)
	return panel


func picture(parent: Control, texture: Texture2D, rect: Rect2) -> TextureRect:
	var art: TextureRect = TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture = texture
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	art.size = rect.size
	art.position = rect.position
	return art


func caption(rect: Rect2) -> Label:
	var label: Label = Label.new()
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("fff8de"))
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("164c43")
	style.set_corner_radius_all(20)
	label.add_theme_stylebox_override("normal", style)
	add_child(label)
	return label


func button_at(title: String, rect: Rect2, parent: Control = self) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.add_theme_font_size_override("font_size", 23)
	button.theme_type_variation = &"KalinPrimaryButton"
	parent.add_child(button)
	button.position = rect.position
	button.size = rect.size
	return button


func enter(gardens: Array[int]) -> void:
	_reset_hint()
	finished = gardens.size() == 3
	pending = -1
	destination = walker.position
	show()
	close.visible = finished
	heading.text = (
		"¡El patio floreció!" if finished else "Elige dónde ayudar   ·   %d de 3" % gardens.size()
	)
	instruction.text = (
		"¡Las tres zonas recibieron semillas!"
		if finished
		else "Camina con WASD y pulsa E o haz clic en un vecino."
	)
	plants.clear()
	if sow:
		sow.kill()
	plot_id = -1 if gardens.is_empty() else gardens.back()
	sowing = 1.0
	if plot_id >= 0 and not AccessibilityManager.reduced_motion:
		sowing = 0
		sow = create_tween()
		sow.tween_property(self, "sowing", 1.0, 0.85)
	for i: int in 3:
		var done: bool = i in gardens
		crops[i].visible = not done
		areas[i].visible = not done
		areas[i].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		signs[i].disabled = done
		signs[i].text = PLACES[i] + ("   ✓" if done else "")
		for plant: Node in beds[i].get_children():
			plant.free()
		for j: int in 3:
			var height: int = [160, 125, 176][i] - (j % 2) * 17 if done else 41
			var plant: TextureRect = picture(
				beds[i],
				(
					(
						preload("res://Arte/aldea/flora/bloom_08.svg")
						if i == 1 and j == 1
						else SCENERY[i]
					)
					if done
					else preload("res://Arte/aldea/flora/shrub_02.svg")
				),
				Rect2(117 + j * 73, 32 - height, 79 if done else 48, height)
			)
			plants.append(plant)
			plant.pivot_offset = Vector2(plant.size.x / 2, height)
			if done and i == gardens.back() and not AccessibilityManager.reduced_motion:
				(
					plant
					. create_tween()
					. tween_property(plant, "scale", Vector2.ONE, 0.6)
					. from(Vector2.ONE * 0.25)
					. set_delay(j * 0.13)
					. set_trans(Tween.TRANS_BACK)
					. set_ease(Tween.EASE_OUT)
				)
	if gardens.is_empty() and not introduced:
		show_demo()
	else:
		_back()


func set_gardener(index: int, texture: Texture2D) -> void:
	neighbors[index].texture = texture


func suggest() -> void:
	if demo.visible:
		exit_demo.grab_focus()
	elif finished:
		close.grab_focus()
	elif _nearest() >= 0:
		signs[_nearest()].grab_focus()
	else:
		for sign_button: Button in signs:
			if not sign_button.disabled:
				sign_button.grab_focus()
				return


func show_demo() -> void:
	introduced = true
	demo.show()
	value = 19
	blend = 1.0
	exit_demo.grab_focus()
	intro = create_tween()
	intro.tween_interval(1.2)
	intro.tween_callback(_change.bind(1))
	intro.tween_interval(2.7)
	intro.tween_callback(_change.bind(1))


func _back() -> void:
	if intro:
		intro.kill()
	demo.hide()
	if finished:
		close.grab_focus()


func _change(delta: int) -> void:
	value = clampi(value + delta, 19, 21)
	if tween:
		tween.kill()
	blend = 1.0
	if value == 20 and delta == 1 and not AccessibilityManager.reduced_motion:
		tween = create_tween()
		tween.tween_property(self, "blend", 1.0, 0.72).from(0.0).set_trans(Tween.TRANS_SINE)


var blend: float = 1.0:
	set(next):
		blend = next
		demo.queue_redraw()


func _draw_demo() -> void:
	var ink: Color = Color("174b42")
	var font: Font = get_theme_default_font()
	demo.draw_string(
		font,
		Vector2(0, 80),
		"¿Qué pasa al juntar veinte semillas?",
		HORIZONTAL_ALIGNMENT_CENTER,
		1280,
		38,
		ink
	)
	demo.draw_string(
		font, Vector2(120, 158), "%d semillas" % value, HORIZONTAL_ALIGNMENT_CENTER, 480, 32, ink
	)
	for i: int in value:
		var pos: Vector2 = Vector2(200 + (i % 5) * 65, 173 + floorf(i / 5.0) * 48)
		if i < 20 and value >= 20 and (blend < 1.0 or i == 0):
			demo.draw_texture_rect(
				SEED, Rect2(pos.lerp(Vector2(880, 157), blend), Vector2(52, 39)), false
			)
		demo.draw_texture_rect(SEED, Rect2(pos, Vector2(52, 39)), false)
	demo.draw_line(Vector2(719, 241), Vector2(1095, 241), ink, 4)
	var units: int = MayaNumeral.units_of(value)
	for i: int in MayaNumeral.dots_of(units):
		demo.draw_texture_rect(
			SEED, Rect2(880 + (i - (MayaNumeral.dots_of(units) - 1) * 0.5) * 51, 259, 52, 39), false
		)
	for i: int in MayaNumeral.bars_of(units):
		demo.draw_texture_rect(BAR, Rect2(794, 305 + i * 30, 224, 26), false)
	if units == 0:
		demo.draw_texture_rect(ZERO, Rect2(844, 282, 124, 78), false)
	demo.draw_string(
		font,
		Vector2(0, 454),
		[
			"Una semilla más y se completa la veintena.",
			"Un punto arriba vale veinte. La concha indica cero unidades.",
			"Una veintena y una unidad suelta."
		][value - 19],
		HORIZONTAL_ALIGNMENT_CENTER,
		1280,
		28,
		ink
	)


func _plot_click(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		approach(index)


func _nearest() -> int:
	for i: int in 3:
		if (
			not signs[i].disabled
			and absf(walker.position.x - beds[i].get_rect().get_center().x) <= 171
		):
			return i
	return -1


func _reset_hint() -> void:
	nearby = -1
	dwell = 0
	hint.hide()


func _update_hint(delta: float) -> void:
	var index: int = _nearest()
	if nearby != index or pending >= 0:
		_reset_hint()
	if index < 0 or pending >= 0:
		return
	nearby = index
	dwell += delta
	hint.position = neighbors[index].position + Vector2(32, -51)
	hint.visible = dwell >= 0.65


func approach(index: int) -> void:
	if visible and not demo.visible and not blocked.call() and not signs[index].disabled:
		_reset_hint()
		pending = index
		destination = Vector2(244 + 396 * index, 398)


func _gui_input(event: InputEvent) -> void:
	if (
		visible
		and not demo.visible
		and not blocked.call()
		and event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
	):
		pending = -1
		destination = get_local_mouse_position().clamp(MIN_FEET, MAX_FEET)


func _input(event: InputEvent) -> void:
	if (
		not visible
		or blocked.call()
		or not event is InputEventKey
		or not event.pressed
		or event.echo
	):
		return
	if demo.visible and event.keycode == KEY_ESCAPE:
		_back()
	elif not demo.visible and event.keycode == KEY_E:
		var index: int = _nearest()
		if index >= 0:
			approach(index)
	else:
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible or demo.visible or blocked.call():
		return
	if not AccessibilityManager.reduced_motion:
		clock += delta
		for plant: TextureRect in plants:
			plant.rotation = 0.045 * sin(clock * 1.7 + plant.global_position.x * 0.022)
		air.queue_redraw()
	var axis: Vector2 = Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	var prev: Vector2 = walker.position
	if not axis.is_zero_approx() and pending < 0:
		for sign_button: Button in signs:
			if sign_button.has_focus():
				sign_button.release_focus()
		destination = (prev + axis.normalized() * 425 * delta).clamp(MIN_FEET, MAX_FEET)
	walker.position = prev.move_toward(destination, 425 * delta)
	walker.step(
		(walker.position - prev) / maxf(delta, 0.001), delta, AccessibilityManager.reduced_motion
	)
	_update_hint(delta)
	if pending >= 0 and walker.position.is_equal_approx(destination):
		var index: int = pending
		pending = -1
		chosen.emit(index)


func _path_detail(path: Panel) -> void:
	for i: int in 42:
		var pos: Vector2 = Vector2(35 + (i * 89) % 1120, 15 + (i * 67) % 154)
		path.draw_line(pos, pos + Vector2(8 + i % 14, 0), Color("dcac6a"), 5, true)
	for x: int in [210, 606, 1002]:
		for j: int in 3:
			var at: Vector2 = Vector2(x + (j % 2) * 19, 24 + j * 50)
			path.draw_circle(at, 20, Color("f3d199"))
			path.draw_circle(at + Vector2(0, -3), 17, Color("f8daa6"))


func _ambience() -> void:
	for i: int in 3:
		var at: Vector2 = neighbors[i].position + Vector2(74, 119)
		air.draw_texture_rect(
			preload("res://Arte/numeros/tianguis_seed_tray.svg"),
			Rect2(at - Vector2(37, 24), Vector2(74, 50)),
			false
		)
		for j: int in 6:
			var seed_point: Vector2 = at + Vector2((j % 3 - 1) * 13, floorf(j / 3.0) * 10 - 6)
			if i == plot_id:
				var f: float = clampf(sowing * 1.55 - j * 0.1, 0, 1)
				seed_point = seed_point.lerp(Vector2(beds[i].position.x + 144 + j * 31, 279), f)
				seed_point.y -= sin(f * PI) * 82
			air.draw_texture_rect(SEED, Rect2(seed_point - Vector2(7, 5), Vector2(14, 10)), false)
		var center: Vector2 = Vector2(
			302 + i * 396 + sin(clock * 0.84 + i) * 49, 128 + sin(clock * 1.66 + i) * 24
		)
		var radius: float = 6 + 3 * sin(clock * 8 + i)
		for side: int in [-1, 1]:
			air.draw_circle(
				center + Vector2(side * radius, -4),
				radius,
				Color("ffbc45") if i != 1 else Color("a96cc9")
			)
			air.draw_circle(center + Vector2(side * 5, 4), 5, Color("ef7d5c"))
		air.draw_line(center - Vector2(0, 6), center + Vector2(0, 7), Color("493329"), 3, true)
