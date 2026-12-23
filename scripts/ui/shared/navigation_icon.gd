extends Node2D
class_name NavigationIcon

enum Action { MENU, HELP, BOOK, BACK }
const PAPER = Color("fff3cf")
const GOLD = Color("ffd26d")
const INK = Color("155955")
var action: Action


func attach(button: Button, kind: Action) -> void:
	name = "NavigationIcon"
	set_action(button, kind)
	button.text = ""
	button.add_child(self)
	button.resized.connect(_fit.bind(button))
	_fit(button)


func set_action(button: Button, kind: Action) -> void:
	action = kind
	button.accessibility_name = ["Menú principal", "Ayuda", "Libro de hechizos", "Volver"][kind]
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
		Action.BACK:
			draw_polyline(
				PackedVector2Array([Vector2(-2, -10), Vector2(-12, 0), Vector2(-2, 10)]),
				PAPER,
				3.5,
				true
			)
			draw_line(Vector2(-12, 0), Vector2(13, 0), PAPER, 3.5, true)
