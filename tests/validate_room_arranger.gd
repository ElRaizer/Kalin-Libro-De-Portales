extends "res://tests/validate_game_expansion.gd"

const HOUSE := "world2_level1"


func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_folder = arg.trim_prefix("--capture=")
	manager = root.get_node("GameManager")
	manager._save_repository = SaveRepository.new("user://room_arranger.json")
	manager.reset_save()
	var level: Node = await _scene(
		HOUSE, {"round": 4, "layout_seed": 143, "room_layout": {"mayak": ["bad", true]}}
	)
	level._on_choice_pressed(level._current_object().maya)
	await create_timer(0.6).timeout
	var editor: Control = level.arranger
	_check(editor.visible and editor.placements.is_empty(), "Sólo posiciones válidas")
	editor.edit.pressed.emit()
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_UP
	var original: Vector2 = editor.cursor
	root.push_input(key, true)
	_check(editor.cursor.y < original.y, "Ajustar la posición con flechas")
	key.keycode = KEY_ESCAPE
	root.push_input(key, true)
	_check(editor.selected.is_empty() and editor.placements.is_empty(), "Escape cancela")
	var before: int = manager.session.magic_points
	editor._select("mayak")
	editor._preview(Vector2(224, 222))
	_check(not editor._valid(), "La entrada queda libre")
	editor.cancel_preview()
	_check(editor.placements.is_empty(), "Cancelar no guarda")
	var plate: MeaningIllustration = level.room_items["lak"]
	var center: Vector2 = (
		editor.get_global_transform().affine_inverse()
		* (plate.picture.get_global_transform() * (plate.picture.size * 0.5))
	)
	_click(editor, center)
	_check(editor.selected == "lak", "El plato sobre la mesa se selecciona primero")
	editor.cancel_preview()
	_check(editor.pick_at(Vector2(298, 380)) == "", "El aire entre las patas no selecciona nada")
	_click(editor, Vector2(300, 345))
	_check(editor.selected == "mayak", "Seleccionar la mesa con el ratón")
	editor._preview(Vector2(122, 248))
	await _capture("colocar")
	_click(editor, Vector2(235, 322))
	_check(editor.placements.has("mayak"), "Mesa confirmada")
	_check(level.room_items["lak"].position == Vector2(139, 249), "El plato acompaña la mesa")
	for word: String in level.room_items:
		if word == "mayak":
			continue
		editor._select(word)
		editor._confirm()
	_check(manager.session.magic_points == before, "Mover no da puntos")
	level = await _resume(HOUSE)
	_check(level.room_items["mayak"].position == Vector2(122, 248), "Reanudar colocación")
	await _capture("casa")
	var layout: ScreenLayout = level.get_node("ScreenLayout")
	layout.preview_compact = true
	layout.refresh()
	await process_frame
	_check(
		level.arranger.get_rect().encloses(level.arranger.edit.get_rect()), "Botón dentro de casa"
	)
	await _capture("casa_compacta")
	layout.preview_compact = false
	layout.refresh()
	level._advance_round()
	_check(not level.arranger.visible, "Escritura sin pista de mueble")
	var visit: Control = level.mission_break.get_node("HouseVisit")
	_check(visit.is_visible_in_tree() and visit.furniture.size() == 5, "Visita con cinco objetos")
	await process_frame
	var dish: MeaningIllustration = visit.furniture["lak"]
	_click(visit, dish.position + dish.picture.get_rect().get_center() * dish.scale)
	_check(visit.chosen == "lak", "Repasar el plato sobre la mesa")
	_click(visit, Vector2(780, 565))
	await create_timer(0.3).timeout
	_check(visit.walker.position.x > 120, "Caminar al tocar el suelo")
	var table: Control = visit.furniture["mayak"]
	_check(table.scale.x < visit.furniture["k'áan"].scale.x, "Mesa reducida frente a hamaca")
	_check(dish.scale == table.scale, "Plato y mesa a la misma escala")
	visit.walker.position = Vector2(650, 515)
	visit.destination = visit.walker.position
	await process_frame
	await process_frame
	await _capture("detras")
	var far_scale: float = visit.walker.scale.x
	_check(table.z_index > visit.walker.z_index, "Kalin detrás de la mesa")
	visit.walker.position = Vector2(465, 640)
	visit.destination = visit.walker.position
	await process_frame
	await process_frame
	_check(visit.walker.scale.x > far_scale and far_scale > 1.25, "Perspectiva de Kalin")
	_check(table.z_index == 0, "Kalin delante de la mesa")
	await _capture("visita")
	for word: String in visit.furniture:
		var art: MeaningIllustration = visit.furniture[word]
		var normal: float = art.picture_rect().size.x
		art.show_meaning(word, "mejen")
		var small: float = art.picture_rect().size.x
		art.show_meaning(word, "nojoch")
		var large: float = art.picture_rect().size.x
		_check(small < normal * 0.91 and large > normal * 1.09, "Tres tamaños de " + word)
		art.show_meaning(word)
	level.mission_break.continue_button.pressed.emit()
	for i: int in range(5):
		level._on_choice_pressed(level._current_object().maya)
		level._advance_round()
	_check(manager.is_level_completed(2, 1), "Casa terminada")
	var mission: Node = await _scene("world2_mission1")
	_close_lines(mission)
	var shared: int = 0
	for index: int in 3:
		var friend: ExplorationSpot = mission.get_node("Spots/Recipient%d" % index)
		_approach_spot(mission, friend)
		mission.open_spot(friend)
		var requested: VillageTask = mission.tasks[mission.task_indices[index]]
		if index == 2:
			_check(requested.item in friend.lines[-1], "Pedir en maya")
		elif index == 1:
			_check(mission.ORDER.USES[requested.item] in friend.lines[-1], "Pedir por utilidad")
		else:
			_check(requested.request in friend.lines, "Conservar la petición en español")
		if index in [1, 2]:
			for step: int in 4:
				if mission._dialogue.line_index >= mission._dialogue.lines.size() - 1:
					break
				mission.advance_dialogue()
			_check("[u]" in mission.dialogue_text.text, "Pista subrayada")
			mission.dialogue_text.visible_ratio = 1.0
			await _capture("pista_%d" % index)
		_close_lines(mission)
		if index == 1:
			mission._open_workbench()
			_check(
				(
					mission.get_node("UI/MissionPanel/RequestHint").get_parsed_text()
					== friend.lines[-1]
				),
				"Conservar el problema al escribir"
			)
			await _capture("situacion")
			mission._close_workbench()
		if mission.interaction_prompt(friend) == "Compartir de casa":
			var balance: int = manager.session.magic_points
			_check(mission.order != null, "Abrir la casa tras el primer diálogo")
			await _check_furniture_clicks(mission.order)
			mission.order._cycle()
			if mission.order.chosen == mission.order.target:
				mission.order._cycle()
			mission.order._take()
			_check(
				mission.carried.is_empty() and mission.order.retry, "El error permite reintentar"
			)
			for step: int in 4:
				mission.order._hint()
			_check(mission.order.hint_level == 4, "Ayuda progresiva")
			mission.close_transient_ui()
			await process_frame
			_check(index not in mission.delivered, "Cancelar no entrega")
			await create_timer(0.15).timeout
			_check(
				mission.prompt_button.visible and mission.prompt_button.text == "Compartir de casa",
				"Volver sin repetir el diálogo"
			)
			mission.prompt_button.pressed.emit()
			for attempt: int in 5:
				mission.order._cycle()
				if mission.order.chosen == mission.order.target:
					break
			await create_timer(0.5).timeout
			await _capture("encargo")
			var word: String = mission.order.target
			var before_record: Dictionary = manager.learning_record(word).duplicate(true)
			mission.order.take.pressed.emit()
			_check(
				index not in mission.delivered and mission.carried_art.visible,
				"Transportar primero"
			)
			await create_timer(0.25).timeout
			await _capture("transporte")
			mission = await _resume("world2_mission1")
			_check(
				mission.carried.phase == "recognition" and mission.carried.supported,
				"Conservar evidencia"
			)
			friend = mission.get_node("Spots/Recipient%d" % index)
			_approach_spot(mission, friend)
			mission.open_spot(friend)
			var record: Dictionary = manager.learning_record(word)
			_check(
				(
					record.recognition == before_record.recognition + 1
					and record.writing == before_record.writing
				),
				"Reconocer no acredita escritura"
			)
			_close_lines(mission)
			_check(
				index in mission.delivered and manager.session.magic_points == balance,
				"Compartir una vez sin premiar de nuevo"
			)
			shared += 1
	_check(shared == 1, "Al menos una necesidad atendida en casa")
	if failures.is_empty():
		print("Casa C4 OK")
		quit(0)
	else:
		for message: String in failures:
			push_error(message)
		quit(1)


