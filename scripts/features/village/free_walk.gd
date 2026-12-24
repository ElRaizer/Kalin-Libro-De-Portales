extends Node2D

const GladeRoutes = preload("res://scripts/features/village/glade_routes.gd")
const PATHS: Array[PackedScene] = [
	preload("res://scenes/worlds/world1/level1_caminos_blancos.tscn"),
	preload("res://scenes/worlds/world1/level2_animales_bosque.tscn"),
	preload("res://scenes/worlds/world1/level3_guardianes_monte.tscn"),
	preload("res://scenes/worlds/world1/level4_agua_y_cielo.tscn")
]
const PATH_NAMES: Array[String] = [
	"Caminos blancos", "Animales del bosque", "Guardianes del monte", "Agua y cielo"
]
const VillagePathDeck = preload("res://scripts/features/grid_paths/village_path_deck.gd")
var path_deck: VillagePathDeck = VillagePathDeck.new()
const SpellShelf = preload("res://scripts/features/village/spell_shelf.gd")
const Celebration = preload("res://scripts/features/village/path_celebration.gd")
var earned: int = 0
var bonus: int = 0
var clean: bool = true
const GladeProfiles = preload("res://scripts/features/village/glade_profiles.gd")
var profiles: GladeProfiles = GladeProfiles.new()
var progress: GladeProgress:
	get:
		return profiles.session.glade
var save_timer: float = 0
var notice: Button
const GladeAtmosphere = preload("res://scripts/features/village/glade_atmosphere.gd")
@onready var atmosphere: GladeAtmosphere = $World/Atmosphere
const SOUND_PANEL: PackedScene = preload("res://scenes/features/village/sound_panel.tscn")
const SoundPanel = preload("res://scripts/features/village/sound_panel.gd")
var sound: Button
var clock: Button
var diagnostics: Label
var sample_time: float = 0
var plots: Array[Rect2] = []
@onready var world: Node2D = $World
@onready var actors: Node2D = $World/Actors
@onready var lane: Node2D = $World/Actors/PorchLane
@onready var porch: StaticBody2D = $World/Actors/PorchLane/Porch
@onready var signpost: StaticBody2D = $World/Actors/PorchLane/Sign
var last_occlusion: Vector2 = Vector2.INF
var scenery: Array[StaticBody2D] = []
const GladeMap = preload("res://scripts/features/village/glade_map.gd")
const STATION: int = 27
const DISCOVERY: int = 31
const NeighborRoom = preload("res://scripts/features/village/neighbor_room.gd")
const HOME_ROUTE: int = 100
const FOLLOW_GUEST: int = 96
const SocialWalk = preload("res://scripts/features/village/social_walk.gd")
var outings: Array[SocialWalk] = [
	SocialWalk.new(0), SocialWalk.new(1), SocialWalk.new(2), SocialWalk.new(3)
]
const ActivityRoom = preload("res://scripts/features/village/activity_room.gd")
const CHAT_KEYS: Array[StringName] = [&"conversation", &"sunset_chat", &"night_chat", &"dawn_chat"]
var finished_homes: Array[int] = []
var pending_thanks: Array[int] = []
var night_visits: Array[StringName] = []
var reading: Tween
var dissolve: CanvasLayer
var venue: ActivityRoom
var entrance: int = -1
const CLUES: Array[String] = [
	"Bosque · tronco", "Monte · piedra tallada", "Orilla · canoa", "Barrio · tendedero"
]
const STORIES: Array[String] = [
	"Entre los hongos del tronco duerme una luciérnaga.",
	"El musgo dibuja una espiral sobre la piedra.",
	"Una escama brilla junto al remo de la canoa.",
	"Una mariposa se esconde entre las telas."
]
var trails_map: Button
var finds: Array[Vector2] = []
var collected: Array[Vector2] = []
var targets: Array[Node2D] = []
var sparks: Array[Polygon2D] = []
const REST: int = 26
var seats: Array[StaticBody2D] = []
var seat: StaticBody2D
var resting: bool = false
const MAYA_HOME: int = 18
const COMAL: int = 19
const ATELIER: int = 20
const MARKET: int = 21
const SIGN: int = 22
const EXIT_ROOM: int = 23
const COUNTER: int = 25
const DECORATE_HOME: int = 24
@onready var camera: Camera2D = $World/Camera
@onready var ui: Control = $Hud/Interface
var original_aspect: Window.ContentScaleAspect
var object_picker: OptionButton
var variant_picker: OptionButton
var hero: KalinWalker
var routes: GladeRoutes = GladeRoutes.new()
var marker: Line2D
var held_at_click: Vector2 = Vector2.ZERO
var pending: int = -1
var points: int:
	get:
		return profiles.session.magic_points
var unlocked: Array[int]:
	get:
		return GladeProgress.available(profiles.session.economy, profiles.session.words_learned)
var furniture: Array[Dictionary] = [{}, {}, {}]
var area: int = -1
var brush: int = 0
var panel: PanelContainer
var status: Button
var home_button: Button
var prompt: Button
const WORKSHOP: PackedScene = preload("res://scenes/worlds/world3/level3_hechizos_adjetivos.tscn")
var previous_noun: String = ""
const COUNTING: PackedScene = preload("res://scenes/worlds/world4/level4_piedras_que_cuentan.tscn")
var previous_targets: Array[int] = []
const KITCHEN: PackedScene = preload("res://scenes/worlds/world4/level4_yo_quiero.tscn")
var previous_food: String = ""
const HOUSE: PackedScene = preload("res://scenes/worlds/world2/level2_construyendo_palabras.tscn")
var practice: Node2D
var house_order: Array[int] = []
var elapsed: float = 0
var places: Array[Vector2] = []


func _exit_tree() -> void:
	get_window().content_scale_aspect = original_aspect


func _ready() -> void:
	original_aspect = get_window().content_scale_aspect
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	places.resize(world.destinations.size())
	status = _button(ui, "", _guide)
	status.position = Vector2(16, 12)
	trails_map = _button(ui, "Mapa  ·  M", _map)
	trails_map.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	trails_map.position = Vector2(ui.size.x - 164, 12)
	sound = _button(ui, "", _sound)
	sound.custom_minimum_size = Vector2(58, 46)
	sound.expand_icon = true
	sound.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sound.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sound.position = Vector2(ui.size.x - 396, 12)
	AudioManager.volume_changed.connect(_sound_icon)
	_sound_icon()
	clock = _button(ui, "Hora", _clock)
	clock.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	clock.position = Vector2(ui.size.x - 328, 12)
	diagnostics = Label.new()
	diagnostics.position = Vector2(18, 76)
	diagnostics.add_theme_color_override("font_color", Color.WHITE)
	diagnostics.add_theme_color_override("font_outline_color", Color.BLACK)
	diagnostics.add_theme_constant_override("outline_size", 6)
	diagnostics.hide()
	ui.add_child(diagnostics)
	atmosphere.setup(world)
	home_button = _button(ui, "F  ·  Entrar", _visit_nearby_home)
	home_button.hide()
	prompt = _button(ui, "", _interact)
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	notice = _button(ui, "", _retry)
	notice.position = Vector2(16, 70)
	notice.hide()
	if profiles.open(1):
		_restore_profile()
	else:
		_build(false)
		_failed_load(1)


