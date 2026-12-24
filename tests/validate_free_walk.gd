extends SceneTree

const GladeProfiles = preload("res://scripts/features/village/glade_profiles.gd")
var slots: Array[SaveRepository] = [
	SaveRepository.new("user://validation_glade_a.json"),
	SaveRepository.new("user://validation_glade_b.json")
]
var walk: Node
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _capture(title: String) -> void:
	if is_instance_valid(walk) and is_instance_valid(walk.dissolve):
		await create_timer(0.39).timeout
	await process_frame
	await process_frame
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			var folder: String = arg.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(folder)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder.path_join(title + ".png"))


func _run() -> void:
	var campaign: Dictionary = root.get_node("GameManager").session.snapshot()
	_check_schema()
	walk = load("res://scenes/features/village/aldea_libre.tscn").instantiate()
	walk.profiles = GladeProfiles.new(slots)
	root.add_child(walk)
	current_scene = walk
	await _capture("aldea")
	var previous_size: Vector2i = root.size
	root.size = Vector2i(1280, 800)
	await _capture("aldea_16_10")
	if (
		DisplayServer.get_name() != "headless"
		and root.get_texture().get_size() != Vector2(1280, 800)
	):
		failures.append("La aldea debe usar toda la ventana 16:10")
	root.size = previous_size
	await _check_sound()
	await _check_atmosphere()
	_gather_residents()
	await _check_map()
	await _check_lane()
	await _check_south()
	await _check_regions()
	_check_trails()
	await _check_rest()
	_check_walk()
	walk.hero.position = Vector2(0, 510)
	walk.camera.position = walk._camera_target()
	await _capture("union")
	if not walk.routes.clear_segment(Vector2(-165, 510), Vector2(165, 510)):
		failures.append("El enlace del porche al patio debe quedar libre")
	for side: int in [-1, 1]:
		var start: Vector2 = Vector2(165 * side, 510)
		var end: Vector2 = Vector2(-165 * side, 510)
		if not walk.routes.plan(start, end) or walk.routes.path.size() != 1:
			failures.append("El cruce debe funcionar en ambos sentidos sin rodeos")
		walk._stop()
	var water: TileMapLayer = walk.world.court.get_node("Ground/Water")
	var extra: Vector2i = Vector2i(10, 7)
	var point: Vector2 = water.to_global(water.map_to_local(extra))
	water.set_cell(extra, 2, Vector2i.ZERO)
	walk._refresh_paths(false)
	if walk.routes.clear_at(point):
		failures.append("El estanque nuevo debe bloquear el paso")
	water.erase_cell(extra)
	walk._refresh_paths(false)
	if not walk.routes.clear_at(point):
		failures.append("El paso debe abrirse al retirar el estanque")
	walk.hero.position = Vector2(800, 535)
	walk.camera.position = walk._camera_target()
	await _capture("patio")
	_check_routes()
	walk._click(walk.places[2])
	for step: int in 200:
		if walk.world.shopping:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if (
		not walk.world.shopping
		or walk.panel != null
		or walk.routes.clear_at(Vector2(800, 350))
		or not walk.routes.clear_at(Vector2(800, 600))
	):
		failures.append("La tienda debe abrir con el mostrador bloqueado y sin menú")
	walk._buy("k'áan")
	if walk.points != 8:
		failures.append("Compra fuera del mostrador")
	await _capture("mostrador")
	walk._click(walk.world.counter.global_position)
	for step: int in 100:
		if walk.panel != null:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.panel == null or walk._near() != walk.COUNTER:
		failures.append("El mostrador no abre el catálogo")
	await _capture("hechizos")
	walk._buy("k'áan")
	await _capture("repaso")
	walk._review_answer("k'áan", "mayak", 0)
	if walk.points != 8 or "k'áan" in walk.progress.reviewed:
		failures.append("Error de práctica cobrado o aceptado")
	walk._review_answer("k'áan", "k'áan", 0)
	var repository: SaveRepository = walk.profiles.repository
	walk.profiles.repository = SaveRepository.new("user://missing_directory/failed_buy.json")
	walk._buy("k'áan")
	if walk.points != 8 or 2 in walk.unlocked:
		failures.append("No se revirtió la compra fallida")
	walk.profiles.repository = repository
	walk._buy("k'áan")
	walk._buy("k'áan")
	if walk.points != 4 or 2 in walk.unlocked:
		failures.append("La hamaca básica debe cobrarse una vez y sin atributos")
	walk._shop(2)
	await _capture("atributos")
	_review_if_needed("Jats'uts", 2)
	walk._buy("Jats'uts")
	walk._buy("Jats'uts")
	if walk.points != 0 or 2 not in walk.unlocked or "mayak|Jats'uts" not in _available_keys():
		failures.append("Cobro incorrecto")
	await _capture("tienda")
	walk._close()
	walk._interact()
	if walk.panel == null:
		failures.append("Falta interacción por teclado en el mostrador")
	walk._close()
	walk._click(walk.world.exit_point())
	for step: int in 120:
		if not walk.world.indoors:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.world.indoors or walk.hero.position != walk.places[2]:
		failures.append("La tienda debe devolver a su puerta")
	walk._visit(0)
	await process_frame
	await process_frame
	if (
		root.get_node("AudioManager").current_music != walk.atmosphere.HOME
		or walk.atmosphere.lights.visible
	):
		failures.append("La casa debe tener música propia y luz interior")
	walk._visit(walk.DECORATE_HOME)
	_pick("mayak|chich")
	walk._paint(Vector2(650, 470))
	walk._paint(Vector2(760, 470))
	await _capture("casa")
	walk._close()
	walk._visit(walk.EXIT_ROOM)
	walk._visit(3)
	walk._play()
	await _capture("caminos")
	var audio: Node = root.get_node("AudioManager")
	if audio.current_music != audio.catalog.music_for("world1_level1"):
		failures.append("La práctica debe recuperar su música original")
	walk.practice.level_header.menu_pressed.emit()
	await process_frame
	if walk.points != 0 or walk.practice != null:
		failures.append("Salir de la práctica otorgó puntos")
	walk._play()
	await process_frame
	await _solve_paths()
	await create_timer(0.65).timeout
	await _capture("resultado")
	walk.practice._on_level_complete()
	if walk.progress.completed != 1 or walk.bonus != 4:
		failures.append("Premio de finalización duplicado")
	walk.practice.completion_overlay.next_pressed.emit()
	await process_frame
	walk._visit(0)
	if walk.points != 16 or walk.furniture[1].size() != 2:
		failures.append("Regreso a casa incorrecto")
	await _check_profiles()
	_check_deck()
	await _check_outings()
	_gather_residents()
	await _check_homes()
	_check_evening()
	await _check_neighbor_paths()
	await _check_paths()
	await _check_house()
	await _check_kitchen()
	await _check_counting()
	await _check_workshop()
	if campaign != root.get_node("GameManager").session.snapshot():
		failures.append("La prueba de aldea modificó la campaña")
	await _check_adventure()
	_check_previous_shop()
	walk.queue_free()
	await process_frame
	var gallery: Node = load("res://scenes/features/village/flora_gallery.tscn").instantiate()
	root.add_child(gallery)
	current_scene = gallery
	var event: InputEventAction = InputEventAction.new()
	event.action = "ui_right"
	event.pressed = true
	for i: int in 8:
		if gallery.page != i:
			failures.append("No avanzó el catálogo")
		await _capture("catalogo_%d" % i)
		gallery._unhandled_input(event)
	if gallery.page != 0:
		failures.append("El catálogo debe volver al inicio")
	for failure: String in failures:
		push_error(failure)
	quit(int(not failures.is_empty()))


