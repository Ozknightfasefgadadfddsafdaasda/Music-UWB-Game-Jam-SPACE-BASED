class_name OrbitalObjectUI extends Area2D
var is_mouse_inside = false
var ui_enabled = true
@onready var border = $BorderUI
@onready var info = $InfoUI

func _process(_delta):
	if ui_enabled:
		border.visible = is_mouse_inside
		info.visible = is_mouse_inside
		
func _on_mouse_entered() -> void:
	is_mouse_inside = true

func _on_mouse_exited() -> void:
	is_mouse_inside = false
