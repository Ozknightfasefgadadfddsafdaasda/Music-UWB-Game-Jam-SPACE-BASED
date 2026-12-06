extends Label

func _ready() -> void:
	GLOBAL.update_ship_info_display.connect(epic_func)

func epic_func(_throttle : int, _speed_km : int) -> void:
	self.text = str(_speed_km) + "km/s"
