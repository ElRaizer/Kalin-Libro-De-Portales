extends VillagePanel
class_name PersonalAlbumPanel

var garden_profile: GardenProfile
var rest_profile: RestCornerProfile
var snack_profile: SnackProfile
var expansion_profile: ExpansionProfile
var _camera: PersonalMomentView
var _stage_slot: AspectRatioContainer
var _preview: Control
var _clean_screen: ColorRect
var _clean_slot: AspectRatioContainer
var _gallery: VBoxContainer
var _composer: VBoxContainer
var _summary: Label
var _moments: OptionButton
var _replacement: OptionButton
var _title: LineEdit
var _guest_buttons: Array[Button] = []
var _guest_checks: Array[Label] = []
var _frame_buttons: Array[Button] = []
var _pose_buttons: Array[Button] = []
var _preview_motion: CheckButton
var _recent_button: Button
var _clean_button: Button
var _back: Button
var _save_button: Button
var _replace_button: Button
var _delete_button: Button
var _draft: Dictionary = {}
var _recent_invitation: Dictionary = {}
var _replacing: bool = false
var _delete_pending: bool = false
var _selected: int = 0


func _build_content() -> void:
	content.add_theme_constant_override("separation", 6)
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	content.add_child(header)
	content.move_child(header, 0)
	_back = add_button(header, "", _back_to_album)
	_icon_button(_back, "←", "Volver al álbum")
	heading.reparent(header, false)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	close_button.reparent(header, false)
	_icon_button(close_button, "×", "Cerrar y volver al jardín")

	var spread: HBoxContainer = HBoxContainer.new()
	spread.add_theme_constant_override("separation", 20)
	body.add_child(spread)
	var sidebar: VBoxContainer = VBoxContainer.new()
	sidebar.custom_minimum_size.x = 350
	sidebar.add_theme_constant_override("separation", 8)
	spread.add_child(sidebar)
	_gallery = VBoxContainer.new()
	_gallery.add_theme_constant_override("separation", 12)
	sidebar.add_child(_gallery)
	_summary = add_label(_gallery, "")
	_moments = _option(_gallery, "Recuerdos guardados", [], _select_moment)
	_recent_button = add_button(_gallery, "Componer última visita", _compose_invitation)
	_composer = VBoxContainer.new()
	_composer.add_theme_constant_override("separation", 2)
	sidebar.add_child(_composer)
	add_label(_composer, "Título")
	_title = LineEdit.new()
	_title.theme_type_variation = &"KalinParchmentInput"
	_title.max_length = PersonalAlbum.TITLE_LENGTH
	_title.custom_minimum_size.y = 52
	_title.add_theme_font_size_override("font_size", 22)
	_title.placeholder_text = "Un nombre para este momento"
	_title.accessibility_name = "Título del recuerdo"
	_title.text_changed.connect(_update_save_button)
	_composer.add_child(_title)
	var guest_choices: HBoxContainer = _choice_row("Invitados")
	for index: int in range(2):
		var guest: Button = _choice_tile(guest_choices, "", 96)
		guest.custom_minimum_size.x = 154
		guest.size_flags_horizontal = Control.SIZE_FILL
		guest.toggled.connect(_choose_guests)
		_guest_buttons.append(guest)
		var check: Label = add_label(guest, "✓")
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		check.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		check.offset_left = -33
		check.offset_top = 4
		_guest_checks.append(check)
	var frames: HBoxContainer = _choice_row("Encuadre")
	for label: String in ["Abierto", "Cercano"]:
		var choice: Button = _choice_tile(frames, label, 94)
		choice.pressed.connect(_choose_frame.bind(_frame_buttons.size()))
		_frame_buttons.append(choice)
	var poses: HBoxContainer = _choice_row("Pose")
	for label: String in ["Saludo", "Compartiendo"]:
		var choice: Button = _choice_tile(poses, label, 52)
		choice.pressed.connect(_choose_pose.bind(_pose_buttons.size()))
		_pose_buttons.append(choice)
	_preview_motion = CheckButton.new()
	_preview_motion.text = "Ver movimiento"
	_preview_motion.theme_type_variation = &"KalinQuietToggle"
	_preview_motion.add_theme_font_size_override("font_size", 22)
	_preview_motion.toggled.connect(_toggle_motion)
	footer.add_child(_preview_motion)
	_replacement = _option(sidebar, "Recuerdo que quieres sustituir", [], _choose_replacement)
	_stage_slot = _photo_slot(spread)
	_stage_slot.custom_minimum_size.y = 392
	_preview = Control.new()
	_stage_slot.add_child(_preview)
	_camera = PersonalMomentView.new()
	_camera.garden_profile = garden_profile
	_camera.rest_profile = rest_profile
	_camera.snack_profile = snack_profile
	_camera.expansion_profile = expansion_profile
	_preview.add_child(_camera)
	_camera.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clean_button = add_button(_preview, "", _show_clean)
	_icon_button(_clean_button, "⛶", "Ampliar foto")
	_clean_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_clean_button.offset_left = -70
	_clean_button.offset_right = -12
	_clean_button.offset_top = 12
	_clean_screen = ColorRect.new()
	_clean_screen.color = Color("102925")
	_clean_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clean_screen.focus_mode = Control.FOCUS_ALL
	_clean_screen.accessibility_name = "Foto sin controles. Pulsa Escape o Enter para volver."
	add_child(_clean_screen)
	_clean_slot = _photo_slot(_clean_screen)
	_clean_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clean_screen.hide()
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	_replace_button = add_button(footer, "Sustituir…", _offer_replacement)
	_replace_button.size_flags_horizontal = Control.SIZE_FILL
	_replace_button.custom_minimum_size.x = 152
	_save_button = add_button(footer, "Guardar foto", _save_moment)
	_save_button.size_flags_horizontal = Control.SIZE_FILL
	_save_button.custom_minimum_size.x = 242
	_save_button.theme_type_variation = &"KalinPrimaryButton"
	_delete_button = add_button(footer, "Borrar foto…", _delete_moment)
	_delete_button.size_flags_horizontal = Control.SIZE_FILL


