extends Control

## Solo recibe el borrador del jugador. No conoce la petición ni evalúa intentos.
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const PLATE: Texture2D = preload("res://Arte/ilustraciones/objeto_lak.svg")
var comparison: Panel
var original: MeaningIllustration
var trial: MeaningIllustration
var reset: Button
var arrow: Label
var feedback: Label
var inset: float


func setup(message: Label, undo: Callable) -> void:
	feedback = message
	inset = feedback.offset_left
	message.get_parent().add_child(self)
	position = Vector2(8, 0)
	size = Vector2(178, 64)
	comparison = Panel.new()
	comparison.theme_type_variation = &"KalinFeedbackPanel"
	comparison.position = Vector2(-464, -88)
	comparison.size = Vector2(422, 146)
	comparison.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(comparison)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	original = _illustration(8)
	trial = _illustration(235)
	arrow = Label.new()
	comparison.add_child(arrow)
	arrow.position = Vector2(192, 47)
	arrow.add_theme_font_size_override("font_size", 36)
	arrow.add_theme_color_override("font_color", Color("156353"))
	reset = Button.new()
	add_child(reset)
	reset.position = Vector2(0, 6)
	reset.size = Vector2(172, 52)
	reset.text = "Quitar cualidad"
	reset.tooltip_text = "Quitar la cualidad"
	reset.theme_type_variation = &"KalinPrimaryButton"
	reset.pressed.connect(undo)
	clear()


func _illustration(x: float) -> MeaningIllustration:
	var art: MeaningIllustration = ART.instantiate()
	art.position = Vector2(x, 6)
	art.size = Vector2(178, 134)
	comparison.add_child(art)
	return art


func compare(word: String, quality: String) -> void:
	clear()
	if word.is_empty() or quality.is_empty():
		return
	show()
	feedback.offset_left = position.x + size.x
	original.show_meaning(word)
	var valid: bool = CombinationCatalog.allowed(CombinationCatalog.key(word, quality), false)
	trial.visible = valid
	arrow.text = "→" if valid else "?"
	if valid:
		trial.show_meaning(word, quality)
		var row: Array = CombinationCatalog.row(CombinationCatalog.key(word, quality))
		feedback.text = "Prueba · " + str(row[2])
		if word == "mayak" and quality in ["mejen", "nojoch"]:
			# Dos platos iguales permiten observar qué cambia al ampliar el tablero.
			_plate_test(original)
			var count: int = _plate_test(trial)
			feedback.text = "Caben dos platos" if count == 2 else "Solo cabe un plato"
	else:
		feedback.text = "Prueba otra combinación."


func _plate_test(table: MeaningIllustration) -> int:
	var surface: Rect2 = table.picture_rect()
	var capacity: int = 2 if surface.size.x * 0.75 >= 116.0 else 1
	for i: int in capacity:
		var dish: TextureRect = TextureRect.new()
		dish.texture = PLATE
		dish.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dish.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dish.size = Vector2(74, 42)
		dish.position = Vector2(
			surface.get_center().x + (i - (capacity - 1) * 0.5) * 58 - 37,
			surface.position.y + surface.size.y * 0.35 - 35
		)
		table.add_child(dish)
		dish.add_to_group("trial_plates")
	return capacity


func clear() -> void:
	for table: MeaningIllustration in [original, trial]:
		for node: Node in table.get_children():
			if node.is_in_group("trial_plates"):
				table.remove_child(node)
				node.queue_free()
	hide()
	feedback.offset_left = inset
