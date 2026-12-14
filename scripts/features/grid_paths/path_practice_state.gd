extends RefCounted
class_name PathPracticeState

var controller: GridPathController = GridPathController.new()
var variant: String = ""
var animal: String = ""
var supported: bool = false
var cursor: Vector2i = Vector2i.ZERO


static func animals(known: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for word: String in known:
		if (
			int(VocabularyCatalog.entry(word).get("world", 0)) == 1
			and word in VocabularyCatalog.learnable_keys()
		):
			result.append(word)
	return result


static func layout(id: String) -> Dictionary:
	for level: String in ["2", "3", "4"]:
		for entry: Dictionary in GridVariantCatalog.DATA.levels[level].variants:
			if entry.id == id:
				var result: Dictionary = entry.duplicate(true)
				result.count = int(level) - 1
				return result
	return {}


static func valid_pair(value: Variant) -> bool:
	return (
		value is Array
		and value.size() == 2
		and CountingActivity.integer(value[0], 0, 11)
		and CountingActivity.integer(value[1], 0, 6)
	)


static func valid_state(value: Variant, known: Dictionary) -> bool:
	if (
		value is not Dictionary
		or value.get("variant") is not String
		or layout(value.variant).is_empty()
	):
		return false
	if value.get("animal") is not String or value.animal not in animals(known):
		return false
	if (
		value.get("connected") is not bool
		or value.get("supported") is not bool
		or not valid_pair(value.get("cursor"))
	):
		return false
	var trial: PathPracticeState = PathPracticeState.new()
	trial.configure(value.variant, value.animal)
	return trial.replay(value)


func replay(state: Dictionary) -> bool:
	var routes: Variant = state.get("routes", [state.get("path")])
	if routes is not Array or routes.size() != controller.words.size():
		return false
	if state.get("path") != routes[0]:
		return false
	var count: Variant = state.get("finished", 1 if state.connected else 0)
	if (
		not CountingActivity.integer(count, 0, routes.size())
		or state.connected != (count == routes.size())
	):
		return false
	for i: int in range(routes.size()):
		if (
			routes[i] is not Array
			or routes[i].size() > 84
			or (i > count and not routes[i].is_empty())
		):
			return false
		if i > count:
			continue
		controller.start(i)
		for pair: Variant in routes[i]:
			if not valid_pair(pair):
				return false
			var before: int = controller.paths[i].size()
			controller.extend(Vector2i(int(pair[0]), int(pair[1])))
			if controller.paths[i].size() != before + 1:
				return false
		if i < count:
			controller.try_finalize(controller.words[i].destination_cell)
			if i not in controller.connected:
				return false
	return true


func configure(id: String, word: String) -> void:
	variant = id
	animal = word
	var source: Dictionary = layout(id)
	var entries: Array[GridWordData] = []
	for i: int in range(source.count):
		var entry: GridWordData = GridWordData.new()
		entry.maya_word = word
		entry.start_cell = GridReplayLayouts.cells(source.starts)[i]
		entry.destination_cell = GridReplayLayouts.cells(source.goals)[i]
		entries.append(entry)
	controller = GridPathController.new()
	controller.configure(
		12,
		7,
		entries,
		GridReplayLayouts.cells(source.obstacles),
		GridReplayLayouts.cells(source.get("bridges", []))
	)
	controller.start(0)
	cursor = entries[0].start_cell
	supported = false


func prepare(known: Dictionary, seed_value: int) -> bool:
	var available: Array[String] = animals(known)
	if available.is_empty():
		return false
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = seed_value
	var level: int = 2 if variant.is_empty() else 2 + controller.words.size() % 3
	var variants: Array = GridVariantCatalog.DATA.levels[str(level)].variants
	configure(
		variants[random.randi_range(0, variants.size() - 1)].id,
		available[random.randi_range(0, available.size() - 1)]
	)
	return true


func restore(state: Dictionary, known: Dictionary) -> bool:
	if not valid_state(state, known):
		return false
	configure(state.variant, state.animal)
	replay(state)
	supported = state.supported
	cursor = Vector2i(int(state.cursor[0]), int(state.cursor[1]))
	return true


func done() -> bool:
	return not variant.is_empty() and controller.connected.size() == controller.words.size()


func snapshot() -> Dictionary:
	if variant.is_empty():
		return {}
	var routes: Array = []
	for i: int in range(controller.words.size()):
		var path: Array = []
		for cell: Vector2i in controller.paths[i]:
			path.append([cell.x, cell.y])
		routes.append(path)
	return {
		"variant": variant,
		"animal": animal,
		"path": routes[0],
		"routes": routes,
		"finished": controller.connected.size(),
		"connected": done(),
		"supported": supported,
		"cursor": [cursor.x, cursor.y]
	}


func press(cell: Vector2i) -> void:
	if done() or not controller.is_valid_cell(cell):
		return
	cursor = cell
	var i: int = controller.connected.size()
	if cell == controller.words[i].start_cell:
		controller.start(i)
	elif cell == controller.words[i].destination_cell:
		controller.try_finalize(cell)
		if i in controller.connected and not done():
			controller.start(i + 1)
			cursor = controller.words[i + 1].start_cell
	elif not controller.try_retract(cell):
		controller.extend(cell)