func _icon_button(button: Button, glyph: String, label: String) -> void:
	button.text = glyph
	button.tooltip_text = label
	button.accessibility_name = label
	button.custom_minimum_size = Vector2(58, 56)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 30)


func _choice_row(label: String) -> HBoxContainer:
	add_label(_composer, label)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_composer.add_child(row)
	return row


func _choice_tile(row: HBoxContainer, label: String, height: float) -> Button:
	var button: SelectionButton = SelectionButton.new()
	button.text = label
	button.toggle_mode = true
	button.theme_type_variation = &"KalinChoiceTile"
	button.custom_minimum_size.y = height
	button.add_theme_font_size_override("font_size", 20)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	row.add_child(button)
	return button


func _select_choice(choices: Array[Button], selected: int) -> void:
	for index: int in range(choices.size()):
		choices[index].set_pressed_no_signal(index == selected)


func _set_notice(message: String) -> void:
	notice.text = message
	notice.visible = not message.is_empty()


func _photo_slot(parent: Control) -> AspectRatioContainer:
	var slot: AspectRatioContainer = AspectRatioContainer.new()
	slot.ratio = 16.0 / 9.0
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(slot)
	return slot


func _option(
	parent: Control, label: String, choices: Array[String], action: Callable
) -> OptionButton:
	var menu: OptionButton = OptionButton.new()
	menu.custom_minimum_size.y = 52
	menu.add_theme_font_size_override("font_size", 22)
	menu.fit_to_longest_item = false
	menu.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	menu.accessibility_name = label
	menu.theme_changed.connect(
		func() -> void:
			menu.get_popup().add_theme_font_size_override(
				"font_size", menu.get_theme_font_size("font_size")
			)
	)
	menu.item_selected.connect(action)
	for choice: String in choices:
		menu.add_item(choice)
	parent.add_child(menu)
	return menu


func open_gallery(origin: Control, invitation: Dictionary) -> void:
	if open_panel(origin):
		_recent_invitation = invitation.duplicate(true)
		_show_gallery()
		_focus_gallery()


func open_composer(origin: Control, source: Dictionary, invitation: Dictionary) -> void:
	if open_panel(origin):
		_recent_invitation = invitation.duplicate(true)
		_begin(source)


