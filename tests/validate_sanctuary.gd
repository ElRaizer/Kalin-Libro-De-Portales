extends ProjectTest


func _initialize() -> void:
	await process_frame
	var manager: Node = root.get_node("GameManager")
	manager._save_repository = repository_for("sanctuary")
	manager.reset_save()
	var path: String = GameContent.SCENE_PATHS.world5_level1
	change_scene_to_file(path)
	await scene_changed
	await process_frame
	var level: Node = current_scene
	var intro: ExerciseEntry = level.challenges[0].duplicate()
	intro.section = "IDENTIDAD"
	var sample: Array[ExerciseEntry] = [intro]
	for animal: String in PortalReplay.ANIMALS:
		intro.noun = animal
		level.sanctuary.enter(sample, 0, {})
		var left: TextureRect = level.sanctuary.get_node("Plaza/Peek")
		var right: TextureRect = level.sanctuary.get_node("Plaza/Kaax")
		check(left.texture != right.texture, "Dos compañeros distintos para " + animal)
		check(level.sanctuary.station == (2 if animal == "Kaax" else 0), "Estación de identidad")
	var patio: Control = level.sanctuary
	patio.walker.position = patio.HIGH
	patio.enter(level.challenges, 0, {})
	var corner: Vector2 = patio.plaza.position
	check(corner.x < 0 and corner.y < 0, "La cámara sigue a Kalin en dos ejes")
	check(patio.HIGH.y - patio.LOW.y >= 220, "Profundidad del patio")
	patio.walker.position = Vector2(640, 554)
	patio.enter(level.challenges, 0, {})
	check(patio.plaza.position.y > corner.y, "Regreso al centro")
	check(patio.action.text.is_empty(), "Estación visual sin botón de texto")
	for index: int in 9:
		var room: Control = level.sanctuary
		check(room.visible and room.ring.energy == index, "Avance en el patio %d" % index)
		level._show_help()
		check(level.guide._point_target == room.action, "Ayuda del altar")
		level.guide.stop()
		if index in [0, 4, 8]:
			await _capture(index)
		if index == 4:
			manager.session.scene_states.world5_level1 = JSON.parse_string(
				JSON.stringify(level.get_checkpoint_state())
			)
			change_scene_to_file(path)
			await scene_changed
			await process_frame
			level = current_scene
			room = level.sanctuary
			check(room.visible and room.ring.energy == 4, "Reanudar en el santuario")
		if room.carrying:
			manager.session.scene_states.world5_level1 = JSON.parse_string(
				JSON.stringify(level.get_checkpoint_state())
			)
			change_scene_to_file(path)
			await scene_changed
			await process_frame
			level = current_scene
			room = level.sanctuary
			check(room.carrying, "Conservar ofrenda al reanudar")
			await _capture(20)
			check(room.offering.visible and not room.rewards[2].visible, "Trasladar la petición")
			room.approach()
			room._process(3.0)
			check(
				room.visible and not room.carrying and room.rewards[2].visible,
				"Depositar en el altar"
			)
		if index == 0:
			var key: InputEventKey = InputEventKey.new()
			key.keycode = KEY_E
			key.pressed = true
			room._unhandled_key_input(key)
		elif index == 1:
			var click: InputEventMouseButton = InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			click.position = room.plaza.get_transform() * room.action.get_rect().get_center()
			room._gui_input(click)
		else:
			room.action.pressed.emit()
		if room.opening_time < 0:
			room._process(3.0)
		if index == 8:
			check(room.opening_time >= 0, "Encender el umbral")
			if room.opening_time < 6.6:
				room._process(6.6 - room.opening_time)
			await _capture(30)
			if not level.completion.visible:
				room._process(9.0)
			break
		check(not room.visible, "Llegada a la estación")
		if index == 0:
			level.recall.first.text = "ma"
			manager.session.scene_states.world5_level1 = JSON.parse_string(
				JSON.stringify(level.get_checkpoint_state())
			)
			change_scene_to_file(path)
			await scene_changed
			await process_frame
			level = current_scene
			check(
				not level.sanctuary.visible and level.recall.first.text == "ma",
				"Conservar escritura"
			)
			await _capture(10)
		if level.page_view.indirect:
			await _capture(11)
			level._show_help()
			check(level.clue_label.text == level.challenges[index].clue, "Pista contextual")
		if index == 5:
			await _capture(15)
		level._on_option_pressed(level.challenges[index].correct)
		check(level._awaiting_continue, "Resolver página %d" % index)
		level._advance_challenge()
	check(level.completion.visible, "Final del santuario")
	var friends: Dictionary = {}
	var goodbye: Node = load(GameContent.SCENE_PATHS.world5_story1).instantiate()
	for beat: StoryBeat in goodbye.beats:
		for word: String in beat.actors:
			friends[word] = true
	for word: String in VillageResidents.HOMES:
		check(friends.has(word), "Despedida con " + word)
	manager.session.scene_states.world5_story1 = {"beat": goodbye.beats.size() - 1}
	goodbye.free()
	change_scene_to_file(GameContent.SCENE_PATHS.world5_story1)
	await scene_changed
	await process_frame
	var group: Node = current_scene.get_node("Despedida")
	check(group.visible and group.friends.size() == 12, "Despedida de los doce")
	await _capture(35)
	manager.session.scene_states.world5_cine1 = {"beat": 5}
	change_scene_to_file(GameContent.SCENE_PATHS.world5_cine1)
	await scene_changed
	await process_frame
	level = current_scene
	var stroke: Control = level.get_node("HomecomingMemory").stroke
	check(stroke.visible, "Preparar el último trazo")
	await _capture(40)
	var down: InputEventMouseButton = InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = stroke.START
	stroke._gui_input(down)
	var drag: InputEventMouseMotion = InputEventMouseMotion.new()
	drag.position = stroke.END
	stroke._gui_input(drag)
	await create_timer(0.7).timeout
	check(level.get_checkpoint_state().traced, "El trazo persiste")
	manager.session.scene_states.world5_cine1 = JSON.parse_string(
		JSON.stringify(level.get_checkpoint_state())
	)
	change_scene_to_file(GameContent.SCENE_PATHS.world5_cine1)
	await scene_changed
	await process_frame
	level = current_scene
	check(level.get_checkpoint_state().traced, "Recuperar el trazo")
	check(not level.get_node("HomecomingMemory").stroke.visible, "No repetir el trazo")
	level.queue_free()
	await process_frame
	await process_frame
	finish("Santuario")


func _capture(index: int) -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			var folder: String = arg.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(folder)
			await create_timer(0.6).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder.path_join("altar_%d.png" % index))
