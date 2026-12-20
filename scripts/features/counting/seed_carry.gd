extends Control

## Una sola transición cancelable. El número ya está guardado durante el vuelo.
const GRAIN = preload("res://Arte/numeros/pieza_cacao.svg")
var rise: Tween
var arrival: Control
var origin: Vector2
var destination: Vector2
var fraction: float:
	set(value):
		fraction = value
		queue_redraw()


func settle() -> void:
	if rise:
		rise.kill()
	if is_instance_valid(arrival):
		arrival.self_modulate.a = 1.0
	arrival = null
	hide()


func group(source: Control, goal: Control) -> void:
	settle()
	if AccessibilityManager.reduced_motion:
		return
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	origin = source.get_global_rect().get_center() - global_position
	destination = goal.get_global_rect().get_center() - global_position
	arrival = goal
	arrival.self_modulate.a = 0
	show()
	fraction = 0
	rise = create_tween()
	rise.tween_property(self, "fraction", 1.0, 0.68).set_trans(Tween.TRANS_SINE).set_ease(
		Tween.EASE_IN_OUT
	)
	rise.tween_property(goal, "self_modulate:a", 1.0, 0.12)
	rise.tween_callback(hide)


func _draw() -> void:
	for i: int in 20:
		var start: Vector2 = origin + Vector2((i % 5 - 2) * 23, (floorf(i / 5.0) - 1.5) * 17)
		var pos: Vector2 = start.lerp(destination, fraction)
		pos.y -= sin(fraction * PI) * 31
		var extent: Vector2 = Vector2(21, 16).lerp(Vector2(48, 34), fraction)
		draw_texture_rect(GRAIN, Rect2(pos - extent / 2, extent), false)
