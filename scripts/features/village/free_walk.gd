extends Node2D

const GladeRoutes = preload("res://scripts/features/village/glade_routes.gd")
const PATHS: PackedScene = preload("res://scenes/worlds/world1/level1_caminos_blancos.tscn")
const ITEMS: Array[String] = ["silla", "mesa", "hamaca_bonita"]
const WORDS: Array[String] = ["K'áanche' · Silla", "Mayak · Mesa", "K'áan · Hamaca"]
const PRICE: Array[int] = [0, 15, 25]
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
const DISCOVERY: int = 23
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
const REST: int = 22
var seats: Array[StaticBody2D] = []
var seat: StaticBody2D
var resting: bool = false
const SIGN: int = 18
const EXIT_ROOM: int = 19
const COUNTER: int = 21
const DECORATE_HOME: int = 20
@onready var camera: Camera2D = $World/Camera
@onready var ui: Control = $Hud/Interface
var original_aspect: Window.ContentScaleAspect
var hammock: Texture2D
var hero: KalinWalker
var routes: GladeRoutes = GladeRoutes.new()
var marker: Line2D
var held_at_click: Vector2 = Vector2.ZERO
var pending: int = -1
var seeds: int = 15
var unlocked: Array[int] = [0]
var furniture: Array[Dictionary] = [{}, {}, {}]
var area: int = -1
var brush: int = 0
var panel: PanelContainer
var status: Button
var prompt: Button
var practice: GridPathLevel
var elapsed: float = 0
var places: Array[Vector2] = []


func _exit_tree() -> void:
	get_window().content_scale_aspect = original_aspect


func _ready() -> void:
	original_aspect = get_window().content_scale_aspect
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var base: Image = preload("res://Arte/aldea/uso/hamaca_bonita.svg").get_image()
	var cloth: Image = preload("res://Arte/aldea/uso/hamaca_frente_bonita.svg").get_image()
	base.blend_rect(cloth, Rect2i(Vector2i.ZERO, cloth.get_size()), Vector2i.ZERO)
	hammock = ImageTexture.create_from_image(base)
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
	prompt = _button(ui, "", _interact)
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_build(false)


func _button(parent: Control, title: String, action: Callable) -> Button:
	var b: Button = Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(148, 46)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _sprite(path: String, at: Vector2, height: float) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load("res://Arte/" + path + ".svg")
	sprite.scale = Vector2.ONE * height / sprite.texture.get_height()
	sprite.offset.y = -sprite.texture.get_height() * 0.5
	sprite.position = at
	actors.add_child(sprite)
	return sprite


func _build(inside: bool, shop: bool = false) -> void:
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
		if not world.shopping and inside == (a == 1):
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
	if not world.shopping:
		pieces = furniture
	routes.build(world.bounds(), pieces, inside, obstacles, world.pond_bounds())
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
	var s: Sprite2D = _sprite("aldea/uso/" + ITEMS[item], point + Vector2(0, 26), 52)
	if item == 2:
		s.texture = hammock
	s.name = "Piece%d_%d_%d" % [a, point.x, point.y]
	s.scale.x = minf(s.scale.x, 67.0 / s.texture.get_width())


func _seat_point(item: StaticBody2D) -> Vector2:
	return _at(item.get_node("Approach"))


func _approach_seat(item: StaticBody2D) -> void:
	_walk_to(REST, _seat_point(item))
	if pending == REST:
		seat = item


func _near() -> int:
	if resting:
		return REST
	if world.indoors:
		if hero.position.distance_to(world.exit_point()) < 55:
			return EXIT_ROOM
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
	for i: int in places.size():
		var d: float = places[i].distance_to(hero.position)
		if d < distance:
			best = i
			distance = d
	return best


