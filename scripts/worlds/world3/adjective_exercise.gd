@tool
## Mundo 3, nivel 1 — Hechizos con adjetivos
## El jugador construye las frases del GDD combinando un sustantivo y un
## adjetivo. La primera vuelta ofrece traducciones; la segunda las retira.
extends Node2D

signal practice_answer(
	words: Array[String],
	phase: String,
	context: String,
	supported: bool,
	mistakes: int,
	evidence: Dictionary
)
signal practice_finished
signal practice_closed(completed: bool, repeat: bool)

var free_practice: bool = false
var host: String = ""
var previous_noun: String = ""
var used_hint: bool = false
var practice_done: bool = false

@export var content: ExerciseSet
@export var vary_combinations: bool = true
var _session_challenges: Array[ExerciseEntry] = []
var _combination_plan: Array[String] = []
var _combination_animals: Array[String] = []
var nouns: Array[ExerciseEntry]:
	get:
		return content.nouns
var adjectives: Array[ExerciseEntry]:
	get:
		return content.adjectives
var challenges: Array[ExerciseEntry]:
	get:
		return content.challenges if _session_challenges.is_empty() else _session_challenges

const PHRASE_BUILDER = preload("res://scripts/features/exercises/phrase_builder_controller.gd")

## Peticiones definidas por el GDD. Las frases se guardan completas para no
## intentar inferir las uniones morfológicas desde el código.

const COLOR_SUCCESS := Color("2e8b57")
const COLOR_ERROR := Color("b93c3c")

var _exercise: PhraseExerciseSession = PhraseExerciseSession.new()
var round_plan: Array[Dictionary]:
	get:
		return _exercise.plan
	set(value):
		_exercise.plan = value
var round_index: int:
	get:
		return _exercise.round_index
	set(value):
		_exercise.round_index = value
var selected_noun: String:
	get:
		return _exercise.selected[0]
	set(value):
		_exercise.selected[0] = value
var selected_adjective: String:
	get:
		return _exercise.selected[1]
	set(value):
		_exercise.selected[1] = value
var noun_buttons: Dictionary = {}
var adjective_buttons: Dictionary = {}
var _resolving: bool:
	get:
		return _exercise.resolving
	set(value):
		_exercise.resolving = value
var _awaiting_continue: bool:
	get:
		return _exercise.awaiting_continue
	set(value):
		_exercise.awaiting_continue = value
var _mistakes: int:
	get:
		return _exercise.attempt.mistakes
	set(value):
		_exercise.attempt.mistakes = value
var guide: LearningGuide
@onready var result_art: MeaningIllustration = $UI/FeedbackPanel/ResultArt
@onready var mission_progress: MissionProgress = $UI/MissionProgress
@onready var mission_break: MissionBreak = $UI/MissionBreak
var _help_stage: int = 0
var _blocks_seen: Array[int]:
	get:
		return _exercise.blocks_seen
	set(value):
		_exercise.blocks_seen = value
var _attempt: LearningAttempt:
	get:
		return _exercise.attempt
	set(value):
		_exercise.attempt = value
var _layout_seed: int:
	get:
		return _exercise.seed_value
	set(value):
		_exercise.seed_value = value
var _saved_scaffold: Dictionary:
	get:
		return _exercise.saved_scaffold
	set(value):
		_exercise.saved_scaffold = value
var _practice_fallback: bool:
	get:
		return _exercise.cards
	set(value):
		_exercise.cards = value
@onready var recall: RecallPanel = $UI/ChoicesPanel/RecallPanel

