extends RefCounted
class_name CountingSolver

## Forma en la tablilla el número de la ronda actual con los mismos botones que
## usa el jugador. Sólo para pruebas.


static func solve_round(level: Node) -> void:
	var target: int = level.current_target()
	if level.basket.visible:
		for amount: int in [20, 5, 1]:
			for step: int in maxi(0, (target - level._session.numeral_value()) / amount):
				level.basket.buttons[amount].pressed.emit()
		return
	for floor_button: Button in [level.upper_floor, level.lower_floor]:
		floor_button.pressed.emit()
		while (
			level._session.twenties > 0
			if level._session.active_floor == MayaNumeral.Floor.TWENTIES
			else level._session.units > 0 or level._session.shell
		):
			level._on_clear_pressed()
	var twenties: int = MayaNumeral.twenties_of(target)
	if twenties > 0:
		level.upper_floor.pressed.emit()
		for step: int in range(twenties):
			level._on_dot_pressed()
		level.lower_floor.pressed.emit()
	var units: int = MayaNumeral.units_of(target)
	for step: int in range(MayaNumeral.bars_of(units)):
		level._on_bar_pressed()
	for step: int in range(MayaNumeral.dots_of(units)):
		level._on_dot_pressed()
	if MayaNumeral.needs_shell(target):
		level._on_shell_pressed()


static func solve_level(level: Node) -> void:
	for attempt: int in level.content.round_count:
		if level._session.is_finished(level.content.round_count):
			return
		solve_round(level)
		level._on_action_pressed()
		level._on_action_pressed()
		if level.patio.visible:
			if level.patio.demo.visible:
				level.patio._back()
			if level.patio.finished:
				level.patio.close.pressed.emit()
			else:
				level.patio.approach(2 - level._session.gardens.size())
				level.patio._process(3.0)
