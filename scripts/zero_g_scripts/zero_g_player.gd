extends CharacterBody2D

@export var min_velo: float
@export var pushoff_velo: float
@export var slowdown_friction: float

@onready var player_sprite_2d: Sprite2D = %PlayerSprite2D

@onready var grabbable_detector: Area2D = %GrabbableDetector
@onready var hazard_detector: Area2D = %HazardDetector
@onready var stuck_detector: Area2D = %StuckDetector

@onready var interaction_collider: CollisionShape2D = %InteractionCollider
@onready var interaction_timer: Timer = %InteractionTimer

@onready var last_player_collision_debug: Sprite2D = %LastPlayerCollisionDebug

@onready var grab_phys_layer_mask: int = 1 << 5 # layer 6 "zero_g_grabbable"


func _physics_process(delta: float) -> void:
	
	var mouse_direction: Vector2 = get_local_mouse_position().normalized()
	
	player_sprite_2d.look_at(get_global_mouse_position())
	#player_sprite_2d.rotate(PI/2)
	
	
	var can_grab_wall: bool = false
	
	last_player_collision_debug.position = Vector2.ZERO
	
	for i in get_slide_collision_count():
		var collision: = get_slide_collision(i)
		var rid: = collision.get_collider_rid()
		var phys_layers: = PhysicsServer2D.body_get_collision_layer(rid)
		if phys_layers & grab_phys_layer_mask:
			last_player_collision_debug.global_position = collision.get_position()
			can_grab_wall = true
	
	var can_grab: bool = grabbable_detector.has_overlapping_areas() or grabbable_detector.has_overlapping_bodies() or can_grab_wall
	
	var overlapping_hazard: bool = hazard_detector.has_overlapping_areas() or hazard_detector.has_overlapping_bodies()
	
	var is_stuck_in_wall: bool = stuck_detector.has_overlapping_bodies()
	
	
	if overlapping_hazard:
		ded_but_wait_a_bit_lol(1)#print("zero g debug: ded")
	if is_stuck_in_wall:
		ded_but_wait_a_bit_lol(0.2)#print("zero g debug: stuck in wall detected!!")
	
	if Input.is_action_just_pressed("zero_g_interact"):
		interaction_timer.start()
		interaction_collider.set_deferred("disabled", false)
	if not interaction_collider.disabled and interaction_timer.is_stopped():
		interaction_collider.set_deferred("disabled", true)
		
	
	if Input.is_action_pressed("zero_g_grab") and can_grab:
		velocity = Vector2.ZERO
		
	elif Input.is_action_just_released("zero_g_grab") and can_grab:
		velocity = mouse_direction * pushoff_velo
	
	move_and_slide()
	
	if is_on_wall():
		velocity = velocity.slide(get_wall_normal())
	
	if not velocity.is_zero_approx():
		velocity = velocity.normalized() * maxf(min_velo, velocity.length())
	
	if velocity.length() > min_velo:
		velocity = velocity.move_toward(velocity.normalized() * min_velo, slowdown_friction * delta)


func ded_but_wait_a_bit_lol(delay_time: float):
	GLOBAL.zero_g_reload_current_scene_delayed.emit(delay_time)
	queue_free()
