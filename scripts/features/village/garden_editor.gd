extends Control
class_name GardenEditor

signal changed
signal catalog_changed
signal closed
signal selection_changed(id: int)
signal identity_requested(origin: Control)
signal storage_requested(origin: Control)

enum Inventory { CREATE, GARDEN, STORAGE }
enum Category { ALL, FURNITURE, SERVING }


class CatalogEntry:
	var key: String
	var copy_id: int

	func _init(design_key: String, id: int = 0) -> void:
		key = design_key
		copy_id = id


const FURNITURE_WORDS: Array[String] = ["mayak", "k'áanche'", "k'áan"]
const DRAG_DISTANCE: float = 4.0

var selected_id: int = 0
var preview: Vector2 = Vector2(640, 440)
var district: String = "patio"
var placing: bool = false
var pick_object: Callable
var _orientation: int = 0
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _drag_start: Vector2 = Vector2.ZERO
var _confirm_on_release: bool = false
var _new_id: int = 0
var _new_before: Dictionary = {}
var _draft_garden: Dictionary = {}
var _mode: Inventory = Inventory.CREATE
var _category: Category = Category.ALL
var _undo: Dictionary = {}
var _preview_art: GardenObject
var _footprint: Rect2
var _preview_valid: bool
var _return_focus: Control
var _mode_buttons: Array[Button] = []
var _category_buttons: Array[Button] = []
var _confirm_button: Button
var _rotate_button: Button
var _support_button: Button
var _store_button: Button
var _cancel_button: Button
var _undo_button: Button
var _done_button: Button
@onready var _catalog: GridContainer = %Catalog
@onready var _hint: Label = %Hint


func _ready() -> void:
	for label: String in ["Crear", "Mover", "Almacén"]:
		var mode: Inventory = _mode_buttons.size() as Inventory
		_mode_buttons.append(_choice(%Modes, label, _show_inventory.bind(mode)))
	for label: String in ["Todo", "Muebles", "Para servir"]:
		var category: Category = _category_buttons.size() as Category
		_category_buttons.append(_choice(%Categories, label, _show_category.bind(category)))
	var identity: Button = _button(%More, "Personalizar", Callable())
	identity.name = &"Identity"
	identity.tooltip_text = "Nombre y adornos"
	identity.pressed.connect(func() -> void: identity_requested.emit(identity))
	var storage: Button = _button(%More, "Acomodos", Callable())
	storage.name = &"Storage"
	storage.tooltip_text = "Acomodos y copias"
	storage.pressed.connect(func() -> void: storage_requested.emit(storage))
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	storage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_button = _button(%Tools, "Colocar", commit)
	_confirm_button.name = &"Place"
	_confirm_button.theme_type_variation = &"KalinPrimaryButton"
	_rotate_button = _button(%Tools, "Girar", rotate_selected)
	_rotate_button.name = &"Rotate"
	_rotate_button.tooltip_text = "Girar (R)"
	_support_button = _button(%Tools, "Sobre mesa", support_selected)
	_store_button = _button(%Tools, "Recoger", store_selected)
	_store_button.name = &"Store"
	_cancel_button = _button(%Tools, "Cancelar", cancel)
	_undo_button = _button(%Tools, "Deshacer", undo)
	var spacer: Control = Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	%Tools.add_child(spacer)
	_done_button = _button(%Tools, "Listo", _close_editor)
	_done_button.name = &"Done"
	_done_button.theme_type_variation = &"KalinPrimaryButton"
	for button: Button in [
		_confirm_button,
		_rotate_button,
		_support_button,
		_store_button,
		_cancel_button,
		_undo_button,
		_done_button
	]:
		button.custom_minimum_size = Vector2(112, 56)
	_confirm_button.custom_minimum_size.x = 152
	_done_button.custom_minimum_size.x = 144


func open_editor(area: String) -> void:
	district = area
	_mode = Inventory.CREATE
	_category = Category.ALL
	show()
	_refresh_catalog()
	_focus_catalog()


