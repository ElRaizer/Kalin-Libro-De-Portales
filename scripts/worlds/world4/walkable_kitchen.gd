extends Control

signal delivery(food: String, quality: String)
signal changed
const GESTURE = preload("res://scripts/worlds/world4/kitchen_gesture.gd")
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const FLOOR: Texture2D = preload("res://Arte/backgrounds/puesto_milpa.svg")
const FOODS: Array[String] = ["ja'", "ich", "ja'as", "K'úum", "janal"]
const QUALITIES: Array[String] = ["mejen", "nojoch", "Jats'uts", "ki'", ""]
const AREA = Rect2(246, 253, 748, 200)
var hero: KalinWalker
var gesture: GESTURE
var held: MeaningIllustration
var portrait: TextureRect
var order: Label
var hint: Label
var ticket: Label
var stations: Dictionary = {}
var pending: String = ""
var destination: Vector2
var food: String = ""
var quality: String = ""
var cooked: bool = false
var plated: bool = false
var needs_prep: bool
var expected: ExerciseEntry
var locked: Callable
var plate: Control
var highlight: Panel
const HELP = preload("res://scripts/worlds/world4/kitchen_help.gd")
const AISLE = Rect2(246, 125, 26, 440)
var slides: HELP
var key_tip: Label
var dish_icon: TextureRect
var cue: Label
var idle: float = 0
var last_station: String
var pulse: float = 0


func _ready() -> void:
	position = Vector2(0, 76)
	size = Vector2(1280, 644)
	theme = preload("res://themes/kalin_theme.tres")
	_picture(FLOOR, Vector2.ZERO, size)
	for i: int in FOODS.size():
		_station(FOODS[i], Rect2(17, 13 + i * 110, 168, 107), Vector2(246, 125 + i * 110), FOODS[i])
		var art: MeaningIllustration = ART.instantiate()
		add_child(art)
		art.size = Vector2(118, 85)
		art.position = Vector2(42, -3 + i * 110)
		art.show_meaning(FOODS[i])
	for i: int in QUALITIES.size():
		_station(
			"q" + str(i),
			Rect2(329 + i * 140, 476, 137, 82),
			Vector2(396 + i * 140, 453),
			QUALITIES[i] if i < 4 else "Natural"
		)
	_station("cut", Rect2(324, 15, 135, 128), Vector2(392, 253), "Cortar")
	_picture(preload("res://Arte/backgrounds/tabla_cocina.svg"), Vector2(327, 19), Vector2(132, 75))
	_station("mix", Rect2(464, 15, 133, 128), Vector2(531, 253), "Mezclar")
	var bowl: TextureRect = _picture(
		preload("res://Arte/aldea/uso/comida.svg"), Vector2(470, 13), Vector2(122, 87)
	)
	SceneryMotion.new().attach(bowl, "steam")
	_station("plate", Rect2(1060, 214, 197, 139), Vector2(994, 286), "Emplatar")
	dish_icon = _picture(
		preload("res://Arte/aldea/uso/plato_bonito.svg"), Vector2(1091, 204), Vector2(140, 109)
	)
	_station("give", Rect2(1060, 373, 197, 171), Vector2(994, 416), "Entregar")
	portrait = _picture(null, Vector2(1095, 356), Vector2(135, 134))
	order = _text(Rect2(640, 19, 601, 114), 29, Color("54321e"))
	hint = _text(Rect2(0, 590, 1280, 52), 25, Color.WHITE)
	ticket = _text(Rect2(502, 161, 543, 66), 24, Color("143f38"))
	highlight = Panel.new()
	highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rim: StyleBoxFlat = StyleBoxFlat.new()
	rim.draw_center = false
	rim.border_color = Color("ffed86")
	rim.set_border_width_all(5)
	rim.set_corner_radius_all(14)
	highlight.add_theme_stylebox_override("panel", rim)
	add_child(highlight)
	highlight.hide()
	hero = KalinWalker.new()
	hero.grounded = true
	add_child(hero)
	hero.scale = Vector2.ONE * 0.81
	hero.position = Vector2(618, 380)
	destination = hero.position
	held = ART.instantiate()
	add_child(held)
	held.size = Vector2(93, 75)
	dish_icon.pivot_offset = dish_icon.size * 0.5
	cue = _text(Rect2(1129, 161, 64, 58), 42, Color("124d46"))
	cue.text = "▼"
	cue.hide()
	key_tip = _text(Rect2(0, 0, 54, 50), 32, Color("fff7d5"))
	key_tip.text = "E"
	var key_style: StyleBoxFlat = StyleBoxFlat.new()
	key_style.bg_color = Color("173d38")
	key_style.border_color = Color("ffdd6e")
	key_style.set_border_width_all(4)
	key_style.set_corner_radius_all(12)
	key_tip.add_theme_stylebox_override("normal", key_style)
	key_tip.hide()
	gesture = GESTURE.new()
	add_child(gesture)
	gesture.finished.connect(_finish_prep)
	gesture.cancelled.connect(gesture.hide)
	slides = HELP.new()
	slides.install(self)
	hide()