func _check_walk() -> void:
	for direction: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var origin: Vector2 = walk.hero.position
		walk._move(direction, 0.05)
		if not walk.hero.position.is_equal_approx(origin + direction * 14.25):
			failures.append("Velocidad inconsistente")
		walk.hero.step(direction * 250, 0.1, true)
		if walk.hero._body.position.y != 0 or walk.hero._left.rotation != 0:
			failures.append("Movimiento reducido con balanceo")
	walk._click(walk.places[2])
	walk._move(Vector2.LEFT, 0.1)
	var stopped: Vector2 = walk.hero.position
	walk._move(Vector2.ZERO, 0.1)
	if walk.hero.position != stopped or walk.pending != -1 or walk.routes.walking():
		failures.append("El teclado debe cancelar la ruta y detenerse al soltar")
	walk._click(walk.places[0])
	walk._close()
	if walk.routes.walking() or walk.pending != -1:
		failures.append("Cancelar conserva un destino")
	for start: Vector2 in [Vector2(1060, 740), Vector2(1410, 740)]:
		for i: int in walk.places.size():
			walk.hero.position = start
			walk._click(walk.places[i])
			if walk.pending != i or not walk.routes.walking():
				failures.append("Destino sin ruta %d desde %s" % [i, start])
				continue
			while walk.routes.walking():
				walk.hero.position = walk.routes.advance(walk.hero.position, Vector2.ZERO, 4)
				if not walk.routes.clear_at(walk.hero.position):
					failures.append("La ruta cruza un obstáculo")
					break
			if walk.hero.position.distance_to(walk.places[i]) >= 115:
				failures.append("Destino fuera de alcance")
			walk._stop()
	if not walk.routes.clear_at(Vector2(800, 310)):
		failures.append("Colisión residual del portal")
	for point: Vector2 in [
		Vector2(420, 330),
		walk.world.destinations[1].global_position - Vector2(0, 25),
		Vector2(1180, 335),
		Vector2(1250, 734),
		Vector2(602, 350)
	]:
		if walk.routes.clear_at(point):
			failures.append("Obstáculo sin colisión")
	walk._visit(0)
	walk._visit(walk.DECORATE_HOME)
	walk._paint(Vector2(530, 360))
	walk._close()
	if walk.routes.clear_at(Vector2(555, 400)):
		failures.append("Falta colisión de silla")
	walk._visit(walk.DECORATE_HOME)
	walk._choose(-1)
	walk._paint(Vector2(530, 360))
	walk._close()
	walk._click(Vector2(800, 714))
	for frame: int in 40:
		walk._move(Vector2.ZERO, 0.016)
	if walk.world.indoors or walk.hero.position != Vector2(420, 420):
		failures.append("Salida incorrecta")


func _check_lane() -> void:
	var start: Vector2 = walk.hero.position
	walk._click(walk.signpost.global_position - Vector2(0, 70))
	for i: int in 90:
		if walk.panel != null:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.panel == null:
		failures.append("El poste no abre las rutas")
	else:
		await _capture("poste")
		var to_porch: Button = walk.panel.get_child(0).get_child(1)
		to_porch.pressed.emit()
		if walk.pending != 3 or not walk.routes.walking():
			failures.append("El poste no guía a Peek'")
		walk._close()
	walk._click(walk.world.residents[3].global_position)
	for i: int in 160:
		if walk.panel != null:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.panel == null or walk._near() != 3:
		failures.append("El retrato debe llevar al encuentro con Peek'")
	walk._close()
	var origin: Vector2 = walk.porch.position
	var previous: Vector2 = walk.places[3]
	walk.porch.position += Vector2(320, 0)
	walk._refresh_paths(false)
	if (
		walk.places[3] != previous + Vector2(320, 0)
		or not walk.routes.clear_at(previous - Vector2(0, 100))
		or walk.routes.clear_at(walk.places[3] - Vector2(0, 100))
	):
		failures.append("El porche no traslada el acceso y la colisión")
	walk.porch.position = origin
	walk._refresh_paths(false)
	var tree: Node2D = walk.lane.get_node("PlazaTree")
	walk.hero.position = tree.global_position - Vector2(0, 135)
	walk._move(Vector2.ZERO, 0.5)
	await _capture("copa")
	if tree.modulate.a > 0.4:
		failures.append("La ceiba oculta a Kalin")
	walk.hero.position = start
	walk._move(Vector2.ZERO, 0.5)
	if tree.modulate.a < 0.99:
		failures.append("La ceiba no recupera su opacidad")


func _check_routes() -> void:
	var start: Vector2 = Vector2(307.2, 505.3)
	var end: Vector2 = Vector2(808.4, 486.7)
	if (
		not walk.routes.plan(start, end)
		or walk.routes.path.size() != 1
		or walk.routes.path[0] != end
	):
		failures.append("La diagonal libre necesita un único destino exacto")
	walk.hero.position = start
	for i: int in 115:
		walk._move(Vector2.ZERO, 1.0 / 60)
		if walk.hero._upper.texture == KalinWalker.BACK or walk.hero._upper.flip_h:
			failures.append("Giro espurio hacia la derecha")
			break
	if walk.hero.position != end:
		failures.append("No llegó al punto solicitado")
	var door: Node2D = walk.world.court.get_node("Home")
	var before: Vector2 = walk.places[0]
	door.position += Vector2(120, 170)
	walk._refresh_paths(false)
	if walk.places[0] != before + Vector2(120, 170) or walk.routes.clear_segment(start, end):
		failures.append("La casa movida no cambió la navegación")
	if not walk.routes.plan(start, end) or walk.routes.path.size() < 2:
		failures.append("La casa requiere un rodeo")
	door.position -= Vector2(120, 170)
	walk._refresh_paths(false)
	walk._stop()


func _check_south() -> void:
	for x: int in [-885, 800]:
		walk.hero.position = Vector2(x, 1024)
		walk.camera.position = walk._camera_target()
		await _capture("enlace_%d" % x)
		if not walk.routes.clear_segment(Vector2(x, 898), Vector2(x, 1180)):
			failures.append("Acceso al barrio bloqueado")
	walk.hero.position = Vector2(0, 1590)
	walk.camera.position = walk._camera_target()
	await _capture("barrio")
	for location: int in [walk.ATELIER, walk.MARKET, walk.COMAL, walk.MAYA_HOME]:
		walk.hero.position = walk.places[location]
		walk.camera.position = walk._camera_target()
		walk.camera.reset_smoothing()
		await _capture("fachada_%d" % location)
	walk.hero.position = Vector2(0, 1590)
	for id: int in [walk.MAYA_HOME, walk.COMAL, 8, walk.ATELIER, walk.MARKET]:
		var door: String = walk.world.destinations[id].name
		var art: Sprite2D = walk.world.destinations[id].get_node("Art")
		walk._click(art.global_position)
		if walk.pending != id:
			failures.append("Destino de fachada incorrecto")
		for step: int in 2500:
			if walk.panel != null or walk.venue != null:
				break
			walk._move(Vector2.ZERO, 1.0 / 60)
		if id == 8:
			if walk.panel == null or walk._near() != id:
				failures.append("Falta el letrero")
			walk._close()
		else:
			if walk.venue == null or walk.entrance != id:
				failures.append("No se pudo entrar en " + door)
				continue
			await _capture("interior_%d" % id)
			for side: int in [1, 2]:
				walk._click(walk.venue.stations[side] - Vector2(0, 120))
				for step: int in 240:
					if walk.panel != null:
						break
					walk._move(Vector2.ZERO, 1.0 / 60)
				if (
					walk.panel == null
					or walk.practice != null
					or walk._near() != walk.STATION + side
				):
					failures.append("No se puede explorar el rincón de " + door)
				else:
					var word: String = walk.venue.words[side - 1]
					if walk.panel.get_child(0).get_child(0).text != word:
						failures.append("Nombre incorrecto en " + door)
					walk._close()
			if walk.progress.location != walk.places[id] or walk.progress.room != "outside":
				failures.append("Guardado fuera de la fachada")
			walk._visit(walk.EXIT_ROOM)
			if walk.hero.position != walk.places[id]:
				failures.append("Salida incorrecta de " + door)
	walk.hero.position = walk.lane.get_node("Spawn").global_position


# Los clics de porche requieren que el vecino esté en casa. Los paseos se prueban aparte.
func _gather_residents() -> void:
	for trip: RefCounted in walk.outings:
		trip.reset(walk.world)
		trip.wait_time = INF


