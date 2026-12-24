## Mundo 4 · Las piedras que cuentan: numeración maya de dos pisos, números
## sorteados del 1 al 50, guardado, errores que enseñan y recorrido completo.
extends ProjectTest

var manager: Node
var capture_folder: String = ""


func _initialize() -> void:
	await process_frame
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			capture_folder = argument.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(capture_folder)
	manager = root.get_node("GameManager")
	manager._save_repository = repository_for("counting")
	manager.reset_save()
	_numeral_rules()
	_content_rules()
	_random_targets()
	_progressive_targets()
	_session_rules()
	await _wrong_answers_teach()
	await _resume_keeps_progress()
	await _provision_lifecycle()
	await _carry_animation()
	await _garden_tasks()
	await _full_level()
	finish("Validación de los números")


## Cada número de 1 a 59 se reparte en veintenas y unidades; un piso nunca
## muestra más de cuatro puntos ni más de tres barras.
func _numeral_rules() -> void:
	for value: int in range(1, MayaNumeral.max_value() + 1):
		var twenties: int = MayaNumeral.twenties_of(value)
		var units: int = MayaNumeral.units_of(value)
		check(
			MayaNumeral.value_of(twenties, units) == value,
			"El numeral de %d vale %d" % [value, value]
		)
		check(MayaNumeral.dots_of(units) <= MayaNumeral.MAX_DOTS, "Nunca más de cuatro puntos")
		check(MayaNumeral.bars_of(units) <= MayaNumeral.MAX_BARS, "Nunca más de tres barras")
	check(MayaNumeral.needs_shell(20) and MayaNumeral.needs_shell(40), "20 y 40 llevan concha")
	check(not MayaNumeral.needs_shell(27), "27 no lleva concha")
	check(MayaNumeral.max_value() >= 50, "La tablilla alcanza para el 50")


## La configuración de autor es válida, llega hasta el 50 y un rango que no
## alcanza para las rondas se reporta.
func _content_rules() -> void:
	var content: CountingSet = load("res://data/exercises/world4_counting.tres") as CountingSet
	check(content != null, "Existe la configuración del tianguis")
	if content == null:
		return
	check(
		content.get_configuration_issues().is_empty(),
		"La configuración está completa: " + "; ".join(content.get_configuration_issues())
	)
	check(content.min_value == 1 and content.max_value == 50, "Se sortea del 1 al 50")
	var broken: CountingSet = CountingSet.new()
	broken.min_value = 10
	broken.max_value = 12
	broken.round_count = 8
	check(
		not broken.get_configuration_issues().is_empty(),
		"Un rango sin números suficientes se reporta en el Inspector"
	)


## Los números salen de la semilla: distintos, dentro del rango y estables al
## reanudar; otra partida sortea otros.
func _random_targets() -> void:
	var content: CountingSet = load("res://data/exercises/world4_counting.tres") as CountingSet
	var session: CountingSession = CountingSession.new()
	session.seed_value = 1234
	var first: Array[int] = session.targets(content)
	check(first.size() == content.round_count, "Hay un número por ronda")
	var unique: Array[int] = []
	for value: int in first:
		check(value >= 1 and value <= 50, "El número %d está entre 1 y 50" % value)
		if value not in unique:
			unique.append(value)
	check(unique.size() == first.size(), "Los números de una partida no se repiten")
	check(first == session.targets(content), "La misma semilla pide los mismos números")
	var differs: bool = false
	for seed_value: int in range(1, 6):
		session.seed_value = seed_value
		differs = differs or session.targets(content) != first
	check(differs, "Otra partida sortea otros números")


