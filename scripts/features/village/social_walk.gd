extends RefCounted

const ExpressionBubble = preload("res://scripts/features/village/neighbor_expression.gd")
var reaction: ExpressionBubble
var exchange: int = -1
const Routes = preload("res://scripts/features/village/glade_routes.gd")
# Visitante, anfitrión, comentario al encontrarlos juntos.
const PAIRS: Array = [
	[
		9,
		10,
		"Me enseñó dónde se esconde la abeja. ¡Mira entre las flores!",
		"Si nos quedamos quietos, vendrá otra vez."
	],
	[
		14,
		13,
		"Desde aquí hasta mi huerto parece pequeñito.",
		"Le estoy enseñando a reconocer su casa desde el mirador."
	],
	[17, 16, "Traje una ramita del río para el nido.", "¡Justo la ramita que me faltaba!"],
	[4, 7, "¿También te despertó el olor de las tortillas?", "¡Tengo compañía para la merienda!"],
	[
		11,
		9,
		"Vine a medir el brote. ¡Ya casi me llega a la rodilla!",
		"¿Y si la próxima vez lo medimos con la cola?"
	],
	[
		13,
		12,
		"Estamos buscando la primera estrella del monte.",
		"Cuando anochezca nos sentaremos a mirar el cielo."
	],
	[
		16,
		17,
		"Desde el puente se ven peces entre las piedras.",
		"¡Hasta los peces se asoman para escuchar su canto!"
	],
	[10, 11, "Vine a escuchar el eco de la selva.", "Hoy mi eco aprendió a zumbar como una abeja."],
	[7, 4, "Le traje una tortilla antes de su siesta.", "¡Con este aroma no hay quien duerma!"],
	[
		12,
		14,
		"Vine por una hoja grande para protegerme del sol.",
		"Voy a buscarle la hoja más grande del huerto."
	],
	[3, 7, "¡Olí el maíz desde mi porche!", "Siempre sabe cuándo está lista la comida."],
	[
		17,
		15,
		"Vine a ver si el agua está tranquila.",
		"Mira, si me quedo muy quieto se ve el cielo entero."
	]
]
# Cada circuito utiliza vecinos distintos para mantener libre al anfitrión.
const CIRCUITS: Array = [[0, 4, 7], [1, 5, 9], [2, 6, 11], [3, 8, 10]]
const GAIT: Dictionary = {
	3: Vector3(152, 10, 6),
	4: Vector3(104, 7, 2),
	7: Vector3(128, 13, 4),
	9: Vector3(137, 7, 6),
	10: Vector3(100, 9, 3),
	11: Vector3(145, 8, 10),
	12: Vector3(119, 6, 2),
	13: Vector3(105, 8, 4),
	14: Vector3(143, 6, 13),
	16: Vector3(149, 5, 8),
	17: Vector3(78, 5, 2)
}
var circuit: int
var response: String
var guest_name: String
var route: Routes = Routes.new()
var guest: int = -1
var host: int = -1
var wait_time: float = 13.0
var visiting: bool = false
var returning: bool = false
var turn: int = 0
var figure: Sprite2D
var feet: Vector2
var remark: String
var walk_time: float = 0.0
var bubble: Label


func _init(zone: int = 0) -> void:
	circuit = zone
	wait_time = 9.0 + 7.0 * zone


func reset(glade: Node2D) -> void:
	if guest >= 0:
		glade.residents[guest].show()
		if guest in glade.labels:
			glade.labels[guest].show()
		figure.queue_free()
	guest = -1
	host = -1
	wait_time = 13.0
	returning = false
	visiting = false
	route.cancel()


func start(glade: Node2D, streets: Routes, pair_id: int) -> bool:
	if guest >= 0 or glade.indoors:
		return false
	var pair: Array = PAIRS[pair_id]
	var origin: Vector2 = glade.approach(pair[0])
	var to: Vector2 = glade.approach(pair[1]) + Vector2(83, 0)
	route.grid = streets.grid
	if not route.plan(origin, to, true):
		return false
	guest = pair[0]
	host = pair[1]
	remark = pair[2]
	response = pair[3]
	guest_name = "Peek'" if guest == 3 else glade.labels[guest].text
	walk_time = 0.0
	feet = origin
	var model: Sprite2D = glade.residents[guest]
	figure = Sprite2D.new()
	figure.texture = model.texture
	figure.scale = model.scale
	figure.offset.y = -figure.texture.get_height() * 0.45
	glade.destinations[guest].get_parent().add_child(figure)
	figure.global_position = glade.to_global(feet)
	model.hide()
	if guest in glade.labels:
		glade.labels[guest].hide()
	bubble = Label.new()
	bubble.text = guest_name
	bubble.add_theme_font_size_override("font_size", 26)
	bubble.add_theme_constant_override("outline_size", 7)
	bubble.add_theme_color_override("font_outline_color", Color("243936"))
	bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble.position = Vector2(-100, 4)
	bubble.size.x = 200
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	figure.add_child(bubble)
	reaction = ExpressionBubble.new()
	figure.add_child(reaction)
	reaction.position.y = figure.get_rect().position.y - 38
	exchange = -1
	return true


func advance(
	glade: Node2D, streets: Routes, delta: float, period: int, player: Vector2, reduced: bool
) -> void:
	if reduced:
		if guest >= 0:
			reset(glade)
		return
	if guest < 0:
		if period == 2:
			return
		wait_time -= delta
		if wait_time <= 0:
			var options: Array = CIRCUITS[circuit]
			var pair_id: int = options[turn % options.size()]
			if player.distance_to(glade.approach(PAIRS[pair_id][0])) < 185:
				wait_time = 4.0
				turn += 1
				return
			if not start(glade, streets, pair_id):
				wait_time = 8.0
			turn += 1
		return
	if player.distance_to(feet) < 104:
		return
	walk_time += delta
	if visiting:
		wait_time -= delta
		var beat: int = floori((24.0 - wait_time) / 3.0)
		if beat != exchange:
			exchange = beat
			if beat % 4 == 0:
				reaction.show_topic(host)
			elif beat % 4 == 1:
				glade.reactions[host].show_topic(host, true)
		if wait_time > 0 and period != 2:
			return
		if not route.plan(feet, glade.approach(guest), true):
			reset(glade)
			return
		visiting = false
		returning = true
		bubble.text = guest_name
	var gait: Vector3 = GAIT[guest]
	var pace: float = gait.x
	if guest == 14:
		pace *= 0.45 + 1.1 * absf(sin(walk_time * gait.y))
	feet = route.advance(feet, Vector2.ZERO, pace * delta)
	figure.global_position = glade.to_global(feet)
	figure.offset.y = -figure.texture.get_height() * 0.45 - gait.z * absf(sin(walk_time * gait.y))
	if not route.walking():
		if returning:
			reset(glade)
		else:
			visiting = true
			figure.offset.y = -figure.texture.get_height() * 0.45
			wait_time = 24.0


func meeting_point(streets: Routes) -> Vector2:
	for side: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		var spot: Vector2 = feet + side * 84
		if streets.clear_at(spot) and streets.clear_segment(feet, spot):
			return spot
	return feet
