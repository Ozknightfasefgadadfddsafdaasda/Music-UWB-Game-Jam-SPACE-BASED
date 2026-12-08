extends CanvasLayer
@onready var prograde = %Prograde
@onready var retrograde = %Retrograde
@onready var radialout = %RadialOut
@onready var radialin = %RadialIn
@onready var sas_stop: Button = %SASStop
@onready var timerLabel = %TimerLabel

func _ready() -> void:
	prograde.pressed.connect(_prograde_pressed)
	retrograde.pressed.connect(_retrograde_pressed)
	radialout.pressed.connect(_radial_out_pressed)
	radialin.pressed.connect(_radial_in_pressed)
	sas_stop.pressed.connect(_sas_stop)
	GLOBAL.change_timer_text.connect(_on_change_timer_text)
	GLOBAL.zero_g_load_next_ordered_scene.connect(disable_self)
	GLOBAL.zero_g_load_final_scene.connect(disable_self)
	GLOBAL.zero_g_level_finished.connect(enable_self)

func disable_self():
	self.visible = false

func enable_self(_to : bool):
	self.visible = true

func _prograde_pressed():
	GLOBAL.sas_toggle.emit(true)
	GLOBAL.new_ship_dir.emit(GLOBAL.SHIP_GOAL_DIR.PRO)

func _retrograde_pressed():
	GLOBAL.sas_toggle.emit(true)
	GLOBAL.new_ship_dir.emit(GLOBAL.SHIP_GOAL_DIR.RET)
	
func _radial_out_pressed():
	GLOBAL.sas_toggle.emit(true)
	GLOBAL.new_ship_dir.emit(GLOBAL.SHIP_GOAL_DIR.RAD_OUT)

func _radial_in_pressed():
	GLOBAL.sas_toggle.emit(true)
	GLOBAL.new_ship_dir.emit(GLOBAL.SHIP_GOAL_DIR.RAD_IN)

func _sas_stop():
	GLOBAL.sas_toggle.emit(false)
	
func _on_change_timer_text(text : String):
	timerLabel.text = text
