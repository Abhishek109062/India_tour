extends Button

@export var action := ""
var holding_action := false

func _ready() -> void:
	button_down.connect(_press)
	button_up.connect(_release)
	focus_mode = Control.FOCUS_NONE
	modulate = Color(1, 1, 1, 0.82)

func _press() -> void:
	if not action.is_empty():
		holding_action = true
		Input.action_press(action)

func _release() -> void:
	if holding_action:
		holding_action = false
		Input.action_release(action)

func _exit_tree() -> void:
	_release()
