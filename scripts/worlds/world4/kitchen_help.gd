extends Control

const STEPS = [
	["Muévete por la cocina", "Haz clic en un puesto o camina con WASD y pulsa E."],
	["Busca el ingrediente", "Lee el pedido y elige su nombre en maya en la despensa."],
	["Prepara la comida", "¿En trocitos? Corta dos veces. Para mezclar, da dos vueltas."],
	["Elige la cualidad", "Usa los puestos de abajo. Si no piden ninguna, elige Natural."],
	["Emplata", "Lleva la comida al plato. El agua ya viene en su vaso."],
	["Entrega al vecino", "Acércate al mostrador. Puedes corregir el pedido sin prisa."]
]
const HERO = preload("res://Arte/sprites/kalin_normal.svg")
const FRUIT = preload("res://Arte/aldea/uso/fruta.svg")
const GUEST = preload("res://Arte/sprites/animal_peek.svg")
const PLATE = preload("res://Arte/aldea/uso/plato_bonito.svg")
const CUT = preload("res://Arte/backgrounds/tabla_cocina.svg")
const MIX = preload("res://Arte/aldea/uso/comida.svg")
var page: int
var elapsed: float
var previous: Button
var forward: Button


func _ready() -> void:
	size = Vector2(1280, 644)
	previous = _button("Atrás", Vector2(186, 501))
	previous.pressed.connect(func(): navigate(KEY_LEFT))
	forward = _button("Siguiente", Vector2(891, 501))
	forward.pressed.connect(func(): navigate(KEY_RIGHT))
	_button("Cerrar", Vector2(891, 80)).pressed.connect(hide)
	hide()


func _button(title: String, pos: Vector2) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.theme_type_variation = &"KalinPrimaryButton"
	button.size = Vector2(200, 64)
	button.position = pos
	add_child(button)
	return button


func open(start: int = 0) -> void:
	show()
	_page(start)


func navigate(key: int) -> void:
	if key == KEY_ESCAPE:
		hide()
	elif key == KEY_LEFT:
		_page(maxi(0, page - 1))
	elif key in [KEY_RIGHT, KEY_ENTER, KEY_SPACE]:
		if page == STEPS.size() - 1:
			hide()
		else:
			_page(page + 1)


func _page(index: int) -> void:
	page = index
	elapsed = 0
	previous.disabled = page == 0
	forward.text = "¡A cocinar!" if page == STEPS.size() - 1 else "Siguiente"
	queue_redraw()


func _process(delta: float) -> void:
	if visible and not AccessibilityManager.reduced_motion:
		elapsed = fmod(elapsed + delta, 3.0)
		queue_redraw()


func _caption(text: String, center: Vector2, font_size: int) -> void:
	var font: Font = get_theme_default_font()
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(
		font,
		center - Vector2(width / 2, 0),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		Color("174c46")
	)


func _icon(tex: Texture2D, center: Vector2, width: float) -> void:
	var extent: Vector2 = tex.get_size() * (width / tex.get_width())
	draw_texture_rect(tex, Rect2(center - extent / 2, extent), false)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.14, 0.14, 0.83))
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color("fff3d5")
	box.set_corner_radius_all(32)
	draw_style_box(box, Rect2(150, 54, 980, 540))
	_caption(STEPS[page][0], Vector2(578, 124), 37)
	_caption(STEPS[page][1], Vector2(640, 451), 26)
	for i: int in STEPS.size():
		draw_circle(
			Vector2(540 + i * 40, 532),
			12 if i == page else 7,
			Color("167266") if i == page else Color("dcb87b")
		)
	var t: float = 1.0 if AccessibilityManager.reduced_motion else smoothstep(0.0, 1.9, elapsed)
	var lift: float = sin(t * PI)
	match page:
		0:
			_icon(HERO, Vector2(402 + 240 * t, 278 - absf(sin(t * TAU * 2)) * 10), 109)
			_icon(FRUIT, Vector2(845, 290), 160)
			_caption("[ E ]", Vector2(843, 224), 34)
		1:
			_icon(FRUIT, Vector2(640, 251), 194 + lift * 28)
			_caption("ich", Vector2(640, 374), 36)
		2:
			_icon(CUT, Vector2(467, 280), 230)
			_icon(MIX, Vector2(816, 280), 220)
			var pos: Vector2 = Vector2(440 + float(t >= 0.5) * 55, 210 + fmod(t * 2.0, 1.0) * 132)
			draw_line(Vector2(pos.x, 202), Vector2(pos.x, 344), Color("157063"), 5)
			draw_circle(pos, 14, Color("ffda68"))
			draw_arc(Vector2(816, 277), 72, 0, TAU, 64, Color("157063"), 5, true)
			draw_circle(
				Vector2(816, 277) + Vector2.from_angle(t * TAU * 2 - PI / 2) * 72,
				14,
				Color("ffda68")
			)
		3:
			_icon(FRUIT, Vector2(475, 261), 116)
			_icon(FRUIT, Vector2(802, 251), 202 + lift * 24)
			_caption("mejen", Vector2(475, 377), 30)
			_caption("nojoch", Vector2(802, 377), 30)
		4:
			_icon(PLATE, Vector2(683, 318), 284 + 20 * lift)
			_icon(FRUIT, Vector2(401 + 282 * t, 224 + 50 * t - 60 * lift), 161)
		5:
			_icon(GUEST, Vector2(833, 267), 187)
			_icon(HERO, Vector2(411 + 176 * t, 284), 110)
			_icon(PLATE, Vector2(509 + 204 * t, 330 - 16 * lift), 169)
			_icon(FRUIT, Vector2(509 + 204 * t, 309 - 16 * lift), 100)
