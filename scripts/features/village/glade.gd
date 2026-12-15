extends Node2D

var indoors: bool = false
var shopping: bool = false
@onready var store: Node2D = $Actors/Store
@onready var counter: Sprite2D = $Actors/Store/Counter
@onready var court: Node2D = $Actors/Courtyard
@onready var room: Node2D = $Actors/Room
@onready var lane: Node2D = $Actors/PorchLane
@onready var south: Node2D = $Actors/Neighborhood
@onready var forest: Node2D = $Actors/Forest
@onready var heights: Node2D = $Actors/Heights
@onready var shore: Node2D = $Actors/Shore
@onready var regions: Array[Node2D] = [lane, court, south, forest, heights, shore]
@onready var miis: Node2D = $Actors/Neighborhood/Miis
@onready var miis_home: Vector2 = miis.position
@onready var destinations: Array[Node2D] = [
	court.get_node("Home"),
	court.get_node("Sanctuary"),
	court.get_node("Shop"),
	lane.get_node("Porch"),
	miis,
	court.get_node("Garden"),
	court.get_node("Square"),
	south.get_node("Kaax"),
	south.get_node("ReturnSign"),
	forest.get_node("Keej"),
	forest.get_node("Keek_En"),
	forest.get_node("Maax"),
	heights.get_node("Baalam"),
	heights.get_node("Kuuts"),
	heights.get_node("Tuul"),
	shore.get_node("Kay"),
	shore.get_node("Chiich"),
	shore.get_node("Aak")
]


func show_room(inside: bool, shop: bool) -> void:
	shopping = inside and shop
	store.visible = shopping
	indoors = inside
	for region: Node2D in regions:
		region.visible = not inside
	room.visible = inside and not shopping
	lane.get_node("Spawn/Preview").hide()


func approach(index: int) -> Vector2:
	var mark: Node2D = destinations[index].get_node_or_null("Approach")
	return to_local(mark.global_position if mark else destinations[index].global_position)


func exit_point() -> Vector2:
	return to_local(interior().get_node("Exit").global_position)


func interior() -> Node2D:
	return store if shopping else room


func counter_point() -> Vector2:
	return to_local(counter.get_node("Approach").global_position)


func pond_bounds() -> Array[Rect2]:
	var water: TileMapLayer = court.get_node("Ground/Water")
	var ponds: Array[Rect2] = []
	var local: Transform2D = global_transform.affine_inverse() * water.global_transform
	for cell: Vector2i in water.get_used_cells():
		var source: TileSetAtlasSource = (
			water.tile_set.get_source(water.get_cell_source_id(cell)) as TileSetAtlasSource
		)
		var size: Vector2 = Vector2(source.texture_region_size)
		var rect: Rect2 = Rect2(water.map_to_local(cell) - size / 2.0, size)
		ponds.append((local * rect).grow(-8))
	return ponds


func plots() -> Array[Rect2]:
	return [
		Rect2(to_local(court.get_node("GardenPlot").global_position), Vector2(280, 210)),
		Rect2(to_local(room.get_node("Plot").global_position), Vector2(560, 280)),
		Rect2(to_local(court.get_node("SquarePlot").global_position), Vector2(210, 140))
	]


func bounds() -> Rect2:
	if shopping:
		var edge: float = to_local(counter.global_position).y + counter.get_rect().end.y
		return Rect2(store.position + Vector2(380, 330), Vector2(840, 400)).intersection(
			Rect2(store.position.x + 380, edge, 840, 400)
		)
	return (
		Rect2(room.position + Vector2(380, 330), Vector2(840, 400))
		if indoors
		else Rect2(-3690, -1270, 7380, 3020)
	)


func animate_cat(elapsed: float) -> void:
	miis.position = miis_home + Vector2(30 * sin(elapsed * 0.8), 0)
