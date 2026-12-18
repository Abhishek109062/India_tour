extends Button

@export var action := ""

func _ready() -> void:
	button_down.connect(_press)
	button_up.connect(_release)
	focus_mode = Control.FOCUS_NONE
	modulate = Color(1, 1, 1, 0.82)

func _press() -> void:
	if not action.is_empty():
		Input.action_press(action)

func _release() -> void:
	if not action.is_empty():
		Input.action_release(action)
