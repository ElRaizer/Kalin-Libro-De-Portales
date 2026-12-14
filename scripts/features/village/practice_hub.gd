extends VillagePanel
class_name PracticeHub

signal outing_requested(destination: String)
var outings: HBoxContainer
signal family_requested(family: String)
var available: Array[String] = []
var _buttons: Dictionary[String, Button] = {}


func _build_content() -> void:
	heading.text = "★ Sala de retos · Tú eliges"
	close_button.text = "Volver a la aldea"
	add_label(body, "Elige otra actividad para saltar el turno de Mixto.")
	var labels: Dictionary[String, String] = {
		"words": "Palabras · encuentros y peticiones",
		"numbers": "Cantidades · preparar semillas",
		"paths": "Caminos · ayudar a venir",
		"mixed": "Mixto · alternar actividades"
	}
	outings = HBoxContainer.new()
	body.add_child(outings)
	outings.hide()
	for family: String in labels:
		_buttons[family] = add_button(body, labels[family], choose.bind(family))


func open_hub(origin: Control, families: Array[String], next_family: String) -> void:
	available = families.duplicate()
	for family: String in _buttons:
		_buttons[family].disabled = (
			available.is_empty() if family == "mixed" else family not in available
		)
	var family: String = {"words": "palabras", "numbers": "cantidades", "paths": "caminos"}[next_family]
	notice.text = "En mixto toca practicar %s." % family
	if "numbers" not in available:
		notice.text += " Cantidades se abre tras Las piedras que cuentan."
	open_panel(origin)


func choose(family: String) -> void:
	if not visible or (family != "mixed" and family not in available):
		return
	close_panel()
	family_requested.emit(family)


func offer(label: String, destination: String, icon: Texture2D) -> void:
	var button: Button = add_button(
		outings,
		label,
		func() -> void:
			close_panel()
			outing_requested.emit(destination)
	)
	button.icon = icon
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 42)
	outings.show()


func clear_offers() -> void:
	outings.hide()
	for child: Node in outings.get_children():
		outings.remove_child(child)
		child.queue_free()
