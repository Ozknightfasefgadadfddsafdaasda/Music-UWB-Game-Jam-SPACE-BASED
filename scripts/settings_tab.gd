extends CanvasLayer

@export
var Difficulty_Normal: bool
var Difficulty_Hard: bool

func _on_exit_settings_pressed() -> void:
	self.visible = false
	


func _on_normal_difficulty_pressed() -> void:
	Difficulty_Normal = true
	Difficulty_Hard = false
	print("Difficulty Changed to Normal")


func _on_hard_difficulty_pressed() -> void:
	Difficulty_Normal = false
	Difficulty_Hard = true
	print("Difficulty Changed to Hard")