func _check_furniture_clicks(order: Control) -> void:
	var poses: Dictionary = {}
	var points: Dictionary = {}
	for word: String in order.furniture:
		var art: MeaningIllustration = order.furniture[word]
		poses[word] = art.picture.get_global_transform()
		for i: int in 100:
			var ratio: Vector2 = (Vector2(i % 10, floori(i / 10.0)) + Vector2.ONE * 0.5) / 10.0
			var point: Vector2 = (
				art.get_global_transform()
				* (art.picture_rect().position + art.picture_rect().size * ratio)
			)
			if order.editor.pick_in(order, point) == word:
				points[word] = order.get_global_transform().affine_inverse() * point
				break
	_check(points.size() == 5, "Todos los dibujos tienen puntos visibles")
	for pass_index: int in 2:
		for word: String in points:
			_click(order, points[word])
			await process_frame
			await process_frame
			_check(order.chosen == word, "Clic repetido en " + word)
	await create_timer(0.55).timeout
	for word: String in poses:
		_check(
			poses[word].is_equal_approx(order.furniture[word].picture.get_global_transform()),
			"Mueble estable: " + word
		)


func _click(editor: Control, location: Vector2) -> void:
	for down: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = editor.get_global_transform_with_canvas() * location
		root.push_input(event, true)
