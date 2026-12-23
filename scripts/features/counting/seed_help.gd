extends "res://scripts/ui/shared/illustrated_guide.gd"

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

const PLANT = preload("res://Arte/numeros/milpa_maiz.svg")
const FRIEND = preload("res://Arte/sprites/animal_peek.svg")


func dismiss() -> void:
	close()


func show_page(index: int) -> void:
	pages.clear()
	for i: int in TITLES.size():
		add_page(str(i), TITLES[i], NOTES[i], ["5 + 2 = 7", "20 + 0 = 20", "7 + 5 = 12"][i])
	add_page(
		"3",
		"En el jardín",
		"Acércate al animal junto a la planta y pulsa E para compartir lo que reuniste.",
		"Flechas   ·   E"
	)
	present(str(index), hint_requested.emit, "Dame una pista")


func draw_example(id: String, t: float) -> void:
	if int(id) == 3:
		draw_texture_rect(FRIEND, Rect2(206, 298, 130, 130), false)
		draw_texture_rect(PLANT, Rect2(367, 338 - 130 * t, 160, 90 + 130 * t), false)
		return
	var ink: Color = INK
	var font: Font = get_theme_default_font()
	draw_set_transform(Vector2(0, 164), 0, Vector2.ONE * 0.59)
	if int(id) == 0:
		draw_string(font, Vector2(356, 320), "7", HORIZONTAL_ALIGNMENT_CENTER, 130, 116, ink)
		draw_texture_rect(BAR, Rect2(625, 292, 247, 42), false)
		for i: int in 2:
			draw_texture_rect(SEED, Rect2(672 + i * 83, 154 + 72 * t, 70, 56), false)
	elif int(id) == 1:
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
	draw_set_transform(Vector2.ZERO)
