## Controlador común para los niveles que conectan palabras sobre GridBoard.
## Los datos visuales y educativos se configuran con GridWordData en la escena.
extends Node2D
class_name GridPathLevel

signal practice_answer(
	word: String,
	phase: String,
	context: String,
	supported: bool,
	mistakes: int,
	evidence: Dictionary
)
signal practice_finished
signal practice_closed(completed: bool, repeat: bool)

const TRAIL_CLUES = preload("res://scripts/features/grid_paths/trail_clues.gd")
var trail_clues: TRAIL_CLUES
var _cue_seen: bool = false
var used_route_hint: bool = false
var free_practice: bool = false
var practice_layout: Dictionary = {}
var practice_team: Array[GridWordData] = []

@export_category("Progreso y navegación")
@export_range(1, 99, 1) var world_number: int = 1
@export_range(1, 99, 1) var level_number: int = 1
@export var next_scene_key: String = "world1_level2"
@export var level_title: String = "Mundo 1 · Caminos Blancos"
@export var completion_title: String = "¡Nivel completado!"
@export_multiline
var completion_summary: String = "Reconstruiste los caminos y recuperaste nuevas palabras."
@export var completion_next_text: String = "Siguiente nivel →"
@export var vary_board: bool = true

@export_category("Instrucciones")
@export_multiline
var default_instruction: String = "Haz clic en una ficha y arrastra hasta su destino. Conecta las tres para completar el nivel."
@export var selection_instruction: String = 'Arrastra desde "%s" hasta "%s".'

@export_category("Llegada a casa")
@export var arriving_animal_scene: PackedScene
## Ritmo por casilla: las rutas largas conservan la misma velocidad.
@export_range(0.25, 0.8, 0.05) var arrival_step_seconds: float = 0.42
const ARRIVAL_HOP_HEIGHT := 9.0
## Semitonos (escala pentatónica) que suben con cada casilla del camino.
const PATH_NOTES: Array[int] = [-12, -10, -8, -5, -3, 0, 2, 4, 7, 9, 12]
## Suelo del Sak Beh por el que caminan los animales al llegar a casa.
const ARRIVAL_FOOTSTEPS := "piedra"
const ARRIVAL_TILT := 0.06

var _completing: bool = false
var _dialogue_open: bool = false
var _dialogue_serial: int = 0
var _arrival_animating: bool = false
var _dialogue_word_index: int = -1
var _naming_pending: bool = false
var _named_words: Array[int] = []
var _attempt: LearningAttempt = LearningAttempt.new()
var _name_seed: int = 1
var _board_variant: String = ""
var _saved_name_text: String = ""
var _saved_scaffold: Dictionary = {}
@onready var recall: RecallPanel = $UI/RecallPanel
var guide: LearningGuide
@onready var continue_button: Button = $UI/DialoguePanel/ContinueButton
@onready var arrival_button: Button = $UI/ArrivalButton
var arrival_tween: Tween
@onready var mission_progress: MissionProgress = $UI/MissionProgress

@onready var grid_board: GridBoard = $GridBoard
@onready var dialogue: Panel = $UI/DialoguePanel
@onready var dlg_phrase: Label = $UI/DialoguePanel/VBox/Phrase
@onready var dlg_hint: Label = $UI/DialoguePanel/VBox/Hint
@onready var dlg_icon: TextureRect = $UI/DialoguePanel/WordIcon
@onready var dlg_vbox: VBoxContainer = $UI/DialoguePanel/VBox
@onready var _dialogue_text_left: float = $UI/DialoguePanel/VBox.offset_left
@onready var level_header: LevelHeader = $UI/LevelHeader
@onready var instr_lbl: Label = $UI/InstrPanel/InstrLbl
@onready var completion_overlay: CompletionOverlay = $UI/CompletionOverlay
@onready var libro: CanvasLayer = $LibroHechizos


