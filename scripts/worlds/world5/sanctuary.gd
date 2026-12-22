extends Control

signal arrived
signal opened
const Opening = preload("res://scripts/worlds/world5/portal_opening.gd")
var opening_origin: Vector2
var opening_time: float = -1.0
const ART = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const PLANTS = [
	preload("res://Arte/aldea/flora/palm.svg"),
	preload("res://Arte/aldea/flora/shrub_03.svg"),
	preload("res://Arte/aldea/flora/bloom_05.svg"),
	preload("res://Arte/aldea/flora/bloom_01.svg")
]
const LOW = Vector2(100, 443)
const HIGH = Vector2(1180, 704)
const CENTERS = [226, 640, 1054]
var walker: KalinWalker
var destination: Vector2
var station: int
var pending: bool
const TRAIL_SPEED = 126.0
const TRAIL_GAP = 51.0
var carrying: bool = false
var offering: MeaningIllustration
var flight: float = 1.0
var origin: Vector2
var clock: float
var effects: Control
var rewards: Array[MeaningIllustration] = []
var leaves: Array[TextureRect] = []
var idle: float = 0
var suggested: bool = false
signal suggest
@onready var plaza: Control = $Plaza
@onready var action: Button = $Plaza/Accion
@onready var instruction: Label = $Plaza/Guia
@onready var ring: PortalVisual = $Plaza/Umbral


func _ready() -> void:
	walker = KalinWalker.new()
	effects = Control.new()
	plaza.scale = Vector2.ONE * 1.085
	plaza.get_node("Suelo").draw.connect(_floor_detail)
	action.pressed.connect(approach)
	for style: String in ["normal", "hover", "pressed", "focus"]:
		action.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	action.focus_mode = Control.FOCUS_NONE
	walker.grounded = true
	walker.position = Vector2(640, 554)
	walker.scale = Vector2.ONE * 0.86
	plaza.add_child(walker)
	for side: int in 2:
		for i: int in 4:
			var art: TextureRect = TextureRect.new()
			art.texture = PLANTS[i]
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.size = [Vector2(230, 319), Vector2(189, 123), Vector2(90, 90), Vector2(86, 76)][i]
			art.pivot_offset = Vector2(art.size.x / 2, art.size.y)
			var x: float = [52, 35, 102, 46][i]
			art.position = (
				Vector2(x if side == 0 else 1280 - x, 356 if i == 0 else 408 + i * 13)
				- art.pivot_offset
			)
			art.flip_h = side == 1
			plaza.add_child(art)
			leaves.append(art)
	for i: int in 3:
		var item: MeaningIllustration = ART.instantiate()
		plaza.add_child(item)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.size = Vector2(87, 83)
		item.position = [Vector2(471, 245), Vector2(720, 245), Vector2(888, 254)][i]
		rewards.append(item)
	offering = ART.instantiate()
	plaza.add_child(offering)
	offering.size = Vector2(92, 85)
	offering.hide()
	effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effects.size = plaza.size
	plaza.add_child(effects)
	effects.draw.connect(_lights)
	plaza.move_child(action, -1)
	plaza.move_child(instruction, -1)
	var panel: StyleBoxFlat = StyleBoxFlat.new()
	panel.bg_color = Color("142744")
	panel.border_color = Color("ffe398")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(24)
	instruction.add_theme_stylebox_override("normal", panel)