func _button(parent: Control, title: String, action: Callable) -> Button:
	var b: Button = Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(148, 46)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


# Conserva el último cuadro solo mientras se descubre el nuevo espacio.
func _blend_view() -> void:
	if is_instance_valid(dissolve):
		dissolve.queue_free()
	if AccessibilityManager.reduced_motion or DisplayServer.get_name() == "headless":
		return
	var frame: Image = get_viewport().get_texture().get_image()
	if frame == null or frame.is_empty():
		return
	dissolve = CanvasLayer.new()
	dissolve.layer = 100
	add_child(dissolve)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color("142e39")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dissolve.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cover: TextureRect = TextureRect.new()
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.texture = ImageTexture.create_from_image(frame)
	dissolve.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fade: Tween = dissolve.create_tween()
	fade.tween_property(cover, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
	fade.tween_property(shade, "modulate:a", 0.0, 0.21).set_trans(Tween.TRANS_SINE)
	fade.tween_callback(dissolve.queue_free)


func _build(inside: bool, shop: bool = false, door: int = -1) -> void:
	if venue != null:
		world.room.remove_child(venue)
		venue.queue_free()
		venue = null
	entrance = door
	if door in world.residents:
		var home: NeighborRoom = NeighborRoom.new()
		venue = home
		world.room.add_child(home)
		home.furnish(door, _resident_name(door), world.residents[door].texture)
		if door in finished_homes:
			home.restore_result()
	elif door >= 0:
		venue = ActivityRoom.new()
		world.room.add_child(venue)
		venue.setup(4 if door == 1 else door - MAYA_HOME, PATH_NAMES)
	for child: Node in actors.get_children():
		if child in world.regions or child in [world.room, world.store]:
			continue
		actors.remove_child(child)
		child.queue_free()
	world.show_room(inside, shop)
	hero = KalinWalker.new()
	hero.grounded = true
	hero.scale = Vector2.ONE * 1.02
	hero.position = (
		_at(world.interior().get_node("Spawn")) if inside else _at(lane.get_node("Spawn"))
	)
	actors.add_child(hero)
	marker = Line2D.new()
	marker.width = 4
	marker.default_color = Color("fff4a9")
	for i: int in 33:
		marker.add_point(Vector2.from_angle(i * TAU / 32) * Vector2(17, 7))
	marker.hide()
	actors.add_child(marker)
	_refresh_paths(inside)
	if not routes.clear_at(hero.position):
		hero.position = routes.nearest(hero.position)
	camera.zoom = _zoom_target()
	camera.position = _camera_target()
	pending = -1
	for a: int in 3:
		if venue == null and not world.shopping and inside == (a == 1):
			for point: Vector2 in furniture[a]:
				_place_sprite(a, point)


func _at(item: Node2D) -> Vector2:
	return actors.to_local(item.global_position)


func _refresh_paths(inside: bool) -> void:
	var obstacles: Array[Rect2] = []
	last_occlusion = Vector2.INF
	scenery.clear()
	seats.clear()
	seat = null
	resting = false
	plots = world.plots()
	for index: int in places.size():
		places[index] = world.approach(index)
	for bank: Node in world.shore.get_node("Ground").get_children():
		if bank is ReferenceRect:
			obstacles.append(actors.global_transform.affine_inverse() * bank.get_global_rect())
	for parent: Node2D in world.regions:
		for item: Node in parent.get_children():
			if item is StaticBody2D:
				scenery.append(item)
				if item.has_meta("rest") and not inside:
					seats.append(item)
				var foot: CollisionShape2D = item.get_node("Footprint")
				var transform_to_world: Transform2D = (
					actors.global_transform.affine_inverse() * foot.global_transform
				)
				obstacles.append(transform_to_world * foot.shape.get_rect())
	var pieces: Array[Dictionary] = []
	if not world.shopping and venue == null:
		pieces = furniture
	var limits: Rect2 = world.bounds()
	if venue != null:
		limits = limits.intersection(Rect2(380, 390, 840, 340))
	routes.build(limits, pieces, inside, obstacles, world.pond_bounds())
	if not inside:
		routes.mark_trails(world.regions, actors)
		_prepare_finds()


func _fade_obstacles(delta: float) -> void:
	if world.indoors or hero.position == last_occlusion:
		return
	last_occlusion = hero.position
	for body: StaticBody2D in scenery:
		if (
			body.modulate.a == 1.0
			and hero.global_position.distance_squared_to(body.global_position) > 490000.0
		):
			continue
		var art: Sprite2D = body.get_node("Art")
		var behind: bool = (
			hero.position.y < _at(body).y
			and art.get_rect().has_point(art.to_local(hero.global_position - Vector2(0, 65)))
		)
		var target: float = 0.34 if behind else 1.0
		if is_equal_approx(body.modulate.a, target):
			continue
		body.modulate.a = move_toward(
			body.modulate.a, target, 1.0 if AccessibilityManager.reduced_motion else delta * 6
		)
		if not is_equal_approx(body.modulate.a, target):
			last_occlusion = Vector2.INF


func _place_sprite(a: int, point: Vector2) -> void:
	var item: int = furniture[a][point]
	var key: String = GladeProgress.ITEMS[item]
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = SpellShelf.texture(key)
	var factor: float = 1.0
	match key.get_slice("|", 1):
		"mejen":
			factor = 0.69
		"nojoch":
			factor = 1.23
	sprite.scale = (
		Vector2.ONE
		* minf(52.0 / sprite.texture.get_height(), 55.0 / sprite.texture.get_width())
		* factor
	)
	sprite.offset.y = -sprite.texture.get_height() * 0.5
	sprite.position = point + Vector2(0, 24)
	sprite.name = "Piece%d_%d_%d" % [a, point.x, point.y]
	actors.add_child(sprite)


func _seat_point(item: StaticBody2D) -> Vector2:
	return _at(item.get_node("Approach"))


func _approach_seat(item: StaticBody2D) -> void:
	_walk_to(REST, _seat_point(item))
	if pending == REST:
		seat = item


func _away(id: int) -> bool:
	for trip: SocialWalk in outings:
		if trip.guest == id and id >= 0:
			return true
	return false


func _following(id: int) -> bool:
	return id >= FOLLOW_GUEST and id < FOLLOW_GUEST + outings.size()


func _near() -> int:
	if resting:
		return REST
	if world.indoors:
		if hero.position.distance_to(world.exit_point()) < 55:
			return EXIT_ROOM
		if venue != null:
			var station: int = venue.station_at(hero.position, false)
			return STATION + station if station >= 0 else -1
		if world.shopping:
			return COUNTER if absf(hero.position.y - world.counter_point().y) < 94 else -1
		return DECORATE_HOME
	for i: int in finds.size():
		if hero.position.distance_to(finds[i]) < 84:
			return DISCOVERY + i
	if hero.position.distance_to(_at(signpost)) < 110:
		return SIGN
	for item: StaticBody2D in seats:
		if hero.position.distance_to(_seat_point(item)) < 85:
			return REST
	var best: int = -1
	var distance: float = 115
	for trip: SocialWalk in outings:
		if trip.guest >= 0 and hero.position.distance_to(trip.feet) < minf(104, distance):
			best = FOLLOW_GUEST + trip.circuit
			distance = hero.position.distance_to(trip.feet)
	for i: int in places.size():
		var d: float = places[i].distance_to(hero.position)
		if d < distance:
			best = i
			distance = d
	return best


func _process(delta: float) -> void:
	if (
		practice == null
		and panel == null
		and area < 0
		and profiles.active > 0
		and not notice.visible
	):
		save_timer += delta
		if save_timer >= 15:
			save_timer = 0
			if atmosphere.automatic or hero.position != progress.location:
				_save_visit()
	atmosphere.advance(
		delta, hero.position, panel != null or area >= 0, AccessibilityManager.reduced_motion
	)
	if venue != null:
		venue.set_period(atmosphere.period())
	var light: Color = actors.modulate
	hero.modulate = Color.WHITE.lerp(Color(1.0 / light.r, 1.0 / light.g, 1.0 / light.b), 0.64)
	if diagnostics.visible:
		sample_time -= delta
		if sample_time <= 0:
			sample_time = 0.4
			diagnostics.text = (
				"%s   %d FPS   %.2f ms   %d dibujos\nKalin  %d, %d   ·   %d puntos de ruta"
				% [
					atmosphere.zone,
					Engine.get_frames_per_second(),
					Performance.get_monitor(Performance.TIME_PROCESS) * 1000,
					Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
					hero.position.x,
					hero.position.y,
					maxi(0, routes.path.size() - routes.cursor)
				]
			)
	if practice != null:
		return
	status.visible = area < 0 and panel == null
	trails_map.visible = not world.indoors and area < 0 and panel == null
	sound.visible = area < 0 and panel == null
	clock.visible = area < 0 and panel == null
	clock.text = (
		("Auto · " if atmosphere.automatic else "Hora · ") + atmosphere.PERIODS[atmosphere.period()]
	)
	status.text = (
		"  %d pts mágicos   ·   %s  " % [points, "Mi aventura" if profiles.active == 3 else "Menú"]
	)
	if panel != null or area >= 0:
		prompt.hide()
		home_button.hide()
		return
	if not AccessibilityManager.reduced_motion:
		elapsed += delta

	if atmosphere.period() != 2:
		night_visits.clear()
	if not world.indoors:
		for trip: SocialWalk in outings:
			if pending != FOLLOW_GUEST + trip.circuit and (trip.guest >= 0 or not routes.walking()):
				trip.advance(
					world,
					routes,
					delta,
					atmosphere.period(),
					hero.position,
					AccessibilityManager.reduced_motion
				)
		world.animate_neighbors(
			delta, hero.position, atmosphere.period(), AccessibilityManager.reduced_motion
		)
	var dir: Vector2 = _direction()
	if dir == held_at_click:
		dir = Vector2.ZERO
	else:
		held_at_click = Vector2.ZERO
	_move(dir, delta)
	if panel != null or practice != null:
		return
	var near: int = _near()
	prompt.show()
	prompt.text = (
		"  " + (_action(near) if near >= 0 else ("Camina con WASD o haz clic en un destino")) + "  "
	)
	prompt.reset_size()
	prompt.position = Vector2((ui.size.x - prompt.size.x) / 2, ui.size.y - 74)
	home_button.visible = near in world.residents and not _away(near)
	if home_button.visible:
		home_button.reset_size()
		prompt.position.x -= (home_button.size.x + 10) / 2
		home_button.position = prompt.position + Vector2(prompt.size.x + 10, 0)


func _visit_nearby_home() -> void:
	var id: int = _near()
	if id in world.residents and not world.indoors and panel == null:
		_enter_home(id)


func _direction() -> Vector2:
	var dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	dir += Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	return dir


func _zoom_target() -> Vector2:
	if world.indoors:
		return Vector2.ONE
	return Vector2.ONE * lerpf(0.84, 1.0, smoothstep(-560, 150, hero.position.x))


func _camera_target() -> Vector2:
	if world.indoors:
		return Vector2(800, 480)
	var half: Vector2 = get_viewport_rect().size / (2 * camera.zoom)
	var aim: Vector2 = (
		hero.position - Vector2(0, lerpf(154, 110, smoothstep(-560, 150, hero.position.x)))
	)
	return aim.clamp(Vector2(-3840, -1536) + half, Vector2(3840, 2048) - half)


func _stop() -> void:
	resting = false
	seat = null
	routes.cancel()
	pending = -1
	marker.hide()
	hero.step(Vector2.ZERO, 0, true)


func _move(direction: Vector2, delta: float) -> void:
	if resting:
		if direction == Vector2.ZERO:
			return
		_stop()
	if direction != Vector2.ZERO:
		seat = null
		pending = -1
	var old: Vector2 = hero.position
	var heading: Vector2 = routes.heading(old) if direction == Vector2.ZERO else Vector2.ZERO
	hero.position = routes.advance(old, direction, 285 * delta)
	var reduced: bool = AccessibilityManager.reduced_motion
	camera.zoom = _zoom_target()
	hero.apply_depth(hero.position.y, Vector2(210, 880))
	_fade_obstacles(delta)
	hero.step((hero.position - old) / maxf(delta, 0.00001), delta, reduced, heading)
	camera.position = camera.position.lerp(
		_camera_target(), 1.0 if reduced else 1.0 - exp(-11 * delta)
	)
	marker.visible = routes.walking()
	if pending >= 0 and not routes.walking():
		var destination: int = pending
		var arrival: StaticBody2D = seat
		_stop()
		if _following(destination):
			var outing: SocialWalk = outings[destination - FOLLOW_GUEST]
			if outing.guest >= 0 and hero.position.distance_to(outing.feet) < 110:
				_neighbor_chat(outing.guest)
			return
		if destination >= HOME_ROUTE:
			var house_id: int = destination - HOME_ROUTE
			if hero.position.distance_to(places[house_id]) < 115:
				_enter_home(house_id)
			return
		if destination >= STATION:
			if _near() == destination:
				_visit(destination)
			return
		if destination == REST:
			if arrival != null and hero.position.distance_to(_seat_point(arrival)) < 5:
				resting = true
				seat = arrival
				hero.rest_at(
					arrival.get_node("Seat").global_position, arrival.get_meta("rest") == "hammock"
				)
			return
		if destination == SIGN and hero.position.distance_to(_at(signpost)) >= 110:
			return
		if destination == COUNTER:
			if _near() == COUNTER:
				_visit(COUNTER)
			return
		if destination in [EXIT_ROOM, SIGN] or hero.position.distance_to(places[destination]) < 115:
			_visit(destination)


func _action(index: int) -> String:
	if _following(index):
		var outing: SocialWalk = outings[index - FOLLOW_GUEST]
		return "E  ·  Hablar con " + _resident_name(outing.guest)
	if _away(index):
		return "E  ·  Entrar en casa de " + _resident_name(index)
	if index >= DISCOVERY:
		return "E  ·  Mirar de cerca"
	if index >= STATION:
		return "E  ·  " + venue.titles[index - STATION]
	if index == REST:
		return "E  ·  Levantarse" if resting else "E  ·  Descansar"
	if index >= MAYA_HOME and index < SIGN:
		return "E  ·  " + world.destinations[index].get_meta("activity")
	if index in world.residents:
		return "E  ·  Hablar con " + _resident_name(index)
	if index >= SIGN:
		index -= SIGN - 9
	return (
		"E  ·  "
		+ [
			"Entrar",
			"Conectar caminos",
			"Entrar a la tienda",
			"Hablar con Peek'",
			"Hablar con Miis",
			"Decorar jardín",
			"Decorar plaza",
			"Hablar con Kaax",
			"Ver caminos",
			"Ver caminos",
			"Salir de la tienda" if world.shopping else "Salir de casa",
			"Decorar casa",
			"Comprar hechizos"
		][index]
	)


func _input(event: InputEvent) -> void:
	if panel == null or not panel.has_meta("advance"):
		return
	if event is InputEventKey:
		if (
			not event.pressed
			or event.echo
			or event.keycode not in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
		):
			return
	elif event is InputEventMouseButton:
		if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
			return
	else:
		return
	get_viewport().set_input_as_handled()
	if reading != null and reading.is_running():
		reading.custom_step(10.0)
		return
	var advance: Callable = panel.get_meta("advance")
	advance.call()


func _unhandled_input(event: InputEvent) -> void:
	if practice != null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and venue != null and panel == null:
			_visit(EXIT_ROOM)
		elif event.keycode == KEY_F3 and OS.is_debug_build():
			diagnostics.visible = not diagnostics.visible
			sample_time = 0
		elif event.keycode == KEY_O and area < 0:
			if panel == null:
				_sound()
			elif panel is SoundPanel:
				_close()
		elif event.keycode == KEY_H and area < 0 and panel == null:
			_clock()
		elif event.keycode == KEY_M and not world.indoors and area < 0:
			if panel == null:
				_map()
			elif panel.has_meta("atlas"):
				_close()
		elif event.keycode == KEY_ESCAPE:
			_close()
		elif event.keycode == KEY_F and panel == null and area < 0 and not world.indoors:
			var nearby: int = _near()
			if nearby in world.residents:
				_enter_home(nearby)
		elif event.keycode == KEY_E and panel == null:
			_interact()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_close()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_click(world.get_local_mouse_position())


func _click(point: Vector2) -> void:
	if area >= 0:
		_paint(point)
		return
	if panel != null:
		return
	for item: StaticBody2D in seats:
		var image: Sprite2D = item.get_node("Art")
		if image.get_rect().has_point(image.to_local(actors.to_global(point))):
			if resting and item == seat:
				_stop()
			else:
				_approach_seat(item)
			return
	_stop()
	held_at_click = _direction()
	var target: Vector2 = point
	if world.indoors:
		if Rect2(world.exit_point() - Vector2(100, 24), Vector2(200, 100)).has_point(point):
			pending = EXIT_ROOM
			target = world.exit_point()
		elif venue != null:
			var station: int = venue.station_at(point, true)
			if station >= 0:
				pending = STATION + station
				target = venue.stations[station]
		elif (
			world.shopping
			and world.counter.get_rect().has_point(world.counter.to_local(actors.to_global(point)))
		):
			pending = COUNTER
			target = world.counter_point()
	else:
		for i: int in finds.size():
			if point.distance_to(sparks[i].position) < 42:
				_walk_to(DISCOVERY + i, finds[i])
				return
		for trip: SocialWalk in outings:
			if (
				trip.guest >= 0
				and trip.figure.get_rect().has_point(trip.figure.to_local(actors.to_global(point)))
			):
				_walk_to(FOLLOW_GUEST + trip.circuit, trip.meeting_point(routes))
				return
		for id: int in world.residents:
			if _away(id):
				continue
			var resident: Sprite2D = world.residents[id]
			if resident.get_rect().has_point(resident.to_local(actors.to_global(point))):
				_walk_to(id, places[id])
				return
		for id: int in world.residents:
			if id in [4, 7] or point.distance_to(places[id]) < 26:
				continue
			var facade: Sprite2D = world.destinations[id].get_node("Art")
			if facade.get_rect().has_point(facade.to_local(actors.to_global(point))):
				_walk_to(HOME_ROUTE + id, places[id])
				return
		for body: StaticBody2D in [signpost]:
			var art: Sprite2D = body.get_node("Art")
			if art.get_rect().has_point(art.to_local(actors.to_global(point))):
				_walk_to(SIGN, _at(body.get_node("Approach")))
				return
		for i: int in places.size():
			var art: Sprite2D = world.destinations[i].get_node("Art")
			if (
				point.distance_to(places[i]) < 26
				or (
					i >= 9
					and i < MAYA_HOME
					and point.distance_to(_at(world.destinations[i].get_node("Resident"))) < 53
				)
				or art.get_rect().has_point(art.to_local(actors.to_global(point)))
			):
				pending = i
				target = places[i]
				break
	_walk_to(pending, target, pending >= 0)


func _walk_to(index: int, target: Vector2, guided: bool = true) -> void:
	_stop()
	_dismiss()
	pending = index
	if routes.plan(hero.position, target, guided and not world.indoors):
		marker.position = routes.path[-1]
		marker.show()
	else:
		_stop()


func _interact() -> void:
	var i: int = _near()
	if resting:
		_stop()
	elif i == REST:
		for item: StaticBody2D in seats:
			if hero.position.distance_to(_seat_point(item)) < 85:
				_approach_seat(item)
				return
	elif i >= 0:
		_visit(i)
	elif venue == null:
		_guide()


func _neighbors() -> void:
	var box: VBoxContainer = _open("Senderos de la aldea")
	for zone: int in 3:
		var row: HBoxContainer = HBoxContainer.new()
		box.add_child(row)
		_text(row, ["Bosque", "Monte", "Orilla"][zone])
		for column: int in 3:
			var i: int = 9 + zone * 3 + column
			var label: Label = world.destinations[i].get_node("Name")
			_button(row, label.text, _walk_to.bind(i, places[i]))
	_button(box, "Volver", _visit.bind(SIGN)).grab_focus()


func _resident_name(index: int) -> String:
	return "Peek'" if index == 3 else world.destinations[index].get_node("Name").text


func _enter_home(index: int) -> void:
	_stop()
	_blend_view()
	_build(true, false, index)
	_save_visit()


func _neighbor_chat(index: int) -> void:
	var house: Node2D = world.destinations[index]
	var portrait: Sprite2D = world.residents[index]
	var reaction: Node2D = world.reactions[index]
	for trip: SocialWalk in outings:
		if index == trip.guest:
			reaction = trip.reaction
	reaction.show_topic(index, index in pending_thanks)
	var title: String = "Peek'" if index == 3 else house.get_node("Name").text
	var entry: Dictionary = GameContent.VOCABULARY[title]
	var chat: VBoxContainer = _open("")
	chat.get_child(0).hide()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = -18
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	chat.add_child(row)
	var portrait_box: VBoxContainer = VBoxContainer.new()
	row.add_child(portrait_box)
	var face: TextureRect = TextureRect.new()
	face.texture = portrait.texture
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(150, 98)
	portrait_box.add_child(face)
	AnimalPortrait.decorate(face, title).greet()
	_text(portrait_box, title + " · " + entry.spanish, 18)
	var lines: PackedStringArray = house.get_meta(CHAT_KEYS[atmosphere.period()])
	if atmosphere.period() == 2:
		panel.set_meta("night_visit", house.name)
		if (
			house.has_meta("heard_from")
			and StringName(house.get_meta("heard_from")) in night_visits
		):
			lines = house.get_meta("reply")
	for trip: SocialWalk in outings:
		if trip.visiting and index == trip.guest:
			lines = PackedStringArray([trip.remark])
		elif trip.visiting and index == trip.host:
			lines = PackedStringArray([trip.response])
	if index in pending_thanks:
		panel.set_meta("thanks", index)
		lines = house.get_meta("thanks_chat")
		if panel.has_meta("night_visit"):
			panel.remove_meta("night_visit")
	var speech: Label = Label.new()
	speech.custom_minimum_size.x = 620
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.add_theme_font_size_override("font_size", 24)
	speech.add_theme_color_override("font_color", Color("fff3ce"))
	speech.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(speech)
	var cue: Label = Label.new()
	cue.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	cue.add_theme_color_override("font_color", Color("f7cf7c"))
	cue.add_theme_font_size_override("font_size", 23)
	row.add_child(cue)
	_show_line(lines, 0, speech, cue)


func _show_line(lines: PackedStringArray, turn: int, speech: Label, cue: Label) -> void:
	speech.text = lines[turn]
	var advance: Callable = _finish_chat
	cue.text = "◆"
	if turn + 1 < lines.size():
		cue.text = "▼"
		advance = _show_line.bind(lines, turn + 1, speech, cue)
	panel.set_meta("advance", advance)
	speech.visible_characters = -1
	cue.modulate.a = 1.0
	if not AccessibilityManager.reduced_motion:
		speech.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		speech.visible_characters = 0
		cue.modulate.a = 0
		reading = speech.create_tween()
		reading.tween_property(
			speech, "visible_characters", speech.text.length(), speech.text.length() / 39.0
		)
		reading.tween_property(cue, "modulate:a", 1.0, 0.08)


func _finish_chat() -> void:
	if panel.has_meta("thanks"):
		pending_thanks.erase(panel.get_meta("thanks"))
	if panel.has_meta("night_visit"):
		var neighbor: StringName = panel.get_meta("night_visit")
		if neighbor not in night_visits:
			night_visits.append(neighbor)
	_close()


func _use_station(slot: int) -> void:
	if venue is NeighborRoom:
		venue.activate(slot)
		if venue.completed and entrance not in finished_homes:
			finished_homes.append(entrance)
			pending_thanks.append(entrance)
		return
	if venue.kind != 4 and slot > 0:
		var word: String = venue.words[slot - 1]
		var card: VBoxContainer = _open(word)
		var art: TextureRect = TextureRect.new()
		art.texture = venue.highlights[slot].texture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(260, 140)
		card.add_child(art)
		_text(card, GameContent.VOCABULARY[word].spanish + "   ◆", 24)
		panel.set_meta("advance", _close)
		if not AccessibilityManager.reduced_motion:
			art.pivot_offset = art.custom_minimum_size / 2
			var motion: Tween = art.create_tween()
			motion.set_trans(Tween.TRANS_SINE)
			motion.tween_property(art, "scale", Vector2.ONE, 0.23).from(Vector2.ONE * 0.83)
			match word:
				"k'áan", "ja'":
					var angle: float = 0.12 if word == "k'áan" else 0.43
					motion.tween_property(art, "rotation", angle, 0.34)
					motion.tween_property(art, "rotation", -angle * 0.6, 0.42)
					motion.tween_property(art, "rotation", 0.0, 0.34)
				"ich", "K'úum", "ja'as":
					motion.tween_property(art, "scale", Vector2(1.12, 0.89), 0.12)
					motion.tween_property(art, "scale", Vector2.ONE, 0.42).set_trans(
						Tween.TRANS_ELASTIC
					)
				_:
					motion.tween_property(art, "self_modulate", Color(1.3, 1.18, 1.02), 0.28)
					motion.tween_property(art, "self_modulate", Color.WHITE, 0.34)
		return
	match entrance:
		1:
			_play(slot + 1)
		MAYA_HOME:
			_play_house("Miis")
		COMAL:
			_play_kitchen("Kaax")
		ATELIER:
			_play_workshop("Áak")
		MARKET:
			_play_counting("Kay")


func _visit(index: int) -> void:
	_stop()
	if _following(index):
		var outing: SocialWalk = outings[index - FOLLOW_GUEST]
		if outing.guest >= 0:
			_neighbor_chat(outing.guest)
		return
	if _away(index):
		_enter_home(index)
		return
	if index in [0, 1, 2, EXIT_ROOM] or MAYA_HOME <= index and index < SIGN:
		_blend_view()
	if index >= DISCOVERY:
		var id: int = index - DISCOVERY
		if GladeProgress.STARS[id] not in progress.stars:
			progress.stars.append(GladeProgress.STARS[id])
			collected.append(finds[id])
			_save_visit()
			sparks[id].color = Color("ffd65b")
		var note: VBoxContainer = _open("Estrellas de la aldea  ·  %d/4" % collected.size())
		var picture: TextureRect = TextureRect.new()
		picture.texture = targets[id].get_node("Art").texture
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(240, 120)
		note.add_child(picture)
		_text(note, STORIES[id])
		if collected.size() == 4:
			_text(note, "¡Encontraste las cuatro estrellas!")
		_button(note, "Ver mapa", _map)
		_button(note, "Seguir explorando", _close).grab_focus()
		return
	if index >= STATION:
		_use_station(index - STATION)
		return
	if index == 1 or (index >= MAYA_HOME and index < SIGN):
		_build(true, false, index)
		_save_visit()
		return
	if index in [3, 4, 7] or 9 <= index and index < MAYA_HOME:
		_neighbor_chat(index)
		return
	match index:
		SIGN, 8:
			var options: VBoxContainer = _open("¿Adónde vamos?")
			_button(options, "Porche de Peek'", _walk_to.bind(3, places[3])).grab_focus()
			_button(
				options,
				"Plaza de la ceiba",
				_walk_to.bind(-1, _at(lane.get_node("PlazaTree")) + Vector2(0, 150))
			)
			_button(options, "Tienda de hechizos", _walk_to.bind(2, places[2]))
			_button(options, "Balcón de Miis", _travel.bind(MAYA_HOME))
			_button(options, "Cocina de Kaax", _travel.bind(COMAL))
			_button(options, "Taller de hechizos", _travel.bind(ATELIER))
			_button(options, "Tianguis", _travel.bind(MARKET))
			_button(options, "Bosque, monte y orilla", _neighbors)
			_button(options, "Seguir a pie", _close)
		0:
			_build(true)
			_save_visit()
		2:
			_build(true, true)
			_save_visit()
		COUNTER:
			_shop()
		5, 6, DECORATE_HOME:
			_decorate({5: 0, 6: 2, DECORATE_HOME: 1}[index])
		EXIT_ROOM:
			var door: Vector2 = places[entrance if venue != null else (2 if world.shopping else 0)]
			_build(false)
			hero.position = door if routes.clear_at(door) else routes.nearest(door)
			camera.position = _camera_target()
			_stop()
			_save_visit()


func _close() -> void:
	if profiles.active == 0:
		return
	if panel == null or not panel.has_meta("pause_walk"):
		_stop()
	_dismiss()


func _dismiss() -> void:
	if reading != null:
		reading.kill()
		reading = null
	var welcome: Node = ui.get_node_or_null("Welcome")
	if welcome != null:
		ui.remove_child(welcome)
		welcome.queue_free()
	if panel != null:
		panel.hide()
		panel.queue_free()
		panel = null
	if area >= 0:
		area = -1
		$World/Grid.queue_free()
		$World.remove_child($World/Grid)
		_refresh_paths(world.indoors)
		if not routes.clear_at(hero.position):
			hero.position = routes.nearest(hero.position)
		hero.show()
		status.show()
	ui.get_viewport().gui_release_focus()


func _open(title: String, pause_walk: bool = false) -> VBoxContainer:
	# El panel ya pausa _process. Conserva la ruta y la acción de llegada al consultar el mapa.
	if not pause_walk:
		_stop()
	_dismiss()
	panel = PanelContainer.new()
	if pause_walk:
		panel.set_meta("pause_walk", true)
	ui.add_child(panel)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("183e38")
	style.set_corner_radius_all(24)
	style.set_content_margin_all(24)
	style.border_color = Color("f7cf7c")
	style.set_border_width_all(4)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	box.add_theme_constant_override("separation", 12)
	_text(box, title, 29)
	return box


func _text(parent: Control, message: String, size_px: int = 21) -> void:
	var label: Label = Label.new()
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color("fff2ca"))
	label.add_theme_font_size_override("font_size", size_px)
	parent.add_child(label)


