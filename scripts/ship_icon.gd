extends Sprite2D
const ZOOM_THRESHOLD = 0.2
const STARTING_SCALE = Vector2(0.1,0.1)

@onready var ship_2: Sprite2D = $"../Ship2"
@onready var solar: Sprite2D = $"../Solar"
@onready var solar_2: Sprite2D = $"../Solar2"


func _ready() -> void:
	GLOBAL.cam_zoom_changed.connect(_on_cam_zoom_changed)
	_on_cam_zoom_changed(1)

func _on_cam_zoom_changed(to : float):
	self.visible = to < ZOOM_THRESHOLD
	set_rest_of_sprites_visible(not self.visible)
	#self.scale = STARTING_SCALE + STARTING_SCALE * (0.038/to)
	var zoom_num = clamp((1.0 / to) * 0.007,0,0.45)
	var inv_zoom = Vector2(zoom_num,zoom_num)
	self.scale = inv_zoom
	print(self.scale)

func set_rest_of_sprites_visible(to : bool):
	ship_2.visible = to
	solar.visible = to
	solar_2.visible = to
