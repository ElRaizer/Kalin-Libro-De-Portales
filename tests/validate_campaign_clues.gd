extends "res://tests/validate_game_expansion.gd"


func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_folder = arg.trim_prefix("--capture=")
	manager = root.get_node("GameManager")
	manager._save_repository = SaveRepository.new("user://campaign_clues.json")
	manager.reset_save()
	for number: int in range(1, 5):
		var level: Node = await _scene("world1_level%d" % number, {"layout_seed": 142})
		var board: GridBoard = level.grid_board
		var home: Vector2i = board.words[0].destination_cell
		var initial: Dictionary = board.get_path_state()
		var points: int = manager.session.magic_points
		if number >= 3:
			level._toggle_preview()
		if number > 1:
			_check(level.guide._world_target == board, "El gesto señala una pista antes del trazo")
		match number:
			1:
				board._handle_press(home)
				_check(level.trail_clues.focus == board.words[0].start_cell, "Animal de la casa")
			2:
				for x: int in range(1, 10):
					board._handle_press(Vector2i(x, 3))
				_check(level.trail_clues.markers.size() == 3, "Tres señales de planificación")
				var first: Vector2i = level.trail_clues.markers.front()
				board._handle_press(first)
				_check(not first in level.trail_clues.markers, "Retirar la señal")
			3:
				board._handle_press(board.obstacles[0])
				_check(
					(
						level.trail_clues.focus == board.obstacles[0]
						and not board.obstacle_clues_visible
					),
					"Ventana en la niebla"
				)
			4:
				board._handle_press(home)
				_check(
					(
						board.destination_nodes[0].get_node("Label").text
						== board.words[0].spanish_word
					),
					"Consultar casa"
				)
				_check(board.destination_nodes[1].get_node("Label").text == "?", "Otra casa oculta")
		await _capture("sendero%d" % number)
		_check(
			initial == board.get_path_state() and manager.session.magic_points == points,
			"Consulta sin avance"
		)
		board._handle_press(board.words[0].start_cell)
		_check(
			level.trail_clues.house == -1 and level.trail_clues.focus.x < 0,
			"Ocultar pista al trazar"
		)
	if failures.is_empty():
		print("Pistas de campaña OK")
		quit(0)
	else:
		for message: String in failures:
			push_error(message)
		quit(1)
