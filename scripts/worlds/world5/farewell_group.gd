extends Node2D

const SKY = preload("res://Arte/backgrounds/santuario_sakbeh.svg")
const WAVE = preload("res://Arte/sprites/kalin_farewell.svg")
const OPENING = preload("res://scripts/worlds/world5/portal_opening.gd")
var friends: Dictionary[String, Texture2D] = {}
var elapsed: float = 0
var traveler: Sprite2D


func _ready() -> void:
	hide()
	set_process(false)
	var story: StoryScene = get_parent() as StoryScene
	story.beat_presented.connect(_present)


func _present(index: int) -> void:
	var story: StoryScene = get_parent() as StoryScene
	if index != story.beats.size() - 1:
		return
	for word: String in VillageResidents.HOMES:
		friends[word] = GameManager.get_visual_expression(word, "reaccion_feliz")
	traveler = Sprite2D.new()
	traveler.texture = WAVE
	traveler.offset.y = -WAVE.get_height() * 0.5
	traveler.z_index = 1
	add_child(traveler)
	_move_traveler()
	show()
	set_process(true)
	queue_redraw()


var leaving: bool = false


func ready_to_leave() -> bool:
	if elapsed >= 5.8 or AccessibilityManager.reduced_motion:
		return true
	leaving = true
	return false


func _process(delta: float) -> void:
	elapsed += delta * (6.0 if leaving else 1.0)
	_move_traveler()
	if leaving and (elapsed >= 5.8 or AccessibilityManager.reduced_motion):
		leaving = false
		(get_parent() as StoryScene)._next_beat()
		return
	queue_redraw()


func _draw() -> void:
	var calm: bool = AccessibilityManager.reduced_motion
	var t: float = 0.0 if calm else elapsed
	draw_texture_rect(SKY, Rect2(0, 0, 1280, 644), false)
	OPENING.draw(self, OPENING.DURATION + t, calm)
	var i: int = 0
	for word: String in friends:
		var side: float = -1 if i % 2 == 0 else 1
		var row: int = floori(i / 6.0)
		var column: int = floori((i % 6) / 2.0)
		var base: Vector2 = Vector2(
			640 + side * (190 + column * 139 + row * 56), 340 + row * 132 - 15 * column
		)
		var phase: float = t * 3.0 - i * 0.33
		var pulse: float = maxf(0, sin(phase)) if not calm else 0.0
		var sway: float = sin(phase) if not calm else 0.0
		var shift: Vector2 = Vector2.ZERO
		var tilt: float = 0
		match word:
			"Peek'":
				shift.y = -16 * pulse
			"Miis":
				tilt = 0.12 * sway
			"Kaax":
				tilt = 0.14 * pulse * side
			"Áak":
				shift.x = 7 * sway
			"Kéej":
				shift.y = -9 * pulse
			"K'éek'en":
				tilt = 0.08 * sin(phase * 2) if not calm else 0.0
			"Ma'ax":
				shift = Vector2(9 * sway, -22 * pulse)
			"Kuuts":
				tilt = -0.1 * pulse * side
			"Báalam":
				shift = Vector2(5 * sway, -5 * pulse)
			"T'u'ul":
				shift.y = -30 * pulse * pulse
			"Kay":
				shift = Vector2(12 * sway, -12 * pulse)
			"Ch'íich'":
				shift = Vector2(12 * sway, -35 - 17 * sway)
		draw_set_transform(base, 0, Vector2(1, 0.21))
		draw_circle(Vector2.ZERO, 48, Color(0.12, 0.1, 0.27, 0.35))
		_actor(friends[word], base + shift, 128, tilt)
		i += 1


func _move_traveler() -> void:
	var t: float = 0 if AccessibilityManager.reduced_motion else elapsed
	var progress: float = smoothstep(1.2, 5.4, t)
	var feet: Vector2 = Vector2(
		640, 482 - 275 * progress - 5 * absf(sin(t * 7)) * sin(progress * PI)
	)
	var alpha: float = 1.0 - smoothstep(4.7, 5.6, t)
	traveler.position = feet
	traveler.scale = Vector2.ONE * (205 - 121 * progress) / WAVE.get_height()
	traveler.rotation = 0.04 * sin(t * 4) * (1 - progress)
	traveler.modulate.a = alpha


func _actor(
	texture: Texture2D, feet: Vector2, height: float, angle: float, alpha: float = 1.0
) -> void:
	var extent: Vector2 = texture.get_size() * (height / texture.get_height())
	draw_set_transform(feet, angle)
	draw_texture_rect(
		texture,
		Rect2(Vector2(-extent.x * 0.5, -extent.y), extent),
		false,
		Color(Color.WHITE, alpha)
	)
	draw_set_transform(Vector2.ZERO)
