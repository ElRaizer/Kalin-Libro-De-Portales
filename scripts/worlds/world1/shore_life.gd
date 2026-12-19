extends Node2D

## Las capas lejanas se proyectan a partir de la cámara, sin mover colisiones.
const WIND: Shader = preload("res://Arte/aldea/breeze.gdshader")
const BEACH := Color("f39856")
const DARK := Color("873944")
const PRINT_LIFE := 2.4
@export_range(0.0, 1.0) var depth: float = 0.82
var foliage: ShaderMaterial = ShaderMaterial.new()
var seconds: float = 0.0
var travel: float = 0.0
var retreat: float = 0.0
var marks: Array[Vector3] = []
var last: Vector2
var left: bool = false
var pulse: float = -10.0
var reduced: bool = false
var refresh: float = 0.0
@onready var shore: ExplorationScene = get_parent()
@onready var wind: AudioStreamPlayer2D = $Wind
@onready var birds: AudioStreamPlayer2D = $Birds


func _ready() -> void:
	foliage.shader = WIND
	for item: Node in get_node("../Vegetacion").get_children():
		if (
			item is Sprite2D
			and "/flora/" in item.texture.resource_path
			and "limestone" not in item.texture.resource_path
		):
			item.material = foliage
	for source: AudioStreamPlayer2D in [wind, birds]:
		source.volume_linear = 0
		if AudioServer.get_driver_name() != "Dummy":
			source.play()
	last = get_node("../Kalin").position


func listen_shell() -> void:
	pulse = seconds
	queue_redraw()


func _process(delta: float) -> void:
	var feet: Vector2 = shore.kalin.position
	var calm: bool = get_node("/root/AccessibilityManager").reduced_motion
	var changed: bool = reduced != calm
	reduced = calm
	var gain: float = clampf((600.0 - feet.y) / 230.0, 0.0, 1.0)
	wind.volume_linear = move_toward(wind.volume_linear, 0.04 + gain * 0.15, delta * 0.18)
	birds.volume_linear = move_toward(birds.volume_linear, 0.09 + gain * 0.09, delta * 0.18)
	if reduced:
		if changed:
			_clear_motion()
		last = feet
		return
	seconds += delta
	var offset_x: float = (
		shore.camera.get_screen_center_position().x - get_viewport_rect().size.x * 0.5
	)
	travel = offset_x * depth
	$Leaves.position = Vector2(-travel * 0.15, 0)
	$Leaves.modulate.a = clampf((680.0 - feet.y) / 100.0, 0.28, 1.0)
	foliage.set_shader_parameter("seconds", seconds)
	foliage.set_shader_parameter("strength", 1.0)
	var close: bool = feet.distance_to(Vector2(731, 593)) < 145
	retreat = move_toward(retreat, 1.0 if close else 0.0, delta * (2.9 if close else 0.65))
	if feet.distance_to(last) > 36:
		last = feet
		if feet.y > 560 and feet.x < 1450:
			left = not left
			marks.append(Vector3(feet.x, feet.y + (6 if left else -6), seconds))
	while not marks.is_empty() and seconds - marks[0].z > PRINT_LIFE:
		marks.pop_front()
	refresh += delta
	if refresh >= 0.033:
		refresh = 0
		queue_redraw()


func _clear_motion() -> void:
	travel = 0
	marks.clear()
	retreat = 0
	$Leaves.position = Vector2.ZERO
	$Leaves.modulate.a = 0.45
	foliage.set_shader_parameter("strength", 0.0)
	queue_redraw()


func _draw() -> void:
	for i: int in 6:
		var x: float = 185 + i * 430 + travel * 0.87
		var base: Vector2 = Vector2(x, 248)
		draw_colored_polygon(
			PackedVector2Array(
				[
					base + Vector2(-90, 1),
					base + Vector2(-33, -14),
					base + Vector2(8, -18),
					base + Vector2(50, -9),
					base + Vector2(90, 1)
				]
			),
			Color("569e99")
		)
		for j: int in 5:
			var glint: Vector2 = Vector2(x + j * 68 - 152 + sin(seconds + j) * 9, 256 + j * 5)
			draw_line(
				glint, glint + Vector2(19 + 6 * cos(seconds + j), 0), Color("fffadca0"), 2, true
			)
	if not reduced:
		for i: int in 3:
			var point: Vector2 = Vector2(fmod(seconds * 56, 2400) + travel - i * 31, 126 + 13 * i)
			var wing: float = sin(seconds * 5 + i) * 6
			draw_polyline(
				PackedVector2Array(
					[point + Vector2(-10, wing), point + Vector2(0, 3), point + Vector2(10, wing)]
				),
				Color("315776"),
				2,
				true
			)
	for mark: Vector3 in marks:
		draw_set_transform(Vector2(mark.x, mark.y), 0, Vector2(1, 0.55))
		draw_circle(
			Vector2.ZERO, 7, Color(0.6, 0.34, 0.16, 0.36 * (1 - (seconds - mark.z) / PRINT_LIFE))
		)
	draw_set_transform(Vector2.ZERO)
	_crab()
	if not reduced and seconds - pulse < 1.3:
		var ring: float = (seconds - pulse) / 1.3
		draw_arc(
			get_node("../Spots/Concha").position - Vector2(0, 40),
			46 + ring * 56,
			0,
			TAU,
			40,
			Color(1, 1, 0.88, 1 - ring),
			4,
			true
		)
	for flower: Vector2 in [Vector2(706, 412), Vector2(2210, 380), Vector2(3050, 355)]:
		var flutter: float = seconds + flower.x
		var escape: float = clampf(1.0 - flower.distance_to(shore.kalin.position) / 200, 0, 1)
		var center: Vector2 = (
			flower
			+ Vector2(sin(flutter) * 38, cos(flutter * 2) * 12 - (0.0 if reduced else escape * 64))
		)
		for side: int in [-1, 1]:
			draw_circle(
				center + Vector2(side * (5 + sin(flutter * 12) * 3), -2), 6, Color("ffb739")
			)
			draw_circle(center + Vector2(side * 4, 4), 4, Color("ff7857"))
		draw_line(center - Vector2(0, 5), center + Vector2(0, 6), DARK, 2, true)


func _crab() -> void:
	var p: Vector2 = Vector2(731, 593).lerp(Vector2(715, 502), retreat)
	for side: int in [-1, 1]:
		for j: int in 3:
			draw_line(
				p + Vector2(side * 6, j * 3),
				p + Vector2(side * (20 - j * 2), 4 + j * 4),
				DARK,
				3,
				true
			)
		draw_circle(p + Vector2(side * 19, -6), 6, Color("d95535"))
	draw_circle(p, 12, DARK)
	draw_circle(p, 10, BEACH)
	for side: int in [-1, 1]:
		draw_circle(p + Vector2(side * 5, -9), 4, Color.WHITE)
		draw_circle(p + Vector2(side * 5, -9), 2, DARK)