func _demo_catalog() -> void:
	if profiles.active != 2:
		return
	profiles.session.record_learning(MagicEconomy.design_words(), "practice", "glade_catalog_demo")
	_save_visit()
	_close()


func _guide() -> void:
	var box: VBoxContainer = _open(
		"Mi aventura" if profiles.active == 3 else "Mi aldea  ·  Prueba %d" % profiles.active, true
	)
	_text(
		box,
		"WASD o clic para caminar  ·  E para interactuar\nM para el mapa  ·  H para la hora  ·  O para el sonido"
	)
	_text(
		box,
		"Aprende palabras para ganar puntos mágicos.\nCompra hechizos en la tienda y decora tus espacios."
	)
	_button(box, "Guardar y seguir", _save_and_return).grab_focus()
	if profiles.active == 2:
		for word: String in MagicEconomy.design_words():
			if word not in profiles.session.words_learned:
				_button(box, "Probar catálogo completo", _demo_catalog)
				break
	var other: int = 2 if profiles.active == 1 else 1
	_button(box, "Cambiar al perfil %d" % other, _switch.bind(other))
	if (
		profiles.active != 3
		and GameManager.session.has_finished_adventure()
		and not GameManager.load_failed
	):
		_button(box, "Mi aventura", _confirm_adventure)
	_button(box, "Guardar y salir", GameManager.quit_game)
	_button(box, "Volver", _close)


