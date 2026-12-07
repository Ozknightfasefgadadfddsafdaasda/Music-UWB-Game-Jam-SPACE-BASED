@tool
extends OrbitalBody
#need to draw sphere of influence
#in sphere of influence predict orbit based on your velocity
@export var kp := 40.0
@export var max_torque := 5000.0
var throttle = 0
@export var max_throttle = 100
var goal_dir : GLOBAL.SHIP_GOAL_DIR = GLOBAL.SHIP_GOAL_DIR.PRO
var goal_status : bool = false
const MAX_SHIP_THRUST_GN_EASY = 100
const MAX_SHIP_THRUST_GN_HARD = 12
var thrust_gn = MAX_SHIP_THRUST_GN_HARD

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	super._physics_process(_delta)
	var global_front_dir := global_transform.x.rotated(-PI/2).normalized()
	
	var local_direction = Vector2.UP.rotated(rotation)
	#debug_draw = local_direction * 10
	
	if Input.get_axis("turn_left","turn_right"):
		self.apply_torque(Input.get_axis("turn_left","turn_right"))

	if goal_status:
		self.apply_torque(calc_torque(calc_angle_error(goal_dir, local_direction, displacement_px.normalized()))) #angle_error_to_goal
	
	var thrust_throttled_gn = (throttle/100.0)*thrust_gn
	GLOBAL.thrust_total_kmss += px_to_km(thrust_throttled_gn)/self.mass
	self.apply_central_force(thrust_throttled_gn*global_front_dir)
	#print(OrbitalBody.gn_to_n(throttle*global_front_dir).length())

func calc_angle_error(new_goal_dir : GLOBAL.SHIP_GOAL_DIR, global_front_dir, dir_toward_planet):
	
	#var ship_displacment = Input.get_vector("up","down","right","left")
	var global_goal_dir = Vector2.ZERO
	match new_goal_dir:
		GLOBAL.SHIP_GOAL_DIR.PRO:
			global_goal_dir = self.linear_velocity.normalized()
		GLOBAL.SHIP_GOAL_DIR.RET:
			global_goal_dir = -self.linear_velocity.normalized()
		GLOBAL.SHIP_GOAL_DIR.RAD_IN:
			global_goal_dir = dir_toward_planet
		GLOBAL.SHIP_GOAL_DIR.RAD_OUT:
			global_goal_dir = dir_toward_planet.rotated(PI)
		_:
			print("unknown goal dir")
	#debug_draw = global_goal_dir * 10
	debug_draw = global_front_dir
	var angle_error_to_goal : float = global_front_dir.normalized().angle_to(global_goal_dir.normalized())
	#print("global_goal_dir: ",global_goal_dir," global_front_dir: ", global_front_dir, "angle_error_to_goal: ", rad_to_deg(angle_error_to_goal))
	return angle_error_to_goal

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
	GLOBAL.update_ship_info_display.emit(throttle, self.get_linear_speed_km())

func _ready() -> void:
	super._ready()
	GLOBAL.player_ship = self
	GLOBAL.new_ship_dir.connect(_on_ship_dir_target_change)
	GLOBAL.sas_toggle.connect(_on_sas_toggle)
	self.find_child("ShipUI").setup_main_ship()
	
	GLOBAL.change_ship_difficulty.connect(_on_diffiuclty_change)
	GLOBAL.lock_ship_rotation.connect(_on_lock_ship_rotation)

func _on_lock_ship_rotation(to :bool):
	self.lock_rotation = to

func _on_diffiuclty_change(to : bool):
	if(to):
		thrust_gn = MAX_SHIP_THRUST_GN_HARD
	else:
		thrust_gn = MAX_SHIP_THRUST_GN_EASY

func _on_ship_dir_target_change(new_dir : GLOBAL.SHIP_GOAL_DIR) -> void:
	goal_dir = new_dir

func _on_sas_toggle(new_state : bool):
	goal_status = new_state

func change_throttle(delta):
	self.throttle = clamp(self.throttle + delta, 0, 100)
