extends Label

func _ready() -> void:
	GLOBAL.update_ship_info_display.connect(epic_func)
	
func epic_func(throttle : int, speed_km : int) -> void:
	print("signal received")
	pass
