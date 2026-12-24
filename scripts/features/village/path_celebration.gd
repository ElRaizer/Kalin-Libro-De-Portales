extends RefCounted

const Shelf = preload("res://scripts/features/village/spell_shelf.gd")
const THANKS: Dictionary = {
	"Peek'": "¡Ya reconozco mi porche!",
	"Miis": "¡A dormir en mi hamaca!",
	"Kaax": "¡Justo a tiempo para las tortillas!",
	"Kéej": "¡Llegamos sin pisar los brotes!",
	"K'éek'en": "¡Ya veo mis flores rosas!",
	"Ma'ax": "¡Desde mi escalera te saludo!",
	"Báalam": "¡Conoces bien el monte!",
	"Kuuts": "¡Se ve tu camino desde el mirador!",
	"T'u'ul": "¡Mis hojas llegaron frescas!",
	"Kay": "¡De vuelta al muelle!",
	"Ch'íich'": "¡Mi nido está aquí arriba!",
	"Áak": "¡Cruzamos el río juntos!"
}


static func _frame(parent: Control, color: String, edge: String) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	var paper: StyleBoxFlat = StyleBoxFlat.new()
	paper.bg_color = Color(color)
	paper.border_color = Color(edge)
	paper.set_border_width_all(3)
	paper.set_content_margin_all(16)
	paper.set_corner_radius_all(22)
	frame.add_theme_stylebox_override("panel", paper)
	parent.add_child(frame)
	return frame


static func _label(parent: Control, text: String, size: int, ink: String = "fff3ce") -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(ink))
	parent.add_child(label)
	return label


static func results(
	overlay: CompletionOverlay,
	team: Array[GridWordData],
	earned: int,
	bonus: int,
	points: int,
	saved: bool
) -> void:
	var cards: Array[Dictionary] = []
	for word: GridWordData in team:
		cards.append({"maya": word.maya_word, "spanish": word.spanish_word, "sprite": word.sprite})
	_present(overlay, cards, earned, bonus, points, saved, "Caminos", "¡Todos en casa!")


static func house_results(
	overlay: CompletionOverlay,
	objects: Array[ExerciseEntry],
	earned: int,
	bonus: int,
	points: int,
	saved: bool
) -> void:
	var cards: Array[Dictionary] = []
	for item: ExerciseEntry in objects:
		cards.append(
			{
				"maya": item.maya,
				"spanish": Shelf.translation(item.maya),
				"sprite": Shelf.texture(CombinationCatalog.key(item.maya))
			}
		)
	_present(overlay, cards, earned, bonus, points, saved, "Casa", "¡La casa está lista!")


static func garden_results(
	overlay: CompletionOverlay, guests: Array[String], bonus: int, points: int, saved: bool
) -> void:
	var cards: Array[Dictionary] = []
	for guest: String in guests:
		cards.append(
			{
				"maya": guest,
				"spanish": Shelf.translation(guest),
				"sprite": GameManager.get_visual_texture(guest)
			}
		)
	_present(overlay, cards, 0, bonus, points, saved, "Tianguis", "¡El jardín floreció!")


static func order_results(
	activity: String,
	overlay: CompletionOverlay,
	orders: Array[ExerciseEntry],
	earned: int,
	bonus: int,
	points: int,
	saved: bool
) -> void:
	var cards: Array[Dictionary] = []
	var kitchen: bool = activity == "kitchen"
	for order: ExerciseEntry in orders:
		var word: String = order.food if kitchen else order.noun
		cards.append({"maya": word, "spanish": Shelf.translation(word), "sprite": order.sprite})
	_present(
		overlay,
		cards,
		earned,
		bonus,
		points,
		saved,
		"Cocina" if kitchen else "Taller",
		"¡La mesa está servida!" if kitchen else "¡Objetos a la medida!"
	)


