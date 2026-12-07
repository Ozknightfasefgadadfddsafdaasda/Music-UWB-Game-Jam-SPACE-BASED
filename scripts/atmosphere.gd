extends Area2D


func _on_body_entered(body: Node2D) -> void:
	print("entered atmo")
	GLOBAL.atmo_state_changed.emit(true)


func _on_body_exited(body: Node2D) -> void:
	print("left atmo")
	GLOBAL.atmo_state_changed.emit(false)
