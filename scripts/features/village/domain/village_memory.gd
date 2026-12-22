extends RefCounted
class_name VillageMemory

## Una preferencia personal sobre algo vivido. No produce evidencia de aprendizaje.
const KEYS: Array[String] = ["home", "party", "meal"]
const TITLES: Array[String] = ["Nuestro rincón", "Preparar la fiesta", "Compartir la comida"]
const FAREWELL_TITLES: Array[String] = ["Dar las gracias", "Desear buen viaje", "Hasta otro día"]

const PORTRAITS := {
	"Peek'": "Los senderos de Peek’",
	"Miis": "El rincón de Miis",
	"Kaax": "La merienda de Kaax",
	"Áak": "La calma de Áak",
	"Kéej": "Huellas entre las hojas",
	"K'éek'en": "Un paseo por el monte",
	"Ma'ax": "Entre las ramas",
	"Kuuts": "Plumas de colores",
	"Báalam": "Pasos bajo la luna",
	"T'u'ul": "Saltos en el claro",
	"Kay": "El río de Kay",
	"Ch'íich'": "Un vuelo al amanecer",
}


static func options(visits: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for animal: String in PORTRAITS:
		var moment: Dictionary = for_animal(visits, animal)
		if moment.is_empty():
			moment = {
				"kind": "portrait",
				"title": PORTRAITS[animal],
				"animal": animal,
				"item": "",
				"quality": ""
			}
		result.append(moment)
	return result


## Sólo las entregas confirmadas pueden convertirse en recuerdos de un habitante.
static func for_animal(visits: Array[Dictionary], animal: String) -> Dictionary:
	for index: int in range(mini(visits.size(), KEYS.size()) - 1, -1, -1):
		for moment: Dictionary in delivered_moments(visits[index], index):
			if moment.animal == animal:
				return moment
	return {}


static func delivered_moments(visit: Dictionary, chapter: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if chapter not in range(KEYS.size()):
		return result
	var combinations: Variant = visit.get("combination_tasks")
	var residents: Variant = visit.get("residents")
	if combinations is not Array or residents is not Array:
		return result
	for task: int in ExerciseProgress.restore_markers(visit.get("delivered"), 3):
		if task >= combinations.size() or task >= residents.size():
			continue
		if combinations[task] is not String or residents[task] is not String:
			continue
		var parts: PackedStringArray = combinations[task].split("|")
		if parts.size() != 2 or not CombinationCatalog.allowed(combinations[task]):
			continue
		var moment: Dictionary = normalize(
			{
				"kind": KEYS[chapter],
				"title": TITLES[chapter],
				"animal": residents[task],
				"item": parts[0],
				"quality": parts[1]
			}
		)
		if not moment.is_empty():
			result.append(moment)
	return result


static func normalize(value: Variant) -> Dictionary:
	if value is not Dictionary:
		return {}
	for key: String in ["kind", "title", "animal", "item", "quality"]:
		if value.get(key) is not String:
			return {}
	if value.kind == "portrait":
		if (
			PORTRAITS.get(value.animal) != value.title
			or not value.item.is_empty()
			or not value.quality.is_empty()
		):
			return {}
		return {
			"kind": "portrait",
			"title": value.title,
			"animal": value.animal,
			"item": "",
			"quality": ""
		}
	if value.kind not in KEYS:
		return {}
	var index: int = KEYS.find(value.kind)
	if value.title not in [TITLES[index], FAREWELL_TITLES[index]]:
		return {}
	var animal: Dictionary = VocabularyCatalog.entry(value.animal)
	if animal.is_empty() or int(animal.get("world", 0)) != 1:
		return {}
	if (
		not value.item.is_empty()
		and not CombinationCatalog.allowed(value.item + "|" + value.quality)
	):
		return {}
	if value.item.is_empty() and not value.quality.is_empty():
		return {}
	return {
		"kind": value.kind,
		"title": value.title,
		"animal": value.animal,
		"item": value.item,
		"quality": value.quality
	}


static func from_checkpoint(state: Dictionary) -> Dictionary:
	return normalize(state.get("memory"))
