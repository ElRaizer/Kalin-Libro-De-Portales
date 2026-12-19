extends Control

## Pruebas reversibles. Solo se usa la propuesta del jugador, nunca la solución.
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const TREE: Texture2D = preload("res://Arte/aldea/flora/lime_tree.svg")
const PUMPKIN: Texture2D = preload("res://Arte/aldea/uso/calabaza.svg")
const CHAIR: String = "k'áanche'"
const HAMMOCK: String = "k'áan"
var action: Button
var prop: MeaningIllustration
var left: TextureRect
var right: TextureRect
var weight: TextureRect
var feedback: Label
var motion: Tween
var fits: bool = false
var close_trees: bool = true
var loaded: bool = false
var word: String
var quality: String


func setup(comparison: Panel, message: Label) -> void:
	feedback = message
	comparison.add_child(self)
	clip_contents = true
	z_index = 3
	position = Vector2(4, 4)
	size = comparison.size - Vector2(8, 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background: ColorRect = ColorRect.new()
	background.color = Color("fff7e6")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.size = size
	add_child(background)
	left = _picture(TREE, Vector2(106, 129))
	right = _picture(TREE, Vector2(106, 129))
	prop = ART.instantiate()
	prop.size = Vector2(180, 130)
	add_child(prop)
	weight = _picture(PUMPKIN, Vector2(78, 58))
	weight.z_index = 3
	action = Button.new()
	action.theme_type_variation = &"KalinPrimaryButton"
	action.size = Vector2(162, 58)
	action.position = Vector2(232, 3)
	comparison.get_parent().add_child(action)
	action.pressed.connect(_test)
	clear()


func _picture(texture: Texture2D, extent: Vector2) -> TextureRect:
	var art: TextureRect = TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.size = extent
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	return art


func clear() -> void:
	if motion:
		motion.kill()
	hide()
	action.hide()
	loaded = false
	close_trees = true
	fits = false


func offer(noun: String, modifier: String) -> void:
	var repeat_test: bool = visible and word == noun
	var spacing: bool = close_trees
	var had_weight: bool = loaded
	clear()
	if (
		noun not in [CHAIR, HAMMOCK]
		or (noun == HAMMOCK and modifier not in ["mejen", "nojoch"])
		or not CombinationCatalog.allowed(CombinationCatalog.key(noun, modifier), false)
	):
		return
	word = noun
	quality = modifier
	prop.show_meaning(word, quality)
	action.show()
	action.text = "Probar peso" if noun == CHAIR else "Colgar"
	feedback.offset_left = 412
	if repeat_test:
		close_trees = spacing
		if word == CHAIR:
			loaded = not had_weight
		_test()


func _test() -> void:
	if not action.is_visible_in_tree():
		return
	if motion:
		motion.kill()
	prop.rotation = 0
	prop.position = Vector2(117, 4)
	left.visible = word == HAMMOCK
	right.visible = left.visible
	weight.visible = word == CHAIR
	if word == CHAIR:
		_load_chair()
	else:
		if visible:
			close_trees = not close_trees
		_hang()
	show()


func _load_chair() -> void:
	loaded = not loaded
	action.text = "Quitar peso" if loaded else "Probar peso"
	weight.visible = loaded
	fits = quality == "chich"
	var rect: Rect2 = prop.picture_rect()
	var seat: Vector2 = prop.position + rect.position + rect.size * Vector2(0.5, 0.56)
	weight.position = seat - Vector2(39, 49)
	prop.pivot_offset = Vector2(rect.get_center().x, rect.end.y - 10)
	if not loaded:
		feedback.text = "Silla sin peso"
		return
	feedback.text = "¡Se mantiene firme!" if fits else "La silla se tambalea"
	if AccessibilityManager.reduced_motion:
		prop.rotation = 0.0 if fits else -0.09
		return
	motion = create_tween()
	(
		motion
		. tween_property(weight, "position:y", weight.position.y, 0.28)
		. from(-50.0)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	if not fits:
		for angle: float in [-0.12, 0.1, -0.065, 0.04, 0.0]:
			motion.tween_property(prop, "rotation", angle, 0.12)
			motion.parallel().tween_property(weight, "position:x", seat.x - 39 + angle * 75, 0.12)


func _hang() -> void:
	action.text = "Separar" if close_trees else "Acercar"
	var gap: float = 100.0 if close_trees else 132.0
	var span: float = prop.picture_rect().size.x * 0.8
	fits = absf(gap - span) < 7.0
	left.position = Vector2(207 - gap * 0.5 - 53, 2)
	right.position = Vector2(207 + gap * 0.5 - 53, 2)
	feedback.text = "¡Encaja!" if fits else ("Sobra tela" if span > gap else "No alcanza")
	if not fits:
		prop.position.y += 14
	if not AccessibilityManager.reduced_motion:
		motion = create_tween()
		motion.tween_property(prop, "position:y", prop.position.y, 0.35).from(60.0).set_trans(
			Tween.TRANS_SINE
		)