func _check_regions() -> void:
	_gather_residents()
	walk._visit(walk.SIGN)
	walk._neighbors()
	var row: HBoxContainer = walk.panel.get_child(0).get_child(1)
	await _capture("senderos")
	row.get_child(1).pressed.emit()
	if walk.pending != 9 or not walk.routes.walking():
		failures.append("Falta ruta del letrero al bosque")
	walk._stop()
	for y: int in [490, 1540]:
		if not walk.routes.clear_segment(Vector2(2520, y), Vector2(3040, y)):
			failures.append("Puente bloqueado")
	for y: int in [-900, 0, 700, 1200, 1700]:
		if walk.routes.clear_at(Vector2(2780, y)):
			failures.append("Se puede pisar el río")
	for i: int in range(9, 18):
		walk.hero.position = walk.places[i]
		walk.camera.position = walk._camera_target()
		await _capture("hogar_%d" % i)
		var resident: Sprite2D = walk.world.destinations[i].get_node("Resident")
		walk._click(resident.global_position)
		walk._move(Vector2.ZERO, 0.016)
		if walk.panel == null or walk._near() != i:
			failures.append("Falta encuentro %d" % i)
		walk._close()
		if not walk.routes.plan(walk.hero.position, walk.places[3]):
			failures.append("Sin regreso a Peek'")
		walk._stop()
	for point: Vector2 in [
		Vector2(2780, 490),
		Vector2(-1600, 552),
		Vector2(-480, 0),
		Vector2(1600, 460),
		Vector2(-2800, 1020),
		Vector2(3290, 1030),
		Vector2(1510, -777)
	]:
		walk.hero.position = point
		walk.camera.position = walk._camera_target()
		await _capture("paso_%d" % int(point.x))
	walk.hero.position = walk.lane.get_node("Spawn").global_position


func _check_trails() -> void:
	# Desde la plaza hasta la tienda, la curva del patio evita cortar el césped.
	for pair: Vector2i in [Vector2i(9, 10), Vector2i(12, 14), Vector2i(3, 16), Vector2i(7, 15)]:
		var start: Vector2 = walk.places[pair.x]
		walk.hero.position = start
		walk._walk_to(pair.y, walk.places[pair.y])
		var samples: int = 0
		var road: int = 0
		while walk.routes.walking() and samples < 1500:
			var pos: Vector2 = walk.routes.advance(walk.hero.position, Vector2.ZERO, 8)
			walk.hero.position = pos
			samples += 1
			if walk.routes.grid.get_point_weight_scale(Vector2i((pos / 10).round())) < 3:
				road += 1
			if not walk.routes.clear_at(pos):
				failures.append("Atajo sobre un obstáculo")
				break
		print("Senderos ", pair, ": ", road, "/", samples)
		if (
			samples == 0
			or road < 0.9 * samples
			or walk.hero.position.distance_to(walk.places[pair.y]) > 1
		):
			failures.append("Viaje fuera del sendero %s" % pair)
		walk._stop()
	walk.hero.position = Vector2(-2800, 1040)
	walk._click(Vector2(-2680, 1040))
	if walk.routes.path.size() != 1:
		failures.append("El clic cercano debe ir directo por el claro")
	walk._stop()
	walk.hero.position = walk.lane.get_node("Spawn").global_position


func _check_rest() -> void:
	if walk.seats.size() < 6:
		failures.append("Faltan puntos de descanso")
	for item: StaticBody2D in walk.seats:
		var mark: Vector2 = walk._seat_point(item)
		walk.hero.position = mark + Vector2(0, 60)
		walk.camera.position = walk._camera_target()
		walk._click(item.get_node("Art").global_position)
		for step: int in 40:
			walk._move(Vector2.ZERO, 1.0 / 60)
		if not walk.resting or walk.seat != item or not walk.routes.clear_at(mark):
			failures.append("No se pudo descansar en " + str(item.get_path()))
		await _capture("descanso_" + item.get_parent().name + "_" + item.name)
		walk._interact()
		if walk.resting or not walk.hero._body.position.is_zero_approx():
			failures.append("Kalin no se levantó")
		walk._interact()
		walk._move(Vector2.ZERO, 1.0 / 60)
		if not walk.resting:
			failures.append("No se pudo descansar con E")
		walk._move(Vector2.DOWN, 1.0 / 60)
		if walk.resting or walk.hero.position.y <= mark.y:
			failures.append("Caminar debe terminar el descanso")
	for point: Vector2 in [
		Vector2(-1200, 1450), Vector2(350, -812), Vector2(-1100, 1090), Vector2(2780, 1480)
	]:
		walk.hero.position = point
		walk.camera.position = walk._camera_target()
		await _capture("detalle_%d" % int(point.x))
	walk.hero.position = walk.lane.get_node("Spawn").global_position


func _check_map() -> void:
	var start: Vector2 = walk.hero.position
	var toggle: InputEventKey = InputEventKey.new()
	toggle.keycode = KEY_M
	toggle.pressed = true
	walk._unhandled_input(toggle)
	await _capture("mapa")
	var atlas: Control = walk.panel.get_child(0).get_child(1)
	if (
		(
			atlas.pins.size()
			!= (
				20
				+ walk.outings.filter(func(item: RefCounted) -> bool: return item.guest >= 0).size()
			)
		)
		or walk.panel.size.y > 720
	):
		failures.append("Revisar destinos y tamaño del mapa")
	for pin: Button in atlas.pins:
		for other: Button in atlas.pins:
			if other != pin and pin.get_rect().intersects(other.get_rect()):
				failures.append(
					"Se superponen destinos " + pin.tooltip_text + " y " + other.tooltip_text
				)
	var destinations: Array[int] = [
		0, 1, 2, 3, 4, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, -1
	]
	for i: int in destinations.size():
		atlas.pins[i].pressed.emit()
		if walk.pending != destinations[i] or not walk.routes.walking():
			failures.append("Ruta incorrecta a " + atlas.pins[i].tooltip_text)
		walk._map()
		atlas = walk.panel.get_child(0).get_child(1)
	atlas.pins[14].pressed.emit()
	for step: int in 60:
		walk._move(Vector2.ZERO, 1.0 / 60)
	for key: int in [KEY_M, KEY_ESCAPE]:
		var paused: Vector2 = walk.hero.position
		var path: PackedVector2Array = walk.routes.path.duplicate()
		var cursor: int = walk.routes.cursor
		walk._map()
		await process_frame
		await process_frame
		if walk.hero.position != paused:
			failures.append("Kalin debe esperar mientras se consulta el mapa")
		toggle.keycode = key
		walk._unhandled_input(toggle)
		if walk.pending != 17 or walk.routes.path != path or walk.routes.cursor != cursor:
			failures.append("El mapa debe conservar el recorrido a Aak")
		walk._move(Vector2.ZERO, 1.0 / 60)
		if walk.hero.position == paused:
			failures.append("Kalin debe continuar al cerrar el mapa")
	toggle.keycode = KEY_M
	walk._map()
	atlas = walk.panel.get_child(0).get_child(1)
	atlas.pins[0].pressed.emit()
	if walk.pending != 0 or walk.panel != null:
		failures.append("El mapa debe guiar a casa")
	walk._stop()
	walk.hero.position = start
	for i: int in walk.finds.size():
		var point: Vector2 = walk.finds[i]
		if not walk.routes.plan(start, point, true):
			failures.append("No hay ruta al secreto %d" % i)
		walk._stop()
		walk.hero.position = point
		walk.camera.position = walk._camera_target()
		await _capture("estrella_%d" % i)
		walk._click(walk.sparks[i].position)
		walk._move(Vector2.ZERO, 1.0 / 60)
		if walk.panel == null or walk.collected.size() != i + 1:
			failures.append("No se pudo descubrir con clic")
		await _capture("nota_%d" % i)
		walk._close()
		walk._interact()
		walk._close()
		walk._interact()
		if walk.collected.size() != i + 1:
			failures.append("Estrella ausente o duplicada")
		walk._close()
	walk._map()
	await _capture("mapa_completo")
	walk._unhandled_input(toggle)
	if walk.panel != null:
		failures.append("M debe cerrar el mapa")
	walk.hero.position = start


