## Recuerdos vividos, despedida expresiva y lectura de cinemáticas a tu ritmo.
extends "res://tests/validate_game_expansion.gd"


func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			capture_folder = argument.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(capture_folder)
	manager = root.get_node("GameManager")
	manager.use_save_repository(SaveRepository.new("user://narrative_continuity.json"))
	manager.reset_save()
	var preferences: Node = root.get_node("AccessibilityManager")
	var previous_preferences: Dictionary[String, bool] = {}
	for key: String in preferences.PREFERENCE_KEYS:
		previous_preferences[key] = preferences.get(key)
	_memories_only_from_deliveries()
	await _expressive_farewell()
	await _cinematic_reading()
	await _shared_table_resume()
	await _homecoming_drawing()
	await _comfort_layouts()
	for key: String in previous_preferences:
		preferences.set_preference(key, previous_preferences[key])
	if failures.is_empty():
		print("OK: recuerdos de entregas reales, despedida libre, lectura manual y reanudación.")
	else:
		for failure: String in failures:
			push_error(failure)
	quit(0 if failures.is_empty() else 1)


func _visits() -> Array[Dictionary]:
	return [
		{
			"delivered": [1],
			"combination_tasks": ["k'áan|", "k'áanche'|", "lak|"],
			"residents": ["Peek'", "Miis", "Kaax"]
		},
		{
			"delivered": [2],
			"combination_tasks": ["k'áan|mejen", "mayak|nojoch", "lak|Jats'uts"],
			"residents": ["Peek'", "Áak", "Kaax"]
		},
		{}
	]


func _memories_only_from_deliveries() -> void:
	var visits: Array[Dictionary] = _visits()
	var cat: Dictionary = VillageMemory.for_animal(visits, "Miis")
	_check(
		cat.get("item") == "k'áanche'", "Miis recuerda su silla entregada, no la hamaca pendiente"
	)
	_check(
		VillageMemory.for_animal(visits, "Peek'").is_empty(),
		"Un pedido sin entregar no se convierte en recuerdo de Peek'"
	)
	_check(
		VillageMemory.for_animal(visits, "Kaax").get("quality") == "Jats'uts",
		"El recuerdo conserva la cualidad realmente entregada a Kaax"
	)
	cat.item = "k'áan"
	_check(
		VillageMemory.for_animal(visits, "Miis").item == "k'áanche'",
		"Editar la imagen de un recuerdo no altera el historial de entregas"
	)
	var invalid: Array[Dictionary] = [
		{"delivered": [0], "combination_tasks": [[]], "residents": ["Miis"]},
		{"delivered": [0], "combination_tasks": ["mayak|nojoch"], "residents": [{}]},
		{"delivered": [2], "combination_tasks": ["lak|"], "residents": ["Miis"]}
	]
	_check(
		VillageMemory.for_animal(invalid, "Miis").is_empty(),
		"Datos anidados inválidos no inventan recuerdos ni interrumpen la despedida"
	)


func _expressive_farewell() -> void:
	var visits: Array[Dictionary] = _visits()
	visits[0].residents[0] = "Báalam"
	visits[0].delivered.append(0)
	for index: int in range(visits.size()):
		manager.session.scene_states["world%d_mission1" % (index + 2)] = visits[index]
	var farewell: Node = await _scene("world5_farewell", {"intro_done": true})
	var options: Array[Dictionary] = farewell.memory_choice._options
	var seen: Dictionary = {}
	await _capture("santuario_amigos")
	for index: int in options.size():
		farewell.memory_choice.choose(index)
		var chosen: Dictionary = farewell.memory
		_check(chosen.animal in VillageResidents.HOMES, "Amigo del santuario")
		seen[chosen.animal] = true
		var portrait: Node = farewell.memory_choice.get_node("Moment").landscape
		_check(portrait.visible and portrait.animal == chosen.animal, "Paisaje de cada amigo")
		var moment: Node = farewell.memory_choice.get_node("Moment")
		_check(moment.art.visible != chosen.item.is_empty(), "Objeto de la entrega")
		_check((portrait.actor == null) == moment.art.visible, "Un solo control de la pose")
		if chosen.animal == "Miis":
			await _capture("paisaje_con_entrega")
		if chosen.animal in ["Ma'ax", "Báalam", "T'u'ul"]:
			await _capture("retrato_%d" % index)
		if chosen.animal == "Miis":
			_check(
				chosen.item == visits[0].combination_tasks[1].split("|")[0], "Entrega real a Miis"
			)
		elif chosen.animal == "Báalam":
			_check(chosen.item == "k'áan", "Báalam conserva la hamaca bajo la luna")
			await _capture("baalam_con_hamaca")
		elif chosen.animal == "Kaax":
			_check(chosen.item == "lak" and chosen.quality == "Jats'uts", "Plato de Kaax")
		else:
			_check(chosen.item.is_empty(), "No inventar una entrega")
	_check(seen.size() == 12 and options.size() == 12, "Los doce amigos sin duplicados")
	farewell.memory_choice.choose(
		options.find_custom(func(option: Dictionary) -> bool: return option.animal == "Kay")
	)
	farewell = await _resume("world5_farewell")
	_check(farewell.memory.animal == "Kay", "Recordar a Kay al reanudar")
	await _capture("despedida_vivida")
	var home: Node = await _scene("world5_cine1", {"beat": 5})
	_check(
		home.get_node("HomecomingMemory").stroke.friend == manager.get_visual_texture("Kay"),
		"Dibujar el camino a Kay"
	)


