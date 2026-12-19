extends Control

## Sólo guarda colocaciones confirmadas. La vista previa nunca mueve el mueble real.
signal arranged
const TABLE := "mayak"
const DISHES := ["lak", "janal"]
const MARGIN := 10.0
var items: Dictionary
var placements: Dictionary = {}
var selected: String = ""
var cursor: Vector2
var source: Vector2
var edit: Button
var dragging: bool = false
var hint: Label
var _masks: Dictionary = {}
var shadow: TextureRect


func setup(room: Panel, available: Dictionary, saved: Variant) -> void:
	items = available
	room.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_mode = Control.FOCUS_CLICK
	mouse_filter = Control.MOUSE_FILTER_STOP
	edit = Button.new()
	edit.text = "Mover"
	edit.theme_type_variation = &"KalinPrimaryButton"
	edit.size = Vector2(107, 44)
	edit.position = Vector2(size.x - 125, 12)
	add_child(edit)
	edit.pressed.connect(_cycle)
	hint = Label.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.position = Vector2(12, 62)
	hint.size = Vector2(size.x - 24, 34)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_constant_override("outline_size", 5)
	hint.add_theme_color_override("font_outline_color", Color("23483b"))
	add_child(hint)
	shadow = TextureRect.new()
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shadow.modulate.a = 0.75
	shadow.hide()
	add_child(shadow)
	if saved is Dictionary:
		for node: Node in room.get_node("Items").get_children():
			var word: String = str(node.name)
			var pair: Variant = saved.get(word)
			if valid_pair(pair):
				placements[word] = [float(pair[0]), float(pair[1])]
	hide()


static func valid_pair(pair: Variant) -> bool:
	return (
		pair is Array
		and pair.size() == 2
		and SaveSchema.is_number(pair[0])
		and SaveSchema.is_number(pair[1])
		and float(pair[0]) >= 0
		and float(pair[1]) >= 0
		and float(pair[0]) <= 460
		and float(pair[1]) <= 470
	)


func refresh() -> void:
	for word: String in items:
		if placements.has(word):
			var pair: Array = placements[word]
			var point: Vector2 = Vector2(pair[0], pair[1])
			if _inside(word, point):
				items[word].position = point
			else:
				placements.erase(word)
	queue_redraw()


func finish() -> void:
	cancel_preview()
	hide()


func cancel_preview() -> void:
	selected = ""
	dragging = false
	hint.text = ""
	shadow.hide()
	edit.text = "Mover"
	queue_redraw()


func _cycle() -> void:
	if items.is_empty():
		return
	var index: int = items.keys().find(selected)
	if index == items.size() - 1:
		cancel_preview()
	else:
		_select(items.keys()[index + 1])


func _select(word: String) -> void:
	selected = word
	cursor = items[word].position
	edit.text = "Cambiar"
	grab_focus()
	_preview(cursor)


func _floor_y(word: String) -> float:
	var art: Control = items[word]
	return (
		size.y
		- (143.0 if word in DISHES and (TABLE in items or placements.has(TABLE)) else 100.0)
		- art.size.y
	)


func _door() -> Rect2:
	return Rect2(size.x - 64, size.y - 142, 56, 49)


func _inside(word: String, at: Vector2) -> bool:
	var art: Control = items[word]
	return (
		at.y >= _floor_y(word)
		and Rect2(Vector2(MARGIN, 108), size - Vector2(MARGIN * 2, 118)).encloses(
			Rect2(at, art.size)
		)
	)


func _valid() -> bool:
	if selected.is_empty() or not _inside(selected, cursor):
		return false
	var art: Control = items[selected]
	var area: Rect2 = Rect2(cursor, art.size)
	var base: Rect2 = _feet(area)
	if base.intersects(_door()):
		return false
	for word: String in items:
		if (
			word == selected
			or (word == TABLE and selected in DISHES)
			or (selected == TABLE and word in DISHES)
		):
			continue
		var other: Control = items[word]
		if base.intersects(_feet(other.get_rect())):
			return false
	return true


