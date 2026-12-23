extends "res://tests/validate_game_expansion.gd"

const STAGES = [
	"world1_explore1",
	"world1_level4",
	"world2_level1",
	"world4_level1",
	"world4_level2",
	"world5_level1"
]


func _run() -> void:
	manager = root.get_node("GameManager")
	manager._save_repository = SaveRepository.new("user://campaign_interruptions.json")
	manager.reset_save()
	await _interruptions()
	await _audio_return()
	if DisplayServer.get_name() != "headless":
		var mode: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
		print(
			"C97 ventana ",
			root.size,
			" Hz ",
			DisplayServer.screen_get_refresh_rate(),
			" límite ",
			Engine.max_fps
		)
		await _compare()
		if mode != DisplayServer.VSYNC_DISABLED:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			await _compare()
			DisplayServer.window_set_vsync_mode(mode)
		var original_limit: int = Engine.max_fps
		var pause: Node = root.get_node("PauseMenu")
		var option: CheckButton = pause.get_node("Shade/Panel/Smooth60")
		pause.open_pause()
		option.button_pressed = true
		pause.resume_game()
		_check(
			(
				Engine.max_fps == 60
				and DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED
			),
			"Modo fluido activo"
		)
		await _compare()
		pause.open_pause()
		_check(option.button_pressed, "La preferencia se conserva al volver a la pausa")
		option.button_pressed = false
		pause.resume_game()
		_check(
			Engine.max_fps == original_limit and DisplayServer.window_get_vsync_mode() == mode,
			"Volver al modo original"
		)
	if failures.is_empty():
		print("Interrupciones, navegación y continuidad sonora OK")
		quit(0)
	else:
		for message: String in failures:
			push_error(message)
		quit(1)


func _interruptions() -> void:
	var walk: Node = await _scene("world1_explore1", {"intro_done": true})
	var pause: Node = root.get_node("PauseMenu")
	var source: Button = walk.get_node("UI/MenuButton")
	source.grab_focus()
	manager.schedule_checkpoint(walk)
	var snapshot: Dictionary = walk.get_checkpoint_state()
	pause.open_pause()
	pause.open_pause()
	_check(paused and pause.shade.visible, "La pausa se abre una sola vez")
	await create_timer(0.4).timeout
	_check(snapshot == walk.get_checkpoint_state(), "Pausar conserva el punto de partida")
	pause.resume_game()
	_check(not paused and source.has_focus(), "Reanudar recupera el foco original")
	walk.get_node("UI/HelpButton").pressed.emit()
	walk.manual.turn(1)
	pause.resume_game()
	_check(paused and walk.manual.visible, "El menú cerrado no libera la pausa del manual")
	walk.manual.close()
	await process_frame
	var node_count: int = get_node_count()
	for cycle: int in 12:
		walk.get_node("UI/HelpButton").pressed.emit()
		walk.manual.turn(1)
		walk.manual.turn(-1)
		walk.manual.close()
		await process_frame
	_check(
		not paused and get_node_count() == node_count,
		"Abrir y cerrar no acumula nodos ni bloquea la escena"
	)
	manager.schedule_checkpoint(walk)
	_check(manager.go_to_scene("world1_level1"), "Primera transición aceptada")
	_check(not manager.go_to_scene("world1_level2"), "Se descarta el segundo destino")
	await scene_changed
	await process_frame
	await create_timer(0.45).timeout
	_check(manager.scene_key_for(current_scene) == "world1_level1", "Se respeta el primer destino")
	manager._load_save()
	_check(
		not manager.load_failed and manager.session.resume_scene_key == "world1_level1",
		"Continuar apunta al destino aceptado"
	)
	var restored: Dictionary = manager.saved_scene_state("world1_explore1")
	_check(
		(
			is_equal_approx(float(restored.get("x", -1)), snapshot.x)
			and is_equal_approx(float(restored.get("y", -1)), snapshot.y)
		),
		"Se guardan ambos ejes al salir antes del temporizador"
	)
	_check(manager.go_to_scene("main_menu"), "El cambio siguiente sigue disponible")
	await scene_changed
	await process_frame
	manager.continue_adventure()
	await scene_changed
	_check(manager.scene_key_for(current_scene) == "world1_level1", "Regreso desde el menú")


func _audio_return() -> void:
	var audio: Node = root.get_node("AudioManager")
	var first: AudioStream = audio.catalog.music_for("world1_level1")
	var other: AudioStream = audio.catalog.music_for("main_menu")
	_check(first != null and other != first, "Dos temas distintos")
	audio.play_music(other, 0)
	audio.play_music(first, 0)
	var original: AudioStreamPlayer = audio._music_players[audio._music_index]
	await process_frame
	if DisplayServer.get_name() != "headless":
		print("C97 controlador ", AudioServer.get_driver_name(), " reproducción ", original.playing)
	var playback: AudioStreamPlayback = original.get_stream_playback() if original.playing else null
	audio.play_music(other, 1.0)
	audio.play_music(first, 0.05)
	_check(
		original.volume_db > -1 and original.stream == first,
		"Volver durante el fundido conserva el volumen"
	)
	if playback:
		_check(
			playback == original.get_stream_playback(),
			"La música continúa desde la misma reproducción"
		)
	var rain: AudioStream = audio.catalog.ambience_for("world1_cine1")
	audio.play_ambience(rain, 0)
	var weather: AudioStreamPlayer = audio._ambience_players[audio._ambience_index]
	audio.play_ambience(null, 1.0)
	audio.play_ambience(rain, 0.05)
	_check(
		weather.volume_db > -1 and weather == audio._ambience_players[audio._ambience_index],
		"La lluvia no se duplica al regresar"
	)
	await create_timer(0.15).timeout
	_check(
		original.stream == first and weather.stream == rain,
		"Un fundido cancelado no apaga la pista recuperada"
	)
	audio.restore_scene_ambience()


func _compare() -> void:
	print("C97 sincronización ", DisplayServer.window_get_vsync_mode(), " límite ", Engine.max_fps)
	unload_current_scene()
	await process_frame
	await _measure("base")
	for key: String in STAGES:
		await _scene(key, {"intro_done": true} if key == "world1_explore1" else {})
		await _measure(key)


func _measure(key: String) -> void:
	for frame: int in 30:
		await process_frame
	var samples: Array[float] = []
	var previous: int = Time.get_ticks_usec()
	var initial: int = previous
	var memory: int = OS.get_static_memory_usage()
	var peak: int = memory
	var nodes: int = get_node_count()
	for frame: int in 180:
		if key == "world1_explore1":
			if frame == 0:
				Input.action_press("kalin_derecha")
			elif frame == 90:
				Input.action_release("kalin_derecha")
		await process_frame
		var now: int = Time.get_ticks_usec()
		samples.append((now - previous) / 1000.0)
		previous = now
		peak = maxi(peak, OS.get_static_memory_usage())
	samples.sort()
	print(
		(
			"C97 %s FPS %.1f p95 %.2f ms max %.2f ms motor %.1f MiB pico %.1f MiB nodos %+d"
			% [
				key,
				180000000.0 / (previous - initial),
				samples[170],
				samples.back(),
				memory / 1048576.0,
				peak / 1048576.0,
				get_node_count() - nodes
			]
		)
	)
