extends Node2D

signal finished

var _phase: float
var _direction: int
var _flip: Tween


func _ready() -> void:
	z_index = 2
	hide()


func cancel() -> void:
	if _flip:
		_flip.kill()
	hide()


func play(area: Rect2, direction: int, duration: float) -> void:
	cancel()
	if direction == 0 or get_node("/root/AccessibilityManager").reduced_motion:
		return
	scale = area.size / Vector2(1016, 504)
	position = area.position - Vector2(128, 99) * scale
	_fold(0.0, direction)
	show()
	_flip = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_flip.tween_method(_fold.bind(direction), 0.0, 1.0, duration)
	_flip.tween_callback(hide)
	_flip.tween_callback(finished.emit)


func _fold(t: float, direction: int) -> void:
	_phase = t
	_direction = direction
	queue_redraw()


# El borde libre se curva y levanta antes que el papel junto al lomo.
func _draw() -> void:
	var bend: float = sin(PI * _phase)
	var reach: float = 508.0 * cos(PI * _phase) * _direction
	if absf(reach) < 1.0 or bend < 0.001:
		return
	var opacity: float = smoothstep(0, 0.24, bend)
	var top: Vector2 = Vector2(636, 99)
	var bottom: Vector2 = Vector2(636, 603)
	for strip: int in range(1, 33):
		var u: float = strip / 32.0
		var curl: float = sin(PI * u)
		var x: float = 636 + reach * u
		var lift: float = bend * (34 * u + 26 * curl)
		var upper: Vector2 = Vector2(x, 99 - lift)
		var lower: Vector2 = Vector2(x, 603 - lift + 18 * bend * curl)
		var shade: float = bend * (0.44 * (1 - u) + 0.16 * sin(TAU * u))
		var paper: Color = Color("#fff6d9").lerp(Color("#bb8544"), shade)
		paper.a = opacity
		draw_colored_polygon(PackedVector2Array([top, upper, lower, bottom]), paper)
		top = upper
		bottom = lower
	draw_line(top, bottom, Color(0.55, 0.34, 0.13, opacity * 0.55), 2, true)