func _ready() -> void:
	recall.hide()
	dialogue.visible = false
	level_header.set_title(level_title)
	if free_practice:
		default_instruction = "Une cada pareja. Puedes rehacer un camino desde su animal."
	_set_default_instruction()
	_set_mouse_passthrough(dialogue)
	dialogue.mouse_filter = Control.MOUSE_FILTER_STOP
	continue_button.mouse_filter = Control.MOUSE_FILTER_STOP
	continue_button.pressed.connect(_close_dialogue)
	guide = LearningGuide.install(self, $UI/LevelHeader/Bar, _show_help)
	# Conserva los estilos y colores de las casas guardados desde el Inspector.
	arrival_button.pressed.connect(_speed_up_arrival)
	level_header.menu_pressed.connect(_on_menu_pressed)
	level_header.book_pressed.connect(_on_book_pressed)
	completion_overlay.next_pressed.connect(_on_next_level_pressed)
	completion_overlay.replay_pressed.connect(_on_replay_pressed)
	completion_overlay.menu_pressed.connect(_on_menu_pressed)
	grid_board.word_selected.connect(_on_word_selected)
	grid_board.word_connected.connect(_on_word_connected)
	grid_board.drawing_stopped.connect(_on_drawing_stopped)
	grid_board.invalid_move.connect(_on_invalid_move)
	grid_board.path_length_changed.connect(_on_path_length_changed)
	grid_board.path_reset.connect(_on_path_reset)
	var state: Dictionary = {} if free_practice else GameManager.get_scene_state(self)
	_attempt.restore(state.get("attempt"))
	_saved_scaffold = state.get("scaffold", {}) if state.get("scaffold") is Dictionary else {}
	_name_seed = int(state.get("layout_seed", randi_range(1, 2000000000)))
	if free_practice:
		grid_board.apply_practice(practice_team, practice_layout)
		_restore_destination_texts()
	elif vary_board:
		_board_variant = GridReplayLayouts.configure(grid_board, level_number, state, _name_seed)
		if (
			not _board_variant.is_empty()
			and state.has("board_variant")
			and state.board_variant != _board_variant
		):
			# Un checkpoint de otra geometría no puede acreditar las rutas de ésta.
			state = ReplayVariation.replay_state(state)
			_attempt.restore({})
			_saved_scaffold = {}
	_saved_name_text = (
		str(state.get("recall_text", "")) if bool(state.get("naming_pending", false)) else ""
	)
	_named_words = ExerciseProgress.restore_markers(state.get("named"), grid_board.words.size())
	recall.submitted.connect(_submit_name)
	recall.practice_requested.connect(_practice_name)
	recall.support_used.connect(func() -> void: _save_progress())
	ExerciseRecallFlow.bind_support(recall, _attempt)
	recall.answer_changed.connect(
		func():
			if _naming_pending and not free_practice:
				GameManager.schedule_checkpoint(self)
	)
	if level_number > 1:
		var authored: Dictionary = {}
		for index: int in grid_board.destination_nodes:
			var destination: Panel = grid_board.destination_nodes[index]
			var style: StyleBoxFlat = destination.get_theme_stylebox("panel") as StyleBoxFlat
			if not style.bg_color.is_equal_approx(grid_board.words[index].color.lightened(0.55)):
				authored[index] = style
		grid_board.set_destination_word_colors(false)
		# Un estilo de autor explícito conserva su prioridad; las casas estándar
		# dejan de compartir el color de respuesta con el animal.
		for index: int in authored:
			(grid_board.destination_nodes[index] as Panel).add_theme_stylebox_override(
				"panel", authored[index]
			)
		_restore_destination_texts()
	for index: int in grid_board.word_nodes:
		var animal: String = grid_board.words[index].maya_word
		if animal == "Kay" or animal in SpeciesActionRig.CODES:
			AnimalPortrait.decorate(grid_board.word_nodes[index].get_node("Icon"), animal)
	grid_board.restore_path_state(
		state.get("board", {}) if state.get("board", {}) is Dictionary else {}
	)
	mission_progress.update_progress(
		grid_board.connected.size(), grid_board.words.size(), "Lleva a tus amigos a casa"
	)
	if not free_practice:
		trail_clues = TRAIL_CLUES.new()
		grid_board.add_child(trail_clues)
		trail_clues.setup(grid_board, level_number)
		grid_board.cell_inspected.connect(func(_cell: Vector2i) -> void: guide.stop())
	var pending_word: int = clampi(
		int(state.get("dialogue_word", -1)), -1, grid_board.words.size() - 1
	)
	grid_board.focus_first_path(
		(
			level_number == 1
			and not free_practice
			and "paths" not in GameManager.session.tutorials_seen
			and grid_board.connected.is_empty()
		)
	)
	if bool(state.get("complete", false)) and grid_board.is_completed():
		_completing = true
		grid_board.set_interaction_enabled(false)
		completion_overlay.show_completion(
			completion_title, completion_summary, completion_next_text
		)
	elif bool(state.get("dialogue_open", false)) and pending_word in grid_board.connected:
		call_deferred("_show_word_dialogue", grid_board.words[pending_word], pending_word)
	elif grid_board.is_completed():
		call_deferred("_on_level_complete")
	elif level_number == 2 and not free_practice:
		call_deferred("_show_clue_gesture")
	elif not free_practice and level_number != 2 and grid_board.connected.is_empty():
		call_deferred("_show_help")


