extends "res://tests/validate_game_expansion.gd"


func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_folder = arg.trim_prefix("--capture=")
	manager = root.get_node("GameManager")
	manager._save_repository = SaveRepository.new("user://campaign_clues.json")
	manager.reset_save()
	var walk: Node = await _scene("world1_explore1")
	_check(not walk.controls_label.visible, "El recorrido no superpone instrucciones fijas")
	var position_before: Vector2 = walk.kalin.position
	walk.get_node("UI/HelpButton").pressed.emit()
	_check(paused and walk.manual.visible, "Manual de exploración")
	await _capture("manual_walk")
	walk.manual.turn(1)
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	Input.parse_input_event(escape)
	await process_frame
	await process_frame
	_check(not paused and not walk.manual.visible, "Escape cierra solo la guía")
	if walk.manual.visible:
		walk.manual.close()
	_check(not paused and walk.kalin.position == position_before, "Regreso al sendero")
	for number: int in range(1, 5):
		var level: Node = await _scene("world1_level%d" % number, {"layout_seed": 142})
		var board: GridBoard = level.grid_board
		var bar: Node = level.get_node("UI/LevelHeader/Bar")
		_check(bar.get_node("TitleLabel").text.is_empty(), "Sin rótulo fijo de nivel")
		for key: String in ["MenuButton", "HelpButton", "BookButton"]:
			var control: Button = bar.get_node(key)
			_check(
				control.has_node("NavigationIcon") and not control.accessibility_name.is_empty(),
				"Icono con nombre accesible para " + key
			)
		var home: Vector2i = board.words[0].destination_cell
		var initial: Dictionary = board.get_path_state()
		var points: int = manager.session.magic_points
		var hinted: bool = level.used_route_hint
		bar.get_node("HelpButton").pressed.emit()
		var manual: Node = level.manual
		_check(paused and manual.visible, "Manual de caminos")
		_check(
			manual.pages[manual.page].id == ["draw", "rock", "memory", "home"][number - 1],
			"Página contextual"
		)
		await _capture("manual%d" % number)
		var previous_title: String = manual._title.text
		manual.turn(1)
		if manual._leaf.visible:
			_check(
				manual._title.text == previous_title and not manual.is_processing(),
				"El giro conserva el ejemplo anterior"
			)
			await manual._leaf.finished
		_check(
			manual._title.text == manual.pages[manual.page].title and manual.elapsed < 0.25,
			"La página nueva empieza al terminar el giro"
		)
		manual.turn(-1)
		if manual._leaf.visible:
			await manual._leaf.finished
		_check(manual._title.text == previous_title, "El giro inverso recupera la página")
		if number == 1:
			manual.turn(manual.pages.size() - 2 - manual.page)
			_check(manual.pages[manual.page].id == "restart", "Rehacer un camino terminado")
			await _capture("manual_restart")
			manual.turn(1)
			_check(
				(
					manual._next.text.is_empty()
					and manual._next.accessibility_name == "Terminar y volver"
				),
				"Confirmación accesible al terminar"
			)
			manual.turn(-1)
			_check(
				manual._next.accessibility_name == "Página siguiente",
				"Retroceder restaura la acción de avance"
			)
		manual.close()
		_check(not paused and hinted == level.used_route_hint, "Manual sin pista")
		if number == 4:
			var preferences: Node = root.get_node("AccessibilityManager")
			var previous: bool = preferences.reduced_motion
			preferences.reduced_motion = true
			bar.get_node("HelpButton").pressed.emit()
			manual.turn(1)
			_check(not manual.is_processing(), "Ejemplo quieto con movimiento reducido")
			_check(not manual._leaf.visible, "Sin hoja animada con movimiento reducido")
			await _capture("manual_bridge")
			manual.close()
			preferences.reduced_motion = previous
		if number >= 3:
			level._toggle_preview()
		var label: Label = board.destination_nodes[0].get_node("Label")
		var before: String = label.text
		board._handle_press(home)
		for cell: Vector2i in board.tile_rects:
			if board.grid_state[cell.y][cell.x] in [GridBoard.Cell.EMPTY, GridBoard.Cell.OBSTACLE]:
				board._handle_press(cell)
		_check(not board.drawing and label.text == before, "Sin pistas al tocar el tablero")
		if number == 3:
			_check(not board.obstacle_clues_visible, "Se conserva la niebla")
		if number == 4:
			_check(label.text == "?", "La casa sigue oculta")
		await _capture("sendero%d" % number)
		_check(
			initial == board.get_path_state() and manager.session.magic_points == points,
			"Consulta sin avance"
		)
		if number == 1:
			var overlay: Node = level.completion_overlay
			overlay.show_completion(
				"¡Todos en casa!", "Ayudaste a tus amigos a volver.", "Al bosque →"
			)
			await _capture("victoria")
			for key: String in ["ReplayButton", "MenuButton"]:
				var control: Button = overlay.get_node("Shade/Panel/Content/" + key)
				_check(
					(
						control.text.is_empty()
						and not control.accessibility_name.is_empty()
						and control.size.y >= 48
					),
					"Acción de victoria " + key
				)
			overlay.hide_overlay()
		board._handle_press(board.words[0].start_cell)
		_check(board.drawing, "El trazo comienza en el animal")
	await _check_activities()
	if failures.is_empty():
		print("Pistas de campaña OK")
		quit(0)
	else:
		for message: String in failures:
			push_error(message)
		quit(1)


func _check_activities() -> void:
	for key: String in [
		"world2_level1",
		"world2_mission1",
		"world3_level1",
		"world4_level1",
		"world4_level2",
		"world5_level1"
	]:
		var level: Node = await _scene(key)
		if key == "world2_mission1":
			_check(
				not level.has_node("UI/VillageButton"), "Los encargos no abren la aldea anterior"
			)
		var points: int = manager.session.magic_points
		var button: Button = (
			level.get_node("UI/HelpButton") if key == "world2_mission1" else level.guide.help_button
		)
		button.pressed.emit()
		var book: Node
		if key == "world4_level2":
			book = level.slides
		elif key == "world4_level1" and level.kitchen.slides.visible:
			book = level.kitchen.slides
		else:
			book = level.activity
		_check(paused and book.visible, "Libro de " + key)
		if book.visible:
			book.turn(-book.page)
			for i: int in book.pages.size():
				if book._leaf.visible:
					await book._leaf.finished
				await _capture(key + "_" + str(i))
				book.turn(1)
		_check(
			not paused and manager.session.magic_points == points, "Regreso sin pistas en " + key
		)
