extends RigidBody2D


const SPEED = 1.0
const GRAV = 10
var tangential_vec : Vector2 = Vector2.ZERO
var grav_effect : Vector2 = Vector2.ZERO
var targetOrbit : float = 0
var gravLoc : Vector2 = Vector2(0,0)
var displacment : Vector2 = (gravLoc-self.position)
var distance : float = displacment.length()
	
func _ready() -> void:
	self.set_linear_velocity(Vector2(0,10))
	self.targetOrbit = (Vector2(0,0)-self.position).length()
	#Engine.time_scale = 60
	#Engine.physics_ticks_per_second = 60 * Engine.time_scale
	
func _physics_process(delta: float) -> void:
	gravLoc = Vector2(0,0)
	displacment  = (gravLoc-self.position)
	distance = displacment.length()
	
	grav_effect = displacment.normalized() * GRAV
	var tangential_speed : float = sqrt(GRAV*targetOrbit)
	tangential_vec = displacment.normalized().rotated(PI/2)*tangential_speed
	#self.set_linear_velocity(grav_effect + tangential_vec)
	self.set_linear_velocity(tangential_vec)
	print("LINEAR VEL:")
	print(self.linear_velocity)
	print("DISTANCE:")
	print(distance)
	#self.up_direction
	
func _process(delta):
	# Update force data here
	queue_redraw() # Forces a call to _draw()

func _draw():
	draw_line(Vector2.ZERO, grav_effect, Color.BLUE, 2.0)   
	draw_line(Vector2.ZERO, tangential_vec, Color.GREEN, 2.0)   
	draw_line(Vector2.ZERO, self.get_linear_velocity(), Color.YELLOW, 2.0)   
	draw_circle(displacment, targetOrbit, Color.ORANGE, false, 2.0)
	draw_circle(displacment, distance, Color.CRIMSON, false, 2.0)
