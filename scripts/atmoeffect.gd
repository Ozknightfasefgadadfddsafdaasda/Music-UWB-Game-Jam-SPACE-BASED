extends Node2D

var inside_atmo : bool = false
@onready var player_ship: OrbitalBody = $".."

func _ready():
	GLOBAL.atmo_state_changed.connect(_atmo_changed)

func _atmo_changed(inside : bool):
	self.visible = inside
	inside_atmo = inside

func _process(_delta):
	self.rotation = player_ship.rotation - player_ship.linear_velocity.angle()