func _button(parent: Control, label: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.theme_type_variation = &"KalinSecondaryButton"
	button.custom_minimum_size.y = 48
	if action.is_valid():
		button.pressed.connect(action)
	parent.add_child(button)
	return button


func _choice(parent: Control, label: String, action: Callable) -> Button:
	var button: SelectionButton = SelectionButton.new()
	button.text = label
	button.theme_type_variation = &"KalinSecondaryButton"
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func refresh() -> void:
	_refresh_catalog()
	if visible and get_viewport().gui_get_focus_owner() == null:
		_focus_catalog()
	changed.emit()


func _refresh_catalog() -> void:
	_refresh_tools()
	for child: Node in _catalog.get_children():
		_catalog.remove_child(child)
		child.queue_free()
	var session: GameSession = GameManager.session
	var titles: Dictionary = CombinationCatalog.targets()
	var entries: Array[CatalogEntry] = []
	if _mode == Inventory.CREATE:
		for can_create: bool in [true, false]:
			for key: String in titles:
				if (_status(key) == "+ Crear") == can_create:
					entries.append(CatalogEntry.new(key))
	else:
		for object: Dictionary in session.garden.objects:
			if _mode == Inventory.STORAGE and object.stored:
				entries.append(CatalogEntry.new(object.key, int(object.id)))
			elif _mode == Inventory.GARDEN and not object.stored and object.district == district:
				entries.append(CatalogEntry.new(object.key, int(object.id)))
	var categories: Dictionary[Category, bool] = {}
	for entry: CatalogEntry in entries:
		categories[_category_for(entry.key)] = true
	if not categories.has(_category):
		_category = Category.ALL
	%Categories.visible = categories.size() > 1
	for index: int in range(_mode_buttons.size()):
		_mark_choice(_mode_buttons[index], index == _mode)
	for index: int in range(_category_buttons.size()):
		_mark_choice(_category_buttons[index], index == _category)
	for entry: CatalogEntry in entries:
		if _category == Category.ALL or _category == _category_for(entry.key):
			_add_card(entry, titles[entry.key])
	%Shelf.visible = not entries.is_empty()
	%Empty.visible = entries.is_empty()
	match _mode:
		Inventory.CREATE:
			%Empty.text = "Consigue diseños en el libro."
		Inventory.GARDEN:
			%Empty.text = "Tu jardín está vacío."
		Inventory.STORAGE:
			%Empty.text = "Almacén vacío."
	_hint.text = ""
	catalog_changed.emit()


func _mark_choice(button: Button, active: bool) -> void:
	button.set_pressed_no_signal(active)
	button.theme_type_variation = &"KalinPrimaryButton" if active else &"KalinSecondaryButton"


func _category_for(key: String) -> Category:
	return Category.FURNITURE if key.get_slice("|", 0) in FURNITURE_WORDS else Category.SERVING


func _add_card(entry: CatalogEntry, title: String) -> void:
	var word: String = entry.key.get_slice("|", 0)
	var quality: String = entry.key.get_slice("|", 1)
	var name_text: String = title.trim_prefix("una ").trim_prefix("un ")
	var label: String = name_text.left(1).to_upper() + name_text.substr(1)
	var split_at: int = label.find(" ")
	var card: Button = _button(_catalog, label, Callable())
	card.text = (
		label if split_at < 0 else label.substr(0, split_at) + "\n" + label.substr(split_at + 1)
	)
	if entry.copy_id == 0:
		var status: String = _status(entry.key)
		card.text += "\n" + status
		label += " · " + status
	card.tooltip_text = label
	card.accessibility_name = (
		label if entry.copy_id == 0 else "%s, copia %d" % [label, entry.copy_id]
	)
	card.custom_minimum_size = Vector2(136, 156 if entry.copy_id == 0 else 124)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_font_size_override("font_size", 20)
	card.icon = VillageUseArt.object_texture(word, quality)
	card.expand_icon = true
	card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	card.add_theme_constant_override("icon_max_width", 76)
	card.pressed.connect(_select_card.bind(card, entry))


func _select_card(card: Control, entry: CatalogEntry) -> void:
	if entry.copy_id == 0:
		var key: String = entry.key
		var state: GameSession = GameManager.session
		var status: String = _status(key)
		if status != "+ Crear":
			var needed: Array[String] = MagicEconomy.missing_designs(state.economy, key)
			var cost: int = MagicEconomy.total(needed)
			_hint.text = "%s · %s · Saldo %d" % [status, ", ".join(needed), state.magic_points]
			if not state.economy.built and key != "mayak|chich":
				_hint.text = "Primero crea la mesa fuerte."
			elif MagicEconomy.FIRST_PROJECT not in state.economy.preparations:
				_hint.text = "Prepara el rincón con Mesa y Fuerte."
			elif status.begins_with("$") and state.magic_points >= cost:
				var dialog: ConfirmationDialog = ConfirmationDialog.new()
				add_child(dialog)
				dialog.title = "Guardar diseños"
				dialog.dialog_text = (
					"%s\nSaldo %d   −   %d   =   %d"
					% [", ".join(needed), state.magic_points, cost, state.magic_points - cost]
				)
				dialog.ok_button_text = "Comprar"
				dialog.cancel_button_text = "Volver"
				dialog.confirmed.connect(
					func() -> void:
						if GameManager.purchase_combination_designs(key):
							_refresh_catalog()
							_focus_catalog()
						else:
							_hint.text = "No se guardó la compra. Conservas tus puntos."
				)
				dialog.visibility_changed.connect(
					func() -> void:
						if not dialog.visible:
							dialog.queue_free()
				)
				dialog.popup_centered()
			return
		new_copy(entry.key)
	else:
		select_object(entry.copy_id)
	if placing:
		_return_focus = card


func _focus_catalog() -> void:
	if _catalog.get_child_count() > 0:
		(_catalog.get_child(0) as Control).grab_focus()
	else:
		_mode_buttons[_mode].grab_focus()


func _show_inventory(mode: Inventory) -> void:
	_mode = mode
	_category = Category.ALL
	%Shelf.scroll_vertical = 0
	_refresh_catalog()


func _show_category(category: Category) -> void:
	_category = category
	%Shelf.scroll_vertical = 0
	_refresh_catalog()


func _close_editor() -> void:
	cancel()
	hide()
	closed.emit()


func new_copy(id: String) -> bool:
	cancel()
	if (
		not MagicEconomy.can_build(GameManager.session.economy, id, GameManager.learned_words())
		or (not GameManager.session.economy.built and id != "mayak|chich")
	):
		_hint.text = "Primero, coloca una mesa fuerte."
		return false
	_new_before = GameManager.session.garden.duplicate(true)
	_draft_garden = _new_before.duplicate(true)
	selected_id = GardenLayout.add_object(_draft_garden, id, district)
	_new_id = selected_id
	if selected_id != 0:
		select_object(selected_id)
		return true
	else:
		_draft_garden.clear()
		_new_before.clear()
		_hint.text = "Límite de copias alcanzado."
		return false


func _editing_garden() -> Dictionary:
	return _draft_garden if _new_id != 0 else GameManager.session.garden


func select_object(id: int) -> void:
	if _new_id != 0 and id != _new_id:
		cancel()
	var object: Dictionary = GardenLayout.object_by_id(_editing_garden(), id)
	if object.is_empty():
		return
	selected_id = id
	_return_focus = get_viewport().gui_get_focus_owner()
	preview = GardenLayout.point(object)
	_orientation = int(object.orientation)
	placing = true
	if is_instance_valid(_preview_art):
		_preview_art.queue_free()
	_preview_art = GardenObject.new()
	add_child(_preview_art)
	var table: Dictionary = GardenLayout.object_by_id(_editing_garden(), int(object.support))
	_preview_art.configure(object, true, int(table.get("orientation", 0)))
	for child: Dictionary in _editing_garden().objects:
		if int(child.support) == id:
			var supported: GardenObject = GardenObject.new()
			_preview_art.add_child(supported)
			supported.configure(child, false, _orientation)
			supported.position = Vector2.ZERO
			supported.z_index = 1
	_update_preview()
	_refresh_tools()
	selection_changed.emit(id)
	_confirm_button.grab_focus()


func _refresh_tools() -> void:
	%Sidebar.visible = not placing
	var object: Dictionary = GardenLayout.object_by_id(_editing_garden(), selected_id)
	var word: String = str(object.get("key", "")).get_slice("|", 0)
	_confirm_button.visible = placing
	_rotate_button.visible = placing and word in ["k'áanche'", "mayak"]
	_support_button.visible = placing and word == "lak"
	_store_button.visible = (
		placing and selected_id > 0 and not object.is_empty() and not object.stored
	)
	_confirm_button.text = "Aplicar" if _store_button.visible else "Colocar aquí"
	_cancel_button.visible = placing
	_undo_button.visible = not placing and not _undo.is_empty()
	_done_button.visible = not placing


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not placing or get_tree().paused:
		return
	if _dragging and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_dragging = false
			var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
			if _inside_plot(point) and _drag_moves_object(point):
				preview = point + _drag_offset
				_update_preview()
				commit()
			get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed:
		# Tab recorre las acciones; las flechas siguen moviendo el mueble.
		if event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ESCAPE]:
			_handle_key(event)
		elif event.keycode == KEY_R and _rotate_button.visible:
			get_viewport().set_input_as_handled()
			if not event.echo:
				rotate_selected()
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			if event.echo:
				return
			var focused: Button = get_viewport().gui_get_focus_owner() as Button
			if focused != null and focused.get_parent() == %Tools and not focused.disabled:
				focused.pressed.emit()
			else:
				commit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused:
		return
	if event is InputEventMouseMotion and placing:
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if _dragging:
			if _drag_moves_object(point):
				preview = point + _drag_offset
				_update_preview()
			get_viewport().set_input_as_handled()
		elif _inside_plot(point):
			# Las copias del catálogo siguen el ratón hasta su primera colocación.
			var object: Dictionary = GardenLayout.object_by_id(_editing_garden(), selected_id)
			if object.get("stored", false):
				preview = point
				_update_preview()
				get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var location: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if placing:
			if _inside_plot(location):
				preview = location
				_begin_drag(location, true)
				_update_preview()
		elif pick_object.is_valid():
			var id: int = pick_object.call(location)
			if id != 0:
				select_object(id)
				_begin_drag(location, false)
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed:
		_handle_key(event)


