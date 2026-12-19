extends Node2D

## Ayudas espaciales de campaña. No modifican rutas ni registros de escritura.
var board: GridBoard
var chapter: int
var markers: Array[Vector2i] = []
var focus: Vector2i = Vector2i(-1, -1)
var house: int = -1


func setup(target: GridBoard, number: int) -> void:
	board = target
	chapter = number
	z_index = 8
	board.cell_inspected.connect(inspect)
	board.word_selected.connect(clear_focus)
	board.word_connected.connect(_refresh)
	board.path_reset.connect(_refresh)
	board.path_length_changed.connect(_trace)


func _trace(index: int, length: int) -> void:
	if chapter == 2 and length > 0 and not board.paths[index].is_empty():
		markers.erase(board.paths[index].back())
	queue_redraw()


func _refresh(_word: GridWordData, _index: int) -> void:
	queue_redraw()


func clear_focus(_word: GridWordData = null) -> void:
	if house >= 0 and chapter == 4 and house not in board.connected:
		board.destination_nodes[house].get_node("Label").text = "?"
	house = -1
	focus = Vector2i(-1, -1)
	queue_redraw()


func inspect(cell: Vector2i) -> void:
	clear_focus()
	if chapter == 2:
		if cell in board.obstacles or cell in board.tile_owner:
			return
		if cell in markers:
			markers.erase(cell)
		else:
			if markers.size() == 3:
				markers.pop_front()
			markers.append(cell)
	elif chapter == 3:
		focus = cell
	else:
		for index: int in board.words.size():
			var word: GridWordData = board.words[index]
			if word.destination_cell != cell or index in board.connected:
				continue
			house = index
			if chapter == 1:
				focus = word.start_cell
			else:
				board.destination_nodes[index].get_node("Label").text = word.spanish_word
	queue_redraw()


func _center(cell: Vector2i) -> Vector2:
	return board.cell_to_local_position(cell) + Vector2.ONE * board.tile_size * 0.5


func _draw() -> void:
	for index: int in board.connected:
		var home: Vector2 = _center(board.words[index].destination_cell)
		var bud: Vector2 = home + Vector2(0.39, -0.38) * board.tile_size
		for petal: int in 5:
			draw_circle(
				bud + Vector2.RIGHT.rotated(petal * TAU / 5) * 6,
				4.8,
				Color("fff4c9"),
				true,
				-1,
				true
			)
		draw_circle(bud, 4.5, Color("ea8c33"), true, -1, true)
	for cell: Vector2i in markers:
		var center: Vector2 = _center(cell)
		draw_circle(center, 12, Color("225653"), true, -1, true)
		draw_circle(center, 8, Color("ffd062"), true, -1, true)
	if focus.x < 0:
		return
	if chapter == 1:
		draw_arc(_center(focus), board.tile_size * 0.47, 0, TAU, 48, Color("ffda63"), 4, true)
	elif chapter == 3 and not board.obstacle_clues_visible:
		for offset: Vector2i in [
			Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT
		]:
			var cell: Vector2i = focus + offset
			if not board.is_valid_cell(cell):
				continue
			if cell in board.obstacles:
				draw_texture_rect(
					board.obstacle_tile,
					Rect2(board.cell_to_local_position(cell), Vector2.ONE * board.tile_size),
					false
				)
			draw_arc(_center(cell), board.tile_size * 0.42, 0, TAU, 32, Color("fff1ad"), 2, true)
