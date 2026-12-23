@tool
## Mundo 4, nivel 2 — Las piedras que cuentan.
## En el tianguis, Kalin registra semillas para compartir con números del 1 al 50.
## Las piezas representan puntos, barras y el cero en dos pisos (unidades abajo,
## veintenas arriba). Las reglas viven
## en CountingSession; este controlador sólo presenta y conecta la entrada.
extends Node2D

signal practice_finished
signal practice_closed(completed: bool, repeat: bool)

var free_practice: bool = false
var host: String = ""
var used_hint: bool = false
var clean_round: bool = true
var guests: Array[String] = []
var previous_targets: Array[int] = []

const COLOR_SUCCESS := Color("2e8b57")
const COLOR_ERROR := Color("b93c3c")
## Notas pentatónicas (semitonos) para que cada grano suene un poco más agudo.
const COUNT_NOTES: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]

@export var content: CountingSet

const BASKET = preload("res://scripts/features/counting/seed_basket.gd")
const COURT = preload("res://scripts/features/counting/seed_courtyard.gd")
const CARRY = preload("res://scripts/features/counting/seed_carry.gd")
var carry: CARRY
var crop: TextureRect
var basket: BASKET
var patio: COURT
const SEED_HELP = preload("res://scripts/features/counting/seed_help.gd")
var slides: SEED_HELP
var guide: LearningGuide
var _session: CountingSession = CountingSession.new()
var _help_stage: int = 0
var _navigating: bool = false

@onready var header: LevelHeader = $UI/LevelHeader
@onready var round_label: Label = $UI/RequestPanel/Content/RoundLabel
@onready var animal_sprite: TextureRect = $UI/RequestPanel/Content/AnimalSprite
@onready var animal_label: Label = $UI/RequestPanel/Content/AnimalLabel
@onready var target_label: Label = $UI/RequestPanel/Content/TargetNumber
@onready var request_label: Label = $UI/RequestPanel/Content/AskLabel
@onready var hint_label: Label = $UI/RequestPanel/Content/HintLabel
@onready var provision: CountingProvision = $UI/StagePanel/Provision
@onready var upper_floor: Button = $UI/StagePanel/Tablet/UpperFloor
@onready var lower_floor: Button = $UI/StagePanel/Tablet/LowerFloor
@onready var upper_numeral: NumeralView = $UI/StagePanel/Tablet/UpperFloor/Numeral
@onready var lower_numeral: NumeralView = $UI/StagePanel/Tablet/LowerFloor/Numeral
@onready var dot_button: Button = $UI/StagePanel/Pieces/DotButton
@onready var bar_button: Button = $UI/StagePanel/Pieces/BarButton
@onready var shell_button: Button = $UI/StagePanel/Pieces/ShellButton
@onready var clear_button: Button = $UI/StagePanel/Pieces/ClearButton
@onready var feedback_label: Label = $UI/FeedbackPanel/FeedbackLabel
@onready var _feedback_color: Color = feedback_label.get_theme_color("font_color")
@onready var mission_progress: MissionProgress = $UI/MissionProgress
@onready var action_button: Button = $UI/ActionButton
@onready var completion: CompletionOverlay = $UI/CompletionOverlay
@onready var libro: CanvasLayer = $LibroHechizos


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return
	var issues: PackedStringArray = get_configuration_issues()
	if not issues.is_empty():
		push_error("Configuración incompleta: " + "; ".join(issues))
		return
	header.menu_pressed.connect(_on_menu_pressed)
	SceneryMotion.new().attach($Background)
	header.book_pressed.connect(_on_book_pressed)
	completion.next_pressed.connect(_on_next_pressed)
	completion.replay_pressed.connect(_on_replay_pressed)
	completion.menu_pressed.connect(_on_menu_pressed)
	action_button.pressed.connect(_on_action_pressed)
	upper_floor.pressed.connect(_on_floor_pressed.bind(MayaNumeral.Floor.TWENTIES))
	lower_floor.pressed.connect(_on_floor_pressed.bind(MayaNumeral.Floor.UNITS))
	dot_button.pressed.connect(_on_dot_pressed)
	bar_button.pressed.connect(_on_bar_pressed)
	shell_button.pressed.connect(_on_shell_pressed)
	clear_button.pressed.connect(_on_clear_pressed)
	slides = SEED_HELP.new()
	slides.install(self)
	slides.hint_requested.connect(_show_help)
	guide = LearningGuide.install(self, $UI/LevelHeader/Bar, _manual)
	basket = BASKET.new()
	$UI/StagePanel.add_child(basket)
	basket.setup(provision, upper_numeral)
	basket.change.connect(_adjust)
	carry = CARRY.new()
	$UI.add_child(carry)
	carry.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	carry.hide()
	crop = TextureRect.new()
	crop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	animal_sprite.add_child(crop)
	crop.size = Vector2(78, 91)
	crop.position = Vector2(220, 29)
	patio = COURT.new()
	patio.blocked = func() -> bool: return libro.visible or _navigating
	$UI.add_child(patio)
	patio.chosen.connect(_choose)
	var state: Dictionary = {} if free_practice else GameManager.get_scene_state(self)
	if not state.has("layout_seed"):
		state.layout_seed = randi_range(1, 2000000000)
	_session.restore(state, content)
	if free_practice:
		header.use_return_button()
		header.book_button.hide()
		header.magic_label.hide()
		_prepare_garden()
	for plot: int in 3:
		patio.set_gardener(plot, GameManager.get_visual_texture(_session.gardener(content, plot)))
	patio.introduced = state.get("in_patio", false) == true or _session.round_index > 1
	_show_round()
	if state.get("in_patio", false) == true and _session.waiting and _visit_due():
		_on_action_pressed()