func _unhandled_input(event: InputEvent) -> void:
	if (
		_dialogue_open
		and not _arrival_animating
		and (
			(
				event is InputEventMouseButton
				and event.pressed
				and event.button_index == MOUSE_BUTTON_LEFT
			)
			or (
				event is InputEventKey
				and event.pressed
				and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]
			)
		)
	):
		_close_dialogue()
		get_viewport().set_input_as_handled()


func _on_word_selected(word: GridWordData) -> void:
	AudioManager.play_sfx("animal_tocar")
	guide.stop()
	_attempt.begin("world1_%d:%d@%d" % [level_number, grid_board.words.find(word), _name_seed])
	var start_name: String = word.get_start_text().replace("\n", " ")
	var destination_name: String = word.get_destination_text().replace("\n", " ")
	_set_instr(
		(
			selection_instruction % [start_name, destination_name]
			if level_number == 1
			else "Lleva al %s a casa y recuerda su nombre maya." % word.spanish_word.to_lower()
		)
	)


func _on_word_connected(word: GridWordData, word_index: int) -> void:
	AudioManager.play_sfx("camino_conectado")
	if not free_practice:
		GameManager.learn_word(word.maya_word)
	_show_word_dialogue(word, word_index)


func _on_drawing_stopped() -> void:
	_save_progress()
	if not _dialogue_open and not _completing:
		_set_default_instruction()


func _show_word_dialogue(word: GridWordData, word_index: int) -> void:
	if _dialogue_open:
		return
	_dialogue_word_index = word_index
	_attempt.begin("world1_%d:%d@%d" % [level_number, word_index, _name_seed])
	dlg_phrase.text = (
		word.phrase
		if not word.phrase.is_empty()
		else "%s = %s" % [word.maya_word, word.spanish_word]
	)
	dlg_hint.text = (
		word.explanation
		if not word.explanation.is_empty()
		else "%s significa %s." % [word.maya_word, word.spanish_word]
	)
	dlg_icon.texture = word.sprite
	dlg_icon.visible = word.sprite != null
	dlg_vbox.offset_left = (
		_dialogue_text_left if dlg_icon.visible else minf(_dialogue_text_left, dlg_icon.offset_left)
	)

	_dialogue_serial += 1
	var current_dialogue: int = _dialogue_serial
	_dialogue_open = true
	grid_board.set_interaction_enabled(false)
	guide.stop()
	_arrival_animating = true
	arrival_button.show()
	mission_progress.update_progress(
		grid_board.connected.size(), grid_board.words.size(), "¡El camino está listo!"
	)
	var arrived: Control = (
		grid_board.destination_nodes[word_index].get_node_or_null("ArrivedAnimal") as Control
	)
	if arrived:
		arrived.hide()
	if level_number == 1:
		if not free_practice:
			GameManager.mark_tutorial_seen("paths")
		grid_board.focus_first_path(false)
	_save_progress()
	var walker: TextureRect = arriving_animal_scene.instantiate() as TextureRect
	walker.name = "ArrivingAnimal"
	walker.texture = word.sprite
	walker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	walker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	walker.size = Vector2(grid_board.tile_size, grid_board.tile_size)
	walker.pivot_offset = Vector2(walker.size.x * 0.5, walker.size.y)
	walker.position = grid_board.cell_to_local_position(word.start_cell)
	walker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid_board.add_traveler(walker, word_index)
	var route: Array = grid_board.paths[word_index].duplicate()
	route.append(word.destination_cell)
	var walk: Tween = walker.create_tween()
	arrival_tween = walk
	var previous_position: Vector2 = walker.position
	for step: int in range(route.size()):
		var next_position: Vector2 = grid_board.cell_to_local_position(route[step])
		var tilt_direction: float = 1.0 if step % 2 == 0 else -1.0
		walk.tween_callback(AudioManager.play_footstep.bind(ARRIVAL_FOOTSTEPS))
		walk.tween_method(
			_animate_arrival_step.bind(walker, previous_position, next_position, tilt_direction),
			0.0,
			1.0,
			arrival_step_seconds
		)
		previous_position = next_position
	walk.finished.connect(
		_on_arrival_finished.bind(walker, arrived, current_dialogue, word.destination_cell),
		CONNECT_ONE_SHOT
	)


