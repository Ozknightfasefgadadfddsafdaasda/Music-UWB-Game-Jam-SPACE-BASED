extends Area2D

func _on_area_entered(_area: Area2D) -> void:
	GLOBAL.zero_g_level_finished.emit()
	print("win_detected!!")