## Número que se busca en la ronda actual.
func _checkpoint() -> void:
	if not free_practice:
		GameManager.checkpoint(self)


func _prepare_garden() -> void:
	# Solo se modifica la copia de esta visita. Cada parcela tiene un vecino.
	content = content.duplicate() as CountingSet
	content.requesters = content.requesters.duplicate()
	content.requesters.shuffle()
	if not previous_targets.is_empty() and _session.targets(content) == previous_targets:
		_session.restore({"layout_seed": _session.seed_value + 1}, content)
	if not host.is_empty():
		var slot: int = _session.seed_value % content.requesters.size()
		var other: int = content.requesters.find(host)
		if other >= 0:
			content.requesters[other] = content.requesters[slot]
		content.requesters[slot] = host
	for plot: int in 3:
		guests.append(_session.gardener(content, plot))


func current_target() -> int:
	return _session.target(content)


# ─── Rondas ──────────────────────────────────────────────────────────────────
func _show_round() -> void:
	guide.stop()
	_help_stage = 0
	if _session.is_finished(content.round_count):
		_finish_level()
		return
	var target: int = current_target()
	crop.visible = not _session.gardens.is_empty()
	if crop.visible:
		crop.texture = COURT.SCENERY[_session.gardens.back()]
	var requester: String = _session.requester(content)
	if free_practice and _session.gardens.is_empty():
		requester = guests[0]
	round_label.text = "Reparto %d de %d" % [_session.round_index + 1, content.round_count]
	animal_label.text = requester
	animal_sprite.texture = GameManager.get_visual_texture(requester)
	AnimalPortrait.present(animal_sprite, requester)
	request_label.text = content.request_text
	provision.show_quantity(0, false)
	provision.hide()
	$UI/StagePanel/ProvisionCaption.hide()
	$UI/StagePanel/Legend.show()
	target_label.text = str(target)
	hint_label.text = (
		_breakdown(target) if _session.is_guided(content) else "Escríbelo con piezas mayas."
	)
	_set_feedback("Elige un piso de la tablilla y pon piezas.", _feedback_color)
	_set_pieces_enabled(true)
	action_button.text = "Comprobar ✦"
	action_button.disabled = false
	_refresh_tablet()
	_mode(_session.task(content) != CountingSession.Task.WRITE and not _session.waiting)
	_update_progress()
	if _session.waiting:
		_render_success(false)
	else:
		if basket.visible:
			basket.buttons[1].grab_focus()
		else:
			dot_button.grab_focus()
		if (
			not free_practice
			and _session.round_index == 0
			and "numbers" not in GameManager.session.tutorials_seen
		):
			call_deferred("_show_help")
	_checkpoint()


## Cómo se reparte el número entre los pisos, en palabras sencillas.
func _breakdown(number: int) -> String:
	var twenties: int = MayaNumeral.twenties_of(number)
	var units: int = MayaNumeral.units_of(number)
	var below: String = (
		"la concha del cero" if units == 0 else "%d (%s)" % [units, _pieces_text(units)]
	)
	if twenties == 0:
		return "%d = %s" % [number, _pieces_text(units)]
	return (
		"%d = %d %s arriba y %s abajo"
		% [number, twenties, "veintena" if twenties == 1 else "veintenas", below]
	)


