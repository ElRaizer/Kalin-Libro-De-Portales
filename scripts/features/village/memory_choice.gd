extends Control
class_name MemoryChoice

signal selected(memory: Dictionary)
signal confirmed
var _options: Array[Dictionary] = []


func _ready() -> void:
	$Panel/Confirm.pressed.connect(func(): confirmed.emit())


func open_choice(options: Array[Dictionary], current: Dictionary) -> void:
	_options = options
	var initial: int = 0
	for index: int in options.size():
		var animal: String = options[index].animal
		var button: Button = Button.new()
		button.theme_type_variation = &"KalinSecondaryButton"
		button.toggle_mode = true
		button.icon = GameManager.get_visual_texture(animal)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.text = animal
		button.add_theme_font_size_override("font_size", 23)
		button.position = Vector2(
			(30 if index < 6 else 872) + 195 * (index % 2), 98 + 183 * floori((index % 6) / 2.0)
		)
		button.size = Vector2(178, 165)
		$Panel/Options.add_child(button)
		button.pressed.connect(choose.bind(index))
		if current.get("animal", "") == animal:
			initial = index
			button.button_pressed = true
	$Moment.show_memory(current)
	$Panel/Hint.visible = current.is_empty()
	$Panel/Confirm.disabled = current.is_empty()
	$Panel/Options.get_child(initial).grab_focus()


func choose(index: int) -> void:
	if index not in range(_options.size()):
		return
	for cursor: int in _options.size():
		$Panel/Options.get_child(cursor).set_pressed_no_signal(cursor == index)
	$Moment.show_memory(_options[index])
	$Panel/Confirm.disabled = false
	$Panel/Hint.hide()
	selected.emit(_options[index])
