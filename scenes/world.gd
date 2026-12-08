extends Node2D

func _ready() -> void:
	GLOBAL.hide_world.connect(_on_hide_world)

func _on_hide_world(to : bool):
	self.visible = not to