func _pieces_text(units: int) -> String:
	var bars: int = MayaNumeral.bars_of(units)
	var dots: int = MayaNumeral.dots_of(units)
	var parts: PackedStringArray = []
	if bars > 0:
		parts.append("%d %s" % [bars, "varita" if bars == 1 else "varitas"])
	if dots > 0:
		parts.append("%d %s" % [dots, "grano" if dots == 1 else "granos"])
	return " y ".join(parts)


# ─── Entrada ─────────────────────────────────────────────────────────────────
func _on_floor_pressed(selected: MayaNumeral.Floor) -> void:
	if _session.waiting:
		_refresh_tablet()
		return
	guide.stop()
	_session.select_floor(selected)
	AudioManager.play_sfx("palabra_tomar")
	_set_feedback(
		(
			"Piso de arriba: cada grano vale veinte."
			if selected == MayaNumeral.Floor.TWENTIES
			else "Piso de abajo: granos de uno y varitas de cinco."
		),
		_feedback_color
	)
	_refresh_tablet()
	_checkpoint()


func _on_dot_pressed() -> void:
	_place(_session.add_dot)


func _on_bar_pressed() -> void:
	_place(_session.add_bar)


func _on_shell_pressed() -> void:
	_place(_session.add_shell)


func _place(action: Callable) -> void:
	if _session.waiting:
		return
	guide.stop()
	var result: CountingSession.Placement = action.call()
	match result:
		CountingSession.Placement.ADDED:
			var note: int = COUNT_NOTES[mini(_session.units, COUNT_NOTES.size() - 1)]
			AudioManager.play_sfx("camino_trazo", pow(2.0, note / 12.0))
		CountingSession.Placement.MERGED:
			AudioManager.play_sfx("chispas_magia")
			_set_feedback("¡Cinco granos se juntan en una varita!", _feedback_color)
		CountingSession.Placement.CARRIED:
			AudioManager.play_sfx("portal_energia")
			_set_feedback(
				"¡Veinte suben como un grano al piso de arriba! Lo que sobra se queda abajo.",
				_feedback_color
			)
		CountingSession.Placement.SHELL:
			AudioManager.play_sfx("palabra_soltar")
			_set_feedback("La concha marca que en este piso no hay nada: cero.", _feedback_color)
		CountingSession.Placement.FULL:
			AudioManager.play_sfx("camino_bloqueado")
			_set_feedback(
				(
					"En el piso de arriba caben hasta %d granos." % MayaNumeral.MAX_TWENTIES
					if _session.active_floor == MayaNumeral.Floor.TWENTIES
					else "La tablilla ya está llena. Borra y vuelve a contar."
				),
				COLOR_ERROR
			)
		CountingSession.Placement.SHELL_TAKEN:
			AudioManager.play_sfx("camino_bloqueado")
			_set_feedback("La concha va en el piso de abajo cuando está vacío.", COLOR_ERROR)
	_refresh_tablet()
	if result == CountingSession.Placement.CARRIED:
		carry.group(lower_numeral, upper_numeral)
	_checkpoint()


func _on_clear_pressed() -> void:
	if _session.waiting:
		return
	_session.remove_piece()
	_refresh_tablet()
	AudioManager.play_sfx("camino_borrar")
	_checkpoint()


func _on_action_pressed() -> void:
	if _navigating or _session.is_finished(content.round_count):
		return
	if patio.visible:
		return
	if _session.waiting:
		if _visit_due():
			guide.stop()
			patio.enter(_session.gardens)
			_checkpoint()
			return
		_advance_round()
		return
	var target: int = current_target()
	if _session.is_solved(target):
		_resolve()
		return
	clean_round = false
	_session.miss()
	AudioManager.play_sfx("error_suave")
	CharacterReaction.play(animal_sprite, false)
	if basket.visible:
		_set_feedback(
			"Faltan semillas." if _session.numeral_value() < target else "Retira algunas semillas.",
			COLOR_ERROR
		)
	else:
		_set_feedback(_mistake_hint(target), COLOR_ERROR)
	if _session.mistakes >= 2:
		_help_stage = 2
		_show_help()
	_checkpoint()


func _mistake_hint(target: int) -> String:
	var built: int = _session.numeral_value()
	if built == target:
		return "Ya vale %d, pero el piso de abajo está vacío: pon la concha del cero." % target
	if (
		_session.twenties != MayaNumeral.twenties_of(target)
		and _session.units == MayaNumeral.units_of(target)
	):
		return "Abajo está bien. Revisa el piso de arriba: cada grano vale veinte."
	return (
		"Tu numeral vale %d y buscas %d: %s."
		% [built, target, "agrega piezas" if built < target else "quita piezas"]
	)


