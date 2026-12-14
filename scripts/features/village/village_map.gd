extends CanvasLayer
class_name VillageMap

signal travel_requested(district: String)
signal opportunity_requested

var controls: Control
var _origin: WeakRef
var _panel: PanelContainer
var _heading: Label
var _opportunity: Button
var _close: Button
var _world: int = 0
var _places: Array[Button] = []
var _was_paused: bool = false
const AREAS: Array[String] = VillageNeighbours.DISTRICTS
const NAMES: Array[String] = VillageNeighbours.NAMES
const DETAILS: Array[String] = [
	"+ Mi jardín\n★ Sala de retos", "✎ Mesa de trazos\nTus vecinos", "≈ Estanque\nRecuerdos"
]
const WORLDS: Array[int] = [1, 3, 4]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 12
	var shade: ColorRect = ColorRect.new()
	shade.name = "MapControls"
	controls = shade
	shade.size = Vector2(1280, 720)
	shade.color = Color(0.04, 0.13, 0.13, 0.8)
	shade.theme = preload("res://themes/kalin_theme.tres")
	add_child(shade)
	_panel = PanelContainer.new()
	_panel.position = Vector2(100, 98)
	_panel.size = Vector2(1080, 524)
	_panel.theme_type_variation = &"KalinCreamPanel"
	shade.add_child(_panel)
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	_panel.add_child(margin)
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 22)
	margin.add_child(content)
	_heading = Label.new()
	_heading.add_theme_color_override("font_color", Color("164b48"))
	_heading.add_theme_font_size_override("font_size", 30)
	content.add_child(_heading)
	var choices: HBoxContainer = HBoxContainer.new()
	choices.add_theme_constant_override("separation", 16)
	content.add_child(choices)
	for index: int in range(AREAS.size()):
		var place: Button = Button.new()
		place.custom_minimum_size = Vector2(260, 242)
		place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		place.theme_type_variation = &"KalinSecondaryButton"
		place.add_theme_font_size_override("font_size", 21)
		place.pressed.connect(_travel.bind(AREAS[index]))
		place.icon = VillageHome.LANDSCAPES[AREAS[index]]
		place.expand_icon = true
		place.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		place.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		place.add_theme_constant_override("icon_max_width", 170)
		choices.add_child(place)
		if index < 2:
			var route: Label = Label.new()
			route.text = "↔"
			route.add_theme_color_override("font_color", Color("164b48"))
			choices.add_child(route)
		var marker: TextureRect = TextureRect.new()
		marker.name = "Kalin"
		marker.texture = KalinWalker.FRONT
		marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		marker.position = Vector2(8, 12)
		marker.size = Vector2(60, 70)
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place.add_child(marker)
		_places.append(place)
	_opportunity = Button.new()
	_opportunity.custom_minimum_size.y = 56
	_opportunity.theme_type_variation = &"KalinSecondaryButton"
	_opportunity.add_theme_font_size_override("font_size", 21)
	_opportunity.pressed.connect(_follow_opportunity)
	content.add_child(_opportunity)
	_close = Button.new()
	_close.text = "Seguir caminando"
	_close.custom_minimum_size.y = 56
	_close.theme_type_variation = &"KalinSecondaryButton"
	_close.add_theme_font_size_override("font_size", 21)
	_close.pressed.connect(close_map)
	content.add_child(_close)
	hide()


func open_map(current: String, world: int, origin: Control, suggestion: Dictionary = {}) -> void:
	if visible or get_tree().paused:
		return
	_world = world
	_origin = weakref(origin)
	_was_paused = get_tree().paused
	_heading.text = "Mapa de la aldea · estás en " + NAMES[AREAS.find(current)].to_lower()
	for index: int in range(AREAS.size()):
		var unlocked: bool = world >= WORLDS[index]
		_places[index].get_node("Kalin").visible = current == AREAS[index]
		_places[index].disabled = current == AREAS[index]
		_places[index].text = (
			NAMES[index]
			+ "\n"
			+ DETAILS[index]
			+ "\n"
			+ (
				"Estás aquí"
				if current == AREAS[index]
				else ("Ir a este barrio →" if unlocked else "? Cerrado")
			)
		)
		if AREAS[index] == "shore" and GameManager.session.village_expansion.complete:
			_places[index].text += "\nEl claro compartido"
	_opportunity.visible = not suggestion.is_empty()
	if _opportunity.visible:
		var area_name: String = NAMES[AREAS.find(suggestion.area)]
		_opportunity.text = "Ir a «%s» · %s" % [suggestion.title, area_name]
	get_tree().paused = true
	show()
	_close.grab_focus()


func _follow_opportunity() -> void:
	close_map()
	opportunity_requested.emit()


func _travel(area: String) -> void:
	var required: int = WORLDS[AREAS.find(area)]
	if _world < required:
		_heading.text = "%s · llega al mundo %d" % [NAMES[AREAS.find(area)], required]
		return
	close_map()
	travel_requested.emit(area)


func close_map() -> void:
	hide()
	get_tree().paused = _was_paused
	var origin: Control = _origin.get_ref() as Control if _origin != null else null
	if is_instance_valid(origin) and origin.is_visible_in_tree():
		origin.grab_focus()


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close_map()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = _was_paused
