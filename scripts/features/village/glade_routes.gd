extends RefCounted

const STEP: int = 10
var grid: AStarGrid2D = AStarGrid2D.new()
var path: PackedVector2Array
var cursor: int = 0
const GRASS: float = 8.0
const DIRECT_RANGE: float = 260.0


func build(
	bounds: Rect2,
	pieces: Array[Dictionary],
	inside: bool,
	obstacles: Array[Rect2],
	ponds: Array[Rect2]
) -> void:
	grid.region = Rect2i(
		Vector2i(bounds.position / STEP), Vector2i(bounds.size / STEP) + Vector2i.ONE
	)
	grid.cell_size = Vector2.ONE * STEP
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	grid.fill_solid_region(grid.region, false)
	if not inside:
		for rect: Rect2 in obstacles:
			if rect.intersects(Rect2(grid.region.position * STEP, grid.region.size * STEP)):
				_block(rect.grow(16))
		for pond: Rect2 in ponds:
			var radius: Vector2 = pond.size / 2.0
			var cells: Rect2i = Rect2i(pond.position / STEP, pond.size / STEP).grow(2).intersection(
				grid.region
			)
			for x: int in range(cells.position.x, cells.end.x):
				for y: int in range(cells.position.y, cells.end.y):
					if ((Vector2(x, y) * STEP - pond.get_center()) / radius).length_squared() <= 1:
						grid.set_point_solid(Vector2i(x, y))
	for i: int in pieces.size():
		if inside == (i == 1):
			for center: Vector2 in pieces[i]:
				_block(Rect2(center - Vector2(39, 10), Vector2(78, 42)))
	cancel()


# El suelo sigue siendo libre. Sólo cambia el coste de llegar por cada celda.
func mark_trails(regions: Array[Node2D], space: Node2D) -> void:
	grid.fill_weight_scale_region(grid.region, GRASS)
	for region: Node2D in regions:
		for child: Node in region.get_node("Ground").get_children():
			if child is not Line2D or child.width < 70.0:
				continue
			var trail: Line2D = child
			var to_map: Transform2D = (
				space.global_transform.affine_inverse() * trail.global_transform
			)
			var points: PackedVector2Array = to_map * trail.points
			var radius: float = trail.width * to_map.x.length() * 0.46
			for i: int in range(1, points.size()):
				_mark_segment(points[i - 1], points[i], radius)


func _mark_segment(a: Vector2, b: Vector2, radius: float) -> void:
	var rect: Rect2 = Rect2(a, b - a).abs().grow(radius)
	var cells: Rect2i = Rect2i(rect.position / STEP, rect.size / STEP).grow(2).intersection(
		grid.region
	)
	for x: int in range(cells.position.x, cells.end.x):
		for y: int in range(cells.position.y, cells.end.y):
			var cell: Vector2i = Vector2i(x, y)
			var p: Vector2 = Vector2(cell) * STEP
			var distance: float = p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
			if distance <= radius:
				var cost: float = 1.0 + 1.6 * pow(distance / radius, 2)
				if cost < grid.get_point_weight_scale(cell):
					grid.set_point_weight_scale(cell, cost)


func _block(rect: Rect2) -> void:
	var first: Vector2i = Vector2i((rect.position / STEP).floor())
	var last: Vector2i = Vector2i((rect.end / STEP).ceil())
	grid.fill_solid_region(
		Rect2i(first, last - first + Vector2i.ONE).intersection(grid.region), true
	)


func clear_at(point: Vector2) -> bool:
	var cell: Vector2i = Vector2i((point / STEP).round())
	return grid.region.has_point(cell) and not grid.is_point_solid(cell)


func nearest(point: Vector2) -> Vector2:
	var origin: Vector2i = Vector2i((point / STEP).round()).clamp(
		grid.region.position, grid.region.end - Vector2i.ONE
	)
	var best: Vector2 = Vector2.INF
	var distance: float = INF
	for ring: int in range(maxi(grid.region.size.x, grid.region.size.y)):
		var cells: Rect2i = Rect2i(origin, Vector2i.ONE).grow(ring).intersection(grid.region)
		for x: int in range(cells.position.x, cells.end.x):
			for y: int in range(cells.position.y, cells.end.y):
				if maxi(absi(x - origin.x), absi(y - origin.y)) != ring:
					continue
				var p: Vector2 = Vector2(x, y) * STEP
				var d: float = p.distance_squared_to(point)
				if d < distance and not grid.is_point_solid(Vector2i(x, y)):
					best = p
					distance = d
		if distance <= pow((ring + 0.5) * STEP, 2):
			break
	return best