func _check_atmosphere() -> void:
	var air: Node = walk.atmosphere
	var audio: Node = root.get_node("AudioManager")
	var spawn: Vector2 = walk.hero.position
	var plaza: Vector2 = Vector2(800, 530)
	if air.sources.size() != 3 or air.lights.get_child_count() < 2:
		failures.append("Faltan fuentes de sonido o faroles")
	for source: AudioStreamPlayer2D in air.sources:
		if source.bus != &"Ambiente" or not source.stream.loop:
			failures.append("Fuente ambiental sin bucle o bus")
	air.advance(1, Vector2(-2400, 600), false, false)
	if audio.current_ambience != air.FOREST or audio.current_music != air.WALK:
		failures.append("Ambiente del bosque incorrecto")
	air.advance(0.05, plaza, false, false)
	if audio.current_ambience != air.FOREST:
		failures.append("El borde cambió el sonido demasiado pronto")
	air.advance(1, Vector2(2700, 300), false, false)
	if audio.current_ambience != air.BREEZE or audio.current_music != air.WALK:
		failures.append("El paseo debe conservar la canción hasta el río")
	var before: float = air.seconds
	air.advance(1, plaza, false, true)
	if (
		before != air.seconds
		or air.foliage.get_shader_parameter("strength") != 0.0
		or air.ripples.get_shader_parameter("strength") != 0.0
	):
		failures.append("El movimiento reducido debe detener las hojas y el río")
	walk.hero.position = plaza
	walk.camera.position = walk._camera_target()
	walk._clock()
	await _capture("reloj")
	walk._select_time(1)
	air.advance(1, plaza, false, false)
	await _capture("atardecer")
	air.choose(2)
	air.advance(1, plaza, false, false)
	await _capture("noche")
	if not air.lights.visible or audio.current_ambience != air.NIGHT:
		failures.append("Faltan faroles o grillos por la noche")
	air.choose(4)
	air.advance(air.cycle_seconds / 4, plaza, true, false)
	if air.period() != 2:
		failures.append("El mapa debe pausar el ciclo")
	air.advance(air.cycle_seconds / 4, plaza, false, false)
	if air.period() != 3:
		failures.append("Falta el amanecer automático")
	air.advance(air.cycle_seconds / 4, plaza, false, false)
	air.choose(0)
	if air.period() != 0 or air.automatic:
		failures.append("Debe poder volver al día manual")
	if (
		DisplayServer.get_name() != "headless"
		and Array(OS.get_cmdline_user_args()).any(
			func(arg: String) -> bool: return arg.begins_with("--capture=")
		)
	):
		walk.hero.position = Vector2(2450, 530)
		walk.camera.position = walk._camera_target()
		await _capture("orilla_dia")
		var sync: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
		await _sample_river(false)
		await _sample_river(true)
		if sync != DisplayServer.VSYNC_DISABLED:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			await _sample_river(true)
			DisplayServer.window_set_vsync_mode(sync)
	walk.hero.position = spawn
	walk.camera.position = walk._camera_target()


func _sample_river(moving: bool) -> void:
	for warmup: int in 20:
		await process_frame
	var started: int = Time.get_ticks_usec()
	for frame: int in 120:
		if moving:
			walk.hero.position.y += 1.0 if frame < 60 else -1.0
		await process_frame
	print(
		"Orilla, movimiento ",
		moving,
		", 120 cuadros, FPS medios: ",
		120000000.0 / (Time.get_ticks_usec() - started),
		", vsync: ",
		DisplayServer.window_get_vsync_mode()
	)


func _check_sound() -> void:
	var audio: Node = root.get_node("AudioManager")
	var original: Array[float] = [audio.music_volume, audio.effects_volume, audio.ambience_volume]
	var muted: bool = audio.muted
	audio.set_muted(false)
	walk.sound.pressed.emit()
	var settings: Node = walk.panel
	settings.sliders[0].value = 0.68
	settings.sliders[1].value = 0.35
	settings.sliders[2].value = 0.82
	await _capture("sonido")
	settings.toggle.pressed.emit()
	var previous_size: Vector2i = root.size
	root.size = Vector2i(960, 600)
	await _capture("silencio")
	if not settings.get_global_rect().encloses(settings.card.get_global_rect()):
		failures.append("El panel de sonido debe caber en pantalla")
	root.size = previous_size
	if not AudioServer.is_bus_mute(0) or walk.sound.icon != settings.MUTED:
		failures.append("El silencio debe reflejarse en la aldea")
	audio._load_settings()
	if (
		not audio.muted
		or not is_equal_approx(audio.effects_volume, 0.35)
		or not is_equal_approx(audio.ambience_volume, 0.82)
		or not is_equal_approx(audio.music_volume, 0.68)
	):
		failures.append("La mezcla debe persistir con tres niveles independientes")
	settings.toggle.pressed.emit()
	settings.card.get_node("Close").pressed.emit()
	if walk.panel != null or AudioServer.is_bus_mute(0):
		failures.append("No se restauró el sonido")
	audio.set_music_volume(original[0])
	audio.set_effects_volume(original[1])
	audio.set_ambience_volume(original[2])
	audio.set_muted(muted)


func _check_schema() -> void:
	var session: GameSession = GameSession.new()
	var stats: GladeProgress = GladeProgress.new()
	for expected: int in [4, 4, 3, 2, 1, 1]:
		if stats.finish("paths", true, true) != expected:
			failures.append("Límite por repetición incorrecto")
	if stats.finish("maze", false, false) != 2 or stats.finish("paths", true, true) != 2:
		failures.append("La variedad debe recuperar un escalón")
	var deck: RefCounted = preload("res://scripts/features/grid_paths/village_path_deck.gd").new()
	session.record_learning(["Miis"], "practice", "adaptive")
	deck.history.visits["Miis"] = 1
	if deck.priority("Miis", session) >= deck.priority("Kaax", session):
		failures.append("No se espació el repaso")
	session.learning_clock += LearningProgress.RECALL_GAP
	if deck.priority("Miis", session) <= deck.priority("Kaax", session):
		failures.append("No se priorizó la práctica con apoyo")
	session.reset()
	var old: Dictionary = session.snapshot()
	old.erase("glade")
	old.magic_points = 42
	if not session.restore(old) or session.magic_points != 42 or not session.glade.stars.is_empty():
		failures.append("Una partida vigente sin aldea debe seguir abriendo")
	session.glade.stars.append("log")
	var before: Dictionary = session.snapshot()
	for bad: Dictionary in [
		{"room": "river"},
		{"phase": INF},
		{"phase": 4},
		{"seeds": -1},
		{"seeds": 2.5},
		{"automatic": 1},
		{"position": [false, 1]},
		{"position": [100, NAN]},
		{"stars": ["log", "log"]},
		{"stars": ["other"]},
		{"rounds": [[1, 1], [], [], []]},
		{"reviewed": ["mayak"]},
		{"pressure": {"paths": 9}},
		{"unlocked": [0, 0]},
		{"unlocked": [0, 3]},
		{"unlocked": []},
		{"pieces": [{"area": 0, "item": 2, "x": 0, "y": 0}]},
		{"pieces": [{"area": 0, "item": 0, "x": 4, "y": 0}]},
		{"pieces": [{"area": 0, "item": 0, "x": 0, "y": 0}, {"area": 0, "item": 0, "x": 0, "y": 0}]}
	]:
		var broken: Dictionary = before.duplicate(true)
		broken.glade.merge(bad, true)
		if session.restore(broken) or session.snapshot() != before:
			failures.append("Se aceptó un dato inválido de aldea: " + str(bad))
	session.reset()
	if not session.glade.stars.is_empty():
		failures.append("Reiniciar debe limpiar el paseo")


