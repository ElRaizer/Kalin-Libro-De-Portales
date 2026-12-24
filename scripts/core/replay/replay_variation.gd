extends RefCounted
class_name ReplayVariation


## Azar acotado: una elección por intento, persistida por la escena.
static func order(
	count: int, seed_value: int, previous_choice: Array = [], fixed_first: bool = false
) -> Array[int]:
	var result: Array[int] = []
	for index: int in range(count):
		result.append(index)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var first: int = 1 if fixed_first else 0
	for index: int in range(count - 1, first, -1):
		var other: int = rng.randi_range(first, index)
		var swap: int = result[index]
		result[index] = result[other]
		result[other] = swap
	if result == previous_choice and count - first > 1:
		var swap: int = result[first]
		result[first] = result[first + 1]
		result[first + 1] = swap
	return result


static func pick(count: int, rng: RandomNumberGenerator, previous_choice: int = -1) -> int:
	if count <= 1:
		return 0
	var chosen: int = rng.randi_range(
		0, count - 2 if previous_choice >= 0 and previous_choice < count else count - 1
	)
	return (
		chosen + 1
		if previous_choice >= 0 and previous_choice < count and chosen >= previous_choice
		else chosen
	)


static func previous(state: Dictionary, key: String, fallback: Variant = null) -> Variant:
	var saved: Variant = state.get("previous_variation", {})
	var value: Variant = saved.get(key, fallback) if saved is Dictionary else fallback
	return fallback if fallback != null and typeof(value) != typeof(fallback) else value


static func replay_state(state: Dictionary) -> Dictionary:
	return SceneStateSchema.replay_state(state)


static func can_skip(state: Dictionary) -> bool:
	return state.get("complete", false) == true or previous(state, "complete", false) == true
