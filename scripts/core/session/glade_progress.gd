extends RefCounted
class_name GladeProgress

const ORIGINAL_ITEMS: Array[String] = ["k'áanche'|", "mayak|chich", "k'áan|Jats'uts", "lak|"]
static var ITEMS: Array[String] = _items()
const SIZES: Array[Vector2i] = [Vector2i(4, 3), Vector2i(8, 4), Vector2i(3, 2)]
const STARS: Array[String] = ["log", "ruin", "canoe", "laundry"]
const ROOMS: Array[String] = ["outside", "home", "shop"]
var reviewed: Array[String] = []
var rounds: Array[Array] = [[], [], [], []]
var previous: Array[String] = []
var visits: Dictionary = {}
var completed: int = 0
var bonus_points: int = 0
var pressure: Dictionary = {}
var stars: Array[String] = []
var cells: Array[Dictionary] = [{}, {}, {}]
var room: String = "outside"
var location: Vector2 = Vector2.INF
var phase: float = 0
var automatic: bool = false


static func _items() -> Array[String]:
	var keys: Array[String] = ORIGINAL_ITEMS.duplicate()
	for key: String in CombinationCatalog.targets():
		if key not in keys:
			keys.append(key)
	return keys


static func available(economy: Dictionary, known: Dictionary) -> Array[int]:
	var result: Array[int] = []
	for item: int in ITEMS.size():
		if MagicEconomy.can_build(economy, ITEMS[item], known):
			result.append(item)
	return result


func place(area: int, cell: Vector2i, item: int, unlocked: Array[int]) -> bool:
	if area < 0 or area >= cells.size() or not Rect2i(Vector2i.ZERO, SIZES[area]).has_point(cell):
		return false
	if item == -1:
		return cells[area].erase(cell)
	if item not in unlocked or cells[area].get(cell, -1) == item:
		return false
	cells[area][cell] = item
	return true


func finish(activity: String, unaided: bool, clean: bool) -> int:
	var count: int = pressure.get(activity, 0)
	var bonus: int = mini(2 + int(unaided) + int(clean), [4, 4, 3, 2, 1][count])
	for key: String in pressure:
		if key != activity:
			pressure[key] = maxi(0, int(pressure[key]) - 1)
	pressure[activity] = mini(count + 1, 4)
	completed += 1
	bonus_points += bonus
	return bonus


func snapshot() -> Dictionary:
	var pieces: Array[Dictionary] = []
	for i: int in cells.size():
		for cell: Vector2i in cells[i]:
			pieces.append({"area": i, "x": cell.x, "y": cell.y, "item": ITEMS[cells[i][cell]]})
	var result: Dictionary = {
		"stars": stars.duplicate(),
		"reviewed": reviewed.duplicate(),
		"rounds": rounds.duplicate(true),
		"previous": previous.duplicate(),
		"visits": visits.duplicate(),
		"completed": completed,
		"bonus_points": bonus_points,
		"pressure": pressure.duplicate(),
		"pieces": pieces,
		"room": room,
		"automatic": automatic,
		"phase": phase
	}
	if location.is_finite():
		result["position"] = [location.x, location.y]
	return result


static func _index(value: Variant, limit: int) -> bool:
	return SaveSchema.is_number(value) and value >= 0 and value < limit and floorf(value) == value


static func decode(raw: Variant, economy: Dictionary, known: Dictionary) -> GladeProgress:
	if raw is not Dictionary:
		return null
	var state: GladeProgress = GladeProgress.new()
	if raw.is_empty():
		return state
	if not SaveSchema.is_number(raw.get("phase")):
		return null
	if raw.phase < 0 or raw.phase >= 4 or raw.get("automatic") is not bool:
		return null
	if raw.get("room") is not String or raw.room not in ROOMS:
		return null
	if not state._load_practice(raw, known):
		return null
	state.phase = raw.phase
	state.automatic = raw.automatic
	state.room = raw.room
	if raw.has("position"):
		var coords: Variant = raw.position
		if coords is not Array or coords.size() != 2:
			return null
		for axis: Variant in coords:
			if not SaveSchema.is_number(axis) or absf(axis) > 8192:
				return null
		state.location = Vector2(coords[0], coords[1])
	for key: String in ["stars", "pieces"]:
		if raw.get(key) is not Array:
			return null
	var unlocked: Array[int] = available(economy, known)
	# Los perfiles F6 de 3A conservaron permisos de muebles antes de usar diseños.
	if raw.has("seeds") or raw.has("unlocked"):
		if not _index(raw.get("seeds"), 1000000001) or raw.get("unlocked") is not Array:
			return null
		unlocked.clear()
		for id: Variant in raw.unlocked:
			if not _index(id, 3) or int(id) in unlocked:
				return null
			unlocked.append(int(id))
		if 0 not in unlocked:
			return null
	for star: Variant in raw.stars:
		if star is not String or star not in STARS or star in state.stars:
			return null
		state.stars.append(star)
	for part: Variant in raw.pieces:
		if part is not Dictionary or not _index(part.get("area"), SIZES.size()):
			return null
		var area: int = int(part.area)
		if not _index(part.get("x"), SIZES[area].x) or not _index(part.get("y"), SIZES[area].y):
			return null
		var cell: Vector2i = Vector2i(int(part.x), int(part.y))
		if cell in state.cells[area]:
			return null
		var item: Variant = part.get("item")
		var index: int = -1
		if item is String:
			index = ITEMS.find(item)
		elif _index(item, ORIGINAL_ITEMS.size()):
			index = int(item)
		if index < 0 or not state.place(area, cell, index, unlocked):
			return null
	return state


func _load_practice(raw: Dictionary, known: Dictionary) -> bool:
	for key: String in ["completed", "bonus_points"]:
		if not _index(raw.get(key, 0), SaveSchema.MAX_POINTS + 1):
			return false
	completed = int(raw.get("completed", 0))
	bonus_points = int(raw.get("bonus_points", 0))
	if bonus_points < completed or bonus_points > completed * 4:
		return false
	for key: String in ["reviewed", "previous", "rounds"]:
		if raw.get(key, []) is not Array:
			return false
	for word: Variant in raw.get("reviewed", []):
		if (
			word is not String
			or word not in known
			or word not in MagicEconomy.design_words()
			or word in reviewed
		):
			return false
		reviewed.append(word)
	if raw.get("pressure", {}) is not Dictionary or raw.get("visits", {}) is not Dictionary:
		return false
	for key: Variant in raw.get("pressure", {}):
		if key is not String or key.is_empty() or not _index(raw.pressure[key], 5):
			return false
		pressure[key] = int(raw.pressure[key])
	for name: Variant in raw.get("visits", {}):
		if (
			name is not String
			or not GameContent.VOCABULARY.has(name)
			or GameContent.VOCABULARY[name].world != 1
			or not _index(raw.visits[name], SaveSchema.MAX_POINTS + 1)
		):
			return false
		visits[name] = int(raw.visits[name])
	for name: Variant in raw.get("previous", []):
		if name not in visits or name in previous:
			return false
		previous.append(name)
	if previous.size() not in [0, 3]:
		return false
	var saved: Array = raw.get("rounds", [[], [], [], []])
	if saved.size() != 4:
		return false
	for i: int in saved.size():
		if saved[i] is not Array:
			return false
		for id: Variant in saved[i]:
			if not _index(id, 16) or int(id) in rounds[i]:
				return false
			rounds[i].append(int(id))
	return true