func _on_arrival_finished(
	walker: TextureRect, arrived: Control, current_dialogue: int, destination_cell: Vector2i
) -> void:
	if not is_inside_tree() or current_dialogue != _dialogue_serial:
		return
	walker.queue_free()
	if arrived:
		arrived.show()
	_arrival_animating = false
	arrival_button.hide()
	if _dialogue_word_index not in _named_words:
		_naming_pending = true
		var word: GridWordData = grid_board.words[_dialogue_word_index]
		for destination: Panel in grid_board.destination_nodes.values():
			(destination.get_node("Label") as Label).text = "?"
		recall.configure(
			["¿Cómo se dice %s en maya?" % word.spanish_word.to_lower()],
			[word.maya_word],
			clampi(int(_saved_scaffold.get("mode", 0)), 0, 2)
		)
		recall.restore_scaffold(_saved_scaffold)
		_saved_scaffold = {}
		recall.first.text = _saved_name_text
		_saved_name_text = ""
		if level_number == 1:
			_practice_name()
		return
	dialogue.visible = true
	continue_button.grab_focus()
	guide.watch_continue(continue_button)
	guide.page_to_book(
		grid_board.cell_to_local_position(destination_cell),
		$UI/LevelHeader/Bar/BookButton.get_global_rect().get_center()
	)


func _animate_arrival_step(
	progress: float,
	walker: TextureRect,
	start: Vector2,
	destination: Vector2,
	tilt_direction: float
) -> void:
	# La misma elevación y balanceo suaves que usa Kalin al explorar.
	var stride: float = (
		0.0 if get_node("/root/AccessibilityManager").reduced_motion else sin(progress * PI)
	)
	walker.position = start.lerp(destination, progress) + Vector2(0.0, -stride * ARRIVAL_HOP_HEIGHT)
	walker.rotation = stride * ARRIVAL_TILT * tilt_direction


func _close_dialogue() -> void:
	if not _dialogue_open or _arrival_animating or _naming_pending:
		return
	_dialogue_open = false
	_dialogue_word_index = -1
	dialogue.visible = false
	guide.stop()
	if not _completing and grid_board.is_completed():
		_on_level_complete()
	elif not _completing:
		grid_board.set_interaction_enabled(true)
		_set_default_instruction()
		if level_number == 1:
			_show_clue_gesture()
	_save_progress()


func _on_level_complete() -> void:
	if _completing:
		return
	_completing = true
	grid_board.set_interaction_enabled(false)
	guide.stop()
	if not free_practice:
		GameManager.complete_level(world_number, level_number)
	if free_practice:
		completion_overlay.show()
		completion_overlay.panel.hide()
		practice_finished.emit()
	else:
		completion_overlay.show_completion(
			completion_title, completion_summary, completion_next_text
		)
	_set_instr("Nivel completado. Pulsa el botón para continuar.")
	_save_progress()


func _safe_navigate(key: String) -> void:
	var was_enabled: bool = grid_board.input_enabled
	grid_board.set_interaction_enabled(false)
	if not GameManager.go_to_scene(key):
		grid_board.set_interaction_enabled(was_enabled)
		_set_instr("No se pudo abrir el destino. Puedes reintentar o volver al menú.")