func _begin_drag(location: Vector2, confirm_on_release: bool) -> void:
	_dragging = true
	_drag_start = location
	_drag_offset = preview - location
	_confirm_on_release = confirm_on_release


func _drag_moves_object(point: Vector2) -> bool:
	return _confirm_on_release or point.distance_to(_drag_start) > DRAG_DISTANCE


func _inside_plot(point: Vector2) -> bool:
	for plot: Rect2 in GameContent.VILLAGE_SPACES.space(district).plots(
		GameManager.session.village_expansion.complete
	):
		if plot.has_point(point):
			return true
	return false


func _handle_key(event: InputEventKey) -> void:
	var delta: Vector2 = Vector2.ZERO
	match event.keycode:
		KEY_LEFT:
			delta.x = -12
		KEY_RIGHT:
			delta.x = 12
		KEY_UP:
			delta.y = -12
		KEY_DOWN:
			delta.y = 12
		KEY_ENTER, KEY_KP_ENTER:
			commit()
		KEY_ESCAPE:
			if placing:
				cancel()
			else:
				_close_editor()
	if placing and delta != Vector2.ZERO:
		preview += delta
		_update_preview()
	if delta != Vector2.ZERO or event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()


func _update_preview() -> void:
	if not is_instance_valid(_preview_art):
		return
	_preview_art.position = preview
	_preview_valid = GardenLayout.valid_position(
		_editing_garden(),
		selected_id,
		preview,
		district,
		GameContent.VILLAGE_SPACES.space(district),
		GameManager.session.village_expansion.complete,
		_orientation
	)
	var object: Dictionary = GardenLayout.object_by_id(_editing_garden(), selected_id)
	var extent: Vector2 = GardenLayout.footprint(object.key, _orientation)
	_footprint = Rect2(preview - extent * 0.5, extent)
	_preview_art.modulate = Color(1, 1, 1, 0.8) if _preview_valid else Color(1, 0.5, 0.4, 0.8)
	_hint.text = ("✓  Espacio libre" if _preview_valid else "×  Busca espacio")
	queue_redraw()


