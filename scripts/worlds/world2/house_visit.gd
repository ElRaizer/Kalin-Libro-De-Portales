extends TextureRect

## Reproduce la distribución de la ronda sin modificar los muebles guardados.
const ART: PackedScene = preload("res://scenes/ui/shared/meaning_illustration.tscn")
const LEFT: float = 134.0
const ZOOM: float = 2.2
const WALK_AREA: Rect2 = Rect2(65, 510, 1145, 160)
const NORMAL_SCALE: float = 1.35
const SCALES: Dictionary = {"mayak": 0.85, "lak": 0.85, "janal": 0.85, "k'áanche'": 0.92}
var depths: Dictionary = {}
var walker: KalinWalker = KalinWalker.new()
var destination: Vector2
var caption: Label
var editor: Control
var furniture: Dictionary = {}
var chosen: String = ""


func setup(panel: MissionBreak, arranger: Control) -> void:
	name = "HouseVisit"
	editor = arranger
	texture = preload("res://Arte/backgrounds/bg_casa_maya.svg")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.add_child(self)
	panel.move_child(self, 1)
	SceneryMotion.new().attach(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.vignette.hide()
	caption = panel.get_node("Title")
	caption.add_theme_constant_override("outline_size", 9)
	caption.add_theme_color_override("font_outline_color", Color("173b35"))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for source: Node in editor.get_parent().get_node("Items").get_children():
		if source is MeaningIllustration and source.visible:
			var copy: MeaningIllustration = ART.instantiate()
			copy.world_object = source.world_object
			copy.size = source.size
			# Comprime la profundidad del suelo y conserva la altura del tablero.
			var support: Control = source
			var table: Control = editor.items["mayak"]
			var dish: bool = source.word in ["lak", "janal"]
			if dish and table.get_rect().has_point(source.get_rect().get_center()):
				support = table
			var feet: float = support.get_rect().end.y
			var floor_y: float = remap(clampf(feet, 370, 460), 370, 460, 563, 628)
			var zoom: float = ZOOM * float(SCALES.get(source.word, 1.0))
			var center: float = support.get_rect().get_center().x
			copy.position = Vector2(
				LEFT + center * ZOOM + (source.position.x - center) * zoom,
				floor_y + (source.position.y - feet) * zoom
			)
			copy.scale = Vector2.ONE * zoom
			var base: Rect2 = support.picture_rect()
			var contact: float = 0.83 if support.word == "k'áan" else 0.88
			depths[copy] = (
				floor_y + (base.position.y + base.size.y * contact - support.size.y) * zoom
			)
			copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(copy)
			copy.show_meaning(source.word)
			furniture[source.word] = copy
	walker.grounded = true
	add_child(walker)
	walker.position = Vector2(110, 575)
	destination = walker.position
	_update_depth()
	panel.continued.connect(queue_free, CONNECT_ONE_SHOT)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		chosen = editor.pick_in(self, get_global_transform() * event.position)
		destination = event.position.clamp(WALK_AREA.position, WALK_AREA.end)
		if furniture.has(chosen):
			_approach()
		accept_event()


func _approach() -> void:
	destination.x = (
		furniture[chosen].position.x + furniture[chosen].size.x * furniture[chosen].scale.x * 0.5
	)
	destination.y = depths[furniture[chosen]] + 45.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	direction.x += (
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	)
	direction.y += (
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	)
	var distance: float = delta * 320.0
	if not direction.is_zero_approx():
		chosen = ""
		destination = (walker.position + direction.normalized() * distance).clamp(
			WALK_AREA.position, WALK_AREA.end
		)
	var previous: Vector2 = walker.position
	walker.position = previous.move_toward(destination, distance)
	_update_depth()
	walker.step(
		(walker.position - previous) / maxf(delta, 0.001),
		delta,
		AccessibilityManager.reduced_motion
	)
	var nearest: String = chosen
	var best: float = 105.0
	if nearest.is_empty():
		for word: String in furniture:
			var art: Control = furniture[word]
			var gap: float = absf(
				art.position.x + art.size.x * art.scale.x * 0.5 - walker.position.x
			)
			if gap < best:
				best = gap
				nearest = word
	if nearest.is_empty():
		caption.text = "Camina o toca un objeto para recordar su nombre"
	else:
		caption.text = "%s · %s" % [nearest, VocabularyCatalog.entry(nearest).spanish]


func _update_depth() -> void:
	var ratio: float = inverse_lerp(WALK_AREA.position.y, WALK_AREA.end.y, walker.position.y)
	walker.scale = Vector2.ONE * NORMAL_SCALE * lerpf(0.95, 1.05, ratio)
	for art: Control in depths:
		art.z_index = 1 if walker.position.y < depths[art] else 0


func _draw() -> void:
	for art: MeaningIllustration in depths:
		if art.word in ["lak", "janal"]:
			continue
		var center: Vector2 = Vector2(art.position.x + art.size.x * art.scale.x * 0.5, depths[art])
		var width: float = art.picture.size.x * art.scale.x * 0.37
		draw_set_transform(center, 0.0, Vector2(width, 8.0))
		draw_circle(Vector2.ZERO, 1.0, Color(0.23, 0.12, 0.04, 0.17))
	draw_set_transform(Vector2.ZERO)
