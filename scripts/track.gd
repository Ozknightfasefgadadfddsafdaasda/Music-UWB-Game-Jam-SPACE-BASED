extends Node2D

var track = preload("res://scenes/line_2d_track.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in $Track.get_children():
		var created = track.instantiate()
		created.shipTarget = child
		created.default_color = Color(randf(), randf(), randf())
		$Line.add_child(created)
