@tool
class_name OrbitalBody extends RigidBody2D

#works like 1 pixel in godot = DISTANC_SCALAR meters irl
const DISTANCE_SCALAR = 10000.0
const GRAV = 6.67430 * pow(10,-11)
const EARTHMASS = 5.9722 * pow(10,24)
const GRAVLOC : Vector2 = Vector2(0,0)
const GRAVINFLUENCE = GRAV*EARTHMASS

var grav_effect : Vector2 = Vector2.ZERO
var targetOrbit : float = 0
var debug_draw : Vector2 = Vector2.ZERO

@export var debug : bool = false

@export_group("ORBITAL STATS")
@export var displacment : Vector2 = (GRAVLOC-self.position):
	set(new_displacment):
		displacment = (GRAVLOC-self.position)
		
@export var distance : float = displacment.length():
	set(new_distance):
		distance = displacment.length()
		
@export var sim_distance : float = distance*DISTANCE_SCALAR:
	set(new_sim_distance):
		sim_distance = distance*DISTANCE_SCALAR

@export var sim_orbital_speed : float = distance*DISTANCE_SCALAR:
	set(new_sim_distance):
		sim_distance = distance*DISTANCE_SCALAR

	
func _ready() -> void:
	self.targetOrbit = (GRAVLOC-self.position).length()
	#var tangential_speed : float = sqrt((GRAV*(1.0 / pow(distance/DISTANCE_SCALAR, 2)))*(targetOrbit))
	var tangential_speed : float = sqrt((GRAVINFLUENCE)/(targetOrbit))
	var tangential_vec = displacment.normalized().rotated(PI/2)*tangential_speed
	self.set_linear_velocity(tangential_vec)
	
func _physics_process(_delta: float) -> void:
	self.inertia = 1
	self.apply_central_force(calc_grav())

func calc_grav():
	displacment  = (GRAVLOC-self.position)
	distance = displacment.length()
	var falloff = 1.0 / pow(distance*DISTANCE_SCALAR, 2)
	grav_effect = displacment.normalized() * GRAV * falloff
	return grav_effect

func _process(_delta):
	if Engine.is_editor_hint():
		pass
	if(debug):
		queue_redraw()

func _draw():
	draw_set_transform_matrix(self.global_transform.affine_inverse())
	if(debug):
		var forward := global_transform.x.rotated(-PI/2).normalized()
		draw_line(global_position, global_position + forward * 60.0, Color.GREEN, 2.0)
		draw_line(global_position, global_position + debug_draw, Color.BLUE, 2.0)
		draw_line(global_position, global_position + self.get_linear_velocity(), Color.YELLOW, 2.0)
		draw_circle(Vector2.ZERO, targetOrbit, Color.ORANGE, false, 2.0)
		draw_circle(Vector2.ZERO, distance, Color.CRIMSON, false, 2.0)