@onready var spell_panel: Panel = $UI/SpellPanel
@onready var choices_panel: Panel = $UI/ChoicesPanel
@onready var completion: CompletionOverlay = $UI/CompletionOverlay
@onready var animal_sprite: TextureRect = $UI/RequestPanel/Content/AnimalSprite
@onready var animal_name: Label = $UI/RequestPanel/Content/AnimalName
@onready var request_label: Label = $UI/RequestPanel/Content/RequestLabel
@onready var target_badge: RichTextLabel = $UI/RequestPanel/Content/TargetBadge
@onready var phase_label: Label = $UI/RequestPanel/Content/PhaseLabel
@onready var noun_slot: Label = $UI/SpellPanel/Content/Sentence/NounSlot
@onready var adjective_slot: Label = $UI/SpellPanel/Content/Sentence/AdjectiveSlot
@onready var translation_label: Label = $UI/SpellPanel/Content/TranslationLabel
@onready var noun_grid: GridContainer = $UI/ChoicesPanel/Content/NounGrid
@onready var adjective_grid: GridContainer = $UI/ChoicesPanel/Content/AdjectiveGrid
@onready var cast_button: Button = $UI/CastButton
@onready var feedback_label: Label = $UI/FeedbackPanel/FeedbackLabel
@onready var _feedback_left: float = feedback_label.offset_left
@onready var _feedback_color: Color = feedback_label.get_theme_color("font_color")
@onready var progress_label: Label = $UI/StatusPanel/StatusRow/ProgressLabel
@onready var instruction_label: Label = $UI/StatusPanel/StatusRow/InstructionLabel
@onready var magic_label: Label = $UI/TopBar/Bar/MagicLabel
@onready var libro: CanvasLayer = $LibroHechizos

const NEEDS: Dictionary = {
	"mayak|mejen": "Una mesa para mi rincón. Hay [color=#813a08][u]poco espacio[/u][/color].",
	"mayak|nojoch": "Una mesa donde quepan [color=#813a08][u]dos platos[/u][/color].",
	"mayak|chich": "Una mesa que [color=#813a08][u]aguante mucho peso[/u][/color].",
	"mayak|Jats'uts": "Quiero [color=#813a08][u]adornar[/u][/color] la mesa para la fiesta.",
	"k'áanche'|mejen": "Una silla para alguien [color=#813a08][u]muy pequeñito[/u][/color].",
	"k'áanche'|nojoch": "Una silla [color=#813a08][u]amplia[/u][/color] para mi amigo gigante.",
	"k'áanche'|chich": "Mi silla se tambalea. ¿Puedes [color=#813a08][u]reforzarla[/u][/color]?",
	"k'áanche'|Jats'uts": "Una silla [color=#813a08][u]con adornos[/u][/color] para la fiesta.",
	"k'áan|mejen": "Una hamaca para dos árboles [color=#813a08][u]muy juntos[/u][/color].",
	"k'áan|nojoch": "Una hamaca [color=#813a08][u]amplia[/u][/color] para descansar juntos.",
	"k'áan|chich": "Una hamaca que [color=#813a08][u]aguante mucho peso[/u][/color].",
	"k'áan|Jats'uts": "Una hamaca [color=#813a08][u]adornada[/u][/color] para el jardín.",
	"lak|mejen": "Un plato para un bocado [color=#813a08][u]diminuto[/u][/color].",
	"lak|nojoch": "Un plato donde quepa [color=#813a08][u]toda la fruta[/u][/color].",
	"lak|Jats'uts": "Un plato [color=#813a08][u]con adornos[/u][/color] para la fiesta.",
	"janal|ki'": "Quiero que la comida tenga un [color=#813a08][u]sabor delicioso[/u][/color]."
}
const WORKSHOP_TEST = preload("res://scripts/features/exercises/workshop_test.gd")
var experiment: WORKSHOP_TEST
const TRIAL = preload("res://scripts/features/exercises/spell_trial.gd")
var trial: TRIAL

const ActivityGuide = preload("res://scripts/ui/shared/activity_guide.gd")
@onready var activity: ActivityGuide = ActivityGuide.new()


