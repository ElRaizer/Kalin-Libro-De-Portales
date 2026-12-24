extends Node

## Mantiene separado el foco de teclado del puntero. Los botones de Godot
## reciben foco al hacer clic; lo liberamos al usar el ratón para que el borde
## amarillo represente únicamente la navegación por teclado.

var _mouse_focused_control: Control
var _saved_focus_style: StyleBox
@export var empty_focus_style: StyleBoxEmpty
signal preferences_changed
const PREFERENCES_PATH := "user://kalin_preferences.cfg"
var reduced_motion: bool = false
var reduced_flashes: bool = false
var instant_text: bool = false
var manual_cinematics: bool = true
var smooth_60: bool = false
var _initial_limit: int
var _initial_sync: DisplayServer.VSyncMode
const PREFERENCE_KEYS: Array[String] = [
	"reduced_motion", "reduced_flashes", "instant_text", "manual_cinematics", "smooth_60"
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_initial_limit = Engine.max_fps
	_initial_sync = DisplayServer.window_get_vsync_mode()
	var config: ConfigFile = ConfigFile.new()
	if config.load(PREFERENCES_PATH) != OK:
		return
	for key: String in PREFERENCE_KEYS:
		var default_enabled: bool = key == "manual_cinematics"
		var enabled: Variant = config.get_value("comfort", key, default_enabled)
		set(key, enabled if enabled is bool else default_enabled)
	if smooth_60:
		_apply_frame_mode()


func _apply_frame_mode() -> void:
	if DisplayServer.get_name() == "headless":
		return
	Engine.max_fps = 60 if smooth_60 else _initial_limit
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_DISABLED if smooth_60 else _initial_sync
	)


func set_preference(key: String, enabled: bool) -> void:
	if key not in PREFERENCE_KEYS:
		return
	set(key, enabled)
	if key == "smooth_60":
		_apply_frame_mode()
	var config: ConfigFile = ConfigFile.new()
	for preference: String in PREFERENCE_KEYS:
		config.set_value("comfort", preference, get(preference))
	var error: Error = config.save(PREFERENCES_PATH)
	if error != OK:
		push_warning("No se pudieron guardar las preferencias de lectura (error %d)." % error)
	get_tree().call_group("comfort_visuals", "apply_comfort_settings")
	preferences_changed.emit()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventMouseMotion:
		call_deferred(&"_hide_keyboard_visuals")
		return

	if event is InputEventKey and event.pressed and not event.echo and _is_navigation_event(event):
		_show_keyboard_visuals()
		# La navegación de Godot cambia el foco después de `_input`; una segunda
		# actualización muestra el borde en el nuevo control.
		call_deferred(&"_show_keyboard_visuals")


func _is_navigation_event(event: InputEventKey) -> bool:
	return (
		event.is_action_pressed(&"ui_left")
		or event.is_action_pressed(&"ui_right")
		or event.is_action_pressed(&"ui_up")
		or event.is_action_pressed(&"ui_down")
		or event.is_action_pressed(&"ui_focus_next")
		or event.is_action_pressed(&"ui_focus_prev")
		or event.is_action_pressed(&"ui_accept")
	)


func _hide_keyboard_visuals() -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	if is_instance_valid(focused):
		if _mouse_focused_control != focused:
			_restore_focus_style()
			_mouse_focused_control = focused
			_saved_focus_style = (
				focused.get_theme_stylebox(&"focus")
				if focused.has_theme_stylebox_override(&"focus")
				else null
			)
		focused.add_theme_stylebox_override(&"focus", empty_focus_style)
	get_tree().call_group(&"keyboard_focus_visual", &"set_keyboard_visual_visible", false)


func _show_keyboard_visuals() -> void:
	_restore_focus_style()
	get_tree().call_group(&"keyboard_focus_visual", &"set_keyboard_visual_visible", true)


func _restore_focus_style() -> void:
	if is_instance_valid(_mouse_focused_control):
		if _saved_focus_style:
			_mouse_focused_control.add_theme_stylebox_override(&"focus", _saved_focus_style)
		else:
			_mouse_focused_control.remove_theme_stylebox_override(&"focus")
	_mouse_focused_control = null
	_saved_focus_style = null
