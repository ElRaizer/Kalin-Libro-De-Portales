extends ExplorationScene

## Las huellas de colisión son relativas a los objetos editables de la orilla.
@export var stone_base: Rect2 = Rect2(-170, -65, 340, 90)
@export var grove_base: Rect2 = Rect2(-110, -55, 220, 80)

@onready var page: ExplorationSpot = $Spots/Pagina
@onready var log_spot: ExplorationSpot = $Spots/Tronco
@onready var stone: ExplorationSpot = $Spots/Piedra
@onready var grove: Sprite2D = $Vegetacion/Islote


func _ready() -> void:
	super()
	controls_label.text = "WASD  ·  Flechas  ·  Toca para caminar"
	_roaming.ensure_safe(navigation_obstacles())
	# Partidas de la orilla lineal podían dejar la página atrás.
	if log_spot.examined and not page.examined:
		_collect_in_wind(false)
	_update_hint()


func _process(delta: float) -> void:
	super(delta)
	var swell: float = (
		0.0 if get_node("/root/AccessibilityManager").reduced_motion else sin(_time * 1.6)
	)
	$Vegetacion/Oleaje.position.y = 5.0 * swell
	$Vegetacion/Agua.position.y = 3.0 * swell
	$Vegetacion/Espuma.position.y = 2.0 * swell


func navigation_obstacles() -> Array[Rect2]:
	return [
		Rect2(stone.position + stone_base.position, stone_base.size),
		Rect2(grove.position + grove_base.position, grove_base.size)
	]


func walk(direction: float, delta: float) -> void:
	var start: Vector2 = kalin.position
	super(direction, delta)
	var distance: float = start.distance_to(kalin.position)
	if distance > 0:
		guide.stop()
		_walk_phase += distance
		if _walk_phase >= STEP_LENGTH:
			_walk_phase = fmod(_walk_phase, STEP_LENGTH)
			AudioManager.play_footstep("pasto" if kalin.position.y < 450 else footstep_surface)


func open_spot(spot: ExplorationSpot) -> void:
	if not _can_walk():
		return
	_roaming.route.clear()
	if spot == log_spot and not page.examined:
		log_spot.lines = [
			"¡El viento trae una página de mi libro! La tinta se apagó.",
			"La guardaré. Todavía puedo usar la magia para mover este tronco."
		]
	if spot == $Spots/Concha:
		$Life.listen_shell()
	super(spot)


func _close_spot(spot: ExplorationSpot) -> void:
	if spot == log_spot and not page.examined:
		_collect_in_wind(true)
	super(spot)
	if spot == log_spot:
		_roaming.bounds.end.x = walk_limit()
	if not spot.is_goal:
		_update_hint()


func _collect_in_wind(animated: bool) -> void:
	page.mark_examined()
	discovered += 1
	if animated and not get_node("/root/AccessibilityManager").reduced_motion:
		page.position = kalin.position + Vector2(-310, -120)
		page.z_index = kalin.z_index + 1
		page.play_reaction(kalin.global_position + Vector2(0, -110))
	else:
		page.sprite.hide()


func _update_hint() -> void:
	if log_spot.examined:
		objective_text = "Busca a los animales junto a las casas."
	elif page.examined or stone.examined or $Spots/Huellas.examined:
		objective_text = "Usa tu magia en el tronco."
	if not (_notice_tween and _notice_tween.is_running()):
		objective_label.text = objective_text
