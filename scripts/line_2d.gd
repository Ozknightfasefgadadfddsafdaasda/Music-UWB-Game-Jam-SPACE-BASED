extends Line2D

@export var shipTarget : Node2D

func _process(_delta: float) -> void:
	self.add_point(shipTarget.global_position)