# ─── Acierto ─────────────────────────────────────────────────────────────────
func _resolve() -> void:
	AudioManager.play_sfx("acierto")
	if not free_practice:
		GameManager.mark_tutorial_seen("numbers")
	_render_success(true)


func _render_success(animate: bool) -> void:
	_session.waiting = true
	_mode(false)
	guide.stop()
	var target: int = current_target()
	_set_feedback(
		(
			"✓ Una semilla lista para compartir. ¡Gracias, Kalin!"
			if target == 1
			else "✓ %d semillas listas para compartir. ¡Gracias, Kalin!" % target
		),
		COLOR_SUCCESS
	)
	$UI/StagePanel/Legend.hide()
	provision.show()
	provision.show_quantity(target, animate)
	$UI/StagePanel/ProvisionCaption.show()
	_set_pieces_enabled(false)
	_refresh_tablet()
	action_button.text = "Continuar →"
	if _visit_due():
		action_button.text = "Al patio →"
	action_button.disabled = false
	action_button.grab_focus()
	mission_progress.update_progress(
		_session.round_index + 1,
		content.round_count,
		"El tianguis · %d / %d · ¡Listo!" % [_session.round_index + 1, content.round_count]
	)
	if animate:
		CharacterReaction.play(animal_sprite)
		guide.watch_continue(action_button)
	_checkpoint()


func _finish_level() -> void:
	guide.stop()
	_set_pieces_enabled(false)
	action_button.disabled = true
	if free_practice:
		completion.show()
		completion.panel.hide()
		practice_finished.emit()
		return
	GameManager.complete_level(4, 2)
	completion.show_completion(
		"¡El reparto está listo!",
		"Contaste las semillas y las repartiste con los vecinos." + " Ahora podemos compartirlas.",
		"Al portal →"
	)
	_checkpoint()


# ─── Presentación ────────────────────────────────────────────────────────────
func _refresh_tablet() -> void:
	carry.settle()
	upper_numeral.show_value(_session.twenties)
	lower_numeral.show_value(_session.units, _session.shell)
	upper_floor.set_pressed_no_signal(_session.active_floor == MayaNumeral.Floor.TWENTIES)
	lower_floor.set_pressed_no_signal(_session.active_floor == MayaNumeral.Floor.UNITS)
	var upper: bool = _session.active_floor == MayaNumeral.Floor.TWENTIES
	bar_button.disabled = _session.waiting or upper
	shell_button.disabled = _session.waiting or upper


func _set_pieces_enabled(enabled: bool) -> void:
	for button: Button in [upper_floor, lower_floor, dot_button, bar_button, shell_button]:
		button.disabled = not enabled
	clear_button.disabled = not enabled


func _manual() -> void:
	if free_practice:
		used_hint = true
	if slides.visible:
		slides.dismiss()
	elif patio.visible:
		slides.show_page(3)
	elif _session.waiting or _session.is_finished(content.round_count):
		_show_help()
	else:
		guide.stop()
		slides.show_page(int(_session.task(content)))


func _show_help() -> void:
	if _session.is_finished(content.round_count) or _navigating:
		return
	if patio.visible:
		patio.suggest()
		return
	if _session.waiting:
		guide.point_at(action_button)
		return
	if basket.visible:
		var difference: int = current_target() - _session.numeral_value()
		if difference == 0:
			guide.point_at(action_button)
		else:
			var step: int = 20 if absi(difference) >= 20 else (5 if absi(difference) >= 5 else 1)
			guide.click_at(basket.buttons[step * signi(difference)])
		return
	guide.click_at(_help_target(current_target()))
	_help_stage += 1


## El siguiente control que acerca la tablilla al número buscado.
func _help_target(target: int) -> Control:
	var wanted_twenties: int = MayaNumeral.twenties_of(target)
	var wanted_units: int = MayaNumeral.units_of(target)
	if _session.twenties > wanted_twenties or _session.units > wanted_units:
		return clear_button
	if _session.twenties < wanted_twenties:
		if _session.active_floor != MayaNumeral.Floor.TWENTIES:
			return upper_floor
		return dot_button
	if _session.active_floor != MayaNumeral.Floor.UNITS:
		return lower_floor
	if _session.units < wanted_units:
		return bar_button if wanted_units - _session.units >= MayaNumeral.BAR_VALUE else dot_button
	if MayaNumeral.needs_shell(target) and not _session.shell:
		return shell_button
	return action_button