func _check_profiles() -> void:
	walk._select_time(2)
	walk._guide()
	await _capture("perfiles")
	walk._switch(2)
	if (
		walk.profiles.active != 2
		or walk.points != 8
		or walk.world.indoors
		or not walk.collected.is_empty()
		or not walk.furniture[1].is_empty()
	):
		failures.append("El perfil nuevo heredó datos")
	walk.atmosphere.phase = 1.25
	walk._select_time(4)
	var safe: Vector2 = walk.hero.position
	var repo: SaveRepository = walk.profiles.repository
	walk.profiles.repository = SaveRepository.new("user://missing_directory/no_slot.json")
	walk.profiles.session.record_learning(["lak"], "recall", "test_lak")
	if walk.save_before_quit() or not walk.notice.visible:
		failures.append("El fallo de escritura debe impedir salir")
	walk._switch(1)
	if walk.profiles.active != 2 or walk.points != 18 or repo.load_progress().magic_points != 8:
		failures.append("Fallar al guardar debe conservar la visita y el archivo previo")
	walk.profiles.repository = repo
	walk._retry()
	if walk.notice.visible or repo.load_progress().magic_points != 18:
		failures.append("Reintentar debe guardar sin duplicar el premio")
	walk._switch(1)
	if (
		not walk.world.indoors
		or walk.world.shopping
		or walk.points != 16
		or walk.furniture[1].size() != 2
		or walk.atmosphere.period() != 2
		or walk.atmosphere.automatic
	):
		failures.append("No se recuperaron casa, saldo y noche")
	if not walk.save_before_quit():
		failures.append("No se pudo guardar al salir")
	walk.queue_free()
	await process_frame
	walk = load("res://scenes/features/village/aldea_libre.tscn").instantiate()
	walk.profiles = GladeProfiles.new(slots)
	root.add_child(walk)
	current_scene = walk
	await _capture("casa_recargada")
	if (
		not walk.world.indoors
		or walk.furniture[1].size() != 2
		or 2 not in walk.unlocked
		or walk.points != 16
		or walk.progress.completed != 1
		or walk.progress.rounds[0].size() != 2
		or walk.progress.previous.size() != 3
		or walk.progress.pressure.get("paths") != 1
		or "k'áan" not in walk.progress.reviewed
		or not walk.routes.clear_at(walk.hero.position)
	):
		failures.append("Reiniciar la escena perdió progreso")
	walk._visit(walk.EXIT_ROOM)
	if walk.collected.size() != 4:
		failures.append("No se recuperaron las estrellas")
	walk._switch(2)
	if (
		not walk.atmosphere.automatic
		or not is_equal_approx(walk.atmosphere.phase, 1.25)
		or walk.hero.position.distance_to(safe) > 0.1
		or walk.points != 18
	):
		failures.append("Se mezclaron posición, ciclo y saldo")

	# Usar solo estos dos archivos desechables del perfil aislado de validación.
	var damaged: String = slots[0].save_path
	_corrupt(damaged)
	walk._switch(1)
	if walk.profiles.active != 1 or walk.points != 16:
		failures.append("No se recuperó el respaldo del perfil 1")
	walk._switch(2)
	_corrupt(damaged)
	_corrupt(damaged + ".bak")
	walk._switch(1)
	if walk.profiles.active != 2 or walk.points != 18 or walk.panel == null:
		failures.append("Una carga dañada no debe desplazar la visita activa")
	walk._close()

	walk._guide()
	walk._demo_catalog()
	if walk.points < 44:
		failures.append("Faltan puntos para probar el catálogo")


func _pick(key: String) -> void:
	var base: int = GladeProgress.ITEMS.find(key.get_slice("|", 0) + "|")
	var index: int = walk.object_picker.get_item_index(base)
	if index < 0:
		failures.append("Falta el objeto " + key)
		return
	walk.object_picker.select(index)
	walk._select_object(index)
	var choice: int = walk.variant_picker.get_item_index(GladeProgress.ITEMS.find(key))
	if choice < 0:
		failures.append("Falta la variante " + key)
		return
	walk.variant_picker.select(choice)
	walk._select_variant(choice)


