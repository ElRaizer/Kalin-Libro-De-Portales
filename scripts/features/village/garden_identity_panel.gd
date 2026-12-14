extends VillagePanel
class_name GardenIdentityPanel

var profile: GardenProfile
var district: String = "patio"
var name_field: LineEdit
var _decorations: Dictionary[String, CheckButton] = {}
var _save: Button
var _adornment_hint: Label


func _build_content() -> void:
	heading.text = "Nombre y adornos"
	name_field = LineEdit.new()
	name_field.max_length = GardenIdentity.MAX_NAME_LENGTH
	name_field.placeholder_text = "Nombre del jardín"
	name_field.accessibility_name = "Nombre del jardín"
	name_field.custom_minimum_size.y = 56
	name_field.add_theme_font_size_override("font_size", 26)
	body.add_child(name_field)
	_adornment_hint = add_label(body, "Completa Un lugar para descansar para abrir los adornos.")
	for id: String in GardenIdentity.DECORATIONS:
		var choice: CheckButton = CheckButton.new()
		choice.text = str(profile.decoration_titles[id])
		choice.custom_minimum_size.y = 56
		choice.add_theme_font_size_override("font_size", 24)
		body.add_child(choice)
		_decorations[id] = choice
	_save = add_button(footer, "Guardar", save_identity)


func open_identity(area: String, origin: Control) -> void:
	if visible or get_tree().paused:
		return
	district = area
	var session: GameSession = GameManager.session
	var entry: Dictionary = GardenIdentity.entry_for(
		session.garden_identity, area, session.rest_corner.complete
	)
	name_field.text = entry.name
	_adornment_hint.visible = not session.rest_corner.complete
	for id: String in _decorations:
		_decorations[id].disabled = not session.rest_corner.complete
		_decorations[id].set_pressed_no_signal(id in entry.decorations)
	notice.text = ""
	if open_panel(origin):
		name_field.grab_focus()


func save_identity() -> void:
	var decorations: Array[String] = []
	for id: String in _decorations:
		if _decorations[id].button_pressed:
			decorations.append(id)
	if GameManager.set_garden_identity(district, name_field.text.strip_edges(), decorations):
		notice.text = "✓ Jardín guardado"
		changed.emit()
	else:
		notice.text = "No se pudo guardar. Inténtalo de nuevo."
