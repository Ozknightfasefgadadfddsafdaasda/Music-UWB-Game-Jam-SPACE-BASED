class_name OrbitalObjectUI extends Area2D
var is_mouse_inside = false
var ui_enabled = true
var tracked = false
@onready var border = $BorderUI
@onready var info = $InfoUI
@onready var info_label = %InfoLabel
@onready var orbital_info : OrbitalBody = $".."
@onready var track : TrackedObject

func _ready() -> void:
	track = TrackedObject.new(orbital_info,self)
	GLOBAL.cam_zoom_changed.connect(_on_cam_zoom_changed)
	_on_cam_zoom_changed(1)

func _process(_delta):
	if ui_enabled:
		rotation = -owner.rotation #as a child need to be opposite of parent to stay upright
		border.visible = is_mouse_inside or tracked
		info.visible = is_mouse_inside or tracked
		if is_mouse_inside or tracked:
			GLOBAL.add_to_tracking(track)
		
		
func _on_cam_zoom_changed(to : float):
	var inv_zoom = Vector2(1.0 / to, 1.0 / to) * 0.07
	self.scale = inv_zoom
	
func _on_mouse_entered() -> void:
	is_mouse_inside = true

func _on_mouse_exited() -> void:
	is_mouse_inside = false
	if not tracked:
		GLOBAL.remove_from_track(track)

func _input(_event: InputEvent) -> void:
	if(_event.is_action_pressed("select_target") && is_mouse_inside):
		tracked = not tracked