func _ready() -> void:
	activity.install(self)
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return
	var issues: PackedStringArray = get_configuration_issues()
	if not issues.is_empty():
		push_error("Configuración incompleta: " + "; ".join(issues))
		return
	trial = TRIAL.new()
	SceneryMotion.new().attach($Background)
	$UI/TopBar/Bar/TitleLabel.text = ""
	NavigationIcon.new().attach(
		$UI/TopBar/Bar/BackButton,
		NavigationIcon.Action.BACK if free_practice else NavigationIcon.Action.MENU
	)
	NavigationIcon.new().attach($UI/TopBar/Bar/HelpButton, NavigationIcon.Action.HELP)
	NavigationIcon.new().attach($UI/TopBar/Bar/BookButton, NavigationIcon.Action.BOOK)
	trial.setup(feedback_label, _undo_quality)
	experiment = WORKSHOP_TEST.new()
	experiment.setup(trial.comparison, feedback_label)
	_setup_drop_slots()
	_build_choice_buttons()
	_configure_keyboard_navigation()
	cast_button.pressed.connect(_on_cast_pressed)
	recall.submitted.connect(_on_cast_pressed)
	recall.practice_requested.connect(_practice_with_cards)
	recall.support_used.connect(_on_recall_support)
	ExerciseRecallFlow.bind_support(recall, _attempt)
	recall.answer_changed.connect(_on_scaffold_changed)
	recall.first.text_changed.connect(_on_recall_changed)
	recall.second.text_changed.connect(_on_recall_changed)
	if free_practice:
		magic_label.hide()
		$UI/TopBar/Bar/BookButton.hide()
	else:
		GameManager.magic_points_changed.connect(_on_magic_points_changed)
		_on_magic_points_changed(GameManager.session.magic_points)
	completion.next_pressed.connect(_on_next_level_pressed)
	completion.replay_pressed.connect(_on_replay_pressed)
	completion.menu_pressed.connect(_on_menu_pressed)
	guide = LearningGuide.install(self, $UI/TopBar/Bar, _open_manual)
	mission_break.continued.connect(
		func():
			if recall.visible:
				recall.focus_answer()
				guide.watch_action(recall)
			else:
				_refresh_step()
				guide.watch_action(noun_slot)
	)
	var state: Dictionary = {} if free_practice else GameManager.get_scene_state(self)
	_exercise.restore_attempt(state)
	if vary_combinations:
		var session: Dictionary = CombinationVariation.exercises(content, state, _layout_seed, 3)
		if not session.is_empty():
			_session_challenges.assign(session.entries)
			_combination_plan.assign(session.ids)
			_combination_animals.assign(session.animals)
			for entry: ExerciseEntry in _session_challenges:
				entry.sprite = GameManager.get_visual_texture(entry.animal)
	if free_practice:
		_session_challenges = CombinationVariation.practice_orders(
			challenges, _layout_seed, host, previous_noun, false
		)
		for entry: ExerciseEntry in _session_challenges:
			entry.sprite = GameManager.get_visual_texture(entry.animal)
		for guided: bool in [true, false]:
			for index: int in challenges.size():
				round_plan.append({"challenge": index, "guided": guided})
	else:
		_build_round_plan(state)
	noun_grid.set_meta("layout_seed", _layout_seed)
	adjective_grid.set_meta("layout_seed", _layout_seed)
	_show_round()
	if recall.visible and state.has("noun"):
		recall.first.text = str(state.get("noun", ""))
		recall.second.text = str(state.get("adjective", ""))
	if not _resolving:
		var noun: String = str(state.get("noun", ""))
		var adjective: String = str(state.get("adjective", ""))
		if noun in noun_buttons:
			_select_noun(noun)
		if adjective in adjective_buttons:
			_select_adjective(adjective)
		if (
			bool(state.get("waiting", false))
			and noun == _current_challenge().noun
			and adjective == _current_challenge().adjective
		):
			_render_success(false)


func _checkpoint(deferred: bool = false) -> void:
	if free_practice:
		return
	if deferred:
		GameManager.schedule_checkpoint(self)
	else:
		GameManager.checkpoint(self)


