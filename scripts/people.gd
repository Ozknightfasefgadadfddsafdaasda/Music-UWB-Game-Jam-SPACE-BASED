extends RichTextLabel

func _ready() -> void:
	self.text = "You saved %d people!" % [GLOBAL.dock_count]
