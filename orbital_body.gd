class_name OrbitalBody extends RigidBody2D

const DISTANCE_SCALAR = 10000
const GRAV = 100
var grav_effect : Vector2 = Vector2.ZERO
var targetOrbit : float = 0
var debug_draw : Vector2 = Vector2.ZERO

var gravLoc : Vector2 = Vector2(0,0)
var displacment : Vector2 = (gravLoc-self.position)
var distance : float = displacment.length()
@export var debug : bool = false
	
func _ready() -> void:
	self.targetOrbit = (gravLoc-self.position).length()
	var tangential_speed : float = sqrt((GRAV*(1.0 / pow(distance/DISTANCE_SCALAR, 2)))*(targetOrbit))
	var tangential_vec = displacment.normalized().rotated(PI/2)*tangential_speed
	self.set_linear_velocity(tangential_vec)
	
func _physics_process(_delta: float) -> void:
	self.inertia = 0.001
	self.apply_central_force(calc_grav())

func calc_grav():
	gravLoc = Vector2(0,0)
	displacment  = (gravLoc-self.position)
	distance = displacment.length()
	var falloff = 1.0 / pow(distance/DISTANCE_SCALAR, 2)
	grav_effect = displacment.normalized() * GRAV * falloff
	return grav_effect

func _process(_delta):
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
