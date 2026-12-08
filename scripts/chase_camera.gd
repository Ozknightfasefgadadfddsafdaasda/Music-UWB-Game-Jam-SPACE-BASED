extends Camera2D
@export var chaseTarget : Node2D
@export var unhook : bool = false
const UNHOOK_CAM_SPEED = 5000
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GLOBAL.zero_g_load_next_ordered_scene.connect(disable_self)
	GLOBAL.zero_g_load_final_scene.connect(disable_self)
	GLOBAL.zero_g_level_finished.connect(enable_self)

func disable_self():
	self.enabled = false

func enable_self(_to : bool):
	self.enabled = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(chaseTarget && !unhook):
		self.position = chaseTarget.position
	else:
		global_position += Input.get_vector("left","right","up","down") * UNHOOK_CAM_SPEED * delta

var zoom_step: float = 0.05
var zoom_min: float = 0.008#0.005 #0.05
var zoom_max: float = 10.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(1.0 + zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(1.0 - zoom_step)

func _zoom_camera(zoom_factor: float) -> void:
	var new_zoom: Vector2 = zoom * zoom_factor
	new_zoom = new_zoom.clamp(Vector2(zoom_min, zoom_min), Vector2(zoom_max, zoom_max))
	GLOBAL.cam_zoom = new_zoom.x #x and y are always equal ;-;
	GLOBAL.cam_zoom_changed.emit(new_zoom.x)
	if(chaseTarget):
		zoom = new_zoom
	else:
		var mouse_position: Vector2 = get_global_mouse_position()
		zoom = new_zoom
		var new_mouse_position: Vector2 = get_global_mouse_position()
		# Adjust position so the mouse remains over the same world point
		global_position += mouse_position - new_mouse_position