static func _present(
	overlay: CompletionOverlay,
	team: Array[Dictionary],
	earned: int,
	bonus: int,
	points: int,
	saved: bool,
	activity: String,
	title: String
) -> void:
	var center: CenterContainer = CenterContainer.new()
	center.theme = preload("res://themes/kalin_theme.tres")
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame: PanelContainer = _frame(center, "183e38", "f7cf7c")
	var box: VBoxContainer = VBoxContainer.new()
	frame.add_child(box)
	box.add_theme_constant_override("separation", 12)
	_label(box, title, 34, "ffdb83")
	var cards: HBoxContainer = HBoxContainer.new()
	cards.add_theme_constant_override("separation", 14)
	box.add_child(cards)
	for i: int in team.size():
		var card: PanelContainer = _frame(cards, "fff3ce", "fff3ce")
		var column: VBoxContainer = VBoxContainer.new()
		card.add_child(column)
		var scene: TextureRect = TextureRect.new()
		scene.texture = Shelf.FRAMES[i % Shelf.FRAMES.size()]
		scene.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		scene.custom_minimum_size = Vector2(182, 128)
		column.add_child(scene)
		var face: TextureRect = TextureRect.new()
		face.texture = team[i].sprite
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scene.add_child(face)
		face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not AccessibilityManager.reduced_motion:
			var hop: Tween = face.create_tween()
			hop.tween_interval(0.12 * i)
			hop.tween_property(face, "position:y", -12.0, 0.17).set_trans(Tween.TRANS_SINE)
			hop.tween_property(face, "position:y", 0.0, 0.2)
		_label(column, team[i].maya, 26, "124940")
		_label(column, team[i].spanish, 20, "72513b")
	if activity == "Tianguis":
		_label(box, "Tianguis  +%d" % bonus, 22)
	else:
		_label(box, "Palabras  +%d     ·     %s  +%d" % [earned, activity, bonus], 22)
	_label(box, "Saldo · %d puntos mágicos" % points, 28, "ffdb83")
	if not saved:
		_label(box, "Sin guardar · Reintenta al volver", 18)
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	for action: String in [
		"Volver a la aldea", "Otra partida" if activity != "Caminos" else "Otro camino"
	]:
		var button: Button = Button.new()
		button.text = action
		button.custom_minimum_size.y = 54
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 22)
		row.add_child(button)
		if button == row.get_child(0):
			button.pressed.connect(overlay.next_pressed.emit)
			button.grab_focus()
		else:
			button.pressed.connect(overlay.replay_pressed.emit)


static func welcome(
	ui: Control, host: String, points: int, target: Sprite2D, activity: String
) -> void:
	if not AccessibilityManager.reduced_motion:
		var glow: Tween = target.create_tween()
		glow.tween_property(target, "self_modulate", Color(1.6, 1.4, 1.05), 0.25)
		glow.tween_property(target, "self_modulate", target.self_modulate, 0.6)
		if activity in ["house", "kitchen"]:
			var hop: Tween = target.create_tween()
			hop.tween_property(target, "position:y", target.position.y - 12, 0.16)
			hop.tween_property(target, "position:y", target.position.y, 0.2)

	var bubble: PanelContainer = _frame(ui, "183e38", "f7cf7c")
	bubble.name = "Welcome"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bubble.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bubble.offset_top = 86
	var message: String = (
		"¡El santuario vuelve a brillar!" if host.is_empty() else host + " · " + THANKS[host]
	)
	if activity == "house" and not host.is_empty():
		message = host + " · ¡Gracias por amueblar la casa!"
	if activity == "counting":
		message = (
			"¡Gracias por las semillas!"
			if host.is_empty()
			else host + " · ¡Gracias por las semillas!"
		)
	if activity == "workshop":
		message = "¡Hechizos listos!" if host.is_empty() else host + " · ¡Justo a mi medida!"
	if activity == "kitchen":
		message = "¡Gracias por cocinar!" if host.is_empty() else host + " · ¡Qué rico!"
	_label(bubble, message + "    +%d" % points, 22)
	var fade: Tween = bubble.create_tween()
	fade.tween_interval(2.8)
	fade.tween_property(bubble, "modulate:a", 0.0, 0.35)
	fade.tween_callback(bubble.queue_free)