func _on_next_level_pressed() -> void:
	if free_practice:
		practice_closed.emit(_completing, false)
		return
	_safe_navigate(next_scene_key)


func _on_menu_pressed() -> void:
	if free_practice:
		practice_closed.emit(_completing, false)
		return
	_safe_navigate("main_menu")


func _on_book_pressed() -> void:
	libro.show_book($UI/LevelHeader/Bar/BookButton)


func _on_replay_pressed() -> void:
	if free_practice:
		practice_closed.emit(_completing, true)
		return
	GameManager.replay_scene(GameManager.scene_key_for(self))


func _show_clue_gesture() -> void:
	if (
		not trail_clues
		or _cue_seen
		or not grid_board.input_enabled
		or grid_board.drawing
		or _dialogue_open
	):
		return
	var target: Vector2i = Vector2i(-1, -1)
	if level_number in [1, 4]:
		for index: int in grid_board.words.size():
			if index not in grid_board.connected:
				target = grid_board.words[index].destination_cell
				break
	else:
		var center: Vector2i = Vector2i(grid_board.columns, grid_board.rows) / 2
		for cell: Vector2i in grid_board.tile_rects:
			if grid_board.grid_state[cell.y][cell.x] != GridBoard.Cell.EMPTY:
				continue
			if level_number == 3 and not _near_rock(cell):
				continue
			if (
				target.x < 0
				or cell.distance_squared_to(center) < target.distance_squared_to(center)
			):
				target = cell
	if target.x < 0:
		return
	_cue_seen = true
	guide.click_world(
		grid_board,
		grid_board.cell_to_local_position(target) + Vector2.ONE * grid_board.tile_size * 0.5
	)


func _near_rock(cell: Vector2i) -> bool:
	for rock: Vector2i in grid_board.obstacles:
		if cell.distance_squared_to(rock) == 1:
			return true
	return false


func _set_default_instruction() -> void:
	if level_number == 2 and not free_practice and grid_board.input_enabled:
		for index: int in grid_board.words.size():
			if index not in grid_board.connected and grid_board.get_hint_path(index, 1).is_empty():
				_set_instr(
					(
						"Sin paso para %s. Retoca una ruta."
						% grid_board.words[index].spanish_word.to_lower()
					)
				)
				return
	_set_instr(default_instruction)


func _set_instr(text: String) -> void:
	instr_lbl.text = text


func _set_mouse_passthrough(control: Control) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in control.get_children():
		if child is Control:
			_set_mouse_passthrough(child)


func _show_help() -> void:
	if _completing:
		return
	if _naming_pending:
		_practice_name()
		return
	if _dialogue_open:
		guide.point_at(continue_button)
		return
	for index: int in range(grid_board.words.size()):
		if index in grid_board.connected:
			continue
		# Los niveles avanzados muestran sólo dos pasos válidos, no la solución.
		var route: Array[Vector2i] = grid_board.get_hint_path(index, 0 if level_number == 1 else 2)
		if route.size() < 2:
			continue
		var points: Array[Vector2] = []
		for cell: Vector2i in route:
			points.append(
				grid_board.cell_to_local_position(cell) + Vector2.ONE * grid_board.tile_size * 0.5
			)
		used_route_hint = true
		guide.drag_path(grid_board, points)
		_set_instr(
			(
				"Continúa arrastrando desde la punta del camino."
				if not grid_board.paths[index].is_empty()
				else "Arrastra desde el animal hasta su destino."
			)
		)
		return
	guide.stop()
	_set_instr("Puedes volver a una ficha para rehacer su camino.")


func _on_invalid_move(reason: String, cell: Vector2i) -> void:
	AudioManager.play_sfx("camino_bloqueado")
	_set_instr(reason)
	var tile: Control = grid_board.tile_rects.get(cell)
	if tile:
		var tint: Color = tile.modulate
		var tween: Tween = create_tween()
		tween.tween_property(tile, "modulate", Color("f0a060"), 0.08)
		tween.tween_property(tile, "modulate", tint, 0.25)


## Cada casilla del camino suena una nota más aguda de la escala pentatónica.
func _on_path_length_changed(_word_index: int, length: int) -> void:
	if length <= 0:
		return
	var semitones: int = PATH_NOTES[(length - 1) % PATH_NOTES.size()]
	AudioManager.play_sfx("camino_trazo", pow(2.0, semitones / 12.0))