func _cinematic_reading() -> void:
	var preferences: Node = root.get_node("AccessibilityManager")
	_check(preferences.manual_cinematics, "Las cinemáticas esperan al lector por defecto")
	preferences.instant_text = true
	var story: Node = await _scene("world1_cine1", {"beat": 1})
	_check(story.auto_timer.is_stopped(), "Un momento automático espera con lectura manual")
	var initial: int = story.beat_index
	story._on_auto_timer_timeout()
	_check(story.beat_index == initial, "Un timeout pendiente no salta una lectura manual")
	preferences.set_preference("manual_cinematics", false)
	_check(not story.auto_timer.is_stopped(), "El avance automático sigue disponible al elegirlo")
	var pause: Node = root.get_node("PauseMenu")
	pause.open_pause()
	var remaining: float = story.auto_timer.time_left
	await create_timer(0.2).timeout
	_check(
		is_equal_approx(story.auto_timer.time_left, remaining),
		"La pausa conserva el tiempo restante de la cinemática"
	)
	var manual_button: CheckButton = pause.get_node("Shade/Panel/ManualCinematics")
	manual_button.button_pressed = true
	_check(story.auto_timer.is_stopped(), "Activar lectura manual en pausa cancela el timer")
	pause.resume_game()
	_check(story.beat_index == initial, "Cerrar opciones conserva el mismo momento narrativo")
	preferences.set_preference("manual_cinematics", false)
	story._complete_text()
	story._on_auto_timer_timeout()
	_check(story.beat_index == initial + 1, "La opción automática avanza al siguiente momento")
	preferences.set_preference("manual_cinematics", true)
	var stored: ConfigFile = ConfigFile.new()
	_check(
		(
			stored.load(preferences.PREFERENCES_PATH) == OK
			and stored.get_value("comfort", "manual_cinematics", false) == true
		),
		"La lectura manual se guarda en preferencias, fuera de la partida"
	)
	initial = story.beat_index
	story = await _resume("world1_cine1")
	_check(
		story.beat_index == initial and story.auto_timer.is_stopped(),
		"Reanudar respeta el momento guardado y la lectura manual"
	)
	_check(not story.skip_button.visible, "Reanudar no habilita saltar una cinemática desconocida")
	story._complete_text()
	story._on_continue_pressed()
	_check(
		story.beat_index == initial + 1, "El botón Continuar sigue avanzando al leer manualmente"
	)


func _shared_table_resume() -> void:
	var story: Node = await _scene("world2_story1", {"beat": 4})
	story._complete_text()
	var trial: Control = story.interaction.table_trial
	var balance: int = manager.session.magic_points
	trial.place.pressed.emit()
	_check(not story.can_continue(), "Probar el plato antes de transformar")
	for word: String in ["mejen", "chich", "Jats'uts"]:
		story.interaction.choice_for_word(word).pressed.emit()
		trial.place.pressed.emit()
		_check(not story.can_continue() and not trial.fits, "No cabe con " + word)
	story.interaction.choice_for_word("nojoch").pressed.emit()
	_check(trial.fits and not story.can_continue(), "Falta colocar el segundo plato")
	_check(manager.session.magic_points == balance, "Experimentar es gratis")
	await _capture("mesa_prueba")
	story = await _resume("world2_story1")
	trial = story.interaction.table_trial
	_check(trial.quality == "nojoch" and not trial.placed, "Recuperar mesa sin resolver")
	story._complete_text()
	await process_frame
	var start: Vector2 = trial.second.get_global_transform_with_canvas() * (trial.second.size * 0.5)
	var end: Vector2 = trial.table.get_global_transform_with_canvas() * (trial.table.size * 0.5)
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = start
	press.pressed = true
	root.push_input(press, true)
	var drag: InputEventMouseMotion = InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.position = end
	drag.relative = end - start
	root.push_input(drag, true)
	var release: InputEventMouseButton = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.position = end
	root.push_input(release, true)
	_check(story.can_continue() and trial.placed, "Servir completa el reto")
	await create_timer(0.55).timeout
	await _capture("mesa_lista")
	var final_balance: int = manager.session.magic_points
	story = await _resume("world2_story1")
	_check(
		story.can_continue() and manager.session.magic_points == final_balance,
		"No premiar dos veces"
	)
	story = await _scene("world2_story1", {"beat": 5})
	var plate: TextureRect = story.vignette.get_node("PlaceSetting1")
	_check(
		story.vignette.prop.get_rect().encloses(plate.get_rect()),
		"Reanudar la mesa compartida conserva el plato sobre el espacio ya creado"
	)
	story = await _resume("world2_story1")
	plate = story.vignette.get_node("PlaceSetting1")
	_check(
		story.beat_index == 5 and story.vignette.prop.get_rect().encloses(plate.get_rect()),
		"Guardar y cargar el resultado conserva la transformación terminada"
	)


