extends Label

func _ready() -> void:
	GLOBAL.docking_display.connect(_on_docking_display)

func _on_docking_display(msg : String, clr : Color, fadeout_time : float):
	self.visible = true
	self.text = msg
	self.modulate = clr
	await get_tree().create_timer(2.0).timeout
	fade_self_out(fadeout_time, clr)
	
func fade_self_in(clr : Color, time : float):
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate", clr, time)
	tween.play()
	#await tween.finished

func fade_self_out(time : float, clr : Color):
	var tween: Tween = create_tween()
	var new_clr = clr
	new_clr.a = 0
	tween.tween_property(self, "modulate", new_clr, time)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.play()
	tween.tween_callback(self.make_invisible)

func make_invisible():
	self.visible = false
