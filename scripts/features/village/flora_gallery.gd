extends Node2D

var page: int = 0


func _unhandled_input(event: InputEvent) -> void:
	var change: int = 0
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
		change = 1
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
		change = -1
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			change = 1
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			change = -1
	if change != 0:
		page = wrapi(page + change, 0, get_child_count())
		position = -get_child(page).position
		get_viewport().set_input_as_handled()
