extends RigidBody2D


const SPEED = 1.0
const GRAV = 100
var tangential_vec : Vector2 = Vector2.ZERO
var grav_effect : Vector2 = Vector2.ZERO
var targetOrbit : float = 0
var gravLoc : Vector2 = Vector2(0,0)
var displacment : Vector2 = (gravLoc-self.position)
var distance : float = displacment.length()
	
func _ready() -> void:
	self.targetOrbit = (gravLoc-self.position).length()
	var tangential_speed : float = sqrt((GRAV*(1.0 / pow(distance/10000, 2)))*(targetOrbit))
	tangential_vec = displacment.normalized().rotated(PI/2)*tangential_speed
	self.set_linear_velocity(tangential_vec)
	
func _physics_process(delta: float) -> void:
	gravLoc = Vector2(0,0)
	displacment  = (gravLoc-self.position)
	distance = displacment.length()
	var falloff = 1.0 / pow(distance/10000, 2)
	grav_effect = displacment.normalized() * GRAV * falloff
	self.apply_central_force(grav_effect)
	
func _process(delta):
	queue_redraw()

func _draw():
	draw_line(Vector2.ZERO, grav_effect, Color.BLUE, 2.0)   
	draw_line(Vector2.ZERO, tangential_vec, Color.GREEN, 2.0)   
	draw_line(Vector2.ZERO, self.get_linear_velocity(), Color.YELLOW, 2.0)   
	draw_circle(to_local(Vector2.ZERO), targetOrbit, Color.ORANGE, false, 2.0)
	draw_circle(to_local(Vector2.ZERO), distance, Color.CRIMSON, false, 2.0)
