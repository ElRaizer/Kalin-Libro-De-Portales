extends RefCounted
class_name CountingSession

## Estado y reglas de «Las piedras que cuentan». Recibe la configuración y
## devuelve resultados; no conoce nodos, autoloads ni archivos. Los números de
## la partida salen de la semilla guardada, así que reanudar pide los mismos.
## El checkpoint se valida campo por campo.

## Qué pasó al poner una pieza, para que la vista lo cuente y lo haga sonar.
enum Placement {
	ADDED,  ## La pieza quedó en el piso elegido.
	MERGED,  ## Cinco puntos se juntaron en una barra.
	CARRIED,  ## Veinte subieron como un punto al piso de arriba.
	SHELL,  ## Se puso la concha del cero.
	FULL,  ## La pieza ya no cabe en ese piso.
	SHELL_TAKEN,  ## La concha sólo va en el piso de abajo vacío.
}

const MAX_MISTAKES: int = 1000

var round_index: int = 0
var waiting: bool = false
var seed_value: int = 1
var twenties: int = 0
var units: int = 0
var shell: bool = false
var active_floor: MayaNumeral.Floor = MayaNumeral.Floor.UNITS
var mistakes: int = 0
enum Task { WRITE, READ, COMPLETE }
var gardens: Array[int] = []
var _targets: Array[int] = []
var _plan_key: String = ""


func restore(state: Dictionary, content: CountingSet) -> void:
	seed_value = clampi(_int(state.get("layout_seed"), seed_value), 1, 2000000000)
	_targets.clear()
	_plan_key = _content_key(content)
	var saved_targets: Variant = state.get("targets")
	if _valid_targets(saved_targets, content):
		_targets.assign(saved_targets)
	elif not state.has("targets") and state.has("round"):
		# Un checkpoint de semilla conserva sus cantidades; la siguiente captura guarda el plan.
		_targets = _shuffled_targets(content).slice(0, content.round_count)
	round_index = clampi(_int(state.get("round"), 0), 0, content.round_count)
	gardens.clear()
	var saved: Variant = state.get("gardens", [])
	if content.round_count == 8:
		for i: int in maxi(0, mini(3, round_index >> 1)):
			var id: int = _int(saved[i], -1) if saved is Array and i < saved.size() else -1
			if id not in [0, 1, 2] or id in gardens:
				id = 0
				while id in gardens:
					id += 1
			gardens.append(id)
	if round_index >= content.round_count:
		return
	twenties = clampi(_int(state.get("twenties"), 0), 0, MayaNumeral.MAX_TWENTIES)
	units = clampi(_int(state.get("units"), 0), 0, MayaNumeral.BASE - 1)
	shell = state.get("shell") is bool and state.shell and units == 0
	active_floor = (
		MayaNumeral.Floor.TWENTIES
		if _int(state.get("floor"), 0) == MayaNumeral.Floor.TWENTIES
		else MayaNumeral.Floor.UNITS
	)
	mistakes = clampi(_int(state.get("mistakes"), 0), 0, MAX_MISTAKES)
	if task(content) == Task.COMPLETE and numeral_value() < initial_amount(content):
		set_amount(initial_amount(content))
	# El indicador de espera sólo vale si la tablilla guardada es correcta.
	waiting = state.get("waiting") is bool and state.waiting and is_solved(target(content))


func snapshot() -> Dictionary:
	return (
		{
			"round": round_index,
			"waiting": waiting,
			"layout_seed": seed_value,
			"twenties": twenties,
			"units": units,
			"shell": shell,
			"floor": int(active_floor),
			"mistakes": mistakes,
			"gardens": gardens.duplicate(),
			"targets": _targets.duplicate()
		}
		. duplicate(true)
	)


## Los números de la partida, distintos entre sí y en el orden en que se piden.
func targets(content: CountingSet) -> Array[int]:
	if _plan_key == _content_key(content) and _targets.size() == content.round_count:
		return _targets.duplicate()
	_plan_key = _content_key(content)
	_targets.clear()
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = hash("%d:numbers" % seed_value)
	var shells: Array[int] = []
	for value: int in range(content.min_value, content.max_value + 1):
		if MayaNumeral.needs_shell(value):
			shells.append(value)
	var required_shell: int = (
		shells[random.randi_range(0, shells.size() - 1)] if not shells.is_empty() else -1
	)
	var span: int = content.max_value - content.min_value + 1
	for index: int in range(content.round_count):
		var lower: int = content.min_value + floori(float(span * index) / content.round_count)
		var upper: int = (
			content.min_value + floori(float(span * (index + 1)) / content.round_count) - 1
		)
		_targets.append(
			(
				required_shell
				if required_shell >= lower and required_shell <= upper
				else random.randi_range(lower, upper)
			)
		)
	return _targets.duplicate()


func _content_key(content: CountingSet) -> String:
	return "%d:%d:%d:%d" % [seed_value, content.min_value, content.max_value, content.round_count]


