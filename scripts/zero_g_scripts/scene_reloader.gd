extends Node2D

const room_temp: PackedScene = preload("res://scenes/zero_g_scenes/zero_g_room_template.tscn")

func _ready() -> void:
	self.add_child(room_temp.instantiate())

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_reload_scene"):
		load_packed_scene(room_temp)

func load_packed_scene(scene: PackedScene):
	unload_current_scene()
	self.add_child(scene.instantiate())
	
func unload_current_scene():
	for child in get_children():
		child.queue_free()
	