func _picture(tex: Texture2D, pos: Vector2, extent: Vector2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	node.texture = tex
	node.position = pos
	node.size = extent
	return node


func _text(rect: Rect2, font_size: int, color: Color) -> Label:
	var node: Label = Label.new()
	node.position = rect.position
	node.size = rect.size
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	return node


func _station(id: String, rect: Rect2, pos: Vector2, title: String) -> void:
	stations[id] = [rect, pos]
	var tag: Label = _text(
		Rect2(
			rect.position.x + 4,
			rect.end.y - 42 if not id.begins_with("q") else rect.position.y + 19,
			rect.size.x - 8,
			42
		),
		26,
		Color.WHITE
	)
	tag.text = title
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color("75458c") if id.begins_with("q") else Color("165d52")
	box.set_corner_radius_all(12)
	tag.add_theme_stylebox_override("normal", box)


func start(entry: ExerciseEntry, index: int, cut: bool) -> void:
	expected = entry
	needs_prep = cut
	food = ""
	quality = ""
	cooked = false
	plated = false
	pending = ""
	destination = hero.position
	portrait.texture = entry.sprite
	AnimalPortrait.present(portrait, entry.animal)
	var instruction: String = "Sin cortar"
	if cut:
		instruction = "Mezcla en el tazón" if entry.food == "janal" else "En trocitos"
	elif entry.food == "ja'":
		instruction = "Directo al mostrador"
	order.text = "%d · %s\n%s · %s" % [index, entry.animal, entry.translation, instruction]
	order.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gesture.hide()
	slides.close()
	_reset_tip()
	show()
	_update_hand()
	help()


func help() -> void:
	if not food.is_empty() and food != expected.food:
		hint.text = "Comprueba el ingrediente en la despensa."
	elif food.is_empty():
		if plated:
			hint.text = "Ya tienes el plato. Busca el ingrediente en la despensa."
			return
		hint.text = "Elige en la despensa   ·   Clic para caminar o WASD + E"
	elif cooked != needs_prep:
		hint.text = (
			"Toma otro ingrediente entero"
			if cooked
			else (
				"Usa el tazón para mezclar"
				if expected.food == "janal"
				else "Ve a la tabla para cortar"
			)
		)
	elif quality != expected.modifier:
		hint.text = "Revisa la cualidad en los puestos de abajo."
	elif not plated and food != "ja'":
		hint.text = "Lleva la comida al plato."
	else:
		hint.text = "Lleva el pedido al vecino"


func _update_hand() -> void:
	hero.set_carrying(plated or not food.is_empty())
	held.visible = not food.is_empty() and not cooked and not plated
	ticket.text = ""
	if not food.is_empty():
		held.show_meaning(food, quality)
		ticket.text = ("In k'a'at  " + food + "  " + quality).strip_edges()
	if is_instance_valid(plate):
		plate.hide()
		plate.queue_free()
		plate = null
	if plated and food.is_empty():
		plate = _picture(dish_icon.texture, Vector2.ZERO, Vector2(108, 81))
		move_child(plate, gesture.get_index())
	elif cooked or plated:
		gesture.board.place(held, cooked)
		plate = gesture.board.serving_copy(plated)
		plate.scale = Vector2.ONE * (0.54 if plated else 0.38)
		add_child(plate)
		move_child(plate, gesture.get_index())
	_follow()


func _follow() -> void:
	held.position = hero.position + Vector2(-47, -88)
	if is_instance_valid(plate):
		plate.position = hero.position - (Vector2(54, 83) if food.is_empty() else Vector2(106, 117))


func _finish_prep() -> void:
	cooked = true
	_update_hand()
	help()
	changed.emit()


func use_station(id: String) -> void:
	_reset_tip()
	pulse = 0.0
	if id in FOODS:
		food = id
		quality = ""
		cooked = false
		if food == "ja'":
			plated = false
	elif id == "plate":
		if food == "ja'":
			hint.text = "El agua ya está en su vaso."
			return
		plated = true
	elif food.is_empty():
		hint.text = "Primero toma un ingrediente de la despensa."
		return
	elif id.begins_with("q"):
		var choice: String = QUALITIES[int(id.substr(1))]
		if not CombinationCatalog.allowed(CombinationCatalog.key(food, choice)):
			hint.text = "Esa cualidad no combina con este ingrediente."
			return
		quality = choice
	elif id in ["cut", "mix"]:
		if food == "ja'" or (id == "mix") != (food == "janal"):
			hint.text = (
				"El agua se entrega directamente."
				if food == "ja'"
				else ("Usa el tazón." if food == "janal" else "Usa la tabla.")
			)
			return
		if cooked:
			hint.text = "Para empezar de nuevo, toma otro ingrediente."
			return
		gesture.begin(held)
		return
	elif id == "give":
		if food != expected.food:
			hint.text = "Revisa el ingrediente del pedido."
			return
		if cooked != needs_prep:
			help()
			return
		if quality != expected.modifier:
			hint.text = "Revisa la cualidad. Usa Natural si no piden ninguna."
			return
		if food != "ja'" and not plated:
			hint.text = "Coloca la comida en un plato antes de entregarla."
			return
		delivery.emit(food, quality)
		return
	_update_hand()
	changed.emit()
	help()


func go(point: Vector2) -> void:
	pending = ""
	for id: String in stations:
		var rect: Rect2 = stations[id][0]
		if rect.has_point(point):
			pending = id
			destination = stations[id][1]
			return
	destination = _walkable(point)


func _gui_input(event: InputEvent) -> void:
	if locked.call() or gesture.visible or slides.visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		go(get_local_mouse_position())
		accept_event()


func nearest() -> String:
	var best: float = 81
	var key: String = ""
	for id: String in stations:
		var distance: float = hero.position.distance_to(stations[id][1])
		if distance < best:
			key = id
			best = distance
	return key


func _input(event: InputEvent) -> void:
	if (
		not visible
		or locked.call()
		or not event is InputEventKey
		or not event.pressed
		or event.echo
	):
		return
	if slides.visible:
		slides.navigate(event.keycode)
		get_viewport().set_input_as_handled()
		return
	if gesture.visible:
		if event.keycode == KEY_ESCAPE:
			gesture.hide()
		elif gesture.mixing:
			if event.keycode == [KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_LEFT][gesture.step % 4]:
				gesture.trace(gesture.target(gesture.step))
		elif event.keycode == KEY_DOWN:
			gesture.trace(gesture.target(gesture.step))
			gesture.trace(gesture.target(gesture.step))
		else:
			return
	elif event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
		var id: String = nearest()
		if not id.is_empty():
			pending = ""
			destination = hero.position
			use_station(id)
		else:
			hint.text = "Acércate al puesto que quieras usar."
	elif event.keycode not in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible or locked.call() or gesture.visible or slides.visible:
		return
	var axis: Vector2 = Vector2(
		(
			float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
			- float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		),
		(
			float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
			- float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		)
	)
	var prev: Vector2 = hero.position
	if not axis.is_zero_approx():
		pending = ""
		var candidate: Vector2 = prev + axis.normalized() * 425 * delta
		if prev.y < AREA.position.y or prev.y > AREA.end.y:
			candidate.x = minf(candidate.x, AISLE.end.x)
		destination = _walkable(candidate)
	hero.position = _advance(prev, destination, 425 * delta)
	hero.step(
		(hero.position - prev) / maxf(delta, 0.001), delta, AccessibilityManager.reduced_motion
	)
	_follow()
	var focus_id: String = pending if not pending.is_empty() else nearest()
	_update_cues(delta, focus_id, prev.is_equal_approx(hero.position))
	highlight.visible = not focus_id.is_empty()
	if highlight.visible:
		var rect: Rect2 = stations[focus_id][0]
		highlight.position = rect.position
		highlight.size = rect.size
	if hero.position.is_equal_approx(destination) and not pending.is_empty():
		var id: String = pending
		pending = ""
		use_station(id)


func restore(state: Dictionary) -> void:
	var item: String = str(state.get("food", ""))
	var modifier: String = str(state.get("modifier", ""))
	if item.is_empty() and state.get("kitchen_plate", false) == true:
		food = ""
		quality = ""
		cooked = false
		plated = true
		_update_hand()
		help()
		return
	if item not in FOODS or not CombinationCatalog.allowed(CombinationCatalog.key(item, modifier)):
		return
	food = item
	quality = modifier
	cooked = item != "ja'" and state.get("kitchen_cut", false) == true
	plated = item != "ja'" and state.get("kitchen_plate", false) == true
	_update_hand()
	help()


func _walkable(point: Vector2) -> Vector2:
	if point.x <= AISLE.end.x:
		return point.clamp(AISLE.position, AISLE.end)
	return point.clamp(AREA.position, AREA.end)


func _advance(origin: Vector2, goal: Vector2, budget: float) -> Vector2:
	var corner: Vector2 = goal
	if origin.x > AISLE.end.x and goal.y != clampf(goal.y, AREA.position.y, AREA.end.y):
		corner = Vector2(AISLE.end.x, clampf(goal.y, AREA.position.y, AREA.end.y))
	elif goal.x > AISLE.end.x and origin.y != clampf(origin.y, AREA.position.y, AREA.end.y):
		corner = Vector2(AISLE.end.x, clampf(origin.y, AREA.position.y, AREA.end.y))
	var remaining: float = budget - origin.distance_to(corner)
	return (
		origin.move_toward(corner, budget) if remaining < 0 else corner.move_toward(goal, remaining)
	)


func show_steps() -> void:
	_reset_tip()
	gesture.dragging = false
	if slides.visible:
		slides.close()
	else:
		slides.open(_help_page())


func _help_page() -> int:
	if gesture.visible:
		return 2
	if food.is_empty():
		return 1 if plated else 0
	if food != expected.food or (cooked and not needs_prep):
		return 1
	if needs_prep and not cooked:
		return 2
	if quality != expected.modifier:
		return 3
	if food != "ja'" and not plated:
		return 4
	return 5


func _reset_tip() -> void:
	idle = 0
	key_tip.hide()


func _update_cues(delta: float, id: String, still: bool) -> void:
	if id != last_station or not still or id.is_empty():
		_reset_tip()
		last_station = id
	else:
		idle += delta
		if idle >= 2.0:
			key_tip.position = hero.position - Vector2(27, 178)
			if key_tip.position.y < 4:
				key_tip.position = hero.position + Vector2(34, -105)
			key_tip.show()
	var can_plate: bool = food != "" and food != "ja'" and not plated and cooked == needs_prep
	cue.visible = can_plate
	pulse = pulse + delta if can_plate else 0.0
	var pulse_weight: float = 0.5 - 0.5 * cos(TAU * pulse / 1.6)
	if AccessibilityManager.reduced_motion:
		pulse_weight = 0
	dish_icon.scale = Vector2.ONE * (1.0 + pulse_weight * 0.18)
	cue.position.y = 161 - 9 * pulse_weight
