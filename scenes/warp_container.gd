extends HBoxContainer

func _ready() -> void:
	GLOBAL.warp_mult_changed.connect(_on_time_mult_changed)

func _on_time_mult_changed(to : int):
	for i in range(0,self.get_child_count(false)):
		self.get_child(i).modulate.a = 1 if to > i else 0
	print(to)