func _draw() -> void:
	if not placing:
		return
	var color: Color = Color("30654d") if _preview_valid else Color("9a3e36")
	draw_rect(_footprint, Color(color, 0.32))
	draw_rect(_footprint, color, false, 3.0)


func remember() -> void:
	_undo = GameManager.session.garden.duplicate(true)


func commit() -> void:
	if not placing:
		return
	var before: Dictionary = (
		_new_before.duplicate(true)
		if selected_id == _new_id
		else GameManager.session.garden.duplicate(true)
	)
	var accepted: bool = false
	if _new_id != 0:
		var key: String = GardenLayout.object_by_id(_draft_garden, _new_id).key
		selected_id = GameManager.session.place_new_garden_object(
			key, preview, district, _orientation
		)
		accepted = selected_id != 0
		if not accepted:
			selected_id = _new_id
	else:
		accepted = GameManager.session.place_garden_object(
			selected_id, preview, district, _orientation
		)
	if not accepted:
		_hint.text = "×  Busca espacio"
		return
	_undo = before
	_new_id = 0
	_new_before.clear()
	_draft_garden.clear()
	cancel()
	refresh()


func rotate_selected() -> void:
	var object: Dictionary = GardenLayout.object_by_id(_editing_garden(), selected_id)
	if (
		not placing
		or object.is_empty()
		or object.key.get_slice("|", 0) not in ["k'áanche'", "mayak"]
	):
		return
	_orientation = (_orientation + 1) % 4
	var drawing: Dictionary = object.duplicate(true)
	drawing.orientation = _orientation
	_preview_art.configure(drawing, true)
	for child: Node in _preview_art.get_children():
		if child is GardenObject:
			var supported: Dictionary = GardenLayout.object_by_id(
				GameManager.session.garden, child.object_id
			)
			child.configure(supported, false, _orientation)
			child.position = Vector2.ZERO
			child.z_index = 1
	_update_preview()