func _build_round_plan(state: Dictionary = {}) -> void:
	var presented: Array[bool] = []
	for challenge: ExerciseEntry in challenges:
		presented.append(
			(
				GameManager.has_learned_word(challenge.noun)
				and GameManager.has_learned_word(challenge.adjective)
			)
		)
	_exercise.build_plan(challenges.size(), state, presented)


func _build_choice_buttons() -> void:
	noun_buttons = PHRASE_BUILDER.collect_buttons(noun_grid, _select_noun)
	adjective_buttons = PHRASE_BUILDER.collect_buttons(adjective_grid, _select_adjective)


func _configure_keyboard_navigation() -> void:
	PHRASE_BUILDER.configure_navigation(noun_grid, adjective_grid, cast_button)


func _setup_drop_slots() -> void:
	noun_slot.connect("word_dropped", _select_noun)
	adjective_slot.connect("word_dropped", _select_adjective)


func _show_round() -> void:
	guide.stop()
	mission_break.hide()
	if round_index >= round_plan.size():
		_finish_level()
		return
	var continuing: bool = _exercise.begin_round(
		"workshop",
		_current_challenge().animal,
		[_current_challenge().noun, _current_challenge().adjective]
	)
	recall.hide()
	ExerciseRecallFlow.expand_for_recall(choices_panel, spell_panel, recall, false)
	$UI/ChoicesPanel/Content.show()
	_help_stage = 0
	selected_noun = ""
	selected_adjective = ""
	experiment.clear()
	trial.clear()
	result_art.hide()
	PHRASE_BUILDER.clear_mark(noun_slot)
	PHRASE_BUILDER.clear_mark(adjective_slot)
	feedback_label.text = "Elige el objeto."
	feedback_label.offset_left = _feedback_left
	feedback_label.add_theme_color_override("font_color", _feedback_color)
	var challenge: ExerciseEntry = _current_challenge()
	var guided: bool = _is_guided_phase()
	if guided and not free_practice:
		GameManager.learn_word(challenge.noun)
		GameManager.learn_word(challenge.adjective)
	animal_sprite.texture = challenge.sprite
	animal_name.text = challenge.animal
	phase_label.text = (
		"Práctica con tarjetas" if _practice_fallback else ("Práctica" if guided else "Recuerdo")
	)
	request_label.text = "Ayuda a %s" % challenge.animal
	target_badge.text = "Necesito:\n" + challenge.translation
	if guided and content.allows_combinations(3):
		var key: String = CombinationCatalog.key(challenge.noun, challenge.adjective)
		target_badge.text = NEEDS.get(key, target_badge.text)
	instruction_label.text = ""
	translation_label.text = ""
	_update_slots()
	_update_choice_labels()
	PHRASE_BUILDER.show_even_choices(noun_buttons, challenge.noun, round_index)
	PHRASE_BUILDER.show_even_choices(adjective_buttons, challenge.adjective, round_index)
	_configure_keyboard_navigation()
	_set_choices_enabled(true)
	cast_button.text = "Crear ✦"
	_refresh_step()
	if not guided and not _practice_fallback:
		$UI/ChoicesPanel/Content.hide()
		ExerciseRecallFlow.prepare(
			recall,
			["Objeto", "Cómo es"],
			[challenge.noun, challenge.adjective],
			_attempt,
			_saved_scaffold if continuing else {}
		)
		_saved_scaffold = {}
		ExerciseRecallFlow.expand_for_recall(choices_panel, spell_panel, recall, true)
		feedback_label.text = "Recuerda las dos palabras de la petición."
		cast_button.disabled = false
	mission_progress.update_progress(round_index, round_plan.size(), _phase_caption())
	progress_label.text = (
		"Episodio %d · %s %d / %d"
		% [
			_exercise.episode_number(),
			"Aprende" if guided else "Repasa",
			_exercise.phase_position(),
			_exercise.phase_size()
		]
	)
	PHRASE_BUILDER.focus_first_visible(noun_grid)
	if (
		not free_practice
		and round_index == 0
		and "phrases" not in GameManager.session.tutorials_seen
	):
		call_deferred("_show_help")
	else:
		guide.watch_action(noun_slot)
	_show_block()
	_checkpoint()