func _progressive_targets() -> void:
	var content: CountingSet = load("res://data/exercises/world4_counting.tres") as CountingSet
	var session: CountingSession = CountingSession.new()
	for seed_value: int in range(1, 101):
		session.seed_value = seed_value
		var plan: Array[int] = session.targets(content)
		var has_shell: bool = false
		for index: int in range(plan.size()):
			has_shell = has_shell or MayaNumeral.needs_shell(plan[index])
			if index > 0:
				check(
					plan[index] > plan[index - 1], "La dificultad numérica crece sin repeticiones"
				)
		check(
			plan[0] <= 6 and plan[1] <= 12, "Las rondas guiadas comienzan por cantidades pequeñas"
		)
		check(has_shell, "Cada partida canónica incluye concha en unidades")
	var saved: Dictionary = session.snapshot()
	var expected: Array[int] = session.targets(content)
	var resumed: CountingSession = CountingSession.new()
	resumed.restore(JSON.parse_string(JSON.stringify(saved)), content)
	check(resumed.targets(content) == expected, "JSON conserva el plan concreto completo")
	var game: GameSession = GameSession.new()
	game.scene_states.world4_level2 = saved.duplicate(true)
	var loaded_game: GameSession = GameSession.new()
	check(
		loaded_game.restore(JSON.parse_string(JSON.stringify(game.snapshot()))),
		"La partida valida el checkpoint con plan numérico"
	)
	resumed.restore(loaded_game.scene_states.world4_level2, content)
	check(resumed.targets(content) == expected, "El codec y el esquema conservan el plan concreto")
	var prior: Array[int] = session._shuffled_targets(content).slice(0, content.round_count)
	resumed.restore(
		{
			"layout_seed": session.seed_value,
			"round": 2,
			"waiting": true,
			"twenties": MayaNumeral.twenties_of(prior[2]),
			"units": MayaNumeral.units_of(prior[2]),
			"shell": MayaNumeral.needs_shell(prior[2])
		},
		content
	)
	check(
		resumed.waiting and resumed.target(content) == prior[2],
		"Un checkpoint de semilla conserva su número y su acierto"
	)
	saved.targets[0] = 50
	check(session.targets(content) == expected, "El snapshot no comparte su plan mutable")
	var narrow: CountingSet = CountingSet.new()
	narrow.min_value = 3
	narrow.max_value = 10
	narrow.round_count = 8
	check(
		session.targets(narrow) == [3, 4, 5, 6, 7, 8, 9, 10],
		"Un rango de autor sin concha conserva cantidades y rondas válidas"
	)
	var pending: Dictionary = {
		"layout_seed": 7,
		"round": 0,
		"targets": [40, 1, 2, 3, 4, 5, 6, 7],
		"twenties": 2,
		"units": 0,
		"shell": true,
		"waiting": true
	}
	resumed.restore(pending, content)
	check(resumed.target(content) == 40 and resumed.waiting, "El plan vivido conserva el acierto")
	pending.targets = [true, 1, 2, 3, 4, 5, 6, 7]
	resumed.restore(pending, content)
	check(not resumed.waiting, "Un plan de tipo inválido no acredita una tablilla ajena")


