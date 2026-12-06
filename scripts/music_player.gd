extends Node

func _ready():
	GLOBAL.play_soundtrack.connect(_on_soundtrack_start)
	
func _on_soundtrack_start():
	%Soundtrack1.play()
