extends Node2D
class_name NavigationIcon

enum Action { MENU, HELP, BOOK, BACK, NEXT, CLOSE, CHECK, UNDO, REPLAY }
const PAPER = Color("fff3cf")
const GOLD = Color("ffd26d")
const INK = Color("155955")
var action: Action
var _stroke: Color = PAPER


func attach(button: Button, kind: Action) -> void:
	name = "NavigationIcon"
	set_action(button, kind)
	button.text = ""
	button.add_child(self)
	button.draw.connect(_sync.bind(button))
	button.resized.connect(_fit.bind(button))
	_fit(button)


func _sync(button: Button) -> void:
	self_modulate.a = 0.38 if button.disabled else 1.0
	visible = button.text.is_empty()


func set_action(button: Button, kind: Action, caption: String = "") -> void:
	action = kind
	button.accessibility_name = [
		"Menú principal",
		"Ayuda",
		"Libro de hechizos",
		"Volver",
		"Continuar",
		"Cerrar",
		"Confirmar",
		"Deshacer",
		"Practicar de nuevo"
	][kind]
	if not caption.is_empty():
		button.accessibility_name = caption
	_stroke = INK if button.theme_type_variation == &"KalinPrimaryButton" else PAPER
	if kind != Action.HELP or button.tooltip_text.is_empty():
		button.tooltip_text = button.accessibility_name
	queue_redraw()


func _fit(button: Button) -> void:
	position = button.size * 0.5
	scale = Vector2.ONE * minf(1.25, minf(button.size.x, button.size.y) / 42.0)


func _draw() -> void:
	match action:
		Action.MENU:
			for y: int in [-8, 0, 8]:
				draw_line(Vector2(-13, y), Vector2(13, y), PAPER, 3.6, true)
				draw_circle(Vector2(-13, y), 1.8, PAPER)
				draw_circle(Vector2(13, y), 1.8, PAPER)
		Action.HELP:
			draw_circle(Vector2.ZERO, 14, GOLD)
			draw_arc(Vector2(0, -4), 4.6, PI, TAU + PI / 2, 22, INK, 3.2, true)
			draw_line(Vector2(0, 0), Vector2(0, 4), INK, 3.2, true)
			draw_circle(Vector2(0, 8), 1.9, INK)
		Action.BOOK:
			for side: int in [-1, 1]:
				draw_colored_polygon(
					PackedVector2Array(
						[
							Vector2(0, -8),
							Vector2(6 * side, -11),
							Vector2(16 * side, -11),
							Vector2(16 * side, 10),
							Vector2(6 * side, 10),
							Vector2(0, 13)
						]
					),
					GOLD
				)
				draw_colored_polygon(
					PackedVector2Array(
						[
							Vector2(side, -8),
							Vector2(6 * side, -12),
							Vector2(14 * side, -12),
							Vector2(14 * side, 7),
							Vector2(6 * side, 7),
							Vector2(side, 10)
						]
					),
					PAPER
				)
				for y: int in [-5, 0]:
					draw_line(Vector2(4 * side, y + 1), Vector2(11 * side, y), INK, 1.5, true)
			draw_line(Vector2(0, -8), Vector2(0, 11), INK, 1.5, true)
		Action.BACK, Action.NEXT:
			var side: float = 1.0 if action == Action.NEXT else -1.0
			draw_polyline(
				PackedVector2Array(
					[Vector2(2 * side, -10), Vector2(12 * side, 0), Vector2(2 * side, 10)]
				),
				_stroke,
				3.8,
				true
			)
			draw_line(Vector2(-13 * side, 0), Vector2(12 * side, 0), _stroke, 3.8, true)
		Action.CLOSE:
			for side: int in [-1, 1]:
				draw_line(Vector2(-9, 9 * side), Vector2(9, -9 * side), _stroke, 4, true)
		Action.CHECK:
			draw_polyline(
				PackedVector2Array([Vector2(-12, 0), Vector2(-4, 9), Vector2(13, -10)]),
				_stroke,
				4.5,
				true
			)
		Action.UNDO:
			draw_arc(Vector2(2, 3), 9, -PI / 2, PI / 2, 28, _stroke, 3.5, true)
			draw_line(Vector2(2, -6), Vector2(-12, -6), _stroke, 3.5, true)
			draw_polyline(
				PackedVector2Array([Vector2(-5, -13), Vector2(-12, -6), Vector2(-5, 1)]),
				_stroke,
				3.5,
				true
			)
		Action.REPLAY:
			var end: float = -PI * 0.86
			draw_arc(Vector2.ZERO, 10.5, PI * 0.78, end, 52, _stroke, 3.4, true)
			draw_circle(Vector2.from_angle(PI * 0.78) * 10.5, 1.7, _stroke)
			draw_colored_polygon(
				PackedVector2Array([Vector2(-14, 0), Vector2(-12, -12), Vector2(-3, -4)]), _stroke
			)
