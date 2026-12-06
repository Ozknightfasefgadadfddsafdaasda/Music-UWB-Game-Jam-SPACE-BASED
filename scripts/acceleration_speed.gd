extends Label

func _ready() -> void:
	GLOBAL.update_ship_info_display.connect(epic_func)

func epic_func(throttle : int, _speed_km : int) -> void:
	self.text = "Throttle: " + str(throttle) + "%\n" + "Speed: " + str(_speed_km) + " km/s"
