extends Node
signal show_pause_menu(status: bool)
var showing_pause = false

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("escape")):
		showing_pause = not showing_pause
		show_pause_menu.emit(showing_pause)

func _ready() -> void:
	get_window().size
