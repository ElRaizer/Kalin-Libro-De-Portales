extends Node2D
class_name PageLights

enum Place { MAP, BOOK, VICTORY }
var place: Place
var elapsed: float = 0.0
var surface: Control
var quiet: bool = false


func attach(target: Control, location: Place) -> void:
	name = "PageLights"
	surface = target
	place = location
	if location == Place.BOOK:
		process_mode = Node.PROCESS_MODE_ALWAYS
	target.add_child(self)
	visibility_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	set_process(is_visible_in_tree())
	if is_visible_in_tree():
		elapsed = 0.0
		quiet = get_node("/root/AccessibilityManager").reduced_motion
		queue_redraw()


func _process(delta: float) -> void:
	var reduced: bool = get_node("/root/AccessibilityManager").reduced_motion
	if quiet != reduced:
		quiet = reduced
		queue_redraw()
	if not quiet:
		elapsed += delta
		queue_redraw()


func _draw() -> void:
	if quiet or not surface:
		return
	var bounds: Vector2 = surface.size
	for i: int in range(8):
		var phase: float = fmod(elapsed * (0.11 + i * 0.006) + i * 0.38197, 1.0)
		var strength: float = sin(phase * PI)
		var inset: float = 11.0 if place == Place.BOOK else 19.0
		var x: float = inset + 4.0 * sin(phase * TAU + i)
		var point: Vector2 = Vector2(x if i % 2 == 0 else bounds.x - x, bounds.y * (1.0 - phase))
		if place == Place.MAP:
			point = Vector2(bounds.x * (i + 0.5) / 8.0 + x, bounds.y * (0.7 - phase * 0.65))
		var ink: Color = Color("fff1a5") if place == Place.MAP else Color("ce872b")
		var radius: float = strength * (5.0 if place == Place.VICTORY else 3.0)
		draw_circle(point, radius * 1.9, Color(ink, 0.14 * strength))
		draw_circle(point, radius * 0.55, Color(ink, 0.95 * strength))
		if place != Place.MAP:
			for axis: Vector2 in [Vector2.UP, Vector2.RIGHT]:
				draw_line(
					point - axis * radius, point + axis * radius, Color(ink, strength), 1.4, true
				)