func _confirm_adventure() -> void:
	var box: VBoxContainer = _open("Mi aventura")
	_text(
		box, "Usarás tus puntos y diseños de la historia.\nLas compras se guardarán en tu partida."
	)
	_button(box, "Volver", _guide).grab_focus()
	_button(box, "Usar mi partida", _switch.bind(3))


func _shop(page: int = 0) -> void:
	var session: GameSession = profiles.session
	if session.prepare_sharing_corner():
		_save_visit()
	var box: VBoxContainer = _open("Hechizos  ·  %d puntos mágicos" % points)
	panel.set_meta("shop", page)
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(tabs)
	for index: int in SpellShelf.TABS.size():
		var tab: Button = _button(tabs, SpellShelf.TABS[index], _shop.bind(index))
		tab.toggle_mode = true
		tab.set_pressed_no_signal(index == page)
		if index == page:
			tab.grab_focus()
	var shelf: SpellShelf = SpellShelf.new()
	box.add_child(shelf)
	shelf.populate(session, page)
	shelf.purchased.connect(_buy)
	var tip: String = "Una compra, todas las copias que quieras."
	if not session.economy.built:
		tip = "Compra mayak y chich. Coloca la mesa fuerte."
	elif page == 2:
		tip = "Cada atributo sirve para todos los objetos compatibles."
	_text(box, tip, 19)
	_button(box, "Volver", _close)