func _begin(source: Dictionary) -> void:
	_draft = source.duplicate(true)
	_replacing = false
	_delete_pending = false
	_title.text = source.title
	for index: int in range(_guest_buttons.size()):
		var guest: Button = _guest_buttons[index]
		guest.visible = index < source.guests.size()
		if guest.visible:
			guest.text = source.guests[index]
			guest.icon = VillageUseArt.ACTORS.get(guest.text)
			guest.set_pressed_no_signal(true)
			_guest_checks[index].show()
	_select_choice(_frame_buttons, PersonalAlbum.FRAMES.find(source.frame))
	_select_choice(_pose_buttons, PersonalAlbum.PRESET_POSES.find(float(source.pose)))
	_camera.set_frozen(true)
	_preview_motion.set_pressed_no_signal(false)
	_set_notice("")
	_camera.present(_draft)
	for index: int in range(_frame_buttons.size()):
		_frame_buttons[index].icon = _camera.frame_thumbnail(PersonalAlbum.FRAMES[index])
	_update_controls()
	_title.grab_focus()


func _compose_invitation() -> void:
	_begin(_recent_invitation)


func _show_gallery(message: String = "") -> void:
	_draft.clear()
	_replacing = false
	_delete_pending = false
	var moments: Array[Dictionary] = GameManager.session.personal_moments()
	_moments.clear()
	for moment: Dictionary in moments:
		_moments.add_item(moment.title)
	_selected = clampi(_selected, 0, maxi(0, moments.size() - 1))
	_moments.select(_selected if not moments.is_empty() else -1)
	_summary.text = "%d de %d recuerdos" % [moments.size(), PersonalAlbum.LIMIT]
	if moments.is_empty() and message.is_empty():
		message = "Todavía no hay fotos. Puedes componer una tras una invitación o reunión."
	_set_notice(message)
	_camera.set_frozen(true)
	_camera.present({} if moments.is_empty() else moments[_selected])
	_update_controls()


func _select_moment(index: int) -> void:
	_selected = index
	_show_gallery()
	_moments.grab_focus()


func _back_to_album() -> void:
	if _replacing:
		_replacing = false
		_set_notice("")
		_update_controls()
		_save_button.grab_focus()
	else:
		_show_gallery()
		_focus_gallery()


func _focus_gallery() -> void:
	if _moments.visible:
		_moments.grab_focus()
	elif _recent_button.visible:
		_recent_button.grab_focus()
	else:
		close_button.grab_focus()


func _update_controls() -> void:
	var composing: bool = not _draft.is_empty()
	var has_moments: bool = _moments.item_count > 0
	heading.text = "Componer foto" if composing else "Mi álbum"
	_gallery.visible = not composing
	_moments.visible = has_moments
	_recent_button.visible = not _recent_invitation.is_empty()
	_composer.visible = composing and not _replacing
	_preview_motion.visible = (
		composing and not _replacing and not AccessibilityManager.reduced_motion
	)
	_replacement.visible = _replacing
	_stage_slot.visible = composing or has_moments
	_clean_button.visible = _stage_slot.visible and not _replacing and not _delete_pending
	_back.visible = composing or _delete_pending
	_back.accessibility_name = (
		"Cancelar sustitución"
		if _replacing
		else ("Cancelar borrado" if _delete_pending else "Volver al álbum")
	)
	_back.tooltip_text = _back.accessibility_name
	_save_button.visible = composing
	_replace_button.visible = (
		composing
		and not _replacing
		and GameManager.session.personal_moment_count() in range(1, PersonalAlbum.LIMIT)
	)
	_save_button.text = "Confirmar sustitución" if _replacing else "✓  Guardar foto"
	_save_button.accessibility_name = "Confirmar sustitución" if _replacing else "Guardar foto"
	_delete_button.visible = not composing and has_moments
	_delete_button.text = "Confirmar borrado" if _delete_pending else "Borrar foto…"
	_update_save_button(_title.text)
	layout_changed.emit()
	refresh_focus()


func _choose_guests(_enabled: bool) -> void:
	var guests: Array[String] = []
	for guest: Button in _guest_buttons:
		if guest.visible and guest.button_pressed:
			guests.append(guest.text)
	if guests.is_empty():
		for guest: Button in _guest_buttons:
			guest.set_pressed_no_signal(guest.text in _draft.guests and guest.visible)
		_set_notice("Deja al menos un invitado en la foto.")
		return
	for index: int in range(_guest_buttons.size()):
		_guest_checks[index].visible = _guest_buttons[index].button_pressed
	_set_notice("")
	_draft.guests = guests
	_draft.pose = _camera.current_pose()
	_camera.present(_draft)