func _corrupt(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		failures.append("Falta archivo de prueba")
		return
	file.store_string("{")
	file.close()


func _check_adventure() -> void:
	var manager: Node = root.get_node("GameManager")
	var repo: SaveRepository = SaveRepository.new("user://validation_shared_economy.json")
	manager.use_save_repository(repo)
	var story: GameSession = manager.session
	story.reset()
	if walk.profiles.use_adventure(story, manager.save_glade):
		failures.append("La aventura incompleta permitió entrar")
	story.scene_states["world5_cine1"] = {"complete": true}
	story.record_learning(["mayak", "chich", "k'áan", "Jats'uts"], "practice", "story_words")
	story.prepare_sharing_corner()
	if (
		not story.purchase_combination_designs("mayak|chich")
		or not story.confirm_sharing_corner("mayak|chich")
		or not story.purchase_design("k'áan")
	):
		failures.append("No se pudo preparar la partida compartida")
	walk._switch(3)
	if walk.profiles.session != story or walk.points != 4 or 1 not in walk.unlocked:
		failures.append("La aventura debe reutilizar los diseños y el saldo")
	walk._visit(2)
	walk.hero.position = walk.world.counter_point()
	walk._visit(walk.COUNTER)
	walk._shop(2)
	await _capture("compartido")
	_review_if_needed("Jats'uts", 2)
	walk._buy("Jats'uts")
	walk._buy("Jats'uts")
	if story.magic_points != 0 or 2 not in walk.unlocked or repo.load_progress().magic_points != 0:
		failures.append("La hamaca solo debe cobrar el adjetivo que falta")
	walk._close()
	story.learn_word("lak")
	walk._shop()
	walk._buy("lak")
	if 3 in walk.unlocked or story.magic_points != 0:
		failures.append("Saldo insuficiente")
	walk._close()
	story.record_learning(["lak"], "recall", "word_help", true, 0, {"lak": {"support_level": 1}})
	if story.magic_points != 6:
		failures.append("La ayuda parcial debe conservar el premio de seis puntos")
	walk._shop()
	_review_if_needed("lak", 0)
	walk._buy("lak")
	walk._close()
	var copy: GameSession = GameSession.new()
	if (
		not copy.restore(repo.load_progress())
		or copy.magic_points != 2
		or "lak" not in copy.economy.designs
	):
		failures.append("La compra no persistió en la aventura")

	if "lak|Jats'uts" not in _available_keys() or "lak|chich" in _available_keys():
		failures.append("El plato debe heredar solo los atributos compatibles")
	story.record_learning(MagicEconomy.design_words(), "practice", "all_test")
	var catalog: Array[String] = []
	for page: int in 3:
		walk._shop(page)
		await _capture(["objetos", "alimentos", "globales"][page])
		for word: String in walk.SpellShelf.words_for(page):
			if word in catalog:
				failures.append("Hechizo repetido " + word)
			catalog.append(word)
			_review_if_needed(word, page)
			walk._buy(word)
	walk._close()
	if catalog.size() != 14 or walk.unlocked.size() != 37:
		failures.append("Catálogo incompleto %s / %s" % [catalog, _available_keys()])
	walk._visit(walk.EXIT_ROOM)
	walk._visit(0)
	walk._visit(walk.DECORATE_HOME)
	for key: String in GladeProgress.ITEMS:
		_pick(key)
		if walk.SpellShelf.texture(key) == null:
			failures.append("Sin imagen " + key)
	_pick("lak|Jats'uts")
	walk._paint(Vector2(650, 470))
	await _capture("decoracion")
	if (
		not copy.restore(repo.load_progress())
		or GladeProgress.ITEMS.find("lak|Jats'uts") not in copy.glade.cells[1].values()
	):
		failures.append("No se conservó el plato bonito")
	walk._close()


func _check_previous_shop() -> void:
	var previous: Dictionary = GameSession.new().snapshot()
	previous.glade.seeds = 15
	previous.glade.unlocked = [0, 1, 2]
	previous.glade.pieces = [{"area": 1, "x": 1, "y": 2, "item": 2}]
	var repo: SaveRepository = SaveRepository.new("user://validation_old_shop.json")
	var sample: GladeProfiles = GladeProfiles.new([repo, slots[1]])
	if repo.save_progress(previous) != OK or not sample.open(1):
		failures.append("No se pudo abrir la visita anterior")
		return
	if (
		not sample.save()
		or not sample.open(1)
		or sample.session.glade.cells[1].get(Vector2i(1, 2)) != 2
		or sample.session.magic_points != 0
	):
		failures.append("La visita anterior debe conservar la hamaca sin acuñar puntos extra")


func _available_keys() -> Array[String]:
	var result: Array[String] = []
	for i: int in walk.unlocked:
		result.append(GladeProgress.ITEMS[i])
	return result


func _check_paths() -> void:
	walk.path_deck = walk.VillagePathDeck.new()
	for round_ids: Array in walk.progress.rounds:
		round_ids.clear()
	var origin: Vector2 = walk.hero.position
	for level: int in range(1, 5):
		if level == 1:
			walk._visit(1)
			await _capture("santuario")
		walk.hero.position = walk.venue.stations[level - 1]
		origin = walk.hero.position
		walk._interact()
		await _capture("reto%d" % level)
		var played: Array[Dictionary] = []
		var previous: Array[GridWordData] = []
		for turn: int in walk.path_deck.Catalog.LEVELS[level].size():
			if turn > 0:
				walk.practice.completion_overlay.replay_pressed.emit()
				await process_frame
				await process_frame
			if walk.practice.level_number != level or walk.practice.practice_layout in played:
				failures.append("Repetición sin cambio de trazado")
			played.append(walk.practice.practice_layout)
			for word: GridWordData in walk.practice.practice_team:
				if word in previous:
					failures.append("Acompañante repetido desde el santuario")
			previous = walk.practice.practice_team
			var balance: int = walk.points
			var before: Dictionary = walk.profiles.session.economy.awards.duplicate()
			await _solve_paths()
			var change: int = 0
			for word: GridWordData in previous:
				var key: String = VocabularyCatalog.resolve(word.maya_word)
				var total: int = walk.profiles.session.economy.awards.get(key, 0)
				change += total - int(before.get(key, 0))
				if total > 10:
					failures.append("Premio repetido por " + key)
			if walk.points != balance + change + walk.bonus or walk.bonus < 1 or walk.bonus > 4:
				failures.append("El saldo no coincide con las mejoras de las tres palabras")
		walk.practice.completion_overlay.next_pressed.emit()
		await process_frame
		if walk.practice != null or walk.hero.position != origin or not walk.world.visible:
			failures.append("El regreso cambió el origen")
	walk._visit(walk.EXIT_ROOM)


func _solve_paths() -> void:
	var board: GridBoard = walk.practice.grid_board
	var level: int = walk.practice.level_number
	if level in [3, 4]:
		walk.practice.preview_button.pressed.emit()
	if not board.input_enabled:
		failures.append("El tablero no acepta trazos al empezar")
	var data: Dictionary = walk.practice.practice_layout
	var routes: Dictionary = {}
	var endpoints: Array[Vector2i] = []
	for index: int in board.words.size():
		routes[index] = GridReplayLayouts.cells(data.solution[index]).slice(1)
		if (
			board.destination_nodes[index].get_node("House").texture
			!= VillageResidents.HOMES[board.words[index].maya_word]
		):
			failures.append("La vivienda no corresponde al vecino invitado")
		if (
			board.word_nodes[index].get_node("Icon").texture != board.words[index].sprite
			or (
				board.destination_nodes[index].get_node("ArrivedAnimal").texture
				!= board.words[index].sprite
			)
		):
			failures.append("Retrato equivocado")
		endpoints.append(board.words[index].start_cell)
		endpoints.append(board.words[index].destination_cell)
	for source: Dictionary in GridVariantCatalog.DATA.levels.values():
		for layout: Dictionary in [source.base] + source.variants:
			var cells: Array[Vector2i] = GridReplayLayouts.cells(layout.starts + layout.goals)
			if cells.all(func(cell: Vector2i) -> bool: return cell in endpoints):
				failures.append("Extremos repetidos de la aventura")

	for index: int in board.words.size():
		board._handle_press(board.words[index].start_cell)
		for cell: Vector2i in routes[index]:
			board._try_cell(cell)
		if index not in board.connected:
			failures.append("Ruta bloqueada %d / %d" % [level, index])
			return
		walk.practice.arrival_tween.custom_step(60.0)
		await process_frame
		walk.practice.recall.first.text = board.words[index].maya_word
		walk.practice._submit_name()
		walk.practice._close_dialogue()
		if level == 4 and index < 2:
			if board.destination_nodes[index + 1].get_node("Label").text != "?":
				failures.append("Se reveló otra casa al responder")
	if not walk.practice.completion_overlay.visible:
		failures.append("Falta la recompensa de los tres caminos")


func _check_outings() -> void:
	for active: RefCounted in walk.outings:
		active.reset(walk.world)
	var trip: RefCounted = walk.outings[0]
	var far: Vector2 = Vector2(-3400, 1700)
	var seen: Array[int] = []
	var district: Dictionary[int, int] = {}
	for active: RefCounted in walk.outings:
		for pair: int in active.CIRCUITS[active.circuit]:
			for id: int in [active.PAIRS[pair][0], active.PAIRS[pair][1]]:
				if district.get(id, active.circuit) != active.circuit:
					failures.append("Un vecino puede salir en dos circuitos")
				district[id] = active.circuit
	for active: RefCounted in walk.outings:
		active.turn = 0
		active.wait_time = 0.0
		active.advance(walk.world, walk.routes, 0.1, 0, far, false)
		if active.guest < 0 or active.guest in seen or active.host in seen:
			failures.append("Se duplicó un vecino entre barrios")
		seen.append(active.guest)
		seen.append(active.host)
	walk._map()
	await _capture("cuatro_visitas")
	var overview: Control = walk.panel.get_child(0).get_child(1)
	for active: RefCounted in walk.outings:
		var badge: Button = overview.get_node("Guest%d" % (walk.FOLLOW_GUEST + active.circuit))
		for other: Button in overview.pins:
			if badge != other and badge.get_rect().intersects(other.get_rect()):
				failures.append("Retrato superpuesto a " + other.tooltip_text)
		badge.pressed.emit()
		if walk.pending != walk.FOLLOW_GUEST + active.circuit:
			failures.append("El retrato lleva a otro circuito")
		walk._stop()
		active.reset(walk.world)
		active.wait_time = INF
		walk._map()
		overview = walk.panel.get_child(0).get_child(1)
	walk._close()
	for pair: int in trip.PAIRS.size():
		if not trip.start(walk.world, walk.routes, pair):
			failures.append("No inicia el paseo %d" % pair)
			continue
		var id: int = trip.guest
		if walk.world.residents[id].visible:
			failures.append("Se duplicó el visitante")
		for frame: int in 1600:
			trip.advance(walk.world, walk.routes, 0.08, 0, far, false)
			if not walk.routes.clear_at(trip.feet):
				failures.append("El visitante atravesó un obstáculo")
				break
			if trip.visiting:
				break
		if not trip.visiting:
			failures.append("No llegó el visitante")
			trip.reset(walk.world)
			continue
		walk._neighbor_chat(trip.host)
		if walk.panel.get_child(0).get_child(1).get_child(1).text != trip.response:
			failures.append("El anfitrión no reconoce la visita")
		walk._close()
		if pair == 0:
			walk.hero.position = walk.places[id]
			walk._interact()
			if walk.venue == null or walk.entrance != id:
				failures.append("La casa está cerrada durante una visita")
			walk._visit(walk.EXIT_ROOM)
			walk._map()
			await _capture("mapa_visita")
			var atlas: Control = walk.panel.get_child(0).get_child(1)
			atlas.get_node("Guest%d" % walk.FOLLOW_GUEST).pressed.emit()
			for frame: int in 2500:
				if walk.panel != null:
					break
				walk._move(Vector2.ZERO, 1.0 / 60)
			if (
				walk.panel == null
				or walk.panel.get_child(0).get_child(1).get_child(1).text != trip.remark
			):
				failures.append("No se encontró al visitante desde el mapa")
			if walk.hero.position.distance_to(trip.feet) < 60:
				failures.append("Kalin tapa al vecino")
			await _capture("saludo_visita")
			walk._close()
		for frame: int in 1600:
			trip.advance(walk.world, walk.routes, 0.08, 2, far, false)
			if trip.guest < 0:
				break
		if trip.guest >= 0 or not walk.world.residents[id].visible:
			failures.append("No regresó a casa")
			trip.reset(walk.world)
	trip.wait_time = 13.0


func _check_homes() -> void:
	var balance: int = walk.points
	for id: int in walk.world.residents:
		walk.hero.position = walk.places[id]
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_F
		key.pressed = true
		walk._unhandled_input(key)
		if walk.venue == null or walk.entrance != id:
			failures.append("No abre la vivienda %d" % id)
			continue
		if walk.progress.room != "outside" or walk.progress.location != walk.places[id]:
			failures.append("Guardado de visita incorrecto")
		if id in [4, 9, 15]:
			await _capture("visita_%d" % id)
		var order: Array = walk.venue.theme_row[5]
		if not walk.venue.accepts((order[0] + 1) % 3):
			walk.venue.activate((order[0] + 1) % 3)
		if walk.venue.step != 0:
			failures.append("Avance de casa fuera de orden")
		for slot: int in order:
			walk._click(walk.venue.stations[slot] - Vector2(0, 110))
			for frame: int in 220:
				if not walk.routes.walking():
					break
				walk._move(Vector2.ZERO, 1.0 / 60)
		if id in [9, 12, 15]:
			await _capture("final_casa_%d" % id)
		if not walk.venue.completed or walk.points != balance:
			failures.append("Actividad de vivienda %d" % id)
		walk._visit(walk.EXIT_ROOM)
		walk._neighbor_chat(id)
		var house: Node2D = walk.world.destinations[id]
		if (
			walk.panel.get_child(0).get_child(1).get_child(1).text
			!= house.get_meta("thanks_chat")[0]
		):
			failures.append("No recordó la actividad")
		walk._close()
		if id not in walk.pending_thanks:
			failures.append("Se perdió el agradecimiento al cerrar")
		walk._neighbor_chat(id)
		walk._finish_chat()
		if id in walk.pending_thanks:
			failures.append("Se repite el agradecimiento")
		walk._enter_home(id)
		if not walk.venue.completed:
			failures.append("Se perdió el resultado de la casa")
		walk.hero.position = walk.venue.stations[0]
		walk._interact()
		if walk.venue.completed or walk.venue.step != 0:
			failures.append("No reinicia la actividad")
		walk._visit(walk.EXIT_ROOM)
		if walk.world.indoors or walk.hero.position != walk.places[id]:
			failures.append("Salida de vivienda %d" % id)


func _check_evening() -> void:
	var old_phase: float = walk.atmosphere.phase
	for id: int in walk.world.residents:
		var openings: Array[String] = []
		for moment: int in 4:
			walk.atmosphere.phase = float(moment)
			walk._neighbor_chat(id)
			var first: String = walk.panel.get_child(0).get_child(1).get_child(1).text
			if first.is_empty() or first in openings:
				failures.append("Falta variedad al cambiar de hora")
			openings.append(first)
			walk._close()
	walk.atmosphere.phase = 2.0
	walk.night_visits.clear()
	for i: int in [17, 15, 4, 13, 16, 12, 9, 14, 9]:
		var house: Node2D = walk.world.destinations[i]
		var expected: PackedStringArray = house.get_meta(
			(
				"reply"
				if i in [15, 13, 12, 14] or i == 9 and &"Tuul" in walk.night_visits
				else "night_chat"
			)
		)
		walk._neighbor_chat(i)
		if walk.panel.get_child(0).get_child(1).get_child(1).text != expected[0]:
			failures.append("No se enlazó la historia de " + str(house.name))
		walk._finish_chat()
	walk.night_visits.clear()
	walk.atmosphere.phase = old_phase
	var glade: Node = walk.world
	for i: int in glade.residents:
		var visitor: Vector2 = glade.residents[i].global_position
		glade.animate_neighbors(0.4, glade.to_local(visitor), 0, false)
		if not visitor.is_equal_approx(glade.residents[i].global_position):
			failures.append("El vecino se mueve mientras Kalin lo saluda")
	glade.animate_neighbors(0.1, Vector2.ZERO, 0, true)
	for i: int in glade.residents:
		if glade.residents[i].position != glade.starts[i]:
			failures.append("Movimiento reducido en el porche")


func _check_neighbor_paths() -> void:
	_gather_residents()
	var balance: int = walk.points
	for index: int in [3, 4, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17]:
		walk.night_visits.clear()
		var house: Node2D = walk.world.destinations[index]
		var animal: String = "Peek'" if index == 3 else house.get_node("Name").text
		var origin: Vector2 = walk.places[index]
		walk.hero.position = origin
		walk.camera.position = walk._camera_target()
		walk._interact()
		if walk.panel == null:
			failures.append("Sin diálogo para " + animal)
			continue
		await process_frame
		if walk.panel.size.y > 720 or walk.panel.size.x > 1280:
			failures.append("El diálogo no cabe en 1280 × 720 para " + animal)
		if index in [3, 9, 12, 17]:
			await _capture("vecino%d" % index)
		var chat: VBoxContainer = walk.panel.get_child(0)
		var lines: PackedStringArray = house.get_meta(walk.CHAT_KEYS[walk.atmosphere.period()])
		if (
			walk.panel.position.y < 400
			or not chat.find_children("*", "Button", true, false).is_empty()
		):
			failures.append("La charla debe quedar abajo y sin botones")
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_E
		key.pressed = true
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		key.echo = true
		walk._input(key)
		key.echo = false
		for turn: int in lines.size():
			if walk.panel == null or chat.get_child(1).get_child(1).text != lines[turn]:
				failures.append("Secuencia incorrecta para " + animal)
				break
			if walk.reading != null and walk.reading.is_running():
				walk._input(click)
				if (
					chat.get_child(1).get_child(1).visible_ratio < 1.0
					or chat.get_child(1).get_child(1).text != lines[turn]
				):
					failures.append("Se saltó la frase al revelar el texto")
			if turn % 2 == 0:
				walk._input(key)
			else:
				walk._input(click)
			await process_frame
		if walk.panel != null or walk.practice != null or walk.points != balance:
			failures.append("La charla debe terminar sin premios ni juegos")
		walk._interact()
		if walk.panel == null or walk.panel.get_child(0).get_child(1).get_child(1).text != lines[0]:
			failures.append("La nueva charla debe volver al principio")
		walk._close()
		var old_phase: float = walk.atmosphere.phase
		walk.atmosphere.phase = 2.0
		walk._interact()
		var night: PackedStringArray = house.get_meta("night_chat")
		if (
			night.is_empty()
			or night == house.get_meta("conversation")
			or walk.panel.get_child(0).get_child(1).get_child(1).text != night[0]
		):
			failures.append("Falta charla nocturna de " + animal)
		walk._close()
		walk.atmosphere.phase = old_phase
		# Verificar por separado la cobertura de los equipos de Caminos.
		walk._play(GameContent.VOCABULARY[animal].level, animal)
		await process_frame
		var present: bool = false
		for word: GridWordData in walk.practice.grid_board.words:
			if word.maya_word == animal:
				present = true
		if not present:
			failures.append("El vecino no aparece en su reto " + animal)
		if index == 17:
			await _capture("anfitrion")
			walk.practice.preview_button.pressed.emit()
			walk.practice.preview_button.pressed.emit()
			if not walk.practice.used_route_hint:
				failures.append("No se registró la consulta de pistas")
			await _solve_paths()
			if walk.bonus != 3:
				failures.append("El repaso de pistas solo debe afectar al bono de ruta")
			walk.practice.completion_overlay.replay_pressed.emit()
			await process_frame
			await process_frame
			await _capture("otra_partida")
			if not walk.practice.practice_team.any(
				func(item: GridWordData) -> bool: return item.maya_word == animal
			):
				failures.append("Se perdió al anfitrión al repetir")
			await _solve_paths()
			walk.practice.completion_overlay.next_pressed.emit()
			await _capture("regreso")
		else:
			walk.practice.level_header.menu_pressed.emit()
			if walk.points != balance:
				failures.append("Premio por cancelar")
		await process_frame
		if walk.hero.position != origin or walk._near() != index or walk.practice != null:
			failures.append("Regreso incorrecto junto a " + animal)


func _check_deck() -> void:
	var deck: RefCounted = preload("res://scripts/features/grid_paths/village_path_deck.gd").new()
	var seen: Dictionary = {}
	for group: Dictionary in GridVariantCatalog.DATA.levels.values():
		for layout: Dictionary in [group.base] + group.variants:
			var ends: Array = layout.starts + layout.goals
			ends.sort()
			seen[str(ends)] = true
	for level: int in range(1, 5):
		var last: Dictionary = {}
		for turn: int in deck.Catalog.LEVELS[level].size():
			last = deck.draw(level)
			var ends: Array = last.starts + last.goals
			ends.sort()
			if seen.has(str(ends)) or not GridReplayLayouts.has_solution(last, 12, 7):
				failures.append("Reto repetido o sin solución %d / %d" % [level, turn])
			seen[str(ends)] = true
		if deck.draw(level) == last:
			failures.append("Repetición al reiniciar la ronda")


func _review_if_needed(word: String, page: int) -> void:
	if walk.SpellShelf.needs_review(walk.profiles.session, word):
		var balance: int = walk.points
		walk._buy(word)
		walk._review_answer(word, word, page)
		if walk.points != balance or word not in walk.progress.reviewed:
			failures.append("Repaso incorrecto para " + word)


func _check_house() -> void:
	var previous: int = walk.progress.completed
	var balance: int = walk.points
	walk.hero.position = walk.places[walk.MAYA_HOME]
	if walk.venue == null:
		walk._interact()
	walk.hero.position = walk.venue.stations[0]
	walk._interact()
	await process_frame
	if walk.practice == null or not walk.practice.has_method("_current_object"):
		failures.append("Falta La casa maya en el balcón")
		return
	walk.practice.get_node("UI/TopBar/BackBtn").pressed.emit()
	await process_frame
	if walk.practice != null or walk.points != balance or walk.progress.completed != previous:
		failures.append("Cancelar la casa otorgó premios")
	await _capture("invitacion")
	walk._interact()
	await process_frame
	if walk.practice._current_object().animal != "Miis":
		failures.append("Miis debe abrir su casa")
	var origin: Vector2 = walk.hero.position
	var house: Node = walk.practice
	var order: Array[int] = house.round_order.duplicate()
	await _capture("casa_maya")
	for turn: int in house.total_rounds:
		if turn == house.objects.size():
			await _capture("recuerda")
		if house.mission_break.visible:
			failures.append("Se abrió el paseo de campaña")
		house._on_choice_pressed(house._current_object().maya)
		house.next_button.pressed.emit()
		await process_frame
	await create_timer(0.8).timeout
	await _capture("resultado_casa")
	if (
		not house.completion.visible
		or walk.progress.completed != previous + 1
		or walk.progress.pressure.paths != 3
		or walk.bonus != 4
	):
		failures.append("La casa no recuperó el bono de Caminos")
	var copy: GameSession = GameSession.new()
	if (
		not copy.restore(walk.profiles.repository.load_progress())
		or copy.magic_points != walk.points
		or copy.glade.completed != previous + 1
	):
		failures.append("No persistió la actividad")
	house.completion.replay_pressed.emit()
	await process_frame
	await process_frame
	if (
		walk.practice.round_index != 0
		or walk.practice.round_order == order
		or walk.practice._current_object().animal != "Miis"
	):
		failures.append("La repetición no cambió el orden o perdió al vecino")
	var again: Node = walk.practice
	again._show_help()
	again._on_choice_pressed(again.objects[again.round_order[1]].maya)
	for turn: int in again.total_rounds:
		again._on_choice_pressed(again._current_object().maya)
		again.next_button.pressed.emit()
		await process_frame
	if walk.bonus != 2 or walk.progress.completed != previous + 2:
		failures.append("Bono incorrecto al practicar con ayuda y un error")
	again.completion.next_pressed.emit()
	await process_frame
	if walk.practice != null or walk.hero.position != origin or not walk.world.visible:
		failures.append("La casa no regresó al vecino")
	walk._visit(walk.EXIT_ROOM)


func _check_kitchen() -> void:
	var before: int = walk.progress.completed
	var balance: int = walk.points
	walk.hero.position = walk.places[walk.COMAL]
	if walk.venue == null:
		walk._interact()
	walk.hero.position = walk.venue.stations[0]
	walk._interact()
	await process_frame
	walk.practice.header.menu_pressed.emit()
	await process_frame
	if walk.practice != null or walk.points != balance or walk.progress.completed != before:
		failures.append("Cancelar la cocina otorgó premios")
	var origin: Vector2 = walk.hero.position
	if walk.venue == null:
		walk._interact()
	walk.hero.position = walk.venue.stations[0]
	walk._interact()
	await process_frame
	var game: Node = walk.practice
	if game == null or game.round_plan.size() != 6 or game._current_challenge().animal != "Kaax":
		failures.append("Falta la invitación de Kaax a la cocina")
		return
	var first: String = game._current_challenge().food
	for turn: int in 6:
		if game.mission_break.visible:
			game.mission_break.continue_button.pressed.emit()
		var dish: ExerciseEntry = game._current_challenge()
		if turn < 3:
			if not game.kitchen.visible:
				failures.append("Faltan las estaciones de cocina")
			game._deliver_order(dish.food, dish.modifier)
		else:
			game.recall.first.text = dish.food
			game.recall.second.text = dish.modifier
			game._on_serve_pressed()
		game._on_serve_pressed()
		await process_frame
	if not game.completion.visible or walk.progress.completed != before + 1 or walk.bonus <= 0:
		failures.append("Falta el resultado de cocina")
		return
	game.completion.replay_pressed.emit()
	await process_frame
	await process_frame
	if (
		walk.practice._current_challenge().food == first
		or walk.practice._current_challenge().animal != "Kaax"
	):
		failures.append("La repetición debe variar el plato y conservar a Kaax")
	walk.practice.header.menu_pressed.emit()
	await process_frame
	if walk.practice != null or walk.hero.position != origin or not walk.world.visible:
		failures.append("La cocina no regresó al vecino")
	walk._visit(walk.EXIT_ROOM)


func _check_counting() -> void:
	var before: int = walk.progress.completed
	walk.hero.position = walk.places[walk.MARKET]
	walk._interact()
	var origin: Vector2 = walk.venue.stations[0]
	walk.hero.position = origin
	walk._interact()
	await process_frame
	var game: Node = walk.practice
	if game.animal_label.text != "Kay" or game.guests[0] != "Kay":
		failures.append("Kay debe recibir el primer pedido y cuidar una parcela")
	var targets: Array[int] = walk.previous_targets.duplicate()
	game._session.set_amount(0)
	game._on_action_pressed()
	for turn: int in 8:
		game._session.set_amount(game.current_target())
		game._on_action_pressed()
		game._on_action_pressed()
		if turn % 2 == 1:
			if not game.patio.visible:
				failures.append("Falta la visita al jardín")
				return
			game._choose([2, 0, 1, -1][turn / 2])
		await process_frame
	if not game.completion.visible or walk.progress.completed != before + 1 or walk.bonus != 3:
		failures.append("Revisa el bono del tianguis con un error")
		return
	game.completion.replay_pressed.emit()
	await process_frame
	await process_frame
	if walk.previous_targets == targets or walk.practice.animal_label.text != "Kay":
		failures.append("La repetición debe variar las cantidades y conservar a Kay")
	walk.practice.header.menu_pressed.emit()
	await process_frame
	if (
		walk.practice != null
		or walk.hero.position != origin
		or walk.progress.completed != before + 1
	):
		failures.append("Regreso incorrecto del tianguis")
	walk._visit(walk.EXIT_ROOM)


func _check_workshop() -> void:
	var before: int = walk.progress.completed
	walk.hero.position = walk.places[walk.ATELIER]
	walk._interact()
	var origin: Vector2 = walk.venue.stations[0]
	walk.hero.position = origin
	walk._interact()
	await process_frame
	var game: Node = walk.practice
	if game.round_plan.size() != 6 or game._current_challenge().animal != "Áak":
		failures.append("Áak debe abrir el taller")
		return
	var first: String = game._current_challenge().noun
	for turn: int in 6:
		if game.mission_break.visible:
			game.mission_break.continue_button.pressed.emit()
		var order: ExerciseEntry = game._current_challenge()
		if turn < 3:
			game._select_noun(order.noun)
			game._select_adjective(order.adjective)
		else:
			game.recall.first.text = order.noun
			game.recall.second.text = order.adjective
		game._on_cast_pressed()
		game._on_cast_pressed()
		await process_frame
	if not game.completion.visible or walk.progress.completed != before + 1:
		failures.append("Falta el resultado del taller")
		return
	game.completion.replay_pressed.emit()
	await process_frame
	await process_frame
	if (
		walk.practice._current_challenge().noun == first
		or walk.practice._current_challenge().animal != "Áak"
	):
		failures.append("La repetición debe variar el objeto y conservar a Áak")
	walk.practice._on_menu_pressed()
	await process_frame
	if (
		walk.practice != null
		or walk.hero.position != origin
		or walk.progress.completed != before + 1
	):
		failures.append("Regreso incorrecto del taller")
	walk._visit(walk.EXIT_ROOM)
