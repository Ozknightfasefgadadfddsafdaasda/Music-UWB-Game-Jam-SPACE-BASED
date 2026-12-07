extends CanvasLayer
@onready var settings_tab: CanvasLayer = $SettingsTab

func _ready() -> void:
	GLOBAL.show_pause_menu.connect(_on_pause_menu_signal)
	
func _on_pause_menu_signal(status : bool):
	self.visible = status


func _on_button_settings_pressed() -> void:
	settings_tab.visible = true
	GLOBAL.settings_tab_visible = true
	self.visible = false