## Poner piezas sigue la numeración: cinco puntos forman una barra, veinte
## suben al piso de arriba con la concha abajo y el checkpoint se valida.
func _session_rules() -> void:
	var session: CountingSession = CountingSession.new()
	for step: int in range(4):
		session.add_dot()
	check(session.add_dot() == CountingSession.Placement.MERGED, "El quinto punto es una barra")
	check(session.units == 5, "Una barra vale cinco")
	for step: int in range(3):
		session.add_bar()
	check(
		session.twenties == 1 and session.units == 0 and session.shell,
		"Veinte suben como un punto y abajo queda la concha"
	)
	check(session.is_solved(20), "Un punto arriba y la concha abajo forman el 20")
	session.clear_numeral()
	session.select_floor(MayaNumeral.Floor.TWENTIES)
	session.add_dot()
	check(not session.is_solved(20), "Sin concha el piso de abajo queda sin escribir")
	check(
		session.add_shell() == CountingSession.Placement.SHELL_TAKEN,
		"La concha no va en el piso de arriba"
	)
	session.select_floor(MayaNumeral.Floor.UNITS)
	check(session.add_shell() == CountingSession.Placement.SHELL, "La concha va abajo")
	check(session.is_solved(20), "Con concha se forma el 20")
	session.add_dot()
	check(not session.shell, "Una pieza abajo quita la concha")
	session.select_floor(MayaNumeral.Floor.TWENTIES)
	session.add_dot()
	check(session.add_dot() == CountingSession.Placement.FULL, "Arriba sólo caben las veintenas")
	var content: CountingSet = load("res://data/exercises/world4_counting.tres") as CountingSet
	var restored: CountingSession = CountingSession.new()
	restored.restore(
		{
			"round": 99,
			"waiting": true,
			"layout_seed": 77,
			"twenties": 40,
			"units": -2,
			"shell": "sí",
			"floor": 9,
			"mistakes": INF
		},
		content
	)
	check(restored.round_index == content.round_count, "La ronda se limita al final del nivel")
	restored.restore(
		{
			"round": 0,
			"waiting": true,
			"layout_seed": 77,
			"twenties": 40,
			"units": -2,
			"shell": "sí",
			"floor": 9
		},
		content
	)
	check(
		restored.twenties == MayaNumeral.MAX_TWENTIES and restored.units == 0,
		"Los pisos se limitan"
	)
	check(not restored.shell, "Una concha guardada con otro tipo se descarta")
	check(restored.active_floor == MayaNumeral.Floor.UNITS, "Un piso inválido vuelve abajo")
	check(not restored.waiting, "Una tablilla incorrecta no se da por resuelta al continuar")


## Equivocarse no avanza: explica el error y la ayuda señala la pieza que falta.
func _wrong_answers_teach() -> void:
	var level: Node = await _open_level({})
	var target: int = level.current_target()
	check(level.target_label.text == str(target), "La petición muestra el número buscado")
	check(level.hint_label.text.contains("="), "Las primeras rondas explican el reparto")
	if target == 1:
		level._on_bar_pressed()
	else:
		level._on_dot_pressed()
	level._on_action_pressed()
	check(not level._session.waiting, "Un numeral incorrecto no se acepta")
	check(level._session.mistakes == 1, "El error queda registrado")
	check(
		(
			level.feedback_label.text.contains("piezas")
			or level.feedback_label.text.contains("arriba")
		),
		"El aviso explica qué revisar"
	)
	level._on_action_pressed()
	check(level._help_stage > 0, "Tras dos errores se ofrece ayuda")
	CountingSolver.solve_round(level)
	level._on_action_pressed()
	check(level._session.waiting, "El numeral correcto se acepta")
	check(level._session.mistakes == 2, "Acertar no borra los errores de la ronda")
	await _close(level)


## Salir a media ronda y volver conserva el número buscado y la tablilla.
func _resume_keeps_progress() -> void:
	var level: Node = await _open_level({})
	var target: int = level.current_target()
	level.upper_floor.pressed.emit()
	level._on_dot_pressed()
	var state: Dictionary = level.get_checkpoint_state()
	await _close(level)
	var resumed: Node = await _open_level(state)
	check(resumed.current_target() == target, "Al volver se pide el mismo número")
	check(
		resumed._session.twenties == 1 and resumed.upper_numeral.dots == 1,
		"El grano del piso de arriba sigue sobre la tablilla"
	)
	check(resumed.upper_floor.button_pressed, "Sigue elegido el piso de arriba")
	CountingSolver.solve_round(resumed)
	resumed._on_action_pressed()
	var solved_state: Dictionary = resumed.get_checkpoint_state()
	await _close(resumed)
	var again: Node = await _open_level(solved_state)
	check(again._session.waiting, "Una ronda resuelta sigue resuelta al volver")
	check(again.dot_button.disabled, "Las piezas quedan bloqueadas hasta continuar")
	check(
		again.provision.visible and again.provision.quantity == target,
		"Reanudar conserva la cantidad preparada, sin registrar otro reparto"
	)
	check(
		is_equal_approx(again.provision.revealed, float(target)),
		"El reparto restaurado aparece completo sin repetir la llegada"
	)
	await _close(again)


