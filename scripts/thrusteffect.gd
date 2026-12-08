extends Sprite2D

func _ready():
	GLOBAL.update_ship_info_display.connect(on_display_update)

func on_display_update(throttle : int, _speed_km : int):
	self.visible = throttle != 0
	self.scale.y = (throttle/100.0)
