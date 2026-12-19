extends Panel

## El ancho útil del tablero se compara con el diámetro de dos platos iguales.
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const PLATE: Texture2D = preload("res://Arte/ilustraciones/objeto_lak.svg")
const DIAMETER: float = 104.0
var table: MeaningIllustration
var first: TextureRect
var second: TextureRect
var place: Button
var quality: String = ""
var fits: bool = false
var placed: bool = false
var dragging: bool = false
const TRAY: Vector2 = Vector2(520, 36)


func setup(container: GridContainer) -> void:
	name = "TableTrial"
	theme = container.theme
	theme_type_variation = &"KalinFeedbackPanel"
	position = Vector2(440, 250)
	size = Vector2(780, 248)
	container.get_parent().add_child(self)
	table = ART.instantiate()
	table.size = Vector2(312, 230)
	table.position = Vector2(46, 10)
	add_child(table)
	first = _plate()
	second = _plate()
	second.mouse_filter = Control.MOUSE_FILTER_STOP
	second.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	second.tooltip_text = "Toca el plato o arrástralo a la mesa"
	second.gui_input.connect(_move_plate)
	place = Button.new()
	place.theme_type_variation = &"KalinPrimaryButton"
	place.position = Vector2(455, 145)
	place.size = Vector2(265, 68)
	place.text = "Poner el plato"
	add_child(place)
	preview("")


func _plate() -> TextureRect:
	var plate: TextureRect = TextureRect.new()
	plate.texture = PLATE
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.size = Vector2(136, 80)
	add_child(plate)
	return plate


func preview(word: String) -> void:
	quality = word
	table.show_meaning("mayak", word if word != "" else "mejen")
	var rect: Rect2 = table.picture_rect()
	fits = rect.size.x * 0.75 >= DIAMETER * 2.0
	first.position = (
		table.position
		+ Vector2(
			rect.get_center().x - first.size.x / 2.0 - (DIAMETER / 2.0 if fits else 0.0),
			rect.position.y + rect.size.y * 0.35 - 66
		)
	)
	second.position = TRAY
	place.text = "Poner el plato"
	place.disabled = false


func _move_plate(event: InputEvent) -> void:
	if placed or get_tree().paused:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		second.accept_event()
		if event.pressed:
			dragging = true
		elif dragging:
			dragging = false
			var point: Vector2 = second.position + event.position
			if table.get_rect().has_point(point) or Rect2(TRAY, second.size).has_point(point):
				place.pressed.emit()
			if not placed:
				second.position = TRAY
	elif dragging and event is InputEventMouseMotion:
		second.position = (second.position + event.position - second.size * 0.5).clamp(
			Vector2.ZERO, size - second.size
		)


func serve(animate: bool) -> void:
	placed = true
	dragging = false
	second.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.text = "¡Listo!"
	place.disabled = true
	var destination: Vector2 = first.position + Vector2.RIGHT * DIAMETER
	if animate and not AccessibilityManager.reduced_motion:
		var motion: Tween = create_tween().set_parallel(true)
		motion.tween_property(second, "position:x", destination.x, 0.36).set_trans(Tween.TRANS_SINE)
		motion.tween_property(second, "position:y", destination.y - 25, 0.18).set_trans(
			Tween.TRANS_SINE
		)
		motion.chain().tween_property(second, "position:y", destination.y, 0.12)
	else:
		second.position = destination