func _provision_lifecycle() -> void:
	var preferences: Node = root.get_node("AccessibilityManager")
	var previous_reduced: bool = preferences.reduced_motion
	preferences.reduced_motion = false
	var level: Node = await _open_level({"layout_seed": 803})
	check(not level.provision.visible, "Contar no presenta todavía un reparto confirmado")
	check(level.request_label.text == level.content.request_text, "Se conserva el motivo de autor")
	CountingSolver.solve_round(level)
	level._on_action_pressed()
	check(level.provision.visible, "Confirmar muestra semillas con una finalidad en la aldea")
	check(level.provision.quantity == level.current_target(), "Se prepara la cantidad solicitada")
	await process_frame
	root.get_tree().paused = true
	var paused_revealed: float = level.provision.revealed
	await create_timer(0.12, true).timeout
	check(
		is_equal_approx(level.provision.revealed, paused_revealed),
		"La llegada de semillas se pausa con su propietario"
	)
	root.get_tree().paused = false
	preferences.reduced_motion = true
	level.provision.apply_comfort_settings()
	check(
		is_equal_approx(level.provision.revealed, float(level.current_target())),
		"Reducir movimiento completa la imagen sin esperar la animación"
	)
	await _capture("tianguis_reparto_escritorio")
	root.size = Vector2i(640, 360)
	level.get_node("ScreenLayout").preview_compact = true
	level.get_node("ScreenLayout").refresh()
	await _capture("tianguis_reparto_compacto")
	level._on_action_pressed()
	check(not level.provision.visible, "La siguiente petición retira la entrega anterior")
	check(level.provision.quantity == 0, "La siguiente ronda no acumula semillas de otra petición")
	root.size = Vector2i(1280, 720)
	preferences.reduced_motion = previous_reduced
	await _close(level)


func _capture(name: String) -> void:
	if capture_folder.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture_folder.path_join(name + ".png"))


## Recorrer todo el nivel lo completa y continúa al capítulo del portal.
func _full_level() -> void:
	manager.reset_save()
	var level: Node = await _open_level({})
	CountingSolver.solve_level(level)
	check(manager.is_level_completed(4, 2), "Terminar el tianguis completa el Mundo 4 · Nivel 2")
	check(level.completion.visible, "Se muestra la celebración del nivel")
	level.completion.next_pressed.emit()
	await scene_changed
	await process_frame
	check(
		current_scene.scene_file_path == GameContent.SCENE_PATHS.world4_story1,
		"Después de contar sigue el capítulo del portal"
	)
	var story: Node = load(GameContent.SCENE_PATHS.world4_story2).instantiate()
	check(story.next_scene_key == "world4_level2", "El capítulo del tianguis abre el nivel")
	story.free()
	await _close(current_scene)
	await process_frame


func _open_level(state: Dictionary) -> Node:
	manager.session.scene_states["world4_level2"] = state.duplicate(true)
	change_scene_to_file(GameContent.SCENE_PATHS.world4_level2)
	await scene_changed
	await process_frame
	return current_scene


func _close(level: Node) -> void:
	manager.session.scene_states.erase("world4_level2")
	level.queue_free()
	current_scene = null
	await process_frame


func _carry_animation() -> void:
	var preferences: Node = root.get_node("AccessibilityManager")
	var previous: bool = preferences.reduced_motion
	preferences.reduced_motion = false
	var level: Node = await _open_level({"layout_seed": 322})
	level._session.set_amount(19)
	level._refresh_tablet()
	level._on_dot_pressed()
	check(level._session.numeral_value() == 20 and level._session.shell, "Veintena con cero")
	check(level.carry.visible, "Animar al agrupar")
	await create_timer(0.34).timeout
	await _capture("agrupacion")
	level._on_clear_pressed()
	check(
		not level.carry.visible and level.upper_numeral.self_modulate.a == 1.0, "Cancelar al borrar"
	)
	await _close(level)
	preferences.reduced_motion = previous


