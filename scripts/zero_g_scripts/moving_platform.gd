extends Node2D

@export var path: Path2D
@export var speed: float
@export var platform_size: Vector2

@onready var platform_sprite: NinePatchRect = %PlatformSprite
@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D

var path_follower: PathFollow2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	path_follower = PathFollow2D.new()
	path_follower.rotates = false
	
	path.add_child(path_follower)
	self.reparent.call_deferred(path_follower)
	
	
	platform_sprite.size = platform_size
	collision_shape_2d.shape.size = platform_size


func _physics_process(delta: float) -> void:
	path_follower.progress += speed * delta