## Atajo de depuración (F4): forma el número buscado en la tablilla y lo
## comprueba con el mismo botón que usa el jugador.
func debug_can_answer() -> bool:
	return (
		OS.is_debug_build()
		and not _navigating
		and not _session.waiting
		and not _session.is_finished(content.round_count)
		and not completion.visible
	)


func debug_answer() -> void:
	if not debug_can_answer():
		return
	var target: int = current_target()
	_session.clear_numeral()
	_session.twenties = MayaNumeral.twenties_of(target)
	_session.units = MayaNumeral.units_of(target)
	_session.shell = MayaNumeral.needs_shell(target)
	_refresh_tablet()
	_on_action_pressed()


func _set_feedback(text: String, color: Color) -> void:
	feedback_label.text = text
	feedback_label.add_theme_color_override("font_color", color)


func _visit_due() -> bool:
	return content.round_count == 8 and _session.round_index in [1, 3, 5, 7]


func _choose(index: int) -> void:
	if not patio.visible or not _session.waiting:
		return
	if index >= 0:
		if index > 2 or index in _session.gardens:
			return
		_session.gardens.append(index)
	elif _session.gardens.size() != 3:
		return
	patio.hide()
	_advance_round()


func _advance_round() -> void:
	_session.next_round()
	if not _session.is_finished(content.round_count):
		_session.set_amount(_session.initial_amount(content))
	_show_round()


func _mode(use_basket: bool) -> void:
	for part: Control in [
		$UI/StagePanel/StageHint,
		$UI/StagePanel/UpperLabel,
		$UI/StagePanel/LowerLabel,
		$UI/StagePanel/Legend,
		$UI/StagePanel/Tablet,
		$UI/StagePanel/Pieces
	]:
		part.visible = not use_basket
	basket.visible = use_basket
	target_label.visible = true
	if not _session.gardens.is_empty():
		round_label.text = (
			"%s · %d / %d"
			% [COURT.PLACES[_session.gardens.back()], _session.round_index + 1, content.round_count]
		)
	if not use_basket:
		request_label.text = content.request_text
		if _session.waiting:
			hint_label.text = _breakdown(current_target())
		return
	basket.update_amount(_session, content, false)
	var reading: bool = _session.task(content) == CountingSession.Task.READ
	target_label.visible = false
	request_label.text = (
		"¿Cuántas semillas indica la tablilla?" if reading else "Completa el pedido de la tablilla"
	)
	hint_label.text = (
		"Arriba cuenta veintenas. Abajo, unidades."
		if reading
		else "Agrega las semillas que faltan."
	)
	_set_feedback("Usa + para añadir o − para retirar semillas.", _feedback_color)


func _adjust(delta: int) -> void:
	var before: int = _session.numeral_value()
	if not basket.visible or not _session.adjust(content, delta):
		return
	guide.stop()
	basket.update_amount(_session, content, true)
	carry.settle()
	if MayaNumeral.twenties_of(before) < _session.twenties:
		carry.group(basket.tray, basket.total)
	AudioManager.play_sfx("palabra_tomar")
	_set_feedback("Comprueba cuando esté lista tu canasta.", _feedback_color)
	_checkpoint()


func _update_progress() -> void:
	mission_progress.update_progress(
		_session.round_index,
		content.round_count,
		"El tianguis · %d / %d" % [_session.round_index + 1, content.round_count]
	)


# ─── Navegación ──────────────────────────────────────────────────────────────
func _on_menu_pressed() -> void:
	if free_practice:
		practice_closed.emit(completion.visible, false)
		return
	_navigating = true
	GameManager.go_to_scene("main_menu")


func _on_next_pressed() -> void:
	if free_practice:
		practice_closed.emit(completion.visible, false)
		return
	_navigating = true
	GameManager.go_to_scene("world4_story1")


func _on_book_pressed() -> void:
	libro.show_book($UI/LevelHeader/Bar/BookButton)


func _on_replay_pressed() -> void:
	if free_practice:
		practice_closed.emit(completion.visible, true)
		return
	GameManager.replay_scene(GameManager.scene_key_for(self))


func get_checkpoint_state() -> Dictionary:
	var state: Dictionary = _session.snapshot()
	state["in_patio"] = patio.visible
	return state


func get_configuration_issues() -> PackedStringArray:
	if content == null:
		return PackedStringArray(["Asigna el recurso content del tianguis."])
	return content.get_configuration_issues()


func _get_configuration_warnings() -> PackedStringArray:
	return get_configuration_issues()
