@tool
class_name OrbitalBody extends RigidBody2D

#region CONSTANTS
const DISTANCE_SCALAR := 100.0 #works like 1 pixel in godot = DISTANCE_SCALAR meters irl
const GRAV = 6.67430 * pow(10,-11)
const EARTH_MASS_KG : float = 5.9722 * pow(10,24)
const GRAV_LOC_PX : Vector2 = Vector2(0,0)
const GRAV_INFLUENCE = GRAV*EARTH_MASS_KG
const PLANET_RADIUS_PX = 9000.0
#endregion

#region DEBUG
var grav_effect : Vector2 = Vector2.ZERO #UNSET
var targetOrbit : float = 0 #UNSET
var debug_draw : Vector2 = Vector2.ZERO #UNSET

@export var debug : bool = false
#endregion

#region TOOL EXPORTS
@export_group("Orbital Stats")

@export_subgroup("Kilometers km")
@export var altitude_km: float:
	get: return px_to_km(altitude_px)

## sim_distance from planet in km
@export var sim_distance_km: float:
	get: return m_to_km(sim_distance_m)

## calulated orbital speed in km/s 
@export var sim_orbital_speed_km: float:
	get: return m_to_km(sim_orbital_speed_m)


@export_subgroup("Meters m")
@export var altitude_m: float:
	get: return px_to_m(altitude_px)

## distance from planet core in meters
@export var sim_distance_m: float:
	get: return px_to_m(distance_px)
	
## calulated orbital speed in km/s 
@export var sim_orbital_speed_m: float:
	get: return get_sim_orbital_speed_m(sim_distance_m)


@export_subgroup("Pixels px")
## vector from planet in pixels
@export var displacement_px: Vector2:
	get: return get_displacmentVec_px()
	
## distance from planet core in pixels
@export var distance_px: float:
	get: return displacement_px.length()

@export var altitude_px: float:
	get: return get_altitude_px()

## calulated orbital speed in px/s 
@export var sim_orbital_speed_px: float:
	get: return m_to_px(sim_orbital_speed_m)

@export var acc_grav_px : float:
	get: return sim_gravity_GN / self.mass

@export_subgroup("Forces Newtons N")
## calulated gravity effect in N
@export var sim_gravity_N: float:
	get: return sim_gravity_N_vec.length()

@export var sim_gravity_N_vec: Vector2:
	get: return calc_grav_N(get_displacmentVec_px())

@export_subgroup("Forces Godot Newtons (GN)")
## calulated gravity effect in GN
@export var sim_gravity_GN: float:
	get: return n_to_gn(sim_gravity_N_vec).length()

#endregion

#region MATH

func get_altitude_px() -> float:
	return get_displacmentVec_px().length() - PLANET_RADIUS_PX

func get_displacmentVec_px() -> Vector2:
	return GRAV_LOC_PX - position
	
func get_sim_orbital_speed_m(radius_m : float) -> float:
	return sqrt(GRAV_INFLUENCE / radius_m) if (radius_m > 0.0) else 0.0

func get_linear_speed_km() -> float:
	return px_to_km(self.linear_velocity.length())

func get_linear_speed_m() -> float:
	return px_to_m(self.linear_velocity.length())

static func m_to_km(value_m : float) -> float:
	return value_m / 1000.0

static func m_to_px(value_m : float) -> float:
	return value_m / DISTANCE_SCALAR

static func m_to_px_vec(value_m : Vector2):
	return value_m / DISTANCE_SCALAR

static func px_to_m_vec(value_px : Vector2):
	return value_px * DISTANCE_SCALAR

static func px_to_m(value_px : float) -> float:
	return value_px * DISTANCE_SCALAR

static func px_to_km(value_px : float) -> float:
	return m_to_km(px_to_m(value_px))

func calc_grav_N(_displacement_px : Vector2) -> Vector2:
	var grav_strength_N = GRAV_INFLUENCE * self.mass / pow(px_to_m(_displacement_px.length()), 2)
	var grav_effect_N = _displacement_px.normalized() * grav_strength_N
	return grav_effect_N

static func n_to_gn(value_N : Vector2) -> Vector2: #godot N are mass(kg) * px/s², while real life N are mass(kg) * m/s²
	return m_to_px_vec(value_N)

static func gn_to_n(value_gn : Vector2) -> Vector2:
	return px_to_m_vec(value_gn)
	
func calc_stable_tan_speed_m(orbit_rad_m : float) -> float:
	return get_sim_orbital_speed_m(orbit_rad_m)

func calc_distance_km(orbital_body : OrbitalBody) -> float:
	return px_to_km(calc_distance_px(orbital_body))

func calc_relative_speed_km(orbital_body : OrbitalBody) -> float:
	return px_to_km(calc_relative_speed_px(orbital_body))

func calc_relative_speed_px(orbital_body : OrbitalBody) -> float:
	return (self.linear_velocity - orbital_body.linear_velocity).length()

func calc_distance_px(orbital_body : OrbitalBody) -> float:
	return (self.global_position - orbital_body.global_position).length()

##pos is closing, neg is separating
func calc_closing_speed_km(orbital_body : OrbitalBody) -> float:
	var to_other_px := orbital_body.global_position - global_position
	var distance_to_other_px := to_other_px.length()
	if distance_to_other_px == 0.0:
		return 0.0
	var rel_velocity_px := linear_velocity - orbital_body.linear_velocity
	return px_to_km(rel_velocity_px.dot(to_other_px / distance_to_other_px))

#endregion

#region GAME LOGIC
func _ready() -> void:
	self.inertia = 1
	set_velocity_to_stable()

func _physics_process(_delta: float) -> void:
	apply_gravity()

func _process(_delta):
	if Engine.is_editor_hint():
		return
	if(debug):
		queue_redraw()
		
func apply_gravity():
	#godot assumes its mass(kg) * px/s² going into apply_central_force
	self.apply_central_force(n_to_gn(calc_grav_N(get_displacmentVec_px())))

func set_velocity_to_stable():
	var current_orbit_radius_px : float = get_displacmentVec_px().length()
	var tangential_speed_m : float = calc_stable_tan_speed_m(px_to_m(current_orbit_radius_px))
	var tangential_vec_px = (displacement_px.normalized().rotated(PI/2))*m_to_px(tangential_speed_m)
	self.set_linear_velocity(tangential_vec_px) #sets in px/sec

func _draw():
	draw_set_transform_matrix(self.global_transform.affine_inverse())
	if(debug):
		var forward := global_transform.x.rotated(-PI/2).normalized()
		draw_line(global_position, global_position + forward * 60.0, Color.GREEN, 2.0)
		draw_line(global_position, global_position + debug_draw, Color.BLUE, 2.0)
		draw_line(global_position, global_position + self.get_linear_velocity(), Color.YELLOW, 2.0)
		draw_circle(Vector2.ZERO, targetOrbit, Color.ORANGE, false, 2.0)
		draw_circle(Vector2.ZERO, distance_px, Color.CRIMSON, false, 2.0)
#endregion
