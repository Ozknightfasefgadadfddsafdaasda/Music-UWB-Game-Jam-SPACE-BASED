@tool
extends "res://orbital_body.gd"
#need to draw sphere of influence
#in sphere of influence predict orbit based on your velocity
@export var kp := 40.0
@export var max_torque := 5000.0
var throttle = 0
@export var max_throttle = 100

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	self.inertia = 1
	apply_gravity()
	var ship_displacment = Input.get_vector("up","down","right","left")
	var global_front_dir := global_transform.x.rotated(-PI/2).normalized()
	var angle_error_to_goal : float = global_front_dir.normalized().angle_to(to_global(ship_displacment).normalized())
	var local_direction = Vector2.UP.rotated(rotation)
	
	debug_draw = to_global(local_direction * 10)
	
	if Input.get_axis("turn_left","turn_right"):
		self.apply_torque(Input.get_axis("turn_left","turn_right"))
	else:
		#self.apply_torque(calc_torque(angle_error_to_goal))
		pass
	self.apply_central_force(throttle*global_front_dir)

func calc_torque(error : float): #error in rads
	var kd := 2.0 * sqrt(kp)
	var accel := kp * error - kd * angular_velocity
	var torque := clampf(accel * inertia, -max_torque, max_torque)
	if(self.debug && false):
		print("line 31 player_ship: ","error: ", rad_to_deg(error), " w: ", angular_velocity, " torque: ", torque)
	return torque

func _process(_delta):
	if(debug):
		queue_redraw()
	if Engine.is_editor_hint():
		return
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