func _on_path_reset(_word: GridWordData, _word_index: int) -> void:
	AudioManager.play_sfx("camino_borrar")


func get_checkpoint_state() -> Dictionary:
	return (
		{
			"board": grid_board.get_path_state(),
			"board_variant": _board_variant,
			"complete": _completing,
			"dialogue_word": _dialogue_word_index,
			"dialogue_open": _dialogue_open,
			"named": _named_words,
			"attempt": _attempt.snapshot(),
			"recall_text": recall.first.text if _naming_pending else "",
			"scaffold": recall.scaffold_state(),
			"naming_pending": _naming_pending,
			"layout_seed": _name_seed
		}
		. duplicate(true)
	)


func _restore_destination_texts() -> void:
	for index: int in range(grid_board.words.size()):
		var word: GridWordData = grid_board.words[index]
		var label: Label = grid_board.destination_nodes[index].get_node("Label") as Label
		label.text = word.get_destination_text() if level_number == 1 else word.spanish_word
		label.tooltip_text = word.spanish_word
		if level_number > 1 or free_practice:
			label.add_theme_font_size_override(
				"font_size",
				15 if label.text.length() > 10 else (17 if label.text.length() > 5 else 20)
			)
			if free_practice:
				var font: Font = label.get_theme_font("font")
				var size: int = label.get_theme_font_size("font_size")
				while (
					size > 12
					and (
						font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
						> grid_board.tile_size - 8
					)
				):
					size -= 1
				label.add_theme_font_size_override("font_size", size)
			(grid_board.destination_nodes[index].get_node("House") as TextureRect).visible = (
				label.text.length() <= 10
			)


func _practice_name() -> void:
	if not _naming_pending:
		return
	mark_learning_help()
	recall.focus_answer()
	var word: GridWordData = grid_board.words[_dialogue_word_index]
	recall.caption.text = (
		"%s significa %s. Escríbelo para practicar."
		% [word.maya_word, word.spanish_word.to_lower()]
	)


func _submit_name() -> void:
	if not _naming_pending:
		return
	if not recall.ready_to_submit():
		return
	var word: GridWordData = grid_board.words[_dialogue_word_index]
	var result: Dictionary = WordMatcher.match_word(recall.first.text, word.maya_word)
	_attempt.observe(
		word.maya_word,
		result.correct,
		result.supported,
		ExerciseRecallFlow.phase(recall, level_number == 1)
	)
	if not result.correct:
		_attempt.miss()
		recall.advance_support()
		_save_progress()
		return
	_attempt.supported = _attempt.supported or result.supported
	var phase: String = ExerciseRecallFlow.phase(recall, level_number == 1)
	var evidence: Dictionary = _attempt.evidence([word.maya_word])
	if free_practice:
		practice_answer.emit(
			word.maya_word, phase, _attempt.context, _attempt.supported, _attempt.mistakes, evidence
		)
	else:
		GameManager.record_learning(
			[word.maya_word],
			phase,
			_attempt.context,
			_attempt.supported,
			_attempt.mistakes,
			evidence
		)
	_named_words.append(_dialogue_word_index)
	_naming_pending = false
	recall.hide()
	_restore_destination_texts()
	dialogue.show()
	continue_button.grab_focus()
	guide.watch_continue(continue_button)
	_save_progress()


func mark_learning_help() -> void:
	if grid_board.drawing or _dialogue_open and _dialogue_word_index not in _named_words:
		_attempt.use_content_help()
		_save_progress()


func _speed_up_arrival() -> void:
	if arrival_tween and arrival_tween.is_valid():
		arrival_tween.set_speed_scale(3.0)


func debug_can_answer() -> bool:
	return OS.is_debug_build() and _naming_pending and not _arrival_animating and not _completing


func debug_answer() -> void:
	if not debug_can_answer():
		return
	mark_learning_help()
	recall.debug_fill([grid_board.words[_dialogue_word_index].maya_word])
	_submit_name()


func _save_progress() -> void:
	if not free_practice:
		GameManager.checkpoint(self)