func _phase_caption() -> String:
	return (
		"El taller · %d / %d · %s"
		% [
			round_index + 1,
			round_plan.size(),
			ExerciseRecallFlow.caption(recall, _is_guided_phase(), _practice_fallback)
		]
	)


func _show_block() -> void:
	if _exercise.is_phase_start() and round_index not in _blocks_seen:
		_blocks_seen.append(round_index)
		guide.stop()
		var recent: ExerciseEntry = challenges[int(round_plan[round_index - 1].challenge)]
		mission_break.show_episode(
			_exercise.episode_number(),
			_is_guided_phase(),
			"tamano",
			recent.noun,
			recent.adjective,
			recent.animal
		)


func _refresh_step() -> void:
	ExercisePresentation.focus_step(noun_grid, adjective_grid, not selected_noun.is_empty())
	$UI/ChoicesPanel/Content/NounHeading.text = (
		"1 · Objeto" + ("  · elegido" if not selected_noun.is_empty() else "")
	)
	$UI/ChoicesPanel/Content/AdjectiveHeading.text = (
		"2 · Cómo es" + ("  · elegido" if not selected_adjective.is_empty() else "")
	)


func _current_challenge() -> ExerciseEntry:
	return challenges[_exercise.challenge_index()]


func _is_guided_phase() -> bool:
	return _exercise.is_guided()


func _update_choice_labels() -> void:
	var guided: bool = _is_guided_phase()
	var bridge: bool = not guided and _exercise.episode_number() == 1
	for noun: ExerciseEntry in nouns:
		var button: Button = noun_buttons[noun.maya]
		button.text = (
			"%s\n%s" % [noun.maya, str(noun.spanish).capitalize()] if bridge else noun.maya
		)
		button.icon = GameManager.get_visual_texture(noun.maya) if guided else null
	for adjective: ExerciseEntry in adjectives:
		var button: Button = adjective_buttons[adjective.maya]
		button.text = (
			"%s\n%s" % [adjective.maya, str(adjective.spanish).capitalize()]
			if bridge
			else adjective.maya
		)
		button.icon = QualityCue.texture_for(adjective.maya) if guided else null


func _select_noun(word: String) -> void:
	if _resolving:
		return
	guide.stop()
	selected_noun = word
	if recall.visible:
		recall.first.text = word
		return
	_refresh_step()
	_update_slots()
	_update_button_states()
	_celebrate_selection(noun_slot)


func _select_adjective(word: String) -> void:
	if _resolving:
		return
	guide.stop()
	selected_adjective = word
	if recall.visible:
		recall.second.text = word
		return
	_refresh_step()
	_update_slots()
	_update_button_states()
	_celebrate_selection(adjective_slot)


func _undo_quality() -> void:
	if trial.visible and not _resolving and not recall.visible:
		_select_adjective("")
		PHRASE_BUILDER.focus_first_visible(adjective_grid)


func _celebrate_selection(slot: Control) -> void:
	trial.clear()
	result_art.hide()
	feedback_label.offset_left = _feedback_left
	PHRASE_BUILDER.clear_mark(slot)
	PHRASE_BUILDER.celebrate(
		slot,
		feedback_label,
		"Elige cómo es." if selected_adjective.is_empty() else "¡Crea el objeto!",
		_feedback_color
	)
	trial.compare(selected_noun, selected_adjective)
	experiment.offer(selected_noun, selected_adjective)
	_checkpoint()
	if (
		not free_practice
		and round_index == 0
		and "phrases" not in GameManager.session.tutorials_seen
	):
		_show_help()
	else:
		guide.watch_action(
			adjective_slot as Control if selected_adjective.is_empty() else cast_button
		)


