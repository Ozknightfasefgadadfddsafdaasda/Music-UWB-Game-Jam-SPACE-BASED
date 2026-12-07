extends CanvasLayer

func _on_exit_settings_pressed() -> void:
	self.visible = false
	GLOBAL.settings_tab_visible = false


func _ready():
	GLOBAL.toggle_setting_visibility.connect(_change_setting_visible)

func _change_setting_visible(to : bool):
	self.visible = to


func _on_normal_difficulty_pressed() -> void:
	GLOBAL.change_ship_difficulty.emit(false)

func _on_hard_difficulty_pressed() -> void:
	GLOBAL.change_ship_difficulty.emit(true)
