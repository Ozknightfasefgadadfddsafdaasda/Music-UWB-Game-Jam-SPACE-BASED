extends Label



func epic_func(throttle : int, speed_km : int) -> void:
	print("signal received")
	pass

func _ready() -> void:
	GLOBAL.update_ship_info_display.connect(epic_func)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	GLOBAL.update_ship_info_display.connect(epic_func)
	pass
