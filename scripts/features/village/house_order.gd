extends "res://scripts/worlds/world2/house_visit.gd"

signal closed(accepted: bool)
signal assisted(missed: bool)
const USES: Dictionary = {
	"mayak": "Queremos comer juntos. ¿En qué mueble ponemos los platos?",
	"lak": "La sopa está lista. Me falta el recipiente para servir una porción.",
	"k'áan": "Busco dónde dormir y mecerme entre dos árboles.",
	"k'áanche'": "Ya preparé la mesa. ¿En qué puedo sentarme?",
	"janal": "Llegaron mis amigos con hambre. ¿Qué podemos comer?"
}

const ROOM: PackedScene = preload("res://scenes/features/village/furnished_room.tscn")
const BREAK: PackedScene = preload("res://scenes/ui/shared/mission_break.tscn")
const ARRANGER = preload("res://scripts/features/exercises/room_arranger.gd")
var panel: MissionBreak
var target: String
var prompt: Label
var previous_word: String = ""
var hint_level: int = 0
var accepted: bool = false
var take: Button
var clue: Label
var retry: bool = false


func open_order(host: Node, task: VillageTask, layout: Variant) -> void:
	target = task.item
	panel = BREAK.instantiate()
	host.add_child(panel)
	var room: Panel = ROOM.instantiate()
	panel.add_child(room)
	room.hide()
	var items: Dictionary = {}
	for art: MeaningIllustration in room.get_node("Items").get_children():
		items[str(art.name)] = art
		art.show_meaning(str(art.name))
		art.show()
	var origin: Vector2 = items["mayak"].position
	var arranger: ARRANGER = ARRANGER.new()
	arranger.setup(room, items, layout)
	arranger.refresh()
	for word: String in ["lak", "janal"]:
		if not arranger.placements.has(word):
			items[word].position += items["mayak"].position - origin
	panel.show_block("", "casa")
	setup(panel, arranger)
	prompt = caption.duplicate()
	panel.add_child(prompt)
	prompt.position.y = 148
	prompt.add_theme_font_size_override("font_size", 25)
	prompt.text = "%s · Busca «%s»" % [task.requester, target]
	clue = prompt.duplicate()
	panel.add_child(clue)
	clue.position.y = 205
	clue.text = ""
	panel.continue_button.text = "Volver"
	panel.continued.connect(_finish)
	_button("Cambiar", 24, _cycle)
	_button("Pista", 248, _hint)
	take = _button("Recoger", 540, _take)
	take.disabled = true


func _button(title: String, x: float, action: Callable) -> Button:
	var button: Button = Button.new()
	button.theme = panel.continue_button.theme
	button.theme_type_variation = &"KalinPrimaryButton"
	button.text = title
	button.position = Vector2(x, 646)
	button.size = Vector2(200, 58)
	panel.add_child(button)
	button.pressed.connect(action)
	return button


func _hint() -> void:
	hint_level = mini(hint_level + 1, 4)
	assisted.emit(false)
	match hint_level:
		1:
			clue.text = "¿Dónde está «%s»?" % target
		2:
			clue.text = USES[target]
		3:
			clue.text = "Busca entre estos dos."
			var words: Array = furniture.keys()
			var other: String = words[(words.find(target) + 1) % words.size()]
			for word: String in furniture:
				furniture[word].modulate.a = 1.0 if word in [target, other] else 0.32
		4:
			clue.text = "%s · %s" % [target, VocabularyCatalog.entry(target).spanish]
			for word: String in furniture:
				furniture[word].modulate.a = 1.0 if word == target else 0.32


func _take() -> void:
	if chosen.is_empty() or accepted:
		return
	if chosen != target:
		retry = true
		assisted.emit(true)
		AudioManager.play_sfx("error_suave")
		return
	accepted = true
	panel._continue()


func _cycle() -> void:
	var words: Array = furniture.keys()
	chosen = words[(words.find(chosen) + 1) % words.size()]
	_approach()


func _process(delta: float) -> void:
	super._process(delta)
	if not is_visible_in_tree():
		return
	if chosen != previous_word:
		# Un cambio de pivote en las ilustraciones ampliadas desplaza sus píxeles.
		# El brillo mantiene el apoyo, la zona de clic y la opacidad de las pistas.
		for word: String in furniture:
			var art: MeaningIllustration = furniture[word]
			var tint: Color = Color(1.25, 1.18, 1.04) if word == chosen else Color.WHITE
			tint.a = art.modulate.a
			art.modulate = tint
		previous_word = chosen
		retry = false
	take.disabled = chosen.is_empty()
	if chosen.is_empty():
		caption.text = "Toca un objeto o usa Cambiar"
	elif retry:
		caption.text = "Elegiste «%s». Prueba otra vez." % chosen
	else:
		caption.text = VocabularyCatalog.entry(chosen).spanish


func _finish() -> void:
	closed.emit(accepted)
	panel.queue_free()


func cancel() -> void:
	panel._continue()