func _feet(area: Rect2) -> Rect2:
	return Rect2(area.position + area.size * Vector2(0.14, 0.71), area.size * Vector2(0.72, 0.23))


func _preview(point: Vector2) -> void:
	var art: Control = items[selected]
	cursor = point.clamp(
		Vector2(MARGIN, _floor_y(selected)), size - art.size - Vector2.ONE * MARGIN
	)
	var illustration: MeaningIllustration = items[selected]
	shadow.texture = illustration.picture.texture
	shadow.size = illustration.picture.size
	shadow.position = cursor + illustration.picture.position
	shadow.visible = cursor.distance_to(illustration.position) > 2
	var entry: Dictionary = VocabularyCatalog.entry(selected)
	hint.text = ("%s · %s" % [selected, entry.spanish]) if _valid() else "Busca un espacio libre"
	queue_redraw()


func _confirm() -> void:
	if not _valid():
		return
	var art: MeaningIllustration = items[selected]
	art.position = cursor
	placements[selected] = [cursor.x, cursor.y]
	art.celebrate()
	AudioManager.play_sfx("acierto")
	cancel_preview()
	arranged.emit()


## Prioridad del dibujo visible, independiente del orden de aprendizaje.
func pick_at(point: Vector2) -> String:
	return pick_in(get_parent().get_node("Items"), get_global_transform() * point)


func pick_in(container: Node, global_point: Vector2) -> String:
	var order: Array[Node] = container.get_children()
	order.reverse()
	for node: Node in order:
		var art: MeaningIllustration = node as MeaningIllustration
		if not art or not art.visible or not items.has(art.word):
			continue
		for layer: TextureRect in [art.world_front, art.picture, art.world_mat]:
			if not layer.visible or not layer.texture:
				continue
			var local: Vector2 = layer.get_global_transform().affine_inverse() * global_point
			var tex: Texture2D = layer.texture
			var extent: Vector2 = layer.size
			if layer.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
				var ratio: Vector2 = layer.size / tex.get_size()
				extent = tex.get_size() * minf(ratio.x, ratio.y)
				local -= (layer.size - extent) * 0.5
			if not Rect2(Vector2.ZERO, extent).has_point(local):
				continue
			var pixel: Vector2i = Vector2i(local / extent * tex.get_size())
			if not _masks.has(tex):
				var mask: BitMap = BitMap.new()
				mask.create_from_image_alpha(tex.get_image(), 0.2)
				_masks[tex] = mask
			if _masks[tex].get_bitv(pixel):
				return art.word
	return ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not selected.is_empty():
				_preview(event.position - items[selected].size * 0.5)
				_confirm()
				return
			var word: String = pick_at(event.position)
			if not word.is_empty():
				_select(word)
				source = event.position
				dragging = true
		elif dragging:
			dragging = false
			if event.position.distance_to(source) > 6:
				_preview(event.position - items[selected].size * 0.5)
				_confirm()
	elif event is InputEventMouseMotion and not selected.is_empty():
		if not dragging or event.position.distance_to(source) > 6:
			_preview(event.position - items[selected].size * 0.5)
	elif event is InputEventKey and event.pressed and not selected.is_empty():
		match event.keycode:
			KEY_LEFT:
				_preview(cursor + Vector2.LEFT * 10)
			KEY_RIGHT:
				_preview(cursor + Vector2.RIGHT * 10)
			KEY_UP:
				_preview(cursor + Vector2.UP * 10)
			KEY_DOWN:
				_preview(cursor + Vector2.DOWN * 10)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_confirm()
			KEY_ESCAPE:
				cancel_preview()
			KEY_TAB:
				_cycle()
			_:
				return
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		cancel_preview()


func _draw() -> void:
	if selected.is_empty():
		return
	var art: Control = items[selected]
	var color: Color = Color("49d8b6") if _valid() else Color("e8533e")
	var rect: Rect2 = Rect2(cursor, art.size)
	draw_rect(rect, Color(color, 0.25))
	draw_rect(rect, color, false, 3)
	draw_rect(_door(), Color("fff3bd99"))
	draw_line(art.get_rect().get_center(), rect.get_center(), color, 2, true)
