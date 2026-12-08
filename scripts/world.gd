extends Node2D

func _ready() -> void:
	GLOBAL.hide_world.connect(_on_hide_world)
	GLOBAL.pause_world.connect(_on_pause_world)

func _on_hide_world(to : bool):
	self.visible = not to

func _on_pause_world(to: bool):
	if to:
		self.process_mode = self.PROCESS_MODE_DISABLED
	else:
		self.process_mode = self.PROCESS_MODE_PAUSABLE