func _homecoming_drawing() -> void:
	var preferences: Node = root.get_node("AccessibilityManager")
	preferences.set_preference("instant_text", true)
	preferences.set_preference("manual_cinematics", true)
	manager.session.scene_states["world5_farewell"] = {
		"gifts": [0, 1, 2],
		"memory":
		{
			"kind": "home",
			"title": "Nuestro rincón",
			"animal": "Miis",
			"item": "mayak",
			"quality": ""
		}
	}
	var evidence: Dictionary = manager.session.learning_progress.duplicate(true)
	for window_size: Vector2i in [Vector2i(1280, 720), Vector2i(640, 360)]:
		root.size = window_size
		preferences.set_preference("reduced_motion", false)
		var story: Node = await _scene("world5_cine1", {"beat": 4})
		story._complete_text()
		var homecoming: Node = story.get_node("HomecomingMemory")
		var drawing: TextureRect = homecoming.completed_drawing
		_check(not drawing.visible, "El recuerdo aparece antes de completar el dibujo de casa")
		_check(homecoming.moment.visible, "El recuerdo elegido sigue visible al reconocerlo")
		story._on_continue_pressed()
		_check(drawing.visible, "El camino al dibujo se añade al cerrar el viaje")
		_check(not homecoming.moment.visible, "El recuerdo deja espacio al dibujo en el cierre")
		await create_timer(0.15).timeout
		paused = true
		var alpha: float = drawing.modulate.a
		await create_timer(0.15, true).timeout
		_check(is_equal_approx(drawing.modulate.a, alpha), "El dibujo se pausa con la historia")
		paused = false
		preferences.set_preference("reduced_motion", true)
		_check(is_equal_approx(drawing.modulate.a, 1.0), "Reducir movimiento completa la imagen")
		story = await _resume("world5_cine1")
		homecoming = story.get_node("HomecomingMemory")
		drawing = homecoming.completed_drawing
		_check(
			story.beat_index == 2 and drawing.visible and is_equal_approx(drawing.modulate.a, 1.0),
			"Reanudar el final conserva el camino dibujado sin repetir su aparición"
		)
		_check(homecoming._drawing_tween == null, "La imagen restaurada no programa otra llegada")
		_check(
			manager.session.learning_progress == evidence,
			"Completar y reanudar el dibujo no añade evidencia educativa"
		)
		story._complete_text()
		await _capture("dibujo_de_regreso_%d" % window_size.x)
	root.size = Vector2i(1280, 720)


func _comfort_layouts() -> void:
	await _scene("main_menu")
	var pause: Node = root.get_node("PauseMenu")
	for window_size: Vector2i in [Vector2i(1280, 720), Vector2i(640, 360)]:
		root.size = window_size
		pause.open_pause()
		await process_frame
		await process_frame
		var panel: Control = pause.get_node("Shade/Panel")
		for path: String in [
			"ReducedMotion",
			"ReducedFlashes",
			"InstantText",
			"ManualCinematics",
			"Smooth60",
			"VolumeControls"
		]:
			var control: Control = panel.get_node(path)
			_check(
				panel.get_global_rect().encloses(control.get_global_rect()),
				"Las preferencias caben dentro del panel a %d píxeles" % window_size.x
			)
		await _capture("lectura_manual_%d" % window_size.x)
		pause.resume_game()
	root.size = Vector2i(1280, 720)
