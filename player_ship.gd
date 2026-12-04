extends "res://orbital_body.gd"

@export var kp := 40.0
@export var max_torque := 5000.0
@export var throttle = 0
@export var max_throttle = 100

func _physics_process(_delta: float) -> void:
	var ship_displacment = Input.get_vector("up","down","right","left")
	#self.apply_torque(Vector2(0,-1).angle_to(self.displacment.normalized()) * 50)
	#Vector2(-1,0) front
	var front := global_transform.x.rotated(-PI/2).normalized()
	var distance_to_goal : float = front.normalized().angle_to(to_global(ship_displacment).normalized())
	#print(rad_to_deg(goal_rotate))
	var local_direction = Vector2.UP.rotated(rotation)
	#var global_direction = to_global(local_direction) - to_global(Vector2.ZERO)
	var global_direction := front
	debug_draw = to_global(Vector2(0,-1) * 100)
	#print(rad_to_deg(Vector2(-1,0).angle_to(self.displacment.normalized())))
	self.inertia = 1#0.001
	if Input.get_axis("turn_left","turn_right"):
		self.apply_torque(Input.get_axis("turn_left","turn_right"))
	else:
		#self.apply_torque(calc_torque(distance_to_goal))
		pass
	self.apply_central_force(calc_grav() + (throttle*front)) #global_direction * ship_displacment * 100


func calc_torque(distance_to_goal : float):
	var error := distance_to_goal
	var kd := 2.0 * sqrt(kp)
	var accel := kp * error - kd * angular_velocity
	var torque := clampf(accel * inertia, -max_torque, max_torque)
	print("error: ", rad_to_deg(error), " w: ", angular_velocity, " torque: ", torque)
	return torque

func _process(_delta):
	if(debug):
		queue_redraw()
	if Input.is_action_pressed("throttle_up"):
		change_throttle(1)
	if Input.is_action_pressed("throttle_down"):
		change_throttle(-1)
	if Input.is_action_pressed("throttle_full"):
		change_throttle(100)
	if Input.is_action_pressed("throttle_zero"):
		change_throttle(-100)

func change_throttle(delta):
	self.throttle = clamp(self.throttle + delta, 0, 100)
