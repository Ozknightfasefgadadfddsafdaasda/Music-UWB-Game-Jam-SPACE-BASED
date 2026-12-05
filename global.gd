extends Node

func _unhandled_input(event: InputEvent) -> void:
	get_tree().change_scene_to_file("res://pause_menu.tscn")