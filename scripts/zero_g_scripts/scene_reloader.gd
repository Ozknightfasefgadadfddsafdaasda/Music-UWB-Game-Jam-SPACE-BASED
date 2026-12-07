extends Node2D

const room_temp: PackedScene = preload("res://scenes/zero_g_scenes/zero_g_room_template.tscn")

@onready var reload_timer: Timer = %ReloadTimer

var last_scene_for_reload: GLOBAL.ZERO_G_SCENE = GLOBAL.ZERO_G_SCENE.TEMP

func _ready() -> void:
	GLOBAL.zero_g_load_scene.connect(load_scene)
	GLOBAL.zero_g_reload_current_scene.connect(reload_current_scene)
	GLOBAL.zero_g_unload_current_scene.connect(unload_current_scene)
	GLOBAL.zero_g_reload_current_scene_delayed.connect(start_reload_delay)
	
	load_scene(GLOBAL.ZERO_G_SCENE.TEMP)#DEBUG!!
	print("hello this is zero g debug it currently force loads temp scene i hope thats okay!!")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_reload_scene"):
		reload_current_scene()

func load_packed_scene(scene: PackedScene):
	unload_current_scene()
	self.add_child(scene.instantiate())
	GLOBAL.in_zero_g_game = true

func load_scene(scene: GLOBAL.ZERO_G_SCENE):
	match scene:
		GLOBAL.ZERO_G_SCENE.TEMP:
			load_packed_scene(room_temp)
		_:
			printerr("zero g scene reloader: failed to load scene from enum")

func start_reload_delay(delay_time: float):
	reload_timer.wait_time = delay_time
	reload_timer.start()

func reload_current_scene():
	load_scene(last_scene_for_reload)

func unload_current_scene():
	for child in get_children():
		if child.name != "ReloadTimer":
			child.queue_free()
	GLOBAL.in_zero_g_game = false
	
