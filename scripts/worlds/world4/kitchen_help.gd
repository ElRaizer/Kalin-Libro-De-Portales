extends "res://scripts/ui/shared/illustrated_guide.gd"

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


func open(start: int = 0) -> void:
	pages.clear()
	for i: int in STEPS.size():
		add_page(
			str(i),
			STEPS[i][0],
			STEPS[i][1],
			[
				"W A S D   ·   E",
				"Despensa",
				"Cortar   ·   Mezclar",
				"Cualidades",
				"Platos",
				"Mostrador"
			][i]
		)
	present(str(start), Callable(), "")


func navigate(key: int) -> void:
	if key == KEY_ESCAPE:
		close()
	elif key == KEY_LEFT:
		turn(-1)
	elif key in [KEY_RIGHT, KEY_ENTER, KEY_SPACE]:
		turn(1)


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


func draw_example(id: String, t: float) -> void:
	draw_set_transform(Vector2(-37, 142), 0, Vector2.ONE * 0.64)
	var lift: float = sin(t * PI)
	match int(id):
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
	draw_set_transform(Vector2.ZERO)