func _update_slots() -> void:
	noun_slot.text = "objeto"
	if selected_noun != "":
		noun_slot.text = selected_noun
	adjective_slot.text = selected_adjective if selected_adjective != "" else "cómo es"
	cast_button.disabled = selected_noun == "" or selected_adjective == "" or _resolving


func _update_button_states() -> void:
	PHRASE_BUILDER.set_button_states(
		noun_buttons, selected_noun, adjective_buttons, selected_adjective
	)


func _set_choices_enabled(enabled: bool) -> void:
	PHRASE_BUILDER.set_enabled(noun_buttons, adjective_buttons, enabled)
	_update_button_states()
	cast_button.disabled = not enabled or selected_noun == "" or selected_adjective == ""


func _on_cast_pressed() -> void:
	if _exercise.advance():
		_show_round()
		return
	if _resolving:
		return
	var challenge: ExerciseEntry = _current_challenge()
	if recall.visible and not recall.ready_to_submit():
		return
	var answers: Array = recall.values() if recall.visible else [selected_noun, selected_adjective]
	if not _exercise.submit(
		answers,
		[challenge.noun, challenge.adjective],
		recall.visible,
		ExerciseRecallFlow.phase(recall, _is_guided_phase())
	):
		_show_incorrect_feedback(challenge)
		return
	AudioManager.play_sfx("acierto")
	AudioManager.play_sfx("hechizo_lanzar")
	var practiced: Array[String] = [challenge.noun, challenge.adjective]
	var phase: String = ExerciseRecallFlow.phase(recall, _is_guided_phase())
	var evidence: Dictionary = _attempt.evidence(practiced)
	if free_practice:
		used_hint = used_hint or _attempt.supported or _practice_fallback
		practice_answer.emit(
			practiced, phase, _attempt.context, _attempt.supported, _attempt.mistakes, evidence
		)
	else:
		for word: String in practiced:
			GameManager.learn_word(word)
		GameManager.record_learning(
			practiced, phase, _attempt.context, _attempt.supported, _attempt.mistakes, evidence
		)
		GameManager.mark_tutorial_seen("phrases")
	_render_success(true)


func _show_incorrect_feedback(challenge: ExerciseEntry) -> void:
	if _is_guided_phase():
		target_badge.text = "Necesito:\n" + challenge.translation
	AudioManager.play_sfx("error_suave")
	_exercise.miss()
	guide.stop()
	experiment.clear()
	trial.clear()
	result_art.hide()
	feedback_label.offset_left = _feedback_left
	CharacterReaction.play(animal_sprite, false)
	var noun_ok: bool = selected_noun == str(challenge.noun)
	var adjective_ok: bool = selected_adjective == str(challenge.adjective)
	if not noun_ok and not adjective_ok:
		feedback_label.text = "Revisa la petición. Cambia el objeto y cómo es."
	elif not noun_ok:
		feedback_label.text = (
			"Cómo es: ✓. Elige el objeto que pidió %s." % str(challenge.animal_spanish).to_lower()
		)
	else:
		feedback_label.text = "Objeto: ✓. Cambia cómo es."
	feedback_label.add_theme_color_override("font_color", COLOR_ERROR)
	UIEffects.shake(self, choices_panel, 8.0)
	_pulse_error_slots(noun_ok, adjective_ok)
	PHRASE_BUILDER.mark_slot(noun_slot, noun_ok)
	PHRASE_BUILDER.mark_slot(adjective_slot, adjective_ok)
	if recall.visible:
		recall.advance_support()
	elif _mistakes >= 2:
		_help_stage = mini(_mistakes - 2, 2)
		_show_help()
	_checkpoint()


