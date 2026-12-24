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
@onready var destinations: Array[Node2D] = [
	court.get_node("Home"),
	heights.get_node("Sanctuary"),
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
	shore.get_node("Aak"),
	south.get_node("Balcony"),
	south.get_node("Kitchen"),
	forest.get_node("Workshop"),
	shore.get_node("Market")
]

const ExpressionBubble = preload("res://scripts/features/village/neighbor_expression.gd")
var reactions: Dictionary[int, ExpressionBubble] = {}
var residents: Dictionary[int, Sprite2D] = {}
var starts: Dictionary[int, Vector2] = {}
var labels: Dictionary[int, Label] = {}
var anchors: Dictionary[int, Vector2] = {}
var times: Dictionary[int, float] = {}


func _ready() -> void:
	for i: int in [3, 4, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17]:
		var home: Node2D = destinations[i]
		residents[i] = home.get_node("Resident" if i >= 9 else ("Peek" if i == 3 else "Art"))
		starts[i] = residents[i].position
		var reaction: ExpressionBubble = ExpressionBubble.new()
		residents[i].add_child(reaction)
		reaction.position.y = residents[i].get_rect().position.y - 38
		reactions[i] = reaction
		times[i] = fposmod(float(i) * 4.7, 13.0)
		if home.has_node("Name"):
			labels[i] = home.get_node("Name")
			anchors[i] = labels[i].position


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


# Los puntos de llegada pertenecen al edificio. Solo se mueve el dibujo y su rótulo.
func animate_neighbors(delta: float, visitor: Vector2, period: int, reduced: bool) -> void:
	for i: int in residents:
		var actor: Sprite2D = residents[i]
		var nearby: bool = (
			actor.global_position.distance_squared_to(to_global(visitor)) < 145.0 * 145.0
		)
		if nearby and not reduced:
			continue
		if not reduced:
			times[i] += delta * (0.55 if period == 2 else 1.0)
		var cycle: float = fposmod(times[i], 13.0 + i % 5)
		if cycle >= 4.0 and cycle < 4.5 and not reduced and actor.is_visible_in_tree():
			reactions[i].idle(i)
		var crossing: float = smoothstep(1.0, 3.4, cycle) - smoothstep(7.5, 9.9, cycle)
		var stride: float = sin(crossing * PI * 6.0)
		var distance: float = -41.0
		if i == 3:
			distance = 28.0
		elif i in [4, 7]:
			distance = 31.0 if i == 4 else -31.0
		elif i == 15:
			distance = -24.0
		var lift: float = absf(stride) * (11 if i in [11, 14, 16] else 3)
		if i in [15, 16]:
			lift += sin(times[i] * 2.2) * 4
		var offset: Vector2 = Vector2.ZERO if reduced else Vector2(distance * crossing, -lift)
		actor.position = starts[i] + offset
		if i in labels:
			var caption: Label = labels[i]
			caption.position = anchors[i] + Vector2(offset.x, 0)