func _buy(word: String) -> void:
	if not world.shopping or _near() != COUNTER or panel == null or not panel.has_meta("shop"):
		return
	var page: int = panel.get_meta("shop")
	if word not in SpellShelf.words_for(page):
		return
	var session: GameSession = profiles.session
	if not MagicEconomy.can_purchase(
		session.economy, word, session.words_learned, session.magic_points
	):
		return
	if SpellShelf.needs_review(session, word):
		_review(word, page)
		return
	var previous: Dictionary = session.economy.duplicate(true)
	var balance: int = session.magic_points
	if not session.purchase_design(word):
		return
	if not _save_visit():
		session.economy = previous
		session.magic_points = balance
		notice.text = "Compra cancelada · Reintentar guardado"
		return
	_shop(page)


func _review(word: String, page: int) -> void:
	var box: VBoxContainer = _open("¿Cómo se dice en maya?")
	panel.set_meta("review", word)
	var art: TextureRect = TextureRect.new()
	art.texture = (
		SpellShelf.ATTRIBUTES[word]
		if page == 2
		else SpellShelf.texture(CombinationCatalog.key(word))
	)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(230, 150)
	box.add_child(art)
	_text(box, SpellShelf.translation(word))
	var options: Array[String] = SpellShelf.words_for(page)
	options.erase(word)
	options.shuffle()
	options.resize(2)
	options.append(word)
	options.shuffle()
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	for answer: String in options:
		var choice: Button = _button(row, answer, _review_answer.bind(word, answer, page))
		if answer == options[0]:
			choice.grab_focus()
	var feedback: Label = Label.new()
	feedback.name = "Feedback"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.text = "Practicar es gratis"
	box.add_child(feedback)
	_button(box, "Volver", _shop.bind(page))


