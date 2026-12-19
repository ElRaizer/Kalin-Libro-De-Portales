extends "res://tests/validate_game_expansion.gd"

const SHORE := "world1_explore1"


func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_folder = arg.trim_prefix("--capture=")
	manager = root.get_node("GameManager")
	manager._save_repository = SaveRepository.new("user://shore_validation.json")
	manager.reset_save()
	var level: Node = await _scene(SHORE, {"intro_done": true})
	await _capture("playa")
	if not capture_folder.is_empty():
		var mode: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
		print(
			"Ventana ",
			root.size,
			" · Hz ",
			DisplayServer.screen_get_refresh_rate(),
			" · VSync ",
			mode
		)
		await _measure("Orilla")
		var atmosphere: Node2D = level.get_node("Life")
		atmosphere.hide()
		atmosphere.set_process(false)
		await _measure("Sin capas de Life")
		atmosphere.show()
		atmosphere.set_process(true)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		await _measure("Orilla sin sincronización")
		var cap: int = Engine.max_fps
		Engine.max_fps = 60
		await _measure("Orilla con límite de 60 sin sincronización")
		Engine.max_fps = cap
		DisplayServer.window_set_vsync_mode(mode)
	_check(not level.is_dialogue_open(), "Entrada sin diálogo repetido")
	_go(level, Vector2(640, 368))
	_go(level, Vector2(1100, 380))
	_check(level.kalin.position.y < 455, "Ruta del palmar")
	await process_frame
	await process_frame
	await _capture("palmar")
	var life: Node = level.get_node("Life")
	_check(life.travel > 0 and life.get_node("Leaves").position.x < 0, "Planos opuestos")
	_check(life.wind.bus == &"Ambiente" and life.birds.bus == &"Ambiente", "Ambiente espacial")
	_go(level, Vector2(1180, 620))
	_go(level, Vector2(620, 620))
	_check(level.kalin.position.y > 550, "Cambio a la arena")
	await process_frame
	await process_frame
	_check(not life.marks.is_empty(), "Huellas en arena")
	var access: Node = root.get_node("AccessibilityManager")
	var original: bool = access.reduced_motion
	access.reduced_motion = true
	await process_frame
	await process_frame
	_check(life.marks.is_empty() and life.travel == 0, "Movimiento reducido")
	access.reduced_motion = original
	level = await _resume(SHORE)
	_check(level.kalin.position.distance_to(Vector2(620, 620)) < 10, "Recuperar ambos ejes")
	_go(level, level.page.position + Vector2(0, -50))
	_check(level.is_dialogue_open(), "Clic sobre la hoja")
	await _resolve(level)
	level = await _resume(SHORE)
	_check(level.page.examined and not level.page.sprite.visible, "Hoja recogida al cargar")
	_go(level, level.log_spot.position + Vector2(0, -60))
	_check(level.is_dialogue_open(), "Clic sobre el tronco")
	await _resolve(level)
	level = await _resume(SHORE)
	_check(level.discovered == 2 and level.log_spot.examined, "Una hoja y un tronco")
	_go(level, Vector2(2600, 500))
	await _capture("claro")
	_go(level, Vector2(3360, 510))
	_check(level.is_dialogue_open(), "Encuentro tras cargar")
	await _capture("encuentro")
	while level.is_dialogue_open():
		level.advance_dialogue()
	await create_timer(1.4).timeout
	_check(current_scene.scene_file_path == GameContent.SCENE_PATHS.world1_story1, "Historia")
	level = await _scene(
		SHORE,
		{
			"intro_done": true,
			"x": 1750,
			"examined": ["Tronco"],
			"replay_run": "shore_c2",
			"previous_variation": {"complete": true}
		}
	)
	_check(level.page.examined and level.discovered == 2, "Partida lineal sin hoja")
	_check(level.skip_button.visible, "Repetición conserva salida")
	var points: int = manager.session.magic_points
	level.skip_button.pressed.emit()
	await create_timer(1.4).timeout
	_check(manager.session.magic_points == points, "Repetir no duplica premios")
	_check(
		current_scene.scene_file_path == GameContent.SCENE_PATHS.world1_story1, "Salida al repetir"
	)
	level = await _scene(SHORE, {"intro_done": true})
	_go(level, Vector2(640, 368))
	level.get_node("UI/MenuButton").pressed.emit()
	await scene_changed
	await process_frame
	_check(current_scene.scene_file_path == GameContent.SCENE_PATHS.main_menu, "Volver al mapa")
	_check(not current_scene.level_buttons.is_empty(), "Mapa con niveles disponibles")
	_check(manager.session.scene_states[SHORE].y < 400, "El mapa conserva la ruta del palmar")
	if failures.is_empty():
		print("Orilla C2 OK")
		quit(0)
	else:
		for message: String in failures:
			push_error(message)
		quit(1)


func _go(level: Node, point: Vector2) -> void:
	level._walk_to_point(point)
	var obstacles: Array[Rect2] = level.navigation_obstacles()
	for tick: int in range(480):
		level.walk(0, 1.0 / 30.0)
		_check(
			not VillageGround.blocked_by_obstacles(
				level.kalin.position, level._roaming.bounds, obstacles
			),
			"Ruta dentro del terreno"
		)
		if level.is_dialogue_open() or level._roaming.route.is_empty():
			break
	if not level.is_dialogue_open():
		_check(
			level.kalin.position.distance_to(point) < 20,
			"Destino %s desde %s" % [point, level.kalin.position]
		)
	level.camera.reset_smoothing()


func _resolve(level: Node) -> void:
	while level.is_dialogue_open():
		level.advance_dialogue()
	await create_timer(1.3).timeout


func _measure(label: String) -> void:
	for frame: int in 15:
		await RenderingServer.frame_post_draw
	var samples: Array[int] = []
	var start: int = Time.get_ticks_usec()
	var previous: int = start
	for frame: int in 180:
		await RenderingServer.frame_post_draw
		var now: int = Time.get_ticks_usec()
		samples.append(now - previous)
		previous = now
	samples.sort()
	print(
		(
			"%s · 180 fotogramas · %.1f FPS · p95 %.1f ms"
			% [label, 180000000.0 / (previous - start), samples[170] / 1000.0]
		)
	)
