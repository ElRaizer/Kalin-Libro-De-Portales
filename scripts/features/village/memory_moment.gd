extends Panel
class_name MemoryMoment

const Landscape = preload("res://scripts/features/village/memory_landscape.gd")
@onready var landscape: Landscape = Landscape.new()
@onready var actor: Sprite2D = $Stage/Actor
@onready var art: MeaningIllustration = $Stage/Object


func _ready() -> void:
	$Stage.add_child(landscape)
	$Stage.move_child(landscape, 0)


func show_memory(value: Dictionary) -> void:
	var memory: Dictionary = VillageMemory.normalize(value)
	visible = not memory.is_empty()
	if memory.is_empty():
		return
	$Title.text = memory.title
	$Caption.text = "Con " + memory.animal
	actor.texture = GameManager.get_visual_expression(memory.animal, "reaccion_feliz")
	var previous: Node = art.get_node_or_null("UseMotion")
	if previous:
		art.remove_child(previous)
		previous.queue_free()
	actor.show()
	actor.z_index = 1
	actor.position = Vector2(0, -65)
	actor.scale = Vector2.ONE
	actor.rotation = 0
	art.visible = not memory.item.is_empty()
	landscape.present(memory.animal, null if art.visible else actor)
	if art.visible:
		art.show_meaning(memory.item, memory.quality)
		VillageUseMotion.attach(actor, art, memory.item, memory.animal)