func cancel() -> void:
	path.clear()
	cursor = 0


# Recorre las fronteras de celda y comprueba ambas caras al tocar una esquina.
func clear_segment(start: Vector2, finish: Vector2) -> bool:
	var cell: Vector2i = Vector2i((start / STEP).round())
	var end: Vector2i = Vector2i((finish / STEP).round())
	var delta: Vector2 = finish - start
	var step: Vector2i = Vector2i(delta.sign())
	if not clear_at(start) or not clear_at(finish):
		return false
	while cell != end:
		var edge: Vector2 = (Vector2(cell) + Vector2(step) * 0.5) * STEP - start
		var tx: float = edge.x / delta.x if cell.x != end.x else INF
		var ty: float = edge.y / delta.y if cell.y != end.y else INF
		var dx: Vector2i = Vector2i(step.x, 0)
		var dy: Vector2i = Vector2i(0, step.y)
		if absf(tx - ty) < 0.000001:
			if grid.is_point_solid(cell + dx) or grid.is_point_solid(cell + dy):
				return false
			cell += step
		else:
			cell += dx if tx < ty else dy
		if grid.is_point_solid(cell):
			return false
	return true


func plan(origin: Vector2, destination: Vector2, guided: bool = false) -> bool:
	cancel()
	if not clear_at(origin):
		return false
	var target: Vector2 = destination if clear_at(destination) else nearest(destination)
	var follow: bool = guided and origin.distance_to(target) > DIRECT_RANGE
	if not follow and clear_segment(origin, target):
		path.append(target)
		return true
	var raw: PackedVector2Array = grid.get_point_path(
		Vector2i((origin / STEP).round()), Vector2i((target / STEP).round())
	)
	if raw.is_empty():
		return false
	if follow:
		raw.insert(0, origin)
		raw.append(target)
		_trace(raw, 0, raw.size() - 1)
		return true
	raw.append(target)
	var anchor: Vector2 = origin
	var index: int = 0
	while index < raw.size():
		var last: int = index
		while last + 1 < raw.size() and clear_segment(anchor, raw[last + 1]):
			last += 1
		anchor = raw[last]
		if path.is_empty() or path[-1] != anchor:
			path.append(anchor)
		index = last + 1
	return true


# Simplifica la escalera de la cuadrícula sin cortar las curvas de la ruta elegida.
func _trace(raw: PackedVector2Array, first: int, last: int) -> void:
	var split: int = -1
	var error: float = 14.0 * 14.0
	var a: Vector2 = raw[first]
	var b: Vector2 = raw[last]
	for i: int in range(first + 1, last):
		var p: Vector2 = raw[i]
		var d: float = p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, a, b))
		if d > error:
			split = i
			error = d
	if split < 0 and last > first + 1 and not clear_segment(a, b):
		split = (first + last) >> 1
	if split >= 0:
		_trace(raw, first, split)
		_trace(raw, split, last)
	elif a != b:
		path.append(b)


func heading(origin: Vector2) -> Vector2:
	var distance: float = 42.0
	var point: Vector2 = origin
	for i: int in range(cursor, path.size()):
		var length: float = point.distance_to(path[i])
		point = point.move_toward(path[i], distance)
		distance -= length
		if distance <= 0:
			break
	return origin.direction_to(point)


func walking() -> bool:
	return cursor < path.size()


func advance(origin: Vector2, direction: Vector2, distance: float) -> Vector2:
	var pos: Vector2 = origin
	if direction != Vector2.ZERO:
		cancel()
		while distance > 0:
			var step: Vector2 = direction.normalized() * minf(distance, 4)
			for axis: Vector2 in [Vector2(step.x, 0), Vector2(0, step.y)]:
				if clear_at(pos + axis):
					pos += axis
			distance -= 4
	else:
		while walking() and distance > 0:
			var length: float = pos.distance_to(path[cursor])
			pos = pos.move_toward(path[cursor], distance)
			distance -= length
			if pos == path[cursor]:
				cursor += 1
	return pos
