extends Control

signal hint_requested
const SEED = preload("res://Arte/numeros/pieza_cacao.svg")
const BAR = preload("res://Arte/numeros/pieza_barra.svg")
const SHELL = preload("res://Arte/numeros/pieza_concha.svg")
const TITLES = ["Forma el número", "Lee la tablilla", "Completa la canasta"]
const NOTES = [
	"Una barra vale 5. Añade dos puntos para formar 7.",
	"Un punto arriba vale 20. La concha abajo vale cero.",
	"Lee la meta en maya. Añade las semillas que faltan."
]
var page: int
var elapsed: float
var back: Button
var next: Button
var initial_focus: Control


func _ready() -> void:
	position = Vector2(0, 76)
	size = Vector2(1280, 644)
	theme = preload("res://themes/kalin_theme.tres")
	back = _button("Atrás", 180)
	next = _button("Siguiente", 874)
	back.pressed.connect(func(): show_page(page - 1))
	next.pressed.connect(func(): show_page(page + 1))
	_button("Dame una pista", 527).pressed.connect(_hint)
	var leave: Button = _button("Cerrar", 875)
	leave.position.y = 81
	hide()


func _button(title: String, x: int) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.size = Vector2(225, 64)
	button.position = Vector2(x, 500)
	button.theme_type_variation = &"KalinPrimaryButton"
	button.add_theme_font_size_override("font_size", 23)
	add_child(button)
	if title == "Cerrar":
		button.pressed.connect(dismiss)
	return button


func _hint() -> void:
	dismiss()
	hint_requested.emit()


func dismiss() -> void:
	hide()
	if is_instance_valid(initial_focus) and initial_focus.is_visible_in_tree():
		initial_focus.grab_focus()


func show_page(index: int) -> void:
	if index >= 3:
		dismiss()
		return
	if not visible:
		initial_focus = get_viewport().gui_get_focus_owner()
	page = clampi(index, 0, 2)
	elapsed = 0
	show()
	back.disabled = page == 0
	next.text = "Practicar" if page == 2 else "Siguiente"
	next.grab_focus()
	queue_redraw()


func _process(delta: float) -> void:
	if visible and not AccessibilityManager.reduced_motion:
		elapsed = fmod(elapsed + delta, 3.0)
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.16, 0.13, 0.78))
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("fff4da")
	style.set_corner_radius_all(30)
	draw_style_box(style, Rect2(139, 54, 1002, 539))
	var ink: Color = Color("155c4c")
	var font: Font = get_theme_default_font()
	draw_string(
		font,
		Vector2(182, 127),
		"%d / 3    %s" % [page + 1, TITLES[page]],
		HORIZONTAL_ALIGNMENT_LEFT,
		680,
		35,
		ink
	)
	draw_string(font, Vector2(160, 445), NOTES[page], HORIZONTAL_ALIGNMENT_CENTER, 960, 29, ink)
	var t: float = 1.0 if AccessibilityManager.reduced_motion else smoothstep(0.0, 1.8, elapsed)
	if page == 0:
		draw_string(font, Vector2(356, 320), "7", HORIZONTAL_ALIGNMENT_CENTER, 130, 116, ink)
		draw_texture_rect(BAR, Rect2(625, 292, 247, 42), false)
		for i: int in 2:
			draw_texture_rect(SEED, Rect2(672 + i * 83, 154 + 72 * t, 70, 56), false)
	elif page == 1:
		draw_line(Vector2(325, 270), Vector2(602, 270), ink, 4)
		draw_texture_rect(SEED, Rect2(430, 190, 70, 56), false)
		draw_texture_rect(SHELL, Rect2(402, 288, 126, 85), false)
		for i: int in 20:
			draw_texture_rect(
				SEED,
				Rect2(
					Vector2(447, 195).lerp(
						Vector2(687 + i % 5 * 48, 183 + floorf(i / 5.0) * 48), t
					),
					Vector2(44, 36)
				),
				false
			)
	else:
		for i: int in 12:
			var pos: Vector2 = Vector2(429 + i % 6 * 72, 212 + floorf(i / 6.0) * 68)
			if i >= 7:
				pos += Vector2(133, -121) * (1 - t)
			draw_texture_rect(SEED, Rect2(pos, Vector2(63, 47)), false)