func _process(delta: float) -> void:
	atmosphere.advance(
		delta, hero.position, panel != null or area >= 0, AccessibilityManager.reduced_motion
	)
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
	status.text = "  %d semillas   ·   Ayuda  " % seeds
	if panel != null or area >= 0:
		prompt.hide()
		return
	if not AccessibilityManager.reduced_motion:
		elapsed += delta

	world.animate_cat(elapsed)
	places[4] = world.approach(4)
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
		if destination >= DISCOVERY:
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
	if index >= DISCOVERY:
		return "E  ·  Mirar de cerca"
	if index == REST:
		return "E  ·  Levantarse" if resting else "E  ·  Descansar"
	if index >= 9 and index < SIGN:
		return "E  ·  Hablar con " + world.destinations[index].get_node("Name").text
	if index >= SIGN:
		index -= 9
	return (
		"E  ·  "
		+ [
			"Entrar",
			"Jugar",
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


func _unhandled_input(event: InputEvent) -> void:
	if practice != null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F3 and OS.is_debug_build():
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
		for body: StaticBody2D in [signpost, porch]:
			var art: Sprite2D = body.get_node("Art")
			if art.get_rect().has_point(art.to_local(actors.to_global(point))):
				_walk_to(SIGN if body == signpost else 3, _at(body.get_node("Approach")))
				return
		for door: String in ["Balcony", "Kitchen"]:
			var facade: Sprite2D = world.south.get_node(door + "/Art")
			if facade.get_rect().has_point(facade.to_local(actors.to_global(point))):
				var resident: int = 4 if door == "Balcony" else 7
				_walk_to(resident, places[resident])
				return
		for i: int in places.size():
			var art: Sprite2D = world.destinations[i].get_node("Art")
			if (
				point.distance_to(places[i]) < 26
				or (
					i >= 9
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
	else:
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


func _visit(index: int) -> void:
	_stop()
	if index >= DISCOVERY:
		var id: int = index - DISCOVERY
		if not finds[id] in collected:
			collected.append(finds[id])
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
	if index >= 9 and index < SIGN:
		var title: Label = world.destinations[index].get_node("Name")
		var chat: VBoxContainer = _open(title.text)
		_text(chat, world.destinations[index].get_meta("greeting"))
		_button(chat, "Explorar senderos", _neighbors).grab_focus()
		_button(
			chat,
			"Volver a la ceiba",
			_walk_to.bind(-1, _at(lane.get_node("PlazaTree")) + Vector2(0, 150))
		)
		_button(chat, "Hasta luego", _close)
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
			_button(options, "Balcón de Miis", _walk_to.bind(4, places[4]))
			_button(options, "Cocina de Kaax", _walk_to.bind(7, places[7]))
			_button(options, "Bosque, monte y orilla", _neighbors)
			_button(options, "Seguir a pie", _close)
		0:
			_build(true)
		1:
			_play()
		2:
			_build(true, true)
		COUNTER:
			_shop()
		7:
			var kitchen: VBoxContainer = _open("Kaax   ·   Gallina")
			_text(
				kitchen, "¡Ya está caliente el comal!\n¿Me ayudas a encontrar el camino al mercado?"
			)
			_button(kitchen, "Jugar Caminos Blancos   ·   +25", _play).grab_focus()
			_button(kitchen, "Hasta luego", _close)
		3, 4:
			var box: VBoxContainer = _open("Peek'   ·   Perro" if index == 3 else "Miis   ·   Gato")
			_text(
				box,
				(
					"¿Me ayudas a encontrar el camino a casa?"
					if index == 3
					else "Me encanta dormir en una hamaca.\n¿Ya visitaste la cocina de Kaax al este?"
				)
			)
			_button(box, "Jugar Caminos Blancos   ·   +25", _play)
			_button(box, "Hasta luego", _close)
		5, 6, DECORATE_HOME:
			_decorate({5: 0, 6: 2, DECORATE_HOME: 1}[index])
		EXIT_ROOM:
			var door: Vector2 = places[2 if world.shopping else 0]
			_build(false)
			hero.position = door if routes.clear_at(door) else routes.nearest(door)
			camera.position = _camera_target()
			_stop()


func _close() -> void:
	if panel == null or not panel.has_meta("pause_walk"):
		_stop()
	_dismiss()


func _dismiss() -> void:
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


func _guide() -> void:
	var box: VBoxContainer = _open("Un paseo por la aldea")
	_text(
		box,
		"Camina con las flechas o WASD. Usa E cerca de un lugar.\nTambién puedes hacer clic en casas, letreros y animales.\n\nDescansa en una banca o hamaca. Camina para levantarte.\nJuega en el portal para ganar 25 semillas.\nCompra un hechizo una vez y úsalo todas las veces que quieras.\n\nPrototipo sin guardado · Esc cierra los paneles."
	)
	_button(box, "Explorar", _close).grab_focus()


func _shop() -> void:
	var box: VBoxContainer = _open("Hechizos   ·   %d semillas" % seeds)
	_text(box, "Aprende una vez y crea todas las copias que quieras.")
	for i: int in ITEMS.size():
		var b: Button = _button(
			box,
			WORDS[i] + "     " + ("Aprendido" if i in unlocked else "%d semillas" % PRICE[i]),
			_buy.bind(i)
		)
		b.icon = hammock if i == 2 else load("res://Arte/aldea/uso/" + ITEMS[i] + ".svg")
		b.add_theme_constant_override("icon_max_width", 68)
		b.disabled = i in unlocked or seeds < PRICE[i]
	_button(box, "Cerrar el catálogo", _close).grab_focus()


func _buy(i: int) -> void:
	if not world.shopping or _near() != COUNTER or panel == null:
		return
	if i not in unlocked and seeds >= PRICE[i]:
		seeds -= PRICE[i]
		unlocked.append(i)
		_shop()


func _play() -> void:
	_close()
	atmosphere.set_practice(true)
	world.hide()
	get_window().content_scale_aspect = original_aspect
	camera.enabled = false
	get_viewport().canvas_transform = Transform2D.IDENTITY
	$Hud.hide()
	practice = PATHS.instantiate() as GridPathLevel
	practice.free_practice = true
	practice.completion_next_text = "Volver a la aldea"
	practice.completion_summary = "¡Ganaste 25 semillas para tus hechizos!"
	practice.practice_closed.connect(_return_from_paths, CONNECT_ONE_SHOT)
	add_child(practice)


func _return_from_paths(completed: bool, repeat: bool) -> void:
	if completed:
		seeds += 25
	practice.queue_free()
	practice = null
	if repeat:
		_play.call_deferred()
		return
	atmosphere.set_practice(false)
	world.show()
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	camera.enabled = true
	$Hud.show()
	_stop()


func _decorate(a: int) -> void:
	var box: VBoxContainer = _open("Elige y coloca con un clic")
	area = a
	brush = 0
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
	for i: int in unlocked:
		_button(row, WORDS[i], _choose.bind(i))
	_button(row, "Retirar", _choose.bind(-1))
	_button(row, "Listo", _close)
	_choose(0)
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


func _choose(i: int) -> void:
	brush = i
	var title: Label = panel.get_child(0).get_child(0) as Label
	title.text = "Haz clic para retirar" if i < 0 else "Colocar   ·   " + WORDS[i]


func _paint(point: Vector2) -> void:
	var rect: Rect2 = plots[area]
	if not rect.has_point(point):
		return
	var center: Vector2 = (
		rect.position + ((point - rect.position) / 70).floor() * 70 + Vector2(35, 35)
	)
	if furniture[area].has(center):
		var old: Node = actors.get_node("Piece%d_%d_%d" % [area, center.x, center.y])
		actors.remove_child(old)
		old.queue_free()
		furniture[area].erase(center)
	if brush >= 0:
		furniture[area][center] = brush
		_place_sprite(area, center)


func _prepare_finds() -> void:
	for spark: Polygon2D in sparks:
		if is_instance_valid(spark):
			spark.queue_free()
	sparks.clear()
	finds.clear()
	targets = [
		world.forest.get_node("Log1"),
		world.heights.get_node("Ruin0"),
		world.shore.get_node("Canoe1"),
		world.south.get_node("Laundry0")
	]
	for target: Node2D in targets:
		var point: Vector2 = routes.nearest(_at(target) + Vector2(0, 90))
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
	atlas.selected.connect(_travel)
	_button(row, "Volver", _close).grab_focus()
	caption.text = "El punto rojo eres tú. Elige una casa para caminar hasta allí."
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
	if index == -1:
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