func _review_answer(word: String, answer: String, page: int) -> void:
	if panel == null or panel.get_meta("review", "") != word or _near() != COUNTER:
		return
	if answer != word:
		var feedback: Label = panel.get_child(0).get_node("Feedback")
		feedback.text = "Busca «%s» y vuelve a intentar" % word
		return
	progress.reviewed.append(word)
	profiles.session.record_learning([word], "recognition", "shop/" + word, true, 0, {}, false)
	_save_visit()
	_shop(page)


func _answer(
	word: String,
	phase: String,
	context: String,
	supported: bool,
	mistakes: int,
	evidence: Dictionary
) -> void:
	_answers([word], phase, context, supported, mistakes, evidence)


func _answers(
	words: Array[String],
	phase: String,
	context: String,
	supported: bool,
	mistakes: int,
	evidence: Dictionary
) -> void:
	var session: GameSession = profiles.session
	var before: int = points
	if profiles.active == 3:
		GameManager.record_learning(words, phase, context, supported, mistakes, evidence)
	else:
		session.record_learning(words, phase, context, supported, mistakes, evidence)
		_save_visit()
	earned += points - before
	clean = clean and mistakes == 0


func _finish_practice(activity: String) -> void:
	var paths: bool = activity == "paths"
	var hint: bool = practice.used_route_hint if paths else practice.used_hint
	if activity == "counting":
		clean = practice.clean_round
	bonus = progress.finish(activity, not hint, clean)
	profiles.session.magic_points += bonus
	var saved: bool = _save_visit()
	if activity == "counting":
		Celebration.garden_results(practice.completion, practice.guests, bonus, points, saved)
	elif activity in ["kitchen", "workshop"]:
		Celebration.order_results(
			activity, practice.completion, practice.challenges, earned, bonus, points, saved
		)
	elif activity == "house":
		Celebration.house_results(
			practice.completion, practice.objects, earned, bonus, points, saved
		)
	else:
		Celebration.results(
			practice.completion_overlay, practice.practice_team, earned, bonus, points, saved
		)


