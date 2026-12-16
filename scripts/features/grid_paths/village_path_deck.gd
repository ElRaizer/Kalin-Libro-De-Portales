extends RefCounted

const Catalog = preload("res://scripts/features/grid_paths/data/village_paths.gd")

var history: GladeProgress = GladeProgress.new()
var _animals: Dictionary = {}


func draw(level: int) -> Dictionary:
	var layouts: Array = Catalog.LEVELS[level]
	var played: Array = history.rounds[level - 1]
	var choices: Array = range(layouts.size())
	if played.size() == choices.size():
		choices.erase(played.back())
		played.clear()
	else:
		for id: int in played:
			choices.erase(id)
	var index: int = choices.pick_random()
	played.append(index)
	return layouts[index]


## Lee los recursos de las cuatro escenas sin instanciar sus tableros ni su interfaz.
func _load_animals(scenes: Array[PackedScene]) -> void:
	for scene: PackedScene in scenes:
		var state: SceneState = scene.get_state()
		for node: int in state.get_node_count():
			if state.get_node_name(node) != &"GridBoard":
				continue
			for prop: int in state.get_node_property_count(node):
				if state.get_node_property_name(node, prop) == &"words":
					for word: GridWordData in state.get_node_property_value(node, prop):
						_animals[word.maya_word] = word
			break


func team(scenes: Array[PackedScene], host: String, session: GameSession) -> Array[GridWordData]:
	if _animals.is_empty():
		_load_animals(scenes)
	var choices: Array[String] = []
	for animal: String in _animals:
		if animal != host and animal not in history.previous:
			choices.append(animal)
	choices.shuffle()
	var priorities: Dictionary = {}
	for animal: String in choices:
		priorities[animal] = priority(animal, session)
	choices.sort_custom(func(a: String, b: String) -> bool: return priorities[a] > priorities[b])
	history.previous.clear()
	if not host.is_empty():
		history.previous.append(host)
	while history.previous.size() < 3:
		history.previous.append(choices.pop_front())
	history.previous.shuffle()
	var result: Array[GridWordData] = []
	for name: String in history.previous:
		history.visits[name] = int(history.visits.get(name, 0)) + 1
		result.append(_animals[name])
	return result


func priority(animal: String, session: GameSession) -> int:
	var record: Dictionary = LearningProgress.sanitize(
		session.learning_progress.get(VocabularyCatalog.resolve(animal))
	)
	var gap: int = session.learning_clock - int(record.last_seen)
	var score: int = -2 * int(history.visits.get(animal, 0))
	if gap < LearningProgress.RECALL_GAP:
		return score - 6
	if record.recent.is_empty():
		return score + 2
	var last: Dictionary = record.recent.back()
	return score + int(last.support > 0) * 5 + int(last.errors > 0) * 3 + mini(3, floori(gap / 6.0))
