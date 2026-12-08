extends Node
signal show_pause_menu(status: bool)
var showing_pause = false



#Array for the Log
var RadioIntro = [
	"Temis GET UP!!",
	"It seems that the starx sattelites (No correlation) are beginning to create the problem we feared most",
	"KESSLER SYNDROME!",
	"Your sector is about to be hit by a group of floating debris that launched 30 years ago",
	"Our space stations cannot evacuate themselves fast enough",
	"...And you're the only ship in the sector",
	"Retrieve the others from the space stations",
	"Go to your cockpit. Dock with the stations.",
	"And get as many survivors out of there as you can!"
]
var RadioMidGame = [
	"It seems that many sectors have had the same problems with sattelites exploding",
	"You can see far out in the distance all the sattelites coming down like stars",
	"We thought this could've happened but we thought we had a few years before Full Kessler",
	"Something sped up this process. We don't know the cause but we are trying to figure it out",
	"Get as many as you can on your ship than deploy the launch module",
	"Your ship wont survive reentry without detatching the boosters",
	"We'll keep you posted, go do your job",
]
var RadioEndGame = [
	"Temis To Mission Control: My Launch Module Computer is damaged.",
	"...",
	"Someone has to stay on the main docking module and manually detatch it",
	"Mission Control to Temis: Goodbye Temis, you did well",
	"Temis out...",
	"*Static*"
]

enum SHIP_GOAL_DIR { PRO, RET, RAD_IN, RAD_OUT }
@warning_ignore("unused_signal")
signal new_ship_dir(new_dir : SHIP_GOAL_DIR)
@warning_ignore("unused_signal")
signal sas_toggle(state : bool)
@warning_ignore("unused_signal")
signal update_ship_info_display(throttle : int, speed_km : int)
@warning_ignore("unused_signal")
signal change_ship_difficulty(is_hard_mode : bool)

var player_ship : OrbitalBody#set from the player on ready
var trackedObjects : Dictionary[TrackedObject, int]
signal untrackAll()
const DOCK_DISTANCE_MAX_PX = 600
const DOCK_REL_SPEED_MAX_PX = 100
signal docking_display(msg : String, clr : Color, fadeout_time : float)
var dock_count = 0
const DOCK_GOOD_COLOR = Color.SPRING_GREEN
const DOCK_BAD_COLOR = Color.ORANGE_RED

var radio_msg : RichTextLabel

signal play_soundtrack()
signal change_timer_text(newtext : String)
var total_timer: Timer
var song_start_timer: Timer
var line_timer: Timer
const TOTAL_TIME = 8*60
const SONG_TIME = 3*60
var time_mult = 0
signal warp_mult_changed(to : int)
signal lock_ship_rotation(to : bool)

var space_pause : bool = false
var settings_tab_visible : bool = false
signal toggle_setting_visibility(to : bool)
@warning_ignore("unused_signal")
signal atmo_state_changed(inside : bool)

var in_zero_g_game := false

var cam_zoom : float = 1.0
@warning_ignore("unused_signal")
signal cam_zoom_changed(to : float)

# zero g room loading (USE "zero_g_load_next_ordered_scene"!!!)
signal zero_g_reload_current_scene
signal zero_g_reload_current_scene_delayed(delay_time: float)

signal zero_g_load_final_scene
signal zero_g_load_next_ordered_scene
signal zero_g_level_finished(is_final_win: bool)
signal zero_g_unload_current_scene
signal hide_world(to:bool)
signal pause_world(to:bool)
var timerarray = Array()
var thrust_total_kmss : float = 0

#Pause Game function
func _input(event: InputEvent) -> void:
	if in_zero_g_game:
		return
	if(event.is_action_pressed("escape")):
		toggle_pause_menu()
		if(settings_tab_visible):
			toggle_setting_visibility.emit(false)
	if(event.is_action_pressed("hasten_time")):
		edit_time(1)
	if(event.is_action_pressed("slow_time")):
		edit_time(-1)
	if(event.is_action_pressed("skip_to_final")):
		zero_g_load_final_scene.emit()
	if(event.is_action_pressed("pause") && not showing_pause):
		space_pause = not space_pause
		toggle_pause_time()
		
	if(event.is_action_pressed("interact_orbital")):
		var dock_result = attempt_dock()
		var msg = dock_result["msg"]
		print(msg)
		if(msg=="Successful dock!"):
			docking_display.emit(msg,DOCK_GOOD_COLOR,0.5)
			dock_count += 1
			var docked_obj = dock_result["docked_obj"]
			if dock_count < 3:
				load_zero_g_game(dock_count, docked_obj)
			else:
				zero_g_load_final_scene.emit()
		else:
			docking_display.emit(msg,DOCK_BAD_COLOR,0.5)

func _ready():
	self.process_mode = Node.PROCESS_MODE_ALWAYS
	create_all_timers()
	self.zero_g_level_finished.connect(_on_zero_g_done)

func _process(_delta: float) -> void:
	if in_zero_g_game:
		return
	update_timer_text_display()
	update_tracked_objects()

