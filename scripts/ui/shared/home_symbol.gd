extends RefCounted


## La misma casa que anticipa el portal inicia el trazo del epílogo.
static func paint(
	canvas: CanvasItem, center: Vector2, scale_factor: float, opacity: float = 1.0
) -> void:
	canvas.draw_set_transform(center, 0, Vector2.ONE * scale_factor)
	canvas.draw_rect(Rect2(-53, -17, 106, 85), Color(Color("e3a85c"), opacity))
	canvas.draw_colored_polygon(
		PackedVector2Array([Vector2(-69, -14), Vector2(0, -68), Vector2(69, -14)]),
		Color(Color("b85b44"), opacity)
	)
	canvas.draw_rect(Rect2(-30, 12, 32, 56), Color(Color("1c5956"), opacity))
	canvas.draw_circle(Vector2(29, 14), 14, Color(Color("fff2bd"), opacity))
	canvas.draw_set_transform(Vector2.ZERO)