func _garden_tasks() -> void:
	var level: Node = await _open_level({"layout_seed": 322})
	for i: int in 8:
		if i >= 2:
			check(
				(
					level.animal_sprite.texture
					== level.patio.neighbors[level._session.gardens.back()].texture
				),
				"El vecino cuida su parcela"
			)
		level._manual()
		check(
			level.slides.visible and level.slides.page == level._session.task(level.content),
			"Ayuda según tarea"
		)
		if i == 3:
			await _capture("guia_semillas")
		level.slides.dismiss()
		if i == 3:
			for target_value: int in range(1, 60):
				level.basket.show_target(target_value)
				for floor_view: NumeralView in [level.basket.top, level.basket.bottom]:
					var rows_used: int = floor_view.bars + int(floor_view.dots > 0)
					var extent: float = floor_view.bars * floor_view.bar_texture.get_height()
					if floor_view.dots > 0:
						extent += floor_view.dot_texture.get_height()
					check(
						(
							(
								extent * floor_view.piece_scale
								+ maxi(0, rows_used - 1) * floor_view.gap
							)
							<= floor_view.size.y + 0.01
						),
						"Piso de la tablilla %d" % target_value
					)
			level.basket.update_amount(level._session, level.content, false)
		if i in [3, 4, 6, 7]:
			check(level.basket.visible, "Canasta en la ronda %d" % i)
			check(not level.target_label.visible, "Lectura sin adelantar la cifra")
			var before: int = level._session.numeral_value()
			level.basket.buttons[1].pressed.emit()
			check(level._session.numeral_value() == before + 1, "Añadir una semilla")
			level.basket.buttons[-1].pressed.emit()
			check(level._session.numeral_value() == before, "Retirar una semilla")
			await _capture("canasta_%d" % i)
			if i == 4:
				level._on_action_pressed()
				var saved: Dictionary = level.get_checkpoint_state()
				await _close(level)
				level = await _open_level(JSON.parse_string(JSON.stringify(saved)))
				check(
					level._session.mistakes == 1 and level._session.numeral_value() == before,
					"Conservar cesta y errores"
				)
		CountingSolver.solve_round(level)
		level._on_action_pressed()
		check(level._session.waiting, "Se valida la entrega")
		level._on_action_pressed()
		if i % 2 == 1:
			check(level.patio.visible, "Visita al patio")
			if i == 1:
				check(level.patio.value == 19, "Antes de la veintena")
				await create_timer(1.4).timeout
				check(level.patio.value == 20, "Veintena y cero")
				await create_timer(0.8).timeout
				await _capture("veintena")
				await create_timer(2.0).timeout
				check(level.patio.value == 21, "Una unidad suelta")
				level.patio._back()
			if i > 1:
				check(not level.patio.demo.visible, "Demostración solo al inicio")
			if i == 5:
				await create_timer(0.42).timeout
				await _capture("siembra")
			if i == 7:
				await create_timer(1.6).timeout
			if i == 1:
				level.patio._process(0.8)
				check(level.patio.hint.visible, "Pista de interacción junto al vecino")
			else:
				check(not level.patio.hint.visible, "Sin pista en parcela completada")
			await _capture("patio_%d" % i)
			if i == 7:
				level.patio.close.pressed.emit()
			else:
				if i == 1:
					var key: InputEventKey = InputEventKey.new()
					key.keycode = KEY_E
					key.pressed = true
					level.patio._input(key)
					check(
						level.patio.destination.y < level.patio.walker.position.y,
						"Acercamiento vertical"
					)
				else:
					level.patio.approach([1, 2, 0][i / 2])
				level.patio._process(3.0)
	check(level._session.gardens == [1, 2, 0], "Tres espacios en orden elegido")
	await _close(level)
