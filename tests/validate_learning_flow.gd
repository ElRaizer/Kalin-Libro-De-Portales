extends SceneTree

var failures: Array[String] = []


func _initialize() -> void:
	await process_frame
	var manager: Node = root.get_node("GameManager")
	manager.session.scene_states.clear()
	manager.session.resume_scene_key = ""
	manager._save_repository = load("res://scripts/core/persistence/save_repository.gd").new(
		"user://learning_validation_progress.json"
	)
	await _validate_story_runtime()
	await _validate_story_choice_runtime()
	await _validate_cinematic_runtime()
	await _validate_exploration_runtime()
	await _validate_vocabulary_exploration_runtime("world1_explore2", "world1_cine2", 5)
	await _validate_vocabulary_exploration_runtime("world3_explore2", "world4_level1", 4)
	await _validate_vocabulary_exploration_runtime("world4_explore1", "world5_level1", 4)
	await _validate_world4_runtime()
	await _validate_world5_runtime()
	await _validate_book_runtime()
	if failures.is_empty():
		print("Validación de aprendizaje y libro: OK")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


## Recorre el primer capítulo: conocer a todos los animales habilita el
## avance y en ADIVINAR solo la respuesta correcta lo permite.
func _validate_story_runtime() -> void:
	var packed: PackedScene = (
		load("res://scenes/worlds/world1/historia1_isla_animales.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar el primer capítulo de historia")
		return
	var story: Node = packed.instantiate()
	root.add_child(story)
	await process_frame
	if story.beat_index != 0:
		failures.append("La historia no empezó en su primer momento")
	var checked_meet: bool = false
	var checked_guess: bool = false
	while story.beat_index < story.beats.size() - 1:
		story._next_beat()
		var beat: StoryBeat = story.current_beat()
		if beat.kind == StoryBeat.Kind.CONOCER and not checked_meet:
			await _ready_actor_input(story)
			checked_meet = true
			if story.can_continue():
				failures.append("La historia avanza antes de conocer a los animales")
			for word: String in beat.actors:
				(story.interaction.actor_buttons[word] as Button).pressed.emit()
			if not story.can_continue():
				failures.append("Conocer a todos los animales no habilita el avance")
		elif beat.kind == StoryBeat.Kind.ADIVINAR and not checked_guess:
			await _ready_actor_input(story)
			checked_guess = true
			for word: String in beat.actors:
				if word != beat.target_word:
					(story.interaction.actor_buttons[word] as Button).pressed.emit()
					break
			if story.can_continue():
				failures.append("Una respuesta incorrecta no debe avanzar la historia")
			(story.interaction.actor_buttons[beat.target_word] as Button).pressed.emit()
			if not story.can_continue():
				failures.append("La respuesta correcta no habilita el avance")
	if not checked_meet or not checked_guess:
		failures.append("El primer capítulo debe incluir los momentos CONOCER y ADIVINAR")
	story.queue_free()
	await process_frame


func _ready_actor_input(story: Node) -> void:
	story._complete_text()
	for tween: Tween in story.interaction._actor_tweens.values().duplicate():
		if tween.is_valid():
			tween.custom_step(2.0)
	await process_frame


## Recorre la exploración de la orilla: el diálogo de entrada detiene a Kalin,
## el tronco le impide pasar hasta examinarlo y llegar a la aldea abre la meta,
## que lleva al Capítulo 1.
func _validate_exploration_runtime() -> void:
	var packed: PackedScene = (
		load("res://scenes/worlds/world1/exploracion1_orilla_isla.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar la exploración de la orilla")
		return
	var exploration: Node = packed.instantiate()
	root.add_child(exploration)
	await process_frame
	if not exploration.is_dialogue_open():
		failures.append("La exploración debe empezar con el diálogo de entrada")
	var start_x: float = exploration.kalin.position.x
	exploration.walk(1.0, 0.5)
	if exploration.kalin.position.x != start_x:
		failures.append("Kalin no debe caminar mientras hay un diálogo abierto")
	_close_exploration_dialogue(exploration)
	var blocker: Node = null
	for spot: Node in exploration.spots:
		if spot.blocks_path:
			blocker = spot
			break
	if blocker == null:
		failures.append("La exploración de la orilla debe tener un obstáculo")
		exploration.queue_free()
		await process_frame
		return
	for step: int in range(300):
		exploration.walk(1.0, 0.1)
	if exploration.kalin.position.x > blocker.global_position.x - exploration.BLOCK_MARGIN + 0.5:
		failures.append("Kalin atravesó el obstáculo sin examinarlo")
	await process_frame
	if not exploration.prompt_button.visible:
		failures.append("Junto al obstáculo debe aparecer el botón para examinarlo")
	exploration.open_spot(blocker)
	_close_exploration_dialogue(exploration)
	if not exploration._resolving:
		failures.append("Apartar el obstáculo debe animarse")
	var guard: int = 0
	while exploration._resolving and guard < 600:
		await process_frame
		guard += 1
	if blocker.is_blocking():
		failures.append("El obstáculo sigue bloqueando después de examinarlo")
	if exploration.discovered != 2 or not exploration.get_node("Spots/Pagina").examined:
		failures.append("El viento recupera la hoja omitida al apartar el tronco")
	for step: int in range(400):
		exploration.walk(1.0, 0.1)
		if exploration.is_dialogue_open():
			break
	if not exploration.is_dialogue_open():
		failures.append("Llegar a la aldea debe abrir el diálogo de la meta")
	_close_exploration_dialogue(exploration)
	if not exploration._navigating:
		failures.append("Terminar el diálogo de la meta debe continuar la historia")
	if exploration.next_scene_key != "world1_story1":
		failures.append("La exploración de la orilla debe llevar al Capítulo 1")
	exploration.queue_free()
	await process_frame


## Las exploraciones con vocabulario presentan cada palabra maya al examinar su
## objeto, la anotan en el contador (también al reanudar), detienen a Kalin en
## el obstáculo y la meta continúa hacia la escena indicada.
func _validate_vocabulary_exploration_runtime(
	scene_key: String, next_key: String, word_count: int
) -> void:
	var packed: PackedScene = load(GameContent.SCENE_PATHS[scene_key]) as PackedScene
	if packed == null:
		failures.append("No se pudo cargar la exploración %s" % scene_key)
		return
	var exploration: Node = packed.instantiate()
	root.add_child(exploration)
	await process_frame
	_close_exploration_dialogue(exploration)
	var blocker: ExplorationSpot = null
	for spot: ExplorationSpot in exploration.spots:
		if spot.blocks_path:
			blocker = spot
		if not spot.teaches_word():
			continue
		var lines: Array[String] = spot.dialogue_lines()
		if (
			lines.size() != spot.lines.size() + 1
			or not lines[lines.size() - 1].contains(spot.vocabulary_word)
		):
			failures.append("%s: %s no presenta su palabra maya" % [scene_key, spot.name])
		exploration.open_spot(spot)
		_close_exploration_dialogue(exploration)
		await _wait_exploration_reaction(exploration)
	if exploration.words_found != word_count:
		failures.append(
			(
				"%s: se esperaban %d palabras anotadas y hay %d"
				% [scene_key, word_count, exploration.words_found]
			)
		)
	var counter: String = "Palabras mayas: %d / %d" % [word_count, word_count]
	if not exploration.counter_label.text.contains(counter):
		failures.append("%s: el contador no muestra las palabras mayas" % scene_key)
	await _validate_vocabulary_resume(exploration, scene_key, word_count)
	if blocker == null:
		failures.append("%s debe tener un obstáculo" % scene_key)
	else:
		exploration.kalin.position.x = exploration.walk_limit() - 600.0
		for step: int in range(300):
			exploration.walk(1.0, 0.1)
		if (
			exploration.kalin.position.x
			> blocker.global_position.x - exploration.BLOCK_MARGIN + 0.5
		):
			failures.append("%s: Kalin atravesó el obstáculo sin examinarlo" % scene_key)
		exploration.open_spot(blocker)
		_close_exploration_dialogue(exploration)
		await _wait_exploration_reaction(exploration)
	for step: int in range(400):
		exploration.walk(1.0, 0.1)
		if exploration.is_dialogue_open():
			break
	if not exploration.is_dialogue_open():
		failures.append("%s: llegar al final debe abrir la meta" % scene_key)
	_close_exploration_dialogue(exploration)
	if not exploration._navigating:
		failures.append("%s: terminar la meta debe continuar la historia" % scene_key)
	if exploration.next_scene_key != next_key:
		failures.append("%s debe continuar hacia %s" % [scene_key, next_key])
	exploration.queue_free()
	await process_frame


## Una exploración reanudada desde su checkpoint conserva las palabras anotadas.
func _validate_vocabulary_resume(source: Node, scene_key: String, word_count: int) -> void:
	var manager: Node = root.get_node("GameManager")
	manager.session.scene_states[scene_key] = source.get_checkpoint_state()
	var resumed: Node = (load(GameContent.SCENE_PATHS[scene_key]) as PackedScene).instantiate()
	resumed.scene_file_path = GameContent.SCENE_PATHS[scene_key]
	root.add_child(resumed)
	await process_frame
	if resumed.words_found != word_count:
		failures.append(
			(
				"%s: al reanudar se perdieron palabras anotadas (%d de %d)"
				% [scene_key, resumed.words_found, word_count]
			)
		)
	resumed.queue_free()
	manager.session.scene_states.erase(scene_key)
	await process_frame


func _wait_exploration_reaction(exploration: Node) -> void:
	var guard: int = 0
	while exploration._resolving and guard < 600:
		await process_frame
		guard += 1


func _close_exploration_dialogue(exploration: Node) -> void:
	var guard: int = 0
	while exploration.is_dialogue_open() and guard < 50:
		exploration.advance_dialogue()
		exploration.advance_dialogue()
		guard += 1


## En ELEGIR, un error revela el significado de la palabra elegida y solo la
## respuesta correcta muestra la frase y permite continuar.
func _validate_story_choice_runtime() -> void:
	var packed: PackedScene = (
		load("res://scenes/worlds/world2/historia6_objetos_a_la_medida.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar el capítulo 6")
		return
	var story: Node = packed.instantiate()
	root.add_child(story)
	await process_frame
	while story.current_beat().kind != StoryBeat.Kind.ELEGIR:
		story._next_beat()
	await process_frame
	var beat: StoryBeat = story.current_beat()
	var wrong_button: Button = null
	var right_button: Button = null
	for button: Node in story.choices_box.get_children():
		if (button as Button).text.ends_with(beat.target_word):
			right_button = button
		elif wrong_button == null:
			wrong_button = button
	if wrong_button == null or right_button == null:
		failures.append("ELEGIR no creó las opciones del capítulo 6")
	else:
		wrong_button.pressed.emit()
		if story.can_continue() or not wrong_button.text.contains("\n"):
			failures.append("Un error en ELEGIR debe revelar el significado sin avanzar")
		right_button.pressed.emit()
		if story.interaction.table_trial:
			story.interaction.table_trial.place.pressed.emit()
		if not story.can_continue() or story.choices_box.visible:
			failures.append(
				"La respuesta correcta en ELEGIR no muestra la frase ni permite avanzar"
			)
	story.queue_free()
	await process_frame


## La primera cinemática activa lluvia y páginas, muestra su cartel, permite avance automático,
## acuesta a Kalin en la orilla y lo levanta al despertar.
func _validate_cinematic_runtime() -> void:
	var preferences: Node = root.get_node("AccessibilityManager")
	preferences.manual_cinematics = false
	var packed: PackedScene = (
		load("res://scenes/worlds/world1/cine1_noche_huracan.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar la cinemática del huracán")
		return
	var cine: Node = packed.instantiate()
	root.add_child(cine)
	await process_frame
	var rain: CPUParticles2D = cine.get_node("Effects/Lluvia") as CPUParticles2D
	var pages: CPUParticles2D = cine.get_node("Effects/Paginas") as CPUParticles2D
	if not rain.emitting or pages.emitting:
		failures.append("El primer momento del huracán debe tener lluvia y no páginas")
	if (
		not cine.kalin.visible
		or cine.current_beat().kalin_motion != StoryBeat.KalinMotion.PROTECT_BOOK
	):
		failures.append("Kalin debe proteger su libro al llegar durante el huracán")
	if cine.title_label.text != "Prólogo" or cine.subtitle_label.text != "La noche del huracán":
		failures.append("La cinemática no muestra su cartel de título")
	if cine.auto_timer.is_stopped():
		failures.append("Un momento con auto_advance debe programar el avance automático")
	cine._complete_text()
	cine._on_auto_timer_timeout()
	if cine.beat_index != 1:
		failures.append("El avance automático no pasó al siguiente momento")
	if not pages.emitting:
		failures.append("El segundo momento del huracán debe activar las páginas")
	while cine.beat_index < 3:
		cine._next_beat()
	if not cine._animator.sleeping or absf(cine.kalin.rotation + StoryAnimator.SLEEP_ANGLE) > 0.01:
		failures.append("Kalin debe estar acostado al amanecer")
	if not cine.kalin.texture.resource_path.ends_with("kalin_protect_book.svg"):
		failures.append("Kalin sigue abrazando el libro tras la tormenta")
	if rain.emitting:
		failures.append("La lluvia debe detenerse al amanecer")
	cine._next_beat()
	await create_timer(StoryAnimator.STAND_UP_SECONDS + 0.2).timeout
	if cine._animator.sleeping or absf(cine.kalin.rotation) > 0.01:
		failures.append("Kalin no se levantó al despertar")
	cine._on_vignette_mood("normal")
	if not cine.kalin.texture.resource_path.ends_with("kalin_think_home.svg"):
		failures.append("El amanecer conserva la preocupación de Kalin")
	cine.queue_free()
	await process_frame
	preferences.manual_cinematics = true

	# El único cruce ocurre ante los doce amigos en el santuario.
	packed = load("res://scenes/worlds/world5/historia9_despedida.tscn") as PackedScene
	var ending: Node = packed.instantiate()
	root.add_child(ending)
	await process_frame
	while ending.beat_index < ending.beats.size() - 1:
		ending._next_beat()
	var group: Node = ending.get_node("Despedida")
	var traveler: Sprite2D = group.traveler
	var initial: float = traveler.scale.x
	if traveler.z_index <= 0 or traveler.modulate.a < 0.95:
		failures.append("Kalin debe pasar por delante de los animales al cruzar el portal")
	group._process(5.7)
	if traveler.modulate.a > 0.05 or traveler.scale.x > initial * 0.5:
		failures.append("Kalin no se hizo pequeño ni desapareció dentro del portal")
	ending.queue_free()
	await process_frame

	# Un momento con página recuperada hace saltar a Kalin sin configuración extra.
	var chapter: Node = (
		(load("res://scenes/worlds/world1/historia2_voces_bosque.tscn") as PackedScene)
		. instantiate()
	)
	root.add_child(chapter)
	await process_frame
	var celebrating: StoryBeat = null
	for beat: StoryBeat in chapter.beats:
		if beat.celebrate_page:
			celebrating = beat
	if celebrating == null or chapter._effective_motion(celebrating) != StoryBeat.KalinMotion.SALTA:
		failures.append("Kalin debe saltar de alegría cuando recupera una página")
	chapter.queue_free()
	await process_frame


func _validate_world4_runtime() -> void:
	var packed: PackedScene = (
		load("res://scenes/worlds/world4/level4_yo_quiero.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar el Mundo 4")
		return
	var level: Node = packed.instantiate()
	root.add_child(level)
	await process_frame
	if level.round_plan.size() != level.challenges.size() * 2:
		failures.append("Mundo 4 no creó sus fases guiada y de recuerdo")
	if (
		level.food_buttons.size() != level.foods.size()
		or level.modifier_buttons.size() != level.modifiers.size()
	):
		failures.append("Mundo 4 no creó todas las opciones de alimento y cualidad")
	var challenge: ExerciseEntry = level._current_challenge()
	level._select_food(challenge.food)
	level._select_modifier(challenge.modifier)
	if level.serve_button.disabled:
		failures.append("Mundo 4 no habilita el hechizo al completar ambos espacios")
	if level.selected_food != challenge.food or level.selected_modifier != challenge.modifier:
		failures.append("Mundo 4 no conserva la selección del jugador")
	level.queue_free()
	await process_frame


func _validate_world5_runtime() -> void:
	var packed: PackedScene = (
		load("res://scenes/worlds/world5/level5_portal_de_regreso.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar el Mundo 5")
		return
	var level: Node = packed.instantiate()
	root.add_child(level)
	await process_frame
	if level.sanctuary.visible:
		level.sanctuary.approach()
		level.sanctuary._process(3.0)
	if level.option_buttons.size() != 4:
		failures.append("Mundo 5 debe mostrar cuatro respuestas por fragmento")
	if int(level.portal_energy.max_value) != level.challenges.size():
		failures.append("La energía del portal no representa todos los fragmentos")
	if not level.completion.next_pressed.is_connected(level._on_epilogue_pressed):
		failures.append("Cerrar la aventura debe abrir el epílogo de la historia")
	var current: ExerciseEntry = level.challenges[level.challenge_index]
	if current.correct not in current.options:
		failures.append("El primer fragmento del Mundo 5 no puede resolverse")
	level.queue_free()
	await process_frame


func _validate_book_runtime() -> void:
	var manager: Node = root.get_node("GameManager")
	var original_words: Dictionary = manager.session.words_learned.duplicate(true)
	manager.session.words_learned = {
		"Peek'": GameContent.VOCABULARY["Peek'"].duplicate(),
		"mayak": GameContent.VOCABULARY["mayak"].duplicate(),
		"ja'": GameContent.VOCABULARY["ja'"].duplicate(),
	}
	var packed: PackedScene = (
		load("res://scenes/features/spellbook/libro_hechizos.tscn") as PackedScene
	)
	if packed == null:
		failures.append("No se pudo cargar el Libro de Hechizos")
		manager.session.words_learned = original_words
		return
	var book: Node = packed.instantiate()
	root.add_child(book)
	await process_frame
	book.show_book()
	await book.motion.opened
	if book._entries.size() != 3 or book._spread_count() != 2:
		failures.append("El Libro no distribuye dos entradas por pliego")
	if not book.left_page.get_node("Content/Illustration/ContextSprite").visible:
		failures.append("El Libro no muestra la ilustración contextual disponible")
	if (
		not book.right_page.get_node("Content/Illustration/ContextSprite").visible
		or book.right_page.get_node("Content/Illustration/Placeholder").visible
	):
		failures.append("El Libro debe mostrar la nueva ilustración del objeto")
	book._next_spread()
	while book._turning:
		await process_frame
	if book._spread_index != 1 or not book.next_button.disabled:
		failures.append("La navegación entre páginas del Libro no respeta sus límites")
	book.queue_free()
	manager.session.words_learned = original_words
	await process_frame
