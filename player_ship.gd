extends "res://orbital_body.gd"

func _physics_process(_delta: float) -> void:
	var ship_displacment = Input.get_vector("left","right","up","down") * 100
	print(ship_displacment)
	self.apply_central_force(calc_grav() + ship_displacment)
