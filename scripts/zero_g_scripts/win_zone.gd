extends Area2D

@export var is_final_win: bool = false

func _on_area_entered(_area: Area2D) -> void:
	GLOBAL.zero_g_level_finished.emit(is_final_win)
	print("win_detected!!")
