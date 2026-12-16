extends RefCounted

# Durante F6 cada perfil de prueba usa el formato vigente en un archivo independiente.
var session: GameSession = GameSession.new()
var active: int = 0
var repository: SaveRepository
var _save_campaign: Callable
var _slots: Array[SaveRepository] = [
	SaveRepository.new("user://kalin_glade_1.json"), SaveRepository.new("user://kalin_glade_2.json")
]


func _init(slots: Array[SaveRepository] = []) -> void:
	if slots.size() == 2:
		_slots = slots


func open(index: int) -> bool:
	if index not in [1, 2]:
		return false
	var next: SaveRepository = _slots[index - 1]
	var data: Dictionary = next.load_progress()
	var candidate: GameSession = GameSession.new()
	if data.has("_load_error") or (not data.is_empty() and not candidate.restore(data)):
		return false
	if data.is_empty() or data.get("glade", {}).has("seeds"):
		_prepare_demo(candidate, data.get("glade", {}).get("unlocked", []))
	active = index
	repository = next
	session = candidate
	return true


func save() -> bool:
	if active == 3:
		return _save_campaign.call()
	return repository != null and repository.save_progress(session.snapshot()) == OK


func use_adventure(campaign: GameSession, save_campaign: Callable) -> bool:
	if not campaign.has_finished_adventure() or not save_campaign.is_valid():
		return false
	session = campaign
	_save_campaign = save_campaign
	repository = null
	active = 3
	return true


# Datos de ejemplo solo para archivos independientes de F6.
func _prepare_demo(demo: GameSession, previous: Array) -> void:
	demo.record_learning(
		["mayak", "chich", "k'áanche'", "k'áan", "Jats'uts"], "practice", "glade_demo"
	)
	demo.prepare_sharing_corner()
	demo.purchase_combination_designs(GladeProgress.ITEMS[1])
	demo.confirm_sharing_corner(GladeProgress.ITEMS[1])
	demo.purchase_combination_designs(GladeProgress.ITEMS[0])
	for item: Variant in previous:
		if int(item) == 2:
			demo.purchase_combination_designs(GladeProgress.ITEMS[2])