func _pulse_error_slots(noun_ok: bool, adjective_ok: bool) -> void:
	for slot: Control in [noun_slot, adjective_slot]:
		var is_ok: bool = noun_ok if slot == noun_slot else adjective_ok
		if is_ok:
			continue
		slot.pulse_error()


func _phrase_noun(phrase: String) -> String:
	return phrase.get_slice(" · ", 0)


func _finish_level() -> void:
	_exercise.finish()
	guide.stop()
	if free_practice:
		practice_done = true
		completion.show()
		completion.panel.hide()
		practice_finished.emit()
		return
	GameManager.complete_level(3, 1)
	completion.show_completion(
		"¡Objetos a la medida!",
		"Tus palabras cambian los objetos. Sal a probarlas con tus amigos.",
		"Pasear por la aldea →"
	)
	_checkpoint()


func _on_magic_points_changed(_value: int) -> void:
	magic_label.text = GameManager.recovered_pages_text()


func _safe_navigate(key: String) -> void:
	var was_resolving: bool = _resolving
	_resolving = true
	if not GameManager.go_to_scene(key):
		_resolving = was_resolving
		feedback_label.text = "No se pudo abrir el destino. Puedes reintentar o volver al menú."


func _on_menu_pressed() -> void:
	if free_practice:
		practice_closed.emit(practice_done, false)
		return
	_safe_navigate("main_menu")


func _on_next_level_pressed() -> void:
	if free_practice:
		practice_closed.emit(practice_done, false)
		return
	GameManager.go_to_scene("world3_mission1")


func _on_book_pressed() -> void:
	libro.show_book($UI/TopBar/Bar/BookButton)


func _on_replay_pressed() -> void:
	if free_practice:
		practice_closed.emit(practice_done, true)
		return
	GameManager.replay_scene(GameManager.scene_key_for(self))


func _render_success(animate: bool) -> void:
	experiment.clear()
	trial.clear()
	_exercise.resolve()
	var result: ExerciseEntry = _current_challenge()
	ExerciseRecallFlow.expand_for_recall(choices_panel, spell_panel, recall, true)
	$UI/ChoicesPanel/Content.hide()
	recall.show_result(result.noun, result.adjective, result.phrase, result.translation)
	mission_progress.update_progress(
		round_index + 1,
		round_plan.size(),
		"El taller · %d / %d · ¡Creado!" % [round_index + 1, round_plan.size()]
	)
	guide.stop()
	_set_choices_enabled(false)
	var challenge: ExerciseEntry = _current_challenge()
	noun_slot.text = _phrase_noun(challenge.phrase)
	adjective_slot.text = challenge.adjective
	PHRASE_BUILDER.mark_slot(noun_slot, true)
	PHRASE_BUILDER.mark_slot(adjective_slot, true)
	translation_label.text = "%s\n%s" % [challenge.phrase, challenge.translation]
	translation_label.add_theme_color_override("font_color", COLOR_SUCCESS)
	feedback_label.text = "✓ ¡Ya está a su medida!"
	feedback_label.add_theme_color_override("font_color", COLOR_SUCCESS)
	result_art.show()
	feedback_label.offset_left = maxf(_feedback_left, result_art.position.x + result_art.size.x + 9)
	result_art.show_meaning(challenge.noun, challenge.adjective)
	cast_button.text = "Continuar →"
	cast_button.disabled = false
	cast_button.grab_focus()
	guide.watch_continue(cast_button)
	if animate:
		result_art.celebrate()
		CharacterReaction.play(animal_sprite)
		if not free_practice:
			guide.page_to_book(
				result_art.global_position, $UI/TopBar/Bar/BookButton.get_global_rect().get_center()
			)
	_checkpoint()


func _open_manual() -> void:
	if free_practice:
		used_hint = true
	activity.alternate = not _awaiting_continue and _current_challenge().noun == "lak"
	activity.spells(
		"write" if recall.visible else ("choose" if selected_noun.is_empty() else "quality"),
		false,
		_show_help
	)