func _play_counting(host: String = "") -> void:
	var game: Node2D = COUNTING.instantiate()
	game.host = host
	game.previous_targets = previous_targets
	_start_practice(game, "counting", "world4_level2", host, _play_counting.bind(host))
	previous_targets = game._session.targets(game.content).duplicate()


func _play_workshop(host: String = "") -> void:
	var game: Node2D = WORKSHOP.instantiate()
	game.host = host
	game.previous_noun = previous_noun
	_start_practice(game, "workshop", "world3_level1", host, _play_workshop.bind(host))
	previous_noun = game.challenges[0].noun


func _play_kitchen(host: String = "") -> void:
	var game: Node2D = KITCHEN.instantiate()
	game.host = host
	game.previous_food = previous_food
	_start_practice(game, "kitchen", "world4_level1", host, _play_kitchen.bind(host))
	previous_food = game.challenges[0].food


func _play_house(host: String = "") -> void:
	var room_game: Node2D = HOUSE.instantiate()
	room_game.host = host
	room_game.previous_order = house_order
	_start_practice(room_game, "house", "world2_level1", host, _play_house.bind(host))
	house_order = room_game.round_order.duplicate()


func _play(level: int = 1, host: String = "") -> void:
	var paths: GridPathLevel = PATHS[level - 1].instantiate() as GridPathLevel
	path_deck.history = progress
	paths.practice_layout = path_deck.draw(level)
	paths.practice_team = path_deck.team(PATHS, host, profiles.session)
	paths.level_title = "Aldea · " + PATH_NAMES[level - 1]
	paths.completion_next_text = "Volver a la aldea"
	_start_practice(paths, "paths", "world1_level%d" % level, host, _play.bind(level, host))


func _start_practice(
	game: Node2D, activity: String, music: String, host: String, replay: Callable
) -> void:
	if world.visible:
		_blend_view()
	_close()
	atmosphere.set_practice(true, music)
	world.hide()
	get_window().content_scale_aspect = original_aspect
	camera.enabled = false
	get_viewport().canvas_transform = Transform2D.IDENTITY
	$Hud.hide()
	practice = game
	practice.free_practice = true
	earned = 0
	bonus = 0
	clean = true
	practice.practice_finished.connect(_finish_practice.bind(activity), CONNECT_ONE_SHOT)
	if activity != "counting":
		practice.practice_answer.connect(
			_answers if activity in ["kitchen", "workshop"] else _answer
		)
	practice.practice_closed.connect(
		_return_from_practice.bind(host, replay, activity), CONNECT_ONE_SHOT
	)
	_save_visit()
	add_child(practice)


func _return_from_practice(
	completed: bool, repeat: bool, host: String, replay: Callable, activity: String
) -> void:
	practice.queue_free()
	practice = null
	if repeat:
		replay.call_deferred()
		return
	_blend_view()
	atmosphere.set_practice(false)
	world.show()
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	camera.enabled = true
	$Hud.show()
	_stop()
	if completed:
		var target: Sprite2D = world.destinations[1].get_node("Art")
		match activity:
			"workshop":
				target = world.destinations[ATELIER].get_node("Art")
			"counting":
				target = world.destinations[MARKET].get_node("Art")
			"house":
				target = world.residents[4]
			"kitchen":
				target = world.residents[7]
		if venue != null:
			var slot: int = venue.station_at(hero.position, false)
			target = venue.highlights[maxi(slot, 0)]
		Celebration.welcome(ui, host, earned + bonus, target, activity)


func _decorate(a: int) -> void:
	var box: VBoxContainer = _open("Elige y coloca con un clic")
	area = a
	brush = unlocked[0] if not unlocked.is_empty() else -1
	camera.zoom = Vector2.ONE
	hero.hide()
	status.hide()
	camera.position = plots[a].get_center().clamp(Vector2(640, 360), Vector2(960, 600))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	panel.offset_top = 10
	panel.offset_bottom = 10
	panel.grow_vertical = Control.GROW_DIRECTION_END
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	object_picker = OptionButton.new()
	variant_picker = OptionButton.new()
	for picker: OptionButton in [object_picker, variant_picker]:
		picker.custom_minimum_size = Vector2(202, 48)
		picker.add_theme_font_size_override("font_size", 20)
		picker.get_popup().add_theme_font_size_override("font_size", 20)
		row.add_child(picker)
	for item: int in unlocked:
		var key: String = GladeProgress.ITEMS[item]
		if key.ends_with("|"):
			object_picker.add_item(SpellShelf.name_for(item), item)
	object_picker.item_selected.connect(_select_object)
	variant_picker.item_selected.connect(_select_variant)
	_button(row, "Retirar", _choose.bind(-1))
	_button(row, "Listo", _close)
	if object_picker.item_count > 0:
		_select_object(0)
	else:
		object_picker.hide()
		variant_picker.hide()
		_choose(-1)
	var grid: Node2D = Node2D.new()
	grid.name = "Grid"
	world.add_child(grid)
	grid.z_index = 1
	grid.z_as_relative = false
	for x: int in int(plots[a].size.x / 70):
		for y: int in int(plots[a].size.y / 70):
			var tile: Polygon2D = Polygon2D.new()
			tile.position = plots[a].position + Vector2(x, y) * 70
			tile.polygon = PackedVector2Array(
				[Vector2(2, 2), Vector2(68, 2), Vector2(68, 68), Vector2(2, 68)]
			)
			tile.color = Color(1, 1, 0.86, 0.24)
			grid.add_child(tile)


func _select_object(index: int) -> void:
	var noun: String = GladeProgress.ITEMS[object_picker.get_item_id(index)].get_slice("|", 0)
	variant_picker.clear()
	var base: int = 0
	for item: int in unlocked:
		var key: String = GladeProgress.ITEMS[item]
		if key.get_slice("|", 0) != noun:
			continue
		var attribute: String = key.get_slice("|", 1)
		var label: String = (
			"Original" if attribute.is_empty() else SpellShelf.translation(attribute)
		)
		if attribute.is_empty() or (not profiles.session.economy.built and item == 1):
			base = variant_picker.item_count
		variant_picker.add_item(label, item)
	variant_picker.select(base)
	_select_variant(base)


func _select_variant(index: int) -> void:
	_choose(variant_picker.get_item_id(index))


func _choose(i: int) -> void:
	brush = i
	if i < 0:
		object_picker.select(-1)
		variant_picker.hide()
	else:
		variant_picker.show()
	var title: Label = panel.get_child(0).get_child(0) as Label
	title.text = "Haz clic para retirar" if i < 0 else "Colocar   ·   " + SpellShelf.name_for(i)


