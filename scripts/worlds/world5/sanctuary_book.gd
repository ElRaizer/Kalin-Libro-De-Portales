extends Control

const ART = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const NEED = {
	"mejen": "Solo queda un huequito en el altar.",
	"nojoch": "¡Que alcance para todo el grupo!",
	"Jats'uts": "Que sirva de adorno para la fiesta.",
	"chich": "Tiene que resistir mucho peso.",
	"ki'": "¡Que a todos se les haga agua la boca!"
}
var example: MeaningIllustration
var caption: Label
var writing: bool
var opening: Tween
var indirect: bool


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1280, 720)
	example = ART.instantiate()
	add_child(example)
	example.position = Vector2(65, 218)
	example.size = Vector2(239, 220)
	caption = Label.new()
	add_child(caption)
	caption.position = Vector2(49, 455)
	caption.size = Vector2(270, 110)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 23)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func present(task: ExerciseEntry, page: int, animate: bool) -> void:
	writing = page < 4
	indirect = task.section in ["CUALIDADES", "PETICIONES"]
	var pair: Array[String] = PortalReplay.meaning(task.correct)
	var word: String = (
		pair[0] if writing else ("Kaax" if task.section == "AGRADECIMIENTO" else "Peek'")
	)
	example.show_meaning(word, "")
	caption.text = "Libro de Kalin" if writing else word
	caption.add_theme_color_override("font_color", Color("714527") if writing else Color("fff4cd"))
	show()
	queue_redraw()
	if opening:
		opening.kill()
	scale = Vector2.ONE
	modulate.a = 1.0
	if animate and not AccessibilityManager.reduced_motion:
		pivot_offset = Vector2(355, 450)
		opening = create_tween().set_parallel()
		(
			opening
			. tween_property(self, "scale", Vector2.ONE, 0.36)
			. from(Vector2(0.86, 0.94))
			. set_trans(Tween.TRANS_QUAD)
			. set_ease(Tween.EASE_OUT)
		)
		opening.tween_property(self, "modulate:a", 1.0, 0.25).from(0.0)


func situation(task: ExerciseEntry) -> String:
	var pair: Array[String] = PortalReplay.meaning(task.correct)
	if pair[0] == "ja'":
		return "Tengo sed. ¿Qué puedo pedir para beber?"
	if NEED.has(pair[1]):
		return NEED[pair[1]]
	return "Pide lo que ves para compartirlo en el altar."


func _box(rect: Rect2, ink: Color, radius: int) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = ink
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)


func _draw() -> void:
	draw_rect(Rect2(0, 76, 1280, 644), Color(0.04, 0.07, 0.21, 0.48))
	if writing:
		_box(Rect2(13, 81, 1254, 560), Color("175652"), 27)
		_box(Rect2(22, 87, 1236, 547), Color("b88350"), 22)
		_box(Rect2(28, 90, 317, 533), Color("ffedc0"), 18)
		_box(Rect2(352, 90, 900, 533), Color("fff7e1"), 18)
		draw_line(Vector2(346, 108), Vector2(346, 608), Color("623d31"), 6)
		for y: int in [155, 252, 350, 448, 545]:
			draw_line(Vector2(331, y), Vector2(360, y), Color("955a30"), 8)
			draw_line(Vector2(331, y - 2), Vector2(360, y - 2), Color("ffda72"), 3)
		for y: int in [152, 559]:
			draw_line(Vector2(67, y), Vector2(301, y), Color("c89c5e"), 2)
			draw_circle(Vector2(184, y), 11, Color("c89c5e"))
			draw_circle(Vector2(184, y), 6, Color("187c72"))
		draw_circle(Vector2(184, 327), 122, Color("f9dca2"))
		draw_arc(Vector2(184, 327), 130, 0, TAU, 72, Color("cb944c"), 3, true)
	else:
		_box(Rect2(49, 440, 269, 117), Color("153b49"), 27)
		draw_colored_polygon(
			PackedVector2Array([Vector2(381, 196), Vector2(304, 267), Vector2(397, 248)]),
			Color("fff7e1")
		)