func _choose_frame(index: int) -> void:
	_select_choice(_frame_buttons, index)
	_draft.frame = PersonalAlbum.FRAMES[index]
	_camera.set_frame(_draft.frame)


func _choose_pose(index: int) -> void:
	_select_choice(_pose_buttons, index)
	_draft.pose = PersonalAlbum.PRESET_POSES[index]
	_preview_motion.set_pressed_no_signal(false)
	_camera.set_frozen(true)
	_camera.set_pose(_draft.pose)


func _toggle_motion(enabled: bool) -> void:
	if enabled:
		_select_choice(_pose_buttons, -1)
		_camera.set_frozen(false)
	else:
		_freeze_preview()


func _freeze_preview() -> void:
	_preview_motion.set_pressed_no_signal(false)
	_camera.set_frozen(true)
	if _draft.is_empty():
		return
	_draft.pose = floorf(_camera.current_pose() * 1000.0) / 1000.0
	_camera.set_pose(_draft.pose)
	_select_choice(_pose_buttons, PersonalAlbum.PRESET_POSES.find(_draft.pose))


func _update_save_button(value: String) -> void:
	_save_button.disabled = (
		value.strip_edges().is_empty() or (_replacing and _replacement.selected < 0)
	)
	refresh_focus()


func _choose_replacement(_index: int) -> void:
	_update_save_button(_title.text)


func _save_moment() -> void:
	_freeze_preview()
	_draft.title = _title.text.strip_edges()
	if not _replacing and GameManager.session.personal_moment_count() >= PersonalAlbum.LIMIT:
		_offer_replacement()
		return
	var index: int = _replacement.selected if _replacing else -1
	if not GameManager.save_personal_moment(_draft, index):
		_set_notice("No se pudo guardar la foto. Tu álbum y el borrador siguen disponibles.")
		return
	_selected = index if index >= 0 else GameManager.session.personal_moment_count() - 1
	_show_gallery("Foto guardada en tu álbum.")
	_focus_gallery()


func _offer_replacement() -> void:
	_freeze_preview()
	_replacing = true
	_replacement.clear()
	for moment: Dictionary in GameManager.session.personal_moments():
		_replacement.add_item(moment.title)
	_replacement.select(-1)
	_replacement.text = "Elige una foto"
	var full: bool = GameManager.session.personal_moment_count() == PersonalAlbum.LIMIT
	_set_notice(
		"Tu álbum está lleno. Elige qué foto sustituir." if full else "Elige qué foto sustituir."
	)
	_update_controls()
	_replacement.grab_focus()


func _delete_moment() -> void:
	if not _delete_pending:
		_delete_pending = true
		_set_notice("¿Borrar «%s» del álbum?" % _moments.get_item_text(_selected))
		_update_controls()
		return
	if not GameManager.delete_personal_moment(_selected):
		_set_notice("No se pudo borrar la foto. Tu álbum sigue igual. Puedes reintentar.")
		return
	_show_gallery("Foto borrada.")
	_focus_gallery()


func _show_clean() -> void:
	_freeze_preview()
	_camera.reparent(_clean_slot, false)
	controls.hide()
	_clean_screen.show()
	_clean_screen.grab_focus()


func _return_from_clean() -> void:
	_camera.reparent(_preview, false)
	_camera.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview.move_child(_camera, 0)
	_clean_screen.hide()
	controls.show()
	_clean_button.grab_focus()


func close_panel() -> void:
	if _clean_screen.visible:
		_return_from_clean()
		return
	_camera.clear()
	_draft.clear()
	_recent_invitation.clear()
	super.close_panel()


func _input(event: InputEvent) -> void:
	if visible and _clean_screen.visible:
		if (
			event.is_action_pressed("ui_accept")
			or event.is_action_pressed("ui_cancel")
			or (event is InputEventMouseButton and event.pressed)
			or (event is InputEventScreenTouch and event.pressed)
		):
			_return_from_clean()
			get_viewport().set_input_as_handled()
		return
	if visible and (_replacing or _delete_pending) and event.is_action_pressed("ui_cancel"):
		if _replacement.get_popup().visible or _moments.get_popup().visible:
			return
		_back_to_album()
		get_viewport().set_input_as_handled()
		return
	if visible and _moments.get_popup().visible:
		return
	super._input(event)
