extends ProjectTest


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var known: Dictionary = {"Miis": true}
	for level: String in ["2", "3", "4"]:
		for board: Dictionary in GridVariantCatalog.DATA.levels[level].variants:
			var game: PathPracticeState = PathPracticeState.new()
			game.configure(board.id, "Miis")
			game.supported = true
			for i: int in range(int(level) - 1):
				for cell: Vector2i in GridReplayLayouts.cells(board.solution[i]):
					game.press(cell)
					var copy: PathPracticeState = PathPracticeState.new()
					var data: Dictionary = JSON.parse_string(JSON.stringify(game.snapshot()))
					check(copy.restore(data, known), board.id + " restore")
					check(copy.snapshot() == game.snapshot(), board.id + " snapshot")
					game = copy
			check(game.done(), board.id)
	var session: GameSession = GameSession.new()
	for word: String in MagicEconomy.design_words():
		session.record_learning([word], "practice", "practice/" + word, true)
	check(session.prepare_sharing_corner(), "preparación")
	check(session.purchase_combination_designs("mayak|chich"), "compra inicial")
	check(session.confirm_sharing_corner("mayak|chich"), "mesa")
	for key: String in CombinationCatalog.targets():
		session.purchase_combination_designs(key)
		check(MagicEconomy.can_build(session.economy, key, session.words_learned), key)
		check(not session.purchase_combination_designs(key), "duplicado")
	check(session.magic_points == 0, "saldo")
	finish("36 tableros y colección")
