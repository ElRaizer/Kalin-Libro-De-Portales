extends SpeciesActionRig
class_name AnimalPortrait

## El botón conserva su icono, nombre y área de entrada. Solo se anima el dibujo.
const ICON_STATES: Array[String] = [
	"icon_normal_color",
	"icon_disabled_color",
	"icon_hover_color",
	"icon_pressed_color",
	"icon_focus_color",
	"icon_hover_pressed_color"
]
var button: Button
var picture: TextureRect
var tint: Color
var period: float
var original: Texture2D
var clock: float
var greeting: float = 0.0


func attach(control: Button, word: String) -> void:
	button = control
	original = button.icon
	button.add_child(self)
	_prepare(word)

	hide()
	button.resized.connect(_fit)
	_fit()


func _prepare(word: String) -> void:
	configure(word, false)
	if word in ["Peek'", "Miis"]:
		head.position.y -= 4.0
	period = 6.2 + float(word.hash() % 23) / 10.0
	clock = float(word.hash() % 97) / 97.0 * period


func _draw() -> void:
	if animal in ["Kay", "Ch'íich'"]:
		return
	var radius: float = 35.0
	match animal:
		"Áak":
			radius = 40.0
		"Peek'", "Báalam", "K'éek'en":
			radius = 38.0
		"Miis":
			radius = 36.0
		"Kuuts":
			radius = 34.0
	draw_set_transform(Vector2(60, 113 if animal == "Áak" else 115), 0, Vector2(radius, 7))
	draw_circle(Vector2.ZERO, 1, Color(0, 0, 0, 0.2))


static func present(control: TextureRect, word: String) -> void:
	for child: Node in control.get_children():
		if child is AnimalPortrait:
			child.use_drawing(false)
			control.remove_child(child)
			child.queue_free()
	if word == "Kay" or word in CODES:
		decorate(control, word).greet()


static func decorate(control: TextureRect, word: String) -> AnimalPortrait:
	var portrait: AnimalPortrait = AnimalPortrait.new()
	portrait.picture = control
	portrait.original = control.texture
	portrait.tint = control.self_modulate
	control.add_child(portrait)
	portrait._prepare(word)
	portrait.hide()
	control.resized.connect(portrait._fit)
	portrait._fit()
	return portrait


func _process(delta: float) -> void:
	if not picture or not picture.is_visible_in_tree():
		return
	if get_node("/root/AccessibilityManager").reduced_motion:
		use_drawing(false)
	else:
		advance(delta)


func _fit() -> void:
	if picture:
		var side: float = minf(picture.size.x, picture.size.y)
		scale = Vector2.ONE * side / 120.0
		position = (picture.size - Vector2.ONE * side) * 0.5
		return
	var width: float = minf(
		button.get_theme_constant("icon_max_width"), minf(button.size.x, button.size.y)
	)
	scale = Vector2.ONE * width / 120.0
	position = Vector2((button.size.x - width) * 0.5, 0)


func use_drawing(active: bool) -> void:
	if visible == active:
		return
	visible = active
	if picture:
		picture.self_modulate = Color.TRANSPARENT if active else tint
		return
	for key: String in ICON_STATES:
		if active:
			button.add_theme_color_override(key, Color.TRANSPARENT)
		else:
			button.remove_theme_color_override(key)


func greet() -> void:
	greeting = 1.1


func advance(delta: float) -> void:
	clock = fmod(clock + delta, period * 100.0)
	greeting = maxf(0.0, greeting - delta)
	var wave: float = sin(clock * 1.55)
	var nod: float = pow(sin(PI * minf(fmod(clock, period) / 2.1, 1.0)), 2)
	var accent: float = sin(greeting * PI / 1.1)
	# Estos tres retratos ya tienen los ojos cerrados en su gesto de alegría.
	var smile: bool = animal in ["Peek'", "Miis", "Áak"]
	var current: Texture2D = picture.texture if picture else button.icon
	use_drawing(current == original and (not smile or nod > 0.33 or accent > 0.01))
	if not visible:
		return
	if animal == "Kay":
		tail.rotation = sin(clock * 3.1) * (0.24 + accent * 0.25)
		fins.rotation = sin(clock * 4.2) * 0.25
		rotation = 0.07 * wave
		return
	upper.scale.y = 1.0 + wave * 0.025
	head.rotation = accent * sin(clock * 12.0) * 0.16
	match animal:
		"Peek'":
			head.rotation += nod * 0.24
		"Miis":
			head.rotation -= nod * 0.14
			upper.scale.y -= nod * 0.06
		"Áak":
			head.position.y = -26.0 + nod * 5.0
		"Kaax":
			head.rotation -= nod * (0.32 + 0.25 * sin(clock * 8))
		"Kéej":
			head.rotation += 0.15 * wave
			upper.scale.y += nod * 0.05
		"K'éek'en":
			head.position.y = -26.0 + nod * (4.0 + sin(clock * 10))
		"Ma'ax":
			var end: Vector2 = Vector2(95 + 7 * nod * sin(clock * 6), 75 - 30 * maxf(nod, accent))
			hand.points = PackedVector2Array([Vector2(84, 73), Vector2(92, 77), end])
			palm.position = end
		"Kuuts":
			upper.rotation = wave * 0.065
			head.rotation -= nod * 0.18
		"Báalam":
			head.rotation += sin(clock * 0.86) * 0.1
			head.position.x = wave * 2.5
		"T'u'ul":
			head.rotation += nod * sin(clock * 9) * 0.12
			upper.scale.y -= nod * 0.055
		"Ch'íich'":
			head.rotation -= 0.18 * nod * sin(clock * 4.2)
			upper.rotation = 0.06 * wave
