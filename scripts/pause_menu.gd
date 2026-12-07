extends CanvasLayer

func _ready() -> void:
	GLOBAL.show_pause_menu.connect(_on_pause_menu_signal)
	
func _on_pause_menu_signal(status : bool):
	self.visible = status


func _on_button_settings_pressed() -> void:
	pass