func _valid_targets(value: Variant, content: CountingSet) -> bool:
	if value is not Array or value.size() != content.round_count:
		return false
	var seen: Array[int] = []
	for number: Variant in value:
		if (
			not SaveSchema.is_number(number)
			or float(number) != floor(float(number))
			or float(number) < content.min_value
			or float(number) > content.max_value
			or int(number) in seen
		):
			return false
		seen.append(int(number))
	return true


func _shuffled_targets(content: CountingSet) -> Array[int]:
	var pool: Array[int] = []
	for value: int in range(content.min_value, content.max_value + 1):
		pool.append(value)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = hash("%d:numbers" % seed_value)
	for index: int in range(pool.size() - 1, 0, -1):
		var other: int = random.randi_range(0, index)
		var swap: int = pool[index]
		pool[index] = pool[other]
		pool[other] = swap
	return pool.slice(0, content.round_count)


func target(content: CountingSet) -> int:
	return targets(content)[round_index]


## Animal que pide el número de esta ronda.
func gardener(content: CountingSet, plot: int) -> String:
	return content.requesters[(seed_value + plot) % content.requesters.size()]


func requester(content: CountingSet) -> String:
	if not gardens.is_empty():
		return gardener(content, gardens.back())
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = hash("%d:%d:requester" % [seed_value, round_index])
	return content.requesters[random.randi_range(0, content.requesters.size() - 1)]


func is_guided(content: CountingSet) -> bool:
	return round_index < content.guided_rounds


func next_round() -> void:
	round_index += 1
	waiting = false
	mistakes = 0
	clear_numeral()


func is_finished(count: int) -> bool:
	return round_index >= count


# ─── Construir el numeral ────────────────────────────────────────────────────
func select_floor(value: MayaNumeral.Floor) -> void:
	active_floor = value


func add_dot() -> Placement:
	return _add(MayaNumeral.DOT_VALUE)


func add_bar() -> Placement:
	return _add(MayaNumeral.BAR_VALUE)


func add_shell() -> Placement:
	if active_floor != MayaNumeral.Floor.UNITS or units > 0 or shell:
		return Placement.SHELL_TAKEN
	shell = true
	return Placement.SHELL


func clear_numeral() -> void:
	twenties = 0
	units = 0
	shell = false
	active_floor = MayaNumeral.Floor.UNITS


## Retira una pieza visible del piso elegido sin modificar el otro piso.
func remove_piece() -> void:
	if active_floor == MayaNumeral.Floor.TWENTIES:
		twenties = maxi(0, twenties - 1)
	elif units > 0:
		units -= MayaNumeral.DOT_VALUE if MayaNumeral.dots_of(units) > 0 else MayaNumeral.BAR_VALUE
	else:
		shell = false


func numeral_value() -> int:
	return MayaNumeral.value_of(twenties, units)


## Correcto: vale el número y, si sólo tiene veintenas, lleva la concha abajo.
func is_solved(number: int) -> bool:
	return numeral_value() == number and (shell or not MayaNumeral.needs_shell(number))


func miss() -> void:
	mistakes = mini(mistakes + 1, MAX_MISTAKES)


func _add(amount: int) -> Placement:
	if active_floor == MayaNumeral.Floor.TWENTIES:
		if twenties + amount > MayaNumeral.MAX_TWENTIES:
			return Placement.FULL
		twenties += amount
		return Placement.ADDED
	var total: int = units + amount
	if total >= MayaNumeral.BASE:
		if twenties >= MayaNumeral.MAX_TWENTIES:
			return Placement.FULL
		twenties += 1
		units = total - MayaNumeral.BASE
		shell = units == 0
		return Placement.CARRIED
	var merged: bool = (
		amount == MayaNumeral.DOT_VALUE and MayaNumeral.dots_of(units) == MayaNumeral.MAX_DOTS
	)
	units = total
	shell = false
	return Placement.MERGED if merged else Placement.ADDED


static func _int(value: Variant, fallback: int) -> int:
	if (value is int or value is float) and is_finite(float(value)):
		return int(clampf(float(value), -2000000000, 2000000000))
	return fallback


func task(content: CountingSet) -> Task:
	if content.round_count != 8 or round_index < content.guided_rounds:
		return Task.WRITE
	if round_index in [3, 6]:
		return Task.READ
	if round_index in [4, 7] and target(content) > 1:
		return Task.COMPLETE
	return Task.WRITE


func initial_amount(content: CountingSet) -> int:
	if task(content) != Task.COMPLETE:
		return 0
	return maxi(1, target(content) - 3 - (seed_value + round_index) % 10)


func set_amount(amount: int) -> void:
	twenties = MayaNumeral.twenties_of(amount)
	units = MayaNumeral.units_of(amount)
	shell = MayaNumeral.needs_shell(amount)


func adjust(content: CountingSet, delta: int) -> bool:
	var amount: int = numeral_value() + delta
	if (
		waiting
		or task(content) == Task.WRITE
		or amount < initial_amount(content)
		or amount > MayaNumeral.max_value()
	):
		return false
	set_amount(amount)
	return true
