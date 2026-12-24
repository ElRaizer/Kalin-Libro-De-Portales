extends Control

signal selected(index: int)

const ORIGIN: Vector2 = Vector2(-3840, -1536)
const EXTENT: Vector2 = Vector2(7680, 3584)
const INK: Color = Color("18463e")
var terrain: Node2D
var player: Vector2
var stamps: Array[Vector2] = []
var caption: Label
var pins: Array[Button] = []


func project(point: Vector2) -> Vector2:
	return (point - ORIGIN) * custom_minimum_size / EXTENT


func setup(world: Node2D, at: Vector2, found: Array[Vector2], info: Label) -> void:
	terrain = world
	player = at
	stamps = found
	caption = info
	custom_minimum_size = Vector2(1040, 446)
	var titles: Array[String] = [
		"Casa de Kalin", "Santuario de los caminos", "Tienda", "Peek'", "Miis", "", "", "Kaax"
	]
	for i: int in world.destinations.size():
		if i in [5, 6, 8]:
			continue
		var house: Node2D = world.destinations[i]
		var title: String
		if house.has_meta("activity"):
			title = house.get_meta("activity")
		else:
			title = titles[i] if i < 8 else house.get_node("Name").text
		_pin(i, house, title)
	_pin(-1, world.lane.get_node("PlazaTree"), "Ceiba de la plaza")
	var overlay: Control = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.draw.connect(_draw_player.bind(overlay))


func _pin(index: int, house: Node2D, title: String) -> void:
	var art: Sprite2D = house.get_node("Art")
	var button: Button = Button.new()
	button.flat = true
	button.icon = art.texture
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.tooltip_text = title
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	button.size = Vector2(54, 52)
	button.position = (project(terrain.to_local(house.global_position)) - Vector2(27, 42)).clamp(
		Vector2.ZERO, custom_minimum_size - button.size
	)
	# Separa las tres fachadas del patio para que cada una tenga un área propia.
	if index in [4, 7]:
		button.position.y -= 56
	if index == 0:
		button.position.x -= 12
	elif index == 2:
		button.position.x += 12
	button.pressed.connect(selected.emit.bind(index))
	button.mouse_entered.connect(_describe.bind(title))
	button.focus_entered.connect(_describe.bind(title))
	add_child(button)
	pins.append(button)


func _describe(title: String) -> void:
	caption.text = "Caminar a " + title


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("bedb88"))
	for region: Node2D in terrain.regions:
		for node: Node in region.get_node("Ground").get_children():
			if node is ReferenceRect:
				draw_rect(
					Rect2(
						project(terrain.to_local(node.global_position)), node.size * size / EXTENT
					),
					Color("4ebfc2")
				)
			elif node is Line2D and node.width >= 70:
				var line: PackedVector2Array = []
				for point: Vector2 in node.points:
					line.append(project(terrain.to_local(node.to_global(point))))
				draw_polyline(line, Color("ffedb9"), node.width * size.x / EXTENT.x, true)
		for plant: Node in region.get_children():
			if (
				plant is StaticBody2D
				and "/flora/" in plant.scene_file_path
				and plant.get_node("Art").texture.get_height() > 180
			):
				var center: Vector2 = project(terrain.to_local(plant.global_position))
				if Rect2(Vector2(12, 20), size - Vector2(24, 32)).has_point(center):
					draw_circle(center, 9, Color("579660"))
					draw_circle(center - Vector2(2, 4), 7, Color("83bb58"))
	for pond: Rect2 in terrain.pond_bounds():
		draw_rect(
			Rect2(project(pond.position), pond.size * size / EXTENT + Vector2.ONE), Color("4ebfc2")
		)
	for pin: Button in pins:
		draw_circle(pin.position + pin.size / 2, 24, Color("fff5d4"))
	for point: Vector2 in stamps:
		var location: Vector2 = project(point)
		draw_circle(location, 12, INK)
		_stamp(location)
	_zone("Bosque", Vector2(95, 25))
	_zone("Monte", Vector2(515, 25))
	_zone("Orilla", Vector2(977, 25))
	_zone("Barrio", Vector2(510, 432))


func _zone(title: String, at: Vector2) -> void:
	var font: Font = get_theme_default_font()
	var start: Vector2 = (
		at - Vector2(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x / 2, 0)
	)
	draw_string_outline(font, start, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 6, Color("fff5d4"))
	draw_string(font, start, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)


func _draw_player(overlay: Control) -> void:
	var here: Vector2 = project(player)
	for point: Vector2 in stamps:
		if here.distance_to(project(point)) < 23:
			here.y += 23
			break
	overlay.draw_circle(here, 12, INK)
	overlay.draw_circle(here, 9, Color.WHITE)
	overlay.draw_circle(here, 7, Color("d63c46"))


func _stamp(location: Vector2) -> void:
	var shape: PackedVector2Array = star()
	for i: int in shape.size():
		shape[i] += location
	draw_colored_polygon(shape, Color("ffd264"))


static func star() -> PackedVector2Array:
	var shape: PackedVector2Array = []
	for i: int in 10:
		shape.append(Vector2.from_angle(i * TAU / 10 - PI / 2) * (10 if i % 2 == 0 else 5))
	return shape


func add_guest(id: int, point: Vector2, portrait: Texture2D, title: String) -> void:
	var badge: Button = Button.new()
	badge.name = "Guest%d" % id
	badge.tooltip_text = title + " · De paseo"
	badge.icon = portrait
	badge.expand_icon = true
	badge.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.size = Vector2(44, 44)
	var origin: Vector2 = project(point)
	var at: Vector2 = origin
	var closest: float = INF
	for y: int in range(-4, 5):
		for x: int in range(-4, 5):
			var candidate: Vector2 = (origin + Vector2(x, y) * 26.0 - badge.size / 2).clamp(
				Vector2.ZERO, custom_minimum_size - badge.size
			)
			var cost: float = (candidate + badge.size / 2).distance_squared_to(origin)
			if cost >= closest:
				continue
			var available: bool = true
			for pin: Button in pins:
				if Rect2(candidate, badge.size).grow(2).intersects(pin.get_rect()):
					available = false
					break
			if available:
				at = candidate
				closest = cost
	badge.position = at
	badge.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	badge.pressed.connect(selected.emit.bind(id))
	badge.mouse_entered.connect(_describe.bind(badge.tooltip_text))
	badge.focus_entered.connect(_describe.bind(badge.tooltip_text))
	add_child(badge)
	pins.append(badge)
	var link: Line2D = Line2D.new()
	link.points = PackedVector2Array([origin, at + badge.size / 2])
	link.default_color = INK
	link.width = 3
	add_child(link)
	move_child(link, 0)
