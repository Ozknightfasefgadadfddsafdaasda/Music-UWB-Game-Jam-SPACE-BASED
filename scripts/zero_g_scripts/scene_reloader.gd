extends Node2D

const room_temp: PackedScene = preload("res://scenes/zero_g_scenes/levels/zero_g_room_template.tscn")
const room_1: PackedScene = preload("res://scenes/zero_g_scenes/levels/zero_g_room_1.tscn")
const room_final: PackedScene = preload("res://scenes/zero_g_scenes/levels/zero_g_room_final.tscn")

@onready var reload_timer: Timer = %ReloadTimer
@onready var intro_timer: Timer = %IntroTimer
@onready var intro_sprite: Sprite2D = %IntroSprite

@export var starting_scene_index: int = 1
@export var debug_instaload_scene: bool = false

var scene_index: int = -1

const NORMAL_ROOM_COUNT: int = 1

var already_first_loaded: Dictionary = {}

func _ready() -> void:
	GLOBAL.zero_g_load_next_ordered_scene.connect(load_next_ordered_scene)
	GLOBAL.zero_g_reload_current_scene.connect(reload_current_scene)
	GLOBAL.zero_g_unload_current_scene.connect(unload_current_scene)
	GLOBAL.zero_g_reload_current_scene_delayed.connect(start_reload_delay)
	GLOBAL.zero_g_load_final_scene.connect(load_final_scene)
	GLOBAL.zero_g_level_finished.connect(finish_receiver)
	
	scene_index = starting_scene_index - 1
	if debug_instaload_scene:
		load_next_ordered_scene()#DEBUG!!
		print("hello this is zero g debug it currently force loads a hardcoded scene i hope thats okay!!")

func _process(_delta: float) -> void:
	if GLOBAL.in_zero_g_game and Input.is_action_just_pressed("debug_reload_scene"):
		reload_current_scene()

func load_packed_scene(scene: PackedScene):
	unload_current_scene()
	self.add_child(scene.instantiate())
	GLOBAL.in_zero_g_game = true

func load_next_ordered_scene():
	scene_index += 1
	load_scene()

func load_final_scene():
	scene_index = 100
	load_scene()

func load_scene():
	if not already_first_loaded.has(scene_index):
		already_first_loaded[scene_index] = "meow"
		intro_timer.start()
		intro_sprite.visible = true
	
	match scene_index:
		0:
			load_packed_scene(room_temp)
		1:
			load_packed_scene(room_1)
		100:
			load_packed_scene(room_final)
		_:
			printerr("zero g scene reloader: failed to load scene of index: ", scene_index)
			load_packed_scene(room_1)

func intro_timer_over():
	intro_sprite.visible = false

func start_reload_delay(delay_time: float):
	reload_timer.wait_time = delay_time
	reload_timer.start()

func reload_current_scene():
	load_scene()

func unload_current_scene():
	for child in get_children():
		if child.name != "ReloadTimer" and child.name != "IntroTimer" and child.name != "IntroSprite":
			child.queue_free()
	GLOBAL.in_zero_g_game = false
	
func finish_receiver(is_final_win: bool):
	if is_final_win:
		get_tree().change_scene_to_file("res://scenes/end_screen_win.tscn")
