extends Button

func _on_pressed() -> void:
	unpause()

func _input(event: InputEvent) -> void:
	if(get_tree().paused and event.is_action_pressed("escape")):
		get_viewport().set_input_as_handled()
		unpause()
	
func unpause():
	get_tree().paused = false
	GLOBAL.toggle_pause_menu()