func _show_help() -> void:
	if mission_break.visible:
		guide.point_at(mission_break.continue_button)
		return
	if _awaiting_continue:
		guide.point_at(cast_button)
		return
	if _resolving:
		return
	if recall.visible:
		_attempt.guidance = true
		_checkpoint()
		recall.explain_support()
		guide.highlight(recall)
		return
	mark_learning_help()
	var challenge: ExerciseEntry = _current_challenge()
	var needs_noun: bool = selected_noun != challenge.noun
	var grid: Control = noun_grid if needs_noun else adjective_grid
	var slot: Control = noun_slot if needs_noun else adjective_slot
	if not needs_noun and selected_adjective == challenge.adjective:
		guide.point_at(cast_button)
		feedback_label.text = "Usa el hechizo para transformar el objeto."
		return
	if (
		(
			not free_practice
			and round_index == 0
			and "phrases" not in GameManager.session.tutorials_seen
		)
		or _help_stage >= 2
	):
		var button: Control = (
			noun_buttons[challenge.noun] if needs_noun else adjective_buttons[challenge.adjective]
		)
		guide.drag_between(button, slot)
	elif _help_stage == 0:
		guide.highlight(slot)
	else:
		guide.highlight(grid)
	_help_stage += 1
	feedback_label.text = "Elige el objeto." if needs_noun else "Elige cómo es."


func get_checkpoint_state() -> Dictionary:
	var answers: Array = (
		recall.values()
		if recall.visible and not recall.is_showing_result()
		else [selected_noun, selected_adjective]
	)
	var state: Dictionary = _exercise.snapshot(
		"noun", "adjective", answers, recall.scaffold_state()
	)
	if not _combination_plan.is_empty():
		state.merge(
			{
				"combination_plan": _combination_plan.duplicate(),
				"combination_animals": _combination_animals.duplicate()
			}
		)
	return state.duplicate(true)


func _on_recall_support() -> void:
	_attempt.supported = true
	_checkpoint()


func mark_learning_help() -> void:
	if not _resolving:
		_attempt.use_content_help()
		_checkpoint()


func _practice_with_cards() -> void:
	mark_learning_help()
	_practice_fallback = true
	ExerciseRecallFlow.expand_for_recall(choices_panel, spell_panel, recall, false)
	recall.hide()
	$UI/ChoicesPanel/Content.show()
	_update_choice_labels()
	_refresh_step()
	phase_label.text = "Práctica con tarjetas"
	mission_progress.update_progress(round_index, round_plan.size(), _phase_caption())
	feedback_label.text = "Practiquemos con las tarjetas."
	PHRASE_BUILDER.focus_first_visible(noun_grid)
	_checkpoint()


func _on_recall_changed(_text: String) -> void:
	if recall.visible and not _resolving:
		cast_button.disabled = false


func get_configuration_issues() -> PackedStringArray:
	if content == null:
		return PackedStringArray(["Asigna el recurso content del ejercicio."])
	return content.get_configuration_issues(3)


func _get_configuration_warnings() -> PackedStringArray:
	return get_configuration_issues()


func _on_scaffold_changed() -> void:
	if recall.visible and not recall.is_preparing():
		phase_label.text = ExerciseRecallFlow.caption(recall, false, false)
		mission_progress.update_progress(round_index, round_plan.size(), _phase_caption())
		_checkpoint(true)


func debug_can_answer() -> bool:
	return (
		OS.is_debug_build()
		and not _resolving
		and not _awaiting_continue
		and not mission_break.visible
	)


func debug_answer() -> void:
	if not debug_can_answer():
		return
	mark_learning_help()
	var challenge: ExerciseEntry = _current_challenge()
	if recall.visible:
		recall.debug_fill([challenge.noun, challenge.adjective])
	else:
		_select_noun(challenge.noun)
		_select_adjective(challenge.adjective)
	_on_cast_pressed()
