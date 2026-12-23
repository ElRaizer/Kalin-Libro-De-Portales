extends Node2D
class_name PortalFarewell

var memory: Dictionary = {}
var _leaving: bool = false
@onready var memory_choice: MemoryChoice = $UI/MemoryChoice


func _ready() -> void:
	$Santuario.show_memories()
	NavigationIcon.new().attach($UI/MenuButton, NavigationIcon.Action.MENU)
	memory = VillageMemory.from_checkpoint(GameManager.get_scene_state(self))
	var visits: Array[Dictionary] = []
	for world: int in [2, 3, 4]:
		visits.append(GameManager.saved_scene_state("world%d_mission1" % world))
	memory_choice.selected.connect(_select_memory)
	memory_choice.confirmed.connect(_go_to_next_scene)
	$UI/MenuButton.pressed.connect(func(): GameManager.go_to_scene("main_menu"))
	memory_choice.open_choice(VillageMemory.options(visits), memory)


func _select_memory(value: Dictionary) -> void:
	if _leaving:
		return
	memory = VillageMemory.normalize(value)
	AudioManager.play_sfx("pagina_pasar")
	GameManager.checkpoint(self)


func _go_to_next_scene() -> void:
	if not memory.is_empty() and not _leaving:
		_leaving = true
		_leaving = GameManager.go_to_scene("world5_story1")


func get_checkpoint_state() -> Dictionary:
	return {"memory": memory.duplicate(true), "complete": _leaving}
