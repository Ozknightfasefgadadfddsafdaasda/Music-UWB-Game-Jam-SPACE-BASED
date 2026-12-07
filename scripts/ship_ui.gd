class_name OrbitalObjectUI extends Area2D
var is_mouse_inside = false
var ui_enabled = true
var ui_main_ship = false
var tracked = false
@onready var border = $BorderUI
@onready var info = $InfoUI
@onready var info_label = %InfoLabel
@onready var orbital_info : OrbitalBody = $".."
@onready var track : TrackedObject

func _ready() -> void:
	track = TrackedObject.new(orbital_info,self)
	GLOBAL.cam_zoom_changed.connect(_on_cam_zoom_changed)
	GLOBAL.untrackAll.connect(_on_untrackAll)
	_on_cam_zoom_changed(1)

func _on_untrackAll():
	tracked = false

func _process(_delta):
	if ui_enabled and not ui_main_ship:
		rotation = -owner.rotation #as a child need to be opposite of parent to stay upright
		border.visible = is_mouse_inside or tracked
		info.visible = is_mouse_inside or tracked
		if is_mouse_inside or tracked:
			GLOBAL.add_to_tracking(track)
	if ui_main_ship:
		rotation = -owner.rotation
		

func setup_main_ship():
	ui_main_ship = true
	border.visible = true
	info.visible = true
	GLOBAL.update_ship_info_display.connect(update_text_main_ship)

func update_text_main_ship(throttle : int, _speed_km : int):
	#self.text = "Throttle: " + str(throttle) + "%\n" + "Speed: " + str(_speed_km) + " km/s"
	var label = info_label
	label.clear()
	label.add_text("Throttle: ")
	label.push_color(GLOBAL.DOCK_GOOD_COLOR)
	label.add_text(str(throttle) + " %\n")
	label.pop()
	
	label.add_text("Speed: ")
	label.push_color(GLOBAL.DOCK_GOOD_COLOR)
	label.add_text("%02d" % [_speed_km])
	label.pop()
	label.add_text(" km/s\n")
	
func _on_cam_zoom_changed(to : float):
	#self.scale = STARTING_SCALE + STARTING_SCALE * (0.038/to)
	var zoom_num = clamp((1.0 / to) * 0.15,0.5,5)
	var inv_zoom = Vector2(zoom_num,zoom_num)
	self.scale = inv_zoom
	
#func _on_cam_zoom_changed(to : float):
#	var inv_zoom = Vector2(1.0 / to, 1.0 / to) * 0.07
#	self.scale = inv_zoom
	
func _on_mouse_entered() -> void:
	is_mouse_inside = true

func _on_mouse_exited() -> void:
	is_mouse_inside = false
	if not tracked:
		GLOBAL.remove_from_track(track)

func _input(_event: InputEvent) -> void:
	if(not ui_main_ship and _event.is_action_pressed("select_target") && is_mouse_inside):
		tracked = not tracked
