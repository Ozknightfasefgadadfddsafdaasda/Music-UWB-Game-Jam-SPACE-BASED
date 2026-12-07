extends Node2D

@onready var spark_timer: Timer = %SparkTimer
@onready var spark_sprite: Sprite2D = %SparkSprite

@export var time_to_follow: float

signal triggered(pulse_length: float)

var following_wire: bool = false
var pulse_length_holder: float = 0

func _ready() -> void:
	spark_timer.wait_time = time_to_follow
	spark_sprite.visible = false

func _process(_delta: float) -> void:
	self.progress_ratio = 1 - (spark_timer.time_left / spark_timer.wait_time)
	if following_wire and spark_timer.is_stopped():
		following_wire = false
		self.progress_ratio = 1
		triggered.emit(pulse_length_holder)
		spark_sprite.visible = false

func on_triggered_receiver(pulse_length: float):
	pulse_length_holder = pulse_length
	spark_timer.start()
	following_wire = true
	self.progress_ratio = 0
	spark_sprite.visible = true