func _paint(point: Vector2) -> void:
	var rect: Rect2 = plots[area]
	if not rect.has_point(point):
		return
	var center: Vector2 = (
		rect.position + ((point - rect.position) / 70).floor() * 70 + Vector2(35, 35)
	)
	var cell: Vector2i = Vector2i(((point - rect.position) / 70).floor())
	if not progress.place(area, cell, brush, unlocked):
		return
	if furniture[area].has(center):
		var old: Node = actors.get_node("Piece%d_%d_%d" % [area, center.x, center.y])
		actors.remove_child(old)
		old.queue_free()
		furniture[area].erase(center)
	if brush >= 0:
		furniture[area][center] = brush
		_place_sprite(area, center)
		profiles.session.confirm_sharing_corner(GladeProgress.ITEMS[brush])
	_save_visit()


func _prepare_finds() -> void:
	for spark: Polygon2D in sparks:
		if is_instance_valid(spark):
			spark.queue_free()
	sparks.clear()
	finds.clear()
	collected.clear()
	targets = [
		world.forest.get_node("Log1"),
		world.heights.get_node("Ruin0"),
		world.shore.get_node("Canoe1"),
		world.south.get_node("Laundry0")
	]
	for target: Node2D in targets:
		var point: Vector2 = routes.nearest(_at(target) + Vector2(0, 90))
		if GladeProgress.STARS[finds.size()] in progress.stars:
			collected.append(point)
		finds.append(point)
		var spark: Polygon2D = Polygon2D.new()
		spark.polygon = GladeMap.star()
		spark.position = _at(target) + Vector2(55, -65)
		spark.scale = Vector2.ONE * 2
		spark.z_index = 4000
		var outline: Polygon2D = Polygon2D.new()
		outline.polygon = spark.polygon
		outline.scale = Vector2.ONE * 1.35
		outline.color = Color("805023")
		outline.show_behind_parent = true
		spark.add_child(outline)
		spark.color = Color("ffd65b") if point in collected else Color("fffbe0")
		actors.add_child(spark)
		sparks.append(spark)


func _map() -> void:
	if world.indoors or area >= 0 or practice != null:
		return
	var box: VBoxContainer = _open("Mi aldea   ·   Estrellas %d/4" % collected.size(), true)
	panel.set_meta("atlas", true)
	var atlas: GladeMap = GladeMap.new()
	box.add_child(atlas)
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	var caption: Label = Label.new()
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.add_theme_color_override("font_color", Color("fff2ca"))
	caption.add_theme_font_size_override("font_size", 20)
	row.add_child(caption)
	atlas.setup(world, hero.position, collected, caption)
	for trip: SocialWalk in outings:
		if trip.guest >= 0:
			atlas.add_guest(
				FOLLOW_GUEST + trip.circuit,
				trip.feet,
				trip.figure.texture,
				_resident_name(trip.guest)
			)
	atlas.selected.connect(_travel)
	_button(row, "Volver", _close).grab_focus()
	caption.text = "El punto rojo eres tú. Elige un destino para caminar hasta allí."
	var clues: PackedStringArray = []
	for i: int in finds.size():
		if not finds[i] in collected:
			clues.append(CLUES[i])
	_text(
		box,
		"     /     ".join(clues) if not clues.is_empty() else "¡Encontraste las cuatro estrellas!",
		18
	)


func _travel(index: int) -> void:
	if _following(index):
		var trip: SocialWalk = outings[index - FOLLOW_GUEST]
		if trip.guest >= 0:
			_walk_to(index, trip.meeting_point(routes))
	elif index == -1:
		_walk_to(-1, _at(lane.get_node("PlazaTree")) + Vector2(0, 150))
	else:
		_walk_to(index, places[index])


func _clock() -> void:
	var box: VBoxContainer = _open("Hora de la aldea", true)
	_text(box, "Elige la luz exterior o deja que el día avance.")
	for i: int in atmosphere.PERIODS.size():
		_button(box, atmosphere.PERIODS[i], _select_time.bind(i))
	_button(box, "Automático · %.1f min" % (atmosphere.cycle_seconds / 60.0), _select_time.bind(4))
	_button(box, "Volver", _close).grab_focus()


func _select_time(index: int) -> void:
	atmosphere.choose(index)
	_save_visit()
	_close()


func _sound_icon() -> void:
	sound.icon = SoundPanel.MUTED if AudioManager.muted else SoundPanel.SPEAKER
	sound.tooltip_text = "En silencio · Sonido (O)" if AudioManager.muted else "Sonido (O)"


func _sound() -> void:
	_dismiss()
	var settings: SoundPanel = SOUND_PANEL.instantiate()
	panel = settings
	settings.closed.connect(_close)
	ui.add_child(settings)


func _save_visit() -> bool:
	if profiles.active == 0:
		return false
	progress.room = ("shop" if world.shopping else "home") if world.indoors else "outside"
	progress.location = hero.position
	if venue != null:
		progress.room = "outside"
		progress.location = places[entrance]
	progress.automatic = atmosphere.automatic
	progress.phase = atmosphere.phase if atmosphere.automatic else atmosphere.target
	save_timer = 0
	var ok: bool = profiles.save()
	notice.visible = not ok
	if not ok:
		notice.text = "Sin guardar · Reintentar"
	return ok


func save_before_quit() -> bool:
	if profiles.active == 0:
		return true
	if not _save_visit():
		if practice != null:
			for control: Control in [status, clock, sound, trails_map, prompt]:
				control.hide()
			$Hud.show()
		return false
	return true


func _retry() -> void:
	if _save_visit() and practice != null:
		$Hud.hide()


func _save_and_return() -> void:
	if _save_visit():
		_close()


func _switch(index: int) -> void:
	if profiles.active != 0 and not _save_visit():
		return
	if not (
		(
			not GameManager.load_failed
			and profiles.use_adventure(GameManager.session, GameManager.save_glade)
		)
		if index == 3
		else profiles.open(index)
	):
		_failed_load(index)
		return
	_close()
	_restore_profile()


func _failed_load(index: int) -> void:
	var box: VBoxContainer = _open("Perfil no disponible")
	_text(box, "No se pudo abrir el perfil %d. Se conservó la partida." % index)
	_button(box, "Reintentar", _switch.bind(index)).grab_focus()
	if profiles.active > 0:
		_button(box, "Volver", _close)
	else:
		_button(box, "Abrir perfil %d" % (3 - index), _switch.bind(3 - index))
		_button(box, "Salir", GameManager.quit_game)


func _restore_profile() -> void:
	finished_homes.clear()
	pending_thanks.clear()
	for trip: SocialWalk in outings:
		trip.reset(world)
		trip.turn = 0
		trip.wait_time = 9.0 + trip.circuit * 7.0
	night_visits.clear()
	previous_noun = ""
	previous_targets.clear()
	previous_food = ""
	house_order.clear()
	save_timer = 0
	notice.hide()
	plots = world.plots()
	for i: int in furniture.size():
		furniture[i].clear()
		for cell: Vector2i in progress.cells[i]:
			var center: Vector2 = plots[i].position + Vector2(cell) * 70 + Vector2(35, 35)
			furniture[i][center] = progress.cells[i][cell]
	atmosphere.phase = progress.phase
	atmosphere.choose(4 if progress.automatic else roundi(progress.phase) % 4)
	_build(progress.room != "outside", progress.room == "shop")
	if progress.location.is_finite() and world.bounds().has_point(progress.location):
		hero.position = (
			progress.location
			if routes.clear_at(progress.location)
			else routes.nearest(progress.location)
		)
	camera.position = _camera_target()
	_stop()
