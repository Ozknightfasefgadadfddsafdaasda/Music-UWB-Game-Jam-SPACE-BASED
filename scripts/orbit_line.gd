class_name OrbitalLine extends Line2D
@export var orbital_body : OrbitalBody
const STEPS_PER_ORBIT := 720
const MAX_STEPS := 2000
const TIME_INTERVAL_S := 0.01 #0.05
var time_elapsed_s := 0.0

func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO
	#makes sure points are global incase i instantiate this anywhere
	GLOBAL.cam_zoom_changed.connect(_on_cam_zoom_changed)
	self._on_cam_zoom_changed(1)

func _init(body : OrbitalBody):
	self.orbital_body = body

func _on_cam_zoom_changed(to : float):
	self.width = 1/to * 3

func calc_orbit_px() -> PackedVector2Array:
	var out := PackedVector2Array()
	if(not orbital_body):
		return out
	var center_px := OrbitalBody.GRAV_LOC_PX
	var sim_pos_px := orbital_body.global_position
	var sim_vel_px := orbital_body.linear_velocity

	#get a dt from period from radius to get stepsize
	var radius_m := OrbitalBody.px_to_m((sim_pos_px - center_px).length())
	var orbital_period_s := TAU * sqrt(pow(radius_m, 3) / OrbitalBody.GRAV_INFLUENCE)
	var dt_s := orbital_period_s / STEPS_PER_ORBIT

	var theta_prev := (sim_pos_px - center_px).angle()
	var total_angle := 0.0
	var steps := 0
	out.append(sim_pos_px)
	while total_angle < TAU and steps < MAX_STEPS: #max steps incase we aren't in circular orbit
		var sim_acc_px := OrbitalBody.n_to_gn(orbital_body.calc_grav_N(center_px - sim_pos_px)) / orbital_body.mass
		sim_vel_px += sim_acc_px * dt_s
		sim_pos_px += sim_vel_px * dt_s
		#print((OrbitalBody.GRAV_LOC_PX-sim_pos_px).length()-OrbitalBody.PLANET_RADIUS_PX)
		if((OrbitalBody.GRAV_LOC_PX -sim_pos_px).length()-OrbitalBody.PLANET_RADIUS_PX < 10):
			return out
		var theta := (sim_pos_px - center_px).angle()
		total_angle += angle_difference(theta_prev, theta)
		theta_prev = theta
		out.append(sim_pos_px)
		steps += 1
	return out

func _process(delta: float) -> void:
	if not orbital_body:
		self.queue_free()
	time_elapsed_s += delta
	if time_elapsed_s >= TIME_INTERVAL_S:
		time_elapsed_s = 0.0
		points = calc_orbit_px()

func body_leaves_orbit(body: OrbitalBody) -> bool:
	return (sqrt(2.0) * body.get_sim_orbital_speed_m(OrbitalBody.px_to_m(body.get_displacmentVec_px().length()))) < body.get_linear_speed_m()
