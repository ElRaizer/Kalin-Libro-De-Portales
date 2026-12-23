extends Node2D
class_name SceneryMotion

## Coordenadas de las ilustraciones originales. El dibujo queda detrás de los controles.
var backdrop: TextureRect
var scene: String
var source: Texture2D
var elapsed: float = 0.0
var quiet: bool
var interval: float = 0.0


func attach(target: TextureRect, setting: String = "") -> void:
	name = "SceneryMotion"
	backdrop = target
	target.add_child(self)
	visibility_changed.connect(_refresh)
	if setting.is_empty():
		_texture_changed()
	else:
		scene = setting
		_refresh()


func _texture_changed() -> void:
	source = backdrop.texture
	scene = source.resource_path.get_file().get_basename() if source else ""
	_refresh()


func _refresh() -> void:
	quiet = get_node("/root/AccessibilityManager").reduced_motion
	set_process(is_visible_in_tree())
	queue_redraw()


func _process(delta: float) -> void:
	if scene != "steam" and backdrop.texture != source:
		_texture_changed()
	var reduced: bool = get_node("/root/AccessibilityManager").reduced_motion
	if quiet != reduced:
		quiet = reduced
		queue_redraw()
	if quiet or scene in ["", "bg_noche_huracan", "santuario_sakbeh"]:
		return
	elapsed += delta
	interval += delta
	if interval >= 1.0 / 30.0:
		interval = fmod(interval, 1.0 / 30.0)
		queue_redraw()


func _draw() -> void:
	if quiet or not backdrop:
		return
	draw_set_transform(Vector2.ZERO, 0, backdrop.size / Vector2(1280, 720))
	match scene:
		"bg_menu", "bg_intro_room":
			var room: bool = scene == "bg_intro_room"
			var moon: Vector2 = Vector2(1040, 200) if room else Vector2(980, 110)
			draw_circle(moon, 57 + sin(elapsed * 0.9) * 6, Color(1, 0.96, 0.78, 0.07))
			for i: int in 12:
				var star: Vector2 = (
					Vector2(925 + i * 53 % 207, 86 + i * 37 % 84)
					if room
					else Vector2(55 + i * 103, 58 + i * 31 % 85)
				)
				var pulse: float = 0.5 + 0.5 * sin(elapsed * 1.45 + i * 2.3)
				draw_circle(star, 1.0 + pulse, Color(1, 1, 0.85, 0.2 + 0.7 * pulse))
		"bg_intro_portal":
			for i: int in 4:
				var angle: float = elapsed * 0.45 + i * PI / 2
				draw_arc(
					Vector2(640, 330),
					196 + sin(elapsed + i) * 9,
					angle,
					angle + 0.75,
					32,
					Color(0.65, 1, 1, 0.48),
					3,
					true
				)
		"bg_casa_maya", "bg_taller":
			var door: bool = scene == "bg_casa_maya"
			var start: Vector2 = Vector2(900, 218) if door else Vector2(118, 192)
			var edge: Vector2 = Vector2(-140, 374) if door else Vector2(138, 351)
			edge.x += sin(elapsed * 0.55) * 14
			var span: Vector2 = Vector2(196, 0)
			draw_colored_polygon(
				PackedVector2Array([start, start + span, start + span + edge, start + edge]),
				Color(1, 0.94, 0.67, 0.09)
			)
			for i: int in 18:
				var f: float = fmod(i * 0.618 + elapsed * 0.065, 1.0)
				var point: Vector2 = (
					start + edge * f + Vector2(12 + i * 43 % 164 + sin(elapsed + i) * 9, 0)
				)
				draw_circle(point, 1.3 + i % 3 * 0.5, Color(1, 0.98, 0.77, sin(f * PI) * 0.85))
		"bg_level_agua":
			for i: int in 10:
				var phase: float = elapsed * 0.85 + i
				var point: Vector2 = Vector2(65 + i * 119 + 17 * sin(phase), 425 + i * 47 % 88)
				draw_line(
					point,
					point + Vector2(29 + 12 * sin(phase), 0),
					Color(0.87, 1, 1, 0.29 + 0.21 * cos(phase)),
					2.6,
					true
				)
		"bg_aldea", "bg_aldea_atardecer", "bg_milpa", "bg_level_monte", "bg_codice_tianguis":
			for i: int in 5:
				var f: float = fmod(elapsed * 0.058 + i * 0.21, 1.0)
				var leaf: Vector2 = Vector2(82 + 252 * i + 48 * sin(f * TAU * 2 + i), 40 + f * 585)
				var side: Vector2 = Vector2.from_angle(f * TAU + i) * 8
				var tip: Vector2 = side.orthogonal() * 0.46
				draw_colored_polygon(
					PackedVector2Array([leaf - side, leaf + tip, leaf + side, leaf - tip]),
					Color(0.5, 0.67, 0.24, 0.74 * sin(f * PI))
				)
		"steam":
			for i: int in 3:
				var f: float = fmod(elapsed * 0.29 + i * 0.33, 1.0)
				var points: PackedVector2Array = PackedVector2Array()
				for j: int in 12:
					points.append(
						Vector2(
							420 + 198 * i + 34 * sin(elapsed * 2 + j * 0.45), 353 - 220 * f - j * 16
						)
					)
				draw_polyline(points, Color(1, 1, 0.95, 0.67 * sin(f * PI)), 24, true)
