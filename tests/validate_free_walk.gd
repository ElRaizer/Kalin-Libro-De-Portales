extends SceneTree

var walk: Node
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _capture(title: String) -> void:
	await process_frame
	await process_frame
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			var folder: String = arg.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(folder)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder.path_join(title + ".png"))


func _run() -> void:
	walk = load("res://scenes/features/village/aldea_libre.tscn").instantiate()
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
	walk._buy(1)
	if walk.seeds != 15:
		failures.append("Compra fuera del mostrador")
	await _capture("mostrador")
	walk._click(walk.world.counter.global_position)
	for step: int in 100:
		if walk.panel != null:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.panel == null or walk._near() != walk.COUNTER:
		failures.append("El mostrador no abre el catálogo")
	walk._buy(1)
	walk._buy(1)
	if walk.seeds != 0 or walk.unlocked.size() != 2:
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
	walk._choose(1)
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
	if walk.seeds != 0 or walk.practice != null:
		failures.append("Salir de la práctica otorgó semillas")
	walk._play()
	await process_frame
	var board: GridBoard = walk.practice.grid_board
	var routes: Dictionary = GridPathFixture.routes(board)
	for index: int in board.words.size():
		board._handle_press(board.words[index].start_cell)
		for cell: Vector2i in routes[index]:
			board._try_cell(cell)
		walk.practice.arrival_tween.custom_step(60.0)
		await process_frame
		walk.practice.recall.first.text = board.words[index].maya_word
		walk.practice._submit_name()
		walk.practice._close_dialogue()
	if not walk.practice.completion_overlay.visible:
		failures.append("Falta la recompensa de los tres caminos")
	walk.practice.completion_overlay.next_pressed.emit()
	await process_frame
	walk._visit(0)
	if walk.seeds != 25 or walk.furniture[1].size() != 2:
		failures.append("Regreso a casa incorrecto")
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
	for point: Vector2 in [
		Vector2(420, 330),
		Vector2(800, 310),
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
	walk._click(walk.porch.global_position - Vector2(0, 140))
	for i: int in 160:
		if walk.panel != null:
			break
		walk._move(Vector2.ZERO, 1.0 / 60)
	if walk.panel == null or walk._near() != 3:
		failures.append("La puerta debe llevar al encuentro con Peek'")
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
	for id: int in [4, 7, 8]:
		var door: String = {4: "Balcony", 7: "Kitchen", 8: "ReturnSign"}[id]
		var art: Sprite2D = walk.world.south.get_node(door + "/Art")
		walk._click(art.global_position)
		if walk.pending != id:
			failures.append("Destino de fachada incorrecto")
		for step: int in 400:
			if walk.panel != null:
				break
			walk._move(Vector2.ZERO, 1.0 / 60)
		if walk.panel == null or walk._near() != id:
			failures.append("No se pudo interactuar en " + door)
		walk._close()
	walk.hero.position = walk.lane.get_node("Spawn").global_position


func _check_regions() -> void:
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
	if atlas.pins.size() != 16 or walk.panel.size.y > 720:
		failures.append("Revisar destinos y tamaño del mapa")
	for pin: Button in atlas.pins:
		for other: Button in atlas.pins:
			if other != pin and pin.get_rect().intersects(other.get_rect()):
				failures.append(
					"Se superponen destinos " + pin.tooltip_text + " y " + other.tooltip_text
				)
	var destinations: Array[int] = [0, 1, 2, 3, 4, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, -1]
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
