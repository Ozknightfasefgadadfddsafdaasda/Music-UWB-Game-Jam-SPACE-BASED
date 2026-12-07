extends Node2D

@export var anim_player: AnimationPlayer
@export var anim_name: String

func on_triggered_receiver(_pulse_length: float):
	anim_player.play(anim_name)
	print("trying to play animation")
