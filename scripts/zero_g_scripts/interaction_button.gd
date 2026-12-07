extends Node2D

@onready var interaction_area: Area2D = %InteractionArea
@onready var button_cooldown: Timer = %ButtonCooldown
@onready var button_sprite: Sprite2D = %ButtonSprite

@export var button_cooldown_time: float
@export var pulse_length_out: float

signal triggered(pulse_length: float)

const button_texture: Texture2D = preload("res://assets/zero_g_sprites/button.png")
const button_pressed_texture: Texture2D = preload("res://assets/zero_g_sprites/button_pressed.png")
var button_sprite_shows_pressed: bool = false

func _ready() -> void:
	button_cooldown.wait_time = button_cooldown_time

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if interaction_area.has_overlapping_areas() and button_cooldown.is_stopped():
		button_cooldown.start()
		button_sprite_shows_pressed = true
		button_sprite.texture = button_pressed_texture
		
		triggered.emit(pulse_length_out)
	
	if button_sprite_shows_pressed and button_cooldown.is_stopped():
		button_sprite_shows_pressed = false
		button_sprite.texture = button_texture
