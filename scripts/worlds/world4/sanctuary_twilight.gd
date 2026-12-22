extends Node2D

## El cielo recuerda el punto más lejano alcanzado en el Sak Beh.
@onready var sky: Sprite2D = $"../Cielo/Imagen"
@onready var sun: Sprite2D = $"../Cielo/Sol"
@onready var horizon: Sprite2D = $"../Cielo/Horizonte"
@onready var terrain: Sprite2D = $"../Terreno"
@onready var kalin: Node2D = $"../Kalin"
@onready var gate: ExplorationSpot = $"../Spots/Portal"
var lit: int = -1
var markers: Array[ExplorationSpot] = []
var dusk: float = 0.0
var time: float = 0.0


func _ready() -> void:
	for child: Node in $"../Spots".get_children():
		if child is ExplorationSpot and not child.vocabulary_word.is_empty():
			markers.append(child)
	get_parent().ready.connect(_restore, CONNECT_ONE_SHOT)


func _restore() -> void:
	# El umbral queda detrás de todo el sendero, incluso al buscar una luz.
	gate.z_index = 510
	var state: Dictionary = GameManager.get_scene_state(get_parent())
	if SaveSchema.is_number(state.get("dusk")):
		dusk = clampf(float(state.dusk), 0.0, 1.0)
	_process(0.0)


func checkpoint_extension() -> Dictionary:
	return {"dusk": dusk}


func _process(delta: float) -> void:
	var progress: float = smoothstep(270.0, gate.position.x - 220.0, kalin.position.x)
	if progress > dusk or delta == 0.0:
		dusk = maxf(dusk, progress)
		sky.self_modulate = Color.WHITE.lerp(Color("5157a5"), dusk)
		horizon.self_modulate = sky.self_modulate
		sun.position.y = lerpf(238.0, 467.0, dusk)
		sun.self_modulate = Color.WHITE.lerp(Color("ff9160"), dusk)
		sun.self_modulate.a = 1.0 - smoothstep(0.52, 0.95, dusk)
		terrain.self_modulate = Color.WHITE.lerp(Color("828bca"), dusk)
		queue_redraw()
	var count: int = 0
	for spot: ExplorationSpot in markers:
		if spot.examined:
			count += 1
	if count != lit:
		lit = count
		gate.sprite.self_modulate = Color("67649a").lerp(Color.WHITE, float(lit) / markers.size())
		queue_redraw()
	if not AccessibilityManager.reduced_motion:
		time += delta
		queue_redraw()
	elif time != 0.0:
		time = 0.0
		queue_redraw()


func _glow(center: Vector2, radius: float, light: Color) -> void:
	for step: int in 5:
		draw_circle(center, radius * (1.0 - step * 0.16), Color(light, light.a * 0.085))
	draw_circle(center, radius * 0.13, light)


func _draw() -> void:
	for i: int in 56:
		var phase: float = i * 2.41 + time * 0.8
		var pos: Vector2 = Vector2(160 + i * 65, 325 + (i * 137) % 207)
		pos += Vector2(sin(phase) * 18, cos(phase * 1.4) * 13)
		_glow(pos, 13, Color(1, 0.95, 0.51, dusk * (0.68 + 0.31 * sin(phase))))
	for i: int in markers.size():
		var spot: ExplorationSpot = markers[i]
		var angle: float = -2.42 + i * 0.56
		var socket: Vector2 = gate.position + Vector2(0, -185) + Vector2.from_angle(angle) * 179
		draw_circle(socket, 14, Color("183856"))
		draw_arc(socket, 12, 0, TAU, 32, Color("efc676"), 3, true)
		if spot.examined:
			var light: Color = Color("fff19a")
			_glow(spot.position + spot.glow_position, 55 + 5 * sin(time * 2), light)
			_glow(socket, 44, light)
			draw_circle(socket, 8, light)