func show_memories() -> void:
	set_process(false)
	set_process_unhandled_key_input(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show()
	plaza.scale = Vector2.ONE
	plaza.position = Vector2.ZERO
	opening_time = Opening.DURATION
	ring.energy = 8
	action.hide()
	instruction.hide()
	walker.hide()
	$Plaza/Peek.hide()
	$Plaza/Kaax.hide()
	for item: MeaningIllustration in rewards:
		item.hide()
	effects.queue_redraw()


func restore_position(state: Dictionary) -> void:
	if SaveSchema.is_number(state.get("x")) and SaveSchema.is_number(state.get("y")):
		walker.position = Vector2(float(state.x), float(state.y)).clamp(LOW, HIGH)


func enter(tasks: Array[ExerciseEntry], index: int, state: Dictionary) -> void:
	restore_position(state)
	destination = walker.position
	pending = false
	origin = Vector2(CENTERS[station], 297)
	flight = (
		0.0 if index > 0 and state.is_empty() and not AccessibilityManager.reduced_motion else 1.0
	)
	var section: String = tasks[index].section if index < tasks.size() else "PORTAL"
	match section:
		"IDENTIDAD", "SALUDO", "DESPEDIDA":
			station = 0
		"PETICIONES", "AGRADECIMIENTO":
			station = 2
		_:
			station = 1
	carrying = (
		index > 0
		and tasks[index - 1].section == "PETICIONES"
		and state.get("carrying_offering", state.is_empty()) == true
	)
	if carrying:
		station = 1
		var gift: Array[String] = PortalReplay.meaning(tasks[index - 1].correct)
		offering.show_meaning(gift[0], gift[1])
	offering.visible = carrying
	walker.set_carrying(carrying)
	var animal: String = "Peek'"
	if section == "IDENTIDAD":
		var name_key: String = tasks[index].noun
		if name_key == "Kaax":
			station = 2
		elif not name_key.is_empty():
			animal = name_key
	$Plaza/Peek.texture = GameManager.get_visual_texture(animal)
	$Plaza/Kaax.texture = GameManager.get_visual_texture("Kaax")
	for i: int in 3:
		var subject: TextureRect = [$Plaza/Peek, $Plaza/Libro, $Plaza/Kaax][i]
		subject.self_modulate = Color.WHITE if i == station else Color("bfcae5")
	action.position = Vector2(CENTERS[station] - 83, 198)
	idle = 0
	suggested = false
	instruction.position = Vector2(CENTERS[station] + 53, 205)
	for item: MeaningIllustration in rewards:
		item.hide()
	for i: int in index:
		var slot: int = ["OBJETOS", "CUALIDADES", "PETICIONES"].find(tasks[i].section)
		if slot >= 0 and not (carrying and i == index - 1):
			var pair: Array[String] = PortalReplay.meaning(tasks[i].correct)
			rewards[slot].show()
			rewards[slot].show_meaning(pair[0], pair[1])
			if i == index - 1 and not AccessibilityManager.reduced_motion:
				rewards[slot].celebrate()
	ring.energy = index
	show()
	_follow(0, true)
	_update_prompt()
	effects.queue_redraw()


func deposit(tasks: Array[ExerciseEntry], index: int) -> void:
	if not carrying:
		return
	enter(tasks, index, {"carrying_offering": false})
	if not AccessibilityManager.reduced_motion:
		rewards[2].celebrate()
	AudioManager.play_sfx("acierto")


func _near() -> bool:
	return absf(walker.position.x - CENTERS[station]) < 126 and walker.position.y <= 539


func _update_prompt() -> void:
	instruction.visible = _near() and idle >= 0.85 and not pending
	if idle > 5.0 and not suggested and not pending:
		suggested = true
		suggest.emit()


func _follow(delta: float, snap: bool = false) -> void:
	var weight: Vector2 = ((walker.position - LOW) / (HIGH - LOW)).clamp(Vector2.ZERO, Vector2.ONE)
	weight.y = clampf(inverse_lerp(550.0, HIGH.y, walker.position.y), 0.0, 1.0)
	var target: Vector2 = (size - plaza.size * plaza.scale) * weight
	plaza.position = (
		target
		if snap or AccessibilityManager.reduced_motion
		else plaza.position.lerp(target, 1.0 - exp(-8 * delta))
	)


func _floor_detail() -> void:
	var floor_art: ColorRect = $Plaza/Suelo
	for x: float in [62.0, 317.0, 640.0, 963.0, 1218.0]:
		floor_art.draw_line(Vector2(x, 0), Vector2(x + (x - 640) * 0.13, 120), Color("48557d"), 3)
	floor_art.draw_line(Vector2(0, 5), Vector2(1280, 5), Color("4d567d"), 4)
	for i: int in 23:
		var center: Vector2 = Vector2(i * 56 + 20, 100)
		floor_art.draw_polyline(
			PackedVector2Array(
				[
					center + Vector2(-25, 0),
					center + Vector2(0, -13),
					center + Vector2(25, 0),
					center + Vector2(0, 13),
					center + Vector2(-25, 0)
				]
			),
			Color("b0a5a3"),
			3
		)


func awaken() -> void:
	if opening_time >= 0:
		return
	opening_origin = plaza.position
	opening_time = 0
	pending = false
	action.hide()
	instruction.hide()
	flight = 1.0
	walker.step(Vector2.ZERO, 0, true, Vector2.UP)
	AudioManager.play_sfx("portal_abrir")
	effects.queue_redraw()


func approach() -> void:
	if opening_time >= 0:
		return
	if not visible or get_tree().paused:
		return
	idle = 0
	if _near():
		arrived.emit()
	else:
		destination = Vector2(CENTERS[station], 509)
		pending = true


func _gui_input(event: InputEvent) -> void:
	if opening_time >= 0:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local: Vector2 = plaza.get_transform().affine_inverse() * event.position
		if (
			action.get_rect().has_point(local)
			or (station == 1 and local.distance_to(Vector2(640, 146)) < 120)
		):
			approach()
		else:
			pending = false
			destination = local.clamp(LOW, HIGH)
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	if (
		event is InputEventKey
		and visible
		and event.pressed
		and not event.echo
		and event.keycode == KEY_E
	):
		get_viewport().set_input_as_handled()
		approach()


func _process(delta: float) -> void:
	if not visible or get_tree().paused:
		return
	var calm: bool = AccessibilityManager.reduced_motion
	if opening_time >= 0:
		var duration: float = 0.55 if calm else Opening.DURATION
		if opening_time < 4.4 and opening_time + delta >= 4.4 and not calm:
			AudioManager.play_sfx("portal_energia")
		opening_time += delta
		var push: float = 0 if calm else smoothstep(0.0, 6.5, opening_time)
		var tremor: float = (
			0
			if calm
			else (
				2.6
				* smoothstep(2.8, 4.4, opening_time)
				* (1.0 - smoothstep(4.4, 5.8, opening_time))
			)
		)
		plaza.scale = Vector2.ONE * (1.085 + push * 0.085)
		plaza.position = opening_origin.lerp(
			Vector2((size.x - plaza.size.x * plaza.scale.x) * 0.5, -6), push
		)
		plaza.position += Vector2(sin(opening_time * 31), cos(opening_time * 38)) * tremor
		effects.queue_redraw()
		if opening_time >= duration:
			set_process(false)
			opened.emit()
		return
	if not calm:
		clock += delta
		flight = minf(1.0, flight + delta * 0.85)
		$Plaza/Peek.position.y = 202 + 3 * sin(clock * 2.2)
		$Plaza/Kaax.position.y = 202 + 3 * cos(clock * 2.0)
		for i: int in leaves.size():
			leaves[i].rotation = sin(clock * 1.4 + i) * 0.026
		effects.queue_redraw()
	if flight < 1.0:
		if calm:
			flight = 1.0
		effects.queue_redraw()
	var axis: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	axis.x += int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	axis.y += int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var start: Vector2 = walker.position
	if not axis.is_zero_approx():
		pending = false
		destination = (start + axis.normalized() * 390 * delta).clamp(LOW, HIGH)
	walker.position = start.move_toward(destination, 390 * delta)
	walker.step((walker.position - start) / maxf(delta, 0.001), delta, calm)
	walker.apply_depth(walker.position.y, Vector2(LOW.y, HIGH.y))
	if walker.position.is_equal_approx(start):
		idle += delta
	else:
		idle = 0
		suggested = false
	if carrying:
		offering.position = (
			plaza.get_global_transform().affine_inverse() * walker.carry_anchor()
			- offering.size * 0.5
		)
	_follow(delta)
	_update_prompt()
	if calm:
		effects.queue_redraw()
	if pending and walker.position.is_equal_approx(destination):
		pending = false
		arrived.emit()


func _lights() -> void:
	for i: int in 48:
		var phase: float = clock + i * 2.4
		var p: Vector2 = Vector2((i * 179) % 1280, 12 + (i * 83) % 339)
		p += Vector2(sin(phase), cos(phase * 0.75)) * 10
		effects.draw_circle(p, 6, Color(1, 0.92, 0.5, 0.13))
		effects.draw_circle(p, 2, Color(1, 1, 0.75, 0.72 + sin(phase) * 0.24))
	for i: int in 4:
		var at: Vector2 = Vector2(640, 149) + Vector2.from_angle(-2.86 + i * 0.86) * 138
		effects.draw_circle(at, 15, Color("f9c765"))
		effects.draw_circle(at, 10, Color("fff5a0"))
	if opening_time >= 0:
		Opening.draw(effects, opening_time, AccessibilityManager.reduced_motion)
		return
	if flight < 1.0 and not AccessibilityManager.reduced_motion:
		var angle: float = -PI / 2 + TAU * (ring.energy - 1) / 8
		var goal: Vector2 = Vector2(640, 146) + Vector2.from_angle(angle) * 116
		var progress: float = minf(flight / 0.65, 1.0)
		var page: Vector2 = origin.lerp(goal, progress) - Vector2(0, sin(PI * progress) * 94)
		if progress >= 1.0:
			var wave: float = (flight - 0.65) / 0.35
			var shine: Color = Color(1, 0.87, 0.45, 1.0 - wave)
			effects.draw_arc(goal, 12 + wave * 37, 0, TAU, 40, shine, 4, true)
			for side: int in [-1, 1]:
				effects.draw_arc(
					Vector2(640, 146), 116, angle, angle + side * PI * wave, 42, shine, 5, true
				)

		effects.draw_circle(page, 27, Color(1, 0.79, 0.2, 0.32))
		effects.draw_rect(Rect2(page - Vector2(9, 12), Vector2(18, 24)), Color("fff0a5"))
	var center: Vector2 = Vector2(CENTERS[station], 289 if station == 1 else 275)
	var radius: float = 67 if station == 1 else 81
	var hover: bool = action.is_hovered()
	var gold: Color = Color("ffdf87")
	effects.draw_arc(center, radius, 0, TAU, 64, Color(gold, 0.21), 11, true)
	effects.draw_arc(center, radius, 0, TAU, 64, gold, 4 if hover else 2, true)
	for i: int in 6:
		var spark: Vector2 = center + Vector2.from_angle(clock + i * TAU / 6) * radius
		effects.draw_circle(spark, 5, Color("fff6bb"))
	if not _near():
		var start: Vector2 = walker.position + Vector2(0, -115)
		var end: Vector2 = Vector2(center.x, 369)
		var distance: float = start.distance_to(end)
		var direction: Vector2 = start.direction_to(end)
		var offset: float = fposmod(clock * TRAIL_SPEED, TRAIL_GAP)
		for i: int in ceili(distance / TRAIL_GAP):
			var travel: float = offset + i * TRAIL_GAP
			if travel >= distance:
				break
			var point: Vector2 = start + direction * travel
			var strength: float = smoothstep(0.0, 12.0, minf(travel, distance - travel))
			effects.draw_circle(point, 8, Color(gold, 0.25 * strength))
			effects.draw_circle(point, 3, Color(gold, strength))
