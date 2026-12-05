extends Node
const DISTANCE_SCALAR = 10000
const GRAV = 100 #100
const GRAVLOC : Vector2 = Vector2(0,0)
func _unhandled_input(event: InputEvent) -> void:
	get_tree().change_scene_to_file("res://pause_menu.tscn")