func support_selected() -> void:
	var tables: Array = GameManager.session.garden.objects.duplicate()
	tables.sort_custom(_nearer_table)
	for table: Dictionary in tables:
		if table.district != district:
			continue
		var before: Dictionary = GameManager.session.garden.duplicate(true)
		var accepted: bool = false
		if _new_id != 0:
			var key: String = GardenLayout.object_by_id(_draft_garden, _new_id).key
			var placed: int = GameManager.session.place_new_garden_object(
				key, preview, district, _orientation, int(table.id)
			)
			accepted = placed != 0
			if accepted:
				selected_id = placed
		else:
			accepted = GardenLayout.put_on_table(
				GameManager.session.garden, selected_id, int(table.id)
			)
		if accepted:
			_undo = _new_before.duplicate(true) if _new_id != 0 else before
			_new_id = 0
			_new_before.clear()
			_draft_garden.clear()
			cancel()
			refresh()
			return
	_hint.text = "Necesitas una mesa libre."


func _nearer_table(a: Dictionary, b: Dictionary) -> bool:
	return GardenLayout.point(a).distance_to(preview) < GardenLayout.point(b).distance_to(preview)


func store_selected() -> void:
	remember()
	if GardenLayout.store_object(GameManager.session.garden, selected_id):
		cancel()
		refresh()


func cancel() -> void:
	var was_placing: bool = placing
	placing = false
	_dragging = false
	if _new_id != 0 and not _new_before.is_empty():
		_new_id = 0
		_new_before.clear()
		_draft_garden.clear()
		selected_id = 0
	if is_instance_valid(_preview_art):
		_preview_art.queue_free()
	_preview_art = null
	_refresh_tools()
	if was_placing:
		_hint.text = ""
		if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
			_return_focus.grab_focus()
		elif is_visible_in_tree():
			_focus_catalog()
	_return_focus = null
	queue_redraw()
	selection_changed.emit(0)


func undo() -> void:
	if _undo.is_empty():
		return
	cancel()
	if not GameManager.restore_garden_layout(_undo):
		_hint.text = "No se pudo deshacer. Inténtalo de nuevo."
		return
	_undo.clear()
	refresh()


func has_undo() -> bool:
	return not _undo.is_empty()


func delete_copy(id: int) -> String:
	var before: Dictionary = GameManager.session.garden.duplicate(true)
	var error: String = GameManager.delete_garden_copy(id)
	if error.is_empty():
		_undo = before
		refresh()
	return error


func apply_composition(slot: int) -> String:
	var before: Dictionary = GameManager.session.garden.duplicate(true)
	var error: String = GameManager.apply_garden_composition(district, slot)
	if error.is_empty():
		_undo = before
		refresh()
	return error


func _status(key: String) -> String:
	var state: GameSession = GameManager.session
	for part: String in key.split("|", false):
		if part not in state.words_learned:
			return "? Aprender"
	if not state.economy.built and key != "mayak|chich":
		return "1. Mesa fuerte"
	var cost: int = MagicEconomy.total(MagicEconomy.missing_designs(state.economy, key))
	return "+ Crear" if cost == 0 else "$ %d puntos" % cost
