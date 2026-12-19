extends Control

## Solo recibe el borrador del jugador. No conoce la petición ni evalúa intentos.
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const PLATE: Texture2D = preload("res://Arte/ilustraciones/objeto_lak.svg")
const FRUIT: Texture2D = preload("res://Arte/aldea/uso/fruta.svg")
const FLOWER: Texture2D = preload("res://Arte/aldea/flora/bloom_03.svg")
const SQUASH: Texture2D = preload("res://Arte/aldea/uso/calabaza.svg")
const HARVEST: Dictionary = {
	"ja'": preload("res://Arte/exploracion/prop_cantaro_jaa.svg"),
	"ja'as": preload("res://Arte/exploracion/prop_platano_jaas.svg"),
	"ich": preload("res://Arte/exploracion/prop_canasta_fruta.svg"),
	"K'úum": preload("res://Arte/exploracion/prop_calabaza_kuum.svg")
}
var prepare: Button
var plating_motion: Tween
var plated: bool = false
var motion: Tween
var pieces: Array[TextureRect] = []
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


func enable_kitchen() -> void:
	prepare = Button.new()
	prepare.theme_type_variation = &"KalinPrimaryButton"
	prepare.position = Vector2(230, 4)
	prepare.size = Vector2(166, 56)
	add_child(prepare)
	prepare.pressed.connect(_plate_food)
	prepare.hide()


func from_field(word: String) -> void:
	if word not in HARVEST:
		return
	clear()
	show()
	reset.hide()
	original.hide()
	arrow.text = "→"
	trial.show()
	trial.show_meaning(word)
	var source: TextureRect = TextureRect.new()
	source.texture = HARVEST[word]
	source.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	source.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	source.mouse_filter = Control.MOUSE_FILTER_IGNORE
	source.position = Vector2(12, 8)
	source.size = Vector2(168, 128)
	comparison.add_child(source)
	pieces.append(source)
	if not AccessibilityManager.reduced_motion:
		trial.celebrate()


func _plate_food() -> void:
	if not prepare.is_visible_in_tree():
		return
	var word: String = trial.word
	var quality: String = trial.quality
	if plated:
		compare(word, quality)
		return
	plated = true
	prepare.text = "Retirar"
	original.hide()
	arrow.hide()
	trial.position.x = 122
	trial.world_mat.hide()
	var dish: TextureRect = TextureRect.new()
	dish.texture = PLATE
	dish.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dish.size = Vector2(200, 78)
	dish.position = Vector2(111, 71)
	comparison.add_child(dish)
	comparison.move_child(dish, 0)
	pieces.append(dish)
	trial.position.y = 1
	if not AccessibilityManager.reduced_motion:
		plating_motion = create_tween()
		plating_motion.tween_property(trial, "position:y", 1.0, 0.32).from(-36.0).set_trans(
			Tween.TRANS_SINE
		)
	feedback.text = "¿Listo para servir?"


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
		if prepare:
			prepare.show()
			prepare.text = "Emplatar"
			feedback.offset_left = 414
			feedback.text = str(row[2])
		_react(word, quality)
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
		_drop(dish, i)
	return capacity


func _react(word: String, quality: String) -> void:
	if quality == "Jats'uts":
		for i: int in 2:
			_piece(FLOWER, Vector2(10 + i * 118, 72), Vector2(40, 50), i)
	elif quality == "ki'":
		for i: int in 2:
			_piece(
				trial.catalog.texture_for("fx_aroma"),
				Vector2(51 + i * 40, 5),
				Vector2(36, 42),
				i,
				true
			)
	elif word == "lak":
		var orange: AtlasTexture = AtlasTexture.new()
		orange.atlas = FRUIT
		orange.region = Rect2(36, 31, 86, 124)
		var count: int = 3 if quality == "nojoch" else 1
		for i: int in count:
			_piece(
				orange,
				Vector2(75 + (i - count / 2.0 + 0.5) * 31, 65 if count == 1 else 46),
				Vector2(28, 40),
				i
			)
	elif word == "mayak" and quality == "chich":
		var top: float = trial.picture_rect().position.y + trial.picture_rect().size.y * 0.35
		for i: int in 2:
			_piece(SQUASH, Vector2(26 + i * 60, top - 41), Vector2(66, 50), i)
	elif quality == "chich" and word == "k'áan":
		_piece(SQUASH, Vector2(59, 59), Vector2(60, 46), 0)
	elif word != "mayak":
		trial.celebrate()


func _piece(
	texture: Texture2D, pos: Vector2, extent: Vector2, index: int, rises: bool = false
) -> void:
	var piece: TextureRect = TextureRect.new()
	piece.texture = texture
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.position = pos
	piece.size = extent
	piece.z_index = 2
	trial.add_child(piece)
	_drop(piece, index, rises)


func _drop(piece: TextureRect, index: int, rises: bool = false) -> void:
	pieces.append(piece)
	if AccessibilityManager.reduced_motion:
		return
	if not motion:
		motion = create_tween().set_parallel()
	var dest: float = piece.position.y
	piece.position.y += 30 if rises else -28
	piece.modulate.a = 0
	motion.tween_property(piece, "modulate:a", 1.0, 0.12).set_delay(index * 0.14)
	(
		motion
		. tween_property(piece, "position:y", dest, 0.42)
		. set_delay(index * 0.14)
		. set_trans(Tween.TRANS_SINE)
		. set_ease(Tween.EASE_OUT)
	)


func clear() -> void:
	if motion:
		motion.kill()
		motion = null
	if prepare:
		if plating_motion:
			plating_motion.kill()
		reset.show()
		prepare.hide()
		plated = false
		original.show()
		arrow.show()
		trial.position = Vector2(235, 6)
	if trial.celebration:
		trial.celebration.kill()
	trial.scale = Vector2.ONE
	for piece: TextureRect in pieces:
		piece.get_parent().remove_child(piece)
		piece.queue_free()
	pieces.clear()
	hide()
	feedback.offset_left = inset
