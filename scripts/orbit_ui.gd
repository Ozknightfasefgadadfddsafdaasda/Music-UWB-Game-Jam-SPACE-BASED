extends CanvasLayer
@onready var prograde = %Prograde
@onready var retrograde = %Retrograde
@onready var radialout = %RadialOut
@onready var radialin = %RadialIn
@onready var sastoggle = %SASToggle
@onready var sas_stop: Button = %SASStop
@onready var timerLabel = %TimerLabel

func _ready() -> void:
	prograde.pressed.connect(_prograde_pressed)
	retrograde.pressed.connect(_retrograde_pressed)
	radialout.pressed.connect(_radial_out_pressed)
	radialin.pressed.connect(_radial_in_pressed)
	#sastoggle.toggled.connect(_sas_toggled)
	sas_stop.pressed.connect(_sas_stop)
	GLOBAL.change_timer_text.connect(_on_change_timer_text)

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

func _sas_toggled(toggled : bool):
	GLOBAL.sas_toggle.emit(toggled)

func _sas_stop():
	GLOBAL.sas_toggle.emit(false)
	
func _on_change_timer_text(text : String):
	timerLabel.text = text