func ground_hit():
	print("reload game")
	clear_all_tracks()
	get_tree().change_scene_to_file("res://scenes/end_screen_crash.tscn")

#region TIMEWARP
func toggle_pause_time():
	get_tree().paused = not get_tree().paused

func edit_time(by : int):
	time_mult = clamp(time_mult+by,0,6)
	warp_mult_changed.emit(time_mult)
	if(time_mult == 0):
		Engine.time_scale = 1
		lock_ship_rotation.emit(false)
	else:
		Engine.time_scale = 2 * time_mult
		if time_mult > 3:
			lock_ship_rotation.emit(true)
		else:
			lock_ship_rotation.emit(false)

func toggle_pause_menu():
	showing_pause = not showing_pause
	if(showing_pause):
		get_tree().paused = true
	else:
		get_tree().paused = space_pause
	show_pause_menu.emit(showing_pause)
#endregion

#region ZERO_G_GAME
@warning_ignore("unused_parameter")
func load_zero_g_game(count : int, docked_obj : TrackedObject):
	print("try loading succesful docking game")
	clear_all_tracks()
	docked_obj.orbital_body.queue_free()
	pause_world.emit(true)
	hide_world.emit(true)
	edit_time(-1000)
	for i in timerarray:
		i.paused = true
	zero_g_load_next_ordered_scene.emit()
	pass

func _on_zero_g_done(_is_final_win: bool):
	for i in timerarray:
		i.paused = false
	hide_world.emit(false)
	zero_g_unload_current_scene.emit()
	pause_world.emit(false)
#endregion

#region RADIO
func new_radio_msg(msg : String, is_from_mc: bool = true):
	if(not radio_msg):
		print("radio_msg isn't created yet")
		return
	if is_from_mc:
		radio_msg.push_color(Color.ROYAL_BLUE)
		radio_msg.add_text("[" + format_time(total_timer.time_left) + "][MISSION CONTROL] ")
	radio_msg.push_color(Color.WHITE)
	radio_msg.add_text(msg)
	radio_msg.pop_all()
#endregion

#region TRACKING

func clear_all_tracks():
	untrackAll.emit()
	trackedObjects.clear()

func add_to_tracking(objectToTrack : TrackedObject):
	trackedObjects[objectToTrack] = 1

func remove_from_track(objectToUntrack : TrackedObject):
	trackedObjects.erase(objectToUntrack)

func update_tracked_objects():
	for key in trackedObjects.keys():
		key.update_text(player_ship)

#endregion

#region DOCKING
func attempt_dock() -> Dictionary:
	var out = Dictionary()
	if(trackedObjects.keys().size() == 1):
		for other in trackedObjects.keys():
			out["docked_obj"] = other
			var rel_distance_px = player_ship.calc_distance_px(other.orbital_body)
			var rel_speed_px = player_ship.calc_relative_speed_px(other.orbital_body)
			if(between(rel_distance_px, 0, DOCK_DISTANCE_MAX_PX) and between(rel_speed_px, 0, DOCK_REL_SPEED_MAX_PX)):
				out["msg"] =  "Successful dock!"
			else:
				out["msg"] = "Too fast or Too far!"
		out.get_or_add("msg","Untracked target mid dock!")
	elif(trackedObjects.keys().size() > 1):
		out["msg"] =  "Too many targets selected!"
	else:
		out["msg"] = "Cannot dock without target!"
	return out

##is x between a and b inclusive (best function lmao)
func between(x,min_val,max_val):
	return x >= min_val and x <= max_val

#endregion

#region TIMERS
func update_timer_text_display():
	change_timer_text.emit(format_time(total_timer.time_left))

func create_all_timers():
	total_timer = create_timer(TOTAL_TIME)
	total_timer.process_mode = Node.PROCESS_MODE_PAUSABLE
	total_timer.timeout.connect(_on_timer_timeout)
	timerarray.append(total_timer)
	song_start_timer = create_timer(TOTAL_TIME - SONG_TIME)
	song_start_timer.timeout.connect(_on_song_timer_timeout)
	timerarray.append(song_start_timer)
	#line_timer = create_timer(radio_msg.length() / 10)
	

func create_timer(time : float):
	var timer: Timer = Timer.new()
	timer.ignore_time_scale = true
	timer.wait_time = time
	timer.one_shot = true
	add_child(timer)
	timer.start()
	return timer

func format_time(total_seconds: float) -> String:
	@warning_ignore("integer_division")
	var minutes: int = int(total_seconds) / 60
	@warning_ignore("narrowing_conversion")
	var seconds: int = fmod(total_seconds, 60)
	@warning_ignore("narrowing_conversion")
	var milliseconds: int = fmod(total_seconds, 1) * 100
	return "%02d:%02d:%02d" % [minutes, seconds, milliseconds]   

func _on_timer_timeout():
	print("your dead")
	clear_all_tracks()
	zero_g_load_final_scene.emit()
	#get_tree().change_scene_to_file("res://scenes/end_screen_timeout.tscn")
	

func _on_song_timer_timeout():
	print("start song")
	play_soundtrack.emit()

#endregion
