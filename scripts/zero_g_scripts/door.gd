extends Node2D
 
const door_closed_texture: Texture2D = preload("res://assets/zero_g_sprites/door_closed.png")
const door_opened_texture: Texture2D = preload("res://assets/zero_g_sprites/door_opened.png")
var door_sprite_shows_opened: bool = false

@onready var door_collider: CollisionShape2D = %DoorCollider
@onready var door_sprite: Sprite2D = %DoorSprite
@onready var open_timer: Timer = %OpenTimer


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if door_sprite_shows_opened and open_timer.is_stopped():
		door_sprite_shows_opened = false
		door_sprite.texture = door_closed_texture
		
		door_collider.set_deferred("disabled", false)

func on_triggered_receiver(pulse_length: float):
	
	open_timer.wait_time = pulse_length
	open_timer.start()
	door_sprite_shows_opened = true
	door_sprite.texture = door_opened_texture
	
	door_collider.set_deferred("disabled", true)
