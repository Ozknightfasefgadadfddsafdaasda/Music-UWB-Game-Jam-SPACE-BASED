extends CharacterBody2D

@export var min_velo: float
@export var pushoff_velo: float
@export var slowdown_friction: float

@onready var player_sprite_2d: Sprite2D = %PlayerSprite2D

@onready var grabbable_detector: Area2D = %GrabbableDetector
@onready var hazard_detector: Area2D = %HazardDetector#not implemented yet


func _physics_process(delta: float) -> void:
	
	var mouse_direction: Vector2 = get_local_mouse_position().normalized()
	
	player_sprite_2d.look_at(get_global_mouse_position())
	player_sprite_2d.rotate(PI/2)
	
	var can_grab: bool = grabbable_detector.has_overlapping_areas() or grabbable_detector.has_overlapping_bodies()
	
	print("zero_g debug - can_grab: ", can_grab, "  is_on_wall(): ", is_on_wall())
	
	if Input.is_action_just_pressed("zero_g_grab") and can_grab:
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
